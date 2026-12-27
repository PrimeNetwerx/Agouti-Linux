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
AGM_INSTALL_URL="https://raw.githubusercontent.com/PrimeNetwerx/Agouti-AppImage-Manager/main/install.sh"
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
# HELPER: run_pty_input <input_string> <command...>
# Runs an interactive CLI program inside a pseudo-terminal (PTY) using Python.
# Waits until output goes idle for ~0.6s, then automatically sends <input_string>
# (e.g., "2\n" for AM-INSTALLER local mode, or "\n" to accept appman's default
# ~/Applications directory) so the setup finishes completely and unattended.
# ------------------------------------------------------------------------------
run_pty_input() {
  local payload="$1"
  shift
  python3 - "$payload" "$@" <<'PY'
import os, pty, select, subprocess, sys, time

payload = sys.argv[1].encode()
cmd = sys.argv[2:]
master, slave = pty.openpty()
proc = subprocess.Popen(
    cmd,
    stdin=slave,
    stdout=slave,
    stderr=slave,
    start_new_session=True,
    close_fds=True,
)
os.close(slave)

sent = False
last_out = time.monotonic()
deadline = time.monotonic() + 120

try:
    while proc.poll() is None and time.monotonic() < deadline:
        r, _, _ = select.select([master], [], [], 0.25)
        now = time.monotonic()
        if r:
            try:
                data = os.read(master, 4096)
            except OSError:
                break
            if not data:
                break
            last_out = now
        elif not sent and (now - last_out) >= 0.6:
            os.write(master, payload)
            sent = True
finally:
    os.close(master)

raise SystemExit(proc.wait(timeout=15))
PY
}

# ------------------------------------------------------------------------------
# 1. DOWNLOAD AGOUTI LINUX INSTALLER SCRIPTS (BACKGROUND)
# Fetches the repository installer scripts (chmod 755), and assets
# into /opt/agouti-scripts without wiping existing unrelated files.
# Its PID is saved in $pid_scripts so section 5 can wait for it specifically.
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
# Runs from $HOME to avoid creating stray directories in unexpected working paths.
# First installs appman locally using Ivan's AM-INSTALLER with option "2".
# Then invokes appman once with Enter ("\n") if ~/Applications doesn't exist yet,
# locking in the default ~/Applications directory without user interaction.
# ------------------------------------------------------------------------------
(
  cd "$HOME" || exit 1
  if [ ! -x "$HOME/.local/bin/appman" ]; then
    wget -q -O ./AM-INSTALLER "$AM_INSTALLER_URL" &&
      chmod a+x ./AM-INSTALLER &&
      run_pty_input $'2\n' ./AM-INSTALLER
    rm -f ./AM-INSTALLER
  fi

  if [ -x "$HOME/.local/bin/appman" ] && [ ! -d "$HOME/Applications" ]; then
    run_pty_input $'\n' "$HOME/.local/bin/appman" || true
  fi
) &

# ------------------------------------------------------------------------------
# 4. INSTALL / UPDATE AGOUTI APPIMAGE MANAGER (BACKGROUND)
# Pulls and executes the one-line installer for Agouti Manager (agm) from $HOME.
# ------------------------------------------------------------------------------
(
  cd "$HOME" || exit 1
  wget -q -O- "$AGM_INSTALL_URL" | sh
) &

# ------------------------------------------------------------------------------
# 5. DOWNLOAD .DESKTOP LAUNCHERS (WAIT FOR SCRIPTS FIRST)
# Waits specifically for section 1 ($pid_scripts) to finish so every target
# install-*.sh script already exists on disk before its .desktop file is added.
# Other background jobs (sections 2, 3, 4) continue running in parallel.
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
# Waits for all remaining background jobs (Spices.py patch, appman, agm) to
# complete, updates the local desktop menu database, and shows a notification.
# ------------------------------------------------------------------------------
wait

update-desktop-database "$target_dir" 2>/dev/null || true

notify-send -e "Startup Script Completed Successfully!"
