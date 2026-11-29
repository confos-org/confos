#!/bin/bash
# /etc/rc.boot: run once, unconfined, by process 1 before the login prompts.
# SPDX-License-Identifier: MIT
# Every writable place is mounted noexec: code runs only from the read-only image (made from the
# declaration) and from the folders that "open" lines of the declaration open.
export PATH=/usr/bin:/usr/sbin LANG=C.UTF-8
umask 022
fail() { echo "rc.boot: $*" >&2; echo "CONFOS BOOT FAILED: $*"; exit 1; }
mount -t proc -o nosuid,nodev,noexec proc /proc
mount -t sysfs -o nosuid,nodev,noexec sysfs /sys
mount -t tmpfs -o mode=0755,nosuid,nodev,noexec tmpfs /run
mount -t tmpfs -o mode=1777,nosuid,nodev,noexec tmpfs /tmp
# a view of the image as it is, for the read-only home files of the declaration
mkdir -p /run/root-view
mount --bind / /run/root-view
# /var: a writable copy, in memory, of what the image holds there
mount -t tmpfs -o mode=0755,nosuid,nodev,noexec tmpfs /var
cp -a /run/root-view/var/. /var/
mkdir -p /var/tmp /var/log /run/lock; chmod 1777 /var/tmp
mkdir -p /dev/pts /dev/shm
mount -t devpts -o gid=5,mode=0620,noexec,nosuid devpts /dev/pts
mount -t tmpfs -o nosuid,nodev,noexec tmpfs /dev/shm
ln -sfn /proc/self/fd /dev/fd
ln -sfn /proc/self/fd/0 /dev/stdin
ln -sfn /proc/self/fd/1 /dev/stdout
ln -sfn /proc/self/fd/2 /dev/stderr
# the data partition: the material of the people, and the candidate declaration
mount -o nosuid,nodev,noexec LABEL=CONFOS-DATA /data || fail "no data partition"
mkdir -p /data/home /data/root /data/confos
chmod 0700 /data/root /data/confos
mount --bind /data/home /home && mount -o remount,bind,nosuid,nodev,noexec /home
mount --bind /data/root /root && mount -o remount,bind,nosuid,nodev,noexec /root
mount -t securityfs securityfs /sys/kernel/security || fail "no securityfs"
# network: the addresses named in /etc/network.conf ("interface address/prefix [gateway]") and no
# other: no address or route from router advertisements, no automatic IPv6 address on an interface
# unless a line gives that interface an IPv6 address (then still without advertisements)
for k in accept_ra autoconf; do
  echo 0 > /proc/sys/net/ipv6/conf/all/$k; echo 0 > /proc/sys/net/ipv6/conf/default/$k
done
echo 1 > /proc/sys/net/ipv6/conf/default/disable_ipv6
for d in /proc/sys/net/ipv6/conf/*/; do
  i=$(basename "$d")
  case $i in all|default|lo) ;; *) echo 0 > "$d/accept_ra"; echo 0 > "$d/autoconf"; echo 1 > "$d/disable_ipv6";; esac
done
ip link set lo up
while read -r ifc addr gw; do
  case $ifc in ''|\#*) continue;; esac
  [ "$ifc" = auto ] && ifc=$(ls /sys/class/net | grep -v '^lo$' | head -1)
  case $addr in *:*) echo 0 > /proc/sys/net/ipv6/conf/$ifc/disable_ipv6;; esac
  ip link set "$ifc" up
  ip addr add "$addr" dev "$ifc"
  [ -n "$gw" ] && ip route add default via "$gw"
done < /etc/network.conf
# accounts' homes, read-only home files, opened folders, settings, rules, the session profile
if [ -x /usr/bin/confos ]; then
  confos boot-prepare || fail "boot-prepare"
  touch /run/confos-session-loaded
  confos supervise > /var/log/confos-supervise.log 2>&1 &
  for i in $(seq 40); do [ -f /run/confos-services-ready ] && break; sleep 0.5; done
  [ -f /run/confos-services-ready ] || fail "services"
fi
# the SSH server, confined like every session, with a host key made at every boot
if [ -x /usr/sbin/dropbear ]; then
  dropbearkey -t ed25519 -f /run/ssh_host_ed25519_key > /run/hostkey.log 2>&1
  if [ -f /run/confos-session-loaded ]; then
    confos-enter confos-session /usr/sbin/dropbear -r /run/ssh_host_ed25519_key -s -P /run/dropbear.pid
  else
    dropbear -r /run/ssh_host_ed25519_key -s -P /run/dropbear.pid
  fi
fi
# the generation in force has started: what no line of its declaration brings (the generation
# before it, archives, trees and sources of earlier declarations) leaves the system partition
if [ -x /usr/bin/confos ]; then
  confos boot-done || fail "boot-done"
fi
identity=$(cat /etc/confos/identity 2>/dev/null)
if [ -n "$identity" ]; then
  echo "$identity" > /run/confos-ready
  echo "CONFOS READY $identity"
fi
echo "CONFOS BOOT DONE $(sed -n 's/^VERSION_ID=//p' /etc/os-release)"
