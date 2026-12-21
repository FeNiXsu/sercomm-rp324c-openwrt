# RP324-C hardware and flash

[Español](hardware.es.md) · [Installation](install.md)

| Component | Evidence from the port and device tests |
| --- | --- |
| SoC and memory | MediaTek MT7621, 128 MiB RAM |
| Flash | 128 MiB SLC NAND, 128 KiB eraseblocks, 2 KiB pages |
| Radio | MT7603E at 2.4 GHz and MT7615E at 5 GHz. Both tested. |
| Ethernet | Single exposed DSA port `lan`, tested |
| Serial | UART at 57600 baud, 8N1. See the annotated photo. |
| Buttons | Reset short press rebooted the unit and a long press restored defaults in the earlier snapshot tests. The DTS identifies WPS. A dedicated WPS action is absent. |

## Exterior

![Assembled RP324-C showing the front LEDs, an angled view, the mains plug and the LAN port beside Reset](images/rp324c-assembled.jpg)

Confirm the model suffix on the physical label. The regulatory filing provides exterior views of the RP324 family. [RP324 exterior photos](https://fccid.io/P27RP324/External-Photos/External-Photos-4554311).

![Exterior label showing the Sercomm RP324-C model marking](images/exterior-label.jpg)

## PCB and UART

| Front of the PCB with the UART pins soldered | Reverse side of the PCB |
| --- | --- |
| ![Front of the PCB with three soldered UART pins](images/pcb-front-soldered-uart.jpg) | ![Reverse side of the PCB](images/pcb-reverse-overview.jpg) |

![PCB UART pin labels RX, 3v, TX and GND](images/pcb-uart-pins.jpg)

[Radio section](images/pcb-radios.jpg) · [MT7603E close-up](images/mt7603e-2ghz.jpg) · [MT7615E close-up](images/mt7615e-5ghz.jpg)

In the annotated orientation, from the screw down toward JP4 the pads are marked RX, 3 V, TX, GND. The RX/TX labels refer to the board. See [serial wiring and safety](install.md#serial-and-tftp).

## NAND layout

The port deliberately replaces the two factory firmware slots with a single OpenWrt installation. The kernel has a dedicated partition for the original U-Boot, and UBI uses the rest of the NAND after the kernel. This gives the root filesystem and writable overlay more room. Recovery from an unbootable OpenWrt installation is manual. While U-Boot is functional, use the serial console to [boot initramfs into RAM over TFTP](install.md#serial-and-tftp) and reinstall with sysupgrade.

**OEM layout observed in the stock boot log.** Offsets are in bytes and the end is exclusive. The original kernel reports 128 MiB of NAND with 2,048-byte pages and 64 bytes of OOB per page.

| MTD entry | Start | End (exclusive) |
| --- | ---: | ---: |
| `ALL` | `0x000000` | `0x7f80000` |
| `Bootloader` | `0x000000` | `0x080000` |
| `Config` | `0x080000` | `0x0a0000` |
| `Factory` | `0x0a0000` | `0x0c0000` |
| `firmware` | `0x140000` | `0x2140000` |
| `rootfs` | `0x411859` | `0x2140000` |
| `rootfs_data` | `0x1020000` | `0x2140000` |
| `firmware2` | `0x2140000` | `0x4140000` |

`ALL` is an overlapping OEM entry with the endpoint reported above. `rootfs` and the automatically created `rootfs_data` are nested within `firmware`. The OEM kernel marks `rootfs` read-only because its start is not eraseblock-aligned. Each firmware slot spans 32 MiB. The captured factory boot uses SquashFS and JFFS2 directly on MTD. Leave unlabelled ranges uninterpreted and capture the live OEM map before installation. Source is the private stock boot capture (`Bootlog.txt`).

**OpenWrt layout** from [the port DTS](../patches/0001-ramips-add-support-for-Sercomm-RP324-C.patch). Offsets and lengths are in bytes.

| Partition | Start | Length | Capacity |
| --- | ---: | ---: | ---: |
| `Bootloader` | `0x000000` | `0x080000` | 512 KiB |
| `Config` | `0x080000` | `0x020000` | 128 KiB |
| `Factory` | `0x0a0000` | `0x020000` | 128 KiB |
| `reserved` | `0x0c0000` | `0x080000` | 512 KiB |
| `kernel` | `0x140000` | `0x800000` | 8 MiB |
| `ubi` | `0x940000` | `0x76c0000` | 118.75 MiB |

OpenWrt retains the `Bootloader`, `Config` and `Factory` ranges. The DTS marks `Bootloader`, `Factory` and `reserved` read-only. Board-specific calibration and MAC data are read on-device from NVMEM. UBI manages volumes, wear leveling and bad eraseblocks within its 118.75 MiB partition. OpenWrt stores the read-only SquashFS root there and uses UBIFS for the writable overlay. The kernel and earlier partitions sit outside the UBI-managed area. [Linux kernel UBI/UBIFS documentation](https://www.kernel.org/doc/html/latest/filesystems/ubifs.html).

## LEDs

Green Power stays on. Green LAN reflects physical link and TX/RX activity. The final default for green Wi-Fi tracks `phy1-ap0` link via `netdev`. Its state follows that AP interface, so another active radio alone does not light it. Red and blue have no assigned normal operating mode. Red retains the existing failsafe and upgrade aliases.
