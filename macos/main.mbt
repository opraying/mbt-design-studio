///|
/// Native macOS AppKit runner for Design System Studio (`UiAppKit` + `UiNative` + `UiKit`).
/// Supports `--preset <id>`, `--tab <scales|gallery|export>`, `--screenshot <png>`,
/// and `--smoke` / `--smoke-test` for headless CI & visual QA verification.

///|
fn assert_cond(cond : Bool, msg : String) -> Unit {
  if !cond {
    abort("STUDIO MACOS SMOKE FAILED: " + msg)
  }
}

///|
fn parse_tab_arg(raw : String) -> @StudioApp.StudioTab {
  match raw {
    "gallery" => Gallery
    "export" => Export
    _ => Scales
  }
}

///|
fn schedule_automation(
  app : @AppKit.NSApplication,
  surface : @UiAppKit.AppKitSurface,
  root : @UiNativeReconciler.MountedNativeRoot[
    Int32,
    @StudioApp.StudioModel,
    @StudioApp.StudioMsg,
  ],
  smoke : Bool,
  screenshot_path : String?,
  keep_timers : Array[@Foundation.NSTimer],
) -> Unit {
  let timer = @Foundation.NSTimer::scheduled_timer_with_time_interval_repeats(
    0.08,
    false,
    block=fn(_t) {
      if smoke {
        assert_cond(
          surface.node_by_testid("inspector-sidebar") is Some(_),
          "missing inspector-sidebar",
        )
        assert_cond(
          surface.node_by_testid("preview-workspace") is Some(_),
          "missing preview-workspace",
        )
        assert_cond(
          surface.click_testid("preset-joyful-tactile"),
          "failed to click preset-joyful-tactile",
        )
        assert_cond(
          root.model().active_preset_id == "joyful-tactile",
          "preset did not switch to joyful-tactile",
        )
        assert_cond(
          surface.click_testid("header-gallery-btn"),
          "failed to click header-gallery-btn",
        )
        assert_cond(
          root.model().active_tab == @StudioApp.StudioTab::Gallery &&
          surface.node_by_testid("tab-content-gallery") is Some(_),
          "failed to switch to gallery tab",
        )
        println("mbt-design-studio macos smoke: PASS")
      }
      match screenshot_path {
        Some(png_path) => {
          root.relayout()
          assert_cond(
            surface.capture_window_png(png_path),
            "capture_window_png failed for " + png_path,
          )
          println("captured screenshot: " + png_path)
        }
        None => ()
      }
      root.dispose()
      surface.close()
      app.stop_and_wake()
    },
  )
  keep_timers.push(timer)
}

///|
fn main {
  let args = @env.args()
  let mut smoke = false
  let mut preset_id = "material-tonal"
  let mut tab : @StudioApp.StudioTab = Scales
  let mut screenshot_path : String? = None
  let mut i = 1
  while i < args.length() {
    match args[i] {
      "--smoke" | "--smoke-test" => smoke = true
      "--preset" =>
        if i + 1 < args.length() {
          i += 1
          preset_id = args[i]
        }
      "--tab" =>
        if i + 1 < args.length() {
          i += 1
          tab = parse_tab_arg(args[i])
        }
      "--screenshot" =>
        if i + 1 < args.length() {
          i += 1
          screenshot_path = Some(args[i])
        }
      _ => ()
    }
    i += 1
  }

  let app = @AppKit.ns_app()
  ignore(
    app.set_activation_policy(@AppKit.NSApplicationActivationPolicy::regular()),
  )
  let window = @UiAppKit.make_vibrant_window(
    title="Color System Studio v3 — UiNative + UiKit",
    width=1420.0,
    height=920.0,
    min_width=1024.0,
    min_height=640.0,
    chromeless=true,
  )
  let hub = @UiNative.DeviceHub::new()
  let (surface, root) = @UiAppKit.mount_window(
    window,
    @StudioApp.studio_app_with(hub, preset_id~, tab~),
    (),
    device_hub=hub,
  )
  let menu_subs = @UiAppKit.setup_standard_menus(
    app,
    app_name="Color System Studio",
  )

  let app_del = @AppKit.app_delegate(
    should_terminate_after_last_window_closed=fn(_) { true },
    on_will_terminate=fn(_) {
      root.dispose()
      surface.close()
    },
  )
  match app_del {
    Some(del) =>
      app.set_delegate(
        Some(@AppKit.NSApplicationDelegate::from_object(del.as_object())),
      )
    None => ()
  }

  window.make_key_and_order_front()
  if !smoke && screenshot_path is None {
    app.activate()
  }

  let timers : Array[@Foundation.NSTimer] = []
  if smoke || screenshot_path is Some(_) {
    schedule_automation(app, surface, root, smoke, screenshot_path, timers)
  }

  app.run()
  ignore(app_del)
  ignore(menu_subs)
  ignore(timers)
}
