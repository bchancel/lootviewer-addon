local _, LV = ...

-- One-time, account-wide notice about the PopLoot name. Before patch 12.2.0 it
-- says the change is coming; players who first update after the patch are told it
-- has happened. New installs after the patch never see it. Only visible text was
-- renamed: folders, saved data, the sync prefix, and globals stay LootViewer.
LV.Rebrand = {}

local PROMPT = "LOOTVIEWER_REBRAND_NOTICE"
local REBRAND_INTERFACE = 120200
local LOGIN_DELAY = 5

StaticPopupDialogs[PROMPT] = {
    text = "%s",
    button1 = OKAY or "Okay",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnHide = function()
        LV.Store:AccountConfig().rebrandNoticeSeen = true
    end,
}

function LV.Rebrand:IsOfficial()
    return (select(4, GetBuildInfo()) or 0) >= REBRAND_INTERFACE
end

function LV.Rebrand:Message()
    local old, new = "|cffffd100LootViewer|r", "|cffffd100PopLoot|r"
    local headline, preview
    if self:IsOfficial() then
        headline, preview = old .. " is now " .. new .. "!", ""
    else
        headline = old .. " is officially becoming " .. new .. " when patch 12.2.0 launches!"
        preview = " You'll already see the new name in game."
    end
    return headline
        .. "\n\nIt's the same addon with a new name. Your history and settings carry over and there's nothing to reinstall."
        .. preview
        .. "\n\nOpen it with |cffffd100/pl|r or |cffffd100/poploot|r. /lv and /lootviewer still work too."
end

function LV.Rebrand:Show()
    StaticPopup_Show(PROMPT, self:Message())
end

function LV.Rebrand:ShowOnce()
    local account = LV.Store:AccountConfig()
    if account.rebrandNoticeSeen then
        return
    end
    if LV.freshInstall and self:IsOfficial() then
        account.rebrandNoticeSeen = true
        return
    end
    if InCombatLockdown() then
        self.waitingForCombat = true
        return
    end
    self:Show()
end

LV:RegisterEvent("PLAYER_LOGIN", function()
    C_Timer.After(LOGIN_DELAY, function()
        LV.Rebrand:ShowOnce()
    end)
end)

LV:RegisterEvent("PLAYER_REGEN_ENABLED", function()
    if LV.Rebrand.waitingForCombat then
        LV.Rebrand.waitingForCombat = nil
        LV.Rebrand:ShowOnce()
    end
end)
