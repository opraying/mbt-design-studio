///|
/// Pure Design System Studio engine (`native+js`, zero FFI):
/// OKLCH + WCAG/APCA surface solver, 6-hue 50–900 accessible ramps,
/// Naive HSL vs OKLCH step-500 comparison + L* spread, semantic audit rows,
/// 5 Signature Styles, 4 HOLT Families, and classic Studio presets.

///|
pub(all) struct StudioConfig {
  name : String
  preset_id : String
  accent : @Colors.Color
  success : @Colors.Color
  warning : @Colors.Color
  danger : @Colors.Color
  info : @Colors.Color
  light_surface : @Colors.Color
  light_ink : @Colors.Color
  dark_surface : @Colors.Color
  dark_ink : @Colors.Color
  contrast : Double
  is_dark : Bool
  enforce_wcag : Bool
  target : @TailwindTokens.ContrastTarget
  shape : @TailwindTokens.ThemeShape
  type_scale : Double
  type_leading : Double
}

///|
pub(all) struct StudioPreset {
  id : String
  category : String
  name : String
  tagline : String
  accent_hex : String
  surface_hex : String
  config : StudioConfig
}

///|
pub(all) struct SwatchInfo {
  step : String
  hex : String
  on_hex : String
  oklch_l : Double
  wcag : Double
  apca : Double
  level : String
}

///|
pub(all) struct HueRamp {
  name : String
  seed_hex : String
  accessible : Array[SwatchInfo]
  naive_hsl : Array[SwatchInfo]
}

///|
pub(all) struct Step500Pair {
  name : String
  naive : SwatchInfo
  oklch : SwatchInfo
}

///|
pub(all) struct AuditRow {
  pair : String
  fg_hex : String
  bg_hex : String
  wcag : Double
  apca : Double
  level : String
  required : Double
  passed : Bool
}

///|
pub(all) struct StudioSnapshot {
  config : StudioConfig
  design : @TailwindTokens.DesignSystemSpec
  semantic_design : @TailwindTokens.DesignSystemSpec
  chrome_design : @TailwindTokens.DesignSystemSpec
  surface_hex : String
  ink_hex : String
  hues : Array[HueRamp]
  step500_pairs : Array[Step500Pair]
  oklch_l_spread : Double
  hsl_l_spread : Double
  audits : Array[AuditRow]
  audit_passed : Int32
  audit_total : Int32
}

///|
fn round1(x : Double) -> Double {
  (x * 10.0).round() / 10.0
}

///|
fn round2(x : Double) -> Double {
  (x * 100.0).round() / 100.0
}

///|
pub fn parse_hex_or(raw : String, fallback : @Colors.Color) -> @Colors.Color {
  match @Colors.Color::parse(raw.trim().to_owned()) {
    Some(c) => c
    None => fallback
  }
}

///|
pub fn slugify(s : String) -> String {
  let out = StringBuilder()
  let mut dash = false
  let mut len = 0
  for ch in s.to_lower() {
    if (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') {
      out.write_char(ch)
      dash = false
      len = len + 1
    } else if !dash && len > 0 {
      out.write_char('-')
      dash = true
      len = len + 1
    }
  }
  let r = out.to_string()
  let trimmed = if r.has_suffix("-") {
    r.clamped_view(start=0, end=r.length() - 1).to_owned()
  } else {
    r
  }
  if trimmed.is_empty() {
    "studio-theme"
  } else {
    trimmed
  }
}

///|
fn level_str(l : @ColorsDesign.WcagLevel) -> String {
  match l {
    @ColorsDesign.WcagLevel::Aaa => "AAA"
    @ColorsDesign.WcagLevel::Aa => "AA"
    @ColorsDesign.WcagLevel::AaLarge => "AA-Large"
    @ColorsDesign.WcagLevel::Fail => "Fail"
  }
}

///|
pub fn contrast_text_hex(bg : @Colors.Color) -> String {
  let white = @Colors.Color::rgb(r=255, g=255, b=255)
  let ink = @Colors.Color::rgb(r=16, g=16, b=20)
  let b = bg.to_rgba()
  if @ColorsDesign.contrast_apca(text=white.to_rgba(), bg=b).abs() >=
    @ColorsDesign.contrast_apca(text=ink.to_rgba(), bg=b).abs() {
    white.to_hex().to_lower()
  } else {
    ink.to_hex().to_lower()
  }
}

///|
fn swatch_from_color(
  step : String,
  c : @Colors.Color,
  bg : @Colors.Color,
) -> SwatchInfo {
  let rgba = c.to_rgba()
  let bg_rgba = bg.to_rgba()
  let ok = rgba.to_oklch()
  {
    step,
    hex: c.to_hex().to_lower(),
    on_hex: contrast_text_hex(c),
    oklch_l: round1(ok.l),
    wcag: round2(@ColorsDesign.wcag_contrast(rgba, bg_rgba)),
    apca: round1(@ColorsDesign.contrast_apca(text=rgba, bg=bg_rgba)),
    level: level_str(@ColorsDesign.wcag_level(rgba, bg_rgba)),
  }
}

///|
pub fn StudioConfig::seed(
  self : StudioConfig,
  dark : Bool,
  enforce_wcag : Bool,
) -> @ColorsDesign.ThemeSeed {
  {
    accent: self.accent,
    surface: if dark {
      self.dark_surface
    } else {
      self.light_surface
    },
    ink: if dark {
      self.dark_ink
    } else {
      self.light_ink
    },
    contrast: self.contrast,
    is_dark: dark,
    success: self.success,
    warning: self.warning,
    danger: self.danger,
    info: self.info,
    enforce_wcag,
  }
}

///|
pub fn StudioConfig::scheme(
  self : StudioConfig,
  dark : Bool,
  enforce_wcag : Bool,
) -> @ColorsDesign.SurfaceScheme {
  @TailwindTokens.solve_surface_scheme(
    self.seed(dark, enforce_wcag),
    target=self.target,
    surface=self.shape.surface,
  )
}

///|
fn preview_token_map(
  scheme : @ColorsDesign.SurfaceScheme,
  shape : @TailwindTokens.ThemeShape,
) -> Map[String, UInt32] {
  let m = @TailwindTokens.surface_scheme_to_token_map(scheme)
  @TailwindTokens.surface_edge_tokens(scheme, shape).each(fn(k, v) { m[k] = v })
  let pal = @TailwindTokens.SemanticPalette::from_scheme(scheme)
  m["surface"] = pal.surface
  m["panel"] = pal.panel
  m["raised"] = pal.raised
  m["inactive-accent"] = pal.inactive_accent
  @TailwindTokens.surface_material_tokens(scheme, shape).each(fn(k, v) {
    m[k] = v
  })
  m
}

///|
pub fn StudioConfig::to_design_spec(
  self : StudioConfig,
) -> @TailwindTokens.DesignSystemSpec {
  let name = slugify(self.name)
  let light = self.scheme(false, self.enforce_wcag)
  let dark = self.scheme(true, self.enforce_wcag)
  @TailwindTokens.shadcn_design_system()
  .extend_spec(name~, tokens_patch={
    ..@TailwindTokens.DesignTokensPatch::empty(),
    light: Some(preview_token_map(light, self.shape)),
    dark: Some(preview_token_map(dark, self.shape)),
  })
  .extend_spec(name~, tokens_patch=self.shape.to_patch())
  .extend_spec(name~, tokens_patch={
    ..@TailwindTokens.DesignTokensPatch::empty(),
    text_scale: Some(
      @TailwindTokens.scaled_text_scale(
        scale=self.type_scale,
        leading=self.type_leading,
      ),
    ),
  })
}

///|
pub fn StudioConfig::to_semantic_spec(
  self : StudioConfig,
) -> @TailwindTokens.DesignSystemSpec {
  let name = slugify(self.name)
  let light = self.scheme(false, self.enforce_wcag)
  let dark = self.scheme(true, self.enforce_wcag)
  @TailwindTokens.semantic_design_system(
    light_scheme=light,
    dark_scheme=dark,
    light=@TailwindTokens.SemanticPalette::from_scheme(light),
    dark=@TailwindTokens.SemanticPalette::from_scheme(dark),
    name~,
    shape=self.shape,
  )
}

///|
fn build_hue_ramp(
  name : String,
  seed : @Colors.Color,
  bg : @Colors.Color,
) -> HueRamp {
  let acc_scale = @ColorsDesign.generate_accessible_scale(
    seed.to_rgba(),
    bg.to_rgba(),
    name~,
  )
  let accessible : Array[SwatchInfo] = []
  for step in acc_scale.steps {
    accessible.push(swatch_from_color(step.name, step.color, bg))
  }
  let naive_colors = @ColorsDesign.hsl_naive_scale(seed.to_rgba(), steps=10)
  let step_names = [
    "50", "100", "200", "300", "400", "500", "600", "700", "800", "900",
  ]
  let naive_hsl : Array[SwatchInfo] = []
  for i, col in naive_colors {
    naive_hsl.push(swatch_from_color(step_names[i], col, bg))
  }
  { name, seed_hex: seed.to_hex().to_lower(), accessible, naive_hsl, }
}

///|
fn l_spread(values : Array[Double]) -> Double {
  if values.is_empty() {
    return 0.0
  }
  let mut lo = values[0]
  let mut hi = values[0]
  for v in values {
    if v < lo {
      lo = v
    }
    if v > hi {
      hi = v
    }
  }
  round1(hi - lo)
}

///|
pub fn compute_snapshot(cfg : StudioConfig) -> StudioSnapshot {
  let scheme = cfg.scheme(cfg.is_dark, cfg.enforce_wcag)
  let active_seed = {
    ..cfg.seed(cfg.is_dark, cfg.enforce_wcag),
    surface: scheme.seed.surface,
    ink: scheme.seed.ink,
  }
  let surface = active_seed.surface
  let ink = active_seed.ink
  let design = cfg.to_design_spec()
  let semantic_design = cfg.to_semantic_spec()
  let chrome_design = @TailwindTokens.shadcn_design_system()

  let hues = [
    build_hue_ramp("Accent", active_seed.accent, surface),
    build_hue_ramp("Success", active_seed.success, surface),
    build_hue_ramp("Warning", active_seed.warning, surface),
    build_hue_ramp("Danger", active_seed.danger, surface),
    build_hue_ramp("Info", active_seed.info, surface),
    build_hue_ramp("Neutral", ink, surface),
  ]

  let step500_pairs : Array[Step500Pair] = []
  let oklch_ls : Array[Double] = []
  let hsl_ls : Array[Double] = []
  for h in hues {
    if h.accessible.length() > 5 && h.naive_hsl.length() > 5 {
      let ok500 = h.accessible[5]
      let hsl500 = h.naive_hsl[5]
      step500_pairs.push({ name: h.name, naive: hsl500, oklch: ok500, })
      oklch_ls.push(ok500.oklch_l)
      hsl_ls.push(hsl500.oklch_l)
    }
  }

  let audits : Array[AuditRow] = []
  let mut passed_count : Int32 = 0
  let audit_list = @TailwindTokens.audit_for_target(scheme, cfg.target)
  for e in audit_list {
    if e.passed {
      passed_count += 1
    }
    audits.push({
      pair: e.pair,
      fg_hex: e.fg.to_hex().to_lower(),
      bg_hex: e.bg.to_hex().to_lower(),
      wcag: round2(e.wcag),
      apca: round1(e.apca),
      level: level_str(e.level),
      required: round2(e.required),
      passed: e.passed,
    })
  }

  {
    config: cfg,
    design,
    semantic_design,
    chrome_design,
    surface_hex: surface.to_hex().to_lower(),
    ink_hex: ink.to_hex().to_lower(),
    hues,
    step500_pairs,
    oklch_l_spread: l_spread(oklch_ls),
    hsl_l_spread: l_spread(hsl_ls),
    audits,
    audit_passed: passed_count,
    audit_total: audit_list.length(),
  }
}

///|
pub fn config_from_recipe(r : @TailwindTokens.StyleRecipe) -> StudioConfig {
  {
    name: r.name,
    preset_id: r.id,
    accent: r.light_seed.accent,
    success: r.light_seed.success,
    warning: r.light_seed.warning,
    danger: r.light_seed.danger,
    info: r.light_seed.info,
    light_surface: r.light_seed.surface,
    light_ink: r.light_seed.ink,
    dark_surface: r.dark_seed.surface,
    dark_ink: r.dark_seed.ink,
    contrast: r.light_seed.contrast,
    is_dark: r.prefers_dark,
    enforce_wcag: r.light_seed.enforce_wcag,
    target: r.target,
    shape: r.shape,
    type_scale: r.type_scale,
    type_leading: r.type_leading,
  }
}

///|
pub fn config_from_holt_family(
  family : @TailwindTokens.SemanticFamily,
  dark~ : Bool = false,
) -> StudioConfig {
  let lpal = @TailwindTokens.semantic_family_palette(family, dark=false)
  let dpal = @TailwindTokens.semantic_family_palette(family, dark=true)
  let base = config_from_recipe(@TailwindTokens.cupertino_glass_recipe())
  let name = match family {
    Apple => "HOLT Apple"
    Neutral => "HOLT Neutral"
    Synth => "HOLT Synth"
    Terminal => "HOLT Terminal"
  }
  let shape : @TailwindTokens.ThemeShape = {
    ..base.shape,
    corner_curve: family.corner_curve(),
    surface: match family {
      Apple => @TailwindTokens.SurfaceStyle::Glass
      Neutral => @TailwindTokens.SurfaceStyle::Soft
      Synth => @TailwindTokens.SurfaceStyle::Tactile
      Terminal => @TailwindTokens.SurfaceStyle::Pixel
    },
  }
  {
    ..base,
    name,
    preset_id: "holt-" + family.name(),
    accent: @Colors.Color::from_packed(lpal.accent),
    success: @Colors.Color::from_packed(lpal.success),
    danger: @Colors.Color::from_packed(lpal.danger),
    light_surface: @Colors.Color::from_packed(lpal.canvas),
    light_ink: @Colors.Color::from_packed(lpal.label),
    dark_surface: @Colors.Color::from_packed(dpal.canvas),
    dark_ink: @Colors.Color::from_packed(dpal.label),
    is_dark: dark || lpal == dpal,
    shape,
  }
}

///|
pub fn builtin_presets() -> Array[StudioPreset] {
  let out : Array[StudioPreset] = []
  for r in @TailwindTokens.style_recipes() {
    let cfg = config_from_recipe(r)
    out.push({
      id: r.id,
      category: "Signature Styles",
      name: r.name,
      tagline: r.tagline,
      accent_hex: cfg.accent.to_hex().to_lower(),
      surface_hex: cfg.light_surface.to_hex().to_lower(),
      config: cfg,
    })
  }
  for
    family in [
      @TailwindTokens.SemanticFamily::Apple,
      @TailwindTokens.SemanticFamily::Neutral,
      @TailwindTokens.SemanticFamily::Synth,
      @TailwindTokens.SemanticFamily::Terminal,
    ] {
    let cfg = config_from_holt_family(family)
    out.push({
      id: cfg.preset_id,
      category: "HOLT Families",
      name: cfg.name,
      tagline: "App shell · " + family.corner_curve().name(),
      accent_hex: cfg.accent.to_hex().to_lower(),
      surface_hex: cfg.light_surface.to_hex().to_lower(),
      config: cfg,
    })
  }
  let base_stripe = {
    ..config_from_recipe(@TailwindTokens.material_tonal_recipe()),
    name: "Stripe Indigo",
    preset_id: "stripe-indigo",
    accent: parse_hex_or("#635bff", @Colors.Color::rgb(r=99, g=91, b=255)),
    light_surface: parse_hex_or(
      "#ffffff",
      @Colors.Color::rgb(r=255, g=255, b=255),
    ),
    light_ink: parse_hex_or("#0a2540", @Colors.Color::rgb(r=10, g=37, b=64)),
    shape: @TailwindTokens.ThemeShape::new(
      surface=@TailwindTokens.SurfaceStyle::Soft,
    ),
  }
  let base_codex = {
    ..base_stripe,
    name: "Codex Slate",
    preset_id: "codex-slate",
    accent: parse_hex_or("#0969da", @Colors.Color::rgb(r=9, g=105, b=218)),
    light_surface: parse_hex_or(
      "#f6f8fa",
      @Colors.Color::rgb(r=246, g=248, b=250),
    ),
    light_ink: parse_hex_or("#1f2328", @Colors.Color::rgb(r=31, g=35, b=40)),
  }
  for
    pair in [
      (base_stripe, "WCAG + APCA Flagship"),
      (base_codex, "Desktop Studio"),
    ] {
    let cfg = pair.0
    out.push({
      id: cfg.preset_id,
      category: "Studio Presets",
      name: cfg.name,
      tagline: pair.1,
      accent_hex: cfg.accent.to_hex().to_lower(),
      surface_hex: cfg.light_surface.to_hex().to_lower(),
      config: cfg,
    })
  }
  out
}

///|
pub fn find_preset_config(id : String) -> StudioConfig? {
  for p in builtin_presets() {
    if p.id == id {
      return Some(p.config)
    }
  }
  None
}

///|
pub fn default_config() -> StudioConfig {
  find_preset_config("cupertino-glass").unwrap_or_else(fn() {
    config_from_recipe(@TailwindTokens.cupertino_glass_recipe())
  })
}
