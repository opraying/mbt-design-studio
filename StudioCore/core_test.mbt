///|
test "StudioCore builtin presets compute clean DesignSystemSpecs and OKLCH reduces L* spread" {
  let presets = @StudioCore.builtin_presets()
  // 5 Signature Styles + 4 HOLT Families + 7 Studio Presets
  assert_eq(presets.length(), 16)

  for p in presets {
    let snap = @StudioCore.compute_snapshot(p.config)
    assert_eq(snap.hues.length(), 6)
    assert_eq(snap.step500_pairs.length(), 6)
    assert_eq(snap.semantic_slots.length(), 12)
    assert_eq(snap.fills.length(), 5)
    assert_eq(snap.accent_matrix.length(), 10)
    assert_true(snap.token_entries.length() >= 30)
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

  // Pinned slot overrides semantic_slots and active preview tokens
  let pinned : Map[String, String] = Map([("accent", "#112233")])
  let pinned_snap = @StudioCore.compute_snapshot({
    ..m3.config,
    pinned_slots: pinned,
  })
  assert_true(
    pinned_snap.semantic_slots.any(fn(s) { s.0 == "accent" && s.1 == "#112233" }),
  )
  assert_true(
    pinned_snap.design.tokens.light.get("primary") ==
    Some(@TailwindTokens.RgbaColor::rgba(17, 34, 51).to_u32()),
  )

  // CVD simulation shifts pure red under protanopia
  let red = @Colors.Color::rgb(r=225, g=29, b=72)
  let protan = @StudioCore.apply_cvd_color(red, "protanopia", 1.0)
  assert_true(protan != red)
  assert_eq(@StudioCore.cvd_previews("#e11d48").length(), 4)

  let code = m3.config.to_moonbit_code()
  assert_true(code.contains("studio_design_system"))
  let css = m3.to_css_variables()
  assert_true(css.contains("--color-"))
  let js_out = m3.to_json_str()
  assert_true(js_out.contains("material-tonal"))
  let holt_out = m3.to_holt_json_str()
  assert_true(holt_out.contains("material-tonal"))
  assert_true(m3.config.import_from_json(holt_out) is Some(_))
}
