# Pre-publication review

[Español](review.es.md)

- [x] Patch series reapplied to the pinned upstream revision and compared to the final Git tree.
- [x] Variant config, feeds, package manifests and image hashes verified. Release archives include their per-variant checksum files.
- [x] Project photographs reviewed for visible identifiers and stripped of embedded metadata. The unit label and PCB barcode photo are excluded.
- [ ] Owner approval of repository, release text and assets. Confirm photo rights, attribution and proposed CC BY 4.0 placement before distribution.
- [ ] Verify notices and the complete corresponding-source delivery for the binaries. Check the exact source recipes, archives and redistributability of bundled third-party firmware. Stage the chosen source delivery and notices with the release before making the binaries public. [Upstream licensing](../LICENSE.md).
- [ ] Confirm the full OEM partition map from a sanitized stock boot log or OEM `/proc/mtd` plus authoritative offsets. The current guide identifies only the two backed-up firmware areas.
- [ ] Correlate physical test results to the exact release SHA‑256. Keep the Roaming initramfs marked unverified for TFTP on hardware until tried. A fresh build of both variants on a second Linux host can check reproducibility independently of the production build environment.
