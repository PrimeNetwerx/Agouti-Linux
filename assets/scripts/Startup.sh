#!/usr/bin/env bash

# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 Adrian Dukhie, PrimeNetwerx (PrimeNetwerx.com).
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
# https://www.gnu.org/licenses/gpl-3.0.html

LINUX_REPO_RAW="https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main"
INSTALLERS_BASE="$LINUX_REPO_RAW/assets/installers"
AGM_INSTALL_URL="https://raw.githubusercontent.com/PrimeNetwerx/Agouti-AppImage-Manager/main/install.sh"
AM_INSTALLER_URL="https://raw.githubusercontent.com/ivan-hc/AM/main/AM-INSTALLER"
AGOUTI_DIR="/opt/agouti-scripts"
target_dir="$HOME/.local/share/applications"

export PATH="$HOME/.local/bin:$HOME/.local/share/appman/bin:$PATH"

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

# 1. Download installer scripts & assets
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

# 2. Patch Cinnamon Spices.py
(
  spices_file="/usr/share/cinnamon/cinnamon-settings/bin/Spices.py"
  if [ -f "$spices_file" ] && grep -q "totalSize = int(response.headers.get('content-length'))" "$spices_file" 2>/dev/null; then
    echo "toor" | sudo -S sed -i \
      "s/totalSize = int(response.headers.get('content-length'))/totalSize = int(response.headers.get('content-length') or 0)/g" \
      "$spices_file"
  fi
) &

# 3. Install & initialize appman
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

# 4. Install Agouti Manager
(
  tmp_agm="$(mktemp /tmp/agouti_agm.XXXXXX)"
  if wget -q -O "$tmp_agm" "$AGM_INSTALL_URL" && [ -s "$tmp_agm" ]; then
    chmod +x "$tmp_agm"
    sh "$tmp_agm"
  fi
  rm -f "$tmp_agm"
) &

# 5. Download .desktop launchers after installer scripts finish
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

wait

notify-send -e "Startup Script Completed Successfully!"
