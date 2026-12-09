///|
test "StudioCore builtin presets compute clean DesignSystemSpecs and OKLCH reduces L* spread" {
  let presets = @StudioCore.builtin_presets()
  // 5 Signature Styles + 4 HOLT Families + 2 Studio Presets
  assert_eq(presets.length(), 11)

  for p in presets {
    let snap = @StudioCore.compute_snapshot(p.config)
    assert_eq(snap.hues.length(), 6)
    assert_eq(snap.step500_pairs.length(), 6)
    assert_true(snap.audit_total >= 10)
    // Every accessible 50-900 ramp has 10 steps
    for h in snap.hues {
      assert_eq(h.accessible.length(), 10)
      assert_eq(h.naive_hsl.length(), 10)
    }
  }

  let glass = @StudioCore.compute_snapshot(
    @StudioCore.find_preset_config("cupertino-glass").unwrap(),
  )
  // OKLCH perceptual solver produces tight step-500 L* spread compared to naive HSL
  assert_true(glass.oklch_l_spread < glass.hsl_l_spread)

  let code = glass.config.to_moonbit_code()
  assert_true(code.contains("studio_design_system"))
  let css = glass.to_css_variables()
  assert_true(css.contains("--color-"))
  let js_out = glass.to_json_str()
  assert_true(js_out.contains("cupertino-glass"))
}
