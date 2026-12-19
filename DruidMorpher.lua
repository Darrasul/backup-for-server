-- ============================================================================
-- DRUID MORPHER & NO-FORM TOGGLE (MOD-ALE / AZEROTHCORE 3.3.5a)
-- ============================================================================

local DRUID_CLASS = 11

-- Уникальный ID скриптового Gossip-меню (в DemonMorpher используется 99)
local GOSSIP_MENU_ID = 101

-- Виртуальные ID форм для колонки `form` в таблице `character_morphs`
local FORM_BEAR    = 201
local FORM_CAT     = 202
local FORM_MOONKIN = 203
local FORM_TREE    = 204
local FORM_TRAVEL  = 205
local FORM_AQUATIC = 206
local FORM_FLIGHT  = 207

local formNames = {
    [FORM_BEAR]    = "Облик медведя",
    [FORM_CAT]     = "Облик кошки",
    [FORM_MOONKIN] = "Облик лунного совуха",
    [FORM_TREE]    = "Древо жизни",
    [FORM_TRAVEL]  = "Походный облик",
    [FORM_AQUATIC] = "Водный облик",
    [FORM_FLIGHT]  = "Облик птицы",
}

-- Соответствие спеллов/аур друида в 3.3.5a виртуальным формам
local spellToVirtualForm = {
    [5487]  = FORM_BEAR,    -- Облик медведя
    [9634]  = FORM_BEAR,    -- Облик лютого медведя
    [768]   = FORM_CAT,     -- Облик кошки
    [24858] = FORM_MOONKIN, -- Облик лунного совуха
    [33891] = FORM_TREE,    -- Древо жизни
    [783]   = FORM_TRAVEL,  -- Походный облик
    [1066]  = FORM_AQUATIC, -- Водный облик
    [33943] = FORM_FLIGHT,  -- Облик птицы
    [40120] = FORM_FLIGHT,  -- Облик стремительной птицы
}

-- Обратная карта: какие ауры проверять для каждой виртуальной формы
local virtualFormAuras = {
    [FORM_BEAR]    = { 5487, 9634 },
    [FORM_CAT]     = { 768 },
    [FORM_MOONKIN] = { 24858 },
    [FORM_TREE]    = { 33891 },
    [FORM_TRAVEL]  = { 783 },
    [FORM_AQUATIC] = { 1066 },
    [FORM_FLIGHT]  = { 33943, 40120 },
}

-- ============================================================================
-- БЕЛЫЕ СПИСКИ МОБОВ
-- ============================================================================

-- 1. ПРИОРИТЕТНЫЙ СПИСОК: строго по DisplayID конкретной модели
local customDruidDisplayMorphs = {
    -- Медведь (201)
	[1098] = FORM_BEAR, -- Ворген
	[863] = FORM_BEAR, -- Озерный тихоступ
	[1812] = FORM_BEAR, -- Чумное чудовище
	[10851] = FORM_BEAR, -- Гнилошкур гнолл-танк
	[8550] = FORM_BEAR, -- Пазъяренный каменный элементаль
	[609] = FORM_BEAR, -- Гнолл-танк
	[18366] = FORM_BEAR, -- Отрок Бездны

    -- Кошка (202)
	[11180] = FORM_CAT, -- Ворген
	[848] = FORM_CAT, -- Гнилошкур гнолл-воин
	[368] = FORM_CAT, -- Злобный ночной кругопряд 
	[4124] = FORM_CAT, -- Больной волк
	[11316] = FORM_CAT, -- Ящер с нагорья Арати
	[670] = FORM_CAT, -- Ящер нагорья
	[551] = FORM_CAT, -- Гнолл-танк
	[18365] = FORM_CAT, -- Налетчик Вираани

    -- Лунный совух (203)
	[10854] = FORM_MOONKIN, -- Гнилошкур гнолл-маг
	[4629] = FORM_MOONKIN, -- Алчущий призрак
	[10690] = FORM_MOONKIN, -- Вопящие Смерть
	[1070] = FORM_MOONKIN, -- Пылающий элементаль
	[736] = FORM_MOONKIN, -- Вестник Тьмы(ворген)
	[10789] = FORM_MOONKIN, -- Гнолл-маг
	[18404] = FORM_MOONKIN, -- Живой смерч
	
    -- Древо жизни (204)
	[5561] = FORM_TREE, -- Водный элементаль
	[20988] = FORM_TREE, -- Чародей Вираани
	
    -- Походные облики (205 - земдя, 206 - вода, 207 воздух)
    [16724] = FORM_FLIGHT, -- Калири
    [4566] = FORM_FLIGHT, -- Калири
    [7897] = FORM_FLIGHT, -- Чудовищный чумной нетопырь
    [741] = FORM_TRAVEL, -- Кровавый ворг
}

-- 2. ЗАПАСНОЙ СПИСОК: по Entry из creature_template (использовать только для уникальных NPC с 1 моделью)
local customDruidEntryMorphs = {
    -- Медведь (201)
	[12477] = FORM_BEAR, -- Малахитор-страж
	[1045] = FORM_BEAR, -- Красный драконоид
	[1816] = FORM_BEAR, -- Болезненный гризли

    -- Кошка (202)
	[5224] = FORM_CAT, -- Мрачный ползун
	[5225] = FORM_CAT, -- Мракоплюй

    -- Лунный совух (203)
	[12478] = FORM_MOONKIN, -- Малахитор-оракул
	[8319] = FORM_MOONKIN, -- Дракончик кошмара
	[1069] = FORM_MOONKIN, -- Багровый дракончик
	[2725] = FORM_MOONKIN, -- Обжигающий дракончик

    -- Древо жизни (204)
	[740] = FORM_TREE, -- Юный дракончик
	[1046] = FORM_TREE, -- Красная драконица
	
    -- Походные облики (205 - земдя, 206 - вода, 207 воздух)
}

-- Масштабы моделей [DisplayID] = Scale (если не указан — ставится 1.0)
local customDruidScale = {
	[16724] = 1.8,  -- Калири-пикировщик
	[4566] = 1.4,  -- Калири-матриарх
	[7974] = 1.0,  -- Малахитор-оракул
	[12509] = 0.55,  -- Малахитор-страж
	[4767] = 1.0,  -- Мрачный ползун
	[4768] = 1.0,  -- Мракоплюй
	[621] = 1.0, -- Дракончик кошмара
	[11180] = 1.1, -- Ворген
	[1098] = 0.95, -- Ворген
	[10854] = 1.0, -- Гнилошкур гнолл-маг
	[848] = 1.0, -- Гнилошкур гнолл-воин
    [741] = 1.0, -- Кровавый ворг
    [863] = 0.75, -- Озерный тихоступ
    [8389] = 0.75, -- Чумное чудовище
	[10851] = 1.0, -- Гнилошкур гнолл-танк
	[368] = 1.0, -- Злобный ночной кругопряд 
	[4124] = 1.0, -- Больной волк
	[4629] = 1.0, -- Алчущий призрак
	[10690] = 1.0, -- Вопящие Смерть
	[1083] = 0.8, -- Болезненный гризли
    [7897] = 0.75, -- Чудовищный чумной нетопырь
	[11316] = 0.75, -- Ящер с нагорья Арати
	[670] = 1.0, -- Ящер нагорья
	[505] = 1.0, -- Багровый дракончик
	[8312] = 1.0, -- Красная драконица
	[363] = 1.0, -- Красный драконоид
	[715] = 1.0, -- Обжигающий дракончик
	[8550] = 1.0, -- Пазъяренный каменный элементаль
	[1070] = 1.0, -- Пылающий элементаль
	[10789] = 1.1, -- Гнолл-маг
	[609] = 1.2, -- Гнолл-танк
	[551] = 1.1, -- Гнолл-танк
	[736] = 0.95, -- Вестник Тьмы(ворген)
	[5561] = 1.0, -- Водный элементаль
	[20988] = 0.75, -- Чародей Вираани
	[18365] = 0.75, -- Налетчик Вираани
	[18366] = 0.5, -- Отрок Бездны
	[18404] = 0.5, -- Живой смерч
}

-- ============================================================================
-- ОПЕРАТИВНЫЙ КЭШ В ПАМЯТИ
-- ============================================================================
local activeMorphs     = {} -- activeMorphs[guid] = { [201] = displayId, ... }
local unlockedCache    = {} -- unlockedCache[guid] = { [displayId] = true, ... }
local selectedFormMenu = {} -- selectedFormMenu[guid] = formId

local function GetCurrentDruidForm(player)
    if not player then return nil end

    -- Проверяем наличие аур боевых обликов
    if player:HasAura(5487) or player:HasAura(9634) then
        return FORM_BEAR      -- 201 (Медведь / Лютый медведь)
    elseif player:HasAura(768) then
        return FORM_CAT       -- 202 (Кошка)
    elseif player:HasAura(24858) then
        return FORM_MOONKIN   -- 203 (Лунный совух)
    elseif player:HasAura(33891) then
        return FORM_TREE      -- 204 (Древо жизни)
	elseif player:HasAura(783) then
        return FORM_TRAVEL	  -- 205 (Походный)
    elseif player:HasAura(1066) then
        return FORM_AQUATIC	  -- 206 (Водный)
    elseif player:HasAura(33943) or player:HasAura(40120) then
        return FORM_FLIGHT	  -- 207 (Полетный)

    end

    return nil
end

local NO_MODEL_MOONKIN = 1 -- "Облик персонажа" для совуха (form = 203)
local NO_MODEL_TREE    = 2 -- "Облик персонажа" для дерева (form = 204)

local allowedDruidCache = {} -- guid -> true / false

local function IsAllowedDruid(player)
    if not player then return false end
    if player:GetClass() ~= DRUID_CLASS then return false end

    local guid = player:GetGUIDLow()
    if allowedDruidCache[guid] ~= nil then
        return allowedDruidCache[guid]
    end

    -- Отсекаем ботов по названию аккаунта (RNDBOT...)
    local accName = player:GetAccountName() or ""
    if string.sub(string.upper(accName), 1, 6) == "RNDBOT" then
        allowedDruidCache[guid] = false
        return false
    end

    allowedDruidCache[guid] = true
    return true
end


local function ApplyDruidMorph(player)
    if not player or not player:IsInWorld() then return end
    if not IsAllowedDruid(player) then return end

    local guid = player:GetGUIDLow()
    local currentForm = GetCurrentDruidForm(player)

    -- Если игрок вышел из боевой формы — возвращаем стандартный размер
    if not currentForm then
        player:SetScale(1.0)
        return
    end

    local morphs = activeMorphs[guid]
    local targetDisplayId = morphs and morphs[currentForm] or nil

    -- Если для текущей формы не выбран кастомный вариант — оставляем стандартную модель облика
    if not targetDisplayId then
        player:SetScale(1.0)
        return
    end

    -- Режим "Без модели (облик персонажа)" для совуха и дерева
    if targetDisplayId == NO_MODEL_MOONKIN or targetDisplayId == NO_MODEL_TREE then
        player:SetDisplayId(player:GetNativeDisplayId())
        player:SetScale(1.0)
        return
    end


    -- Применяем выбранную модель моба и её масштаб
    player:SetDisplayId(targetDisplayId)
    player:SetScale(customDruidScale[targetDisplayId] or 1.0)
end

local function DelayedApplyDruidMorph(eventId, delay, repeats, player)
    ApplyDruidMorph(player)
end

local function OnDruidSpellCast(event, player, spell, skipCheck)
    if not IsAllowedDruid(player) then return end

    local spellId = spell:GetEntry()
    -- Реагируем на каст любого из 4 боевых обликов (включая повторное нажатие для выхода из формы)
    if spellToVirtualForm[spellId] then
        player:RegisterEvent(DelayedApplyDruidMorph, 50, 1)
    end
end

local function OnDruidMapChange(event, player)
    if not IsAllowedDruid(player) then return end
    player:RegisterEvent(DelayedApplyDruidMorph, 100, 1)
end

local function OnDruidKillCreature(event, player, creature)
    if not player or not creature then return end
    if not IsAllowedDruid(player) then return end

    local guid      = player:GetGUIDLow()
    local entry     = creature:GetEntry()
    local displayId = creature:GetDisplayId()

    -- 1. Приоритет: проверка по конкретному DisplayID модели
    local matchedForm = customDruidDisplayMorphs[displayId]

    -- 2. Запасной вариант: проверка по Entry (только если DisplayID не задан)
    if not matchedForm then
        matchedForm = customDruidEntryMorphs[entry]
    end

    -- Если моб не в белом списке — выходим
    if not matchedForm then return end

    -- Проверяем кэш открытых обликов, чтобы не спамить в БД и чат
    if not unlockedCache[guid] then
        unlockedCache[guid] = {}
    end

    if unlockedCache[guid][displayId] then
        return
    end

    -- Записываем новый облик в БД и кэш
    local creatureName = creature:GetName()
    local escapedName  = string.gsub(creatureName, "'", "''")

    CharDBExecute(string.format(
        "REPLACE INTO `character_morphs` (`guid`, `name`, `id`, `form`, `active`) VALUES (%d, '%s', %d, %d, 0)",
        guid, escapedName, displayId, matchedForm
    ))

    unlockedCache[guid][displayId] = true

    local formLabel = formNames[matchedForm] or "облика"
    player:SendBroadcastMessage(string.format(
        "|cff00ff00[Облики друида]: Вы поглотили сущность «%s» для формы «%s»!|r",
        creatureName, formLabel
    ))
end

local function BuildDruidMorphMenu(player)
    if not IsAllowedDruid(player) then return end

    player:GossipClearMenu()
    player:GossipMenuAddItem(0, formNames[FORM_BEAR],    0, FORM_BEAR)
    player:GossipMenuAddItem(0, formNames[FORM_CAT],     0, FORM_CAT)
    player:GossipMenuAddItem(0, formNames[FORM_MOONKIN], 0, FORM_MOONKIN)
    player:GossipMenuAddItem(0, formNames[FORM_TREE],    0, FORM_TREE)
    player:GossipMenuAddItem(0, formNames[FORM_TRAVEL],    0, FORM_TRAVEL)
    player:GossipMenuAddItem(0, formNames[FORM_AQUATIC],    0, FORM_AQUATIC)
    player:GossipMenuAddItem(0, formNames[FORM_FLIGHT],    0, FORM_FLIGHT)
    player:GossipMenuAddItem(4, "[Сбросить облики всех форм]", 0, 998)
    player:GossipSendMenu(1, player, GOSSIP_MENU_ID)
end

local function ShowDruidMorphsPage(player, formId, page)
    local guid = player:GetGUIDLow()
    local charName = player:GetName()
    local perPage = 10

    local sql = string.format(
        "SELECT `name`, `id` FROM `character_morphs` WHERE `guid` = %d AND `form` = %d AND `id` > 2",
        guid, formId
    )

    CharDBQueryAsync(sql, function(rows)
        local livePlr = GetPlayerByName(charName)
        if not livePlr or not livePlr:IsInWorld() then return end

        livePlr:GossipClearMenu()

        -- Для совуха и дерева добавляем выбор родного облика персонажа
        -- На 1-й странице всегда показываем сброс конкретной формы, а для совуха и дерева — облик персонажа
        if page == 1 then
            livePlr:GossipMenuAddItem(0, "[Стандартный облик формы]", 0, 997)
            if formId == FORM_MOONKIN then
                livePlr:GossipMenuAddItem(0, "[Без модели: облик персонажа]", 0, NO_MODEL_MOONKIN)
            elseif formId == FORM_TREE then
                livePlr:GossipMenuAddItem(0, "[Без модели: облик персонажа]", 0, NO_MODEL_TREE)
            end
        end


        local list = {}
        if rows then
            repeat
                table.insert(list, { title = rows:GetString(0), model = rows:GetUInt32(1) })
            until not rows:NextRow()
            table.sort(list, function(x, y) return x.title < y.title end)
        end

        local first = (page - 1) * perPage + 1
        local last  = math.min(first + perPage - 1, #list)
        local seen  = {}

        for idx = first, last do
            local item  = list[idx]
            local label = item.title
            seen[label] = (seen[label] or 0) + 1
            if seen[label] > 1 then
                label = label .. " (" .. seen[label] .. ")"
            end
            livePlr:GossipMenuAddItem(0, label, 0, item.model)
        end
		
        if page > 1 then
            livePlr:GossipMenuAddItem(4, "<- Назад", 0, 900000 + (formId * 1000) + (page - 1))
        end
        if last < #list then
            livePlr:GossipMenuAddItem(4, "Вперед ->", 0, 900000 + (formId * 1000) + (page + 1))
        end

        livePlr:GossipMenuAddItem(4, "[К выбору формы]", 0, 999)
        livePlr:GossipSendMenu(1, livePlr, GOSSIP_MENU_ID)
    end)
end

local function OnDruidGossipSelect(event, player, object, sender, intid, code)
    if not IsAllowedDruid(player) then return end
    local guid = player:GetGUIDLow()

    -- Возврат в главное меню
    if intid == 999 then
        BuildDruidMorphMenu(player)
        return
    end

	    -- Сброс конкретной выбранной формы из подменю (независимо от того, в какой форме игрок сейчас)
    if intid == 997 then
        local chosenForm = selectedFormMenu[guid]
        if not chosenForm then
            BuildDruidMorphMenu(player)
            return
        end

        if activeMorphs[guid] then
            activeMorphs[guid][chosenForm] = nil
        end

        CharDBExecute(string.format(
            "UPDATE `character_morphs` SET `active` = 0 WHERE `guid` = %d AND `form` = %d",
            guid, chosenForm
        ))

        -- Если друид прямо сейчас стоит в этой форме — возвращаем её родную модель
        if GetCurrentDruidForm(player) == chosenForm then
            player:SetScale(1.0)
            local auras = virtualFormAuras[chosenForm]
            if auras then
                for _, auraId in ipairs(auras) do
                    if player:HasAura(auraId) then
                        player:RemoveAura(auraId)
                        player:AddAura(auraId, player)
                        break
                    end
                end
            end
        end

        player:SendBroadcastMessage(string.format(
            "|cff00ff00[Облики друида]: Для «%s» установлен стандартный облик.|r",
            formNames[chosenForm] or "формы"
        ))
        BuildDruidMorphMenu(player)
        return
    end

    -- Сброс облика текущей формы
    -- Полный сброс обликов всех форм (работает из любого состояния)
    if intid == 998 then
        local curForm = GetCurrentDruidForm(player)
        activeMorphs[guid] = {}

        CharDBExecute(string.format(
            "UPDATE `character_morphs` SET `active` = 0 WHERE `guid` = %d AND `form` BETWEEN 201 AND 207",
            guid
        ))

        player:SetScale(1.0)

        -- Если персонаж прямо сейчас стоит в боевой форме — возвращаем ей стандартную модель
        if curForm and virtualFormAuras[curForm] then
            for _, auraId in ipairs(virtualFormAuras[curForm]) do
                if player:HasAura(auraId) then
                    player:RemoveAura(auraId)
                    player:AddAura(auraId, player)
                    break
                end
            end
        end

        player:SendBroadcastMessage("|cff00ff00[Облики друида]: Все кастомные облики сброшены.|r")
        BuildDruidMorphMenu(player)
        return
    end



    -- Пагинация (900000+)
    if intid >= 900000 then
        local formId = math.floor((intid - 900000) / 1000)
        local page   = intid - 900000 - (formId * 1000)
        selectedFormMenu[guid] = formId
        ShowDruidMorphsPage(player, formId, page)
        return
    end

    -- Выбор вкладки формы (201 - 204)
    if formNames[intid] then
        selectedFormMenu[guid] = intid
        ShowDruidMorphsPage(player, intid, 1)
        return
    end

    -- Выбор конкретной модели (DisplayID или NO_MODEL_MOONKIN / NO_MODEL_TREE)
    local chosenForm = selectedFormMenu[guid]
    if not chosenForm then
        BuildDruidMorphMenu(player)
        return
    end

    if not activeMorphs[guid] then
        activeMorphs[guid] = {}
    end
    activeMorphs[guid][chosenForm] = intid

    -- Если выбран режим "Без модели", гарантируем наличие технической записи в БД
    if intid == NO_MODEL_MOONKIN or intid == NO_MODEL_TREE then
        CharDBExecute(string.format(
            "REPLACE INTO `character_morphs` (`guid`, `name`, `id`, `form`, `active`) VALUES (%d, 'Облик персонажа', %d, %d, 1)",
            guid, intid, chosenForm
        ))
    end

    CharDBExecute(string.format(
        "UPDATE `character_morphs` SET `active` = (`id` = %d) WHERE `guid` = %d AND `form` = %d",
        intid, guid, chosenForm
    ))

    -- Если друид прямо сейчас в этой форме — применяем модель мгновенно
    if GetCurrentDruidForm(player) == chosenForm then
        ApplyDruidMorph(player)
    end

    player:SendBroadcastMessage(string.format(
        "|cff00ff00[Облики друида]: Облик для «%s» обновлен.|r",
        formNames[chosenForm] or "формы"
    ))
    BuildDruidMorphMenu(player)
end

-- ============================================================================
-- КОМАНДЫ (#form, .form, !form)
-- ============================================================================
local function OpenMenuIfDruid(player)
    if IsAllowedDruid(player) then
        BuildDruidMorphMenu(player)
    else
        player:SendBroadcastMessage("|cffff4040Команда доступна только друидам.|r")
    end
end

local function OnDruidCommand(event, player, cmd)
    if cmd:lower() == "form" then
        OpenMenuIfDruid(player)
        return false
    end
end

local function OnDruidChat(event, player, msg)
    if msg:lower() == "#form" then
        OpenMenuIfDruid(player)
        return false
    end
end

-- ============================================================================
-- КЭШ ПРИ ВХОДЕ, ВЫХОДЕ И RELOAD
-- ============================================================================
local function LoadDruidCache(player)
    if not IsAllowedDruid(player) then return end

    local guid = player:GetGUIDLow()
    local name = player:GetName()
    local query = string.format(
        "SELECT `id`, `form`, `active` FROM `character_morphs` WHERE `guid` = %d AND `form` BETWEEN 201 AND 207",
        guid
    )

    CharDBQueryAsync(query, function(res)
        local p = GetPlayerByName(name)
        if not p or not p:IsInWorld() then return end

        activeMorphs[guid]  = {}
        unlockedCache[guid] = {}

        if res then
            repeat
                local id, form, act = res:GetUInt32(0), res:GetUInt32(1), res:GetUInt32(2)
                unlockedCache[guid][id] = true
                if act == 1 then
                    activeMorphs[guid][form] = id
                end
            until not res:NextRow()
        end

        ApplyDruidMorph(p)
    end)
end

local function OnDruidReload()
    for _, p in ipairs(GetPlayersInWorld()) do
        LoadDruidCache(p)
    end
end

local function OnDruidLogout(event, player)
    local guid = player:GetGUIDLow()
    allowedDruidCache[guid] = nil
    activeMorphs[guid]      = nil
    unlockedCache[guid]     = nil
    selectedFormMenu[guid]  = nil
end

-- ============================================================================
-- РЕГИСТРАЦИЯ СОБЫТИЙ
-- ============================================================================
RegisterPlayerEvent(3, function(_, p)
    if IsAllowedDruid(p) then
        LoadDruidCache(p)
        p:SendBroadcastMessage("|cff00ff00[Облики друида]: Используйте #form, .form или !form для настройки обликов.|r")
    end
end)
RegisterPlayerEvent(4,  OnDruidLogout)
RegisterPlayerEvent(5,  OnDruidSpellCast)
RegisterPlayerEvent(7,  OnDruidKillCreature)
RegisterPlayerEvent(18, OnDruidChat)
RegisterPlayerEvent(28, OnDruidMapChange)
RegisterPlayerEvent(42, OnDruidCommand)
RegisterServerEvent(33, OnDruidReload)

RegisterPlayerGossipEvent(GOSSIP_MENU_ID, 2, OnDruidGossipSelect)

print(">> [LUA] Druid Morpher Loaded.")
