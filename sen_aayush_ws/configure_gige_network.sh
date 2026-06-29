#!/bin/bash
# GigE Camera Network Configuration Script
# This script configures your network for FLIR GigE cameras to eliminate packet loss

set -e

INTERFACE="eno1"
MTU=9000
RMEM_MAX=67108864  # 64 MB
RMEM_DEFAULT=10485760  # 10 MB

echo "========================================="
echo "Configuring GigE Camera Network Settings"
echo "========================================="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root or with sudo"
    exit 1
fi

echo ""
echo "1. Setting MTU to $MTU on interface $INTERFACE..."
ip link set $INTERFACE mtu $MTU
echo "   ✓ MTU set to $MTU"

echo ""
echo "2. Increasing network receive buffers..."
sysctl -w net.core.rmem_max=$RMEM_MAX
sysctl -w net.core.rmem_default=$RMEM_DEFAULT
echo "   ✓ rmem_max set to $RMEM_MAX (64 MB)"
echo "   ✓ rmem_default set to $RMEM_DEFAULT (10 MB)"

echo ""
echo "3. Current settings:"
echo "   Interface: $(ip link show $INTERFACE | grep mtu)"
echo "   Receive buffers:"
sysctl net.core.rmem_max net.core.rmem_default

echo ""
echo "========================================="
echo "Configuration complete!"
echo "========================================="
echo ""
echo "NOTE: These settings will reset on reboot."
echo "To make permanent, add the following to /etc/sysctl.conf:"
echo ""
echo "    net.core.rmem_max = $RMEM_MAX"
echo "    net.core.rmem_default = $RMEM_DEFAULT"
echo ""
echo "And create /etc/network/if-up.d/mtu-$INTERFACE with:"
echo "    ip link set $INTERFACE mtu $MTU"
echo ""
