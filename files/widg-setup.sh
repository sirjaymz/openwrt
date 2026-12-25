#!/bin/sh /etc/rc.common
## Partitioning
DISK="/dev/mmcblk0"
parted -a optimal -s ${DISK} mklabel gpt
parted -a optimal -s ${DISK} mkpart OVERLAY ext4 1MiB 84%
parted -a optimal -s ${DISK} mkpart DATA fat32 84% 99%
parted -a optimal -s ${DISK} mkpart SWAP linux-swap 99% 100%

##Formatting
DEVICE="${DISK}p1"
DEVICEB="${DISK}p2"
DEVICEC="${DISK}p3"
mkfs.ext4 -L OVERLAY ${DEVICE}
mkfs.fat -F 32 -n DATA ${DEVICEB}
mkswap -L SWAP ${DEVICEC}

## Update FSTAB
uci -q delete fstab.swap
uci set fstab.swap="swap"
uci set fstab.swap.device="${DEVICEC}"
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

## keep track of original overlay, just made a new one on "DEVICE", will want to save data
ORIG="$(block info | sed -n -e '/MOUNT="\S*\/overlay"/s/:\s.*$//p')"
uci -q delete fstab.rwm
uci set fstab.rwm="mount"
uci set fstab.rwm.device="${ORIG}"
uci set fstab.rwm.target="/rwm"
uci commit fstab

## copy original overlay onto new overlay
mount ${DEVICE} /mnt
tar -C ${MOUNT} -cvf - . | tar -C /mnt -xf -

## Reboot so everything take effect on next boot
reboot