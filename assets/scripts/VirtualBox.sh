#!
psu chmod 777 /dev/kvm
notify-send -e "Downloading VirtualBox, Please Wait!"
~/.local/bin/appman -i virtualbox
cd ~/.local/share/applications
rm -f virtualbox*.desktop && wget https://raw.githubusercontent.com/PrimeNetwerx/Agouti-Linux/main/assets/scripts/virtualbox-AM.desktop
chmod +x *.desktop
gio launch ~/.local/share/applications/virtualbox-AM.desktop
