Delta: LibKa0s v1.109.0 -> v1.113.0 (span: v1.109.0 v1.111.0 v1.112.0 v1.113.0)

# 01 Delta (span)

Written by the v1.124.0 re-vendor (`RV124-CT`, `2026-12-01-v1.124.0/`). These four tags were vendored by
sweeps with no bundle of their own:

- `3e61c87` FU-RV-CT: v1.108.0 -> v1.109.0
- `eb851e1` SRC-CTR-01: v1.109.0 -> v1.111.0
- `8d428f7` FB-CTR-01: v1.111.0 -> v1.112.0
- `0947a7e` FB2-CTR-01: v1.112.0 -> v1.113.0 (`2520a2b` FB2-CTR-02 re-vendored the re-cut tag)

The listing is 3h's, run from the addon's root before the v1.124.0 copy:

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)
# vendored: payload commits since the horizon, plus CLAUDE.md commits that roll the provenance line
# recorded: each bundle folder's tag
grep -vxF -f recorded.txt vendored.txt
```

Vendored since the horizon (2026-11-13): `v1.96.0 v1.98.0 v1.100.0 v1.102.0 v1.105.0 v1.106.0 v1.107.0
v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0`. Recorded: `v1.96.0 v1.98.0 v1.100.0 v1.102.0 v1.105.0
v1.106.0 v1.107.0 v1.108.0`. Unrecorded: `v1.109.0 v1.111.0 v1.112.0 v1.113.0`.
