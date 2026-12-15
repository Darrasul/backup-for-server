local NPC_MINIGOB_MANABONK = 32838

local function OnMinigobSpawn(event, creature)
    creature:DespawnOrUnsummon(0)
end

RegisterCreatureEvent(NPC_MINIGOB_MANABONK, 5, OnMinigobSpawn)
