#!/system/bin/sh
# zram at 75% of RAM, lz4 - same as the stock ROM (fstab.enableswap).
# Skips if something already enabled swap.

grep -q zram0 /proc/swaps && exit 0

MEM_KB=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
SIZE=$((MEM_KB * 1024 * 3 / 4))

echo 1 > /sys/block/zram0/reset 2>/dev/null
if grep -q lz4 /sys/block/zram0/comp_algorithm 2>/dev/null; then
    echo lz4 > /sys/block/zram0/comp_algorithm
fi
echo 4 > /sys/block/zram0/max_comp_streams 2>/dev/null
echo "$SIZE" > /sys/block/zram0/disksize
mkswap /dev/block/zram0
swapon /dev/block/zram0 -p 32758
echo 100 > /proc/sys/vm/swappiness
