local _, LV = ...

-- TEMPORARY, from 12.2.1: brings LootViewerDB over to PopLootDB. Saved data is
-- stored per addon folder and only loads with that folder's addon, so a
-- load-on-demand LootViewer addon (Legacy/LootViewer) ships next to this one.
-- To remove: delete this file and its TOC line, Legacy/ and its lines in
-- .pkgmeta, build.ps1, deploy.ps1 and verify.ps1, and Docs/Tests/Migration.lua,
-- and have Store:Initialize create PopLootDB itself.
LV.Migration = {}

local LEGACY = "LootViewer"

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local result = {}
    for key, nested in pairs(value) do
        result[key] = copy(nested)
    end
    return result
end

-- Returns the database. Having a PopLootDB marks the migration as done.
function LV.Migration:OpenDatabase()
    if type(PopLootDB) == "table" then
        return PopLootDB
    end

    if not C_AddOns.IsAddOnLoaded(LEGACY) then
        C_AddOns.EnableAddOn(LEGACY) -- it may have been switched off on this character
        local loaded, reason = C_AddOns.LoadAddOn(LEGACY)
        if not loaded then
            -- Not saved, so the next login tries again instead of starting over
            -- with an empty history.
            self.problem = tostring(reason or "unknown")
            return {}
        end
    end

    if type(LootViewerDB) == "table" then
        PopLootDB = copy(LootViewerDB) -- LootViewer.lua stays as it was, as a backup
    else
        PopLootDB = {}
        LV.freshInstall = true
    end
    return PopLootDB
end

LV:RegisterEvent("PLAYER_LOGIN", function()
    if LV.Migration.problem then
        LV:Print("|cffff4040Couldn't load your LootViewer data|r (" .. LV.Migration.problem
            .. "). It hasn't been deleted, but nothing recorded now will be saved. Reinstall PopLoot with its"
            .. " LootViewer folder, then restart the game.")
    end
end)
