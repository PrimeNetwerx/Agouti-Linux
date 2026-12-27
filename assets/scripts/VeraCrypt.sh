#
notify-send -e "Downloading VeraCrypt, Please Wait!"
~/.local/bin/appman -i veracrypt
cd ~/.local/share/applications
rm -f veracrypt*.desktop&& wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/veracrypt-AM.desktop
chmod +x *.desktop
gio launch ~/.local/share/applications/veracrypt-AM.desktop




#axel https://github.com/veracrypt/VeraCrypt/releases/latest/download/VeraCrypt-1.26.24-x86_64.AppImage

