---
title: Living in ConfOS
date: 29 November 2026
lang: en
documentclass: report
---

# Preface

## About this book

*Building ConfOS* ends with a computer that boots ConfOS 0.84 and builds all of its packages again by itself. This
book is about the days after that: how to read the declaration of your computer, how to bring a program onto it, how
to set it up, where your own work runs, what a refusal means, and how ConfOS is updated.

The words are those of *What is ConfOS*: a **declaration** is the text that describes the computer, a **line** names
one thing, to **apply** is to bring the computer into conformity with the declaration, and the declaration **in
force** is the one that the system applied last and reported as successful. Whatever is on the computer and whatever
it obeys comes from a line; everything else is data.

There is no catalogue of packages in ConfOS. A program that is not in the base enters through a recipe that you
write and a line that names it. Chapter 2 shows how any build instruction becomes such a recipe; chapter 7 has worked
examples.

## How the examples were made

This book starts where *Building ConfOS* ends: on the computer that its chapters 10 and 11 leave. That is the disk
that its section 10.2 assembles from `declarations/base.conf`, booted as in its section 10.3, with the line
`open /home/tester/build` of its section 11.1 applied. Every command in this book was performed on such a computer,
ConfOS 0.84 in a virtual machine (QEMU with KVM, 4 processors, 8 GiB of memory), on 29 November 2026 between
19:59 and 20:21 UTC, in the order of the book, from section 1.1 to the end of chapter 8, the Wi-Fi of section 3.6
included. Perform the book in its order and you see the outputs it shows, with three differences: the times and
dates; the identities of the declarations (a SHA-256 that covers `keys.conf`, which holds your own keys); and the
line numbers that the shell adds to its messages (see below). Some lines of output end with a blank (for
example those of `ip -br addr` in sections 3.5 and 3.6); the text keeps those blanks, but the PDF cannot show them.

There are two computers. **The machine** is the computer that runs ConfOS. **The other computer** is the host of
*Building ConfOS*, where the ConfOS tree (`$CONFOS`) and the sources (`$SRC`) of its section 2.4 are, and the key
pair whose public key `keys.conf` names. Commands typed on the other computer have the prompt `$`. So that
`ssh root@confos` reaches the machine (port 2222 of *Building ConfOS* 10.3), add these lines to `~/.ssh/config` on
the other computer:

```
Host confos
    HostName 127.0.0.1
    Port 2222
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
    LogLevel ERROR
    ServerAliveInterval 5
    ServerAliveCountMax 3
```

The machine makes a new host key at every boot, so `ssh` is told not to remember it and not to warn about it; the
last two lines end a connection within 15 seconds when the machine restarts. Then:

```
$ ssh root@confos confos status
APPLIED f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b
```

Commands typed on the machine have the prompt `ACCOUNT@HOST:FOLDER$`, or `#` for root. Log in with
`ssh root@confos`, `ssh tester@confos`, and from section 3.1 on `ssh sam@confos`. A session on the machine ends when
the machine restarts after an application; log in again.

The commands of each example were sent over SSH, one after another, into one login shell of the account its prompt
names, started from the other computer as `ssh ACCOUNT@confos bash -l -s` with the commands on its standard input.
So a message of the shell about a command it could not start names the line of its input, for example
`bash: line 7: ./hello.sh: Permission denied`; typed at a prompt of an interactive session (`ssh ACCOUNT@confos`
alone), the same message begins with `-bash:` and has no `line 7:`. The option `-l` matters: it makes the shell read
`/etc/profile`, which sets the search path and the language of the session. If you send the commands on the standard
input of `ssh ACCOUNT@confos` without a command, they run in the shell that the SSH server starts for the account:
its messages begin with `-bash: line N:`, and because it is not interactive and was not given `-l`, bash does not
read `/etc/profile` there, so the search path is the one the SSH server sets, `/usr/bin:/bin` (section 5.2).

The accounts are `tester` (from the base declaration), `sam` (added in section 3.1) and `root`. The host name is
`confos` until section 3.2 changes it to `workbench`.

## Changes of this text

29 November 2026, after the first check of this book (on its text for 0.81) by the case party: the book now starts
from the computer that *Building ConfOS* leaves (before, its examples were made on a disk assembled from `law.conf`,
with a separate `base.conf`); the steps that bring recipes, sources and other files onto the computer are commands
(sections 2.2, 3.6 and 7.1); every application is a command, the function `confos_apply` of section 1.3, with what it
printed; and every example was performed again on 0.82, in the order of the book, so that the outputs are those of
one machine from section 1.1 to the end.

29 November 2026, after the second check by the case party: the preface says how the shells of the examples were
started (`ssh ACCOUNT@confos bash -l -s`) and what the other ways of sending commands print (`-bash:` in the messages,
the search path `/usr/bin:/bin`); section 5.2 says which shells have which search path. No output changed.

29 November 2026, the text for ConfOS 0.83: every example performed again on 0.83, in the order of the book, so the
identities and the outputs are those of 0.83. Section 3.6 waits for the join of `wlan0` before it shows the logs
(after the third check by the case party: the logs were read before the join had happened, see there), shows the
tab that `wpa_passphrase` prints, and shows what a session may read of the programs of `wifi` and `network IFACE
dhcp` lines since 0.83: which file runs and its SHA-256, not their memory; chapter 8 says the same.

29 November 2026, after the final check by the case party (entry 127): sections 6.2 and 6.4 take only `recipes/`,
`files/` and `tools/` from the repository (`git archive RELEASE recipes files tools`), so that the checksum of the
tree, and with it the `base` line, is the same for a reader whose copy is the published repository; before, the whole
tree of the tag was taken, and its checksum differed between copies. The whole book was performed again on 0.83 in
its order, so the outputs of every chapter are those of that one run.

29 November 2026, after the final check by the case party (entries 128-134): the preface names the times of the run
whose outputs are shown and says that blanks at line ends are kept; the excerpts of the serial console in sections
2.3, 3.8 and 6.3 and the durations of the applications are those of the same run; the empty line that section 5.3
prints is shown; section 7.3 says when the kernel message after `login:` appears; sections 3.6 and 8.5 say where the
source files of a recipe are looked for (the kernel recipe of section 3.6 takes the source and the files of the
kernel from the release in force). No command changed.

29 November 2026, the text for ConfOS 0.84, a security update (the programs that the security advisories of Linux
From Scratch named moved to fixed versions, among them the kernel, now 7.3.4, and Python, now 3.14.10): every example
performed again on 0.84, in the order of the book, so the identities, versions and outputs are those of 0.84; the
kernel recipe of section 3.6 names `linux 7.3.4` and its source.

# 1. The declaration

## 1.1 Where it is

On a running ConfOS the declaration that the next application will apply, the *candidate*, is
`/data/confos/declaration.conf`. Only root can read the folder `/data/confos`; the files that lines name (recipes,
sources, files to place) lie beside the declaration, in that folder or below it. On the machine of this book:

```
root@confos:~# ls -l /data/confos
total 12
-rw-r--r-- 1 root root 1957 Nov 29 19:59 declaration.conf
-rw-r--r-- 1 root root  204 Nov 29 19:23 keys.conf
-rw-r--r-- 1 root root   35 Nov 29 19:23 sudoers-tester
```

The declaration is one description in two files: `declaration.conf` includes `keys.conf`, the file of SSH keys that
you wrote in *Building ConfOS* 10.2. `sudoers-tester` is not a part of the description; it is a file that a line of
`declaration.conf` places into the image. `declaration.conf` is `declarations/base.conf` of the ConfOS tree under the
name that the disk always gives to the main file (which is why its first line calls it the declaration of the base
system), with the line of *Building ConfOS* 11.1 at its end. Everything in it except its 63 `package` lines:

```
root@confos:~# grep -v "^package" /data/confos/declaration.conf
# ConfOS: the declaration of the base system (release 0.84).
# Every package of the base, the settings of a virtual machine, an account for a person.
# The SSH keys are in a second file of the same description (keys.conf), written by whoever
# builds the system: see INTERFACE.md.
base 0.84
setting hostname confos
setting timezone Etc/UTC
setting locale C.UTF-8
network auto 10.0.2.15/24 10.0.2.2
account tester 1000 1000 users /bin/bash /home/tester
file /etc/sudoers.d/tester 0440 57ffd9aff278fe5993a0ac2476083dc8b9eca94164369543970daa388df28992 sudoers-tester
include keys.conf
open /home/tester/build
```

## 1.2 How to read a line

A line is split into words the way a shell splits a command: spaces separate words, quotes keep spaces inside a
word, and `#` starts a comment. The first word is the kind of the line; the other words say what it names. One line
names one thing, and a second line for the same thing is an error (section 8.3 shows the message).

Anyone can read the declaration in force, without root: `confos show` prints every file of it. Counting the first
words gives the kinds of lines a declaration uses:

```
root@confos:~# confos show | grep -v '^#' | awk 'NF {print $1}' | sort | uniq -c
      1 account
      2 authorized-key
      1 base
      1 file
      1 include
      1 network
      1 open
     63 package
      3 setting
```

ConfOS 0.84 knows fifteen kinds of lines:

| kind | names | chapter |
|---|---|---|
| `base` | the release whose recipes and rules apply | 6 |
| `include` | another file of the same description | 1 |
| `package` | a program, built from a recipe of the base or of your own | 2 |
| `account`, `group`, `password`, `authorized-key` | the accounts and how they log in | 3 |
| `setting` | host name, time zone, language, kernel parameters | 3 |
| `network` | a fixed address, or an address by DHCP | 3 |
| `wifi` | the saved wireless networks of an interface | 3 |
| `service` | a program started at boot | 3 |
| `rule` | a rule of the packet filter | 3 |
| `file` | a file placed into the image | 5 |
| `compile` | a C program compiled into the image | 5 |
| `open` | a folder where your own scripts and programs run | 4 |

Chapter 8 gives every kind with all its words.

## 1.3 The identity, and what is in force

Every declaration has an identity, a SHA-256 that names it. `confos check` reads the candidate, checks it and prints
its identity; `confos status` prints the identity of the declaration in force:

```
root@confos:~# cd /data/confos
root@confos:/data/confos# confos check
OK f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b 73 lines
root@confos:/data/confos# confos status
APPLIED f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b
```

When the two identities are equal, as here, the candidate is the law. They stay equal until a file of the
declaration is edited.

For a declaration of several files the identity is the SHA-256 of a short list: for each file, in the order the
files are read (the main file first, each included file where its `include` line stands), its name, a zero byte,
the SHA-256 of its bytes, and a new line. You can compute it yourself:

```
root@confos:/data/confos# for f in declaration.conf keys.conf; do printf '%s\0%s\n' $f $(sha256sum < $f | cut -d' ' -f1); done | sha256sum
f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b  -
```

The name of the main file is part of the identity, so the same lines under another name are another declaration.
That is why *Building ConfOS* 10.2 says that the first application of a disk assembled from `base.conf` makes a new
generation: on the disk the main file is called `declaration.conf`.

A line that you have written and not yet applied is not law. The way from a candidate to the law is always the same:

1. edit the files in `/data/confos` (as root);
2. `confos check`: nothing is changed, the lines are checked, the new identity is printed;
3. `confos apply`: the packages that the store lacks are built, a new root is made from the lines and from nothing
   else, and the computer restarts into it;
4. `confos status` prints `APPLIED` and the new identity. This is the report of success.

Because the connection ends with the restart, apply from the other computer and wait there. Every application in
this book is done with this shell function; type it once into the shell of the other computer (and again in every
new shell there):

```
confos_apply() {
  local new
  new=$(ssh root@confos 'confos check' | cut -d' ' -f2)
  ssh root@confos 'confos apply' | grep -v '^installed '
  until ssh root@confos 'confos status' 2>/dev/null | grep -qx "APPLIED $new"; do sleep 5; done
  ssh root@confos 'confos status'
}
```

It takes the new identity from `confos check`, runs `confos apply` on the machine and shows what it prints (without
the lines `installed NAME-VERSION`, one for each package of the new root), waits until the machine is up again with
the new declaration in force, and prints the report of success, `APPLIED` and the new identity. If `confos apply`
refuses the declaration, it prints `confos: REASON` and nothing changes; the loop then waits in vain, so stop it with
Ctrl+C.

The applications of this book took between 31 and 61 seconds each, from `confos_apply` to its last
line, including the restart and the building of the small packages they needed; the two of section 3.8 that add and
remove a service that cannot stay up took 51 and 45 seconds (the boot waits 20 seconds for it); one that builds a
kernel of your own (section 3.6) took 7 minutes 47 seconds.

# 2. A program: a recipe and a line

## 2.1 Programs of the base

`package NAME VERSION` installs a program of the base: it is built from the recipe `recipes/NAME.recipe` of the
release that the `base` line names, and that recipe must have that version. The 63 `package` lines of the base declaration are of this
form, for example `package python 3.14.10` or `package nftables 1.1.7`. A program of the base that you do not need
can be left out by removing its line, as long as the system keeps the seven packages it cannot do without
(base-files, glibc, bash, linux, confos-boot, confos, confpkg).

## 2.2 hello-2.12.3: a program of your own

### Introduction to hello

GNU hello prints a greeting. It is the smallest real program with the usual build of `./configure` and `make`, so it
shows every step of bringing a program onto ConfOS.

- Download: https://ftp.gnu.org/gnu/hello/hello-2.12.3.tar.gz
- SHA-256: `0d5f60154382fee10b114a1c34e785d8b1f492073ae2d3a6f7b147687b366aa0` (the signature beside it,
  `hello-2.12.3.tar.gz.sig`, was verified with the GNU keyring, `https://ftp.gnu.org/gnu/gnu-keyring.gpg`)
- Size: 1.1 MiB
- Licence: GPL-3.0
- Needs at build time: nothing beyond the build set (section 8.5)

### The recipe

The instruction in its file `INSTALL` is:

```
     ./configure
     make
     make install
```

As a recipe:

```
name: hello
version: 2.12.3
source: hello-2.12.3.tar.gz 0d5f60154382fee10b114a1c34e785d8b1f492073ae2d3a6f7b147687b366aa0
build:
./configure --prefix=/usr
make
make DESTDIR=$DEST install
```

`--prefix=/usr`
:   The program goes to `/usr/bin`, not to `/usr/local/bin`, which is not on the search path of ConfOS.

`make DESTDIR=$DEST install`
:   Install into the empty folder `$DEST` instead of into the running system. What lies in `$DEST` afterwards is the
    content of the package.

### Bringing the source and the recipe

The recipe and its source lie beside the declaration, here in `/data/confos/programs/hello/`. They are made on the
other computer and sent to the machine: the machine has no name servers until section 3.6, so it cannot download,
and its base has no editor (chapter 7 brings one). On the other computer, in a folder of your own:

```
$ mkdir -p programs/hello
$ curl -fL -o programs/hello/hello-2.12.3.tar.gz https://ftp.gnu.org/gnu/hello/hello-2.12.3.tar.gz
$ sha256sum programs/hello/hello-2.12.3.tar.gz
0d5f60154382fee10b114a1c34e785d8b1f492073ae2d3a6f7b147687b366aa0  programs/hello/hello-2.12.3.tar.gz
$ cat > programs/hello/hello.recipe << 'EOF'
> name: hello
> version: 2.12.3
> source: hello-2.12.3.tar.gz 0d5f60154382fee10b114a1c34e785d8b1f492073ae2d3a6f7b147687b366aa0
> build:
> ./configure --prefix=/usr
> make
> make DESTDIR=$DEST install
> EOF
$ tar -c programs/hello | ssh root@confos 'tar -x --no-same-owner -C /data/confos'
```

(`curl` also prints a table of its progress, left out here.) The checksum that `sha256sum` prints must be the one
above. The SSH server of ConfOS has no file transfer of its own, so files travel through `tar`; `--no-same-owner`
makes root the owner of what arrives, so that root may change or remove it later.

### The line

The line names the recipe and its SHA-256. A line without the checksum is refused, and the message tells the
checksum that the file has:

```
root@confos:~# cd /data/confos
root@confos:/data/confos# ls -l programs/hello
total 1168
-rw-rw-r-- 1 root root 1189208 Nov 29 20:00 hello-2.12.3.tar.gz
-rw-rw-r-- 1 root root     186 Nov 29 20:00 hello.recipe
root@confos:/data/confos# echo "package hello 2.12.3 programs/hello/hello.recipe" >> declaration.conf
root@confos:/data/confos# confos check; echo "exit $?"
confos: declaration.conf:77: package hello 2.12.3 programs/hello/hello.recipe: a recipe beside the declaration needs its SHA-256 on the line ('package NAME VERSION RECIPE SHA256'); the file programs/hello/hello.recipe has sha256 2f0ef9483f04ce421f2513d2361e6917a2484388d307b7063630566a6d077b69
exit 1
root@confos:/data/confos# sed -i '$d' declaration.conf
root@confos:/data/confos# echo "package hello 2.12.3 programs/hello/hello.recipe $(sha256sum programs/hello/hello.recipe | cut -d" " -f1)" >> declaration.conf
root@confos:/data/confos# tail -1 declaration.conf
package hello 2.12.3 programs/hello/hello.recipe 2f0ef9483f04ce421f2513d2361e6917a2484388d307b7063630566a6d077b69
root@confos:/data/confos# confos check
OK 0cef642b35e5aceb441c38b7abd17d874071ca8e4d5decc2c6b699a5e1e3e811 74 lines
```

The checksum is a word of the line, so the identity of the declaration covers the recipe: change one byte of the
recipe and the line no longer fits it.

### Applying

On the other computer, with the function of section 1.3:

```
$ confos_apply
APPLYING 0cef642b35e5aceb441c38b7abd17d874071ca8e4d5decc2c6b699a5e1e3e811
building hello 2.12.3 from /data/confos/work/recipes/hello/hello.recipe
SELECTED 0cef642b35e5aceb441c38b7abd17d874071ca8e4d5decc2c6b699a5e1e3e811; restarting; after the restart `confos status` prints APPLIED 0cef642b35e5aceb441c38b7abd17d874071ca8e4d5decc2c6b699a5e1e3e811
APPLIED 0cef642b35e5aceb441c38b7abd17d874071ca8e4d5decc2c6b699a5e1e3e811
```

After the restart, logged in again:

```
root@confos:~# hello
Hello, world!
root@confos:~# command -v hello
/usr/bin/hello
tester@confos:~$ hello
Hello, world!
```

### Contents

Every package carries a passport, kept in the image as `/usr/lib/confpkg/NAME.passport`: the source and the recipe
with their checksums, the packages that were installed while it was built (the declaration in force included), and
every file with its mode, owner, size and checksum.

```
root@confos:~# head -12 /usr/lib/confpkg/hello.passport
confpkg 1
name hello
version 2.12.3
source hello-2.12.3.tar.gz sha256 0d5f60154382fee10b114a1c34e785d8b1f492073ae2d3a6f7b147687b366aa0
recipe hello.recipe sha256 2f0ef9483f04ce421f2513d2361e6917a2484388d307b7063630566a6d077b69
built-with apparmor-4.1.8 autoconf-2.73 ... (the 63 packages of the base) ... declaration-f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b ... zstd-1.5.7
dir usr 0755 0:0
dir usr/bin 0755 0:0
file usr/bin/hello 0755 0:0 65048 73665010f2058087344310f693460d6661e44046bdf8bf584cc7b220de344d64
root@confos:~# ls -l /system/packages/hello-*
-rw-r--r-- 1 root root 23368 Nov 29 20:00 /system/packages/hello-2.12.3.confpkg
```

(The line `built-with` is one long line; the middle of it is left out here.)

The package holds one file, `/usr/bin/hello`. The manual page, the info pages and the translations that
`make install` wrote were removed by the package tool, which leaves documentation out of every package (section 8.5).

## 2.3 Removing a line

Remove the line and apply, and what the line brought is no longer on the computer:

```
root@confos:~# cd /data/confos
root@confos:/data/confos# sed -i '/^package hello /d' declaration.conf
root@confos:/data/confos# confos check
OK f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b 73 lines
$ confos_apply
APPLYING f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b
SELECTED f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b; restarting; after the restart `confos status` prints APPLIED f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b
APPLIED f94e1656ac343e3bb385bcf046e475950059f7f5fef5dd4a06b86843f9fb688b
root@confos:~# hello; echo "exit $?"
bash: line 3: hello: command not found
exit 127
root@confos:~# ls /usr/lib/confpkg/hello.passport /system/packages/hello-*
ls: cannot access '/usr/lib/confpkg/hello.passport': No such file or directory
ls: cannot access '/system/packages/hello-*': No such file or directory
root@confos:~# ls /data/confos/programs/hello
hello-2.12.3.tar.gz
hello.recipe
```

The serial console showed what the new generation removed once it had started: the generation of the declaration
with the hello line (`0cef642b...`, section 2.2) and the package that only it named:

```
removing /system/generations/0cef642b35e5aceb441c38b7abd17d874071ca8e4d5decc2c6b699a5e1e3e811 (no line of the declaration in force brings it)
removing /system/packages/hello-2.12.3.confpkg (no line of the declaration in force brings it)
```

The recipe and the source stay in `/data/confos`: they are your files, and the next time you write the line, the
program is built from them again. The identity is again `f94e1656...`, the same as before the line was added: the
same files are the same declaration, and now it is also the one in force.

## 2.4 Any build instruction becomes a recipe and a line

Linux distributions have catalogues of packages, and the Beyond Linux From Scratch book has a page for each of
hundreds of programs. ConfOS has neither. Instead, the instruction that comes with a program, in its `README` or
`INSTALL` or on its web page, is turned into a recipe. The rules are few:

| the instruction says | in the recipe |
|---|---|
| download a file | a `source:` line with the file name and its SHA-256; the file lies beside the recipe (section 8.5 says where else a file is looked for) |
| apply a patch | the patch as one more `source:` line, and `patch -Np1 -i $SOURCES/NAME.patch` |
| `./configure`, `make`, `make test` | the same commands; `--prefix=/usr`, and `--sysconfdir=/etc` where the program reads settings |
| `make install`, as root | `make DESTDIR=$DEST install`, as nobody in particular: the package is made from `$DEST` |
| `install -m755 prog /usr/bin` | `install -Dm755 prog $DEST/usr/bin/prog` |
| first install library X | `needs: X`, and a `package` line for X too if the program uses X when it runs |
| a configuration file to edit before building | the edited file as a `source:` line, copied in by the recipe (section 3.6 does this for wpa_supplicant) |
| create a user, enable a service, edit a file in `/etc` | not in the recipe: an `account`, `service` or `file` line |

Some instructions cannot be followed as they stand:

- **The build downloads nothing.** Everything the build uses must be a `source:` line with its checksum. An
  instruction that runs `git clone`, `pip install` or `cargo build` with downloads becomes a recipe only when every
  file it would fetch is named as a source.
- **The build tools are those of the base.** The base has GNU make, autoconf, automake, libtool, pkgconf, perl and
  Python, but no cmake, meson or ninja. A program that needs one of them needs a recipe for that tool first, and its
  line applied before the program's own line.
- **A library of your own must be installed before what needs it is built.** A recipe's `needs:` must be installed on
  the running system when it is built. If the library is your own, apply its line first and the program's line
  after the restart (section 3.6 shows the message when both are applied at once).
- **The commands run under `bash -e`.** The first command that fails stops the build, and the application fails
  without changing the declaration in force.

The recipe has a fixed form (section 8.5): a head of `key: value` lines, then a line `build:`, then the commands.
The package tool removes documentation, libtool archives and empty folders, moves files into the merged layout
(`/usr/bin`, `/usr/lib`) and strips the programs, so a recipe need not do any of this.

# 3. Settings by lines

## 3.1 Accounts

`account NAME UID GID GROUPS SHELL HOME`
:   An account; `UID` and `GID` may be `auto`.

`group NAME GID`
:   A group.

`password NAME HASH`
:   A password for the console, as a crypt hash.

`authorized-key NAME TYPE KEY`
:   An SSH key with which the account logs in.

These lines are the only source of accounts. The tools of shadow are on the computer, but they cannot change
anything, root included:

```
root@confos:~# id sam
id: ‘sam’: no such user
root@confos:~# useradd -m sam; echo "exit $?"
useradd: cannot lock /etc/passwd; try again later.
exit 1
```

An account for `sam`, with a key to log in (the key of `tester`, copied for the example; the keys are shortened
here), a password for the console with a hash made by `openssl passwd`, and a group:

```
root@confos:~# cd /data/confos
root@confos:/data/confos# echo "account sam auto auto users /bin/bash /home/sam" >> declaration.conf
root@confos:/data/confos# grep '^authorized-key tester' keys.conf | sed 's/^authorized-key tester /authorized-key sam /' >> keys.conf
root@confos:/data/confos# cut -c1-40 keys.conf
authorized-key root ssh-ed25519 AAAAC3Nz
authorized-key tester ssh-ed25519 AAAAC3
authorized-key sam ssh-ed25519 AAAAC3Nza
root@confos:/data/confos# openssl passwd -6 -salt examplesalt "an example password"
$6$examplesalt$7gi4onMIkp1RSHsSDRwvdfgl70cP0ONFues2N36d6PxhsRNzlTEEdxn0JRmmsFGt5j9Cd1nArp9Ervb6AxX/I1
root@confos:/data/confos# echo "password sam $(openssl passwd -6 -salt examplesalt "an example password")" >> declaration.conf
root@confos:/data/confos# echo "group staff 2000" >> declaration.conf
root@confos:/data/confos# tail -3 declaration.conf | cut -c1-60
account sam auto auto users /bin/bash /home/sam
password sam $6$examplesalt$7gi4onMIkp1RSHsSDRwvdfgl70cP0ONF
group staff 2000
root@confos:/data/confos# confos check
OK d369cb8d2f9de6892d9fa3d13211e59073b25642e924b6777d3543a892171c16 77 lines
```

Use a salt of your own, or leave `-salt` out. Apply, on the other computer:

```
$ confos_apply
APPLYING d369cb8d2f9de6892d9fa3d13211e59073b25642e924b6777d3543a892171c16
SELECTED d369cb8d2f9de6892d9fa3d13211e59073b25642e924b6777d3543a892171c16; restarting; after the restart `confos status` prints APPLIED d369cb8d2f9de6892d9fa3d13211e59073b25642e924b6777d3543a892171c16
APPLIED d369cb8d2f9de6892d9fa3d13211e59073b25642e924b6777d3543a892171c16
```

After the restart:

```
root@confos:~# id sam
uid=1001(sam) gid=1001(sam) groups=1001(sam),999(users)
root@confos:~# grep ^sam: /etc/passwd
sam:x:1001:1001:sam:/home/sam:/bin/bash
root@confos:~# grep ^sam: /etc/shadow | cut -c1-40
sam:$6$examplesalt$7gi4onMIkp1RSHsSDRwvd
root@confos:~# getent group staff
staff:x:2000:
root@confos:~# ls -ld /home/sam
drwxr-x--- 3 sam sam 4096 Nov 29 20:02 /home/sam
```

`auto` gave 1001, because the numbers are handed out in the order of the lines from 1000, and 1000 is taken by
`tester`. The declaration does not promise this number: on another computer, with other lines, it may be another.
Write the number when it matters.

The new home already holds the start files of the shells and of a few programs, empty and owned by root (logged in
as `sam`: `ssh sam@confos`):

```
sam@confos:~$ ls -la
total 12
drwxr-x--- 3 sam  sam  4096 Nov 29 20:02 .
drwxr-xr-x 4 root root 4096 Nov 29 20:02 ..
-rw-r--r-- 1 root root    0 Jan  1  2026 .bash_login
-rw-r--r-- 1 root root    0 Jan  1  2026 .bash_logout
-rw-r--r-- 1 root root    0 Jan  1  2026 .bash_profile
-rw-r--r-- 1 root root    0 Jan  1  2026 .bashrc
-rw-r--r-- 1 root root    0 Jan  1  2026 .curlrc
-rw-r--r-- 1 root root    0 Jan  1  2026 .inputrc
-rw-r--r-- 1 root root    0 Jan  1  2026 .pdbrc
-rw-r--r-- 1 root root    0 Jan  1  2026 .profile
drwxr-xr-x 2 root root 4096 Nov 29 20:02 .ssh
```

A start file is code that a program runs by itself; written by the account, it would run commands that no line
records. So these files are part of the image, and they cannot be changed.

Over SSH only keys are accepted; a password is for the console. Keep a `password` line for at least one account that
may use `sudo` or for root: chapter 5 shows when the console is the only way left into the computer. A right is a
file: the base declaration lets `tester` use `sudo` through the line `file /etc/sudoers.d/tester ...` (section 8.1).

## 3.2 Time

`setting timezone ZONE`
:   A zone of tzdata (default `Etc/UTC`).

The clock and the zone cannot be changed from a session:

```
root@confos:~# date -s "2027-01-01 12:00"; echo "exit $?"
date: cannot set date: Operation not permitted
Fri Jan  1 12:00:00 UTC 2027
exit 1
root@confos:~# ln -sf /usr/share/zoneinfo/Europe/Berlin /etc/localtime; echo "exit $?"
ln: failed to create symbolic link '/etc/localtime': Read-only file system
exit 1
```

(`date` prints the time it was asked to set, but the clock did not change.) With the line, and in the same edit
the host name (section 3.4) and the language (section 3.3), which are settings too:

```
root@confos:~# cd /data/confos
root@confos:/data/confos# sed -i -e 's/^setting hostname confos$/setting hostname workbench/' -e 's|^setting timezone Etc/UTC$|setting timezone Europe/Berlin|' -e 's/^setting locale C.UTF-8$/setting locale en_US.UTF-8/' declaration.conf
root@confos:/data/confos# grep ^setting declaration.conf
setting hostname workbench
setting timezone Europe/Berlin
setting locale en_US.UTF-8
root@confos:/data/confos# confos check
OK c3dd186c5b825cf57edff607c03ea71b97d6f8dcd7b12a03cd52bd1c69d559e9 77 lines
$ confos_apply
APPLYING c3dd186c5b825cf57edff607c03ea71b97d6f8dcd7b12a03cd52bd1c69d559e9
SELECTED c3dd186c5b825cf57edff607c03ea71b97d6f8dcd7b12a03cd52bd1c69d559e9; restarting; after the restart `confos status` prints APPLIED c3dd186c5b825cf57edff607c03ea71b97d6f8dcd7b12a03cd52bd1c69d559e9
APPLIED c3dd186c5b825cf57edff607c03ea71b97d6f8dcd7b12a03cd52bd1c69d559e9
```

After the restart the prompt shows the new host name:

```
root@workbench:~# hostname; date; locale | head -2
workbench
Sun Nov 29 09:03:03 PM CET 2026
LANG=en_US.UTF-8
LC_CTYPE="en_US.UTF-8"
```

The time zone and the language are in force (section 3.3).

## 3.3 Language

`setting locale NAME`
:   `C.UTF-8` (the default), `en_US.UTF-8`, `C` or `POSIX`: the language (`LANG`) of every session, login shells and
    SSH commands alike, and of every service.

Section 3.2 changed this line of the declaration to `en_US.UTF-8` (a second `setting locale` line would be refused as
a duplicate). After that application:

```
root@workbench:~# cat /etc/locale.conf
LANG=en_US.UTF-8
tester@workbench:~$ echo LANG=$LANG; locale | head -3; date
LANG=en_US.UTF-8
LANG=en_US.UTF-8
LC_CTYPE="en_US.UTF-8"
LC_NUMERIC="en_US.UTF-8"
Sun Nov 29 09:03:03 PM CET 2026
tester@workbench:~$ bash -lc 'echo "LANG in a login shell: $LANG"'
LANG in a login shell: en_US.UTF-8
tester@workbench:~$ LANG=C.UTF-8 date
Sun Nov 29 21:03:03 CET 2026
```

Since ConfOS 0.82 the line reaches every session: the SSH server passes the language of the line to every command,
and the start file of the shells, `/etc/profile`, reads it from `/etc/locale.conf` for every login shell. Services
get it as well. (In 0.81 the line wrote only `/etc/locale.conf`, and every session had `C.UTF-8`.) A person may still
choose another language for one command or one session, as the last command does: that is the person's own action
and changes nothing on the computer.

## 3.4 Host name and kernel parameters

`setting hostname NAME`
:   The host name (default `confos`).

`setting sysctl:KEY VALUE`
:   A kernel parameter, set at every start, for example `setting sysctl:net.ipv4.ip_forward 0`.

Section 3.2 changed the host name by its line; by hand it is refused:

```
root@workbench:~# hostname anothername; echo "exit $?"
hostname: cannot set name to ‘anothername’: Operation not permitted
exit 1
```

## 3.5 A wired network with a fixed address

`network IFACE ADDRESS/PREFIX [GATEWAY]`
:   A fixed address on the interface `IFACE` (or `auto`, the first network interface), with a default route through
    `GATEWAY` when it is given.

The declaration of the base has the line that QEMU's user network expects:

```
network auto 10.0.2.15/24 10.0.2.2
```

The boot sets this address before any session starts. Nothing else is configured: there is no automatic address
from router advertisements, IPv6 is off on every interface without an IPv6 `network` line, and no session can add
an address or a route, root included:

```
root@workbench:~# ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
eth0             UP             52:54:00:12:34:56 <BROADCAST,MULTICAST,UP,LOWER_UP> 
sit0@NONE        DOWN           0.0.0.0 <NOARP> 
root@workbench:~# ip -br addr
lo               UNKNOWN        127.0.0.1/8 ::1/128 
eth0             UP             10.0.2.15/24 
sit0@NONE        DOWN           
root@workbench:~# ip addr add 10.0.2.99/24 dev eth0; echo "exit $?"
RTNETLINK answers: Operation not permitted
exit 2
```

(`sit0` is a tunnel interface that the kernel makes by itself; it stays down.)

To change the address, change the line and apply. On a network that gives addresses by DHCP, the line is `network
IFACE dhcp` (since ConfOS 0.82; section 3.6).

## 3.6 Network and Wi-Fi

### Introduction

This section is written for any computer: the Wi-Fi chip and its firmware are your own, and you find out what they
are as chapter 10.4 of *Building ConfOS* explains. The examples were performed in the virtual machine of this book,
which has no radio of its own; its kernel was given two simulated radios instead, and the second one played the
access point of a protected network, so that every step, joining the network included, could be tried. The radio of
a real computer has not been tried.

What a computer needs for each kind of network:

- **A wired network with a fixed address**: the driver of the network card in the kernel, and one `network` line
  (section 3.5).
- **A network that gives addresses by DHCP**: in addition, a DHCP client, a program that asks the network for an
  address, a route and the name servers, and the line `network IFACE dhcp`.
- **Wi-Fi**: in addition, the kernel's wireless stack, the driver and the firmware of the chip, a program that joins
  a protected network (wpa_supplicant, which needs the library libnl), and the saved networks, the names and keys of
  the networks the computer may join: the line `wifi IFACE FILE SHA256`.

`network IFACE dhcp`
:   The address, the default route and the name servers of `IFACE` (or `auto`) are asked from the network. The boot
    starts `/usr/sbin/dhcpcd -B -4 IFACE`. The address the network gives is what this line leaves open: the
    declaration does not show it and does not promise it. `/etc/resolv.conf` is a link of the image to
    `/run/confos-net/resolv.conf`, which only the DHCP client writes.

`wifi IFACE FILE SHA256`
:   The saved networks of the interface `IFACE`: `FILE` is a configuration of wpa_supplicant beside the declaration,
    pinned by its SHA-256; it is written into the image as `/etc/confos/wifi/IFACE.conf`, mode 0600. The boot starts
    `/usr/sbin/wpa_supplicant -i IFACE -c /etc/confos/wifi/IFACE.conf -D nl80211`. A file that asks for a control
    interface (`ctrl_interface`), for writing itself (`update_config`), or for modules and engines that would load
    code (`pkcs11_module_path`, `opensc_engine_path`, `load_dynamic_eap`, `engine_id` and the like) is refused.

The two programs are not in the base: you bring them, and libnl, by recipes of your own, as below. They are not
services either. The boot starts them as root under a profile of their own, `confos-net`: they may change the network
(the rights `net_admin` and `net_raw`), they run only files of the image, and they write only below `/run/confos-net`.
No session, root included, can enter that profile, stop these programs, or write where they write, and a session
still cannot change an address, a route or an interface. `confos services` lists them with the state `line`, and
their output is in `/run/confos-net/`. Since ConfOS 0.83 a session may see which file such a program runs and its
SHA-256, as for every other process (`readlink /proc/PID/exe`, `sha256sum /proc/PID/exe`), and so match it with the
passport of its package; their memory stays closed: no session may read it, attach to them or signal them.

The files of this section are described first and then written, all together, on the other computer ("Bringing the
files" below); the two applications come after that.

### The kernel: wireless stack, driver and firmware

The kernel of ConfOS has the wireless stack built in (`CONFIG_CFG80211` and `CONFIG_MAC80211`), but no driver for a
Wi-Fi chip. A driver, and the firmware file most chips need, enter through a kernel of your own: the recipe of the
base kernel with your list of options added, beside the declaration, named on the `package linux` line with its
SHA-256. *Building ConfOS*, chapter 10.4, shows how to find the driver and the firmware of your chip, how to build
the firmware into the kernel (`CONFIG_EXTRA_FIRMWARE`), and the recipe `kernel/linux.recipe`; `HARDWARE.md` in the
ConfOS tree has one worked example, a laptop with a Broadcom BCM43602 chip, which is an example, not the rule. For
the virtual machine of this section the list of options, `kernel/my-hardware.config`, is one line, the kernel's
simulated radios, and the recipe is the one of *Building ConfOS* 10.4 with the SHA-256 of that list.

### libnl-3.12.0

libnl is a library that programs use to talk to the kernel through netlink, the kernel's interface for network
settings. wpa_supplicant uses it to control the Wi-Fi chip through the wireless stack (nl80211).

- Download: https://github.com/thom311/libnl/releases/download/libnl3_12_0/libnl-3.12.0.tar.gz
- SHA-256: `fc51ca7196f1a3f5fdf6ffd3864b50f4f9c02333be28be4eeca057e103c0dd18` (equal to the checksum file its author
  publishes beside it)
- Size: 1.1 MiB
- Licence: LGPL-2.1
- Needs at build time: bison and flex (both in the base)

Its recipe, `wifi/libnl.recipe`, builds it with `./configure --prefix=/usr --sysconfdir=/etc --disable-static`:

`--sysconfdir=/etc`
:   The files of settings of the library go to `/etc` of the image, not to `/usr/etc`.

`--disable-static`
:   Only the shared libraries are built.

Contents: the libraries of the family in `/usr/lib`, among them `libnl-3.so.200.26.0` with its links `libnl-3.so`
and `libnl-3.so.200`, and their headers. Every file is listed in the passport, `/usr/lib/confpkg/libnl.passport`.

### dhcpcd-10.5.2

dhcpcd is a DHCP client: it asks the network for an address, a route and the name servers, sets them, and renews
the address while the computer runs.

- Download: https://github.com/NetworkConfiguration/dhcpcd/releases/download/v10.5.2/dhcpcd-10.5.2.tar.xz
- SHA-256: `3e476657fdb6eeb38b277da3a48d0ac0113ecce5858ebdcddff2b629faed52b4`
- Size: 282 KiB
- Licence: BSD
- Needs at build time: nothing beyond the build set

Its recipe, `wifi/dhcpcd.recipe`, gives `./configure` these options besides `--prefix=/usr --sysconfdir=/etc`:

`--libexecdir=/usr/lib/dhcpcd`
:   The folder for the scripts that dhcpcd runs itself (its hooks), inside the image. One of them writes the name
    servers into `/etc/resolv.conf`, that is, through its link, into `/run/confos-net/resolv.conf`.

`--runstatedir=/run/confos-net`, `--dbdir=/run/confos-net/dhcpcd`
:   Its running state and its leases go below `/run/confos-net`, the only place the profile `confos-net` lets it
    write. A recipe that keeps them elsewhere builds, but the program cannot work under the line.

`--disable-privsep`
:   Without the separation of privileges, which needs an account of its own (`_dhcpcd`).

Contents: `/usr/sbin/dhcpcd`, its hooks and `/etc/dhcpcd.conf`; every file is listed in
`/usr/lib/confpkg/dhcpcd.passport`.

### wpa_supplicant-2.12

wpa_supplicant joins a Wi-Fi network: it finds the network, proves that it knows the key (WPA2 or WPA3), and keeps
the connection. It reads the networks it may join from one configuration file, the file of the `wifi` line.

- Download: https://w1.fi/releases/wpa_supplicant-2.12.tar.gz
- SHA-256: `08e23937e16d0155e55cab2b51f51fbe10d80a1aa91c4e15442645059b737ef6`
- Size: 4.1 MiB
- Licence: BSD
- Needs at build time: libnl (above) and openssl (in the base)

The build options of wpa_supplicant are a file of their own, `.config`. Here it is a second source of the recipe,
`wifi/wpa_supplicant.config`, pinned by its SHA-256 like the source, and the recipe copies it into place:

`CONFIG_DRIVER_NL80211=y`, `CONFIG_LIBNL32=y`
:   Talk to the chip through the kernel's wireless stack, with libnl 3.

`CONFIG_TLS=openssl`
:   The cryptography comes from OpenSSL of the base.

`CONFIG_SAE=y`
:   WPA3 (Simultaneous Authentication of Equals) besides WPA2.

`CONFIG_BACKEND=file`
:   The networks are read from a file.

`CONFIG_AP=y`
:   wpa_supplicant may also be an access point. Only the example needs it, for its second simulated radio; leave it
    out on your own computer.

No control interface is compiled in (`CONFIG_CTRL_IFACE` is not set), so no program can talk to wpa_supplicant while
it runs, and the control program `wpa_cli` is not installed: only the program and `wpa_passphrase`.

The line of wpa_supplicant needs a second application. A recipe's `needs:` must be installed on the running system
when the recipe is built, and libnl, a package of your own, is installed only by the application that brings it.
Applied in the same application as libnl, the build of wpa_supplicant stops (`needed packages not installed: libnl`)
and nothing changes. So it comes in the second application below.

### The saved networks

A saved network is a setting, so it is a line. The example has three files: `wifi/client.conf`, the network that
`wlan0` joins; `wifi/client-ctrl.conf`, the same with a control interface, which the `wifi` line refuses; and
`wifi/ap.conf`, the access point that the second simulated radio, `wlan1`, plays. On your own computer you write only
the first, for your own network; `wpa_passphrase NAME PASSPHRASE` (once wpa_supplicant is installed) prints a network
block with the key derived from the passphrase, which may stand in it instead of the passphrase.

### Bringing the files

On the other computer, in the folder of section 2.2 (the progress tables of `curl` are switched off with `-sS`):

```
$ mkdir -p kernel wifi
$ cat > kernel/my-hardware.config << 'EOF'
> # My computer: options on top of the ConfOS kernel configuration.
> # A virtual machine has no radio: two simulated Wi-Fi radios (wlan0, wlan1) stand in for a real chip.
> CONFIG_MAC80211_HWSIM=y
> EOF
$ sha256sum kernel/my-hardware.config
013babf61398be7c7c6446b588cc1767f74d903552a0d2a540e1c5480602ca91  kernel/my-hardware.config
$ cat > kernel/linux.recipe << 'EOF'
> name: linux
> version: 7.3.4
> source: linux-7.3.4.tar.xz b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f
> source: files/linux adbc635945c2b7f12e9b00b4e65bfd4277650fccfbc67d9f83ac36aa02c62fa0
> source: my-hardware.config 013babf61398be7c7c6446b588cc1767f74d903552a0d2a540e1c5480602ca91
> needs: bc flex bison elfutils openssl perl
> option: strip=no
> build:
> make mrproper
> make defconfig
> scripts/kconfig/merge_config.sh -m .config $SOURCES/linux/confos.config $SOURCES/my-hardware.config
> make olddefconfig
> # every requested line must have survived the resolution of dependencies
> cat $SOURCES/linux/confos.config $SOURCES/my-hardware.config | grep -v '^#' | grep . | while read -r line; do
>   case $line in
>     *=n) grep -qx "# ${line%=n} is not set" .config || ! grep -q "^${line%=n}=" .config ;;
>     *) grep -qx "$line" .config ;;
>   esac || { echo "kernel option not in effect: $line"; exit 1; }
> done
> make KBUILD_BUILD_TIMESTAMP="2026-01-01 00:00:00 UTC" KBUILD_BUILD_USER=confos KBUILD_BUILD_HOST=confos bzImage
> release=$(make -s kernelrelease)
> install -Dm644 arch/x86/boot/bzImage $DEST/boot/vmlinuz-$release
> install -Dm644 .config $DEST/boot/config-$release
> echo $release > $DEST/boot/kernel-release
> EOF
$ curl -fsSL -o wifi/libnl-3.12.0.tar.gz https://github.com/thom311/libnl/releases/download/libnl3_12_0/libnl-3.12.0.tar.gz
$ curl -fsSL -o wifi/dhcpcd-10.5.2.tar.xz https://github.com/NetworkConfiguration/dhcpcd/releases/download/v10.5.2/dhcpcd-10.5.2.tar.xz
$ curl -fsSL -o wifi/wpa_supplicant-2.12.tar.gz https://w1.fi/releases/wpa_supplicant-2.12.tar.gz
$ sha256sum wifi/libnl-3.12.0.tar.gz wifi/dhcpcd-10.5.2.tar.xz wifi/wpa_supplicant-2.12.tar.gz
fc51ca7196f1a3f5fdf6ffd3864b50f4f9c02333be28be4eeca057e103c0dd18  wifi/libnl-3.12.0.tar.gz
3e476657fdb6eeb38b277da3a48d0ac0113ecce5858ebdcddff2b629faed52b4  wifi/dhcpcd-10.5.2.tar.xz
08e23937e16d0155e55cab2b51f51fbe10d80a1aa91c4e15442645059b737ef6  wifi/wpa_supplicant-2.12.tar.gz
$ cat > wifi/libnl.recipe << 'EOF'
> name: libnl
> version: 3.12.0
> source: libnl-3.12.0.tar.gz fc51ca7196f1a3f5fdf6ffd3864b50f4f9c02333be28be4eeca057e103c0dd18
> needs: bison flex
> build:
> ./configure --prefix=/usr --sysconfdir=/etc --disable-static
> make
> make DESTDIR=$DEST install
> EOF
$ cat > wifi/dhcpcd.recipe << 'EOF'
> name: dhcpcd
> version: 10.5.2
> source: dhcpcd-10.5.2.tar.xz 3e476657fdb6eeb38b277da3a48d0ac0113ecce5858ebdcddff2b629faed52b4
> build:
> ./configure --prefix=/usr --sysconfdir=/etc --libexecdir=/usr/lib/dhcpcd \
>             --runstatedir=/run/confos-net --dbdir=/run/confos-net/dhcpcd --disable-privsep
> make
> make DESTDIR=$DEST install
> EOF
$ cat > wifi/wpa_supplicant.config << 'EOF'
> CONFIG_DRIVER_NL80211=y
> CONFIG_LIBNL32=y
> CONFIG_TLS=openssl
> CONFIG_SAE=y
> CONFIG_BACKEND=file
> CONFIG_AP=y
> EOF
$ sha256sum wifi/wpa_supplicant.config
a50199b713d9ae45731136fd991d42075dbf017011a9651cf9dd0e5b5494b53f  wifi/wpa_supplicant.config
$ cat > wifi/wpa_supplicant.recipe << 'EOF'
> name: wpa_supplicant
> version: 2.12
> source: wpa_supplicant-2.12.tar.gz 08e23937e16d0155e55cab2b51f51fbe10d80a1aa91c4e15442645059b737ef6
> source: wpa_supplicant.config a50199b713d9ae45731136fd991d42075dbf017011a9651cf9dd0e5b5494b53f
> needs: libnl openssl
> build:
> cd wpa_supplicant
> cp $SOURCES/wpa_supplicant.config .config
> make BINDIR=/usr/sbin LIBDIR=/usr/lib
> install -Dm755 wpa_supplicant $DEST/usr/sbin/wpa_supplicant
> install -Dm755 wpa_passphrase $DEST/usr/bin/wpa_passphrase
> EOF
$ cat > wifi/client.conf << 'EOF'
> network={
>     ssid="confos-test"
>     key_mgmt=WPA-PSK
>     psk="a test passphrase"
> }
> EOF
$ cat > wifi/client-ctrl.conf << 'EOF'
> ctrl_interface=/run/confos-net/wpa
> network={
>     ssid="confos-test"
>     psk="a test passphrase"
> }
> EOF
$ cat > wifi/ap.conf << 'EOF'
> network={
>     ssid="confos-test"
>     mode=2
>     frequency=2412
>     key_mgmt=WPA-PSK
>     proto=RSN
>     pairwise=CCMP
>     group=CCMP
>     psk="a test passphrase"
> }
> EOF
$ tar -c kernel wifi | ssh root@confos 'tar -x --no-same-owner -C /data/confos'
tar: wifi/client-ctrl.conf: time stamp 2026-11-29 21:03:12 is 0.057882001 s in the future
tar: wifi/wpa_supplicant.recipe: time stamp 2026-11-29 21:03:12 is 0.048379714 s in the future
tar: wifi/ap.conf: time stamp 2026-11-29 21:03:12 is 0.048332365 s in the future
tar: wifi/dhcpcd.recipe: time stamp 2026-11-29 21:03:12 is 0.048314191 s in the future
tar: wifi/client.conf: time stamp 2026-11-29 21:03:12 is 0.048301167 s in the future
tar: wifi/libnl.recipe: time stamp 2026-11-29 21:03:12 is 0.048288463 s in the future
tar: wifi/wpa_supplicant-2.12.tar.gz: time stamp 2026-11-29 21:03:12 is 0.020421221 s in the future
tar: wifi/wpa_supplicant.config: time stamp 2026-11-29 21:03:12 is 0.020272352 s in the future
tar: wifi: time stamp 2026-11-29 21:03:12 is 0.020224412 s in the future
```

The checksums that `sha256sum` prints must be those of the recipes: the three sources as above, and the two files
you wrote, `my-hardware.config` and `wpa_supplicant.config`, as named on the `source:` lines of `linux.recipe` and
`wpa_supplicant.recipe`. A file you write differently (another list of options for your own chip) has another
checksum: write that one into the `source:` line. The other two `source:` lines of `linux.recipe` are not brought:
`linux-7.3.4.tar.xz` and the folder `files/linux` (the ConfOS configuration of the kernel) are the source and the
files of the kernel of the release in force, which the computer keeps in `/system/sources/` and in its tree
`/system/tree/`, and a source that is not beside the recipe or the declaration is looked for there (section 8.5).

### A network that gives addresses by DHCP

The kernel line, the two package lines, and `network eth0 dhcp` instead of the fixed address of the base, applied
together (the user network of QEMU has a DHCP server):

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# ls kernel wifi
kernel:
linux.recipe
my-hardware.config

wifi:
ap.conf
client.conf
client-ctrl.conf
dhcpcd-10.5.2.tar.xz
dhcpcd.recipe
libnl-3.12.0.tar.gz
libnl.recipe
wpa_supplicant-2.12.tar.gz
wpa_supplicant.config
wpa_supplicant.recipe
root@workbench:/data/confos# sed -i "s|^package linux 7.3.4\$|package linux 7.3.4 kernel/linux.recipe $(sha256sum kernel/linux.recipe | cut -d' ' -f1)|" declaration.conf
root@workbench:/data/confos# sed -i 's|^network auto 10.0.2.15/24 10.0.2.2$|network eth0 dhcp|' declaration.conf
root@workbench:/data/confos# grep -n '^package linux \|^network' declaration.conf
66:package linux 7.3.4 kernel/linux.recipe 192b9ce5d2bc23f94d85aa339c10dfa10bb86ea4fa77161d80ce35a90020139e
72:network eth0 dhcp
root@workbench:/data/confos# echo "package libnl 3.12.0 wifi/libnl.recipe $(sha256sum wifi/libnl.recipe | cut -d" " -f1)" >> declaration.conf
root@workbench:/data/confos# echo "package dhcpcd 10.5.2 wifi/dhcpcd.recipe $(sha256sum wifi/dhcpcd.recipe | cut -d" " -f1)" >> declaration.conf
root@workbench:/data/confos# tail -2 declaration.conf
package libnl 3.12.0 wifi/libnl.recipe 6f2870b9806fc6fcdc71c1d42f21c5b871fba6f31386b7fb6432ab48d1f84da0
package dhcpcd 10.5.2 wifi/dhcpcd.recipe 294632b1731e7a4a6753831c29afc51962b2066431e1d1fda3715b3be963e6c4
root@workbench:/data/confos# confos check
OK 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641 79 lines
$ confos_apply
APPLYING 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641
building linux 7.3.4 from /data/confos/work/recipes/linux/linux.recipe
building libnl 3.12.0 from /data/confos/work/recipes/libnl/libnl.recipe
building dhcpcd 10.5.2 from /data/confos/work/recipes/dhcpcd/dhcpcd.recipe
SELECTED 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641; restarting; after the restart `confos status` prints APPLIED 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641
APPLIED 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641
```

The application built the kernel, libnl and dhcpcd inside the computer (7 minutes 47 seconds from `confos_apply` to its last line with 4 processors). After the
restart:

```
root@workbench:~# grep -E 'CONFIG_MAC80211_HWSIM=|CONFIG_CFG80211=' /boot/config-*
CONFIG_CFG80211=y
CONFIG_MAC80211_HWSIM=y
root@workbench:~# ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
eth0             UP             52:54:00:12:34:56 <BROADCAST,MULTICAST,UP,LOWER_UP> 
wlan0            DOWN           02:00:00:00:00:00 <BROADCAST,MULTICAST> 
wlan1            DOWN           02:00:00:00:01:00 <BROADCAST,MULTICAST> 
hwsim0           DOWN           12:00:00:00:00:00 <BROADCAST,MULTICAST> 
sit0@NONE        DOWN           0.0.0.0 <NOARP> 
root@workbench:~# confos services
dhcp-eth0 line 183 /usr/sbin/dhcpcd -B -4 eth0
root@workbench:~# ip -4 -br addr show eth0; ip route
eth0             UP             10.0.2.15/24 
default via 10.0.2.2 dev eth0 proto dhcp src 10.0.2.15 metric 1002 
10.0.2.0/24 dev eth0 proto dhcp scope link src 10.0.2.15 metric 1002 
root@workbench:~# ls -l /etc/resolv.conf; cat /etc/resolv.conf
lrwxrwxrwx 1 root root 27 Jan  1  2026 /etc/resolv.conf -> /run/confos-net/resolv.conf
# Generated by dhcpcd from eth0.dhcp
# /etc/resolv.conf.head can replace this line
nameserver 10.0.2.3
# /etc/resolv.conf.tail can replace this line
root@workbench:~# cat /run/confos-net/dhcp-eth0.log
dhcpcd-10.5.2 starting
eth0: waiting for carrier
eth0: carrier acquired
DUID 00:01:00:01:32:9f:43:48:52:54:00:12:34:56
eth0: IAID 00:12:34:56
eth0: soliciting a DHCP lease
eth0: offered 10.0.2.15 from 10.0.2.2
eth0: probing address 10.0.2.15/24
eth0: leased 10.0.2.15 for 86400 seconds
eth0: adding route to 10.0.2.0/24
eth0: adding default route via 10.0.2.2
root@workbench:~# cat /proc/$(pgrep -x dhcpcd)/attr/current
confos-net (enforce)
```

The interfaces of the two simulated radios, `wlan0` and `wlan1`, are there; `eth0` got its address, its route and
its name server from the network, the DHCP client runs under `confos-net`, and the SSH connections of the examples
come in through that address. On your own computer the interface of your chip appears in the same way, under the
name the kernel gives it.

### Joining the network

The `wifi` line refuses a file with a control interface; then the line of wpa_supplicant, the client on `wlan0`, the
access point on `wlan1`, and a fixed address on each of the two radios:

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# cp declaration.conf try.conf
root@workbench:/data/confos# echo "wifi wlan0 wifi/client-ctrl.conf $(sha256sum wifi/client-ctrl.conf | cut -d" " -f1)" >> try.conf
root@workbench:/data/confos# confos check try.conf; echo "exit $?"
confos: try.conf:82: wifi wlan0: wifi/client-ctrl.conf line 1: 'ctrl_interface' is refused (a control interface, a rewrite of the file, or code named by the file)
exit 1
root@workbench:/data/confos# rm try.conf
root@workbench:/data/confos# echo "package wpa_supplicant 2.12 wifi/wpa_supplicant.recipe $(sha256sum wifi/wpa_supplicant.recipe | cut -d" " -f1)" >> declaration.conf
root@workbench:/data/confos# echo "wifi wlan0 wifi/client.conf $(sha256sum wifi/client.conf | cut -d" " -f1)" >> declaration.conf
root@workbench:/data/confos# echo "network wlan0 192.168.77.2/24" >> declaration.conf
root@workbench:/data/confos# echo "wifi wlan1 wifi/ap.conf $(sha256sum wifi/ap.conf | cut -d" " -f1)" >> declaration.conf
root@workbench:/data/confos# echo "network wlan1 192.168.77.1/24" >> declaration.conf
root@workbench:/data/confos# tail -5 declaration.conf
package wpa_supplicant 2.12 wifi/wpa_supplicant.recipe 8cbc17a58679e19df0f89d9ae02906ba16b4dd6cd7880d5e043a791e4a27fec3
wifi wlan0 wifi/client.conf baf3ce5ce2cb03deff5ff38f276ce6f8f2a347545b3e3deef6b1fe64053a9494
network wlan0 192.168.77.2/24
wifi wlan1 wifi/ap.conf 4a6ba29a5b63fe31c89375948e37a5258b3bc82d4de70094e4f3bab0d2ab4582
network wlan1 192.168.77.1/24
root@workbench:/data/confos# confos check
OK 0bdf1dee25fcff39c58d935e1b4b1acb90d787023fc68eba867c85e60e862806 84 lines
$ confos_apply
APPLYING 0bdf1dee25fcff39c58d935e1b4b1acb90d787023fc68eba867c85e60e862806
building wpa_supplicant 2.12 from /data/confos/work/recipes/wpa_supplicant/wpa_supplicant.recipe
SELECTED 0bdf1dee25fcff39c58d935e1b4b1acb90d787023fc68eba867c85e60e862806; restarting; after the restart `confos status` prints APPLIED 0bdf1dee25fcff39c58d935e1b4b1acb90d787023fc68eba867c85e60e862806
APPLIED 0bdf1dee25fcff39c58d935e1b4b1acb90d787023fc68eba867c85e60e862806
```

After the restart:

```
root@workbench:~# confos services
dhcp-eth0 line 188 /usr/sbin/dhcpcd -B -4 eth0
wifi-wlan0 line 189 /usr/sbin/wpa_supplicant -i wlan0 -c /etc/confos/wifi/wlan0.conf -D nl80211
wifi-wlan1 line 192 /usr/sbin/wpa_supplicant -i wlan1 -c /etc/confos/wifi/wlan1.conf -D nl80211
root@workbench:~# until grep -q CTRL-EVENT-CONNECTED /run/confos-net/wifi-wlan0.log; do sleep 1; done
root@workbench:~# cat /run/confos-net/wifi-wlan0.log
Successfully initialized wpa_supplicant
wlan0: SME: Trying to authenticate with 02:00:00:00:01:00 (SSID='confos-test' freq=2412 MHz)
wlan0: Trying to associate with 02:00:00:00:01:00 (SSID='confos-test' freq=2412 MHz)
wlan0: Associated with 02:00:00:00:01:00
wlan0: CTRL-EVENT-SUBNET-STATUS-UPDATE status=0
wlan0: WPA: Key negotiation completed with 02:00:00:00:01:00 [PTK=CCMP GTK=CCMP]
wlan0: CTRL-EVENT-CONNECTED - Connection to 02:00:00:00:01:00 completed [id=0 id_str=]
root@workbench:~# cat /run/confos-net/wifi-wlan1.log
Successfully initialized wpa_supplicant
wlan1: interface state UNINITIALIZED->ENABLED
wlan1: AP-ENABLED 
wlan1: CTRL-EVENT-CONNECTED - Connection to 02:00:00:00:01:00 completed [id=0 id_str=]
wlan1: AP-STA-CONNECTED 02:00:00:00:00:00
wlan1: EAPOL-4WAY-HS-COMPLETED 02:00:00:00:00:00
root@workbench:~# ip -br addr show wlan0
wlan0            UP             192.168.77.2/24 
root@workbench:~# ls -l /etc/confos/wifi/
total 1
-rw------- 1 root root  84 Jan  1  2026 wlan0.conf
-rw------- 1 root root 161 Jan  1  2026 wlan1.conf
root@workbench:~# cat /proc/$(pgrep -f '^/usr/sbin/wpa_supplicant -i wlan0')/attr/current
confos-net (enforce)
root@workbench:~# readlink /proc/$(pgrep -f '^/usr/sbin/wpa_supplicant -i wlan0')/exe
/usr/sbin/wpa_supplicant
root@workbench:~# sha256sum /proc/$(pgrep -f '^/usr/sbin/wpa_supplicant -i wlan0')/exe
91e2838bab9af39a874d48837d973058390c61891db9b5e2bb971f3e26e2bb36  /proc/189/exe
root@workbench:~# grep usr/sbin/wpa_supplicant /usr/lib/confpkg/wpa_supplicant.passport
file usr/sbin/wpa_supplicant 0755 0:0 1478104 91e2838bab9af39a874d48837d973058390c61891db9b5e2bb971f3e26e2bb36
root@workbench:~# head -c 1 /proc/$(pgrep -f '^/usr/sbin/wpa_supplicant -i wlan0')/mem; echo "exit $?"
head: cannot open '/proc/189/mem' for reading: Permission denied
exit 1
root@workbench:~# ip link set wlan0 down; echo "exit $?"
RTNETLINK answers: Operation not permitted
exit 2
root@workbench:~# kill $(pgrep -f '^/usr/sbin/wpa_supplicant -i wlan0'); echo "exit $?"
bash: line 27: kill: (189) - Permission denied
exit 1
root@workbench:~# echo "network={}" >> /etc/confos/wifi/wlan0.conf; echo "exit $?"
bash: line 29: /etc/confos/wifi/wlan0.conf: Read-only file system
exit 1
root@workbench:~# echo "nameserver 192.0.2.1" > /etc/resolv.conf; echo "exit $?"
bash: line 31: /etc/resolv.conf: Permission denied
exit 1
root@workbench:~# ls /run/confos-net/
dhcpcd
dhcp-eth0.log
resolv.conf
wifi-wlan0.log
wifi-wlan1.log
tester@workbench:~$ cat /etc/confos/wifi/wlan0.conf
cat: /etc/confos/wifi/wlan0.conf: Permission denied
tester@workbench:~$ wpa_passphrase example-network "example passphrase"
network={
	ssid="example-network"
	#psk="example passphrase"
	psk=923016b176eeb686bba280deae2ec679fe4eb91017fbbd20695d1b08293e580f
}
```

The join takes some seconds after the start. In a check of this text, on 0.83, the first session after the restart
began 10 seconds after the start of the kernel: the log of `wlan0` then held only its first line and `wlan0` was
`DOWN`. The kernel reported `wlan0: associated` on the serial console 14 seconds after the start, and from then on
the logs and `UP` were as shown. The `until` line waits for that: it ends when the client has written
`CTRL-EVENT-CONNECTED`. `wpa_passphrase` indents the lines of its block with a tab (the PDF of this book shows the
tab as spaces).

The client on `wlan0` found the network, proved its key and completed the WPA2 handshake with the access point on
`wlan1`; a session sees which file each of these programs runs and its checksum, the same as in the passport of
wpa_supplicant, but cannot read their memory; both programs, and the DHCP client, run under `confos-net`. The saved network is in the image, readable only
by root and writable by nobody; root in a session can neither take the interface down, nor stop the program, nor
change the saved network or the name servers. To add, change or remove a network, change the file, write its new
SHA-256 into the line, and apply.

On your own computer there is no access point line: one `wifi` line for the interface of your chip and
`network IFACE dhcp` for its address, for example

```
wifi wlan0 wifi/home.conf SHA256
network wlan0 dhcp
```

### Removing the Wi-Fi lines

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# sed -i '/^wifi /d; /^network wlan/d; /^package wpa_supplicant /d' declaration.conf
root@workbench:/data/confos# confos check
OK 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641 79 lines
$ confos_apply
APPLYING 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641
SELECTED 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641; restarting; after the restart `confos status` prints APPLIED 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641
APPLIED 48425f573ee27fcad5074f5205088e96633af374a6fee2bbedd1aa82ac756641
root@workbench:~# confos services
dhcp-eth0 line 182 /usr/sbin/dhcpcd -B -4 eth0
root@workbench:~# ls /etc/confos/wifi; command -v wpa_supplicant || echo "no wpa_supplicant"
ls: cannot access '/etc/confos/wifi': No such file or directory
no wpa_supplicant
```

The programs, the saved networks and the package of wpa_supplicant left the computer with their lines. The kernel of
your own, libnl, the DHCP client of `eth0` and its line stay, because their lines stay; the rest of this book runs
with them.

## 3.7 Bluetooth (waiting for a change of ConfOS)

Bluetooth needs the same kind of preparation: the driver and often a firmware file in your own kernel, and in user
space the BlueZ programs, which need D-Bus and GLib. A pairing is a setting, so it would be a line. ConfOS 0.84 has
none of these programs and no line for pairings, and the programs would need a right of their own, as the programs of
Wi-Fi have one. This section will describe it when a release brings it.

## 3.8 Services and the packet filter

`service NAME enabled|disabled /PATH/PROGRAM [ARG...]`
:   A program started at boot, and started again whenever it ends. It runs as root, confined exactly like a session;
    its output goes to `/var/log/confos/NAME.log`.

`rule NAME 'add rule inet confos input ...'`
:   One rule of the packet filter, added to the input chain in the order of the names.

A service that only waits, and a rule that drops the telnet port:

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# echo "service ticker enabled /usr/bin/sleep infinity" >> declaration.conf
root@workbench:/data/confos# echo "rule no-telnet 'add rule inet confos input tcp dport 23 drop'" >> declaration.conf
root@workbench:/data/confos# confos check
OK 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4 81 lines
$ confos_apply
APPLYING 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4
SELECTED 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4; restarting; after the restart `confos status` prints APPLIED 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4
APPLIED 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4
```

After the restart:

```
root@workbench:~# confos services
ticker enabled 183 /usr/bin/sleep infinity
dhcp-eth0 line 184 /usr/sbin/dhcpcd -B -4 eth0
root@workbench:~# cat /proc/$(pgrep -x sleep)/attr/current
confos-session (enforce)
root@workbench:~# ls -l /var/log/confos/
total 0
-rw-r--r-- 1 root root 0 Nov 29 21:13 ticker.log
root@workbench:~# confos rules | grep -B2 -A3 'dport 23'
	chain input {
		type filter hook input priority filter; policy accept;
		tcp dport 23 drop
	}
}
root@workbench:~# nft flush ruleset; echo "exit $?"
Error: Could not process rule: Operation not permitted
flush ruleset
^^^^^^^^^^^^^^
Error: Operation not permitted (perhaps you must be root?)
exit 1
```

A service must stay up. Since ConfOS 0.82 one that cannot is reported, and the computer stays reachable: the SSH
server starts before the boot waits for the services, and after 20 seconds the boot names every enabled service that
has no process and goes on. A service that ends at once:

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# echo "service broken enabled /usr/bin/false" >> declaration.conf
root@workbench:/data/confos# confos check
OK 68fbfe6016bc52ee83078a9a86d86a43a949f4c99406a547f9a916477fa79084 82 lines
$ confos_apply
APPLYING 68fbfe6016bc52ee83078a9a86d86a43a949f4c99406a547f9a916477fa79084
SELECTED 68fbfe6016bc52ee83078a9a86d86a43a949f4c99406a547f9a916477fa79084; restarting; after the restart `confos status` prints APPLIED 68fbfe6016bc52ee83078a9a86d86a43a949f4c99406a547f9a916477fa79084
APPLIED 68fbfe6016bc52ee83078a9a86d86a43a949f4c99406a547f9a916477fa79084
```

The serial console of the restart showed (lines of the kernel left out):

```
rc.boot: service broken does not stay up (log: /var/log/confos/broken.log)
CONFOS SERVICE FAILED broken
removing /system/generations/04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4 (no line of the declaration in force brings it)
confos: the system partition holds what the declaration in force brings (1 removed)
CONFOS READY 68fbfe6016bc52ee83078a9a86d86a43a949f4c99406a547f9a916477fa79084
CONFOS BOOT DONE
```

The generation removed is that of the declaration in force before (`04ea817c...`);
`CONFOS READY` names the one just applied. On this boot a message of the kernel was printed into the last line
right after `CONFOS BOOT DONE`, and the release that ends the line (`0.84`) did not appear on the serial console;
on other boots of the same run the line is whole: `CONFOS BOOT DONE 0.84`.

and on the machine:

```
root@workbench:~# confos status
APPLIED 68fbfe6016bc52ee83078a9a86d86a43a949f4c99406a547f9a916477fa79084
root@workbench:~# confos services
broken enabled - /usr/bin/false
ticker enabled 184 /usr/bin/sleep infinity
dhcp-eth0 line 185 /usr/sbin/dhcpcd -B -4 eth0
root@workbench:~# cat /run/confos-services-failed
broken
root@workbench:~# cd /data/confos
root@workbench:/data/confos# sed -i '/^service broken /d' declaration.conf
root@workbench:/data/confos# confos check
OK 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4 81 lines
$ confos_apply
APPLYING 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4
SELECTED 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4; restarting; after the restart `confos status` prints APPLIED 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4
APPLIED 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4
```

The boot reported the service and finished; `confos status` printed `APPLIED`, and the supervisor went on starting
the program again, so its line is what to correct. Removing the line and applying ended it. (On 0.81 such a service
stopped the boot before the SSH server, and the computer could not be reached.)

# 4. Your own work in an opened folder

## 4.1 What is refused, and why

A script that you write is your file. ConfOS does not run it because Python or bash is installed: the declaration
records the interpreter, not your script. The same holds for a program that you compile. In your home:

```
sam@workbench:~$ printf 'echo "my script ran"\n' > hello.sh
sam@workbench:~$ bash hello.sh; echo "exit $?"
ConfOS: refused: this file is not recorded in the declaration (saved code input)
bash: hello.sh: Permission denied
exit 126
sam@workbench:~$ chmod +x hello.sh; ./hello.sh; echo "exit $?"
bash: line 7: ./hello.sh: Permission denied
exit 126
sam@workbench:~$ printf 'print("my python script ran")\n' > hello.py
sam@workbench:~$ python3 hello.py; echo "exit $?"
ConfOS: refused: this file is not recorded in the declaration (saved code input)
ConfOS: refused: this file is not recorded in the declaration (saved code input)
PermissionError: [Errno 13] Permission denied: '/home/sam/hello.py'
exit 1
sam@workbench:~$ printf '#include <stdio.h>\nint main(void) { puts("my program ran"); return 0; }\n' > prog.c
sam@workbench:~$ gcc -o prog prog.c; echo "exit $?"
exit 0
sam@workbench:~$ ./prog; echo "exit $?"
bash: line 17: ./prog: Permission denied
exit 126
```

Compiling is allowed (the compiler is recorded, and what it writes is data); running the result is not.

## 4.2 The line that opens a folder

`open PATH`
:   In the folder `PATH` and below it, your own scripts and compiled programs run; nowhere else.

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# echo "open /home/sam/projects" >> declaration.conf
root@workbench:/data/confos# confos check
OK 346bd87d2dca52f5e74b7563fff90a947aa027166b19ce957f40edc16efccef4 82 lines
$ confos_apply
APPLYING 346bd87d2dca52f5e74b7563fff90a947aa027166b19ce957f40edc16efccef4
SELECTED 346bd87d2dca52f5e74b7563fff90a947aa027166b19ce957f40edc16efccef4; restarting; after the restart `confos status` prints APPLIED 346bd87d2dca52f5e74b7563fff90a947aa027166b19ce957f40edc16efccef4
APPLIED 346bd87d2dca52f5e74b7563fff90a947aa027166b19ce957f40edc16efccef4
```

The system made the folder at the start (it did not exist), owned by `sam`, and mounted it so that programs may run
from it, while the rest of the home stays closed:

```
sam@workbench:~$ confos show | grep '^open'
open /home/tester/build
open /home/sam/projects
sam@workbench:~$ ls -ld projects
drwxr-xr-x 2 sam sam 4096 Nov 29 21:16 projects
sam@workbench:~$ findmnt -no TARGET,OPTIONS /home/sam/projects
/home/sam/projects rw,nosuid,nodev,relatime
sam@workbench:~$ findmnt -no TARGET,OPTIONS /home
/home rw,nosuid,nodev,noexec,relatime
```

Inside the folder everything runs; the same files outside it are refused:

```
sam@workbench:~$ cp hello.sh hello.py prog.c projects/
sam@workbench:~$ cd projects
sam@workbench:~/projects$ bash hello.sh; echo "exit $?"
my script ran
exit 0
sam@workbench:~/projects$ ./hello.sh; echo "exit $?"
my script ran
exit 0
sam@workbench:~/projects$ python3 hello.py; echo "exit $?"
my python script ran
exit 0
sam@workbench:~/projects$ gcc -o prog prog.c; ./prog; echo "exit $?"
my program ran
exit 0
sam@workbench:~/projects$ cd
sam@workbench:~$ bash hello.sh; echo "exit $?"
ConfOS: refused: this file is not recorded in the declaration (saved code input)
bash: hello.sh: Permission denied
exit 126
sam@workbench:~$ ./prog; echo "exit $?"
bash: line 27: ./prog: Permission denied
exit 126
sam@workbench:~$ cp projects/prog prog2; ./prog2; echo "exit $?"
bash: line 29: ./prog2: Permission denied
exit 126
```

A program compiled inside the folder and copied out is refused outside.

## 4.3 What the line promises

The `open` line is visible to everyone who reads the declaration, and it says exactly how far it opens: this folder
and what is below it. The declaration makes no promise about what runs there; everywhere else it does. Open as little
as you need: a folder for a project, not your whole home. A line may open even more, and that is still a line that
you wrote and that everyone can see.

Remove the line and apply, and the folder is an ordinary folder again. What lies in it stays, as data, and nothing in
it runs:

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# sed -i '\|^open /home/sam/projects$|d' declaration.conf
root@workbench:/data/confos# confos check
OK 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4 81 lines
$ confos_apply
APPLYING 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4
SELECTED 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4; restarting; after the restart `confos status` prints APPLIED 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4
APPLIED 04ea817c987ef8696394a7b804030081172bd6daf1c36dfee4548c0149a11cf4
sam@workbench:~$ confos show | grep '^open'
open /home/tester/build
sam@workbench:~$ ls -l projects
total 28
-rw-r--r-- 1 sam sam    30 Nov 29 21:16 hello.py
-rwxr-xr-x 1 sam sam    21 Nov 29 21:16 hello.sh
-rwxr-xr-x 1 sam sam 15872 Nov 29 21:16 prog
-rw-r--r-- 1 sam sam    72 Nov 29 21:16 prog.c
sam@workbench:~$ cd projects
sam@workbench:~/projects$ bash hello.sh; echo "exit $?"
ConfOS: refused: this file is not recorded in the declaration (saved code input)
bash: hello.sh: Permission denied
exit 126
sam@workbench:~/projects$ ./prog; echo "exit $?"
bash: line 11: ./prog: Permission denied
exit 126
```

The system builds its own packages in the same way: chapter 11 of *Building ConfOS* rebuilds every package of the
base inside the opened folder `/home/tester/build`.

# 5. What a refusal means, and what to do

## 5.1 Kinds of refusal

A refusal means that something would be on the computer, or would run, without a line. Every session is confined in
the same way, root included, and whatever a session starts inherits that:

```
root@workbench:~# cat /proc/self/attr/current
confos-session (enforce)
```

The messages you meet, and what each means:

| message | what was refused | what to do |
|---|---|---|
| `ConfOS: refused: this file is not recorded in the declaration` | a program of the base (bash, python3, perl, make and the others) was asked to run a saved file as code | a `file` line, or an opened folder (5.2) |
| `Permission denied` when starting a file | a file outside the image and outside an opened folder: every place a session can write is mounted without the right to execute | a `compile` or `package` line, or an opened folder |
| `failed to map segment from shared object` | the loader was asked to run such a file | the same |
| `Read-only file system` | a write into the image: a program, a setting, a file in `/etc` or `/usr` | the line that brings that file |
| `Operation not permitted`, `RTNETLINK answers: Operation not permitted` | a change of the computer: clock, host name, network, packet filter, mounting | the `setting`, `network` or `rule` line |
| `cannot lock /etc/passwd` | a change of the accounts | an `account`, `group` or `password` line |
| `confpkg: refused: programs are installed on this computer only through the declaration` | installing a package by hand | a `package` line |

Examples as root:

```
root@workbench:~# confpkg install /system/packages/zstd-1.5.7.confpkg; echo "exit $?"
confpkg: refused: programs are installed on this computer only through the declaration (a line 'package NAME VERSION', then confos apply)
exit 1
root@workbench:~# cp /usr/bin/true /usr/bin/mytool; echo "exit $?"
cp: cannot create regular file '/usr/bin/mytool': Read-only file system
exit 1
root@workbench:~# mount -o remount,rw /; echo "exit $?"
mount: /: permission denied.
       dmesg(1) may have more information after failed mount system call.
exit 32
root@workbench:~# cp /home/sam/prog /root/prog; /root/prog; echo "exit $?"
bash: line 11: /root/prog: Permission denied
exit 126
root@workbench:~# /usr/lib/ld-linux-x86-64.so.2 /root/prog; echo "exit $?"
/root/prog: error while loading shared libraries: /root/prog: failed to map segment from shared object
exit 127
root@workbench:~# printf 'print "perl ran\\n";\n' > /root/x.pl; perl /root/x.pl; echo "exit $?"
ConfOS: refused: this file is not recorded in the declaration (saved code input)
Permission denied for saved code input.
exit 13
```

What is not refused is your own action. A command that you type is not a file on the computer; neither is text that
you feed to a program yourself:

```
root@workbench:~# bash -c "echo a typed command runs"
a typed command runs
root@workbench:~# cat /home/sam/hello.sh | bash
my script ran
```

## 5.2 Three ways to make your own code run

1. **An opened folder** (chapter 4), for work that changes: everything in the folder runs.
2. **A `file` line**, for a script that should be part of the computer. The script is placed into the image under
   `/usr/local/`, `/home/ACCOUNT/` or `/etc/confos/user/`, pinned by its SHA-256, and cannot be changed there.
3. **A `compile` line**, for a C program of one file: it is compiled from its source into the image.

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# mkdir -p mine && cp /home/sam/hello.sh /home/sam/prog.c mine/
root@workbench:/data/confos# echo "file /usr/local/bin/hello.sh 0755 $(sha256sum mine/hello.sh | cut -d" " -f1) mine/hello.sh" >> declaration.conf
root@workbench:/data/confos# echo "compile /usr/local/bin/prog 0755 $(sha256sum mine/prog.c | cut -d" " -f1) mine/prog.c -O2 -Wall" >> declaration.conf
root@workbench:/data/confos# tail -2 declaration.conf
file /usr/local/bin/hello.sh 0755 dbde3e1b7684010c46773fcb3da123a7fb62922adb2a128d0f5d733943551034 mine/hello.sh
compile /usr/local/bin/prog 0755 59f753952cdfcda14b8f15e852907c08fc6aa1d6fb53d36abd98983269a8d9ef mine/prog.c -O2 -Wall
root@workbench:/data/confos# confos check
OK a7994709f32a92341931cab1ed90d35a2f5ce4026310c64bbed6eb12aa92165f 83 lines
$ confos_apply
APPLYING a7994709f32a92341931cab1ed90d35a2f5ce4026310c64bbed6eb12aa92165f
SELECTED a7994709f32a92341931cab1ed90d35a2f5ce4026310c64bbed6eb12aa92165f; restarting; after the restart `confos status` prints APPLIED a7994709f32a92341931cab1ed90d35a2f5ce4026310c64bbed6eb12aa92165f
APPLIED a7994709f32a92341931cab1ed90d35a2f5ce4026310c64bbed6eb12aa92165f
```

After the restart:

```
sam@workbench:~$ ls -l /usr/local/bin
total 16
-rwxr-xr-x 1 root root    21 Jan  1  2026 hello.sh
-rwxr-xr-x 1 root root 15872 Jan  1  2026 prog
sam@workbench:~$ bash /usr/local/bin/hello.sh
my script ran
sam@workbench:~$ /usr/local/bin/hello.sh
my script ran
sam@workbench:~$ /usr/local/bin/prog
my program ran
sam@workbench:~$ cp /usr/local/bin/hello.sh mycopy.sh; bash mycopy.sh; echo "exit $?"
ConfOS: refused: this file is not recorded in the declaration (saved code input)
bash: mycopy.sh: Permission denied
exit 126
sam@workbench:~$ echo $PATH
/usr/bin:/usr/sbin
```

The recorded file runs; a copy of it in the home is a file of your own again and is refused. `/usr/bin:/usr/sbin` is
the search path that `/etc/profile` sets in a login shell: an interactive session, or `bash -l` as in this book. A
shell that does not read `/etc/profile` keeps the search path of the SSH server, `/usr/bin:/bin`; that is what
`ssh sam@confos 'echo $PATH'` prints, and also commands sent on the standard input of `ssh sam@confos` without a
command (see "How the examples were made"). `/usr/local/bin` is on neither, so call such programs by their full name.

## 5.3 When an application fails

`confos check` and `confos apply` refuse a declaration they cannot apply, and the declaration in force does not
change: the computer stays as it was, and `confos status` keeps the old identity. Examples are in sections 2.2 (a
recipe without its checksum), 3.6 (a saved network with a control interface) and 8.3.

Since ConfOS 0.82 `confos check` checks every line as `confos apply` does before it builds, the targets and
checksums of `file` lines included, so an `OK` means that nothing in the lines themselves stops the application.
What only a build can show, a recipe that fails, `confos apply` finds; and what that application built before it
failed leaves the system partition again, so that `APPLIED` stays true. With a copy of the declaration, the script
`mine/hello.sh` of section 5.2, and a recipe `mine/broken.recipe` whose build fails on purpose after hello of
section 2.2 has been built again:

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# cp declaration.conf try.conf
root@workbench:/data/confos# echo "file /etc/hosts 0644 $(sha256sum mine/hello.sh | cut -d" " -f1) mine/hello.sh" >> try.conf
root@workbench:/data/confos# confos check try.conf; echo "exit $?"
confos: try.conf:86: file /etc/hosts: file targets must be in /home, /usr/local, /etc/confos/user or /etc/sudoers.d
exit 1
root@workbench:/data/confos# cp declaration.conf try.conf
root@workbench:/data/confos# echo "file /usr/local/bin/x.sh 0755 0000000000000000000000000000000000000000000000000000000000000000 mine/hello.sh" >> try.conf
root@workbench:/data/confos# confos check try.conf; echo "exit $?"
confos: try.conf:86: file /usr/local/bin/x.sh: checksum mismatch: mine/hello.sh has sha256 dbde3e1b7684010c46773fcb3da123a7fb62922adb2a128d0f5d733943551034, the line names 0000000000000000000000000000000000000000000000000000000000000000
exit 1
root@workbench:/data/confos# printf "name: broken\nversion: 1.0\nbuild:\necho this build fails on purpose\nfalse\n" > mine/broken.recipe
root@workbench:/data/confos# cp declaration.conf try.conf
root@workbench:/data/confos# echo "package hello 2.12.3 programs/hello/hello.recipe $(sha256sum programs/hello/hello.recipe | cut -d" " -f1)" >> try.conf
root@workbench:/data/confos# echo "package broken 1.0 mine/broken.recipe $(sha256sum mine/broken.recipe | cut -d" " -f1)" >> try.conf
root@workbench:/data/confos# ls /system/packages | wc -l
65
root@workbench:/data/confos# confos apply try.conf 2>&1 | grep -v '^installed '
APPLYING 8974ad4abf8765b22e673c4a237e3a18d15ea17468c983b1cf974e8335ea3aed
building hello 2.12.3 from /data/confos/work/recipes/hello/hello.recipe
building broken 1.0 from /data/confos/work/recipes/broken/broken.recipe
confos: the build log hello-2.12.3.log is kept as /data/confos/logs/hello-2.12.3.log
confos: the build log broken-1.0.log is kept as /data/confos/logs/broken-1.0.log
removing /system/packages/broken-1.0.log (no line of the declaration in force brings it)
removing /system/packages/hello-2.12.3.confpkg (no line of the declaration in force brings it)
removing /system/packages/hello-2.12.3.log (no line of the declaration in force brings it)
confos: the application failed; 3 files it left on /system removed
confos: package broken 1.0: build failed
confpkg: broken: build failed, see /system/packages/broken-1.0.log

root@workbench:/data/confos# ls /system/packages | wc -l; confos status
65
APPLIED a7994709f32a92341931cab1ed90d35a2f5ce4026310c64bbed6eb12aa92165f
root@workbench:/data/confos# ls /data/confos/logs; tail -2 /data/confos/logs/broken-1.0.log
broken-1.0.log
hello-2.12.3.log
+ false
confpkg: FAILED with status 1 after 0 s
root@workbench:/data/confos# rm try.conf
```

The store holds the packages it held before; the build logs of the failed application are kept in
`/data/confos/logs/` (the last line of `confpkg` still names the place where the log was written during the build).
In ConfOS 0.81 `confos check` printed `OK` for both `file` lines, and the packages built before a failure stayed in
the store until the next successful start.

## 5.4 Two warnings

**Try a service by hand before you write its line.** A service that cannot stay up no longer stops the boot (section
3.8), but it is started again and again until its line is corrected. Run the program first in a session, where it is
confined in the same way as a service.

**Keep a `password` line for the console.** If the network of the computer fails, for example after a change of a
`network` or `wifi` line, the console is the only way into the computer, and the console accepts only accounts with
a `password` line (section 3.1). The generation before the one in force has already been removed when the new one has
started, and ConfOS has no menu to start an earlier one: the way back is a corrected declaration, applied from the
console.

# 6. Updating ConfOS

## 6.1 What an update is

A release of ConfOS is a tree: the recipes, the files of the packages and the tools, with one checksum over all of
it. Releases are planned about every half year. An update is an edit of the declaration like any other: the `base`
line names the new release, with its tree beside the declaration, and the `package` lines name the new versions.
`confos apply` builds what the store lacks with the tools of the release in force, writes a new generation (kernel,
initramfs, root) and restarts into it. There is no update command, and nothing is updated that no line names.

The example in this chapter goes from 0.84 to 0.84.1 and back. 0.84.1 is not a release for use: it is an update
state made for the checks of ConfOS, a tag in the ConfOS repository that changes one thing, tzdata 2026c to 2026f,
and with it the packages base-files and confos, which carry the release number.

## 6.2 Bringing the tree

On the other computer, `$CONFOS` is the ConfOS tree of *Building ConfOS* 2.4, a copy of the ConfOS repository
with its tags (`git -C "$CONFOS" tag` lists `0.84.1`), and `$SRC` holds the sources of *Building ConfOS* chapter 3,
among them `tzdata2026f.tar.gz`, the one new source of 0.84.1. In the folder of section 2.2, make the tree of the
new release, compute its checksum, and send it to the machine with the new source. The tree of a release is the
three folders the system uses, `recipes/`, `files/` and `tools/`; the rest of the repository (the texts, the
records of the checks) is not taken, so the checksum is the same from every copy of the repository that has the tag:

```
$ mkdir rel-0.84.1 && git -C "$CONFOS" archive 0.84.1 recipes files tools | tar -x -C rel-0.84.1
$ python3 -I rel-0.84.1/tools/confpkg treesum rel-0.84.1
da84f2a2e04844cc6db89088d7951363687d3716aaf0f2cf6242650d835c5e72  rel-0.84.1
$ sha256sum "$SRC/tzdata2026f.tar.gz"
01b4a91cec5167ed48c11e8ab78f2048cead78ce94b0cafcad0ae8c5a3044d3d  $SRC/tzdata2026f.tar.gz
$ tar -c rel-0.84.1 -C "$SRC" tzdata2026f.tar.gz | ssh root@confos 'tar -x --no-same-owner -C /data/confos'
```

(`sha256sum` prints the full name of the file; the folder is written here as `$SRC`.) Which lines change is shown
by the difference of the two base declarations:

```
$ git -C "$CONFOS" diff 0.84 0.84.1 -- declarations/base.conf | grep '^[-+][a-z]'
-base 0.84
+base 0.84.1
-package base-files 0.84
+package base-files 0.84.1
-package tzdata 2026c
+package tzdata 2026f
-package confos 0.84
+package confos 0.84.1
```

## 6.3 Applying the update

Before:

```
root@workbench:~# grep VERSION_ID /etc/os-release
VERSION_ID=0.84
root@workbench:~# grep -h "^version" /usr/lib/confpkg/tzdata.passport /usr/lib/confpkg/confos.passport
version 2026c
version 0.84
```

The four lines, with the tree named on the `base` line by its folder and checksum:

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# ls
declaration.conf
kernel
keys.conf
logs
mine
programs
rel-0.84.1
sudoers-tester
tzdata2026f.tar.gz
wifi
root@workbench:/data/confos# sed -i -e 's/^base 0.84$/base 0.84.1 rel-0.84.1 da84f2a2e04844cc6db89088d7951363687d3716aaf0f2cf6242650d835c5e72/' -e 's/^package base-files 0.84$/package base-files 0.84.1/' -e 's/^package tzdata 2026c$/package tzdata 2026f/' -e 's/^package confos 0.84$/package confos 0.84.1/' declaration.conf
root@workbench:/data/confos# grep -E '^base|^package (base-files|tzdata|confos) ' declaration.conf
base 0.84.1 rel-0.84.1 da84f2a2e04844cc6db89088d7951363687d3716aaf0f2cf6242650d835c5e72
package base-files 0.84.1
package tzdata 2026f
package confos 0.84.1
root@workbench:/data/confos# confos check
OK e58a8236b1ce5b2ebb8614f84c9462640b7985b2033f724b23aab32201e4f913 83 lines
$ confos_apply
APPLYING e58a8236b1ce5b2ebb8614f84c9462640b7985b2033f724b23aab32201e4f913
building base-files 0.84.1 from /data/confos/work/recipes/base-files/base-files.recipe
building tzdata 2026f from /data/confos/work/recipes/tzdata/tzdata.recipe
building confos 0.84.1 from /data/confos/work/recipes/confos/confos.recipe
SELECTED e58a8236b1ce5b2ebb8614f84c9462640b7985b2033f724b23aab32201e4f913; restarting; after the restart `confos status` prints APPLIED e58a8236b1ce5b2ebb8614f84c9462640b7985b2033f724b23aab32201e4f913
APPLIED e58a8236b1ce5b2ebb8614f84c9462640b7985b2033f724b23aab32201e4f913
```

The application took 50 seconds. After it:

```
root@workbench:~# grep VERSION_ID /etc/os-release
VERSION_ID=0.84.1
root@workbench:~# grep -h "^version\|^source" /usr/lib/confpkg/tzdata.passport
version 2026f
source tzdata2026f.tar.gz sha256 01b4a91cec5167ed48c11e8ab78f2048cead78ce94b0cafcad0ae8c5a3044d3d
root@workbench:~# ls /system/trees
0.84.1
root@workbench:~# id sam
uid=1001(sam) gid=1001(sam) groups=1001(sam),999(users)
root@workbench:~# /usr/local/bin/prog
my program ran
root@workbench:~# hostname
workbench
```

Your own lines (here the account, the compiled program, the settings) stay as they were. The new generation
removed the generation of the declaration in force before (`a7994709...`), what the old release had brought and the
logs of the builds. The serial console (lines of the kernel left out):

```
removing /system/generations/a7994709f32a92341931cab1ed90d35a2f5ce4026310c64bbed6eb12aa92165f (no line of the declaration in force brings it)
removing /system/packages/base-files-0.84.1.log (no line of the declaration in force brings it)
removing /system/packages/base-files-0.84.confpkg (no line of the declaration in force brings it)
removing /system/packages/confos-0.84.1.log (no line of the declaration in force brings it)
removing /system/packages/confos-0.84.confpkg (no line of the declaration in force brings it)
removing /system/packages/tzdata-2026c.confpkg (no line of the declaration in force brings it)
removing /system/packages/tzdata-2026f.log (no line of the declaration in force brings it)
removing /system/sources/tzdata2026c.tar.gz (no line of the declaration in force brings it)
removing /system/tree (no line of the declaration in force brings it)
confos: the system partition holds what the declaration in force brings (9 removed)
CONFOS READY e58a8236b1ce5b2ebb8614f84c9462640b7985b2033f724b23aab32201e4f913
CONFOS BOOT DONE 0.84.1
```

This time the last line is whole: `CONFOS BOOT DONE 0.84.1` names the release of the update.

The tree of 0.84.1 is now kept on the computer, so a later declaration may write `base 0.84.1` without the folder.

## 6.4 Going back

The computer keeps only the release in force. To go back, bring the tree of the earlier release and the sources that
it names and the release in force does not, and write its lines again. On the other computer, in the same folder
(the command on the machine also removes the tree and the source of 0.84.1, which are no longer needed there):

```
$ mkdir rel-0.84 && git -C "$CONFOS" archive 0.84 recipes files tools | tar -x -C rel-0.84
$ python3 -I rel-0.84/tools/confpkg treesum rel-0.84
bdad2f0d07e2f65b414987851d7a70fd7a3be0670b10e1d2251bf05ff4867745  rel-0.84
$ tar -c rel-0.84 -C "$SRC" tzdata2026c.tar.gz | ssh root@confos 'rm -rf /data/confos/rel-0.84.1 /data/confos/tzdata2026f.tar.gz; tar -x --no-same-owner -C /data/confos'
root@workbench:~# cd /data/confos
root@workbench:/data/confos# sed -i -e 's/^base 0.84.1 .*/base 0.84 rel-0.84 bdad2f0d07e2f65b414987851d7a70fd7a3be0670b10e1d2251bf05ff4867745/' -e 's/^package base-files 0.84.1$/package base-files 0.84/' -e 's/^package tzdata 2026f$/package tzdata 2026c/' -e 's/^package confos 0.84.1$/package confos 0.84/' declaration.conf
root@workbench:/data/confos# grep -E '^base|^package (base-files|tzdata|confos) ' declaration.conf
base 0.84 rel-0.84 bdad2f0d07e2f65b414987851d7a70fd7a3be0670b10e1d2251bf05ff4867745
package base-files 0.84
package tzdata 2026c
package confos 0.84
root@workbench:/data/confos# confos check
OK 3725b83e8875607fa2bcaff8e6ef85361f73f312a7bc63230719ad44271de7af 83 lines
$ confos_apply
APPLYING 3725b83e8875607fa2bcaff8e6ef85361f73f312a7bc63230719ad44271de7af
building base-files 0.84 from /data/confos/work/recipes/base-files/base-files.recipe
building tzdata 2026c from /data/confos/work/recipes/tzdata/tzdata.recipe
building confos 0.84 from /data/confos/work/recipes/confos/confos.recipe
SELECTED 3725b83e8875607fa2bcaff8e6ef85361f73f312a7bc63230719ad44271de7af; restarting; after the restart `confos status` prints APPLIED 3725b83e8875607fa2bcaff8e6ef85361f73f312a7bc63230719ad44271de7af
APPLIED 3725b83e8875607fa2bcaff8e6ef85361f73f312a7bc63230719ad44271de7af
root@workbench:~# grep VERSION_ID /etc/os-release
VERSION_ID=0.84
root@workbench:~# grep -h "^version" /usr/lib/confpkg/tzdata.passport
version 2026c
root@workbench:~# ls /system/trees
0.84
```

The packages of the earlier versions were built again from their recipes and sources, because their files had left
the store with the update. Keep the tree and the sources of the release you came from on another computer: without
them there is no way back.

## 6.5 Before you update

- Read what the new release changes in the `base` lines and the `package` lines of its `declarations/base.conf`, and
  check your own recipes against it: a recipe of yours is built with the tools of the release in force when you
  apply.
- Keep a `password` line for the console (section 5.4).
- Wait for `APPLIED` with the new identity before you trust the update. Until then the declaration in force is the
  old one.

# 7. Examples

## 7.1 nano-9.3: an editor

### Introduction to nano

The base of ConfOS has no editor: the system needs none to boot, apply its declaration or build itself. nano is a
small editor for the terminal.

- Download: https://www.nano-editor.org/dist/latest/nano-9.3.tar.xz
- SHA-256: `a9affc52c9596ee0682bcdd4ceb3c0b235eb221d83d733dfd9b0dff45897cb0d` (the signature beside it,
  `nano-9.3.tar.xz.asc`, was verified with the GNU keyring)
- Size: 1.7 MiB
- Licence: GPL-3.0
- Needs at build time: ncurses (in the base)

### The recipe

`/data/confos/programs/nano/nano.recipe`, with the source beside it:

```
name: nano
version: 9.3
source: nano-9.3.tar.xz a9affc52c9596ee0682bcdd4ceb3c0b235eb221d83d733dfd9b0dff45897cb0d
needs: ncurses
build:
./configure --prefix=/usr --sysconfdir=/etc --enable-utf8
make
make DESTDIR=$DEST install
```

`--sysconfdir=/etc`
:   nano looks for the settings of the whole computer in `/etc/nanorc`. This package installs no such file.

`--enable-utf8`
:   Text in UTF-8.

`needs: ncurses`
:   ncurses is not in the build set, so it is named; it is in the base, so the line can be applied at once.

### Bringing the source and the recipe

As in section 2.2, on the other computer, in the same folder:

```
$ mkdir -p programs/nano
$ curl -fL -o programs/nano/nano-9.3.tar.xz https://www.nano-editor.org/dist/latest/nano-9.3.tar.xz
$ sha256sum programs/nano/nano-9.3.tar.xz
a9affc52c9596ee0682bcdd4ceb3c0b235eb221d83d733dfd9b0dff45897cb0d  programs/nano/nano-9.3.tar.xz
$ cat > programs/nano/nano.recipe << 'EOF'
> name: nano
> version: 9.3
> source: nano-9.3.tar.xz a9affc52c9596ee0682bcdd4ceb3c0b235eb221d83d733dfd9b0dff45897cb0d
> needs: ncurses
> build:
> ./configure --prefix=/usr --sysconfdir=/etc --enable-utf8
> make
> make DESTDIR=$DEST install
> EOF
$ tar -c programs/nano | ssh root@confos 'tar -x --no-same-owner -C /data/confos'
```

(The progress table of `curl` is left out.)

### The line

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# nano --version; echo "exit $?"
bash: line 5: nano: command not found
exit 127
root@workbench:/data/confos# echo "package nano 9.3 programs/nano/nano.recipe $(sha256sum programs/nano/nano.recipe | cut -d" " -f1)" >> declaration.conf
root@workbench:/data/confos# tail -1 declaration.conf
package nano 9.3 programs/nano/nano.recipe 5c25381ddf0467821e25d6e613fd498356740f3a5c7cc2954789a3064982d90f
root@workbench:/data/confos# confos check
OK fd0bc18e49e6a744750dfbc5bd65b279952c087b0cbf749c8890e537956f1d82 84 lines
$ confos_apply
APPLYING fd0bc18e49e6a744750dfbc5bd65b279952c087b0cbf749c8890e537956f1d82
building nano 9.3 from /data/confos/work/recipes/nano/nano.recipe
SELECTED fd0bc18e49e6a744750dfbc5bd65b279952c087b0cbf749c8890e537956f1d82; restarting; after the restart `confos status` prints APPLIED fd0bc18e49e6a744750dfbc5bd65b279952c087b0cbf749c8890e537956f1d82
APPLIED fd0bc18e49e6a744750dfbc5bd65b279952c087b0cbf749c8890e537956f1d82
```

The application, with the build, took 61 seconds.

### Contents

```
sam@workbench:~$ nano --version
 GNU nano, version 9.3
 (C) 2026 the Free Software Foundation and various contributors
 Compiled options: --enable-utf8
sam@workbench:~$ grep '^file' /usr/lib/confpkg/nano.passport | awk '{print $2}' | head -3
usr/bin/nano
usr/share/nano/asm.nanorc
usr/share/nano/autoconf.nanorc
sam@workbench:~$ grep -c '^file usr/share/nano/' /usr/lib/confpkg/nano.passport
44
```

The package holds the program and 44 files of syntax colouring.

### Using it

`nano notes.txt` opens the file; you type the text; Ctrl+O writes it (nano asks for the name, Enter confirms) and
Ctrl+X leaves. In a session of `sam` (`ssh sam@confos`) type `nano notes.txt`, then the line `A note written in
nano.`, then Ctrl+O, Enter and Ctrl+X. nano writes `[ Wrote 1 line ]` at the bottom of the screen, and:

```
sam@workbench:~$ cat notes.txt; ls -l notes.txt
A note written in nano.
-rw-r--r-- 1 sam sam 24 Nov 29 21:21 notes.txt
```

A text file is data: you may write anything into it. Running it is another matter, also from inside nano. nano can
run a command and insert its output (Ctrl+T, "Execute"). A command you type there is your own action, like a command
at the prompt; but a saved script that it names is checked as everywhere else. Type `nano run.txt`, then Ctrl+T,
then the command `bash hello.sh 2>&1; echo "exit $?"` (`hello.sh` is the script of section 4.1 in the home of
`sam`) and Enter; nano inserts what the command printed. Then Ctrl+O, Enter and Ctrl+X:

```
sam@workbench:~$ cat run.txt
ConfOS: refused: this file is not recorded in the declaration (saved code input)
bash: hello.sh: Permission denied
exit 126
```

nano reads settings of its own from `~/.nanorc`, where a person may name programs for spelling, checking or
formatting. Those programs are files of the image, and whatever they are asked to run is checked in the same way.

## 7.2 Wi-Fi

The order of the steps, all of them performed in section 3.6 on ConfOS 0.84:

1. A kernel of your own with the driver and the firmware of your chip (`package linux 7.3.4 kernel/linux.recipe
   SHA256`), applied together with the lines of libnl and dhcpcd and, if your network gives addresses by DHCP,
   `network IFACE dhcp`. After the restart the interface of the chip is there (`ip -br link`).
2. The line of wpa_supplicant, the `wifi` line of the interface with its saved networks, and the `network` line of
   the interface (`network wlan0 dhcp` on a real network), applied after the restart, because wpa_supplicant needs
   libnl installed.
3. After that restart the computer joins the network by itself at every start: `confos services` shows the programs
   with the state `line`, and their output is in `/run/confos-net/`.

The radio of a real computer was not tried: a virtual machine has none, and the example used two simulated radios.

## 7.3 Graphics

ConfOS boots into a terminal; it has no desktop. What 0.84 has on the screen was observed in the virtual machine
(QEMU's standard graphics card):

```
root@workbench:~# grep -E '^CONFIG_(DRM|DRM_BOCHS|DRM_SIMPLEDRM|DRM_I915|FB|FB_EFI|FRAMEBUFFER_CONSOLE|SYSFB_SIMPLEFB|VGA_CONSOLE)=' /boot/config-*
CONFIG_SYSFB_SIMPLEFB=y
CONFIG_DRM=y
CONFIG_DRM_I915=y
CONFIG_DRM_SIMPLEDRM=y
CONFIG_VGA_CONSOLE=y
CONFIG_FRAMEBUFFER_CONSOLE=y
root@workbench:~# dmesg | grep -iE "fb0|drm|framebuffer|console \[" | head
[    0.032627] printk: legacy console [tty0] enabled
[    0.032810] printk: console [ttyS0] enabled
[    0.493982] ACPI: bus type drm_connector registered
[    0.514427] [drm] Initialized simpledrm 1.0.0 for simple-framebuffer.0 on minor 0
[    0.516943] simple-framebuffer simple-framebuffer.0: [drm] fb0: simpledrmdrmfb frame buffer device
root@workbench:~# cat /sys/class/drm/card0-Unknown-1/modes
1280x800
root@workbench:~# ls -l /dev/dri/card0
crw------- 1 root root 226, 0 Nov 29 21:20 /dev/dri/card0
root@workbench:~# ls /dev/fb* 2>&1
ls: cannot access '/dev/fb*': No such file or directory
root@workbench:~# ps -eo pid,args | grep [g]etty
  201 /usr/sbin/agetty -L 115200,38400,9600 ttyS0 vt100
  202 /usr/sbin/agetty -L 115200,38400,9600 tty1 linux
```

What it can do: the kernel draws its text console on the screen, through the frame buffer that the firmware set up
(`simpledrm`, 1280x800 here); the Intel graphics driver (`i915`) is built in for real computers; and the console
offers a login on the first terminal. The last lines of that screen, read from the kernel's copy of it (`fold` fills each line of the screen
with blanks to 160 characters):

```
root@workbench:~# fold -w 160 /dev/vcs1 | grep -v "^ *$" | tail -3
workbench login: [   18.373450] clocksource: Watchdog remote CPU 3 read timed out                                                                               
```

The message after `login:` is one of the kernel: kernel messages go to this screen too, and whether one comes, and
which, depends on the run (here a note of the clock watchdog of the kernel; in an earlier run, a process that had
just used more of its stack than any before it). Without such a message the screen ends with `workbench login:`
alone.

What it cannot do: there is no frame buffer device file (`/dev/fb0`), the graphics device `/dev/dri/card0` is open
only to root, and there are no graphics libraries and no display server:

```
root@workbench:~# command -v Xorg X weston sway fbi fbset; echo "exit $?"
exit 1
root@workbench:~# ls /usr/lib | grep -iE "^lib(drm|gbm|EGL|GL|wayland|X11)" ; echo "exit $?"
exit 1
```

A graphical program would need recipes of your own for all of that (libdrm, Mesa, a display server and their
libraries), and access to the device for the account that runs it. None of this was tried on 0.84, and this book
does not show it.

# 8. Reference

## 8.1 Every kind of line

The words in capitals are filled in by you; words in brackets may be left out.

`base RELEASE`
:   Required, exactly once (this form or the next). The release whose recipes and rules apply. Its tree must be on
    the computer: the tree of the release the system was built from, or one kept from an update.

`base RELEASE FOLDER SHA256`
:   The same, with the tree of the release in `FOLDER` beside the declaration and pinned by its checksum (`confpkg
    treesum FOLDER`). This is how ConfOS is updated (chapter 6).

`include FILE`
:   Another file of the same description, relative to the folder of the file that includes it, and below it.

`package NAME VERSION`
:   A program of the base, built from `recipes/NAME.recipe` of the release; the recipe must have that version.

`package NAME VERSION RECIPE SHA256`
:   A program of your own, built from `RECIPE` below the folder of the declaration, whose bytes have the SHA-256
    `SHA256`. The recipe's `name:` and `version:` must be `NAME` and `VERSION`; its sources lie beside it.

`account NAME UID GID GROUPS SHELL HOME`
:   An account. `UID` and `GID` are numbers or `auto` (given in line order from 1000; not promised). `GROUPS` is a
    comma-separated list or `-`. `HOME` is `/home/NAME`.

`group NAME GID`
:   A group.

`password NAME HASH`
:   A crypt hash for the console; `*`, the default, means none.

`authorized-key NAME TYPE KEY`
:   An SSH key of an account: the first two words of a public key file. Several lines give several keys.

`file PATH MODE [UID:GID] SHA256 SOURCE`
:   A file of the image, copied from `SOURCE` beside the declaration, which must have the SHA-256 `SHA256`. `PATH` is
    below `/home/ACCOUNT/`, `/usr/local/` or `/etc/confos/user/`, or is a rule of `sudo`, `/etc/sudoers.d/NAME` (mode
    0440, owner 0:0, no includes). The owner is 0:0 when it is left out.

`compile PATH MODE SHA256 SOURCE [FLAG...]`
:   A C program compiled from `SOURCE` into the image at `PATH`, below `/usr/local/` or `/home/`. Allowed flags:
    `-O…`, `-std=…`, `-Wall`, `-Wextra`, `-Werror`, `-pedantic`.

`setting hostname NAME`
:   The host name (default `confos`).

`setting timezone ZONE`
:   A zone of tzdata (default `Etc/UTC`).

`setting locale NAME`
:   `C.UTF-8` (default), `en_US.UTF-8`, `C` or `POSIX`: the `LANG` of every session and service (section 3.3).

`setting sysctl:KEY VALUE`
:   A kernel parameter, set at every start.

`network IFACE ADDRESS/PREFIX [GATEWAY]`
:   A fixed address; `IFACE` may be `auto`, the first interface.

`network IFACE dhcp`
:   An address, a default route and name servers asked from the network; the boot starts `/usr/sbin/dhcpcd -B -4
    IFACE` (a package of your own) under the profile `confos-net`; `/etc/resolv.conf` is a link to
    `/run/confos-net/resolv.conf` (section 3.6).

`wifi IFACE FILE SHA256`
:   The saved wireless networks of `IFACE`: a configuration of wpa_supplicant beside the declaration, pinned by its
    SHA-256, written into the image as `/etc/confos/wifi/IFACE.conf`; the boot starts `/usr/sbin/wpa_supplicant`
    (a package of your own) for it under `confos-net`. A file with a control interface, `update_config`, or modules
    and engines is refused (section 3.6). A session may read which file the programs of `wifi` and
    `network IFACE dhcp` lines run and its SHA-256 (`/proc/PID/exe`), as for every other process, but not their
    memory, and it may not attach to them or signal them (since 0.83).

`service NAME enabled|disabled /PATH/PROGRAM [ARG...]`
:   A program started at boot and started again when it ends, as root, confined like a session; output in
    `/var/log/confos/NAME.log`. One that does not stay up is reported (`CONFOS SERVICE FAILED NAME`) and does not
    stop the boot (section 3.8).

`rule NAME 'add rule inet confos input ...'`
:   One statement of nftables for the input chain of the table `inet confos`, without `;`, braces or includes.

`open PATH`
:   The folder where your own scripts and compiled programs run.

A declaration must name at least the packages base-files, glibc, bash, linux, confos-boot, confos and confpkg.

The declaration of the machine of this book at the end of chapter 7: its main file without the 63 `package` lines of
the base (the lines that this book added are from line 77 on; it also changed line 5, the `base` line that section
6.4 wrote, line 66, the kernel of section 3.6, and lines 69 to 72, the settings of section 3.2 and the network of
section 3.6), and the kinds of lines of the whole declaration:

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# grep -n -v '^package [a-z0-9+._-]* [^ ]*$' declaration.conf
1:# ConfOS: the declaration of the base system (release 0.84).
2:# Every package of the base, the settings of a virtual machine, an account for a person.
3:# The SSH keys are in a second file of the same description (keys.conf), written by whoever
4:# builds the system: see INTERFACE.md.
5:base 0.84 rel-0.84 bdad2f0d07e2f65b414987851d7a70fd7a3be0670b10e1d2251bf05ff4867745
66:package linux 7.3.4 kernel/linux.recipe 192b9ce5d2bc23f94d85aa339c10dfa10bb86ea4fa77161d80ce35a90020139e
69:setting hostname workbench
70:setting timezone Europe/Berlin
71:setting locale en_US.UTF-8
72:network eth0 dhcp
73:account tester 1000 1000 users /bin/bash /home/tester
74:file /etc/sudoers.d/tester 0440 57ffd9aff278fe5993a0ac2476083dc8b9eca94164369543970daa388df28992 sudoers-tester
75:include keys.conf
76:open /home/tester/build
77:account sam auto auto users /bin/bash /home/sam
78:password sam $6$examplesalt$7gi4onMIkp1RSHsSDRwvdfgl70cP0ONFues2N36d6PxhsRNzlTEEdxn0JRmmsFGt5j9Cd1nArp9Ervb6AxX/I1
79:group staff 2000
80:package libnl 3.12.0 wifi/libnl.recipe 6f2870b9806fc6fcdc71c1d42f21c5b871fba6f31386b7fb6432ab48d1f84da0
81:package dhcpcd 10.5.2 wifi/dhcpcd.recipe 294632b1731e7a4a6753831c29afc51962b2066431e1d1fda3715b3be963e6c4
82:service ticker enabled /usr/bin/sleep infinity
83:rule no-telnet 'add rule inet confos input tcp dport 23 drop'
84:file /usr/local/bin/hello.sh 0755 dbde3e1b7684010c46773fcb3da123a7fb62922adb2a128d0f5d733943551034 mine/hello.sh
85:compile /usr/local/bin/prog 0755 59f753952cdfcda14b8f15e852907c08fc6aa1d6fb53d36abd98983269a8d9ef mine/prog.c -O2 -Wall
86:package nano 9.3 programs/nano/nano.recipe 5c25381ddf0467821e25d6e613fd498356740f3a5c7cc2954789a3064982d90f
root@workbench:/data/confos# confos show | grep -v '^#' | awk 'NF {print $1}' | sort | uniq -c
      2 account
      3 authorized-key
      1 base
      1 compile
      2 file
      1 group
      1 include
      1 network
      1 open
     66 package
      1 password
      1 rule
      1 service
      3 setting
```

## 8.2 The commands of confos

| command | who | what it does |
|---|---|---|
| `confos check [FILE]` | anyone | checks the candidate (or `FILE`) as `confos apply` does before it builds and prints `OK IDENTITY N lines`; changes nothing |
| `confos apply [FILE]` | root | builds what the store lacks, makes the new generation, restarts; on an error prints `confos: REASON`, exits 1, removes again what it built, keeps the build logs in `/data/confos/logs/`, and changes nothing else |
| `confos status` | anyone | `APPLIED IDENTITY` when the declaration in force has finished starting, otherwise `NOT-READY` |
| `confos show` | anyone | every file of the declaration in force |
| `confos services` | anyone | each `service` line: name, state, process number or `-`, command; then each program of a `wifi` or `network IFACE dhcp` line, with the state `line` |
| `confos rules` | anyone | the packet filter in force |

## 8.3 Messages of confos check

Performed on a copy of the declaration, `try.conf`, which is removed at the end:

```
root@workbench:~# cd /data/confos
root@workbench:/data/confos# cp declaration.conf try.conf
root@workbench:/data/confos# echo "setting sysctl:net.ipv4.ip_forward 0" >> try.conf; confos check try.conf
OK a888f78b8c7c9040ed31761f2be7eb45a0ad067d38a00b9f79f61bea9f316459 85 lines
root@workbench:/data/confos# echo "account sam 1002 1002 - /bin/bash /home/sam" >> try.conf; confos check try.conf; echo "exit $?"
confos: try.conf:88: duplicate line for account sam
exit 1
root@workbench:/data/confos# sed -i '$d' try.conf; echo 'install nano' >> try.conf; confos check try.conf; echo "exit $?"
confos: try.conf:88: unknown line kind or wrong number of fields: install nano
exit 1
root@workbench:/data/confos# rm try.conf
```

A recipe line without its checksum: section 2.2. A `file` line with a target outside its places or a wrong checksum
(refused by `confos check` since 0.82): section 5.3. A saved network with a control interface: section 3.6.

## 8.4 Where things are

| place | what |
|---|---|
| `/data/confos/` | the candidate and the files its lines name; root only |
| `/system/generations/IDENTITY/` | the generation in force: the read-only root image, the kernel, the initramfs, the declaration |
| `/system/packages/` | the store: one `NAME-VERSION.confpkg` for each package line in force |
| `/system/trees/RELEASE/` | the tree of the release in force, after an update (`/system/tree` before the first) |
| `/usr/lib/confpkg/NAME.passport` | the passport of each installed package |
| `/var/log/confos/NAME.log` | the output of a service |
| `/run/confos-services-failed` | the services that did not stay up at the last start |
| `/etc/confos/wifi/IFACE.conf` | the saved networks of a `wifi` line (root only, read-only) |
| `/run/confos-net/` | the output of the programs of `wifi` and `dhcp` lines, the state of the DHCP client, the name servers |
| `/data/confos/logs/` | the build logs of a failed application |
| `/home/`, `/root/`, `/data/`, `/tmp/`, `/var/` | data: writable, nothing in them runs, except in an opened folder |

## 8.5 The format of a recipe

A recipe is one text file: a head of `key: value` lines, a line that is exactly `build:`, and the build commands.

| key | meaning |
|---|---|
| `name` | the name of the package: lower-case letters, digits and `+ . _ -` |
| `version` | its version; the package file is `NAME-VERSION.confpkg` |
| `source` | a file (or a folder) and its SHA-256, one line per file. It is looked for, in this order, beside the recipe, beside the declaration, in `/system/sources/` (the sources of the release in force) and in the tree of the release in force (`/system/tree/`, or the folder of a `base` line, with `recipes/`, `files/` and `tools/`); the first one found is copied and must have the SHA-256 of the line |
| `needs` | packages that must be installed while the recipe is built, beyond the build set |
| `option` | `strip=no` (keep the debugging information), `keep-empty-dirs=yes` |

**The build set**, present for every recipe and not named in `needs`: glibc, linux-headers, binutils, gcc, make,
bash, coreutils, sed, grep, gawk, diffutils, findutils, tar, gzip, xz, bzip2, patch, file, pkgconf. The packages
that were actually installed are recorded in the passport (`built-with`).

**The build.** The commands are run by `bash -e -x` with `pipefail`, in the top folder of the first source (an
archive is unpacked first), in a clean environment; nothing is downloaded:

| variable | value |
|---|---|
| `DEST` | the empty folder that becomes the package (`make DESTDIR=$DEST install`) |
| `SOURCES` | the folder with every source of the recipe, under its own name |
| `NAME`, `VERSION` | from the head |
| `JOBS`, `MAKEFLAGS` | the number of parallel jobs |
| `PATH` | `/usr/bin:/usr/sbin` |
| `SOURCE_DATE_EPOCH` | 1767225600 (1 January 2026, 00:00 UTC) |
| `LC_ALL`, `TZ`, `HOME` | `POSIX`, `UTC`, the work folder |

**After the build** the package tool removes documentation (`usr/share/doc`, `info`, `man`, `gtk-doc`, `locale`,
`help`) and libtool archives, moves files from `bin`, `sbin` and `lib` to `usr/bin`, `usr/sbin` and `usr/lib`, strips
the programs and libraries (unless `strip=no`), and removes empty folders (unless `keep-empty-dirs=yes`).

**The package** is an xz-compressed tar archive: first the passport, then every file under `root/`, in sorted order,
all with the time 1 January 2026 and numeric owners, so that the same files give the same bytes. Installing it runs
nothing from it. The passport, as section 2.2 shows it, names the package, its source and recipe with their
checksums, the packages present at the build, and every folder, file and link with its mode, owner, size and
checksum.
