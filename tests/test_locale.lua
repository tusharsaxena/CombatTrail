-- tests/test_locale.lua — the enUS strings, read as the one table they are (localization-§6, *The gates
-- read the union*; CT-24 of docs/audits/2026-12-31). The locale is split over locales/enUS.lua and its
-- topic files, and the key-on-miss fallback answers a lost key with itself, so none of these faults shows
-- on an enUS client: a key written twice (the last file loaded wins, the other is dead text), a key the
-- code reads that no file defines, and a key nothing reads. The file list comes from the TOC, in its
-- order, so a new topic file is read without editing this suite. Every value is also held to the
-- characters every shipped face draws (localization-§7), by the kit's glyph guard.
--
-- A KEY IS READ when its text is a string literal in an addon file other than the locale's: that is looser
-- than an `L["..."]` call site, because many labels are reached through a table field (`L[spec.label]`).
-- Literals joined with `..` count as the one string they make.

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local Loader = dofile(T.root .. "/tests/_kit/loader.lua")
local TOC = T.root .. "/CombatTrail.toc"

local function readAll(path)
    local f = assert(io.open(path, "r"))
    local text = f:read("*a"):gsub("\r\n", "\n")
    f:close()
    return text
end

-- The enUS files and every other addon file, each in TOC order.
local function files()
    local enUS, code = {}, {}
    for _, rel in ipairs(Loader.tocFiles(TOC)) do
        if rel == "locales/enUS.lua" or rel:match("^locales/enUS_.+%.lua$") then
            enUS[#enUS + 1] = rel
        elseif not rel:match("^locales/") and not rel:match("^libs/") then
            code[#code + 1] = rel
        end
    end
    return enUS, code
end

-- One past the end of the token at `i` when it is a comment or a string, and which it is.
local function tokenEnd(src, i)
    local two, one = src:sub(i, i + 1), src:sub(i, i)
    if two == "--" then
        local eq = src:match("^%-%-%[(=*)%[", i)
        if eq then return (select(2, src:find("]" .. eq .. "]", i, true)) or #src) + 1, "comment" end
        return src:find("\n", i, true) or #src + 1, "comment"
    end
    if one == '"' or one == "'" then
        local j = i + 1
        while src:sub(j, j) ~= one do
            if j > #src then return j, "string" end
            j = j + (src:sub(j, j) == "\\" and 2 or 1)
        end
        return j + 1, "string"
    end
    local eq = src:match("^%[(=*)%[", i)
    if eq then return (select(2, src:find("]" .. eq .. "]", i, true)) or #src) + 1, "string" end
    return nil
end

--- Every string literal of a chunk, escapes decoded and a `..` run of literals joined:
--- { value, line, call = whether it is the whole index of an `L[...]` }.
local function literals(src)
    local out, last, i = {}, nil, src:find('["\'%-%[]')
    while i do
        local stop, kind = tokenEnd(src, i)
        if kind == "string" then
            local value = assert(loadstring("return " .. src:sub(i, stop - 1)))()
            if last and src:sub(last.stop, i - 1):match("^%s*%.%.%s*$") then
                last.value = last.value .. value
            else
                last = { value = value, start = i }
                out[#out + 1] = last
            end
            last.stop = stop
        end
        i = src:find('["\'%-%[]', stop or i + 1)
    end
    local line, at = 1, 1
    for _, lit in ipairs(out) do
        line = line + select(2, src:sub(at, lit.start - 1):gsub("\n", ""))
        at, lit.line = lit.start, line
        local before = src:sub(math.max(1, lit.start - 40), lit.start - 1)
        lit.call = before:match("%f[%w_]L%[%s*$") ~= nil and src:match("^%s*%]", lit.stop) ~= nil
    end
    return out
end

-- The enUS table as the client builds it (one namespace, TOC order), read raw.
local function enUSTable(enUS)
    local NS = {}
    for _, rel in ipairs(enUS) do assert(loadfile(T.root .. "/" .. rel))("CombatTrail", NS) end
    return setmetatable(NS.L, nil)
end

-- Every key definition of the enUS files: a call literal followed by `=`.
local function definitions(enUS)
    local out = {}
    for _, rel in ipairs(enUS) do
        local src = readAll(T.root .. "/" .. rel)
        for _, lit in ipairs(literals(src)) do
            if lit.call and src:match("^%s*%]%s*=[^=]", lit.stop) then
                out[#out + 1] = { key = lit.value, at = rel .. ":" .. lit.line }
            end
        end
    end
    return out
end

local enUS, code = files()
local codeLiterals = {}
for _, rel in ipairs(code) do
    for _, lit in ipairs(literals(readAll(T.root .. "/" .. rel))) do
        codeLiterals[#codeLiterals + 1] = { value = lit.value, call = lit.call, at = rel .. ":" .. lit.line }
    end
end

local function none(list, what)
    assertTrue(#list == 0, #list .. " " .. what .. ":\n  " .. table.concat(list, "\n  "))
end

test("locale: the literal reader decodes escapes, joins a concatenation and skips comments", function()
    local got = literals('-- L["no"]\nlocal a = L["x\\"y"] --[[ "no" ]]\nlocal b = L["p" ..\n  "q"], L[c.label], "z"')
    assertEqual(#got, 3)
    assertEqual(got[1].value, 'x"y')
    assertTrue(got[1].call and got[2].call and not got[3].call)
    assertEqual(got[1].line, 2)
    assertEqual(got[2].value, "pq")
end)

test("locale: every enUS key is defined once, in one file", function()
    local first, twice = {}, {}
    for _, d in ipairs(definitions(enUS)) do
        if first[d.key] then twice[#twice + 1] = ("%q at %s and %s"):format(d.key, first[d.key], d.at) end
        first[d.key] = first[d.key] or d.at
    end
    none(twice, "enUS keys are defined twice")
end)

test("locale: the reader sees every key the loaded enUS table holds", function()
    local seen, missed = {}, {}
    for _, d in ipairs(definitions(enUS)) do seen[d.key] = true end
    for key in pairs(enUSTable(enUS)) do if not seen[key] then missed[#missed + 1] = key end end
    none(missed, "enUS keys the text reader missed")
end)

test("locale: every key the code reads has an enUS entry", function()
    local L, missing = enUSTable(enUS), {}
    for _, lit in ipairs(codeLiterals) do
        if lit.call and L[lit.value] == nil then missing[#missing + 1] = ("%q at %s"):format(lit.value, lit.at) end
    end
    none(missing, "keys no enUS file defines")
end)

test("locale: every enUS key is read by the addon's files", function()
    local read, dead = {}, {}
    for _, lit in ipairs(codeLiterals) do read[lit.value] = true end
    for _, d in ipairs(definitions(enUS)) do
        if not read[d.key] then dead[#dead + 1] = ("%q at %s"):format(d.key, d.at) end
    end
    none(dead, "enUS keys nothing reads")
end)

test("locale: every enUS value uses characters every shipped face draws", function()
    for key, value in pairs(enUSTable(enUS)) do T.assertGlyphSafe(value, key) end
end)

test("locale: each topic file's TOC line says it is load-bearing", function()
    local note, bare = "", {}
    for line in readAll(TOC):gmatch("[^\n]*") do
        if line:match("^#") then
            note = note .. line
        elseif line ~= "" then
            if line:match("^locales\\enUS_") and not note:find("LOAD-BEARING", 1, true) then bare[#bare + 1] = line end
            note = ""
        end
    end
    none(bare, "enUS topic lines carry no LOAD-BEARING note")
end)
