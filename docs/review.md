# Pre-publication review

[Español](review.es.md)

- [x] Patch series reapplied to the pinned upstream revision and compared to the final Git tree.
- [x] Configuration, feeds, package manifest and image hashes verified. The single release archive includes the image checksums.
- [x] Project photographs reviewed for visible identifiers and stripped of embedded metadata. The unit label and PCB barcode photo are excluded.
- [x] The owner closed development and approved preparation of the first public release.
- [x] Prepared the local source and notices bundle with the port tree, exact feed revisions, build configuration and 96 build downloads. The five MediaTek blobs were compared with their originals and their notice was included. [Licensing](../LICENSE.md).
- [x] Juan Reyes confirmed authorship of the photographs and pinout annotations, and authorized distribution under CC BY 4.0 with attribution to Juan Reyes.
- [x] Documented the OEM MTD ranges from the stock boot log. The raw log remains private.
- [x] The owner confirmed physical TFTP boot of the definitive initramfs. A read-only SSH check confirmed that OpenWrt was running from RAM.
- [x] Persistent sysupgrade and LuCI updates were tested on earlier builds. Both units demonstrated working Ethernet, Wi-Fi and roaming. The last port change adjusts the green Wi-Fi LED.

## GitHub preparation

Confirm the repository owner and name. Create a draft marked as a pre-release using tag `v25.12.6-rp324c-rc1` and the [release notes](release.md). Attach `rp324c-25.12.6-rc1.zip`, `rp324c-25.12.6-rc1-sources.tar.zst` and `SHA256SUMS.txt` to the same release. Publish after final approval. [GitHub Releases documentation](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository).
