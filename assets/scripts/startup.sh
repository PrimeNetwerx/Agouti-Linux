#!/usr/bin/env bash

# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 Adrian Dukhie, PrimeNetwerx (PrimeNetwerx.com).
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
# https://www.gnu.org/licenses/gpl-3.0.html

export PATH="$HOME/.local/bin:$PATH"
rm -rf "$HOME/.moonchild productions"
rm -rf "$HOME/.zen"
rm -rf "$HOME/.local/share/applications/AppImagePool.desktop"
#rm -rf "$HOME/.local/share/applications/mimeinfo.cache"

REPO_BASE="https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts"
INSTALLERS_BASE="$REPO_BASE/installers"

# 1. Clean /opt/primenetwerx-scripts completely and download all scripts/assets fresh
(
  cd /opt/primenetwerx-scripts || exit 1
  find . -mindepth 1 -maxdepth 1 -exec rm -rf {} +

  # Top-level scripts / assets from assets/scripts
  for f in \
    LICENSE agm.py agm.png \
    start-pxe.sh startup-script.sh update-scripts.sh
  do
    wget -q -O "/tmp/$f.part" "$REPO_BASE/$f" && \
      [ -s "/tmp/$f.part" ] && mv -f "/tmp/$f.part" "/opt/primenetwerx-scripts/$f" || \
      rm -f "/tmp/$f.part"
  done

  # Installer scripts / assets from assets/scripts/installers
  for f in \
    install-BrowserShortcuts.sh \
    install-Chromium.sh install-ibisOffice.sh ibisOffice.png \
    install-LibreOffice.sh install-OnlyOffice.sh install-VeraCrypt.sh \
    install-VirtualBox.sh install-Zen.sh
  do
    wget -q -O "/tmp/$f.part" "$INSTALLERS_BASE/$f" && \
      [ -s "/tmp/$f.part" ] && mv -f "/tmp/$f.part" "/opt/primenetwerx-scripts/$f" || \
      rm -f "/tmp/$f.part"
  done

  chmod 755 /opt/primenetwerx-scripts/* 2>/dev/null || true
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
target_dir="/home/guest/.local/share/applications"
mkdir -p "$target_dir"
desktop_files=(
  agouti-agm.desktop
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
  tmp_file="/tmp/pw_desk_${d}.part"
  if wget -q -O "$tmp_file" "$INSTALLERS_BASE/$d" && [ -s "$tmp_file" ]; then
    rm -f "$target_dir/$d"
    mv -f "$tmp_file" "$target_dir/$d"
    chmod 644 "$target_dir/$d"
  else
    rm -f "$tmp_file"
  fi
done
update-desktop-database "$target_dir" 2>/dev/null || true

wait
notify-send -e "Startup Script Completed Successfully!"
