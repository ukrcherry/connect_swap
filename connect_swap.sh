#!/bin/bash
# ollama_swap_setup.sh
# This script creates a large swap file and tunes Ubuntu for LLM usage.

# -------------------------------
# Configurable parameters
# -------------------------------
SWAP_SIZE_GB=256       # Size of the swap in GB
SWAPFILE_PATH="/swapfile" # Swap file location

# -------------------------------
# Check if running as root
# -------------------------------
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root: sudo $0"
  exit 1
fi

# -------------------------------
# Create swap file
# -------------------------------
echo "Creating swap file of size ${SWAP_SIZE_GB}G at $SWAPFILE_PATH..."
fallocate -l "${SWAP_SIZE_GB}G" $SWAPFILE_PATH || \
(dd if=/dev/zero of=$SWAPFILE_PATH bs=1G count=$SWAP_SIZE_GB)

# Set permissions
chmod 600 $SWAPFILE_PATH

# Setup swap
mkswap $SWAPFILE_PATH
swapon $SWAPFILE_PATH

# -------------------------------
# Make swap permanent
# -------------------------------
grep -q "$SWAPFILE_PATH" /etc/fstab || echo "$SWAPFILE_PATH none swap sw 0 0" >> /etc/fstab

# -------------------------------
# Tune Linux for LLM memory usage
# -------------------------------
echo "Tuning Linux for LLM usage..."
# Reduce swappiness (how aggressively Linux uses swap)
sysctl vm.swappiness=10
# Cache pressure (higher = more aggressive cache cleanup)
sysctl vm.vfs_cache_pressure=50

# Make tuning permanent
grep -q "vm.swappiness" /etc/sysctl.conf || echo "vm.swappiness=10" >> /etc/sysctl.conf
grep -q "vm.vfs_cache_pressure" /etc/sysctl.conf || echo "vm.vfs_cache_pressure=50" >> /etc/sysctl.conf

# -------------------------------
# Final status
# -------------------------------
echo "Swap setup complete!"
swapon --show
free -h
echo "Linux tuning applied. You can now try running your Ollama LLM."

