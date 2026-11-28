local SHAPESHIFT_SPELLS = {
    [24858] = true, -- Облик Гениальности
    [33891] = true, -- Древо жизни
}

local CHAT_COMMAND = "#form"
local SYS_COMMAND  = "form" -- Сработает на .form и !form

local showOriginalForm = {}

CharDBExecute([[
    CREATE TABLE IF NOT EXISTS `custom_druid_form_toggle` (
        `guid` INT UNSIGNED NOT NULL PRIMARY KEY
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
]])

local function ResetModelTimer(eventId, delay, repeats, player)
    if showOriginalForm[player:GetGUIDLow()] then return end
    if player:HasAura(24858) or player:HasAura(33891) then
        player:SetDisplayId(player:GetNativeDisplayId())
    end
end

local function ToggleDruidForm(player)
    if not player then return end
    if player:GetClass() ~= 11 then
        player:SendBroadcastMessage("|cffff4040Эта команда доступна только друидам.|r")
        return
    end

    local guid = player:GetGUIDLow()
    if showOriginalForm[guid] then
        showOriginalForm[guid] = nil
        CharDBExecute("DELETE FROM `custom_druid_form_toggle` WHERE `guid` = " .. guid)
        player:SendBroadcastMessage("|cff00ff00[Облики]: Стандартные модели совуха и дерева СКРЫТЫ.|r")
        ResetModelTimer(nil, nil, nil, player)
    else
        showOriginalForm[guid] = true
        CharDBExecute("REPLACE INTO `custom_druid_form_toggle` (`guid`) VALUES (" .. guid .. ")")
        player:SendBroadcastMessage("|cffffff00[Облики]: Стандартные модели совуха и дерева ВКЛЮЧЕНЫ (перезайдите в облик).|r")
    end
end

local function OnSpellCast(event, player, spell, skipCheck)
    if player:GetClass() ~= 11 then return end
    if showOriginalForm[player:GetGUIDLow()] then return end
    if SHAPESHIFT_SPELLS[spell:GetEntry()] then
        player:RegisterEvent(ResetModelTimer, 50, 1)
    end
end

local function OnLogin(event, player)
    if player:GetClass() ~= 11 then return end
    local guid = player:GetGUIDLow()
    local q = CharDBQuery("SELECT 1 FROM `custom_druid_form_toggle` WHERE `guid` = " .. guid)
    if q then
        showOriginalForm[guid] = true
    else
        showOriginalForm[guid] = nil
        player:RegisterEvent(ResetModelTimer, 100, 1)
    end
end

local function OnLogout(event, player)
    showOriginalForm[player:GetGUIDLow()] = nil
end

-- Перехват системных команд (.form и !form)
local function OnCommand(event, player, command)
    if command:lower() == SYS_COMMAND then
        ToggleDruidForm(player)
        return false -- Блокируем ошибку "Command 'form' does not exist"
    end
end

-- Перехват префикса #form в обычном чате
local function OnChat(event, player, msg, Type, lang)
    if msg:lower() == CHAT_COMMAND then
        ToggleDruidForm(player)
        return false
    end
end

local function OnMapChange(event, player)
    if player:GetClass() ~= 11 then return end
    if showOriginalForm[player:GetGUIDLow()] then return end
    player:RegisterEvent(ResetModelTimer, 100, 1)
end

RegisterPlayerEvent(28, OnMapChange) -- PLAYER_EVENT_ON_MAP_CHANGE
RegisterPlayerEvent(5, OnSpellCast) -- PLAYER_EVENT_ON_SPELL_CAST
RegisterPlayerEvent(3, OnLogin)     -- PLAYER_EVENT_ON_LOGIN
RegisterPlayerEvent(4, OnLogout)    -- PLAYER_EVENT_ON_LOGOUT
RegisterPlayerEvent(42, OnCommand)  -- PLAYER_EVENT_ON_COMMAND
RegisterPlayerEvent(18, OnChat)     -- PLAYER_EVENT_ON_CHAT
