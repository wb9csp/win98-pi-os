#!/bin/bash
set -e
TARGET_DIR=$1

mkdir -p "${TARGET_DIR}/etc/network"
cat << 'EOF' > "${TARGET_DIR}/etc/network/interfaces"
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet dhcp

auto wlan0
iface wlan0 inet dhcp
    wpa-conf /etc/wpa_supplicant/wpa_supplicant-wlan0.conf
EOF

mkdir -p "${TARGET_DIR}/etc/wpa_supplicant"
cat << 'EOF' > "${TARGET_DIR}/etc/wpa_supplicant/wpa_supplicant-wlan0.conf"
ctrl_interface=/var/run/wpa_supplicant
ap_scan=1
update_config=1

network={
    ssid="YOUR_WIFI_NAME"
    psk="YOUR_WIFI_PASSWORD"
}
EOF

mkdir -p "${TARGET_DIR}/root/.icewm"
cat << 'EOF' > "${TARGET_DIR}/root/.icewm/preferences"
Theme="win95/default.theme"
TaskBarAtTop=0
TaskBarShowClock=1
TaskBarShowStartMenu=1
TaskBarShowWindowList=1
DesktopBackgroundColor="#008080"
EOF

cat << 'EOF' > "${TARGET_DIR}/root/.icewm/menu"
menu "Programs" folder {
    prog "Internet Explorer (NetSurf)" - netsurf-gtk
    prog "Windows Explorer" - pcmanfm
    prog "Notepad" - leafpad
    prog "Calculator" - galculator
    prog "MS-DOS Prompt" - lxterminal
}
menu "Settings" folder {
    prog "Control Panel" - pcmanfm /usr/share/applications
}
prog "Run..." - icewm-run
separator
menu "Shut Down" folder {
    prog "Restart" - reboot
    prog "Shut Down" - poweroff
}
EOF

cat << 'EOF' > "${TARGET_DIR}/root/.xinitrc"
#!/bin/sh
xsetroot -solid "#008080"
pcmanfm --desktop &
exec icewm-session
EOF
chmod +x "${TARGET_DIR}/root/.xinitrc"

cat << 'EOF' > "${TARGET_DIR}/root/.profile"
export HOME=/root
export HOSTNAME=win98pi
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec startx
fi
EOF

grep -v "^tty1::" "${TARGET_DIR}/etc/inittab" > "${TARGET_DIR}/etc/inittab.tmp"
echo "tty1::respawn:/bin/sh -l" >> "${TARGET_DIR}/etc/inittab.tmp"
mv "${TARGET_DIR}/etc/inittab.tmp" "${TARGET_DIR}/etc/inittab"
