#
notify-send -e "Additional Browser Shortcuts Installed"
cd /opt/primenetwerx-scripts
rm -f install-Chrome.sh && wget https://primenetwerx.com/pub/Scripts/Installers/install-Chrome.sh
rm -f install-FireFox.sh && wget https://primenetwerx.com/pub/Scripts/Installers/install-FireFox.sh
rm -f install-MS_Edge.sh && wget https://primenetwerx.com/pub/Scripts/Installers/install-MS_Edge.sh
rm -f install-Ladybird.sh && wget https://primenetwerx.com/pub/Scripts/Installers/install-Ladybird.sh
rm -f Ladybird.png && wget https://primenetwerx.com/pub/Scripts/Installers/Ladybird.png
# rm -f install-PaleMoon.sh && wget https://primenetwerx.com/pub/Scripts/Installers/install-PaleMoon.sh
chmod 777 *
chmod +x *.sh

cd /home/guest/.local/share/applications
rm -f Chrome.desktop && wget https://primenetwerx.com/pub/Scripts/Installers/Chrome.desktop
rm -f FireFox.desktop && wget https://primenetwerx.com/pub/Scripts/Installers/FireFox.desktop
rm -f MS_Edge.desktop && wget https://primenetwerx.com/pub/Scripts/Installers/MS_Edge.desktop
rm -f Ladybird.desktop && wget https://primenetwerx.com/pub/Scripts/Installers/Ladybird.desktop
# rm -f PaleMoon.desktop && wget https://primenetwerx.com/pub/Scripts/Installers/PaleMoon.desktop
chmod 777 *
chmod +x *.desktop
