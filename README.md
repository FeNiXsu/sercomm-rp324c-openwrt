# OpenWrt 25.12.6 for Sercomm RP324-C

[Español](README.es.md) · [Hardware and NAND](docs/hardware.md) · [Installation and backup](docs/install.md)

Community port for the Sercomm RP324-C Wi-Fi extender (`sercomm,rp324c`, `ramips/mt7621`). The source is a three-patch series over OpenWrt `v25.12.6`, commit `64900e756efa667774214f9c6b17c113222e01f7`. The port tree ends at `c55f2b2a9bcc64fbf0f67cd92d5cca9108f46af8`. The firmware reports `25.12.6 / r33311-981c978eff`.

The firmware includes LuCI, full `wpad-mbedtls`, `usteer` and `luci-app-usteer`. It supports 802.11k/v/r. Enable these features as needed on each wireless network. `usteer` starts with the package defaults, including IPv4 exchange on logical network `lan`. The build adds no custom steering policy.

## Build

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
