///|
/// Tab 2 (`Components Gallery`): Complete UiNative + UiKit showcase driven live by
/// the active `DesignSystemSpec` (Hero Overview, Actions/Badges, Form Controls,
/// Elevation & Native FX, Typography Scale, Tabs/Accordion/Nav, Overlays/Alerts/Skeleton,
/// 3 Real Cards row, and Filterable Invoice Table).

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

  let demo_tab_body = match m.gallery_demo_tab {
    "tokens" =>
      @UiNative.box(
        class="p-3 rounded-(--radius-panel) bg-panel border border-border-soft flex flex-col gap-1",
        [
          @UiNative.label(
            "Semantic Token Snapshot",
            class="text-xs font-bold text-foreground",
          ),
          @UiNative.paragraph(
            "--color-primary: \{snap.semantic_slots[6].1} · --color-surface: \{snap.surface_hex}",
            class="text-[11px] font-mono text-muted-foreground",
          ),
        ],
      )
    "activity" =>
      @UiNative.box(
        class="p-3 rounded-(--radius-panel) bg-panel border border-border-soft flex flex-col gap-1",
        [
          @UiNative.label(
            "Recent Design Sync",
            class="text-xs font-bold text-foreground",
          ),
          @UiNative.paragraph(
            "Compiled \{snap.token_count} semantic tokens · Audit \{snap.audit_passed}/\{snap.audit_total} passed.",
            class="text-xs text-muted-foreground",
          ),
        ],
      )
    "settings" =>
      @UiNative.box(
        class="p-3 rounded-(--radius-panel) bg-panel border border-border-soft flex flex-col gap-1",
        [
          @UiNative.label(
            "Geometry & Material",
            class="text-xs font-bold text-foreground",
          ),
          @UiNative.paragraph(
            "Surface: \{m.config.shape.surface.name()} · Curve: \{m.config.shape.corner_curve.name()} · Border: \{m.config.shape.border_width}px",
            class="text-xs text-muted-foreground",
          ),
        ],
      )
    _ =>
      @UiNative.box(
        class="p-3 rounded-(--radius-panel) bg-panel border border-border-soft flex flex-col gap-1",
        [
          @UiNative.label(
            "DesignSystemSpec Pipeline",
            class="text-xs font-bold text-foreground",
          ),
          @UiNative.paragraph(
            "Every token flows from ColorsDesign OKLCH solver → TailwindTokens → UiKitRecipes → UiAppKit.",
            class="text-xs text-muted-foreground",
          ),
        ],
      )
  }

  let alerts_data = [
    (
      "deploy", "info", "Deploy succeeded", "Tokens propagated to native target.",
    ),
    ("gamut", "warning", "Gamut check", "High-chroma hue clamped smoothly."),
    (
      "contrast", "success", "Contrast verified", "12/12 pairs meet active threshold.",
    ),
  ]
  let alert_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  let mut any_dismissed = false
  for al in alerts_data {
    if m.gallery_dismissed_alerts.get(al.0).unwrap_or(false) {
      any_dismissed = true
    } else {
      alert_nodes.push(
        @UiNative.callout(
          [
            @UiNative.box(
              class="w-full flex flex-row items-center justify-between gap-2",
              [
                @UiNative.label(al.3, class="text-xs text-foreground"),
                @UiNative.kit_button(
                  "Dismiss",
                  variant="ghost",
                  size="sm",
                  design=ds,
                  on_press=GalleryDismissAlert(al.0),
                ),
              ],
            ),
          ],
          title=al.2,
          tone=al.1,
          design=ds,
        ),
      )
    }
  }
  if any_dismissed {
    alert_nodes.push(
      @UiNative.kit_button(
        "Restore all alerts",
        variant="outline",
        size="sm",
        design=ds,
        on_press=GalleryRestoreAlerts,
      ),
    )
  }

  let invoices = [
    ("INV-2041", "Stripe Treasury", "Paid", "success-soft", 2400),
    ("INV-2042", "Codex Desktop Sync", "Pending", "warning-soft", 980),
    ("INV-2043", "HOLT AppKit Pro", "Paid", "success-soft", 1650),
    ("INV-2044", "Vercel Edge CDN", "Overdue", "destructive-soft", 420),
    ("INV-2045", "Design Token Audit", "Paid", "info-soft", 760),
  ]
  let inv_q = m.gallery_table_filter.trim().to_lower()
  let inv_rows : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  let mut selected_count = 0
  let mut selected_sum = 0
  for inv in invoices {
    let id = inv.0
    let customer = inv.1
    let status = inv.2
    let tone = inv.3
    let amt = inv.4
    let is_sel = m.gallery_selected_invoices.get(id).unwrap_or(false)
    if is_sel {
      selected_count += 1
      selected_sum += amt
    }
    if !inv_q.is_empty() &&
      !id.to_lower().contains(inv_q) &&
      !customer.to_lower().contains(inv_q) &&
      !status.to_lower().contains(inv_q) {
      continue
    }
    let row_cls = if is_sel {
      "w-full px-3 py-2 rounded-lg bg-panel border border-primary flex flex-row items-center justify-between gap-3"
    } else {
      "w-full px-3 py-2 rounded-lg bg-surface border border-border-soft flex flex-row items-center justify-between gap-3"
    }
    inv_rows.push(
      @UiNative.row_button(
        on_press=GalleryToggleInvoice(id),
        selected=is_sel,
        testid="invoice-row-\{id}",
        class=row_cls,
        [
          @UiNative.label(
            if is_sel {
              "☑ " + id
            } else {
              "☐ " + id
            },
            class="text-xs font-mono font-semibold text-foreground w-24 shrink-0",
          ),
          @UiNative.label(
            customer,
            class="text-xs text-foreground flex-1 min-w-0 truncate",
          ),
          @UiNative.badge(status, tone~, design=ds),
          @UiNative.label(
            "$\{amt}",
            class="text-xs font-mono font-bold text-foreground w-16 shrink-0",
          ),
        ],
      ),
    )
  }

  let spark_bars : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for h in [22, 28, 25, 34, 30, 38, 42] {
    spark_bars.push(
      @UiNative.box(
        class="flex-1 h-[\{h}] rounded-t-sm bg-primary opacity-85",
        [],
      ),
    )
  }

  @UiNative.box(class="flex flex-col gap-4", testid="tab-content-gallery", [
    // Hero Overview Card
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
                on_press=JumpToExport,
              ),
              @UiNative.kit_button(
                "Open App Showcase",
                variant="secondary",
                design=ds,
                on_press=SetTab(Showcase),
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
                  on_press=GalleryShowToast(
                    "Primary", "Primary action triggered",
                  ),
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

    // Elevation, Shadows, Surface Ladder, Gradient, Focus Ring & Typography Scale Card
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
              "RADIUS & TYPOGRAPHY SCALE",
              class="text-[11px] font-semibold tracking-wider text-muted-foreground",
            ),
            @UiNative.box(class="w-full flex flex-row gap-3", [
              @UiNative.box(
                class="flex-1 h-11 bg-primary text-primary-foreground rounded-(--radius-control) flex items-center justify-center",
                [
                  @UiNative.label(
                    "control",
                    class="text-xs font-semibold text-primary-foreground",
                  ),
                ],
              ),
              @UiNative.box(
                class="flex-1 h-11 bg-panel border border-border rounded-(--radius-panel) flex items-center justify-center",
                [
                  @UiNative.label(
                    "panel",
                    class="text-xs font-semibold text-foreground",
                  ),
                ],
              ),
              @UiNative.box(
                class="flex-1 h-11 bg-card border border-border shadow-(--shadow-card) rounded-(--radius-card) flex items-center justify-center",
                [
                  @UiNative.label(
                    "card",
                    class="text-xs font-semibold text-foreground",
                  ),
                ],
              ),
            ]),
            @UiNative.box(
              class="w-full p-3 rounded-(--radius-panel) bg-panel border border-border-soft flex flex-col gap-1.5",
              [
                @UiNative.label(
                  "Display 32 · One token table drives native & web",
                  class="text-2xl font-bold tracking-tight text-foreground truncate",
                ),
                @UiNative.box(
                  class="w-full flex flex-row flex-wrap items-baseline justify-between gap-2",
                  [
                    @UiNative.label(
                      "Heading 18",
                      class="text-lg font-semibold text-foreground",
                    ),
                    @UiNative.label("Body 14", class="text-sm text-foreground"),
                    @UiNative.label(
                      "Caption 12",
                      class="text-xs text-muted-foreground",
                    ),
                    @UiNative.label(
                      "DesignSystemSpec::oklch()",
                      class="text-xs font-mono text-text-accent",
                    ),
                  ],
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

    // Tabs, Accordion & Navigation + Overlays & Alerts Row
    @UiNative.box(class="w-full flex flex-row gap-4 items-start", [
      @UiNative.card(
        [
          @UiNative.tabs(
            [
              ("overview", "Overview"),
              ("tokens", "Tokens"),
              ("activity", "Activity"),
              ("settings", "Settings"),
            ],
            active=m.gallery_demo_tab,
            design=ds,
            on_select=fn(v) { GallerySetDemoTab(v) },
          ),
          demo_tab_body,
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
              {
                id: "export",
                title: "What does the HOLT export emit?",
                open: m.gallery_accordion_open == "export",
                body: @UiNative.paragraph(
                  "Emits DesignSystemSpec JSON, MoonBit source, and Tailwind v4 CSS @theme variables.",
                  class="text-xs text-muted-foreground",
                ),
              },
            ],
            design=ds,
            on_toggle=fn(id) { GalleryToggleAccordion(id) },
          ),
          @UiNative.box(
            class="w-full flex flex-row flex-wrap items-center justify-between gap-2 pt-1",
            [
              @UiNative.breadcrumb(
                [
                  ("holt", "holt"),
                  ("design-system", "design-system"),
                  ("tokens", "tokens"),
                ],
                design=ds,
              ),
              @UiNative.pagination(
                page=m.gallery_page,
                total_pages=3,
                design=ds,
                on_page=fn(p) { GallerySetPage(p) },
              ),
            ],
          ),
        ],
        title="Tabs, Accordion & Navigation",
        design=ds,
        extra_class="flex-1 min-w-0 p-5 gap-2.5",
      ),
      @UiNative.card(
        [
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
              "Success Toast",
              variant="secondary",
              size="sm",
              design=ds,
              on_press=GalleryShowToast(
                "Synced", "DesignSystemSpec tokens synced!",
              ),
            ),
            @UiNative.kit_button(
              "Simulate Progress",
              variant="outline",
              size="sm",
              design=ds,
              on_press=GallerySimulateProgress,
            ),
          ]),
          @UiNative.box(class="w-full flex flex-col gap-2", alert_nodes),
          @UiNative.box(
            class="w-full p-3 rounded-(--radius-panel) bg-surface border border-border-soft flex flex-row items-center gap-3",
            [
              @UiNative.skeleton(
                variant="avatar",
                design=ds,
                extra_class="w-10 h-10 rounded-full bg-raised shrink-0",
              ),
              @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-1.5", [
                @UiNative.skeleton(
                  variant="text",
                  design=ds,
                  extra_class="h-3 w-3/4 rounded-md bg-raised",
                ),
                @UiNative.skeleton(
                  variant="text",
                  design=ds,
                  extra_class="h-3 w-1/2 rounded-md bg-raised",
                ),
              ]),
            ],
          ),
        ],
        title="Overlays, Alerts & Skeleton",
        design=ds,
        extra_class="flex-1 min-w-0 p-5 gap-2.5",
      ),
    ]),

    // 3 Real Cards Row (Pricing, Team Profile, Stat Metric)
    @UiNative.box(class="w-full flex flex-row gap-4 items-stretch", [
      @UiNative.card(
        [
          @UiNative.box(
            class="flex flex-row items-center justify-between gap-2",
            [
              @UiNative.label(
                "Team plan",
                class="text-base font-bold text-foreground",
              ),
              @UiNative.badge("Popular", tone="info-soft", design=ds),
            ],
          ),
          @UiNative.label(
            "$24 / seat / month",
            class="text-lg font-bold font-mono text-text-accent",
          ),
          @UiNative.label(
            "✓ Unlimited themes · OKLCH solver",
            class="text-xs text-muted-foreground",
          ),
          @UiNative.label(
            "✓ MoonBit + Tailwind v4 export",
            class="text-xs text-muted-foreground",
          ),
          @UiNative.kit_button(
            "Start 14-day trial →",
            variant="primary",
            size="sm",
            design=ds,
            on_press=GalleryShowToast("Trial", "Started 14-day Pro trial"),
          ),
        ],
        design=ds,
        extra_class="flex-1 min-w-0 p-4 gap-2",
      ),
      @UiNative.card(
        [
          @UiNative.box(class="flex flex-row items-center gap-2.5", [
            @UiNative.avatar("ML", size="md", tone="accent", design=ds),
            @UiNative.box(class="flex flex-col min-w-0 flex-1", [
              @UiNative.label(
                "Mara Lindqvist",
                class="text-sm font-bold text-foreground truncate",
              ),
              @UiNative.label(
                "Design Systems Lead",
                class="text-xs text-muted-foreground truncate",
              ),
            ]),
            @UiNative.badge("Online", tone="success-soft", dot=true, design=ds),
          ]),
          @UiNative.paragraph(
            "“Calibrating luminance in OKLCH eliminated half our contrast bugs.”",
            class="text-xs text-muted-foreground",
          ),
          @UiNative.box(
            class="flex flex-row items-center justify-between gap-2 pt-1",
            [
              @UiNative.box(class="flex flex-row items-center gap-1", [
                @UiNative.avatar("AL", size="sm", tone="neutral", design=ds),
                @UiNative.avatar("MJ", size="sm", tone="accent", design=ds),
                @UiNative.avatar("RS", size="sm", tone="neutral", design=ds),
              ]),
              @UiNative.kit_button(
                "Message",
                variant="outline",
                size="sm",
                design=ds,
                on_press=SetTab(Showcase),
              ),
            ],
          ),
        ],
        design=ds,
        extra_class="flex-1 min-w-0 p-4 gap-2",
      ),
      @UiNative.card(
        [
          @UiNative.box(
            class="flex flex-row items-center justify-between gap-2",
            [
              @UiNative.label(
                "Audit pass rate",
                class="text-sm font-bold text-foreground",
              ),
              @UiNative.badge("+4.2%", tone="success-soft", design=ds),
            ],
          ),
          @UiNative.label(
            "98.6%",
            class="text-2xl font-bold font-mono text-foreground",
          ),
          @UiNative.box(
            class="w-full h-[46] flex flex-row items-end gap-1.5 pt-1",
            spark_bars,
          ),
          @UiNative.label(
            "12 pairs · \{m.config.target.name()} · last 30 days",
            class="text-[11px] text-muted-foreground",
          ),
        ],
        design=ds,
        extra_class="flex-1 min-w-0 p-4 gap-2",
      ),
    ]),

    // Filterable Invoice Data Table
    @UiNative.card(
      [
        @UiNative.box(
          class="w-full flex flex-row items-center justify-between gap-3",
          [
            @UiNative.with_testid(
              @UiKit.input(
                value=m.gallery_table_filter,
                placeholder="Filter invoices…",
                design=ds,
                on_input=fn(v) { GallerySetTableFilter(v) },
                extra_class="w-[260] h-8 text-xs",
              ),
              "invoice-filter-input",
            ),
            @UiNative.label(
              "Selected \{selected_count} · Total $\{selected_sum}",
              class="text-xs font-mono text-foreground",
            ),
          ],
        ),
        @UiNative.box(class="w-full flex flex-col gap-1.5", inv_rows),
      ],
      title="Data Table · Filterable Invoices",
      detail="Click any row to toggle selection; status badges & currency totals react immediately.",
      design=ds,
      extra_class="p-5 gap-2.5",
    ),
  ])
}
