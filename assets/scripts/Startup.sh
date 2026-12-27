#!/usr/bin/env bash

# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 Adrian Dukhie, PrimeNetwerx (PrimeNetwerx.com).
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
# https://www.gnu.org/licenses/gpl-3.0.html

# ------------------------------------------------------------------------------
# CONFIGURATION & ENVIRONMENT
# Defines remote URLs, local target paths, log file, and shell PATH.
# ------------------------------------------------------------------------------
LINUX_REPO_RAW="https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main"
INSTALLERS_BASE="$LINUX_REPO_RAW/assets/installers"
AGM_INSTALL_URL="https://raw.githubusercontent.com/PrimeNetwerx/Agouti-AppImage-Manager/main/install.sh"
AM_INSTALLER_URL="https://raw.githubusercontent.com/ivan-hc/AM/main/AM-INSTALLER"
AGOUTI_DIR="/opt/agouti-scripts"
target_dir="$HOME/.local/share/applications"
LOG_FILE="/tmp/agouti-startup.log"
ERR_DIR="/tmp/agouti-startup-errs"

export PATH="$HOME/.local/bin:$HOME/.local/share/appman/bin:$PATH"

rm -rf "$ERR_DIR"
mkdir -p "$ERR_DIR"
{
  echo "=== AgoutiStartup started: $(date -Is) ==="
  echo "wget=$(command -v wget 2>&1 || echo missing)"
  wget --version 2>&1 | head -n 1 || true
} > "$LOG_FILE"

record_err() {
  local tag="$1"
  local msg="$2"
  printf '%s [%s] %s\n' "$(date -Is)" "$tag" "$msg" >> "$LOG_FILE"
  : > "$ERR_DIR/${tag}_$$"
}

# ------------------------------------------------------------------------------
# HELPER: fetch_file <url> <destination_path> <chmod_mode>
# Downloads a file atomically to a temporary file in /tmp using normal wget.
# Only replaces the destination file if the download succeeds and is non-empty.
# ------------------------------------------------------------------------------
fetch_file() {
  local url="$1"
  local dest="$2"
  local mode="$3"
  local tmp_file rc
  tmp_file="$(mktemp /tmp/agouti_dl.XXXXXX)"

  wget -q --tries=2 --timeout=15 -O "$tmp_file" "$url"
  rc=$?
  if [ "$rc" -eq 0 ] && [ -s "$tmp_file" ]; then
    mkdir -p "$(dirname "$dest")" &&
      rm -f "$dest" &&
      mv -f "$tmp_file" "$dest" &&
      chmod "$mode" "$dest"
    rc=$?
    if [ "$rc" -ne 0 ]; then
      record_err "install" "failed placing $dest (rc=$rc)"
    fi
  else
    record_err "fetch" "$url -> $dest (rc=$rc)"
    rm -f "$tmp_file"
  fi
}

# ------------------------------------------------------------------------------
# 1. DOWNLOAD AGOUTI LINUX INSTALLER SCRIPTS (BACKGROUND)
# Fetches repository installer scripts and assets into /opt/agouti-scripts.
# ------------------------------------------------------------------------------
(
  mkdir -p "$AGOUTI_DIR" || {
    record_err "mkdir" "$AGOUTI_DIR"
    exit 1
  }

  for f in \
    install-BrowserShortcuts.sh \
    install-Chromium.sh install-ibisOffice.sh ibisOffice.png \
    install-LibreOffice.sh install-OnlyOffice.sh install-VeraCrypt.sh \
    install-VirtualBox.sh install-Zen.sh
  do
    mode="644"
    case "$f" in
      *.sh) mode="755" ;;
    esac
    fetch_file "$INSTALLERS_BASE/$f" "$AGOUTI_DIR/$f" "$mode"
  done
) &
pid_scripts=$!

# ------------------------------------------------------------------------------
# 2. PATCH CINNAMON SPICES.PY (BACKGROUND)
# Guards against missing Content-Length headers in Cinnamon Settings.
# ------------------------------------------------------------------------------
(
  spices_file="/usr/share/cinnamon/cinnamon-settings/bin/Spices.py"
  if [ -f "$spices_file" ] && grep -q "totalSize = int(response.headers.get('content-length'))" "$spices_file" 2>/dev/null; then
    echo "toor" | sudo -S sed -i \
      "s/totalSize = int(response.headers.get('content-length'))/totalSize = int(response.headers.get('content-length') or 0)/g" \
      "$spices_file" || record_err "spices" "sed patch failed"
  fi
) &

# ------------------------------------------------------------------------------
# 3. INSTALL & INITIALIZE APPMAN (BACKGROUND)
# Uses AM-INSTALLER --install appman and pre-seeds appman-config only after
# appman is present.
# ------------------------------------------------------------------------------
(
  cd "$HOME" || {
    record_err "appman" "cd HOME failed"
    exit 1
  }

  if [ ! -x "$HOME/.local/bin/appman" ]; then
    if wget -q --tries=2 --timeout=15 -O ./AM-INSTALLER "$AM_INSTALLER_URL" && [ -s ./AM-INSTALLER ]; then
      chmod a+x ./AM-INSTALLER
      ./AM-INSTALLER --install appman || record_err "appman" "AM-INSTALLER --install appman failed"
    else
      record_err "appman" "failed to download AM-INSTALLER"
    fi
    rm -f ./AM-INSTALLER
  fi

  if [ -x "$HOME/.local/bin/appman" ] || command -v appman >/dev/null 2>&1; then
    mkdir -p "$HOME/.config/appman" "$HOME/Applications"
    if [ ! -s "$HOME/.config/appman/appman-config" ]; then
      printf '%s\n' "$HOME/Applications" > "$HOME/.config/appman/appman-config"
    fi
  else
    record_err "appman" "appman binary not found after install"
  fi
) &
pid_appman=$!

# ------------------------------------------------------------------------------
# 4. INSTALL AGOUTI MANAGER (WAITS FOR APPMAN)
# Fetches and runs Agouti-AppImage-Manager's install.sh after appman finishes.
# ------------------------------------------------------------------------------
(
  wait "$pid_appman" 2>/dev/null || true

  if [ -x "$HOME/.local/bin/appman" ] || command -v appman >/dev/null 2>&1; then
    tmp_agm="$(mktemp /tmp/agouti_agm.XXXXXX)"
    if wget -q --tries=2 --timeout=15 -O "$tmp_agm" "$AGM_INSTALL_URL" && [ -s "$tmp_agm" ]; then
      chmod +x "$tmp_agm"
      sh "$tmp_agm" || record_err "agm" "install.sh exited non-zero"
    else
      record_err "agm" "failed to download install.sh"
    fi
    rm -f "$tmp_agm"
  else
    record_err "agm" "skipped because appman is missing"
  fi
) &
pid_agm=$!

# ------------------------------------------------------------------------------
# 5. DOWNLOAD .DESKTOP LAUNCHERS (WAITS FOR SCRIPTS)
# ------------------------------------------------------------------------------
wait "$pid_scripts"

mkdir -p "$target_dir"
desktop_files=(
  zen-browser.desktop
  ungoogled-chromium.desktop
  libreoffice-startcenter.desktop
  onlyoffice.desktop
  ibis-office.desktop
  veracrypt.desktop
  virtualbox.desktop
  BrowserShortcuts.desktop
)
for d in "${desktop_files[@]}"; do
  fetch_file "$INSTALLERS_BASE/$d" "$target_dir/$d" 644
done

# ------------------------------------------------------------------------------
# 6. FINALIZE & NOTIFY
# ------------------------------------------------------------------------------
wait

err_count="$(find "$ERR_DIR" -maxdepth 1 -type f 2>/dev/null | wc -l)"
echo "=== AgoutiStartup finished (errors=$err_count): $(date -Is) ===" >> "$LOG_FILE"

if [ "$err_count" -eq 0 ]; then
  notify-send -e "Startup Script Completed Successfully!"
else
  notify-send -e "Agouti Startup Finished with $err_count error(s)" "See $LOG_FILE"
fi
