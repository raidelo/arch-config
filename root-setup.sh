#!/usr/bin/env bash

TOTAL_STEPS=6
STEP=1

step() {
  echo
  echo "==> [$STEP/$TOTAL_STEPS] $1"
  STEP=$((STEP + 1))
}

set -e

# --------------------------------------------------
# Name for the user to create
# --------------------------------------------------
USERNAME="raidelo"

# --------------------------------------------------
# Sync repos and populate keyring
# --------------------------------------------------
step "Populating keyring"
pacman-key --init
pacman-key --populate archlinux

# --------------------------------------------------
# Install useful packages
# --------------------------------------------------
step "Installing packages"
pacman -Syu --noconfirm

pacman -S --needed --noconfirm \
  man-db \
  man-pages \
  neovim \
  vim \
  python \
  python-pip \
  nodejs \
  npm \
  wget \
  git \
  github-cli \
  uv \
  which \
  perl \
  ripgrep \
  nmap \
  file \
  zip \
  unzip \
  tree \
  tmux \
  fd \
  fzf \
  lazygit \
  eza \
  bat \
  zoxide \
  yazi \
  sudo \
  base-devel

# --------------------------------------------------
# Locale configuration
# --------------------------------------------------
step "Configuring locale"
sed -i 's/^#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" >/etc/locale.conf

# --------------------------------------------------
# Create user and add to wheel group
# --------------------------------------------------
step "Creating user: $USERNAME"
useradd -m -G wheel -s /bin/bash "$USERNAME"

echo
echo "User created without password. Set it manually with:"
echo
echo "    passwd $USERNAME"
echo

# --------------------------------------------------
# Enable sudo for wheel group
# --------------------------------------------------
step "Enabling sudo for wheel group"
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers

# --------------------------------------------------
# Set this user as the default WSL user
# --------------------------------------------------
step "Configuring default user for WSL: $USERNAME"
cat >/etc/wsl.conf <<EOF
[user]
default=$USERNAME
EOF
