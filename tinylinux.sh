#!/usr/bin/env bash
set -euo pipefail

default() {
    # Start with the smallest possible configuration.
    make ARCH=x86 tinyconfig

    CONFIG=scripts/config

    # Enable basic kernel functionality
    $CONFIG --enable 64BIT
    $CONFIG --enable ACPI
    $CONFIG --enable BINFMT_ELF
    $CONFIG --enable MULTIUSER
    $CONFIG --enable PRINTK
    $CONFIG --enable SMP
    $CONFIG --enable SYSVIPC

    # Walk back some of the more aggressive minimisation from tinyconfig
    $CONFIG --disable CC_OPTIMIZE_FOR_SIZE
    $CONFIG --disable SLUB_TINY
    $CONFIG --enable CC_OPTIMIZE_FOR_PERFORMANCE

    # Disable modules
    $CONFIG --disable MODULES
    $CONFIG --disable MODULE_SIG_ALL

    # Enable kernel support for running scripts using shebangs
    # (very important to Alpine/OpenRC)
    $CONFIG --enable BINFMT_SCRIPT

    # Set supported CPUs to 256 (value from linux-virt)
    $CONFIG --set-val NR_CPUS 256

    # Enable PCI support (required by VirtIO PCI)
    $CONFIG --enable PCI
    $CONFIG --enable PCI_MSI

    # Enable UNIX sockets
    $CONFIG --enable UNIX

    # Enable serial console as our sole output (no VGA or similar)
    # We do not enable VIRTIO_CONSOLE here to reduce attack surface
    $CONFIG --enable SERIAL_8250
    $CONFIG --enable SERIAL_8250_CONSOLE
    $CONFIG --enable SERIAL_CORE
    $CONFIG --enable SERIAL_EARLYCON
    $CONFIG --enable TTY

    # Enable logging so we don't end up with a single serial console
    # spammed with output like scheduled cron runs etc
    $CONFIG --enable PRINTK_CALLER
    $CONFIG --enable PRINTK_TIME

    # Enable VirtIO
    $CONFIG --enable VIRTIO
    $CONFIG --enable VIRTIO_MENU # dependency of VIRTIO_PCI
    $CONFIG --enable VIRTIO_NET
    $CONFIG --enable VIRTIO_PCI
    $CONFIG --enable VIRTIO_RING

    # General networking enablement
    $CONFIG --enable ETHERNET
    $CONFIG --enable INET
    $CONFIG --enable NET
    $CONFIG --enable NETDEVICES

    # Enable traditional packet filtering (Classic BPF)
    # so that tcpdump works (but we don't need eBPF)
    $CONFIG --enable FILTER
    $CONFIG --enable PACKET

    # Other networking requirements
    $CONFIG --enable SYN_COOKIES

    # Enable a bunch of notification interfaces
    # tcpdump needs EVENTFD in particular
    $CONFIG --enable EPOLL
    $CONFIG --enable EVENTFD
    $CONFIG --enable SIGNALFD
    $CONFIG --enable TIMERFD

    # Enable asynchronous IO
    $CONFIG --enable AIO

    # corerad definitely needs FUTEX enabled
    # (presumably others do too)
    $CONFIG --enable FUTEX

    # We don't need IPv6 SIT tunelling support
    # Not sure why it automatically enables itself but it leaves us with a sit0
    # interface doing nothing
    $CONFIG --disable IPV6_SIT

    # Traffic control
    $CONFIG --enable NET_CLS
    $CONFIG --enable NET_SCHED

    # Set fq_codel as the default scheduler
    $CONFIG --enable DEFAULT_FQ_CODEL
    $CONFIG --enable NET_SCH_DEFAULT
    $CONFIG --enable NET_SCH_FQ_CODEL

    # Enable netlink socket monitoring interface
    $CONFIG --enable NETLINK_DIAG

    # NTP clock setting requirements
    $CONFIG --enable ADJTIMEX
    $CONFIG --enable HIGH_RES_TIMERS
    $CONFIG --enable POSIX_TIMERS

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
    $CONFIG --enable RD_ZSTD
    $CONFIG --set-str INITRAMFS_SOURCE ""

    # Enable KVM guest support
    $CONFIG --enable HYPERVISOR_GUEST
    $CONFIG --enable KVM_GUEST
    $CONFIG --enable PARAVIRT
    $CONFIG --enable PARAVIRT_SPINLOCKS

    # Secure Boot and integrity settings 
    $CONFIG --enable INTEGRITY
    $CONFIG --enable INTEGRITY_ASYMMETRIC_KEYS
    $CONFIG --enable INTEGRITY_PLATFORM_KEYRING
    $CONFIG --enable INTEGRITY_SIGNATURE
    $CONFIG --enable SECONDARY_TRUSTED_KEYRING
    $CONFIG --enable SECURITY
    $CONFIG --enable SECURITY_LOCKDOWN_LSM
    $CONFIG --enable SECURITY_LOCKDOWN_LSM_EARLY
    $CONFIG --enable SYSTEM_TRUSTED_KEYRING

    # Security options
    $CONFIG --enable CPU_MITIGATIONS
    $CONFIG --enable FORTIFY_SOURCE
    $CONFIG --enable HARDENED_USERCOPY
    $CONFIG --enable STACKPROTECTOR

    # Reproducible build config
    $CONFIG --disable DEBUG_EFI          # Avoid debug information containing absolute paths
    $CONFIG --disable DEBUG_INFO         # Avoid debug information containing absolute paths
    $CONFIG --disable IKHEADERS          # Don't embed kernel headers and their timestamps
    $CONFIG --disable LOCALVERSION_AUTO  # Avoid random build-specific version suffixes
    $CONFIG --set-str BUILD_SALT ""      # No build salt unless deliberately required

    # Enable file locking support, otherwise we fail during
    # boot with: `Call to flock failed: Function not implemented`
    $CONFIG --enable FILE_LOCKING

    # Disable a bunch of features for security that just
    # consist of attack surface in our application
    $CONFIG --disable ATA
    $CONFIG --disable BPF_SYSCALL
    $CONFIG --disable CPU_FREQ
    $CONFIG --disable DRM
    $CONFIG --disable FB
    $CONFIG --disable HID
    $CONFIG --disable IO_URING
    $CONFIG --disable IPC_NS
    $CONFIG --disable KEXEC
    $CONFIG --disable KSM
    $CONFIG --disable MEMORY_HOTPLUG
    $CONFIG --disable MPTCP
    $CONFIG --disable NET_NS
    $CONFIG --disable NUMA_BALANCING
    $CONFIG --disable PVPANIC
    $CONFIG --disable SCHED_AUTOGROUP
    $CONFIG --disable SCHED_CORE
    $CONFIG --disable SOUND
    $CONFIG --disable SWAP
    $CONFIG --disable TIME_NS
    $CONFIG --disable TLS
    $CONFIG --disable USB
    $CONFIG --disable USER_NS
    $CONFIG --disable UTS_NS
    $CONFIG --disable VT
    $CONFIG --disable WATCHDOG
    $CONFIG --disable ZRAM
    $CONFIG --disable ZSWAP

    # Disable some other features that make no sense for a VM
    $CONFIG --disable ACPI_BATTERY
    $CONFIG --disable ACPI_THERMAL
    $CONFIG --disable CPU_FREQ
    $CONFIG --disable EFI_DISABLE_PCI_DMA
    $CONFIG --disable INPUT_MOUSE
    $CONFIG --disable RESET_ATTACK_MITIGATION
    $CONFIG --disable WIRELESS
    $CONFIG --disable WLAN
}

snp() {
    # Kernel identity
    $CONFIG --set-str DEFAULT_HOSTNAME "emeraldonion"
    $CONFIG --set-str LOCALVERSION "-emeraldonion"

    # Add SEV-SNP support
    $CONFIG --enable AMD_MEM_ENCRYPT
    $CONFIG --enable CONFIGFS_FS
    $CONFIG --enable SEV_GUEST
    $CONFIG --enable TSM_REPORTS
    $CONFIG --enable VIRT_DRIVERS # Needed by SEV_GUEST
    $CONFIG --enable X86_MSR

    # Enable SNP secret injection
    $CONFIG --enable EFI_COCO_SECRET
    $CONFIG --enable EFI_SECRET

    # Page Attribute Tables are required for SEV-SNP support
    $CONFIG --enable MTRR # Dependency of X86_PAT
    $CONFIG --enable X86_PAT
}

router() {
    # Kernel identity
    $CONFIG --set-str DEFAULT_HOSTNAME "pinewall"
    $CONFIG --set-str LOCALVERSION "-pinewall"

    # PPPoE for router
    $CONFIG --enable PPP
    $CONFIG --enable PPPOE

    # Enable nftables
    $CONFIG --enable NETFILTER
    $CONFIG --enable NETFILTER_ADVANCED
    $CONFIG --enable NF_CONNTRACK
    $CONFIG --enable NF_NAT
    $CONFIG --enable NF_TABLES
    $CONFIG --enable NF_TABLES_INET
    $CONFIG --enable NF_TABLES_IPV4
    $CONFIG --enable NF_TABLES_IPV6
    $CONFIG --enable NFT_COUNTER
    $CONFIG --enable NFT_CT
    $CONFIG --enable NFT_LOG
    $CONFIG --enable NFT_MASQ
    $CONFIG --enable NFT_NAT
    $CONFIG --enable NFT_REJECT

    # Netfilter FIB expressions
    $CONFIG --enable NFT_FIB
    $CONFIG --enable NFT_FIB_INET
    $CONFIG --enable NFT_FIB_IPV4
    $CONFIG --enable NFT_FIB_IPV6

    # Netfilter logging
    $CONFIG --enable NETFILTER_NETLINK
    $CONFIG --enable NETFILTER_NETLINK_LOG
    $CONFIG --enable NFT_LOG

    # VLAN support
    $CONFIG --enable VLAN_8021Q

    # WireGuard support
    $CONFIG --enable WIREGUARD
}

finish() {
    # Run olddefconfig to resolve dependencies for any of the settings
    # we set above (generates a build-ready config)
    make ARCH=x86 olddefconfig

    echo "Configuration generated successfully."
}

case "$1" in
    snp)
        echo "Generating SEV-SNP supporting kernel config..."
        default
        snp
        finish
        ;;
    router)
        echo "Generating router-optimised kernel config..."
        default
        router
        finish
        ;;
    *)
        echo "Generating default kernel config..."
        default
        finish
        ;;
esac
