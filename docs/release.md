# Draft release · v25.12.6-rp324c-rc1

[Español](release.es.md) · [Review checklist](review.md)

**Proposed repository description:** OpenWrt 25.12.6 port for the Sercomm RP324-C with reproducible Standard and 802.11k/v/r Roaming builds.

**Proposed release title:** Sercomm RP324-C · OpenWrt 25.12.6 RC1

The release candidate includes a NAND-aware port with the stock U-Boot RAM-boot path, LuCI and updated default LEDs. Both builds use `netdev` on `phy1-ap0` in `link` mode for green Wi-Fi. Roaming additionally includes full `wpad-mbedtls`, `usteer` and `luci-app-usteer`. Policies follow package defaults and are intended to be configured for each site.

| Archive | Initramfs bytes | Sysupgrade bytes |
| --- | ---: | ---: |
| `rp324c-25.12.6-rc1-standard.zip` | 8,169,558 | 8,366,627 |
| `rp324c-25.12.6-rc1-roaming.zip` | 8,478,419 | 8,694,307 |

Upload these two ZIP files and `SHA256SUMS.txt` as release assets after approval. Variant directories keep the original OpenWrt filenames and per-variant checksums. Start OEM installation with the Standard initramfs and select the desired sysupgrade. The Roaming initramfs exceeds 8 MiB. Its TFTP boot at this exact size remains unconfirmed, while the 8 MiB NAND limit applies to the internal sysupgrade kernel.

## Validation

- **Physical validation reported on Gemelo 1 and Gemelo 2.** TFTP boot to RAM, stock-to-OpenWrt install on Gemelo 2 with original U-Boot and its settings, NAND boot, installation with clean configuration, sysupgrade with retained settings, LuCI upgrade, Ethernet, both radios and their transmit power, UBI/UBIFS and Wi-Fi LED correction.
- **Reset testing on the earlier snapshot.** Short press rebooted and long press restored factory defaults. A dedicated WPS action has not been implemented.
- **Roaming tested physically.** Fast Transition 802.11r between radios on the same AP and between the two RP324-C devices, Usteer information exchange, 802.11k Neighbor Report generation and synchronization, and 802.11v BSS Transition Management enabled. This last result establishes enablement. Client acceptance of each BTM request was not measured.
- **Static validation on these specific release assets.** SHA‑256, uImage header and payload CRCs, embedded DTB and LED defaults, matching manifests and pinned feeds for each variant, and sysupgrade compatibility `1.1`. Match the firmware tested on hardware to these exact hashes before declaring that every candidate binary passed physical testing.

See [installation](install.md), [hardware and NAND](hardware.md) and the [upstream issue references](../README.md#known-upstream-reports).
