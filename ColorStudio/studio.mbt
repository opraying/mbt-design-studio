/// - **Overlay**: builder-values — JS-target MoonBit bridge powering the Color System Studio (v3) HTML demo.
///
/// Every number the page shows (scales, contrast, audits, design tokens, the
/// Tailwind CSS of the page itself, and every export format) is computed here.

///|
priv struct StudioConfig {
  name : String
  accent : @Colors.Color
  light_surface : @Colors.Color
  light_ink : @Colors.Color
  dark_surface : @Colors.Color
  dark_ink : @Colors.Color
  contrast : Double
  is_dark : Bool
  enforce_wcag : Bool
  success : @Colors.Color
  warning : @Colors.Color
  danger : @Colors.Color
  info : @Colors.Color
  target : @TailwindTokens.ContrastTarget
  cvd : @ColorsDesign.ColorVisionDeficiency?
  cvd_severity : Double
  shape : @TailwindTokens.ThemeShape
  /// Explicit `control` / `card` / `panel` radii (px) layered over the shape ladder.
  radius_overrides : Map[String, Double]
  border_card : Double?
  border_control : Double?
  type_scale : Double
  type_leading : Double
  durations : Map[String, Double]
  springs : Map[String, (Double, Double, Double)]
  /// Pinned app-shell palette slots per appearance (slot name -> color).
  pins_light : Map[String, @Colors.Color]
  pins_dark : Map[String, @Colors.Color]
  /// Dark-appearance replacements for the shared `accent` / semantic seeds.
  dark_seeds : Map[String, @Colors.Color]
}

///|
fn parse_hex_or(s : String, fallback : @Colors.Color) -> @Colors.Color {
  match @Colors.Color::parse(s) {
    Some(c) => c
    None => fallback
  }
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
fn round3(x : Double) -> Double {
  (x * 1000.0).round() / 1000.0
}

///|
fn obj_get_str(m : Map[String, Json], k : String, d : String) -> String {
  match m.get(k) {
    Some(String(s)) => s
    _ => d
  }
}

///|
fn obj_get_num(m : Map[String, Json], k : String, d : Double) -> Double {
  match m.get(k) {
    Some(Number(n, ..)) => if n == n { n } else { d }
    _ => d
  }
}

///|
fn obj_get_bool(m : Map[String, Json], k : String, d : Bool) -> Bool {
  match m.get(k) {
    Some(True) => true
    Some(False) => false
    _ => d
  }
}

///|
fn obj_get_obj(m : Map[String, Json], k : String) -> Map[String, Json] {
  match m.get(k) {
    Some(Object(o)) => o
    _ => Map([])
  }
}

///|
fn obj_get_opt_num(
  m : Map[String, Json],
  k : String,
  lo : Double,
  hi : Double,
) -> Double? {
  match m.get(k) {
    Some(Number(n, ..)) => if n == n { Some(n.max(lo).min(hi)) } else { None }
    _ => None
  }
}

///|
let spring_names : Array[String] = [
  "snappy", "bouncy", "gentle", "smooth", "interactive",
]

///|
let duration_names : Array[String] = ["fast", "normal", "slow", "curtain"]

///|
/// Duration (ms) a token falls back to when the config leaves it out; the
/// stage `curtain` is off unless a style turns it on.
fn default_duration(k : String) -> Double {
  if k == "curtain" {
    0.0
  } else {
    @TailwindTokens.default_design_tokens().durations.get(k).unwrap_or(150.0)
  }
}

///|
fn parse_durations(m : Map[String, Json]) -> Map[String, Double] {
  let out : Map[String, Double] = Map([])
  for k in duration_names {
    out[k] = obj_get_num(m, k, default_duration(k)).max(0.0).min(2000.0)
  }
  out
}

///|
fn parse_springs(
  m : Map[String, Json],
) -> Map[String, (Double, Double, Double)] {
  let defaults = @TailwindTokens.default_design_tokens().springs
  let out : Map[String, (Double, Double, Double)] = Map([])
  for k in spring_names {
    let d = defaults.get(k).unwrap_or((170.0, 26.0, 1.0))
    out[k] = match m.get(k) {
      Some(
        Array(
          [Number(stiffness, ..), Number(damping, ..), Number(mass, ..), ..],
        ),
      ) =>
        if stiffness == stiffness && damping == damping && mass == mass {
          (
            stiffness.max(10.0).min(3000.0),
            damping.max(1.0).min(200.0),
            mass.max(0.1).min(10.0),
          )
        } else {
          d
        }
      _ => d
    }
  }
  out
}

///|
fn parse_pins(m : Map[String, Json]) -> Map[String, @Colors.Color] {
  let out : Map[String, @Colors.Color] = Map([])
  for slot in @TailwindTokens.semantic_slot_names() {
    match m.get(slot) {
      Some(String(s)) =>
        match @Colors.Color::parse(s) {
          Some(c) => out[slot] = c
          None => ()
        }
      _ => ()
    }
  }
  out
}

///|
let shared_seed_names : Array[String] = [
  "accent", "success", "warning", "danger", "info",
]

///|
fn parse_dark_seeds(dark : Map[String, Json]) -> Map[String, @Colors.Color] {
  let out : Map[String, @Colors.Color] = Map([])
  for k in shared_seed_names {
    match dark.get(k) {
      Some(String(s)) =>
        match @Colors.Color::parse(s) {
          Some(c) => out[k] = c
          None => ()
        }
      _ => ()
    }
  }
  out
}

///|
fn parse_cvd(s : String) -> @ColorsDesign.ColorVisionDeficiency? {
  match s {
    "protanopia" => Some(@ColorsDesign.ColorVisionDeficiency::Protanopia)
    "deuteranopia" => Some(@ColorsDesign.ColorVisionDeficiency::Deuteranopia)
    "tritanopia" => Some(@ColorsDesign.ColorVisionDeficiency::Tritanopia)
    "achromatopsia" => Some(@ColorsDesign.ColorVisionDeficiency::Achromatopsia)
    _ => None
  }
}

///|
fn slugify(s : String) -> String {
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
  if trimmed.length() == 0 {
    "studio-theme"
  } else {
    trimmed
  }
}

///|
fn parse_config(config_json : String) -> StudioConfig {
  let parsed : Json? = Some(@json.parse(config_json)) catch { _ => None }
  let root : Map[String, Json] = match parsed {
    Some(Object(m)) => m
    _ => Map([])
  }
  let light = obj_get_obj(root, "light")
  let dark = obj_get_obj(root, "dark")
  let shape = obj_get_obj(root, "shape")
  let type_ = obj_get_obj(root, "type")
  let motion = obj_get_obj(root, "motion")
  let semantic = obj_get_obj(root, "semantic")
  let radii_in = obj_get_obj(shape, "radii")
  let radius_overrides : Map[String, Double] = Map([])
  for k in ["control", "card", "panel"] {
    match obj_get_opt_num(radii_in, k, 0.0, 64.0) {
      Some(v) => radius_overrides[k] = v
      None => ()
    }
  }
  let corner = match
    @TailwindTokens.CornerCurve::parse(
      obj_get_str(shape, "cornerCurve", "circular"),
    ) {
    Some(c) => c
    None => @TailwindTokens.CornerCurve::Circular
  }
  {
    name: obj_get_str(root, "name", "Studio Theme"),
    accent: parse_hex_or(
      obj_get_str(root, "accent", ""),
      @Colors.Color::rgb(r=99, g=91, b=255),
    ),
    light_surface: parse_hex_or(
      obj_get_str(light, "surface", ""),
      @Colors.Color::rgb(r=255, g=255, b=255),
    ),
    light_ink: parse_hex_or(
      obj_get_str(light, "ink", ""),
      @Colors.Color::rgb(r=10, g=37, b=64),
    ),
    dark_surface: parse_hex_or(
      obj_get_str(dark, "surface", ""),
      @Colors.Color::rgb(r=17, g=19, b=24),
    ),
    dark_ink: parse_hex_or(
      obj_get_str(dark, "ink", ""),
      @Colors.Color::rgb(r=241, g=245, b=249),
    ),
    contrast: obj_get_num(root, "contrast", 55.0).max(0.0).min(100.0),
    is_dark: obj_get_bool(root, "isDark", false),
    enforce_wcag: obj_get_bool(root, "enforceWcag", true),
    success: parse_hex_or(
      obj_get_str(root, "success", ""),
      @Colors.Color::rgb(r=22, g=163, b=74),
    ),
    warning: parse_hex_or(
      obj_get_str(root, "warning", ""),
      @Colors.Color::rgb(r=217, g=119, b=6),
    ),
    danger: parse_hex_or(
      obj_get_str(root, "danger", ""),
      @Colors.Color::rgb(r=225, g=29, b=72),
    ),
    info: parse_hex_or(
      obj_get_str(root, "info", ""),
      @Colors.Color::rgb(r=124, g=58, b=237),
    ),
    target: @TailwindTokens.ContrastTarget::parse(
      obj_get_str(root, "target", "aa"),
    ),
    cvd: parse_cvd(obj_get_str(root, "cvd", "none")),
    cvd_severity: (obj_get_num(root, "cvdSeverity", 100.0) / 100.0)
    .max(0.0)
    .min(1.0),
    shape: @TailwindTokens.ThemeShape::new(
      spacing_unit=obj_get_num(shape, "spacingUnit", 4.0),
      radius_style=@TailwindTokens.RadiusStyle::parse(
        obj_get_str(shape, "radiusStyle", "default"),
      ),
      radius_scale=obj_get_num(shape, "radiusScale", 1.0),
      corner_curve=corner,
      border_width=obj_get_num(shape, "borderWidth", 1.0),
      font_sans=obj_get_str(
        shape, "fontSans", @TailwindTokens.default_font_sans,
      ),
      font_mono=obj_get_str(
        shape, "fontMono", @TailwindTokens.default_font_mono,
      ),
      shadow_strength=obj_get_num(shape, "shadowStrength", 1.0),
      surface=@TailwindTokens.SurfaceStyle::parse(
        obj_get_str(shape, "surface", "soft"),
      ),
      depth=obj_get_num(shape, "depth", 4.0),
      texture=@TailwindTokens.SurfaceTexture::parse(
        obj_get_str(shape, "texture", "plain"),
      ),
      texture_strength=obj_get_num(shape, "textureStrength", 1.0),
    ),
    radius_overrides,
    border_card: obj_get_opt_num(shape, "borderCard", 0.0, 8.0),
    border_control: obj_get_opt_num(shape, "borderControl", 0.0, 8.0),
    type_scale: obj_get_num(type_, "scale", 1.0).max(0.75).min(1.5),
    type_leading: obj_get_num(type_, "leading", 1.0).max(0.8).min(1.4),
    durations: parse_durations(obj_get_obj(motion, "durations")),
    springs: parse_springs(obj_get_obj(motion, "springs")),
    pins_light: parse_pins(obj_get_obj(semantic, "light")),
    pins_dark: parse_pins(obj_get_obj(semantic, "dark")),
    dark_seeds: parse_dark_seeds(dark),
  }
}

///|
fn StudioConfig::seed(
  self : StudioConfig,
  dark : Bool,
  enforce_wcag : Bool,
) -> @ColorsDesign.ThemeSeed {
  let shared = fn(k : String, light : @Colors.Color) -> @Colors.Color {
    if dark {
      self.dark_seeds.get(k).unwrap_or(light)
    } else {
      light
    }
  }
  {
    accent: shared("accent", self.accent),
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
    success: shared("success", self.success),
    warning: shared("warning", self.warning),
    danger: shared("danger", self.danger),
    info: shared("info", self.info),
    enforce_wcag,
  }
}

///|
fn StudioConfig::pins(
  self : StudioConfig,
  dark : Bool,
) -> Map[String, @Colors.Color] {
  if dark {
    self.pins_dark
  } else {
    self.pins_light
  }
}

///|
/// The solved scheme for one appearance, with pinned app-shell slots that have a
/// direct scheme counterpart written back so the audit measures what ships.
fn StudioConfig::scheme(
  self : StudioConfig,
  dark : Bool,
  enforce_wcag : Bool,
) -> @ColorsDesign.SurfaceScheme {
  let s = @TailwindTokens.solve_surface_scheme(
    self.seed(dark, enforce_wcag),
    target=self.target,
    surface=self.shape.surface,
  )
  let pins = self.pins(dark)
  if pins.length() == 0 {
    return s
  }
  let pick = fn(slot : String, d : @Colors.Color) -> @Colors.Color {
    pins.get(slot).unwrap_or(d)
  }
  let accent = pick("accent", s.accent)
  let on_accent = pick("on_accent", s.on_accent)
  let label = pick("label", s.text_primary)
  let muted = pick("muted", s.text_secondary)
  {
    ..s,
    accent,
    button_primary: accent,
    on_accent,
    on_button_primary: on_accent,
    text_primary: label,
    icon_primary: label,
    text_secondary: muted,
    icon_secondary: muted,
    border: pick("border", s.border),
    danger: pick("danger", s.danger),
    success: pick("success", s.success),
  }
}

///|
/// app-shell palette for one appearance: derived from the scheme, then pinned slots.
fn StudioConfig::semantic_palette(
  self : StudioConfig,
  scheme : @ColorsDesign.SurfaceScheme,
  dark : Bool,
) -> @TailwindTokens.SemanticPalette {
  let mut pal = @TailwindTokens.SemanticPalette::from_scheme(scheme)
  for slot, c in self.pins(dark) {
    pal = pal.with_slot(slot, color_u32(c))
  }
  pal
}

///|
fn color_u32(c : @Colors.Color) -> UInt32 {
  @Colors.rgba_u32(c.r(), c.g(), c.b(), a=c.a())
}

///|
/// shadcn-flavored preview tokens with the app-shell surface ladder overlaid, so
/// `bg-canvas` / `bg-surface` / `bg-panel` / `bg-raised` and
/// `inactive-accent` mean the same thing here as in an app shell.
fn StudioConfig::preview_tokens(
  self : StudioConfig,
  scheme : @ColorsDesign.SurfaceScheme,
  dark : Bool,
) -> Map[String, UInt32] {
  let m = @TailwindTokens.surface_scheme_to_token_map(scheme)
  @TailwindTokens.surface_edge_tokens(scheme, self.shape).each(fn(k, v) {
    m[k] = v
  })
  let pal = self.semantic_palette(scheme, dark)
  let pins = self.pins(dark)
  m["surface"] = pal.surface
  m["panel"] = pal.panel
  m["raised"] = pal.raised
  m["inactive-accent"] = pal.inactive_accent
  // Style materials (tonal roles, translucent glass, lifted layers) win over
  // the derived ladder; explicit pins below still win over them.
  @TailwindTokens.surface_material_tokens(scheme, self.shape).each(fn(k, v) {
    m[k] = v
  })
  if pins.contains("canvas") {
    m["canvas"] = pal.canvas
    m["background"] = pal.canvas
  }
  if pins.contains("surface") {
    m["card"] = pal.surface
    m["field"] = pal.surface
  }
  if pins.contains("panel") {
    m["secondary"] = pal.panel
    m["sidebar"] = pal.panel
    m["surface-under"] = pal.panel
    m["control"] = pal.panel
  }
  if pins.contains("raised") {
    m["elevated"] = pal.raised
    m["popover"] = pal.raised
    m["muted"] = pal.raised
    m["hover"] = pal.raised
  }
  if pins.contains("border") {
    m["line"] = pal.border
    m["input"] = pal.border
  }
  m
}

///|
/// Non-color dimensions `ThemeShape` does not model: explicit radii, per-role
/// border widths, the scaled type ramp, durations, and springs.
fn StudioConfig::extra_patch(
  self : StudioConfig,
) -> @TailwindTokens.DesignTokensPatch {
  let bw = self.shape.border_width
  {
    ..@TailwindTokens.DesignTokensPatch::empty(),
    radii: Some(self.radius_overrides),
    border_widths: Some(
      Map([
        ("default", bw),
        ("card", self.border_card.unwrap_or(bw)),
        ("control", self.border_control.unwrap_or(bw)),
      ]),
    ),
    text_scale: Some(
      @TailwindTokens.scaled_text_scale(
        scale=self.type_scale,
        leading=self.type_leading,
      ),
    ),
    durations: Some(self.durations),
    springs: Some(self.springs),
  }
}

///|
/// The preview / Tailwind-export spec (shadcn token names).
fn StudioConfig::spec(self : StudioConfig) -> @TailwindTokens.DesignSystemSpec {
  let name = slugify(self.name)
  let light = self.scheme(false, self.enforce_wcag)
  let dark = self.scheme(true, self.enforce_wcag)
  @TailwindTokens.shadcn_design_system()
  .extend_spec(name~, tokens_patch={
    ..@TailwindTokens.DesignTokensPatch::empty(),
    light: Some(self.preview_tokens(light, false)),
    dark: Some(self.preview_tokens(dark, true)),
  })
  .extend_spec(name~, tokens_patch=self.shape.to_patch())
  .extend_spec(name~, tokens_patch=self.extra_patch())
}

///|
/// The app-shell export spec (app-shell token names: `accent` is the fill, `muted` is text).
fn StudioConfig::semantic_spec(
  self : StudioConfig,
) -> @TailwindTokens.DesignSystemSpec {
  let name = slugify(self.name)
  let light = self.scheme(false, self.enforce_wcag)
  let dark = self.scheme(true, self.enforce_wcag)
  @TailwindTokens.semantic_design_system(
    light_scheme=light,
    dark_scheme=dark,
    light=self.semantic_palette(light, false),
    dark=self.semantic_palette(dark, true),
    name~,
    shape=self.shape,
  ).extend_spec(name~, tokens_patch=self.extra_patch())
}

///|
fn mbt_ident(slug : String) -> String {
  let out = StringBuilder()
  for ch in slug {
    if (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') {
      out.write_char(ch)
    } else {
      out.write_char('_')
    }
  }
  let s = out.to_string()
  match s.get_char(0) {
    Some(c) if c >= 'a' && c <= 'z' => s + "_design_system"
    _ => "theme_" + s + "_design_system"
  }
}

///|
fn StudioConfig::display(
  self : StudioConfig,
  c : @Colors.Color,
) -> @Colors.Color {
  match self.cvd {
    Some(kind) =>
      @ColorsDesign.simulate_cvd(c.to_rgba(), kind, severity=self.cvd_severity).to_color()
    None => c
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
fn on_color(bg : @Colors.Color) -> @Colors.Color {
  let white = @Colors.Color::rgb(r=255, g=255, b=255)
  let ink = @Colors.Color::rgb(r=16, g=16, b=20)
  // Swatch labels cannot move their background, so pick whichever of white
  // or ink APCA rates more legible (perceptual, unlike a WCAG 2.1 ratio race).
  let b = bg.to_rgba()
  if @ColorsDesign.contrast_apca(text=white.to_rgba(), bg=b).abs() >=
    @ColorsDesign.contrast_apca(text=ink.to_rgba(), bg=b).abs() {
    white
  } else {
    ink
  }
}

///|
/// Full colorimetric description of `c` measured against `bg`.
fn color_info(
  c : @Colors.Color,
  bg : @Colors.Color,
  cfg : StudioConfig,
) -> Map[String, Json] {
  let rgba = c.to_rgba()
  let bg_rgba = bg.to_rgba()
  let ok = rgba.to_oklch()
  let lab = rgba.to_lab()
  let display = cfg.display(c)
  Map([
    ("hex", Json::string(c.to_hex())),
    ("displayHex", Json::string(display.to_hex())),
    ("onHex", Json::string(on_color(display).to_hex())),
    ("oklchCss", Json::string(rgba.to_css_oklch())),
    ("rgbCss", Json::string(rgba.to_css())),
    ("hslCss", Json::string(rgba.to_css_hsl())),
    ("labCss", Json::string(rgba.to_css_lab())),
    ("oklchL", Json::number(round2(ok.l))),
    ("oklchC", Json::number(round3(ok.c))),
    ("oklchH", Json::number(round1(ok.h))),
    ("labL", Json::number(round2(lab.l))),
    ("labA", Json::number(round2(lab.a))),
    ("labB", Json::number(round2(lab.b))),
    ("wcag", Json::number(round2(@ColorsDesign.wcag_contrast(rgba, bg_rgba)))),
    (
      "apca",
      Json::number(round1(@ColorsDesign.contrast_apca(text=rgba, bg=bg_rgba))),
    ),
    ("level", Json::string(level_str(@ColorsDesign.wcag_level(rgba, bg_rgba)))),
  ])
}

///|
fn hue_row_json(
  name : String,
  seed : @Colors.Color,
  bg : @Colors.Color,
  cfg : StudioConfig,
) -> Json {
  let acc_scale = @ColorsDesign.generate_accessible_scale(
    seed.to_rgba(),
    bg.to_rgba(),
    name~,
  )
  let acc_steps : Array[Json] = []
  for step in acc_scale.steps {
    let m = color_info(step.color, bg, cfg)
    m["name"] = Json::string(step.name)
    m["targetContrast"] = Json::number(round2(step.target_contrast))
    acc_steps.push(Json::object(m))
  }
  let naive = @ColorsDesign.hsl_naive_scale(seed.to_rgba(), steps=10)
  let naive_steps : Array[Json] = []
  let step_names = [
    "50", "100", "200", "300", "400", "500", "600", "700", "800", "900",
  ]
  for i, col in naive {
    let m = color_info(col, bg, cfg)
    m["name"] = Json::string(step_names[i])
    naive_steps.push(Json::object(m))
  }
  Json::object(
    Map([
      ("name", Json::string(name)),
      ("seedHex", Json::string(seed.to_hex())),
      ("displaySeedHex", Json::string(cfg.display(seed).to_hex())),
      ("accessible", Json::array(acc_steps)),
      ("naiveHsl", Json::array(naive_steps)),
    ]),
  )
}

///|
fn token_vars_css(
  selector : String,
  tokens : Map[String, UInt32],
  is_dark : Bool,
  map_color : (@Colors.Color) -> @Colors.Color,
) -> String {
  let out = StringBuilder(capacity=4096)
  out.write_string(selector)
  out.write_string(" {\n  color-scheme: ")
  out.write_string(if is_dark { "dark" } else { "light" })
  out.write_string(";\n")
  let keys = tokens.keys().collect()
  keys.sort()
  for k in keys {
    let css = map_color(@Colors.Color::from_packed(tokens[k]))
      .to_rgba()
      .to_css_oklch()
    out.write_string("  --color-")
    out.write_string(k)
    out.write_string(": ")
    out.write_string(css)
    out.write_string(";\n  --")
    out.write_string(k)
    out.write_string(": ")
    out.write_string(css)
    out.write_string(";\n")
  }
  out.write_string("}\n")
  out.to_string()
}

///|
/// Press offsets (px) and free-form style vars of `spec` as custom properties.
fn style_vars_css(
  selector : String,
  spec : @TailwindTokens.DesignSystemSpec,
) -> String {
  let out = StringBuilder()
  out.write_string(selector)
  out.write_string(" {\n")
  for k in ["lift-x", "lift-y", "press-x", "press-y"] {
    let v = spec.tokens.numbers.get(k).unwrap_or(0.0)
    out.write_string("  --\{k}: \{v}px;\n")
  }
  let curtain = spec.tokens.durations.get("curtain").unwrap_or(0.0)
  out.write_string("  --duration-curtain: \{curtain}ms;\n")
  spec.write_vars_css(out)
  out.write_string("}\n")
  out.to_string()
}

///|
fn corner_shape_css(curve : @TailwindTokens.CornerCurve) -> String {
  match curve {
    @TailwindTokens.CornerCurve::Circular => "round"
    @TailwindTokens.CornerCurve::Continuous => "squircle"
    @TailwindTokens.CornerCurve::Bevel => "bevel"
    @TailwindTokens.CornerCurve::Square => "square"
  }
}

///|
fn mbt_double(x : Double) -> String {
  let s = round2(x).to_string()
  if s.contains(".") || s.contains("e") {
    s
  } else {
    s + ".0"
  }
}

///|
fn mbt_string(s : String) -> String {
  let out = StringBuilder()
  out.write_char('"')
  for ch in s {
    match ch {
      '"' => out.write_string("\\\"")
      '\\' => out.write_string("\\\\")
      '\n' | '\r' | '\t' => out.write_char(' ')
      _ => out.write_char(ch)
    }
  }
  out.write_char('"')
  out.to_string()
}

///|
fn mbt_color(c : @Colors.Color) -> String {
  "@Colors.Color::rgb(r=\{c.r()}, g=\{c.g()}, b=\{c.b()})"
}

///|
fn mbt_seed(cfg : StudioConfig, dark : Bool) -> String {
  let ctor = if dark { "dark" } else { "light" }
  let s = cfg.seed(dark, cfg.enforce_wcag)
  "  let \{ctor}_seed = @ColorsDesign.ThemeSeed::\{ctor}(\n" +
  "    accent=\{mbt_color(s.accent)},\n" +
  "    surface=\{mbt_color(s.surface)},\n" +
  "    ink=\{mbt_color(s.ink)},\n" +
  "    contrast=\{mbt_double(s.contrast)},\n" +
  "    success=\{mbt_color(s.success)},\n" +
  "    warning=\{mbt_color(s.warning)},\n" +
  "    danger=\{mbt_color(s.danger)},\n" +
  "    info=\{mbt_color(s.info)},\n" +
  "    enforce_wcag=\{s.enforce_wcag},\n" +
  "  )\n"
}

///|
fn moonbit_snippet(cfg : StudioConfig) -> String {
  let sh = cfg.shape
  let radius_ctor = match sh.radius_style {
    @TailwindTokens.RadiusStyle::Sharp => "Sharp"
    @TailwindTokens.RadiusStyle::Default => "Default"
    @TailwindTokens.RadiusStyle::Rounded => "Rounded"
    @TailwindTokens.RadiusStyle::Pill => "Pill"
  }
  let curve_ctor = match sh.corner_curve {
    @TailwindTokens.CornerCurve::Circular => "Circular"
    @TailwindTokens.CornerCurve::Continuous => "Continuous"
    @TailwindTokens.CornerCurve::Bevel => "Bevel"
    @TailwindTokens.CornerCurve::Square => "Square"
  }
  let target_ctor = match cfg.target {
    @TailwindTokens.ContrastTarget::Soft => "Soft"
    @TailwindTokens.ContrastTarget::Standard => "Standard"
    @TailwindTokens.ContrastTarget::High => "High"
  }
  let title = mbt_string(cfg.name)
  "// Generated by Color System Studio (opraying/colors + opraying/tailwind).\n" +
  "// moon.pkg imports: \"opraying/colors/Colors\", \"opraying/colors/ColorsDesign\",\n" +
  "//                   \"opraying/tailwind/TailwindTokens\"\n\n" +
  "///|\n" +
  "/// Studio theme \{title}: light + dark seeds, contrast target, and shape tokens.\n" +
  "pub fn studio_theme() -> @TailwindTokens.DesignSystemSpec {\n" +
  mbt_seed(cfg, false) +
  mbt_seed(cfg, true) +
  "  let shape = @TailwindTokens.ThemeShape::new(\n" +
  "    spacing_unit=\{mbt_double(sh.spacing_unit)},\n" +
  "    radius_style=@TailwindTokens.RadiusStyle::\{radius_ctor},\n" +
  "    radius_scale=\{mbt_double(sh.radius_scale)},\n" +
  "    corner_curve=@TailwindTokens.CornerCurve::\{curve_ctor},\n" +
  "    border_width=\{mbt_double(sh.border_width)},\n" +
  "    font_sans=\{mbt_string(sh.font_sans)},\n" +
  "    font_mono=\{mbt_string(sh.font_mono)},\n" +
  "    shadow_strength=\{mbt_double(sh.shadow_strength)},\n" +
  "    surface=@TailwindTokens.SurfaceStyle::parse(\{mbt_string(sh.surface.name())}),\n" +
  "    depth=\{mbt_double(sh.depth)},\n" +
  "    texture=@TailwindTokens.SurfaceTexture::parse(\{mbt_string(sh.texture.name())}),\n" +
  "    texture_strength=\{mbt_double(sh.texture_strength)},\n" +
  "  )\n" +
  "  @TailwindTokens.generate_tailwind_theme(\n" +
  "    light_seed~,\n" +
  "    dark_seed~,\n" +
  "    name=\{mbt_string(slugify(cfg.name))},\n" +
  "    target=@TailwindTokens.ContrastTarget::\{target_ctor},\n" +
  "    shape~,\n" +
  "  )\n" +
  "}\n"
}

///|
fn codex_css(vars : Map[String, String]) -> String {
  let keys = vars.keys().collect()
  keys.sort()
  let out = StringBuilder(capacity=2048)
  out.write_string(
    "/* Codex Desktop theme variables (generated by opraying/tailwind) */\n:root {\n",
  )
  for k in keys {
    out.write_string("  ")
    out.write_string(k)
    out.write_string(": ")
    out.write_string(vars[k])
    out.write_string(";\n")
  }
  out.write_string("}\n")
  out.to_string()
}

///|
fn shadow_css_or_none(layers : Array[@TailwindTokens.BoxShadowSpec]) -> String {
  let parts : Array[String] = []
  for l in layers {
    parts.push(l.to_css())
  }
  if parts.length() == 0 {
    "none"
  } else {
    parts.join(", ")
  }
}

///|
/// Compute the entire Color System Studio state from a JSON config string
/// (`accent`, `light` / `dark` surfaces, `contrast`, `target`, semantic seeds,
/// `cvd` + `cvdSeverity`, and `shape` tokens) and return it as JSON.
pub fn compute_studio_json(config_json : String) -> String {
  let cfg = parse_config(config_json)
  let scheme = cfg.scheme(cfg.is_dark, cfg.enforce_wcag)
  // A tonal style derives its own surface and ink; read them back.
  let active_seed = {
    ..cfg.seed(cfg.is_dark, cfg.enforce_wcag),
    surface: scheme.seed.surface,
    ink: scheme.seed.ink,
  }
  let surface = active_seed.surface
  let ink = active_seed.ink
  let spec = cfg.spec()
  let semantic_spec = cfg.semantic_spec()

  // Studio chrome always uses a WCAG-guarded scheme so the tool stays readable.
  let chrome_target = match cfg.target {
    @TailwindTokens.ContrastTarget::High => cfg.target
    _ => @TailwindTokens.ContrastTarget::Standard
  }
  let chrome_scheme = @TailwindTokens.apply_contrast_target(
    @ColorsDesign.generate_surface_scheme({ ..active_seed, enforce_wcag: true, }),
    chrome_target,
  )
  let chrome_tokens = @TailwindTokens.surface_scheme_to_token_map(chrome_scheme)
  let active_tokens = cfg.preview_tokens(scheme, cfg.is_dark)
  let chrome_css = token_vars_css(":root", chrome_tokens, cfg.is_dark, fn(c) {
    c
  })
  let preview_css = token_vars_css(
      "[data-ds-preview]",
      active_tokens,
      cfg.is_dark,
      fn(c) { cfg.display(c) },
    ) +
    "[data-ds-preview] *:not(.rounded-full) { corner-shape: " +
    corner_shape_css(cfg.shape.corner_curve) +
    "; }\n" +
    style_vars_css("[data-ds-preview]", spec)

  // Six-hue Stripe matrix
  let hues : Array[Json] = [
    hue_row_json("Accent", active_seed.accent, surface, cfg),
    hue_row_json("Success", active_seed.success, surface, cfg),
    hue_row_json("Warning", active_seed.warning, surface, cfg),
    hue_row_json("Danger", active_seed.danger, surface, cfg),
    hue_row_json("Info", active_seed.info, surface, cfg),
    hue_row_json("Neutral", ink, surface, cfg),
  ]

  // 10x10 accent-scale pairing matrices (WCAG symmetric, APCA row = text)
  let acc_colors : Array[@Colors.Color] = []
  for s in scheme.accent_scale.steps {
    acc_colors.push(s.color)
  }
  let mat = @ColorsDesign.contrast_matrix(acc_colors)
  let mat_json : Array[Json] = []
  let apca_json : Array[Json] = []
  for i, row in mat {
    let rj : Array[Json] = []
    let aj : Array[Json] = []
    for j, v in row {
      rj.push(Json::number(round2(v)))
      aj.push(
        Json::number(
          round1(
            @ColorsDesign.contrast_apca(
              text=acc_colors[i].to_rgba(),
              bg=acc_colors[j].to_rgba(),
            ),
          ),
        ),
      )
    }
    mat_json.push(Json::array(rj))
    apca_json.push(Json::array(aj))
  }

  // Semantic tokens with full info (vs surface)
  let token_keys = active_tokens.keys().collect()
  token_keys.sort()
  let tokens_json : Array[Json] = []
  for k in token_keys {
    let col = @Colors.Color::from_packed(active_tokens[k])
    let m = color_info(col, surface, cfg)
    m["name"] = Json::string(k)
    m["wcagInk"] = Json::number(
      round2(
        @ColorsDesign.wcag_contrast(
          col.to_rgba(),
          scheme.text_primary.to_rgba(),
        ),
      ),
    )
    tokens_json.push(Json::object(m))
  }

  // Codex desktop CSS vars
  let codex_map = @TailwindTokens.scheme_to_codex_css_vars(scheme)
  let codex_vars : Map[String, Json] = Map([])
  codex_map.each(fn(k, v) { codex_vars[k] = Json::string(v) })

  // Target-aware accessibility audit
  let audits : Array[Json] = []
  let mut passed_count = 0
  let audit_list = @TailwindTokens.audit_for_target(scheme, cfg.target)
  for e in audit_list {
    if e.passed {
      passed_count = passed_count + 1
    }
    audits.push(
      Json::object(
        Map([
          ("pair", Json::string(e.pair)),
          ("fgHex", Json::string(e.fg.to_hex())),
          ("bgHex", Json::string(e.bg.to_hex())),
          ("fgDisplay", Json::string(cfg.display(e.fg).to_hex())),
          ("bgDisplay", Json::string(cfg.display(e.bg).to_hex())),
          ("wcag", Json::number(round2(e.wcag))),
          ("apca", Json::number(round1(e.apca))),
          ("level", Json::string(level_str(e.level))),
          ("required", Json::number(round2(e.required))),
          ("passed", Json::boolean(e.passed)),
        ]),
      ),
    )
  }

  // Shape token readout (as compiled into the preview DesignSystemSpec)
  let t = spec.tokens
  let radii : Map[String, Json] = Map([])
  t.radii.each(fn(k, v) { radii[k] = Json::number(v) })
  let shadows : Map[String, Json] = Map([])
  for
    k in [
      "2xs", "xs", "sm", "md", "lg", "xl", "2xl", "card", "control", "control-hover",
      "control-pressed", "card-hover",
    ] {
    shadows[k] = Json::string(
      shadow_css_or_none(t.shadows.get(k).unwrap_or([])),
    )
  }
  let th = cfg.target.thresholds()
  let shape_json : Map[String, Json] = Map([
    ("spacingUnit", Json::number(t.spacing_unit)),
    ("radiusStyle", Json::string(cfg.shape.radius_style.name())),
    ("radiusScale", Json::number(cfg.shape.radius_scale)),
    ("cornerCurve", Json::string(t.corner_curve.name())),
    ("borderWidth", Json::number(t.border_widths.get("default").unwrap_or(1.0))),
    ("fontSans", Json::string(t.fonts.get("sans").unwrap_or(""))),
    ("fontMono", Json::string(t.fonts.get("mono").unwrap_or(""))),
    ("shadowStrength", Json::number(cfg.shape.shadow_strength)),
    ("surface", Json::string(cfg.shape.surface.name())),
    ("depth", Json::number(cfg.shape.depth)),
    ("texture", Json::string(cfg.shape.texture.name())),
    ("textureStrength", Json::number(cfg.shape.texture_strength)),
    ("radii", Json::object(radii)),
    ("shadows", Json::object(shadows)),
    ("borderCard", Json::number(t.border_widths.get("card").unwrap_or(1.0))),
    (
      "borderControl",
      Json::number(t.border_widths.get("control").unwrap_or(1.0)),
    ),
  ])

  // app-shell palette: derived vs pinned slots for the active appearance
  let auto_pal = @TailwindTokens.SemanticPalette::from_scheme(
    @TailwindTokens.solve_surface_scheme(
      active_seed,
      target=cfg.target,
      surface=cfg.shape.surface,
    ),
  )
  let pal = cfg.semantic_palette(scheme, cfg.is_dark)
  let pins = cfg.pins(cfg.is_dark)
  let auto_slots = auto_pal.slots()
  let semantic_slots : Array[Json] = []
  for i, slot in pal.slots() {
    let (slot_name, rgba) = slot
    let col = @Colors.Color::from_packed(rgba)
    semantic_slots.push(
      Json::object(
        Map([
          ("name", Json::string(slot_name)),
          ("hex", Json::string(col.to_hex())),
          ("displayHex", Json::string(cfg.display(col).to_hex())),
          ("onHex", Json::string(on_color(cfg.display(col)).to_hex())),
          (
            "autoHex",
            Json::string(@Colors.Color::from_packed(auto_slots[i].1).to_hex()),
          ),
          ("pinned", Json::boolean(pins.contains(slot_name))),
        ]),
      ),
    )
  }

  // Solid fills: raw seed hue -> solved fill + on-color
  let fills : Array[Json] = []
  for
    entry in [
      ("accent", scheme.seed.accent, scheme.accent, scheme.on_accent),
      ("success", scheme.seed.success, scheme.success, scheme.on_success),
      ("warning", scheme.seed.warning, scheme.warning, scheme.on_warning),
      ("danger", scheme.seed.danger, scheme.danger, scheme.on_danger),
      ("info", scheme.seed.info, scheme.info, scheme.on_info),
    ] {
    let (fill_name, raw, fill, on) = entry
    let naive_black = @ColorsDesign.wcag_contrast(
        @Colors.Color::rgb(r=16, g=16, b=20).to_rgba(),
        raw.to_rgba(),
      ) >
      @ColorsDesign.wcag_contrast(
        @Colors.Color::rgb(r=255, g=255, b=255).to_rgba(),
        raw.to_rgba(),
      )
    fills.push(
      Json::object(
        Map([
          ("name", Json::string(fill_name)),
          ("seedHex", Json::string(raw.to_hex())),
          ("fillHex", Json::string(fill.to_hex())),
          ("onHex", Json::string(on.to_hex())),
          ("seedDisplay", Json::string(cfg.display(raw).to_hex())),
          ("fillDisplay", Json::string(cfg.display(fill).to_hex())),
          ("onDisplay", Json::string(cfg.display(on).to_hex())),
          ("adjusted", Json::boolean(raw != fill)),
          ("wcag21PicksBlack", Json::boolean(naive_black)),
          ("seedL", Json::number(round1(raw.to_rgba().to_oklch().l))),
          ("fillL", Json::number(round1(fill.to_rgba().to_oklch().l))),
          (
            "wcag",
            Json::number(
              round2(@ColorsDesign.wcag_contrast(on.to_rgba(), fill.to_rgba())),
            ),
          ),
          (
            "apca",
            Json::number(
              round1(
                @ColorsDesign.contrast_apca(
                  text=on.to_rgba(),
                  bg=fill.to_rgba(),
                ),
              ),
            ),
          ),
        ]),
      ),
    )
  }

  // Motion: durations + spring physics (closed-form, sampled for the lab)
  let dur_json : Map[String, Json] = Map([])
  for k in duration_names {
    dur_json[k] = Json::number(
      t.durations.get(k).unwrap_or(default_duration(k)),
    )
  }
  let springs_json : Array[Json] = []
  for k in spring_names {
    let (stiffness, damping, mass) = t.springs
      .get(k)
      .unwrap_or((170.0, 26.0, 1.0))
    let settle = @TailwindTokens.spring_settle_ms(stiffness, damping, mass)
    let samples : Array[Json] = []
    for i in 0..<=60 {
      samples.push(
        Json::number(
          round3(
            @TailwindTokens.spring_position(
              stiffness,
              damping,
              mass,
              settle / 1000.0 * i.to_double() / 60.0,
            ),
          ),
        ),
      )
    }
    springs_json.push(
      Json::object(
        Map([
          ("name", Json::string(k)),
          ("stiffness", Json::number(stiffness)),
          ("damping", Json::number(damping)),
          ("mass", Json::number(mass)),
          (
            "ratio",
            Json::number(
              round2(
                @TailwindTokens.spring_damping_ratio(stiffness, damping, mass),
              ),
            ),
          ),
          ("settleMs", Json::number(settle.round())),
          (
            "easing",
            Json::string(
              @TailwindTokens.spring_linear_easing_css(stiffness, damping, mass),
            ),
          ),
          ("samples", Json::array(samples)),
        ]),
      ),
    )
  }

  // Type ramp as compiled into `text-*`
  let type_json : Array[Json] = []
  for k in ["xs", "sm", "base", "lg", "xl", "2xl", "3xl", "4xl", "5xl", "6xl"] {
    match t.text_scale.get(k) {
      Some(e) =>
        type_json.push(
          Json::object(
            Map([
              ("name", Json::string(k)),
              ("fontSize", Json::number(e.font_size)),
              ("lineHeight", Json::number(e.line_height)),
            ]),
          ),
        )
      None => ()
    }
  }
  let root : Map[String, Json] = Map([
    ("name", Json::string(cfg.name)),
    ("slug", Json::string(slugify(cfg.name))),
    ("isDark", Json::boolean(cfg.is_dark)),
    ("enforceWcag", Json::boolean(cfg.enforce_wcag)),
    ("contrast", Json::number(round2(cfg.contrast))),
    ("target", Json::string(cfg.target.name())),
    (
      "thresholds",
      Json::object(
        Map([
          ("body", Json::number(th.body)),
          ("secondary", Json::number(th.secondary)),
          ("tertiary", Json::number(th.tertiary)),
          ("onFill", Json::number(th.on_fill)),
          ("ui", Json::number(th.ui)),
        ]),
      ),
    ),
    ("surfaceHex", Json::string(surface.to_hex())),
    ("inkHex", Json::string(ink.to_hex())),
    ("hues", Json::array(hues)),
    ("contrastMatrix", Json::array(mat_json)),
    ("apcaMatrix", Json::array(apca_json)),
    ("tokens", Json::array(tokens_json)),
    ("chromeThemeCss", Json::string(chrome_css)),
    ("previewThemeCss", Json::string(preview_css)),
    ("codexVars", Json::object(codex_vars)),
    ("shape", Json::object(shape_json)),
    (
      "semantic",
      Json::object(
        Map([
          ("slots", Json::array(semantic_slots)),
          ("pinnedCount", Json::number(pins.length().to_double())),
          ("fnName", Json::string(mbt_ident(slugify(cfg.name)))),
        ]),
      ),
    ),
    ("fills", Json::array(fills)),
    (
      "motion",
      Json::object(
        Map([
          ("durations", Json::object(dur_json)),
          ("springs", Json::array(springs_json)),
        ]),
      ),
    ),
    (
      "type",
      Json::object(
        Map([
          ("scale", Json::number(cfg.type_scale)),
          ("leading", Json::number(cfg.type_leading)),
          ("ramp", Json::array(type_json)),
        ]),
      ),
    ),
    ("audit", Json::array(audits)),
    ("auditPassed", Json::number(passed_count.to_double())),
    ("auditTotal", Json::number(audit_list.length().to_double())),
    (
      "exports",
      Json::object(
        Map([
          ("tailwindV4", Json::string(spec.to_tailwind_v4_theme_css())),
          (
            "shadcnOklch",
            Json::string(spec.to_oklch_css_variables_stylesheet()),
          ),
          ("codex", Json::string(codex_css(codex_map))),
          ("designSystemJson", Json::string(spec.to_json_str())),
          ("semanticJson", Json::string(semantic_spec.to_tokens_json_str())),
          (
            "semanticMoonbit",
            Json::string(
              "// Generated by Color System Studio (opraying/colors + opraying/tailwind).\n" +
              "// Paste into a package that imports the design-system bridge as @style, then:\n" +
              "//   @theme.ThemeController::new(design=Some(" +
              mbt_ident(slugify(cfg.name)) +
              "()))\n\n" +
              semantic_spec.to_moonbit_source(
                fn_name=mbt_ident(slugify(cfg.name)),
                style_pkg="@style",
              ),
            ),
          ),
          ("moonbit", Json::string(moonbit_snippet(cfg))),
        ]),
      ),
    ),
  ])
  Json::object(root).stringify()
}

///|
/// Fixed design system for the studio chrome (independent of user shape tokens).
let chrome_spec : @TailwindTokens.DesignSystemSpec = @TailwindTokens.generate_tailwind_theme(
  light_seed=@ColorsDesign.ThemeSeed::light(
    accent=@Colors.Color::rgb(r=99, g=91, b=255),
  ),
  dark_seed=@ColorsDesign.ThemeSeed::dark(
    accent=@Colors.Color::rgb(r=122, g=115, b=255),
  ),
  name="color-system-studio",
  shape=@TailwindTokens.ThemeShape::new(),
  tokens_patch={
    ..@TailwindTokens.DesignTokensPatch::empty(),
    durations: Some(Map([("curtain", 0.0)])),
  },
)

///|
/// Dogfood `opraying/tailwind` (`TailwindSheet`) in the browser: compile every
/// newline-separated class list (one per DOM element, so conflict-merging stays
/// per element) into Tailwind v4 CSS.
///
/// An empty `config_json` compiles with the fixed chrome spec; otherwise the
/// user's `DesignSystemSpec` (spacing, radii, borders, fonts, shadows) is used.
/// A non-empty `scope` selector nests every utility under it inside
/// `@layer utilities`. Returns `{ css, ruleCount, bytes, missed }`.
pub fn compile_tailwind_css_json(
  class_lists : String,
  config_json : String,
  scope : String,
) -> String {
  let spec = if config_json.length() == 0 {
    chrome_spec
  } else {
    parse_config(config_json).spec()
  }
  let sheet = @Tailwind.TailwindSheet::new(design=spec)
  let missed : Map[String, Bool] = Map([])
  for line in class_lists.split("\n") {
    let classes = line.trim()
    if classes.length() == 0 {
      continue
    }
    let compiled = @Tailwind.compile_tw_classes(classes, design=spec)
    for u in compiled.unknown {
      missed[u] = true
    }
    sheet.add_compiled(compiled)
  }
  let css = if scope.length() == 0 {
    sheet.to_css_with_options({
      ..@Tailwind.TailwindSheetOptions::tailwind_v4(),
      include_theme_vars: false,
    })
  } else {
    let body = sheet.to_css_with_options({
      ..@Tailwind.TailwindSheetOptions::tailwind_v4(),
      include_theme_vars: false,
      use_layers: false,
      include_properties: false,
    })
    "@layer utilities {\n" + scope + " {\n" + body + "}\n}\n"
  }
  let missed_json : Array[Json] = []
  for k, _ in missed {
    missed_json.push(Json::string(k))
  }
  Json::object(
    Map([
      ("css", Json::string(css)),
      ("ruleCount", Json::number(sheet.rule_count().to_double())),
      ("bytes", Json::number(css.length().to_double())),
      ("missed", Json::array(missed_json)),
    ]),
  ).stringify()
}

///|
/// Inspect one color against the active surface and ink: every notation
/// (HEX / RGB / HSL / OKLCH / Lab), WCAG + APCA both ways, and how it looks
/// under each color-vision deficiency at `severity` (0–100).
pub fn inspect_color_json(
  hex : String,
  surface_hex : String,
  ink_hex : String,
  severity : Double,
) -> String {
  let cfg = parse_config("{}")
  let c = parse_hex_or(hex, @Colors.Color::rgb(r=0, g=0, b=0))
  let surface = parse_hex_or(
    surface_hex,
    @Colors.Color::rgb(r=255, g=255, b=255),
  )
  let ink = parse_hex_or(ink_hex, @Colors.Color::rgb(r=15, g=23, b=42))
  let m = color_info(c, surface, cfg)
  let rgba = c.to_rgba()
  m["wcagInk"] = Json::number(
    round2(@ColorsDesign.wcag_contrast(rgba, ink.to_rgba())),
  )
  m["levelInk"] = Json::string(
    level_str(@ColorsDesign.wcag_level(rgba, ink.to_rgba())),
  )
  m["apcaInkOnColor"] = Json::number(
    round1(@ColorsDesign.contrast_apca(text=ink.to_rgba(), bg=rgba)),
  )
  let sev = (severity / 100.0).max(0.0).min(1.0)
  let sims : Map[String, Json] = Map([])
  for name in ["protanopia", "deuteranopia", "tritanopia", "achromatopsia"] {
    match parse_cvd(name) {
      Some(kind) =>
        sims[name] = Json::string(
          @ColorsDesign.simulate_cvd(rgba, kind, severity=sev)
          .to_color()
          .to_hex(),
        )
      None => ()
    }
  }
  m["cvd"] = Json::object(sims)
  Json::object(m).stringify()
}

///|
/// The library's built-in style recipes (`style_recipes()`) as Studio configs:
/// `[{ id, name, tagline, config }]`, where `config` round-trips through
/// `compute_studio_json` to the same tokens as the recipe's own spec.
pub fn style_presets_json() -> String {
  let hex = fn(c : @Colors.Color) -> Json {
    Json::string(c.to_hex().to_lower())
  }
  let out : Array[Json] = []
  for r in @TailwindTokens.style_recipes() {
    let durations : Map[String, Json] = Map([])
    r.durations.each(fn(k, v) { durations[k] = Json::number(v) })
    let springs : Map[String, Json] = Map([])
    r.springs.each(fn(k, v) {
      springs[k] = Json::array([
        Json::number(v.0),
        Json::number(v.1),
        Json::number(v.2),
      ])
    })
    let s = r.shape
    let radii : Map[String, Json] = Map([])
    for k in ["control", "card", "panel"] {
      match r.radii.get(k) {
        Some(v) => radii[k] = Json::number(v)
        None => ()
      }
    }
    let dark : Map[String, Json] = Map([
      ("surface", hex(r.dark_seed.surface)),
      ("ink", hex(r.dark_seed.ink)),
    ])
    for
      pair in [
        ("accent", r.light_seed.accent, r.dark_seed.accent),
        ("success", r.light_seed.success, r.dark_seed.success),
        ("warning", r.light_seed.warning, r.dark_seed.warning),
        ("danger", r.light_seed.danger, r.dark_seed.danger),
        ("info", r.light_seed.info, r.dark_seed.info),
      ] {
      if pair.1 != pair.2 {
        dark[pair.0] = hex(pair.2)
      }
    }
    let config : Map[String, Json] = Map([
      ("name", Json::string(r.name)),
      ("accent", hex(r.light_seed.accent)),
      ("success", hex(r.light_seed.success)),
      ("warning", hex(r.light_seed.warning)),
      ("danger", hex(r.light_seed.danger)),
      ("info", hex(r.light_seed.info)),
      ("contrast", Json::number(r.light_seed.contrast)),
      ("isDark", Json::boolean(r.prefers_dark)),
      ("target", Json::string(r.target.name())),
      (
        "light",
        Json::object(
          Map([
            ("surface", hex(r.light_seed.surface)),
            ("ink", hex(r.light_seed.ink)),
          ]),
        ),
      ),
      ("dark", Json::object(dark)),
      (
        "shape",
        Json::object(
          Map([
            ("spacingUnit", Json::number(s.spacing_unit)),
            ("radiusStyle", Json::string(s.radius_style.name())),
            ("radiusScale", Json::number(s.radius_scale)),
            ("cornerCurve", Json::string(s.corner_curve.name())),
            ("borderWidth", Json::number(s.border_width)),
            ("shadowStrength", Json::number(s.shadow_strength)),
            ("fontSans", Json::string(s.font_sans)),
            ("fontMono", Json::string(s.font_mono)),
            ("surface", Json::string(s.surface.name())),
            ("depth", Json::number(s.depth)),
            ("texture", Json::string(s.texture.name())),
            ("textureStrength", Json::number(s.texture_strength)),
            ("radii", Json::object(radii)),
          ]),
        ),
      ),
      (
        "type",
        Json::object(
          Map([
            ("scale", Json::number(r.type_scale)),
            ("leading", Json::number(r.type_leading)),
          ]),
        ),
      ),
      (
        "motion",
        Json::object(
          Map([
            ("durations", Json::object(durations)),
            ("springs", Json::object(springs)),
          ]),
        ),
      ),
    ])
    out.push(
      Json::object(
        Map([
          ("id", Json::string(r.id)),
          ("name", Json::string(r.name)),
          ("tagline", Json::string(r.tagline)),
          ("config", Json::object(config)),
        ]),
      ),
    )
  }
  Json::array(out).stringify()
}

///|
/// the app shell's stock theme families (`apple`, `neutral`, `synth`, `terminal`) with
/// their light / dark `SemanticPalette` slots and corner curve, as JSON.
pub fn family_presets_json() -> String {
  let pal_json = fn(p : @TailwindTokens.SemanticPalette) -> Json {
    let m : Map[String, Json] = Map([])
    for slot in p.slots() {
      let (k, rgba) = slot
      m[k] = Json::string(@Colors.Color::from_packed(rgba).to_hex().to_lower())
    }
    Json::object(m)
  }
  let out : Array[Json] = []
  for
    family in [
      @TailwindTokens.SemanticFamily::Apple,
      @TailwindTokens.SemanticFamily::Neutral,
      @TailwindTokens.SemanticFamily::Synth,
      @TailwindTokens.SemanticFamily::Terminal,
    ] {
    let light = @TailwindTokens.semantic_family_palette(family, dark=false)
    let dark = @TailwindTokens.semantic_family_palette(family, dark=true)
    out.push(
      Json::object(
        Map([
          ("id", Json::string(family.name())),
          ("cornerCurve", Json::string(family.corner_curve().name())),
          ("darkOnly", Json::boolean(light == dark)),
          ("light", pal_json(light)),
          ("dark", pal_json(dark)),
        ]),
      ),
    )
  }
  Json::array(out).stringify()
}
