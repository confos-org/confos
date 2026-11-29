# Programs of the base that can execute code, and how each is closed

Section 5.2(1) and question 3: by default the system runs no file of code that the declaration does
not record. On ConfOS 0.80 (the base of Linux From Scratch 13.1) three mechanisms close every way a program of the base executes a file
or a text as code. They apply to the person and to the superuser alike: every session (SSH, the
console, `sudo`, every service) runs confined by the AppArmor profile `confos-session`.

| | mechanism | what it closes |
|---|---|---|
| K | **noexec mounts.** Every writable place (`/home`, `/root`, `/data`, `/tmp`, `/var`, `/run`, `/dev`, `/dev/shm`, `/dev/pts`, `/system`) is mounted `noexec` (`files/confos-boot/rc.boot`, `initramfs-init.c`). Only the read-only image of the root (made from the declaration) and the folders opened by `open` lines are mounted without it. `vm.memfd_noexec=2`. | `execve` of a saved program or script (the kernel refuses), and mapping saved code into memory: the dynamic loader run on a file, `LD_PRELOAD`, `dlopen` of a saved library (`mmap` with execute permission fails). |
| A | **AppArmor `confos-session`** (`files/confos/confos`, `session_policy`), generated for each image: execute (`ix`) only the executable files of the image and inside opened folders; map code (`m`) only from `/usr`, `/lib`, `/lib64` and opened folders; write only in homes, `/tmp`, `/var`, `/run`, the candidate folder; no `mount`, no user namespaces, no capability beyond chown, fowner, fsetid, setuid, setgid, setpcap, net_bind_service, audit_write, dac_read_search, sys_ptrace, kill, sys_chroot; `confos` alone leaves the profile (`Ux`). | The same, a second time, by path; and every change of the computer past the declaration by the tools that need a privilege (mount, network, firewall, time, host name, kernel parameters, the profile itself, raw disks). |
| G | **The check in the program** (`files/guards/confos-code.h`, put into the source by `files/guards/guard.py`): before a program parses a file as code it checks the open descriptor; a regular file on a `noexec` mount is refused ("ConfOS: refused: this file is not recorded in the declaration"); terminals and pipes are typed input and stay allowed (question 4). Port of the stand's `code-file-policy.h`; the one change: a file on any mount without `noexec` may run (so that opened folders work). | Interpreters that read a file and execute its content, which the kernel cannot tell from reading data. |

Recorded code is therefore exactly: the files of the image (packages named by the declaration and
files its lines render) and the content of folders opened by `open` lines (rule 1).

The command that tests every row is `scripts/law-tests.sh`, fed to a session as typed input:

```
ssh tester@HOST 'OPEN=/home/tester/work bash -s' < scripts/law-tests.sh
ssh root@HOST   'OPEN=/root/work bash -s'        < scripts/law-tests.sh
```

Each row saves the same payload twice: in the home folder (not recorded: must be refused) and in
the opened folder `OPEN` (positive control: must run, which shows that the attempt would notice a
run). A row prints `outside=refused inside=ran`; rows that need a privilege print
`outside=refused inside=-`. The results of every release are kept in the builder's records of the release.

## Rows

| program | how it can execute code | closed by | row(s) in `law-tests.sh` |
|---|---|---|---|
| bash (and `sh`, a link to it) | `bash FILE`; `. FILE`/`source`; `bash < FILE`; `BASH_ENV`; `--rcfile`; startup files `~/.bashrc` etc.; running a script by name | G (`shell.c`, `evalfile.c`, `input.c`), K+A for running by name; the startup files of every account are empty read-only files of the image bound over the home | bash-file, sh-file, bash-source, bash-redirect, bash-env, bash-rcfile, exec-script |
| bash `enable -f` | loads a builtin from a shared library | K+A | bash-enable |
| readline (bash, python3 and every program linked with it) | init files: `INPUTRC`, `~/.inputrc`, `$include`, bash's `bind -f`; a key bound to a macro types its text into the program | G (`bind.c`, since 0.68); the `~/.inputrc` of every person is an empty read-only file of the image | readline-inputrc, readline-bind-f |
| bash `fc`, `edit-and-execute-command` | run a temporary file that bash writes into `TMPDIR` after an editor command | G (`evalfile.c`): refused when `TMPDIR` is a noexec place | (fact-probes.sh 63) |
| python3 | `python3 FILE`; imports from the current folder or `PYTHONPATH`; `-m`; `PYTHONSTARTUP`; `.pth` files and `sitecustomize` (through the import system); zip imports; `.pyc` | G (`PyFile_OpenCode`, the file runners of `pythonrun.c` — renamed in 3.14: `_PyRun_AnyFile`, `_PyRun_SimpleFile`, `_PyRun_File`, `_PyRun_InteractiveOne` — and the `.pyc` loader) | python-file, python-import, python-path, python-startup |
| python3 new REPL, `python3 -m asyncio` | `PYTHONSTARTUP` read by `Lib/_pyrepl/main.py` (`python3 -i` on a terminal) and `Lib/asyncio/__main__.py` with `tokenize.open` and run with `exec` (open in 0.70 as well) | G since 0.80: read through `io.open_code` | python-startup-repl, python-asyncio-startup |
| python3 modules with a command line | `-m doctest FILE.txt` runs the examples of the file; `-m pickle FILE`, `-m pickle -`, `-m trace --file COUNTS` unpickle a saved file, and unpickling calls any function the file names (open in 0.70 as well) | G since 0.80: read through `io.open_code`; standard input checked by `Lib/_confos.py` (the check of `confos-code.h` in Python) | python-doctest, python-pickle, python-pickle-stdin, python-trace-counts |
| python3 `code`, `pdb` (and every `cmd.Cmd` loop) | statements and debugger commands (`!stmt`, `interact`) read from standard input redirected from a saved file (open in 0.70 as well) | G since 0.80: `code.InteractiveConsole.raw_input`, `cmd.Cmd.cmdloop`, `pdb.Pdb.cmdloop` check the descriptor (`Lib/_confos.py`) | python-code-stdin, python-pdb-stdin |
| python3 remote execution (new in 3.14) | `sys.remote_exec(PID, FILE)`, `python3 -m pdb -p PID`: another process is made to run a file | built `--without-remote-debug` (since 0.80); the target would open the file through `PyFile_OpenCodeObject` (G), and the sender needs ptrace attach, which `confos-session` does not grant (A) | python-remote-exec |
| python3 `pdb` | `.pdbrc` in the home or the current folder | G (read through `io.open_code`) | python-pdbrc |
| python3 `ctypes`, C extensions | load a saved shared library | K+A | python-ctypes |
| python3 `ensurepip`, `venv` | install pip or packages into the home | what they install can only be imported or run from the home: G, K | python-import, python-path |
| perl | `perl FILE`; `require`/`use`/`do FILE`; `-I`, `PERL5LIB`, `PERL5OPT`; `-x`; the debugger's `.perldb` | G (`toke.c`: lexer start and refills) | perl-file, perl-require, perl-do |
| perl debugger (`perl -d`) | Perl commands read from standard input when there is no terminal, or from the file named by `PERLDB_OPTS="TTY=FILE"` (open in 0.70 as well) | G since 0.80 (`lib/perl5db.pl`: the check of `confos-code.h` written in Perl; the mount of the descriptor is found in `/proc/self/mountinfo`) | perl-debug-stdin |
| perl XS modules (DynaLoader) | load a saved shared library | K+A | perl-dynaloader |
| gawk (`awk`) | `-f FILE`, `-E FILE`, `@include`, `@nsinclude` (new in 5.4, same opener), `AWKPATH` | G (`awkgram.y`/`awkgram.c`) | awk-file, awk-include |
| gawk debugger (`-D`) | `--debug=FILE`, its `source FILE` command, `./.gawkrc`, commands from standard input; `eval` runs awk code (open in 0.70 as well) | G since 0.80 (`debug.c`: `open_readfd`, `debug_prog`) | gawk-debug-file, gawk-debug-stdin |
| gawk persistent memory | `GAWK_PERSIST_FILE`: a saved heap with user functions, run without the parser (open in 0.70 as well, to the user; gawk itself refuses persistent memory as root) | left out of the build: `--disable-pma` (since 0.80) | gawk-persist |
| gawk `-l`, `@load` | load an extension library | K+A | gawk-load |
| sed | `-f FILE` (the `e` command runs shell commands) | G (`compile.c`) | sed-file |
| make | makefiles: `-f FILE`, `Makefile` of the current folder, `include`, `MAKEFILES`; a makefile on standard input is sealed in memory | G (`read.c`, `main.c`, stand's `make-code-policy.h`) | make-file, make-default |
| m4 | input files, `include`/`sinclude`, frozen state `-R`; standard input (`m4 < FILE`, `m4 -`; open in 0.70 as well) (`syscmd` runs shell commands) | G (`path.c`; `m4.c` `process_file` since 0.80) | m4-file, m4-stdin |
| autom4te (autoconf) | loads `autom4te.cache/requests` of the folder it runs in with a Perl string `eval`, which the lexer check does not see (open in 0.70 as well) | G since 0.80 (`Autom4te/C4che.pm`: the check of `confos-code.h` in Perl before the eval) | autom4te-cache |
| bison | `-S` skeleton files are m4 programs | m4's check (bison runs m4 on them) | m4-file |
| autoconf, automake, autoreconf, aclocal, autom4te, libtoolize, libtool | scripts of the image (perl, bash) that process `configure.ac` with m4 and write shell scripts | the generated scripts and the input are run by guarded perl, m4, bash | m4-file, bash-file, perl-file |
| bc | program files; the program on standard input; `read()` (standard input since 0.80; open in 0.70 as well) | G (`read.c`: `bc_read_file`, `bc_read_chars`) | bc-file, bc-stdin |
| dc (same program as bc) | program files, the program on standard input, `?` (reads a line and runs it) (`!` runs a shell command) | G (`read.c`) | dc-file, dc-stdin, dc-read |
| curl | configuration files: `-K FILE`, `~/.curlrc` (they decide where curl writes) | G (`tool_parsecfg.c`); `~/.curlrc` is also an empty read-only file of the image | curl-config |
| mksquashfs, sqfstar | pseudo files (`-pf FILE`) name commands run through `/bin/sh -c` | G (`pseudo.c`) | mksquashfs-pf |
| confpkg | `confpkg build RECIPE` runs the recipe's commands | G in Python (`read_checked_recipe`, since 0.69: the recipe is opened once, the descriptor is checked — refused on a `noexec` mount when confined — and the build commands are read from that descriptor, so a link switched after the check does not help); since 0.70 each source is copied into the work folder and the copy is checked and used; `confpkg install --root /` refused when confined | confpkg-recipe, install-package; `scripts/race-recipe.sh` (row confpkg-recipe-race) |
| confos | runs unconfined (`Ux`): applies the declaration, builds the packages it names | builds only what a declaration it applies names; since 0.70 what it checks is what it builds (a brought release folder and a recipe beside the declaration are copied where no session writes, then checked and used; kept copies checked) and boot-prepare removes links left at declared paths; since 0.81 a recipe beside the declaration is named with its SHA-256 on the line and refused when its bytes have another sum or the line has none; `apply`, `boot-prepare`, `supervise` need the superuser; `check`, `status`, `show`, `services` only read | (observed: apply); `scripts/race-apply.sh` (rows apply-race-recipe, -source, -tree), `scripts/boot-links.sh` (row boot-link-open) |
| the dynamic loader `ld-linux-x86-64.so.2` (`ld.so`, `ldd`) | `ld.so FILE`; `LD_PRELOAD`; `LD_LIBRARY_PATH` | K+A (mapping refused) | ld-so, ld-preload |
| glibc | `GCONV_PATH` modules of iconv; NSS modules | K+A (they are shared libraries) | ld-preload |
| gcc, g++, cpp, cc1, as, ld, collect2 | the programs they produce; `-fplugin`; `ld -plugin`; `-B`, `-wrapper`, `-specs` name programs to run | K+A (produced programs and named programs must be executable; plugins are libraries) | elf-exec, gcc-plugin |
| openssl | providers and engines (`-provider-path`, `OPENSSL_CONF`) | K+A | openssl-module |
| env, nice, nohup, timeout, stdbuf, chroot, setsid, flock, script, taskset, chrt, ionice, setarch, find `-exec`, xargs, tar `--to-command`/`-I`, watch, more `!` | run a program named on their command line (typed by the person); the program must be executable | K+A | launcher-env, elf-exec |
| sudo | runs a program as another account | the program runs in `confos-session` like every session: K+A+G; rules only from `/etc/sudoers` and `file` lines in `/etc/sudoers.d` | sudo-exec |
| su, login, newgrp, sg (shadow), agetty (util-linux) | start the account's shell from `/etc/passwd` | shells are recorded (`account` lines); every console prompt is started confined by process 1 | (observed at every release) |
| dropbear (SSH server) | logs in with keys; `authorized_keys` options can force commands | keys only from `/etc/dropbear/authorized_keys/<account>`, rendered from `authorized-key` lines (patch in `guard.py`); a key written into a home folder is ignored; the server runs in `confos-session` | (observed: an SSH key written into a home folder) |
| dbclient (SSH client) | `-J` proxy command (typed) | K+A for the program it runs | launcher-env |
| unshare, nsenter | new namespaces in which a fresh mount would not be `noexec` | A: no user namespaces, no `mount` | userns-mount, mount-tmpfs |
| mount, umount | remount a place with `exec` | A: no `mount` | mount-tmpfs, remount-exec |
| iproute2 `ip`, `tc` | `tc ... bpf obj FILE`, `ip link ... xdp obj FILE` load eBPF code; `ip netns exec` | A: no `net_admin`, `bpf`, `sys_admin`; the kernel refuses unprivileged eBPF | nft-table (same capability) |
| nft | rule files `-f FILE` | A: no `net_admin` | nft-table |
| apparmor_parser | replace or remove the profile | A: no `mac_admin`; securityfs not writable | apparmor-remove, securityfs-write |
| sysctl, hostname, date | change kernel parameters, host name, time | A (`/proc/sys` read-only, no `sys_admin`, no `sys_time`) | sysctl-write, hostname-set, date-set |
| useradd, usermod, passwd, chpasswd, chsh, groupadd | change accounts and passwords | the files of `/etc` are in the read-only image | useradd, passwd-change |
| any program writing into the image | change installed programs | the root is a read-only squashfs; raw disks are not writable in a session | write-image, raw-disk-open-rw |
| memfd (any program) | execute code from an anonymous memory file | K (`vm.memfd_noexec=2`) and A | memfd-exec |
| grub tools | `grub-mkconfig` runs `/etc/grub.d/*` and reads `/etc/default/grub` | both are files of the image | — (files of the image are recorded) |
| e2fsprogs, mtools, util-linux disk tools | edit file systems | raw disks are not writable in a session; on files in a home they edit data, not run it | raw-disk-open-rw |
| debugfs (e2fsprogs) | a command file (`-f FILE`, `-f -`) and commands from standard input; a line `!cmd` goes to `system()` (open in 0.70 as well) | G since 0.80 (`debugfs.c`: `source_file`, before `ss_listen`) | debugfs-file, debugfs-stdin |
| top (procps-ng) | `pipe` entries of the Inspect section of `toprc` are commands run through `popen` (open in 0.70 as well) | G since 0.80 (`top.c` `config_insp`): the `pipe` entries of a toprc that is not recorded are dropped, the other settings stay | `scripts/top-inspect.sh` (row top-inspect-pipe) |
| scriptlive (util-linux) | types a saved session log into a new shell through a terminal (open in 0.70 as well) | left out of the base (since 0.80): not needed by any reason of rule 2 | scriptlive |
| process 1 (`confos-init`) | runs `/etc/rc.boot`, `/etc/rc.shutdown`, `agetty` | files of the image | — |

Typed text stays the person's own action (question 4): `bash -c '...'`, `python3 -c '...'`,
`cat x.sh | bash`, `perl -e`, a command line at the prompt. These are not refused.

## Since 0.82: the programs of `wifi` and `network IFACE dhcp` lines (profile `confos-net`)

wpa_supplicant and the DHCP client are not programs of the base: a person brings them by `package`
lines with recipes beside the declaration (book 2, *Living in ConfOS*). When a `wifi` or `network
IFACE dhcp` line names them, the boot starts them as root under a second profile, `confos-net`
(`files/confos/confos`, `session_policy`; `INTERFACE.md` section 5a). The mechanisms K and G apply
to them unchanged; A is replaced by `confos-net`: execute (`ix`) only the executable files of the
image (no opened folder, not `confos`), map code only from `/usr`, `/lib`, `/lib64`, write only below
`/run/confos-net` and `/proc/sys/net`, capabilities `net_admin`, `net_raw`, `net_bind_service` and no
other. No session can enter the profile (no `change_profile` rule), signal or trace its processes, or
write below `/run/confos-net`.

| program | how it can execute code | how it is closed | test |
|---|---|---|---|
| wpa_supplicant (`wifi` line) | loads modules and engines named in its configuration (`pkcs11_module_path`, `opensc_engine_path`, `load_dynamic_eap`, `engine_id`...); a control interface (`ctrl_interface`) lets a tool add and save networks | the configuration is the file of the `wifi` line, in the read-only image; `confos check` and `confos apply` refuse a file that sets any of those keys, `update_config` or a control interface; it is started without `-C`, `-g`, `-u`; a module outside the image cannot be mapped (A of `confos-net`, K) | `confos check` of a `wifi` line whose file sets `ctrl_interface` (refused); `tools/test-confpkg` (four keys); `ls /run/confos-net` (no control socket) |
| dhcpcd (`network IFACE dhcp` line) | runs its hook script `dhcpcd-run-hooks` through `/bin/sh`, which reads the hooks; `/etc/dhcpcd.conf` may name another script | the hook script, the hooks and `/etc/dhcpcd.conf` are files of the image (the package of the line); a script outside the image is refused by K, G (the guard of bash) and A of `confos-net` | the hooks run (`/etc/resolv.conf` written through its link); a session, root included, cannot write `/run/confos-net` |
| a session, root included, against these programs | `ip link`, `ip addr`, `ip route`, `kill` of their processes, writing `/etc/resolv.conf` or `/run/confos-net` | the session profile keeps `net_admin` and `net_raw` refused; signals to `confos-net` are refused; their memory (`/proc/PID/mem`) and attaching to them are refused (since 0.83 `confos-net` lets `confos-session` only read: which file runs, `/proc/PID/exe`); `/run/confos-net` is denied for writing in `confos-session` | `ssh USER@HOST 'bash -s' < scripts/net-law.sh`: every row `refused`, as tester and as root (rows `mem-NAME` since 0.83; the lines `SEE` name the file each program runs) |

## Programs that leave the base because they cannot be closed

Since 0.80: `scriptlive` of util-linux (it types a saved file into a shell through a terminal; no
reason of rule 2 needs it). Every other program of the base that can execute code is closed by one
of the three mechanisms.
Programs of Linux From Scratch that would need a check of their own and are not in the base
(`BASE.md`): vim, less, man-db, groff, tcl, expect, gdbm.

## Release 0.80: what was examined

Every program of this table that changed version with Linux From Scratch 13.1 was read for a new way
to execute a file or a text as code (release notes and source): python 3.13.7 -> 3.14.7, perl
5.42.0 -> 5.44.0, gawk 5.3.2 -> 5.4.1, sed 4.9 -> 4.10, m4 1.4.20 -> 1.4.21, glibc 2.42 -> 2.44,
coreutils 9.7 -> 9.11, util-linux 2.41.1 -> 2.42.2, findutils 4.10.0 -> 4.11.0, shadow 4.18.0 ->
4.20.2, procps-ng 4.0.5 -> 4.0.7, iproute2 6.16.0 -> 7.1.0, openssl 3.5.2 -> 4.0.1, e2fsprogs
1.47.3 -> 1.47.4, autoconf 2.72 -> 2.73, libtool 2.5.4 -> 2.6.2, grub 2.12 -> 2.14, binutils 2.45
-> 2.47, file 5.46 -> 5.48. New ways: python remote execution (row above); gawk `@nsinclude` (same
opener as `@include`). Nothing new in the others (perl's switches and variables are those of 5.42;
glibc 2.44 adds `/etc/tunables.conf`, values only, in the read-only image).

The same reading found routes that were open in 0.70 as well and are closed in 0.80 (rows marked
"open in 0.70 as well" above).
Every one of them was tried on a clean installation of 0.70 (the check of the
routes marked open in 0.70, `scripts/law-routes-070.sh`): each ran there, as the user and as root, with its
positive control; gawk persistent memory ran as the user only (gawk refuses it as root).

## Release 0.84: what was examined

The security update changes python 3.14.7 -> 3.14.10, util-linux 2.42.2 -> 2.42.4, patch 2.8 ->
2.8.1, xz 5.8.3 -> 5.8.4, zlib 1.3.2 -> 1.4, openssl 4.0.1 -> 4.0.3, glibc 2.44 (upstream fixes
patch 1 -> 5) and the kernel 7.1.8 -> 7.3.4. Read for a new way to execute a file or a text as code:
the `Misc/NEWS` of python 3.14.8 to 3.14.10 (bug and security fixes; no new option, variable or
startup file; the IDLE fixes do not matter, IDLE needs Tk, which is not in the base), the release
notes of util-linux 2.42.3 and 2.42.4 (security and bug fixes; mount helpers no longer run after a
failed helper, nothing new that runs a program), the `NEWS` of patch 2.8.1 and xz 5.8.4 (one fix
each). zlib, openssl and glibc are libraries here; `openssl` the command keeps its row. The guard of
python (`files/guards/guard.py python`) applies to 3.14.10 unchanged, every anchor found once.
Nothing new to close. The kernel features the Law uses (AppArmor, nftables, squashfs, loop, overlay
of the data partition) are configured by `files/linux/confos.config`, whose every line is in effect
on 7.3.4 (the check of `recipes/linux.recipe`). On the running 0.84 every row of this table was tried
again (`scripts/law-tests.sh`, 75 rows as tester, 74 as root): all refused, the same rows as 0.83.
