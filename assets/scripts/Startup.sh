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
AGM_INSTALL_URL="https://raw.githubusercontent.com/PrimeNetwerx/Agouti-AppImage-Manager/main/install.sh"
AM_INSTALLER_URL="https://raw.githubusercontent.com/ivan-hc/AM/main/AM-INSTALLER"
AGOUTI_DIR="/opt/agouti-scripts"
target_dir="/home/guest/.local/share/applications"

export AGOUTI_NO_AXEL=1
export PATH="$HOME/.local/bin:$HOME/.local/share/appman/bin:$PATH"

fetch_file() {
  local url="$1"
  local dest="$2"
  local mode="$3"
  local tmp_file
  tmp_file="$(mktemp /tmp/agouti_dl.XXXXXX)"

  if [ -x /usr/bin/wget ] && /usr/bin/wget -q -O "$tmp_file" "$url" && [ -s "$tmp_file" ]; then
    mkdir -p "$(dirname "$dest")"
    rm -f "$dest"
    mv -f "$tmp_file" "$dest"
    chmod "$mode" "$dest"
  else
    rm -f "$tmp_file"
  fi
}

# 1. Refresh /opt/agouti-scripts in place (no destructive wipe)
(
  mkdir -p "$AGOUTI_DIR"

  # Repository root LICENSE
  fetch_file "$LINUX_REPO_RAW/LICENSE" "$AGOUTI_DIR/LICENSE" 644

  # Installer scripts and assets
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

# 3. Install appman via AM-INSTALLER + PTY auto-choice (option 2 = local)
(
  if ! command -v appman >/dev/null 2>&1; then
    {
      curl -fsSL "$AM_INSTALLER_URL" -o /tmp/AM-INSTALLER &&
      chmod +x /tmp/AM-INSTALLER &&
      python3 -c 'import os,pty,select,subprocess,time; m,s=pty.openpty(); p=subprocess.Popen(["/tmp/AM-INSTALLER"],stdin=s,stdout=s,stderr=s,start_new_session=True,close_fds=True); os.close(s); b=b""; sent=False; end=time.monotonic()+120
while p.poll() is None and time.monotonic()<end:
 r,_,_=select.select([m],[],[],0.25)
 if r:
  d=os.read(m,4096)
  if not d: break
  b=(b+d)[-4096:].lower()
  if not sent and (b"local installation" in b or b"system installation" in b): os.write(m,b"2\n"); sent=True
os.close(m); raise SystemExit(p.wait(timeout=10))'
      rm -f /tmp/AM-INSTALLER
    } || rm -f /tmp/AM-INSTALLER
  fi
) &

# 4. Install/update Agouti AppImage Manager via its one-line installer
(
  curl -fsSL "$AGM_INSTALL_URL" | sh
) &

# 5. Safely refresh only the selected .desktop files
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

# Rebuild desktop & icon caches after all background jobs settle (no shell restart)
update-desktop-database "$target_dir" 2>/dev/null || true

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  for icon_dir in "$HOME/.local/share/icons"/*; do
    [ -f "$icon_dir/index.theme" ] && gtk-update-icon-cache -q -t -f "$icon_dir" 2>/dev/null || true
  done
  for icon_dir in /usr/share/icons/*; do
    [ -f "$icon_dir/index.theme" ] && echo "toor" | sudo -S gtk-update-icon-cache -q -t -f "$icon_dir" 2>/dev/null || true
  done
fi

rm -rf "$HOME/.cache/thumbnails/fail" "$HOME/.cache/thumbnails/normal" "$HOME/.cache/thumbnails/large" 2>/dev/null || true

if command -v gsettings >/dev/null 2>&1; then
  cur_theme="$(gsettings get org.cinnamon.desktop.interface icon-theme 2>/dev/null | tr -d "'")"
  if [ -n "$cur_theme" ] && [ "$cur_theme" != "hicolor" ]; then
    gsettings set org.cinnamon.desktop.interface icon-theme "hicolor" 2>/dev/null || true
    sleep 0.4
    gsettings set org.cinnamon.desktop.interface icon-theme "$cur_theme" 2>/dev/null || true
  fi
fi

if [ -n "${DISPLAY:-}" ] && [ "${XDG_SESSION_TYPE:-}" != "wayland" ] && pgrep -x cinnamon >/dev/null 2>&1; then
  gdbus call --session --dest org.Cinnamon --object-path /org/Cinnamon \
    --method org.Cinnamon.Eval "Main.themeManager._loadTheme(); imports.gi.Gtk.IconTheme.get_default().rescan_if_needed();" \
    >/dev/null 2>&1 || true
fi

notify-send -e "Startup Script Completed Successfully!"
