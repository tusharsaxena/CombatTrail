# Candidates: LibKa0s v1.149.0 -> v1.150.0

Read from the library's `CHANGELOG.md` block v1.150.0 and `docs/api/testkit/version-84-docs.md`.

## Delivered by the copy alone

Test kit revision 84. `Kit.assertDegradation` holds a ForeverDB stand-in's `RecipeTaught` to nil. This addon has no
such stand-in, so nothing it tests changes.

## Candidates

None. The release's one new surface is `RecipeTaught(spellID)` in `LibKa0s-ForeverDB-1.0`, which says who teaches a
recipe. This addon shows no recipes and declares `LibKa0s forever: no.`, so the file is not in its copy.
