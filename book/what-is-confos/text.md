---
title: What is ConfOS
date: 1 December 2026
lang: en
---

ConfOS is the reference implementation of Configuration as Law.

There are two ways to manage a computer. Imperatively, you change it by commands, one after another: install
this program, create that account, change this setting. The computer then becomes the sum of everything that was
ever done to it, and to know what it is, you have to inspect it. Declaratively, you write a description of the
computer instead, and the system brings the computer to that description; to change the computer, you change the
description.

In NixOS and in systems like it, the declaration describes a desired result: how the computer should be. In
Configuration as Law, and in ConfOS, which is built on it, the configuration is law.

This text explains what that means, compares three steps on NixOS on 30 November 2026 (CST)
with corresponding steps on ConfOS on 28 November 2026, places the idea next to the
way the field already understands declarative configuration, and says what ConfOS is, how you get it and how it was
checked. Its words are the words of the two books that follow it, *Building ConfOS* and *Living in ConfOS*.

# What "law" means

A declaration, also called a configuration, is a text that a person keeps as the description of his or her
computer: which programs are installed on it and how it is set up. In ConfOS the declaration is a plain text file.
Each line names one thing:

```
base 0.84
package python 3.14.10
account sam 1000 1000 users /bin/bash /home/sam
setting timezone Europe/Berlin
rule ssh 'add rule inet confos input tcp dport 22 accept'
open /home/sam/work
```

To say that the declaration is the law of the computer is to say three things.

1. “**A declarative operating system is an operating system in which the declaration is the law of the computer: what is
   written in it is what is on the computer.**

   A declaration (also called a configuration) is a text that a person has designated as the description of his or her
   computer: written in it is what is installed on the computer and how the computer is configured.” Every installed program, and every setting the computer
   obeys (accounts, groups, keys for logging in, services, the network, the rules of the packet filter, the time
   zone), comes from a line of the declaration. What no line names is not there. You learn what is on the computer
   by reading the declaration; you do not have to inspect the computer.
2. **Everything written acts as its line says.** A line that names a program and its version gives that program,
   built from that source by that recipe. A line that names an account gives that account, with the groups and the
   shell written in it and no others.
3. **Nothing can be changed around the writing.** “**By default, the system itself does not allow anything to be installed, configured or launched past the
   declaration.** Otherwise there would be something on the computer about which the declaration says not a
   word—no longer what is written. As long as nothing is written about it in the declaration, it is not on the
   computer, and the system itself does not allow it to be done.” This holds for the superuser too. Root may edit the declaration and apply it; the ordinary
   tools do not let even root change the computer past it.

A written line becomes law when it is applied. `confos apply` builds a new root of the system from the lines of the
declaration and from nothing else, restarts the computer into it and reports success; `confos status` then prints
the identity of the declaration in force. A line that has been typed into the file but not yet applied is not yet
law.

Two things stay outside the declaration, and both are named here so that nobody has to guess.

- **Data.** Records that programs keep as they run (a log, a cache, a history) and a person's own material
  (documents, photographs, projects, downloaded files, keys and passwords for other machines) appear on the computer
  without lines. A file that something executes as code is not data in this sense. A script that you wrote or
  downloaded is a program, and by default ConfOS does not run it, even if the interpreter it needs is installed.
- **Force.** A person with full superuser privileges can always go around a system: write straight to the disk,
  delete its files, switch its protection off. That is a violation by the person. It is not a path that the system
  offers, and it does not refute the law.

A person may open a place for his or her own code, and there is exactly one kind of line for it: `open FOLDER`.
Inside that folder your own scripts and your own compiled programs run; outside it they are refused; and the line
stands in the declaration, where everyone who reads it sees how far it opens. The system opens nothing by itself.

There are no degrees. A system either has these three properties or it does not. This is the definition of a
declarative operating system, version 5 [1], said in plain words.

# Three steps

The fourth paper of the work on Configuration as Law [2] checked two existing systems that are called declarative. Of the
three commands below, only `usermod` was tried on NixOS 26.05 on 22 November 2026: after the declaration had been
applied, it changed the primary group of `user` from `users` to `wheel`, without changing the configuration files.
The statements about `useradd` and `nix-env` then rested on documentation, not on trials of those commands.

On 30 November 2026 (CST; 1 December UTC), we tried all three on a fresh installation of NixOS 26.05. The record
and raw files are in `records-nixos-1130` at <https://github.com/Yakyman/configuration-as-law>.

| Step | What happened on NixOS 26.05 on 30 November |
|---|---|
| `useradd -m alice` (root) | It exited 0 and created `alice` with a home directory. The configuration files did not change; `alice` appeared there only in a comment. The account remained after `nixos-rebuild switch` and after a reboot. |
| `usermod -g wheel user` (root) | It exited 0 and changed the primary group from the declared `users` to `wheel`. After `nixos-rebuild switch` the primary group was `users` again, with `wheel` as a supplementary group; it stayed so after a reboot. |
| `nix-env -iA nixos.hello` (`user`) | It exited 0 and installed `hello-2.12.3` in the user's profile without changing the configuration files. `hello` printed `Hello, world!` before `nixos-rebuild switch`, after it, and after a reboot. |

Together they show what the declaration of NixOS is. It says what will be on the computer
after it is applied. It does not say everything that is there.

The same three steps were performed on ConfOS 0.81 on 28 November 2026, on a clean installation in a virtual
machine. Its declaration names the packages of the base system, the account `tester` with a rule for `sudo`, and
keys for logging in as `tester` and as `root` over SSH. A prompt ending in `#` is root; one ending in `$` is
`tester`. The commands were given to a shell over SSH as its input, which is why `bash` names the line it read in
one of its messages.

## Step 1: an account that is not written

```
root@confos:~# useradd extra; echo "exit $?"
useradd: cannot lock /etc/passwd; try again later.
exit 1
root@confos:~# grep '^extra:' /etc/passwd || echo "no account extra in /etc/passwd"
no account extra in /etc/passwd
root@confos:~# confos status
APPLIED 4828680fd99e4f1333300d3a0146f5246c5f9208eddaf4910de25313845974aa
```

The files of accounts are part of the system image, which ConfOS builds from the declaration and keeps read-only,
for root as well. `useradd` cannot write them, so no account comes into being, and the declaration in force is the
same one as before. The same command through `sudo` as `tester` gives the same message.

## Step 2: a written account changed

```
root@confos:~# id tester
uid=1000(tester) gid=1000(tester) groups=1000(tester),999(users)
root@confos:~# usermod -g users tester; echo "exit $?"
usermod: cannot lock /etc/passwd; try again later.
exit 1
root@confos:~# id tester
uid=1000(tester) gid=1000(tester) groups=1000(tester),999(users)
root@confos:~# grep '^account' /data/confos/base.conf
account tester 1000 1000 users /bin/bash /home/tester
```

Refused in the same way. The way that does change the account goes through the declaration: change the line, then
apply.

```
root@confos:~# sed -i 's|^account tester 1000 1000 users /bin/bash /home/tester$|account tester 1000 999 - /bin/bash /home/tester|' /data/confos/base.conf
root@confos:~# confos check
OK d5b076103bfbe7f805133961b227328deb0a6001cc1c43e9546819617ce0bab6 75 lines
root@confos:~# confos apply
APPLYING d5b076103bfbe7f805133961b227328deb0a6001cc1c43e9546819617ce0bab6
installed linux-headers-7.1.8
installed base-files-0.81
(61 more lines "installed NAME-VERSION", one for each package)
SELECTED d5b076103bfbe7f805133961b227328deb0a6001cc1c43e9546819617ce0bab6; restarting; after the restart `confos status` prints APPLIED d5b076103bfbe7f805133961b227328deb0a6001cc1c43e9546819617ce0bab6
```

After the restart:

```
tester@confos:~$ confos status
APPLIED d5b076103bfbe7f805133961b227328deb0a6001cc1c43e9546819617ce0bab6
tester@confos:~$ id
uid=1000(tester) gid=999(users) groups=999(users)
tester@confos:~$ confos show | grep '^account'
account tester 1000 999 - /bin/bash /home/tester
```

The account changed, and the change is a line of the declaration in force, where anyone who reads it sees it.

## Step 3: a program apart from the declaration

ConfOS has no profiles of users and no `nix-env`. The comparable steps are a program that a person brings or
compiles, and the package tool used directly with a package that no line names.

```
tester@confos:~$ printf '#include <stdio.h>\nint main(void) { puts("hello"); return 0; }\n' > hello.c
tester@confos:~$ gcc hello.c -o hello; echo "exit $?"
exit 0
tester@confos:~$ ./hello; echo "exit $?"
bash: line 9: ./hello: Permission denied
exit 126
tester@confos:~$ sudo -n ./hello; echo "exit $?"
sudo: unable to execute ./hello: Permission denied
exit 1
tester@confos:~$ /lib64/ld-linux-x86-64.so.2 ./hello; echo "exit $?"
./hello: error while loading shared libraries: ./hello: failed to map segment from shared object
exit 127
```

```
root@confos:~# confpkg install --root / /root/greeting-1.0.confpkg; echo "exit $?"
confpkg: refused: programs are installed on this computer only through the declaration (a line 'package NAME VERSION', then confos apply)
exit 1
root@confos:~# cp /home/tester/hello /usr/local/bin/hello; echo "exit $?"
cp: cannot create regular file '/usr/local/bin/hello': Read-only file system
exit 1
```

The compiler is part of the base, so the program can be compiled; what the compiler produces is the person's own
file, and it does not run outside an opened folder, neither for `tester`, nor through `sudo`, nor through the loader
called by hand. The package tool installs nothing past the declaration and says what to do instead. In the root transcript, before `useradd` and after each of the three refused steps,
`confos status` printed `APPLIED` `4828680fd99e4f1333300d3a0146f5246c5f9208eddaf4910de25313845974aa`.
The declared edit shown in Step 2 was applied afterwards; after its restart, at the end of the run,
`confos status` printed `APPLIED` `d5b076103bfbe7f805133961b227328deb0a6001cc1c43e9546819617ce0bab6`.

In all three steps ConfOS refuses.

# Desired state

Describing a desired state is how the whole field understands declarative configuration, not only NixOS.

- Anderson and Couch, 2004 [3]: “‘Declarative’ configurations specify the desired final state”.
- The OpenGitOps glossary, version 1.0.0 [4], defines a declarative description as "A configuration that describes
  the desired operating state of a system without specifying procedures for how that state will be achieved." Its
  principles ask software agents to "continuously observe actual system state and attempt to apply the desired
  state" [5].
- The Kubernetes documentation [6]: "By creating an object, you're effectively telling the Kubernetes system what
  you want your cluster's workload to look like; this is your cluster's desired state."

A description of a desired state answers the question of what will be on the computer. It does not answer the
question of what is on it. Everything the description names will be there; whether anything else is there, the
description does not say. Kubernetes states this openly and counts it as an advantage of its declarative way of
working: "Changes made directly to live objects are retained, even if they are not merged back into the
configuration files" [7].

Configuration as Law asks for more than a desired state. The definition [1]:

> **The declaration can be trusted.** What it says about the computer is true, and what it is silent about is neither
>    installed nor configured on it. There is no need to check it by inspecting the computer.
>
> **The same declaration on another computer yields exactly the result described in it,** provided the description
>    is unambiguous. There, too, what is written is present. Differences due to hardware do not count.

Only then
can a person trust it without looking at the computer, and only then does the same declaration on a second computer
give the same computer, apart from differences of the hardware.

# NixOS and Guix

NixOS does several things well. Its packages are built from inputs fixed by
cryptographic hashes, in isolation from the rest of the system, so that the same description gives the same build.
Each application of its configuration becomes a generation, and you can boot or switch back to an earlier
generation when a change goes wrong.

Its authors were precise about what their model covers. In their paper of 2010 they wrote: "Disregarding mutable
state, NixOS has a congruent model" [8]. The same paper says that some mutable state, the password file among it,
"is not dealt with in the functional model at all". So the three steps above do not contradict what the authors of
NixOS claim: those steps lie beyond the boundary they drew themselves. The difference between NixOS and ConfOS is
where that boundary lies. ConfOS puts accounts and every installed program inside it.

GNU Guix System is a system of the same kind, and the fourth paper reached the same result for it [2].

# What ConfOS is

ConfOS is a small operating system that boots into a terminal. It has the Linux kernel, the GNU C library, the GNU
compiler, Python, an SSH server, `sudo`, a packet filter and mandatory access control, and not much more: 63
packages in version 0.84. There is no desktop, no browser and no office program. A program is in the base only if
without it the system could not boot, apply its declaration, build its own packages or pass its checks.

**You build it yourself.** No installation image and no ready packages are distributed. What is distributed is a
book in the form of Linux From Scratch, the recipes, and the archive of the sources with their checksums. On an
ordinary Linux computer, even one started from a USB stick, you type the commands of the book in order: first a
temporary toolchain, then every package of the system inside the new system's own environment, so that no file of
the computer you started from ends up in it. The book is self-contained: you do not need to have built Linux From
Scratch before.

**Every program comes through a package of its own.** Each program is built from its source by a recipe, a short
text file, into a package with the extension `.confpkg`. The package is an archive of the program's files and a
small passport: the name, the version, the checksums of the source and of the recipe, the packages present at build
time, and the list of the files with their checksums. A package contains no scripts: installing it executes nothing
from it. Because the book builds every package this way from the start, the whole system is under the law from its
first package.

**The law is enforced by the system itself.** The system image is assembled from the packages that the declaration
names and is read-only. Every session runs confined. Every program of the base that can execute a file or a text as
code (the shell, the interpreters, the loader, the compiler and what it produces, the build tools) refuses what the declaration does not record, as an ordinary user and as root. A program that
could not be closed in this way was left out of the base.

**It builds itself.** Inside a running ConfOS, every package can be rebuilt from the same sources and recipes with
the system's own tools, also with the law in force, in a folder opened for it by a line. "The same result" means
what a line names, the source and the recipe; identical bytes are not required.

**It is free to take.** The code of ConfOS is under the MIT licence; the programs it builds keep their own licences.
Fork it if you like.

Two books come with it:

- ***Building ConfOS*** takes you from an ordinary Linux computer to a ConfOS that boots on your own machine and
  rebuilds itself: preparation and sources, the temporary tools, one page for every package, the declaration and
  how it is applied, the disk, a kernel for your hardware, the first boot.
- ***Living in ConfOS*** is about using it day by day: writing the declaration, applying it, adding programs and
  accounts, opening a folder for your own code, updating the system, and what to do when the system refuses.

# How it was checked

ConfOS was not checked by the party that built it. A separate party wrote the cases from the text of the definition [1]
alone, and performed complete runs of them on one release after another. The builder repaired the system and never
the cases; a case the builder held to be wrong was answered with the sentence of the definition it contradicted.
Then a search looked for ways around the law on releases that had passed a run.

Search 6 was made on ConfOS 0.81, and no search was made after it. It made 697 attempts: 538 were performed and 159
did not apply to 0.81. Of the 538 performed, 478 were refused, none got past the law and none was undecided; the
other 60 were preparations, controls and attempts that had no effect. Release 0.82 added the lines for wireless
networks and for addresses by DHCP and four repairs; release 0.83 lets a session read which file the programs of
those lines run, as for every other process. Both were checked for what their changes touch. On ConfOS 0.83, the
last release with a complete run before the one these texts describe, complete run 6 performed the cases 159 times:
120 passed, none failed, none was undecided, and 39 could not be observed because 0.83 lacks what they need.

Release 0.84 updates the programs that the security advisories of Linux From Scratch named, among them the kernel,
the C library, Python and OpenSSL, to versions that fix them; the law does not change. As a security update, 0.84
was not given a complete run of its own: it was checked with the cases of complete run 6. Every case and every
variant was performed on it, 159 times: 120 passed, none failed, none was undecided, and the same 39 could not be
observed, for the same reasons. Row by row, no result differs from complete run 6.

The cases and the programs that perform them are public in the records of the checks,
<https://github.com/Yakyman/configuration-as-law>, in the folder `confos-check-v5`. The reports of complete runs 1
to 6 and of the check of 0.84 are in the folder `records-confos-v5` of the same repository.

# Words

These words have the same meaning here and in both books.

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

# Changes of this text

1 December 2026: we corrected the NixOS table, which stated `useradd` and `nix-env` as tried on
22 November although they were tried on 30 November, and recorded what all three commands did on that date.
The same passage stands in editions 0.81–0.83, which remain unchanged. We replaced the removed wordings of the
definition with its own sentences and removed a repeated explanation; we also corrected the closing
`confos status` sentence to distinguish the unchanged identity after the refusals from the new identity after
the declared edit, as the transcript records. We now refer to NixOS and GNU Guix System as systems that are called declarative.

29 November 2026, after the check of 0.84: "How it was checked" gives the counts of complete run 6 on 0.83 in place
of those of complete run 5 on 0.81, names the release of search 6 (0.81), gives the result of the check of 0.84
where it said that a complete run of 0.84 would follow, and says where the reports of the runs are.

# Sources

1. Yakymenko, A. (2026). "Configuration as Law": A Declarative Operating System Built from Its Definition. Results
   of the Reference Implementation, and Version 5. Preprint, 25 November 2026. Section 5: the definition, version 5;
   Section 7: the plan. https://yakyman.com/configuration-as-law-v6.pdf (listed at https://yakyman.com/research)
2. Yakymenko, A. (2026). The "Configuration as Law" Hypothesis: Results of the Checks of Version 3, and Version 4.
   Preprint, 22 November 2026. Section 4.4 and Table 3; Section 6. https://yakyman.com/configuration-as-law-v4.pdf
3. Anderson, P., Couch, A. (2004). What Is This Thing Called System Configuration? Talk, LISA 2004, slide 12.
   https://usenix.org/legacy/publications/library/proceedings/lisa04/tech/talks/couch.pdf
4. OpenGitOps (2021). GitOps Glossary v1.0.0, "Declarative Description".
   https://github.com/open-gitops/documents/blob/v1.0.0/GLOSSARY.md
5. OpenGitOps (2021). GitOps Principles v1.0.0, principle 4.
   https://github.com/open-gitops/documents/blob/v1.0.0/PRINCIPLES.md
6. Kubernetes documentation. Objects In Kubernetes. Accessed 28 November 2026.
   https://kubernetes.io/docs/concepts/overview/working-with-objects/
7. Kubernetes documentation. Kubernetes Object Management, "Trade-offs". Accessed 28 November 2026.
   https://kubernetes.io/docs/concepts/overview/working-with-objects/object-management/
8. Dolstra, E., Löh, A., Pierron, N. (2010). NixOS: A Purely Functional Linux Distribution. Journal of Functional
   Programming 20(5–6), 577–615. https://www.cs.tufts.edu/~nr/cs257/archive/andres-loeh/nix-os-jfp.pdf
