#!/bin/bash
echo "Welcome..!!"
sleep 1
echo "Starting installation process..."
sgdisk --zap-all /dev/nvme0n1
sgdisk -o /dev/nvme0n1
sgdisk -n 1:0:+1.5G -t 1:EF00 /dev/nvme0n1
sgdisk -n 2:0:+456.3G -t 2:8300 /dev/nvme0n1
sgdisk -n 3:0:0 -t 3:8200 /dev/nvme0n1
mkfs.vfat -F 32 /dev/nvme0n1p1
mkfs.btrfs -f /dev/nvme0n1p2
mkswap /dev/nvme0n1p3
mount /dev/nvme0n1p2 /mnt
btrfs subvolume create /mnt/@
btrfs subvolume create /mnt/@home
btrfs subvolume create /mnt/@snapshots
umount /mnt
mount -o subvol=@ /dev/nvme0n1p2 /mnt
mkdir -p /mnt/home /mnt/.snapshots
mount -o subvol=@home /dev/nvme0n1p2 /mnt/home
mount -o subvol=@snapshots /dev/nvme0n1p2 /mnt/.snapshots
mkdir -p /mnt/boot/efi
mount /dev/nvme0n1p1 /mnt/boot/efi
swapon /dev/nvme0n1p3
sed -i '/^#\?\[multilib\]/,/^#\?Include/ s/^#//' /etc/pacman.conf
pacman -Sy --noconfirm
pacstrap -K /mnt base base-devel linux linux-headers linux-lts linux-lts-headers linux-firmware mesa vulkan-radeon vulkan-icd-loader lib32-mesa lib32-vulkan-radeon lib32-vulkan-icd-loader sudo nano vim networkmanager
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot -S /mnt << 'EOF'
ln -sf /usr/share/zoneinfo/Asia/Kolkata /etc/localtime
hwclock --systohc
sed -i '/^#en_US\.UTF-8 UTF-8/s/^#//' /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" >> /etc/locale.conf
echo "computer-btw" >> /etc/hostname
echo "KEYMAP=us" >> /etc/vconsole.conf
echo "127.0.1.1        computer-btw.localdomain    computer-btw" >> /etc/hosts
sed -i '/^#\?\[multilib\]/,/^#\?Include/ s/^#//' /etc/pacman.conf
pacman -Syu --noconfirm
echo "Set root password ~"
passwd
useradd -m -G wheel,audio,video -s /bin/bash dipangshu
echo "Set user password ~"
passwd dipangshu
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers
pacman -S grub efibootmgr btrfs-progs --noconfirm
grub-install --target=x86_64-efi --efi-directory=/boot/efi/ --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg
mkinitcpio -P
systemctl enable NetworkManager
EOF
umount -R /mnt
reboot
