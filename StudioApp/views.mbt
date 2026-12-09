///|
/// Right Preview Workspace shell wrapped in `@UiNative.theme_scope("preview", ...)`:
/// top Web-v3 navigation tabs + library status + HOLT export, KPI strip,
/// active tab content (`Scales` / `Gallery` / `Showcase`), and modal overlays.

///|
fn tab_id_str(tab : StudioTab) -> String {
  match tab {
    Scales => "scales"
    Gallery => "gallery"
    Showcase => "showcase"
  }
}

///|
fn tab_from_str(s : String) -> StudioTab {
  match s {
    "gallery" => Gallery
    "showcase" => Showcase
    _ => Scales
  }
}

///|
/// Web KPI card: `p-3.5 rounded-xl bg-card border border-border flex flex-col gap-1 min-w-0`
/// with an 11px caption and a `flex items-center justify-between gap-2` value row.
fn kpi_card(
  caption : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]],
  value : String,
  trailing : @Ui.ViewNode[StudioMsg, @Ui.NoEnv],
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.box(
    class="p-3.5 rounded-xl bg-card border border-border flex flex-col gap-1 min-w-0",
    [
      @UiNative.box(class="flex flex-row items-baseline", caption),
      @UiNative.box(class="flex flex-row items-center justify-between gap-2", [
        @UiNative.label(
          value,
          class="text-lg font-bold tracking-tight font-mono text-foreground",
        ),
        trailing,
      ]),
    ],
  )
}

///|
/// Web KPI strip (index.html lines 400-429): `grid grid-cols-2 md:grid-cols-4 gap-3`.
fn render_kpi_strip(
  m : StudioModel,
  _ds : @TailwindTokens.DesignSystemSpec,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let snap = m.snapshot
  let pass = snap.audit_passed == snap.audit_total
  let caption_class = "text-[11px] text-muted-foreground font-medium"
  let target_name = match m.config.target {
    @TailwindTokens.ContrastTarget::Soft => "Soft"
    @TailwindTokens.ContrastTarget::Standard => "AA"
    @TailwindTokens.ContrastTarget::High => "AAA"
  }
  @UiNative.box(class="grid grid-cols-4 gap-3", [
    kpi_card(
      [
        @UiNative.label("WCAG Audit · ", class=caption_class),
        @UiNative.label(
          if m.config.enforce_wcag {
            target_name
          } else {
            target_name + " · raw"
          },
          class="text-[11px] text-muted-foreground font-medium font-mono",
        ),
      ],
      "\{snap.audit_passed}/\{snap.audit_total}",
      @UiNative.box(
        class=if pass {
          "px-2 py-0.5 rounded-full bg-success-soft border border-success shrink-0 flex flex-row items-center"
        } else {
          "px-2 py-0.5 rounded-full bg-destructive-soft border border-destructive shrink-0 flex flex-row items-center"
        },
        [
          @UiNative.label(
            if pass {
              "PASS"
            } else {
              "WARN"
            },
            class="text-[11px] font-bold text-foreground",
          ),
        ],
      ),
    ),
    kpi_card(
      [@UiNative.label("Step-500 L* spread", class=caption_class)],
      "Δ \{snap.oklch_l_spread}",
      @UiNative.box(
        class="px-2 py-0.5 rounded-full bg-accent min-w-0 flex flex-row items-center",
        [
          @UiNative.label(
            "HSL Δ \{snap.hsl_l_spread}",
            class="text-[11px] font-semibold text-accent-foreground truncate",
          ),
        ],
      ),
    ),
    kpi_card(
      [@UiNative.label("Generated tokens", class=caption_class)],
      "\{snap.token_count} + 35",
      @UiNative.label(
        "shadcn + Codex",
        class="text-[11px] text-muted-foreground truncate",
      ),
    ),
    kpi_card(
      [@UiNative.label("Live dogfood CSS rules", class=caption_class)],
      if m.sheet_rules > 0 {
        m.sheet_rules.to_string()
      } else {
        "—"
      },
      @UiNative.label(
        if m.sheet_rules > 0 {
          "\{sb_fixed(m.sheet_bytes.to_double() / 1024.0, 1)} KB · \{sb_fixed(m.sheet_ms, 0)} ms"
        } else {
          "compiling…"
        },
        class="text-[11px] text-muted-foreground font-mono whitespace-nowrap",
      ),
    ),
  ])
}

///|
/// Web header pill / button helper: a box with centered text.
fn shell_button(
  text : String,
  on_press : StudioMsg,
  box_class : String,
  text_class : String,
  testid? : String,
  key? : String,
) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  @UiNative.row_button(
    on_press~,
    testid?,
    key?,
    class="\{box_class} flex flex-row items-center justify-center",
    [@UiNative.label(text, class=text_class)],
  )
}

///|
fn render_workspace(m : StudioModel) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let preview_ds = m.snapshot.design
  sync_press_fx(preview_ds)
  // Web keeps all three `#view-*` regions in the DOM and toggles `hidden`.
  // Native: the inactive tab bodies are parked (`keep_alive`), so switching
  // back revives the existing widgets instead of rebuilding ~1k views.
  let body = @UiNative.with_keep_alive(
    match m.active_tab {
      Scales =>
        @UiNative.box(class="flex flex-col", key="tab-body-scales", [
          render_scales_tab(m, preview_ds),
        ])
      // Web: `#view-components` / `#view-app` are `[data-ds-preview]` regions.
      Gallery =>
        @UiNative.theme_scope(
          "preview",
          class="flex flex-col text-label",
          key="tab-body-gallery",
          [render_gallery_tab(m, preview_ds)],
        )
      Showcase =>
        @UiNative.theme_scope(
          "preview",
          class="flex flex-col text-label",
          key="tab-body-showcase",
          [render_showcase_tab(m, preview_ds)],
        )
    },
  )

  // Web #view-tabs: the sliding #view-indicator (bg-card shadow-sm) is expressed as the
  // selected tab's own background.
  let view_tabs : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = []
  for
    tab in [
      ("scales", "Color System & Scales"),
      ("gallery", "Components Gallery"),
      ("showcase", "App Showcase"),
    ] {
    let on = tab.0 == tab_id_str(m.active_tab)
    view_tabs.push(
      shell_button(
        tab.1,
        SetTab(tab_from_str(tab.0)),
        if on {
          "px-3.5 py-1.5 rounded-lg border-0 bg-card shadow-sm"
        } else {
          "px-3.5 py-1.5 rounded-lg border-0 bg-transparent"
        },
        if on {
          "text-xs font-semibold text-foreground"
        } else {
          "text-xs font-semibold text-muted-foreground"
        },
        testid="view-tab-\{tab.0}",
        key="view-tab-\{tab.0}",
      ),
    )
  }

  // Web #dirty-pill: UI.pillNeutral / UI.pillDirty / UI.pillSaved.
  let mut in_library = false
  for e in m.saved_themes {
    if e.name == m.config.name {
      in_library = true
    }
  }
  let (pill_class, pill_text_class, pill_text) = if !in_library {
    (
      "px-2 py-0.5 rounded-full bg-elevated border border-border-soft", "text-[11px] font-semibold text-muted-foreground",
      "Not saved to library",
    )
  } else if m.dirty {
    (
      "px-2 py-0.5 rounded-full bg-warning-soft border border-warning",
      "text-[11px] font-semibold text-foreground",
      "Unsaved changes · \{m.config.name}",
    )
  } else {
    (
      "px-2 py-0.5 rounded-full bg-success-soft border border-success",
      "text-[11px] font-semibold text-foreground",
      "Saved · \{m.config.name}",
    )
  }

  let children : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    @UiNative.box(
      class="flex flex-row flex-wrap items-center justify-between gap-3",
      [
        @UiNative.box(
          class="relative flex flex-row flex-wrap items-center p-1 rounded-xl bg-elevated border border-border-soft",
          view_tabs,
        ),
        @UiNative.box(class="flex flex-row flex-wrap items-center gap-2", [
          @UiNative.box(class="\{pill_class} flex flex-row items-center", [
            @UiNative.label(pill_text, class=pill_text_class),
          ]),
          shell_button(
            "HOLT export",
            CopyExport("mbt"),
            "px-3 py-1.5 rounded-lg bg-secondary border border-border hover:bg-hover active:scale-[0.97]",
            "text-xs font-semibold text-secondary-foreground",
            testid="header-export-mbt",
          ),
          shell_button(
            "Export & Share ↓",
            JumpToExport,
            "px-3 py-1.5 rounded-lg bg-primary border-0 hover:opacity-90 active:scale-[0.97]",
            "text-xs font-semibold text-primary-foreground",
            testid="header-export-btn",
          ),
        ]),
      ],
    ),
    render_kpi_strip(m, preview_ds),
    body,
  ]

  let workspace_scroll = @UiNative.scroll(
    class="flex flex-col flex-1 min-w-0 h-full p-8 gap-6 max-w-[1440px] w-full mx-auto",
    testid="workspace-scroll",
    children,
  )
  // Web: `document.getElementById("export").scrollIntoView()`. Section 7 is the
  // last block of the Scales view, so that is the end of the scroll range; the
  // host clamps the offset. The value changes per request so a repeated click
  // scrolls again after the user has scrolled away.
  let workspace_children : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    if m.export_jump > 0 {
      @UiNative.with_scroll_offset(
        workspace_scroll,
        y=1.0e6 + m.export_jump.to_double(),
      )
    } else {
      workspace_scroll
    },
  ]

  if m.gallery_dialog_open {
    workspace_children.push(
      @UiNative.with_testid(
        @UiNative.dialog(
          [
            @UiNative.paragraph(
              "This overwrites design_system() in the migration branch. You can restore the previous spec from history.",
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
    workspace_children.push(
      @UiNative.box(class="absolute bottom-5 right-5 z-40 max-w-[420px]", [
        @UiNative.with_testid(
          @UiNative.toast(
            title=m.toast_title,
            body=m.toast_text,
            design=preview_ds,
            on_dismiss=ClearToast,
          ),
          "studio-toast",
        ),
      ]),
    )
  }

  @UiNative.box(
    class="relative flex flex-col flex-1 min-w-0 h-full bg-background text-foreground",
    testid="preview-workspace",
    workspace_children,
  )
}
