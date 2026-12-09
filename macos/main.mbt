///|
/// Native macOS AppKit runner for Design System Studio (`UiAppKit` + `UiNative` + `UiKit`).
/// Supports `--smoke` / `--smoke-test` for headless CI verification of preset & tab switching.

///|
fn assert_cond(cond : Bool, msg : String) -> Unit {
  if !cond {
    abort("STUDIO MACOS SMOKE FAILED: " + msg)
  }
}

///|
fn schedule_smoke(
  app : @AppKit.NSApplication,
  surface : @UiAppKit.AppKitSurface,
  root : @UiNativeReconciler.MountedNativeRoot[
    Int32,
    @StudioApp.StudioModel,
    @StudioApp.StudioMsg,
  ],
  keep_timers : Array[@Foundation.NSTimer],
) -> Unit {
  let timer = @Foundation.NSTimer::scheduled_timer_with_time_interval_repeats(
    0.05,
    false,
    block=fn(_t) {
      assert_cond(
        root.model().active_preset_id == "cupertino-glass",
        "unexpected initial preset: " + root.model().active_preset_id,
      )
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
  for arg in args {
    if arg == "--smoke" || arg == "--smoke-test" {
      smoke = true
    }
  }

  let app = @AppKit.ns_app()
  ignore(
    app.set_activation_policy(@AppKit.NSApplicationActivationPolicy::regular()),
  )
  let window = @UiAppKit.make_vibrant_window(
    title="Design System Studio — UiNative + UiKit",
    width=1360.0,
    height=860.0,
    min_width=960.0,
    min_height=600.0,
    chromeless=true,
  )
  let hub = @UiNative.DeviceHub::new()
  let (surface, root) = @UiAppKit.mount_window(
    window,
    @StudioApp.studio_app(hub),
    (),
    device_hub=hub,
  )
  let menu_subs = @UiAppKit.setup_standard_menus(
    app,
    app_name="Design System Studio",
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
  if !smoke {
    app.activate()
  }

  let timers : Array[@Foundation.NSTimer] = []
  if smoke {
    schedule_smoke(app, surface, root, timers)
  }

  app.run()
  ignore(app_del)
  ignore(menu_subs)
  ignore(timers)
}
