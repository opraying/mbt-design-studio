# Changelog

All notable changes to this project are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

- Moved the browser color studio in from `mbt-tailwind/examples/color-system-studio` as `ColorStudio` (web markup and class-contract reference; not a CI target).

## 0.3.1

- Upgraded dependencies to Wave 1–3 stack (`opraying/taffy@0.3.11`, `opraying/tailwind@0.5.11`, `opraying/fabric@0.5.21`, `opraying/reconciler@0.1.5`, `opraying/ui-kit@0.5.10`, `opraying/ui-host@0.1.14`, `opraying/ui-native@0.12.13`, `opraying/objc2@0.9.5`).
- Replaced all `621` fake-SVG dot/rotated-bar `NSView`s across Scales ramp charts, Gallery spring & sparkline charts, and Sidebar mini spring plot with platform-neutral `UiCanvas` (`HDB1`) vector draw batches (`StudioApp/charts.mbt`, wired into `macos/main.mbt` and `web/main.mbt`).
- Added stable keys and fine-grained `UiEmitComp` subtree memoization (`StudioApp/memo.mbt`) plus parked `bind_child_opt` tab slots, eliminating the 506-node swatch-click rebuild and slashing single-toggle TEA rebuild cost.
- Fixed all 20 real `audit_layout_tree` layout overflows across Sidebar, Scales (chart x-axis labels, Section 2 width, contrast matrix `grid-cols-11`, `#css-out` scroll), Gallery (responsive sparkline), and Showcase (Agent scroll & compact header truncation).

## 0.3.0

- Version currently recorded in `moon.mod`. Earlier changes are in the git history.
