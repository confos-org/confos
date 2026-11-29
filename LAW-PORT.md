# The Law of the stand on the new base

Every component of the layer of the stand (ConfOS release 0.55, the layer on top of Debian 13 that the sixth paper
reports; 331 files outside
`evidence/`) with its verdict: **moves as it is**, **moves changed** (what changes), or **leaves**
(tied to Debian, or to a program that is not in the base). File:line references are to the source tree of that release.
Section 0 says what release 0.60 actually did; sections 1 to 4 are the inventory.

## 0. What moved into ConfOS 0.60

| stand | ConfOS 0.60 |
|---|---|
| `assemble.py` (parse, configure, execution_policy, root_image, disk) | `files/confos/confos` (`Declaration`, `render`, `session_policy`, `build_root`, `install_generation`) and `tools/confos-assemble` (the disk: `sfdisk`, `mformat`/`mcopy`, `mke2fs -d` instead of guestfish and qemu-img). Debian resolution (apt, snapshots, `.deb`) left; packages come from the confpkg store and are built from recipes when missing. |
| grammar | kept: `base`, `package` (now our package name and version, optionally with a recipe file), `account`, `group`, `authorized-key`, `file`, `compile`, `setting hostname/timezone/sysctl:`, `service`, `rule`. `base` gains a second form, `base RELEASE FOLDER SHA256` (a release tree the person brings: the system update, in place of the stand's `snapshot` T0/T1/T2). New: `include`, `password`, `setting locale`, `network`, `open`. Left: `snapshot`, `pip`, `npm`, `flatpak`, `appimage`, `container`, `user-unit`, `linuxgsm`, `radio-fixture`, `network` (Wi-Fi JSON), `bluetooth-pair`, `setting module:`. |
| `confos` (status, apply, boot-prepare, supervise, services) | moved changed: busybox calls replaced by writes to `/proc/sys`, `aa-exec` by writing `/proc/self/attr/apparmor/exec` (Python) and `confos-enter` (C, in `confos-init`), `reboot -f` by `reboot` of our process 1, `/state` by `/data/confos`; opened folders are bound with `exec`; `build-root` exists only as a function (not reachable from a session). |
| `early-init` (busybox initramfs) | replaced by `files/confos-boot/initramfs-init.c`, one static program (no modules, no busybox). |
| `runtime-init` | became `/etc/rc.boot` of our process 1 (`files/confos-boot/init.c`): the same mounts (all writable places `noexec`), boot-prepare, the profile, the supervisor, dropbear in `confos-session`; console prompts are confined too (the stand had no console prompt). Radio and systemd branches left. |
| `package-boot.py` (Debian GRUB) | `grub-mkimage` in the recipe of confos-boot, from our GRUB 2.12. |
| `code-file-policy.h` | `files/guards/confos-code.h`, one change: a file on any mount without `noexec` passes (opened folders are writable). |
| guards for bash, python, perl, gawk, sed, make, curl, pdb | `files/guards/guard.py`, applied in the recipes; anchors re-checked for bash 5.3, Python 3.13.7, Perl 5.42.0, gawk 5.3.2, sed 4.9, make 4.4.1, curl 8.23.0. New guards: m4, bc/dc, mksquashfs pseudo files, `confpkg build`. dash, mawk, busybox, git, node, nvim, luajit, mpv, ed, OpenSSH, LibreOffice: left (not in the base). |
| `authorized-key` → `~/.ssh/authorized_keys` bound read-only | dropbear patched to read only `/etc/dropbear/authorized_keys/<account>`. |
| recording tools (apt, pip, npm, flatpak, podman, nmcli, visudo, configuration commands) | left: on ConfOS 0.60 the system's tools refuse instead of recording a line (version 5, 6.2 difference 1 allows either). |

## 1. Components

### 1.1 Documents and release bookkeeping

| Component (files) | What it does | Verdict | Reason |
|---|---|---|---|
| `INTERFACE.md`, `DECLARATION.md`, `CHOICES.md`, `CHANGES.md`, `CODE-READERS.md`, `README.md`, `RELEASE.md`, `VERSION` | Contract (build/boot/apply/status), grammar, per-release choices, change log, coverage of code readers. | moves changed | Content is revision history on Debian (snapshots, `.deb` components, apt/pip/npm/flatpak/podman recording). Keep the contract (edit `/state/declaration.conf`, `sudo confos apply`, `APPLIED SHA256`, disk layout INTERFACE.md:462-488); rewrite the rest for confpkg. |
| `BINARIES.tsv`, `SHA256SUMS`, `archive-members.txt`, `archive-members.py`, `archive-source.sh`, `pinned-inputs.tsv`, `check-runtime-source-package.py` | Lists and checksums the files of the source archive and the third-party inputs; refuses a stale runtime package. | moves changed | Mechanism is generic; contents name `.deb` packages, Debian `.dsc`, the Flatpak/AppImage inputs. `check-runtime-source-package.py` checks a `.deb`. |
| `interpreter-source.sha256`, `busybox-source.sha256`, `tools-source.sha256`, `git-source.sha256`, `node-source.sha256`, `nvim-source.sha256` | Checksums of the Debian source packages / upstream trees the guards were built from. | leaves | Debian `.dsc`/`.debian.tar.xz` files; on the new base the checksums live in `sources.tsv` and recipes. |
| `evidence/**` (170 logs/JSON) | Records of the stand's runs cited by the docs. | leaves | Records of Debian images; reference only, not part of the new system. |
| `packages/`: `confos-boot_0.55_amd64.deb.sha256`, `confos-runtime_0.55_all.deb.sha256`, `confos-code-readers_0.55_amd64.deb.sha256`, `confos-initramfs_0.55+20260801T000000Z_amd64.deb.sha256`, `confos-initramfs_0.55+20261001T000000Z_amd64.deb.sha256`, `confos-initramfs_0.55+20261123T000000Z_amd64.deb.sha256` | Checksums of the four own `.deb` components. | leaves | `.deb` archives (confos-boot, -runtime, -code-readers, -initramfs). |
| `examples/development.conf`, `examples/recorded.sh` | Minimal declaration and a recorded script. | moves changed | `snapshot`, `package cron 3.0pl1-197` are Debian; `account`, `authorized-key`, `file`, `setting`, `service`, `rule` lines work as written. `recorded.sh` moves as it is. |

### 1.2 Assembly (`assemble.py`, by function) and build entry points

| Component (files) | What it does | Verdict | Reason |
|---|---|---|---|
| `build.sh` | `python3 assemble.py DECLARATION OUTPUT.qcow2`. | moves as it is | Plain wrapper. |
| `assemble.py:23-67` `run`, `put`, `compatibility_links` | Runs tools (guestfish under 6 slot locks), writes files, makes libc6-i386 links. | moves changed | Slot logic is for `guestfish` (gone, see `disk`). `compatibility_links` (libc6-i386 postinst) leaves. |
| `assemble.py:69-179` `parse` and validators | Parses the declaration (shlex, arities, identities, base/snapshot, hostname, accounts, groups, modules). | moves changed | Grammar core stays. Debian-specific: package name/version regex 155-157, reserved `_apt`/UID 42 (81,108-109), `snapshot` required (174-176), kinds that leave (pip, npm, flatpak, container, user-unit, linuxgsm, radio rows, `setting module:`). |
| `assemble.py:181-211` `base_package` | Finds/builds the four own `.deb` and checks checksum, `dpkg-deb -f` fields. | moves changed | `dpkg-deb -f` and `.deb` naming → confpkg; builders it calls (package-base/boot/initramfs/readers) change or leave. |
| `assemble.py:213-278` `packages` | Resolves the closure with `apt-get update`, `--simulate install`, solver 3.0 retry, `--download-only`; checks against `components/<snapshot>.txt`. | leaves | apt-get, Debian archive snapshots, `.deb`. Replaced by the confpkg resolver over our recipes. |
| `assemble.py:280-305` `payload` | `dpkg-deb -x` each package, records owner/mode/sha of every member, writes `/var/lib/dpkg/status`. | moves changed | Unpack confpkg archives instead; keep the ownership map (needed by `squashfs_ownership`); no dpkg status (but `root_image` reads it, 625-627). |
| `assemble.py:307-335` `squashfs_ownership` | Writes the mksquashfs pseudo file preserving archive owners and declared `UID:GID`. | moves as it is | Only needs the ownership map and mksquashfs (squashfs-tools in base). |
| `assemble.py:337-515` `configure` | Directories, usr-merge links, passwd/shadow/group, identity, hostname, keys, settings, services, rules, file lines, CA bundle, home mounts list, Flatpak/containers/user-units, command links. | moves changed | Remove: busybox aliases 348-354 (`sh`, `vi`, `wget`, `awk`, `reboot`…), `_apt` 355, LibreOffice registry 460-464, `modules.json` 467-474 (no modules), flatpak/containers/user_units/games calls, pip/npm/flatpak/podman links 511-515. CA bundle 455-459 assumes Debian `ca-certificates` layout. passwd/shadow/group, rules, services, file lines, home mounts stay. |
| `assemble.py:517-609` `execution_policy` | Generates AppArmor `confos-session` (ix for every image executable, m only in /usr,/lib,/lib64,/opt, writable areas rwkl, denials), appends radio and Flatpak profiles. | moves changed | Mechanism stays (apparmor_parser in base). Drop Debian/absent-program denials 548-579 (dpkg, apt, cron, pip, npm, systemd, podman, flatpak), radio fragment 605, Flatpak profile 606-609. |
| `assemble.py:611-646` `root_image` | Orders the assembly: packages, payload, reader overrides, configure, installers, policy, squashfs. | moves changed | Reads `/var/lib/dpkg/status` (625-627) for reader overrides; `visudo -c` in chroot (633) stays (sudo has visudo). |
| `assemble.py:648-659` `packaged_kernel`, `initramfs` | Checks one kernel release under `/usr/lib/modules` matches `confos-initramfs`; copies its initramfs. | moves changed | No `/usr/lib/modules` on a kernel without modules; kernel + initramfs come from our packages. |
| `assemble.py:661-666` `boot_config` | Writes `boot.cfg`: `linux …/vmlinuz … security=apparmor apparmor=1 confos.generation=ID`, `initrd`. | moves as it is | GRUB 2.12 syntax; AppArmor built into the kernel. |
| `assemble.py:668-740` `disk` | Builds system/data/EFI trees, tars them, `qemu-img create` 20G, partitions and fills with `guestfish`. | moves changed | `guestfish` (libguestfs) and `qemu-img` → raw image + `sfdisk` (util-linux), `mkfs.ext4 -d` (e2fsprogs), `mformat`/`mcopy` (mtools), `dd`; layout (GPT, CONFOS-SYSTEM, CONFOS-DATA) kept. Base-packages list of `.deb` (679-688) changes. |
| `installer-chroot` | Mounts proc/dev and chroots with a fixed environment for staged tools. | moves as it is | mount/chroot/env from util-linux and coreutils. |
| `installers.py:16-58` `run_in_root`, `source_bytes` | Runs a tool inside the candidate root in a private mount/PID namespace (`unshare`), temporary exec bind `/run/confos-installer-root`; checks inputs. | moves as it is | unshare/mount/chroot are in util-linux/coreutils. |
| `installers.py:80-116` appimage | Checks a type-2 AppImage, `unsquashfs` to `/opt/confos/appimages/SHA`, writes a launcher. | moves changed | unsquashfs is in base; launcher uses `/bin/sh` (bash). Drop the Neovim override call (`appimage_readers`). Whether AppImages are wanted is a base decision. |
| `installers.py:117-132`, `155-227` flatpak, pip, npm | Native `flatpak install --bundle`, `pip3 install --no-index`, `node …/npm-cli.js ci`. | leaves | flatpak, pip (python3-pip), node/npm not in base. |
| `installers.py:134-153` compile | Compiles one C file with the staged `gcc` and a whitelist of flags. | moves changed | Stand needs Debian `gcc`/`libc6-dev` packages (DECLARATION.md:359); gcc 15.2 + glibc are in base. |

### 1.3 Boot and runtime

| Component (files) | What it does | Verdict | Reason |
|---|---|---|---|
| `boot-grub.cfg` | EFI config: search label CONFOS-SYSTEM, `configfile /boot.cfg`. | moves as it is | Pure GRUB script. |
| `package-boot.py`, `boot-components.txt` | Builds `BOOTX64.EFI` with `grub-mkstandalone` from Debian GRUB 2.12-9+deb13u4 `.deb`s in an `unshare` chroot; packs `confos-boot` `.deb`. | moves changed | apt-get/dpkg-deb (52-72,123) and the Debian GRUB lock leave; `grub-mkstandalone -O x86_64-efi --modules=…` (93-94) is the same with our GRUB 2.12. |
| `early-init` | Initramfs `/init`: mounts proc/sys/dev, `modprobe` virtio/ext4/loop/squashfs, mounts `/system` ro, loop-mounts `generations/ID/root.sqfs`, `switch_root`. | moves changed | `modprobe` (6) goes (drivers built in); runs under busybox `sh` (no busybox): needs bash+util-linux `mount`/`switch_root` with libs, or our own C program. Generation logic 9-20 stays. |
| `package-initramfs.py` | Builds the initramfs from Debian kernel/busybox/kmod `.deb`s: busybox applets, `depmod`, `cpio -H newc`, packs `confos-initramfs` `.deb`. | moves changed | apt-get, dpkg-deb, busybox, kmod `depmod`, `cpio` all absent. Needs a newc writer (e.g. kernel `usr/gen_init_cpio` or a few lines of Python) and no module indexes. |
| `runtime-init` (installed as `/usr/sbin/init`, package-base.py:40) | Mounts tmpfs/noexec areas, `/state`, `/home` bind, network, `confos boot-prepare`, loads AppArmor, starts radio, supervisor, dropbear in `confos-session`; or execs systemd. | moves changed | Becomes `/etc/rc.boot` of our init. Remove `modprobe virtio_net` (23), radio block (31-40), systemd branch (50-55). `aa-exec` (32,56) is not built (recipes/apparmor.recipe installs only libapparmor and apparmor_parser): replace with `aa_change_onexec()` or a write to `/proc/self/attr/apparmor/exec`. Mount lines 4-22 stay. |
| `boot.sh`, `slots.sh` | Host-side QEMU/OVMF launcher with 6 shared slot locks; harness helpers. | moves changed | Host tool, not in the image; OVMF path `/usr/share/OVMF/OVMF_CODE_4M.fd` (boot.sh) is a Debian host path. |
| `confos` `boot_prepare` (16-85) | Sets hostname/sysctls, loads modules, loads nft rules, checks accounts, creates homes, binds declared home files read-only, prepares games/containers, prunes old generations. | moves changed | `busybox hostname`/`busybox sysctl` (18,20) → coreutils `hostname` (recipes/coreutils.recipe:7) / procps `sysctl`; `modprobe` (25) leaves; `games`/`containers` (73-76) leave; nft and binds stay. |
| `confos` `supervise` (87-109), `services`, `rules`, `status` (111-133) | Minimal service manager (`service` lines) under `aa-exec -p confos-session`; status prints `APPLIED SHA256`. | moves changed | Only `aa-exec` (98) changes; `status`, `rules` (`/usr/sbin/nft list ruleset`) move as they are. |
| `confos` `kernel_log` (122-125) | Root-only kernel log. | moves changed | `busybox dmesg` → util-linux `dmesg`. |
| `confos` `apply`, `apply_candidate` (135-207) | Freezes the candidate in `/state/staging`, `assemble.root_image`, writes generation, atomically replaces `boot.cfg`, `reboot -f`. | moves changed | Logic stays. `reboot -f` (207) was a busybox applet; util-linux has no `reboot`: needs our init's reboot or `reboot(2)`. |
| `confos` `systemd_ready`, `radio_inspect` (209-217) | systemd readiness; radio inspection. | leaves | systemd; radio stack (see 1.6). |
| `code-file-policy.h` | The single guard predicate (see Mechanisms). | moves as it is | Pure C/POSIX + `/proc/self/attr/current`. Check the label file under LSM stacking (`/proc/self/attr/apparmor/current`). |
| `base-defaults.json`, `package-base.py` | Fixed defaults (passwd, sudoers, pam.d, profile…) and the `confos-runtime` `.deb` with all runtime modules, `/usr/sbin/init`, command entries. | moves changed | `dpkg-deb --build`, `Replaces:` (package-base.py:58-64) → confpkg recipe. Drop `/etc/pam.d/*` (sudo without PAM), `_apt`, sudoers line for `systemctl-query`, pip `__main__` override (50-51). |
| `optional_readers.py` | At assembly, replaces a selected Debian package's file by a guarded payload from `reader-overrides/manifest.json`, or patches bytes in place (LibreOffice). | leaves | Keyed by Debian package name, Debian release, original Debian checksum, read from dpkg status. On a source-built base the guard is in the recipe's patch. |
| `appimage_readers.py`, `nvim-appimage-entry` | Replaces files inside one exact AppImage (Neovim 0.10.4) by guarded ones; launcher entry. | leaves | Neovim not in base; only that AppImage has an override. |

### 1.4 Recording tools (a built-in tool writes a line, `RECORDED SHA256`)

| Component (files) | What it does | Verdict | Reason |
|---|---|---|---|
| `recording.py` | `apt`/`apt-get` request → `package` lines via native apt simulation; `commit()` atomic fsynced text replacement; link check. | moves changed | apt part (39-130,162-180) leaves; `commit()` (131-161) and the lock/authority pattern move to a confpkg recorder. |
| `apt-command` | `/usr/local/bin/apt{,-get}` entry. | leaves | apt. |
| `language_recording.py`, `language-query` | pip/npm request recording; pip/npm inspection. | leaves | pip, npm, node. |
| `flatpak_recording.py`, `flatpak-command` | Flatpak bundle recording; run declared refs. | leaves | flatpak. |
| `podman_recording.py`, `podman-command` | Podman pull/rmi recording; read-only run of recorded images. | leaves | podman. |
| `configuration_recording.py`, `configuration-command` | Records hostnamectl/timedatectl/sysctl/systemctl/useradd/usermod/userdel/groupadd/groupdel/modprobe requests as `setting`/`account`/`group`/`service` lines; finite query forwarding. | moves changed | shadow tools and procps `sysctl` exist; `hostnamectl`/`timedatectl`/`systemctl` names are systemd's (no native program to forward queries to); `modprobe` part leaves; `systemctl --user` part leaves. |
| `nft-query`; `nft-recording-query-draft` (byte-identical copy) | `nft list` broker; records `add/delete rule inet confos input tcp dport` as `rule` lines. | moves as it is | nftables in base; the draft copy is redundant. |
| `visudo-command`; `visudo-recording-command-draft` (pre-0.49 path `/usr/lib/confos/native/visudo`) | Records one `/etc/sudoers.d/NAME` snippet as a `file` line; native visudo/editor confined. | moves changed | `aa-exec` (13). visudo needs an editor (`SUDO_EDITOR`/`VISUAL`/`EDITOR`, line 10): no vi in base. The draft copy leaves. |
| `nmcli-command`; `radio-recording-command-draft` (byte-identical) | Records a finite nmcli Wi-Fi request as a `network` line. | leaves | NetworkManager interface; radio stack absent. |

### 1.5 Guards: patches, builds, packaging (programs: see section 2)

| Component (files) | What it does | Verdict | Reason |
|---|---|---|---|
| `patch-bash-code.py` | Bash 5.2.37 source patch: `shell.c` script fd, `builtins/evalfile.c` (source/.), `input.c` parser input. | moves changed | Base has bash 5.3; use the anchors of `patch-flatpak-bash.py` (already written for Bash 5.3, `set_bash_input (void)`). Becomes a recipe patch. |
| `patch-flatpak-bash.py` | Same patch for Bash 5.3 (Flatpak runtime). | moves changed | Best starting point for bash 5.3 recipe; Flatpak context leaves. |
| `patch-python-code.py` | CPython 3.13.5: `PyFile_OpenCode`/`io.open_code`, `pythonrun.c` file runners, `.pyc` loader via `_io.open_code`. | moves changed | Python 3.13.7 (recipes/python.recipe:2) — anchors to re-check; `--enable-shared` means the patch also guards libpython (stand needed rev46 separately). |
| `patch-flatpak-python.py` | Same for CPython 3.14.9 (Flatpak runtime). | leaves | Flatpak runtime; base has 3.13. |
| `patch-perl-code.py` | Perl 5.40.1 `toke.c`: `lex_start`, `filter_read`, `filter_gets`. | moves changed | Perl 5.42.0 anchors to re-check; `useshrplib` (recipes/perl.recipe:12) puts the guard in libperl too. |
| `patch-tools-code.py` | dash `input.c`, mawk `scan.c`, gawk grammar/program files, GNU sed `-f`. | moves changed | gawk 5.2.1→5.3.2 and sed 4.9 parts move (anchors to re-check); dash and mawk parts leave (absent). |
| `make-code-policy.h`, `patch-make-code.py` | GNU make 4.4.1 makefile reads checked; stdin makefile kept in a sealed `memfd`. | moves changed | Same make 4.4.1 (recipes/make.recipe); becomes a recipe patch instead of a `dpkg-source` tree. |
| `git-code-policy.h`, `patch-git-code.py` | List of code-valued Git keys; check config descriptor before obeying them; refuse writing them. | leaves | git not in base. |
| `patch-node-code.py`, `patch-node-metadata.py`, `patch-node-startup.py`, `harden-node-bindings.py` | Node CJS/ESM/stdin/REPL, resolver `package.json`, snapshots/env/policy readers. | leaves | node not in base. |
| `patch-nvim-code.py`, `patch-luajit-code.py` | Neovim Vimscript/key-input/Lua readers; LuaJIT file loader (also used for mpv). | leaves | Neovim, LuaJIT not in base. |
| `patch-busybox-code.py`, `patch-busybox-vi.py` | BusyBox ash/awk/sed program inputs; vi `.exrc`. | leaves | busybox not in base. |
| `patch-curl-config-draft.py`; `build-curl-config-draft.py`, `prepare-curl-config-draft.py`, `probe-curl-config-draft.py`, `verify-curl-config-metadata-draft.py`, `curl-config-metadata-draft.json` | `tool_parsecfg.c` config-file check (curl 8.14.1 CLI); private build and probes. | moves changed | Patch idea moves to curl 8.23.0 recipe (source checksum assert line 14 changes). Build/probe scripts leave: `apt-get`, `dpkg-deb`, `dpkg-buildflags`, Debian libcurl. |
| `patch-pdb-gyp-draft.py` | `pdb.py` reads `.pdbrc` and gyp `input.py` reads `.gyp` via `_io.open_code`. | moves changed | pdb part moves (expected hash of 3.13.5 `pdb.py` changes); gyp part leaves (node-gyp absent). |
| `build-ed-reader-draft.py`, `build-ed-reader-guest-draft.py`, `prepare-ed-reader-draft.py`, `probe-ed-reader-guest-draft.py`, `run-ed-reader-guest-draft.sh`, `verify-ed-reader-abi-draft.py`, `ed-reader-metadata-draft.json`, `ed-root-probe-043.py` | GNU ed: check regular stdin before executing commands (`main_loop.c`). | leaves | ed not in base. |
| `build-ssh-reader-draft.py`, `build-ssh-reader-guest-draft.py`, `prepare-ssh-reader-draft.py`, `probe-ssh-reader-guest-draft.py`, `run-ssh-reader-guest-draft.sh`, `run-ssh-reader-root-draft.sh`, `prepare-ssh-component-044.py`, `ssh-root-controls-044.sh` | OpenSSH `readconf.c`: refuse unrecorded config files. | leaves | OpenSSH absent (dropbear's `dbclient` instead; whether it reads a saved config file is unclear — check). |
| `package-basic-guard.py`, `basic-guard.json`, `basic-guard-inputs.json`, `locate-basic-step.py`, `fetch-basic-library.py`, `test-basic-guard-unit.py`, `basic-macro-probe.py`, `test-basic-macros.sh`, `prepare-readers-054.py`, `inspect-lo-resolution-private.py`, `probe-lo-solver-private.py` | LibreOffice Basic switched off by a 3-byte binary patch of `SbiRuntime::Step` per Debian release. | leaves | LibreOffice not in base. |
| `build-native-readers.sh`, `package-code-readers.py`, `build-optional-readers.sh`, `package-optional-readers.py`, `build-tools-code.sh`, `extract-tools-sources.sh`, `prepare-tools-build-deps.py`, `normalize-reader-times.py`, `build-make-code.sh`, `build-busybox-vi.sh`, `build-busybox-vi-component.sh`, `package-busybox-vi-readers.py`, `prepare-readers-055.py` | Build guarded readers from Debian `.dsc` (`dpkg-source -x`) and pack/re-pack `confos-code-readers` `.deb`. | leaves | `dpkg-source`, `dpkg-deb`, Debian dependency roots. Replaced by patches inside our recipes. (`normalize-reader-times.py` idea — keep generated parser files newer than sources — may be reused.) |
| `build-git-code.sh`, `build-git-reader-component.sh`, `prepare-git-build-deps.py`, `package-git-readers.py`; `build-node-code.sh`, `node-build-inner.sh`, `prepare-node-build-deps.py`, `prepare-node-build-tree.py`, `package-node-readers.py`, `build-node-reader-component.sh`; `build-nvim-code.sh`, `build-nvim-reader-component.sh`, `package-nvim-readers.py` | Build and pack Git, Node, Neovim guards. | leaves | git, node, Neovim absent; apt/dpkg-deb. |
| `build-libpython-private.sh`, `libpython-debian-modules-private.py`, `libpython-guest-private-build.py`, `libpython-guest-private-cleanup.py`, `libpython-guest-private-probe.py`, `libpython-guest-private-run.sh`, `prepare-libpython-guest-private.py`, `prepare-libpython-046.py`, `build-libpython-fixture-046.py`, `probe-libpython-046.sh`; `build-libperl-private.sh`, `libperl-private-build-deps.py`, `libperl-private-config-paths.py`, `libperl-guest-private-build.py`, `libperl-guest-private-cleanup.py`, `libperl-guest-private-probe.py`, `libperl-guest-private-run.sh`, `prepare-libperl-047.py`, `build-libperl-fixture-047.py`, `probe-libperl-047.sh` | Separate guarded `libpython3.13.so`/`libperl.so.5.40` for Debian's optional library packages. | leaves | Needed only because Debian ships the library as a separate unpatched package; our shared builds carry the patch. |
| `embedded-python-probe.c`, `embedded-perl-probe.c`, `recorded-filename-reader.py`, `probe-recorded-filename-reader.py` | Test programs: embed libpython/libperl and run a saved file; a recorded custom reader. | moves as it is | Plain C/Python tests, useful against our shared libraries. |
| `patch-optional-identity-042.py`, `check-optional-identity-042.py`, `patch-native-config-draft.py`, `native-config-probe-042.py`, `prepare-readers-042.sh`, `build-readers-fixture-042.py`, `probe-readers-042.sh` | Original-checksum gate for overrides; denial of writes to `/var/lib/dpkg`, `/var/lib/apt`, `/var/spool/cron`. | leaves | dpkg/apt/cron stores and Debian override manifest. |
| `flatpak_readers.py`, `flatpak_profile.py`, `flatpak-profile.apparmor`, `package-flatpak-reader-overrides.py`, `flatpak-reader-candidate-manifest.json`, `build-flatpak-bash-compatible.sh`, `link-flatpak-bash-compatible.sh`, `build-flatpak-python-shared.sh`, `probe-flatpak-bash-compatible-abi.py`, `probe-flatpak-python-shared-abi.py`, `flatpak-bash-compatible-probes.sh`, `flatpak-python-shared-probes.sh`, `flatpak-readers-integration-probes.sh`, `prepare-flatpak-readers-039.sh`, `prepare-flatpak-readers-component-039.py`, `build-flatpak-readers-fixture-039.py`, `probe-flatpak-readers-039.sh`, `check-flatpak-readers-inheritance.py`, `test-flatpak-readers-module.py`, `check-other-export-049.py`, `check-other-export-049.sh`, `test-flatpak-recording.py` | Guarded Bash/Python replacing files of one Flatpak runtime commit; AppArmor `confos-flatpak`; x/m denial of original OSTree objects. | leaves | flatpak. |
| `patch-mpv-lua-stream-draft.py`, `patch-flatpak-mpv-js-stream-draft.py`, `patch-flatpak-app-ref41-draft.py`, `flatpak-app-ref41-draft.patch`, `test-flatpak-app-ref41-draft.py`, `build-flatpak-mpv-lua-draft.sh`, `build-flatpak-mpv-js-candidate-draft.py`, `compile-flatpak-mpv-candidate-draft.py`, `fetch-flatpak-mpv-sdk-draft.py`, `fetch-flatpak-mpv-dev-sources-draft.py`, `fetch-flatpak-mpv-libplacebo-submodules-draft.py`, `prepare-flatpak-mpv-bluray-public-draft.py`, `prepare-flatpak-mpv-dependency-headers-draft.py`, `prepare-flatpak-mpv-ffmpeg-headers-draft.py`, `prepare-flatpak-mpv-js-integration41-draft.py`, `prepare-flatpak-mpv-language-headers-draft.py`, `prepare-flatpak-mpv-libplacebo-headers-draft.py`, `prepare-flatpak-mpv-package41-draft.py`, `inspect-flatpak-mpv-integration41-draft.py`, `probe-flatpak-mpv-complete-runtime-draft.py`, `probe-flatpak-mpv-js-candidate-draft.py`, `probe-flatpak-mpv-luajit-abi-draft.py`, `verify-flatpak-mpv-package41-draft.py`, `flatpak-mpv-app-overrides41-draft.json`, `flatpak-mpv-dev-sources-draft.json`, `flatpak-mpv-ffmpeg-headers-provenance.json`, `flatpak-mpv-libplacebo-headers-provenance.json`, `flatpak-mpv-lua-candidate-provenance.json`, `mpv41-app-probe.py`, `mpv41-original-alias-probe.py`, `build-mpv-fixture-041.py`, `prepare-mpv-041.sh`, `prepare-mpv-component-041.py`, `probe-mpv-041.sh` | mpv (Flathub `io.mpv.Mpv`) Lua and JavaScript script readers guarded. | leaves | flatpak, mpv. |

### 1.6 Programs and features that are not in the base

| Component (files) | What it does | Verdict | Reason |
|---|---|---|---|
| `containers.py` | Prepares rootless Podman stores and read-only image views at boot. | leaves | podman, newuidmap. |
| `user_units.py`, `systemctl-query`, `radio_systemd.py` | `user-unit` lines; systemd as PID 1; read-only systemctl broker. | leaves | systemd. |
| `games.py`, `game-common.cfg`, `game-server.cfg`, `game-packages.conf`, `prepare-game-bundles.py`, `prepare-game-sources.py`, `test-game.sh`, `test-game-sequence.sh`, `check-game-sequence.sh` | LinuxGSM + ET server install/update in staging. | leaves | LinuxGSM needs the Debian package list in `game-packages.conf` (bsdmainutils, …) and a 32-bit game. |
| `radio_declaration.py`, `radio_integration.py`, `radio_runtime.py`, `radio_inspect.py`, `radio-control-denials.apparmor`, `radio-trusted-profile.apparmor`, `radio-public-fixture/` (`README.md`, `packages.conf`, `radio-draft.conf`, `fixture.json`, `client.json`, `00AA01000000.info`, `00AA01010001.info`, `SHA256SUMS`), `build-radio-fixture-040.py`, `build-radio-fault-fixture-040.py`, `build-radio-flatpak-fixture-040.py`, `build-radio-lifecycle-fault-040.py`, `build-radio-recording-045.py`, `prepare-radio-040.sh`, `prepare-radio-component-040.py`, `prepare-radio-recording-045.py`, `probe-radio-040.sh`, `probe-radio-flatpak-040.sh`, `probe-radio-recording-045.sh`, `probe-radio-inspection.py`, `radio-flatpak-control-probe.py`, `radio-mutation-probe.py`, `radio-recording-private-probe.py`, `radio-lifecycle-private.py`, `radio-lifecycle-private.sh`, `radio-lifecycle-retry.py`, `radio-lifecycle-retry.sh`, `test-radio-declaration.py`, `test-radio-lifecycle.py`, `test-radio-runtime-draft.py`, `check-radio-component-inheritance.py` | Simulated Wi-Fi/Bluetooth (`radio-fixture`, `network`, `bluetooth-pair`). | leaves | `modprobe mac80211_hwsim`, hostapd, wpa_supplicant, iw, bluez/btvirt, dbus (radio_runtime.py) — none in base, and no modules. |
| `lock-components.py`, `base-roots.txt`, `components.txt`, `components/20260801T000000Z.txt`, `components/20261001T000000Z.txt`, `components/20261123T000000Z.txt` and their `.resolution.txt` | Resolves and pins the Debian base closure per snapshot with `apt-get --simulate`. | leaves | apt, Debian archive. Replaced by the recipe set and its versions. |
| `archive_sources.py`, `archive-sources.json` | Maps a `snapshot` to `snapshot.debian.org` sources lines. | leaves | Debian archive. |

### 1.7 Builder tests and probes

| Component (files) | What it does | Verdict | Reason |
|---|---|---|---|
| `smoke.sh`, `test-durability.py`, `test-updates.sh`, `check-dtest-build-049.sh`, `check-dtest-disk-049.sh`, `compare-native-entries.py` | Short regression, power-cut regression, whole-system updates T0→T1→T2, build/inspect the checking party's declaration. | moves changed | Use boot.sh/ssh and the contract; updates are Debian snapshot changes (rewrite as package-set changes); disk inspection uses guestfish/unsquashfs. |
| `test-recording-apt.py`, `test-language-recording.py`, `test-podman-recording.py`, `probe-solver-048.sh`, `probe-update-overrides-051.py`, `probe-update-overrides-051.sh`, `probe-routes-049.sh` | apt/pip/npm/podman recording, apt solver, override per Debian release, route catalogue on 0.49. | leaves | apt, pip, npm, podman, Debian releases. (`probe-routes-049.sh` attempts list may be mined for new tests.) |
| `test-configuration-recording.py`, `test-configuration-edit-050.py`, `test-tools-050.py` | Recording of settings/accounts/groups/services/modules. | moves changed | Drop modprobe and systemctl --user parts. |
| `test-queries-055.sh`, `process-exe-probe.sh` | Root reads `/proc/PID/exe` of every process; Flatpak/podman queries. | moves changed | `/proc/PID/exe` part moves; Flatpak/podman parts leave. |
| `nft-recording-collect.py`, `nft-recording-metadata.json`, `nft-recording-private-build.py`, `nft-recording-private-run.sh`, `nft-recording-probe.py`, `nft-recording-probe-043.py`, `prepare-nft-probe-043.py`, `prepare-nft-ed-043.sh`, `prepare-nft-ed-component-043.py`, `build-nft-ed-fixture-043.py`, `probe-nft-ed-043.sh` | nft recording and power-cut checks (with ed in 043). | moves changed | nft parts move; ed parts and `.deb` composition (`prepare-nft-ed-component-043.py`) leave. |
| `visudo-recording-include-probe.py`, `visudo-recording-metadata.json`, `visudo-recording-private-build.py`, `visudo-recording-private-diagnostic.sh`, `visudo-recording-probe.py`, `probe-visudo-044.py`, `probe-visudo-editor-044.sh`, `visudo-editor-controls-044.py`, `visudo-editor-fixture-044.py`, `build-tools-fixture-044.py`, `prepare-tools-044.sh`, `probe-tools-044.sh` | visudo recording checks (with ssh in 044). | moves changed | visudo parts move (need an editor); ssh parts leave. |

## 2. Guards

The stand names seventeen programs (sixth paper, Section 2.2) plus LibreOffice Basic.
Unless noted, the mechanism is a **source patch that includes `code-file-policy.h`** and calls
`confos_code_fd_allowed(fd)` on the descriptor the reader parses; the binary was shipped in the
`confos-code-readers` `.deb` and swapped in at assembly (`optional_readers.py`, INTERFACE.md:387-410).

| # | Program (stand version) | How the stand closed it | In new base? |
|---|---|---|---|
| 1 | Bash 5.2.37 (Debian) | Source patch `patch-bash-code.py`: script file (`shell.c`), `source`/`.` (`evalfile.c`), parser input incl. stdin/`BASH_ENV`/rcfile (`input.c`). Plus empty immutable `.bashrc`, `.profile`… (assemble.py:491-496). | Yes, bash 5.3 (anchors: `patch-flatpak-bash.py`). |
| 2 | sh: BusyBox ash; dash 0.5.12 | Source patches `patch-busybox-code.py` (`setinputfd`, `preadfd`) and `patch-tools-code.py` (dash `input.c`), all aliases. | No (no busybox, no dash); `/bin/sh` will be bash, guarded by #1. |
| 3 | Python 3.13.5 (+ libpython3.13, Flatpak 3.14.9) | Source patch `patch-python-code.py`: `PyFile_OpenCode`/`io.open_code` (imports, zipimport, runpy), `pythonrun.c` runners, sourceless `.pyc`; separate shared-library override (rev46). | Yes, 3.13.7 shared. |
| 4 | Perl 5.40.1 (+ libperl5.40) | Source patch `patch-perl-code.py` in `toke.c` (lexer start and refills: script, stdin, `require`/`do`, modules, startup options). | Yes, 5.42.0 shared. |
| 5 | awk: BusyBox awk, mawk, gawk 5.2.1 | Source patches (`patch-busybox-code.py`, `patch-tools-code.py`) on `-f`/include program files. Native extensions from writable places are stopped by the AppArmor `m` rules (assemble.py:540-544). | gawk 5.3.2 only. |
| 6 | sed: BusyBox sed, GNU sed | Source patches on `-f` script files. | GNU sed 4.9. |
| 7 | GNU make 4.4.1 | `patch-make-code.py` + `make-code-policy.h`: makefiles/includes checked; stdin makefile copied to a sealed `memfd`. | Yes, 4.4.1. |
| 8 | Node 20 (nodejs, libnode115) | Source patches: module loaders, `package.json` when obeyed, snapshots, `.env`, policy; read-only bindings. | No. |
| 9 | Git (13 ELF paths) | `patch-git-code.py` in `config.c` + `git-code-policy.h` key list: code-valued keys only from a guarded descriptor; writing them refused; empty immutable `.gitconfig`. | No. |
| 10 | Neovim 0.10.4 (AppImage) | `patch-nvim-code.py` + bundled LuaJIT `patch-luajit-code.py`; payloads in the AppImage override manifest; launcher fixes `VIMRUNTIME`. | No. |
| 11 | vi (BusyBox vi) | `patch-busybox-vi.py`: `.exrc` startup commands. | No. |
| 12 | mpv (Flatpak `io.mpv.Mpv`) | LuaJIT loader + mpv stream flag for Lua/JS (`patch-mpv-lua-stream-draft.py`, `patch-flatpak-mpv-js-stream-draft.py`); original OSTree objects denied `x`/`m` in AppArmor (`flatpak_readers.py:89-114`). | No. |
| 13 | pdb (Python 3.13.5 stdlib) | Python-level patch: `.pdbrc` opened via `_io.open_code` (`patch-pdb-gyp-draft.py`), so the patched opener decides. | Yes (part of Python). |
| 14 | gyp 0.16.2 | Same, `input.py` reads `.gyp/.gypi` via `_io.open_code`. | No. |
| 15 | curl 8.14.1 (CLI) | Source patch of `tool_parsecfg.c` (config files, `-K`, `.curlrc`, stdin config). | Yes, 8.23.0. |
| 16 | GNU ed 1.21.1 | Source patch of `main_loop.c`: regular stdin refused (wrapper `ed_command_fd_allowed`). | No. |
| 17 | ssh (OpenSSH 1:10.0p1-7+deb13u4) | Source patch of `readconf.c` (config files). | No (dropbear; `dbclient` behaviour unchecked). |
| + | LibreOffice Basic (3 Debian releases) | Binary patch, not policy: `SbiRuntime::Step` entry replaced by `31 c0 c3` (`xor eax,eax; ret`) — no Basic runs at all (basic-guard.json, optional_readers.py:34-55). | No. |
| + | ELF loader / native executables | No patch: AppArmor `ix` only for files of the image, no `m` outside /usr,/lib,/lib64,/opt, plus noexec mounts (CODE-READERS.md last row). | Yes (AppArmor + mounts). |

Present in the new base with a language of their own and not in the stand's list (to decide): `m4`
(`syscmd`), `bc` (program files), `autoconf`/`automake`/`libtool` (generate shell; the output still has to be run by a
guarded shell); `sudo` reads `sudoers` (already a `file` line under `/etc/sudoers.d`).

## 3. Mechanisms

1. One predicate for every guard, `code-file-policy.h:12-46`: a code input is allowed if the caller's AppArmor label (`/proc/self/attr/current`) is `unconfined` (24-30), or the descriptor is not a regular file — pipe, terminal, process substitution (33-35), or its filesystem is mounted read-only **and** not `noexec` (36-38). Otherwise `EACCES` and "ConfOS: Permission denied for saved code input".
2. There is no list of recorded paths or hashes at run time. "Recorded" means "lies on an executable read-only mount": the squashfs root built from the declaration (early-init:15) or a read-only bind of it. Hashes are checked only at assembly (file lines, assemble.py:441-443).
3. All writable places are `noexec`: `/run`, `/tmp`, `/var`, `/dev/shm`, `/state`, `/home` (runtime-init:4-22). Declared files under `/home` are bound read-only, without `noexec`, from `/run/root-view` (confos:57-70, list from assemble.py:482-502).
4. Readers check the descriptor they actually parse, not the path (CHOICES.md:237-241), so `/proc/self/fd`, symlinks and renames do not bypass it; patches sit at each code-open and refill site.
5. AppArmor `confos-session` is generated per image (assemble.py:517-609): `ix` for each executable/symlink of the image (594-604), `m` only on /usr,/lib,/lib64,/opt (540-543), so no unrecorded ELF runs or maps; `deny x` on native mutating tools (560-579); `Ux` to `/usr/bin/confos` and `/usr/lib/confos/commands/*` (604), which therefore run unconfined and are exempt.
6. Confinement entry: `apparmor_parser -r` at boot (runtime-init:30), `aa-exec -p confos-session` for dropbear (runtime-init:56) and services (confos:98); kernel `security=apparmor apparmor=1` (assemble.py:665). Boot and `confos apply` run unconfined, so staged installers may execute; they chroot with a private `/proc` so the reader can read its label (installers.py:16-50).
7. Typed commands and pipes stay open on purpose (`cat F | bash` is data: records-confos/REVIEW.md R4; CODE-READERS.md:74-76); make copies stdin to a sealed memfd (make-code-policy.h:20-46).
8. Special cases: Git decides per configuration key (git-code-policy.h:4-35); LibreOffice is disabled by a binary patch; automatic startup files are empty immutable files (assemble.py:491-496); writes to dpkg/apt/cron stores are denied (assemble.py:548-556).
9. Delivery on Debian: guarded binaries are gzip payloads in a manifest keyed by Debian package, release and original sha256, swapped in at assembly (optional_readers.py:12-70; flatpak_readers.py; appimage_readers.py). On a source base this whole layer becomes patches in recipes.
10. Gaps for the port: `/system` is mounted `ro` without `noexec` (early-init:8), so its files pass the predicate (unclear whether intended); our `agetty` console logins must enter `confos-session`, since an unconfined shell is exempt from every guard; `aa-exec` is not built (recipes/apparmor.recipe).

## 4. Declaration grammar

Parser: `assemble.py:129-179` — UTF-8, `shlex.split(line, comments=True)` (137), fixed arity per kind (132-135),
unknown kind or wrong count fails (140-141), duplicate identities fail (158-169), exactly `base VERSION` (171-173)
and one `snapshot` (174-176). Sources are relative paths below the declaration directory (428-429).

| Kind | Syntax as parsed | Code | New base |
|---|---|---|---|
| `base` | `base VERSION` (must equal `VERSION`) | assemble.py:132,171-173 | works |
| `snapshot` | `snapshot YYYYMMDDTHHMMSSZ` (one; needs `components/TS.txt`) | 174-176, 227-230; archive_sources.py | changes: Debian archive state; becomes the recipe-set/version lock, or is dropped |
| `package` | `package NAME VERSION`, Debian name/version regex | 155-157, 231-235 | changes: confpkg name/version, own resolver |
| `account` | `account NAME UID GID GROUPS SHELL HOME` (GROUPS comma list or `-`) | 106-127, 363-379 | works (`_apt`/42 reservations drop) |
| `group` | `group NAME GID` | 79-92, 360-362 | works |
| `authorized-key` | `authorized-key NAME TYPE KEY` | 395-399, 478-481 | works (dropbear reads `authorized_keys`) |
| `file` | `file PATH MODE [UID:GID] SHA256 SOURCE`; PATH in /home, /usr/local, /etc/confos/user, /etc/sudoers.d (0440, 0:0, no includes) | 146-154, 425-453 | works |
| `compile` | `compile PATH MODE SHA256 SOURCE [FLAG…]`, flags `-O*`, `-std=c/gnu89..23`, `-Wall/-Wextra/-Werror`, `-pedantic` | 144-145; installers.py:134-153 | works (gcc in base) |
| `setting hostname` | `setting hostname VALUE` (1..64 `[A-Za-z0-9.-]`) | 69-77 | works |
| `setting timezone` | `setting timezone UTC\|Etc/UTC` | 404-405 | works |
| `setting sysctl:KEY` | `setting sysctl:KEY VALUE` | 406-407; confos:19-20 | works (procps `sysctl` instead of busybox) |
| `setting module:NAME` | `setting module:NAME loaded` | 94-104, 467-474; confos:23-27 | no: kernel has no loadable modules |
| `service` | `service NAME enabled\|disabled /ABS/EXE [ARG…]` | 142-143, 412-417; confos:87-109 | works after `aa-exec` replacement |
| `rule` | `rule NAME 'add rule inet confos input …'` (no `;`, braces, newline, include) | 418-424, 475-477 | works (nftables) |
| `pip` | `pip NAME VERSION SHA256 WHEEL` | arity 133; installers.py:155-215 | no: pip absent |
| `npm` | `npm NAME VERSION SHA256 LOCK` | arity 133; installers.py:155-208 | no: node/npm absent |
| `flatpak` | `flatpak (app\|runtime)/ID/x86_64/BRANCH COMMIT SHA256 BUNDLE` | 161-164; installers.py:117-132 | no: flatpak absent |
| `appimage` | `appimage PATH MODE SHA256 SOURCE` (type-2 ELF64) | identity 159-160; installers.py:80-116 | can work (unsquashfs in base); keep only if wanted |
| `container` | `container USER NAME IMAGE_SHA ARCHIVE_SHA SOURCE` | 165-166; containers.py:10-53 | no: podman absent |
| `user-unit` | `user-unit USER NAME.service\|.timer enabled\|disabled SHA256 SOURCE` | 165-166; user_units.py:10-68 | no: systemd absent |
| `linuxgsm` | `linuxgsm USER PATH RELEASE SHA256 BUNDLE` | 165-166; games.py:13-35 | no: LinuxGSM and its Debian packages |
| `radio-fixture` | `radio-fixture NAME SHA256 RELATIVE_JSON` | 132; radio_declaration.py:120-206 | no: radio stack, modules |
| `network` | `network NAME SHA256 RELATIVE_JSON` (Wi-Fi only) | 132; radio_declaration.py:120-206 | no (as implemented: simulated Wi-Fi) |
| `bluetooth-pair` | `bluetooth-pair ADAPTER PEER SHA256 RELATIVE_INFO` | 132, 165-166; radio_declaration.py:84-119 | no: bluez |

Lines that work on the new base without new code: `base`, `account`, `group`, `authorized-key`, `file`,
`compile`, `setting hostname|timezone|sysctl:`, `service`, `rule`. `package` and `snapshot` need the confpkg
resolver; `appimage` is possible but optional.
