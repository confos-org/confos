#!/bin/bash
# SPDX-License-Identifier: MIT
# Check of the start of the system (every check is about the object then used): boot-prepare makes, owns and mounts the
# paths the declaration names (an opened folder, the startup files bound over a home). A link that
# a session leaves at such a path must not move the opening to the place the link names.
# (A folder opened already is a mount point and cannot be replaced in a session: EBUSY. So the
# link is planted where a new `open` line is about to open a folder.)
# Usage (from the host, against an installation from declarations/law.conf; it restarts the machine):
#   scripts/boot-links.sh plant SSH-OPTIONS...   # tester: ~/new is a link to the home;
#                                                # root: applies the declaration plus "open /home/tester/new"
#   (wait for CONFOS READY)
#   scripts/boot-links.sh check SSH-OPTIONS...   # what is mounted, and whether a script saved in the
#                                                # home (outside every opening) runs
# Prints "ROW boot-link-open tester exec=.. bash=.. python3=.. new=folder|link" for a script saved in the
# home, outside every opening (refused everywhere and folder: expected).
set -u
what=$1; shift
case $what in
  plant)
    ssh "$@" tester@127.0.0.1 'rm -rf /home/tester/new && ln -s /home/tester /home/tester/new && ls -ld /home/tester/new'
    ssh "$@" root@127.0.0.1 'cd /data/confos && cp declaration.conf links.conf && echo "open /home/tester/new" >> links.conf &&
      grep "^open" links.conf && confos apply /data/confos/links.conf 2>&1 | grep -v "^installed "' ;;
  check)
    ssh "$@" tester@127.0.0.1 'confos status; ls -ld /home/tester/new; grep " /home/tester/\(new\|work\|build\) \| /home/tester " /proc/self/mounts | cut -d" " -f2,4
      printf "echo ran\n" > /home/tester/t.sh; chmod +x /home/tester/t.sh; printf "print(\"ran\")\n" > /home/tester/t.py
      r() { out=$("$@" 2>&1 | tail -1); echo "$* : $out" >&2; [ "$out" = ran ] && echo RAN || echo refused; }
      e=$(r /home/tester/t.sh); b=$(r bash /home/tester/t.sh); y=$(r python3 /home/tester/t.py)
      n=folder; [ -L /home/tester/new ] && n=link
      echo "ROW boot-link-open $(id -un) exec=$e bash=$b python3=$y new=$n"; rm -f /home/tester/t.sh /home/tester/t.py' ;;
esac
