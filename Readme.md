Thips project brings up the Soyes XS15 from AOSP 8.1 with spoofed values,

to Lineage OS 17.1.



What it is: LineageOS 17.1 (Android 10) for the Soyes XS15 (MT6580), 

with the stock 3.18 kernel and the stock Oreo 8.1 vendor as prebuilts.



What works:

Wi-Fi, Bluetooth

Audio

Camera

2G calls/SMS

USB MTP + adb

TWRP

Known limits:

YouTube in the browser doesn't work, so use NewPipe

no GPS fix

SELinux permissive

3G only works where 3G networks still exist

Blobs: not included. Take them from your own stock dump.

Needs: the SurfaceFlinger patch from patches/, applied to frameworks/native.

Fresh install: flash vendor.img from TWRP before the ROM zip.

