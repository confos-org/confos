/* confos-init: process 1 of ConfOS.
 * SPDX-License-Identifier: MIT
 *
 * Runs /etc/rc.boot to completion, then keeps one login prompt (agetty) on every terminal named
 * in /etc/consoles, starting it again when it ends. Collects every orphaned process.
 * SIGTERM or Ctrl-Alt-Del: reboot. SIGUSR2 or the power button: power off. Before either,
 * /etc/rc.shutdown is run.
 * Called as "poweroff" or "reboot" by another process, it asks process 1 to do that; from a
 * confined session (where the signal to process 1 is refused) it asks through "confos", which
 * does it for the superuser only.
 * Called as "confos-enter PROFILE PROGRAM [ARG...]", it runs PROGRAM confined by the AppArmor
 * profile PROFILE. Login prompts run confined by "confos-session" once /etc/rc.boot has loaded it
 * (/run/confos-session-loaded exists); if it cannot be entered, no prompt is started.
 */
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <linux/input.h>
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/reboot.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#define MAXTTY 8
static char ttys[MAXTTY][64];
static pid_t tty_pid[MAXTTY];
static time_t tty_start[MAXTTY];
static int nttys;
static sigset_t all;

static void say(const char *m) { (void)!write(2, m, strlen(m)); }

/* Ask the kernel to put the next exec of this process under an AppArmor profile. */
static int aa_exec_profile(const char *profile) {
    char buf[160];
    int fd = open("/proc/self/attr/apparmor/exec", O_WRONLY | O_CLOEXEC);
    if (fd < 0) fd = open("/proc/self/attr/exec", O_WRONLY | O_CLOEXEC);
    if (fd < 0) return -1;
    int n = snprintf(buf, sizeof buf, "exec %s", profile);
    int ok = write(fd, buf, n) == n;
    close(fd);
    return ok ? 0 : -1;
}

static pid_t spawn(char *const argv[], const char *tty, int confine) {
    pid_t p = fork();
    if (p != 0) return p;
    sigprocmask(SIG_UNBLOCK, &all, NULL);
    setsid();
    if (tty) {
        int fd = open(tty, O_RDWR | O_NOCTTY);
        if (fd >= 0) {
            ioctl(fd, TIOCSCTTY, 1);
            dup2(fd, 0); dup2(fd, 1); dup2(fd, 2);
            if (fd > 2) close(fd);
        }
    }
    char *envp[] = {"PATH=/usr/bin:/usr/sbin", "HOME=/", "TERM=vt100", "LANG=C.UTF-8", NULL};
    if (confine && access("/run/confos-session-loaded", F_OK) == 0 && aa_exec_profile("confos-session") != 0) {
        say("confos-init: cannot enter the session profile; no login prompt\n");
        _exit(126);
    }
    execve(argv[0], argv, envp);
    _exit(127);
}

static void run_wait(const char *script) {
    if (access(script, R_OK) != 0) return;
    char *argv[] = {"/bin/bash", (char *)script, NULL};
    pid_t p = spawn(argv, "/dev/console", 0);
    int st;
    while (p > 0 && waitpid(p, &st, 0) < 0 && errno == EINTR) {}
}

static void start_tty(int i) {
    char dev[80], *name = ttys[i];
    snprintf(dev, sizeof dev, "/dev/%s", name);
    char *term = strncmp(name, "tty", 3) == 0 && name[3] >= '0' && name[3] <= '9' ? "linux" : "vt100";
    char *argv[] = {"/usr/sbin/agetty", "-L", "115200,38400,9600", name, term, NULL};
    tty_start[i] = time(NULL);
    tty_pid[i] = spawn(argv, dev, 1);
}

static void read_consoles(void) {
    FILE *f = fopen("/etc/consoles", "r");
    char line[64];
    if (!f) return;
    while (nttys < MAXTTY && fgets(line, sizeof line, f)) {
        line[strcspn(line, " \t\r\n#")] = 0;
        if (!line[0] || strchr(line, '/')) continue;
        snprintf(ttys[nttys++], 64, "%s", line);
    }
    fclose(f);
}

/* A child of process 1 that waits for the power button (KEY_POWER on any input device). */
static void power_key_watcher(void) {
    if (fork() != 0) return;
    sigprocmask(SIG_UNBLOCK, &all, NULL);
    struct pollfd fds[16];
    int n = 0;
    DIR *d = opendir("/dev/input");
    struct dirent *e;
    while (d && n < 16 && (e = readdir(d))) {
        char path[300];
        unsigned long keys[KEY_MAX / (8 * sizeof(long)) + 1];
        if (strncmp(e->d_name, "event", 5) != 0) continue;
        snprintf(path, sizeof path, "/dev/input/%s", e->d_name);
        int fd = open(path, O_RDONLY | O_CLOEXEC);
        if (fd < 0) continue;
        memset(keys, 0, sizeof keys);
        if (ioctl(fd, EVIOCGBIT(EV_KEY, sizeof keys), keys) >= 0 &&
            (keys[KEY_POWER / (8 * sizeof(long))] >> (KEY_POWER % (8 * sizeof(long)))) & 1) {
            fds[n].fd = fd;
            fds[n].events = POLLIN;
            n++;
        } else {
            close(fd);
        }
    }
    if (d) closedir(d);
    if (n == 0) _exit(0);
    for (;;) {
        if (poll(fds, n, -1) <= 0) continue;
        for (int i = 0; i < n; i++) {
            struct input_event ev;
            if ((fds[i].revents & POLLIN) && read(fds[i].fd, &ev, sizeof ev) == (ssize_t)sizeof ev &&
                ev.type == EV_KEY && ev.code == KEY_POWER && ev.value == 1)
                kill(1, SIGUSR2);
        }
    }
}

static void down(int how) {
    for (int i = 0; i < nttys; i++) tty_pid[i] = 0;
    run_wait("/etc/rc.shutdown");
    kill(-1, SIGTERM);
    sleep(2);
    kill(-1, SIGKILL);
    sync();
    reboot(how);
    for (;;) pause();
}

int main(int argc, char **argv) {
    const char *me = strrchr(argv[0], '/') ? strrchr(argv[0], '/') + 1 : argv[0];
    if (!strcmp(me, "confos-enter")) {
        if (argc < 3) { say("usage: confos-enter PROFILE PROGRAM [ARG...]\n"); return 2; }
        if (aa_exec_profile(argv[1]) != 0) { say("confos-enter: cannot enter the profile\n"); return 126; }
        execv(argv[2], argv + 2);
        say("confos-enter: cannot run the program\n");
        return 127;
    }
    if (getpid() != 1) {
        if (!strcmp(me, "poweroff") || !strcmp(me, "reboot")) {
            if (kill(1, me[0] == 'p' ? SIGUSR2 : SIGTERM) == 0) return 0;
            char *args[] = {"confos", (char *)me, NULL};
            execv("/usr/bin/confos", args);
            say("confos-init: cannot ask process 1\n");
            return 1;
        }
        say("confos-init: must run as process 1 (or be called as poweroff or reboot)\n");
        return 1;
    }
    sigfillset(&all);
    sigprocmask(SIG_BLOCK, &all, NULL);
    reboot(RB_DISABLE_CAD);
    int fd = open("/dev/console", O_RDWR | O_NOCTTY);
    if (fd >= 0) { dup2(fd, 0); dup2(fd, 1); dup2(fd, 2); if (fd > 2) close(fd); }
    run_wait("/etc/rc.boot");
    power_key_watcher();
    read_consoles();
    for (int i = 0; i < nttys; i++) start_tty(i);
    for (;;) {
        siginfo_t si;
        int s = sigwaitinfo(&all, &si);
        if (s == SIGTERM || s == SIGINT) down(RB_AUTOBOOT);
        if (s == SIGUSR2) down(RB_POWER_OFF);
        if (s != SIGCHLD) continue;
        pid_t p;
        int st;
        while ((p = waitpid(-1, &st, WNOHANG)) > 0) {
            for (int i = 0; i < nttys; i++) {
                if (tty_pid[i] != p) continue;
                if (time(NULL) - tty_start[i] < 2) sleep(2);
                start_tty(i);
            }
        }
    }
}
