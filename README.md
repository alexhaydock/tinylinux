# tinylinux

A tiny Linux kernel config generator tuned for QEMU VMs using VirtIO.

## Why?
I have a few use cases that I'd like to use microVMs for but where I can't use them because I need full EFI or features like SEV-SNP. As an alternative, I chose to get as close as possible by removing as much unnecessary kernel code as possible.

The example in this repo is tuned for my [pinewall-kernel](https://github.com/alexhaydock/pinewall-kernel) project, which builds a kernel for a home router system. For an even more minimal kernel build you could strip out features like netfilter, PPPoE and WireGuard.

## Methodology
This config builder starts by running `make tinyconfig` in the Linux source tree, which generates a bare-minimum functional Linux config. From there, it uses `scripts/config` to enable and disable just the features that are needed for a QEMU system running all VirtIO devices without any VGA output.

The use of `scripts/config` makes documentation easier since this script represents just the things about my build that differ from Linux's upstream `tinyconfig`, rather than being a finished-product 4000-line unparseable `.config` file.

## Usage
1. Download the latest kernel `.tar.gz` from kernel.org and unpack it
2. Copy `tinylinux.sh` into the directory and run it
3. Use the `.config` however you wish to build your kernel

Default config:
```sh
./tinylinux.sh
```

SEV-SNP support:
```sh
./tinylinux.sh snp
```

Router support (for [pinewall-kernel](https://github.com/alexhaydock/pinewall-kernel)):
```sh
./tinylinux.sh router
```

## Tuning and editing
To tune this, edit the script.

It might be helpful to use `make menuconfig` and use the `/` operator to search for the name of any config toggles you might wish to toggle. It's important to ensure that anything marked as a `Dependency` is satisfied otherwise the `scripts/config` approach might not result in flags being enabled in the final `.config` file.
