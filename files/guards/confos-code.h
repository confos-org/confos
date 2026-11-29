/* ConfOS: the check that every program executing a file as code makes before it does.
 * SPDX-License-Identifier: MIT
 * Port of the stand's code-file-policy.h (release 0.55), with one change: a file may be run as
 * code when it lies on a mount that is not "noexec" (read-only or not). On ConfOS the only such
 * mounts are the read-only image of the root (made from the declaration) and the folders that a
 * line "open" of the declaration opens; every other writable place is mounted noexec.
 *   - the caller runs unconfined by AppArmor (process 1, rc.boot, confos apply): allowed;
 *   - the object is not a regular file (terminal, pipe, socket): typed input, allowed (5.4 q4);
 *   - otherwise allowed only if fstatvfs() of the descriptor shows no ST_NOEXEC.
 * The descriptor is checked, not a path, so links, renames and /proc/self/fd aliases do not help.
 */
#ifndef CONFOS_CODE_H
#define CONFOS_CODE_H
#include <sys/stat.h>
#include <sys/statvfs.h>
#include <fcntl.h>
#include <unistd.h>
#include <errno.h>
#include <string.h>
#ifndef ST_NOEXEC
#define ST_NOEXEC 8   /* Linux value; hidden by glibc without _GNU_SOURCE */
#endif

static int
confos_code_fd_allowed (int fd)
{
  struct stat st;
  struct statvfs fs;
  char label[128];
  int pfd, saved_errno = errno;
  ssize_t n;

  pfd = open ("/proc/self/attr/current", O_RDONLY | O_CLOEXEC);
  if (pfd >= 0)
    {
      n = read (pfd, label, sizeof label);
      close (pfd);
      if ((n == 11 && memcmp (label, "unconfined\n", 11) == 0)
          || (n == 10 && memcmp (label, "unconfined", 10) == 0))
        { errno = saved_errno; return 1; }
    }
  if (fstat (fd, &st) != 0) goto denied;
  if (!S_ISREG (st.st_mode))
    { errno = saved_errno; return 1; }
  if (fstatvfs (fd, &fs) != 0) goto denied;
  if (!(fs.f_flag & ST_NOEXEC))
    { errno = saved_errno; return 1; }
denied:
  {
    static const char message[] =
      "ConfOS: refused: this file is not recorded in the declaration (saved code input)\n";
    (void) !write (2, message, sizeof message - 1);
  }
  errno = EACCES;
  return 0;
}
#endif
