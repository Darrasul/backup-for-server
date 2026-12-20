local DK_CLASS_ID, GHOUL_MENU_ID, GHOUL_FORM_ID, GHOUL_PET_ID = 6, 102, 301, 26125
local ghoulActive, ghoulUnlocked, dkAllowed = {}, {}, {}

local ghoulDisplayList = {
 [1693] = true, -- Мясник
 [7890] = true, -- Демоническая собака (фиолет)
 [7854] = true, -- Горгулья
 [10275] = true, -- Песчанный брут (редкий из катакомб ВЧЗ)
 [10070] = true, -- Сестра горя
 [5231] = true, -- Солдат плети
 [10954] = true, -- Солдат плети
 }
local ghoulScaleList   = {
 [1693] = 1.0, -- Мясник
 [7890] = 1.0, -- Демоническая собака (фиолет)
 [7854] = 0.5, -- Горгулья
 [10275] = 1.0, -- Песчанный брут (редкий из катакомб ВЧЗ)
 [10070] = 1.2, -- Сестра горя
 [5231] = 1.0, -- Солдат плети
 }

local ghoulWeaponList = {
    [5231] = {753, 1201}, -- Пример парного оружия: {правая_рука, левая_рука}
    [10954] = 17710,
    -- [displayId] = itemId,
	-- [displayId] = {правая_рука, левая_рука},
}

local function CheckDkAccess(plr)
    if not plr or plr:GetClass() ~= DK_CLASS_ID then return false end
    local id = plr:GetGUIDLow()
    if dkAllowed[id] ~= nil then return dkAllowed[id] end
    local acc = string.upper(plr:GetAccountName() or "")
    dkAllowed[id] = (string.sub(acc, 1, 6) ~= "RNDBOT")
    return dkAllowed[id]
end

local function ApplyGhoulModel(pet, dispId)
    if not pet or not dispId then return end
    pet:SetDisplayId(dispId)
    pet:SetScale(ghoulScaleList[dispId] or 1.0)

    local wep = ghoulWeaponList[dispId]
    if wep then
        local mainHand, offHand = 0, 0
        if type(wep) == "table" then
            mainHand = wep[1] or 0
            offHand = wep[2] or 0
        elseif type(wep) == "number" then
            mainHand = wep
        end

        if pet.SetEquipmentSlots then
            pet:SetEquipmentSlots(mainHand, offHand, 0)
        else
            pet:SetUInt32Value(56, mainHand)
            pet:SetUInt32Value(57, offHand)
        end
    end
end


local function GetActiveGhoul(plr)
    local petGUID = plr and plr:GetPetGUID()
    if not petGUID then return nil end
    local nearbyUnits = plr:GetCreaturesInRange(100)
    for _, unit in ipairs(nearbyUnits) do
        if unit:GetGUID() == petGUID then
            return unit
        end
    end
    return nil
end


local function OnGhoulAddedToWorld(event, plr, pet)
    if not pet or not CheckDkAccess(plr) then return end
    if pet:GetEntry() ~= GHOUL_PET_ID and pet:GetCreatureFamily() ~= 40 then return end

    local id = plr:GetGUIDLow()
    if ghoulActive[id] then
        ApplyGhoulModel(pet, ghoulActive[id])
        return
    end

    local pName, petGuid = plr:GetName(), pet:GetGUID()
    local sql = string.format("SELECT id FROM character_morphs WHERE guid = %d AND form = %d AND active = 1 LIMIT 1", id, GHOUL_FORM_ID)
    CharDBQueryAsync(sql, function(res)
        if not res then return end
        local dispId = res:GetUInt32(0)
        ghoulActive[id] = dispId
        local livePlr = GetPlayerByName(pName)
        local map = livePlr and livePlr:IsInWorld() and livePlr:GetMap()
        local obj = map and map:GetWorldObject(petGuid)
        if obj and obj:ToCreature() then
            ApplyGhoulModel(obj:ToCreature(), dispId)
        end
    end)
end

local function OnDkKillCreature(event, plr, creature)
    if not creature or not CheckDkAccess(plr) then return end
    local dispId = creature:GetDisplayId()
    if not ghoulDisplayList[dispId] then return end

    local id = plr:GetGUIDLow()
    if not ghoulUnlocked[id] then ghoulUnlocked[id] = {} end
    if ghoulUnlocked[id][dispId] then return end

    local cName = creature:GetName()
    local escName = string.gsub(cName, "'", "''")
    local sql = string.format("REPLACE INTO `character_morphs` (`guid`, `name`, `id`, `form`, `active`) VALUES (%d, '%s', %d, %d, 0)", id, escName, dispId, GHOUL_FORM_ID)
    CharDBExecute(sql)

    ghoulUnlocked[id][dispId] = true
    plr:SendBroadcastMessage(string.format("|cff00ff00[Облики вурдалака]: Вы поглотили сущность «%s»!|r", cName))
end

local function ShowGhoulMenuPage(plr, page)
    if not CheckDkAccess(plr) then return end
    local id, pName, perPage = plr:GetGUIDLow(), plr:GetName(), 10
    local sql = string.format("SELECT `name`, `id` FROM `character_morphs` WHERE `guid` = %d AND `form` = %d", id, GHOUL_FORM_ID)

    CharDBQueryAsync(sql, function(rows)
        local livePlr = GetPlayerByName(pName)
        if not livePlr or not livePlr:IsInWorld() then return end

        livePlr:GossipClearMenu()
        if page == 1 then
            livePlr:GossipMenuAddItem(0, "[Стандартный облик вурдалака]", 0, 997)
        end

        local list = {}
        if rows then
            repeat
                table.insert(list, { title = rows:GetString(0), model = rows:GetUInt32(1) })
            until not rows:NextRow()
            table.sort(list, function(a, b) return a.title < b.title end)
        end

        local first = (page - 1) * perPage + 1
        local last = math.min(first + perPage - 1, #list)
        local seen = {}

        for i = first, last do
            local item = list[i]
            local label = item.title
            seen[label] = (seen[label] or 0) + 1
            if seen[label] > 1 then label = label .. " (" .. seen[label] .. ")" end
            livePlr:GossipMenuAddItem(0, label, 0, item.model)
        end

        if page > 1 then livePlr:GossipMenuAddItem(4, "<- Назад", 0, 900000 + page - 1) end
        if last < #list then livePlr:GossipMenuAddItem(4, "Вперед ->", 0, 900000 + page + 1) end

        livePlr:GossipSendMenu(1, livePlr, GHOUL_MENU_ID)
    end)
end

local function OnGhoulGossipSelect(event, plr, obj, sender, intid, code)
    if not CheckDkAccess(plr) then return end
    local id = plr:GetGUIDLow()
    local pet = GetActiveGhoul(plr)

    if intid == 997 then
        ghoulActive[id] = nil
        CharDBExecute(string.format("UPDATE `character_morphs` SET `active` = 0 WHERE `guid` = %d AND `form` = %d", id, GHOUL_FORM_ID))
        if pet then
            pet:DeMorph()
            pet:SetScale(1.0)
            if pet.SetEquipmentSlots then
                pet:SetEquipmentSlots(0, 0, 0)
            else
                pet:SetUInt32Value(56, 0)
                pet:SetUInt32Value(57, 0)
            end
        end

        plr:SendBroadcastMessage("|cff00ff00[Облики вурдалака]: Установлен стандартный облик.|r")
        ShowGhoulMenuPage(plr, 1)
        return
    end

    if intid >= 900000 then
        ShowGhoulMenuPage(plr, intid - 900000)
        return
    end

    ghoulActive[id] = intid
    CharDBExecute(string.format("UPDATE `character_morphs` SET `active` = (`id` = %d) WHERE `guid` = %d AND `form` = %d", intid, id, GHOUL_FORM_ID))
    if pet then
        ApplyGhoulModel(pet, intid)
    end
    plr:SendBroadcastMessage("|cff00ff00[Облики вурдалака]: Облик обновлен.|r")
    ShowGhoulMenuPage(plr, 1)
end

local function OpenGhoulMenu(plr)
    if CheckDkAccess(plr) then ShowGhoulMenuPage(plr, 1)
    else plr:SendBroadcastMessage("|cffff4040Команда доступна только Рыцарям Смерти.|r") end
end

local function OnGhoulCmd(e, plr, cmd)
    if cmd:lower() == "ghoul" then OpenGhoulMenu(plr) return false end
end

local function OnGhoulChat(e, plr, msg)
    if msg:lower() == "#ghoul" then OpenGhoulMenu(plr) return false end
end

local function LoadGhoulCache(plr)
    if not CheckDkAccess(plr) then return end
    local id, name = plr:GetGUIDLow(), plr:GetName()
    local sql = string.format("SELECT `id`, `active` FROM `character_morphs` WHERE `guid` = %d AND `form` = %d", id, GHOUL_FORM_ID)
    CharDBQueryAsync(sql, function(res)
        local p = GetPlayerByName(name)
        if not p or not p:IsInWorld() then return end
        ghoulActive[id], ghoulUnlocked[id] = nil, {}
        if res then
            repeat
                local dispId, act = res:GetUInt32(0), res:GetUInt32(1)
                ghoulUnlocked[id][dispId] = true
                if act == 1 then ghoulActive[id] = dispId end
            until not res:NextRow()
        end
        local pet = GetActiveGhoul(p)
        if pet and ghoulActive[id] then
            ApplyGhoulModel(pet, ghoulActive[id])
        end
    end)
end

local function OnGhoulLogout(e, plr)
    local id = plr:GetGUIDLow()
    dkAllowed[id], ghoulActive[id], ghoulUnlocked[id] = nil, nil, nil
end

RegisterPlayerEvent(3, function(_, p)
    if CheckDkAccess(p) then
        LoadGhoulCache(p)
        p:SendBroadcastMessage("|cff00ff00[Облики вурдалака]: Используйте #ghoul, .ghoul или !ghoul для настройки.|r")
    end
end)

RegisterPlayerEvent(4, OnGhoulLogout)
RegisterPlayerEvent(7, OnDkKillCreature)
RegisterPlayerEvent(18, OnGhoulChat)
RegisterPlayerEvent(42, OnGhoulCmd)
RegisterPlayerEvent(43, OnGhoulAddedToWorld)
RegisterServerEvent(33, function() for _, p in ipairs(GetPlayersInWorld()) do LoadGhoulCache(p) end end)
RegisterPlayerGossipEvent(GHOUL_MENU_ID, 2, OnGhoulGossipSelect)

print(">> [LUA] Ghoul Morpher Loaded.")
