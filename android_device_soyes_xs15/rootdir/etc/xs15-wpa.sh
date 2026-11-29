#!/system/bin/sh
# Soyes XS15: MTK CONNSYS needs "1" (power on -> wlan0) and "P" (p2p mode -> p2p0)
# on /dev/wmtWifi before the 8.1 vendor wpa_supplicant starts. On 8.1 the Wi-Fi HAL
# did this; with Android 10's framework nobody does, so wlan0/p2p0 never appear.
echo 1 > /dev/wmtWifi
sleep 1
echo P > /dev/wmtWifi
for i in 1 2 3 4 5 6 7 8 9 10; do
    [ -e /sys/class/net/p2p0 ] && break
    sleep 0.2
done
exec /vendor/bin/hw/wpa_supplicant \
    -iwlan0 -Dnl80211 -c/data/misc/wifi/wpa_supplicant.conf \
    -I/vendor/etc/wifi/wpa_supplicant_overlay.conf -N \
    -ip2p0 -Dnl80211 -c/data/misc/wifi/p2p_supplicant.conf -e/data/misc/wifi/entropy.bin \
    -I/vendor/etc/wifi/p2p_supplicant_overlay.conf \
    -O/data/misc/wifi/sockets -g@android:wpa_wlan0
