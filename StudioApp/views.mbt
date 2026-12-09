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
          if m.config.cvd_mode != "none" {
            "CVD: " + m.config.cvd_mode
          } else if m.config.is_dark {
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
fn render_workspace(m : StudioModel) -> @Ui.ViewNode[StudioMsg, @Ui.NoEnv] {
  let preview_ds = m.snapshot.design
  let body = match m.active_tab {
    Scales => render_scales_tab(m, preview_ds)
    Gallery => render_gallery_tab(m, preview_ds)
    Showcase => render_showcase_tab(m, preview_ds)
  }

  let children : Array[@Ui.ViewNode[StudioMsg, @Ui.NoEnv]] = [
    @UiNative.box(
      class="flex flex-row flex-wrap items-center justify-between gap-3",
      [
        @UiNative.tabs(
          [
            ("scales", "Color System & Scales"),
            ("gallery", "Components Gallery"),
            ("showcase", "App Showcase"),
          ],
          active=tab_id_str(m.active_tab),
          design=preview_ds,
          on_select=fn(id) { SetTab(tab_from_str(id)) },
        ),
        @UiNative.box(class="flex flex-row items-center gap-2", [
          @UiNative.badge(
            if m.dirty {
              "Unsaved changes"
            } else {
              "Not saved to library"
            },
            tone=if m.dirty { "warning-soft" } else { "neutral" },
            design=preview_ds,
          ),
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
              on_press=JumpToExport,
            ),
            "header-export-btn",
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
          title=m.toast_title,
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
