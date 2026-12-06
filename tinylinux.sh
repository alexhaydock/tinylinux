
#!/usr/bin/env bash
set -euo pipefail

# Start with the smallest possible configuration.
make ARCH=x86 tinyconfig

CONFIG=scripts/config

# Enable basic kernel functionality
$CONFIG --enable 64BIT
$CONFIG --enable PRINTK
$CONFIG --enable BINFMT_ELF
$CONFIG --enable SMP
$CONFIG --enable ACPI
$CONFIG --enable MULTIUSER
$CONFIG --enable SYSVIPC

# Disable modules
$CONFIG --disable MODULES
$CONFIG --disable MODULE_SIG_ALL

# Kernel identity
$CONFIG --set-str LOCALVERSION "-pinewall"
$CONFIG --set-str DEFAULT_HOSTNAME "pinewall"

# Enable kernel support for running scripts using shebangs
# (very important to Alpine/OpenRC)
$CONFIG --enable BINFMT_SCRIPT

# Set supported CPUs to 16
$CONFIG --set-val NR_CPUS 16

# Enable PCI support (required by VirtIO PCI)
$CONFIG --enable PCI
$CONFIG --enable PCI_MSI

# Enable UNIX sockets
$CONFIG --enable UNIX

# Enable serial console as our sole output (no VGA or similar)
$CONFIG --enable TTY
$CONFIG --enable SERIAL_CORE
$CONFIG --enable SERIAL_8250
$CONFIG --enable SERIAL_8250_CONSOLE
$CONFIG --enable SERIAL_EARLYCON

# Enable logging so we don't end up with a single serial console
# spammed with output like scheduled cron runs etc
$CONFIG --enable PRINTK_TIME
$CONFIG --enable PRINTK_CALLER

# Enable VirtIO
$CONFIG --enable VIRTIO
$CONFIG --enable VIRTIO_RING
$CONFIG --enable VIRTIO_MENU # dependency of VIRTIO_PCI
$CONFIG --enable VIRTIO_PCI

# General networking enablement
$CONFIG --enable NET
$CONFIG --enable NETDEVICES
$CONFIG --enable ETHERNET
$CONFIG --enable INET
$CONFIG --enable VIRTIO_NET

# PPPoE for router
$CONFIG --enable PPP
$CONFIG --enable PPPOE

# Enable traditional packet filtering (Classic BPF)
# so that tcpdump works (but we don't need eBPF)
$CONFIG --enable PACKET
$CONFIG --enable FILTER

# Other networking requirements
$CONFIG --enable SYN_COOKIES

# Enable nftables (disable all these if nftables not required)
$CONFIG --enable NETFILTER
$CONFIG --enable NETFILTER_ADVANCED
$CONFIG --enable NF_TABLES
$CONFIG --enable NF_TABLES_INET
$CONFIG --enable NF_TABLES_IPV4
$CONFIG --enable NF_TABLES_IPV6
$CONFIG --enable NF_CONNTRACK
$CONFIG --enable NF_NAT
$CONFIG --enable NFT_CT
$CONFIG --enable NFT_COUNTER
$CONFIG --enable NFT_LOG
$CONFIG --enable NFT_REJECT
$CONFIG --enable NFT_NAT
$CONFIG --enable NFT_MASQ

# FIB expressions
$CONFIG --enable NFT_FIB
$CONFIG --enable NFT_FIB_IPV4
$CONFIG --enable NFT_FIB_IPV6
$CONFIG --enable NFT_FIB_INET

# Netfilter logging
$CONFIG --enable NFT_LOG
$CONFIG --enable NETFILTER_NETLINK
$CONFIG --enable NETFILTER_NETLINK_LOG

# Enable a bunch of notification interfaces
# tcpdump needs EVENTFD in particular
$CONFIG --enable EVENTFD
$CONFIG --enable EPOLL
$CONFIG --enable SIGNALFD
$CONFIG --enable TIMERFD

# Enable asynchronous IO
$CONFIG --enable AIO

# corerad definitely needs FUTEX enabled
# (presumably others do too)
$CONFIG --enable FUTEX

# chrony needs SECCOMP
$CONFIG --enable SECCOMP

# We don't need IPv6 SIT tunelling support
# Not sure why it automatically enables itself but it leaves us with a sit0
# interface doing nothing
$CONFIG --disable IPV6_SIT

# WireGuard support
$CONFIG --enable WIREGUARD

# VLAN support
$CONFIG --enable VLAN_8021Q

# Traffic control
$CONFIG --enable NET_CLS
$CONFIG --enable NET_SCHED

# Set fq_codel as the default scheduler
$CONFIG --enable NET_SCH_FQ_CODEL
$CONFIG --enable NET_SCH_DEFAULT
$CONFIG --enable DEFAULT_FQ_CODEL

# Enable netlink socket monitoring interface
$CONFIG --enable NETLINK_DIAG

# VirtIO serial console
$CONFIG --enable VIRTIO_CONSOLE

# Chrony/NTP clock requirements
$CONFIG --enable POSIX_TIMERS
$CONFIG --enable HIGH_RES_TIMERS
$CONFIG --enable ADJTIMEX

# Special filesystems
# (but no actual filesystems since this kernel
# is optimised for booting an initramfs into RAM
# and not mounting any block device filesystems)
$CONFIG --enable DEVTMPFS
$CONFIG --enable DEVTMPFS_MOUNT
$CONFIG --enable PROC_FS
$CONFIG --enable SYSFS
$CONFIG --enable TMPFS

# EFI
$CONFIG --enable EFI
$CONFIG --enable EFI_STUB
$CONFIG --enable EFIVAR_FS

# Enable zstd compressed initramfs embedded into UKI
$CONFIG --enable BLK_DEV_INITRD
$CONFIG --set-str INITRAMFS_SOURCE ""
$CONFIG --enable RD_ZSTD

# Enable KVM guest support
$CONFIG --enable HYPERVISOR_GUEST
$CONFIG --enable PARAVIRT
$CONFIG --enable KVM_GUEST
$CONFIG --enable PARAVIRT_SPINLOCKS

# Secure Boot and integrity settings 
$CONFIG --enable SECURITY
$CONFIG --enable SECURITY_LOCKDOWN_LSM
$CONFIG --enable SECURITY_LOCKDOWN_LSM_EARLY
$CONFIG --enable INTEGRITY
$CONFIG --enable INTEGRITY_SIGNATURE
$CONFIG --enable INTEGRITY_ASYMMETRIC_KEYS
$CONFIG --enable SYSTEM_TRUSTED_KEYRING
$CONFIG --enable SECONDARY_TRUSTED_KEYRING
$CONFIG --enable INTEGRITY_PLATFORM_KEYRING

# Security options
$CONFIG --enable STACKPROTECTOR
$CONFIG --enable HARDENED_USERCOPY
$CONFIG --enable FORTIFY_SOURCE
$CONFIG --enable CPU_MITIGATIONS

# QEMU RTC devices
$CONFIG --enable RTC_CLASS
$CONFIG --enable RTC_LIB
$CONFIG --enable RTC_MC146818_LIB
$CONFIG --enable RTC_DRV_CMOS

# Set system clock from hardware RTC
$CONFIG --enable RTC_HCTOSYS
$CONFIG --set-str RTC_HCTOSYS_DEVICE "rtc0"

# RTC interfaces
$CONFIG --enable RTC_INTF_SYSFS
$CONFIG --enable RTC_INTF_PROC
$CONFIG --enable RTC_INTF_DEV

# Reproducible build config
$CONFIG --disable IKHEADERS # Don't embed kernel headers and their timestamps
$CONFIG --disable LOCALVERSION_AUTO # Avoid random build-specific version suffixes.
$CONFIG --set-str BUILD_SALT "" # No build salt unless deliberately required.
$CONFIG --disable DEBUG_INFO # Avoid debug information containing absolute paths
$CONFIG --disable DEBUG_EFI # Avoid debug information containing absolute paths

# Enable file locking support
# Otherwise we fail during boot with `Call to flock failed: Function not implemented
$CONFIG --enable FILE_LOCKING

# Disable WLAN
# I have no idea why this gets enabled by default
# but maybe NET or NETDEVICES or something pulls it in
$CONFIG --disable WLAN

# Disable mouse input
$CONFIG --disable INPUT_MOUSE

# Run olddefconfig to resolve dependencies for any of the settings
# we set above (generates a build-ready config)
make ARCH=x86 olddefconfig

echo "Configuration generated successfully."

