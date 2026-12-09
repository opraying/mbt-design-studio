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
