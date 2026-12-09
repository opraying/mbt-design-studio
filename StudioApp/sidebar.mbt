///|
/// Left Inspector Rail built with `@UiNative` + `@UiKit` under the Studio Chrome theme.

///|
fn render_preset_group(
  title : String,
  category : String,
  presets : Array[@StudioCore.StudioPreset],
  active_id : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let cards : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for p in presets {
    if p.category != category {
      continue
    }
    let selected = p.id == active_id
    let border_cls = if selected {
      "border-primary bg-accent"
    } else {
      "border-border bg-card hover:bg-hover"
    }
    cards.push(
      @UiNative.row_button(
        on_press=SelectPreset(p.id),
        selected~,
        testid="preset-\{p.id}",
        key="preset-\{p.id}",
        class="flex flex-row items-center justify-between gap-2 px-2.5 py-2 rounded-lg border \{border_cls}",
        [
          @UiNative.box(
            class="flex flex-row items-center gap-2 min-w-0 flex-1",
            [
              @UiNative.box(
                class="w-3.5 h-3.5 rounded-full bg-[\{p.accent_hex}] border border-border",
                [],
              ),
              @UiNative.box(class="flex flex-col min-w-0", [
                @UiNative.label(
                  p.name,
                  class="text-xs font-semibold text-foreground truncate",
                ),
                @UiNative.label(
                  p.tagline,
                  class="text-[10.5px] text-muted-foreground truncate",
                ),
              ]),
            ],
          ),
          @UiNative.box(
            class="w-3 h-3 rounded-sm bg-[\{p.surface_hex}] border border-border",
            [],
          ),
        ],
      ),
    )
  }
  @UiNative.box(class="flex flex-col gap-1.5", [
    @UiNative.label(
      title,
      class="text-[10.5px] font-semibold uppercase tracking-wider text-muted-foreground",
    ),
    @UiNative.box(class="flex flex-col gap-1", cards),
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
      @UiNative.kit_input(
        value=hex,
        placeholder="#000000",
        design~,
        on_input=fn(v) { SetSeedHex(role, v) },
        extra_class="flex-1 font-mono text-xs",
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
      title: "Theme",
      open: sec_open("theme"),
      body: @UiNative.box(class="flex flex-col gap-2.5", [
        @UiNative.field(
          @UiNative.with_testid(
            @UiNative.kit_input(
              value=m.config.name,
              placeholder="Theme name",
              design=ds,
              on_input=fn(v) { SetThemeName(v) },
            ),
            "theme-name-input",
          ),
          label="Theme Name",
          design=ds,
        ),
        @UiNative.box(
          class="flex flex-row items-center justify-between gap-2",
          [
            @UiNative.label(
              "Studio Chrome Dark",
              class="text-xs font-medium text-foreground",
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
      title: "Appearance & Solver",
      open: sec_open("appearance"),
      body: @UiNative.box(class="flex flex-col gap-2.5", [
        @UiNative.toggle_group(
          [("light", "Light"), ("dark", "Dark")],
          active=if m.config.is_dark { "dark" } else { "light" },
          design=ds,
          on_toggle=fn(v) { SetPreviewDark(v == "dark") },
        ),
        @UiNative.box(
          class="flex flex-row items-center justify-between gap-2",
          [
            @UiNative.label(
              "WCAG + APCA Solver",
              class="text-xs font-medium text-foreground",
            ),
            @UiNative.with_testid(
              @UiNative.kit_switch(
                checked=m.config.enforce_wcag,
                label="WCAG + APCA Solver",
                design=ds,
                on_toggle=ToggleWcagSolver,
              ),
              "wcag-solver-switch",
            ),
          ],
        ),
        @UiNative.label(
          "Contrast Target",
          class="text-xs font-medium text-foreground",
        ),
        @UiNative.toggle_group(
          [("soft", "Soft"), ("aa", "AA"), ("aaa", "AAA")],
          active=target_active,
          design=ds,
          on_toggle=fn(v) { SetContrastTarget(v) },
        ),
      ]),
    },
    {
      id: "presets",
      title: "Presets (Signature · HOLT · Studio)",
      open: sec_open("presets"),
      body: @UiNative.box(class="flex flex-col gap-3", [
        render_preset_group(
          "Signature Styles",
          "Signature Styles",
          presets,
          m.active_preset_id,
        ),
        render_preset_group(
          "HOLT Families",
          "HOLT Families",
          presets,
          m.active_preset_id,
        ),
        render_preset_group(
          "Studio Presets",
          "Studio Presets",
          presets,
          m.active_preset_id,
        ),
      ]),
    },
    {
      id: "seeds",
      title: "Seeds & Surface Contrast",
      open: sec_open("seeds"),
      body: @UiNative.box(class="flex flex-col gap-2.5", [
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
          class="text-xs font-mono text-muted-foreground",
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
      title: "Shape & Material",
      open: sec_open("shape"),
      body: @UiNative.box(class="flex flex-col gap-2.5", [
        @UiNative.label(
          "Surface Style",
          class="text-xs font-medium text-foreground",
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
          extra_class="flex-wrap",
          on_toggle=fn(v) { SetSurfaceStyle(v) },
        ),
        @UiNative.label(
          "Radius Scale: \{m.config.shape.radius_scale}",
          class="text-xs font-mono text-muted-foreground",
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
    class="w-[320px] shrink-0 h-full bg-sidebar text-sidebar-foreground border-r border-border p-4 flex flex-col gap-3",
    testid="inspector-sidebar",
    [
      @UiNative.box(
        class="flex flex-row items-center justify-between gap-2 pb-1",
        [
          @UiNative.box(class="flex flex-col min-w-0", [
            @UiNative.label(
              "Design System Studio",
              class="text-sm font-bold text-foreground truncate",
            ),
            @UiNative.label(
              "UiNative + UiKit + Tailwind",
              class="text-[11px] text-muted-foreground truncate",
            ),
          ]),
          @UiNative.badge(
            "\{m.snapshot.audit_passed}/\{m.snapshot.audit_total}",
            tone=if m.snapshot.audit_passed == m.snapshot.audit_total {
              "success"
            } else {
              "warning"
            },
            design=ds,
          ),
        ],
      ),
      @UiNative.accordion(sections, design=ds, on_toggle=fn(id) {
        ToggleSection(id)
      }),
    ],
  )
}
