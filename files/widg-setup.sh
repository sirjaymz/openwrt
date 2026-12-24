
# Partitioning
parted -a optimal -s /dev/mmcblk0 mklabel gpt
parted -a optimal -s /dev/mmcblk0 mkpart OVERLAY ext4 1MiB 84%
parted -a optimal -s /dev/mmcblk0 mkpart DATA fat32 84% 99%
parted -a optimal -s /dev/mmcblk0 mkpart SWAP linux-swap 99% 100%

mkfs.ext4 -L OVERLAY /dev/mmcblk0p1
mkfs.fat -F 32 -n DATA /dev/mmcblk0p2
mkswap -L SWAP /dev/mmcblk0p3

uci -q delete fstab.swap
uci set fstab.swap="swap"
uci set fstab.swap.device="/dev/mmcblk0p3"
uci commit fstab
service fstab boot

#overlay
eval $(block info ${DEVICE} | grep -o -e 'UUID="\S*"')
eval $(block info | grep -o -e 'MOUNT="\S*/overlay"')
uci -q delete fstab.extroot
uci set fstab.extroot="mount"
uci set fstab.extroot.uuid="${UUID}"
uci set fstab.extroot.target="${MOUNT}"
uci commit fstab

ORIG="$(block info | sed -n -e '/MOUNT="\S*\/overlay"/s/:\s.*$//p')"
uci -q delete fstab.rwm
uci set fstab.rwm="mount"
uci set fstab.rwm.device="${ORIG}"
uci set fstab.rwm.target="/rwm"
uci commit fstab

mount ${DEVICE} /mnt
tar -C ${MOUNT} -cvf - . | tar -C /mnt -xf -

reboot