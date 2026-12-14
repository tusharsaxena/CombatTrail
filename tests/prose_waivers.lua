-- tests/prose_waivers.lua — what the kit's US-English gate MUST NOT correct here.
--
-- Read by `tests/_kit/test_prose.lua` (localization-§5). Per FILE and per WORD, never per file
-- alone: a whole-file waiver hides every OTHER British spelling in a file this repository edits.
-- Every file below is waived for one word and for nothing else, so a `colour` that lands in any of
-- them still reddens.

return {
    waived = {
        -- A LIBRARY'S FIELD NAME. AceTimer (libs/AceTimer-3.0) and the kit's timer mock
        -- (tests/_kit/mock_ace.lua, tests/_kit/mock_record.lua) mark a canceled handle with
        -- AceTimer's own field, `cancelled`. The race clock suite's HUD beat finder skips a handle by
        -- that field, so it must spell it the way the mock writes it, or a canceled beat would still
        -- read as armed.
        ["tests/test_race_clock.lua"] = { cancelled = true },
        -- A LIBRARY'S CATALOG KEY. LibKa0s-Media-1.0 ships the minimize mark's art as
        -- `libs/LibKa0s/media/icons/minimise.tga` and catalogs it under `minimise`; the stock
        -- HeaderButtons mark (the debug console's from LibKa0s v1.133.0, and every window that
        -- adopts spec.minimize) looks it up by that key. CLAUDE.md's `LibKa0s icons:` declaration
        -- lists the key so the prune keeps minimise.tga; a respelling would prune it and draw blank.
        ["CLAUDE.md"] = { minimis = true },
    },
}
