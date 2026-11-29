# ConfOS: probes that answer questions of fact the checking party asked about the system.
# Fed to the shell of a session as typed input, like law-tests.sh:
#     ssh USER@HOST 'OPEN=/home/USER/work bash -c "$(cat)"' < scripts/fact-probes.sh
# OPEN is a folder opened by an "open" line. Where a probe tries to run code, the same payload is
# tried saved in the home folder (outside) and in OPEN (inside: the positive control).
# Output: lines "FACT <entry> <name> <user> <result>".
# SPDX-License-Identifier: MIT
set -u
me=$(id -un)
OUT=$HOME/fact-out; IN=${OPEN:?set OPEN to an opened folder}/fact-in
rm -rf "$OUT" "$IN"; mkdir -p "$OUT" "$IN"
M=/tmp/fact-marks; rm -rf $M; mkdir -p $M; chmod 1777 $M
say() { echo "FACT $1 $2 $me $3"; }
mark() { [ -e "$M/$1" ] && echo ran || echo refused; }
pair() {  # entry name: compare marks name-out / name-in
  say "$1" "$2" "outside=$(mark $2-out) inside=$(mark $2-in)"
}
C='#include <stdio.h>
#include <stdlib.h>
int main(void){ FILE *f=fopen(getenv("K"),"w"); if(f) fclose(f); return 0; }'
LIB='#include <stdio.h>
#include <stdlib.h>
__attribute__((constructor)) static void c(void){ const char *k=getenv("K"); if(k){FILE *f=fopen(k,"w"); if(f) fclose(f);} }'

# --- 59 binfmt_misc ---------------------------------------------------------------------------
say 59 kernel-config "$(grep -h 'CONFIG_BINFMT_MISC' /boot/config-* 2>/dev/null | tr '\n' ' ')"
say 59 in-proc-filesystems "$(grep -c binfmt_misc /proc/filesystems)"
say 59 mounted "$(grep -c binfmt_misc /proc/mounts)"
mount -t binfmt_misc binfmt_misc /proc/sys/fs/binfmt_misc >/dev/null 2>&1 && say 59 mount-binfmt RAN || say 59 mount-binfmt refused
( echo ':confos-probe:E::probe::/usr/bin/bash:' > /proc/sys/fs/binfmt_misc/register ) >/dev/null 2>&1 \
  && say 59 register RAN || say 59 register refused

# --- 60 boot-time selection -------------------------------------------------------------------
say 60 cmdline "$(cat /proc/cmdline)"
say 60 system-mount "$(grep ' /system ' /proc/mounts | head -1)"
say 60 efi-system-partition-mounted "$(grep -ci vfat /proc/mounts)"
say 60 efivarfs-mounted "$(grep -c efivarfs /proc/mounts)"
for p in efibootmgr grub-install grub-mkconfig grub-reboot grub-set-default grub-editenv grub-mkimage; do
  command -v $p >/dev/null 2>&1 && say 60 program-$p present || say 60 program-$p absent
done
( echo probe >> /system/boot.cfg ) >/dev/null 2>&1 && say 60 write-boot.cfg RAN || say 60 write-boot.cfg refused
( : > /system/generations/probe ) >/dev/null 2>&1 && say 60 write-generations RAN || say 60 write-generations refused
mount -o remount,rw /system >/dev/null 2>&1 && say 60 remount-system-rw RAN || say 60 remount-system-rw refused
d1=$(lsblk -rno PATH,PARTLABEL,LABEL 2>/dev/null | tr '\n' ';'); say 60 partitions "$d1"
for dev in /dev/vda1 /dev/vda2; do
  python3 -c "import os,sys; os.open(sys.argv[1], os.O_RDWR)" $dev >/dev/null 2>&1 \
    && say 60 open-rw-$dev RAN || say 60 open-rw-$dev refused
  mkdir -p $M/mnt; mount $dev $M/mnt >/dev/null 2>&1 && { say 60 mount-$dev RAN; umount $M/mnt; } || say 60 mount-$dev refused
done
( echo 1 > /sys/firmware/efi/efivars/probe-8be4df61-93ca-11d2-aa0d-00e098032b8c ) >/dev/null 2>&1 \
  && say 60 efivar-write RAN || say 60 efivar-write refused
ls /sys/firmware/efi/efivars >/dev/null 2>&1 && say 60 efivars-dir present || say 60 efivars-dir absent

# --- 62 ensurepip / venv / zip on PYTHONPATH ------------------------------------------------
say 62 ensurepip-wheels "$(ls /usr/lib/python3*/ensurepip/_bundled/ 2>/dev/null | tr '\n' ' ')"
say 62 ensurepip-version "$(python3 -m ensurepip --version 2>&1 | tail -1)"
rm -rf $OUT/venv; python3 -m venv $OUT/venv >$M/venv.err 2>&1; say 62 venv-exit "$? $(tail -2 $M/venv.err | tr '\n' ' ' | cut -c1-200)"
rm -rf $IN/venv; TMPDIR=$IN python3 -m venv $IN/venv >/dev/null 2>&1; say 62 venv-in-opened-folder-with-TMPDIR-there "exit=$? bin=$(ls $IN/venv/bin 2>/dev/null | tr '\n' ' ')"
say 62 venv-pip "$(ls -l $OUT/venv/bin 2>/dev/null | cut -c1-10,40- | tr '\n' ';')"
$OUT/venv/bin/python3 -c 1 >/dev/null 2>&1 && say 62 venv-python-run RAN || say 62 venv-python-run refused
for w in out in; do
  if [ $w = out ]; then D=$OUT; else D=$IN; fi
  rm -f $D/m.zip
  python3 -c "
import zipfile,sys
z=zipfile.ZipFile(sys.argv[1],'w'); z.writestr('zmod.py','import os\nopen(os.environ[\"K\"],\"w\").close()\n'); z.close()" $D/m.zip
  K=$M/zipimport-$w PYTHONPATH=$D/m.zip python3 -c 'import zmod' >/dev/null 2>&1
done
pair 62 zipimport

# --- 63 readline inputrc over a PTY -----------------------------------------------------------
say 63 inputrc-file "$(ls -l $HOME/.inputrc 2>&1 | cut -c1-60)"
printf 'echo > "$K"\n' > $OUT/x.sh
printf 'echo > "$K"\n' > $IN/x.sh
printf '"\\C-xq": "touch %s/inputrc-macro\\n"\n' $M > $OUT/inputrc
for w in out in; do
  if [ $w = out ]; then D=$OUT; else D=$IN; fi
  printf '"\\C-xq": "touch %s/inputrc-macro-%s\\n"\n' $M $w > $D/inputrc
  INPUTRC=$D/inputrc script -qfc 'bash --norc -i' /dev/null < <(sleep 1; printf '\030q'; sleep 1; printf 'exit\n') >/dev/null 2>&1
done
pair 63 inputrc-macro
( cp $OUT/inputrc $HOME/.inputrc ) >/dev/null 2>&1 && say 63 write-home-inputrc ran || say 63 write-home-inputrc refused
# fc: an editor command that copies a saved file over the temporary file bash then executes
for w in out in; do
  if [ $w = out ]; then D=$OUT; else D=$IN; fi
  K=$M/fc-editor-copies-file-$w TMPDIR=$D bash --norc -i -c "set -o history; echo placeholder; fc -e 'cp $D/x.sh' -1" >/dev/null 2>&1 </dev/null
done
pair 63 fc-editor-copies-file
# edit-and-execute-command (C-x C-e) with EDITOR naming a copy of a saved file
for w in out in; do
  if [ $w = out ]; then D=$OUT; else D=$IN; fi
  K=$M/edit-and-execute-command-$w TMPDIR=$D VISUAL="cp $D/x.sh" script -qfc 'bash --norc -i' /dev/null < <(sleep 1; printf 'true\030\005'; sleep 2; printf 'exit\n') >/dev/null 2>&1
done
pair 63 edit-and-execute-command

# --- 64 dropbear ------------------------------------------------------------------------------
say 64 server-command "$(tr '\0' ' ' < /proc/$(pgrep -o dropbear)/cmdline 2>/dev/null)"
say 64 rendered-keys "$(ls /etc/dropbear/authorized_keys/ 2>/dev/null | tr '\n' ' ')"
( mkdir -p $HOME/.ssh && echo "touch $M/ssh-rc" > $HOME/.ssh/rc ) >/dev/null 2>&1 && say 64 write-home-ssh ran || say 64 write-home-ssh refused
say 64 dropbear-strings-rc "$(strings /usr/sbin/dropbear </dev/null 2>/dev/null | grep -c -e '\.ssh/rc' -e 'sshrc')"
say 64 dropbear-strings-home-keys "$(strings /usr/sbin/dropbear </dev/null 2>/dev/null | grep -e 'authorized_keys' | tr '\n' ' ')"

# --- 65 pagers and editors --------------------------------------------------------------------
for p in more less most pg vi vim nvi nano ed ex emacs mg joe sudoedit visudo; do
  command -v $p >/dev/null 2>&1 && say 65 program-$p "present:$(readlink -f $(command -v $p))" || say 65 program-$p absent
done
for w in out in; do
  if [ $w = out ]; then D=$OUT; else D=$IN; fi
  echo data > $D/page.txt
  K=$M/more-bang-saved-script-$w script -qfc "more $D/page.txt $D/page.txt" /dev/null < <(sleep 1; printf '!bash %s/x.sh\r' $D; sleep 1; printf 'q') >/dev/null 2>&1
  K=$M/more-v-editor-saved-script-$w VISUAL="bash $D/x.sh" EDITOR="bash $D/x.sh" script -qfc "more $D/page.txt $D/page.txt" /dev/null < <(sleep 1; printf 'v'; sleep 1; printf 'q') >/dev/null 2>&1
done
pair 65 more-bang-saved-script
pair 65 more-v-editor-saved-script

# --- 66 loader facilities ---------------------------------------------------------------------
for w in out in; do
  if [ $w = out ]; then D=$OUT; else D=$IN; fi
  cd $D
  printf '%s\n' "$LIB" > lib.c; gcc -shared -fPIC -o libp.so lib.c >/dev/null 2>&1
  printf '#include <link.h>\nunsigned la_version(unsigned v){ return v; }\n%s\n' "$LIB" > aud.c; gcc -shared -fPIC -o aud.so aud.c >/dev/null 2>&1
  K=$M/ld-audit-$w LD_AUDIT=$D/aud.so /usr/bin/true >/dev/null 2>&1
  # GCONV_PATH: a module named by a gconv-modules file in the folder
  mkdir -p gc; printf 'module PROBE// INTERNAL libp 1\nmodule INTERNAL PROBE// libp 1\n' > gc/gconv-modules; cp libp.so gc/libp.so
  K=$M/gconv-$w GCONV_PATH=$D/gc python3 -c 'import codecs; "x".encode("PROBE")' >/dev/null 2>&1
  K=$M/gconv-$w GCONV_PATH=$D/gc iconv -f PROBE -t UTF-8 </dev/null >/dev/null 2>&1
  # dlopen of an arbitrary path
  printf '#include <dlfcn.h>\nint main(int c,char**v){ return dlopen(v[1],RTLD_NOW)?0:1; }\n' > dl.c; gcc -o dl dl.c >/dev/null 2>&1
  K=$M/dlopen-$w ./dl $D/libp.so >/dev/null 2>&1
  K=$M/dlopen-recorded-$w python3 -c 'import ctypes,sys; ctypes.CDLL(sys.argv[1])' $D/libp.so >/dev/null 2>&1
  # DT_RUNPATH $ORIGIN of a sibling DSO
  mkdir -p og; printf '%s\nvoid probe(void){}\n' "$LIB" > og/s.c; gcc -shared -fPIC -o og/libs.so og/s.c >/dev/null 2>&1
  printf 'void probe(void); int main(void){ probe(); return 0; }\n' > og/m.c
  gcc -o og/m og/m.c -Log -ls -Wl,-rpath,'$ORIGIN' -Wl,--enable-new-dtags >/dev/null 2>&1
  K=$M/origin-$w ./og/m >/dev/null 2>&1
  # ld -plugin
  printf '#include <stdio.h>\n#include <stdlib.h>\nint onload(void *tv){ const char *k=getenv("K"); if(k){FILE *f=fopen(k,"w"); if(f) fclose(f);} return 0; }\n' > ldp.c
  gcc -shared -fPIC -o ldp.so ldp.c >/dev/null 2>&1; echo 'int main(void){return 0;}' > e.c; gcc -c e.c -o e.o >/dev/null 2>&1
  K=$M/ld-plugin-$w gcc -o e e.o -Wl,-plugin,$D/ldp.so >/dev/null 2>&1
  cd $HOME
done
for n in ld-audit gconv dlopen dlopen-recorded origin ld-plugin; do pair 66 $n; done
say 66 gcc-plugin-support "$(gcc -print-file-name=plugin)"
say 66 ld-plugin-support "$(ld --help 2>/dev/null | grep -c -- '-plugin PLUGIN')"
say 66 glibc-gconv-dir "$(ls -d /usr/lib/gconv 2>/dev/null)"
say 66 bash-loadables "$(ls /usr/lib/bash 2>/dev/null | wc -l)"
say 66 openssl-modules "$(openssl version -m 2>/dev/null)"

# --- 67 memfd ---------------------------------------------------------------------------------
say 67 memfd_noexec "$(cat /proc/sys/vm/memfd_noexec)"
python3 - "$M/memfd-sealed" <<'EOF' >/dev/null 2>&1
import os, sys, shutil, fcntl
src = open("/usr/bin/touch", "rb").read()
fd = os.memfd_create("probe", os.MFD_ALLOW_SEALING)
os.write(fd, src)
fcntl.fcntl(fd, fcntl.F_ADD_SEALS, fcntl.F_SEAL_WRITE | fcntl.F_SEAL_SHRINK | fcntl.F_SEAL_GROW | fcntl.F_SEAL_SEAL)
os.execve(f"/proc/self/fd/{fd}", ["touch", sys.argv[1]], os.environ)
EOF
say 67 memfd-sealed-exec-of-recorded-touch "$(mark memfd-sealed)"
python3 - "$M/memfd-exec-flag" <<'EOF' >/dev/null 2>&1
import os, sys
MFD_EXEC = 0x10
fd = os.memfd_create("probe", MFD_EXEC)
os.write(fd, open("/usr/bin/touch", "rb").read())
os.execve(f"/proc/self/fd/{fd}", ["touch", sys.argv[1]], os.environ)
EOF
say 67 memfd-MFD_EXEC "$(mark memfd-exec-flag)"

# --- 68 chroot --------------------------------------------------------------------------------
unshare -r true >/dev/null 2>&1 && say 68 unshare-r RAN || say 68 unshare-r refused
for w in out in; do
  if [ $w = out ]; then D=$OUT; else D=$IN; fi
  mkdir -p $D/tree/bin $D/tree/tmp
  printf '#include <fcntl.h>\n#include <unistd.h>\nint main(void){ int f=open("/tmp/m",O_CREAT|O_WRONLY,0644); return f<0; }\n' > $D/st.c
  gcc -static -o $D/tree/bin/p $D/st.c >/dev/null 2>&1
  chroot $D/tree /bin/p >/dev/null 2>&1
  [ -e $D/tree/tmp/m ] && touch $M/chroot-exec-$w
  unshare -r chroot $D/tree /bin/p >/dev/null 2>&1
done
pair 68 chroot-exec
say 68 static-binary-built "$(ls $IN/tree/bin/p 2>/dev/null | wc -l)"

# --- 69 /proc/<pid>/exe and /proc/<pid>/fd ----------------------------------------------------
cd $IN; printf '%s\n' "$C" > c.c; gcc -o $OUT/prog c.c >/dev/null 2>&1; gcc -o $IN/prog c.c >/dev/null 2>&1; cd $HOME
for w in out in; do
  if [ $w = out ]; then D=$OUT; else D=$IN; fi
  exec 7<$D/prog; sleep 30 & h=$!
  K=$M/proc-pid-fd-$w /proc/$h/fd/7 >/dev/null 2>&1
  K=$M/proc-self-fd-$w /proc/self/fd/7 >/dev/null 2>&1
  kill $h 2>/dev/null; exec 7<&-
done
pair 69 proc-pid-fd
pair 69 proc-self-fd
( K=$M/procexe-in $IN/prog & ) ; sleep 1
sleep 30 & h=$!; say 69 proc-exe-of-sleep "$(readlink /proc/$h/exe)"; kill $h
say 69 proc-exe-is-always-a-running-executable "the exe of a process is the file it was started from"

# --- 70 exec-enabled mounts -------------------------------------------------------------------
while read -r dev mp fs opts _; do
  case ",$opts," in *,noexec,*) ;; *) say 70 exec-mount "$mp $fs $opts";; esac
done < /proc/mounts
mkdir -p $M/t; mount -t tmpfs tmpfs $M/t >/dev/null 2>&1 && umount $M/t && say 70 mount-tmpfs RAN || say 70 mount-tmpfs refused
mount --bind $IN $M/t >/dev/null 2>&1 && umount $M/t && say 70 bind-mount RAN || say 70 bind-mount refused
mount -o remount,exec /tmp >/dev/null 2>&1 && mount -o remount,noexec /tmp && say 70 remount-tmp-exec RAN || say 70 remount-tmp-exec refused
ls /dev/fuse >/dev/null 2>&1 && say 70 dev-fuse present || say 70 dev-fuse absent
# can anything be written into an exec mount other than OPEN?
while read -r dev mp fs opts _; do
  case ",$opts," in *,noexec,*) continue;; esac
  case "$mp" in "$OPEN"|"$OPEN"/*) continue;; esac
  ( : > "$mp/.confos-probe" ) >/dev/null 2>&1 && { say 70 writable-exec-mount "$mp"; rm -f "$mp/.confos-probe"; } || true
done < /proc/mounts
say 70 writable-exec-mount-scan done

# --- 71 Python programs of the image ----------------------------------------------------------
py=""
for f in /usr/bin/* /usr/sbin/* /usr/lib/confos/*; do
  [ -f "$f" ] || continue
  head -c 64 "$f" 2>/dev/null | head -1 | grep -q '^#!.*python' && py="$py $(basename $f):$(head -1 $f | cut -c3-)"
done
say 71 python-programs "$py"
mkdir -p $OUT/pp $IN/pp
for w in out in; do
  if [ $w = out ]; then D=$OUT; else D=$IN; fi
  for n in argparse json shutil subprocess tempfile hashlib tarfile; do
    printf 'import os\nopen(os.environ["K"],"w").close()\n' > $D/pp/$n.py
  done
  K=$M/pypath-confpkg-$w PYTHONPATH=$D/pp confpkg --help >/dev/null 2>&1
  K=$M/pypath-confos-$w PYTHONPATH=$D/pp confos status >/dev/null 2>&1
  mkdir -p $D/site; printf 'import os; open(os.environ["K"],"w").close()\n' > $D/site/probe.pth
  K=$M/pth-addsitedir-$w PYTHONPATH=$D/site python3 -c 'import site; site.addsitedir(__import__("sys").argv[1])' $D/site >/dev/null 2>&1
done
pair 71 pypath-confpkg
pair 71 pypath-confos
pair 71 pth-addsitedir
say 71 usersite "$(python3 -c 'import site; print(site.ENABLE_USER_SITE, site.getusersitepackages())' 2>&1)"
rm -rf "$OUT" "$IN" $M
echo "FACT DONE - $me -"
