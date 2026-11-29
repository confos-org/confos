#!/bin/bash
# Stage 1 of the bootstrap: on the host, as an ordinary user, build a cross toolchain into
# $LFS/tools and the temporary tools into $LFS (Linux From Scratch 13.1, chapters 4 to 6, with
# the packages of our base only). Usage: stage1-cross.sh LFS SOURCES JOBS
# Every step leaves a stamp in $LFS/../stamps so that the script can be run again after a failure.
set -euo pipefail
LFS=$(realpath -m "$1"); SRC=$(realpath "$2"); JOBS=${3:-4}
STAMPS=$LFS/../stamps; BLD=$LFS/../tmpbuild
mkdir -p "$LFS" "$STAMPS" "$BLD"
umask 022
export LFS LC_ALL=POSIX LFS_TGT=x86_64-lfs-linux-gnu
export PATH=$LFS/tools/bin:/usr/bin CONFIG_SITE=$LFS/usr/share/config.site MAKEFLAGS=-j$JOBS
unset CFLAGS CXXFLAGS LDFLAGS CPPFLAGS

# step NAME TARBALL: unpack TARBALL in a fresh folder, cd into it, run the function NAME
step() {
  local name=$1 tarball=$2
  [ -e "$STAMPS/$name" ] && { echo "== $name already done"; return; }
  for i in $(seq 120); do [ -s "$SRC/$tarball" ] && break; sleep 30; done
  echo "== $name start $(date -u +%T)"
  rm -rf "$BLD/$name"; mkdir -p "$BLD/$name"; cd "$BLD/$name"
  tar -xf "$SRC/$tarball"; cd "$(ls | head -1)"
  "do_$name"
  cd /; rm -rf "$BLD/$name"; touch "$STAMPS/$name"
  echo "== $name done $(date -u +%T)"
}

# chapter 4: the minimal layout
mkdir -pv $LFS/{etc,var} $LFS/usr/{bin,lib,sbin} $LFS/lib64 $LFS/tools
for i in bin lib sbin; do [ -L $LFS/$i ] || ln -sv usr/$i $LFS/$i; done

do_binutils1() {
  mkdir -v build; cd build
  ../configure --prefix=$LFS/tools --with-sysroot=$LFS --target=$LFS_TGT --disable-nls \
    --enable-gprofng=no --disable-werror --enable-new-dtags --enable-default-hash-style=gnu
  make; make install
}
do_gcc1() {
  tar -xf $SRC/mpfr-4.2.2.tar.xz; mv -v mpfr-4.2.2 mpfr
  tar -xf $SRC/gmp-6.3.0.tar.xz; mv -v gmp-6.3.0 gmp
  tar -xf $SRC/mpc-1.4.1.tar.xz; mv -v mpc-1.4.1 mpc
  sed -e '/m64=/s/lib64/lib/' -i.orig gcc/config/i386/t-linux64
  mkdir -v build; cd build
  ../configure --target=$LFS_TGT --prefix=$LFS/tools --with-glibc-version=2.44 --with-sysroot=$LFS \
    --with-newlib --without-headers --enable-default-pie --enable-default-ssp --disable-fixincludes --disable-nls \
    --disable-shared --disable-multilib --disable-threads --disable-libatomic --disable-libgomp \
    --disable-libquadmath --disable-libssp --disable-libvtv --disable-libstdcxx --enable-languages=c,c++
  make; make install
  cat ../gcc/{limitx,glimits,limity}.h > \
    $($LFS_TGT-gcc -print-file-name=include)/limits.h
}
do_linuxheaders() {
  make mrproper; make headers
  find usr/include -type f ! -name '*.h' -delete
  cp -rv usr/include $LFS/usr
}
do_glibc() {
  ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64
  ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64/ld-lsb-x86-64.so.3
  patch -Np1 -i $SRC/glibc-fhs-1.patch
  patch -Np1 -i $SRC/glibc-2.44-upstream_fixes-5.patch
  mkdir -v build; cd build
  echo "rootsbindir=/usr/sbin" > configparms
  ../configure --prefix=/usr --host=$LFS_TGT --build=$(../scripts/config.guess) --disable-nscd \
    libc_cv_slibdir=/usr/lib --enable-kernel=5.10
  make; make DESTDIR=$LFS install
  sed '/RTLDLIST=/s@/usr@@g' -i $LFS/usr/bin/ldd
  echo 'int main(){}' | $LFS_TGT-gcc -x c - -v -Wl,--verbose &> dummy.log
  $LFS_TGT-readelf -l a.out | grep ': /lib'
}
do_libstdcxx() {
  mkdir -v build; cd build
  ../libstdc++-v3/configure --host=$LFS_TGT --build=$(../config.guess) CXX=$LFS_TGT-gcc --prefix=/usr \
    --disable-multilib --disable-nls --disable-libstdcxx-pch \
    --with-gxx-include-dir=/tools/$LFS_TGT/include/c++/16.2.0
  make; make DESTDIR=$LFS install
  rm -v $LFS/usr/lib/lib{stdc++{,exp,fs},supc++}.la
}
std() { ./configure --prefix=/usr --host=$LFS_TGT --build=$(build-aux/config.guess) "$@"; make; make DESTDIR=$LFS install; }
do_m4() {
  cat > $LFS/usr/share/config.site << EOF
ac_cv_func_posix_spawn_file_actions_addchdir=yes
ac_cv_func_posix_spawn_file_actions_addfchdir=yes
EOF
  std
}
do_ncurses() {
  mkdir build
  pushd build
    ../configure --prefix=$LFS/tools AWK=gawk
    make -C include; make -C progs tic
    install progs/tic $LFS/tools/bin
  popd
  ./configure --prefix=/usr --host=$LFS_TGT --build=$(./config.guess) --mandir=/usr/share/man \
    --with-manpage-format=normal --with-shared --without-normal --with-cxx-shared --without-debug \
    --without-ada --disable-stripping AWK=gawk
  make; make DESTDIR=$LFS install
  ln -sfv libncursesw.so $LFS/usr/lib/libncurses.so
  sed -e 's/^#if.*XOPEN.*$/#if 1/' -i $LFS/usr/include/curses.h
}
do_bash() {
  ./configure --prefix=/usr --build=$(sh support/config.guess) --host=$LFS_TGT --without-bash-malloc
  make; make DESTDIR=$LFS install
  ln -sfv bash $LFS/bin/sh
}
do_coreutils() {
  std --enable-install-program=hostname
  mv -v $LFS/usr/bin/chroot $LFS/usr/sbin
}
do_diffutils() {
  ./configure --prefix=/usr --host=$LFS_TGT gl_cv_func_strcasecmp_works=yes --build=$(./build-aux/config.guess)
  make; make DESTDIR=$LFS install
}
do_file() {
  mkdir build
  pushd build
    ../configure --disable-bzlib --disable-libseccomp --disable-xzlib --disable-zlib
    make
  popd
  ./configure --prefix=/usr --host=$LFS_TGT --build=$(./config.guess)
  make FILE_COMPILE=$(pwd)/build/src/file
  make DESTDIR=$LFS install
  rm -v $LFS/usr/lib/libmagic.la
}
do_findutils() { std --localstatedir=/var/lib/locate; }
do_gawk() { sed -i 's/extras//' Makefile.in; std; }
do_grep() { ./configure --prefix=/usr --host=$LFS_TGT --build=$(./build-aux/config.guess); make; make DESTDIR=$LFS install; }
do_gzip() { ./configure --prefix=/usr --host=$LFS_TGT; make; make DESTDIR=$LFS install; }
do_make() { std; }
do_patch() { std; }
do_sed() { ./configure --prefix=/usr --host=$LFS_TGT --build=$(./build-aux/config.guess); make; make DESTDIR=$LFS install; }
do_tar() { std; }
do_xz() { std --disable-static --docdir=/usr/share/doc/xz-5.8.4; rm -v $LFS/usr/lib/liblzma.la; }
do_binutils2() {
  sed '6031s/$add_dir//' -i ltmain.sh
  mkdir -v build; cd build
  ../configure --prefix=/usr --build=$(../config.guess) --host=$LFS_TGT --disable-nls --enable-shared \
    --enable-gprofng=no --disable-werror --enable-64-bit-bfd --enable-new-dtags --enable-default-hash-style=gnu
  make; make DESTDIR=$LFS install
  rm -v $LFS/usr/lib/lib{bfd,ctf,ctf-nobfd,opcodes,sframe}.{a,la}
}
do_gcc2() {
  tar -xf $SRC/mpfr-4.2.2.tar.xz; mv -v mpfr-4.2.2 mpfr
  tar -xf $SRC/gmp-6.3.0.tar.xz; mv -v gmp-6.3.0 gmp
  tar -xf $SRC/mpc-1.4.1.tar.xz; mv -v mpc-1.4.1 mpc
  sed -e '/m64=/s/lib64/lib/' -i.orig gcc/config/i386/t-linux64
  mkdir -v build; cd build
  ../configure --build=$(../config.guess) --host=$LFS_TGT --target=$LFS_TGT --prefix=/usr \
    --with-build-sysroot=$LFS --enable-default-pie --enable-default-ssp --disable-fixincludes --disable-nls \
    --disable-multilib --disable-libatomic --disable-libgomp --disable-libquadmath --disable-libsanitizer \
    --disable-libssp --disable-libvtv --enable-languages=c,c++ CXX_FOR_TARGET="$LFS_TGT-gcc -nostdinc++" \
    LDFLAGS_FOR_TARGET=-L$PWD/$LFS_TGT/libgcc target_configargs=gcc_cv_target_thread_file=posix
  make; make DESTDIR=$LFS install
  ln -sfv gcc $LFS/usr/bin/cc
}

step binutils1 binutils-2.47.tar.xz
step gcc1 gcc-16.2.0.tar.xz
step linuxheaders linux-7.3.4.tar.xz
step glibc glibc-2.44.tar.xz
step libstdcxx gcc-16.2.0.tar.xz
step m4 m4-1.4.21.tar.xz
step ncurses ncurses-6.6.tar.gz
step bash bash-5.3.tar.gz
step coreutils coreutils-9.11.tar.xz
step diffutils diffutils-3.12.tar.xz
step file file-5.48.tar.gz
step findutils findutils-4.11.0.tar.xz
step gawk gawk-5.4.1.tar.xz
step grep grep-3.12.tar.xz
step gzip gzip-1.14.tar.xz
step make make-4.4.1.tar.gz
step patch patch-2.8.1.tar.xz
step sed sed-4.10.tar.xz
step tar tar-1.35.tar.xz
step xz xz-5.8.4.tar.xz
step binutils2 binutils-2.47.tar.xz
step gcc2 gcc-16.2.0.tar.xz
echo "== stage 1 complete $(date -u +%T)"
