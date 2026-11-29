# The laptop: MacBook Pro 13" (early 2015)

Model identifier MacBookPro12,1: Intel Broadwell (Core i5-5257U or similar), Intel Iris Graphics
6100, PCIe SSD through AHCI, Wi-Fi Broadcom BCM43602, Bluetooth Broadcom BCM20703A1 (internal USB),
internal keyboard and touchpad on USB, UEFI firmware of Apple. Nothing of this has been run on the
laptop yet; this file is preparation, written before the hardware step.

## Boot

The disk made by `confos-assemble` boots by UEFI from `EFI/BOOT/BOOTX64.EFI` on the EFI system
partition, which is what the firmware of this model starts when the disk is chosen with the Option
key. No Apple-specific boot loader is needed. The kernel prints to the EFI framebuffer
(simpledrm: `CONFIG_DRM_SIMPLEDRM`) until the i915 driver takes over.

## Kernel configuration

`files/linux/laptop-mbp12.config` lists the options for this hardware on top of
`files/linux/confos.config`. All drivers are built into the kernel (the base has no modules):

| device | driver | option |
|---|---|---|
| SSD | ahci | `CONFIG_SATA_AHCI` |
| graphics, console | i915, simpledrm, fbcon | `CONFIG_DRM_I915`, `CONFIG_DRM_SIMPLEDRM`, `CONFIG_FRAMEBUFFER_CONSOLE` |
| keyboard | hid-apple over usbhid, xhci | `CONFIG_HID_APPLE`, `CONFIG_USB_HID`, `CONFIG_USB_XHCI_HCD` |
| touchpad | bcm5974 | `CONFIG_MOUSE_BCM5974` |
| fans, sensors, keyboard light | applesmc | `CONFIG_SENSORS_APPLESMC` |
| battery, charger | ACPI | `CONFIG_ACPI_BATTERY`, `CONFIG_ACPI_AC` |
| Wi-Fi BCM43602 | brcmfmac (PCIe, FullMAC) | `CONFIG_BRCMFMAC`, `CONFIG_BRCMFMAC_PCIE`, `CONFIG_CFG80211` |
| Bluetooth BCM20703A1 | btusb with Broadcom support | `CONFIG_BT_HCIBTUSB`, `CONFIG_BT_HCIBTUSB_BCM`, `CONFIG_BT_BCM` |

Checked (2026-11-26) without the hardware: on top of `make defconfig` of Linux 6.16.1, merging both
fragments (`scripts/kconfig/merge_config.sh -m .config confos.config laptop-mbp12.config`,
`make olddefconfig`) leaves every listed option in effect (the same check as in
`recipes/linux.recipe`).
Checked again (2026-11-28) the same way on Linux 7.1.8, the kernel of release 0.80 (LFS 13.1):
every line of both fragments is in effect. Checked again (2026-11-29) the same way on Linux 7.3.4, the kernel
of release 0.84: every line of both fragments is in effect. The trial build below was made on 6.16.1 and is not repeated.

Built (2026-11-26, trial, not a package): in the bootstrap root with the system's own compiler,
the steps of `recipes/linux.recipe` with both fragments and the firmware file in `firmware/brcm/`
gave a `bzImage` of 15193088 bytes (kernel release `6.16.1-confos`) in about 4 minutes at `-j12`;
no option of either fragment was lost, and the bytes of the firmware file are inside `vmlinux`.
Not yet booted: the drivers can only be observed on the laptop.

Because brcmfmac is built in, it asks for its firmware while the initramfs is still the root; the
firmware file is therefore built into the kernel image (`CONFIG_EXTRA_FIRMWARE`).

## What Wi-Fi will need

| what | program or file | from | note |
|---|---|---|---|
| firmware | `brcm/brcmfmac43602-pcie.bin` | the linux-firmware repository (kernel.org), one file | built into the kernel image; licence: Broadcom's redistributable firmware licence |
| kernel interface | cfg80211, nl80211 | kernel | already in the kernel source |
| authentication (WPA2/WPA3-personal) | wpa_supplicant 2.12 | w1.fi | needs openssl (in the base) and libnl; a recipe beside the declaration (book 2) |
| netlink library | libnl 3.12.0 | github.com/thom311/libnl | for wpa_supplicant's nl80211 driver; a recipe beside the declaration |
| addresses by DHCP | dhcpcd 10.5.2 | github.com/NetworkConfiguration/dhcpcd | a recipe beside the declaration, its state below `/run/confos-net`; started by a line `network IFACE dhcp` (since 0.82) |
| saved networks | the line `wifi IFACE FILE SHA256` (since 0.82): the file is the `wpa_supplicant` configuration, written into the image | ours | saved networks are settings (Section 5.3); the boot starts wpa_supplicant under the profile `confos-net` (`INTERFACE.md` section 5a) |

Observed on 0.82 in a virtual machine with two simulated radios (`CONFIG_MAC80211_HWSIM=y` in a kernel of one's
own): a WPA2 network between `wlan1` (wpa_supplicant as an access point) and `wlan0` (client), started by two
`wifi` lines; the real radio of this laptop has not been tried.

Not needed: NetworkManager, iwd (iwd needs D-Bus), wireless-tools.

## What Bluetooth will need

| what | program or file | from | note |
|---|---|---|---|
| firmware patch | `BCM20703A1-05ac-8290.hcd` or similar | not in linux-firmware; Apple ships it in macOS | the chip works without the patch for basic use in many reports; to be checked on the laptop |
| kernel | btusb, btbcm, rfcomm, hidp | kernel | options above |
| daemon and tool | BlueZ 5.x (`bluetoothd`, `bluetoothctl`) | bluez.org | BlueZ requires D-Bus and GLib |
| message bus | D-Bus (dbus-daemon) | freedesktop.org | only for BlueZ |
| GLib | glib 2.x | gnome.org | only for BlueZ; its build needs meson and ninja (left out of the base so far) |
| pairings | lines of the declaration | ours | a pairing is a setting (Section 5.3) |

Bluetooth therefore brings five packages (bluez, dbus, glib, meson, ninja) and their build
requirements into the base. Under rule 2 they enter only when the checks on the laptop need them
(OW-11 in the list of programs of the checking party, `PROGRAMS.md` in its records).

## Open points for the hardware step

- Keyboard layout of the console: the base has no `kbd`; the US layout of the kernel is used.
- Suspend and lid: not needed by the four reasons of rule 2.
- Fetched, not yet in the base: `brcm/brcmfmac43602-pcie.bin` from the linux-firmware repository,
  tag `20251125`
  (`https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/brcm/brcmfmac43602-pcie.bin?h=20251125`),
  635449 bytes, SHA-256 `bf4cfc23ee952a3d82ef33a0f5f87853201c98f1bed034876a910f354f37862d`;
  verified by fetching the same tag from the repository's mirror at gitlab.com (identical bytes).
  Licence: `LICENCE.broadcom_bcm43xx` of the same tag (SHA-256
  `b16056fc91b82a0e3e8de8f86c2dac98201aa9dc3cbd33e8d38f1b087fcec30d`). It goes into `sources.tsv`
  when the laptop kernel enters the base.
- The BlueZ stack is not fetched.
