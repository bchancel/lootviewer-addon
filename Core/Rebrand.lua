local _, LV = ...

-- One-time, account-wide notice about the PopLoot name. New installs never see it.
-- Its flag is renameNoticeSeen, not the rebrandNoticeSeen of the earlier "is
-- becoming" notice, so players who closed that one still see this one. The sync
-- prefix and frame names stay LootViewer.
LV.Rebrand = {}

local PROMPT = "LOOTVIEWER_REBRAND_NOTICE"
local LOGIN_DELAY = 5

StaticPopupDialogs[PROMPT] = {
    text = "%s",
    button1 = OKAY or "Okay",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnHide = function()
        LV.Store:AccountConfig().renameNoticeSeen = true
    end,
}

function LV.Rebrand:Message()
    return "|cffffd100LootViewer|r is now |cffffd100PopLoot|r!"
        .. "\n\nIt's the same addon with a new name. Your history and settings carry over and there's nothing to reinstall."
        .. "\n\nOpen it with |cffffd100/pl|r or |cffffd100/poploot|r. /lv and /lootviewer still work too."
end

function LV.Rebrand:Show()
    StaticPopup_Show(PROMPT, self:Message())
end

function LV.Rebrand:ShowOnce()
    local account = LV.Store:AccountConfig()
    if account.renameNoticeSeen then
        return
    end
    if LV.freshInstall then
        account.renameNoticeSeen = true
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
