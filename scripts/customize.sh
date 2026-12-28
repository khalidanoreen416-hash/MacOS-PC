#!/bin/bash
set -e

echo ">>> Configuring 2GB RAM ZRAM Boost..."
echo -e "ALGO=lz4\nPERCENT=60" > /etc/default/zramswap

echo ">>> Enabling 32-bit Architecture for Windows .exe (Wine)..."
dpkg --add-architecture i386
apt-get update
apt-get install -y wine32:i386 || true

echo ">>> Installing WhiteSur macOS GTK Theme..."
git clone --depth=1 https://github.com /tmp/whitesur
/tmp/whitesur/install.sh -c Dark -c Light
rm -rf /tmp/whitesur

echo ">>> Creating Custom Apple + MacOS PC Boot Splash (Plymouth)..."
mkdir -p /usr/share/plymouth/themes/macos-pc

# Generate Apple-style Logo + "MacOS PC" Text Image via Python
python3 - << 'EOF'
from PIL import Image, ImageDraw, ImageFont

W, H = 800, 600
img = Image.new("RGBA", (W, H), (0, 0, 0, 255))
draw = ImageDraw.Draw(img)

# Draw minimalist apple silhouette
draw.ellipse((355, 190, 405, 255), fill=(255, 255, 255, 255))
draw.ellipse((395, 190, 445, 255), fill=(255, 255, 255, 255))
# Bite mark
draw.ellipse((432, 205, 462, 240), fill=(0, 0, 0, 255))
# Leaf
draw.pieslice((395, 165, 420, 190), 270, 90, fill=(255, 255, 255, 255))

# Draw "MacOS PC" text below logo
try:
    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 36)
except:
    font = ImageFont.load_default()

text = "MacOS PC"
bbox = draw.textbbox((0, 0), text, font=font)
tw = bbox[2] - bbox[0]
draw.text(((W - tw) / 2, 285), text, fill=(255, 255, 255, 255), font=font)

img.save("/usr/share/plymouth/themes/macos-pc/splash.png")
EOF

# Plymouth Theme Config
cat <<EOF > /usr/share/plymouth/themes/macos-pc/macos-pc.plymouth
[Plymouth Theme]
Name=MacOS PC
Description=Custom MacOS PC Boot Splash
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/macos-pc
ScriptFile=/usr/share/plymouth/themes/macos-pc/macos-pc.script
EOF

# Plymouth Animation Script
cat <<EOF > /usr/share/plymouth/themes/macos-pc/macos-pc.script
Window.SetBackgroundTopColor(0.0, 0.0, 0.0);
Window.SetBackgroundBottomColor(0.0, 0.0, 0.0);

logo_image = Image("splash.png");
logo_sprite = Sprite(logo_image);
logo_sprite.SetX(Window.GetWidth() / 2 - logo_image.GetWidth() / 2);
logo_sprite.SetY(Window.GetHeight() / 2 - logo_image.GetHeight() / 2);
EOF

plymouth-set-default-theme -R macos-pc

echo ">>> Setting Plank Dock & macOS Look by Default..."
mkdir -p /etc/skel/.config/autostart
cat <<EOF > /etc/skel/.config/autostart/plank.desktop
[Desktop Entry]
Type=Application
Exec=plank
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
Name=Plank Dock
EOF

# Set WhiteSur Theme as Default in XFCE
mkdir -p /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
cat <<EOF > /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="WhiteSur-Light"/>
    <property name="IconThemeName" type="string" value="Papirus"/>
  </property>
</channel>
EOF
