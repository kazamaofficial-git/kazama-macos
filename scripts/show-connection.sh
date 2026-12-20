#!/usr/bin/env bash
# ============================================================
# Kazama macOS — print connection details (log + job summary)
# Developer  : @kazamaofficial-git
# ============================================================
# Reads: KZ_HOST, KZ_NAME, KZ_MACOS, KZ_USERNAME, KZ_DESKTOP, KZ_VNC_LEGACY, KZ_DURATION, KZ_LANG
set -Eeuo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$HERE/lib.sh"

host="${KZ_HOST:?KZ_HOST is required}"
name="${KZ_NAME:-}"
user="${KZ_USERNAME:-runner}"
desktop="$(kz_lower "${KZ_DESKTOP:-true}")"
vnc_legacy="$(kz_lower "${KZ_VNC_LEGACY:-false}")"
duration="${KZ_DURATION:-330}"
title="$(msg 'Kazama macOS is ready' 'Kazama macOS siap')"

gui=''
if [ "$desktop" = true ]; then
  if [ "$vnc_legacy" = true ]; then
    gui="$(msg \
      "**Screen (VNC viewer app on phone/PC):**
- Host / Address: \`${host}\`
- Port: \`5900\` (if the app asks for \`host:port\`, type \`${host}:5900\`)
- Password: the **first 8 characters** of your \`MAC_PASSWORD\` (macOS cuts VNC passwords to 8). If the app asks for a username, leave it empty or type \`${user}\`.

On a Mac: in Finder press Cmd+K and open \`vnc://${host}\` (login: \`${user}\` + full \`MAC_PASSWORD\`). If the screen stays black, macOS needs the *Screen Recording* permission for Screen Sharing - SSH always works." \
      "**Layar (aplikasi VNC viewer di HP/PC):**
- Host / Alamat: \`${host}\`
- Port: \`5900\` (kalau aplikasi minta format \`host:port\`, ketik \`${host}:5900\`)
- Password: **8 karakter pertama** \`MAC_PASSWORD\` Anda (macOS memotong password VNC jadi 8). Kalau aplikasi minta username, kosongkan atau isi \`${user}\`.

Di Mac: di Finder tekan Cmd+K lalu buka \`vnc://${host}\` (login: \`${user}\` + \`MAC_PASSWORD\` lengkap). Jika layar tetap hitam, macOS butuh izin *Screen Recording* untuk Screen Sharing - SSH selalu berfungsi.")"
  else
    gui="$(msg \
      "**Screen (experimental):** in Finder press Cmd+K and open \`vnc://${host}\` (port 5900). **Phone/PC VNC apps usually cannot log in this way** - re-run the workflow with *vnc_legacy* ON, then use port \`5900\` and the first 8 characters of \`MAC_PASSWORD\`. If the screen stays black, macOS needs the *Screen Recording* permission for Screen Sharing - SSH always works." \
      "**Layar (eksperimental):** di Finder tekan Cmd+K lalu buka \`vnc://${host}\` (port 5900). **Aplikasi VNC di HP/PC biasanya tidak bisa login dengan cara ini** - jalankan ulang workflow dengan *vnc_legacy* AKTIF, lalu pakai port \`5900\` dan 8 karakter pertama \`MAC_PASSWORD\`. Jika layar tetap hitam, macOS butuh izin *Screen Recording* untuk Screen Sharing - SSH selalu berfungsi.")"
  fi
fi
how="$(msg \
  "1. Make sure **Tailscale** is running on your device and signed in to the same tailnet.
2. Connect with SSH:" \
  "1. Pastikan **Tailscale** aktif di perangkat Anda dan masuk ke tailnet yang sama.
2. Hubungkan dengan SSH:")"
pw="$(msg 'password = your `MAC_PASSWORD` secret' 'password = secret `MAC_PASSWORD` Anda')"
ending="$(msg \
  "This session lasts at most **${duration} minutes**. Cancel the workflow run to stop it earlier. Everything on this machine is erased when it ends." \
  "Sesi ini berlangsung maksimal **${duration} menit**. Batalkan workflow run untuk menghentikan lebih awal. Semua data di mesin ini terhapus saat sesi berakhir.")"

kz_summary "## 🖥️ ${title}

| | |
|---|---|
| **Runner** | \`${KZ_MACOS:-macos}\` |
| **Address (Tailscale)** | \`${host}\`${name:+ (\`${name}\`)} |
| **Username** | \`${user}\` |
| **SSH port** | \`22\` |
| **VNC port** | \`5900\` |

${how}

\`\`\`bash
ssh ${user}@${host}
\`\`\`

${pw}

${gui}

${ending}

— *Kazama · @kazamaofficial-git*"

echo
echo "=============================================="
echo " ${title}"
echo "   $(msg 'Username' 'Username'): ${user}"
echo "   ssh ${user}@${host}"
if [ "$desktop" = true ]; then
  echo "   VNC: ${host}:5900   ($(msg 'experimental' 'eksperimental'))"
  if [ "$vnc_legacy" = true ]; then
    echo "   $(msg 'VNC password: first 8 characters of MAC_PASSWORD' 'Password VNC: 8 karakter pertama MAC_PASSWORD')"
  else
    echo "   $(msg 'Phone VNC apps need vnc_legacy = ON' 'Aplikasi VNC di HP butuh vnc_legacy = ON')"
  fi
fi
echo "   $(msg 'SSH password: MAC_PASSWORD' 'Password SSH: MAC_PASSWORD')"
echo "=============================================="
