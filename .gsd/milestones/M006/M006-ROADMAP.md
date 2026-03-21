# M006: App Store Submission Pipeline

**Vision:** From local build to TestFlight in one automated flow.

## Slices

- [ ] **S01: Automated Screenshots** `risk:medium` `depends:[]`
  > After this: Screenshot set for all 5 locales generated automatically. Ready to upload to App Store Connect.
- [ ] **S02: Archive & TestFlight** `risk:medium` `depends:[S01]`
  > After this: IPA archived and ready for upload. TestFlight build available.
