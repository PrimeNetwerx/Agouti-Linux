#
notify-send -e "Downloading ibisOffice, Please Wait!" &
~/.local/bin/appman -i ibis-office
cd ~/.local/share/applications
rm -f ibis-office*.desktop && wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/ibis-office-AM.desktop
chmod +x *.desktop
cd ~/.config || exit 1
if wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/ibisOffice-profile.7z; then
  rm -rf ibisOffice
  7z x -y ibisOffice-profile.7z && rm -f ibisOffice-profile.7z
fi
gio launch ~/.local/share/applications/ibis-office-AM.desktop

