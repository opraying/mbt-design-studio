///|
/// Native macOS AppKit runner for Design System Studio (`UiAppKit` + `UiNative` + `UiKit`).
/// Supports `--preset <id>`, `--tab <scales|gallery|showcase>`, `--showcase <agent|dashboard>`,
/// `--scroll-y <px>`, `--sidebar-scroll-y <px>`, `--screenshot <png>`,
/// and `--smoke` / `--smoke-test` for headless CI & visual QA verification.

///|
fn assert_cond(cond : Bool, msg : String) -> Unit {
  if !cond {
    abort("STUDIO MACOS SMOKE FAILED: " + msg)
  }
}

///|
fn parse_scroll_double(s : String) -> Double? {
  let trimmed = s.trim()
  if trimmed.is_empty() {
    return None
  }
  let mut val = 0.0
  let mut frac = 0.0
  let mut div = 1.0
  let mut seen_dot = false
  let mut digits = 0
  for ch in trimmed {
    if ch >= '0' && ch <= '9' {
      let d = (ch.to_int() - '0'.to_int()).to_double()
      if seen_dot {
        div = div * 10.0
        frac = frac + d / div
      } else {
        val = val * 10.0 + d
      }
      digits += 1
    } else if ch == '.' && !seen_dot {
      seen_dot = true
    } else {
      return None
    }
  }
  if digits == 0 {
    None
  } else {
    Some(val + frac)
  }
}

///|
fn parse_tab_arg(raw : String) -> @StudioApp.StudioTab {
  match raw {
    "gallery" => Gallery
    "showcase" => Showcase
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
  scroll_y : Double?,
  sidebar_scroll_y : Double?,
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
          surface.node_by_testid("tab-content-scales") is Some(_),
          "missing tab-content-scales",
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
          surface.click_testid("view-tab-gallery"),
          "failed to click view-tab-gallery",
        )
        assert_cond(
          root.model().active_tab == @StudioApp.StudioTab::Gallery &&
          surface.node_by_testid("tab-content-gallery") is Some(_),
          "failed to switch to gallery tab",
        )
        // "Open Spring Lab" really scrolls the workspace to the #spring-lab card.
        let lab_view = surface
          .view_of(surface.node_by_testid("gallery-spring-lab").unwrap())
          .unwrap()
        let lab_top = fn() {
          let r = lab_view.convert_rect_to_view(lab_view.bounds())
          r.origin.y + r.size.height
        }
        assert_cond(lab_top() < 0.0, "spring lab should start below the fold")
        assert_cond(
          surface.click_testid("gallery-open-spring-lab"),
          "failed to click gallery-open-spring-lab",
        )
        // Window coordinates (y up): the card top now sits just under the
        // top edge (scroll-margin 16).
        assert_cond(
          lab_top() > 600.0,
          "Open Spring Lab did not scroll the spring lab into view",
        )
        assert_cond(
          root.model().sheet_rules > 0,
          "live TailwindSheet stats were not published",
        )
        // Cartridge stacks its halftone texture over the whole gallery: real
        // window hit testing must fall through it (pointer-events-none) to
        // the controls underneath.
        assert_cond(
          surface.node_by_testid("gallery-texture") is Some(_),
          "missing gallery-texture overlay",
        )
        assert_cond(
          surface.click_through_window_testid("gallery-primary-btn"),
          "gallery-texture intercepted the click on gallery-primary-btn",
        )
        assert_cond(
          surface.node_by_testid("studio-toast") is Some(_),
          "studio-toast did not appear after gallery-primary-btn click",
        )
        assert_cond(
          surface.click_through_window_testid("gallery-switch"),
          "gallery-texture intercepted the click on gallery-switch",
        )
        assert_cond(
          !root.model().gallery_switch_autosave,
          "gallery-switch did not toggle",
        )
        assert_cond(
          surface.click_through_window_testid("gallery-checkbox"),
          "gallery-texture intercepted the click on gallery-checkbox",
        )
        assert_cond(
          !root.model().gallery_checked_wcag,
          "gallery-checkbox did not toggle",
        )
        // Tokyo 90s: scanlines over the gallery and the showcase.
        assert_cond(
          surface.click_testid("preset-vaporwave-pixel"),
          "failed to click preset-vaporwave-pixel",
        )
        assert_cond(
          root.model().active_preset_id == "vaporwave-pixel",
          "preset did not switch to vaporwave-pixel",
        )
        assert_cond(
          surface.click_through_window_testid("gallery-checkbox"),
          "scanlines intercepted the click on gallery-checkbox",
        )
        assert_cond(
          root.model().gallery_checked_wcag,
          "gallery-checkbox did not toggle back under scanlines",
        )
        assert_cond(
          surface.click_through_window_testid("gallery-primary-btn"),
          "scanlines intercepted the click on gallery-primary-btn",
        )
        assert_cond(
          surface.node_by_testid("studio-toast") is Some(_),
          "studio-toast missing after the Tokyo gallery-primary-btn click",
        )
        assert_cond(
          surface.click_testid("view-tab-showcase"),
          "failed to click view-tab-showcase",
        )
        assert_cond(
          root.model().active_tab == @StudioApp.StudioTab::Showcase &&
          surface.node_by_testid("tab-content-showcase") is Some(_),
          "failed to switch to showcase tab",
        )
        assert_cond(
          surface.node_by_testid("showcase-texture") is Some(_),
          "missing showcase-texture overlay",
        )
        let active_before = root.model().showcase_window_active
        assert_cond(
          surface.click_through_window_testid("showcase-window-active-switch"),
          "scanlines intercepted the click on showcase-window-active-switch",
        )
        assert_cond(
          root.model().showcase_window_active != active_before,
          "showcase-window-active-switch did not toggle",
        )
        assert_cond(
          surface.click_through_window_testid("showcase-screen-dashboard"),
          "scanlines intercepted the click on showcase-screen-dashboard",
        )
        assert_cond(
          root.model().showcase_screen == "dashboard",
          "showcase-screen did not switch to dashboard",
        )
        assert_cond(
          surface.click_testid("view-tab-scales"),
          "failed to click view-tab-scales",
        )
        assert_cond(
          root.model().active_tab == @StudioApp.StudioTab::Scales,
          "failed to switch back to scales tab",
        )
        assert_cond(
          surface.click_testid("header-export-mbt"),
          "failed to click header-export-mbt",
        )
        assert_cond(
          surface.node_by_testid("studio-toast") is Some(_),
          "studio-toast missing after header-export-mbt",
        )
        assert_cond(
          surface.click_testid("header-export-btn"),
          "failed to click header-export-btn",
        )
        assert_cond(
          root.model().active_tab == @StudioApp.StudioTab::Scales &&
          surface.node_by_testid("studio-toast") is Some(_),
          "header-export-btn did not activate scales + toast",
        )
        println("mbt-design-studio macos smoke: PASS")
      }
      match screenshot_path {
        Some(png_path) => {
          root.relayout()
          match sidebar_scroll_y {
            Some(sy) =>
              ignore(surface.scroll_testid("inspector-sidebar", 0.0, sy))
            None => ()
          }
          match scroll_y {
            Some(sy) =>
              ignore(surface.scroll_testid("workspace-scroll", 0.0, sy))
            None => ()
          }
          assert_cond(
            surface.capture_window_composited_png(png_path) ||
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
  // Web parity: CSS `-webkit-font-smoothing: antialiased` (must precede NSApp init).
  @UiAppKit.set_text_font_smoothing(false)
  let args = @env.args()
  let mut smoke = false
  let mut preset_id = "material-tonal"
  let mut tab : @StudioApp.StudioTab = Scales
  let mut showcase_screen = "agent"
  let mut screenshot_path : String? = None
  let mut scroll_y : Double? = None
  let mut sidebar_scroll_y : Double? = None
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
      "--showcase" =>
        if i + 1 < args.length() {
          i += 1
          showcase_screen = args[i]
        }
      "--screenshot" =>
        if i + 1 < args.length() {
          i += 1
          screenshot_path = Some(args[i])
        }
      "--scroll-y" =>
        if i + 1 < args.length() {
          i += 1
          scroll_y = parse_scroll_double(args[i])
        }
      "--sidebar-scroll-y" =>
        if i + 1 < args.length() {
          i += 1
          sidebar_scroll_y = parse_scroll_double(args[i])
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
    // ColorStudio is reviewed in a 1478 x 945 viewport: the same
    // content width keeps wrapping rows (Buttons & Badges) identical.
    width=1478.0,
    height=945.0,
    min_width=1024.0,
    min_height=640.0,
    chromeless=true,
    // Captures are taken at the reference size even on a smaller display.
    fit_screen=screenshot_path is None,
  )
  if screenshot_path is Some(_) {
    // AppKit clamps a window to the screen it is shown on: capture on the
    // widest display so the reference width survives a portrait main screen.
    let mut widest : @AppKit.NSScreen? = None
    for sc in @AppKit.NSScreen::all_screens() {
      if widest is Some(w) && w.frame().size.width >= sc.frame().size.width {
        continue
      }
      widest = Some(sc)
    }
    if widest is Some(sc) {
      let vf = sc.visible_frame()
      let sz = window.frame().size
      window.set_frame_origin(
        @CoreFoundation.CGPoint::new(
          vf.origin.x + ((vf.size.width - sz.width) / 2.0).max(0.0),
          vf.origin.y + ((vf.size.height - sz.height) / 2.0).max(0.0),
        ),
      )
    }
  }
  let hub = @UiNative.DeviceHub::new()
  @StudioApp.set_studio_clock(now_ms)
  let (surface, root) = @UiAppKit.mount_window(
    window,
    @StudioApp.studio_app_with(hub, preset_id~, tab~, showcase_screen~),
    (),
    device_hub=hub,
    setup_session=fn(surf, sess) { surf.register_canvas_view(sess) },
  )
  let canvas_cache = @StudioApp.CanvasSyncCache::new()
  @StudioApp.sync_studio_canvases(root.session(), root.model(), canvas_cache)
  let canvas_unsub = root
    .session()
    .add_after_flush_hook(fn() {
      @StudioApp.sync_studio_canvases(
        root.session(),
        root.model(),
        canvas_cache,
      )
    })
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
  // Live "TailwindSheet: N rules · X KB": compile the class lists that are
  // actually mounted, now and whenever they (or the theme) change.
  let sheet_probe = SheetProbe::new()
  sheet_probe.publish(root)
  timers.push(
    @Foundation.NSTimer::scheduled_timer_with_time_interval_repeats(
      0.75,
      true,
      block=fn(_t) { sheet_probe.publish(root) },
    ),
  )
  if smoke || screenshot_path is Some(_) {
    schedule_automation(
      app, surface, root, smoke, screenshot_path, scroll_y, sidebar_scroll_y, timers,
    )
  }

  app.run()
  ignore(app_del)
  ignore(menu_subs)
  ignore(timers)
  ignore(canvas_unsub)
}

///|
fn now_ms() -> Double {
  @QuartzCore.ca_current_media_time() * 1000.0
}

///|
/// Native counterpart of the Web dogfood pass: every class list of the mounted
/// tree goes through a real TailwindSheet; the rule count, CSS size and compile
/// time feed the sidebar pill and the KPI card.
priv struct SheetProbe {
  mut lists : Int32
  mut chars : Int32
  mut snapshot : @StudioCore.StudioSnapshot?
}

///|
fn SheetProbe::new() -> SheetProbe {
  { lists: -1, chars: -1, snapshot: None, }
}

///|
fn SheetProbe::publish(
  self : SheetProbe,
  root : @UiNativeReconciler.MountedNativeRoot[
    Int32,
    @StudioApp.StudioModel,
    @StudioApp.StudioMsg,
  ],
) -> Unit {
  let model = root.model()
  let lists = root.class_lists()
  let mut chars = 0
  for c in lists {
    chars += c.length()
  }
  let same_theme = match self.snapshot {
    Some(prev) => physical_equal(prev, model.snapshot)
    None => false
  }
  if same_theme && lists.length() == self.lists && chars == self.chars {
    return
  }
  self.lists = lists.length()
  self.chars = chars
  self.snapshot = Some(model.snapshot)
  let t0 = now_ms()
  let sheet = @Tailwind.TailwindSheet::new(design=model.snapshot.design)
  for c in lists {
    sheet.add_classes(c)
  }
  let css = sheet.to_css()
  let ms = now_ms() - t0
  root.send(@StudioApp.SetSheetStats(sheet.rule_count(), css.length(), ms))
}
