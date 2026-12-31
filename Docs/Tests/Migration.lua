-- LootViewerDB comes over to PopLootDB once, and is never lost if that fails.
local function eq(actual, expected, label)
    assert(actual == expected, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end
local function login(new, old, broken)
    -- Other tests leave a global PopLootDB behind; don't see it here.
    local env = setmetatable({}, { __index = function(_, key)
        if key ~= "PopLootDB" and key ~= "LootViewerDB" then return _G[key] end
    end })
    local handlers, state = {}, { loads = 0, prints = 0 }
    local LV = { modules = {}, name = "PopLoot", RegisterOptionalEvent = function() end }
    function LV:Print() state.prints = state.prints + 1 end
    function LV:RegisterEvent(event, handler)
        handlers[event] = handlers[event] or {}
        table.insert(handlers[event], handler)
    end
    local function fire(event, ...)
        for _, handler in ipairs(handlers[event] or {}) do handler(event, ...) end
    end
    local enabled = false
    env._G, env.PopLootDB = env, new
    env.C_AddOns = {
        IsAddOnLoaded = function() return false end,
        EnableAddOn = function(name) eq(name, "LootViewer", "Enabled addon"); enabled = true end,
        LoadAddOn = function(name)
            assert(enabled and name == "LootViewer")
            state.loads = state.loads + 1
            if broken then return false, broken end
            env.LootViewerDB = old
            fire("ADDON_LOADED", name)
            return true
        end,
    }
    for _, file in ipairs({ "Constants", "Util", "Migration", "Store" }) do
        setfenv(assert(loadfile("Core/" .. file .. ".lua")), env)("PopLoot", LV)
    end
    fire("ADDON_LOADED", "PopLoot")
    fire("PLAYER_LOGIN")
    state.LV, state.saved, state.old = LV, rawget(env, "PopLootDB"), rawget(env, "LootViewerDB")
    return state
end

local old = { v = 2, a = { autoPugRaids = true }, g = { ["us:sargeras:test"] = { v = 2, d = { n = { "Main-Sargeras" } } } } }
local first = login(nil, old)
eq(first.loads, 1, "Old addon loads once")
eq(first.LV.freshInstall, nil, "An upgrade is not a new install")
eq(first.saved.a.autoPugRaids, true, "Account settings")
eq(first.saved.g["us:sargeras:test"].d.n[1], "Main-Sargeras", "Guild history")
eq(first.LV.Store.db, first.saved, "The store uses the saved table")
first.saved.g["us:sargeras:test"].d.n[1] = "Changed"
eq(old.g["us:sargeras:test"].d.n[1], "Main-Sargeras", "The old data is left alone")
local second = login(first.saved, old)
eq(second.loads, 0, "Never loaded again")
eq(second.saved.g["us:sargeras:test"].d.n[1], "Changed", "New data wins")

local fresh = login(nil, nil)
eq(fresh.LV.freshInstall, true, "New install")
eq(type(fresh.saved.g), "table", "New install gets a database")
eq(fresh.prints, 0, "New install has no warning")

local failed = login(nil, old, "MISSING")
eq(failed.saved, nil, "Nothing is saved over the old data")
eq(type(failed.LV.Store.db.a), "table", "The addon still works")
eq(failed.prints, 1, "Warns")
eq(login(failed.saved, old).saved.a.autoPugRaids, true, "Retried next login")
print("PASS: LootViewer data comes over once, and a failed load is retried")
