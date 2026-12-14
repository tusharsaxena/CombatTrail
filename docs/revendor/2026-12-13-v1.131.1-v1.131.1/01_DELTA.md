Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

# 01 Delta (span)

Written by the v1.132.0 re-vendor (`RV-CT`, `2026-12-13-v1.132.0/`). v1.131.1 was vendored in
`b500144` (RV-1311: re-vendor LibKa0s v1.131.1, 2026-12-12) with no bundle of its own.

The listing is 3h's, run from the addon's root before the v1.132.0 copy:

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)
# vendored: payload commits since the horizon, plus CLAUDE.md commits that roll the provenance line
# recorded: each bundle folder's tag
grep -vxF -f recorded.txt vendored.txt
```

Horizon 2026-11-13. Unrecorded: `v1.131.1`. Every other vendored tag since the horizon has a bundle.
