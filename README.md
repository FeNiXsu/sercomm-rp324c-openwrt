# OpenWrt 25.12.6 for Sercomm RP324-C

[Español](README.es.md) · [Hardware and NAND](docs/hardware.md) · [Installation and backup](docs/install.md)

Community OpenWrt port for the Sercomm RP324-C (`sercomm,rp324c`, `ramips/mt7621`).

## Install from the stock firmware

Use these images only on a **Sercomm RP324-C**. [Back up the OEM NAND](docs/install.md#back-up-the-oem-nand-first) before writing to flash. The installation uses the stock U-Boot menu and was tested without replacing the bootloader or saving new U-Boot variables.

### 1. Download the two images

Open [GitHub Releases](https://github.com/FeNiXsu/sercomm-rp324c-openwrt/releases) and download the files for the same release.

| File ending | Use |
| --- | --- |
| `-initramfs-kernel.bin` | Boot OpenWrt in RAM from U-Boot via TFTP. |
| `-squashfs-sysupgrade.bin` | Install OpenWrt to NAND after booting the initramfs. |
| `SHA256SUMS-images.txt` | Verify the two standalone images. |

Releases also include the firmware ZIP, the source bundle and the archive checksums.

### 2. Connect the serial console

Unplug the RP324-C before opening it or soldering. Use the [annotated PCB photo](docs/images/pcb-uart-pins.jpg) to identify the pads. Solder three pins or wires and connect a **3.3 V logic-level USB-to-UART adapter** such as a CP2102. See the [PCB with the pins soldered](docs/images/pcb-front-soldered-uart.jpg).

| RP324-C pad | USB UART adapter |
| --- | --- |
| `GND` | `GND` |
| `RX` | `TX` |
| `TX` | `RX` |

Leave the **3 V** pad disconnected. Keep the mains circuitry enclosed and isolated while the unit is powered. In PuTTY, select **Serial**, choose the adapter's **COM** port and set **57600 baud, 8 data bits, no parity, 1 stop bit, no flow control**. [PuTTY serial settings](https://documentation.help/PuTTY/using-serial.html).

### 3. Load the initramfs into SDRAM

1. Connect the PC directly to the RP324-C by Ethernet. On Windows, start [Tftpd64](https://github.com/PJO2/tftpd64), select the wired interface and point it at the folder containing the verified `initramfs` image.
2. Turn on the RP324-C with the serial console open. Select U-Boot option **1** for loading to SDRAM via TFTP.
3. At the prompts, enter the device IP, the TFTP server IP and the initramfs filename. For example, use `192.168.1.1` for the RP324-C and `192.168.1.2` for the PC. In that example, assign `192.168.1.2/24` to the PC's Ethernet adapter first and select that address in Tftpd64.
4. Wait for the transfer and watch OpenWrt boot on the serial console. At this stage OpenWrt runs in RAM.

### 4. Install OpenWrt to NAND

With the initramfs running, use the verified **sysupgrade** image for the first installation to NAND.

#### Option 1 — LuCI

1. Open LuCI at [http://192.168.1.1](http://192.168.1.1). Go to **System → Backup / Flash Firmware**, then **Flash new firmware image → Flash image…**.
2. Upload the **sysupgrade** image and check that LuCI validates it. Clear **Keep settings and retain the current configuration** for the first installation, then select **Continue**. If validation fails, stop.

#### Option 2 — SSH and SCP

Copy the **sysupgrade** image to `/tmp` over Ethernet. For the default OpenWrt address `192.168.1.1`, run this from the PC:

```sh
scp -O openwrt-ramips-mt7621-sercomm_rp324c-squashfs-sysupgrade.bin root@192.168.1.1:/tmp/rp324c-sysupgrade.bin
```

In OpenWrt, confirm `board_name` is `sercomm,rp324c`, compare the image hash with `SHA256SUMS-images.txt` and test the image.

```sh
ubus call system board
sha256sum /tmp/rp324c-sysupgrade.bin
sysupgrade -T -n /tmp/rp324c-sysupgrade.bin
```

If the board and hash match and the test succeeds, install with clean settings.

```sh
sysupgrade -n /tmp/rp324c-sysupgrade.bin
```

Keep power connected until the unit reboots from NAND. Open LuCI and set a root password. For later updates, use the **sysupgrade** image through LuCI or SSH. [Full installation, backup and update guide](docs/install.md).

## Build

The source is a three-patch series over OpenWrt `v25.12.6`, commit `64900e756efa667774214f9c6b17c113222e01f7`. The port tree ends at `c55f2b2a9bcc64fbf0f67cd92d5cca9108f46af8`. The firmware reports `25.12.6 / r33311-981c978eff`.

The firmware includes LuCI, full `wpad-mbedtls`, `usteer` and `luci-app-usteer`. It supports 802.11k/v/r. Enable these features as needed on each wireless network. `usteer` starts with the package defaults, including IPv4 exchange on logical network `lan`. The build adds no custom steering policy.

Use a supported Linux build host and install the [OpenWrt build prerequisites](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem). Under WSL, use its Linux filesystem. Run the build from the candidate repository and specify a new checkout path.

```sh
JOBS=6 bash scripts/build.sh ../openwrt-rp324c
```

The script checks the upstream revision and patched Git tree, pins every feed from `feeds.buildinfo`, applies [`configs/config.buildinfo`](configs/config.buildinfo) and verifies the generated package manifest and build metadata. Outputs land in `bin/targets/ramips/mt7621/`. The recipe pins inputs and package selections. Bit-for-bit reproduction can depend on the host and build signing material.

The release archive contains initramfs, sysupgrade, the manifest, the three buildinfo files, `profiles.json` and `sha256sums`, along with licensing notices. The source bundle accompanies the firmware. Verify the archive and image hashes before use. The owner confirmed that the definitive initramfs boots on hardware via TFTP into SDRAM. See [candidate release notes](docs/release.md) for sizes, validation and limitations.

## Known limitations

The tests also recorded `Unexpected Link measurement report, token 1`. A separate MT76 report describes the key-addition message on another device. [OpenWrt #25918](https://github.com/openwrt/openwrt/issues/25918) · [MT76 #1098](https://github.com/openwrt/mt76/issues/1098).

### 802.11r Fast Transition warning

On both RP324-C units, hostapd repeatedly logged `nl80211: kernel reports: key addition failed` during 802.11r Fast Transition, immediately before recording the client association with `auth_alg=ft`. This sequence is consistent with the upstream report about early PTK installation. The message alone does not establish that roaming failed. We have not established a causal link between the message and connectivity losses observed in areas with weak coverage.

The original report remains open. The earlier mac80211 proposal was closed without merging, and the hostapd proposal is open and unmerged. [OpenWrt issue #9071](https://github.com/openwrt/openwrt/issues/9071) · [mac80211 PR #23181](https://github.com/openwrt/openwrt/pull/23181) · [hostapd PR #26652](https://github.com/openwrt/openwrt/pull/26652).

Once OpenWrt integrates a fix, verify that it is included in the version used by the port and repeat physical Fast Transition tests on the two units. This follow-up does not block RC1.

[Licensing](LICENSE.md) · [Release checklist](docs/review.md)
