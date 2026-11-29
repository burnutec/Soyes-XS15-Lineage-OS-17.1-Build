#
# Soyes XS15 device configuration
#

DEVICE_PATH := device/soyes/xs15

# Launched on 8.1 (API 27)
PRODUCT_SHIPPING_API_LEVEL := 27
# Ship the VNDK 27 snapshot so the Oreo vendor libs still link
PRODUCT_EXTRA_VNDK_VERSIONS := 27

PRODUCT_CHARACTERISTICS := default
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := hdpi

# ------------------------------------------------------------ Overlays
DEVICE_PACKAGE_OVERLAYS += $(DEVICE_PATH)/overlay

# ------------------------------------------------------------ Low-end tuning
# Stock runs MTK "GMO" (ro.mtk_gmo_ram_optimize=1 = MediaTek's Go-lite).
# low_ram stays false by default; flip to true if /proc/meminfo shows ~1 GB.
# Stock uses heapsize 256m / growthlimit 128m = the 1 GB profile.
$(call inherit-product, frameworks/native/build/phone-xhdpi-1024-dalvik-heap.mk)

PRODUCT_PROPERTY_OVERRIDES += \
    ro.config.low_ram=false \
    ro.lmk.use_minfree_levels=true \
    ro.lmk.kill_heaviest_task=true \
    dalvik.vm.dex2oat-threads=2 \
    dalvik.vm.image-dex2oat-threads=2 \
    dalvik.vm.dex2oat-filter=speed-profile \
    pm.dexopt.boot=verify \
    pm.dexopt.first-boot=quicken \
    debug.hwui.renderer=opengl

# ------------------------------------------------------------ Audio
# Trimmed effects config (no MediaTek BesLoudness/etc). See README section "Audio".
# Stock vendor has no effects config, so its 8.1 effects HAL reads /system/etc.
# LEGACY .conf ONLY. Your GSI logs show the vendor libeffects.so crashing inside
# EffectLoadXmlEffectConfig (je_free SIGSEGV) whenever an audio_effects.xml
# exists in /odm, /vendor or /system etc - the O-MR1 XML loader can't handle it.
# There must be NO /system/etc/audio_effects.xml in the build (README: check).
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/audio/audio_effects.conf:$(TARGET_COPY_OUT_SYSTEM)/etc/audio_effects.conf

# ------------------------------------------------------------ Init
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/rootdir/etc/init.xs15.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/init.xs15.rc \
    $(DEVICE_PATH)/rootdir/etc/fstab.xs15:$(TARGET_COPY_OUT_SYSTEM)/etc/fstab.xs15 \
    $(DEVICE_PATH)/rootdir/etc/xs15-zram.sh:$(TARGET_COPY_OUT_SYSTEM)/bin/xs15-zram.sh \
    $(DEVICE_PATH)/rootdir/etc/xs15-wpa.sh:$(TARGET_COPY_OUT_SYSTEM)/bin/xs15-wpa.sh

# ------------------------------------------------------------ Boot animation
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/prebuilt/bootanimation.zip:$(TARGET_COPY_OUT_PRODUCT)/media/bootanimation.zip

# ------------------------------------------------------------ Bundled apps
# F-Droid + NewPipe + GPSTest (browser YouTube can't work on this GPU, see README).
# Run ./get-apps.sh first; without the APKs the build just leaves them out.
XS15_APPS := $(DEVICE_PATH)/prebuilt/apps
ifneq ($(wildcard $(XS15_APPS)/FDroid*.apk $(XS15_APPS)/F-Droid*.apk),)
PRODUCT_PACKAGES += FDroid
endif
ifneq ($(wildcard $(XS15_APPS)/NewPipe*.apk),)
PRODUCT_PACKAGES += NewPipe
endif
ifneq ($(wildcard $(XS15_APPS)/GPSTest*.apk $(XS15_APPS)/osmdroidRelease*.apk),)
PRODUCT_PACKAGES += GPSTest
endif

# Telephony - 2G/3G auto (Hungary: 3G is switched off, phone runs on 2G/EDGE)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.telephony.default_network=0,0 \
    persist.radio.multisim.config=dsds

# ------------------------------------------------------------ Bring-up debugging
# adb from the first second of boot, no authorisation prompt (needed while the
# display may still be dark). userdebug/eng only - never in a user build.
ifneq ($(TARGET_BUILD_VARIANT),user)
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    ro.adb.secure=0 \
    persist.sys.usb.config=mtp,adb \
    persist.sys.root_access=3
endif

# ------------------------------------------------------------ Display
# Real panel JD9161Z 360x640 shown as columns 60-419 of a 480x640 framebuffer.
# init.xs15.rc runs "wm size 360x640" -> Android centres a 360px logical display.
# 360px @180dpi = 320dp (minimum allowed width). Must be in prop.default, see system.prop.
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    ro.sf.lcd_density=180

# ------------------------------------------------------------ Oreo vendor compat
# 8.1 MTK blobs need libs Android 10 no longer ships to vendors. Taken from the
# stock 8.1 system.img, installed into vndk-27, and allowed in ld.config.27
# (bind-mounted over the generated one in init.xs15.rc, before any HAL starts).
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/prebuilt/vndk-27/libeffectsconfig.so:$(TARGET_COPY_OUT_SYSTEM)/lib/vndk-27/libeffectsconfig.so \
    $(DEVICE_PATH)/prebuilt/vndk-27/liblogwrap.so:$(TARGET_COPY_OUT_SYSTEM)/lib/vndk-27/liblogwrap.so \
    $(DEVICE_PATH)/prebuilt/vndk-27/libstdc++.so:$(TARGET_COPY_OUT_SYSTEM)/lib/vndk-27/libstdc++.so \
    $(DEVICE_PATH)/configs/linker/ld.config.27.xs15.txt:$(TARGET_COPY_OUT_SYSTEM)/etc/ld.config.27.xs15.txt \
    $(DEVICE_PATH)/configs/seccomp/mediacodec.policy.xs15:$(TARGET_COPY_OUT_SYSTEM)/etc/seccomp_policy/mediacodec.policy.xs15
