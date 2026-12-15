local AIO = AIO or require("AIO")

if AIO.AddAddon() then
    -- ==========================================
    -- СЕРВЕРНАЯ ЧАСТЬ
    -- ==========================================
    local Handler = AIO.AddHandlers("WarlockPetRename", {})

    -- Соответствие Entry демона и ID заклинания его призыва
    local PET_SUMMON_SPELLS = {
        [416]   = 688,   -- Бес (Imp)
        [1860]  = 697,   -- Демон Бездны (Voidwalker)
        [1863]  = 712,   -- Суккуб (Succubus)
        [417]   = 691,   -- Охотник Скверны (Felhunter)
        [17252] = 30146  -- Страж Скверны (Felguard)
    }

    function Handler.RenamePet(player, newName)
        if not player or player:GetClass() ~= 9 then return end
        if string.sub(player:GetAccountName(), 1, 6) == "RNDBOT" then return end

        local pet = player:GetPet()
        if not pet or not pet:IsAlive() then
            player:SendBroadcastMessage("|cffff4040[Демон]:|r У вас нет активного живого демона.")
            return
        end

        if type(newName) ~= "string" or #newName < 1 then
            return
        end

        local escapedName = newName:gsub("\\", "\\\\"):gsub("'", "\\'")
        local ownerGuid = player:GetGUIDLow()
        local petEntry = pet:GetEntry()

        -- 1. Сохраняем новое имя в БД
        CharDBExecute(string.format(
            "UPDATE character_pet SET name = '%s', renamed = 1 WHERE owner = %d AND entry = %d",
            escapedName, ownerGuid, petEntry
        ))

        -- 2. Меняем имя на объекте питомца и мгновенно перепризываем из БД (без траты осколков и времени)
        pet:SetName(newName)
        local summonSpell = PET_SUMMON_SPELLS[petEntry]
        if summonSpell then
            pet:DespawnOrUnsummon(0)
            player:CastSpell(player, summonSpell, true)
        end

        player:SendBroadcastMessage(string.format("|cff00ff00[Демон]:|r Имя демона изменено на «%s»!", newName))
    end

    print("[WarlockPetRename] Script loaded successfully!")
    return
end

-- ==========================================
-- КЛИЕНТСКАЯ ЧАСТЬ (Меню портрета + окно ввода)
-- ==========================================
StaticPopupDialogs["WARLOCK_CUSTOM_PET_RENAME"] = {
    text = "Введите новое имя для вашего демона:",
    button1 = ACCEPT,
    button2 = CANCEL,
    hasEditBox = 1,
    maxLetters = 32,
    OnAccept = function(self)
        local text = self.editBox:GetText()
        if text and #text >= 1 then
            AIO.Handle("WarlockPetRename", "RenamePet", text)
        end
    end,
    EditBoxOnEnterPressed = function(self)
        local text = self:GetText()
        if text and #text >= 1 then
            AIO.Handle("WarlockPetRename", "RenamePet", text)
        end
        self:GetParent():Hide()
    end,
    OnShow = function(self)
        self.editBox:SetText(UnitName("pet") or "")
        self.editBox:SetFocus()
        self.editBox:HighlightText()
    end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1
}

local _, playerClass = UnitClass("player")
if playerClass == "WARLOCK" then
    UnitPopupButtons["WARLOCK_RENAME_DEMON"] = { text = "Переименовать", dist = 0 }
    table.insert(UnitPopupMenus["PET"], #UnitPopupMenus["PET"], "WARLOCK_RENAME_DEMON")

    hooksecurefunc("UnitPopup_OnClick", function(self)
        if self.value == "WARLOCK_RENAME_DEMON" then
            StaticPopup_Show("WARLOCK_CUSTOM_PET_RENAME")
        end
    end)

    SLASH_WARLOCKPETNAME1 = "/petname"
    SlashCmdList["WARLOCKPETNAME"] = function()
        if UnitExists("pet") then
            StaticPopup_Show("WARLOCK_CUSTOM_PET_RENAME")
        else
            DEFAULT_CHAT_FRAME:AddMessage("|cffff4040[Демон]:|r Сначала призовите демона.")
        end
    end
end
