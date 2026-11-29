LOCAL_PATH := $(call my-dir)

# Bundled open-source apps. The APKs are not in the repo: drop them in this
# folder under any name below (get-apps.sh downloads them). Missing = skipped.
#   F-Droid  : FDroid*.apk  F-Droid*.apk
#   NewPipe  : NewPipe*.apk
#   GPSTest  : GPSTest*.apk  osmdroidRelease*.apk

define xs15_app
ifneq ($(2),)
include $$(CLEAR_VARS)
LOCAL_MODULE := $(1)
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_SRC_FILES := $(2)
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_PRODUCT_MODULE := true
LOCAL_DEX_PREOPT := false
include $$(BUILD_PREBUILT)
endif
endef

xs15_pick = $(notdir $(firstword $(foreach p,$(1),$(wildcard $(LOCAL_PATH)/$(p)))))

$(eval $(call xs15_app,FDroid,$(call xs15_pick,FDroid*.apk F-Droid*.apk)))
$(eval $(call xs15_app,NewPipe,$(call xs15_pick,NewPipe*.apk)))
$(eval $(call xs15_app,GPSTest,$(call xs15_pick,GPSTest*.apk osmdroidRelease*.apk)))
