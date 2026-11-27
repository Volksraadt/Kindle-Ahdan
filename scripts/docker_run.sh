#!/bin/bash
# Jalankan semua di Docker: ./scripts/docker_run.sh [all|sync|rom|kernel|shell]
#   WORK=/path/disk/besar ./scripts/docker_run.sh all
set -euo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd)
WORK=${WORK:-$HERE/work}
MODE=${1:-all}
mkdir -p "$WORK"

docker build -t smt285-builder -f "$HERE/docker/Dockerfile" "$HERE"

case "$MODE" in
  sync)   CMD="sync.sh" ;;
  rom)    CMD="build_rom.sh" ;;
  kernel) CMD="build_kernel.sh" ;;
  all)    CMD="sync.sh && build_rom.sh" ;;
  shell)  CMD="bash" ;;
  *) echo "mode tidak dikenal: $MODE"; exit 1 ;;
esac

docker run --rm -it -v "$WORK":/src -e JOBS="${JOBS:-$(nproc)}" -e INSECURE_ADB="${INSECURE_ADB:-0}" \
  smt285-builder bash -lc "$CMD"
