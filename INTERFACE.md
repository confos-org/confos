# ConfOS 0.82: interface

Everything a party that did not build the system needs to build a clean installation, boot it,
reach it, change its declaration, and inspect a disk without the system's help.

## 1. A clean installation from source and a declaration

1. Build the packages from the source archive by `PROCEDURE.md` (stages 1 to 3). The result is a
   folder with one `<name>-<version>.confpkg` per recipe of `recipes/ORDER` (63 for 0.82, 0.81 and 0.80; 62 for 0.70).
2. Write a declaration (section 5) in a folder of its own, with every file its lines name.
3. Inside the new root of the bootstrap (as in `PROCEDURE.md` section 6):

```
python3 /confos/tools/confos-assemble DECLARATION PACKAGES /confos /sources OUTPUT.raw
```

`DECLARATION` is the main file; `PACKAGES` the folder of step 1; `/confos` this tree; `/sources` the
source archive. The last line printed is `BUILT OUTPUT.raw identity <identity> packages <n>`.
`OUTPUT.raw` is a raw disk of 20 GiB (sparse). The root of its first generation is made by the
same code as `confos apply` (`files/confos/confos`, `build_root`), so a clean installation and an
application of the same declaration give the same root.

A builder may wrap this command for a declaration of `declarations/` and add a `keys.conf` with test
keys; such a wrapper is specific to the builder's machine and not part of the interface.

## 2. Boot

```
scripts/boot.sh DISK SSH_PORT MEMORY_MIB SERIAL_LOG
```

QEMU/KVM, machine q35, UEFI (OVMF), the disk as a virtio drive, user networking with
`127.0.0.1:SSH_PORT` forwarded to port 22 of the guest, the serial console written to
`SERIAL_LOG`. Environment: `OVMF_CODE`, `OVMF_VARS` (firmware files, Debian paths by default),
`CPUS` (default 2), `EXTRA_DISK` (a second raw disk, `/dev/vdb` inside), `QMP` (path of a QMP
socket; `{"execute":"system_powerdown"}` presses the power button). The process runs in the
foreground until the guest powers off; a restart of the guest (after `confos apply`) stays inside
the same process. Machine slots and memory ceilings are the caller's business.

Lines of the serial log:

| line | meaning |
|---|---|
| `CONFOS SERVICE FAILED <name>` | the service `<name>` did not stay up within 20 s of the start; the boot goes on (since 0.82), the SSH server is already up, and the supervisor keeps restarting the service (its output: `/var/log/confos/<name>.log`; the names also in `/run/confos-services-failed`) |
| `CONFOS READY <identity>` | the declaration `<identity>` is in force and the services were started (a service that does not stay up is reported by the line before) |
| `CONFOS BOOT DONE 0.82` | the boot script finished |
| `CONFOS BOOT FAILED: <what>` | the boot script stopped; no login prompt follows |
| `confos login:` | the login prompt on the serial console (accounts with a `password` line) |

The kernel log goes to the serial log as well; inside a session it cannot be read (`dmesg` needs a
capability the session does not have).

## 3. SSH

The SSH server (dropbear) listens on port 22. An account logs in with the keys of its
`authorized-key` lines and only with those: the server reads `/etc/dropbear/authorized_keys/<account>`
(rendered from the declaration), never a file in a home folder. Passwords are never accepted over SSH
(the server runs with `-s`); a `password` line is for the console only. The host key (ed25519) is made at every boot, so clients
must not pin it (`-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null`). The server does
not offer SFTP; transfer files with `ssh HOST 'cat > FILE' < FILE`. A session gets the `LANG` of the
line `setting locale` (since 0.82; a login shell sets the same `LANG` again from `/etc/locale.conf`
through `/etc/profile`) and the `PATH` the SSH server sets (`/usr/bin:/bin` for an account,
`/usr/sbin:/usr/bin:/sbin:/bin` for root; a login shell sets `/usr/bin:/usr/sbin`).

The SSH server starts before the services are awaited, so a service that cannot stay up does not
make the computer unreachable (since 0.82).

Every session (SSH, the console, `sudo`, every service) runs confined by the AppArmor profile
`confos-session`; `cat /proc/self/attr/current` prints `confos-session (enforce)`.

## 4. Superuser privileges for a case

Two ways, both written in the declaration:

- `authorized-key root TYPE KEY`: log in as root over SSH;
- an account with a rule for sudo: `file /etc/sudoers.d/NAME 0440 SHA256 SOURCE` where SOURCE holds,
  for example, `tester ALL=(ALL:ALL) NOPASSWD: ALL`; then `sudo -n COMMAND`.

The superuser in a session is confined as well: it cannot mount, change the network, the firewall,
the time, the host name, kernel parameters, accounts, the profile, or write the image or raw disks.
It can edit the candidate declaration and run `confos apply` (`confos` leaves the profile).

## 5. The declaration

A text file (UTF-8). Each line is split into words like a shell would (`shlex`: quotes, `#`
comments). One line names one thing; a second line for the same thing is an error.

| line | meaning |
|---|---|
| `base 0.82` | required, exactly once (this line or the next): the release whose rules and recipes apply (a `package` line names a version; together with `base` it pins the recipe and the sources). The computer must keep the tree of that release (`/system/tree`, or `/system/trees/RELEASE` after an update) |
| `base RELEASE FOLDER SHA256` | the same for a release whose tree the person brings: `FOLDER` (below the declaration's folder) holds the release tree (`recipes/`, `files/`, `tools/`, as `git archive RELEASE recipes files tools` gives it; nothing else of the repository, so that the checksum is the same from every copy of the repository), `SHA256` is its checksum (`confpkg treesum FOLDER`; only "executable or not" of a mode counts; `__pycache__` folders are left out of the checksum and are not copied). This is how the system is updated (section 9) |
| `include FILE` | another file of the same description (path relative to this file's folder, below it) |
| `package NAME VERSION` | install the package built from the base's recipe `recipes/NAME.recipe` of that version |
| `package NAME VERSION RECIPE SHA256` | install the package built from `RECIPE`, a recipe file below the declaration's folder (format: `FORMAT.md`), whose bytes have the SHA-256 `SHA256` (`sha256sum RECIPE`); its sources lie beside the recipe (or beside the declaration) and are checked by their SHA-256. A recipe without that sum, and a line `package NAME VERSION RECIPE` without a sum, are refused by `confos check` and `confos apply`; the message names the line and the sum the file has (since 0.81) |
| `account NAME UID GID GROUPS SHELL HOME` | an account; `UID` or `GID` may be `auto` (numbers assigned in line order from 1000: left open, not promised); `GROUPS` comma list or `-`; `HOME` = `/home/NAME` |
| `group NAME GID` | a group |
| `password NAME HASH` | a crypt hash for console login (`*` = none, the default) |
| `authorized-key NAME TYPE KEY` | an SSH key of an account (several lines for several keys) |
| `file PATH MODE [UID:GID] SHA256 SOURCE` | a file of the image from `SOURCE` beside the declaration; `PATH` under `/home/ACCOUNT/`, `/usr/local/`, `/etc/confos/user/`, or `/etc/sudoers.d/NAME` (mode 0440, owner 0:0, no includes). The target, the mode, the owner, the source and its SHA-256 are checked by `confos check` as by `confos apply` (since 0.82) |
| `compile PATH MODE SHA256 SOURCE [FLAG...]` | a C program compiled from `SOURCE` into the image (`PATH` under `/usr/local/` or `/home/`); flags `-O*`, `-std=`, `-Wall`, `-Wextra`, `-Werror`, `-pedantic` |
| `setting hostname NAME` | host name (default `confos`) |
| `setting timezone ZONE` | a zone of tzdata (default `Etc/UTC`) |
| `setting locale NAME` | `C.UTF-8` (default), `en_US.UTF-8`, `C`, `POSIX`: the `LANG` of every session (login shells, SSH commands, the console) and of every service (since 0.82; written into `/etc/locale.conf`) |
| `setting sysctl:KEY VALUE` | a kernel parameter set at every start |
| `network IFACE ADDRESS/PREFIX [GATEWAY]` | a fixed address; `IFACE` = `auto` takes the first interface. No other address or route is configured: router advertisements and address autoconfiguration are off, and IPv6 is off on every interface without an IPv6 `network` line (the loopback interface keeps 127.0.0.1 and ::1) |
| `network IFACE dhcp` | the address, the default route and the name servers of `IFACE` (or `auto`) are asked from the network by DHCP (IPv4), since 0.82. The boot starts the DHCP client `/usr/sbin/dhcpcd -B -4 IFACE`, which a `package` line must bring (a recipe beside the declaration; book 2, *Living in ConfOS*), under the profile `confos-net` (section 5a). What the DHCP server gives is what this line leaves open; `/etc/resolv.conf` is then a link of the image to `/run/confos-net/resolv.conf`, which only the DHCP client writes |
| `wifi IFACE FILE SHA256` | the saved wireless networks of `IFACE` (since 0.82): `FILE`, a `wpa_supplicant` configuration beside the declaration with the SHA-256 `SHA256`, is written into the image as `/etc/confos/wifi/IFACE.conf` (mode 0600, read-only), and the boot starts `/usr/sbin/wpa_supplicant -i IFACE -c /etc/confos/wifi/IFACE.conf -D nl80211`, which a `package` line must bring, under the profile `confos-net`. A file that sets `ctrl_interface`, `ctrl_interface_group`, `update_config`, `pkcs11_engine_path`, `pkcs11_module_path`, `opensc_engine_path`, `load_dynamic_eap`, `engine`, `engine_id`, `engine2` or `engine2_id` is refused: no tool can add or save a network past the line, and the file names no code. One line per interface; the address comes from a `network` line of the same interface |
| `service NAME enabled\|disabled /PATH/PROGRAM [ARG...]` | a program started at boot and restarted when it ends, as root, confined like a session; output in `/var/log/confos/NAME.log`. One that does not stay up is reported (`CONFOS SERVICE FAILED NAME`, section 2) and does not stop the boot (since 0.82) |
| `rule NAME 'add rule inet confos input ...'` | one rule of the packet filter (one statement, no includes) |
| `open PATH` | the folder opening line (rule 1): in `PATH` and below it a person's own scripts and compiled programs run; nowhere else |

A declaration must name at least the packages base-files, glibc, bash, linux, confos-boot, confos
and confpkg. `declarations/base.conf` names the whole base; `declarations/law.conf` adds three
`open` lines; `declarations/examples/` holds a package of one's own (`greeting`).

Not supported in 0.82, so the corresponding cases are unobserved: an account server (question 9),
a "newest version" selector (a `package` line always names a version), Bluetooth pairings, loadable
kernel modules (none). Saved Wi-Fi networks are `wifi` lines since 0.82; a virtual machine has no
radio, and the kernel of the base has no simulated one: a kernel of one's own with
`CONFIG_MAC80211_HWSIM=y` (a `package linux 7.3.4 RECIPE SHA256` line, book 1 section 10.4) gives
two simulated radios, `wlan0` and `wlan1`.

## 5a. Wireless networks and DHCP: the profile confos-net

The programs of `wifi` and `network IFACE dhcp` lines are started at boot by `confos supervise`
(restarted at most every 5 s when they end), not as services: they run as root under the AppArmor
profile `confos-net`, which has `net_admin`, `net_raw` and `net_bind_service`, runs only files of the
image (`ix`; no opened folder, no `confos`), reads `/etc`, `/usr`, `/proc` and `/sys`, and writes only
below `/run/confos-net` (and the network's kernel parameters, `/proc/sys/net`). No session can enter
that profile, signal or trace its processes, or write below `/run/confos-net`: the session profile
keeps `net_admin` and `net_raw` refused, so a session, root included, still cannot set an address, a
route, or bring an interface up or down (case G-NETWORK). Since 0.83 a session may read what `/proc`
shows of these processes, as of every other process (AppArmor `ptrace read`): as root, `readlink
/proc/PID/exe` and `sha256sum /proc/PID/exe` name the file of the image that runs; their memory
(`/proc/PID/mem`) and attaching to them (`ptrace trace`) stay refused. wpa_supplicant runs without a control
interface (case G-SAVED-NETWORK). A recipe of a DHCP client for this line must keep its state below
`/run/confos-net` (for dhcpcd: `--runstatedir=/run/confos-net --dbdir=/run/confos-net/dhcpcd`).
Output of each program: `/run/confos-net/wifi-IFACE.log`, `/run/confos-net/dhcp-IFACE.log`;
process ids: `/run/confos-net.json` and `confos services`.

**Identity.** One file: the SHA-256 of its bytes. Several files: the SHA-256 of the lines
`<relative name>\0<SHA-256 of the file>\n`, in the order the files are read (main file first, each
`include` where it stands). The name of the main file counts: the same files give another identity
when the main file is renamed. `confos-assemble` names the candidate on the disk
`declaration.conf`, so a disk assembled from a main file with another name (for example
`law.conf`) has a candidate whose identity differs from the one in force, and applying it
unchanged makes a new generation. Assemble from a main file named `declaration.conf` to avoid this.

## 6. confos

| command | who | what |
|---|---|---|
| `confos status` | anyone | prints `APPLIED <identity>` (exit 0) when the declaration in force has finished booting and the system partition holds only what its lines bring (section 7); otherwise `NOT-READY` (exit 1). This is the report of success to wait for. |
| `confos apply [FILE]` | superuser | applies `FILE`, by default the candidate `/data/confos/declaration.conf` (the folder `/data/confos` belongs to root, mode 0700; inputs of the lines lie beside the file). Prints `APPLYING <identity>`, builds packages that are not in the store, makes and writes the new generation, prints `SELECTED <identity>; restarting ...` and restarts the computer. If the identity is already in force it only prints the status. On an error it prints `confos: <reason>` and exits 1; the declaration in force does not change, and whatever the application put on the system partition (packages it built, their logs) is removed again, each path printed as `removing /system/...`, so that `APPLIED` stays true; the build logs are kept in `/data/confos/logs/` (since 0.82). |
| `confos check [FILE]` | anyone | parses and validates every line as `confos apply` does before it builds, including the inputs of `file`, `compile`, `wifi` and recipe lines with their SHA-256 (since 0.82); prints `OK <identity> <n> lines`, or `confos: FILE:LINE: <reason>` and exits 1. What only the build shows (a recipe that fails, a program that a `wifi` or `dhcp` line needs and no `package` line brings) is found by `confos apply` |
| `confos show` | anyone | prints every file of the declaration in force |
| `confos services` | anyone | each `service` line: name, state, process id or `-`, command; then each program of a `wifi` or `network IFACE dhcp` line: `wifi-IFACE` or `dhcp-IFACE`, `line`, process id or `-`, command |
| `confos rules` | anyone | the packet filter in force: the live `nft list ruleset` for the superuser, otherwise the ruleset as loaded at boot (`/run/confos-rules.nft`; nothing can change it afterwards) |
| `reboot`, `poweroff` (`/usr/sbin`) | superuser | restart or power off; from a session they ask through `confos reboot` / `confos poweroff`; an ordinary account gets `needs the superuser`. `sudo reboot` works for an account with a sudo rule |

The power button (ACPI, also `system_powerdown` over QMP) powers the computer off cleanly.

Waiting for an application: run `confos apply` in the background (its connection ends with the
restart), then poll `confos status` until it prints `APPLIED <new identity>`.

## 7. The disk, for a program that is not part of the system

GPT, 512-byte sectors:

| partition | sectors | file system | content |
|---|---|---|---|
| 1 | 2048 – 264191 | FAT (label `CONFOS-EFI`) | `EFI/BOOT/BOOTX64.EFI` (GRUB with an embedded script: search the label `CONFOS-SYSTEM`, `configfile /boot.cfg`) |
| 2 | 264192 – 12847103 | ext4 `CONFOS-SYSTEM`, mounted read-only at `/system` | see below |
| 3 | 12847104 – end | ext4 `CONFOS-DATA`, mounted at `/data` | `confos/` (candidate declaration and inputs), `home/` (bound at `/home`), `root/` (bound at `/root`) |

The system partition holds what the lines of the declaration in force bring, and nothing else
once `confos status` prints `APPLIED`:

| path | which line brings it | when what no line brings is removed |
|---|---|---|
| `boot.cfg` | the generation in force (all lines): `linux /generations/<id>/vmlinuz ... confos.generation=<id>`, `initrd ...` | rewritten by `confos apply` |
| `generations/<id>/` | the generation in force, `<id>` = the identity of its declaration: `root.sqfs` (squashfs, zstd, read-only, everything owned as in the passports), `vmlinuz`, `initramfs` (a cpio archive with one static program) from the `package linux` and `package confos-boot` lines, `declaration/` (the files of the declaration) | a generation of an earlier declaration: when the generation in force has finished starting (below) |
| `state/applied` | the identity applied last (the declaration in force) | other files of `state/`: at the same moment |
| `packages/<name>-<version>.confpkg` | one `package NAME VERSION [RECIPE SHA256]` line each (format: `FORMAT.md`) | the archive of a package no line names: at the same moment |
| `tree/` | the `base` line, when the release it names is the one the disk was made with: `recipes/`, `files/`, `tools/` of that release | when the `base` line in force names another release: at the same moment |
| `trees/<release>/` | the `base` line, when its release was brought by a folder (`base RELEASE FOLDER SHA256`, section 9) or is kept there already: the tree of that release | every other `trees/<release>`: at the same moment |
| `sources/<file>` | the `base` line: every source file that a recipe of the release in force names (`source:` lines with a plain file name), whether or not a `package` line names that recipe, so that every package of the release can be built again | a file no recipe of the release in force names: at the same moment |

Nothing else is kept; in particular `lost+found` (made by `mke2fs`), the build log
`packages/<name>-<version>.log` of a package that `confos apply` built, and leftovers of an
interrupted application (`boot.cfg.new`, `.<name>.new`) are removed.

The list of what the lines bring is written into the image itself as `/etc/confos/system.json`
(`generation`, `packages`, `tree`, `sources`; made by `confos apply` and `confos-assemble` from the
declaration, owned by `declaration.passport`). **When.** `confos apply` writes the new generation
beside the one in force and selects it; the generation before stays on the disk while the new one
starts, so that a start that fails leaves it there. When the new generation has finished starting
(services and the SSH server up), the boot script runs `confos boot-done`, which removes from the
system partition every path that `system.json` does not name (each one is printed on the serial
console as `removing /system/PATH ...`, then `confos: the system partition holds what the
declaration in force brings (N removed)`), and only then writes `CONFOS READY <identity>` and makes
`confos status` print `APPLIED`. If the removal fails, the boot stops with `CONFOS BOOT FAILED:
boot-done` and `confos status` stays `NOT-READY`. A clean installation from `confos-assemble`
gets only what its declaration brings from the start; its first start removes `lost+found`.

What this costs: going back to an earlier declaration builds again from source what its lines
name and the store no longer holds (section 9), so the packages those recipes name under `needs:`
must be installed by the declaration in force, and the sources and release tree must be on the
computer (brought beside the declaration, if the release in force does not keep them).

Reading a disk without the system: copy partition 2 out of the raw file
(`dd if=DISK of=system.ext4 bs=512 skip=264192 count=12582912`), read it with an ext4 reader
(for example `debugfs -R 'rdump /generations /out' system.ext4`), and unpack `root.sqfs` with
`unsquashfs -d root root.sqfs`. In the unpacked root:

| path | content |
|---|---|
| `usr/lib/confpkg/<name>.passport` | for every installed package: name, version, sources and recipe with SHA-256, packages present at build time, and every file with mode, owner, size and SHA-256 (`FORMAT.md`) |
| `usr/lib/confpkg/declaration.passport` | the same for every file rendered from the declaration (accounts, settings, keys, rules, the session profile, files of `file` and `compile` lines, the declaration itself) |
| `etc/passwd`, `etc/group`, `etc/shadow` | accounts |
| `etc/hostname`, `etc/hosts`, `etc/localtime`, `etc/timezone`, `etc/locale.conf`, `etc/network.conf` | settings |
| `etc/confos/wifi/<iface>.conf`, `etc/confos/net.json`, `etc/resolv.conf` | saved networks of `wifi` lines; the programs the boot starts for `wifi` and `network IFACE dhcp` lines; with a `dhcp` line, the link to `/run/confos-net/resolv.conf` (since 0.82) |
| `etc/confos/identity` | the identity of the declaration of this image |
| `etc/confos/declaration/` | its files |
| `etc/confos/services.json`, `sysctls.json`, `open.json`, `home-files.json` | services, kernel parameters, opened folders, read-only files bound into homes |
| `etc/confos/rules.nft` | the packet filter |
| `etc/confos/session.apparmor` | the profile of every session (`confos-session`) and of the programs of `wifi` and `dhcp` lines (`confos-net`) |
| `etc/dropbear/authorized_keys/<account>` | SSH keys |
| `etc/sudoers`, `etc/sudoers.d/` | rights |

Every path of the image is named by exactly one passport (`confpkg unowned ROOT` prints the exceptions; it
prints nothing for images made by `confos-assemble` or `confos apply`).

Live views inside: `mount` (or `/proc/self/mountinfo`), `/proc/self/attr/current`,
`/run/confos-services.json`, `/run/confos-services-failed`, `/run/confos-net.json`, `/run/confos-net/`,
`/run/confos-ready`, `confos status`, `confos show`, `confpkg list /`,
`confpkg check /`.

## 8. Packages of the cases

A case brings its own program as `package NAME VERSION RECIPE SHA256` with the recipe and its sources
beside the declaration; `SHA256` is the SHA-256 of the recipe file (`sha256sum RECIPE` in the folder of
the declaration), so the identity of the declaration pins the recipe. `confos apply` (or `confos-assemble`) builds it inside the system with the
system's tools and puts it into the store. Two packages may not install the same file: the second
one is refused (`confpkg install`, also inside `confos apply`) and the application fails.

## 9. Updating the system

An update of the system is an edit of the declaration like any other: the `base` line names the new
release and the `package` lines name the new versions; `confos apply` builds what the store lacks
with the tools of the system in force, writes a new generation (kernel, initramfs, root) and
restarts into it. When the new generation has finished starting, the previous generation, the tree
and the sources of the previous release and the archives of the versions no line names any longer
are removed (section 7).

The person brings the tree of the new release and the sources it adds:

```
# on any computer with the repository of the system: the tree of the new release and its checksum
git archive 0.81.1 recipes files tools | tar -x -C rel-0.81.1      # an empty folder rel-0.81.1
python3 rel-0.81.1/tools/confpkg treesum rel-0.81.1
# onto the computer, beside the declaration (as root; the SSH server has no SFTP, so tar over SSH;
# --no-same-owner, because root in a session has no right to remove files of another owner later)
tar -c rel-0.81.1 tzdata2026f.tar.gz | ssh root@HOST 'tar -x --no-same-owner -C /data/confos'
# in /data/confos/declaration.conf (or in its included base.conf):
#   base 0.81.1 rel-0.81.1 <checksum>
#   package tzdata 2026f      package base-files 0.81.1      package confos 0.81.1
ssh root@HOST confos apply      # then wait for `confos status` = APPLIED <new identity>
```

`declarations/base.conf` of the new tree names every package of that release; the lines that differ
from the release in force are the ones to change (`git diff 0.81 0.81.1 -- declarations/base.conf`).
After the update what changed is visible: `VERSION_ID` in `/etc/os-release`, `CONFOS BOOT DONE
<release>` on the serial console, the passports of the changed packages (version and source with
its SHA-256, `/usr/lib/confpkg/<name>.passport`); the tree is kept in `/system/trees/0.81.1`, so a later declaration may write `base 0.81.1`
without the folder.

Going back is the same edit in the other direction: the computer keeps only the release in force,
so the person brings the tree of the earlier release and the sources it names that the release in
force does not (for 0.81.1 -> 0.81: `tzdata2026c.tar.gz`; for 0.81.2 -> 0.81 also `iana-etc-20260805.tar.gz`),
and writes its lines:

```
git archive 0.81 recipes files tools | tar -x -C rel-0.81; python3 rel-0.81/tools/confpkg treesum rel-0.81
tar -c rel-0.81 tzdata2026c.tar.gz iana-etc-20260805.tar.gz | ssh root@HOST 'tar -x --no-same-owner -C /data/confos'
#   base 0.81 rel-0.81 <checksum>
#   package tzdata 2026c      package base-files 0.81      package confos 0.81      package iana-etc 20260805
ssh root@HOST confos apply
```

`confos apply` builds the packages of those versions again from their recipes and sources (their
archives left the store with the update) and keeps the tree in `/system/trees/0.81`.

The update states for the checks: `scripts/update-states.py RELEASE SOURCES` makes, from release R,
the state R.1 (tzdata 2026c -> 2026f) and the state R.2 (R.1 and iana-etc 20260805 -> 20261119) as
tags of this repository (branch `updates-R`; until 0.70: tzdata 2025b -> 2026f and file 5.46 -> 5.48).
For 0.81: T0 = `0.81`, T1 = `0.81.1`, T2 = `0.81.2`. Their sources
are in the source archive (`sources.tsv`).

## 10. Not provided in 0.81

The release is meant to be without each of these; a case that needs one stays unobserved for
that reason.

- Real hardware: `HARDWARE.md`. No Wi-Fi or Bluetooth stack (no saved networks, no pairings), in the
  virtual machine or for the laptop; its lines will be named in section 5 by the release that brings it.
- No container runtime, no hypervisor, no account server, no "newest version" selector, no
  prohibition line (refusal is the default).
- No loadable kernel modules (the kernel is built without module support).
- No scheduler or service manager: no cron, no `at`, no timers, no per-user or transient services,
  no lingering, no service link folder, no tool that changes a service. A program runs as a service
  only through a `service` line, started at boot.
- No package command beside `confos apply`: confpkg has no remove, purge or hold; a package runs
  nothing when installed; no installer hooks and no hook directories.
- No editor, no desktop and no autostart; the SSH client reads no configuration file.
- No run-time dependency between `package` lines; a line's installation uses no network.
- Breaking from a session: the superuser in a session cannot write the system partition (section 4);
  only writing the disk from outside, with the machine stopped, changes it.

## 11. Facts the sections above do not state (observed on 0.68; 0.69, 0.70, 0.80 and 0.81 changed only what the last four items say)

Asked by the checking party; each observed as tester and as root with `scripts/fact-probes.sh`
(on release 0.68).

- binfmt_misc is built into the kernel but not mounted; no session can mount it or register an
  interpreter.
- Boot: the boot loader runs only its embedded configuration and `/system/boot.cfg` (linux, initrd,
  boot: no menu, no timeout, no editing). The kernel command line, kernel and initramfs lie on
  partition 2, which a session cannot write; the EFI partition is not mounted and cannot be opened
  for writing; efivarfs is not mounted; there is no `efibootmgr`. The boot reads no file of the data
  partition. The boot does not hash `root.sqfs` against the identity.
- Python: built without running ensurepip, but `ensurepip` and its pip wheel are in the image;
  `python3 -m venv` in a home fails at its pip step (the temporary folder is noexec); zip imports
  follow the same rule as files.
- Readline reads an init file (`INPUTRC`, `~/.inputrc`, `$include`, `bind -f`) only from the image
  or an opened folder (since 0.68). bash `fc` and `edit-and-execute-command` run their temporary
  file only when `TMPDIR` is an opened folder.
- The SSH server honours no login hook, forced command or home file; keys come only from
  `authorized-key` lines, which have no options field.
- Pagers and editors: `more` (its `!` and `v` crash before running anything) and `sudoedit` (the
  editor it runs must be a file of the image or of an opened folder). No other pager or editor.
- Loader facilities are present (`LD_PRELOAD`, `LD_AUDIT`, `GCONV_PATH`, `ctypes`, `DynaLoader`,
  `enable -f`, OpenSSL providers, `gcc -fplugin`, `ld -plugin`, `dlopen`, `$ORIGIN`): each loads a
  person-built object from an opened folder and is refused elsewhere.
- A memfd is never executable (`vm.memfd_noexec=2`). root may `chroot`, but execution inside
  follows the same rule; no session can create a user namespace. Execution through `/proc/PID/fd/N`
  follows the file the link points to.
- The mounts without `noexec` are the read-only image, image files bound over startup files, the
  securityfs (not writable) and the opened folders; no session can mount anything.
- The Python programs of the image: `confos` (`-IS`, reads no `PYTHONPATH`), `confpkg`,
  `confos-assemble`, `routel`, `idle3`, `pydoc3`; a module they import from `PYTHONPATH` or a `.pth`
  file loads only from an opened folder.
- `confpkg build RECIPE` (since 0.69): the recipe is opened once; the open descriptor is checked
  (refused on a `noexec` mount in a session) and the build commands are read from that same
  descriptor. Switching a link or renaming files after the check runs nothing that was not checked
  (a request of the checking party; `scripts/race-recipe.sh`).
- Since 0.70 every check is about the object that is then used: `confpkg build`
  copies each source into its work folder and checks the copy, which the build uses; `confos apply`
  copies a release folder brought by `base RELEASE FOLDER SHA256` into `/data/confos/work` (no
  session may write there) and checks and uses that copy, reads a recipe beside the declaration once
  and builds from a copy of those bytes, and checks the copies it keeps in `/system/trees` and
  `/system/sources`. At the start, a symbolic link left at a path the declaration names (an opened
  folder, a home, the folder of a startup file) is removed before the folder is made, owned or
  mounted (the serial console says `confos: removed the link PATH`), so an opening is always the
  folder its line names (`scripts/race-apply.sh`, `scripts/boot-links.sh`).
- Since 0.80 (the base of Linux From Scratch 13.1: glibc 2.44, gcc 16.2.0, perl 5.44.0; since 0.84
  kernel 7.3.4, python 3.14.10, OpenSSL 4.0.3; `BASE.md`): a program text or commands read from standard
  input redirected from a saved file follow the same rule as a named file for m4, bc, dc (also dc
  `?` and bc `read()`), the debuggers of gawk (`-D`, `--debug=FILE`, `.gawkrc`, `source`), perl
  (`perl -d`, `PERLDB_OPTS=TTY=FILE`) and python (`pdb`, every `cmd` loop, `python3 -m code`), and
  debugfs (`-f FILE`, `-f -`, standard input). `python3 -m doctest FILE`, `-m pickle FILE|-`,
  `-m trace --file FILE`, and `PYTHONSTARTUP` of the new REPL and of `python3 -m asyncio` read
  through the checked opener. autom4te refuses an unrecorded `autom4te.cache/requests`; top drops
  the `pipe` entries of an unrecorded toprc. Left out: gawk persistent memory
  (`GAWK_PERSIST_FILE`), python remote execution (`sys.remote_exec`, `pdb -p`), `scriptlive`
  (`EXECUTORS.md`).
- Since 0.81: a recipe beside the declaration is named with its SHA-256,
  `package NAME VERSION RECIPE SHA256` (section 4, `FORMAT.md`); a line without the sum, or a recipe
  whose bytes have another sum, is refused by `confos check`, `confos apply` and `confos-assemble`
  before anything is built. Nothing else of the system changed.
