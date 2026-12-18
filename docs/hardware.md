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

Confirm the model suffix on the physical label. The regulatory filing provides exterior views of the RP324 family. [RP324 exterior photos](https://fccid.io/P27RP324/External-Photos/External-Photos-4554311).

![PCB UART pin labels RX, 3v, TX and GND](images/pcb-uart-pins.jpg)

[Radio section](images/pcb-radios.jpg) · [MT7603E close-up](images/mt7603e-2ghz.jpg) · [MT7615E close-up](images/mt7615e-5ghz.jpg)

In the annotated orientation, from the screw down toward JP4 the pads are marked RX, 3 V, TX, GND. The RX/TX labels refer to the board. See [serial wiring and safety](install.md#serial-and-tftp).

## NAND layout

**OEM evidence.** Local backup records contain files named `mtd4_firmware.bin` and `mtd5_firmware2.bin`, each 32 MiB. These establish the names carried by the records and the captured sizes. The available evidence does not establish the original offsets, every OEM partition or the complete OEM map. Capture the live OEM map before installation. Neither backup is distributed.

**OpenWrt layout** from [the port DTS](../patches/0001-ramips-add-support-for-Sercomm-RP324-C.patch). Offsets and lengths are in bytes.

| Partition | Start | Length | Capacity |
| --- | ---: | ---: | ---: |
| `Bootloader` | `0x000000` | `0x080000` | 512 KiB |
| `Config` | `0x080000` | `0x020000` | 128 KiB |
| `Factory` | `0x0a0000` | `0x020000` | 128 KiB |
| `reserved` | `0x0c0000` | `0x080000` | 512 KiB |
| `kernel` | `0x140000` | `0x800000` | 8 MiB |
| `ubi` | `0x940000` | `0x76c0000` | 118.75 MiB |

The DTS marks `Bootloader`, `Factory` and `reserved` read-only. Board-specific calibration and MAC data are read on-device from NVMEM. The kernel remains in its dedicated NAND partition for the original bootloader. UBI manages volumes, wear and bad eraseblocks in the remaining firmware area. OpenWrt stores the read-only SquashFS root and uses UBIFS for writable overlay data. [Linux kernel UBI/UBIFS documentation](https://www.kernel.org/doc/html/latest/filesystems/ubifs.html).

## LEDs

Green Power stays on. Green LAN reflects physical link and TX/RX activity. The final default for green Wi-Fi tracks `phy1-ap0` link via `netdev`. Its state follows that AP interface, so another active radio alone does not light it. Red and blue have no assigned normal operating mode. Red retains the existing failsafe and upgrade aliases.
