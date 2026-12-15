# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`, the tag's `docs/releasing.md` v1.135.0
re-vendor paragraph and the run's grip brief.

## A. Delivered by the copy (not offered)

- **The Lock frame tooltip** reads "Stop the frame being dragged or resized." on General's Master
  controls (OptionsComposeMaster 4).

## B. Host change required (candidates)

1. **A locked window hides its resize grip** (Core 22, WidgetsHeader 7, Widgets 33): pass `isLocked`
   to every lockable resizable window's grip, sync it from each lock route, and delete the host's own
   grip `SetShown`, `gripShown` and `foot:SetGrip` lock plumbing. Combat Trail's three lockable
   resizable windows (the DPS HUD, the detached Combat Sequence, the Race window) already hide their
   grip by hand; the Results window and the Fight Timeline have no lock.

## C. Whole-module adoption

None.
