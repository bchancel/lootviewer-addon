local _, LV = ...

LV.Seasons = {}
LV.modules.Seasons = LV.Seasons

-- A season with minInterface switches on, as the current season, once the game
-- client reaches that patch. Other seasons start by date.
local allDefinitions = {
    {
        id = "midnight-1",
        label = "Midnight Season 1",
        shortLabel = "Midnight S1",
        startDate = 20260317,
        raids = {
            { name = "Sporefall", instanceID = 1592 },
            { name = "The Voidspire", instanceID = 2912 },
            { name = "March on Quel'Danas", instanceID = 2913 },
            { name = "The Dreamrift", instanceID = 2939 },
        },
    },
    {
        id = "midnight-2",
        label = "Midnight Season 2",
        shortLabel = "Midnight S2",
        startDate = 20260812,
        raids = {
            { name = "The Tidebound Grotto", instanceID = 2987 },
            { name = "The Venomous Abyss", instanceID = 3004 },
        },
        dungeons = {
            { name = "Altar of Fangs" },
            { name = "Den of Nalorakk" },
            { name = "Murder Row" },
            { name = "The Blinding Vale" },
            { name = "Voidscar Arena" },
            { name = "Kings' Rest" },
            { name = "Ruby Life Pools" },
            { name = "Temple of Sethraliss" },
        },
    },
    {
        id = "midnight-3",
        label = "Midnight Season 3",
        shortLabel = "Midnight S3",
        minInterface = 120200,
        raids = {
            { name = "The Worldcore", instanceID = 3051 },
            { name = "The Gearhold", instanceID = 3086 },
        },
        dungeons = {
            { name = "Iron Docks" },
            { name = "Magisters' Terrace" },
            { name = "Maisara Caverns" },
            { name = "Sanguine Depths" },
            { name = "The Stonecore" },
            { name = "The Underrot" },
            { name = "Thraegar's Stand" },
            { name = "Uldaman: Legacy of Tyr" },
        },
    },
}

local definitions = {}
local patchSeasonID = nil
local definitionsByID = {}
local seasonsByInstanceID = {}
local seasonsByInstanceName = {}
local dungeonSeasonsByName = {}

local function normalizeInstanceName(value)
    value = LV.Util:Trim(value):lower()
    value = value:gsub("\226\128\152", "'")
    value = value:gsub("\226\128\153", "'")
    value = value:gsub("[^%w]", "")
    return value
end

local gameInterface = GetBuildInfo and tonumber((select(4, GetBuildInfo()))) or 0
for _, definition in ipairs(allDefinitions) do
    -- Every ID stays known so data synced from a newer client is kept.
    definitionsByID[definition.id] = definition
    if gameInterface >= (definition.minInterface or 0) then
        definitions[#definitions + 1] = definition
        if definition.minInterface then
            patchSeasonID = definition.id
        end
    end
end

for _, definition in ipairs(definitions) do
    for _, raid in ipairs(definition.raids or {}) do
        seasonsByInstanceID[tonumber(raid.instanceID) or 0] = definition.id
        seasonsByInstanceName[normalizeInstanceName(raid.name)] = definition.id
    end
    for _, dungeon in ipairs(definition.dungeons or {}) do
        dungeonSeasonsByName[normalizeInstanceName(dungeon.name)] = definition.id
    end
end

local function dateKey(value)
    if type(value) ~= "table" then
        return nil
    end

    local year = tonumber(value.year)
    local month = tonumber(value.month)
    local day = tonumber(value.monthDay or value.day)
    if not year or not month or not day then
        return nil
    end
    return (year * 10000) + (month * 100) + day
end

local function currentDateKey()
    if C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime then
        local ok, current = pcall(C_DateAndTime.GetCurrentCalendarTime)
        local key = ok and dateKey(current) or nil
        if key then
            return key
        end
    end

    return dateKey(date("*t", LV.Util:Now())) or 0
end

local function timestampDateKey(timestamp)
    timestamp = tonumber(timestamp)
    if not timestamp or timestamp <= 0 then
        return nil
    end
    return dateKey(date("*t", timestamp))
end

function LV.Seasons:Definitions()
    return definitions
end

function LV.Seasons:Definition(seasonID)
    return definitionsByID[seasonID]
end

function LV.Seasons:IsSeasonID(seasonID)
    return definitionsByID[seasonID] ~= nil
end

function LV.Seasons:Label(seasonID)
    local definition = self:Definition(seasonID)
    return definition and definition.label or "Unknown Season"
end

function LV.Seasons:SeasonIDForDateKey(key)
    key = tonumber(key) or 0
    local seasonID = nil
    for _, definition in ipairs(definitions) do
        if definition.startDate and key >= definition.startDate then
            seasonID = definition.id
        else
            break
        end
    end
    return seasonID
end

function LV.Seasons:CurrentSeasonID()
    return patchSeasonID or self:SeasonIDForDateKey(currentDateKey()) or definitions[1].id
end

function LV.Seasons:SeasonIDForTimestamp(timestamp)
    local key = timestampDateKey(timestamp)
    return key and self:SeasonIDForDateKey(key) or nil
end

function LV.Seasons:TrackingSeasonID(cfg)
    if LV.Store then
        LV.Store:InitializeIfNeeded()
        local character = LV.Store.db and LV.Store.db.c
        local context = character and character.ui and character.ui.context
        local _, contextSeasonID = tostring(context or ""):match("^(%a+):(.+)$")
        if self:IsSeasonID(contextSeasonID) then
            return contextSeasonID
        end
    end
    return self:CurrentSeasonID()
end

function LV.Seasons:InstanceSeasonID(instanceID, instanceName)
    local byID = seasonsByInstanceID[tonumber(instanceID) or 0]
    if byID then
        return byID
    end
    return seasonsByInstanceName[normalizeInstanceName(instanceName)]
end

function LV.Seasons:IsKnownRaid(instanceID, instanceName)
    return self:InstanceSeasonID(instanceID, instanceName) ~= nil
end

function LV.Seasons:DungeonSeasonID(instanceName, timestamp)
    local byName = dungeonSeasonsByName[normalizeInstanceName(instanceName)]
    if byName then
        return byName
    end
    return self:SeasonIDForTimestamp(timestamp) or self:CurrentSeasonID()
end

function LV.Seasons:IsSeasonDungeon(seasonID, instanceName)
    return dungeonSeasonsByName[normalizeInstanceName(instanceName)] == seasonID
end

function LV.Seasons:IsKnownDungeon(instanceName)
    return dungeonSeasonsByName[normalizeInstanceName(instanceName)] ~= nil
end

function LV.Seasons:ContextValues()
    return {
        { value = self:CurrentSeasonID(), label = "Current Season" },
        { value = "all", label = "All" },
    }
end

function LV.Seasons:DungeonFilterValues(seasonID)
    seasonID = self:ResolveFilter(seasonID or "current")
    local values = { { value = "all", label = "All" } }
    local seen = {}

    local function appendDefinition(definition)
        for _, dungeon in ipairs((definition and definition.dungeons) or {}) do
            local name = LV.Util:Trim(dungeon.name)
            if name ~= "" and not seen[name] then
                seen[name] = true
                values[#values + 1] = { value = name, label = name }
            end
        end
    end

    if seasonID == "all" then
        for index = #definitions, 1, -1 do
            appendDefinition(definitions[index])
        end
    else
        appendDefinition(self:Definition(seasonID))
    end
    return values
end

function LV.Seasons:RaidSeasonID(guildKey, raid)
    if type(raid) ~= "table" then
        return nil
    end

    if self:IsSeasonID(raid.sea) then
        return raid.sea
    end

    local instanceName = ""
    if guildKey and raid.z and LV.Store and LV.Store.DictionaryValue then
        instanceName = LV.Store:DictionaryValue(guildKey, "s", raid.z)
    end
    return self:InstanceSeasonID(raid.iid, instanceName)
        or self:SeasonIDForTimestamp(raid.st)
end

function LV.Seasons:EventSeasonID(guildKey, record, row)
    if type(row) ~= "table" then
        return nil
    end

    local raid = row.sid and record and record.r and record.r[row.sid]
    local linkedSeason = self:RaidSeasonID(guildKey, raid)
    if linkedSeason then
        return linkedSeason
    end

    local instanceName = ""
    if guildKey and row.inst and LV.Store and LV.Store.DictionaryValue then
        instanceName = LV.Store:DictionaryValue(guildKey, "s", row.inst)
    end
    return self:InstanceSeasonID(row.iid, instanceName)
        or self:SeasonIDForTimestamp(row.ts)
end

function LV.Seasons:ResolveFilter(filter)
    if filter == "current" then
        return self:CurrentSeasonID()
    end
    return filter
end

function LV.Seasons:RaidMatchesFilter(guildKey, raid, filter)
    filter = self:ResolveFilter(filter or "current")
    if filter == "all" then
        return true
    end
    return self:RaidSeasonID(guildKey, raid) == filter
end

function LV.Seasons:EventMatchesFilter(guildKey, record, row, filter)
    filter = self:ResolveFilter(filter or "current")
    if filter == "all" then
        return true
    end
    return self:EventSeasonID(guildKey, record, row) == filter
end

function LV.Seasons:RaidMatchesRange(guildKey, raid, range, seasonFilter)
    if not self:RaidMatchesFilter(guildKey, raid, seasonFilter or "current") then
        return false
    end
    if type(range) == "number" then
        return (tonumber(raid and raid.st) or 0) >= LV.Util:Now() - (range * 30 * 86400)
    end

    range = range or "months:3"
    local months = tonumber(tostring(range):match("^months:(%d+)$"))
    if months then
        return (tonumber(raid and raid.st) or 0) >= LV.Util:Now() - (months * 30 * 86400)
    end

    local seasonID = tostring(range):match("^season:(.+)$")
    if seasonID then
        return self:RaidSeasonID(guildKey, raid) == seasonID
    end

    return range == "all"
end

function LV.Seasons:FilterValues(includeCurrent)
    local values = {}
    if includeCurrent then
        values[#values + 1] = {
            value = "current",
            label = "Current: " .. self:Label(self:CurrentSeasonID()),
        }
    end
    for _, definition in ipairs(definitions) do
        values[#values + 1] = { value = definition.id, label = definition.label }
    end
    values[#values + 1] = { value = "all", label = "All Seasons" }
    return values
end

function LV.Seasons:MeterRangeValues()
    local values = {}
    for month = 1, 6 do
        values[#values + 1] = {
            value = "months:" .. tostring(month),
            label = month == 1 and "Last 1 Month" or ("Last " .. tostring(month) .. " Months"),
        }
    end
    values[#values + 1] = { value = "all", label = "Entire Selected Season" }
    return values
end

function LV.Seasons:TrackingModeValues()
    local current = self:CurrentSeasonID()
    local values = {
        { value = "auto", label = "Automatic: " .. self:Label(current) },
    }
    for _, definition in ipairs(definitions) do
        values[#values + 1] = { value = definition.id, label = definition.label }
    end
    return values
end
