///|
/// Headless Dual-Mode DevTools E2E test (`native+js`) on real full `StudioApp`:
/// attaches `UiHostDevtools` with `@Fabric.WorkMeter`, drives a multi-step
/// `@HostTesting.InputTape` across Gallery & Showcase, checks `step_frame`,
/// `run_audit`, `check_layout_parity`, `Diagnostics(ExportMetrics)` JSON, and
/// `DevStats` over `RpcPipes`.

///|
fn studio_call_rpc_exit(
  pipes : @rpc.RpcPipes,
  handle : Int32,
  req_id : String,
  tag : String,
  payload : Bytes,
) -> Result[Bytes, String] {
  let wire : @rpc.RpcWireMessage = @rpc.RpcWireMessage::Request({
    id: String(req_id),
    tag,
    payload,
    headers: [],
    is_notification: false,
    trace_id: None,
    span_id: None,
    sampled: None,
  })
  let frame = match wire.encode() {
    Err(e) => return Err("encode request \{tag}: \{e}")
    Ok(b) => b
  }
  if !pipes.send(handle, frame) {
    return Err("send \{tag} failed: \{pipes.last_error()}")
  }
  match pipes.poll(handle, 0.0) {
    Data(bytes) => {
      let parser = @rpc.FrameParser::default()
      let frames = match parser.feed(bytes) {
        Err(e) => return Err("parse reply \{tag}: \{e}")
        Ok(fs) => fs
      }
      if frames.length() < 1 {
        return Err("empty reply frames for \{tag}")
      }
      match @rpc.RpcWireMessage::decode(frames[0]) {
        Ok(@rpc.RpcWireMessage::Exit(_, hole)) => Ok(hole)
        Ok(_) => Err("expected Exit wire message for \{tag}")
        Err(e) => Err("decode reply \{tag}: \{e}")
      }
    }
    Empty => Err("poll \{tag}: Empty")
    Closed => Err("poll \{tag}: Closed")
    Failed(e) => Err("poll \{tag}: Failed(\{e})")
  }
}

///|
test "Design Studio headless UiHostDevtools E2E: InputTape, step_frame, audit, parity, WorkMeter, Diagnostics & DevStats" {
  let hub = @UiNative.DeviceHub::new()
  hub.set_dimensions({ width: 1280.0, height: 800.0, scale: 2.0, })
  let host = @UiNativeTesting.MockNativeHost::new(
    viewport_w=1280.0,
    viewport_h=800.0,
    scale=2.0,
  )
  let root = @UiNativeReconciler.mount_root(
    host.host_ops(),
    @StudioApp.studio_app(hub),
    (),
    device=hub,
    setup_session=fn(sess) { @UiNativeTesting.register_canvas_view(host, sess) },
  )
  let sess = root.session()

  let wm = @Fabric.WorkMeter::new(enabled=true)
  wm.begin_seg_at(1000L)
  wm.record_layout_frame(rebuilt=true, repainted=true)
  wm.record_quiet_frame()
  ignore(wm.end_seg_at(1250L))

  let agent = @devtools.UiHostDevtools::new(
    sess,
    app_id="design-studio",
    app_name="Design Studio",
    platform="headless",
    work_meter=Some(wm),
  )

  // Drive a real multi-step InputTape through UiHostDevtools
  let tape = @HostTesting.InputTape::new()
  tape.click("view-tab-gallery")
  tape.click("preset-vaporwave-pixel")
  tape.click("gallery-switch")
  tape.click("view-tab-showcase")
  tape.click("showcase-window-active-switch")
  let applied = agent.dispatch_input_tape(tape)
  assert_eq(applied, 5)
  assert_eq(root.model().active_preset_id, "vaporwave-pixel")
  assert_false(root.model().gallery_switch_autosave)
  assert_false(root.model().showcase_window_active)

  // Step frame + craft audit + layout cache parity
  let snap = agent.step_frame(dt_ms=16.6667)
  assert_true(snap.node_count > 1000)

  let audit = agent.run_audit(highlight_first=false)
  assert_eq(audit.unseen_press_faults.length(), 0)
  assert_eq(audit.unnamed_press_faults.length(), 0)

  let parity = agent.check_layout_parity()
  assert_eq(parity.length(), 0)

  // Verify Diagnostics(ExportMetrics) JSON
  let diag = agent.diagnostics()
  let metrics_json = @devtools.Diagnostics::snapshot(diag, ExportMetrics).unwrap()
  assert_true(metrics_json.contains("\"telemetry\":"))
  assert_true(metrics_json.contains("\"workMeter\":"))
  assert_true(metrics_json.contains("\"nodeCount\":"))
  assert_true(metrics_json.contains("\"unseenPress\":0"))
  assert_true(metrics_json.contains("\"unnamedPress\":0"))
  assert_true(metrics_json.contains("\"parityDiffs\":0"))

  // Verify ProtocolStats via DevStats over RpcPipes
  let hub_h = agent.pipes().open(@devtools.rpc_hub_endpoint).unwrap()
  let empty_payload = @rpc.schema_binary_encode_layout(
    @rpc.SchemaBinaryLayout::Undefined,
    @rpc.SchemaBinaryValue::Undefined,
  ).unwrap()
  let stats_hole = studio_call_rpc_exit(
    agent.pipes(),
    hub_h,
    "st-1",
    "DevStats",
    empty_payload,
  ).unwrap()
  let seen : Map[String, String] = Map([])
  match
    @rpc.schema_binary_decode_layout(
      @devtools.stats_dev_stats_exit(),
      stats_hole,
    ) {
    Ok(@rpc.SchemaBinaryValue::ExitOk(@rpc.SchemaBinaryValue::Rec(pairs))) =>
      match @rpc.schema_binary_rec_get(pairs, @devtools.native_fid("entries")) {
        Some(@rpc.SchemaBinaryValue::Arr(entries)) =>
          for e in entries {
            match e {
              @rpc.SchemaBinaryValue::Rec(ep) =>
                match
                  (
                    @rpc.schema_binary_rec_get(ep, @devtools.native_fid("key")),
                    @rpc.schema_binary_rec_get(
                      ep,
                      @devtools.native_fid("value"),
                    ),
                  ) {
                  (
                    Some(@rpc.SchemaBinaryValue::Str(k)),
                    Some(@rpc.SchemaBinaryValue::Str(v)),
                  ) => seen.set(k, v)
                  _ => ()
                }
              _ => ()
            }
          }
        _ => fail("expected entries in DevStats Exit")
      }
    _ => fail("expected ExitOk from DevStats")
  }
  assert_eq(seen.get("nodes"), Some(sess.node_count().to_string()))
  assert_true(seen.get("layout_passes") is Some(_))
  assert_eq(seen.get("audit.unseen_press"), Some("0"))
  assert_eq(seen.get("audit.unnamed_press"), Some("0"))
  assert_eq(seen.get("audit.parity_diffs"), Some("0"))

  let tel = agent.telemetry()
  println(
    "STUDIO_DEVTOOLS_TELEMETRY: nodes=\{tel.node_count} layout_passes=\{tel.layout_pass_count} work_segs=\{tel.work_segs} work_quiet=\{tel.work_quiet_frames} unseen_press=\{tel.unseen_press} unnamed_press=\{tel.unnamed_press} parity_diffs=\{tel.parity_diffs}",
  )

  agent.detach()
  root.dispose()
}
