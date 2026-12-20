-- Welcome to mostly nick's Eluna demon morph module for AzerothCore :)
-- This module lets Warlocks kill demons and claim their models to apply on their own summoned demons
-- It is demo, ie. *not* a finished product, but it works out of the box.

-----------------------------------------------------------------------------------------
-- Config: 
-----------------------------------------------------------------------------------------

-- Should the module create the morph table, vendor, and item in the database for us?
local MakeMorphTable 	= false
local MakeMorphItem		= false
local MakeMorphVendor	= false

-- Morph vars
local ITEM_ID 				= 5041	-- This is the item ID used to open the morph menu and apply/remove morphs from your demons. Default: 5041, which matches the item_template replace in MakeMorphItem. 
local MorphApplicationDelay = 15 	-- We can't apply the display ID immediately on pet spawn, so we're doing it with a short delay, in ms, instead.
local MaxMorphSkill 		= 100	-- Can be used to award players on gathering more morphs, increase/decrease as you see fit. This isn't a hard cap on max number of gatherable morphs
local MorphReqEliteandRare 	= 25 	-- Elite and rare creatures require a minimum proficiency (morph count) of 50 by default

-- Vendor vars
local NPC_ID 		= 190087 	-- Change npc ID to use custom NPC. Default: 190087, matches MakeMorphVendor inserts.
local ChargeTokens 	= false		-- false means free
local TokenID 		= 12345		-- Replace with your own Token's Item ID if ChargeTokens = true
local TokenPrice 	= 10		-- Number of custom Tokens to charge


-----------------------------------------------------------------------------------------
-- End config 
-----------------------------------------------------------------------------------------

-- Add more creatures by altering the below tables
local familyNames = {
    [15] = "Felhunter",
    [16] = "Voidwalker",
    [17] = "Succubus",
    [19] = "Doomguard",
    [23] = "Imp",
    [29] = "Felguard",
    [30] = "Infernal"
}

local customFamilyNames = {
    ["wrathwalker"] = 29,
    ["Wrathguard"] = 29,
    ["Wrath Master"] = 29,
    ["Reth'Hedron"] = 29,
    ["Death's Might"] = 29,
    ["Illidari Centurion"] = 29,
    ["Illidari Nightlord"] = 29,
    ["Illidan Stormrage"] = 29,
    ["Baelmon"] = 29,
    ["Shocktrooper"] = 29,
    ["Dreadwarden"] = 29,
    ["Jaraxxus"] = 29,
    ["Sathrovarr"] = 29,
    ["jaeden"] = 29,
    ["Terrormaster"] = 29, --This looks like a Doomguard but no one uses that so let's put it as Felguard mog
    ["Terrorfiend"] = 29, --This looks like a Doomguard but no one uses that so let's put it as Felguard mog
    ["Dreadbringer"] = 29, --This looks like a Doomguard but no one uses that so let's put it as Felguard mog
    ["Illidari Fearbringer"] = 29, --This looks like a Doomguard but no one uses that so let's put it as Felguard mog
    ["Terrordar"] = 29, --This looks like a Doomguard but no one uses that so let's put it as Felguard mog
    ["Soldier of Terror"] = 29, --This looks like a Doomguard but no one uses that so let's put it as Felguard mog
    ["Terrorguard"] = 29, --This looks like a Doomguard but no one uses that so let's put it as Felguard mog
    ["Lothros"] = 29,
    ["Demos"] = 29,
    ["Hellion"] = 29,
    ["Anger Guard"] = 29,
    ["Terror-fire"] = 29,
    ["Terrorslayer"] = 29,
    ["Hederine Slayer"] = 29,
    ["Furnace Guard"] = 29,
    ["Vorakem"] = 29,
    ["Dread Tactician"] = 29,
    ["Jerrikar"] = 29,
    ["Satyr"] = 29,
    ["Felmusk"] = 29,
    ["Jadefire"] = 29,
    ["Xavathras"] = 29,
    ["Fel Handler"] = 29,
    ["Forge Camp Legionnaire"] = 29,
    ["Wrath Herald"] = 29,
    ["Wrath Enforcer"] = 29,
    ["Fel Soldier"] = 29,
    ["Dreadlord"] = 29,
    ["Dreadcaller"] = 29,
    ["Manahound"] = 15,
    ["Netherhound"] = 15,
    ["Fel Guardhound"] = 15,
    ["Felstalker"] = 15,
    ["Felboar"] = 15,
    ["Helboar"] = 15,
    ["hound"] = 15,
    ["Mage Slayer"] = 15,
    ["Felstalker"] = 15,
    ["Collidus"] = 15,
    ["Voidcaller"] = 16,
    ["Voidhunter"] = 16,
    ["Voidwalker"] = 16,
    ["Nexus Terror"] = 16,
    ["Crazed Mana-Surge"] = 16,
    ["Arcane Devourer"] = 16,
    ["Arcanimus"] = 16,
    ["Manawraith"] = 16,
    ["Tainted Arcane Wraith"] = 16,
    ["Doomwhisperer"] = 17,
    ["Sathal"] = 17,
    ["Deathwhisperer"] = 17,
    ["Irespeaker"] = 17,
    ["Painmistress"] = 17,
    ["Hederine Initiate"] = 17,
    ["Priestess"] = 17,
    ["Mother Shahraz"] = 17,
    ["Prophetess"] = 17,
    ["Wrath Speaker"] = 17,
    ["Painlasher"] = 17,
    ["Yalqiz"] = 17,
    ["Sister"] = 17,
    ["Fel Sprite"] = 23,
    ["Shadow Sprite"] = 23,
    ["Dark Sprite"] = 23,
    ["Vile Sprite"] = 23,
    ["Threggil"] = 23,
    ["Flamekin Sprite"] = 23,
    ["Heckling Fel Sprite"] = 23,
    ["Rascal Sprite"] = 23,
    ["Imp"] = 23,
    ["Poison Sprite"] = 23,
    ["Grell"] = 23,
    ["Illidari Agonizer"] = 23,
    ["Vile Familiar"] = 23,
    ["Kraator"] = 30,
    ["Abyssal Flamebringer"] = 30,
    ["Infernal"] = 30,
    ["Supremus"] = 30,
    ["Abyssal Flamewalker"] = 30
}

-- Точная привязка по конкретному DisplayID модели (приоритетнее Entry, защищает от случайного пола)
local customDisplayMorphs = {
    -- Тема 2: Синдикат (строго нужный пол)
    [ 3724 ] = 17, -- Argus Shadow Mage (женская модель -> Succubus)
    [ 3712 ] = 23, -- Syndicate Wizard (мужская модель -> Imp)
    [ 3721 ] = 16, -- Syndicate Sentry (мужская модель -> Voidwalker)
    [ 3725 ] = 29, -- Syndicate Saboteur (мужская модель -> Felguard)
	[ 17305 ] = 29, -- Кель'дорайское привидение (мужская модель -> Felguard)
	[ 16124 ] = 17, -- Кель'дорайское привидение (женская модель -> Succubus)
	-- Вне наборов (бонусные облики)
    [ 15407 ] = 17, -- Сумеречный властитель (женская модель -> Succubus)
	[10432] = 17, -- Селендра (Succubus)
	[29053] = 23, -- Пиромант культа Сумеречного Молота (Imp)
    [ 10955 ] = 17, -- Злобный воспитатель (женская модель -> Succubus)
}


-- Кастомные облики по конкретному entry существа из world.creature_template. Чтобы узнать Entry и DisplayID используй ".npc info"
-- Формат: [entry] = familyId (15=Felhunter, 16=Voidwalker, 17=Succubus, 19=Doomguard, 23=Imp, 29=Felguard, 30=Infernal)
-- [Entry] = FamilyID
local customEntryMorphs = {
    -- Тема 1: Черная Гора
    [7047] = 23, -- Black Broodling (Imp)
	[7041] = 17, -- Black Wyrmkin / Черная драконоида (Succubus)
	[7044] = 15, -- Black Drake / Черный дракон (Felhunter)
	[7040] = 29, -- Black Dragonspawn / Черный драконоид (Felguard)
	[7039] = 16, -- War Reaver / Боевой разоритель (Voidwalker)
	-- Тема 2: Синдикат и Хилсбрад
    [ 2407 ] = 15, -- Крупный горный лев (Felhunter)
	-- Тема 3: Призраки (Колдовство)
	[1802] = 16, -- Алчущий призрак (Voidwalker)
	[4472] = 23, -- Призрачное видение (Imp)
	[8540] = 17, -- Призрачная дева / Банши (Succubus)
	[26111] = 15, -- Призрачный волк Зловещего Тотема (Felhunter)
	-- Тема 4: Силитус и Улей Зора
    [11729] = 16, -- Сестра-убийца из улья Зора (Voidwalker)
    [11728] = 15, -- Разоритель из улья Зора (Felhunter)
    [11727] = 23, -- Оса из улья Зора (Imp)
	[ 15264 ] = 29, -- Анубисат-часовой (Felguard)
    [ 15262 ] = 29, -- Обсидиановый разрушитель (Felguard)
	[15247] = 23, -- Киражский опустошитель разума (Imp)
	[ 15984 ] = 17, -- Королевский страж Сартуры (Succubus)
	[15252] = 16, -- Киражский воитель (Voidwalker)
	-- Вне наборов (бонусные облики)
	[15275] = 29, -- Император Век'нилаш (Felguard)
	-- Burning Crusade
	[22323] = 16, --Раскаленная искра Скверны (Voidwalker)
	[24918] = 29, -- Посвященный сквернокров (Felguard)
	[18298] = 23, -- Гава'Кси (Imp)
	[17149] = 23, -- Налетчик Вир'аани (Imp)
	[17150] = 23, -- Чародей Вир'аани (Imp)
	[18536] = 29, -- Ксиркос (Felguard)
	[22357] = 16, -- Рет'Хедрон (Voidwalker)
	[22327] = 29, -- Страж племени ужаса (Felguard)
	[22204] = 29, -- Исчадье ужаса (Felguard)
	[19980] = 15, -- Ужасень Бездны (Felhunter)
	[21516] = 23, -- Страж Смерти (Imp)
	[18864] = 23, -- Призрак магии (Imp)
}

-- ============================================================================
-- НАСТРОЙКИ ДЛЯ МАГА (Символ извечной воды: аура 70937, виртуальная форма 100)
-- ============================================================================
local MAGE_CLASS = 8
local ETERNAL_WATER_GLYPH_AURA = 70937
local WATER_ELEMENTAL_FORM_ID = 100
local WATER_ELEMENTAL_PET_ENTRY = 510

-- Точная привязка вариаций моделей по DisplayID для элементаля мага
local customElementalDisplayMorphs = {
    [10583] = true, -- Синий дракончик (Чароед)
    [10584] = true, -- Синий дрейк (Детеныш кобальтового дракона)
    [10585] = true, -- Синий драконид (Кобальтовый дракончик)
	[5815] = true, -- Неупокоенный маг
	[10423] = true, -- Тёмный маг
	[10432] = true, -- Селендра
	[10631] = true, -- Темный маг-мужчина
	[10633] = true, -- Темный маг-женщина
	[19120] = true, -- Верховный маг-женщина из клана Ярости Солнца
	[29049] = true, -- Ледяной маг-женщина из культа Сумеречного Молота
	[2562] = true, -- Маг-женщина из шайки Кровавого Паруса
}

-- Уникальные существа по Entry из creature_template для элементаля мага
local customElementalEntryMorphs = {
    [2318] = true, -- Темный маг Недремлющего Аргуса (DisplayID: 3724)
	[4494] = true, -- Чародей из Алого ордена DisplayID 10307
}

-- В общую таблицу customDisplayScale просто дописывайте нужные DisplayID элементалей:
-- [24991] = 0.85,

-- [DisplayID] = Scale
local customDisplayScale = {
	--		   --
	---- ЛОК ----
	--		   --
    -- Тема 1: Черная Гора
    [397] = 1.6, -- Black Broodling (Imp)
	[8249]  = 1.0,  -- Black Wyrmkin / Черная драконоида (Succubus)
    [6374]  = 0.28, -- Black Drake / Черный дракон (Felhunter)
    [143]   = 1.1,  -- Black Dragonspawn / Черный драконоид (Felguard)
    [10806] = 1.15, -- War Reaver / Боевой разоритель (Voidwalker)
	-- Тема 2: Синдикат и Хилсбрад
    [ 3724 ] = 1.05, -- Девушка Синдиката (Succubus)
    [ 3712 ] = 1.45, -- Маг Синдиката (Imp — компенсируем мелкий базовый масштаб беса)
    [ 3721 ] = 1.25, -- Караульный из Синдиката (Voidwalker)
    [ 3725 ] = 1.25, -- Воин Синдиката (Felguard)
    [ 2300 ] = 1.0,  -- Крупный горный лев (Felhunter)
	-- Тема 3: Призраки (Колдовство)
	[4629] = 1.15, -- Алчущий призрак (Voidwalker)
	[146] = 1.35, -- Призрачное видение (Imp)
	[984] = 1.0, -- Призрачная дева / Банши (Succubus)
	[ 17305 ] = 1.25, -- Кель'дорайское привидение (Felguard)
	[ 16124 ] = 1.0,  -- Кель'дорайское привидение (Succubus)
	[ 22130 ] = 1.5, -- Призрачный волк Зловещего Тотема (Felhunter)
	-- Тема 4: Силитус и Улей Зора
    [12160] = 1.8,  -- Сестра-убийца из улья Зора (Voidwalker)
    [11085] = 1.15, -- Разоритель из улья Зора (Felhunter)
    [11088] = 1.4, -- Оса из улья Зора (Imp)
	[ 15347 ] = 0.35, -- Анубисат-часовой (Felguard)
    [ 15346 ] = 0.95,  -- Обсидиановый разрушитель (Felguard)
	[15360] = 0.75, -- Киражский опустошитель разума (Imp)
	[15465] = 0.85, -- Королевский страж Сартуры (Succubus)
	[ 15340 ] = 1.2, -- Киражский воитель (Voidwalker)
	-- Вне наборов (бонусные облики)
    [ 15407 ] = 1.0, -- Сумеречный властитель (Succubus)
	[ 15761 ] = 0.38, -- Император Век'нилаш (Felguard)
	-- Burning Crusade
	[22979] = 1.4, -- Посвященный сквернокров (Felguard)
	[17191] = 2.0, -- Гава'Кси (Imp)
	[18365] = 2.0, -- Налетчик Вир'аани (Imp)
	[20988] = 2.0, -- Чародей Вир'аани (Imp)
	[17880] = 1.0, -- Ксиркос (Felguard)
	[20952] = 2.0, -- Рет'Хедрон (Voidwalker)
	[20930] = 1.2, -- Страж племени ужаса (Felguard)
	[17095] = 1.0, -- Исчадье ужаса (Felguard)
	[19368] = 1.0, -- Ужасень Бездны (Felhunter)
	[21516] = 1.0, -- Страж Смерти (Imp)
	[19672] = 2.3, -- Призрак магии (Imp)
	--		   --
	---- МАГ ----
	--		   --
	-- Синие дракончики (Зимние Ключи)
    [10583] = 0.85, -- Spell Eater (Чароед)
    [10584] = 0.7, -- Cobalt Broodling (Детеныш кобальтового дракона)
}

-- ============================================================================
-- ШПАРГАЛКА ПО СТАНДАРТНЫМ МАСШТАБАМ ПИТОМЦЕВ ЧЕРНОКНИЖНИКА (creature_template.scale)
-- Важно: pet:SetScale(X) заменяет родной масштаб питомца на X (1.0 = 100% размер модели в файлах игры)
--
-- [23] Imp (Бес):           родной scale ~ 0.65 - 0.70 (мелкий; для дракончиков/зверьков ставь 1.3 - 1.7)
-- [15] Felhunter (Охотник): родной scale ~ 1.00        (средний четвероногий; обычно хватает 0.9 - 1.1)
-- [17] Succubus (Суккуб):   родной scale ~ 1.00        (гуманоид; для людей/эльфов/разбойниц ставь 1.0)
-- [16] Voidwalker (Бездна): родной scale ~ 1.00 - 1.10 (крупный танк; для драконоидов ставь 0.75 - 0.95)
-- [29] Felguard (Страж):    родной scale ~ 1.00 - 1.10 (крупный воин; для крупных драконоидов ставь 0.8 - 1.0)
-- [30] Infernal (Инфернал): родной scale ~ 1.00 - 1.20 (огромный; для гигантов/големов ставь 0.7 - 0.9)
-- [19] Doomguard (Ужас):    родной scale ~ 1.00 - 1.20 (огромный; для крупных крылатых ставь 0.7 - 0.9)
-- ============================================================================

-- Привязка оружия к DisplayID модели (если записи нет — логика оружия не вызывается)
-- Формат: [DisplayID] = itemId  ИЛИ  [DisplayID] = {mainHandId, offHandId}

local customDisplayWeapon = {
    -- [displayId] = itemId,
	-- [displayId] = {правая_рука, левая_рука}, -- только для одноручных\ одноручного + предмет для левой руки\щит
	[3724] = 873,
}

local DEFAULT_FELGUARD_WEAPON = 22199 -- Стандартный топор Стража Скверны в 3.3.5a

local function ResetDemonWeapon(pet)
    if not pet then return end
    local defaultMain = (pet:GetCreatureFamily() == 29) and DEFAULT_FELGUARD_WEAPON or 0

    if pet.SetEquipmentSlots then
        pet:SetEquipmentSlots(defaultMain, 0, 0)
    else
        pet:SetUInt32Value(56, defaultMain)
        pet:SetUInt32Value(57, 0)
    end
end

local function ApplyDemonMorph(pet, displayId)
    if not pet or not displayId then return end
    pet:SetDisplayId(displayId)
    pet:SetScale(customDisplayScale[displayId] or 1.0)

    local wep = customDisplayWeapon[displayId]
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
    else
        ResetDemonWeapon(pet)
    end
end

if not (GetCoreName() == "AzerothCore") then
	print("[Demon Morph Module]: Incompatible core detected. This module only works on AzerothCore as it required RegisterPlayerEvent PLAYER_EVENT_ON_PET_ADDED_TO_WORLD.")
	return
end

if MakeMorphTable then
	CharDBExecute("CREATE TABLE IF NOT EXISTS `character_morphs` (`guid` int DEFAULT NULL, `name` text, `id` int DEFAULT NULL, `form` int DEFAULT NULL, `active` smallint DEFAULT NULL, UNIQUE KEY `unique_guid_form` (`guid`, `id`))")
end
if MakeMorphItem then
	WorldDBExecute("REPLACE INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `FlagsExtra`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `RequiredSkill`, `RequiredSkillRank`, `requiredspell`, `requiredhonorrank`, `RequiredCityRank`, `RequiredReputationFaction`, `RequiredReputationRank`, `maxcount`, `stackable`, `ContainerSlots`, `StatsCount`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `stat_type4`, `stat_value4`, `stat_type5`, `stat_value5`, `stat_type6`, `stat_value6`, `stat_type7`, `stat_value7`, `stat_type8`, `stat_value8`, `stat_type9`, `stat_value9`, `stat_type10`, `stat_value10`, `ScalingStatDistribution`, `ScalingStatValue`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `dmg_min2`, `dmg_max2`, `dmg_type2`, `armor`, `holy_res`, `fire_res`, `nature_res`, `frost_res`, `shadow_res`, `arcane_res`, `delay`, `ammo_type`, `RangedModRange`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellppmRate_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `spellid_2`, `spelltrigger_2`, `spellcharges_2`, `spellppmRate_2`, `spellcooldown_2`, `spellcategory_2`, `spellcategorycooldown_2`, `spellid_3`, `spelltrigger_3`, `spellcharges_3`, `spellppmRate_3`, `spellcooldown_3`, `spellcategory_3`, `spellcategorycooldown_3`, `spellid_4`, `spelltrigger_4`, `spellcharges_4`, `spellppmRate_4`, `spellcooldown_4`, `spellcategory_4`, `spellcategorycooldown_4`, `spellid_5`, `spelltrigger_5`, `spellcharges_5`, `spellppmRate_5`, `spellcooldown_5`, `spellcategory_5`, `spellcategorycooldown_5`, `bonding`, `description`, `PageText`, `LanguageID`, `PageMaterial`, `startquest`, `lockid`, `Material`, `sheath`, `RandomProperty`, `RandomSuffix`, `block`, `itemset`, `MaxDurability`, `area`, `Map`, `BagFamily`, `TotemCategory`, `socketColor_1`, `socketContent_1`, `socketColor_2`, `socketContent_2`, `socketColor_3`, `socketContent_3`, `socketBonus`, `GemProperties`, `RequiredDisenchantSkill`, `ArmorDamageModifier`, `duration`, `ItemLimitCategory`, `HolidayId`, `ScriptName`, `DisenchantID`, `FoodType`, `minMoneyLoot`, `maxMoneyLoot`, `flagsCustom`, `VerifiedBuild`) values('5041','0','8','-1','Demonic Scroll','6423','6','8388608','0','1','0','0','0','256','-1','0','0','0','0','0','0','0','0','0','1','1','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','24312','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','0','This scroll lets you absorb the forms of demon enemies to apply them on your demon pets.','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','-1','0','0','0','0','','0','0','0','0','0','1')")
end
if MakeMorphVendor then
	WorldDBExecute("REPLACE INTO `creature_template` (`entry`, `difficulty_entry_1`, `difficulty_entry_2`, `difficulty_entry_3`, `KillCredit1`, `KillCredit2`, `name`, `subname`, `IconName`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `speed_swim`, `speed_flight`, `detection_range`, `scale`, `rank`, `dmgschool`, `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `BaseVariance`, `RangeVariance`, `unit_class`, `unit_flags`, `unit_flags2`, `dynamicflags`, `family`, `trainer_type`, `trainer_spell`, `trainer_class`, `trainer_race`, `type`, `type_flags`, `lootid`, `pickpocketloot`, `skinloot`, `PetSpellDataId`, `VehicleId`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HoverHeight`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RacialLeader`, `movementId`, `RegenHealth`, `mechanic_immune_mask`, `spell_school_immune_mask`, `flags_extra`, `ScriptName`, `VerifiedBuild`) values('190087','0','0','0','0','0','Ethereal Pet Morpher','Pet Morph Vendor','','0','80','80','0','35','1','1','1.14286','1','1','20','1.1','3','0','0','0','0','1','1','1','0','2048','0','0','0','0','0','0','0','0','0','0','0','0','0','1','1','','1','1','1','0','0','1','0','0','0','0','0','0','','0')")
	WorldDBExecute("REPLACE INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) values('190087','0','19647','1','1','0');")
end

local demonCache = {}
local elementalCache = {}

-- These are player GUID-specific storage tables. Consider moving to player:SetData("tableName", value) instead of Lua tables
local morphCount = {}
local playerMorphChoice = {}
local morph15 = {}
local morph16 = {}
local morph17 = {}
local morph19 = {}
local morph23 = {}
local morph29 = {}
local morph30 = {}
local morph100 = {} -- Активный облик элементаля воды для мага
local logincheck = {}
local morphIdCache = {}

local function CacheCreatures()
    local demonCount = 0

    -- Demon cache
    WorldDBQueryAsync("SELECT entry, name FROM creature_template WHERE type = 3 OR name = 'Arcane Devourer' OR name = 'Corruptor' OR name = 'Tainted Arcane Wrath' OR name = 'Vile Familiar' OR name = 'Grell'", function(demonResults)
	
		if demonResults then
			repeat
				local entry = demonResults:GetUInt32(0)
				local name = demonResults:GetString(1)
				demonCache[entry] = {name = name}
				demonCount = demonCount + 1
			until not demonResults:NextRow()
		end
	end)
	-- Elemental cache
	WorldDBQueryAsync("SELECT entry FROM creature_template WHERE type = 4", function(elemResults)
	
		if elemResults then
			repeat
				elementalCache[elemResults:GetUInt32(0)] = true
			until not elemResults:NextRow()
		end
end)
end

local function CountTotalMorphs(player)
    local guid = player:GetGUIDLow()
    if morphCount[guid] then
        return morphCount[guid]
    else
        local result = CharDBQuery("SELECT COUNT(*) FROM character_morphs WHERE guid = "..guid)
        if result then
            morphCount[guid] = math.min(result:GetUInt32(0), MaxMorphSkill)
            return morphCount[guid]
        end
        return 0
    end
end

local function OnKillCreature(event, player, creature)
    local cls = player:GetClass()
    local isMage = (cls == MAGE_CLASS and player:HasAura(ETERNAL_WATER_GLYPH_AURA))
    if cls ~= 9 and not isMage then return end
    if not player:HasItem(ITEM_ID) then return end

    local guid = player:GetGUIDLow()
    local entry = creature:GetEntry()
    local displayId = creature:GetDisplayId()
    local creatureName = creature:GetName()

    if displayId == 7949 or displayId == 6172 or displayId == 6173
    or displayId == 1913 or displayId == 7126 or displayId == 19595 or displayId == 525 then
        return
    end

    local matchedFamily = nil

    if isMage then
        if customElementalDisplayMorphs[displayId] or customElementalEntryMorphs[entry] or elementalCache[entry] then
            matchedFamily = WATER_ELEMENTAL_FORM_ID
        end
    else
        if customDisplayMorphs[displayId] then
            matchedFamily = customDisplayMorphs[displayId]
        elseif customEntryMorphs[entry] then
            matchedFamily = customEntryMorphs[entry]
        elseif entry == 12217 then
            matchedFamily = 23
        else
            if demonCache[entry] then
                matchedFamily = demonCache[entry].family
            else
                for familyId, familyName in pairs(familyNames) do
                    if string.find(string.lower(creatureName), string.lower(familyName)) then
                        matchedFamily = familyId
                        break
                    end
                end
            end
            if not matchedFamily then
                for customName, customFamily in pairs(customFamilyNames) do
                    if string.find(string.lower(creatureName), string.lower(customName)) then
                        matchedFamily = customFamily
                        break
                    end
                end
            end
        end
	end 
    if matchedFamily then
        local escapedName = string.gsub(creatureName, "'", "''")

		if morphIdCache[guid] then
			local found = false
			for _, id in ipairs(morphIdCache[guid]) do
				if id == displayId then
					found = true
					break
				end
			end

			-- If `displayId` is already in the cache, exit
			if found then
				return
			end
		end
		
        CharDBExecute("REPLACE INTO character_morphs (guid, name, id, form, active) VALUES (" .. guid .. ", '" .. escapedName .. "', " .. displayId .. ", " .. (matchedFamily or 0) .. ", 0)") -- Consider moving db saves to onPlayerSave instead of creature kill
        local familyNames = {
            [15] = "Felhunter",
            [16] = "Voidwalker",
            [17] = "Succubus",
            [19] = "Doomguard",
            [23] = "Imp",
            [29] = "Felguard",
            [30] = "Infernal",
			[WATER_ELEMENTAL_FORM_ID] = " Water Elemental"
        }

        local familyName = familyNames[matchedFamily] or "demon"
		
		if morphCount[guid] then morphCount[guid] = morphCount[guid] + 1 end
		
        local skillMessage = CountTotalMorphs(player) < MaxMorphSkill and " Your morph skill has increased to " .. CountTotalMorphs(player)+1 .. "." or ""

        player:SendBroadcastMessage("You have captured " .. creatureName .. "'s essence and learned how to morph your " .. familyName .. " into their form." .. skillMessage)
		
		if not morphIdCache[guid] then
            morphIdCache[guid] = {}
        end
		table.insert(morphIdCache[guid], displayId)
	end
end

local function BuildMorphMenu(player, target)
    player:GossipClearMenu()
    player:GossipMenuAddItem(4, " How does demon morphing work?", 0, 997)
    if player:GetClass() == MAGE_CLASS then
        player:GossipMenuAddItem(0, " Water Elemental", 0, WATER_ELEMENTAL_FORM_ID)
    else
        for familyId, familyName in pairs(familyNames) do
            player:GossipMenuAddItem(0, familyName, 0, familyId)
        end
    end
    player:GossipMenuAddItem(0, " Reset current morph", 0, 998)
    player:GossipSendMenu(1, target, 99)
end

local function ShowInitialGossipMenu(player)
    BuildMorphMenu(player, player)
end

local function OnItemGossipHello(event, player, item, object)
    local isMage = (player:GetClass() == MAGE_CLASS and player:HasAura(ETERNAL_WATER_GLYPH_AURA))
    if player:GetClass() == 9 or isMage then
        player:GossipComplete()
        ShowInitialGossipMenu(player)
        return false
    end
end

local function OnPlayerGossipHello(player, object)
    BuildMorphMenu(player, object)
end


local function OnItemGossipSelect(event, player, object, sender, intid, code)	
    if intid == 999 then
        OnPlayerGossipHello(player, object)
        return
    end
    
    if intid == 997 then
        player:GossipClearMenu()
        player:GossipMenuAddItem(0, "Through channeling the spirits of the underworld, you may allow your pet to take on the forms of its enemies.\n \nTo claim an enemy's form, you must slay it.\n \nEvery unique form claimed increases your morphing skill by 1.\n \nTo claim the form of elite or rare creatures, you need to have a morphing skill of at least "..MorphReqEliteandRare..".\n ", 0, 997)
        player:GossipMenuAddItem(4, "Go back", 0, 999)
        player:GossipSendMenu(1, player, 99)
        return
    end
    
    if intid == 998 then
        local guid = player:GetGUIDLow()
        local petGUID = player:GetPetGUID()
        if petGUID then
            local nearbyUnits = player:GetCreaturesInRange(100)
            local pet = nil
            for _, unit in ipairs(nearbyUnits) do
                if unit:GetGUID() == petGUID then
                    pet = unit
                    break
                end
            end
            if pet then
                pet:DeMorph()
				pet:SetScale(1.0)
				ResetDemonWeapon(pet)
				local targetForm = (player:GetClass() == MAGE_CLASS) and WATER_ELEMENTAL_FORM_ID or pet:GetCreatureFamily()
                CharDBExecute("UPDATE character_morphs SET active = 0 WHERE guid = " .. player:GetGUIDLow() .. " AND form = " .. targetForm)
                if pet:GetCreatureFamily() == 15 then
                    morph15[guid] = nil
                elseif pet:GetCreatureFamily() == 16 then
                    morph16[guid] = nil
                elseif pet:GetCreatureFamily() == 17 then
                    morph17[guid] = nil
                elseif pet:GetCreatureFamily() == 19 then
                    morph19[guid] = nil
                elseif pet:GetCreatureFamily() == 23 then
                    morph23[guid] = nil
                elseif pet:GetCreatureFamily() == 29 then
                    morph29[guid] = nil
                elseif pet:GetCreatureFamily() == 30 then
                    morph30[guid] = nil
				elseif targetForm == WATER_ELEMENTAL_FORM_ID then
					morph100[guid] = nil
                end
            else
                player:SendBroadcastMessage("Your pet is too far away!")
            end
        else
            player:SendBroadcastMessage("No demon pet found.")
        end
        OnPlayerGossipHello(player, player)
        return
    end
    
    -- Function to show specific page of morphs
-- ============================================================================
-- [ИСПРАВЛЕНО ДЛЯ MOD-ALE]: БЕЗОПАСНЫЙ ПОСТРАНИЧНЫЙ ВЫВОД МОРФОВ
-- ============================================================================
local function ShowMorphsPage(player, formId, page)
    local guid = player:GetGUIDLow()
    local playerName = player:GetName() -- [10.1]: Запоминаем имя игрока как надежную строку
    local ITEMS_PER_PAGE = 10

    CharDBQueryAsync("SELECT name, id FROM character_morphs WHERE guid = " .. guid .. " AND form = " .. formId, function(results)
        -- [ИСПРАВЛЕНО]: Находим ЖИВОЙ, актуальный объект игрока в мире по его имени!
        -- Это полностью убирает ошибку "calling 'IsInWorld' on bad self"
        local player = GetPlayerByName(playerName)
        if not player or not player:IsInWorld() then return end
        
        player:GossipClearMenu()
        if results then
            -- Сохраняем результаты во временную таблицу
            local morphList = {}
            repeat
                table.insert(morphList, {
                    name = results:GetString(0),
                    displayId = results:GetUInt32(1)
                })
            until not results:NextRow()

            -- Сортировка по алфавиту [10.1]
            table.sort(morphList, function(a, b)
                return a.name < b.name
            end)

            local startIndex = (page - 1) * ITEMS_PER_PAGE + 1
            local endIndex = math.min(startIndex + ITEMS_PER_PAGE - 1, #morphList)

            local nameCounts = {}
            for i = startIndex, endIndex do
                local morph = morphList[i]
                local name = morph.name
                local displayId = morph.displayId

                nameCounts[name] = (nameCounts[name] or 0) + 1
                local displayName = name

                if nameCounts[name] > 1 then
                    displayName = name .. " " .. nameCounts[name]
                end

                -- Выводим пункт меню
                player:GossipMenuAddItem(0, displayName, 0, displayId)
            end

            -- Элементы постраничной навигации [10.1]
            if page > 1 then
                player:GossipMenuAddItem(4, "<- Предыдущая страница", 0, 900000 + (formId * 1000) + (page - 1))
            end
            if endIndex < #morphList then
                player:GossipMenuAddItem(4, "Следующая страница ->", 0, 900000 + (formId * 1000) + (page + 1))
            end
            player:GossipMenuAddItem(4, "[ Вернуться назад ]", 0, 999)
            player:GossipSendMenu(1, player, 99)
        else
            player:SendAreaTriggerMessage("У вас еще нет открытых обликов для этого пэта!")
            OnPlayerGossipHello(player, player)
        end
    end)
end
-- ============================================================================


    
    -- Check if this is a pagination request (using 900000+ range)
    if intid >= 900000 then
        local formId = math.floor((intid - 900000) / 1000)
        local page = intid - 900000 - (formId * 1000)
        ShowMorphsPage(player, formId, page)
        return
    end
    
    -- Handle demon family selection (15-30)
    if familyNames[intid] or intid == WATER_ELEMENTAL_FORM_ID then
        chosenFamily = intid
        ShowMorphsPage(player, intid, 1)
        return
    end
    
    -- This is morph selection (display ID)
    local guid = player:GetGUIDLow()
    local name = player:GetName()
    
    playerMorphChoice[player:GetGUIDLow()] = intid
    local petGUID = player:GetPetGUID()
    if petGUID then
        local nearbyUnits = player:GetCreaturesInRange(100)
        local pet = nil
        for _, unit in ipairs(nearbyUnits) do
            if unit:GetGUID() == petGUID then
                pet = unit
                break
            end
        end
        if pet then
            local petForm = (player:GetClass() == MAGE_CLASS) and WATER_ELEMENTAL_FORM_ID or pet:GetCreatureFamily()
            if pet:GetName() == "Infernal" then petForm = 30 end
            if petForm == chosenFamily then
                ApplyDemonMorph(pet, intid)
            end
	else
		player:SendBroadcastMessage("Your pet is too far away!")
	end
end

CharDBQueryAsync("SELECT name FROM character_morphs WHERE guid = " .. guid .. " AND form = " .. chosenFamily .. " AND id = " .. intid, function(morphNameResult)
	local player = GetPlayerByName(name)
	if not player then return end
	local morphName = "Unknown Morph"
	if morphNameResult then
		morphName = morphNameResult:GetString(0)
	end
    local label = (chosenFamily == WATER_ELEMENTAL_FORM_ID) and "Water Elemental" or familyNames[chosenFamily]
    player:SendBroadcastMessage("You have morphed your " .. label .. " into " .. morphName .. ".")
end)

CharDBExecute("UPDATE character_morphs SET active = (form = " .. chosenFamily .. " AND id = " .. intid .. ") WHERE guid = " .. guid .. " AND form = " .. chosenFamily)

if chosenFamily == 15 then
	morph15[guid] = intid
elseif chosenFamily == 16 then
	morph16[guid] = intid
elseif chosenFamily == 17 then
	morph17[guid] = intid
elseif chosenFamily == 19 then
	morph19[guid] = intid
elseif chosenFamily == 23 then
	morph23[guid] = intid
elseif chosenFamily == 29 then
	morph29[guid] = intid
elseif chosenFamily == 30 then
	morph30[guid] = intid
elseif chosenFamily == WATER_ELEMENTAL_FORM_ID then
    morph100[guid] = intid
end
OnPlayerGossipHello(player, player)
end


local function OnPetAddedToWorld(event, player, pet)
    if not player or not pet then return end
    if not player:HasItem(ITEM_ID) then return end

    local guid = player:GetGUIDLow()
    local playerName = player:GetName()
    local summonedPetFamily = pet:GetCreatureFamily()
    if player:GetClass() == MAGE_CLASS then
        if not player:HasAura(ETERNAL_WATER_GLYPH_AURA) then return end
        summonedPetFamily = WATER_ELEMENTAL_FORM_ID
    elseif pet:GetName() == "Infernal" then
        summonedPetFamily = 30
    end

    -- 1. Если нужный облик уже есть в оперативном кэше — ставим его мгновенно (0 мс)
    local targetDisplayId = nil
    if summonedPetFamily == 15 then targetDisplayId = morph15[guid]
    elseif summonedPetFamily == 16 then targetDisplayId = morph16[guid]
    elseif summonedPetFamily == 17 then targetDisplayId = morph17[guid]
    elseif summonedPetFamily == 19 then targetDisplayId = morph19[guid]
    elseif summonedPetFamily == 23 then targetDisplayId = morph23[guid]
    elseif summonedPetFamily == 29 then targetDisplayId = morph29[guid]
    elseif summonedPetFamily == 30 then targetDisplayId = morph30[guid]
	elseif summonedPetFamily == WATER_ELEMENTAL_FORM_ID then targetDisplayId = morph100[guid]
    end

    if targetDisplayId then
        ApplyDemonMorph(pet, targetDisplayId)
        return
    end

    -- 2. Если кэш при входе еще не загрузился — делаем прямой запрос в БД
    local petGuid = pet:GetGUID()
    local query = string.format(
        "SELECT id FROM character_morphs WHERE guid = %d AND form = %d AND active = 1 LIMIT 1",
        guid, summonedPetFamily
    )
    CharDBQueryAsync(query, function(result)
        if not result then return end
        local dbDisplayId = result:GetUInt32(0)

        -- Сохраняем в кэш, чтобы при следующем призыве сработало мгновенно
        if summonedPetFamily == 15 then morph15[guid] = dbDisplayId
        elseif summonedPetFamily == 16 then morph16[guid] = dbDisplayId
        elseif summonedPetFamily == 17 then morph17[guid] = dbDisplayId
        elseif summonedPetFamily == 19 then morph19[guid] = dbDisplayId
        elseif summonedPetFamily == 23 then morph23[guid] = dbDisplayId
        elseif summonedPetFamily == 29 then morph29[guid] = dbDisplayId
        elseif summonedPetFamily == 30 then morph30[guid] = dbDisplayId
        elseif summonedPetFamily == WATER_ELEMENTAL_FORM_ID then morph100[guid] = dbDisplayId
        end

        -- Заново получаем живой объект игрока в мире (требование mod-ale)
        local livePlayer = GetPlayerByName(playerName)
        if not livePlayer or not livePlayer:IsInWorld() then return end

        local map = livePlayer:GetMap()
        if map then
            local foundPet = map:GetWorldObject(petGuid)
            if foundPet and foundPet:ToCreature() then
                ApplyDemonMorph(foundPet:ToCreature(), dbDisplayId)
            end
        end
    end)
end



local function OnGossipHello(event, player, object)
    local isMage = (player:GetClass() == MAGE_CLASS and player:HasAura(ETERNAL_WATER_GLYPH_AURA))
    if player:GetClass() == 9 or isMage then
        player:GossipClearMenu()
        player:GossipMenuAddItem(0, "I hear you're interested in transforming your pets...", 0, 1)
        player:GossipSendMenu(1, object)
    else
        player:SendBroadcastMessage("I only cater to Warlocks and Mages with Glyph of Eternal Water.")
    end
end


local function OnGossipSelect(event, player, object, sender, intid, code)
    if intid == 1 then

        player:GossipClearMenu()
		
		if ChargeTokens then
			player:GossipMenuAddItem(1, "Do you want to buy a "..GetItemLink(ITEM_ID).." for " .. TokenPrice .. " "..GetItemLink(TokenID).."?", 0, 2)
        else
			player:GossipMenuAddItem(1, "Do you want a "..GetItemLink(ITEM_ID).."?", 0, 2)
		end
		player:GossipMenuAddItem(0, "We have nothing to discuss.", 0, 3)

        player:GossipSendMenu(1, object)
    elseif intid == 2 then
        local hasEnoughVT = player:GetItemCount(TokenID) >= 50
        local hasMorphItem = player:GetItemCount(ITEM_ID) > 0
		if not ChargeTokens then
			if not hasMorphItem then
				player:AddItem(ITEM_ID, 1)
			else
				player:SendBroadcastMessage("You already have a "..GetItemLink(ITEM_ID)..".")
			end
		else
			if hasEnoughVT and not hasMorphItem then
				player:RemoveItem(TokenID, TokenPrice)

				player:AddItem(ITEM_ID, 1)

			elseif hasEnoughVT and hasMorphItem then
				player:SendBroadcastMessage("You already have a "..GetItemLink(ITEM_ID)..".")
			elseif not hasEnoughVT and hasMorphItem then
				player:SendBroadcastMessage("You already have a "..GetItemLink(ITEM_ID)..".")
			elseif not hasEnoughVT and not hasMorphItem then
				player:SendBroadcastMessage("You do not have enough "..GetItemLink(TokenID)..".")
			end
		end
        player:GossipComplete()
    elseif intid == 3 then
        player:GossipComplete()
    end
end

local function OnReloadEluna(event)
    local players = GetPlayersInWorld()
    for _, player in ipairs(players) do
        if player:HasItem(ITEM_ID) then
            local guid = player:GetGUIDLow()

            CharDBQueryAsync("SELECT id, form, active FROM character_morphs WHERE guid = " .. guid, function(result)
                if result then
                    morphIdCache[guid] = {}
                    morphCount[guid] = 0
                    repeat
                        local morphId = result:GetUInt32(0)
                        local morphForm = result:GetUInt32(1)
                        local isActive = result:GetUInt32(2)

                        table.insert(morphIdCache[guid], morphId)
                        morphCount[guid] = morphCount[guid] + 1

                        if isActive == 1 then
                            if morphForm == 15 then
                                morph15[guid] = morphId
                            elseif morphForm == 16 then
                                morph16[guid] = morphId
                            elseif morphForm == 17 then
                                morph17[guid] = morphId
                            elseif morphForm == 19 then
                                morph19[guid] = morphId
                            elseif morphForm == 23 then
                                morph23[guid] = morphId
                            elseif morphForm == 29 then
                                morph29[guid] = morphId
                            elseif morphForm == 30 then
                                morph30[guid] = morphId
							elseif morphForm == WATER_ELEMENTAL_FORM_ID then
								morph100[guid] = morphId

                            end
                        end
                    until not result:NextRow()
                end
            end)
        end
    end
end
		
-- Cache player's morphs on login if they have the required item
local function OnPlayerLogin(event, player)
    if player:HasItem(ITEM_ID) then
        local guid = player:GetGUIDLow()

        CharDBQueryAsync("SELECT id, form, active FROM character_morphs WHERE guid = " .. guid, function(result)
            if result then
                morphIdCache[guid] = {}
                morphCount[guid] = 0
                repeat
                    local morphId = result:GetUInt32(0)
                    local morphForm = result:GetUInt32(1)
                    local isActive = result:GetUInt32(2)

                    table.insert(morphIdCache[guid], morphId)
                    morphCount[guid] = morphCount[guid] + 1

                    if isActive == 1 then
                        if morphForm == 15 then
                            morph15[guid] = morphId
                        elseif morphForm == 16 then
                            morph16[guid] = morphId
                        elseif morphForm == 17 then
                            morph17[guid] = morphId
                        elseif morphForm == 19 then
                            morph19[guid] = morphId
                        elseif morphForm == 23 then
                            morph23[guid] = morphId
                        elseif morphForm == 29 then
                            morph29[guid] = morphId
                        elseif morphForm == 30 then
                            morph30[guid] = morphId
						elseif morphForm == WATER_ELEMENTAL_FORM_ID then
							morph100[guid] = morphId
                        end
                    end
                until not result:NextRow()
            end
        end)
    end
end

local function OnPlayerLogout(event, player)
    local guid = player:GetGUIDLow()
    playerMorphChoice[guid] = nil
    morphCount[guid] = nil
    logincheck[guid] = nil
    morph15[guid] = nil
    morph16[guid] = nil
    morph17[guid] = nil
    morph19[guid] = nil
    morph23[guid] = nil
    morph29[guid] = nil
    morph30[guid] = nil
    morphIdCache[guid] = nil
	morph100[guid] = nil
end

CacheCreatures()
RegisterPlayerEvent(3, OnPlayerLogin)
RegisterPlayerEvent(4, OnPlayerLogout)
RegisterPlayerEvent(7, OnKillCreature)
RegisterServerEvent(33, OnReloadEluna)
RegisterPlayerEvent(43, OnPetAddedToWorld)
RegisterItemGossipEvent(ITEM_ID, 1, OnItemGossipHello)
RegisterPlayerGossipEvent(99, 1, OnPlayerGossipHello)
RegisterPlayerGossipEvent(99, 2, OnItemGossipSelect)
RegisterCreatureGossipEvent(NPC_ID, 1, OnGossipHello)
RegisterCreatureGossipEvent(NPC_ID, 2, OnGossipSelect)
-- Наше исправление для кликов по кнопкам внутри свитка на движке mod-ale:
RegisterItemGossipEvent(ITEM_ID, 2, OnItemGossipSelect)

-- Выводим официальное системное оповещение в консоль worldserver о чистом запуске модуля
print(">> [LUA] Demon Morpher Module: Optimized Pagination & Anti-Duplicate System Loaded.")
