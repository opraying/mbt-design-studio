#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [[ -z "${MOON_HOME:-}" && -d "/Users/kee/Workspace/mbt-platforms/local-registry/moon-home" ]]; then
  export MOON_HOME="/Users/kee/Workspace/mbt-platforms/local-registry/moon-home"
fi
unset MOON_REGISTRY_API MOONCAKES_REGISTRY

moon build --release --target js web
cp _build/js/release/build/web/web.js web/studio-web.js
echo "Built web/studio-web.js ($(wc -c < web/studio-web.js) bytes)"
