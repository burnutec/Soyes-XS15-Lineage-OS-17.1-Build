#
# Soyes XS15  (stock project: a28f2_v2_jm_s26b_xs15_zw)
# MT6580, 4x Cortex-A7, Mali-400 MP, 32-bit userspace + 32-bit binder,
# Treble (legacy FCM), A-only, non-SAR, launched on 8.1 (O11019).
#
# LineageOS 17.1, system-only build on the STOCK vendor + STOCK kernel.
# Values below come from the stock dump (scatter, boot.img header, vendor.img).
#

DEVICE_PATH := device/soyes/xs15

# ---------------------------------------------------------------- Arch
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a7

# Kernel config: CONFIG_ANDROID_BINDER_IPC_32BIT=y -> plain 32-bit binder.
# An "a64" / arm32_binder64 GSI will NOT boot on this phone; only "arm" ones.
TARGET_USES_64_BIT_BINDER := false

# ---------------------------------------------------------------- Platform
TARGET_BOARD_PLATFORM := mt6580
TARGET_BOOTLOADER_BOARD_NAME := mt6580
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true
TARGET_OTA_ASSERT_DEVICE := xs15,XS15,a28f2_v2_jm_s26b_xs15_zw

# ---------------------------------------------------------------- Kernel
# Linux 3.18.79 (built 2025-03-26), zImage + appended dtb, from stock boot.img.
# Nothing is compiled, so the build can't hang on a missing MT6580 kernel tree.
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/zImage-dtb
TARGET_KERNEL_ARCH := arm
BOARD_KERNEL_IMAGE_NAME := zImage-dtb

# Optional, headers only - point at ANY public MT6580 3.18 tree if a HAL
# complains about missing kernel headers. It is never compiled.
# TARGET_KERNEL_SOURCE := kernel/mediatek/mt6580

# Stock boot.img header: v0, page 2048, base 0x80000000
BOARD_KERNEL_CMDLINE := bootopt=64S3,32S1,32S1
# bring-up only
BOARD_KERNEL_CMDLINE += androidboot.selinux=permissive
BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x04000000
BOARD_KERNEL_TAGS_OFFSET := 0x0e000000
# Lineage already passes --ramdisk_offset itself
BOARD_MKBOOTIMG_ARGS := \
    --kernel_offset $(BOARD_KERNEL_OFFSET) \
    --tags_offset $(BOARD_KERNEL_TAGS_OFFSET) \
    --header_version 0

# ---------------------------------------------------------------- Partitions
# MT6580_Android_scatter.txt
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2147483648
BOARD_VENDORIMAGE_PARTITION_SIZE := 301989888
BOARD_USERDATAIMAGE_PARTITION_SIZE := 12857114624
BOARD_CACHEIMAGE_PARTITION_SIZE := 117440512
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

BOARD_BUILD_SYSTEM_ROOT_IMAGE := false
AB_OTA_UPDATER := false

# ---------------------------------------------------------------- Vendor (stock)
# Stock vendor.img (raw ext4, 288 MB) reused byte-for-byte.
TARGET_COPY_OUT_VENDOR := vendor
BOARD_PREBUILT_VENDORIMAGE := $(DEVICE_PATH)/prebuilt/vendor.img
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4

# ---------------------------------------------------------------- Treble / VNDK
BOARD_VNDK_VERSION := current
PRODUCT_FULL_TREBLE_OVERRIDE := true
# Stock vendor manifest has no target-level (legacy FCM) and its device matrix
# asks for sepolicy 27.0. If first boot dies on a VINTF error naming a HAL,
# list it in a framework matrix and set DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE.

# ---------------------------------------------------------------- SELinux
# bring-up only
SELINUX_IGNORE_NEVERALLOWS := true
BOARD_PLAT_PRIVATE_SEPOLICY_DIR += $(DEVICE_PATH)/sepolicy/private

# ---------------------------------------------------------------- Display
# Real panel: 480x640 (stock logo.bin frames are 480x640 BGRA).
# "480x854" only exists as a fake spec string in the stock ROM.
TARGET_SCREEN_WIDTH := 480
TARGET_SCREEN_HEIGHT := 640
TARGET_USES_HWC2 := true
NUM_FRAMEBUFFER_SURFACE_BUFFERS := 3

# ---------------------------------------------------------------- Misc
# Copy of stock /vendor/etc/fstab.mt6580
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.mt6580
BOARD_USES_MTK_HARDWARE := true
MALLOC_SVELTE := true
TARGET_EXCLUDES_AUDIOFX := true

# ---------------------------------------------------------------- Audio policy
# Android 10 needs the XML audio policy. Stock vendor ships
# /vendor/etc/audio_policy_configuration.xml (+ a2dp/usb/r_submix includes).
# (This is the audio POLICY. The audio EFFECTS config stays legacy .conf.)
USE_XML_AUDIO_POLICY_CONF := 1

# ---------------------------------------------------------------- SELinux compat
# Lineage's common policy labels fuseblk as vfat; the 8.1 MTK vendor labels it
# fuseblk -> secilc "Found conflicting genfscon rules" -> init reboots to fastboot.
BOARD_EXCLUDES_FUSEBLK_SEPOLICY := true

# ---------------------------------------------------------------- Prebuilt ELFs
# vndk-27 compat libs from stock 8.1 system are installed via PRODUCT_COPY_FILES
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
