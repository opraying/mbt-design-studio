///|
test "StudioApp mounts, switches presets/tabs/scales/gallery/showcase, saves/pins/simulates CVD, and isolates theme_scope" {
  let hub = @UiNative.DeviceHub::new()
  let comp = @StudioApp.studio_app(hub)
  let host = @UiNativeTesting.MockNativeHost::new()
  let root = @UiNativeReconciler.mount_root(
    host.host_ops(),
    comp,
    (),
    device=hub,
  )

  // Default preset is Material 3 ("material-tonal")
  assert_eq(root.model().active_preset_id, "material-tonal")
  assert_true(hub.scoped_design("preview") is Some(_))
  assert_true(host.node_by_testid("inspector-sidebar") is Some(_))
  assert_true(host.node_by_testid("preview-workspace") is Some(_))
  assert_true(host.node_by_testid("tab-content-scales") is Some(_))

  let sidebar_id = host.node_by_testid("inspector-sidebar").unwrap()
  let preview_id = host.node_by_testid("preview-workspace").unwrap()
  let sidebar_vis_before = host.visuals_of(sidebar_id).unwrap()
  let preview_vis_before = host.visuals_of(preview_id).unwrap()

  // Switch preset to Tokyo 90s ("vaporwave-pixel", prefers dark!): like the Web
  // page, the rail and shell take the theme's colours ("chrome" scope, stock
  // shape) while the preview regions take the full DesignSystemSpec.
  let tokyo_btn = host.node_by_testid("preset-vaporwave-pixel").unwrap()
  host.click(tokyo_btn)
  assert_eq(root.model().active_preset_id, "vaporwave-pixel")
  assert_true(root.model().config.is_dark)
  let sidebar_vis_after = host.visuals_of(sidebar_id).unwrap()
  let preview_vis_after = host.visuals_of(preview_id).unwrap()
  assert_true(hub.scoped_design("chrome") is Some(_))
  assert_true(
    sidebar_vis_before.view.background != sidebar_vis_after.view.background,
  )
  assert_true(
    preview_vis_before.view.background != preview_vis_after.view.background,
  )

  // Scales interactions: Swatch Inspector, Matrix mode, Token Filter, and Section 7 Copy exports
  let sw_btn = host.node_by_testid("swatch-Accent-500").unwrap()
  host.click(sw_btn)
  assert_true(host.node_by_testid("swatch-inspector") is Some(_))
  root.send(SetMatrixMode("apca"))
  let mat_cell = host.node_by_testid("matrix-7-0").unwrap()
  host.click(mat_cell)
  assert_eq(root.model().selected_matrix_cell, (7, 0))
  let tok_filter = host.node_by_testid("token-filter-input").unwrap()
  host.edit_text(tok_filter, "primary")
  assert_eq(root.model().token_filter, "primary")

  let copy_btn = host.node_by_testid("copy-mbt-btn").unwrap()
  host.click(copy_btn)
  assert_true(host.clipboard_text().contains("studio_design_system"))
  assert_true(host.node_by_testid("studio-toast") is Some(_))

  // Switch export format tabs including previously static ones
  let shadcn_tab = host.node_by_testid("export-tab-shadcn-css").unwrap()
  host.click(shadcn_tab)
  assert_eq(root.model().export_format, "shadcn-css")
  let mbt_tab = host.node_by_testid("export-tab-mbt").unwrap()
  host.click(mbt_tab)
  assert_eq(root.model().export_format, "mbt")

  // Switch tab to Components Gallery via top tab button and interact with controls + invoice rows
  let gallery_tab = host.node_by_testid("view-tab-gallery").unwrap()
  host.click(gallery_tab)
  assert_eq(root.model().active_tab, Gallery)
  assert_true(host.node_by_testid("tab-content-gallery") is Some(_))

  let g_input = host.node_by_testid("gallery-input").unwrap()
  host.edit_text(g_input, "custom-kit")
  assert_eq(root.model().gallery_input, "custom-kit")

  let g_slider = host.node_by_testid("gallery-slider").unwrap()
  host.change_num(g_slider, 88.0)
  assert_true((root.model().gallery_slider - 88.0).abs() < 1.0e-6)

  let g_switch = host.node_by_testid("gallery-switch").unwrap()
  host.click(g_switch)
  assert_false(root.model().gallery_switch_autosave)

  let g_checkbox = host.node_by_testid("gallery-checkbox").unwrap()
  host.click(g_checkbox)
  assert_false(root.model().gallery_checked_wcag)

  root.send(GalleryToggleRegion)
  assert_true(root.model().gallery_region_open)
  root.send(GallerySetRegion("eu-central"))
  assert_eq(root.model().gallery_region, "eu-central")
  assert_false(root.model().gallery_region_open)

  let dlg_btn = host.node_by_testid("gallery-open-dialog-btn").unwrap()
  host.click(dlg_btn)
  assert_true(root.model().gallery_dialog_open)
  assert_true(host.node_by_testid("gallery-dialog") is Some(_))
  root.send(GallerySetDialogOpen(false))
  assert_false(root.model().gallery_dialog_open)

  let inv_row = host.node_by_testid("invoice-row-INV-2042").unwrap()
  host.click(inv_row)
  assert_eq(root.model().gallery_selected_invoices.get("INV-2042"), Some(true))

  // Switch tab to App Showcase via top tab button, toggle dashboard & composer & window focus
  let showcase_tab = host.node_by_testid("view-tab-showcase").unwrap()
  host.click(showcase_tab)
  assert_eq(root.model().active_tab, Showcase)
  assert_true(host.node_by_testid("tab-content-showcase") is Some(_))
  let composer = host.node_by_testid("showcase-composer-input").unwrap()
  host.edit_text(composer, "Verify OKLCH spread")
  let send_btn = host.node_by_testid("showcase-send-btn").unwrap()
  host.click(send_btn)
  assert_eq(root.model().showcase_sent_messages.length(), 1)
  let win_sw = host.node_by_testid("showcase-window-active-switch").unwrap()
  host.click(win_sw)
  assert_false(root.model().showcase_window_active)
  root.send(ShowcaseSetScreen("dashboard"))
  assert_eq(root.model().showcase_screen, "dashboard")

  // Sidebar: Save theme, pin/unpin HOLT palette slot, toggle CVD, edit seeds
  let save_btn = host.node_by_testid("sidebar-save-btn").unwrap()
  host.click(save_btn)
  assert_eq(root.model().saved_themes.length(), 1)
  assert_false(root.model().dirty)

  root.send(ToggleSection("palette"))
  let acc_pin = host.node_by_testid("palette-slot-accent").unwrap()
  host.edit_text(acc_pin, "#123456")
  assert_eq(root.model().config.pinned_slots.get("accent"), Some("#123456"))
  let unpin_btn = host.node_by_testid("unpin-all-slots-btn").unwrap()
  host.click(unpin_btn)
  assert_eq(root.model().config.pinned_slots.length(), 0)

  root.send(SetCvdMode("protanopia"))
  assert_eq(root.model().config.cvd_mode, "protanopia")

  // Header Export & Share jumps back to Scales and reveals toast
  let hdr_export = host.node_by_testid("header-export-btn").unwrap()
  host.click(hdr_export)
  assert_eq(root.model().active_tab, Scales)
  assert_true(host.node_by_testid("studio-toast") is Some(_))

  // Seeds is open by default (matching Web index.html); verify seed-accent is immediately reachable
  let seed_accent = host.node_by_testid("seed-accent").unwrap()
  host.edit_text(seed_accent, "#ff3366")
  assert_eq(root.model().config.accent.to_hex().to_lower(), "#ff3366")
  // ToggleSection closes and re-opens seeds cleanly
  root.send(ToggleSection("seeds"))
  assert_true(host.node_by_testid("seed-accent") is None)
  root.send(ToggleSection("seeds"))
  assert_true(host.node_by_testid("seed-accent") is Some(_))

  let contrast_slider = host.node_by_testid("surface-contrast-slider").unwrap()
  host.change_num(contrast_slider, 80.0)
  assert_true((root.model().config.contrast - 80.0).abs() < 1.0e-6)

  root.dispose()
}

///|
test "Motion sliders edit the selected spring; saved themes rename inline; live stats and viewport reach the view" {
  let hub = @UiNative.DeviceHub::new()
  let clock : Ref[Double] = Ref(0.0)
  @StudioApp.set_studio_clock(fn() {
    clock.val += 2.5
    clock.val
  })
  let comp = @StudioApp.studio_app(hub)
  let host = @UiNativeTesting.MockNativeHost::new()
  let root = @UiNativeReconciler.mount_root(
    host.host_ops(),
    comp,
    (),
    device=hub,
  )
  // compute_snapshot is timed with the host clock.
  assert_eq(root.model().compute_ms, 2.5)

  // Springs: chips select, sliders tune only that spring.
  let snappy0 = root.model().config.springs.get("snappy").unwrap()
  let bouncy0 = root.model().config.springs.get("bouncy").unwrap()
  root.send(SetSpringPreset("bouncy"))
  assert_eq(root.model().active_spring, "bouncy")
  assert_eq(root.model().config.springs.get("bouncy").unwrap(), bouncy0)
  root.send(SetSpringParam(0, 500.0))
  root.send(SetSpringParam(1, 12.5))
  root.send(SetSpringParam(2, 1.5))
  assert_eq(
    root.model().config.springs.get("bouncy").unwrap(),
    (500.0, 12.5, 1.5),
  )
  assert_eq(root.model().config.springs.get("snappy").unwrap(), snappy0)
  assert_true(root.model().dirty)

  // Saved themes: ✎ opens an inline editor, ✓ commits, ↺ cancels.
  root.send(SaveTheme)
  let id = root.model().saved_themes[0].id
  let old_name = root.model().saved_themes[0].name
  host.click(host.node_by_testid("rename-saved-\{id}").unwrap())
  assert_eq(root.model().renaming, Some((id, old_name)))
  let input = host.node_by_testid("rename-input-\{id}").unwrap()
  host.edit_text(input, "  Night Shift  ")
  host.click(host.node_by_testid("rename-ok-\{id}").unwrap())
  assert_eq(root.model().renaming, None)
  assert_eq(root.model().saved_themes[0].name, "Night Shift")
  assert_eq(root.model().saved_themes[0].config.name, "Night Shift")
  // It was the active, clean theme: the working copy follows the rename.
  assert_eq(root.model().config.name, "Night Shift")
  host.click(host.node_by_testid("rename-saved-\{id}").unwrap())
  root.send(EditRename("discarded"))
  host.click(host.node_by_testid("rename-cancel-\{id}").unwrap())
  assert_eq(root.model().saved_themes[0].name, "Night Shift")

  // Live sheet stats replace the placeholder pill.
  root.send(SetSheetStats(918, 44340, 4.2))
  assert_eq(root.model().sheet_rules, 918)

  // Window width drives the chart scale (snapped to 4pt).
  hub.set_dimensions({ width: 1601.0, height: 900.0, scale: 2.0, })
  assert_eq(root.model().viewport_w, 1600.0)
  @StudioApp.set_studio_clock(fn() { 0.0 })
  root.dispose()
}

///|
test "Signature Style pointer feedback: lift / press offsets and press scale reach button visuals" {
  let probe = fn(preset_id : String) {
    let hub = @UiNative.DeviceHub::new()
    let comp = @StudioApp.studio_app_with(hub, preset_id~, tab=Gallery)
    let host = @UiNativeTesting.MockNativeHost::new()
    let root = @UiNativeReconciler.mount_root(
      host.host_ops(),
      comp,
      (),
      device=hub,
    )
    let btn = host.node_by_testid("gallery-primary-btn").unwrap()
    let idle = host.visuals_of(btn).unwrap().view.transform
    host.hover(btn, true)
    let hover = host.visuals_of(btn).unwrap().view.transform
    host.press_in(btn)
    let active = host.visuals_of(btn).unwrap().view.transform
    let design = root.model().snapshot.design
    root.dispose()
    (idle, hover, active, design)
  }
  // Tokyo 90s (pixel): hover lifts up-left 2px, press travels the edge depth.
  let (idle, hover, active, design) = probe("vaporwave-pixel")
  assert_true(idle.is_identity())
  assert_eq((hover.tx, hover.ty), (-2.0, -2.0))
  let depth = design.tokens.numbers.get("press-y").unwrap()
  assert_true(depth > 0.0)
  assert_eq((active.tx, active.ty, active.sx), (depth, depth, 1.0))
  assert_eq(design.resolve_var("--label-case"), Some("uppercase"))
  assert_eq(design.resolve_var("--surface-backdrop"), Some("none"))
  // Cartridge (tactile): lift -2px, press down by the edge depth.
  let (_, hover, active, _) = probe("joyful-tactile")
  assert_eq((hover.tx, hover.ty), (0.0, -2.0))
  assert_true(active.ty > 0.0 && active.tx == 0.0)
  // Apple HIG (glass): answers in place with a press scale.
  let (_, hover, active, design) = probe("cupertino-glass")
  assert_true(hover.is_identity())
  assert_eq((active.sx, active.sy), (0.97, 0.97))
  assert_eq(
    design.resolve_var("--surface-backdrop"),
    Some("blur(28px) saturate(180%)"),
  )
  // WinUI 3 (mica): state layers only.
  let (_, hover, active, design) = probe("fluent-mica")
  assert_true(hover.is_identity() && active.is_identity())
  assert_eq(
    design.resolve_var("--surface-backdrop"),
    Some("blur(30px) saturate(125%)"),
  )
  assert_eq(design.resolve_var("--label-weight"), Some("400"))
}

///|
test "Ambient canvas, texture overlay and the solver's white-kept tag reach the preview" {
  let probe = fn(
    preset_id : String,
    tab : @StudioApp.StudioTab,
    scope : String,
  ) {
    let hub = @UiNative.DeviceHub::new()
    let comp = @StudioApp.studio_app_with(hub, preset_id~, tab~)
    let host = @UiNativeTesting.MockNativeHost::new()
    let root = @UiNativeReconciler.mount_root(
      host.host_ops(),
      comp,
      (),
      device=hub,
    )
    let canvas = host
      .visuals_of(host.node_by_testid("\{scope}-canvas").unwrap())
      .unwrap()
    let texture = host
      .visuals_of(host.node_by_testid("\{scope}-texture").unwrap())
      .unwrap()
    let fills = root.model().snapshot.fills
    root.dispose()
    (canvas, texture, fills)
  }
  // Apple HIG: a multi-layer ambient canvas pinned to the viewport; no texture.
  let (canvas, texture, fills) = probe("cupertino-glass", Gallery, "gallery")
  let paint = canvas.view.background_paint.unwrap()
  assert_true(paint.layers.length() >= 2)
  assert_true(paint.fixed)
  assert_true(canvas.view.pointer_events is Some(None_))
  assert_true(texture.view.pointer_events is Some(None_))
  assert_true(texture.view.background_paint is None)
  // White on the HIG accent / danger seeds is kept although a WCAG 2.1 ratio
  // race would have flipped to black.
  for name in ["Accent", "Danger"] {
    let f = fills.iter().find_first(fn(f) { f.name == name }).unwrap()
    assert_true(!f.adjusted && f.wcag21_picks_black)
    assert_eq(f.on_hex.to_upper(), "#FFFFFF")
  }
  // Cartridge halftone and Tokyo scanlines are repeating tiles with a blend.
  let (_, texture, _) = probe("joyful-tactile", Gallery, "gallery")
  let halftone = texture.view.background_paint.unwrap()
  assert_true(halftone.size is Some(_))
  let (_, texture, _) = probe("vaporwave-pixel", Showcase, "showcase")
  let scan = texture.view.background_paint.unwrap()
  assert_true(scan.layers.length() >= 1)
  assert_true(texture.view.opacity < 1.0)
}
