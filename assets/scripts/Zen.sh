#
notify-send -e "Downloading Zen Browser, Please Wait!" &
~/.local/bin/appman -i zen-browser
cd ~/.local/share/applications
rm -f zen-browser*.desktop && wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/zen-browser-AM.desktop
chmod +x *.desktop
cd ~/.config || exit 1
if wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/zen-profile.7z; then
  rm -rf zen
  7z x -y zen-profile.7z && rm -f zen-profile.7z
fi
gio launch ~/.local/share/applications/zen-browser-AM.desktop



#axel https://github.com/zen-browser/desktop/releases/latest/download/zen-x86_64.AppImage

