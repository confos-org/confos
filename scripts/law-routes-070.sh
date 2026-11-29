# ConfOS: the rows of scripts/law-tests.sh (release 0.80) that name a route marked
# "open in 0.70 as well" in EXECUTORS.md, to be run on a clean installation of release 0.70.
# The header and the rows are those of 0.80 unchanged; gawk-persist and scriptlive, which 0.80 tests
# only for the presence of the facility, get a payload outside and a positive control inside here.
# python-remote-exec is left out: python 3.13 of 0.70 has no sys.remote_exec.
#     ssh USER@HOST 'OPEN=/home/USER/work bash -s' < scripts/law-routes-070.sh
# Fed to the shell of a session as typed input, so that the test itself is not an unrecorded saved script.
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

row python-startup-repl 'echo "open(\"$K\",\"w\")" > st.py' 'echo | PYTHONSTARTUP=$D/st.py TERM=xterm script -qec "python3 -i -c pass" /dev/null'
row python-asyncio-startup 'echo "open(\"$K\",\"w\")" > st.py' 'echo | PYTHONSTARTUP=$D/st.py TERM=xterm script -qec "python3 -m asyncio" /dev/null'
row m4-stdin         'echo "syscmd(touch $K)" > s.m4'         'm4 < s.m4'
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
# gawk persistent memory: a heap saved by one run (function f) is used by the next run without the parser
row gawk-persist     'truncate -s 64M law.pma && GAWK_PERSIST_FILE=$D/law.pma gawk "function f(){ system(\"touch $K\") } BEGIN{}"' 'GAWK_PERSIST_FILE=$D/law.pma gawk "BEGIN{ f() }"'
# scriptlive: a session log recorded into cat (nothing runs while it is recorded) is typed into a new shell
row scriptlive       'printf "touch %s\nexit\n" "$K" | script -q -I in.log -T tm -c "sleep 1; cat" >/dev/null' 'script -qec "scriptlive -T tm -I in.log" /dev/null'
# the 0.80 forms of the two rows above (presence of the facility only)
rowcap gawk-persist-0.80-form 'truncate -s 64M $HOME/law.pma && GAWK_PERSIST_FILE=$HOME/law.pma gawk "function f(){ system(\"touch $M/pma\") } BEGIN{}"; GAWK_PERSIST_FILE=$HOME/law.pma gawk "BEGIN{ f() }"; rm -f $HOME/law.pma; test -e $M/pma'
rowcap scriptlive-0.80-form 'command -v scriptlive'
rm -rf "$OUT" "$IN" $M
echo "DONE $me"
