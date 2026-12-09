#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
local_moon_home="${repo_root}/../../mbt-platforms/local-registry/moon-home"
if [[ -z "${MOON_HOME:-}" && -d "${local_moon_home}" ]]; then
  export MOON_HOME="${local_moon_home}"
fi
unset MOON_REGISTRY_API MOONCAKES_REGISTRY

moon build --release --target js web
cp _build/js/release/build/web/web.js web/studio-web.js
echo "Built web/studio-web.js ($(wc -c < web/studio-web.js) bytes)"
