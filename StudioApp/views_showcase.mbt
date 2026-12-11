///|
/// Tab 3 ("App Showcase"): framed app window hosting the HOLT / Codex-style
/// agent workbench and the cloud dashboard. The structure and class strings
/// mirror the Web reference markup ("view-app" in ColorStudio) 1:1;
/// Web-only state selectors ("in-data-[win=inactive]:", "data-[sel=on]:",
/// accordion grid-rows trick) are expressed as model-driven conditionals.

///|
/// Showcase action button backed by `@UiNative.row_button` + `@UiKitSkinCore.part_class`
/// with Signature-Style press feedback.
fn show_button(
  ds : @TailwindTokens.DesignSystemSpec,
  text : String,
  on_press~ : StudioMsg,
  variant~ : String = "primary",
  size~ : String = "md",
  box_class~ : String,
  label_class~ : String,
  testid? : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let motion = "hover:[translate:var(--lift-x)_var(--lift-y)] active:[translate:var(--press-x)_var(--press-y)] active:[scale:var(--press-scale)]"
  let root_cls = @UiKitSkinCore.part_class(
    ds,
    "button.root.\{variant}.\{size}",
    extra="\{motion} \{box_class}",
  )
  let label_key = match size {
    "sm" | "lg" | "icon" => "button.label.\{variant}.\{size}"
    _ => "button.label.\{variant}"
  }
  let lbl_cls = @UiKitSkinCore.part_class(ds, label_key, extra=label_class)
  @UiNative.row_button(on_press~, testid?, class=root_cls, [
    @UiNative.label(text, class=lbl_cls),
  ])
}

///|
fn sc_eyebrow(text : String) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.label(
    text,
    class="text-xs font-semibold uppercase tracking-wider text-muted-foreground",
  )
}

///|
fn sc_fixed2(x : Double) -> String {
  js_to_fixed(x, 2)
}

///|
fn sc_radius(v : Double) -> String {
  if v >= 9999.0 {
    "full"
  } else if v == v.round() {
    "\{v.to_int()}px"
  } else {
    "\{v}px"
  }
}

///|
/// The five Web threads: (model id, status dot class, title, age).
let sc_threads : Array[(String, String, String, String)] = [
  ("migration", "bg-success", "Fix on-color solver", "now"),
  ("contrast", "bg-warning", "Spring easing tokens", "12m"),
  ("spring", "bg-info", "HOLT palette export", "1h"),
  ("glass", "bg-raised", "Gallery polish pass", "3h"),
  ("ci", "bg-raised", "Bump opraying/colors", "Tue"),
]

///|
fn sc_user_bubble(
  text : String,
  accent_bg : String,
  key? : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(
    key?,
    class="self-end max-w-[80%] px-4 py-2.5 rounded-(--radius-card) \{accent_bg} shadow-xs",
    [
      @UiNative.paragraph(
        text,
        class="text-sm leading-snug text-primary-foreground",
      ),
    ],
  )
}

///|
fn sc_msg_avatar() -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(
    class="w-7 h-7 rounded-(--radius-control) bg-panel border border-border-soft flex flex-row items-center justify-center shrink-0",
    [@UiNative.label("◐", class="text-xs font-bold text-foreground")],
  )
}

///|
fn sc_diff_stat(
  plus : String,
  minus : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(class="flex flex-row items-center gap-1.5 shrink-0", [
    @UiNative.box(
      class="px-1.5 py-0.5 rounded bg-success-soft border border-success",
      [
        @UiNative.label(
          plus,
          class="font-mono text-[11px] font-semibold text-foreground",
        ),
      ],
    ),
    @UiNative.box(
      class="px-1.5 py-0.5 rounded bg-destructive-soft border border-destructive",
      [
        @UiNative.label(
          minus,
          class="font-mono text-[11px] font-semibold text-foreground",
        ),
      ],
    ),
  ])
}

///|
fn sc_diff_line(
  text : String,
  row_class : String,
  text_class : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(class="px-3.5 py-0.5 \{row_class}", [
    @UiNative.paragraph(
      text,
      class="text-xs font-mono leading-relaxed \{text_class}",
    ),
  ])
}

///|
fn sc_change_row(
  name : String,
  plus : String,
  minus : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(
    class="flex flex-row items-center justify-between gap-2 h-8 px-2 rounded-(--radius-control) hover:bg-hover",
    [
      @UiNative.label(name, class="font-mono text-xs text-foreground truncate"),
      sc_diff_stat(plus, minus),
    ],
  )
}

///|
fn sc_check_row(
  dot : String,
  name : String,
  value : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(class="flex flex-row items-center justify-between gap-2", [
    @UiNative.box(class="flex flex-row items-center gap-2", [
      @UiNative.box(class="w-2 h-2 rounded-full \{dot}", []),
      @UiNative.label(name, class="text-sm text-foreground"),
    ]),
    @UiNative.label(value, class="text-xs font-mono text-muted-foreground"),
  ])
}

///|
fn sc_spec_row(k : String, v : String) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(class="flex flex-row items-center justify-between gap-2", [
    @UiNative.label(k, class="text-xs font-mono text-muted-foreground"),
    @UiNative.label(v, class="text-xs font-mono text-foreground truncate"),
  ])
}

///|
fn sc_workspace_item(
  glyph : String,
  text : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(
    class="flex flex-row items-center gap-2.5 h-9 px-3 rounded-(--radius-control) hover:bg-hover",
    [
      @UiNative.label(
        glyph,
        class="w-4 text-center text-sm text-muted-foreground",
      ),
      @UiNative.label(text, class="text-sm text-muted-foreground"),
    ],
  )
}

///|
fn sc_plan_done_mark() -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(
    class="w-4 h-4 rounded-full bg-success flex flex-row items-center justify-center shrink-0",
    [
      @UiNative.label(
        "✓",
        class="text-[10px] leading-none font-bold text-success-foreground max-h-full",
      ),
    ],
  )
}

///|
fn render_agent_workbench(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot
  let win_active = m.showcase_window_active
  let accent_bg = if win_active { "bg-primary" } else { "bg-inactive-accent" }
  let accent_border = if win_active {
    "border-primary"
  } else {
    "border-inactive-accent"
  }

  // ── Threads (#app-threads) ──
  let thread_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  let mut thread_title = sc_threads[0].2
  for t in sc_threads {
    let sel = t.0 == m.showcase_active_thread
    if sel {
      thread_title = t.2
    }
    let row : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
    if sel {
      row.push(
        @UiNative.box(
          key="sc-thread-bar",
          class="absolute left-0 top-2 bottom-2 w-0.5 rounded-full \{accent_bg}",
          [],
        ),
      )
    }
    row.push(
      @UiNative.box(
        key="sc-thread-dot",
        class="w-2 h-2 rounded-full \{t.1} shrink-0",
        [],
      ),
    )
    row.push(
      @UiNative.label(
        t.2,
        key="sc-thread-title",
        class=if sel {
          "truncate flex-1 text-sm text-foreground font-medium"
        } else {
          "truncate flex-1 text-sm text-muted-foreground"
        },
      ),
    )
    row.push(
      @UiNative.label(
        t.3,
        key="sc-thread-age",
        class=if sel {
          "text-xs font-mono font-medium text-muted-foreground shrink-0"
        } else {
          "text-xs font-mono text-muted-foreground shrink-0"
        },
      ),
    )
    thread_nodes.push(
      @UiNative.box(
        on_press=ShowcaseSelectThread(t.0),
        key="sc-thread-\{t.0}",
        testid="showcase-thread-\{t.0}",
        class=if sel {
          "relative w-full flex flex-row items-center gap-2.5 h-9 pl-3 pr-2 rounded-(--radius-control) bg-sidebar-accent"
        } else {
          "relative w-full flex flex-row items-center gap-2.5 h-9 pl-3 pr-2 rounded-(--radius-control) bg-transparent hover:bg-hover"
        },
        row,
      ),
    )
  }

  // ── Active palette ribbon (#app-ribbon) ──
  let ribbon : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  let mut accent_hex = "—"
  for slot in snap.semantic_slots {
    if slot.0 == "accent" {
      accent_hex = slot.1.to_upper()
    }
    ribbon.push(
      @UiNative.box(
        class="h-8 rounded-(--radius-control) border border-border-soft bg-[\{slot.1}]",
        [],
      ),
    )
  }

  // ── Spec read-out (#app-spec-readout) ──
  let r_control = ds.tokens.radii.get("control").unwrap_or(0.0)
  let r_card = ds.tokens.radii.get("card").unwrap_or(0.0)
  let dur_norm = m.config.durations.get("normal").unwrap_or(250.0)
  // NOTE: the Web shows the spring tab selected in the motion editor
  // ("ui.spring", default "bouncy"); the model has no such field.
  let spec_rows = [
    sc_spec_row("accent", accent_hex),
    sc_spec_row("radius", "\{sc_radius(r_control)} / \{sc_radius(r_card)}"),
    sc_spec_row("curve", m.config.shape.corner_curve.name()),
    sc_spec_row("type", "×\{sc_fixed2(m.config.type_scale)}"),
    sc_spec_row("motion", "\{dur_norm.round().to_int()}ms · bouncy"),
  ]

  // ── Conversation (#app-messages) ──
  // NOTE: the Web accordion starts closed while the model flag starts "true",
  // so the flag is read inverted to keep the default state identical.
  let tool_open = !m.showcase_tool_open
  let tool_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    @UiNative.box(
      on_press=ShowcaseToggleTool,
      key="sc-tool-hdr",
      testid="showcase-tool-toggle",
      class="w-full flex flex-row items-center justify-between gap-3 h-10 px-3.5 bg-panel",
      [
        @UiNative.box(class="flex flex-row items-center gap-2.5 min-w-0", [
          sc_plan_done_mark(),
          @UiNative.label(
            "moon test --target native",
            class="font-mono text-xs text-foreground truncate",
          ),
        ]),
        @UiNative.box(class="flex flex-row items-center gap-2.5 shrink-0", [
          @UiNative.label(
            "1.8s",
            class="text-xs text-muted-foreground font-mono",
          ),
          @UiNative.label(
            "›",
            class=if tool_open {
              "text-sm text-muted-foreground rotate-90"
            } else {
              "text-sm text-muted-foreground"
            },
          ),
        ]),
      ],
    ),
  ]
  if tool_open {
    tool_nodes.push(
      @UiNative.box(
        key="sc-tool-body",
        class="p-3.5 bg-code border-t border-border overflow-hidden",
        [
          @UiNative.label(
            "test \"pick_on_fill keeps white text on saturated green\" ... ok",
            class="text-xs font-mono leading-relaxed text-code-foreground whitespace-pre",
          ),
          @UiNative.label(
            "test \"solve_fill_pair darkens a bright fill\" ............. ok",
            class="text-xs font-mono leading-relaxed text-code-foreground whitespace-pre",
          ),
          @UiNative.label(
            "Total tests: 70, passed: 70, failed: 0.",
            class="text-xs font-mono leading-relaxed text-code-foreground whitespace-pre",
          ),
        ],
      ),
    )
  }

  let agent_col : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    @UiNative.paragraph(
      "The on-color was picked by a WCAG 2.1 ratio race, which overweights green. I switched it to an APCA + OKLCH rule and let the fill darken when white misses the target.",
      key="sc-agent-intro",
      class="text-sm text-foreground",
    ),
    // Plan card
    @UiNative.box(
      key="sc-agent-plan",
      class="p-3.5 rounded-(--radius-panel) bg-card [backdrop-filter:var(--surface-backdrop)] border border-border flex flex-col gap-2.5 shadow-xs",
      [
        sc_eyebrow("Plan"),
        @UiNative.box(class="flex flex-row items-center gap-2.5", [
          sc_plan_done_mark(),
          @UiNative.paragraph(
            "Reproduce with #16a34a / #059669 / #22c55e",
            class="text-sm text-muted-foreground line-through",
          ),
        ]),
        @UiNative.box(class="flex flex-row items-center gap-2.5", [
          sc_plan_done_mark(),
          @UiNative.rich_text(
            [
              @UiNative.text_run("Add "),
              @UiNative.text_run("solve_fill_pair", class="font-mono text-xs"),
              @UiNative.text_run(" to ColorsDesign"),
            ],
            class="text-sm text-muted-foreground line-through",
          ),
        ]),
        @UiNative.box(class="flex flex-row items-center gap-2.5", [
          @UiNative.box(
            class="w-4 h-4 rounded-full border-2 \{accent_border} flex flex-row items-center justify-center shrink-0",
            [
              @UiNative.box(
                class="w-1.5 h-1.5 rounded-full \{accent_bg} animate-pulse",
                [],
              ),
            ],
          ),
          @UiNative.paragraph(
            "Regression tests for green, teal, orange, yellow, violet",
            class="text-sm font-medium text-foreground",
          ),
        ]),
      ],
    ),
    // Tool call accordion
    @UiNative.box(
      key="sc-agent-tool",
      class="rounded-(--radius-panel) border border-border overflow-hidden",
      tool_nodes,
    ),
    // Diff card
    @UiNative.box(
      key="sc-agent-diff",
      class="rounded-(--radius-panel) border border-border overflow-hidden",
      [
        @UiNative.box(
          class="h-9 px-3.5 bg-panel border-b border-border flex flex-row items-center justify-between gap-2",
          [
            @UiNative.label(
              "ColorsDesign/accessible_theme.mbt",
              class="text-xs font-mono text-foreground truncate",
            ),
            sc_diff_stat("+38", "−9"),
          ],
        ),
        @UiNative.box(class="bg-code", [
          sc_diff_line(
            "@@ fn generate_surface_scheme", "", "text-muted-foreground",
          ),
          sc_diff_line(
            "- let on_accent = pick_on_color(accent, seed.enforce_wcag)", "bg-destructive-soft",
            "text-code-foreground",
          ),
          sc_diff_line(
            "+ let (accent_fill, on_accent) = solve_fill(accent)", "bg-success-soft",
            "text-code-foreground",
          ),
          sc_diff_line(
            "+ let button_primary = accent_fill", "bg-success-soft", "text-code-foreground",
          ),
          sc_diff_line(
            "let on_button_primary = on_accent", "", "text-code-foreground",
          ),
        ]),
      ],
    ),
  ]
  // Approval bar (#app-approval, collapses once answered)
  if m.showcase_approval == "pending" {
    agent_col.push(
      @UiNative.box(
        key="sc-agent-approval",
        class="p-3.5 rounded-(--radius-panel) bg-accent border \{accent_border} flex flex-row flex-wrap items-center justify-between gap-3",
        [
          @UiNative.box(
            class="flex flex-row flex-wrap items-baseline gap-x-1",
            [
              @UiNative.label(
                "Apply 2 edits",
                class="text-sm font-semibold text-foreground",
              ),
              @UiNative.paragraph(
                "and publish opraying/colors@0.4.1 to the local registry?",
                class="text-sm text-muted-foreground",
              ),
            ],
          ),
          @UiNative.box(class="flex flex-row items-center gap-2 shrink-0", [
            show_button(
              ds,
              "Reject",
              on_press=ShowcaseSetApproval("rejected"),
              variant="ghost",
              size="sm",
              box_class="bg-transparent hover:bg-hover",
              label_class="text-xs text-foreground",
            ),
            show_button(
              ds,
              "Approve",
              on_press=ShowcaseSetApproval("approved"),
              variant="primary",
              size="sm",
              box_class="\{accent_bg} hover:opacity-90",
              label_class="text-xs text-primary-foreground",
            ),
          ]),
        ],
      ),
    )
  }

  let message_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    sc_user_bubble(
      "Green accent buttons render black text and look muddy. Fix it at the solver, not per component.",
      accent_bg,
      key="sc-msg-user-0",
    ),
    @UiNative.box(
      key="sc-msg-agent-0",
      class="flex flex-row gap-3 max-w-[92%]",
      [
        sc_msg_avatar(),
        @UiNative.box(class="flex flex-col gap-3 min-w-0 flex-1", agent_col),
      ],
    ),
  ]
  // Composer submissions: user bubble + the agent's canned reply.
  for i in 0..<m.showcase_sent_messages.length() {
    let msg = m.showcase_sent_messages[i]
    message_nodes.push(sc_user_bubble(msg, accent_bg, key="sc-msg-sent-u-\{i}"))
    message_nodes.push(
      @UiNative.box(
        key="sc-msg-sent-a-\{i}",
        class="flex flex-row gap-3 max-w-[92%]",
        [
          sc_msg_avatar(),
          @UiNative.paragraph(
            "On it — I’ll update the DesignSystemSpec for “\{m.config.name}” and re-run the \{snap.audit_total}-pair contrast audit.",
            class="text-sm text-foreground pt-1",
          ),
        ],
      ),
    )
  }

  let workspace_grid_cls = if m.viewport_w < 1180.0 {
    "flex flex-col min-h-[680px]"
  } else {
    "grid grid-cols-[232px_1fr_296px] min-h-[680px]"
  }
  @UiNative.box(class=workspace_grid_cls, [
    // ── Left nav rail ──
    @UiNative.box(
      class="flex flex-col bg-sidebar border-r border-sidebar-border p-3 gap-4 min-w-0",
      [
        show_button(
          ds,
          "＋ New thread",
          on_press=ShowcaseSelectThread("migration"),
          variant="primary",
          size="md",
          box_class="\{accent_bg} hover:opacity-90 w-full",
          label_class="text-sm text-primary-foreground",
        ),
        @UiNative.box(class="flex flex-col gap-0.5", [
          @UiNative.box(class="px-3 pb-1", [sc_eyebrow("Threads")]),
          @UiNative.box(class="flex flex-col gap-0.5", thread_nodes),
        ]),
        @UiNative.box(class="flex flex-col gap-0.5", [
          @UiNative.box(class="px-3 pb-1", [sc_eyebrow("Workspace")]),
          sc_workspace_item("⌥", "Branches"),
          sc_workspace_item("◫", "Design tokens"),
          sc_workspace_item("⚙", "Settings"),
        ]),
        @UiNative.box(
          class="mt-auto p-3 rounded-(--radius-panel) bg-card [backdrop-filter:var(--surface-backdrop)] border border-border flex flex-col gap-2 shadow-xs",
          [
            @UiNative.box(class="flex flex-row items-center justify-between", [
              @UiNative.label(
                "Context window",
                class="text-xs font-semibold text-foreground",
              ),
              @UiNative.label(
                "62%",
                class="text-xs font-mono text-muted-foreground",
              ),
            ]),
            @UiNative.box(class="h-1.5 rounded-full bg-panel overflow-hidden", [
              @UiNative.box(class="h-full w-[62%] rounded-full \{accent_bg}", []),
            ]),
            @UiNative.label(
              "124k of 200k tokens",
              class="text-xs text-muted-foreground",
            ),
          ],
        ),
      ],
    ),
    // ── Thread / conversation column ──
    @UiNative.box(class="flex flex-col min-w-0 bg-background", [
      @UiNative.box(
        class="h-12 px-5 border-b border-border flex flex-row items-center justify-between gap-3",
        [
          @UiNative.box(
            class="flex-1 flex flex-row items-center gap-2.5 min-w-0",
            [
              @UiNative.label(
                thread_title,
                class="text-sm font-semibold text-foreground truncate min-w-0",
              ),
              @UiNative.box(
                class="flex flex-row items-center h-6 px-2 min-w-0 overflow-hidden rounded-full bg-panel border border-border-soft",
                [
                  @UiNative.label(
                    "herdr/moonbit-migration",
                    class="text-xs font-mono text-muted-foreground truncate min-w-0",
                  ),
                ],
              ),
            ],
          ),
          @UiNative.box(class="flex flex-row items-center gap-2 shrink-0", [
            @UiNative.box(
              class="flex flex-row items-center gap-1.5 h-6 px-2.5 rounded-full bg-success-soft border border-success",
              [
                @UiNative.box(class="w-1.5 h-1.5 rounded-full bg-success", []),
                @UiNative.label(
                  "73 passing",
                  class="text-xs font-medium text-foreground",
                ),
              ],
            ),
            show_button(
              ds,
              "Open PR",
              on_press=GalleryShowToast(
                "Pull Request", "Draft PR ready from herdr/moonbit-migration",
              ),
              variant="secondary",
              size="sm",
              box_class="hover:bg-hover",
              label_class="text-xs text-secondary-foreground",
            ),
          ]),
        ],
      ),
      @UiNative.scroll(
        class="flex-1 p-5 flex flex-col gap-4 h-[560px]",
        message_nodes,
      ),
      // Composer (#app-composer)
      @UiNative.box(
        class="m-4 mt-0 p-2.5 rounded-(--radius-card) bg-card [backdrop-filter:var(--surface-backdrop)] border border-border shadow-(--shadow-card) flex flex-col gap-2",
        [
          @UiNative.text_field(
            value=m.showcase_composer,
            placeholder="Ask the agent to change the design system…",
            on_edit=fn(v) { ShowcaseSetComposer(v) },
            on_submit=fn(_v) { ShowcaseSendMessage },
            testid="showcase-composer-input",
            class="w-full h-9 px-2 bg-transparent border-0 outline-none text-sm text-foreground placeholder:text-muted-foreground",
          ),
          @UiNative.box(
            class="flex flex-row items-center justify-between gap-2",
            [
              @UiNative.box(class="flex flex-row items-center gap-1.5", [
                @UiNative.box(
                  class="flex flex-row items-center h-7 px-2.5 rounded-full bg-panel border border-border-soft",
                  [
                    @UiNative.label(
                      "@ Add context",
                      class="text-xs font-medium text-muted-foreground",
                    ),
                  ],
                ),
                @UiNative.box(
                  class="flex flex-row items-center h-7 px-2.5 rounded-full bg-panel border border-border-soft",
                  [
                    @UiNative.label(
                      "fable-5.2",
                      class="text-xs font-mono text-muted-foreground",
                    ),
                  ],
                ),
              ]),
              show_button(
                ds,
                "↑",
                on_press=ShowcaseSendMessage,
                variant="primary",
                size="icon",
                testid="showcase-send-btn",
                box_class="w-8 h-8 \{accent_bg} hover:opacity-90",
                label_class="text-sm text-primary-foreground",
              ),
            ],
          ),
        ],
      ),
    ]),
    // ── Right context aside ──
    @UiNative.box(
      class="flex flex-col bg-surface-under border-l border-border p-4 gap-5 min-w-0",
      [
        @UiNative.box(class="flex flex-col gap-1.5", [
          @UiNative.box(class="flex flex-row items-center justify-between", [
            sc_eyebrow("Changes"),
            @UiNative.label(
              "3 files",
              class="text-xs font-mono text-muted-foreground",
            ),
          ]),
          sc_change_row("accessible_theme.mbt", "+38", "−9"),
          sc_change_row("theme_generator.mbt", "+21", "−14"),
          sc_change_row("accessible_theme_test.mbt", "+164", "−0"),
        ]),
        @UiNative.box(class="flex flex-col gap-2", [
          sc_eyebrow("Checks"),
          sc_check_row("bg-success", "moon check --deny-warn", "0 warn"),
          sc_check_row("bg-success", "native + js tests", "143"),
          sc_check_row("bg-warning", "visual review", "pending"),
        ]),
        @UiNative.box(class="flex flex-col gap-2", [
          @UiNative.box(class="flex flex-row items-center justify-between", [
            sc_eyebrow("Active palette"),
            @UiNative.label(
              if m.config.is_dark {
                "dark"
              } else {
                "light"
              },
              class="text-xs font-mono text-muted-foreground",
            ),
          ]),
          @UiNative.box(class="grid grid-cols-6 gap-1.5", ribbon),
        ]),
        @UiNative.box(
          class="mt-auto p-3.5 rounded-(--radius-panel) bg-card [backdrop-filter:var(--surface-backdrop)] border border-border flex flex-col gap-2 shadow-xs",
          [
            @UiNative.label(
              "Design system",
              class="text-xs font-semibold text-foreground",
            ),
            @UiNative.box(class="flex flex-col gap-1", spec_rows),
          ],
        ),
      ],
    ),
  ])
}

///|
fn sc_dash_heading(
  text : String,
  extra : String,
  line_height : Double,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  // Web: `text-[10.5px]` sets only the size; the line height is inherited
  // from the `text-xs` nav column, so headings are exactly as tall as items.
  @UiNative.box(class="px-2.5 py-1.5 \{extra}", [
    @UiNative.label(
      text,
      class="text-[10.5px] leading-[\{line_height}px] font-semibold uppercase tracking-wider text-muted-foreground",
    ),
  ])
}

///|
fn sc_dash_nav_item(
  m : StudioModel,
  id : String,
  text : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let sel = id == m.showcase_dash_nav
  @UiNative.box(
    on_press=ShowcaseSetDashNav(id),
    class=if sel {
      "px-2.5 py-1.5 rounded-(--radius-control) bg-sidebar-accent"
    } else {
      "px-2.5 py-1.5 rounded-(--radius-control) hover:bg-hover"
    },
    [
      @UiNative.label(
        text,
        class=if sel {
          "text-xs font-semibold text-sidebar-accent-foreground"
        } else {
          "text-xs text-muted-foreground"
        },
      ),
    ],
  )
}

///|
fn sc_kpi_card(
  title : String,
  value : String,
  chip : String,
  chip_class : String,
  chip_text_class : String,
  rest : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let chip_bleed = if chip_class.contains("border") {
    "h-[19px] -my-[3px]"
  } else {
    "h-[17px] -my-0.5"
  }
  @UiNative.box(
    class="p-4 rounded-(--radius-card) bg-card [backdrop-filter:var(--surface-backdrop)] border border-border shadow-(--shadow-card) flex flex-col gap-1.5 min-w-0",
    [
      @UiNative.label(title, class="text-xs text-muted-foreground"),
      @UiNative.label(
        value,
        class="text-2xl font-bold tracking-tight font-mono text-foreground truncate",
      ),
      // Web: an inline chip inside an 11px line box; its py-0.5 (+ border)
      // paints outside the line and does not grow the card.
      @UiNative.box(class="flex flex-row items-center gap-x-1", [
        @UiNative.box(
          class="shrink-0 flex flex-col justify-center px-1.5 \{chip_bleed} rounded \{chip_class}",
          [
            @UiNative.label(
              chip,
              class="text-[11px] font-semibold \{chip_text_class}",
            ),
          ],
        ),
        @UiNative.label(rest, class="text-[11px] text-foreground"),
      ]),
    ],
  )
}

///|
fn sc_legend(dot : String, text : String) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(class="flex flex-row items-center gap-1", [
    @UiNative.box(class="w-2 h-2 rounded-full \{dot}", []),
    @UiNative.label(text, class="text-[10.5px] text-muted-foreground"),
  ])
}

///|
fn sc_activity_row(
  dot : String,
  text : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]],
  age : String,
  last : Bool,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(
    class=if last {
      "flex flex-row items-center justify-between gap-3 py-2"
    } else {
      "flex flex-row items-center justify-between gap-3 py-2 border-b border-border-soft"
    },
    [
      @UiNative.box(class="flex flex-row items-center gap-2 min-w-0", [
        @UiNative.box(class="w-2 h-2 rounded-full \{dot} shrink-0", []),
        @UiNative.box(
          class="flex flex-row items-baseline gap-x-1 min-w-0",
          text,
        ),
      ]),
      @UiNative.label(
        age,
        class="text-xs text-muted-foreground font-mono shrink-0",
      ),
    ],
  )
}

///|
fn render_cloud_dashboard(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let xs_leading = match ds.tokens.text_scale.get("xs") {
    Some(e) => e.line_height
    None => 16.0
  }
  let card_cls = "p-4 rounded-(--radius-card) bg-card [backdrop-filter:var(--surface-backdrop)] border border-border shadow-(--shadow-card) flex flex-col min-w-0"
  let bars = [
    ("bg-chart-1", "h-[68%]"),
    ("bg-chart-2", "h-[52%]"),
    ("bg-chart-3", "h-[79%]"),
    ("bg-chart-1", "h-[92%]"),
    ("bg-chart-4", "h-[44%]"),
    ("bg-chart-2", "h-[71%]"),
    ("bg-chart-5", "h-[86%]"),
    ("bg-chart-1", "h-[96%]"),
  ]
  let bar_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for b in bars {
    bar_nodes.push(@UiNative.box(class="flex-1 rounded-t \{b.0} \{b.1}", []))
  }
  let day_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for d in ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Today"] {
    day_nodes.push(
      @UiNative.label(d, class="text-[11px] text-muted-foreground font-mono"),
    )
  }

  @UiNative.box(class="flex flex-row min-h-[680px]", [
    // ── Nav ──
    @UiNative.box(
      class="w-[210px] shrink-0 bg-sidebar border-r border-sidebar-border p-3.5 flex flex-col justify-between gap-4",
      [
        @UiNative.box(class="flex flex-col gap-1", [
          sc_dash_heading("Platform", "", xs_leading),
          sc_dash_nav_item(m, "dashboard", "Dashboard"),
          sc_dash_nav_item(m, "payments", "Payments & Ledger"),
          sc_dash_nav_item(m, "customers", "Customers"),
          sc_dash_nav_item(m, "deployments", "Deployments"),
          sc_dash_nav_item(m, "observability", "Observability"),
          sc_dash_heading("Workspace", "mt-3", xs_leading),
          sc_dash_nav_item(m, "design-tokens", "Design Tokens"),
          sc_dash_nav_item(m, "api-keys", "API Keys"),
          sc_dash_nav_item(m, "team-billing", "Team & Billing"),
        ]),
        @UiNative.box(
          class="p-3 rounded-(--radius-panel) bg-card [backdrop-filter:var(--surface-backdrop)] border border-border flex flex-col gap-2 shadow-sm",
          [
            @UiNative.label(
              "MoonBit Edge",
              class="text-xs font-semibold text-foreground",
            ),
            @UiNative.paragraph(
              "All 4 regions healthy · 99.98% uptime.",
              class="text-[11px] text-muted-foreground leading-snug",
            ),
            @UiNative.box(
              class="w-full h-1.5 rounded-full bg-surface-under overflow-hidden",
              [
                @UiNative.box(class="h-full bg-success rounded-full w-[92%]", []),
              ],
            ),
          ],
        ),
      ],
    ),
    // ── Main ──
    @UiNative.box(
      class="flex-1 min-w-0 p-6 flex flex-col gap-5 bg-background",
      [
        @UiNative.box(
          class="flex flex-row flex-wrap items-center justify-between gap-3",
          [
            @UiNative.box(class="min-w-0", [
              @UiNative.label(
                "Revenue & System Health",
                class="text-lg font-bold tracking-tight text-foreground",
              ),
              @UiNative.label(
                "Styled completely by your active theme seed and shape tokens.",
                class="text-xs text-muted-foreground mt-0.5",
              ),
            ]),
            @UiNative.box(class="flex flex-row items-center gap-2", [
              @UiNative.box(
                class="px-3 py-1.5 rounded-(--radius-control) bg-secondary border border-border",
                [
                  @UiNative.label(
                    "Last 30 days",
                    class="text-xs font-semibold text-secondary-foreground",
                  ),
                ],
              ),
              @UiNative.box(
                on_press=GalleryShowToast(
                  "Release", "Promoted native + js artifact",
                ),
                class="px-3.5 py-1.5 rounded-(--radius-control) bg-primary shadow-sm",
                [
                  @UiNative.label(
                    "+ New Release",
                    class="text-xs font-semibold text-primary-foreground",
                  ),
                ],
              ),
            ]),
          ],
        ),
        // Banner
        @UiNative.box(
          class="p-3 rounded-(--radius-panel) bg-info-soft border border-info flex flex-row flex-wrap items-center justify-between gap-2",
          [
            @UiNative.box(
              class="flex flex-row flex-wrap items-baseline gap-x-1",
              [
                @UiNative.label(
                  "Scheduled maintenance",
                  class="text-xs font-bold text-foreground",
                ),
                @UiNative.label(
                  "— eu-west rollout window Sunday 02:00 UTC.",
                  class="text-xs text-foreground",
                ),
              ],
            ),
            @UiNative.box(
              class="px-2.5 py-1 rounded-(--radius-control) bg-info",
              [
                @UiNative.label(
                  "Details",
                  class="text-[11px] leading-[14.67px] font-semibold text-info-foreground",
                ),
              ],
            ),
          ],
        ),
        // KPI cards
        @UiNative.box(class="grid grid-cols-3 gap-3.5", [
          sc_kpi_card(
            "Gross volume", "$148,920", "+18.4%", "bg-success-soft border border-success",
            "text-foreground", "vs last month",
          ),
          sc_kpi_card(
            "Active workspaces", "2,841", "+214", "bg-accent", "text-accent-foreground",
            "new this week",
          ),
          sc_kpi_card(
            "P99 compute latency", "1.42 ms", "Native", "bg-info-soft border border-info",
            "text-foreground", "6.25× faster",
          ),
        ]),
        // Chart + invite
        @UiNative.box(class="grid grid-cols-12 gap-4", [
          @UiNative.box(class="col-span-7 \{card_cls} gap-3", [
            @UiNative.box(
              class="flex flex-row flex-wrap items-center justify-between gap-2",
              [
                @UiNative.label(
                  "Throughput by target",
                  class="text-xs font-bold text-foreground",
                ),
                @UiNative.box(class="flex flex-row gap-2", [
                  sc_legend("bg-chart-1", "Native"),
                  sc_legend("bg-chart-2", "JS ESM"),
                  sc_legend("bg-chart-3", "Wasm"),
                ]),
              ],
            ),
            @UiNative.box(
              class="h-36 px-3 pt-4 pb-2 rounded-(--radius-panel) bg-surface-under border border-border-soft flex flex-row items-end gap-2.5",
              bar_nodes,
            ),
            @UiNative.box(class="flex flex-row justify-between", day_nodes),
          ]),
          @UiNative.box(class="col-span-5 \{card_cls} gap-3", [
            @UiNative.label(
              "Quick team invite",
              class="text-xs font-bold text-foreground",
            ),
            @UiNative.paragraph(
              "Share your theme bundle or invite collaborators.",
              class="text-[11px] text-muted-foreground",
            ),
            @UiNative.text_field(
              value=m.showcase_invite_email,
              on_edit=fn(v) { ShowcaseSetInviteEmail(v) },
              testid="showcase-invite-input",
              class="w-full px-3 py-1.5 rounded-(--radius-control) bg-control text-foreground border border-border text-xs focus:outline-none focus:ring-2 focus:ring-ring",
            ),
            @UiNative.box(class="flex flex-row gap-2", [
              @UiNative.box(
                on_press=ShowcaseSendInvite,
                class="flex-1 flex flex-row justify-center px-3 py-1.5 rounded-(--radius-control) bg-primary",
                [
                  @UiNative.label(
                    "Send invite",
                    class="text-xs font-semibold text-primary-foreground",
                  ),
                ],
              ),
              @UiNative.box(
                class="px-3 py-1.5 rounded-(--radius-control) bg-secondary border border-border",
                [
                  @UiNative.label(
                    "Copy link",
                    class="text-xs font-semibold text-secondary-foreground",
                  ),
                ],
              ),
            ]),
            @UiNative.box(
              class="pt-2 border-t border-border-soft flex flex-col gap-1.5",
              [
                @UiNative.box(
                  class="flex flex-row items-center justify-between gap-2",
                  [
                    @UiNative.label(
                      "opraying/colors@0.4.1",
                      class="text-[11px] text-foreground font-medium",
                    ),
                    @UiNative.box(
                      class="px-1.5 py-0.5 rounded bg-success-soft",
                      [
                        @UiNative.label(
                          "Published",
                          class="text-[11px] text-foreground font-mono",
                        ),
                      ],
                    ),
                  ],
                ),
                @UiNative.box(
                  class="flex flex-row items-center justify-between gap-2",
                  [
                    @UiNative.label(
                      "opraying/tailwind@0.4.0",
                      class="text-[11px] text-foreground font-medium",
                    ),
                    @UiNative.box(class="px-1.5 py-0.5 rounded bg-accent", [
                      @UiNative.label(
                        "Live",
                        class="text-[11px] text-accent-foreground font-mono",
                      ),
                    ]),
                  ],
                ),
              ],
            ),
          ]),
        ]),
        // Recent activity
        @UiNative.box(class="\{card_cls} gap-2", [
          @UiNative.label(
            "Recent activity",
            class="text-xs font-bold text-foreground",
          ),
          @UiNative.box(class="flex flex-col", [
            sc_activity_row(
              "bg-success",
              [
                @UiNative.label("release", class="text-xs text-foreground"),
                @UiNative.label(
                  "v0.4.0",
                  class="text-xs font-mono text-text-accent",
                ),
                @UiNative.label(
                  "promoted to production",
                  class="text-xs text-foreground truncate",
                ),
              ],
              "2m",
              false,
            ),
            sc_activity_row(
              "bg-warning",
              [
                @UiNative.label(
                  "p99 latency above budget in ap-south",
                  class="text-xs text-foreground truncate",
                ),
              ],
              "18m",
              false,
            ),
            sc_activity_row(
              "bg-destructive",
              [
                @UiNative.label(
                  "payment webhook retries exhausted (3)",
                  class="text-xs text-foreground truncate",
                ),
              ],
              "1h",
              true,
            ),
          ]),
        ]),
      ],
    ),
  ])
}

///|
fn render_showcase_tab(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let active = m.showcase_window_active
  let accent_bg = if active { "bg-primary" } else { "bg-inactive-accent" }
  let dot1 = if active { "bg-destructive" } else { "bg-raised" }
  let dot2 = if active { "bg-warning" } else { "bg-raised" }
  let dot3 = if active { "bg-success" } else { "bg-raised" }
  let tab_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for t in [("agent", "Agent workbench"), ("dashboard", "Cloud dashboard")] {
    let sel = t.0 == m.showcase_screen
    tab_nodes.push(
      @UiNative.box(
        on_press=ShowcaseSetScreen(t.0),
        testid="showcase-screen-\{t.0}",
        class=if sel {
          "flex flex-row items-center justify-center h-7 px-3.5 rounded-(--radius-control) bg-card shadow-sm"
        } else {
          "flex flex-row items-center justify-center h-7 px-3.5 rounded-(--radius-control) bg-transparent"
        },
        [
          @UiNative.label(
            t.1,
            class=if sel {
              "text-xs font-semibold text-foreground"
            } else {
              "text-xs font-semibold text-muted-foreground"
            },
          ),
        ],
      ),
    )
  }

  @UiNative.box(
    class="relative flex flex-col gap-6",
    testid="tab-content-showcase",
    [
      preview_canvas("showcase"),
      @UiNative.box(
        class="rounded-(--radius-card) border border-border overflow-hidden bg-window [backdrop-filter:var(--surface-backdrop)] shadow-2xl flex flex-col",
        [
          // Title bar
          @UiNative.box(
            class="relative h-12 px-4 bg-sidebar border-b border-border flex flex-row items-center justify-between gap-3 select-none",
            [
              @UiNative.box(class="flex flex-row items-center gap-3 min-w-0", [
                @UiNative.box(
                  class="flex flex-row items-center gap-2 shrink-0",
                  [
                    @UiNative.box(class="w-3 h-3 rounded-full \{dot1}", []),
                    @UiNative.box(class="w-3 h-3 rounded-full \{dot2}", []),
                    @UiNative.box(class="w-3 h-3 rounded-full \{dot3}", []),
                  ],
                ),
                @UiNative.box(
                  class="flex flex-row items-baseline gap-x-1 min-w-0",
                  [
                    @UiNative.label(
                      "holt",
                      class=if active {
                        "text-sm font-semibold text-foreground"
                      } else {
                        "text-sm font-semibold text-muted-foreground"
                      },
                    ),
                    @UiNative.label(
                      "— herdr-moonbit-migration",
                      class="text-sm font-normal text-muted-foreground truncate",
                    ),
                  ],
                ),
              ]),
              // Screen switcher (role=tablist)
              @UiNative.box(
                class="relative flex flex-row p-0.5 rounded-(--radius-control) bg-panel border border-border-soft",
                tab_nodes,
              ),
              @UiNative.box(class="flex flex-row items-center gap-3 shrink-0", [
                @UiNative.box(class="flex flex-row items-center gap-2", [
                  @UiNative.label(
                    "Window active",
                    class="text-xs text-muted-foreground",
                  ),
                  aria_switch_box(
                    on_press=ShowcaseToggleWindowActive,
                    aria_label="Window active",
                    checked=active,
                    testid="showcase-window-active-switch",
                    class=if active {
                      "relative flex flex-row items-center w-9 h-5 rounded-full p-0.5 bg-primary shrink-0"
                    } else {
                      "relative flex flex-row items-center w-9 h-5 rounded-full p-0.5 bg-raised shrink-0"
                    },
                    [
                      @UiNative.box(
                        class=if active {
                          "w-4 h-4 rounded-full bg-card shadow-sm translate-x-4"
                        } else {
                          "w-4 h-4 rounded-full bg-card shadow-sm"
                        },
                        [],
                      ),
                    ],
                  ),
                ]),
                @UiNative.box(
                  class="w-7 h-7 rounded-full \{accent_bg} flex flex-row items-center justify-center",
                  [
                    @UiNative.label(
                      "ML",
                      class="text-xs font-bold text-primary-foreground",
                    ),
                  ],
                ),
              ]),
            ],
          ),
          if m.showcase_screen == "dashboard" {
            render_cloud_dashboard(m, ds)
          } else {
            render_agent_workbench(m, ds)
          },
          // Status bar
          @UiNative.box(
            class="h-8 px-4 \{accent_bg} flex flex-row items-center justify-between gap-4",
            [
              @UiNative.box(class="flex flex-row items-center gap-4 min-w-0", [
                @UiNative.label(
                  "⌥ herdr/moonbit-migration",
                  class="text-xs font-medium text-primary-foreground truncate",
                ),
                @UiNative.label(
                  "✓ 73 tests",
                  class="text-xs font-medium text-primary-foreground",
                ),
                @UiNative.label(
                  "0 warnings",
                  class="text-xs font-medium text-primary-foreground",
                ),
              ]),
              @UiNative.label(
                if active {
                  "MoonBit · native + js"
                } else {
                  "window inactive · inactive_accent"
                },
                class="text-xs font-medium font-mono text-primary-foreground truncate",
              ),
            ],
          ),
        ],
      ),
      preview_texture("showcase"),
    ],
  )
}
