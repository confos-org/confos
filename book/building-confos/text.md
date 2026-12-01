---
title: Building ConfOS
date: 1 December 2026
lang: en
documentclass: report
---

*How to build ConfOS from the source text of every program, by hand, on a computer that runs Linux.*

# Preface

## Foreword

ConfOS is the reference implementation of Configuration as Law. Most systems are managed imperatively: you give
the computer commands one after another, and it becomes the sum of what was done to it. A declarative system is
managed by a description instead, and the system brings the computer to that description. ConfOS goes one step
further: its description, the declaration, is the law of the computer. The definition of Configuration as Law says: “A declarative operating system is an operating system in which the declaration is the law of the computer: what is
written in it is what is on the computer.”
The short text *What is ConfOS*, which comes before this book, explains this in full and shows it on three steps;
read it first if you have not.

This book shows how to build ConfOS yourself, from the source text of every program, on a computer that already
runs Linux. At its end you have a small system that boots into a terminal, whose every file comes from a package
that you built, whose every setting comes from a line that you wrote, and which can rebuild all of its own packages.
No installation image and no ready packages are given to you: the book is the way to get the system.

### Changes of this text

1 December 2026: we replaced the removed wording of the definition in the Foreword with its own
sentence. In section 11.1 we kept 47 and 16 for the comparison with the packages built in chapter 8 and corrected
the description of `REBUILD-LAW.tsv`: it compares with the release packages and gives 38 and 25. The earlier text
named that table beside counts from the other comparison. Editions 0.81–0.83 remain unchanged.
In What is ConfOS, we now refer to NixOS and GNU Guix System as systems that are called declarative.

## Who this book is for

This book is for a person who wants a computer whose description can be trusted, and who wants to see how such a
system is made, from the first compiler to the first boot. You may be a system administrator, a programmer, a
student or simply curious; what matters is that you are willing to type a few hundred commands carefully and to
read what they print.

The book is complete in itself. You do not need to have built Linux From Scratch or any other system before. ConfOS
takes the form of the Linux From Scratch book and many of its commands, and that book is an excellent second
reading, but everything this book asks you to do is explained here.

## What you need to know

Three things are assumed:

- **The Linux command line.** You can open a terminal, move between folders, list, copy and remove files, run a
  program with options, and read its output and its error messages. You know what an ordinary user and the
  superuser (root) are, and what `sudo` or `su` does on your own system.
- **Editing a text file.** You can create and change a file with an editor of your choice. Many files in this book
  are written with `cat` or `echo` straight from the command line; when you want to change one of them later, you
  will open it in an editor.
- **What a compiler does.** A compiler turns the source text of a program, written by people in a language such as
  C, into a program that the processor can run. Programs are built from their source by a short sequence of
  commands, very often `./configure`, `make` and `make install`: the first finds out what the computer has, the
  second compiles, the third copies the result into place. You do not need to write C, only to recognise that
  sequence and to notice when one of its steps stops with an error.

Everything else the book explains when it is first needed: why a temporary compiler is built first, what a cross
compiler and a new root are, what every option of every build command means, what a recipe and a package are, what
the declaration is and how it is applied, how a disk is assembled from it, and how to find what your own hardware
needs.

## The computer it is built for

ConfOS 0.84 is built for 64-bit x86 processors (Intel and AMD) and starts through UEFI firmware. It is built and
first booted in a virtual machine (chapter 10), then, if you wish, written to a disk of a real computer. Computers
that can start only through an old BIOS, 32-bit processors and processors of other kinds are not supported by this
version.

The build needs a host computer with about 30 GB of free disk space and 8 GB of memory (section 2.2).

## Why these packages

A program enters the base of ConfOS only if without it the system could not boot, apply its declaration, build its
own packages, or pass its checks. The 63 packages of version 0.84 are what remains under that rule:

- the kernel, the C library and the boot pieces: linux, linux-headers, glibc, grub, mtools, confos-boot;
- the tools that build packages: binutils, gcc with gmp, mpfr and mpc, make, bash, coreutils, sed, grep, gawk,
  diffutils, findutils, tar, gzip, xz, bzip2, zstd, patch, file, pkgconf, m4, bison, flex, perl, autoconf, automake,
  autoconf-archive, libtool, bc, elfutils, openssl, zlib, ncurses, readline;
- the tools of ConfOS and what they are written with: confpkg, confos, python with libffi and mpdecimal,
  squashfs-tools, e2fsprogs, util-linux;
- what the law stands on and what a person logs in with: apparmor (mandatory access control), nftables with libmnl
  and libnftnl (the packet filter), iproute2, dropbear (the SSH server), sudo, shadow with libxcrypt (accounts and
  passwords), procps-ng;
- data and the downloader of the checks: base-files, iana-etc, tzdata, curl.

Linux From Scratch builds more. ConfOS leaves out documentation and its tools, the test frameworks of the compiler
(tcl, expect, dejagnu), the large editor (vim), the pager `less`, the manual page tools, translations, systemd and
the tools that build it, and optional libraries no package here needs. Each removal was proved by building the
whole system without the program. `BASE.md` in the ConfOS tree gives the reason for every package that stays and
for every program that leaves.

## How the book is written

Commands that you type are shown in boxes:

```
mkdir -p $LFS
```

Type them exactly, one line after another. A line that ends with `\` continues on the next line. Where the book
shows what a command prints, the output follows the command in the same box or in a box of its own, and the text
says so. Words in capitals that you must replace by your own value are explained where they appear (for example
`/dev/sdX`, the name of a disk on your computer).

Inside the running ConfOS, a prompt ending in `$` belongs to an ordinary account and one ending in `#` to root. From
chapter 7 on, many commands run inside the new root; the book writes them after the word `IN`, the name of a small
shell function defined in section 7.3 that enters the new root with a clean environment and runs one command there.

Options of a build command are explained under the box, one by one. Files a package installs are listed at the end
of its page.

## The structure of the book

- **Preface and chapter 1** say what ConfOS is, for whom this book is, how the build goes and what is new in this
  version.
- **Chapters 2 to 4** prepare the host: which Linux will do, the programs it needs, the sources and their
  checksums, the folder of the new system.
- **Chapters 5 to 7** build the temporary tools: a cross compiler and a set of temporary programs on the host, then
  the last temporary tools inside the new root.
- **Chapter 8** builds the system: one page for every one of the 63 packages, each built by the package tool from
  its recipe into a package file and installed from that file.
- **Chapter 9** is the law: the declaration, its lines, how it is checked and applied, how the system refuses what
  no line records, and the line that opens a folder.
- **Chapter 10** makes the disk from a declaration, boots it in a virtual machine, and shows how to make a kernel
  for your own computer and write the disk to it.
- **Chapter 11** ends the build: the system rebuilds every one of its packages itself, in an opened folder, with
  the law in force.
- **The appendices** collect the terms, the dependencies between the packages and the licences.

## Errata

A version of this book describes one release of ConfOS. Corrections of the text and of the recipes of a release are
published together with the release, in its repository: <https://github.com/confos-org/confos>. A problem in the book
or in the system is reported at <https://github.com/confos-org/confos/issues>. A correction of a recipe is a
new release: the old recipe stays what it was, because a line of a declaration names it.

# 1. Introduction

## 1.1 How the build goes

The build has six steps, and each chapter of the book belongs to one of them.

1. **The host prepares** (chapters 2 to 4). You check the programs of the host, fetch the sources and check every
   checksum, and make an empty folder, the new root.
2. **Stage 1, on the host** (chapters 5 and 6). As an ordinary user you build a cross compiler: binutils, gcc, the
   kernel headers and glibc, made for a target with a name of its own, so that nothing compiled with it can
   use a library of the host by mistake. With it you build temporary versions of the basic programs (a shell, the
   file tools, `make`, a second compiler) into the new root.
3. **Stage 2, inside the new root** (chapter 7). As root you enter the new root with `chroot`. From here on no
   program of the host is used. Inside you build the last temporary tools that the packages need: bison, perl,
   Python and a few others.
4. **Stage 3, the packages** (chapter 8). Every program of the system is built from its source by its recipe: the
   package tool `confpkg` runs the recipe's commands, collects the installed files into one package file
   `NAME-VERSION.confpkg` with a passport, and installs the package from that file. The temporary tools are
   replaced one by one by the packages. At the end you have 63 package files, the result of the build.
5. **The disk and the first boot** (chapters 9 and 10). You write a declaration, the text that names what the
   computer has, and the assembler makes a disk from the declaration and the package files and from nothing else.
   The disk boots in a virtual machine; later you may write it to a real computer, with a kernel made for that
   computer.
6. **The system builds itself** (chapter 11). Inside the running ConfOS, with the law in force, every package is
   built again from the same sources and recipes with the system's own tools.

In a line: the host builds a temporary toolchain, the toolchain builds the new root, the new root builds the
packages, the packages and a declaration make the disk, and the running system builds its packages again.

Linux From Scratch ends with a root that you configure by editing its files and then make bootable. ConfOS does not
boot the root you built: that root is only the workshop in which the packages were made. The system that boots is
assembled anew from the packages and the declaration.

## 1.2 What is new in version 0.84

Version 0.84 is a security update. The security advisories that Linux From Scratch publishes for its release 13.1
name programs of the base as affected, and each of them moved to a version or a patch with the fixes:

- linux and linux-headers 7.1.8 -> 7.3.4;
- glibc 2.44 with `glibc-2.44-upstream_fixes-5.patch` instead of `glibc-2.44-upstream_fixes-1.patch` (the version
  stays 2.44);
- openssl 4.0.1 -> 4.0.3;
- python 3.14.7 -> 3.14.10, with the same OpenSSL 4 patch, which applies to it unchanged;
- util-linux 2.42.2 -> 2.42.4;
- zlib 1.3.2 -> 1.4;
- xz 5.8.3 -> 5.8.4;
- patch 2.8 -> 2.8.1.

Two advisories against Python name fixes that its developers made only in Python 3.15: 3.14.10 has some of them,
and the rest stay open in 0.84 (among them control characters in the commands of the `poplib` module, which no
program of the base uses). curl, which the advisories also name, already had every fix in its version 8.23.0 and is
unchanged. ConfOS itself and the Law did not change: base-files and confos are at 0.84 only because they carry the
number of the release, and confpkg stays at 0.82. confos-boot is built again from the same files as 0.82, as 0.84:
the program of its initramfs is linked statically against the C library, so it takes in the corrected glibc
(section 8.65). Stages 1 and 2 build their temporary tools from the new sources as well (chapters 5 to 7). The
recipes of the other 50 packages did not change.

Version 0.83, the one before it, had the same 63 programs as 0.82, in the same versions. One thing changed, in the
packages base-files and confos, both at 0.83 (confpkg and confos-boot stayed at 0.82): **a session may see which
file the programs of `wifi` and `network IFACE dhcp` lines run**, as for every other process: `readlink /proc/PID/exe` and
`sha256sum /proc/PID/exe` work for them too, so the program can be matched with the passport of its package. Their
memory stays closed, and no session may attach to them or signal them (section 9.6).

Version 0.82, before that, changed ConfOS itself, in the packages base-files, confpkg, confos and
confos-boot, all at 0.82:

- **Wireless networks and DHCP.** Two kinds of line: `wifi IFACE FILE SHA256` names the saved wireless networks of
  an interface, and `network IFACE dhcp` asks the network for an address. The boot starts the programs these lines
  need (wpa_supplicant and a DHCP client, which you bring by recipes of your own) under a profile of their own
  that may change the network, which no session can (section 9.6).
- **A service that cannot stay up no longer stops the boot.** The SSH server starts first; such a service is
  reported on the console as `CONFOS SERVICE FAILED NAME` (section 9.7).
- **A failed application leaves nothing behind.** What `confos apply` built before it failed leaves the system
  partition again, and its build logs are kept in `/data/confos/logs/` (section 9.11).
- **`setting locale` reaches every session and service**, not only `/etc/locale.conf`.
- **`confos check` checks every line as `confos apply` does**, including the targets and checksums of `file` lines.

Version 0.81, the one before it, changed one thing: **a recipe of your own is
named with its checksum.** A declaration may bring a program that is not in the base, by a recipe beside the
declaration; the line is now `package NAME VERSION RECIPE SHA256`, where `SHA256` is the checksum of the recipe
file. A line without the checksum, or a recipe whose bytes have another checksum, is refused before anything is
built. So the declaration names the recipe itself, not only its file name, and two computers with the same
declaration build the same recipe (section 9.3). The packages that carry the change are base-files, confpkg and
confos, all at 0.81.

Version 0.80 moved the base to the package versions of Linux From Scratch 13.1: Linux 7.1.8,
glibc 2.44, gcc 16.2.0, binutils 2.47, Python 3.14.7, perl 5.44.0 and OpenSSL 4.0.1 among them. Every program of
those that can execute code was read again for new ways to do it, and the new ways were closed (section 9.12).

## 1.3 Changes of this book

- 29 November 2026: first complete version of the book for ConfOS 0.81.
- 29 November 2026, first check by a build from nothing: 2.2 the host script shows the version of perl; 7.3 how
  the host's shell reads an `IN` line; 7.8 the commands that unmount the folders before the copy; 8.66 the check
  of the packages expands their names inside the new root.
- 29 November 2026, second round of the same check: 10.2 the last line printed by `confos-assemble` names the disk
  without its folder.
- 29 November 2026, third round of the same check: 10.3 a kernel message can break into a line of the boot script;
  11.1 the count of the table leaves its header out, and where the causes of the differences are written.
- 29 November 2026, the book for ConfOS 0.82: 1.2, the pages of base-files, confpkg, confos and confos-boot (8.4,
  8.42, 8.64, 8.65), 9.5 to 9.7 and 9.11 (the lines `wifi` and `network IFACE dhcp`, the reported service, the
  check and the failed application), 10.5 (Wi-Fi), appendices B and C.
- 29 November 2026, publication: the addresses (Errata, 1.4, 11.3); 3.1 and 3.4 the mirror of the sources and the
  one archive as the other two ways to get them.
- 29 November 2026, the book for ConfOS 0.83: 1.2, 1.4 (the mirror and the archive of 0.81 serve 0.83), the pages
  of base-files and confos (8.4, 8.64), 9.6 (what a
  session may read of the programs of `wifi` and `network IFACE dhcp` lines), the release numbers in chapters 9 and
  10, appendices B and C.
- 29 November 2026, the book for ConfOS 0.84: 1.2, 1.4 and 3.4 (the mirror and the archive of 0.84), 3.1 to 3.3
  (the sources and the patches), 5.5, 5.6, 6.10, 6.11 and 7.7 (the temporary tools), the pages of linux-headers,
  base-files, glibc, zlib, xz, openssl, python, patch, util-linux, linux, confos and confos-boot (8.3, 8.4, 8.6,
  8.8, 8.10, 8.36, 8.41, 8.48, 8.51, 8.63 to 8.65), 8.1, 8.42, 9.3, 9.12, 9.14, 10.4 (Linux 7.3.4), the release
  numbers in chapters 9 and 10, appendices A to C.
- 29 November 2026, after the check of 0.84: 1.4 and 11.3 say where the reports of the runs are (they said the
  reports would follow).

## 1.4 Resources

What is distributed with each release, and where this book points to it:

- **The ConfOS tree**: the recipes (`recipes/`), our own files (`files/`), the tools (`tools/`), the scripts of the
  build (`scripts/`), the declarations (`declarations/`), and the files `PROCEDURE.md` (the commands of the build in
  order, without explanations), `FORMAT.md` (the recipe and the package), `INTERFACE.md` (the declaration, the boot,
  the layout of the disk), `EXECUTORS.md` (every program that can execute code, and how it is closed) and `BASE.md`
  (the reason for every package).
- **The archive of the sources**: every source file named by a recipe, as its authors published it, with
  `sources.tsv` (name, version, address, SHA-256, licence).
- **The records of the checks**: the cases written by a separate checking party and the programs that perform them,
  and the reports of complete runs 1 to 6 and of the check of 0.84.

The addresses:

| What | Address |
|------------|--------------------------------------|
| The site | <https://confos.org> |
| The ConfOS tree (the repository) | <https://github.com/confos-org/confos> |
| Reporting a problem | <https://github.com/confos-org/confos/issues> |
| The sources one by one, with `SHA256SUMS` | <https://dl.confos.org/sources/0.84/> |
| All sources in one archive | <https://github.com/confos-org/confos/releases/download/0.84/confos-0.84-sources.tar> |
| The records of the checks | <https://github.com/Yakyman/configuration-as-law>, folders `confos-check-v5` (the cases) and `records-confos-v5` (the reports of the runs) |

The mirror and the archive carry the number of the release that is built from them, 0.84 (section 3.4).

## 1.5 Help

When a step fails, do not go on: a later step built on a failed one fails in a stranger way.

- **Read the end of the log.** The scripts of the stages print a line before and after every package (`== NAME
  start` and `== NAME done` in stages 1 and 2, `== NAME-VERSION: build start` and `== NAME-VERSION: built` in stage
  3); the first error after the last line that says a package started is the cause. `confpkg` writes the log of
  every package next to the package file, as `NAME-VERSION.log`.
- **Check the checksums again.** A source that was not downloaded completely gives errors that look like errors of
  the program. `sha256sum -c` of section 3.4 must say `OK` for every line.
- **Check the host.** The script of section 2.2 prints the versions of the host programs; a program that is too old
  or missing is a common cause of a failure in stage 1.
- **Run the step again.** Stage 1 remembers the packages it finished (section 2.3) and continues with the first one
  that did not finish. Stages 2 and 3 can be run again inside the new root; a package of stage 3 that was already
  installed is left as it is.
- **Compare with the book.** Every command of a package page is the command of its recipe; when the recipe in your
  tree differs from the page, the recipe is what builds the release.

When you ask someone for help, give the version of ConfOS, the host distribution and its version, the chapter and
the page where the step failed, the exact command, and the last thirty lines of the log. A report that a check of
the law can be passed around goes to the records of the checks (section 11.3).

# 2. The host

## 2.1 Which Linux will do

ConfOS is built on a computer that already runs Linux. This book calls that computer and its system *the host*. The
host only compiles: it builds a temporary compiler and a few temporary programs, and from chapter 7 on everything is
built inside the new system with those temporary programs. No program of the host ends up in ConfOS.

Any 64-bit Linux for x86-64 processors can be the host if it has the programs of section 2.2. It may be a system
installed on the computer, a virtual machine, or a system started from a live USB stick. With a live system, put
the build folder (section 2.4) on a real disk, not in the memory of the live system, and keep that disk mounted at
the same place every time you start the live system again.

You work as an ordinary user for chapters 2 to 6 and as root from chapter 7 on: entering the new system needs
`chroot` and `mount`, which only root may use.

The builds recorded in this book were made on one host distribution. Other hosts with the programs of section 2.2
should work in the same way; a build from a live USB stick has not yet been observed.

## 2.2 What the host needs

- A processor of the x86-64 family, at least 30 GB of free disk space and 8 GB of memory. More processor threads
  make the build faster; the times in this book were measured with 12 parallel jobs.
- The programs below, with at least the version given. The minimum versions are those that Linux From Scratch 13.1
  gives for the same commands; older versions have not been tried.

| Program | Minimum version | Note |
|---|---|---|
| bash | 3.2 | `/bin/sh` must be bash (a link to it) |
| binutils | 2.13.1 | not newer than 2.47 |
| bison | 2.7 | `yacc` must run bison |
| coreutils | 8.1 | |
| diffutils | 2.8.1 | |
| findutils | 4.2.31 | |
| gawk | 4.0.1 | `awk` must be gawk |
| gcc, with g++ | 5.4 | not newer than 16.2.0; the C and C++ libraries and headers must be installed |
| grep | 2.5.1a | |
| gzip | 1.3.12 | |
| Linux kernel | 5.10 | with UNIX 98 pseudo terminals (`CONFIG_UNIX98_PTYS`) |
| m4 | 1.4.10 | |
| make | 4.0 | |
| patch | 2.5.4 | |
| perl | 5.8.8 | |
| python3 | 3.4 | |
| sed | 4.1.5 | |
| tar | 1.22 | |
| texinfo | 5.0 | |
| xz | 5.0.0 | |

- To boot the result in a virtual machine (chapter 10): QEMU with KVM, and the UEFI firmware for it (OVMF).

This script prints what the host has. Save it anywhere and run it with `bash`:

```
#!/bin/bash
# Print the versions of the host programs that the build of ConfOS uses.
export LC_ALL=C PATH=/usr/bin:/bin
for p in bash ld bison chown diff find gawk gcc g++ grep gzip m4 make patch perl python3 sed tar makeinfo xz; do
  if command -v $p > /dev/null; then
    printf '%-10s %s\n' "$p" "$($p --version 2>&1 | grep -m1 .)"
  else
    printf '%-10s MISSING\n' "$p"
  fi
done
printf '%-10s %s\n' kernel "$(uname -r)"
printf '%-10s %s\n' /bin/sh "$(readlink -f /bin/sh)"
printf '%-10s %s\n' awk "$(readlink -f "$(command -v awk)")"
printf '%-10s %s\n' yacc "$(yacc --version 2>&1 | head -n1)"
printf 'int main(){}\n' > /tmp/confos-cc-test.cpp
if g++ -o /tmp/confos-cc-test /tmp/confos-cc-test.cpp; then echo "g++ compiles: yes"; else echo "g++ compiles: NO"; fi
rm -f /tmp/confos-cc-test /tmp/confos-cc-test.cpp
```

Every line must name a program (none `MISSING`) with at least the version of the table; `/bin/sh` must end in
`bash`, `awk` in `gawk`, `yacc` must print a bison version, and the last line must say `yes`. The script prints the
first line of each answer that is not empty: `perl --version` starts with an empty line and names its version on
the next one (`This is perl 5, version 40, subversion 1 (v5.40.1)` means 5.40.1).

## 2.3 Building in sessions

The build does not have to happen in one sitting. Each stage remembers what it has finished:

- Stage 1 (chapters 5 and 6) leaves an empty file for every finished step in the folder `stamps` next to the new
  root (`$LFS/../stamps`). Run the stage again after a stop: finished steps are skipped and the unfinished one starts
  from a fresh copy of its source.
- Stage 2 (chapter 7) does the same with `/var/lib/bootstrap-stamps` inside the new root.
- Stage 3 (chapter 8) does not build a package again when the folder of packages already holds one built from the
  same recipe, and does not install it again when the same package is installed already. It can also start at a
  given package: `stage3-packages.sh NAME`.

After the host was restarted, enter the new root again with the mounts of section 7.2; they do not survive a
restart. Set the variables of section 2.4 again in every new shell.

## 2.4 The folder for the new system

The new system is built in an empty folder. No partition and no file system are made for it here: the disk of
ConfOS is made at the end, from a declaration and the packages it names (chapter 10), and until then the new system
is only a folder.

Choose four names and set them in every shell you use for the build. The values below are examples:

```
export CONFOS=$HOME/confos              # the ConfOS tree: recipes/, scripts/, tools/, files/, declarations/
export SRC=$HOME/confos-sources         # the sources (chapter 3)
export LFS=$HOME/confos-build/root      # the new root: an empty folder on a disk with 30 GB free
export JOBS=$(nproc)                    # how many compile jobs run at once
```

`LFS` is the name Linux From Scratch gives to the new root, and the scripts of ConfOS use it too. Stage 1 also
writes two folders next to the new root, `$LFS/../stamps` and `$LFS/../tmpbuild` (the folders where sources are
unpacked and compiled), so the folder that contains `$LFS` must be writable by the user who runs stage 1. With the
example values that folder is `$HOME/confos-build`:

```
mkdir -p $LFS
```

The scripts set the file creation mask themselves (`umask 022`): new files are writable only by their owner and
readable by everyone, which is what the files of a system need.

# 3. Sources

## 3.1 Introduction

ConfOS is built from the source text of every program. There is no binary of anyone else in it. The sources come
from their authors; the checksum (SHA-256) of each file is part of the ConfOS tree, and a recipe names its source by
file name and checksum together. So the checksum is the identity of a source: a file with another checksum is
another source, and no build uses it.

You fetch each file from its author, as Linux From Scratch does; the same files are also kept on a mirror of ConfOS
and in one archive (section 3.4). Either way, every file is checked against its checksum before the build starts.

All the sources together are about 528 MiB.

## 3.2 All packages

`sources.tsv` in the ConfOS tree lists every source file: the program, its version, where it comes from, its
SHA-256, its licence, and how its checksum was verified when it entered ConfOS. The table below is that file without
the checksums and the URLs.

| Source file | Program | Version | Size | Licence |
|-----------------|---------|------|-----|-------------|
| `linux-7.3.4.tar.xz` | linux | 7.3.4 | 154.9 MiB | GPL-2.0-only |
| `iana-etc-20260805.tar.gz` | iana-etc | 20260805 | 596 KiB | MIT (data: public) |
| `glibc-2.44.tar.xz` | glibc | 2.44 | 19.7 MiB | LGPL-2.1-or-later |
| `glibc-fhs-1.patch` | glibc-fhs-1 | (patch) | 3 KiB | same as the patched package |
| `glibc-2.44-upstream_fixes-5.patch` | glibc-2.44-upstream_fixes-5 | (patch) | 440 KiB | same as the patched package |
| `tzdata2026c.tar.gz` | tzdata | 2026c | 465 KiB | public domain |
| `zlib-1.4.tar.gz` | zlib | 1.4 | 1.4 MiB | Zlib |
| `bzip2-1.0.8.tar.gz` | bzip2 | 1.0.8 | 791 KiB | bzip2-1.0.6 |
| `xz-5.8.4.tar.xz` | xz | 5.8.4 | 1.5 MiB | 0BSD (parts GPL) |
| `zstd-1.5.7.tar.gz` | zstd | 1.5.7 | 2.3 MiB | BSD-3-Clause OR GPL-2.0-only |
| `file-5.48.tar.gz` | file | 5.48 | 2.6 MiB | BSD-2-Clause |
| `ncurses-6.6.tar.gz` | ncurses | 6.6 | 3.6 MiB | X11 (MIT-style) |
| `readline-8.3.tar.gz` | readline | 8.3 | 3.3 MiB | GPL-3.0-or-later |
| `m4-1.4.21.tar.xz` | m4 | 1.4.21 | 2.0 MiB | GPL-3.0-or-later |
| `bc-7.0.3.tar.xz` | bc | 7.0.3 | 464 KiB | BSD-2-Clause |
| `flex-2.6.4.tar.gz` | flex | 2.6.4 | 1.4 MiB | BSD-2-Clause |
| `pkgconf-3.0.5.tar.xz` | pkgconf | 3.0.5 | 417 KiB | ISC |
| `binutils-2.47.tar.xz` | binutils | 2.47 | 27.7 MiB | GPL-3.0-or-later |

The table continues:

| Source file | Program | Version | Size | Licence |
|-----------------|---------|------|-----|-------------|
| `gmp-6.3.0.tar.xz` | gmp | 6.3.0 | 2.0 MiB | LGPL-3.0-or-later / GPL-2.0-or-later |
| `mpfr-4.2.2.tar.xz` | mpfr | 4.2.2 | 1.4 MiB | LGPL-3.0-or-later |
| `mpc-1.4.1.tar.xz` | mpc | 1.4.1 | 520 KiB | LGPL-3.0-or-later |
| `libxcrypt-4.5.2.tar.xz` | libxcrypt | 4.5.2 | 654 KiB | LGPL-2.1-or-later |
| `shadow-4.20.2.tar.xz` | shadow | 4.20.2 | 2.2 MiB | BSD-3-Clause |
| `gcc-16.2.0.tar.xz` | gcc | 16.2.0 | 102.2 MiB | GPL-3.0-or-later with GCC Runtime Library Exception |
| `sed-4.10.tar.xz` | sed | 4.10 | 1.7 MiB | GPL-3.0-or-later |
| `bison-3.8.2.tar.xz` | bison | 3.8.2 | 2.7 MiB | GPL-3.0-or-later |
| `grep-3.12.tar.xz` | grep | 3.12 | 1.8 MiB | GPL-3.0-or-later |
| `bash-5.3.tar.gz` | bash | 5.3 | 10.8 MiB | GPL-3.0-or-later |
| `libtool-2.6.2.tar.xz` | libtool | 2.6.2 | 1.0 MiB | GPL-2.0-or-later |
| `perl-5.44.0.tar.xz` | perl | 5.44.0 | 14.2 MiB | Artistic-1.0-Perl OR GPL-1.0-or-later |
| `autoconf-2.73.tar.xz` | autoconf | 2.73 | 1.4 MiB | GPL-3.0-or-later |
| `automake-1.18.1.tar.xz` | automake | 1.18.1 | 1.6 MiB | GPL-2.0-or-later |
| `autoconf-archive-2026.11.11.tar.xz` | autoconf-archive | 2026.11.11 | 672 KiB | GPL-3.0-or-later with Autoconf exception |
| `openssl-4.0.3.tar.gz` | openssl | 4.0.3 | 52.7 MiB | Apache-2.0 |
| `curl-8.23.0.tar.xz` | curl | 8.23.0 | 2.9 MiB | curl (MIT-style) |
| `elfutils-0.195.tar.bz2` | elfutils | 0.195 | 11.5 MiB | GPL-3.0-or-later / LGPL-3.0-or-later |
| `libffi-3.8.0.tar.gz` | libffi | 3.8.0 | 1.5 MiB | MIT |
| `mpdecimal-4.0.1.tar.gz` | mpdecimal | 4.0.1 | 309 KiB | BSD-2-Clause |

The table continues:

| Source file | Program | Version | Size | Licence |
|-----------------|---------|------|-----|-------------|
| `Python-3.14.10.tar.xz` | Python | 3.14.10 | 23.1 MiB | PSF-2.0 |
| `Python-3.14.7-openssl_4-1.patch` | Python-3.14.7-openssl_4-1 | (patch) | 38 KiB | same as the patched package |
| `coreutils-9.11.tar.xz` | coreutils | 9.11 | 6.3 MiB | GPL-3.0-or-later |
| `diffutils-3.12.tar.xz` | diffutils | 3.12 | 1.8 MiB | GPL-3.0-or-later |
| `gawk-5.4.1.tar.xz` | gawk | 5.4.1 | 3.7 MiB | GPL-3.0-or-later |
| `findutils-4.11.0.tar.xz` | findutils | 4.11.0 | 2.3 MiB | GPL-3.0-or-later |
| `gzip-1.14.tar.xz` | gzip | 1.14 | 865 KiB | GPL-3.0-or-later |
| `make-4.4.1.tar.gz` | make | 4.4.1 | 2.2 MiB | GPL-3.0-or-later |
| `patch-2.8.1.tar.xz` | patch | 2.8.1 | 918 KiB | GPL-3.0-or-later |
| `tar-1.35.tar.xz` | tar | 1.35 | 2.2 MiB | GPL-3.0-or-later |
| `procps-ng-4.0.7.tar.xz` | procps-ng | 4.0.7 | 1.5 MiB | GPL-2.0-or-later / LGPL-2.1-or-later |
| `util-linux-2.42.4.tar.xz` | util-linux | 2.42.4 | 10.2 MiB | GPL-2.0-or-later (parts LGPL/BSD) |
| `e2fsprogs-1.47.4.tar.gz` | e2fsprogs | 1.47.4 | 9.6 MiB | GPL-2.0 (libraries LGPL-2.0/BSD/MIT) |
| `libmnl-1.0.5.tar.bz2` | libmnl | 1.0.5 | 307 KiB | LGPL-2.1-or-later |
| `iproute2-7.1.0.tar.xz` | iproute2 | 7.1.0 | 942 KiB | GPL-2.0-or-later |
| `libnftnl-1.3.2.tar.xz` | libnftnl | 1.3.2 | 341 KiB | GPL-2.0-or-later |
| `nftables-1.1.7.tar.xz` | nftables | 1.1.7 | 1.0 MiB | GPL-2.0-or-later |
| `dropbear-2026.94.tar.bz2` | dropbear | 2026.94 | 2.3 MiB | MIT |
| `sudo-1.9.17p2.tar.gz` | sudo | 1.9.17p2 | 5.2 MiB | ISC |
| `apparmor-v4.1.8.tar.gz` | apparmor | 4.1.8 | 6.8 MiB | GPL-2.0 (libapparmor LGPL-2.1) |
| `squashfs-tools-4.7.5.tar.gz` | squashfs-tools | 4.7.5 | 403 KiB | GPL-2.0-or-later |
| `mtools-4.0.50.tar.bz2` | mtools | 4.0.50 | 455 KiB | GPL-3.0-or-later |
| `grub-2.14.tar.xz` | grub | 2.14 | 7.4 MiB | GPL-3.0-or-later |
| `tzdata2026f.tar.gz` | tzdata | 2026f | 472 KiB | public domain |
| `iana-etc-20261119.tar.gz` | iana-etc | 20261119 | 597 KiB | MIT (data: public) |

Two rows are not used by the build of this book: `tzdata2026f.tar.gz` and `iana-etc-20261119.tar.gz` are newer data that the ConfOS tree uses to show how an installed system is updated (book 2). The 63 packages of chapter 8 use the other files.

The four packages of ConfOS itself (base-files, confpkg, confos, confos-boot) have no file in this list: their
sources are folders of the ConfOS tree (`files/`, `tools/`), named in the recipe with the checksum of the folder
(section 8.1).

## 3.3 Patches

Three of the source files are patches, changes to the source of a program made by people who build it:

`glibc-fhs-1.patch`
:   Makes the C library keep a few of its run-time files in the folders the Filesystem Hierarchy Standard names.
    It comes from Linux From Scratch.

`glibc-2.44-upstream_fixes-5.patch`
:   Changes that the authors of the C library made on the stable branch of 2.44 after its release, collected by
    Linux From Scratch; among them are fixes of security faults. It comes from the development version of Linux
    From Scratch; release 13.1 has the earlier collection `glibc-2.44-upstream_fixes-1.patch`.

`Python-3.14.7-openssl_4-1.patch`
:   Lets Python build against OpenSSL 4. It is the same file as in Linux From Scratch 13.1, which made it for
    Python 3.14.7; it applies unchanged to Python 3.14.10, the version of ConfOS 0.84.

The changes ConfOS makes to programs so that they refuse code that the declaration does not record are not patch
files. They are made by `files/guards/guard.py` of the ConfOS tree, which a recipe runs on the unpacked source; each
package page says what the guard of that program changes, and the chapter on the Law explains why.

## 3.4 Fetching and checking

There are three ways to get the sources. They give the same files; use one.

To fetch every file from its author (the addresses are in `sources.urls`, one per line):

```
mkdir -p $SRC
cd $SRC
while read -r url; do curl -fLO "$url"; done < $CONFOS/sources.urls
```

If an author's site does not answer, or no longer has the file, fetch the same files one by one from the mirror of
ConfOS, which keeps them under the same names with a file `SHA256SUMS`:

```
mkdir -p $SRC
cd $SRC
while read -r url; do curl -fLO "https://dl.confos.org/sources/0.84/${url##*/}"; done < $CONFOS/sources.urls
```

`${url##*/}` is the last part of the address, the file name. Or fetch all of them in one archive and unpack it;
the files are at the top of the archive, together with `SHA256SUMS`:

```
mkdir -p $SRC
cd $SRC
curl -fLO https://github.com/confos-org/confos/releases/download/0.84/confos-0.84-sources.tar
tar -xf confos-0.84-sources.tar
rm confos-0.84-sources.tar
```

To check every file, whichever way it came:

```
cd $SRC
awk -F'\t' 'NR>1 {print $4 "  " gensub(/.*\//, "", 1, $3)}' $CONFOS/sources.tsv | sha256sum -c
```

`awk` prints, for every row of `sources.tsv` but the first, the checksum and the file name (the last part of the
URL); `sha256sum -c` computes the checksum of each file and compares. Every line must end in `OK`. A line that ends
in `FAILED` names a file that differs from the one ConfOS was built from: fetch it again; if it still fails, the
copy at the author's site has changed, and the build must not go on with it.

# 4. Final preparations

## 4.1 A minimal layout in the new root

The first thing stage 1 does is to give the empty folder the beginning of a system layout:

```
mkdir -pv $LFS/{etc,var} $LFS/usr/{bin,lib,sbin} $LFS/lib64 $LFS/tools
for i in bin lib sbin; do [ -L $LFS/$i ] || ln -sv usr/$i $LFS/$i; done
```

`/usr/bin`, `/usr/lib` and `/usr/sbin` are the real folders; `/bin`, `/lib` and `/sbin` are links to them, so a
program finds a file under either name. ConfOS keeps this merged layout everywhere: the package tool moves any file
a program installs into `/bin`, `/sbin` or `/lib` to the folder under `/usr` (section 8.1). `/lib64` holds the link
to the dynamic loader that x86-64 programs ask for. `/tools` receives the cross compiler; it is removed at the end of
chapter 7.

## 4.2 The user who builds stage 1

Stage 1 runs as an ordinary user who can write to `$LFS` and to the folder that contains it; no special account is
needed. It must not run as root: a mistake in a command run as root can damage the host, and the cross compiler does
not need any privilege.

## 4.3 The environment

The environment of the shell decides which programs and options a build uses. Stage 1 therefore sets its own:

```
export LFS LC_ALL=POSIX LFS_TGT=x86_64-lfs-linux-gnu
export PATH=$LFS/tools/bin:/usr/bin CONFIG_SITE=$LFS/usr/share/config.site MAKEFLAGS=-j$JOBS
unset CFLAGS CXXFLAGS LDFLAGS CPPFLAGS
```

`LC_ALL=POSIX`
:   Messages and sorting in the plain C locale, the same on every host.

`LFS_TGT=x86_64-lfs-linux-gnu`
:   The name of the system the cross compiler builds for. It differs from the name of the host's own system, so
    the build tools treat the new system as another machine and do not mix in files of the host.

`PATH=$LFS/tools/bin:/usr/bin`
:   The programs of the cross compiler are found first, as soon as they are installed; then the host's programs.

`CONFIG_SITE=$LFS/usr/share/config.site`
:   A file of answers that every `configure` script reads before it starts (section 6.2 writes it).

`MAKEFLAGS=-j$JOBS`
:   `make` runs that many jobs at once.

`unset CFLAGS CXXFLAGS LDFLAGS CPPFLAGS`
:   Compiler options of the host's environment would change every build; they are removed.

## 4.4 The unit of time

The time of a build depends on the computer. The book gives it in a unit of its own, **BU**: the time that the
package tool takes to build the binutils package in stage 3 (page 8.19). On the computer of the recorded builds
(16 threads, 12 parallel jobs) one BU is 40 seconds. To know how long a package will take on your computer, note
how long binutils took in stage 3 and multiply. `confpkg` prints the time of every package at the end of its log:
`confpkg: wrote /packages/NAME-VERSION.confpkg ... in N s total`.

The time of the whole build on the same computer (release 0.84, built from nothing on 29 November 2026, while
another build ran on the same computer): stage 1 took 18 minutes 43 seconds, stage 2 2 minutes 44 seconds; the 63
packages of stage 3 together take about 29 minutes (the sum of the times `confpkg` printed for them); the disk
takes less than a minute.

## 4.5 Tests

Many packages come with test suites. This book does not run them: the frameworks several of them need (tcl, expect,
dejagnu) are not part of ConfOS, which keeps only what the system needs to boot, apply its declaration, build its
own packages and pass its checks. What is checked instead: the checksum of every source before it is used; the
passport of every package, which lists every file with its checksum; the boot of the finished system; the checks of
the Law; and the rebuild of every package inside the finished system (chapter 11).

# 5. The cross compiler

## 5.1 Introduction: how the toolchain is built

A compiler produces programs for the system it was built for, and links them against the libraries it finds. If
the host's compiler built the new system directly, every program would be linked against the host's C library and
would carry assumptions about the host. To avoid this, stage 1 first builds a *cross compiler*: a compiler and its
binary tools (assembler, linker) that run on the host but produce programs for another system, named
`x86_64-lfs-linux-gnu` (section 4.3), whose root is `$LFS`. The cross compiler is installed in `$LFS/tools`. It knows
nothing of the host's headers and libraries: it looks for them only under `$LFS` (its *sysroot*).

The order follows from what each piece needs:

1. binutils (assembler and linker for the new system);
2. gcc, a first, reduced build that can compile the C library but not yet full programs;
3. the headers of the Linux kernel, which describe the interface the C library calls;
4. the C library glibc, compiled by the reduced gcc and installed into `$LFS`;
5. libstdc++, the C++ library, which needs the C library.

After these, the cross compiler can build real programs for the new system (chapter 6).

From the host, only its compiler, its shell and its basic tools are used, to build the cross compiler and nothing
more. What ends up in `$LFS` is compiled by the cross compiler against the libraries in `$LFS`.

## 5.2 General instructions

Stage 1 is one script that runs every step of chapters 4, 5 and 6 in order:

```
$CONFOS/scripts/stage1-cross.sh $LFS $SRC $JOBS
```

It is the record of every command of these chapters; the pages below show the same commands and what they mean.
For each step the script:

1. skips the step when its stamp exists (section 2.3);
2. makes an empty folder `$LFS/../tmpbuild/NAME`, unpacks the source archive there and enters the folder it
   contains;
3. runs the commands of the step;
4. leaves that folder, removes it, and writes the stamp.

Every step ends with a line `== NAME done TIME`; the stage ends with `== stage 1 complete`. If a step fails, the
script stops with the error of the failing command; correct the cause and run the script again.

Several packages are built in a separate folder `build` inside their source (`mkdir -v build; cd build`, then
`../configure`). Their authors ask for this; it also keeps the source as it was.

Two `configure` options appear in almost every step:

`--host=$LFS_TGT`
:   The programs being built will run on the new system, not on the host.

`--build=$(.../config.guess)`
:   The name of the system doing the build, as the source's own script `config.guess` works it out. Together with
    `--host` it tells `configure` that this is a cross build, so it does not try to run what it compiles.

## 5.3 binutils-2.47, pass 1

```
mkdir -v build; cd build
../configure --prefix=$LFS/tools --with-sysroot=$LFS --target=$LFS_TGT --disable-nls \
  --enable-gprofng=no --disable-werror --enable-new-dtags --enable-default-hash-style=gnu
make; make install
```

`--prefix=$LFS/tools`
:   Install into the folder of the cross compiler.

`--with-sysroot=$LFS`
:   The linker looks for libraries of the new system under `$LFS`, never under the host's `/usr/lib`.

`--target=$LFS_TGT`
:   Produce code for the new system. Because the target differs from the host, the programs are installed with the
    target name as prefix: `x86_64-lfs-linux-gnu-ld`, `x86_64-lfs-linux-gnu-as`.

`--disable-nls`
:   No translated messages; ConfOS builds every package without them.

`--enable-gprofng=no`
:   Do not build gprofng, a profiler that is not needed.

`--disable-werror`
:   Warnings of the host's compiler do not stop the build.

`--enable-new-dtags`
:   The linker records a library search path as `RUNPATH` rather than the older `RPATH`.

`--enable-default-hash-style=gnu`
:   Programs get only the GNU hash table for looking up symbols, which the loader of the new system uses.

## 5.4 gcc-16.2.0, pass 1

```
tar -xf $SRC/mpfr-4.2.2.tar.xz; mv -v mpfr-4.2.2 mpfr
tar -xf $SRC/gmp-6.3.0.tar.xz; mv -v gmp-6.3.0 gmp
tar -xf $SRC/mpc-1.4.1.tar.xz; mv -v mpc-1.4.1 mpc
sed -e '/m64=/s/lib64/lib/' -i.orig gcc/config/i386/t-linux64
mkdir -v build; cd build
../configure --target=$LFS_TGT --prefix=$LFS/tools --with-glibc-version=2.44 --with-sysroot=$LFS \
  --with-newlib --without-headers --enable-default-pie --enable-default-ssp --disable-fixincludes --disable-nls \
  --disable-shared --disable-multilib --disable-threads --disable-libatomic --disable-libgomp \
  --disable-libquadmath --disable-libssp --disable-libvtv --disable-libstdcxx --enable-languages=c,c++
make; make install
cat ../gcc/{limitx,glimits,limity}.h > \
  $($LFS_TGT-gcc -print-file-name=include)/limits.h
```

The three libraries gmp, mpfr and mpc do arithmetic that gcc needs while it compiles. Unpacked inside the gcc source
under these names, they are built together with gcc, so the host does not need them.

The `sed` command makes gcc put 64-bit libraries in `lib`, not `lib64`, which matches the merged layout of
section 4.1.

`--with-glibc-version=2.44`
:   The version of the C library that will be used, so gcc can enable what that version supports before the
    library exists.

`--with-newlib`, `--without-headers`
:   There is no C library yet. These options build only what can be built without one.

`--enable-default-pie`, `--enable-default-ssp`
:   Programs are position-independent and use stack protection by default, as with the final compiler.

`--disable-fixincludes`
:   Do not make "corrected" copies of the host's header files.

`--disable-shared`, `--disable-threads`
:   Build the internal library of gcc statically and without thread support; both would need the C library.

`--disable-multilib`
:   Only 64-bit code; no 32-bit libraries.

`--disable-libatomic`, `--disable-libgomp`, `--disable-libquadmath`, `--disable-libssp`, `--disable-libvtv`, `--disable-libstdcxx`
:   Libraries of gcc that cannot be built without a C library and are not needed for the next steps. libstdc++ is
    built in section 5.7.

`--enable-languages=c,c++`
:   Only the C and C++ compilers.

The last command writes a complete `limits.h` into gcc's own header folder. gcc makes a complete one only when it
finds the C library's headers at build time, which this first build did not have.

## 5.5 linux-7.3.4 API headers

```
make mrproper; make headers
find usr/include -type f ! -name '*.h' -delete
cp -rv usr/include $LFS/usr
```

`make mrproper` removes every file that a build could have left in the kernel source. `make headers` prepares the
headers that describe the interface of the kernel to programs (system calls, structures, constants); `find` removes
the other files that this leaves in `usr/include`, and `cp` installs the headers into `$LFS/usr/include`.

## 5.6 glibc-2.44

```
ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64
ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64/ld-lsb-x86-64.so.3
patch -Np1 -i $SRC/glibc-fhs-1.patch
patch -Np1 -i $SRC/glibc-2.44-upstream_fixes-5.patch
mkdir -v build; cd build
echo "rootsbindir=/usr/sbin" > configparms
../configure --prefix=/usr --host=$LFS_TGT --build=$(../scripts/config.guess) --disable-nscd \
  libc_cv_slibdir=/usr/lib --enable-kernel=5.10
make; make DESTDIR=$LFS install
sed '/RTLDLIST=/s@/usr@@g' -i $LFS/usr/bin/ldd
echo 'int main(){}' | $LFS_TGT-gcc -x c - -v -Wl,--verbose &> dummy.log
$LFS_TGT-readelf -l a.out | grep ': /lib'
```

The two links put the dynamic loader where x86-64 programs ask for it (`/lib64/ld-linux-x86-64.so.2`), and under a
second name that some programs built for other systems ask for. The two patches are those of section 3.3.

`rootsbindir=/usr/sbin`
:   Programs for the administrator go to `/usr/sbin`.

`--prefix=/usr`, `make DESTDIR=$LFS install`
:   The library is built for the place `/usr` of the new system and installed under `$LFS`.

`--disable-nscd`
:   Leave out nscd, the daemon that caches answers about names and accounts; ConfOS has no use for it.

`libc_cv_slibdir=/usr/lib`
:   The libraries go to `/usr/lib`, not `/lib64`.

`--enable-kernel=5.10`
:   The oldest kernel the library supports; code for older kernels is left out.

The `sed` command corrects a path in the `ldd` script. The last two commands test the new toolchain: they compile an
empty program with the cross compiler and print the loader the program asks for. The output must be:

```
      [Requesting program interpreter: /lib64/ld-linux-x86-64.so.2]
```

If it is not, or the compiler failed, something in sections 5.3 to 5.6 went wrong: do not go on.

## 5.7 libstdc++ from gcc-16.2.0

```
mkdir -v build; cd build
../libstdc++-v3/configure --host=$LFS_TGT --build=$(../config.guess) CXX=$LFS_TGT-gcc --prefix=/usr \
  --disable-multilib --disable-nls --disable-libstdcxx-pch \
  --with-gxx-include-dir=/tools/$LFS_TGT/include/c++/16.2.0
make; make DESTDIR=$LFS install
rm -v $LFS/usr/lib/lib{stdc++{,exp,fs},supc++}.la
```

The C++ library is built from the gcc source on its own, now that the C library exists.

`CXX=$LFS_TGT-gcc`
:   Compile with the cross compiler.

`--disable-libstdcxx-pch`
:   No precompiled headers; they take space and are not needed.

`--with-gxx-include-dir=...`
:   Where the cross compiler looks for the C++ headers.

The `rm` command removes libtool archives (`.la` files), which would only cause trouble when linking later.

# 6. Temporary tools, cross-compiled

## 6.1 Introduction

With the cross compiler, stage 1 now builds the programs that the new system needs to build itself: a shell, the
basic file tools, the tools that configure and build packages, and a compiler that runs on the new system. They are
installed into `$LFS` with `make DESTDIR=$LFS install`. They are temporary: every one of them is built again in
chapter 8, as a package, by the system's own tools, and the package replaces it.

Most steps are short, and the script uses a helper for the common case:

```
std() { ./configure --prefix=/usr --host=$LFS_TGT --build=$(build-aux/config.guess) "$@"; make; make DESTDIR=$LFS install; }
```

`std` runs `configure` with the two cross-build options of section 5.2 and any further options given to it, then
builds and installs into `$LFS`.

## 6.2 m4-1.4.21

```
cat > $LFS/usr/share/config.site << EOF
ac_cv_func_posix_spawn_file_actions_addchdir=yes
ac_cv_func_posix_spawn_file_actions_addfchdir=yes
EOF
std
```

The macro processor. The two answers in `config.site` tell `configure` that the C library has these two functions:
in a cross build `configure` cannot run a test program to find out. Every later `configure` of stage 1 reads the
same file (section 4.3).

## 6.3 ncurses-6.6

```
mkdir build
pushd build
  ../configure --prefix=$LFS/tools AWK=gawk
  make -C include; make -C progs tic
  install progs/tic $LFS/tools/bin
popd
./configure --prefix=/usr --host=$LFS_TGT --build=$(./config.guess) --mandir=/usr/share/man \
  --with-manpage-format=normal --with-shared --without-normal --with-cxx-shared --without-debug \
  --without-ada --disable-stripping AWK=gawk
make; make DESTDIR=$LFS install
ln -sfv libncursesw.so $LFS/usr/lib/libncurses.so
sed -e 's/^#if.*XOPEN.*$/#if 1/' -i $LFS/usr/include/curses.h
```

The terminal library. The first block builds `tic`, the compiler of terminal descriptions, for the host, because
the installation runs it.

`--mandir=/usr/share/man`, `--with-manpage-format=normal`
:   Where manual pages would go, and uncompressed (the package tool removes them later).

`--with-shared`, `--without-normal`, `--with-cxx-shared`
:   Build shared libraries, no static ones, including the C++ binding.

`--without-debug`, `--without-ada`
:   No debugging libraries, no Ada binding.

`--disable-stripping`
:   Do not strip with the host's `strip`, which does not know the new system's files.

`AWK=gawk`
:   Use gawk.

The link lets programs that ask for `libncurses` get the wide-character library `libncursesw`; the `sed` command
makes the header always declare the wide-character functions.

## 6.4 bash-5.3

```
./configure --prefix=/usr --build=$(sh support/config.guess) --host=$LFS_TGT --without-bash-malloc
make; make DESTDIR=$LFS install
ln -sfv bash $LFS/bin/sh
```

The shell. `--without-bash-malloc` uses the memory allocator of the C library instead of bash's own. `/bin/sh` is
bash.

## 6.5 coreutils-9.11

```
std --enable-install-program=hostname
mv -v $LFS/usr/bin/chroot $LFS/usr/sbin
```

The basic file tools. `hostname` is installed too (it is not by default). `chroot` belongs with the administrator's
programs in `/usr/sbin`.

## 6.6 diffutils-3.12

```
./configure --prefix=/usr --host=$LFS_TGT gl_cv_func_strcasecmp_works=yes --build=$(./build-aux/config.guess)
make; make DESTDIR=$LFS install
```

`gl_cv_func_strcasecmp_works=yes` answers a question `configure` cannot test in a cross build.

## 6.7 file-5.48

```
mkdir build
pushd build
  ../configure --disable-bzlib --disable-libseccomp --disable-xzlib --disable-zlib
  make
popd
./configure --prefix=/usr --host=$LFS_TGT --build=$(./config.guess)
make FILE_COMPILE=$(pwd)/build/src/file
make DESTDIR=$LFS install
rm -v $LFS/usr/lib/libmagic.la
```

`file` needs a copy of itself of the same version to compile its database of file kinds. The first block builds that
copy for the host, without optional libraries; `FILE_COMPILE` tells the cross build to use it.

## 6.8 findutils-4.11.0

```
std --localstatedir=/var/lib/locate
```

`--localstatedir` names the folder of the database of `locate`.

## 6.9 gawk-5.4.1

```
sed -i 's/extras//' Makefile.in; std
```

The `sed` command removes the folder `extras` from the installation; it holds nothing the system needs.

## 6.10 grep, gzip, make, patch, sed and tar

```
./configure --prefix=/usr --host=$LFS_TGT --build=$(./build-aux/config.guess); make; make DESTDIR=$LFS install   # grep-3.12
./configure --prefix=/usr --host=$LFS_TGT; make; make DESTDIR=$LFS install                                        # gzip-1.14
std                                                                                                              # make-4.4.1
std                                                                                                              # patch-2.8.1
./configure --prefix=/usr --host=$LFS_TGT --build=$(./build-aux/config.guess); make; make DESTDIR=$LFS install   # sed-4.10
std                                                                                                              # tar-1.35
```

Six packages that need nothing but the cross-build options. gzip is given only `--host`; its `configure` works out
the build system by itself.

## 6.11 xz-5.8.4

```
std --disable-static --docdir=/usr/share/doc/xz-5.8.4
rm -v $LFS/usr/lib/liblzma.la
```

No static library; the documentation folder carries the version.

## 6.12 binutils-2.47, pass 2

```
sed '6031s/$add_dir//' -i ltmain.sh
mkdir -v build; cd build
../configure --prefix=/usr --build=$(../config.guess) --host=$LFS_TGT --disable-nls --enable-shared \
  --enable-gprofng=no --disable-werror --enable-64-bit-bfd --enable-new-dtags --enable-default-hash-style=gnu
make; make DESTDIR=$LFS install
rm -v $LFS/usr/lib/lib{bfd,ctf,ctf-nobfd,opcodes,sframe}.{a,la}
```

Now binutils is built to run on the new system. The `sed` command stops libtool from adding the host's library
folders when it links. `--enable-shared` builds the libraries of binutils as shared libraries;
`--enable-64-bit-bfd` gives them 64-bit support. The `rm` command removes their static and libtool files.

## 6.13 gcc-16.2.0, pass 2

```
tar -xf $SRC/mpfr-4.2.2.tar.xz; mv -v mpfr-4.2.2 mpfr
tar -xf $SRC/gmp-6.3.0.tar.xz; mv -v gmp-6.3.0 gmp
tar -xf $SRC/mpc-1.4.1.tar.xz; mv -v mpc-1.4.1 mpc
sed -e '/m64=/s/lib64/lib/' -i.orig gcc/config/i386/t-linux64
mkdir -v build; cd build
../configure --build=$(../config.guess) --host=$LFS_TGT --target=$LFS_TGT --prefix=/usr \
  --with-build-sysroot=$LFS --enable-default-pie --enable-default-ssp --disable-fixincludes --disable-nls \
  --disable-multilib --disable-libatomic --disable-libgomp --disable-libquadmath --disable-libsanitizer \
  --disable-libssp --disable-libvtv --enable-languages=c,c++ CXX_FOR_TARGET="$LFS_TGT-gcc -nostdinc++" \
  LDFLAGS_FOR_TARGET=-L$PWD/$LFS_TGT/libgcc target_configargs=gcc_cv_target_thread_file=posix
make; make DESTDIR=$LFS install
ln -sfv gcc $LFS/usr/bin/cc
```

A compiler that runs on the new system and produces programs for it (`--host` and `--target` are both the new
system).

`--with-build-sysroot=$LFS`
:   While gcc is being built, the headers and libraries of the new system are under `$LFS`; the finished compiler
    looks for them in `/`.

`--disable-libsanitizer`
:   No sanitizer libraries; they are not needed.

`CXX_FOR_TARGET="$LFS_TGT-gcc -nostdinc++"`
:   Build the C++ parts of gcc with the cross compiler, without the C++ headers of the first libstdc++.

`LDFLAGS_FOR_TARGET=-L$PWD/$LFS_TGT/libgcc`
:   Link gcc's own libraries against the `libgcc` of this build.

`target_configargs=gcc_cv_target_thread_file=posix`
:   The new system has POSIX threads.

`cc` is a link to `gcc`, the name many build scripts call.

## 6.14 The end of stage 1

The script prints `== stage 1 complete`. `$LFS` now holds a C library, a compiler, a shell and the tools to build
packages, all compiled for the new system, and `$LFS/tools` holds the cross compiler, which is used no more.

# 7. Entering the new root

## 7.1 Introduction

From here on, every command runs as root, inside the new root: `chroot` makes `$LFS` the root folder `/` for the
commands that run in it, so they see only the new system and its temporary tools. Become root on the host (for
example with `su -`) and set the variables of section 2.4 again in that shell.

## 7.2 Ownership and the virtual file systems

```
chown -R root:root $LFS
mkdir -p $LFS/{dev,proc,sys,run,sources,confos,packages}
mount --bind /dev $LFS/dev
mount -t devpts devpts -o gid=5,mode=0620 $LFS/dev/pts
mount -t proc proc $LFS/proc
mount -t sysfs sysfs $LFS/sys
mount -t tmpfs tmpfs $LFS/run
mount --bind $SRC $LFS/sources && mount -o remount,bind,ro $LFS/sources
mount --bind $CONFOS $LFS/confos && mount -o remount,bind,ro $LFS/confos
mkdir -p $HOME/confos-packages && mount --bind $HOME/confos-packages $LFS/packages
```

`chown` gives every file of the new root to root: the files were made by the ordinary user of stage 1, whose number
means nothing inside the new system.

The next five mounts give the new root the folders that the kernel provides: the devices (`/dev`, and `/dev/pts`
for terminals, owned by the group `tty`, number 5), the processes (`/proc`), the kernel's view of the hardware
(`/sys`) and a folder in memory for run-time files (`/run`).

The last three mounts are ConfOS's own: the sources appear inside as `/sources` and the ConfOS tree as `/confos`,
both read-only, so nothing inside can change them; the folder of the packages appears as `/packages`, writable,
and keeps the package files on the host's side (here `$HOME/confos-packages`, in the home folder of root).

Repeat these mounts (not the `chown`) every time you enter again, for example after a restart of the host.

## 7.3 Entering

```
IN() { chroot $LFS /usr/bin/env -i HOME=/root TERM=$TERM PATH=/usr/bin:/usr/sbin LC_ALL=POSIX \
         MAKEFLAGS=-j$JOBS JOBS=$JOBS "$@"; }
```

The book writes a command run inside the new root as `IN command`. The function runs `chroot` with a clean
environment: `env -i` drops every variable of the host's shell and sets only these:

`HOME=/root`, `TERM=$TERM`
:   The home folder of root inside, and the kind of terminal, so that programs drawing on it work.

`PATH=/usr/bin:/usr/sbin`
:   Only the programs of the new root. `/tools` is not in the path any more.

`LC_ALL=POSIX`
:   The plain C locale.

`MAKEFLAGS=-j$JOBS`, `JOBS=$JOBS`
:   The number of parallel jobs, for `make` and for the package tool.

To work in a shell inside, run `IN /bin/bash --login`.

An `IN` line is read by the shell of the host before `chroot` runs. So a variable (`$JOBS`) takes the host's value,
which is what the book wants, but a wildcard (`*`) is matched against the files of the host, not of the new root,
where for example `/packages` does not exist. When a word must be expanded inside the new root, the book gives the
whole command to a shell inside, in single quotes, which the host's shell leaves alone:
`IN /bin/bash -c 'ls /packages/*.confpkg'`.

## 7.4 Stage 2

```
IN /bin/bash /confos/scripts/stage2-chroot.sh
```

Stage 2 is one script, run inside. It completes the layout of the new root (sections 7.5 and 7.6), builds five more
temporary tools that the packages of chapter 8 need before their own turn comes (section 7.7), and cleans up
(section 7.8). Like stage 1 it unpacks each source into a fresh folder (`/var/tmp/bootstrap/NAME`), leaves a stamp
in `/var/lib/bootstrap-stamps` for each finished step, and ends with `== stage 2 complete`.

## 7.5 Folders

```
mkdir -pv /{boot,home,mnt,opt,srv}
mkdir -pv /etc/{opt,sysconfig} /lib/firmware /usr/{,local/}{include,src} /usr/lib/locale
mkdir -pv /usr/local/{bin,lib,sbin} /var/{cache,local,log,mail,opt,spool} /var/lib/{misc,locate}
ln -sfnv /run /var/run; ln -sfnv /run/lock /var/lock
install -dv -m 0750 /root; install -dv -m 1777 /tmp /var/tmp
```

The usual folders of a Linux system. `/var/run` and `/var/lock` are links into `/run`. `/root` is open only to root;
`/tmp` and `/var/tmp` are writable by everyone, and the sticky bit (the `1` of `1777`) lets each user delete only
his or her own files there.

These folders serve the build. The system that boots in chapter 10 is not this root: its image is made only from the
packages and the declaration.

## 7.6 Essential files

```
ln -sfv /proc/self/mounts /etc/mtab
printf '127.0.0.1  localhost confos-build\n::1        localhost\n' > /etc/hosts
cat > /etc/passwd << "PASSWD"
root:x:0:0:root:/root:/bin/bash
bin:x:1:1:bin:/dev/null:/usr/bin/false
daemon:x:6:6:Daemon User:/dev/null:/usr/bin/false
nobody:x:65534:65534:Unprivileged User:/dev/null:/usr/bin/false
PASSWD
cat > /etc/group << "GROUP"
root:x:0:
bin:x:1:daemon
sys:x:2:
kmem:x:3:
tape:x:4:
tty:x:5:
daemon:x:6:
disk:x:8:
lp:x:9:
dialout:x:10:
audio:x:11:
video:x:12:
utmp:x:13:
cdrom:x:15:
adm:x:16:
input:x:24:
mail:x:34:
kvm:x:61:
wheel:x:97:
users:x:999:
nogroup:x:65534:
GROUP
touch /var/log/{btmp,lastlog,faillog,wtmp}
```

A few files that programs expect while they are built: the list of mounted file systems (`/etc/mtab`), the names of
this machine (`/etc/hosts`), the accounts and groups the builds need (root, and the groups that some installations
give files to), and empty log files of logins.

These files serve the build only. In the finished system, accounts, groups and the host name come from the
declaration (chapter 9).

## 7.7 bison, perl, mpdecimal, Python and util-linux

```
./configure --prefix=/usr; make; make install                                       # bison-3.8.2

sh Configure -des -D prefix=/usr -D vendorprefix=/usr -D useshrplib \
  -D privlib=/usr/lib/perl5/5.44/core_perl -D archlib=/usr/lib/perl5/5.44/core_perl \
  -D sitelib=/usr/lib/perl5/5.44/site_perl -D sitearch=/usr/lib/perl5/5.44/site_perl \
  -D vendorlib=/usr/lib/perl5/5.44/vendor_perl -D vendorarch=/usr/lib/perl5/5.44/vendor_perl
make; make install                                                                  # perl-5.44.0

./configure --prefix=/usr --disable-static; make; make install                      # mpdecimal-4.0.1

./configure --prefix=/usr --enable-shared --without-ensurepip --without-static-libpython
make; make install                                                                  # Python-3.14.10

mkdir -pv /var/lib/hwclock
./configure --libdir=/usr/lib --runstatedir=/run --disable-chfn-chsh --disable-login \
  --disable-nologin --disable-su --disable-setpriv --disable-runuser --disable-pylibmount \
  --disable-static --disable-liblastlog2 --without-python ADJTIME_PATH=/var/lib/hwclock/adjtime
make; make install                                                                  # util-linux-2.42.4
```

These are compiled inside, by the compiler of section 6.13, and installed straight into the root. bison generates
parsers; perl and Python run the build scripts of several packages, and Python runs the package tool itself from
chapter 8 on; mpdecimal is the decimal arithmetic library Python is built with; util-linux gives `mount` and other
tools that later builds use.

perl: `-des` takes the default answer to every question of `Configure` and runs without asking; `-D useshrplib`
builds perl's library as a shared library; the `-D ...lib` and `-D ...arch` options name the folders of perl's own
modules, of modules added by the system, and of modules added locally.

Python: `--enable-shared` builds `libpython` as a shared library; `--without-ensurepip` leaves out the installer of
Python packages; `--without-static-libpython` builds no static library.

util-linux: the `--disable-...` options leave out programs that a temporary set does not need (changing login
shells, `login`, `nologin`, `su`, `setpriv`, `runuser`), the Python binding and the lastlog2 library;
`--runstatedir=/run` and `ADJTIME_PATH` name the places of run-time files and of the clock adjustment file.

## 7.8 Cleaning up

```
DIR=$(dirname $(gcc -print-libgcc-file-name))
[ -e $DIR/include/limits.h ]    || mv $DIR/include{-fixed,}/limits.h
[ -e $DIR/include/syslimits.h ] || mv $DIR/include{-fixed,}/syslimits.h
rm -rf $DIR/include-fixed/*
rm -rf /usr/share/{info,man,doc}/*
find /usr/{lib,libexec} -name \*.la -delete
rm -rf /tools
mkdir -p /usr/lib/confpkg; echo "temporary tools of the bootstrap (LFS 13.1 chapters 5-7)" > /usr/lib/confpkg/bootstrap-tools
```

The first four lines make the temporary compiler use the `limits.h` of the C library: gcc keeps its own copies in
`include-fixed`, which would hide the library's header when the C library is built again in chapter 8. Then
documentation and libtool archives are removed, and the cross compiler (`/tools`) is deleted: from here on,
everything is built inside.

The last line marks the root for the package tool: the passport of every package built in stage 3 lists, under
`built-with`, the packages present at build time, and `bootstrap-tools` stands there for the temporary tools of
chapters 5 to 7, which are not packages.

**Save the temporary system.** Stage 3 builds into this root and replaces the temporary tools one by one. If it
fails badly, you can start it again from a copy instead of repeating stages 1 and 2. First leave the new root (if
you opened a shell inside with `IN /bin/bash --login`, type `exit`). Then, as root on the host, unmount the folders
of section 7.2 and check that nothing is mounted under `$LFS` any more:

```
umount $LFS/dev/pts
umount $LFS/{dev,proc,sys,run,sources,confos,packages}
grep " $LFS/" /proc/mounts || echo "nothing mounted under $LFS"
```

`$LFS/dev/pts` goes first because it lies inside `$LFS/dev`: in the other order `umount` answers `target is busy`.
The check must print `nothing mounted under` and the path of the new root; if it prints a line of `/proc/mounts`
instead, unmount that folder with `umount` and run the check again. Without the unmounting the copy would contain
the devices and the processes of the host, the sources, the ConfOS tree and the packages. Now make the copy:

```
test -n "$LFS" && cd "$LFS" && tar -cJpf $HOME/confos-temporary-tools.tar.xz .
```

`test -n` stops the line when `$LFS` is empty, which would otherwise copy the home folder. To go back to the copy:
unmount as above, empty `$LFS`, unpack the archive into it, and mount again (the mounts of section 7.2, not the
`chown`).

# 8. The packages of the system

## 8.1 How a package is built here

This chapter builds every program of ConfOS again, now inside the new root and with the temporary tools of chapters
5 to 7. Here ConfOS differs from Linux From Scratch. A program is not compiled and installed straight into the root.
It is built from its **recipe** into a **package file**, and then installed from that file:

```
IN python3 /confos/tools/confpkg build /confos/recipes/NAME.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/NAME-VERSION.confpkg
```

So every program of the system is a package from the start, with a passport that says what it is made of and which
files it brings. The disk of chapter 10 is made from these package files and from a declaration, and from nothing
else; the root you are building in is only the workshop.

**The recipe.** One text file per package, `recipes/NAME.recipe`. A head of `key: value` lines, then a line
`build:`, then the build commands:

```
name: zstd
version: 1.5.7
source: zstd-1.5.7.tar.gz eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3
needs: zlib xz
build:
make prefix=/usr
make prefix=/usr DESTDIR=$DEST install
rm -v $DEST/usr/lib/libzstd.a
```

`name`, `version`
:   The package. The package file is `NAME-VERSION.confpkg`.

`source`
:   A source and its SHA-256, one line each. A file name is looked up in the folders given to `--sources`
    (`/sources`, then the ConfOS tree). A path such as `files/linux` is a folder of the ConfOS tree; its checksum is
    the SHA-256 of a tar of the folder made the same way every time (`confpkg treesum FOLDER` prints it).

`needs`
:   Packages that must be installed when this recipe is built, besides the build set: glibc, linux-headers,
    binutils, gcc, make, bash, coreutils, sed, grep, gawk, diffutils, findutils, tar, gzip, xz, bzip2, patch,
    file and pkgconf, which every recipe may use.

`option`
:   `strip=no` (keep the debugging information of ELF files) or `keep-empty-dirs=yes`.

**`confpkg build`** copies every source into a work folder and checks the copy against its checksum; it then
unpacks the first source (a tar archive) or copies it (a folder) and runs the build commands in its top folder,
with `bash -e -x` and `pipefail`, so the first failing command stops the build. The commands run with a clean
environment:

`DEST`
:   An empty folder. The commands install into it (usually `make DESTDIR=$DEST install`); what is in it at the end
    becomes the package.

`SOURCES`
:   The folder that holds a copy of every source of the recipe, under its own name.

`NAME`, `VERSION`
:   From the head of the recipe.

`JOBS`, `MAKEFLAGS`
:   The number of parallel jobs (`--jobs`), and `-j$JOBS` for `make`.

`PATH=/usr/bin:/usr/sbin`, `LC_ALL=POSIX`, `TZ=UTC`, `HOME`, `TMPDIR`
:   Only the programs of the root, the plain C locale, universal time, and the work folder as home and as the folder
    for temporary files.

`SOURCE_DATE_EPOCH=1767225600`
:   2026-01-01 00:00:00 UTC. Programs that write a date into what they build take this one, so a build does not
    depend on the day it ran.

After the commands, `confpkg` itself:

- removes documentation (`usr/share/doc`, `info`, `man`, `gtk-doc`, `locale`, `help`) and libtool archives
  (`.la` files);
- moves files installed into `bin`, `sbin` or `lib` to `usr/bin`, `usr/sbin` or `usr/lib` (the merged layout of
  section 4.1);
- strips debugging information from ELF files, unless the recipe says `option: strip=no`;
- removes empty folders, unless the recipe says `option: keep-empty-dirs=yes`;
- writes the package and prints, last, `confpkg: wrote /packages/NAME-VERSION.confpkg sha256 ... in N s total`.

The log of every build is kept beside the package as `/packages/NAME-VERSION.log`.

**The package** is a tar archive compressed with xz. Its first member is the **passport**, a text file; every other
member is a file of the program under `root/`. The members are sorted by name, every member has the same time
(2026-01-01 00:00:00 UTC) and numeric owners, so the same files always give the same bytes. The passport holds the
name and version, the source and the recipe with their checksums, the packages present at build time (`built-with`),
and one line for every folder, file and link with its mode, owner, and for a file its size and SHA-256. For example,
the beginning of the passport of zlib:

```
confpkg 1
name zlib
version 1.4
source zlib-1.4.tar.gz sha256 02dd159783677a749c04adbdd02b55b8a2bcc7e054f51b76b549199a916ad584
recipe zlib.recipe sha256 d4e439b4b5b027bf8229e5b743127690aaccf8133e0c40bd8f05bf0426a76740
built-with bootstrap-tools base-files-0.84 glibc-2.44 iana-etc-20260805 linux-headers-7.3.4 tzdata-2026c
dir usr 0755 0:0
dir usr/include 0755 0:0
file usr/include/zconf.h 0644 0:0 17270 7e5944546a1bdd0b1a447e7fea51c9b808b6db8de9aaa22787de8c09f40e8f2d
```

`confpkg info PACKAGE` prints the passport of a package file.

**A package contains no scripts.** Installing it executes nothing from it.

**`confpkg install`** checks every member of the archive against the passport before it writes anything, copies
the files into the root, and keeps the passport as `/usr/lib/confpkg/NAME.passport`. Two packages may not install the
same file: the second is refused. A file of the temporary tools is not part of any package, so a package replaces it.

**How to read a package page.** Each page in the rest of this chapter has the same parts: what the program is and why
ConfOS needs it; a table with the build time in BU (section 4.4), the source, the space the installed files take,
and the packages the recipe needs; the recipe itself, as it built ConfOS 0.84; what every command and option of it
means; the two commands above for this package; what is installed, taken from the passport of the 0.84 package; and
where the recipe differs from Linux From Scratch 13.1, and why. The space a build takes while it runs (the folder
in which the source is unpacked and compiled) has not been measured; the pages do not give it.

## 8.2 The order

The packages are built in the order of `recipes/ORDER`. Each package needs only packages above it: those of its
`needs:` line and the build set. Stage 3 checks this before it starts (`scripts/check-order.py`) and then, for each
name in order, builds the package unless a package file built from the same recipe is already in `/packages`, and
installs it unless the same package is installed already:

```
IN /bin/bash /confos/scripts/stage3-packages.sh
```

The script ends with `== stage 3 complete`. If it stops, correct the cause and run it again; to start at a given
package, name it: `IN /bin/bash /confos/scripts/stage3-packages.sh NAME`.

The order begins with the packages that everything else is compiled against (the kernel headers, the layout of the
system, the C library), goes on with compression libraries and the libraries of the compiler, the compiler itself,
the shell and the build tools, then Python and the package tool, and ends with the programs of the running system:
the network, the packet filter, the SSH server, sudo, mandatory access control, the tools that make the disk, the
boot loader, the kernel, and the two packages of ConfOS that make the system: `confos` and `confos-boot`.

## 8.3 linux-headers-7.3.4 {#pkg-linux-headers}

The Linux kernel source holds, beside the kernel itself, the headers that describe its interface to programs:
system call numbers, structures and constants of devices, sockets and file systems. This package installs those
headers, cleaned for use outside the kernel, under `/usr/include`. ConfOS needs it to build its own packages: glibc
and every program that uses kernel interfaces are compiled against these files (BASE.md, reason P). The kernel
itself is a separate package (`linux`), built later.

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `linux-7.3.4.tar.xz`, 154.9 MiB, SHA-256 `b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f` |
| Installed | 7.1 MiB in 1025 files |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/linux-headers.recipe`, release 0.84:

```
name: linux-headers
version: 7.3.4
source: linux-7.3.4.tar.xz b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f
build:
make mrproper
make headers
find usr/include -type f ! -name '*.h' -delete
mkdir -p $DEST/usr
cp -r usr/include $DEST/usr
```

### The commands explained

`make mrproper` removes every generated file, any kernel configuration and backup files from the source tree, so
that the headers are made from a clean tree.

`make headers` builds the user-space (UAPI) headers, ready to install, in the folder `usr/include` of the source
tree.

`find usr/include -type f ! -name '*.h' -delete` deletes every file in that folder whose name does not end in `.h`,
so that only headers are copied. The reason is not recorded in the recipe or in BASE.md.

`-type f`
:   only regular files.

`! -name '*.h'`
:   whose name does not match `*.h`.

`-delete`
:   delete each file found.

`mkdir -p $DEST/usr` creates the `usr` folder in the package folder; `-p` creates missing parents and does not fail
if the folder exists.

`cp -r usr/include $DEST/usr` copies the header tree into `$DEST/usr/include`; `-r` copies folders with everything
in them.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/linux-headers.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/linux-headers-7.3.4.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   none

Installed folders
:   `/usr`, `/usr/include` and below it `asm`, `asm-generic`, `cxl`, `drm`, `fwctl`, `linux`, `misc`, `mtd`,
    `rdma`, `regulator`, `scsi`, `sound`, `video`, `xen` with their subfolders (55 folders in all)

Other files
:   1025 header files under `/usr/include`

#### Short descriptions

`/usr/include/asm/*.h`
:   the interface as it is on the x86-64 processor family.

`/usr/include/asm-generic/*.h`
:   the parts of the interface that are the same on every processor family.

`/usr/include/linux/*.h`
:   system calls, file systems, networking, devices and the other interfaces of the kernel.

`/usr/include/drm`, `cxl`, `fwctl`, `misc`, `mtd`, `rdma`, `regulator`, `scsi`, `sound`, `video`, `xen`
:   interfaces of graphics, memory expanders, firmware control, flash memory, remote memory access, power
    regulators, SCSI, sound, video and the Xen hypervisor.

### Differences from Linux From Scratch 13.1

- The version is 7.3.4, not the 7.1.8 of Linux From Scratch 13.1: the kernel moved to the version that fixes a fault
  named by a security advisory of 13.1 (section 1.2), and the headers moved with it.
- Linux From Scratch installs these headers once, in chapter 5 (the cross toolchain), and has no chapter 8 page for
  them; ConfOS builds them again as the first package of stage 3. The commands are those of that page, except that
  the files are copied into `$DEST` instead of `$LFS/usr` and `cp` runs without `-v` (see 8.1).

## 8.4 base-files-0.84 {#pkg-base-files}

base-files is a package of ConfOS itself: it has no upstream source. It creates the folder skeleton of the root
(the merged `/usr` layout with the links `/bin`, `/sbin`, `/lib`, the mount points used at boot, `/tmp` and
`/var`), and installs the few files of `/etc` that do not come from the declaration: `shells`, `profile`,
`os-release`, `fstab` and the link `mtab`. ConfOS needs it to boot (BASE.md, reason B). Accounts, the host name and
`/etc/hosts` are not in this package: `confos` renders them from the declaration.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | the folder `files/base-files` of the ConfOS tree, 0.7 KiB, SHA-256 (of the folder, `confpkg treesum`) `8dacb04b44f8a7c4ec0f830af16a0e1f54a1a02ee2bbbff1140c7796aa9e30b5` |
| Installed | 0.6 KiB in 4 files |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/base-files.recipe`, release 0.84:

```
name: base-files
version: 0.84
source: files/base-files 8dacb04b44f8a7c4ec0f830af16a0e1f54a1a02ee2bbbff1140c7796aa9e30b5
option: keep-empty-dirs=yes
build:
cd $DEST
mkdir -p etc usr/{bin,sbin,lib,include,share,src} usr/local/{bin,lib,sbin,share,include}
ln -s usr/bin bin; ln -s usr/sbin sbin; ln -s usr/lib lib
mkdir -p lib64 boot dev proc sys run tmp home mnt system data srv opt
mkdir -p var/{cache,lib,log,mail,spool,tmp,opt,local}
ln -s /run var/run; ln -s /run/lock var/lock
install -d -m 0700 root
chmod 1777 tmp var/tmp
cd -
# accounts, host name and hosts are rendered from the declaration by confos
for f in shells profile os-release fstab; do
  install -m644 etc/$f $DEST/etc/$f
done
ln -s /proc/self/mounts $DEST/etc/mtab
```

### The commands explained

`option: keep-empty-dirs=yes` tells `confpkg` not to remove empty folders after the build (see 8.1). Almost every
folder this recipe makes is empty, so without this option the package would hold only the files of `/etc`.

`cd $DEST` goes into the package folder; the next commands create the skeleton there.

`mkdir -p etc usr/{bin,sbin,lib,include,share,src} usr/local/{bin,lib,sbin,share,include}` creates `/etc`, the
folders of `/usr` and of `/usr/local`. The braces are expanded by bash into one name per word. `-p` creates missing
parents and does not fail if a folder exists.

`ln -s usr/bin bin; ln -s usr/sbin sbin; ln -s usr/lib lib` makes `/bin`, `/sbin` and `/lib` symbolic links to the
folders of `/usr`, so that the root has only the merged layout. `-s` makes a symbolic link instead of a hard link.

`mkdir -p lib64 boot dev proc sys run tmp home mnt system data srv opt` creates the remaining top-level folders.
`/lib64` receives the link to the dynamic loader from glibc (8.6). `/dev`, `/proc`, `/sys` and `/run` are mount
points of the kernel's file systems. `/system` is where the initramfs mounts the system partition, read-only
(`files/confos-boot/initramfs-init.c`); `/data` is where `rc.boot` mounts the data partition, which then provides
`/home` and `/root` (`files/confos-boot/rc.boot`).

`mkdir -p var/{cache,lib,log,mail,spool,tmp,opt,local}` creates the folders of `/var`.

`ln -s /run var/run; ln -s /run/lock var/lock` makes `/var/run` and `/var/lock` links into `/run`.

`install -d -m 0700 root` creates the home folder of the superuser.

`-d`
:   create a folder instead of copying a file.

`-m 0700`
:   set its mode: only its owner may read, write or enter it.

`chmod 1777 tmp var/tmp` lets everyone create files in the two temporary folders; the sticky bit (the leading `1`)
allows only the owner of a file to delete or rename it.

`cd -` goes back to the previous folder, the copy of `files/base-files`.

The comment line records that accounts, the host name and hosts are rendered from the declaration by `confos`.

`for f in shells profile os-release fstab; do install -m644 etc/$f $DEST/etc/$f; done` copies the four files from
the source folder. `-m644` sets the mode to read and write for the owner, read for everyone else.

`ln -s /proc/self/mounts $DEST/etc/mtab` makes `/etc/mtab` a link to the kernel's list of the mounts of the reading
process.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/base-files.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/base-files-0.84.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   none

Installed folders
:   `/boot`, `/data`, `/dev`, `/etc`, `/home`, `/lib64`, `/mnt`, `/opt`, `/proc`, `/root` (mode 0700), `/run`,
    `/srv`, `/sys`, `/system`, `/tmp` (mode 1777), `/usr/bin`, `/usr/lib`, `/usr/sbin`, `/usr/share`, `/usr/src`,
    `/usr/local` with `bin`, `include`, `lib`, `sbin`, `share`, and `/var` with `cache`, `lib`, `local`, `log`,
    `mail`, `opt`, `spool`, `tmp` (mode 1777)

Other files
:   `/etc/shells`, `/etc/profile`, `/etc/os-release`, `/etc/fstab`; the links `/bin`, `/sbin`, `/lib`,
    `/var/run`, `/var/lock`, `/etc/mtab`

#### Short descriptions

`/etc/shells`
:   the shells an account may have: `/bin/sh`, `/bin/bash`, `/usr/bin/sh`, `/usr/bin/bash`.

`/etc/profile`
:   read by login shells: sets `PATH` to `/usr/bin:/usr/sbin`, `LANG` to the value in `/etc/locale.conf` (which the
    line `setting locale` writes; `C.UTF-8` without it), the mask 022 and the prompt.

`/etc/os-release`
:   the name and version of the system (`ConfOS`, `0.84`) for programs that ask for them.

`/etc/fstab`
:   holds only a comment: the file systems are mounted by `/etc/rc.boot`, not from this table.

`/etc/mtab`
:   a link to `/proc/self/mounts`, the list of current mounts, for programs that still read `/etc/mtab`.

### Differences from Linux From Scratch 13.1

- Not a package of Linux From Scratch 13.1. It is ConfOS's own (BASE.md: "the directory skeleton, accounts, host
  name, shells, profile (ours)"); its commands come from this recipe.

## 8.5 iana-etc-20260805 {#pkg-iana-etc}

iana-etc provides two tables kept by the Internet Assigned Numbers Authority: the names and port numbers of network
services (`/etc/services`) and the numbers of network protocols (`/etc/protocols`). Programs read them to turn a
name such as `ssh` or `tcp` into a number and back. ConfOS needs it to boot (BASE.md, reason B: name lookups of
network programs). It is a data package: nothing is compiled.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `iana-etc-20260805.tar.gz`, 596 KiB, SHA-256 `29270860664e324107537f32ea476a333ca52d71b59c74bc06ecc3b0fa9cf490` |
| Installed | 557 KiB in 2 files |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/iana-etc.recipe`, release 0.84:

```
name: iana-etc
version: 20260805
source: iana-etc-20260805.tar.gz 29270860664e324107537f32ea476a333ca52d71b59c74bc06ecc3b0fa9cf490
build:
mkdir -p $DEST/etc
cp services protocols $DEST/etc
```

### The commands explained

`mkdir -p $DEST/etc` creates `etc` in the package folder.

`cp services protocols $DEST/etc` copies the two ready-made tables from the source archive.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/iana-etc.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/iana-etc-20260805.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   none

Installed folders
:   none (`/etc` comes from base-files)

Other files
:   `/etc/services`, `/etc/protocols`

#### Short descriptions

`/etc/services`
:   names, port numbers and transport protocols of network services.

`/etc/protocols`
:   names and numbers of the protocols carried by IP.

### Differences from Linux From Scratch 13.1

- None: the commands are those of the book, with the files copied into `$DEST` instead of `/etc` (see 8.1).

## 8.6 glibc-2.44 {#pkg-glibc}

The GNU C Library is the C library of the system: almost every program calls its functions for memory, files,
processes, threads, networking, time and text. It also holds the dynamic loader, which loads the shared libraries of
every dynamically linked program when it starts, and tools for locales (`localedef`), time zones (`zic`) and the
library cache (`ldconfig`). ConfOS needs it to boot and to build its own packages (BASE.md, reasons B and P). The
loader cannot be used to run a program that the declaration does not record: on ConfOS every writable place is
mounted `noexec` and the session profile allows mapping code only from `/usr`, `/lib`, `/lib64` and opened folders,
so `ld.so FILE` and `LD_PRELOAD` with a saved file fail there (EXECUTORS.md, mechanisms K and A; the Law, chapter 9).

| | |
|---|---|
| Build time | 3.0 BU |
| Source | `glibc-2.44.tar.xz`, 19.7 MiB, SHA-256 `37f600f2bef3c5e8300147059568b2a2e40a7ad6ccc65ce942556d49429cc667`; `glibc-fhs-1.patch`, 2.7 KiB, SHA-256 `643552db030e2f2d7ffde4f558e0f5f83d3fabf34a2e0e56ebdb49750ac27b0d`; `glibc-2.44-upstream_fixes-5.patch`, 440 KiB, SHA-256 `9fcd6ff3a06fc61f0f8807ba1c46f4445ef5821adc8662d6d7a74d783bb79748` (20.1 MiB together) |
| Installed | 70.5 MiB in 1414 files |
| Needs at build time | `linux-headers` |
| Build folder | not measured |

### The recipe

`recipes/glibc.recipe`, release 0.84:

```
name: glibc
version: 2.44
source: glibc-2.44.tar.xz 37f600f2bef3c5e8300147059568b2a2e40a7ad6ccc65ce942556d49429cc667
source: glibc-fhs-1.patch 643552db030e2f2d7ffde4f558e0f5f83d3fabf34a2e0e56ebdb49750ac27b0d
source: glibc-2.44-upstream_fixes-5.patch 9fcd6ff3a06fc61f0f8807ba1c46f4445ef5821adc8662d6d7a74d783bb79748
needs: linux-headers
build:
patch -Np1 -i $SOURCES/glibc-fhs-1.patch
patch -Np1 -i $SOURCES/glibc-2.44-upstream_fixes-5.patch
mkdir -v build
cd build
echo "rootsbindir=/usr/sbin" > configparms
../configure --prefix=/usr --disable-werror --disable-nscd libc_cv_slibdir=/usr/lib \
             --enable-stack-protector=strong --enable-kernel=5.10
make
sed '/test-installation/s@$(PERL)@echo not running@' -i ../Makefile
mkdir -p $DEST/etc
touch $DEST/etc/ld.so.conf
make DESTDIR=$DEST install
rm -f $DEST/usr/sbin/nscd
[ -e $DEST/lib64/ld-linux-x86-64.so.2 ] || { mkdir -p $DEST/lib64; ln -s ../lib/ld-linux-x86-64.so.2 $DEST/lib64/; }
sed '/RTLDLIST=/s@/usr@@g' -i $DEST/usr/bin/ldd
mkdir -p $DEST/usr/lib/locale
I18NPATH=$DEST/usr/share/i18n localedef --prefix=$DEST -i C -f UTF-8 C.UTF-8
I18NPATH=$DEST/usr/share/i18n localedef --prefix=$DEST -i en_US -f UTF-8 en_US.UTF-8
cat > $DEST/etc/nsswitch.conf << "NSS"
passwd: files
group: files
shadow: files
hosts: files dns
networks: files
protocols: files
services: files
ethers: files
rpc: files
NSS
cat > $DEST/etc/ld.so.conf << "LDSO"
/usr/local/lib
LDSO
rm -f $DEST/etc/ld.so.cache
rm -rf $DEST/var/db
```

### The commands explained

`patch -Np1 -i $SOURCES/glibc-fhs-1.patch` applies the first patch. It replaces the folder `/var/db`, which the
Filesystem Hierarchy Standard does not have, by `/var/lib/nss_db` for the files of the `nss_db` module and
`/var/cache/nscd` for nscd (the description at the head of the patch).

`-N`
:   ignore a change that seems to be applied already instead of asking.

`-p1`
:   strip the first component (`a/`, `b/`) from the file names in the patch.

`-i FILE`
:   read the patch from `FILE`.

`patch -Np1 -i $SOURCES/glibc-2.44-upstream_fixes-5.patch` applies the second patch: changes taken by Linux From
Scratch from the upstream branch `release/2.44/master` after the 2.44 release, the stable branch of glibc 2.44. Its
head names a crash of `tanh`, problems when glibc is built and installed with several parallel jobs, steps done in
the wrong order, and fixes of security faults, each named by its CVE number.

`mkdir -v build` and `cd build`: glibc must be built in a folder separate from its source. `-v` prints each folder
made.

`echo "rootsbindir=/usr/sbin" > configparms` writes the file `configparms`, which the glibc build reads as part of
its makefiles to override settings of `Makeconfig` (INSTALL). With the prefix `/usr`, configure would place the
system programs `ldconfig` and `sln` in `/sbin` (`sysdeps/gnu/configure.ac`); this line puts them in `/usr/sbin`.

`../configure --prefix=/usr --disable-werror --disable-nscd libc_cv_slibdir=/usr/lib --enable-stack-protector=strong --enable-kernel=5.10`
configures the build:

`--prefix=/usr`
:   install under `/usr`.

`--disable-werror`
:   do not build with `-Werror`, so that a warning of a newer compiler does not stop the build (INSTALL).

`--disable-nscd`
:   the library functions never contact the name service cache daemon nscd (`configure.ac`). The program `nscd` is
    still built; the recipe removes it below.

`libc_cv_slibdir=/usr/lib`
:   sets the folder of the shared libraries and of the loader to `/usr/lib`. Without it, configure would choose
    `/lib` for the prefix `/usr` (`aclocal.m4`, `LIBC_SLIBDIR_RTLDDIR`).

`--enable-stack-protector=strong`
:   compile the library with gcc's `-fstack-protector-strong`, which detects overwritten stack frames; only the
    loader and a few routines called from assembly are left out (INSTALL).

`--enable-kernel=5.10`
:   the oldest kernel the library must support is 5.10; compatibility code for older kernels is left out (INSTALL).

`make` compiles the library, the loader, the programs and the locale and character set data.

`sed '/test-installation/s@$(PERL)@echo not running@' -i ../Makefile` changes the line of the top Makefile that runs
`scripts/test-installation.pl` after an installation, so that `echo not running` is run instead of the Perl
script. With `DESTDIR` set, as here, the Makefile does not reach that line anyway (it runs it only when the
installation root is empty); the line is kept as in the book.

`-i`
:   edit the file in place.

`s@A@B@`
:   replace `A` by `B` on the lines that match `/test-installation/`.

`mkdir -p $DEST/etc` and `touch $DEST/etc/ld.so.conf` create an empty `ld.so.conf` in the package folder. The
installation ends with `ldconfig -r $DEST` (seen in the build log), which reads that file.

`make DESTDIR=$DEST install` installs into the package folder.

`rm -f $DEST/usr/sbin/nscd` removes the nscd program. BASE.md records that nscd is not part of ConfOS ("nscd not
built"). `-f` does not fail if the file is missing.

`[ -e $DEST/lib64/ld-linux-x86-64.so.2 ] || { mkdir -p $DEST/lib64; ln -s ../lib/ld-linux-x86-64.so.2 $DEST/lib64/; }`:
if the installation did not make `/lib64/ld-linux-x86-64.so.2`, the recipe creates it as a link to the loader in
`/usr/lib` (through the link `/lib`). Programs built for x86-64 Linux name `/lib64/ld-linux-x86-64.so.2` as their
program interpreter, so the loader must be found at that path. Stage 1 made the same link in the temporary system
(`scripts/stage1-cross.sh`); here it becomes a file of the package.

`sed '/RTLDLIST=/s@/usr@@g' -i $DEST/usr/bin/ldd` removes `/usr` from the paths of the loader on the `RTLDLIST=`
line of the `ldd` script, so that `ldd` looks for the loader under `/lib64` and `/lib`. In the package the line reads
`RTLDLIST="/lib64/ld-linux-x86-64.so.2 /lib/ld-linux.so.2 /libx32/ld-linux-x32.so.2"`. `g` replaces every
occurrence on the line.

`mkdir -p $DEST/usr/lib/locale` creates the folder of the locale archive.

`I18NPATH=$DEST/usr/share/i18n localedef --prefix=$DEST -i C -f UTF-8 C.UTF-8` and the same for `en_US` compile two
locales into `$DEST/usr/lib/locale/locale-archive`:

`I18NPATH=$DEST/usr/share/i18n`
:   `localedef` looks for the character map (and locale sources) named without a path in this folder, the data just
    installed by this package (`locale/programs/charmap.c`).

`--prefix=$DEST`
:   write the output below `$DEST` instead of the root.

`-i C`, `-i en_US`
:   the locale source definitions to read.

`-f UTF-8`
:   the character map: the character names of UTF-8.

`C.UTF-8`, `en_US.UTF-8`
:   the names of the compiled locales.

These are the two UTF-8 locales that a declaration can choose with `setting locale` (INTERFACE.md; the other two
choices, `C` and `POSIX`, are built into the library).

`cat > $DEST/etc/nsswitch.conf << "NSS" ... NSS` writes the configuration of the name service switch: users,
groups, shadow passwords, networks, protocols, services, ethers and RPC are looked up only in the files of `/etc`;
host names in the files and then in DNS. The quoted delimiter `"NSS"` stops the shell from expanding anything in
the text.

`cat > $DEST/etc/ld.so.conf << "LDSO" ... LDSO` replaces the empty `ld.so.conf` by one line, `/usr/local/lib`: the
loader also searches that folder, where a declaration may put files (`file` and `compile` lines, INTERFACE.md).

`rm -f $DEST/etc/ld.so.cache` removes the cache that the `ldconfig` run of the installation wrote into the package
folder. The reason is not recorded.

`rm -rf $DEST/var/db` removes `/var/db` from the package folder if it exists. The reason is not recorded. `-r`
removes a folder with its contents.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/glibc.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/glibc-2.44.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   gencat, getconf, getent, iconv, iconvconfig, ld.so (link to `/usr/lib/ld-linux-x86-64.so.2`), ldconfig, ldd,
    locale, localedef, makedb, mtrace, pcprofiledump, pldd, sln, sotruss, sprof, tzselect, xtrace, zdump, zic

Installed libraries
:   ld-linux-x86-64.so.2, libBrokenLocale.{a,so.1}, libanl.{a,so.1}, libc.a, libc.so (a linker script),
    libc.so.6, libc_malloc_debug.so.0, libc_nonshared.a, libdl.{a,so.2}, libg.a, libm-2.44.a, libm.a and libm.so
    (linker scripts), libm.so.6, libmcheck.a, libmemusage.so, libmvec.{a,so.1}, libnsl.so.1, libnss_compat.so.2,
    libnss_db.so.2, libnss_dns.so.2, libnss_files.so.2, libnss_hesiod.so.2, libpcprofile.so, libpthread.{a,so.0},
    libresolv.{a,so.2}, librt.{a,so.1}, libthread_db.so.1, libutil.{a,so.1}, `audit/sotruss-lib.so` and 253
    conversion modules in `/usr/lib/gconv`; links `lib*.so` to nine of them for the linker, and
    `/lib64/ld-linux-x86-64.so.2`

Installed folders
:   `/usr/include/{arpa,bits,finclude,gnu,net,netash,netatalk,netax25,neteconet,netinet,netipx,netiucv,netpacket,netrom,netrose,nfs,protocols,rpc,sys}`
    and their subfolders, `/usr/lib/audit`, `/usr/lib/gconv`, `/usr/lib/locale`, `/usr/libexec/getconf`,
    `/usr/share/i18n/{charmaps,locales}`, `/var/lib/nss_db`

Other files
:   484 headers under `/usr/include`; the start files `crt1.o`, `crti.o`, `crtn.o`, `Mcrt1.o`, `Scrt1.o`,
    `gcrt1.o`, `grcrt1.o`, `rcrt1.o`; `/usr/lib/locale/locale-archive`; 233 character maps and 371 locale sources
    in `/usr/share/i18n`; `/etc/ld.so.conf`, `/etc/nsswitch.conf`, `/etc/rpc`; `/var/lib/nss_db/Makefile`; three
    hard links to `getconf` in `/usr/libexec/getconf`

#### Short descriptions

`gencat`
:   builds a message catalogue for `catopen` from source files.

`getconf`
:   prints values of system limits and configuration variables.

`getent`
:   looks up entries in the databases of the name service switch (users, groups, hosts, services, ...).

`iconv`
:   converts text from one character set to another.

`iconvconfig`
:   builds the cache of the `iconv` conversion modules.

`ld.so`
:   the dynamic loader under a short name; given a program, it runs it (refused on ConfOS for files that are not
    recorded).

`ldconfig`
:   creates the links of shared libraries and the cache the loader reads.

`ldd`
:   lists the shared libraries a program needs.

`locale`
:   shows the current locale or the available locales.

`localedef`
:   compiles locale definitions.

`makedb`
:   builds a database from text for the `nss_db` module.

`mtrace`
:   reads a memory trace written by a program that called `mtrace` and reports leaks.

`pcprofiledump`
:   prints the data collected by `libpcprofile.so`.

`pldd`
:   lists the shared objects loaded by a running process.

`sln`
:   a statically linked `ln`, usable when the dynamic loader is broken.

`sotruss`
:   traces the calls a program makes into shared libraries.

`sprof`
:   reads and shows profiling data of shared objects.

`tzselect`
:   asks questions and prints the name of a time zone.

`xtrace`
:   traces the memory allocations of a program.

`zdump`
:   prints the current time, or the transitions, of time zones.

`zic`
:   compiles time zone rules into the binary files of `/usr/share/zoneinfo`.

`ld-linux-x86-64.so.2`
:   the dynamic loader.

`libc.so.6`, `libc.a`, `libc.so`
:   the C library (shared, static, and the linker script that joins `libc.so.6`, `libc_nonshared.a` and the
    loader).

`libc_nonshared.a`
:   the few functions that are always linked statically.

`libm.so.6`, `libm-2.44.a`, `libm.a`, `libm.so`
:   the mathematical functions (the last two are linker scripts that add `libmvec`).

`libmvec.so.1`, `libmvec.a`
:   vector versions of mathematical functions.

`libBrokenLocale.so.1`, `libBrokenLocale.a`
:   a replacement for `MB_CUR_MAX` for old programs that mistake it for the size of a wide character.

`libanl`, `libdl`, `libpthread`, `librt`, `libutil`
:   former separate libraries whose functions are now in `libc`; they remain (the `.a` files are empty archives)
    for programs linked against them.

`libc_malloc_debug.so.0`
:   memory allocation debugging (`mtrace`, `mcheck`) when preloaded.

`libg.a`
:   a dummy library kept for compatibility.

`libmcheck.a`
:   turns on memory allocation consistency checks when linked in.

`libmemusage.so`
:   collects data about the memory use of a program when preloaded (the `memusage` script that uses it is not
    installed).

`libnsl.so.1`
:   the network services library, kept for old programs.

`libnss_compat.so.2`, `libnss_db.so.2`, `libnss_dns.so.2`, `libnss_files.so.2`, `libnss_hesiod.so.2`
:   modules of the name service switch: compatibility mode, databases, DNS, the files of `/etc`, Hesiod.

`libpcprofile.so`
:   profiles a program by calls of functions when preloaded.

`libresolv.so.2`, `libresolv.a`
:   functions to build, send and read DNS queries.

`libthread_db.so.1`
:   lets debuggers inspect the threads of a program.

`audit/sotruss-lib.so`
:   the audit module used by `sotruss`.

`gconv/*.so`
:   the conversion modules of `iconv`, one per character set or family.

### Differences from Linux From Scratch 13.1

- The second patch is `glibc-2.44-upstream_fixes-5.patch`, from the development version of Linux From Scratch,
  instead of the `glibc-2.44-upstream_fixes-1.patch` of 13.1: it fixes faults named by security advisories of 13.1
  (section 1.2).
- `echo "rootsbindir=/usr/sbin" > configparms` is not on the 13.1 page; stage 1 has the same line
  (`scripts/stage1-cross.sh`). Reason not recorded.
- The test suite (`make check`) is not run (section 4.5).
- The installation goes into `$DEST`; `touch` and the files of `/etc` are made there (see 8.1). The steps of the book
  for upgrading the glibc of a running system do not apply.
- `systemctl disable --now nscd` is not run: there is no systemd and nscd is not installed (BASE.md, table of
  release 0.80).
- The link `/lib64/ld-linux-x86-64.so.2` is made by this recipe; the book makes it only in its chapter 5. Reason
  not recorded.
- Only the locales `C.UTF-8` and `en_US.UTF-8` are compiled instead of the book's list; they are the UTF-8 values of
  `setting locale` (INTERFACE.md).
- `nsswitch.conf` uses `files` and `dns` only, without `systemd`, `resolve`, `mymachines` and `myhostname`: those
  modules come from systemd (BASE.md, table of release 0.80).
- `ld.so.conf` holds only `/usr/local/lib`, without `/opt/lib` and without the `include /etc/ld.so.conf.d/*.conf`
  line and its folder. Reason not recorded.
- The time zone data are not built here but in their own package, tzdata (8.7).
- `ld.so.cache` and `/var/db` are removed from the package. Reason not recorded.

## 8.7 tzdata-2026c {#pkg-tzdata}

The time zone database describes the local time of every region of the world: offsets from UTC, daylight saving
rules and their history. This package compiles it with `zic` (from glibc) into the binary files of
`/usr/share/zoneinfo`, which the C library reads to convert times. ConfOS needs it to apply the declaration and to
pass the checks (BASE.md, reasons A and C): the line `setting timezone ZONE` names one of these zones (default
`Etc/UTC`), and `confos` renders `/etc/localtime` from it (INTERFACE.md).

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `tzdata2026c.tar.gz`, 465 KiB, SHA-256 `e4a178a4477f3d0ea77cc31828ff72aa38feff8d61aa13e7e99e142e9d902be4` |
| Installed | 238 KiB in 343 files |
| Needs at build time | `glibc` |
| Build folder | not measured |

### The recipe

`recipes/tzdata.recipe`, release 0.84:

```
name: tzdata
version: 2026c
source: tzdata2026c.tar.gz e4a178a4477f3d0ea77cc31828ff72aa38feff8d61aa13e7e99e142e9d902be4
needs: glibc
build:
ZONEINFO=$DEST/usr/share/zoneinfo
mkdir -p $ZONEINFO
for tz in etcetera southamerica northamerica europe africa antarctica asia australasia backward; do
  zic -L /dev/null -d $ZONEINFO ${tz}
done
cp zone.tab zone1970.tab iso3166.tab $ZONEINFO
```

### The commands explained

`ZONEINFO=$DEST/usr/share/zoneinfo` sets a shell variable to the output folder; `mkdir -p $ZONEINFO` creates it.

The `for` loop runs `zic` once for each source file of the archive: `etcetera` (the zones `Etc/*`, fixed offsets
from UTC), the regions `southamerica`, `northamerica`, `europe`, `africa`, `antarctica`, `asia`, `australasia`, and
`backward` (old names kept as links to the current zones).

`zic -L /dev/null -d $ZONEINFO ${tz}`:

`-L /dev/null`
:   read leap seconds from an empty file: the zone files count time without leap seconds, as POSIX time does.

`-d $ZONEINFO`
:   write the compiled files below this folder.

`${tz}`
:   the source file to compile.

Names that `backward` and the region files declare as links to another zone became hard links in the package (257
of them, as the passport shows).

`cp zone.tab zone1970.tab iso3166.tab $ZONEINFO` copies three tables: zones with their countries and coordinates
(`zone.tab`, and `zone1970.tab` for zones that differ since 1970) and the names of the country codes
(`iso3166.tab`). `tzselect` reads them.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/tzdata.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/tzdata-2026c.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   none

Installed folders
:   `/usr/share/zoneinfo` with 20 subfolders (`Africa`, `America` and its `Argentina`, `Indiana`, `Kentucky`,
    `North_Dakota`, `Antarctica`, `Arctic`, `Asia`, `Atlantic`, `Australia`, `Brazil`, `Canada`, `Chile`, `Etc`,
    `Europe`, `Indian`, `Mexico`, `Pacific`, `US`)

Other files
:   340 compiled zone files and 257 hard links to them; `zone.tab`, `zone1970.tab`, `iso3166.tab`

#### Short descriptions

`/usr/share/zoneinfo/AREA/CITY`
:   the compiled rules of one zone, such as `Europe/Berlin` or `Etc/UTC`.

`zone.tab`, `zone1970.tab`
:   tables of zones with country codes, coordinates and comments.

`iso3166.tab`
:   country codes with country names.

### Differences from Linux From Scratch 13.1

- The book builds the time zones as part of its glibc page; ConfOS makes them a package of their own. Reason not
  recorded.
- Only one tree is made: the book's `posix` and `right` trees (the second with leap seconds) are not built.
  Reason not recorded.
- `zic -d $ZONEINFO -p America/New_York` is not run. Reason not recorded.
- `tzselect` and the link `/etc/localtime` are not part of the build: `/etc/localtime` is rendered by `confos` from
  `setting timezone` (INTERFACE.md).

## 8.8 zlib-1.4 {#pkg-zlib}

zlib is a small library that compresses and decompresses data with the deflate method, the method of gzip and zip
files. ConfOS needs it to build its own packages (BASE.md, reason P): binutils, gcc, python, openssl and curl use it.
Its recipe is the shortest example of the usual pattern: configure, compile, install into `$DEST`.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `zlib-1.4.tar.gz`, 1.4 MiB, SHA-256 `02dd159783677a749c04adbdd02b55b8a2bcc7e054f51b76b549199a916ad584` |
| Installed | 254 KiB in 4 files |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/zlib.recipe`, release 0.84:

```
name: zlib
version: 1.4
source: zlib-1.4.tar.gz 02dd159783677a749c04adbdd02b55b8a2bcc7e054f51b76b549199a916ad584
build:
./configure --prefix=/usr
make
make DESTDIR=$DEST install
rm -f $DEST/usr/lib/libz.a
```

### The commands explained

`./configure --prefix=/usr` prepares the build. zlib has its own short configure script.

`--prefix=/usr`
:   install under `/usr`: the library in `/usr/lib`, the headers in `/usr/include`.

`make` compiles the shared and the static library.

`make DESTDIR=$DEST install` installs into the package folder; `DESTDIR` is put in front of every installation path
(see 8.1).

`rm -f $DEST/usr/lib/libz.a` removes the static library. The reason is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/zlib.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/zlib-1.4.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   libz.so.1.4, with the links libz.so and libz.so.1

Installed folders
:   `/usr/lib/pkgconfig`

Other files
:   `/usr/include/zlib.h`, `/usr/include/zconf.h`, `/usr/lib/pkgconfig/zlib.pc`

#### Short descriptions

`libz.so`
:   functions to compress and decompress data with deflate, in memory or as gzip files.

`zlib.h`, `zconf.h`
:   the interface of the library and its compile-time settings.

### Differences from Linux From Scratch 13.1

- The version is 1.4, not the 1.3.2 of Linux From Scratch 13.1: the version that fixes a fault named by a security
  advisory of 13.1 (section 1.2).
- The test (`make check`) is not run (section 4.5).
- Otherwise the commands are those of the book, installed into `$DEST` (see 8.1).

## 8.9 bzip2-1.0.8 {#pkg-bzip2}

bzip2 compresses files with the Burrows-Wheeler block sorting method; it usually makes smaller files than gzip and is
slower. The package has the programs and the library `libbz2`. ConfOS needs it to build its own packages (BASE.md,
reason P): it unpacks the `.tar.bz2` sources of elfutils, dropbear, libmnl and mtools. bzip2 has no configure script;
its two Makefiles are used directly.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `bzip2-1.0.8.tar.gz`, 791 KiB, SHA-256 `ab5a03176ee106d3f0fa90e381da478ddae405918153cca248e682cd0c4a2269` |
| Installed | 153 KiB in 7 files |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/bzip2.recipe`, release 0.84:

```
name: bzip2
version: 1.0.8
source: bzip2-1.0.8.tar.gz ab5a03176ee106d3f0fa90e381da478ddae405918153cca248e682cd0c4a2269
build:
sed -i 's@\(ln -s -f \)$(PREFIX)/bin/@\1@' Makefile
sed -i "s@(PREFIX)/man@(PREFIX)/share/man@g" Makefile
make -f Makefile-libbz2_so
make clean
make
make PREFIX=$DEST/usr install
cp -av libbz2.so.* $DEST/usr/lib
ln -sfv libbz2.so.1.0.8 $DEST/usr/lib/libbz2.so
ln -sfv libbz2.so.1.0.8 $DEST/usr/lib/libbz2.so.1
cp -v bzip2-shared $DEST/usr/bin/bzip2
for i in bzcat bunzip2; do ln -sfv bzip2 $DEST/usr/bin/$i; done
rm -fv $DEST/usr/lib/libbz2.a
```

### The commands explained

`sed -i 's@\(ln -s -f \)$(PREFIX)/bin/@\1@' Makefile` changes the `install` rule so that the links it makes
(`bzegrep`, `bzfgrep`, `bzless`, `bzcmp`) point to a bare name such as `bzgrep` instead of `$(PREFIX)/bin/bzgrep`.
Here `PREFIX` contains `$DEST`, so without this change the links would point into the package folder of the build.

`sed -i "s@(PREFIX)/man@(PREFIX)/share/man@g" Makefile` installs the manual pages in `share/man`; `confpkg` then
drops them with all documentation (see 8.1).

`make -f Makefile-libbz2_so` uses the second Makefile: it compiles the library with position-independent code,
links the shared library `libbz2.so.1.0.8` (with the name `libbz2.so.1.0` recorded in it) and a `bzip2-shared`
program that uses it. `-f FILE` reads `FILE` instead of `Makefile`.

`make clean` removes the object files of that step (the `clean` rule of `Makefile` does not remove the shared
library or `bzip2-shared`), so that the next step compiles everything again.

`make` builds the static library `libbz2.a` and the programs `bzip2` and `bzip2recover` linked with it. Its default
target also runs a short self-test: three sample files are compressed and three decompressed, and the results are
compared with `cmp` (the build log of 0.81 shows the six tests).

`make PREFIX=$DEST/usr install` installs the programs, scripts, header and static library. This Makefile has no
`DESTDIR`; the package folder is given through `PREFIX`.

`cp -av libbz2.so.* $DEST/usr/lib` copies the shared library and its link `libbz2.so.1.0`. `-a` keeps links as links
and keeps modes; `-v` prints each file.

`ln -sfv libbz2.so.1.0.8 $DEST/usr/lib/libbz2.so` and `... libbz2.so.1` make the links used by the linker and by
programs. `-s` symbolic, `-f` replace an existing file, `-v` print.

`cp -v bzip2-shared $DEST/usr/bin/bzip2` replaces the statically linked `bzip2` by the one that uses the shared
library.

`for i in bzcat bunzip2; do ln -sfv bzip2 $DEST/usr/bin/$i; done` replaces the copies `bzcat` and `bunzip2` by
links to `bzip2`.

`rm -fv $DEST/usr/lib/libbz2.a` removes the static library. The reason is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/bzip2.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/bzip2-1.0.8.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   bunzip2 and bzcat (links to bzip2), bzcmp (link to bzdiff), bzdiff, bzegrep and bzfgrep (links to bzgrep),
    bzgrep, bzip2, bzip2recover, bzless (link to bzmore), bzmore

Installed libraries
:   libbz2.so.1.0.8, with the links libbz2.so, libbz2.so.1 and libbz2.so.1.0

Installed folders
:   none

Other files
:   `/usr/include/bzlib.h`

#### Short descriptions

`bzip2`
:   compresses files, or decompresses them with `-d`.

`bunzip2`
:   decompresses files.

`bzcat`
:   decompresses to standard output.

`bzip2recover`
:   recovers the intact blocks of a damaged `.bz2` file.

`bzdiff`, `bzcmp`
:   run `diff` or `cmp` on compressed files.

`bzgrep`, `bzegrep`, `bzfgrep`
:   run `grep`, `grep -E` or `grep -F` on compressed files.

`bzmore`, `bzless`
:   page through compressed text files.

`libbz2.so`
:   the compression library used by the programs and by other packages.

`bzlib.h`
:   the interface of the library.

### Differences from Linux From Scratch 13.1

- The book's patch `bzip2-1.0.8-install_docs-1.patch` (it installs documentation) is not applied; `confpkg` drops
  documentation (see 8.1).
- `make install` gets `PREFIX=$DEST/usr` and the copies and links go into `$DEST` (see 8.1).
- Nothing else differs; the self-test inside `make` runs in both.

## 8.10 xz-5.8.4 {#pkg-xz}

xz compresses with the LZMA2 method, which gives smaller files than gzip and bzip2; it also reads the older `.lzma`
format. The package has the programs and the library `liblzma`. ConfOS needs it to build its own packages and to
apply the declaration (BASE.md, reasons P and A): it unpacks the `.tar.xz` sources, and every `.confpkg` file is a
tar archive compressed with xz through liblzma.

| | |
|---|---|
| Build time | 0.2 BU |
| Source | `xz-5.8.4.tar.xz`, 1.5 MiB, SHA-256 `4ce24038fd4221e0d13bc1a2de7a4db56e90b92b3bf75321f6c14be73f65de4b` |
| Installed | 638 KiB in 25 files |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/xz.recipe`, release 0.84:

```
name: xz
version: 5.8.4
source: xz-5.8.4.tar.xz 4ce24038fd4221e0d13bc1a2de7a4db56e90b92b3bf75321f6c14be73f65de4b
build:
./configure --prefix=/usr --disable-static --disable-nls
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure --prefix=/usr --disable-static --disable-nls` prepares the build.

`--prefix=/usr`
:   install under `/usr`.

`--disable-static`
:   build only the shared library, not `liblzma.a`.

`--disable-nls`
:   build without translated messages (Native Language Support). Every package of ConfOS is built this way;
    gettext is not in the base (BASE.md).

`make` compiles; `make DESTDIR=$DEST install` installs into the package folder.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/xz.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/xz-5.8.4.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   lzmadec, lzmainfo, xz, xzdec, xzdiff, xzgrep, xzless, xzmore; the links lzcat, lzma, unlzma, unxz, xzcat (to
    xz), lzcmp, lzdiff, xzcmp (to xzdiff), lzegrep, lzfgrep, lzgrep, xzegrep, xzfgrep (to xzgrep), lzless (to
    xzless), lzmore (to xzmore)

Installed libraries
:   liblzma.so.5.8.4, with the links liblzma.so and liblzma.so.5

Installed folders
:   `/usr/include/lzma`

Other files
:   `/usr/include/lzma.h` and 14 headers in `/usr/include/lzma`, `/usr/lib/pkgconfig/liblzma.pc`

#### Short descriptions

`xz`
:   compresses or decompresses `.xz` and `.lzma` files.

`unxz`, `xzcat`
:   decompress, to files or to standard output.

`lzma`, `unlzma`, `lzcat`
:   the same for the older `.lzma` format.

`xzdec`, `lzmadec`
:   small programs that only decompress `.xz` or `.lzma` files to standard output.

`lzmainfo`
:   shows the information stored in the header of an `.lzma` file.

`xzdiff`, `xzcmp`, `lzdiff`, `lzcmp`
:   run `diff` or `cmp` on compressed files.

`xzgrep`, `xzegrep`, `xzfgrep`, `lzgrep`, `lzegrep`, `lzfgrep`
:   run `grep` on compressed files.

`xzless`, `xzmore`, `lzless`, `lzmore`
:   page through compressed text files.

`liblzma.so`
:   the library that does the compression and decompression; used by `xz`, by Python's `lzma` module and therefore
    by `confpkg`.

### Differences from Linux From Scratch 13.1

- The version is 5.8.4, not the 5.8.3 of Linux From Scratch 13.1: the version that fixes a fault named by a
  security advisory of 13.1 (section 1.2).
- `--disable-nls` is added: no package of ConfOS has translations (BASE.md, gettext left out).
- `--docdir=/usr/share/doc/xz-5.8.4` is left out: `confpkg` drops documentation (see 8.1).
- The test (`make check`) is not run (section 4.5).

## 8.11 zstd-1.5.7 {#pkg-zstd}

Zstandard is a compression method that compresses and, above all, decompresses fast, at ratios close to xz. The
package has the program `zstd` and the library `libzstd`. ConfOS needs it to build its own packages and to apply the
declaration (BASE.md, reasons P and A): gcc and binutils are built with it, and the squashfs image of the root is
compressed with it.

| | |
|---|---|
| Build time | 0.3 BU |
| Source | `zstd-1.5.7.tar.gz`, 2.3 MiB, SHA-256 `eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3` |
| Installed | 2.5 MiB in 8 files |
| Needs at build time | `zlib`, `xz` |
| Build folder | not measured |

### The recipe

`recipes/zstd.recipe`, release 0.84:

```
name: zstd
version: 1.5.7
source: zstd-1.5.7.tar.gz eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3
needs: zlib xz
build:
make prefix=/usr
make prefix=/usr DESTDIR=$DEST install
rm -v $DEST/usr/lib/libzstd.a
```

### The commands explained

`make prefix=/usr` builds the default targets of the top Makefile, the library and the program. zstd has no
configure script.

`prefix=/usr`
:   the installation prefix, used by the install rules and for the paths in `libzstd.pc` (`lib/Makefile`,
    `programs/Makefile`).

The program Makefile tests whether zlib, liblzma and liblz4 can be linked and adds support for each one found. The
build log of 0.81 shows `.gz` and `.xz`/`.lzma` support and no `.lz4` support (lz4 is not in the base, BASE.md); this
is why the recipe needs zlib and xz.

`make prefix=/usr DESTDIR=$DEST install` installs the library, the headers, the pkg-config file, the program and its
links and scripts into the package folder.

`rm -v $DEST/usr/lib/libzstd.a` removes the static library. The reason is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/zstd.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/zstd-1.5.7.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   zstd, zstdgrep, zstdless; the links unzstd, zstdcat and zstdmt (to zstd)

Installed libraries
:   libzstd.so.1.5.7, with the links libzstd.so and libzstd.so.1

Installed folders
:   none

Other files
:   `/usr/include/zstd.h`, `zdict.h`, `zstd_errors.h`, `/usr/lib/pkgconfig/libzstd.pc`

#### Short descriptions

`zstd`
:   compresses or decompresses `.zst` files (and `.gz`, `.xz`, `.lzma` with this build).

`unzstd`, `zstdcat`
:   decompress, to files or to standard output.

`zstdmt`
:   `zstd` using several threads.

`zstdgrep`
:   runs `grep` on compressed files.

`zstdless`
:   pages through compressed text files.

`libzstd.so`
:   the Zstandard compression library.

### Differences from Linux From Scratch 13.1

- The test (`make check`) is not run (section 4.5).
- Otherwise the commands are those of the book, installed into `$DEST` (see 8.1).

## 8.12 file-5.48 {#pkg-file}

`file` tells what kind of data a file holds (an ELF program, a gzip archive, a shell script, ...) by comparing its
first bytes with a database of patterns. The package has the program, the library `libmagic` and the compiled
database. ConfOS needs it to build its own packages (BASE.md, reason P): libtool and configure scripts run it.

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `file-5.48.tar.gz`, 2.6 MiB, SHA-256 `ed14656883b23a364b4057c05595d93252da9bc473d30106519519d0da141283` |
| Installed | 10.5 MiB in 5 files |
| Needs at build time | `zlib`, `bzip2`, `xz`, `zstd` |
| Build folder | not measured |

### The recipe

`recipes/file.recipe`, release 0.84:

```
name: file
version: 5.48
source: file-5.48.tar.gz ed14656883b23a364b4057c05595d93252da9bc473d30106519519d0da141283
needs: zlib bzip2 xz zstd
build:
./configure --prefix=/usr --disable-libseccomp
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure --prefix=/usr --disable-libseccomp` prepares the build.

`--prefix=/usr`
:   install under `/usr`.

`--disable-libseccomp`
:   build without the libseccomp sandbox, which limits the system calls `file` may make; the default is to use it
    when found (`configure --help`). libseccomp is not a package of the base (BASE.md).

`make` compiles the library and the program, then uses the new program to compile the pattern database
`magic.mgc`. `make DESTDIR=$DEST install` installs into the package folder.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/file.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/file-5.48.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   file

Installed libraries
:   libmagic.so.1.0.0, with the links libmagic.so and libmagic.so.1

Installed folders
:   `/usr/share/misc`

Other files
:   `/usr/include/magic.h`, `/usr/lib/pkgconfig/libmagic.pc`, `/usr/share/misc/magic.mgc`

#### Short descriptions

`file`
:   prints the kind of each file named.

`libmagic.so`
:   the recognition functions, for programs that need them.

`magic.mgc`
:   the compiled database of patterns.

### Differences from Linux From Scratch 13.1

- `--disable-libseccomp` is added. Reason not recorded (libseccomp is not in the base).
- The test (`make check`) is not run (section 4.5).

## 8.13 ncurses-6.6 {#pkg-ncurses}

ncurses is the library for programs that draw on a text terminal: it moves the cursor, uses colours and reads keys
without knowing the terminal in advance, from the terminfo database of terminal descriptions. The package also has
the tools that compile and query that database. ConfOS needs it to boot and to build its own packages (BASE.md,
reasons B and P): bash, readline, procps and util-linux use it. It is built for wide characters (UTF-8); the
libraries carry a `w` in their names, and links give the plain names.

| | |
|---|---|
| Build time | 0.6 BU |
| Source | `ncurses-6.6.tar.gz`, 3.6 MiB, SHA-256 `355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11` |
| Installed | 3.5 MiB in 1900 files |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/ncurses.recipe`, release 0.84:

```
name: ncurses
version: 6.6
source: ncurses-6.6.tar.gz 355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11
build:
./configure --prefix=/usr --mandir=/usr/share/man --with-shared --without-debug --without-normal \
            --with-cxx-shared --enable-pc-files --with-pkg-config-libdir=/usr/lib/pkgconfig
make
make DESTDIR=$DEST install
sed -e 's/^#if.*XOPEN.*$/#if 1/' -i $DEST/usr/include/curses.h
for lib in ncurses form panel menu ; do
    ln -sfv lib${lib}w.so $DEST/usr/lib/lib${lib}.so
    ln -sfv ${lib}w.pc    $DEST/usr/lib/pkgconfig/${lib}.pc
done
ln -sfv libncursesw.so $DEST/usr/lib/libcurses.so
```

### The commands explained

`./configure ...` prepares the build:

`--prefix=/usr`
:   install under `/usr`.

`--mandir=/usr/share/man`
:   the folder of the manual pages (dropped later by `confpkg`, see 8.1).

`--with-shared`
:   build shared libraries.

`--without-debug`
:   do not build the debugging libraries.

`--without-normal`
:   do not build the static ("normal") libraries.

`--with-cxx-shared`
:   build the C++ binding as a shared library too (`libncurses++w.so`).

`--enable-pc-files`
:   write `.pc` files for pkg-config.

`--with-pkg-config-libdir=/usr/lib/pkgconfig`
:   put those `.pc` files in `/usr/lib/pkgconfig`.

Wide-character support is on by default in this version (`configure --help` offers `--disable-widec` to turn it
off).

`make` compiles the libraries and the programs. `make DESTDIR=$DEST install` installs into the package folder; as
part of it, the new `tic` compiles the terminfo source (`misc/terminfo.src`) into `/usr/share/terminfo`.

`sed -e 's/^#if.*XOPEN.*$/#if 1/' -i $DEST/usr/include/curses.h` replaces the line
`#if defined(_XOPEN_SOURCE_EXTENDED) || (defined(_XOPEN_SOURCE) && ...)` by `#if 1`. That test decides whether
`NCURSES_WIDECHAR` is 1; after the change the wide-character definitions of `curses.h` are always visible, which
matches the wide-character library that is installed.

The `for` loop makes, for each of `ncurses`, `form`, `panel` and `menu`, a link `lib${lib}.so` to the wide library
`lib${lib}w.so` and a link `${lib}.pc` to `${lib}w.pc`, so that programs that ask for the plain names are linked with
the wide libraries. `ln -sfv`: symbolic, replace an existing file, print.

`ln -sfv libncursesw.so $DEST/usr/lib/libcurses.so` does the same for programs that link with `-lcurses`.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/ncurses.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/ncurses-6.6.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   clear, infocmp, ncursesw6-config, tabs, tic, toe, tput, tset; the links captoinfo and infotocap (to tic), reset
    (to tset)

Installed libraries
:   libformw.so.6.6, libmenuw.so.6.6, libncurses++w.so.6.6, libncursesw.so.6.6, libpanelw.so.6.6, with the links
    `lib*w.so` and `lib*w.so.6` to each, and libncurses.so, libform.so, libpanel.so, libmenu.so, libcurses.so
    (to the wide libraries)

Installed folders
:   `/usr/share/terminfo` with 42 subfolders, `/usr/share/tabset`

Other files
:   17 headers in `/usr/include` (with the link `ncurses.h` to `curses.h`); five `.pc` files and the links `form.pc`,
    `menu.pc`, `ncurses.pc`, `panel.pc`; 1861 terminal descriptions and 1038 hard links to them in
    `/usr/share/terminfo`, and the link `/usr/lib/terminfo` to it; four tab stop files in `/usr/share/tabset`

#### Short descriptions

`clear`
:   clears the screen.

`infocmp`
:   compares terminfo descriptions or prints one as source.

`ncursesw6-config`
:   prints the compiler and linker options for building with ncurses.

`tabs`
:   sets the tab stops of the terminal.

`tic`
:   compiles terminfo source into the database.

`captoinfo`, `infotocap`
:   convert termcap descriptions to terminfo and back.

`toe`
:   lists the terminal types in the database.

`tput`
:   prints a terminal capability, for use in shell scripts (`tput clear`, `tput cols`).

`tset`, `reset`
:   initialise or reset the terminal.

`libncursesw.so`
:   the terminal library itself.

`libformw.so`
:   forms on the terminal.

`libmenuw.so`
:   menus on the terminal.

`libpanelw.so`
:   overlapping windows (panels).

`libncurses++w.so`
:   the C++ binding.

### Differences from Linux From Scratch 13.1

- The book installs into a temporary folder and copies the files over the running system; the recipe installs
  directly into `$DEST`, and `confpkg install` puts the files in place (see 8.1).
- The documentation copy (`cp -v -R doc ...`) is left out: `confpkg` drops documentation (see 8.1).
- The book's optional second build of the libraries with ABI version 5 (`libncurses.so.5`, for old programs
  distributed only as binaries) is not done. Reason not recorded.

## 8.14 readline-8.3 {#pkg-readline}

GNU readline gives programs a command line that can be edited, with history and completion. It reads its key
bindings from init files (`/etc/inputrc`, `~/.inputrc`, the file in `INPUTRC`). ConfOS needs it to boot and to build
its own packages (BASE.md, reasons B and P): bash, gawk, python and nftables use it. ConfOS adds a guard: an init file
is code (a key can be bound to a macro whose text is typed into the program), so readline refuses an init file that
the declaration does not record.

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `readline-8.3.tar.gz`, 3.3 MiB, SHA-256 `fe5383204467828cd495ee8d1d3c037a7eba1389c22bc6a041f627976f9061cc`; the folder `files/guards` of the ConfOS tree, 25 KiB, SHA-256 (`confpkg treesum`) `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131` |
| Installed | 552 KiB in 12 files |
| Needs at build time | `ncurses` |
| Build folder | not measured |

### The recipe

`recipes/readline.recipe`, release 0.84:

```
name: readline
version: 8.3
source: readline-8.3.tar.gz fe5383204467828cd495ee8d1d3c037a7eba1389c22bc6a041f627976f9061cc
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: ncurses
build:
python3 $SOURCES/guards/guard.py readline .
sed -e '270a\
     else\
       chars_avail = 1;'      \
    -e '288i\   result = -1;' \
    -i.orig input.c
sed -i '/MV.*old/d' Makefile.in
sed -i '/{OLDSUFF}/c:' support/shlib-install
sed -i 's/-Wl,-rpath,[^ ]*//' support/shobj-conf
./configure --prefix=/usr --disable-static --with-curses
make SHLIB_LIBS="-lncursesw"
make SHLIB_LIBS="-lncursesw" DESTDIR=$DEST install
```

### The commands explained

`python3 $SOURCES/guards/guard.py readline .` puts the ConfOS code check into the source in the current folder. It
copies `confos-code.h` into the tree, includes it in `bind.c` and changes the place where readline opens an init
file: after the file is opened, `confos_code_fd_allowed` checks the open descriptor. A regular file on a `noexec`
mount is refused with the message "ConfOS: refused: this file is not recorded in the declaration (saved code input)"; terminals and
pipes, files of the image, files in folders opened by `open` lines, and programs that run unconfined are allowed
(`files/guards/confos-code.h`). This closes `INPUTRC`, `~/.inputrc`, `$include` and bash's `bind -f` for files that
are not recorded (EXECUTORS.md, row "readline"; the Law, chapter 9). Each change names an exact anchor in the
source; if the anchor is not found exactly once, the script stops and the build fails.

`sed -e '270a\ ...' -e '288i\ ...' -i.orig input.c` changes the function of `input.c` that tells whether input is
waiting. After line 270 it adds `else chars_avail = 1;`: when the application's input hook reports input, that is
recorded. Before line 288 it adds `result = -1;`: after `select` reports the terminal readable, the next test (with
`FIONREAD`) runs and counts the waiting characters. `-i.orig` edits the file in place and keeps the old one as
`input.c.orig`; `a\` appends after the line, `i\` inserts before it.

`sed -i '/MV.*old/d' Makefile.in` deletes the lines of the install rule that rename existing static libraries to
`.old`.

`sed -i '/{OLDSUFF}/c:' support/shlib-install` replaces each line of the shared library install script that
mentions the `.old` suffix by `:`, the shell command that does nothing, so no existing library is renamed or
removed as `.old`.

`sed -i 's/-Wl,-rpath,[^ ]*//' support/shobj-conf` removes the `-Wl,-rpath,...` options from the link settings, so
the shared libraries carry no run path to their own folder.

`./configure --prefix=/usr --disable-static --with-curses` prepares the build:

`--prefix=/usr`
:   install under `/usr`.

`--disable-static`
:   do not build the static libraries.

`--with-curses`
:   use the curses library (ncurses) instead of the termcap library.

`make SHLIB_LIBS="-lncursesw"` compiles; `SHLIB_LIBS` adds `-lncursesw` to the link of the shared libraries, so
`libreadline.so` records that it needs `libncursesw.so`.

`make SHLIB_LIBS="-lncursesw" DESTDIR=$DEST install` installs into the package folder, with the same link setting.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/readline.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/readline-8.3.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   libhistory.so.8.3, libreadline.so.8.3, with the links libhistory.so, libhistory.so.8, libreadline.so,
    libreadline.so.8

Installed folders
:   `/usr/include/readline`

Other files
:   eight headers in `/usr/include/readline`; `/usr/lib/pkgconfig/history.pc`, `readline.pc`

#### Short descriptions

`libreadline.so`
:   line editing, key bindings and completion for programs that read commands.

`libhistory.so`
:   the history list: recall, search and save of earlier lines.

### Differences from Linux From Scratch 13.1

- The guard (`guard.py readline`) is added: init files that the declaration does not record are refused
  (EXECUTORS.md; the Law, chapter 9).
- The `input.c` edit comes first and the two `sed` lines of `Makefile.in` and `shlib-install` after it; the edits
  are the book's.
- `--docdir` and the installation of the documentation are left out: `confpkg` drops documentation (see 8.1).
- `make install` gets `SHLIB_LIBS="-lncursesw"` as well, and `DESTDIR=$DEST`. Reason for the first not recorded.

## 8.15 m4-1.4.21 {#pkg-m4}

GNU m4 is a macro processor: it copies its input to its output and replaces the macros it finds there, which may be
defined in the input itself. autoconf, bison and flex generate their output with it. ConfOS needs it to build its own
packages (BASE.md, reason P). Because an m4 input file is a program (its `syscmd` macro runs shell commands), ConfOS
adds a guard: m4 refuses to read a file that the declaration does not record.

| | |
|---|---|
| Build time | 0.7 BU |
| Source | `m4-1.4.21.tar.xz`, 2.0 MiB, SHA-256 `f25c6ab51548a73a75558742fb031e0625d6485fe5f9155949d6486a2408ab66`; the folder `files/guards` of the ConfOS tree, 25 KiB, SHA-256 (`confpkg treesum`) `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131` |
| Installed | 243 KiB in 1 file |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/m4.recipe`, release 0.84:

```
name: m4
version: 1.4.21
source: m4-1.4.21.tar.xz f25c6ab51548a73a75558742fb031e0625d6485fe5f9155949d6486a2408ab66
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
build:
python3 $SOURCES/guards/guard.py m4 .
# the manual page is made from src/m4.c by help2man (not in the base): keep it newer than the edit
touch doc/m4.1
./configure --prefix=/usr --disable-nls
make
make DESTDIR=$DEST install
```

### The commands explained

`python3 $SOURCES/guards/guard.py m4 .` puts the ConfOS code check into the source in the current folder. It copies
`confos-code.h` to `src/`, and makes two changes. In `src/path.c`, the function that opens every file m4 reads as
its program (input files named on the command line, `include` and `sinclude`, the frozen state of `-R`) checks the
open descriptor and fails with "permission denied" when `confos_code_fd_allowed` refuses it. In `src/m4.c`, before
m4 reads its standard input (`m4 < FILE`, `m4 -`), the same check is made, so a saved file redirected into m4 is
refused too. A regular file on a `noexec` mount is refused; terminals, pipes, files of the image and files in opened
folders are allowed (`files/guards/confos-code.h`; EXECUTORS.md, row "m4"; the Law, chapter 9). If an anchor of a
change is not found exactly once, the script stops and the build fails.

`touch doc/m4.1` gives the manual page a newer time than the edited `src/m4.c`. The recipe's comment gives the
reason: the manual page is made from `src/m4.c` by help2man, which is not in the base; without the `touch`, `make`
would try to make it again.

`./configure --prefix=/usr --disable-nls` prepares the build.

`--prefix=/usr`
:   install under `/usr`.

`--disable-nls`
:   build without translated messages; gettext is not in the base (BASE.md).

`make` compiles; `make DESTDIR=$DEST install` installs into the package folder.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/m4.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/m4-1.4.21.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   m4

Installed libraries
:   none

Installed folders
:   none

Other files
:   none

#### Short descriptions

`m4`
:   reads text, expands the macros in it and writes the result.

### Differences from Linux From Scratch 13.1

- The guard (`guard.py m4`) is added: input files, `include`, frozen state and standard input that the declaration
  does not record are refused (EXECUTORS.md; the Law, chapter 9).
- `touch doc/m4.1` is added, for the reason in the recipe's comment (help2man is not in the base).
- `--disable-nls` is added: no package of ConfOS has translations (BASE.md).
- The test (`make check`) is not run (section 4.5).

## 8.16 bc-7.0.3 {#pkg-bc}

This bc is an implementation of the POSIX calculator language `bc` with arbitrary precision, and of the stack
calculator `dc` in the same program. The kernel build uses `bc` to compute constants. ConfOS needs it to build its
own packages (BASE.md, reason P). A bc or dc program can run shell commands (dc's `!`), so ConfOS adds a guard:
program files and a program on standard input are refused when the declaration does not record them.

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `bc-7.0.3.tar.xz`, 464 KiB, SHA-256 `91eb74caed0ee6655b669711a4f350c25579778694df248e28363318e03c7fc4`; the folder `files/guards` of the ConfOS tree, 25 KiB, SHA-256 (`confpkg treesum`) `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131` |
| Installed | 195 KiB in 1 file |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/bc.recipe`, release 0.84:

```
name: bc
version: 7.0.3
source: bc-7.0.3.tar.xz 91eb74caed0ee6655b669711a4f350c25579778694df248e28363318e03c7fc4
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
build:
python3 $SOURCES/guards/guard.py bc .
CC='gcc -std=c99' ./configure --prefix=/usr -G -O3 -r
make
make DESTDIR=$DEST install
```

### The commands explained

`python3 $SOURCES/guards/guard.py bc .` puts the ConfOS code check into `src/read.c` (the header goes to
`include/confos-code.h`). When bc or dc opens a program file, the open descriptor is checked and a refused file is a
fatal file error. Before bc or dc reads standard input (the program when no file is named, dc's `?` and bc's
`read()`), standard input is checked and the program exits with status 1 if it is a saved file that is refused. A
regular file on a `noexec` mount is refused; terminals, pipes, files of the image and files in opened folders are
allowed (`files/guards/confos-code.h`; EXECUTORS.md, rows "bc" and "dc"; the Law, chapter 9).

`CC='gcc -std=c99' ./configure --prefix=/usr -G -O3 -r` prepares the build with bc's own configure script:

`CC='gcc -std=c99'`
:   the compiler command: gcc, compiling the C99 language.

`--prefix=/usr`
:   install under `/usr`.

`-G`
:   do not generate the tests that need a GNU bc to produce their expected results (`configure --help`).

`-O3`
:   compile with optimisation level 3.

`-r`
:   use the readline library for line editing and history at the interactive prompt. The build log of 0.81 shows
    `-DBC_ENABLE_READLINE=1` and linking with `-lreadline`.

`make` compiles; `make DESTDIR=$DEST install` installs `bc` and the link `dc` into the package folder.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/bc.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/bc-7.0.3.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   bc, dc (link to bc)

Installed libraries
:   none

Installed folders
:   none

Other files
:   none

#### Short descriptions

`bc`
:   the calculator language with arbitrary precision.

`dc`
:   the reverse-polish stack calculator (the same program, started under another name).

### Differences from Linux From Scratch 13.1

- The guard (`guard.py bc`) is added: program files and standard input that the declaration does not record are
  refused (EXECUTORS.md; the Law, chapter 9).
- The test (`make test`) is not run (section 4.5).
- Otherwise the commands are those of the book, installed into `$DEST` (see 8.1).

## 8.17 flex-2.6.4 {#pkg-flex}

flex generates scanners: from a description made of regular expressions and C code it writes a C program that
splits input into tokens. ConfOS needs it to build its own packages (BASE.md, reason P): the kernel, grub and
`apparmor_parser` are built with it. flex runs m4 on its skeleton while it generates a scanner, so it needs m4.

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `flex-2.6.4.tar.gz`, 1.4 MiB, SHA-256 `e87aae032bf07c26f85ac0ed3250998c37621d95f8bd748b31f15b33c45ee995` |
| Installed | 472 KiB in 3 files |
| Needs at build time | `m4` |
| Build folder | not measured |

### The recipe

`recipes/flex.recipe`, release 0.84:

```
name: flex
version: 2.6.4
source: flex-2.6.4.tar.gz e87aae032bf07c26f85ac0ed3250998c37621d95f8bd748b31f15b33c45ee995
needs: m4
build:
./configure --prefix=/usr --disable-static --disable-nls
make
make DESTDIR=$DEST install
ln -sv flex $DEST/usr/bin/lex
```

### The commands explained

`./configure --prefix=/usr --disable-static --disable-nls` prepares the build.

`--prefix=/usr`
:   install under `/usr`.

`--disable-static`
:   do not build the static library `libfl.a`.

`--disable-nls`
:   build without translated messages; gettext is not in the base (BASE.md).

`make` compiles; `make DESTDIR=$DEST install` installs into the package folder.

`ln -sv flex $DEST/usr/bin/lex` makes `lex` a link to `flex`, so that build files that call the traditional `lex`
use flex. `-s` symbolic, `-v` print.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/flex.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/flex-2.6.4.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   flex; the links flex++ and lex (to flex)

Installed libraries
:   libfl.so.2.0.0, with the links libfl.so and libfl.so.2

Installed folders
:   none

Other files
:   `/usr/include/FlexLexer.h`

#### Short descriptions

`flex`
:   generates a scanner in C from a description of patterns.

`flex++`
:   the same, generating a C++ scanner class.

`lex`
:   flex under the traditional name.

`libfl.so`
:   a small library with default `main` and `yywrap` functions for scanners.

`FlexLexer.h`
:   the C++ scanner class interface.

### Differences from Linux From Scratch 13.1

- `--disable-nls` is added: no package of ConfOS has translations (BASE.md).
- `--docdir` and the link of the manual page `lex.1` are left out: `confpkg` drops documentation (see 8.1).
- The test (`make check`) is not run (section 4.5).

## 8.18 pkgconf-3.0.5 {#pkg-pkgconf}

pkgconf answers the questions of build scripts about installed libraries: which compiler and linker options a
library needs, and which version is installed, from the `.pc` files the libraries install. It is also installed as
`pkg-config`, the older program it replaces. ConfOS needs it to build its own packages (BASE.md, reason P): the
configure scripts of nftables, iproute2 and curl find their libraries with it.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `pkgconf-3.0.5.tar.xz`, 417 KiB, SHA-256 `3acd3a8a3cce65a8d620321855d92fb602e026cbe8e13ee36bdec58483b59ace` |
| Installed | 383 KiB in 12 files |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/pkgconf.recipe`, release 0.84:

```
name: pkgconf
version: 3.0.5
source: pkgconf-3.0.5.tar.xz 3acd3a8a3cce65a8d620321855d92fb602e026cbe8e13ee36bdec58483b59ace
build:
./configure --prefix=/usr --disable-static
make
make DESTDIR=$DEST install
ln -sv pkgconf $DEST/usr/bin/pkg-config
```

### The commands explained

`./configure --prefix=/usr --disable-static` prepares the build with the configure script that pkgconf 3.0.5 still
ships.

`--prefix=/usr`
:   install under `/usr`.

`--disable-static`
:   do not build the static library `libpkgconf.a`.

`make` compiles; `make DESTDIR=$DEST install` installs into the package folder.

`ln -sv pkgconf $DEST/usr/bin/pkg-config` makes `pkg-config` a link to `pkgconf`, the name that configure scripts
call.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/pkgconf.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/pkgconf-3.0.5.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   bomtool, pccritic, pkgconf, spdxtool; the link pkg-config (to pkgconf)

Installed libraries
:   libpkgconf.so.8.0.0, with the links libpkgconf.so and libpkgconf.so.8

Installed folders
:   `/usr/include/pkgconf`, `/usr/include/pkgconf/libpkgconf`, `/usr/share/aclocal`

Other files
:   five headers in `/usr/include/pkgconf/libpkgconf`, `/usr/lib/pkgconfig/libpkgconf.pc`,
    `/usr/share/aclocal/pkg.m4`

#### Short descriptions

`pkgconf`, `pkg-config`
:   print the compiler and linker options and the versions of installed libraries.

`bomtool`
:   writes a software bill of materials in the SPDX format for a set of pkg-config modules.

`spdxtool`
:   the same in the SPDX Lite 3.0.1 format.

`pccritic`
:   scores the quality of `.pc` files.

`libpkgconf.so`
:   the library that does the work of these programs.

`pkg.m4`
:   the autoconf macros (`PKG_CHECK_MODULES` and others) that configure scripts use to call pkg-config.

### Differences from Linux From Scratch 13.1

- The book builds pkgconf with meson and ninja; the recipe uses its configure script, because meson and ninja are not
  in the base (BASE.md, table of release 0.80).
- With that change, `--disable-static` is given, and the book's renaming of the documentation folder and the link of
  the manual page `pkg-config.1` are left out (`confpkg` drops documentation, see 8.1).
- The test (`ninja test`) is not run (section 4.5).

## 8.19 binutils-2.47 {#pkg-binutils}

GNU binutils are the tools that turn the assembly language written by the compiler into object files and link those
into programs and libraries, and the tools that inspect and change them: the assembler `as`, the linker `ld`, `ar`,
`nm`, `objdump`, `strip` and others. ConfOS needs them to build its own packages (BASE.md, reason P): every C program
goes through `as` and `ld`, and `confpkg` strips debugging information with `strip`. The time this package takes to
build is the unit of time of this book: 1 BU.

| | |
|---|---|
| Build time | 1.0 BU |
| Source | `binutils-2.47.tar.xz`, 27.7 MiB, SHA-256 `154ab23b60070e8f27013c22977f1129425d67d1e8acd6e13010e617811e4cff` |
| Installed | 8.7 MiB in 126 files |
| Needs at build time | `zlib`, `zstd` |
| Build folder | not measured |

### The recipe

`recipes/binutils.recipe`, release 0.84:

```
name: binutils
version: 2.47
source: binutils-2.47.tar.xz 154ab23b60070e8f27013c22977f1129425d67d1e8acd6e13010e617811e4cff
needs: zlib zstd
build:
mkdir -v build
cd build
../configure --prefix=/usr --sysconfdir=/etc --enable-ld=default --enable-plugins --enable-shared \
             --disable-werror --enable-64-bit-bfd --enable-new-dtags --with-system-zlib \
             --enable-default-hash-style=gnu --with-lib-path=/usr/lib --disable-nls --enable-gprofng=no
make tooldir=/usr
make tooldir=/usr DESTDIR=$DEST install
rm -rfv $DEST/usr/lib/lib{bfd,ctf,ctf-nobfd,gprofng,opcodes,sframe}.a
```

### The commands explained

`mkdir -v build` and `cd build`: binutils is built in a folder separate from its source.

`../configure ...` prepares the build:

`--prefix=/usr`
:   install under `/usr`.

`--sysconfdir=/etc`
:   the folder for configuration files: `/etc` instead of `/usr/etc`.

`--enable-ld=default`
:   build the BFD linker `ld` and install it as the default `ld` (and as `ld.bfd`) (`configure.ac`).

`--enable-plugins`
:   build the tools with support for plugins (`config/plugins.m4`); `/usr/lib/bfd-plugins` is the folder of
    plugins.

`--enable-shared`
:   build the libraries of binutils (`libbfd`, `libopcodes`, `libctf`, `libsframe`) as shared libraries.

`--disable-werror`
:   do not treat compiler warnings as errors (`bfd/warning.m4`).

`--enable-64-bit-bfd`
:   64-bit support in the BFD library even on hosts with a narrower word; on x86-64 it is there anyway
    (`bfd/configure.ac`).

`--enable-new-dtags`
:   the linker writes `DT_RUNPATH` instead of `DT_RPATH` by default for a run path (`ld/configure.ac`).

`--with-system-zlib`
:   use the installed zlib instead of the copy in the binutils source (`configure.ac`).

`--enable-default-hash-style=gnu`
:   the linker makes only the GNU hash table (`.gnu.hash`) for symbol lookup by default, instead of both it and the
    classic `.hash` (`ld/configure.ac`, `ld/ld.texi`).

`--with-lib-path=/usr/lib`
:   the linker's default list of folders to search for libraries is `/usr/lib` (`ld/configure.ac`).

`--disable-nls`
:   build without translated messages; gettext is not in the base (BASE.md).

`--enable-gprofng=no`
:   do not build gprofng, the newer profiler of binutils (`configure.ac`, `--disable-gprofng`).

`make tooldir=/usr` compiles everything. `tooldir` is where binutils keep files for their target, normally
`/usr/x86_64-pc-linux-gnu` (`$(exec_prefix)/$(target_alias)` in `ld/Makefile.am`); with `/usr`, the linker scripts
go to `/usr/lib/ldscripts` and the programs that binutils install for the target land in `/usr/bin`, no separate
target folder is made.

`make tooldir=/usr DESTDIR=$DEST install` installs into the package folder with the same setting.

`rm -rfv $DEST/usr/lib/lib{bfd,ctf,ctf-nobfd,gprofng,opcodes,sframe}.a` removes the static libraries (bash expands
the braces into six names; `libgprofng.a` does not exist here, because gprofng is not built, and `-f` ignores it). The
reason is not recorded. `-r` removes folders too, `-f` ignores missing files, `-v` prints.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/binutils.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/binutils-2.47.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   addr2line, ar, as, c++filt, elfedit, gprof, ld, ld.bfd (hard link to ld), nm, objcopy, objdump, ranlib, readelf,
    size, strings, strip

Installed libraries
:   libbfd-2.47.20260726.so, libctf.so.0.0.0, libctf-nobfd.so.0.0.0, libopcodes-2.47.20260726.so,
    libsframe.so.3.0.0, `bfd-plugins/libdep.so`; with the links libbfd.so, libopcodes.so, libctf.so, libctf.so.0,
    libctf-nobfd.so, libctf-nobfd.so.0, libsframe.so, libsframe.so.3

Installed folders
:   `/usr/lib/bfd-plugins`, `/usr/lib/ldscripts`

Other files
:   11 headers in `/usr/include` (`bfd.h`, `bfdlink.h`, `ctf.h`, `ctf-api.h`, `dis-asm.h`, `plugin-api.h`,
    `sframe.h`, `sframe-api.h`, `ansidecl.h`, `diagnostics.h`, `symcat.h`); 94 linker scripts in
    `/usr/lib/ldscripts`

#### Short descriptions

`addr2line`
:   turns addresses in a program into file names and line numbers.

`ar`
:   creates and changes archives (static libraries).

`as`
:   the assembler: turns assembly language into object files.

`c++filt`
:   turns encoded C++ symbol names back into readable ones.

`elfedit`
:   changes fields of the header of ELF files.

`gprof`
:   shows the call graph and time profile written by a program compiled for profiling.

`ld`, `ld.bfd`
:   the linker: joins object files and libraries into a program or library.

`nm`
:   lists the symbols of object files.

`objcopy`
:   copies object files, converting formats or removing and adding sections.

`objdump`
:   shows the contents of object files, including disassembly.

`ranlib`
:   writes the index of an archive.

`readelf`
:   shows the structures of ELF files.

`size`
:   prints the sizes of the sections of object files.

`strings`
:   prints the printable character sequences in files.

`strip`
:   removes symbols and debugging information from object files.

`libbfd`
:   the Binary File Descriptor library: reads and writes object files of many formats.

`libopcodes`
:   tables and functions to assemble and disassemble machine instructions.

`libctf`, `libctf-nobfd`
:   read and write the Compact C Type Format (type information); the second without libbfd.

`libsframe`
:   reads and writes the SFrame format of stack trace information.

`bfd-plugins/libdep.so`
:   a linker plugin that adds the dependencies recorded in an archive.

### Differences from Linux From Scratch 13.1

- `--disable-nls` is added: no package of ConfOS has translations (BASE.md).
- `--enable-gprofng=no` is added (stage 1 builds binutils with it too, `scripts/stage1-cross.sh`). Reason not
  recorded.
- The test suite (`make -k check`) is not run. The test frameworks tcl, expect and dejagnu are not in the base
  (BASE.md); a reason for leaving the tests out is not recorded.
- The book also removes `/usr/share/doc/gprofng/`; here there is no gprofng and `confpkg` drops documentation (see
  8.1).

## 8.20 gmp-6.3.0 {#pkg-gmp}

GMP, the GNU Multiple Precision Arithmetic Library, computes with integers, fractions and floating-point numbers of
any size. ConfOS needs it to build its own packages and to pass the checks (BASE.md, reasons P and C): gcc needs it,
and nftables uses it.

| | |
|---|---|
| Build time | 0.4 BU |
| Source | `gmp-6.3.0.tar.xz`, 2.0 MiB, SHA-256 `a3c2b80201b89e68616f4ad30bc66aee4927c3ce50e33929ca819d5c43538898` |
| Installed | 776 KiB in 6 files |
| Needs at build time | `m4` |
| Build folder | not measured |

### The recipe

`recipes/gmp.recipe`, release 0.84:

```
name: gmp
version: 6.3.0
source: gmp-6.3.0.tar.xz a3c2b80201b89e68616f4ad30bc66aee4927c3ce50e33929ca819d5c43538898
needs: m4
build:
sed -i '/long long t1;/,+1s/()/(...)/' configure
./configure --prefix=/usr --enable-cxx --disable-static --host=x86_64-pc-linux-gnu
make
make DESTDIR=$DEST install
```

### The commands explained

`sed -i '/long long t1;/,+1s/()/(...)/' configure` edits a test program inside `configure`. The test declares
`void g(){}` and later calls `g` with six arguments. A compiler that follows the C23 standard reads `()` as "no
parameters" and rejects the call, so the test of the compiler would fail. The `sed` changes, on the line with
`long long t1;` and the line after it, `()` to `(...)`, which accepts any arguments.

`./configure --prefix=/usr --enable-cxx --disable-static --host=x86_64-pc-linux-gnu` prepares the build:

`--prefix=/usr`
:   install under `/usr`.

`--enable-cxx`
:   also build the C++ interface (`libgmpxx`, `gmpxx.h`).

`--disable-static`
:   do not build the static libraries.

`--host=x86_64-pc-linux-gnu`
:   the system the library will run on. Without the option GMP uses the build system as `config.guess` reports
    it, which can name the exact processor of the build machine, and builds code for that processor. The GMP
    manual advises package builders to name with `--host` the least common processor among the computers that may
    use the package (`doc/gmp.texi`, "Build Options" and "Notes for Package Builders"). The build log of 0.81 shows
    the build system as a particular processor model and the host as plain `x86_64-pc-linux-gnu`.

`make` compiles; `make DESTDIR=$DEST install` installs into the package folder.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/gmp.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/gmp-6.3.0.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   libgmp.so.10.5.0, libgmpxx.so.4.7.0, with the links libgmp.so, libgmp.so.10, libgmpxx.so, libgmpxx.so.4

Installed folders
:   none

Other files
:   `/usr/include/gmp.h`, `gmpxx.h`; `/usr/lib/pkgconfig/gmp.pc`, `gmpxx.pc`

#### Short descriptions

`libgmp.so`
:   arithmetic on integers, rationals and floating-point numbers of any precision.

`libgmpxx.so`
:   the C++ classes for the same.

### Differences from Linux From Scratch 13.1

- `--host=x86_64-pc-linux-gnu` is added. Reason not recorded.
- `--docdir`, `make html` and `make install-html` are left out: `confpkg` drops documentation (see 8.1).
- The test suite (`make check`) and the count of its passed tests are not run (section 4.5).

## 8.21 mpfr-4.2.2 {#pkg-mpfr}

MPFR computes with floating-point numbers of any precision and rounds every result correctly, in the way IEEE 754
defines for the usual sizes. It is built on GMP. ConfOS needs it to build its own packages (BASE.md, reason P): gcc
needs it.

| | |
|---|---|
| Build time | 0.2 BU |
| Source | `mpfr-4.2.2.tar.xz`, 1.4 MiB, SHA-256 `b67ba0383ef7e8a8563734e2e889ef5ec3c3b898a01d00fa0a6869ad81c6ce01` |
| Installed | 851 KiB in 4 files |
| Needs at build time | `gmp` |
| Build folder | not measured |

### The recipe

`recipes/mpfr.recipe`, release 0.84:

```
name: mpfr
version: 4.2.2
source: mpfr-4.2.2.tar.xz b67ba0383ef7e8a8563734e2e889ef5ec3c3b898a01d00fa0a6869ad81c6ce01
needs: gmp
build:
./configure --prefix=/usr --disable-static --enable-thread-safe
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure --prefix=/usr --disable-static --enable-thread-safe` prepares the build:

`--prefix=/usr`
:   install under `/usr`.

`--disable-static`
:   do not build the static library.

`--enable-thread-safe`
:   build MPFR thread-safe, with thread-local storage for its global state (`configure --help`).

`make` compiles; `make DESTDIR=$DEST install` installs into the package folder.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/mpfr.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/mpfr-4.2.2.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   libmpfr.so.6.2.2, with the links libmpfr.so and libmpfr.so.6

Installed folders
:   none

Other files
:   `/usr/include/mpfr.h`, `mpf2mpfr.h`; `/usr/lib/pkgconfig/mpfr.pc`

#### Short descriptions

`libmpfr.so`
:   floating-point arithmetic of any precision with correct rounding.

`mpf2mpfr.h`
:   lets programs written for GMP's `mpf` functions use MPFR instead.

### Differences from Linux From Scratch 13.1

- `--docdir`, `make html` and `make install-html` are left out: `confpkg` drops documentation (see 8.1).
- The test suite (`make check`) is not run (section 4.5).

## 8.22 mpc-1.4.1 {#pkg-mpc}

GNU MPC computes with complex numbers of any precision, with correct rounding, on top of GMP and MPFR. ConfOS needs
it to build its own packages (BASE.md, reason P): gcc needs it.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `mpc-1.4.1.tar.xz`, 520 KiB, SHA-256 `91204cd32f164bd3b7c992d4a6a8ce6519511aadab30f78b6982d0bf8d73e931` |
| Installed | 175 KiB in 3 files |
| Needs at build time | `gmp`, `mpfr` |
| Build folder | not measured |

### The recipe

`recipes/mpc.recipe`, release 0.84:

```
name: mpc
version: 1.4.1
source: mpc-1.4.1.tar.xz 91204cd32f164bd3b7c992d4a6a8ce6519511aadab30f78b6982d0bf8d73e931
needs: gmp mpfr
build:
./configure --prefix=/usr --disable-static
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure --prefix=/usr --disable-static` prepares the build.

`--prefix=/usr`
:   install under `/usr`.

`--disable-static`
:   do not build the static library.

`make` compiles; `make DESTDIR=$DEST install` installs into the package folder.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/mpc.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/mpc-1.4.1.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   libmpc.so.3.4.1, with the links libmpc.so and libmpc.so.3

Installed folders
:   none

Other files
:   `/usr/include/mpc.h`, `/usr/lib/pkgconfig/mpc.pc`

#### Short descriptions

`libmpc.so`
:   arithmetic on complex numbers of any precision with correct rounding.

### Differences from Linux From Scratch 13.1

- `--docdir`, `make html` and `make install-html` are left out: `confpkg` drops documentation (see 8.1).
- The test suite (`make check`) is not run (section 4.5).

## 8.23 libxcrypt-4.5.2 {#pkg-libxcrypt}

libxcrypt provides `crypt` and related functions: they turn a password into a one-way hash and check a password
against a stored hash. ConfOS needs it to boot (BASE.md, reason B): `login`, `passwd` and dropbear check passwords
with it. This is why a `password` line of a declaration holds a crypt hash, never the password itself
(INTERFACE.md).

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `libxcrypt-4.5.2.tar.xz`, 654 KiB, SHA-256 `71513a31c01a428bccd5367a32fd95f115d6dac50fb5b60c779d5c7942aec071` |
| Installed | 226 KiB in 3 files |
| Needs at build time | only the build set (see 8.1) |
| Build folder | not measured |

### The recipe

`recipes/libxcrypt.recipe`, release 0.84:

```
name: libxcrypt
version: 4.5.2
source: libxcrypt-4.5.2.tar.xz 71513a31c01a428bccd5367a32fd95f115d6dac50fb5b60c779d5c7942aec071
build:
sed -i '/strchr/s/const//' lib/crypt-{sm3,gost}-yescrypt.c
./configure --prefix=/usr --enable-hashes=strong,glibc --enable-obsolete-api=no \
            --disable-static --disable-failure-tokens
make
make DESTDIR=$DEST install
```

### The commands explained

`sed -i '/strchr/s/const//' lib/crypt-{sm3,gost}-yescrypt.c` removes `const` from the lines that call `strchr` in
the two files: `strchr ((const char *) intbuf->retval + 3, '$')` becomes a call with a plain `char *`. Since glibc
2.43, `strchr` given a `const` pointer returns a `const` pointer (glibc NEWS, ISO C23); the result is stored in a
`char *`, and this package compiles with `-Werror` (build log of 0.81), so the unchanged lines would stop the build.

`./configure ...` prepares the build:

`--prefix=/usr`
:   install under `/usr`.

`--enable-hashes=strong,glibc`
:   build the hash methods marked STRONG or GLIBC in `lib/hashes.conf`: yescrypt, gost-yescrypt, sm3-yescrypt,
    scrypt, bcrypt (`$2b$`, `$2y$`, `$2a$`), sha512crypt, and for compatibility with glibc's old `crypt` also
    sha256crypt, md5crypt and descrypt.

`--enable-obsolete-api=no`
:   leave out every interface kept only for old binaries; the library is then named `libcrypt.so.2`
    (`configure --help`).

`--disable-static`
:   do not build the static library.

`--disable-failure-tokens`
:   `crypt` and `crypt_r` return a null pointer when they fail, instead of a special string that is not the hash of
    any password (`configure --help`).

`make` compiles; `make DESTDIR=$DEST install` installs into the package folder.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/libxcrypt.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/libxcrypt-4.5.2.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   libcrypt.so.2.0.0, with the links libcrypt.so and libcrypt.so.2

Installed folders
:   none

Other files
:   `/usr/include/crypt.h`; `/usr/lib/pkgconfig/libxcrypt.pc` and the link `libcrypt.pc` to it

#### Short descriptions

`libcrypt.so`
:   password hashing: `crypt`, `crypt_r`, `crypt_gensalt` and related functions.

`crypt.h`
:   the interface of the library.

### Differences from Linux From Scratch 13.1

- The test suite (`make check`) is not run (section 4.5).
- The book's optional second build of `libcrypt.so.1` (with `--enable-obsolete-api=glibc`, for old programs
  distributed only as binaries) is not done. Reason not recorded.

## 8.24 shadow-4.20.2 {#pkg-shadow}

Shadow holds the programs that deal with accounts and passwords: `login`, `passwd`, `su`, and the tools that
create, change and delete users and groups (`useradd`, `usermod`, `groupadd` and others). Password hashes live in
`/etc/shadow`, which only the superuser can read. ConfOS needs the package to boot (the console prompt hands the
person to `login`) and to pass the checks, whose accounts tool is `useradd`/`usermod`/`groupadd` (BASE.md, reasons B
and C). On a running ConfOS these tools cannot change an account: the files of `/etc` are in the read-only image, and
accounts come from the declaration (the Law, chapter 9).

| | |
|---|---|
| Build time | 0.2 BU |
| Source | `shadow-4.20.2.tar.xz`, 2.2 MiB, SHA-256 `b89f432b75ae55a2d852b446d0365484795fdf533ab97d550e325fa15594a224` |
| Installed | 2.6 MiB in 35 files |
| Needs at build time | `libxcrypt` |
| Build folder | not measured |

### The recipe

`recipes/shadow.recipe`, release 0.84:

```
name: shadow
version: 4.20.2
source: shadow-4.20.2.tar.xz b89f432b75ae55a2d852b446d0365484795fdf533ab97d550e325fa15594a224
needs: libxcrypt
build:
find man -name Makefile.in -exec sed -i 's/getspnam\.3 / /' {} \;
find man -name Makefile.in -exec sed -i 's/passwd\.5 / /'   {} \;
sed -e 's:#ENCRYPT_METHOD SHA512:ENCRYPT_METHOD YESCRYPT:' \
    -e 's:/var/spool/mail:/var/mail:'                      \
    -e '/PATH=/{s@/sbin:@@;s@/bin:@@}'                     \
    -i etc/login.defs
./configure --sysconfdir=/etc --disable-static --with-{b,yes}crypt --without-libbsd \
            --with-group-name-max-length=32 --disable-nls --without-acl --without-attr \
            --without-libpam --without-selinux --disable-man --disable-logind
make
make exec_prefix=/usr DESTDIR=$DEST install
mkdir -p $DEST/etc/default
printf 'GROUP=999\nHOME=/home\nINACTIVE=-1\nEXPIRE=\nSHELL=/bin/bash\nSKEL=/etc/skel\nCREATE_MAIL_SPOOL=no\n' > $DEST/etc/default/useradd
```

### The commands explained

The two `find` lines look for every `Makefile.in` below the folder `man` and strike the manual pages `getspnam.3`
and `passwd.5` from the lists of pages to install. With `--disable-man` (below) the folder `man` is not entered by
the build at all (the top `Makefile.am` adds `man` only when manual pages are regenerated), so in this recipe the two
lines change nothing in the package.

`-name Makefile.in`
:   select files with this name.

`-exec sed -i '...' {} \;`
:   run `sed` once for each file found; `{}` stands for the file name, `\;` ends the command.

`sed -i 's/getspnam\.3 / /'`
:   edit the file in place, replacing the text `getspnam.3 ` (the dot escaped) by a space.

The second `sed` edits `etc/login.defs`, the settings file the shadow programs read, before it is installed:

`-e 's:#ENCRYPT_METHOD SHA512:ENCRYPT_METHOD YESCRYPT:'`
:   turn the commented example line into a real setting: new passwords are hashed with yescrypt, a method that
    libxcrypt (8.23) provides. The installed file has `ENCRYPT_METHOD YESCRYPT`.

`-e 's:/var/spool/mail:/var/mail:'`
:   the mail folder of accounts becomes `/var/mail` (`MAIL_DIR /var/mail` in the installed file).

`-e '/PATH=/{s@/sbin:@@;s@/bin:@@}'`
:   in each line that contains `PATH=`, delete the first `/sbin:` and the first `/bin:`. The installed file has
    `ENV_SUPATH PATH=/usr/sbin:/usr/bin` and `ENV_PATH PATH=/usr/bin`: the root of ConfOS has only the merged
    layout under `/usr` (see 8.1).

`-i etc/login.defs`
:   write the result back into the same file.

`./configure` prepares the build. Shadow's `configure` takes `/usr` as its prefix when none is given.

`--sysconfdir=/etc`
:   settings files (`login.defs`, `limits`, `login.access`) go to `/etc`.

`--disable-static`
:   build `libsubid` only as a shared library, without the static `.a` file.

`--with-{b,yes}crypt`
:   bash expands this to `--with-bcrypt --with-yescrypt`: allow the bcrypt and the yescrypt hashing methods (both off
    by default).

`--without-libbsd`
:   do not use the libbsd library even if it is found.

`--with-group-name-max-length=32`
:   the longest group name accepted is 32 characters (this is also the default of 4.20.2).

`--disable-nls`
:   no translated messages (Native Language Support).

`--without-acl`
:   do not use access control lists, even if libacl is found.

`--without-attr`
:   `configure` of shadow 4.20.2 does not know this option: the build log shows `configure: WARNING: unrecognized
    options: --without-attr`, and the option is ignored.

`--without-libpam`
:   do not use PAM (pluggable authentication modules); the programs check passwords themselves.

`--without-selinux`
:   no SELinux support.

`--disable-man`
:   do not regenerate the manual pages from their DocBook sources (the default of 4.20.2 is already "no").

`--disable-logind`
:   no integration with systemd-logind.

`make` compiles the programs and `libsubid`.

`make exec_prefix=/usr DESTDIR=$DEST install` installs into `$DEST` (see 8.1). When the prefix is `/usr`,
shadow's `configure` sets the program prefix (`exec_prefix`) to empty, which would put the programs into `/bin` and
`/sbin`; `exec_prefix=/usr` on the command line puts them into `/usr/bin` and `/usr/sbin` instead.

`mkdir -p $DEST/etc/default` creates the folder (`-p`: with its parents, no error if it exists).

`printf '...' > $DEST/etc/default/useradd` writes the file of defaults that `useradd` reads when a new account is
made: `GROUP=999` (the group of a new user when none is named), `HOME=/home` (where home folders are made),
`INACTIVE=-1` (an expired password never disables the account), `EXPIRE=` (no date when the account expires),
`SHELL=/bin/bash`, `SKEL=/etc/skel` (the folder whose files are copied into a new home), `CREATE_MAIL_SPOOL=no` (no
mail file for a new user).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/shadow.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/shadow-4.20.2.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   chage, chfn, chgpasswd, chpasswd, chsh, faillog, getsubids, gpasswd, groupadd, groupdel, groupmod, grpck,
    grpconv, grpunconv, login, newgidmap, newgrp, newuidmap, newusers, nologin, passwd, pwck, pwconv, pwunconv, sg
    (link to newgrp), su, useradd, userdel, usermod, vigr (link to vipw), vipw

Installed libraries
:   libsubid.so.6.0.0 (with the links libsubid.so.6 and libsubid.so)

Installed folders
:   /etc/default, /usr/include/shadow

Other files
:   /etc/login.defs, /etc/limits, /etc/login.access, /etc/default/useradd; the header `shadow/subid.h`. The programs
    chage, chfn, chsh, gpasswd, newgidmap, newgrp, newuidmap, passwd and su are installed set-user-ID root (mode
    4755).

#### Short descriptions

`chage`
:   shows or changes how long a password stays valid and when an account expires.

`chfn`
:   changes the full name and other personal fields of an account.

`chgpasswd`
:   sets group passwords from a list read on standard input.

`chpasswd`
:   sets account passwords from a list read on standard input.

`chsh`
:   changes the login shell of an account.

`faillog`
:   shows the record of failed logins and sets limits on them.

`getsubids`
:   prints the subordinate user or group ID ranges of an account.

`gpasswd`
:   manages the members, administrators and password of a group.

`groupadd`, `groupdel`, `groupmod`
:   create, delete and change a group.

`grpck`
:   checks `/etc/group` and `/etc/gshadow` for errors.

`grpconv`, `grpunconv`
:   move group passwords into `/etc/gshadow`, and back into `/etc/group`.

`login`
:   starts a session for a person on a terminal after checking the password.

`newgidmap`, `newuidmap`
:   set the group and user ID mapping of a user namespace.

`newgrp`, `sg`
:   change the current group; `sg` runs one command with another group.

`newusers`
:   creates or updates many accounts from a list.

`nologin`
:   a shell that politely refuses the login; given to accounts that must not log in.

`passwd`
:   changes the password of an account.

`pwck`
:   checks `/etc/passwd` and `/etc/shadow` for errors.

`pwconv`, `pwunconv`
:   move account passwords into `/etc/shadow`, and back into `/etc/passwd`.

`su`
:   runs a shell or a command as another account.

`useradd`, `userdel`, `usermod`
:   create, delete and change an account.

`vipw`, `vigr`
:   edit `/etc/passwd` or `/etc/group` with the files locked.

`libsubid.so`
:   functions that read the subordinate ID ranges of accounts.

### Differences from Linux From Scratch 13.1

- `touch /usr/bin/passwd` before `configure` is left out: reason not recorded.
- Added `--disable-nls`: translations are left out of the whole base (BASE.md, gettext).
- Added `--without-acl` and `--without-attr`: acl and attr are not in the base; they are optional features of shadow
  that nothing needs (BASE.md). `--without-attr` is not an option of 4.20.2 and is ignored.
- Added `--without-libpam`, `--without-selinux`: reason not recorded.
- Added `--disable-man`, and `make -C man install-man` is left out: documentation is not part of the base (BASE.md);
  the package tool would drop `usr/share/man` anyway (see 8.1).
- `make exec_prefix=/usr install` becomes `make exec_prefix=/usr DESTDIR=$DEST install`; the tool installs the
  package (see 8.1).
- `pwconv`, `grpconv`, `passwd root` and `touch /etc/sub{u,g}id` are left out: accounts and their files come from the
  declaration; ConfOS has no `subuid`/`subgid` files (BASE.md, table of release 0.80).
- `useradd -D --gid 999` and the `sed` that sets `CREATE_MAIL_SPOOL=no` are replaced by a `printf` that writes the
  whole `/etc/default/useradd` into the package: reason not recorded.

## 8.25 gawk-5.4.1 {#pkg-gawk}

Gawk is GNU awk: a language for scanning text line by line, splitting lines into fields and printing reports.
`configure` scripts call `awk` all the time, and the build of glibc uses it; ConfOS needs it to build its own
packages (BASE.md, reason P). It is also an interpreter of program files, so its source carries a guard. Gawk is
built before gcc and with GMP and MPFR: the recipe records that gawk 5.4.1 without MPFR treats an unset array
element tested in a condition as "0", which breaks the option tables of gcc 16.

| | |
|---|---|
| Build time | 0.3 BU |
| Source | `gawk-5.4.1.tar.xz`, SHA-256 `07f6f7342b7febe4313fc2c2542ad93d64fe20ad8717200109f105a826f5fd37`; the folder `files/guards`, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131`; together 3.7 MiB |
| Installed | 1.6 MiB in 46 files |
| Needs at build time | `readline`, `gmp`, `mpfr` |
| Build folder | not measured |

### The recipe

`recipes/gawk.recipe`, release 0.84:

```
name: gawk
version: 5.4.1
source: gawk-5.4.1.tar.xz 07f6f7342b7febe4313fc2c2542ad93d64fe20ad8717200109f105a826f5fd37
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: readline gmp mpfr
build:
# gawk is built before gcc and with GMP/MPFR, as in the book: gawk 5.4.1 without MPFR turns an
# unset array element tested in a condition into "0", which breaks the option tables of gcc 16
python3 $SOURCES/guards/guard.py gawk .
sed -i 's/extras//' Makefile.in
./configure --prefix=/usr --disable-nls --disable-pma
make
make DESTDIR=$DEST install
rm -f $DEST/usr/bin/gawk-5.4.1
```

### The commands explained

`python3 $SOURCES/guards/guard.py gawk .` puts the ConfOS code check into the source in the current folder (`.`).
It copies `confos-code.h` into the tree and changes three files. In `awkgram.y` and `awkgram.c`, at the place where a
source file has just been opened, gawk now checks the open descriptor and stops with "saved code input: Permission
denied" when the file is a regular file on a `noexec` mount. This covers every way gawk reads a program from a
file: `-f FILE`, `-E FILE`, `@include`, `@nsinclude` and the folders of `AWKPATH`. In `debug.c` the debugger
(`-D`) refuses in the same way a command file (`--debug=FILE`, its `source` command, `./.gawkrc`) and commands
from standard input when that is a saved file. A program typed on the command line, a terminal and a pipe stay
allowed. Each change names an exact anchor in the source; if an anchor is not found exactly once, the guard fails
and the build stops. See the Law, chapter 9.

`sed -i 's/extras//' Makefile.in` removes the word `extras` from the lists of subfolders, so the folder `extras` is
not built or installed. That folder only holds `gawk.sh` and `gawk.csh`, shell startup files for
`/etc/profile.d` that set `AWKPATH` and `AWKLIBPATH`.

`--prefix=/usr`
:   install under `/usr`.

`--disable-nls`
:   no translated messages.

`--disable-pma`
:   build gawk without its persistent memory allocator. With it, `GAWK_PERSIST_FILE` would let gawk load a saved heap
    that holds user functions and run them without parsing any program text; EXECUTORS.md lists this way of running
    code as closed by leaving the feature out.

`make` compiles gawk and its extensions; `make DESTDIR=$DEST install` installs them into `$DEST` (see 8.1).

`rm -f $DEST/usr/bin/gawk-5.4.1` deletes the second name of the program that `make install` creates as a hard link
(`-f`: no error if it does not exist). The reason is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/gawk.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/gawk-5.4.1.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   awk (link to gawk), gawk, gawkbug

Installed libraries
:   twelve extension modules in /usr/lib/gawk: filefuncs.so, fnmatch.so, fork.so, inplace.so, intdiv.so,
    ordchr.so, readdir.so, readfile.so, revoutput.so, revtwoway.so, rwarray.so, time.so

Installed folders
:   /usr/lib/gawk, /usr/libexec/awk, /usr/share/awk

Other files
:   the header `gawkapi.h`; 29 awk library files in /usr/share/awk (`getopt.awk`, `join.awk`, `inplace.awk` and
    others); the helpers `grcat` and `pwcat` in /usr/libexec/awk.

#### Short descriptions

`gawk`, `awk`
:   the awk interpreter: runs a program of patterns and actions over lines of text.

`gawkbug`
:   prepares a bug report about gawk.

`grcat`, `pwcat`
:   print the group and the account database; the awk library functions in `group.awk` and `passwd.awk` use them.

`filefuncs.so`, `fnmatch.so`, `fork.so`, `inplace.so`, `intdiv.so`, `ordchr.so`, `readdir.so`, `readfile.so`, `revoutput.so`, `revtwoway.so`, `rwarray.so`, `time.so`
:   extensions that `@load` or `-l` adds to gawk: file information (`stat`), shell-style name matching, `fork` and
    `wait`, editing files in place, integer division, character codes, reading folders, reading a whole file,
    two demonstration output processors, saving and loading arrays, and time functions.

### Differences from Linux From Scratch 13.1

- Added the guard line `guard.py gawk`: the Law (EXECUTORS.md, rows gawk and gawk debugger).
- Added `--disable-nls`: translations are left out of the base (BASE.md).
- Added `--disable-pma`: gawk persistent memory is left out of the build (EXECUTORS.md, since 0.80).
- The book deletes `/usr/bin/gawk-5.4.1` before `make install`; the recipe deletes it from `$DEST` after: reason
  not recorded.
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).
- The test suite (`make check` as an ordinary user) is not run (section 4.5).
- The manual page link `awk.1` and the extra documentation files are not installed: documentation is not part of the
  base (BASE.md).

## 8.26 gcc-16.2.0 {#pkg-gcc}

GCC is the GNU Compiler Collection. This build gives the C and C++ compilers, the preprocessor, the C++ standard
library and the support libraries that compiled programs link against. Every recipe of the base compiles with it,
and the checks compile with it (BASE.md, reasons P and C). It is the longest build of the book. A program it produces
can only run where the system allows code to run: outside the image and the opened folders the kernel and AppArmor
refuse it (the Law, chapter 9).

| | |
|---|---|
| Build time | 14.0 BU |
| Source | `gcc-16.2.0.tar.xz`, 102.2 MiB, SHA-256 `e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e` |
| Installed | 372.5 MiB in 1710 files |
| Needs at build time | `binutils`, `gmp`, `mpfr`, `mpc`, `zlib`, `zstd` |
| Build folder | not measured |

### The recipe

`recipes/gcc.recipe`, release 0.84:

```
name: gcc
version: 16.2.0
source: gcc-16.2.0.tar.xz e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e
needs: binutils gmp mpfr mpc zlib zstd
build:
sed -e '/m64=/s/lib64/lib/' -i.orig gcc/config/i386/t-linux64
mkdir -v build
cd build
../configure --prefix=/usr LD=ld --enable-languages=c,c++ --enable-default-pie --enable-default-ssp \
             --enable-host-pie --enable-targets=all --disable-multilib --disable-bootstrap --disable-fixincludes \
             --with-system-zlib --disable-nls --build=x86_64-pc-linux-gnu
make
make DESTDIR=$DEST install
ln -sv ../bin/cpp $DEST/usr/lib/cpp
ln -sv gcc $DEST/usr/bin/cc
mkdir -p $DEST/usr/lib/bfd-plugins
ln -sfv ../../libexec/gcc/x86_64-pc-linux-gnu/16.2.0/liblto_plugin.so $DEST/usr/lib/bfd-plugins/
rm -fv $DEST/usr/lib/*gdb.py
```

### The commands explained

`sed -e '/m64=/s/lib64/lib/' -i.orig gcc/config/i386/t-linux64` changes where the 64-bit libraries of gcc go.
The file names the folder of each library variant; on the line that contains `m64=` the folder `../lib64` becomes
`../lib`, so the libraries are installed in `/usr/lib`, the only library folder of ConfOS.

`-e '/m64=/s/lib64/lib/'`
:   on lines matching `m64=`, replace the first `lib64` with `lib`.

`-i.orig`
:   edit in place and keep the original as `t-linux64.orig`.

`mkdir -v build` and `cd build`: gcc is configured and compiled in a folder of its own, outside the sources, as its
installation manual asks (`-v`: print what is created).

`../configure` runs the `configure` script of the source from that folder.

`--prefix=/usr`
:   install under `/usr`.

`LD=ld`
:   the variable `LD` ("LD for the host" in `configure --help`) names the linker the build uses: the `ld` found in
    the `PATH`, that is binutils (8.19).

`--enable-languages=c,c++`
:   build only the C and C++ compilers and their runtime libraries.

`--enable-default-pie`
:   the compiler uses `-fPIE` and `-pie` unless told otherwise: the programs it makes are position-independent and are
    loaded at a different address each run.

`--enable-default-ssp`
:   the compiler uses `-fstack-protector-strong` unless told otherwise: functions with buffers on the stack get a
    check that stops the program when the stack was overwritten.

`--enable-host-pie`
:   build the programs of the compiler itself as position-independent executables.

`--enable-targets=all`
:   the installation manual describes it for targets that can produce code of two word sizes (its example is
    powerpc64-linux): it makes the compiler able to generate code for all of them. Its effect on this x86-64 build is
    not established.

`--disable-multilib`
:   build one variant of the target libraries only (64-bit), not the predefined set of variants (32-bit, x32).

`--disable-bootstrap`
:   do not compile the compiler three times to test that it can compile itself; build it once with the compiler
    already present.

`--disable-fixincludes`
:   skip the step that copies the system headers into a private folder of gcc and corrects them (the build sets
    `STMP_FIXINC` empty).

`--with-system-zlib`
:   use the installed zlib (8.8) instead of the copy of zlib in the gcc source.

`--disable-nls`
:   no translated diagnostics.

`--build=x86_64-pc-linux-gnu`
:   name the type of the machine that builds, instead of letting `config.guess` guess it. The reason is not recorded.

`make` compiles gcc and its libraries; `make DESTDIR=$DEST install` installs them into `$DEST` (see 8.1).

`ln -sv ../bin/cpp $DEST/usr/lib/cpp` makes `/usr/lib/cpp` a symbolic link (`-s`) to the preprocessor, a place where
some older programs look for it (`-v`: print what is made).

`ln -sv gcc $DEST/usr/bin/cc` makes `cc`, the usual name of the C compiler, a link to `gcc`.

`mkdir -p $DEST/usr/lib/bfd-plugins` creates in `$DEST` the folder where binutils looks for plugins, and `ln -sfv
../../libexec/gcc/x86_64-pc-linux-gnu/16.2.0/liblto_plugin.so $DEST/usr/lib/bfd-plugins/` links the linker plugin of
gcc into it (`-f`: replace an existing file). The manual of binutils says that `ar` and `nm`, when no `--plugin` is
given, try the plugins of `${libdir}/bfd-plugins`; with this link they can read object files compiled for link-time
optimisation.

`rm -fv $DEST/usr/lib/*gdb.py` deletes `libstdc++.so.6.0.36-gdb.py` (the build log shows the name), a script the
debugger gdb loads automatically to display C++ library types. The reason is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/gcc.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/gcc-16.2.0.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   c++, cc (link to gcc), cpp, g++ (hard link to c++), gcc, gcc-ar, gcc-nm, gcc-ranlib, gcov, gcov-dump, gcov-tool,
    lto-dump; the names prefixed with `x86_64-pc-linux-gnu-` (c++, g++, gcc, gcc-16.2.0, gcc-ar, gcc-nm,
    gcc-ranlib) are hard links to the same programs

Installed libraries
:   in /usr/lib: libasan.so.8.0.0, libatomic.so.1.2.0, libcc1.so.0.0.0, libgcc_s.so.1, libgomp.so.1.0.0,
    libhwasan.so.0.0.0, libitm.so.1.0.0, liblsan.so.0.0.0, libquadmath.so.0.0.0, libssp.so.0.0.0,
    libstdc++.so.6.0.36, libtsan.so.2.0.0, libubsan.so.1.0.0 (each with its `.so` and short-version links);
    the static libasan.a, libatomic.a, libgomp.a, libhwasan.a, libitm.a, liblsan.a, libquadmath.a, libssp.a,
    libssp_nonshared.a, libstdc++.a, libstdc++exp.a, libstdc++fs.a, libsupc++.a, libtsan.a, libubsan.a; in
    /usr/lib/gcc/x86_64-pc-linux-gnu/16.2.0: libgcc.a, libgcc_eh.a, libgcov.a, and the plugins libcc1plugin.so,
    libcp1plugin.so; in /usr/libexec/gcc/x86_64-pc-linux-gnu/16.2.0: liblto_plugin.so (linked from
    /usr/lib/bfd-plugins)

Installed folders
:   /usr/include/c++, /usr/lib/gcc, /usr/libexec/gcc, /usr/share/gcc-16.2.0 (/usr/lib/bfd-plugins already
    comes from binutils)

Other files
:   864 C++ library headers under /usr/include/c++/16.2.0; the compiler's own headers (151) and the plugin
    headers (613) under /usr/lib/gcc/x86_64-pc-linux-gnu/16.2.0; the start files `crt*.o`; the link scripts
    `libgcc_s.so`, `libgcc_s_asneeded.so`, `libatomic_asneeded.so`; spec files of libgomp, libitm and the
    sanitizers; the Python pretty-printers of libstdc++ in /usr/share/gcc-16.2.0/python; the internal programs `cc1`,
    `cc1plus`, `collect2`, `lto1`, `lto-wrapper`, `g++-mapper-server` in /usr/libexec/gcc.

#### Short descriptions

`gcc`, `cc`
:   the driver of the C compiler: runs the preprocessor, the compiler, the assembler and the linker in turn.

`c++`, `g++`
:   the driver of the C++ compiler.

`cpp`
:   the C preprocessor: expands `#include`, `#define` and conditionals.

`gcc-ar`, `gcc-nm`, `gcc-ranlib`
:   wrappers around `ar`, `nm` and `ranlib` that pass the linker plugin, for objects built with link-time
    optimisation.

`gcov`
:   reports which lines of a program ran, from data written by an instrumented build.

`gcov-dump`
:   prints the raw content of gcov data files.

`gcov-tool`
:   merges and rewrites gcov data files.

`lto-dump`
:   prints the content of object files that hold link-time optimisation data.

`cc1`, `cc1plus`
:   the C and C++ compilers proper, which turn preprocessed source into assembly.

`collect2`
:   runs the linker and arranges the calls of constructors at program start.

`lto1`, `lto-wrapper`
:   the link-time optimiser and the program that starts it during linking.

`liblto_plugin.so`
:   plugin that lets the linker and binutils tools handle link-time optimisation objects.

`libgcc_s.so`, `libgcc.a`, `libgcc_eh.a`
:   low-level helper routines the compiler calls (arithmetic, stack unwinding for exceptions).

`libgcov.a`
:   the run-time part of coverage measurement.

`libstdc++.so`, `libstdc++.a`
:   the C++ standard library.

`libsupc++.a`
:   the language support part of the C++ library only (exceptions, `new`, type information).

`libstdc++exp.a`, `libstdc++fs.a`
:   experimental C++ library features and the old separate filesystem library.

`libatomic.so`
:   atomic operations the processor cannot do in one instruction.

`libgomp.so`
:   the run time of OpenMP, for programs that run loops in parallel.

`libitm.so`
:   the run time of transactional memory.

`libquadmath.so`
:   arithmetic on 128-bit floating-point numbers.

`libssp.so`, `libssp_nonshared.a`
:   stack protection routines.

`libasan.so`, `libhwasan.so`, `liblsan.so`, `libtsan.so`, `libubsan.so`
:   run times of the sanitizers: address errors, address errors with hardware tags, memory leaks, data races between
    threads, and undefined behaviour.

`libcc1.so`, `libcc1plugin.so`, `libcp1plugin.so`
:   a library and plugins that let a debugger compile and run C or C++ expressions with gcc.

### Differences from Linux From Scratch 13.1

- The book runs the `sed` only on x86_64 (a `case` on `uname -m`); the recipe runs it always: ConfOS is built for
  x86-64 only.
- Added `--disable-nls`: translations are left out of the base (BASE.md).
- Added `--build=x86_64-pc-linux-gnu`: reason not recorded.
- The test suite (`ulimit -s -H unlimited`, `make -k check` as an ordinary user, `test_summary`) is not run; the test
  frameworks it needs (tcl, expect, dejagnu) are not in the base (BASE.md).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).
- `chown -v -R root:root` on the include folders of gcc is left out: reason not recorded (the passport records every
  file with owner `0:0`).
- `ln -svr /usr/bin/cpp /usr/lib` is written as `ln -sv ../bin/cpp $DEST/usr/lib/cpp`, and the plugin link names
  the plugin's path instead of asking `gcc -print-prog-name`: the same links, made inside `$DEST`.
- `ln -sv gcc $DEST/usr/bin/cc` is made here; the book makes `cc` in an earlier chapter. The reason is not recorded.
- The manual page link `cc.1` is not made: documentation is not part of the base (BASE.md).
- The sanity checks of the toolchain (`dummy.log`, `readelf`, `grep`) are not part of the recipe.
- The book moves the `*gdb.py` files to `/usr/share/gdb/auto-load/usr/lib`; the recipe deletes them: reason not
  recorded.

## 8.27 sed-4.10 {#pkg-sed}

Sed is the stream editor: it reads text, applies editing commands to each line and writes the result. Recipes and
`configure` scripts use it constantly, and it is the text editing tool of the checks (BASE.md, reasons P and C). A
sed script can run shell commands (the `e` command), so a script file is code: its source carries a guard.

| | |
|---|---|
| Build time | 0.7 BU |
| Source | `sed-4.10.tar.xz`, SHA-256 `b8e72182b2ec96a3574e2998c47b7aaa64cc20ce000d8e9ac313cc07cecf28c7`; the folder `files/guards`, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131`; together 1.7 MiB |
| Installed | 141 KiB in 1 file |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/sed.recipe`, release 0.84:

```
name: sed
version: 4.10
source: sed-4.10.tar.xz b8e72182b2ec96a3574e2998c47b7aaa64cc20ce000d8e9ac313cc07cecf28c7
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
build:
python3 $SOURCES/guards/guard.py sed .
./configure --prefix=/usr --disable-nls
make
make DESTDIR=$DEST install
```

### The commands explained

`python3 $SOURCES/guards/guard.py sed .` copies `confos-code.h` into `sed/` and changes `sed/compile.c`: right
after sed opens the script file given with `-f FILE`, it checks the open descriptor and stops with "saved code
input: Permission denied" if the file is a regular file on a `noexec` mount. A script given on the command line
(`-e` or the first argument), a terminal or a pipe stays allowed. See the Law, chapter 9.

`--prefix=/usr`
:   install under `/usr`.

`--disable-nls`
:   no translated messages.

`make` compiles sed; `make DESTDIR=$DEST install` installs it into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/sed.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/sed-4.10.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   sed

Installed libraries
:   none

Installed folders
:   none new; the program goes into /usr/bin

Other files
:   none

#### Short descriptions

`sed`
:   edits a stream of text with a script of commands, line by line.

### Differences from Linux From Scratch 13.1

- Added the guard line `guard.py sed`: the Law (EXECUTORS.md, row sed).
- Added `--disable-nls`: translations are left out of the base (BASE.md).
- `make html` and the installation of `sed.html` are left out: documentation is not part of the base (BASE.md).
- The test suite (`make check` as an ordinary user) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).

## 8.28 bison-3.8.2 {#pkg-bison}

Bison is a parser generator: from a grammar it writes a C (or C++, D, Java) program that parses input in that
grammar. The builds of glibc, the kernel, grub and `apparmor_parser` need it (BASE.md, reason P). Bison runs m4 on
its skeleton files, so a skeleton given with `-S` is checked by the guard of m4 (8.15).

| | |
|---|---|
| Build time | 0.6 BU |
| Source | `bison-3.8.2.tar.xz`, 2.7 MiB, SHA-256 `9bba0214ccf7f1079c5d59210045227bcf619519840ebfa80cd3849cff5a5bf2` |
| Installed | 1.4 MiB in 33 files |
| Needs at build time | `m4` |
| Build folder | not measured |

### The recipe

`recipes/bison.recipe`, release 0.84:

```
name: bison
version: 3.8.2
source: bison-3.8.2.tar.xz 9bba0214ccf7f1079c5d59210045227bcf619519840ebfa80cd3849cff5a5bf2
needs: m4
build:
./configure --prefix=/usr --disable-nls
make
make DESTDIR=$DEST install
```

### The commands explained

`--prefix=/usr`
:   install under `/usr`.

`--disable-nls`
:   no translated messages.

`make` compiles bison; `make DESTDIR=$DEST install` installs it into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/bison.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/bison-3.8.2.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   bison, yacc

Installed libraries
:   liby.a (static)

Installed folders
:   /usr/share/bison

Other files
:   the skeletons (`yacc.c`, `glr.c`, `lalr1.cc` and others) and m4 macro files under /usr/share/bison; XSLT style
    sheets for its XML reports; `bison-i18n.m4` in /usr/share/aclocal.

#### Short descriptions

`bison`
:   writes a parser in C, C++, D or Java from a grammar file.

`yacc`
:   a small script that runs bison in its yacc-compatible mode, for builds that call `yacc`.

`liby.a`
:   a default `main` and `yyerror` for parsers written for yacc.

### Differences from Linux From Scratch 13.1

- `--docdir=/usr/share/doc/bison-3.8.2` is dropped: documentation is not part of the base (BASE.md), and the
  package tool drops `usr/share/doc` (see 8.1).
- Added `--disable-nls`: translations are left out of the base (BASE.md).
- The test suite (`make check`) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).

## 8.29 grep-3.12 {#pkg-grep}

Grep prints the lines of files that match a pattern. Recipes and `configure` scripts use it (BASE.md, reasons P
and C). PCRE2 is not in the base, so grep is built without
`-P` (Perl-style patterns); the build log confirms "GNU grep will be built without PCRE support".

| | |
|---|---|
| Build time | 0.7 BU |
| Source | `grep-3.12.tar.xz`, 1.8 MiB, SHA-256 `2649b27c0e90e632eadcd757be06c6e9a4f48d941de51e7c0f83ff76408a07b9` |
| Installed | 188 KiB in 3 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/grep.recipe`, release 0.84:

```
name: grep
version: 3.12
source: grep-3.12.tar.xz 2649b27c0e90e632eadcd757be06c6e9a4f48d941de51e7c0f83ff76408a07b9
build:
sed -i "s/echo/#echo/" src/egrep.sh
./configure --prefix=/usr --disable-nls
make
make DESTDIR=$DEST install
```

### The commands explained

`sed -i "s/echo/#echo/" src/egrep.sh` turns into a comment the line of the `egrep` and `fgrep` scripts that prints
"warning: egrep is obsolescent" on every call. The scripts then run `grep -E` or `grep -F` silently.

`--prefix=/usr`
:   install under `/usr`.

`--disable-nls`
:   no translated messages.

`make` compiles grep; `make DESTDIR=$DEST install` installs it into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/grep.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/grep-3.12.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   egrep, fgrep, grep

Installed libraries
:   none

Installed folders
:   none new; the programs go into /usr/bin

Other files
:   none

#### Short descriptions

`grep`
:   prints the lines that match a pattern.

`egrep`
:   a script that runs `grep -E` (extended regular expressions).

`fgrep`
:   a script that runs `grep -F` (fixed strings, no pattern syntax).

### Differences from Linux From Scratch 13.1

- Added `--disable-nls`: translations are left out of the base (BASE.md).
- The test suite (`make check`) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).

## 8.30 bash-5.3 {#pkg-bash}

Bash is the shell: it reads commands typed by a person or written in a script and runs them. In ConfOS it runs the
boot script `rc.boot`, every recipe (`bash -e`) and the login shell of the checks (BASE.md, reasons B, A, P and C);
`sh` is a link to it. Because a script file is code, the source carries a guard: typing a command stays the person's
own act, while running a saved file is allowed only for recorded files and opened folders (the Law, chapter 9).

| | |
|---|---|
| Build time | 0.6 BU |
| Source | `bash-5.3.tar.gz`, SHA-256 `0d5cd86965f869a26cf64f4b71be7b96f90a3ba8b3d74e27e8e9d9d5550f31ba`; the folder `files/guards`, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131`; together 10.9 MiB |
| Installed | 2.1 MiB in 108 files |
| Needs at build time | `readline`, `ncurses` |
| Build folder | not measured |

### The recipe

`recipes/bash.recipe`, release 0.84:

```
name: bash
version: 5.3
source: bash-5.3.tar.gz 0d5cd86965f869a26cf64f4b71be7b96f90a3ba8b3d74e27e8e9d9d5550f31ba
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: readline ncurses
build:
python3 $SOURCES/guards/guard.py bash .
./configure --prefix=/usr --without-bash-malloc --with-installed-readline --disable-nls
make
make DESTDIR=$DEST install
ln -sv bash $DEST/usr/bin/sh
```

### The commands explained

`python3 $SOURCES/guards/guard.py bash .` copies `confos-code.h` into the source and includes it in `shell.c`,
`builtins/evalfile.c` and `input.c`. Each change makes bash check the open descriptor of what it is about to read as
commands, and refuse when it is a regular file on a `noexec` mount:

- in `builtins/evalfile.c`, the files read by `source` and `.`, the startup files, `BASH_ENV` and `--rcfile`;
- in `shell.c`, the script of `bash FILE`, and the standard input when it is a saved file (`bash < FILE`);
- in `input.c`, every refill of the parser from a buffered descriptor, so a descriptor cannot be swapped after the
  first check.

Running a script by name is refused by the kernel (`noexec`) and AppArmor; a command typed at the prompt, `bash -c`
and a pipe stay allowed. Each change names an exact anchor; if one is not found exactly once the build stops. See
the Law, chapter 9.

`--prefix=/usr`
:   install under `/usr`.

`--without-bash-malloc`
:   use the `malloc` of glibc instead of the memory allocator bundled with bash.

`--with-installed-readline`
:   link with the readline library already installed (8.14), with its guard, instead of the copy in the bash
    source.

`--disable-nls`
:   no translated messages.

`make` compiles bash and its loadable builtins; `make DESTDIR=$DEST install` installs them into `$DEST` (see 8.1).

`ln -sv bash $DEST/usr/bin/sh` makes `sh` a symbolic link to `bash` (`-v`: print it), so scripts that start with
`#!/bin/sh` and the many programs that call `sh` get bash.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/bash.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/bash-5.3.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   bash, bashbug, sh (link to bash)

Installed libraries
:   none (the loadable builtins are listed below)

Installed folders
:   /usr/include/bash, /usr/lib/bash

Other files
:   62 headers under /usr/include/bash for writing loadable builtins; `bash.pc` in /usr/lib/pkgconfig; in
    /usr/lib/bash 40 loadable builtins (accept, basename, chmod, csv, cut, dirname, dsv, fdflags, finfo, fltexpr,
    getconf, head, id, kv, ln, logname, mkdir, mkfifo, mktemp, mypid, pathchk, print, printenv, push, realpath, rm,
    rmdir, seq, setpgid, sleep, stat, strftime, strptime, sync, tee, truefalse, tty, uname, unlink, whoami) with
    `loadables.h`, `Makefile.inc` and `Makefile.sample`.

#### Short descriptions

`bash`, `sh`
:   the shell: runs typed commands and script files.

`bashbug`
:   prepares a bug report about bash.

loadable builtins in /usr/lib/bash
:   shared objects that `enable -f` adds to a running bash as built-in commands (for example `cut`, `mkdir`, `seq`,
    `stat`), saving the start of a separate program. Loading one from a saved file outside the image is refused
    (EXECUTORS.md, row bash `enable -f`).

### Differences from Linux From Scratch 13.1

- Added the guard line `guard.py bash`: the Law (EXECUTORS.md, row bash).
- `--docdir=/usr/share/doc/bash-5.3` is dropped: documentation is not part of the base (BASE.md).
- Added `--disable-nls`: translations are left out of the base (BASE.md).
- The test suite (run through `expect` as an ordinary user) is not run; expect is not in the base (BASE.md).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).
- Added `ln -sv bash $DEST/usr/bin/sh`: the book's page of bash makes no `sh` link. The reason is not recorded.
- `exec /usr/bin/bash --login` (starting the new shell) does not apply: stage 3 installs the package and goes on.

## 8.31 libtool-2.6.2 {#pkg-libtool}

GNU libtool hides the differences between systems in building and using shared libraries, behind one script
(`libtool`) that a package's makefiles call. It also holds `libltdl`, a small library for loading modules. ConfOS
needs it because `autogen.sh` of apparmor runs `libtoolize` (BASE.md, reason P).

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `libtool-2.6.2.tar.xz`, 1.0 MiB, SHA-256 `2ef1067c16c97db930fd740cc9bc3d3ba9a583804ae5ac42cc3e8719e49e191e` |
| Installed | 2.2 MiB in 57 files |
| Needs at build time | `m4` |
| Build folder | not measured |

### The recipe

`recipes/libtool.recipe`, release 0.84:

```
name: libtool
version: 2.6.2
source: libtool-2.6.2.tar.xz 2ef1067c16c97db930fd740cc9bc3d3ba9a583804ae5ac42cc3e8719e49e191e
needs: m4
build:
./configure --prefix=/usr
make
make DESTDIR=$DEST install
rm -fv $DEST/usr/lib/libltdl.a
```

### The commands explained

`--prefix=/usr`
:   install under `/usr`.

`make` builds the scripts and libltdl; `make DESTDIR=$DEST install` installs them into `$DEST` (see 8.1).

`rm -fv $DEST/usr/lib/libltdl.a` deletes the static form of libltdl, so only the shared library is installed (`-f`:
no error if missing, `-v`: print what is removed). The reason is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/libtool.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/libtool-2.6.2.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   libtool, libtool-next-version, libtoolize

Installed libraries
:   libltdl.so.7.3.6 (with the links libltdl.so.7 and libltdl.so)

Installed folders
:   /usr/include/libltdl, /usr/share/libtool

Other files
:   the headers `ltdl.h` and `libltdl/*.h`; seven m4 macro files (`libtool.m4`, `ltdl.m4` and others) in
    /usr/share/aclocal; in /usr/share/libtool the auxiliary scripts (`ltmain.sh`, `config.guess`, `config.sub`,
    `install-sh` and others) and the sources of libltdl that `libtoolize` copies into a package.

#### Short descriptions

`libtool`
:   a script that compiles and links libraries and programs the same way on every system.

`libtoolize`
:   copies the libtool support files into a package that is being prepared for autoconf and automake.

`libtool-next-version`
:   asks a maintainer questions and computes the next version information of a shared library.

`libltdl.so`
:   a portable interface for opening modules at run time (`dlopen` and its equivalents).

### Differences from Linux From Scratch 13.1

- The test suite (`make check`) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).
- Otherwise none: the commands, including the removal of `libltdl.a`, are those of the book.

## 8.32 perl-5.44.0 {#pkg-perl}

Perl is a programming language with a large standard library. ConfOS needs it to build openssl, autoconf and
automake, and the kernel (BASE.md, reason P). It is an interpreter of script files, so its source carries a guard,
and the debugger gets a check of its own.

| | |
|---|---|
| Build time | 1.9 BU |
| Source | `perl-5.44.0.tar.xz`, SHA-256 `505cf43912e9480495c344c70260452e32aa2a73c546a026b3f100053b23ce91`; the folder `files/guards`, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131`; together 14.3 MiB |
| Installed | 55.9 MiB in 1909 files |
| Needs at build time | `zlib`, `bzip2` |
| Build folder | not measured |

### The recipe

`recipes/perl.recipe`, release 0.84:

```
name: perl
version: 5.44.0
source: perl-5.44.0.tar.xz 505cf43912e9480495c344c70260452e32aa2a73c546a026b3f100053b23ce91
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: zlib bzip2
build:
python3 $SOURCES/guards/guard.py perl .
export BUILD_ZLIB=False
export BUILD_BZIP2=0
sh Configure -des -D prefix=/usr -D vendorprefix=/usr \
  -D privlib=/usr/lib/perl5/5.44/core_perl -D archlib=/usr/lib/perl5/5.44/core_perl \
  -D sitelib=/usr/lib/perl5/5.44/site_perl -D sitearch=/usr/lib/perl5/5.44/site_perl \
  -D vendorlib=/usr/lib/perl5/5.44/vendor_perl -D vendorarch=/usr/lib/perl5/5.44/vendor_perl \
  -D man1dir=none -D man3dir=none -D useshrplib -D usethreads
make
# install.perl: the install target also runs installman, which puts DESTDIR in front of the
# empty man directories (man1dir=none) and so writes every manual page into the top of DEST
make DESTDIR=$DEST install.perl
```

### The commands explained

`python3 $SOURCES/guards/guard.py perl .` copies `confos-code.h` into the source and changes two files. In
`toke.c`, the lexer of perl, three functions now check the descriptor of the code they are about to read: the start
of lexing a file (`Perl_lex_start`) and the two refill functions (`Perl_filter_read`, `S_filter_gets`). When the
descriptor is a regular file on a `noexec` mount, perl stops with "Permission denied for saved code input". This
covers `perl FILE`, `require`, `use`, `do FILE`, `-I`, `PERL5LIB`, `PERL5OPT` and `-x`. In `lib/perl5db.pl`, the
debugger, a function written in Perl does the same check on the handle it reads commands from (standard input
without a terminal, or the file named by `PERLDB_OPTS="TTY=FILE"`): core Perl has no `fstatvfs`, so it finds the
mount of the open file in `/proc/self/mountinfo` and refuses when that mount is `noexec` or cannot be found.
`perl -e` and a terminal stay allowed. See the Law, chapter 9.

`export BUILD_ZLIB=False` and `export BUILD_BZIP2=0` set two variables that the modules Compress-Raw-Zlib and
Compress-Raw-Bzip2 read when they are configured (the variable wins over their `config.in`): the modules link with
the installed zlib (8.8) and bzip2 (8.9) instead of compiling the copies in the perl source.

`sh Configure` is perl's own configuration script.

`-des`
:   `-d`: take the default for every question; `-e`: go on past the writing of `config.sh` without asking; `-s`:
    silent, print only questions and essential information.

`-D prefix=/usr`
:   install under `/usr`.

`-D vendorprefix=/usr`
:   set up the folders for modules added by the distribution, under `/usr`.

`-D privlib=/usr/lib/perl5/5.44/core_perl`, `-D archlib=/usr/lib/perl5/5.44/core_perl`
:   the folders of the modules of perl itself: pure Perl modules (`privlib`) and modules with compiled parts
    (`archlib`), both in one folder.

`-D sitelib=/usr/lib/perl5/5.44/site_perl`, `-D sitearch=/usr/lib/perl5/5.44/site_perl`
:   the folders for modules a person installs later.

`-D vendorlib=/usr/lib/perl5/5.44/vendor_perl`, `-D vendorarch=/usr/lib/perl5/5.44/vendor_perl`
:   the folders for modules added by the distribution.

`-D man1dir=none`, `-D man3dir=none`
:   install no manual pages of programs (section 1) or of modules (section 3).

`-D useshrplib`
:   build perl as a shared library, `libperl.so`, which the `perl` program uses.

`-D usethreads`
:   compile perl with support for threads (off by default).

`make` compiles perl and its modules.

`make DESTDIR=$DEST install.perl` installs perl into `$DEST` (see 8.1) with the target `install.perl`, which runs
`installperl` only. As the recipe's comment says, the usual target `install` also runs `installman`, which with
`man1dir=none` would write every manual page into the top of `$DEST`.

The folders `site_perl` and `vendor_perl` stay empty, and the package tool drops empty folders (see 8.1), so they are
not in the package.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/perl.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/perl-5.44.0.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   corelist, cpan, enc2xs, encguess, h2ph, h2xs, instmodsh, json_pp, libnetcfg, perl, perl5.44.0 (hard link to
    perl), perlbug, perldoc, perlivp, perlthanks (hard link to perlbug), piconv, pl2pm, pod2html, pod2man, pod2text,
    pod2usage, podchecker, prove, ptar, ptardiff, ptargrep, shasum, splain, streamzip, xsubpp, zipdetails

Installed libraries
:   libperl.so in /usr/lib/perl5/5.44/core_perl/CORE; 48 compiled modules (`.so`) under
    /usr/lib/perl5/5.44/core_perl/auto

Installed folders
:   /usr/lib/perl5

Other files
:   1880 files under /usr/lib/perl5/5.44/core_perl: the modules (764 `.pm` files), the documentation in pod format
    (257 `.pod` files, which are part of perl itself and not under `usr/share`), and 85 C headers in `CORE` for
    building modules.

#### Short descriptions

`perl`, `perl5.44.0`
:   the Perl interpreter.

`corelist`
:   tells in which perl version a module first came with perl.

`cpan`
:   downloads and installs modules from the CPAN archive.

`enc2xs`
:   turns a table of characters (a character map) into a Perl module that Encode can use.

`encguess`
:   guesses the character encoding of files.

`h2ph`
:   turns C header files into Perl header files (`.ph`).

`h2xs`
:   makes the skeleton of a Perl extension from C header files.

`instmodsh`
:   an interactive shell to look at installed modules.

`json_pp`
:   reads, converts and pretty-prints JSON.

`libnetcfg`
:   configures the libnet modules.

`perlbug`, `perlthanks`
:   write a bug report, or a thank-you note, to the perl developers.

`perldoc`
:   shows the documentation of perl and of modules.

`perlivp`
:   checks that the installation of perl works.

`piconv`
:   converts text between character encodings, like `iconv`.

`pl2pm`
:   turns old `.pl` library files into `.pm` modules.

`pod2html`, `pod2man`, `pod2text`
:   convert pod documentation into HTML, manual page and plain text.

`pod2usage`
:   prints the usage message taken from the pod of a script.

`podchecker`
:   checks the syntax of pod documentation.

`prove`
:   runs test scripts and reports their results.

`ptar`, `ptardiff`, `ptargrep`
:   a tar written in Perl; compare a tar archive with the files on disk; search the members of a tar archive.

`shasum`
:   prints or checks SHA checksums.

`splain`
:   explains the warnings of perl at length.

`streamzip`
:   writes a zip archive from standard input as a stream.

`xsubpp`
:   translates XS code (the glue between Perl and C) into C.

`zipdetails`
:   shows the inner structure of a zip file.

`libperl.so`
:   the Perl interpreter as a shared library, used by `perl` and by programs that embed Perl.

### Differences from Linux From Scratch 13.1

- Added the guard line `guard.py perl`: the Law (EXECUTORS.md, rows perl and perl debugger).
- `-D man1dir=/usr/share/man/man1` and `-D man3dir=/usr/share/man/man3` become `none`: documentation is not part of
  the base (BASE.md).
- `-D pager="/usr/bin/less -isR"` is dropped: less is not in the base (BASE.md); the recipe does not say that this is
  the reason.
- The test suite (`make test_harness`) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install.perl`: the reason is the recipe's comment (with `man1dir=none`,
  `installman` would write the manual pages into the top of `$DEST`).
- `unset BUILD_ZLIB BUILD_BZIP2` is left out: the variables live only in the shell that runs this recipe (see 8.1).

## 8.33 autoconf-2.73 {#pkg-autoconf}

Autoconf makes `configure` scripts: from a file `configure.ac` written in m4 macros it produces a portable shell
script that inspects the system and prepares a build. ConfOS needs it because the source of apparmor has no
generated `configure` and its `autogen.sh` runs the autotools (BASE.md, reason P). Autoconf's programs are scripts
of the image run by the guarded perl, m4 and bash; one more guard closes the cache of `autom4te`.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `autoconf-2.73.tar.xz`, SHA-256 `9fd672b1c8425fac2fa67fa0477b990987268b90ff36d5f016dae57be0d6b52e`; the folder `files/guards`, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131`; together 1.4 MiB |
| Installed | 1.9 MiB in 55 files |
| Needs at build time | `m4`, `perl` |
| Build folder | not measured |

### The recipe

`recipes/autoconf.recipe`, release 0.84:

```
name: autoconf
version: 2.73
source: autoconf-2.73.tar.xz 9fd672b1c8425fac2fa67fa0477b990987268b90ff36d5f016dae57be0d6b52e
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: m4 perl
build:
python3 $SOURCES/guards/guard.py autoconf .
./configure --prefix=/usr
make
make DESTDIR=$DEST install
```

### The commands explained

`python3 $SOURCES/guards/guard.py autoconf .` changes `lib/Autom4te/C4che.pm`. `autom4te` keeps a cache index,
`autom4te.cache/requests`, in the folder where it runs, and loads it with a Perl string `eval`; the lexer check of
perl (8.32) does not see code given to `eval` as a string. The guard adds a function written in Perl that checks the
open file before the `eval`: unless the process runs unconfined or the file is not a regular file, it finds the mount
of the file in `/proc/self/mountinfo` and refuses ("ConfOS: refused: this file is not recorded in the declaration")
when that mount is `noexec` or cannot be found. See the Law, chapter 9.

`--prefix=/usr`
:   install under `/usr`.

`make` prepares the scripts and the frozen macro files; `make DESTDIR=$DEST install` installs them into `$DEST` (see
8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/autoconf.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/autoconf-2.73.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   autoconf, autoheader, autom4te, autoreconf, autoscan, autoupdate, ifnames

Installed libraries
:   none

Installed folders
:   /usr/share/autoconf

Other files
:   under /usr/share/autoconf: the m4 macro files of autoconf, autotest and m4sugar with their frozen forms (`.m4f`),
    the Perl modules of `Autom4te`, `autom4te.cfg`, `autoscan.list`, `INSTALL`, and the auxiliary scripts
    `config.guess`, `config.sub`, `install-sh`.

#### Short descriptions

`autoconf`
:   makes a `configure` script from `configure.ac`.

`autoheader`
:   makes the template header (`config.h.in`) that `configure` fills in.

`autom4te`
:   runs m4 with the autoconf macros and keeps a cache of results; the other programs call it.

`autoreconf`
:   runs autoconf, autoheader, aclocal, automake, libtoolize and the like again, in the right order, on a package.

`autoscan`
:   scans source files and drafts a first `configure.ac`.

`autoupdate`
:   replaces obsolete macros in a `configure.ac` with their current form.

`ifnames`
:   lists the identifiers that the `#if` lines of C files test.

### Differences from Linux From Scratch 13.1

- Added the guard line `guard.py autoconf`: the Law (EXECUTORS.md, row autom4te).
- The test suite (`make check`) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).

## 8.34 automake-1.18.1 {#pkg-automake}

Automake writes `Makefile.in` files from short descriptions in `Makefile.am`; `configure` then turns them into
makefiles. With autoconf and libtool it is run by `autogen.sh` of apparmor (BASE.md, reason P). Its programs are
Perl scripts and are covered by the guards of perl, m4 and bash (EXECUTORS.md).

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `automake-1.18.1.tar.xz`, 1.6 MiB, SHA-256 `168aa363278351b89af56684448f525a5bce5079d0b6842bd910fdd3f1646887` |
| Installed | 1.3 MiB in 114 files |
| Needs at build time | `autoconf`, `perl` |
| Build folder | not measured |

### The recipe

`recipes/automake.recipe`, release 0.84:

```
name: automake
version: 1.18.1
source: automake-1.18.1.tar.xz 168aa363278351b89af56684448f525a5bce5079d0b6842bd910fdd3f1646887
needs: autoconf perl
build:
./configure --prefix=/usr
make
make DESTDIR=$DEST install
```

### The commands explained

`--prefix=/usr`
:   install under `/usr`.

`make` prepares the scripts; `make DESTDIR=$DEST install` installs them into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/automake.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/automake-1.18.1.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   aclocal, aclocal-1.18 (hard link to aclocal), automake, automake-1.18 (hard link to automake)

Installed libraries
:   none

Installed folders
:   /usr/share/aclocal-1.18, /usr/share/automake-1.18

Other files
:   the m4 macros of automake in /usr/share/aclocal-1.18; in /usr/share/automake-1.18 its Perl modules, the
    makefile fragments (`am/*.am`) and the auxiliary scripts it copies into packages (`compile`, `depcomp`,
    `install-sh`, `missing`, `test-driver`, `ylwrap` and others); a `README` in /usr/share/aclocal.

#### Short descriptions

`automake`, `automake-1.18`
:   makes `Makefile.in` files from `Makefile.am` files.

`aclocal`, `aclocal-1.18`
:   collects the m4 macros a `configure.ac` uses into `aclocal.m4`.

### Differences from Linux From Scratch 13.1

- `--docdir=/usr/share/doc/automake-1.18.1` is dropped: documentation is not part of the base (BASE.md).
- The test suite (`make check`) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).

## 8.35 autoconf-archive-2026.11.11 {#pkg-autoconf-archive}

The Autoconf Archive is a collection of several hundred extra m4 macros (`AX_...`) for `configure.ac` files. It is
data only: nothing is compiled. The recipe of apparmor names it in its `needs` line, for its `autogen.sh`; BASE.md
lists it among the packages of the base that Linux From Scratch 13.1 does not have, but its table of programs gives
no row for it.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `autoconf-archive-2026.11.11.tar.xz`, 672 KiB, SHA-256 `2c18f15e2b3bb79e09622b27391df07d8608ce9f07fbfc7c1143fa683891ab26` |
| Installed | 2.1 MiB in 586 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/autoconf-archive.recipe`, release 0.84:

```
name: autoconf-archive
version: 2026.11.11
source: autoconf-archive-2026.11.11.tar.xz 2c18f15e2b3bb79e09622b27391df07d8608ce9f07fbfc7c1143fa683891ab26
build:
./configure --prefix=/usr
make
make DESTDIR=$DEST install
```

### The commands explained

`--prefix=/usr`
:   install under `/usr`; the macros go to `/usr/share/aclocal`, where `aclocal` finds them.

`make` has nothing to compile; `make DESTDIR=$DEST install` copies the macros into `$DEST` (see 8.1). The package
tool drops the documentation that is installed with them (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/autoconf-archive.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/autoconf-archive-2026.11.11.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   none

Installed folders
:   none new; files under /usr/share/aclocal

Other files
:   586 macro files `ax_*.m4` in /usr/share/aclocal.

#### Short descriptions

`ax_*.m4`
:   m4 macros for `configure.ac`, each testing one thing (a compiler flag, a library, a language feature).

### Differences from Linux From Scratch 13.1

- The package is not in Linux From Scratch 13.1. BASE.md keeps its 0.70 version; where its commands come from is
  not recorded.

## 8.36 openssl-4.0.3 {#pkg-openssl}

OpenSSL is a library of cryptography and of the TLS protocol, with the `openssl` command line tool. The kernel build
uses it for its certificates, python uses it for its `ssl` and `hashlib` modules, and curl for secure downloads
(BASE.md, reasons P and C). Its providers and engines are shared libraries, so loading one from an unrecorded file is
refused by the mount and by AppArmor (EXECUTORS.md).

| | |
|---|---|
| Build time | 1.4 BU |
| Source | `openssl-4.0.3.tar.gz`, 52.7 MiB, SHA-256 `325b5c806167c13b40b1ffeadfe0248197c00eccc4cf123ec1e28d2d2fd216d9` |
| Installed | 11.9 MiB in 159 files |
| Needs at build time | `perl`, `zlib` |
| Build folder | not measured |

### The recipe

`recipes/openssl.recipe`, release 0.84:

```
name: openssl
version: 4.0.3
source: openssl-4.0.3.tar.gz 325b5c806167c13b40b1ffeadfe0248197c00eccc4cf123ec1e28d2d2fd216d9
needs: perl zlib
build:
./config --prefix=/usr --openssldir=/etc/ssl --libdir=lib shared zlib-dynamic
make
make INSTALL_LIBS= DESTDIR=$DEST install_sw install_ssldirs
```

### The commands explained

`./config` is a small script that runs `Configure` with the same arguments; since OpenSSL 3.0 the two do the same
thing.

`--prefix=/usr`
:   install under `/usr`.

`--openssldir=/etc/ssl`
:   the folder of the configuration files of OpenSSL, and the default place of certificates and keys.

`--libdir=lib`
:   install the libraries in `/usr/lib` (the name is taken below the prefix), with no multilib suffix.

`shared`
:   build the shared libraries `libcrypto` and `libssl` (the opposite of `no-shared`).

`zlib-dynamic`
:   support zlib compression, loading the zlib library only when it is needed.

`make` compiles the libraries, the providers and the `openssl` tool.

`make INSTALL_LIBS= DESTDIR=$DEST install_sw install_ssldirs` installs into `$DEST` (see 8.1):

`INSTALL_LIBS=`
:   this variable lists the static libraries to install; set empty, no `libcrypto.a` or `libssl.a` is installed.

`install_sw`
:   install the software only: libraries, headers, modules, the `openssl` tool (not the documentation).

`install_ssldirs`
:   create the folders under `/etc/ssl` (`certs`, `private`, `misc`), install the helper scripts in `misc`, and
    install `openssl.cnf` and `ct_log_list.cnf` together with their pristine copies (`.dist`). The folders `certs` and `private` are
    empty, and the package tool drops empty folders (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/openssl.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/openssl-4.0.3.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   openssl

Installed libraries
:   libcrypto.so.4, libssl.so.4 (with the links libcrypto.so and libssl.so); the provider module legacy.so in
    /usr/lib/ossl-modules

Installed folders
:   /etc/ssl, /usr/include/openssl, /usr/lib/cmake, /usr/lib/ossl-modules

Other files
:   144 headers in /usr/include/openssl; `openssl.cnf`, `ct_log_list.cnf` and their `.dist` copies in /etc/ssl; the
    scripts `CA.pl` and `tsget.pl` (with the link `tsget`) in /etc/ssl/misc; three pkg-config files and two CMake
    files.

#### Short descriptions

`openssl`
:   a command line tool for keys, certificates, hashes, encryption and TLS connections.

`libcrypto.so`
:   the cryptographic algorithms and the supporting routines (keys, certificates, encodings).

`libssl.so`
:   the TLS and DTLS protocols, built on libcrypto.

`legacy.so`
:   a provider with old algorithms that are not loaded by default.

`CA.pl`, `tsget.pl`
:   Perl helper scripts: a simple certificate authority, and a client for time stamp requests.

### Differences from Linux From Scratch 13.1

- The version is 4.0.3, not the 4.0.1 of Linux From Scratch 13.1: the version that fixes the faults named by two
  security advisories of 13.1 (section 1.2).
- `make INSTALL_LIBS= MANSUFFIX=ssl install` becomes `make INSTALL_LIBS= DESTDIR=$DEST install_sw install_ssldirs`:
  the documentation targets are not run, and the moving and copying of the documentation into
  `/usr/share/doc/openssl-4.0.3` is left out. Documentation is not part of the base (BASE.md).
- The test suite (`make test`) is not run (section 4.5).

## 8.37 curl-8.23.0 {#pkg-curl}

Curl transfers data to and from servers by URL (HTTP, HTTPS, FTP and others); libcurl is the same as a library. It
is the source fetcher of the checks (BASE.md, reason C). Its configuration files decide where it writes, so its
source carries a guard.

| | |
|---|---|
| Build time | 0.5 BU |
| Source | `curl-8.23.0.tar.xz`, SHA-256 `8dadd7d2536a314f982ad05a651b713f426bf7d02cc2c76cffb9796f2218e6c5`; the folder `files/guards`, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131`; together 2.9 MiB |
| Installed | 1.5 MiB in 18 files |
| Needs at build time | `openssl`, `zlib`, `zstd` |
| Build folder | not measured |

### The recipe

`recipes/curl.recipe`, release 0.84:

```
name: curl
version: 8.23.0
source: curl-8.23.0.tar.xz 8dadd7d2536a314f982ad05a651b713f426bf7d02cc2c76cffb9796f2218e6c5
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: openssl zlib zstd
build:
python3 $SOURCES/guards/guard.py curl .
./configure --prefix=/usr --disable-static --with-openssl --without-libpsl --without-brotli \
            --without-libidn2 --without-nghttp2 --disable-ldap --disable-manual \
            --with-ca-bundle=/etc/ssl/certs/ca-certificates.crt
make
make DESTDIR=$DEST install
```

### The commands explained

`python3 $SOURCES/guards/guard.py curl .` copies `confos-code.h` into `src/` and changes `src/tool_parsecfg.c`: before
curl reads a configuration file (`-K FILE`, or `~/.curlrc` read at start), it checks the open descriptor; if the file
is a regular file on a `noexec` mount, the file is closed and not read, and the reading returns an error. Options
typed on the command line stay allowed. See the Law, chapter 9.

`--prefix=/usr`
:   install under `/usr`.

`--disable-static`
:   build libcurl only as a shared library.

`--with-openssl`
:   use OpenSSL (8.36) for TLS.

`--without-libpsl`
:   do not use libpsl (the list of public domain suffixes, used to judge cookies).

`--without-brotli`
:   no brotli decompression of responses.

`--without-libidn2`
:   no libidn2 (host names in non-ASCII characters).

`--without-nghttp2`
:   no nghttp2, hence no HTTP/2.

`--disable-ldap`
:   no LDAP support.

`--disable-manual`
:   leave out the built-in manual that `curl --manual` prints.

`--with-ca-bundle=/etc/ssl/certs/ca-certificates.crt`
:   the file of trusted certificate authorities that curl uses by default. No package of this chapter installs that
    file (as far as the passports show).

`make` compiles libcurl and `curl`; `make DESTDIR=$DEST install` installs them into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/curl.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/curl-8.23.0.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   curl, curl-config, wcurl

Installed libraries
:   libcurl.so.4.8.0 (with the links libcurl.so.4 and libcurl.so)

Installed folders
:   /usr/include/curl

Other files
:   12 headers in /usr/include/curl; `libcurl.pc` in /usr/lib/pkgconfig; `libcurl.m4` in /usr/share/aclocal.

#### Short descriptions

`curl`
:   downloads or uploads data by URL.

`curl-config`
:   prints the compiler and linker flags for building against libcurl.

`wcurl`
:   a small script around curl for downloading files by their URLs.

`libcurl.so`
:   the transfer library behind `curl`, for use by other programs.

### Differences from Linux From Scratch 13.1

- The package is not in Linux From Scratch 13.1. BASE.md keeps its 0.70 version; where its commands come from is
  not recorded.

## 8.38 elfutils-0.195 {#pkg-elfutils}

Elfutils is a set of tools and libraries for ELF files, the format of programs and libraries on Linux. ConfOS builds
only one part of it, `libelf`, the library that reads and writes ELF files: the kernel build needs it for `objtool`
(BASE.md, reason P).

| | |
|---|---|
| Build time | 0.2 BU |
| Source | `elfutils-0.195.tar.bz2`, 11.5 MiB, SHA-256 `37629fdf7f1f3dc2818e138fca2b8094177d6c2d0f701d3bb650a561218dc026` |
| Installed | 176 KiB in 6 files |
| Needs at build time | `zlib`, `bzip2`, `xz`, `zstd` |
| Build folder | not measured |

### The recipe

`recipes/elfutils.recipe`, release 0.84:

```
name: elfutils
version: 0.195
source: elfutils-0.195.tar.bz2 37629fdf7f1f3dc2818e138fca2b8094177d6c2d0f701d3bb650a561218dc026
needs: zlib bzip2 xz zstd
build:
./configure --prefix=/usr --disable-debuginfod --enable-libdebuginfod=dummy --disable-nls
make -C lib
make -C libelf
make -C libelf DESTDIR=$DEST install
install -vDm644 config/libelf.pc $DEST/usr/lib/pkgconfig/libelf.pc
rm $DEST/usr/lib/libelf.a
```

### The commands explained

`--prefix=/usr`
:   install under `/usr`.

`--disable-debuginfod`
:   do not build the debuginfod server (a service that hands out debugging information over HTTP).

`--enable-libdebuginfod=dummy`
:   build the debuginfod client library only as a stub that does nothing, so no HTTP client library is needed.

`--disable-nls`
:   no translated messages.

`make -C lib` compiles the small internal helper library that libelf uses (`-C lib`: run make in the folder
`lib`). `make -C libelf` compiles libelf. `make -C libelf DESTDIR=$DEST install` installs libelf alone into `$DEST`
(see 8.1); the rest of elfutils is neither built nor installed.

`install -vDm644 config/libelf.pc $DEST/usr/lib/pkgconfig/libelf.pc` installs the pkg-config file of libelf, which
the install of the folder `libelf` does not install.

`-v`
:   print what is installed.

`-D`
:   create the missing folders of the target path (`$DEST` starts empty).

`-m644`
:   give the file the mode 644 (read and write for the owner, read for others).

`rm $DEST/usr/lib/libelf.a` deletes the static library, so only the shared one is installed. The reason is not
recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/elfutils.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/elfutils-0.195.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   libelf-0.195.so (with the links libelf.so.1 and libelf.so)

Installed folders
:   /usr/include/elfutils

Other files
:   the headers `libelf.h`, `gelf.h`, `nlist.h`, `elfutils/elf-knowledge.h`; `libelf.pc` in /usr/lib/pkgconfig.

#### Short descriptions

`libelf.so`
:   reads, creates and changes ELF files (programs, libraries, object files).

### Differences from Linux From Scratch 13.1

- Added `--disable-nls`: translations are left out of the base (BASE.md).
- The test suite (`make -k check`) is not run (section 4.5).
- `make -C libelf install` becomes `make -C libelf DESTDIR=$DEST install` (see 8.1), and `install -vm644
  config/libelf.pc /usr/lib/pkgconfig` becomes `install -vDm644 ... $DEST/usr/lib/pkgconfig/libelf.pc`, which
  creates the folder in the empty `$DEST`.
- Otherwise the commands, including the removal of `libelf.a`, are those of the book.

## 8.39 libffi-3.8.0 {#pkg-libffi}

Libffi lets a program call a C function whose arguments and return type are known only at run time. Python's
`ctypes` module is built on it, and the tools of ConfOS use `ctypes` for system calls such as `mount` (BASE.md, reason
A).

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `libffi-3.8.0.tar.gz`, 1.5 MiB, SHA-256 `7da3e2d9a171eb0a038f592ecad3ff2bb2550f3496d87b3b29ad0cf4430c0db4` |
| Installed | 109 KiB in 4 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/libffi.recipe`, release 0.84:

```
name: libffi
version: 3.8.0
source: libffi-3.8.0.tar.gz 7da3e2d9a171eb0a038f592ecad3ff2bb2550f3496d87b3b29ad0cf4430c0db4
build:
./configure --prefix=/usr --disable-static --disable-docs
make
make DESTDIR=$DEST install
```

### The commands explained

`--prefix=/usr`
:   install under `/usr`.

`--disable-static`
:   build only the shared library, without `libffi.a`.

`--disable-docs`
:   do not build the documentation.

`make` compiles the library; `make DESTDIR=$DEST install` installs it into `$DEST` (see 8.1). The manual pages that
are still installed are dropped by the package tool (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/libffi.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/libffi-3.8.0.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   libffi.so.8.5.0 (with the links libffi.so.8 and libffi.so)

Installed folders
:   none new; files under /usr/include, /usr/lib, /usr/lib/pkgconfig

Other files
:   the headers `ffi.h` and `ffitarget.h`; `libffi.pc`.

#### Short descriptions

`libffi.so`
:   builds and performs calls to C functions described at run time (the foreign function interface).

### Differences from Linux From Scratch 13.1

- `--with-gcc-arch=native` is dropped: reason not recorded. (With it, the library would be tuned for the processor
  of the building computer; `configure --help`: "use architecture <arch> for gcc -march/-mtune, instead of
  guessing".)
- Added `--disable-docs`: documentation is not part of the base (BASE.md).
- The test suite (`make check`) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).

## 8.40 mpdecimal-4.0.1 {#pkg-mpdecimal}

Mpdecimal is a library for exact decimal floating-point arithmetic, with a C++ interface. Python's `decimal` module
uses it; ConfOS builds python against it, as Linux From Scratch 13.1 does, since the copy bundled with python is
deprecated (BASE.md, reason A).

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `mpdecimal-4.0.1.tar.gz`, 309 KiB, SHA-256 `96d33abb4bb0070c7be0fed4246cd38416188325f820468214471938545b1ac8` |
| Installed | 369 KiB in 6 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/mpdecimal.recipe`, release 0.84:

```
name: mpdecimal
version: 4.0.1
source: mpdecimal-4.0.1.tar.gz 96d33abb4bb0070c7be0fed4246cd38416188325f820468214471938545b1ac8
build:
./configure --prefix=/usr --disable-static
make
make DESTDIR=$DEST install
```

### The commands explained

`--prefix=/usr`
:   install under `/usr`.

`--disable-static`
:   build only the shared libraries (static ones are built by default).

`make` compiles `libmpdec` and `libmpdec++` (the C++ library is built by default); `make DESTDIR=$DEST install`
installs them into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/mpdecimal.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/mpdecimal-4.0.1.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   libmpdec.so.4.0.1, libmpdec++.so.4.0.1 (each with its links `.so.4` and `.so`)

Installed folders
:   none new; files under /usr/include, /usr/lib, /usr/lib/pkgconfig

Other files
:   the headers `mpdecimal.h` and `decimal.hh`; `libmpdec.pc` and `libmpdec++.pc`.

#### Short descriptions

`libmpdec.so`
:   decimal arithmetic of arbitrary precision, correctly rounded, in C.

`libmpdec++.so`
:   the C++ interface to libmpdec.

### Differences from Linux From Scratch 13.1

- `--docdir=/usr/share/doc/mpdecimal-4.0.1` is dropped: documentation is not part of the base (BASE.md).
- The tests (`make check_local`) are not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).

## 8.41 python-3.14.10 {#pkg-python}

Python is a programming language and its interpreter with a large standard library. The tools of ConfOS itself,
`confpkg`, `confos-assemble` and `confos`, are written in Python, so the system needs it to apply its declaration
(BASE.md, reason A). Python runs code from many kinds of files (scripts, modules found on its search path, startup
files, compiled `.pyc` files), so its source carries the largest guard of the base. Code typed by a person, such as
`python3 -c '...'`, stays allowed.

| | |
|---|---|
| Build time | 1.4 BU |
| Source | `Python-3.14.10.tar.xz`, SHA-256 `de414a57119abef52784d8993e341d53aed635fc2b05c2607d9f98a2c5b72032`; `Python-3.14.7-openssl_4-1.patch`, SHA-256 `707a0c457192ac2f3b5b8a51481bc5ebd12db22d57c1dbe0256138ee6e070792`; the folder `files/guards`, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131`; together 23.2 MiB |
| Installed | 29.4 MiB in 1078 files |
| Needs at build time | `zlib`, `bzip2`, `xz`, `libffi`, `openssl`, `ncurses`, `readline`, `mpdecimal` |
| Build folder | not measured |

### The recipe

`recipes/python.recipe`, release 0.84:

```
name: python
version: 3.14.10
source: Python-3.14.10.tar.xz de414a57119abef52784d8993e341d53aed635fc2b05c2607d9f98a2c5b72032
source: Python-3.14.7-openssl_4-1.patch 707a0c457192ac2f3b5b8a51481bc5ebd12db22d57c1dbe0256138ee6e070792
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: zlib bzip2 xz libffi openssl ncurses readline mpdecimal
build:
patch -Np1 -i $SOURCES/Python-3.14.7-openssl_4-1.patch
python3 $SOURCES/guards/guard.py python .
./configure --prefix=/usr --enable-shared --without-ensurepip --without-static-libpython --without-remote-debug
make
make DESTDIR=$DEST install
find $DEST -name __pycache__ -prune -exec rm -rf {} +
rm -rf $DEST/usr/lib/python3.14/test $DEST/usr/lib/python3.14/idlelib/idle_test
```

### The commands explained

`patch -Np1 -i $SOURCES/Python-3.14.7-openssl_4-1.patch` applies changes taken from the Python developers that let
the `ssl` module build and work with OpenSSL 4.0 (the patch's own header: "Fix build failure and runtime issues
with OpenSSL 4.0"). The patch was made for Python 3.14.7, the version of Linux From Scratch 13.1; it applies to
3.14.10 unchanged.

`-N`
:   skip a part that seems to be applied already, instead of reversing it.

`-p1`
:   strip the first folder from the file names in the patch.

`-i FILE`
:   read the patch from this file.

`python3 $SOURCES/guards/guard.py python .` puts the check into the source. Here `python3` is the temporary Python of
stage 2; the guard changes the new source, not the running interpreter. The changes:

- `Objects/fileobject.c`: `PyFile_OpenCode`, the opener through which Python reads every file it will run or import
  (`io.open_code`), checks the descriptor and raises `PermissionError` for a regular file on a `noexec` mount;
- `Python/pythonrun.c`: the file runners (`_PyRun_AnyFile`, `_PyRun_SimpleFile`, `_PyRun_File`), the runner of `.pyc`
  files and the interactive step `_PyRun_InteractiveOne` refuse such a descriptor too (`python3 FILE`,
  `python3 < FILE`);
- `Lib/importlib/_bootstrap_external.py`: compiled `.pyc` files are read through `io.open_code`;
- `Lib/_pyrepl/main.py` and `Lib/asyncio/__main__.py`: `PYTHONSTARTUP` is read through `io.open_code`;
- `Lib/doctest.py`, `Lib/trace.py`, `Lib/pickle.py`: the files these modules run or unpickle from their command
  line are read through `io.open_code`; `python3 -m pickle -` checks standard input;
- a new module `Lib/_confos.py` holds the same check in Python, and `Lib/code.py`, `Lib/cmd.py` and `Lib/pdb.py` use
  it on standard input before they read statements or debugger commands from it;
- `Lib/pdb.py`: `.pdbrc` in the home and in the current folder is read through `io.open_code`.

Imports from the current folder or `PYTHONPATH`, `-m`, `.pth` files and `sitecustomize` all go through the import
system and so through `io.open_code`. A terminal and a pipe stay allowed. See the Law, chapter 9.

`--prefix=/usr`
:   install under `/usr`.

`--enable-shared`
:   build the interpreter as a shared library, `libpython3.14.so`, used by `python3` and by programs that embed
    Python.

`--without-ensurepip`
:   do not run `ensurepip` at installation, so pip is not installed. The module `ensurepip` itself stays in the
    library.

`--without-static-libpython`
:   do not build `libpython3.14.a` and do not install `python.o`.

`--without-remote-debug`
:   leave out the remote debugging support of Python 3.14 (PEP 768): the code that lets one process make another
    Python process run a file (`sys.remote_exec`, `python3 -m pdb -p PID`) is not compiled. EXECUTORS.md lists this
    way of running code as closed by this option.

`make` compiles the interpreter and the extension modules; `make DESTDIR=$DEST install` installs them into `$DEST`
(see 8.1).

`find $DEST -name __pycache__ -prune -exec rm -rf {} +` deletes every `__pycache__` folder that the installation
filled with compiled byte code.

`-name __pycache__`
:   match folders with this name.

`-prune`
:   do not descend into a matched folder.

`-exec rm -rf {} +`
:   remove the matched folders with their content, many per call of `rm`.

The reason is not recorded.

`rm -rf $DEST/usr/lib/python3.14/test $DEST/usr/lib/python3.14/idlelib/idle_test` deletes the test suites of
Python and of IDLE (`-r`: with their content; `-f`: no error if missing). The reason is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/python.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/python-3.14.10.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   idle3 (link to idle3.14), idle3.14, pydoc3 (link to pydoc3.14), pydoc3.14, python3 (link to python3.14),
    python3.14, python3-config (link to python3.14-config), python3.14-config

Installed libraries
:   libpython3.14.so.1.0 (with the link libpython3.14.so), libpython3.so; 73 extension modules in
    /usr/lib/python3.14/lib-dynload (among them `_ctypes`, `_decimal`, `_ssl`, `_hashlib`, `zlib`, `_bz2`, `_lzma`,
    `readline`, `pyexpat`)

Installed folders
:   /usr/include/python3.14, /usr/lib/python3.14

Other files
:   285 headers under /usr/include/python3.14; the standard library under /usr/lib/python3.14 (785 files in all,
    the extension modules included, with `_confos.py` from the guard and the build files in `config-3.14-x86_64-linux-gnu`); `python-3.14.pc`,
    `python-3.14-embed.pc` and their `python3` links in /usr/lib/pkgconfig.

#### Short descriptions

`python3`, `python3.14`
:   the Python interpreter.

`pydoc3`, `pydoc3.14`
:   shows the documentation of modules, functions and classes.

`idle3`, `idle3.14`
:   starts IDLE, the editor and shell of Python, which needs the `tkinter` module.

`python3-config`, `python3.14-config`
:   prints the compiler and linker flags for building against libpython.

`libpython3.14.so`
:   the interpreter as a shared library.

`libpython3.so`
:   a small library for extension modules that use only the stable interface of Python 3; it forwards to
    libpython3.14.

### Differences from Linux From Scratch 13.1

- The version is 3.14.10, not the 3.14.7 of Linux From Scratch 13.1: the version with the fixes named by security
  advisories of 13.1 that the 3.14 series has (section 1.2). The OpenSSL 4 patch of 13.1 is kept.
- The patch is read from `$SOURCES` instead of `..`: the sources of a recipe are in `$SOURCES` (see 8.1).
- Added the guard line `guard.py python`: the Law (EXECUTORS.md, rows python3).
- `--with-system-expat` is dropped: expat is not in the base; python uses its bundled expat (BASE.md).
- `--enable-optimizations` is dropped: reason not recorded.
- Added `--without-ensurepip`: reason not recorded.
- Added `--without-remote-debug`: python remote execution is built out (EXECUTORS.md, since 0.80).
- The test suite (`make test`) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).
- `/etc/pip.conf` is not written: pip is not installed (`--without-ensurepip`).
- The HTML documentation is not installed: documentation is not part of the base (BASE.md).
- Added the removal of `__pycache__` folders and of the test suites: reason not recorded.

## 8.42 confpkg-0.82 {#pkg-confpkg}

Confpkg is a package of ConfOS itself: the package tool `confpkg` (it builds a recipe into a package file, checks
and installs package files, and keeps the passports of installed packages) and the disk assembler
`confos-assemble`, which makes a clean installation of ConfOS from packages and a declaration. ConfOS needs it to
apply the declaration and to build its own packages (BASE.md, reasons A and P). Up to here stage 3 has run the copy
of the tool in the tree; from this page on, the system also has the tool as an installed package.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | the folder `tools` of the tree, tree checksum `58fdd61ef5dd41816d0c7ab926424185eff2aeabef8fd5360faf206c1a7f7f3d`, 51 KiB |
| Installed | 35 KiB in 2 files |
| Needs at build time | `python` |
| Build folder | not measured |

### The recipe

`recipes/confpkg.recipe`, release 0.84:

```
name: confpkg
version: 0.82
source: tools 58fdd61ef5dd41816d0c7ab926424185eff2aeabef8fd5360faf206c1a7f7f3d
option: keep-empty-dirs=yes
needs: python
build:
# the tool's own tests: it must refuse bad archives
python3 test-confpkg ./confpkg
install -Dm755 confpkg $DEST/usr/bin/confpkg
install -Dm755 confos-assemble $DEST/usr/bin/confos-assemble
mkdir -p $DEST/usr/lib/confpkg
```

### The commands explained

The source is a folder of the tree, not an archive: it is copied into the work folder and checked by its tree
checksum (see 8.1). The option `keep-empty-dirs=yes` tells the package tool not to remove empty folders from this
package.

`python3 test-confpkg ./confpkg` runs the tests of the tool against the copy being packaged. As the recipe's comment
says, they check that the tool refuses bad archives: a missing member, a path with `..`, an absolute path, a special
file, a member below a link, a file owned by another package, and more. If one test fails, the build stops. The log
of 0.82 (the version of confpkg in release 0.84) shows every test as `PASS`.

`install -Dm755 confpkg $DEST/usr/bin/confpkg` and the same for `confos-assemble` copy the two programs into
`$DEST/usr/bin`.

`-D`
:   create the missing folders of the target path.

`-m755`
:   give the file the mode 755 (executable by everyone, writable by the owner).

`mkdir -p $DEST/usr/lib/confpkg` creates the folder where `confpkg install` keeps a copy of the passport of each
installed package (`/usr/lib/confpkg/<name>.passport`). It is empty in the package, so `keep-empty-dirs=yes` is
needed to keep it.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/confpkg.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/confpkg-0.82.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   confos-assemble, confpkg

Installed libraries
:   none

Installed folders
:   /usr/lib/confpkg

Other files
:   none

#### Short descriptions

`confpkg`
:   builds a recipe into a package file, verifies and installs package files, and lists and checks installed
    packages.

`confos-assemble`
:   makes the disk image of a clean installation of ConfOS from the packages and a declaration.

### Differences from Linux From Scratch 13.1

- The package is not in Linux From Scratch 13.1: it is ConfOS's own (BASE.md); its commands are those of its recipe.

## 8.43 coreutils-9.11 {#pkg-coreutils}

GNU coreutils holds the basic tools for files, text and the shell: `ls`, `cp`, `mv`, `rm`, `cat`, `sort`, `date` and
about a hundred more. The boot scripts, the recipes and the checks all use them (BASE.md, reasons B, A, P and C).
ConfOS also takes its `hostname` program from here, because inetutils is not in the base.

| | |
|---|---|
| Build time | 1.4 BU |
| Source | `coreutils-9.11.tar.xz`, 6.3 MiB, SHA-256 `394024eda0a5955217ceda9cd1201e65dc8fa3aa29c2951135a49521d57c3cc3` |
| Installed | 7.5 MiB in 104 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/coreutils.recipe`, release 0.84:

```
name: coreutils
version: 9.11
source: coreutils-9.11.tar.xz 394024eda0a5955217ceda9cd1201e65dc8fa3aa29c2951135a49521d57c3cc3
build:
FORCE_UNSAFE_CONFIGURE=1 ./configure --prefix=/usr --enable-install-program=hostname --disable-nls
make
make DESTDIR=$DEST install
mkdir -p $DEST/usr/sbin
mv -v $DEST/usr/bin/chroot $DEST/usr/sbin
```

### The commands explained

`FORCE_UNSAFE_CONFIGURE=1`
:   sets this variable for `configure` only. The `configure` of coreutils stops with "you should not run configure as
    root" when run by the superuser; with the variable set it goes on.

`--prefix=/usr`
:   install under `/usr`.

`--enable-install-program=hostname`
:   also install `hostname`, which coreutils builds but does not install by default (the default list of programs
    not installed is arch, coreutils, hostname, kill, uptime).

`--disable-nls`
:   no translated messages.

`make` compiles the programs; `make DESTDIR=$DEST install` installs them into `$DEST` (see 8.1).

`mkdir -p $DEST/usr/sbin` creates the folder in `$DEST`, and `mv -v $DEST/usr/bin/chroot $DEST/usr/sbin` moves
`chroot` there, among the programs for the superuser (`-v`: print the move).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/coreutils.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/coreutils-9.11.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   [, b2sum, base32, base64, basename, basenc, cat, chgrp, chmod, chown, chroot (in /usr/sbin), cksum, comm, cp,
    csplit, cut, date, dd, df, dir, dircolors, dirname, du, echo, env, expand, expr, factor, false, fmt, fold, groups,
    head, hostid, hostname, id, install, join, link, ln, logname, ls, md5sum, mkdir, mkfifo, mknod, mktemp, mv, nice,
    nl, nohup, nproc, numfmt, od, paste, pathchk, pinky, pr, printenv, printf, ptx, pwd, readlink, realpath, rm,
    rmdir, seq, sha1sum, sha224sum, sha256sum, sha384sum, sha512sum, shred, shuf, sleep, sort, split, stat, stdbuf,
    stty, sum, sync, tac, tail, tee, test, timeout, touch, tr, true, truncate, tsort, tty, uname, unexpand, uniq,
    unlink, users, vdir, wc, who, whoami, yes

Installed libraries
:   libstdbuf.so in /usr/libexec/coreutils

Installed folders
:   /usr/libexec/coreutils

Other files
:   none

#### Short descriptions

`[`, `test`
:   evaluate a condition on files, strings or numbers and set the exit status.

`b2sum`
:   computes or checks BLAKE2 checksums.

`base32`, `base64`
:   encode data in base32 or base64, or decode it.

`basenc`
:   encodes or decodes data in one of several encodings (base64, base32, base16 and others).

`basename`
:   prints a file name without its folder and, optionally, a suffix.

`cat`
:   joins files and writes them to standard output.

`chgrp`, `chown`
:   change the group, or the owner and group, of files.

`chmod`
:   changes the permission bits of files.

`chroot`
:   runs a command with another folder as its root.

`cksum`
:   computes or checks checksums (CRC and other algorithms).

`comm`
:   compares two sorted files line by line.

`cp`
:   copies files and folders.

`csplit`
:   splits a file into pieces at lines that match a pattern.

`cut`
:   prints selected fields or columns of each line.

`date`
:   prints or sets the date and time.

`dd`
:   copies a file block by block, converting it on the way.

`df`
:   reports the free and used space of file systems.

`dir`, `vdir`
:   list folder contents, like `ls -C -b` and `ls -l -b`.

`dircolors`
:   prints the shell command that sets the colours of `ls`.

`dirname`
:   prints the folder part of a file name.

`du`
:   estimates the space files and folders take.

`echo`
:   prints its arguments.

`env`
:   runs a program in a changed environment, or prints the environment.

`expand`, `unexpand`
:   turn tabs into spaces, and spaces into tabs.

`expr`
:   evaluates an expression and prints the result.

`factor`
:   prints the prime factors of numbers.

`false`, `true`
:   do nothing and exit with failure, or with success.

`fmt`
:   reformats paragraphs of text to a given width.

`fold`
:   wraps long lines at a given width.

`groups`
:   prints the groups an account belongs to.

`head`, `tail`
:   print the first, or the last, part of files; `tail -f` follows a growing file.

`hostid`
:   prints the numeric identifier of the host.

`hostname`
:   prints or sets the name of the host.

`id`
:   prints the user and group identities of an account.

`install`
:   copies files and sets their mode, owner and group.

`join`
:   joins the lines of two files that share a field.

`link`, `unlink`
:   make a hard link, or remove a file, with the system call of that name and nothing else.

`ln`
:   makes links between files.

`logname`
:   prints the login name of the current session.

`ls`
:   lists the contents of folders.

`md5sum`, `sha1sum`, `sha224sum`, `sha256sum`, `sha384sum`, `sha512sum`
:   compute or check MD5 and SHA checksums.

`mkdir`
:   makes folders.

`mkfifo`
:   makes named pipes.

`mknod`
:   makes block or character device files.

`mktemp`
:   makes a temporary file or folder with a unique name.

`mv`
:   moves or renames files.

`nice`
:   runs a program with a changed scheduling priority.

`nl`
:   numbers the lines of files.

`nohup`
:   runs a command that keeps running after the terminal hangs up.

`nproc`
:   prints the number of processors available.

`numfmt`
:   converts numbers to and from human-readable forms (such as 1K, 1M).

`od`
:   dumps files in octal, hexadecimal and other forms.

`paste`
:   joins the lines of files side by side.

`pathchk`
:   checks whether file names are valid or portable.

`pinky`
:   prints short information about logged-in users.

`pr`
:   formats text files into pages for printing.

`printenv`
:   prints all or some environment variables.

`printf`
:   formats and prints data.

`ptx`
:   makes a permuted index of the words of files.

`pwd`
:   prints the current folder.

`readlink`
:   prints the target of a symbolic link, or a canonical file name.

`realpath`
:   prints the resolved absolute file name.

`rm`
:   removes files or folders.

`rmdir`
:   removes empty folders.

`seq`
:   prints a sequence of numbers.

`shred`
:   overwrites a file to make its old content hard to recover.

`shuf`
:   prints its input lines in random order.

`sleep`
:   waits for a given time.

`sort`
:   sorts lines of text.

`split`
:   splits a file into pieces of a given size.

`stat`
:   prints the status of a file or file system.

`stdbuf`
:   runs a command with changed buffering of its standard streams.

`stty`
:   prints or changes the settings of the terminal.

`sum`
:   prints a checksum and the block count of files.

`sync`
:   writes cached data to storage.

`tac`
:   writes files with their lines in reverse order.

`tee`
:   copies standard input to standard output and to files.

`timeout`
:   runs a command with a time limit.

`touch`
:   changes the times of files, making them if they do not exist.

`tr`
:   translates or deletes characters.

`truncate`
:   shrinks or extends a file to a given size.

`tsort`
:   sorts items topologically (by the order pairs of them must have).

`tty`
:   prints the name of the terminal on standard input.

`uname`
:   prints information about the system and kernel.

`uniq`
:   reports or drops repeated adjacent lines.

`users`
:   prints the names of logged-in users.

`wc`
:   counts lines, words and bytes.

`who`
:   shows who is logged in.

`whoami`
:   prints the effective user name.

`yes`
:   prints a line again and again until stopped.

`libstdbuf.so`
:   the library that `stdbuf` preloads into the command to change its buffering.

### Differences from Linux From Scratch 13.1

- The i18n patch, `autoreconf -fv` and `automake -af` are left out: the patch is not needed (BASE.md), and without it
  nothing has to be regenerated.
- Added `--enable-install-program=hostname`: `hostname` comes from coreutils, since inetutils is not in the base
  (BASE.md).
- Added `--disable-nls`: translations are left out of the base (BASE.md).
- The tests (`make check-root`, the group `dummy`, `make check` as an ordinary user) are not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install`, and `mkdir -p $DEST/usr/sbin` is added because `$DEST` starts
  empty (see 8.1).
- The moving and editing of the manual page of `chroot` are left out: documentation is not part of the base
  (BASE.md).

## 8.44 diffutils-3.12 {#pkg-diffutils}

GNU diffutils compares files: `cmp` byte by byte, `diff` line by line, `diff3` three files at once, `sdiff` side by
side. `configure` scripts use `cmp` and `diff`, and ConfOS uses them to compare a rebuild with the first build
(BASE.md, reason P).

| | |
|---|---|
| Build time | 0.8 BU |
| Source | `diffutils-3.12.tar.xz`, 1.8 MiB, SHA-256 `7c8b7f9fc8609141fdea9cece85249d308624391ff61dedaf528fcb337727dfd` |
| Installed | 365 KiB in 4 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/diffutils.recipe`, release 0.84:

```
name: diffutils
version: 3.12
source: diffutils-3.12.tar.xz 7c8b7f9fc8609141fdea9cece85249d308624391ff61dedaf528fcb337727dfd
build:
./configure --prefix=/usr --disable-nls
make
make DESTDIR=$DEST install
```

### The commands explained

`--prefix=/usr`
:   install under `/usr`.

`--disable-nls`
:   no translated messages.

`make` compiles the programs; `make DESTDIR=$DEST install` installs them into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/diffutils.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/diffutils-3.12.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   cmp, diff, diff3, sdiff

Installed libraries
:   none

Installed folders
:   none new; the programs go into /usr/bin

Other files
:   none

#### Short descriptions

`cmp`
:   compares two files byte by byte and reports the first difference.

`diff`
:   shows the differences between two files or folders line by line.

`diff3`
:   compares three files line by line.

`sdiff`
:   shows two files side by side and merges them interactively.

### Differences from Linux From Scratch 13.1

- Added `--disable-nls`: translations are left out of the base (BASE.md).
- The test suite (`make check`) is not run (section 4.5).
- `make install` becomes `make DESTDIR=$DEST install` (see 8.1).

## 8.45 findutils-4.11.0 {#pkg-findutils}

Findutils holds `find`, which walks a folder tree and picks out files by name, type, age, size and other tests,
and `xargs`, which turns items read from its input into the arguments of a command. It also has `locate` and
`updatedb`, which search and write a database of file names. ConfOS needs the package to build its own packages:
recipes and the build scripts of many packages call `find` and `xargs` (reason P in `BASE.md`).

| | |
|---|---|
| Build time | 0.9 BU |
| Source | `findutils-4.11.0.tar.xz`, 2.3 MiB, SHA-256 `bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd` |
| Installed | 493 KiB in 5 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/findutils.recipe`, release 0.84:

```
name: findutils
version: 4.11.0
source: findutils-4.11.0.tar.xz bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd
build:
./configure --prefix=/usr --localstatedir=/var/lib/locate --disable-nls
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure` examines the system and writes the Makefiles of the package.

`--prefix=/usr`
:   install everything below `/usr`.

`--localstatedir=/var/lib/locate`
:   the folder for data that changes while the system runs; for findutils it is the folder of the database
    `locatedb` that `updatedb` writes and `locate` reads (`locate/Makefile.am`). `make install` creates the folder
    empty, and confpkg drops empty folders (see 8.1), so the package does not contain it.

`--disable-nls`
:   build without translated messages (Native Language Support). Every package that has this option is built
    with it: translations and gettext are not in the base (`BASE.md`).

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into the empty folder `$DEST`
instead of the root; confpkg makes the package from that folder (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/findutils.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/findutils-4.11.0.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   find, locate, updatedb, xargs

Installed libraries
:   none

Installed folders
:   none of its own: files under `/usr/bin` and `/usr/libexec`

Other files
:   `/usr/libexec/frcode`, a helper program of `updatedb`

#### Short descriptions

`find`
:   searches a folder tree for files that pass the given tests and can run an action on each of them.

`locate`
:   prints the names in a file-name database that match a pattern.

`updatedb`
:   a shell script that scans the file system and writes the database that `locate` reads.

`xargs`
:   reads items from standard input and runs a command with them as arguments.

`frcode`
:   compresses a sorted list of file names by storing only what differs from the previous name; `updatedb` uses
    it.

### Differences from Linux From Scratch 13.1

- `--disable-nls` is added: no translations; gettext is not in the base (`BASE.md`, packages left out).
- The test suite (`make check`, run as the user `tester`) is not run: the book runs no test suite of a package
  (see 4.5).

## 8.46 gzip-1.14 {#pkg-gzip}

Gzip compresses and decompresses files in the gzip format. Beside the program `gzip` it installs small shell
scripts that work on compressed files directly: show them, compare them, search them. ConfOS needs it to build its
own packages: the sources that end in `.tar.gz` are unpacked with it (reason P in `BASE.md`).

| | |
|---|---|
| Build time | 0.3 BU |
| Source | `gzip-1.14.tar.xz`, 865 KiB, SHA-256 `01a7b881bd220bfdf615f97b8718f80bdfd3f6add385b993dcf6efd14e8c0ac6` |
| Installed | 148 KiB in 12 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/gzip.recipe`, release 0.84:

```
name: gzip
version: 1.14
source: gzip-1.14.tar.xz 01a7b881bd220bfdf615f97b8718f80bdfd3f6add385b993dcf6efd14e8c0ac6
build:
./configure --prefix=/usr
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

The configure script of gzip has no option for translations, so the recipe has no `--disable-nls`.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/gzip.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/gzip-1.14.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   gunzip, gzexe, gzip, uncompress (a hard link to `gunzip`), zcat, zcmp, zdiff, zegrep, zfgrep, zforce,
    zgrep, zmore, znew

Installed libraries
:   none

Installed folders
:   none of its own: files under `/usr/bin`

Other files
:   none. `zless` is not installed: the configure script installs it only when it finds the program `less`
    (`configure.ac`), which is not in the base.

#### Short descriptions

`gunzip`, `uncompress`
:   decompress the files named on the command line.

`gzexe`
:   compresses a program file so that it unpacks itself each time it is run.

`gzip`
:   compresses or decompresses files in the gzip format.

`zcat`
:   writes the decompressed content of files to standard output.

`zcmp`
:   compares compressed files byte by byte, as `cmp` does.

`zdiff`
:   compares compressed files line by line, as `diff` does.

`zegrep`, `zfgrep`
:   run `zgrep` with extended regular expressions or with fixed strings.

`zforce`
:   renames gzip files that lack the `.gz` ending so that they have it.

`zgrep`
:   searches files that may be compressed for a regular expression.

`zmore`
:   shows compressed text one screen at a time.

`znew`
:   recompresses `.Z` files (the old `compress` format) as `.gz` files.

### Differences from Linux From Scratch 13.1

- The test suite (`make check`) is not run: the book runs no test suite of a package (see 4.5).
- Otherwise none: the commands are those of the book.

## 8.47 make-4.4.1 {#pkg-make}

GNU make reads a makefile, finds which targets are older than the files they are made from, and runs the commands
that bring them up to date. ConfOS needs it to build its own packages, since almost every recipe runs it, and the
checks use it as the recipe runner (reasons P and C in `BASE.md`). A makefile is a program: its rules are shell
commands. So the source is changed first, so that make refuses a makefile that the declaration does not record.

| | |
|---|---|
| Build time | 0.2 BU |
| Source | `make-4.4.1.tar.gz`, 2.2 MiB, SHA-256 `dd16fb1d67bfab79a72f5e8390735c49e3e8e70b4945a15ab1f81ddb78658fb3`; `files/guards` (a folder of the ConfOS tree), 25 KiB, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131` |
| Installed | 297 KiB in 2 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/make.recipe`, release 0.84:

```
name: make
version: 4.4.1
source: make-4.4.1.tar.gz dd16fb1d67bfab79a72f5e8390735c49e3e8e70b4945a15ab1f81ddb78658fb3
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
build:
python3 $SOURCES/guards/guard.py make .
./configure --prefix=/usr --disable-nls
make
make DESTDIR=$DEST install
```

### The commands explained

`python3 $SOURCES/guards/guard.py make .` puts the ConfOS code check into the source (`files/guards/guard.py`,
part `make`). It copies `confos-code.h` and `make-code-policy.h` into `src/` and includes the second in `main.c`
and `read.c`. Then:

- in `read.c`, right after make opens a makefile, the open descriptor is checked. This covers every makefile
  make reads: one named with `-f FILE`, the `Makefile` of the current folder, a file named by an `include`
  line, and files named in the variable `MAKEFILES`. A regular file that lies on a `noexec` mount is refused
  ("saved code input: Permission denied") unless make runs unconfined; terminals and pipes stay allowed;
- in `main.c`, a makefile read from standard input (`-f -`) is no longer copied into a temporary file with a
  name. Standard input is checked first; then its bytes go into an anonymous memory file, which is sealed so
  that it cannot be written, grown or shrunk. Such a sealed memory file passes the check, and nothing can
  replace it under its name.

This closes the way of running code through a saved makefile outside the files of the image and the opened
folders (`EXECUTORS.md`, row make, mechanism G). See the Law, chapter 9.

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`--disable-nls`
:   build without translated messages; gettext is not in the base (`BASE.md`).

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/make.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/make-4.4.1.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   make

Installed libraries
:   none

Installed folders
:   none of its own: files under `/usr/bin` and `/usr/include`

Other files
:   the header `gnumake.h`

#### Short descriptions

`make`
:   runs the commands of a makefile to bring its targets up to date.

`gnumake.h`
:   the interface for objects that extend make at run time through its `load` directive.

### Differences from Linux From Scratch 13.1

- The guard is applied before `configure`: a makefile that is not recorded is refused (`EXECUTORS.md`, row make).
- `--disable-nls` is added: gettext is not in the base (`BASE.md`).
- The test suite (`make check`, run as the user `tester`) is not run (see 4.5).

## 8.48 patch-2.8.1 {#pkg-patch}

Patch reads a list of differences (a patch file, as `diff` writes it) and applies it to the original files. ConfOS
needs it to build its own packages: in release 0.84 the recipes of glibc and python apply patches with it (reason
P in `BASE.md`).

| | |
|---|---|
| Build time | 0.4 BU |
| Source | `patch-2.8.1.tar.xz`, 918 KiB, SHA-256 `3240c7959c5347c8ed347e3c4201c0337bf4240d5cf09d68889e58eeaba30e17` |
| Installed | 193 KiB in 1 file |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/patch.recipe`, release 0.84:

```
name: patch
version: 2.8.1
source: patch-2.8.1.tar.xz 3240c7959c5347c8ed347e3c4201c0337bf4240d5cf09d68889e58eeaba30e17
build:
./configure --prefix=/usr
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`make` compiles the program. `make DESTDIR=$DEST install` copies it into `$DEST` (see 8.1).

The configure script of patch has no option for translations, so the recipe has no `--disable-nls`.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/patch.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/patch-2.8.1.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   patch

Installed libraries
:   none

Installed folders
:   none of its own: one file in `/usr/bin`

Other files
:   none

#### Short descriptions

`patch`
:   changes files as a patch file describes.

### Differences from Linux From Scratch 13.1

- The version is 2.8.1, not the 2.8 of Linux From Scratch 13.1: the version that fixes a fault named by a security
  advisory of 13.1 (section 1.2).
- The test suite (`make check`) is not run (see 4.5).
- Otherwise none: the commands are those of the book.

## 8.49 tar-1.35 {#pkg-tar}

GNU tar writes many files into one archive and takes them out again; it calls gzip, xz or bzip2 when the archive
is compressed. ConfOS needs it to build its own packages: every source tarball is unpacked with it (reason P in
`BASE.md`).

| | |
|---|---|
| Build time | 0.8 BU |
| Source | `tar-1.35.tar.xz`, 2.2 MiB, SHA-256 `4d62ff37342ec7aed748535323930c7cf94acf71c3591882b26a7ea50f3edc16` |
| Installed | 561 KiB in 2 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/tar.recipe`, release 0.84:

```
name: tar
version: 1.35
source: tar-1.35.tar.xz 4d62ff37342ec7aed748535323930c7cf94acf71c3591882b26a7ea50f3edc16
build:
FORCE_UNSAFE_CONFIGURE=1 ./configure --prefix=/usr --disable-nls
make
make DESTDIR=$DEST install
```

### The commands explained

`FORCE_UNSAFE_CONFIGURE=1`
:   sets this variable for the `configure` command only. One test of the configure script stops with an error
    when it runs as the superuser ("you should not run configure as root"), unless this variable is set. Stage 3
    runs as root inside the chroot (`scripts/stage3-packages.sh`).

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`--disable-nls`
:   build without translated messages; gettext is not in the base (`BASE.md`).

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/tar.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/tar-1.35.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   tar

Installed libraries
:   none

Installed folders
:   none of its own: files under `/usr/bin` and `/usr/libexec`

Other files
:   `/usr/libexec/rmt`

#### Short descriptions

`tar`
:   creates archives, lists them and extracts files from them.

`rmt`
:   the remote tape server: it lets `tar` on another computer read and write an archive device of this one.

### Differences from Linux From Scratch 13.1

- The patch `tar-1.35-acl_fix-1.patch` is not applied: it repairs the build against libacl, which is not in
  the base (`BASE.md`, packages left out).
- `--disable-nls` is added: gettext is not in the base (`BASE.md`).
- The test suite (`make check`) is not run (see 4.5).
- The HTML documentation (`make -C doc install-html`) is not installed: documentation is not part of the base
  (`BASE.md`), and confpkg drops `/usr/share/doc` (see 8.1).

## 8.50 procps-ng-4.0.7 {#pkg-procps-ng}

Procps-ng is a set of programs that read the process and memory information the kernel publishes in `/proc`:
`ps`, `top`, `free`, `vmstat`, `sysctl` and others, with the library `libproc2` they share. ConfOS needs it to
pass the checks: `ps` and `sysctl`, the kernel-parameter tool of the checks (reason C in `BASE.md`).

| | |
|---|---|
| Build time | 0.2 BU |
| Source | `procps-ng-4.0.7.tar.xz`, 1.5 MiB, SHA-256 `9d2021f47a4501c667862c9942a92d1953694b21d11bcd1702e83eb594e3d67d`; `files/guards` (a folder of the ConfOS tree), 25 KiB, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131` |
| Installed | 1.2 MiB in 27 files |
| Needs at build time | `ncurses` |
| Build folder | not measured |

### The recipe

`recipes/procps-ng.recipe`, release 0.84:

```
name: procps-ng
version: 4.0.7
source: procps-ng-4.0.7.tar.xz 9d2021f47a4501c667862c9942a92d1953694b21d11bcd1702e83eb594e3d67d
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: ncurses
build:
python3 $SOURCES/guards/guard.py procps-ng .
./configure --prefix=/usr --disable-static --disable-kill --enable-watch8bit --disable-nls \
            --without-systemd
make
make DESTDIR=$DEST install
```

### The commands explained

`python3 $SOURCES/guards/guard.py procps-ng .` puts the ConfOS code check into `top` (`files/guards/guard.py`,
part `procps-ng`): it copies `confos-code.h` into `src/top/` and changes `top.c`. A `toprc` file, the saved
settings of `top`, may have an Inspect section whose `pipe` entries are commands that `top` runs through
`popen`. When `top` reads such an entry, it now checks the descriptor of the `toprc`: if the file is not
recorded (a regular file on a `noexec` mount, read by a confined program), the entry is skipped and `top` marks
the file as read with problems (it asks before it writes the file again). The other settings of the file are
kept. This closes the way of running a command from a saved `toprc` (`EXECUTORS.md`, row top). See the Law,
chapter 9.

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`--disable-static`
:   build `libproc2` only as a shared library, without the static archive `libproc2.a`.

`--disable-kill`
:   do not build `kill`; the `kill` of ConfOS comes from util-linux (8.51).

`--enable-watch8bit`
:   make `watch` show 8-bit characters correctly; this needs the wide-character ncurses library.

`--disable-nls`
:   build without translated messages; gettext is not in the base (`BASE.md`).

`--without-systemd`
:   build without systemd support, which needs the library of systemd; systemd is not in the base (`BASE.md`).

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/procps-ng.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/procps-ng-4.0.7.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   free, hugetop, pgrep, pidof, pidwait, pkill, pmap, ps, pwdx, slabtop, sysctl, tload, top, uptime, vmstat, w,
    watch

Installed libraries
:   `libproc2.so.1.0.2`, with the links `libproc2.so` and `libproc2.so.1`

Installed folders
:   `/usr/include/libproc2`

Other files
:   8 headers in `/usr/include/libproc2`, `/usr/lib/pkgconfig/libproc2.pc`. `pgrep`, `pidwait` and `pkill`
    are three copies of the same file.

#### Short descriptions

`free`
:   shows the amount of free and used memory and swap.

`hugetop`
:   shows how processes use huge pages.

`pgrep`
:   prints the process numbers of the processes that match a name and other attributes.

`pidof`
:   prints the process numbers of a running program.

`pidwait`
:   waits until the matching processes have ended.

`pkill`
:   sends a signal to the matching processes.

`pmap`
:   shows the memory map of a process.

`ps`
:   prints a snapshot of the current processes.

`pwdx`
:   prints the current working folder of a process.

`slabtop`
:   shows the slab caches of the kernel, refreshed in real time.

`sysctl`
:   reads and sets kernel parameters at run time.

`tload`
:   draws the system load average as a graph on the terminal.

`top`
:   a full-screen list of the processes, refreshed continuously.

`uptime`
:   shows how long the system has been running, the number of users and the load average.

`vmstat`
:   reports virtual memory, process, I/O and CPU statistics.

`w`
:   shows who is logged in and what they are running.

`watch`
:   runs a command again and again and shows its output full screen.

`libproc2`
:   the library through which these programs read process and system information from `/proc`.

### Differences from Linux From Scratch 13.1

- The guard is applied before `configure`: `pipe` entries of a `toprc` that is not recorded are dropped
  (`EXECUTORS.md`, row top).
- `--with-systemd` is replaced by `--without-systemd`: systemd support needs libsystemd, and systemd is not in
  the base (`BASE.md`, release 0.80 table).
- `--docdir=/usr/share/doc/procps-ng-4.0.7` is dropped: confpkg removes documentation from every package
  (see 8.1).
- `--disable-nls` is added: gettext is not in the base (`BASE.md`).
- The test suite (`make check`, run as the user `tester`) is not run (see 4.5).

## 8.51 util-linux-2.42.4 {#pkg-util-linux}

Util-linux is a large collection of system programs: mounting, disks and partitions, the login prompt, swap,
terminals, processes and namespaces, and the libraries `libblkid`, `libfdisk`, `libmount`, `libsmartcols` and
`libuuid` that other packages use. ConfOS needs it for all four reasons (`BASE.md`): `mount` and `agetty` (the
login prompt) to boot, `sfdisk` and the mounting tools to make and apply the system, the libraries to build
other packages, and `mount` and `kill` for the checks.

| | |
|---|---|
| Build time | 0.6 BU |
| Source | `util-linux-2.42.4.tar.xz`, 10.2 MiB, SHA-256 `fbd62a100ab7bb8746ba0661255c3c48185b1e9021507c624da01fbc696330ec` |
| Installed | 11.2 MiB in 242 files |
| Needs at build time | `ncurses`, `zlib` |
| Build folder | not measured |

### The recipe

`recipes/util-linux.recipe`, release 0.84:

```
name: util-linux
version: 2.42.4
source: util-linux-2.42.4.tar.xz fbd62a100ab7bb8746ba0661255c3c48185b1e9021507c624da01fbc696330ec
needs: ncurses zlib
build:
./configure --bindir=/usr/bin --libdir=/usr/lib --runstatedir=/run --sbindir=/usr/sbin \
            --disable-chfn-chsh --disable-login --disable-nologin --disable-su --disable-setpriv \
            --disable-runuser --disable-pylibmount --disable-liblastlog2 --disable-static \
            --without-python --without-systemd --without-systemdsystemunitdir --disable-nls \
            --disable-makeinstall-chown ADJTIME_PATH=/var/lib/hwclock/adjtime
make
make DESTDIR=$DEST install
# scriptlive types a saved session log into a new shell through a terminal: a saved file run as
# commands that the shell cannot tell from typing; it is not needed by any reason of rule 2
rm -f $DEST/usr/bin/scriptlive
```

### The commands explained

`./configure` examines the system and writes the Makefiles. Its default prefix is `/usr` (`configure.ac`), so
the recipe names only the folders that differ.

`--bindir=/usr/bin`, `--sbindir=/usr/sbin`, `--libdir=/usr/lib`
:   the folders for user programs, for system programs and for libraries.

`--runstatedir=/run`
:   the folder for data that lasts only until the next boot, such as the folder of `uuidd` (`libuuid/src/uuidd.h`).

`--disable-chfn-chsh`, `--disable-login`, `--disable-nologin`, `--disable-su`
:   do not build `chfn` and `chsh`, `login`, `nologin`, `su`. In ConfOS these programs come from shadow (8.24),
    whose package already owns them.

`--disable-setpriv`, `--disable-runuser`
:   do not build `setpriv` (runs a program with other privilege settings) and `runuser` (runs a command as
    another user).

`--disable-pylibmount`, `--without-python`
:   do not build the Python module of `libmount` nor any other Python binding.

`--disable-liblastlog2`
:   do not build `liblastlog2` and the `lastlog2` programs; they need the sqlite3 library (`configure.ac`),
    which is not in the base (`BASE.md`).

`--disable-static`
:   build the libraries only as shared libraries.

`--without-systemd`, `--without-systemdsystemunitdir`
:   build without systemd support and install no systemd unit files; systemd is not in the base (`BASE.md`).

`--disable-nls`
:   build without translated messages; gettext is not in the base (`BASE.md`).

`--disable-makeinstall-chown`
:   `make install` does not run `chown root:root` on `mount` and `umount` (`sys-utils/Makemodule.am`). The
    set-user-ID bit is still set: in the passport both have mode `4755`.

`ADJTIME_PATH=/var/lib/hwclock/adjtime`
:   the file in which `hwclock` keeps the drift of the hardware clock; the default is `/etc/adjtime`.

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

`rm -f $DEST/usr/bin/scriptlive` removes `scriptlive`. The comment in the recipe gives the reason: it types a
saved session log into a new shell through a terminal, so a saved file runs as commands that the shell cannot
tell from typing, and no reason of rule 2 needs it. `EXECUTORS.md` lists it as the one program that left the
base because it cannot be closed. See the Law, chapter 9.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/util-linux.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/util-linux-2.42.4.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   addpart, agetty, bits, blkdiscard, blkid, blkpr, blkzone, blockdev, cal, cfdisk, chcpu, chmem, choom, chrt,
    col, colcrt, colrm, column, copyfilerange, coresched, ctrlaltdel, delpart, dmesg, eject, enosys, exch,
    fadvise, fallocate, fdisk, fincore, findfs, findmnt, flock, fsck, fsck.cramfs, fsck.minix, fsfreeze, fstrim,
    getino, getopt, hardlink, hexdump, hwclock, i386, ionice, ipcmk, ipcrm, ipcs, irqtop, isosize, kill, last,
    lastb, ldattach, linux32, linux64, logger, look, losetup, lsblk, lsclocks, lscpu, lsfd, lsipc, lsirq,
    lslocks, lslogins, lsmem, lsns, mcookie, mesg, mkfs, mkfs.bfs, mkfs.cramfs, mkfs.minix, mkswap, more, mount,
    mountpoint, namei, nsenter, partx, pipesz, pivot_root, prlimit, readprofile, rename, renice, resizepart, rev,
    rfkill, rtcwake, script, scriptreplay, setarch, setpgid, setsid, setterm, sfdisk, sulogin, swaplabel,
    swapoff, swapon, switch_root, taskset, uclampset, ul, umount, uname26, unshare, utmpdump, uuidd, uuidgen,
    uuidparse, waitpid, wall, wdctl, whereis, wipefs, x86_64, zramctl

Installed libraries
:   `libblkid.so.1.1.0`, `libfdisk.so.1.1.0`, `libmount.so.1.1.0`, `libsmartcols.so.1.1.0`, `libuuid.so.1.3.0`,
    each with its links `.so` and `.so.1`

Installed folders
:   `/usr/include/blkid`, `/usr/include/libfdisk`, `/usr/include/libmount`, `/usr/include/libsmartcols`,
    `/usr/include/uuid`, `/usr/share/bash-completion/completions`

Other files
:   5 headers, 5 files in `/usr/lib/pkgconfig`, 112 command-line completion files for bash (and one link)

#### Short descriptions

`addpart`, `delpart`, `resizepart`
:   tell the kernel that a partition exists, is gone, or has a new size.

`agetty`
:   opens a terminal, shows the login prompt and starts `login`.

`bits`
:   converts bit masks and lists of numbers into each other.

`blkdiscard`
:   discards sectors of a device.

`blkid`
:   prints the type, label and UUID of block devices.

`blkpr`
:   runs a persistent-reservation command on a device.

`blkzone`
:   runs zone commands on a zoned block device.

`blockdev`
:   calls block device ioctls from the command line.

`cal`
:   shows a calendar.

`cfdisk`
:   edits a partition table in a full-screen interface.

`chcpu`
:   enables, disables or configures CPUs.

`chmem`
:   sets memory blocks online or offline.

`choom`
:   shows or changes the score the out-of-memory killer gives a process.

`chrt`
:   shows or changes the real-time scheduling attributes of a process.

`col`
:   filters reverse line feeds out of its input.

`colcrt`
:   prepares `nroff` output for a terminal.

`colrm`
:   removes columns from lines of text.

`column`
:   arranges its input in columns or in a table.

`copyfilerange`
:   copies ranges of bytes from one file to another inside the kernel.

`coresched`
:   manages core scheduling cookies of tasks.

`ctrlaltdel`
:   sets what the Ctrl-Alt-Del key combination does.

`dmesg`
:   prints or controls the kernel message buffer.

`eject`
:   ejects removable media.

`enosys`
:   runs a program with chosen system calls failing with `ENOSYS`.

`exch`
:   exchanges two paths atomically.

`fadvise`
:   gives the kernel advice about the use of a file (`posix_fadvise`).

`fallocate`
:   reserves or frees space for a file.

`fdisk`
:   edits a partition table with a dialog of commands.

`fincore`
:   counts the pages of a file that are in memory.

`findfs`
:   finds a file system by label or UUID.

`findmnt`
:   lists mounted file systems or finds one.

`flock`
:   takes a file lock around a command, for shell scripts.

`fsck`
:   checks and repairs file systems by calling the checker of each type (such as `fsck.ext4` from e2fsprogs).

`fsck.cramfs`, `fsck.minix`
:   check a cramfs or a Minix file system.

`fsfreeze`
:   suspends and resumes access to a mounted file system.

`fstrim`
:   discards the unused blocks of a mounted file system.

`getino`
:   prints the inode number of a file descriptor or a namespace of a process.

`getopt`
:   parses command options for shell scripts.

`hardlink`
:   replaces identical copies of files with hard links.

`hexdump`
:   shows the content of files in hexadecimal, decimal, octal or ASCII.

`hwclock`
:   reads and sets the hardware clock.

`i386`, `linux32`, `linux64`, `uname26`, `x86_64`
:   links to `setarch`, which acts according to the name.

`ionice`
:   shows or sets the I/O scheduling class and priority of a process.

`ipcmk`, `ipcrm`, `ipcs`
:   create, remove and list System V shared memory, message queues and semaphores.

`irqtop`, `lsirq`
:   show the interrupt counters of the kernel, refreshed or once.

`isosize`
:   prints the length of an ISO 9660 file system.

`kill`
:   sends a signal to processes.

`last`, `lastb`
:   list the last logins, or the failed ones, from the login records.

`ldattach`
:   tells the kernel which protocol (line discipline) a serial port speaks.

`logger`
:   writes a message to the system log.

`look`
:   prints the lines of a sorted file that begin with a given string.

`losetup`
:   sets up and controls loop devices.

`lsblk`
:   lists block devices.

`lsclocks`
:   shows the clocks of the system.

`lscpu`
:   shows the architecture of the CPUs.

`lsfd`
:   lists open file descriptors.

`lsipc`
:   shows the System V IPC facilities in use.

`lslocks`
:   lists the file locks held in the system.

`lslogins`
:   shows information about the accounts of the system.

`lsmem`
:   lists the ranges of memory and whether they are online.

`lsns`
:   lists namespaces.

`mcookie`
:   prints a random 128-bit number in hexadecimal.

`mesg`
:   allows or forbids messages from other users to the terminal.

`mkfs`
:   makes a file system by calling the program of the given type.

`mkfs.bfs`, `mkfs.cramfs`, `mkfs.minix`
:   make an SCO bfs, a cramfs or a Minix file system.

`mkswap`
:   sets up a swap area.

`more`
:   shows a file one screen at a time.

`mount`, `umount`
:   attach a file system to the folder tree and detach it.

`mountpoint`
:   tells whether a folder or file is a mount point.

`namei`
:   follows a path name and shows each step.

`nsenter`
:   runs a program in the namespaces of another process.

`partx`
:   tells the kernel which partitions a disk has.

`pipesz`
:   shows or sets the buffer size of pipes.

`pivot_root`
:   changes the root file system of the calling process.

`prlimit`
:   shows and sets the resource limits of a process.

`readprofile`
:   reads the kernel profiling information.

`rename`
:   renames files by replacing a string in their names.

`renice`
:   changes the priority of running processes.

`rev`
:   reverses the characters of each line.

`rfkill`
:   enables and disables wireless devices.

`rtcwake`
:   puts the system into a sleep state until a given time.

`script`
:   records a terminal session into a file.

`scriptreplay`
:   plays back a recorded session on the terminal, with its timing.

`setarch`
:   runs a program with another reported architecture or personality flags.

`setpgid`
:   runs a program in a new process group.

`setsid`
:   runs a program in a new session.

`setterm`
:   sets terminal attributes.

`sfdisk`
:   reads and writes partition tables from a script; ConfOS makes the partitions of its disk with it.

`sulogin`
:   the login for single-user mode.

`swaplabel`
:   prints or changes the label or UUID of a swap area.

`swapon`, `swapoff`
:   enable and disable swap areas.

`switch_root`
:   switches to another file system as the root of the mount tree.

`taskset`
:   shows or sets the CPU affinity of a process.

`uclampset`
:   reads or changes the limits the scheduler puts on how much processor capacity a process is assumed to need.

`ul`
:   translates underlining for the terminal.

`unshare`
:   runs a program in new namespaces.

`utmpdump`
:   dumps login record files in a readable form.

`uuidd`
:   a daemon that generates UUIDs.

`uuidgen`
:   prints a new UUID.

`uuidparse`
:   parses UUIDs and shows what they contain.

`waitpid`
:   waits for any processes to end.

`wall`
:   writes a message to all terminals.

`wdctl`
:   shows the state of a hardware watchdog.

`whereis`
:   finds the program, source and manual files of a command.

`wipefs`
:   removes file system and partition table signatures from a device.

`zramctl`
:   sets up and controls zram (compressed memory) devices.

`libblkid`
:   identifies block devices and the file systems on them.

`libfdisk`
:   reads and writes partition tables.

`libmount`
:   parses mount tables and mounts file systems.

`libsmartcols`
:   prints tables and trees on the terminal.

`libuuid`
:   generates and parses UUIDs.

### Differences from Linux From Scratch 13.1

- The version is 2.42.4, not the 2.42.2 of Linux From Scratch 13.1: the version that fixes the faults named by a
  security advisory of 13.1 (section 1.2).
- `--without-systemd --without-systemdsystemunitdir` are added: systemd support needs libsystemd, and ConfOS has
  no units (`BASE.md`, release 0.80 table).
- `--disable-nls` is added: gettext is not in the base (`BASE.md`).
- `--disable-makeinstall-chown` is added: reason not recorded.
- `--docdir=/usr/share/doc/util-linux-2.42.4` is dropped: confpkg removes documentation (see 8.1).
- The tests (`tests/run.sh`, and `make -k check` as the user `tester` after `touch /etc/fstab`) are not run
  (see 4.5).
- `scriptlive` is removed after the installation: the reason is in the recipe and in `EXECUTORS.md` (see above).

## 8.52 e2fsprogs-1.47.4 {#pkg-e2fsprogs}

E2fsprogs holds the programs for the ext2, ext3 and ext4 file systems: `mke2fs` makes one, `e2fsck` checks and
repairs it, `tune2fs`, `resize2fs` and `debugfs` change or inspect it. ConfOS needs it to boot and to apply the
declaration: `mke2fs -d` makes the system and the data partitions from a folder, and `e2fsck` checks them
(reasons B and A in `BASE.md`).

| | |
|---|---|
| Build time | 0.3 BU |
| Source | `e2fsprogs-1.47.4.tar.gz`, 9.6 MiB, SHA-256 `2cec05f39c20ee621f14926195664e66e6017190ac8e4bbdb16d86082e43c5da`; `files/guards` (a folder of the ConfOS tree), 25 KiB, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131` |
| Installed | 2.2 MiB in 51 files |
| Needs at build time | `util-linux` |
| Build folder | not measured |

### The recipe

`recipes/e2fsprogs.recipe`, release 0.84:

```
name: e2fsprogs
version: 1.47.4
source: e2fsprogs-1.47.4.tar.gz 2cec05f39c20ee621f14926195664e66e6017190ac8e4bbdb16d86082e43c5da
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: util-linux
build:
python3 $SOURCES/guards/guard.py e2fsprogs .
mkdir -v build
cd build
../configure --prefix=/usr --sysconfdir=/etc --enable-elf-shlibs --disable-libblkid --disable-libuuid \
             --disable-uuidd --disable-fsck --disable-nls
make
make DESTDIR=$DEST install
rm -fv $DEST/usr/lib/{libcom_err,libe2p,libext2fs,libss}.a
sed 's/metadata_csum_seed,//' -i $DEST/etc/mke2fs.conf
```

### The commands explained

`python3 $SOURCES/guards/guard.py e2fsprogs .` puts the ConfOS code check into `debugfs`
(`files/guards/guard.py`, part `e2fsprogs`): it copies `confos-code.h` into `debugfs/` and changes `debugfs.c`.
`debugfs` reads commands from a command file (`-f FILE`, or `-f -` for standard input) or interactively from
standard input, and a command line that begins with `!` is passed to the shell. After the change, the command
file is checked once it is open, and standard input is checked before the interactive loop starts; a file that
is not recorded (a regular file on a `noexec` mount, read by a confined program) makes `debugfs` stop with exit
status 1. This closes the way of running saved commands through `debugfs` (`EXECUTORS.md`, row debugfs). See the
Law, chapter 9.

`mkdir -v build` and `cd build` make a separate build folder and enter it; the instructions of the package
(`INSTALL`) build this way.

`../configure` examines the system and writes the Makefiles into the build folder.

`--prefix=/usr`
:   install everything below `/usr`.

`--sysconfdir=/etc`
:   the configuration files `mke2fs.conf` and `e2scrub.conf` go into `/etc`.

`--enable-elf-shlibs`
:   build the libraries of the package as shared ELF libraries.

`--disable-libblkid`, `--disable-libuuid`
:   do not build the package's own copies of `libblkid` and `libuuid`; use those of util-linux (8.51), which
    is why util-linux is needed at build time.

`--disable-uuidd`
:   do not build the UUID daemon; util-linux has one.

`--disable-fsck`
:   do not build the `fsck` front end; util-linux has one.

`--disable-nls`
:   build without translated messages; gettext is not in the base (`BASE.md`).

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

`rm -fv $DEST/usr/lib/{libcom_err,libe2p,libext2fs,libss}.a` removes the static archives of the four libraries,
which the package builds beside the shared ones. The reason is not recorded.

`sed 's/metadata_csum_seed,//' -i $DEST/etc/mke2fs.conf` takes the feature `metadata_csum_seed` out of the
default feature list for ext4 in `mke2fs.conf`, so new ext4 file systems are made without it. With the feature,
the seed of the metadata checksums is stored in the superblock, so that the UUID of a mounted file system can be
changed (`misc/ext4.5.in`). The reason for removing it is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/e2fsprogs.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/e2fsprogs-1.47.4.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   badblocks, chattr, compile_et, debugfs, dumpe2fs, e2freefrag, e2fsck, e2image, e2label, e2mmpstatus,
    e2scrub, e2scrub_all, e2undo, e4crypt, e4defrag, filefrag, fsck.ext2, fsck.ext3, fsck.ext4, logsave, lsattr,
    mk_cmds, mke2fs, mkfs.ext2, mkfs.ext3, mkfs.ext4, mklost+found, resize2fs, tune2fs. `e2mmpstatus` is a hard
    link to `dumpe2fs`, `fsck.ext2`/`3`/`4` to `e2fsck`, `mkfs.ext2`/`3`/`4` to `mke2fs`, `tune2fs` to `e2label`.

Installed libraries
:   `libcom_err.so.2.1`, `libe2p.so.2.3`, `libext2fs.so.2.4`, `libss.so.2.0`, each with its links `.so` and
    `.so.2`

Installed folders
:   `/usr/include/e2p`, `/usr/include/et`, `/usr/include/ext2fs`, `/usr/include/ss`, `/usr/share/et`,
    `/usr/share/ss`

Other files
:   `/etc/mke2fs.conf`, `/etc/e2scrub.conf`; 15 headers and 4 files in `/usr/lib/pkgconfig`; the awk and sed
    scripts of `compile_et` and `mk_cmds` in `/usr/share/et` and `/usr/share/ss`; `/usr/lib/e2initrd_helper`

#### Short descriptions

`badblocks`
:   searches a device for bad blocks.

`chattr`, `lsattr`
:   change and list the attributes of files on an ext2/3/4 file system.

`compile_et`
:   turns an error table into C source for the `com_err` library.

`debugfs`
:   an interactive debugger of ext2/3/4 file systems.

`dumpe2fs`
:   prints the superblock and block group information of a file system.

`e2freefrag`
:   reports how fragmented the free space is.

`e2fsck`, `fsck.ext2`, `fsck.ext3`, `fsck.ext4`
:   check and repair an ext2/3/4 file system.

`e2image`
:   saves the metadata of a file system to a file.

`e2label`
:   shows or changes the label of a file system.

`e2mmpstatus`
:   checks the multiple-mount protection status of an ext4 file system.

`e2scrub`, `e2scrub_all`
:   check one mounted ext file system, or all of them, for errors.

`e2undo`
:   replays an undo log on a file system.

`e4crypt`
:   manages the encryption of ext4.

`e4defrag`
:   defragments an ext4 file system while it is mounted.

`filefrag`
:   reports how fragmented a file is.

`logsave`
:   runs a command and writes what it prints into a log file as well.

`mk_cmds`
:   turns a command table into C source for the `ss` library.

`mke2fs`, `mkfs.ext2`, `mkfs.ext3`, `mkfs.ext4`
:   make an ext2/3/4 file system, optionally filled from a folder (`-d`).

`mklost+found`
:   makes the `lost+found` folder of a mounted file system.

`resize2fs`
:   enlarges or shrinks an ext2/3/4 file system.

`tune2fs`
:   changes the adjustable parameters of an ext2/3/4 file system.

`e2initrd_helper`
:   a helper that reads the file system table for an initial RAM disk.

`libcom_err`
:   the common library for error tables and messages.

`libe2p`
:   prints and parses file system features and file attributes.

`libext2fs`
:   reads and writes ext2/3/4 file systems from user programs.

`libss`
:   the command-line subsystem library that `debugfs` uses.

### Differences from Linux From Scratch 13.1

- The guard is applied before the build: command files and standard input of `debugfs` that are not recorded
  are refused (`EXECUTORS.md`, row debugfs).
- `--disable-nls` is added: gettext is not in the base (`BASE.md`).
- The test suite (`make check`) is not run (see 4.5).
- The info pages (`gunzip`, `makeinfo`, `install-info`) are not installed: texinfo and the documentation are
  not in the base (`BASE.md`, packages left out).
- The removal of the static libraries and the change of `mke2fs.conf` are those of the book, applied to
  `$DEST` instead of the root.

## 8.53 libmnl-1.0.5 {#pkg-libmnl}

Libmnl is a small library for netlink, the message interface through which programs talk to the networking parts
of the kernel: it builds, sends, receives and parses netlink messages. ConfOS needs it to boot, as the library of
iproute2 and nftables (reason B in `BASE.md`).

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `libmnl-1.0.5.tar.bz2`, 307 KiB, SHA-256 `274b9b919ef3152bfb3da3a13c950dd60d6e2bcd54230ffeca298d03b40d0525` |
| Installed | 39 KiB in 3 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/libmnl.recipe`, release 0.84:

```
name: libmnl
version: 1.0.5
source: libmnl-1.0.5.tar.bz2 274b9b919ef3152bfb3da3a13c950dd60d6e2bcd54230ffeca298d03b40d0525
build:
./configure --prefix=/usr --disable-static
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`--disable-static`
:   build no static archive `libmnl.a`. The configure script of this version already builds none by default
    (`configure --help`: "build static libraries [default=no]"); the option states it.

`make` compiles the library. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/libmnl.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/libmnl-1.0.5.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   `libmnl.so.0.2.0`, with the links `libmnl.so` and `libmnl.so.0`

Installed folders
:   `/usr/include/libmnl`

Other files
:   the header `libmnl/libmnl.h`, `/usr/lib/pkgconfig/libmnl.pc`

#### Short descriptions

`libmnl`
:   helper functions to build, send, receive and parse netlink messages.

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1. It is one of the packages of the base that the book does not have; they keep
  their versions of ConfOS 0.70 (`BASE.md`).

## 8.54 iproute2-7.1.0 {#pkg-iproute2}

IPRoute2 holds the programs that configure networking through netlink: `ip` for addresses, links, routes and
namespaces, `ss` for sockets, `tc` for traffic control, `bridge` and others. ConfOS needs it to boot and to pass
the checks: at boot `rc.boot` brings the interfaces up and gives them the addresses and the gateway named in
`/etc/network.conf` with `ip`, and `ip` is the network tool of the checks (reasons B and C in `BASE.md`).

| | |
|---|---|
| Build time | 0.2 BU |
| Source | `iproute2-7.1.0.tar.xz`, 942 KiB, SHA-256 `fd9fa1b95809417157ca83dd72957e3261bdbce896353cb936f80af0b33a4b5c` |
| Installed | 4.1 MiB in 35 files |
| Needs at build time | `libmnl` |
| Build folder | not measured |

### The recipe

`recipes/iproute2.recipe`, release 0.84:

```
name: iproute2
version: 7.1.0
source: iproute2-7.1.0.tar.xz fd9fa1b95809417157ca83dd72957e3261bdbce896353cb936f80af0b33a4b5c
needs: libmnl
build:
sed -i /ARPD/d Makefile
make NETNS_RUN_DIR=/run/netns
make SBINDIR=/usr/sbin DESTDIR=$DEST install
```

### The commands explained

`sed -i /ARPD/d Makefile` deletes every line of the top `Makefile` that contains `ARPD`: the definition of the
folder of `arpd` (`/var/lib/arpd`) and the line that passes it to the compiler. `arpd` itself is built only when
the configure step of the package finds the Berkeley DB library (`misc/Makefile`), which is not in the base, so
no `arpd` is built here.

`make NETNS_RUN_DIR=/run/netns` compiles the package. The package has no autoconf `configure`; its `Makefile` runs
the package's own `configure` script on the first `make`.

`NETNS_RUN_DIR=/run/netns`
:   the folder where `ip netns` keeps named network namespaces; the default is `/var/run/netns`.

`make SBINDIR=/usr/sbin DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

`SBINDIR=/usr/sbin`
:   install the programs into `/usr/sbin`; the default is `/sbin`.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/iproute2.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/iproute2-7.1.0.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   bridge, ctstat, dcb, devlink, dpll, genl, ifstat, ip, lnstat, netshaper, nstat, rdma, routel, rtacct, rtmon,
    rtstat, ss, tc, tipc, vdpa

Installed libraries
:   none

Installed folders
:   `/usr/include/iproute2`, `/usr/lib/tc`, `/usr/share/iproute2`

Other files
:   the header `iproute2/bpf_elf.h`; four delay distribution tables of the network emulator (`/usr/lib/tc/*.dist`);
    nine tables of names in `/usr/share/iproute2` (routing tables, protocols, scopes, realms, groups and others);
    command-line completion files for bash for `devlink`, `dpll` and `tc`

#### Short descriptions

`bridge`
:   shows and changes bridge addresses and devices.

`ctstat`, `rtstat`
:   links to `lnstat`.

`dcb`
:   shows and changes Data Center Bridging settings of a network device.

`devlink`
:   configures devices and their ports through devlink.

`dpll`
:   manages digital phase-locked loop devices.

`genl`
:   a front end for generic netlink.

`ifstat`
:   shows statistics of network interfaces.

`ip`
:   shows and changes addresses, links, routes, rules, neighbours, tunnels and network namespaces.

`lnstat`
:   shows the network statistics of `/proc/net/stat` in one format.

`netshaper`
:   shows and changes the hardware shaping settings of a network device.

`nstat`, `rtacct`
:   show network counters, and route realm accounting.

`rdma`
:   configures RDMA devices.

`routel`
:   a Python script that lists routes in a readable form.

`rtmon`
:   listens to RTnetlink messages and records them.

`ss`
:   shows information about sockets.

`tc`
:   shows and changes traffic control: queues, classes, filters and actions.

`tipc`
:   configures TIPC.

`vdpa`
:   manages vDPA devices.

### Differences from Linux From Scratch 13.1

- `rm -fv man/man8/arpd.8` is left out, and the documents (`COPYING`, `README*`) are not installed: confpkg
  removes manual pages and `/usr/share/doc` from every package (see 8.1).
- Otherwise none: the commands are those of the book, with `DESTDIR=$DEST` (see 8.1).

## 8.55 libnftnl-1.3.2 {#pkg-libnftnl}

Libnftnl is the low-level library for nf_tables, the packet filter of the kernel: it turns tables, chains, rules,
sets and other objects into netlink messages and back. ConfOS needs it to pass the checks, as the library of
nftables (reason C in `BASE.md`).

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `libnftnl-1.3.2.tar.xz`, 341 KiB, SHA-256 `c97abc3409f8fa396b4462b2bb7f147a3a47a4ddc97cfa0b2f18890c9cfde8b0` |
| Installed | 304 KiB in 15 files |
| Needs at build time | `libmnl` |
| Build folder | not measured |

### The recipe

`recipes/libnftnl.recipe`, release 0.84:

```
name: libnftnl
version: 1.3.2
source: libnftnl-1.3.2.tar.xz c97abc3409f8fa396b4462b2bb7f147a3a47a4ddc97cfa0b2f18890c9cfde8b0
needs: libmnl
build:
./configure --prefix=/usr --disable-static
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`--disable-static`
:   build no static archive. The configure script already builds none by default (`configure --help`:
    "[default=no]"); the option states it.

`make` compiles the library. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/libnftnl.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/libnftnl-1.3.2.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   `libnftnl.so.11.8.0`, with the links `libnftnl.so` and `libnftnl.so.11`

Installed folders
:   `/usr/include/libnftnl`

Other files
:   13 headers in `/usr/include/libnftnl`, `/usr/lib/pkgconfig/libnftnl.pc`

#### Short descriptions

`libnftnl`
:   builds and parses the netlink messages of nf_tables objects (tables, chains, rules, sets, flow tables).

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1. It keeps its version of ConfOS 0.70 (`BASE.md`).

## 8.56 nftables-1.1.7 {#pkg-nftables}

Nftables is the user side of nf_tables: the program `nft` and the library `libnftables` read rules in their own
language and load them into the kernel. ConfOS needs it to pass the checks: it is the packet filter of the stand's
Law (`base-roots.txt`) and sets the firewall (reason C in `BASE.md`); `confos` loads the rules it renders from
the declaration with `nft -f` (`files/confos/confos`).

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `nftables-1.1.7.tar.xz`, 1.0 MiB, SHA-256 `a6fbf060d8d4fff001517a2b94f356bb4366bfbf0ba366366f9d27cc38caa58f` |
| Installed | 1.1 MiB in 19 files |
| Needs at build time | `libmnl`, `libnftnl`, `gmp`, `readline` |
| Build folder | not measured |

### The recipe

`recipes/nftables.recipe`, release 0.84:

```
name: nftables
version: 1.1.7
source: nftables-1.1.7.tar.xz a6fbf060d8d4fff001517a2b94f356bb4366bfbf0ba366366f9d27cc38caa58f
needs: libmnl libnftnl gmp readline
build:
./configure --prefix=/usr --sysconfdir=/etc --disable-static --disable-man-doc --with-cli=readline \
            --without-json --disable-python
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`--sysconfdir=/etc`
:   the configuration data go into `/etc`; the package installs `/etc/nftables/osf/pf.os`.

`--disable-static`
:   build no static archive of `libnftables`; the default is already "no" (`configure --help`).

`--disable-man-doc`
:   do not build the manual pages; building them needs `a2x` from asciidoc (`configure.ac`), which is not in the
    base.

`--with-cli=readline`
:   give `nft -i` (the interactive mode) line editing with readline; without the option the configure script
    looks for editline (`configure.ac`).

`--without-json`
:   build without JSON input and output; this is the default (`configure.ac`).

`--disable-python`
:   meaning not established: the configure script of 1.1.7 does not know this option, and the build log shows
    "configure: WARNING: unrecognized options: --disable-python". The Python binding of this version lies in
    `py/` with its own `setup.py` and is not built by `make`.

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/nftables.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/nftables-1.1.7.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   nft

Installed libraries
:   `libnftables.so.1.1.0`, with the links `libnftables.so` and `libnftables.so.1`

Installed folders
:   `/etc/nftables`, `/etc/nftables/osf`, `/usr/include/nftables`, `/usr/share/nftables`

Other files
:   `/etc/nftables/osf/pf.os` (operating system fingerprints for the `osf` match); 14 example rule sets in
    `/usr/share/nftables`; the header `nftables/libnftables.h`; `/usr/lib/pkgconfig/libnftables.pc`

#### Short descriptions

`nft`
:   lists, adds and removes tables, chains, rules and sets of the packet filter, from the command line, a rule
    file (`-f FILE`) or the interactive mode.

`libnftables`
:   the library behind `nft`: it parses the rule language and talks to the kernel.

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1. It keeps its version of ConfOS 0.70 (`BASE.md`).

## 8.57 dropbear-2026.94 {#pkg-dropbear}

Dropbear is a small SSH server and client. ConfOS needs it to boot and to pass the checks: it is the way into the
system for the checks and for a person (reasons B and C in `BASE.md`). At boot `rc.boot` makes a host key with
`dropbearkey` and starts `dropbear -s`, which accepts no password logins (`files/confos-boot/rc.boot`; the
manual of dropbear: "-s Disable password logins"). The source is changed so that keys come only from the
declaration.

| | |
|---|---|
| Build time | 0.2 BU |
| Source | `dropbear-2026.94.tar.bz2`, 2.3 MiB, SHA-256 `e098034a843699200c8c977a991fff73159735bf795d5f72ef672c41a6b1ae81`; `files/guards` (a folder of the ConfOS tree), 25 KiB, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131` |
| Installed | 853 KiB in 4 files |
| Needs at build time | `zlib`, `libxcrypt` |
| Build folder | not measured |

### The recipe

`recipes/dropbear.recipe`, release 0.84:

```
name: dropbear
version: 2026.94
source: dropbear-2026.94.tar.bz2 e098034a843699200c8c977a991fff73159735bf795d5f72ef672c41a6b1ae81
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: zlib libxcrypt
build:
python3 $SOURCES/guards/guard.py dropbear .
./configure --prefix=/usr --disable-pam --disable-lastlog --disable-utmp --disable-utmpx \
            --disable-wtmp --disable-wtmpx
make PROGRAMS="dropbear dbclient dropbearkey scp"
make PROGRAMS="dropbear dbclient dropbearkey scp" DESTDIR=$DEST install
```

### The commands explained

`python3 $SOURCES/guards/guard.py dropbear .` changes `src/svr-authpubkey.c` (`files/guards/guard.py`, part
`dropbear`). The function that names the file of authorized keys of an account no longer looks in the home
folder of the account (`~/.ssh`, or the folder given with `-D`); it always returns
`/etc/dropbear/authorized_keys/<account>`. `confos` writes that file from the `authorized-key` lines of the
declaration (`files/confos/confos`). An `authorized_keys` file can carry options that force a command for a key;
a key file written into a home folder is now ignored, so a session cannot add a way in or a forced command of
its own (`EXECUTORS.md`, row dropbear). See the Law, chapter 9.

`./configure` examines the system and writes the Makefile.

`--prefix=/usr`
:   install everything below `/usr`.

`--disable-pam`
:   build without PAM. Dropbear includes PAM only when asked with `--enable-pam` (`configure --help`), so the
    option states the default.

`--disable-lastlog`, `--disable-utmp`, `--disable-utmpx`, `--disable-wtmp`, `--disable-wtmpx`
:   do not write logins into the login record files `lastlog`, `utmp`, `utmpx`, `wtmp` and `wtmpx`, even when
    they are found.

`make PROGRAMS="dropbear dbclient dropbearkey scp"` compiles the programs named in `PROGRAMS`. Without it the
`Makefile` builds `dropbear dbclient dropbearkey dropbearconvert`; the recipe leaves out `dropbearconvert` and
adds `scp` (`INSTALL.md`: programs may be left out of the list).

`make PROGRAMS="dropbear dbclient dropbearkey scp" DESTDIR=$DEST install` installs the same programs into
`$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/dropbear.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/dropbear-2026.94.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   dbclient, dropbear, dropbearkey, scp

Installed libraries
:   none

Installed folders
:   none of its own: files under `/usr/bin` and `/usr/sbin`

Other files
:   none

#### Short descriptions

`dbclient`
:   the SSH client.

`dropbear`
:   the SSH server.

`dropbearkey`
:   generates host keys and user keys.

`scp`
:   copies files to and from another computer over SSH.

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1. It keeps its version of ConfOS 0.70 (`BASE.md`).

## 8.58 sudo-1.9.17p2 {#pkg-sudo}

Sudo runs a command as another account, usually the superuser, if the rules in `/etc/sudoers` allow it. ConfOS
needs it to pass the checks: the rights of the stand's Law rest on it (`base-roots.txt`), and the checks use it
for escalation (reason C in `BASE.md`). A command that sudo starts runs in the same confinement as every session,
and the rules come only from `/etc/sudoers` and from `file` lines of the declaration in `/etc/sudoers.d`
(`EXECUTORS.md`, row sudo; the Law, chapter 9).

| | |
|---|---|
| Build time | 0.5 BU |
| Source | `sudo-1.9.17p2.tar.gz`, 5.2 MiB, SHA-256 `4a38a1ab3adb1199257edc2a7c4a2bd714665eb605b04368843b06dada2cfcfb` |
| Installed | 2.1 MiB in 15 files |
| Needs at build time | `zlib` |
| Build folder | not measured |

### The recipe

`recipes/sudo.recipe`, release 0.84:

```
name: sudo
version: 1.9.17p2
source: sudo-1.9.17p2.tar.gz 4a38a1ab3adb1199257edc2a7c4a2bd714665eb605b04368843b06dada2cfcfb
needs: zlib
build:
./configure --prefix=/usr --libexecdir=/usr/lib --sysconfdir=/etc --without-pam --disable-nls \
            --with-secure-path --with-env-editor --without-sendmail --disable-log-server \
            --disable-log-client --with-rundir=/run/sudo --with-vardir=/var/lib/sudo
make
make DESTDIR=$DEST INSTALL_OWNER= install
rm -rf $DEST/run $DEST/var
```

### The commands explained

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`--libexecdir=/usr/lib`
:   the plugins and the helper library go into `/usr/lib/sudo` (the plugin folder is `LIBEXEC/sudo`,
    `INSTALL.md`).

`--sysconfdir=/etc`
:   `sudo.conf` and `sudoers` go into `/etc`.

`--without-pam`
:   build without PAM, which `INSTALL.md` says is on by default for Linux; PAM is not in the base.

`--disable-nls`
:   build without translated messages; gettext is not in the base (`BASE.md`).

`--with-secure-path`
:   every command run by sudo gets a fixed `PATH` instead of the caller's; without a value it is
    `/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin` (`INSTALL.md`).

`--with-env-editor`
:   `visudo` takes the editor from `SUDO_EDITOR`, `VISUAL` or `EDITOR`; `INSTALL.md` describes this as the
    default.

`--without-sendmail`
:   sudo sends no mail.

`--disable-log-server`
:   do not build the log server `sudo_logsrvd`.

`--disable-log-client`
:   build the sudoers plugin without support for sending logs to that server.

`--with-rundir=/run/sudo`
:   the folder for files that must not survive a reboot, such as the time stamps of authentication.

`--with-vardir=/var/lib/sudo`
:   the folder for files that survive a reboot, such as the record of who has seen the lecture.

`make` compiles the package. `make DESTDIR=$DEST INSTALL_OWNER= install` copies the result into `$DEST`
(see 8.1).

`INSTALL_OWNER=`
:   empty: the install commands get no `-o` and `-g` options (the `Makefile` sets
    `INSTALL_OWNER = -o $(install_uid) -g $(install_gid)`), so `make install` changes no owners. The passport
    records `sudo` with owner `0:0` and mode `4755` (set-user-ID).

`rm -rf $DEST/run $DEST/var` removes the folders `make install` made for the run-time and variable data
(the build log shows `run/sudo` and `var/lib/sudo/lectured`); they hold no files. The reason is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/sudo.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/sudo-1.9.17p2.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   cvtsudoers, sudo, sudoedit (a link to `sudo`), sudoreplay, visudo

Installed libraries
:   `/usr/lib/sudo/libsudo_util.so.0.0.0`, with the links `libsudo_util.so` and `libsudo_util.so.0`; the plugins
    `sudoers.so`, `audit_json.so`, `group_file.so`, `system_group.so`, `sudo_intercept.so`, `sudo_noexec.so` in
    `/usr/lib/sudo`

Installed folders
:   `/usr/lib/sudo`

Other files
:   `/etc/sudo.conf`, `/etc/sudoers` and its copy `/etc/sudoers.dist` (mode `0440`), the header `sudo_plugin.h`

#### Short descriptions

`cvtsudoers`
:   converts sudoers rules between formats.

`sudo`
:   runs a command as another account.

`sudoedit`
:   edits files as another account (the same as `sudo -e`).

`sudoreplay`
:   replays the session logs that sudo recorded.

`visudo`
:   edits the sudoers file with a lock and checks its syntax.

`libsudo_util`
:   the utility library shared by sudo and its plugins.

`sudoers.so`
:   the policy plugin that reads `/etc/sudoers`.

`audit_json.so`
:   an audit plugin that writes the audit events in JSON.

`group_file.so`
:   a group plugin that reads groups from a file in the format of `/etc/group`.

`system_group.so`
:   a group plugin that looks groups up through the C library (`getgrnam`, `getgrgid`).

`sudo_intercept.so`
:   the shared library behind the intercept feature of sudo.

`sudo_noexec.so`
:   wrappers of the `exec` family of functions that stop a command from running further programs (the `noexec`
    feature, loaded with `LD_PRELOAD`).

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1. It keeps its version of ConfOS 0.70 (`BASE.md`).

## 8.59 apparmor-4.1.8 {#pkg-apparmor}

AppArmor is the mandatory access control of the Linux kernel: a profile says which files a program may read,
write, map or run, and which capabilities it may use. The package gives the user side: `apparmor_parser`, which
compiles text profiles and loads them into the kernel, and the library `libapparmor`. ConfOS needs it to apply the
declaration and to pass the checks (reasons A and C in `BASE.md`): every session runs confined by the profile
`confos-session`, which `confos` generates for each image and loads with `apparmor_parser` (`EXECUTORS.md`,
mechanism A; `files/confos/confos`).

| | |
|---|---|
| Build time | 0.3 BU |
| Source | `apparmor-v4.1.8.tar.gz`, 6.8 MiB, SHA-256 `00f0434405f72b2a624587a92e56fd5e350af91077603b372706469f7c5e9757` |
| Installed | 2.4 MiB in 12 files |
| Needs at build time | `autoconf`, `automake`, `autoconf-archive`, `libtool`, `bison`, `flex`, `perl`, `python` |
| Build folder | not measured |

### The recipe

`recipes/apparmor.recipe`, release 0.84:

```
name: apparmor
version: 4.1.8
source: apparmor-v4.1.8.tar.gz 00f0434405f72b2a624587a92e56fd5e350af91077603b372706469f7c5e9757
needs: autoconf automake autoconf-archive libtool bison flex perl python
build:
cd libraries/libapparmor
sh ./autogen.sh
./configure --prefix=/usr --without-perl --without-python --without-ruby
make
make DESTDIR=$DEST install
rm -f $DEST/usr/lib/libapparmor.a
cd ../../parser
make AWK=gawk arch
install -Dm755 apparmor_parser $DEST/usr/sbin/apparmor_parser
install -Dm644 parser.conf $DEST/etc/apparmor/parser.conf
cd ..
mkdir -p $DEST/etc/apparmor.d/abi
cp profiles/apparmor.d/abi/* $DEST/etc/apparmor.d/abi/
chmod 644 $DEST/etc/apparmor.d/abi/*
```

### The commands explained

`cd libraries/libapparmor` enters the folder of the library.

`sh ./autogen.sh` makes the build files that the source does not ship: it runs `aclocal`, `autoconf --force`,
`libtoolize --automake -c --force` and `automake -ac`. That is why autoconf, automake, autoconf-archive and libtool
are needed at build time (`BASE.md`: "its source has no generated `configure`").

`./configure` examines the system and writes the Makefiles of the library.

`--prefix=/usr`
:   install everything below `/usr`.

`--without-perl`, `--without-python`, `--without-ruby`
:   build no wrapper of the library for Perl, Python or Ruby. Each is off by default (`configure.ac`); the options
    state it.

`make` compiles the library. `make DESTDIR=$DEST install` copies it into `$DEST` (see 8.1).

`rm -f $DEST/usr/lib/libapparmor.a` removes the static archive of the library from the package. The archive in the
build tree stays: the parser is linked with it below. The reason for removing it from the package is not recorded.

`cd ../../parser` enters the folder of the parser.

`make AWK=gawk arch` builds the target `arch` of the parser's `Makefile`, which is the program `apparmor_parser`
alone (the target `all` would also make the manual pages and translations). The parser is linked statically with
the `libapparmor.a` of the build tree (`AALIB` in the `Makefile`).

`AWK=gawk`
:   the awk program the `Makefile` runs. Without it the `Makefile` looks for `awk` with the command `which`
    (`common/Make.rules`), which is not in ConfOS; the build log shows "which: command not found" at this step.

`install -Dm755 apparmor_parser $DEST/usr/sbin/apparmor_parser` copies the program into the package; `-D` makes the
missing folders, `-m755` sets the mode.

`install -Dm644 parser.conf $DEST/etc/apparmor/parser.conf` copies the default settings of the parser.

`cd ..`, `mkdir -p $DEST/etc/apparmor.d/abi`, `cp profiles/apparmor.d/abi/* $DEST/etc/apparmor.d/abi/` and
`chmod 644 $DEST/etc/apparmor.d/abi/*` copy the ABI files of the profiles into `/etc/apparmor.d/abi` and make them
readable by all. A profile names one of them in an `abi` rule to say which kernel features it is written for. No
profile of the source is installed: the profile of ConfOS comes from `confos`.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/apparmor.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/apparmor-4.1.8.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   apparmor_parser

Installed libraries
:   `libapparmor.so.1.24.4`, with the links `libapparmor.so` and `libapparmor.so.1`

Installed folders
:   `/etc/apparmor`, `/etc/apparmor.d`, `/etc/apparmor.d/abi`, `/usr/include/aalogparse`

Other files
:   `/etc/apparmor/parser.conf`; five ABI files in `/etc/apparmor.d/abi`; the headers `sys/apparmor.h`,
    `sys/apparmor_private.h`, `aalogparse/aalogparse.h`; `/usr/lib/pkgconfig/libapparmor.pc`

#### Short descriptions

`apparmor_parser`
:   compiles AppArmor profiles and loads them into the kernel, replaces them or removes them.

`libapparmor`
:   lets a program change its own profile, ask about confinement, and parse AppArmor log messages.

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1. It keeps its version of ConfOS 0.70 (`BASE.md`).

## 8.60 squashfs-tools-4.7.5 {#pkg-squashfs-tools}

Squashfs-tools makes and unpacks squashfs images: compressed, read-only file systems in one file. ConfOS needs it
to apply the declaration: `mksquashfs` makes the read-only image of the root of every generation (reason A in
`BASE.md`; `files/confos/confos` calls it with `-comp zstd`).

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `squashfs-tools-4.7.5.tar.gz`, 403 KiB, SHA-256 `547b7b7f4d2e44bf91b6fc554664850c69563701deab9fd9cd7e21f694c88ea6`; `files/guards` (a folder of the ConfOS tree), 25 KiB, tree checksum `201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131` |
| Installed | 629 KiB in 2 files |
| Needs at build time | `zlib`, `xz`, `zstd` |
| Build folder | not measured |

### The recipe

`recipes/squashfs-tools.recipe`, release 0.84:

```
name: squashfs-tools
version: 4.7.5
source: squashfs-tools-4.7.5.tar.gz 547b7b7f4d2e44bf91b6fc554664850c69563701deab9fd9cd7e21f694c88ea6
source: files/guards 201e8967dd9ec753132fa0cbc9bacd13091dfa89146ec751d8d67d76a6815131
needs: zlib xz zstd
build:
python3 $SOURCES/guards/guard.py squashfs-tools .
cd squashfs-tools
make XZ_SUPPORT=1 ZSTD_SUPPORT=1 GZIP_SUPPORT=1 LZO_SUPPORT=0 LZ4_SUPPORT=0 XATTR_SUPPORT=1
install -Dm755 mksquashfs $DEST/usr/bin/mksquashfs
install -Dm755 unsquashfs $DEST/usr/bin/unsquashfs
ln -s mksquashfs $DEST/usr/bin/sqfstar
ln -s unsquashfs $DEST/usr/bin/sqfscat
```

### The commands explained

`python3 $SOURCES/guards/guard.py squashfs-tools .` puts the ConfOS code check into `mksquashfs`
(`files/guards/guard.py`, part `squashfs-tools`): it copies `confos-code.h` into `squashfs-tools/` and changes
`pseudo.c`. A pseudo file (`-pf FILE`) describes files to add to the image, and some of its definitions are
commands that `mksquashfs` runs through `/bin/sh -c`. After the change, the pseudo file is checked once it is
open; a file that is not recorded (a regular file on a `noexec` mount, read by a confined program) is refused
with the message 'Pseudo file "..." refused: it can run commands and is not recorded in the declaration'. The
check is in the one program, so it covers `sqfstar` too (`EXECUTORS.md`, row mksquashfs). See the Law, chapter 9.

`cd squashfs-tools` enters the folder that holds the `Makefile`.

`make ...` compiles the programs. The variables given on the command line take the place of the settings at the
top of the `Makefile`:

`XZ_SUPPORT=1`, `ZSTD_SUPPORT=1`, `GZIP_SUPPORT=1`
:   build the xz, zstd and gzip compressors, with the libraries of xz, zstd and zlib.

`LZO_SUPPORT=0`, `LZ4_SUPPORT=0`
:   leave out the LZO and LZ4 compressors; their libraries are not in the base (`BASE.md` lists lz4 among the
    packages left out).

`XATTR_SUPPORT=1`
:   support extended attributes in images.

`install -Dm755 mksquashfs $DEST/usr/bin/mksquashfs` and `install -Dm755 unsquashfs $DEST/usr/bin/unsquashfs` copy
the two programs into the package.

`ln -s mksquashfs $DEST/usr/bin/sqfstar` and `ln -s unsquashfs $DEST/usr/bin/sqfscat` make the two other names;
each program acts according to the name it is called by. The `install` target of the `Makefile` makes the same
links.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/squashfs-tools.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/squashfs-tools-4.7.5.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   mksquashfs, sqfscat (a link to `unsquashfs`), sqfstar (a link to `mksquashfs`), unsquashfs

Installed libraries
:   none

Installed folders
:   none of its own: files under `/usr/bin`

Other files
:   none

#### Short descriptions

`mksquashfs`
:   makes a squashfs image from folders and files, or adds to one.

`sqfscat`
:   writes files from a squashfs image to standard output.

`sqfstar`
:   makes a squashfs image from a tar archive.

`unsquashfs`
:   lists, checks and extracts the content of a squashfs image.

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1. It keeps its version of ConfOS 0.70 (`BASE.md`).

## 8.61 mtools-4.0.50 {#pkg-mtools}

Mtools reads and writes MS-DOS (FAT) file systems without mounting them: it formats them, copies files in and out,
and makes folders. ConfOS needs it to apply the declaration: the EFI system partition, which is FAT, is made with
it (reason A in `BASE.md`; `tools/confos-assemble` runs `mformat`, `mmd` and `mcopy`).

| | |
|---|---|
| Build time | 0.1 BU |
| Source | `mtools-4.0.50.tar.bz2`, 455 KiB, SHA-256 `f3a58e6cfc2634b03c240442548e3b00103692357afc28e1e7104744dd6478b5` |
| Installed | 255 KiB in 8 files |
| Needs at build time | only the tools of stages 1 and 2 |
| Build folder | not measured |

### The recipe

`recipes/mtools.recipe`, release 0.84:

```
name: mtools
version: 4.0.50
source: mtools-4.0.50.tar.bz2 f3a58e6cfc2634b03c240442548e3b00103692357afc28e1e7104744dd6478b5
build:
./configure --prefix=/usr --sysconfdir=/etc --disable-floppyd --without-x
make
make DESTDIR=$DEST install
```

### The commands explained

`./configure` examines the system and writes the Makefile.

`--prefix=/usr`
:   install everything below `/usr`.

`--sysconfdir=/etc`
:   the folder of the configuration file `mtools.conf` (`SYSCONFDIR` in `Makefile.in`).

`--disable-floppyd`
:   do not build `floppyd`, a daemon that gives remote computers access to a floppy drive, authenticated through
    an X server (`mtools.texi`).

`--without-x`
:   do not use the X Window System.

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/mtools.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/mtools-4.0.50.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   amuFormat.sh, lz, mattrib, mbadblocks, mcat, mcd, mcheck, mcomp, mcopy, mdel, mdeltree, mdir, mdoctorfat, mdu,
    mformat, minfo, mkmanifest, mlabel, mmd, mmount, mmove, mpartition, mrd, mren, mshortname, mshowfat, mtools,
    mtoolstest, mtype, mxtar, mzip, tgz, uz. Every `m...` command except `mcheck`, `mcomp`, `mkmanifest` and `mxtar`
    is a link to `mtools`; `lz` is a link to `uz`.

Installed libraries
:   none

Installed folders
:   none of its own: files under `/usr/bin`

Other files
:   none

#### Short descriptions

`mtools`
:   the one program behind the `m...` links; it acts according to the name it is called by.

`mattrib`
:   changes the attributes of an MS-DOS file.

`mbadblocks`
:   tests a floppy disk and marks bad blocks in the FAT.

`mcat`
:   copies a raw disk image to or from a drive.

`mcd`
:   changes the current MS-DOS folder.

`mcopy`
:   copies files between MS-DOS and Unix.

`mdel`, `mdeltree`
:   delete an MS-DOS file, or a folder with its content.

`mdir`
:   lists an MS-DOS folder.

`mdoctorfat`
:   repairs the allocation table entries of a file.

`mdu`
:   shows the space a folder uses.

`mformat`
:   makes an MS-DOS file system.

`minfo`
:   prints the parameters of an MS-DOS file system.

`mlabel`
:   sets the volume label.

`mmd`, `mrd`
:   make and remove an MS-DOS folder.

`mmount`
:   mounts an MS-DOS disk, reading its geometry first.

`mmove`, `mren`
:   move or rename an MS-DOS file or folder.

`mpartition`
:   partitions an MS-DOS hard disk.

`mshortname`
:   shows the short (8.3) name of a file.

`mshowfat`
:   shows the FAT clusters of a file.

`mtoolstest`
:   prints the configuration of mtools.

`mtype`
:   shows the content of an MS-DOS file.

`mzip`
:   changes the protection mode of Zip and Jaz drives and ejects disks.

`mcheck`
:   a script that checks all files on an MS-DOS disk.

`mcomp`
:   a script that compares two files through mtools.

`mkmanifest`
:   makes a list of file names with their MS-DOS 8.3 equivalents.

`mxtar`
:   a script that runs GNU tar directly on a floppy disk.

`tgz`
:   a script that makes a gzip-compressed tar archive.

`uz`, `lz`
:   scripts that extract, or list, a gzip-compressed tar archive.

`amuFormat.sh`
:   a script that formats PC cards following the AMU specification.

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1. It keeps its version of ConfOS 0.70 (`BASE.md`).

## 8.62 grub-2.14 {#pkg-grub}

GRUB is the boot loader: the firmware starts it, it finds the kernel and the initramfs on a disk and starts the
kernel. ConfOS needs it to boot through UEFI (reason B in `BASE.md`). The boot image `BOOTX64.EFI` is not
installed by hand: the package confos-boot (8.65) makes it with `grub-mkimage`, and the disk is assembled with
it. ConfOS builds GRUB for 64-bit UEFI only.

| | |
|---|---|
| Build time | 1.0 BU |
| Source | `grub-2.14.tar.xz`, 7.4 MiB, SHA-256 `bc8d3c73535b8838d8c8e2654d73edc4e6ae8c8acdb45d5df5dc9a1547446d43` |
| Installed | 45.9 MiB in 650 files |
| Needs at build time | `xz`, `bison`, `flex` |
| Build folder | not measured |

### The recipe

`recipes/grub.recipe`, release 0.84:

```
name: grub
version: 2.14
source: grub-2.14.tar.xz bc8d3c73535b8838d8c8e2654d73edc4e6ae8c8acdb45d5df5dc9a1547446d43
needs: xz bison flex
option: strip=no
build:
unset CFLAGS CPPFLAGS CXXFLAGS LDFLAGS
sed 's/--image-base/--nonexist-linker-option/' -i configure
./configure --prefix=/usr --sysconfdir=/etc --disable-efiemu --disable-werror --disable-nls \
            --with-platform=efi --target=x86_64
make
make DESTDIR=$DEST install
rm -rf $DEST/etc/bash_completion.d
```

`option: strip=no` tells confpkg not to strip debugging information from the ELF files of this package (see 8.1).
The reason is not recorded.

### The commands explained

`unset CFLAGS CPPFLAGS CXXFLAGS LDFLAGS` removes these four variables of compiler flags from the environment, so
that the configure script of GRUB chooses its own flags. confpkg starts the build with a clean environment that
does not set them (`FORMAT.md`), so the line has no effect in stage 3.

`sed 's/--image-base/--nonexist-linker-option/' -i configure` changes the configure script so that its test of
the linker option `-Wl,--image-base` fails; GRUB then places its image with `-Wl,-Ttext` instead
(`configure.ac`). The reason is not recorded.

`./configure` examines the system and writes the Makefiles.

`--prefix=/usr`
:   install everything below `/usr`.

`--sysconfdir=/etc`
:   the scripts of `grub-mkconfig` go into `/etc/grub.d`.

`--disable-efiemu`
:   do not build the efiemu runtimes (the emulation of EFI services on BIOS computers).

`--disable-werror`
:   do not stop the build on compiler warnings.

`--disable-nls`
:   build without translated messages; gettext is not in the base (`BASE.md`).

`--with-platform=efi`
:   build GRUB for the firmware UEFI.

`--target=x86_64`
:   build the GRUB images and modules for 64-bit x86 processors (`INSTALL`: the CPU of the target).

`make` compiles the package. `make DESTDIR=$DEST install` copies the result into `$DEST` (see 8.1).

`rm -rf $DEST/etc/bash_completion.d` removes the folder `/etc/bash_completion.d` from the package. GRUB 2.14 does
not create it: the build log shows its command-line completion files going into
`/usr/share/bash-completion/completions`, where the passport has them. The reason is not recorded.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/grub.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/grub-2.14.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   grub-bios-setup, grub-editenv, grub-file, grub-fstest, grub-glue-efi, grub-install, grub-kbdcomp,
    grub-macbless, grub-menulst2cfg, grub-mkconfig, grub-mkimage, grub-mklayout, grub-mknetdir,
    grub-mkpasswd-pbkdf2, grub-mkrelpath, grub-mkrescue, grub-mkstandalone, grub-ofpathname, grub-probe,
    grub-reboot, grub-render-label, grub-script-check, grub-set-default, grub-sparc64-setup, grub-syslinux2cfg

Installed libraries
:   none

Installed folders
:   `/etc/grub.d`, `/usr/lib/grub`, `/usr/lib/grub/x86_64-efi`, `/usr/share/grub`

Other files
:   601 files in `/usr/lib/grub/x86_64-efi`: 293 GRUB modules, each as a `.mod` file and as the `.module` object it
    is made from, the core `kernel.img` and `kernel.exec`, nine module lists (`*.lst`), `config.h`, `modinfo.sh` and
    helpers for the debugger gdb; eight scripts and a `README` of `grub-mkconfig` in `/etc/grub.d`;
    `/usr/share/grub/grub-mkconfig_lib`; 14 command-line completion files for bash

#### Short descriptions

`grub-bios-setup`
:   sets up a device to boot GRUB on a BIOS computer.

`grub-editenv`
:   edits the GRUB environment block.

`grub-file`
:   checks what kind of file a file is, for GRUB.

`grub-fstest`
:   a debugging tool for the file system drivers of GRUB.

`grub-glue-efi`
:   joins a 32-bit and a 64-bit EFI image into one file.

`grub-install`
:   installs GRUB on a device.

`grub-kbdcomp`, `grub-mklayout`
:   make a GRUB keyboard layout file.

`grub-macbless`
:   blesses a file or folder on a Mac, so the firmware boots from it.

`grub-menulst2cfg`
:   turns a `menu.lst` of the old GRUB into a `grub.cfg`.

`grub-mkconfig`
:   writes a GRUB configuration file by running the scripts of `/etc/grub.d`.

`grub-mkimage`
:   makes a bootable GRUB image; confos-boot makes `BOOTX64.EFI` with it.

`grub-mknetdir`
:   prepares a folder for booting GRUB over the network.

`grub-mkpasswd-pbkdf2`
:   makes a hashed password for GRUB.

`grub-mkrelpath`
:   prints a path relative to the root of its file system.

`grub-mkrescue`
:   makes a GRUB rescue image.

`grub-mkstandalone`
:   makes a GRUB image with its modules in a memory disk.

`grub-ofpathname`
:   finds the OpenBoot path of a device.

`grub-probe`
:   prints information about a device for GRUB.

`grub-reboot`
:   sets the default boot entry for the next boot only.

`grub-render-label`
:   makes a `.disk_label` for Apple computers.

`grub-script-check`
:   checks a `grub.cfg` for syntax errors.

`grub-set-default`
:   sets the saved default boot entry.

`grub-sparc64-setup`
:   sets up a device to boot GRUB on a SPARC64 computer.

`grub-syslinux2cfg`
:   turns a syslinux configuration into a `grub.cfg`.

### Differences from Linux From Scratch 13.1

- Only the 64-bit UEFI build is made. The book builds GRUB for BIOS first, then for 64-bit UEFI, and optionally
  for 32-bit UEFI, with `make clean` between them; ConfOS boots through UEFI and the laptop is 64-bit UEFI
  (`BASE.md`, release 0.80 table).
- `--disable-nls` is added: gettext is not in the base (`BASE.md`).
- `rm -rf $DEST/etc/bash_completion.d` is added: reason not recorded.
- `option: strip=no` keeps the debugging information: reason not recorded.
- The book writes `unset {C,CPP,CXX,LD}FLAGS`; the recipe names the same four variables one by one.

## 8.63 linux-7.3.4 {#pkg-linux}

Linux is the kernel: it drives the hardware, runs the processes and provides the file systems, the network, the
packet filter and AppArmor. ConfOS needs it to boot (reason B in `BASE.md`). Everything is built into the kernel;
the system has no loadable modules. This page builds the kernel for the virtual machine; the configuration in
`files/linux/confos.config` turns on what the system needs (UEFI boot, virtio devices, the loop device, squashfs,
ext4 and FAT, AppArmor as the default security module, nf_tables, namespaces, the serial console).

| | |
|---|---|
| Build time | 5.3 BU |
| Source | `linux-7.3.4.tar.xz`, 154.9 MiB, SHA-256 `b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f`; `files/linux` (a folder of the ConfOS tree), 3 KiB, tree checksum `adbc635945c2b7f12e9b00b4e65bfd4277650fccfbc67d9f83ac36aa02c62fa0` |
| Installed | 15.0 MiB in 3 files |
| Needs at build time | `bc`, `flex`, `bison`, `elfutils`, `openssl`, `perl` |
| Build folder | not measured |

### The recipe

`recipes/linux.recipe`, release 0.84:

```
name: linux
version: 7.3.4
source: linux-7.3.4.tar.xz b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f
source: files/linux adbc635945c2b7f12e9b00b4e65bfd4277650fccfbc67d9f83ac36aa02c62fa0
needs: bc flex bison elfutils openssl perl
option: strip=no
build:
make mrproper
make defconfig
scripts/kconfig/merge_config.sh -m .config $SOURCES/linux/confos.config
make olddefconfig
# every requested line must have survived the resolution of dependencies
grep -v '^#' $SOURCES/linux/confos.config | grep . | while read -r line; do
  case $line in
    *=n) grep -qx "# ${line%=n} is not set" .config || ! grep -q "^${line%=n}=" .config ;;
    *) grep -qx "$line" .config ;;
  esac || { echo "kernel option not in effect: $line"; exit 1; }
done
make KBUILD_BUILD_TIMESTAMP="2026-01-01 00:00:00 UTC" KBUILD_BUILD_USER=confos KBUILD_BUILD_HOST=confos bzImage
release=$(make -s kernelrelease)
install -Dm644 arch/x86/boot/bzImage $DEST/boot/vmlinuz-$release
install -Dm644 .config $DEST/boot/config-$release
echo $release > $DEST/boot/kernel-release
```

`option: strip=no` tells confpkg not to strip debugging information from ELF files of this package (see 8.1).
The reason is not recorded.

### The commands explained

`make mrproper` removes every generated file, the configuration and backup files, so the build starts from the
clean source (`make help`).

`make defconfig` writes a new `.config` with the default settings of the architecture, x86_64 here.

`scripts/kconfig/merge_config.sh -m .config $SOURCES/linux/confos.config` merges the lines of
`files/linux/confos.config` into `.config`; a line of the fragment takes the place of the same option.

`-m`
:   only merge the files; do not run `make` afterwards (the script's help text).

`make olddefconfig` resolves the merged `.config`: options that depend on others are set, and every option not yet
answered gets its default value, without questions.

The loop that follows checks the result, as its comment says: every requested line must have survived the
resolution of dependencies. For each line of `confos.config` that is not a comment and not empty, a line
`OPTION=n` must appear in `.config` as `# OPTION is not set` or not be set at all, and any other line must
appear in `.config` exactly. Otherwise the build stops with "kernel option not in effect: LINE".

`make ... bzImage` builds the compressed kernel image `arch/x86/boot/bzImage`.

`KBUILD_BUILD_TIMESTAMP="2026-01-01 00:00:00 UTC"`
:   the date the kernel records as its build time (shown by `uname -v`) instead of the time of the build
    (`Documentation/kbuild/kbuild.rst`); it is the date of `SOURCE_DATE_EPOCH` of every build (see 8.1).

`KBUILD_BUILD_USER=confos`, `KBUILD_BUILD_HOST=confos`
:   the user and host names the kernel shows at boot and in `/proc/version`, instead of the output of `whoami`
    and `host` (`kbuild.rst`).

`release=$(make -s kernelrelease)` stores the release string of the kernel in the variable `release`:
`7.3.4-confos`, the version with the suffix `-confos` from `CONFIG_LOCALVERSION` in `confos.config`.

`install -Dm644 arch/x86/boot/bzImage $DEST/boot/vmlinuz-$release` copies the kernel image into the package.

`install -Dm644 .config $DEST/boot/config-$release` keeps the configuration beside it.

`echo $release > $DEST/boot/kernel-release` writes the release string into a file; `confos` reads it to find the
kernel when it makes a generation (`files/confos/confos`).

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/linux.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/linux-7.3.4.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   none

Installed libraries
:   none

Installed folders
:   none of its own: files under `/boot`

Other files
:   `/boot/vmlinuz-7.3.4-confos` (the kernel), `/boot/config-7.3.4-confos` (its configuration),
    `/boot/kernel-release`

#### Short descriptions

`vmlinuz-7.3.4-confos`
:   the compressed kernel image, which GRUB loads.

`config-7.3.4-confos`
:   the configuration the kernel was built with.

`kernel-release`
:   the release string, `7.3.4-confos`.

### Differences from Linux From Scratch 13.1

The book builds the kernel in chapter 10 (section 10.3), not in chapter 8.

- The version is 7.3.4, not the 7.1.8 of Linux From Scratch 13.1: the version that fixes a fault named by a
  security advisory of 13.1 (section 1.2). The configuration `files/linux/confos.config` is the same; every line of
  it is in effect on 7.3.4 (the recipe checks this).
- The configuration is made from `make defconfig` and the fragment `files/linux/confos.config`, merged and
  checked by the recipe, instead of `make menuconfig`: reason not recorded.
- Only `bzImage` is built, and there is no `make modules_install`: everything is built in and the system has no
  loadable modules (`BASE.md`; kmod is left out for that reason).
- The kernel is named `vmlinuz-7.3.4-confos` (from `CONFIG_LOCALVERSION`) instead of
  `vmlinuz-7.3.4-lfs-13.1-systemd`, and it is installed into the package, not copied into a mounted `/boot`.
- `System.map` is not installed: reason not recorded.
- The kernel documentation is not copied to `/usr/share/doc`: documentation is not part of the base (`BASE.md`).
- `/boot/kernel-release` is added: `confos` reads it (see above).
- The build date and the user and host names are fixed (`KBUILD_BUILD_*`): reason not recorded beyond what the
  variables do.

## 8.64 confos-0.84 {#pkg-confos}

`confos` is a program of ConfOS itself, written in Python: it makes the computer what the declaration says.
`confos check` validates a declaration, `confos apply` builds the packages it names and a new generation and
restarts into it, `confos status` reports which declaration is in force and `confos show` prints it
(`files/confos/confos`). It is
the tool of the Law, explained in chapter 9. ConfOS needs it to apply the declaration.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `files/confos` (a folder of the ConfOS tree), 55 KiB, tree checksum `feee1625d49380704dd7baccf6985c1f8d6825dd3589c314253f55fd35f770d3`; `tools` (a folder of the ConfOS tree), 51 KiB, tree checksum `58fdd61ef5dd41816d0c7ab926424185eff2aeabef8fd5360faf206c1a7f7f3d` |
| Installed | 55 KiB in 1 file |
| Needs at build time | `python`, `confpkg`, `apparmor`, `nftables`, `squashfs-tools`, `util-linux` |
| Build folder | not measured |

### The recipe

`recipes/confos.recipe`, release 0.84:

```
name: confos
version: 0.84
source: files/confos feee1625d49380704dd7baccf6985c1f8d6825dd3589c314253f55fd35f770d3
source: tools 58fdd61ef5dd41816d0c7ab926424185eff2aeabef8fd5360faf206c1a7f7f3d
needs: python confpkg apparmor nftables squashfs-tools util-linux
build:
# the tests of a recipe beside the declaration, with the tools of this release
python3 $SOURCES/tools/test-confpkg $SOURCES/tools/confpkg ./confos
install -Dm755 confos $DEST/usr/bin/confos
```

### The commands explained

The build runs in a copy of the folder `files/confos`, the first source.

`python3 $SOURCES/tools/test-confpkg $SOURCES/tools/confpkg ./confos` runs the tests of the package tool with the
`confpkg` and the `confos` of this release; the tests of a recipe beside a declaration load `confos`
(`tools/test-confpkg`); since 0.82 they also check that the check of a declaration refuses `file` and `wifi`
lines as `confos apply` does. If a test fails, the build stops.

`install -Dm755 confos $DEST/usr/bin/confos` copies the program into the package with mode 755.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/confos.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/confos-0.84.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   confos

Installed libraries
:   none

Installed folders
:   none of its own: one file in `/usr/bin`

Other files
:   none

#### Short descriptions

`confos`
:   checks and applies the declaration, prints the declaration in force, its services and its packet filter
    rules, starts the services and the programs of `wifi` and `dhcp` lines at boot, and restarts or powers off the
    computer; it runs unconfined (`Ux`) and only the superuser may change
    anything with it.

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1: a program of ConfOS itself (`BASE.md`).

## 8.65 confos-boot-0.84 {#pkg-confos-boot}

Confos-boot holds the boot of ConfOS, all of it our own: process 1 (`confos-init`), the boot and shutdown scripts,
the initramfs, and the GRUB image for UEFI. ConfOS needs it to boot (reason B in `BASE.md`). It is the last package
of stage 3. In release 0.84 it is built again, as 0.84, from the same files as 0.82: the program of its initramfs
is linked statically against the C library (`-static` below), so it must take in the corrected glibc of this
release (8.6). Since 0.82 the boot script starts the SSH server before it waits for the services, reports a service
that does not stay up, and leaves the address of a `network IFACE dhcp` line to the DHCP client.

| | |
|---|---|
| Build time | less than 0.1 BU |
| Source | `files/confos-boot` (a folder of the ConfOS tree), 18 KiB, tree checksum `c2ccee953bb66c1b4fed920c2190fa878dc6e157e0456cd15074e3be6a427284` |
| Installed | 3.8 MiB in 7 files |
| Needs at build time | `grub`, `python`, `util-linux`, `shadow` |
| Build folder | not measured |

### The recipe

`recipes/confos-boot.recipe`, release 0.84:

```
name: confos-boot
version: 0.84
source: files/confos-boot c2ccee953bb66c1b4fed920c2190fa878dc6e157e0456cd15074e3be6a427284
needs: grub python util-linux shadow
build:
gcc -O2 -Wall -o confos-init init.c
gcc -O2 -Wall -static -o initramfs-init initramfs-init.c
install -Dm755 confos-init $DEST/usr/sbin/confos-init
ln -s confos-init $DEST/usr/sbin/init
ln -s confos-init $DEST/usr/sbin/poweroff
ln -s confos-init $DEST/usr/sbin/reboot
ln -s confos-init $DEST/usr/sbin/confos-enter
install -Dm644 rc.boot $DEST/etc/rc.boot
install -Dm644 rc.shutdown $DEST/etc/rc.shutdown
install -Dm644 consoles $DEST/etc/consoles
install -Dm644 network.conf $DEST/etc/network.conf
mkdir -p $DEST/usr/lib/confos/boot
python3 mkcpio.py $DEST/usr/lib/confos/boot/initramfs initramfs-init
grub-mkimage -O x86_64-efi -o $DEST/usr/lib/confos/boot/BOOTX64.EFI -p /EFI/BOOT -c grub-embedded.cfg \
  part_gpt fat ext2 search search_label configfile linux normal echo test boot
```

### The commands explained

The build runs in a copy of the folder `files/confos-boot`.

`gcc -O2 -Wall -o confos-init init.c` compiles process 1. `confos-init` runs `/etc/rc.boot` to its end, then keeps
a login prompt (`agetty`) on every terminal named in `/etc/consoles`, confined by the profile `confos-session`, and
collects orphaned processes; on a signal or a key it runs `/etc/rc.shutdown` and restarts or powers off
(`init.c`).

`-O2`
:   optimise the code.

`-Wall`
:   print the common warnings.

`-o confos-init`
:   the name of the output file.

`gcc -O2 -Wall -static -o initramfs-init initramfs-init.c` compiles the program of the initramfs.

`-static`
:   link the C library into the program, so the initramfs needs nothing else.

`install -Dm755 confos-init $DEST/usr/sbin/confos-init` copies process 1 into the package.

`ln -s confos-init $DEST/usr/sbin/init`, `.../poweroff`, `.../reboot`, `.../confos-enter` make the other names of
the program. Called as `poweroff` or `reboot`, it asks process 1 to do that; called as
`confos-enter PROFILE PROGRAM`, it runs the program confined by the AppArmor profile (`init.c`).

`install -Dm644 rc.boot $DEST/etc/rc.boot` and `install -Dm644 rc.shutdown $DEST/etc/rc.shutdown` copy the boot
and shutdown scripts; process 1 runs them with bash, so they need no execute bit.

`install -Dm644 consoles $DEST/etc/consoles` copies the list of terminals for login prompts (`ttyS0`, `tty1`).

`install -Dm644 network.conf $DEST/etc/network.conf` copies the default network setting: `auto 10.0.2.15/24
10.0.2.2`, the first interface other than `lo` with that address and gateway; `confos` writes this file from the
network lines of the declaration (`files/confos/confos`).

`mkdir -p $DEST/usr/lib/confos/boot` makes the folder for the boot files.

`python3 mkcpio.py $DEST/usr/lib/confos/boot/initramfs initramfs-init` writes the initramfs: a cpio archive (newc
format) with the folders `dev`, `newroot`, `proc`, `sys`, `system` and the program as `init`, with fixed times so
that the same input gives the same bytes (`mkcpio.py`). The initramfs finds the partition labelled
`CONFOS-SYSTEM`, attaches the image of the chosen generation as the new root and starts `/sbin/init` there
(`initramfs-init.c`).

`grub-mkimage ...` makes the GRUB image for UEFI:

`-O x86_64-efi`
:   the format of the image: 64-bit UEFI.

`-o $DEST/usr/lib/confos/boot/BOOTX64.EFI`
:   the output file.

`-p /EFI/BOOT`
:   the prefix: the folder where GRUB looks for its files.

`-c grub-embedded.cfg`
:   embed this file as the first configuration. It searches the partition labelled `CONFOS-SYSTEM` and reads
    `/boot.cfg` from it.

`part_gpt fat ext2 search search_label configfile linux normal echo test boot`
:   the modules put into the image: GPT partition tables, the FAT and ext2/3/4 file systems, the `search` command
    and its search by label, `configfile`, the loader of Linux kernels, the normal mode, `echo`, `test` and
    `boot`.

### Building and installing the package

```
IN python3 /confos/tools/confpkg build /confos/recipes/confos-boot.recipe --sources /sources:/confos --out /packages --work /var/tmp/confpkg-work --jobs $JOBS
IN python3 /confos/tools/confpkg install --root / /packages/confos-boot-0.84.confpkg
```

Stage 3 runs these two commands for this package (see 8.1).

### What is installed

Installed programs
:   confos-init, and the links confos-enter, init, poweroff, reboot

Installed libraries
:   none

Installed folders
:   `/usr/lib/confos`, `/usr/lib/confos/boot`

Other files
:   `/etc/rc.boot`, `/etc/rc.shutdown`, `/etc/consoles`, `/etc/network.conf`; `/usr/lib/confos/boot/initramfs`
    and `/usr/lib/confos/boot/BOOTX64.EFI`

#### Short descriptions

`confos-init`, `init`
:   process 1 of ConfOS.

`poweroff`, `reboot`
:   ask process 1 to power off or restart the computer.

`confos-enter`
:   runs a program confined by an AppArmor profile.

`initramfs`
:   the initial RAM file system, which mounts the image of a generation as the root.

`BOOTX64.EFI`
:   GRUB for UEFI, copied to the EFI system partition when the disk is assembled.

### Differences from Linux From Scratch 13.1

- Not in Linux From Scratch 13.1: our own package (`BASE.md`). The book of 13.1 starts its system with systemd,
  which is not in the base; `BASE.md` records that our own process 1 and `rc.boot` replace the boot of the book
  (in the 12.4 edition: sysvinit and lfs-bootscripts).

## 8.66 The end of stage 3

When `stage3-packages.sh` prints `== stage 3 complete`, the folder of packages (`/packages` inside, `$HOME/confos-packages`
on the host) holds 63 package files, one per recipe of `recipes/ORDER`, each with its build log. Check them:

```
IN /bin/bash -c 'python3 /confos/tools/confpkg verify /packages/*.confpkg'
```

`confpkg verify` reads every package and compares every file with the size and checksum of its passport; it prints
one line per package (63 lines), and every line must end in `ok`. The command is given to a shell inside the new root
in single quotes so that `/packages/*.confpkg` is expanded there, not by the shell of the host (section 7.3).

Nothing needs to be stripped or cleaned in the root: the package tool stripped every program when it made the
package, and the root itself is not the system. The system is made from the package files and a declaration in
chapter 10.

# 9. The Law

## 9.1 Introduction

At this point of the Linux From Scratch book the reader configures the new system by writing its files by hand: the
accounts, the network, the host name, the time zone, the start scripts. In ConfOS no file of the system is written by
hand. Everything the computer has and obeys is named by a line of one text, the declaration, and `confos apply` makes
the system from it. Chapter 10 then makes the first disk from a declaration in the same way.

This chapter is the reference of the declaration of ConfOS 0.84: every kind of line, how a declaration is checked
and applied, and how the system refuses what no line records. The words are those of *What is ConfOS*: a
**declaration** is the text that describes the computer; a **line** names one thing; to **apply** is to bring the
computer into conformity with the declaration; the declaration **in force** is the one applied last and reported as
successful. Nothing here needs to be typed yet: section 9.14 writes the first declaration, and chapter 10 uses it.

## 9.2 The declaration

A declaration is a plain text file in UTF-8. On a running ConfOS the candidate, the declaration that the next
`confos apply` will apply, is `/data/confos/declaration.conf`; the folder `/data/confos` belongs to root and only
root can read and change it. Files that lines name (recipes, sources, files to place) lie beside the declaration, in
that folder or below it.

Each line is split into words the way a shell splits a command line: words are separated by spaces, quotes keep
spaces inside a word, and `#` starts a comment that runs to the end of the line. One line names one thing. Naming
the same thing twice, for example two `account` lines for the same name, is an error.

Two lines are about the declaration itself:

`base 0.84`
:   Required, exactly once. It names the release whose recipes and rules apply. A `package` line names a program and
    a version; together with the `base` line it pins the recipe and the sources from which that program is built.
    The computer keeps the tree of that release on its system partition. A second form,
    `base RELEASE FOLDER SHA256`, brings the tree of another release beside the declaration; it is how ConfOS is
    updated (section 9.11).

`include FILE`
:   Another file of the same description, named relative to the folder of the file that includes it and below it.
    A declaration may consist of many files; the description is one.

**The identity.** Every declaration has an identity, a SHA-256 that names it. For a declaration of one file it is
the SHA-256 of the file's bytes. For several files it is the SHA-256 of a list with one line per file, in the order
the files are read (the main file first, each included file where its `include` line stands): the file's name
relative to the main file, a zero byte, the SHA-256 of the file, and a new line. The name of the main file counts.
`confos check` prints the identity of the candidate, and `confos status` prints the identity of the declaration in
force; when the two are the same, the candidate is the law.

A declaration must name at least the packages base-files, glibc, bash, linux, confos-boot, confos and confpkg:
without them the system cannot boot or apply anything.

## 9.3 Packages

`package NAME VERSION`
:   Install the program built from the recipe `recipes/NAME.recipe` of the release named by the `base` line, which
    must have that version. `package python 3.14.10` gives Python, built from `Python-3.14.10.tar.xz` by the recipe
    of 0.84, and nothing else that no line names.

`package NAME VERSION RECIPE SHA256`
:   Install a program of your own, built from `RECIPE`, a recipe file below the folder of the declaration, whose
    bytes have the SHA-256 `SHA256`. The recipe has the format of chapter 8 (section 8.1 and `FORMAT.md`); its
    `name:` and `version:` lines must be the `NAME` and `VERSION` of the line, and its sources lie beside it, each
    checked by the SHA-256 of its `source:` line.

A recipe of your own is how anything that is not in the base enters ConfOS: a small program, a library, a newer
version of a program of the base, or a kernel for your hardware (section 10.4). The ConfOS tree holds the smallest
example, `declarations/examples/`:

```
name: greeting
version: 1.0
source: greeting.c 291e6c2cc0d451455712896fd644be202f2d7f868114f6a56e1792d7ec4fc300
build:
mkdir -p $DEST/usr/bin
gcc -O2 -o $DEST/usr/bin/greeting $SOURCES/greeting.c
```

`greeting.c` is a C program of three lines that prints a greeting. The line that installs it is:

```
package greeting 1.0 examples/greeting.recipe d3c3487ac85d5d1b1c23381840d4d6d662272228d7562cffc31dbbdd147ece18
```

The last word is what `sha256sum examples/greeting.recipe` prints in the folder of the declaration. Since 0.81 the
checksum is required. A line without it is refused by `confos check`, by `confos apply` and by the assembler of
chapter 10, and so is a recipe whose bytes have another checksum; the message names the line and the checksum the
file has. Because the checksum is a word of the line, the identity of the declaration covers the recipe itself: a
recipe that changes changes the declaration.

`confos apply` builds such a package inside the running system with the system's own tools, before it writes
anything, and keeps the package file on the system partition. A package that would install a file that another
package installs already is refused, and the application fails.

There are no dependencies at run time between `package` lines. A program that needs a library at run time needs a
`package` line for that library; the `needs:` line of a recipe names only what must be installed while the package
is built (appendix B).

## 9.4 Accounts

`account NAME UID GID GROUPS SHELL HOME`
:   An account. `UID` and `GID` are numbers, or `auto`: the numbers are then given in the order of the lines,
    from 1000, and the declaration does not promise them. `GROUPS` is a comma-separated list of further groups, or
    `-` for none. `HOME` is `/home/NAME`. Example: `account sam 1000 1000 users /bin/bash /home/sam`.

`group NAME GID`
:   A group.

`password NAME HASH`
:   The password of an account for the console, as a crypt hash (the form `/etc/shadow` holds; `openssl passwd -6`
    on any computer makes one). `*`, the default, means no password: the account cannot log in on the console.

`authorized-key NAME TYPE KEY`
:   An SSH key with which the account logs in: the first two words of a public key file, for example
    `authorized-key sam ssh-ed25519 AAAAC3Nza...`. Several lines give several keys. There is no field for options.

These lines are the only source of accounts. The files `/etc/passwd`, `/etc/group` and `/etc/shadow` are made from
them when the root is built, and they are part of the read-only image. `useradd`, `usermod`, `passwd` and the other
tools of shadow are present, but on the running system they cannot write those files, for root as well (*What is
ConfOS*, steps 1 and 2). The SSH server reads the keys of an account only from
`/etc/dropbear/authorized_keys/NAME`, which is made from the `authorized-key` lines; a key written into a home folder
is ignored, and passwords are never accepted over SSH.

## 9.5 Settings

`setting hostname NAME`
:   The host name (default `confos`).

`setting timezone ZONE`
:   A time zone of tzdata, for example `Europe/Berlin` (default `Etc/UTC`).

`setting locale NAME`
:   `C.UTF-8` (the default), `en_US.UTF-8`, `C` or `POSIX`: the language (`LANG`) of every session, login shells
    and SSH commands alike, and of every service.

`setting sysctl:KEY VALUE`
:   A kernel parameter, set at every start: for example `setting sysctl:net.ipv4.ip_forward 0`.

No session can change any of these on the running system: the host name, the time zone, the clock and the kernel
parameters are refused even to root (section 9.12).

## 9.6 The network

`network IFACE ADDRESS/PREFIX [GATEWAY]`
:   A fixed address on an interface, and a default route through `GATEWAY` when it is given. `IFACE` may be `auto`,
    the first network interface. Example: `network auto 10.0.2.15/24 10.0.2.2`, the address that the user network
    of QEMU expects.

`network IFACE dhcp`
:   The address, the default route and the name servers of `IFACE` (or `auto`) are asked from the network by DHCP.
    The boot starts the DHCP client `/usr/sbin/dhcpcd -B -4 IFACE`, which a `package` line must bring: dhcpcd is not
    in the base; you bring it with a recipe of your own beside the declaration (*Living in ConfOS*, the chapter on
    the network), and its recipe must keep its state below `/run/confos-net`. The address the network gives is what
    this line leaves open. `/etc/resolv.conf` is then a link of the image to `/run/confos-net/resolv.conf`, which
    only the DHCP client writes.

`wifi IFACE FILE SHA256`
:   The saved wireless networks of the interface `IFACE` (for example `wlan0`). `FILE` is a configuration of
    wpa_supplicant beside the declaration, named with its checksum like a `file` line; it is written into the image
    as `/etc/confos/wifi/IFACE.conf`, readable by root only and read-only for everyone. The boot starts
    `/usr/sbin/wpa_supplicant -i IFACE -c /etc/confos/wifi/IFACE.conf -D nl80211`, which a `package` line must bring
    (with libnl, by recipes of your own). A file that asks for a control interface (`ctrl_interface`), for writing
    itself (`update_config`), or for modules and engines that would load code (`pkcs11_module_path`,
    `opensc_engine_path`, `load_dynamic_eap`, `engine_id` and the like) is refused: no tool can add or save a network
    past the line. The address of the interface comes from a `network` line for the same interface.

The programs of `wifi` and `network IFACE dhcp` lines are not services: the boot starts them as root under a
profile of their own, `confos-net`, which may change the network, runs only files of the image and writes only
below `/run/confos-net`. No session can enter that profile, stop its programs, or write where they write. A session may read
which file such a program runs and its checksum, as for every other process (`readlink /proc/PID/exe`,
`sha256sum /proc/PID/exe`, the same as in the passport of its package), but not its memory: it may not attach to
it, trace it or signal it.
`confos services` lists them with the state `line`, and their output is in `/run/confos-net/`.

Nothing else is configured. Router advertisements and the automatic configuration of addresses are off, and IPv6 is
off on every interface that has no IPv6 `network` line; the loopback interface keeps 127.0.0.1 and ::1. No session,
root included, can change an address, a route or the state of an interface.

## 9.7 Services

`service NAME enabled|disabled /PATH/PROGRAM [ARG...]`
:   A program started at boot and started again whenever it ends. `PROGRAM` is a file of the image, so it comes from
    a package that a line names. The service runs as root, confined exactly like a session (section 9.12), and its
    output goes to `/var/log/confos/NAME.log`. A `disabled` service is recorded but not started.

`confos services` prints every service line with its state and process number. There is no other way to start a
program in the background at boot: no scheduler, no timers, no services of users, no link folders, and no tool
that changes a service. The SSH server is started by the boot itself, from the dropbear package, before the
services are awaited: a service that does not stay up within 20 seconds is reported on the serial console as
`CONFOS SERVICE FAILED NAME` (and listed in `/run/confos-services-failed`), the boot goes on, and the service is
started again and again; correct its line and apply.

## 9.8 The packet filter

`rule NAME 'add rule inet confos input ...'`
:   One statement of the packet filter nftables, added to the input chain of the table `inet confos`. The text is one
    statement, without `;`, braces or includes. Example: `rule no-telnet 'add rule inet confos input tcp dport 23
    drop'`.

The chain accepts by default, and the rules are added in the order of their names. `confos rules` prints the filter
in force. No session can change it: `nft` needs a privilege that no session has.

## 9.9 Files and compiled programs

`file PATH MODE [UID:GID] SHA256 SOURCE`
:   A file of the image, copied from `SOURCE` beside the declaration, which must have the SHA-256 `SHA256`. `PATH`
    must be under `/home/ACCOUNT/`, `/usr/local/` or `/etc/confos/user/`, or be a rule of `sudo`,
    `/etc/sudoers.d/NAME` (mode 0440, owner 0:0, no includes). Owner 0:0 is the default.

`compile PATH MODE SHA256 SOURCE [FLAG...]`
:   A C program compiled from `SOURCE` into the image at `PATH`, under `/usr/local/` or `/home/`. The allowed flags
    are `-O…`, `-std=…`, `-Wall`, `-Wextra`, `-Werror` and `-pedantic`.

Rights are files: the account `tester` of the base declaration may use `sudo` because of the line
`file /etc/sudoers.d/tester 0440 57ffd9…8992 sudoers-tester`, where the file `sudoers-tester` holds
`tester ALL=(ALL:ALL) NOPASSWD: ALL`. Everything a program run through `sudo` does is confined like any session.

A file placed into a home folder by a `file` line is part of the read-only image: it is bound into the home, and its
owner may read it but not change it.

## 9.10 The opened folder

`open PATH`
:   The folder `PATH` and everything below it: inside it, a person's own scripts and own compiled programs run;
    outside it they are refused.

This is the one kind of line that opens a place for code that no other line records. When the system starts, the
folder is made if it is missing (inside a home it belongs to the owner of the home) and mounted so that programs
may run from it; the confinement of the sessions lets code run there; and the programs that read code (the shell,
the interpreters, the build tools) accept files from it. Everything else that can be written stays closed.

The line stands in the declaration, so everyone who reads the declaration sees what it opens and how far:
`confos show | grep '^open'` prints the opened folders of the declaration in force. Remove the line and apply, and
the folder is an ordinary folder again: what lies in it stays as data, and nothing in it runs.

With the line `open /home/sam/work`, as `sam`:

```
$ printf 'echo SCRIPT RAN\n' > work/hello.sh; cp work/hello.sh hello.sh
$ bash work/hello.sh
SCRIPT RAN
$ bash hello.sh
ConfOS: refused: this file is not recorded in the declaration (saved code input)
```

A program compiled from your own source behaves the same: it runs when the compiler writes it into the opened
folder and is refused anywhere else. Chapter 11 opens a folder for the largest job there is: the system builds all
of its own packages inside one.

## 9.11 Checking and applying

`confos check [FILE]`
:   Reads the candidate (or `FILE`), checks every line and every file it names as `confos apply` does before it
    builds (the targets, modes and checksums of `file` lines included), and prints `OK IDENTITY N lines`, or
    `confos: FILE:LINE: REASON`. Anyone may run it. It changes nothing. What only a build can show, a recipe that
    fails or a program that a `wifi` or `dhcp` line needs and no `package` line brings, `confos apply` finds.

`confos apply [FILE]`
:   For root. Applies the candidate (or `FILE`): prints `APPLYING IDENTITY`, builds every package that is not yet in
    the store of the system partition, makes the new root from the packages and the lines and from nothing else,
    writes the new generation beside the one in force, selects it, prints
    `SELECTED IDENTITY; restarting; ...` and restarts the computer. On an error it prints `confos: REASON` and
    exits with 1, and the declaration in force does not change: what the application put on the system partition
    (packages it built, their logs) is removed again, each path printed as `removing /system/...`, and the build
    logs are kept in `/data/confos/logs/`. If the identity is already in force, it only prints the status.

`confos status`
:   Anyone. Prints `APPLIED IDENTITY` when the declaration in force has finished starting and the system partition
    holds only what its lines bring; otherwise `NOT-READY`. This is the report of success that a script waits for.

`confos show`
:   Prints every file of the declaration in force.

A **generation** is what one application makes: the read-only image of the root, the kernel, the initramfs and the
files of the declaration, kept on the system partition under the identity of the declaration. When the new
generation has finished starting (its services and the SSH server are up), everything on the system partition that
its lines do not bring is removed: the generation before, package files no line names, the trees and sources of
releases no `base` line names. Then the serial console prints `CONFOS READY IDENTITY` and `confos status` prints
`APPLIED`. A new generation that fails to start leaves the one before in place.

Because the connection of the person who applies ends with the restart, a script waits like this:

```
ssh root@HOST 'confos apply' &
until ssh root@HOST confos status 2>/dev/null | grep -q "^APPLIED $NEW"; do sleep 5; done
```

where `$NEW` is the identity that `confos check` printed.

**Updating and going back.** An update of ConfOS is an edit of the declaration like any other: the `base` line names
the new release, with its tree brought beside the declaration (`base RELEASE FOLDER SHA256`; the checksum is what
`confpkg treesum FOLDER` prints), and the `package` lines name the new versions. `confos apply` builds what the store
lacks with the tools of the system in force and restarts into the new generation. Going back is the same edit in the
other direction, with the tree and the sources of the earlier release brought again. There is no rollback command.

## 9.12 Refusal

The law is kept by the construction of the system, not by a list of prohibitions. Three mechanisms together decide
what runs, and they hold for every session: a login over SSH, the console, `sudo`, and every service, as an ordinary
account and as root.

1. **Nothing writable is executable.** Every place a session can write (`/home`, `/root`, `/data`, `/tmp`, `/var`,
   `/run`, `/dev` and the system partition) is mounted `noexec`. Only the read-only image of the root and the opened
   folders allow execution. A file that a person writes, downloads or compiles therefore cannot be started as a
   program outside an opened folder, and the loader refuses to map it as code (`ld.so FILE`, `LD_PRELOAD`).
2. **Every session is confined.** The AppArmor profile `confos-session`, made for each image from its declaration,
   lets a session run and map as code only the files of the image and of the opened folders, and gives it none of
   the privileges that change the computer: no mounting, no change of the network, the packet filter, the clock, the
   host name or the kernel parameters, no change of the profile itself. `cat /proc/self/attr/current` prints
   `confos-session (enforce)` in every session, also as root.
3. **Every program that reads code checks the file.** The shell, Python, perl, gawk, sed, make, m4, bc, curl's
   configuration, the debuggers and the other programs of the base that can execute a file or a text as code check,
   before they read a file as code, that it lies in the image or in an opened folder; otherwise they print
   `ConfOS: refused: this file is not recorded in the declaration` and stop. The changes that add this check are made
   to the sources by `files/guards/guard.py` when the packages are built; each package page of chapter 8 names
   them.

The root of the system is a read-only image, so no program can be installed or changed past the declaration;
`confpkg install` on the running system refuses and says that programs are installed through the declaration.

What stays allowed is a person's own action: a command typed at the prompt, `bash -c '…'`, `python3 -c '…'`, or a
text fed to a program through a pipe (`cat x.sh | bash`). Running a saved file is different: `bash x.sh` runs a
file, and the file must be recorded.

`EXECUTORS.md` in the ConfOS tree has one row for every program of the base that can execute code: how it can do it,
which mechanism closes it, and the command that tests it. `scripts/law-tests.sh` performs every row, as the user and
as root, with a positive control in an opened folder for each:

```
ssh tester@HOST 'OPEN=/home/tester/work bash -s' < scripts/law-tests.sh
ssh root@HOST   'OPEN=/root/work bash -s'        < scripts/law-tests.sh
```

On ConfOS 0.84 (as on 0.81, 0.82 and 0.83) every row printed `outside=refused`, and every row with a positive control `inside=ran`: 75 rows as
the user and 74 as root. A program that could not be closed in this way was left out of the base (`scriptlive` of
util-linux, for example).

## 9.13 Data and breaking

Two things are outside the declaration.

**Data.** Records that programs keep while they run (logs, caches, histories) and a person's own material
(documents, projects, downloaded files, keys for other machines) appear without lines. They live on the data
partition (`/data`, the homes) and in memory (`/tmp`, `/var`), where nothing is executable. A file that something
would execute as code is not data in this sense: it runs only from an opened folder.

**Breaking.** A person with full superuser privileges can always go around a system from outside its tools: stop the
computer and write its disk from another system, or change the kernel command line at the firmware. That is a
violation by the person. Inside the running system even root cannot write the image, mount, remove the profile or
open a raw disk for writing.

## 9.14 Your first declaration

The ConfOS tree has a declaration of the whole base, `declarations/base.conf`, which chapter 10 assembles into the
first disk. It reads, from top to bottom:

```
base 0.84
package linux-headers 7.3.4
package base-files 0.84
...                                  (one line for each of the 63 packages of chapter 8)
package confos-boot 0.84
setting hostname confos
setting timezone Etc/UTC
setting locale C.UTF-8
network auto 10.0.2.15/24 10.0.2.2
account tester 1000 1000 users /bin/bash /home/tester
file /etc/sudoers.d/tester 0440 57ffd9aff278fe5993a0ac2476083dc8b9eca94164369543970daa388df28992 sudoers-tester
include keys.conf
```

- `base 0.84` and the 63 `package` lines: the whole base of chapter 8, each program in the version its recipe
  built.
- Three settings, all at their defaults, written so that they are visible.
- The address that QEMU's user network gives a virtual machine, with its gateway (chapter 10 boots the disk there).
- One account for a person, `tester`, with its own group 1000 and the group `users`, and a rule that lets it use
  `sudo`.
- `include keys.conf`: the SSH keys, in a second file that you write yourself (section 10.2), so that the keys of
  your computer are not part of the tree.

`declarations/law.conf` includes `base.conf` and adds three `open` lines, for the tests of the law and for chapter
11:

```
include base.conf
open /home/tester/work
open /root/work
open /home/tester/build
```

For a computer of your own, copy `base.conf` to a folder of your own as `declaration.conf` (the name the candidate has
on the disk, so that its identity does not change when it is copied there), change the account, the host name, the
time zone and the network, and add the keys. The assembler of chapter 10 checks every line before it builds
anything, as `confos check` does on a running ConfOS.

# 10. Disk and boot

## 10.1 Introduction

Linux From Scratch ends by making the root you built bootable. ConfOS does not boot that root. It makes a new disk
from two things only: a declaration, and the package files that the declaration names. Nothing else of the build
root goes onto the disk. The first root of the disk is made by the same code as `confos apply`, so a disk made here
and a system to which the same declaration was applied have the same root.

## 10.2 Assembling the disk

The ConfOS tree has a declaration of the whole base, `declarations/base.conf`: every package of chapter 8, the
settings of a virtual machine, and one account, `tester`, with a rule that lets it use `sudo`. It includes a second
file, `keys.conf`, which you write yourself: the SSH keys that may log in. With a key pair of root on the host
(`ssh-keygen -t ed25519` makes one), as root on the host:

```
mkdir -p $HOME/confos-packages/decl
cp -r $CONFOS/declarations/* $HOME/confos-packages/decl/
echo "authorized-key root $(cut -d' ' -f1,2 $HOME/.ssh/id_ed25519.pub)"   >  $HOME/confos-packages/decl/keys.conf
echo "authorized-key tester $(cut -d' ' -f1,2 $HOME/.ssh/id_ed25519.pub)" >> $HOME/confos-packages/decl/keys.conf
IN python3 /confos/tools/confos-assemble /packages/decl/base.conf /packages /confos /sources /packages/confos.raw
```

The `echo` lines take the type and the key from your public key file (its first two words) and write them as
`authorized-key` lines for root and for `tester`. `confos-assemble` takes the declaration, the folder of packages,
the ConfOS tree and the sources; it checks the declaration, builds any package that the declaration names and the
folder does not hold, makes the root from the packages and the declaration, and writes the disk. The last line it
prints names the disk by its file name only, without the folder:

```
BUILT confos.raw identity <identity> packages 63
```

The identity is the SHA-256 that names this declaration; `confos status` prints it on the running system.

`confos.raw` is a raw disk of 20 GiB. It is a sparse file: it takes on the host only the space of what is written
in it. Its layout (GPT):

| Partition | File system | Content |
|---|---|---|
| 1 | FAT, label `CONFOS-EFI` | the boot loader, `EFI/BOOT/BOOTX64.EFI` |
| 2 | ext4, label `CONFOS-SYSTEM`, read-only while the system runs | the generation of the declaration in force: the read-only image of the root, the kernel, the initramfs, the files of the declaration; the package files and the sources the declaration needs |
| 3 | ext4, label `CONFOS-DATA` | the candidate declaration (`/data/confos`), the home folders, the home folder of root |

A declaration named `declaration.conf` keeps its identity when it is copied onto the disk; a main file with another
name (such as `base.conf`) gives the copy on the disk, which is always called `declaration.conf`, another identity,
so the first `confos apply` of the unchanged copy makes a new generation. Name your own main file
`declaration.conf` to avoid this.

## 10.3 The first boot, in a virtual machine

```
$CONFOS/scripts/boot.sh $HOME/confos-packages/confos.raw 2222 4096 serial.log &
```

`boot.sh DISK SSH_PORT MEMORY_MIB SERIAL_LOG` starts QEMU with KVM: a machine with UEFI firmware (OVMF), the disk as
a virtio drive, 2 processors (the variable `CPUS` changes this), the given memory in MiB, and user networking in
which port `SSH_PORT` of the host (on 127.0.0.1 only) leads to port 22 of the machine. The serial console of the
machine is written to `SERIAL_LOG`. The script runs until the machine powers off; a restart of the machine, which
`confos apply` causes, stays inside the same process. The disk is written to: the data partition lives on it.

When the system is up, the serial log holds these lines:

```
CONFOS READY <identity>
CONFOS BOOT DONE 0.84
confos login:
```

`CONFOS READY` means that the declaration with that identity is in force and its services have started. The kernel
writes its own messages to the same serial console, and one of them can break into a line of the boot script: in a
check of this book, once in four boots the log held `CONFOS BOOT DONE` followed at once by a kernel message, and
the version never came. The line `CONFOS READY <identity>` comes first; a script that waits for the system should wait
for that line, or, better, for `confos status` over SSH to print `APPLIED <identity>`, and not for the exact line
`CONFOS BOOT DONE 0.84`. Log in with your key:

```
ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null tester@127.0.0.1
confos status
```

The machine makes a new host key at every boot, which is why the two `-o` options tell `ssh` not to remember it.
`confos status` prints `APPLIED <identity>`, the same identity as the serial log. To power off: `sudo poweroff`.

## 10.4 A kernel for your own computer

The kernel of the base (`recipes/linux.recipe`) is the default x86-64 configuration of Linux 7.3.4 with the options
of `files/linux/confos.config` on top. It has everything built in: ConfOS has no loadable modules, so a driver the
kernel needs must be part of the kernel itself. That configuration boots the virtual machine of section 10.3 and
much ordinary PC hardware, but not every computer: a disk controller, a network card, a graphics card or a Wi-Fi chip
whose driver is not in the default configuration stays unseen. This section shows how to find what your computer
needs, and how your own kernel enters the declaration.

### What your hardware needs

The easiest way to find out is to start any Linux on the computer (a live USB stick will do) and ask the running
kernel which drivers it uses:

`lspci -nnk`
:   Every PCI device (disk controllers, network and Wi-Fi cards, graphics) with its vendor and device numbers and,
    under `Kernel driver in use:`, the driver that runs it.

`lsusb` and `lsusb -t`
:   The USB devices; `-t` shows the driver of each one (keyboards, touchpads and Bluetooth chips are often on USB).

`ls -l /sys/class/net/*/device/driver`
:   The driver of each network interface.

`lsmod`
:   Every module the live system has loaded: on ConfOS each of them must be built in instead.

`dmesg | grep -i firmware`
:   Which firmware files the drivers loaded, or failed to load. Some chips (most Wi-Fi chips, many Bluetooth chips,
    some graphics cards) need a firmware file from their maker before they work.

`modinfo -F firmware DRIVER`
:   The firmware files a driver may ask for.

Each driver has a configuration option. To find it, look in the kernel source (`linux-7.3.4.tar.xz`) for the line
that builds the driver: for a driver named `e1000e`,

```
grep -rn --include=Makefile 'e1000e' linux-7.3.4/drivers/ | grep obj-
```

prints a line `obj-$(CONFIG_E1000E) += e1000e/`: the option is `CONFIG_E1000E`. The live system's own configuration
(`/boot/config-$(uname -r)`, or `/proc/config.gz` when it has one) shows the same options set to `m` (module); on
ConfOS they are set to `y`. An option may need others; the kernel's `make olddefconfig` adds what they need, and the
recipe below stops if an option you asked for did not survive.

A firmware file is built into the kernel image: with built-in drivers, a driver starts before any disk is mounted
and could not load the file from a disk. Two options do this: `CONFIG_EXTRA_FIRMWARE` names the file (as the driver
asks for it, for example `brcm/brcmfmac43602-pcie.bin`), and `CONFIG_EXTRA_FIRMWARE_DIR` the folder of the kernel
build where it lies. Firmware files come from the linux-firmware repository (`git.kernel.org`) or from the maker of
the chip, each under its own licence.

### Your own kernel in the declaration

In ConfOS 0.84 a kernel of your own is a recipe of your own beside the declaration, named on the `package linux` line
with its SHA-256. The recipe below is the recipe of the base with one change: a third source, your own list of
options, merged after the options of ConfOS and checked like them. The two files belong in the folder of the
candidate declaration, `/data/confos/kernel/`. The system has no editor, so write them on the host, in a folder
`kernel` (with `cat > kernel/my-hardware.config << 'EOF'` and the lines below, ended by a line `EOF`; the same for the
recipe), and send the folder to the running system, as section 11.1 sends files:

```
tar -c kernel | ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@127.0.0.1 \
  'tar -x --no-same-owner -C /data/confos'
```

"Living in ConfOS", section 3.6, performs every one of these steps, with a list of options for a virtual machine.

`/data/confos/kernel/my-hardware.config` (an example: an Intel Ethernet controller, and the configuration readable at
`/proc/config.gz`):

```
# My computer: options on top of the ConfOS kernel configuration.
# An Intel gigabit Ethernet controller (example), and the configuration readable at /proc/config.gz.
CONFIG_E1000E=y
CONFIG_IKCONFIG=y
CONFIG_IKCONFIG_PROC=y
```

`/data/confos/kernel/linux.recipe` (replace the checksum of `my-hardware.config` with the one `sha256sum` prints for
your file):

```
name: linux
version: 7.3.4
source: linux-7.3.4.tar.xz b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f
source: files/linux adbc635945c2b7f12e9b00b4e65bfd4277650fccfbc67d9f83ac36aa02c62fa0
source: my-hardware.config 6995ec4066dd8c766325c701d19804d43d542c9166b6573453b4ecdcfd8ad7cd
needs: bc flex bison elfutils openssl perl
option: strip=no
build:
make mrproper
make defconfig
scripts/kconfig/merge_config.sh -m .config $SOURCES/linux/confos.config $SOURCES/my-hardware.config
make olddefconfig
# every requested line must have survived the resolution of dependencies
cat $SOURCES/linux/confos.config $SOURCES/my-hardware.config | grep -v '^#' | grep . | while read -r line; do
  case $line in
    *=n) grep -qx "# ${line%=n} is not set" .config || ! grep -q "^${line%=n}=" .config ;;
    *) grep -qx "$line" .config ;;
  esac || { echo "kernel option not in effect: $line"; exit 1; }
done
make KBUILD_BUILD_TIMESTAMP="2026-01-01 00:00:00 UTC" KBUILD_BUILD_USER=confos KBUILD_BUILD_HOST=confos bzImage
release=$(make -s kernelrelease)
install -Dm644 arch/x86/boot/bzImage $DEST/boot/vmlinuz-$release
install -Dm644 .config $DEST/boot/config-$release
echo $release > $DEST/boot/kernel-release
```

The sources are found without copying anything: the kernel source is among the sources the system keeps
(`/system/sources`), `files/linux` is in the ConfOS tree the system keeps, and `my-hardware.config` lies beside the
recipe. Each is checked against the checksum of its `source:` line.

Then, as root on the running system, name the recipe on the `package linux` line of the declaration, check, and
apply:

```
cd /data/confos
sed -i "s|^package linux 7.3.4\$|package linux 7.3.4 kernel/linux.recipe $(sha256sum kernel/linux.recipe | cut -d' ' -f1)|" declaration.conf
grep '^package linux ' declaration.conf
confos check
confos apply
```

This was done on ConfOS 0.84 in a virtual machine with 4 processors on 29 November 2026, on the disk of section 10.2
(the files of `kernel/` as above):

```
package linux 7.3.4 kernel/linux.recipe 70318b7e61ff56d469b0deeab4acf484b5cb07e3aa4f3d85e1b82395a8ef82c1
OK 9a8f8570697e9e52715577e3c030d94332c113df42c29aa4ed87b8f0bb4be106 72 lines
APPLYING 9a8f8570697e9e52715577e3c030d94332c113df42c29aa4ed87b8f0bb4be106
building linux 7.3.4 from /data/confos/work/recipes/linux/linux.recipe
installed linux-headers-7.3.4
...
SELECTED 9a8f8570697e9e52715577e3c030d94332c113df42c29aa4ed87b8f0bb4be106; restarting; after the restart `confos status` prints APPLIED 9a8f8570697e9e52715577e3c030d94332c113df42c29aa4ed87b8f0bb4be106
```

`confos apply` built the kernel inside the system, made the new generation and restarted into it; from the first of
these commands to the restart it took 6 minutes 54 seconds. After the restart:

```
$ confos status
APPLIED 9a8f8570697e9e52715577e3c030d94332c113df42c29aa4ed87b8f0bb4be106
$ zcat /proc/config.gz | grep -E "^CONFIG_E1000E="
CONFIG_E1000E=y
$ confos show | grep "^package linux "
package linux 7.3.4 kernel/linux.recipe 70318b7e61ff56d469b0deeab4acf484b5cb07e3aa4f3d85e1b82395a8ef82c1
```

The running kernel has the option, and the declaration in force says which recipe made it. Before you write the disk
to your own computer (section 10.6), do this in the virtual machine with your own list of options, so that the
disk you write already carries your kernel.

A firmware file goes the same way: put it beside the recipe, add a `source:` line for it, copy it in the build
commands into the folder named by `CONFIG_EXTRA_FIRMWARE_DIR` (for example
`install -Dm644 $SOURCES/brcmfmac43602-pcie.bin firmware/brcm/brcmfmac43602-pcie.bin` before `make ... bzImage`),
and name it in your options.

### An example: one laptop

This is an example of the method, not a rule. The ConfOS tree holds the list of options prepared for one laptop,
a MacBook Pro 13" of early 2015 (`files/linux/laptop-mbp12.config`, explained in `HARDWARE.md`). It was made by the
method above:

| Device | Driver | Options |
|---|---|---|
| SSD | ahci | `CONFIG_SATA_AHCI` |
| graphics and console | i915, simpledrm, fbcon | `CONFIG_DRM_I915`, `CONFIG_DRM_SIMPLEDRM`, `CONFIG_FRAMEBUFFER_CONSOLE` |
| keyboard | hid-apple over USB | `CONFIG_HID_APPLE`, `CONFIG_USB_HID`, `CONFIG_USB_XHCI_HCD` |
| touchpad | bcm5974 | `CONFIG_MOUSE_BCM5974` |
| fans, sensors | applesmc | `CONFIG_SENSORS_APPLESMC` |
| battery, charger | ACPI | `CONFIG_ACPI_BATTERY`, `CONFIG_ACPI_AC` |
| Wi-Fi (Broadcom BCM43602) | brcmfmac | `CONFIG_BRCMFMAC`, `CONFIG_BRCMFMAC_PCIE`, `CONFIG_CFG80211`, and the firmware file `brcm/brcmfmac43602-pcie.bin` built in |
| Bluetooth (Broadcom BCM20703A1) | btusb | `CONFIG_BT_HCIBTUSB`, `CONFIG_BT_HCIBTUSB_BCM`, `CONFIG_BT_BCM` |

Every option of this list survives `make olddefconfig` on Linux 7.3.4; a kernel with it has been built but not yet
booted on that laptop.

## 10.5 What Wi-Fi and Bluetooth need

A driver lets the kernel talk to the chip. Using a wireless network needs more:

- **Wi-Fi.** The driver and its firmware (above), and the kernel's wireless interface (`CONFIG_CFG80211`). To join
  a protected network a program must do the authentication (WPA2 or WPA3), and a network that gives addresses by
  DHCP needs a DHCP client. The usual programs for this are wpa_supplicant (which needs the netlink library libnl)
  and a DHCP client such as dhcpcd. Saved networks are settings, so on ConfOS they are lines of the declaration.
- **Bluetooth.** The driver (`btusb` and the support of the chip's maker), often a firmware file, and in user space
  the BlueZ programs (`bluetoothd`, `bluetoothctl`), which need D-Bus and GLib; GLib's build needs meson and ninja.
  Pairings are settings, so they too are lines of the declaration.

**None of these programs is in the base of ConfOS 0.84.** The base keeps only what the system needs to boot, apply
its declaration, build its own packages and pass its checks, and a virtual machine has no radio. Since 0.82 the
lines are part of ConfOS (section 9.6): `wifi IFACE FILE SHA256` for the saved networks of an interface and
`network IFACE dhcp` for an address given by the network. The programs come in as packages of your own, by recipes
beside the declaration as the kernel above: libnl, wpa_supplicant and dhcpcd; *Living in ConfOS* gives their recipes
and the whole way, which was observed in a virtual machine with the simulated radios of `CONFIG_MAC80211_HWSIM`.
Bluetooth has no line yet.

## 10.6 Writing the disk to a real computer

To run ConfOS on a computer instead of a virtual machine, write the raw disk onto one of the computer's disks, from
the host or from a live system, as root:

```
lsblk -o NAME,SIZE,MODEL
dd if=$HOME/confos-packages/confos.raw of=/dev/sdX bs=4M status=progress && sync
```

**This erases the whole disk `/dev/sdX`.** Use `lsblk` to be sure which disk it is: name, size and model. The disk
must hold at least 20 GiB; ConfOS uses the first 20 GiB of it.

The computer must start by UEFI: the disk boots from `EFI/BOOT/BOOTX64.EFI` on its first partition, the file a UEFI
firmware starts from a disk chosen in its boot menu. Start the computer, choose the disk in the firmware's boot menu,
and the system starts. The kernel writes its messages to the screen as well as to the serial port
(`console=tty0 console=ttyS0,115200` in the boot entry), and a login prompt is kept on the first virtual terminal and
on the serial port; log in there with an account that has a `password` line, or over the network with your key.

Writing to a real computer and booting it has not yet been observed for ConfOS 0.84 (nor for 0.81 to 0.83).

# 11. The end

## 11.1 The system builds itself

The last step shows that the system you built is complete: inside the running ConfOS, with the law in force, every
one of its 63 packages is built again from the same sources and the same recipes, with the system's own tools and
nothing else. A system that can do this needs no other computer to change or repair any of its programs.

The build is a person's own work with code: configure scripts, compiled test programs, makefiles. Outside an opened
folder all of that is refused, so the rebuild runs inside one. `declarations/law.conf` opens `/home/tester/build`
for it. On the running system of chapter 10, add the line to the candidate and apply it, as root:

```
echo 'open /home/tester/build' >> /data/confos/declaration.conf
confos check
confos apply
```

When the computer has restarted and `confos status` prints `APPLIED` with the identity that `confos check` printed,
`confos show | grep '^open'` shows the line, and the folder exists and belongs to `tester`.

On the host, gather three things in one folder: the ConfOS tree, the sources, and the 63 package files of chapter 8,
which the rebuild compares its own packages with. Then copy them into the opened folder over SSH (the SSH server of
ConfOS has no file transfer of its own, so `tar` carries them):

```
mkdir -p $HOME/confos-rebuild/orig
cp -r $CONFOS $HOME/confos-rebuild/tree
cp -r $SRC $HOME/confos-rebuild/sources
cp $HOME/confos-packages/*.confpkg $HOME/confos-rebuild/orig/
tar -C $HOME/confos-rebuild -chf - tree sources orig | \
  ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null tester@127.0.0.1 \
  'tar -x -C /home/tester/build'
```

Then, as the ordinary account `tester`, in its confined session:

```
ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null tester@127.0.0.1 \
  'cd /home/tester/build && tree/scripts/rebuild-inside.sh /home/tester/build/tree /home/tester/build/sources /home/tester/build/orig /home/tester/build/out $(nproc)'
```

`rebuild-inside.sh TREE SOURCES ORIGINAL-PACKAGES OUT JOBS` goes through `recipes/ORDER` and, for each recipe, runs
`confpkg build` with the system's own compiler and tools, writing the new package into `OUT/packages`. Then it
compares the new package with the one you built in chapter 8 and writes one line into `OUT/REBUILD.tsv`: the
package, whether it was rebuilt, whether the bytes are identical, and the difference when they are not. It prints
`== NAME-VERSION start` and `== NAME-VERSION done` for every package and ends with `== rebuild complete`. A rebuild
that stopped can be started again: packages already in the table are skipped.

On the computer of the recorded builds the rebuild of 0.81 took 35 minutes 52 seconds in a virtual machine with 4
processors, about 54 BU; with 12 processors the same rebuild of 0.80 took 26 minutes 49 seconds. The rebuild of
0.84 took 42 minutes 1 second with 4 processors, while three other virtual machines shared the processors of the
computer. Count on more than an hour on a computer with fewer cores, and give the virtual machine at least 8 GB of memory (`boot.sh DISK
PORT 8192 LOG`, with `CPUS=4` or more).

When it has finished:

```
$ tail -n +2 out/REBUILD.tsv | cut -f2 | sort | uniq -c
     63 yes
```

The first line of the table is its header (`package rebuilt identical cause`), which `tail -n +2` leaves out; each
other line is one package.

Every package was rebuilt. None of them is identical byte for byte to the package of chapter 8, and it need not be.
"The same result" in ConfOS means what a line names: the source and the recipe, not identical bytes. The fourth
column of your table names how many lines of the passport differ and the file that shows them,
`out/diffs/NAME.diff`; the causes found for the recorded rebuild are written in `REBUILD-LAW.tsv` of the ConfOS
tree. Every file of a package built by `tester` belongs to account 1000 instead
of root, and the passport records other packages present at build time (the `built-with` line). With those two set
aside, 47 packages have identical files, and 16 differ in some files, for causes such as the name of the build folder
written into debugging information, the time written into a static library, or a configure script that answered a
question differently inside the new system than inside the bootstrap root. These counts compare with the packages built in chapter 8. `REBUILD-LAW.tsv` compares with the release packages:
38 rows say “every file identical in content and mode”; 25 others differ.

Nothing of this ran outside the opened folder. Remove the line `open /home/tester/build` and apply, and the folder
is an ordinary folder of data again: the script and everything it would run are refused like any other saved file.

## 11.2 What now

You have a ConfOS that you built from source, a declaration that is its law, and a system that can rebuild itself.
From here on, every change of the computer is a change of the declaration: a program is a `package` line (with a
recipe of your own when it is not in the base), an account is an `account` line, a place for your own code is an
`open` line, and an update is a new `base` line with the new versions. Apply, and the computer is what the
declaration says.

The second book, *Living in ConfOS*, is about this daily life: writing and keeping a declaration, adding programs and
accounts, the network, working in an opened folder, updating the system, and what to do when the system refuses.

## 11.3 Resources

- **A way around the law.** If you find a way to install, configure or run something on ConfOS that no line of the
  declaration records, without breaking in the sense of section 9.13, that is a defect of the system. Report it with
  the release, the declaration (or its identity and the lines that matter), and the exact commands and their output.
  The checks of ConfOS treat such a report as a case: it is repaired in the system, never in the case, and the repair
  is a new release.
  Report it at <https://github.com/confos-org/confos/issues>.
- **The records of the checks.** The cases and the programs that perform them are public at
  <https://github.com/Yakyman/configuration-as-law>, in the folder `confos-check-v5`; the reports of complete runs 1
  to 6 and of the check of 0.84 are in the folder `records-confos-v5` of the same repository.
- **The site** of ConfOS is <https://confos.org>; the ConfOS tree is <https://github.com/confos-org/confos>.

# Appendix A. Terms

The words of *What is ConfOS* come first; they have the same meaning in that text and in both books. The terms of
this book follow.

## The words of ConfOS

Imperative
:   A way of managing a computer by commands given one after another. The computer is the sum of what was done to
    it.

Declarative
:   A way of managing a computer by a description of it. The system brings the computer to the description.

Declaration
:   The text that describes the computer: what is installed on it and how it is set up. It may consist of several
    files; the description is one.

Line
:   One statement of the declaration. It names one thing: a package, an account, a setting, a rule, an opened folder.

Apply
:   Bring the computer into conformity with the declaration. ConfOS does it with `confos apply`, which builds a new
    root from the lines and restarts the computer into it.

In force
:   The declaration that the system applied last and reported as successful. It is the law of the computer.

Recipe
:   A text file that says how one program is built from its source: the source and its checksum, the packages
    needed to build it, and the commands.

Package
:   A file `NAME-VERSION.confpkg`: the files of one program and its passport. Installing it executes nothing.

Refuse
:   What the system does with a change past the declaration, or with code that no line records.

Opened folder
:   A folder named by an `open` line. Inside it, a person's own scripts and compiled programs run.

Data
:   Records that programs keep as they run, and a person's own material. They are not lines.

Breaking
:   Going around the system by force, with full superuser privileges and outside the system's tools. It is a
    violation by the person, not a property of the system.

## The terms of this book

Base
:   The packages of a release of ConfOS: 63 in 0.84. A program is in the base only if without it the system could
    not boot, apply its declaration, build its own packages or pass its checks.

BU
:   The unit of build time of this book: the time the package tool takes to build binutils in stage 3 on your
    computer (section 4.4).

Candidate
:   The declaration that the next `confos apply` will apply: `/data/confos/declaration.conf` and the files it
    includes. It becomes the law when it is applied.

Confinement
:   The AppArmor profile `confos-session`, under which every session and every service runs, also as root: it lets
    a session run only recorded code and gives it no privilege that changes the computer (section 9.12).

Cross compiler
:   A compiler that runs on one system and makes programs for another. Stage 1 builds one for a target with a name
    of its own, so that nothing it compiles can take a library of the host by mistake (chapter 5).

Generation
:   What one application makes: the read-only image of the root, the kernel, the initramfs and the files of the
    declaration, kept on the system partition under the identity of the declaration (section 9.11).

Guard
:   The check that a program of the base makes before it reads a file as code: the file must lie in the image or in
    an opened folder. It is added to the source of the program by `files/guards/guard.py` when the package is built.

Host
:   The Linux computer on which ConfOS is built. No program of the host ends up in ConfOS.

Identity
:   The SHA-256 that names a declaration (section 9.2). `confos check` prints it for the candidate and `confos
    status` for the declaration in force.

Image
:   The read-only root of a running ConfOS (a squashfs file), made from the packages and the lines of the declaration
    and from nothing else.

New root
:   The folder in which the new system is built (`$LFS`), and which you enter with `chroot` from chapter 7 on. It is
    the workshop of the build; the system that boots is assembled anew from the packages.

Passport
:   The text inside a package that describes it: name, version, the sources and the recipe with their checksums, the
    packages present at build time, and every file with its mode, owner, size and checksum.

Recipe beside the declaration
:   A recipe of your own, named on a line `package NAME VERSION RECIPE SHA256` together with its checksum
    (section 9.3).

Stage
:   One of the three parts of the build: stage 1 on the host (chapters 5 and 6), stage 2 inside the new root
    (chapter 7), stage 3 the packages (chapter 8).

Store
:   The package files kept on the system partition, one for each `package` line of the declaration in force.

Tree
:   The ConfOS tree of a release: `recipes/`, `files/`, `tools/` and the rest. Its checksum, which `confpkg treesum
    FOLDER` prints, pins it in a line `base RELEASE FOLDER SHA256`.

# Appendix B. Dependencies

Every recipe needs the build set while it is built, and the build set is not repeated in its `needs:` line:
glibc, linux-headers, binutils, gcc, make, bash, coreutils, sed, grep, gawk, diffutils, findutils, tar, gzip,
xz, bzip2, patch, file and pkgconf (`FORMAT.md`). The list below gives, for every package in the order of
chapter 8, what its recipe needs beyond the build set, and which recipes need it in their turn. These are
needs at build time only; ConfOS has no dependencies at run time between `package` lines (section 9.3). The
list is made from the `needs:` lines of `recipes/`.

linux-headers-7.3.4
:   Needs: only the build set. Needed by: glibc.

base-files-0.84
:   Needs: only the build set. Needed by: no recipe names it.

iana-etc-20260805
:   Needs: only the build set. Needed by: no recipe names it.

glibc-2.44
:   Needs: linux-headers. Needed by: tzdata.

tzdata-2026c
:   Needs: glibc. Needed by: no recipe names it.

zlib-1.4
:   Needs: only the build set. Needed by: zstd, file, binutils, gcc, perl, openssl, curl, elfutils, python, util-linux, dropbear, sudo, squashfs-tools.

bzip2-1.0.8
:   Needs: only the build set. Needed by: file, perl, elfutils, python.

xz-5.8.4
:   Needs: only the build set. Needed by: zstd, file, elfutils, python, squashfs-tools, grub.

zstd-1.5.7
:   Needs: zlib, xz. Needed by: file, binutils, gcc, curl, elfutils, squashfs-tools.

file-5.48
:   Needs: zlib, bzip2, xz, zstd. Needed by: no recipe names it.

ncurses-6.6
:   Needs: only the build set. Needed by: readline, bash, python, procps-ng, util-linux.

readline-8.3
:   Needs: ncurses. Needed by: gawk, bash, python, nftables.

m4-1.4.21
:   Needs: only the build set. Needed by: flex, gmp, bison, libtool, autoconf.

bc-7.0.3
:   Needs: only the build set. Needed by: linux.

flex-2.6.4
:   Needs: m4. Needed by: apparmor, grub, linux.

pkgconf-3.0.5
:   Needs: only the build set. Needed by: no recipe names it.

binutils-2.47
:   Needs: zlib, zstd. Needed by: gcc.

gmp-6.3.0
:   Needs: m4. Needed by: mpfr, mpc, gawk, gcc, nftables.

mpfr-4.2.2
:   Needs: gmp. Needed by: mpc, gawk, gcc.

mpc-1.4.1
:   Needs: gmp, mpfr. Needed by: gcc.

libxcrypt-4.5.2
:   Needs: only the build set. Needed by: shadow, dropbear.

shadow-4.20.2
:   Needs: libxcrypt. Needed by: confos-boot.

gawk-5.4.1
:   Needs: readline, gmp, mpfr. Needed by: no recipe names it.

gcc-16.2.0
:   Needs: binutils, gmp, mpfr, mpc, zlib, zstd. Needed by: no recipe names it.

sed-4.10
:   Needs: only the build set. Needed by: no recipe names it.

bison-3.8.2
:   Needs: m4. Needed by: apparmor, grub, linux.

grep-3.12
:   Needs: only the build set. Needed by: no recipe names it.

bash-5.3
:   Needs: readline, ncurses. Needed by: no recipe names it.

libtool-2.6.2
:   Needs: m4. Needed by: apparmor.

perl-5.44.0
:   Needs: zlib, bzip2. Needed by: autoconf, automake, openssl, apparmor, linux.

autoconf-2.73
:   Needs: m4, perl. Needed by: automake, apparmor.

automake-1.18.1
:   Needs: autoconf, perl. Needed by: apparmor.

autoconf-archive-2026.11.11
:   Needs: only the build set. Needed by: apparmor.

openssl-4.0.3
:   Needs: perl, zlib. Needed by: curl, python, linux.

curl-8.23.0
:   Needs: openssl, zlib, zstd. Needed by: no recipe names it.

elfutils-0.195
:   Needs: zlib, bzip2, xz, zstd. Needed by: linux.

libffi-3.8.0
:   Needs: only the build set. Needed by: python.

mpdecimal-4.0.1
:   Needs: only the build set. Needed by: python.

python-3.14.10
:   Needs: zlib, bzip2, xz, libffi, openssl, ncurses, readline, mpdecimal. Needed by: confpkg, apparmor, confos, confos-boot.

confpkg-0.82
:   Needs: python. Needed by: confos.

coreutils-9.11
:   Needs: only the build set. Needed by: no recipe names it.

diffutils-3.12
:   Needs: only the build set. Needed by: no recipe names it.

findutils-4.11.0
:   Needs: only the build set. Needed by: no recipe names it.

gzip-1.14
:   Needs: only the build set. Needed by: no recipe names it.

make-4.4.1
:   Needs: only the build set. Needed by: no recipe names it.

patch-2.8.1
:   Needs: only the build set. Needed by: no recipe names it.

tar-1.35
:   Needs: only the build set. Needed by: no recipe names it.

procps-ng-4.0.7
:   Needs: ncurses. Needed by: no recipe names it.

util-linux-2.42.4
:   Needs: ncurses, zlib. Needed by: e2fsprogs, confos, confos-boot.

e2fsprogs-1.47.4
:   Needs: util-linux. Needed by: no recipe names it.

libmnl-1.0.5
:   Needs: only the build set. Needed by: iproute2, libnftnl, nftables.

iproute2-7.1.0
:   Needs: libmnl. Needed by: no recipe names it.

libnftnl-1.3.2
:   Needs: libmnl. Needed by: nftables.

nftables-1.1.7
:   Needs: libmnl, libnftnl, gmp, readline. Needed by: confos.

dropbear-2026.94
:   Needs: zlib, libxcrypt. Needed by: no recipe names it.

sudo-1.9.17p2
:   Needs: zlib. Needed by: no recipe names it.

apparmor-4.1.8
:   Needs: autoconf, automake, autoconf-archive, libtool, bison, flex, perl, python. Needed by: confos.

squashfs-tools-4.7.5
:   Needs: zlib, xz, zstd. Needed by: confos.

mtools-4.0.50
:   Needs: only the build set. Needed by: no recipe names it.

grub-2.14
:   Needs: xz, bison, flex. Needed by: confos-boot.

linux-7.3.4
:   Needs: bc, flex, bison, elfutils, openssl, perl. Needed by: no recipe names it.

confos-0.84
:   Needs: python, confpkg, apparmor, nftables, squashfs-tools, util-linux. Needed by: no recipe names it.

confos-boot-0.84
:   Needs: grub, python, util-linux, shadow. Needed by: no recipe names it.

# Appendix C. Licences

## The code of ConfOS

The code of ConfOS (the recipes, the tools `confpkg`, `confos` and `confos-assemble`, the files of the packages
base-files, confos and confos-boot, the guards and the scripts of the build) is under the MIT licence
(`SPDX-License-Identifier: MIT`). The licence of the text of this book is named at publication.

## The programs

Every other program keeps the licence its authors gave it; the licence files are in its source archive,
untouched, and ConfOS does not change them. The guards of ConfOS change the source of some programs at build
time (section 9.12); the changed programs remain under their own licences. The patches of section 3.3 are
under the licence of the program they patch. The licences below are written as
`sources.tsv` records them, and grouped by licence; each package is named once, by its main source.

GPL-3.0-or-later
:   readline-8.3, m4-1.4.21, binutils-2.47, gawk-5.4.1, sed-4.10, bison-3.8.2, grep-3.12, bash-5.3, autoconf-2.73, coreutils-9.11, diffutils-3.12, findutils-4.11.0, gzip-1.14, make-4.4.1, patch-2.8.1, tar-1.35, mtools-4.0.50, grub-2.14.

GPL-2.0-or-later
:   libtool-2.6.2, automake-1.18.1, iproute2-7.1.0, libnftnl-1.3.2, nftables-1.1.7, squashfs-tools-4.7.5.

BSD-2-Clause
:   file-5.48, bc-7.0.3, flex-2.6.4, mpdecimal-4.0.1.

MIT (ConfOS)
:   base-files-0.84, confpkg-0.82, confos-0.84, confos-boot-0.84.

LGPL-2.1-or-later
:   glibc-2.44, libxcrypt-4.5.2, libmnl-1.0.5.

GPL-2.0-only
:   linux-headers-7.3.4, linux-7.3.4.

ISC
:   pkgconf-3.0.5, sudo-1.9.17p2.

LGPL-3.0-or-later
:   mpfr-4.2.2, mpc-1.4.1.

MIT
:   libffi-3.8.0, dropbear-2026.94.

0BSD (parts GPL)
:   xz-5.8.4.

Apache-2.0
:   openssl-4.0.3.

Artistic-1.0-Perl OR GPL-1.0-or-later
:   perl-5.44.0.

BSD-3-Clause
:   shadow-4.20.2.

BSD-3-Clause OR GPL-2.0-only
:   zstd-1.5.7.

bzip2-1.0.6
:   bzip2-1.0.8.

curl (MIT-style)
:   curl-8.23.0.

GPL-2.0 (libapparmor LGPL-2.1)
:   apparmor-4.1.8.

GPL-2.0 (libraries LGPL-2.0/BSD/MIT)
:   e2fsprogs-1.47.4.

GPL-2.0-or-later (parts LGPL/BSD)
:   util-linux-2.42.4.

GPL-2.0-or-later / LGPL-2.1-or-later
:   procps-ng-4.0.7.

GPL-3.0-or-later / LGPL-3.0-or-later
:   elfutils-0.195.

GPL-3.0-or-later with Autoconf exception
:   autoconf-archive-2026.11.11.

GPL-3.0-or-later with GCC Runtime Library Exception
:   gcc-16.2.0.

LGPL-3.0-or-later / GPL-2.0-or-later
:   gmp-6.3.0.

MIT (data: public)
:   iana-etc-20260805.

PSF-2.0
:   python-3.14.10.

public domain
:   tzdata-2026c.

X11 (MIT-style)
:   ncurses-6.6.

Zlib
:   zlib-1.4.

The sources that only the update states of 0.84 use (`tzdata2026f.tar.gz`, `iana-etc-20261119.tar.gz`) have
the licences of the versions above.
