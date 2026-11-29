# Building ConfOS by hand

This is the order of the steps and the exact commands. Every step is a script of this tree that a
person runs on an ordinary Linux computer (the host); the scripts contain the commands and can be
read before they are run. The commands of the bootstrap follow the book Linux From Scratch 13.1
(chapters 4 to 8), reduced to the packages of `BASE.md`.

Nothing of the host ends up in the system: the host only compiles a temporary cross compiler and
temporary tools (stage 1); every package of the system is then compiled inside the new system's
own root with those temporary tools (stage 2 and 3), and the disk is made only from those packages.

## 0. What the host needs

- Linux on x86_64, about 30 GB of free disk, 8 GB of memory, root (for `chroot` and `mount`).
- The usual development tools of a host, as listed in Linux From Scratch 13.1, section 2.2: bash,
  binutils, bison, coreutils, diffutils, findutils, gawk, gcc and g++, grep, gzip, m4, make,
  patch, perl, python3, sed, tar, texinfo, xz.
- To boot the result: QEMU with KVM and UEFI firmware (OVMF).

The examples use these names; choose your own:

```
export CONFOS=$HOME/confos          # this tree (recipes/, scripts/, tools/, files/ ...)
export SRC=$HOME/confos-sources     # the source archive: every file named in sources.tsv
export LFS=/mnt/confos              # the new root, an empty folder on a disk with 30 GB free
export JOBS=$(nproc)
```

## 1. The sources

Download every URL of `sources.urls` into `$SRC` (or unpack the distributed source archive there)
and check every file against `sources.tsv`:

```
cd $SRC
while read -r url; do curl -fLO "$url"; done < $CONFOS/sources.urls
awk -F'\t' 'NR>1 {print $4 "  " gensub(/.*\//, "", 1, $3)}' $CONFOS/sources.tsv | sha256sum -c
```

Every line must say `OK`.

## 2. Stage 1: the cross compiler and the temporary tools (ordinary user)

As an ordinary user who can write to `$LFS`:

```
$CONFOS/scripts/stage1-cross.sh $LFS $SRC $JOBS
```

It builds, in `$LFS/tools`, binutils and gcc as a cross compiler for the target
`x86_64-lfs-linux-gnu`, installs the kernel headers and glibc into `$LFS`, and cross-compiles the
temporary tools (m4, ncurses, bash, coreutils, diffutils, file, findutils, gawk, grep, gzip, make,
patch, sed, tar, xz, binutils, gcc) into `$LFS`. The script ends with `== stage 1 complete`.
If it stops, fix the cause and run it again: finished steps are skipped (stamps in `$LFS/../stamps`).

## 3. Entering the new root (root)

From here on every command runs as root inside the new root. These are the mounts and the
`chroot` command; repeat them whenever you enter again (after a reboot of the host, for example):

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

To run a command inside (here written as `IN command`):

```
IN() { chroot $LFS /usr/bin/env -i HOME=/root TERM=$TERM PATH=/usr/bin:/usr/sbin LC_ALL=POSIX \
         MAKEFLAGS=-j$JOBS JOBS=$JOBS "$@"; }
```

## 4. Stage 2: the last temporary tools (inside)

```
IN /bin/bash /confos/scripts/stage2-chroot.sh
```

It creates the folders and the essential files of chapter 7 of the book, builds bison, perl,
Python and util-linux as temporary tools, and removes the cross compiler (`/tools`). It ends with
`== stage 2 complete`.

## 5. Stage 3: every package of the system (inside)

```
IN /bin/bash /confos/scripts/stage3-packages.sh
```

For each name in `recipes/ORDER`, in order, it runs
`confpkg build /confos/recipes/<name>.recipe --sources /sources:/confos --out /packages` and then
`confpkg install --root / /packages/<name>-<version>.confpkg`: the package is built with what is
installed so far and then replaces the temporary tool of the same name. The result is one file
`<name>-<version>.confpkg` per recipe in `/packages` (on the host: `$HOME/confos-packages`).
It ends with `== stage 3 complete`. If it stops, run it again: packages already built from the
same recipe are not built again. `stage3-packages.sh NAME` starts at NAME.

## 6. The disk (inside)

The disk is made from a declaration (`INTERFACE.md` section 5) and the packages it names, and from
nothing else. `declarations/base.conf` names the whole base and an account `tester`; it includes
`keys.conf`, which you write yourself with your public SSH key:

```
mkdir -p $HOME/confos-packages/decl
cp -r $CONFOS/declarations/* $HOME/confos-packages/decl/
echo "authorized-key root $(cut -d' ' -f1,2 $HOME/.ssh/id_ed25519.pub)"   >  $HOME/confos-packages/decl/keys.conf
echo "authorized-key tester $(cut -d' ' -f1,2 $HOME/.ssh/id_ed25519.pub)" >> $HOME/confos-packages/decl/keys.conf
IN python3 /confos/tools/confos-assemble /packages/decl/base.conf /packages /confos /sources /packages/confos.raw
```

The last line printed is `BUILT confos.raw identity <identity> packages 63`. The result is a raw
disk of 20 GiB (sparse) with three partitions (`INTERFACE.md` section 7). To put the system on a real
disk instead, write the file to it with `dd` (this erases that disk).

## 7. Boot

```
$CONFOS/scripts/boot.sh $HOME/confos-packages/confos.raw 2222 4096 serial.log &
ssh -p 2222 root@127.0.0.1
```

The serial console is written to `serial.log`; the lines `CONFOS READY <identity>` and
`CONFOS BOOT DONE 0.60` appear there when the system is up. Inside, `confos status` prints
`APPLIED <identity>`.

## 8. The system builds itself

Copy the source archive, this tree and the packages into a folder opened by an `open` line (for
example `declarations/law.conf` opens `/home/tester/build`), and run there, as the account:

```
tree/scripts/rebuild-inside.sh TREE SOURCES ORIGINAL-PACKAGES OUT $(nproc)
```

It builds every recipe with the system's own tools and writes `OUT/REBUILD.tsv` (the file `REBUILD.tsv` of this tree is the one of the release).
