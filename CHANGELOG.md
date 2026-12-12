# Changelog

## [0.3.6] - 2026-12-12

_Milestone m1: pin-update._

## [0.3.5] - 2026-12-12

_Milestone m0: pin-update._

## [0.3.4] - 2026-12-12

_Milestone m0: pin-update, unpublished._

All notable changes to this project are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

- Component Authoring batch migration: pins `opraying/ui@0.5.8`, `opraying/ui-kit@0.7.13`, `opraying/ui-host@0.1.22`, `opraying/ui-native@0.13.7` (local registry). `UiKitRecipes.with_kit_parts` → `UiKitSkinCore.with_base_parts`; the removed `@UiNative.kit_button`/`kit_slider` and the Msg-style `@UiNative.dialog`/`toast`/`badge`/`kbd` (now the `UiKitComponents` facade, which needs a `ViewCtx`) are called as `@UiKit.*` from the pure `StudioMsg` views; `PropValue::Bytes` handled in the gallery prop copy.
- Moved the browser color studio in from `mbt-tailwind/examples/color-system-studio` as `ColorStudio` (web markup and class-contract reference; not a CI target).

## 0.3.2

- Upgraded native AppKit host dependencies to Wave 4.2 (`opraying/ui-host@0.1.17`, `opraying/objc2@0.9.6`) for stacking-context z-index propagation + O(1) overflow hit-testing, drag-out hover suppression, explicit `Tab`/`Shift+Tab` key-view loops + `NSAccessibility`, live-scroll hover/shadow optimizations, and same-breakpoint resize fast paths.
- Gated `macos/main.mbt` `SheetProbe` polling on a flush-driven `sheet_dirty` flag so idle and scrolling frames skip full-tree `class_lists()` scans.
- Added descriptive `aria-label` accessibility metadata on Gallery Form Controls text fields and expanded `macos/main.mbt --smoke` to verify all 5 Wave 4.2 fixes live on `@StudioApp`.

## 0.3.1

- Upgraded dependencies to Wave 1–3 stack (`opraying/taffy@0.3.11`, `opraying/tailwind@0.5.11`, `opraying/fabric@0.5.21`, `opraying/reconciler@0.1.5`, `opraying/ui-kit@0.5.10`, `opraying/ui-host@0.1.15`, `opraying/ui-native@0.12.13`, `opraying/objc2@0.9.5`).
- Replaced all `621` fake-SVG dot/rotated-bar `NSView`s across Scales ramp charts, Gallery spring & sparkline charts, and Sidebar mini spring plot with platform-neutral `UiCanvas` (`HDB1`) vector draw batches (`StudioApp/charts.mbt`, wired into `macos/main.mbt` and `web/main.mbt`).
- Added stable keys and fine-grained `UiEmitComp` subtree memoization (`StudioApp/memo.mbt`) plus parked `bind_child_opt` tab slots, eliminating the 506-node swatch-click rebuild and slashing single-toggle TEA rebuild cost.
- Fixed all 20 real `audit_layout_tree` layout overflows across Sidebar, Scales (chart x-axis labels, Section 2 width, contrast matrix `grid-cols-11`, `#css-out` scroll), Gallery (responsive sparkline), and Showcase (Agent scroll & compact header truncation).

## 0.3.0

- Version currently recorded in `moon.mod`. Earlier changes are in the git history.


