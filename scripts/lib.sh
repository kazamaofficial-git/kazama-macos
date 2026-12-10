# shellcheck shell=bash
# ============================================================
# Kazama macOS — shared helpers (bash 3.2 compatible: works with the bash that ships with macOS)
# Developer  : @kazamaofficial-git
# Repository : https://github.com/kazamaofficial-git/kazama-macos
# ============================================================
# Sourced by every script in this folder. Only defines functions/variables.

KZ_LANG="${KZ_LANG:-en}"
[ "$KZ_LANG" = id ] || KZ_LANG=en

# Usage: msg "english" "indonesia"
msg() { if [ "$KZ_LANG" = id ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

# Inside GitHub Actions these become annotations; on your own Mac they are plain lines.
kz_info() { printf '[kazama] %s\n' "$(msg "$1" "$2")"; }
kz_warn() {
  if [ -n "${GITHUB_ACTIONS:-}" ]; then printf '::warning::[kazama] %s\n' "$(msg "$1" "$2")"
  else printf '[kazama] ! %s\n' "$(msg "$1" "$2")"; fi
}
kz_die() {
  if [ -n "${GITHUB_ACTIONS:-}" ]; then printf '::error::[kazama] %s\n' "$(msg "$1" "$2")"
  else printf '[kazama] x %s\n' "$(msg "$1" "$2")" >&2; fi
  exit 1
}

kz_lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# Prefer the Actions SECRET (NAME); fall back to the repository VARIABLE (NAME_VAR, not masked).
kz_secret() {
  local name=$1 var="${1}_VAR"
  if [ -n "${!name:-}" ]; then
    printf '%s' "${!name}"
  elif [ -n "${!var:-}" ]; then
    kz_warn \
      "$name was read from a repository VARIABLE (not masked). Move it to Secrets." \
      "$name dibaca dari VARIABLE repository (tidak disamarkan). Pindahkan ke Secrets." >&2
    printf '::add-mask::%s\n' "${!var}" >&2
    printf '%s' "${!var}"
  fi
}

kz_summary() { if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then printf '%s\n' "$1" >>"$GITHUB_STEP_SUMMARY"; fi; return 0; }
kz_output() { if [ -n "${GITHUB_OUTPUT:-}" ]; then printf '%s=%s\n' "$1" "$2" >>"$GITHUB_OUTPUT"; fi; return 0; }
kz_mask() { if [ -n "${GITHUB_ACTIONS:-}" ]; then printf '::add-mask::%s\n' "$1"; fi; return 0; }

# TCP port open on localhost? (bash's /dev/tcp — no nc needed)
kz_port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") >/dev/null 2>&1; }

# Wait until a local TCP port is open. Usage: kz_wait_port PORT SECONDS
kz_wait_port() {
  local port=$1 secs=$2 i=0
  while [ "$i" -lt "$secs" ]; do
    kz_port_open "$port" && return 0
    sleep 1
    i=$((i + 1))
  done
  return 1
}

# Free space on / in bytes.
kz_free_bytes() { df -k / | awk 'NR == 2 { printf "%.0f", $4 * 1024 }'; }

# Bytes -> "12.3 GB" (no numfmt on macOS).
kz_human() {
  awk -v b="${1:-0}" 'BEGIN {
    split("B KB MB GB TB", u, " "); i = 1
    while (b >= 1024 && i < 5) { b /= 1024; i++ }
    if (i == 1) printf "%d %s", b, u[i]; else printf "%.1f %s", b, u[i]
  }'
}

# Run a command, but never longer than N seconds. Usage: kz_bounded SECONDS command args...
kz_bounded() {
  local secs=$1 pid killer rc
  shift
  "$@" &
  pid=$!
  ( sleep "$secs"; kill "$pid" 2>/dev/null ) &
  killer=$!
  wait "$pid" 2>/dev/null
  rc=$?
  kill "$killer" 2>/dev/null
  wait "$killer" 2>/dev/null
  return "$rc"
}

# Homebrew refuses to run as root. When a script is started with sudo (own-Mac installer), run brew as the
# user who invoked sudo; otherwise (GitHub runner) run it directly.
kz_brew() {
  if [ "$(id -u)" -eq 0 ] && [ -n "${SUDO_USER:-}" ]; then
    sudo -u "$SUDO_USER" -H env HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 NONINTERACTIVE=1 brew "$@"
  else
    HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 NONINTERACTIVE=1 brew "$@"
  fi
}
