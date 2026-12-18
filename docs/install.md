# Install and recover the RP324-C

[Español](install.es.md) · [Hardware and UART photo](hardware.md)

Use only on a confirmed RP324-C. Gemelo 2 was installed from stock firmware using the original bootloader and its existing variables. The stock log shows U-Boot 1.1.3 (May 18, 2020) and identifies option **1** as the TFTP load to SDRAM. The permanent write happens later in OpenWrt via sysupgrade. This procedure was exercised on earlier builds. The definitive initramfs still awaits a physical TFTP boot test.

## Back up the OEM NAND first

1. From an authorized OEM Linux console, save `cat /proc/mtd` and the MTD partition lines from the boot log. Record labels, offsets where reported, sizes, eraseblock/page/OOB geometry and bad-block information.
2. Identify each original partition from that live map. Using a NAND-aware tool with read-only access to the flash, save the partitions to external storage with sufficient space. Include the bootloader and its environment where exposed, factory calibration, board settings, and both firmware slots. For full-chip recovery, an appropriate NAND reader or a documented read-only OEM recovery interface may be needed.
3. For a Linux `mtd-utils nanddump` that supports these options, this is an example of a read with OOB and bad blocks padded. Replace `mtdX` and the output name using the live OEM map. Confirm syntax and error correction behavior in the installed implementation.

```sh
nanddump --bb=padbad --oob -f /mnt/backup/partition.oob.bin /dev/mtdX
```

Record the command, ECC mode, bad-block policy and OOB format. Verify command status, file sizes and SHA‑256 on another machine before writing flash. Keep copies off-device and private. Record an OEM recovery plan before proceeding. The OpenWrt initramfs exposes the OpenWrt partition layout, so its `mtdX` indices do not identify OEM partitions. An OpenWrt settings archive contains configuration files and serves a different purpose. [mtd-utils nanddump source](https://git.infraroot.at/mtd-utils.git/tree/nand-utils/nanddump.c).

## Serial and TFTP

1. Unplug the unit before opening it. Use a 3.3 V logic-level UART adapter, connect GND and cross adapter TX to board RX and adapter RX to board TX. Leave the board's 3 V pad disconnected. Keep mains circuitry enclosed and isolated when powered. Have a qualified technician make the connection if safe access cannot be arranged. Set **57600 baud, 8N1, no flow control**.
2. Connect the computer and RP324-C by Ethernet on an isolated link. Verify the supplied SHA‑256 and place the **initramfs-kernel.bin** in the TFTP server directory. Set the computer address to match what the original U-Boot option prompts for or shows. Use the filename requested by the menu. Permanent environment changes are unnecessary.
3. Select U-Boot option **1**, the RAM load via TFTP. Check successful transfer and the OpenWrt kernel boot on serial. If the menu does not match, stop and identify the bootloader and board revision before proceeding. Leave bootloader flash and its variables intact.

## First permanent installation

With OpenWrt running from RAM, copy the verified **squashfs-sysupgrade.bin** to `/tmp/rp324c-sysupgrade.bin`. Check its hash after transfer. Confirm `board_name` is `sercomm,rp324c` in the board output. Start with clean settings. Use stable power while the NAND is being written.

```sh
ubus call system board
sysupgrade -T -n /tmp/rp324c-sysupgrade.bin
# Run only if validation succeeds:
sysupgrade -n /tmp/rp324c-sysupgrade.bin
```

If the check rejects the image, stop and investigate. Wait for the reboot before disconnecting power. Boot from NAND and verify Ethernet, both radios, UBI and persistent settings. Initial installation from the OEM web interface and direct rollback to OEM have not been validated. [OpenWrt sysupgrade source](https://github.com/openwrt/openwrt/blob/v25.12.6/package/base-files/files/sbin/sysupgrade).

## Later updates through SSH or LuCI

Make a settings backup and copy it off-device. Over SSH, upload and verify the sysupgrade image under `/tmp` and run the image check before upgrading. With LuCI, use **System → Backup / Flash Firmware**, upload the sysupgrade image and check the displayed validation result before continuing. Keep settings only when you want to carry the current configuration. Choose a clean install to generate fresh defaults.

```sh
sysupgrade -b /tmp/rp324c-settings.tar.gz
sysupgrade -T /tmp/rp324c-sysupgrade.bin
# Run only if validation succeeds:
sysupgrade /tmp/rp324c-sysupgrade.bin
```

The SSH example retains settings. The archive may contain credentials. If settings are kept, an existing entry in `/etc/config/system` can retain the old Wi-Fi LED trigger. Set the entry in LuCI to `netdev`, device `phy1-ap0`, mode `link` if needed. Keep a previously validated recovery image available locally until the definitive initramfs passes a physical UART/TFTP test.
