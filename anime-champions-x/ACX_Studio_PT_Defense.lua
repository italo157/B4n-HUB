-- ACX Studio: Complete Horizontal Sleek Hub (Auto Farm, Quests, Teleports, Merchants, Rewards, Summon, Traits, Units, Raids/Stages & Auto-Exec)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CollectionService = game:GetService("CollectionService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

do
	local cfgFolder = ReplicatedStorage:FindFirstChild("Config")
	if not (cfgFolder and cfgFolder:FindFirstChild("RaidRun")) then
		return
	end
end

-- ACX Studio completo em português, adaptado do código legível de 19/12/2026 (commit 2009143198897e7c006d094006893ebe0584c8c8).
-- IDs internos de rede e de conteúdo permanecem em sua forma exigida pelo jogo.

local startupEnv = (getgenv and getgenv()) or _G
local B4N_UI_VERSION = "neon-7"
if startupEnv.__B4N_STUDIO_VERSION ~= B4N_UI_VERSION
    and type(startupEnv.__B4N_STUDIO_SHOW) == "function" then
    if type(startupEnv.__ACX_SHUTDOWN) == "function" then
        pcall(startupEnv.__ACX_SHUTDOWN)
    end
    startupEnv.__B4N_STUDIO_SHOW = nil
end
if type(startupEnv.__B4N_STUDIO_SHOW) == "function" then
    local ok, shown = pcall(startupEnv.__B4N_STUDIO_SHOW)
    if ok and shown then return end
end
if type(startupEnv.__B4N_STUDIO_LOADING) == "number"
    and os.clock() - startupEnv.__B4N_STUDIO_LOADING < 20 then
    return
end
startupEnv.__B4N_STUDIO_LOADING = os.clock()
startupEnv.__B4N_STUDIO_VERSION = B4N_UI_VERSION

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local EXISTING_GUI_NAME = "B4N_ACX_Studio_PT"
do
	local env = (getgenv and getgenv()) or _G
	if type(env.__ACX_SHUTDOWN) == "function" then pcall(env.__ACX_SHUTDOWN) end
end
do
	local okH0, hui0 = pcall(function() return gethui and gethui() end)
	for _, c in ipairs({ PlayerGui, okH0 and hui0 or nil }) do
		if c then local o = c:FindFirstChild(EXISTING_GUI_NAME) if o then o:Destroy() end end
	end
end

local safeRequire do
	local isXeno = (type(identifyexecutor) == "function" and tostring(identifyexecutor()):lower():find("xeno") ~= nil)
	local requireBlocked = false
	safeRequire = function(inst)
		if not inst or requireBlocked then return nil end
		local getId = getthreadidentity or getidentity or (syn and syn.get_thread_identity)
		local setId = setthreadidentity or setidentity or (syn and syn.set_thread_identity)
		if isXeno and type(setId) == "function" then
			local okG, prevId = pcall(getId)
			pcall(setId, 2)
			local ok, res = pcall(require, inst)
			if okG and type(prevId) == "number" then pcall(setId, prevId) end
			if ok and res ~= nil then return res end
			requireBlocked = true
			return nil
		end
		local ok, res = pcall(require, inst)
		if ok and res ~= nil then return res end
		if type(setId) == "function" then
			local okG, prevId = pcall(getId)
			pcall(setId, 2)
			local ok2, res2 = pcall(require, inst)
			if okG and type(prevId) == "number" then pcall(setId, prevId) end
			if ok2 and res2 ~= nil then return res2 end
		end
		if type(res) == "string" and res:find("non%-RobloxScript") then requireBlocked = true end
		return nil
	end
end

local Shared, Config, Client = ReplicatedStorage:FindFirstChild("Shared"), ReplicatedStorage:FindFirstChild("Config"), ReplicatedStorage:FindFirstChild("Client")
local ClientServices = Client and Client:FindFirstChild("services")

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

local function getDataSnapshot()
	if ClientDataService and ClientDataService.GetStore then
		local ok, store = pcall(ClientDataService.GetStore)
		if ok and store then
			local okG, snap = pcall(function() return store:get() end)
			if okG and snap then return snap end
		end
	end
	if type(getgc) == "function" then
		for _, v in ipairs(getgc(true)) do
			if type(v) == "table" and type(rawget(v, "Champions")) == "table" and type(rawget(v, "Items")) == "table" and rawget(v, "EquippedChampions") ~= nil then
				return v
			end
		end
	end
	return nil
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
	REWARD_SOURCE = { {label="Daily Bonus",value="daily_bonus"}, {label="Holiday Calendar",value="holiday_calendar"}, {label="Milestones",value="milestones"}, {label="Season Pass",value="season_pass"}, {label="Countdown Pack",value="countdown_pack"}, {label="Free Store Claims",value="free_store"}, {label="Discoveries",value="discoveries"}, {label="Optional Gifts (Removes F2P)",value="gifts"} },
	AFTER_MATCH_VOTE = { {label="Retry",value="retry"}, {label="Next",value="next"}, {label="Return to Lobby",value="lobby"} },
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
	running = true, activeTab = "Inicio", farmSubTab = "Combat", raidsSubTab = "Raid",
	autoFarm = false, autoClick = true, autoAbilities = false, autoDefense = false,
	abilitySlots = { [1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=false,[8]=false,[9]=false,[10]=false },
	smartCastEnabled = false,
	shieldBreakSlots = { [1]=true,[2]=false,[3]=false,[4]=false,[5]=false,[6]=false,[7]=false,[8]=false,[9]=false,[10]=false },
	shieldBrokenSlots = { [1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=false,[8]=false,[9]=false,[10]=false },
	smartBudgetCast = false, smartBudgetBasicHits = 2, pendingSkillDmg = nil,
	questPriority = false, prioritizeOverworldBoss = true, prioritizeGemCamps = false, hopForMiniBoss = false, lastServerHop = 0, scriptLoadedAt = os.clock(), visitedHopServers = {}, moveMode = "Tween", autoWorldTravel = true, autoRetreatOnStop = true,
	farmWorld = "Current", maxRange = 0, tweenSpeed = 90, offsetZ = 6, offsetY = 0, engageRange = 18,
	abilityInterval = 1.0, lastAbilityTime = 0, lastTravelAttempt = 0, selectedEnemies = {},
	activeTween = nil, currentTarget = nil, clickedTarget = nil,
	autoOpenChests = false, openKeyChests = false, lastChestCheck = 0,
	autoGetQuests = false, fullAutoQuest = false, includeDailyQuests = false, includeWeeklyQuests = true, includeStageQuests = false,
	autoClaimFinishedQuests = true, autoNpcTravel = true, questMap = "Current", selectedQuestlines = {},
	questCheckInterval = 12, lastQuestCheck = 0, lastClaimQuestCheck = 0, isDoingQuestAction = false,
	autoBoss = false, bossWorld = "Current", autoRepairGate = true, autoChallengeBoss = true, autoOpenChest = true,
	bossCooldownEnd = 0, isDoingBossRun = false,
	tpCategory = "Worlds", autoBuyMerchants = false,
	selectedMerchants = { GoldMerchant=false, RaidMerchant=false, TowerMerchant=false },
	selectedMerchantItems = {}, merchantItemQtys = {}, lastMerchantCheck = 0,
	autoClaimRewards = false,
	autoChristmasGifts = false, lastChristmasGiftCheck = 0, christmasGiftArea = nil,
	rewardSources = { daily_bonus=true, holiday_calendar=true, milestones=true, season_pass=true, countdown_pack=true, free_store=true, discoveries=true, gifts=false },
	lastRewardCheck = 0,
	autoSummon = false, summonBanner = "alien", summonCount = 10, summonBooster = "none", summonDelay = 0.1,
	skipAnimation = true, stopSummonTargets = {}, autoLockHigh = true, autoDismantle = false,
	dismantleRarities = { Common=true, Rare=true }, lastSummonTime = 0,
	autoTraitReroll = false, traitUnitUid = nil, traitSlot = 1, traitPool = "normal", targetTraits = {}, traitSafetyGuard = true, traitMinTokens = 0, lastTraitTime = 0,
	unitSelectedUid = nil, unitFeedFruit = "auto", unitBulkRarities = { Common=true, Rare=true }, unitShinyGuard = true,
	autoStatReroll = false, statLocks = {}, statTargetGrade = "S", lastStatTime = 0,
	autoEquipBestBase = false, lastEquipCheck = 0,
	autoRaid = false, raidBaseId = "marines", raidTier = 1, raidAutoStart = true, raidAutoEngage = true, raidSafeWeepingBud = false, lastBudRetreatAt = 0,
	raidChestSwapTeam = false, raidCombatTeamSlot = 2, raidLootTeamSlot = 3,
	raidRegisteredTeams = {}, raidCombatTeamIds = {}, raidLootTeamIds = {}, raidTeamStatus = "Aguardando configuração", _raidCombatIdsPendingRestore = nil,
	raidPriority = {}, raidSelectedMaps = {}, raidNoOfferedMatch = false,
	autoVoteBoons = true, autoReadyNextStage = true, boonPriority = getDefaultBoonPriority(),
	lastRaidAction = 0, lastIntermissionVoted = "", raidCooldownEnd = 0, raidCooldownUnixEnd = 0, raidWaitFallbackFarm = true, raidWaitWarped = false,
	taskPriority = { "autoRaid", "autoStage", "autoTower", "autoBoss", "fullAutoQuest", "autoFarm" },
	TASK_META = {
		autoRaid = "Auto Raid",
		autoStage = "Raid(Quest)",
		autoTower = "Auto Tower",
		autoBoss = "Auto Overworld Boss",
		fullAutoQuest = "Full Auto Quest",
		autoFarm = "Auto Farm",
	},
	autoTower = false, towerId = "infinite", towerAutoStart = true, towerAutoEngage = true, towerAutoClaim = true,
	pendingTowerResult = nil, lastTowerAction = 0,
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
}

-- Persistence & Auto-Execute on Teleport
local CFG_FOLDER, CFG_PATH = "B4N_ACX_Studio_PT", "B4N_ACX_Studio_PT/config.json"
local PERSIST_KEYS = {
	"activeTab","farmSubTab","raidsSubTab","configSubTab","uiScale","autoFarm","autoClick","autoAbilities","abilitySlots","smartCastEnabled","shieldBreakSlots","shieldBrokenSlots","smartBudgetCast","smartBudgetBasicHits","questPriority","prioritizeOverworldBoss","prioritizeGemCamps","hopForMiniBoss","moveMode",
	"autoWorldTravel","autoRetreatOnStop","farmWorld","maxRange","tweenSpeed","abilityInterval","selectedEnemies",
	"autoOpenChests","openKeyChests","autoGetQuests","fullAutoQuest","includeDailyQuests","includeWeeklyQuests","includeStageQuests",
	"autoClaimFinishedQuests","autoNpcTravel","questMap","selectedQuestlines","autoBoss","bossWorld","autoRepairGate",
	"autoChallengeBoss","autoOpenChest","selectedMerchants","selectedMerchantItems","merchantItemQtys","autoBuyMerchants",
	"autoClaimRewards","autoChristmasGifts","autoDefense","rewardSources","autoSummon","summonBanner","summonCount","summonBooster","summonDelay","skipAnimation",
	"stopSummonTargets","autoLockHigh","autoDismantle","dismantleRarities","traitUnitUid","traitSlot","targetTraits",
	"traitSafetyGuard","traitPool","traitMinTokens","unitSelectedUid","unitFeedFruit","unitBulkRarities","unitShinyGuard","statLocks","statTargetGrade","autoEquipBestBase",
	"autoRaid","raidBaseId","raidTier","raidAutoStart","raidAutoEngage","raidSafeWeepingBud","raidChestSwapTeam","raidCombatTeamSlot","raidLootTeamSlot","raidRegisteredTeams","raidCombatTeamIds","raidLootTeamIds","raidPriority","raidSelectedMaps","raidWaitFallbackFarm","raidCooldownUnixEnd","taskPriority","autoVoteBoons","autoReadyNextStage","boonPriority","antiAfk",
	"autoTower","towerId","towerAutoStart","towerAutoEngage","towerAutoClaim",
	"autoStage","stageMissionId","stageAutoStart","stageAutoEngage","autoSkipCutscenes","afterMatchVote",
	"returnServerMode","savedServerPlaceId","savedServerJobId","savedServerIsPrivate","preRunPlaceId","preRunJobId","preRunIsPrivate","pendingPostRunReturn",
	"autoReturnPostRun","autoExecuteOnTeleport","afkBlackScreen","afkSessionSeconds","afkEarnedGems","afkEarnedGold","afkEarnedMedals","afkLastGems","afkLastGold","afkLastMedals","webhookEnabled","webhookRaidDrops","webhookUrl","webhookInterval","lastWebhookUnix",
}

local function saveConfig()
	if not writefile then return false, "writefile unavailable" end
	if makefolder then pcall(makefolder, CFG_FOLDER) end
	local out = {}
	if isfile and readfile and isfile(CFG_PATH) then
		local okR, raw = pcall(readfile, CFG_PATH)
		if okR and type(raw) == "string" and raw ~= "" then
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
	if state.activeTab == "Traits" or state.activeTab == "Units" then state.activeTab = "Farm" end
	if tonumber(state.raidCooldownUnixEnd) and state.raidCooldownUnixEnd > os.time() then
		state.raidCooldownEnd = os.clock() + (state.raidCooldownUnixEnd - os.time())
	else
		state.raidCooldownUnixEnd = 0
		state.raidCooldownEnd = 0
	end
	if state.syncRaidCooldown then state.syncRaidCooldown(false) end
	if type(state.taskPriority) ~= "table" or #state.taskPriority == 0 then
		state.taskPriority = { "autoRaid", "autoStage", "autoTower", "autoBoss", "fullAutoQuest", "autoFarm" }
	else
		local seenT = {}
		for _, id in ipairs(state.taskPriority) do seenT[id] = true end
		for _, id in ipairs({ "autoRaid", "autoStage", "autoTower", "autoBoss", "fullAutoQuest", "autoFarm" }) do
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
	if type(state.boonPriority) ~= "table" or #state.boonPriority == 0 then state.boonPriority = getDefaultBoonPriority() end
	if state.syncRaidMapSettings then state.syncRaidMapSettings() end
	return true
end

local function loadConfig()
	if not (isfile and readfile and isfile(CFG_PATH)) then return false end
	local okR, raw = pcall(readfile, CFG_PATH)
	if not okR or type(raw) ~= "string" or raw == "" then return false end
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
loadConfig()

function state.restoreIdentity()
	if not state.needsElevatedUi then return end
	local getId = getthreadidentity or getidentity or (syn and syn.get_thread_identity)
	local setId = setthreadidentity or setidentity or (syn and syn.set_thread_identity)
	if type(setId) == "function" then
		if type(getId) ~= "function" or (getId() or 0) < 8 then
			pcall(setId, 8)
		end
	end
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
    local qFunc = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
    if not qFunc then return false end
    local env = (getgenv and getgenv()) or _G
    local key = tostring(game.PlaceId) .. ":" .. tostring(game.JobId)
    if env.__B4N_STUDIO_TP_KEY == key then return true end
    env.__B4N_STUDIO_TP_KEY = key
    return pcall(qFunc, [[task.spawn(function()
        repeat task.wait(0.25) until game:IsLoaded()
        task.wait(1)
        local ok, source = pcall(function()
            return game:HttpGet("https://raw.githubusercontent.com/italo157/B4n-HUB/main/anime-champions-x/carregar-ACX-Studio-PT-Defense.lua")
        end)
        if ok and type(source) == "string" then
            local fn = loadstring(source)
            if fn then pcall(fn) end
        end
    end)]])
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

local function isEnemyAlive(model)
	if not model or not model.Parent or Players:GetPlayerFromCharacter(model) or isChampionModel(model) or model:FindFirstAncestor("Geometry") then return false end
	local hum = model:FindFirstChildOfClass("Humanoid")
	local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	return hum ~= nil and hrp ~= nil and hum.Health > 0
end

local function resolveWorldName(worldValue)
	return (not worldValue or worldValue == "Current") and (LocalPlayer:GetAttribute("OverworldWorldId") or "All") or worldValue
end

local function isModelInWorld(model, worldName)
	if not worldName or worldName == "All" then return true end
	local maps = workspace:FindFirstChild("Maps")
	local mapModel = maps and maps:FindFirstChild(worldName)
	if not mapModel then return true end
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
	local net = ReplicatedStorage:FindFirstChild("Network")
	local r = net and net:FindFirstChild("RetreatUnits")
	if r and r:IsA("RemoteEvent") then pcall(function() r:FireServer() end) end
end

local function ensureWorldTravel(targetWorld, statusLabel)
	if not state.autoWorldTravel or not targetWorld or targetWorld == "All" then return end
	if LocalPlayer:GetAttribute("OverworldWorldId") == targetWorld or (os.clock() - state.lastTravelAttempt) < 3 then return end
	state.lastTravelAttempt = os.clock()
	local net = ReplicatedStorage:FindFirstChild("Network")
	local tr = net and net:FindFirstChild("Overworld_Travel")
	if tr and tr:IsA("RemoteFunction") then
		if statusLabel then statusLabel.Text = "  Traveling to " .. targetWorld .. "..." end
		pcall(function() tr:InvokeServer(targetWorld) end)
		task.wait(1.2)
	end
end

local function triggerPrompt(prompt)
	if not prompt or typeof(prompt) ~= "Instance" or not prompt:IsA("ProximityPrompt") or not prompt:IsDescendantOf(workspace) then return end
	if fireproximityprompt then pcall(fireproximityprompt, prompt)
	else pcall(function() prompt:InputHoldBegin() task.wait(math.max(prompt.HoldDuration, 0.05)) prompt:InputHoldEnd() end) end
end

local function clickGuiButton(btn)
	if not btn or not btn:IsA("GuiButton") then return false end
	if firesignal then pcall(firesignal, btn.Activated) pcall(firesignal, btn.MouseButton1Click) return true end
	return false
end

local function getPromptPosition(prompt)
	local p = prompt.Parent
	if p:IsA("BasePart") then return p.Position end
	if p:IsA("Attachment") and p.Parent:IsA("BasePart") then return p.Parent.Position end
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

local function worldOfInstance(inst)
	local maps = workspace:FindFirstChild("Maps")
	if not maps or not inst then return nil end
	local cur = inst
	while cur and cur.Parent do if cur.Parent == maps then return cur.Name end cur = cur.Parent end
	return nil
end

local function formatSeconds(sec)
	sec = math.max(0, math.floor(sec))
	local m, s = math.floor(sec / 60), sec % 60
	return m > 0 and string.format("%dm %02ds", m, s) or string.format("%ds", s)
end

local function getWorldChoices()
	local opts = { {label="Current World",value="Current"}, {label="All Worlds",value="All"} }
	local maps = workspace:FindFirstChild("Maps")
	if maps then for _, m in ipairs(maps:GetChildren()) do table.insert(opts, {label=m.Name,value=m.Name}) end end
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

local function openEligibleChests(worldFilter, allowKeyChests, statusLabel, guard)
	local net = ReplicatedStorage:FindFirstChild("Network")
	local openRemote = net and net:FindFirstChild("OpenChest")
	if not openRemote then return 0 end
	local opened = 0
	for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
		if (not worldFilter or worldFilter == "All" or isModelInWorld(inst, worldFilter)) then
			local ok, cid, isKey = isChestEligible(inst, allowKeyChests)
			if ok and (not guard or guard(inst)) then
		local _, _, hrp = getCharacterParts()
				local pos = findInstancePosition(inst)
				if hrp and pos then
					if statusLabel then pcall(function() statusLabel.Text = string.format("  Opening %sChest: %s", isKey and "Key " or "", tostring(cid)) end) end
					if (hrp.Position - pos).Magnitude > 14 then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true) task.wait(0.1) end
					for _, pr in ipairs(inst:GetDescendants()) do if pr:IsA("ProximityPrompt") and pr.Enabled then triggerPrompt(pr) end end
					pcall(function() openRemote:FireServer(cid) end)
					opened = opened + 1
					task.wait(0.25)
					if state.restoreIdentity then state.restoreIdentity() end
				end
			end
		end
	end
	return opened
end

function state.hasEligibleChest(worldFilter, allowKeyChests)
	for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
		if (not worldFilter or worldFilter == "All" or isModelInWorld(inst, worldFilter)) then
			if isChestEligible(inst, allowKeyChests) then return true end
		end
	end
	return false
end

function state.getActiveTeamSlot()
	local snap = getDataSnapshot()
	if not snap then return 1 end
	local stMod = safeRequire(ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("SavedTeams"))
	if stMod and stMod.active then
		local ok, idx = pcall(stMod.active, snap.SavedTeams, snap.ActiveTeam, snap.Champions or {}, snap.EquipSlots or 5, snap.EquippedChampions or {})
		if ok and type(idx) == "number" and idx >= 1 and idx <= 5 then return idx end
	end
	local act = tonumber(snap.ActiveTeam)
	if act and act >= 1 and act <= 5 then return act end
	return 1
end

function state.switchToTeamSlot(slotIdx)
	local idx = tonumber(slotIdx)
	if not idx or idx < 1 or idx > 5 then return false end
	local net = ReplicatedStorage:FindFirstChild("Network")
	local sw = net and net:FindFirstChild("SwitchTeam")
	if not sw then return false end
	pcall(function() sw:FireServer(idx) end)
	return true
end

function state.getTeamSlotChoices()
	local snap = getDataSnapshot()
	local st = (snap and type(snap.SavedTeams) == "table") and snap.SavedTeams or {}
	local act = state.getActiveTeamSlot()
	local out = {}
	for i = 1, 5 do
		local label = "Team " .. tostring(i)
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
		rem:FireServer(best)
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
	if tokens < 1 then
		if statusLabel then statusLabel.Text = (pool == "holiday") and "  Traits: Out of Holiday Tokens" or "  Traits: Out of Trait Tokens" end state.autoTraitReroll = false return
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
		local g1, g2, g3 = getChampStatGrades(getDataSnapshot() and getDataSnapshot().Champions[uid] or ch)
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
	local net = ReplicatedStorage:FindFirstChild("Network")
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
	local net = ReplicatedStorage:FindFirstChild("Network")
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
	if snap and MerchantCatalog and MerchantCatalog.weeklyLeft and MerchantCatalog.weeklyKey then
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
					local d = ItemDefs and ItemDefs.get and ItemDefs.get(off.itemId)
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
				if not hasI or state.selectedMerchantItems[off.itemId] then
					local cap, pack = getOfferPurchaseCap(mId, off, snap, weekNum)
					local reqQty = math.clamp(math.floor(tonumber(state.merchantItemQtys and state.merchantItemQtys[off.itemId]) or 0), 0, math.max(cap, 1))
					local price = (MerchantCatalog.getTotalPrice and MerchantCatalog.getTotalPrice(off, pack)) or (off.price or 0)
					if price > 0 and cap >= pack then
						local maxAffordPacks = math.floor(bal / price)
						local maxCapPacks = math.floor(cap / pack)
						local packs = (reqQty > 0) and math.min(math.floor(reqQty / pack), maxCapPacks) or math.min(maxAffordPacks, maxCapPacks)
						if reqQty > 0 and packs == 0 and reqQty < pack then packs = 1 end
						local totalCost = packs * price
						costByCur[cName] = (costByCur[cName] or 0) + totalCost
						local d = ItemDefs and ItemDefs.get and ItemDefs.get(off.itemId)
						local iName = (d and d.displayName) or off.itemId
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
	if src.gifts and snap.Gifts then
		for gUid in pairs(snap.Gifts) do inv("ClaimGift", gUid) end
	end
	if statusLabel and (claimed > 0 or manual) then
		statusLabel.Text = claimed > 0 and ("  Rewards: Claimed " .. claimed .. "!") or "  Rewards: None ready"
	end
	return claimed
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
				for _, cp in ipairs(ef:GetChildren()) do
					if cp:IsA("BasePart") then
						local cs = getMatchScore((cp.Name .. " " .. tostring(cp:GetAttribute("CampId") or "")):lower(), keywords)
						if cs > 0 then table.insert(matches, { position=cp.Position, campName=cp.Name, score=cs + (keywords[mw] and 1 or 0) }) end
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
	if next(hostiles) == nil then
		for _, child in ipairs(workspace:GetChildren()) do
			if child:IsA("Model") and not seen[child] and not sealedHostiles[child] and isEnemyAlive(child) then
				seen[child] = true table.insert(out, child)
			end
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
					if not hasEnemyFilter or state.selectedEnemies[child.Name] then
						local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
						if tH and (tH.Position - mPos).Magnitude <= 38 then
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

local function getBestTarget(originPos, overrideKeywords, allowFallback)
	local maxR, wn = state.maxRange, resolveWorldName(state.farmWorld)
	local _, qKws = parseQuestObjectives()
	if overrideKeywords then qKws = overrideKeywords end
	local hasQ, useQ = next(qKws) ~= nil, state.questPriority or (overrideKeywords ~= nil)
	local candidates = collectEnemyModels()

	if state.prioritizeOverworldBoss and not overrideKeywords then
		local bossM, bPos = findLiveOverworldCampBoss(state.huntingMiniBossWorld or wn, candidates)
		if bossM and bPos then
			return bossM, (bPos - originPos).Magnitude, false, nil
		end
	end

	if useQ and hasQ then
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

	local hasEnemyFilter = next(state.selectedEnemies) ~= nil
	local bQM, bQD, bQS, bSM, bSD = nil, math.huge, 0, nil, math.huge
	for _, child in ipairs(candidates) do
		if isModelInWorld(child, wn) then
			local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
			local dist = (tH.Position - originPos).Magnitude
			if maxR == 0 or dist <= maxR then
				if useQ and hasQ then
					local qs = getMatchScore(child.Name, qKws)
					if qs > 0 and (qs > bQS or (qs == bQS and dist < bQD)) then bQS = qs bQD = dist bQM = child end
				end
				if (not hasEnemyFilter or state.selectedEnemies[child.Name]) and dist < bSD then bSD = dist bSM = child end
			end
		end
	end
	if useQ and bQM then return bQM, bQD, true, nil end
	if state.prioritizeGemCamps and not overrideKeywords then
		local gemM, gemD = state.getHighestGemCampTarget(originPos, wn, candidates, hasEnemyFilter)
		if gemM then return gemM, gemD, false, nil end
	end
	if allowFallback == false then return nil, math.huge, false, nil end
	if not bSM and maxR > 0 then
		for _, child in ipairs(candidates) do
			if isModelInWorld(child, wn) then
				local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
				if tH and (not hasEnemyFilter or state.selectedEnemies[child.Name]) then
					local dist = (tH.Position - originPos).Magnitude
					if dist < bSD then bSD = dist bSM = child end
				end
			end
		end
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
				local net = ReplicatedStorage:FindFirstChild("Network")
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
			local hp = nil
			if ECS.world and ECS.Components and ECS.Components.CurrentHealth then
				local okH, v = pcall(function() return ECS.world:get(ent, ECS.Components.CurrentHealth) end)
				if okH and type(v) == "number" then hp = v end
			end
			if not hp then
				local hum = m:FindFirstChildOfClass("Humanoid")
				if hum then hp = hum.Health end
			end
			if hp and hp > 0 then totalHp = totalHp + hp end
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
				if kc then pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) task.wait(0.02) VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end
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
		local net = ReplicatedStorage:FindFirstChild("Network")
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
	local net = ReplicatedStorage:FindFirstChild("Network")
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
			if ClientLobbyService and ClientLobbyService.SetReady then pcall(ClientLobbyService.SetReady, true)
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

local function getRaidTierChoices()
	local out = { { label = "Intro (Tier 0)", value = 0 } }
	for i = 1, 15 do table.insert(out, { label = "Tier " .. i, value = i }) end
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

recordPreRunServer = function()
	state.preRunPlaceId, state.preRunJobId = game.PlaceId, game.JobId
	local isX = (type(identifyexecutor) == "function" and tostring(identifyexecutor()):lower():find("xeno") ~= nil)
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
	local _, _, hrp = getCharacterParts()
	if not hrp or not target then return end
	local tH = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
	if not tH then return end
	local goalCF = CFrame.lookAt((tH.CFrame * CFrame.new(0, state.offsetY, state.offsetZ)).Position, tH.Position)
	local dist = (hrp.Position - tH.Position).Magnitude
	if dist > state.engageRange then
		moveToCFrame(hrp, goalCF, false)
	end
	if dist <= state.engageRange or state.moveMode == "Instant" then
		cancelActiveTween()
		engageEnemyModel(target, tH)
		if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
	else
		engageEnemyModel(target, tH)
	end
	if statusLabel then pcall(function() statusLabel.Text = string.format("  %s %s (%.1f)", prefix, tostring(target and target.Name or "?"), dist or 0) end) end
end

local function handleRaidIntermission(statusLabel, forceAutoVote, skipReady)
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
	if not data then
        if forceAutoVote then state.lastIntermissionVoted = nil end
        return false, false
    end
	local net = ReplicatedStorage:FindFirstChild("Network")
	local uidStr = tostring(LocalPlayer.UserId)
	local alreadyVoted = (state.lastIntermissionVoted == voteKey) or (type(data.votes) == "table" and data.votes[uidStr] ~= nil) or (data.chosen ~= nil)
	local alreadyReady = (type(data.ready) == "table" and data.ready[uidStr] == true)
	local cards = data.cards or data.options or data.choices or {}
	local voted = alreadyVoted
	if not alreadyVoted and (state.autoVoteBoons or forceAutoVote) and #cards > 0 then
		local bestCid = nil
        if forceAutoVote then
            local card = cards[math.ceil(#cards / 2)]
            bestCid = type(card) == "table" and (card.id or card.boonId or card.cardId) or card
        else
            local bestRk, rankMap = math.huge, {}
            for i, id in ipairs(state.boonPriority) do rankMap[id] = i end
            for _, c in ipairs(cards) do
                local cid = type(c) == "table" and (c.id or c.boonId or c.cardId) or c
                local rk = rankMap[cid] or 999
                if rk < bestRk then bestRk = rk bestCid = cid end
            end
        end
		local voteRemote = net and ((forceAutoVote and net:FindFirstChild("Defense_VoteCard")) or net:FindFirstChild("Raid_VoteCard"))
		if bestCid and voteRemote and voteRemote:IsA("RemoteEvent") then
			local okVote = pcall(function() voteRemote:FireServer(bestCid) end)
            if okVote then voted = true state.lastIntermissionVoted = voteKey end
			if statusLabel then pcall(function() statusLabel.Text = "  Boon Voted: " .. tostring(bestCid) end) end
		end
	end
	if not skipReady and not alreadyReady and state.autoReadyNextStage and net and net:FindFirstChild("Raid_ReadyNextStage") then
		task.wait(0.2)
		pcall(function() net.Raid_ReadyNextStage:FireServer() end)
		if statusLabel then pcall(function() statusLabel.Text = "  Raid: Ready Next Stage" end) end
	end
	return true, voted
end

local function skipStageCutscenesStep()
	local net = ReplicatedStorage:FindFirstChild("Network")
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
	local waitSec = tonumber(postWaitSec) or 0
	if waitSec > 0 and (os.clock() - state.matchResultSeenAt) < waitSec then
		if statusLabel then
			pcall(function() statusLabel.Text = string.format("  Waiting %.1fs post-raid...", math.max(0, waitSec - (os.clock() - state.matchResultSeenAt))) end)
		end
		return true
	end
	if (workspace:GetAttribute("GamemodeId") or "") == "raid" and state.autoRaid then
		local mrGui = PlayerGui and PlayerGui:FindFirstChild("MatchResults")
		local cdSecs, onlyRegroup = nil, false
		if mrGui then
			local sawRetryOrNext = false
			for _, d in ipairs(mrGui:GetDescendants()) do
				if d:IsA("TextLabel") and d.Visible and type(d.Text) == "string" and d.Text ~= "" then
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
			if not state.raidWaitFallbackFarm then
				saveConfig()
				if statusLabel then
					pcall(function() statusLabel.Text = string.format("  [Raid] Waiting %d:%02d (Stay)", math.floor(cdSecs / 60), cdSecs % 60) end)
				end
				return true
			end
			state.raidWaitWarped = false
			state.pendingPostRunReturn = true
			if state.autoExecuteOnTeleport then queueTeleportReload() end
			saveConfig()
			if state.returnServerMode ~= "lobby" and state.autoReturnPostRun and returnToCustomServer(statusLabel) then return true end
			if state.matchVoteCastAt and (os.clock() - state.matchVoteCastAt) < 12 then return true end
			state.matchVoteCastAt = os.clock()
			local net = ReplicatedStorage:FindFirstChild("Network")
			local lr = net and net:FindFirstChild("MatchResults_LeaveRun")
			if lr then pcall(function() lr:FireServer() end) end
			if ClientMatchResultsService and ClientMatchResultsService.RequestLeaveMatch then
				pcall(ClientMatchResultsService.RequestLeaveMatch)
			end
			local vr2 = net and net:FindFirstChild("MatchResults_SetVote")
			if vr2 then pcall(function() vr2:FireServer("lobby", true) end) end
			if statusLabel then
				pcall(function() statusLabel.Text = string.format("  [Raid] CD %d:%02d -> Leaving to Champion City", math.floor(cdSecs / 60), cdSecs % 60) end)
			end
			return true
		elseif onlyRegroup then
			voteOverride = "lobby"
		end
	end
	local opt = voteOverride or state.afterMatchVote or "retry"
	if opt == "lobby" and state.returnServerMode ~= "lobby" and state.autoReturnPostRun then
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
	local okT, serverNow = pcall(function() return math.floor(workspace:GetServerTimeNow()) end)
	local nowSec = (okT and type(serverNow) == "number" and serverNow > 0) and serverNow or os.time()
	local tier = tonumber(targetTier)
	if tier ~= nil and RaidRunConfig.winUsesAllowance then
		local highestTier = nil
		if ClientDataService.Fusion.HighestRaidTier then
			local okH, hVal = pcall(Fu.peek, ClientDataService.Fusion.HighestRaidTier)
			if okH then highestTier = hVal end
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
		local okL, left = pcall(RaidRunConfig.allowanceLeft, bId, allow, nowSec)
		if okL and type(left) == "number" then
			sawNum = true
			if left > 0 then return 0 end
			local okW, waitSec = pcall(RaidRunConfig.allowanceWait, bId, allow, nowSec)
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

function state.warpToChampionCity(statusLabel)
	if state.raidWaitWarped then return false end
	state.raidWaitWarped = true
	if LocalPlayer:GetAttribute("OverworldWorldId") == "champion_city" then return false end
	local ok = ClientHubWarpService and ClientHubWarpService.Warp and pcall(ClientHubWarpService.Warp, "Summon")
	if not ok then
		local net = ReplicatedStorage:FindFirstChild("Network")
		local hw = net and net:FindFirstChild("HubWarp_Request")
		if hw and hw:IsA("RemoteFunction") then
			ok = pcall(function() hw:InvokeServer("Summon") end)
		end
		if not ok then
			local tr = net and net:FindFirstChild("Overworld_Travel")
			if tr and tr:IsA("RemoteFunction") then pcall(function() tr:InvokeServer("champion_city") end) end
		end
	end
	if statusLabel then pcall(function() statusLabel.Text = "  [Raid] Cooldown -> Champion City" end) end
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

-- A troca de equipe fica restrita aos baús do resultado final.
-- Durante as ondas, inclusive nos baús secretos, a formação atual permanece equipada.
local function raidEquippedIds()
	local snap = getDataSnapshot()
	local equipped = snap and snap.EquippedChampions
	if type(equipped) ~= "table" then return nil end
	local ids, seen = {}, {}
	for _, entry in ipairs(equipped) do
		local uid = type(entry) == "table" and (entry.uid or entry.UID or entry.championUid) or entry
		if (type(uid) == "string" or type(uid) == "number") and not seen[uid] then
			seen[uid] = true
			table.insert(ids, uid)
		end
	end
	return #ids > 0 and ids or nil
end

local function raidSameIds(a, b)
	if type(a) ~= "table" or type(b) ~= "table" or #a ~= #b then return false end
	local counts = {}
	for _, uid in ipairs(a) do counts[uid] = (counts[uid] or 0) + 1 end
	for _, uid in ipairs(b) do
		if not counts[uid] or counts[uid] == 0 then return false end
		counts[uid] -= 1
	end
	return true
end

local function raidCopyIds(ids)
	local copy = {}
	for i, uid in ipairs(ids or {}) do copy[i] = uid end
	return copy
end

local function raidSavedIds(slot)
	if not slot or slot < 1 or slot > 5 or slot % 1 ~= 0 then return nil end
	local snap = getDataSnapshot()
	if not snap or type(snap.Champions) ~= "table" or type(snap.SavedTeams) ~= "table" then return nil end
	local entry = snap.SavedTeams[slot] or snap.SavedTeams[tostring(slot)]
	if type(entry) ~= "table" then return nil end
	local source = entry
	for _, key in ipairs({"championUids", "championIds", "Champions", "champions", "members", "Members", "uids", "slots", "Slots", "EquippedChampions"}) do
		if type(entry[key]) == "table" then source = entry[key] break end
	end
	local ids, seen = {}, {}
	for _, value in ipairs(source) do
		local uid = type(value) == "table" and (value.uid or value.UID or value.championUid) or value
		if (type(uid) == "string" or type(uid) == "number")
			and (snap.Champions[uid] or snap.Champions[tostring(uid)]) and not seen[uid] then
			table.insert(ids, uid)
			seen[uid] = true
		end
	end
	return #ids > 0 and ids or nil
end

local function raidSelectIds(kind)
	local slot = tonumber(kind == "combat" and state.raidCombatTeamSlot or state.raidLootTeamSlot) or 0
	local registered = type(state.raidRegisteredTeams) == "table" and state.raidRegisteredTeams or {}
	if slot >= 1 and slot <= 5 and slot % 1 == 0 then
		local ids = registered[tostring(slot)] or registered[slot]
		if type(ids) == "table" and #ids > 0 then return raidCopyIds(ids) end
		return raidSavedIds(slot)
	end
	local manual = kind == "combat" and state.raidCombatTeamIds or state.raidLootTeamIds
	if type(manual) == "table" and #manual > 0 then return raidCopyIds(manual) end
	return nil
end

local function raidCombatIds() return raidSelectIds("combat") end
local function raidLootIds() return raidSelectIds("loot") end

local function raidTeamChoices()
	local choices = {}
	for slot = 1, 5 do
		local registered = type(state.raidRegisteredTeams) == "table"
			and (state.raidRegisteredTeams[tostring(slot)] or state.raidRegisteredTeams[slot])
		local ids = type(registered) == "table" and #registered > 0 and registered or raidSavedIds(slot)
		local label = "Equipe " .. slot .. (ids and (" (" .. #ids .. " personagens)") or " (vazia)")
		if registered and #registered > 0 then label = label .. " - registrada" end
		table.insert(choices, {label = label, value = slot})
	end
	table.insert(choices, {label = "Equipe manual registrada", value = 0})
	return choices
end

local function raidCaptureEquipped(kind)
	local ids = raidEquippedIds()
	if not ids then
		state.raidTeamStatus = "Equipe equipada não identificada; registro cancelado"
		return false
	end
	local slot = tonumber(kind == "combat" and state.raidCombatTeamSlot or state.raidLootTeamSlot) or 0
	local copy = raidCopyIds(ids)
	if kind == "combat" then state.raidCombatTeamIds = copy else state.raidLootTeamIds = copy end
	if slot >= 1 and slot <= 5 and slot % 1 == 0 then
		if type(state.raidRegisteredTeams) ~= "table" then state.raidRegisteredTeams = {} end
		state.raidRegisteredTeams[tostring(slot)] = raidCopyIds(ids)
	end
	local saved, err = saveConfig()
	state.raidTeamStatus = (kind == "combat" and "Combate" or "Sorte") .. ": "
		.. #ids .. " personagens registrados" .. (saved and "" or " (falha ao salvar)")
	if not saved then warn("[ACX Raid] Registro de equipe: " .. tostring(err)) end
	return saved
end

local function raidEquipIds(ids)
	if not ids or #ids == 0 or not raidEquippedIds() then return false end
	if raidSameIds(raidEquippedIds(), ids) then return true end
	local net = ReplicatedStorage:FindFirstChild("Network")
	local remote = net and net:FindFirstChild("SetEquippedChampions")
	if not remote or not remote:IsA("RemoteEvent") then return false end
	local payload = {}
	for i, uid in ipairs(ids) do payload[i] = uid end
	local sent = pcall(function() remote:FireServer(payload) end)
	if not sent then return false end
	local started = os.clock()
	repeat
		task.wait(0.12)
		if raidSameIds(raidEquippedIds(), ids) then return true end
	until os.clock() - started >= 3
	return false
end

local function raidFinalResultConfirmed()
	if (workspace:GetAttribute("GamemodeId") or "") ~= "raid" then return false end
	local fusion = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	if fusion and fusion.peek and ClientMatchResultsService
		and ClientMatchResultsService.MatchOngoing and ClientMatchResultsService.HasMatchResults then
		local ok, ongoing, results = pcall(function()
			return fusion.peek(ClientMatchResultsService.MatchOngoing),
				fusion.peek(ClientMatchResultsService.HasMatchResults)
		end)
		if ok then
			if ongoing == true then return false end
			if ongoing == false and results == true then return true end
		end
	end
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and gui.Name:lower():find("matchresult", 1, true) then
			local root = gui:FindFirstChild("MatchResultsRoot")
			local panel = root and root:FindFirstChild("MatchResults")
			if panel and panel:IsA("GuiObject") and panel.Visible then return true end
		end
	end
	return false
end

local raidFinalChestAttempts = setmetatable({}, {__mode = "k"})
local function raidClaimFinalChestWithLootTeam(statusLabel)
	if not raidFinalResultConfirmed() then return end
	local chests = {}
	for _, chest in ipairs(CollectionService:GetTagged("Chest")) do
		if chest and chest.Parent and isChestEligible(chest, state.openKeyChests)
			and os.clock() - (raidFinalChestAttempts[chest] or -100) >= 20 then
			table.insert(chests, chest)
		end
	end
	if #chests == 0 then return end
	if state._raidCombatIdsPendingRestore then
		if not raidEquipIds(state._raidCombatIdsPendingRestore) then
			if statusLabel then statusLabel.Text = "  [Raid] Aguardando retorno da equipe de combate" end
			return
		end
		state._raidCombatIdsPendingRestore = nil
	end
	local original, loot = raidCombatIds(), raidLootIds()
	if not original or not loot then
		if statusLabel then statusLabel.Text = "  [Raid] Configure equipes de combate e sorte para o baú final" end
		return
	end
	if raidSameIds(original, loot) then
		if statusLabel then statusLabel.Text = "  [Raid] Equipes de combate e sorte estão iguais" end
		return
	end
	if statusLabel then statusLabel.Text = "  [Raid] Equipando equipe de sorte para baú final..." end
	local equipped = raidEquipIds(loot)
	if equipped and raidFinalResultConfirmed() and raidSameIds(raidEquippedIds(), loot) then
		local selected = {}
		for _, chest in ipairs(chests) do selected[chest] = true end
		openEligibleChests("All", state.openKeyChests, statusLabel, function(chest)
			if not selected[chest] or not raidFinalResultConfirmed()
				or not raidSameIds(raidEquippedIds(), loot) then return false end
			raidFinalChestAttempts[chest] = os.clock()
			return true
		end)
	elseif statusLabel then
		statusLabel.Text = "  [Raid] Equipe de sorte não confirmada; baú preservado"
	end
	if not raidSameIds(raidEquippedIds(), original) then
		local restored = raidEquipIds(original)
		if not restored then
			state._raidCombatIdsPendingRestore = original
			warn("[ACX Raid] Não foi possível confirmar o retorno da equipe de combate")
			if statusLabel then statusLabel.Text = "  [Raid] Verifique a equipe de combate" end
		end
	end
	if state.restoreIdentity then state.restoreIdentity() end
end

local function stepAutoRaidAndStage(statusLabel)
	local gm = workspace:GetAttribute("GamemodeId") or "overworld"
	if state.autoSkipCutscenes and (gm == "stage" or gm == "raid") then skipStageCutscenesStep() end
	if gm == "stage" then
		if not state.pendingPostRunReturn then state.pendingPostRunReturn = true saveConfig() end
	end
	if gm == "raid" and state.autoRaid then
		if state._raidCombatIdsPendingRestore and raidEquipIds(state._raidCombatIdsPendingRestore) then
			state._raidCombatIdsPendingRestore = nil
		end
		if (state.autoOpenChests or state.autoOpenChest) and (os.clock() - state.lastChestCheck) >= 1.5 then
			state.lastChestCheck = os.clock()
			if state._raidCombatIdsPendingRestore then
				if statusLabel then statusLabel.Text = "  [Raid] Aguardando equipe de combate" end
			elseif state.raidChestSwapTeam and raidFinalResultConfirmed() then
				raidClaimFinalChestWithLootTeam(statusLabel)
			else
				-- Baús secretos das ondas são abertos com o time de combate, sem troca.
				openEligibleChests("All", state.openKeyChests, statusLabel)
			end
		end
		local raidVote = (state.afterMatchVote == "next") and "next" or "retry"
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
	if gm == "tower" and state.autoTower then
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
		if state.pendingPostRunReturn and state.autoReturnPostRun and state.returnServerMode ~= "lobby" then
			if returnToCustomServer(statusLabel) then return end
		end
		if (os.clock() - state.lastRaidAction) < 3.5 then return end
		state.lastRaidAction = os.clock()
		local net = ReplicatedStorage:FindFirstChild("Network")
		local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
		if state.syncRaidCooldown then state.syncRaidCooldown(true) end
		if state.autoRaid and state.raidWaitFallbackFarm and (state.raidCooldownEnd or 0) > os.clock() and not state.raidWaitWarped then
			state.warpToChampionCity(statusLabel)
		end
		if (state.raidCooldownEnd or 0) <= os.clock() then
			state.raidWaitWarped = false
		end
		local topTask = state.getActivePriorityTask()
		if topTask == "autoRaid" and state.autoRaid and (state.raidAutoStart or true) and net then
			if state.raidChestSwapTeam and (state.raidCooldownEnd or 0) <= os.clock() then
				local combat, loot = raidCombatIds(), raidLootIds()
				if not combat or not loot or raidSameIds(combat, loot) then
					if statusLabel then statusLabel.Text = "  [Raid] Configure equipes de combate e sorte diferentes" end
					return
				end
				if not raidEquipIds(combat) then
					if statusLabel then statusLabel.Text = "  [Raid] Aguardando confirmação da equipe de combate" end
					return
				end
			end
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
							break
						end
					end
				end
				if hitWait and minWaitEnd then state.raidCooldownEnd = minWaitEnd end
				if hitWait then
					if ClientLobbyService and ClientLobbyService.SetReady then pcall(ClientLobbyService.SetReady, false) end
					if net:FindFirstChild("Lobby_Leave") then pcall(function() net.Lobby_Leave:FireServer() end) end
					if state.raidWaitFallbackFarm then state.warpToChampionCity(statusLabel) end
					if statusLabel then
						local rem = math.max(0, math.ceil((state.raidCooldownEnd or 0) - os.clock()))
						pcall(function() statusLabel.Text = string.format("  [Raid] CD (%d:%02d)%s", math.floor(rem / 60), rem % 60, state.raidWaitFallbackFarm and " -> Champion City" or " (Stay)") end)
					end
					return
				end
				if ClientLobbyService and ClientLobbyService.SetReady then pcall(ClientLobbyService.SetReady, true)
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
				if ClientLobbyService and ClientLobbyService.SetReady then pcall(ClientLobbyService.SetReady, true)
				elseif net:FindFirstChild("Lobby_SetReady") then pcall(function() net.Lobby_SetReady:FireServer(true) end) end
				if statusLabel then pcall(function() statusLabel.Text = "  [Stage] Queuing " .. tostring(mId) end) end
			end
		elseif topTask == "autoTower" and state.autoTower and state.towerAutoStart and net then
			local ts = net:FindFirstChild("Tower_Start")
			if ts and (os.clock() - state.lastTowerAction) >= 4 then
				state.lastTowerAction = os.clock()
				state.pendingTowerResult = nil
				recordPreRunServer()
				if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Starting " .. tostring(state.towerId) end) end
				pcall(function() ts:InvokeServer(state.towerId) end)
				if state.restoreIdentity then state.restoreIdentity() end
			end
		end
	end
end

-- ============================================================================
-- ZCK HUB: MACOS TRANSLUCENT 9-TAB HORIZONTAL UI
-- ============================================================================
local THEME = {
	bg = Color3.fromRGB(7, 20, 42), sidebar = Color3.fromRGB(13, 34, 62), card = Color3.fromRGB(14, 38, 68),
	control = Color3.fromRGB(20, 46, 76), controlHover = Color3.fromRGB(25, 65, 101),
	border = Color3.fromRGB(60, 150, 190), accent = Color3.fromRGB(0, 203, 226), accentSoft = Color3.fromRGB(100, 240, 255),
	green = Color3.fromRGB(0, 220, 224), red = Color3.fromRGB(255, 116, 132), amber = Color3.fromRGB(255, 178, 110),
	purple = Color3.fromRGB(75, 132, 242), text = Color3.fromRGB(237, 251, 255), muted = Color3.fromRGB(146, 184, 208),
}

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

local parentGui = PlayerGui
do
	local okCG, cg = pcall(function() return game:GetService("CoreGui") end)
	if okCG and cg then parentGui = cg
	else
		local okH, hui = pcall(function() return gethui and gethui() end)
		if okH and hui then parentGui = hui end
	end
end
local screenGui = Instance.new("ScreenGui")
screenGui.Name = EXISTING_GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not pcall(function() screenGui.Parent = parentGui end) or not screenGui.Parent then screenGui.Parent = PlayerGui end
state.needsElevatedUi = (screenGui.Parent ~= nil and not screenGui:IsDescendantOf(PlayerGui))

-- Tradução visual; os nomes de eventos, moedas, itens e IDs usados pelo jogo não mudam.
local B4N_PTBR = {
    {"  Traveling to ", "  Viajando para "},
    {"  Opening %sChest: %s", "  Abrindo %sbaú: %s"},
    {"  Dismantled %d champion(s)", "  Desmontados %d personagens"},
    {"  Units: Already wearing best base team!", "  Personagens: melhor equipe já equipada!"},
    {"  Summon: Storage full", "  Invocação: armazenamento cheio"},
    {"  Summon failed", "  Falha na invocação"},
    {"  Summon: Got target ", "  Invocação: alvo obtido "},
    {"  Summoned %dx (%d new)", "  Invocados %dx (%d novos)"},
    {"  Traits: Select a champion first", "  Passivas: selecione um personagem"},
    {"  Traits: Select target traits", "  Passivas: selecione as desejadas"},
    {"  Traits: Champion not found", "  Passivas: personagem não encontrado"},
    {"  Traits: Out of Holiday Tokens", "  Passivas: sem fichas de Natal"},
    {"  Traits: Out of Trait Tokens", "  Passivas: sem fichas de passiva"},
    {"  Traits: Both slots kept!", "  Passivas: os dois espaços mantidos!"},
    {"  Traits stopped: ", "  Passivas interrompidas: "},
    {"  Stats: Select a champion in Units", "  Atributos: selecione um personagem"},
    {"  Stats: Champion not found", "  Atributos: personagem não encontrado"},
    {"  Stats: Out of Stat Rerolls", "  Atributos: sem rolagens disponíveis"},
    {"  Stats: All 3 stats locked!", "  Atributos: três atributos bloqueados!"},
    {"  Stats: Need ", "  Atributos: faltam "},
    {"  Stats: Target ", "  Atributos: alvo "},
    {"  Stats stopped: ", "  Atributos interrompidos: "},
    {"  Units: Select a champion first", "  Personagens: selecione um primeiro"},
    {"  Units: No fruits available", "  Personagens: sem frutas disponíveis"},
    {"  Units: Fed 1x ", "  Personagem alimentado 1x "},
    {"  Units: Already at Lv.", "  Personagem já no nível "},
    {"  Units: Fed to cap!", "  Personagem no nível máximo!"},
    {"  Ascend: No unlocked dupes", "  Ascensão: sem duplicatas liberadas"},
    {"  Teleport: Select a destination", "  Teleporte: selecione um destino"},
    {"  Warping -> ", "  Viajando -> "},
    {"  Hub Warp -> ", "  Viagem do Hub -> "},
    {"  Teleported -> ", "  Teleportado -> "},
    {"  Merchants: Select a merchant first", "  Comerciantes: selecione um primeiro"},
    {"  Merchants: Bought ", "  Comerciantes: comprado "},
    {"  Merchants: Nothing affordable", "  Comerciantes: sem ofertas acessíveis"},
    {"  Rewards: Claimed ", "  Recompensas: resgatadas "},
    {"  Rewards: None ready", "  Recompensas: nenhuma disponível"},
    {"RedeemCode remote missing", "Comando de códigos indisponível"},
    {"  Traveling to Christmas Gift (", "  Viajando ao presente de Natal ("},
    {"  Moving to Christmas Gift camp (", "  Indo ao acampamento do presente ("},
    {"  Collecting Christmas Gift (", "  Coletando presente de Natal ("},
    {"  Quests: No matching NPCs", "  Missões: nenhum NPC correspondente"},
    {"  Quests: Talking to ", "  Missões: falando com "},
    {"  Quests: NPC check complete", "  Missões: verificação dos NPCs concluída"},
    {"  Boss: No BossGate in ", "  Chefe: portão não encontrado em "},
    {"  Boss: Cooldown ", "  Chefe: espera "},
    {"  Boss: Challenging...", "  Chefe: desafiando..."},
    {"  Boss: Fighting ", "  Chefe: atacando "},
    {"  [Server] Emptiest server full/closed -> Trying next...", "  [Servidor] Servidor cheio/fechado; tentando outro..."},
    {"  [Server] Saved server closed/unreachable -> Lobby fallback", "  [Servidor] Servidor salvo inacessível; voltando ao lobby"},
    {"  Joining emptiest server (", "  Entrando no servidor mais vazio ("},
    {"  Returning to custom server...", "  Retornando ao servidor salvo..."},
    {"  Server Hop: Finding server...", "  Troca de servidor: procurando..."},
    {"  Server Hop: Teleporting...", "  Troca de servidor: teleportando..."},
    {"  Server Hop: Random Teleport...", "  Troca de servidor: teleporte aleatório..."},
    {"  Boon Voted: ", "  Bônus escolhido: "},
    {"  Raid: Ready Next Stage", "  Raid: pronta para próxima fase"},
    {"  Match Vote: ", "  Voto final: "},
    {"  [Tower] Continued past result popup", "  [Torre] Resultado fechado"},
    {"  [Tower] Claimed floor rewards", "  [Torre] Recompensas resgatadas"},
    {"  [Raid] No enabled map offered today", "  [Raid] Nenhum mapa selecionado disponível hoje"},
    {"  [Raid] Queuing ", "  [Raid] Entrando em "},
    {"  [Stage] Queuing ", "  [Fase] Entrando em "},
    {"  [Tower] Starting ", "  [Torre] Iniciando "},
    {"  Items Bag: Closed", "  Mochila de itens fechada"},
    {"  Items Bag: Opened", "  Mochila de itens aberta"},
    {"  Chests: None ready (Robux guarded)", "  Baús: nenhum gratuito disponível"},
    {"  Quests: No Quest Items spawned", "  Missões: nenhum item apareceu"},
    {"  No custom server saved", "  Nenhum servidor salvo"},
    {"  No emptier public server found", "  Nenhum servidor mais vazio encontrado"},
    {"  Auto-Execute Enabled", "  Execução automática ligada"},
    {"  Auto-Execute Disabled", "  Execução automática desligada"},
    {"  Config imported & saved!", "  Configuração importada e salva!"},
    {"  Import failed: ", "  Falha ao importar: "},
    {"  AFK Stats Reset!", "  Estatísticas AFK zeradas!"},
    {"  Webhook URL saved!", "  URL do webhook salva!"},
    {"  Raid Status: Ready", "  Raid pronta"},
    {"  No active quest, talking to NPC...", "  Sem missão ativa; falando com NPC..."},
    {"  Spirit User killed! Claiming chest...", "  Spirit User derrotado! Coletando baú..."},
    {"  Checking Spirit User in Curse City...", "  Procurando Spirit User em Curse City..."},
    {"  Waiting for %s to die...", "  Aguardando derrota de %s..."},
    {"  [Quest] Moving to camp: ", "  [Missão] Indo ao acampamento: "},
    {"  Quest target not found", "  Alvo da missão não encontrado"},
    {"  No matching enemies in filter", "  Nenhum inimigo corresponde ao filtro"},
    {"  Waiting for character...", "  Aguardando personagem..."},
    {"Merchants", "Comerciantes"},
    {"Loot Team", "Equipe de Drop"},
    {"Ability Slots", "Espaços de Habilidade"},
    {"Auto Defense (Solo)", "Defesa Automática (Solo)"},
    {"Defense: starting solo run...", "Defesa: iniciando partida solo..."},
    {"Defense:", "Defesa:"},
    {"Prior Highest-Gem Camps", "Priorizar Acampamentos de Gemas"},
    {"Quest Priority Mode", "Priorizar Missões"},
    {"Server Hop (Spirit User)", "Trocar Servidor pelo Spirit User"},
    {"Auto Overworld Boss", "Chefe do Mundo Automático"},
    {"Run Boss Cycle Now", "Iniciar Ciclo do Chefe"},
    {"Auto Challenge Boss", "Desafiar Chefe Automaticamente"},
    {"Auto Open Boss Chest", "Abrir Baú do Chefe"},
    {"Auto Open Chests (Anti-Robux)", "Abrir Baús Gratuitos"},
    {"Optional Key Chests (Safe)", "Baús de Chave Permitidos"},
    {"Open Eligible Chests Now", "Abrir Baús Disponíveis"},
    {"Get / Turn-In Quests Now", "Pegar e Entregar Missões"},
    {"Auto Claim Finished Quests", "Resgatar Missões Concluídas"},
    {"TP to Selected Quest Item", "Ir ao Item da Missão"},
    {"Auto Get Quests (NPCs)", "Pegar Missões com NPCs"},
    {"Include Daily Quests", "Incluir Missões Diárias"},
    {"Include Weekly Quests", "Incluir Missões Semanais"},
    {"Include Stage Quests", "Incluir Missões de Fases"},
    {"Instant Teleport Now", "Teleportar Agora"},
    {"Auto Buy Merchants", "Comprar nos Comerciantes"},
    {"Buy Selected Offers Now", "Comprar Ofertas Selecionadas"},
    {"Auto Claim Rewards", "Resgatar Recompensas"},
    {"Claim All Selected Now", "Resgatar Selecionadas"},
    {"Auto Collect Christmas Gifts (30m)", "Coletar Presentes de Natal (30 min)"},
    {"Fill Desert Update Codes", "Preencher Códigos do Deserto"},
    {"Skip Summon Animation", "Pular Animação de Invocação"},
    {"Auto-Lock Mythic/Secret/Shiny", "Proteger Mítico, Secreto e Shiny"},
    {"Auto-Dismantle Rarities", "Desmontar Raridades"},
    {"Safety Guard (Keep Mythic/Secret)", "Proteção de Mítico e Secreto"},
    {"Farm Other on Raid Wait", "Farmar Durante Espera da Raid"},
    {"Auto-Start Raid Lobby", "Iniciar Lobby da Raid"},
    {"Auto-Engage Waves & TP", "Atacar Ondas e Teleportar"},
    {"Auto-Vote Boons (Priority)", "Escolher Bônus pela Prioridade"},
    {"Auto-Ready Next Stage", "Pronto para Próxima Fase"},
    {"Auto Open Raid Chests", "Abrir Baús da Raid"},
    {"Open Big / Key Chests", "Abrir Baús Grandes e de Chave"},
    {"Safe Weeping Bud (Kite)", "Evitar Weeping Bud"},
    {"Swap Loot Team for Chests", "Time de sorte no baú final"},
    {"Farm Other on Raid Wait", "Farmar Enquanto Espera"},
    {"Auto-Start Tower", "Iniciar Torre"},
    {"Auto-Claim On Result", "Resgatar Resultado"},
    {"Auto-Start Raid(Quest) Lobby", "Iniciar Raid de Missão"},
    {"Auto-Skip Cutscenes", "Pular Cenas"},
    {"Join On Raid Cooldown", "Retornar Durante Espera"},
    {"Save Current Server as Private", "Salvar Servidor Atual"},
    {"Return to Picked Server Now", "Voltar ao Servidor Salvo"},
    {"Join Emptiest Server Now", "Entrar no Servidor Mais Vazio"},
    {"Minimal Cast (Save Skills)", "Poupar Habilidades"},
    {"Smart Cast (Shield Mode)", "Habilidades Inteligentes (Escudos)"},
    {"Break Shield", "Quebrar Escudo"},
    {"After Break", "Após Quebrar"},
    {"Auto Execute on Teleport", "Executar Após Teleporte"},
    {"Save All Settings Now", "Salvar Configurações"},
    {"Queue Teleport Reload Now", "Programar Reexecução"},
    {"Black Screen (Disable 3D Render)", "Tela Preta (Desligar Renderização)"},
    {"Auto Send Webhook", "Enviar Relatório Automaticamente"},
    {"Code Redeemer (Single or Batch):", "Resgatar Códigos (um ou vários):"},
    {"Enter 1 code or multiple (newline / comma)...", "Digite um ou mais códigos (linha ou vírgula)..."},
    {"Press Redeem to use them", "Clique em Resgatar para usar"},
    {"Daily Bonus, Holiday Calendar, Milestones, Season Pass, Countdown Pack, Free Store Claims, Discoveries & Christmas Gifts.", "Bônus diário, calendário, marcos, passe, loja grátis, descobertas e presentes de Natal."},
    {"Mob Farm & Abilities", "Farm de Inimigos e Habilidades"},
    {"Boss & Safe Chests", "Chefes e Baús"},
    {"Select All", "Selecionar Todos"},
    {"No items found", "Nenhum item encontrado"},
    {"Items", "Itens"},
    {"Ready to redeem", "Pronto para resgatar"},
    {"Raid Status: Ready", "Raid pronta"},
    {"Auto Defense: gem chests first", "Defesa: baús de gemas primeiro"},
    {"Gem Chest", "Baú de Gemas"},
    {"AFK Time: 00:00:00\\nGems Farmed: +0\\nGold Farmed: +0\\nRaid Medals: +0", "Tempo AFK: 00:00:00\\nGemas: +0\\nOuro: +0\\nMedalhas de Raid: +0"},
    {"AFK Time: 00:00:00\\nGems: +0\\nGold: +0\\nRaid Medals: +0", "Tempo AFK: 00:00:00\\nGemas: +0\\nOuro: +0\\nMedalhas de Raid: +0"},
    {"Drag rows (or ^/v) to rank Boon Priority (#1 = Top)", "Arraste ou use ^/v para ordenar os bônus (#1 = maior prioridade)"},
    {"Current Job: -\\nPre-Run Job: -\\nSaved Private: -", "Servidor Atual: -\\nAnterior à Raid: -\\nPrivado Salvo: -"},
    {"Stat Rerolls: 0 | Locks: 0\\nUnit: None selected", "Rerolls: 0 | Bloqueios: 0\\nPersonagem: nenhum selecionado"},
    {"Task Priority (Drag rows to reorder, #1 = Top)", "Prioridade de Tarefas (Arraste para ordenar, #1 = maior)"},
    {"Webhook: OFF\\nNext Send: -\\nLast Status: Ready", "Webhook: DESLIGADO\\nPróximo Envio: -\\nÚltimo Estado: Pronto"},
    {"Combat and drop teams identical: chest held", "As duas equipes são iguais: baú não aberto"},
    {"Select a Merchant above to view & set Qty.", "Selecione um comerciante para ver e definir quantidades."},
    {"Tokens: 0 | Holiday: 0\\nTrait Unit: None", "Fichas: 0 | Evento: 0\\nPersonagem: nenhum"},
    {"Smart Raid: swap before opening chest", "Raid Inteligente: trocar time antes do baú"},
    {"Save BOTH presets from equipped team", "Salve as duas equipes antes de ativar"},
    {"  Chests: None ready (Robux guarded)", "  Baús: nenhum disponível (proteção Robux)"},
    {"Auto Collect Christmas Gifts (30m)", "Coletar Presentes de Natal (30 min)"},
    {"Share / Import Full Config (JSON):", "Compartilhar / Importar Configuração (JSON):"},
    {"Safety Guard (Keep Mythic/Secret)", "Proteger Míticos e Secretos"},
    {"Black Screen (Disable 3D Render)", "Tela Preta (Desativar Renderização 3D)"},
    {"  Quests: No Quest Items spawned", "  Missões: nenhum item disponível"},
    {"Code Redeemer (Single or Batch):", "Resgatar Códigos (individual ou em lote):"},
    {"  No emptier public server found", "  Nenhum servidor mais vazio encontrado"},
    {"Already wearing best base team!", "Melhor equipe já equipada!"},
    {"  queue_on_teleport unavailable", "  Reinício após TP indisponível"},
    {"  No matching enemies in filter", "  Nenhum inimigo encontrado no filtro"},
    {"Save Current Server as Private", "Salvar Servidor Privado Atual"},
    {"Gold: 0 | Medals: 0 | Tower: 0", "Ouro: 0 | Medalhas: 0 | Torre: 0"},
    {"Auto Open Chests (Anti-Robux)", "Abrir Baús (Sem Robux)"},
    {"Auto-Lock Mythic/Secret/Shiny", "Bloquear Míticos/Secretos/Brilhantes"},
    {"EquippedChampions unavailable", "Equipe equipada indisponível"},
    {"Auto-Start Raid(Quest) Lobby", "Iniciar Lobby de Missões"},
    {"Map Priority (Toggle & ^/v):", "Prioridade de Mapas (Ativar / ^ / v):"},
    {"Equip confirmation timed out", "Tempo esgotado ao confirmar equipe"},
    {"Opening chest with drop team", "Abrindo baú com equipe de drop"},
    {"Return to Picked Server Now", "Voltar ao Servidor Selecionado"},
    {"Save Current as COMBAT Team", "Salvar Time de Combate"},
    {"Optional Key Chests (Safe)", "Baús com Chave (Opcional)"},
    {"Auto Claim Finished Quests", "Resgatar Missões Concluídas"},
    {"Auto-Vote Boons (Priority)", "Votar Bônus por Prioridade"},
    {"Minimal Cast (Save Skills)", "Economizar Habilidades"},
    {"TP to Selected Quest Item", "TP até o Item da Missão"},
    {"Queue Teleport Reload Now", "Preparar Reinício Após TP"},
    {"Save Current as DROP Team", "Salvar Time de Drop"},
    {"Server Hop (Spirit User)", "Trocar de Servidor (Espírito)"},
    {"Open Eligible Chests Now", "Abrir Baús Disponíveis"},
    {"Get / Turn-In Quests Now", "Aceitar / Entregar Missões"},
    {"Join Emptiest Server Now", "Entrar no Servidor Mais Vazio"},
    {"Smart Cast (Shield Mode)", "Habilidades Inteligentes (Escudo)"},
    {"Auto Execute on Teleport", "Executar Automaticamente Após TP"},
    {"  No custom server saved", "  Nenhum servidor personalizado salvo"},
    {"Prior Highest-Gem Camps", "Priorizar Acampamentos com Mais Gemas"},
    {"Buy Selected Offers Now", "Comprar Ofertas Selecionadas"},
    {"Auto-Dismantle Rarities", "Desmontar Raridades Automaticamente"},
    {"Farm Other on Raid Wait", "Farmar Durante Cooldown da Raid"},
    {"Safe Weeping Bud (Kite)", "Evitar Weeping Bud (Kite)"},
    {"  Saved current server!", "  Servidor atual salvo!"},
    {"  Auto-Execute Disabled", "  Autoexecução Desativada"},
    {"Auto Get Quests (NPCs)", "Aceitar Missões com NPCs"},
    {"Claim All Selected Now", "Resgatar Selecionadas"},
    {"Auto-Engage Waves & TP", "Combater Ondas e Teleportar"},
    {"Auto Send Webhook (5m)", "Enviar Webhook Automaticamente (5 min)"},
    {"Quest: (none detected)", "Missão: nenhuma detectada"},
    {"Offered (Map Priority)", "Oferecidas (Prioridade de Mapas)"},
    {"  Auto-Execute Enabled", "  Autoexecução Ativada"},
    {"Include Weekly Quests", "Incluir Missões Semanais"},
    {"Skip Summon Animation", "Pular Animação da Invocação"},
    {"Auto-Start Raid Lobby", "Iniciar Lobby da Raid"},
    {"Auto-Ready Next Stage", "Pronto para Próxima Fase"},
    {"Auto Open Raid Chests", "Abrir Baús da Raid"},
    {"Open Big / Key Chests", "Abrir Baús Grandes / com Chave"},
    {"Join On Raid Cooldown", "Voltar no Cooldown da Raid"},
    {"Save All Settings Now", "Salvar Todas as Configurações"},
    {"Mob Farm & Abilities", "Farm e Habilidades"},
    {"Auto Open Boss Chest", "Abrir Baú de Chefe"},
    {"Include Daily Quests", "Incluir Missões Diárias"},
    {"Include Stage Quests", "Incluir Missões de Fases"},
    {"Instant Teleport Now", "Teleportar Agora"},
    {"Auto-Claim On Result", "Resgatar no Resultado"},
    {"2 Hits (Recommended)", "2 Ataques (Recomendado)"},
    {"Discord Webhook URL:", "URL do Webhook Discord:"},
    {"Equip remote missing", "Função de equipar indisponível"},
    {"Equip request failed", "Falha na troca de equipe"},
    {"Quest Priority Mode", "Priorizar Missões"},
    {"Auto Overworld Boss", "Chefes Automáticos"},
    {"Auto Challenge Boss", "Desafiar Chefe Automaticamente"},
    {"Reset Default Order", "Restaurar Ordem Padrão"},
    {"Auto-Skip Cutscenes", "Pular Cenas"},
    {"0 Hits (Pure Skill)", "0 Ataques (Só Habilidades)"},
    {"Ready for next raid", "Pronto para próxima Raid"},
    {"Equipping drop team", "Equipando equipe de drop"},
    {"Boss & Safe Chests", "Chefes e Baús Seguros"},
    {"Run Boss Cycle Now", "Executar Ciclo de Chefe Agora"},
    {"Auto Buy Merchants", "Comprar com Comerciantes Automaticamente"},
    {"Auto Claim Rewards", "Resgatar Recompensas"},
    {"Raid Status: Ready", "Raid: Pronta"},
    {"Drop Team: waiting", "Equipe de Drop: aguardando"},
    {"  Cooldown: Ready!", "  Cooldown: pronto!"},
    {"Gems: 0 | Units: 0", "Gemas: 0 | Personagens: 0"},
    {"Left-Click Attack", "Ataque Automático"},
    {"Auto World Travel", "Viagem Automática entre Mundos"},
    {"Auto Reroll Stats", "Reroll de Atributos"},
    {"Report Raid Drops", "Informar Drops das Raids"},
    {"Raids > Drop Team", "Raids > Equipe de Drop"},
    {"World: -\\nMode: -", "Mundo: -\\nModo: -"},
    {"Pior Spirit User", "Priorizar Espírito"},
    {"Auto Repair Gate", "Reparar Portão Automaticamente"},
    {"Fast Auto Summon", "Invocação Automática Rápida"},
    {"Auto-Start Tower", "Iniciar Torre Automaticamente"},
    {"Save Webhook URL", "Salvar URL do Webhook"},
    {"Test Webhook Now", "Testar Webhook Agora"},
    {"Select Traits...", "Selecionar Passivas..."},
    {"  Queued reload!", "  Reinício programado!"},
    {"Retreat on Stop", "Recuar ao Parar"},
    {"Full Auto Quest", "Missões 100% Automáticas"},
    {"Auto NPC Travel", "Viajar até NPCs"},
    {"Roll Stats Once", "Rolar Atributos Uma Vez"},
    {"Auto Roll Trait", "Reroll de Passiva"},
    {"Roll Trait Once", "Rolar Passiva Uma Vez"},
    {"Reset AFK Stats", "Zerar Estatísticas AFK"},
    {"Pick Quest Item", "Escolher Item da Missão"},
    {"Select Location", "Selecionar Local"},
    {"Ready to redeem", "Pronto para resgatar"},
    {"Elemental Tower", "Torre Elemental"},
    {"  Config saved!", "  Configuração salva!"},
    {"Redeem Code(s)", "Resgatar Código(s)"},
    {"Auto Abilities", "Habilidades Automáticas"},
    {"Import & Apply", "Importar e Aplicar"},
    {"No items found", "Nenhum item encontrado"},
    {"Infinite Tower", "Torre Infinita"},
    {"Lobby (Normal)", "Lobby (Normal)"},
    {"  Save error: ", "  Erro ao salvar: "},
    {"Preset missing", "Equipe não configurada"},
    {"Pull Once Now", "Invocar Uma Vez"},
    {"Target Traits", "Passivas Desejadas"},
    {"Export / Copy", "Exportar / Copiar"},
    {"Summon Banner", "Banner de Invocação"},
    {"Summon Count", "Quantidade de Invocações"},
    {"Basic Finish", "Finalizar com Ataque Básico"},
    {"Raid(Quest)", "Raid de Missão"},
    {"Server Mode", "Modo de Servidor"},
    {"Combat Team", "Equipe de Combate"},
    {"  target(s)", "  alvo(s)"},
    {"SKILL CAST", "HABILIDADES"},
    {"Trait Unit", "Personagem para Passiva"},
    {"Trait Pool", "Grupo de Passivas"},
    {"Trait Slot", "Espaço de Passiva"},
    {"Auto Tower", "Torre Automática"},
    {"Auto-Ready", "Pronto Automaticamente"},
    {"Open Chest", "Abrir Baú"},
    {"Boss World", "Mundo do Chefe"},
    {"Instant TP", "TP Instantâneo"},
    {"Questlines", "Linhas de Missões"},
    {"All in Map", "Todos no Mapa"},
    {"Quest Item", "Item da Missão"},
    {"Pull Count", "Quantidade"},
    {"Never Stop", "Nunca Parar"},
    {"Lock Stats", "Bloquear Atributos"},
    {"Cast Delay", "Intervalo entre Habilidades"},
    {"Auto (Fit)", "Automático (Ajustar)"},
    {"Chest held", "Baú aguardando"},
    {"Drop Team", "Equipe de Drop"},
    {"SkillCast", "Habilidades"},
    {"Auto Farm", "Farm Automático"},
    {"Stat Unit", "Personagem para Atributos"},
    {"Auto Raid", "Raid Automática"},
    {"Available", "Disponível"},
    {"Raid Tier", "Nível da Raid"},
    {"Unlimited", "Ilimitado"},
    {"Quest Map", "Mapa das Missões"},
    {" selected", " selecionados"},
    {"Dismantle", "Desmontar"},
    {"Min Grade", "Nota Mínima"},
    {"Intro (0)", "Introdução (0)"},
    {"Return To", "Retornar para"},
    {"Current (", "Atual ("},
    {"Disabled", "Desativado"},
    {"Selected", "Selecionados"},
    {"TP Group", "Grupo de TP"},
    {"Location", "Localização"},
    {" enabled", " ativados"},
    {"End Vote", "Voto Final"},
    {"UI Scale", "Escala da Interface"},
    {"Captured", "Capturado"},
    {"Rewards", "Recompensas"},
    {"General", "Geral"},
    {"AFK BOT", "MODO AFK"},
    {"Webhook", "Webhook"},
    {"Cleared", "Limpo"},
    {"Waiting", "Aguardando"},
    {"Enabled", "Ativado"},
    {"Current", "Atual"},
    {"Default", "Padrão"},
    {"Running", "Executando"},
    {"Refresh", "Atualizar"},
    {"Enemies", "Inimigos"},
    {"Nearest", "Mais Próximo"},
    {"Instant", "Instantâneo"},
    {"Sources", "Origens"},
    {"Booster", "Multiplicador"},
    {"Stop At", "Parar em"},
    {"Holiday", "Feriado"},
    {"Mission", "Missão"},
    {"Quests", "Missões"},
    {"Summon", "Invocação"},
    {"Config", "Configurações"},
    {"Combat", "Combate"},
    {"Server", "Servidor"},
    {"AfkBot", "Modo AFK"},
    {"Manual", "Manual"},
    {"Traits", "Passivas"},
    {"Choose", "Escolher"},
    {"  Idle", "  Inativo"},
    {"Banner", "Banner"},
    {"Normal", "Normal"},
    {"3 Hits", "3 Ataques"},
    {"4 Hits", "4 Ataques"},
    {"World", "Mundos"},
    {"Units", "Personagens"},
    {"Raids", "Raids"},
    {"Boons", "Bônus"},
    {"Tower", "Torre"},
    {"Stage", "Fases"},
    {"Clear", "Limpar"},
    {"Ready", "Pronto"},
    {"Start", "Iniciar"},
    {"Stats", "Atributos"},
    {"Tween", "Movimento Suave"},
    {"Speed", "Velocidade"},
    {"Delay", "Intervalo"},
    {"1 Hit", "1 Ataque"},
    {" Hits", " Ataques"},
    {"Farm", "Farm"},
    {"Boss", "Chefes"},
    {"Raid", "Raid"},
    {"None", "Nenhum"},
    {"Stop", "Parar"},
    {"Unit", "Personagem"},
    {"Tier", "Nível"},
    {"Move", "Movimento"},
    {"Off", "Desligado"},
    {"All", "Todos"},
    {"OFF", "DESLIGADO"},
    {"Map", "Mapa"},
    {"On", "Ligado"},
    {"ON", "LIGADO"},
}
local function b4nTranslate(raw)
    if type(raw) ~= "string" or raw == "" then return raw end
    local translated = raw
    for _, entry in ipairs(B4N_PTBR) do
        local from, to = entry[1], entry[2]
        if from == translated then return to end
        -- Replace contextual longer phrases, not partial words like On/Off/World.
        if from ~= to and #from >= 9 and from:find(" ", 1, true) then
            local pos = 1
            while true do
                local a,b = translated:find(from, pos, true)
                if not a then break end
                translated = translated:sub(1,a-1) .. to .. translated:sub(b+1)
                pos = a + #to
            end
        end
    end
    return translated
end
local function b4nLocalizeObject(obj)
    if obj:IsA("TextBox") then
        obj.PlaceholderText = b4nTranslate(obj.PlaceholderText)
        return
    end
    if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
    local updating = false
    local function refresh()
        if updating or obj.Parent == nil then return end
        local old = obj.Text
        local translated = b4nTranslate(old)
        if old ~= translated then
            updating = true
            obj.Text = translated
            updating = false
        end
    end
    refresh()
    obj:GetPropertyChangedSignal("Text"):Connect(refresh)
end
screenGui.DescendantAdded:Connect(b4nLocalizeObject)
for _, obj in ipairs(screenGui:GetDescendants()) do
    b4nLocalizeObject(obj)
end




local WINDOW_W, WINDOW_H = 1120, 700
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Size, mainFrame.Position = UDim2.fromOffset(WINDOW_W, WINDOW_H), UDim2.fromScale(0.5, 0.5)
mainFrame.BackgroundColor3, mainFrame.BackgroundTransparency, mainFrame.BorderSizePixel, mainFrame.ClipsDescendants, mainFrame.Parent = THEME.bg, 0.02, 0, true, screenGui
addCorner(mainFrame, 16) addStroke(mainFrame, THEME.accent, 0.32)
local mainScale = Instance.new("UIScale", mainFrame)
do
	local function updateResponsiveScale()
		local manualScale = tonumber(state.uiScale) or 0
		if manualScale > 0 then
			mainScale.Scale = math.clamp(manualScale, 0.50, 1.35)
			return
		end
		local cam = workspace.CurrentCamera
		local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
		if vp.X > 0 and vp.Y > 0 then
			mainScale.Scale = math.clamp(math.min((vp.X - 20) / WINDOW_W, (vp.Y - 20) / WINDOW_H, 1), 0.50, 1.0)
		end
	end
	state.updateUiScale = updateResponsiveScale
	updateResponsiveScale()
	if workspace.CurrentCamera then
		table.insert(state.connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale))
	end
end

-- Floating Mobile Toggle Pill (Touch & Mouse draggable)
local mobileToggleBtn = Instance.new("TextButton", screenGui)
mobileToggleBtn.Name = "B4N_Studio_Toggle"
mobileToggleBtn.Size = UDim2.fromOffset(42, 42)
mobileToggleBtn.Position = UDim2.new(0, 14, 0.5, -21)
mobileToggleBtn.BackgroundColor3 = THEME.bg
mobileToggleBtn.BackgroundTransparency = 0.16
mobileToggleBtn.Text = "B"
mobileToggleBtn.TextColor3 = THEME.accentSoft
mobileToggleBtn.Font = Enum.Font.GothamBold
mobileToggleBtn.TextSize = 16
mobileToggleBtn.AutoButtonColor = false
mobileToggleBtn.ZIndex = 90
addCorner(mobileToggleBtn, 12) addStroke(mobileToggleBtn, THEME.accentSoft, 0.45)
do
	local grad = Instance.new("UIGradient", mainFrame)
	grad.Color = ColorSequence.new(Color3.fromRGB(11, 34, 69), Color3.fromRGB(6, 17, 37))
	grad.Rotation = 135
end

local header = Instance.new("Frame")
header.Size, header.BackgroundColor3, header.BackgroundTransparency, header.BorderSizePixel, header.Parent = UDim2.new(1, 0, 0, 56), THEME.sidebar, 0.03, 0, mainFrame
local headerDiv = Instance.new("Frame", header)
headerDiv.Position, headerDiv.Size, headerDiv.BackgroundColor3, headerDiv.BackgroundTransparency, headerDiv.BorderSizePixel = UDim2.new(0,0,1,-1), UDim2.new(1,0,0,1), THEME.border, 0.90, 0

local function mkTrafficDot(xPos, col, glyph)
	local d = Instance.new("TextButton")
	d.Size, d.Position, d.BackgroundColor3, d.Text, d.TextColor3 = UDim2.fromOffset(23, 23), UDim2.fromOffset(xPos, 16), THEME.control, glyph, col
	d.Font, d.TextSize, d.AutoButtonColor, d.Parent = Enum.Font.GothamBold, 16, false, header
	addCorner(d, 6) addStroke(d, THEME.border, 0.76)
    d.MouseEnter:Connect(function() uiTween(d, 0.12, { BackgroundColor3 = THEME.controlHover }) end)
    d.MouseLeave:Connect(function() uiTween(d, 0.12, { BackgroundColor3 = THEME.control }) end)
	return d
end
local closeBtn = mkTrafficDot(WINDOW_W - 34, THEME.red, "×")
local minBtn = mkTrafficDot(WINDOW_W - 64, THEME.text, "−")
local glassBtn = mkTrafficDot(WINDOW_W - 94, THEME.accentSoft, "◈")

local brand = mkLbl(header, UDim2.fromOffset(20, 5), UDim2.fromOffset(42, 43), "♛", THEME.accentSoft, 33, false, Enum.Font.GothamBold)
mkLbl(header, UDim2.fromOffset(70, 4), UDim2.fromOffset(230, 30), "B4N HUB", THEME.text, 23, false, Enum.Font.GothamBold)
mkLbl(header, UDim2.fromOffset(72, 32), UDim2.fromOffset(330, 16), "ANIME CHAMPIONS X  •  AUTOMAÇÃO", THEME.muted, 10, false, Enum.Font.GothamBold)

local statusBadge
do
	local statusPill = Instance.new("Frame", header)
	statusPill.Position, statusPill.Size, statusPill.BackgroundColor3, statusPill.BackgroundTransparency, statusPill.BorderSizePixel = UDim2.new(1,-317,0,15), UDim2.fromOffset(185,26), THEME.control, 0.34, 0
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
	bagBtn.Position, bagBtn.Size, bagBtn.BackgroundColor3, bagBtn.BackgroundTransparency, bagBtn.BorderSizePixel = UDim2.new(1, -410, 0, 15), UDim2.fromOffset(78, 26), THEME.accent, 0.22, 0
	bagBtn.Text, bagBtn.TextColor3, bagBtn.Font, bagBtn.TextSize, bagBtn.AutoButtonColor = "Items", THEME.text, Enum.Font.GothamBold, 11, false
	addCorner(bagBtn, 99) addStroke(bagBtn, THEME.accentSoft, 0.45)
	bagBtn.MouseButton1Click:Connect(function() task.spawn(state.openItemsBag) end)
end

local contentRoot = Instance.new("Frame")
contentRoot.Position, contentRoot.Size, contentRoot.BackgroundTransparency, contentRoot.Parent = UDim2.fromOffset(0, 56), UDim2.new(1, 0, 1, -56), 1, mainFrame

local iconRail = Instance.new("ScrollingFrame", contentRoot)
iconRail.Name = "B4N_IconRail"
iconRail.Position, iconRail.Size = UDim2.fromOffset(8,12), UDim2.new(0,54,1,-24)
iconRail.BackgroundColor3, iconRail.BackgroundTransparency, iconRail.BorderSizePixel = THEME.sidebar, 0.05, 0
iconRail.ScrollBarThickness = 0
iconRail.AutomaticCanvasSize = Enum.AutomaticSize.Y
iconRail.CanvasSize = UDim2.fromOffset(0,0)
addCorner(iconRail, 12) addStroke(iconRail, THEME.accent, 0.75)
local railLayout = Instance.new("UIListLayout", iconRail)
railLayout.Padding, railLayout.SortOrder, railLayout.HorizontalAlignment =
    UDim.new(0,7), Enum.SortOrder.LayoutOrder, Enum.HorizontalAlignment.Center
local railPad = Instance.new("UIPadding", iconRail)
railPad.PaddingTop, railPad.PaddingBottom = UDim.new(0,10), UDim.new(0,10)
local navCaption = mkLbl(contentRoot, UDim2.fromOffset(76, 9), UDim2.fromOffset(180, 16),
    "FUNÇÕES DO HUB", THEME.accentSoft, 10, false, Enum.Font.GothamBold)
local searchBox = Instance.new("TextBox", contentRoot)
searchBox.Name = "BuscaDeFuncoes"
searchBox.Position, searchBox.Size = UDim2.fromOffset(72, 29), UDim2.fromOffset(184, 40)
searchBox.BackgroundColor3, searchBox.BorderSizePixel = THEME.control, 0
searchBox.Font, searchBox.TextSize = Enum.Font.Gotham, 13
searchBox.TextColor3, searchBox.PlaceholderColor3 = THEME.text, THEME.muted
searchBox.Text, searchBox.PlaceholderText, searchBox.ClearTextOnFocus = "", "Buscar função...", false
searchBox.TextXAlignment = Enum.TextXAlignment.Left
addCorner(searchBox, 9) addStroke(searchBox, THEME.border, 0.86)
local searchPadding = Instance.new("UIPadding", searchBox)
searchPadding.PaddingLeft = UDim.new(0, 10)

local sidebar = Instance.new("ScrollingFrame")
sidebar.Position, sidebar.Size, sidebar.BackgroundColor3, sidebar.BackgroundTransparency, sidebar.BorderSizePixel = UDim2.fromOffset(72, 78), UDim2.new(0, 184, 1, -90), THEME.sidebar, 0.06, 0
sidebar.ScrollBarThickness, sidebar.AutomaticCanvasSize, sidebar.CanvasSize, sidebar.Parent = 2, Enum.AutomaticSize.Y, UDim2.fromOffset(0,0), contentRoot
addCorner(sidebar, 10) addStroke(sidebar, THEME.border, 0.88)
do
	local sbLayout = Instance.new("UIListLayout", sidebar) sbLayout.Padding = UDim.new(0, 4) sbLayout.SortOrder = Enum.SortOrder.LayoutOrder
	local sbPad = Instance.new("UIPadding", sidebar) sbPad.PaddingTop, sbPad.PaddingBottom, sbPad.PaddingLeft, sbPad.PaddingRight = UDim.new(0,7), UDim.new(0,7), UDim.new(0,7), UDim.new(0,7)
end

local pageHolder = Instance.new("Frame")
pageHolder.Position, pageHolder.Size, pageHolder.BackgroundTransparency, pageHolder.Parent = UDim2.fromOffset(270, 12), UDim2.new(1, -283, 1, -24), 1, contentRoot

local activePopup = nil
local function closeActiveDropdown() if activePopup then activePopup:Destroy() activePopup = nil end end

local function createCard(parent, pos, size, scrollable)
	local c = Instance.new("ScrollingFrame")
	c.Position, c.Size, c.BackgroundColor3, c.BackgroundTransparency, c.BorderSizePixel, c.Parent = pos, size, THEME.card, 0.05, 0, parent
	c.ScrollBarThickness = 3 c.AutomaticCanvasSize = Enum.AutomaticSize.Y c.CanvasSize = UDim2.fromOffset(0,0)
	addCorner(c, 12) addStroke(c, THEME.border, 0.72)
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
		local popW = math.max(as.X / math.max(mainScale.Scale, 0.5), 220)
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

local pages, tabButtons, tabStrokes, iconButtons, tabIconLabels, railIconColors = {}, {}, {}, {}, {}, {}
local TAB_ICONS = { Inicio="⌂", Farm="⚔", Quests="☷", World="◎", Rewards="✦",
    Summon="◇", Units="♟", Raids="⚔", Defense="⬡", Config="⚙" }
-- Ícones vetoriais: linhas e contornos desenhados no próprio Roblox.
local function drawNeonIcon(parent, key, pos, initialColor)
    local root = Instance.new("Frame", parent)
    root.Size, root.Position = UDim2.fromOffset(28,28), pos
    root.BackgroundTransparency = 1
    local parts = {}
    local function line(x,y,w,h,rotation)
        local p = Instance.new("Frame", root)
        p.Position, p.Size = UDim2.fromOffset(x,y), UDim2.fromOffset(w,h)
        p.BackgroundColor3, p.BorderSizePixel, p.Rotation = initialColor, 0, rotation or 0
        addCorner(p, 2)
        table.insert(parts,p)
    end
    local function outline(x,y,w,h,r,rotation)
        local p = Instance.new("Frame", root)
        p.Position, p.Size = UDim2.fromOffset(x,y), UDim2.fromOffset(w,h)
        p.BackgroundTransparency, p.BorderSizePixel, p.Rotation = 1, 0, rotation or 0
        addCorner(p,r or 3)
        local stroke = addStroke(p,initialColor,0)
        stroke.Thickness = 2
        table.insert(parts,stroke)
    end
    if key == "Inicio" then
        line(3,7,15,2,-38) line(12,7,15,2,38)
        outline(5,12,18,13,2) outline(12,18,5,7,1)
    elseif key == "Farm" or key == "Raids" then
        line(4,13,21,3,45) line(4,13,21,3,-45)
        line(2,21,8,2,45) line(18,21,8,2,-45)
    elseif key == "Quests" then
        outline(5,4,18,21,3) line(9,10,10,2) line(9,15,10,2) line(9,20,7,2)
    elseif key == "World" then
        outline(3,3,22,22,99) line(4,13,20,2)
        outline(9,3,10,22,99)
    elseif key == "Rewards" then
        outline(3,11,22,14,2) line(2,9,24,3)
        line(13,10,2,15) outline(6,4,8,6,99) outline(14,4,8,6,99)
    elseif key == "Summon" then
        outline(7,7,14,14,2,45) line(13,2,2,4) line(13,22,2,4)
    elseif key == "Units" then
        outline(5,5,8,8,99) outline(15,5,8,8,99)
        outline(3,17,11,8,6) outline(14,17,11,8,6)
    elseif key == "Defense" then
        outline(6,5,16,16,4,45) line(13,10,2,11)
    elseif key == "Config" then
        outline(8,8,12,12,99) outline(12,12,4,4,99)
        line(13,1,2,5) line(13,22,2,5)
        line(1,13,5,2) line(22,13,5,2)
    end
    return function(color)
        for _, part in ipairs(parts) do
            if part:IsA("UIStroke") then part.Color = color
            else part.BackgroundColor3 = color end
        end
    end
end
local TAB_LABELS = { Inicio="Início", Farm="Farm", Quests="Missões", World="Mundos",
    Rewards="Recompensas", Summon="Invocação", Units="Personagens",
    Raids="Raids e Torre", Defense="Defesa", Config="Configurações" }
local TAB_SEARCH = { Inicio="painel status", Farm="inimigos gemas chefe", Quests="npc tarefas",
    World="teleporte comerciante", Rewards="codigos presentes", Summon="banner invocar",
    Units="passivas atributos equipe", Raids="raid torre fase", Defense="baus gemas ondas",
    Config="afk habilidades webhook visual" }
local function selectTab(name)
    if not pages[name] then return end
    closeActiveDropdown()
    state.activeTab = name
    for tn, pg in pairs(pages) do pg.Visible = tn == name end
    for tn, bt in pairs(tabButtons) do
        local on = tn == name
        uiTween(bt, 0.14, { BackgroundColor3 = on and THEME.accent or THEME.control,
            BackgroundTransparency = on and 0.12 or 0.48 })
        bt.TextColor3 = on and THEME.bg or THEME.muted
        if tabIconLabels[tn] then tabIconLabels[tn](on and THEME.bg or THEME.accentSoft) end
        if railIconColors[tn] then railIconColors[tn](on and THEME.bg or THEME.accentSoft) end
        if iconButtons[tn] then
            iconButtons[tn].BackgroundColor3 = on and THEME.accent or THEME.sidebar
            iconButtons[tn].TextColor3 = on and THEME.bg or THEME.accentSoft
        end
        bt.Font = on and Enum.Font.GothamBold or Enum.Font.GothamSemibold
        if tabStrokes[tn] then tabStrokes[tn].Color = on and THEME.accentSoft or THEME.border end
    end
    saveConfig()
end
state.goToTab = selectTab
local function createTab(name, order)
	local p = Instance.new("Frame") p.Size, p.BackgroundTransparency, p.Visible, p.Parent = UDim2.new(1,0,1,0), 1, (name == state.activeTab), pageHolder pages[name] = p
	local active = (name == state.activeTab)
	local b = Instance.new("TextButton")
	b.Size, b.LayoutOrder, b.BackgroundColor3, b.BackgroundTransparency, b.Text, b.TextColor3, b.Font, b.TextSize, b.AutoButtonColor, b.Parent =
		UDim2.new(1,0,0,43), order, active and THEME.accent or THEME.control, active and 0.08 or 0.30,
        TAB_LABELS[name] or name, active and THEME.bg or THEME.text,
        active and Enum.Font.GothamBold or Enum.Font.GothamSemibold, 13, false, sidebar
	addCorner(b, 9)
    b.TextXAlignment = Enum.TextXAlignment.Left
    local pad = Instance.new("UIPadding", b)
    pad.PaddingLeft = UDim.new(0, 49)
    b.TextTruncate = Enum.TextTruncate.AtEnd
    tabIconLabels[name] = drawNeonIcon(b, name, UDim2.fromOffset(10,7),
        active and THEME.bg or THEME.accentSoft)
    b.MouseEnter:Connect(function() if state.activeTab ~= name then uiTween(b,0.12,{BackgroundColor3=THEME.controlHover}) end end)
    b.MouseLeave:Connect(function() if state.activeTab ~= name then uiTween(b,0.12,{BackgroundColor3=THEME.control}) end end)
	tabStrokes[name] = addStroke(b, active and THEME.accentSoft or THEME.border, active and 0.30 or 0.86)
    local rb = Instance.new("TextButton", iconRail)
    rb.Name, rb.LayoutOrder = "Icon_" .. name, order
    rb.Size = UDim2.fromOffset(40,40)
    rb.BackgroundColor3 = active and THEME.accent or THEME.sidebar
    rb.BackgroundTransparency, rb.BorderSizePixel = active and 0 or 0.28, 0
    rb.Text, rb.TextColor3 = "", active and THEME.bg or THEME.accentSoft
    rb.TextSize, rb.Font, rb.AutoButtonColor = 20, Enum.Font.GothamBold, false
    addCorner(rb, 9) addStroke(rb, THEME.accentSoft, active and 0.18 or 0.90)
    railIconColors[name] = drawNeonIcon(rb, name, UDim2.fromOffset(6,6), active and THEME.bg or THEME.accentSoft)
    rb.MouseButton1Click:Connect(function() selectTab(name) end)
    iconButtons[name] = rb
	tabButtons[name] = b
	b.MouseButton1Click:Connect(function() selectTab(name) end)
	return p
end

createTab("Inicio",0)
createTab("Farm",1) createTab("Quests",2) createTab("World",3) createTab("Rewards",4)
createTab("Summon",5) createTab("Units",6) createTab("Raids",7) createTab("Defense",8) createTab("Config",9)
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local typed = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
    for key, button in pairs(tabButtons) do
        local title = (TAB_LABELS[key] .. " " .. (TAB_SEARCH[key] or "")):lower()
        button.Visible = typed == "" or title:find(typed, 1, true) ~= nil
    end
end)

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

local uiRefs = {}

-- Visão inicial com atalhos para as rotinas mais usadas.
do
    local homeL = createCard(pages.Inicio, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true)
    local homeR = createCard(pages.Inicio, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
    mkLbl(homeL, UDim2.fromOffset(14,14), UDim2.new(1,-28,0,35),
        "B4N  /  ACX STUDIO", THEME.text, 21, false, Enum.Font.GothamBold)
    mkLbl(homeL, UDim2.fromOffset(14,55), UDim2.new(1,-28,0,58),
        "Todas as rotinas do ACX Studio em um painel organizado em português.",
        THEME.muted, 13, true)
    createPrimaryButton(homeL, "Defesa e baús de gemas", UDim2.fromOffset(12,126),
        UDim2.new(1,-24,0,40), THEME.purple, function() selectTab("Defense") end)
    createPrimaryButton(homeL, "Configurar Raids e Torre", UDim2.fromOffset(12,174),
        UDim2.new(1,-24,0,40), THEME.accent, function() selectTab("Raids") end)
    createPrimaryButton(homeL, "Farm e chefes", UDim2.fromOffset(12,222),
        UDim2.new(1,-24,0,40), THEME.controlHover, function() selectTab("Farm") end)
    mkLbl(homeR, UDim2.fromOffset(14,14), UDim2.new(1,-28,0,30),
        "SESSÃO ATUAL", THEME.accentSoft, 12, false, Enum.Font.GothamBold)
    uiRefs.homeStatus = mkLbl(homeR, UDim2.fromOffset(14,52), UDim2.new(1,-28,0,135),
        "Carregando dados...", THEME.text, 13, true, Enum.Font.GothamSemibold)
    mkLbl(homeR, UDim2.fromOffset(14,208), UDim2.new(1,-28,0,60),
        "A busca lateral filtra as abas. Clique em uma rotina para configurá-la.",
        THEME.muted, 11, true)
    task.spawn(function()
        while state.running and uiRefs.homeStatus.Parent do
            local snap = getDataSnapshot()
            local items = snap and snap.Items or {}
            local mode = workspace:GetAttribute("GamemodeId") or "overworld"
            uiRefs.homeStatus.Text = string.format(
                "Modo: %s\nGemas: %s\nDefesa: %s\nRaid: %s",
                mode, tostring(items.gems or "—"),
                state.autoDefense and "Ligada" or "Desligada",
                state.autoRaid and "Ligada" or "Desligada")
            task.wait(1)
        end
    end)
end

-- 1. FARM PAGE
do
	local farmSubBar = Instance.new("Frame", pages.Farm) farmSubBar.Size, farmSubBar.BackgroundTransparency = UDim2.new(1,0,0,28), 1
	local farmSubViews, farmSubBtns = {}, {}
	if state.farmSubTab ~= "Combat" and state.farmSubTab ~= "Boss" then state.farmSubTab = "Combat" end
	local fCombV = makeSubTabBtn(farmSubBar, pages.Farm, farmSubBtns, farmSubViews, "Combat", "Mob Farm & Abilities", 1, 2, state.farmSubTab, function(k) state.farmSubTab = k end)
	local fBossV = makeSubTabBtn(farmSubBar, pages.Farm, farmSubBtns, farmSubViews, "Boss", "Boss & Safe Chests", 2, 2, state.farmSubTab, function(k) state.farmSubTab = k end)

	local farmL, farmR = createCard(fCombV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true), createCard(fCombV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
	createStateButton(farmL, "Auto Farm", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoFarm", function(on) if not on then cancelActiveTween() state.currentTarget=nil state.clickedTarget=nil retreatUnits() statusBadge.Text="  Idle" end end)
	uiRefs.enemyDropdown = createDropdown({ parent=farmL, title="Enemies", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.selectedEnemies, getItems=scanEnemyChoices, getDisplayText=function() local c=0 for _ in pairs(state.selectedEnemies) do c=c+1 end return c==0 and "None" or (c.." selected") end })
	uiRefs.farmWorldDropdown = createDropdown({ parent=farmL, title="World", pos=UDim2.fromOffset(8,80), size=UDim2.new(1,-16,0,28), multi=false, stateKey="farmWorld", getItems=getWorldChoices, getDisplayText=function() return state.farmWorld=="Current" and ("Current ("..resolveWorldName("Current")..")") or state.farmWorld end })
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
	
end

-- Defesa: layout inspirado no painel azul neon escolhido pelo usuário.
do
    local function panel(parent, pos, size, highlighted)
        local f = Instance.new("Frame", parent)
        f.Position, f.Size = pos, size
        f.BackgroundColor3 = highlighted and THEME.controlHover or THEME.card
        f.BackgroundTransparency, f.BorderSizePixel = 0.04, 0
        addCorner(f, 12)
        addStroke(f, highlighted and THEME.accent or THEME.border,
            highlighted and 0.24 or 0.72)
        return f
    end

    local hero = panel(pages.Defense, UDim2.fromOffset(0,0),
        UDim2.new(1,0,0,98), true)
    local heroGrad = Instance.new("UIGradient", hero)
    heroGrad.Color = ColorSequence.new(Color3.fromRGB(10,55,91),
        Color3.fromRGB(8,25,55))
    heroGrad.Rotation = 0
    hero.ClipsDescendants = true
    local heroArt = Instance.new("ImageLabel", hero)
    heroArt.Name = "ArteDefesa"
    heroArt.Position = UDim2.new(1,-355,0,-22)
    heroArt.Size = UDim2.fromOffset(350,175)
    heroArt.BackgroundTransparency = 1
    heroArt.ImageTransparency = 0.03
    heroArt.ScaleType = Enum.ScaleType.Fit
    heroArt.ZIndex = 2
    task.spawn(function()
        if type(getcustomasset) ~= "function" or type(writefile) ~= "function" then return end
        local path = "B4N_ACX_Studio_PT/b4n_defense_hero.png"
        if type(isfile) ~= "function" or not isfile(path) then
            if type(makefolder) == "function" then pcall(makefolder, "B4N_ACX_Studio_PT") end
            local ok, bytes = pcall(function()
                return game:HttpGet("https://raw.githubusercontent.com/italo157/B4n-HUB/58801af9106210681c68b541be521dbee3e69f69/anime-champions-x/assets/b4n_defense_hero.png")
            end)
            if not ok or type(bytes) ~= "string" or #bytes < 10000 then return end
            if not pcall(writefile, path, bytes) then return end
        end
        local ok, asset = pcall(getcustomasset, path)
        if ok and type(asset) == "string" and heroArt.Parent then heroArt.Image = asset end
    end)
    local emblem = mkLbl(hero, UDim2.fromOffset(19,14), UDim2.fromOffset(64,68),
        "⬡", THEME.accentSoft, 56, false, Enum.Font.GothamBold,
        Enum.TextXAlignment.Center)
    emblem.TextStrokeColor3 = THEME.accent
    emblem.TextStrokeTransparency = 0.45
    mkLbl(hero, UDim2.fromOffset(92,14), UDim2.fromOffset(380,42),
        "DEFESA", THEME.accentSoft, 31, false, Enum.Font.GothamBold)
    mkLbl(hero, UDim2.fromOffset(94,57), UDim2.fromOffset(390,23),
        "Automação completa do modo Defesa", THEME.text, 13)

    local autoPanel = panel(pages.Defense, UDim2.fromOffset(0,109),
        UDim2.new(1,0,0,69), true)
    mkLbl(autoPanel, UDim2.fromOffset(18,11), UDim2.fromOffset(42,45),
        "✦", THEME.red, 29, false, Enum.Font.GothamBold,
        Enum.TextXAlignment.Center)
    mkLbl(autoPanel, UDim2.fromOffset(70,9), UDim2.new(1,-295,0,29),
        "Auto Defesa", THEME.text, 18, false, Enum.Font.GothamBold)
    mkLbl(autoPanel, UDim2.fromOffset(71,38), UDim2.new(1,-310,0,18),
        "Baús, inimigos, ondas e cartas da Defesa.", THEME.muted, 11)
    createToggleRow(autoPanel, "Ativar", UDim2.new(1,-160,0,17),
        UDim2.fromOffset(143,35), state.autoDefense, THEME.accent,
        function(on)
            state.autoDefense = on
            state.lastDefenseQueue = 0
            saveConfig()
        end)

    local priority = panel(pages.Defense, UDim2.fromOffset(0,189),
        UDim2.new(1,0,0,91), false)
    mkLbl(priority, UDim2.fromOffset(15,8), UDim2.new(1,-30,0,20),
        "PRIORIDADE DE AÇÕES", THEME.text, 13, false, Enum.Font.GothamBold)
    local labels = { "1   BAÚS DE GEMAS", "2   INIMIGOS", "3   PRÓXIMA ONDA" }
    for i, label in ipairs(labels) do
        local item = panel(priority, UDim2.new((i-1)/3, i==1 and 14 or 7, 0,37),
            UDim2.new(1/3,-21,0,43), i==1)
        mkLbl(item, UDim2.fromOffset(10,2), UDim2.new(1,-20,1,-4),
            label, i==1 and THEME.accentSoft or THEME.text, 12,
            false, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    end

    local gems = panel(pages.Defense, UDim2.fromOffset(0,291),
        UDim2.new(0.5,-6,0,82), false)
    mkLbl(gems, UDim2.fromOffset(18,10), UDim2.fromOffset(52,57),
        "◇", THEME.accentSoft, 42, false, Enum.Font.GothamBold,
        Enum.TextXAlignment.Center)
    mkLbl(gems, UDim2.fromOffset(77,10), UDim2.new(1,-93,0,22),
        "BAÚS DE GEMAS NO MAPA", THEME.muted, 11, false, Enum.Font.GothamBold)
    uiRefs.defenseChestCount = mkLbl(gems, UDim2.fromOffset(78,33),
        UDim2.new(1,-94,0,37), "0", THEME.accentSoft, 28, false, Enum.Font.GothamBold)

    local wave = panel(pages.Defense, UDim2.new(0.5,6,0,291),
        UDim2.new(0.5,-6,0,82), false)
    mkLbl(wave, UDim2.fromOffset(17,10), UDim2.fromOffset(52,57),
        "≋", THEME.accentSoft, 42, false, Enum.Font.GothamBold,
        Enum.TextXAlignment.Center)
    mkLbl(wave, UDim2.fromOffset(77,10), UDim2.new(1,-93,0,22),
        "ONDA ATUAL", THEME.muted, 11, false, Enum.Font.GothamBold)
    uiRefs.defenseWave = mkLbl(wave, UDim2.fromOffset(78,33),
        UDim2.new(1,-94,0,37), "—", THEME.accentSoft, 28, false, Enum.Font.GothamBold)

    local cards = panel(pages.Defense, UDim2.fromOffset(0,384),
        UDim2.new(1,0,0,160), false)
    mkLbl(cards, UDim2.fromOffset(16,9), UDim2.new(1,-32,0,23),
        "CARTAS DA DEFESA", THEME.text, 14, false, Enum.Font.GothamBold)
    mkLbl(cards, UDim2.fromOffset(16,32), UDim2.new(1,-32,0,19),
        "O hub escolhe imediatamente a carta central de dano.", THEME.muted, 11)
    local cardNames = { "1   ESQUERDA", "2   DANO", "3   DIREITA" }
    local symbols = { "◇", "⚔", "⬡" }
    for i = 1,3 do
        local card = panel(cards,
            UDim2.new((i-1)/3, i==1 and 13 or 6, 0,58),
            UDim2.new(1/3,-20,0,88), i==2)
        mkLbl(card, UDim2.fromOffset(12,10), UDim2.fromOffset(43,66),
            symbols[i], i==2 and THEME.accentSoft or THEME.muted,
            30, false, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
        mkLbl(card, UDim2.fromOffset(58,11), UDim2.new(1,-68,0,25),
            cardNames[i], i==2 and THEME.accentSoft or THEME.text,
            12, false, Enum.Font.GothamBold)
        mkLbl(card, UDim2.fromOffset(58,39), UDim2.new(1,-68,0,40),
            i==2 and "Escolha automática" or "Disponível na rodada",
            THEME.muted, 10, true)
    end

    local footer = panel(pages.Defense, UDim2.fromOffset(0,555),
        UDim2.new(1,0,0,55), false)
    mkLbl(footer, UDim2.fromOffset(15,8), UDim2.fromOffset(178,19),
        "ATIVIDADE EM TEMPO REAL", THEME.accentSoft, 10, false, Enum.Font.GothamBold)
    uiRefs.defenseStatus = mkLbl(footer, UDim2.fromOffset(194,6),
        UDim2.new(1,-210,0,43), "Defesa aguardando...", THEME.text, 12,
        true, Enum.Font.GothamSemibold)
    task.spawn(function()
        while state.running and uiRefs.defenseStatus.Parent do
            uiRefs.defenseStatus.Text = state.autoDefense
                and (state.defenseStatus or "Defesa ligada. Aguardando partida...")
                or "Defesa desligada."
            uiRefs.defenseChestCount.Text = tostring(state.defenseChestCount or 0)
            local waveNumber = workspace:GetAttribute("DefenseWave")
                or workspace:GetAttribute("Wave") or workspace:GetAttribute("CurrentWave")
            uiRefs.defenseWave.Text = tostring(waveNumber or "—")
            task.wait(0.5)
        end
    end)
end

-- 2. QUESTS PAGE
do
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
end

-- 3. WORLD PAGE (Teleports & Auto Merchants)
do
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
end

-- 4. REWARDS PAGE
do
	local rwL, rwR = createCard(pages.Rewards, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(pages.Rewards, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	createToggleRow(rwL, "Auto Claim Rewards", UDim2.fromOffset(8,10), UDim2.new(1,-16,0,32), state.autoClaimRewards, THEME.green, function(v) state.autoClaimRewards=v end)
	createDropdown({ parent=rwL, title="Sources", pos=UDim2.fromOffset(8,48), size=UDim2.new(1,-16,0,30), multi=true, setTable=state.rewardSources, getItems=function() return CHOICES.REWARD_SOURCE end, getDisplayText=function() local c=0 for _,v in pairs(state.rewardSources) do if v then c=c+1 end end return c.." enabled" end })
	createPrimaryButton(rwL, "Claim All Selected Now", UDim2.fromOffset(8,86), UDim2.new(1,-16,0,32), THEME.accent, function() task.spawn(runAutoClaimRewards, statusBadge, true) end)
	createToggleRow(rwL, "Auto Collect Christmas Gifts (30m)", UDim2.fromOffset(8,124), UDim2.new(1,-16,0,30), state.autoChristmasGifts, THEME.amber, function(v) state.autoChristmasGifts=v if v then state.lastChristmasGiftCheck=0 end end)
	mkLbl(rwL, UDim2.fromOffset(10,160), UDim2.new(1,-20,0,96), "Daily Bonus, Holiday Calendar, Milestones, Season Pass, Countdown Pack, Free Store Claims, Discoveries & Christmas Gifts.", THEME.muted, 11, true)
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
end

-- 5. SUMMON PAGE
do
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
end

-- 6. UNITS & ROLL TRAIT PAGE
do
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
	createToggleRow(uR, "Safety Guard (Keep Mythic/Secret)", UDim2.fromOffset(8,136), UDim2.new(1,-16,0,28), state.traitSafetyGuard, THEME.amber, function(v) state.traitSafetyGuard=v end)
	uiRefs.traitRollBtn = createStateButton(uR, "Auto Roll Trait", UDim2.fromOffset(8,168), UDim2.new(1,-16,0,32), "autoTraitReroll")
	createPrimaryButton(uR, "Roll Trait Once", UDim2.fromOffset(8,204), UDim2.new(1,-16,0,28), THEME.accent, function() task.spawn(runTraitRerollStep, statusBadge) end)
	uiRefs.unitTraitInfoLbl = mkLbl(uR, UDim2.fromOffset(10,238), UDim2.new(1,-20,0,84), "Tokens: 0 | Holiday: 0\nTrait Unit: None", Color3.fromRGB(147,197,253), 11, true, Enum.Font.GothamSemibold)
end

-- 8. RAIDS, TOWER & STAGES PAGE
do
	local raidSubBar = Instance.new("Frame", pages.Raids) raidSubBar.Size, raidSubBar.BackgroundTransparency = UDim2.new(1,0,0,28), 1
	local raidSubViews, raidSubBtns = {}, {}
	local rV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Raid", "Raid", 1, 6, state.raidsSubTab, function(k) state.raidsSubTab=k end)
	local bV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Boons", "Boons", 2, 6, state.raidsSubTab, function(k) state.raidsSubTab=k end)
	local twV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Tower", "Tower", 3, 6, state.raidsSubTab, function(k) state.raidsSubTab=k end)
	local stV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Stage", "Raid(Quest)", 4, 6, state.raidsSubTab, function(k) state.raidsSubTab=k end)
	local svV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Server", "Server", 5, 6, state.raidsSubTab, function(k) state.raidsSubTab=k end)
	local teamsV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Times", "Times", 6, 6, state.raidsSubTab, function(k) state.raidsSubTab=k end)

	local rL, rR = createCard(rV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true), createCard(rV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
	createStateButton(rL, "Auto Raid", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoRaid")
	createDropdown({ parent=rL, title="Raid", pos=UDim2.fromOffset(8,44), size=UDim2.new(1,-16,0,28), multi=false, stateKey="raidBaseId", getItems=getRaidChoices, getDisplayText=function() local bid = state.raidBaseId if not bid or bid == "" or bid == "offered" then return "Offered (Use Priority)" end local b=RaidRunConfig and RaidRunConfig.getBase and RaidRunConfig.getBase(bid) if b and b.displayName then return b.displayName end for _,fb in ipairs(CHOICES.FALLBACK_RAIDS) do if fb.value==bid then return fb.label end end return bid end })
	createDropdown({ parent=rL, title="Tier", pos=UDim2.fromOffset(8,76), size=UDim2.new(1,-16,0,28), multi=false, stateKey="raidTier", getItems=getRaidTierChoices, getDisplayText=function() return state.raidTier==0 and "Intro (0)" or ("Tier "..state.raidTier) end })
	createToggleRow(rL, "Farm Other on Raid Wait", UDim2.fromOffset(8,108), UDim2.new(1,-16,0,28), state.raidWaitFallbackFarm, THEME.amber, function(v) state.raidWaitFallbackFarm=v end)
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
					if mi.UserInputType == Enum.UserInputType.MouseMovement or mi.UserInputType == Enum.UserInputType.Touch then
						local relY = ((mi.Position.Y - raidMapScroll.AbsolutePosition.Y) / math.max(mainScale.Scale, 0.5)) + raidMapScroll.CanvasPosition.Y
						local ni = math.clamp(math.floor((relY - 4) / (rowH + 3)) + 1, 1, #state.raidPriority)
						if ni ~= curI then curI = ni row.Position = UDim2.fromOffset(4, (curI - 1) * (rowH + 3) + 4) end
					end
				end)
				ec = UserInputService.InputEnded:Connect(function(ei)
					if ei.UserInputType == Enum.UserInputType.MouseButton1 or ei.UserInputType == Enum.UserInputType.Touch then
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
	local teamsCard = createCard(teamsV, UDim2.fromOffset(0,0), UDim2.new(1,0,1,0), true)
	createToggleRow(teamsCard, "Time de sorte no baú final", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), state.raidChestSwapTeam, THEME.amber, function(v)
		state.raidChestSwapTeam = v
		saveConfig()
	end)
	createDropdown({parent=teamsCard, title="Equipe de combate", pos=UDim2.fromOffset(8,52), size=UDim2.new(1,-16,0,30),
		multi=false, stateKey="raidCombatTeamSlot", getItems=raidTeamChoices,
		onToggle=function(v) state.raidCombatTeamSlot=v saveConfig() end,
		getDisplayText=function() local n=tonumber(state.raidCombatTeamSlot) or 0 return n > 0 and ("Equipe " .. n) or "Manual" end})
	createDropdown({parent=teamsCard, title="Equipe de sorte", pos=UDim2.fromOffset(8,92), size=UDim2.new(1,-16,0,30),
		multi=false, stateKey="raidLootTeamSlot", getItems=raidTeamChoices,
		onToggle=function(v) state.raidLootTeamSlot=v saveConfig() end,
		getDisplayText=function() local n=tonumber(state.raidLootTeamSlot) or 0 return n > 0 and ("Equipe " .. n) or "Manual" end})
	createPrimaryButton(teamsCard, "Registrar time EQUIPADO como COMBATE", UDim2.fromOffset(8,136), UDim2.new(1,-16,0,30), THEME.accent,
		function() raidCaptureEquipped("combat") end)
	createPrimaryButton(teamsCard, "Registrar time EQUIPADO como SORTE", UDim2.fromOffset(8,174), UDim2.new(1,-16,0,30), THEME.green,
		function() raidCaptureEquipped("loot") end)
	local teamsStatus = mkLbl(teamsCard, UDim2.fromOffset(12,214), UDim2.new(1,-24,0,82),
		"Aguardando configuração", THEME.muted, 12, true, Enum.Font.GothamSemibold)
	task.spawn(function()
		while state.running and teamsStatus.Parent do
			local combat, loot = raidCombatIds(), raidLootIds()
			teamsStatus.Text = "Combate: " .. (combat and (#combat .. " personagens OK") or "não registrado")
				.. "  |  Sorte: " .. (loot and (#loot .. " personagens OK") or "não registrado")
				.. "\n" .. tostring(state.raidTeamStatus)
			task.wait(0.8)
		end
	end)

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
				local stI, curI = idx, idx row.BackgroundColor3 = THEME.accent row.ZIndex = 20
				local mc, ec
				mc = UserInputService.InputChanged:Connect(function(mi)
					if mi.UserInputType == Enum.UserInputType.MouseMovement or mi.UserInputType == Enum.UserInputType.Touch then
						local ni = math.clamp(math.floor(((mi.Position.Y - boonScroll.AbsolutePosition.Y) + boonScroll.CanvasPosition.Y) / (boonRowH + 3)) + 1, 1, #list)
						if ni ~= curI then curI = ni row.Position = UDim2.fromOffset(4, (curI - 1) * (boonRowH + 3) + 4) end
					end
				end)
				ec = UserInputService.InputEnded:Connect(function(ei)
					if ei.UserInputType == Enum.UserInputType.MouseButton1 or ei.UserInputType == Enum.UserInputType.Touch then
						mc:Disconnect() ec:Disconnect()
						if curI ~= stI then local mv = table.remove(list, stI) table.insert(list, curI, mv) if state.autoExecuteOnTeleport then saveConfig() end end
						uiRefs.rebuildBoonListUI()
					end
				end)
			end)
			createPrimaryButton(row, "^", UDim2.new(1,-52,0,3), UDim2.fromOffset(22,20), THEME.card, function() if idx>1 then list[idx],list[idx-1]=list[idx-1],list[idx] if state.autoExecuteOnTeleport then saveConfig() end uiRefs.rebuildBoonListUI() end end).TextSize = 10
			createPrimaryButton(row, "v", UDim2.new(1,-26,0,3), UDim2.fromOffset(22,20), THEME.card, function() if idx<#list then list[idx],list[idx+1]=list[idx+1],list[idx] if state.autoExecuteOnTeleport then saveConfig() end uiRefs.rebuildBoonListUI() end end).TextSize = 10
		end
		boonScroll.CanvasSize = UDim2.fromOffset(0, #list * (boonRowH + 3) + 10)
	end
	createPrimaryButton(boonsCard, "Reset Default Order", UDim2.new(1,-138,0,4), UDim2.fromOffset(130,24), THEME.control, function() state.boonPriority=getDefaultBoonPriority() if state.autoExecuteOnTeleport then saveConfig() end uiRefs.rebuildBoonListUI() end)

	do
		local twL, twR = createCard(twV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(twV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
		createStateButton(twL, "Auto Tower", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoTower")
		createDropdown({ parent=twL, title="Tower", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="towerId", getItems=function() return CHOICES.TOWER_TYPE end, getDisplayText=function() return state.towerId == "elemental" and "Elemental Tower" or "Infinite Tower" end })
		createToggleRow(twR, "Auto-Start Tower", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.towerAutoStart, THEME.green, function(v) state.towerAutoStart=v end)
		createToggleRow(twR, "Auto-Engage Waves & TP", UDim2.fromOffset(8,44), UDim2.new(1,-16,0,30), state.towerAutoEngage, THEME.green, function(v) state.towerAutoEngage=v end)
		createToggleRow(twR, "Auto-Claim On Result", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), state.towerAutoClaim, THEME.green, function(v) state.towerAutoClaim=v end)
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
		local svL, svR = createCard(svV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(svV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
		createDropdown({ parent=svL, title="Return To", pos=UDim2.fromOffset(8,10), size=UDim2.new(1,-16,0,30), multi=false, stateKey="returnServerMode", getItems=function() return CHOICES.RETURN_SERVER_MODE end, getDisplayText=function() for _,c in ipairs(CHOICES.RETURN_SERVER_MODE) do if c.value==state.returnServerMode then return c.label end end return "Lobby (Normal)" end })
		createToggleRow(svL, "Join On Raid Cooldown", UDim2.fromOffset(8,46), UDim2.new(1,-16,0,30), state.autoReturnPostRun, THEME.green, function(v) state.autoReturnPostRun=v end)
		createPrimaryButton(svL, "Save Current Server as Private", UDim2.fromOffset(8,84), UDim2.new(1,-16,0,30), THEME.accent, function() local isX = (type(identifyexecutor) == "function" and tostring(identifyexecutor()):lower():find("xeno") ~= nil) state.savedServerPlaceId=game.PlaceId state.savedServerJobId=game.JobId state.savedServerIsPrivate=(not isX) and (game.PrivateServerId~="" or game.PrivateServerOwnerId~=0) or false state.customReturnFailed=false state.customReturnPending=false saveConfig() statusBadge.Text="  Saved current server!" end)
		createPrimaryButton(svL, "Return to Picked Server Now", UDim2.fromOffset(8,120), UDim2.new(1,-16,0,30), THEME.green, function() state.customReturnFailed=false state.customReturnPending=false state.lastReturnAttempt=0 if not returnToCustomServer(statusBadge) then statusBadge.Text="  No custom server saved" end end)
		createPrimaryButton(svL, "Join Emptiest Server Now", UDim2.fromOffset(8,156), UDim2.new(1,-16,0,30), THEME.purple, function() task.spawn(function() local gmNow=workspace:GetAttribute("GamemodeId") or "overworld" local pid=(gmNow=="overworld") and game.PlaceId or (state.preRunPlaceId>0 and state.preRunPlaceId or state.savedServerPlaceId) if not teleportToEmptiestServer(pid, statusBadge, false) then statusBadge.Text="  No emptier public server found" end end) end)
		uiRefs.serverInfoLbl = mkLbl(svR, UDim2.fromOffset(10,10), UDim2.new(1,-20,1,-20), "Current Job: -\nPre-Run Job: -\nSaved Private: -", Color3.fromRGB(147,197,253), 11, true, Enum.Font.Code)
	end
end

-- 9. CONFIG PAGE
do
	local cfgSubBar = Instance.new("Frame", pages.Config) cfgSubBar.Size, cfgSubBar.BackgroundTransparency = UDim2.new(1,0,0,28), 1
	local cfgSubViews, cfgSubBtns = {}, {}
	if state.configSubTab ~= "General" and state.configSubTab ~= "SkillCast" and state.configSubTab ~= "AfkBot" and state.configSubTab ~= "Webhook" then state.configSubTab = "General" end
	local gV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "General", "General", 1, 4, state.configSubTab, function(k) state.configSubTab=k end)
	local scV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "SkillCast", "SKILL CAST", 2, 4, state.configSubTab, function(k) state.configSubTab=k end)
	local aV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "AfkBot", "AFK BOT", 3, 4, state.configSubTab, function(k) state.configSubTab=k end)
	local wV = makeSubTabBtn(cfgSubBar, pages.Config, cfgSubBtns, cfgSubViews, "Webhook", "Webhook", 4, 4, state.configSubTab, function(k) state.configSubTab=k end)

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
				local stI, curI = idx, idx row.BackgroundColor3 = THEME.accent row.ZIndex = 20
				local mc, ec
				mc = UserInputService.InputChanged:Connect(function(mi)
					if mi.UserInputType == Enum.UserInputType.MouseMovement or mi.UserInputType == Enum.UserInputType.Touch then
						local ni = math.clamp(math.floor(((mi.Position.Y - sc.AbsolutePosition.Y) + sc.CanvasPosition.Y) / (rowH + 4)) + 1, 1, #list)
						if ni ~= curI then curI = ni row.Position = UDim2.fromOffset(4, (curI - 1) * (rowH + 4) + 4) end
					end
				end)
				ec = UserInputService.InputEnded:Connect(function(ei)
					if ei.UserInputType == Enum.UserInputType.MouseButton1 or ei.UserInputType == Enum.UserInputType.Touch then
						mc:Disconnect() ec:Disconnect()
						if curI ~= stI then local mv = table.remove(list, stI) table.insert(list, curI, mv) saveConfig() end
						uiRefs.rebuildTaskPriorityUI()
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
			username = "B4N HUB | ACX",
			embeds = {
				{
					title = title,
					color = color,
					fields = fields,
					footer = { text = os.date("B4N HUB • %Y-%m-%d %H:%M:%S") },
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
end

-- Live Refresh & Controls
local function updateLiveLabels()
	if state.updateAfkStats then state.updateAfkStats() end
	if not (mainFrame.Visible and contentRoot.Visible) then return end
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
    local env = (getgenv and getgenv()) or _G
    env.__B4N_STUDIO_SHOW = nil
    env.__B4N_STUDIO_VERSION = nil
    env.__B4N_STUDIO_LOADING = nil
    env.__B4N_STUDIO_TP_KEY = nil
	closeActiveDropdown() state.running=false state.autoFarm=false state.fullAutoQuest=false state.autoGetQuests=false
	state.autoBoss=false state.autoSummon=false state.autoTraitReroll=false state.autoStatReroll=false state.autoEquipBestBase=false state.autoRaid=false state.autoStage=false state.autoTower=false
	if state.applyAfkBlackScreen then state.applyAfkBlackScreen(false) end
	cancelActiveTween() if shouldRetreat then retreatUnits() end for _, c in ipairs(state.connections) do pcall(function() c:Disconnect() end) end pcall(function() screenGui:Destroy() end)
end
do
	local env = (getgenv and getgenv()) or _G
	env.__ACX_SHUTDOWN = function() shutdownHub(false) end
    env.__B4N_STUDIO_SHOW = function()
        if not state.running or not screenGui.Parent or not mainFrame.Parent then return false end
        screenGui.Enabled = true
        mainFrame.Visible = true
        mainFrame.Size = UDim2.fromOffset(WINDOW_W, WINDOW_H)
        mainFrame.Position = UDim2.fromScale(0.5, 0.5)
        contentRoot.Visible = true
        mobileToggleBtn.Visible = false
        return true
    end
    env.__B4N_STUDIO_LOADING = nil
end
closeBtn.MouseButton1Click:Connect(function() shutdownHub(true) end)
table.insert(state.connections, UserInputService.InputBegan:Connect(function(inp, gpe)
	if not gpe and inp.KeyCode == Enum.KeyCode.RightShift then
		closeActiveDropdown()
		mainFrame.Visible = not mainFrame.Visible
	end
end))
do
	local pDrag, pMoved, pStart, pPos = false, false, nil, nil
	table.insert(state.connections, mobileToggleBtn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			pDrag = true pMoved = false pStart = i.Position pPos = mobileToggleBtn.Position
		end
	end))
	table.insert(state.connections, UserInputService.InputChanged:Connect(function(i)
		if pDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - pStart
			if d.Magnitude > 6 then pMoved = true end
			mobileToggleBtn.Position = UDim2.new(pPos.X.Scale, pPos.X.Offset + d.X, pPos.Y.Scale, pPos.Y.Offset + d.Y)
		end
	end))
	table.insert(state.connections, UserInputService.InputEnded:Connect(function(i)
		if pDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			pDrag = false
			if not pMoved then closeActiveDropdown() mainFrame.Visible = not mainFrame.Visible end
		end
	end))
end
do
	local dragging, dStart, sPos
	table.insert(state.connections, header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then closeActiveDropdown() dragging=true dStart=i.Position sPos=mainFrame.Position end end))
	table.insert(state.connections, UserInputService.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=(i.Position-dStart)/math.max(mainScale.Scale,0.5) mainFrame.Position=UDim2.new(sPos.X.Scale,sPos.X.Offset+d.X,sPos.Y.Scale,sPos.Y.Offset+d.Y) end end))
	table.insert(state.connections, UserInputService.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end))
end

uiRefs.rebuildBoonListUI()
updateLiveLabels()
do
	local net = ReplicatedStorage:FindFirstChild("Network")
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
	if not state.running or state.autoDefense then return end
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
end
task.spawn(function()
	while state.running do
		local okF, errF = xpcall(state.fastStep, debug.traceback)
		if not okF then warn("[ACX FastLoop]", errF) task.wait(0.5) end
		task.wait((state.autoSummon or state.autoTraitReroll or state.autoStatReroll) and 0.05 or 0.25)
	end
end)

-- Defesa Solo: baús de gemas atacáveis têm prioridade absoluta sobre os inimigos.
do
    local function fire(name, ...)
        local net = ReplicatedStorage:FindFirstChild("Network")
        local remote = net and net:FindFirstChild(name)
        if remote and remote:IsA("RemoteEvent") then
            pcall(function(...) remote:FireServer(...) end, ...)
        end
    end
    local function isGemChest(model)
        if not model or not model:IsA("Model") then return false end
        local terms = { model.Name }
        for _, key in ipairs({ "EnemyId", "UnitId", "DisplayName", "TargetId", "Type", "Category" }) do
            local value = model:GetAttribute(key)
            if type(value) == "string" then table.insert(terms, value) end
        end
        for _, tag in ipairs(CollectionService:GetTags(model)) do table.insert(terms, tag) end
        local name = table.concat(terms, " "):lower():gsub("[_%-%s]+", "")
        local gem = name:find("gem", 1, true) or name:find("gema", 1, true)
        local chest = name:find("chest", 1, true) or name:find("crate", 1, true)
            or name:find("box", 1, true) or name:find("bau", 1, true)
        return gem ~= nil and chest ~= nil
    end
    local function nearestGemChest(origin)
        local chosen, distance, count = nil, math.huge, 0
        local hostiles = scanEcsUnits()
        local function consider(model)
            if not (isGemChest(model) and isEnemyAlive(model)) then return end
            count = count + 1
            local part = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            if not part then return end
            local d = (part.Position - origin).Magnitude
            if d < distance then chosen, distance = model, d end
        end
        for model in pairs(hostiles) do consider(model) end
        -- Algumas instâncias expõem baús atacáveis sem registrar o modelo no ECS.
        if not chosen and (os.clock() - (state.lastDefenseChestScan or 0)) >= 3.0 then
            state.lastDefenseChestScan = os.clock()
            state.defenseChestFallback = {}
            for _, model in ipairs(workspace:GetDescendants()) do
                if model:IsA("Model") and isGemChest(model) then
                    table.insert(state.defenseChestFallback, model)
                end
            end
        end
        if not chosen then
            for _, model in ipairs(state.defenseChestFallback or {}) do consider(model) end
        end
        state.defenseChestCount = count
        return chosen
    end
    -- Seleção visual dos bônus: o modo Defesa mostra cartas como a Raid, mas
    -- algumas versões usam um estado de interface diferente do RaidIntermission.
    local function chooseDefenseCardUi()
        if (os.clock() - (state.lastDefenseCardScanAt or 0)) < 0.35 then return false end
        state.lastDefenseCardScanAt = os.clock()
        local options = {}
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= EXISTING_GUI_NAME then
                for _, button in ipairs(gui:GetDescendants()) do
                    if button:IsA("GuiButton") and button.Visible and button.Active
                        and button.AbsoluteSize.X > 20 and button.AbsoluteSize.Y > 12 then
                        local path = button.Name:lower()
                        local parent = button.Parent
                        local visible = true
                        while parent and parent ~= gui do
                            path = path .. " " .. parent.Name:lower()
                            if parent:IsA("GuiObject") and not parent.Visible then visible = false break end
                            parent = parent.Parent
                        end
                        local text = (button:IsA("TextButton") and button.Text or "")
                        local context = (gui.Name .. " " .. path):lower()
                        local defenseCards = context:find("defense", 1, true)
                            or context:find("intermission", 1, true)
                            or context:find("upgrade", 1, true)
                            or context:find("boon", 1, true)
                        if visible and defenseCards and (path:find("card", 1, true)
                            or path:find("upgrade", 1, true)
                            or path:find("boon", 1, true)
                            or path:find("choice", 1, true)
                            or path:find("option", 1, true)) then
                            local lower = (path .. " " .. text):lower()
                            if not (lower:find("close", 1, true)
                                or lower:find("skip", 1, true)
                                or lower:find("exit", 1, true)
                                or lower:find("back", 1, true)
                                or lower:find("reroll", 1, true)
                                or lower:find("detail", 1, true)) then
                                local cardText = text
                                for _, child in ipairs((button.Parent or button):GetDescendants()) do
                                    if child:IsA("TextLabel") and child.Visible then
                                        cardText = cardText .. " " .. child.Text
                                    end
                                end
                                local ranking = cardText:lower()
                                local score = ranking:find("gem", 1, true) and 3
                                    or (ranking:find("damage", 1, true)
                                        or ranking:find("dano", 1, true)) and 2 or 1
                                table.insert(options, { button=button, score=score,
                                    label=cardText:sub(1,70), gui=gui })
                            end
                        end
                    end
                end
            end
        end
        -- Exige várias opções visíveis para não clicar em menus permanentes.
        if #options < 2 then state.lastDefenseCardUiKey = nil return false end
        table.sort(options, function(a,b)
            return a.button.AbsolutePosition.X < b.button.AbsolutePosition.X
        end)
        local selected = options[math.ceil(#options / 2)]
        local key = tostring(selected.gui) .. ":" .. tostring(selected.button)
            .. ":" .. selected.label
        if state.lastDefenseCardUiKey == key
            and (os.clock() - (state.lastDefenseCardUiAt or 0)) < 0.9 then
            return true
        end
        local btn = selected.button
        local p = btn.AbsolutePosition + btn.AbsoluteSize * 0.5
        local clicked = pcall(function()
            VirtualInputManager:SendMouseButtonEvent(p.X,p.Y,0,true,game,0)
            VirtualInputManager:SendMouseButtonEvent(p.X,p.Y,0,false,game,0)
        end)
        if not clicked and type(firesignal) == "function" then
            clicked = pcall(firesignal, btn.Activated)
        end
        if clicked then
            state.lastDefenseCardUiKey = key
            state.lastDefenseCardUiAt = os.clock()
            state.defenseStatus = "Carta escolhida: " .. selected.label
            return true
        end
        return false
    end

    function state.defenseStep()
        local mode = workspace:GetAttribute("GamemodeId") or "overworld"
        if mode == "defense" then
            if handleMatchResultsVote(statusBadge, "retry", 5) then
                state.defenseStatus = "Resultado: repetindo Defesa Solo..."
                return
            end
            if chooseDefenseCardUi() then return end
            local activeCards, voted = handleRaidIntermission(statusBadge, true, true)
            if activeCards then
                state.defenseStatus = voted and "Carta votada; aguardando próxima onda..."
                    or "Cartas disponíveis; tentando seleção..."
                return
            end
            local _, _, hrp = getCharacterParts()
            local chest = hrp and nearestGemChest(hrp.Position)
            if chest then
                if state.defenseCurrentChest ~= chest then
                    state.defenseCurrentChest = chest
                    fire("RetreatUnits")
                end
                state.defenseStatus = "Baú de gemas primeiro: " .. chest.Name
                engageWaveEnemy(chest, statusBadge, "Defesa / Baú:")
                return
            end
            state.defenseCurrentChest = nil
            if (os.clock() - (state.lastWaveRequest or 0)) >= 5 then
                state.lastWaveRequest = os.clock()
                fire("Defense_RequestNextWave")
            end
            local target = hrp and findNearestInstanceEnemy(hrp.Position, false)
            if target then
                state.defenseStatus = "Atacando: " .. target.Name
                engageWaveEnemy(target, statusBadge, "Defesa:")
            else
                state.defenseStatus = "Aguardando próxima onda..."
            end
        elseif mode == "overworld" and (os.clock() - (state.lastDefenseQueue or 0)) >= 20 then
            state.lastDefenseQueue = os.clock()
            state.defenseStatus = "Iniciando Defesa Solo..."
            statusBadge.Text = "  Defesa: iniciando partida solo..."
            fire("Lobby_SetChosenDefense", nil)
            task.wait(2)
            if state.autoDefense and state.running
                and (workspace:GetAttribute("GamemodeId") or "overworld") == "overworld" then
                fire("Lobby_SetReady", true)
            end
        end
    end
    task.spawn(function()
        while state.running do
            if state.autoDefense then
                local ok, err = xpcall(state.defenseStep, debug.traceback)
                if not ok then
                    state.defenseStatus = "Erro na Defesa: " .. tostring(err)
                    warn("[B4N Defense]", err)
                    task.wait(1)
                end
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
	if state.autoClaimFinishedQuests and (os.clock() - state.lastClaimQuestCheck) >= 2.0 then
		state.lastClaimQuestCheck = os.clock()
		local okQ, errQ = xpcall(autoClaimFinishedQuestsAction, debug.traceback)
		if not okQ then warn("[ACX QuestClaim]", errQ) end
	end
	local gm = workspace:GetAttribute("GamemodeId") or "overworld"
	-- A Defesa usa seu próprio ciclo; outras filas ficam suspensas enquanto ela está ativa.
	if state.autoDefense then return end
	if state.autoRaid or state.autoStage or state.autoTower or (state.fullAutoQuest and state.includeStageQuests) then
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
				local allowOther = (topTask ~= "autoRaid" and topTask ~= "autoStage" and topTask ~= "autoTower") or (topTask == "autoRaid" and state.raidNoOfferedMatch and state.raidWaitFallbackFarm ~= false)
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
						if state.fullAutoQuest and activeQWorld and state.autoWorldTravel then
							state.huntingMiniBossWorld = nil
							ensureWorldTravel(activeQWorld, statusBadge)
							wn = activeQWorld
						elseif (state.prioritizeOverworldBoss or state.hopForMiniBoss) and state.autoFarm and not state.fullAutoQuest then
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
						if (state.prioritizeOverworldBoss or state.hopForMiniBoss) and state.autoFarm and not state.fullAutoQuest then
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
						if not skipCombat and not targetValid then
							state.currentTarget = nil state.clickedTarget = nil
							target, _, isQ, campF = getBestTarget(hrp.Position, activeQKws, (not state.fullAutoQuest) or state.autoFarm or allowAnyMob)
							state.currentTarget = target
						end
						if target then
							local tH = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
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
							statusBadge.Text = string.format("  [Quest] Moving to camp: %s", campF.campName)
							moveToCFrame(hrp, CFrame.new(campF.position + Vector3.new(0, 0, 6)), false)
						else
							cancelActiveTween()
							statusBadge.Text = state.fullAutoQuest and "  Quest target not found" or "  No matching enemies in filter"
						end
					end
				else cancelActiveTween() statusBadge.Text = "  Waiting for character..." end
			end
end
task.spawn(function()
	while state.running do
		local okM, errM = xpcall(state.mainStep, debug.traceback)
		if not okM then warn("[ACX MainLoop]", errM) task.wait(0.5) end
		task.wait(0.15)
	end
end)
