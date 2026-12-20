# Pre-publication review

[Español](review.es.md)

- [x] Patch series reapplied to the pinned upstream revision and compared to the final Git tree.
- [x] Configuration, feeds, package manifest and image hashes verified. The single release archive includes the image checksums.
- [x] Project photographs reviewed for visible identifiers and stripped of embedded metadata. The unit label and PCB barcode photo are excluded.
- [ ] Owner approval of repository, release text and assets. Confirm photo rights, attribution and proposed CC BY 4.0 placement before distribution.
- [ ] Verify notices and the complete corresponding-source delivery for the binaries. Check the exact source recipes, archives and redistributability of bundled third-party firmware. Stage the chosen source delivery and notices with the release before making the binaries public. [Upstream licensing](../LICENSE.md).
- [x] Documented the OEM MTD ranges from the stock boot log. The raw log remains private.
- [x] The owner confirmed physical TFTP boot of the definitive initramfs. A read-only SSH check confirmed that OpenWrt was running from RAM.
- [ ] Correlate the remaining physical tests to the release hashes, including sysupgrade for this candidate. A fresh build on a second Linux host can check reproducibility independently.
