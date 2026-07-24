local addonName, WM = ...

local frame = CreateFrame("Frame")
WM.frame = frame
WM.playerGUID = nil
WM.currentAction = nil
WM.actionSince = 0
WM.testMode = false
WM.testIndex = 0
WM.testStarted = nil
WM.lastEvaluate = 0

local TEST_ACTIONS = {
    WM.ACTION.SYNC, WM.ACTION.STEADY, WM.ACTION.WEAVE,
    WM.ACTION.RAPTOR, WM.ACTION.BACK, WM.ACTION.WAIT, WM.ACTION.STAY,
}

function WM:SetAction(action, reason, force)
    local now = GetTime()
    if not force and action ~= self.currentAction
        and now - self.actionSince < (self.db.decisionHold or 0.10) then
        return
    end

    if action ~= self.currentAction or force then
        local previousAction = self.currentAction
        self.currentAction = action
        self.actionSince = now
        self.HUD:SetAction(action)
        if self.CalibrationOnAction then
            self:CalibrationOnAction(action, previousAction, now)
        end
        self:Debug(action .. " | " .. tostring(reason or ""))
    end
end

function WM:Evaluate()
    if self.testMode then return end
    if not self.db.enabled or not self:IsHunter() then
        self.HUD:Hide()
        return
    end

    self.HUD:Show()
    local data = self:GetDecisionData()
    if self.UpdateCalibration then self:UpdateCalibration(data) end
    -- Rebuild once after a newly accepted sample so the HUD and decision use
    -- the freshly learned timing immediately.
    data = self:GetDecisionData()
    local action, reason = self:Decide(data)
    self:SetAction(action, reason)
    self.HUD:SetData(data, reason)
end

function WM:HandleUnitSpellcast(event, unit, castGUID, spellId)
    if self.testMode or unit ~= "player" then return end
    local now = GetTime()

    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if spellId == self.SPELL.AUTO_SHOT then
            self:SyncAuto(now, "UNIT success", true)
        elseif spellId == self.SPELL.STEADY_SHOT then
            self:MarkSteady(now, "UNIT success")
        elseif spellId == self.SPELL.RAPTOR_STRIKE then
            self:MarkRaptorAttempt(now, "UNIT success")
        end
    end
end

function WM:HandleCombatLog()
    if self.testMode then return end

    local _, subevent, _, sourceGUID, _, _, _, _, _, _, _, spellId, spellName =
        CombatLogGetCurrentEventInfo()
    if sourceGUID ~= self.playerGUID then return end

    local now = GetTime()

    if spellId == self.SPELL.RAPTOR_STRIKE then
        if subevent == "SPELL_DAMAGE" or subevent == "SPELL_MISSED" then
            self:MarkRaptorImpact(now, "combat log " .. subevent)
            if self.CalibrationOnRaptorImpact then self:CalibrationOnRaptorImpact(now) end
            return
        elseif subevent == "SPELL_CAST_SUCCESS" then
            self:MarkRaptorAttempt(now, "combat log cast")
            return
        end
    end

    if spellId == self.SPELL.STEADY_SHOT and subevent == "SPELL_CAST_SUCCESS" then
        self:MarkSteady(now, "combat log")
        return
    end

    if (subevent == "RANGE_DAMAGE" or subevent == "RANGE_MISSED")
        and (spellId == self.SPELL.AUTO_SHOT or spellName == "Auto Shot") then
        local localRecent = self.swing.lastLocalRelease
            and now - self.swing.lastLocalRelease < (self.db.fallbackLockout or 0.70)
        if not localRecent then
            local estimatedRelease = now - (self.db.fallbackFlightTime or 0.20)
            self:SyncAuto(estimatedRelease, "combat-log fallback", false)
        end
    end
end

function WM:StartTest()
    self.testMode = true
    self.testIndex = 1
    self.testStarted = GetTime()
    self.HUD:Show()
    self:SetAction(TEST_ACTIONS[1], "test", true)
    self.HUD:SetData({
        speed = self:GetRangedSpeed(), autoRemaining = 2.20,
        predictedClip = 0.12, raptorRemaining = 0,
        inMelee = false, steadyDone = false,
    }, "visual test")
    self:Print("Test HUDu spuštěn.")
end

function WM:StopTest()
    self.testMode = false
    self.testIndex = 0
    self.testStarted = nil
    self:Print("Test ukončen.")
    self:ResetEngine()
end

function WM:UpdateTest()
    if not self.testMode or not self.testStarted then return end
    local index = math.floor(GetTime() - self.testStarted) + 1
    if index > #TEST_ACTIONS then self:StopTest(); return end
    if index ~= self.testIndex then
        self.testIndex = index
        self:SetAction(TEST_ACTIONS[index], "test", true)
    end
end

function WM:OnEvent(event, ...)
    if event == "ADDON_LOADED" then
        local loaded = ...
        if loaded ~= addonName then return end

        self:InitializeDatabase()
        self.playerGUID = UnitGUID("player")
        self.HUD:RestorePosition()
        self.HUD:SetUnlocked(not self.db.locked)

        SLASH_WEAVEMASTER1 = "/weave"
        SLASH_WEAVEMASTER2 = "/weavemaster"
        SlashCmdList.WEAVEMASTER = function(input) WM:HandleSlash(input) end
        SLASH_WEAVEMASTERTEST1 = "/weavetest"
        SlashCmdList.WEAVEMASTERTEST = function() WM:StartTest() end

        self:ResetEngine()
        if self.calibration then self.calibration.lastStableMelee = false end
        self:Print("v" .. self.VERSION .. " načten. Test: /weavetest")
    elseif event == "PLAYER_LOGIN" then
        self.playerGUID = UnitGUID("player")
        self:ResetEngine()
    elseif event == "PLAYER_TARGET_CHANGED" then
        self:ResetEngine()
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        self:HandleUnitSpellcast(event, ...)
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        self:HandleCombatLog()
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
frame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
frame:SetScript("OnEvent", function(_, event, ...) WM:OnEvent(event, ...) end)
frame:SetScript("OnUpdate", function(_, elapsed)
    WM:UpdateTest()
    WM.lastEvaluate = WM.lastEvaluate + elapsed
    if WM.lastEvaluate >= 0.03 then
        WM.lastEvaluate = 0
        WM:Evaluate()
    end
end)
