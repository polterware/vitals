#!/usr/bin/env bash
# Vitals with hot reload: edit a render body and the running window draws it, with the hosts it
# is connected to kept. Patches are built by the pinned Dioxus CLI, used only as a build tool.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

DX="${DX:-$HOME/.local/share/dioxus-cli/bin/dx}"
if [[ ! -x "$DX" ]]; then
  echo "The pinned dx is not installed (another dx on PATH is a different tool). Install it with:" >&2
  echo "  cargo install dioxus-cli --version 0.7.10 --locked --root ~/.local/share/dioxus-cli" >&2
  exit 1
fi

# `dx` builds the patch from the rustc arguments it captured from the fat build, so the
# dependencies have to stay where that build left them. A shared `build.build-dir` (cargo 1.92)
# moves and prunes them, and the patch build then fails with `extern location ... does not
# exist`; keep this build in the project's own directory.
export CARGO_BUILD_BUILD_DIR="$ROOT/target"

exec "$DX" serve --hot-patch -p vitals-app --features hot-reload --platform macos "$@"
