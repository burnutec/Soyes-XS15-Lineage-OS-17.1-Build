# Source patches needed outside the device tree

## frameworks/native - never skip validate (REQUIRED, or the screen stays on the lk logo)

MTK's 8.1 hwcomposer is HWC 1.x behind hwc2on1adapter. It builds its per-frame
"job" in prepare() (= validateDisplay). Android 10 SurfaceFlinger skips validate
and calls presentOrValidate() when no client composition is needed -> MTK HWC gets
set() without prepare() -> "[HWC] job is null" -> nothing ever reaches the panel,
and because MTK sets the backlight through the display engine, brightness never
changes either.

Apply (from the Lineage source root):

    F=frameworks/native/services/surfaceflinger/DisplayHardware/HWComposer.cpp
    grep -n "if (!displayData.hasClientComposition) {" $F      # expect one hit (line ~427)
    sed -i 's/if (!displayData.hasClientComposition) {/if (!displayData.hasClientComposition \&\& property_get_bool("debug.sf.skip_validate", false)) {/' $F
    grep -q '#include <cutils/properties.h>' $F || sed -i '0,/^#include </s//#include <cutils\/properties.h>\n#include </' $F

Keep it as a file afterwards:

    cd frameworks/native && git diff > ../../device/soyes/xs15/patches/frameworks_native-0001-no-skip-validate.patch

`setprop debug.sf.skip_validate 1` restores AOSP behaviour (for testing only).

## Lineage sepolicy - handled by a flag, no patch
BOARD_EXCLUDES_FUSEBLK_SEPOLICY := true (BoardConfig.mk)
