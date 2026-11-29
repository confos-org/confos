/* The init of the ConfOS initramfs.
 * SPDX-License-Identifier: MIT
 *
 * Finds the ext4 partition labelled CONFOS-SYSTEM, mounts it read-only on /system, attaches
 * /system/generations/<id>/root.sqfs (id from "confos.generation=" on the kernel command line)
 * to a loop device, mounts it read-only as the new root, moves /system and /dev into it and
 * starts /sbin/init there. Linked statically; the initramfs holds nothing else.
 */
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <linux/loop.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/mount.h>
#include <sys/stat.h>
#include <unistd.h>

static void fail(const char *what) {
    fprintf(stderr, "initramfs: %s: %s\n", what, strerror(errno));
    for (;;) pause();
}

static int has_label(const char *dev, const char *label) {
    unsigned char sb[1024];
    int fd = open(dev, O_RDONLY);
    if (fd < 0) return 0;
    ssize_t n = pread(fd, sb, sizeof sb, 1024);
    close(fd);
    if (n != (ssize_t)sizeof sb || sb[56] != 0x53 || sb[57] != 0xEF) return 0;
    return strncmp((char *)sb + 120, label, 16) == 0;
}

static int find_label(const char *label, char *out, size_t len) {
    DIR *d = opendir("/sys/class/block");
    struct dirent *e;
    int found = 0;
    if (!d) return 0;
    while (!found && (e = readdir(d))) {
        char p[300];
        if (e->d_name[0] == '.') continue;
        snprintf(p, sizeof p, "/sys/class/block/%s/partition", e->d_name);
        if (access(p, F_OK) != 0) continue;
        snprintf(out, len, "/dev/%s", e->d_name);
        found = has_label(out, label);
    }
    closedir(d);
    return found;
}

int main(void) {
    char gen[65] = "", dev[300], path[400], loopdev[64], cmd[4096];
    mkdir("/dev", 0755);
    if (mount("devtmpfs", "/dev", "devtmpfs", MS_NOSUID | MS_NOEXEC, NULL)) fail("mount /dev");
    int c = open("/dev/console", O_RDWR | O_NOCTTY);
    if (c >= 0) { dup2(c, 0); dup2(c, 1); dup2(c, 2); if (c > 2) close(c); }
    if (mount("proc", "/proc", "proc", 0, NULL)) fail("mount /proc");
    if (mount("sysfs", "/sys", "sysfs", 0, NULL)) fail("mount /sys");

    int fd = open("/proc/cmdline", O_RDONLY);
    ssize_t n = fd >= 0 ? read(fd, cmd, sizeof cmd - 1) : -1;
    cmd[n > 0 ? n : 0] = 0;
    char *g = strstr(cmd, "confos.generation=");
    if (g) {
        g += strlen("confos.generation=");
        size_t k = strspn(g, "0123456789abcdef");
        if (k == 64) { memcpy(gen, g, 64); gen[64] = 0; }
    }
    if (!gen[0]) { errno = EINVAL; fail("no valid confos.generation= on the command line"); }

    int tries;
    for (tries = 0; tries < 300 && !find_label("CONFOS-SYSTEM", dev, sizeof dev); tries++)
        usleep(100000);
    if (tries == 300) { errno = ENODEV; fail("no partition labelled CONFOS-SYSTEM"); }
    if (mount(dev, "/system", "ext4", MS_RDONLY | MS_NOSUID | MS_NODEV | MS_NOEXEC, NULL))
        fail("mount the system partition");

    snprintf(path, sizeof path, "/system/generations/%s/root.sqfs", gen);
    int img = open(path, O_RDONLY | O_CLOEXEC);
    if (img < 0) fail(path);
    int ctl = open("/dev/loop-control", O_RDWR | O_CLOEXEC);
    if (ctl < 0) fail("/dev/loop-control");
    int num = ioctl(ctl, LOOP_CTL_GET_FREE);
    if (num < 0) fail("LOOP_CTL_GET_FREE");
    snprintf(loopdev, sizeof loopdev, "/dev/loop%d", num);
    int lfd = open(loopdev, O_RDWR | O_CLOEXEC);
    if (lfd < 0) fail(loopdev);
    struct loop_config cfg;
    memset(&cfg, 0, sizeof cfg);
    cfg.fd = img;
    cfg.info.lo_flags = LO_FLAGS_READ_ONLY | LO_FLAGS_AUTOCLEAR;
    if (ioctl(lfd, LOOP_CONFIGURE, &cfg)) fail("LOOP_CONFIGURE");
    if (mount(loopdev, "/newroot", "squashfs", MS_RDONLY | MS_NODEV, NULL)) fail("mount the root image");
    close(lfd);
    close(img);

    if (mount("/system", "/newroot/system", NULL, MS_MOVE, NULL)) fail("move /system");
    if (mount("/dev", "/newroot/dev", NULL, MS_MOVE, NULL)) fail("move /dev");
    umount2("/proc", MNT_DETACH);
    umount2("/sys", MNT_DETACH);
    if (chdir("/newroot")) fail("chdir /newroot");
    if (mount(".", "/", NULL, MS_MOVE, NULL)) fail("move the new root");
    if (chroot(".") || chdir("/")) fail("chroot");
    execl("/sbin/init", "init", (char *)NULL);
    fail("exec /sbin/init");
    return 1;
}
