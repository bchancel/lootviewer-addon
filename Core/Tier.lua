local _, LV = ...

LV.Tier = {}

local seasonID = "midnight-2"

local tokenTypes = {
    { id = "curio", label = "Unclassified Curio", family = "Class Unknown" },
    { id = "cloth", label = "Cloth", family = "Venomwoven" },
    { id = "leather", label = "Leather", family = "Venomcured" },
    { id = "mail", label = "Mail", family = "Venomcast" },
    { id = "plate", label = "Plate", family = "Venomforged" },
}

local armorTypeByClass = {
    DEATHKNIGHT = "plate",
    DEMONHUNTER = "leather",
    DRUID = "leather",
    EVOKER = "mail",
    HUNTER = "mail",
    MAGE = "cloth",
    MONK = "leather",
    PALADIN = "plate",
    PRIEST = "cloth",
    ROGUE = "leather",
    SHAMAN = "mail",
    WARLOCK = "cloth",
    WARRIOR = "plate",
}

-- The Venomous Abyss uses one base item ID per token across raid difficulties.
-- The loot row's difficulty ID identifies Raid Finder, Normal, Heroic, or Mythic.
local tokens = {
    { itemID = 270909, name = "Slumbering Coil Curio", type = "curio", slot = "Any" },

    { itemID = 270914, name = "Venomwoven Effigy", type = "cloth", slot = "Head" },
    { itemID = 270926, name = "Venomwoven Icon", type = "cloth", slot = "Chest" },
    { itemID = 270910, name = "Venomwoven Idol", type = "cloth", slot = "Hands" },
    { itemID = 270918, name = "Venomwoven Relic", type = "cloth", slot = "Legs" },
    { itemID = 270922, name = "Venomwoven Remnant", type = "cloth", slot = "Shoulders" },

    { itemID = 270915, name = "Venomcured Effigy", type = "leather", slot = "Head" },
    { itemID = 270927, name = "Venomcured Icon", type = "leather", slot = "Chest" },
    { itemID = 270911, name = "Venomcured Idol", type = "leather", slot = "Hands" },
    { itemID = 270919, name = "Venomcured Relic", type = "leather", slot = "Legs" },
    { itemID = 270923, name = "Venomcured Remnant", type = "leather", slot = "Shoulders" },

    { itemID = 270916, name = "Venomcast Effigy", type = "mail", slot = "Head" },
    { itemID = 270928, name = "Venomcast Icon", type = "mail", slot = "Chest" },
    { itemID = 270912, name = "Venomcast Idol", type = "mail", slot = "Hands" },
    { itemID = 270920, name = "Venomcast Relic", type = "mail", slot = "Legs" },
    { itemID = 270924, name = "Venomcast Remnant", type = "mail", slot = "Shoulders" },

    { itemID = 270917, name = "Venomforged Effigy", type = "plate", slot = "Head" },
    { itemID = 270929, name = "Venomforged Icon", type = "plate", slot = "Chest" },
    { itemID = 270913, name = "Venomforged Idol", type = "plate", slot = "Hands" },
    { itemID = 270921, name = "Venomforged Relic", type = "plate", slot = "Legs" },
    { itemID = 270925, name = "Venomforged Remnant", type = "plate", slot = "Shoulders" },
}

-- Patch 12.2.0, The Worldcore. These also share one base item ID per token
-- across Raid Finder, Normal, Heroic, and Mythic.
local season3TokenTypes = {
    { id = "curio", label = "Unclassified Curio", family = "Class Unknown" },
    { id = "cloth", label = "Cloth", family = "Orderwoven" },
    { id = "leather", label = "Leather", family = "Ordercured" },
    { id = "mail", label = "Mail", family = "Ordercast" },
    { id = "plate", label = "Plate", family = "Orderforged" },
}

local season3Tokens = {
    { itemID = 281870, name = "Aberrant Titan Curio", type = "curio", slot = "Any" },

    { itemID = 281875, name = "Orderwoven Matrix", type = "cloth", slot = "Head" },
    { itemID = 281887, name = "Orderwoven Schematic", type = "cloth", slot = "Chest" },
    { itemID = 281871, name = "Orderwoven Framework", type = "cloth", slot = "Hands" },
    { itemID = 281879, name = "Orderwoven Configuration", type = "cloth", slot = "Legs" },
    { itemID = 281883, name = "Orderwoven Blueprint", type = "cloth", slot = "Shoulders" },

    { itemID = 281876, name = "Ordercured Matrix", type = "leather", slot = "Head" },
    { itemID = 281888, name = "Ordercured Schematic", type = "leather", slot = "Chest" },
    { itemID = 281872, name = "Ordercured Framework", type = "leather", slot = "Hands" },
    { itemID = 281880, name = "Ordercured Configuration", type = "leather", slot = "Legs" },
    { itemID = 281884, name = "Ordercured Blueprint", type = "leather", slot = "Shoulders" },

    { itemID = 281877, name = "Ordercast Matrix", type = "mail", slot = "Head" },
    { itemID = 281889, name = "Ordercast Schematic", type = "mail", slot = "Chest" },
    { itemID = 281873, name = "Ordercast Framework", type = "mail", slot = "Hands" },
    { itemID = 281881, name = "Ordercast Configuration", type = "mail", slot = "Legs" },
    { itemID = 281885, name = "Ordercast Blueprint", type = "mail", slot = "Shoulders" },

    { itemID = 281878, name = "Orderforged Matrix", type = "plate", slot = "Head" },
    { itemID = 281890, name = "Orderforged Schematic", type = "plate", slot = "Chest" },
    { itemID = 281874, name = "Orderforged Framework", type = "plate", slot = "Hands" },
    { itemID = 281882, name = "Orderforged Configuration", type = "plate", slot = "Legs" },
    { itemID = 281886, name = "Orderforged Blueprint", type = "plate", slot = "Shoulders" },
}

local seasonCatalogs = {
    [seasonID] = {
        types = tokenTypes,
        tokens = tokens,
    },
    ["midnight-3"] = {
        types = season3TokenTypes,
        tokens = season3Tokens,
    },
}

local typesBySeasonID = {}
local tokensByItemID = {}

for catalogSeasonID, catalog in pairs(seasonCatalogs) do
    typesBySeasonID[catalogSeasonID] = {}
    for _, definition in ipairs(catalog.types or {}) do
        typesBySeasonID[catalogSeasonID][definition.id] = definition
    end
    for _, token in ipairs(catalog.tokens or {}) do
        token.seasonID = catalogSeasonID
        tokensByItemID[token.itemID] = token
    end
end

function LV.Tier:HasDefinitions(selectedSeasonID)
    return seasonCatalogs[selectedSeasonID] ~= nil
end

function LV.Tier:Types(selectedSeasonID)
    local catalog = seasonCatalogs[selectedSeasonID]
    return catalog and catalog.types or {}
end

function LV.Tier:Type(selectedSeasonID, typeID)
    return typesBySeasonID[selectedSeasonID] and typesBySeasonID[selectedSeasonID][typeID]
end

function LV.Tier:TypeValues(selectedSeasonID)
    if not self:HasDefinitions(selectedSeasonID) then
        return {}
    end

    local values = {
        { value = "all", label = "All Tier Types" },
    }
    for _, definition in ipairs(self:Types(selectedSeasonID)) do
        if definition.id ~= "curio" then
            values[#values + 1] = {
                value = definition.id,
                label = definition.label .. " - " .. definition.family,
            }
        end
    end
    return values
end

function LV.Tier:Token(itemID)
    return tokensByItemID[tonumber(itemID) or 0]
end

function LV.Tier:TokenForRow(guildKey, row)
    if type(row) ~= "table" then
        return nil
    end

    local itemID = tonumber(row.itemID)
    if not itemID and guildKey and row.item and LV.Store and LV.Store.DictionaryValue then
        local itemKey = LV.Store:DictionaryValue(guildKey, "i", row.item)
        itemID = LV.Util:ItemID(itemKey)
    end
    return self:Token(itemID)
end

function LV.Tier:GroupTypeForRow(guildKey, row, token)
    token = token or self:TokenForRow(guildKey, row)
    if not token or token.type ~= "curio" then
        return token and token.type or nil
    end

    local classToken = LV.Store:PlayerClass(guildKey, row and row.p)
    if LV.Util:IsBlank(classToken) and row and row.cls then
        classToken = LV.Store:DictionaryValue(guildKey, "s", row.cls)
    end
    classToken = tostring(classToken or ""):upper():gsub("[^A-Z]", "")
    return armorTypeByClass[classToken] or "curio"
end
