#
# TWRP for Soyes XS15 (MT6580, arm32, 32-bit binder, A-only, non-SAR)
# omni twrp-7.1 minimal manifest (Android 7.1 base). Values from the stock dump.
#

# The build looks for device/<vendor>/<PRODUCT_DEVICE>, so in the TWRP source
# this folder must be copied to device/soyes/xs15 (not twrp*_xs15).
DEVICE_PATH := device/soyes/xs15

# Arch
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a7

TARGET_BOARD_PLATFORM := mt6580
TARGET_BOOTLOADER_BOARD_NAME := mt6580
TARGET_NO_BOOTLOADER := true

# Kernel: same 3.18.79 zImage-dtb as stock recovery.img (identical to boot's)
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/zImage-dtb
BOARD_KERNEL_CMDLINE := bootopt=64S3,32S1,32S1 androidboot.selinux=permissive
# 7.1 base: 32-bit binder is the default here, nothing to set
BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x04000000
BOARD_KERNEL_TAGS_OFFSET := 0x0e000000
BOARD_MKBOOTIMG_ARGS := \
    --kernel_offset $(BOARD_KERNEL_OFFSET) \
    --ramdisk_offset $(BOARD_RAMDISK_OFFSET) \
    --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)

# Partitions (scatter file)
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_COPY_OUT_VENDOR := vendor

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/etc/recovery.fstab
# Ruler test: framebuffer takes RGBA byte order
TARGET_RECOVERY_PIXEL_FORMAT := RGBA_8888
BOARD_HAS_NO_SELECT_BUTTON := true
BOARD_SUPPRESS_SECURE_ERASE := true

# ---------------------------------------------------------------- TWRP
# Real panel JD9161Z 360x640 (9:16) = same shape as the hdpi theme
TW_THEME := portrait_hdpi
TARGET_SCREEN_WIDTH := 360
TARGET_SCREEN_HEIGHT := 640
TW_DEVICE_VERSION := xs15
TW_EXTRA_LANGUAGES := false
TW_SCREEN_BLANK_ON_BOOT := true
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 160
TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_USE_TOOLBOX := true
TW_INCLUDE_NTFS_3G := false
TW_INCLUDE_FB2PNG := true
RECOVERY_SDCARD_ON_DATA := true
TW_INTERNAL_STORAGE_PATH := "/data/media/0"
TW_INTERNAL_STORAGE_MOUNT_POINT := "data"
TW_EXTERNAL_STORAGE_PATH := "/external_sd"
TW_EXTERNAL_STORAGE_MOUNT_POINT := "external_sd"
TW_HAS_MTP := true
TW_MTP_DEVICE := /dev/mtp_usb

# Stock fstab marks /data encryptable (footer in the metadata partition).
# If TWRP can't mount /data, the phone is encrypted: uncomment and rebuild.
# TW_INCLUDE_CRYPTO := true


# Real panel: JD9161Z 360x640, visible as columns 60-419 of the 480px framebuffer.
# TWRP ADDS TW_W_OFFSET to the width (gui/pages.cpp), so shrinking needs a negative value.
TW_X_OFFSET := 60
TW_W_OFFSET := -120
