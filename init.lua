dofile_once("data/scripts/perks/perk.lua")

-- Progression tiers ordered from shallowest (HM 1) to deepest (HM 6).
-- Y-ranges correspond to the main-path Holy Mountain depths in pixels.
local PROGRESSION_TIERS = {
	{
		id = "hm1",
		name = "Holy Mountain 1 (Coal Pits)",
		flag = "rl_prog_unlocked_hm1",
		perk_id = "REMOVE_FOG_OF_WAR",
		min_y = 1100,
		max_y = 1700,
	},
	{
		id = "hm2",
		name = "Holy Mountain 2 (Snowy Depths)",
		flag = "rl_prog_unlocked_hm2",
		perk_id = "EDIT_WANDS_EVERYWHERE",
		min_y = 2600,
		max_y = 3300,
	},
	{
		id = "hm3",
		name = "Holy Mountain 3 (Hiisi Base)",
		flag = "rl_prog_unlocked_hm3",
		perk_id = "FASTER_LEVITATION",
		min_y = 4700,
		max_y = 5400,
	},
	{
		id = "hm4",
		name = "Holy Mountain 4 (Underground Jungle)",
		flag = "rl_prog_unlocked_hm4",
		perk_id = "MOVEMENT_FASTER",
		min_y = 6200,
		max_y = 6900,
	},
	{
		id = "hm5",
		name = "Holy Mountain 5 (The Vault)",
		flag = "rl_prog_unlocked_hm5",
		perk_id = "NO_MORE_SHUFFLE",
		min_y = 8300,
		max_y = 9000,
	},
	{
		id = "hm6",
		name = "Holy Mountain 6 (Temple of the Art)",
		flag = "rl_prog_unlocked_hm6",
		perk_id = "ATTRACT_ITEMS",
		min_y = 10300,
		max_y = 11100,
	},
}

local function grant_perk_to_player(player_entity, perk_id)
	local x, y = EntityGetTransform(player_entity)
	local perk_entity = perk_spawn(x, y, perk_id)
	if perk_entity ~= nil then
		-- Parameters: perk_entity, player_entity, perk_name, do_cosmetic_fx, kill_other_perks
		perk_pickup(perk_entity, player_entity, EntityGetName(perk_entity), false, false)
	end
end

-- 1. Grant unlocked perks at the start of a new run
function OnPlayerSpawned(player_entity)
	-- Guard against Save & Quit / Reload re-triggering starter perks
	if GlobalsGetValue("RL_PROG_STARTER_PERKS_APPLIED", "0") == "1" then
		return
	end
	GlobalsSetValue("RL_PROG_STARTER_PERKS_APPLIED", "1")

	local unlocked_count = 0
	for _, tier in ipairs(PROGRESSION_TIERS) do
		if HasFlagPersistent(tier.flag) then
			grant_perk_to_player(player_entity, tier.perk_id)
			unlocked_count = unlocked_count + 1
		end
	end

	if unlocked_count > 0 then
		GamePrintImportant(
			"Roguelite Progression Active",
			"Granted " .. tostring(unlocked_count) .. " unlocked Holy Mountain perk(s)."
		)
	end
end

-- 2. Check every 60 frames (~1 second) if the player entered a new Holy Mountain
function OnWorldPostUpdate()
	if GameGetFrameNum() % 60 ~= 0 then
		return
	end

	local players = EntityGetWithTag("player_unit")
	if players == nil or #players == 0 then
		return
	end

	local player = players[1]
	local x, y = EntityGetTransform(player)

	-- Restrict to main world X bounds (avoid Parallel Worlds triggering early tiers)
	if x < -17920 or x > 17920 then
		return
	end

	local biome_name = BiomeMapGetName(x, y)
	if biome_name ~= "$biome_holymountain" then
		return
	end

	for _, tier in ipairs(PROGRESSION_TIERS) do
		if y >= tier.min_y and y <= tier.max_y then
			if not HasFlagPersistent(tier.flag) then
				AddFlagPersistent(tier.flag)
				GamePrintImportant(
					"Permanent Unlock: " .. tier.name,
					"You will now start future runs with this zone's perk!"
				)
			end
			break
		end
	end
end