#
notify-send -e "Downloading OnlyOffice, Please Wait!" &
~/.local/bin/appman -i onlyoffice
cd ~/.local/share/applications
rm -f onlyoffice*.desktop && wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/onlyoffice-AM.desktop
chmod +x *.desktop
cd ~/.config || exit 1
if wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/onlyoffice-profile.7z; then
  rm -rf onlyoffice
  7z x -y onlyoffice-profile.7z && rm -f onlyoffice-profile.7z
fi
gio launch ~/.local/share/applications/onlyoffice-AM.desktop



#axel https://github.com/ONLYOFFICE/appimage-desktopeditors/releases/latest/download/DesktopEditors-x86_64.AppImage
