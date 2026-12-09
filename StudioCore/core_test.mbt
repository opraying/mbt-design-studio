///|
test "StudioCore builtin presets compute clean DesignSystemSpecs and OKLCH reduces L* spread" {
  let presets = @StudioCore.builtin_presets()
  // 5 Signature Styles + 4 HOLT Families + 4 Studio Presets
  assert_eq(presets.length(), 13)

  for p in presets {
    let snap = @StudioCore.compute_snapshot(p.config)
    assert_eq(snap.hues.length(), 6)
    assert_eq(snap.step500_pairs.length(), 6)
    assert_eq(snap.semantic_slots.length(), 12)
    assert_eq(snap.fills.length(), 5)
    assert_true(snap.token_count >= 40)
    assert_true(snap.audit_total >= 10)
    for h in snap.hues {
      assert_eq(h.accessible.length(), 10)
      assert_eq(h.naive_hsl.length(), 10)
    }
  }

  let m3 = @StudioCore.compute_snapshot(
    @StudioCore.find_preset_config("material-tonal").unwrap(),
  )
  // OKLCH perceptual solver produces tight step-500 L* spread compared to naive HSL
  assert_true(m3.oklch_l_spread < m3.hsl_l_spread)
  // Preserves Material 3 radius_overrides + attached UiKit part recipes
  assert_true(m3.design.tokens.radii.get("card") == Some(16.0))
  assert_true(!m3.design.part_class("button.root.primary.md").is_empty())

  let code = m3.config.to_moonbit_code()
  assert_true(code.contains("studio_design_system"))
  let css = m3.to_css_variables()
  assert_true(css.contains("--color-"))
  let js_out = m3.to_json_str()
  assert_true(js_out.contains("material-tonal"))
}
