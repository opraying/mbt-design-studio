///|
test "StudioApp mounts, switches presets/tabs/gallery, copies export, and isolates preview theme_scope" {
  let hub = @UiNative.DeviceHub::new()
  let comp = @StudioApp.studio_app(hub)
  let host = @UiNativeTesting.MockNativeHost::new()
  let root = @UiNativeReconciler.mount_root(
    host.host_ops(),
    comp,
    (),
    device=hub,
  )

  // Default preset is Material 3 ("material-tonal") matching Web Studio screenshot
  assert_eq(root.model().active_preset_id, "material-tonal")
  assert_true(hub.scoped_design("preview") is Some(_))
  assert_true(host.node_by_testid("inspector-sidebar") is Some(_))
  assert_true(host.node_by_testid("preview-workspace") is Some(_))
  assert_true(host.node_by_testid("tab-content-scales") is Some(_))

  let sidebar_id = host.node_by_testid("inspector-sidebar").unwrap()
  let preview_id = host.node_by_testid("preview-workspace").unwrap()
  let sidebar_vis_before = host.visuals_of(sidebar_id).unwrap()
  let preview_vis_before = host.visuals_of(preview_id).unwrap()

  // Switch preset to Tokyo 90s ("vaporwave-pixel", prefers dark!) -> preview scope changes, inspector sidebar chrome stays steady
  let tokyo_btn = host.node_by_testid("preset-vaporwave-pixel").unwrap()
  host.click(tokyo_btn)
  assert_eq(root.model().active_preset_id, "vaporwave-pixel")
  assert_true(root.model().config.is_dark)
  let sidebar_vis_after = host.visuals_of(sidebar_id).unwrap()
  let preview_vis_after = host.visuals_of(preview_id).unwrap()
  assert_eq(
    sidebar_vis_before.view.background,
    sidebar_vis_after.view.background,
  )
  assert_true(
    preview_vis_before.view.background != preview_vis_after.view.background,
  )

  // Switch tab to Components Gallery and interact with fixed controls
  let gal_btn = host.node_by_testid("header-gallery-btn").unwrap()
  host.click(gal_btn)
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

  // Export & clipboard toast
  root.send(SetTab(Export))
  assert_true(host.node_by_testid("tab-content-export") is Some(_))
  let copy_btn = host.node_by_testid("copy-mbt-btn").unwrap()
  host.click(copy_btn)
  assert_true(host.clipboard_text().contains("studio_design_system"))
  assert_true(host.node_by_testid("studio-toast") is Some(_))

  // Open Seeds accordion section and edit accent hex + surface contrast slider
  root.send(ToggleSection("seeds"))
  let seed_accent = host.node_by_testid("seed-accent").unwrap()
  host.edit_text(seed_accent, "#ff3366")
  assert_eq(root.model().config.accent.to_hex().to_lower(), "#ff3366")

  let contrast_slider = host.node_by_testid("surface-contrast-slider").unwrap()
  host.change_num(contrast_slider, 80.0)
  assert_true((root.model().config.contrast - 80.0).abs() < 1.0e-6)

  root.dispose()
}
