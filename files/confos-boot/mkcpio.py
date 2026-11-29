#!/usr/bin/env python3
# Write a cpio archive (newc format) for the initramfs, deterministically.
# Usage: mkcpio.py OUTPUT INIT-BINARY
# SPDX-License-Identifier: MIT
import sys
MTIME = 1767225600
out, init = sys.argv[1], sys.argv[2]
entries = [("dev", 0o040755, b""), ("newroot", 0o040755, b""), ("proc", 0o040755, b""),
           ("sys", 0o040755, b""), ("system", 0o040755, b""),
           ("init", 0o100755, open(init, "rb").read())]
buf = bytearray()
def pad(n):
    buf.extend(b"\0" * ((4 - n % 4) % 4))
for ino, (name, mode, data) in enumerate(entries + [("TRAILER!!!", 0, b"")], 1):
    nm = name.encode() + b"\0"
    hdr = "070701" + "".join("%08x" % v for v in (
        ino if name != "TRAILER!!!" else 0, mode, 0, 0, 1 if mode & 0o100000 or not mode else 2,
        MTIME if mode else 0, len(data), 0, 0, 0, 0, len(nm), 0))
    buf.extend(hdr.encode() + nm)
    pad(110 + len(nm))
    buf.extend(data)
    pad(len(data))
buf.extend(b"\0" * ((512 - len(buf) % 512) % 512))
open(out, "wb").write(buf)
