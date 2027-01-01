local _, LV = ...

LV.UI = {}
LV.modules.UI = LV.UI

local HISTORY_PAGE_SIZE = 15
local RAID_HISTORY_GUILD_FILTER = "__guild_raids__"

local difficultyLabels = {
    [14] = "Normal",
    [15] = "Heroic",
    [16] = "Mythic",
    [17] = "Raid Finder",
    [250] = "Raid Finder",
}

local raidDifficultyThresholds = {
    { value = "lfr", label = "LFR", abbreviation = "L", rank = 1, bucket = "lfr" },
    { value = "normal", label = "Normal", abbreviation = "N", rank = 2, bucket = "normal" },
    { value = "heroic", label = "Heroic", abbreviation = "H", rank = 3, bucket = "heroic" },
    { value = "mythic", label = "Mythic", abbreviation = "M", rank = 4, bucket = "mythic" },
}

local raidDifficultyRankByAbbreviation = { L = 1, N = 2, H = 3, M = 4 }
local difficultyChipColors = {
    lfr = { 0.46, 0.48, 0.52, 1 },
    normal = { 0.243, 0.620, 0.431, 1 },
    heroic = { 0.247, 0.498, 0.816, 1 },
    mythic = { 0.604, 0.353, 0.839, 1 },
}
local raidDifficultyRankByValue = { lfr = 1, normal = 2, heroic = 3, mythic = 4 }

local lootRollVisuals = {
    need = { label = "Need", atlas = "lootroll-rollicon-yourolled-need" },
    greed = { label = "Greed", atlas = "lootroll-rollicon-yourolled-greed" },
    transmog = { label = "Transmog", atlas = "lootroll-rollicon-yourolled-transmog" },
}
local lootRollGroupOrder = { "need", "greed", "transmog" }
local unknownLootRollTexture = "Interface\\Icons\\INV_Misc_Dice_01"

local SIDEBAR_WIDTH = 220

local pageDefinitions = {
    config = {
        label = "Configuration",
        hint = "Guild raid tracking, timing, and raid-team settings.",
        icon = "gear",
    },
    attendance = {
        label = "Raid History",
        hint = "Raid nights and the attendance recorded for each player.",
        icon = "calendar",
        context = "raid",
    },
    roster = {
        label = "Roster",
        hint = "Raid-team roles and expected attendance.",
        icon = "users",
        context = "raid",
    },
    meter = {
        label = "Attendance",
        hint = "Scrollable attendance totals across recent raid nights.",
        icon = "meter",
        context = "raid",
    },
    history = {
        label = "Loot History",
        hint = "Recent loot, season tier tokens, trades, and excluded items.",
        icon = "chest",
        context = "raid",
    },
    dungeonHistory = {
        label = "Loot History",
        hint = "Dungeon loot history and distribution.",
        icon = "key",
        context = "dungeon",
    },
    sync = {
        label = "Sync",
        hint = "Compare raid lists and import only the missing raids you select.",
        icon = "sync",
    },
}

local pageOrder = { "config", "roster", "attendance", "meter", "history", "dungeonHistory", "sync" }

local attendanceStatusValues = {
    { value = "here", label = "Here" },
    { value = "bench", label = "Standby" },
    { value = "late", label = "Late" },
    { value = "out", label = "Out" },
    { value = "noshow", label = "NoShow" },
}

local rosterTagValues = {
    { value = "guild", label = "Main (Default)" },
    { value = "alt", label = "Alt" },
    { value = "pug", label = "Pug" },
}

local teamRosterRoleValues = {
    { value = "", label = "Select role" },
    { value = "tank", label = "Tank" },
    { value = "healer", label = "Healer" },
    { value = "melee", label = "Melee" },
    { value = "ranged", label = "Ranged" },
}

local teamRosterSecondaryRoleValues = {
    { value = "", label = "None" },
    { value = "tank", label = "Tank" },
    { value = "healer", label = "Healer" },
    { value = "melee", label = "Melee" },
    { value = "ranged", label = "Ranged" },
}

local teamRosterTypeValues = {
    { value = "raider", label = "Raider" },
    { value = "trial", label = "Trial" },
    { value = "helper", label = "Helper" },
    { value = "social", label = "Social" },
}

local rosterInviteFilterValues = {
    { value = "raiders", label = "Raiders+" },
    { value = "trials", label = "Trials+" },
    { value = "helpers", label = "Helpers+" },
    { value = "all", label = "All" },
}

local teamRosterTypeLabels = {
    raider = "Raider",
    trial = "Trial",
    helper = "Helper",
    social = "Social",
}

local teamRosterTypeIcons = {
    raider = "Interface\\Icons\\Achievement_Dungeon_GloryoftheHero",
    trial = "Interface\\Icons\\INV_Misc_ScrollUnrolled03",
    helper = "Interface\\Icons\\Achievement_GuildPerk_EverybodysFriend",
    social = "Interface\\Icons\\UI_Chat",
}
local teamRosterAltIcon = "Interface\\Icons\\Spell_Magic_LesserInvisibilty"

local teamRosterRoleOrder = { "tank", "healer", "melee", "ranged", "helper", "unassigned" }
local teamRosterRoleLabels = {
    tank = "Tanks",
    healer = "Healers",
    melee = "Melee",
    ranged = "Ranged",
    helper = "Helpers",
    unassigned = "Unassigned",
}

local classValues = {
    { value = "", label = "Class" },
    { value = "DEATHKNIGHT", label = "Death Knight" },
    { value = "DEMONHUNTER", label = "Demon Hunter" },
    { value = "DRUID", label = "Druid" },
    { value = "EVOKER", label = "Evoker" },
    { value = "HUNTER", label = "Hunter" },
    { value = "MAGE", label = "Mage" },
    { value = "MONK", label = "Monk" },
    { value = "PALADIN", label = "Paladin" },
    { value = "PRIEST", label = "Priest" },
    { value = "ROGUE", label = "Rogue" },
    { value = "SHAMAN", label = "Shaman" },
    { value = "WARLOCK", label = "Warlock" },
    { value = "WARRIOR", label = "Warrior" },
}

local meterColors = {
    prejoin = { 0.145, 0.180, 0.208, 1 },
    here = { 0.243, 0.620, 0.431, 1 },
    late = { 0.839, 0.651, 0.271, 1 },
    out = { 0.816, 0.478, 0.259, 1 },
    noshow = { 0.788, 0.329, 0.353, 1 },
    empty = { 0.039, 0.055, 0.067, 1 },
}

local raidReasonLabels = {
    auto_scheduled = "Scheduled",
    auto_pug = "Pug",
    prompt = "Scheduled",
    adhoc = "Ad hoc",
    slash = "Manual",
}

local detailStatusColors = {
    prejoin = meterColors.prejoin,
    here = meterColors.here,
    bench = meterColors.here,
    late = meterColors.late,
    out = meterColors.out,
    noshow = meterColors.noshow,
    empty = meterColors.empty,
}

local function compareText(a, b)
    return tostring(a or ""):lower() < tostring(b or ""):lower()
end

local function containsValue(values, value)
    for _, item in ipairs(values or {}) do
        if item.value == value then
            return true
        end
    end
    return false
end

local function popupEditBox(dialog)
    return dialog and (dialog.editBox or dialog.EditBox)
end

local function addonVersion()
    local getter = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    if type(getter) == "function" then
        local ok, version = pcall(getter, LV.name, "Version")
        if ok and type(version) == "string" and version ~= "" then
            return version
        end
    end
    return LV.version
end

local function windowState()
    LV.Store:InitializeIfNeeded()
    local character = LV.Store.db.c
    character.ui = type(character.ui) == "table" and character.ui or {}
    character.ui.window = type(character.ui.window) == "table" and character.ui.window or {}
    local state = character.ui.window
    state.width = math.max(1040, math.min(1700, tonumber(state.width) or 1040))
    state.height = math.max(700, math.min(1050, tonumber(state.height) or 700))
    state.point = state.point or "CENTER"
    state.relativePoint = state.relativePoint or "CENTER"
    state.x = tonumber(state.x) or 0
    state.y = tonumber(state.y) or 0
    return state
end

function LV.UI:HistoryFilterPreference(key, fallback)
    LV.Store:InitializeIfNeeded()
    LV.Store.db.c.ui = type(LV.Store.db.c.ui) == "table" and LV.Store.db.c.ui or {}
    local ui = LV.Store.db.c.ui
    ui.lootFilters = type(ui.lootFilters) == "table" and ui.lootFilters or {}
    local value = ui.lootFilters[key]
    return value ~= nil and value or fallback
end

function LV.UI:SetHistoryFilterPreference(key, value)
    LV.Store:InitializeIfNeeded()
    LV.Store.db.c.ui = type(LV.Store.db.c.ui) == "table" and LV.Store.db.c.ui or {}
    local ui = LV.Store.db.c.ui
    ui.lootFilters = type(ui.lootFilters) == "table" and ui.lootFilters or {}
    ui.lootFilters[key] = value
end

local function saveWindowPosition(frame, state)
    local point, _, relativePoint, x, y = frame:GetPoint(1)
    state.point = point or "CENTER"
    state.relativePoint = relativePoint or state.point
    state.x = tonumber(x) or 0
    state.y = tonumber(y) or 0
end

function LV.UI:ContextValue()
    LV.Store:InitializeIfNeeded()
    LV.Store.db.c.ui = type(LV.Store.db.c.ui) == "table" and LV.Store.db.c.ui or {}
    local ui = LV.Store.db.c.ui
    local currentSeasonID = LV.Seasons:CurrentSeasonID()
    ui.context = ui.context or ("raid:" .. currentSeasonID)
    local contentType, seasonID = tostring(ui.context):match("^(%a+):(.+)$")
    local dungeonEnabled = LV.Store:AccountConfig().dungeonLogging == true
    if (contentType ~= "raid" and contentType ~= "dungeon")
        or (contentType == "dungeon" and not dungeonEnabled) then
        contentType = "raid"
    end
    if seasonID ~= "all" and seasonID ~= currentSeasonID then
        seasonID = currentSeasonID
    end
    ui.context = contentType .. ":" .. seasonID
    return ui.context
end

function LV.UI:SetContextValue(value)
    LV.Store:InitializeIfNeeded()
    LV.Store.db.c.ui = type(LV.Store.db.c.ui) == "table" and LV.Store.db.c.ui or {}
    LV.Store.db.c.ui.context = value
end

function LV.UI:ContextParts()
    local contentType, seasonID = self:ContextValue():match("^(%a+):(.+)$")
    return contentType or "raid", seasonID or LV.Seasons:CurrentSeasonID()
end

function LV.UI:IsDungeonContext()
    return self:ContextParts() == "dungeon"
end

function LV.UI:SelectedSeasonFilter()
    local _, seasonID = self:ContextParts()
    return seasonID
end

function LV.UI:SetSelectedSeasonFilter(seasonID)
    local contentType = self:ContextParts()
    seasonID = seasonID == "all" and "all" or LV.Seasons:CurrentSeasonID()
    self:SetContextValue(contentType .. ":" .. seasonID)
end

function LV.UI:ResetSeasonOnOpen()
    local contentType = self:ContextParts()
    self:SetContextValue(contentType .. ":" .. LV.Seasons:CurrentSeasonID())
    if self.contextSelector and self.contextSelector.Refresh then
        self.contextSelector:Refresh()
    end
end

function LV.UI:RebuildContextSelector()
    if not self.nav then
        return
    end
    if self.contextSelector then
        self.contextSelector:Hide()
    end
    local values = LV.Seasons:ContextValues()
    local selector = LV.Widgets:Dropdown(self.nav, values, function()
        return self:SelectedSeasonFilter()
    end, function(value)
        self:SetSelectedSeasonFilter(value)
        self.historyView = "recent"
        self.historyOffset = 0
        self:Refresh()
    end, SIDEBAR_WIDTH - 28)
    selector:SetPoint("TOPLEFT", 14, -66)
    self.contextSelector = selector
end

function LV.UI:Toggle()
    self:Ensure()
    if self.frame:IsShown() then
        self.frame:Hide()
    else
        self:ResetSeasonOnOpen()
        self.frame:Show()
        self:Refresh()
    end
end

function LV.UI:Ensure()
    if self.frame then
        return
    end

    local state = windowState()
    local frame = CreateFrame("Frame", "LootViewerFrame", UIParent, "BackdropTemplate")
    frame:SetSize(state.width, state.height)
    frame:SetPoint(state.point, UIParent, state.relativePoint, state.x, state.y)
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:SetFrameLevel(1000)
    frame:SetToplevel(true)
    frame:SetClampedToScreen(false)
    frame:SetMovable(true)
    frame:SetResizable(true)
    if frame.SetResizeBounds then
        frame:SetResizeBounds(1040, 700, 1700, 1050)
    else
        frame:SetMinResize(1040, 700)
        frame:SetMaxResize(1700, 1050)
    end
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(selfFrame)
        if InCombatLockdown and InCombatLockdown() then
            return
        end
        selfFrame:StartMoving()
    end)
    frame:SetScript("OnDragStop", function(selfFrame)
        selfFrame:StopMovingOrSizing()
        saveWindowPosition(selfFrame, state)
    end)
    frame:SetScript("OnMouseDown", function(self)
        self:Raise()
    end)
    frame:SetScript("OnShow", function(self)
        self:Raise()
    end)
    frame:SetScript("OnHide", function()
        self.lootExclusionPromptAccepted = nil
        self.editingRaidID = nil
        self.pugEditRaidID = nil
        if self.adHocPanel then
            self.adHocPanel:Hide()
        end
        if self.confirmationModal then
            self.confirmationModal:Hide()
        end
        if self.textEntryModal then
            self.textEntryModal:Hide()
        end
        if self.rosterStringModal then
            self.rosterStringModal:Hide()
        end
        if self.lootDistributionModal then
            self.lootDistributionModal:Hide()
        end
        if self.lootItemActionModal then
            self.lootItemActionModal:Hide()
        end
        if self.syncComparisonModal then
            self.syncComparisonModal:Hide()
        end
        if self.teamConfigLayer then
            self.teamConfigLayer:Hide()
        end
    end)
    frame:Hide()
    LV.Widgets:ApplyBackdrop(frame, LV.Widgets.colors.canvas, LV.Widgets.colors.borderStrong)

    local nav = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    nav:SetPoint("TOPLEFT", 1, -1)
    nav:SetPoint("BOTTOMLEFT", 1, 1)
    nav:SetWidth(SIDEBAR_WIDTH)
    nav:SetFrameLevel(frame:GetFrameLevel() + 10)
    LV.Widgets:ApplyBackdrop(nav, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.transparent)
    local navEdge = LV.Widgets:Line(nav, 1, LV.Widgets.colors.border)
    navEdge:ClearAllPoints()
    navEdge:SetPoint("TOPRIGHT")
    navEdge:SetPoint("BOTTOMRIGHT")
    navEdge:SetWidth(1)

    -- Brand mark: an accent ring with a short monogram.
    local brandMark = CreateFrame("Frame", nil, nav)
    brandMark:SetSize(32, 32)
    brandMark:SetPoint("TOPLEFT", 16, -18)
    local ringMask = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
    local function ringDisc(size, color, layer)
        local disc = brandMark:CreateTexture(nil, layer)
        disc:SetTexture("Interface\\Buttons\\WHITE8x8")
        disc:SetSize(size, size)
        disc:SetPoint("CENTER")
        disc:SetVertexColor(unpack(color))
        local mask = brandMark:CreateMaskTexture()
        mask:SetTexture(ringMask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(disc)
        disc:AddMaskTexture(mask)
        return disc
    end
    ringDisc(32, LV.Widgets.colors.accent, "BACKGROUND")
    ringDisc(28, LV.Widgets.colors.canvasAlt, "BORDER")
    local brandLetters = brandMark:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    brandLetters:SetText("PL")
    brandLetters:SetPoint("CENTER", 0, 0)
    brandLetters:SetTextColor(unpack(LV.Widgets.colors.accentBright))

    local brandText = LV.Widgets:Text(nav, "PopLoot", "large")
    brandText:SetPoint("TOPLEFT", brandMark, "TOPRIGHT", 10, 1)
    brandText:SetTextColor(unpack(LV.Widgets.colors.text))
    local brandGuild = nav:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    brandGuild:SetPoint("TOPLEFT", brandText, "BOTTOMLEFT", 0, -2)
    brandGuild:SetWidth(SIDEBAR_WIDTH - 70)
    brandGuild:SetJustifyH("LEFT")
    brandGuild:SetWordWrap(false)
    brandGuild:SetTextColor(unpack(LV.Widgets.colors.textMuted))
    brandGuild:SetText("")

    -- One compact row of global actions above the status line.
    local footerLine = LV.Widgets:Line(nav, 1, LV.Widgets.colors.border)
    footerLine:SetPoint("BOTTOMLEFT", 0, 66)
    footerLine:SetPoint("BOTTOMRIGHT", -1, 66)

    local adHocAction = LV.Widgets:Button(nav, "Ad Hoc", 92, 26, function()
        self:ToggleAdHocPanel()
    end)
    adHocAction:SetPoint("BOTTOMLEFT", 14, 30)
    LV.Widgets:SetTooltip(adHocAction, "Configure and start an ad hoc raid.")

    local extendAction = LV.Widgets:Button(nav, "Extend Last", 92, 26, function()
        local extended = LV.Raid:ExtendMostRecentSession(tonumber(self.adHocHours) or 3)
        if extended then
            self.currentTab = "attendance"
            self.attendanceSelectedRaid = extended.id
            self.editingRaidID = nil
            self:Refresh()
        end
    end)
    extendAction:SetPoint("LEFT", adHocAction, "RIGHT", 6, 0)
    LV.Widgets:SetTooltip(extendAction, "Reactivate and extend the most recent raid.")

    local statusDot = nav:CreateTexture(nil, "ARTWORK")
    statusDot:SetTexture("Interface\\Buttons\\WHITE8x8")
    statusDot:SetSize(6, 6)
    statusDot:SetPoint("BOTTOMLEFT", 16, 14)
    local statusDotMask = nav:CreateMaskTexture()
    statusDotMask:SetTexture(ringMask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    statusDotMask:SetAllPoints(statusDot)
    statusDot:AddMaskTexture(statusDotMask)
    local statusText = nav:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    statusText:SetPoint("LEFT", statusDot, "RIGHT", 6, 0)
    statusText:SetJustifyH("LEFT")
    statusText:SetWordWrap(false)
    statusText:SetWidth(120)
    local footer = nav:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    footer:SetText("v" .. tostring(addonVersion() or ""))
    footer:SetPoint("BOTTOMRIGHT", -14, 12)
    footer:SetTextColor(unpack(LV.Widgets.colors.textMuted))

    local content = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    content:SetPoint("TOPLEFT", nav, "TOPRIGHT", 0, 0)
    content:SetPoint("BOTTOMRIGHT", -1, 1)
    content:SetFrameLevel(frame:GetFrameLevel() + 10)
    content._lvTrackDirect = true
    LV.Widgets:ApplyBackdrop(content, LV.Widgets.colors.canvas, LV.Widgets.colors.transparent)

    local header = CreateFrame("Frame", nil, content)
    header:SetPoint("TOPLEFT")
    header:SetPoint("TOPRIGHT")
    header:SetHeight(84)
    header._lvPersistent = true

    -- A soft accent gradient fading from the top-left of the header.
    local glow = header:CreateTexture(nil, "BACKGROUND")
    glow:SetTexture("Interface\\Buttons\\WHITE8x8")
    glow:SetPoint("TOPLEFT")
    glow:SetPoint("BOTTOMLEFT")
    glow:SetWidth(420)
    if glow.SetGradient and CreateColor then
        local accent = LV.Widgets.colors.accent
        glow:SetGradient("HORIZONTAL", CreateColor(accent[1], accent[2], accent[3], 0.10),
            CreateColor(accent[1], accent[2], accent[3], 0))
    else
        glow:SetVertexColor(unpack(LV.Widgets.colors.accentGlow))
    end

    local pageTitle = LV.Widgets:Text(header, "Configuration", "large")
    pageTitle:SetPoint("TOPLEFT", 24, -18)
    local pageHint = LV.Widgets:Text(header, pageDefinitions.config.hint)
    pageHint:SetPoint("TOPLEFT", pageTitle, "BOTTOMLEFT", 0, -6)
    pageHint:SetWidth(700)
    pageHint:SetWordWrap(false)
    pageHint:SetTextColor(unpack(LV.Widgets.colors.muted))
    local headerDivider = LV.Widgets:Line(header, 1, LV.Widgets.colors.border)
    headerDivider:SetPoint("BOTTOMLEFT")
    headerDivider:SetPoint("BOTTOMRIGHT")

    local close = LV.Widgets:IconButton(header, "close", 30, 30, function()
        frame:Hide()
    end)
    close:SetPoint("TOPRIGHT", -12, -12)
    LV.Widgets:SetTooltip(close, "Close")

    local headerStats = CreateFrame("Frame", nil, header)
    headerStats:SetPoint("TOPRIGHT", close, "TOPLEFT", -10, -2)
    headerStats:SetSize(1, 40)
    headerStats.cells = {}

    local function navHeading(text)
        local heading = nav:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        heading:SetText(string.upper(text))
        heading:SetTextColor(unpack(LV.Widgets.colors.sectionTitle))
        heading:SetJustifyH("LEFT")
        return heading
    end
    local raidNavHeader = navHeading("Raids")
    local dungeonNavHeader = navHeading("Dungeons")
    local addonNavHeader = navHeading("Addon")

    local resizeHandle = CreateFrame("Button", nil, frame)
    resizeHandle:SetSize(18, 18)
    resizeHandle:SetPoint("BOTTOMRIGHT", -3, 3)
    resizeHandle:SetFrameLevel(frame:GetFrameLevel() + 80)
    local resizeGlyph = LV.Widgets:Glyph(resizeHandle, "resize", 14, LV.Widgets.colors.borderStrong)
    resizeGlyph:SetPoint("CENTER")
    resizeHandle:SetScript("OnEnter", function()
        resizeGlyph:SetColor(LV.Widgets.colors.textMuted)
    end)
    resizeHandle:SetScript("OnLeave", function()
        resizeGlyph:SetColor(LV.Widgets.colors.borderStrong)
    end)
    resizeHandle:SetScript("OnMouseDown", function(_, mouseButton)
        if mouseButton ~= "LeftButton" or (InCombatLockdown and InCombatLockdown()) then
            return
        end
        frame.isResizing = true
        frame:StartSizing("BOTTOMRIGHT")
    end)
    resizeHandle:SetScript("OnMouseUp", function()
        if not frame.isResizing then
            return
        end
        frame:StopMovingOrSizing()
        frame.isResizing = false
        state.width = math.floor(frame:GetWidth() + 0.5)
        state.height = math.floor(frame:GetHeight() + 0.5)
        self:Refresh()
    end)

    self.frame = frame
    self.nav = nav
    self.content = content
    self.pageTitle = pageTitle
    self.pageHint = pageHint
    self.currentTab = "attendance"
    self.navButtons = {}
    self.adHocAction = adHocAction
    self.extendAction = extendAction
    self.raidNavHeader = raidNavHeader
    self.dungeonNavHeader = dungeonNavHeader
    self.addonNavHeader = addonNavHeader
    self.brandGuild = brandGuild
    self.pageHeaderFrame = header
    self.headerStats = headerStats
    self.headerClose = close
    self.statusDot = statusDot
    self.statusText = statusText

    for index, key in ipairs(pageOrder) do
        self:BuildNavButton(key, pageDefinitions[key], index)
    end
    self:RebuildContextSelector()
    self:RefreshNavigation()

    frame:SetScript("OnSizeChanged", function(_, width, height)
        state.width = math.floor((tonumber(width) or frame:GetWidth()) + 0.5)
        state.height = math.floor((tonumber(height) or frame:GetHeight()) + 0.5)
    end)
end

function LV.UI:BuildNavButton(tab, definition, index)
    local button = LV.Widgets:NavigationButton(self.nav, definition.label, definition.icon, SIDEBAR_WIDTH - 1, 32, function()
        self:SwitchTab(tab)
    end)
    self.navButtons[tab] = button
end

function LV.UI:RefreshNavigation()
    local dungeonEnabled = LV.Store:AccountConfig().dungeonLogging == true
    local guildKey = LV.Guild:CurrentKey()
    local record = guildKey and LV.Store:GuildRecord(guildKey)
    local canManageRoster, isRosterMember = self:TeamRosterAccess(guildKey, record)
    local rosterVisible = record and #(record.cfg.teams or {}) > 0
        and (canManageRoster or isRosterMember) or false
    if self.currentTab == "dungeonHistory" and not dungeonEnabled then
        self.currentTab = "history"
        self:SetContextValue("raid:" .. self:SelectedSeasonFilter())
    end
    if self.currentTab == "roster" and not rosterVisible then
        self.currentTab = "attendance"
    end

    local visibleOrder = { "config", "attendance", "meter", "history", "sync" }
    if rosterVisible then
        table.insert(visibleOrder, 3, "roster")
    end
    if dungeonEnabled then
        table.insert(visibleOrder, 5, "dungeonHistory")
    end
    local visible = {}
    for _, key in ipairs(visibleOrder) do
        visible[key] = true
    end
    for key, button in pairs(self.navButtons or {}) do
        button:SetShown(visible[key] == true)
    end

    -- Sections stack from the top: Raids, Dungeons, then addon pages.
    local y = -112
    local function placeHeader(heading, shown)
        heading:ClearAllPoints()
        heading:SetShown(shown)
        if shown then
            heading:SetPoint("TOPLEFT", 16, y)
            y = y - 18
        end
    end
    local function placeButton(key)
        local button = self.navButtons[key]
        button:ClearAllPoints()
        if visible[key] then
            button:SetPoint("TOPLEFT", 0, y)
            y = y - 32
        end
    end

    placeHeader(self.raidNavHeader, true)
    for _, key in ipairs({ "roster", "attendance", "meter", "history" }) do
        placeButton(key)
    end
    y = y - 12
    placeHeader(self.dungeonNavHeader, dungeonEnabled)
    if dungeonEnabled then
        placeButton("dungeonHistory")
        y = y - 12
    end
    placeHeader(self.addonNavHeader, true)
    placeButton("config")
    placeButton("sync")
end

function LV.UI:RefreshStatusLine()
    if not self.statusText then
        return
    end
    local session = LV.Raid and LV.Raid.GetActiveSession and LV.Raid:GetActiveSession()
    if session then
        local guildInfo = LV.Guild:CurrentInfo()
        local teamName = guildInfo and self:RaidTeamName(guildInfo.key, session) or "Raid"
        self.statusText:SetText("Tracking " .. tostring(teamName or "raid"))
        self.statusText:SetTextColor(unpack(LV.Widgets.colors.accentBright))
        self.statusDot:SetVertexColor(unpack(LV.Widgets.colors.accent))
    else
        self.statusText:SetText("No active raid")
        self.statusText:SetTextColor(unpack(LV.Widgets.colors.textMuted))
        self.statusDot:SetVertexColor(unpack(LV.Widgets.colors.textMuted))
    end
end

function LV.UI:ShowTextEntryDialog(options)
    options = options or {}
    local layer = self.textEntryModal
    if not layer then
        layer = CreateFrame("Frame", nil, self.frame, "BackdropTemplate")
        layer:SetAllPoints(self.frame)
        layer:SetFrameStrata("FULLSCREEN_DIALOG")
        layer:SetFrameLevel(self.frame:GetFrameLevel() + 400)
        layer:SetToplevel(true)
        layer:EnableMouse(true)
        LV.Widgets:ApplyBackdrop(layer, LV.Widgets.colors.overlay, LV.Widgets.colors.transparent)

        local dialog = CreateFrame("Frame", nil, layer, "BackdropTemplate")
        dialog:SetSize(430, 184)
        dialog:SetPoint("CENTER")
        dialog:SetFrameLevel(layer:GetFrameLevel() + 1)
        dialog:EnableMouse(true)
        LV.Widgets:ApplyBackdrop(dialog, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.borderStrong)
        layer.dialog = dialog

        dialog.title = LV.Widgets:Text(dialog, "", "large")
        dialog.title:SetPoint("TOPLEFT", 20, -18)
        dialog.hint = LV.Widgets:Text(dialog, "")
        dialog.hint:SetPoint("TOPLEFT", dialog.title, "BOTTOMLEFT", 0, -7)
        dialog.hint:SetWidth(380)
        dialog.hint:SetTextColor(unpack(LV.Widgets.colors.muted))

        dialog.edit = LV.Widgets:EditBox(dialog, 390, 30)
        dialog.edit:SetPoint("TOPLEFT", 20, -82)

        dialog.cancel = LV.Widgets:Button(dialog, "Cancel", 88, 28, function()
            layer:Hide()
        end)
        dialog.cancel:SetPoint("BOTTOMRIGHT", -20, 18)

        dialog.accept = LV.Widgets:Button(dialog, "Add", 100, 28, function()
            local callback = layer.onAccept
            local value = dialog.edit:GetText()
            layer:Hide()
            if callback then
                callback(value)
            end
        end, "success")
        dialog.accept:SetPoint("RIGHT", dialog.cancel, "LEFT", -10, 0)

        local function acceptFromKeyboard()
            dialog.accept:Click()
        end
        dialog.edit:SetScript("OnEnterPressed", acceptFromKeyboard)
        dialog.edit:SetScript("OnEscapePressed", function()
            layer:Hide()
        end)
        layer:Hide()
        self.textEntryModal = layer
    end

    local dialog = layer.dialog
    layer.onAccept = options.onAccept
    dialog.title:SetText(options.title or "Enter Value")
    dialog.hint:SetText(options.hint or "")
    dialog.accept.text:SetText(options.acceptText or "Accept")
    dialog.edit:SetText(options.initialValue or "")
    layer:Show()
    layer:Raise()
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if layer:IsShown() then
                dialog.edit:SetFocus()
                dialog.edit:HighlightText()
            end
        end)
    else
        dialog.edit:SetFocus()
        dialog.edit:HighlightText()
    end
end

function LV.UI:ShowConfirmationDialog(options)
    options = options or {}
    local layer = self.confirmationModal
    if not layer then
        layer = CreateFrame("Frame", nil, self.frame, "BackdropTemplate")
        layer:SetAllPoints(self.frame)
        layer:SetFrameStrata("FULLSCREEN_DIALOG")
        layer:SetFrameLevel(self.frame:GetFrameLevel() + 410)
        layer:SetToplevel(true)
        layer:EnableMouse(true)
        LV.Widgets:ApplyBackdrop(layer, LV.Widgets.colors.overlay, LV.Widgets.colors.transparent)

        local dialog = CreateFrame("Frame", nil, layer, "BackdropTemplate")
        dialog:SetSize(450, 184)
        dialog:SetPoint("CENTER")
        dialog:SetFrameLevel(layer:GetFrameLevel() + 1)
        dialog:EnableMouse(true)
        LV.Widgets:ApplyBackdrop(dialog, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.borderStrong)
        layer.dialog = dialog

        dialog.title = LV.Widgets:Text(dialog, "", "large")
        dialog.title:SetPoint("TOPLEFT", 20, -18)
        dialog.message = LV.Widgets:Text(dialog, "")
        dialog.message:SetPoint("TOPLEFT", dialog.title, "BOTTOMLEFT", 0, -12)
        dialog.message:SetWidth(410)
        dialog.message:SetWordWrap(true)
        dialog.message:SetTextColor(unpack(LV.Widgets.colors.textSecondary))

        dialog.cancel = LV.Widgets:Button(dialog, "Cancel", 88, 28, function()
            layer:Hide()
        end)
        dialog.cancel:SetPoint("BOTTOMRIGHT", -20, 18)

        dialog.accept = LV.Widgets:Button(dialog, "Confirm", 104, 28, function()
            local callback = layer.onAccept
            layer:Hide()
            if callback then
                callback()
            end
        end, "danger")
        dialog.accept:SetPoint("RIGHT", dialog.cancel, "LEFT", -10, 0)
        layer:Hide()
        self.confirmationModal = layer
    end

    local dialog = layer.dialog
    local frameLevel = self.frame:GetFrameLevel() + 410
    if self.teamConfigLayer and self.teamConfigLayer:IsShown() then
        frameLevel = math.max(frameLevel, self.teamConfigLayer:GetFrameLevel() + 10)
    end
    layer:SetFrameLevel(frameLevel)
    dialog:SetFrameLevel(frameLevel + 1)
    layer.onAccept = options.onAccept
    dialog.title:SetText(options.title or "Confirm")
    dialog.message:SetText(options.message or "Are you sure?")
    dialog.accept.text:SetText(options.acceptText or "Confirm")
    LV.Widgets:SetButtonStyle(dialog.accept, options.acceptStyle or "danger")
    layer:Show()
    layer:Raise()
end

function LV.UI:PromptRaidTeamSelection(teams, onSelect)
    teams = teams or {}
    if #teams == 0 then
        return
    end
    if self.raidTeamSelectionModal then
        self.raidTeamSelectionModal:Hide()
    end

    local layer = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("FULLSCREEN_DIALOG")
    layer:SetFrameLevel(500)
    layer:SetToplevel(true)
    layer:EnableMouse(true)
    LV.Widgets:ApplyBackdrop(layer, LV.Widgets.colors.overlay, LV.Widgets.colors.transparent)

    local modal = CreateFrame("Frame", nil, layer, "BackdropTemplate")
    modal:SetSize(430, 108 + (#teams * 36))
    modal:SetPoint("CENTER")
    modal:SetFrameLevel(layer:GetFrameLevel() + 1)
    modal:EnableMouse(true)
    LV.Widgets:ApplyBackdrop(modal, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.borderStrong)

    local title = LV.Widgets:Text(modal, "Choose Raid Team", "large")
    title:SetPoint("TOPLEFT", 20, -18)
    local message = LV.Widgets:Text(modal, "Multiple raid teams are active now. Which team is this raid?")
    message:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    message:SetTextColor(unpack(LV.Widgets.colors.textSecondary))

    local y = -66
    for _, team in ipairs(teams) do
        local teamID = team.id
        local label = LV.Util:Trim(team.name) ~= "" and team.name or teamID
        local button = LV.Widgets:Button(modal, label, 390, 28, function()
            layer:Hide()
            if onSelect then
                onSelect(teamID)
            end
        end, "primary")
        button:SetPoint("TOPLEFT", 20, y)
        y = y - 36
    end

    local cancel = LV.Widgets:Button(modal, "Cancel", 88, 26, function()
        layer:Hide()
    end, "ghost")
    cancel:SetPoint("BOTTOMRIGHT", -20, 14)
    self.raidTeamSelectionModal = layer
    layer:Show()
    layer:Raise()
end

function LV.UI:ToggleAdHocPanel()
    local guildInfo = LV.Guild:CurrentInfo()
    if not guildInfo then
        LV:Print("Select stored guild data or log into a guilded character before starting an ad hoc raid.")
        return
    end

    if self.adHocPanel and self.adHocPanel.guildKey == guildInfo.key then
        self.adHocPanel:SetShown(not self.adHocPanel:IsShown())
        return
    elseif self.adHocPanel then
        self.adHocPanel:Hide()
    end

    local cfg = LV.Store:GetConfig(guildInfo.key)
    local panel = CreateFrame("Frame", nil, self.frame, "BackdropTemplate")
    panel:SetSize(390, 118)
    panel:SetPoint("TOPLEFT", self.nav, "TOPRIGHT", 8, -82)
    panel:SetFrameStrata("FULLSCREEN_DIALOG")
    panel:SetFrameLevel(self.frame:GetFrameLevel() + 100)
    panel:SetToplevel(true)
    panel:EnableMouse(true)
    panel.guildKey = guildInfo.key
    LV.Widgets:ApplyBackdrop(panel, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.borderStrong)

    local title = LV.Widgets:Text(panel, "Start Ad Hoc Raid", "large")
    title:SetPoint("TOPLEFT", 16, -14)
    local close = LV.Widgets:Button(panel, "x", 24, 24, function()
        panel:Hide()
    end, "ghost")
    close:SetPoint("TOPRIGHT", -8, -8)

    local teamLabel = LV.Widgets:Label(panel, "Raid Team")
    teamLabel:SetPoint("TOPLEFT", 16, -58)
    local selectedTeamID = self.adHocTeamID or cfg.selectedTeam or "main"
    local team = LV.Widgets:Dropdown(panel, self:TeamValues(cfg), function()
        return selectedTeamID
    end, function(value)
        selectedTeamID = value
        self.adHocTeamID = value
    end, 120)
    team:SetPoint("TOPLEFT", 16, -78)

    local durationLabel = LV.Widgets:Label(panel, "Hours")
    durationLabel:SetPoint("TOPLEFT", 156, -58)
    local duration = LV.Widgets:EditBox(panel, 58, 28, function(value)
        self.adHocHours = tonumber(value) or 3
    end)
    duration:SetText(tostring(self.adHocHours or 3))
    duration:SetPoint("TOPLEFT", 156, -78)

    local start = LV.Widgets:Button(panel, "Start Raid", 110, 28, function()
        local hours = tonumber(duration:GetText()) or tonumber(self.adHocHours) or 3
        self.adHocHours = hours
        self.adHocTeamID = selectedTeamID
        local started = LV.Raid:StartAdHocSession(selectedTeamID, hours)
        if started then
            self.currentTab = "attendance"
            self.attendanceSelectedRaid = started.id
            self.editingRaidID = nil
            panel:Hide()
            self:Refresh()
        end
    end, "success")
    start:SetPoint("TOPRIGHT", -16, -78)

    self.adHocPanel = panel
    panel:Show()
end

function LV.UI:SwitchTab(tab)
    if tab == "config" and type(self.RenderConfig) ~= "function" then
        LV.OptionsLoader:Run(function()
            self.currentTab = "config"
            self:Refresh()
        end)
        return
    end
    local definition = pageDefinitions[tab]
    if definition and definition.context then
        self:SetContextValue(definition.context .. ":" .. self:SelectedSeasonFilter())
    end
    self.currentTab = tab
    self:Refresh()
end

function LV.UI:OpenConfiguration()
    self:Ensure()
    self:ResetSeasonOnOpen()
    self.frame:Show()
    self:SwitchTab("config")
end

function LV.UI:Track(region)
    self.renderRegions = self.renderRegions or {}
    self.renderRegions[#self.renderRegions + 1] = region
    return region
end

function LV.UI:ClearContent()
    if self.renderRegions then
        for _, region in ipairs(self.renderRegions) do
            if region and region.Hide then
                region:Hide()
            end
        end
        wipe(self.renderRegions)
    end

    for _, child in ipairs({ self.content:GetChildren() }) do
        if not child._lvPersistent then
            child:Hide()
        end
    end
end

function LV.UI:SetPageHeader(title, hint, guildInfo)
    self.pageTitle:SetText(title or "PopLoot")
    self.pageHint:SetText(hint or "")
    guildInfo = guildInfo or LV.Guild:CurrentInfo()
    if self.brandGuild then
        local identity = ""
        if guildInfo then
            identity = tostring(guildInfo.name or "") .. " · " .. tostring(guildInfo.realm or "")
            if guildInfo.override then
                identity = identity .. " (override)"
            end
        end
        self.brandGuild:SetText(identity)
    end
end

-- A small strip of key numbers at the top right of the header.
-- stats: { { value, label, accent }, ... }
function LV.UI:SetHeaderStats(stats)
    local host = self.headerStats
    if not host then
        return
    end
    for _, cell in ipairs(host.cells) do
        cell:Hide()
    end
    stats = stats or {}
    local offset = 0
    for index = #stats, 1, -1 do
        local stat = stats[index]
        local cell = host.cells[index]
        if not cell then
            cell = CreateFrame("Frame", nil, host, "BackdropTemplate")
            cell:SetHeight(40)
            cell.value = cell:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
            cell.value:SetPoint("TOPLEFT", 12, -5)
            cell.label = cell:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            cell.label:SetPoint("BOTTOMLEFT", 12, 5)
            host.cells[index] = cell
        end
        cell.value:SetText(tostring(stat[1] or ""))
        cell.value:SetTextColor(unpack(stat[3] and LV.Widgets.colors.accentBright or LV.Widgets.colors.text))
        cell.label:SetText(string.upper(tostring(stat[2] or "")))
        cell.label:SetTextColor(unpack(LV.Widgets.colors.textMuted))
        local width = math.ceil(math.max(cell.value:GetStringWidth() or 0, cell.label:GetStringWidth() or 0) + 24)
        cell:SetWidth(width)
        cell:ClearAllPoints()
        cell:SetPoint("TOPRIGHT", host, "TOPRIGHT", -offset, 0)
        LV.Widgets:ApplyBackdrop(cell, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.border)
        cell:Show()
        offset = offset + width - 1
    end
    host:SetWidth(math.max(1, offset))
    if self.pageHint and self.pageHeaderFrame then
        local headerWidth = tonumber(self.pageHeaderFrame:GetWidth()) or 0
        if headerWidth <= 0 then
            headerWidth = 820
        end
        local reserved = 24 + 52 + (#stats > 0 and (offset + 16) or 0)
        self.pageHint:SetWidth(math.max(200, headerWidth - reserved))
    end
end

-- A full-width band for page filters and actions.
function LV.UI:CreateToolbar(y, height, rightInset)
    local bar = CreateFrame("Frame", nil, self.content, "BackdropTemplate")
    bar:SetPoint("TOPLEFT", 0, y)
    bar:SetPoint("TOPRIGHT", -(tonumber(rightInset) or 0), y)
    bar:SetHeight(height or 46)
    LV.Widgets:ApplyBackdrop(bar, LV.Widgets.colors.rowOdd, LV.Widgets.colors.transparent)
    local line = LV.Widgets:Line(bar, 1, LV.Widgets.colors.border)
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    return bar
end

function LV.UI:ToolbarLabel(bar, text)
    local label = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetText(text or "")
    label:SetTextColor(unpack(LV.Widgets.colors.textMuted))
    return label
end

function LV.UI:ToolbarSeparator(bar)
    local separator = bar:CreateTexture(nil, "ARTWORK")
    separator:SetTexture("Interface\\Buttons\\WHITE8x8")
    separator:SetVertexColor(unpack(LV.Widgets.colors.border))
    separator:SetSize(1, 22)
    return separator
end

function LV.UI:ColumnHeader(parent, text, x, y, width, justify)
    local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetText(string.upper(text or ""))
    label:SetTextColor(unpack(LV.Widgets.colors.textMuted))
    label:SetPoint("TOPLEFT", x, y)
    if width then
        label:SetWidth(width)
    end
    label:SetJustifyH(justify or "LEFT")
    label:SetWordWrap(false)
    return label
end

function LV.UI:Refresh()
    self:Ensure()
    if not self.frame:IsShown() then
        return
    end

    self:RefreshNavigation()
    self:RefreshStatusLine()
    for tab, button in pairs(self.navButtons) do
        LV.Widgets:SetButtonActive(button, tab == self.currentTab)
    end

    self:ClearContent()
    self:SetHeaderStats(nil)
    if self.currentTab == "attendance" then
        self:RenderAttendance()
    elseif self.currentTab == "roster" then
        self:RenderTeamRoster()
    elseif self.currentTab == "meter" then
        self:RenderAttendanceMeter()
    elseif self.currentTab == "sync" then
        self:RenderDataSync()
    elseif self.currentTab == "history" or self.currentTab == "dungeonHistory" then
        self:RenderHistory()
    elseif type(self.RenderConfig) == "function" then
        self:RenderConfig()
    else
        self:SetPageHeader("Configuration", "Loading the on-demand options panel...")
    end
end

function LV.UI:CurrentGuildOrMessage()
    local guildInfo = LV.Guild:CurrentInfo()
    if not guildInfo then
        self:SetPageHeader("PopLoot", "No guild data is currently selected.")
        local text = LV.Widgets:Text(self.content, "PopLoot configuration is guild-scoped. Log into a guilded character to configure tracking.")
        text:SetPoint("TOPLEFT", 24, -112)
        return nil
    end
    LV.Store:GuildRecord(guildInfo.key)
    return guildInfo
end

function LV.UI:RaidTeamColor(guildKey, raid)
    local record = guildKey and LV.Store:GuildRecord(guildKey)
    local teamID = raid and raid.team
    local team = record and LV.Store:GetTeamByID(record, teamID or "main")
    return LV.Store:NormalizeTeamColor(team and team.color)
end

function LV.UI:DrawTeamAccent(parent, guildKey, raid)
    local color = self:RaidTeamColor(guildKey, raid)
    local accent = parent:CreateTexture(nil, "ARTWORK")
    accent:SetColorTexture(color.r, color.g, color.b, color.a)
    accent:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, -2)
    accent:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 2, 2)
    accent:SetWidth(4)
    return accent
end

function LV.UI:TeamValues(cfg)
    local values = {}
    for _, team in ipairs((cfg and cfg.teams) or {}) do
        values[#values + 1] = { value = team.id, label = team.name }
    end
    if #values == 0 then
        values[1] = { value = "main", label = "Main" }
    end
    values[#values + 1] = { value = LV.Constants.PUG_TEAM_ID, label = LV.Constants.PUG_TEAM_NAME }
    return values
end

function LV.UI:MeterTeamValues(cfg)
    local values = {
        { value = "all", label = "All Teams" },
    }
    for _, team in ipairs((cfg and cfg.teams) or {}) do
        values[#values + 1] = { value = team.id, label = team.name }
    end
    values[#values + 1] = { value = LV.Constants.PUG_TEAM_ID, label = LV.Constants.PUG_TEAM_NAME }
    return values
end

function LV.UI:RaidTagValues(cfg)
    local values = self:MeterTeamValues(cfg)
    values[1].label = "All Raid Tags"
    return values
end

function LV.UI:RaidHistoryTagValues(cfg)
    local values = {
        { value = RAID_HISTORY_GUILD_FILTER, label = "All Guild Raids" },
    }
    for _, team in ipairs((cfg and cfg.teams) or {}) do
        values[#values + 1] = { value = team.id, label = team.name }
    end
    values[#values + 1] = { value = LV.Constants.PUG_TEAM_ID, label = LV.Constants.PUG_TEAM_NAME }
    return values
end

function LV.UI:IsValidRaidTag(values, teamID)
    for _, item in ipairs(values or {}) do
        if item.value == teamID then
            return true
        end
    end
    return false
end

function LV.UI:RaidMatchesTag(raid, teamID)
    return teamID == nil or teamID == "all"
        or (type(raid) == "table" and tostring(raid.team or "main") == tostring(teamID))
end

function LV.UI:EventMatchesRaidTag(record, row, teamID, excludePugsFromAll)
    local raid = type(record) == "table" and type(record.r) == "table" and row and row.sid and record.r[row.sid]
    if teamID == nil or teamID == "all" then
        local raidTeamID = type(raid) == "table" and raid.team or (row and row.rt)
        return not LV.Store:IsGlobalPugTeam(raidTeamID)
    end
    return self:RaidMatchesTag(raid, teamID)
        or (type(raid) ~= "table" and row and tostring(row.rt or "") == tostring(teamID))
end

function LV.UI:CanModifyHistoricalRaid(raidID, raid)
    return type(raid) == "table" and (
        LV.Store:IsGlobalPugTeam(raid.team)
        or tostring(self.pugEditRaidID or "") == tostring(raidID or "")
        or LV.Guild:CanModifySession()
    )
end

function LV.UI:DeleteRaid(guildKey, raidID)
    local record = LV.Store:GuildRecord(guildKey)
    local raid = record and raidID and record.r[raidID]
    if type(raid) ~= "table" then
        return
    end
    if not self:CanModifyHistoricalRaid(raidID, raid) then
        LV:Print("Your current PopLoot authority settings do not allow raid deletion.")
        return
    end

    for _, rows in ipairs({ record.l or {}, record.t or {} }) do
        for _, row in ipairs(rows) do
            if type(row) == "table" and tostring(row.sid or "") == tostring(raidID) then
                row.rt = raid.team or "main"
                row.rst = raid.st
                row.rii = raid.iid
            end
        end
    end
    if record.cur == raidID then
        record.cur = nil
    end
    record.r[raidID] = nil
    self.attendanceSelectedRaid = nil
    self.editingRaidID = nil
    self.pugEditRaidID = nil
    LV:Print("Deleted raid attendance record " .. tostring(raidID) .. ". Loot and trade history were kept.")
    self:Refresh()
end

function LV.UI:MapCount(map)
    local count = 0
    for _, _ in pairs(map or {}) do
        count = count + 1
    end
    return count
end

function LV.UI:NormalizeClassToken(className)
    className = LV.Util:Trim(className):upper()
    className = className:gsub("%s+", "")
    className = className:gsub("[^A-Z]", "")
    return className
end

function LV.UI:LiveClassForName(guildKey, nameID)
    local wanted = LV.Store:DictionaryValue(guildKey, "n", nameID)
    if wanted == "" then
        return ""
    end

    local wantedLower = wanted:lower()
    local wantedShort = LV.Util:ShortName(wanted):lower()
    local foundClass = ""

    local function inspect(unit)
        if foundClass ~= "" or not UnitExists(unit) then
            return
        end

        local fullName = LV.Util:UnitFullName(unit)
        if fullName == "" then
            return
        end

        if fullName:lower() == wantedLower or LV.Util:ShortName(fullName):lower() == wantedShort then
            local _, classFileName = UnitClass(unit)
            foundClass = LV.Util:Trim(classFileName)
        end
    end

    inspect("player")
    if IsInRaid() then
        for index = 1, GetNumGroupMembers() do
            inspect("raid" .. index)
        end
    elseif IsInGroup() then
        for index = 1, GetNumSubgroupMembers() do
            inspect("party" .. index)
        end
    end

    if foundClass ~= "" then
        LV.Store:SetPlayerClass(guildKey, nameID, foundClass)
    end
    return foundClass
end

function LV.UI:PlayerClassToken(guildKey, nameID)
    local record = LV.Store:GuildRecord(guildKey)
    nameID = tonumber(nameID)
    if not record or not nameID then
        return ""
    end

    local className = LV.Store:PlayerClass(guildKey, nameID)
    if className == "" then
        className = self:LiveClassForName(guildKey, nameID)
    end
    if className == "" then
        for index = #record.l, 1, -1 do
            local row = record.l[index]
            if type(row) == "table" and row.p == nameID and row.cls then
                className = LV.Store:DictionaryValue(guildKey, "s", row.cls)
                if className ~= "" then
                    LV.Store:SetPlayerClass(guildKey, nameID, className)
                    break
                end
            end
        end
    end

    return self:NormalizeClassToken(className)
end

function LV.UI:ClassColorForName(guildKey, nameID)
    local token = self:PlayerClassToken(guildKey, nameID)
    local palette = CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS
    local color = palette and palette[token]
    if color then
        return { color.r or 1, color.g or 1, color.b or 1, 1 }
    end
    return LV.Widgets.colors.white
end

function LV.UI:SetNameClassColor(font, guildKey, nameID)
    if font then
        font:SetTextColor(unpack(self:ClassColorForName(guildKey, nameID)))
    end
end

function LV.UI:CreatePlayerListCell(parent, guildKey, nameID, name, width, rowIndex, onClick, iconTexture, rightInset)
    local cell = CreateFrame("Button", nil, parent, "BackdropTemplate")
    cell:SetSize(width, 22)
    local rowColor = LV.Widgets:RowColor((tonumber(rowIndex) or 0) + 1)
    LV.Widgets:ApplyBackdrop(cell, rowColor, LV.Widgets.colors.transparent)
    cell:SetScript("OnClick", function()
        if onClick then
            onClick()
        end
    end)

    local textLeft = 7
    if iconTexture then
        cell.statusIcon = cell:CreateTexture(nil, "ARTWORK")
        cell.statusIcon:SetSize(16, 16)
        cell.statusIcon:SetPoint("LEFT", 6, 0)
        cell.statusIcon:SetTexture(iconTexture)
        cell.statusIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        textLeft = 27
    end

    cell.text = LV.Widgets:Text(cell, name)
    cell.text:SetPoint("LEFT", textLeft, 0)
    cell.text:SetPoint("RIGHT", -(tonumber(rightInset) or 7), 0)
    cell.text:SetWordWrap(false)
    self:SetNameClassColor(cell.text, guildKey, nameID)
    cell:SetScript("OnEnter", function()
        cell:SetBackdropColor(unpack(LV.Widgets.colors.surfaceHover))
        cell.text:SetTextColor(unpack(LV.Widgets.colors.text))
        if cell.tooltip and cell.tooltip ~= "" then
            GameTooltip:SetOwner(cell, "ANCHOR_RIGHT")
            GameTooltip:SetText(cell.tooltip)
            GameTooltip:Show()
        end
    end)
    cell:SetScript("OnLeave", function()
        cell:SetBackdropColor(unpack(rowColor))
        self:SetNameClassColor(cell.text, guildKey, nameID)
        if cell.tooltip and cell.tooltip ~= "" then
            GameTooltip:Hide()
        end
    end)
    return cell
end

function LV.UI:ResolvePlayerNameForGuild(guildKey, name)
    name = LV.Util:Trim(name)
    if name == "" then
        return nil, "empty"
    end

    local record = LV.Store:GuildRecord(guildKey)
    local wanted = name:lower()
    local wantedShort = LV.Util:ShortName(name):lower()
    local shortMatch
    local shortMatches = 0
    for _, storedName in ipairs((record and record.d and record.d.n) or {}) do
        storedName = LV.Util:Trim(storedName)
        if storedName ~= "" then
            if storedName:lower() == wanted then
                return storedName
            end
            if not name:find("-", 1, true) and LV.Util:ShortName(storedName):lower() == wantedShort then
                shortMatch = storedName
                shortMatches = shortMatches + 1
            end
        end
    end

    if name:find("-", 1, true) then
        return name
    elseif shortMatches == 1 then
        return shortMatch
    elseif shortMatches > 1 then
        return nil, "ambiguous"
    end
    return nil, "realm"
end

function LV.UI:RaidAttendanceStatus(raid, nameID)
    if not raid or not nameID then
        return "empty"
    end
    if raid.out and raid.out[nameID] then
        return "out"
    end
    if raid.noshow and raid.noshow[nameID] then
        return "noshow"
    end
    if raid.b and raid.b[nameID] then
        return "bench"
    end
    if raid.late and raid.late[nameID] then
        return "late"
    end
    if raid.p and raid.p[nameID] then
        return "here"
    end
    return "empty"
end

function LV.UI:SetHistoricalRaidAttendance(guildKey, raidID, fullName, status)
    local record = LV.Store:GuildRecord(guildKey)
    local raid = record and record.r and record.r[raidID]
    if type(raid) ~= "table" then
        return false
    end
    if not self:CanModifyHistoricalRaid(raidID, raid) then
        LV:Print("Your current PopLoot authority settings do not allow attendance changes.")
        return false
    end

    local resolveError
    fullName, resolveError = self:ResolvePlayerNameForGuild(guildKey, fullName)
    if not fullName then
        if resolveError == "ambiguous" then
            LV:Print("More than one player has that name. Choose a Name-Realm search result.")
        elseif resolveError == "realm" then
            LV:Print("Choose a search result, or enter the full Name-Realm.")
        else
            LV:Print("Enter a player name.")
        end
        return false
    elseif fullName == "" then
        LV:Print("Enter a player name.")
        return false
    end

    local nameID = LV.Store:NameID(guildKey, fullName)
    if not nameID then
        return false
    end

    raid.p = raid.p or {}
    raid.b = raid.b or {}
    raid.late = raid.late or {}
    raid.out = raid.out or {}
    raid.noshow = raid.noshow or {}

    raid.p[nameID] = nil
    raid.b[nameID] = nil
    raid.late[nameID] = nil
    raid.out[nameID] = nil
    raid.noshow[nameID] = nil

    local now = LV.Util:Now()
    if status == "bench" then
        raid.p[nameID] = now
        raid.b[nameID] = now
    elseif status == "late" then
        raid.p[nameID] = now
        raid.late[nameID] = now
    elseif status == "out" then
        raid.out[nameID] = now
    elseif status == "noshow" then
        raid.noshow[nameID] = now
    else
        raid.p[nameID] = now
    end

    raid.lastBy = LV.Store:NameID(guildKey, LV.Util:PlayerFullName())
    raid.lastSource = "ui_edit"
    return true
end

function LV.UI:RemoveHistoricalRaidAttendance(guildKey, raidID, nameID, status)
    local record = LV.Store:GuildRecord(guildKey)
    local raid = record and record.r and record.r[raidID]
    nameID = tonumber(nameID)
    if type(raid) ~= "table" or not nameID then
        return false
    end
    if not self:CanModifyHistoricalRaid(raidID, raid) then
        LV:Print("Your current PopLoot authority settings do not allow attendance changes.")
        return false
    end

    raid.p = raid.p or {}
    raid.b = raid.b or {}
    raid.late = raid.late or {}
    raid.out = raid.out or {}
    raid.noshow = raid.noshow or {}

    if status == "bench" then
        raid.b[nameID] = nil
    elseif status == "late" then
        raid.late[nameID] = nil
    elseif status == "out" then
        raid.out[nameID] = nil
    elseif status == "noshow" then
        raid.noshow[nameID] = nil
    else
        raid.p[nameID] = nil
        raid.b[nameID] = nil
        raid.late[nameID] = nil
    end

    raid.lastBy = LV.Store:NameID(guildKey, LV.Util:PlayerFullName())
    raid.lastSource = "ui_edit"
    return true
end

function LV.UI:MoveHistoricalRaidToTeam(guildKey, raidID, teamID)
    local record = LV.Store:GuildRecord(guildKey)
    local raid = record and record.r and record.r[raidID]
    local team = record and LV.Store:GetTeamByID(record, teamID)
    if type(raid) ~= "table" or type(team) ~= "table" then
        return false
    end
    if not self:CanModifyHistoricalRaid(raidID, raid) then
        LV:Print("Your current PopLoot authority settings do not allow raid-team changes.")
        return false
    end
    if tostring(raid.team or "main") == tostring(team.id) then
        return true
    end

    local previousName = self:RaidTeamName(guildKey, raid)
    raid.team = team.id
    raid.tn = LV.Store:StringID(guildKey, team.name)
    raid.lastBy = LV.Store:NameID(guildKey, LV.Util:PlayerFullName())
    raid.lastSource = "ui_team_move"
    if self.attendanceTeamID and self.attendanceTeamID ~= RAID_HISTORY_GUILD_FILTER then
        self.attendanceTeamID = team.id
    end
    LV:Print("Moved raid from " .. tostring(previousName) .. " to " .. tostring(team.name)
        .. ". Attendance, kills, loot, and trades remain linked.")
    return true
end

function LV.UI:RaidTeamName(guildKey, raid)
    if not raid then
        return ""
    end
    if raid.tn then
        return LV.Store:DictionaryValue(guildKey, "s", raid.tn)
    end
    return raid.team or "main"
end

function LV.UI:AttendanceRows(guildKey, record, seasonFilter, teamID)
    local rows = {}
    for raidID, raid in pairs((record and record.r) or {}) do
        local matchesTeam
        if teamID == RAID_HISTORY_GUILD_FILTER then
            matchesTeam = not LV.Store:IsGlobalPugTeam(raid and raid.team)
        else
            matchesTeam = self:RaidMatchesTag(raid, teamID)
        end
        if type(raid) == "table"
            and LV.Seasons:RaidMatchesFilter(guildKey, raid, seasonFilter)
            and matchesTeam then
            rows[#rows + 1] = { id = raidID, raid = raid }
        end
    end
    table.sort(rows, function(a, b)
        local ast = tonumber(a.raid.st) or 0
        local bst = tonumber(b.raid.st) or 0
        if ast ~= bst then
            return ast > bst
        end
        return compareText(a.id, b.id)
    end)
    return rows
end

function LV.UI:AttendanceNames(guildKey, map)
    local names = {}
    for id, _ in pairs(map or {}) do
        local name = LV.Store:DictionaryValue(guildKey, "n", id)
        if name ~= "" then
            names[#names + 1] = {
                id = tonumber(id) or id,
                fullName = name,
                name = LV.Util:ShortName(name),
            }
        end
    end
    table.sort(names, function(a, b)
        return compareText(a.name, b.name)
    end)

    return names
end

function LV.UI:ExclusiveHereMap(raid)
    local map = {}
    if type(raid) ~= "table" then
        return map
    end

    for id, value in pairs(raid.p or {}) do
        if not ((raid.b or {})[id] or (raid.late or {})[id] or (raid.out or {})[id] or (raid.noshow or {})[id]) then
            map[id] = value
        end
    end
    return map
end

function LV.UI:AttendanceRollupID(guildKey, nameID)
    nameID = tonumber(nameID)
    if not nameID then
        return nil, "pug"
    end

    local tag, mainID = LV.Guild:InferRosterTag(guildKey, nameID)
    if tag == "alt" and mainID then
        return tonumber(mainID) or mainID, tag
    end
    return nameID, tag
end

function LV.UI:FirstGuildRaidAppearances(guildKey, record)
    local firstByPlayer = {}
    for _, raid in pairs((record and record.r) or {}) do
        if type(raid) == "table" and not LV.Store:IsGlobalPugTeam(raid.team) then
            local raidAt = tonumber(raid.st)
            if raidAt and raidAt > 0 then
                local statusByID = {}
                for id in pairs(raid.p or {}) do
                    statusByID[id] = "here"
                end
                for id in pairs(raid.b or {}) do
                    statusByID[id] = "bench"
                end
                for id in pairs(raid.late or {}) do
                    statusByID[id] = "late"
                end
                for id in pairs(raid.out or {}) do
                    statusByID[id] = "out"
                end
                for id in pairs(raid.noshow or {}) do
                    statusByID[id] = "noshow"
                end
                for id, status in pairs(statusByID) do
                    if status == "here" or status == "bench" or status == "late" then
                        local rollupID = self:AttendanceRollupID(guildKey, id)
                        local previous = rollupID and firstByPlayer[rollupID]
                        if rollupID and (not previous or raidAt < previous) then
                            firstByPlayer[rollupID] = raidAt
                        end
                    end
                end
            end
        end
    end
    return firstByPlayer
end

function LV.UI:AttendanceStatusPriority(status, actorID, rollupID)
    local priority = {
        here = 60,
        bench = 50,
        late = 40,
        out = 30,
        noshow = 20,
        empty = 0,
    }
    local value = priority[status or "empty"] or 0
    if tonumber(actorID) == tonumber(rollupID) then
        value = value + 1
    end
    return value
end

function LV.UI:AddRollupCandidate(guildKey, record, rows, grouped, id, status, includePugs)
    local fullName = LV.Store:DictionaryValue(guildKey, "n", id)
    if fullName == "" then
        return
    end

    local rollupID = self:AttendanceRollupID(guildKey, id)
    if not rollupID then
        return
    end

    local rollupTag = LV.Guild:InferRosterTag(guildKey, rollupID)
    if rollupTag == "pug" and not includePugs then
        return
    end

    local rollupName = LV.Store:DictionaryValue(guildKey, "n", rollupID)
    if rollupName == "" then
        rollupName = fullName
        rollupID = tonumber(id) or id
    end

    local row = rows[rollupID]
    if not row then
        row = {
            id = tonumber(rollupID) or rollupID,
            name = LV.Util:ShortName(rollupName),
            fullName = rollupName,
            here = 0,
            late = 0,
            out = 0,
            noshow = 0,
            total = 0,
            attended = 0,
            prejoin = 0,
            eligibleRaids = 0,
            nights = {},
            rosterTag = rollupTag or "guild",
        }
        rows[rollupID] = row
    end

    local candidate = {
        status = status,
        actorID = tonumber(id) or id,
        actorName = LV.Util:ShortName(fullName),
    }
    local existing = grouped[rollupID]
    if not existing or self:AttendanceStatusPriority(candidate.status, candidate.actorID, rollupID) > self:AttendanceStatusPriority(existing.status, existing.actorID, rollupID) then
        grouped[rollupID] = candidate
    end
end

function LV.UI:AltRowsForMain(guildKey, mainID)
    local record = LV.Store:GuildRecord(guildKey)
    local rows = {}
    mainID = tonumber(mainID)
    if not record or not mainID then
        return rows
    end

    for id, _ in ipairs((record.d and record.d.n) or {}) do
        local tag, altMainID = LV.Guild:InferRosterTag(guildKey, id)
        if tag == "alt" and tonumber(altMainID) == mainID then
            local fullName = LV.Store:DictionaryValue(guildKey, "n", id)
            if fullName ~= "" then
                rows[#rows + 1] = {
                    id = tonumber(id) or id,
                    fullName = fullName,
                    name = LV.Util:ShortName(fullName),
                }
            end
        end
    end
    table.sort(rows, function(a, b)
        return compareText(a.name, b.name)
    end)
    return rows
end

function LV.UI:AttendanceMeterRate(row, raidCount)
    local eligibleRaids = tonumber(row and row.eligibleRaids)
    if eligibleRaids == nil then
        eligibleRaids = tonumber(raidCount) or 0
    end
    if eligibleRaids <= 0 then
        return 0
    end
    return ((row and row.attended) or 0) / eligibleRaids
end

-- Who a team tracks, by main: the current roster, plus when others came off it.
function LV.UI:TeamTracking(guildKey, team)
    local tracking = { current = {}, removed = {}, types = LV.Store:NoShowTypes(team) }
    local function collect(source, target)
        for nameID, entry in pairs(type(source) == "table" and source or {}) do
            local rollupID = self:AttendanceRollupID(guildKey, nameID)
            if rollupID and type(entry) == "table"
                and (not target[rollupID] or tonumber(rollupID) == tonumber(nameID)) then
                target[rollupID] = entry
            end
        end
    end
    collect(team and team.ro, tracking.current)
    collect(team and team.rx, tracking.removed)
    return tracking
end

-- What a raid with nothing recorded means for a guild member: "noshow", "empty"
-- (Not marked), or nil when the team was not tracking them.
function LV.UI:MissedRaidStatus(tracking, raid, rollupID)
    local entry = tracking.current[rollupID]
    if not entry then
        entry = tracking.removed[rollupID]
        if not entry or (tonumber(raid.st) or 0) >= (tonumber(entry.at) or 0) then
            return nil
        end
    end
    return tracking.types[entry.t or "raider"] and "noshow" or "empty"
end

function LV.UI:AttendanceMeterRows(guildKey, record, range, teamID, showPugs)
    local players = {}
    local raidRows = {}
    local groupedByRaid = {}
    local firstGuildRaidByPlayer = self:FirstGuildRaidAppearances(guildKey, record)
    local pugsSelected = teamID == LV.Constants.PUG_TEAM_ID

    for raidID, raid in pairs((record and record.r) or {}) do
        local isPugRaid = type(raid) == "table" and LV.Store:IsGlobalPugTeam(raid.team)
        local matchesTeam = pugsSelected and isPugRaid
            or (teamID == "all" and not isPugRaid)
            or (teamID ~= "all" and not pugsSelected
                and type(raid) == "table" and tostring(raid.team or "main") == tostring(teamID))
        if type(raid) == "table"
            and LV.Seasons:RaidMatchesRange(guildKey, raid, range, self:SelectedSeasonFilter())
            and matchesTeam then
            raidRows[#raidRows + 1] = { id = raidID, raid = raid }
        end
    end
    table.sort(raidRows, function(a, b)
        local ast = tonumber(a.raid.st) or 0
        local bst = tonumber(b.raid.st) or 0
        if ast ~= bst then
            return ast > bst
        end
        return compareText(a.id, b.id)
    end)

    for _, raidRow in ipairs(raidRows) do
        local raid = raidRow.raid
        local statusByID = {}

        for id, _ in pairs(raid.p or {}) do
            statusByID[id] = "here"
        end
        for id, _ in pairs(raid.b or {}) do
            statusByID[id] = "bench"
        end
        for id, _ in pairs(raid.late or {}) do
            statusByID[id] = "late"
        end
        for id, _ in pairs(raid.out or {}) do
            statusByID[id] = "out"
        end
        for id, _ in pairs(raid.noshow or {}) do
            statusByID[id] = "noshow"
        end

        local grouped = {}
        groupedByRaid[raidRow.id] = grouped
        for id, status in pairs(statusByID) do
            self:AddRollupCandidate(guildKey, record, players, grouped, id, status, showPugs and true or false)
        end

        for rollupID, choice in pairs(grouped) do
            local row = players[rollupID]
            local firstGuildRaidAt = row and firstGuildRaidByPlayer[rollupID]
            local beforeJoin = row and row.rosterTag ~= "pug" and firstGuildRaidAt
                and not LV.Store:IsGlobalPugTeam(raid.team)
                and (tonumber(raid.st) or 0) < firstGuildRaidAt
            if row and choice and not beforeJoin then
                if choice.status == "bench" then
                    row.here = (row.here or 0) + 1
                else
                    row[choice.status] = (row[choice.status] or 0) + 1
                end
                if choice.status == "here" or choice.status == "bench" or choice.status == "late" then
                    row.attended = row.attended + 1
                end
                if choice.status ~= "empty" then
                    row.total = row.total + 1
                end
            end
        end
    end

    local trackingByTeam = {}
    for _, raidRow in ipairs(raidRows) do
        local raidTeamID = raidRow.raid.team or "main"
        if not trackingByTeam[raidTeamID] then
            trackingByTeam[raidTeamID] = self:TeamTracking(guildKey, LV.Store:GetTeamByID(record, raidTeamID))
        end
    end

    for _, row in pairs(players) do
        row.firstGuildRaidAt = firstGuildRaidByPlayer[row.id]
        row.prejoin = 0
        local untracked = 0
        for _, raidRow in ipairs(raidRows) do
            local choice = groupedByRaid[raidRow.id] and groupedByRaid[raidRow.id][row.id]
            local beforeJoin = row.rosterTag ~= "pug" and row.firstGuildRaidAt
                and not LV.Store:IsGlobalPugTeam(raidRow.raid.team)
                and (tonumber(raidRow.raid.st) or 0) < row.firstGuildRaidAt
            if beforeJoin then
                row.prejoin = row.prejoin + 1
            end
            -- Pugs are never expected, and a raid still running may yet see them join.
            local status = choice and choice.status or "empty"
            if status == "empty" and not beforeJoin and row.rosterTag ~= "pug"
                and not LV.Store:IsGlobalPugTeam(raidRow.raid.team)
                and tostring(record.cur or "") ~= tostring(raidRow.id) then
                status = self:MissedRaidStatus(trackingByTeam[raidRow.raid.team or "main"], raidRow.raid, row.id)
                if status == "noshow" then
                    row.noshow = row.noshow + 1
                    row.total = row.total + 1
                end
            end
            if status then
                row.nights[#row.nights + 1] = {
                    raidID = raidRow.id,
                    raid = raidRow.raid,
                    status = beforeJoin and "prejoin" or status,
                    actorID = not beforeJoin and choice and choice.actorID or nil,
                    actorName = not beforeJoin and choice and choice.actorName or nil,
                }
            else
                untracked = untracked + 1
            end
        end
        row.eligibleRaids = math.max(0, #raidRows - row.prejoin - untracked)
    end

    local rows = {}
    for _, row in pairs(players) do
        rows[#rows + 1] = row
    end

    table.sort(rows, function(a, b)
        local aRate = self:AttendanceMeterRate(a)
        local bRate = self:AttendanceMeterRate(b)
        if aRate ~= bRate then
            return aRate > bRate
        end
        if a.eligibleRaids ~= b.eligibleRaids then
            return a.eligibleRaids > b.eligibleRaids
        end
        return compareText(a.name, b.name)
    end)

    local guildRows = {}
    local pugRows = {}
    for _, row in ipairs(rows) do
        if row.rosterTag == "pug" then
            pugRows[#pugRows + 1] = row
        else
            guildRows[#guildRows + 1] = row
        end
    end

    return rows, #raidRows, #raidRows, guildRows, pugRows
end

function LV.UI:TeamRosterAccess(guildKey, record)
    local canManage = LV.Guild:CanModifySession()
    if not guildKey or type(record) ~= "table" then
        return canManage, false
    end
    local playerNameID = LV.Store:NameID(guildKey, LV.Util:PlayerFullName())
    for _, team in ipairs((record.cfg and record.cfg.teams) or {}) do
        if type(team) == "table" and type(team.ro) == "table" and team.ro[playerNameID] then
            return canManage, true
        end
    end
    return canManage, false
end

function LV.UI:TeamRosterCandidates(guildKey, record, teamID)
    local candidatesByID = {}
    local function include(nameID, source)
        nameID = tonumber(nameID)
        local fullName = nameID and LV.Store:DictionaryValue(guildKey, "n", nameID) or ""
        if fullName == "" then
            return
        end
        local candidate = candidatesByID[nameID]
        if not candidate then
            candidate = {
                id = nameID,
                fullName = fullName,
                name = LV.Util:ShortName(fullName),
            }
            candidatesByID[nameID] = candidate
        end
        candidate[source] = true
    end

    for nameID in pairs((record and record.gr) or {}) do
        include(nameID, "guild")
    end
    local team = LV.Store:GetTeamByID(record, teamID)
    for nameID in pairs((team and team.ro) or {}) do
        include(nameID, "teamRoster")
    end
    for _, raid in pairs((record and record.r) or {}) do
        if type(raid) == "table" and tostring(raid.team or "main") == tostring(teamID or "main") then
            for _, map in ipairs({ raid.p, raid.b, raid.late, raid.out, raid.noshow }) do
                for nameID in pairs(map or {}) do
                    include(nameID, "raid")
                end
            end
            for _, kill in ipairs(raid.kills or {}) do
                for _, list in ipairs({ kill.p, kill.bench, kill.late, kill.out, kill.noshow }) do
                    for _, nameID in ipairs(list or {}) do
                        include(nameID, "raid")
                    end
                end
            end
        end
    end

    local candidates = {}
    for _, candidate in pairs(candidatesByID) do
        candidates[#candidates + 1] = candidate
    end
    table.sort(candidates, function(a, b)
        return compareText(a.name, b.name)
    end)
    return candidates
end

function LV.UI:LiveTeamRosterCandidates(guildInfo, query, limit)
    query = LV.Util:Trim(query):lower()
    limit = math.max(1, tonumber(limit) or 7)
    if #query < 2 then
        return {}
    end

    local candidates = {}
    local candidatesByName = {}
    local function include(fullName, className, source, fields)
        fullName = LV.Util:Trim(fullName)
        if fullName == "" then
            return
        end
        if not fullName:find("-", 1, true) then
            fullName = fullName .. "-" .. tostring((guildInfo and guildInfo.realm) or LV.Util:RealmName())
        end
        local shortName = LV.Util:ShortName(fullName)
        if not fullName:lower():find(query, 1, true) and not shortName:lower():find(query, 1, true) then
            return
        end

        local key = fullName:lower()
        local candidate = candidatesByName[key]
        if not candidate then
            candidate = {
                fullName = fullName,
                name = shortName,
            }
            candidatesByName[key] = candidate
            candidates[#candidates + 1] = candidate
        end
        candidate[source] = true
        candidate.className = LV.Util:Trim(className) ~= "" and LV.Util:Trim(className) or candidate.className
        for field, value in pairs(fields or {}) do
            candidate[field] = value
        end
    end

    local function inspectUnit(unit)
        if #candidates >= limit or type(UnitExists) ~= "function" or not UnitExists(unit) then
            return
        end
        local _, className = UnitClass(unit)
        include(LV.Util:UnitFullName(unit), className, "currentRaid", {
            liveGuild = type(UnitIsInMyGuild) == "function" and UnitIsInMyGuild(unit) or false,
        })
    end

    inspectUnit("player")
    if type(IsInRaid) == "function" and IsInRaid() then
        for index = 1, (tonumber(GetNumGroupMembers()) or 0) do
            inspectUnit("raid" .. index)
        end
    elseif type(IsInGroup) == "function" and IsInGroup() then
        for index = 1, (tonumber(GetNumSubgroupMembers()) or 0) do
            inspectUnit("party" .. index)
        end
    end

    -- Read only Blizzard's already-loaded guild list. Do not request a full roster refresh here.
    local total = type(GetNumGuildMembers) == "function" and tonumber(GetNumGuildMembers()) or 0
    for index = 1, total do
        if #candidates >= limit then
            break
        end
        local name, rankName, rankIndex, _, classDisplayName, _, _, _, online, _, classFileName = GetGuildRosterInfo(index)
        include(name, classFileName or classDisplayName, "liveGuild", {
            rankName = LV.Util:Trim(rankName),
            rankIndex = tonumber(rankIndex) or 99,
            online = online and 1 or 0,
        })
    end

    return candidates
end

function LV.UI:ConfirmRosterImport(guildKey, value)
    local allowed, reason = LV.RosterTransfer:CanManage(guildKey)
    if not allowed then LV:Print(reason); return end
    local data, errorText = LV.RosterTransfer:Decode(value)
    if not data then LV:Print(errorText); return end
    if data.guildKey ~= guildKey then LV:Print("This roster belongs to a different guild."); return end
    local team
    team, errorText = LV.RosterTransfer:MatchingTeam(guildKey, data.team)
    if errorText then LV:Print(errorText); return end
    self:ShowConfirmationDialog({
        title = "Import Roster?",
        message = (team and "Replace the roster for " or "Create a roster for ") .. data.team
            .. " with " .. #data.rows .. " player(s)?\nTeam schedules and other teams are kept.",
        acceptText = "Import",
        onAccept = function()
            local imported, result = LV.RosterTransfer:Import(guildKey, value)
            if imported then
                self.rosterTeamID, self.rosterSelectedNameID, self.rosterCandidateID = imported.id, nil, nil
                LV:Print("Imported " .. result .. " players into " .. imported.name .. ".")
                self:Refresh()
            else LV:Print(result) end
        end,
    })
end

function LV.UI:ShowRosterStringDialog(guildKey, teamID, exporting)
    local value, data
    if exporting then
        value, data = LV.RosterTransfer:Export(guildKey, teamID)
        if not value then LV:Print(data); return end
    end
    local layer = self.rosterStringModal
    if not layer then
        layer = CreateFrame("Frame", nil, self.frame, "BackdropTemplate")
        layer:SetAllPoints(self.frame)
        layer:SetFrameStrata("FULLSCREEN_DIALOG")
        layer:SetFrameLevel(self.frame:GetFrameLevel() + 400)
        layer:SetToplevel(true)
        layer:EnableMouse(true)
        LV.Widgets:ApplyBackdrop(layer, LV.Widgets.colors.overlay, LV.Widgets.colors.transparent)
        local dialog = CreateFrame("Frame", nil, layer, "BackdropTemplate")
        dialog:SetSize(590, 310)
        dialog:SetPoint("CENTER")
        dialog:SetFrameLevel(layer:GetFrameLevel() + 1)
        dialog:EnableMouse(true)
        LV.Widgets:ApplyBackdrop(dialog, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.borderStrong)
        layer.dialog = dialog
        dialog.title = LV.Widgets:Text(dialog, "", "large")
        dialog.title:SetPoint("TOPLEFT", 20, -18)
        dialog.hint = LV.Widgets:Text(dialog, "")
        dialog.hint:SetPoint("TOPLEFT", 20, -50)
        dialog.hint:SetWidth(550)
        dialog.hint:SetTextColor(unpack(LV.Widgets.colors.muted))
        local scroll = CreateFrame("ScrollFrame", nil, dialog, "UIPanelScrollFrameTemplate,BackdropTemplate")
        scroll:SetPoint("TOPLEFT", 20, -92)
        scroll:SetPoint("BOTTOMRIGHT", -42, 58)
        LV.Widgets:ApplyBackdrop(scroll, LV.Widgets.colors.control, LV.Widgets.colors.border)
        dialog.edit = CreateFrame("EditBox", nil, scroll)
        dialog.edit:SetWidth(520)
        dialog.edit:SetHeight(140)
        dialog.edit:SetMultiLine(true)
        dialog.edit:SetAutoFocus(false)
        dialog.edit:SetFontObject(GameFontHighlightSmall)
        dialog.edit:SetTextInsets(7, 7, 7, 7)
        dialog.edit:SetMaxLetters(254096)
        scroll:SetScrollChild(dialog.edit)
        dialog.edit:SetScript("OnTextChanged", function() scroll:UpdateScrollChildRect() end)
        dialog.edit:SetScript("OnCursorChanged", function(_, _, y, _, height)
            local position, visible = scroll:GetVerticalScroll(), scroll:GetHeight()
            y = -y
            if y < position then scroll:SetVerticalScroll(math.max(0, y))
            elseif y + height > position + visible then scroll:SetVerticalScroll(y + height - visible) end
        end)
        dialog.edit:SetScript("OnEscapePressed", function() layer:Hide() end)
        dialog.cancel = LV.Widgets:Button(dialog, "Close", 88, 28, function() layer:Hide() end)
        dialog.cancel:SetPoint("BOTTOMRIGHT", -20, 18)
        dialog.accept = LV.Widgets:Button(dialog, "Import", 100, 28, function()
            local text, key = dialog.edit:GetText(), layer.guildKey
            layer:Hide()
            self:ConfirmRosterImport(key, text)
        end, "success")
        dialog.accept:SetPoint("RIGHT", dialog.cancel, "LEFT", -10, 0)
        self.rosterStringModal = layer
    end
    layer.guildKey = guildKey
    local dialog = layer.dialog
    dialog.title:SetText(exporting and ("Export Roster: " .. data.team) or "Import Roster")
    dialog.hint:SetText(exporting and "Press Ctrl+C to copy this team's roster string."
        or "Paste a PopLoot roster string. You will confirm the team and player count before importing.")
    dialog.accept:SetShown(not exporting)
    dialog.cancel.text:SetText(exporting and "Close" or "Cancel")
    dialog.edit:SetText(value or "")
    layer:Show()
    layer:Raise()
    dialog.edit:SetFocus()
    dialog.edit:HighlightText()
end

-- "2 tanks, 4 healers, 5 melee, 8 ranged, 6 other". Other covers helpers and
-- players without a role, so the numbers always add up to the player total.
function LV.UI:RosterRoleSummary(grouped)
    local function count(role)
        return #(grouped[role] or {})
    end
    local tanks, healers = count("tank"), count("healer")
    local other = count("helper") + count("unassigned")
    return tanks .. (tanks == 1 and " tank, " or " tanks, ")
        .. healers .. (healers == 1 and " healer, " or " healers, ")
        .. count("melee") .. " melee, "
        .. count("ranged") .. " ranged"
        .. (other > 0 and (", " .. other .. " other") or "")
end

function LV.UI:RenderTeamRoster()
    local guildInfo = self:CurrentGuildOrMessage()
    if not guildInfo then
        return
    end
    local record = LV.Store:GuildRecord(guildInfo.key)
    local cfg = record and record.cfg
    local teams = (cfg and cfg.teams) or {}
    local canManageRoster, isRosterMember = self:TeamRosterAccess(guildInfo.key, record)
    if #teams == 0 or (not canManageRoster and not isRosterMember) then
        self:SetPageHeader("Roster", "Roster access is limited to authorized managers and listed team members.", guildInfo)
        local message = LV.Widgets:Text(self.content, "You are not currently listed on a raid-team roster.")
        message:SetPoint("TOPLEFT", 24, -112)
        message:SetTextColor(unpack(LV.Widgets.colors.muted))
        return
    end

    local team = LV.Store:GetTeamByID(record, self.rosterTeamID)
    if not team then
        team = teams[1]
        self.rosterTeamID = team.id
        self.rosterSelectedNameID = nil
        self.rosterCandidateID = nil
    end
    self.rosterInitialLoad = self.rosterInitialLoad or {}
    if not self.rosterInitialLoad[guildInfo.key] then
        self.rosterInitialLoad[guildInfo.key] = true
        if LV.RosterSync then
            LV.RosterSync:RequestLatest(true)
        end
    end
    local roster = LV.Store:TeamRoster(guildInfo.key, team.id) or {}
    local colors = LV.Widgets.colors
    local inspectorWidth = 300
    local contentWidth = math.max(820, tonumber(self.content:GetWidth()) or 820)
    local listWidth = contentWidth - inspectorWidth

    -- Group the roster by role up front so the header can show the counts.
    local grouped = {}
    for _, role in ipairs(teamRosterRoleOrder) do
        grouped[role] = {}
    end
    local playerCount = 0
    for nameID, rosterAssignment in pairs(roster) do
        local fullName = LV.Store:DictionaryValue(guildInfo.key, "n", nameID)
        local rosterType = type(rosterAssignment) == "table" and rosterAssignment.t or nil
        local primaryRole = rosterType == "helper" and "helper"
            or (type(rosterAssignment) == "table" and rosterAssignment.p or nil)
        primaryRole = grouped[primaryRole] and primaryRole or "unassigned"
        if fullName ~= "" and grouped[primaryRole] then
            playerCount = playerCount + 1
            grouped[primaryRole][#grouped[primaryRole] + 1] = {
                id = tonumber(nameID) or nameID,
                fullName = fullName,
                name = LV.Util:ShortName(fullName),
                assignment = rosterAssignment,
            }
        end
    end
    self:SetPageHeader("Roster", self:RosterRoleSummary(grouped)
        .. (canManageRoster and "" or " (read-only)"), guildInfo)
    self:SetHeaderStats({
        { tostring(playerCount), playerCount == 1 and "Player" or "Players" },
    })

    -- Team tabs, with the add/find box at the right end of the row.
    local tabHost = CreateFrame("Frame", nil, self.content)
    tabHost:SetPoint("TOPLEFT", 22, -84)
    local tabSpace = math.max(200, listWidth - 294)
    tabHost:SetSize(tabSpace, 38)
    local function selectTeam(teamID)
        self.rosterTeamID = teamID
        self.rosterSelectedNameID = nil
        self.rosterCandidateID = nil
        self.rosterSearch = ""
        self:Refresh()
    end
    local tabs, tabsWidth = {}, 0
    for _, tabTeam in ipairs(teams) do
        local teamID = tabTeam.id
        local tab = LV.Widgets:Tab(tabHost, tabTeam.name, 120, 38, function()
            selectTeam(teamID)
        end)
        local tabWidth = math.max(72, math.ceil(tonumber(tab.text:GetStringWidth()) or 96) + 24)
        tab:SetWidth(tabWidth)
        tab:SetPoint("LEFT", tabsWidth, 0)
        LV.Widgets:SetButtonActive(tab, teamID == team.id)
        tabs[#tabs + 1] = tab
        tabsWidth = tabsWidth + tabWidth + 4
    end
    -- Too many or too long team names to fit beside the search box: use a menu.
    if tabsWidth - 4 > tabSpace then
        for _, tab in ipairs(tabs) do
            tab:Hide()
        end
        local teamChoices = {}
        for _, choice in ipairs(teams) do
            teamChoices[#teamChoices + 1] = { value = choice.id, label = choice.name }
        end
        local teamPicker = LV.Widgets:Dropdown(tabHost, teamChoices, function()
            return team.id
        end, selectTeam, math.min(240, tabSpace))
        teamPicker:SetPoint("LEFT")
    end

    local candidates = self:TeamRosterCandidates(guildInfo.key, record, team.id)
    local searchWidth = 180
    local search = LV.Widgets:EditBox(self.content, searchWidth, 26)
    search:SetPoint("TOPLEFT", listWidth - searchWidth - 80, -90)
    search:SetText(self.rosterSearch or "")
    LV.Widgets:SetTooltip(search, "Find a player to add. A full Name-Realm adds anyone outside the saved player list.")
    local searchHint = search:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    searchHint:SetPoint("LEFT", 8, 0)
    searchHint:SetText("Add a player")
    searchHint:SetTextColor(unpack(colors.textMuted))
    searchHint:SetShown((self.rosterSearch or "") == "")

    local resultFrame = CreateFrame("Frame", nil, self.content, "BackdropTemplate")
    resultFrame:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -2)
    resultFrame:SetSize(searchWidth + 140, 8)
    resultFrame:SetFrameStrata("TOOLTIP")
    resultFrame:SetFrameLevel(self.frame:GetFrameLevel() + 600)
    LV.Widgets:ApplyBackdrop(resultFrame, colors.canvasAlt, colors.borderStrong)
    resultFrame:Hide()
    local resultRows = {}
    for index = 1, 7 do
        local row = LV.Widgets:Button(resultFrame, "", searchWidth + 136, 24, nil, "menu")
        row.text:ClearAllPoints()
        row.text:SetPoint("LEFT", 10, 0)
        row.text:SetPoint("RIGHT", -8, 0)
        row.text:SetJustifyH("LEFT")
        row.text:SetWordWrap(false)
        row:SetPoint("TOPLEFT", 2, -2 - ((index - 1) * 24))
        resultRows[index] = row
    end

    local function resolveCandidate(candidate)
        if type(candidate) ~= "table" then
            return nil
        end
        local nameID = tonumber(candidate.id)
        if nameID then
            return nameID
        end

        local fullName = LV.Util:Trim(candidate.fullName)
        if fullName == "" or not fullName:find("-", 1, true) then
            return nil
        end
        if candidate.liveGuild then
            LV.Store:AddRosterMember(guildInfo.key, fullName, {
                r = tonumber(candidate.rankIndex) or 99,
                rn = LV.Util:Trim(candidate.rankName),
                c = self:NormalizeClassToken(candidate.className),
                onl = candidate.online,
            })
        end
        nameID = LV.Store:NameID(guildInfo.key, fullName)
        if nameID then
            local className = self:NormalizeClassToken(candidate.className)
            if className ~= "" then
                LV.Store:SetPlayerClass(guildInfo.key, nameID, className)
            end
            candidate.id = nameID
        end
        return nameID
    end

    local function filteredCandidates(query)
        local rawQuery = LV.Util:Trim(query)
        query = rawQuery:lower()
        local matches = {}
        local matchedNames = {}
        if query == "" then
            return matches
        end
        local function include(candidate)
            local key = candidate and LV.Util:Trim(candidate.fullName):lower() or ""
            if key == "" or matchedNames[key] or #matches >= #resultRows then
                return
            end
            matchedNames[key] = true
            matches[#matches + 1] = candidate
        end
        for _, candidate in ipairs(candidates) do
            if candidate.fullName:lower():find(query, 1, true)
                or candidate.name:lower():find(query, 1, true) then
                include(candidate)
            end
        end
        for _, candidate in ipairs(self:LiveTeamRosterCandidates(guildInfo, rawQuery, #resultRows)) do
            include(candidate)
        end
        if rawQuery:match("^[^%s%-]+%-%S+$") and not matchedNames[query] then
            include({
                fullName = rawQuery,
                name = LV.Util:ShortName(rawQuery),
                manual = true,
            })
        end
        return matches
    end

    local function updateResults(value)
        self.rosterSearch = value
        searchHint:SetShown(LV.Util:Trim(value) == "")
        local chosenID = tonumber(self.rosterCandidateID)
        local chosenName = chosenID and LV.Store:DictionaryValue(guildInfo.key, "n", chosenID) or ""
        local normalizedQuery = LV.Util:Trim(value):lower()
        if chosenName ~= "" and normalizedQuery ~= chosenName:lower()
            and normalizedQuery ~= LV.Util:ShortName(chosenName):lower() then
            self.rosterCandidateID = nil
        end
        local matches = canManageRoster and filteredCandidates(value) or {}
        for index, row in ipairs(resultRows) do
            local candidate = matches[index]
            row:SetShown(candidate ~= nil)
            if candidate then
                local source = candidate.manual and "Manual character"
                    or candidate.currentRaid and "Current raid"
                    or candidate.liveGuild and "Live guild roster"
                    or candidate.teamRoster and "Team roster"
                    or candidate.guild and "Guild"
                    or "Raid history"
                if candidate.guild and candidate.raid then
                    source = "Guild + raid history"
                end
                row.text:SetText(candidate.fullName .. "  |cff858f96" .. source .. "|r")
                row.candidate = candidate
                row:SetScript("OnClick", function()
                    local nameID = resolveCandidate(candidate)
                    if not nameID then
                        return
                    end
                    self.rosterCandidateID = nameID
                    self.rosterSelectedNameID = nameID
                    self.rosterSearch = candidate.fullName
                    resultFrame:Hide()
                    self:Refresh()
                end)
            end
        end
        resultFrame:SetHeight(math.max(8, (#matches * 24) + 4))
        resultFrame:SetShown(#matches > 0)
        return matches
    end

    search:SetScript("OnTextChanged", function(edit, userInput)
        -- Filling the box after a pick also fires this; only typing opens the list.
        if userInput then
            updateResults(edit:GetText())
        else
            searchHint:SetShown(LV.Util:Trim(edit:GetText()) == "")
        end
    end)
    search:SetScript("OnEscapePressed", function(edit)
        resultFrame:Hide()
        edit:ClearFocus()
    end)

    local add = LV.Widgets:Button(self.content, "Add", 56, 26, function()
        if not canManageRoster then
            return
        end
        local nameID = tonumber(self.rosterCandidateID)
        if not nameID then
            local matches = filteredCandidates(search:GetText())
            local rawQuery = LV.Util:Trim(search:GetText()):lower()
            local exactMatch
            local exactMatches = 0
            for _, candidate in ipairs(matches) do
                if candidate.fullName:lower() == rawQuery or candidate.name:lower() == rawQuery then
                    exactMatch = candidate
                    exactMatches = exactMatches + 1
                end
            end
            if exactMatches == 1 then
                nameID = resolveCandidate(exactMatch)
            end
        end
        if not nameID then
            LV:Print("Choose a search result, or enter an exact full Name-Realm for an outside player.")
            return
        end
        self.rosterSelectedNameID = nameID
        self.rosterCandidateID = nameID
        self.rosterSearch = LV.Store:DictionaryValue(guildInfo.key, "n", nameID)
        self:Refresh()
    end, "primary")
    add:SetPoint("LEFT", search, "RIGHT", 8, 0)
    search:SetShown(canManageRoster)
    add:SetShown(canManageRoster)
    search:SetScript("OnEnterPressed", function(edit)
        edit:ClearFocus()
        add:Click()
    end)

    -- Toolbar: invite controls on the left, roster transfer behind one menu.
    local toolbar = self:CreateToolbar(-122, 46, inspectorWidth)
    local inviteWindow = LV.Raid and LV.Raid.RaidInviteWindow
        and LV.Raid:RaidInviteWindow(team, cfg.alwaysShowRosterInvites)
    local transferAllowed, transferReason = LV.RosterTransfer:CanManage(guildInfo.key)
    local transferButton = LV.Widgets:Button(toolbar, "Transfer", 92, 28)
    transferButton.text:ClearAllPoints()
    transferButton.text:SetPoint("LEFT", 12, 0)
    transferButton.chevron = LV.Widgets:Glyph(transferButton, "chevron", 12, colors.textMuted)
    transferButton.chevron:SetPoint("RIGHT", -8, 0)
    transferButton:SetPoint("RIGHT", -18, 0)
    LV.Widgets:SetTooltip(transferButton, transferAllowed
        and "Import, export, or send this team's roster." or transferReason)
    transferButton:SetScript("OnClick", function()
        LV.Widgets:ShowMenu(transferButton, {
            { title = true, text = tostring(team.name) .. " roster" },
            { text = "Import roster string", disabled = not transferAllowed, onClick = function()
                self:ShowRosterStringDialog(guildInfo.key, team.id, false)
            end },
            { text = "Export roster string", disabled = not transferAllowed, onClick = function()
                self:ShowRosterStringDialog(guildInfo.key, team.id, true)
            end },
            { text = "Send to player or group...", disabled = not transferAllowed, onClick = function()
                self:ShowTextEntryDialog({
                    title = "Send Roster",
                    hint = "Send to: name, Name-Realm, group, or raid. Each recipient confirms before importing.",
                    acceptText = "Send",
                    initialValue = self.rosterTransferTarget or "",
                    onAccept = function(value)
                        self.rosterTransferTarget = value
                        local _, message = LV.RosterTransfer:Send(guildInfo.key, team.id, value)
                        LV:Print(message)
                    end,
                })
            end },
        })
    end)

    if inviteWindow then
        self.rosterInviteFilters = self.rosterInviteFilters or {}
        local selectedInviteFilter = self.rosterInviteFilters[team.id] or "raiders"
        local minutesUntil = math.ceil(((tonumber(inviteWindow.scheduledStartAt) or LV.Util:ServerNow())
            - LV.Util:ServerNow()) / 60)
        local activeSession = LV.Raid:GetActiveSession()
        local tracking = activeSession and tostring(activeSession.team or "main") == tostring(team.id)
        local timingText = tracking and "Raid in progress"
            or inviteWindow.always and "Always available"
            or minutesUntil > 0 and ("Starts in " .. tostring(minutesUntil) .. " min")
            or minutesUntil == 0 and "Raid time is now"
            or ("Raid time was " .. tostring(-minutesUntil) .. " min ago")
        local inviteLabel = self:ToolbarLabel(toolbar, "Invite")
        inviteLabel:SetPoint("LEFT", 24, 0)
        local inviteFilter = LV.Widgets:Dropdown(toolbar, rosterInviteFilterValues, function()
            return self.rosterInviteFilters[team.id] or "raiders"
        end, function(value)
            self.rosterInviteFilters[team.id] = value
            self:Refresh()
        end, 110)
        inviteFilter:SetPoint("LEFT", inviteLabel, "RIGHT", 10, 0)
        LV.Widgets:SetTooltip(inviteFilter,
            timingText .. ". Raiders+ invites Raiders. Trials+ also includes Trials. Helpers+ also includes Helpers. All includes Socials.")

        local inviteActive = LV.Raid:IsRosterInviteActive()
        local canInvite = LV.Raid:CanInviteRoster()
        local inviteCandidates = LV.Raid:RosterInviteCandidates(guildInfo.key, team.id, selectedInviteFilter)
        local invite = LV.Widgets:Button(toolbar, "Invite " .. tostring(#inviteCandidates), 84, 28, function()
            local filter = self.rosterInviteFilters[team.id] or selectedInviteFilter
            local ok, result = LV.Raid:StartRosterInvites(guildInfo.key, team.id, filter)
            if not ok then
                LV:Print(result or "Unable to invite the roster.")
            end
            self:Refresh()
        end, "primary")
        invite:SetPoint("LEFT", inviteFilter, "RIGHT", 8, 0)
        invite:SetEnabled(canInvite and not inviteActive)
        LV.Widgets:SetTooltip(invite, canInvite
            and "Invite Team: invites matching roster players who are not already in your party or raid."
            or "You must be the group leader or an assistant to invite players.")

        local statusText = timingText
        if LV.Raid.inviteQueue and tostring(LV.Raid.inviteQueue.teamID) == tostring(team.id) then
            statusText = LV.Raid.inviteQueue.status or statusText
        elseif LV.Raid.lastInviteStatus and tostring(LV.Raid.lastInviteStatus.teamID) == tostring(team.id) then
            statusText = LV.Raid.lastInviteStatus.text or statusText
        end
        local status = toolbar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        status:SetPoint("LEFT", invite, "RIGHT", 12, 0)
        status:SetPoint("RIGHT", transferButton, "LEFT", -12, 0)
        status:SetJustifyH("LEFT")
        status:SetWordWrap(false)
        status:SetText(statusText)
        status:SetTextColor(unpack(colors.textMuted))
    else
        local note = self:ToolbarLabel(toolbar, canManageRoster
            and "Invites open around this team's scheduled raid time."
            or "You are listed on this roster. Changes require roster authority.")
        note:SetPoint("LEFT", 24, 0)
    end

    -- Selected player state, shared by the list and the inspector.
    local selectedNameID = tonumber(self.rosterSelectedNameID)
    local selectedFullName = selectedNameID and LV.Store:DictionaryValue(guildInfo.key, "n", selectedNameID) or ""
    local function loadRosterForm(teamID)
        local formTeam = LV.Store:GetTeamByID(record, teamID) or team
        local formRoster = LV.Store:TeamRoster(guildInfo.key, formTeam.id) or {}
        local formAssignment = selectedNameID and formRoster[selectedNameID] or nil
        self.rosterFormGuildKey = guildInfo.key
        self.rosterFormPlayerID = selectedNameID
        self.rosterFormTeamID = formTeam.id
        self.rosterFormType = formAssignment and formAssignment.t or "raider"
        self.rosterFormPrimaryRole = formAssignment and formAssignment.p or ""
        self.rosterFormSecondaryRole = formAssignment and formAssignment.s or ""
        return formAssignment
    end
    if selectedFullName == "" then
        self.rosterFormPlayerID = nil
    elseif self.rosterFormGuildKey ~= guildInfo.key
        or tonumber(self.rosterFormPlayerID) ~= selectedNameID
        or not LV.Store:GetTeamByID(record, self.rosterFormTeamID) then
        loadRosterForm(team.id)
    end

    local function removeFromTeam(nameID, teamID)
        local removeTeam = LV.Store:GetTeamByID(record, teamID) or team
        local removeRoster = LV.Store:TeamRoster(guildInfo.key, removeTeam.id) or {}
        local previous = removeRoster[nameID]
        if previous and LV.Store:RemoveTeamRosterPlayer(guildInfo.key, removeTeam.id, nameID) then
            if LV.RosterSync then
                LV.RosterSync:PublishPlayer(guildInfo.key, removeTeam.id, nameID, previous, true)
            end
            local removedName = LV.Store:DictionaryValue(guildInfo.key, "n", nameID)
            LV:Print("Removed " .. LV.Util:ShortName(removedName) .. " from " .. tostring(removeTeam.name) .. ".")
            if tonumber(self.rosterSelectedNameID) == tonumber(nameID) then
                self.rosterFormPlayerID = nil
            end
            self:Refresh()
        end
    end

    -- Role lists.
    local scroll, rosterContent = LV.Widgets:ScrollFrame(self.content)
    scroll:SetPoint("TOPLEFT", 0, -172)
    scroll:SetPoint("BOTTOMRIGHT", self.content, "BOTTOMRIGHT", -(inspectorWidth + 4), 12)
    local rowWidth = listWidth - 36
    rosterContent:SetWidth(rowWidth)
    local y = -4
    local anyPlayers = false
    for _, role in ipairs(teamRosterRoleOrder) do
        local entries = grouped[role]
        if #entries > 0 or (role ~= "helper" and role ~= "unassigned") then
            table.sort(entries, function(a, b) return compareText(a.name, b.name) end)
            local heading = rosterContent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            heading:SetText(string.upper(teamRosterRoleLabels[role]) .. "  " .. tostring(#entries))
            heading:SetTextColor(unpack(colors.sectionTitle))
            heading:SetPoint("TOPLEFT", 24, y - 10)
            local rule = rosterContent:CreateTexture(nil, "ARTWORK")
            rule:SetTexture("Interface\\Buttons\\WHITE8x8")
            rule:SetVertexColor(unpack(colors.border))
            rule:SetHeight(1)
            rule:SetPoint("LEFT", heading, "RIGHT", 10, 0)
            rule:SetPoint("RIGHT", rosterContent, "RIGHT", -8, 0)
            y = y - 30
            if #entries == 0 then
                local empty = rosterContent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
                empty:SetText("No players assigned")
                empty:SetTextColor(unpack(colors.textMuted))
                empty:SetPoint("TOPLEFT", 24, y - 4)
                y = y - 22
            end
            for index, entry in ipairs(entries) do
                anyPlayers = true
                local entryID = entry.id
                local selected = tonumber(entryID) == selectedNameID
                local rowColor = selected and colors.accentSoft or LV.Widgets:RowColor(index)
                local row = CreateFrame("Button", nil, rosterContent, "BackdropTemplate")
                row:SetPoint("TOPLEFT", 8, y)
                row:SetSize(rowWidth - 8, 28)
                LV.Widgets:ApplyBackdrop(row, rowColor, colors.transparent)
                local bar = LV.Widgets:SelectionBar(row)
                bar:SetShown(selected)

                local nameText = LV.Widgets:Text(row, entry.name)
                nameText:SetPoint("LEFT", 16, 0)
                nameText:SetWidth(math.floor(rowWidth * 0.42))
                nameText:SetWordWrap(false)
                self:SetNameClassColor(nameText, guildInfo.key, entryID)

                local details = {}
                local rosterType = entry.assignment.t or "raider"
                if rosterType ~= "raider" then
                    details[#details + 1] = teamRosterTypeLabels[rosterType] or rosterType
                end
                local rosterTag, mainID = LV.Guild:InferRosterTag(guildInfo.key, entryID)
                if rosterTag == "alt" then
                    local mainName = LV.Store:DictionaryValue(guildInfo.key, "n", mainID)
                    details[#details + 1] = "Alt" .. (mainName ~= "" and (" of " .. LV.Util:ShortName(mainName)) or "")
                end
                local secondaryLabel = entry.assignment.s and teamRosterRoleLabels[entry.assignment.s] or nil
                if secondaryLabel then
                    details[#details + 1] = "Also " .. secondaryLabel:gsub("s$", "")
                end
                local detailText = LV.Widgets:Text(row, table.concat(details, " · "))
                detailText:SetPoint("LEFT", nameText, "RIGHT", 8, 0)
                detailText:SetPoint("RIGHT", -36, 0)
                detailText:SetJustifyH("LEFT")
                detailText:SetWordWrap(false)
                detailText:SetTextColor(unpack(colors.textMuted))

                local more
                local function selectEntry()
                    self.rosterSelectedNameID = entryID
                    self.rosterCandidateID = entryID
                    self.rosterSearch = ""
                    self:Refresh()
                end
                row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
                row:SetScript("OnClick", function(_, mouseButton)
                    if mouseButton == "RightButton" then
                        if more then
                            more:OpenMenu()
                        end
                        return
                    end
                    selectEntry()
                end)
                row:SetScript("OnEnter", function()
                    if not selected then
                        row:SetBackdropColor(unpack(colors.surfaceHover))
                    end
                end)
                row:SetScript("OnLeave", function()
                    row:SetBackdropColor(unpack(rowColor))
                end)
                more = LV.Widgets:RowMenuButton(row, function()
                    return {
                        { title = true, text = entry.name },
                        { text = "Edit assignment", onClick = selectEntry },
                        { separator = true },
                        { text = "Remove from " .. tostring(team.name), danger = true,
                            disabled = not canManageRoster, onClick = function()
                                removeFromTeam(entryID, team.id)
                            end },
                    }
                end, selected)
                more:SetPoint("RIGHT", -6, 0)
                y = y - 28
            end
            y = y - 8
        end
    end
    if not anyPlayers then
        local empty = rosterContent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        empty:SetText(canManageRoster and "This team has no players yet. Use \"Add a player\" above to start the roster."
            or "This team has no players yet.")
        empty:SetTextColor(unpack(colors.textMuted))
        empty:SetPoint("TOPLEFT", 24, y - 8)
        y = y - 40
    end
    rosterContent:SetHeight(math.max(1, -y + 8))

    -- Inspector: the selected player's assignment.
    local inspector = CreateFrame("Frame", nil, self.content, "BackdropTemplate")
    inspector:SetPoint("TOPRIGHT", 0, -84)
    inspector:SetPoint("BOTTOMRIGHT", 0, 0)
    inspector:SetWidth(inspectorWidth)
    LV.Widgets:ApplyBackdrop(inspector, colors.canvasAlt, colors.transparent)
    local inspectorEdge = LV.Widgets:Line(inspector, 1, colors.border)
    inspectorEdge:ClearAllPoints()
    inspectorEdge:SetPoint("TOPLEFT")
    inspectorEdge:SetPoint("BOTTOMLEFT")
    inspectorEdge:SetWidth(1)

    local function inspectorHeading(text, yOffset)
        local heading = inspector:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        heading:SetText(string.upper(text))
        heading:SetTextColor(unpack(colors.sectionTitle))
        heading:SetPoint("TOPLEFT", 18, yOffset)
        return heading
    end

    if selectedFullName == "" then
        inspectorHeading("Selected player", -20)
        local empty = LV.Widgets:Text(inspector, canManageRoster
            and "Click a roster name, or add a player, to edit their team, type, and roles here."
            or "Click a roster name to see their assignment.")
        empty:SetPoint("TOPLEFT", 18, -44)
        empty:SetWidth(inspectorWidth - 36)
        empty:SetWordWrap(true)
        empty:SetTextColor(unpack(colors.textMuted))
        return
    end

    local formTeam = LV.Store:GetTeamByID(record, self.rosterFormTeamID) or team
    local formRoster = LV.Store:TeamRoster(guildInfo.key, formTeam.id) or {}
    local assignment = formRoster[selectedNameID]

    local selectedName = LV.Widgets:Text(inspector, LV.Util:ShortName(selectedFullName), "large")
    selectedName:SetPoint("TOPLEFT", 18, -18)
    selectedName:SetWidth(inspectorWidth - 36)
    selectedName:SetWordWrap(false)
    self:SetNameClassColor(selectedName, guildInfo.key, selectedNameID)
    local selectedTag, selectedMainID = LV.Guild:InferRosterTag(guildInfo.key, selectedNameID)
    local subtitle = selectedFullName
    if selectedTag == "alt" then
        local mainName = LV.Store:DictionaryValue(guildInfo.key, "n", selectedMainID)
        subtitle = "Alt" .. (mainName ~= "" and (" of " .. LV.Util:ShortName(mainName)) or "")
    end
    subtitle = subtitle .. (assignment and "" or "  ·  not on " .. tostring(formTeam.name))
    local selectedSubtitle = inspector:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    selectedSubtitle:SetPoint("TOPLEFT", selectedName, "BOTTOMLEFT", 0, -4)
    selectedSubtitle:SetWidth(inspectorWidth - 36)
    selectedSubtitle:SetJustifyH("LEFT")
    selectedSubtitle:SetWordWrap(false)
    selectedSubtitle:SetText(subtitle)
    selectedSubtitle:SetTextColor(unpack(colors.textMuted))

    local fieldWidth = inspectorWidth - 36
    inspectorHeading("Team", -74)
    local teamValues = {}
    for _, rosterTeam in ipairs(teams) do
        teamValues[#teamValues + 1] = { value = rosterTeam.id, label = rosterTeam.name }
    end
    local teamDropdown = LV.Widgets:Dropdown(inspector, teamValues, function()
        return self.rosterFormTeamID
    end, function(value)
        loadRosterForm(value)
        self:Refresh()
    end, fieldWidth)
    teamDropdown:SetPoint("TOPLEFT", 18, -92)
    teamDropdown:SetEnabled(canManageRoster)

    -- Flowing chip groups; each group is single-select.
    local function chipGroup(title, values, yOffset, getValue, setValue, isDisabled)
        inspectorHeading(title, yOffset)
        local chips = {}
        local x, rowY = 18, yOffset - 18
        for _, option in ipairs(values) do
            local optionValue = option.value
            local chip
            chip = LV.Widgets:Chip(inspector, option.label, function()
                setValue(optionValue)
                for _, other in ipairs(chips) do
                    other:SetSelected(other._lvValue == getValue())
                    other:SetEnabled(canManageRoster and not (isDisabled and isDisabled(other._lvValue)))
                end
            end, nil, colors.canvasAlt)
            chip._lvValue = optionValue
            if x + chip:GetWidth() > inspectorWidth - 18 then
                x = 18
                rowY = rowY - 30
            end
            chip:SetPoint("TOPLEFT", x, rowY)
            x = x + chip:GetWidth() + 6
            chip:SetSelected(optionValue == getValue())
            chip:SetEnabled(canManageRoster and not (isDisabled and isDisabled(optionValue)))
            chips[#chips + 1] = chip
        end
        return chips, rowY - 24
    end

    local typeChips, nextY = chipGroup("Type", teamRosterTypeValues, -134, function()
        return self.rosterFormType or "raider"
    end, function(value)
        self.rosterFormType = value
    end)
    local primaryOptions = {}
    for _, option in ipairs(teamRosterRoleValues) do
        if option.value ~= "" then
            primaryOptions[#primaryOptions + 1] = option
        end
    end
    local secondaryChips
    local primaryChips
    primaryChips, nextY = chipGroup("Primary role", primaryOptions, nextY - 16, function()
        return self.rosterFormPrimaryRole or ""
    end, function(value)
        self.rosterFormPrimaryRole = value
        if self.rosterFormSecondaryRole == value then
            self.rosterFormSecondaryRole = ""
        end
        for _, chip in ipairs(secondaryChips or {}) do
            chip:SetSelected(chip._lvValue == (self.rosterFormSecondaryRole or ""))
            chip:SetEnabled(canManageRoster and (chip._lvValue == "" or chip._lvValue ~= value))
        end
    end)
    secondaryChips, nextY = chipGroup("Secondary role", teamRosterSecondaryRoleValues, nextY - 16, function()
        return self.rosterFormSecondaryRole or ""
    end, function(value)
        self.rosterFormSecondaryRole = value ~= self.rosterFormPrimaryRole and value or ""
    end, function(value)
        return value ~= "" and value == (self.rosterFormPrimaryRole or "")
    end)

    local saveRoster = LV.Widgets:Button(inspector, assignment and "Save" or "Add to " .. tostring(formTeam.name), 120, 28, function()
        if not canManageRoster or not formTeam then
            return
        end
        if LV.Util:Trim(self.rosterFormPrimaryRole) == "" then
            LV:Print("Choose a primary role before saving the roster assignment.")
            return
        end
        local saved = LV.Store:SetTeamRosterPlayer(guildInfo.key, formTeam.id, selectedNameID,
            self.rosterFormType or "raider", self.rosterFormPrimaryRole, self.rosterFormSecondaryRole)
        if saved and LV.RosterSync then
            LV.RosterSync:PublishPlayer(guildInfo.key, formTeam.id, selectedNameID, saved, false)
        end
        if saved then
            self.rosterTeamID = formTeam.id
            self.rosterCandidateID = nil
            self.rosterSearch = ""
            LV:Print("Saved " .. LV.Util:ShortName(selectedFullName) .. " to " .. tostring(formTeam.name) .. ".")
            self:Refresh()
        end
    end, "primary")
    saveRoster:SetPoint("TOPLEFT", 18, nextY - 18)
    local saveTextWidth = math.ceil(tonumber(saveRoster.text:GetStringWidth()) or 96)
    saveRoster:SetWidth(math.min(fieldWidth, math.max(120, saveTextWidth + 28)))
    if saveTextWidth + 28 > fieldWidth then
        saveRoster.text:SetWidth(fieldWidth - 20)
        saveRoster.text:SetWordWrap(false)
    end
    saveRoster:SetEnabled(canManageRoster)

    if assignment and canManageRoster then
        local remove = LV.Widgets:Button(inspector, "Remove", 88, 28, function()
            removeFromTeam(selectedNameID, formTeam.id)
            loadRosterForm(formTeam.id)
        end, "danger")
        remove:SetPoint("LEFT", saveRoster, "RIGHT", 8, 0)
    end
end

function LV.UI:RenderAttendance()
    local guildInfo = self:CurrentGuildOrMessage()
    if not guildInfo then
        return
    end

    local record = LV.Store:GuildRecord(guildInfo.key)
    local cfg = LV.Store:GetConfig(guildInfo.key)
    self.attendanceSeason = self:SelectedSeasonFilter()
    local tagValues = self:RaidHistoryTagValues(cfg)
    local hasGuildRaids = #self:AttendanceRows(
        guildInfo.key,
        record,
        self.attendanceSeason,
        RAID_HISTORY_GUILD_FILTER
    ) > 0
    local defaultRaidFilter = hasGuildRaids and RAID_HISTORY_GUILD_FILTER or LV.Constants.PUG_TEAM_ID
    if not self:IsValidRaidTag(tagValues, self.attendanceTeamID) then
        self.attendanceTeamID = defaultRaidFilter
    end
    local session = LV.Raid:GetActiveSession()
    local statusText = "No active raid"
    if session then
        statusText = "Tracking " .. (self:RaidTeamName(guildInfo.key, session) or "Raid")
        if session.adhoc then
            statusText = statusText .. " ad hoc"
        end
    end
    self:SetPageHeader("Raid History", pageDefinitions.attendance.hint, guildInfo)

    local toolbar = self:CreateToolbar(-84, 46)
    local tagLabel = self:ToolbarLabel(toolbar, "Team")
    tagLabel:SetPoint("LEFT", 24, 0)
    local tag = LV.Widgets:Dropdown(toolbar, tagValues, function()
        return self.attendanceTeamID
    end, function(value)
        self.attendanceTeamID = value
        self.attendanceSelectedRaid = nil
        self.attendanceHistoryScroll = 0
        self.attendanceDetailOffset = 0
        self.editingRaidID = nil
        self.pugEditRaidID = nil
        self:Refresh()
    end, 170)
    tag:SetPoint("LEFT", tagLabel, "RIGHT", 10, 0)
    if session then
        local tracking = self:ToolbarLabel(toolbar, statusText)
        tracking:SetTextColor(unpack(LV.Widgets.colors.accentBright))
        local stop = LV.Widgets:Button(toolbar, "Stop Raid", 100, 28, function()
            LV.Raid:EndSession("ui")
        end, "danger")
        stop:SetPoint("RIGHT", -18, 0)
        tracking:SetPoint("RIGHT", stop, "LEFT", -12, 0)
    end

    local summary = LV.Widgets:Section(self.content, "Raid Nights", 248)
    summary:SetPoint("TOPLEFT", 22, -138)
    summary:SetPoint("RIGHT", -22, 0)
    self:RenderAttendanceHistory(summary, guildInfo.key, record)

    local detail = LV.Widgets:Section(self.content, "Raid Details", 220)
    detail:SetPoint("TOPLEFT", summary, "BOTTOMLEFT", 0, -18)
    detail:SetPoint("BOTTOMRIGHT", -22, 22)
    self:RenderAttendanceDetail(detail, guildInfo.key, record)
end

function LV.UI:RaidTypeLabel(raid)
    if raid.adhoc then
        return "Ad hoc"
    end
    local reason = LV.Util:Trim(raid.reason)
    return raidReasonLabels[reason] or (reason ~= "" and reason or "Raid")
end

function LV.UI:RenderAttendanceHistory(parent, guildKey, record)
    local rows = self:AttendanceRows(guildKey, record, self.attendanceSeason, self.attendanceTeamID)
    local selectedVisible = false
    for _, row in ipairs(rows) do
        if tostring(row.id) == tostring(self.attendanceSelectedRaid) then
            selectedVisible = true
            break
        end
    end
    if not selectedVisible and rows[1] then
        local activeRaidID = nil
        for _, row in ipairs(rows) do
            if record.cur and tostring(row.id) == tostring(record.cur) then
                activeRaidID = row.id
                break
            end
        end
        self.attendanceSelectedRaid = activeRaidID or rows[1].id
        self.attendanceDetailOffset = 0
        self.attendanceHistoryScroll = 0
    elseif #rows == 0 then
        self.attendanceSelectedRaid = nil
        self.editingRaidID = nil
        self.pugEditRaidID = nil
    end

    local count = LV.Widgets:Text(parent.header, tostring(#rows) .. " raid(s)")
    count:SetTextColor(unpack(LV.Widgets.colors.muted))
    count:SetPoint("RIGHT", -18, 0)
    if #rows > 0 and self.SetHeaderStats then
        local players, lastStart = 0, 0
        for _, statRow in ipairs(rows) do
            local statRaid = statRow.raid or {}
            players = players + self:MapCount(self:ExclusiveHereMap(statRaid))
                + self:MapCount(statRaid.b) + self:MapCount(statRaid.late)
            lastStart = math.max(lastStart, tonumber(statRaid.st) or 0)
        end
        self:SetHeaderStats({
            { tostring(#rows), "Raids" },
            { tostring(math.floor((players / #rows) + 0.5)), "Avg players", true },
            { date("%m/%d", lastStart), "Last raid" },
        })
    end

    local lootByRaid, visibleRaids, skippedByItem = {}, {}, {}
    for _, row in ipairs(rows) do
        visibleRaids[tostring(row.id)] = true
    end
    for _, loot in ipairs(record.l or {}) do
        if type(loot) == "table" and loot.sid and visibleRaids[tostring(loot.sid)] then
            -- Reuse binding and exclusion checks within this render, including counted items.
            -- Retry on the next refresh so unloaded item data can still resolve.
            local itemKey = loot._itemLink or loot.itemLink or loot.item
            local skipped = itemKey and skippedByItem[itemKey]
            if skipped == nil then
                skipped = LV.Loot and (LV.Loot:IsWarboundRow(guildKey, loot)
                    or LV.Loot:IsLootItemExcluded(guildKey, loot)) or false
                if itemKey then
                    skippedByItem[itemKey] = skipped
                end
            end
            -- Same rules as the Raid Details list, so the two counts agree.
            if loot.src ~= "bonus" and not skipped then
                local raidID = tostring(loot.sid)
                lootByRaid[raidID] = (lootByRaid[raidID] or 0) + 1
            end
        end
    end
    local headers = {
        { "Date", 24, 92 },
        { "Tag", 124, 84 },
        { "Here", 218, 38 },
        { "Standby", 266, 50 },
        { "Late", 322, 36 },
        { "Out", 374, 34 },
        { "NoShow", 426, 52 },
        { "Kills", 494, 38 },
        { "Loot", 542, 38 },
        { "Type", 590, 90 },
    }
    for _, header in ipairs(headers) do
        local label = LV.Widgets:Label(parent, string.upper(header[1]))
        label:SetFontObject(GameFontNormalSmall)
        label:SetTextColor(unpack(LV.Widgets.colors.textMuted))
        label:SetPoint("TOPLEFT", header[2], -50)
        label:SetWidth(header[3])
        label:SetJustifyH(header[4] or "LEFT")
        label:SetWordWrap(false)
    end

    if #rows == 0 then
        local empty = LV.Widgets:Text(parent, "No tracked raid attendance yet.")
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
        empty:SetPoint("TOPLEFT", 24, -84)
        return
    end

    local historyScroll, historyContent = LV.Widgets:ScrollFrame(parent)
    historyScroll:SetPoint("TOPLEFT", 4, -70)
    historyScroll:SetPoint("BOTTOMRIGHT", -10, 8)
    historyScroll:HookScript("OnVerticalScroll", function(selfScroll)
        self.attendanceHistoryScroll = selfScroll:GetVerticalScroll()
    end)

    local y = 0
    local rowHeight = 26
    for index, row in ipairs(rows) do
        local raid = row.raid
        local selected = tostring(self.attendanceSelectedRaid) == tostring(row.id)
        local active = record.cur and tostring(record.cur) == tostring(row.id)
        local rowColor = selected and LV.Widgets.colors.accentSoft or LV.Widgets:RowColor(index)

        local rowButton = CreateFrame("Button", nil, historyContent, "BackdropTemplate")
        rowButton:SetPoint("TOPLEFT", 8, y)
        rowButton:SetPoint("TOPRIGHT", -4, y)
        rowButton:SetHeight(rowHeight)
        LV.Widgets:ApplyBackdrop(rowButton, rowColor, LV.Widgets.colors.transparent)
        local selectionBar = LV.Widgets:SelectionBar(rowButton)
        selectionBar:SetShown(selected)
        local more
        rowButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        rowButton:SetScript("OnClick", function(_, mouseButton)
            if mouseButton == "RightButton" then
                if more then
                    more:OpenMenu()
                end
                return
            end
            if tostring(self.editingRaidID or "") ~= tostring(row.id) then
                self.editingRaidID = nil
                self.pugEditRaidID = nil
            end
            self.attendanceSelectedRaid = row.id
            self.attendanceDetailOffset = 0
            self:Refresh()
        end)
        rowButton:SetScript("OnEnter", function()
            if not selected then
                rowButton:SetBackdropColor(unpack(LV.Widgets.colors.surfaceHover))
            end
        end)
        rowButton:SetScript("OnLeave", function()
            rowButton:SetBackdropColor(unpack(rowColor))
        end)

        local function cellText(value, x, muteZero)
            local text = LV.Widgets:Text(rowButton, tostring(value))
            text:SetPoint("LEFT", x, 0)
            text:SetTextColor(unpack(selected and LV.Widgets.colors.text or LV.Widgets.colors.textSecondary))
            if muteZero and tostring(value) == "0" then
                text:SetTextColor(unpack(LV.Widgets.colors.borderStrong))
            end
            return text
        end

        cellText(date("%m/%d %H:%M", tonumber(raid.st) or 0), 14)
        local team = LV.Widgets:Text(rowButton, self:RaidTeamName(guildKey, raid))
        team:SetPoint("LEFT", 108, 0)
        team:SetWidth(88)
        team:SetWordWrap(false)
        local teamColor = self:RaidTeamColor(guildKey, raid)
        team:SetTextColor(teamColor.r, teamColor.g, teamColor.b, 1)
        cellText(self:MapCount(self:ExclusiveHereMap(raid)), 202, true)
        cellText(self:MapCount(raid.b), 250, true)
        cellText(self:MapCount(raid.late), 306, true)
        cellText(self:MapCount(raid.out), 358, true)
        cellText(self:MapCount(raid.noshow), 410, true)
        cellText(#(raid.kills or {}), 478, true)
        cellText(lootByRaid[tostring(row.id)] or 0, 526, true)
        local raidType = LV.Widgets:Text(rowButton, active and "In progress"
            or self:RaidTypeLabel(raid))
        raidType:SetPoint("LEFT", 574, 0)
        raidType:SetPoint("RIGHT", -36, 0)
        raidType:SetWordWrap(false)
        raidType:SetTextColor(unpack(active and LV.Widgets.colors.accentBright or LV.Widgets.colors.textMuted))

        local rowID = row.id
        local function editRaid()
            if not self:CanModifyHistoricalRaid(rowID, raid) then
                LV:Print("Your current PopLoot authority settings do not allow attendance changes.")
                return
            end
            self.attendanceSelectedRaid = rowID
            self.attendanceDetailOffset = 0
            if self.editingRaidID == rowID then
                self.editingRaidID = nil
                self.pugEditRaidID = nil
            else
                self.editingRaidID = rowID
                self.pugEditRaidID = LV.Store:IsGlobalPugTeam(raid.team) and rowID or nil
            end
            self:Refresh()
        end
        local function deleteRaid()
            local raidLabel = date("%m/%d/%y %H:%M", tonumber(raid.st) or 0)
                .. " " .. self:RaidTeamName(guildKey, raid)
            self:ShowConfirmationDialog({
                title = "Delete Raid Attendance?",
                message = "Delete the attendance record for " .. raidLabel
                    .. "? Loot and trade history will be kept.",
                acceptText = "Delete",
                onAccept = function()
                    self:DeleteRaid(guildKey, rowID)
                end,
            })
        end
        more = LV.Widgets:RowMenuButton(rowButton, function()
            local editing = self.editingRaidID == rowID
            return {
                { title = true, text = date("%a %m/%d", tonumber(raid.st) or 0) },
                { text = editing and "Stop editing" or "Edit attendance", onClick = editRaid },
                { separator = true },
                { text = "Delete raid night", danger = true, onClick = deleteRaid },
            }
        end, selected)
        more:SetPoint("RIGHT", -6, 0)
        LV.Widgets:SetTooltip(more, "Raid night actions")
        y = y - rowHeight
    end
    historyContent:SetHeight(math.max(1, (#rows * 26) + 4))
    historyScroll:SetVerticalScroll(math.max(0, math.min(
        tonumber(self.attendanceHistoryScroll) or 0,
        historyScroll:GetVerticalScrollRange()
    )))
end

function LV.UI:RenderAttendanceDetail(parent, guildKey, record)
    local raid = self.attendanceSelectedRaid and record.r[self.attendanceSelectedRaid]
    if type(raid) ~= "table" then
        local empty = LV.Widgets:Text(parent, "Select a raid night above.")
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
        empty:SetPoint("TOPLEFT", 24, -48)
        return
    end

    local editMode = self.editingRaidID == self.attendanceSelectedRaid
    if editMode then
        local done = LV.Widgets:Button(parent, "Done", 56, 22, function()
            self.editingRaidID = nil
            self.pugEditRaidID = nil
            self:Refresh()
        end)
        done:SetPoint("RIGHT", parent.header, "RIGHT", -8, 0)
    end

    local scrollTop = -36
    if editMode then
        local teamLabel = LV.Widgets:Label(parent, "Raid Team")
        teamLabel:SetPoint("TOPLEFT", 24, -48)
        local teamValues = self:TeamValues(record.cfg)
        local currentTeamID = raid.team or "main"
        if not self:IsValidRaidTag(teamValues, currentTeamID) then
            currentTeamID = teamValues[1] and teamValues[1].value or "main"
        end
        local team = LV.Widgets:Dropdown(parent, teamValues, function()
            return currentTeamID
        end, function(value)
            if self:MoveHistoricalRaidToTeam(guildKey, self.attendanceSelectedRaid, value) then
                currentTeamID = value
                self:Refresh()
            end
        end, 180)
        team:SetPoint("LEFT", teamLabel, "RIGHT", 12, 0)
        LV.Widgets:SetTooltip(team, "Move this raid session and all linked attendance, kills, loot, and trades to another raid team.")

        local addLabel = LV.Widgets:Label(parent, "Add Player")
        addLabel:SetPoint("TOPLEFT", 24, -84)

        local playerValues = {}
        for _, candidate in ipairs(self:TeamRosterCandidates(guildKey, record, raid.team or "main")) do
            playerValues[#playerValues + 1] = {
                value = candidate.fullName,
                label = candidate.fullName,
            }
        end
        local nameEdit = LV.Widgets:SearchDropdown(parent, playerValues, function()
            return self.raidEditName or ""
        end, function(value)
            self.raidEditName = value
        end, 190, 7)
        nameEdit:SetText(self.raidEditName or "")
        nameEdit:SetPoint("LEFT", addLabel, "RIGHT", 12, 0)

        local previous = nameEdit
        for _, option in ipairs(attendanceStatusValues) do
            local optionValue = option.value
            local optionLabel = option.label
            local width = option.value == "noshow" and 72 or option.value == "bench" and 72 or 54
            local addButton = LV.Widgets:Button(parent, optionLabel, width, 24, function()
                local value = nameEdit:GetText()
                if self:SetHistoricalRaidAttendance(guildKey, self.attendanceSelectedRaid, value, optionValue) then
                    self.raidEditName = ""
                    self:Refresh()
                end
            end)
            addButton:SetPoint("LEFT", previous, "RIGHT", 8, 0)
            LV.Widgets:SetTooltip(addButton, "Add player to " .. optionLabel .. ".")
            previous = addButton
        end
        scrollTop = -120
    end

    local hereMap = self:ExclusiveHereMap(raid)
    local raidRoster = LV.Store:TeamRoster(guildKey, raid.team or "main") or {}
    local sections = {
        { "Here", "here", hereMap },
        { "Standby", "bench", raid.b },
        { "Late", "late", raid.late },
        { "Out", "out", raid.out },
        { "NoShow", "noshow", raid.noshow },
    }

    local lootRows = {}
    for _, lootRow in ipairs(record.l or {}) do
        local linkedToRaid = type(lootRow) == "table"
            and tostring(lootRow.sid or "") == tostring(raid.id or self.attendanceSelectedRaid)
        local excluded = linkedToRaid and LV.Loot and LV.Loot.IsLootItemExcluded
            and LV.Loot:IsLootItemExcluded(guildKey, lootRow)
        local warbound = linkedToRaid and LV.Loot and LV.Loot.IsWarboundRow
            and LV.Loot:IsWarboundRow(guildKey, lootRow)
        if linkedToRaid and lootRow.src ~= "bonus" and not excluded and not warbound then
            lootRows[#lootRows + 1] = lootRow
        end
    end
    table.sort(lootRows, function(a, b)
        local aTimestamp = tonumber(a and a.ts) or 0
        local bTimestamp = tonumber(b and b.ts) or 0
        if aTimestamp == bTimestamp then
            return tostring(a and a.id or "") < tostring(b and b.id or "")
        end
        return aTimestamp < bTimestamp
    end)

    local scroll, scrollContent = LV.Widgets:ScrollFrame(parent)
    scroll:SetPoint("TOPLEFT", 12, scrollTop)
    scroll:SetPoint("BOTTOMRIGHT", -12, 10)
    scroll:HookScript("OnVerticalScroll", function(selfScroll)
        self.attendanceDetailScroll = selfScroll:GetVerticalScroll()
    end)

    local availableWidth = math.max(560, (tonumber(parent:GetWidth()) or 700) - 54)
    local columnCount = math.max(2, math.min(6, math.floor(availableWidth / 150)))
    local cellWidth = math.floor(availableWidth / columnCount)
    local sectionY = 0

    local zones = {}
    local seenZones = {}
    local bosses = {}
    local seenBosses = {}
    local function addUnique(target, seen, value)
        value = LV.Util:Trim(value)
        if value ~= "" and not seen[value] then
            seen[value] = true
            target[#target + 1] = value
        end
    end
    local function addRaidZone(instanceID, nameID)
        local name = LV.Store:DictionaryValue(guildKey, "s", nameID)
        if LV.Seasons:IsKnownRaid(instanceID, name) then
            addUnique(zones, seenZones, name)
        end
    end
    addRaidZone(raid.iid, raid.z)
    for _, row in ipairs(record.l or {}) do
        if type(row) == "table" and tostring(row.sid or "") == tostring(raid.id or self.attendanceSelectedRaid) then
            addRaidZone(row.iid, row.inst)
        end
    end
    for _, kill in ipairs(raid.kills or {}) do
        if type(kill) == "table" then
            addUnique(bosses, seenBosses, LV.Store:DictionaryValue(guildKey, "s", kill.b))
        end
    end

    local cardGap = 12
    local cardHeight = 84
    local cardWidth = math.floor((availableWidth - cardGap) / 2)
    local raidInfo = LV.Widgets:Section(scrollContent, "Raid Information", cardHeight)
    raidInfo:SetPoint("TOPLEFT", 0, sectionY)
    raidInfo:SetWidth(cardWidth)
    LV.Widgets:ApplyBackdrop(raidInfo, LV.Widgets.colors.rowOdd, LV.Widgets.colors.transparent)
    local zoneLabel = LV.Widgets:Label(raidInfo, "Zone(s)")
    zoneLabel:SetPoint("TOPLEFT", 12, -38)
    zoneLabel:SetWidth(105)
    local zoneText = LV.Widgets:Text(raidInfo, #zones > 0 and table.concat(zones, ", ") or "Not recorded")
    zoneText:SetPoint("TOPLEFT", 120, -38)
    zoneText:SetWidth(math.max(80, cardWidth - 136))
    zoneText:SetWordWrap(false)
    local bossLabel = LV.Widgets:Label(raidInfo, "Bosses Killed")
    bossLabel:SetPoint("TOPLEFT", 12, -60)
    bossLabel:SetWidth(105)
    local bossText = LV.Widgets:Text(raidInfo, #bosses > 0 and table.concat(bosses, ", ") or "None recorded")
    bossText:SetPoint("TOPLEFT", 120, -60)
    bossText:SetWidth(math.max(80, cardWidth - 136))
    bossText:SetWordWrap(true)
    bossText:SetJustifyV("TOP")
    cardHeight = math.max(cardHeight, 60 + math.ceil(tonumber(bossText:GetStringHeight()) or 0) + 8)
    raidInfo:SetHeight(cardHeight)

    local details = LV.Widgets:Section(scrollContent, "Details", cardHeight)
    details:SetPoint("TOPLEFT", cardWidth + cardGap, sectionY)
    details:SetWidth(cardWidth)
    LV.Widgets:ApplyBackdrop(details, LV.Widgets.colors.rowOdd, LV.Widgets.colors.transparent)
    local started = tonumber(raid.st) or 0
    local ended = tonumber(raid.en) or started
    local duration = math.max(0, math.floor((ended - started) / 60))
    local activeRaid = record.cur and tostring(record.cur) == tostring(raid.id or self.attendanceSelectedRaid)
    local timeValue = date("%m/%d/%y %H:%M", started) .. " - "
        .. (activeRaid and "In progress" or date("%H:%M", ended))
    if duration > 0 then
        timeValue = timeValue .. " (" .. tostring(duration) .. " min)"
    end
    local playerIDs = {}
    for _, attendanceMap in ipairs({ hereMap, raid.b or {}, raid.late or {} }) do
        for playerID in pairs(attendanceMap) do
            playerIDs[tonumber(playerID) or tostring(playerID)] = true
        end
    end
    local playerCount = self:MapCount(playerIDs)
    local teamColor = self:RaidTeamColor(guildKey, raid)

    local detailsTime = LV.Widgets:Text(details.header, timeValue)
    detailsTime:SetPoint("LEFT", details.title, "RIGHT", 12, 0)
    detailsTime:SetPoint("RIGHT", -10, 0)
    detailsTime:SetJustifyH("RIGHT")
    detailsTime:SetWordWrap(false)
    detailsTime:SetTextColor(unpack(LV.Widgets.colors.muted))

    local detailPadding = 14
    local detailGap = 18
    local detailCellWidth = math.floor((cardWidth - (detailPadding * 2) - detailGap) / 2)
    local rightColumnX = detailPadding + detailCellWidth + detailGap
    local function addDetailCell(label, value, x, y, valueColor)
        local labelText = LV.Widgets:Label(details, label .. ":")
        labelText:SetPoint("TOPLEFT", x, y)
        labelText:SetWidth(62)
        local valueText = LV.Widgets:Text(details, tostring(value or ""))
        valueText:SetPoint("TOPLEFT", x + 66, y)
        valueText:SetWidth(math.max(30, detailCellWidth - 66))
        valueText:SetWordWrap(false)
        if valueColor then
            valueText:SetTextColor(valueColor.r, valueColor.g, valueColor.b, 1)
        end
    end
    addDetailCell("Tag", self:RaidTeamName(guildKey, raid), detailPadding, -38, teamColor)
    addDetailCell("Players", playerCount, rightColumnX, -38)
    addDetailCell("Kills", #(raid.kills or {}), detailPadding, -60)
    addDetailCell("Loot", #lootRows, rightColumnX, -60)
    sectionY = sectionY - cardHeight - 8
    local emptyLabels = {}

    for _, definition in ipairs(sections) do
        local label, statusKey, statusMap = definition[1], definition[2], definition[3]
        local names = self:AttendanceNames(guildKey, statusMap)
        local sectionHeight = 0
        local section
        if #names == 0 then
            emptyLabels[#emptyLabels + 1] = label .. " (0)"
        else
            sectionHeight = 34 + (math.ceil(#names / columnCount) * 24)
            section = LV.Widgets:Section(scrollContent, label .. " (" .. tostring(#names) .. ")", sectionHeight)
            section:SetPoint("TOPLEFT", 0, sectionY)
            section:SetPoint("RIGHT", 0, 0)
        end

        for index, entry in ipairs(names) do
            local entryID = entry.id
            local entryName = entry.name
            local entryStatus = statusKey
            local entrySectionLabel = label
            local column = (index - 1) % columnCount
            local row = math.floor((index - 1) / columnCount)
            local rosterAssignment = raidRoster[tonumber(entryID) or entryID]
            local rosterType = type(rosterAssignment) == "table" and rosterAssignment.t or nil
            local rosterIcon = teamRosterTypeIcons[rosterType]
            local rosterTooltip = rosterType and teamRosterTypeLabels[rosterType]
                and ("Roster status: " .. teamRosterTypeLabels[rosterType]) or nil
            local rosterTag, mainID = LV.Guild:InferRosterTag(guildKey, entryID)
            local mainAssignment = rosterTag == "alt" and mainID
                and raidRoster[tonumber(mainID) or mainID] or nil
            if type(mainAssignment) == "table" then
                local mainName = LV.Store:DictionaryValue(guildKey, "n", mainID)
                rosterIcon = teamRosterAltIcon
                rosterTooltip = "Roster alt"
                    .. (mainName ~= "" and (" of " .. LV.Util:ShortName(mainName)) or "")
            end
            local cell = self:CreatePlayerListCell(section, guildKey, entryID, entryName,
                cellWidth - 8, row, function()
                    self:ShowPlayerDetailForName(guildKey, entryID)
                end, rosterIcon, editMode and 30 or 7)
            cell:SetPoint("TOPLEFT", 4 + (column * cellWidth), -34 - (row * 24))
            if rosterTooltip then
                LV.Widgets:SetTooltip(cell, rosterTooltip)
            end

            if editMode then
                local remove = LV.Widgets:IconButton(cell, "trash", 20, 18, function()
                    if self:RemoveHistoricalRaidAttendance(guildKey, self.attendanceSelectedRaid, entryID, entryStatus) then
                        self:Refresh()
                    end
                end)
                remove:SetPoint("RIGHT", -2, 0)
                LV.Widgets:SetTooltip(remove, "Remove " .. entryName .. " from " .. entrySectionLabel .. ".")
            end
        end

        if section then
            sectionY = sectionY - sectionHeight - 4
        end
    end

    -- Groups without players share one line instead of a block each.
    if #emptyLabels > 0 then
        local emptyLine = LV.Widgets:Text(scrollContent, table.concat(emptyLabels, "     "))
        emptyLine:SetPoint("TOPLEFT", 4, sectionY - 8)
        emptyLine:SetTextColor(unpack(LV.Widgets.colors.muted))
        sectionY = sectionY - 28
    end

    local lootRowHeight = 24
    local lootSectionHeight = #lootRows > 0 and (58 + (#lootRows * lootRowHeight) + 8) or 72
    local lootSection = LV.Widgets:Section(scrollContent, "Loot (" .. tostring(#lootRows) .. ")", lootSectionHeight)
    lootSection:SetPoint("TOPLEFT", 0, sectionY)
    lootSection:SetPoint("RIGHT", 0, 0)

    if #lootRows == 0 then
        local empty = LV.Widgets:Text(lootSection, "No loot recorded")
        empty:SetPoint("TOPLEFT", 12, -42)
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
    else
        local ownerX = 12
        local ownerWidth = math.min(160, math.max(106, math.floor(availableWidth * 0.20)))
        local itemX = ownerX + ownerWidth + 10
        local sourceWidth = math.min(240, math.max(140, math.floor(availableWidth * 0.28)))
        local sourceX = availableWidth - sourceWidth - 12
        local itemWidth = math.max(150, sourceX - itemX - 10)

        local ownerHeader = LV.Widgets:Label(lootSection, "Owner")
        ownerHeader:SetPoint("TOPLEFT", ownerX, -38)
        ownerHeader:SetWidth(ownerWidth)
        local itemHeader = LV.Widgets:Label(lootSection, "Loot")
        itemHeader:SetPoint("TOPLEFT", itemX, -38)
        itemHeader:SetWidth(itemWidth)
        local sourceHeader = LV.Widgets:Label(lootSection, "Source")
        sourceHeader:SetPoint("TOPLEFT", sourceX, -38)
        sourceHeader:SetWidth(sourceWidth)

        for index, lootRow in ipairs(lootRows) do
            local rowY = -58 - ((index - 1) * lootRowHeight)
            self:CreateHistoryRowBackground(lootSection, rowY, index)
            local ownerID = self:RaidFinalLootOwner(record, lootRow) or lootRow.p
            local originalName = LV.Store:DictionaryValue(guildKey, "n", lootRow.p)
            local ownerTooltip = ownerID ~= lootRow.p
                and ("Final owner after trade\nOriginally looted by " .. LV.Util:ShortName(originalName)) or nil
            self:CreateHistoryNameButton(lootSection, guildKey, ownerID, ownerX, rowY, ownerWidth, true, ownerTooltip)
            self:CreateHistoryItemButton(lootSection, guildKey, lootRow, itemX, rowY, itemWidth, true)

            local source = LV.Widgets:Text(lootSection, self:LootBossDifficultyDisplay(guildKey, lootRow))
            source:SetPoint("TOPLEFT", sourceX, rowY - 2)
            source:SetWidth(sourceWidth)
            source:SetWordWrap(false)
            source:SetTextColor(unpack(LV.Widgets.colors.text))
        end
    end
    sectionY = sectionY - lootSectionHeight - 12

    scrollContent:SetHeight(math.max(1, -sectionY))
    scroll:SetVerticalScroll(math.max(0, math.min(tonumber(self.attendanceDetailScroll) or 0, scroll:GetVerticalScrollRange())))
end

function LV.UI:DrawMeterSegment(bar, color, x, width)
    width = math.floor(tonumber(width) or 0)
    if width <= 0 then
        return
    end

    local texture = bar:CreateTexture(nil, "ARTWORK")
    texture:SetColorTexture(unpack(color))
    texture:SetPoint("TOPLEFT", bar, "TOPLEFT", x, 0)
    texture:SetSize(width, bar:GetHeight())
end

function LV.UI:DrawMeterBar(parent, row, maxTotal, x, y, width)
    local bar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    bar:SetPoint("TOPLEFT", x, y)
    bar:SetSize(width, 12)
    LV.Widgets:ApplyBackdrop(bar, meterColors.empty, LV.Widgets.colors.transparent)

    local plottedTotal = (row.prejoin or 0) + (row.total or 0)
    if maxTotal <= 0 or plottedTotal <= 0 then
        return
    end

    local totalWidth = math.floor((width * plottedTotal / maxTotal) + 0.5)
    if totalWidth < 2 then
        totalWidth = 2
    elseif totalWidth > width then
        totalWidth = width
    end

    local used = 0
    local remaining = plottedTotal
    local segments = {
        { key = "prejoin", count = row.prejoin or 0 },
        { key = "here", count = row.here or 0 },
        { key = "late", count = row.late or 0 },
        { key = "out", count = row.out or 0 },
        { key = "noshow", count = row.noshow or 0 },
    }

    for _, segment in ipairs(segments) do
        if segment.count > 0 and used < totalWidth then
            local segmentWidth
            if remaining == segment.count then
                segmentWidth = totalWidth - used
            else
                segmentWidth = math.floor((totalWidth * segment.count / plottedTotal) + 0.5)
            end
            segmentWidth = math.max(1, math.min(segmentWidth, totalWidth - used))
            self:DrawMeterSegment(bar, meterColors[segment.key], used, segmentWidth)
            used = used + segmentWidth
            remaining = remaining - segment.count
        end
    end
end

function LV.UI:DrawMeterLegend(parent, label, color, x, y)
    local swatch = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    swatch:SetPoint("TOPLEFT", x, y)
    swatch:SetSize(12, 12)
    LV.Widgets:ApplyBackdrop(swatch, color, color)

    local text = LV.Widgets:Text(parent, label)
    text:SetPoint("LEFT", swatch, "RIGHT", 6, 0)
    text:SetTextColor(unpack(LV.Widgets.colors.muted))
end

function LV.UI:MeterDisplayRows(guildRows, pugRows, showPugs)
    local displayRows = {}
    guildRows = guildRows or {}
    pugRows = pugRows or {}

    if not showPugs then
        for _, row in ipairs(guildRows) do
            displayRows[#displayRows + 1] = { row = row }
        end
        return displayRows
    end

    if #pugRows > 0 then
        if #guildRows > 0 then
            displayRows[#displayRows + 1] = { section = "Guild Players", count = #guildRows }
            for _, row in ipairs(guildRows) do
                displayRows[#displayRows + 1] = { row = row }
            end
        end

        displayRows[#displayRows + 1] = { section = "Pugs", count = #pugRows }
        for _, row in ipairs(pugRows) do
            displayRows[#displayRows + 1] = { row = row }
        end
        return displayRows
    end

    for _, row in ipairs(guildRows) do
        displayRows[#displayRows + 1] = { row = row }
    end
    return displayRows
end

function LV.UI:MeterAttendancePercent(row, raidCount)
    return math.floor((self:AttendanceMeterRate(row, raidCount) * 100) + 0.5)
end

function LV.UI:StatusLabel(status)
    if status == "prejoin" then
        return "Not Yet Joined"
    elseif status == "here" then
        return "Here"
    elseif status == "bench" then
        return "Standby"
    elseif status == "late" then
        return "Late"
    elseif status == "out" then
        return "Out"
    elseif status == "noshow" then
        return "NoShow"
    end
    return "Not marked"
end

function LV.UI:EnsureMeterDetailFrame()
    if self.meterDetailFrame then
        return self.meterDetailFrame
    end

    local frame = CreateFrame("Frame", "LootViewerMeterDetailFrame", UIParent, "BackdropTemplate")
    frame:SetSize(700, 640)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:SetFrameLevel(1200)
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetClampedToScreen(true)
    frame:Hide()
    frame._lvChildren = {}
    LV.Widgets:ApplyBackdrop(frame, LV.Widgets.colors.bg, LV.Widgets.colors.border)

    self.meterDetailFrame = frame
    return frame
end

function LV.UI:TrackMeterDetail(region)
    local frame = self:EnsureMeterDetailFrame()
    frame._lvChildren = frame._lvChildren or {}
    frame._lvChildren[#frame._lvChildren + 1] = region
    return region
end

function LV.UI:ClearMeterDetail()
    local frame = self:EnsureMeterDetailFrame()
    for _, region in ipairs(frame._lvChildren or {}) do
        if region and region.Hide then
            region:Hide()
        end
    end
    wipe(frame._lvChildren)
end

-- Legend entries double as filters for the raid night list.
function LV.UI:DrawMeterDetailLegend(frame, label, status, x, y, onChanged)
    local color = detailStatusColors[status]
    local hidden = self.meterDetailHidden and self.meterDetailHidden[status]
    local button = self:TrackMeterDetail(CreateFrame("Button", nil, frame))
    button:SetPoint("TOPLEFT", x, y + 4)
    button:SetAlpha(hidden and 0.35 or 1)
    local swatch = CreateFrame("Frame", nil, button, "BackdropTemplate")
    swatch:SetPoint("LEFT")
    swatch:SetSize(12, 12)
    LV.Widgets:ApplyBackdrop(swatch, color, color == detailStatusColors.empty and LV.Widgets.colors.textMuted or color)

    local text = LV.Widgets:Text(button, label)
    text:SetPoint("LEFT", swatch, "RIGHT", 6, 0)
    text:SetTextColor(unpack(LV.Widgets.colors.muted))
    button:SetSize(18 + math.ceil(tonumber(text:GetStringWidth()) or 60), 20)
    button:SetScript("OnEnter", function()
        text:SetTextColor(unpack(LV.Widgets.colors.text))
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetText((hidden and "Show " or "Hide ") .. label .. " nights")
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        text:SetTextColor(unpack(LV.Widgets.colors.muted))
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function()
        GameTooltip:Hide()
        self.meterDetailHidden = self.meterDetailHidden or {}
        self.meterDetailHidden[status] = not hidden or nil
        onChanged()
    end)
end

function LV.UI:VisibleMeterNights(row)
    local visible = {}
    for _, night in ipairs(row.nights or {}) do
        local status = night.status == "bench" and "here" or night.status or "empty"
        if not (self.meterDetailHidden and self.meterDetailHidden[status]) then
            visible[#visible + 1] = night
        end
    end
    return visible
end

function LV.UI:RefreshMeterDetail(guildKey, playerID)
    local record = LV.Store:GuildRecord(guildKey)
    local includePugs = self.meterTeamID == LV.Constants.PUG_TEAM_ID or self.meterShowPugs ~= false
    local rows, _, raidCount = self:AttendanceMeterRows(guildKey, record,
        self.meterRange or "months:3", self.meterTeamID or "all", includePugs)
    for _, row in ipairs(rows) do
        if tonumber(row.id) == tonumber(playerID) then
            self:ShowMeterPlayerDetail(guildKey, row, raidCount)
            return
        end
    end

    if self.meterDetailFrame then
        self.meterDetailFrame:Hide()
    end
end

function LV.UI:ShowPlayerDetailForName(guildKey, nameID, teamID)
    local playerID = teamID and tonumber(nameID) or self:AttendanceRollupID(guildKey, nameID)
    if not playerID then
        return
    end

    local record = LV.Store:GuildRecord(guildKey)
    local cfg = LV.Store:GetConfig(guildKey)
    self.meterDetailRosterTeamID = teamID
        or (self.meterTeamID ~= "all" and self.meterTeamID)
        or (cfg and cfg.selectedTeam)
        or ((cfg and cfg.teams and cfg.teams[1]) and cfg.teams[1].id)
        or "main"
    -- An alt's nights count toward its main, so show the main's attendance for it.
    local attendanceID = self:AttendanceRollupID(guildKey, playerID) or playerID
    local searches = {
        { range = self.meterRange or "months:3", team = self.meterTeamID or "all" },
        { range = "all", team = "all" },
    }

    for _, search in ipairs(searches) do
        local rows, _, raidCount = self:AttendanceMeterRows(guildKey, record, search.range, search.team, true)
        for _, row in ipairs(rows) do
            if tonumber(row.id) == tonumber(attendanceID) then
                if tonumber(attendanceID) ~= tonumber(playerID) then
                    local altFullName = LV.Store:DictionaryValue(guildKey, "n", playerID)
                    row.attendanceMain = row.name
                    row.id = playerID
                    row.fullName = altFullName
                    row.name = LV.Util:ShortName(altFullName)
                end
                self:ShowMeterPlayerDetail(guildKey, row, raidCount)
                return
            end
        end
    end

    local fullName = LV.Store:DictionaryValue(guildKey, "n", playerID)
    if fullName ~= "" then
        self:ShowMeterPlayerDetail(guildKey, {
            id = playerID,
            fullName = fullName,
            name = LV.Util:ShortName(fullName),
            attended = 0,
            nights = {},
        }, 0)
    end
end

function LV.UI:DrawMeterDetailHeading(frame, label, y)
    local heading = self:TrackMeterDetail(LV.Widgets:Text(frame, label))
    heading:SetPoint("TOPLEFT", 24, y)
    heading:SetTextColor(unpack(LV.Widgets.colors.navigation))

    local divider = self:TrackMeterDetail(LV.Widgets:Line(frame, 1, LV.Widgets.colors.border))
    divider:SetPoint("LEFT", heading, "RIGHT", 12, 0)
    divider:SetPoint("RIGHT", frame, "RIGHT", -24, 0)
    return heading
end

function LV.UI:MeterDetailMainCandidates(guildKey, playerID)
    local record = LV.Store:GuildRecord(guildKey)
    local candidatesByID = {}
    local function include(nameID)
        nameID = tonumber(nameID)
        if not nameID or nameID == tonumber(playerID) then
            return
        end
        local fullName = LV.Store:DictionaryValue(guildKey, "n", nameID)
        if LV.Util:Trim(fullName) ~= "" then
            candidatesByID[nameID] = fullName
        end
    end

    for nameID in pairs((record and record.gr) or {}) do
        include(nameID)
    end
    for _, team in ipairs((record and record.cfg and record.cfg.teams) or {}) do
        for nameID in pairs((type(team) == "table" and team.ro) or {}) do
            include(nameID)
        end
    end
    for _, raid in pairs((record and record.r) or {}) do
        if type(raid) == "table" then
            for _, map in ipairs({ raid.p, raid.b, raid.late, raid.out, raid.noshow }) do
                for nameID in pairs(map or {}) do
                    include(nameID)
                end
            end
        end
    end

    local candidates = {}
    for _, fullName in pairs(candidatesByID) do
        candidates[#candidates + 1] = {
            value = fullName,
            label = fullName,
        }
    end
    table.sort(candidates, function(a, b)
        return compareText(a.label, b.label)
    end)
    return candidates
end

function LV.UI:RenderMeterDetailAlts(frame, guildKey, row, headingY)
    local alts = self:AltRowsForMain(guildKey, row.id)
    local contentY = headingY - 28
    if #alts == 0 then
        -- One line is enough, which leaves more room for the raid nights.
        self:DrawMeterDetailHeading(frame, "Alts: None", headingY)
        return headingY - 28
    end
    self:DrawMeterDetailHeading(frame, "Alts", headingY)

    local startX = 24
    for index, alt in ipairs(alts) do
        local x = startX + (((index - 1) % 4) * 154)
        local y = contentY - (math.floor((index - 1) / 4) * 24)
        local name = self:TrackMeterDetail(LV.Widgets:Text(frame, alt.name))
        name:SetPoint("TOPLEFT", x, y)
        name:SetWidth(106)
        name:SetWordWrap(false)
        self:SetNameClassColor(name, guildKey, alt.id)

        local remove = self:TrackMeterDetail(LV.Widgets:Button(frame, "X", 18, 18, function()
            LV.Guild:SetRosterOverride(guildKey, alt.fullName, "guild", "")
            self:Refresh()
            self:RefreshMeterDetail(guildKey, row.id)
        end))
        remove:SetPoint("TOPLEFT", x + 108, y + 2)
        LV.Widgets:SetTooltip(remove, "Untag " .. alt.name .. " as an alt.")
    end
    return contentY - (math.ceil(#alts / 4) * 24) - 10
end

function LV.UI:RenderMeterDetailGrid(frame, guildKey, row, raidCount, titleY)
    local nights = self:VisibleMeterNights(row)
    if #nights == 0 and #(row.nights or {}) > 0 then
        local empty = self:TrackMeterDetail(LV.Widgets:Text(frame, "No raid nights match. Click a faded type above to show it again."))
        empty:SetPoint("TOPLEFT", 24, titleY - 30)
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
    end
    local scroll, content = LV.Widgets:ScrollFrame(frame)
    self:TrackMeterDetail(scroll)
    scroll:SetPoint("TOPLEFT", 20, titleY - 24)
    scroll:SetPoint("BOTTOMRIGHT", -36, 16)
    content:SetHeight(math.max(1, #nights * 30 + 2))

    for index, night in ipairs(nights) do
        local status = night.status or "empty"
        local color = detailStatusColors[status] or detailStatusColors.empty
        local teamColor = self:RaidTeamColor(guildKey, night.raid)

        local rowButton = CreateFrame("Button", nil, content, "BackdropTemplate")
        rowButton:SetPoint("TOPLEFT", 4, -2 - (index - 1) * 30)
        rowButton:SetSize(620, 26)
        LV.Widgets:ApplyBackdrop(rowButton, LV.Widgets.colors.panel, LV.Widgets.colors.border)
        self:DrawTeamAccent(rowButton, guildKey, night.raid)
        rowButton:SetScript("OnClick", function()
            self.attendanceSelectedRaid = night.raidID
            self.currentTab = "attendance"
            self.editingRaidID = nil
            frame:Hide()
            self:Refresh()
        end)
        rowButton:SetScript("OnEnter", function()
            rowButton:SetBackdropColor(unpack(LV.Widgets.colors.header))
            GameTooltip:SetOwner(rowButton, "ANCHOR_RIGHT")
            GameTooltip:SetText(date("%m/%d/%y %H:%M", tonumber(night.raid.st) or 0) .. " - " .. self:RaidTeamName(guildKey, night.raid))
            GameTooltip:AddLine(self:StatusLabel(status), 1, 1, 1)
            GameTooltip:Show()
        end)
        rowButton:SetScript("OnLeave", function()
            rowButton:SetBackdropColor(unpack(LV.Widgets.colors.panel))
            GameTooltip:Hide()
        end)

        local square = CreateFrame("Frame", nil, rowButton, "BackdropTemplate")
        square:SetPoint("LEFT", 16, 0)
        square:SetSize(16, 16)
        LV.Widgets:ApplyBackdrop(square, color,
            color == detailStatusColors.empty and LV.Widgets.colors.textMuted or LV.Widgets.colors.border)

        local actorText = ""
        if night.actorName and night.actorName ~= "" and night.actorName ~= row.name then
            actorText = " (as " .. night.actorName .. ")"
        end
        local text = LV.Widgets:Text(rowButton,
            date("%m/%d/%Y %H:%M", tonumber(night.raid.st) or 0) .. actorText)
        text:SetPoint("LEFT", square, "RIGHT", 10, 0)
        text:SetWidth(570)
        text:SetWordWrap(false)
        text:SetTextColor(teamColor.r, teamColor.g, teamColor.b, 1)
    end
end

-- Over 85% is green, 70-85% yellow, anything lower red.
local function attendanceColor(percent)
    return percent > 85 and meterColors.here or percent >= 70 and meterColors.late or meterColors.noshow
end

-- Share of eligible raids per status, with a green-to-red color for how good it is.
function LV.UI:MeterDetailStats(row, raidCount)
    local eligible = tonumber(row.eligibleRaids) or tonumber(raidCount) or 0
    local function stat(label, count, highIsGood)
        count = tonumber(count) or 0
        if eligible <= 0 then
            return { value = "-", label = label, count = count, eligible = 0, color = LV.Widgets.colors.textMuted }
        end
        local percent = math.floor((count / eligible * 100) + 0.5)
        local color
        if highIsGood then
            color = attendanceColor(percent)
        else
            color = count == 0 and meterColors.here or percent <= 10 and meterColors.late
                or percent <= 25 and meterColors.out or meterColors.noshow
        end
        return { value = percent .. "%", label = label, count = count, eligible = eligible, color = color }
    end
    return {
        stat("Attend", row.attended, true),
        stat("Here", row.here, true),
        stat("Late", row.late),
        stat("Out", row.out),
        stat("NoShow", row.noshow),
    }
end

-- Returns the width used, so the player's name can stop short of the boxes.
function LV.UI:DrawMeterDetailStats(frame, row, raidCount)
    local stats = self:MeterDetailStats(row, raidCount)
    local offset = 0
    for index = #stats, 1, -1 do
        local stat = stats[index]
        local cell = self:TrackMeterDetail(CreateFrame("Frame", nil, frame, "BackdropTemplate"))
        LV.Widgets:ApplyBackdrop(cell, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.border)
        local value = cell:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
        value:SetPoint("TOPLEFT", 10, -5)
        value:SetText(stat.value)
        value:SetTextColor(unpack(stat.color))
        local label = cell:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("BOTTOMLEFT", 10, 6)
        label:SetText(string.upper(stat.label))
        label:SetTextColor(unpack(LV.Widgets.colors.textMuted))
        local bar = cell:CreateTexture(nil, "ARTWORK")
        bar:SetColorTexture(unpack(stat.color))
        bar:SetPoint("BOTTOMLEFT", 1, 1)
        bar:SetPoint("BOTTOMRIGHT", -1, 1)
        bar:SetHeight(2)
        local width = math.ceil(math.max(tonumber(value:GetStringWidth()) or 0,
            tonumber(label:GetStringWidth()) or 0)) + 20
        cell:SetSize(width, 42)
        cell:SetPoint("TOPRIGHT", -52 - offset, -12)
        cell:EnableMouse(true)
        cell:SetScript("OnEnter", function()
            GameTooltip:SetOwner(cell, "ANCHOR_BOTTOM")
            GameTooltip:SetText((stat.label == "Attend" and "Attended (Here, Standby or Late)"
                or stat.label == "Here" and "Here or Standby" or stat.label)
                .. ": " .. stat.count .. " of " .. stat.eligible .. " eligible raids")
            GameTooltip:Show()
        end)
        cell:SetScript("OnLeave", function() GameTooltip:Hide() end)
        offset = offset + width + 4
    end
    return offset
end

function LV.UI:ShowMeterPlayerDetail(guildKey, row, raidCount)
    local frame = self:EnsureMeterDetailFrame()
    self:ClearMeterDetail()
    local record = LV.Store:GuildRecord(guildKey)
    local cfg = LV.Store:GetConfig(guildKey)
    local rosterTeams = {}
    local rosterAssignments = {}
    local rosterAssignmentCount = 0
    local firstRosterTeamID
    for _, configuredTeam in ipairs((cfg and cfg.teams) or {}) do
        local teamRoster = LV.Store:TeamRoster(guildKey, configuredTeam.id)
        if teamRoster then
            rosterTeams[#rosterTeams + 1] = { value = configuredTeam.id, label = configuredTeam.name }
            local assignment = teamRoster[tonumber(row.id)]
            if assignment then
                rosterAssignments[configuredTeam.id] = assignment
                rosterAssignmentCount = rosterAssignmentCount + 1
                firstRosterTeamID = firstRosterTeamID or configuredTeam.id
            end
        end
    end

    local preferredTeam = LV.Store:GetTeamByID(record, self.meterDetailRosterTeamID)
    if not preferredTeam or not LV.Store:TeamRoster(guildKey, preferredTeam.id) then
        preferredTeam = rosterTeams[1] and LV.Store:GetTeamByID(record, rosterTeams[1].value) or nil
        self.meterDetailRosterTeamID = preferredTeam and preferredTeam.id or "main"
    end
    local sourceTeamID = rosterAssignments[self.meterDetailRosterTeamID]
        and self.meterDetailRosterTeamID or firstRosterTeamID
    local sourceAssignment = sourceTeamID and rosterAssignments[sourceTeamID] or nil
    local canManageRoster = LV.Guild:CanModifySession()
    local currentTag, currentMainID = LV.Guild:InferRosterTag(guildKey, row.id)
    local currentMainName = currentMainID and LV.Store:DictionaryValue(guildKey, "n", currentMainID) or ""
    if self.meterDetailPlayerID ~= row.id then
        self.meterDetailPlayerID = row.id
        self.meterDetailTag = currentTag or "guild"
        self.meterDetailMain = currentMainName ~= "" and LV.Util:ShortName(currentMainName) or ""
        self.meterDetailClass = self:PlayerClassToken(guildKey, row.id)
        self.meterDetailRosterStatePlayerID = nil
    end
    if self.meterDetailRosterStatePlayerID ~= row.id then
        self.meterDetailRosterStatePlayerID = row.id
        self.meterDetailRosterTeams = {}
        for teamID in pairs(rosterAssignments) do
            self.meterDetailRosterTeams[teamID] = true
        end
        self.meterDetailRosterType = sourceAssignment and sourceAssignment.t or "raider"
        self.meterDetailPrimaryRole = sourceAssignment and sourceAssignment.p or ""
        self.meterDetailSecondaryRole = sourceAssignment and sourceAssignment.s or ""
        self.meterDetailRosterEditing = rosterAssignmentCount > 0
    end

    local detailFullName = row.fullName or LV.Store:DictionaryValue(guildKey, "n", row.id)
    local title = self:TrackMeterDetail(LV.Widgets:Text(frame,
        detailFullName ~= "" and detailFullName or row.name, "large"))
    title:SetPoint("TOPLEFT", 22, -18)
    title:SetWidth(math.max(120, 700 - 22 - 52 - 12 - self:DrawMeterDetailStats(frame, row, raidCount)))
    title:SetWordWrap(false)
    self:SetNameClassColor(title, guildKey, row.id)

    local close = self:TrackMeterDetail(LV.Widgets:Button(frame, "X", 30, 26, function()
        frame:Hide()
    end))
    close:SetPoint("TOPRIGHT", -12, -12)

    local tagLabel = self:TrackMeterDetail(LV.Widgets:Label(frame, "Tag"))
    tagLabel:SetPoint("TOPLEFT", 24, -58)
    local tag = self:TrackMeterDetail(LV.Widgets:Dropdown(frame, rosterTagValues, function()
        return self.meterDetailTag or "guild"
    end, function(value)
        self.meterDetailTag = value
        if value ~= "alt" then
            LV.Guild:SetRosterOverride(guildKey,
                row.fullName or LV.Store:DictionaryValue(guildKey, "n", row.id), value, "")
            self.meterDetailMain = ""
            self:Refresh()
        end
        self:ShowPlayerDetailForName(guildKey, row.id, self.meterDetailRosterTeamID)
    end, 210))
    tag:SetPoint("TOPLEFT", 92, -62)

    if self.meterDetailTag == "alt" then
        local mainCandidates = self:MeterDetailMainCandidates(guildKey, row.id)
        local mainLabel = self:TrackMeterDetail(LV.Widgets:Label(frame, "Main"))
        mainLabel:SetPoint("TOPLEFT", 360, -58)
        local mainSearch = self:TrackMeterDetail(LV.Widgets:SearchDropdown(frame, mainCandidates, function()
            return self.meterDetailMain or ""
        end, function(value)
            self.meterDetailMain = value
        end, 190, 6))
        mainSearch:SetPoint("TOPLEFT", 418, -62)

        local saveMain = self:TrackMeterDetail(LV.Widgets:Button(frame, "Save", 70, 28, function()
            local wanted = LV.Util:Trim(self.meterDetailMain):lower()
            local selectedMain
            for _, candidate in ipairs(mainCandidates) do
                if candidate.value:lower() == wanted or candidate.label:lower() == wanted then
                    selectedMain = candidate.value
                    break
                end
            end
            if not selectedMain then
                LV:Print("Search for and select this alt's main before saving.")
                return
            end
            LV.Guild:SetRosterOverride(guildKey,
                row.fullName or LV.Store:DictionaryValue(guildKey, "n", row.id), "alt", selectedMain)
            self.meterDetailMain = LV.Util:ShortName(selectedMain)
            self:Refresh()
            self:ShowPlayerDetailForName(guildKey, row.id, self.meterDetailRosterTeamID)
        end, "primary"))
        saveMain:SetPoint("LEFT", mainSearch, "RIGHT", 8, 0)
    end

    local detectedClass = self:PlayerClassToken(guildKey, row.id)
    local rosterHeadingY = -108
    if LV.Util:IsBlank(detectedClass) then
        local classLabel = self:TrackMeterDetail(LV.Widgets:Label(frame, "Class"))
        classLabel:SetPoint("TOPLEFT", 24, -94)
        local class = self:TrackMeterDetail(LV.Widgets:Dropdown(frame, classValues, function()
            return self.meterDetailClass or ""
        end, function(value)
            self.meterDetailClass = value
            if value ~= "" then
                LV.Store:SetPlayerClass(guildKey, row.id, value)
                self:ShowPlayerDetailForName(guildKey, row.id, self.meterDetailRosterTeamID)
            end
        end, 210))
        class:SetPoint("TOPLEFT", 92, -98)
        rosterHeadingY = -144
    end

    self:DrawMeterDetailHeading(frame, "Roster", rosterHeadingY)
    local nextSectionY
    if not self.meterDetailRosterEditing then
        local addRoster = self:TrackMeterDetail(LV.Widgets:Button(frame, "Add to Roster", 126, 28, function()
            if not canManageRoster then
                return
            end
            self.meterDetailRosterEditing = true
            if not next(self.meterDetailRosterTeams or {}) and preferredTeam then
                self.meterDetailRosterTeams[preferredTeam.id] = true
            end
            self:ShowPlayerDetailForName(guildKey, row.id, self.meterDetailRosterTeamID)
        end, "success"))
        addRoster:SetPoint("TOPLEFT", 24, rosterHeadingY - 30)
        addRoster:SetEnabled(canManageRoster and #rosterTeams > 0)
        if #rosterTeams == 0 then
            LV.Widgets:SetTooltip(addRoster, "Configure a raid team before adding roster players.")
        end
        nextSectionY = rosterHeadingY - 76
    else
        local rowOneY = rosterHeadingY - 34
        local rowTwoY = rowOneY - 38

        local teamsLabel = self:TrackMeterDetail(LV.Widgets:Label(frame, "Teams"))
        teamsLabel:SetPoint("TOPLEFT", 24, rowOneY + 4)
        local teams = self:TrackMeterDetail(LV.Widgets:MultiSelectDropdown(frame, rosterTeams, function()
            return self.meterDetailRosterTeams or {}
        end, function(teamID, selected)
            self.meterDetailRosterTeams[teamID] = selected and true or nil
        end, 210))
        teams:SetPoint("TOPLEFT", 92, rowOneY)
        teams:SetEnabled(canManageRoster)

        local typeLabel = self:TrackMeterDetail(LV.Widgets:Label(frame, "Type"))
        typeLabel:SetPoint("TOPLEFT", 360, rowOneY + 4)
        local rosterType = self:TrackMeterDetail(LV.Widgets:Dropdown(frame, teamRosterTypeValues, function()
            return self.meterDetailRosterType or "raider"
        end, function(value)
            self.meterDetailRosterType = value
        end, 210))
        rosterType:SetPoint("TOPLEFT", 438, rowOneY)
        rosterType:SetEnabled(canManageRoster)

        local primaryLabel = self:TrackMeterDetail(LV.Widgets:Label(frame, "Primary"))
        primaryLabel:SetPoint("TOPLEFT", 24, rowTwoY + 4)
        local primary = self:TrackMeterDetail(LV.Widgets:Dropdown(frame, teamRosterRoleValues, function()
            return self.meterDetailPrimaryRole or ""
        end, function(value)
            self.meterDetailPrimaryRole = value
            if self.meterDetailSecondaryRole == value then
                self.meterDetailSecondaryRole = ""
            end
        end, 210))
        primary:SetPoint("TOPLEFT", 92, rowTwoY)
        primary:SetEnabled(canManageRoster)

        local secondaryLabel = self:TrackMeterDetail(LV.Widgets:Label(frame, "Secondary"))
        secondaryLabel:SetPoint("TOPLEFT", 360, rowTwoY + 4)
        local secondary = self:TrackMeterDetail(LV.Widgets:Dropdown(frame, teamRosterSecondaryRoleValues, function()
            return self.meterDetailSecondaryRole or ""
        end, function(value)
            self.meterDetailSecondaryRole = value ~= self.meterDetailPrimaryRole and value or ""
        end, 210))
        secondary:SetPoint("TOPLEFT", 438, rowTwoY)
        secondary:SetEnabled(canManageRoster)

        local actionY = rowTwoY - 38
        local saveRoster = self:TrackMeterDetail(LV.Widgets:Button(frame, "Save Roster", 112, 28, function()
            if not canManageRoster then
                return
            end
            local selectedCount = 0
            for _, option in ipairs(rosterTeams) do
                if self.meterDetailRosterTeams[option.value] then
                    selectedCount = selectedCount + 1
                end
            end
            if selectedCount == 0 then
                LV:Print("Select at least one team before saving the roster assignment.")
                return
            end
            if LV.Util:Trim(self.meterDetailPrimaryRole) == "" then
                LV:Print("Choose a primary role before saving the roster assignment.")
                return
            end

            for _, option in ipairs(rosterTeams) do
                local previous = rosterAssignments[option.value]
                if self.meterDetailRosterTeams[option.value] then
                    local assignment = LV.Store:SetTeamRosterPlayer(guildKey, option.value, row.id,
                        self.meterDetailRosterType or "raider", self.meterDetailPrimaryRole,
                        self.meterDetailSecondaryRole)
                    if assignment and LV.RosterSync then
                        LV.RosterSync:PublishPlayer(guildKey, option.value, row.id, assignment, false)
                    end
                elseif previous and LV.Store:RemoveTeamRosterPlayer(guildKey, option.value, row.id) then
                    if LV.RosterSync then
                        LV.RosterSync:PublishPlayer(guildKey, option.value, row.id, previous, true)
                    end
                end
            end
            LV:Print("Saved " .. tostring(row.name) .. " on " .. tostring(selectedCount) .. " team"
                .. (selectedCount == 1 and "." or "s."))
            self.meterDetailRosterStatePlayerID = nil
            self:Refresh()
            self:ShowPlayerDetailForName(guildKey, row.id, self.meterDetailRosterTeamID)
        end, "success"))
        saveRoster:SetPoint("TOPLEFT", 92, actionY)
        saveRoster:SetEnabled(canManageRoster)

        if rosterAssignmentCount > 0 and canManageRoster then
            local removeRoster = self:TrackMeterDetail(LV.Widgets:Button(frame, "Remove", 90, 28, function()
                for _, option in ipairs(rosterTeams) do
                    local previous = rosterAssignments[option.value]
                    if previous and LV.Store:RemoveTeamRosterPlayer(guildKey, option.value, row.id) then
                        if LV.RosterSync then
                            LV.RosterSync:PublishPlayer(guildKey, option.value, row.id, previous, true)
                        end
                    end
                end
                self.meterDetailRosterStatePlayerID = nil
                self.meterDetailRosterEditing = false
                self:Refresh()
                self:ShowPlayerDetailForName(guildKey, row.id, self.meterDetailRosterTeamID)
            end, "danger"))
            removeRoster:SetPoint("LEFT", saveRoster, "RIGHT", 8, 0)
        end
        nextSectionY = actionY - 42
    end

    local attendanceHeadingY = self:RenderMeterDetailAlts(frame, guildKey, row, nextSectionY)
    self:DrawMeterDetailHeading(frame, "Attendance", attendanceHeadingY)

    local eligibleRaids = tonumber(row.eligibleRaids) or raidCount
    local percent = self:MeterAttendancePercent(row, raidCount)
    local summary = self:TrackMeterDetail(LV.Widgets:Text(frame, tostring(percent) .. "% attendance  "
        .. tostring(row.attended or 0) .. "/" .. tostring(eligibleRaids) .. " eligible raids attended"
        .. (row.attendanceMain and ("  (counted with main, " .. row.attendanceMain .. ")") or "")))
    summary:SetTextColor(unpack(LV.Widgets.colors.muted))
    summary:SetPoint("TOPLEFT", 24, attendanceHeadingY - 28)

    local legendY = attendanceHeadingY - 58
    local function redraw()
        self:ShowMeterPlayerDetail(guildKey, row, raidCount)
    end
    self:DrawMeterDetailLegend(frame, "Here / Standby", "here", 24, legendY, redraw)
    self:DrawMeterDetailLegend(frame, "Late", "late", 150, legendY, redraw)
    self:DrawMeterDetailLegend(frame, "Out", "out", 218, legendY, redraw)
    self:DrawMeterDetailLegend(frame, "NoShow", "noshow", 280, legendY, redraw)
    self:DrawMeterDetailLegend(frame, "Not Yet Joined", "prejoin", 380, legendY, redraw)
    -- Only shown when some nights have no status.
    for _, night in ipairs(row.nights or {}) do
        if night.status == "empty" then
            self:DrawMeterDetailLegend(frame, "Not marked", "empty", 520, legendY, redraw)
            break
        end
    end

    local nightsTitle = self:TrackMeterDetail(LV.Widgets:Label(frame, "Raid Nights - Newest First"
        .. (next(self.meterDetailHidden or {}) and ("  (" .. #self:VisibleMeterNights(row) .. " of "
            .. #(row.nights or {}) .. ")") or "")))
    local nightsTitleY = attendanceHeadingY - 94
    nightsTitle:SetPoint("TOPLEFT", 24, nightsTitleY)

    frame:SetHeight(math.max(640, math.min(760, -nightsTitleY + 215)))
    self:RenderMeterDetailGrid(frame, guildKey, row, raidCount, nightsTitleY)
    frame:Show()
    frame:Raise()
end

function LV.UI:RenderAttendanceMeter()
    local guildInfo = self:CurrentGuildOrMessage()
    if not guildInfo then
        return
    end

    local record = LV.Store:GuildRecord(guildInfo.key)
    local cfg = LV.Store:GetConfig(guildInfo.key)
    local rangeValues = LV.Seasons:MeterRangeValues()
    self.meterRange = self.meterRange or "months:3"
    if not containsValue(rangeValues, self.meterRange) then
        self.meterRange = "months:3"
    end
    self.meterTeamID = self.meterTeamID or "all"

    local teamValues = self:MeterTeamValues(cfg)
    local validTeam = false
    for _, item in ipairs(teamValues) do
        if item.value == self.meterTeamID then
            validTeam = true
            break
        end
    end
    if not validTeam then
        self.meterTeamID = "all"
    end
    if self.meterShowPugs == nil then
        self.meterShowPugs = true
    end
    local pugsSelected = self.meterTeamID == LV.Constants.PUG_TEAM_ID
    local includePugs = pugsSelected or self.meterShowPugs

    self:SetPageHeader("Attendance", pageDefinitions.meter.hint, guildInfo)

    local toolbar = self:CreateToolbar(-84, 46)
    local rangeLabel = self:ToolbarLabel(toolbar, "Range")
    rangeLabel:SetPoint("LEFT", 24, 0)
    local range = LV.Widgets:Dropdown(toolbar, rangeValues, function()
        return self.meterRange
    end, function(value)
        self.meterRange = value
        self.meterScroll = 0
        self:Refresh()
    end, 170)
    range:SetPoint("LEFT", rangeLabel, "RIGHT", 10, 0)

    local teamLabel = self:ToolbarLabel(toolbar, "Team")
    teamLabel:SetPoint("LEFT", range, "RIGHT", 18, 0)
    local team = LV.Widgets:Dropdown(toolbar, teamValues, function()
        return self.meterTeamID
    end, function(value)
        self.meterTeamID = value
        self:Refresh()
    end, 140)
    team:SetPoint("LEFT", teamLabel, "RIGHT", 10, 0)

    local separator = self:ToolbarSeparator(toolbar)
    separator:SetPoint("LEFT", team, "RIGHT", 16, 0)
    local showPugs = LV.Widgets:Check(toolbar, "Show pugs", function(value)
        self.meterShowPugs = value
        self:Refresh()
    end)
    showPugs:SetPoint("LEFT", separator, "RIGHT", 16, 0)
    showPugs:SetChecked(includePugs)
    if pugsSelected then
        showPugs:SetEnabled(false)
        showPugs.label:SetTextColor(unpack(LV.Widgets.colors.muted))
        LV.Widgets:SetTooltip(showPugs, "Pugs are always included when the Pugs raid tag is selected.")
    end

    local panel = LV.Widgets:Section(self.content, "Attendance", 520)
    panel:SetPoint("TOPLEFT", 22, -142)
    panel:SetPoint("BOTTOMRIGHT", -22, 22)

    local rows, maxTotal, raidCount, guildRows, pugRows = self:AttendanceMeterRows(
        guildInfo.key, record, self.meterRange, self.meterTeamID, includePugs)
    local displayRows = self:MeterDisplayRows(guildRows, pugRows, includePugs)

    local countText
    if includePugs then
        countText = tostring(#(guildRows or {})) .. " guild player(s), " .. tostring(#(pugRows or {})) .. " pug(s), " .. tostring(raidCount) .. " raid(s)"
    else
        countText = tostring(#rows) .. " player(s), " .. tostring(raidCount) .. " raid(s)"
    end
    local count = LV.Widgets:Text(panel.header, countText)
    count:SetTextColor(unpack(LV.Widgets.colors.muted))
    count:SetPoint("RIGHT", -18, 0)

    local percentTotal = 0
    for _, guildRow in ipairs(guildRows or {}) do
        percentTotal = percentTotal + self:MeterAttendancePercent(guildRow, raidCount)
    end
    local stats = { { tostring(#(guildRows or {})), "Players" } }
    if includePugs then
        stats[#stats + 1] = { tostring(#(pugRows or {})), "Pugs" }
    end
    stats[#stats + 1] = { tostring(raidCount), "Raids" }
    if #(guildRows or {}) > 0 then
        stats[#stats + 1] = { tostring(math.floor((percentTotal / #guildRows) + 0.5)) .. "%", "Avg attend", true }
    end
    self:SetHeaderStats(stats)

    self:DrawMeterLegend(panel, "Here / Standby", meterColors.here, 24, -44)
    self:DrawMeterLegend(panel, "Late", meterColors.late, 150, -44)
    self:DrawMeterLegend(panel, "Posted Out", meterColors.out, 218, -44)
    self:DrawMeterLegend(panel, "NoShow", meterColors.noshow, 334, -44)
    self:DrawMeterLegend(panel, "Not Yet Joined", meterColors.prejoin, 440, -44)

    local availableWidth = math.max(650, (tonumber(panel:GetWidth()) or 720) - 40)
    local raidsWidth, percentWidth = 64, 56
    local barX = 146
    local barWidth = math.max(300, availableWidth - barX - raidsWidth - percentWidth - 30)
    local raidsX = barX + barWidth + 14
    local percentX = raidsX + raidsWidth + 6
    self:ColumnHeader(panel, "Player", 24, -74)
    self:ColumnHeader(panel, "Raid nights by status", barX, -74)
    self:ColumnHeader(panel, "Raids", raidsX, -74, raidsWidth, "RIGHT")
    self:ColumnHeader(panel, "Attend", percentX, -74, percentWidth, "RIGHT")

    if raidCount == 0 or #rows == 0 then
        local empty = LV.Widgets:Text(panel, "No marked raid attendance in this window.")
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
        empty:SetPoint("TOPLEFT", 24, -104)
        return
    end

    local scroll, scrollContent = LV.Widgets:ScrollFrame(panel)
    scroll:SetPoint("TOPLEFT", 0, -92)
    scroll:SetPoint("BOTTOMRIGHT", -8, 10)
    scroll:HookScript("OnVerticalScroll", function(selfScroll)
        self.meterScroll = selfScroll:GetVerticalScroll()
    end)

    local y = -2
    local rowIndex = 0
    for _, item in ipairs(displayRows) do
        if item.section then
            local section = scrollContent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            section:SetText(string.upper(item.section) .. "  " .. tostring(item.count or 0))
            section:SetTextColor(unpack(LV.Widgets.colors.sectionTitle))
            section:SetPoint("TOPLEFT", 24, y - 8)
            y = y - 28
            rowIndex = 0
        else
            rowIndex = rowIndex + 1
            local meterRow = item.row
            local rowBackground = scrollContent:CreateTexture(nil, "BACKGROUND")
            rowBackground:SetPoint("TOPLEFT", 12, y)
            rowBackground:SetPoint("TOPRIGHT", -2, y)
            rowBackground:SetHeight(28)
            rowBackground:SetColorTexture(unpack(LV.Widgets:RowColor(rowIndex)))

            local nameButton = CreateFrame("Button", nil, scrollContent)
            nameButton:SetPoint("TOPLEFT", 24, y - 5)
            nameButton:SetSize(116, 18)
            nameButton.text = LV.Widgets:Text(nameButton, meterRow.name)
            nameButton.text:SetPoint("LEFT", 0, 0)
            nameButton.text:SetWidth(116)
            nameButton.text:SetWordWrap(false)
            self:SetNameClassColor(nameButton.text, guildInfo.key, meterRow.id)
            nameButton:SetScript("OnEnter", function()
                rowBackground:SetColorTexture(unpack(LV.Widgets.colors.surfaceHover))
            end)
            nameButton:SetScript("OnLeave", function()
                rowBackground:SetColorTexture(unpack(LV.Widgets:RowColor(rowIndex)))
            end)
            nameButton:SetScript("OnClick", function()
                self:ShowMeterPlayerDetail(guildInfo.key, meterRow, raidCount)
            end)

            self:DrawMeterBar(scrollContent, meterRow, maxTotal, barX, y - 8, barWidth)

            local eligible = tonumber(meterRow.eligibleRaids) or raidCount
            local raids = LV.Widgets:Text(scrollContent, tostring(meterRow.attended or 0) .. "/" .. tostring(eligible))
            raids:SetPoint("TOPLEFT", raidsX, y - 7)
            raids:SetWidth(raidsWidth)
            raids:SetJustifyH("RIGHT")
            raids:SetTextColor(unpack(LV.Widgets.colors.textMuted))

            local percent = self:MeterAttendancePercent(meterRow, raidCount)
            local percentText = LV.Widgets:Text(scrollContent, tostring(percent) .. "%")
            percentText:SetPoint("TOPLEFT", percentX, y - 7)
            percentText:SetWidth(percentWidth)
            percentText:SetJustifyH("RIGHT")
            percentText:SetWordWrap(false)
            percentText:SetTextColor(unpack(eligible > 0 and attendanceColor(percent) or LV.Widgets.colors.textMuted))

            y = y - 28
        end
    end
    scrollContent:SetHeight(math.max(1, -y + 8))
    scroll:SetVerticalScroll(math.max(0, math.min(tonumber(self.meterScroll) or 0, scroll:GetVerticalScrollRange())))
end

function LV.UI:DrawProgressBar(parent, current, total, x, y, width)
    local bar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    bar:SetPoint("TOPLEFT", x, y)
    bar:SetSize(width or 420, 18)
    LV.Widgets:ApplyBackdrop(bar, meterColors.empty, LV.Widgets.colors.border)
    bar.fill = bar:CreateTexture(nil, "ARTWORK")
    bar.fill:SetColorTexture(unpack(LV.Widgets.colors.active))
    bar.fill:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, -1)
    bar.fill:SetHeight(16)
    bar.label = LV.Widgets:Text(bar, "")
    bar.label:SetPoint("CENTER")
    bar.label:SetTextColor(unpack(LV.Widgets.colors.white))
    self:UpdateProgressBar(bar, current, total)
    return bar
end

function LV.UI:UpdateProgressBar(bar, current, total)
    if not bar then
        return
    end
    current = math.max(0, tonumber(current) or 0)
    total = math.max(1, tonumber(total) or 1)
    local fillWidth = math.floor((bar:GetWidth() * math.min(current, total) / total) + 0.5)
    bar.fill:SetShown(fillWidth > 0)
    if fillWidth > 0 then
        bar.fill:SetWidth(math.max(1, fillWidth - 2))
    end
    bar.label:SetText(tostring(current) .. "/" .. tostring(total))
end

function LV.UI:LootItemDisplay(guildKey, row)
    local itemKey = LV.Store:DictionaryValue(guildKey, "i", row and row.item)
    local itemID = tonumber(row and row.itemID) or LV.Util:ItemID(itemKey) or 0
    local itemName, itemLink, itemQuality, itemIcon

    if type(GetItemInfo) == "function" then
        local lookup = itemKey ~= "" and itemKey or itemID
        local result = { pcall(GetItemInfo, lookup) }
        if result[1] then
            itemName = result[2]
            itemLink = result[3]
            itemQuality = result[4]
            itemIcon = result[11]
        end
    end

    if not itemName and C_Item and C_Item.GetItemInfo then
        local lookup = itemKey ~= "" and itemKey or itemID
        local result = { pcall(C_Item.GetItemInfo, lookup) }
        if result[1] then
            itemName = result[2]
            itemLink = result[3]
            itemQuality = result[4]
            itemIcon = result[11]
        end
    end

    if not itemIcon and type(GetItemIcon) == "function" then
        local lookup = itemLink or itemKey ~= "" and itemKey or itemID
        local result = { pcall(GetItemIcon, lookup) }
        if result[1] then
            itemIcon = result[2]
        end
    end
    if not itemIcon and C_Item and C_Item.GetItemIconByID and itemID > 0 then
        local result = { pcall(C_Item.GetItemIconByID, itemID) }
        if result[1] then
            itemIcon = result[2]
        end
    end

    if not itemName and C_Item and C_Item.RequestLoadItemDataByID and itemID > 0 then
        pcall(C_Item.RequestLoadItemDataByID, itemID)
    end

    local tierToken = LV.Tier and LV.Tier.Token and LV.Tier:Token(itemID)
    local displayName = itemName
        or (tierToken and tierToken.name)
        or tostring(itemKey or ""):match("%[(.-)%]")
        or (itemID > 0 and ("Item " .. tostring(itemID)) or tostring(itemKey or "item"))
    local tooltipLink = itemLink or (itemKey ~= "" and itemKey or (itemID > 0 and ("item:" .. tostring(itemID)) or nil))
    local color = ITEM_QUALITY_COLORS and itemQuality and ITEM_QUALITY_COLORS[itemQuality]
    return displayName, tooltipLink, color, itemIcon
end

function LV.UI:LootMethodLabel(value)
    local labels = {
        need = "Need",
        offspec = "OSpec",
        transmog = "Tmog",
        greed = "Greed",
        pass = "Pass",
        noroll = "NoRoll",
    }

    value = tostring(value or "")
    if value == "" then
        return ""
    end
    if value:match("^%d+$") then
        return ""
    end

    return labels[value] or value
end

function LV.UI:LootRollGroup(value)
    value = tostring(value or ""):lower()
    if value == "need" or value == "offspec" then
        return "need"
    elseif value == "greed" then
        return "greed"
    elseif value == "transmog" or value == "tmog" then
        return "transmog"
    end
    return nil
end

function LV.UI:LootRollVisual(value)
    local group = self:LootRollGroup(value)
    return group, group and lootRollVisuals[group] or nil
end

function LV.UI:LootBreakdownCount(row)
    local count = 0
    for _, entry in ipairs((row and row.rb) or {}) do
        if type(entry) == "table" and entry.p then
            count = count + 1
        end
    end
    return count
end

function LV.UI:LootWinnerRollInfo(row)
    if type(row) ~= "table" or type(row.rb) ~= "table" then
        return nil, nil
    end

    local function infoFrom(entry)
        if type(entry) ~= "table" then
            return nil, nil, false
        end

        local roll = tostring(entry.r or "")
        if roll:match("^%d+$") then
            roll = ""
        end
        local raw = tostring(entry.raw or "")
        if roll ~= "" or raw ~= "" then
            return roll ~= "" and roll or nil, raw ~= "" and raw or nil, true
        end
        return nil, nil, false
    end

    for _, entry in ipairs(row.rb) do
        if type(entry) == "table" and entry.w then
            local roll, raw, found = infoFrom(entry)
            if found then
                return roll, raw
            end
        end
    end

    for _, entry in ipairs(row.rb) do
        if type(entry) == "table" and row.p and entry.p == row.p then
            local roll, raw, found = infoFrom(entry)
            if found then
                return roll, raw
            end
        end
    end

    return nil, nil
end

function LV.UI:LootWinnerRoll(row)
    local roll = self:LootWinnerRollInfo(row)
    return roll
end

function LV.UI:LootMethodDisplay(row)
    local winnerRoll = self:LootWinnerRollInfo(row)
    local label = self:LootMethodLabel(winnerRoll or (row and row.r))
    if label == "" and row and row.tr then
        label = "Traded"
    end

    return label
end

function LV.UI:CreateLootMethodDisplay(parent, guildKey, row, x, y, width, justify, iconOnly)
    local method = self:LootMethodDisplay(row)
    local winnerRoll = self:LootWinnerRoll(row) or (row and row.r)
    local _, rollVisual = self:LootRollVisual(winnerRoll)
    local host = CreateFrame("Frame", nil, parent)
    host:SetPoint("TOPLEFT", x, y)
    host:SetSize(width, 18)
    host:EnableMouse(true)
    local icon = host:CreateTexture(nil, "ARTWORK")
    icon:SetSize(16, 16)
    if rollVisual and icon.SetAtlas then
        icon:SetAtlas(rollVisual.atlas, false)
    else
        icon:SetTexture(unknownLootRollTexture)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    if iconOnly then
        icon:SetPoint("CENTER")
    else
        icon:SetPoint(justify == "RIGHT" and "RIGHT" or "LEFT")
    end
    host.icon = icon
    if not iconOnly then
        local label = LV.Widgets:Text(host, method)
        if justify == "RIGHT" then
            label:SetPoint("RIGHT", -20, 0)
            label:SetJustifyH("RIGHT")
        else
            label:SetPoint("LEFT", 20, 0)
        end
        label:SetWidth(math.max(1, width - 20))
        label:SetWordWrap(false)
    end
    host:SetScript("OnEnter", function()
        GameTooltip:SetOwner(host, "ANCHOR_RIGHT")
        if self:LootBreakdownCount(row) > 0 then
            local color = LV.Widgets.colors.yellow
            GameTooltip:SetText("PopLoot Rolls", color[1], color[2], color[3])
            self:AddLootBreakdownTooltip(guildKey, row, false)
        elseif row and row.src == "bonus" then
            GameTooltip:SetText("Bonus Roll")
        elseif method ~= "" then
            GameTooltip:SetText("Loot roll: " .. method)
        else
            GameTooltip:SetText("No roll details recorded")
        end
        GameTooltip:Show()
    end)
    host:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return host
end

function LV.UI:LootDifficultyAbbrev(guildKey, row)
    local difficulty = self:LootDifficultyDisplay(guildKey, row)
    local value = tostring(difficulty or ""):lower()
    local difficultyID = tonumber(row and row.did) or 0

    if value:find("mythic", 1, true) or difficultyID == 16 or difficultyID == 23 then
        return "M"
    elseif value:find("heroic", 1, true) or difficultyID == 15 then
        return "H"
    elseif value:find("raid finder", 1, true) or value:find("lfr", 1, true)
        or value == "world" or difficultyID == 17 or difficultyID == 250 then
        return "L"
    elseif value:find("normal", 1, true) or difficultyID == 14 then
        return "N"
    end

    return ""
end

function LV.UI:SelectedRaidDifficulties()
    if not self.historyDifficulties then
        local selected = {}
        local saved = self:HistoryFilterPreference("raidDifficulties", nil)
        if type(saved) == "table" then
            for _, definition in ipairs(raidDifficultyThresholds) do
                if saved[definition.value] then
                    selected[definition.value] = true
                end
            end
        end
        if next(selected) == nil then
            -- Carry over the older "minimum difficulty" preference.
            local minimum = raidDifficultyRankByValue[self:HistoryFilterPreference("raidMinDifficulty", "lfr")] or 1
            for _, definition in ipairs(raidDifficultyThresholds) do
                if definition.rank >= minimum then
                    selected[definition.value] = true
                end
            end
        end
        self.historyDifficulties = selected
    end
    return self.historyDifficulties
end

function LV.UI:ToggleRaidDifficulty(value)
    local selected = self:SelectedRaidDifficulties()
    if selected[value] then
        local count = 0
        for _ in pairs(selected) do
            count = count + 1
        end
        if count <= 1 then
            return false
        end
        selected[value] = nil
    else
        selected[value] = true
    end
    local saved = {}
    for key in pairs(selected) do
        saved[key] = true
    end
    self:SetHistoryFilterPreference("raidDifficulties", saved)
    return true
end

function LV.UI:AllRaidDifficultiesSelected()
    local selected = self:SelectedRaidDifficulties()
    for _, definition in ipairs(raidDifficultyThresholds) do
        if not selected[definition.value] then
            return false
        end
    end
    return true
end

function LV.UI:RaidDifficultyBuckets()
    local selected = self:SelectedRaidDifficulties()
    local buckets = {}
    for _, definition in ipairs(raidDifficultyThresholds) do
        if selected[definition.value] then
            buckets[#buckets + 1] = definition.bucket
        end
    end
    return buckets
end

function LV.UI:EventDifficultyAbbrev(guildKey, record, row)
    local difficulty = self:LootDifficultyAbbrev(guildKey, row)
    if difficulty ~= "" then
        return difficulty
    end

    if row and row.loot then
        for _, loot in ipairs((record and record.l) or {}) do
            if type(loot) == "table" and tostring(loot.id or "") == tostring(row.loot) then
                difficulty = self:LootDifficultyAbbrev(guildKey, loot)
                if difficulty ~= "" then
                    return difficulty
                end
                break
            end
        end
    end

    local raid = type(record) == "table" and type(record.r) == "table" and row and row.sid and record.r[row.sid]
    return type(raid) == "table" and self:LootDifficultyAbbrev(guildKey, raid) or ""
end

function LV.UI:EventMatchesDifficultyFilter(guildKey, record, row)
    local difficulty = self:EventDifficultyAbbrev(guildKey, record, row)
    local rank = raidDifficultyRankByAbbreviation[difficulty]
    if not rank then
        return self:AllRaidDifficultiesSelected()
    end
    local definition = raidDifficultyThresholds[rank]
    return definition ~= nil and self:SelectedRaidDifficulties()[definition.value] == true
end

function LV.UI:LootBossDisplay(guildKey, row)
    if type(row) ~= "table" then
        return ""
    end

    local boss = LV.Store:DictionaryValue(guildKey, "s", row.boss)
    if boss ~= "" then
        return boss
    end

    local record = LV.Store:GuildRecord(guildKey)
    local raid = record and record.r and row.sid and record.r[row.sid]
    if type(raid) == "table" then
        for _, kill in ipairs(raid.kills or {}) do
            if tonumber(kill.e) == tonumber(row.e) then
                boss = LV.Store:DictionaryValue(guildKey, "s", kill.b)
                if boss ~= "" then
                    return boss
                end
            end
        end
    end

    if (tonumber(row.e) or 0) ~= 0 or row.src == "bonus" then
        return ""
    end
    if row.src == "boss" or row.src == "trash" then
        -- The game reported this drop without a boss fight.
        return "Trash"
    end
    if row.src ~= "roll" then
        return ""
    end

    -- Roll wins arrive without a boss. Use the boss killed just before, but only
    -- if the same item is already known to drop from it.
    local lastKill
    for _, kill in ipairs(type(raid) == "table" and raid.kills or {}) do
        local age = (tonumber(row.ts) or 0) - (tonumber(kill.ts) or 0)
        if age >= 0 and age <= 600 and (not lastKill or (tonumber(kill.ts) or 0) > (tonumber(lastKill.ts) or 0)) then
            lastKill = kill
        end
    end
    if lastKill and (tonumber(row.itemID) or 0) > 0 then
        for _, other in ipairs(record.l or {}) do
            if type(other) == "table" and tonumber(other.itemID) == tonumber(row.itemID)
                and (tonumber(other.e) or 0) ~= 0 and tonumber(other.e) == tonumber(lastKill.e) then
                return LV.Store:DictionaryValue(guildKey, "s", lastKill.b)
            end
        end
    end
    return ""
end

function LV.UI:LootBossDifficultyDisplay(guildKey, row)
    local boss = self:LootBossDisplay(guildKey, row)
    local difficulty = self:LootDifficultyAbbrev(guildKey, row)
    if boss ~= "" and difficulty ~= "" then
        return "(" .. difficulty .. ") " .. boss
    elseif boss ~= "" then
        return boss
    elseif difficulty ~= "" then
        return "(" .. difficulty .. ")"
    end
    return ""
end

function LV.UI:LootInstanceDisplay(guildKey, row)
    local instance = LV.Store:DictionaryValue(guildKey, "s", row and row.inst)
    if instance ~= "" then
        return instance
    end
    return ""
end

function LV.UI:LootDifficultyDisplay(guildKey, row)
    local difficulty = LV.Store:DictionaryValue(guildKey, "s", row and row.diff)
    local difficultyID = tonumber(row and row.src == "bonus" and row.bdid) or tonumber(row and row.did) or 0
    if row and row.src == "bonus" and difficultyID > 0 then
        return difficultyLabels[difficultyID] or tostring(difficultyID)
    end
    if difficultyID == 250 or tostring(difficulty or ""):lower() == "world" then
        return "Raid Finder"
    end
    if difficulty ~= "" then
        return difficulty
    end
    return difficultyLabels[difficultyID] or (difficultyID > 0 and tostring(difficultyID) or "")
end

function LV.UI:TierHistoryGroups(guildKey, seasonFilter, typeFilter)
    local record = LV.Store:GuildRecord(guildKey)
    local groups = {}
    local total = 0
    local seasonID = LV.Seasons:ResolveFilter(seasonFilter or "current")
    typeFilter = typeFilter or "all"

    for _, definition in ipairs(LV.Tier:Types(seasonID)) do
        groups[definition.id] = {
            definition = definition,
            rows = {},
        }
    end

    for index = #((record and record.l) or {}), 1, -1 do
        local row = record.l[index]
        local token = LV.Tier:TokenForRow(guildKey, row)
        local groupType = token and LV.Tier:GroupTypeForRow(guildKey, row, token) or nil
        if token
            and token.seasonID == seasonID
            and seasonID == LV.Seasons:EventSeasonID(guildKey, record, row)
            and self:EventMatchesRaidTag(record, row, self.historyTeamID)
            and self:EventMatchesDifficultyFilter(guildKey, record, row)
            and row.src ~= "bonus"
            and not (LV.Loot and LV.Loot.IsWarboundRow and LV.Loot:IsWarboundRow(guildKey, row))
            and (typeFilter == "all" or groupType == typeFilter) then
            local group = groups[groupType]
            if group then
                group.rows[#group.rows + 1] = {
                    loot = row,
                    token = token,
                }
                total = total + 1
            end
        end
    end

    return groups, total, seasonID
end

function LV.UI:LootSearchText(guildKey, row)
    local itemName = self:LootItemDisplay(guildKey, row)
    local player = LV.Store:DictionaryValue(guildKey, "n", row and row.p)
    local record = LV.Store:GuildRecord(guildKey)
    local finalOwner = LV.Store:DictionaryValue(guildKey, "n", self:RaidFinalLootOwner(record, row))
    local itemKey = LV.Store:DictionaryValue(guildKey, "i", row and row.item)
    local parts = {
        date("%m/%d %H:%M", row and row.ts or 0),
        player,
        LV.Util:ShortName(player),
        finalOwner,
        LV.Util:ShortName(finalOwner),
        itemName,
        itemKey,
        self:LootBossDifficultyDisplay(guildKey, row),
        self:LootInstanceDisplay(guildKey, row),
        self:LootDifficultyDisplay(guildKey, row),
        self:LootMethodDisplay(row),
    }
    return table.concat(parts, " "):lower()
end

function LV.UI:CreateHistorySearch(parent, stateKey, x, y)
    local searchText = LV.Util:Trim(self[stateKey] or "")
    local searchLabel = LV.Widgets:Label(parent, "Search")
    searchLabel:SetPoint("TOPLEFT", x or 24, y or -245)

    local function commitSearch(value)
        value = LV.Util:Trim(value or "")
        if value ~= LV.Util:Trim(self[stateKey] or "") then
            self[stateKey] = value
            self.historyOffset = 0
            self:Refresh()
        end
    end

    local search = LV.Widgets:EditBox(parent, 240, 24, commitSearch)
    search:SetText(searchText)
    search:SetPoint("LEFT", searchLabel, "RIGHT", 12, 0)

    local clear = LV.Widgets:Button(parent, "Clear", 58, 24, function()
        self[stateKey] = ""
        self.historyOffset = 0
        search:SetText("")
        search:ClearFocus()
        self:Refresh()
    end)
    clear:SetPoint("LEFT", search, "RIGHT", 8, 0)

    return searchText
end

function LV.UI:FilteredHistoryRows(guildKey, sourceFilter)
    local record = LV.Store:GuildRecord(guildKey)
    local query = LV.Util:Trim(self.historySearch or ""):lower()
    local rows = {}
    local total = 0
    sourceFilter = sourceFilter == "bonus" and "bonus" or "regular"

    for index = #record.l, 1, -1 do
        local row = record.l[index]
        if type(row) == "table" then
            local excluded = LV.Loot and LV.Loot.IsLootItemExcluded and LV.Loot:IsLootItemExcluded(guildKey, row)
            local warbound = LV.Loot and LV.Loot.IsWarboundRow and LV.Loot:IsWarboundRow(guildKey, row)
            local sourceMatches = (row.src == "bonus") == (sourceFilter == "bonus")
            local inSeason = LV.Seasons:EventMatchesFilter(guildKey, record, row, self:SelectedSeasonFilter())
            local inTeam = self:EventMatchesRaidTag(record, row, self.historyTeamID)
            local inDifficulty = self:EventMatchesDifficultyFilter(guildKey, record, row)
            if inSeason and inTeam and inDifficulty and sourceMatches and not excluded and not warbound then
                total = total + 1
                if query == "" or self:LootSearchText(guildKey, row):find(query, 1, true) then
                    rows[#rows + 1] = row
                end
            end
        end
    end

    return rows, total
end

function LV.UI:ScrollHistoryRows(delta)
    if self.currentTab ~= "history" then
        return
    end

    local total = tonumber(self.historyRowsCount) or 0
    if total <= HISTORY_PAGE_SIZE then
        return
    end

    local step = IsShiftKeyDown and IsShiftKeyDown() and HISTORY_PAGE_SIZE or 3
    local maxOffset = math.max(0, total - HISTORY_PAGE_SIZE)
    local current = tonumber(self.historyOffset) or 0
    local nextOffset = current
    if tonumber(delta) and delta < 0 then
        nextOffset = math.min(maxOffset, current + step)
    else
        nextOffset = math.max(0, current - step)
    end

    if nextOffset ~= current then
        self.historyOffset = nextOffset
        self:Refresh()
    end
end

function LV.UI:AttachHistoryScroll(frame)
    if not frame or not frame.EnableMouseWheel then
        return frame
    end

    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta)
        LV.UI:ScrollHistoryRows(delta)
    end)
    return frame
end

function LV.UI:CreateHistoryNameButton(parent, guildKey, nameID, x, y, width, nativeScroll, tooltipText)
    local fullName = LV.Store:DictionaryValue(guildKey, "n", nameID)
    local button = CreateFrame("Button", nil, parent)
    button:SetPoint("TOPLEFT", x, y + 1)
    button:SetSize(width, 18)
    button.text = LV.Widgets:Text(button, LV.Util:ShortName(fullName))
    button.text:SetPoint("LEFT", 0, 0)
    button.text:SetWidth(width)
    button.text:SetWordWrap(false)
    self:SetNameClassColor(button.text, guildKey, nameID)
    button:SetScript("OnEnter", function()
        button.text:SetTextColor(unpack(LV.Widgets.colors.yellow))
        if tooltipText and tooltipText ~= "" then
            GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltipText)
            GameTooltip:Show()
        end
    end)
    button:SetScript("OnLeave", function()
        self:SetNameClassColor(button.text, guildKey, nameID)
        if tooltipText and tooltipText ~= "" then
            GameTooltip:Hide()
        end
    end)
    button:SetScript("OnClick", function()
        self:ShowPlayerDetailForName(guildKey, nameID)
    end)
    if not nativeScroll then
        self:AttachHistoryScroll(button)
    end
    return button
end

function LV.UI:ConfirmLootExclusion(guildKey, row)
    if not LV.Loot or not LV.Loot.ExcludeLootItem then
        return
    end
    local itemName = self:LootItemDisplay(guildKey, row)
    if self.lootExclusionPromptAccepted then
        LV.Loot:ExcludeLootItem(guildKey, row, itemName)
        return
    end
    self:ShowConfirmationDialog({
        title = "Exclude " .. itemName .. "?",
        message = "All recorded copies will be removed and future copies will be ignored. You will not be prompted again for exclusions until the PopLoot window is closed or the UI is reloaded.",
        acceptText = "Exclude Item",
        onAccept = function()
            if LV.Loot:ExcludeLootItem(guildKey, row, itemName) then
                self.lootExclusionPromptAccepted = true
            end
        end,
    })
end

function LV.UI:RaidLootRecipientValues(guildKey, row)
    local record = LV.Store:GuildRecord(guildKey)
    local raid = record and record.r and row and row.sid and record.r[row.sid]
    local currentOwner = self:RaidFinalLootOwner(record, row)
    local ids = {}
    local function addID(value)
        value = tonumber(value)
        if value and value ~= tonumber(currentOwner) and LV.Store:DictionaryValue(guildKey, "n", value) ~= "" then
            ids[value] = true
        end
    end
    local function addCollection(collection, isList)
        if isList then
            for _, value in ipairs(collection or {}) do
                addID(value)
            end
        else
            for key in pairs(collection or {}) do
                addID(key)
            end
        end
    end

    if type(raid) == "table" then
        addCollection(raid.p, false)
        addCollection(raid.b, false)
        addCollection(raid.late, false)
        addCollection(raid.out, false)
        addCollection(raid.noshow, false)
        for _, kill in ipairs(raid.kills or {}) do
            if type(kill) == "table" then
                addCollection(kill.p, true)
                addCollection(kill.bench, true)
                addCollection(kill.late, true)
                addCollection(kill.out, true)
                addCollection(kill.noshow, true)
            end
        end
        for _, loot in ipairs(record.l or {}) do
            if type(loot) == "table" and tostring(loot.sid or "") == tostring(row.sid or "") then
                addID(loot.p)
                addID(self:RaidFinalLootOwner(record, loot))
            end
        end
    end

    local guildBankID = LV.Store:GuildBankNameID(guildKey)
    if guildBankID then
        ids[guildBankID] = nil
    end

    local entries = {}
    local shortCounts = {}
    for id in pairs(ids) do
        local fullName = LV.Store:DictionaryValue(guildKey, "n", id)
        local shortName = LV.Util:ShortName(fullName)
        entries[#entries + 1] = { value = id, fullName = fullName, shortName = shortName }
        shortCounts[shortName] = (shortCounts[shortName] or 0) + 1
    end
    table.sort(entries, function(a, b)
        return a.shortName:lower() < b.shortName:lower()
    end)
    local values = {}
    for _, entry in ipairs(entries) do
        values[#values + 1] = {
            value = entry.value,
            label = shortCounts[entry.shortName] > 1 and entry.fullName or entry.shortName,
        }
    end
    if guildBankID and tonumber(guildBankID) ~= tonumber(currentOwner) then
        local guildBank = { value = guildBankID, label = "Guild Bank" }
        if row and row.boe then
            table.insert(values, 1, guildBank)
        else
            values[#values + 1] = guildBank
        end
    end
    return values
end

function LV.UI:ShowLootItemActions(guildKey, row)
    if self.lootItemActionModal then
        self.lootItemActionModal:Hide()
    end
    local layer = CreateFrame("Frame", nil, self.frame, "BackdropTemplate")
    layer:SetAllPoints(self.frame)
    layer:SetFrameStrata("FULLSCREEN_DIALOG")
    layer:SetFrameLevel(self.frame:GetFrameLevel() + 450)
    layer:SetToplevel(true)
    layer:EnableMouse(true)
    LV.Widgets:ApplyBackdrop(layer, LV.Widgets.colors.overlay, LV.Widgets.colors.transparent)

    local modal = CreateFrame("Frame", nil, layer, "BackdropTemplate")
    modal:SetSize(650, 250)
    modal:SetPoint("CENTER")
    modal:SetFrameLevel(layer:GetFrameLevel() + 1)
    modal:EnableMouse(true)
    LV.Widgets:ApplyBackdrop(modal, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.borderStrong)
    local title = LV.Widgets:Text(modal, "Loot Options", "large")
    title:SetPoint("TOPLEFT", 20, -18)
    local close = LV.Widgets:Button(modal, "x", 28, 28, function() layer:Hide() end, "ghost")
    close:SetPoint("TOPRIGHT", -14, -14)
    local itemName = self:LootItemDisplay(guildKey, row)
    local item = LV.Widgets:Text(modal, itemName)
    item:SetPoint("TOPLEFT", 20, -50)
    item:SetWidth(590)
    item:SetWordWrap(false)
    item:SetTextColor(unpack(LV.Widgets.colors.textSecondary))

    local cellWidth, cellHeight = 299, 58
    local function cell(x, y)
        local frame = CreateFrame("Frame", nil, modal, "BackdropTemplate")
        frame:SetPoint("TOPLEFT", x, y)
        frame:SetSize(cellWidth, cellHeight)
        LV.Widgets:ApplyBackdrop(frame, LV.Widgets.colors.surface, LV.Widgets.colors.transparent)
        return frame
    end
    local tradeCell = cell(20, -82)
    local recipientCell = cell(331, -82)
    local excludeCell = cell(20, -152)
    cell(331, -152)

    local isBonusLoot = row and row.src == "bonus"
    local recipientValues = self:RaidLootRecipientValues(guildKey, row)
    local selectedRecipient = recipientValues[1] and recipientValues[1].value or nil
    local recipientDropdownValues = recipientValues
    if #recipientDropdownValues == 0 then
        recipientDropdownValues = { { value = "none", label = "No other raid members" } }
        selectedRecipient = "none"
    end
    if isBonusLoot then
        local personal = LV.Widgets:Text(tradeCell, "Personal bonus loot")
        personal:SetPoint("CENTER")
        personal:SetTextColor(unpack(LV.Widgets.colors.muted))
        local noTrade = LV.Widgets:Text(recipientCell, "Cannot be traded")
        noTrade:SetPoint("CENTER")
        noTrade:SetTextColor(unpack(LV.Widgets.colors.muted))
    else
        local recipient = LV.Widgets:Dropdown(recipientCell, recipientDropdownValues, function()
            return selectedRecipient
        end, function(value)
            selectedRecipient = value
        end, 255, 10)
        recipient:SetPoint("CENTER")

        local trade = LV.Widgets:Button(tradeCell, "Trade Item", 255, 30, function()
            if selectedRecipient == "none" or not selectedRecipient then
                LV:Print("No other raid member is available for this trade.")
                return
            end
            if LV.Trade and LV.Trade.RecordManualTrade
                and LV.Trade:RecordManualTrade(guildKey, row, selectedRecipient) then
                layer:Hide()
            end
        end, "success")
        trade:SetPoint("CENTER")
        LV.Widgets:SetTooltip(trade, "Record this item as traded to the selected raid member.")
    end

    local exclude = LV.Widgets:Button(excludeCell, "Exclude Loot", 255, 30, function()
        layer:Hide()
        self:ConfirmLootExclusion(guildKey, row)
    end, "danger")
    exclude:SetPoint("CENTER")
    LV.Widgets:SetTooltip(exclude, "Exclude this item from history and future rebuilds.")

    self.lootItemActionModal = layer
    layer:Show()
    layer:Raise()
end

function LV.UI:CreateHistoryLootOptionsButton(parent, guildKey, row, x, y, width)
    local button = LV.Widgets:IconButton(parent, "gear", width or 28, 18, function()
        self:ShowLootItemActions(guildKey, row)
    end)
    button:SetPoint("TOPLEFT", x, y + 1)
    LV.Widgets:SetTooltip(button, row and row.src == "bonus"
        and "View or exclude this personal bonus loot."
        or "Trade or exclude this loot item.")
    self:AttachHistoryScroll(button)
    return button
end

function LV.UI:AddLootBreakdownTooltip(guildKey, row, includeHeader)
    if type(row) ~= "table" or type(row.rb) ~= "table" or #row.rb == 0 then
        return
    end

    if includeHeader ~= false then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("PopLoot Rolls", unpack(LV.Widgets.colors.yellow))
    end

    local function entryName(entry)
        return LV.Util:ShortName(LV.Store:DictionaryValue(guildKey, "n", entry.p))
    end

    local function sortEntries(entries)
        table.sort(entries, function(a, b)
            local aWinner = a.w and 1 or 0
            local bWinner = b.w and 1 or 0
            if aWinner ~= bWinner then
                return aWinner > bWinner
            end
            local aRoll = tonumber(a.raw) or -1
            local bRoll = tonumber(b.raw) or -1
            if aRoll ~= bRoll then
                return aRoll > bRoll
            end
            return entryName(a):lower() < entryName(b):lower()
        end)
    end

    local function addEntry(entry, includeMethod)
        local name = entryName(entry)
        local method = includeMethod and self:LootMethodLabel(entry.r) or ""
        local raw = tostring(entry.raw or "")
        local detail = method
        if raw ~= "" then
            detail = detail ~= "" and (detail .. " - " .. raw) or raw
        end
        if entry.w then
            detail = raw ~= "" and ("Winner - " .. raw) or "Winner"
            if includeMethod and method ~= "" then
                detail = "Winner - " .. method .. (raw ~= "" and (" " .. raw) or "")
            end
        end
        local color = self:ClassColorForName(guildKey, entry.p)
        GameTooltip:AddDoubleLine(name, detail, color[1], color[2], color[3], 0.72, 0.74, 0.80)
    end

    local winnerRoll = self:LootWinnerRoll(row) or row.r
    local winnerGroup = self:LootRollGroup(winnerRoll)
    if not winnerGroup then
        local entries = {}
        for _, entry in ipairs(row.rb) do
            if type(entry) == "table" and entry.p then
                entries[#entries + 1] = entry
            end
        end
        sortEntries(entries)
        for _, entry in ipairs(entries) do
            addEntry(entry, true)
        end
        return
    end

    local groups = { need = {}, greed = {}, transmog = {}, unknown = {} }
    for _, entry in ipairs(row.rb) do
        if type(entry) == "table" and entry.p then
            local method = tostring(entry.r or ""):lower()
            local group = self:LootRollGroup(method)
            if group then
                groups[group][#groups[group] + 1] = entry
            elseif entry.w and method ~= "pass" and method ~= "noroll" then
                -- Older roll breakdowns can identify the winner without storing
                -- their per-player method. The loot row still preserves the
                -- winning method, so it is safe to apply that method to the
                -- explicitly flagged winner only.
                groups[winnerGroup][#groups[winnerGroup] + 1] = entry
            elseif method ~= "pass" and method ~= "noroll" then
                groups.unknown[#groups.unknown + 1] = entry
            end
        end
    end

    local displayedGroup = false
    for _, group in ipairs(lootRollGroupOrder) do
        local entries = groups[group]
        if #entries > 0 then
            if displayedGroup then
                GameTooltip:AddLine(" ")
            end
            displayedGroup = true
            sortEntries(entries)
            local visual = lootRollVisuals[group]
            GameTooltip:AddLine("|A:" .. visual.atlas .. ":16:16|a " .. visual.label,
                unpack(LV.Widgets.colors.yellow))
            for _, entry in ipairs(entries) do
                addEntry(entry, false)
            end
        end
    end

    if #groups.unknown > 0 then
        if displayedGroup then
            GameTooltip:AddLine(" ")
        end
        sortEntries(groups.unknown)
        GameTooltip:AddLine("|T" .. unknownLootRollTexture .. ":16:16|t Unclassified",
            unpack(LV.Widgets.colors.yellow))
        for _, entry in ipairs(groups.unknown) do
            addEntry(entry, false)
        end
    end
end

-- Item names the game has not loaded yet show as "Item 12345". Remember those
-- buttons and fill them in when the game sends the item.
function LV.UI:UpdateItemWhenLoaded(button, width, itemID, getDisplay)
    itemID = tonumber(itemID) or 0
    local getter = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if itemID <= 0 or type(getter) ~= "function" then
        return
    end
    local ok, loadedName = pcall(getter, itemID)
    if ok and loadedName then
        return
    end
    self.pendingItemButtons = self.pendingItemButtons or {}
    local pending = self.pendingItemButtons[itemID] or {}
    self.pendingItemButtons[itemID] = pending
    for other in pairs(pending) do
        if not other:IsVisible() then
            pending[other] = nil
        end
    end
    pending[button] = function()
        local itemName, qualityColor, itemIcon = getDisplay()
        if itemIcon and not button.icon then
            button.icon = button:CreateTexture(nil, "ARTWORK")
            button.icon:SetPoint("LEFT")
            button.icon:SetSize(16, 16)
        end
        if itemIcon then
            button.icon:SetTexture(itemIcon)
            button.text:ClearAllPoints()
            button.text:SetPoint("LEFT", 20, 0)
            button.text:SetWidth(math.max(20, width - 20))
        end
        button.text:SetText(itemName)
        if qualityColor then
            button.text:SetTextColor(qualityColor.r, qualityColor.g, qualityColor.b, 1)
        end
    end
end

function LV.UI:ItemLoaded(itemID)
    local pending = self.pendingItemButtons and self.pendingItemButtons[tonumber(itemID) or 0]
    if not pending then
        return
    end
    self.pendingItemButtons[tonumber(itemID)] = nil
    for button, update in pairs(pending) do
        if button:IsVisible() then
            update()
        end
    end
end

function LV.UI:CreateHistoryItemButton(parent, guildKey, row, x, y, width, nativeScroll)
    local itemName, itemLink, qualityColor, itemIcon = self:LootItemDisplay(guildKey, row)
    local button = CreateFrame("Button", nil, parent)
    button:SetPoint("TOPLEFT", x, y + 1)
    button:SetSize(width, 18)

    if itemIcon then
        button.icon = button:CreateTexture(nil, "ARTWORK")
        button.icon:SetPoint("LEFT", 0, 0)
        button.icon:SetSize(16, 16)
        button.icon:SetTexture(itemIcon)
    end

    button.text = LV.Widgets:Text(button, itemName)
    button.text:SetPoint("LEFT", itemIcon and 20 or 0, 0)
    button.text:SetWidth(itemIcon and math.max(20, width - 20) or width)
    button.text:SetWordWrap(false)
    if qualityColor then
        button.text:SetTextColor(qualityColor.r, qualityColor.g, qualityColor.b, 1)
    end
    self:UpdateItemWhenLoaded(button, width, tonumber(row and row.itemID), function()
        itemName, itemLink, qualityColor, itemIcon = self:LootItemDisplay(guildKey, row)
        return itemName, qualityColor, itemIcon
    end)
    button:SetScript("OnEnter", function()
        if itemLink or self:LootBreakdownCount(row) > 0 then
            GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
            if itemLink then
                GameTooltip:SetHyperlink(itemLink)
            else
                GameTooltip:SetText(itemName)
            end
            self:AddLootBreakdownTooltip(guildKey, row)
            GameTooltip:Show()
        end
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function()
        if itemLink and IsModifiedClick and IsModifiedClick("CHATLINK") and ChatEdit_InsertLink then
            ChatEdit_InsertLink(itemLink)
        end
    end)
    if not nativeScroll then
        self:AttachHistoryScroll(button)
    end
    return button
end

function LV.UI:ShowSyncComparison(session)
    if not session or type(session.comparison) ~= "table" then
        return
    end
    self:Ensure()
    self.frame:Show()
    self.currentTab = "sync"
    self:Refresh()
    if self.syncComparisonModal then
        self.syncComparisonModal:Hide()
    end

    local layer = CreateFrame("Frame", nil, self.frame, "BackdropTemplate")
    layer:SetAllPoints(self.frame)
    layer:SetFrameStrata("FULLSCREEN_DIALOG")
    layer:SetFrameLevel(self.frame:GetFrameLevel() + 460)
    layer:SetToplevel(true)
    layer:EnableMouse(true)
    LV.Widgets:ApplyBackdrop(layer, LV.Widgets.colors.overlay, LV.Widgets.colors.transparent)

    local modal = CreateFrame("Frame", nil, layer, "BackdropTemplate")
    modal:SetSize(930, 590)
    modal:SetPoint("CENTER")
    modal:SetFrameLevel(layer:GetFrameLevel() + 1)
    modal:EnableMouse(true)
    LV.Widgets:ApplyBackdrop(modal, LV.Widgets.colors.canvasAlt, LV.Widgets.colors.borderStrong)

    local targetName = LV.DataSync:GenericTarget(session)
    local comparison = session.comparison
    local title = LV.Widgets:Text(modal, "Raid Sync Comparison", "large")
    title:SetPoint("TOPLEFT", 20, -18)
    local close = LV.Widgets:Button(modal, "x", 28, 28, function() layer:Hide() end, "ghost")
    close:SetPoint("TOPRIGHT", -14, -14)
    local summary = LV.Widgets:Text(modal, string.format(
        "%d available or newer from %s  |  %d of yours missing or newer remotely",
        #(comparison.missingLocal or {}), tostring(targetName or "remote"),
        #(comparison.missingRemote or {})))
    summary:SetPoint("TOPLEFT", 20, -50)
    summary:SetTextColor(unpack(LV.Widgets.colors.textSecondary))

    local selectedRows = {}
    local function listPanel(x, heading)
        local panel = CreateFrame("Frame", nil, modal, "BackdropTemplate")
        panel:SetPoint("TOPLEFT", x, -118)
        panel:SetSize(435, 404)
        LV.Widgets:ApplyBackdrop(panel, LV.Widgets.colors.canvas, LV.Widgets.colors.border)
        local headingText = LV.Widgets:Text(panel, heading)
        headingText:SetPoint("TOPLEFT", 12, -12)
        headingText:SetTextColor(unpack(LV.Widgets.colors.navigation))
        local dateHeader = LV.Widgets:Text(panel, "DATE")
        dateHeader:SetPoint("TOPLEFT", 58, -38)
        dateHeader:SetTextColor(unpack(LV.Widgets.colors.muted))
        local tagHeader = LV.Widgets:Text(panel, "RAID TAG")
        tagHeader:SetPoint("TOPLEFT", 160, -38)
        tagHeader:SetTextColor(unpack(LV.Widgets.colors.muted))
        local killsHeader = LV.Widgets:Text(panel, "KILLS")
        killsHeader:SetPoint("TOPLEFT", 304, -38)
        killsHeader:SetTextColor(unpack(LV.Widgets.colors.muted))
        local lootHeader = LV.Widgets:Text(panel, "LOOT")
        lootHeader:SetPoint("TOPLEFT", 350, -38)
        lootHeader:SetTextColor(unpack(LV.Widgets.colors.muted))
        local peopleHeader = LV.Widgets:Text(panel, "PPL")
        peopleHeader:SetPoint("TOPLEFT", 396, -38)
        peopleHeader:SetTextColor(unpack(LV.Widgets.colors.muted))
        local scroll, content = LV.Widgets:ScrollFrame(panel)
        scroll:SetPoint("TOPLEFT", 8, -60)
        scroll:SetPoint("BOTTOMRIGHT", -8, 8)
        return panel, scroll, content
    end

    local _, _, leftContent = listPanel(20, "AVAILABLE FROM " .. tostring(targetName or "REMOTE"):upper())
    local _, _, rightContent = listPanel(475, "YOUR RAIDS MISSING REMOTELY")

    local function raidRow(content, entry, index, selectable)
        local row = CreateFrame("Frame", nil, content, "BackdropTemplate")
        row:SetPoint("TOPLEFT", 0, -((index - 1) * 36))
        row:SetPoint("TOPRIGHT", 0, -((index - 1) * 36))
        row:SetHeight(34)
        LV.Widgets:ApplyBackdrop(row,
            index % 2 == 0 and LV.Widgets.colors.surface or LV.Widgets.colors.canvasAlt,
            LV.Widgets.colors.transparent)
        if selectable then
            row.check = LV.Widgets:Check(row, "")
            row.check:SetPoint("LEFT", 4, 0)
            row.raidID = entry.id
            selectedRows[#selectedRows + 1] = row
        end
        local dateText = LV.Widgets:Text(row, date("%m/%d/%y", tonumber(entry.st) or 0))
        dateText:SetPoint("LEFT", 50, 0)
        local tagText = LV.Widgets:Text(row, tostring(entry.teamName or entry.team or "Main"))
        tagText:SetPoint("LEFT", 152, 0)
        tagText:SetWidth(136)
        tagText:SetWordWrap(false)
        local killsText = LV.Widgets:Text(row, tostring(entry.kills or 0))
        killsText:SetPoint("LEFT", 300, 0)
        local lootText = LV.Widgets:Text(row, tostring(entry.loot or 0))
        lootText:SetPoint("LEFT", 348, 0)
        local peopleText = LV.Widgets:Text(row, tostring(entry.people or 0))
        peopleText:SetPoint("LEFT", 396, 0)
        return row
    end

    local leftRows = comparison.missingLocal or {}
    if #leftRows == 0 then
        local empty = LV.Widgets:Text(leftContent, "No missing raids available from this player.")
        empty:SetPoint("TOPLEFT", 12, -12)
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
    else
        for index, entry in ipairs(leftRows) do
            raidRow(leftContent, entry, index, true)
        end
    end
    leftContent:SetHeight(math.max(330, math.max(1, #leftRows) * 36))

    local rightRows = comparison.missingRemote or {}
    if #rightRows == 0 then
        local empty = LV.Widgets:Text(rightContent, "They already have all of your listed raids.")
        empty:SetPoint("TOPLEFT", 12, -12)
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
    else
        for index, entry in ipairs(rightRows) do
            raidRow(rightContent, entry, index, false)
        end
    end
    rightContent:SetHeight(math.max(330, math.max(1, #rightRows) * 36))

    local selectAll = LV.Widgets:Button(modal, "Select All", 92, 28, function()
        for _, row in ipairs(selectedRows) do
            row.check:SetChecked(true)
        end
    end)
    selectAll:SetPoint("TOPLEFT", 20, -82)
    local selectNone = LV.Widgets:Button(modal, "Select None", 92, 28, function()
        for _, row in ipairs(selectedRows) do
            row.check:SetChecked(false)
        end
    end)
    selectNone:SetPoint("LEFT", selectAll, "RIGHT", 8, 0)
    local rosterStatus = LV.Widgets:Text(modal, LV.DataSync:RosterStatusText(session), "small")
    rosterStatus:SetPoint("TOPLEFT", 235, -78)
    rosterStatus:SetWidth(675)
    rosterStatus:SetHeight(38)
    rosterStatus:SetWordWrap(true)
    rosterStatus:SetTextColor(unpack(LV.Widgets.colors.textSecondary))
    local status = LV.Widgets:Text(modal, session.status or "Select the raids you want to import.")
    status:SetPoint("TOPLEFT", 20, -530)
    status:SetWidth(740)
    status:SetWordWrap(false)
    status:SetTextColor(unpack(LV.Widgets.colors.textSecondary))
    local current, total = LV.DataSync:ProgressForSession(session)
    local progress = self:DrawProgressBar(modal, current, total, 20, -554, 740)
    local sync
    sync = LV.Widgets:Button(modal, "Sync Selected", 128, 30, function()
        local selected = {}
        for _, row in ipairs(selectedRows) do
            if row.check:GetChecked() then
                selected[row.raidID] = true
            end
        end
        local ok, result = LV.DataSync:RequestSelected(session, selected)
        if ok then
            status:SetText("Requesting " .. tostring(result) .. " selected raid(s)...")
            sync:SetEnabled(false)
        else
            status:SetText(tostring(result or "Unable to request selected raids."))
        end
    end, "primary")
    sync:SetPoint("BOTTOMRIGHT", -20, 16)
    sync:SetEnabled(#leftRows > 0)

    layer.session = session
    layer.modal = modal
    modal.status = status
    modal.rosterStatus = rosterStatus
    modal.progress = progress
    modal.syncButton = sync
    modal.selectableCount = #leftRows
    self.syncComparisonModal = layer
    layer:Show()
    layer:Raise()
    self:RefreshSyncComparisonProgress()
end

function LV.UI:RefreshSyncComparisonProgress()
    local layer = self.syncComparisonModal
    local modal = layer and layer.modal
    local session = layer and layer.session
    if not layer or not layer:IsShown() or not modal or not session then
        return
    end
    local current, total, status = LV.DataSync:ProgressForSession(session)
    modal.status:SetText(status ~= "" and status or "Select the raids you want to import.")
    if modal.rosterStatus then
        modal.rosterStatus:SetText(LV.DataSync:RosterStatusText(session))
    end
    self:UpdateProgressBar(modal.progress, current, total)
    local busy = session.genericCurrent ~= nil or session.genericReceiving ~= nil
        or session.requestPending == true
    modal.syncButton:SetEnabled((modal.selectableCount or 0) > 0 and not busy)
end

function LV.UI:RenderDataSync()
    local guildInfo = self:CurrentGuildOrMessage()
    if not guildInfo then
        return
    end

    self:SetPageHeader("Data Sync", pageDefinitions.sync.hint, guildInfo)

    local panel = LV.Widgets:Section(self.content, "Selective Guild Sync", 224)
    panel:SetPoint("TOPLEFT", 22, -102)
    panel:SetPoint("RIGHT", -22, 0)

    local targetLabel = LV.Widgets:Label(panel, "Player")
    targetLabel:SetPoint("TOPLEFT", 24, -52)

    local target = LV.Widgets:EditBox(panel, 208, 26, function(value)
        self.syncTarget = value
    end)
    target:SetText(self.syncTarget or "")
    target:SetPoint("LEFT", targetLabel, "RIGHT", 16, 0)

    local send = LV.Widgets:Button(panel, "Compare Raids", 110, 26, function()
        self.syncTarget = target:GetText()
        LV.DataSync:StartSync(self.syncTarget)
    end, "primary")
    send:SetPoint("LEFT", target, "RIGHT", 12, 0)

    local hint = LV.Widgets:Text(panel, "Automatically syncs roster assignments, main/alt links, and known guild ranks from authorized publishers. Compare the last two months of raids and choose which raid details to import.")
    hint:SetTextColor(unpack(LV.Widgets.colors.muted))
    hint:SetPoint("TOPLEFT", 24, -88)
    hint:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -24, -88)
    hint:SetHeight(34)
    hint:SetJustifyH("LEFT")
    hint:SetWordWrap(true)

    local current, total, status = LV.DataSync:Progress()
    local statusText = LV.Widgets:Text(panel, status)
    statusText:SetPoint("TOPLEFT", 24, -132)
    statusText:SetWidth(620)
    statusText:SetWordWrap(false)

    self:DrawProgressBar(panel, current, total, 24, -162, 620)

    local inbound = LV.DataSync.inbound
    local outbound = LV.DataSync.outbound
    local detail = LV.Widgets:Section(self.content, "Sync Activity", 164)
    detail:SetPoint("TOPLEFT", panel, "BOTTOMLEFT", 0, -18)
    detail:SetPoint("RIGHT", -22, 0)

    local y = -48
    if outbound then
        local text = LV.Widgets:Text(detail, "Sync with " .. tostring(outbound.target or "") .. " - " .. tostring(outbound.state or ""))
        text:SetPoint("TOPLEFT", 24, y)
        y = y - 28
        local countText = outbound.counts and LV.DataSync:FormatCounts(outbound.counts)
            or tostring(outbound.manifestCount or 0) .. " raid summaries available"
        local counts = LV.Widgets:Text(detail, countText)
        counts:SetTextColor(unpack(LV.Widgets.colors.muted))
        counts:SetPoint("TOPLEFT", 24, y)
        y = y - 28
        if outbound.returnImported then
            local imported = LV.Widgets:Text(detail, "Received " .. LV.DataSync:FormatCounts(outbound.returnImported))
            imported:SetTextColor(unpack(LV.Widgets.colors.muted))
            imported:SetPoint("TOPLEFT", 24, y)
            y = y - 28
        end
    end
    if inbound then
        local text = LV.Widgets:Text(detail, "Sync with " .. tostring(inbound.sender or "") .. " - " .. tostring(inbound.state or ""))
        text:SetPoint("TOPLEFT", 24, y)
        y = y - 28
        if inbound.imported then
            local imported = LV.Widgets:Text(detail, "Imported " .. LV.DataSync:FormatCounts(inbound.imported))
            imported:SetTextColor(unpack(LV.Widgets.colors.muted))
            imported:SetPoint("TOPLEFT", 24, y)
            y = y - 28
        end
    end
    if not inbound and not outbound then
        local empty = LV.Widgets:Text(detail, "No active sync.")
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
        empty:SetPoint("TOPLEFT", 24, y)
    end
end

StaticPopupDialogs[LV.Constants.MAIN_PROMPT] = {
    text = "Set main for %s",
    button1 = ACCEPT,
    button2 = CANCEL,
    hasEditBox = true,
    whileDead = true,
    hideOnEscape = true,
    OnShow = function(self, data)
        data = data or self.data
        local editBox = popupEditBox(self)
        if editBox then
            editBox:SetText(data and LV.Util:ShortName(data.main or "") or "")
            editBox:SetFocus()
        end
    end,
    OnAccept = function(self, data)
        data = data or self.data
        if data and data.guildKey and data.name then
            local editBox = popupEditBox(self)
            LV.Guild:SetRosterOverride(data.guildKey, data.name, "alt", editBox and editBox:GetText() or "")
            LV.UI:Refresh()
        end
    end,
}

function LV.UI:RenderLootHistoryFilters(tagValues)
    local bar = self:CreateToolbar(-124, 46)
    local label = self:ToolbarLabel(bar, "Difficulty")
    label:SetPoint("LEFT", 24, 0)
    local selected = self:SelectedRaidDifficulties()
    local chips = {}
    for _, definition in ipairs(raidDifficultyThresholds) do
        local value = definition.value
        local chip = LV.Widgets:Chip(bar, definition.label, function()
            if self:ToggleRaidDifficulty(value) then
                self.historyOffset = 0
                self:Refresh()
            end
        end, difficultyChipColors[definition.bucket], LV.Widgets.colors.rowOdd)
        chip:SetSelected(selected[value] == true)
        LV.Widgets:SetTooltip(chip, "Show or hide " .. definition.label .. " loot. One difficulty always stays selected.")
        chips[#chips + 1] = chip
    end
    local lastChip = LV.Widgets:ChipRow(bar, chips, "LEFT", label, "RIGHT", 10, 0)
    local separator = self:ToolbarSeparator(bar)
    separator:SetPoint("LEFT", lastChip, "RIGHT", 16, 0)
    local tagLabel = self:ToolbarLabel(bar, "Raid tag")
    tagLabel:SetPoint("LEFT", separator, "RIGHT", 16, 0)
    local raidTag = LV.Widgets:Dropdown(bar, tagValues, function()
        return self.historyTeamID
    end, function(value)
        self.historyTeamID = value
        self.historyOffset = 0
        self:Refresh()
    end, 170)
    raidTag:SetPoint("LEFT", tagLabel, "RIGHT", 10, 0)
    return bar
end

function LV.UI:RenderHistory()
    if self:IsDungeonContext() then
        self:RenderDungeonHistory()
        return
    end
    local guildInfo = self:CurrentGuildOrMessage()
    if not guildInfo then
        return
    end

    local record = LV.Store:GuildRecord(guildInfo.key)
    local cfg = LV.Store:GetConfig(guildInfo.key)
    self.historySeason = self:SelectedSeasonFilter()
    self.historyView = self.historyView or "recent"
    self.tierSeason = self.historySeason
    self.tierType = self.tierType or "all"
    self:SelectedRaidDifficulties()
    local tagValues = self:RaidTagValues(cfg)
    self.historyTeamID = self.historyTeamID or "all"
    if not self:IsValidRaidTag(tagValues, self.historyTeamID) then
        self.historyTeamID = "all"
    end
    self:SetPageHeader("Loot History", pageDefinitions.history.hint, guildInfo)

    local tabHost = self:Track(CreateFrame("Frame", nil, self.content))
    tabHost:SetPoint("TOPLEFT", 22, -84)
    tabHost:SetPoint("TOPRIGHT", -22, -84)
    tabHost:SetHeight(38)
    local tabs = {
        { key = "recent", label = "Recent" },
        { key = "bonus", label = "Bonus Rolls" },
        { key = "distribution", label = "Distribution" },
        { key = "trades", label = "Trades" },
        { key = "exclusions", label = "Exclusions" },
    }
    if self.historySeason ~= "all" then
        table.insert(tabs, 4, { key = "tier", label = "Tier" })
    elseif self.historyView == "tier" then
        self.historyView = "recent"
    end
    local previous = nil
    for _, definition in ipairs(tabs) do
        local viewKey = definition.key
        local button = LV.Widgets:Tab(tabHost, definition.label, 112, 38, function()
            self.historyView = viewKey
            self.historyOffset = 0
            self:Refresh()
        end)
        if previous then
            button:SetPoint("LEFT", previous, "RIGHT", 4, 0)
        else
            button:SetPoint("LEFT")
        end
        LV.Widgets:SetButtonActive(button, self.historyView == viewKey)
        previous = button
    end

    local hasLootFilters = self.historyView ~= "exclusions"
    if hasLootFilters then
        self:RenderLootHistoryFilters(tagValues)
    end
    local contentTop = hasLootFilters and -182 or -132

    if self.historyView == "tier" then
        if LV.Loot and LV.Loot.ScheduleLootHistoryScan then
            LV.Loot:ScheduleLootHistoryScan()
        end
        local tierSeasonID = LV.Seasons:ResolveFilter(self.tierSeason)
        local tier = LV.Widgets:Section(self.content, LV.Seasons:Label(tierSeasonID) .. " Tier Tokens", 440)
        tier:SetPoint("TOPLEFT", 22, contentTop)
        tier:SetPoint("BOTTOMRIGHT", -22, 22)
        local typeValues = LV.Tier:TypeValues(tierSeasonID)
        if #typeValues > 0 then
            if not containsValue(typeValues, self.tierType) then
                self.tierType = "all"
            end
            local tierType = LV.Widgets:Dropdown(tier.header, typeValues, function()
                return self.tierType
            end, function(value)
                self.tierType = value
                self:Refresh()
            end, 190)
            tierType:SetPoint("RIGHT", -12, 0)
        end
        self:RenderTierHistory(tier, guildInfo.key, self.tierSeason, self.tierType)
        return
    elseif self.historyView == "distribution" then
        local distribution = LV.Widgets:Section(self.content, "Loot by Final Owner", 440)
        distribution:SetPoint("TOPLEFT", 22, contentTop)
        distribution:SetPoint("BOTTOMRIGHT", -22, 22)
        self:RenderRaidLootDistribution(distribution, guildInfo.key)
        return
    elseif self.historyView == "trades" then
        local trades = LV.Widgets:Section(self.content, "Trades", 440)
        trades:SetPoint("TOPLEFT", 22, contentTop)
        trades:SetPoint("BOTTOMRIGHT", -22, 22)
        self:RenderTradeRows(trades, guildInfo.key)
        return
    elseif self.historyView == "exclusions" then
        local excludedItems = LV.Loot and LV.Loot.ExcludedLootItems and LV.Loot:ExcludedLootItems(guildInfo.key) or {}
        local exclusions = LV.Widgets:Section(self.content, "Excluded Items", 440)
        exclusions:SetPoint("TOPLEFT", 22, -132)
        exclusions:SetPoint("BOTTOMRIGHT", -22, 22)
        self:RenderExcludedLootItems(exclusions, guildInfo.key, excludedItems)
        return
    end

    if self.historyView == "recent" and LV.Loot and LV.Loot.ScheduleLootHistoryScan then
        LV.Loot:ScheduleLootHistoryScan()
    end
    local sourceFilter = self.historyView == "bonus" and "bonus" or "regular"
    local rows, totalRows = self:FilteredHistoryRows(guildInfo.key, sourceFilter)
    self.historyRowsCount = #rows
    self.historyOffset = tonumber(self.historyOffset) or 0
    if self.historyOffset >= #rows then
        self.historyOffset = math.max(0, #rows - HISTORY_PAGE_SIZE)
    end

    local searchText = self:CreateHistorySearch(self.content, "historySearch", 24, -190)

    local history = LV.Widgets:Section(self.content, self.historyView == "bonus" and "Bonus Rolls" or "Loot", 398)
    history:SetPoint("TOPLEFT", 22, -224)
    history:SetPoint("BOTTOMRIGHT", -22, 22)
    self:AttachHistoryScroll(history)
    local pageLabel = searchText ~= ""
        and (tostring(#rows) .. " of " .. tostring(totalRows) .. " loot event(s)")
        or (tostring(totalRows) .. " loot event(s)")
    local page = LV.Widgets:Text(history.header, pageLabel)
    page:SetTextColor(unpack(LV.Widgets.colors.muted))
    page:SetPoint("RIGHT", -18, 0)
    self:RenderLootRows(history, guildInfo.key, rows, self.historyOffset)
end

function LV.UI:RenderTierHistory(parent, guildKey, seasonFilter, typeFilter)
    local groups, total, seasonID = self:TierHistoryGroups(guildKey, seasonFilter, typeFilter)
    if not LV.Tier:HasDefinitions(seasonID) then
        local empty = LV.Widgets:Text(parent, "No tier tokens defined for this season.")
        empty:SetPoint("TOPLEFT", 24, -50)
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
        return
    end

    local count = LV.Widgets:Text(parent.header, tostring(total) .. " token(s)")
    count:SetPoint("RIGHT", -218, 0)
    count:SetTextColor(unpack(LV.Widgets.colors.muted))

    if total == 0 then
        local empty = LV.Widgets:Text(parent, "No tier tokens recorded for this season and type.")
        empty:SetPoint("TOPLEFT", 24, -50)
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
        return
    end

    self:CreateHistoryColumnHeader(parent, "Date", 24, 96)
    self:CreateHistoryColumnHeader(parent, "Player", 128, 94)
    self:CreateHistoryColumnHeader(parent, "Slot", 230, 68)
    self:CreateHistoryColumnHeader(parent, "Token", 306, 230)
    self:CreateHistoryColumnHeader(parent, "Difficulty", 546, 88)
    self:CreateHistoryColumnHeader(parent, "Roll", 644, 60, "CENTER")

    local scroll, scrollContent = LV.Widgets:ScrollFrame(parent)
    scroll:SetPoint("TOPLEFT", 12, -58)
    scroll:SetPoint("BOTTOMRIGHT", -12, 10)

    local y = -4
    local displayIndex = 0
    for _, definition in ipairs(LV.Tier:Types(seasonID)) do
        local group = groups[definition.id]
        if group and #group.rows > 0 then
            local groupBackground = scrollContent:CreateTexture(nil, "BACKGROUND")
            groupBackground:SetPoint("TOPLEFT", 4, y + 4)
            groupBackground:SetPoint("TOPRIGHT", -2, y + 4)
            groupBackground:SetHeight(24)
            groupBackground:SetColorTexture(unpack(LV.Widgets.colors.canvasAlt))

            local groupLabel = LV.Widgets:Label(scrollContent,
                definition.label .. " - " .. definition.family .. " (" .. tostring(#group.rows) .. ")")
            groupLabel:SetPoint("TOPLEFT", 12, y)
            groupLabel:SetTextColor(unpack(LV.Widgets.colors.yellow))
            y = y - 26

            for _, entry in ipairs(group.rows) do
                local row = entry.loot
                displayIndex = displayIndex + 1
                local background = scrollContent:CreateTexture(nil, "BACKGROUND")
                background:SetPoint("TOPLEFT", 4, y + 4)
                background:SetPoint("TOPRIGHT", -2, y + 4)
                background:SetHeight(24)
                local stripe = displayIndex % 2 == 0 and LV.Widgets.colors.canvasAlt or LV.Widgets.colors.surface
                background:SetColorTexture(unpack(stripe))

                local dateText = LV.Widgets:Text(scrollContent, date("%m/%d %H:%M", row.ts or 0))
                dateText:SetPoint("TOPLEFT", 12, y)
                dateText:SetWidth(96)
                dateText:SetWordWrap(false)
                dateText:SetTextColor(unpack(LV.Widgets.colors.text))

                self:CreateHistoryNameButton(scrollContent, guildKey, row.p, 116, y, 94, true)

                local slot = LV.Widgets:Text(scrollContent, entry.token.slot)
                slot:SetPoint("TOPLEFT", 218, y)
                slot:SetWidth(68)
                slot:SetWordWrap(false)
                slot:SetTextColor(unpack(LV.Widgets.colors.text))

                self:CreateHistoryItemButton(scrollContent, guildKey, row, 294, y, 230, true)

                local difficulty = LV.Widgets:Text(scrollContent, self:LootDifficultyDisplay(guildKey, row))
                difficulty:SetPoint("TOPLEFT", 534, y)
                difficulty:SetWidth(88)
                difficulty:SetWordWrap(false)
                difficulty:SetTextColor(unpack(LV.Widgets.colors.text))

                self:CreateLootMethodDisplay(scrollContent, guildKey, row, 632, y, 60, "RIGHT", true)
                y = y - 26
            end
        end
    end
    scrollContent:SetHeight(math.max(1, -y + 4))
end

function LV.UI:CreateHistoryColumnHeader(parent, text, x, width, justify)
    local label = LV.Widgets:Label(parent, text)
    label:SetPoint("TOPLEFT", x, -36)
    label:SetWidth(width)
    label:SetJustifyH(justify or "LEFT")
    label:SetWordWrap(false)
    return label
end

function LV.UI:RenderExcludedLootItems(parent, guildKey, items)
    items = items or {}
    local count = LV.Widgets:Text(parent.header, tostring(#items) .. " excluded item(s)")
    count:SetPoint("RIGHT", -18, 0)
    count:SetTextColor(unpack(LV.Widgets.colors.muted))
    if #items == 0 then
        local empty = LV.Widgets:Text(parent, "No items are excluded.")
        empty:SetPoint("TOPLEFT", 24, -50)
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
        return
    end

    local scroll, scrollContent = LV.Widgets:ScrollFrame(parent)
    scroll:SetPoint("TOPLEFT", 12, -38)
    scroll:SetPoint("BOTTOMRIGHT", -12, 10)
    local y = -4
    for index, item in ipairs(items) do
        local itemKey = item.key
        local row = CreateFrame("Frame", nil, scrollContent, "BackdropTemplate")
        row:SetPoint("TOPLEFT", 4, y + 4)
        row:SetPoint("RIGHT", -2, 0)
        row:SetHeight(26)
        local stripe = LV.Widgets:RowColor(index)
        LV.Widgets:ApplyBackdrop(row, stripe, LV.Widgets.colors.transparent)

        local name = LV.Widgets:Text(row, item.name or item.key or "item")
        name:SetPoint("LEFT", 8, 0)
        name:SetPoint("RIGHT", -74, 0)
        name:SetWordWrap(false)
        name:SetTextColor(unpack(item.default and LV.Widgets.colors.muted or LV.Widgets.colors.white))

        local undo = LV.Widgets:Button(row, "Undo", 54, 20, function()
            if LV.Loot and LV.Loot.UnexcludeLootItem then
                LV.Loot:UnexcludeLootItem(guildKey, itemKey)
            end
        end)
        undo:SetPoint("RIGHT", -4, 0)
        LV.Widgets:SetTooltip(undo, "Allow this item again. Rebuild loot to restore matching rows.")
        y = y - 28
    end
    scrollContent:SetHeight(math.max(1, -y + 4))
end

function LV.UI:CreateHistoryRowBackground(parent, y, index)
    local row = parent:CreateTexture(nil, "BACKGROUND")
    row:SetPoint("TOPLEFT", 10, y + 3)
    row:SetPoint("TOPRIGHT", -10, y + 3)
    row:SetHeight(20)
    row:SetColorTexture(unpack(LV.Widgets:RowColor(index)))
    return row
end

function LV.UI:CreateHistoryDateDisplay(parent, guildKey, row, x, y, width)
    local timestamp = tonumber(row and row.ts) or 0
    local host = CreateFrame("Frame", nil, parent)
    host:SetPoint("TOPLEFT", x, y)
    host:SetSize(width, 18)
    host:EnableMouse(true)
    local text = LV.Widgets:Text(host, date("%m/%d", timestamp))
    text:SetAllPoints()
    text:SetWordWrap(false)
    text:SetTextColor(unpack(LV.Widgets.colors.text))
    host:SetScript("OnEnter", function()
        GameTooltip:SetOwner(host, "ANCHOR_RIGHT")
        GameTooltip:SetText(date("%A, %B %d, %Y", timestamp))
        GameTooltip:AddLine("Loot recorded: " .. date("%m/%d/%y %H:%M:%S", timestamp), 0.82, 0.84, 0.90)
        local record = LV.Store:GuildRecord(guildKey)
        local raid = record and record.r and row and row.sid and record.r[row.sid]
        if type(raid) == "table" then
            local raidStart = tonumber(raid.st) or timestamp
            local raidEnd = tonumber(raid.en)
            local hours = date("%m/%d/%y %H:%M", raidStart) .. " - "
                .. (raidEnd and date("%m/%d/%y %H:%M", raidEnd) or "In progress")
            GameTooltip:AddLine("Raid hours: " .. hours, 0.35, 0.82, 0.95, true)
        end
        GameTooltip:Show()
    end)
    host:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self:AttachHistoryScroll(host)
    return host
end

function LV.UI:RenderLootRows(parent, guildKey, rows, offset)
    rows = rows or {}
    local record = LV.Store:GuildRecord(guildKey)
    local y = -60
    offset = tonumber(offset) or 0
    local panelWidth = math.max(700, tonumber(parent:GetWidth()) or 700)
    local dateX, dateWidth = 14, 54
    local playerX = dateX + dateWidth + 10
    local playerWidth = math.min(180, math.max(120, 120 + math.floor((panelWidth - 700) * 0.10)))
    local lootX = playerX + playerWidth + 10
    local lootWidth = math.min(440, math.max(252, math.floor(panelWidth * 0.30)))
    local optionsWidth = 28
    local optionsX = panelWidth - 42
    local methodWidth = 40
    local methodX = optionsX - 54
    local bossX = lootX + lootWidth + 10
    local bossWidth = math.max(120, methodX - bossX - 10)

    self:CreateHistoryColumnHeader(parent, "Date", dateX, dateWidth)
    self:CreateHistoryColumnHeader(parent, "Owner", playerX, playerWidth)
    self:CreateHistoryColumnHeader(parent, "Loot", lootX, lootWidth)
    self:CreateHistoryColumnHeader(parent, "Boss", bossX, bossWidth)
    self:CreateHistoryColumnHeader(parent, "Roll", methodX, methodWidth, "CENTER")
    self:CreateHistoryColumnHeader(parent, "Options", optionsX - 14, 56, "CENTER")

    if #rows == 0 then
        local message = LV.Util:Trim(self.historySearch or "") ~= "" and "No loot matches your search." or "No loot recorded yet."
        local empty = LV.Widgets:Text(parent, message)
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
        empty:SetPoint("TOPLEFT", 24, y)
        return
    end

    for count = 1, math.min(#rows - offset, HISTORY_PAGE_SIZE) do
        local row = rows[offset + count]
        self:CreateHistoryRowBackground(parent, y, count)
        self:CreateHistoryDateDisplay(parent, guildKey, row, dateX, y, dateWidth)

        local ownerID = self:RaidFinalLootOwner(record, row) or row.p
        local originalName = LV.Store:DictionaryValue(guildKey, "n", row.p)
        local ownerTooltip = ownerID ~= row.p
            and ("Final owner after trade\nOriginally looted by " .. LV.Util:ShortName(originalName)) or nil
        self:CreateHistoryNameButton(parent, guildKey, ownerID, playerX, y, playerWidth, false, ownerTooltip)
        self:CreateHistoryItemButton(parent, guildKey, row, lootX, y, lootWidth)

        local bossText = LV.Widgets:Text(parent, self:LootBossDifficultyDisplay(guildKey, row))
        bossText:SetPoint("TOPLEFT", bossX, y)
        bossText:SetWidth(bossWidth)
        bossText:SetWordWrap(false)
        bossText:SetTextColor(unpack(LV.Widgets.colors.text))

        self:CreateLootMethodDisplay(parent, guildKey, row, methodX, y, methodWidth, "CENTER", true)
        self:CreateHistoryLootOptionsButton(parent, guildKey, row, optionsX, y, optionsWidth)
        y = y - 22
    end
end

function LV.UI:RenderTradeRows(parent, guildKey)
    local record = LV.Store:GuildRecord(guildKey)
    local rows = {}
    for _, row in ipairs(record.t or {}) do
        if type(row) == "table"
            and LV.Seasons:EventMatchesFilter(guildKey, record, row, self:SelectedSeasonFilter())
            and self:EventMatchesRaidTag(record, row, self.historyTeamID)
            and self:EventMatchesDifficultyFilter(guildKey, record, row) then
            rows[#rows + 1] = row
        end
    end

    local count = LV.Widgets:Text(parent.header, tostring(#rows) .. " trade(s)")
    count:SetPoint("RIGHT", -18, 0)
    count:SetTextColor(unpack(LV.Widgets.colors.muted))
    if #rows == 0 then
        local empty = LV.Widgets:Text(parent, "No trades recorded for this season.")
        empty:SetTextColor(unpack(LV.Widgets.colors.muted))
        empty:SetPoint("TOPLEFT", 24, -50)
        return
    end

    local panelWidth = math.max(700, tonumber(parent:GetWidth()) or 700)
    local dateX, dateWidth = 24, 98
    local fromX, fromWidth = 132, 110
    local toX, toWidth = 252, 110
    local itemX = 372
    local initiatedWidth = 128
    local initiatedX = panelWidth - initiatedWidth - 16
    local itemWidth = math.max(150, initiatedX - itemX - 10)
    self:CreateHistoryColumnHeader(parent, "Date", dateX, dateWidth)
    self:CreateHistoryColumnHeader(parent, "From", fromX, fromWidth)
    self:CreateHistoryColumnHeader(parent, "To", toX, toWidth)
    self:CreateHistoryColumnHeader(parent, "Item", itemX, itemWidth)
    self:CreateHistoryColumnHeader(parent, "Initiated By", initiatedX, initiatedWidth)

    local scroll, scrollContent = LV.Widgets:ScrollFrame(parent)
    scroll:SetPoint("TOPLEFT", 12, -58)
    scroll:SetPoint("BOTTOMRIGHT", -12, 10)
    local y = -4
    for index = #rows, 1, -1 do
        local row = rows[index]
        local displayIndex = #rows - index + 1
        local background = scrollContent:CreateTexture(nil, "BACKGROUND")
        background:SetPoint("TOPLEFT", 4, y + 4)
        background:SetPoint("TOPRIGHT", -2, y + 4)
        background:SetHeight(26)
        local stripe = displayIndex % 2 == 0 and LV.Widgets.colors.canvasAlt or LV.Widgets.colors.surface
        background:SetColorTexture(unpack(stripe))

        local dateText = LV.Widgets:Text(scrollContent, date("%m/%d %H:%M", row.ts or 0))
        dateText:SetPoint("TOPLEFT", dateX - 12, y)
        dateText:SetWidth(dateWidth)
        dateText:SetWordWrap(false)
        dateText:SetTextColor(unpack(LV.Widgets.colors.text))
        self:CreateHistoryNameButton(scrollContent, guildKey, row.f, fromX - 12, y, fromWidth, true)
        self:CreateHistoryNameButton(scrollContent, guildKey, row.to, toX - 12, y, toWidth, true)
        self:CreateHistoryItemButton(scrollContent, guildKey, row, itemX - 12, y, itemWidth, true)
        if row.src == "manual" and row.by then
            self:CreateHistoryNameButton(scrollContent, guildKey, row.by, initiatedX - 12, y, initiatedWidth, true)
        else
            local initiated = LV.Widgets:Text(scrollContent, "Detected")
            initiated:SetPoint("TOPLEFT", initiatedX - 12, y)
            initiated:SetWidth(initiatedWidth)
            initiated:SetWordWrap(false)
            initiated:SetTextColor(unpack(LV.Widgets.colors.muted))
        end
        y = y - 28
    end
    scrollContent:SetHeight(math.max(1, -y + 4))
end

LV:RegisterEvent("GET_ITEM_INFO_RECEIVED", function(_, itemID)
    if LV.UI and LV.UI.ItemLoaded then
        LV.UI:ItemLoaded(itemID)
    end
    if LV.UI and LV.UI.frame and LV.UI.frame:IsShown() and LV.UI.currentTab == "history" then
        LV.UI:Refresh()
    end
end)
