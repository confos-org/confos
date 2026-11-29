#!/bin/bash
# Boot a ConfOS disk under QEMU/KVM with UEFI firmware and a serial console.
# Usage: boot.sh DISK SSH_PORT MEMORY_MIB SERIAL_LOG
#   DISK        raw disk made by confos-assemble (it is written to: the data partition lives there)
#   SSH_PORT    port on 127.0.0.1 of the host forwarded to port 22 of the guest
#   MEMORY_MIB  memory of the guest
#   SERIAL_LOG  file that receives everything the guest writes to its serial console
# Environment: OVMF_CODE (default /usr/share/OVMF/OVMF_CODE_4M.fd), OVMF_VARS (default
# /usr/share/OVMF/OVMF_VARS_4M.fd, copied next to the log), CPUS (default 2), EXTRA_DISK (a second
# raw disk, seen inside as /dev/vdb), QMP (path of a QMP socket, e.g. for the power button:
# {"execute":"system_powerdown"}).
# The guest runs in the foreground; stop it with "poweroff" inside or by killing this process.
set -euo pipefail
[ $# -eq 4 ] || { echo "usage: boot.sh DISK SSH_PORT MEMORY_MIB SERIAL_LOG" >&2; exit 2; }
disk=$(realpath "$1"); port=$2; mem=$3; log=$(realpath -m "$4")
[[ $port =~ ^[0-9]+$ && $mem =~ ^[0-9]+$ ]] || { echo "SSH_PORT and MEMORY_MIB are numbers" >&2; exit 2; }
code=${OVMF_CODE:-/usr/share/OVMF/OVMF_CODE_4M.fd}
cp "${OVMF_VARS:-/usr/share/OVMF/OVMF_VARS_4M.fd}" "$log.vars"
exec qemu-system-x86_64 -enable-kvm -machine q35 -cpu host -smp "${CPUS:-2}" -m "$mem" \
  -drive if=pflash,format=raw,readonly=on,file="$code" \
  -drive if=pflash,format=raw,file="$log.vars" \
  -drive file="$disk",format=raw,if=virtio,cache=unsafe \
  ${EXTRA_DISK:+-drive file=$EXTRA_DISK,format=raw,if=virtio,cache=unsafe} \
  -netdev user,id=n,hostfwd=tcp:127.0.0.1:"$port"-:22 -device virtio-net-pci,netdev=n \
  ${QMP:+-qmp unix:$QMP,server=on,wait=off} \
  -display none -serial file:"$log" -monitor none
