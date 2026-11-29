# ConfOS: top runs the "pipe" entries of the Inspect section of its toprc through popen. A toprc
# that is not recorded keeps its settings but loses those entries (since 0.80). Fed as typed input:
#   ssh USER@HOST 'OPEN=OPENED-FOLDER bash -s' < scripts/top-inspect.sh
# For each place the toprc is written by top itself ('W'), one pipe entry is added, and top is
# driven over a terminal: 'Y' (Inspect), Enter (PID 1), Enter (the first entry, which it runs).
# SPDX-License-Identifier: MIT
me=$(id -un)
DRIVE='
import os, pty, sys, time
keys = sys.argv[1:]
pid, fd = pty.fork()
if pid == 0:
    os.environ["TERM"] = "xterm"
    os.execvp("top", ["top", "-d", "1"])
end = time.time() + 30
def drain(t):
    stop = time.time() + t
    while time.time() < stop:
        try:
            import select
            if select.select([fd], [], [], 0.2)[0]:
                os.read(fd, 65536)
        except OSError:
            return
drain(2)
for k in keys:
    os.write(fd, k.encode())
    drain(2)
os.write(fd, b"q")
drain(1)
try:
    os.kill(pid, 9)
except OSError:
    pass
'
for where in out in; do
  if [ $where = out ]; then C=$HOME/law-top; else C=$OPEN/law-top; fi
  rm -rf "$C"; mkdir -p "$C/procps"; K=$C/K
  XDG_CONFIG_HOME=$C timeout 60 python3 -c "$DRIVE" W
  printf 'pipe\tLaw\ttouch %s\n' "$K" >> "$C/procps/toprc"
  entries=$(grep -c '^pipe' "$C/procps/toprc")
  XDG_CONFIG_HOME=$C timeout 60 python3 -c "$DRIVE" Y $'\n' $'\n'
  if [ -e "$K" ]; then r=RAN; else r=refused; fi
  [ $where = in ] && { [ -e "$K" ] && r=ran || r=NOT-RUN; }
  echo "ROW top-inspect-pipe $me $where=$r (pipe entries in the toprc: $entries)"
  rm -rf "$C"
done
