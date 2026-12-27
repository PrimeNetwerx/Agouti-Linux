#
notify-send -e "Downloading LibreOffice, Please Wait!" &
~/.local/bin/appman -i libreoffice <<< "7"
cd ~/.local/share/applications
rm -f libreoffice*.desktop
wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/libreoffice-startcenter-AM.desktop
chmod +x *.desktop
gio launch ~/.local/share/applications/libreoffice-startcenter-AM.desktop



#sh /home/guest/.local/bin/libreoffice %U
#axel https://appimages.libreitalia.org/LibreOffice-fresh.basic-x86_64.AppImage
