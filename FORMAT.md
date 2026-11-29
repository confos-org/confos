# Recipes and packages

## A recipe

One text file per package, `recipes/<name>.recipe`. It has a head of `key: value` lines, then a
line that is exactly `build:`, then the build commands.

```
name: zstd
version: 1.5.7
source: zstd-1.5.7.tar.gz eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3
needs: zlib xz
build:
make prefix=/usr
make prefix=/usr DESTDIR=$DEST install
rm -v $DEST/usr/lib/libzstd.a
```

Keys of the head:

| key | meaning |
|---|---|
| `name` | name of the package: lower case letters, digits, `+ . _ -` |
| `version` | its version; the package file is `<name>-<version>.confpkg` |
| `source` | a source and its SHA-256, one line each. A file is looked up in the source archive; a path such as `files/linux` or `tools` is a folder of this tree (our own text), whose checksum is the SHA-256 of a deterministic uncompressed tar of it (`confpkg treesum FOLDER`). Folders named `__pycache__` (byte code that Python writes when it runs over the tree) are left out of the checksum and out of every copy of the folder, so running a program over the tree does not change a checksum, and nothing unchecked is used |
| `needs` | packages that must be installed when the recipe is built, beyond the build set below |
| `option` | `strip=no` (do not strip debugging information from ELF files), `keep-empty-dirs=yes` |

The build set, needed by every recipe and not repeated in `needs`: glibc, linux-headers, binutils,
gcc, make, bash, coreutils, sed, grep, gawk, diffutils, findutils, tar, gzip, xz, bzip2, patch,
file, pkgconf. Which packages were actually present is recorded in the passport (`built-with`).

The build commands are run by `bash -e -x` with `pipefail`, in the top folder of the first source
(a tarball is unpacked; a folder is copied), with a clean environment:

| variable | value |
|---|---|
| `DEST` | empty folder that receives the files of the package (`make DESTDIR=$DEST install`) |
| `SOURCES` | folder with every source of the recipe under its base name |
| `NAME`, `VERSION` | from the head |
| `JOBS`, `MAKEFLAGS` | parallel jobs (`-j$JOBS`) |
| `PATH` | `/usr/bin:/usr/sbin` |
| `SOURCE_DATE_EPOCH` | 1767225600 (2026-01-01T00:00:00Z) |
| `LC_ALL`, `TZ`, `HOME` | `POSIX`, `UTC`, the work folder |

After the commands, the tool removes documentation (`usr/share/{doc,info,man,gtk-doc,locale,help}`),
libtool archives (`usr/lib/**/*.la`), moves files from `bin`, `sbin`, `lib` into `usr/bin`,
`usr/sbin`, `usr/lib` (the root has only the merged layout), strips debugging information from ELF
files (unless `strip=no`) and removes empty folders (unless `keep-empty-dirs=yes`).

### A recipe beside a declaration

A declaration may name a recipe of its own instead of one of the base: the line is
`package NAME VERSION RECIPE SHA256`, where `RECIPE` is a path below the declaration's folder and
`SHA256` is the SHA-256 of the bytes of that file, the way `base RELEASE FOLDER SHA256` pins a
brought tree. The sum is what one command prints:

```
sha256sum examples/greeting.recipe      # in the folder of the declaration
```

Since 0.81, `confos check`, `confos apply` and `confos-assemble` refuse such a line when the file
does not have that sum, and refuse a line `package NAME VERSION RECIPE` without a sum; the message
names the line and the sum the file has. The bytes that were checked are the bytes that are built
(they are read once, checked again against the sum, and built from a copy). Because the sum is part
of the line, the identity of the declaration and its copy in the image pin the recipe. The recipe's
own `name:` and `version:` lines must be the line's `NAME` and `VERSION`; its sources lie beside it
(or beside the declaration) and are checked by the SHA-256 of its `source:` lines.

## A package

`<name>-<version>.confpkg` is a tar archive (GNU format) compressed with xz. Its first member is
`passport`, a text file; every other member is a file of the program under `root/`. Members are in
sorted order, every member has the time 2026-01-01T00:00:00Z, numeric owners, and empty owner names,
so the same files give the same bytes.

The passport:

```
confpkg 1
name zstd
version 1.5.7
source zstd-1.5.7.tar.gz sha256 eb33e51f...
recipe zstd.recipe sha256 <sha256 of the recipe file>
built-with bootstrap-tools base-files-0.60 bash-5.3 ...
dir usr/bin 0755 0:0
file usr/bin/zstd 0755 0:0 <size> <sha256>
link usr/bin/unzstd -> zstd
hardlink usr/bin/a -> usr/bin/b
```

`built-with` lists every package installed in the build root when the recipe was built;
`bootstrap-tools` means the temporary tools of the bootstrap were present as well.

A package contains no scripts that run at installation; nothing from a package is ever executed by
the tool. Before anything is written, `confpkg install` (and `confpkg verify`, which also checks
every checksum) refuses an archive unless:

- the first member is the passport, and it is the only one;
- every other member lies under `root/`, has a safe relative path (no empty, `.` or `..`
  component, not absolute) and appears once;
- every member has exactly one passport line of the same type (`file`, `dir`, `link`, `hardlink`)
  with the same mode, owner, size and link target, and every passport line has its member;
- no member lies below a symbolic link of the same package; a hard link names an earlier file;
- there are no special files (devices, pipes, sockets).

It then refuses the package if a file of it belongs to another installed package (folders may be
shared), and refuses to write through a symbolic link that is already in the root. A new version
of an installed package replaces it: files of the old passport that the new one does not have are
removed. Finally the passport is copied to `/usr/lib/confpkg/<name>.passport`.
The tool's own tests are `tools/test-confpkg`; the recipe of confpkg runs them.

## The tool

```
confpkg build RECIPE --sources DIR[:DIR...] --out DIR [--work DIR] [--root /] [--jobs N]
confpkg install [--root DIR] PACKAGE...
confpkg info PACKAGE            # print the passport
confpkg verify PACKAGE          # check every file of the archive against the passport
confpkg list [ROOT]             # installed packages
confpkg unowned [ROOT]          # paths that no installed passport names
confpkg check [ROOT]            # files that differ from their passports
confpkg treesum DIR             # checksum of a folder of our own
```
