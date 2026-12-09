///|
/// Tab 1 (`Color System & Scales`): Sections 1–7 matching Color System Studio v3:
/// 1. Perceptual Lightness: Naive HSL vs OKLCH step-500 + L* ramp charts
/// 2. Multi-Hue Accessible Palette (50–900) + Interactive Swatch Inspector (OKLCH/Lab/WCAG/APCA/CVD)
/// 3. Accent 10×10 Pairing Matrix (WCAG / APCA)
/// 4. Live Component Preview mini-workspace
/// 5. Searchable Semantic Tokens grid
/// 6. Semantic Foreground / Background Audit
/// 7. Export, Share & Import

///|
fn render_step500_row(
  pairs : Array[@StudioCore.Step500Pair],
  use_oklch : Bool,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let cards_top : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  let cards_bot : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for i, p in pairs {
    let sw = if use_oklch { p.oklch } else { p.naive }
    let card_node = @UiNative.box(
      class="flex-1 min-w-0 flex flex-col items-center justify-center gap-0.5 py-2.5 px-2 rounded-lg bg-[\{sw.hex}] text-[\{sw.on_hex}]",
      [
        @UiNative.label(p.name, class="text-xs font-bold text-[\{sw.on_hex}]"),
        @UiNative.label(
          "L* \{sw.lab_l.round().to_int()}",
          class="text-[11px] font-mono text-[\{sw.on_hex}]",
        ),
        @UiNative.label(
          "\{sw.wcag}:1",
          class="text-[11px] font-mono text-[\{sw.on_hex}]",
        ),
      ],
    )
    if i < 3 {
      cards_top.push(card_node)
    } else {
      cards_bot.push(card_node)
    }
  }
  @UiNative.box(class="flex flex-col gap-2", [
    @UiNative.box(class="w-full flex flex-row gap-2", cards_top),
    @UiNative.box(class="w-full flex flex-row gap-2", cards_bot),
  ])
}

///|
fn hue_chart_color(h : @StudioCore.HueRamp) -> String {
  if h.accessible.length() > 5 {
    h.accessible[5].hex
  } else {
    h.seed_hex
  }
}

///|
fn render_ramp_chart(
  title : String,
  hues : Array[@StudioCore.HueRamp],
  hidden : Map[String, Bool],
  use_oklch : Bool,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let step_labels = [
    "50", "100", "200", "300", "400", "500", "600", "700", "800", "900",
  ]
  let columns : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for step_idx in 0..<10 {
    let bars : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
    for h in hues {
      if hidden.get(h.name).unwrap_or(false) {
        continue
      }
      let list = if use_oklch { h.accessible } else { h.naive_hsl }
      if step_idx < list.length() {
        let sw = list[step_idx]
        let px_h = sw.lab_l.round().to_int().max(6).min(100)
        bars.push(
          @UiNative.box(
            class="w-[4] h-[\{px_h}] rounded-t-sm bg-[\{hue_chart_color(h)}]",
            [],
          ),
        )
      }
    }
    columns.push(
      @UiNative.box(class="flex-1 min-w-0 flex flex-col items-center gap-1", [
        @UiNative.box(
          class="w-full h-[104] flex flex-row items-end justify-center gap-[2] border-b border-border-soft",
          bars,
        ),
        @UiNative.label(
          step_labels[step_idx],
          class="text-[9.5px] font-mono text-muted-foreground",
        ),
      ]),
    )
  }

  let legend_chips : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for h in hues {
    let is_hidden = hidden.get(h.name).unwrap_or(false)
    let col_hex = hue_chart_color(h)
    let cls = if is_hidden {
      "px-2 py-0.5 rounded-full border border-border-soft bg-panel opacity-45 flex flex-row items-center gap-1"
    } else {
      "px-2 py-0.5 rounded-full border border-border bg-card flex flex-row items-center gap-1"
    }
    legend_chips.push(
      @UiNative.row_button(
        on_press=ToggleChartHue(h.name),
        testid="chart-legend-\{h.name}",
        class=cls,
        [
          @UiNative.box(class="w-2 h-2 rounded-full bg-[\{col_hex}] shrink-0", []),
          @UiNative.label(
            h.name,
            class="text-[10.5px] font-medium text-foreground",
          ),
        ],
      ),
    )
  }
  ignore(ds)

  @UiNative.box(
    class="flex-1 min-w-0 p-3.5 rounded-(--radius-panel) bg-surface-under border border-border-soft flex flex-col gap-2.5",
    [
      @UiNative.label(title, class="text-xs font-semibold text-foreground"),
      @UiNative.box(
        class="w-full p-2 rounded-md bg-card border border-border-soft flex flex-row items-stretch gap-2",
        [
          @UiNative.box(
            class="w-8 h-[104] flex flex-col justify-between items-end shrink-0 pr-1",
            [
              @UiNative.label(
                "100",
                class="text-[9px] font-mono text-muted-foreground",
              ),
              @UiNative.label(
                "50",
                class="text-[9px] font-mono text-muted-foreground",
              ),
              @UiNative.label(
                "0",
                class="text-[9px] font-mono text-muted-foreground",
              ),
            ],
          ),
          @UiNative.box(
            class="flex-1 min-w-0 flex flex-row items-end gap-1.5",
            columns,
          ),
        ],
      ),
      @UiNative.box(
        class="flex flex-row flex-wrap items-center gap-1.5",
        legend_chips,
      ),
    ],
  )
}

///|
fn render_swatch_inspector(
  hue_name : String,
  sw : @StudioCore.SwatchInfo,
  surface_hex : String,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let cvd_chips : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for trip in @StudioCore.cvd_previews(sw.hex) {
    let on_c = trip.2
    cvd_chips.push(
      @UiNative.box(
        class="flex-1 min-w-0 p-2 rounded-md bg-[\{trip.1}] text-[\{on_c}] border border-border-soft flex flex-col gap-0.5",
        [
          @UiNative.label(
            trip.0,
            class="text-[10px] font-semibold text-[\{on_c}]",
          ),
          @UiNative.label(
            trip.1,
            class="text-[10px] font-mono text-[\{on_c}] opacity-85",
          ),
        ],
      ),
    )
  }

  @UiNative.box(
    class="w-full p-3.5 rounded-(--radius-panel) bg-panel border border-border flex flex-col gap-3",
    testid="swatch-inspector",
    [
      @UiNative.box(
        class="w-full flex flex-row items-center justify-between gap-3",
        [
          @UiNative.box(class="flex flex-row items-center gap-3 min-w-0", [
            @UiNative.box(
              class="w-12 h-12 rounded-lg bg-[\{sw.hex}] text-[\{sw.on_hex}] border border-border flex items-center justify-center shrink-0",
              [
                @UiNative.label(
                  "Aa",
                  class="text-sm font-bold text-[\{sw.on_hex}]",
                ),
              ],
            ),
            @UiNative.box(class="flex flex-col gap-0.5 min-w-0", [
              @UiNative.label(
                "\{hue_name} · Step \{sw.step} (\{sw.hex})",
                class="text-sm font-bold text-foreground truncate",
              ),
              @UiNative.label(
                "OKLCH L=\{sw.oklch_l} · C=\{sw.oklch_c} · H=\{sw.oklch_h}°   |   CIELAB L* \{sw.lab_l}",
                class="text-xs font-mono text-muted-foreground",
              ),
              @UiNative.label(
                "vs surface \{surface_hex}: WCAG \{sw.wcag}:1 (\{sw.level}) · APCA Lc \{sw.apca}",
                class="text-xs font-mono text-foreground",
              ),
            ]),
          ]),
          @UiNative.box(class="flex flex-row items-center gap-1.5 shrink-0", [
            @UiNative.kit_button(
              "Copy HEX",
              variant="primary",
              size="sm",
              design=ds,
              on_press=CopyText("Swatch HEX", sw.hex),
            ),
            @UiNative.kit_button(
              "Close",
              variant="outline",
              size="sm",
              design=ds,
              on_press=ClearSwatchInspector,
            ),
          ]),
        ],
      ),
      @UiNative.box(class="w-full flex flex-row gap-2", cvd_chips),
    ],
  )
}

///|
fn render_matrix_section(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot
  let steps = snap.hues[0].accessible
  let step_names = [
    "50", "100", "200", "300", "400", "500", "600", "700", "800", "900",
  ]
  let (sel_r, sel_c) = m.selected_matrix_cell
  let rows : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []

  // Header row
  let hdr_cells : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    @UiNative.box(class="w-7 h-5 flex items-center justify-center shrink-0", [
      @UiNative.label(
        "fg\\bg",
        class="text-[8.5px] font-mono text-muted-foreground",
      ),
    ]),
  ]
  for c in 0..<10 {
    hdr_cells.push(
      @UiNative.box(
        class="flex-1 min-w-0 h-5 flex items-center justify-center",
        [
          @UiNative.label(
            step_names[c],
            class="text-[9px] font-mono font-semibold text-muted-foreground",
          ),
        ],
      ),
    )
  }
  rows.push(@UiNative.box(class="w-full flex flex-row gap-[2]", hdr_cells))

  for r in 0..<snap.accent_matrix.length() {
    let row_vals = snap.accent_matrix[r]
    let cells : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
      @UiNative.box(class="w-7 h-6 flex items-center justify-center shrink-0", [
        @UiNative.label(
          step_names[r],
          class="text-[9px] font-mono font-semibold text-muted-foreground",
        ),
      ]),
    ]
    for c in 0..<row_vals.length() {
      let (w, apca) = row_vals[c]
      let selected = r == sel_r && c == sel_c
      let bg_cls = if w >= 7.0 {
        "bg-success-soft text-success"
      } else if w >= 4.5 {
        "bg-info-soft text-info"
      } else if w >= 3.0 {
        "bg-warning-soft text-warning"
      } else {
        "bg-panel text-muted-foreground opacity-55"
      }
      let ring_cls = if selected {
        "ring-2 ring-primary"
      } else {
        "border border-border-soft"
      }
      let val_text = if m.matrix_mode == "apca" {
        "\{apca.abs().round().to_int()}"
      } else {
        let tenths = (w * 10.0).round().to_int()
        "\{tenths / 10}.\{tenths % 10}"
      }
      cells.push(
        @UiNative.row_button(
          on_press=SelectMatrixCell(r, c),
          selected~,
          testid="matrix-\{r}-\{c}",
          class="flex-1 min-w-0 h-6 rounded-sm \{bg_cls} \{ring_cls} flex items-center justify-center",
          [
            @UiNative.label(
              val_text,
              class="text-[8.5px] font-mono font-semibold truncate",
            ),
          ],
        ),
      )
    }
    rows.push(@UiNative.box(class="w-full flex flex-row gap-[2]", cells))
  }

  let fg_sw = if sel_r < steps.length() { steps[sel_r] } else { steps[0] }
  let bg_sw = if sel_c < steps.length() { steps[sel_c] } else { steps[0] }
  let (cur_wcag, cur_apca) = if sel_r < snap.accent_matrix.length() &&
    sel_c < snap.accent_matrix[sel_r].length() {
    snap.accent_matrix[sel_r][sel_c]
  } else {
    (1.0, 0.0)
  }

  @UiNative.card(
    [
      @UiNative.box(
        class="w-full flex flex-row items-center justify-between gap-2 pb-1",
        [
          @UiNative.label(
            "Rows: text step · Cols: background step",
            class="text-[11px] text-muted-foreground",
          ),
          @UiNative.toggle_group(
            [("wcag", "WCAG"), ("apca", "APCA")],
            active=m.matrix_mode,
            design=ds,
            on_toggle=fn(v) { SetMatrixMode(v) },
          ),
        ],
      ),
      @UiNative.box(class="w-full flex flex-col gap-[2]", rows),
      @UiNative.box(
        class="w-full p-2.5 rounded-(--radius-panel) bg-panel border border-border-soft flex flex-row items-center justify-between gap-2",
        [
          @UiNative.box(class="flex flex-row items-center gap-2.5", [
            @UiNative.box(
              class="px-2.5 py-1 rounded-md bg-[\{bg_sw.hex}] text-[\{fg_sw.hex}] border border-border-soft",
              [
                @UiNative.label(
                  "Aa Sample",
                  class="text-xs font-bold text-[\{fg_sw.hex}]",
                ),
              ],
            ),
            @UiNative.label(
              "Accent \{fg_sw.step} on \{bg_sw.step} · \{cur_wcag}:1 · Lc \{cur_apca.abs().round().to_int()}",
              class="text-xs font-mono text-foreground",
            ),
          ]),
          @UiNative.badge(
            if cur_wcag >= 7.0 {
              "AAA"
            } else if cur_wcag >= 4.5 {
              "AA"
            } else if cur_wcag >= 3.0 {
              "AA Large"
            } else {
              "Fail"
            },
            tone=if cur_wcag >= 4.5 { "success-soft" } else { "warning-soft" },
            design=ds,
          ),
        ],
      ),
    ],
    title="3. Accent 10×10 Pairing Matrix",
    design=ds,
    extra_class="flex-1 min-w-0",
  )
}

///|
fn render_live_component_preview(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot
  let chart_colors = [
    snap.hues[0].accessible[5].hex,
    snap.hues[1].accessible[5].hex,
    snap.hues[2].accessible[5].hex,
    snap.hues[3].accessible[5].hex,
    snap.hues[4].accessible[5].hex,
  ]
  let heights = [48, 68, 38, 82, 58]
  let bars : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for i in 0..<5 {
    bars.push(
      @UiNative.box(
        class="flex-1 h-[84] flex flex-col items-center justify-end gap-1",
        [
          @UiNative.box(
            class="w-full h-[\{heights[i]}] rounded-t-sm bg-[\{chart_colors[i]}]",
            [],
          ),
          @UiNative.label(
            "c\{i + 1}",
            class="text-[9px] font-mono text-muted-foreground",
          ),
        ],
      ),
    )
  }

  @UiNative.card(
    [
      @UiNative.box(
        class="w-full rounded-(--radius-panel) border border-border bg-surface p-3 flex flex-row gap-3",
        [
          @UiNative.box(
            class="w-[108] shrink-0 flex flex-col gap-1 pr-2 border-r border-border-soft",
            [
              @UiNative.label(
                "STUDIO",
                class="text-[9.5px] font-semibold tracking-wider text-muted-foreground pb-0.5",
              ),
              @UiNative.box(
                class="px-2 py-1 rounded-md bg-primary text-primary-foreground",
                [
                  @UiNative.label(
                    "Appearance",
                    class="text-[11px] font-semibold text-primary-foreground",
                  ),
                ],
              ),
              @UiNative.label(
                "Color Scales",
                class="px-2 py-1 text-[11px] text-muted-foreground",
              ),
              @UiNative.label(
                "WCAG Audit",
                class="px-2 py-1 text-[11px] text-muted-foreground",
              ),
              @UiNative.label(
                "CSS Export",
                class="px-2 py-1 text-[11px] text-muted-foreground",
              ),
            ],
          ),
          @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-2.5", [
            @UiNative.box(
              class="flex flex-row flex-wrap items-center gap-1.5",
              [
                @UiNative.kit_button(
                  "Primary",
                  variant="primary",
                  size="sm",
                  design=ds,
                ),
                @UiNative.kit_button(
                  "Secondary",
                  variant="secondary",
                  size="sm",
                  design=ds,
                ),
                @UiNative.kit_button(
                  "Delete",
                  variant="danger",
                  size="sm",
                  design=ds,
                ),
              ],
            ),
            @UiNative.box(class="w-full flex flex-row gap-2", [
              @UiNative.box(
                class="flex-1 min-w-0 p-2 rounded-md bg-success-soft border border-border-soft flex flex-col gap-0.5",
                [
                  @UiNative.label(
                    "Success",
                    class="text-[11px] font-bold text-success",
                  ),
                  @UiNative.label(
                    "APCA Lc >= 60",
                    class="text-[10px] text-muted-foreground",
                  ),
                ],
              ),
              @UiNative.box(
                class="flex-1 min-w-0 p-2 rounded-md bg-warning-soft border border-border-soft flex flex-col gap-0.5",
                [
                  @UiNative.label(
                    "Warning",
                    class="text-[11px] font-bold text-warning",
                  ),
                  @UiNative.label(
                    "OKLCH calibrated",
                    class="text-[10px] text-muted-foreground",
                  ),
                ],
              ),
            ]),
            @UiNative.box(class="w-full flex flex-row gap-2", [
              @UiNative.box(
                class="flex-1 min-w-0 p-2 rounded-md bg-destructive-soft border border-border-soft flex flex-col gap-0.5",
                [
                  @UiNative.label(
                    "Danger",
                    class="text-[11px] font-bold text-destructive",
                  ),
                  @UiNative.label(
                    "4.5:1 verified",
                    class="text-[10px] text-muted-foreground",
                  ),
                ],
              ),
              @UiNative.box(
                class="flex-1 min-w-0 p-2 rounded-md bg-info-soft border border-border-soft flex flex-col gap-0.5",
                [
                  @UiNative.label(
                    "Info",
                    class="text-[11px] font-bold text-info",
                  ),
                  @UiNative.label(
                    "Uniform L*",
                    class="text-[10px] text-muted-foreground",
                  ),
                ],
              ),
            ]),
            @UiNative.box(
              class="w-full p-2.5 rounded-md bg-panel border border-border-soft flex flex-col gap-1.5",
              [
                @UiNative.label(
                  "CHART PALETTE (chart-1..5)",
                  class="text-[10px] font-semibold tracking-wider text-muted-foreground",
                ),
                @UiNative.box(
                  class="w-full flex flex-row items-end gap-2",
                  bars,
                ),
              ],
            ),
          ]),
        ],
      ),
      @UiNative.box(
        class="flex flex-row items-center justify-between gap-2 pt-0.5",
        [
          @UiNative.label(
            "Want buttons, switches, dialogs, tables & sliders?",
            class="text-xs text-muted-foreground",
          ),
          @UiNative.kit_button(
            "Open Components Gallery →",
            variant="outline",
            size="sm",
            design=ds,
            on_press=SetTab(Gallery),
          ),
        ],
      ),
    ],
    title="4. Live Component Preview",
    design=ds,
    extra_class="flex-1 min-w-0",
  )
}

///|
fn render_tokens_section(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let q = m.token_filter.trim().to_lower()
  let filtered : Array[(String, String, String, Double)] = []
  for entry in m.snapshot.token_entries {
    if q.is_empty() ||
      entry.0.to_lower().contains(q) ||
      entry.1.to_lower().contains(q) {
      filtered.push(entry)
    }
  }
  let rows : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  let max_show = if filtered.length() > 28 && q.is_empty() {
    28
  } else {
    filtered.length()
  }
  let mut i = 0
  while i < max_show {
    let row_items : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
    for off in 0..<4 {
      if i + off < max_show {
        let (name, hex, _on, wcag) = filtered[i + off]
        row_items.push(
          @UiNative.box(
            class="flex-1 min-w-0 p-2 rounded-lg bg-panel border border-border-soft flex flex-row items-center gap-2",
            [
              @UiNative.box(
                class="w-6 h-6 rounded-md bg-[\{hex}] border border-border shrink-0",
                [],
              ),
              @UiNative.box(class="flex-1 min-w-0 flex flex-col", [
                @UiNative.label(
                  name,
                  class="text-[11px] font-mono font-semibold text-foreground truncate",
                ),
                @UiNative.label(
                  "\{hex} · \{wcag}:1",
                  class="text-[10px] font-mono text-muted-foreground truncate",
                ),
              ]),
            ],
          ),
        )
      } else {
        row_items.push(@UiNative.box(class="flex-1 min-w-0", []))
      }
    }
    rows.push(@UiNative.box(class="w-full flex flex-row gap-2", row_items))
    i += 4
  }

  @UiNative.card(
    [
      @UiNative.box(
        class="w-full flex flex-row items-center justify-between gap-3 pb-1",
        [
          @UiNative.with_testid(
            @UiKit.input(
              value=m.token_filter,
              placeholder="Filter tokens… (e.g. primary, surface, danger)",
              design=ds,
              on_input=fn(v) { SetTokenFilter(v) },
              extra_class="w-[320] h-8 text-xs",
            ),
            "token-filter-input",
          ),
          @UiNative.badge(
            "\{filtered.length()} color tokens",
            tone="neutral",
            design=ds,
          ),
        ],
      ),
      @UiNative.box(class="w-full flex flex-col gap-2", rows),
    ],
    title="5. Semantic Tokens",
    detail="Every semantic color token emitted into the active DesignSystemSpec.",
    design=ds,
  )
}

///|
fn render_export_section(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let mbt_code = m.config.to_moonbit_code()
  let css_code = m.snapshot.to_css_variables()
  let holt_json = m.snapshot.to_holt_json_str()
  let bundle_json = m.snapshot.to_json_str()

  let (active_label, active_code) = match m.export_format {
    "mbt" => ("MoonBit Spec", mbt_code)
    "holt-json" => ("HOLT DesignSystemSpec JSON", holt_json)
    "bundle-json" => ("Studio JSON bundle", bundle_json)
    _ => ("CSS Variables + @theme", css_code)
  }
  let preview_text = if active_code.length() > 780 {
    active_code.clamped_view(start=0, end=780).to_owned() +
    "\n… (full \{active_code.length()} chars copied cleanly)"
  } else {
    active_code
  }

  @UiNative.card(
    [
      @UiNative.box(
        class="w-full p-3 rounded-(--radius-panel) bg-panel border border-primary flex flex-col gap-2",
        [
          @UiNative.box(
            class="flex flex-row items-center justify-between gap-2",
            [
              @UiNative.label(
                "HOLT one-click export",
                class="text-xs font-bold text-foreground",
              ),
              @UiNative.badge("UiKit 0.4.2", tone="info-soft", design=ds),
            ],
          ),
          @UiNative.box(class="flex flex-row flex-wrap gap-2", [
            @UiNative.with_testid(
              @UiNative.kit_button(
                "Copy DesignSystemSpec JSON",
                variant="primary",
                size="sm",
                design=ds,
                on_press=CopyText("HOLT DesignSystemSpec JSON", holt_json),
              ),
              "copy-holt-json-btn",
            ),
            @UiNative.with_testid(
              @UiNative.kit_button(
                "Copy MoonBit Spec",
                variant="secondary",
                size="sm",
                design=ds,
                on_press=CopyText("MoonBit code", mbt_code),
              ),
              "copy-mbt-btn",
            ),
          ]),
        ],
      ),
      @UiNative.box(
        class="w-full flex flex-row flex-wrap items-center justify-between gap-2",
        [
          @UiNative.toggle_group(
            [
              ("css", "CSS"),
              ("mbt", "MoonBit"),
              ("holt-json", "HOLT JSON"),
              ("bundle-json", "Bundle"),
            ],
            active=m.export_format,
            design=ds,
            on_toggle=fn(v) { SetExportFormat(v) },
          ),
          @UiNative.with_testid(
            @UiNative.kit_button(
              "Copy \{active_label}",
              variant="outline",
              size="sm",
              design=ds,
              on_press=CopyText(active_label, active_code),
            ),
            "copy-active-export-btn",
          ),
        ],
      ),
      @UiNative.box(
        class="w-full p-3 rounded-lg bg-elevated border border-border",
        [
          @UiNative.paragraph(
            preview_text,
            selectable=true,
            class="font-mono text-[11px] text-foreground",
          ),
        ],
      ),
      @UiNative.box(class="w-full flex flex-row items-center gap-2 pt-1", [
        @UiNative.with_testid(
          @UiKit.input(
            value=m.import_json_text,
            placeholder="Paste DesignSystemSpec or {name, accent} JSON…",
            design=ds,
            on_input=fn(v) { SetImportJson(v) },
            extra_class="flex-1 font-mono text-xs h-8",
          ),
          "import-json-input",
        ),
        @UiNative.with_testid(
          @UiNative.kit_button(
            "Import",
            variant="secondary",
            size="sm",
            design=ds,
            on_press=ImportThemeJson,
          ),
          "import-theme-btn",
        ),
      ]),
    ],
    title="7. Export, Share & Import",
    design=ds,
    extra_class="flex-1 min-w-0",
  )
}

///|
fn render_scales_tab(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot

  let ramp_rows : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for h in snap.hues {
    let chips : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
    for sw in h.accessible {
      let is_selected = match m.selected_swatch {
        Some((sh, ssw)) => sh == h.name && ssw.step == sw.step
        None => false
      }
      let ring_cls = if is_selected {
        "ring-2 ring-primary"
      } else {
        "border border-border-soft"
      }
      chips.push(
        @UiNative.row_button(
          on_press=InspectSwatch(h.name, sw),
          selected=is_selected,
          testid="swatch-\{h.name}-\{sw.step}",
          class="flex-1 min-w-0 flex flex-col justify-between gap-1 px-1.5 py-2 rounded-md bg-[\{sw.hex}] text-[\{sw.on_hex}] \{ring_cls}",
          [
            @UiNative.box(
              class="w-full flex flex-row items-center justify-between gap-1",
              [
                @UiNative.label(
                  sw.step,
                  class="text-[10.5px] font-bold text-[\{sw.on_hex}]",
                ),
                @UiNative.label(
                  "\{sw.wcag}",
                  class="text-[10px] font-mono text-[\{sw.on_hex}]",
                ),
              ],
            ),
            @UiNative.label(
              sw.hex,
              class="text-[9.5px] font-mono text-[\{sw.on_hex}] opacity-85 truncate",
            ),
            @UiNative.label(
              "L* \{sw.lab_l.round().to_int()}",
              class="text-[9.5px] font-mono text-[\{sw.on_hex}] opacity-80",
            ),
          ],
        ),
      )
    }
    ramp_rows.push(
      @UiNative.box(class="flex flex-col gap-1.5", [
        @UiNative.box(class="flex flex-row items-center gap-2", [
          @UiNative.label(h.name, class="text-xs font-bold text-foreground"),
          @UiNative.label(
            h.seed_hex,
            class="text-[11px] font-mono text-muted-foreground",
          ),
        ]),
        @UiNative.box(class="w-full flex flex-row gap-1.5", chips),
      ]),
    )
  }

  let section2_children : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    @UiNative.box(class="flex flex-row flex-wrap items-center gap-2 pb-1", [
      @UiNative.badge("400 ≥ 3:1 UI", tone="warning-soft", design=ds),
      @UiNative.badge("500 ≥ 4.5:1 AA", tone="info-soft", design=ds),
      @UiNative.badge("700 ≥ 7:1 AAA", tone="success-soft", design=ds),
      @UiNative.label(
        "Click any swatch for OKLCH · Lab · WCAG · APCA · CVD simulation",
        class="text-xs text-muted-foreground",
      ),
    ]),
    @UiNative.box(class="flex flex-col gap-3", ramp_rows),
  ]
  match m.selected_swatch {
    Some((hue_name, sw)) =>
      section2_children.push(
        render_swatch_inspector(hue_name, sw, snap.surface_hex, ds),
      )
    None => ()
  }

  let audit_rows_ui : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for a in snap.audits {
    audit_rows_ui.push(
      @UiNative.box(
        class="w-full px-2.5 py-2 rounded-lg bg-panel border border-border-soft flex flex-row items-center justify-between gap-2",
        [
          @UiNative.box(
            class="flex flex-row items-center gap-2 min-w-0 flex-1",
            [
              @UiNative.box(
                class="px-2 py-0.5 rounded-sm bg-[\{a.bg_hex}] text-[\{a.fg_hex}] border border-border-soft shrink-0",
                [
                  @UiNative.label(
                    "Aa",
                    class="text-[11px] font-bold text-[\{a.fg_hex}]",
                  ),
                ],
              ),
              @UiNative.label(
                a.pair,
                class="text-xs font-medium text-foreground truncate",
              ),
            ],
          ),
          @UiNative.label(
            "\{a.wcag}:1",
            class="text-[11px] font-mono text-foreground shrink-0",
          ),
          @UiNative.label(
            "Lc \{a.apca.abs().round().to_int()}",
            class="text-[11px] font-mono text-muted-foreground shrink-0",
          ),
          @UiNative.badge(
            if a.passed {
              "PASS"
            } else {
              "FAIL"
            },
            tone=if a.passed { "success-soft" } else { "destructive-soft" },
            design=ds,
          ),
        ],
      ),
    )
  }

  @UiNative.box(class="flex flex-col gap-4", testid="tab-content-scales", [
    // Section 1
    @UiNative.card(
      [
        @UiNative.box(class="flex flex-row items-center gap-2 pb-1", [
          @UiNative.badge("CIELAB L* (0–100)", tone="info-soft", design=ds),
          @UiNative.label(
            "Click a legend chip below either chart to toggle a hue",
            class="text-xs text-muted-foreground",
          ),
        ]),
        @UiNative.box(class="w-full flex flex-row gap-3", [
          @UiNative.box(
            class="flex-1 min-w-0 p-3.5 rounded-lg bg-surface-under border border-border-soft flex flex-col gap-2.5",
            [
              @UiNative.box(
                class="flex flex-row items-center justify-between gap-2",
                [
                  @UiNative.label(
                    "Naive HSL — step 500",
                    class="text-xs font-semibold text-foreground",
                  ),
                  @UiNative.label(
                    "inconsistent contrast (Δ \{snap.hsl_l_spread})",
                    class="text-[11px] text-muted-foreground",
                  ),
                ],
              ),
              render_step500_row(snap.step500_pairs, false),
            ],
          ),
          @UiNative.box(
            class="flex-1 min-w-0 p-3.5 rounded-lg bg-surface-under border border-border-soft flex flex-col gap-2.5",
            [
              @UiNative.box(
                class="flex flex-row items-center justify-between gap-2",
                [
                  @UiNative.label(
                    "OKLCH solver — step 500",
                    class="text-xs font-semibold text-foreground",
                  ),
                  @UiNative.label(
                    "uniform L* (Δ \{snap.oklch_l_spread})",
                    class="text-[11px] font-semibold text-text-accent",
                  ),
                ],
              ),
              render_step500_row(snap.step500_pairs, true),
            ],
          ),
        ]),
        @UiNative.box(class="w-full flex flex-row gap-3", [
          render_ramp_chart(
            "Naive HSL ramp (jagged L* across hues)",
            snap.hues,
            m.chart_hidden_hues,
            false,
            ds,
          ),
          render_ramp_chart(
            "OKLCH contrast-solved (aligned L* across hues)",
            snap.hues,
            m.chart_hidden_hues,
            true,
            ds,
          ),
        ]),
      ],
      title="1. Perceptual Lightness: Naive HSL vs. OKLCH Contrast Solver",
      detail="Same HSL lightness makes amber glare and blue sink. Solving each step in OKLCH aligns every hue on one perceptual curve.",
      design=ds,
    ),
    // Section 2
    @UiNative.card(
      section2_children,
      title="2. Multi-Hue Accessible Palette (50–900)",
      detail="Measured against active surface (\{snap.surface_hex}).",
      design=ds,
    ),
    // Section 3 & 4 side-by-side
    @UiNative.box(class="w-full flex flex-row gap-4 items-start", [
      render_matrix_section(m, ds),
      render_live_component_preview(m, ds),
    ]),
    // Section 5
    render_tokens_section(m, ds),
    // Section 6 & 7 side-by-side
    @UiNative.box(class="w-full flex flex-row gap-4 items-start", [
      @UiNative.card(
        [@UiNative.box(class="w-full flex flex-col gap-1.5", audit_rows_ui)],
        title="6. Semantic Foreground / Background Audit",
        detail="All generated pairs evaluated against \{m.config.target.name()} contrast thresholds.",
        design=ds,
        extra_class="flex-1 min-w-0",
      ),
      render_export_section(m, ds),
    ]),
  ])
}
