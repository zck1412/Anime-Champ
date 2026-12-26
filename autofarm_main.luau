-- ACX Studio: Complete Horizontal Sleek Hub (Auto Farm, Quests, Teleports, Merchants, Rewards, Summon, Traits, Units, Raids/Stages & Auto-Exec)

local SCRIPT_VERSION = "v1.1.1"
local RAID_TIER_MENU_FLOOR = 30

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = select(2, pcall(game.GetService, game, "VirtualInputManager"))
if typeof(VirtualInputManager) ~= "Instance" then VirtualInputManager = nil end
local CollectionService = game:GetService("CollectionService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local PathfindingService = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")

if not game:IsLoaded() then game.Loaded:Wait() end

do
	local cfgFolder = ReplicatedStorage:WaitForChild("Config", 10)
	if not cfgFolder then
		warn("[ACX] Config folder not replicated after 10s; continuing anyway")
	end
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)

local EXISTING_GUI_NAME = "PotassiumAutoFarmUI"
do
	local env = (getgenv and getgenv()) or _G
	if type(env.__ACX_SHUTDOWN) == "function" then pcall(env.__ACX_SHUTDOWN) end
end
do
	local okH0, hui0 = pcall(function() return gethui and gethui() end)
	local okCG0, cg0 = pcall(game.GetService, game, "CoreGui")
	local containers = {}
	if okH0 and hui0 then table.insert(containers, hui0) end
	if okCG0 and cg0 then table.insert(containers, cg0) end
	if PlayerGui then table.insert(containers, PlayerGui) end
	for _, c in ipairs(containers) do
		pcall(function()
			local o = c:FindFirstChild(EXISTING_GUI_NAME)
			if o then o:Destroy() end
		end)
	end
end

local safeRequire do
	local okEx, exName = pcall(function() return type(identifyexecutor) == "function" and identifyexecutor() or "" end)
	local isXeno = (okEx and tostring(exName):lower():find("xeno") ~= nil)
	local requireBlocked = false
	safeRequire = function(inst)
		if typeof(inst) ~= "Instance" or not inst:IsA("ModuleScript") or requireBlocked then return nil end
		local getId = getthreadidentity or getidentity or (syn and syn.get_thread_identity)
		local setId = setthreadidentity or setidentity or (syn and syn.set_thread_identity)
		if type(setId) == "function" then
			local okG, prevId = false, nil
			if type(getId) == "function" then okG, prevId = pcall(getId) end
			pcall(setId, 2)
			local ok, res = pcall(require, inst)
			if okG and type(prevId) == "number" then pcall(setId, prevId) end
			if ok and res ~= nil then return res end
			if isXeno then
				requireBlocked = true
				return nil
			end
			if type(res) == "string" and res:find("non%-RobloxScript") then
				requireBlocked = true
			end
			return nil
		end
		local ok, res = pcall(require, inst)
		if ok and res ~= nil then return res end
		if type(res) == "string" and res:find("non%-RobloxScript") then
			requireBlocked = true
		end
		return nil
	end
end

local Shared = ReplicatedStorage:WaitForChild("Shared", 10)
local Config = ReplicatedStorage:WaitForChild("Config", 10)
local Client = ReplicatedStorage:WaitForChild("Client", 10)
local ClientServices = Client and Client:WaitForChild("services", 5)

local ClientDataService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientDataService"))
local ClientChampionAbilityService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientChampionAbilityService"))
local ClientHubWarpService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientHubWarpService"))
local ClientLobbyService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientLobbyService"))
local ClientMatchResultsService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientMatchResultsService"))
local TraitDefs = safeRequire(Shared and Shared:FindFirstChild("TraitDefs"))
local CharacterDefs = safeRequire(Shared and Shared:FindFirstChild("CharacterDefs"))
local ItemDefs = safeRequire(Shared and Shared:FindFirstChild("ItemDefs"))
local BannerRules = safeRequire(Shared and Shared:FindFirstChild("BannerRules"))
local ChampionRanking = safeRequire(Shared and Shared:FindFirstChild("ChampionRanking"))
local ChampionLevelCap = safeRequire(Shared and Shared:FindFirstChild("ChampionLevelCap"))
local HubWarpShared = safeRequire(Shared and Shared:FindFirstChild("HubWarp"))
local ChestClaimants = safeRequire(Shared and Shared:FindFirstChild("ChestClaimants"))
local QuestLogic = safeRequire(Shared and Shared:FindFirstChild("QuestLogic"))
local BannerConfig = safeRequire(Config and Config:FindFirstChild("BannerConfig"))
local RarityConfig = safeRequire(Config and Config:FindFirstChild("RarityConfig"))
local LevelConfig = safeRequire(Config and Config:FindFirstChild("LevelConfig"))
local EquipSlotsConfig = safeRequire(Config and Config:FindFirstChild("EquipSlotsConfig"))
local QuestsConfig = safeRequire(Config and Config:FindFirstChild("Quests"))
local MerchantCatalog = safeRequire(Config and Config:FindFirstChild("MerchantCatalog"))
local RaidRunConfig = safeRequire(Config and Config:FindFirstChild("RaidRun"))
local MissionsConfig = safeRequire(Config and Config:FindFirstChild("Missions"))
local OverworldMode = safeRequire(Config and Config:FindFirstChild("OverworldMode"))
local DungeonConfig = safeRequire(Config and Config:FindFirstChild("Dungeon"))

local ECS = {
	world = safeRequire(Shared and Shared:FindFirstChild("ecs") and Shared.ecs:FindFirstChild("world")),
	Components = safeRequire(Shared and Shared:FindFirstChild("Components")),
	TeamUtils = safeRequire(Shared and Shared:FindFirstChild("utils") and Shared.utils:FindFirstChild("TeamUtils")),
	Packs = safeRequire(Shared and Shared:FindFirstChild("combat") and Shared.combat:FindFirstChild("Packs")),
	replicator = safeRequire(Client and Client:FindFirstChild("replicator")),
	HostileFocus = safeRequire(Client and Client:FindFirstChild("HostileFocus")),
}

local function getLocalPlayerEcsEntity()
	if not ECS.world or not ECS.Components or not ECS.Components.Player then return nil end
	for e, p in ECS.world:query(ECS.Components.Player):iter() do
		if p == LocalPlayer then return e end
	end
	return nil
end

local function scanEcsUnits()
	local cache = ECS.scanCache
	if cache and (os.clock() - ECS.scanAt) < 0.1 then
		return cache[1], cache[2], cache[3], cache[4]
	end
	local hostiles, champions, packByModel, sealedHostiles = {}, {}, {}, {}
	if not ECS.world or not ECS.Components or not ECS.Components.CharacterModel or not ECS.Components.Team then
		return hostiles, champions, packByModel, sealedHostiles
	end
	local lpEnt = getLocalPlayerEcsEntity()
	for e, mdl in ECS.world:query(ECS.Components.CharacterModel):with(ECS.Components.Team):iter() do
		local sealed = ECS.Components.Sealed and ECS.world:has(e, ECS.Components.Sealed)
		local targetable = ECS.Components.Targetable and ECS.world:has(e, ECS.Components.Targetable)
		local isHostile = lpEnt and ECS.TeamUtils and ECS.TeamUtils.areEntitiesHostile and ECS.TeamUtils.areEntitiesHostile(lpEnt, e)
		if isHostile then
			if targetable and not sealed then
				hostiles[mdl] = e
				if ECS.Packs and ECS.Packs.packOf then packByModel[mdl] = ECS.Packs.packOf(e) end
			else
				sealedHostiles[mdl] = true
			end
		else
			champions[mdl] = e
		end
	end
	-- don't cache before the local player's entity exists, or nothing reads as hostile
	if lpEnt then
		ECS.scanCache, ECS.scanAt = { hostiles, champions, packByModel, sealedHostiles }, os.clock()
	end
	return hostiles, champions, packByModel, sealedHostiles
end

-- Exclude all Champion models (your own & other players') from enemy & drop targeting
local CHAMPION_MODEL_NAMES = {}
if CharacterDefs and CharacterDefs.ids then
	local okIds, ids = pcall(CharacterDefs.ids)
	if okIds and type(ids) == "table" then
		for _, cid in ipairs(ids) do
			CHAMPION_MODEL_NAMES[cid] = true
			local okD, def = pcall(CharacterDefs.get, cid)
			if okD and type(def) == "table" and def.shinyModel then CHAMPION_MODEL_NAMES[def.shinyModel] = true end
		end
	end
end

local function isChampionModel(model)
	if not model then return false end
	local hostiles, champions = scanEcsUnits()
	if hostiles[model] then return false end
	if champions[model] then return true end
	return CHAMPION_MODEL_NAMES[model.Name] == true
end

local getDataSnapshot do
	local cachedGcSnapshot, lastGcScanAt = nil, 0
	getDataSnapshot = function()
		if ClientDataService and ClientDataService.GetStore then
			local ok, store = pcall(ClientDataService.GetStore)
			if ok and store then
				local okG, snap = pcall(function() return store:get() end)
				if okG and snap then return snap end
			end
		end
		if cachedGcSnapshot and type(rawget(cachedGcSnapshot, "Champions")) == "table" then
			return cachedGcSnapshot
		end
		if (os.clock() - lastGcScanAt) < 5 then
			return nil
		end
		lastGcScanAt = os.clock()
		if type(getgc) == "function" then
			local okGc, gc = pcall(getgc, true)
			if okGc and type(gc) == "table" then
				for _, v in ipairs(gc) do
					if type(v) == "table" and type(rawget(v, "Champions")) == "table" and type(rawget(v, "Items")) == "table" and rawget(v, "EquippedChampions") ~= nil then
						cachedGcSnapshot = v
						return v
					end
				end
			end
		end
		return nil
	end
end

local function getDefaultBoonPriority()
	local order = {}
	if RaidRunConfig and RaidRunConfig.getBoonIds then
		local ok, ids = pcall(RaidRunConfig.getBoonIds)
		if ok and type(ids) == "table" then
			for _, id in ipairs(ids) do table.insert(order, id) end
		end
	end
	if #order == 0 then
		order = { "second_wind", "giant_slayer", "showdown", "grievous_wounds", "double_dose", "no_respite", "killer_instinct", "mend", "overload", "quickcast", "elemental_fury", "hold_the_line", "shatter", "deadeye", "finisher", "behind_the_shield", "triage" }
	end
	return order
end

local function getBestBoonPriority()
	local order = {
		"giant_slayer", "overload", "elemental_fury", "killer_instinct", "double_dose",
		"no_respite", "quickcast", "deadeye", "finisher", "shatter", "behind_the_shield",
		"showdown", "brace", "second_wind", "overtime", "mend", "triage", "hold_the_line",
		"grievous_wounds",
	}
	local seen = {}
	for _, id in ipairs(order) do seen[id] = true end
	if RaidRunConfig and RaidRunConfig.getBoonIds then
		local ok, ids = pcall(RaidRunConfig.getBoonIds)
		if ok and type(ids) == "table" then
			for _, id in ipairs(ids) do
				if not seen[id] then
					table.insert(order, id)
					seen[id] = true
				end
			end
		end
	end
	return order
end

local function getChoiceId(choice)
	if type(choice) == "table" then
		return choice.id or choice.boonId or choice.cardId or choice.value or choice.key or choice.name
	end
	return choice
end

local function normalizeBoonId(choice)
	local raw = getChoiceId(choice)
	if raw == nil then return nil end
	local text = tostring(raw)
	local lowText = string.lower(text)
	if RaidRunConfig and RaidRunConfig.getBoonIds and RaidRunConfig.getBoon then
		local ok, ids = pcall(RaidRunConfig.getBoonIds)
		if ok and type(ids) == "table" then
			for _, id in ipairs(ids) do
				if lowText == string.lower(tostring(id)) then return id end
				local okB, def = pcall(RaidRunConfig.getBoon, id)
				if okB and type(def) == "table" and lowText == string.lower(tostring(def.name or "")) then return id end
			end
		end
	end
	return text
end

local CHOICES = {
	RANGE = { {label="Unlimited",value=0}, {label="Nearest 50",value=50}, {label="Nearest 100",value=100}, {label="Nearest 250",value=250}, {label="Nearest 500",value=500} },
	MOVE = { {label="Tween (Smooth)",value="Tween"}, {label="Instant TP",value="Instant"} },
	SPEED = { {label="Slow (45)",value=45}, {label="Normal (90)",value=90}, {label="Fast (140)",value=140}, {label="Turbo (220)",value=220} },
	ABILITY_INTERVAL = { {label="250 ms",value=0.25}, {label="500 ms",value=0.5}, {label="1.0 s",value=1.0}, {label="1.5 s",value=1.5}, {label="2.0 s",value=2.0}, {label="3.0 s",value=3.0}, {label="5.0 s",value=5.0} },
	PULL_COUNT = { {label="1x Pull",value=1}, {label="5x Pull",value=5}, {label="10x Pull",value=10}, {label="15x Pull",value=15}, {label="20x Pull",value=20}, {label="25x Pull",value=25}, {label="30x Pull",value=30}, {label="40x Pull",value=40}, {label="50x Pull",value=50} },
	PULL_DELAY = { {label="100 ms (Max)",value=0.1}, {label="200 ms",value=0.2}, {label="350 ms",value=0.35}, {label="600 ms",value=0.6} },
	BOOSTER = { {label="None",value="none"}, {label="Luck Booster",value="luck_booster"}, {label="Super Luck Booster",value="super_luck_booster"}, {label="Ultra Luck Booster",value="ultra_luck_booster"} },
	TRAIT_SLOT = { {label="Slot 1 Only",value=1}, {label="Slot 2 Only",value=2}, {label="Both Slots (1 & 2)",value=0} },
	TRAIT_POOL = { {label="Normal (Trait Tokens)",value="normal"}, {label="Holiday (Holiday Tokens)",value="holiday"} },
	TOKEN_RESERVE = { {label="No Reserve (0)",value=0}, {label="Reserve 10",value=10}, {label="Reserve 25",value=25}, {label="Reserve 50",value=50}, {label="Reserve 100",value=100} },
	TP_CATEGORY = { {label="Worlds",value="Worlds"}, {label="Champion City Hub",value="Hub"}, {label="NPCs",value="NPCs"}, {label="Boss Gates",value="BossGates"}, {label="Banners",value="Banners"}, {label="Merchants",value="Merchants"}, {label="Machines",value="Machines"} },
	MERCHANT_CURRENCY = { {label="Gold Merchant (Gold)",value="GoldMerchant"}, {label="Raid Merchant (Raid Medals)",value="RaidMerchant"}, {label="Tower Merchant (Tower Coins)",value="TowerMerchant"}, {label="Candy Cane Merchant",value="CandyCaneMerchant"}, {label="Defense Merchant",value="DefenseMerchant"}, {label="Shard Merchant",value="ShardMerchant"} },
	TOWER_TYPE = { {label="Infinite Tower",value="infinite"}, {label="Elemental Tower",value="elemental"} },
	STAT_GRADE = { {label="A or Better",value="A"}, {label="S or Better",value="S"}, {label="SS or Better (3*+)",value="SS"}, {label="SSS Only (3*+)",value="SSS"} },
	STAT_NAMES = { {label="Strength",value="strength"}, {label="Spirit",value="spirit"}, {label="Vitality",value="vitality"} },
	REWARD_SOURCE = { {label="Daily Bonus",value="daily_bonus"}, {label="Holiday Calendar",value="holiday_calendar"}, {label="Milestones",value="milestones"}, {label="Season Pass",value="season_pass"}, {label="Countdown Pack",value="countdown_pack"}, {label="Free Store Claims",value="free_store"}, {label="Discoveries",value="discoveries"}, {label="Essence Extractor",value="extractor"}, {label="Optional Gifts (Removes F2P)",value="gifts"} },
	AFTER_MATCH_VOTE = { {label="Retry",value="retry"}, {label="Next",value="next"}, {label="Return to Lobby",value="lobby"} },
	DEFENSE_BOSS_STOP_WAVE = { {label="Disabled",value=0}, {label="Wave 25",value=25}, {label="Wave 30",value=30} },
	RETURN_SERVER_MODE = { {label="Lobby (Normal)",value="lobby"}, {label="Emptiest Public Server",value="emptiest"}, {label="Previous Server Before Run",value="previous"}, {label="Saved Private Server",value="saved"} },
	UI_SCALE = { {label="Auto (Fit Screen)",value=0}, {label="50%",value=0.5}, {label="65%",value=0.65}, {label="75%",value=0.75}, {label="85%",value=0.85}, {label="100% (Default)",value=1.0}, {label="115%",value=1.15}, {label="125%",value=1.25} },
	SLOT_KEYCODES = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine, Enum.KeyCode.Zero },
	FALLBACK_RAIDS = {
		{ label = "Marines", value = "marines" },
		{ label = "Ant Hive", value = "ant_hive" },
		{ label = "Fire Clan", value = "fire_clan" },
		{ label = "Curse City", value = "curse_city" },
		{ label = "Holiday Raid", value = "christmas" },
	},
	FALLBACK_BANNERS = {
		{ id = "alien", name = "First King" },
		{ id = "pirate", name = "Fire Devil" },
		{ id = "ninja", name = "Wood Sage" },
		{ id = "city", name = "Solo Hunter" },
		{ id = "ant", name = "Special Grade" },
	},
	FALLBACK_MISSIONS = {
		{ label = "Save the Scout [alien]", value = "alien_rescue" },
		{ label = "Corner the General [alien]", value = "alien_corner" },
		{ label = "The Stockade Keys [pirate]", value = "pirate_lieutenant" },
		{ label = "Jailbreak [pirate]", value = "pirate_jailbreak" },
		{ label = "The Dig [pirate]", value = "pirate_cove" },
		{ label = "The Sealed Spire [ninja]", value = "ninja_spire" },
		{ label = "Put Out the Fires [ninja]", value = "ninja_fire_clan" },
		{ label = "Thunder Road [ninja]", value = "ninja_lightning_clan" },
		{ label = "Into the Dunes [ninja]", value = "ninja_sand_clan" },
		{ label = "The Water Hideout [ninja]", value = "ninja_water_clan" },
		{ label = "Deeper Dig [ninja]", value = "pirate_deeper_dig" },
		{ label = "The Quiet Veil [city]", value = "city_quiet_veil" },
		{ label = "The Deep Veil [city]", value = "city_deep_veil" },
		{ label = "The Chase [city]", value = "city_veil_chase" },
		{ label = "Lesson: The Chant [city]", value = "city_drill_chant" },
		{ label = "Lesson: The Wall [city]", value = "city_drill_wall" },
		{ label = "Lesson: The Nest [city]", value = "city_nest" },
		{ label = "The Exam [city]", value = "city_exam" },
		{ label = "Deeper Still [city]", value = "pirate_deeper_still" },
		{ label = "The Bottom [city]", value = "pirate_the_bottom" },
		{ label = "Scout the Palace [ant]", value = "ant_scout" },
		{ label = "The First Rift [ant]", value = "ant_first_rift" },
		{ label = "The Second Rift [ant]", value = "ant_second_rift" },
		{ label = "The Last Rift [ant]", value = "ant_last_rift" },
	},
	FALLBACK_TRAITS = {
		{ label = "Accurate I [Rare]", value = "Accurate1" },
		{ label = "Accurate II [Epic]", value = "Accurate2" },
		{ label = "Accurate III [Legendary]", value = "Accurate3" },
		{ label = "Agile I [Rare]", value = "Agile1" },
		{ label = "Agile II [Epic]", value = "Agile2" },
		{ label = "Agile III [Legendary]", value = "Agile3" },
		{ label = "Barbed [Legendary]", value = "Barbed" },
		{ label = "Boxer [Mythic]", value = "Boxer" },
		{ label = "Champion [Secret]", value = "Champion" },
		{ label = "Commander [Mythic]", value = "Commander" },
		{ label = "Concussive [Legendary]", value = "Concussive" },
		{ label = "Crimson Demon [Mythic]", value = "CrimsonDemon" },
		{ label = "Deadeye [Mythic]", value = "Deadeye" },
		{ label = "Draconic [Mythic]", value = "Draconic" },
		{ label = "Executioner [Legendary]", value = "Executioner" },
		{ label = "Genius I [Rare]", value = "Genius1" },
		{ label = "Genius II [Epic]", value = "Genius2" },
		{ label = "Genius III [Legendary]", value = "Genius3" },
		{ label = "Giant [Mythic]", value = "Giant" },
		{ label = "Honoured One [Secret]", value = "HonouredOne" },
		{ label = "Lightspeed [Secret]", value = "Lightspeed" },
		{ label = "Lucky [Mythic]", value = "Lucky" },
		{ label = "Rich I [Rare]", value = "Rich1" },
		{ label = "Rich II [Epic]", value = "Rich2" },
		{ label = "Rich III [Legendary]", value = "Rich3" },
		{ label = "Searing [Legendary]", value = "Searing" },
		{ label = "Sorcerer I [Rare]", value = "Sorcerer1" },
		{ label = "Sorcerer II [Epic]", value = "Sorcerer2" },
		{ label = "Sorcerer III [Legendary]", value = "Sorcerer3" },
		{ label = "Strong I [Rare]", value = "Strong1" },
		{ label = "Strong II [Epic]", value = "Strong2" },
		{ label = "Strong III [Legendary]", value = "Strong3" },
		{ label = "Supporter [Legendary]", value = "Supporter" },
		{ label = "Tactical [Legendary]", value = "Tactical" },
		{ label = "Taunt [Legendary]", value = "Taunt" },
		{ label = "Tough I [Rare]", value = "Tough1" },
		{ label = "Tough II [Epic]", value = "Tough2" },
		{ label = "Tough III [Legendary]", value = "Tough3" },
	},
}

local state = {
	running = true, activeTab = "Farm", farmSubTab = "Combat", raidsSubTab = "Raid",
	autoFarm = false, autoClick = true, autoAbilities = false, autoDefense = false,
	abilitySlots = { [1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=false,[8]=false,[9]=false,[10]=false },
	smartCastEnabled = false,
	shieldBreakSlots = { [1]=true,[2]=false,[3]=false,[4]=false,[5]=false,[6]=false,[7]=false,[8]=false,[9]=false,[10]=false },
	shieldBrokenSlots = { [1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=false,[8]=false,[9]=false,[10]=false },
	smartBudgetCast = false, smartBudgetBasicHits = 2, pendingSkillDmg = nil,
	questPriority = false, prioritizeOverworldBoss = true, prioritizeGemCamps = false, hopForMiniBoss = false, lastServerHop = 0, scriptLoadedAt = os.clock(), visitedHopServers = {}, moveMode = "Tween", autoWorldTravel = true, autoRetreatOnStop = true,
	farmWorld = "Current", maxRange = 0, tweenSpeed = 90, offsetZ = 6, offsetY = 0, engageRange = 18,
	abilityInterval = 1.0, lastAbilityTime = 0, lastTravelAttempt = 0, selectedEnemies = {}, desertEnemies = {},
	activeTween = nil, currentTarget = nil, clickedTarget = nil,
	autoOpenChests = false, openKeyChests = false, lastChestCheck = 0,
	autoEvent = false, eventLootTeamSlot = 0, eventInterval = 0, autoCandyCaneStorm = false,
	eventRespawnAt = 0, eventHandledAt = 0,
	autoGetQuests = false, fullAutoQuest = false, includeDailyQuests = false, includeWeeklyQuests = true, includeStageQuests = false,
	autoClaimFinishedQuests = true, autoNpcTravel = true, questMap = "Current", selectedQuestlines = {},
	questCheckInterval = 12, lastQuestCheck = 0, lastClaimQuestCheck = 0, isDoingQuestAction = false,
	autoBoss = false, bossWorld = "Current", autoRepairGate = true, autoChallengeBoss = true, autoOpenChest = true,
	bossCooldownEnd = 0, isDoingBossRun = false,
	tpCategory = "Worlds", autoBuyMerchants = false,
	selectedMerchants = { GoldMerchant=false, RaidMerchant=false, TowerMerchant=false },
	selectedMerchantItems = {}, merchantItemQtys = {}, lastMerchantCheck = 0,
	autoClaimRewards = false, autoFrozenHearts = false, lastFrozenHeartCheck = 0,
	autoChristmasGifts = false, lastChristmasGiftCheck = 0, christmasGiftArea = nil,
	rewardSources = { daily_bonus=true, holiday_calendar=true, milestones=true, season_pass=true, countdown_pack=true, free_store=true, discoveries=true, extractor=true, gifts=false },
	lastRewardCheck = 0,
	autoSummon = false, summonBanner = "alien", summonCount = 10, summonBooster = "none", summonDelay = 0.1,
	skipAnimation = true, stopSummonTargets = {}, autoLockHigh = true, autoDismantle = false,
	dismantleRarities = { Common=true, Rare=true }, lastSummonTime = 0,
	autoTraitReroll = false, traitUnitUid = nil, traitSlot = 1, traitPool = "normal", targetTraits = {}, traitSafetyGuard = true, traitMinTokens = 0, lastTraitTime = 0,
	unitSelectedUid = nil, unitFeedFruit = "auto", unitBulkRarities = { Common=true, Rare=true }, unitShinyGuard = true,
	autoStatReroll = false, statLocks = {}, statTargetGrade = "S", lastStatTime = 0,
	autoEquipBestBase = false, lastEquipCheck = 0,
	autoRaid = false, raidBaseId = "marines", raidTier = 1, raidAutoStart = true, raidAutoEngage = true, raidSafeWeepingBud = false, raidPrioritizeGemChest = true, raidAutoNextTier = false, lastBudRetreatAt = 0,
	raidChestSwapTeam = false, raidLootTeamSlot = 2, _raidPrevTeamSlot = nil,
	raidPriority = {}, raidSelectedMaps = {}, raidNoOfferedMatch = false,
	autoVoteBoons = true, autoReadyNextStage = true, boonPriority = getDefaultBoonPriority(),
	lastRaidAction = 0, lastIntermissionVoted = "", raidCooldownEnd = 0, raidCooldownUnixEnd = 0, raidWaitFallbackFarm = true, raidWaitWarped = false,
	taskPriority = { "autoRaid", "autoStage", "autoTower", "autoDungeon", "autoBoss", "fullAutoQuest", "autoFarm" },
	TASK_META = {
		autoRaid = "Auto Raid",
		autoStage = "Raid(Quest)",
		autoTower = "Auto Tower",
		autoDungeon = "Auto Dungeon",
		autoBoss = "Auto Overworld Boss",
		fullAutoQuest = "Full Auto Quest",
		autoFarm = "Auto Farm",
	},
	autoDungeon = false, dungeonId = "castle", dungeonRank = "E", dungeonAutoStart = true, dungeonAutoEngage = true, dungeonAutoOpenGate = true, dungeonAutoChests = true, dungeonChestSwapTeam = false, dungeonLootTeamSlot = 2, _dungeonPrevTeamSlot = nil, lastDungeonAction = 0, lastDungeonGateAt = 0,
	autoTower = false, towerId = "infinite", towerAutoStart = true, towerAutoEngage = true, towerAutoClaim = true,
	towerSwitchTeam = false, towerTeamSlot = 1, towerTeamSlots = { [1] = true }, towerTeamIdx = 1, _towerPrevTeamSlot = nil,
	pendingTowerResult = nil, lastTowerAction = 0,
	raidAutoBestBoons = true,
	defenseAutoStart = true, defenseAutoWave = true, defenseAutoRetry = true, defenseStopBossWave = 0,
	defensePrioritizeGemChest = true, defenseAutoPostGuards = true, defenseAutoPickCards = true, defenseAutoBestCards = true,
	_defenseRunId = nil, _defenseReserves = {}, _defensePosts = {}, _defenseAssignAt = {}, _defensePickAt = 0,
	autoStage = false, stageMissionId = "alien_rescue", stageAutoStart = true, stageAutoEngage = true,
	autoSkipCutscenes = true, afterMatchVote = "retry", lastCutsceneSkip = 0,
	returnServerMode = "lobby", savedServerPlaceId = 0, savedServerJobId = "", savedServerIsPrivate = false,
	preRunPlaceId = 0, preRunJobId = "", preRunIsPrivate = false,
	pendingPostRunReturn = false, autoReturnPostRun = true, lastReturnAttempt = 0,
	customReturnPending = false, customReturnAttemptAt = 0, customReturnFailed = false, customReturnFailedAt = 0,
	autoExecuteOnTeleport = false, queuedTeleportHook = false, antiAfk = true, connections = {},
	configSubTab = "General", uiScale = 0, afkBlackScreen = false, afkSessionSeconds = 0,
	afkEarnedGems = 0, afkEarnedGold = 0, afkEarnedMedals = 0,
	afkLastGems = nil, afkLastGold = nil, afkLastMedals = nil,
	afkLastTickAt = 0, afkLastSaveAt = 0, afkHiddenGuis = {},
	webhookEnabled = false, webhookRaidDrops = true, webhookUrl = "", webhookInterval = 300, lastWebhookUnix = 0, webhookSending = false, webhookLastStatus = "Ready",
	raidRunDrops = {}, raidSessionDrops = {},
	_updateConfigs = {
		CandyStorm = safeRequire(Config and Config:FindFirstChild("CandyStorm")),
		CanyonRace = safeRequire(Config and Config:FindFirstChild("CanyonRace")),
		FrozenHearts = safeRequire(Config and Config:FindFirstChild("FrozenHearts")),
	},
}

-- Persistence & Auto-Execute on Teleport
local CFG_FOLDER, CFG_PATH = "ACXStudio", "ACXStudio/config.json"
local PERSIST_KEYS = {
	"activeTab","farmSubTab","raidsSubTab","configSubTab","uiScale","autoFarm","autoClick","autoAbilities","abilitySlots","smartCastEnabled","shieldBreakSlots","shieldBrokenSlots","smartBudgetCast","smartBudgetBasicHits","questPriority","prioritizeOverworldBoss","prioritizeGemCamps","hopForMiniBoss","moveMode",
	"autoWorldTravel","autoRetreatOnStop","farmWorld","maxRange","tweenSpeed","abilityInterval","selectedEnemies","desertEnemies",
	"autoOpenChests","openKeyChests","autoGetQuests","fullAutoQuest","includeDailyQuests","includeWeeklyQuests","includeStageQuests",
	"autoEvent","eventLootTeamSlot","eventInterval","eventRespawnAt","eventHandledAt","autoCandyCaneStorm",
	"autoClaimFinishedQuests","autoNpcTravel","questMap","selectedQuestlines","autoBoss","bossWorld","autoRepairGate",
	"autoChallengeBoss","autoOpenChest","selectedMerchants","selectedMerchantItems","merchantItemQtys","autoBuyMerchants",
	"autoClaimRewards","autoFrozenHearts","autoChristmasGifts","autoDefense","defenseAutoStart","defenseAutoWave","defenseAutoRetry","defenseStopBossWave","defensePrioritizeGemChest","defenseAutoPostGuards","defenseAutoPickCards","defenseAutoBestCards","rewardSources","autoSummon","summonBanner","summonCount","summonBooster","summonDelay","skipAnimation",
	"stopSummonTargets","autoLockHigh","autoDismantle","dismantleRarities","traitUnitUid","traitSlot","targetTraits",
	"traitSafetyGuard","traitPool","traitMinTokens","unitSelectedUid","unitFeedFruit","unitBulkRarities","unitShinyGuard","statLocks","statTargetGrade","autoEquipBestBase",
	"autoRaid","raidBaseId","raidTier","raidAutoStart","raidAutoEngage","raidSafeWeepingBud","raidPrioritizeGemChest","raidAutoNextTier","raidChestSwapTeam","raidLootTeamSlot","raidPriority","raidSelectedMaps","raidWaitFallbackFarm","raidCooldownUnixEnd","taskPriority","autoVoteBoons","raidAutoBestBoons","autoReadyNextStage","boonPriority","antiAfk",
	"autoTower","towerId","towerAutoStart","towerAutoEngage","towerAutoClaim","towerSwitchTeam","towerTeamSlot","towerTeamSlots",
	"autoDungeon","dungeonId","dungeonRank","dungeonAutoStart","dungeonAutoEngage","dungeonAutoOpenGate","dungeonAutoChests","dungeonChestSwapTeam","dungeonLootTeamSlot",
	"autoStage","stageMissionId","stageAutoStart","stageAutoEngage","autoSkipCutscenes","afterMatchVote",
	"returnServerMode","savedServerPlaceId","savedServerJobId","savedServerIsPrivate","preRunPlaceId","preRunJobId","preRunIsPrivate","pendingPostRunReturn",
	"autoReturnPostRun","autoExecuteOnTeleport","afkBlackScreen","afkSessionSeconds","afkEarnedGems","afkEarnedGold","afkEarnedMedals","afkLastGems","afkLastGold","afkLastMedals","webhookEnabled","webhookRaidDrops","webhookUrl","webhookInterval","lastWebhookUnix",
}

local fs = {}
function fs.isFile(path)
	if type(isfile) ~= "function" then return false end
	local ok, res = pcall(isfile, path)
	return ok and res == true
end
function fs.readFile(path)
	if type(readfile) ~= "function" then return nil end
	local ok, res = pcall(readfile, path)
	return (ok and type(res) == "string") and res or nil
end
function fs.ensureCfgFolder()
	if type(isfolder) == "function" then
		local ok, exists = pcall(isfolder, CFG_FOLDER)
		if ok and exists then return true end
	end
	if type(makefolder) == "function" then
		return pcall(makefolder, CFG_FOLDER)
	end
	return false
end

local function saveConfig()
	if type(writefile) ~= "function" then return false, "writefile unavailable" end
	fs.ensureCfgFolder()
	local out = {}
	if fs.isFile(CFG_PATH) then
		local raw = fs.readFile(CFG_PATH)
		if raw and raw ~= "" then
			local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
			if okD and type(dec) == "table" then out = dec end
		end
	end
	for _, k in ipairs(PERSIST_KEYS) do out[k] = state[k] end
	local ok, enc = pcall(HttpService.JSONEncode, HttpService, out)
	if not ok then return false, tostring(enc) end
	return pcall(writefile, CFG_PATH, enc)
end

function state._applyConfigTable(dec)
	if type(dec) ~= "table" then return false, "invalid table" end
	local applied = 0
	for _, k in ipairs(PERSIST_KEYS) do
		if dec[k] ~= nil then state[k] = dec[k] applied = applied + 1 end
	end
	if applied == 0 then return false, "no valid config keys" end
	if type(state.desertEnemies) ~= "table" then state.desertEnemies = {} end
	if type(state.selectedEnemies) ~= "table" then state.selectedEnemies = {} end
	if state.activeTab == "Traits" or state.activeTab == "Units" then state.activeTab = "Farm" end
	local cdEnd = tonumber(state.raidCooldownUnixEnd)
	if cdEnd and cdEnd > os.time() then
		state.raidCooldownUnixEnd = cdEnd
		state.raidCooldownEnd = os.clock() + (cdEnd - os.time())
	else
		state.raidCooldownUnixEnd = 0
		state.raidCooldownEnd = 0
	end
	if state.syncRaidCooldown then state.syncRaidCooldown(false) end
	if type(state.taskPriority) ~= "table" or #state.taskPriority == 0 then
		state.taskPriority = { "autoRaid", "autoStage", "autoTower", "autoDungeon", "autoBoss", "fullAutoQuest", "autoFarm" }
	else
		local seenT = {}
		for _, id in ipairs(state.taskPriority) do seenT[id] = true end
		for _, id in ipairs({ "autoRaid", "autoStage", "autoTower", "autoDungeon", "autoBoss", "fullAutoQuest", "autoFarm" }) do
			if not seenT[id] then table.insert(state.taskPriority, id) end
		end
	end
	for _, slotKey in ipairs({ "abilitySlots", "shieldBreakSlots", "shieldBrokenSlots" }) do
		if type(state[slotKey]) == "table" then
			local fixed = {}
			for k, v in pairs(state[slotKey]) do local n = tonumber(k) if n then fixed[n] = (v == true) end end
			local defLimit = (slotKey == "shieldBreakSlots") and 1 or 6
			for i = 1, 10 do if fixed[i] == nil then fixed[i] = (i <= defLimit) end end
			state[slotKey] = fixed
		end
	end
	local towerSlots = {}
	if type(state.towerTeamSlots) == "table" then
		for k, v in pairs(state.towerTeamSlots) do
			local n = tonumber(k)
			if n and n >= 1 and n <= 5 and v == true then towerSlots[n] = true end
		end
	end
	local towerFallback = tonumber(state.towerTeamSlot) or 1
	if towerFallback < 1 or towerFallback > 5 then towerFallback = 1 end
	if next(towerSlots) == nil then towerSlots[towerFallback] = true end
	state.towerTeamSlots = towerSlots
	state.towerTeamSlot = towerFallback
	local stopBossWave = tonumber(state.defenseStopBossWave) or 0
	if stopBossWave ~= 25 and stopBossWave ~= 30 then stopBossWave = 0 end
	state.defenseStopBossWave = stopBossWave
	state.autoEvent = state.autoEvent == true
	state.autoCandyCaneStorm = state.autoCandyCaneStorm == true
	local lootSlot = tonumber(state.eventLootTeamSlot) or 0
	state.eventLootTeamSlot = (lootSlot >= 1 and lootSlot <= 5 and lootSlot % 1 == 0) and lootSlot or 0
	local interval = tonumber(state.eventInterval)
	state.eventInterval = (interval == 30 or interval == 60) and interval or 0
	state.eventRespawnAt = tonumber(state.eventRespawnAt) or 0
	state.eventHandledAt = tonumber(state.eventHandledAt) or 0
	if type(state.boonPriority) ~= "table" or #state.boonPriority == 0 then state.boonPriority = getDefaultBoonPriority() end
	if state.syncRaidMapSettings then state.syncRaidMapSettings() end
	return true
end

local function loadConfig()
	if not fs.isFile(CFG_PATH) then return false end
	local raw = fs.readFile(CFG_PATH)
	if not raw or raw == "" then return false end
	local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
	if not okD or type(dec) ~= "table" then return false end
	return state._applyConfigTable(dec)
end

function state.exportConfigJson()
	local out = {}
	for _, k in ipairs(PERSIST_KEYS) do out[k] = state[k] end
	local ok, enc = pcall(HttpService.JSONEncode, HttpService, out)
	return ok and enc or nil
end

function state.importConfigJson(raw)
	if type(raw) ~= "string" or raw:gsub("%s+", "") == "" then return false, "Empty input" end
	local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
	if not okD or type(dec) ~= "table" then return false, "Invalid JSON" end
	local okA, errA = state._applyConfigTable(dec)
	if not okA then return false, errA end
	saveConfig()
	return true
end

function state.getDefaultRaidPriority()
	local order = {}
	if RaidRunConfig and RaidRunConfig.getBaseIds then
		local ok, ids = pcall(RaidRunConfig.getBaseIds)
		if ok and type(ids) == "table" then
			for _, id in ipairs(ids) do table.insert(order, id) end
		end
	end
	if #order == 0 then order = { "marines", "ant_hive", "fire_clan", "curse_city" } end
	return order
end

function state.syncRaidMapSettings()
	local defOrder, seen = state.getDefaultRaidPriority(), {}
	if type(state.raidPriority) ~= "table" then state.raidPriority = {} end
	if type(state.raidSelectedMaps) ~= "table" then state.raidSelectedMaps = {} end
	local clean = {}
	local validSet = {}
	for _, id in ipairs(defOrder) do validSet[id] = true end
	for _, id in ipairs(state.raidPriority) do
		if validSet[id] and not seen[id] then
			seen[id] = true
			table.insert(clean, id)
		end
	end
	for _, id in ipairs(defOrder) do
		if not seen[id] then
			seen[id] = true
			table.insert(clean, id)
		end
		if state.raidSelectedMaps[id] == nil then
			local isEv = RaidRunConfig and RaidRunConfig.isEventBase and RaidRunConfig.isEventBase(id)
			state.raidSelectedMaps[id] = not isEv
		end
	end
	state.raidPriority = clean
end

function state.getOfferedRaidCandidates()
	local offeredSet, hasOffered = {}, false
	if RaidRunConfig and RaidRunConfig.offeredPairs and QuestsConfig and QuestsConfig.dailyCurrentDay then
		local okP, pL = pcall(function() return RaidRunConfig.offeredPairs(QuestsConfig.dailyCurrentDay()) end)
		if okP and type(pL) == "table" then
			for _, pr in ipairs(pL) do
				if pr.baseId then offeredSet[pr.baseId] = true hasOffered = true end
			end
		end
	end
	state.syncRaidMapSettings()
	local candidates, added = {}, {}
	local function addIfValid(bId)
		local isEvent = RaidRunConfig and RaidRunConfig.isEventBase and RaidRunConfig.isEventBase(bId)
		if bId and bId ~= "" and bId ~= "offered" and not added[bId] and (isEvent or not hasOffered or offeredSet[bId]) then
			added[bId] = true
			table.insert(candidates, bId)
		end
	end
	local selectedIsEvent = state.raidBaseId and state.raidBaseId ~= "" and RaidRunConfig and RaidRunConfig.isEventBase and RaidRunConfig.isEventBase(state.raidBaseId)
	if state.raidBaseId and state.raidBaseId ~= "" and state.raidBaseId ~= "offered" then
		addIfValid(state.raidBaseId)
	end
	if not selectedIsEvent then
		for _, bId in ipairs(state.raidPriority) do
			if state.raidSelectedMaps[bId] ~= false then addIfValid(bId) end
		end
	end
	return candidates, (#candidates == 0)
end

state.syncRaidMapSettings()
pcall(loadConfig)

function state.restoreIdentity()
	if not state.needsElevatedUi then return end
	local getId = getthreadidentity or getidentity or (syn and syn.get_thread_identity)
	local setId = setthreadidentity or setidentity or (syn and syn.set_thread_identity)
	if type(setId) == "function" then
		local okG, cur = false, nil
		if type(getId) == "function" then okG, cur = pcall(getId) end
		if not okG or type(cur) ~= "number" or cur < 7 then
			pcall(setId, 8)
		end
	end
end

local function callAsLocalScript(fn, ...)
	if type(fn) ~= "function" then return false end
	local getId = getthreadidentity or getidentity or (syn and syn.get_thread_identity)
	local setId = setthreadidentity or setidentity or (syn and syn.set_thread_identity)
	local oldId = nil
	if type(getId) == "function" and type(setId) == "function" then
		local okG, cur = pcall(getId)
		if okG and type(cur) == "number" and cur > 2 then
			oldId = cur
			pcall(setId, 2)
		end
	end
	local res = { pcall(fn, ...) }
	if oldId then
		pcall(setId, oldId)
	end
	return table.unpack(res)
end

-- Anti-AFK (Idled hook + periodic keyboard heartbeat without touching mouse)
do
	local function pulseAntiAfk()
		if not state.antiAfk then return end
		if VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.RightControl, false, game)
				task.wait(0.03)
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.RightControl, false, game)
			end)
		else
			pcall(function()
				local vu = game:GetService("VirtualUser")
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
			end)
		end
	end
	table.insert(state.connections, LocalPlayer.Idled:Connect(pulseAntiAfk))
	task.spawn(function()
		while state.running do
			task.wait(120)
			if state.running and state.antiAfk then pulseAntiAfk() end
		end
	end)
end

local function queueTeleportReload()
	local qFunc = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
	if type(qFunc) ~= "function" then return false end
	local env = (getgenv and getgenv()) or _G
	local key = tostring(game.PlaceId) .. ":" .. tostring(game.JobId)
	if env.__ACX_TP_KEY == key then return true end
	local ok, err = pcall(qFunc, [[task.spawn(function()
		repeat task.wait(0.25) until game:IsLoaded()
		local lp = game:GetService("Players").LocalPlayer or game:GetService("Players").PlayerAdded:Wait()
		task.wait(1.0)
		local src = nil
		if type(isfile) == "function" and type(readfile) == "function" then
			local okF, hasF = pcall(isfile, "ACXStudio/autofarm_main.luau")
			if okF and hasF then
				local okR, body = pcall(readfile, "ACXStudio/autofarm_main.luau")
				if okR and type(body) == "string" and #body > 100 then src = body end
			end
		end
		if not src then
			local okH, body = pcall(function()
				return game:HttpGet("https://raw.githubusercontent.com/zck1412/Anime-Champ/refs/heads/main/autofarm_main.luau")
			end)
			if okH and type(body) == "string" and #body > 100 then src = body end
		end
		if src and type(loadstring) == "function" then
			local okL, fn = pcall(loadstring, src)
			if okL and type(fn) == "function" then pcall(fn) end
		end
	end)]])
	if ok then env.__ACX_TP_KEY = key end
	return ok, err
end

local function syncAutoExecuteSetup()
	saveConfig()
	if state.autoExecuteOnTeleport and not state.queuedTeleportHook then
		state.queuedTeleportHook = true
		queueTeleportReload()
	end
end
if not state.teleportRenderHooked then
	state.teleportRenderHooked = true
	table.insert(state.connections, LocalPlayer.OnTeleport:Connect(function()
		if state.afkBlackScreen then
			pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(true) end)
		end
		if state.autoExecuteOnTeleport then
			saveConfig()
			queueTeleportReload()
		end
	end))
end
if state.autoExecuteOnTeleport then task.defer(syncAutoExecuteSetup) end

-- Common Helpers
local function getCharacterParts()
	local char = LocalPlayer.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then return nil, nil, nil end
	return char, hum, hrp
end

function state.enemyHealth(model, entity)
	if entity and ECS.world and ECS.Components and ECS.Components.CurrentHealth then
		local ok, hp = pcall(function() return ECS.world:get(entity, ECS.Components.CurrentHealth) end)
		if ok and type(hp) == "number" then return hp end
	end
	local hum = model:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health or 0
end

local function isEnemyAlive(model)
	if not model or not model.Parent or Players:GetPlayerFromCharacter(model) or isChampionModel(model) then return false end
	if not (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")) then return false end
	local hostiles, _, _, sealed = scanEcsUnits()
	if sealed[model] or (not hostiles[model] and model:FindFirstAncestor("Geometry")) then return false end
	return state.enemyHealth(model, hostiles[model]) > 0
end

do
	local function desertName(name)
		if type(name) ~= "string" then return false end
		if state._updateConfigs.CanyonRace and state._updateConfigs.CanyonRace.AREA and name:lower() == tostring(state._updateConfigs.CanyonRace.AREA):lower() then return true end
		local id = name:lower():gsub("[^%w]", "")
		return id == "desertrace" or id == "desert" or id == "dessert" or id == "dessertrace"
	end

	function state.releasedWorlds()
		if not (OverworldMode and OverworldMode.getReleasedWorlds) then return {} end
		local ok, worlds = pcall(OverworldMode.getReleasedWorlds)
		if not ok or type(worlds) ~= "table" then return {} end
		for _, world in ipairs(worlds) do
			if type(world) == "table" and world.id and (desertName(world.displayName) or desertName(world.id)) then
				state.desertWorldId = world.id
			end
		end
		return worlds
	end

	function state.isDesertWorld(world)
		return world ~= nil and (world == state.desertWorldId or desertName(world))
	end

	state.releasedWorlds()
end

local function resolveWorldName(worldValue)
	local world = worldValue
	if not world or world == "Current" then world = LocalPlayer:GetAttribute("OverworldWorldId") or "All" end
	if state.isDesertWorld(world) then return state.desertWorldId or world end
	return world
end

function state.farmEnemies()
	if state.isDesertWorld(resolveWorldName(state.farmWorld)) then return state.desertEnemies end
	return state.selectedEnemies
end

local function worldOfInstance(inst)
	local maps = workspace:FindFirstChild("Maps")
	if not maps or not inst then return nil end
	local cur = inst
	while cur and cur.Parent do if cur.Parent == maps then return cur.Name end cur = cur.Parent end
	return nil
end

local function isModelInWorld(model, worldName)
	if not worldName or worldName == "All" then return true end
	local owner = model:GetAttribute("WorldId") or model:GetAttribute("OverworldWorldId") or worldOfInstance(model)
	if owner and owner ~= "" then
		return owner == worldName or (state.isDesertWorld(owner) and state.isDesertWorld(worldName))
	end
	local maps = workspace:FindFirstChild("Maps")
	local mapModel = maps and maps:FindFirstChild(worldName)
	if not mapModel or not mapModel:IsA("Model") then
		return not state.isDesertWorld(worldName) or state.isDesertWorld(LocalPlayer:GetAttribute("OverworldWorldId"))
	end
	local hrp = model:IsA("BasePart") and model or (model:FindFirstChild("HumanoidRootPart") or (model:IsA("Model") and model.PrimaryPart))
	if not hrp then return false end
	local ok, cf, size = pcall(function() return mapModel:GetBoundingBox() end)
	if ok and cf and size then
		local rel = cf:PointToObjectSpace(hrp.Position)
		return math.abs(rel.X) <= (size.X * 0.5 + 150) and math.abs(rel.Z) <= (size.Z * 0.5 + 150)
	end
	return (hrp.Position - mapModel:GetPivot().Position).Magnitude <= 1200
end

local function cancelActiveTween()
	if state.activeTween then pcall(function() state.activeTween:Cancel() end) state.activeTween = nil end
end

local function moveToCFrame(hrp, targetCFrame, waitUntilDone)
	if state.moveMode == "Instant" then cancelActiveTween() hrp.CFrame = targetCFrame return end
	local dist = (hrp.Position - targetCFrame.Position).Magnitude
	if dist < 2 then cancelActiveTween() hrp.CFrame = targetCFrame return end
	local dur = math.clamp(dist / math.max(state.tweenSpeed, 10), 0.05, 8)
	cancelActiveTween()
	local tw = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { CFrame = targetCFrame })
	state.activeTween = tw
	tw:Play()
	if waitUntilDone then tw.Completed:Wait() end
end

local function retreatUnits()
	if not state.autoRetreatOnStop then return end
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	local r = net and net:FindFirstChild("RetreatUnits")
	if r and r:IsA("RemoteEvent") then pcall(function() r:FireServer() end) end
end

local function ensureWorldTravel(targetWorld, statusLabel)
	if not state.autoWorldTravel or not targetWorld or targetWorld == "All" then return end
	if LocalPlayer:GetAttribute("OverworldWorldId") == targetWorld or (os.clock() - state.lastTravelAttempt) < 3 then return end
	state.lastTravelAttempt = os.clock()
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	local tr = net and net:FindFirstChild("Overworld_Travel")
	if tr and tr:IsA("RemoteFunction") then
		if statusLabel then statusLabel.Text = "  Traveling to " .. targetWorld .. "..." end
		pcall(function() tr:InvokeServer(targetWorld) end)
		task.wait(1.2)
	end
end

local function triggerPrompt(prompt)
	if not prompt or typeof(prompt) ~= "Instance" or not prompt:IsA("ProximityPrompt") or not prompt:IsDescendantOf(workspace) then return end
	local ok = (type(fireproximityprompt) == "function") and pcall(fireproximityprompt, prompt)
	if not ok then
		pcall(function() prompt:InputHoldBegin() task.wait(math.max(prompt.HoldDuration, 0.05)) prompt:InputHoldEnd() end)
	end
end

local function clickGuiButton(btn)
	if not btn or not btn:IsA("GuiButton") then return false end
	if type(firesignal) == "function" then
		local ok1 = pcall(firesignal, btn.Activated)
		local ok2 = pcall(firesignal, btn.MouseButton1Click)
		if ok1 or ok2 then return true end
	end
	return false
end

local function getPromptPosition(prompt)
	if not prompt or not prompt.Parent then return nil end
	local p = prompt.Parent
	if p:IsA("BasePart") then return p.Position end
	if p:IsA("Attachment") and p.Parent and p.Parent:IsA("BasePart") then return p.Parent.Position end
	if p:IsA("Model") then return p:GetPivot().Position end
	return nil
end

local function findInstancePosition(inst)
	if not inst then return nil end
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Model") then return inst:GetPivot().Position end
	local p = inst:FindFirstChildWhichIsA("BasePart", true)
	return p and p.Position or nil
end

local function findChestPosition(inst, originPos)
	if not inst then return nil end
	local bestPos, bestDist
	for _, prompt in ipairs(inst:GetDescendants()) do
		if prompt:IsA("ProximityPrompt") and prompt.Enabled then
			local promptPos = getPromptPosition(prompt)
			if promptPos then
				local dist = originPos and (promptPos - originPos).Magnitude or 0
				if not bestPos or not bestDist or dist < bestDist then
					bestPos, bestDist = promptPos, dist
				end
			end
		end
	end
	if bestPos then return bestPos end
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Model") and inst.PrimaryPart then return inst.PrimaryPart.Position end
	local part = inst:FindFirstChildWhichIsA("BasePart", true)
	if part then return part.Position end
	if inst:IsA("Model") then return inst:GetPivot().Position end
	return nil
end

local function isLargeChest(chestInst, chestId, isKey)
	if isKey then return true end
	local values = {
		tostring(chestInst and chestInst.Name or ""),
		tostring(chestId or ""),
	}
	if chestInst then
		for _, key in ipairs({ "ChestSize", "ChestType", "ChestKind", "ChestTier", "Size", "Tier" }) do
			table.insert(values, tostring(chestInst:GetAttribute(key) or ""))
		end
		for _, descendant in ipairs(chestInst:GetDescendants()) do
			table.insert(values, tostring(descendant.Name or ""))
			for key, value in pairs(descendant:GetAttributes()) do
				table.insert(values, tostring(key))
				table.insert(values, tostring(value))
			end
		end
	end
	local text = string.lower(table.concat(values, " "))
	return text:find("large", 1, true) ~= nil or text:find("big", 1, true) ~= nil
end

local function formatSeconds(sec)
	sec = math.max(0, math.floor(sec))
	local m, s = math.floor(sec / 60), sec % 60
	return m > 0 and string.format("%dm %02ds", m, s) or string.format("%ds", s)
end

local function getWorldChoices()
	local opts = { {label="Current World",value="Current"}, {label="All Worlds",value="All"} }
	local seen = {}
	local function add(id, name)
		if type(id) ~= "string" or id == "" then return end
		id = resolveWorldName(id)
		if seen[id] then return end
		seen[id] = true
		table.insert(opts, {label = state.isDesertWorld(id) and "Desert Race" or (name or id), value = id})
	end
	for _, world in ipairs(state.releasedWorlds()) do
		if type(world) == "table" then add(world.id, world.displayName) end
	end
	local maps = workspace:FindFirstChild("Maps")
	if maps then for _, m in ipairs(maps:GetChildren()) do add(m.Name) end end
	add(LocalPlayer:GetAttribute("OverworldWorldId"))
	return opts
end

local function getRarityChoices()
	local order = (RarityConfig and RarityConfig.ORDER) or { "Common","Rare","Epic","Legendary","Mythic","Secret" }
	local out = {}
	for _, r in ipairs(order) do
		local d = (RarityConfig and RarityConfig.getDisplayName and RarityConfig.getDisplayName(r)) or r
		table.insert(out, { label = d, value = r })
	end
	return out
end

local function getBannerChoices()
	local ids = (BannerRules and BannerRules.orderedIds and BannerRules.orderedIds())
	local out = {}
	if type(ids) == "table" and #ids > 0 then
		for _, id in ipairs(ids) do
			local cfg = BannerConfig and BannerConfig[id]
			table.insert(out, { label = ((cfg and cfg.displayName) or id) .. " (" .. id .. ")", value = id })
		end
	else
		for _, fb in ipairs(CHOICES.FALLBACK_BANNERS) do
			local cfg = BannerConfig and BannerConfig[fb.id]
			table.insert(out, { label = ((cfg and cfg.displayName) or fb.name) .. " (" .. fb.id .. ")", value = fb.id })
		end
	end
	return out
end

local function getTraitChoices()
	local out = {}
	for _, id in ipairs((TraitDefs and TraitDefs.ids and TraitDefs.ids()) or {}) do
		local def = TraitDefs.get and TraitDefs.get(id)
		table.insert(out, { label = string.format("%s [%s]", (def and def.displayName) or id, (def and def.rarity) or ""), value = id })
	end
	if #out == 0 then
		for _, fb in ipairs(CHOICES.FALLBACK_TRAITS) do table.insert(out, fb) end
	end
	table.sort(out, function(a, b) return a.label < b.label end)
	return out
end

local function getAbilitySlotChoices()
	local out, snap = {}, getDataSnapshot()
	local eq = snap and snap.EquippedChampions or {}
	local champs = snap and snap.Champions or {}
	for i = 1, 10 do
		local uid = eq[i]
		local ch = uid and champs[uid]
		local label = "Slot " .. i
		if ch and ch.id then
			local okD, def = pcall(CharacterDefs and CharacterDefs.get or function() return nil end, ch.id)
			local dName = (okD and type(def) == "table" and def.displayName) or tostring(ch.id)
			label = string.format("Slot %d: %s", i, dName)
		end
		table.insert(out, { label = label, value = i })
	end
	return out
end

-- Safe Chests (Anti-Robux Guard + Optional Key Chests)
local function isChestEligible(chestInst, allowKeyChests)
	if not chestInst or not chestInst.Parent then return false, nil, false end
	local chestId = chestInst:GetAttribute("ChestId")
	if not chestId then return false, nil, false end
	if ChestClaimants and ChestClaimants.mayClaim then
		if not ChestClaimants.mayClaim(chestInst:GetAttribute(ChestClaimants.ATTRIBUTE), LocalPlayer.UserId) then
			return false, chestId, false
		end
	end
	local keyId = chestInst:GetAttribute((ChestClaimants and ChestClaimants.KEY_ATTRIBUTE) or "LockKeyItemId")
	if keyId ~= nil and tostring(keyId) ~= "" then
		local freeAttr = chestInst:GetAttribute((ChestClaimants and ChestClaimants.FREE_ATTRIBUTE) or "LockFreeUserIds")
		local isFreeForUser = freeAttr ~= nil and ChestClaimants and ChestClaimants.mayClaim and ChestClaimants.mayClaim(freeAttr, LocalPlayer.UserId)
		if not isFreeForUser then
			if not allowKeyChests then return false, chestId, true end
			local snap = getDataSnapshot()
			local cnt = (snap and snap.Items and snap.Items[keyId]) or 0
			if not (ChestClaimants and ChestClaimants.opensFor and ChestClaimants.opensFor(freeAttr, LocalPlayer.UserId, cnt)) then
				return false, chestId, true -- Anti-Robux Guard: NEVER open if opensFor is false
			end
		end
	end
	return true, chestId, (keyId ~= nil)
end

local function isGemChest(chestInst, chestId)
	if not chestInst then return false end
	if chestInst:GetAttribute("IsGemChest") == true or chestInst:GetAttribute("GemChest") == true then return true end
	local haystack = string.lower(table.concat({
		tostring(chestInst.Name or ""),
		tostring(chestId or ""),
		tostring(chestInst:GetAttribute("ChestType") or ""),
		tostring(chestInst:GetAttribute("ChestKind") or ""),
		tostring(chestInst:GetAttribute("RewardType") or ""),
		tostring(chestInst:GetAttribute("RewardId") or ""),
		tostring(chestInst:GetAttribute("ItemId") or ""),
	}, " "))
	if haystack:find("gem") or haystack:find("crystal") then return true end
	for _, tag in ipairs(CollectionService:GetTags(chestInst)) do
		local lowTag = string.lower(tostring(tag))
		if lowTag:find("gem") or lowTag:find("crystal") then return true end
	end
	for _, descendant in ipairs(chestInst:GetDescendants()) do
		for key, value in pairs(descendant:GetAttributes()) do
			local lowKey, lowValue = string.lower(tostring(key)), string.lower(tostring(value))
			if lowKey:find("gem") or lowKey:find("crystal") or lowValue:find("gem") or lowValue:find("crystal") then return true end
		end
	end
	return false
end

local function openEligibleChests(worldFilter, allowKeyChests, statusLabel, gemOnly, eventFilter)
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	local openRemote = net and net:FindFirstChild("OpenChest")
	if not openRemote then return 0 end
	local function allowed(inst)
		if eventFilter then return eventFilter(inst) end
		return not state.isReservedEventChest(inst)
	end
	local eligible = {}
	for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
		if allowed(inst) and (not worldFilter or worldFilter == "All" or isModelInWorld(inst, worldFilter)) then
			local ok, cid, isKey = isChestEligible(inst, allowKeyChests)
			if ok then
				local isGem = isGemChest(inst, cid)
				if not gemOnly or isGem then
					local _, _, scanHrp = getCharacterParts()
					local scanOrigin = scanHrp and scanHrp.Position or nil
					local chestPos = findChestPosition(inst, scanOrigin)
					table.insert(eligible, {
						inst = inst,
						cid = cid,
						isKey = isKey,
						isGem = isGem,
						isLarge = isLargeChest(inst, cid, isKey),
						position = chestPos,
						distance = scanOrigin and chestPos and (chestPos - scanOrigin).Magnitude or math.huge,
					})
				end
			end
		end
	end
	table.sort(eligible, function(a, b)
		if a.isGem ~= b.isGem then return a.isGem end
		if a.isLarge ~= b.isLarge then return not a.isLarge end
		if a.distance ~= b.distance then return a.distance < b.distance end
		return tostring(a.cid) < tostring(b.cid)
	end)
	local opened = 0
	for _, entry in ipairs(eligible) do
		local inst, cid, isKey = entry.inst, entry.cid, entry.isKey
		local _, _, hrp = getCharacterParts()
		local stillEligible, currentCid, currentIsKey = isChestEligible(inst, allowKeyChests)
		local pos = hrp and findChestPosition(inst, hrp.Position) or entry.position
		if stillEligible and currentCid == cid and hrp and pos and allowed(inst) then
			isKey = currentIsKey
			if statusLabel then pcall(function() statusLabel.Text = string.format("  Opening %s%sChest: %s", entry.isGem and "Gem " or "", isKey and "Key " or "", tostring(cid)) end) end
			if (hrp.Position - pos).Magnitude > 14 then
				if (workspace:GetAttribute("GamemodeId") or "") == "dungeon" and state.dungeonMoveTo then
					local deadline = os.clock() + 8
					local attempts = 0
					while state.running and os.clock() < deadline do
						local _, _, curHrp = getCharacterParts()
						if not curHrp or (curHrp.Position - pos).Magnitude <= 12 then break end
						if attempts >= 1 and (state._dungeonPathFailedAt or 0) > 0 and (os.clock() - state._dungeonPathFailedAt) < 1.5 then
							break
						end
						attempts += 1
						state.dungeonMoveTo(curHrp, pos)
						task.wait(0.15)
					end
					local _, humNow, curHrp = getCharacterParts()
					if state.stopDungeonMove then state.stopDungeonMove() end
					if humNow and curHrp then humNow:MoveTo(curHrp.Position) end
				else
					moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true)
					task.wait(0.1)
				end
			end
			-- Travel can yield long enough for a team, claimant or chest to change.
			local ready, liveId = isChestEligible(inst, allowKeyChests)
			if not ready or liveId ~= cid or not allowed(inst) then continue end
			local _, _, postHrp = getCharacterParts()
			if (workspace:GetAttribute("GamemodeId") or "") == "dungeon" then
				local postPos = (postHrp and findChestPosition(inst, postHrp.Position)) or pos
				if not postHrp or not postPos or (postHrp.Position - postPos).Magnitude > 18 then
					continue
				end
			end
			local checkHrp = postHrp or hrp
			if not eventFilter then
				for _, pr in ipairs(inst:GetDescendants()) do if pr:IsA("ProximityPrompt") and pr.Enabled then triggerPrompt(pr) end end
			elseif not checkHrp or (checkHrp.Position - pos).Magnitude > 14 or not state.eventTeamReady() then
				continue
			end
			if pcall(function() openRemote:FireServer(cid) end) then
				opened = opened + 1
				if eventFilter then state.noteEventChestAttempt(inst) end
			end
			task.wait(0.25)
			if state.restoreIdentity then state.restoreIdentity() end
		end
	end
	return opened
end

function state.hasEligibleGemChest(worldFilter, allowKeyChests)
	for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
		if (not worldFilter or worldFilter == "All" or isModelInWorld(inst, worldFilter)) then
			local ok, cid = isChestEligible(inst, allowKeyChests)
			if ok and isGemChest(inst, cid) then return true end
		end
	end
	return false
end

function state.hasEligibleChest(worldFilter, allowKeyChests)
	for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
		if (not worldFilter or worldFilter == "All" or isModelInWorld(inst, worldFilter)) then
			if isChestEligible(inst, allowKeyChests) then return true end
		end
	end
	return false
end

function state.getActiveTeamSlot(confirmedOnly)
	local snap = getDataSnapshot()
	if not snap then
		if confirmedOnly then return nil end
		return 1
	end
	if confirmedOnly and (type(snap.EquippedChampions) ~= "table" or not next(snap.EquippedChampions)) then return nil end
	local stMod = safeRequire(ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("SavedTeams"))
	if stMod and stMod.isEquipped and stMod.get then
		local count = stMod.COUNT or 5
		for i = 1, count do
			local okG, teamEntry = pcall(stMod.get, snap.SavedTeams, i)
			if okG and teamEntry then
				local okE, eq = pcall(stMod.isEquipped, teamEntry, snap.Champions or {}, snap.EquipSlots or 5, snap.EquippedChampions or {})
				if okE and eq then return i end
			end
		end
	elseif not confirmedOnly and stMod and stMod.active then
		local ok, idx = pcall(stMod.active, snap.SavedTeams, snap.ActiveTeam, snap.Champions or {}, snap.EquipSlots or 5, snap.EquippedChampions or {})
		if ok and type(idx) == "number" and idx >= 1 and idx <= 5 then return idx end
	end
	if confirmedOnly then return nil end
	local act = tonumber(snap.ActiveTeam)
	if act and act >= 1 and act <= 5 then return act end
	return 1
end

function state.switchToTeamSlot(slotIdx)
	local idx = tonumber(slotIdx)
	if not idx or idx < 1 or idx > 5 then return false end
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	local sw = net and (net:FindFirstChild("LoadTeam") or net:FindFirstChild("SwitchTeam"))
	if not sw then return false end
	local sent = pcall(function() sw:FireServer(idx) end)
	return sent
end

function state.getTeamSlotName(slotIdx)
	local idx = tonumber(slotIdx)
	if not idx then return "Team ?" end
	local snap = getDataSnapshot()
	local styles = (snap and type(snap.TeamStyles) == "table") and snap.TeamStyles or nil
	local style = styles and (styles[tostring(idx)] or styles[idx])
	local customName = type(style) == "table" and type(style.name) == "string" and style.name:match("^%s*(.-)%s*$")
	if customName and customName ~= "" then
		return customName
	end
	return "Team " .. tostring(idx)
end

function state.getTeamSlotChoices()
	local snap = getDataSnapshot()
	local st = (snap and type(snap.SavedTeams) == "table") and snap.SavedTeams or {}
	local act = state.getActiveTeamSlot()
	local out = {}
	for i = 1, 5 do
		local label = state.getTeamSlotName(i)
		if i == act then
			label = label .. " (Active)"
		else
			local arr = st[tostring(i)] or st[i]
			local cnt = type(arr) == "table" and #arr or 0
			label = label .. (cnt > 0 and (" (" .. cnt .. " units)") or " (Empty)")
		end
		table.insert(out, { label = label, value = i })
	end
	return out
end

-- Champions, Summon, Traits, Units
local function getChampionInfo(champId)
	if CharacterDefs and CharacterDefs.get then
		local ok, def = pcall(CharacterDefs.get, champId)
		if ok and def then return def.displayName or champId, def.rarity or "Common" end
	end
	return tostring(champId), "Common"
end

local function getEquippedSet(snap)
	local s = {}
	for _, uid in pairs((snap and snap.EquippedChampions) or {}) do s[uid] = true end
	return s
end

local function getChampTrait(ch, slot)
	local traits = ch and ch.traits
	if type(traits) ~= "table" then return nil end
	return traits[tostring(slot)] or traits[slot]
end

local function getChampionChoices()
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return {} end
	local eq, out = getEquippedSet(snap), {}
	for uid, ch in pairs(snap.Champions) do
		local nm, rar = getChampionInfo(ch.id)
		local lvl = (LevelConfig and LevelConfig.resolve) and LevelConfig.resolve(ch).level or 1
		local tags = {}
		if eq[uid] then table.insert(tags, "EQ") end
		if ch.locked then table.insert(tags, "LOCK") end
		if ch.shiny then table.insert(tags, "SHINY") end
		local tStr = #tags > 0 and (" [" .. table.concat(tags, ",") .. "]") or ""
		table.insert(out, { label = string.format("%s Lv.%d %d* (%s)%s [%s/%s]", nm, lvl, ch.stars or 0, rar, tStr, tostring(getChampTrait(ch, 1) or "-"), tostring(getChampTrait(ch, 2) or "-")), value = uid, level = lvl })
	end
	table.sort(out, function(a, b) if a.level ~= b.level then return a.level > b.level end return a.label < b.label end)
	return out
end

local function getSelectedChampionLabel(uid)
	if not uid then return "Select Champion" end
	local snap = getDataSnapshot()
	local ch = snap and snap.Champions and snap.Champions[uid]
	if not ch then return "Select Champion" end
	local nm, rar = getChampionInfo(ch.id)
	local lvl = (LevelConfig and LevelConfig.resolve) and LevelConfig.resolve(ch).level or 1
	return string.format("%s Lv.%d (%s)", nm, lvl, rar)
end

local function getBannerPoolChoices()
	local out = {}
	if BannerRules and BannerRules.poolIds then
		local ok, pool = pcall(BannerRules.poolIds, state.summonBanner)
		if ok and type(pool) == "table" then
			for _, cid in ipairs(pool) do local n, r = getChampionInfo(cid) table.insert(out, { label = string.format("%s [%s]", n, r), value = cid }) end
		end
	end
	return out
end

local function getFruitChoices()
	local out = { { label = "Auto (Best Available)", value = "auto" } }
	if ItemDefs and ItemDefs.ids then
		for _, id in ipairs(ItemDefs.ids()) do
			if ItemDefs.isFeedable and ItemDefs.isFeedable(id) then
				local d = ItemDefs.get(id)
				table.insert(out, { label = (d and d.displayName) or id, value = id })
			end
		end
	end
	return out
end

local function lockHighRarityAndShiny()
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return 0 end
	local locks, cnt = {}, 0
	for uid, ch in pairs(snap.Champions) do
		if not ch.locked then
			local _, rar = getChampionInfo(ch.id)
			if ch.shiny == true or rar == "Mythic" or rar == "Secret" then locks[uid] = true cnt = cnt + 1 end
		end
	end
	if cnt > 0 then
		local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("SetChampionLocks")
		if rem then pcall(function() rem:InvokeServer(locks) end) end
	end
	return cnt
end

local function dismantleByRarity(raritySet, shinyGuard, statusLabel)
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return 0 end
	local eq, uids = getEquippedSet(snap), {}
	for uid, ch in pairs(snap.Champions) do
		if not ch.locked and not eq[uid] and not (shinyGuard and ch.shiny == true) then
			local _, rar = getChampionInfo(ch.id)
			if raritySet[rar] then table.insert(uids, uid) end
		end
	end
	if #uids > 0 then
		local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("DismantleChampions")
		if rem then
			local ok, res = pcall(function() return rem:InvokeServer(uids) end)
			if ok and res and res.success then
				if statusLabel then statusLabel.Text = string.format("  Dismantled %d champion(s)", #uids) end
				return #uids
			end
		end
	end
	return 0
end

local function bulkLockByRarity(raritySet, lockState, statusLabel)
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return 0 end
	local locks, cnt = {}, 0
	for uid, ch in pairs(snap.Champions) do
		local _, rar = getChampionInfo(ch.id)
		if raritySet[rar] and (ch.locked == true) ~= lockState then locks[uid] = lockState cnt = cnt + 1 end
	end
	if cnt > 0 then
		local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("SetChampionLocks")
		if rem then
			local ok, res = pcall(function() return rem:InvokeServer(locks) end)
			if ok and res and res.success and statusLabel then statusLabel.Text = string.format("  %s %d champion(s)", lockState and "Locked" or "Unlocked", cnt) end
		end
	end
	return cnt
end

local function equipBestBaseStatsAction(statusLabel, silent)
	if state.eventBusy then return end
	local snap = getDataSnapshot()
	if not snap or not snap.Champions or not ChampionRanking or not EquipSlotsConfig then return end
	local baseChamps = {}
	for uid, ch in pairs(snap.Champions) do local cl = table.clone(ch) cl.total_xp = 0 baseChamps[uid] = cl end
	local slots = EquipSlotsConfig.resolve(snap)
	local cur = snap.EquippedChampions or {}
	local best = ChampionRanking.pickBest(baseChamps, slots, cur)
	if not best then return end
	local same = (#best == #cur)
	if same then
		local curSet = {} for _, u in ipairs(cur) do curSet[u] = true end
		for _, u in ipairs(best) do if not curSet[u] then same = false break end end
	end
	if same then if not silent and statusLabel then statusLabel.Text = "  Units: Already wearing best base team!" end return end
	local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("SetEquippedChampions")
	if rem then
		pcall(function() rem:FireServer(best) end)
		if statusLabel then
			local names = {}
			for _, u in ipairs(best) do local c = snap.Champions[u] if c then table.insert(names, (getChampionInfo(c.id))) end end
			statusLabel.Text = "  Base Best (" .. #best .. "): " .. table.concat(names, ", ")
		end
	end
end

local function dismissBannerCutsceneOverlay()
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= EXISTING_GUI_NAME then
			local gL = gui.Name:lower()
			if gL:find("summon") or gL:find("unlock") or gL:find("reveal") then
				local anyBtn = false
				for _, b in ipairs(gui:GetDescendants()) do
					if b:IsA("GuiButton") and b.Visible then
						local t = b:IsA("TextButton") and b.Text:lower() or ""
						if t == "" or t:find("skip") or t:find("continue") or t:find("tap") or t:find("close") then
							if clickGuiButton(b) then anyBtn = true end
						end
					end
				end
				if not anyBtn and getconnections then
					for _, b in ipairs(gui:GetDescendants()) do
						if b:IsA("GuiButton") and b.Visible then
							pcall(function()
								for _, conn in ipairs(getconnections(b.Activated)) do conn:Fire() anyBtn = true end
							end)
							if anyBtn then break end
						end
					end
				end
			end
		end
	end
end

local function runOneSummon(statusLabel)
	local pullRemote = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("PullFromBanner")
	if not pullRemote then return end
	if state.autoDismantle and next(state.dismantleRarities) ~= nil then
		dismantleByRarity(state.dismantleRarities, true, nil)
	end
	local pullCount = tonumber(state.summonCount) or 10
	local sSnap = getDataSnapshot()
	if sSnap and type(sSnap.Champions) == "table" then
		local usedSlots = 0
		for _ in pairs(sSnap.Champions) do usedSlots = usedSlots + 1 end
		local cap = tonumber(sSnap.ChampionStorageCapacity) or tonumber(LocalPlayer:GetAttribute("ChampionStorageCapacity")) or 50
		local freeSlots = math.max(0, cap - usedSlots)
		if freeSlots <= 0 then
			if statusLabel then statusLabel.Text = "  Summon: Storage full" end
			state.autoSummon = false
			return
		end
		if pullCount > freeSlots then pullCount = freeSlots end
	end
	local maxAllowed, boostedReq = nil, nil
	if BannerConfig and BannerRules and BannerRules.maxPulls and BannerConfig[state.summonBanner] then
		local okRR, RepairRulesMod = pcall(function() return require(ReplicatedStorage.Shared.RepairRules) end)
		local bonus = 0
		if okRR and RepairRulesMod and RepairRulesMod.extraPulls and sSnap then
			bonus = tonumber(RepairRulesMod.extraPulls(sSnap.Repaired, sSnap.ExtraPulls)) or 0
		else
			local okR, RepairsMod = pcall(function() return require(ReplicatedStorage.Config.Repairs) end)
			if okR and okRR and RepairsMod and RepairsMod.summonSizes and RepairRulesMod and RepairRulesMod.isRepaired and sSnap then
				for _, v in ipairs(RepairsMod.summonSizes()) do
					if RepairRulesMod.isRepaired(sSnap.Repaired, v.id) and v.opens and v.opens.kind == "summon_pulls" then
						bonus = bonus + (v.opens.amount or v.opens.pulls or 0)
					end
				end
			end
		end
		maxAllowed = BannerRules.maxPulls(BannerConfig[state.summonBanner], bonus)
		if type(maxAllowed) == "number" and maxAllowed > 0 then
			if pullCount > maxAllowed then pullCount = maxAllowed end
			if BannerRules.boostedPulls then
				boostedReq = BannerRules.boostedPulls(maxAllowed)
			end
		end
	end
	local beforeUids = {}
	if sSnap and type(sSnap.Champions) == "table" then
		for uid in pairs(sSnap.Champions) do beforeUids[uid] = true end
	end
	local boosterArg = (state.summonBooster ~= "none") and state.summonBooster or nil
	if boosterArg and ((sSnap and sSnap.Items and sSnap.Items[boosterArg]) or 0) <= 0 then boosterArg = nil end
	if boosterArg and type(boostedReq) == "number" and pullCount < boostedReq then boosterArg = nil end
	local ok, res = pcall(function()
		if boosterArg then return pullRemote:InvokeServer(state.summonBanner, pullCount, boosterArg) end
		return pullRemote:InvokeServer(state.summonBanner, pullCount)
	end)
	if not ok or type(res) ~= "table" then if statusLabel then statusLabel.Text = "  Summon failed" end return end
	local pulls = (#res > 0 and res) or res.champions or res.pulls or res.results or res.pulled or {}
	local okPull = res.success or (type(pulls) == "table" and #pulls > 0)
	if not okPull then if statusLabel then statusLabel.Text = "  Summon: " .. tostring(res.reason or res.error or "stopped") end state.autoSummon = false return end
	if state.skipAnimation then dismissBannerCutsceneOverlay() end
	local stopHit, pulled = nil, 0
	for _, entry in ipairs(pulls) do
		pulled = pulled + 1
		local cid = type(entry) == "table" and (entry.id or (type(entry.championData) == "table" and entry.championData.id) or entry.championId or entry.characterId) or entry
		if type(cid) == "string" and state.stopSummonTargets[cid] then
			stopHit = getChampionInfo(cid)
		end
	end
	if not stopHit and next(state.stopSummonTargets) ~= nil then
		local afterSnap = getDataSnapshot()
		if afterSnap and type(afterSnap.Champions) == "table" then
			for uid, ch in pairs(afterSnap.Champions) do
				if not beforeUids[uid] and type(ch) == "table" and type(ch.id) == "string" and state.stopSummonTargets[ch.id] then
					stopHit = getChampionInfo(ch.id)
					break
				end
			end
		end
	end
	if stopHit then state.autoSummon = false saveConfig() end
	if state.autoLockHigh then lockHighRarityAndShiny() end
	if state.autoEquipBestBase then equipBestBaseStatsAction(statusLabel, true) end
	if state.autoDismantle and next(state.dismantleRarities) ~= nil then dismantleByRarity(state.dismantleRarities, true, nil) end
	if stopHit then state.autoSummon = false if statusLabel then statusLabel.Text = "  Summon: Got target " .. stopHit .. "!" end
	elseif statusLabel then statusLabel.Text = string.format("  Summoned %dx (%d new)", pullCount, pulled) end
end

local function runTraitRerollStep(statusLabel)
	local uid = state.traitUnitUid
	if not uid then if statusLabel then statusLabel.Text = "  Traits: Select a champion first" end state.autoTraitReroll = false return end
	if next(state.targetTraits) == nil then if statusLabel then statusLabel.Text = "  Traits: Select target traits" end state.autoTraitReroll = false return end
	local snap = getDataSnapshot()
	local ch = snap and snap.Champions and snap.Champions[uid]
	if not ch then if statusLabel then statusLabel.Text = "  Traits: Champion not found" end state.autoTraitReroll = false return end
	local pool = (state.traitPool == "holiday") and "holiday" or "normal"
	local tokenKey = (pool == "holiday") and "holiday_trait_tokens" or "trait_tokens"
	local tokens = (snap.Items and snap.Items[tokenKey]) or 0
	local minReserve = tonumber(state.traitMinTokens) or 0
	if tokens < 1 or tokens <= minReserve then
		if statusLabel then
			if tokens >= 1 and minReserve > 0 then
				statusLabel.Text = string.format("  Traits: Reached reserve (%d/%d)", tokens, minReserve)
			else
				statusLabel.Text = (pool == "holiday") and "  Traits: Out of Holiday Tokens" or "  Traits: Out of Trait Tokens"
			end
		end
		state.autoTraitReroll = false
		return
	end
	local traits = ch.traits or {}
	local function kept(s)
		local tr = getChampTrait(ch, s)
		if tr and state.targetTraits[tr] then return true end
		if tr and state.traitSafetyGuard and TraitDefs and TraitDefs.get then
			local def = TraitDefs.get(tr)
			if def and (def.rarity == "Mythic" or def.rarity == "Secret") then return true end
		end
		return false
	end
	local slotToRoll
	if state.traitSlot == 1 or state.traitSlot == 2 then
		if kept(state.traitSlot) then if statusLabel then statusLabel.Text = string.format("  Traits: Slot %d kept (%s)", state.traitSlot, tostring(getChampTrait(ch, state.traitSlot))) end state.autoTraitReroll = false return end
		slotToRoll = state.traitSlot
	else
		if not kept(1) then slotToRoll = 1 elseif not kept(2) then slotToRoll = 2
		else if statusLabel then statusLabel.Text = "  Traits: Both slots kept!" end state.autoTraitReroll = false return end
	end
	local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("RerollChampionTrait")
	if not rem then return end
	local ok, res = pcall(function() return rem:InvokeServer(uid, tostring(slotToRoll), pool) end)
	if ok and type(res) == "table" and res.success then
		local rId = res.trait or res.traitId or "?"
		if statusLabel then statusLabel.Text = string.format("  Trait Slot %d -> %s (%d left)", slotToRoll, tostring(rId), tokens - 1) end
		if state.targetTraits[rId] and state.traitSlot ~= 0 then state.autoTraitReroll = false if statusLabel then statusLabel.Text = "  Traits: HIT " .. tostring(rId) .. "!" end end
	else
		state.autoTraitReroll = false
		if statusLabel then statusLabel.Text = "  Traits stopped: " .. tostring(ok and (res and res.reason) or res) end
	end
end

local STAT_GRADE_RANK = { F=1, D=2, C=3, B=4, A=5, S=6, SS=7, SSS=8 }
local function getChampStatGrades(ch)
	local sr = ch and ch.stat_rolls
	if type(sr) ~= "table" then return "-", "-", "-" end
	local function g(k) return (type(sr[k]) == "table" and sr[k].grade) or "-" end
	return tostring(g("strength")), tostring(g("spirit")), tostring(g("vitality"))
end

local function runStatRerollStep(statusLabel)
	local uid = state.unitSelectedUid
	if not uid then if statusLabel then statusLabel.Text = "  Stats: Select a champion in Units" end state.autoStatReroll = false return end
	local snap = getDataSnapshot()
	local ch = snap and snap.Champions and snap.Champions[uid]
	if not ch then if statusLabel then statusLabel.Text = "  Stats: Champion not found" end state.autoStatReroll = false return end
	local rerolls = (snap.Items and snap.Items.stat_reroll) or 0
	if rerolls < 1 then if statusLabel then statusLabel.Text = "  Stats: Out of Stat Rerolls" end state.autoStatReroll = false return end
	local locksArr = {}
	for _, sName in ipairs({ "strength", "spirit", "vitality" }) do
		if state.statLocks[sName] then table.insert(locksArr, sName) end
	end
	if #locksArr >= 3 then if statusLabel then statusLabel.Text = "  Stats: All 3 stats locked!" end state.autoStatReroll = false return end
	local locksInv = (snap.Items and snap.Items.stat_lock) or 0
	if #locksArr > 0 and locksInv < #locksArr then
		if statusLabel then statusLabel.Text = string.format("  Stats: Need %d Stat Lock(s)", #locksArr) end state.autoStatReroll = false return
	end
	local targetRk = STAT_GRADE_RANK[state.statTargetGrade] or 6
	if (state.statTargetGrade == "SS" or state.statTargetGrade == "SSS") and (ch.stars or 0) < 3 then
		state.autoStatReroll = false
		if statusLabel then statusLabel.Text = "  Stats: Need 3*+ for SS/SSS!" end
		return
	end
	local allMet, sr = true, ch.stat_rolls or {}
	for _, sName in ipairs({ "strength", "spirit", "vitality" }) do
		if not state.statLocks[sName] then
			local gr = type(sr[sName]) == "table" and sr[sName].grade or "F"
			if (STAT_GRADE_RANK[gr] or 1) < targetRk then allMet = false break end
		end
	end
	if allMet then
		state.autoStatReroll = false
		if statusLabel then statusLabel.Text = "  Stats: Target " .. tostring(state.statTargetGrade) .. "+ reached!" end
		return
	end
	local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("RerollChampionStats")
	if not rem then return end
	local ok, res = pcall(function() return rem:InvokeServer(uid, locksArr) end)
	if ok and type(res) == "table" and res.success ~= false then
		local afterSnap = getDataSnapshot()
		local g1, g2, g3 = getChampStatGrades((afterSnap and afterSnap.Champions and afterSnap.Champions[uid]) or ch)
		if statusLabel then statusLabel.Text = string.format("  Stats -> STR:%s SPI:%s VIT:%s (%d left)", g1, g2, g3, rerolls - 1) end
	else
		state.autoStatReroll = false
		if statusLabel then statusLabel.Text = "  Stats stopped: " .. tostring(ok and (res and res.reason) or res) end
	end
end

local function feedChampionAction(toCap, statusLabel)
	local uid = state.unitSelectedUid
	if not uid then if statusLabel then statusLabel.Text = "  Units: Select a champion first" end return end
	local snap = getDataSnapshot()
	local ch = snap and snap.Champions and snap.Champions[uid]
	if not ch then return end
	local items, fruitOrder = snap.Items or {}, {}
	if state.unitFeedFruit == "auto" then
		for _, c in ipairs(getFruitChoices()) do
			if c.value ~= "auto" and (items[c.value] or 0) > 0 then
				local fDef = ItemDefs.getFood(c.value)
				table.insert(fruitOrder, { id = c.value, xp = (fDef and fDef.xp) or 1, count = items[c.value] })
			end
		end
		table.sort(fruitOrder, function(a, b) return a.xp > b.xp end)
	elseif (items[state.unitFeedFruit] or 0) > 0 then
		local fDef = ItemDefs.getFood(state.unitFeedFruit)
		table.insert(fruitOrder, { id = state.unitFeedFruit, xp = (fDef and fDef.xp) or 1, count = items[state.unitFeedFruit] })
	end
	if #fruitOrder == 0 then if statusLabel then statusLabel.Text = "  Units: No fruits available" end return end
	local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("FeedChampion")
	if not rem then return end
	if not toCap then
		local ok, res = pcall(function() return rem:InvokeServer(uid, { [fruitOrder[1].id] = 1 }) end)
		if statusLabel then statusLabel.Text = (ok and res and res.success) and ("  Units: Fed 1x " .. fruitOrder[1].id) or ("  Feed: " .. tostring(res and res.reason or "max/failed")) end
		return
	end
	local maxLvl = (ChampionLevelCap and ChampionLevelCap.forChampion) and ChampionLevelCap.forChampion(snap, ch) or 100
	local capXP = (LevelConfig and LevelConfig.xpForLevel) and LevelConfig.xpForLevel(maxLvl) or 999999999
	local need = capXP - (ch.total_xp or 0)
	if need <= 0 then if statusLabel then statusLabel.Text = "  Units: Already at Lv." .. maxLvl .. " cap!" end return end
	local bag = {}
	for _, f in ipairs(fruitOrder) do
		if need <= 0 then break end
		local take = math.min(f.count, math.ceil(need / math.max(f.xp, 1)))
		if take > 0 then bag[f.id] = take need = need - (take * f.xp) end
	end
	local ok, res = pcall(function() return rem:InvokeServer(uid, bag) end)
	if statusLabel then statusLabel.Text = (ok and res and res.success) and "  Units: Fed to cap!" or ("  Feed cap: " .. tostring(res and res.reason or "failed")) end
end

local function autoFillAscendAction(statusLabel)
	local uid = state.unitSelectedUid
	if not uid then return end
	local snap = getDataSnapshot()
	local target = snap and snap.Champions and snap.Champions[uid]
	if not target then return end
	local eq, mats = getEquippedSet(snap), {}
	for mUid, ch in pairs(snap.Champions) do
		if mUid ~= uid and not ch.locked and not eq[mUid] and not (state.unitShinyGuard and ch.shiny) and ch.id == target.id then table.insert(mats, mUid) end
	end
	if #mats == 0 then if statusLabel then statusLabel.Text = "  Ascend: No unlocked dupes" end return end
	local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("FuseChampion")
	if rem then
		local ok, res = pcall(function() return rem:InvokeServer(uid, mats) end)
		if statusLabel then statusLabel.Text = (ok and res and res.success) and string.format("  Ascended (%d dupes)!", #mats) or ("  Ascend: " .. tostring(res and res.reason or "failed")) end
	end
end

local function evolveChampionAction(statusLabel)
	local uid = state.unitSelectedUid
	if not uid then return end
	local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("EvolveChampion")
	if rem then
		local ok, res = pcall(function() return rem:InvokeServer(uid) end)
		if statusLabel then statusLabel.Text = (ok and res and res.success) and "  Units: Evolved!" or ("  Evolve: " .. tostring(res and res.reason or "not ready")) end
	end
end

-- Network Listeners
do
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	local ItemDefsMod = safeRequire(Shared and Shared:FindFirstChild("ItemDefs"))
	local function resolveItemName(rawId)
		local idStr = tostring(rawId or "Item")
		if ItemDefsMod then
			local okD, def = pcall(function()
				if ItemDefsMod.get then return ItemDefsMod.get(idStr) end
				return ItemDefsMod[idStr]
			end)
			if okD and type(def) == "table" and (def.displayName or def.name) then
				return tostring(def.displayName or def.name)
			end
		end
		return idStr
	end
	local function recordRaidItem(rawId, amount)
		local qty = tonumber(amount) or 1
		if qty <= 0 then return end
		local name = resolveItemName(rawId)
		state.raidRunDrops[name] = (state.raidRunDrops[name] or 0) + qty
		state.raidSessionDrops[name] = (state.raidSessionDrops[name] or 0) + qty
	end
	local function collectDropsFromTable(tbl)
		if type(tbl) ~= "table" then return end
		for k, v in pairs(tbl) do
			if type(v) == "number" then
				recordRaidItem(k, v)
			elseif type(v) == "table" then
				recordRaidItem(v.itemId or v.id or v.name or v.resourceId or k, v.amount or v.count or v.qty or v.quantity or 1)
			end
		end
	end
	if net then
		local cd = net:FindFirstChild("OverworldBoss_ChestCooldown")
		if cd and cd:IsA("RemoteEvent") then
			table.insert(state.connections, cd.OnClientEvent:Connect(function(a1, a2)
				local secs = type(a1)=="number" and a1 or (type(a2)=="number" and a2) or (type(a1)=="table" and (a1.remaining or a1.cooldown or a1.seconds or a1.duration))
				if secs and secs > 0 then state.bossCooldownEnd = (secs > 1000000000) and (os.clock() + math.max(0, secs - os.time())) or (os.clock() + secs) end
			end))
		end
		local aw = net:FindFirstChild("AwardDrops")
		if aw and aw:IsA("RemoteEvent") then
			table.insert(state.connections, aw.OnClientEvent:Connect(function(p)
				if (workspace:GetAttribute("GamemodeId") or "") ~= "raid" then return end
				if type(p) == "table" then collectDropsFromTable(p)
				elseif p ~= nil then recordRaidItem(p, 1) end
			end))
		end
		local rs = net:FindFirstChild("ResourcesGet_Show")
		if rs and rs:IsA("RemoteEvent") then
			table.insert(state.connections, rs.OnClientEvent:Connect(function(a1, a2)
				if (workspace:GetAttribute("GamemodeId") or "") ~= "raid" then return end
				if type(a1) == "table" then collectDropsFromTable(a1)
				elseif type(a1) == "string" then recordRaidItem(a1, tonumber(a2) or 1) end
			end))
		end
		local mr = net:FindFirstChild("MatchResults_Snapshot")
		if mr and mr:IsA("RemoteEvent") then
			table.insert(state.connections, mr.OnClientEvent:Connect(function(snap)
				if type(snap) ~= "table" then return end
				local gm = workspace:GetAttribute("GamemodeId") or ""
				if gm ~= "raid" and snap.mode ~= "raid" then return end
				if type(snap.rewards) == "table" then collectDropsFromTable(snap.rewards) end
				local hasAny = next(state.raidRunDrops) ~= nil
				if hasAny and state.webhookRaidDrops and state.sendRaidDropsWebhook then
					local copy = {}
					for k, v in pairs(state.raidRunDrops) do copy[k] = v end
					state.raidRunDrops = {}
					task.spawn(function() state.sendRaidDropsWebhook(copy, snap.outcome) end)
				else
					state.raidRunDrops = {}
				end
			end))
		end
		local tr = net:FindFirstChild("Tower_Result")
		if tr and tr:IsA("RemoteEvent") then
			table.insert(state.connections, tr.OnClientEvent:Connect(function(res) state.pendingTowerResult = res end))
		end
		local rr = net:FindFirstChild("Gamemode_RunReset")
		if rr and rr:IsA("RemoteEvent") then
			table.insert(state.connections, rr.OnClientEvent:Connect(function() state.pendingTowerResult = nil state.raidRunDrops = {} end))
		end
		local dr = net:FindFirstChild("Departure_Refused")
		if dr and dr:IsA("RemoteEvent") then
			table.insert(state.connections, dr.OnClientEvent:Connect(function(a1, a2)
				if state.checkRaidWaitFromReasons then
					state.checkRaidWaitFromReasons(a1)
					state.checkRaidWaitFromReasons(a2)
				end
			end))
		end
	end
end

-- Instant Teleports (Worlds, Hub Warps, NPCs, Boss Gates, Banners, Merchants, Machines)
local function getTeleportDestinations(category)
	local out = {}
	if category == "Worlds" then
		local worlds = (OverworldMode and OverworldMode.getReleasedWorlds and OverworldMode.getReleasedWorlds()) or {}
		if #worlds > 0 then
			for _, w in ipairs(worlds) do table.insert(out, { label = (w.displayName or w.id) .. " (" .. w.id .. ")", value = w.id, kind = "world", worldId = w.id }) end
		elseif workspace:FindFirstChild("Maps") then
			for _, m in ipairs(workspace.Maps:GetChildren()) do table.insert(out, { label = m.Name, value = m.Name, kind = "world", worldId = m.Name }) end
		end
	elseif category == "Hub" and HubWarpShared then
		if HubWarpShared.cityDestinations then
			local ok, list = pcall(HubWarpShared.cityDestinations)
			if ok and type(list) == "table" then
				for _, d in ipairs(list) do
					local id = type(d) == "table" and d.id or tostring(d)
					table.insert(out, { label = type(d) == "table" and (d.label or id) or id, value = id, kind = "hub", warpId = id })
				end
			end
		end
		if HubWarpShared.worldDestinations then
			local ok, list = pcall(HubWarpShared.worldDestinations)
			if ok and type(list) == "table" then
				for _, d in ipairs(list) do
					local id = type(d) == "table" and d.id or tostring(d)
					table.insert(out, { label = "World: " .. id, value = "world:" .. id, kind = "hub", warpId = id })
				end
			end
		end
	elseif category == "NPCs" then
		for _, inst in ipairs(CollectionService:GetTagged("Npc")) do
			table.insert(out, { label = string.format("%s [%s]", inst:GetAttribute("NpcId") or inst.Name, worldOfInstance(inst) or "?"), value = inst:GetFullName(), kind = "inst", instance = inst, worldId = worldOfInstance(inst) or "?" })
		end
	elseif category == "BossGates" then
		for _, inst in ipairs(CollectionService:GetTagged("BossGate")) do
			local w = inst:GetAttribute("WorldId") or worldOfInstance(inst) or "?"
			table.insert(out, { label = "Boss Gate [" .. tostring(w) .. "]", value = inst:GetFullName(), kind = "inst", instance = inst, worldId = w })
		end
	elseif category == "Banners" then
		for _, inst in ipairs(CollectionService:GetTagged("Banner")) do
			local w = worldOfInstance(inst) or "?"
			table.insert(out, { label = string.format("%s [%s]", inst.Name, w), value = inst:GetFullName(), kind = "inst", instance = inst, worldId = w })
		end
	elseif category == "Merchants" then
		local seen = {}
		for _, inst in ipairs(CollectionService:GetTagged("Npc")) do
			local nid = tostring(inst:GetAttribute("NpcId") or inst.Name)
			if nid:lower():find("merchant") then
				local w = worldOfInstance(inst) or "?"
				if not seen[nid .. "@" .. w] then
					seen[nid .. "@" .. w] = true
					table.insert(out, { label = string.format("%s [%s]", nid, w), value = inst:GetFullName(), kind = "inst", instance = inst, worldId = w })
				end
			end
		end
	elseif category == "Machines" then
		for _, inst in ipairs(CollectionService:GetTagged("LobbyMachine")) do
			local w = worldOfInstance(inst) or "champion_city"
			table.insert(out, { label = string.format("%s [%s]", inst.Name, w), value = inst:GetFullName(), kind = "inst", instance = inst, worldId = w })
		end
	end
	table.sort(out, function(a, b) return a.label < b.label end)
	return out
end

local function executeTeleport(entry, statusLabel)
	if not entry then if statusLabel then statusLabel.Text = "  Teleport: Select a destination" end return end
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	if entry.kind == "world" then
		local tr = net and net:FindFirstChild("Overworld_Travel")
		if tr and tr:IsA("RemoteFunction") then
			if statusLabel then statusLabel.Text = "  Warping -> " .. entry.worldId end
			pcall(function() tr:InvokeServer(entry.worldId) end)
		end
	elseif entry.kind == "hub" then
		local ok = ClientHubWarpService and ClientHubWarpService.Warp and pcall(ClientHubWarpService.Warp, entry.warpId)
		if not ok then
			local hw = net and net:FindFirstChild("HubWarp_Request")
			if hw and hw:IsA("RemoteFunction") then pcall(function() hw:InvokeServer(entry.warpId) end) end
		end
		if statusLabel then statusLabel.Text = "  Hub Warp -> " .. tostring(entry.warpId) end
	elseif entry.kind == "inst" and entry.instance and entry.instance.Parent then
		if entry.worldId and entry.worldId ~= "?" and LocalPlayer:GetAttribute("OverworldWorldId") ~= entry.worldId then
			local tr = net and net:FindFirstChild("Overworld_Travel")
			if tr and tr:IsA("RemoteFunction") then pcall(function() tr:InvokeServer(entry.worldId) end) task.wait(1.0) end
		end
		local pos = findInstancePosition(entry.instance)
		local _, _, hrp = getCharacterParts()
		if pos and hrp then cancelActiveTween() hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 4)) if statusLabel then statusLabel.Text = "  Teleported -> " .. entry.label end end
	end
end

-- Auto Buy Merchants (3 active merchants: GoldMerchant, RaidMerchant, TowerMerchant)
local function getActiveMerchantSet()
	return { GoldMerchant = true, RaidMerchant = true, TowerMerchant = true, CandyCaneMerchant = true, DefenseMerchant = true, ShardMerchant = true }
end

local function getOfferPurchaseCap(mId, off, snap, weekNum)
	local pack = (MerchantCatalog and MerchantCatalog.getPackSize and MerchantCatalog.getPackSize(off)) or (off.packSize or 1)
	local cap = (MerchantCatalog and MerchantCatalog.maxQuantity) or 99
	if MerchantCatalog and MerchantCatalog.getMaxPurchaseQuantity then
		local okM, mQty = pcall(MerchantCatalog.getMaxPurchaseQuantity, off)
		if okM and type(mQty) == "number" and mQty > 0 then cap = math.min(cap, mQty) end
	end
	if off.itemId and snap and MerchantCatalog and MerchantCatalog.weeklyLeft and MerchantCatalog.weeklyKey then
		local wRec = snap.MerchantWeeklyBuys and snap.MerchantWeeklyBuys[MerchantCatalog.weeklyKey(mId, off.itemId)]
		local okW, wLeft = pcall(MerchantCatalog.weeklyLeft, off, wRec, weekNum or 0)
		if okW and type(wLeft) == "number" and wLeft >= 0 then cap = math.min(cap, wLeft) end
	elseif off.weeklyLimit then
		cap = math.min(cap, off.weeklyLimit)
	end
	return math.max(0, cap), pack
end

local function getMerchantItemChoices()
	local seen, out = {}, {}
	if not MerchantCatalog or not MerchantCatalog.getAll then return out end
	local activeSet = getActiveMerchantSet()
	local hasSelected = false
	for mId, on in pairs(state.selectedMerchants) do
		if on and activeSet[mId] then hasSelected = true break end
	end
	if not hasSelected then return out end
	local snap = getDataSnapshot()
	local now = workspace:GetServerTimeNow()
	local weekNum = (QuestsConfig and QuestsConfig.dailyWeekOf) and QuestsConfig.dailyWeekOf(now) or 0
	local curNames = { gold = "Gold", raid_medal = "Medals", tower_coin = "Tower Coins", candy_cane = "Candy Canes", defense_crystals = "Defense Crystals", comet_shard = "Comet Shards" }
	for mId, m in pairs(MerchantCatalog.getAll()) do
		if activeSet[mId] and state.selectedMerchants[mId] then
			local cName = curNames[m.currencyId] or tostring(m.currencyId or "")
			for _, off in ipairs(m.offers or {}) do
				if off.itemId and not seen[off.itemId] then
					seen[off.itemId] = true
					local okD, d = pcall(ItemDefs and ItemDefs.get or function() return nil end, off.itemId)
					d = okD and d or nil
					local cap, pack = getOfferPurchaseCap(mId, off, snap, weekNum)
					local price = (MerchantCatalog.getTotalPrice and MerchantCatalog.getTotalPrice(off, pack)) or (off.price or 0)
					local maxPerBuy = (cap > 0) and cap or ((MerchantCatalog.maxQuantity) or 99)
					table.insert(out, {
						label = string.format("%s (%s %s, Max %d)", (d and d.displayName) or off.itemId, tostring(price), cName, maxPerBuy),
						value = off.itemId,
						maxQty = maxPerBuy,
					})
				end
			end
		end
	end
	table.sort(out, function(a, b) return a.label < b.label end)
	return out
end

function state.pruneMerchantItemsForSelected()
	local valid = {}
	for _, it in ipairs(getMerchantItemChoices()) do valid[it.value] = true end
	for itemId in pairs(state.selectedMerchantItems) do
		if not valid[itemId] then state.selectedMerchantItems[itemId] = nil end
	end
end

function state.getMerchantCostSummary()
	local snap = getDataSnapshot()
	local it = (snap and snap.Items) or {}
	local activeSet = getActiveMerchantSet()
	local curNames = { gold = "Gold", raid_medal = "Raid Medals", tower_coin = "Tower Coins", candy_cane = "Candy Canes", defense_crystals = "Defense Crystals", comet_shard = "Comet Shards" }
	local header = string.format("Gold: %d | Medals: %d | Tower: %d | Candy: %d", it.gold or 0, it.raid_medal or 0, it.tower_coin or 0, it.candy_cane or 0)
	local hasM = false
	for mId, on in pairs(state.selectedMerchants) do
		if on and activeSet[mId] then hasM = true break end
	end
	if not hasM or not MerchantCatalog or not MerchantCatalog.getAll then
		return header .. "\nSelect a Merchant to view costs."
	end
	local hasI = next(state.selectedMerchantItems) ~= nil
	local now = workspace:GetServerTimeNow()
	local weekNum = (QuestsConfig and QuestsConfig.dailyWeekOf) and QuestsConfig.dailyWeekOf(now) or 0
	local lines, costByCur = {}, {}
	for mId, m in pairs(MerchantCatalog.getAll()) do
		if activeSet[mId] and state.selectedMerchants[mId] then
			local bal = it[m.currencyId] or 0
			local cName = curNames[m.currencyId] or tostring(m.currencyId or "")
			for _, off in ipairs(m.offers or {}) do
				local offerKey = off.itemId or off.championId or off.id
				if not hasI or (offerKey and state.selectedMerchantItems[offerKey]) then
					local cap, pack = getOfferPurchaseCap(mId, off, snap, weekNum)
					local reqQty = math.clamp(math.floor(tonumber(state.merchantItemQtys and offerKey and state.merchantItemQtys[offerKey]) or 0), 0, math.max(cap, 1))
					local price = (MerchantCatalog.getTotalPrice and MerchantCatalog.getTotalPrice(off, pack)) or (off.price or 0)
					if price > 0 and cap >= pack then
						local maxAffordPacks = math.floor(bal / price)
						local maxCapPacks = math.floor(cap / pack)
						local packs = (reqQty > 0) and math.min(math.floor(reqQty / pack), maxCapPacks) or math.min(maxAffordPacks, maxCapPacks)
						local totalCost = packs * price
						costByCur[cName] = (costByCur[cName] or 0) + totalCost
						local d = nil
						if off.itemId and ItemDefs and ItemDefs.get then
							local okD, resD = pcall(ItemDefs.get, off.itemId)
							if okD then d = resD end
						end
						local iName = tostring((d and d.displayName) or offerKey or "Offer")
						table.insert(lines, string.format("• %s x%d = %d %s%s", iName, packs * pack, totalCost, cName, bal < totalCost and " (Short!)" or ""))
					end
				end
			end
		end
	end
	if #lines == 0 then return header .. "\nNo matching offers." end
	local totParts = {}
	for cn, cv in pairs(costByCur) do table.insert(totParts, string.format("%d %s", cv, cn)) end
	table.sort(totParts)
	return header .. "\nTotal Cost: " .. table.concat(totParts, " + ") .. "\n" .. table.concat(lines, "\n")
end

local function runAutoBuyMerchants(statusLabel, manual)
	if not MerchantCatalog or not MerchantCatalog.getAll then return 0 end
	local buyRemote = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("PurchaseMerchantOffer")
	local snap = getDataSnapshot()
	if not buyRemote or not snap then return 0 end
	local activeSet = getActiveMerchantSet()
	local hasM, hasI = false, next(state.selectedMerchantItems) ~= nil
	for mId, on in pairs(state.selectedMerchants) do
		if on and activeSet[mId] then hasM = true break end
	end
	if not hasM then
		if manual and statusLabel then statusLabel.Text = "  Merchants: Select a merchant first" end
		return 0
	end

	local bought, now = 0, workspace:GetServerTimeNow()
	local weekNum = (QuestsConfig and QuestsConfig.dailyWeekOf) and QuestsConfig.dailyWeekOf(now) or 0
	for mId, m in pairs(MerchantCatalog.getAll()) do
		if activeSet[mId] and state.selectedMerchants[mId] and MerchantCatalog.isOpen(m, now) then
			local bal = (snap.Items and snap.Items[m.currencyId]) or 0
			for idx, off in ipairs(m.offers or {}) do
				if (not hasI or state.selectedMerchantItems[off.itemId]) and MerchantCatalog.isOfferUnlocked(off, snap.ClearedBosses or {}) then
					local cap, pack = getOfferPurchaseCap(mId, off, snap, weekNum)
					local reqQty = math.clamp(math.floor(tonumber(state.merchantItemQtys and state.merchantItemQtys[off.itemId]) or 0), 0, math.max(cap, 1))
					local price = (MerchantCatalog.getTotalPrice and MerchantCatalog.getTotalPrice(off, pack)) or (off.price or 999999)
					if price > 0 and bal >= price and cap >= pack then
						local maxPacks = math.min(math.floor(bal / price), math.floor(cap / pack))
						local packs = (reqQty > 0) and math.min(maxPacks, math.floor(reqQty / pack)) or maxPacks
						local qty = packs * pack
						if qty > 0 then
							local ok, res = pcall(function() return buyRemote:InvokeServer(mId, idx, qty) end)
							if ok and res == true then bought = bought + qty bal = bal - (packs * price) end
						end
					end
				end
			end
		end
	end
	if statusLabel and (bought > 0 or manual) then
		statusLabel.Text = bought > 0 and ("  Merchants: Bought " .. bought .. "x") or "  Merchants: Nothing affordable"
	end
	return bought
end

-- Auto Claim Rewards & Batch Code Redeemer
local function runAutoClaimRewards(statusLabel, manual)
	local net, snap = ReplicatedStorage:FindFirstChild("Network"), getDataSnapshot()
	if not net or not snap then return 0 end
	local claimed, src = 0, state.rewardSources
	local function inv(name, ...)
		local r = net:FindFirstChild(name)
		if r and r:IsA("RemoteFunction") then
			local args = { ... }
			local ok, res = pcall(function() return r:InvokeServer(table.unpack(args)) end)
			if ok and (res == true or (type(res) == "number" and res > 0)) then claimed = claimed + 1 return true end
		end
		return false
	end
	if src.daily_bonus and snap.DailyBonusClaimed == false then inv("ClaimDailyBonus") end
	if src.holiday_calendar then inv("OpenAdventGift") end
	if src.milestones then inv("ClaimAllMilestones") end
	if src.season_pass then
		inv("ClaimAllSeasonPass")
		if snap.SeasonPass and type(snap.SeasonPass.repeatables) == "table" then
			for rk in pairs(snap.SeasonPass.repeatables) do inv("ClaimSeasonRepeatable", rk) end
		end
	end
	if src.countdown_pack and snap.CountdownPack and next(snap.CountdownPack) ~= nil then
		local r = net:FindFirstChild("CountdownPack_Claim")
		if r and r:IsA("RemoteEvent") then pcall(function() r:FireServer() end) claimed = claimed + 1 end
	end
	if src.free_store and snap.FreeClaims then
		for key, can in pairs(snap.FreeClaims) do
			if can == true and not (snap.PurchasedPacks and snap.PurchasedPacks[key]) then inv("ClaimFreeProduct", key) end
		end
	end
	if src.discoveries then inv("ClaimAllDiscoveries") end
	if src.extractor then
		local ext = snap.Extractor or snap.Extraction or snap.EssenceExtractor
		if type(ext) == "table" then
			local now = os.time()
			local hasReady = false
			for k, slot in pairs(ext) do
				if type(slot) == "table" and ((slot.readyAt and now >= slot.readyAt) or (slot.endTime and now >= slot.endTime) or slot.completed == true or slot.ready == true) then
					hasReady = true
					if inv("CollectExtraction", k) then break end
				end
			end
			if not hasReady and next(ext) ~= nil then inv("CollectExtraction") end
		else
			inv("CollectExtraction")
		end
	end
	if src.gifts and snap.Gifts then
		for gUid in pairs(snap.Gifts) do inv("ClaimGift", gUid) end
	end
	if statusLabel and (claimed > 0 or manual) then
		statusLabel.Text = claimed > 0 and ("  Rewards: Claimed " .. claimed .. "!") or "  Rewards: None ready"
	end
	return claimed
end

function state.runUseFrozenHearts(statusLabel, manual)
	local net, snap = ReplicatedStorage:FindFirstChild("Network"), getDataSnapshot()
	if not net or not snap then return 0 end
	local rem = net:FindFirstChild("UseFrozenHearts")
	if not rem or not rem:IsA("RemoteFunction") then
		if manual and statusLabel then statusLabel.Text = "  Frozen Hearts: Remote missing" end
		return 0
	end
	local itemKey = (state._updateConfigs.FrozenHearts and state._updateConfigs.FrozenHearts.ITEM) or "frozen_heart"
	local count = (snap.Items and snap.Items[itemKey]) or 0
	if count < 1 then
		if manual and statusLabel then statusLabel.Text = "  Frozen Hearts: None in inventory" end
		return 0
	end
	local ok, res = pcall(function() return rem:InvokeServer() end)
	if ok and res ~= false then
		if statusLabel then statusLabel.Text = "  Frozen Hearts: Used!" end
		return 1
	end
	if manual and statusLabel then statusLabel.Text = "  Frozen Hearts: " .. tostring(ok and (type(res) == "table" and res.reason or res) or "Failed") end
	return 0
end

local function redeemCodesBatch(rawText, statusLabel, resultLbl)
	if not rawText or rawText == "" then if resultLbl then resultLbl.Text = "Enter codes first" end return end
	local r = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("RedeemCode")
	if not r then if resultLbl then resultLbl.Text = "RedeemCode remote missing" end return end
	local codes, okC, failC = {}, 0, 0
	for tok in rawText:gmatch("[^%s,;]+") do table.insert(codes, tok) end
	for _, code in ipairs(codes) do
		local ok, res = pcall(function() return r:InvokeServer(code) end)
		if ok and (res == true or res == "ok" or res == "success" or res == "redeemed") then okC = okC + 1 else failC = failC + 1 end
		task.wait(0.25)
	end
	local msg = string.format("Redeemed %d / Failed %d (Total %d)", okC, failC, #codes)
	if resultLbl then resultLbl.Text = msg end
	if statusLabel then statusLabel.Text = "  Codes: " .. msg end
end

-- Quests & Combat Logic
local STOP_WORDS = { defeat=true, kill=true, slay=true, collect=true, gather=true, from=true, an=true, a=true, the=true, of=true, ["in"]=true, gems=true, coins=true, drops=true, enemies=true, mobs=true, find=true, repair=true, talk=true, speak=true, meet=true, visit=true, complete=true, clear=true, stage=true, boss=true, turn=true, claim=true, ["return"]=true, orders=true, notes=true }

local function extractKeywords(text)
	local kws = {}
	local cl = text:lower():gsub("<[^>]+>", " "):gsub("%d+/%d+", " "):gsub("[^%a%d%s]", " ")
	for w in cl:gmatch("%S+") do
		if #w >= 3 and not STOP_WORDS[w] then
			kws[w] = true
			if w:sub(-1) == "s" and #w > 3 then kws[w:sub(1, -2)] = true end
		end
	end
	return kws
end

local function classifyObjective(text)
	local cur, req = text:match("(%d+)%s*/%s*(%d+)")
	local l = text:lower()
	if (cur and req and tonumber(cur) >= tonumber(req)) or l:find("turn in") or l:find("claim") or l:find("completed") or l:find("ready") then return "turn_in" end
	if l:find("repair") or l:find("fix") then return "repair"
	elseif l:find("level up") or l:find("feed") or l:find("fruit") then return "feed"
	elseif l:find("equip") then return "equip"
	elseif l:find("talk") or l:find("speak") or l:find("meet") or l:find("visit") or l:find("return to") then return "meet_npc"
	elseif l:find("find") or l:find("search") or l:find("inspect") or l:find("locate") or l:find("seals") or l:find("map piece") then return "find"
	elseif l:find("stage") or l:find("raid") or l:find("defense") or l:find("dungeon") or l:find("wave") or l:find("chase") or l:find("corner") or l:find("rescue") or l:find("drill") then return "stage"
	elseif l:find("boss") or l:find("emperor") or l:find("portal") then return "boss" end
	return "combat"
end

local function isQuestAllowedByFilter(qId)
	if next(state.selectedQuestlines) == nil then return true end
	local allowedNpcs, allowedMaps = {}, {}
	local maps = workspace:FindFirstChild("Maps")
	for key, enabled in pairs(state.selectedQuestlines) do
		if enabled then
			local mName, npcName = tostring(key):match("^([^:]+):(.+)$")
			if mName and npcName then
				allowedMaps[mName] = true
				allowedNpcs[npcName:lower()] = true
				local mFolder = maps and maps:FindFirstChild(mName)
				local nf = mFolder and (mFolder:FindFirstChild("NPCs") or mFolder:FindFirstChild("Npcs"))
				local npcMdl = nf and nf:FindFirstChild(npcName)
				local nid = npcMdl and npcMdl:GetAttribute("NpcId")
				if nid then allowedNpcs[tostring(nid):lower()] = true end
			else
				allowedNpcs[tostring(key):lower()] = true
			end
		end
	end
	if QuestsConfig and QuestsConfig.giverOf then
		local okG, giver = pcall(QuestsConfig.giverOf, qId)
		if okG and giver and allowedNpcs[tostring(giver):lower()] then return true end
	end
	if QuestsConfig and QuestsConfig.getAllLines then
		local okL, lines = pcall(QuestsConfig.getAllLines)
		if okL and type(lines) == "table" then
			for _, ln in ipairs(lines) do
				if type(ln.quests) == "table" then
					local hasQ = false
					for _, q in ipairs(ln.quests) do if q == qId then hasQ = true break end end
					if hasQ then
						if ln.defaultGiver and allowedNpcs[tostring(ln.defaultGiver):lower()] then return true end
						if type(ln.givers) == "table" then
							for _, g in ipairs(ln.givers) do if allowedNpcs[tostring(g):lower()] then return true end end
						end
						if ln.id and state.selectedQuestlines[ln.id] then return true end
					end
				end
			end
		end
	end
	return false
end

local function parseQuestObjectives()
	local list, allKws = {}, {}
	local snap = getDataSnapshot()
	local targetWorld = resolveWorldName(state.questMap)
	if snap and snap.QuestProgress and QuestsConfig and QuestsConfig.getQuest and QuestLogic then
		local ctx = QuestLogic.contextOf and QuestLogic.contextOf(snap)
		for qId in pairs(snap.QuestProgress) do
			if not isQuestAllowedByFilter(qId) then continue end
			local isDaily = ((QuestsConfig.isDailyId and QuestsConfig.isDailyId(qId)) or tostring(qId):lower():find("daily")) ~= nil
			if isDaily and not state.includeDailyQuests then continue end
			local isWeekly = ((QuestsConfig.isWeeklyId and QuestsConfig.isWeeklyId(qId)) or tostring(qId):lower():find("weekly")) ~= nil
			if isWeekly and not state.includeWeeklyQuests then continue end
			local okW, qWorld = pcall(QuestsConfig.worldOf, qId)
			if targetWorld ~= "All" and okW and qWorld and qWorld ~= targetWorld then continue end
			local st = ctx and QuestLogic.getQuestState and QuestLogic.getQuestState(qId, ctx)
			if st == "ready" or st == "ready_to_claim" or st == "complete" or st == "claimable" then
				local okQ, qDef = pcall(QuestsConfig.getQuest, qId)
				local kws = extractKeywords(qDef and qDef.displayName or qId)
				table.insert(list, { questId = qId, isDaily = isDaily, heading = (qDef and qDef.displayName) or qId, headingKeywords = kws, text = "Turn in " .. qId, kind = "turn_in", keywords = kws })
			elseif st == "in_progress" or not st then
				local okQ, qDef = pcall(QuestsConfig.getQuest, qId)
				if okQ and type(qDef) == "table" and type(qDef.objectives) == "table" then
					local prog = snap.QuestProgress[qId]
					for idx, ob in ipairs(qDef.objectives) do
						local cnt = (prog and prog.counts and prog.counts[idx]) or 0
						if cnt >= (ob.target or 1) then continue end
						local k = tostring(ob.kind or "")
						local mappedKind = (k == "kill" or k == "collect") and "combat" or (k == "meet" and "meet_npc" or (k == "mission" and "stage" or k))
						local kws = {}
						if ob.enemyId then kws[tostring(ob.enemyId):lower()] = true end
						if ob.npcId then kws[tostring(ob.npcId):lower()] = true end
						if ob.flagId then
							local fl = tostring(ob.flagId):lower()
							kws[fl] = true
							local stripped = fl:gsub("^[^_]+_", "")
							if stripped ~= "" and stripped ~= fl then kws[stripped] = true end
							for kw in pairs(extractKeywords(fl:gsub("_", " "))) do kws[kw] = true end
						end
						if type(ob.questItemIds) == "table" then for _, qi in ipairs(ob.questItemIds) do kws[tostring(qi):lower()] = true end end
						if ob.goal then for kw in pairs(extractKeywords(ob.goal)) do kws[kw] = true end end
						if next(kws) == nil and qDef.displayName then kws = extractKeywords(qDef.displayName) end
						for kw in pairs(kws) do allKws[kw] = true end
						table.insert(list, {
							questId = qId, isDaily = isDaily, heading = qDef.displayName or qId,
							headingKeywords = extractKeywords(qDef.displayName or ""), text = ob.goal or qDef.displayName or qId,
							kind = mappedKind, keywords = kws, rawObjective = ob, worldId = qWorld,
							anyWorldMob = (k == "kill" and ob.enemyId == nil),
						})
					end
				end
			end
		end
	end
	if #list > 0 or next(state.selectedQuestlines) ~= nil then return list, allKws end
	local hud = PlayerGui:FindFirstChild("HUD")
	local rows = hud and hud:FindFirstChild("QuestTracker") and hud.QuestTracker:FindFirstChild("Rows")
	if not rows then return list, allKws end
	for _, row in ipairs(rows:GetChildren()) do
		if row:IsA("GuiObject") and row.Visible then
			local qId = row.Name
			if not isQuestAllowedByFilter(qId) then continue end
			local isDaily = ((QuestsConfig and QuestsConfig.isDailyId and QuestsConfig.isDailyId(qId)) or qId:lower():find("daily")) ~= nil
			if isDaily and not state.includeDailyQuests then continue end
			local heading, lines = "", row:FindFirstChild("Lines")
			local hLbl = lines and lines:FindFirstChild("Kicker") and lines.Kicker:FindFirstChild("Heading") and lines.Kicker.Heading:FindFirstChild("Text")
			if hLbl and hLbl:IsA("TextLabel") then heading = hLbl.Text:gsub("<[^>]+>", "") end
			local aBtn = lines and lines:FindFirstChild("ActionRow") and lines.ActionRow:FindFirstChild("Action") and lines.ActionRow.Action:FindFirstChild("Button")
			for _, desc in ipairs(row:GetDescendants()) do
				if desc:IsA("TextLabel") and desc.Name == "Text" and desc.Parent and desc.Parent.Name == "Line" and desc.Text ~= "" then
					local cleanText = desc.Text:gsub("<[^>]+>", "")
					local lBtn = desc.Parent:FindFirstChild("Action") and desc.Parent.Action:FindFirstChild("Button")
					local kws = extractKeywords(cleanText)
					for k in pairs(kws) do allKws[k] = true end
					table.insert(list, { questId=qId, isDaily=isDaily, heading=heading, headingKeywords=extractKeywords(heading), text=cleanText, kind=classifyObjective(cleanText), keywords=kws, actionBtn=lBtn or aBtn })
				end
			end
		end
	end
	return list, allKws
end

local function autoClaimFinishedQuestsAction()
	local snap, net = getDataSnapshot(), ReplicatedStorage:FindFirstChild("Network")
	local claimRemote = net and net:FindFirstChild("ClaimQuest")
	if not snap or not QuestLogic or not QuestsConfig or not claimRemote then return 0 end
	local ctx, claimed = QuestLogic.contextOf(snap), 0
	for qId in pairs(snap.QuestProgress or {}) do
		local isD = (QuestsConfig.isDailyId and QuestsConfig.isDailyId(qId)) or tostring(qId):lower():find("daily")
		local isW = (QuestsConfig.isWeeklyId and QuestsConfig.isWeeklyId(qId)) or tostring(qId):lower():find("weekly")
		if (not isD or state.includeDailyQuests) and (not isW or state.includeWeeklyQuests) and QuestLogic.getQuestState then
			local st = QuestLogic.getQuestState(qId, ctx)
			if st == "ready" or st == "ready_to_claim" or st == "complete" or st == "claimable" then
				local ok, res = pcall(function() return claimRemote:InvokeServer(qId) end)
				if ok and res then claimed = claimed + 1 end
			end
		end
	end
	return claimed
end

local function scanQuestItemChoices()
	local out, seen = {}, {}
	local function add(qi)
		if seen[qi] then return end seen[qi] = true
		local qid = qi:GetAttribute("QuestItemId") or qi.Name
		local w = worldOfInstance(qi) or "?"
		table.insert(out, { label = string.format("%s [%s]", tostring(qid), w), value = qi:GetFullName(), instance = qi, worldId = w })
	end
	for _, qi in ipairs(CollectionService:GetTagged("QuestItem")) do add(qi) end
	if workspace:FindFirstChild("Maps") then
		for _, d in ipairs(workspace.Maps:GetDescendants()) do if d:GetAttribute("QuestItemId") ~= nil then add(d) end end
	end
	table.sort(out, function(a, b) return a.label < b.label end)
	return out
end

local function getMatchScore(name, keywords)
	local l, sc = name:lower(), 0
	for kw in pairs(keywords) do if l:find(kw, 1, true) then sc = sc + 1 end end
	return sc
end

local function findMatchingSpawnCampPositions(keywords, worldName)
	local maps = workspace:FindFirstChild("Maps")
	if not maps then return {} end
	local matches = {}
	for _, mm in ipairs(maps:GetChildren()) do
		if not worldName or worldName == "All" or mm.Name == worldName then
			local ef = mm:FindFirstChild("Enemies")
			if ef then
				local mw = mm.Name:lower()
				for _, cp in ipairs(ef:GetDescendants()) do
					if cp:IsA("BasePart") then
						local zoneName = (cp.Parent and cp.Parent ~= ef) and cp.Parent.Name or ""
						local cs = getMatchScore((cp.Name .. " " .. zoneName .. " " .. tostring(cp:GetAttribute("CampId") or "")):lower(), keywords)
						if cs > 0 then table.insert(matches, { position=cp.Position, campName=(zoneName ~= "" and zoneName or cp.Name), score=cs + (keywords[mw] and 1 or 0) }) end
					end
				end
			end
		end
	end
	table.sort(matches, function(a, b) return a.score > b.score end)
	return matches
end

local function collectEnemyModels()
	local seen, out = {}, {}
	local hostiles, _, _, sealedHostiles = scanEcsUnits()
	for mdl in pairs(hostiles) do
		if isEnemyAlive(mdl) and not seen[mdl] then seen[mdl] = true table.insert(out, mdl) end
	end
	for _, child in ipairs(workspace:GetChildren()) do
		if child:IsA("Model") and not seen[child] and not sealedHostiles[child] and isEnemyAlive(child) then
			seen[child] = true table.insert(out, child)
		end
	end
	return out
end

local function scanEnemyChoices()
	local _, _, hrp = getCharacterParts()
	local origin, maxR, wn = hrp and hrp.Position, state.maxRange, resolveWorldName(state.farmWorld)
	local counts = {}
	for _, ch in ipairs(collectEnemyModels()) do
		if isModelInWorld(ch, wn) then
			local tHRP = ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
			if not origin or maxR == 0 or (tHRP and (tHRP.Position - origin).Magnitude <= maxR) then
				counts[ch.Name] = (counts[ch.Name] or 0) + 1
			end
		end
	end
	local list = {}
	for n, c in pairs(counts) do table.insert(list, { label = string.format("%s (%d)", n, c), value = n }) end
	table.sort(list, function(a, b) return a.value < b.value end)
	return list
end

function state.updateSpiritUserRespawnFromMarkers()
	for _, m in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
		local campId = m:GetAttribute("CampId")
		if campId == "spirit_user" or m:GetAttribute("BossRespawnAt") ~= nil then
			if m:GetAttribute("CampStanding") == true then
				state.spiritUserRespawnAt = nil
			else
				local ra = tonumber(m:GetAttribute("BossRespawnAt"))
				if ra and ra > 0 then state.spiritUserRespawnAt = ra end
			end
		end
	end
end

local function getLiveBossCampWorld()
	local maps = workspace:FindFirstChild("Maps")
	for _, m in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
		local campId = m:GetAttribute("CampId")
		local isBossCamp = (campId == "spirit_user") or (m:GetAttribute("BossRespawnAt") ~= nil)
		if isBossCamp and m:GetAttribute("CampStanding") == true then
			if maps then
				for _, wFolder in ipairs(maps:GetChildren()) do
					if m:IsDescendantOf(wFolder) then return wFolder.Name end
				end
			end
			return "city"
		end
	end
	return nil
end

local function findLiveOverworldCampBoss(wn, candidates)
	local list = candidates or collectEnemyModels()
	for _, m in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
		local campId = m:GetAttribute("CampId")
		local isBossCamp = (campId == "spirit_user") or (m:GetAttribute("BossRespawnAt") ~= nil)
		if isBossCamp and m:GetAttribute("CampStanding") == true and (wn == "All" or isModelInWorld(m, wn)) then
			local mPos = findInstancePosition(m)
			if mPos then
				local bestExact, bestExactD = nil, 55
				local bestNear, bestNearD = nil, 15
				for _, child in ipairs(list) do
					local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
					if tH then
						local d = (tH.Position - mPos).Magnitude
						if campId and child.Name == campId and d < bestExactD then
							bestExactD = d
							bestExact = child
						elseif d < bestNearD then
							bestNearD = d
							bestNear = child
						end
					end
				end
				local chosen = bestExact or bestNear
				if chosen then
					local cH = chosen:FindFirstChild("HumanoidRootPart") or chosen.PrimaryPart
					return chosen, cH and cH.Position or mPos
				end
			end
		end
	end
	return nil, nil
end

function state.getHighestGemCampTarget(originPos, wn, candidates, hasEnemyFilter)
	local selected = state.farmEnemies()
	local maxR = tonumber(state.maxRange) or 0
	local bestM, bestScore, bestDist = nil, -1, math.huge
	for _, m in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
		if m:GetAttribute("CampStanding") ~= false and (wn == "All" or isModelInWorld(m, wn)) then
			local mPos = findInstancePosition(m)
			if mPos then
				local tier = m:GetAttribute("PackVariant")
				if not tier and OverworldMode and OverworldMode.getMarkerArchetype then
					local okT, tVal = pcall(OverworldMode.getMarkerArchetype, m)
					if okT and type(tVal) == "string" then tier = tVal end
				end
				tier = tostring(tier or "medium"):lower()
				local perKill = (tier == "elite" and 1.2) or (tier == "weak" and 0.8) or 1.0
				if OverworldMode and OverworldMode.killGems then
					local okG, gVal = pcall(OverworldMode.killGems, wn, tier)
					if okG and type(gVal) == "number" and gVal > 0 then perKill = gVal end
				end
				local cnt, nearM, nearD = 0, nil, math.huge
				for _, child in ipairs(candidates) do
					if not hasEnemyFilter or selected[child.Name] then
						local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
						if tH and (tH.Position - mPos).Magnitude <= 38 and isModelInWorld(child, wn) then
							local d = (tH.Position - originPos).Magnitude
							if maxR == 0 or d <= maxR then
								cnt = cnt + 1
								if d < nearD then nearD = d nearM = child end
							end
						end
					end
				end
				if cnt > 0 and nearM then
					local score = perKill * cnt
					if score > bestScore or (score == bestScore and nearD < bestDist) then
						bestScore, bestDist, bestM = score, nearD, nearM
					end
				end
			end
		end
	end
	return bestM, bestDist
end

-- Long gaps between Desert Race camps can leave no enemy models streamed in.
-- Visit standing spawns, giving each camp time to load before trying the next.
do
	local visited = setmetatable({}, { __mode = "k" })
	local destination, arrivedAt
	local blockedUntil = setmetatable({}, { __mode = "k" })
	local tracked, bestDistance, lastHp, progressAt

	function state.desertTargetStalled(target, origin, entity)
		local root = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
		if not root then
			tracked = nil
			return true
		end
		local distance = (root.Position - origin).Magnitude
		local hp = state.enemyHealth(target, entity)
		local now = os.clock()
		if target ~= tracked or distance < bestDistance - 3 or hp < lastHp then
			tracked, bestDistance, lastHp, progressAt = target, distance, hp, now
		elseif now - progressAt >= 15 then
			blockedUntil[target] = now + 10
			tracked = nil
			return true
		end
		return false
	end

	function state.availableDesertEnemies(candidates)
		local available = {}
		for _, model in ipairs(candidates) do
			if (blockedUntil[model] or 0) <= os.clock() then table.insert(available, model) end
		end
		return available
	end

	function state.nextDesertCamp(origin, world)
		local nearest, nearestDistance = nil, math.huge
		local now = os.clock()
		local maps = workspace:FindFirstChild("Maps")
		local map = maps and maps:FindFirstChild(world)
		local spawns = map and map:FindFirstChild("Enemies")
		local function consider(marker)
			local id = marker:GetAttribute("CampId") or marker.Name
			if marker:GetAttribute("CampStanding") == false or marker:GetAttribute("BossRespawnAt") then return end
			if id == "christmas_gift" or id == "christmas-gift" or id == "spirit_user" then return end
			if (visited[marker] or 0) > now or (marker.Parent and marker.Parent ~= spawns and (visited[marker.Parent] or 0) > now) or not isModelInWorld(marker, world) then return end
			local pos = findInstancePosition(marker)
			if not pos then return end
			local dist = (pos - origin).Magnitude
			if dist < nearestDistance then
				nearest, nearestDistance = marker, dist
			end
		end
		for _, marker in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do consider(marker) end
		if not nearest and spawns then
			for _, spawn in ipairs(spawns:GetDescendants()) do
				if spawn:IsA("BasePart") then consider(spawn) end
			end
		end
		if nearest ~= destination then
			destination, arrivedAt = nearest, nil
		end
		if not nearest then return nil end
		if nearestDistance <= 16 then
			arrivedAt = arrivedAt or now
			if now - arrivedAt >= 2 then
				visited[nearest] = now + 12
				if nearest.Parent and nearest.Parent ~= spawns then
					visited[nearest.Parent] = now + 15
				end
				destination, arrivedAt = nil, nil
			end
			return nil
		end
		local campId = nearest:GetAttribute("CampId")
		local campName = campId or ((nearest.Parent and nearest.Parent ~= spawns) and (nearest.Parent.Name .. " (" .. nearest.Name .. ")") or nearest.Name)
		return {position = findInstancePosition(nearest), campName = campName}
	end
end

local function getBestTarget(originPos, overrideKeywords, allowFallback)
	local maxR, wn = state.maxRange, resolveWorldName(state.farmWorld)
	local qKws = overrideKeywords
	if not qKws and state.questPriority then
		local _, keywords = parseQuestObjectives()
		qKws = keywords
	end
	local hasQ = qKws and next(qKws) ~= nil
	local candidates = collectEnemyModels()
	local desertFarm = state.autoFarm and not overrideKeywords and state.isDesertWorld(wn)
	if desertFarm then candidates = state.availableDesertEnemies(candidates) end

	if state.prioritizeOverworldBoss and not overrideKeywords and not state.isDesertWorld(wn) then
		local bossM, bPos = findLiveOverworldCampBoss(state.huntingMiniBossWorld or wn, candidates)
		if bossM and bPos then
			return bossM, (bPos - originPos).Magnitude, false, nil
		end
	end

	if hasQ then
		local camps = findMatchingSpawnCampPositions(qKws, wn)
		if #camps > 0 then
			local bestM, bestD = nil, math.huge
			for _, camp in ipairs(camps) do
				for _, child in ipairs(candidates) do
					local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
					if tH and (tH.Position - camp.position).Magnitude <= 35 then
						local d = (tH.Position - originPos).Magnitude
						if d < bestD then bestD = d bestM = child end
					end
				end
			end
			if bestM then return bestM, bestD, true, nil end
			return nil, math.huge, true, camps[1]
		end
	end

	local selected = state.farmEnemies()
	local hasEnemyFilter = next(selected) ~= nil
	local bQM, bQD, bQS, bSM, bSD = nil, math.huge, 0, nil, math.huge
	for _, child in ipairs(candidates) do
		if isModelInWorld(child, wn) then
			local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
			if tH then
				local dist = (tH.Position - originPos).Magnitude
				if maxR == 0 or dist <= maxR then
					if hasQ then
						local qs = getMatchScore(child.Name, qKws)
						if qs > 0 and (qs > bQS or (qs == bQS and dist < bQD)) then bQS = qs bQD = dist bQM = child end
					end
					if (not hasEnemyFilter or selected[child.Name]) and dist < bSD then bSD = dist bSM = child end
				end
			end
		end
	end
	if bQM then return bQM, bQD, true, nil end
	if state.prioritizeGemCamps and not overrideKeywords then
		local gemM, gemD = state.getHighestGemCampTarget(originPos, wn, candidates, hasEnemyFilter)
		if gemM then return gemM, gemD, false, nil end
	end
	if allowFallback == false then return nil, math.huge, false, nil end
	if not bSM and maxR > 0 then
		for _, child in ipairs(candidates) do
			if isModelInWorld(child, wn) then
				local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
				if tH and (not hasEnemyFilter or selected[child.Name]) then
					local dist = (tH.Position - originPos).Magnitude
					if dist < bSD then bSD = dist bSM = child end
				end
			end
		end
	end
	if not bSM and desertFarm then
		return nil, math.huge, false, state.nextDesertCamp(originPos, wn)
	end
	return bSM, bSD, false, nil
end

local function leftClickEnemy(_targetHRP)
	-- Disabled physical mouse movement/clicking so cursor is never hijacked
end

local function engageEnemyModel(model, targetHRP)
	local engagedByEcs = false
	if model and ECS.world and ECS.replicator then
		local hostiles, _, packByModel = scanEcsUnits()
		if hostiles[model] then
			local pack = packByModel[model]
			local srv = pack and ECS.replicator.get_server_entity and ECS.replicator:get_server_entity(pack)
			if srv then
				local alreadyFocused = false
				if ECS.HostileFocus and ECS.HostileFocus.resolve then
					local okH, hf = pcall(ECS.HostileFocus.resolve)
					if okH and hf and hf.packSet and hf.packSet[pack] then alreadyFocused = true end
				end
				local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
				local ep = net and net:FindFirstChild("EngagePack")
				if ep then
					engagedByEcs = true
					if (not alreadyFocused) or (os.clock() - (state.lastEngagePackAt or 0)) >= 1.5 then
						state.lastEngagePackAt = os.clock()
						pcall(function() ep:FireServer(srv) end)
					end
				end
			end
		end
	end
	if (not engagedByEcs) and state.autoClick and targetHRP then leftClickEnemy(targetHRP) end
end

function state.getTargetShieldState()
	if not ECS.world or not ECS.Components then return "none" end
	local hostiles = scanEcsUnits()
	local mdl = state.currentTarget
	local ent = mdl and hostiles[mdl]
	if not ent then
		local _, _, hrp = getCharacterParts()
		local bestDist = 65
		if hrp then
			for m, e in pairs(hostiles) do
				local mHrp = m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
				if mHrp then
					local d = (mHrp.Position - hrp.Position).Magnitude
					if d < bestDist then bestDist = d ent = e end
				end
			end
		end
	end
	if not ent then return "none" end
	if ECS.Components.GuardBroken and ECS.world:has(ent, ECS.Components.GuardBroken) then return "broken" end
	if (ECS.Components.Guarded and ECS.world:has(ent, ECS.Components.Guarded)) or (ECS.Components.Shielded and ECS.world:has(ent, ECS.Components.Shielded)) then
		return "shielded"
	end
	if ECS.Components.CurrentGuard then
		local cg = ECS.world:get(ent, ECS.Components.CurrentGuard)
		local mg = ECS.Components.MaxGuard and ECS.world:get(ent, ECS.Components.MaxGuard) or 0
		if type(cg) == "number" and cg > 0 then return "shielded" end
		if type(mg) == "number" and mg > 0 then return "broken" end
	end
	return "none"
end

function state.getTeamCombatNumbers()
	local sr = state._srMod or safeRequire(Shared and Shared:FindFirstChild("StatResolver"))
	local ad = state._adMod or safeRequire(Shared and Shared:FindFirstChild("ActionDefs"))
	state._srMod, state._adMod = sr, ad
	local slotDmg, teamBasic = {}, 0
	local snap = getDataSnapshot()
	local eq = (snap and snap.EquippedChampions) or {}
	local champs = (snap and snap.Champions) or {}
	for slot = 1, 10 do
		slotDmg[slot] = 0
		local uid = eq[slot]
		local ch = uid and champs[uid]
		if ch and ch.id and sr and sr.resolve and CharacterDefs and CharacterDefs.get then
			local okR, st = pcall(sr.resolve, ch.id, ch)
			local okD, def = pcall(CharacterDefs.get, ch.id)
			if okR and type(st) == "table" and sr.resolveBasicPower then
				local okB, bDmg = pcall(sr.resolveBasicPower, st, 1)
				if okB and type(bDmg) == "number" then teamBasic = teamBasic + bDmg end
			end
			if okR and type(st) == "table" and okD and type(def) == "table" and def.actions and ad and ad.get and sr.resolveAbilityPower then
				local actId = def.actions[2] or def.actions[1]
				local okA, act = pcall(ad.get, actId)
				if okA and type(act) == "table" and act.targetEffects then
					local mult = 0
					for _, eff in ipairs(act.targetEffects) do
						if eff.type == "damage" and type(eff.params) == "table" then
							mult = mult + (tonumber(eff.params.multiplier) or 0)
						end
					end
					if mult > 0 then
						local okS, sDmg = pcall(sr.resolveAbilityPower, st, mult)
						if okS and type(sDmg) == "number" then slotDmg[slot] = sDmg end
					end
				end
			end
		end
	end
	return slotDmg, teamBasic
end

function state.getPackRemainingHp()
	local hostiles, _, packByModel = scanEcsUnits()
	local anchor = state.currentTarget
	if not (anchor and hostiles[anchor]) then
		local _, _, hrp = getCharacterParts()
		local bestD = 65
		if hrp then
			for m in pairs(hostiles) do
				local mHrp = m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
				if mHrp then
					local d = (mHrp.Position - hrp.Position).Magnitude
					if d < bestD then bestD = d anchor = m end
				end
			end
		end
	end
	if not anchor then return 0, nil end
	local aHrp = anchor:FindFirstChild("HumanoidRootPart") or anchor.PrimaryPart
	local aPos = aHrp and aHrp.Position
	local aPack = packByModel[anchor]
	local totalHp = 0
	for m, ent in pairs(hostiles) do
		local samePack = (aPack ~= nil and packByModel[m] == aPack)
		if not samePack and aPos then
			local mHrp = m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
			if mHrp and (mHrp.Position - aPos).Magnitude <= 40 then samePack = true end
		end
		if m == anchor or samePack then
			local hp = state.enemyHealth(m, ent)
			if hp > 0 then totalHp = totalHp + hp end
		end
	end
	if state.pendingSkillDmg and state.pendingSkillDmg.target == anchor and os.clock() < (state.pendingSkillDmg.expiresAt or 0) then
		totalHp = math.max(0, totalHp - (state.pendingSkillDmg.dmg or 0))
	end
	return totalHp, anchor
end

function state.selectOptimalSkillSlots(slotTable)
	local totalHp, anchor = state.getPackRemainingHp()
	if totalHp <= 0 or not anchor then return {} end
	local slotDmg, teamBasic = state.getTeamCombatNumbers()
	local crs = state._crsMod or safeRequire(ClientServices and ClientServices:FindFirstChild("ClientRosterService"))
	local fu = state._fuMod or safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	state._crsMod, state._fuMod = crs, fu
	local roster = (crs and crs.ActiveRoster and fu and fu.peek) and fu.peek(crs.ActiveRoster) or nil
	local ready = {}
	for slot = 1, 10 do
		if slotTable[slot] and (slotDmg[slot] or 0) > 0 then
			local isRdy = true
			local uid = roster and roster[slot]
			if ClientChampionAbilityService and ClientChampionAbilityService.IsReady and type(uid) == "string" then
				local okR, r = pcall(ClientChampionAbilityService.IsReady, uid)
				if okR then isRdy = (r == true) end
			end
			if isRdy then table.insert(ready, { slot = slot, dmg = slotDmg[slot] }) end
		end
	end
	if #ready == 0 then return {} end
	local needed = math.max(0, totalHp - teamBasic * (tonumber(state.smartBudgetBasicHits) or 2))
	if needed <= 0 then return {} end
	local totalReadyDmg = 0
	for _, it in ipairs(ready) do totalReadyDmg = totalReadyDmg + it.dmg end
	local chosen = {}
	if totalReadyDmg <= needed then
		for _, it in ipairs(ready) do chosen[it.slot] = true end
		state.pendingSkillDmg = { target = anchor, dmg = totalReadyDmg, expiresAt = os.clock() + 2.6 }
		return chosen
	end
	local bestCount, bestOver, bestMask = #ready + 1, math.huge, 0
	local n = #ready
	local limit = bit32.lshift(1, n) - 1
	for mask = 1, limit do
		local cnt, sum = 0, 0
		for j = 1, n do
			if bit32.band(mask, bit32.lshift(1, j - 1)) ~= 0 then
				cnt = cnt + 1
				sum = sum + ready[j].dmg
			end
		end
		if sum >= needed then
			local over = sum - needed
			if cnt < bestCount or (cnt == bestCount and over < bestOver) then
				bestCount, bestOver, bestMask = cnt, over, mask
			end
		end
	end
	local pickedDmg = 0
	for j = 1, n do
		if bit32.band(bestMask, bit32.lshift(1, j - 1)) ~= 0 then
			chosen[ready[j].slot] = true
			pickedDmg = pickedDmg + ready[j].dmg
		end
	end
	if pickedDmg > 0 then
		state.pendingSkillDmg = { target = anchor, dmg = pickedDmg, expiresAt = os.clock() + 2.6 }
	end
	return chosen
end

local function useChampionAbilities()
	local slotTable, shState = state.abilitySlots, "none"
	if state.smartCastEnabled then
		shState = state.getTargetShieldState()
		slotTable = (shState == "shielded") and state.shieldBreakSlots or state.shieldBrokenSlots
	end
	if state.smartBudgetCast and shState ~= "shielded" then
		slotTable = state.selectOptimalSkillSlots(slotTable)
	end
	for slot = 1, 10 do
		if slotTable[slot] then
			local ok = ClientChampionAbilityService and ClientChampionAbilityService.ActivateBySlotIndex and pcall(ClientChampionAbilityService.ActivateBySlotIndex, slot)
			if not ok then
				local kc = CHOICES.SLOT_KEYCODES[slot]
				if VirtualInputManager and kc then pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) task.wait(0.02) VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end
			end
		end
	end
end

do
	local function getStandingChristmasGiftWorlds()
		local worlds = {}
		local ok, standing = pcall(function()
			local clientFolder = ReplicatedStorage:FindFirstChild("Client")
			local services = clientFolder and clientFolder:FindFirstChild("services")
			local cgsMod = services and services:FindFirstChild("ClientChristmasGiftState")
			local pkgs = ReplicatedStorage:FindFirstChild("Packages")
			local fusionMod = pkgs and pkgs:FindFirstChild("Fusion")
			if not cgsMod or not fusionMod then return nil end
			local cgs = require(cgsMod)
			local fusion = require(fusionMod)
			if cgs and cgs.Standing and fusion and fusion.peek then
				return fusion.peek(cgs.Standing)
			end
			return nil
		end)
		if ok and type(standing) == "table" and type(standing.unclaimed) == "table" then
			for worldId, active in pairs(standing.unclaimed) do
				if active then worlds[worldId] = true end
			end
		end
		if type(state.christmasGiftArea) == "string" and state.christmasGiftArea ~= "" then
			worlds[state.christmasGiftArea] = true
		end
		return worlds
	end

	local function isChristmasGiftModel(inst, worldId)
		if not inst or not inst.Parent then return false end
		if worldId and not isModelInWorld(inst, worldId) then return false end
		local n = inst.Name:lower()
		local cid = tostring(inst:GetAttribute("CharacterId") or ""):lower()
		return n:find("christmas_gift") ~= nil or n:find("christmas gift") ~= nil or cid:find("christmas_gift") ~= nil or inst:HasTag("ChristmasGift")
	end

	local function findChristmasGiftCampPos(worldId)
		for _, m in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
			if m:IsA("BasePart") then
				local cid = tostring(m:GetAttribute("CampId") or ""):lower()
				local mn = m.Name:lower()
				if (cid == "christmas-gift" or cid:find("christmas") or mn:find("christmas%-gift") or mn:find("christmas_gift")) and isModelInWorld(m, worldId) then
					return m.Position
				end
			end
		end
		local maps = workspace:FindFirstChild("Maps")
		local wm = maps and worldId and maps:FindFirstChild(worldId)
		if wm then
			for _, d in ipairs(wm:GetChildren()) do
				if d:IsA("BasePart") then
					local cid = tostring(d:GetAttribute("CampId") or ""):lower()
					local dn = d.Name:lower()
					if cid == "christmas-gift" or dn:find("christmas%-gift") or dn:find("christmas_gift") then
						return d.Position
					end
				end
			end
		end
		return nil
	end

	local function findChristmasGiftTarget(worldId, campPos)
		local hostiles = scanEcsUnits()
		for mdl in pairs(hostiles) do
			if isChristmasGiftModel(mdl, worldId) then
				local hrp = mdl:FindFirstChild("HumanoidRootPart") or mdl.PrimaryPart or mdl:FindFirstChildWhichIsA("BasePart")
				if hrp then return mdl, hrp, true end
			end
		end
		if campPos then
			for mdl in pairs(hostiles) do
				local hrp = mdl:FindFirstChild("HumanoidRootPart") or mdl.PrimaryPart or mdl:FindFirstChildWhichIsA("BasePart")
				if hrp and (hrp.Position - campPos).Magnitude <= 25 then
					return mdl, hrp, true
				end
			end
		end
		for _, child in ipairs(workspace:GetChildren()) do
			if child:IsA("Model") and not isChampionModel(child) and isChristmasGiftModel(child, worldId) then
				local hum = child:FindFirstChildOfClass("Humanoid")
				if not hum or hum.Health > 0 then
					local hrp = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
					if hrp then return child, hrp, false end
				end
			end
		end
		return nil, nil, false
	end

	function state.claimChristmasGiftsInOverworld(statusLabel)
		local targetWorlds = getStandingChristmasGiftWorlds()
		if next(targetWorlds) == nil then
			state.christmasGiftArea = nil
			return 0
		end
		local opened = 0
		for worldId in pairs(targetWorlds) do
			if not state.running or not state.autoChristmasGifts then break end
			if state.eventHasPriority() then return opened end
			if state.autoWorldTravel and resolveWorldName("Current") ~= worldId then
				if statusLabel then pcall(function() statusLabel.Text = "  Traveling to Christmas Gift (" .. tostring(worldId) .. ")..." end) end
				ensureWorldTravel(worldId, statusLabel)
				task.wait(0.8)
			end
			local campPos = findChristmasGiftCampPos(worldId)
			local giftModel, gHrp = findChristmasGiftTarget(worldId, campPos)
			if not giftModel and campPos then
				local _, _, hrp = getCharacterParts()
				if hrp then
					if statusLabel then pcall(function() statusLabel.Text = "  Moving to Christmas Gift camp (" .. tostring(worldId) .. ")..." end) end
					moveToCFrame(hrp, CFrame.new(campPos + Vector3.new(0, 0, 6)), true)
					for _ = 1, 8 do
						task.wait(0.3)
						giftModel, gHrp = findChristmasGiftTarget(worldId, campPos)
						if giftModel then break end
					end
				end
			elseif not giftModel then
				task.wait(0.5)
				giftModel, gHrp = findChristmasGiftTarget(worldId, campPos)
			end
			if giftModel and gHrp then
				local startAt = os.clock()
				while state.running and state.autoChristmasGifts and (os.clock() - startAt) < 25 do
					if state.eventHasPriority() then return opened end
					local stillWorlds = getStandingChristmasGiftWorlds()
					if next(stillWorlds) ~= nil and not stillWorlds[worldId] then break end
					if not giftModel.Parent then break end
					local hum = giftModel:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health <= 0 then break end
					local _, _, hrp = getCharacterParts()
					gHrp = giftModel:FindFirstChild("HumanoidRootPart") or giftModel.PrimaryPart or giftModel:FindFirstChildWhichIsA("BasePart")
					if not hrp or not gHrp then break end
					if statusLabel then pcall(function() statusLabel.Text = "  Collecting Christmas Gift (" .. tostring(worldId) .. ")..." end) end
					local dist = (hrp.Position - gHrp.Position).Magnitude
					if dist > (state.engageRange or 18) then
						moveToCFrame(hrp, CFrame.lookAt(gHrp.Position + Vector3.new(0, 0, state.offsetZ or 6), gHrp.Position), false)
					else
						cancelActiveTween()
						engageEnemyModel(giftModel, gHrp)
						if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then
							state.lastAbilityTime = os.clock()
							useChampionAbilities()
						end
					end
					task.wait(0.25)
				end
				cancelActiveTween()
				opened = opened + 1
				if state.restoreIdentity then state.restoreIdentity() end
			end
		end
		state.christmasGiftArea = nil
		return opened
	end
end

local function scanQuestNPCs(mapFilter)
	local maps = workspace:FindFirstChild("Maps")
	if not maps then return {} end
	local res = {}
	for _, mm in ipairs(maps:GetChildren()) do
		if mapFilter == "All" or mm.Name == mapFilter then
			local nf = mm:FindFirstChild("NPCs") or mm:FindFirstChild("Npcs")
			if nf then
				for _, npc in ipairs(nf:GetChildren()) do
					for _, d in ipairs(npc:GetDescendants()) do
						if d:IsA("ProximityPrompt") and (d.ActionText or ""):lower():find("talk") then
							local dn = (d.ObjectText ~= "" and d.ObjectText) or npc.Name
							table.insert(res, { key=mm.Name..":"..npc.Name, mapName=mm.Name, npcName=npc.Name, displayName=dn, model=npc, prompt=d })
							break
						end
					end
				end
			end
		end
	end
	table.sort(res, function(a, b) if a.mapName ~= b.mapName then return a.mapName < b.mapName end return a.displayName < b.displayName end)
	return res
end

local function scanQuestlineChoices()
	local out = {}
	for _, e in ipairs(scanQuestNPCs(resolveWorldName(state.questMap))) do table.insert(out, { label = string.format("%s [%s]", e.displayName, e.mapName), value = e.key }) end
	return out
end

local function advanceQuestDialogueUI()
	for _ = 1, 6 do
		local clicked = false
		for _, gui in ipairs(PlayerGui:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= EXISTING_GUI_NAME then
				local gL = gui.Name:lower()
				if gL:find("talk") or gL:find("quest") or gL:find("mission") or gL:find("scene") or gL:find("dialog") then
					for _, btn in ipairs(gui:GetDescendants()) do
						if btn:IsA("GuiButton") and btn.Visible then
							local txt = btn:IsA("TextButton") and btn.Text:lower() or ((btn:FindFirstChildOfClass("TextLabel") and btn:FindFirstChildOfClass("TextLabel").Text:lower()) or "")
							if txt:find("accept") or txt:find("claim") or txt:find("continue") or txt:find("next") or txt:find("start") or txt:find("ok") then
								if clickGuiButton(btn) then clicked = true end
							end
						end
					end
				end
			end
		end
		if not clicked then break end
		task.wait(0.25)
	end
end

local function findBestPromptInWorld(keywords, actionHint)
	local wn = LocalPlayer:GetAttribute("OverworldWorldId") or "All"
	local root = (workspace:FindFirstChild("Maps") and workspace.Maps:FindFirstChild(wn)) or workspace
	local bestP, bestS = nil, -1
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Enabled then
			local act, obj = (d.ActionText or ""):lower(), (d.ObjectText or ""):lower()
			local pn = (d.Parent and d.Parent.Name:lower() or "") .. " " .. ((d.Parent and d.Parent.Parent and d.Parent.Parent.Name:lower()) or "")
			local sc = getMatchScore(act .. " " .. obj .. " " .. pn, keywords) + ((actionHint and act:find(actionHint, 1, true)) and 3 or 0)
			if sc > bestS then bestS = sc bestP = d end
		end
	end
	return bestP, bestS
end

local function runAutoGetQuests(statusLabel)
	if state.isDoingQuestAction then return end
	state.isDoingQuestAction = true
	pcall(function()
		local wm = resolveWorldName(state.questMap)
		if state.questMap == "All" and OverworldMode and OverworldMode.getReleasedWorlds and state.autoNpcTravel then
			local tr = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("Overworld_Travel")
			for _, w in ipairs(OverworldMode.getReleasedWorlds()) do
				if tr and tr:IsA("RemoteFunction") then
					local okT, resT = pcall(function() return tr:InvokeServer(w.id) end)
					if okT and resT ~= false then task.wait(0.8) end
				end
			end
		end
		local snapQ = getDataSnapshot()
		local clearedBosses = (snapQ and snapQ.ClearedBosses) or {}
		local claimedLines = (snapQ and snapQ.ClaimedQuestlines) or {}
		local unlockedWorlds = { hub=true, alien=true, pirate=clearedBosses.alien==true, ninja=clearedBosses.pirate==true, city=clearedBosses.ninja==true, ant=clearedBosses.city==true }
		local npcs, hasF, targets = scanQuestNPCs(wm), next(state.selectedQuestlines) ~= nil, {}
		for _, e in ipairs(npcs) do
			if (not hasF or state.selectedQuestlines[e.key]) and (state.questMap ~= "All" or unlockedWorlds[e.mapName] ~= false) then
				table.insert(targets, e)
			end
		end
		if #targets == 0 then if statusLabel then statusLabel.Text = "  Quests: No matching NPCs" end return end
		local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
		local accR, clR = net and net:FindFirstChild("AcceptNpcQuest"), net and net:FindFirstChild("ClaimQuest")
		local function nextQuestForNpc(nid)
			if not QuestsConfig or not QuestsConfig.getAllLines then return nil end
			local okL, lines = pcall(QuestsConfig.getAllLines)
			if not okL or type(lines) ~= "table" then return nil end
			for _, ln in ipairs(lines) do
				local matchG = (ln.defaultGiver == nid)
				if not matchG and type(ln.givers) == "table" then for _, g in ipairs(ln.givers) do if g == nid then matchG = true break end end end
				if matchG and type(ln.quests) == "table" then
					local nx = (claimedLines[ln.id] or 0) + 1
					if ln.quests[nx] and not (snapQ and snapQ.QuestProgress and snapQ.QuestProgress[ln.quests[nx]]) then
						return ln.quests[nx]
					end
				end
			end
			return nil
		end
		for _, entry in ipairs(targets) do
			if not state.running then break end
			local npcId = entry.model and (entry.model:GetAttribute("NpcId") or entry.npcName) or entry.npcName
			local nextQid = nextQuestForNpc(npcId)
			if nextQid and accR and accR:IsA("RemoteFunction") then
				if state.autoNpcTravel then ensureWorldTravel(entry.mapName, statusLabel) end
				local okA, resA = pcall(function() return accR:InvokeServer(npcId, nextQid) end)
				if okA and resA then
					if statusLabel then statusLabel.Text = "  Accepted: " .. tostring(nextQid) end
					task.wait(0.25)
					if state.restoreIdentity then state.restoreIdentity() end
				else
		local _, _, hrp = getCharacterParts()
					if hrp and entry.model and entry.model.Parent then
						if state.autoNpcTravel then local p = entry.model:GetPivot().Position moveToCFrame(hrp, CFrame.lookAt(p + Vector3.new(0,0,5), p), true) task.wait(0.15) end
						if statusLabel then statusLabel.Text = "  Quests: Talking to " .. entry.displayName end
						triggerPrompt(entry.prompt) task.wait(0.35) advanceQuestDialogueUI()
						if clR and clR:IsA("RemoteFunction") then pcall(function() clR:InvokeServer(npcId) end) end
						pcall(function() accR:InvokeServer(npcId, nextQid) end)
						task.wait(0.3)
					end
				end
			end
		end
		if statusLabel then statusLabel.Text = "  Quests: NPC check complete" end
	end)
	state.isDoingQuestAction = false
end

local recordPreRunServer
local function executeFullQuestObjective(obj, statusLabel)
	local _, _, hrp = getCharacterParts()
	if not hrp then return false end
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	if obj.kind == "turn_in" then
		statusLabel.Text = "  Quest [Turn In]: " .. (obj.heading ~= "" and obj.heading or obj.text)
		local clR = net and net:FindFirstChild("ClaimQuest")
		if obj.questId and clR then pcall(function() clR:InvokeServer(obj.questId) end) end
		if obj.actionBtn then clickGuiButton(obj.actionBtn) task.wait(0.4) end
		local bestN, bestS = nil, 0
		for _, e in ipairs(scanQuestNPCs(LocalPlayer:GetAttribute("OverworldWorldId") or "All")) do
			local sc = getMatchScore(e.displayName .. " " .. e.npcName, obj.headingKeywords) + getMatchScore(e.displayName .. " " .. e.npcName, obj.keywords)
			if sc > bestS then bestS = sc bestN = e end
		end
		if bestN then
			local p = bestN.model:GetPivot().Position
			moveToCFrame(hrp, CFrame.lookAt(p + Vector3.new(0,0,5), p), true) task.wait(0.15)
			triggerPrompt(bestN.prompt) task.wait(0.35) advanceQuestDialogueUI()
			local nid, accR = bestN.model:GetAttribute("NpcId") or bestN.npcName, net and net:FindFirstChild("AcceptNpcQuest")
			if clR then pcall(function() clR:InvokeServer(nid) end) end
			if accR then pcall(function() accR:InvokeServer(nid) end) end
			task.wait(0.4)
			return true
		end
	elseif obj.kind == "equip" then
		local snap = getDataSnapshot()
		local rem = net and net:FindFirstChild("SetEquippedChampions")
		if snap and snap.Champions and rem and CharacterDefs and CharacterDefs.get then
			local wantEl = nil
			for _, el in ipairs({"Nature","Fire","Spark","Water","Light","Dark","Normal"}) do
				if obj.text:lower():find(el:lower(), 1, true) then wantEl = el break end
			end
			if wantEl then
				local pickUid = nil
				for uid, ch in pairs(snap.Champions) do
					local okD, def = pcall(CharacterDefs.get, ch.id)
					if okD and def and def.element == wantEl then pickUid = uid break end
				end
				if pickUid then
					local eq = table.clone(snap.EquippedChampions or {})
					local already = false
					for _, u in ipairs(eq) do if u == pickUid then already = true break end end
					if not already then
						if #eq > 0 then eq[#eq] = pickUid else eq[1] = pickUid end
						rem:FireServer(eq)
						if statusLabel then statusLabel.Text = "  Quest [Equip]: " .. wantEl end
						task.wait(0.4)
						return true
					end
				end
			end
		end
	elseif obj.kind == "feed" then
		local snap = getDataSnapshot()
		local items = (snap and snap.Items) or {}
		local uid, bestLv = nil, math.huge
		for _, cUid in ipairs((snap and snap.EquippedChampions) or {}) do
			local ch = snap.Champions and snap.Champions[cUid]
			local lv = (ch and ch.level) or 1
			if lv < bestLv then bestLv = lv uid = cUid end
		end
		if not uid and snap and snap.Champions then
			for cUid, ch in pairs(snap.Champions) do
				local lv = ch.level or 1
				if lv < bestLv then bestLv = lv uid = cUid end
			end
		end
		local rem = net and net:FindFirstChild("FeedChampion")
		if uid and rem and ItemDefs and ItemDefs.isFeedable then
			for _, c in ipairs(getFruitChoices()) do
				if c.value ~= "auto" and (items[c.value] or 0) > 0 then
					if statusLabel then statusLabel.Text = "  Quest [Feed]: " .. c.value end
					local ok, res = pcall(function() return rem:InvokeServer(uid, { [c.value] = 1 }) end)
					if ok and res and res.success then task.wait(0.35) return true end
				end
			end
		end
	elseif obj.kind == "repair" then
		local qCfg = QuestsConfig and QuestsConfig.getQuest and QuestsConfig.getQuest(obj.questId)
		local rId = qCfg and qCfg.objectives and qCfg.objectives[1] and qCfg.objectives[1].repairId
		local repR = net and net:FindFirstChild("RepairObject")
		if rId and repR then
			local okR, resR = pcall(function() return repR:InvokeServer(rId) end)
			if okR and resR then task.wait(0.4) return true end
		end
		local pr, sc = findBestPromptInWorld(obj.keywords, "repair")
		if pr and sc > 0 then
			local pos = getPromptPosition(pr)
			if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,5), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.5) return true end
		end
	elseif obj.kind == "meet_npc" then
		local bestN, bestS = nil, 0
		for _, e in ipairs(scanQuestNPCs(LocalPlayer:GetAttribute("OverworldWorldId") or "All")) do
			local sc = getMatchScore(e.displayName .. " " .. e.npcName, obj.keywords)
			if sc > bestS then bestS = sc bestN = e end
		end
		if bestN then
			local p = bestN.model:GetPivot().Position
			moveToCFrame(hrp, CFrame.lookAt(p + Vector3.new(0,0,5), p), true) task.wait(0.15)
			triggerPrompt(bestN.prompt)
			local mr = net and net:FindFirstChild("MeetNpc")
			if mr then pcall(function() mr:FireServer(bestN.model:GetAttribute("NpcId") or bestN.npcName) end) end
			task.wait(0.35) advanceQuestDialogueUI()
			return true
		end
	elseif obj.kind == "find" then
		local snap = getDataSnapshot()
		local ctx = snap and QuestLogic and QuestLogic.contextOf and QuestLogic.contextOf(snap)
		local wantedSet = {}
		if obj.rawObjective and type(obj.rawObjective.questItemIds) == "table" then
			for _, id in ipairs(obj.rawObjective.questItemIds) do wantedSet[tostring(id)] = true end
		end
		for _, qi in ipairs(CollectionService:GetTagged("QuestItem")) do
			local qid = tostring(qi:GetAttribute("QuestItemId") or qi.Name)
			local isWanted = (next(wantedSet) ~= nil and wantedSet[qid]) or (getMatchScore(qid, obj.keywords) > 0)
			local alreadyFound = ctx and obj.questId and QuestLogic.spotFound and QuestLogic.spotFound(obj.questId, qid, ctx)
			if isWanted and not alreadyFound then
				local pos = findInstancePosition(qi)
				if pos then
					moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true) task.wait(0.15)
					for _, pr in ipairs(qi:GetDescendants()) do if pr:IsA("ProximityPrompt") and pr.Enabled then triggerPrompt(pr) end end
					local fi = net and net:FindFirstChild("FindQuestItem")
					local picked = false
					if fi then
						local okQ, rQ = false, false
						if obj.questId then okQ, rQ = pcall(function() return fi:InvokeServer(obj.questId) end) end
						if okQ and rQ then picked = true
						else
							local ok2, r2 = pcall(function() return fi:InvokeServer(qid) end)
							if ok2 and r2 then picked = true end
						end
					end
					if picked then task.wait(0.3) return true end
					-- Guarding enemies present: engage nearest enemy within 65 studs so combat clears them
					local nearE = getBestTarget(pos, nil, true)
					if nearE then
						local tH = nearE:FindFirstChild("HumanoidRootPart") or nearE.PrimaryPart
						if tH and (tH.Position - pos).Magnitude <= 65 then
							engageEnemyModel(nearE, tH)
							if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
							task.wait(0.25)
					if state.restoreIdentity then state.restoreIdentity() end
							return true
						end
					end
				end
			end
		end
		local pr, sc = findBestPromptInWorld(obj.keywords, nil)
		if pr and sc > 0 then local pos = getPromptPosition(pr) if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.4) return true end
		elseif obj.actionBtn then clickGuiButton(obj.actionBtn) task.wait(1.0) return true end
	elseif obj.kind == "flag" then
		if obj.worldId and state.autoNpcTravel then ensureWorldTravel(obj.worldId, statusLabel) end
		local flagId = obj.rawObjective and obj.rawObjective.flagId
		local flagKws = table.clone(obj.keywords or {})
		if flagId then
			local fl = tostring(flagId):lower()
			flagKws[fl] = true
			local stripped = fl:gsub("^[^_]+_", "")
			if stripped ~= "" then flagKws[stripped] = true end
			if fl:find("veil") then flagKws.veil = true flagKws.vessel = true flagKws.veil_vessel = true end
		end
		local nearE, _, _, campF = getBestTarget(hrp.Position, flagKws, false)
		if nearE then return false end
		if campF then
			moveToCFrame(hrp, CFrame.new(campF.position + Vector3.new(0, 0, 5)), true)
			task.wait(0.2)
		end
		local pr, sc = findBestPromptInWorld(flagKws, nil)
		if pr and sc > 0 then
			local pos = getPromptPosition(pr)
			if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.4) return true end
		end
	elseif obj.kind == "boss" then
		local tw = obj.worldId or LocalPlayer:GetAttribute("OverworldWorldId") or "alien"
		if state.autoNpcTravel then ensureWorldTravel(tw, statusLabel) end
		if getBestTarget(hrp.Position, obj.keywords, false) then return false end
		local gate = workspace:FindFirstChild("Maps") and workspace.Maps:FindFirstChild(tw) and workspace.Maps[tw]:FindFirstChild("BossGate")
		if gate and net then
			local repR, cb = net:FindFirstChild("RepairObject"), net:FindFirstChild("ChallengeBoss")
			if repR then pcall(function() repR:InvokeServer(gate:GetAttribute("RepairId") or (tw .. "_boss_portal")) end) end
			if cb then
				local okB, resB = pcall(function() return cb:InvokeServer(tw) end)
				if okB and resB then task.wait(1.2) return true end
			end
		end
		local pr, sc = findBestPromptInWorld(obj.keywords, "boss")
		if pr and sc > 0 then local pos = getPromptPosition(pr) if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,5), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.5) return true end end
	elseif obj.kind == "stage" and state.includeStageQuests then
		local qCfg = QuestsConfig and QuestsConfig.getQuest and QuestsConfig.getQuest(obj.questId)
		local mid = qCfg and qCfg.objectives and qCfg.objectives[1] and qCfg.objectives[1].missionId
		if mid and net then
			recordPreRunServer()
			if ClientLobbyService and ClientLobbyService.OpenMission then pcall(ClientLobbyService.OpenMission, mid) end
			if net:FindFirstChild("Lobby_SetChosenMission") then pcall(function() net.Lobby_SetChosenMission:FireServer(mid) end) end
			task.wait(0.25)
			if state.eventHasPriority() then return true end
			if ClientLobbyService and ClientLobbyService.SetReady then callAsLocalScript(ClientLobbyService.SetReady, true)
			elseif net:FindFirstChild("Lobby_SetReady") then pcall(function() net.Lobby_SetReady:FireServer(true) end) end
			if statusLabel then statusLabel.Text = "  Quest [Stage]: " .. tostring(mid) end
			task.wait(1.0)
			return true
		elseif obj.actionBtn then
			clickGuiButton(obj.actionBtn) task.wait(1.0) return true
		end
	end
	return false
end

local function runOverworldBossCycle(statusLabel)
	if state.isDoingBossRun then return end
	state.isDoingBossRun = true
	pcall(function()
		local tw = resolveWorldName(state.bossWorld)
		if tw == "All" then tw = LocalPlayer:GetAttribute("OverworldWorldId") or "alien" end
		local gate = workspace:FindFirstChild("Maps") and workspace.Maps:FindFirstChild(tw) and workspace.Maps[tw]:FindFirstChild("BossGate")
		if not gate then statusLabel.Text = "  Boss: No BossGate in " .. tw return end
		local rp, cp = nil, nil
		for _, d in ipairs(gate:GetDescendants()) do
			if d:IsA("ProximityPrompt") then if d.Name:lower():find("repair") or (d.ActionText or ""):lower():find("repair") then rp = d else cp = d end end
		end
		local _, _, hrp = getCharacterParts()
		if not hrp then return end
		ensureWorldTravel(tw, statusLabel)
		if state.autoOpenChest then openEligibleChests(tw, state.openKeyChests, statusLabel) end
		if os.clock() < state.bossCooldownEnd then statusLabel.Text = "  Boss: Cooldown " .. formatSeconds(state.bossCooldownEnd - os.clock()) return end
		if state.autoRepairGate and rp and rp.Enabled then
			local repR = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("RepairObject")
			local rid = gate:GetAttribute("RepairId") or (tw .. "_boss_portal")
			if repR then pcall(function() repR:InvokeServer(rid) end) end
			local pos = getPromptPosition(rp) if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,5), pos), true) task.wait(0.15) triggerPrompt(rp) task.wait(0.8) end
		end
		if state.autoChallengeBoss and cp and cp.Enabled then
			local pos = getPromptPosition(cp)
			if pos then
				statusLabel.Text = "  Boss: Challenging..."
				moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,5), pos), true) task.wait(0.15)
				local cb = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("ChallengeBoss")
				if cb then pcall(function() cb:InvokeServer(tw) end) else triggerPrompt(cp) end
				task.wait(1.5)
				local bossM = getBestTarget(pos, extractKeywords(cp.ActionText or "boss"), false)
				if not bossM then bossM = select(1, findNearestInstanceEnemy(pos)) end
				if bossM then
					local clicked = false
					while state.running and state.autoBoss and isEnemyAlive(bossM) do
						if state.eventHasPriority() then return end
						local _, _, cH = getCharacterParts()
						local bH = bossM:FindFirstChild("HumanoidRootPart") or bossM.PrimaryPart
						if cH and bH then
							local gCF = CFrame.lookAt((bH.CFrame * CFrame.new(0, state.offsetY, state.offsetZ)).Position, bH.Position)
							local dist = (cH.Position - bH.Position).Magnitude
							if not clicked then
								moveToCFrame(cH, gCF, false)
								if dist <= state.engageRange or state.moveMode == "Instant" then cancelActiveTween() engageEnemyModel(bossM, bH) clicked = true end
							else
								statusLabel.Text = "  Boss: Fighting " .. bossM.Name
								engageEnemyModel(bossM, bH)
								if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
							end
						end
						task.wait(0.15)
					end
					if state.autoOpenChest then task.wait(0.8) openEligibleChests(tw, state.openKeyChests, statusLabel) end
				end
			end
		end
	end)
	state.isDoingBossRun = false
end

-- Raids, Boons, Stages, Return Server
local function getRaidChoices()
	local out = { { label = "Offered (Use Priority)", value = "offered" } }
	if RaidRunConfig and RaidRunConfig.getBaseIds then
		local ok, ids = pcall(RaidRunConfig.getBaseIds)
		if ok and type(ids) == "table" then
			for _, id in ipairs(ids) do local b = RaidRunConfig.getBase and RaidRunConfig.getBase(id) table.insert(out, { label = (b and b.displayName) or id, value = id }) end
		end
	end
	if #out == 0 then
		for _, fb in ipairs(CHOICES.FALLBACK_RAIDS) do table.insert(out, fb) end
	end
	return out
end

local function readRaidTierNumber(value, Fu)
	if type(value) == "number" then return math.floor(value) end
	if Fu and Fu.peek and value ~= nil then
		local ok, peeked = pcall(Fu.peek, value)
		if ok then
			if type(peeked) == "number" then return math.floor(peeked) end
			if type(peeked) == "table" then
				for _, key in ipairs({ "highest", "highestTier", "tier", "value", "current" }) do
					local n = tonumber(peeked[key])
					if n then return math.floor(n) end
				end
			end
		end
	end
	if type(value) == "table" then
		for _, key in ipairs({ "highest", "highestTier", "tier", "value", "current" }) do
			local n = tonumber(value[key])
			if n then return math.floor(n) end
		end
	end
	return tonumber(value) and math.floor(tonumber(value)) or nil
end

function state.getHighestRaidTier()
	local packages = ReplicatedStorage:FindFirstChild("Packages")
	local Fu = safeRequire(packages and packages:FindFirstChild("Fusion"))
	if not Fu then Fu = safeRequire(ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("Fusion")) end
	if not (ClientDataService and ClientDataService.Fusion) then return nil end
	for _, key in ipairs({ "HighestRaidTier", "RaidHighestTier", "HighestTier" }) do
		local tier = readRaidTierNumber(ClientDataService.Fusion[key], Fu)
		if tier then return math.max(0, tier) end
	end
	return nil
end

function state.getRaidMaxTier(includeNext)
	local highest = state.getHighestRaidTier()
	local selected = tonumber(state.raidTier) or 1
	local maxTier = math.max(RAID_TIER_MENU_FLOOR, selected, highest or 0)
	if includeNext or state.raidAutoNextTier then maxTier = math.max(maxTier, (highest or selected) + 1) end
	return maxTier
end

local function getRaidTierChoices()
	local out = { { label = "Intro (Tier 0)", value = 0 } }
	local highest = state.getHighestRaidTier and state.getHighestRaidTier() or nil
	local maxTier = state.getRaidMaxTier and state.getRaidMaxTier(true) or math.max(RAID_TIER_MENU_FLOOR, tonumber(state.raidTier) or 1)
	for i = 1, maxTier do
		local label = "Tier " .. i
		if highest and i == highest + 1 then label = label .. " (Next)" end
		table.insert(out, { label = label, value = i })
	end
	return out
end

local function getStageMissionChoices()
	local out = {}
	if MissionsConfig and MissionsConfig.getAll then
		local ok, allM = pcall(MissionsConfig.getAll)
		if ok and type(allM) == "table" then
			for _, m in ipairs(allM) do table.insert(out, { label = string.format("%s [%s]", tostring(m.name or m.title or m.id), tostring(m.world or m.worldId or "?")), value = m.id }) end
		end
	end
	if #out == 0 then
		for _, fb in ipairs(CHOICES.FALLBACK_MISSIONS) do table.insert(out, fb) end
	end
	table.sort(out, function(a, b) return a.label < b.label end)
	return out
end

local function getDungeonChoices()
	local out, seen = {}, {}
	if DungeonConfig and DungeonConfig.resolve then
		local ok, d = pcall(DungeonConfig.resolve)
		if ok and type(d) == "table" and d.id then
			seen[d.id] = true
			table.insert(out, { label = tostring(d.displayName or d.name or d.id), value = d.id })
		end
	end
	if not seen["castle"] then
		table.insert(out, { label = "Castle (castle)", value = "castle" })
	end
	return out
end

local function getDungeonRankChoices()
	local out = {}
	if DungeonConfig and DungeonConfig.getRanks then
		local ok, ranks = pcall(DungeonConfig.getRanks)
		if ok and type(ranks) == "table" then
			for _, r in ipairs(ranks) do
				local id = (type(r) == "table" and r.id) or (type(r) == "string" and r)
				if id then
					table.insert(out, { label = "Rank " .. tostring(id), value = tostring(id) })
				end
			end
		end
	end
	if #out == 0 then
		for _, r in ipairs({ "E", "D", "C", "B", "A", "S" }) do
			table.insert(out, { label = "Rank " .. r, value = r })
		end
	end
	return out
end

local function findUnactivatedDungeonEnemy(originPos)
	if not (ECS.world and ECS.Components and ECS.Components.CharacterModel and ECS.Components.Team) then
		return nil, math.huge
	end
	local lpEnt = getLocalPlayerEcsEntity()
	if not lpEnt or not (ECS.TeamUtils and ECS.TeamUtils.areEntitiesHostile) then
		return nil, math.huge
	end
	local blocked = state._dungeonBlockedUnactivated
	if type(blocked) ~= "table" then
		blocked = {}
		state._dungeonBlockedUnactivated = blocked
	end
	local now = os.clock()
	local bestM, bestPos, bestD = nil, nil, math.huge
	for e, mdl in ECS.world:query(ECS.Components.CharacterModel):with(ECS.Components.Team):iter() do
		if ECS.Components.Sealed and ECS.world:has(e, ECS.Components.Sealed) then continue end
		if mdl and mdl.Parent and (blocked[mdl] or 0) <= now and ECS.TeamUtils.areEntitiesHostile(lpEnt, e) then
			local hp = state.enemyHealth(mdl, e)
			if hp > 0 then
				local h = mdl:FindFirstChild("HumanoidRootPart") or mdl.PrimaryPart
				if h then
					local d = (h.Position - originPos).Magnitude
					if d < bestD then
						bestM, bestPos, bestD = mdl, h.Position, d
					end
				end
			end
		end
	end
	if bestM then
		if state._dungeonUnactTarget ~= bestM then
			state._dungeonUnactTarget = bestM
			state._dungeonUnactAt = now
			state._dungeonUnactDist = bestD
		elseif bestD < (state._dungeonUnactDist or math.huge) - 3 then
			state._dungeonUnactAt = now
			state._dungeonUnactDist = bestD
		elseif (now - (state._dungeonUnactAt or now)) >= ((bestD <= 8) and 3.0 or 14.0) then
			blocked[bestM] = now + 15
			state._dungeonUnactTarget = nil
			return nil, math.huge
		end
	else
		state._dungeonUnactTarget = nil
	end
	return bestM, bestD, bestPos
end

local function findDungeonGatePrompt()
	local _, _, hrp = getCharacterParts()
	local origin = hrp and hrp.Position
	local bestPrompt, bestPos, bestDist = nil, nil, math.huge
	local function consider(pr, fallbackInst)
		if pr and pr.Enabled then
			local pos = getPromptPosition(pr) or findInstancePosition(fallbackInst)
			local d = (origin and pos) and (pos - origin).Magnitude or 0
			if not bestPrompt or d < bestDist then
				bestPrompt, bestPos, bestDist = pr, pos, d
			end
		end
	end
	for _, g in ipairs(CollectionService:GetTagged("DungeonBossGate")) do
		if g:IsA("ProximityPrompt") then
			consider(g, g)
		else
			for _, d in ipairs(g:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					consider(d, g)
				end
			end
		end
	end
	if not bestPrompt then
		local maps = workspace:FindFirstChild("Maps")
		local primary = maps and maps:FindFirstChild("primary")
		local passages = primary and primary:FindFirstChild("Passages")
		if passages then
			for _, d in ipairs(passages:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					consider(d, d.Parent)
				end
			end
		end
	end
	return bestPrompt, bestPos
end

local function getDungeonAreaCenter(area, fallbackY)
	state._dungeonAreaCenters = state._dungeonAreaCenters or {}
	local cached = state._dungeonAreaCenters[area]
	if cached then return cached end
	local sumX, sumY, sumZ, cnt = 0, 0, 0, 0
	for _, d in ipairs(area:GetDescendants()) do
		if d:IsA("BasePart") and d.CanCollide and (d.Size.Y <= 6 or (d.Size.X * d.Size.Z) >= 16) then
			sumX += d.Position.X
			sumY += d.Position.Y
			sumZ += d.Position.Z
			cnt += 1
		end
	end
	if cnt == 0 then
		for _, d in ipairs(area:GetDescendants()) do
			if d:IsA("BasePart") then
				sumX += d.Position.X
				sumY += d.Position.Y
				sumZ += d.Position.Z
				cnt += 1
			end
		end
	end
	if cnt > 0 then
		local c = Vector3.new(sumX / cnt, (sumY / cnt) + 3, sumZ / cnt)
		state._dungeonAreaCenters[area] = c
		return c
	end
	local p = findInstancePosition(area)
	if p then
		local c = Vector3.new(p.X, p.Y or fallbackY, p.Z)
		state._dungeonAreaCenters[area] = c
		return c
	end
	return nil
end

local function findDungeonBossArenaInstance()
	local maps = workspace:FindFirstChild("Maps")
	local primary = maps and maps:FindFirstChild("primary")
	local arenas = primary and primary:FindFirstChild("Arenas")
	if not arenas then return nil end
	local passages = primary:FindFirstChild("Passages")
	local bossSeal = passages and passages:FindFirstChild("BossSeal")
	local sealPos = bossSeal and findInstancePosition(bossSeal)
	if not sealPos then
		local taggedGate = CollectionService:GetTagged("DungeonBossGate")[1]
		sealPos = taggedGate and findInstancePosition(taggedGate)
	end
	local bestArena, bestScore = nil, math.huge
	for _, a in ipairs(arenas:GetChildren()) do
		if a.Name:lower():find("boss") then return a end
		local pos = getDungeonAreaCenter(a, 0)
		if pos then
			if sealPos then
				local dx, dz = pos.X - sealPos.X, pos.Z - sealPos.Z
				local d = math.sqrt(dx * dx + dz * dz)
				if d < bestScore then
					bestScore = d
					bestArena = a
				end
			else
				bestArena = a
			end
		end
	end
	return bestArena
end

local function findDungeonBossArena(originY)
	local bossArena = findDungeonBossArenaInstance()
	return bossArena and getDungeonAreaCenter(bossArena, originY) or nil
end

local function nextDungeonArea(originPos)
	local maps = workspace:FindFirstChild("Maps")
	local primary = maps and maps:FindFirstChild("primary")
	if not primary then return nil end
	local visited = state._dungeonVisitedAreas
	if type(visited) ~= "table" then
		visited = {}
		state._dungeonVisitedAreas = visited
	end
	local bossArena = findDungeonBossArenaInstance()
	local now = os.clock()
	for _ = 1, 20 do
		local bestArea, bestPos, bestDist = nil, nil, math.huge
		for _, folderName in ipairs({ "Rooms", "Arenas" }) do
			local folder = primary:FindFirstChild(folderName)
			if folder then
				for _, area in ipairs(folder:GetChildren()) do
					local isVisited = visited[area] == true or (type(visited[area]) == "number" and visited[area] > now)
					if not isVisited and area ~= bossArena and not area.Name:lower():find("boss") then
						local pos = getDungeonAreaCenter(area, originPos.Y)
						if pos then
							local dx, dz = pos.X - originPos.X, pos.Z - originPos.Z
							local d = math.sqrt(dx * dx + dz * dz)
							if d < bestDist then
								bestArea, bestPos, bestDist = area, pos, d
							end
						end
					end
				end
			end
		end
		if not bestArea then
			state._dungeonAreaTarget, state._dungeonAreaAt, state._dungeonAreaDist = nil, 0, math.huge
			return nil
		end
		if state._dungeonAreaTarget ~= bestArea then
			state._dungeonAreaTarget = bestArea
			state._dungeonAreaAt = now
			state._dungeonAreaDist = bestDist
		elseif bestDist < (state._dungeonAreaDist or math.huge) - 3 then
			state._dungeonAreaAt = now
			state._dungeonAreaDist = bestDist
		end
		if bestDist <= 10 then
			visited[bestArea] = true
			state._dungeonAreaTarget = nil
			continue
		elseif (now - (state._dungeonAreaAt or now)) >= 12.0 then
			-- Temporarily skip if a room is behind a sealed gate so it can be revisited later.
			visited[bestArea] = now + 20
			state._dungeonAreaTarget = nil
			continue
		end
		return { area = bestArea, position = bestPos, dist = bestDist, waiting = false }
	end
	return nil
end

recordPreRunServer = function()
	state.preRunPlaceId, state.preRunJobId = game.PlaceId, game.JobId
	local okEx, exName = pcall(function() return type(identifyexecutor) == "function" and identifyexecutor() or "" end)
	local isX = (okEx and tostring(exName):lower():find("xeno") ~= nil)
	state.preRunIsPrivate = (not isX) and (game.PrivateServerId ~= "" or game.PrivateServerOwnerId ~= 0) or false
	saveConfig()
end

table.insert(state.connections, TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
	if player ~= LocalPlayer or not state.customReturnPending then return end
	state.customReturnPending = false
	if state.returnServerMode == "emptiest" and state.lastTriedEmptiestId then
		state.visitedHopServers[state.lastTriedEmptiestId] = true
		state.lastTriedEmptiestId = nil
		state.lastReturnAttempt = os.clock() - 9
		if state.statusBadge then
			pcall(function() state.statusBadge.Text = "  [Server] Emptiest server full/closed -> Trying next..." end)
		end
		return
	end
	state.customReturnFailed = true
	state.customReturnFailedAt = os.clock()
	state.pendingPostRunReturn = false
	saveConfig()
	if state.statusBadge then
		pcall(function()
			state.statusBadge.Text = "  [Server] Saved server closed/unreachable -> Lobby fallback"
		end)
	end
end))

local function fetchPublicServers(placeId)
	local pid = tonumber(placeId) or game.PlaceId
	if not pid or pid <= 0 then return {} end
	state._srvCache = state._srvCache or {}
	local cached = state._srvCache[pid]
	if cached and (os.clock() - cached.at) < 15 and #cached.list > 0 then
		return cached.list
	end
	if state._srvRateLimitUntil and os.clock() < state._srvRateLimitUntil then
		return cached and cached.list or {}
	end
	local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100", pid)
	local body, statusCode = nil, nil
	local reqFn = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
	if type(reqFn) == "function" then
		local okR, r = pcall(reqFn, { Url = url, Method = "GET" })
		if okR and type(r) == "table" then
			statusCode = tonumber(r.StatusCode or r.Status)
			if type(r.Body) == "string" and (not statusCode or statusCode < 400) then body = r.Body end
		end
	end
	if not body and statusCode ~= 429 then
		local okH, resH = pcall(function() return game:HttpGet(url) end)
		if okH and type(resH) == "string" and #resH > 10 then body = resH end
	end
	if statusCode == 429 or not body then
		state._srvRateLimitUntil = os.clock() + 12
		return cached and cached.list or {}
	end
	local okJ, data = pcall(HttpService.JSONDecode, HttpService, body)
	if not (okJ and type(data) == "table" and type(data.data) == "table") then return cached and cached.list or {} end
	local list = {}
	for _, srv in ipairs(data.data) do
		if type(srv) == "table" and srv.id and (srv.playing or 0) < (srv.maxPlayers or 999) then
			table.insert(list, srv)
		end
	end
	table.sort(list, function(a, b) return (a.playing or 999) < (b.playing or 999) end)
	state._srvCache[pid] = { at = os.clock(), list = list }
	return list
end

local function teleportToEmptiestServer(placeId, statusLabel, onlyIfSmaller)
	local pid = tonumber(placeId) or 0
	if pid <= 0 then return false end
	state.lastReturnAttempt = os.clock()
	local servers = fetchPublicServers(pid)
	local best = nil
	for _, srv in ipairs(servers) do
		if srv.id ~= game.JobId and not state.visitedHopServers[srv.id] then
			best = srv
			break
		end
	end
	if not best then
		for _, srv in ipairs(servers) do
			if srv.id ~= game.JobId then best = srv break end
		end
	end
	if not best then return false end
	if onlyIfSmaller and pid == game.PlaceId then
		local curPop = #Players:GetPlayers()
		if curPop <= 2 or (best.playing or 999) >= curPop then
			state.pendingPostRunReturn = false
			saveConfig()
			return false
		end
	end
	state.lastTriedEmptiestId = best.id
	state.customReturnPending = true
	state.customReturnAttemptAt = os.clock()
	state.customReturnFailed = false
	state.pendingPostRunReturn = (state.returnServerMode == "emptiest")
	if state.autoExecuteOnTeleport then queueTeleportReload() end
	saveConfig()
	if statusLabel then
		pcall(function() statusLabel.Text = string.format("  Joining emptiest server (%d players)...", tonumber(best.playing) or 0) end)
	end
	local okTp = pcall(function() TeleportService:TeleportToPlaceInstance(pid, best.id, LocalPlayer) end)
	if not okTp then
		state.customReturnPending = false
		state.customReturnFailed = true
		state.customReturnFailedAt = os.clock()
		saveConfig()
		return false
	end
	return true
end

local function returnToCustomServer(statusLabel)
	if state.returnServerMode == "lobby" then return false end
	if state.customReturnFailed and (os.clock() - (state.customReturnFailedAt or 0)) < 45 then return false end
	if state.customReturnPending then
		if (os.clock() - (state.customReturnAttemptAt or 0)) < 16 then return true end
		state.customReturnPending = false
		state.customReturnFailed = true
		state.customReturnFailedAt = os.clock()
		if state.returnServerMode ~= "emptiest" then state.pendingPostRunReturn = false end
		saveConfig()
		if statusLabel then pcall(function() statusLabel.Text = "  [Server] Saved server closed -> Lobby fallback" end) end
		return false
	end
	if (os.clock() - state.lastReturnAttempt) < 12 then return false end
	if state.returnServerMode == "emptiest" then
		local gmNow = workspace:GetAttribute("GamemodeId") or "overworld"
		if gmNow == "overworld" and game.PlaceId > 0 then state.overworldPlaceId = game.PlaceId end
		local pid = (gmNow == "overworld") and game.PlaceId or (state.preRunPlaceId > 0 and state.preRunPlaceId or (state.savedServerPlaceId > 0 and state.savedServerPlaceId or (state.overworldPlaceId or 0)))
		if pid <= 0 then return false end
		return teleportToEmptiestServer(pid, statusLabel, gmNow == "overworld")
	end
	local tpId, tjId = 0, ""
	if state.returnServerMode == "previous" then tpId, tjId = state.preRunPlaceId, state.preRunJobId
	elseif state.returnServerMode == "saved" then tpId, tjId = state.savedServerPlaceId, state.savedServerJobId end
	if tpId <= 0 or tjId == "" or (tpId == game.PlaceId and tjId == game.JobId) then return false end
	state.lastReturnAttempt = os.clock()
	state.customReturnPending = true
	state.customReturnAttemptAt = os.clock()
	state.customReturnFailed = false
	if state.autoExecuteOnTeleport then queueTeleportReload() end
	saveConfig()
	if statusLabel then statusLabel.Text = "  Returning to custom server..." end
	local okTp = pcall(function() TeleportService:TeleportToPlaceInstance(tpId, tjId, LocalPlayer) end)
	if not okTp then
		state.customReturnPending = false
		state.customReturnFailed = true
		state.customReturnFailedAt = os.clock()
		state.pendingPostRunReturn = false
		saveConfig()
		return false
	end
	return true
end

local function hopToNextPublicServer(statusLabel)
	if (os.clock() - state.lastServerHop) < 12 then return false end
	state.lastServerHop = os.clock()
	state.visitedHopServers[game.JobId] = true
	if statusLabel then pcall(function() statusLabel.Text = "  Server Hop: Finding server..." end) end
	local servers = fetchPublicServers(game.PlaceId)
	local chosenId = nil
	if #servers > 0 then
		local pool = {}
		for _, srv in ipairs(servers) do
			if srv.id ~= game.JobId and not state.visitedHopServers[srv.id] then table.insert(pool, srv.id) end
		end
		if #pool == 0 then
			state.visitedHopServers = { [game.JobId] = true }
			for _, srv in ipairs(servers) do
				if srv.id ~= game.JobId then table.insert(pool, srv.id) end
			end
		end
		if #pool > 0 then chosenId = pool[math.random(1, math.min(#pool, 10))] end
	end
	if state.autoExecuteOnTeleport then queueTeleportReload() end
	saveConfig()
	if chosenId then
		if statusLabel then pcall(function() statusLabel.Text = "  Server Hop: Teleporting..." end) end
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, chosenId, LocalPlayer) end)
	else
		if statusLabel then pcall(function() statusLabel.Text = "  Server Hop: Random Teleport..." end) end
		pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
	end
	return true
end

local function findNearestInstanceEnemy(originPos, deferWeepingBud)
	local hostiles = scanEcsUnits()
	local bestM, bestD, budM, budD = nil, math.huge, nil, math.huge
	for mdl in pairs(hostiles) do
		if mdl.Parent and isEnemyAlive(mdl) then
			local h = mdl:FindFirstChild("HumanoidRootPart") or mdl.PrimaryPart
			if h then
				local d = (h.Position - originPos).Magnitude
				if deferWeepingBud and mdl.Name:lower():find("weeping_bud") then
					if d < budD then budD = d budM = mdl end
				else
					if d < bestD then bestD = d bestM = mdl end
				end
			end
		end
	end
	if bestM then return bestM, bestD end
	if deferWeepingBud and budM then return budM, budD end
	if (workspace:GetAttribute("GamemodeId") or "") == "dungeon" then
		return nil, math.huge
	end
	local now = os.clock()
	local cached = state.cachedInstanceEnemies
	if not cached or (now - (state.lastInstanceFallbackScanAt or 0)) >= 0.6 then
		state.lastInstanceFallbackScanAt = now
		cached = {}
		local mapsFolder = workspace:FindFirstChild("Maps")
		local scanLists = mapsFolder and { workspace:GetChildren(), mapsFolder:GetDescendants() } or { workspace:GetChildren() }
		for _, list in ipairs(scanLists) do
			for _, inst in ipairs(list) do
				if inst:IsA("Model") and isEnemyAlive(inst) then
					table.insert(cached, inst)
				end
			end
		end
		state.cachedInstanceEnemies = cached
	end
	for _, inst in ipairs(cached) do
		if inst.Parent and isEnemyAlive(inst) then
			local h = inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart
			if h then
				local d = (h.Position - originPos).Magnitude
				if deferWeepingBud and inst.Name:lower():find("weeping_bud") then
					if d < budD then budD = d budM = inst end
				else
					if d < bestD then bestD = d bestM = inst end
				end
			end
		end
	end
	if bestM then return bestM, bestD end
	return budM, budD
end

local function engageWaveEnemy(target, statusLabel, prefix)
	local _, hum, hrp = getCharacterParts()
	if not hrp or not target then return end
	local tH = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")
	if not tH then return end
	state.currentTarget = target
	local goalCF = CFrame.lookAt((tH.CFrame * CFrame.new(0, state.offsetY, state.offsetZ)).Position, tH.Position)
	local dist = (hrp.Position - tH.Position).Magnitude
	local xzDist = Vector3.new(hrp.Position.X - tH.Position.X, 0, hrp.Position.Z - tH.Position.Z).Magnitude
	local effDist = math.min(dist, xzDist)
	local isDungeon = (prefix == "[Dungeon]") or ((workspace:GetAttribute("GamemodeId") or "") == "dungeon")
	if effDist > state.engageRange then
		if isDungeon and state.dungeonMoveTo then
			state.dungeonMoveTo(hrp, tH.Position)
		else
			moveToCFrame(hrp, goalCF, false)
		end
	elseif isDungeon then
		if state.stopDungeonMove then state.stopDungeonMove() end
		cancelActiveTween()
		if hum then hum:MoveTo(hrp.Position) end
	end
	if effDist <= state.engageRange or (not isDungeon and state.moveMode == "Instant") then
		cancelActiveTween()
		engageEnemyModel(target, tH)
		if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
	elseif dist <= math.max(state.engageRange, 60) then
		engageEnemyModel(target, tH)
	end
	if statusLabel then pcall(function() statusLabel.Text = string.format("  %s %s (%.1f)", prefix, tostring(target and target.Name or "?"), dist or 0) end) end
end

function state.stopDungeonMove()
	state._dungeonMoveActive = false
	state._dungeonPathGoal = nil
	state._dungeonPathWaypoints = nil
	state._dungeonPathIdx = nil
end

local function isDungeonSegmentClear(fromPos, toPos, char, endMargin)
	local totalVec = toPos - fromPos
	local totalLen = totalVec.Magnitude
	if totalLen <= 0.1 then return true end
	local dir = totalVec.Unit
	local exclude = char and { char } or {}
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = exclude
	local curOrigin = fromPos
	local remaining = totalLen
	for _ = 1, 8 do
		local hit = workspace:Raycast(curOrigin, dir * remaining, rp)
		if not hit then return true end
		if hit.Instance and hit.Instance.CanCollide then
			if (hit.Position - toPos).Magnitude > (endMargin or 0) then
				return false
			end
			return true
		end
		if hit.Instance then
			table.insert(exclude, hit.Instance)
			rp.FilterDescendantsInstances = exclude
		end
		local step = (hit.Position - curOrigin).Magnitude + 0.05
		remaining -= step
		if remaining <= 0.05 then return true end
		curOrigin = hit.Position + dir * 0.05
	end
	return true
end

local function computeDungeonPath(startPos, targetPos, char)
	local candidates = {
		targetPos,
		Vector3.new(targetPos.X, startPos.Y, targetPos.Z),
	}
	for _, off in ipairs({
		Vector3.new(8, 0, 0), Vector3.new(-8, 0, 0),
		Vector3.new(0, 0, 8), Vector3.new(0, 0, -8),
		Vector3.new(12, 0, 0), Vector3.new(-12, 0, 0),
		Vector3.new(0, 0, 12), Vector3.new(0, 0, -12),
	}) do
		table.insert(candidates, Vector3.new(targetPos.X, startPos.Y, targetPos.Z) + off)
	end
	local path = PathfindingService:CreatePath({ AgentRadius = 2.5, AgentHeight = 5, AgentCanJump = true })
	for _, goal in ipairs(candidates) do
		local ok = pcall(function() path:ComputeAsync(startPos, goal) end)
		if ok and path.Status == Enum.PathStatus.Success then
			local raw = path:GetWaypoints()
			if #raw > 0 then
				-- Simplify straight segments while keeping turns and walls safe via raycast.
				local pts = { raw[1].Position + Vector3.new(0, 2.5, 0) }
				local i = 1
				while i < #raw do
					local anchor = raw[i].Position + Vector3.new(0, 2.5, 0)
					local furthest = i + 1
					for j = math.min(#raw, i + 5), i + 2, -1 do
						local cand = raw[j].Position + Vector3.new(0, 2.5, 0)
						local d = cand - anchor
						if d.Magnitude > 0.1 then
							local side = d.Unit:Cross(Vector3.new(0, 1, 0))
							side = (side.Magnitude > 0.01) and side.Unit or Vector3.new(1, 0, 0)
							local clear = true
							for _, lat in ipairs({ Vector3.zero, side * 2.2, -side * 2.2 }) do
								if not isDungeonSegmentClear(anchor + lat, cand + lat, char, 2) then
									clear = false
									break
								end
							end
							if clear then
								furthest = j
								break
							end
						end
					end
					table.insert(pts, raw[furthest].Position + Vector3.new(0, 2.5, 0))
					i = furthest
				end
				return pts
			end
		end
	end
	return nil
end

function state.dungeonMoveTo(hrp, targetPos)
	local char, hum = getCharacterParts()
	if not hum or not hrp then return end
	cancelActiveTween()
	if not state._dungeonMoveConn then
		state._dungeonMoveConn = RunService.Heartbeat:Connect(function(dt)
			if not state.running or not state._dungeonMoveActive then return end
			if (workspace:GetAttribute("GamemodeId") or "") ~= "dungeon" then
				state._dungeonMoveActive = false
				return
			end
			local curChar, curHum, curHrp = getCharacterParts()
			local pts = state._dungeonPathWaypoints
			if not curHrp or not curHum or not pts or #pts == 0 then return end
			local idx = state._dungeonPathIdx or 1
			if idx > #pts then
				state._dungeonMoveActive = false
				state._dungeonPathWaypoints = nil
				state._dungeonPathIdx = nil
				return
			end
			local dest = pts[idx]
			local delta = dest - curHrp.Position
			local dist = delta.Magnitude
			while dist <= 2.5 and idx < #pts do
				idx += 1
				dest = pts[idx]
				delta = dest - curHrp.Position
				dist = delta.Magnitude
			end
			state._dungeonPathIdx = idx
			if dist <= 2.0 and idx >= #pts then
				state._dungeonMoveActive = false
				state._dungeonPathWaypoints = nil
				state._dungeonPathIdx = nil
				return
			end
			local speed = math.max(state.tweenSpeed or 90, 60)
			local stepDist = math.min(dist, speed * math.clamp(dt, 0.001, 0.05))
			local nextPos = curHrp.Position + delta.Unit * stepDist
			if not isDungeonSegmentClear(curHrp.Position, nextPos, curChar, 0) then
				state._dungeonMoveActive = false
				state._dungeonPathWaypoints = nil
				state._dungeonPathIdx = nil
				state._dungeonPathFailedAt = os.clock()
				curHum:MoveTo(curHrp.Position)
				return
			end
			local look = Vector3.new(delta.X, 0, delta.Z)
			curHrp.AssemblyLinearVelocity = Vector3.zero
			curHrp.CFrame = (look.Magnitude > 0.05) and CFrame.lookAt(nextPos, nextPos + look.Unit) or CFrame.new(nextPos)
		end)
		table.insert(state.connections, state._dungeonMoveConn)
	end
	local now = os.clock()
	local goalChanged = (not state._dungeonPathGoal) or ((state._dungeonPathGoal - targetPos).Magnitude > 10)
	local stale = (now - (state._dungeonPathAt or 0)) >= 3.0
	local failedRecently = (not goalChanged) and (state._dungeonPathFailedAt or 0) > 0 and (now - state._dungeonPathFailedAt) < 2.0
	if not failedRecently and (goalChanged or stale or not state._dungeonPathWaypoints) then
		state._dungeonPathGoal = targetPos
		state._dungeonPathAt = now
		local pts = computeDungeonPath(hrp.Position, targetPos, char)
		if pts and #pts > 0 then
			state._dungeonPathFailedAt = 0
			state._dungeonPathWaypoints = pts
			state._dungeonPathIdx = (#pts > 1) and 2 or 1
			state._dungeonMoveActive = true
		else
			state._dungeonPathFailedAt = now
			state._dungeonPathWaypoints = nil
			state._dungeonPathIdx = nil
			state._dungeonMoveActive = false
			if (targetPos - hrp.Position).Magnitude <= 20 and isDungeonSegmentClear(hrp.Position, targetPos, char, 2) then
				hum:MoveTo(targetPos)
			else
				hum:MoveTo(hrp.Position)
			end
		end
	elseif state._dungeonPathWaypoints then
		state._dungeonMoveActive = true
	elseif (targetPos - hrp.Position).Magnitude <= 20 and isDungeonSegmentClear(hrp.Position, targetPos, char, 2) then
		hum:MoveTo(targetPos)
	else
		hum:MoveTo(hrp.Position)
	end
end

-- Champion City event
(function()
	-- Roblox event 4208903805609312906 advertises hourly attacks within this
	-- UTC window. The exact minute is an estimate until a live marker appears.
	local startUtc, endUtc = 1798177800, 1798264200
	local lead, grace = 60, 90
	local run, spotted, nextScan, markerUntil, retryAt
	local entrance, lastEntrance, nextEntranceScan, stalledBoss
	local lastLeaveAttempt, lastPortalEnterAttempt = 0, 0
	local reserved = setmetatable({}, { __mode = "k" })
	local HubBossConfig = safeRequire(Config and Config:FindFirstChild("HubBoss"))
	local ClientHubBossState, ClientHubBossService
	if Client then
		for _, d in ipairs(Client:GetDescendants()) do
			if d:IsA("ModuleScript") then
				if d.Name == "ClientHubBossState" then ClientHubBossState = safeRequire(d)
				elseif d.Name == "ClientHubBossService" then ClientHubBossService = safeRequire(d) end
			end
		end
	end

	local function configured()
		return state.autoEvent == true
	end

	local function isYetiWindowOpen()
		local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
		if ClientHubBossState and ClientHubBossState.Window and Fu and Fu.peek then
			local ok, w = pcall(Fu.peek, ClientHubBossState.Window)
			if ok and w then
				if type(w) == "table" then
					local t = w.opensAt or w.startAt or w.startsAt or w.spawnAt
					if type(t) == "number" and t > os.time() then return false end
					if w.open == false or w.isOpen == false or w.active == false then return false end
				end
				return true
			end
		end
		return false
	end

	local function nextCheck()
		local now = os.time()
		if isYetiWindowOpen() then
			return now, "Doors open!"
		end
		local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
		if ClientHubBossState and ClientHubBossState.NextAt and Fu and Fu.peek then
			local ok, nextAt = pcall(Fu.peek, ClientHubBossState.NextAt)
			if ok and type(nextAt) == "number" and nextAt > state.eventHandledAt and nextAt >= now - grace and nextAt <= now + 86400 then
				return nextAt, "Server timer"
			end
		end
		local live = state.eventRespawnAt
		if live > state.eventHandledAt and live >= now - grace and live <= now + 86400 then
			return live, "Server timer"
		end
		local interval = state.eventInterval * 60
		if interval == 0 then
			if now < startUtc or now >= endUtc then return nil end
			interval = 3600
		end
		local check = math.ceil((now - grace) / interval) * interval
		if check <= state.eventHandledAt and state.eventHandledAt <= now + lead then check += interval end
		if state.eventInterval == 0 and check >= endUtc then return nil end
		return check, "Estimated check"
	end

	local function bossDue()
		if not configured() or (retryAt and os.clock() < retryAt) then return false end
		local check = nextCheck()
		return check ~= nil and check <= os.time() + lead
	end

	function state.eventOverview()
		if not state.autoEvent then return "Auto Event is off" end
		local check, source = nextCheck()
		local timing = "Watching for a live boss"
		if check then
			timing = source .. " in " .. formatSeconds(check - os.time())
			if check <= os.time() then timing = "Checking this spawn window" end
		end
		return (state.eventStatus or "Monitoring Champion City") .. "\n" .. timing
	end

	local function matchesEvent(value)
		if type(value) ~= "string" then return false end
		local id = value:lower():gsub("[^%w]", "")
		return id == "yeti" or id == "lightning" or id:find("kingyeti", 1, true) or id:find("yetiking", 1, true)
			or id:find("yetiboss", 1, true) or id:find("lightningboss", 1, true)
			or id:find("bosslightning", 1, true) or id:find("thunderboss", 1, true)
	end

	local function eventIdentity(obj)
		if matchesEvent(obj.Name) then return true end
		for _, key in ipairs({ "CampId", "CharacterId", "EnemyId", "EventId", "BossId", "BossName", "DisplayName", "SourceId", "ChestId", "ChestType" }) do
			if matchesEvent(obj:GetAttribute(key)) then return true end
		end
		for _, tag in ipairs(CollectionService:GetTags(obj)) do
			if matchesEvent(tag) then return true end
		end
		return false
	end

	local function inCity(obj)
		local world = obj:GetAttribute("WorldId") or worldOfInstance(obj)
		if world then return world == "champion_city" end
		return isModelInWorld(obj, "champion_city")
	end

	local function looksLikeEntrance(name)
		local id = name:lower()
		return id:find("portal") or id:find("circle") or id:find("entrance")
			or id:find("join") or id:find("gate") or id:find("pad")
	end

	-- A circle can be named on its model, tagged on its trigger or identified
	-- by the overhead sign. Never pick a generic lobby pad by proximity.
	local function bossEntrance(obj, identified)
		if not (obj:IsA("BasePart") or obj:IsA("Model")) then return false end
		local node = obj
		for _ = 1, 3 do
			if not node or node == workspace or node.Name == "champion_city" then break end
			if node.Name:lower():find("summon") or node:GetAttribute("Active") == false
				or node:GetAttribute("Enabled") == false then return false end
			if eventIdentity(node) or node.Name:lower():find("yeti") then identified = true end
			node = node.Parent
		end
		if not identified then
			for _, d in ipairs(obj:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and matchesEvent(d.Text) then
					identified = true
					break
				end
			end
		end
		return identified and inCity(obj) and findInstancePosition(obj) ~= nil
	end

	local function findEntrance()
		for _, tag in ipairs(CollectionService:GetAllTags()) do
			if looksLikeEntrance(tag) then
				for _, obj in ipairs(CollectionService:GetTagged(tag)) do
					if obj:IsDescendantOf(workspace) and bossEntrance(obj) then return obj end
				end
			end
		end
		-- Some signs are rendered by PlayerGui with an Adornee on the map.
		for _, gui in ipairs(PlayerGui:GetChildren()) do
			if not gui:IsA("BillboardGui") or not gui.Enabled or not gui.Adornee then continue end
			local obj = gui.Adornee
			if obj:IsA("Attachment") then obj = obj.Parent end
			if not obj or not obj:IsDescendantOf(workspace) or not looksLikeEntrance(obj.Name) then continue end
			for _, d in ipairs(gui:GetDescendants()) do
				if d:IsA("TextLabel") and d.Visible and matchesEvent(d.Text) and bossEntrance(obj, true) then
					return obj
				end
			end
		end
		local maps = workspace:FindFirstChild("Maps")
		local city = maps and maps:FindFirstChild("champion_city")
		local candidates = workspace:GetChildren()
		for _, container in ipairs(workspace:GetChildren()) do
			if container:IsA("Folder") and container ~= maps then
				for _, obj in ipairs(container:GetChildren()) do
					if looksLikeEntrance(obj.Name) then table.insert(candidates, obj) end
				end
			end
		end
		if city then
			for _, obj in ipairs(city:GetDescendants()) do
				if looksLikeEntrance(obj.Name) then table.insert(candidates, obj) end
			end
		end
		for _, obj in ipairs(candidates) do
			if looksLikeEntrance(obj.Name) and bossEntrance(obj) then return obj end
		end
	end

	local function stopWalking()
		if run and run.walker and run.walker.Parent then run.walker:Move(Vector3.zero) end
	end

	local function isInYetiDen()
		local gmNow = workspace:GetAttribute("GamemodeId")
		local mapNow = workspace:GetAttribute("MapId")
		local owNow = LocalPlayer:GetAttribute("OverworldWorldId")
		if gmNow == "hub_boss" or mapNow == "yeti_den" or owNow == "yeti_den" then
			return true
		end
		local maps = workspace:FindFirstChild("Maps")
		local den = maps and maps:FindFirstChild("yeti_den")
		if den then
			local _, _, hrp = getCharacterParts()
			if hrp and isModelInWorld(hrp, "yeti_den") then
				return true
			end
		end
		return false
	end

	local function enterCity(label)
		local now = os.clock()
		if isInYetiDen() or (run and run.enteredYeti) then
			return
		end
		if LocalPlayer:GetAttribute("OverworldWorldId") ~= "champion_city" then
			if not run.travelAt or (now - run.travelAt) >= 12 then
				run.travelAt = now
				state.eventStatus = "Traveling to Champion City for King Yeti"
				if label then pcall(function() label.Text = "  [Event] Traveling to Champion City..." end) end
				local ok = ClientHubWarpService and ClientHubWarpService.Warp and pcall(ClientHubWarpService.Warp, "Summon")
				if not ok then
					local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
					local hw = net and net:FindFirstChild("HubWarp_Request")
					if hw and hw:IsA("RemoteFunction") then ok = pcall(function() hw:InvokeServer("Summon") end) end
					if not ok then
						executeTeleport({ kind = "world", worldId = "champion_city" }, label)
					end
				end
			end
			return
		end
		local _, hum, root = getCharacterParts()
		if not root then return end
		local maps = workspace:FindFirstChild("Maps")
		local city = maps and maps:FindFirstChild("champion_city")
		local hubPortal = city and city:FindFirstChild("HubBossPortal")
		local portalPos = (hubPortal and findInstancePosition(hubPortal)) or (HubBossConfig and HubBossConfig.PORTAL_AT) or Vector3.new(-108, 18.4, 90)
		local dist = (root.Position - portalPos).Magnitude
		if dist > 14 then
			state.eventStatus = "Moving to King Yeti portal"
			if label then pcall(function() label.Text = string.format("  [Event] Moving to Yeti Portal (%.1f)", dist) end) end
			moveToCFrame(root, CFrame.new(portalPos + Vector3.new(0, 2, 0)), false)
			return
		end
		cancelActiveTween()
		local check = nextCheck()
		local windowOpen = isYetiWindowOpen()
			or (check ~= nil and check <= os.time())
			or (entrance ~= nil and entrance.Parent ~= nil)
			or (markerUntil ~= nil and markerUntil > os.clock())
		if windowOpen and (now - lastPortalEnterAttempt) >= 2.0 then
			lastPortalEnterAttempt = now
			state.eventStatus = "Entering King Yeti Boss..."
			if label then pcall(function() label.Text = "  [Event] Entering King Yeti..." end) end
			if ClientHubBossService and ClientHubBossService.Enter then
				pcall(ClientHubBossService.Enter)
			end
			if not isInYetiDen() then
				local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
				local hbEnter = net and net:FindFirstChild("HubBoss_Enter")
				if hbEnter and hbEnter:IsA("RemoteFunction") then
					pcall(function() hbEnter:InvokeServer() end)
				end
			end
			for _, src in ipairs({hubPortal, entrance}) do
				if src and src.Parent then
					for _, pr in ipairs(src:GetDescendants()) do
						if pr:IsA("ProximityPrompt") and pr.Enabled then triggerPrompt(pr) end
						if type(firetouchinterest) == "function" and pr:IsA("TouchTransmitter") and pr.Parent and pr.Parent:IsA("BasePart") then
							pcall(firetouchinterest, root, pr.Parent, 0)
							pcall(firetouchinterest, root, pr.Parent, 1)
						end
					end
				end
			end
			if isInYetiDen() and run then
				run.enteredYeti = true
			elseif hum then
				hum:MoveTo((entrance and entrance.Parent and findInstancePosition(entrance)) or portalPos)
			end
		elseif not windowOpen then
			state.eventStatus = "Waiting at King Yeti portal"
			if label then
				local rem = check and math.max(0, check - os.time()) or 0
				pcall(function() label.Text = rem > 0 and string.format("  [Event] At Yeti Portal (%ds)", rem) or "  [Event] Waiting at Yeti Portal" end)
			end
		end
	end

	local function observe()
		if nextScan and os.clock() < nextScan then return end
		nextScan = os.clock() + 1
		spotted = nil
		if not nextEntranceScan or os.clock() >= nextEntranceScan then
			nextEntranceScan = os.clock() + (run and 2 or 6)
			entrance = findEntrance()
			if not entrance then lastEntrance = nil end
		end
		local standing = false
		for _, marker in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
			if eventIdentity(marker) and inCity(marker) then
				local respawn = tonumber(marker:GetAttribute("BossRespawnAt"))
				if marker:GetAttribute("CampStanding") == true then
					standing = true
				elseif respawn and respawn > os.time() and respawn < os.time() + 86400 and respawn ~= state.eventRespawnAt then
					state.eventRespawnAt = respawn
					saveConfig()
				end
			end
		end
		if not standing then markerUntil = nil
		elseif not markerUntil then markerUntil = os.clock() + 20 end
		for _, enemy in ipairs(collectEnemyModels()) do
			if eventIdentity(enemy) and (inCity(enemy) or isInYetiDen() or isModelInWorld(enemy, "yeti_den")) then
				spotted = enemy
				break
			end
		end
	end

	local function bossPending()
		if not configured() then return false end
		observe()
		if retryAt and os.clock() < retryAt then
			if spotted == stalledBoss and entrance == lastEntrance then return false end
		end
		local check = nextCheck()
		local withinLead = isYetiWindowOpen() or (check ~= nil and check <= os.time() + lead)
		return isEnemyAlive(spotted) or (withinLead and entrance ~= nil and entrance ~= lastEntrance)
			or bossDue() or (markerUntil ~= nil and markerUntil > os.clock())
	end

	-- Candy Cane Storm moves between worlds. Only a storm announcement, its
	-- HUD, a standing storm camp or a live storm gift can start a visit.
	local stormCfg = {
		maxGifts = (state._updateConfigs.CandyStorm and tonumber(state._updateConfigs.CandyStorm.GIFTS_PER_PLAYER)) or 15,
		caneTag = (state._updateConfigs.CandyStorm and type(state._updateConfigs.CandyStorm.CANE_TAG) == "string" and state._updateConfigs.CandyStorm.CANE_TAG ~= "") and state._updateConfigs.CandyStorm.CANE_TAG or "CandyStormCane",
		interval = (state._updateConfigs.CandyStorm and tonumber(state._updateConfigs.CandyStorm.INTERVAL_SECONDS)) or 3600,
		offset = (state._updateConfigs.CandyStorm and tonumber(state._updateConfigs.CandyStorm.OFFSET_SECONDS)) or 1800,
	}
	local storm, nextStormScan, completedWorld, completedAt
	local announcedWorld, announcementUntil, nextAnnouncementScan

	local function worldInMessage(message)
		local best, length = nil, 0
		local words = " " .. message:gsub("[^%w]+", " ") .. " "
		for _, world in ipairs(getWorldChoices()) do
			if world.value == "All" or world.value == "Current" then continue end
			for _, name in ipairs({world.label, world.value}) do
				local token = name:lower():gsub("[^%w]+", " ")
				if #token > length and words:find(" " .. token .. " ", 1, true) then
					best, length = world.value, #token
				end
			end
		end
		return best
	end

	local function visibleText(obj, gui)
		while obj and obj ~= gui do
			if obj:IsA("GuiObject") and not obj.Visible then return false end
			obj = obj.Parent
		end
		return obj == gui
	end

	local function stormHud()
		local world, count, ended
		for _, gui in ipairs(PlayerGui:GetChildren()) do
			if not gui:IsA("ScreenGui") or gui.Name == EXISTING_GUI_NAME or gui.Name:lower():find("chat") then continue end
			if not gui.Enabled and not state.afkHiddenGuis[gui] then continue end
			for _, obj in ipairs(gui:GetDescendants()) do
				if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then continue end
				local msg = obj.Text:gsub("<[^>]+>", ""):lower()
				if not (msg:find("storm") or msg:find("gift") or msg:find("/%s*" .. stormCfg.maxGifts)) then continue end
				if not visibleText(obj, gui) then continue end
				local n = msg:match("gifts?%s*:?%s*(%d+)%s*/%s*" .. stormCfg.maxGifts .. "%f[%D]")
				if not n and (obj.Name .. obj.Parent.Name):lower():find("gift") then
					n = msg:match("^(%d+)%s*/%s*" .. stormCfg.maxGifts .. "%s*$")
				end
				if n and tonumber(n) <= stormCfg.maxGifts then count = tonumber(n) end
				if msg:find("best storm gifts") or msg:find("stay for the golden gift") then count = stormCfg.maxGifts end
				if msg:find("candy%s*cane%s*storm") then
					ended = ended or msg:find("ended") or msg:find("is over")
					world = worldInMessage(msg) or world
					if not world and obj.Parent ~= gui then
						for _, sibling in ipairs(obj.Parent:GetChildren()) do
							if (sibling:IsA("TextLabel") or sibling:IsA("TextButton")) and sibling.Visible and sibling ~= obj then
								world = worldInMessage(sibling.Text:gsub("<[^>]+>", ""):lower())
								if world then break end
							end
						end
					end
				end
			end
		end
		return world, count, ended
	end

	local function giftKind(obj)
		local ids = {obj.Name, table.concat(CollectionService:GetTags(obj), " ")}
		for _, key in ipairs({"CharacterId", "CampId", "EnemyId", "EventId", "DisplayName", "BossId"}) do
			local value = obj:GetAttribute(key)
			if type(value) == "string" then table.insert(ids, value) end
		end
		local id = table.concat(ids, " "):lower():gsub("[^%w]", "")
		if id:find("merchant") or id:find("shop") then return end
		local golden = id:find("golden") or id:find("giftgold") or id:find("goldgift") or obj:GetAttribute("Golden") == true
		if golden and (id:find("gift") or id:find("present") or CollectionService:HasTag(obj, stormCfg.caneTag)) then return "golden" end
		if CollectionService:HasTag(obj, stormCfg.caneTag) then return "storm" end
		if id:find("stormgift") or id:find("giftstorm") or id:find("candycanegift")
			or id:find("candycanestorm") then return "storm" end
		if id:find("christmasgift") or id:find("christmaspresent") then return end
		local name = obj.Name:lower()
		if name:find("gift") or name:find("present") or name:find("candy[_%s]?cane") then return "ordinary" end
	end

	local function giftWorld(obj)
		return obj:GetAttribute("WorldId") or obj:GetAttribute("OverworldWorldId") or worldOfInstance(obj)
	end

	local function isStormTargetInWorld(obj, targetWorld)
		if not targetWorld then return true end
		local explicit = giftWorld(obj)
		if explicit and explicit ~= "" then
			return explicit == targetWorld or (state.isDesertWorld(explicit) and state.isDesertWorld(targetWorld))
		end
		local maps = workspace:FindFirstChild("Maps")
		if maps and maps:FindFirstChild(targetWorld) then
			return isModelInWorld(obj, targetWorld)
		end
		return LocalPlayer:GetAttribute("OverworldWorldId") == targetWorld
	end

	local function scanStorm()
		local now = os.clock()
		local world, count, ended = stormHud()
		if ended then
			announcementUntil, announcedWorld, nextAnnouncementScan = nil, nil, nil
			if storm then storm.done = true end
			return
		end
		if announcementUntil and announcementUntil > now then world = world or announcedWorld end
		nextAnnouncementScan = nil
		local current = LocalPlayer:GetAttribute("OverworldWorldId")
		local camps, gifts, seen = {}, {}, {}
		local detected = world ~= nil or count ~= nil
		if storm and not storm.inferred then world = world or storm.world end
		for _, marker in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
			if marker:GetAttribute("CampStanding") ~= true then continue end
			local kind = giftKind(marker)
			if kind == "storm" or kind == "golden" then
				world = world or giftWorld(marker)
				table.insert(camps, marker)
			end
		end

		-- Plain Gift enemies are only evidence inside a known storm. A tagged
		-- decoration without a live enemy or enabled prompt is never a target.
		local function addGift(model, kind, prompt)
			if kind ~= "ordinary" then
				world = world or giftWorld(model)
				if not world then detected = true end
			end
			seen[model] = true
			table.insert(gifts, {model = model, kind = kind, prompt = prompt})
		end
		for _, enemy in ipairs(collectEnemyModels()) do
			local kind = giftKind(enemy)
			if kind then addGift(enemy, kind) end
		end
		for _, cane in ipairs(CollectionService:GetTagged(stormCfg.caneTag)) do
			if not cane.Parent or seen[cane] or not cane:IsDescendantOf(workspace) then continue end
			local kind = giftKind(cane)
			if not kind then continue end
			if cane:IsA("Model") and isEnemyAlive(cane) then
				addGift(cane, kind)
			else
				for _, prompt in ipairs(cane:GetDescendants()) do
					if prompt:IsA("ProximityPrompt") and prompt.Enabled and getPromptPosition(prompt) then
						addGift(cane, kind, prompt)
						break
					end
				end
			end
		end

		-- A counter has no location. Prefer an explicit city from the event.
		local inferred = not world
		if not world and storm then world = storm.world end
		if not world and (detected or #camps > 0) then world = current end
		if not world then return end
		if storm and storm.world ~= world then state.cancelStorm() end
		if completedAt and now - completedAt > 300 then completedWorld, completedAt = nil, nil end
		if completedWorld == world then return end
		if not storm then
			storm = { world = world, started = now, lastSeen = now }
			announcedWorld, announcementUntil = nil, nil
		end
		storm.inferred = inferred
		storm.count = count or storm.count
		storm.camp = nil
		for _, marker in ipairs(camps) do
			if isStormTargetInWorld(marker, world) then
				storm.camp = marker
				break
			end
		end

		-- Filter by city before comparing enemies and pickups. A distant
		-- enemy in another map must not suppress a local pickup.
		local _, _, root = getCharacterParts()
		local best, bestRank, nearest = nil, math.huge, math.huge
		for _, gift in ipairs(gifts) do
			if not isStormTargetInWorld(gift.model, world) then continue end
			local pos
			if gift.prompt then
				pos = getPromptPosition(gift.prompt)
			else
				local part = gift.model:FindFirstChild("HumanoidRootPart") or gift.model.PrimaryPart or gift.model:FindFirstChildWhichIsA("BasePart")
				pos = part and part.Position
			end
			if not pos then continue end
			local rank = gift.prompt and 3 or (gift.kind == "golden" and 1 or 2)
			local distance = root and (root.Position - pos).Magnitude or 0
			if rank < bestRank or (rank == bestRank and distance < nearest) then
				best, bestRank, nearest = gift, rank, distance
			end
		end
		storm.target = best and best.model
		storm.prompt = best and best.prompt
		storm.golden = best and best.kind == "golden"
		if detected or best or storm.camp then storm.lastSeen = now end
		-- A spawn gap at the gift cap is expected.
		local inSchedule = stormCfg.interval > 0 and (((os.time() - stormCfg.offset) % stormCfg.interval) <= 1200)
		local gap = (storm.count == stormCfg.maxGifts or inSchedule) and 90 or 25
		if now - storm.lastSeen > gap or now - storm.started > 1200 then storm.done = true end
	end

	function state.stormPending()
		if not state.autoCandyCaneStorm then return false end
		if not nextStormScan or os.clock() >= nextStormScan then
			nextStormScan = os.clock() + 1
			scanStorm()
		end
		return storm ~= nil
	end

	function state.cancelStorm()
		if storm and storm.active then
			state.eventBusy = false
			state.currentTarget, state.clickedTarget = nil, nil
			cancelActiveTween()
			retreatUnits()
		end
		storm, nextStormScan, completedWorld, completedAt = nil, nil, nil, nil
		announcedWorld, announcementUntil, nextAnnouncementScan = nil, nil, nil
	end

	function state.stormOverview()
		if not state.autoCandyCaneStorm then return "Auto Candy Cane Storm is off" end
		if not storm then return "Watching for a storm in any city" end
		return storm.world .. "  ·  Gifts " .. (storm.count or "?") .. "/" .. stormCfg.maxGifts .. "\n" .. (storm.phase or "Storm detected")
	end

	local function leaveActiveLobbyQueue()
		if ClientLobbyService and ClientLobbyService.SetReady then callAsLocalScript(ClientLobbyService.SetReady, false) end
		local net = ReplicatedStorage:FindFirstChild("Network")
		if net then
			local sr = net:FindFirstChild("Lobby_SetReady")
			if sr then pcall(function() sr:FireServer(false) end) end
			local ll = net:FindFirstChild("Lobby_Leave")
			if ll then pcall(function() ll:FireServer() end) end
		end
	end

	function state.stormStep(label)
		local now = os.clock()
		-- Streaming can replace the Golden Gift model during a fight.
		if storm.golden and not storm.prompt and storm.target ~= storm.foughtGolden then
			storm.foughtGolden = nil
		end
		if storm.foughtGolden and not isEnemyAlive(storm.foughtGolden) then
			if not storm.foughtGolden.Parent then
				storm.missingSince = storm.missingSince or now
				if not storm.done and now - storm.missingSince < 2 then return true end
			end
			storm.done = true
		else
			storm.missingSince = nil
		end
		if storm.done then
			local world = storm.world
			state.cancelStorm()
			completedWorld, completedAt = world, now
			return false
		end
		if not storm.active then
			storm.active, state.eventBusy = true, true
			state.currentTarget, state.clickedTarget = nil, nil
			cancelActiveTween()
			retreatUnits()
			leaveActiveLobbyQueue()
		end
		local current = LocalPlayer:GetAttribute("OverworldWorldId")
		if current ~= storm.world and not (state.isDesertWorld(current) and state.isDesertWorld(storm.world)) then
			storm.phase = "Traveling to the storm"
			if state.currentTarget then
				state.currentTarget, state.clickedTarget = nil, nil
				cancelActiveTween()
				retreatUnits()
			end
			if not storm.travelAt then
				storm.travelAt = now
				executeTeleport({kind = "world", worldId = storm.world}, label)
				return true
			elseif now - storm.travelAt > 20 then
				storm.done = true
			end
		else
			storm.travelAt = nil
			local target, prompt = storm.target, storm.prompt
			local inWorld = target and target.Parent and isStormTargetInWorld(target, storm.world)
			if inWorld and not prompt and isEnemyAlive(target) then
				storm.phase = storm.count == stormCfg.maxGifts and "Farming candy canes until the Golden Gift" or "Farming storm gifts"
				if storm.golden then
					storm.foughtGolden = target
					storm.phase = "Fighting the Golden Gift"
				end
				state.currentTarget = target
				engageWaveEnemy(target, label, "[Storm]")
				return true
			end

			if state.currentTarget then
				state.currentTarget, state.clickedTarget = nil, nil
				cancelActiveTween()
			end
			local _, _, root = getCharacterParts()
			local pos = inWorld and prompt and prompt.Enabled and prompt:IsDescendantOf(target) and getPromptPosition(prompt)
			if pos and root then
				storm.phase = "Collecting Candy Cane"
				if (root.Position - pos).Magnitude > prompt.MaxActivationDistance then
					moveToCFrame(root, CFrame.new(pos), false)
				elseif prompt ~= storm.lastPrompt or now - storm.promptAt >= 1 then
					storm.lastPrompt, storm.promptAt = prompt, now
					triggerPrompt(prompt)
				end
			else
				if target then
					storm.target, storm.prompt = nil, nil
					nextStormScan = nil
				end
				storm.phase = storm.count == stormCfg.maxGifts and "Waiting for the Golden Gift" or "Waiting for gifts"
				if root and storm.camp and storm.camp.Parent and storm.camp ~= storm.visited then
					local campPos = findInstancePosition(storm.camp)
					if campPos then
						storm.visited = storm.camp
						moveToCFrame(root, CFrame.new(campPos + Vector3.new(0, 3, 5)), false)
					end
				end
			end
		end
		if label then label.Text = "  Storm: " .. storm.phase end
		return true
	end

	function state.eventDue()
		if bossDue() then return true end
		if not state.autoCandyCaneStorm then return false end
		return storm ~= nil or (announcementUntil ~= nil and announcementUntil > os.clock())
	end

	function state.eventHasPriority()
		if state.autoEvent and bossDue() then return true end
		if state.autoCandyCaneStorm and announcementUntil ~= nil and announcementUntil > os.clock() then return true end
		if (workspace:GetAttribute("GamemodeId") or "overworld") ~= "overworld" and not isInYetiDen() then return false end
		return state.eventBusy or state.stormPending() or bossPending()
	end

	function state.cancelEvent()
		state.cancelBossEvent()
		state.cancelStorm()
	end

	-- Generic farm and boss collectors must leave event rewards for the loot team,
	-- including drops that stay in the world after a failed team change.
	function state.isReservedEventChest(inst)
		if (workspace:GetAttribute("GamemodeId") or "overworld") ~= "overworld" then return false end
		if reserved[inst] and reserved[inst] == inst:GetAttribute("ChestId") then return true end
		return state.eventBusy or (configured() and eventIdentity(inst) and inCity(inst))
	end

	local function eventDrop(inst)
		if not run or not run.position or not inst.Parent then return false end
		local cid = inst:GetAttribute("ChestId")
		if not cid or run.before[cid] or not inCity(inst) then return false end
		local pos = findChestPosition(inst, run.position)
		if not pos then return false end
		if not eventIdentity(inst) then
			if inst:GetAttribute("BossId") or inst:GetAttribute("EventId") then return false end
			if (pos - run.position).Magnitude > 65 then return false end
		end
		reserved[inst] = cid
		return true
	end

	local function readyDrop(inst)
		if not run or not state.running or not configured() or run.lootSlot ~= state.eventLootTeamSlot then return false end
		if (workspace:GetAttribute("GamemodeId") or "overworld") ~= "overworld" then return false end
		local last = run.attempts[inst]
		return eventDrop(inst) and (not last or os.clock() - last >= 2)
	end

	function state.eventTeamReady()
		return run ~= nil and state.getActiveTeamSlot(true) == run.lootSlot
	end

	function state.noteEventChestAttempt(inst)
		run.attempts[inst] = os.clock()
		run.requested = true
	end

	local function clearRun(message)
		stopWalking()
		state.eventStatus = message
		run, spotted, nextScan, state.eventBusy = nil, nil, nil, false
		state.currentTarget, state.clickedTarget = nil, nil
		cancelActiveTween()
	end

	local function finish(message)
		markerUntil = 0
		if run.position then
			for _, inst in ipairs(CollectionService:GetTagged("Chest")) do eventDrop(inst) end
			local check = nextCheck()
			if check and check <= os.time() + lead then
				state.eventHandledAt = check
				saveConfig()
			end
		end
		if run.previous then
			run.result = message
			run.restoreAt = os.clock()
			state.switchToTeamSlot(run.previous)
			state.eventStatus = "Restoring team " .. run.previous
		else
			clearRun(message)
		end
	end

	function state.cancelBossEvent()
		if run then
			for _, inst in ipairs(CollectionService:GetTagged("Chest")) do eventDrop(inst) end
			if run.previous then state.switchToTeamSlot(run.previous) end
			if run.target then retreatUnits() end
			clearRun("Event stopped")
		end
		spotted, nextScan, markerUntil, retryAt = nil, nil, nil, nil
		entrance, lastEntrance, nextEntranceScan, stalledBoss = nil, nil, nil, nil
	end

	local function collect()
		local now = os.clock()
		if not run.lootAt then
			run.lootAt = now
			cancelActiveTween()
			state.currentTarget = nil
		end
		local elapsed = now - run.lootAt
		if elapsed >= 15 then
			if run.requested then
				finish("Chest collection finished")
			elseif run.sawReward then
				finish("Could not confirm team or chest. Loot skipped.")
			else
				finish("No eligible event drops found")
			end
			return
		end

		-- Keep the combat team until a claimable reward actually appears.
		local found = false
		for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
			if eventDrop(inst) and isChestEligible(inst, state.openKeyChests) then found = true end
		end
		if not found then
			state.eventStatus = "Waiting for event chests"
			return
		end
		run.sawReward = true
		local active = state.getActiveTeamSlot(true)
		if not run then return end
		if not active then
			state.eventStatus = "Waiting for a saved combat team"
			return
		end
		if run.lootSlot and run.lootSlot > 0 and active ~= run.lootSlot then
			run.previous = run.previous or active
			state.eventStatus = "Waiting for loot team " .. run.lootSlot
			if not run.switchAt or now - run.switchAt >= 2 then
				run.switchAt = now
				state.switchToTeamSlot(run.lootSlot)
			end
			return
		end
		state.eventStatus = "Collecting on team " .. active
		openEligibleChests("All", state.openKeyChests, nil, false, readyDrop)
	end

	function state.eventStep(gm, label)
		local isYetiArena = isInYetiDen()
		if isYetiArena and state.autoEvent then
			state.eventBusy = true
			local _, _, hrp = getCharacterParts()
			if hrp then
				local t = findNearestInstanceEnemy(hrp.Position, false)
				if t then
					engageWaveEnemy(t, label, "[Yeti]")
				elseif state.hasEligibleChest("All", state.openKeyChests) then
					local lootSlot = tonumber(state.eventLootTeamSlot) or 0
					local prevSlot = state.getActiveTeamSlot()
					if lootSlot > 0 and prevSlot and prevSlot ~= lootSlot then
						state._yetiPrevSlot = prevSlot
						state.switchToTeamSlot(lootSlot)
						for _ = 1, 12 do
							if state.getActiveTeamSlot() == lootSlot or not state.running then break end
							task.wait(0.15)
						end
					end
					openEligibleChests("All", state.openKeyChests, label)
					if state._yetiPrevSlot then
						task.wait(0.25)
						state.switchToTeamSlot(state._yetiPrevSlot)
						state._yetiPrevSlot = nil
					end
				else
					if label then pcall(function() label.Text = "  [Yeti] Waiting for King Yeti / rewards..." end) end
				end
			end
			return true
		end
		if gm ~= "overworld" and not isInYetiDen() then
			if run then state.cancelBossEvent() end
			if storm then
				if storm.active then state.eventBusy = false end
				storm = nil
			end
			-- Remember a short-lived city announcement through match results.
			-- Never move or engage a storm target inside an active instance.
			if state.autoCandyCaneStorm and (not nextAnnouncementScan or os.clock() >= nextAnnouncementScan) then
				nextAnnouncementScan = os.clock() + 1
				local world, _, ended = stormHud()
				if ended then
					announcedWorld, announcementUntil = nil, nil
				elseif world then
					announcedWorld, announcementUntil = world, os.clock() + 90
				end
			end
			local yetiDue = state.autoEvent and bossDue()
			local stormDue = state.autoCandyCaneStorm and announcementUntil ~= nil and announcementUntil > os.clock()
			if yetiDue or stormDue then
				local reason = yetiDue and "King Yeti!" or "Candy Cane Storm!"
				state.eventStatus = "Canceling " .. gm .. " for " .. reason
				cancelActiveTween()
				if state.stopDungeonMove then state.stopDungeonMove() end
				retreatUnits()
				if (os.clock() - lastLeaveAttempt) >= 4.0 then
					lastLeaveAttempt = os.clock()
					if state.autoExecuteOnTeleport then queueTeleportReload() end
					saveConfig()
					if state.returnServerMode ~= "lobby" and state.autoReturnPostRun and returnToCustomServer(label) then return true end
					local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
					local lr = net and net:FindFirstChild("MatchResults_LeaveRun")
					if lr then pcall(function() lr:FireServer() end) end
					if ClientMatchResultsService and ClientMatchResultsService.RequestLeaveMatch then
						pcall(ClientMatchResultsService.RequestLeaveMatch)
					end
					local ll = net and net:FindFirstChild("Lobby_Leave")
					if ll then pcall(function() ll:FireServer() end) end
					local vr = net and net:FindFirstChild("MatchResults_SetVote")
					if vr then pcall(function() vr:FireServer("lobby", true) end) end
				end
				if label then pcall(function() label.Text = "  [Event] Leaving " .. gm .. " for " .. reason end) end
				return true
			end
			if state.autoEvent or state.autoCandyCaneStorm then
				state.eventStatus = state.eventDue() and "Returning after this run" or "Monitoring during " .. gm
			end
			return false
		end
		if not configured() or (run and run.lootSlot ~= state.eventLootTeamSlot) then
			if run or nextScan then state.cancelBossEvent() end
		end
		if not state.autoCandyCaneStorm and (storm or nextStormScan or nextAnnouncementScan) then state.cancelStorm() end
		if nextAnnouncementScan then nextStormScan = nil end
		if not isInYetiDen() and (not run or (not run.position and not run.entryAt and not run.target)) then
			if state.stormPending() then
				if run then clearRun("Watching for King Yeti after the storm") end
				return state.stormStep(label)
			end
		end
		if run and run.restoreAt then
			if state.getActiveTeamSlot(true) == run.previous then
				clearRun(run.result)
			elseif os.clock() - run.restoreAt > 8 then
				clearRun("Check your team. Restore was unconfirmed.")
			elseif not run.retried and os.clock() - run.restoreAt > 2 then
				run.retried = true
				state.switchToTeamSlot(run.previous)
			end
			return true
		end
		if not run and not bossPending() then return false end
		if not run then
			run = {lootSlot = state.eventLootTeamSlot, before = {}, attempts = {}}
			state.eventBusy = true
			state.currentTarget, state.clickedTarget = nil, nil
			cancelActiveTween()
			if not isInYetiDen() then retreatUnits() end
		end
		if not run.lootAt and not isEnemyAlive(run.target) then
			observe()
			run.target = isEnemyAlive(spotted) and spotted or nil
		end
		-- A replicated boss can be visible outside the join circle. Let the
		-- character cross the trigger before starting combat in that case.
		if not run.position and not run.target and (bossDue() or (entrance and entrance.Parent)) then
			enterCity(label)
		elseif run.position and not run.target then
			collect()
		elseif run.target then
			if not run.position then
				stopWalking()
				run.walker = nil
				lastEntrance = entrance
				run.fightAt = os.clock()
				for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
					local id = inst:GetAttribute("ChestId")
					if id then run.before[id] = true end
				end
			end
			if os.clock() - run.fightAt > 600 then
				stalledBoss = run.target
				retryAt = os.clock() + 60
				retreatUnits()
				clearRun("Fight timed out. Rechecking in one minute.")
				return false
			end
			local tPart = run.target:FindFirstChild("HumanoidRootPart") or run.target.PrimaryPart
			if not tPart then
				run.target = nil
				return false
			end
			run.position = tPart.Position
			state.eventStatus = "Fighting " .. run.target.Name
			state.currentTarget = run.target
			engageWaveEnemy(run.target, label, "[Event]")
			return true
		else
			local now = os.clock()
			local missedCity = run.travelAt and now - run.travelAt > 24 and not entrance
				and LocalPlayer:GetAttribute("OverworldWorldId") ~= "champion_city"
			if missedCity or (run.entryAt and now - run.entryAt > 35) then
				local check = nextCheck()
				stalledBoss = nil
				retryAt = now + 60
				if check and check <= os.time() + lead then
					retryAt = math.max(retryAt, now + check + grace - os.time())
				end
				clearRun("Entry unconfirmed. Watching for a live boss.")
				return false
			end
			if not run.entryAt and not bossPending() then
				clearRun("No live boss found")
				return false
			end
			enterCity(label)
		end
		-- The Event toggle can cancel this run while travel or collection yields.
		if label and state.running and state.autoEvent and state.eventStatus then
			label.Text = "  Event: " .. state.eventStatus
		end
		return true
	end
end)()

local function getDefenseWave()
	for _, source in ipairs({ workspace, LocalPlayer }) do
		for _, key in ipairs({ "DefenseWave", "Defense_CurrentWave", "CurrentWave", "RunWave", "Wave" }) do
			local wave = tonumber(source:GetAttribute(key))
			if wave then return math.floor(wave) end
		end
	end
	local fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	local uig = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientUIService") and ClientServices.ClientUIService:FindFirstChild("UIGlobals"))
	if fu and fu.peek and uig and uig.DefenseOffer then
		local ok, offer = pcall(fu.peek, uig.DefenseOffer)
		if ok and type(offer) == "table" and tonumber(offer.wave) then return math.floor(tonumber(offer.wave)) end
	end
	return nil
end

local function isDefenseBossTarget(target)
	if not target then return false end
	for _, key in ipairs({ "IsBoss", "Boss", "IsBossUnit" }) do
		if target:GetAttribute(key) == true then return true end
	end
	local values = { tostring(target.Name or "") }
	for _, key in ipairs({ "EnemyType", "UnitType", "Type", "BossId", "BossName" }) do
		table.insert(values, tostring(target:GetAttribute(key) or ""))
	end
	local text = string.lower(table.concat(values, " "))
	return text:find("boss", 1, true) ~= nil or text:find("commander", 1, true) ~= nil or text:find("guardian", 1, true) ~= nil
end

local function handleRaidIntermission(statusLabel)
	local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	local UIG = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientUIService") and ClientServices.ClientUIService:FindFirstChild("UIGlobals"))
	local uiState = (Fu and Fu.peek and UIG and UIG.RaidIntermission) and Fu.peek(UIG.RaidIntermission) or nil
	local attr = LocalPlayer:GetAttribute("RaidIntermission")
	local data, voteKey = nil, nil
	if type(uiState) == "table" and next(uiState) ~= nil then
		data = uiState
		voteKey = tostring(data.nextStage or data.stage or data.startedAt or #((data.cards or data.options or data.choices) or {}))
	elseif type(uiState) == "string" and uiState ~= "" then
		local ok, dec = pcall(HttpService.JSONDecode, HttpService, uiState)
		if ok and type(dec) == "table" then
			data = dec
			voteKey = tostring(data.nextStage or data.stage or data.startedAt or uiState)
		end
	elseif type(attr) == "string" and attr ~= "" then
		local ok, dec = pcall(HttpService.JSONDecode, HttpService, attr)
		if ok and type(dec) == "table" then
			data = dec
			voteKey = tostring(data.nextStage or data.stage or data.startedAt or attr)
		end
	end
	if not data then return false end
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	local uidStr = tostring(LocalPlayer.UserId)
	local alreadyVoted = (state.lastIntermissionVoted == voteKey) or (type(data.votes) == "table" and data.votes[uidStr] ~= nil) or (data.chosen ~= nil)
	local alreadyReady = (type(data.ready) == "table" and data.ready[uidStr] == true)
	local cards = data.cards or data.options or data.choices or {}
	if not alreadyVoted and state.autoVoteBoons and #cards > 0 then
		local bestCid, bestRk, rankMap = nil, math.huge, {}
		local boonOrder = state.raidAutoBestBoons and getBestBoonPriority() or state.boonPriority
		for i, id in ipairs(boonOrder) do rankMap[string.lower(tostring(id))] = i end
		for _, c in ipairs(cards) do
			local cid = normalizeBoonId(c)
			local rk = rankMap[string.lower(tostring(cid))] or 999
			if rk < bestRk then bestRk = rk bestCid = cid end
		end
		if bestCid and net and net:FindFirstChild("Raid_VoteCard") then
			pcall(function() net.Raid_VoteCard:FireServer(bestCid) end)
			state.lastIntermissionVoted = voteKey
			if statusLabel then pcall(function() statusLabel.Text = "  Boon Voted: " .. tostring(bestCid) end) end
		end
	end
	if not alreadyReady and state.autoReadyNextStage and net and net:FindFirstChild("Raid_ReadyNextStage") then
		task.wait(0.2)
		pcall(function() net.Raid_ReadyNextStage:FireServer() end)
		if statusLabel then pcall(function() statusLabel.Text = "  Raid: Ready Next Stage" end) end
	end
	return true
end

local function skipStageCutscenesStep()
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	local cont = net and net:FindFirstChild("StageScene_Continue")
	local anyG = false
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= EXISTING_GUI_NAME then
			local gL = gui.Name:lower()
			if gL:find("talk") or gL:find("dialogue") or gL:find("scene") or gL:find("missiontalk") then
				local subVis = false
				for _, ch in ipairs(gui:GetChildren()) do
					if ch:IsA("GuiObject") and ch.Visible then subVis = true break end
				end
				if subVis then
					anyG = true
					for _, b in ipairs(gui:GetDescendants()) do if b:IsA("GuiButton") and b.Visible then clickGuiButton(b) end end
				end
			end
		end
	end
	if anyG and (os.clock() - state.lastCutsceneSkip) >= 0.35 then
		state.lastCutsceneSkip = os.clock()
		local cds = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientDialogueService"))
		if cds and cds.Advance then pcall(cds.Advance) end
		if cont then pcall(function() cont:FireServer() end) end
	end
end

local function handleMatchResultsVote(statusLabel, voteOverride, postWaitSec)
	local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	local visible = false
	for _, g in ipairs(PlayerGui:GetChildren()) do
		if g:IsA("ScreenGui") and g.Enabled and g.Name:lower():find("matchresult") then
			local root = g:FindFirstChild("MatchResultsRoot")
			local panel = root and root:FindFirstChild("MatchResults")
			if panel and panel:IsA("GuiObject") then
				if panel.Visible then visible = true break end
			else
				for _, ch in ipairs(g:GetChildren()) do
					if ch:IsA("GuiObject") and ch.Visible then visible = true break end
				end
				if visible then break end
			end
		end
	end
	if not visible and ClientMatchResultsService and ClientMatchResultsService.HasMatchResults and ClientMatchResultsService.MatchOngoing then
		local okM, ready = pcall(function()
			local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
			return Fu and Fu.peek and Fu.peek(ClientMatchResultsService.HasMatchResults) and (not Fu.peek(ClientMatchResultsService.MatchOngoing))
		end)
		if okM and ready then visible = true end
	end
	if not visible then state.matchVoteCastAt = 0 state.matchResultSeenAt = 0 return false end
	if ClientMatchResultsService and ClientMatchResultsService.MatchOngoing then
		local okO, ongoing = pcall(function()
			local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
			return Fu and Fu.peek and Fu.peek(ClientMatchResultsService.MatchOngoing)
		end)
		if okO and ongoing then state.matchResultSeenAt = 0 return false end
	end
	if (state.matchResultSeenAt or 0) == 0 then state.matchResultSeenAt = os.clock() end
	if state.raidAutoNextTier and (workspace:GetAttribute("GamemodeId") or "") == "raid" and state._raidNextTierAppliedAt ~= state.matchResultSeenAt then
		local outcome = nil
		if ClientMatchResultsService and ClientMatchResultsService.Outcome and Fu and Fu.peek then
			local okOutcome, value = pcall(Fu.peek, ClientMatchResultsService.Outcome)
			if okOutcome then
				if type(value) == "table" then outcome = value.outcome or value.result or value.status or value.kind or value[1]
				else outcome = value end
			end
		end
		local outcomeText = string.lower(tostring(outcome or ""))
		if outcome == true or outcomeText:find("win") or outcomeText:find("victory") or outcomeText:find("clear") or outcomeText:find("success") then
			local nextTier = (tonumber(state.raidTier) or 0) + 1
			local maxTier = state.getRaidMaxTier and state.getRaidMaxTier(true) or nextTier
			if nextTier <= maxTier then
				state.raidTier = nextTier
				state._raidNextTierAppliedAt = state.matchResultSeenAt
				saveConfig()
				if statusLabel then pcall(function() statusLabel.Text = "  [Raid] Next Tier selected: " .. tostring(nextTier) end) end
			end
		end
	end
	local waitSec = tonumber(postWaitSec) or 0
	if waitSec > 0 and (os.clock() - state.matchResultSeenAt) < waitSec then
		if statusLabel then
			pcall(function() statusLabel.Text = string.format("  Waiting %.1fs post-raid...", math.max(0, waitSec - (os.clock() - state.matchResultSeenAt))) end)
		end
		return true
	end
	-- Only change the result vote. An active run keeps its combat and loot steps.
	local returnForEvent = state.eventDue()
	if returnForEvent then
		voteOverride = "lobby"
		if state.autoExecuteOnTeleport then queueTeleportReload() end
	elseif (workspace:GetAttribute("GamemodeId") or "") == "raid" and state.autoRaid then
		local mrGui = PlayerGui and PlayerGui:FindFirstChild("MatchResults")
		local cdSecs, onlyRegroup = nil, false
		if mrGui then
			local sawRetryOrNext = false
			for _, d in ipairs(mrGui:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and type(d.Text) == "string" and d.Text ~= "" then
					local low = d.Text:lower()
					if low:find("regroup in champion city") then
						if not (low:find("retry") or low:find("next tier") or low:find("next world")) then
							onlyRegroup = true
						else
							sawRetryOrNext = true
						end
					end
					if low:find("retry %d+:%d+") or low:find("next tier %d+:%d+") or low:find("next %d+:%d+") or low:find("raid ready in %d+:%d+") or low:find("refills in %d+:%d+") then
						local h, m, s = d.Text:match("(%d+):(%d+):(%d+)")
						if h and m and s then
							cdSecs = tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s)
						else
							local m2, s2 = d.Text:match("(%d+):(%d+)")
							if m2 and s2 then cdSecs = tonumber(m2) * 60 + tonumber(s2) end
						end
						if cdSecs and cdSecs > 0 then break end
					end
				end
			end
			if sawRetryOrNext then onlyRegroup = false end
		end
		local liveWait = state.getLiveRaidCooldownSecs and state.getLiveRaidCooldownSecs(state.raidTier) or nil
		if (not cdSecs or cdSecs <= 0) and liveWait and liveWait > 0 then
			cdSecs = liveWait
		end
		if cdSecs and cdSecs > 0 then
			state.raidCooldownEnd = os.clock() + cdSecs
			state.raidCooldownUnixEnd = os.time() + cdSecs
			state.raidWaitWarped = false
			state.pendingPostRunReturn = true
			if state.autoExecuteOnTeleport then queueTeleportReload() end
			saveConfig()
			if state.returnServerMode ~= "lobby" and state.autoReturnPostRun and returnToCustomServer(statusLabel) then return true end
			if state.matchVoteCastAt and (os.clock() - state.matchVoteCastAt) < 4 then return true end
			state.matchVoteCastAt = os.clock()
			local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
			local lr = net and net:FindFirstChild("MatchResults_LeaveRun")
			if lr then pcall(function() lr:FireServer() end) end
			if ClientMatchResultsService and ClientMatchResultsService.RequestLeaveMatch then
				pcall(ClientMatchResultsService.RequestLeaveMatch)
			end
			local ll = net and net:FindFirstChild("Lobby_Leave")
			if ll then pcall(function() ll:FireServer() end) end
			local vr2 = net and net:FindFirstChild("MatchResults_SetVote")
			if vr2 then pcall(function() vr2:FireServer("lobby", true) end) end
			if mrGui then
				for _, btn in ipairs(mrGui:GetDescendants()) do
					if btn:IsA("GuiButton") and btn.Visible then
						local lbl = btn:IsA("TextButton") and btn.Text or ""
						if type(lbl) ~= "string" or lbl == "" then
							local tl = btn:FindFirstChildWhichIsA("TextLabel", true)
							lbl = tl and tl.Text or ""
						end
						local lowLbl = tostring(lbl):lower()
						if lowLbl:find("return") or lowLbl:find("lobby") or lowLbl:find("leave") then
							clickGuiButton(btn)
							if getconnections then
								pcall(function()
									for _, conn in ipairs(getconnections(btn.Activated)) do conn:Fire() end
								end)
							end
							break
						end
					end
				end
			end
			if statusLabel then
				pcall(function() statusLabel.Text = string.format("  [Raid] Limit/CD %d:%02d -> Returning to Lobby", math.floor(cdSecs / 60), cdSecs % 60) end)
			end
			return true
		elseif onlyRegroup then
			voteOverride = "lobby"
		end
	end
	local opt = voteOverride or state.afterMatchVote or "retry"
	if not returnForEvent and opt == "lobby" and state.returnServerMode ~= "lobby" and state.autoReturnPostRun then
		state.pendingPostRunReturn = true
		saveConfig()
		if returnToCustomServer(statusLabel) then return true end
	end
	if state.matchVoteCastAt and (os.clock() - state.matchVoteCastAt) < 20 then return true end
	state.matchVoteCastAt = os.clock()
	local vr = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("MatchResults_SetVote")
	if vr then pcall(function() vr:FireServer(opt, true) end)
	elseif ClientMatchResultsService and ClientMatchResultsService.SetVote then pcall(ClientMatchResultsService.SetVote, opt) end
	if statusLabel then pcall(function() statusLabel.Text = "  Match Vote: " .. opt end) end
	return true
end

state.lastResourcesGetDismiss = 0
function state.dismissResourcesGetPopup(statusLabel)
	if (os.clock() - (state.lastResourcesGetDismiss or 0)) < 0.35 then return false end
	local rg = PlayerGui and PlayerGui:FindFirstChild("ResourcesGet")
	if not (rg and rg:IsA("ScreenGui") and rg.Enabled) then return false end
	local inner = rg:FindFirstChild("ResourcesGet")
	local popup = (inner and inner:FindFirstChild("ResourcesGetPopup")) or rg:FindFirstChild("ResourcesGetPopup")
	local content = popup and popup:FindFirstChild("Content")
	if not (content and content:IsA("GuiObject") and content.Visible) then return false end
	local hitbox = content:FindFirstChild("CloseHitbox")
	if not (hitbox and hitbox:IsA("GuiButton") and hitbox.Visible and hitbox.Active) then return false end
	state.lastResourcesGetDismiss = os.clock()
	local clicked = clickGuiButton(hitbox)
	if not clicked and getconnections then
		pcall(function()
			for _, conn in ipairs(getconnections(hitbox.Activated)) do
				conn:Fire()
				clicked = true
			end
		end)
	end
	if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Continued past result popup" end) end
	return true
end

function state.getLiveRaidCooldownSecs(targetTier, targetBaseId)
	if not (ClientDataService and ClientDataService.Fusion and RaidRunConfig and RaidRunConfig.allowanceLeft) then
		return nil
	end
	local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	if not (Fu and Fu.peek) then return nil end
	local okA, allow = pcall(Fu.peek, ClientDataService.Fusion.RaidAllowance)
	if not okA then return nil end
	local baseAllows = nil
	if ClientDataService.Fusion.RaidBaseAllowances then
		local okBA, ba = pcall(Fu.peek, ClientDataService.Fusion.RaidBaseAllowances)
		if okBA and type(ba) == "table" then baseAllows = ba end
	end
	local okT, serverNow = pcall(function() return math.floor(workspace:GetServerTimeNow()) end)
	local nowSec = (okT and type(serverNow) == "number" and serverNow > 0) and serverNow or os.time()
	local tier = tonumber(targetTier)
	if tier ~= nil and RaidRunConfig.winUsesAllowance then
		local highestTier = nil
		if ClientDataService.Fusion.HighestRaidTier then
			highestTier = readRaidTierNumber(ClientDataService.Fusion.HighestRaidTier, Fu)
		end
		local okU, usesAllow = pcall(RaidRunConfig.winUsesAllowance, tier, highestTier)
		if okU and usesAllow == false then
			return 0
		end
	end
	local checkList = {}
	if targetBaseId and targetBaseId ~= "" and targetBaseId ~= "offered" then
		checkList[1] = targetBaseId
	else
		local cands = state.getOfferedRaidCandidates and state.getOfferedRaidCandidates() or {}
		if #cands > 0 then
			checkList = cands
		else
			checkList[1] = ((state.raidBaseId ~= "offered" and state.raidBaseId ~= "") and state.raidBaseId) or "marines"
		end
	end
	local minWait, sawNum = nil, false
	for _, bId in ipairs(checkList) do
		local bAllow = allow
		if RaidRunConfig.savedAllowance then
			local okSA, sa = pcall(RaidRunConfig.savedAllowance, bId, allow, baseAllows)
			if okSA then bAllow = sa end
		elseif RaidRunConfig.dailyWins and RaidRunConfig.dailyWins(bId) then
			bAllow = type(baseAllows) == "table" and baseAllows[bId] or nil
		end
		local okL, left = pcall(RaidRunConfig.allowanceLeft, bId, bAllow, nowSec)
		if okL and type(left) == "number" then
			sawNum = true
			if left > 0 then return 0 end
			local okW, waitSec = pcall(RaidRunConfig.allowanceWait, bId, bAllow, nowSec)
			if okW and type(waitSec) == "number" and waitSec > 0 then
				local w = math.ceil(waitSec)
				if not minWait or w < minWait then minWait = w end
			end
		end
	end
	if not sawNum then return nil end
	return minWait or 0
end

function state.syncRaidCooldown(persistClear)
	local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	if Fu and Fu.peek and ClientLobbyService and ClientLobbyService.CurrentLobby then
		local okL, curLob = pcall(Fu.peek, ClientLobbyService.CurrentLobby)
		if okL and type(curLob) == "table" and type(curLob.memberUserIds) == "table" and #curLob.memberUserIds > 1 and type(curLob.memberRaidReadyAt) == "table" then
			local okT, sNow = pcall(function() return workspace:GetServerTimeNow() end)
			local nowSec = (okT and type(sNow) == "number" and sNow > 0) and sNow or os.time()
			for _, readyAt in pairs(curLob.memberRaidReadyAt) do
				if type(readyAt) == "number" and readyAt > nowSec then
					return
				end
			end
		end
	end
	local liveSecs = state.getLiveRaidCooldownSecs(state.raidTier)
	if liveSecs ~= nil then
		if liveSecs <= 0 then
			if (state.raidCooldownEnd or 0) > os.clock() or (tonumber(state.raidCooldownUnixEnd) or 0) > 0 then
				state.raidCooldownEnd = 0
				state.raidCooldownUnixEnd = 0
				state.raidWaitWarped = false
				if persistClear ~= false then saveConfig() end
			end
		elseif (state.raidCooldownEnd or 0) <= os.clock() then
			state.raidCooldownEnd = os.clock() + liveSecs
			state.raidCooldownUnixEnd = os.time() + liveSecs
		end
	end
end

function state.checkRaidWaitFromReasons(reasons, curLob)
	local foundSecs = nil
	if type(curLob) == "table" and type(curLob.memberRaidReadyAt) == "table" then
		local okT, sNow = pcall(function() return workspace:GetServerTimeNow() end)
		local nowSec = (okT and type(sNow) == "number" and sNow > 0) and sNow or os.time()
		for _, readyAt in pairs(curLob.memberRaidReadyAt) do
			if type(readyAt) == "number" and readyAt > nowSec then
				local diff = math.ceil(readyAt - nowSec)
				if not foundSecs or diff > foundSecs then foundSecs = diff end
			end
		end
	end
	if not foundSecs and reasons then
		local prMod = safeRequire(Shared and Shared:FindFirstChild("PartyRules"))
		local list = (type(reasons) == "table" and (#reasons > 0 or reasons[1] ~= nil)) and reasons or { reasons }
		for _, r in ipairs(list) do
			local isWait = false
			if prMod and prMod.isRaidWaitReason and type(r) == "table" then
				local okW, resW = pcall(prMod.isRaidWaitReason, r)
				if okW and resW then isWait = true end
			end
			local timeTbl = type(r) == "table" and (type(r.args) == "table" and r.args or (type(r.params) == "table" and r.params)) or nil
			local timeStr = (timeTbl and tostring(timeTbl.time or "")) or ""
			local txt = type(r) == "string" and r or (type(r) == "table" and tostring(r.template or r.text or r.message or "")) or ""
			local low = txt:lower()
			if low:find("raid ready in") or low:find("refills in") or low:find("cooldown") or low:find("unlocks in") then isWait = true end
			if isWait then
				local src = (timeStr ~= "" and timeStr) or txt
				local h, m, s = src:match("(%d+):(%d+):(%d+)")
				if h and m and s then
					foundSecs = tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s)
				else
					local m2, s2 = src:match("(%d+):(%d+)")
					if m2 and s2 then
						foundSecs = tonumber(m2) * 60 + tonumber(s2)
					else
						local liveWait = state.getLiveRaidCooldownSecs and state.getLiveRaidCooldownSecs(state.raidTier) or nil
						if liveWait and liveWait > 0 then foundSecs = liveWait end
					end
				end
				if foundSecs and foundSecs > 0 then break end
			end
		end
	end
	if foundSecs and foundSecs > 0 then
		state.raidCooldownEnd = os.clock() + foundSecs
		state.raidCooldownUnixEnd = os.time() + foundSecs
		saveConfig()
		return true, foundSecs
	end
	return false
end

function state.warpToChampionCity(statusLabel, force)
	if state.eventHasPriority() then return false end
	if not force then
		if state.raidWaitWarped then return false end
		state.raidWaitWarped = true
	end
	if LocalPlayer:GetAttribute("OverworldWorldId") == "champion_city" then return false end
	local ok = ClientHubWarpService and ClientHubWarpService.Warp and pcall(ClientHubWarpService.Warp, "Summon")
	if not ok then
		local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
		local hw = net and net:FindFirstChild("HubWarp_Request")
		if hw and hw:IsA("RemoteFunction") then
			ok = pcall(function() hw:InvokeServer("Summon") end)
		end
		if not ok then
			local tr = net and net:FindFirstChild("Overworld_Travel")
			if tr and tr:IsA("RemoteFunction") then pcall(function() tr:InvokeServer("champion_city") end) end
		end
	end
	if statusLabel then statusLabel.Text = "  [Raid] Cooldown -> Champion City" end
	if state.restoreIdentity then state.restoreIdentity() end
	return true
end

function state.getActivePriorityTask(skipNoMatchRaid)
	for _, tid in ipairs(state.taskPriority or {}) do
		if tid == "autoRaid" then
			if state.autoRaid and (state.raidCooldownEnd or 0) <= os.clock() and not (skipNoMatchRaid and state.raidNoOfferedMatch and state.raidWaitFallbackFarm ~= false) then return "autoRaid" end
		elseif tid == "autoStage" then
			if state.autoStage or (state.fullAutoQuest and state.includeStageQuests) then return "autoStage" end
		elseif tid == "autoTower" then
			if state.autoTower then return "autoTower" end
		elseif tid == "autoDungeon" then
			if state.autoDungeon then return "autoDungeon" end
		elseif tid == "autoBoss" then
			if state.autoBoss and os.clock() >= (state.bossCooldownEnd or 0) then return "autoBoss" end
		elseif tid == "fullAutoQuest" then
			if state.fullAutoQuest then return "fullAutoQuest" end
		elseif tid == "autoFarm" then
			if state.autoFarm then return "autoFarm" end
		end
	end
	return nil
end

local function stepAutoRaidAndStage(statusLabel)
	local gm = workspace:GetAttribute("GamemodeId") or "overworld"
	if state.autoSkipCutscenes and (gm == "stage" or gm == "raid" or gm == "dungeon") then skipStageCutscenesStep() end
	if gm == "stage" then
		if not state.pendingPostRunReturn then state.pendingPostRunReturn = true saveConfig() end
	end
	if gm ~= "raid" and state._raidPrevTeamSlot then
		state.switchToTeamSlot(state._raidPrevTeamSlot)
		state._raidPrevTeamSlot = nil
	end
	local function resetDungeonRunState()
		state._dungeonVisitedAreas = nil
		state._dungeonAreaCenters = nil
		state._dungeonAreaTarget = nil
		state._dungeonAreaAt = 0
		state._dungeonAreaDist = math.huge
		state._dungeonGateOpened = false
		state._dungeonBlockedUnactivated = nil
		state._dungeonUnactTarget = nil
		state._dungeonPathGoal = nil
		state._dungeonPathWaypoints = nil
		state._dungeonPathIdx = nil
		state._dungeonPathAt = 0
		state._dungeonPathFailedAt = 0
		state._dungeonVoteHandledAt = nil
		state._dungeonChestSkipUntil = 0
		state._dungeonChestSwapFailCount = 0
	end
	if gm ~= "dungeon" then
		if state.stopDungeonMove then state.stopDungeonMove() end
		if state._dungeonPrevTeamSlot then
			state.switchToTeamSlot(state._dungeonPrevTeamSlot)
			state._dungeonPrevTeamSlot = nil
		end
		resetDungeonRunState()
	end
	if gm == "raid" and state.autoRaid then
		if (state.autoOpenChests or state.autoOpenChest) and (os.clock() - state.lastChestCheck) >= 1.5 then
			state.lastChestCheck = os.clock()
			local function openRaidChests()
				if state.raidPrioritizeGemChest and state.hasEligibleGemChest("All", state.openKeyChests) then
					return openEligibleChests("All", state.openKeyChests, statusLabel, true)
				end
				return openEligibleChests("All", state.openKeyChests, statusLabel)
			end
			if state.raidChestSwapTeam and state.hasEligibleChest("All", state.openKeyChests) then
				if workspace:GetAttribute("RunOver") ~= true then
					if statusLabel then pcall(function() statusLabel.Text = "  [Raid] Waiting for RunOver before Loot Team swap..." end) end
					for _ = 1, 18 do
						if workspace:GetAttribute("RunOver") == true or not state.running then break end
						task.wait(0.15)
					end
				end
				local targetSlot = tonumber(state.raidLootTeamSlot) or 2
				local prevSlot = state.getActiveTeamSlot()
				if workspace:GetAttribute("RunOver") == true and prevSlot and prevSlot ~= targetSlot then
					state._raidPrevTeamSlot = prevSlot
					if statusLabel then pcall(function() statusLabel.Text = "  [Raid] Switching to Loot Team #" .. tostring(targetSlot) .. "..." end) end
					state.switchToTeamSlot(targetSlot)
					for _ = 1, 12 do
						if state.getActiveTeamSlot() == targetSlot or not state.running then break end
						task.wait(0.15)
					end
					if state.restoreIdentity then state.restoreIdentity() end
				end
				openRaidChests()
				if state.openKeyChests then
					task.wait(0.35)
					if state.hasEligibleChest("All", true) then
						if state.raidPrioritizeGemChest and state.hasEligibleGemChest("All", true) then
							openEligibleChests("All", true, statusLabel, true)
						else
							openEligibleChests("All", true, statusLabel)
						end
					end
				end
				if state._raidPrevTeamSlot then
					task.wait(0.25)
					if statusLabel then pcall(function() statusLabel.Text = "  [Raid] Restoring Team #" .. tostring(state._raidPrevTeamSlot) .. "..." end) end
					state.switchToTeamSlot(state._raidPrevTeamSlot)
					for _ = 1, 10 do
						if state.getActiveTeamSlot() == state._raidPrevTeamSlot or not state.running then break end
						task.wait(0.15)
					end
					state._raidPrevTeamSlot = nil
					if state.restoreIdentity then state.restoreIdentity() end
				end
			else
				openRaidChests()
				if state.openKeyChests then
					task.wait(0.35)
					if state.hasEligibleChest("All", true) then
						if state.raidPrioritizeGemChest and state.hasEligibleGemChest("All", true) then
							openEligibleChests("All", true, statusLabel, true)
						else
							openEligibleChests("All", true, statusLabel)
						end
					end
				end
			end
		end
		local raidVote = (state.raidAutoNextTier or state.afterMatchVote == "next") and "next" or "retry"
		if handleRaidIntermission(statusLabel) then return end
		if handleMatchResultsVote(statusLabel, raidVote, 5) then return end
		state.raidCooldownEnd = 0
		state.raidCooldownUnixEnd = 0
		state.raidWaitWarped = false
		if state.raidAutoEngage then
			local nw = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("Defense_RequestNextWave")
			if nw and (os.clock() - state.lastRaidAction) >= 3 then state.lastRaidAction = os.clock() pcall(function() nw:FireServer() end) end
		local _, _, hrp = getCharacterParts()
			if hrp then
				local t = findNearestInstanceEnemy(hrp.Position, state.raidSafeWeepingBud == true)
				if t then
					if state.raidSafeWeepingBud and t.Name:lower():find("weeping_bud") then
						local tH = t:FindFirstChild("HumanoidRootPart") or t.PrimaryPart
						if tH then
							local dist = (hrp.Position - tH.Position).Magnitude
							if dist > 45 then
								local awayDir = (hrp.Position - tH.Position).Unit
								local safePos = tH.Position + awayDir * 30
								moveToCFrame(hrp, CFrame.lookAt(safePos, tH.Position), false)
							else
								cancelActiveTween()
							end
							engageEnemyModel(t, tH)
							if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
							if (os.clock() - (state.lastBudRetreatAt or 0)) >= 0.35 then
								state.lastBudRetreatAt = os.clock()
								retreatUnits()
							end
							if statusLabel then pcall(function() statusLabel.Text = string.format("  [Raid] Kiting Weeping Bud (%.1f)", dist) end) end
						end
					else
						engageWaveEnemy(t, statusLabel, "[Raid]")
					end
				end
			end
		end
		return
	end
	local function getSelectedTowerTeams()
		local list, normalized = {}, {}
		if type(state.towerTeamSlots) == "table" then
			for key, selected in pairs(state.towerTeamSlots) do
				local i = tonumber(key)
				if selected == true and i and i >= 1 and i <= 5 then normalized[i] = true end
			end
		end
		state.towerTeamSlots = normalized
		for i = 1, 5 do if normalized[i] then table.insert(list, i) end end
		if #list == 0 then
			local fallback = tonumber(state.towerTeamSlot) or 1
			if fallback < 1 or fallback > 5 then fallback = 1 end
			state.towerTeamSlots[fallback] = true
			table.insert(list, fallback)
		end
		return list
	end
	if gm ~= "tower" and state._towerPrevTeamSlot then
		local topNow = state.getActivePriorityTask and state.getActivePriorityTask()
		if not (state.autoTower and state.towerSwitchTeam and state.towerId == "elemental" and topNow == "autoTower") then
			state.switchToTeamSlot(state._towerPrevTeamSlot)
			state._towerPrevTeamSlot = nil
		end
	end
	if gm == "dungeon" and state.autoDungeon then
		local runOver = workspace:GetAttribute("RunOver") == true
		local hasEligChest = state.dungeonAutoChests and state.hasEligibleChest("All", state.openKeyChests)
		local chestCheckDue = (os.clock() - state.lastChestCheck) >= 1.5
		if state.dungeonAutoChests and (runOver or (hasEligChest and os.clock() >= (state._dungeonChestSkipUntil or 0)) or chestCheckDue) then
			local _, _, chestHrp = getCharacterParts()
			local liveEnemy = (not runOver) and chestHrp and findNearestInstanceEnemy(chestHrp.Position, false)
			if not liveEnemy then
				state.lastChestCheck = os.clock()
				if state.dungeonChestSwapTeam and hasEligChest then
					local targetSlot = tonumber(state.dungeonLootTeamSlot) or 2
					local prevSlot = state.getActiveTeamSlot()
					if not state._dungeonPrevTeamSlot and prevSlot and prevSlot ~= targetSlot then
						state._dungeonPrevTeamSlot = prevSlot
						if statusLabel then pcall(function() statusLabel.Text = "  [Dungeon] Switching to 2x Loot Team #" .. tostring(targetSlot) .. "..." end) end
						state.switchToTeamSlot(targetSlot)
						for _ = 1, 12 do
							if (state.getActiveTeamSlot(true) or state.getActiveTeamSlot()) == targetSlot or not state.running then break end
							task.wait(0.15)
						end
						if state.restoreIdentity then state.restoreIdentity() end
					end
					local activeSlot = state.getActiveTeamSlot(true) or state.getActiveTeamSlot()
					if activeSlot ~= targetSlot and (state._dungeonChestSwapFailCount or 0) < 2 then
						state._dungeonChestSwapFailCount = (state._dungeonChestSwapFailCount or 0) + 1
						return
					end
					state._dungeonChestSwapFailCount = 0
					local okOpen, openedCount = pcall(openEligibleChests, "All", state.openKeyChests, statusLabel)
					if okOpen and (openedCount or 0) == 0 and hasEligChest then
						state._dungeonChestSkipUntil = os.clock() + 8
					end
					if state._dungeonPrevTeamSlot then
						task.wait(0.25)
						if statusLabel then pcall(function() statusLabel.Text = "  [Dungeon] Restoring Team #" .. tostring(state._dungeonPrevTeamSlot) .. "..." end) end
						state.switchToTeamSlot(state._dungeonPrevTeamSlot)
						for _ = 1, 10 do
							if state.getActiveTeamSlot() == state._dungeonPrevTeamSlot or not state.running then break end
							task.wait(0.15)
						end
						state._dungeonPrevTeamSlot = nil
						if state.restoreIdentity then state.restoreIdentity() end
					end
				else
					local okOpen, openedCount = pcall(openEligibleChests, "All", state.openKeyChests, statusLabel)
					if okOpen and (openedCount or 0) == 0 and hasEligChest then
						state._dungeonChestSkipUntil = os.clock() + 8
					end
				end
			end
		end
		local hadMatchResults = (state.matchResultSeenAt or 0) > 0 or (state._dungeonVoteHandledAt or 0) > 0
		if handleMatchResultsVote(statusLabel, nil, 5) then
			if state.matchVoteCastAt and state.matchVoteCastAt > 0 and state._dungeonVoteHandledAt ~= state.matchVoteCastAt then
				state._dungeonVoteHandledAt = state.matchVoteCastAt
				if state.afterMatchVote == "lobby" then
					state.autoDungeon = false
				elseif state.autoExecuteOnTeleport then
					queueTeleportReload()
				end
				saveConfig()
			end
			return
		elseif hadMatchResults then
			resetDungeonRunState()
		end
		if state.dungeonAutoEngage then
			local _, _, hrp = getCharacterParts()
			if hrp then
				local t = findNearestInstanceEnemy(hrp.Position, false)
				if t then
					state._dungeonUnactTarget = nil
					engageWaveEnemy(t, statusLabel, "[Dungeon]")
				else
					local hasChests = state.dungeonAutoChests and os.clock() >= (state._dungeonChestSkipUntil or 0) and state.hasEligibleChest("All", state.openKeyChests)
					if hasChests then
						-- Wait for chest collection in the next chest check cycle before advancing.
						return
					end
					local unactM, unactD, unactPos = findUnactivatedDungeonEnemy(hrp.Position)
					if unactM and unactPos then
						if unactD <= 8 then
							if state.stopDungeonMove then state.stopDungeonMove() end
							local _, hum = getCharacterParts()
							if hum then hum:MoveTo(hrp.Position) end
							cancelActiveTween()
							engageEnemyModel(unactM, unactM:FindFirstChild("HumanoidRootPart") or unactM.PrimaryPart)
						else
							state.dungeonMoveTo(hrp, unactPos)
						end
						if statusLabel then pcall(function() statusLabel.Text = string.format("  [Dungeon] Approaching %s (%.1f)", tostring(unactM.Name), unactD) end) end
						return
					end
					local areaInfo = (not state._dungeonGateOpened) and nextDungeonArea(hrp.Position) or nil
					if areaInfo then
						if areaInfo.waiting then
							if state.stopDungeonMove then state.stopDungeonMove() end
							local _, hum = getCharacterParts()
							if hum then hum:MoveTo(hrp.Position) end
							cancelActiveTween()
							if statusLabel then pcall(function() statusLabel.Text = "  [Dungeon] Checking area: " .. tostring(areaInfo.area.Name) end) end
						else
							state.dungeonMoveTo(hrp, areaInfo.position)
							if statusLabel then pcall(function() statusLabel.Text = string.format("  [Dungeon] Moving to area: %s (%.1f)", tostring(areaInfo.area.Name), areaInfo.dist) end) end
						end
					else
						local function hasDoorBlockingPart(inst)
							if not inst then return false end
							local function isDoorLeaf(p)
								if not (p:IsA("BasePart") and p.CanCollide) then return false end
								local n = p.Name:lower()
								if n:find("porch") or n:find("floor") or n:find("carpet") or n:find("barrier") or n:find("wall") or n:find("stone") or n:find("shaft") or n:find("buttress") or n:find("underside") then
									return false
								end
								return n:find("leaf") or n:find("door") or n:find("gate") or n:find("seal") or n:find("block")
							end
							if isDoorLeaf(inst) then return true end
							for _, d in ipairs(inst:GetDescendants()) do
								if isDoorLeaf(d) then return true end
							end
							return false
						end
						local function isDungeonGateBlocked()
							local maps = workspace:FindFirstChild("Maps")
							local primary = maps and maps:FindFirstChild("primary")
							local passages = primary and primary:FindFirstChild("Passages")
							local bossSeal = passages and passages:FindFirstChild("BossSeal")
							if hasDoorBlockingPart(bossSeal) then return true end
							for _, g in ipairs(CollectionService:GetTagged("DungeonBossGate")) do
								if hasDoorBlockingPart(g) then return true end
							end
							return false
						end
						local pr, pPos = findDungeonGatePrompt()
						if state.dungeonAutoOpenGate and pr and pPos then
							local interactDist = math.clamp((pr.MaxActivationDistance or 10) - 1.5, 4, 10)
							local dist = (hrp.Position - pPos).Magnitude
							if dist > interactDist then
								state.dungeonMoveTo(hrp, pPos)
								if statusLabel then pcall(function() statusLabel.Text = string.format("  [Dungeon] Moving to Boss Gate (%.1f)", dist) end) end
							else
								if state.stopDungeonMove then state.stopDungeonMove() end
								local _, hum = getCharacterParts()
								if hum then hum:MoveTo(hrp.Position) end
								cancelActiveTween()
								if (os.clock() - (state.lastDungeonGateAt or 0)) >= 2.0 then
									state.lastDungeonGateAt = os.clock()
									triggerPrompt(pr)
									local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
									local og = net and net:FindFirstChild("Dungeon_OpenGate")
									if og then
										if og:IsA("RemoteEvent") then pcall(function() og:FireServer() end)
										elseif og:IsA("RemoteFunction") then pcall(function() og:InvokeServer() end) end
									end
									if not pr.Enabled and not isDungeonGateBlocked() then
										state._dungeonGateOpened = true
									end
								end
								if statusLabel then pcall(function() statusLabel.Text = "  [Dungeon] Opening Boss Gate..." end) end
							end
						else
							local gateBlocked = isDungeonGateBlocked()
							if gateBlocked then
								if state.stopDungeonMove then state.stopDungeonMove() end
								local _, hum = getCharacterParts()
								if hum then hum:MoveTo(hrp.Position) end
								cancelActiveTween()
								if statusLabel then pcall(function() statusLabel.Text = "  [Dungeon] Waiting for Boss Gate..." end) end
							else
								if not (pr and pr.Enabled) then
									state._dungeonGateOpened = true
								end
								local bossPos = findDungeonBossArena(hrp.Position.Y)
								if bossPos and (Vector3.new(bossPos.X - hrp.Position.X, 0, bossPos.Z - hrp.Position.Z).Magnitude > 18) then
									state.dungeonMoveTo(hrp, bossPos)
									if statusLabel then pcall(function() statusLabel.Text = "  [Dungeon] Entering Boss Room..." end) end
								else
									if state.stopDungeonMove then state.stopDungeonMove() end
									local _, hum = getCharacterParts()
									if hum then hum:MoveTo(hrp.Position) end
									cancelActiveTween()
									if statusLabel then pcall(function() statusLabel.Text = "  [Dungeon] Waiting for enemies/results..." end) end
								end
							end
						end
					end
				end
			end
		end
		return
	end
	if gm == "tower" and state.autoTower then
		if state.towerSwitchTeam and (state.towerId == "elemental" or workspace:GetAttribute("TowerId") == "elemental") then
			local teams = getSelectedTowerTeams()
			local idx = ((state.towerTeamIdx or 1) - 1) % #teams + 1
			local targetSlot = teams[idx]
			local curSlot = state.getActiveTeamSlot()
			if curSlot and curSlot ~= targetSlot then
				state._towerPrevTeamSlot = state._towerPrevTeamSlot or curSlot
				if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Switching to Elemental Team #" .. tostring(targetSlot) .. "..." end) end
				state.switchToTeamSlot(targetSlot)
				for _ = 1, 10 do
					if state.getActiveTeamSlot() == targetSlot or not state.running then break end
					task.wait(0.15)
				end
				if state.restoreIdentity then state.restoreIdentity() end
			end
		end
		if state.towerAutoClaim and state.dismissResourcesGetPopup(statusLabel) then return end
		if state.pendingTowerResult and state.towerAutoClaim and type(state.pendingTowerResult) == "table" and state.pendingTowerResult.runId then
			local tc = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("Tower_Claim")
			if tc then
				local rid = state.pendingTowerResult.runId
				state.pendingTowerResult = nil
				pcall(function() tc:InvokeServer(rid) end)
				if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Claimed floor rewards" end) end
				task.delay(0.6, function()
					if state.running and state.towerAutoClaim then state.dismissResourcesGetPopup(statusLabel) end
				end)
			end
			return
		end
		if state.towerAutoEngage then
			local _, _, hrp = getCharacterParts()
			if hrp then local t = findNearestInstanceEnemy(hrp.Position) if t then engageWaveEnemy(t, statusLabel, "[Tower]") end end
		end
		return
	end
	if gm == "stage" and (state.autoStage or (state.fullAutoQuest and state.includeStageQuests)) then
		local voteOverride = state.autoStage and nil or "lobby"
		if handleMatchResultsVote(statusLabel, voteOverride) then return end
		if state.stageAutoEngage or state.fullAutoQuest then
		local _, _, hrp = getCharacterParts()
			if hrp then local t = findNearestInstanceEnemy(hrp.Position) if t then engageWaveEnemy(t, statusLabel, "[Stage]") end end
		end
		return
	end
	if gm == "overworld" then
		if state.eventHasPriority() then return end
		if state.pendingPostRunReturn and state.autoReturnPostRun and state.returnServerMode ~= "lobby" then
			if returnToCustomServer(statusLabel) then return end
		end
		if (os.clock() - state.lastRaidAction) < 3.5 then return end
		state.lastRaidAction = os.clock()
		local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
		local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
		if state.syncRaidCooldown then state.syncRaidCooldown(true) end
		if state.autoRaid and state.raidWaitFallbackFarm and (state.raidCooldownEnd or 0) > os.clock() and not state.raidWaitWarped then
			state.warpToChampionCity(statusLabel)
		end
		if (state.raidCooldownEnd or 0) <= os.clock() then
			state.raidWaitWarped = false
		end
		local topTask = state.getActivePriorityTask()
		if topTask == "autoRaid" and state.autoRaid and state.raidAutoStart and net then
			if (state.raidCooldownEnd or 0) > os.clock() then
				if statusLabel and not state.autoFarm and not state.fullAutoQuest and not state.autoBoss then
					local rem = math.max(0, math.ceil(state.raidCooldownEnd - os.clock()))
					pcall(function() statusLabel.Text = string.format("  [Raid] Cooldown %d:%02d", math.floor(rem / 60), rem % 60) end)
				end
			else
				local candidates, isPriorityOffered = state.getOfferedRaidCandidates()
				if #candidates == 0 and isPriorityOffered then
					state.raidNoOfferedMatch = true
					if statusLabel and not state.autoFarm and not state.fullAutoQuest and not state.autoBoss then
						pcall(function() statusLabel.Text = "  [Raid] No enabled map offered today" end)
					end
					return
				end
				state.raidNoOfferedMatch = false
				recordPreRunServer()
				if #candidates == 0 then table.insert(candidates, "marines") end
				local chosenBase, hitWait, minWaitEnd = candidates[1], false, nil
				for _, bId in ipairs(candidates) do
					chosenBase = bId
					if ClientLobbyService and ClientLobbyService.SetChosenChallenge then
						pcall(ClientLobbyService.SetChosenChallenge, bId, state.raidTier)
					elseif net:FindFirstChild("Lobby_SetChosenChallenge") then
						pcall(function() net.Lobby_SetChosenChallenge:FireServer(bId, state.raidTier) end)
					end
					task.wait(0.25)
					if state.restoreIdentity then state.restoreIdentity() end
					local curLob = (Fu and Fu.peek and ClientLobbyService and ClientLobbyService.CurrentLobby) and Fu.peek(ClientLobbyService.CurrentLobby)
					local blk = curLob and curLob.memberBlockReasons
					local isWait = state.checkRaidWaitFromReasons and state.checkRaidWaitFromReasons(blk, curLob)
					if isWait then
						hitWait = true
						local cdEnd = state.raidCooldownEnd or 0
						if cdEnd > os.clock() and (not minWaitEnd or cdEnd < minWaitEnd) then minWaitEnd = cdEnd end
					else
						local hasBlk = false
						if type(blk) == "table" then
							for _, br in pairs(blk) do
								if (type(br) == "string" and br ~= "") or type(br) == "table" then hasBlk = true break end
							end
						end
						if not hasBlk then
							hitWait = false
							state.raidCooldownEnd = 0
							state.raidCooldownUnixEnd = 0
							break
						end
					end
				end
				if hitWait and minWaitEnd then state.raidCooldownEnd = minWaitEnd end
				if hitWait then
					if ClientLobbyService and ClientLobbyService.SetReady then callAsLocalScript(ClientLobbyService.SetReady, false) end
					if net:FindFirstChild("Lobby_Leave") then pcall(function() net.Lobby_Leave:FireServer() end) end
					if state.raidWaitFallbackFarm then state.warpToChampionCity(statusLabel) end
					if statusLabel then
						local rem = math.max(0, math.ceil((state.raidCooldownEnd or 0) - os.clock()))
						pcall(function() statusLabel.Text = string.format("  [Raid] CD (%d:%02d)%s", math.floor(rem / 60), rem % 60, state.raidWaitFallbackFarm and " -> Champion City" or " (Stay)") end)
					end
					return
				end
				if state.eventHasPriority() then return end
				if ClientLobbyService and ClientLobbyService.SetReady then callAsLocalScript(ClientLobbyService.SetReady, true)
				elseif net:FindFirstChild("Lobby_SetReady") then pcall(function() net.Lobby_SetReady:FireServer(true) end) end
				if statusLabel then pcall(function() statusLabel.Text = string.format("  [Raid] Queuing %s (T%d)", tostring(chosenBase), state.raidTier) end) end
			end
		elseif topTask == "autoStage" and (state.autoStage or (state.fullAutoQuest and state.includeStageQuests)) and (state.stageAutoStart or state.autoStage) and net then
			local mId = state.autoStage and state.stageMissionId or nil
			if not mId and QuestsConfig and QuestsConfig.getQuest then
				local snap = getDataSnapshot()
				for qId, prog in pairs((snap and snap.QuestProgress) or {}) do
					local okQ, qDef = pcall(QuestsConfig.getQuest, qId)
					local objs = okQ and type(qDef) == "table" and qDef.objectives
					if type(objs) == "table" then
						for idx, ob in ipairs(objs) do
							if ob.kind == "mission" and ob.missionId and ((prog.counts and prog.counts[idx]) or 0) < (ob.target or 1) then
								mId = ob.missionId
								break
							end
						end
					end
					if not mId and okQ and type(qDef) == "table" and QuestsConfig.missionOf then
						local okM, mo = pcall(QuestsConfig.missionOf, qDef)
						if okM and mo and ((prog.counts and prog.counts[1]) or 0) < 1 then mId = mo end
					end
					if mId then break end
				end
			end
			if mId then
				recordPreRunServer()
				if ClientLobbyService and ClientLobbyService.OpenMission then pcall(ClientLobbyService.OpenMission, mId) end
				if net:FindFirstChild("Lobby_SetChosenMission") then pcall(function() net.Lobby_SetChosenMission:FireServer(mId) end) end
				task.wait(0.25)
				if state.restoreIdentity then state.restoreIdentity() end
				if state.eventHasPriority() then return end
				if ClientLobbyService and ClientLobbyService.SetReady then callAsLocalScript(ClientLobbyService.SetReady, true)
				elseif net:FindFirstChild("Lobby_SetReady") then pcall(function() net.Lobby_SetReady:FireServer(true) end) end
				if statusLabel then pcall(function() statusLabel.Text = "  [Stage] Queuing " .. tostring(mId) end) end
			end
		elseif topTask == "autoTower" and state.autoTower and state.towerAutoStart and net then
			local ts = net:FindFirstChild("Tower_Start")
			if ts and (os.clock() - state.lastTowerAction) >= 4 then
				state.lastTowerAction = os.clock()
				state.pendingTowerResult = nil
				local teams, idx
				if state.towerSwitchTeam and state.towerId == "elemental" then
					teams = getSelectedTowerTeams()
					idx = ((state.towerTeamIdx or 1) - 1) % #teams + 1
					local targetSlot = teams[idx]
					local curSlot = state.getActiveTeamSlot()
					if curSlot and curSlot ~= targetSlot then
						state._towerPrevTeamSlot = state._towerPrevTeamSlot or curSlot
						if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Switching to Elemental Team #" .. tostring(targetSlot) .. "..." end) end
						state.switchToTeamSlot(targetSlot)
						for _ = 1, 10 do
							if state.getActiveTeamSlot() == targetSlot or not state.running then break end
							task.wait(0.15)
						end
						if state.restoreIdentity then state.restoreIdentity() end
					end
				end
				if state.eventHasPriority() then
					if state._towerPrevTeamSlot then
						state.switchToTeamSlot(state._towerPrevTeamSlot)
						state._towerPrevTeamSlot = nil
					end
					return
				end
				recordPreRunServer()
				if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Starting " .. tostring(state.towerId) end) end
				local okStart = pcall(function() ts:InvokeServer(state.towerId) end)
				if okStart and state.towerSwitchTeam and state.towerId == "elemental" and teams and #teams > 0 and idx then
					state.towerTeamIdx = (idx % #teams) + 1
				end
				if state.restoreIdentity then state.restoreIdentity() end
			end
		elseif topTask == "autoDungeon" and state.autoDungeon and state.dungeonAutoStart and net then
			if (os.clock() - (state.lastDungeonAction or 0)) >= 4 then
				if state.eventHasPriority() then return end
				state.lastDungeonAction = os.clock()
				recordPreRunServer()
				local curLob = (Fu and Fu.peek and ClientLobbyService and ClientLobbyService.CurrentLobby) and Fu.peek(ClientLobbyService.CurrentLobby)
				local chosenDungeon = (Fu and Fu.peek and ClientLobbyService and ClientLobbyService.ChosenDungeonActivity) and Fu.peek(ClientLobbyService.ChosenDungeonActivity)
				local inDungeonLobby = type(curLob) == "table" and (
					curLob.gamemodeId == "dungeon" or curLob.GamemodeId == "dungeon"
					or curLob.gamemode == "dungeon" or curLob.mode == "dungeon" or curLob.kind == "dungeon"
					or curLob.portalId == "dungeon" or curLob.dungeonId ~= nil
					or (curLob.portal ~= nil and (curLob.portal == "dungeon" or chosenDungeon ~= nil))
					or (type(curLob.gamemodeData) == "table" and (curLob.gamemodeData.dungeonId ~= nil or curLob.gamemodeData.dungeonRank ~= nil))
				)
				if curLob and not inDungeonLobby then
					if net:FindFirstChild("Lobby_Leave") then pcall(function() net.Lobby_Leave:FireServer() end) end
					task.wait(0.25)
					curLob = nil
				end
				if not curLob then
					if LocalPlayer:GetAttribute("OverworldWorldId") ~= "champion_city" and state.warpToChampionCity then
						state.warpToChampionCity(statusLabel, true)
						task.wait(0.8)
					end
					local prompt, altar
					for _, inst in ipairs(CollectionService:GetTagged("DungeonPrompt")) do
						local pr = inst:IsA("ProximityPrompt") and inst or inst:FindFirstChildWhichIsA("ProximityPrompt", true)
						if pr then prompt = pr altar = altar or inst break end
					end
					if not prompt then
						for _, inst in ipairs(CollectionService:GetTagged("DungeonAltar")) do
							altar = inst
							prompt = inst:IsA("ProximityPrompt") and inst or inst:FindFirstChildWhichIsA("ProximityPrompt", true)
							if prompt then break end
						end
					end
					if not prompt then
						local maps = workspace:FindFirstChild("Maps")
						local city = maps and maps:FindFirstChild("champion_city")
						altar = altar or (city and city:FindFirstChild("LobbyDungeonAltar"))
						prompt = altar and altar:FindFirstChildWhichIsA("ProximityPrompt", true)
					end
					local altarPos = (prompt and getPromptPosition(prompt)) or (altar and findInstancePosition(altar))
					local _, _, hrp = getCharacterParts()
					if hrp and altarPos and (hrp.Position - altarPos).Magnitude > 14 then
						if statusLabel then pcall(function() statusLabel.Text = "  [Dungeon] Moving to Dungeon Altar..." end) end
						moveToCFrame(hrp, CFrame.new(altarPos + Vector3.new(0, 2, 4)), true)
						task.wait(0.15)
					end
					local dRank = tostring(state.dungeonRank or "E")
					local dsSvc
					if Client then
						local m = Client:FindFirstChild("ClientDungeonSelectService", true)
						if m then dsSvc = safeRequire(m) end
					end
					if dsSvc and dsSvc.Open then callAsLocalScript(dsSvc.Open) end
					if prompt and prompt.Enabled then triggerPrompt(prompt) end
					task.wait(0.25)
					local dsGui = PlayerGui and PlayerGui:FindFirstChild("DungeonSelect")
					if dsGui and dsGui:IsA("ScreenGui") and dsGui.Enabled then
						local function fireBtn(btn)
							if not btn or not btn:IsA("GuiButton") then return false end
							local fired = false
							if getconnections then
								pcall(function()
									for _, conn in ipairs(getconnections(btn.Activated)) do conn:Fire() fired = true end
								end)
							end
							if not fired then fired = clickGuiButton(btn) end
							return fired
						end
						for _, d in ipairs(dsGui:GetDescendants()) do
							if d:IsA("TextLabel") and d.Visible and d.Name == "Letter" and d.Text == dRank then
								local rBtn = d:FindFirstAncestorWhichIsA("GuiButton")
								if rBtn and rBtn.Visible then fireBtn(rBtn) task.wait(0.15) break end
							end
						end
						local sd = dsGui:FindFirstChild("SelectDungeon", true)
						local sdBtn = sd and (sd:FindFirstChild("Button") or sd:FindFirstChildWhichIsA("GuiButton", true))
						if sdBtn and sdBtn.Visible then fireBtn(sdBtn) end
					end
					task.wait(0.45)
				end
				local dId, dRank = state.dungeonId or "castle", state.dungeonRank or "E"
				local liveLob = (Fu and Fu.peek and ClientLobbyService and ClientLobbyService.CurrentLobby) and Fu.peek(ClientLobbyService.CurrentLobby)
				local gd = type(liveLob) == "table" and liveLob.gamemodeData
				if not (type(gd) == "table" and gd.dungeonId == dId and gd.dungeonRank == dRank) then
					if ClientLobbyService and ClientLobbyService.SetChosenDungeon then
						callAsLocalScript(ClientLobbyService.SetChosenDungeon, dId, dRank)
					end
					if net:FindFirstChild("Lobby_SetChosenDungeon") then
						pcall(function() net.Lobby_SetChosenDungeon:FireServer(dId, dRank) end)
					end
					task.wait(0.25)
					liveLob = (Fu and Fu.peek and ClientLobbyService and ClientLobbyService.CurrentLobby) and Fu.peek(ClientLobbyService.CurrentLobby)
				end
				if state.restoreIdentity then state.restoreIdentity() end
				if state.eventHasPriority() then return end
				local psw = PlayerGui and PlayerGui:FindFirstChild("PartyStartWarning")
				local startingWarn = psw and psw:IsA("ScreenGui") and psw.Enabled
				local toggledReady = false
				if ClientLobbyService and ClientLobbyService.ToggleReady and type(liveLob) == "table" then
					if liveLob.state == "selecting" and not liveLob.ready_block_reason and not startingWarn and (os.clock() - (state._dungeonReadyAt or 0)) >= 10 then
						toggledReady = callAsLocalScript(ClientLobbyService.ToggleReady)
						if toggledReady then state._dungeonReadyAt = os.clock() end
						if state.restoreIdentity then state.restoreIdentity() end
						task.wait(0.2)
						liveLob = (Fu and Fu.peek and ClientLobbyService and ClientLobbyService.CurrentLobby) and Fu.peek(ClientLobbyService.CurrentLobby)
					end
				end
				local stillSelecting = type(liveLob) == "table" and liveLob.state == "selecting"
				if PlayerGui and not toggledReady and not startingWarn and (os.clock() - (state._dungeonReadyAt or 0)) >= 10 and (not (ClientLobbyService and ClientLobbyService.ToggleReady) or type(liveLob) ~= "table" or (stillSelecting and not liveLob.ready_block_reason)) then
					local function triggerGuiBtn(btn)
						if not btn or not btn:IsA("GuiButton") then return false end
						clickGuiButton(btn)
						if getconnections then
							pcall(function()
								for _, sig in ipairs({btn.Activated, btn.MouseButton1Click, btn.MouseButton1Down, btn.MouseButton1Up}) do
									for _, conn in ipairs(getconnections(sig)) do conn:Fire() end
								end
							end)
						end
						pcall(function()
							local vim = game:GetService("VirtualInputManager")
							local pos = btn.AbsolutePosition + (btn.AbsoluteSize * 0.5)
							vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
							task.wait(0.05)
							vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
						end)
						return true
					end
					for _, gui in ipairs(PlayerGui:GetChildren()) do
						if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= EXISTING_GUI_NAME and gui.Name ~= "ZckHub" and gui.Name ~= "DungeonSelect" then
							local clickedStart = false
							for _, d in ipairs(gui:GetDescendants()) do
								if (d:IsA("TextButton") or d:IsA("TextLabel")) and d.Visible then
									local txt = d.Text
									local low = type(txt) == "string" and txt:lower():gsub("<[^>]+>", ""):gsub("^%s+", ""):gsub("%s+$", "") or ""
									if low == "start" or low == "start dungeon" then
										local targetBtn = d:IsA("GuiButton") and d or d:FindFirstAncestorWhichIsA("GuiButton") or (d.Parent and d.Parent:FindFirstChildWhichIsA("GuiButton"))
										if targetBtn and targetBtn.Visible and triggerGuiBtn(targetBtn) then
											clickedStart = true
											break
										end
									end
								end
							end
							if clickedStart then break end
						end
					end
				end
				if statusLabel then pcall(function() statusLabel.Text = string.format("  [Dungeon] Starting %s (Rank %s)", tostring(dId), tostring(dRank)) end) end
			end
		end
	end
end

-- ============================================================================
-- ZCK HUB: MACOS TRANSLUCENT 9-TAB HORIZONTAL UI
-- ============================================================================
local THEME = {
	bg = Color3.fromRGB(18, 20, 27), sidebar = Color3.fromRGB(24, 27, 36), card = Color3.fromRGB(30, 34, 46),
	control = Color3.fromRGB(44, 49, 64), controlHover = Color3.fromRGB(56, 63, 82),
	border = Color3.fromRGB(255, 255, 255), accent = Color3.fromRGB(10, 132, 255), accentSoft = Color3.fromRGB(45, 156, 255),
	green = Color3.fromRGB(40, 200, 64), red = Color3.fromRGB(255, 95, 87), amber = Color3.fromRGB(254, 188, 46),
	purple = Color3.fromRGB(175, 122, 255), text = Color3.fromRGB(244, 246, 252), muted = Color3.fromRGB(152, 162, 182),
}

local uiRefs = {}
local statusBadge
local updateLiveLabels

do
local ui = {}
;(function()
local function addCorner(inst, r) Instance.new("UICorner", inst).CornerRadius = UDim.new(0, r or 8) return inst end
local function addStroke(inst, c, trans)
	local s = Instance.new("UIStroke", inst)
	s.Color = c or THEME.border
	s.Transparency = trans ~= nil and trans or 0.88
	s.Thickness = 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	return s
end
local function uiTween(inst, dur, props)
	local tw = TweenService:Create(inst, TweenInfo.new(dur or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function mkLbl(parent, pos, size, text, col, sz, wrap, font, alignX)
	local l = Instance.new("TextLabel")
	l.Position, l.Size, l.BackgroundTransparency = pos, size, 1
	l.Text, l.TextColor3 = text, col or THEME.text
	l.Font, l.TextSize = font or Enum.Font.Gotham, sz or 11
	l.TextWrapped = wrap == true
	l.TextXAlignment = alignX or Enum.TextXAlignment.Left
	l.TextYAlignment = wrap and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
	l.Parent = parent
	return l
end
ui.addCorner, ui.addStroke, ui.uiTween, ui.mkLbl = addCorner, addStroke, uiTween, mkLbl

local parentGui = PlayerGui
do
	local okH, hui = pcall(function() return gethui and gethui() end)
	if okH and hui then
		parentGui = hui
	else
		local okCG, cg = pcall(game.GetService, game, "CoreGui")
		if okCG and cg then parentGui = cg end
	end
end
local screenGui = Instance.new("ScreenGui")
screenGui.Name = EXISTING_GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not pcall(function() screenGui.Parent = parentGui end) or not screenGui.Parent then screenGui.Parent = PlayerGui end
state.needsElevatedUi = (screenGui.Parent ~= nil and not screenGui:IsDescendantOf(PlayerGui))
ui.screenGui = screenGui

local WINDOW_W, WINDOW_H = 664, 392
ui.WINDOW_W, ui.WINDOW_H = WINDOW_W, WINDOW_H
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Size, mainFrame.Position = UDim2.fromOffset(WINDOW_W, WINDOW_H), UDim2.fromScale(0.5, 0.5)
mainFrame.BackgroundColor3, mainFrame.BackgroundTransparency, mainFrame.BorderSizePixel, mainFrame.ClipsDescendants, mainFrame.Parent = THEME.bg, 0.16, 0, true, screenGui
addCorner(mainFrame, 14) addStroke(mainFrame, THEME.border, 0.84)
ui.mainFrame = mainFrame
local mainScale = Instance.new("UIScale", mainFrame)
ui.mainScale = mainScale
do
	local camVpConn = nil
	local function updateResponsiveScale()
		local manualScale = tonumber(state.uiScale) or 0
		if manualScale > 0 then
			mainScale.Scale = math.clamp(manualScale, 0.38, 1.35)
			return
		end
		local vp = screenGui.AbsoluteSize
		if not vp or vp.X <= 0 or vp.Y <= 0 then
			local cam = workspace.CurrentCamera
			vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
		end
		if vp.X > 0 and vp.Y > 0 then
			mainScale.Scale = math.clamp(math.min((vp.X - 20) / WINDOW_W, (vp.Y - 20) / WINDOW_H, 1), 0.38, 1.0)
		end
	end
	local function bindCameraViewport()
		if camVpConn then camVpConn:Disconnect() camVpConn = nil end
		local cam = workspace.CurrentCamera
		if cam then
			camVpConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
			table.insert(state.connections, camVpConn)
		end
	end
	state.updateUiScale = updateResponsiveScale
	updateResponsiveScale()
	table.insert(state.connections, screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateResponsiveScale))
	table.insert(state.connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		bindCameraViewport()
		updateResponsiveScale()
	end))
	bindCameraViewport()
end

-- Floating Mobile Toggle Pill (Touch & Mouse draggable)
local mobileToggleBtn = Instance.new("TextButton", screenGui)
mobileToggleBtn.Name = "ZckMobileToggle"
mobileToggleBtn.Size = UDim2.fromOffset(42, 42)
mobileToggleBtn.Position = UDim2.new(0, 14, 0, 72)
mobileToggleBtn.BackgroundColor3 = THEME.bg
mobileToggleBtn.BackgroundTransparency = 0.16
mobileToggleBtn.Text = "Z"
mobileToggleBtn.TextColor3 = THEME.accentSoft
mobileToggleBtn.Font = Enum.Font.GothamBold
mobileToggleBtn.TextSize = 16
mobileToggleBtn.AutoButtonColor = false
mobileToggleBtn.ZIndex = 90
addCorner(mobileToggleBtn, 12) addStroke(mobileToggleBtn, THEME.accentSoft, 0.45)
ui.mobileToggleBtn = mobileToggleBtn
do
	local grad = Instance.new("UIGradient", mainFrame)
	grad.Color = ColorSequence.new(Color3.fromRGB(32, 36, 48), Color3.fromRGB(14, 16, 22))
	grad.Rotation = 135
end

local header = Instance.new("Frame")
header.Size, header.BackgroundColor3, header.BackgroundTransparency, header.BorderSizePixel, header.Parent = UDim2.new(1, 0, 0, 40), Color3.fromRGB(255,255,255), 0.96, 0, mainFrame
ui.header = header
local headerDiv = Instance.new("Frame", header)
headerDiv.Position, headerDiv.Size, headerDiv.BackgroundColor3, headerDiv.BackgroundTransparency, headerDiv.BorderSizePixel = UDim2.new(0,0,1,-1), UDim2.new(1,0,0,1), THEME.border, 0.90, 0

local function mkTrafficDot(xPos, col, glyph)
	local d = Instance.new("TextButton")
	d.Size, d.Position, d.BackgroundColor3, d.Text, d.TextColor3 = UDim2.fromOffset(12, 12), UDim2.fromOffset(xPos, 14), col, "", Color3.fromRGB(30,18,18)
	d.Font, d.TextSize, d.AutoButtonColor, d.Parent = Enum.Font.GothamBold, 9, false, header
	addCorner(d, 99) addStroke(d, Color3.fromRGB(0,0,0), 0.78)
	d.MouseEnter:Connect(function() d.Text = glyph end)
	d.MouseLeave:Connect(function() d.Text = "" end)
	return d
end
ui.closeBtn = mkTrafficDot(14, THEME.red, "x")
ui.minBtn = mkTrafficDot(34, THEME.amber, "-")
ui.glassBtn = mkTrafficDot(54, THEME.green, "+")

mkLbl(header, UDim2.fromOffset(78, 0), UDim2.fromOffset(195, 40), "Zck Hub | ACX " .. SCRIPT_VERSION, THEME.text, 13, false, Enum.Font.GothamBold)

do
	local statusPill = Instance.new("Frame", header)
	statusPill.Position, statusPill.Size, statusPill.BackgroundColor3, statusPill.BackgroundTransparency, statusPill.BorderSizePixel = UDim2.fromOffset(278, 8), UDim2.new(1, -366, 0, 24), THEME.control, 0.34, 0
	addCorner(statusPill, 99) addStroke(statusPill, THEME.border, 0.88)
	local statusDot = Instance.new("Frame", statusPill)
	statusDot.Position, statusDot.Size, statusDot.BackgroundColor3, statusDot.BorderSizePixel = UDim2.fromOffset(9, 8), UDim2.fromOffset(8, 8), THEME.green, 0
	addCorner(statusDot, 99)
	statusBadge = mkLbl(statusPill, UDim2.fromOffset(20, 0), UDim2.new(1, -26, 1, 0), "  Idle", THEME.text, 11, false, Enum.Font.GothamSemibold)
end
state.statusBadge = statusBadge
statusBadge.TextTruncate = Enum.TextTruncate.AtEnd

function state.openItemsBag()
	local cus = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientUIService"))
	local uig = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientUIService") and ClientServices.ClientUIService:FindFirstChild("UIGlobals"))
	local fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	local inv = PlayerGui and PlayerGui:FindFirstChild("Inventory")
	if cus and cus.Navigate then
		local curWin = (fu and fu.peek and uig and uig.CurrentWindowId) and fu.peek(uig.CurrentWindowId) or nil
		if curWin == "Inventory" and cus.CloseWindow then
			pcall(cus.CloseWindow, "Inventory")
			if state.restoreIdentity then state.restoreIdentity() end
			statusBadge.Text = "  Items Bag: Closed"
		else
			pcall(cus.Navigate, { window = "Inventory" })
			task.delay(0.15, function()
				local inv2 = PlayerGui and PlayerGui:FindFirstChild("Inventory")
				if inv2 then
					for _, b in ipairs(inv2:GetDescendants()) do
						if b:IsA("GuiButton") and b.Visible then
							local lbl = b:FindFirstChildWhichIsA("TextLabel", true)
							local t = (b:IsA("TextButton") and b.Text ~= "" and b.Text) or (lbl and lbl.Text) or ""
							if t:lower():find("item") then clickGuiButton(b) break end
						end
					end
				end
			end)
			if state.restoreIdentity then state.restoreIdentity() end
			statusBadge.Text = "  Items Bag: Opened"
		end
	elseif inv and inv:IsA("ScreenGui") then
		inv.Enabled = not inv.Enabled
		statusBadge.Text = inv.Enabled and "  Items Bag: Opened" or "  Items Bag: Closed"
	end
end

do
	local bagBtn = Instance.new("TextButton", header)
	bagBtn.Position, bagBtn.Size, bagBtn.BackgroundColor3, bagBtn.BackgroundTransparency, bagBtn.BorderSizePixel = UDim2.new(1, -80, 0, 8), UDim2.fromOffset(68, 24), THEME.accent, 0.22, 0
	bagBtn.Text, bagBtn.TextColor3, bagBtn.Font, bagBtn.TextSize, bagBtn.AutoButtonColor = "Items", THEME.text, Enum.Font.GothamBold, 11, false
	addCorner(bagBtn, 99) addStroke(bagBtn, THEME.accentSoft, 0.45)
	bagBtn.MouseButton1Click:Connect(function() task.spawn(state.openItemsBag) end)
end

local contentRoot = Instance.new("Frame")
contentRoot.Position, contentRoot.Size, contentRoot.BackgroundTransparency, contentRoot.Parent = UDim2.fromOffset(0, 40), UDim2.new(1, 0, 1, -40), 1, mainFrame
ui.contentRoot = contentRoot

local sidebar = Instance.new("ScrollingFrame")
sidebar.Position, sidebar.Size, sidebar.BackgroundColor3, sidebar.BackgroundTransparency, sidebar.BorderSizePixel = UDim2.fromOffset(10, 8), UDim2.new(0, 106, 1, -18), THEME.sidebar, 0.28, 0
sidebar.ScrollBarThickness, sidebar.AutomaticCanvasSize, sidebar.CanvasSize, sidebar.Parent = 2, Enum.AutomaticSize.Y, UDim2.fromOffset(0,0), contentRoot
addCorner(sidebar, 10) addStroke(sidebar, THEME.border, 0.88)
ui.sidebar = sidebar
do
	local sbLayout = Instance.new("UIListLayout", sidebar) sbLayout.Padding = UDim.new(0, 4) sbLayout.SortOrder = Enum.SortOrder.LayoutOrder
	local sbPad = Instance.new("UIPadding", sidebar) sbPad.PaddingTop, sbPad.PaddingBottom, sbPad.PaddingLeft, sbPad.PaddingRight = UDim.new(0,7), UDim.new(0,7), UDim.new(0,7), UDim.new(0,7)
end

local pageHolder = Instance.new("Frame")
pageHolder.Position, pageHolder.Size, pageHolder.BackgroundTransparency, pageHolder.Parent = UDim2.fromOffset(126, 8), UDim2.new(1, -136, 1, -18), 1, contentRoot
ui.pageHolder = pageHolder

local activePopup = nil
local function closeActiveDropdown() if activePopup then activePopup:Destroy() activePopup = nil end end
ui.closeActiveDropdown = closeActiveDropdown

local function createCard(parent, pos, size, scrollable)
	local c = Instance.new(scrollable and "ScrollingFrame" or "Frame")
	c.Position, c.Size, c.BackgroundColor3, c.BackgroundTransparency, c.BorderSizePixel, c.Parent = pos, size, THEME.card, 0.30, 0, parent
	if scrollable then c.ScrollBarThickness = 3 c.AutomaticCanvasSize = Enum.AutomaticSize.Y c.CanvasSize = UDim2.fromOffset(0,0) end
	addCorner(c, 10) addStroke(c, THEME.border, 0.88)
	return c
end

local function createToggleRow(parent, labelText, pos, size, initialVal, accentColor, onChange)
	local val = initialVal
	local btn = Instance.new("TextButton")
	btn.Position, btn.Size, btn.BackgroundColor3, btn.BackgroundTransparency, btn.Text, btn.AutoButtonColor, btn.Parent = pos, size, THEME.control, 0.24, "", false, parent
	addCorner(btn, 7) addStroke(btn, THEME.border, 0.91)
	local lbl = mkLbl(btn, UDim2.fromOffset(10, 0), UDim2.new(1, -48, 1, 0), labelText, THEME.text, 11, false, Enum.Font.GothamSemibold)
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	local pill = Instance.new("Frame")
	pill.Size, pill.Position, pill.BorderSizePixel, pill.Parent = UDim2.fromOffset(36, 18), UDim2.new(1, -44, 0.5, -9), 0, btn
	addCorner(pill, 99)
	local knob = Instance.new("Frame")
	knob.Size, knob.BackgroundColor3, knob.BorderSizePixel, knob.Parent = UDim2.fromOffset(14, 14), Color3.fromRGB(250,252,255), 0, pill
	addCorner(knob, 99)
	local function ref(anim)
		local tc = val and (accentColor or THEME.green) or Color3.fromRGB(70, 76, 94)
		local kp = val and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
		if anim then uiTween(pill, 0.14, { BackgroundColor3 = tc }) uiTween(knob, 0.14, { Position = kp })
		else pill.BackgroundColor3 = tc knob.Position = kp end
	end
	ref(false)
	btn.MouseEnter:Connect(function() uiTween(btn, 0.12, { BackgroundColor3 = THEME.controlHover }) end)
	btn.MouseLeave:Connect(function() uiTween(btn, 0.12, { BackgroundColor3 = THEME.control }) end)
	btn.MouseButton1Click:Connect(function() val = not val ref(true) onChange(val) if state.autoExecuteOnTeleport then saveConfig() end end)
	return { button = btn, setValue = function(v) val = v ref(true) end }
end

local function createPrimaryButton(parent, text, pos, size, color, onClick)
	local btn = Instance.new("TextButton")
	btn.Position, btn.Size, btn.BackgroundColor3, btn.BackgroundTransparency, btn.Text, btn.TextColor3 = pos, size, color or THEME.accent, 0.14, text, Color3.fromRGB(255,255,255)
	btn.Font, btn.TextSize, btn.AutoButtonColor, btn.Parent = Enum.Font.GothamBold, 11, false, parent
	addCorner(btn, 7) addStroke(btn, THEME.border, 0.82)
	btn.MouseEnter:Connect(function() uiTween(btn, 0.12, { BackgroundTransparency = 0.04 }) end)
	btn.MouseLeave:Connect(function() uiTween(btn, 0.12, { BackgroundTransparency = 0.14 }) end)
	if onClick then btn.MouseButton1Click:Connect(onClick) end
	return btn
end

local function createStateButton(parent, prefix, pos, size, stateKey, onAfter)
	local b
	b = createPrimaryButton(parent, prefix .. ": " .. (state[stateKey] and "ON" or "OFF"), pos, size, state[stateKey] and THEME.green or THEME.red, function()
		state[stateKey] = not state[stateKey]
		b.Text = prefix .. ": " .. (state[stateKey] and "ON" or "OFF")
		b.BackgroundColor3 = state[stateKey] and THEME.green or THEME.red
		if onAfter then onAfter(state[stateKey]) end
		if state.autoExecuteOnTeleport then saveConfig() end
	end)
	return b
end

local function createDropdown(opts)
	local hb = Instance.new("TextButton")
	hb.Position, hb.Size, hb.BackgroundColor3, hb.BackgroundTransparency, hb.Text, hb.AutoButtonColor, hb.Parent = opts.pos, opts.size, THEME.control, 0.24, "", false, opts.parent
	addCorner(hb, 7) addStroke(hb, THEME.border, 0.90)
	mkLbl(hb, UDim2.fromOffset(10, 0), UDim2.new(0.40, 0, 1, 0), opts.title, THEME.muted, 11, false, Enum.Font.GothamSemibold)
	local valLbl = mkLbl(hb, UDim2.new(0.40, 0, 0, 0), UDim2.new(0.60, -24, 1, 0), opts.getDisplayText(), THEME.text, 11, false, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	valLbl.TextTruncate = Enum.TextTruncate.AtEnd
	mkLbl(hb, UDim2.new(1, -20, 0, 0), UDim2.fromOffset(16, opts.size.Y.Offset), "v", THEME.muted, 11, false, Enum.Font.GothamBold)

	local function isSel(v)
		if opts.isSelected then return opts.isSelected(v) end
		if opts.setTable then return opts.setTable[v] == true end
		if opts.stateKey then return state[opts.stateKey] == v end
		return false
	end
	local function doToggle(v, item)
		if opts.onToggle then opts.onToggle(v, item)
		elseif opts.setTable then opts.setTable[v] = not (opts.setTable[v] == true) or nil
		elseif opts.stateKey then state[opts.stateKey] = v end
	end
	local function updateText() valLbl.Text = opts.getDisplayText() end

	hb.MouseEnter:Connect(function() uiTween(hb, 0.12, { BackgroundColor3 = THEME.controlHover }) end)
	hb.MouseLeave:Connect(function() uiTween(hb, 0.12, { BackgroundColor3 = THEME.control }) end)
	hb.MouseButton1Click:Connect(function()
		local owner = tostring(opts.title) .. "_" .. math.floor(hb.AbsolutePosition.X) .. "_" .. math.floor(hb.AbsolutePosition.Y)
		if activePopup and activePopup:GetAttribute("Owner") == owner then closeActiveDropdown() return end
		closeActiveDropdown()
		local items, ap, as = opts.getItems(), hb.AbsolutePosition, hb.AbsoluteSize
		local rowH, tbH = 24, opts.multi and 28 or 0
		local listH = math.min(165, math.max(rowH, #items * (rowH + 3) + 6))
		local popupH = tbH + listH + 4
		local popup = Instance.new("Frame")
		popup:SetAttribute("Owner", owner)
		local popW = math.max(as.X / math.max(mainScale.Scale, 0.38), 220)
		popup.Size = UDim2.fromOffset(popW, popupH)
		local pScale = Instance.new("UIScale", popup)
		pScale.Scale = mainScale.Scale
		local viewW = (screenGui.AbsoluteSize and screenGui.AbsoluteSize.X > 0) and screenGui.AbsoluteSize.X or 1280
		local viewH = (screenGui.AbsoluteSize and screenGui.AbsoluteSize.Y > 0) and screenGui.AbsoluteSize.Y or (mainFrame.AbsolutePosition.Y + WINDOW_H + 180)
		popup.Position = UDim2.fromOffset(
			math.clamp(ap.X, 8, math.max(8, viewW - popW * mainScale.Scale - 8)),
			math.clamp(ap.Y + as.Y + 4, 8, math.max(8, viewH - popupH * mainScale.Scale - 8))
		)
		popup.BackgroundColor3, popup.BackgroundTransparency, popup.BorderSizePixel, popup.ZIndex, popup.Parent = Color3.fromRGB(22,25,35), 0.08, 0, 50, screenGui
		addCorner(popup, 9) addStroke(popup, THEME.accentSoft, 0.55)
		activePopup = popup

		local scrollTop, renderItems = 2, nil
		if opts.multi then
			local bar = Instance.new("Frame") bar.Position, bar.Size, bar.BackgroundTransparency, bar.ZIndex, bar.Parent = UDim2.fromOffset(4,4), UDim2.new(1,-8,0,22), 1, 51, popup
			local function mBtn(t, xs, ws, bg, cb)
				local b = Instance.new("TextButton")
				b.Position, b.Size, b.BackgroundColor3, b.BackgroundTransparency, b.Text, b.TextColor3, b.Font, b.TextSize, b.ZIndex, b.Parent = UDim2.new(xs,0,0,0), UDim2.new(ws,-2,1,0), bg, 0.20, t, THEME.text, Enum.Font.GothamSemibold, 10, 52, bar
				addCorner(b, 5) b.MouseButton1Click:Connect(cb)
			end
			mBtn("Refresh", 0, 0.34, THEME.accent, function() items = opts.getItems() renderItems() end)
			mBtn("Select All", 0.34, 0.34, THEME.control, function()
				if opts.onSelectAll then opts.onSelectAll(items) elseif opts.setTable then for _, it in ipairs(items) do opts.setTable[it.value] = true end end
				updateText() renderItems() if state.autoExecuteOnTeleport then saveConfig() end
			end)
			mBtn("Clear", 0.68, 0.32, THEME.control, function()
				if opts.onClear then opts.onClear() elseif opts.setTable then table.clear(opts.setTable) end
				updateText() renderItems() if state.autoExecuteOnTeleport then saveConfig() end
			end)
			scrollTop = 30
		end
		local sc = Instance.new("ScrollingFrame")
		sc.Position, sc.Size, sc.BackgroundTransparency, sc.BorderSizePixel, sc.ScrollBarThickness, sc.ZIndex, sc.Parent = UDim2.fromOffset(4, scrollTop), UDim2.new(1,-8,1,-scrollTop-4), 1, 0, 3, 51, popup
		local lay = Instance.new("UIListLayout", sc) lay.Padding, lay.SortOrder = UDim.new(0, 3), Enum.SortOrder.LayoutOrder
		renderItems = function()
			for _, c in ipairs(sc:GetChildren()) do if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end end
			if #items == 0 then
				local el = mkLbl(sc, UDim2.new(), UDim2.new(1,-4,0,24), "No items found", THEME.muted, 11) el.ZIndex = 52
			else
				for i, item in ipairs(items) do
					local s = isSel(item.value)
					local ib = Instance.new("TextButton")
					ib.Size, ib.LayoutOrder, ib.BackgroundColor3, ib.BackgroundTransparency = UDim2.new(1,-6,0,rowH), i, s and THEME.accent or THEME.control, s and 0.24 or 0.36
					ib.Text = opts.multi and string.format(" %s %s", s and "[x]" or "[ ]", item.label) or ("  " .. item.label)
					ib.TextColor3, ib.Font, ib.TextSize, ib.TextTruncate, ib.TextXAlignment, ib.ZIndex, ib.Parent = THEME.text, s and Enum.Font.GothamBold or Enum.Font.Gotham, 11, Enum.TextTruncate.AtEnd, Enum.TextXAlignment.Left, 52, sc
					addCorner(ib, 6)
					ib.MouseButton1Click:Connect(function()
						doToggle(item.value, item) updateText()
						if state.autoExecuteOnTeleport then saveConfig() end
						if opts.multi then renderItems() else closeActiveDropdown() end
					end)
				end
			end
			sc.CanvasSize = UDim2.fromOffset(0, lay.AbsoluteContentSize.Y + 4)
		end
		renderItems()
	end)
	return { refresh = updateText }
end

local pages, tabButtons, tabStrokes = {}, {}, {}
local function createTab(name, order)
	local p = Instance.new("Frame") p.Size, p.BackgroundTransparency, p.Visible, p.Parent = UDim2.new(1,0,1,0), 1, (name == state.activeTab), pageHolder pages[name] = p
	local active = (name == state.activeTab)
	local b = Instance.new("TextButton")
	b.Size, b.LayoutOrder, b.BackgroundColor3, b.BackgroundTransparency, b.Text, b.TextColor3, b.Font, b.TextSize, b.AutoButtonColor, b.Parent =
		UDim2.new(1,0,0,30), order, active and THEME.accent or THEME.control, active and 0.18 or 0.58, name, active and THEME.text or THEME.muted, active and Enum.Font.GothamBold or Enum.Font.GothamSemibold, 11, false, sidebar
	addCorner(b, 7)
	tabStrokes[name] = addStroke(b, active and THEME.accentSoft or THEME.border, active and 0.55 or 1)
	tabButtons[name] = b
	b.MouseButton1Click:Connect(function()
		closeActiveDropdown() state.activeTab = name
		for tn, pg in pairs(pages) do pg.Visible = (tn == name) end
		for tn, bt in pairs(tabButtons) do
			local sel = (tn == name)
			uiTween(bt, 0.14, { BackgroundColor3 = sel and THEME.accent or THEME.control, BackgroundTransparency = sel and 0.18 or 0.58 })
			bt.TextColor3 = sel and THEME.text or THEME.muted
			bt.Font = sel and Enum.Font.GothamBold or Enum.Font.GothamSemibold
			if tabStrokes[tn] then tabStrokes[tn].Color = sel and THEME.accentSoft or THEME.border tabStrokes[tn].Transparency = sel and 0.55 or 1 end
		end
	end)
	return p
end

createTab("Farm",1) createTab("Quests",2) createTab("World",3) createTab("Rewards",4)
createTab("Summon",5) createTab("Units",6) createTab("Raids",7)
createTab("Event",8) createTab("Config",9)
if state.activeTab == "Defense" then state.activeTab = "Raids" state.raidsSubTab = "Defense" end

local function makeSubTabBtn(parent, holder, btnMap, viewMap, key, label, idx, total, activeK, cb)
	local v = Instance.new("Frame") v.Position, v.Size, v.BackgroundTransparency, v.Visible, v.Parent = UDim2.fromOffset(0,32), UDim2.new(1,0,1,-32), 1, (key==activeK), holder viewMap[key] = v
	local w = 1 / total
	local sel = (key == activeK)
	local b = Instance.new("TextButton")
	b.Position, b.Size, b.BackgroundColor3, b.BackgroundTransparency, b.Text, b.TextColor3, b.Font, b.TextSize, b.AutoButtonColor, b.Parent =
		UDim2.new((idx-1)*w, idx>1 and 2 or 0, 0, 0), UDim2.new(w, (idx>1 and idx<total) and -4 or -2, 1, 0), sel and THEME.accent or THEME.card, sel and 0.18 or 0.36, label, sel and THEME.text or THEME.muted, Enum.Font.GothamBold, 11, false, parent
	addCorner(b, 7) addStroke(b, THEME.border, 0.89) btnMap[key] = b
	b.MouseButton1Click:Connect(function()
		closeActiveDropdown()
		for k, vw in pairs(viewMap) do vw.Visible = (k == key) end
		for k, bt in pairs(btnMap) do
			local on = (k == key)
			uiTween(bt, 0.14, { BackgroundColor3 = on and THEME.accent or THEME.card, BackgroundTransparency = on and 0.18 or 0.36 })
			bt.TextColor3 = on and THEME.text or THEME.muted
		end
		if cb then cb(key) end
	end)
	return v
end
ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown = createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown
ui.pages, ui.tabButtons, ui.tabStrokes, ui.createTab, ui.makeSubTabBtn = pages, tabButtons, tabStrokes, createTab, makeSubTabBtn
end)()

-- 1. FARM PAGE
;(function()
	local pages = ui.pages
	local createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown = ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown
	local mkLbl, addCorner, addStroke, makeSubTabBtn = ui.mkLbl, ui.addCorner, ui.addStroke, ui.makeSubTabBtn
	local farmSubBar = Instance.new("Frame", pages.Farm) farmSubBar.Size, farmSubBar.BackgroundTransparency = UDim2.new(1,0,0,28), 1
	local farmSubViews, farmSubBtns = {}, {}
	if state.farmSubTab ~= "Combat" and state.farmSubTab ~= "Boss" then state.farmSubTab = "Combat" end
	local fCombV = makeSubTabBtn(farmSubBar, pages.Farm, farmSubBtns, farmSubViews, "Combat", "Mob Farm & Abilities", 1, 2, state.farmSubTab, function(k) state.farmSubTab = k end)
	local fBossV = makeSubTabBtn(farmSubBar, pages.Farm, farmSubBtns, farmSubViews, "Boss", "Boss & Safe Chests", 2, 2, state.farmSubTab, function(k) state.farmSubTab = k end)

	local farmL, farmR = createCard(fCombV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true), createCard(fCombV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
	createStateButton(farmL, "Auto Farm", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoFarm", function(on) if not on then cancelActiveTween() state.currentTarget=nil state.clickedTarget=nil retreatUnits() statusBadge.Text="  Idle" end end)
	uiRefs.enemyDropdown = createDropdown({
		parent = farmL, title = "Enemies", pos = UDim2.fromOffset(8,46), size = UDim2.new(1,-16,0,28),
		multi = true, getItems = scanEnemyChoices,
		isSelected = function(name) return state.farmEnemies()[name] == true end,
		onToggle = function(name)
			local selected = state.farmEnemies()
			selected[name] = not selected[name] or nil
		end,
		onSelectAll = function(items)
			local selected = state.farmEnemies()
			if selected == state.desertEnemies then
				-- An unrestricted filter includes enemies that stream in later.
				table.clear(selected)
			else
				for _, item in ipairs(items) do selected[item.value] = true end
			end
		end,
		onClear = function() table.clear(state.farmEnemies()) end,
		getDisplayText = function()
			local count = 0
			for _ in pairs(state.farmEnemies()) do count += 1 end
			return count == 0 and "All enemies" or (count .. " selected")
		end,
	})
	uiRefs.farmWorldDropdown = createDropdown({
		parent = farmL, title = "World", pos = UDim2.fromOffset(8,80), size = UDim2.new(1,-16,0,28),
		stateKey = "farmWorld", getItems = getWorldChoices,
		onToggle = function(world)
			if state.farmWorld == world then return end
			state.farmWorld = world
			if state.autoFarm and (workspace:GetAttribute("GamemodeId") or "overworld") == "overworld" and not state.eventBusy then
				state.currentTarget, state.clickedTarget = nil, nil
				cancelActiveTween()
			end
			uiRefs.enemyDropdown.refresh()
		end,
		getDisplayText = function()
			local world = resolveWorldName(state.farmWorld)
			local label = state.isDesertWorld(world) and "Desert Race" or world
			return state.farmWorld == "Current" and ("Current (" .. label .. ")") or label
		end,
	})
	createDropdown({ parent=farmL, title="Nearest", pos=UDim2.fromOffset(8,114), size=UDim2.new(1,-16,0,28), multi=false, stateKey="maxRange", getItems=function() return CHOICES.RANGE end, getDisplayText=function() return state.maxRange>0 and ("<= "..state.maxRange) or "Unlimited" end })
	createDropdown({ parent=farmL, title="Move", pos=UDim2.fromOffset(8,148), size=UDim2.new(1,-16,0,28), multi=false, stateKey="moveMode", getItems=function() return CHOICES.MOVE end, getDisplayText=function() return state.moveMode=="Instant" and "Instant TP" or "Tween" end })
	createDropdown({ parent=farmL, title="Speed", pos=UDim2.fromOffset(8,182), size=UDim2.new(1,-16,0,28), multi=false, stateKey="tweenSpeed", getItems=function() return CHOICES.SPEED end, getDisplayText=function() return state.tweenSpeed.." /s" end })
	uiRefs.questPreviewLbl = mkLbl(farmL, UDim2.fromOffset(10,216), UDim2.new(1,-20,0,44), "Quest: (none detected)", Color3.fromRGB(147,197,253), 11, true)

	createToggleRow(farmR, "Left-Click Attack", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.autoClick, THEME.green, function(v) state.autoClick=v end)
	createToggleRow(farmR, "Quest Priority Mode", UDim2.fromOffset(8,44), UDim2.new(1,-16,0,30), state.questPriority, THEME.amber, function(v) state.questPriority=v end)
	createToggleRow(farmR, "Auto World Travel", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), state.autoWorldTravel, THEME.green, function(v) state.autoWorldTravel=v end)
	createToggleRow(farmR, "Retreat on Stop", UDim2.fromOffset(8,116), UDim2.new(1,-16,0,30), state.autoRetreatOnStop, THEME.green, function(v) state.autoRetreatOnStop=v end)
	createToggleRow(farmR, "Pior Spirit User", UDim2.fromOffset(8,152), UDim2.new(1,-16,0,30), state.prioritizeOverworldBoss, THEME.amber, function(v) state.prioritizeOverworldBoss=v end)
	createToggleRow(farmR, "Prior Highest-Gem Camps", UDim2.fromOffset(8,188), UDim2.new(1,-16,0,30), state.prioritizeGemCamps, THEME.green, function(v) state.prioritizeGemCamps=v end)
	createToggleRow(farmR, "Server Hop (Spirit User)", UDim2.fromOffset(8,224), UDim2.new(1,-16,0,30), state.hopForMiniBoss, THEME.purple, function(v) state.hopForMiniBoss=v end)

	local bL, bR = createCard(fBossV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(fBossV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	createStateButton(bL, "Auto Overworld Boss", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoBoss", function(on) if not on then cancelActiveTween() retreatUnits() statusBadge.Text="  Idle" end end)
	uiRefs.bossWorldDropdown = createDropdown({ parent=bL, title="Boss World", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="bossWorld", getItems=getWorldChoices, getDisplayText=function() return state.bossWorld=="Current" and ("Current ("..resolveWorldName("Current")..")") or state.bossWorld end })
	createPrimaryButton(bL, "Run Boss Cycle Now", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), THEME.accent, function() task.spawn(runOverworldBossCycle, statusBadge) end)
	local bCd = mkLbl(bL, UDim2.fromOffset(8,118), UDim2.new(1,-16,0,32), "  Cooldown: Ready!", Color3.fromRGB(115,225,145), 11, false, Enum.Font.GothamBold)
	bCd.BackgroundTransparency, bCd.BackgroundColor3 = 0.36, THEME.control addCorner(bCd, 7) addStroke(bCd, THEME.border, 0.90)
	uiRefs.bossCooldownLabel = bCd

	createToggleRow(bR, "Auto Repair Gate", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.autoRepairGate, THEME.green, function(v) state.autoRepairGate=v end)
	createToggleRow(bR, "Auto Challenge Boss", UDim2.fromOffset(8,44), UDim2.new(1,-16,0,30), state.autoChallengeBoss, THEME.green, function(v) state.autoChallengeBoss=v end)
	createToggleRow(bR, "Auto Open Boss Chest", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), state.autoOpenChest, THEME.green, function(v) state.autoOpenChest=v end)
	createToggleRow(bR, "Auto Open Chests (Anti-Robux)", UDim2.fromOffset(8,118), UDim2.new(1,-16,0,30), state.autoOpenChests, THEME.green, function(v) state.autoOpenChests=v end)
	createToggleRow(bR, "Optional Key Chests (Safe)", UDim2.fromOffset(8,154), UDim2.new(1,-16,0,30), state.openKeyChests, THEME.amber, function(v) state.openKeyChests=v end)
	createPrimaryButton(bR, "Open Eligible Chests Now", UDim2.fromOffset(8,192), UDim2.new(1,-16,0,30), THEME.accent, function() task.spawn(function() local n=openEligibleChests(resolveWorldName(state.farmWorld), state.openKeyChests, statusBadge) if n==0 then statusBadge.Text="  Chests: None ready (Robux guarded)" end end) end)
end)()

-- 2. QUESTS PAGE
;(function()
	local pages = ui.pages
	local createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown = ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown
	local mkLbl, addCorner, addStroke, makeSubTabBtn = ui.mkLbl, ui.addCorner, ui.addStroke, ui.makeSubTabBtn
	local qL, qR = createCard(pages.Quests, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true), createCard(pages.Quests, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
	createStateButton(qL, "Full Auto Quest", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "fullAutoQuest", function(on) if not on then cancelActiveTween() state.currentTarget=nil state.clickedTarget=nil retreatUnits() statusBadge.Text="  Idle" end end)
	uiRefs.questMapDropdown = createDropdown({ parent=qL, title="Quest Map", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="questMap", getItems=getWorldChoices, getDisplayText=function() return state.questMap=="Current" and ("Current ("..resolveWorldName("Current")..")") or state.questMap end })
	uiRefs.questlineDropdown = createDropdown({ parent=qL, title="Questlines", pos=UDim2.fromOffset(8,80), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.selectedQuestlines, getItems=scanQuestlineChoices, getDisplayText=function() local c=0 for _ in pairs(state.selectedQuestlines) do c=c+1 end return c==0 and "All in Map" or (c.." selected") end })
	createPrimaryButton(qL, "Get / Turn-In Quests Now", UDim2.fromOffset(8,114), UDim2.new(1,-16,0,30), THEME.accent, function() task.spawn(runAutoGetQuests, statusBadge) end)
	createToggleRow(qL, "Auto Claim Finished Quests", UDim2.fromOffset(8,150), UDim2.new(1,-16,0,30), state.autoClaimFinishedQuests, THEME.green, function(v) state.autoClaimFinishedQuests=v end)
	local selQuestItem = nil
	createDropdown({ parent=qL, title="Quest Item", pos=UDim2.fromOffset(8,186), size=UDim2.new(1,-16,0,28), multi=false, getItems=scanQuestItemChoices, isSelected=function(v) return selQuestItem and selQuestItem.value==v end, onToggle=function(v,it) selQuestItem=it end, getDisplayText=function() return selQuestItem and selQuestItem.label or "Pick Quest Item" end })
	createPrimaryButton(qL, "TP to Selected Quest Item", UDim2.fromOffset(8,220), UDim2.new(1,-16,0,28), THEME.purple, function() task.spawn(function() local items=scanQuestItemChoices() local t=selQuestItem or items[1] if t then executeTeleport({kind="inst",instance=t.instance,worldId=t.worldId,label=t.label}, statusBadge) else statusBadge.Text="  Quests: No Quest Items spawned" end end) end)

	createToggleRow(qR, "Auto Get Quests (NPCs)", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.autoGetQuests, THEME.green, function(v) state.autoGetQuests=v end)
	createToggleRow(qR, "Include Daily Quests", UDim2.fromOffset(8,44), UDim2.new(1,-16,0,30), state.includeDailyQuests, THEME.amber, function(v) state.includeDailyQuests=v end)
	createToggleRow(qR, "Include Weekly Quests", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), state.includeWeeklyQuests, THEME.amber, function(v) state.includeWeeklyQuests=v end)
	createToggleRow(qR, "Include Stage Quests", UDim2.fromOffset(8,116), UDim2.new(1,-16,0,30), state.includeStageQuests, THEME.amber, function(v) state.includeStageQuests=v end)
	createToggleRow(qR, "Auto NPC Travel", UDim2.fromOffset(8,152), UDim2.new(1,-16,0,30), state.autoNpcTravel, THEME.green, function(v) state.autoNpcTravel=v end)
	mkLbl(qR, UDim2.fromOffset(10,190), UDim2.new(1,-20,0,90), "Checks QuestTracker first; if none accepted, travels to NPCs. Supports kill, collect, find, meet NPC, repair, boss & daily/weekly/stage quests.", THEME.muted, 11, true)
end)()

-- 3. WORLD PAGE (Teleports & Auto Merchants)
;(function()
	local pages = ui.pages
	local createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown = ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown
	local mkLbl, addCorner, addStroke, makeSubTabBtn = ui.mkLbl, ui.addCorner, ui.addStroke, ui.makeSubTabBtn
	local wL, wR = createCard(pages.World, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(pages.World, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
	local selTp, tpDestDrop = nil, nil
	createDropdown({ parent=wL, title="TP Group", pos=UDim2.fromOffset(8,10), size=UDim2.new(1,-16,0,30), multi=false, getItems=function() return CHOICES.TP_CATEGORY end, isSelected=function(v) return state.tpCategory==v end, onToggle=function(v) state.tpCategory=v selTp=nil if tpDestDrop then tpDestDrop.refresh() end end, getDisplayText=function() return state.tpCategory end })
	tpDestDrop = createDropdown({ parent=wL, title="Location", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,30), multi=false, getItems=function() return getTeleportDestinations(state.tpCategory) end, isSelected=function(v) return selTp and selTp.value==v end, onToggle=function(_,it) selTp=it end, getDisplayText=function() return selTp and selTp.label or "Select Location" end })
	createPrimaryButton(wL, "Instant Teleport Now", UDim2.fromOffset(8,84), UDim2.new(1,-16,0,32), THEME.accent, function() task.spawn(executeTeleport, selTp, statusBadge) end)
	uiRefs.worldInfoLbl = mkLbl(wL, UDim2.fromOffset(10,126), UDim2.new(1,-20,0,90), "World: -\nMode: -", Color3.fromRGB(147,197,253), 11, true)

	createToggleRow(wR, "Auto Buy Merchants", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,28), state.autoBuyMerchants, THEME.green, function(v) state.autoBuyMerchants=v end)
	uiRefs.merchDrop = createDropdown({
		parent=wR, title="Merchants", pos=UDim2.fromOffset(8,40), size=UDim2.new(1,-16,0,28), multi=true,
		getItems=function() return CHOICES.MERCHANT_CURRENCY end,
		isSelected=function(v) return state.selectedMerchants[v]==true end,
		onToggle=function(v) state.selectedMerchants[v]=not(state.selectedMerchants[v]==true) state.pruneMerchantItemsForSelected() if uiRefs.rebuildMerchantOffersUI then uiRefs.rebuildMerchantOffersUI() end if uiRefs.merchBalanceLbl then uiRefs.merchBalanceLbl.Text = state.getMerchantCostSummary() end end,
		onSelectAll=function(items) for _,it in ipairs(items) do state.selectedMerchants[it.value]=true end state.pruneMerchantItemsForSelected() if uiRefs.rebuildMerchantOffersUI then uiRefs.rebuildMerchantOffersUI() end if uiRefs.merchBalanceLbl then uiRefs.merchBalanceLbl.Text = state.getMerchantCostSummary() end end,
		onClear=function() for _,c in ipairs(CHOICES.MERCHANT_CURRENCY) do state.selectedMerchants[c.value]=false end state.pruneMerchantItemsForSelected() if uiRefs.rebuildMerchantOffersUI then uiRefs.rebuildMerchantOffersUI() end if uiRefs.merchBalanceLbl then uiRefs.merchBalanceLbl.Text = state.getMerchantCostSummary() end end,
		getDisplayText=function() local c=0 for _,it in ipairs(CHOICES.MERCHANT_CURRENCY) do if state.selectedMerchants[it.value] then c=c+1 end end return c==0 and "None" or (c.." merchant(s)") end,
	})
	local merchOfferScroll = Instance.new("ScrollingFrame", wR)
	merchOfferScroll.Position, merchOfferScroll.Size, merchOfferScroll.BackgroundColor3, merchOfferScroll.BackgroundTransparency, merchOfferScroll.BorderSizePixel, merchOfferScroll.ScrollBarThickness, merchOfferScroll.CanvasSize = UDim2.fromOffset(8,72), UDim2.new(1,-16,0,124), THEME.bg, 0.36, 0, 4, UDim2.fromOffset(0,0) addCorner(merchOfferScroll, 7) addStroke(merchOfferScroll, THEME.border, 0.90)
	uiRefs.rebuildMerchantOffersUI = function()
		for _, c in ipairs(merchOfferScroll:GetChildren()) do if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end end
		local items = getMerchantItemChoices()
		if #items == 0 then
			mkLbl(merchOfferScroll, UDim2.fromOffset(8,8), UDim2.new(1,-16,0,24), "Select a Merchant above to view & set Qty.", THEME.muted, 11, false)
			merchOfferScroll.CanvasSize = UDim2.fromOffset(0, 36)
			return
		end
		if type(state.merchantItemQtys) ~= "table" then state.merchantItemQtys = {} end
		local rowH = 26
		for idx, it in ipairs(items) do
			local itemId = it.value
			local on = state.selectedMerchantItems[itemId] == true
			local row = Instance.new("Frame", merchOfferScroll)
			row.Position, row.Size, row.BackgroundColor3, row.BackgroundTransparency, row.BorderSizePixel = UDim2.fromOffset(4, (idx-1)*(rowH+3)+4), UDim2.new(1,-12,0,rowH), THEME.control, on and 0.1 or 0.45, 0 addCorner(row, 5)
			local enBtn = createPrimaryButton(row, on and "ON" or "OFF", UDim2.fromOffset(3,3), UDim2.fromOffset(30,20), on and THEME.green or THEME.card, function()
				state.selectedMerchantItems[itemId] = (not on) or nil
				saveConfig()
				uiRefs.rebuildMerchantOffersUI()
				if uiRefs.merchBalanceLbl then uiRefs.merchBalanceLbl.Text = state.getMerchantCostSummary() end
			end)
			enBtn.TextSize = 9
			local lbl = mkLbl(row, UDim2.fromOffset(37,0), UDim2.new(1,-90,1,0), it.label, on and THEME.text or THEME.muted, 10, false, Enum.Font.GothamSemibold)
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			local maxLim = tonumber(it.maxQty) or 99
			local curVal = math.clamp(math.floor(tonumber(state.merchantItemQtys[itemId]) or 0), 0, maxLim)
			state.merchantItemQtys[itemId] = curVal
			local qBox = Instance.new("TextBox", row)
			qBox.Position, qBox.Size, qBox.BackgroundColor3, qBox.BackgroundTransparency, qBox.TextColor3 = UDim2.new(1,-49,0,3), UDim2.fromOffset(45,20), THEME.bg, 0.25, THEME.text
			qBox.PlaceholderText, qBox.PlaceholderColor3, qBox.Text, qBox.Font, qBox.TextSize = "0=Max", THEME.muted, tostring(curVal), Enum.Font.Code, 10
			qBox.ClearTextOnFocus = false addCorner(qBox, 4) addStroke(qBox, THEME.border, 0.85)
			qBox:GetPropertyChangedSignal("Text"):Connect(function()
				local clean = qBox.Text:gsub("%D", "")
				if clean ~= "" then
					local num = tonumber(clean)
					if num and num > maxLim then clean = tostring(maxLim) end
				end
				if qBox.Text ~= clean then qBox.Text = clean end
			end)
			qBox.FocusLost:Connect(function()
				local n = math.clamp(math.floor(tonumber(qBox.Text) or 0), 0, maxLim)
				state.merchantItemQtys[itemId] = n
				qBox.Text = tostring(n)
				saveConfig()
				if uiRefs.merchBalanceLbl then uiRefs.merchBalanceLbl.Text = state.getMerchantCostSummary() end
			end)
		end
		merchOfferScroll.CanvasSize = UDim2.fromOffset(0, #items * (rowH + 3) + 8)
	end
	uiRefs.rebuildMerchantOffersUI()
	createPrimaryButton(wR, "Buy Selected Offers Now", UDim2.fromOffset(8,200), UDim2.new(1,-16,0,28), THEME.green, function() task.spawn(runAutoBuyMerchants, statusBadge, true) end)
	uiRefs.merchBalanceLbl = mkLbl(wR, UDim2.fromOffset(10,234), UDim2.new(1,-20,0,130), "Gold: 0 | Medals: 0 | Tower: 0", THEME.muted, 11, true)
end)()

-- 4. REWARDS PAGE
;(function()
	local pages = ui.pages
	local createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown = ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown
	local mkLbl, addCorner, addStroke, makeSubTabBtn = ui.mkLbl, ui.addCorner, ui.addStroke, ui.makeSubTabBtn
	local rwL, rwR = createCard(pages.Rewards, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(pages.Rewards, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	createToggleRow(rwL, "Auto Claim Rewards", UDim2.fromOffset(8,10), UDim2.new(1,-16,0,32), state.autoClaimRewards, THEME.green, function(v) state.autoClaimRewards=v end)
	createDropdown({ parent=rwL, title="Sources", pos=UDim2.fromOffset(8,48), size=UDim2.new(1,-16,0,30), multi=true, setTable=state.rewardSources, getItems=function() return CHOICES.REWARD_SOURCE end, getDisplayText=function() local c=0 for _,v in pairs(state.rewardSources) do if v then c=c+1 end end return c.." enabled" end })
	createPrimaryButton(rwL, "Claim All Selected Now", UDim2.fromOffset(8,86), UDim2.new(1,-16,0,32), THEME.accent, function() task.spawn(runAutoClaimRewards, statusBadge, true) end)
	createToggleRow(rwL, "Auto Collect Christmas Gifts (30m)", UDim2.fromOffset(8,124), UDim2.new(1,-16,0,30), state.autoChristmasGifts, THEME.amber, function(v) state.autoChristmasGifts=v if v then state.lastChristmasGiftCheck=0 end end)
	createToggleRow(rwL, "Auto Use Frozen Hearts", UDim2.fromOffset(8,158), UDim2.new(1,-16,0,28), state.autoFrozenHearts, THEME.accentSoft, function(v) state.autoFrozenHearts=v if v then state.lastFrozenHeartCheck=0 end end)
	createPrimaryButton(rwL, "Use Frozen Hearts Now", UDim2.fromOffset(8,190), UDim2.new(1,-16,0,30), THEME.accent, function() task.spawn(state.runUseFrozenHearts, statusBadge, true) end)
	mkLbl(rwL, UDim2.fromOffset(10,226), UDim2.new(1,-20,0,76), "Daily Bonus, Holiday Calendar, Milestones, Season Pass, Countdown Pack, Free Store Claims, Discoveries, Essence Extractor, Frozen Hearts & Christmas Gifts.", THEME.muted, 11, true)
	mkLbl(rwR, UDim2.fromOffset(10,8), UDim2.new(1,-20,0,20), "Code Redeemer (Single or Batch):", THEME.text, 11, false, Enum.Font.GothamBold)
	local codeBox = Instance.new("TextBox", rwR)
	codeBox.Position, codeBox.Size, codeBox.BackgroundColor3, codeBox.BackgroundTransparency, codeBox.TextColor3 = UDim2.fromOffset(8,32), UDim2.new(1,-16,0,130), THEME.bg, 0.34, THEME.text
	codeBox.PlaceholderText, codeBox.PlaceholderColor3, codeBox.Text, codeBox.Font, codeBox.TextSize = "Enter 1 code or multiple (newline / comma)...", THEME.muted, "", Enum.Font.Code, 11
	codeBox.MultiLine, codeBox.ClearTextOnFocus, codeBox.TextWrapped, codeBox.TextXAlignment, codeBox.TextYAlignment = true, false, true, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	addCorner(codeBox, 8) addStroke(codeBox, THEME.border, 0.90)
	local codeResLbl = mkLbl(rwR, UDim2.fromOffset(10,204), UDim2.new(1,-20,0,32), "Ready to redeem", Color3.fromRGB(147,197,253), 11, true)
	createPrimaryButton(rwR, "Redeem Code(s)", UDim2.fromOffset(8,168), UDim2.new(0.65,-10,0,30), THEME.green, function() task.spawn(redeemCodesBatch, codeBox.Text, statusBadge, codeResLbl) end)
	createPrimaryButton(rwR, "Clear", UDim2.new(0.65,2,0,168), UDim2.new(0.35,-10,0,30), THEME.control, function() codeBox.Text="" codeResLbl.Text="Cleared" end)
	createPrimaryButton(rwR, "Fill Desert Update Codes", UDim2.fromOffset(8,240), UDim2.new(1,-16,0,30), THEME.accent, function() codeBox.Text="desertrace\ndesertshutdown" codeResLbl.Text="Press Redeem to use them" end)
end)()

-- 5. SUMMON PAGE
;(function()
	local pages = ui.pages
	local createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown = ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown
	local mkLbl, addCorner, addStroke, makeSubTabBtn = ui.mkLbl, ui.addCorner, ui.addStroke, ui.makeSubTabBtn
	local sL, sR = createCard(pages.Summon, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(pages.Summon, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	uiRefs.summonStartBtn = createStateButton(sL, "Fast Auto Summon", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoSummon")
	uiRefs.bannerDropdown = createDropdown({ parent=sL, title="Banner", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="summonBanner", getItems=getBannerChoices, getDisplayText=function() local c=BannerConfig and BannerConfig[state.summonBanner] return (c and c.displayName) or state.summonBanner end })
	createDropdown({ parent=sL, title="Pull Count", pos=UDim2.fromOffset(8,80), size=UDim2.new(1,-16,0,28), multi=false, stateKey="summonCount", getItems=function() return CHOICES.PULL_COUNT end, getDisplayText=function() return state.summonCount.."x" end })
	createDropdown({ parent=sL, title="Booster", pos=UDim2.fromOffset(8,114), size=UDim2.new(1,-16,0,28), multi=false, stateKey="summonBooster", getItems=function() return CHOICES.BOOSTER end, getDisplayText=function() for _,c in ipairs(CHOICES.BOOSTER) do if c.value==state.summonBooster then return c.label end end return "None" end })
	createDropdown({ parent=sL, title="Delay", pos=UDim2.fromOffset(8,148), size=UDim2.new(1,-16,0,28), multi=false, stateKey="summonDelay", getItems=function() return CHOICES.PULL_DELAY end, getDisplayText=function() return math.floor(state.summonDelay*1000).." ms" end })
	uiRefs.stopTargetDropdown = createDropdown({ parent=sL, title="Stop At", pos=UDim2.fromOffset(8,182), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.stopSummonTargets, getItems=getBannerPoolChoices, getDisplayText=function() local c=0 for _ in pairs(state.stopSummonTargets) do c=c+1 end return c==0 and "Never Stop" or (c.." target(s)") end })
	uiRefs.summonGemsLbl = mkLbl(sL, UDim2.fromOffset(10,218), UDim2.new(1,-20,0,24), "Gems: 0 | Units: 0", Color3.fromRGB(147,197,253), 11, false, Enum.Font.GothamSemibold)

	createToggleRow(sR, "Skip Summon Animation", UDim2.fromOffset(8,10), UDim2.new(1,-16,0,32), state.skipAnimation, THEME.green, function(v) state.skipAnimation=v end)
	createToggleRow(sR, "Auto-Lock Mythic/Secret/Shiny", UDim2.fromOffset(8,48), UDim2.new(1,-16,0,32), state.autoLockHigh, THEME.green, function(v) state.autoLockHigh=v end)
	createToggleRow(sR, "Auto-Dismantle Rarities", UDim2.fromOffset(8,86), UDim2.new(1,-16,0,32), state.autoDismantle, THEME.amber, function(v) state.autoDismantle=v end)
	createDropdown({ parent=sR, title="Dismantle", pos=UDim2.fromOffset(8,126), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.dismantleRarities, getItems=getRarityChoices, getDisplayText=function() local t={} for k in pairs(state.dismantleRarities) do table.insert(t,k) end table.sort(t) return #t==0 and "None" or table.concat(t,", ") end })
	createPrimaryButton(sR, "Pull Once Now", UDim2.fromOffset(8,164), UDim2.new(1,-16,0,30), THEME.accent, function() task.spawn(runOneSummon, statusBadge) end)
end)()

-- 6. UNITS & ROLL TRAIT PAGE
;(function()
	local pages = ui.pages
	local createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown = ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown
	local mkLbl, addCorner, addStroke, makeSubTabBtn = ui.mkLbl, ui.addCorner, ui.addStroke, ui.makeSubTabBtn
	local uL = createCard(pages.Units, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true)
	local uR = createCard(pages.Units, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
	local function champLabelByUid(uid)
		if not uid then return "Select Champion..." end
		local snap = getDataSnapshot()
		local ch = snap and snap.Champions and snap.Champions[uid]
		if not ch then return tostring(uid) end
		local nm = getChampionInfo(ch.id)
		local lvl = (LevelConfig and LevelConfig.resolve) and LevelConfig.resolve(ch).level or 1
		return string.format("%s Lv.%d", nm, lvl)
	end

	uiRefs.unitDrop = createDropdown({ parent=uL, title="Unit", pos=UDim2.fromOffset(8,8), size=UDim2.new(1,-16,0,28), multi=false, stateKey="unitSelectedUid", getItems=getChampionChoices, getDisplayText=function() return champLabelByUid(state.unitSelectedUid) end })
	createDropdown({ parent=uL, title="Min Grade", pos=UDim2.fromOffset(8,40), size=UDim2.new(1,-16,0,28), multi=false, stateKey="statTargetGrade", getItems=function() return CHOICES.STAT_GRADE end, getDisplayText=function() return tostring(state.statTargetGrade or "S").."+" end })
	createDropdown({ parent=uL, title="Lock Stats", pos=UDim2.fromOffset(8,72), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.statLocks, getItems=function() return CHOICES.STAT_NAMES end, getDisplayText=function() local t={} for k,v in pairs(state.statLocks) do if v then table.insert(t,k) end end table.sort(t) return #t==0 and "None" or table.concat(t,", ") end })
	uiRefs.statRollBtn = createStateButton(uL, "Auto Reroll Stats", UDim2.fromOffset(8,106), UDim2.new(1,-16,0,32), "autoStatReroll")
	createPrimaryButton(uL, "Roll Stats Once", UDim2.fromOffset(8,142), UDim2.new(1,-16,0,28), THEME.accent, function() task.spawn(runStatRerollStep, statusBadge) end)
	uiRefs.unitStatInfoLbl = mkLbl(uL, UDim2.fromOffset(10,176), UDim2.new(1,-20,0,84), "Stat Rerolls: 0 | Locks: 0\nUnit: None selected", Color3.fromRGB(147,197,253), 11, true, Enum.Font.GothamSemibold)

	uiRefs.traitUnitDrop = createDropdown({ parent=uR, title="Trait Unit", pos=UDim2.fromOffset(8,8), size=UDim2.new(1,-16,0,28), multi=false, stateKey="traitUnitUid", getItems=getChampionChoices, getDisplayText=function() return champLabelByUid(state.traitUnitUid) end })
	createDropdown({ parent=uR, title="Trait Pool", pos=UDim2.fromOffset(8,40), size=UDim2.new(1,-16,0,28), multi=false, stateKey="traitPool", getItems=function() return CHOICES.TRAIT_POOL end, getDisplayText=function() return state.traitPool == "holiday" and "Holiday" or "Normal" end })
	createDropdown({ parent=uR, title="Trait Slot", pos=UDim2.fromOffset(8,72), size=UDim2.new(1,-16,0,28), multi=false, stateKey="traitSlot", getItems=function() return CHOICES.TRAIT_SLOT end, getDisplayText=function() for _,c in ipairs(CHOICES.TRAIT_SLOT) do if c.value==state.traitSlot then return c.label end end return tostring(state.traitSlot) end })
	createDropdown({ parent=uR, title="Target Traits", pos=UDim2.fromOffset(8,104), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.targetTraits, getItems=getTraitChoices, getDisplayText=function() local c=0 for _,v in pairs(state.targetTraits) do if v then c=c+1 end end return c==0 and "Select Traits..." or (c.." target(s)") end })
	createDropdown({ parent=uR, title="Reserve", pos=UDim2.fromOffset(8,136), size=UDim2.new(1,-16,0,28), multi=false, stateKey="traitMinTokens", getItems=function() return CHOICES.TOKEN_RESERVE end, getDisplayText=function() local r=tonumber(state.traitMinTokens) or 0 return r==0 and "No Reserve (0)" or ("Reserve "..r) end })
	createToggleRow(uR, "Safety Guard (Keep Mythic/Secret)", UDim2.fromOffset(8,168), UDim2.new(1,-16,0,28), state.traitSafetyGuard, THEME.amber, function(v) state.traitSafetyGuard=v end)
	uiRefs.traitRollBtn = createStateButton(uR, "Auto Roll Trait", UDim2.fromOffset(8,200), UDim2.new(1,-16,0,32), "autoTraitReroll")
	createPrimaryButton(uR, "Roll Trait Once", UDim2.fromOffset(8,236), UDim2.new(1,-16,0,28), THEME.accent, function() task.spawn(runTraitRerollStep, statusBadge) end)
	uiRefs.unitTraitInfoLbl = mkLbl(uR, UDim2.fromOffset(10,270), UDim2.new(1,-20,0,72), "Tokens: 0 | Holiday: 0\nTrait Unit: None", Color3.fromRGB(147,197,253), 11, true, Enum.Font.GothamSemibold)
end)()

-- 8. RAIDS, TOWER & STAGES PAGE
;(function()
	local pages, mainScale = ui.pages, ui.mainScale
	local createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown = ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown
	local mkLbl, addCorner, addStroke, makeSubTabBtn = ui.mkLbl, ui.addCorner, ui.addStroke, ui.makeSubTabBtn
	local raidSubBar = Instance.new("Frame", pages.Raids) raidSubBar.Size, raidSubBar.BackgroundTransparency = UDim2.new(1,0,0,28), 1
	local raidSubViews, raidSubBtns = {}, {}
	if state.raidsSubTab ~= "Raid" and state.raidsSubTab ~= "Tower" and state.raidsSubTab ~= "Dungeon" and state.raidsSubTab ~= "Stage" and state.raidsSubTab ~= "Defense" then state.raidsSubTab = "Raid" end
	local rV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Raid", "Raid", 1, 5, state.raidsSubTab, function(k) state.raidsSubTab=k end)
	local twV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Tower", "Tower", 2, 5, state.raidsSubTab, function(k) state.raidsSubTab=k end)
	local dgV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Dungeon", "Dungeon", 3, 5, state.raidsSubTab, function(k) state.raidsSubTab=k end)
	local stV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Stage", "Raid(Quest)", 4, 5, state.raidsSubTab, function(k) state.raidsSubTab=k end)
	local dfV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Defense", "Defense", 5, 5, state.raidsSubTab, function(k) state.raidsSubTab=k end)

	local rL, rR = createCard(rV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true), createCard(rV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
	createStateButton(rL, "Auto Raid", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoRaid")
	createDropdown({ parent=rL, title="Raid", pos=UDim2.fromOffset(8,44), size=UDim2.new(1,-16,0,28), multi=false, stateKey="raidBaseId", getItems=getRaidChoices, getDisplayText=function() local bid = state.raidBaseId if not bid or bid == "" or bid == "offered" then return "Offered (Use Priority)" end local b=RaidRunConfig and RaidRunConfig.getBase and RaidRunConfig.getBase(bid) if b and b.displayName then return b.displayName end for _,fb in ipairs(CHOICES.FALLBACK_RAIDS) do if fb.value==bid then return fb.label end end return bid end })
	createDropdown({ parent=rL, title="Tier", pos=UDim2.fromOffset(8,76), size=UDim2.new(1,-16,0,28), multi=false, stateKey="raidTier", getItems=getRaidTierChoices, getDisplayText=function() return state.raidTier==0 and "Intro (0)" or ("Tier "..state.raidTier) end })
	createToggleRow(rL, "Farm Other on Wait", UDim2.fromOffset(8,108), UDim2.new(0.5,-12,0,28), state.raidWaitFallbackFarm, THEME.amber, function(v) state.raidWaitFallbackFarm=v end)
	createToggleRow(rL, "Auto Next Tier", UDim2.new(0.5,4,0,108), UDim2.new(0.5,-12,0,28), state.raidAutoNextTier, THEME.purple, function(v) state.raidAutoNextTier=v end)
	uiRefs.raidCooldownLbl = mkLbl(rL, UDim2.fromOffset(10,138), UDim2.new(1,-20,0,20), "Raid Status: Ready", THEME.muted, 11, false, Enum.Font.GothamSemibold)
	mkLbl(rL, UDim2.fromOffset(10,160), UDim2.new(1,-20,0,16), "Map Priority (Toggle & Drag):", THEME.muted, 10, false, Enum.Font.GothamSemibold)
	local raidMapScroll = Instance.new("ScrollingFrame", rL)
	raidMapScroll.Position, raidMapScroll.Size, raidMapScroll.BackgroundColor3, raidMapScroll.BackgroundTransparency, raidMapScroll.BorderSizePixel, raidMapScroll.ScrollBarThickness, raidMapScroll.CanvasSize = UDim2.fromOffset(8,178), UDim2.new(1,-16,0,122), THEME.bg, 0.36, 0, 4, UDim2.fromOffset(0,0) addCorner(raidMapScroll, 7) addStroke(raidMapScroll, THEME.border, 0.90)
	uiRefs.rebuildRaidMapListUI = function()
		state.syncRaidMapSettings()
		for _, c in ipairs(raidMapScroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		local list, rowH = state.raidPriority, 24
		for idx, bId in ipairs(list) do
			local bDef = RaidRunConfig and RaidRunConfig.getBase and RaidRunConfig.getBase(bId)
			local enabled = state.raidSelectedMaps[bId] ~= false
			local row = Instance.new("Frame", raidMapScroll)
			row.Position, row.Size, row.BackgroundColor3, row.BackgroundTransparency, row.BorderSizePixel = UDim2.fromOffset(4, (idx-1)*(rowH+3)+4), UDim2.new(1,-12,0,rowH), THEME.control, enabled and 0.1 or 0.45, 0 addCorner(row, 5)
			local enBtn = createPrimaryButton(row, enabled and "ON" or "OFF", UDim2.fromOffset(3,2), UDim2.fromOffset(32,20), enabled and THEME.green or THEME.card, function()
				state.raidSelectedMaps[bId] = not enabled
				if state.autoExecuteOnTeleport then saveConfig() end
				uiRefs.rebuildRaidMapListUI()
			end)
			enBtn.TextSize = 9
			local hnd = Instance.new("TextButton", row)
			hnd.Position, hnd.Size, hnd.BackgroundTransparency, hnd.Text, hnd.TextColor3, hnd.Font, hnd.TextSize, hnd.TextXAlignment, hnd.TextTruncate =
				UDim2.fromOffset(38, 0), UDim2.new(1, -42, 1, 0), 1, string.format("::  #%d %s", idx, (bDef and bDef.displayName) or bId), enabled and THEME.text or THEME.muted, Enum.Font.GothamSemibold, 11, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
			hnd.InputBegan:Connect(function(inp)
				if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
				local stI, curI, done = idx, idx, false
				row.BackgroundColor3 = THEME.accent
				row.BackgroundTransparency = 0.05
				row.ZIndex = 20
				raidMapScroll.ScrollingEnabled = false
				local mc, ec, sc
				local function finishDrag()
					if done then return end
					done = true
					if mc then mc:Disconnect() end
					if ec then ec:Disconnect() end
					if sc then sc:Disconnect() end
					raidMapScroll.ScrollingEnabled = true
					if curI ~= stI then
						local prio = state.raidPriority
						local item = table.remove(prio, stI)
						if item then
							table.insert(prio, math.clamp(curI, 1, #prio + 1), item)
						end
						if state.autoExecuteOnTeleport then saveConfig() end
					end
					uiRefs.rebuildRaidMapListUI()
				end
				mc = UserInputService.InputChanged:Connect(function(mi)
					if mi == inp and (mi.UserInputType == Enum.UserInputType.MouseMovement or mi.UserInputType == Enum.UserInputType.Touch) then
						local relY = ((mi.Position.Y - raidMapScroll.AbsolutePosition.Y) / math.max(mainScale.Scale, 0.38)) + raidMapScroll.CanvasPosition.Y
						local ni = math.clamp(math.floor((relY - 4) / (rowH + 3)) + 1, 1, #state.raidPriority)
						if ni ~= curI then curI = ni row.Position = UDim2.fromOffset(4, (curI - 1) * (rowH + 3) + 4) end
					end
				end)
				ec = UserInputService.InputEnded:Connect(function(ei)
					if ei == inp and (ei.UserInputType == Enum.UserInputType.MouseButton1 or ei.UserInputType == Enum.UserInputType.Touch) then
						finishDrag()
					end
				end)
				sc = inp:GetPropertyChangedSignal("UserInputState"):Connect(function()
					if inp.UserInputState == Enum.UserInputState.End or inp.UserInputState == Enum.UserInputState.Cancel then
						finishDrag()
					end
				end)
			end)
		end
		raidMapScroll.CanvasSize = UDim2.fromOffset(0, #list * (rowH + 3) + 8)
	end
	uiRefs.rebuildRaidMapListUI()
	createToggleRow(rR, "Auto-Start Raid Lobby", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.raidAutoStart, THEME.green, function(v) state.raidAutoStart=v end)
	createToggleRow(rR, "Auto-Engage Waves & TP", UDim2.fromOffset(8,44), UDim2.new(1,-16,0,30), state.raidAutoEngage, THEME.green, function(v) state.raidAutoEngage=v end)
	createToggleRow(rR, "Auto-Vote Boons (Priority)", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), state.autoVoteBoons, THEME.green, function(v) state.autoVoteBoons=v end)
	createToggleRow(rR, "Auto-Ready Next Stage", UDim2.fromOffset(8,116), UDim2.new(1,-16,0,30), state.autoReadyNextStage, THEME.green, function(v) state.autoReadyNextStage=v end)
	createToggleRow(rR, "Auto Open Raid Chests", UDim2.fromOffset(8,152), UDim2.new(1,-16,0,30), state.autoOpenChests, THEME.green, function(v) state.autoOpenChests=v state.autoOpenChest=v end)
	createToggleRow(rR, "Open Big / Key Chests", UDim2.fromOffset(8,188), UDim2.new(1,-16,0,30), state.openKeyChests, THEME.amber, function(v) state.openKeyChests=v end)
	createToggleRow(rR, "Safe Weeping Bud (Kite)", UDim2.fromOffset(8,224), UDim2.new(1,-16,0,30), state.raidSafeWeepingBud, THEME.amber, function(v) state.raidSafeWeepingBud=v end)
	createToggleRow(rR, "Swap Loot Team for Chests", UDim2.fromOffset(8,260), UDim2.new(1,-16,0,30), state.raidChestSwapTeam, THEME.amber, function(v) state.raidChestSwapTeam=v end)
	createDropdown({ parent=rR, title="Loot Team", pos=UDim2.fromOffset(8,296), size=UDim2.new(1,-16,0,28), multi=false, stateKey="raidLootTeamSlot", getItems=state.getTeamSlotChoices, getDisplayText=function() return state.getTeamSlotName(state.raidLootTeamSlot or 2) end })

	do
		local twL, twR = createCard(twV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(twV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
		createStateButton(twL, "Auto Tower", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoTower")
		createDropdown({ parent=twL, title="Tower", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="towerId", getItems=function() return CHOICES.TOWER_TYPE end, getDisplayText=function() return state.towerId == "elemental" and "Elemental Tower" or "Infinite Tower" end })
		createToggleRow(twR, "Auto-Start Tower", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.towerAutoStart, THEME.green, function(v) state.towerAutoStart=v end)
		createToggleRow(twR, "Auto-Engage Waves & TP", UDim2.fromOffset(8,44), UDim2.new(1,-16,0,30), state.towerAutoEngage, THEME.green, function(v) state.towerAutoEngage=v end)
		createToggleRow(twR, "Auto-Claim On Result", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), state.towerAutoClaim, THEME.green, function(v) state.towerAutoClaim=v end)
		createToggleRow(twR, "Switch Teams (Elemental)", UDim2.fromOffset(8,116), UDim2.new(1,-16,0,30), state.towerSwitchTeam, THEME.amber, function(v) state.towerSwitchTeam=v end)
		createDropdown({ parent=twR, title="Elemental Teams (choose 3)", pos=UDim2.fromOffset(8,152), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.towerTeamSlots, getItems=state.getTeamSlotChoices, getDisplayText=function() local s={} for i=1,5 do if state.towerTeamSlots and state.towerTeamSlots[i] then table.insert(s, tostring(i)) end end return #s==0 and "None" or ("Teams: "..table.concat(s, ", ")) end })
	end

	do
		local dgL, dgR = createCard(dgV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(dgV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
		createStateButton(dgL, "Auto Dungeon", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoDungeon")
		createDropdown({ parent=dgL, title="Dungeon", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="dungeonId", getItems=getDungeonChoices, getDisplayText=function() return tostring(state.dungeonId or "castle") end })
		createDropdown({ parent=dgL, title="Rank", pos=UDim2.fromOffset(8,80), size=UDim2.new(1,-16,0,28), multi=false, stateKey="dungeonRank", getItems=getDungeonRankChoices, getDisplayText=function() return "Rank " .. tostring(state.dungeonRank or "E") end })
		createDropdown({ parent=dgL, title="End Vote", pos=UDim2.fromOffset(8,114), size=UDim2.new(1,-16,0,28), multi=false, stateKey="afterMatchVote", getItems=function() return CHOICES.AFTER_MATCH_VOTE end, getDisplayText=function() return state.afterMatchVote end })
		createToggleRow(dgR, "Auto-Start Dungeon Lobby", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.dungeonAutoStart, THEME.green, function(v) state.dungeonAutoStart=v end)
		createToggleRow(dgR, "Auto-Engage Waves & TP", UDim2.fromOffset(8,44), UDim2.new(1,-16,0,30), state.dungeonAutoEngage, THEME.green, function(v) state.dungeonAutoEngage=v end)
		createToggleRow(dgR, "Auto Open Boss Gate", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), state.dungeonAutoOpenGate, THEME.amber, function(v) state.dungeonAutoOpenGate=v end)
		createToggleRow(dgR, "Auto Open Chests", UDim2.fromOffset(8,116), UDim2.new(1,-16,0,30), state.dungeonAutoChests, THEME.green, function(v) state.dungeonAutoChests=v end)
		createToggleRow(dgR, "Auto-Skip Cutscenes", UDim2.fromOffset(8,152), UDim2.new(1,-16,0,30), state.autoSkipCutscenes, THEME.green, function(v) state.autoSkipCutscenes=v end)
		createToggleRow(dgR, "Swap 2x Loot Team for Chests", UDim2.fromOffset(8,188), UDim2.new(1,-16,0,30), state.dungeonChestSwapTeam, THEME.amber, function(v) state.dungeonChestSwapTeam=v end)
		createDropdown({ parent=dgR, title="2x Loot Team", pos=UDim2.fromOffset(8,224), size=UDim2.new(1,-16,0,28), multi=false, stateKey="dungeonLootTeamSlot", getItems=state.getTeamSlotChoices, getDisplayText=function() return state.getTeamSlotName(state.dungeonLootTeamSlot or 2) end })
	end

	do
		local stL, stR = createCard(stV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(stV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
		createStateButton(stL, "Raid(Quest)", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoStage")
		createDropdown({ parent=stL, title="Mission", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="stageMissionId", getItems=getStageMissionChoices, getDisplayText=function() local ok,m=pcall(function() return MissionsConfig and MissionsConfig.get(state.stageMissionId) end) if ok and m and (m.name or m.title) then return m.name or m.title end for _,fb in ipairs(CHOICES.FALLBACK_MISSIONS) do if fb.value==state.stageMissionId then return fb.label:gsub(" %[.-%]$","") end end return tostring(state.stageMissionId) end })
		createDropdown({ parent=stL, title="End Vote", pos=UDim2.fromOffset(8,80), size=UDim2.new(1,-16,0,28), multi=false, stateKey="afterMatchVote", getItems=function() return CHOICES.AFTER_MATCH_VOTE end, getDisplayText=function() return state.afterMatchVote end })
		createToggleRow(stR, "Auto-Start Raid(Quest) Lobby", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.stageAutoStart, THEME.green, function(v) state.stageAutoStart=v end)
		createToggleRow(stR, "Auto-Engage Waves & TP", UDim2.fromOffset(8,44), UDim2.new(1,-16,0,30), state.stageAutoEngage, THEME.green, function(v) state.stageAutoEngage=v end)
		createToggleRow(stR, "Auto-Skip Cutscenes", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), state.autoSkipCutscenes, THEME.green, function(v) state.autoSkipCutscenes=v end)
	end

	do
		local defL, defR = createCard(dfV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true), createCard(dfV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
		createStateButton(defL, "Auto Defense (Solo)", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoDefense", function(on) state.lastDefenseQueue=0 if not on then cancelActiveTween() retreatUnits() statusBadge.Text="  Idle" end end)
		createToggleRow(defL, "Auto-Start Defense", UDim2.fromOffset(8,46), UDim2.new(1,-16,0,30), state.defenseAutoStart, THEME.green, function(v) state.defenseAutoStart=v end)
		createToggleRow(defL, "Auto-Call Next Wave", UDim2.fromOffset(8,82), UDim2.new(1,-16,0,30), state.defenseAutoWave, THEME.green, function(v) state.defenseAutoWave=v end)
		createToggleRow(defL, "Auto-Retry on Match End", UDim2.fromOffset(8,118), UDim2.new(1,-16,0,30), state.defenseAutoRetry, THEME.green, function(v) state.defenseAutoRetry=v end)
		createDropdown({ parent=defL, title="Stop Hitting Boss At", pos=UDim2.fromOffset(8,154), size=UDim2.new(1,-16,0,30), multi=false, stateKey="defenseStopBossWave", getItems=function() return CHOICES.DEFENSE_BOSS_STOP_WAVE end, getDisplayText=function() return state.defenseStopBossWave == 0 and "Disabled" or ("Wave " .. tostring(state.defenseStopBossWave)) end })
		uiRefs.defenseStatusLbl = mkLbl(defL, UDim2.fromOffset(10,190), UDim2.new(1,-20,0,58), "Defense: Idle\nPosts: 0 | Reserves: 0", Color3.fromRGB(147,197,253), 11, true)

		createToggleRow(defR, "Prioritize Gem Chest", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.defensePrioritizeGemChest, THEME.amber, function(v) state.defensePrioritizeGemChest=v end)
		createToggleRow(defR, "Auto Post Guard Every Lane", UDim2.fromOffset(8,44), UDim2.new(1,-16,0,30), state.defenseAutoPostGuards, THEME.green, function(v) state.defenseAutoPostGuards=v end)
		createToggleRow(defR, "Auto Pick Cards / Boons", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), state.defenseAutoPickCards, THEME.purple, function(v) state.defenseAutoPickCards=v end)
		createToggleRow(defR, "Auto Choose Best Cards", UDim2.fromOffset(8,116), UDim2.new(1,-16,0,30), state.defenseAutoBestCards, THEME.purple, function(v) state.defenseAutoBestCards=v end)
		mkLbl(defR, UDim2.fromOffset(10,154), UDim2.new(1,-20,0,84), "Defense Automation:\n• Gem chests are opened first before wave mobs.\n• Guards are assigned across Left, Center & Right lanes.\n• Best Cards: +1 Guard (until 3 lanes) -> Might -> Frenzy -> Finisher.", THEME.muted, 11, true)
	end
end)()

-- Event
;(function()
	local pages = ui.pages
	local createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown = ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown
	local mkLbl, addCorner, addStroke, makeSubTabBtn = ui.mkLbl, ui.addCorner, ui.addStroke, ui.makeSubTabBtn
	local settings = createCard(pages.Event, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0))
	local info = createCard(pages.Event, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	local function saveEventChoice(key, value)
		state[key] = value
		if not state.autoExecuteOnTeleport then saveConfig() end
	end
	createStateButton(settings, "Auto Event", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoEvent", function(on)
		if not on then
			state.cancelBossEvent()
			statusBadge.Text = "  Event stopped"
		end
		state.eventStatus = nil
		if not state.autoExecuteOnTeleport then saveConfig() end
	end)
	createDropdown({
		parent = settings, title = "2x Loot Team", pos = UDim2.fromOffset(8,48), size = UDim2.new(1,-16,0,30),
		stateKey = "eventLootTeamSlot", getItems = state.getTeamSlotChoices,
		onToggle = function(slot) saveEventChoice("eventLootTeamSlot", slot) end,
		getDisplayText = function()
			return state.eventLootTeamSlot > 0 and state.getTeamSlotName(state.eventLootTeamSlot) or "Choose team"
		end,
	})
	createDropdown({
		parent = settings, title = "City checks", pos = UDim2.fromOffset(8,86), size = UDim2.new(1,-16,0,30),
		stateKey = "eventInterval",
		getItems = function()
			return {
				{ label = "Auto (King Yeti)", value = 0 },
				{ label = "Every hour", value = 60 },
				{ label = "Every 30 min", value = 30 },
			}
		end,
		onToggle = function(minutes) saveEventChoice("eventInterval", minutes) end,
		getDisplayText = function()
			return state.eventInterval == 0 and "Auto" or ("Every " .. state.eventInterval .. " min")
		end,
	})
	mkLbl(settings, UDim2.fromOffset(12,126), UDim2.new(1,-24,0,60),
		"Equip a saved combat team. After the fight, the hub swaps for chests and restores your team.",
		THEME.muted, 11, true)
	createStateButton(settings, "Auto Candy Cane Storm", UDim2.fromOffset(8,190), UDim2.new(1,-16,0,32), "autoCandyCaneStorm", function(on)
		if not on then state.cancelStorm() end
		if not state.autoExecuteOnTeleport then saveConfig() end
	end)
	mkLbl(settings, UDim2.fromOffset(12,230), UDim2.new(1,-24,0,60),
		"Keep farming candy canes after 15/15 and fight the Golden Gift when it appears.",
		THEME.muted, 11, true)
	mkLbl(info, UDim2.fromOffset(12,8), UDim2.new(1,-24,0,26), "Champion City", THEME.text, 13, false, Enum.Font.GothamBold)
	uiRefs.eventStatus = mkLbl(info, UDim2.fromOffset(12,42), UDim2.new(1,-24,0,66), state.eventOverview(), THEME.accentSoft, 12, true)
	mkLbl(info, UDim2.fromOffset(12,110), UDim2.new(1,-24,0,26), "Candy Cane Storm", THEME.text, 13, false, Enum.Font.GothamBold)
	uiRefs.stormStatus = mkLbl(info, UDim2.fromOffset(12,144), UDim2.new(1,-24,0,66), state.stormOverview(), THEME.accentSoft, 12, true)
	uiRefs.eventTeleport = mkLbl(info, UDim2.fromOffset(12,216), UDim2.new(1,-24,0,56), "", THEME.amber, 11, true)
end)()

-- Config
;(function()
	local pages, screenGui, mainScale = ui.pages, ui.screenGui, ui.mainScale
	local createCard, createToggleRow, createPrimaryButton, createStateButton, createDropdown = ui.createCard, ui.createToggleRow, ui.createPrimaryButton, ui.createStateButton, ui.createDropdown
	local mkLbl, addCorner, addStroke, makeSubTabBtn = ui.mkLbl, ui.addCorner, ui.addStroke, ui.makeSubTabBtn
	local cfgSubBar = Instance.new("Frame", pages.Config) cfgSubBar.Size, cfgSubBar.BackgroundTransparency = UDim2.new(1,0,0,28), 1
	local cfgSubViews, cfgSubBtns = {}, {}
	if state.configSubTab ~= "General" and state.configSubTab ~= "SkillCast" and state.configSubTab ~= "AfkBot" and state.configSubTab ~= "Webhook" and state.configSubTab ~= "Boons" and state.configSubTab ~= "Server" then state.configSubTab = "General" end
	local gV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "General", "General", 1, 6, state.configSubTab, function(k) state.configSubTab=k end)
	local scV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "SkillCast", "SKILL CAST", 2, 6, state.configSubTab, function(k) state.configSubTab=k end)
	local aV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "AfkBot", "AFK BOT", 3, 6, state.configSubTab, function(k) state.configSubTab=k end)
	local wV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "Webhook", "Webhook", 4, 6, state.configSubTab, function(k) state.configSubTab=k end)
	local bV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "Boons", "Boons", 5, 6, state.configSubTab, function(k) state.configSubTab=k end)
	local svV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "Server", "Server", 6, 6, state.configSubTab, function(k) state.configSubTab=k end)

	do
		local boonsCard = createCard(bV, UDim2.fromOffset(0,0), UDim2.new(1,0,1,0))
		mkLbl(boonsCard, UDim2.fromOffset(10,6), UDim2.new(0.65,0,0,22), "Drag rows (or ^/v) to rank Boon Priority (#1 = Top)", THEME.muted, 11, false, Enum.Font.GothamSemibold)
		local boonScroll = Instance.new("ScrollingFrame", boonsCard)
		boonScroll.Position, boonScroll.Size, boonScroll.BackgroundColor3, boonScroll.BackgroundTransparency, boonScroll.BorderSizePixel, boonScroll.ScrollBarThickness, boonScroll.CanvasSize = UDim2.fromOffset(8,32), UDim2.new(1,-16,1,-40), THEME.bg, 0.36, 0, 4, UDim2.fromOffset(0,0) addCorner(boonScroll, 8) addStroke(boonScroll, THEME.border, 0.90)
		local boonRowH = 26
		uiRefs.rebuildBoonListUI = function()
			for _, c in ipairs(boonScroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
			local list = state.boonPriority
			for idx, bid in ipairs(list) do
				local bDef = RaidRunConfig and RaidRunConfig.getBoon and RaidRunConfig.getBoon(bid)
				local row = Instance.new("Frame", boonScroll)
				row.Position, row.Size, row.BackgroundColor3, row.BorderSizePixel = UDim2.fromOffset(4, (idx-1)*(boonRowH+3)+4), UDim2.new(1,-12,0,boonRowH), THEME.control, 0 addCorner(row, 5)
				local hnd = Instance.new("TextButton", row)
				hnd.Size, hnd.BackgroundTransparency, hnd.Text, hnd.TextColor3, hnd.Font, hnd.TextSize, hnd.TextXAlignment, hnd.TextTruncate =
					UDim2.new(1,-56,1,0), 1, string.format("  ::  #%d  %s (%s)", idx, (bDef and bDef.name) or bid, bid), THEME.text, Enum.Font.GothamSemibold, 11, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
				hnd.InputBegan:Connect(function(inp)
					if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
					local stI, curI, done = idx, idx, false row.BackgroundColor3 = THEME.accent row.ZIndex = 20
					boonScroll.ScrollingEnabled = false
					local mc, ec, sc
					local function finishDrag()
						if done then return end
						done = true
						if mc then mc:Disconnect() end
						if ec then ec:Disconnect() end
						if sc then sc:Disconnect() end
						boonScroll.ScrollingEnabled = true
						if curI ~= stI then local mv = table.remove(list, stI) table.insert(list, curI, mv) if state.autoExecuteOnTeleport then saveConfig() end end
						uiRefs.rebuildBoonListUI()
					end
					mc = UserInputService.InputChanged:Connect(function(mi)
						if mi == inp and (mi.UserInputType == Enum.UserInputType.MouseMovement or mi.UserInputType == Enum.UserInputType.Touch) then
							local relY = ((mi.Position.Y - boonScroll.AbsolutePosition.Y) / math.max(mainScale.Scale, 0.38)) + boonScroll.CanvasPosition.Y
							local ni = math.clamp(math.floor(relY / (boonRowH + 3)) + 1, 1, #list)
							if ni ~= curI then curI = ni row.Position = UDim2.fromOffset(4, (curI - 1) * (boonRowH + 3) + 4) end
						end
					end)
					ec = UserInputService.InputEnded:Connect(function(ei)
						if ei == inp and (ei.UserInputType == Enum.UserInputType.MouseButton1 or ei.UserInputType == Enum.UserInputType.Touch) then
							finishDrag()
						end
					end)
					sc = inp:GetPropertyChangedSignal("UserInputState"):Connect(function()
						if inp.UserInputState == Enum.UserInputState.End or inp.UserInputState == Enum.UserInputState.Cancel then
							finishDrag()
						end
					end)
				end)
				createPrimaryButton(row, "^", UDim2.new(1,-52,0,3), UDim2.fromOffset(22,20), THEME.card, function() if idx>1 then list[idx],list[idx-1]=list[idx-1],list[idx] if state.autoExecuteOnTeleport then saveConfig() end uiRefs.rebuildBoonListUI() end end).TextSize = 10
				createPrimaryButton(row, "v", UDim2.new(1,-26,0,3), UDim2.fromOffset(22,20), THEME.card, function() if idx<#list then list[idx],list[idx+1]=list[idx+1],list[idx] if state.autoExecuteOnTeleport then saveConfig() end uiRefs.rebuildBoonListUI() end end).TextSize = 10
			end
			boonScroll.CanvasSize = UDim2.fromOffset(0, #list * (boonRowH + 3) + 10)
		end
		createPrimaryButton(boonsCard, "Reset Default Order", UDim2.new(1,-138,0,4), UDim2.fromOffset(130,24), THEME.control, function() state.boonPriority=getDefaultBoonPriority() if state.autoExecuteOnTeleport then saveConfig() end uiRefs.rebuildBoonListUI() end)
	end

	do
		local svL, svR = createCard(svV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(svV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
		createDropdown({ parent=svL, title="Return To", pos=UDim2.fromOffset(8,10), size=UDim2.new(1,-16,0,30), multi=false, stateKey="returnServerMode", getItems=function() return CHOICES.RETURN_SERVER_MODE end, getDisplayText=function() for _,c in ipairs(CHOICES.RETURN_SERVER_MODE) do if c.value==state.returnServerMode then return c.label end end return "Lobby (Normal)" end })
		createToggleRow(svL, "Join On Raid Cooldown", UDim2.fromOffset(8,46), UDim2.new(1,-16,0,30), state.autoReturnPostRun, THEME.green, function(v) state.autoReturnPostRun=v end)
		createPrimaryButton(svL, "Save Current Server as Private", UDim2.fromOffset(8,84), UDim2.new(1,-16,0,30), THEME.accent, function() local okEx, exName = pcall(function() return type(identifyexecutor) == "function" and identifyexecutor() or "" end) local isX = (okEx and tostring(exName):lower():find("xeno") ~= nil) state.savedServerPlaceId=game.PlaceId state.savedServerJobId=game.JobId state.savedServerIsPrivate=(not isX) and (game.PrivateServerId~="" or game.PrivateServerOwnerId~=0) or false state.customReturnFailed=false state.customReturnPending=false saveConfig() statusBadge.Text="  Saved current server!" end)
		createPrimaryButton(svL, "Return to Picked Server Now", UDim2.fromOffset(8,120), UDim2.new(1,-16,0,30), THEME.green, function() state.customReturnFailed=false state.customReturnPending=false state.lastReturnAttempt=0 if not returnToCustomServer(statusBadge) then statusBadge.Text="  No custom server saved" end end)
		createPrimaryButton(svL, "Join Emptiest Server Now", UDim2.fromOffset(8,156), UDim2.new(1,-16,0,30), THEME.purple, function() task.spawn(function() local gmNow=workspace:GetAttribute("GamemodeId") or "overworld" local pid=(gmNow=="overworld") and game.PlaceId or (state.preRunPlaceId>0 and state.preRunPlaceId or state.savedServerPlaceId) if not teleportToEmptiestServer(pid, statusBadge, false) then statusBadge.Text="  No emptier public server found" end end) end)
		uiRefs.serverInfoLbl = mkLbl(svR, UDim2.fromOffset(10,10), UDim2.new(1,-20,1,-20), "Current Job: -\nPre-Run Job: -\nSaved Private: -", Color3.fromRGB(147,197,253), 11, true, Enum.Font.Code)
	end

	local scL, scR = createCard(scV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(scV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	createToggleRow(scL, "Auto Abilities", UDim2.fromOffset(8,10), UDim2.new(1,-16,0,32), state.autoAbilities, THEME.green, function(v) state.autoAbilities=v end)
	uiRefs.abilitySlotDropdown = createDropdown({
		parent=scL, title="Ability Slots", pos=UDim2.fromOffset(8,48), size=UDim2.new(1,-16,0,28), multi=true,
		getItems=getAbilitySlotChoices, isSelected=function(v) return state.abilitySlots[v]==true end,
		onToggle=function(v) state.abilitySlots[v]=not(state.abilitySlots[v]==true) end,
		onSelectAll=function() for i=1,10 do state.abilitySlots[i]=true end end, onClear=function() for i=1,10 do state.abilitySlots[i]=false end end,
		getDisplayText=function() local t={} for i=1,10 do if state.abilitySlots[i] then table.insert(t,tostring(i)) end end return #t==0 and "None" or (#t==10 and "All (1-10)" or table.concat(t,",")) end,
	})
	createDropdown({ parent=scL, title="Cast Delay", pos=UDim2.fromOffset(8,82), size=UDim2.new(1,-16,0,28), multi=false, stateKey="abilityInterval", getItems=function() return CHOICES.ABILITY_INTERVAL end, getDisplayText=function() return string.format("%.2fs", state.abilityInterval) end })
	createToggleRow(scL, "Minimal Cast (Save Skills)", UDim2.fromOffset(8,116), UDim2.new(1,-16,0,30), state.smartBudgetCast, THEME.purple, function(v) state.smartBudgetCast=v end)
	createDropdown({ parent=scL, title="Basic Finish", pos=UDim2.fromOffset(8,152), size=UDim2.new(1,-16,0,28), multi=false, stateKey="smartBudgetBasicHits", getItems=function() return { {label="0 Hits (Pure Skill)",value=0},{label="1 Hit",value=1},{label="2 Hits (Recommended)",value=2},{label="3 Hits",value=3},{label="4 Hits",value=4} } end, getDisplayText=function() return tostring(state.smartBudgetBasicHits or 2).." Hits" end })
	mkLbl(scL, UDim2.fromOffset(10,186), UDim2.new(1,-20,1,-192), "Minimal Cast reads mob pack HP & each hero's exact skill/basic damage to cast the fewest skills needed.", Color3.fromRGB(147,197,253), 11, true)

	createToggleRow(scR, "Smart Cast (Shield Mode)", UDim2.fromOffset(8,10), UDim2.new(1,-16,0,32), state.smartCastEnabled, THEME.amber, function(v) state.smartCastEnabled=v end)
	uiRefs.shieldBreakDropdown = createDropdown({
		parent=scR, title="Break Shield", pos=UDim2.fromOffset(8,48), size=UDim2.new(1,-16,0,28), multi=true,
		getItems=getAbilitySlotChoices, isSelected=function(v) return state.shieldBreakSlots[v]==true end,
		onToggle=function(v) state.shieldBreakSlots[v]=not(state.shieldBreakSlots[v]==true) end,
		onSelectAll=function() for i=1,10 do state.shieldBreakSlots[i]=true end end, onClear=function() for i=1,10 do state.shieldBreakSlots[i]=false end end,
		getDisplayText=function() local t={} for i=1,10 do if state.shieldBreakSlots[i] then table.insert(t,tostring(i)) end end return #t==0 and "None" or (#t==10 and "All (1-10)" or table.concat(t,",")) end,
	})
	uiRefs.shieldBrokenDropdown = createDropdown({
		parent=scR, title="After Break", pos=UDim2.fromOffset(8,82), size=UDim2.new(1,-16,0,28), multi=true,
		getItems=getAbilitySlotChoices, isSelected=function(v) return state.shieldBrokenSlots[v]==true end,
		onToggle=function(v) state.shieldBrokenSlots[v]=not(state.shieldBrokenSlots[v]==true) end,
		onSelectAll=function() for i=1,10 do state.shieldBrokenSlots[i]=true end end, onClear=function() for i=1,10 do state.shieldBrokenSlots[i]=false end end,
		getDisplayText=function() local t={} for i=1,10 do if state.shieldBrokenSlots[i] then table.insert(t,tostring(i)) end end return #t==0 and "None" or (#t==10 and "All (1-10)" or table.concat(t,",")) end,
	})
	mkLbl(scR, UDim2.fromOffset(10,118), UDim2.new(1,-20,1,-126), "When Smart Cast is ON:\n• Enemy has Shield/Guard -> casts Break Shield slots.\n• Shield broken (or no shield) -> casts After Break slots.", Color3.fromRGB(147,197,253), 11, true)

	do
		local cfgL, cfgR = createCard(gV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true), createCard(gV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
		createToggleRow(cfgL, "Auto Execute on Teleport", UDim2.fromOffset(8,10), UDim2.new(1,-16,0,34), state.autoExecuteOnTeleport, THEME.green, function(v) state.autoExecuteOnTeleport=v syncAutoExecuteSetup() statusBadge.Text = v and "  Auto-Execute Enabled" or "  Auto-Execute Disabled" end)
		createPrimaryButton(cfgL, "Save All Settings Now", UDim2.fromOffset(8,52), UDim2.new(1,-16,0,30), THEME.accent, function() local ok,err=saveConfig() statusBadge.Text = ok and "  Config saved!" or ("  Save error: "..tostring(err)) end)
		createPrimaryButton(cfgL, "Queue Teleport Reload Now", UDim2.fromOffset(8,88), UDim2.new(1,-16,0,30), THEME.control, function() statusBadge.Text = queueTeleportReload() and "  Queued reload!" or "  queue_on_teleport unavailable" end)
		createDropdown({ parent=cfgL, title="UI Scale", pos=UDim2.fromOffset(8,124), size=UDim2.new(1,-16,0,28), multi=false, stateKey="uiScale", getItems=function() return CHOICES.UI_SCALE end, getDisplayText=function() local s = tonumber(state.uiScale) or 0 return s <= 0 and "Auto (Fit)" or (math.floor(s * 100 + 0.5) .. "%") end, onToggle=function(v) state.uiScale = v if state.updateUiScale then state.updateUiScale() end saveConfig() end })
		mkLbl(cfgL, UDim2.fromOffset(10,160), UDim2.new(1,-20,0,18), "Share / Import Full Config (JSON):", THEME.text, 11, false, Enum.Font.GothamBold)
		local cfgBox = Instance.new("TextBox", cfgL)
		cfgBox.Position, cfgBox.Size, cfgBox.BackgroundColor3, cfgBox.BackgroundTransparency, cfgBox.TextColor3 = UDim2.fromOffset(8,180), UDim2.new(1,-16,0,62), THEME.bg, 0.34, THEME.text
		cfgBox.PlaceholderText, cfgBox.PlaceholderColor3, cfgBox.Text, cfgBox.Font, cfgBox.TextSize = "Paste shared config JSON here...", THEME.muted, "", Enum.Font.Code, 10
		cfgBox.MultiLine, cfgBox.ClearTextOnFocus, cfgBox.TextWrapped, cfgBox.TextXAlignment, cfgBox.TextYAlignment = true, false, true, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
		addCorner(cfgBox, 7) addStroke(cfgBox, THEME.border, 0.90)
		createPrimaryButton(cfgL, "Export / Copy", UDim2.fromOffset(8,248), UDim2.new(0.5,-10,0,28), THEME.accent, function()
			local json = state.exportConfigJson()
			if json then
				cfgBox.Text = json
				local clip = setclipboard or toclipboard
				if type(clip) == "function" then pcall(clip, json) end
				statusBadge.Text = type(clip) == "function" and "  Full config copied!" or "  Full config exported!"
			end
		end)
		createPrimaryButton(cfgL, "Import & Apply", UDim2.new(0.5,2,0,248), UDim2.new(0.5,-10,0,28), THEME.green, function()
			local ok, err = state.importConfigJson(cfgBox.Text)
			if ok then
				if state.updateUiScale then state.updateUiScale() end
				if uiRefs.rebuildTaskPriorityUI then uiRefs.rebuildTaskPriorityUI() end
				if uiRefs.rebuildRaidMapListUI then uiRefs.rebuildRaidMapListUI() end
				if uiRefs.rebuildBoonListUI then uiRefs.rebuildBoonListUI() end
				if uiRefs.rebuildMerchantOffersUI then uiRefs.rebuildMerchantOffersUI() end
				if updateLiveLabels then updateLiveLabels() end
				statusBadge.Text = "  Config imported & saved!"
			else
				statusBadge.Text = "  Import failed: " .. tostring(err)
			end
		end)
		mkLbl(cfgL, UDim2.fromOffset(8,282), UDim2.new(1,-16,0,8), "", THEME.muted, 10)
		mkLbl(cfgR, UDim2.fromOffset(10,6), UDim2.new(1,-20,0,22), "Task Priority (Drag rows to reorder, #1 = Top)", THEME.muted, 11, false, Enum.Font.GothamSemibold)
		uiRefs.taskScroll = Instance.new("ScrollingFrame", cfgR)
		uiRefs.taskScroll.Position, uiRefs.taskScroll.Size, uiRefs.taskScroll.BackgroundColor3, uiRefs.taskScroll.BackgroundTransparency, uiRefs.taskScroll.BorderSizePixel, uiRefs.taskScroll.ScrollBarThickness, uiRefs.taskScroll.CanvasSize = UDim2.fromOffset(8,30), UDim2.new(1,-16,1,-38), THEME.bg, 0.36, 0, 4, UDim2.fromOffset(0,0) addCorner(uiRefs.taskScroll, 8) addStroke(uiRefs.taskScroll, THEME.border, 0.90)
	end
	uiRefs.taskRowWidgets = {}
	uiRefs.refreshTaskPriorityStatus = function()
		for tid, w in pairs(uiRefs.taskRowWidgets or {}) do
			local on = state[tid] == true
			if w.hnd and w.hnd.Parent then w.hnd.TextColor3 = on and THEME.green or THEME.text end
			if w.stLbl and w.stLbl.Parent then
				w.stLbl.Text = on and "ON" or "OFF"
				w.stLbl.TextColor3 = on and THEME.green or THEME.muted
			end
		end
	end
	uiRefs.rebuildTaskPriorityUI = function()
		local sc = uiRefs.taskScroll
		for _, c in ipairs(sc:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		uiRefs.taskRowWidgets = {}
		local list, rowH = state.taskPriority, 28
		for idx, tid in ipairs(list) do
			local row = Instance.new("Frame", sc)
			row.Position, row.Size, row.BackgroundColor3, row.BorderSizePixel = UDim2.fromOffset(4, (idx-1)*(rowH+4)+4), UDim2.new(1,-12,0,rowH), THEME.control, 0 addCorner(row, 6)
			local lbl = (state.TASK_META and state.TASK_META[tid]) or tid
			local hnd = Instance.new("TextButton", row)
			hnd.Size, hnd.BackgroundTransparency, hnd.Text, hnd.TextColor3, hnd.Font, hnd.TextSize, hnd.TextXAlignment =
				UDim2.new(1,-44,1,0), 1, string.format("  ::  #%d  %s", idx, lbl), state[tid] and THEME.green or THEME.text, Enum.Font.GothamSemibold, 11, Enum.TextXAlignment.Left
			local stLbl = mkLbl(row, UDim2.new(1,-42,0,0), UDim2.fromOffset(38,rowH), state[tid] and "ON" or "OFF", state[tid] and THEME.green or THEME.muted, 10, false, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
			uiRefs.taskRowWidgets[tid] = { hnd = hnd, stLbl = stLbl }
			hnd.InputBegan:Connect(function(inp)
				if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
				local stI, curI, done = idx, idx, false row.BackgroundColor3 = THEME.accent row.ZIndex = 20
				sc.ScrollingEnabled = false
				local mc, ec, stc
				local function finishDrag()
					if done then return end
					done = true
					if mc then mc:Disconnect() end
					if ec then ec:Disconnect() end
					if stc then stc:Disconnect() end
					sc.ScrollingEnabled = true
					if curI ~= stI then local mv = table.remove(list, stI) table.insert(list, curI, mv) saveConfig() end
					uiRefs.rebuildTaskPriorityUI()
				end
				mc = UserInputService.InputChanged:Connect(function(mi)
					if mi == inp and (mi.UserInputType == Enum.UserInputType.MouseMovement or mi.UserInputType == Enum.UserInputType.Touch) then
						local relY = ((mi.Position.Y - sc.AbsolutePosition.Y) / math.max(mainScale.Scale, 0.38)) + sc.CanvasPosition.Y
						local ni = math.clamp(math.floor(relY / (rowH + 4)) + 1, 1, #list)
						if ni ~= curI then curI = ni row.Position = UDim2.fromOffset(4, (curI - 1) * (rowH + 4) + 4) end
					end
				end)
				ec = UserInputService.InputEnded:Connect(function(ei)
					if ei == inp and (ei.UserInputType == Enum.UserInputType.MouseButton1 or ei.UserInputType == Enum.UserInputType.Touch) then
						finishDrag()
					end
				end)
				stc = inp:GetPropertyChangedSignal("UserInputState"):Connect(function()
					if inp.UserInputState == Enum.UserInputState.End or inp.UserInputState == Enum.UserInputState.Cancel then
						finishDrag()
					end
				end)
			end)
		end
		sc.CanvasSize = UDim2.fromOffset(0, #list * (rowH + 4) + 8)
	end
	uiRefs.rebuildTaskPriorityUI()

	local afkL, afkR = createCard(aV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(aV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	createToggleRow(afkL, "Black Screen (Disable 3D Render)", UDim2.fromOffset(8,10), UDim2.new(1,-16,0,34), state.afkBlackScreen, THEME.green, function(v)
		state.afkBlackScreen = v
		state.applyAfkBlackScreen(v)
		saveConfig()
		statusBadge.Text = v and "  AFK Black Screen: ON" or "  AFK Black Screen: OFF"
	end)
	createPrimaryButton(afkL, "Reset AFK Stats", UDim2.fromOffset(8,52), UDim2.new(1,-16,0,30), THEME.red, function()
		state.resetAfkStats()
		statusBadge.Text = "  AFK Stats Reset!"
	end)
	mkLbl(afkL, UDim2.fromOffset(10,92), UDim2.new(1,-20,1,-100), "Disables 3D rendering and hides game UIs while keeping Zck Hub & AFK stats visible to save CPU/GPU across multiple Roblox tabs.\n\nAFK time and farmed Gems / Gold / Raid Medals stay saved across server hops & teleports.", THEME.muted, 11, true)
	uiRefs.afkBotSummaryLbl = mkLbl(afkR, UDim2.fromOffset(12,12), UDim2.new(1,-24,1,-24), "AFK Time: 00:00:00\nGems Farmed: +0\nGold Farmed: +0\nRaid Medals: +0", Color3.fromRGB(147,197,253), 13, true, Enum.Font.GothamSemibold)

	uiRefs.afkBackdrop = Instance.new("Frame", screenGui)
	uiRefs.afkBackdrop.Name = "ZckAfkBlackBackdrop"
	uiRefs.afkBackdrop.Position = UDim2.fromOffset(0, -80)
	uiRefs.afkBackdrop.Size = UDim2.new(1, 0, 1, 160)
	uiRefs.afkBackdrop.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
	uiRefs.afkBackdrop.BackgroundTransparency = 0
	uiRefs.afkBackdrop.BorderSizePixel = 0
	uiRefs.afkBackdrop.Active = false
	uiRefs.afkBackdrop.Visible = false
	uiRefs.afkBackdrop.ZIndex = -5

	uiRefs.afkStatsHud = Instance.new("Frame", screenGui)
	uiRefs.afkStatsHud.Name = "ZckAfkStatsHud"
	uiRefs.afkStatsHud.Position = UDim2.new(0, 18, 1, -134)
	uiRefs.afkStatsHud.Size = UDim2.fromOffset(270, 116)
	uiRefs.afkStatsHud.BackgroundTransparency = 1
	uiRefs.afkStatsHud.Visible = false
	uiRefs.afkStatsHud.ZIndex = 10
	uiRefs.afkStatsHudLbl = mkLbl(uiRefs.afkStatsHud, UDim2.fromOffset(0,0), UDim2.new(1,0,1,0), "AFK Time: 00:00:00\nGems: +0\nGold: +0\nRaid Medals: +0", THEME.text, 15, true, Enum.Font.GothamBold)
	uiRefs.afkStatsHudLbl.TextStrokeTransparency = 0.25

	local function fmtCommas(n)
		local s = tostring(math.floor(tonumber(n) or 0))
		while true do
			local ns, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
			s = ns
			if k == 0 then break end
		end
		return s
	end

	function state.applyAfkBlackScreen(enabled)
		local rs = game:GetService("RunService")
		if enabled then
			pcall(function() rs:Set3dRenderingEnabled(false) end)
			state.afkLastTickAt = os.clock()
			if PlayerGui then
				for _, g in ipairs(PlayerGui:GetChildren()) do
					if g:IsA("ScreenGui") and g ~= screenGui and g.Enabled then
						state.afkHiddenGuis[g] = true
						g.Enabled = false
					end
				end
			end
			if uiRefs.afkBackdrop then uiRefs.afkBackdrop.Visible = true end
			if uiRefs.afkStatsHud then uiRefs.afkStatsHud.Visible = true end
		else
			pcall(function() rs:Set3dRenderingEnabled(true) end)
			for g in pairs(state.afkHiddenGuis or {}) do
				if g and g.Parent and g:IsA("ScreenGui") then
					pcall(function() g.Enabled = true end)
				end
			end
			state.afkHiddenGuis = {}
			if uiRefs.afkBackdrop then uiRefs.afkBackdrop.Visible = false end
			if uiRefs.afkStatsHud then uiRefs.afkStatsHud.Visible = false end
		end
	end

	function state.resetAfkStats()
		state.afkSessionSeconds = 0
		state.afkEarnedGems = 0
		state.afkEarnedGold = 0
		state.afkEarnedMedals = 0
		local snap = getDataSnapshot()
		local it = snap and snap.Items or {}
		state.afkLastGems = tonumber(it.gems) or 0
		state.afkLastGold = tonumber(it.gold) or 0
		state.afkLastMedals = tonumber(it.raid_medal) or 0
		state.afkLastTickAt = os.clock()
		saveConfig()
		if state.updateAfkStats then state.updateAfkStats() end
	end

	function state.updateAfkStats()
		local now = os.clock()
		local dt = (state.afkLastTickAt and state.afkLastTickAt > 0) and math.clamp(now - state.afkLastTickAt, 0, 5) or 0
		state.afkLastTickAt = now
		if state.afkBlackScreen then
			state.afkSessionSeconds = (state.afkSessionSeconds or 0) + dt
			if PlayerGui then
				for _, g in ipairs(PlayerGui:GetChildren()) do
					if g:IsA("ScreenGui") and g ~= screenGui and g.Enabled then
						state.afkHiddenGuis[g] = true
						g.Enabled = false
					end
				end
			end
		end
		local snap = getDataSnapshot()
		if snap and snap.Items then
			local it = snap.Items
			local g, gd, rm = tonumber(it.gems) or 0, tonumber(it.gold) or 0, tonumber(it.raid_medal) or 0
			if state.afkBlackScreen then
				if state.afkLastGems ~= nil and g > state.afkLastGems then state.afkEarnedGems = (state.afkEarnedGems or 0) + (g - state.afkLastGems) end
				if state.afkLastGold ~= nil and gd > state.afkLastGold then state.afkEarnedGold = (state.afkEarnedGold or 0) + (gd - state.afkLastGold) end
				if state.afkLastMedals ~= nil and rm > state.afkLastMedals then state.afkEarnedMedals = (state.afkEarnedMedals or 0) + (rm - state.afkLastMedals) end
			end
			state.afkLastGems, state.afkLastGold, state.afkLastMedals = g, gd, rm
		end
		if state.afkBlackScreen and (now - (state.afkLastSaveAt or 0)) >= 5 then
			state.afkLastSaveAt = now
			saveConfig()
		end
		local sec = math.floor(state.afkSessionSeconds or 0)
		local tStr = string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
		local txt = string.format("AFK Time: %s\nGems: +%s\nGold: +%s\nRaid Medals: +%s",
			tStr, fmtCommas(state.afkEarnedGems), fmtCommas(state.afkEarnedGold), fmtCommas(state.afkEarnedMedals))
		if uiRefs.afkStatsHudLbl then uiRefs.afkStatsHudLbl.Text = txt end
		if uiRefs.afkBotSummaryLbl then uiRefs.afkBotSummaryLbl.Text = txt end
	end

	if state.afkBlackScreen then
		state.applyAfkBlackScreen(true)
	end

	local whL, whR = createCard(wV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(wV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	createToggleRow(whL, "Auto Send Webhook", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.webhookEnabled, THEME.green, function(v)
		state.webhookEnabled = v
		saveConfig()
		statusBadge.Text = v and "  Webhook Auto-Send: ON" or "  Webhook Auto-Send: OFF"
	end)
	createToggleRow(whL, "Report Raid Drops", UDim2.fromOffset(8,42), UDim2.new(1,-16,0,30), state.webhookRaidDrops, THEME.amber, function(v)
		state.webhookRaidDrops = v
		saveConfig()
		statusBadge.Text = v and "  Raid Drops Webhook: ON" or "  Raid Drops Webhook: OFF"
	end)
	mkLbl(whL, UDim2.fromOffset(10,76), UDim2.new(1,-20,0,16), "Discord Webhook URL:", THEME.text, 11, false, Enum.Font.GothamBold)
	local whBox = Instance.new("TextBox", whL)
	whBox.Position, whBox.Size, whBox.BackgroundColor3, whBox.BackgroundTransparency, whBox.TextColor3 = UDim2.fromOffset(8,94), UDim2.new(1,-16,0,46), THEME.bg, 0.34, THEME.text
	whBox.PlaceholderText, whBox.PlaceholderColor3, whBox.Text, whBox.Font, whBox.TextSize = "https://discord.com/api/webhooks/...", THEME.muted, tostring(state.webhookUrl or ""), Enum.Font.Code, 10
	whBox.MultiLine, whBox.ClearTextOnFocus, whBox.TextWrapped, whBox.TextXAlignment, whBox.TextYAlignment = true, false, true, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	addCorner(whBox, 8) addStroke(whBox, THEME.border, 0.90)
	whBox.FocusLost:Connect(function()
		state.webhookUrl = whBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		whBox.Text = state.webhookUrl
		saveConfig()
	end)
	createPrimaryButton(whL, "Save Webhook URL", UDim2.fromOffset(8,146), UDim2.new(0.5,-10,0,28), THEME.accent, function()
		state.webhookUrl = whBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		whBox.Text = state.webhookUrl
		saveConfig()
		statusBadge.Text = "  Webhook URL saved!"
	end)
	createPrimaryButton(whL, "Test Webhook Now", UDim2.new(0.5,2,0,146), UDim2.new(0.5,-10,0,28), THEME.green, function()
		state.webhookUrl = whBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		task.spawn(function() state.sendDiscordWebhook(true) end)
	end)
	mkLbl(whL, UDim2.fromOffset(10,184), UDim2.new(0.58,-10,0,26), "Custom Interval (mins):", THEME.muted, 11, false, Enum.Font.GothamSemibold)
	local whIntBox = Instance.new("TextBox", whL)
	whIntBox.Position, whIntBox.Size, whIntBox.BackgroundColor3, whIntBox.BackgroundTransparency, whIntBox.TextColor3 = UDim2.new(0.58,2,0,182), UDim2.new(0.42,-10,0,28), THEME.bg, 0.34, THEME.text
	local initMins = math.max(0.2, (tonumber(state.webhookInterval) or 300) / 60)
	whIntBox.PlaceholderText, whIntBox.PlaceholderColor3, whIntBox.Text, whIntBox.Font, whIntBox.TextSize = "e.g. 5", THEME.muted, (initMins % 1 == 0 and tostring(math.floor(initMins)) or string.format("%.1f", initMins)), Enum.Font.GothamSemibold, 11
	whIntBox.ClearTextOnFocus = false
	addCorner(whIntBox, 6) addStroke(whIntBox, THEME.border, 0.90)
	whIntBox.FocusLost:Connect(function()
		local m = tonumber(whIntBox.Text)
		if not m or m < 0.2 then m = 5 end
		state.webhookInterval = math.max(10, math.floor(m * 60 + 0.5))
		local showM = state.webhookInterval / 60
		whIntBox.Text = (showM % 1 == 0) and tostring(math.floor(showM)) or string.format("%.1f", showM)
		saveConfig()
		statusBadge.Text = "  Webhook interval: " .. whIntBox.Text .. "m"
	end)
	uiRefs.webhookStatusLbl = mkLbl(whR, UDim2.fromOffset(12,12), UDim2.new(1,-24,1,-24), "Webhook: OFF\nNext Send: -\nLast Status: Ready", Color3.fromRGB(147,197,253), 12, true, Enum.Font.GothamSemibold)

	function state._fmtDropSummary(tbl)
		if type(tbl) ~= "table" then return "None" end
		local lines = {}
		for k, v in pairs(tbl) do
			table.insert(lines, string.format("• **%s**: +%s", tostring(k), fmtCommas(v)))
		end
		table.sort(lines)
		return #lines > 0 and table.concat(lines, "\n") or "None"
	end

	function state._postDiscordEmbed(title, color, fields, statusMsgOk, isStatusReport)
		if state.webhookSending then return false end
		local url = tostring(state.webhookUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if not url:match("^https?://") then
			state.webhookLastStatus = "Invalid URL"
			if statusMsgOk and state.restoreIdentity then state.restoreIdentity() statusBadge.Text = "  Webhook: Invalid URL" end
			return false
		end
		local reqFn = request or http_request or (syn and syn.request) or (http and http.request)
		if type(reqFn) ~= "function" then
			state.webhookLastStatus = "No HTTP request API"
			if statusMsgOk and state.restoreIdentity then state.restoreIdentity() statusBadge.Text = "  Webhook: HTTP unsupported" end
			return false
		end
		state.webhookSending = true
		local payload = {
			username = "Zck Hub | ACX",
			embeds = {
				{
					title = title,
					color = color,
					fields = fields,
					footer = { text = os.date("Zck Hub • %Y-%m-%d %H:%M:%S") },
				}
			}
		}
		local okEnc, body = pcall(HttpService.JSONEncode, HttpService, payload)
		local okReq, res = false, nil
		if okEnc and type(body) == "string" then
			okReq, res = pcall(reqFn, { Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
		end
		state.webhookSending = false
		if state.restoreIdentity then state.restoreIdentity() end
		local code = type(res) == "table" and tonumber(res.StatusCode or res.Status) or nil
		if okReq and (code == nil or (code >= 200 and code < 300)) then
			if isStatusReport then state.lastWebhookUnix = os.time() end
			state.webhookLastStatus = "Sent OK (" .. os.date("%H:%M:%S") .. ")"
			saveConfig()
			if statusBadge and statusMsgOk then pcall(function() statusBadge.Text = statusMsgOk end) end
			return true
		else
			state.webhookLastStatus = "Error " .. tostring(code or res or "failed")
			return false
		end
	end

	function state.sendRaidDropsWebhook(runDrops, outcome)
		local raidTxt = tostring(state.raidBaseId or "Raid")
		local fields = {
			{ name = "Player", value = tostring(LocalPlayer.Name), inline = true },
			{ name = "Raid / Outcome", value = string.format("%s (Tier %s • %s)", raidTxt, tostring(state.raidTier or 1), tostring(outcome or "Cleared")), inline = true },
			{ name = "Items Dropped", value = state._fmtDropSummary(runDrops), inline = false },
		}
		return state._postDiscordEmbed("Anime Champions X — Raid Drops", 3066993, fields, "  Raid drops webhook sent!", false)
	end

	function state.sendDiscordWebhook(isTest)
		local snap = getDataSnapshot()
		local it = (snap and snap.Items) or {}
		local sec = math.floor(state.afkSessionSeconds or 0)
		local tStr = string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
		local fields = {
			{ name = "Player", value = tostring(LocalPlayer.Name), inline = true },
			{ name = "World / Mode", value = string.format("%s (%s)", tostring(LocalPlayer:GetAttribute("OverworldWorldId") or "-"), tostring(workspace:GetAttribute("GamemodeId") or "overworld")), inline = true },
			{ name = "Gems", value = fmtCommas(it.gems or 0), inline = true },
			{ name = "Gold", value = fmtCommas(it.gold or 0), inline = true },
			{ name = "Raid Medals", value = fmtCommas(it.raid_medal or 0), inline = true },
			{ name = "Trait Tokens", value = fmtCommas(it.trait_tokens or 0), inline = true },
			{ name = "AFK Time", value = tStr, inline = true },
			{ name = "AFK Farmed", value = string.format("+%s Gems | +%s Gold | +%s Medals", fmtCommas(state.afkEarnedGems), fmtCommas(state.afkEarnedGold), fmtCommas(state.afkEarnedMedals)), inline = false },
			{ name = "Raid Drops (Session)", value = state._fmtDropSummary(state.raidSessionDrops), inline = false },
		}
		return state._postDiscordEmbed(
			isTest and "Anime Champions X — Webhook Test" or "Anime Champions X — 5m Status Report",
			693759,
			fields,
			isTest and "  Webhook test sent!" or "  Webhook 5m report sent!",
			true
		)
	end
end)()

-- Live Refresh & Controls
;(function()
local mainFrame, contentRoot, sidebar, header, screenGui, mainScale = ui.mainFrame, ui.contentRoot, ui.sidebar, ui.header, ui.screenGui, ui.mainScale
local closeBtn, minBtn, glassBtn, mobileToggleBtn = ui.closeBtn, ui.minBtn, ui.glassBtn, ui.mobileToggleBtn
local closeActiveDropdown, uiTween, WINDOW_W, WINDOW_H = ui.closeActiveDropdown, ui.uiTween, ui.WINDOW_W, ui.WINDOW_H
updateLiveLabels = function()
	if state.updateAfkStats then state.updateAfkStats() end
	if not (mainFrame.Visible and contentRoot.Visible) then return end
	if state.activeTab == "Event" then
		uiRefs.eventStatus.Text = state.eventOverview()
		uiRefs.stormStatus.Text = state.stormOverview()
		uiRefs.eventTeleport.Text = state.autoExecuteOnTeleport and "" or "Enable Auto Execute on Teleport in Config to continue across servers."
	end
	uiRefs.farmWorldDropdown.refresh() uiRefs.questMapDropdown.refresh() uiRefs.bossWorldDropdown.refresh() uiRefs.enemyDropdown.refresh()
	uiRefs.questlineDropdown.refresh() uiRefs.abilitySlotDropdown.refresh() uiRefs.shieldBreakDropdown.refresh() uiRefs.shieldBrokenDropdown.refresh() uiRefs.bannerDropdown.refresh() uiRefs.stopTargetDropdown.refresh() uiRefs.unitDrop.refresh() uiRefs.traitUnitDrop.refresh()
	if uiRefs.refreshTaskPriorityStatus then uiRefs.refreshTaskPriorityStatus() end
	if uiRefs.webhookStatusLbl then
		local whInt = math.max(10, tonumber(state.webhookInterval) or 300)
		local remWh = math.max(0, whInt - (os.time() - (tonumber(state.lastWebhookUnix) or 0)))
		uiRefs.webhookStatusLbl.Text = string.format(
			"Auto Send: %s\nNext Send: %s\nLast Status: %s\n\nIncludes:\n• Player, World & Gamemode\n• Gems, Gold, Raid Medals, Tokens\n• AFK Time & Farmed Totals",
			state.webhookEnabled and "ON" or "OFF",
			state.webhookEnabled and string.format("%d:%02d", math.floor(remWh / 60), remWh % 60) or "-",
			tostring(state.webhookLastStatus or "Ready")
		)
	end
	local objs = parseQuestObjectives()
	uiRefs.questPreviewLbl.Text = #objs > 0 and ("Quest: " .. objs[1].text) or "Quest: (none detected)"
	local rem = state.bossCooldownEnd - os.clock()
	uiRefs.bossCooldownLabel.Text = rem > 0 and ("  Cooldown: " .. formatSeconds(rem)) or "  Cooldown: Ready!"
	uiRefs.bossCooldownLabel.TextColor3 = rem > 0 and Color3.fromRGB(240,185,95) or Color3.fromRGB(115,225,145)
	uiRefs.worldInfoLbl.Text = string.format("World: %s\nMode: %s\nPlaceId: %d", tostring(LocalPlayer:GetAttribute("OverworldWorldId") or "-"), tostring(workspace:GetAttribute("GamemodeId") or "overworld"), game.PlaceId)
	uiRefs.serverInfoLbl.Text = string.format("Current Place: %d\nCurrent Job: %s\n\nPre-Run Job: %s\n\nSaved Private: %s", game.PlaceId, game.JobId~="" and game.JobId:sub(1,16).."..." or "-", state.preRunJobId~="" and state.preRunJobId:sub(1,16).."..." or "-", state.savedServerJobId~="" and state.savedServerJobId:sub(1,16).."..." or "-")
	local snap = getDataSnapshot()
	if snap then
		local it = snap.Items or {}
		local cnt = 0 for _ in pairs(snap.Champions or {}) do cnt = cnt + 1 end
		uiRefs.summonGemsLbl.Text = string.format("Gems: %d | Units: %d", it.gems or 0, cnt)
		uiRefs.merchBalanceLbl.Text = state.getMerchantCostSummary()
		if uiRefs.unitStatInfoLbl then
			local sr, sl = it.stat_reroll or 0, it.stat_lock or 0
			local sUid = state.unitSelectedUid
			local ch = sUid and snap.Champions and snap.Champions[sUid]
			if ch then
				local nm = getChampionInfo(ch.id)
				local s1, s2, s3 = getChampStatGrades(ch)
				uiRefs.unitStatInfoLbl.Text = string.format("Stat Rerolls: %d | Locks: %d\n%s\nSTR: %s | SPI: %s | VIT: %s", sr, sl, nm, s1, s2, s3)
			else
				uiRefs.unitStatInfoLbl.Text = string.format("Stat Rerolls: %d | Locks: %d\nUnit: None selected", sr, sl)
			end
		end
		if uiRefs.unitTraitInfoLbl then
			local tok, hTok = it.trait_tokens or 0, it.holiday_trait_tokens or 0
			local tUid = state.traitUnitUid
			local ch = tUid and snap.Champions and snap.Champions[tUid]
			if ch then
				local nm = getChampionInfo(ch.id)
				local t1 = tostring(getChampTrait(ch, 1) or "None")
				local t2 = tostring(getChampTrait(ch, 2) or "None")
				uiRefs.unitTraitInfoLbl.Text = string.format("Tokens: %d | Holiday: %d\n%s\nSlot 1: %s\nSlot 2: %s", tok, hTok, nm, t1, t2)
			else
				uiRefs.unitTraitInfoLbl.Text = string.format("Tokens: %d | Holiday: %d\nTrait Unit: None selected", tok, hTok)
			end
		end
	end
	uiRefs.summonStartBtn.Text = "Fast Auto Summon: " .. (state.autoSummon and "ON" or "OFF")
	uiRefs.summonStartBtn.BackgroundColor3 = state.autoSummon and THEME.green or THEME.red
	if uiRefs.statRollBtn then
		uiRefs.statRollBtn.Text = "Auto Reroll Stats: " .. (state.autoStatReroll and "ON" or "OFF")
		uiRefs.statRollBtn.BackgroundColor3 = state.autoStatReroll and THEME.green or THEME.red
	end
	if uiRefs.traitRollBtn then
		uiRefs.traitRollBtn.Text = "Auto Roll Trait: " .. (state.autoTraitReroll and "ON" or "OFF")
		uiRefs.traitRollBtn.BackgroundColor3 = state.autoTraitReroll and THEME.green or THEME.red
	end
end

local minimized, highGlass = false, false
minBtn.MouseButton1Click:Connect(function()
	closeActiveDropdown() minimized = not minimized contentRoot.Visible = not minimized
	uiTween(mainFrame, 0.16, { Size = minimized and UDim2.fromOffset(WINDOW_W, 40) or UDim2.fromOffset(WINDOW_W, WINDOW_H) })
end)
glassBtn.MouseButton1Click:Connect(function()
	highGlass = not highGlass
	uiTween(mainFrame, 0.16, { BackgroundTransparency = highGlass and 0.30 or 0.16 })
	uiTween(sidebar, 0.16, { BackgroundTransparency = highGlass and 0.42 or 0.28 })
end)
local function shutdownHub(shouldRetreat)
	state.cancelEvent()
	closeActiveDropdown() state.running=false state.autoFarm=false state.fullAutoQuest=false state.autoGetQuests=false
	state.autoBoss=false state.autoSummon=false state.autoTraitReroll=false state.autoStatReroll=false state.autoEquipBestBase=false state.autoRaid=false state.autoStage=false state.autoTower=false state.autoDungeon=false state.autoDefense=false
	if state.stopDungeonMove then state.stopDungeonMove() end
	if state._dungeonPrevTeamSlot then
		pcall(state.switchToTeamSlot, state._dungeonPrevTeamSlot)
		state._dungeonPrevTeamSlot = nil
	end
	if state.applyAfkBlackScreen then state.applyAfkBlackScreen(false) end
	cancelActiveTween() if shouldRetreat then retreatUnits() end for _, c in ipairs(state.connections) do pcall(function() c:Disconnect() end) end pcall(function() screenGui:Destroy() end)
end
do
	local env = (getgenv and getgenv()) or _G
	env.__ACX_SHUTDOWN = function() shutdownHub(false) end
end
closeBtn.MouseButton1Click:Connect(function() shutdownHub(true) end)
table.insert(state.connections, UserInputService.InputBegan:Connect(function(inp, gpe)
	if not gpe and inp.KeyCode == Enum.KeyCode.RightShift then
		closeActiveDropdown()
		mainFrame.Visible = not mainFrame.Visible
	end
end))
do
	local pDrag, pMoved, pStart, pPos, dragInput = false, false, nil, nil, nil
	table.insert(state.connections, mobileToggleBtn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			pDrag = true pMoved = false pStart = i.Position pPos = mobileToggleBtn.Position dragInput = i
		end
	end))
	table.insert(state.connections, UserInputService.InputChanged:Connect(function(i)
		if pDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or (i.UserInputType == Enum.UserInputType.Touch and i == dragInput)) then
			local d = i.Position - pStart
			if d.Magnitude > 12 then pMoved = true end
			local vp = screenGui.AbsoluteSize
			if vp and vp.X > 0 and vp.Y > 0 then
				local px = math.clamp(pPos.X.Scale * vp.X + pPos.X.Offset + d.X, 4, math.max(4, vp.X - 46))
				local py = math.clamp(pPos.Y.Scale * vp.Y + pPos.Y.Offset + d.Y, 4, math.max(4, vp.Y - 46))
				mobileToggleBtn.Position = UDim2.fromOffset(px, py)
			else
				mobileToggleBtn.Position = UDim2.new(pPos.X.Scale, pPos.X.Offset + d.X, pPos.Y.Scale, pPos.Y.Offset + d.Y)
			end
		end
	end))
	table.insert(state.connections, UserInputService.InputEnded:Connect(function(i)
		if pDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or (i.UserInputType == Enum.UserInputType.Touch and i == dragInput)) then
			pDrag = false dragInput = nil
			if not pMoved then closeActiveDropdown() mainFrame.Visible = not mainFrame.Visible end
		end
	end))
end
do
	local dragging, dStart, sPos, dragInput = false, nil, nil, nil
	table.insert(state.connections, header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			closeActiveDropdown() dragging = true dStart = i.Position sPos = mainFrame.Position dragInput = i
		end
	end))
	table.insert(state.connections, UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or (i.UserInputType == Enum.UserInputType.Touch and i == dragInput)) then
			local d = i.Position - dStart
			local vp = screenGui.AbsoluteSize
			if vp and vp.X > 0 and vp.Y > 0 then
				local sc = math.max(mainScale.Scale, 0.38)
				local hw = math.min((WINDOW_W * sc) * 0.5, vp.X * 0.5 - 8)
				local hh = math.min(((minimized and 40 or WINDOW_H) * sc) * 0.5, vp.Y * 0.5 - 8)
				local cx = math.clamp(sPos.X.Scale * vp.X + sPos.X.Offset + d.X, hw, math.max(hw, vp.X - hw))
				local cy = math.clamp(sPos.Y.Scale * vp.Y + sPos.Y.Offset + d.Y, hh, math.max(hh, vp.Y - hh))
				mainFrame.Position = UDim2.fromOffset(cx, cy)
			else
				mainFrame.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
			end
		end
	end))
	table.insert(state.connections, UserInputService.InputEnded:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or (i.UserInputType == Enum.UserInputType.Touch and i == dragInput)) then
			dragging = false dragInput = nil
		end
	end))
end
end)()
end

uiRefs.rebuildBoonListUI()
updateLiveLabels()
do
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	local cgEv = net and net:FindFirstChild("ChristmasGifts_Appeared")
	if cgEv and cgEv:IsA("RemoteEvent") then
		table.insert(state.connections, cgEv.OnClientEvent:Connect(function(areaId)
			state.christmasGiftArea = areaId
			state.lastChristmasGiftCheck = 0
		end))
	end
end

-- Fast Loop
function state.fastStep()
	if not state.running then return end
	if state.restoreIdentity then state.restoreIdentity() end
	if state.skipAnimation and state.autoSummon then dismissBannerCutsceneOverlay() end
	if state.towerAutoClaim then state.dismissResourcesGetPopup(statusBadge) end
	if state.autoSummon and (os.clock() - state.lastSummonTime) >= state.summonDelay then state.lastSummonTime = os.clock() runOneSummon(statusBadge) end
	if state.autoTraitReroll and not state._traitBusy and (os.clock() - state.lastTraitTime) >= 0.18 then
		state.lastTraitTime = os.clock()
		state._traitBusy = true
		task.spawn(function() pcall(runTraitRerollStep, statusBadge) state._traitBusy = false end)
	end
	if state.autoStatReroll and not state._statBusy and (os.clock() - state.lastStatTime) >= 0.25 then
		state.lastStatTime = os.clock()
		state._statBusy = true
		task.spawn(function() pcall(runStatRerollStep, statusBadge) state._statBusy = false end)
	end
	if state.autoEquipBestBase and (os.clock() - state.lastEquipCheck) >= 3.0 then state.lastEquipCheck = os.clock() equipBestBaseStatsAction(statusBadge, true) end
	if state.autoBuyMerchants and (os.clock() - state.lastMerchantCheck) >= 5.0 then state.lastMerchantCheck = os.clock() runAutoBuyMerchants(statusBadge, false) end
	if state.autoClaimRewards and (os.clock() - state.lastRewardCheck) >= 6.0 then state.lastRewardCheck = os.clock() runAutoClaimRewards(statusBadge, false) end
	if state.autoFrozenHearts and (os.clock() - (state.lastFrozenHeartCheck or 0)) >= 8.0 then state.lastFrozenHeartCheck = os.clock() state.runUseFrozenHearts(statusBadge, false) end
end
task.spawn(function()
	while state.running do
		local okF, errF = xpcall(state.fastStep, debug.traceback)
		if not okF then warn("[ACX FastLoop]", errF) task.wait(0.5) end
		task.wait((state.autoSummon or state.autoTraitReroll or state.autoStatReroll) and 0.05 or 0.25)
	end
end)

-- Auto Defense (solo): queues a run, picks cards/boons, posts guards on every lane, prioritizes gem chests, calls waves, fights, votes retry.
do
	local net = ReplicatedStorage:FindFirstChild("Network") or ReplicatedStorage:WaitForChild("Network", 5)
	if net then
		local dr = net:FindFirstChild("Defense_Reserves")
		if dr and dr:IsA("RemoteEvent") then
			table.insert(state.connections, dr.OnClientEvent:Connect(function(reserves, runId)
				state._defenseRunId = runId
				state._defenseReserves = type(reserves) == "table" and reserves or {}
				state._defensePosts = {}
				state._defenseAssignAt = {}
			end))
		end
		local dp = net:FindFirstChild("Defense_Posts")
		if dp and dp:IsA("RemoteEvent") then
			table.insert(state.connections, dp.OnClientEvent:Connect(function(posts)
				state._defensePosts = type(posts) == "table" and posts or {}
			end))
		end
		local rr = net:FindFirstChild("Gamemode_RunReset")
		if rr and rr:IsA("RemoteEvent") then
			table.insert(state.connections, rr.OnClientEvent:Connect(function(runId)
				if state._defenseRunId ~= runId then
					state._defenseRunId = nil
					state._defenseReserves = {}
					state._defensePosts = {}
					state._defenseAssignAt = {}
				end
			end))
		end
	end

	local function fire(name, ...)
		local n = ReplicatedStorage:FindFirstChild("Network")
		local r = n and n:FindFirstChild(name)
		if r then pcall(function(...) r:FireServer(...) end, ...) end
	end

	local function pickDefenseCardStep()
		if not state.defenseAutoPickCards then return false end
		if (os.clock() - (state._defensePickAt or 0)) < 0.75 then return false end
		local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
		local uig = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientUIService") and ClientServices.ClientUIService:FindFirstChild("UIGlobals"))
		local offer = (Fu and Fu.peek and uig and uig.DefenseOffer) and Fu.peek(uig.DefenseOffer) or nil
		if type(offer) ~= "table" or offer.chosen or type(offer.choices) ~= "table" or #offer.choices == 0 then
			return false
		end
		local prio = { "might", "frenzy", "finisher", "reinforcements" }
		if state.defenseAutoBestCards then
			local postedCount = 0
			for _ in pairs(state._defensePosts or {}) do postedCount = postedCount + 1 end
			local capacity = 2
			local DefenseBoons = safeRequire(Config and Config:FindFirstChild("DefenseMode") and Config.DefenseMode:FindFirstChild("Boons"))
			local taken = (Fu and Fu.peek and uig and uig.DefenseCardsTaken) and Fu.peek(uig.DefenseCardsTaken) or {}
			if DefenseBoons and DefenseBoons.capacity then
				local okCapacity, value = pcall(DefenseBoons.capacity, taken)
				if okCapacity and tonumber(value) then capacity = tonumber(value) end
			end
			if state.defenseAutoPostGuards and postedCount < math.min(capacity, 3) then
				prio = { "reinforcements", "might", "frenzy", "finisher" }
			end
		end
		local choiceById = {}
		for _, choice in ipairs(offer.choices) do
			local choiceId = getChoiceId(choice)
			if choiceId ~= nil then choiceById[string.lower(tostring(choiceId))] = choiceId end
		end
		local chosen = getChoiceId(offer.choices[1])
		for _, want in ipairs(prio) do
			local candidate = choiceById[string.lower(want)]
			if candidate then chosen = candidate break end
		end
		if chosen and offer.runId and offer.wave then
			state._defensePickAt = os.clock()
			fire("Defense_PickCard", offer.runId, offer.wave, chosen)
			statusBadge.Text = "  Defense: Picked card (" .. tostring(chosen) .. ")"
			if state.restoreIdentity then state.restoreIdentity() end
			return true
		end
		return false
	end

	local function postDefenseGuardsStep()
		if not state.defenseAutoPostGuards then return end
		local runId = state._defenseRunId
		local reserves = state._defenseReserves
		if not runId or type(reserves) ~= "table" or #reserves == 0 then return end
		local posts = type(state._defensePosts) == "table" and state._defensePosts or {}
		local Outposts = safeRequire(Config and Config:FindFirstChild("DefenseMode") and Config.DefenseMode:FindFirstChild("Outposts"))
		local DefenseBoons = safeRequire(Config and Config:FindFirstChild("DefenseMode") and Config.DefenseMode:FindFirstChild("Boons"))
		local lanes = (Outposts and Outposts.LANES) or { "left", "center", "right" }
		local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
		local uig = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientUIService") and ClientServices.ClientUIService:FindFirstChild("UIGlobals"))
		local taken = (Fu and Fu.peek and uig and uig.DefenseCardsTaken) and Fu.peek(uig.DefenseCardsTaken) or {}
		local cap = (DefenseBoons and DefenseBoons.capacity) and DefenseBoons.capacity(taken) or math.min(#reserves, 2)

		local covered, postedCount = {}, 0
		for _, info in pairs(posts) do
			postedCount = postedCount + 1
			if type(info) == "table" and info.lane then
				covered[info.lane] = true
			end
		end
		if uiRefs.defenseStatusLbl then
			pcall(function()
				uiRefs.defenseStatusLbl.Text = string.format("Defense: Active\nGuards: %d/%d | Reserves: %d", postedCount, cap, #reserves)
			end)
		end
		if postedCount >= cap then return end

		for _, lane in ipairs(lanes) do
			if postedCount >= cap then break end
			if not covered[lane] and (os.clock() - ((state._defenseAssignAt and state._defenseAssignAt[lane]) or 0)) >= 1.5 then
				for _, uid in ipairs(reserves) do
					local canUse = true
					if Outposts and Outposts.canAssign then
						local okA, resA = pcall(Outposts.canAssign, posts, cap, uid, lane)
						canUse = okA and resA
					else
						canUse = (posts[uid] == nil)
					end
					if canUse then
						state._defenseAssignAt[lane] = os.clock()
						fire("Defense_Assign", runId, uid, lane, nil)
						covered[lane] = true
						postedCount = postedCount + 1
						statusBadge.Text = "  Defense: Posting guard -> " .. tostring(lane)
						break
					end
				end
			end
		end
	end

	function state.defenseStep()
		if workspace:GetAttribute("GamemodeId") == "defense" then
			if (state.defenseAutoRetry or state.eventDue()) and handleMatchResultsVote(statusBadge, "retry", 5) then return end
			local _, _, hrp = getCharacterParts()
			local target = hrp and findNearestInstanceEnemy(hrp.Position, false)
			local stopWave = tonumber(state.defenseStopBossWave) or 0
			local currentWave = getDefenseWave()
			pickDefenseCardStep()
			postDefenseGuardsStep()
			if stopWave > 0 and currentWave and currentWave >= stopWave and (not target or isDefenseBossTarget(target)) then
				cancelActiveTween()
				if state._defenseBossStopWave ~= currentWave then
					state._defenseBossStopWave = currentWave
					retreatUnits()
				end
				statusBadge.Text = string.format("  Defense: stopped at boss wave %d", currentWave)
				return
			end
			if state.defensePrioritizeGemChest and state.hasEligibleGemChest("All", state.openKeyChests) then
				openEligibleChests("All", state.openKeyChests, statusBadge, true)
				return
			end
			if state.defenseAutoWave and (os.clock() - (state.lastWaveRequest or 0)) >= 5 then
				state.lastWaveRequest = os.clock()
				fire("Defense_RequestNextWave")
			end
			if target then engageWaveEnemy(target, statusBadge, "Defense:") end
		elseif state.defenseAutoStart and (workspace:GetAttribute("GamemodeId") or "overworld") == "overworld" and (os.clock() - (state.lastDefenseQueue or 0)) >= 20 then
			if state.eventHasPriority() then return end
			state.lastDefenseQueue = os.clock()
			recordPreRunServer()
			statusBadge.Text = "  Defense: starting solo run..."
			fire("Lobby_SetChosenDefense", nil)
			task.wait(2)
			if state.restoreIdentity then state.restoreIdentity() end
			if state.autoDefense and state.running and not state.eventHasPriority() then fire("Lobby_SetReady", true) end
		end
	end
	task.spawn(function()
		while state.running do
			if state.autoDefense then
				local ok, err = xpcall(state.defenseStep, debug.traceback)
				if not ok then warn("[ACX Defense]", err) task.wait(1) end
			end
			task.wait(0.25)
		end
	end)
end

-- Main Gameplay Loop
state._lastUiRefresh = 0
function state.mainStep()
	if not state.running then return end
	if state.restoreIdentity then state.restoreIdentity() end
	if (os.clock() - (state._lastUiRefresh or 0)) >= 1.2 then state._lastUiRefresh = os.clock() local okU, errU = xpcall(updateLiveLabels, debug.traceback) if not okU then warn("[ACX UI]", errU) end end
	if state.webhookEnabled and not state.webhookSending and type(state.webhookUrl) == "string" and state.webhookUrl:match("^https?://") and (os.time() - (tonumber(state.lastWebhookUnix) or 0)) >= (state.webhookInterval or 300) then
		state.lastWebhookUnix = os.time()
		task.spawn(function() state.sendDiscordWebhook(false) end)
	end
	local gm = workspace:GetAttribute("GamemodeId") or "overworld"
	if state.eventStep(gm, statusBadge) then return end
	if state.autoClaimFinishedQuests and (os.clock() - state.lastClaimQuestCheck) >= 2.0 then
		state.lastClaimQuestCheck = os.clock()
		local okQ, errQ = xpcall(autoClaimFinishedQuestsAction, debug.traceback)
		if not okQ then warn("[ACX QuestClaim]", errQ) end
	end
	if state.autoRaid or state.autoStage or state.autoTower or state.autoDungeon or (state.fullAutoQuest and state.includeStageQuests) then
		local okR, errR = xpcall(function() stepAutoRaidAndStage(statusBadge) end, debug.traceback)
		if not okR then warn("[ACX RaidStep]", errR) end
	end
	if not state.running then return end
	if state.restoreIdentity then state.restoreIdentity() end
			if gm == "overworld" then
				if state.syncRaidCooldown then state.syncRaidCooldown(true) end
				local topTask = state.getActivePriorityTask and state.getActivePriorityTask(true) or nil
				local raidOnWait = state.autoRaid and (state.raidCooldownEnd or 0) > os.clock()
				if raidOnWait and state.raidWaitFallbackFarm and not state.raidWaitWarped then state.warpToChampionCity(statusBadge) end
				local allowOther = (topTask ~= "autoRaid" and topTask ~= "autoStage" and topTask ~= "autoTower" and topTask ~= "autoDungeon") or (topTask == "autoRaid" and state.raidNoOfferedMatch and state.raidWaitFallbackFarm ~= false) or (topTask == "autoDungeon" and not state.dungeonAutoStart)
				if raidOnWait and state.raidWaitFallbackFarm == false then allowOther = false topTask = nil end
				if state.restoreIdentity then state.restoreIdentity() end
				if uiRefs.raidCooldownLbl then
					pcall(function()
						if raidOnWait then
							local rem = math.max(0, math.ceil(state.raidCooldownEnd - os.clock()))
							uiRefs.raidCooldownLbl.Text = string.format("Raid Wait: %d:%02d%s", math.floor(rem / 60), rem % 60, allowOther and (" -> " .. tostring(topTask or "Idle")) or "")
							uiRefs.raidCooldownLbl.TextColor3 = THEME.amber
						elseif state.autoRaid and state.raidNoOfferedMatch then
							uiRefs.raidCooldownLbl.Text = string.format("Raid: No Match%s", allowOther and (" -> " .. tostring(topTask or "Idle")) or "")
							uiRefs.raidCooldownLbl.TextColor3 = THEME.amber
						else
							uiRefs.raidCooldownLbl.Text = "Raid Status: Ready"
							uiRefs.raidCooldownLbl.TextColor3 = THEME.muted
						end
					end)
				end
				if allowOther and state.autoChristmasGifts and not state.isDoingBossRun and not state.isDoingQuestAction and (state.christmasGiftArea or (os.clock() - (state.lastChristmasGiftCheck or 0)) >= 3) then
					state.lastChristmasGiftCheck = os.clock()
					state.claimChristmasGiftsInOverworld(statusBadge)
					if state.eventHasPriority() then return end
				end
				if allowOther and state.autoOpenChests and not state.isDoingBossRun and not state.isDoingQuestAction and (os.clock() - state.lastChestCheck) >= 2.5 then
					state.lastChestCheck = os.clock() openEligibleChests(resolveWorldName(state.farmWorld), state.openKeyChests, statusBadge)
				end
				if topTask == "autoBoss" and state.autoBoss and not state.isDoingBossRun and not state.isDoingQuestAction and os.clock() >= state.bossCooldownEnd then
					runOverworldBossCycle(statusBadge)
				end
				if allowOther and state.autoGetQuests and not state.isDoingQuestAction and not state.isDoingBossRun and (os.clock() - state.lastQuestCheck) >= state.questCheckInterval then
					state.lastQuestCheck = os.clock() runAutoGetQuests(statusBadge)
				end
			end
			local activeTaskNow = (gm == "overworld" and state.getActivePriorityTask) and state.getActivePriorityTask(true) or nil
			if gm == "overworld" and (activeTaskNow == "autoFarm" or activeTaskNow == "fullAutoQuest") and (not ((state.autoRaid and (state.raidCooldownEnd or 0) > os.clock()) and state.raidWaitFallbackFarm == false)) and (state.autoFarm or state.fullAutoQuest) and not state.isDoingQuestAction and not state.isDoingBossRun then
				local char, _, hrp = getCharacterParts()
				if char and hrp then
					local activeQKws, activeQWorld, allowAnyMob, skipCombat = nil, nil, false, false
					if state.fullAutoQuest then
						local objs = parseQuestObjectives()
						if #objs == 0 then statusBadge.Text="  No active quest, talking to NPC..." runAutoGetQuests(statusBadge) skipCombat = true
						else
							for _, o in ipairs(objs) do if o.kind=="turn_in" and executeFullQuestObjective(o, statusBadge) then skipCombat=true break end end
							if not skipCombat then for _, o in ipairs(objs) do if o.kind~="combat" and o.kind~="turn_in" and (o.kind~="stage" or (state.includeStageQuests and not (o.text:lower():find("raid") and not state.autoRaid))) and executeFullQuestObjective(o, statusBadge) then skipCombat=true break end end end
							if not skipCombat then
								for _, o in ipairs(objs) do if o.kind=="combat" or o.kind=="boss" or o.kind=="flag" then local m,_,_,cf = getBestTarget(hrp.Position, o.keywords, false) if m or cf then activeQKws=o.keywords activeQWorld=o.worldId break end end end
								if not activeQKws then for _, o in ipairs(objs) do if o.kind=="combat" or o.kind=="boss" then activeQKws=o.keywords activeQWorld=o.worldId allowAnyMob=o.anyWorldMob==true break end end end
							end
						end
					end
					if not skipCombat then
						local wn = resolveWorldName(state.farmWorld)
						local desertFarm = state.autoFarm and not state.fullAutoQuest and state.isDesertWorld(wn)
						local huntSpirit = not desertFarm and (state.prioritizeOverworldBoss or state.hopForMiniBoss)
							and state.autoFarm and not state.fullAutoQuest
						if state.fullAutoQuest and activeQWorld and state.autoWorldTravel then
							state.huntingMiniBossWorld = nil
							ensureWorldTravel(activeQWorld, statusBadge)
							wn = activeQWorld
						elseif desertFarm then
							state.huntingMiniBossWorld, state.lastMiniBossTarget = nil, nil
							local fallY = math.max((workspace.FallenPartsDestroyHeight or -500) + 60, -80)
							if hrp.Position.Y < fallY and (os.clock() - (state._lastVoidFallReturn or 0)) >= 3.0 then
								local vNet = ReplicatedStorage:FindFirstChild("Network")
								local vRem = vNet and vNet:FindFirstChild("VoidFall_Return")
								if vRem and vRem:IsA("RemoteFunction") then
									state._lastVoidFallReturn = os.clock()
									cancelActiveTween()
									local okV = pcall(function() return vRem:InvokeServer() end)
									if okV then
										statusBadge.Text = "  [Race] Void fall recovered"
										return
									end
								end
							end
							if not state.isDesertWorld(LocalPlayer:GetAttribute("OverworldWorldId")) then
								state.currentTarget, state.clickedTarget = nil, nil
								cancelActiveTween()
								statusBadge.Text = "  Waiting for Desert Race"
								if state.autoWorldTravel then ensureWorldTravel(wn, statusBadge) end
								return
							end
						elseif huntSpirit then
							state.updateSpiritUserRespawnFromMarkers()
							local bossWorld = getLiveBossCampWorld()
							if (not bossWorld) and state.huntingMiniBossWorld and state.lastMiniBossTarget then
								local huntW = state.huntingMiniBossWorld
								statusBadge.Text = "  Spirit User killed! Claiming chest..."
								task.wait(0.9)
								openEligibleChests(huntW, state.openKeyChests, statusBadge)
								state.updateSpiritUserRespawnFromMarkers()
								if not state.spiritUserRespawnAt then state.spiritUserRespawnAt = os.time() + 120 end
								state.huntingMiniBossWorld = nil
								state.lastMiniBossTarget = nil
							end
							if (not bossWorld) and state.prioritizeOverworldBoss and state.autoWorldTravel and wn ~= "city" and (not state.spiritUserRespawnAt or os.time() >= state.spiritUserRespawnAt) and (os.clock() - (state.lastSpiritCheckAt or 0)) >= 15 then
								state.lastSpiritCheckAt = os.clock()
								statusBadge.Text = "  Checking Spirit User in Curse City..."
								ensureWorldTravel("city", statusBadge)
								task.wait(0.6)
								state.updateSpiritUserRespawnFromMarkers()
								bossWorld = getLiveBossCampWorld()
								if not bossWorld and not state.spiritUserRespawnAt then
									state.spiritUserRespawnAt = os.time() + 120
								end
							end
							if bossWorld then
								state.huntingMiniBossWorld = bossWorld
								wn = bossWorld
							else
								state.huntingMiniBossWorld = nil
							end
							if state.autoWorldTravel then ensureWorldTravel(wn, statusBadge) end
						elseif state.autoFarm and state.autoWorldTravel then
							state.huntingMiniBossWorld = nil
							ensureWorldTravel(wn, statusBadge)
						end
						local target, isQ, campF = state.currentTarget, false, nil
						local liveMiniBoss = nil
						if huntSpirit then
							liveMiniBoss = findLiveOverworldCampBoss(wn)
							if liveMiniBoss then
								state.sawMiniBossAt = os.clock()
								state.lastMiniBossTarget = liveMiniBoss
								if target ~= liveMiniBoss then target = nil end
							else
								if state.lastMiniBossTarget and target == state.lastMiniBossTarget then
									target = nil
									state.currentTarget = nil
									state.clickedTarget = nil
									cancelActiveTween()
								end
								state.lastMiniBossTarget = nil
								if state.hopForMiniBoss and (os.clock() - state.scriptLoadedAt) >= 6 then
									if not state.sawMiniBossAt or (os.clock() - state.sawMiniBossAt) >= 6.5 then
										openEligibleChests(wn, state.openKeyChests, statusBadge)
										if hopToNextPublicServer(statusBadge) then skipCombat = true end
									end
								end
							end
						end
						local hostilesNow, _, _, sealedHostiles = scanEcsUnits()
						local hasEcsHostiles = next(hostilesNow) ~= nil
						local targetValid = isEnemyAlive(target) and not sealedHostiles[target] and (not hasEcsHostiles or hostilesNow[target] ~= nil)
						if targetValid and state.autoFarm and not state.fullAutoQuest and not liveMiniBoss then
							local selected = state.farmEnemies()
							targetValid = isModelInWorld(target, wn)
								and (state.questPriority or not next(selected) or selected[target.Name])
						end
						if targetValid and desertFarm and state.desertTargetStalled(target, hrp.Position, hostilesNow[target]) then
							targetValid = false
							cancelActiveTween()
							retreatUnits()
						end
						if not skipCombat and not targetValid then
							state.currentTarget = nil state.clickedTarget = nil
							target, _, isQ, campF = getBestTarget(hrp.Position, activeQKws, (not state.fullAutoQuest) or state.autoFarm or allowAnyMob)
							state.currentTarget = target
						end
						if target then
							local tH = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")
							if tH then
								local goalCF = CFrame.lookAt((tH.CFrame * CFrame.new(0, state.offsetY, state.offsetZ)).Position, tH.Position)
								local dist = (hrp.Position - tH.Position).Magnitude
								if state.clickedTarget == target and dist > math.max(state.engageRange * 2, 35) then
									state.clickedTarget = nil
								end
								if state.clickedTarget ~= target then
									statusBadge.Text = string.format("  %sMoving: %s (%.1f)", isQ and "[Quest] " or "", target.Name, dist)
									moveToCFrame(hrp, goalCF, false)
									if dist <= state.engageRange or state.moveMode == "Instant" then
										cancelActiveTween()
										engageEnemyModel(target, tH)
										state.clickedTarget = target
									elseif dist <= 100 then
										engageEnemyModel(target, tH)
									end
								else
									statusBadge.Text = string.format("  Waiting for %s to die...", target.Name)
									if dist > state.engageRange then
										moveToCFrame(hrp, goalCF, false)
									else
										cancelActiveTween()
									end
									engageEnemyModel(target, tH)
									if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
								end
							end
						elseif campF then
							statusBadge.Text = string.format("  [%s] Moving to camp: %s", isQ and "Quest" or "Farm", campF.campName)
							moveToCFrame(hrp, CFrame.new(campF.position + Vector3.new(0, 0, 6)), false)
						else
							cancelActiveTween()
							if desertFarm and not next(state.desertEnemies) then
								statusBadge.Text = "  Desert Race: waiting for enemies"
							else
								statusBadge.Text = state.fullAutoQuest and "  Quest target not found" or "  No matching enemies in filter"
							end
						end
					end
				else cancelActiveTween() statusBadge.Text = "  Waiting for character..." end
			end
end
task.spawn(function()
	while state.running do
		local okM, errM = xpcall(state.mainStep, debug.traceback)
		if not okM then
			if state.eventBusy then state.cancelEvent() end
			warn("[ACX MainLoop]", errM)
			task.wait(0.5)
		end
		task.wait(0.15)
	end
end)
