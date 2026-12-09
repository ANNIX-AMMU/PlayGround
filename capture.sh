#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory outside the source tree}"
case "$CAPTURE_DIR/" in
  "$PROJECT_DIR/"*) echo "CAPTURE_DIR must be outside the project source: $CAPTURE_DIR" >&2; exit 1 ;;
esac
[[ "$CAPTURE_URL" == http://* || "$CAPTURE_URL" == https://* ]] || { echo "CAPTURE_URL must be an absolute HTTP(S) URL" >&2; exit 1; }
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
# The runtime capture helper opens the exact supplied URL, waits for load/fonts,
# captures desktop and mobile PNGs, and closes its isolated Chromium browser.
export CAPTURE_STRICT=1
export CAPTURE_READY_SELECTOR="${CAPTURE_READY_SELECTOR:-#game}"
/usr/bin/time -p node "${RUNTIME_DIR:?}/scripts/default-capture.mjs"
/usr/bin/time -p test -s "$CAPTURE_DIR/final-desktop.png"
/usr/bin/time -p test -s "$CAPTURE_DIR/final-mobile.png"
