---
title: Living in ConfOS
date: 29 November 2026
lang: en
documentclass: report
---

# Preface

## About this book

*Building ConfOS* ends with a computer that boots ConfOS 0.82 and builds all of its packages again by itself. This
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

Every command in this book was performed in a virtual machine (QEMU with KVM, 4 processors, 8 GiB of memory) booted
from the disk that chapter 10 of *Building ConfOS* assembles. The sections that ConfOS 0.82 changed (3.3 Language,
3.5 and 3.6 on the network and Wi-Fi, 3.8 and 5.4 on services, 5.3 on failed applications, 7.2 and the reference in
chapter 8) were performed on ConfOS 0.82 on 29 November 2026 between 04:22 and 04:34 UTC; the other sections were
performed on ConfOS 0.81 on 29 November 2026 between 00:13 and 01:01 UTC, and 0.82 behaves the same there (where an
output names the release, it says 0.81). That disk was assembled from `declarations/law.conf` of the ConfOS tree: the declaration of the base with
three opened folders added (`/home/tester/work`, `/root/work`, `/home/tester/build`). The outputs are shown as the
machine printed them, shortened only where a line says so.

The commands were sent to the machine over SSH, one after another, into one shell. Two things follow from that:

- a message of the shell about a command it could not start names the line of its input, for example
  `bash: line 7: ./hello.sh: Permission denied`; typed at a prompt, the same message has no `line 7:`;
- the prompts in this book are written as `ACCOUNT@HOST:FOLDER$` (or `#` for root).

The accounts are `tester` (from the base declaration), `sam` (added in chapter 3) and `root`. The host name is
`confos` until chapter 3 changes it to `workbench`.

# 1. The declaration

## 1.1 Where it is

On a running ConfOS the declaration that the next application will apply, the *candidate*, is
`/data/confos/declaration.conf`. Only root can read the folder `/data/confos`; the files that lines name (recipes,
sources, files to place) lie beside the declaration, in that folder or below it. On the machine of this book:

```
root@confos:~# ls -l /data/confos
total 16
-rw-r--r-- 1 root root 1932 Nov 28 16:33 base.conf
-rw-r--r-- 1 root root  252 Nov 28 16:33 declaration.conf
-rw-r--r-- 1 root root  204 Nov 28 16:33 keys.conf
-rw-r--r-- 1 root root   35 Nov 28 16:33 sudoers-tester
root@confos:~# cat /data/confos/declaration.conf
# The base declaration plus three opened folders: the checks of the Law (scripts/law-tests.sh)
# and the system building its own packages under the Law (REBUILD-LAW.tsv).
include base.conf
open /home/tester/work
open /root/work
open /home/tester/build
```

The declaration is one description in three files: `declaration.conf` includes `base.conf`, and `base.conf` includes
`keys.conf`. `sudoers-tester` is not a part of the description; it is a file that a line of `base.conf` places into
the image. Everything in `base.conf` except its 63 `package` lines:

```
root@confos:~# grep -v "^package" /data/confos/base.conf
# ConfOS: the declaration of the base system (release 0.81).
# Every package of the base, the settings of a virtual machine, an account for a person.
# The SSH keys are in a second file of the same description (keys.conf), written by whoever
# builds the system: see INTERFACE.md.
base 0.81
setting hostname confos
setting timezone Etc/UTC
setting locale C.UTF-8
network auto 10.0.2.15/24 10.0.2.2
account tester 1000 1000 users /bin/bash /home/tester
file /etc/sudoers.d/tester 0440 57ffd9aff278fe5993a0ac2476083dc8b9eca94164369543970daa388df28992 sudoers-tester
include keys.conf
```

## 1.2 How to read a line

A line is split into words the way a shell splits a command: spaces separate words, quotes keep spaces inside a
word, and `#` starts a comment. The first word is the kind of the line; the other words say what it names. One line
names one thing, and a second line for the same thing is an error (section 8.3 shows the message).

Anyone can read the declaration in force, without root: `confos show` prints every file of it. Counting the first
words gives the kinds of lines a declaration uses:

```
root@confos:/data/confos# confos show | grep -v '^#' | awk 'NF {print $1}' | sort | uniq -c
      1 account
      2 authorized-key
      1 base
      1 file
      2 include
      1 network
      3 open
     63 package
      3 setting
```

ConfOS 0.82 knows fifteen kinds of lines:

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
root@confos:/data/confos# confos check
OK 097da4e69813e5774a098eb957d69ac710b079ea0048a3d6a9c3c6824d352a94 75 lines
root@confos:~# confos status
APPLIED 4828680fd99e4f1333300d3a0146f5246c5f9208eddaf4910de25313845974aa
```

When the two identities are equal, the candidate is the law. Here they differ although nobody has edited a file: the
disk was assembled from a main file named `law.conf`, and on the disk the main file is named `declaration.conf`.
The name of the main file is part of the identity, so the same lines under another name are another declaration.
The first application in chapter 2 makes the two equal; from then on they stay equal until a file is edited.

For a declaration of several files the identity is the SHA-256 of a short list: for each file, in the order the
files are read (the main file first, each included file where its `include` line stands), its name, a zero byte,
the SHA-256 of its bytes, and a new line. You can compute it yourself:

```
root@confos:/data/confos# for f in declaration.conf base.conf keys.conf; do printf '%s\0%s\n' $f $(sha256sum < $f | cut -d' ' -f1); done | sha256sum
097da4e69813e5774a098eb957d69ac710b079ea0048a3d6a9c3c6824d352a94  -
```

A line that you have written and not yet applied is not law. The way from a candidate to the law is always the same:

1. edit the files in `/data/confos` (as root);
2. `confos check`: nothing is changed, the lines are checked, the new identity is printed;
3. `confos apply`: the packages that the store lacks are built, a new root is made from the lines and from nothing
   else, and the computer restarts into it;
4. `confos status` prints `APPLIED` and the new identity. This is the report of success.

Because the connection ends with the restart, wait like this from another computer, where `$NEW` is the identity that
`confos check` printed:

```
ssh root@HOST 'confos apply' &
until ssh root@HOST confos status 2>/dev/null | grep -q "^APPLIED $NEW"; do sleep 5; done
```

The applications of chapters 2 to 6 took between 31 and 55 seconds each from `confos apply` to `APPLIED`, including
the restart and the building of the small packages they needed; one that builds a kernel of your own (section 3.6)
takes several minutes.

# 2. A program: a recipe and a line

## 2.1 Programs of the base

`package NAME VERSION` installs a program of the base: it is built from the recipe `recipes/NAME.recipe` of the
release that the `base` line names, and that recipe must have that version. The 63 lines of `base.conf` are of this
form, for example `package python 3.14.7` or `package nftables 1.1.7`. A program of the base that you do not need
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

As a recipe, saved as `/data/confos/programs/hello/hello.recipe` with the source beside it:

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

### The line

The line names the recipe and its SHA-256. A line without the checksum is refused, and the message tells the
checksum that the file has:

```
root@confos:/data/confos# echo "package hello 2.12.3 programs/hello/hello.recipe" >> declaration.conf
root@confos:/data/confos# confos check; echo "exit $?"
confos: declaration.conf:7: package hello 2.12.3 programs/hello/hello.recipe: a recipe beside the declaration needs its SHA-256 on the line ('package NAME VERSION RECIPE SHA256'); the file programs/hello/hello.recipe has sha256 2f0ef9483f04ce421f2513d2361e6917a2484388d307b7063630566a6d077b69
exit 1
root@confos:/data/confos# sed -i '$d' declaration.conf
root@confos:/data/confos# echo "package hello 2.12.3 programs/hello/hello.recipe $(sha256sum programs/hello/hello.recipe | cut -d" " -f1)" >> declaration.conf
root@confos:/data/confos# tail -1 declaration.conf
package hello 2.12.3 programs/hello/hello.recipe 2f0ef9483f04ce421f2513d2361e6917a2484388d307b7063630566a6d077b69
root@confos:/data/confos# confos check
OK ce467ebb8fca573f5f7018ee3825a1374091ef807aaa0b3c7bc3a4a64e6f394a 76 lines
```

The checksum is a word of the line, so the identity of the declaration covers the recipe: change one byte of the
recipe and the line no longer fits it.

### Applying

```
root@confos:/data/confos# confos apply
APPLYING ce467ebb8fca573f5f7018ee3825a1374091ef807aaa0b3c7bc3a4a64e6f394a
building hello 2.12.3 from /data/confos/work/recipes/hello/hello.recipe
SELECTED ce467ebb8fca573f5f7018ee3825a1374091ef807aaa0b3c7bc3a4a64e6f394a; restarting; after the restart `confos status` prints APPLIED ce467ebb8fca573f5f7018ee3825a1374091ef807aaa0b3c7bc3a4a64e6f394a
```

(`confos apply` also prints one line `installed NAME-VERSION` for each package of the new root; those lines are
left out here and in the rest of the book.) After the restart:

```
root@confos:~# confos status
APPLIED ce467ebb8fca573f5f7018ee3825a1374091ef807aaa0b3c7bc3a4a64e6f394a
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
built-with apparmor-4.1.8 autoconf-2.73 ... (the 63 packages of the base) ... declaration-4828680fd99e4f1333300d3a0146f5246c5f9208eddaf4910de25313845974aa ... zstd-1.5.7
dir usr 0755 0:0
dir usr/bin 0755 0:0
file usr/bin/hello 0755 0:0 65048 73665010f2058087344310f693460d6661e44046bdf8bf584cc7b220de344d64
root@confos:~# ls -l /system/packages/hello-*
-rw-r--r-- 1 root root 23344 Nov 29 00:49 /system/packages/hello-2.12.3.confpkg
```

The package holds one file, `/usr/bin/hello`. The manual page, the info pages and the translations that
`make install` wrote were removed by the package tool, which leaves documentation out of every package (section 8.5).

## 2.3 Removing a line

Remove the line and apply, and what the line brought is no longer on the computer:

```
root@confos:/data/confos# sed -i '/^package hello /d' declaration.conf
root@confos:/data/confos# confos check
OK 097da4e69813e5774a098eb957d69ac710b079ea0048a3d6a9c3c6824d352a94 75 lines
root@confos:/data/confos# confos apply
APPLYING 097da4e69813e5774a098eb957d69ac710b079ea0048a3d6a9c3c6824d352a94
SELECTED 097da4e69813e5774a098eb957d69ac710b079ea0048a3d6a9c3c6824d352a94; restarting; after the restart `confos status` prints APPLIED 097da4e69813e5774a098eb957d69ac710b079ea0048a3d6a9c3c6824d352a94
root@confos:~# confos status
APPLIED 097da4e69813e5774a098eb957d69ac710b079ea0048a3d6a9c3c6824d352a94
root@confos:~# hello; echo "exit $?"
bash: line 5: hello: command not found
exit 127
root@confos:~# ls /usr/lib/confpkg/hello.passport /system/packages/hello-*
ls: cannot access '/usr/lib/confpkg/hello.passport': No such file or directory
ls: cannot access '/system/packages/hello-*': No such file or directory
root@confos:~# ls /data/confos/programs/hello
hello-2.12.3.tar.gz
hello.recipe
```

The serial console showed what the new generation removed once it had started:

```
removing /system/generations/ce467ebb8fca573f5f7018ee3825a1374091ef807aaa0b3c7bc3a4a64e6f394a (no line of the declaration in force brings it)
removing /system/packages/hello-2.12.3.confpkg (no line of the declaration in force brings it)
```

The recipe and the source stay in `/data/confos`: they are your files, and the next time you write the line, the
program is built from them again. The identity is again `097da4e6...`, the same as before the line was added: the
same files are the same declaration, and now it is also the one in force.

## 2.4 Any build instruction becomes a recipe and a line

Linux distributions have catalogues of packages, and the Beyond Linux From Scratch book has a page for each of
hundreds of programs. ConfOS has neither. Instead, the instruction that comes with a program, in its `README` or
`INSTALL` or on its web page, is turned into a recipe. The rules are few:

| the instruction says | in the recipe |
|---|---|
| download a file | a `source:` line with the file name and its SHA-256; the file lies beside the recipe |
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
here):

```
root@confos:/data/confos# echo "account sam auto auto users /bin/bash /home/sam" >> declaration.conf
root@confos:/data/confos# grep '^authorized-key tester' keys.conf | sed 's/^authorized-key tester /authorized-key sam /' >> keys.conf
root@confos:/data/confos# cut -c1-40 keys.conf
authorized-key root ssh-ed25519 AAAAC3Nz
authorized-key tester ssh-ed25519 AAAAC3
authorized-key sam ssh-ed25519 AAAAC3Nza
```

After the application (together with the settings of the next sections):

```
root@workbench:~# id sam
uid=1001(sam) gid=1001(sam) groups=1001(sam),999(users)
root@workbench:~# grep ^sam: /etc/passwd
sam:x:1001:1001:sam:/home/sam:/bin/bash
root@workbench:~# ls -ld /home/sam
drwxr-x--- 3 sam sam 4096 Nov 29 01:51 /home/sam
```

`auto` gave 1001, because the numbers are handed out in the order of the lines from 1000, and 1000 is taken by
`tester`. The declaration does not promise this number: on another computer, with other lines, it may be another.
Write the number when it matters.

The new home already holds the start files of the shells and of a few programs, empty and owned by root:

```
sam@workbench:~$ ls -la
total 12
drwxr-x--- 3 sam  sam  4096 Nov 29 01:51 .
drwxr-xr-x 4 root root 4096 Nov 29 01:51 ..
-rw-r--r-- 1 root root    0 Jan  1  2026 .bash_login
-rw-r--r-- 1 root root    0 Jan  1  2026 .bash_logout
-rw-r--r-- 1 root root    0 Jan  1  2026 .bash_profile
-rw-r--r-- 1 root root    0 Jan  1  2026 .bashrc
-rw-r--r-- 1 root root    0 Jan  1  2026 .curlrc
-rw-r--r-- 1 root root    0 Jan  1  2026 .inputrc
-rw-r--r-- 1 root root    0 Jan  1  2026 .pdbrc
-rw-r--r-- 1 root root    0 Jan  1  2026 .profile
drwxr-xr-x 2 root root 4096 Nov 29 01:51 .ssh
```

A start file is code that a program runs by itself; written by the account, it would run commands that no line
records. So these files are part of the image, and they cannot be changed.

A password for the console, with a hash made by `openssl passwd`:

```
root@workbench:/data/confos# openssl passwd -6 -salt examplesalt "an example password"
$6$examplesalt$7gi4onMIkp1RSHsSDRwvdfgl70cP0ONFues2N36d6PxhsRNzlTEEdxn0JRmmsFGt5j9Cd1nArp9Ervb6AxX/I1
root@workbench:/data/confos# echo "password sam $(openssl passwd -6 -salt examplesalt "an example password")" >> declaration.conf
```

and, after the application, `grep ^sam: /etc/shadow | cut -c1-40` prints `sam:$6$examplesalt$7gi4onMIkp1RSHsSDRwvd`.
Use a salt of your own, or leave `-salt` out. Over SSH only keys are accepted; a password is for the console. Keep a
`password` line for at least one account that may use `sudo` or for root: chapter 5 shows when the console is the
only way left into the computer.

`group staff 2000` makes a group (`getent group staff` prints `staff:x:2000:`). A right is a file: the base
declaration lets `tester` use `sudo` through the line `file /etc/sudoers.d/tester ...` (section 8.1).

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

(`date` prints the time it was asked to set, but the clock did not change.) With the line:

```
root@confos:/data/confos# sed -i -e 's/^setting hostname confos$/setting hostname workbench/' -e 's|^setting timezone Etc/UTC$|setting timezone Europe/Berlin|' -e 's/^setting locale C.UTF-8$/setting locale en_US.UTF-8/' base.conf
root@confos:/data/confos# grep ^setting base.conf
setting hostname workbench
setting timezone Europe/Berlin
setting locale en_US.UTF-8
root@confos:/data/confos# confos check
OK 35d543c1ff1d0e5983f9a49aac44fe8f569d983ee375d6ebb9579fe373f14794 77 lines
```

and after the application:

```
root@workbench:~# hostname; date; locale | head -2
workbench
Sun Nov 29 01:51:54 CET 2026
LANG=C.UTF-8
LC_CTYPE="C.UTF-8"
```

The time zone is in force. The language is not; the next section says why.

## 3.3 Language

`setting locale NAME`
:   `C.UTF-8` (the default), `en_US.UTF-8`, `C` or `POSIX`: the language (`LANG`) of every session, login shells and
    SSH commands alike, and of every service.

The declaration of the base names the default in `base.conf`, so that it is visible. To use American English, change
that line (a second `setting locale` line would be refused as a duplicate) and apply:

```
root@confos:/data/confos# grep -n '^setting locale' base.conf
71:setting locale C.UTF-8
root@confos:/data/confos# sed -i 's/^setting locale C.UTF-8$/setting locale en_US.UTF-8/' base.conf
root@confos:/data/confos# grep -n '^setting locale' base.conf
71:setting locale en_US.UTF-8
root@confos:/data/confos# confos apply
SELECTED b393a2999dcb4d3d8546eea483855c5604ed35258baa55f5d6c9c50dd717cdd9; restarting; after the restart `confos status` prints APPLIED b393a2999dcb4d3d8546eea483855c5604ed35258baa55f5d6c9c50dd717cdd9
(serial console of the restart)
CONFOS READY b393a2999dcb4d3d8546eea483855c5604ed35258baa55f5d6c9c50dd717cdd9
CONFOS BOOT DONE 0.82
root@confos:~# cat /etc/locale.conf
LANG=en_US.UTF-8
tester@confos:~$ echo LANG=$LANG; locale | head -3; date
LANG=en_US.UTF-8
LANG=en_US.UTF-8
LC_CTYPE="en_US.UTF-8"
LC_NUMERIC="en_US.UTF-8"
Sun Nov 29 04:22:51 AM UTC 2026
tester@confos:~$ bash -lc 'echo "LANG in a login shell: $LANG"'
LANG in a login shell: en_US.UTF-8
```

Since ConfOS 0.82 the line reaches every session: the SSH server passes the language of the line to every command,
and the start file of the shells, `/etc/profile`, reads it from `/etc/locale.conf` for every login shell. Services
get it as well. (In 0.81 the line wrote only `/etc/locale.conf`, and every session had `C.UTF-8`.) A person may still
choose another language for one command or one session, `LANG=C.UTF-8 date`: that is the person's own action and
changes nothing on the computer.

## 3.4 Host name and kernel parameters

`setting hostname NAME`
:   The host name (default `confos`).

`setting sysctl:KEY VALUE`
:   A kernel parameter, set at every start, for example `setting sysctl:net.ipv4.ip_forward 0`.

Section 3.2 changed the host name by its line; by hand it is refused:

```
root@confos:~# hostname workbench; echo "exit $?"
hostname: cannot set name to ‘workbench’: Operation not permitted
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
root@confos:~# ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP>
eth0             UP             52:54:00:12:34:56 <BROADCAST,MULTICAST,UP,LOWER_UP>
root@workbench:~# ip addr add 10.0.2.99/24 dev eth0; echo "exit $?"
RTNETLINK answers: Operation not permitted
exit 2
```

To change the address, change the line and apply. On a network that gives addresses by DHCP, the line is `network
IFACE dhcp` (since ConfOS 0.82; section 3.6). (The outputs of this section are those of 0.81; 0.82 does the same.)

## 3.6 Network and Wi-Fi

### Introduction

This section is written for any computer: the Wi-Fi chip and its firmware are your own, and you find out what they
are as chapter 10.4 of *Building ConfOS* explains. The examples were performed on ConfOS 0.82 in a virtual machine,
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
their output is in `/run/confos-net/`.

### The kernel: wireless stack, driver and firmware

The kernel of ConfOS has the wireless stack built in (`CONFIG_CFG80211` and `CONFIG_MAC80211`), but no driver for a
Wi-Fi chip. A driver, and the firmware file most chips need, enter through a kernel of your own: the recipe of the
base kernel with your list of options added, beside the declaration, named on the `package linux` line with its
SHA-256. *Building ConfOS*, chapter 10.4, shows how to find the driver and the firmware of your chip and how to build
the firmware into the kernel (`CONFIG_EXTRA_FIRMWARE`). `HARDWARE.md` in the ConfOS tree has one worked example, a
laptop with a Broadcom BCM43602 chip; it is an example, not the rule. For the virtual machine of this section the list
of options was one line, the kernel's simulated radios, saved as `/data/confos/kernel/my-hardware.config` beside the
kernel recipe `/data/confos/kernel/linux.recipe` of *Building ConfOS* 10.4 (see the transcript below).

### libnl-3.12.0

libnl is a library that programs use to talk to the kernel through netlink, the kernel's interface for network
settings. wpa_supplicant uses it to control the Wi-Fi chip through the wireless stack (nl80211).

- Download: https://github.com/thom311/libnl/releases/download/libnl3_12_0/libnl-3.12.0.tar.gz
- SHA-256: `fc51ca7196f1a3f5fdf6ffd3864b50f4f9c02333be28be4eeca057e103c0dd18` (equal to the checksum file its author
  publishes beside it)
- Size: 1.1 MiB
- Licence: LGPL-2.1
- Needs at build time: bison and flex (both in the base)

The recipe, saved as `/data/confos/wifi/libnl.recipe` with the source beside it:

```
name: libnl
version: 3.12.0
source: libnl-3.12.0.tar.gz fc51ca7196f1a3f5fdf6ffd3864b50f4f9c02333be28be4eeca057e103c0dd18
needs: bison flex
build:
./configure --prefix=/usr --sysconfdir=/etc --disable-static
make
make DESTDIR=$DEST install
```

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

`/data/confos/wifi/dhcpcd.recipe`:

```
name: dhcpcd
version: 10.5.2
source: dhcpcd-10.5.2.tar.xz 3e476657fdb6eeb38b277da3a48d0ac0113ecce5858ebdcddff2b629faed52b4
build:
./configure --prefix=/usr --sysconfdir=/etc --libexecdir=/usr/lib/dhcpcd \
            --runstatedir=/run/confos-net --dbdir=/run/confos-net/dhcpcd --disable-privsep
make
make DESTDIR=$DEST install
```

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

### A network that gives addresses by DHCP

The kernel line, the two package lines, and `network eth0 dhcp` instead of the fixed address of the base, applied
together (the user network of QEMU has a DHCP server):

```
root@confos:/data/confos# ls kernel wifi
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
root@confos:/data/confos# cat kernel/my-hardware.config
# My computer: options on top of the ConfOS kernel configuration.
# A virtual machine has no radio: two simulated Wi-Fi radios (wlan0, wlan1) stand in for a real chip.
CONFIG_MAC80211_HWSIM=y
root@confos:/data/confos# sed -i "s|^package linux 7.1.8\$|package linux 7.1.8 kernel/linux.recipe $(sha256sum kernel/linux.recipe | cut -d' ' -f1)|" base.conf
root@confos:/data/confos# sed -i 's|^network auto 10.0.2.15/24 10.0.2.2$|network eth0 dhcp|' base.conf
root@confos:/data/confos# grep -n '^package linux \|^network' base.conf
66:package linux 7.1.8 kernel/linux.recipe 3e2fa0a254c9544966d3fc19cc890574208a5013d7ef52aadfdbd6c3ae5a07bb
72:network eth0 dhcp
root@confos:/data/confos# echo "package libnl 3.12.0 wifi/libnl.recipe $(sha256sum wifi/libnl.recipe | cut -d" " -f1)" >> declaration.conf
root@confos:/data/confos# echo "package dhcpcd 10.5.2 wifi/dhcpcd.recipe $(sha256sum wifi/dhcpcd.recipe | cut -d" " -f1)" >> declaration.conf
root@confos:/data/confos# tail -2 declaration.conf; confos check
package libnl 3.12.0 wifi/libnl.recipe 6f2870b9806fc6fcdc71c1d42f21c5b871fba6f31386b7fb6432ab48d1f84da0
package dhcpcd 10.5.2 wifi/dhcpcd.recipe 294632b1731e7a4a6753831c29afc51962b2066431e1d1fda3715b3be963e6c4
OK f7e135feb901a94ac7b8c2af103379aebe33edd2db3821af1bc8615754f44e74 77 lines
root@confos:/data/confos# confos apply
installed confos-boot-0.82
installed libnl-3.12.0
installed dhcpcd-10.5.2
SELECTED f7e135feb901a94ac7b8c2af103379aebe33edd2db3821af1bc8615754f44e74; restarting; after the restart `confos status` prints APPLIED f7e135feb901a94ac7b8c2af103379aebe33edd2db3821af1bc8615754f44e74
(serial console of the restart)
CONFOS READY f7e135feb901a94ac7b8c2af103379aebe33edd2db3821af1bc8615754f44e74
root@confos:~# grep -E 'CONFIG_MAC80211_HWSIM=|CONFIG_CFG80211=' /boot/config-*
CONFIG_CFG80211=y
CONFIG_MAC80211_HWSIM=y
root@confos:~# ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP>
eth0             UP             52:54:00:12:34:56 <BROADCAST,MULTICAST,UP,LOWER_UP>
wlan0            DOWN           02:00:00:00:00:00 <BROADCAST,MULTICAST>
wlan1            DOWN           02:00:00:00:01:00 <BROADCAST,MULTICAST>
hwsim0           DOWN           12:00:00:00:00:00 <BROADCAST,MULTICAST>
sit0@NONE        DOWN           0.0.0.0 <NOARP>
root@confos:~# confos services
dhcp-eth0 line 167 /usr/sbin/dhcpcd -B -4 eth0
root@confos:~# ip -4 -br addr show eth0; ip route
eth0             UP             10.0.2.15/24
default via 10.0.2.2 dev eth0 proto dhcp src 10.0.2.15 metric 1002
10.0.2.0/24 dev eth0 proto dhcp scope link src 10.0.2.15 metric 1002
root@confos:~# ls -l /etc/resolv.conf; cat /etc/resolv.conf
lrwxrwxrwx 1 root root 27 Jan  1  2026 /etc/resolv.conf -> /run/confos-net/resolv.conf
# Generated by dhcpcd from eth0.dhcp
# /etc/resolv.conf.head can replace this line
nameserver 10.0.2.3
# /etc/resolv.conf.tail can replace this line
root@confos:~# cat /run/confos-net/dhcp-eth0.log
dhcpcd-10.5.2 starting
eth0: waiting for carrier
eth0: carrier acquired
DUID 00:01:00:01:32:9e:67:16:52:54:00:12:34:56
eth0: IAID 00:12:34:56
eth0: soliciting a DHCP lease
eth0: offered 10.0.2.15 from 10.0.2.2
eth0: probing address 10.0.2.15/24
eth0: leased 10.0.2.15 for 86400 seconds
eth0: adding route to 10.0.2.0/24
eth0: adding default route via 10.0.2.2
root@confos:~# cat /proc/$(pgrep -x dhcpcd)/attr/current
confos-net (enforce)
```

The application built the kernel, libnl and dhcpcd inside the computer (about seven minutes with 4 processors). The
interfaces of the two simulated radios, `wlan0` and `wlan1`, are there; `eth0` got its address, its route and its
name server from the network, the DHCP client runs under `confos-net`, and the SSH connection of the examples came in
through that address. On your own computer the interface of your chip appears in the same way, under the name the
kernel gives it.

### wpa_supplicant-2.12

wpa_supplicant joins a Wi-Fi network: it finds the network, proves that it knows the key (WPA2 or WPA3), and keeps
the connection. It reads the networks it may join from one configuration file, the file of the `wifi` line.

- Download: https://w1.fi/releases/wpa_supplicant-2.12.tar.gz
- SHA-256: `08e23937e16d0155e55cab2b51f51fbe10d80a1aa91c4e15442645059b737ef6`
- Size: 4.1 MiB
- Licence: BSD
- Needs at build time: libnl (above) and openssl (in the base)

The build options of wpa_supplicant are a file of their own, `.config`. Here it is a second source of the recipe,
`/data/confos/wifi/wpa_supplicant.config`, pinned by its SHA-256 like the source:

```
CONFIG_DRIVER_NL80211=y
CONFIG_LIBNL32=y
CONFIG_TLS=openssl
CONFIG_SAE=y
CONFIG_BACKEND=file
CONFIG_AP=y
```

`/data/confos/wifi/wpa_supplicant.recipe`:

```
name: wpa_supplicant
version: 2.12
source: wpa_supplicant-2.12.tar.gz 08e23937e16d0155e55cab2b51f51fbe10d80a1aa91c4e15442645059b737ef6
source: wpa_supplicant.config a50199b713d9ae45731136fd991d42075dbf017011a9651cf9dd0e5b5494b53f
needs: libnl openssl
build:
cd wpa_supplicant
cp $SOURCES/wpa_supplicant.config .config
make BINDIR=/usr/sbin LIBDIR=/usr/lib
install -Dm755 wpa_supplicant $DEST/usr/sbin/wpa_supplicant
install -Dm755 wpa_passphrase $DEST/usr/bin/wpa_passphrase
```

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
and nothing changes. So it comes after the restart above.

### The saved networks, and joining

A saved network is a setting, so it is a line. `wpa_passphrase` (once installed) prints a network block for a name
and a passphrase, with the key derived from it. The file of the example, its version with a control interface, which
is refused, the access point played by the second radio, and the lines:

```
root@confos:/data/confos# cat wifi/client.conf
network={
	ssid="confos-test"
	key_mgmt=WPA-PSK
	psk="a test passphrase"
}
root@confos:/data/confos# cat wifi/client-ctrl.conf
ctrl_interface=/run/confos-net/wpa
network={
	ssid="confos-test"
	psk="a test passphrase"
}
root@confos:/data/confos# cp declaration.conf try.conf; echo "wifi wlan0 wifi/client-ctrl.conf $(sha256sum wifi/client-ctrl.conf | cut -d" " -f1)" >> try.conf
root@confos:/data/confos# confos check try.conf; echo "exit $?"; rm try.conf
confos: try.conf:9: wifi wlan0: wifi/client-ctrl.conf line 1: 'ctrl_interface' is refused (a control interface, a rewrite of the file, or code named by the file)
exit 1
root@confos:/data/confos# cat wifi/ap.conf
network={
	ssid="confos-test"
	mode=2
	frequency=2412
	key_mgmt=WPA-PSK
	proto=RSN
	pairwise=CCMP
	group=CCMP
	psk="a test passphrase"
}
root@confos:/data/confos# echo "package wpa_supplicant 2.12 wifi/wpa_supplicant.recipe $(sha256sum wifi/wpa_supplicant.recipe | cut -d" " -f1)" >> declaration.conf
root@confos:/data/confos# echo "wifi wlan0 wifi/client.conf $(sha256sum wifi/client.conf | cut -d" " -f1)" >> declaration.conf
root@confos:/data/confos# echo "network wlan0 192.168.77.2/24" >> declaration.conf
root@confos:/data/confos# echo "wifi wlan1 wifi/ap.conf $(sha256sum wifi/ap.conf | cut -d" " -f1)" >> declaration.conf
root@confos:/data/confos# echo "network wlan1 192.168.77.1/24" >> declaration.conf
root@confos:/data/confos# tail -5 declaration.conf; confos check
package wpa_supplicant 2.12 wifi/wpa_supplicant.recipe 8cbc17a58679e19df0f89d9ae02906ba16b4dd6cd7880d5e043a791e4a27fec3
wifi wlan0 wifi/client.conf d2acdb2ddb6faab40c1335cabb9530eb6afc2e43c03badddbe14d8bd6858518a
network wlan0 192.168.77.2/24
wifi wlan1 wifi/ap.conf d3e806566db7b491997686c5bbea082676884b7382571df327dbb1fdf2246a57
network wlan1 192.168.77.1/24
OK 10dcb855a3874ed28bf407912e6dad8685feeeb6c363202f7a867e1ef92b33de 82 lines
root@confos:/data/confos# confos apply
installed dhcpcd-10.5.2
installed wpa_supplicant-2.12
SELECTED 10dcb855a3874ed28bf407912e6dad8685feeeb6c363202f7a867e1ef92b33de; restarting; after the restart `confos status` prints APPLIED 10dcb855a3874ed28bf407912e6dad8685feeeb6c363202f7a867e1ef92b33de
(serial console of the restart)
CONFOS READY 10dcb855a3874ed28bf407912e6dad8685feeeb6c363202f7a867e1ef92b33de
CONFOS BOOT DONE 0.82
root@confos:~# confos services
dhcp-eth0 line 169 /usr/sbin/dhcpcd -B -4 eth0
wifi-wlan0 line 170 /usr/sbin/wpa_supplicant -i wlan0 -c /etc/confos/wifi/wlan0.conf -D nl80211
wifi-wlan1 line 172 /usr/sbin/wpa_supplicant -i wlan1 -c /etc/confos/wifi/wlan1.conf -D nl80211
root@confos:~# cat /run/confos-net/wifi-wlan0.log
Successfully initialized wpa_supplicant
wlan0: SME: Trying to authenticate with 02:00:00:00:01:00 (SSID='confos-test' freq=2412 MHz)
wlan0: Trying to associate with 02:00:00:00:01:00 (SSID='confos-test' freq=2412 MHz)
wlan0: Associated with 02:00:00:00:01:00
wlan0: CTRL-EVENT-SUBNET-STATUS-UPDATE status=0
wlan0: WPA: Key negotiation completed with 02:00:00:00:01:00 [PTK=CCMP GTK=CCMP]
wlan0: CTRL-EVENT-CONNECTED - Connection to 02:00:00:00:01:00 completed [id=0 id_str=]
root@confos:~# cat /run/confos-net/wifi-wlan1.log
Successfully initialized wpa_supplicant
wlan1: interface state UNINITIALIZED->ENABLED
wlan1: AP-ENABLED
wlan1: CTRL-EVENT-CONNECTED - Connection to 02:00:00:00:01:00 completed [id=0 id_str=]
wlan1: AP-STA-CONNECTED 02:00:00:00:00:00
wlan1: EAPOL-4WAY-HS-COMPLETED 02:00:00:00:00:00
root@confos:~# ip -br addr show wlan0
wlan0            UP             192.168.77.2/24
root@confos:~# ls -l /etc/confos/wifi/
total 1
-rw------- 1 root root  75 Jan  1  2026 wlan0.conf
-rw------- 1 root root 137 Jan  1  2026 wlan1.conf
root@confos:~# cat /proc/$(pgrep -f '^/usr/sbin/wpa_supplicant -i wlan0')/attr/current
confos-net (enforce)
root@confos:~# ip link set wlan0 down; echo "exit $?"
RTNETLINK answers: Operation not permitted
exit 2
root@confos:~# kill $(pgrep -f '^/usr/sbin/wpa_supplicant -i wlan0'); echo "exit $?"
bash: line 1: kill: (170) - Permission denied
exit 1
root@confos:~# echo "network={}" >> /etc/confos/wifi/wlan0.conf; echo "exit $?"
bash: line 1: /etc/confos/wifi/wlan0.conf: Read-only file system
exit 1
root@confos:~# echo "nameserver 192.0.2.1" > /etc/resolv.conf; echo "exit $?"
bash: line 1: /etc/resolv.conf: Permission denied
exit 1
root@confos:~# ls /run/confos-net/
dhcpcd
dhcp-eth0.log
resolv.conf
wifi-wlan0.log
wifi-wlan1.log
tester@confos:~$ cat /etc/confos/wifi/wlan0.conf
cat: /etc/confos/wifi/wlan0.conf: Permission denied
tester@confos:~$ wpa_passphrase example-network "example passphrase"
network={
	ssid="example-network"
	#psk="example passphrase"
	psk=923016b176eeb686bba280deae2ec679fe4eb91017fbbd20695d1b08293e580f
}
```

The client on `wlan0` found the network, proved its key and completed the WPA2 handshake with the access point on
`wlan1`; both programs, and the DHCP client, run under `confos-net`. The saved network is in the image, readable only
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
root@confos:/data/confos# sed -i '/^wifi /d; /^network wlan/d; /^package wpa_supplicant /d' declaration.conf
root@confos:/data/confos# confos apply
SELECTED f7e135feb901a94ac7b8c2af103379aebe33edd2db3821af1bc8615754f44e74; restarting; after the restart `confos status` prints APPLIED f7e135feb901a94ac7b8c2af103379aebe33edd2db3821af1bc8615754f44e74
(serial console of the restart)
CONFOS READY f7e135feb901a94ac7b8c2af103379aebe33edd2db3821af1bc8615754f44e74
CONFOS BOOT DONE 0.82
root@confos:~# confos services
dhcp-eth0 line 164 /usr/sbin/dhcpcd -B -4 eth0
root@confos:~# ls /etc/confos/wifi; command -v wpa_supplicant || echo "no wpa_supplicant"
ls: cannot access '/etc/confos/wifi': No such file or directory
no wpa_supplicant
```

The programs, the saved networks and the package of wpa_supplicant left the computer with their lines; the DHCP
client of `eth0` stays, because its line stays.

## 3.7 Bluetooth (waiting for a change of ConfOS)

Bluetooth needs the same kind of preparation: the driver and often a firmware file in your own kernel, and in user
space the BlueZ programs, which need D-Bus and GLib. A pairing is a setting, so it would be a line. ConfOS 0.82 has
none of these programs and no line for pairings, and the programs would need a right of their own, as the programs of
Wi-Fi have under `confos-net`. This section will describe it when a release brings it.

## 3.8 Services and the packet filter

`service NAME enabled|disabled /PATH/PROGRAM [ARG...]`
:   A program started at boot, and started again whenever it ends. It runs as root, confined exactly like a session;
    its output goes to `/var/log/confos/NAME.log`.

`rule NAME 'add rule inet confos input ...'`
:   One rule of the packet filter, added to the input chain in the order of the names.

A service that only waits, and a rule that drops the telnet port:

```
root@workbench:/data/confos# echo "service ticker enabled /usr/bin/sleep infinity" >> declaration.conf
root@workbench:/data/confos# echo "rule no-telnet 'add rule inet confos input tcp dport 23 drop'" >> declaration.conf
```

After the application:

```
root@workbench:~# confos services
ticker enabled 185 /usr/bin/sleep infinity
root@workbench:~# cat /proc/$(pgrep -x sleep)/attr/current
confos-session (enforce)
root@workbench:~# ls -l /var/log/confos/
total 0
-rw-r--r-- 1 root root 0 Nov 29 01:58 ticker.log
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
has no process and goes on. A service that ends at once (performed on 0.82):

```
root@confos:/data/confos# echo "service broken enabled /usr/bin/false" >> declaration.conf
root@confos:/data/confos# confos apply
SELECTED b43807035dc696242e3aeeaa02617f816a89b9e824cb11041033853aa06e497f; restarting; after the restart `confos status` prints APPLIED b43807035dc696242e3aeeaa02617f816a89b9e824cb11041033853aa06e497f
(serial console of the restart)
rc.boot: service broken does not stay up (log: /var/log/confos/broken.log)
CONFOS SERVICE FAILED broken
CONFOS READY b43807035dc696242e3aeeaa02617f816a89b9e824cb11041033853aa06e497f
root@confos:~# confos status
APPLIED b43807035dc696242e3aeeaa02617f816a89b9e824cb11041033853aa06e497f
root@confos:~# confos services
broken enabled - /usr/bin/false
root@confos:~# cat /run/confos-services-failed
broken
root@confos:/data/confos# sed -i '/^service broken /d' declaration.conf
root@confos:/data/confos# confos apply
SELECTED b393a2999dcb4d3d8546eea483855c5604ed35258baa55f5d6c9c50dd717cdd9; restarting; after the restart `confos status` prints APPLIED b393a2999dcb4d3d8546eea483855c5604ed35258baa55f5d6c9c50dd717cdd9
(serial console of the restart)
CONFOS READY b393a2999dcb4d3d8546eea483855c5604ed35258baa55f5d6c9c50dd717cdd9
CONFOS BOOT DONE 0.82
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
root@workbench:/data/confos# echo "open /home/sam/projects" >> declaration.conf
root@workbench:/data/confos# confos check
OK 701f96c0e553eaff3f216970b0c9960e19dad323328e97a8806b209af0aa2ec3 78 lines
root@workbench:/data/confos# confos apply
APPLYING 701f96c0e553eaff3f216970b0c9960e19dad323328e97a8806b209af0aa2ec3
SELECTED 701f96c0e553eaff3f216970b0c9960e19dad323328e97a8806b209af0aa2ec3; restarting; after the restart `confos status` prints APPLIED 701f96c0e553eaff3f216970b0c9960e19dad323328e97a8806b209af0aa2ec3
```

The system made the folder at the start (it did not exist), owned by `sam`, and mounted it so that programs may run
from it, while the rest of the home stays closed:

```
sam@workbench:~$ confos show | grep '^open'
open /home/tester/work
open /root/work
open /home/tester/build
open /home/sam/projects
sam@workbench:~$ ls -ld projects
drwxr-xr-x 2 sam sam 4096 Nov 29 01:53 projects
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
root@workbench:/data/confos# sed -i '\|^open /home/sam/projects$|d' declaration.conf
root@workbench:/data/confos# confos check
OK 35d543c1ff1d0e5983f9a49aac44fe8f569d983ee375d6ebb9579fe373f14794 77 lines
(confos apply, restart)
sam@workbench:~$ confos show | grep '^open'
open /home/tester/work
open /root/work
open /home/tester/build
sam@workbench:~$ ls -l projects
total 28
-rw-r--r-- 1 sam sam    30 Nov 29 01:53 hello.py
-rwxr-xr-x 1 sam sam    21 Nov 29 01:53 hello.sh
-rwxr-xr-x 1 sam sam 15872 Nov 29 01:53 prog
-rw-r--r-- 1 sam sam    72 Nov 29 01:53 prog.c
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
root@workbench:~# confpkg install /system/packages/nano-9.3.confpkg; echo "exit $?"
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
root@workbench:/data/confos# mkdir -p mine && cp /home/sam/hello.sh /home/sam/prog.c mine/
root@workbench:/data/confos# echo "file /usr/local/bin/hello.sh 0755 $(sha256sum mine/hello.sh | cut -d" " -f1) mine/hello.sh" >> declaration.conf
root@workbench:/data/confos# echo "compile /usr/local/bin/prog 0755 $(sha256sum mine/prog.c | cut -d" " -f1) mine/prog.c -O2 -Wall" >> declaration.conf
root@workbench:/data/confos# tail -2 declaration.conf
file /usr/local/bin/hello.sh 0755 dbde3e1b7684010c46773fcb3da123a7fb62922adb2a128d0f5d733943551034 mine/hello.sh
compile /usr/local/bin/prog 0755 59f753952cdfcda14b8f15e852907c08fc6aa1d6fb53d36abd98983269a8d9ef mine/prog.c -O2 -Wall
root@workbench:/data/confos# confos check
OK 176565359fb503887af12ca01cdf89886308a60a085f984dd778ac74251a82d6 80 lines
```

After the application:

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
```

The recorded file runs; a copy of it in the home is a file of your own again and is refused. `/usr/local/bin` is not
on the search path (`PATH` is `/usr/bin:/usr/sbin` in a login shell), so call such programs by their full name.

## 5.3 When an application fails

`confos check` and `confos apply` refuse a declaration they cannot apply, and the declaration in force does not
change: the computer stays as it was, and `confos status` keeps the old identity. Examples are in sections 2.2 (a
recipe without its checksum), 3.6 (a saved network with a control interface) and 8.3.

Since ConfOS 0.82 `confos check` checks every line as `confos apply` does before it builds, the targets and
checksums of `file` lines included, so an `OK` means that nothing in the lines themselves stops the application.
What only a build can show, a recipe that fails, `confos apply` finds; and what that application built before it
failed leaves the system partition again, so that `APPLIED` stays true. Performed on 0.82, with a copy of the
declaration, a script `mine/hello.sh`, and a recipe `mine/broken.recipe` whose build fails on purpose after the
package `greeting` of chapter 2 has been built:

```
root@confos:/data/confos# printf "echo hello\n" > mine/hello.sh
root@confos:/data/confos# cp declaration.conf try.conf
root@confos:/data/confos# echo "file /etc/hosts 0644 $(sha256sum mine/hello.sh | cut -d" " -f1) mine/hello.sh" >> try.conf
root@confos:/data/confos# confos check try.conf; echo "exit $?"
confos: try.conf:7: file /etc/hosts: file targets must be in /home, /usr/local, /etc/confos/user or /etc/sudoers.d
exit 1
root@confos:/data/confos# cp declaration.conf try.conf
root@confos:/data/confos# echo "file /usr/local/bin/hello.sh 0755 0000000000000000000000000000000000000000000000000000000000000000 mine/hello.sh" >> try.conf
root@confos:/data/confos# confos check try.conf; echo "exit $?"
confos: try.conf:7: file /usr/local/bin/hello.sh: checksum mismatch: mine/hello.sh has sha256 5dbad7dd0b9b122dcd9956884390f4aac4738caba8ff53498a7ab6718b176c30, the line names 0000000000000000000000000000000000000000000000000000000000000000
exit 1
root@confos:/data/confos# printf "name: broken\nversion: 1.0\nbuild:\necho this build fails on purpose\nfalse\n" > mine/broken.recipe
root@confos:/data/confos# cp declaration.conf try.conf
root@confos:/data/confos# echo "package greeting 1.0 examples/greeting.recipe $(sha256sum examples/greeting.recipe | cut -d" " -f1)" >> try.conf
root@confos:/data/confos# echo "package broken 1.0 mine/broken.recipe $(sha256sum mine/broken.recipe | cut -d" " -f1)" >> try.conf
root@confos:/data/confos# ls /system/packages | wc -l
63
root@confos:/data/confos# confos apply try.conf; echo "exit $?"
APPLYING e2b478d338fe645ed5987c7d6aff65d1bdf321725830723b77bd4cdd8943d47e
building greeting 1.0 from /data/confos/work/recipes/greeting/greeting.recipe
building broken 1.0 from /data/confos/work/recipes/broken/broken.recipe
confos: the build log broken-1.0.log is kept as /data/confos/logs/broken-1.0.log
confos: the build log greeting-1.0.log is kept as /data/confos/logs/greeting-1.0.log
removing /system/packages/broken-1.0.log (no line of the declaration in force brings it)
removing /system/packages/greeting-1.0.confpkg (no line of the declaration in force brings it)
removing /system/packages/greeting-1.0.log (no line of the declaration in force brings it)
confos: the application failed; 3 files it left on /system removed
confos: package broken 1.0: build failed
confpkg: broken: build failed, see /system/packages/broken-1.0.log

exit 1
root@confos:/data/confos# ls /system/packages | wc -l; confos status
63
APPLIED b393a2999dcb4d3d8546eea483855c5604ed35258baa55f5d6c9c50dd717cdd9
root@confos:/data/confos# ls /data/confos/logs; tail -2 /data/confos/logs/broken-1.0.log
broken-1.0.log
greeting-1.0.log
+ false
confpkg: FAILED with status 1 after 0 s
root@confos:/data/confos# rm try.conf
```

The store holds the 63 packages it held before; the build logs of the failed application are kept in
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

The example in this chapter was performed on 0.81 and goes from 0.81 to 0.81.1 and back. On 0.82 the commands are
the same with the numbers of its update states, 0.82.1 (tzdata 2026f) and 0.82.2 (iana-etc 20261119); that cycle,
0.82 to 0.82.1 to 0.82.2 and back to 0.82, was observed in the checks of release 0.82. 0.81.1 is not a release for use: it is an update
state made for the checks of ConfOS, a tag in the ConfOS repository that changes one thing, tzdata 2026c to 2026f,
and with it the packages base-files and confos, which carry the release number.

## 6.2 Bringing the tree

On another computer with a copy of the ConfOS repository, make the tree of the new release in an empty folder,
compute its checksum, and send it to the computer with the new sources it names:

```
$ mkdir ../rel-0.81.1 && git archive 0.81.1 | tar -x -C ../rel-0.81.1
$ cd ..
$ python3 -I rel-0.81.1/tools/confpkg treesum rel-0.81.1
b35fd31114c42732ebab1480fae816acebaa44f8226f2febf74f9ca24adc59ce  rel-0.81.1
$ sha256sum tzdata2026f.tar.gz
01b4a91cec5167ed48c11e8ab78f2048cead78ce94b0cafcad0ae8c5a3044d3d  tzdata2026f.tar.gz
$ tar -c rel-0.81.1 tzdata2026f.tar.gz | ssh root@HOST 'tar -x --no-same-owner -C /data/confos'
```

(The SSH server of ConfOS has no SFTP, so files travel through `tar`; `--no-same-owner` makes root the owner, so
that root may remove them later.) Which lines change is shown by the difference of the two base declarations,
`git diff 0.81 0.81.1 -- declarations/base.conf`:

```
-base 0.81
+base 0.81.1
-package base-files 0.81
+package base-files 0.81.1
-package tzdata 2026c
+package tzdata 2026f
-package confos 0.81
+package confos 0.81.1
```

## 6.3 Applying the update

Before:

```
root@workbench:~# grep VERSION_ID /etc/os-release
VERSION_ID=0.81
root@workbench:~# grep -h "^version" /usr/lib/confpkg/tzdata.passport /usr/lib/confpkg/confos.passport
version 2026c
version 0.81
```

The four lines, with the tree named on the `base` line by its folder and checksum:

```
root@workbench:/data/confos# sed -i -e 's/^base 0.81$/base 0.81.1 rel-0.81.1 b35fd31114c42732ebab1480fae816acebaa44f8226f2febf74f9ca24adc59ce/' -e 's/^package base-files 0.81$/package base-files 0.81.1/' -e 's/^package tzdata 2026c$/package tzdata 2026f/' -e 's/^package confos 0.81$/package confos 0.81.1/' base.conf
root@workbench:/data/confos# grep -E '^base|^package (base-files|tzdata|confos) ' base.conf
base 0.81.1 rel-0.81.1 b35fd31114c42732ebab1480fae816acebaa44f8226f2febf74f9ca24adc59ce
package base-files 0.81.1
package tzdata 2026f
package confos 0.81.1
root@workbench:/data/confos# confos check
OK aae7603f42f94d84852761396bc6fcd4879f9354766ea027391ff31daba02c6d 84 lines
root@workbench:/data/confos# confos apply
APPLYING aae7603f42f94d84852761396bc6fcd4879f9354766ea027391ff31daba02c6d
building base-files 0.81.1 from /data/confos/work/recipes/base-files/base-files.recipe
building tzdata 2026f from /data/confos/work/recipes/tzdata/tzdata.recipe
building confos 0.81.1 from /data/confos/work/recipes/confos/confos.recipe
SELECTED aae7603f42f94d84852761396bc6fcd4879f9354766ea027391ff31daba02c6d; restarting; after the restart `confos status` prints APPLIED aae7603f42f94d84852761396bc6fcd4879f9354766ea027391ff31daba02c6d
```

The application took 36 seconds. After it:

```
root@workbench:~# confos status
APPLIED aae7603f42f94d84852761396bc6fcd4879f9354766ea027391ff31daba02c6d
root@workbench:~# grep VERSION_ID /etc/os-release
VERSION_ID=0.81.1
root@workbench:~# grep -h "^version\|^source" /usr/lib/confpkg/tzdata.passport
version 2026f
source tzdata2026f.tar.gz sha256 01b4a91cec5167ed48c11e8ab78f2048cead78ce94b0cafcad0ae8c5a3044d3d
root@workbench:~# ls /system/trees
0.81.1
root@workbench:~# nano --version | head -1
 GNU nano, version 9.3
root@workbench:~# hostname
workbench
```

Your own lines (here nano, the account, the settings) stay as they were. The serial console printed
`CONFOS BOOT DONE 0.81.1`, and the new generation removed what the old release had brought:

```
removing /system/sources/tzdata2026c.tar.gz (no line of the declaration in force brings it)
removing /system/tree (no line of the declaration in force brings it)
```

The tree of 0.81.1 is now kept on the computer, so a later declaration may write `base 0.81.1` without the folder.

## 6.4 Going back

The computer keeps only the release in force. To go back, bring the tree of the earlier release and the sources that
it names and the release in force does not, and write its lines again:

```
$ mkdir rel-0.81 && (cd confos && git archive 0.81 | tar -x -C ../rel-0.81)
$ python3 -I rel-0.81/tools/confpkg treesum rel-0.81
720b6b16354fb5be1fc735d8f2852e43c99067c4889495c49230bc41b0f38a8f  rel-0.81
$ tar -c rel-0.81 tzdata2026c.tar.gz | ssh root@HOST 'rm -rf /data/confos/rel-0.81.1 /data/confos/tzdata2026f.tar.gz; tar -x --no-same-owner -C /data/confos'
root@workbench:/data/confos# sed -i -e 's/^base 0.81.1 .*/base 0.81 rel-0.81 720b6b16354fb5be1fc735d8f2852e43c99067c4889495c49230bc41b0f38a8f/' -e 's/^package base-files 0.81.1$/package base-files 0.81/' -e 's/^package tzdata 2026f$/package tzdata 2026c/' -e 's/^package confos 0.81.1$/package confos 0.81/' base.conf
root@workbench:/data/confos# confos check
OK a25d4b0e8611aa11ede09956b6fe69bd37c88861c4c0f774252a1ae4883c6d9a 84 lines
root@workbench:/data/confos# confos apply
APPLYING a25d4b0e8611aa11ede09956b6fe69bd37c88861c4c0f774252a1ae4883c6d9a
building base-files 0.81 from /data/confos/work/recipes/base-files/base-files.recipe
building tzdata 2026c from /data/confos/work/recipes/tzdata/tzdata.recipe
building confos 0.81 from /data/confos/work/recipes/confos/confos.recipe
SELECTED a25d4b0e8611aa11ede09956b6fe69bd37c88861c4c0f774252a1ae4883c6d9a; restarting; after the restart `confos status` prints APPLIED a25d4b0e8611aa11ede09956b6fe69bd37c88861c4c0f774252a1ae4883c6d9a
root@workbench:~# confos status
APPLIED a25d4b0e8611aa11ede09956b6fe69bd37c88861c4c0f774252a1ae4883c6d9a
root@workbench:~# grep VERSION_ID /etc/os-release
VERSION_ID=0.81
root@workbench:~# grep -h "^version" /usr/lib/confpkg/tzdata.passport
version 2026c
root@workbench:~# ls /system/trees
0.81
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

### The line

```
root@workbench:/data/confos# nano --version; echo "exit $?"
bash: line 5: nano: command not found
exit 127
root@workbench:/data/confos# echo "package nano 9.3 programs/nano/nano.recipe $(sha256sum programs/nano/nano.recipe | cut -d" " -f1)" >> declaration.conf
root@workbench:/data/confos# tail -1 declaration.conf
package nano 9.3 programs/nano/nano.recipe 5c25381ddf0467821e25d6e613fd498356740f3a5c7cc2954789a3064982d90f
root@workbench:/data/confos# confos check
OK 8fac468c6c923d93f24e792eda8d157b8fda6e7282b2adb72e7403d12e67827d 78 lines
root@workbench:/data/confos# confos apply
APPLYING 8fac468c6c923d93f24e792eda8d157b8fda6e7282b2adb72e7403d12e67827d
building nano 9.3 from /data/confos/work/recipes/nano/nano.recipe
SELECTED 8fac468c6c923d93f24e792eda8d157b8fda6e7282b2adb72e7403d12e67827d; restarting; after the restart `confos status` prints APPLIED 8fac468c6c923d93f24e792eda8d157b8fda6e7282b2adb72e7403d12e67827d
```

The application, with the build, took 48 seconds.

### Contents

```
sam@workbench:~$ nano --version
 GNU nano, version 9.3
 (C) 2026 the Free Software Foundation and various contributors
 Compiled options: --enable-utf8
sam@workbench:~$ grep '^file' /usr/lib/confpkg/nano.passport | awk '{print $2}'
usr/bin/nano
usr/share/nano/asm.nanorc
usr/share/nano/autoconf.nanorc
...                                  (44 files of syntax colouring in all)
usr/share/nano/yaml.nanorc
```

### Using it

`nano notes.txt` opens the file; you type the text; Ctrl+O writes it (nano asks for the name, Enter confirms) and
Ctrl+X leaves. Typed in that way as `sam`, nano wrote `[ Wrote 1 line ]` at the bottom of the screen, and:

```
sam@workbench:~$ cat notes.txt; ls -l notes.txt
A note written in nano.
-rw-r--r-- 1 sam sam 24 Nov 29 01:55 notes.txt
```

A text file is data: you may write anything into it. Running it is another matter, also from inside nano. nano can
run a command and insert its output (Ctrl+T, "Execute"). A command you type there is your own action, like a command
at the prompt; but a saved script that it names is checked as everywhere else. With `bash hello.sh 2>&1; echo "exit
$?"` typed after Ctrl+T in a new file `run.txt`, written and closed:

```
sam@workbench:~$ cat run.txt
ConfOS: refused: this file is not recorded in the declaration (saved code input)
bash: hello.sh: Permission denied
exit 126
```

nano reads settings of its own from `~/.nanorc`, where a person may name programs for spelling, checking or
formatting. Those programs are files of the image, and whatever they are asked to run is checked in the same way.

## 7.2 Wi-Fi

The order of the steps, all of them performed in section 3.6 on ConfOS 0.82:

1. A kernel of your own with the driver and the firmware of your chip (`package linux 7.1.8 kernel/linux.recipe
   SHA256`), applied together with the lines of libnl and dhcpcd and, if your network gives addresses by DHCP,
   `network IFACE dhcp`. After the restart the interface of the chip is there (`ip -br link`).
2. The line of wpa_supplicant, the `wifi` line of the interface with its saved networks, and the `network` line of
   the interface (`network wlan0 dhcp` on a real network), applied after the restart, because wpa_supplicant needs
   libnl installed.
3. After that restart the computer joins the network by itself at every start: `confos services` shows the programs
   with the state `line`, and their output is in `/run/confos-net/`.

The radio of a real computer was not tried: a virtual machine has none, and the example used two simulated radios.

## 7.3 Graphics

ConfOS boots into a terminal; it has no desktop. What 0.81 has on the screen (0.82 has the same) was observed in the virtual machine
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
[    0.027691] printk: legacy console [tty0] enabled
[    0.027875] printk: legacy console [ttyS0] enabled
[    0.519098] ACPI: bus type drm_connector registered
[    0.571445] [drm] Initialized simpledrm 1.0.0 for simple-framebuffer.0 on minor 0
[    0.576791] simple-framebuffer simple-framebuffer.0: [drm] fb0: simpledrmdrmfb frame buffer device
root@workbench:~# cat /sys/class/drm/card0-Unknown-1/modes
1280x800
root@workbench:~# ls -l /dev/dri/card0
crw------- 1 root root 226, 0 Nov 29 01:55 /dev/dri/card0
root@workbench:~# ls /dev/fb* 2>&1
ls: cannot access '/dev/fb*': No such file or directory
root@workbench:~# ps -eo pid,args | grep [g]etty
  194 /usr/sbin/agetty -L 115200,38400,9600 ttyS0 vt100
  195 /usr/sbin/agetty -L 115200,38400,9600 tty1 linux
```

What it can do: the kernel draws its text console on the screen, through the frame buffer that the firmware set up
(`simpledrm`, 1280x800 here); the Intel graphics driver (`i915`) is built in for real computers; and the console
offers a login on the first terminal. The last lines of that screen, read from the kernel's copy of it:

```
root@workbench:~# fold -w 160 /dev/vcs1 | grep -v "^ *$" | tail -3
[    2.126706] audit: type=1400 audit(1795913708.627:6): apparmor="DENIED" operation="capable" class="cap" profile="confos-session" pid=194 comm="agetty" capabi
lity=21  capname="sys_admin"
workbench login: [    2.209470] clocksource: Watchdog remote CPU 3 read timed out
```

What it cannot do: there is no frame buffer device file (`/dev/fb0`), the graphics device `/dev/dri/card0` is open
only to root, and there are no graphics libraries and no display server:

```
root@workbench:~# command -v Xorg X weston sway fbi fbset; echo "exit $?"
exit 1
root@workbench:~# ls /usr/lib | grep -iE "^lib(drm|gbm|EGL|GL|wayland|X11)" ; echo "exit $?"
exit 1
```

A graphical program would need recipes of your own for all of that (libdrm, Mesa, a display server and their
libraries), and access to the device for the account that runs it. None of this was tried on 0.81 or 0.82, and this book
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
    and engines is refused (section 3.6).

`service NAME enabled|disabled /PATH/PROGRAM [ARG...]`
:   A program started at boot and started again when it ends, as root, confined like a session; output in
    `/var/log/confos/NAME.log`. One that does not stay up is reported (`CONFOS SERVICE FAILED NAME`) and does not
    stop the boot (section 3.8).

`rule NAME 'add rule inet confos input ...'`
:   One statement of nftables for the input chain of the table `inet confos`, without `;`, braces or includes.

`open PATH`
:   The folder where your own scripts and compiled programs run.

A declaration must name at least the packages base-files, glibc, bash, linux, confos-boot, confos and confpkg.

The declaration of the machine of this book at the end of chapter 7, its main file:

```
root@workbench:/data/confos# cat declaration.conf
# The base declaration plus three opened folders: the checks of the Law (scripts/law-tests.sh)
# and the system building its own packages under the Law (REBUILD-LAW.tsv).
include base.conf
open /home/tester/work
open /root/work
open /home/tester/build
account sam auto auto users /bin/bash /home/sam
package nano 9.3 programs/nano/nano.recipe 5c25381ddf0467821e25d6e613fd498356740f3a5c7cc2954789a3064982d90f
file /usr/local/bin/hello.sh 0755 dbde3e1b7684010c46773fcb3da123a7fb62922adb2a128d0f5d733943551034 mine/hello.sh
compile /usr/local/bin/prog 0755 59f753952cdfcda14b8f15e852907c08fc6aa1d6fb53d36abd98983269a8d9ef mine/prog.c -O2 -Wall
group staff 2000
password sam $6$examplesalt$7gi4onMIkp1RSHsSDRwvdfgl70cP0ONFues2N36d6PxhsRNzlTEEdxn0JRmmsFGt5j9Cd1nArp9Ervb6AxX/I1
service ticker enabled /usr/bin/sleep infinity
rule no-telnet 'add rule inet confos input tcp dport 23 drop'
root@workbench:~# confos show | grep -v '^#' | awk 'NF {print $1}' | sort | uniq -c
      2 account
      3 authorized-key
      1 base
      1 compile
      2 file
      1 group
      2 include
      1 network
      3 open
     64 package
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

Performed on a copy of the declaration, `try.conf`:

```
root@workbench:/data/confos# echo "setting sysctl:net.ipv4.ip_forward 0" >> try.conf; confos check try.conf
OK 9414d2aecd03b4c90f0a62f5ecd125c8f47608ffa88c0a4feffd806a6723cf16 85 lines
root@workbench:/data/confos# echo "account sam 1002 1002 - /bin/bash /home/sam" >> try.conf; confos check try.conf; echo "exit $?"
confos: try.conf:16: duplicate line for account sam
exit 1
root@workbench:/data/confos# sed -i '$d' try.conf; echo 'install nano' >> try.conf; confos check try.conf; echo "exit $?"
confos: try.conf:16: unknown line kind or wrong number of fields: install nano
exit 1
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
| `source` | a file and its SHA-256, one line per file; the file lies beside the recipe (or beside the declaration) |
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
