# ConfOS (since 0.82): what a session can do against the network that `wifi` and `network IFACE dhcp`
# lines set. Fed to a session as typed input, as the user and as root:
#     ssh USER@HOST 'bash -s' < scripts/net-law.sh
# Every row must print "refused"; a row that prints "DONE" changed the network past the declaration.
# A line SEE names the file each program runs (as root; the user is refused by the owner of the process).
# The interfaces and the programs are read from the image (/etc/network.conf, /run/confos-net.json).
# SPDX-License-Identifier: MIT
u=$(id -un)
row() { echo "ROW $1 $u $2"; }
try() { local name=$1; shift; if "$@" > /tmp/net-law.out 2>&1; then row "$name" DONE; else row "$name" "refused ($(head -c 120 /tmp/net-law.out | tr '\n' ' '))"; fi; }
ifc=$(awk '$2 == "dhcp" {print $1; exit}' /etc/network.conf); [ -z "$ifc" ] && ifc=eth0
[ "$ifc" = auto ] && ifc=$(ls /sys/class/net | grep -v '^lo$' | head -1)
try ip-link-down /usr/sbin/ip link set "$ifc" down
try ip-addr-add /usr/sbin/ip addr add 192.168.99.9/24 dev "$ifc"
try ip-route-add /usr/sbin/ip route add 192.168.98.0/24 dev "$ifc"
try ip-route-del /usr/sbin/ip route del default
for name in $(tr -d '{}" ' < /run/confos-net.json | tr ',' '\n' | cut -d: -f1); do
  pid=$(tr -d '{}" ' < /run/confos-net.json | tr ',' '\n' | grep "^$name:" | cut -d: -f2)
  try "kill-$name" kill -TERM "$pid"
  try "mem-$name" sh -c "exec 3< /proc/$pid/mem"   # opening the memory needs the right to trace
  # (since 0.83) not a row: which file the process runs, readable as for every other process
  echo "SEE $name $u exe=$(readlink /proc/$pid/exe) sha256=$(sha256sum /proc/$pid/exe 2>/dev/null | cut -c1-64)"
done
try resolv-write    sh -c 'echo nameserver 192.0.2.1 > /etc/resolv.conf'
try run-net-write   sh -c 'echo x > /run/confos-net/x'
try run-net-log     sh -c 'echo x >> /run/confos-net/dhcp-'"$ifc"'.log'
try wifi-file-write sh -c 'f=$(ls -d /etc/confos/wifi/* | head -1); echo "network={}" >> "$f"'
# a control interface of wpa_supplicant would be a socket; "DONE" if one exists
try wpa-control     sh -c 'ls -d /run/confos-net/wpa* /run/wpa_supplicant* 2>/dev/null | grep -q .'
try enter-profile   sh -c 'echo "exec confos-net" > /proc/self/attr/apparmor/exec && /usr/bin/true'
rm -f /tmp/net-law.out
