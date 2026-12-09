///|
/// Right Preview Workspace wrapped in `@UiNative.theme_scope("preview", ...)` so
/// every card, button, ramp, badge, form control, and audit table renders under the
/// user's edited `DesignSystemSpec` independently of the Studio Chrome inspector rail.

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
    "success-soft"
  } else {
    "warning-soft"
  }
  @UiNative.box(class="w-full flex flex-row flex-wrap gap-3", [
    @UiNative.card(
      [
        @UiNative.box(
          class="flex flex-row items-center justify-between gap-2",
          [
            @UiNative.label(
              "\{snap.audit_passed}/\{snap.audit_total}",
              class="text-lg font-bold font-mono text-foreground",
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
          ],
        ),
      ],
      title="WCAG Audit · \{m.config.target.name()}",
      design=ds,
      extra_class="flex-1 min-w-[170px] gap-1.5",
    ),
    @UiNative.card(
      [
        @UiNative.box(
          class="flex flex-row items-center justify-between gap-2",
          [
            @UiNative.label(
              "Δ \{snap.oklch_l_spread}",
              class="text-lg font-bold font-mono text-foreground",
            ),
            @UiNative.badge(
              "HSL Δ \{snap.hsl_l_spread}",
              tone="info-soft",
              design=ds,
            ),
          ],
        ),
      ],
      title="Step-500 L* spread",
      design=ds,
      extra_class="flex-1 min-w-[170px] gap-1.5",
    ),
    @UiNative.card(
      [
        @UiNative.box(
          class="flex flex-row items-center justify-between gap-2",
          [
            @UiNative.label(
              "\{snap.token_count} + 35",
              class="text-lg font-bold font-mono text-foreground",
            ),
            @UiNative.label(
              "shadcn + Codex",
              class="text-[11px] text-muted-foreground",
            ),
          ],
        ),
      ],
      title="Generated tokens",
      design=ds,
      extra_class="flex-1 min-w-[170px] gap-1.5",
    ),
    @UiNative.card(
      [
        @UiNative.label(
          "\{m.config.shape.surface.name()} · \{m.config.shape.corner_curve.name()}",
          class="text-sm font-bold text-foreground truncate",
        ),
        @UiNative.label(
          if m.config.is_dark {
            "dark · " + snap.surface_hex
          } else {
            "light · " + snap.surface_hex
          },
          class="text-[11px] font-mono text-muted-foreground truncate",
        ),
      ],
      title="Active surface style",
      design=ds,
      extra_class="flex-1 min-w-[170px] gap-1.5",
    ),
  ])
}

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
          "L* \{sw.oklch_l.round().to_int()}",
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
fn render_scales_tab(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot

  let ramp_rows : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for h in snap.hues {
    let chips : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
    for sw in h.accessible {
      chips.push(
        @UiNative.box(
          class="flex-1 min-w-0 flex flex-col justify-between gap-1 px-1.5 py-2 rounded-md bg-[\{sw.hex}] text-[\{sw.on_hex}]",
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
              "L* \{sw.oklch_l.round().to_int()}",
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

  let audit_cols : Array[@UiNative.DataTableColumn] = [
    { id: "pair", label: "Pair", },
    { id: "wcag", label: "WCAG 2.1", },
    { id: "apca", label: "APCA Lc", },
    { id: "status", label: "Level", },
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
      ],
      title="1. Perceptual Lightness: Naive HSL vs. OKLCH Contrast Solver",
      detail="Solving each step in OKLCH against a WCAG target aligns perceived lightness across every hue.",
      design=ds,
    ),
    @UiNative.card(
      [
        @UiNative.box(class="flex flex-row flex-wrap items-center gap-2 pb-1", [
          @UiNative.badge("400 >= 3:1 UI", tone="warning-soft", design=ds),
          @UiNative.badge("500 >= 4.5:1 AA", tone="info-soft", design=ds),
          @UiNative.badge("700 >= 7:1 AAA", tone="success-soft", design=ds),
        ]),
        @UiNative.box(class="flex flex-col gap-3", ramp_rows),
      ],
      title="2. Multi-Hue Accessible Palette (50–900)",
      detail="Measured against active surface (\{snap.surface_hex}).",
      design=ds,
    ),
    @UiNative.card(
      [@UiNative.data_table(audit_cols, audit_rows, design=ds)],
      title="3. Semantic Foreground / Background Audit",
      detail="All generated pairs evaluated against \{m.config.target.name()} contrast thresholds.",
      design=ds,
    ),
  ])
}

///|
fn hero_display_title(preset_id : String, fallback : String) -> String {
  match preset_id {
    "joyful-tactile" => "Cartridge · " + fallback
    "vaporwave-pixel" => "Tokyo 90s · " + fallback
    "material-tonal" => "Material 3 · " + fallback
    "cupertino-glass" => "Apple HIG · " + fallback
    "fluent-mica" => "WinUI 3 · " + fallback
    _ => fallback
  }
}

///|
fn render_semantic_slot_row(
  slots : Array[(String, String, String)],
  start : Int32,
  end : Int32,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let items : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for i = start; i < end && i < slots.length(); i = i + 1 {
    let (name, hex, on_hex) = slots[i]
    items.push(
      @UiNative.box(
        class="flex-1 min-w-0 h-12 px-1 py-1 rounded-(--radius-control) bg-[\{hex}] text-[\{on_hex}] border border-border-soft flex flex-col justify-between",
        [
          @UiNative.label(
            name,
            class="text-[9px] font-semibold text-[\{on_hex}] truncate",
          ),
          @UiNative.label(
            hex,
            class="text-[9px] font-mono text-[\{on_hex}] opacity-80 truncate",
          ),
        ],
      ),
    )
  }
  @UiNative.box(class="w-full flex flex-row gap-2", items)
}

///|
fn render_gallery_tab(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot
  let dur_fast = m.config.durations
    .get("fast")
    .unwrap_or(150.0)
    .round()
    .to_int()
  let dur_norm = m.config.durations
    .get("normal")
    .unwrap_or(250.0)
    .round()
    .to_int()
  let dur_slow = m.config.durations
    .get("slow")
    .unwrap_or(400.0)
    .round()
    .to_int()

  let fill_cards : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for f in snap.fills {
    fill_cards.push(
      @UiNative.box(
        class="flex-1 min-w-0 p-1.5 rounded-(--radius-panel) bg-panel border border-border-soft flex flex-col gap-1",
        [
          @UiNative.box(
            class="w-full h-8 rounded-(--radius-control) bg-[\{f.fill_hex}] text-[\{f.on_hex}] flex items-center justify-center",
            [
              @UiNative.label(
                f.name,
                class="text-xs font-semibold text-[\{f.on_hex}]",
              ),
            ],
          ),
          @UiNative.box(class="flex flex-row items-center gap-1", [
            @UiNative.box(
              class="w-[7] h-[7] rounded-full bg-[\{f.seed_hex}] shrink-0",
              [],
            ),
            @UiNative.label(
              "→\{f.fill_hex}",
              class="text-[9.5px] font-mono text-foreground truncate",
            ),
          ]),
          @UiNative.label(
            "\{f.wcag}:1·Lc \{f.apca.abs().round().to_int()}",
            class="text-[9.5px] font-mono text-muted-foreground truncate",
          ),
          @UiNative.badge(
            if f.adjusted {
              "fill adjusted"
            } else {
              "unchanged"
            },
            tone=if f.adjusted { "success-soft" } else { "neutral" },
            design=ds,
          ),
        ],
      ),
    )
  }

  let surface_ladder = @UiNative.box(
    class="w-full flex flex-row rounded-(--radius-panel) border border-border overflow-hidden",
    [
      @UiNative.box(
        class="flex-1 h-16 p-2.5 bg-canvas flex flex-col justify-end",
        [@UiNative.label("canvas", class="text-xs font-mono text-foreground")],
      ),
      @UiNative.box(
        class="flex-1 h-16 p-2.5 bg-surface border-l border-border-soft flex flex-col justify-end",
        [@UiNative.label("surface", class="text-xs font-mono text-foreground")],
      ),
      @UiNative.box(
        class="flex-1 h-16 p-2.5 bg-panel border-l border-border-soft flex flex-col justify-end",
        [@UiNative.label("panel", class="text-xs font-mono text-foreground")],
      ),
      @UiNative.box(
        class="flex-1 h-16 p-2.5 bg-raised border-l border-border-soft flex flex-col justify-end",
        [@UiNative.label("raised", class="text-xs font-mono text-foreground")],
      ),
    ],
  )

  @UiNative.box(class="flex flex-col gap-4", testid="tab-content-gallery", [
    // Hero Overview Card matching Web Studio View 2 top section
    @UiNative.card(
      [
        @UiNative.box(class="w-full flex flex-row gap-5", [
          @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-2.5", [
            @UiNative.label(
              "DESIGN SYSTEM PROGRAM",
              class="text-[11px] font-semibold tracking-widest text-text-accent",
            ),
            @UiNative.label(
              hero_display_title(m.active_preset_id, m.config.name),
              class="text-2xl font-bold tracking-tight text-foreground",
            ),
            @UiNative.paragraph(
              "One DesignSystemSpec drives everything below — colors, spacing, radii, corner curve, borders, type, elevation, durations, and springs.",
              class="text-sm text-muted-foreground",
            ),
            @UiNative.box(class="flex flex-row flex-wrap gap-1.5", [
              @UiNative.badge(
                if m.config.is_dark {
                  "dark"
                } else {
                  "light"
                },
                tone="neutral",
                design=ds,
              ),
              @UiNative.badge(m.config.target.name(), tone="neutral", design=ds),
              @UiNative.badge(
                "\{m.config.shape.radius_style.name()} · \{m.config.shape.corner_curve.name()}",
                tone="neutral",
                design=ds,
              ),
              @UiNative.badge(
                "\{dur_fast} / \{dur_norm} / \{dur_slow}ms",
                tone="neutral",
                design=ds,
              ),
            ]),
            @UiNative.box(class="flex flex-row flex-wrap gap-2 pt-1", [
              @UiNative.kit_button(
                "Export to HOLT",
                variant="primary",
                design=ds,
                on_press=SetTab(Export),
              ),
              @UiNative.kit_button(
                "Open Scales",
                variant="secondary",
                design=ds,
                on_press=SetTab(Scales),
              ),
            ]),
          ]),
          @UiNative.box(class="flex-[1.35] min-w-0 flex flex-col gap-2.5", [
            @UiNative.box(class="flex flex-col gap-1.5", [
              @UiNative.box(
                class="flex flex-row items-center justify-between gap-2",
                [
                  @UiNative.label(
                    "HOLT SEMANTIC PALETTE",
                    class="text-[11px] font-semibold tracking-wider text-muted-foreground",
                  ),
                  @UiNative.label(
                    if m.config.is_dark {
                      "dark"
                    } else {
                      "light"
                    },
                    class="text-xs font-mono text-muted-foreground",
                  ),
                ],
              ),
              render_semantic_slot_row(snap.semantic_slots, 0, 6),
              render_semantic_slot_row(snap.semantic_slots, 6, 12),
            ]),
            @UiNative.box(class="flex flex-col gap-2", [
              @UiNative.box(
                class="flex flex-row items-center justify-between gap-2",
                [
                  @UiNative.label(
                    "SOLID FILL SOLVER · APCA + OKLCH",
                    class="text-[11px] font-semibold tracking-wider text-muted-foreground",
                  ),
                  @UiNative.label(
                    "seed → fill + on-color",
                    class="text-xs text-muted-foreground",
                  ),
                ],
              ),
              @UiNative.box(class="w-full flex flex-row gap-2", fill_cards),
            ]),
          ]),
        ]),
      ],
      design=ds,
      extra_class="p-5",
    ),

    // 2-Column Actions & Forms Row
    @UiNative.box(class="w-full flex flex-row gap-4 items-start", [
      // Left Column: Buttons & Badges
      @UiNative.card(
        [
          @UiNative.label(
            "ACTIONS",
            class="text-[11px] font-semibold tracking-widest text-text-accent",
          ),
          @UiNative.label(
            "Buttons & Badges",
            class="text-xl font-bold text-foreground",
          ),
          @UiNative.paragraph(
            "Solid fills carry a perceptually chosen on-color across styles and contrast targets.",
            class="text-xs text-muted-foreground",
          ),
          @UiNative.box(
            class="flex flex-row flex-wrap items-center gap-2 pt-1",
            [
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
              @UiNative.kit_button("Delete", variant="danger", design=ds),
            ],
          ),
          @UiNative.box(class="flex flex-row flex-wrap items-center gap-2", [
            @UiNative.kit_button("✓ Approve", variant="success", design=ds),
            @UiNative.kit_button("Review", variant="warning", design=ds),
            @UiNative.kit_button("Details", variant="info", design=ds),
            @UiNative.kit_button(
              "Disabled",
              variant="primary",
              disabled=true,
              design=ds,
            ),
          ]),
          @UiNative.box(class="flex flex-row flex-wrap items-center gap-2", [
            @UiNative.kit_button(
              "Small",
              variant="primary",
              size="sm",
              design=ds,
            ),
            @UiNative.kit_button(
              "Medium",
              variant="primary",
              size="md",
              design=ds,
            ),
            @UiNative.kit_button(
              "Large",
              variant="primary",
              size="lg",
              design=ds,
            ),
            @UiNative.kit_button("+", variant="secondary", size="sm", design=ds),
          ]),
          @UiNative.separator(design=ds),
          @UiNative.label(
            "BADGES & STATUS",
            class="text-[11px] font-semibold tracking-wider text-muted-foreground",
          ),
          @UiNative.box(class="flex flex-row flex-wrap items-center gap-2", [
            @UiNative.badge("Primary", tone="primary", design=ds),
            @UiNative.badge("Success", tone="success", design=ds),
            @UiNative.badge("Warning", tone="warning", design=ds),
            @UiNative.badge("Danger", tone="destructive", design=ds),
            @UiNative.badge("Info", tone="info", design=ds),
            @UiNative.badge("Neutral", tone="neutral", design=ds),
          ]),
          @UiNative.box(class="flex flex-row flex-wrap items-center gap-2", [
            @UiNative.badge("Healthy", tone="success-soft", dot=true, design=ds),
            @UiNative.badge(
              "Degraded",
              tone="warning-soft",
              dot=true,
              design=ds,
            ),
            @UiNative.badge(
              "Down",
              tone="destructive-soft",
              dot=true,
              design=ds,
            ),
            @UiNative.badge("Syncing", tone="info-soft", dot=true, design=ds),
            @UiNative.kbd("⌘K", design=ds),
            @UiNative.avatar("UK", size="sm", tone="accent", design=ds),
          ]),
        ],
        design=ds,
        extra_class="flex-1 min-w-0 p-5 gap-2.5",
      ),

      // Right Column: Form Controls
      @UiNative.card(
        [
          @UiNative.label(
            "INPUTS",
            class="text-[11px] font-semibold tracking-widest text-text-accent",
          ),
          @UiNative.label(
            "Form Controls",
            class="text-xl font-bold text-foreground",
          ),
          @UiNative.paragraph(
            "Fields, selection controls, switches, sliders, and synced progress.",
            class="text-xs text-muted-foreground",
          ),
          @UiNative.box(class="w-full flex flex-row gap-3 pt-1", [
            @UiNative.box(class="flex-1 min-w-0", [
              @UiNative.field(
                @UiNative.with_testid(
                  @UiKit.input(
                    value=m.gallery_input,
                    placeholder="Workspace name",
                    design=ds,
                    on_input=fn(s) { GallerySetInput(s) },
                  ),
                  "gallery-input",
                ),
                label="Workspace name",
                design=ds,
              ),
            ]),
            @UiNative.box(class="flex-1 min-w-0", [
              @UiNative.field(
                @UiNative.with_testid(
                  @UiNative.select(
                    [
                      ("us-east", "us-east · Virginia"),
                      ("eu-central", "eu-central · Frankfurt"),
                      ("ap-northeast", "ap-northeast · Tokyo"),
                      ("ap-southeast", "ap-southeast · Singapore"),
                    ],
                    value=m.gallery_region,
                    open=m.gallery_region_open,
                    design=ds,
                    extra_class="w-full min-w-0",
                    on_toggle=GalleryToggleRegion,
                    on_select=fn(v) { GallerySetRegion(v) },
                  ),
                  "gallery-region-select",
                ),
                label="Region",
                design=ds,
              ),
            ]),
          ]),
          @UiNative.box(class="w-full flex flex-row gap-3", [
            @UiNative.box(class="flex-1 min-w-0", [
              @UiNative.field(
                @UiKit.input(value=m.gallery_email, invalid=true, design=ds, on_input=fn(
                  s,
                ) {
                  GallerySetEmail(s)
                }),
                label="Email",
                error="Enter e.g. design@opraying.dev",
                design=ds,
              ),
            ]),
            @UiNative.box(class="flex-1 min-w-0", [
              @UiNative.field(
                @UiKit.input(
                  value="sk-live-••••••••",
                  disabled=true,
                  design=ds,
                ),
                label="API key",
                hint="Managed by your organization.",
                design=ds,
              ),
            ]),
          ]),
          @UiNative.box(class="w-full flex flex-row gap-4 pt-1", [
            @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-2", [
              @UiNative.label(
                "CHECKBOXES",
                class="text-[11px] font-semibold tracking-wider text-muted-foreground",
              ),
              @UiNative.with_testid(
                @UiNative.kit_checkbox(
                  checked=m.gallery_checked_wcag,
                  label="Enforce WCAG contrast",
                  design=ds,
                  on_toggle=GalleryToggleWcag,
                ),
                "gallery-checkbox",
              ),
              @UiNative.kit_checkbox(
                checked=m.gallery_checked_dark,
                label="Ship dark appearance",
                design=ds,
                on_toggle=GalleryToggleDark,
              ),
              @UiNative.kit_checkbox(
                checked=m.gallery_checked_corners,
                label="Use continuous corners",
                design=ds,
                on_toggle=GalleryToggleCorners,
              ),
            ]),
            @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-2", [
              @UiNative.label(
                "RADIO GROUP",
                class="text-[11px] font-semibold tracking-wider text-muted-foreground",
              ),
              @UiNative.radio_group(
                [
                  ("compact", "Compact"),
                  ("comfortable", "Comfortable"),
                  ("spacious", "Spacious"),
                ],
                value=m.gallery_radio,
                design=ds,
                on_change=fn(v) { GallerySetRadio(v) },
              ),
            ]),
          ]),
          @UiNative.box(
            class="w-full flex flex-row items-center justify-between gap-3 p-3 rounded-(--radius-panel) bg-panel border border-border-soft",
            [
              @UiNative.box(class="flex flex-col min-w-0", [
                @UiNative.label(
                  "Reduce motion",
                  class="text-xs font-semibold text-foreground",
                ),
                @UiNative.label(
                  "Swap springs for short fades.",
                  class="text-[11px] text-muted-foreground",
                ),
              ]),
              @UiNative.kit_switch(
                checked=m.gallery_switch_motion,
                label="Reduce motion",
                design=ds,
                on_toggle=GalleryToggleMotion,
              ),
            ],
          ),
          @UiNative.box(
            class="w-full flex flex-row items-center justify-between gap-3 p-3 rounded-(--radius-panel) bg-panel border border-border-soft",
            [
              @UiNative.box(class="flex flex-col min-w-0", [
                @UiNative.label(
                  "Autosave drafts",
                  class="text-xs font-semibold text-foreground",
                ),
                @UiNative.label(
                  "Keeps your workspace synced.",
                  class="text-[11px] text-muted-foreground",
                ),
              ]),
              @UiNative.with_testid(
                @UiNative.kit_switch(
                  checked=m.gallery_switch_autosave,
                  label="Autosave drafts",
                  design=ds,
                  on_toggle=GalleryToggleAutosave,
                ),
                "gallery-switch",
              ),
            ],
          ),
          @UiNative.box(class="flex flex-col gap-1.5 pt-1", [
            @UiNative.with_testid(
              @UiNative.kit_slider(
                value=m.gallery_slider,
                min=0.0,
                max=100.0,
                step=1.0,
                label="Sampling slider",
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
          ]),
        ],
        design=ds,
        extra_class="flex-1 min-w-0 p-5 gap-2.5",
      ),
    ]),

    // Elevation, Shadows, Surface Ladder & Radii Card
    @UiNative.card(
      [
        @UiNative.box(class="w-full flex flex-row gap-3", [
          @UiNative.box(
            class="flex-1 min-w-0 p-3 rounded-(--radius-panel) bg-card border border-border-soft shadow-xs flex flex-col gap-1",
            [
              @UiNative.label(
                "shadow-xs",
                class="text-xs font-mono font-semibold text-foreground",
              ),
              @UiNative.label(
                "Resting card",
                class="text-[11px] text-muted-foreground",
              ),
            ],
          ),
          @UiNative.box(
            class="flex-1 min-w-0 p-3 rounded-(--radius-panel) bg-card border border-border-soft shadow-sm flex flex-col gap-1",
            [
              @UiNative.label(
                "shadow-sm",
                class="text-xs font-mono font-semibold text-foreground",
              ),
              @UiNative.label(
                "Subtle lift",
                class="text-[11px] text-muted-foreground",
              ),
            ],
          ),
          @UiNative.box(
            class="flex-1 min-w-0 p-3 rounded-(--radius-panel) bg-card border border-border-soft shadow-md flex flex-col gap-1",
            [
              @UiNative.label(
                "shadow-md",
                class="text-xs font-mono font-semibold text-foreground",
              ),
              @UiNative.label(
                "Popover depth",
                class="text-[11px] text-muted-foreground",
              ),
            ],
          ),
          @UiNative.box(
            class="flex-1 min-w-0 p-3 rounded-(--radius-panel) bg-card border border-border-soft shadow-lg flex flex-col gap-1",
            [
              @UiNative.label(
                "shadow-lg",
                class="text-xs font-mono font-semibold text-foreground",
              ),
              @UiNative.label(
                "Modal floating",
                class="text-[11px] text-muted-foreground",
              ),
            ],
          ),
          @UiNative.box(
            class="flex-1 min-w-0 p-3 rounded-(--radius-panel) bg-card border border-border-soft shadow-(--shadow-card) flex flex-col gap-1",
            [
              @UiNative.label(
                "shadow-card",
                class="text-xs font-mono font-semibold text-foreground",
              ),
              @UiNative.label(
                "Active recipe",
                class="text-[11px] text-muted-foreground",
              ),
            ],
          ),
        ]),
        @UiNative.box(class="w-full flex flex-row gap-5 items-start pt-1", [
          @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-2.5", [
            @UiNative.label(
              "SURFACE LADDER (HOLT)",
              class="text-[11px] font-semibold tracking-wider text-muted-foreground",
            ),
            surface_ladder,
            @UiNative.box(
              class="w-full p-3.5 rounded-(--radius-panel) bg-gradient-to-r from-primary to-info text-primary-foreground flex flex-row items-center justify-between gap-3",
              [
                @UiNative.box(class="flex flex-col gap-0.5 min-w-0", [
                  @UiNative.label(
                    "Linear Gradient · Primary → Info",
                    class="text-xs font-semibold text-primary-foreground",
                  ),
                  @UiNative.label(
                    "Native CAGradientLayer driven by FabricStyle tokens.",
                    class="text-[11px] text-primary-foreground opacity-90",
                  ),
                ]),
                @UiNative.box(
                  class="px-2.5 py-1 rounded-(--radius-control) bg-card text-foreground outline-2 outline-offset-2 outline-ring shrink-0",
                  [
                    @UiNative.label(
                      "Focus Ring",
                      class="text-[11px] font-mono font-semibold text-foreground",
                    ),
                  ],
                ),
              ],
            ),
          ]),
          @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-2.5", [
            @UiNative.label(
              "RADIUS & TYPOGRAPHY SPECIMENS",
              class="text-[11px] font-semibold tracking-wider text-muted-foreground",
            ),
            @UiNative.box(class="w-full flex flex-row gap-3", [
              @UiNative.box(
                class="flex-1 h-12 bg-primary text-primary-foreground rounded-(--radius-control) flex items-center justify-center",
                [
                  @UiNative.label(
                    "control",
                    class="text-xs font-semibold text-primary-foreground",
                  ),
                ],
              ),
              @UiNative.box(
                class="flex-1 h-12 bg-panel border border-border rounded-(--radius-panel) flex items-center justify-center",
                [
                  @UiNative.label(
                    "panel",
                    class="text-xs font-semibold text-foreground",
                  ),
                ],
              ),
              @UiNative.box(
                class="flex-1 h-12 bg-card border border-border shadow-(--shadow-card) rounded-(--radius-card) flex items-center justify-center",
                [
                  @UiNative.label(
                    "card",
                    class="text-xs font-semibold text-foreground",
                  ),
                ],
              ),
            ]),
            @UiNative.box(
              class="w-full p-3 rounded-(--radius-panel) bg-panel border border-border-soft flex flex-row items-baseline justify-between gap-3",
              [
                @UiNative.label(
                  "Display",
                  class="text-xl font-bold text-foreground",
                ),
                @UiNative.label(
                  "Heading",
                  class="text-base font-semibold text-foreground",
                ),
                @UiNative.label("Body 14", class="text-sm text-foreground"),
                @UiNative.label(
                  "Caption",
                  class="text-xs text-muted-foreground",
                ),
                @UiNative.label(
                  "Mono",
                  class="text-xs font-mono text-text-accent",
                ),
              ],
            ),
          ]),
        ]),
      ],
      title="Elevation, Surface Ladder & Native FX",
      design=ds,
      extra_class="p-5 gap-3",
    ),

    // Overlays, Callouts, Disclosure & Live Data Table Card
    @UiNative.card(
      [
        @UiNative.box(class="w-full flex flex-row gap-5 items-start", [
          @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-2.5", [
            @UiNative.box(class="flex flex-row flex-wrap items-center gap-2", [
              @UiNative.with_testid(
                @UiNative.kit_button(
                  "Open Dialog",
                  variant="primary",
                  size="sm",
                  design=ds,
                  on_press=GallerySetDialogOpen(true),
                ),
                "gallery-open-dialog-btn",
              ),
              @UiNative.kit_button(
                "Show Toast",
                variant="secondary",
                size="sm",
                design=ds,
                on_press=ClipboardDone(
                  "Preview", "DesignSystemSpec tokens synced!",
                ),
              ),
            ]),
            @UiNative.callout(
              [
                @UiNative.label(
                  "Info · Tokens compiled cleanly inside UiNativeReconciler.",
                  class="text-xs text-foreground",
                ),
              ],
              title="Zero Hardcoded Colors",
              tone="info",
              design=ds,
            ),
            @UiNative.box(class="w-full flex flex-row gap-2", [
              @UiNative.box(class="flex-1 min-w-0", [
                @UiNative.callout(
                  [
                    @UiNative.label(
                      "12/12 pairs pass.",
                      class="text-[11px] text-foreground",
                    ),
                  ],
                  title="Success",
                  tone="success",
                  design=ds,
                ),
              ]),
              @UiNative.box(class="flex-1 min-w-0", [
                @UiNative.callout(
                  [
                    @UiNative.label(
                      "Check hover ink.",
                      class="text-[11px] text-foreground",
                    ),
                  ],
                  title="Warning",
                  tone="warning",
                  design=ds,
                ),
              ]),
            ]),
            @UiNative.accordion(
              [
                {
                  id: "tokens",
                  title: "How are on-colors chosen for solid fills?",
                  open: m.gallery_accordion_open == "tokens",
                  body: @UiNative.empty_state(
                    title="APCA + OKLCH Solver",
                    detail="White unless background L* >= 0.76 and APCA prefers dark ink.",
                    design=ds,
                  ),
                },
              ],
              design=ds,
              on_toggle=fn(id) { GalleryToggleAccordion(id) },
            ),
          ]),
          @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-2", [
            @UiNative.label(
              "LIVE CONTRAST AUDIT TABLE",
              class="text-[11px] font-semibold tracking-wider text-muted-foreground",
            ),
            @UiNative.data_table(
              [
                { id: "pair", label: "Pair", },
                { id: "wcag", label: "WCAG", },
                { id: "apca", label: "APCA", },
              ],
              snap.audits
              .iter()
              .take(5)
              .map(fn(a) -> @UiNative.DataTableRow {
                {
                  id: a.pair,
                  cells: [
                    a.pair,
                    "\{a.wcag}:1",
                    "Lc \{a.apca.abs().round().to_int()}",
                  ],
                }
              })
              .collect(),
              selected_id="accent / surface",
              design=ds,
            ),
          ]),
        ]),
      ],
      title="Overlays, Feedback & Data Table",
      design=ds,
      extra_class="p-5 gap-3",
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
              "HOLT export",
              variant="secondary",
              size="sm",
              design=preview_ds,
              on_press=CopyText("MoonBit code", m.config.to_moonbit_code()),
            ),
            "header-export-mbt",
          ),
          @UiNative.with_testid(
            @UiNative.kit_button(
              "Export & Share ↓",
              variant="primary",
              size="sm",
              design=preview_ds,
              on_press=SetTab(Export),
            ),
            "header-export-tab",
          ),
          @UiNative.with_testid(
            @UiNative.kit_button(
              "Gallery →",
              variant="outline",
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

  if m.gallery_dialog_open {
    children.push(
      @UiNative.with_testid(
        @UiNative.dialog(
          [
            @UiNative.paragraph(
              "Applies the active DesignSystemSpec palette, corner geometry, and contrast targets across UiKit.",
              class="text-xs text-muted-foreground",
            ),
            @UiNative.box(class="flex flex-row justify-end gap-2 pt-2", [
              @UiNative.kit_button(
                "Cancel",
                variant="outline",
                size="sm",
                design=preview_ds,
                on_press=GallerySetDialogOpen(false),
              ),
              @UiNative.kit_button(
                "Confirm",
                variant="primary",
                size="sm",
                design=preview_ds,
                on_press=GallerySetDialogOpen(false),
              ),
            ]),
          ],
          open=true,
          title="Replace the HOLT theme?",
          design=preview_ds,
          on_dismiss=GallerySetDialogOpen(false),
        ),
        "gallery-dialog",
      ),
    )
  }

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
