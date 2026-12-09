///|
/// Pure `@Ui` + `@UiNative` + `@UiKit` model, state transitions, and scoped
/// `DesignSystemSpec` synchronization for Design System Studio.

///|
#derive(Eq, Debug)
pub(all) enum StudioTab {
  Scales
  Gallery
  Export
}

///|
pub(all) struct StudioModel {
  config : @StudioCore.StudioConfig
  snapshot : @StudioCore.StudioSnapshot
  active_preset_id : String
  active_tab : StudioTab
  open_sections : Map[String, Bool]
  gallery_checked : Bool
  gallery_switch : Bool
  gallery_slider : Double
  gallery_input : String
  gallery_radio : String
  gallery_toggle : String
  gallery_accordion_open : String
  toast_text : String
  studio_dark : Bool
}

///|
pub(all) enum StudioMsg {
  SelectPreset(String)
  SetPreviewDark(Bool)
  ToggleStudioDark
  ToggleWcagSolver
  SetContrastTarget(String)
  SetSurfaceContrast(Double)
  SetThemeName(String)
  SetSeedHex(String, String)
  SetSurfaceStyle(String)
  SetRadiusScale(Double)
  SetTab(StudioTab)
  ToggleSection(String)
  CopyText(String, String)
  ClipboardDone(String, String)
  ClearToast
  GalleryToggleCheck
  GalleryToggleSwitch
  GallerySetSlider(Double)
  GallerySetInput(String)
  GallerySetRadio(String)
  GallerySetToggle(String)
  GalleryToggleAccordion(String)
}

///|
fn StudioModel::with_config(
  self : StudioModel,
  cfg : @StudioCore.StudioConfig,
  hub : @UiNative.DeviceHub,
  preset_id~ : String = self.active_preset_id,
) -> StudioModel {
  let snapshot = @StudioCore.compute_snapshot(cfg)
  hub.set_scoped_design("preview", snapshot.design, dark=cfg.is_dark)
  { ..self, config: cfg, snapshot, active_preset_id: preset_id, }
}

///|
fn parse_target_name(raw : String) -> @TailwindTokens.ContrastTarget {
  match raw {
    "soft" => @TailwindTokens.ContrastTarget::Soft
    "aaa" => @TailwindTokens.ContrastTarget::High
    _ => @TailwindTokens.ContrastTarget::Standard
  }
}

///|
pub fn studio_app(
  hub : @UiNative.DeviceHub,
) -> @Ui.UiComp[Unit, StudioModel, StudioMsg, @Ui.NoEnv] {
  @Ui.UiComp::make(
    "DesignSystemStudio",
    init=fn(ctx) {
      let cfg = @StudioCore.default_config()
      let snapshot = @StudioCore.compute_snapshot(cfg)
      hub.set_design_system(snapshot.chrome_design)
      hub.set_scoped_design("preview", snapshot.design, dark=cfg.is_dark)
      let open_sections : Map[String, Bool] = Map([
        ("theme", true),
        ("appearance", true),
        ("presets", true),
        ("seeds", false),
        ("shape", false),
      ])
      ctx.set({
        config: cfg,
        snapshot,
        active_preset_id: cfg.preset_id,
        active_tab: Scales,
        open_sections,
        gallery_checked: true,
        gallery_switch: true,
        gallery_slider: 64.0,
        gallery_input: "opraying/ui-kit",
        gallery_radio: "oklch",
        gallery_toggle: "aa",
        gallery_accordion_open: "tokens",
        toast_text: "",
        studio_dark: false,
      })
    },
    update=fn(ctx, msg) {
      let m = ctx.model()
      match msg {
        SelectPreset(id) =>
          match @StudioCore.find_preset_config(id) {
            Some(cfg) => ctx.set(m.with_config(cfg, hub, preset_id=id))
            None => ctx.set(m)
          }
        SetPreviewDark(is_dark) =>
          ctx.set(m.with_config({ ..m.config, is_dark, }, hub))
        ToggleStudioDark => {
          let next_dark = !m.studio_dark
          hub.set_color_scheme(if next_dark { Dark } else { Light })
          ctx.set({ ..m, studio_dark: next_dark, })
        }
        ToggleWcagSolver =>
          ctx.set(
            m.with_config(
              { ..m.config, enforce_wcag: !m.config.enforce_wcag, },
              hub,
            ),
          )
        SetContrastTarget(raw) =>
          ctx.set(
            m.with_config({ ..m.config, target: parse_target_name(raw), }, hub),
          )
        SetSurfaceContrast(c) => {
          let clamped = c.max(0.0).min(100.0)
          ctx.set(m.with_config({ ..m.config, contrast: clamped, }, hub))
        }
        SetThemeName(name) => ctx.set(m.with_config({ ..m.config, name, }, hub))
        SetSeedHex(role, raw) => {
          let cfg = m.config
          let next_cfg = match role {
            "accent" =>
              { ..cfg, accent: @StudioCore.parse_hex_or(raw, cfg.accent), }
            "success" =>
              { ..cfg, success: @StudioCore.parse_hex_or(raw, cfg.success), }
            "warning" =>
              { ..cfg, warning: @StudioCore.parse_hex_or(raw, cfg.warning), }
            "danger" =>
              { ..cfg, danger: @StudioCore.parse_hex_or(raw, cfg.danger), }
            "info" => { ..cfg, info: @StudioCore.parse_hex_or(raw, cfg.info), }
            _ => cfg
          }
          ctx.set(m.with_config(next_cfg, hub))
        }
        SetSurfaceStyle(raw) => {
          let next_shape : @TailwindTokens.ThemeShape = {
            ..m.config.shape,
            surface: @TailwindTokens.SurfaceStyle::parse(raw),
          }
          ctx.set(m.with_config({ ..m.config, shape: next_shape, }, hub))
        }
        SetRadiusScale(scale) => {
          let clamped = scale.max(0.0).min(2.5)
          let next_shape : @TailwindTokens.ThemeShape = {
            ..m.config.shape,
            radius_scale: clamped,
          }
          ctx.set(m.with_config({ ..m.config, shape: next_shape, }, hub))
        }
        SetTab(tab) => ctx.set({ ..m, active_tab: tab, })
        ToggleSection(sec) => {
          let next = m.open_sections.copy()
          let cur = next.get(sec).unwrap_or(false)
          next[sec] = !cur
          ctx.set({ ..m, open_sections: next, })
        }
        CopyText(label, content) =>
          ctx.run_one(
            @UiNative.copy_clipboard(content, on_done=fn(_res) {
              ClipboardDone(label, "Copied \{label} to clipboard")
            }),
          )
        ClipboardDone(_label, note) => ctx.set({ ..m, toast_text: note, })
        ClearToast => ctx.set({ ..m, toast_text: "", })
        GalleryToggleCheck =>
          ctx.set({ ..m, gallery_checked: !m.gallery_checked, })
        GalleryToggleSwitch =>
          ctx.set({ ..m, gallery_switch: !m.gallery_switch, })
        GallerySetSlider(v) => ctx.set({ ..m, gallery_slider: v, })
        GallerySetInput(s) => ctx.set({ ..m, gallery_input: s, })
        GallerySetRadio(v) => ctx.set({ ..m, gallery_radio: v, })
        GallerySetToggle(v) => ctx.set({ ..m, gallery_toggle: v, })
        GalleryToggleAccordion(id) =>
          ctx.set({
            ..m,
            gallery_accordion_open: if m.gallery_accordion_open == id {
              ""
            } else {
              id
            },
          })
      }
    },
    view=fn(_ctx, m) {
      @UiNative.box(
        class="flex flex-row w-full h-full bg-background text-foreground",
        testid="studio-shell",
        [render_sidebar(m), render_workspace(m)],
      )
    },
  )
}
