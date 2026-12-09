#!/usr/bin/env bash
# Rebuild the MoonBit → JS ESM bridge (studio.mjs) for the web color studio.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

repo_root="$(pwd)"
local_moon_home="${repo_root}/../../mbt-platforms/local-registry/moon-home"
if [[ -z "${MOON_HOME:-}" && -d "${local_moon_home}" ]]; then
  export MOON_HOME="${local_moon_home}"
fi
unset MOON_REGISTRY_API MOONCAKES_REGISTRY

moon build --release --target js ColorStudio
cp _build/js/release/build/ColorStudio/ColorStudio.js \
   ColorStudio/studio.mjs
echo "Built ColorStudio/studio.mjs ($(wc -c < ColorStudio/studio.mjs) bytes)"
