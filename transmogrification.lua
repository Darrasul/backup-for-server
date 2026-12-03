-- ╔════════════════════════════════════════════════════════════════════════╗
-- ║           Transmog System Eluna Script by DanielTheDeveloper           ║
-- ╚════════════════════════════════════════════════════════════════════════╝
--
--                        ╔══════════════════════════╗
-- ╔══════════════════════║ Transmog System Settings ║══════════════════════╗
-- ║                      ╚══════════════════════════╝                      ║
-- ║ Automatically adds transmog appearances to the players account-wide    ║
-- ║ transmog collection when they equip an item for the first time.        ║
-- ║                                                                        ║
-- ║ It is recommended to leave this option enabled.                        ║
-- ╟────────────────────────────────────────────────────────────────────────╢
      local ADD_NEWLY_EQUIPPED_ITEMS_TO_THE_TRANSMOG_LIST = true          --║
-- ╟────────────────────────────────────────────────────────────────────────╢
-- ║                                                                        ║
-- ║ Automatically adds transmog appearances to the players account-wide    ║
-- ║ transmog collection when they loot an item for the first time.         ║
-- ║                                                                        ║
-- ║ It is recommended to leave this option disabled as it creates the      ║
-- ║ potential for a more healthy transmog economy to exist inside the      ║
-- ║ auction house.                                                         ║
-- ╟────────────────────────────────────────────────────────────────────────╢
      local ADD_NEWLY_LOOTED_ITEMS_TO_THE_TRANSMOG_LIST = true            --║
-- ╟────────────────────────────────────────────────────────────────────────╢
-- ║                                                                        ║
-- ║ Automatically adds all applicable quest reward items as transmog       ║
-- ║ appearances to the players account-wide transmog collection when       ║
-- ║ completing a quest, regardless of which quest reward the player        ║
-- ║ actually decided to select.                                            ║
-- ║                                                                        ║
-- ║ It is recommended to leave this option enabled as it eliminates the    ║
-- ║ dilemma of deciding between a potential transmog appearance or gear    ║
-- ║ that is useful for the character.                                      ║
-- ╟────────────────────────────────────────────────────────────────────────╢
      local ADD_QUEST_REWARD_ITEMS_TO_THE_TRANSMOG_LIST = true            --║
-- ╟────────────────────────────────────────────────────────────────────────╢
-- ║                                                                        ║
-- ║ Restricts armor transmog appearances to items made up of the same      ║
-- ║ material. As an example, with this option enabled, cloth chest pieces  ║
-- ║ can only be transmogrified to appear as other cloth chest pieces.      ║
-- ║ When this option is disabled, cloth chest pieces can be                ║
-- ║ transmogrified to appear as a cloth, leather, mail, or plate chest     ║
-- ║ piece.                                                                 ║
-- ║                                                                        ║
-- ║ It is recommended to leave this option enabled as it leaves the        ║
-- ║ class fantasy intact.                                                  ║
-- ╟────────────────────────────────────────────────────────────────────────╢
      local RESTRICT_ARMOR_TRANSMOG_TO_SIMILAR_MATERIALS = false          --║
-- ╟────────────────────────────────────────────────────────────────────────╢
-- ║                                                                        ║
-- ║ Restricts weapon transmog appearances to the same weapon. As an        ║
-- ║ example, with this option enabled, two-handed swords can only be       ║
-- ║ transmogrified to appear as other two-handed swords. When this option  ║
-- ║ is disabled, two-handed swords can be transmogrified to appear as a    ║
-- ║ one-handed sword, staff, polearm, fishing pole, etc.                   ║
-- ║                                                                        ║
-- ║ It is recommended to leave this option enabled as it leaves the        ║
-- ║ class fantasy intact.                                                  ║
-- ╟────────────────────────────────────────────────────────────────────────╢
      local RESTRICT_WEAPON_TRANSMOG_TO_SIMILAR_WEAPONS = false           --║
-- ╚════════════════════════════════════════════════════════════════════════╝

local AIO = AIO or require("AIO")
local TransmogrificationHandler = AIO.AddHandlers("TransmogrificationServer", {})

local SLOTS = 6
local CALC = 281
local PLAYER_VISIBLE_ITEM_1_ENTRYID = 283  -- Head
local PLAYER_VISIBLE_ITEM_3_ENTRYID = 287  -- Shoulder
local PLAYER_VISIBLE_ITEM_4_ENTRYID = 289  -- Shirt
local PLAYER_VISIBLE_ITEM_5_ENTRYID = 291  -- Chest
local PLAYER_VISIBLE_ITEM_6_ENTRYID = 293  -- Waist
local PLAYER_VISIBLE_ITEM_7_ENTRYID = 295  -- Legs
local PLAYER_VISIBLE_ITEM_8_ENTRYID = 297  -- Feet
local PLAYER_VISIBLE_ITEM_9_ENTRYID = 299  -- Wrist
local PLAYER_VISIBLE_ITEM_10_ENTRYID = 301 -- Hands
local PLAYER_VISIBLE_ITEM_15_ENTRYID = 311 -- Back
local PLAYER_VISIBLE_ITEM_16_ENTRYID = 313 -- Main
local PLAYER_VISIBLE_ITEM_17_ENTRYID = 315 -- Off
local PLAYER_VISIBLE_ITEM_18_ENTRYID = 317 -- Ranged
local PLAYER_VISIBLE_ITEM_19_ENTRYID = 319 -- Tabard
local UNUSABLE_INVENTORY_TYPES = {[2] = true, [11] = true, [12] = true, [18] = true, [24] = true, [27] = true, [28] = true}

-- Настройки (если они были в начале вашего скрипта, оставьте их тут)
local RESTRICT_ARMOR_TRANSMOG_TO_SIMILAR_MATERIALS = true
local RESTRICT_WEAPON_TRANSMOG_TO_SIMILAR_WEAPONS = true
local ADD_NEWLY_LOOTED_ITEMS_TO_THE_TRANSMOG_LIST = true

local localeMessages = {
	LOOT_ITEM_LOCALE = {
		[0] = " has been added to your appearance collection.",
		[3] = " wurde deiner Transmog-Sammlung hinzugefügt.",
	}
}

local function GetLocalizedMessage(messageID, locale, ...)
	 local message = localeMessages[messageID][locale] or localeMessages[messageID][0]
	 if select("#", ...) > 0 then
		  return string.format(message, ...)
	 end
	 return message
end

function Transmog_CalculateSlot(slot)
	if (slot == 0) then
		slot = 1
	elseif (slot >= 2) then
		slot = slot + 1
	end
	return CALC + (slot * 2);
end

function Transmog_CalculateSlotReverse(slot)
	local reverseSlot = (slot - CALC) / 2
	if (reverseSlot == 1) then
		return 0;
	end
	return reverseSlot;
end

-- ============================================================================
-- ОПТИМИЗИРОВАННАЯ ФУНКЦИЯ ОБНОВЛЕНИЯ ВНЕШНОСТИ (ДЛЯ ВСЕХ)
-- ============================================================================
local function ApplyPlayerOrBotTransmog(player)
	if not player or not player:IsInWorld() then return end
	local playerGUID = player:GetGUIDLow()
	
	local slotCheckMapping = {
		[PLAYER_VISIBLE_ITEM_1_ENTRYID]  = 0,  -- Head
		[PLAYER_VISIBLE_ITEM_3_ENTRYID]  = 2,  -- Shoulder
		[PLAYER_VISIBLE_ITEM_4_ENTRYID]  = 3,  -- Shirt
		[PLAYER_VISIBLE_ITEM_5_ENTRYID]  = 4,  -- Chest
		[PLAYER_VISIBLE_ITEM_6_ENTRYID]  = 5,  -- Waist
		[PLAYER_VISIBLE_ITEM_7_ENTRYID]  = 6,  -- Legs
		[PLAYER_VISIBLE_ITEM_8_ENTRYID]  = 7,  -- Feet
		[PLAYER_VISIBLE_ITEM_9_ENTRYID]  = 8,  -- Wrist
		[PLAYER_VISIBLE_ITEM_10_ENTRYID] = 9,  -- Hands
		[PLAYER_VISIBLE_ITEM_15_ENTRYID] = 14, -- Back
		[PLAYER_VISIBLE_ITEM_16_ENTRYID] = 15, -- Main Hand
		[PLAYER_VISIBLE_ITEM_17_ENTRYID] = 16, -- Off Hand
		[PLAYER_VISIBLE_ITEM_18_ENTRYID] = 17, -- Ranged
		[PLAYER_VISIBLE_ITEM_19_ENTRYID] = 19  -- Tabard
	}

	local query = CharDBQuery("SELECT slot, item FROM character_transmog WHERE player_guid = " .. playerGUID)
	if query then
		repeat
			local displaySlot = query:GetUInt32(0)
			local itemEntry = query:GetUInt32(1)
			local equipSlot = slotCheckMapping[displaySlot]

			-- СЦЕНАРИЙ А: В базе записана единица (наш маркер намеренного СКРЫТИЯ вещи)
			if itemEntry == 1 then
				-- Чтобы вещь стала абсолютно невидимой в клиенте WoW 3.3.5a, 
				-- сервер должен передать в UpdateField значение 0.
				itemEntry = 0 

			-- СЦЕНАРИЙ Б: В базе NULL или 0 (трансмог просто не настроен для этого слота)
			elseif itemEntry == nil or itemEntry == 0 then
				-- Показываем оригинальную PvE-вещь, которая сейчас надета на персонажа
				if equipSlot then
					local realItem = player:GetItemByPos(255, equipSlot)
					if realItem then 
						itemEntry = realItem:GetEntry() 
					else 
						itemEntry = 0 
					end
				else 
					itemEntry = 0 
				end
			end
			
			-- Записываем итоговый ID в структуру отображения персонажа
			player:SetUInt32Value(displaySlot, itemEntry)
		until not query:NextRow()
		
		-- Рассылаем пакеты обновления внешности в игровой мир
		player:SetPhaseMask(player:GetPhaseMask(), true)
	end
end




function Transmog_OnCharacterCreate(event, player)
	local playerGUID = player:GetGUIDLow()
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_1_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_3_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_4_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_5_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_6_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_7_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_8_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_9_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_10_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_15_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_16_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_17_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_18_ENTRYID .. "', NULL, '');")
	CharDBQuery("INSERT IGNORE INTO `character_transmog` (`player_guid`, `slot`, `item`, `real_item`) VALUES (" .. playerGUID .. ", '" .. PLAYER_VISIBLE_ITEM_19_ENTRYID .. "', NULL, '');")
end

function Transmog_OnCharacterDelete(event, guid)
	CharDBQuery("DELETE FROM character_transmog WHERE player_guid = " .. guid)
end

function Transmog_OnCharacterLogin(event, player)
	local playerGUID = player:GetGUIDLow()
	local playerExistsQuery = CharDBQuery("SELECT COUNT(*) FROM character_transmog WHERE player_guid = " .. playerGUID .. ";")
	local playerExists = playerExistsQuery and playerExistsQuery:GetUInt32(0) > 0
	if not playerExists then
		Transmog_OnCharacterCreate(event, player)
	end
	-- Накатываем внешний вид при логине
	ApplyPlayerOrBotTransmog(player)
end

-- Хук на появление любого персонажа/бота на карте (Решает проблему №3)
local function Transmog_OnMapChange(event, player)
	ApplyPlayerOrBotTransmog(player)
end

function TransmogrificationHandler.LootItemLocale(player, item, count, locale)
	local accountGUID = player:GetAccountId()
	if player.IsBot and player:IsBot() then return end
	if not player or not player:IsInWorld() then return end
	local itemID, itemTemplate
	
	if type(item) == "number" then
		itemID = item
		itemTemplate = GetItemTemplate(itemID)
	else
		itemTemplate = item:GetItemTemplate()
		itemID = itemTemplate:GetItemId()
	end
	
	if not itemTemplate then return end
	local inventoryType = itemTemplate:GetInventoryType()
	local inventorySubType = itemTemplate:GetSubClass()
	local class = itemTemplate:GetClass()

	if (class == 2 or class == 4) and not UNUSABLE_INVENTORY_TYPES[inventoryType] then
		local countQuery = AuthDBQuery("SELECT COUNT(*) FROM account_transmog WHERE account_id = " .. accountGUID .. " AND unlocked_item_id = " .. itemID .. ";")
		local count = countQuery and countQuery:GetUInt32(0) or 0
		local isNewTransmog = (count == 0)
		
		local displayID = itemTemplate:GetDisplayId()
		local displayExistsQuery = AuthDBQuery("SELECT COUNT(*) FROM account_transmog WHERE account_id = " .. accountGUID .. " AND display_id = " .. displayID .. ";")
		local displayExists = displayExistsQuery and displayExistsQuery:GetUInt32(0) > 0
		
		if isNewTransmog and not displayExists then
			local itemName = itemTemplate:GetName()
			local locItemName = itemTemplate:GetName(locale)
			local itemQuality = itemTemplate:GetQuality()
			
			itemName = itemName:gsub("'", "''")
			AuthDBQuery("INSERT IGNORE INTO `account_transmog` (`account_id`, `unlocked_item_id`, `inventory_type`, `inventory_subtype`,`display_id`, `item_name`) VALUES (" .. accountGUID .. ", " .. itemID .. ", " .. inventoryType .. ", " .. inventorySubType .. ", " .. displayID .. ", '" .. itemName .. "');")
			
			if locItemName == nil then locItemName = itemTemplate:GetName(0) end
			local qualityColors = {
				[0] = "|cff9d9d9d", [1] = "|cffffffff", [2] = "|cff1eff00",
				[3] = "|cff0070dd", [4] = "|cffa335ee", [5] = "|cffff8000", [6] = "|cffe6cc80"
			}
			local colorCode = qualityColors[itemQuality] or "|cffffffff"
			local itemLink = "|Hitem:" .. itemID .. ":0:0:0:0:0:0:0:0|h" .. colorCode .. "[" .. locItemName .. "]|r|h|r"
			player:SendBroadcastMessage(itemLink .. GetLocalizedMessage("LOOT_ITEM_LOCALE", locale))
		end
	end
end

function GetDisplaySlotForEquipmentSlot(equipSlot)
	local slotMapping = {
		[0] = PLAYER_VISIBLE_ITEM_1_ENTRYID,   -- Head
		[2] = PLAYER_VISIBLE_ITEM_3_ENTRYID,   -- Shoulder
		[3] = PLAYER_VISIBLE_ITEM_4_ENTRYID,   -- Shirt
		[4] = PLAYER_VISIBLE_ITEM_5_ENTRYID,   -- Chest
		[5] = PLAYER_VISIBLE_ITEM_6_ENTRYID,   -- Waist
		[6] = PLAYER_VISIBLE_ITEM_7_ENTRYID,   -- Legs
		[7] = PLAYER_VISIBLE_ITEM_8_ENTRYID,   -- Feet
		[8] = PLAYER_VISIBLE_ITEM_9_ENTRYID,   -- Wrist
		[9] = PLAYER_VISIBLE_ITEM_10_ENTRYID,  -- Hands
		[14] = PLAYER_VISIBLE_ITEM_15_ENTRYID, -- Back
		[15] = PLAYER_VISIBLE_ITEM_16_ENTRYID, -- Main Hand
		[16] = PLAYER_VISIBLE_ITEM_17_ENTRYID, -- Off Hand
		[17] = PLAYER_VISIBLE_ITEM_18_ENTRYID, -- Ranged
		[19] = PLAYER_VISIBLE_ITEM_19_ENTRYID  -- Tabard
	}
	return slotMapping[equipSlot]
end

-- ============================================================================
-- НАПОЛНЕНИЕ МЕНЮ ИКОНКАМИ (ИСПРАВЛЕННЫЙ МАССИВ ДЛЯ КЛИЕНТА)
-- ============================================================================
function TransmogrificationHandler.SetSearchCurrentSlotItemIDs(player, slot, page, search)
	if (search == nil) then search = "" end
	search = search:gsub("[%'`&\"]", "%%")

	-- ИСПРАВЛЕНИЕ: Если в поиск попал дефолтный плейсхолдер аддона, принудительно очищаем его
	if string.find(search, "Filter Item Appearance") or string.find(search, "Фильтр") then
		search = ""
	end

	local inventoryTypesMapping = {
		[PLAYER_VISIBLE_ITEM_1_ENTRYID] = "= 1",
		[PLAYER_VISIBLE_ITEM_3_ENTRYID] = "= 3",
		[PLAYER_VISIBLE_ITEM_4_ENTRYID] = "= 4",
		[PLAYER_VISIBLE_ITEM_5_ENTRYID] = "IN (5, 20)",
		[PLAYER_VISIBLE_ITEM_6_ENTRYID] = "= 6",
		[PLAYER_VISIBLE_ITEM_7_ENTRYID] = "= 7",
		[PLAYER_VISIBLE_ITEM_8_ENTRYID] = "= 8",
		[PLAYER_VISIBLE_ITEM_9_ENTRYID] = "= 9",
		[PLAYER_VISIBLE_ITEM_10_ENTRYID] = "= 10",
		[PLAYER_VISIBLE_ITEM_15_ENTRYID] = "= 16",
		[PLAYER_VISIBLE_ITEM_16_ENTRYID] = "IN (13, 17, 21)",
		[PLAYER_VISIBLE_ITEM_17_ENTRYID] = "IN (13, 17, 22, 23, 14)",
		[PLAYER_VISIBLE_ITEM_18_ENTRYID] = "IN (15, 25, 26)",
		[PLAYER_VISIBLE_ITEM_19_ENTRYID] = "= 19"
	}

	local inventoryTypes = inventoryTypesMapping[slot]
	if not inventoryTypes then 
		AIO.Handle(player, "TransmogrificationServer", "InitTab", {}, page, false)
		return 
	end

	local pageOffset = (page > 1) and (SLOTS * (page - 1)) or 0
	local queryConditions = "account_id = " .. player:GetAccountId() .. " AND inventory_type " .. inventoryTypes
	
	-- if search ~= "" then
		-- queryConditions = queryConditions .. " AND (display_id LIKE '%" .. search .. "%' OR item_name LIKE '%" .. search .. "%')"
	-- end
    if search ~= "" then
        local fClass, fSubClass = string.match(search, "^FILTER:(%d+):(%d+)$")
        if fClass and fSubClass then
            fClass = tonumber(fClass)
            fSubClass = tonumber(fSubClass)
            
            if fClass == 4 and fSubClass == 6 then
                -- Щиты (inventory_type = 14)
                queryConditions = queryConditions .. " AND inventory_type = 14 AND inventory_subtype = 6"
            elseif fClass == 4 and fSubClass == 0 then
                -- Предметы для левой руки / книги / сферы (inventory_type = 23)
                queryConditions = queryConditions .. " AND inventory_type = 23 AND inventory_subtype = 0"
            elseif fClass == 4 then
                -- Броня (Ткань=1, Кожа=2, Кольчуга=3, Латы=4) - исключаем щиты и оффхенды
                queryConditions = queryConditions .. " AND inventory_type NOT IN (14, 23) AND inventory_subtype = " .. fSubClass
            elseif fClass == 2 then
                -- Оружие (исключаем щиты=14 и предметы для левой руки=23, чтобы не пересекались по subclass)
                queryConditions = queryConditions .. " AND inventory_type NOT IN (14, 23) AND inventory_subtype = " .. fSubClass
            end
        else
            -- Обычный текстовый поиск (если понадобится)
            queryConditions = queryConditions .. " AND (display_id LIKE '%" .. search .. "%' OR item_name LIKE '%" .. search .. "%')"
        end
    end

	local countResult = AuthDBQuery(string.format("SELECT COUNT(unlocked_item_id) FROM account_transmog WHERE %s;", queryConditions))
	local totalTransmogs = countResult and countResult:GetUInt32(0) or 0

	if totalTransmogs == 0 then
		AIO.Handle(player, "TransmogrificationServer", "InitTab", {}, page, false)
		return
	end

	local hasMorePages = (totalTransmogs > SLOTS * page)
	local transmogs = AuthDBQuery(string.format("SELECT unlocked_item_id FROM account_transmog WHERE %s LIMIT %d OFFSET %d;", queryConditions, SLOTS, pageOffset))
	
	-- Сбор плоского массива для клиента
	local currentSlotItemIDs = {}
	local index = 1
	if transmogs then
		repeat
			local itemID = transmogs:GetUInt32(0)
			if itemID and itemID > 0 then
				currentSlotItemIDs[index] = itemID
				index = index + 1
			end
		until not transmogs:NextRow()
	end

	-- Отправляем строго на оригинальный клиентский хэндлер аддона "InitTab"
	AIO.Handle(player, "TransmogrificationServer", "InitTab", currentSlotItemIDs, page, hasMorePages)
end

function TransmogrificationHandler.SetEquipmentTransmogInfo(player, slot, currentSlotTooltip)
	local playerGUID = player:GetGUIDLow()
	local transmog = CharDBQuery("SELECT COUNT(item) FROM character_transmog WHERE player_guid = "..playerGUID.." AND slot = '"..slot.. "';")
	if (transmog == nil) then return end
	if (transmog:GetUInt32(0) ~= 0) then
		AIO.Handle(player, "TransmogrificationServer", "SetEquipmentTransmogInfoClient", currentSlotTooltip)
	end
end

function TransmogrificationHandler.GetItemsWithSameAppearance(player, itemID)
	local displayIDResult = WorldDBQuery("SELECT displayid FROM item_template WHERE entry = " .. itemID .. ";")
	if not displayIDResult then return end
	local displayID = displayIDResult:GetUInt32(0)
	
	local matchingItemsResult = WorldDBQuery("SELECT entry FROM item_template WHERE displayid = " .. displayID .. ";")
	if not matchingItemsResult then return end
	
	local matchingItems = {}
	for i = 1, matchingItemsResult:GetRowCount() do
		local currentRow = matchingItemsResult:GetRow()
		table.insert(matchingItems, currentRow["entry"])
		matchingItemsResult:NextRow()
	end
	AIO.Handle(player, "TransmogrificationServer", "ReceiveMatchingAppearances", itemID, matchingItems)
end

function TransmogrificationHandler.SendCollectedTransmogItemIDs(player)
	local accountGUID = player:GetAccountId()
	local displayIDsResult = AuthDBQuery("SELECT DISTINCT display_id FROM account_transmog WHERE account_id = " .. accountGUID .. ";")
	if not displayIDsResult then
		AIO.Handle(player, "TransmogrificationServer", "ReceiveCollectedAppearances", {}, 0)
		return
	end
	
	local uniqueAppearancesCount = displayIDsResult:GetRowCount()
	local collectedDisplayIDs = {}
	for i = 1, displayIDsResult:GetRowCount() do
		local currentRow = displayIDsResult:GetRow()
		table.insert(collectedDisplayIDs, currentRow["display_id"])
		displayIDsResult:NextRow()
	end
	
	local collectedAppearances = {}
	for _, displayID in ipairs(collectedDisplayIDs) do
		local itemsResult = WorldDBQuery("SELECT entry FROM item_template WHERE displayid = " .. displayID .. ";")
		if itemsResult then
			for j = 1, itemsResult:GetRowCount() do
				local itemRow = itemsResult:GetRow()
				table.insert(collectedAppearances, itemRow["entry"])
				itemsResult:NextRow()
			end
		end
	end
	AIO.Handle(player, "TransmogrificationServer", "ReceiveCollectedAppearances", collectedAppearances, uniqueAppearancesCount)
end

-- Хэндлер применения трансмога из UI (форсируем обновление)
function TransmogrificationHandler.ApplyTransmog(player, slot, itemEntry)
	local playerGUID = player:GetGUIDLow()
	
	if itemEntry and itemEntry > 0 then
		-- Если пришёл реальный ID шмотки, сохраняем его
		CharDBQuery("UPDATE character_transmog SET item = " .. itemEntry .. " WHERE player_guid = " .. playerGUID .. " AND slot = '" .. slot .. "';")
	elseif itemEntry == 0 then
		-- Если пришёл 0 (кнопка Скрыть), записываем в базу число 1 как перманентный маркер скрытия
		CharDBQuery("UPDATE character_transmog SET item = 1 WHERE player_guid = " .. playerGUID .. " AND slot = '" .. slot .. "';")
	else
		-- Если трансмог сброшен (кнопка Восстановить), очищаем слот в NULL
		CharDBQuery("UPDATE character_transmog SET item = NULL WHERE player_guid = " .. playerGUID .. " AND slot = '" .. slot .. "';")
	end
	
	-- Перерисовываем модель персонажа/бота в игре
	ApplyPlayerOrBotTransmog(player)
end

local function DelayedMapChangeTransmog(eventId, delay, repeats, player)
    ApplyPlayerOrBotTransmog(player)
end

-- ============================================================================
-- Пропавший функционал
-- ============================================================================

function Transmog_OnEquipItem(event, player, item, bag, slot)
    if not player or not player:IsInWorld() then return end
	local itemID = item:GetItemTemplate():GetItemId()
	local locale = player:GetDbLocaleIndex()
	
	if ADD_NEWLY_EQUIPPED_ITEMS_TO_THE_TRANSMOG_LIST then
		TransmogrificationHandler.LootItemLocale(player, itemID, 1, locale)
	end
	
	local class = item:GetItemTemplate():GetClass()
	local inventoryType = item:GetItemTemplate():GetInventoryType()
	
	if (class == 2 or class == 4) and not UNUSABLE_INVENTORY_TYPES[inventoryType] then
		local playerGUID = player:GetGUIDLow()
		local displaySlot = GetDisplaySlotForEquipmentSlot(slot)
		
		if displaySlot then
			CharDBQuery("UPDATE character_transmog SET real_item = " .. itemID .. " WHERE player_guid = " .. playerGUID .. " AND slot = " .. displaySlot)
		end
	end
end

function Transmog_OnLootItem(event, player, item, count)
    if not player or not player:IsInWorld() then return end
	local locale = player:GetDbLocaleIndex()
	TransmogrificationHandler.LootItemLocale(player, item, 1, locale)
end

function Transmog_OnQuestComplete(event, player, quest)
    if not player or not player:IsInWorld() then return end
	local questID = quest:GetId()
	local locale = player:GetDbLocaleIndex()
	
	local questRewardsQuery = WorldDBQuery("SELECT RewardItem1, RewardItem2, RewardItem3, RewardItem4, RewardChoiceItemID1, RewardChoiceItemID2, RewardChoiceItemID3, RewardChoiceItemID4, RewardChoiceItemID5, RewardChoiceItemID6 FROM quest_template WHERE ID = " .. questID .. ";")
	
	if not questRewardsQuery then
		return
	end
	
	for i = 0, 9 do
		local itemID = questRewardsQuery:GetUInt32(i)
		if itemID and itemID > 0 then
			TransmogrificationHandler.LootItemLocale(player, itemID, 1, locale)
		end
	end
end

-- =============================================================================

-- ============================================================================
-- РЕГИСТРАЦИЯ ГЛОБАЛЬНЫХ СОБЫТИЙ СЕРВЕРА (ИСПРАВЛЕНО)
-- ============================================================================

-- Удаляем старые регистрации, которые ссылались на несуществующие функции,
-- и оставляем только жестко объявленные и рабочие хуки.

-- Событие 1: Создание персонажа
RegisterPlayerEvent(1, function(event, player)
    if player then Transmog_OnCharacterCreate(event, player) end
end) -- PLAYER_EVENT_ON_CHARACTER_CREATE

-- Событие 2: Удаление персонажа
RegisterPlayerEvent(2, function(event, characterGUID)
    if characterGUID then Transmog_OnCharacterDelete(event, characterGUID) end
end) -- PLAYER_EVENT_ON_CHARACTER_DELETE

-- Событие 3: Вход персонажа в мир
RegisterPlayerEvent(3, function(event, player)
    if player and player:IsInWorld() then
        if player.IsBot and player:IsBot() then return end
        Transmog_OnCharacterLogin(event, player)
    end
end) -- PLAYER_EVENT_ON_LOGIN


-- Важнейшее событие для playerbots (загружает их трансмог при вызове на карту)
RegisterPlayerEvent(28, function(event, player)
    if player then
        -- Даем серверу 1 секунду на полную сборку и выгрузку инвентаря
        player:RegisterEvent(DelayedMapChangeTransmog, 1000, 1)
    end
end) -- PLAYER_EVENT_ON_MAP_CHANGE

-- Полностью безопасные хуки на смену экипировки в мире
RegisterPlayerEvent(29, function(event, player, item, bag, slot)
    if player and player:IsInWorld() then
        ApplyPlayerOrBotTransmog(player)
    end
end) -- PLAYER_EVENT_ON_EQUIP_ITEM

RegisterPlayerEvent(30, function(event, player, bag, slot) 
    if player and player:IsInWorld() and bag == 255 then
        ApplyPlayerOrBotTransmog(player)
    end
end) -- PLAYER_EVENT_ON_UNEQUIP_ITEM

RegisterPlayerEvent(29, function(event, player, item, bag, slot)
    if player and player:IsInWorld() then Transmog_OnEquipItem(event, player, item, bag, slot) end
end) -- Экипировка

RegisterPlayerEvent(30, function(event, player, bag, slot)
    if player and player:IsInWorld() then
        if bag == 255 then TransmogrificationHandler.OnUnequipItem(player) end
    end
end) -- Снятие

if ADD_NEWLY_LOOTED_ITEMS_TO_THE_TRANSMOG_LIST then
    local function SafeLootHook(event, player, item, count)
        if player and player:IsInWorld() then Transmog_OnLootItem(event, player, item, count) end
    end

    RegisterPlayerEvent(32, SafeLootHook)
    RegisterPlayerEvent(51, SafeLootHook)
    RegisterPlayerEvent(52, SafeLootHook)
    RegisterPlayerEvent(53, SafeLootHook)
    RegisterPlayerEvent(56, SafeLootHook)
end

if ADD_QUEST_REWARD_ITEMS_TO_THE_TRANSMOG_LIST then
    RegisterPlayerEvent(54, function(event, player, quest)
        if player and player:IsInWorld() then Transmog_OnQuestComplete(event, player, quest) end
    end)
end



	
