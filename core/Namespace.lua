local addonName, NS = ...
-- core/Namespace.lua — the chat tag, the folder name, the brand, the slash words and the version
-- fallback.

-- The mandatory cyan bracketed tag (slash-commands-§4). Every tagged line leaves through NS.Print.
NS.PREFIX = "|cff00ffff[Combat Trail]|r"

NS.name = addonName

-- The brand in PLAIN TEXT (launcher-§1): the launcher label, the disabled refusal line and the
-- diagnostics markers all take this one spelling. Never the TOC Title.
NS.BRAND = "Ka0s Combat Trail"

-- The plain name: what a window title bar reads, the brand word left off (WT-CT, the owner's ruling
-- of 2026-12-18). The debug console and the perf panel take it; the library appends its own suffix.
NS.BRAND_SHORT = "Combat Trail"

-- The primary slash word and its long alias, without the slash, both registered on the one
-- dispatcher (settings/Slash.lua, plan Task 0.2). NS.SLASH_CMD is the primary as a player types it.
NS.SLASH = "ct"
NS.SLASH_LONG = "combattrail"
NS.SLASH_CMD = "/" .. NS.SLASH

-- What NS.version reads when the TOC cannot be asked (a library-absent load, the headless harness
-- without metadata). core/EnvSetup.lua replaces NS.version with the TOC's own value at load.
NS.FALLBACK_VERSION = "2.1.0"
NS.version = NS.FALLBACK_VERSION
