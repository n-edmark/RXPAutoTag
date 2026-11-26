-- RXPAutoTag
-- Copies the RestedXP "RXPTargeting" macro into a per-character macro
-- "RXPAutoTag" and appends class-specific lines: /petattack for pet classes and
-- an instant spell that tags the mob. RestedXP itself is not modified; we watch
-- its macro and mirror changes.

-- ==== Configuration ====
-- Lines appended after the target lines, per class (English class token).
-- Separate lines with \n. Set a class to "" for target-only, or remove it to
-- get no macro at all on that class. See README.md for details.
local CLASS_LINES = {
    WARLOCK = "/petattack [harm,nodead]\n/cast [harm,nodead] Bane of Agony",
    -- Both spells share the GCD: first press marks, second press fires
    -- Arcane Shot (instant, tags the mob). Serpent Sting is a good
    -- alternative; swap the name below to use it. To skip the mark, use
    -- "/cast [harm,nodead] Arcane Shot" instead of the sequence.
    -- Not reset=target: the RestedXP /target lines retarget on every press,
    -- which reset the sequence so it only ever cast Hunter's Mark.
    -- reset=combat starts over on Hunter's Mark after each fight; /6 also
    -- starts over after 6 s without a press (Hunter's Mark alone does not
    -- start combat, so the sequence sat on the shot and never marked the
    -- next mob from far away).
    -- [pet]: only send the pet when one is out (before level 10 there is none).
    HUNTER  = "/petattack [pet,harm,nodead]\n/castsequence [harm,nodead] reset=6/combat Hunter's Mark, Arcane Shot",
    PRIEST  = "/cast [harm,nodead] Shadow Word: Pain",
    DRUID   = "/cast [harm,nodead] Moonfire",
    SHAMAN  = "/cast [harm,nodead] Earth Shock",
    MAGE    = "/cast [harm,nodead] Fire Blast",
    PALADIN = "",
    ROGUE   = "",
    WARRIOR = "",
}
-- ==== End of configuration ====

local SOURCE_MACRO = "RXPTargeting"
local TAG_MACRO = "RXPAutoTag"
local TAG_ICON = "Ability_Hunter_MarkedForDeath"
local MAX_LENGTH = 255

local _, playerClass = UnitClass("player")
local EXTRA = CLASS_LINES[playerClass]
if not EXTRA then return end

local pending = false

local function BuildBody(sourceBody)
    -- RestedXP writes a "//" comment when the step has no targets.
    if not sourceBody or sourceBody == "" or sourceBody:sub(1, 2) == "//" then
        return EXTRA ~= "" and EXTRA or sourceBody or ""
    end

    local body = sourceBody:gsub("\n+$", "")
    if EXTRA ~= "" then body = body .. "\n" .. EXTRA end
    -- Macros are capped at 255 characters; drop the oldest target lines first,
    -- the same way RestedXP trims its own macro.
    while #body > MAX_LENGTH do
        local trimmed = body:gsub("^[^\n]*\n", "", 1)
        if trimmed == body then break end
        body = trimmed
    end
    return body
end

local function Sync()
    if InCombatLockdown() then
        pending = true
        return
    end
    pending = false

    local _, _, sourceBody = GetMacroInfo(SOURCE_MACRO)
    if not sourceBody then return end

    local body = BuildBody(sourceBody)
    local _, _, currentBody = GetMacroInfo(TAG_MACRO)

    if currentBody then
        if currentBody ~= body then
            EditMacro(TAG_MACRO, TAG_MACRO, nil, body)
        end
    else
        local _, numPerCharacter = GetNumMacros()
        if numPerCharacter >= (MAX_CHARACTER_MACROS or 18) then return end
        CreateMacro(TAG_MACRO, TAG_ICON, body, true)
    end
end

-- RestedXP caches its own local reference to EditMacro when it loads (before us),
-- so hooking the global EditMacro never sees its calls. Instead react to
-- UPDATE_MACROS and also poll once a second as a fallback. Sync() only writes
-- when the body actually differs, so our own EditMacro does not loop.
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("UPDATE_MACROS")
frame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" and not pending then return end
    Sync()
end)

C_Timer.NewTicker(1, function()
    if not InCombatLockdown() then Sync() end
end)
