///|
/// Left Inspector Rail built with `@UiNative` + `@UiKit` under the Studio Chrome theme,
/// matching the Color System Studio v3 left sidebar layout and interactive controls.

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

  let sections : Array[@UiNative.AccordionItem[StudioMsg, @Ui.NoEnv]] = [
    {
      id: "theme",
      title: "✦ Theme",
      open: sec_open("theme"),
      body: @UiNative.box(class="flex flex-col gap-2.5", [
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
          @UiNative.kit_button(
            "Copy MoonBit",
            variant="primary",
            size="sm",
            design=ds,
            extra_class="flex-1",
            on_press=CopyText("MoonBit Spec", m.config.to_moonbit_code()),
          ),
          @UiNative.kit_button(
            "Copy CSS",
            variant="secondary",
            size="sm",
            design=ds,
            extra_class="flex-1",
            on_press=CopyText("CSS vars", m.snapshot.to_css_variables()),
          ),
        ]),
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
        render_seed_row(
          "accent",
          "Accent",
          m.config.accent.to_hex().to_lower(),
          ds,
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
      ]),
    },
    {
      id: "shape",
      title: "◈ Shape & Material",
      open: sec_open("shape"),
      body: @UiNative.box(class="flex flex-col gap-2.5", [
        @UiNative.label(
          "Surface style",
          class="text-[11px] font-medium text-muted-foreground",
        ),
        @UiNative.toggle_group(
          [
            ("soft", "Soft"),
            ("tactile", "Tactile"),
            ("pixel", "Pixel"),
            ("tonal", "Tonal"),
            ("glass", "Glass"),
            ("mica", "Mica"),
          ],
          active=m.config.shape.surface.name(),
          design=ds,
          on_toggle=fn(v) { SetSurfaceStyle(v) },
        ),
        @UiNative.label(
          "Radius scale: \{m.config.shape.radius_scale}",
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
    ],
  )
}
