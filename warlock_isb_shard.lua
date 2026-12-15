local AIO = AIO or require("AIO")

if AIO.AddAddon() then
    -- ==========================================
    -- СЕРВЕРНАЯ ЧАСТЬ
    -- ==========================================
    local SOUL_SHARD_ID = 6265
    local MAX_SHARDS = 32
    local CHANCE_PER_RANK = 2

    local SHADOW_BOLT_SPELLS = {
        [686] = true,   -- Ранг 1
        [695] = true,   -- Ранг 2
        [705] = true,   -- Ранг 3
        [1088] = true,  -- Ранг 4
        [1106] = true,  -- Ранг 5
        [7641] = true,  -- Ранг 6
        [11659] = true, -- Ранг 7
        [11660] = true, -- Ранг 8
        [11661] = true, -- Ранг 9
        [25307] = true, -- Ранг 10
        [27209] = true, -- Ранг 11
        [47808] = true, -- Ранг 12
        [47809] = true  -- Ранг 13
    }

    local ISB_TALENTS = {
        { spellId = 17803, rank = 5 }, -- 10%
        { spellId = 17802, rank = 4 }, -- 8%
        { spellId = 17801, rank = 3 }, -- 6%
        { spellId = 17796, rank = 2 }, -- 4%
        { spellId = 17793, rank = 1 }  -- 2%
    }

    local function GetImprovedShadowBoltRank(player)
        for _, talent in ipairs(ISB_TALENTS) do
            if player:HasAura(talent.spellId) then
                return talent.rank
            end
        end
        return 0
    end

    local function OnPlayerSpellCast(event, player, spell, skipCheck)
        if not player or not spell then return end
        if player:GetClass() ~= 9 then return end
        if string.sub(player:GetAccountName(), 1, 6) == "RNDBOT" then return end

        local spellId = spell:GetEntry()
        if not SHADOW_BOLT_SPELLS[spellId] then
            return
        end

        local rank = GetImprovedShadowBoltRank(player)
        if rank == 0 then
            return
        end

        if player:GetItemCount(SOUL_SHARD_ID) >= MAX_SHARDS then
            return
        end

        if math.random(100) <= (rank * CHANCE_PER_RANK) then
            player:AddItem(SOUL_SHARD_ID, 1)
        end
    end

    RegisterPlayerEvent(5, OnPlayerSpellCast)
    print("[WarlockISB] Script loaded successfully!")
    return
end

-- ==========================================
-- КЛИЕНТСКАЯ ЧАСТЬ (тултип таланта)
-- ==========================================
local ISB_SPELL_IDS = {
    [17793] = 2,
    [17796] = 4,
    [17801] = 6,
    [17802] = 8,
    [17803] = 10
}

GameTooltip:HookScript("OnTooltipSetSpell", function(tooltip)
    local _, _, spellId = tooltip:GetSpell()
    if spellId and ISB_SPELL_IDS[spellId] then
        tooltip:AddLine(" ")
        tooltip:AddLine(string.format("Дополнительно: успешное произнесение «Стрелы Тьмы» с вероятностью %d%% создает Осколок души (макс. 32).", ISB_SPELL_IDS[spellId]), 0.1, 1.0, 0.1, true)
        tooltip:Show()
    end
end)
