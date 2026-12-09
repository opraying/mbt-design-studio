#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [[ -z "${MOON_HOME:-}" && -d "/Users/kee/Workspace/mbt-platforms/local-registry/moon-home" ]]; then
  export MOON_HOME="/Users/kee/Workspace/mbt-platforms/local-registry/moon-home"
fi
unset MOON_REGISTRY_API MOONCAKES_REGISTRY

echo "==> 1. Format check (scripts/check-fmt.sh)"
./scripts/check-fmt.sh

echo "==> 2. Interfaces (moon info StudioCore StudioApp)"
moon info StudioCore StudioApp

echo "==> 3. Native tests (StudioCore StudioApp)"
moon test --target native StudioCore StudioApp

echo "==> 4. JS tests (StudioCore StudioApp)"
moon test --target js StudioCore StudioApp

echo "==> 5. Web DOM bundle (scripts/build-web.sh)"
./scripts/build-web.sh

if [[ "$(uname -s)" == "Darwin" ]]; then
  echo "==> 6. macOS native binary build (moon build --target native macos)"
  moon build --target native macos
fi

echo "CI passed!"
