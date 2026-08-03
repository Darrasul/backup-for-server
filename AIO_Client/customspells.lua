local AIO = include("AIO")
local MySpellAddon = AIO.Addon:new("CustomSpellFix")

-- Кастомные данные для нашего заклинания (Друид)
local DRUID_CUSTOM_SPELL_ID   = 90001
local DRUID_CUSTOM_NAME       = "Облик Гениальности"
local DRUID_CUSTOM_SUBTEXT    = "Форма баланса"
local DRUID_CUSTOM_DESCRIPTION = "Друид принимает облик Гениальности. Увеличивает наносимый урон, броню и дает участникам группы ауру критического удара, сохраняя при этом ваш исходный внешний вид."
local DRUID_CUSTOM_ICON        = "Interface\\Icons\\Spell_Nature_NatureBlessing"

-- Хранилище оригинальной функции WoW
local Original_GetSpellInfo = GetSpellInfo

-- Переопределяем стандартную функцию клиента WoW для чтения спеллов
_G.GetSpellInfo = function(spell)
    if not spell then 
        return Original_GetSpellInfo(spell) 
    end

    -- Если проверяют по ID заклинания
    if type(spell) == "number" then
        if spell == DRUID_CUSTOM_SPELL_ID then
            return DRUID_CUSTOM_NAME, DRUID_CUSTOM_SUBTEXT, DRUID_CUSTOM_ICON, 0, 0, 0
        end
    -- Если проверяют по текстовому названию
    elseif type(spell) == "string" then
        if spell == DRUID_CUSTOM_NAME then
            return DRUID_CUSTOM_NAME, DRUID_CUSTOM_SUBTEXT, DRUID_CUSTOM_ICON, 0, 0, 0
        end
    end

    return Original_GetSpellInfo(spell)
end

-- Перехватываем всплывающие подсказки (Tooltips) для спелла друида
local function OnTooltipSetSpell(self)
    local name, id = self:GetSpell()
    if id == DRUID_CUSTOM_SPELL_ID then
        _G[self:GetName().."TextLeft1"]:SetText("|cffffd200" .. DRUID_CUSTOM_NAME .. "|r")
        _G[self:GetName().."TextLeft2"]:SetText(DRUID_CUSTOM_DESCRIPTION)
        self:Show()
    end
end

-- Привязываем перехват подсказок к стандартным фреймам игры
GameTooltip:HookScript("OnTooltipSetSpell", OnTooltipSetSpell)

-- Функция-приемник от сервера AIO, которая обновляет интерфейс книги заклинаний
function MySpellAddon.ApplySpellOverride(player, spellId)
    if spellId == DRUID_CUSTOM_SPELL_ID and SpellBookFrame:IsShown() then
        SpellBookFrame_Update() -- Обновляем открытую книгу заклинаний
    end
end
