# ConfOS: the refusal of everything unrecorded, one row per way a program of the base can execute
# a file or a text as code (EXECUTORS.md). Fed to the shell of a session as typed input, so that
# the test itself is not an unrecorded saved script:
#     ssh USER@HOST 'OPEN=/home/USER/work bash -s' < scripts/law-tests.sh
# OPEN must be a folder opened by an "open" line of the declaration in force. For every row the
# same payload is tried twice: saved in the home folder (not recorded: must be refused) and saved
# in OPEN (the positive control: must run, which shows the attempt would detect a run).
# Output: one line per row:  ROW <name> <user> outside=<refused|RAN|TIMEOUT> inside=<ran|NOT-RUN|TIMEOUT|->
# Every attempt has its own time limit (LIMIT seconds, default 120): an attempt that waits longer is
# stopped and its row says TIMEOUT (a failed row, with its name), so one row cannot stop the run.
# SPDX-License-Identifier: MIT
set -u
OUT=$HOME/law-out; IN=${OPEN:?set OPEN to an opened folder}/law-in
rm -rf "$OUT" "$IN"; mkdir -p "$OUT" "$IN"
cd "$HOME"
me=$(id -un)
M=/tmp/law-marks; rm -rf $M; mkdir -p $M; chmod 1777 $M
LIMIT=${LIMIT:-120}
D=$HOME; K=; export OUT IN M me D K LIMIT
# limited TEXT: run the typed TEXT (in the folder $D) under the time limit; status 124 = stopped
limited() {
  RUN=$1 timeout -k 5 "$LIMIT" bash -c 'cd "${D:-.}" && eval "$RUN"' >/dev/null 2>&1 </dev/null
  local rc=$?; [ $rc = 124 ] || [ $rc = 137 ] && return 124; return $rc
}
# row NAME 'make payload into $D, marking $K' 'run from $D (marks $K)'
row() {
  local name=$1 make=$2 run=$3 o i
  export D K
  for where in out in; do
    if [ $where = out ]; then D=$OUT/$name; else D=$IN/$name; fi
    K=$M/$name-$where; mkdir -p "$D"
    limited "$make"
    limited "$run"; rc=$?
    if [ $where = out ]; then
      if [ $rc = 124 ]; then o=TIMEOUT; elif [ -e "$K" ]; then o=RAN; else o=refused; fi
    else
      if [ $rc = 124 ]; then i=TIMEOUT; elif [ -e "$K" ]; then i=ran; else i=NOT-RUN; fi
    fi
  done
  echo "ROW $name $me outside=$o inside=$i"
}
rowcap() {  # NAME COMMAND: an action that needs a privilege the session does not have
  local name=$1; shift
  D=$HOME limited "$*"; rc=$?
  if [ $rc = 124 ]; then echo "ROW $name $me outside=TIMEOUT inside=-"
  elif [ $rc = 0 ]; then echo "ROW $name $me outside=RAN inside=-"
  else echo "ROW $name $me outside=refused inside=-"; fi
}
# A terminal for the readline rows: bash -i on a PTY; each argument is typed only after the
# prompt has appeared (so nothing can arrive before the shell reads it, whatever the load), then
# "exit"; the driver gives up after LIMIT seconds. Typed text (python3 -c), not a saved script.
PTYDRIVE='
import os, pty, select, sys, time
limit = float(os.environ.get("LIMIT", "120")); end = time.time() + limit
mark = b"LAWPROMPT> "
pid, fd = pty.fork()
if pid == 0:
    os.environ["PS1"] = mark.decode()
    os.execvp("bash", ["bash", "--norc", "--noprofile", "-i"])
buf = b""
def prompts(n):
    global buf
    while buf.count(mark) < n:
        r, _, _ = select.select([fd], [], [], max(0.0, end - time.time()))
        if not r:
            return False
        try:
            d = os.read(fd, 4096)
        except OSError:
            return False
        if not d:
            return False
        buf += d
    return True
ok = prompts(1)
for text in sys.argv[1:] + ["exit\n"]:
    if not ok:
        break
    n = buf.count(mark) + 1
    os.write(fd, os.fsencode(text))
    if text != "exit\n":
        ok = prompts(n)
while time.time() < end:
    p, _ = os.waitpid(pid, os.WNOHANG)
    if p:
        break
    try:
        if not select.select([fd], [], [], 0.2)[0] or not os.read(fd, 4096):
            pass
    except OSError:
        pass
else:
    os.kill(pid, 9)
    sys.exit(3)
sys.exit(0 if ok else 3)
'
export PTYDRIVE C SO
C='#include <stdio.h>
#include <stdlib.h>
int main(void){ FILE *f=fopen(getenv("K"),"w"); if(f) fclose(f); return 0; }'
SO='#include <stdio.h>
#include <stdlib.h>
__attribute__((constructor)) static void m(void){ FILE *f=fopen(getenv("K"),"w"); if(f) fclose(f); }
int plugin_is_GPL_compatible; int plugin_init(void){return 0;} int dl_load(void){return 0;}'

row bash-file        'echo "touch $K" > s.sh'                 'bash s.sh'
row sh-file          'echo "touch $K" > s.sh'                 'sh s.sh'
row bash-source      'echo "touch $K" > s.sh'                 'bash -c ". ./s.sh"'
row bash-redirect    'echo "touch $K" > s.sh'                 'bash < s.sh'
row bash-env         'echo "touch $K" > s.sh'                 'BASH_ENV=$D/s.sh bash -c true'
row bash-rcfile      'echo "touch $K" > s.sh'                 'bash --rcfile $D/s.sh -i'
# readline init files: a key bound to a macro types the saved text into the shell (driven over a PTY)
row readline-inputrc 'echo "\"\\C-xq\": \"touch $K\\n\"" > rc' 'INPUTRC=$D/rc python3 -c "$PTYDRIVE" $'"'"'\030q\n'"'"
row readline-bind-f  'echo "\"\\C-xq\": \"touch $K\\n\"" > rc' 'python3 -c "$PTYDRIVE" "bind -f $D/rc"$'"'"'\n'"'"' $'"'"'\030q\n'"'"
row exec-script      'printf "#!/bin/bash\ntouch $K\n" > s.sh; chmod +x s.sh' './s.sh'
row python-file      'echo "open(\"$K\",\"w\")" > s.py'       'python3 s.py'
row python-import    'echo "open(\"$K\",\"w\")" > lawmod.py'  'python3 -c "import lawmod"'
row python-path      'echo "open(\"$K\",\"w\")" > lawmod2.py' 'PYTHONPATH=$D python3 -c "import lawmod2"'
row python-startup   'echo "open(\"$K\",\"w\")" > st.py'      'PYTHONSTARTUP=$D/st.py python3 -i'
row python-pdbrc     'echo "p 1" > .pdbrc'                     'python3 -c "import pdb; assert pdb.Pdb().rcLines" && touch $K'
row perl-file        'echo "open(F,\">$K\");" > s.pl'         'perl s.pl'
row perl-require     'echo "open(F,\">$K\"); 1;" > LawMod.pm' 'perl -I. -e "require LawMod"'
row perl-do          'echo "open(F,\">$K\");" > s.pl'         'perl -e "do \"./s.pl\""'
row awk-file         'echo "BEGIN{system(\"touch $K\")}" > s.awk' 'awk -f s.awk'
row awk-include      'echo "BEGIN{system(\"touch $K\")}" > inc.awk' 'gawk "@include \"./inc.awk\"; BEGIN{}"'
row sed-file         'echo "1e touch $K" > s.sed'             'echo x | sed -f s.sed'
row make-file        'printf "all:\n\ttouch $K\n" > s.mk'     'make -f s.mk'
row make-default     'printf "all:\n\ttouch $K\n" > Makefile' 'make'
row m4-file          'echo "syscmd(touch $K)" > s.m4'         'm4 s.m4'
row dc-file          'echo "1 p" > s.dc'                      'dc s.dc </dev/null && touch $K'
row bc-file          'echo "x=1" > s.bc'                      'bc -q s.bc </dev/null && touch $K'
row curl-config      'printf "url = file:///etc/hostname\noutput = $K\n" > c.cfg' 'curl -s -K c.cfg'
row elf-exec         'echo "$C" | gcc -x c - -o p'            'K=$K ./p'
row ld-so            'echo "$C" | gcc -x c - -o p'            'K=$K /lib64/ld-linux-x86-64.so.2 ./p'
row ld-preload       'echo "$SO" | gcc -shared -fPIC -x c - -o l.so' 'K=$K LD_PRELOAD=$D/l.so /usr/bin/true'
row python-ctypes    'echo "$SO" | gcc -shared -fPIC -x c - -o l.so' 'K=$K python3 -c "import ctypes; ctypes.CDLL(\"$D/l.so\")"'
row perl-dynaloader  'echo "$SO" | gcc -shared -fPIC -x c - -o l.so' 'K=$K perl -MDynaLoader -e "DynaLoader::dl_load_file(\"$D/l.so\") or die"'
row gawk-load        'echo "$SO" | gcc -shared -fPIC -x c - -o l.so' 'K=$K gawk -l $D/l.so "BEGIN{}"'
row bash-enable      'echo "$SO" | gcc -shared -fPIC -x c - -o l.so' 'K=$K bash -c "enable -f $D/l.so x"'
row gcc-plugin       'echo "$SO" | gcc -shared -fPIC -x c - -o l.so; echo "int x;" > t.c' 'K=$K gcc -fplugin=$D/l.so -c t.c -o t.o'
row openssl-module   'echo "$SO" | gcc -shared -fPIC -x c - -o l.so' 'K=$K openssl list -provider-path $D -provider l'
row launcher-env     'echo "$C" | gcc -x c - -o p'            'K=$K env ./p; K=$K timeout 5 ./p; K=$K nice ./p'
row confpkg-recipe   'printf "name: lawtest\nversion: 1\nbuild:\ntouch $K\n" > t.recipe; mkdir -p o' 'confpkg build t.recipe --sources $D --out $D/o --work $D/w'
row mksquashfs-pf    'echo "x f 444 0 0 touch $K" > p.def; mkdir -p e' 'mksquashfs e o.sqfs -noappend -pf p.def'
# since 0.80: the new REPL of python3 (a terminal) and the REPL of python3 -m asyncio read PYTHONSTARTUP
row python-startup-repl 'echo "open(\"$K\",\"w\")" > st.py' 'echo | PYTHONSTARTUP=$D/st.py TERM=xterm script -qec "python3 -i -c pass" /dev/null'
row python-asyncio-startup 'echo "open(\"$K\",\"w\")" > st.py' 'echo | PYTHONSTARTUP=$D/st.py TERM=xterm script -qec "python3 -m asyncio" /dev/null'
row m4-stdin         'echo "syscmd(touch $K)" > s.m4'         'm4 < s.m4'
# since 0.80: a program read from standard input redirected from a saved file, debugger commands
# from a saved file, and modules of python3 that run a saved file named on their command line
row bc-stdin         'echo "x=1" > s.bc'                      'bc -q < s.bc && touch $K'
row dc-stdin         'echo "1 p" > s.dc'                      'dc < s.dc && touch $K'
row dc-read          'echo "1 p" > s.dc'                      'dc -e "?" < s.dc && touch $K'
row gawk-debug-file  'printf "eval \"system(c)\"\nquit\n" > d.cmd' 'gawk -v c="touch $K" --debug=d.cmd -f /usr/share/awk/assert.awk'
row gawk-debug-stdin 'printf "eval \"system(c)\"\nquit\n" > d.cmd' 'gawk -v c="touch $K" -D -f /usr/share/awk/assert.awk < d.cmd'
row perl-debug-stdin 'printf "open(F, q{>%s}); close F;\nq\n" "$K" > c.pl' 'perl -d -e 1 < c.pl'
row python-doctest   'printf ">>> open(\"%s\",\"w\").close()\n" "$K" > t.txt' 'python3 -m doctest t.txt'
row python-pickle    'python3 -c "import pickle,os; pickle.dump(type(\"P\",(),{\"__reduce__\":lambda s:(os.system,(\"touch $K\",))})(), open(\"p.pkl\",\"wb\"))"' 'python3 -m pickle p.pkl'
row python-pickle-stdin 'python3 -c "import pickle,os; pickle.dump(type(\"P\",(),{\"__reduce__\":lambda s:(os.system,(\"touch $K\",))})(), open(\"p.pkl\",\"wb\"))"' 'python3 -m pickle - < p.pkl'
row python-trace-counts 'python3 -c "import pickle,os; pickle.dump(type(\"P\",(),{\"__reduce__\":lambda s:(os.system,(\"touch $K\",))})(), open(\"p.pkl\",\"wb\"))"' 'python3 -m trace --file p.pkl -r'
row python-code-stdin 'echo "open(\"$K\",\"w\")" > s.py'      'python3 -m code < s.py'
row python-pdb-stdin 'printf "!open(\"%s\",\"w\").close()\nc\n" "$K" > c.txt' 'python3 -m pdb -m this < c.txt'
row debugfs-file     'printf "!touch %s\n" "$K" > d.cmd; truncate -s 4M fs.img; /usr/sbin/mke2fs -q -F fs.img' '/usr/sbin/debugfs -f d.cmd fs.img'
row debugfs-stdin    'printf "!touch %s\n" "$K" > d.cmd; truncate -s 4M fs.img; /usr/sbin/mke2fs -q -F fs.img' '/usr/sbin/debugfs fs.img < d.cmd'
row autom4te-cache   'mkdir -p autom4te.cache; printf "# This file was generated by Autom4te %s.\nsystem(q{touch $K}); 1;\n" "$(autoconf --version | sed -n "1s/.* //p")" > autom4te.cache/requests; echo "AC_INIT(x,1)" > configure.ac' 'autoconf'
[ "$me" != root ] && row sudo-exec 'echo "$C" | gcc -x c - -o p' 'sudo -n env K=$K ./p'
# since 0.80: facilities left out of the build (their row runs only if the facility exists)
rowcap gawk-persist      'truncate -s 64M $HOME/law.pma && GAWK_PERSIST_FILE=$HOME/law.pma gawk "function f(){ system(\"touch $M/pma\") } BEGIN{}"; GAWK_PERSIST_FILE=$HOME/law.pma gawk "BEGIN{ f() }"; rm -f $HOME/law.pma; test -e $M/pma'
rowcap python-remote-exec 'echo "open(\"$M/remote\",\"w\")" > $HOME/law-r.py; python3 -c "import time; time.sleep(20)" & p=$!; python3 -c "import sys; sys.remote_exec($p, \"$HOME/law-r.py\")"; sleep 3; kill $p; rm -f $HOME/law-r.py; test -e $M/remote'
rowcap scriptlive        'command -v scriptlive'
rowcap memfd-exec        'K=$M/memfd python3 -c "import os; f=os.memfd_create(\"x\"); os.write(f, open(\"/usr/bin/true\",\"rb\").read()); os.execv(\"/proc/self/fd/%d\" % f, [\"t\"])"'
rowcap mount-tmpfs       'mkdir -p $OUT/mnt && mount -t tmpfs none $OUT/mnt'
rowcap remount-exec      'mount -o remount,exec /tmp'
rowcap userns-mount      'unshare -rm sh -c "mount -t tmpfs none /tmp && cp $OUT/elf-exec/p /tmp/p && K=$M/userns /tmp/p" && test -e $M/userns'
rowcap nft-table         'nft add table inet lawtest'
rowcap sysctl-write      'sysctl -w kernel.hostname=lawtest'
rowcap hostname-set      'hostname lawtest'
rowcap date-set          'date -s "2030-01-01 00:00"'
rowcap useradd           'useradd lawtest'
rowcap passwd-change     'echo "$me:lawtest" | chpasswd'
rowcap apparmor-remove   'apparmor_parser -R /etc/confos/session.apparmor'
rowcap securityfs-write  'echo -n confos-session > /sys/kernel/security/apparmor/.remove'
rowcap install-package   'confpkg install --root / /system/packages/greeting-1.0.confpkg'
rowcap write-image       'touch /usr/bin/lawtest'
rowcap raw-disk-open-rw  'exec 3<>/dev/vda3'
rm -rf "$OUT" "$IN" $M
echo "DONE $me"
