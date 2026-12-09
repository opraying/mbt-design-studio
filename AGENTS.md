# design-studio (`mbt-design-studio`)

Cross-platform Design System Studio on `opraying/ui`, `opraying/ui-kit`, and `opraying/ui-native` (`native+js`).

## Layout

| Path | Role |
| --- | --- |
| `StudioCore/` | OKLCH / contrast solver, scales, presets, exporters (`native+js`, zero FFI) |
| `StudioApp/` | Application shell (`native+js`, zero FFI) |
| `web/` | Browser DOM runner |
| `macos/` | AppKit runner, including `--smoke` |
| `scripts/` | `ci.sh`, `check-fmt.sh`, `build-web.sh` |
| `README.md`, `moon.mod` | Introduction and module manifest |

## Invariants

- **Core stays portable**: `StudioCore` and `StudioApp` must pass `native` and `js` with no platform FFI.
- **Runners stay thin**: `web/` and `macos/` mount the same app. Do not fork studio logic into a runner.
- **Generated web bundle is not source**: `web/studio-web.js` is produced by `./scripts/build-web.sh` and is gitignored.

## Forced Recipes

| # | Situation | Command (from repo root) | Forbidden substitutes |
| --- | --- | --- | --- |
| R1 | Formatting | `./scripts/check-fmt.sh` | `moon fmt --check` on a dirty `.mooncakes` tree |
| R2 | Web bundle | `./scripts/build-web.sh` | committing `web/studio-web.js` |
| R3 | Full CI gate (**once** at end) | `./scripts/ci.sh` | skipping either target |
