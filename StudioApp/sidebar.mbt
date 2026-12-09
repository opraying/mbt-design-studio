///|
/// Left Inspector Rail built with `@UiNative` + `@UiKit` under the Studio Chrome theme,
/// implementing all 9 collapsible inspector sections matching Color System Studio v3.

///|
fn render_swatch_dots(
  swatches : Array[String],
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let dots : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for hex in swatches {
    dots.push(
      @UiNative.box(
        class="w-[10] h-[10] rounded-full bg-[\{hex}] border border-border-soft shrink-0",
        [],
      ),
    )
  }
  @UiNative.box(class="flex flex-row items-center gap-1 shrink-0", dots)
}

///|
fn render_signature_presets(
  presets : Array[@StudioCore.StudioPreset],
  active_id : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let cards : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for p in presets {
    if p.category != "Signature Styles" {
      continue
    }
    let selected = p.id == active_id
    let border_cls = if selected {
      "border-primary bg-panel ring-1 ring-ring"
    } else {
      "border-border-soft bg-card hover:bg-hover"
    }
    cards.push(
      @UiNative.row_button(
        on_press=SelectPreset(p.id),
        selected~,
        testid="preset-\{p.id}",
        key="preset-\{p.id}",
        class="w-full flex flex-col gap-1 px-2.5 py-2 rounded-lg border \{border_cls}",
        [
          @UiNative.box(
            class="w-full flex flex-row items-center justify-between gap-2",
            [
              @UiNative.label(
                p.name,
                class="text-xs font-semibold text-foreground truncate",
              ),
              render_swatch_dots(p.swatches),
            ],
          ),
          @UiNative.label(
            p.tagline,
            class="text-[10.5px] text-muted-foreground truncate",
          ),
        ],
      ),
    )
  }
  @UiNative.box(class="flex flex-col gap-1.5", [
    @UiNative.label(
      "SIGNATURE STYLES",
      class="text-[10px] font-semibold tracking-wider text-muted-foreground",
    ),
    @UiNative.box(class="flex flex-col gap-1.5", cards),
  ])
}

///|
fn render_compact_preset_grid(
  title : String,
  category : String,
  presets : Array[@StudioCore.StudioPreset],
  active_id : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let filtered : Array[@StudioCore.StudioPreset] = []
  for p in presets {
    if p.category == category {
      filtered.push(p)
    }
  }
  let rows : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  let mut i = 0
  while i < filtered.length() {
    let pair_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
    for offset in 0..<2 {
      if i + offset < filtered.length() {
        let p = filtered[i + offset]
        let selected = p.id == active_id
        let cls = if selected {
          "border-primary bg-panel"
        } else {
          "border-border-soft bg-card hover:bg-hover"
        }
        pair_nodes.push(
          @UiNative.row_button(
            on_press=SelectPreset(p.id),
            selected~,
            testid="preset-\{p.id}",
            key="preset-\{p.id}",
            class="flex-1 min-w-0 flex flex-row items-center gap-1.5 px-2.5 py-1.5 rounded-lg border \{cls}",
            [
              render_swatch_dots(p.swatches),
              @UiNative.label(
                p.name,
                class="text-[11px] font-semibold text-foreground truncate",
              ),
            ],
          ),
        )
      }
    }
    rows.push(@UiNative.box(class="w-full flex flex-row gap-1.5", pair_nodes))
    i += 2
  }
  @UiNative.box(class="flex flex-col gap-1.5", [
    @UiNative.label(
      title,
      class="text-[10px] font-semibold tracking-wider text-muted-foreground",
    ),
    @UiNative.box(class="flex flex-col gap-1.5", rows),
  ])
}

///|
fn render_seed_row(
  role : String,
  label : String,
  hex : String,
  design : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(class="flex flex-row items-center gap-2", [
    @UiNative.box(
      class="w-5 h-5 rounded-md bg-[\{hex}] border border-border shrink-0",
      [],
    ),
    @UiNative.label(
      label,
      class="text-xs font-medium text-foreground w-16 shrink-0",
    ),
    @UiNative.with_testid(
      @UiKit.input(
        value=hex,
        placeholder="#000000",
        design~,
        on_input=fn(v) { SetSeedHex(role, v) },
        extra_class="flex-1 font-mono text-xs h-8",
      ),
      "seed-\{role}",
    ),
  ])
}

///|
fn render_palette_slot_row(
  slot : String,
  hex : String,
  pinned : Bool,
  design : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let children : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    @UiNative.box(
      class="w-4 h-4 rounded-sm bg-[\{hex}] border border-border shrink-0",
      [],
    ),
    @UiNative.label(
      slot,
      class="text-[11px] font-mono text-foreground w-[76] truncate shrink-0",
    ),
    @UiNative.with_testid(
      @UiKit.input(
        value=hex,
        placeholder="#000000",
        design~,
        on_input=fn(v) { PinPaletteSlot(slot, v) },
        extra_class="flex-1 font-mono text-[11px] h-7",
      ),
      "palette-slot-\{slot}",
    ),
  ]
  if pinned {
    children.push(
      @UiNative.kit_button(
        "×",
        variant="ghost",
        size="sm",
        design~,
        on_press=UnpinPaletteSlot(slot),
      ),
    )
  }
  @UiNative.box(class="w-full flex flex-row items-center gap-1.5", children)
}

///|
fn fmt1(x : Double) -> String {
  let v = (x * 10.0).round() / 10.0
  v.to_string()
}

///|
fn fmt2(x : Double) -> String {
  let v = (x * 100.0).round() / 100.0
  v.to_string()
}

///|
fn spring_preset_name(
  springs : Map[String, (Double, Double, Double)],
) -> String {
  match springs.get("snappy") {
    Some((stiff, damp, _)) =>
      if stiff < 220.0 {
        "gentle"
      } else if damp < 22.0 {
        "bouncy"
      } else {
        "snappy"
      }
    None => "snappy"
  }
}

///|
fn render_sidebar(m : StudioModel) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let ds = m.snapshot.chrome_design
  let presets = @StudioCore.builtin_presets()
  let sec_open = fn(k : String) -> Bool {
    m.open_sections.get(k).unwrap_or(false)
  }
  let target_active = match m.config.target {
    @TailwindTokens.ContrastTarget::Soft => "soft"
    @TailwindTokens.ContrastTarget::Standard => "aa"
    @TailwindTokens.ContrastTarget::High => "aaa"
  }
  let active_surface = if m.config.is_dark {
    m.config.dark_surface
  } else {
    m.config.light_surface
  }
  let active_ink = if m.config.is_dark {
    m.config.dark_ink
  } else {
    m.config.light_ink
  }

  let saved_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  if m.saved_themes.is_empty() {
    saved_nodes.push(
      @UiNative.paragraph(
        "No saved themes yet. Save keeps this theme in your library.",
        class="text-[10.5px] text-muted-foreground",
      ),
    )
  } else {
    for e in m.saved_themes {
      saved_nodes.push(
        @UiNative.box(
          class="w-full flex flex-row items-center justify-between gap-1.5 px-2 py-1 rounded-md bg-panel border border-border-soft",
          [
            @UiNative.row_button(
              on_press=LoadSavedTheme(e.id),
              testid="load-saved-\{e.id}",
              class="flex-1 min-w-0 flex flex-row items-center gap-1.5",
              [
                @UiNative.box(
                  class="w-2.5 h-2.5 rounded-full bg-[\{e.config.accent.to_hex()}] shrink-0",
                  [],
                ),
                @UiNative.label(
                  e.name,
                  class="text-[11px] font-medium text-foreground truncate",
                ),
              ],
            ),
            @UiNative.kit_button(
              "×",
              variant="ghost",
              size="sm",
              design=ds,
              on_press=DeleteSavedTheme(e.id),
            ),
          ],
        ),
      )
    }
  }

  let palette_rows : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for pair in m.snapshot.semantic_slots {
    let pinned = m.config.pinned_slots.get(pair.0) is Some(_)
    palette_rows.push(render_palette_slot_row(pair.0, pair.1, pinned, ds))
  }

  let dur_fast = m.config.durations.get("fast").unwrap_or(150.0)
  let dur_norm = m.config.durations.get("normal").unwrap_or(250.0)
  let dur_slow = m.config.durations.get("slow").unwrap_or(400.0)
  let active_spring = spring_preset_name(m.config.springs)
  let (sp_k, sp_d, sp_m) = m.config.springs
    .get("snappy")
    .unwrap_or((320.0, 28.0, 0.9))

  let sections : Array[@UiNative.AccordionItem[StudioMsg, @Ui.NoEnv]] = [
    {
      id: "theme",
      title: "✦ Theme",
      open: sec_open("theme"),
      body: @UiNative.box(class="flex flex-col gap-2", [
        @UiNative.with_testid(
          @UiKit.input(
            value=m.config.name,
            placeholder="Theme name",
            design=ds,
            on_input=fn(v) { SetThemeName(v) },
            extra_class="h-8 text-xs font-semibold",
          ),
          "theme-name-input",
        ),
        @UiNative.box(class="flex flex-row items-center gap-1.5", [
          @UiNative.with_testid(
            @UiNative.kit_button(
              "Save",
              variant="primary",
              size="sm",
              design=ds,
              extra_class="flex-1",
              on_press=SaveTheme,
            ),
            "sidebar-save-btn",
          ),
          @UiNative.kit_button(
            "Save copy",
            variant="secondary",
            size="sm",
            design=ds,
            extra_class="flex-1",
            on_press=SaveThemeCopy,
          ),
        ]),
        @UiNative.box(class="flex flex-col gap-1", saved_nodes),
        @UiNative.box(
          class="flex flex-row items-center justify-between gap-2 pt-0.5",
          [
            @UiNative.label(
              "Studio Inspector Dark",
              class="text-[11px] font-medium text-muted-foreground",
            ),
            @UiNative.with_testid(
              @UiNative.kit_switch(
                checked=m.studio_dark,
                label="Studio Chrome Dark",
                design=ds,
                on_toggle=ToggleStudioDark,
              ),
              "studio-chrome-dark",
            ),
          ],
        ),
      ]),
    },
    {
      id: "appearance",
      title: "☀ Appearance & Solver",
      open: sec_open("appearance"),
      body: @UiNative.box(class="flex flex-col gap-2.5", [
        @UiNative.toggle_group(
          [("light", "☀ Light"), ("dark", "☾ Dark")],
          active=if m.config.is_dark { "dark" } else { "light" },
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetPreviewDark(v == "dark") },
        ),
        @UiNative.row_button(
          on_press=ToggleWcagSolver,
          testid="wcag-solver-switch",
          class=if m.config.enforce_wcag {
            "w-full h-9 px-3 flex flex-row items-center justify-between rounded-lg bg-primary text-primary-foreground"
          } else {
            "w-full h-9 px-3 flex flex-row items-center justify-between rounded-lg bg-secondary text-secondary-foreground border border-border"
          },
          [
            @UiNative.label(
              "Stripe WCAG + APCA solver",
              class="text-xs font-semibold",
            ),
            @UiNative.label(
              if m.config.enforce_wcag {
                "ON"
              } else {
                "OFF"
              },
              class="text-[11px] font-mono font-bold",
            ),
          ],
        ),
        @UiNative.label(
          "Contrast target",
          class="text-[11px] font-medium text-muted-foreground",
        ),
        @UiNative.toggle_group(
          [("soft", "Soft"), ("aa", "AA"), ("aaa", "AAA")],
          active=target_active,
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetContrastTarget(v) },
        ),
      ]),
    },
    {
      id: "presets",
      title: "❖ Presets",
      open: sec_open("presets"),
      body: @UiNative.box(class="flex flex-col gap-3", [
        render_signature_presets(presets, m.active_preset_id),
        render_compact_preset_grid(
          "HOLT FAMILIES",
          "HOLT Families",
          presets,
          m.active_preset_id,
        ),
        render_compact_preset_grid(
          "STUDIO PRESETS",
          "Studio Presets",
          presets,
          m.active_preset_id,
        ),
      ]),
    },
    {
      id: "seeds",
      title: "● Seeds & Surface Contrast",
      open: sec_open("seeds"),
      body: @UiNative.box(class="flex flex-col gap-2", [
        @UiNative.label(
          "CORE (CODEX)",
          class="text-[10px] font-semibold tracking-wider text-muted-foreground",
        ),
        render_seed_row(
          "surface",
          "Surface",
          active_surface.to_hex().to_lower(),
          ds,
        ),
        render_seed_row("ink", "Ink", active_ink.to_hex().to_lower(), ds),
        render_seed_row(
          "accent",
          "Accent",
          m.config.accent.to_hex().to_lower(),
          ds,
        ),
        @UiNative.label(
          "Surface contrast: \{m.config.contrast.round().to_int()}",
          class="text-[11px] font-mono text-muted-foreground pt-1",
        ),
        @UiNative.with_testid(
          @UiNative.kit_slider(
            value=m.config.contrast,
            min=0.0,
            max=100.0,
            step=1.0,
            design=ds,
            label="Surface contrast",
            on_change=fn(v) { SetSurfaceContrast(v) },
          ),
          "surface-contrast-slider",
        ),
        @UiNative.label(
          "SEMANTIC",
          class="text-[10px] font-semibold tracking-wider text-muted-foreground pt-1",
        ),
        render_seed_row(
          "success",
          "Success",
          m.config.success.to_hex().to_lower(),
          ds,
        ),
        render_seed_row(
          "warning",
          "Warning",
          m.config.warning.to_hex().to_lower(),
          ds,
        ),
        render_seed_row(
          "danger",
          "Danger",
          m.config.danger.to_hex().to_lower(),
          ds,
        ),
        render_seed_row("info", "Info", m.config.info.to_hex().to_lower(), ds),
      ]),
    },
    {
      id: "palette",
      title: "H HOLT Palette",
      open: sec_open("palette"),
      body: @UiNative.box(class="flex flex-col gap-1.5", [
        @UiNative.label(
          "12 SemanticPalette slots (\{m.config.pinned_slots.length()} pinned)",
          class="text-[10.5px] text-muted-foreground",
        ),
        @UiNative.box(class="flex flex-col gap-1", palette_rows),
        @UiNative.with_testid(
          @UiNative.kit_button(
            "Unpin all — follow the solver",
            variant="outline",
            size="sm",
            design=ds,
            extra_class="w-full",
            on_press=UnpinAllSlots,
          ),
          "unpin-all-slots-btn",
        ),
      ]),
    },
    {
      id: "shape",
      title: "◰ Shape & Elevation",
      open: sec_open("shape"),
      body: @UiNative.box(class="flex flex-col gap-2", [
        @UiNative.label(
          "Spacing unit: \{fmt1(m.config.shape.spacing_unit)}px",
          class="text-[11px] font-mono text-muted-foreground",
        ),
        @UiNative.kit_slider(
          value=m.config.shape.spacing_unit * 10.0,
          min=20.0,
          max=80.0,
          step=5.0,
          design=ds,
          label="Spacing unit",
          on_change=fn(v) { SetSpacingUnit(v / 10.0) },
        ),
        @UiNative.label(
          "Radius style",
          class="text-[11px] font-medium text-muted-foreground",
        ),
        @UiNative.toggle_group(
          [
            ("sharp", "Sharp"),
            ("default", "Default"),
            ("rounded", "Round"),
            ("pill", "Pill"),
          ],
          active=m.config.shape.radius_style.name(),
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetRadiusStyle(v) },
        ),
        @UiNative.label(
          "Radius scale: \{fmt2(m.config.shape.radius_scale)}×",
          class="text-[11px] font-mono text-muted-foreground",
        ),
        @UiNative.with_testid(
          @UiNative.kit_slider(
            value=m.config.shape.radius_scale * 100.0,
            min=0.0,
            max=200.0,
            step=5.0,
            design=ds,
            label="Radius Scale",
            on_change=fn(v) { SetRadiusScale(v / 100.0) },
          ),
          "radius-scale-slider",
        ),
        @UiNative.label(
          "Corner curve",
          class="text-[11px] font-medium text-muted-foreground",
        ),
        @UiNative.toggle_group(
          [
            ("circular", "Circle"),
            ("continuous", "Squircle"),
            ("bevel", "Bevel"),
            ("square", "Square"),
          ],
          active=m.config.shape.corner_curve.name(),
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetCornerCurve(v) },
        ),
        @UiNative.label(
          "Border width: \{fmt1(m.config.shape.border_width)}px · Shadow: \{fmt1(m.config.shape.shadow_strength)}×",
          class="text-[11px] font-mono text-muted-foreground",
        ),
        @UiNative.kit_slider(
          value=m.config.shape.border_width * 10.0,
          min=0.0,
          max=40.0,
          step=5.0,
          design=ds,
          label="Border width",
          on_change=fn(v) { SetBorderWidth(v / 10.0) },
        ),
        @UiNative.kit_slider(
          value=m.config.shape.shadow_strength * 10.0,
          min=0.0,
          max=30.0,
          step=2.0,
          design=ds,
          label="Shadow strength",
          on_change=fn(v) { SetShadowStrength(v / 10.0) },
        ),
        @UiNative.label(
          "Surface style",
          class="text-[11px] font-medium text-muted-foreground",
        ),
        @UiNative.toggle_group(
          [("soft", "Soft"), ("tactile", "Tactile"), ("pixel", "Pixel")],
          active=m.config.shape.surface.name(),
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetSurfaceStyle(v) },
        ),
        @UiNative.toggle_group(
          [("tonal", "Tonal"), ("glass", "Glass"), ("mica", "Mica")],
          active=m.config.shape.surface.name(),
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetSurfaceStyle(v) },
        ),
        @UiNative.label(
          "Canvas texture",
          class="text-[11px] font-medium text-muted-foreground",
        ),
        @UiNative.toggle_group(
          [
            ("plain", "Plain"),
            ("halftone", "Dots"),
            ("scanlines", "Scan"),
            ("grid", "Grid"),
          ],
          active=m.config.shape.texture.name(),
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetTexture(v) },
        ),
      ]),
    },
    {
      id: "typography",
      title: "Aa Typography",
      open: sec_open("typography"),
      body: @UiNative.box(class="flex flex-col gap-2", [
        @UiNative.label(
          "Sans font: \{m.config.shape.font_sans}",
          class="text-[11px] text-muted-foreground truncate",
        ),
        @UiNative.toggle_group(
          [
            ("System", "System"),
            ("Inter", "Inter"),
            ("SF Pro", "SF Pro"),
            ("Georgia", "Serif"),
          ],
          active=m.config.shape.font_sans,
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetFontSans(v) },
        ),
        @UiNative.label("Mono font", class="text-[11px] text-muted-foreground"),
        @UiNative.toggle_group(
          [
            ("SF Mono", "SF Mono"),
            ("JetBrains Mono", "JetBrains"),
            ("Menlo", "Menlo"),
          ],
          active=m.config.shape.font_mono,
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetFontMono(v) },
        ),
        @UiNative.label(
          "Type scale: \{fmt2(m.config.type_scale)}× · Line height: \{fmt2(m.config.type_leading)}",
          class="text-[11px] font-mono text-muted-foreground",
        ),
        @UiNative.kit_slider(
          value=m.config.type_scale * 100.0,
          min=85.0,
          max=125.0,
          step=5.0,
          design=ds,
          label="Type scale",
          on_change=fn(v) { SetTypeScale(v / 100.0) },
        ),
        @UiNative.kit_slider(
          value=m.config.type_leading * 100.0,
          min=120.0,
          max=180.0,
          step=5.0,
          design=ds,
          label="Line height",
          on_change=fn(v) { SetTypeLeading(v / 100.0) },
        ),
      ]),
    },
    {
      id: "motion",
      title: "∿ Motion",
      open: sec_open("motion"),
      body: @UiNative.box(class="flex flex-col gap-2", [
        @UiNative.label(
          "Fast: \{dur_fast.round().to_int()}ms · Normal: \{dur_norm.round().to_int()}ms · Slow: \{dur_slow.round().to_int()}ms",
          class="text-[10.5px] font-mono text-muted-foreground",
        ),
        @UiNative.kit_slider(
          value=dur_fast,
          min=50.0,
          max=300.0,
          step=10.0,
          design=ds,
          label="Fast duration",
          on_change=fn(v) { SetDuration("fast", v) },
        ),
        @UiNative.kit_slider(
          value=dur_norm,
          min=100.0,
          max=500.0,
          step=10.0,
          design=ds,
          label="Normal duration",
          on_change=fn(v) { SetDuration("normal", v) },
        ),
        @UiNative.kit_slider(
          value=dur_slow,
          min=200.0,
          max=800.0,
          step=10.0,
          design=ds,
          label="Slow duration",
          on_change=fn(v) { SetDuration("slow", v) },
        ),
        @UiNative.label(
          "Spring preset",
          class="text-[11px] font-medium text-muted-foreground",
        ),
        @UiNative.toggle_group(
          [("snappy", "Snappy"), ("gentle", "Gentle"), ("bouncy", "Bouncy")],
          active=active_spring,
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetSpringPreset(v) },
        ),
        @UiNative.label(
          "k=\{sp_k.round().to_int()} · d=\{sp_d.round().to_int()} · m=\{fmt1(sp_m)}",
          class="text-[10.5px] font-mono text-muted-foreground",
        ),
      ]),
    },
    {
      id: "cvd",
      title: "◉ Color Vision (CVD)",
      open: sec_open("cvd"),
      body: @UiNative.box(class="flex flex-col gap-2", [
        @UiNative.toggle_group(
          [
            ("none", "Normal"),
            ("protanopia", "Protan"),
            ("deuteranopia", "Deutan"),
          ],
          active=m.config.cvd_mode,
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetCvdMode(v) },
        ),
        @UiNative.toggle_group(
          [("tritanopia", "Tritan"), ("achromatopsia", "Mono")],
          active=m.config.cvd_mode,
          fill=true,
          design=ds,
          on_toggle=fn(v) { SetCvdMode(v) },
        ),
        @UiNative.label(
          "Severity: \{(m.config.cvd_severity * 100.0).round().to_int()}%",
          class="text-[11px] font-mono text-muted-foreground",
        ),
        @UiNative.with_testid(
          @UiNative.kit_slider(
            value=m.config.cvd_severity * 100.0,
            min=0.0,
            max=100.0,
            step=5.0,
            design=ds,
            label="CVD severity",
            on_change=fn(v) { SetCvdSeverity(v / 100.0) },
          ),
          "cvd-severity-slider",
        ),
        if m.config.cvd_mode != "none" {
          @UiNative.label(
            "Simulating \{m.config.cvd_mode} across the preview workspace.",
            class="text-[10.5px] text-text-accent",
          )
        } else {
          @UiNative.label(
            "Off — full trichromatic color.",
            class="text-[10.5px] text-muted-foreground",
          )
        },
      ]),
    },
  ]

  @UiNative.scroll(
    class="w-[332] shrink-0 h-full bg-sidebar text-sidebar-foreground border-r border-border p-4 flex flex-col gap-3",
    testid="inspector-sidebar",
    [
      @UiNative.box(class="flex flex-row items-center gap-2.5 px-1 pb-1", [
        @UiNative.box(
          class="w-7 h-7 rounded-lg bg-primary text-primary-foreground flex items-center justify-center shrink-0",
          [
            @UiNative.label(
              "◐",
              class="text-sm font-bold text-primary-foreground",
            ),
          ],
        ),
        @UiNative.box(class="flex flex-col min-w-0 flex-1", [
          @UiNative.label(
            "Color System Studio",
            class="text-sm font-bold text-foreground truncate",
          ),
          @UiNative.label(
            "HOLT Design System Program",
            class="text-[10.5px] text-muted-foreground truncate",
          ),
        ]),
        @UiNative.badge("v3", tone="neutral", design=ds),
      ]),
      @UiNative.box(class="flex flex-row flex-wrap items-center gap-1.5 px-1", [
        @UiNative.badge(
          "Audit \{m.snapshot.audit_passed}/\{m.snapshot.audit_total}",
          tone=if m.snapshot.audit_passed == m.snapshot.audit_total {
            "success-soft"
          } else {
            "warning-soft"
          },
          dot=true,
          design=ds,
        ),
        @UiNative.badge("UiKit 0.4.2", tone="outline", design=ds),
      ]),
      @UiNative.accordion(sections, design=ds, on_toggle=fn(id) {
        ToggleSection(id)
      }),
      @UiNative.with_testid(
        @UiNative.kit_button(
          "Reset to defaults",
          variant="outline",
          size="sm",
          design=ds,
          extra_class="w-full",
          on_press=ResetDefaults,
        ),
        "reset-defaults-btn",
      ),
    ],
  )
}
