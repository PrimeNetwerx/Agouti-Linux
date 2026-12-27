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
# Defines remote URLs, local target paths, and shell environment variables.
# ------------------------------------------------------------------------------
LINUX_REPO_RAW="https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main"
INSTALLERS_BASE="$LINUX_REPO_RAW/assets/installers"
AM_INSTALLER_URL="https://raw.githubusercontent.com/ivan-hc/AM/main/AM-INSTALLER"
AGOUTI_DIR="/opt/agouti-scripts"
target_dir="$HOME/.local/share/applications"

export PATH="$HOME/.local/bin:$HOME/.local/share/appman/bin:$PATH"

# ------------------------------------------------------------------------------
# HELPER: fetch_file <url> <destination_path> <chmod_mode>
# Downloads a file atomically to a temporary file in /tmp using normal wget.
# Only replaces the destination file if the download succeeds and is non-empty,
# preventing broken or partial files if the network drops mid-fetch.
# ------------------------------------------------------------------------------
fetch_file() {
  local url="$1"
  local dest="$2"
  local mode="$3"
  local tmp_file
  tmp_file="$(mktemp /tmp/agouti_dl.XXXXXX)"

  if wget -q -O "$tmp_file" "$url" && [ -s "$tmp_file" ]; then
    mkdir -p "$(dirname "$dest")"
    rm -f "$dest"
    mv -f "$tmp_file" "$dest"
    chmod "$mode" "$dest"
  else
    rm -f "$tmp_file"
  fi
}

# ------------------------------------------------------------------------------
# 1. DOWNLOAD AGOUTI LINUX INSTALLER SCRIPTS (BACKGROUND)
# Fetches the repository installer scripts (chmod 755) and assets into
# /opt/agouti-scripts without wiping existing unrelated files.
# Its PID is saved in $pid_scripts so section 4 can wait for it specifically.
# ------------------------------------------------------------------------------
(
  mkdir -p "$AGOUTI_DIR"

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
# Prevents a crash in Cinnamon Settings when downloading themes/applets if the
# remote server omits the Content-Length HTTP header (treats missing as 0).
# Only runs sudo/sed if the unpatched line is still present.
# ------------------------------------------------------------------------------
(
  spices_file="/usr/share/cinnamon/cinnamon-settings/bin/Spices.py"
  if [ -f "$spices_file" ] && grep -q "totalSize = int(response.headers.get('content-length'))" "$spices_file" 2>/dev/null; then
    echo "toor" | sudo -S sed -i \
      "s/totalSize = int(response.headers.get('content-length'))/totalSize = int(response.headers.get('content-length') or 0)/g" \
      "$spices_file"
  fi
) &

# ------------------------------------------------------------------------------
# 3. INSTALL & INITIALIZE APPMAN (BACKGROUND)
# Downloads and runs AM-INSTALLER non-interactively using --install appman,
# then writes ~/.config/appman/appman-config so appman skips its path prompt.
# ------------------------------------------------------------------------------
(
  cd "$HOME" || exit 1
  if [ ! -x "$HOME/.local/bin/appman" ]; then
    wget -q -O ./AM-INSTALLER "$AM_INSTALLER_URL" &&
      chmod a+x ./AM-INSTALLER &&
      ./AM-INSTALLER --install appman
    rm -f ./AM-INSTALLER
  fi

  mkdir -p "$HOME/.config/appman" "$HOME/Applications"
  if [ ! -s "$HOME/.config/appman/appman-config" ]; then
    printf '%s\n' "$HOME/Applications" > "$HOME/.config/appman/appman-config"
  fi
) &

# ------------------------------------------------------------------------------
# 4. DOWNLOAD .DESKTOP LAUNCHERS (WAIT FOR SCRIPTS FIRST)
# Waits specifically for section 1 ($pid_scripts) to finish so every target
# install-*.sh script already exists on disk before its .desktop file is added.
# Other background jobs (sections 2 and 3) continue running in parallel.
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
# 5. FINALIZE & NOTIFY
# Waits for all remaining background jobs (Spices.py patch, appman) to complete,
# updates the local desktop menu database, and shows a completion notification.
# ------------------------------------------------------------------------------
wait

update-desktop-database "$target_dir" 2>/dev/null || true

notify-send -e "Startup Script Completed Successfully!"
