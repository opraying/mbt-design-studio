///|
/// Tab 3 (`App Showcase`): Mock macOS window hosting an interactive
/// Agent Workbench (3-pane) and Cloud Dashboard (2-pane) driven live by the
/// active `DesignSystemSpec` including `inactive_accent` window-focus transitions.

///|
fn render_agent_workbench(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot
  let threads = [
    ("migration", "herdr/moonbit-migration", "OKLCH solver + UiAppKit", "2m"),
    ("contrast", "colors/apca-contrast", "On-fill dark ink threshold", "18m"),
    ("spring", "motion/spring-curves", "Interruptible spring settle", "1h"),
    ("glass", "appkit/glass-blur", "NSVisualEffectView backdrop", "3h"),
    ("ci", "ci/native-matrix", "Verify native + js builds", "1d"),
  ]
  let thread_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for t in threads {
    let active = t.0 == m.showcase_active_thread
    let bar_cls = if active {
      if m.showcase_window_active {
        "w-[3] h-7 rounded-full bg-primary shrink-0"
      } else {
        "w-[3] h-7 rounded-full bg-inactive-accent shrink-0"
      }
    } else {
      "w-[3] h-7 rounded-full bg-transparent shrink-0"
    }
    let row_cls = if active {
      "w-full p-2 rounded-lg bg-panel border border-border flex flex-row items-center gap-2"
    } else {
      "w-full p-2 rounded-lg bg-surface hover:bg-hover flex flex-row items-center gap-2"
    }
    thread_nodes.push(
      @UiNative.row_button(
        on_press=ShowcaseSelectThread(t.0),
        selected=active,
        testid="showcase-thread-\{t.0}",
        class=row_cls,
        [
          @UiNative.box(class=bar_cls, []),
          @UiNative.box(class="flex-1 min-w-0 flex flex-col gap-0.5", [
            @UiNative.box(
              class="w-full flex flex-row items-center justify-between gap-1",
              [
                @UiNative.label(
                  t.1,
                  class="text-[11px] font-semibold text-foreground truncate",
                ),
                @UiNative.label(
                  t.3,
                  class="text-[9.5px] text-muted-foreground shrink-0",
                ),
              ],
            ),
            @UiNative.label(
              t.2,
              class="text-[10px] text-muted-foreground truncate",
            ),
          ]),
        ],
      ),
    )
  }

  let palette_dots : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for slot in snap.semantic_slots {
    palette_dots.push(
      @UiNative.box(
        class="w-4 h-4 rounded-sm bg-[\{slot.1}] border border-border-soft",
        [],
      ),
    )
  }

  let sent_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for msg in m.showcase_sent_messages {
    sent_nodes.push(
      @UiNative.box(class="w-full flex flex-row justify-end", [
        @UiNative.box(
          class="max-w-[420] px-3 py-2 rounded-(--radius-panel) bg-primary text-primary-foreground",
          [@UiNative.label(msg, class="text-xs text-primary-foreground")],
        ),
      ]),
    )
  }

  @UiNative.box(class="w-full flex flex-row min-h-[520]", [
    // Left rail
    @UiNative.box(
      class="w-[214] shrink-0 bg-panel border-r border-border p-3 flex flex-col justify-between gap-3",
      [
        @UiNative.box(class="flex flex-col gap-2", [
          @UiNative.kit_button(
            "+ New thread",
            variant="secondary",
            size="sm",
            design=ds,
            extra_class="w-full",
            on_press=ShowcaseSelectThread("migration"),
          ),
          @UiNative.label(
            "WORKTREE SESSIONS",
            class="text-[9.5px] font-semibold tracking-wider text-muted-foreground pt-1",
          ),
          @UiNative.box(class="flex flex-col gap-1", thread_nodes),
        ]),
        @UiNative.box(
          class="p-2.5 rounded-(--radius-panel) bg-surface border border-border-soft flex flex-col gap-1.5",
          [
            @UiNative.kit_progress(
              value=0.62,
              label="Context window 62%",
              design=ds,
            ),
          ],
        ),
      ],
    ),
    // Center conversation + diff + composer
    @UiNative.box(
      class="flex-1 min-w-0 bg-canvas flex flex-col justify-between",
      [
        @UiNative.box(
          class="w-full px-4 py-2.5 bg-surface border-b border-border flex flex-row items-center justify-between gap-2",
          [
            @UiNative.box(class="flex flex-row items-center gap-2 min-w-0", [
              @UiNative.label(
                "herdr/moonbit-migration",
                class="text-xs font-bold text-foreground truncate",
              ),
              @UiNative.badge(
                "73 passing",
                tone="success-soft",
                dot=true,
                design=ds,
              ),
            ]),
            @UiNative.kit_button(
              "Open PR",
              variant="outline",
              size="sm",
              design=ds,
              on_press=GalleryShowToast(
                "Pull Request", "Draft PR ready from herdr/moonbit-migration",
              ),
            ),
          ],
        ),
        @UiNative.box(class="p-4 flex flex-col gap-3", [
          @UiNative.box(class="w-full flex flex-row justify-end", [
            @UiNative.box(
              class="max-w-[440] px-3.5 py-2 rounded-(--radius-panel) bg-primary text-primary-foreground",
              [
                @UiNative.paragraph(
                  "Calibrate the semantic palette solver in OKLCH and verify WCAG AA on both Light and Dark surfaces.",
                  class="text-xs text-primary-foreground",
                ),
              ],
            ),
          ]),
          @UiNative.box(
            class="w-full p-3.5 rounded-(--radius-panel) bg-card border border-border-soft flex flex-col gap-2.5",
            [
              @UiNative.box(class="flex flex-row items-center gap-2", [
                @UiNative.avatar("CA", size="sm", tone="accent", design=ds),
                @UiNative.label(
                  "Codex Agent",
                  class="text-xs font-bold text-foreground",
                ),
                @UiNative.badge(
                  "Completed 3 steps",
                  tone="info-soft",
                  design=ds,
                ),
              ]),
              @UiNative.paragraph(
                "Solved 6-hue 50–900 ramps via ColorsDesign.generate_accessible_scale, bound 12 HOLT slots, and aligned UiAppKit shadow/outline layers.",
                class="text-xs text-foreground",
              ),
              @UiNative.row_button(
                on_press=ShowcaseToggleTool,
                testid="showcase-tool-toggle",
                class="w-full px-2.5 py-1.5 rounded-md bg-panel border border-border-soft flex flex-row items-center justify-between gap-2",
                [
                  @UiNative.label(
                    if m.showcase_tool_open {
                      "▾ moon test --target native — 73/73 passed"
                    } else {
                      "▸ moon test --target native — 73/73 passed"
                    },
                    class="text-[11px] font-mono font-semibold text-foreground",
                  ),
                  @UiNative.badge("PASS", tone="success-soft", design=ds),
                ],
              ),
              if m.showcase_tool_open {
                @UiNative.box(
                  class="w-full p-2.5 rounded-md bg-elevated border border-border-soft flex flex-col gap-0.5",
                  [
                    @UiNative.label(
                      "--- ColorsDesign/accessible_theme.mbt (+38 / -9)",
                      class="text-[10.5px] font-mono text-muted-foreground",
                    ),
                    @UiNative.label(
                      "+ pub fn solve_fill_pair(bg : Color, min_ratio~ : Double) -> FillPair",
                      class="text-[10.5px] font-mono text-success",
                    ),
                    @UiNative.label(
                      "- let legacy_l = rgb_naive_lightness(c)",
                      class="text-[10.5px] font-mono text-destructive",
                    ),
                  ],
                )
              } else {
                @UiNative.box(class="h-0", [])
              },
              @UiNative.box(
                class="w-full pt-1 flex flex-row items-center justify-between gap-2",
                [
                  @UiNative.label(
                    "Review status: \{m.showcase_approval}",
                    class="text-[11px] font-mono text-muted-foreground",
                  ),
                  @UiNative.box(class="flex flex-row items-center gap-1.5", [
                    @UiNative.kit_button(
                      "Reject",
                      variant="outline",
                      size="sm",
                      design=ds,
                      on_press=ShowcaseSetApproval("rejected"),
                    ),
                    @UiNative.kit_button(
                      "Approve",
                      variant="success",
                      size="sm",
                      design=ds,
                      on_press=ShowcaseSetApproval("approved"),
                    ),
                  ]),
                ],
              ),
            ],
          ),
          @UiNative.box(class="flex flex-col gap-2", sent_nodes),
        ]),
        @UiNative.box(
          class="w-full px-4 py-3 bg-surface border-t border-border flex flex-row items-center gap-2",
          [
            @UiNative.with_testid(
              @UiKit.input(
                value=m.showcase_composer,
                placeholder="Ask the agent to inspect a contrast pair or run tests…",
                design=ds,
                on_input=fn(v) { ShowcaseSetComposer(v) },
                extra_class="flex-1 h-9 text-xs",
              ),
              "showcase-composer-input",
            ),
            @UiNative.with_testid(
              @UiNative.kit_button(
                "Send ↑",
                variant="primary",
                size="sm",
                design=ds,
                on_press=ShowcaseSendMessage,
              ),
              "showcase-send-btn",
            ),
          ],
        ),
      ],
    ),
    // Right inspector
    @UiNative.box(
      class="w-[216] shrink-0 bg-panel border-l border-border p-3 flex flex-col gap-3",
      [
        @UiNative.label(
          "CHANGES",
          class="text-[9.5px] font-semibold tracking-wider text-muted-foreground",
        ),
        @UiNative.box(class="flex flex-col gap-1.5", [
          @UiNative.box(
            class="px-2 py-1.5 rounded-md bg-surface border border-border-soft flex flex-row justify-between",
            [
              @UiNative.label(
                "accessible.mbt",
                class="text-[10.5px] font-mono text-foreground truncate",
              ),
              @UiNative.label(
                "+38 -9",
                class="text-[10.5px] font-mono text-success shrink-0",
              ),
            ],
          ),
          @UiNative.box(
            class="px-2 py-1.5 rounded-md bg-surface border border-border-soft flex flex-row justify-between",
            [
              @UiNative.label(
                "appkit_visuals.mbt",
                class="text-[10.5px] font-mono text-foreground truncate",
              ),
              @UiNative.label(
                "+24 -4",
                class="text-[10.5px] font-mono text-success shrink-0",
              ),
            ],
          ),
        ]),
        @UiNative.separator(design=ds),
        @UiNative.label(
          "ACTIVE PALETTE",
          class="text-[9.5px] font-semibold tracking-wider text-muted-foreground",
        ),
        @UiNative.box(
          class="flex flex-row flex-wrap items-center gap-1.5",
          palette_dots,
        ),
        @UiNative.separator(design=ds),
        @UiNative.label(
          "THEME SPEC",
          class="text-[9.5px] font-semibold tracking-wider text-muted-foreground",
        ),
        @UiNative.badge(
          m.config.shape.surface.name(),
          tone="neutral",
          design=ds,
        ),
        @UiNative.badge(
          m.config.shape.corner_curve.name(),
          tone="info-soft",
          design=ds,
        ),
      ],
    ),
  ])
}

///|
fn render_cloud_dashboard(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let nav_items = [
    ("dashboard", "Dashboard"),
    ("payments", "Payments & Ledger"),
    ("customers", "Customers"),
    ("deployments", "Deployments"),
    ("observability", "Observability"),
  ]
  let nav_nodes : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for item in nav_items {
    let active = item.0 == m.showcase_dash_nav
    let cls = if active {
      if m.showcase_window_active {
        "w-full px-2.5 py-1.5 rounded-md bg-primary text-primary-foreground flex flex-row items-center"
      } else {
        "w-full px-2.5 py-1.5 rounded-md bg-inactive-accent text-primary-foreground flex flex-row items-center"
      }
    } else {
      "w-full px-2.5 py-1.5 rounded-md bg-transparent text-foreground flex flex-row items-center"
    }
    nav_nodes.push(
      @UiNative.row_button(
        on_press=ShowcaseSetDashNav(item.0),
        selected=active,
        class=cls,
        [
          @UiNative.label(
            item.1,
            class=if active {
              "text-xs font-semibold text-primary-foreground"
            } else {
              "text-xs text-foreground"
            },
          ),
        ],
      ),
    )
  }

  let throughput_bars : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  let heights = [36, 54, 48, 72, 64, 88, 76, 94]
  let labels = ["00", "03", "06", "09", "12", "15", "18", "21"]
  for i in 0..<heights.length() {
    throughput_bars.push(
      @UiNative.box(
        class="flex-1 min-w-0 h-[100] flex flex-col items-center justify-end gap-1",
        [
          @UiNative.box(
            class="w-full h-[\{heights[i]}] rounded-t-sm bg-primary",
            [],
          ),
          @UiNative.label(
            labels[i],
            class="text-[9px] font-mono text-muted-foreground",
          ),
        ],
      ),
    )
  }

  @UiNative.box(class="w-full flex flex-row min-h-[520]", [
    @UiNative.box(
      class="w-[196] shrink-0 bg-panel border-r border-border p-3 flex flex-col justify-between gap-3",
      [
        @UiNative.box(class="flex flex-col gap-1", nav_nodes),
        @UiNative.box(
          class="p-2.5 rounded-(--radius-panel) bg-surface border border-border-soft flex flex-col gap-1",
          [
            @UiNative.badge("Healthy", tone="success-soft", dot=true, design=ds),
            @UiNative.label(
              "MoonBit Edge 99.9%",
              class="text-[11px] font-mono text-foreground",
            ),
          ],
        ),
      ],
    ),
    @UiNative.box(class="flex-1 min-w-0 bg-canvas p-4 flex flex-col gap-3", [
      @UiNative.box(
        class="w-full flex flex-row items-center justify-between gap-2",
        [
          @UiNative.box(class="flex flex-col", [
            @UiNative.label(
              "Revenue & System Health",
              class="text-base font-bold text-foreground",
            ),
            @UiNative.label(
              "Section: \{m.showcase_dash_nav}",
              class="text-xs text-muted-foreground",
            ),
          ]),
          @UiNative.kit_button(
            "+ New Release",
            variant="primary",
            size="sm",
            design=ds,
            on_press=GalleryShowToast(
              "Release", "Promoted native + js artifact",
            ),
          ),
        ],
      ),
      @UiNative.callout(
        [
          @UiNative.label(
            "Zero-downtime native rollout active in us-east & eu-central.",
            class="text-xs text-foreground",
          ),
        ],
        title="Scheduled deployment window",
        tone="info",
        design=ds,
      ),
      @UiNative.box(class="w-full flex flex-row gap-3", [
        @UiNative.card(
          [
            @UiNative.label(
              "$148,920",
              class="text-lg font-bold font-mono text-foreground",
            ),
            @UiNative.badge("+18.4%", tone="success-soft", design=ds),
          ],
          title="Net volume (30d)",
          design=ds,
          extra_class="flex-1 min-w-0",
        ),
        @UiNative.card(
          [
            @UiNative.label(
              "2,841",
              class="text-lg font-bold font-mono text-foreground",
            ),
            @UiNative.badge("+214 active", tone="info-soft", design=ds),
          ],
          title="Workspaces",
          design=ds,
          extra_class="flex-1 min-w-0",
        ),
        @UiNative.card(
          [
            @UiNative.label(
              "1.42 ms",
              class="text-lg font-bold font-mono text-foreground",
            ),
            @UiNative.badge("Native 6.25×", tone="success-soft", design=ds),
          ],
          title="Median solve p50",
          design=ds,
          extra_class="flex-1 min-w-0",
        ),
      ]),
      @UiNative.box(class="w-full flex flex-row gap-3 items-stretch", [
        @UiNative.card(
          [
            @UiNative.box(
              class="w-full flex flex-row items-end gap-2 pt-2",
              throughput_bars,
            ),
          ],
          title="Throughput by hour",
          design=ds,
          extra_class="flex-[1.3] min-w-0",
        ),
        @UiNative.card(
          [
            @UiNative.field(
              @UiKit.input(
                value=m.showcase_invite_email,
                placeholder="teammate@opraying.dev",
                design=ds,
                on_input=fn(v) { ShowcaseSetInviteEmail(v) },
              ),
              label="Teammate email",
              design=ds,
            ),
            @UiNative.kit_button(
              "Send invite",
              variant="primary",
              size="sm",
              design=ds,
              on_press=ShowcaseSendInvite,
            ),
          ],
          title="Quick team invite",
          design=ds,
          extra_class="flex-1 min-w-0",
        ),
      ]),
    ]),
  ])
}

///|
fn render_showcase_tab(
  m : StudioModel,
  ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let active = m.showcase_window_active
  let dot1 = if active { "bg-destructive" } else { "bg-raised" }
  let dot2 = if active { "bg-warning" } else { "bg-raised" }
  let dot3 = if active { "bg-success" } else { "bg-raised" }

  @UiNative.box(class="flex flex-col gap-3", testid="tab-content-showcase", [
    @UiNative.box(
      class="w-full rounded-(--radius-card) border border-border shadow-lg overflow-hidden bg-surface flex flex-col",
      [
        // Window Titlebar
        @UiNative.box(
          class="w-full px-4 py-2.5 bg-panel border-b border-border flex flex-row items-center justify-between gap-3",
          [
            @UiNative.box(class="flex flex-row items-center gap-3", [
              @UiNative.box(class="flex flex-row items-center gap-1.5", [
                @UiNative.box(class="w-3 h-3 rounded-full \{dot1}", []),
                @UiNative.box(class="w-3 h-3 rounded-full \{dot2}", []),
                @UiNative.box(class="w-3 h-3 rounded-full \{dot3}", []),
              ]),
              @UiNative.label(
                "holt — herdr-moonbit-migration",
                class="text-xs font-semibold text-foreground",
              ),
            ]),
            @UiNative.toggle_group(
              [("agent", "Agent workbench"), ("dashboard", "Cloud dashboard")],
              active=m.showcase_screen,
              design=ds,
              on_toggle=fn(v) { ShowcaseSetScreen(v) },
            ),
            @UiNative.box(class="flex flex-row items-center gap-2.5", [
              @UiNative.label(
                if active {
                  "Window active"
                } else {
                  "Window inactive"
                },
                class="text-[11px] font-medium text-muted-foreground",
              ),
              @UiNative.with_testid(
                @UiNative.kit_switch(
                  checked=active,
                  label="Window active",
                  design=ds,
                  on_toggle=ShowcaseToggleWindowActive,
                ),
                "showcase-window-active-switch",
              ),
              @UiNative.avatar("ML", size="sm", tone="accent", design=ds),
            ]),
          ],
        ),
        if m.showcase_screen == "dashboard" {
          render_cloud_dashboard(m, ds)
        } else {
          render_agent_workbench(m, ds)
        },
        // Window Status Bar
        @UiNative.box(
          class="w-full px-4 py-1.5 bg-panel border-t border-border flex flex-row items-center justify-between gap-2",
          [
            @UiNative.label(
              "⌥ herdr/moonbit-migration · ✓ 73 tests · 0 warnings",
              class="text-[11px] font-mono text-muted-foreground",
            ),
            @UiNative.label(
              "MoonBit · native + js · HOLT \{m.config.shape.surface.name()}",
              class="text-[11px] font-mono text-muted-foreground",
            ),
          ],
        ),
      ],
    ),
  ])
}
