# The base

Rule 2 of the plan: a program enters the base only if without it the system cannot **boot** (B),
**apply** the declaration (A), **build its own packages** (P) or **pass the checks** (C).

Starting point: the packages and versions of Linux From Scratch 13.1 (since release 0.80; before it
12.4, System V edition), a set known to build together; versions and checksums are in `sources.tsv`, recipes in `recipes/`.
"Build" (P) names the packages in which a recipe of the base needs the program; "checks" (C) names
the line of the list of programs the checking party asked for (`PROGRAMS.md` in its records).

## Programs of the base

| package | version | reason | why exactly |
|---|---|---|---|
| linux | 7.3.4 | B | the kernel; everything is built in (no modules) |
| linux-headers | 7.3.4 | P | kernel interface headers; glibc and every program that uses kernel interfaces are compiled against them |
| glibc | 2.44 | B P | the C library and the dynamic loader of every program; `localedef`, `zic` for locale and time settings |
| base-files | 0.84 | B | the directory skeleton, accounts, host name, shells, profile (ours) |
| confos-boot | 0.84 | B | process 1, the boot scripts, the initramfs, the GRUB EFI image (ours) |
| confpkg | 0.82 | A P | the package tool and the disk assembler (ours) |
| grub | 2.14 | B | the boot loader for UEFI (`BOOTX64.EFI` is made with `grub-mkimage`) |
| bash | 5.3 | B A P C | runs `rc.boot`, every recipe (`bash -e`), the login shell (C9) |
| coreutils | 9.11 | B A P C | basic file tools used by boot scripts, recipes and checks; `hostname` (hostname tool) |
| util-linux | 2.42.4 | B A P C | `mount`, `agetty` (the login prompt), `sfdisk` (the disk), `kill`, `switch_root`-free mounting tools; mount tool of the checks |
| shadow | 4.20.2 | B C | `login`, `passwd`, `useradd`/`usermod`/`groupadd` (accounts tool of the checks) |
| libxcrypt | 4.5.2 | B | password hashing for `login`, `passwd`, dropbear |
| e2fsprogs | 1.47.4 | B A | `mke2fs -d` makes the system and data partitions; `e2fsck` |
| squashfs-tools | 4.7.5 | A | `mksquashfs` makes the read-only image of the root |
| mtools | 4.0.50 | A | makes the EFI system partition (FAT) without mounting it |
| python | 3.14.10 | A | `confpkg`, `confos-assemble` and `confos` are written in it |
| iproute2 | 7.1.0 | B C | `ip` configures the network at boot (network tool of the checks) |
| libmnl | 1.0.5 | B | library of iproute2 and nftables |
| dropbear | 2026.94 | B C | the SSH server: the way into the system for the checks (and for a person) |
| sudo | 1.9.17p2 | C | rights: the stand's Law rests on it (`base-roots.txt`); escalation of the checks |
| nftables | 1.1.7 | C | the packet filter of the stand's Law (`base-roots.txt`), firewall settings |
| libnftnl | 1.3.2 | C | library of nftables |
| apparmor | 4.1.8 | A C | mandatory access control (`base-roots.txt`): `apparmor_parser`, libapparmor |
| procps-ng | 4.0.7 | C | `ps`, `sysctl` (kernel-parameter tool of the checks) |
| curl | 8.23.0 | C | the source fetcher of the checks (C6) |
| gcc | 16.2.0 | P C | the C and C++ compiler of every recipe; compiler of the checks (C7) |
| binutils | 2.47 | P | assembler, linker, `strip` (the package tool strips debugging information) |
| gmp | 6.3.0 | P C | needed by gcc; nftables uses it |
| mpfr | 4.2.2 | P | needed by gcc |
| mpc | 1.4.1 | P | needed by gcc |
| make | 4.4.1 | P C | runs the build of almost every recipe (recipe runner of C7) |
| sed | 4.10 | P C | used by recipes and configure scripts; text editing of the checks |
| grep | 3.12 | P C | used by recipes and configure scripts |
| gawk | 5.4.1 | P | used by configure scripts and the glibc build |
| diffutils | 3.12 | P | `cmp`/`diff` used by configure scripts and the rebuild comparison |
| findutils | 4.11.0 | P | `find`/`xargs` used by recipes |
| tar | 1.35 | P | unpacks every source |
| gzip | 1.14 | P | unpacks `.tar.gz` sources |
| xz | 5.8.4 | P A | unpacks `.tar.xz` sources; compresses packages (liblzma) |
| bzip2 | 1.0.8 | P | unpacks `.tar.bz2` sources (elfutils, dropbear, libmnl, mtools) |
| zstd | 1.5.7 | P A | compression for gcc/binutils and the squashfs image |
| zlib | 1.4 | P | compression library of binutils, gcc, python, openssl, curl |
| patch | 2.8.1 | P | applies the patches of glibc and coreutils |
| file | 5.48 | P | used by libtool and configure scripts |
| pkgconf | 3.0.5 | P | finds libraries for configure scripts (nftables, iproute2, curl) |
| m4 | 1.4.21 | P | needed by bison, flex, autoconf |
| bison | 3.8.2 | P | needed to build glibc, the kernel, grub, apparmor_parser |
| flex | 2.6.4 | P | needed to build the kernel, grub, apparmor_parser |
| bc | 7.0.3 | P | needed to build the kernel |
| elfutils | 0.195 (libelf only) | P | needed to build the kernel (objtool) |
| openssl | 4.0.3 | P C | needed by the kernel build (certificates), python (`ssl`, `hashlib`), curl |
| perl | 5.44.0 | P | needed to build openssl, autoconf/automake, the kernel |
| autoconf | 2.73 | P | apparmor's `autogen.sh` (its source has no generated `configure`) |
| automake | 1.18.1 | P | apparmor's `autogen.sh` |
| libtool | 2.6.2 | P | apparmor's `autogen.sh` |
| libffi | 3.8.0 | A | python's `ctypes` (used for system calls such as `mount` from Python) |
| mpdecimal | 4.0.1 | A | the decimal arithmetic library of python (LFS 13.1 builds python against it; the copy bundled with python is deprecated) |
| ncurses | 6.6 | B P | terminal library of bash, readline, procps, util-linux |
| readline | 8.3 | B P | line editing of bash, gawk, python, nftables |
| tzdata | 2026c | A C | time zones (the time setting of a declaration; time tool of the checks) |
| iana-etc | 20260805 | B | `/etc/services`, `/etc/protocols` for name lookups of network programs |

## Packages of Linux From Scratch 13.1 that are left out

Each is absent from `recipes/ORDER`; the full bootstrap (stage 3), the boot and the rebuild inside
the system (observed for the first build of the base, and again for 0.80, in the builder's records of the release) were performed without it,
which is the proof that none of the four reasons needs it.

| package | why it fails rule 2 |
|---|---|
| man-pages, man-db, groff, texinfo, libpipeline, python-docs, systemd-man-pages, tcl-html | documentation |
| tcl, expect, dejagnu | test frameworks of the compiler and of other packages |
| vim | large editor; text is edited with `sed` and the shell (checking party, PROGRAMS.md "ls/cp/grep/sort/ed") |
| systemd (udev), dbus, udev-lfs, meson, ninja, jinja2, markupsafe, flit-core, wheel, setuptools, packaging, gperf | device manager and its build chain: devices come from the kernel's devtmpfs and every driver is built in |
| sysvinit, lfs-bootscripts, sysklogd (12.4 only; 13.x has no System V edition) | replaced by our own process 1 and `rc.boot` (`files/confos-boot`) |
| kmod | the kernel has no loadable modules |
| inetutils | ping/ftp/telnet clients are not needed; `hostname` comes from coreutils |
| gettext, intltool, XML-Parser (the last two 12.4 only) | translations: every package is built with `--disable-nls` |
| acl, attr, libcap | optional features of coreutils, tar, shadow and iproute2 that nothing needs |
| gdbm, expat, lz4, pcre2, sqlite | optional libraries (python uses its bundled expat and is built without its `sqlite3` module; grep without `-P`) |
| less, psmisc, kbd | pager, `killall`/`fuser`, console keymaps: not needed by any of the four reasons |
| coreutils i18n patch | not needed (it also forced `autoreconf` of coreutils in 12.4) |
| tar acl_fix patch (13.1) | it repairs the build against libacl, which is not in the base |

## Release 0.80: from Linux From Scratch 12.4 to 13.1

Since 13.0 Linux From Scratch is published only as the systemd edition (the System V edition stays at
12.4). ConfOS keeps its own boot and has no service manager, so from 13.1 it takes the versions,
sources, checksums and build commands of the packages it already had, and nothing of systemd.
Where the edition matters for a package ConfOS has:

| package | 13.1 (systemd edition) | ConfOS 0.80 | why |
|---|---|---|---|
| glibc | `nsswitch.conf` with `systemd`, `resolve`, `mymachines`, `myhostname`; `systemctl disable nscd` | `files` and `dns` only; nscd not built | those NSS modules come from systemd |
| procps-ng | `--with-systemd` | `--without-systemd` | needs libsystemd |
| util-linux | systemd options left at their default (on) | `--without-systemd --without-systemdsystemunitdir` | needs libsystemd; no units |
| shadow | `--disable-logind`, `touch /etc/sub{u,g}id` | `--disable-logind`; no `subuid`/`subgid` (accounts and their files come from the declaration) | |
| pkgconf | built with meson and ninja | built with its `configure` (3.0.5 still ships it) | meson and ninja are not in the base (rule 2) |
| grub | BIOS, 64-bit UEFI and optionally 32-bit UEFI | 64-bit UEFI only, as before | the image boots through UEFI; the laptop is 64-bit UEFI |
| gcc, binutils, glibc, readline, libxcrypt, bzip2, openssl, elfutils, python, coreutils | changed commands | taken as in the book (`recipes/`) | same for both editions |

Packages of the base that 13.1 does not have keep their 0.70 versions: dropbear 2026.94, sudo
1.9.17p2, nftables 1.1.7, libnftnl 1.3.2, libmnl 1.0.5, apparmor 4.1.8, squashfs-tools 4.7.5,
mtools 4.0.50, curl 8.23.0, autoconf-archive 2026.11.11. A package that 13.1 needs for the others
and is new in the base: mpdecimal 4.0.1 (for python, chapter 7 and 8 of the book).

Release 0.84 is a security update: the programs that the security advisories of Linux From Scratch 13.1
name as affected moved to the version or patch that fixes them, as the development book of Linux From
Scratch has them where it has already done so: linux and linux-headers 7.1.8 -> 7.3.4, glibc 2.44 with
`glibc-2.44-upstream_fixes-5.patch` instead of `-1`, openssl 4.0.1 -> 4.0.3, python 3.14.7 -> 3.14.10
(still with the OpenSSL 4 patch of 13.1, which applies unchanged), util-linux 2.42.2 -> 2.42.4, zlib
1.3.2 -> 1.4, xz 5.8.3 -> 5.8.4, patch 2.8 -> 2.8.1. The reasons of the table do not change; which
advisory each version answers is in `STAGE-B.md`, section "Release 0.84".
