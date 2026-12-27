#
notify-send -e "Downloading Chromium Browser, Please Wait!" &
~/.local/bin/appman -i ungoogled-chromium
cd ~/.local/share/applications
rm -f ungoogled-chromium*.desktop && wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/ungoogled-chromium-AM.desktop
chmod +x *.desktop
cd ~/.config || exit 1
if wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/chromium-profile.7z; then
  rm -rf chromium
  7z x -y chromium-profile.7z && rm -f chromium-profile.7z
fi
gio launch ~/.local/share/applications/ungoogled-chromium-AM.desktop

