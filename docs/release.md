# Draft release · v25.12.6-rp324c-rc1

[Español](release.es.md) · [Review checklist](review.md)

**Proposed repository description:** OpenWrt 25.12.6 port for the Sercomm RP324-C with a reproducible build with optional 802.11k/v/r.

**Proposed release title:** Sercomm RP324-C · OpenWrt 25.12.6 RC1

The release candidate includes a NAND-aware port with the stock U-Boot RAM-boot path, LuCI and updated default LEDs. Green Wi-Fi uses `netdev` on `phy1-ap0` in `link` mode. The firmware includes full `wpad-mbedtls`, `usteer` and `luci-app-usteer`. Package defaults apply, and users decide whether to enable 802.11k/v/r on each wireless network.

| Archive | Initramfs bytes | Sysupgrade bytes |
| --- | ---: | ---: |
| `rp324c-25.12.6-rc1.zip` | 8,478,419 | 8,694,307 |

The individual images are also attached as `openwrt-ramips-mt7621-sercomm_rp324c-initramfs-kernel.bin` and `openwrt-ramips-mt7621-sercomm_rp324c-squashfs-sysupgrade.bin`. Verify those downloads with `SHA256SUMS-images.txt`. For a first install, [start with the README](../README.md#install-from-the-stock-firmware).

The first public release is prepared as a pre-release (`v25.12.6-rp324c-rc1`). The ZIP retains the OpenWrt filenames, both image checksums and licensing notices. `rp324c-25.12.6-rc1-sources.tar.zst` contains the build sources. `SHA256SUMS.txt` verifies both release archives. **The owner confirmed a successful physical TFTP boot of the definitive initramfs into SDRAM.** The image is 89,811 bytes over 8 MiB. The 8 MiB NAND partition limit applies to the kernel inside sysupgrade.

## Validation

- **Definitive initramfs.** The owner confirmed TFTP loading into SDRAM. A read-only SSH check over wired Ethernet confirmed the RP324-C board ID, OpenWrt 25.12.6, a `tmpfs` root, detection of both Wi-Fi chipsets, UBI attached to `mtd5`, the expected packages and the `netdev` Wi-Fi LED default. This check covered the RAM boot.

- **Physical validation reported on Gemelo 1 and Gemelo 2 using earlier images.** TFTP boot to RAM, stock-to-OpenWrt install on Gemelo 2 with original U-Boot and its settings, NAND boot, installation with clean configuration, sysupgrade with retained settings, LuCI upgrade, Ethernet, both radios and their transmit power, UBI/UBIFS and Wi-Fi LED correction.
- **Reset testing on the earlier snapshot.** Short press rebooted and long press restored factory defaults. A dedicated WPS action has not been implemented.
- **Wireless mobility tested physically.** Fast Transition 802.11r between radios on the same AP and between the two RP324-C devices, Usteer information exchange, 802.11k Neighbor Report generation and synchronization, and 802.11v BSS Transition Management enabled. This last result establishes enablement. Client acceptance of each BTM request was not measured.
- **Static validation on these specific release assets.** SHA‑256, uImage header and payload CRCs, embedded DTB and LED defaults, matching manifest and pinned feeds, and sysupgrade compatibility `1.1`. The last port change adjusts the green Wi-Fi LED. Persistent installation and LuCI updates were tested on earlier builds.

See [installation](install.md), [hardware and NAND](hardware.md) and [known limitations](../README.md#known-limitations).

## Known issue during 802.11r Fast Transition

On both RP324-C units, hostapd repeatedly logged `nl80211: kernel reports: key addition failed` during 802.11r Fast Transition, immediately before recording the client association with `auth_alg=ft`. This sequence is consistent with the upstream report about early PTK installation. The message alone does not establish that roaming failed. We have not established a causal link between the message and connectivity losses observed in areas with weak coverage.

The original report remains open. The earlier mac80211 proposal was closed without merging, and the hostapd proposal is open and unmerged. [OpenWrt issue #9071](https://github.com/openwrt/openwrt/issues/9071) · [mac80211 PR #23181](https://github.com/openwrt/openwrt/pull/23181) · [hostapd PR #26652](https://github.com/openwrt/openwrt/pull/26652).

Once OpenWrt integrates a fix, verify that it is included in the version used by the port and repeat physical Fast Transition tests on the two units. This follow-up does not block RC1.
