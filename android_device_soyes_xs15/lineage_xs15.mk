#
# LineageOS 17.1 product for Soyes XS15
#

# 32-bit only device
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_minimal.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Lineage common (phone)
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Device
$(call inherit-product, device/soyes/xs15/device.mk)

PRODUCT_NAME := lineage_xs15
PRODUCT_DEVICE := xs15
PRODUCT_BRAND := Soyes
PRODUCT_MODEL := XS15
PRODUCT_MANUFACTURER := Soyes

PRODUCT_GMS_CLIENTID_BASE := android-soyes

# Stock: full_a28f2_v2_jm_s26b_xs15_zw-user 8.1.0 O11019 (test-keys!)
# Stock fingerprint is a generic "Ruby/Ruby/Ruby" one - not worth spoofing.
PRODUCT_BUILD_PROP_OVERRIDES += \
    TARGET_DEVICE=xs15 \
    PRODUCT_NAME=xs15
