#!/usr/bin/env bash
# ============================================================
# Kazama macOS — user, SSH (Remote Login) and Screen Sharing (VNC)
# Developer  : @kazamaofficial-git
# ============================================================
# Reads: MAC_PASSWORD (secret) / MAC_PASSWORD_VAR (variable), KZ_USERNAME (default "runner"),
#        KZ_DESKTOP (true|false: Screen Sharing), KZ_VNC_LEGACY (true|false: 8-char VNC password for third-party viewers),
#        AUTHORIZED_KEYS (optional), KZ_LANG
#
# SSH is the reliable path. Screen Sharing from the command line is best effort: macOS may require approval in
# System Settings (privacy / TCC), so a failure there is a yellow warning, never a stopped job.
#
# FIX (password): on current runner images root can no longer reset the password of the built-in 'runner'
# account with a plain `dscl -passwd` (DS Error -14090 eDSAuthFailed). We now try several methods, verify the
# result with `dscl -authonly`, and if the account still refuses we create a fresh admin user ("kazama") and
# tell the later steps (via GITHUB_ENV) to use that username.
set -Eeuo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$HERE/lib.sh"

KICKSTART="${KZ_KICKSTART:-/System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart}"
user="${KZ_USERNAME:-runner}"
desktop="$(kz_lower "${KZ_DESKTOP:-true}")"
vnc_legacy="$(kz_lower "${KZ_VNC_LEGACY:-false}")"
password="$(kz_secret MAC_PASSWORD)"
mkdir -p /tmp/kazama

# ---- validation -------------------------------------------------------------
[ -n "$password" ] || kz_die \
  "MAC_PASSWORD is missing. Add it in Settings > Secrets and variables > Actions." \
  "MAC_PASSWORD belum diisi. Tambahkan di Settings > Secrets and variables > Actions."
[ "${#password}" -ge 8 ] || kz_die "MAC_PASSWORD must be at least 8 characters." "MAC_PASSWORD minimal 8 karakter."
if ! printf '%s' "$user" | grep -Eq '^[a-z_][a-z0-9_-]{0,30}$'; then
  kz_die \
    "Invalid username '$user' (lowercase letters, digits, _ or -, must start with a letter)." \
    "Username '$user' tidak valid (huruf kecil, angka, _ atau -, harus diawali huruf)."
fi
kz_mask "$password"

# ---- 1) user ----------------------------------------------------------------
# does the account really accept this password?
pw_ok() { dscl . -authonly "$1" "$2" >/dev/null 2>&1; }

# Give an EXISTING account a known password. Tries every method that is known to work on some macOS version
# and only reports success when the password is verified. Details go to /tmp/kazama/passwd.log (no secrets).
set_password() {
  local u=$1 pw=$2 log=/tmp/kazama/passwd.log
  : >"$log"
  # 1) root reset (works on older images)
  echo "--- dscl -passwd (root)" >>"$log"
  ( sudo dscl . -passwd "/Users/$u" "$pw" ) </dev/null >>"$log" 2>&1 || true
  pw_ok "$u" "$pw" && return 0
  # 2) same, but supply an EMPTY old password (the runner account has none) - avoids the interactive prompt
  echo "--- dscl -passwd (empty old password)" >>"$log"
  ( sudo dscl . -passwd "/Users/$u" "" "$pw" ) </dev/null >>"$log" 2>&1 || true
  pw_ok "$u" "$pw" && return 0
  # 3) sysadminctl as root
  echo "--- sysadminctl -resetPasswordFor (root)" >>"$log"
  ( sudo sysadminctl -resetPasswordFor "$u" -newPassword "$pw" ) </dev/null >>"$log" 2>&1 || true
  pw_ok "$u" "$pw" && return 0
  # 4) sysadminctl authenticating as the account itself with its empty password
  echo "--- sysadminctl -resetPasswordFor (admin = account, empty password)" >>"$log"
  ( sudo sysadminctl -resetPasswordFor "$u" -newPassword "$pw" -adminUser "$u" -adminPassword "" ) </dev/null >>"$log" 2>&1 || true
  pw_ok "$u" "$pw" && return 0
  return 1
}

create_user_dscl() {
  local uid last
  last="$(dscl . -list /Users UniqueID | awk '{ print $2 }' | sort -n | tail -n 1)"
  uid=$((last + 1))
  [ "$uid" -ge 501 ] || uid=501
  sudo dscl . -create "/Users/$user"
  sudo dscl . -create "/Users/$user" UserShell /bin/zsh
  sudo dscl . -create "/Users/$user" RealName "Kazama"
  sudo dscl . -create "/Users/$user" UniqueID "$uid"
  sudo dscl . -create "/Users/$user" PrimaryGroupID 20
  sudo dscl . -create "/Users/$user" NFSHomeDirectory "/Users/$user"
  sudo dscl . -passwd "/Users/$user" "$password" </dev/null
  sudo createhomedir -c -u "$user" >/dev/null 2>&1 || { sudo mkdir -p "/Users/$user" && sudo chown "$user:staff" "/Users/$user"; }
}

# Create a brand-new admin account called $user (global) with $password.
create_new_user() {
  if sudo sysadminctl -addUser "$user" -fullName "Kazama" -password "$password" -admin </dev/null 2>&1 | sudo tee /tmp/kazama/sysadminctl.log >/dev/null && id -u "$user" >/dev/null 2>&1; then
    kz_info "User '$user' created" "User '$user' berhasil dibuat"
  else
    kz_warn "sysadminctl could not create '$user' (see /tmp/kazama/sysadminctl.log) - trying dscl" "sysadminctl gagal membuat '$user' (lihat /tmp/kazama/sysadminctl.log) - mencoba dscl"
    create_user_dscl || kz_die "Could not create the user '$user'." "Gagal membuat user '$user'."
    kz_info "User '$user' created (dscl)" "User '$user' dibuat (dscl)"
  fi
}

if id -u "$user" >/dev/null 2>&1; then
  if set_password "$user" "$password"; then
    kz_info "User '$user' already exists - password updated" "User '$user' sudah ada - password diperbarui"
  else
    # The built-in account refuses the new password. Do NOT stop the job: use a fresh account instead.
    fallback="kazama"
    [ "$user" != "$fallback" ] || fallback="kazama-vnc"
    kz_warn \
      "macOS refused to set the password of '$user' (see /tmp/kazama/passwd.log). Using a NEW user '$fallback' instead - log in as '$fallback' with MAC_PASSWORD." \
      "macOS menolak mengatur password '$user' (lihat /tmp/kazama/passwd.log). Memakai user BARU '$fallback' - login sebagai '$fallback' dengan MAC_PASSWORD."
    user="$fallback"
    if id -u "$user" >/dev/null 2>&1; then
      set_password "$user" "$password" || kz_die "Could not set the password of '$user'." "Gagal mengatur password '$user'."
      kz_info "User '$user' already exists - password updated" "User '$user' sudah ada - password diperbarui"
    else
      create_new_user
    fi
    # every later step (show-connection, diagnose, cleanup...) reads KZ_USERNAME
    if [ -n "${GITHUB_ENV:-}" ]; then printf 'KZ_USERNAME=%s\n' "$user" >>"$GITHUB_ENV"; fi
    export KZ_USERNAME="$user"
    kz_output username "$user"
    kz_summary "> ⚠️ **Login user changed to \`${user}\`** (the built-in account would not accept a password on this macOS image). Password = your \`MAC_PASSWORD\`."
  fi
else
  create_new_user
fi
sudo dseditgroup -o edit -a "$user" -t user admin >/dev/null 2>&1 || kz_warn "Could not add '$user' to the admin group" "Gagal menambahkan '$user' ke grup admin"
if dscl . -read /Groups/com.apple.access_ssh >/dev/null 2>&1; then
  sudo dseditgroup -o edit -a "$user" -t user com.apple.access_ssh >/dev/null 2>&1 || true
fi

# prove the password really works - a wrong/unsettable password is the classic "login failed"
if pw_ok "$user" "$password"; then
  kz_info "Password check for '$user': OK" "Pemeriksaan password '$user': OK"
else
  kz_warn "Password check for '$user' FAILED - the account may reject logins" "Pemeriksaan password '$user' GAGAL - akun mungkin menolak login"
fi

# ---- 2) SSH (Remote Login) --------------------------------------------------
sudo systemsetup -setremotelogin on 2>&1 | sudo tee /tmp/kazama/systemsetup.log >/dev/null || true
if ! kz_port_open 22; then
  sudo launchctl enable system/com.openssh.sshd >/dev/null 2>&1 || true
  sudo launchctl bootstrap system /System/Library/LaunchDaemons/ssh.plist >/dev/null 2>&1 \
    || sudo launchctl load -w /System/Library/LaunchDaemons/ssh.plist >/dev/null 2>&1 || true
fi
if kz_wait_port 22 20; then
  kz_info "SSH (Remote Login) is listening on port 22" "SSH (Remote Login) mendengarkan di port 22"
else
  kz_die \
    "SSH is not listening on port 22 (see /tmp/kazama/systemsetup.log). On your own Mac enable System Settings > General > Sharing > Remote Login." \
    "SSH tidak mendengarkan di port 22 (lihat /tmp/kazama/systemsetup.log). Di Mac Anda sendiri aktifkan System Settings > General > Sharing > Remote Login."
fi

if [ -n "${AUTHORIZED_KEYS:-}" ]; then
  home="$(dscl . -read "/Users/$user" NFSHomeDirectory 2>/dev/null | awk '{ print $2 }')"
  home="${home:-/Users/$user}"
  sudo mkdir -p "$home/.ssh"
  printf '%s\n' "$AUTHORIZED_KEYS" | sudo tee "$home/.ssh/authorized_keys" >/dev/null
  sudo chmod 700 "$home/.ssh"
  sudo chmod 600 "$home/.ssh/authorized_keys"
  sudo chown -R "$user" "$home/.ssh" 2>/dev/null || true
  kz_info "Authorized keys set for '$user'" "Authorized keys untuk '$user' diatur"
fi

# ---- 3) Screen Sharing / VNC (best effort) ------------------------------------
if [ "$desktop" = true ]; then
  if [ -x "$KICKSTART" ]; then
    sudo "$KICKSTART" -activate -configure -access -on -privs -all -restart -agent 2>&1 | sudo tee /tmp/kazama/kickstart.log >/dev/null || true
    sudo "$KICKSTART" -configure -allowAccessFor -allUsers 2>&1 | sudo tee -a /tmp/kazama/kickstart.log >/dev/null || true
    sudo "$KICKSTART" -configure -clientopts -setmenuextra -menuextra yes 2>&1 | sudo tee -a /tmp/kazama/kickstart.log >/dev/null || true
    if [ "$vnc_legacy" = true ]; then
      # Third-party VNC viewers (phone apps, RealVNC, bVNC...) can NOT log in with a macOS username/password.
      # They need the legacy VNC password, which macOS truncates to 8 characters.
      sudo "$KICKSTART" -configure -clientopts -setvnclegacy -vnclegacy yes -clientopts -setvncpw -vncpw "${password:0:8}" 2>&1 | sudo tee -a /tmp/kazama/kickstart.log >/dev/null || true
      sudo "$KICKSTART" -restart -agent 2>&1 | sudo tee -a /tmp/kazama/kickstart.log >/dev/null || true
      kz_info "Legacy VNC password enabled (first 8 characters of MAC_PASSWORD)" "Password VNC legacy aktif (8 karakter pertama MAC_PASSWORD)"
    fi
  fi
  if ! kz_port_open 5900; then
    sudo launchctl enable system/com.apple.screensharing >/dev/null 2>&1 || true
    sudo launchctl load -w /System/Library/LaunchDaemons/com.apple.screensharing.plist >/dev/null 2>&1 || true
  fi
  if kz_wait_port 5900 20; then
    kz_info "Screen Sharing (VNC) is listening on port 5900" "Screen Sharing (VNC) mendengarkan di port 5900"
  else
    kz_warn \
      "Screen Sharing did not start (see /tmp/kazama/kickstart.log). macOS may need approval in System Settings; SSH still works." \
      "Screen Sharing tidak berjalan (lihat /tmp/kazama/kickstart.log). macOS mungkin butuh persetujuan di System Settings; SSH tetap berfungsi."
  fi
fi

# ---- 4) keep the machine reachable --------------------------------------------
sudo pmset -a sleep 0 displaysleep 0 disksleep 0 >/dev/null 2>&1 || true
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate off >/dev/null 2>&1 || true

kz_info "Access is ready for '$user'" "Akses siap untuk '$user'"
