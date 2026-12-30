-- luacheck: WoW runs Lua 5.1 and hands addons its API as globals, so every one the addon reads is
-- listed below; a name that isn't (a typo, an API that doesn't exist) is reported. Add a global
-- here when the code starts using a new one.
std = "lua51"
max_line_length = false   -- tooltip texts are kept whole, one string a line

-- The game's API and UI, read only.
read_globals = {
    "CreateFrame", "Enum", "GameTooltip", "GetLocale", "ITEM_SPELL_TRIGGER_ONUSE",
    "IsShiftKeyDown", "ItemRefTooltip", "TooltipDataProcessor", "issecretvalue",
}
