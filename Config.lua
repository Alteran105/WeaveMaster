local addonName, WM = ...

local function ApplyDefaults(defaults, target)
    target = type(target) == "table" and target or {}
    for key, value in pairs(defaults) do
        if target[key] == nil then target[key] = value end
    end
    return target
end

function WM:InitializeDatabase()
    WeaveMasterDB = ApplyDefaults(self.DEFAULTS, WeaveMasterDB)
    self.db = WeaveMasterDB
end

function WM:Print(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cff55ccffWeaveMaster:|r " .. tostring(text))
end

function WM:Debug(text)
    if not self.db or not self.db.debug then return end
    DEFAULT_CHAT_FRAME:AddMessage("|cff55ccffWM|r |cffbbbbbb" .. tostring(text) .. "|r")
end

function WM:SetLocked(locked)
    self.db.locked = locked and true or false
    self.HUD:SetUnlocked(not self.db.locked)
    self:Print(self.db.locked and "HUD zamčen." or "HUD odemčen. Přetáhni levým tlačítkem.")
end

local function NumberInRange(value, minimum, maximum)
    value = tonumber(value)
    if not value or value < minimum or value > maximum then return nil end
    return value
end

function WM:SetHUDScale(value, silent)
    value = tonumber(value)
    if not value then return false end
    value = math.max(0.50, math.min(3.00, value))
    value = math.floor(value * 100 + 0.5) / 100
    self.db.scale = value
    self.HUD:SetScale(value)
    if not silent then
        self:Print("Velikost HUDu: " .. string.format("%.2f", value))
    end
    return true
end

function WM:HandleSlash(input)
    input = strtrim(string.lower(input or ""))
    local command, argument = input:match("^(%S*)%s*(.-)$")

    if command == "" or command == "help" then
        self:Print("/weavetest | /weave debug | status | lock | unlock | reset")
        self:Print("/weave intime 0.52 | outtime 0.52 | safety 0.10")
        self:Print("/weave latency 0.06 | clip 0.45 | scale 1.0 | bigger | smaller")
        self:Print("/weave calibrate on | off | reset | status")
    elseif command == "test" then
        self:StartTest()
    elseif command == "stop" then
        self:StopTest()
    elseif command == "debug" then
        self.db.debug = not self.db.debug
        self:Print("Debug " .. (self.db.debug and "zapnut." or "vypnut."))
    elseif command == "details" then
        self.db.showDetails = not self.db.showDetails
        self.HUD:SetDetailsVisible(self.db.showDetails)
    elseif command == "lock" then
        self:SetLocked(true)
    elseif command == "unlock" then
        self:SetLocked(false)
    elseif command == "reset" then
        self.HUD:ResetPosition()
    elseif command == "status" then
        self:Print(self:GetStatusText())
    elseif command == "intime" or command == "outtime" or command == "safety"
        or command == "latency" or command == "clip" then
        local value = NumberInRange(argument, 0, 3)
        if not value then
            self:Print("Zadej hodnotu 0 až 3 sekundy.")
            return
        end
        if command == "intime" then self.db.moveInTime = value end
        if command == "outtime" then self.db.moveOutTime = value end
        if command == "safety" then self.db.safetyTime = value end
        if command == "latency" then self.db.latencyTime = value end
        if command == "clip" then self.db.allowedClip = value end
        self:Print(command .. " = " .. string.format("%.2f s", value))
    elseif command == "calibrate" or command == "calibration" or command == "cal" then
        argument = strtrim(string.lower(argument or ""))
        if argument == "on" then
            self:SetCalibrationEnabled(true)
        elseif argument == "off" then
            self:SetCalibrationEnabled(false)
        elseif argument == "reset" then
            self:ResetCalibration(false)
        elseif argument == "status" or argument == "" then
            self:Print(self:GetCalibrationStatusText())
        else
            self:Print("Použití: /weave calibrate on | off | reset | status")
        end
    elseif command == "scale" then
        local value = NumberInRange(argument, 0.5, 3.0)
        if not value then
            self:Print("Použití: /weave scale 0.5 až 3.0")
            return
        end
        self:SetHUDScale(value)
    elseif command == "bigger" or command == "plus" then
        self:SetHUDScale((self.db.scale or 1.0) + 0.10)
    elseif command == "smaller" or command == "minus" then
        self:SetHUDScale((self.db.scale or 1.0) - 0.10)
    else
        self:Print("Neznámý příkaz. Použij /weave help")
    end
end
