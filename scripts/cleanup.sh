#!/usr/bin/env bash
# ============================================================
# Kazama macOS — leave the tailnet and collect optional files
# Developer  : @kazamaofficial-git
# ============================================================
# Reads: KZ_SAVE_FILES ('true' copies the user's Desktop + Documents for upload), KZ_USERNAME, RUNNER_TEMP
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$HERE/lib.sh"

if command -v tailscale >/dev/null 2>&1; then sudo tailscale logout >/dev/null 2>&1; fi
pkill -x caffeinate >/dev/null 2>&1

if [ "$(kz_lower "${KZ_SAVE_FILES:-false}")" = true ]; then
  user="${KZ_USERNAME:-runner}"
  dest="${RUNNER_TEMP:-/tmp}/kazama-files"
  mkdir -p "$dest"
  for folder in Desktop Documents; do
    src="/Users/$user/$folder"
    [ -d "$src" ] && sudo cp -R "$src" "$dest/$folder" 2>/dev/null
  done
  sudo chown -R "$(id -u):$(id -g)" "$dest" 2>/dev/null
  kz_info "Desktop and Documents collected for upload" "Desktop dan Documents dikumpulkan untuk diunggah"
fi
kz_info "Cleanup done - session ended" "Pembersihan selesai - sesi berakhir"
exit 0
