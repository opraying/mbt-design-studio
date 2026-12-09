///|
/// Right Preview Workspace wrapped in `@UiNative.theme_scope("preview", ...)` so
/// every card, button, ramp, table, and Live Gallery control renders under the user's
/// edited `DesignSystemSpec` independently of the Studio Chrome inspector rail.

///|
fn tab_id_str(tab : StudioTab) -> String {
  match tab {
    Scales => "scales"
    Gallery => "gallery"
    Export => "export"
  }
}

///|
fn tab_from_str(s : String) -> StudioTab {
  match s {
    "gallery" => Gallery
    "export" => Export
    _ => Scales
  }
}

///|
fn render_kpi_strip(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot
  let audit_tone = if snap.audit_passed == snap.audit_total {
    "success"
  } else {
    "warning"
  }
  @UiNative.box(class="flex flex-row flex-wrap gap-3", [
    @UiNative.card(
      [
        @UiNative.box(class="flex flex-row items-center gap-2", [
          @UiNative.label(
            "\{snap.audit_passed}/\{snap.audit_total}",
            class="text-xl font-bold text-foreground",
          ),
          @UiNative.badge(
            if snap.audit_passed == snap.audit_total {
              "PASS"
            } else {
              "WARN"
            },
            tone=audit_tone,
            design=ds,
          ),
        ]),
      ],
      title="WCAG Audit · \{m.config.target.name()}",
      design=ds,
      extra_class="flex-1 min-w-[160px]",
    ),
    @UiNative.card(
      [
        @UiNative.box(class="flex flex-row items-center gap-2", [
          @UiNative.label(
            "Δ \{snap.oklch_l_spread}",
            class="text-xl font-bold text-foreground",
          ),
          @UiNative.badge("HSL Δ \{snap.hsl_l_spread}", tone="info", design=ds),
        ]),
      ],
      title="Step-500 L* Spread",
      design=ds,
      extra_class="flex-1 min-w-[160px]",
    ),
    @UiNative.card(
      [
        @UiNative.label(
          "\{m.config.shape.surface.name()} · \{m.config.shape.corner_curve.name()}",
          class="text-sm font-semibold text-foreground",
        ),
        @UiNative.label(
          if m.config.is_dark {
            "Dark surface"
          } else {
            "Light surface"
          },
          class="text-xs text-muted-foreground",
        ),
      ],
      title="Material & Curve",
      design=ds,
      extra_class="flex-1 min-w-[160px]",
    ),
    @UiNative.card(
      [
        @UiNative.label(
          m.config.name,
          class="text-sm font-semibold text-foreground truncate",
        ),
        @UiNative.label(
          "canvas \{snap.surface_hex} · ink \{snap.ink_hex}",
          class="text-[11px] font-mono text-muted-foreground truncate",
        ),
      ],
      title="Active Design System",
      design=ds,
      extra_class="flex-1 min-w-[180px]",
    ),
  ])
}

///|
fn render_swatch_chip(
  title : String,
  sw : @StudioCore.SwatchInfo,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(
    class="flex flex-col gap-0.5 px-2.5 py-2 rounded-lg bg-[\{sw.hex}] text-[\{sw.on_hex}] border border-border min-w-[100px] flex-1",
    [
      @UiNative.label(title, class="text-xs font-bold text-[\{sw.on_hex}]"),
      @UiNative.label(
        "L* \{sw.oklch_l} · \{sw.wcag}:1",
        class="text-[11px] font-mono text-[\{sw.on_hex}]",
      ),
      @UiNative.label(
        sw.hex,
        class="text-[10px] font-mono text-[\{sw.on_hex}] opacity-80",
      ),
    ],
  )
}

///|
fn render_scales_tab(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot
  let hsl_cards : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  let oklch_cards : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for p in snap.step500_pairs {
    hsl_cards.push(render_swatch_chip(p.name, p.naive))
    oklch_cards.push(render_swatch_chip(p.name, p.oklch))
  }

  let ramp_rows : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for h in snap.hues {
    let chips : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
    for sw in h.accessible {
      chips.push(
        @UiNative.box(
          class="flex flex-col gap-0.5 px-2 py-1.5 rounded-md bg-[\{sw.hex}] text-[\{sw.on_hex}] min-w-[68px] flex-1",
          [
            @UiNative.label(
              sw.step,
              class="text-[11px] font-bold text-[\{sw.on_hex}]",
            ),
            @UiNative.label(
              "\{sw.wcag}:1",
              class="text-[10px] font-mono text-[\{sw.on_hex}]",
            ),
          ],
        ),
      )
    }
    ramp_rows.push(
      @UiNative.box(class="flex flex-col gap-1.5", [
        @UiNative.box(class="flex flex-row items-center gap-2", [
          @UiNative.label(h.name, class="text-xs font-semibold text-foreground"),
          @UiNative.label(
            h.seed_hex,
            class="text-[11px] font-mono text-muted-foreground",
          ),
        ]),
        @UiNative.box(class="flex flex-row flex-wrap gap-1.5", chips),
      ]),
    )
  }

  let audit_cols : Array[@UiNative.DataTableColumn] = [
    { id: "pair", label: "Pair", },
    { id: "wcag", label: "WCAG", },
    { id: "apca", label: "APCA Lc", },
    { id: "status", label: "Status", },
  ]
  let audit_rows : Array[@UiNative.DataTableRow] = []
  for a in snap.audits {
    audit_rows.push({
      id: a.pair,
      cells: [
        a.pair,
        "\{a.wcag}:1 (req \{a.required})",
        "Lc \{a.apca}",
        if a.passed {
          "PASS · \{a.level}"
        } else {
          "FAIL · \{a.level}"
        },
      ],
    })
  }

  @UiNative.box(class="flex flex-col gap-4", testid="tab-content-scales", [
    @UiNative.card(
      [
        @UiNative.box(class="flex flex-row flex-wrap gap-4", [
          @UiNative.box(class="flex flex-col gap-2 flex-1 min-w-[240px]", [
            @UiNative.label(
              "Naive HSL — step 500 (spread Δ \{snap.hsl_l_spread})",
              class="text-xs font-semibold text-muted-foreground",
            ),
            @UiNative.box(class="flex flex-row flex-wrap gap-2", hsl_cards),
          ]),
          @UiNative.box(class="flex flex-col gap-2 flex-1 min-w-[240px]", [
            @UiNative.label(
              "OKLCH solver — step 500 (spread Δ \{snap.oklch_l_spread})",
              class="text-xs font-semibold text-primary",
            ),
            @UiNative.box(class="flex flex-row flex-wrap gap-2", oklch_cards),
          ]),
        ]),
      ],
      title="1. Perceptual Lightness: Naive HSL vs. OKLCH Contrast Solver",
      detail="Same HSL lightness makes yellow/green glare and blue sink. Solving in OKLCH aligns L* across hues.",
      design=ds,
    ),
    @UiNative.card(
      [@UiNative.box(class="flex flex-col gap-3", ramp_rows)],
      title="2. Multi-Hue Accessible Palette (50–900)",
      detail="Step 400 >= 3:1 UI · Step 500 >= 4.5:1 AA · Step 700 >= 7:1 AAA",
      design=ds,
    ),
    @UiNative.card(
      [@UiNative.data_table(audit_cols, audit_rows, design=ds)],
      title="3. Semantic Foreground / Background Audit",
      detail="Every token pair audited against active target thresholds.",
      design=ds,
    ),
  ])
}

///|
fn render_gallery_tab(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(class="flex flex-col gap-4", testid="tab-content-gallery", [
    @UiNative.card(
      [
        @UiNative.box(class="flex flex-row flex-wrap items-center gap-2", [
          @UiNative.with_testid(
            @UiNative.kit_button(
              "Primary",
              variant="primary",
              design=ds,
              on_press=CopyText("Primary", "Primary action clicked"),
            ),
            "gallery-primary-btn",
          ),
          @UiNative.kit_button("Secondary", variant="secondary", design=ds),
          @UiNative.kit_button("Outline", variant="outline", design=ds),
          @UiNative.kit_button("Ghost", variant="ghost", design=ds),
          @UiNative.kit_button("Danger", variant="danger", design=ds),
          @UiNative.badge("Info", tone="info", design=ds),
          @UiNative.badge("Success", tone="success", design=ds),
          @UiNative.badge("Warning", tone="warning", design=ds),
          @UiNative.badge("Danger", tone="destructive", design=ds),
          @UiNative.kbd("⌘K", design=ds),
          @UiNative.avatar("UK", size="md", tone="accent", design=ds),
        ]),
      ],
      title="Buttons, Badges & Keycaps",
      detail="Rendered live by @UiNative + @UiKit under the preview DesignSystemSpec.",
      design=ds,
    ),
    @UiNative.card(
      [
        @UiNative.field(
          @UiNative.with_testid(
            @UiNative.kit_input(
              value=m.gallery_input,
              placeholder="Package name",
              design=ds,
              on_input=fn(s) { GallerySetInput(s) },
            ),
            "gallery-input",
          ),
          label="Package Identifier",
          hint="Live controlled UiKit input over UiNative TextField",
          design=ds,
        ),
        @UiNative.box(class="flex flex-row flex-wrap items-center gap-4", [
          @UiNative.with_testid(
            @UiNative.kit_switch(
              checked=m.gallery_switch,
              label="Adaptive contrast",
              design=ds,
              on_toggle=GalleryToggleSwitch,
            ),
            "gallery-switch",
          ),
          @UiNative.with_testid(
            @UiNative.kit_checkbox(
              checked=m.gallery_checked,
              label="WCAG 2.1 + APCA Guard",
              design=ds,
              on_toggle=GalleryToggleCheck,
            ),
            "gallery-checkbox",
          ),
        ]),
        @UiNative.with_testid(
          @UiNative.kit_slider(
            value=m.gallery_slider,
            min=0.0,
            max=100.0,
            step=1.0,
            label="Opacity",
            design=ds,
            on_change=fn(v) { GallerySetSlider(v) },
          ),
          "gallery-slider",
        ),
        @UiNative.kit_progress(
          value=m.gallery_slider / 100.0,
          label="Synced Progress (\{m.gallery_slider.round().to_int()}%)",
          design=ds,
        ),
        @UiNative.radio_group(
          [("oklch", "OKLCH Solver"), ("hsl", "Naive HSL")],
          value=m.gallery_radio,
          design=ds,
          on_change=fn(v) { GallerySetRadio(v) },
        ),
        @UiNative.toggle_group(
          [("soft", "Soft"), ("aa", "AA"), ("aaa", "AAA")],
          active=m.gallery_toggle,
          design=ds,
          on_toggle=fn(v) { GallerySetToggle(v) },
        ),
      ],
      title="Interactive Form Controls",
      design=ds,
    ),
    @UiNative.card(
      [
        @UiNative.callout(
          [
            @UiNative.label(
              "Zero hardcoded colors: switching presets updates every slot below.",
              class="text-xs text-foreground",
            ),
          ],
          title="Live DesignSystemSpec Active",
          tone="info",
          design=ds,
        ),
        @UiNative.separator(design=ds),
        @UiNative.accordion(
          [
            {
              id: "tokens",
              title: "Semantic Tokens Overview",
              open: m.gallery_accordion_open == "tokens",
              body: @UiNative.empty_state(
                title="Token Cascade Ready",
                detail="All UiKit recipes resolve against Tailwind v4 CSS variables.",
                design=ds,
              ),
            },
          ],
          design=ds,
          on_toggle=fn(id) { GalleryToggleAccordion(id) },
        ),
      ],
      title="Callout, Accordion & Empty State",
      design=ds,
    ),
  ])
}

///|
fn render_export_tab(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let mbt_code = m.config.to_moonbit_code()
  let css_code = m.snapshot.to_css_variables()
  let json_code = m.snapshot.to_json_str()
  @UiNative.box(class="flex flex-col gap-4", testid="tab-content-export", [
    @UiNative.card(
      [
        @UiNative.box(class="flex flex-row gap-2", [
          @UiNative.with_testid(
            @UiNative.kit_button(
              "Copy MoonBit Spec",
              variant="primary",
              design=ds,
              on_press=CopyText("MoonBit code", mbt_code),
            ),
            "copy-mbt-btn",
          ),
          @UiNative.with_testid(
            @UiNative.kit_button(
              "Copy CSS Variables",
              variant="secondary",
              design=ds,
              on_press=CopyText("CSS variables", css_code),
            ),
            "copy-css-btn",
          ),
          @UiNative.kit_button(
            "Copy JSON",
            variant="outline",
            design=ds,
            on_press=CopyText("JSON bundle", json_code),
          ),
        ]),
        @UiNative.box(class="p-3 rounded-lg bg-elevated border border-border", [
          @UiNative.paragraph(
            mbt_code,
            selectable=true,
            class="font-mono text-xs text-foreground",
          ),
        ]),
      ],
      title="MoonBit DesignSystemSpec Export",
      detail="Drop directly into opraying/tailwind or UiKit apps.",
      design=ds,
    ),
    @UiNative.card(
      [
        @UiNative.box(class="p-3 rounded-lg bg-elevated border border-border", [
          @UiNative.paragraph(
            css_code,
            selectable=true,
            class="font-mono text-xs text-foreground",
          ),
        ]),
      ],
      title="Tailwind v4 @theme & OKLCH CSS Variables",
      design=ds,
    ),
  ])
}

///|
fn render_workspace(m : StudioModel) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let preview_ds = m.snapshot.design
  let body = match m.active_tab {
    Scales => render_scales_tab(m, preview_ds)
    Gallery => render_gallery_tab(m, preview_ds)
    Export => render_export_tab(m, preview_ds)
  }

  let children : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    @UiNative.box(
      class="flex flex-row flex-wrap items-center justify-between gap-3",
      [
        @UiNative.tabs(
          [
            ("scales", "Color System & Scales"),
            ("gallery", "Components Gallery"),
            ("export", "Export & Share"),
          ],
          active=tab_id_str(m.active_tab),
          design=preview_ds,
          on_select=fn(id) { SetTab(tab_from_str(id)) },
        ),
        @UiNative.box(class="flex flex-row items-center gap-2", [
          @UiNative.with_testid(
            @UiNative.kit_button(
              "Export MoonBit",
              variant="secondary",
              size="sm",
              design=preview_ds,
              on_press=CopyText("MoonBit code", m.config.to_moonbit_code()),
            ),
            "header-export-mbt",
          ),
          @UiNative.with_testid(
            @UiNative.kit_button(
              "Gallery →",
              variant="primary",
              size="sm",
              design=preview_ds,
              on_press=SetTab(Gallery),
            ),
            "header-gallery-btn",
          ),
        ]),
      ],
    ),
    render_kpi_strip(m, preview_ds),
    body,
  ]

  if !m.toast_text.is_empty() {
    children.push(
      @UiNative.with_testid(
        @UiNative.toast(
          title="Clipboard",
          body=m.toast_text,
          design=preview_ds,
          on_dismiss=ClearToast,
        ),
        "studio-toast",
      ),
    )
  }

  @UiNative.theme_scope(
    "preview",
    class="flex flex-col flex-1 min-w-0 h-full bg-canvas text-label",
    testid="preview-workspace",
    [
      @UiNative.scroll(
        class="flex flex-col flex-1 min-w-0 h-full p-5 gap-4",
        testid="workspace-scroll",
        children,
      ),
    ],
  )
}
