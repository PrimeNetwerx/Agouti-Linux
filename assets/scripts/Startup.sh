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
SCRIPTS_BASE="$LINUX_REPO_RAW/assets/scripts"
INSTALLERS_BASE="$LINUX_REPO_RAW/assets/installers"
AGM_RAW="https://raw.githubusercontent.com/PrimeNetwerx/Agouti-AppImage-Manager/main"
AGOUTI_DIR="/opt/agouti-scripts"
target_dir="/home/guest/.local/share/applications"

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

# 1. Clean /opt/agouti-scripts completely and download fresh files
(
  mkdir -p "$AGOUTI_DIR"
  cd "$AGOUTI_DIR" || exit 1
  find . -mindepth 1 -maxdepth 1 -exec rm -rf {} +

  # Repository root LICENSE
  fetch_file "$LINUX_REPO_RAW/LICENSE" "$AGOUTI_DIR/LICENSE" 644

  # Agouti AppImage Manager script and icon
  fetch_file "$AGM_RAW/agm.py" "$AGOUTI_DIR/agm.py" 755
  fetch_file "$AGM_RAW/assets/agm.png" "$AGOUTI_DIR/agm.png" 644

  # Installer scripts and assets from assets/scripts/installers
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

# 2. Patch Cinnamon Spices.py only if unpatched
(
  spices_file="/usr/share/cinnamon/cinnamon-settings/bin/Spices.py"
  if grep -q "totalSize = int(response.headers.get('content-length'))" "$spices_file" 2>/dev/null; then
    echo "toor" | sudo -S sed -i \
      "s/totalSize = int(response.headers.get('content-length'))/totalSize = int(response.headers.get('content-length') or 0)/g" \
      "$spices_file"
  fi
) &

# 3. Self-update AppMan before refreshing .desktop files
appman -s || true

# 4. Safely refresh only the selected .desktop files
mkdir -p "$target_dir"

# agouti-agm.desktop comes from Agouti-AppImage-Manager
fetch_file "$AGM_RAW/assets/agouti-agm.desktop" "$target_dir/agouti-agm.desktop" 644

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
update-desktop-database "$target_dir" 2>/dev/null || true

wait
notify-send -e "Startup Script Completed Successfully!"
