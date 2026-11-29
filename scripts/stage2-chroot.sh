#!/bin/bash
# Stage 2 of the bootstrap, run as root inside the chroot of $LFS (Linux From Scratch 13.1,
# chapter 7, with the packages of our base only). Sources are at /sources.
set -euo pipefail
umask 022
STAMPS=/var/lib/bootstrap-stamps; BLD=/var/tmp/bootstrap
mkdir -p $STAMPS $BLD
step() {
  local name=$1 tarball=$2
  [ -e "$STAMPS/$name" ] && { echo "== $name already done"; return; }
  echo "== $name start $(date -u +%T)"
  rm -rf "$BLD/$name"; mkdir -p "$BLD/$name"; cd "$BLD/$name"
  tar -xf "/sources/$tarball"; cd "$(ls | head -1)"
  "do_$name"
  cd /; rm -rf "$BLD/$name"; touch "$STAMPS/$name"
  echo "== $name done $(date -u +%T)"
}

# 7.5: directories
mkdir -pv /{boot,home,mnt,opt,srv}
mkdir -pv /etc/{opt,sysconfig} /lib/firmware /usr/{,local/}{include,src} /usr/lib/locale
mkdir -pv /usr/local/{bin,lib,sbin} /var/{cache,local,log,mail,opt,spool} /var/lib/{misc,locate}
ln -sfnv /run /var/run; ln -sfnv /run/lock /var/lock
install -dv -m 0750 /root; install -dv -m 1777 /tmp /var/tmp
# 7.6: essential files
ln -sfv /proc/self/mounts /etc/mtab
printf '127.0.0.1  localhost confos-build\n::1        localhost\n' > /etc/hosts
cat > /etc/passwd << "PASSWD"
root:x:0:0:root:/root:/bin/bash
bin:x:1:1:bin:/dev/null:/usr/bin/false
daemon:x:6:6:Daemon User:/dev/null:/usr/bin/false
nobody:x:65534:65534:Unprivileged User:/dev/null:/usr/bin/false
PASSWD
cat > /etc/group << "GROUP"
root:x:0:
bin:x:1:daemon
sys:x:2:
kmem:x:3:
tape:x:4:
tty:x:5:
daemon:x:6:
disk:x:8:
lp:x:9:
dialout:x:10:
audio:x:11:
video:x:12:
utmp:x:13:
cdrom:x:15:
adm:x:16:
input:x:24:
mail:x:34:
kvm:x:61:
wheel:x:97:
users:x:999:
nogroup:x:65534:
GROUP
touch /var/log/{btmp,lastlog,faillog,wtmp}

do_bison() { ./configure --prefix=/usr; make; make install; }
do_perl() {
  sh Configure -des -D prefix=/usr -D vendorprefix=/usr -D useshrplib \
    -D privlib=/usr/lib/perl5/5.44/core_perl -D archlib=/usr/lib/perl5/5.44/core_perl \
    -D sitelib=/usr/lib/perl5/5.44/site_perl -D sitearch=/usr/lib/perl5/5.44/site_perl \
    -D vendorlib=/usr/lib/perl5/5.44/vendor_perl -D vendorarch=/usr/lib/perl5/5.44/vendor_perl
  make; make install
}
do_python() {
  ./configure --prefix=/usr --enable-shared --without-ensurepip --without-static-libpython
  make; make install
}
do_mpdecimal() { ./configure --prefix=/usr --disable-static; make; make install; }
do_utillinux() {
  mkdir -pv /var/lib/hwclock
  ./configure --libdir=/usr/lib --runstatedir=/run --disable-chfn-chsh --disable-login \
    --disable-nologin --disable-su --disable-setpriv --disable-runuser --disable-pylibmount \
    --disable-static --disable-liblastlog2 --without-python ADJTIME_PATH=/var/lib/hwclock/adjtime
  make; make install
}
step bison bison-3.8.2.tar.xz
step perl perl-5.44.0.tar.xz
step mpdecimal mpdecimal-4.0.1.tar.gz
step python Python-3.14.10.tar.xz
step utillinux util-linux-2.42.4.tar.xz

# from 8.5 (glibc): the temporary compiler must use the limits.h of glibc
if [ ! -e $STAMPS/limits ]; then
  DIR=$(dirname $(gcc -print-libgcc-file-name))
  [ -e $DIR/include/limits.h ]    || mv $DIR/include{-fixed,}/limits.h
  [ -e $DIR/include/syslimits.h ] || mv $DIR/include{-fixed,}/syslimits.h
  rm -rf $DIR/include-fixed/*
  touch $STAMPS/limits
fi
# 7.13: cleanup; the cross toolchain is no longer needed
rm -rf /usr/share/{info,man,doc}/*
find /usr/{lib,libexec} -name \*.la -delete
rm -rf /tools
mkdir -p /usr/lib/confpkg; echo "temporary tools of the bootstrap (LFS 13.1 chapters 5-7)" > /usr/lib/confpkg/bootstrap-tools
echo "== stage 2 complete $(date -u +%T)"
