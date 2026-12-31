local env = setmetatable({}, { __index = _G })
env.StaticPopupDialogs = {}
env.time, env.date = function() return 1000 end, os.date
env.unpack = unpack
local today, build, combat, shown = { year = 2026, month = 12, monthDay = 24 }, 120107, false, 0
env.C_DateAndTime = { GetCurrentCalendarTime = function() return today end }
env.GetBuildInfo = function() return "", "", "", build end
env.InCombatLockdown = function() return combat end
env.C_Timer = { After = function(_, callback) callback() end }
env.StaticPopup_Show = function() shown = shown + 1 end

-- Region stubs only accept methods their widget type has, as the client does.
local fontOnly = { SetTextColor = true, SetText = true, SetFont = true, SetJustifyH = true, SetWordWrap = true }
local function region(kind)
    local result = {}
    return setmetatable(result, { __index = function(_, key)
        if type(key) ~= "string" or not key:match("^%u%l+%u") and key ~= "Show" and key ~= "Hide"
            and key ~= "Enable" and key ~= "Disable" and key ~= "Raise" then
            return nil
        end
        if fontOnly[key] and kind ~= "FontString" and kind ~= "EditBox" then return nil end
        if key == "CreateTexture" or key == "CreateMaskTexture" then return function() return region("Texture") end end
        if key == "CreateFontString" then return function() return region("FontString") end end
        if key == "GetRegions" or key == "GetChildren" then return function() end end
        if key:match("^Get") then return function() return 0 end end
        if key:match("^Is") then return function() return false end end
        return function() end
    end })
end
env.CreateFrame = function(kind) return region(kind) end
env.UIParent, env.GameTooltip = region("Frame"), region("GameTooltip")

local handlers = {}
local LV = { modules = {}, RegisterOptionalEvent = function() end, Print = function() end }
function LV:RegisterEvent(event, callback)
    local previous = handlers[event]
    handlers[event] = previous and function(...) previous(...) callback(...) end or callback
end
env.C_AddOns = { IsAddOnLoaded = function() return false end, EnableAddOn = function() end, LoadAddOn = function() return true end }
env.PopLoot = LV
env._G = env
for _, path in ipairs({ "Core/Constants.lua", "Core/Util.lua", "Core/Seasons.lua", "Core/Tier.lua",
    "Core/Migration.lua", "Core/Store.lua", "Core/Rebrand.lua", "UI/Widgets.lua" }) do
    setfenv(assert(loadfile(path)), env)("PopLoot", LV)
end
local function eq(actual, expected, label)
    assert(actual == expected, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

local function loadSeasons(interface)
    build = interface
    setfenv(assert(loadfile("Core/Seasons.lua")), env)("PopLoot", LV)
end
eq(LV.Seasons:CurrentSeasonID(), "midnight-2", "Season 2 on 12.1.7")
eq(LV.Seasons:IsKnownRaid(3051), false, "Worldcore is off before 12.2.0")
eq(LV.Seasons:IsKnownDungeon("Iron Docks"), false, "Season 3 dungeons are off before 12.2.0")
eq(LV.Seasons:IsSeasonID("midnight-3"), true, "Synced Season 3 rows keep their season")
eq(#LV.Seasons:FilterValues(), 3, "Season 3 is not offered before 12.2.0")
today = { year = 2027, month = 6, monthDay = 1 }
eq(LV.Seasons:CurrentSeasonID(), "midnight-2", "The date alone never starts Season 3")
today = { year = 2026, month = 12, monthDay = 24 }
for _, interface in ipairs({ 120200, 120205 }) do
    loadSeasons(interface)
    eq(LV.Seasons:CurrentSeasonID(), "midnight-3", "Season 3 on " .. interface)
    eq(LV.Seasons:InstanceSeasonID(3051), "midnight-3", "Worldcore by ID")
    eq(LV.Seasons:InstanceSeasonID(nil, "The Gearhold"), "midnight-3", "Gearhold by name")
    eq(LV.Seasons:InstanceSeasonID(3004), "midnight-2", "Season 2 raids keep their season")
    eq(LV.Seasons:SeasonIDForTimestamp(os.time({ year = 2026, month = 9, day = 1 })), "midnight-2", "Old history stays in Season 2")
    eq(LV.Seasons:DungeonSeasonID("Magisters\226\128\153 Terrace"), "midnight-3", "Season 3 dungeon")
    eq(#LV.Seasons:DungeonFilterValues("current"), 9, "Eight Season 3 dungeons and All")
end
loadSeasons(120107)
local slots = {}
for itemID = 281870, 281890 do
    local token = LV.Tier:Token(itemID)
    eq(token.seasonID, "midnight-3", "Token season")
    local key = token.type .. token.slot
    assert(not slots[key], "Each armor type and slot has one token")
    slots[key] = true
end
eq(LV.Tier:Token(281886).name, "Orderforged Blueprint", "Known plate shoulder token")
eq(LV.Tier:Token(270909).seasonID, "midnight-2", "Season 2 tokens unchanged")
print("PASS: Season 3 turns on from patch 12.2.0 and tokens resolve")

env.PopLootDB = { a = { rebrandNoticeSeen = true } }
LV.Store:Initialize()
combat = true
handlers.PLAYER_LOGIN()
eq(shown, 0, "Notice waits for combat")
combat = false
handlers.PLAYER_REGEN_ENABLED()
eq(shown, 1, "Notice shows after combat, also to players who closed the earlier one")
assert(LV.Rebrand:Message():find("is now", 1, true), "Completed wording")
env.StaticPopupDialogs.LOOTVIEWER_REBRAND_NOTICE.OnHide()
handlers.PLAYER_LOGIN()
handlers.PLAYER_REGEN_ENABLED()
eq(shown, 1, "Closed notice never repeats")
env.PopLootDB = false
LV.Store:Initialize()
eq(LV.freshInstall, true, "No old data is a new install")
handlers.PLAYER_LOGIN()
eq(shown, 1, "New installs are not told about the old name")
print("PASS: rebrand notice shows once per account")

LV.UI = { content = region("Frame"), SelectedSeasonFilter = function() return "midnight-2" end }
setfenv(assert(loadfile("Options/Configuration.lua")), env)()
for _, status in ipairs({ "valid", "none", "multiple", "invalid" }) do
    LV.Guild = { ScanAuthorityDirective = function()
        if status == "valid" then
            return { mode = "trusted", rankMin = 0, rankMax = 4, line = "LootViewer Authority: Trusted 0-4" }, status
        end
        return nil, status
    end }
    LV.UI:RenderGeneralOptions({ key = "guild", name = "Guild" })
end
print("PASS: general options render for every Guild Information authority state")
