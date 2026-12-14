-- B4N HUB | Anime Champions X | Interface PT-BR | Dual Team Raid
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

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local EXISTING_GUI_NAME = "B4N_HUB_ACX"
-- Singleton v1.3.7-beta3: clicking Execute again must not restart an active farm.
-- The preflight happens before the previous-session shutdown and before any UI setup.
local b4nBootEnv = (type(getgenv) == "function" and getgenv()) or _G
local function b4nFindRunningGui()
    local containers = { PlayerGui }
    local okCore, core = pcall(function() return game:GetService("CoreGui") end)
    if okCore and core then table.insert(containers, core) end
    local okHui, hui = pcall(function()
        if type(gethui) == "function" then return gethui() end
    end)
    if okHui and hui then table.insert(containers, hui) end
    for _, parent in ipairs(containers) do
        local ok, old = pcall(function() return parent:FindFirstChild(EXISTING_GUI_NAME) end)
        if ok and old and old:IsA("ScreenGui") and old.Parent then return old end
    end
end
local b4nAlreadyRunning = b4nFindRunningGui()
if b4nAlreadyRunning then
    -- A single ScreenGui is not enough: an existing panel might be minimized, hidden or offscreen.
    local frame = b4nAlreadyRunning:FindFirstChild("MainFrame")
    if frame and frame:IsA("GuiObject") then
        local restored=false
        if type(b4nBootEnv.__ACX_SHOW_PANEL) == "function" then
            local ok, response=pcall(b4nBootEnv.__ACX_SHOW_PANEL)
            restored=ok and response==true
        end
        if not restored then
            pcall(function()
                b4nAlreadyRunning.Enabled=true
                b4nAlreadyRunning.DisplayOrder=100000
                frame.Visible=true
                frame.AnchorPoint=Vector2.new(0.5,0.5)
                frame.Position=UDim2.fromScale(0.5,0.5)
                local float=b4nAlreadyRunning:FindFirstChild("B4N_HUB_Toggle")
                if float then float.Visible=false end
            end)
        end
        print("[B4N HUB] Painel restaurado na tela; farm existente preservado.")
        return
    end
    -- When GUI construction is still in progress, do not start another instance.
    if type(b4nBootEnv.__B4N_HUB_BOOT_AT)=="number"
       and os.clock()-b4nBootEnv.__B4N_HUB_BOOT_AT<20 then
        print("[B4N HUB] Painel ainda abrindo; aguarde renderizacao do jogo.")
        return
    end
    -- Old/corrupted placeholder without a main window: remove and let a new instance boot.
    pcall(function() b4nAlreadyRunning:Destroy() end)
end
local b4nNow = os.clock()
if type(b4nBootEnv.__B4N_HUB_BOOT_AT) == "number"
   and b4nNow - b4nBootEnv.__B4N_HUB_BOOT_AT < 20 then
    print("[B4N HUB] Inicio anterior ainda em andamento; novo clique ignorado.")
    return
end
b4nBootEnv.__B4N_HUB_BOOT_AT = b4nNow
do
    local env = b4nBootEnv
    if type(env.__ACX_SHUTDOWN) == "function" then pcall(env.__ACX_SHUTDOWN) end
end
local okH0, hui0 = pcall(function() return gethui and gethui() end)
for _, c in ipairs({ PlayerGui, okH0 and hui0 or nil }) do
	if c then local o = c:FindFirstChild(EXISTING_GUI_NAME) if o then o:Destroy() end end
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
	running = true, activeTab = "Farm", farmSubTab = "Combat", raidsSubTab = "Raid",
	autoFarm = false, autoClick = true, autoAbilities = false,
    infinityFarmEnabled = false, infinityInstantTP = true, infinityPhase = "INATIVO", infinityStatus = "Pronto para iniciar",
    infinityLastGems = nil, infinitySessionStart = 0, infinitySessionGems = 0, infinitySpiritKills = 0, infinityCurrentCampKey = nil,
    infinityGemWorld="Ant Invasion", infinityPendingSpiritChest=nil, infinitySpiritChestRetryAt=0,
    infinityTeamLog={}, giftRestorePending=false, giftNextRecoveryTryAt=0,
    infinitySyncTeamOnTeleport=true, infinityPreEngageCount=0, infinityLastPreEngageAt=0,
    infinityNextSpiritProbeAt=0, infinitySpiritProbeStartedAt=0, infinityGemWorldResolved=nil,
    infinitySpiritChestHold=nil, infinitySpiritCollectWorkerActive=false,
    infinitySpiritClaimedAt=-1000, infinitySpiritChestWorkerRetryAt=0,
	spiritUserDropTeam = true, spiritDropBusy=false, spiritLastBossPosition=nil, spiritDropStatus="Aguardando Spirit User", spiritDropRestorePending=nil,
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
    giftLastSpawnUnix = 0, giftEventPending = false, giftBusy = false,
    giftBusyUntilUnix = 0, giftCombatSnapshot = {}, giftLastResult = "Aguardando evento",
    giftRaidSamples = {}, giftRaidAverageSec = 360, giftRaidRunStartUnix = 0,
    giftRaidMeasured = false, giftSpawnPeriodSec = 1800, giftSafetyBufferSec = 90,
    giftLastAttemptUnix = 0, giftActiveTickUnix=0, giftHandledTickUnix=0,
    giftAnnouncementWorlds={}, giftOriginWorld=nil,
    giftSweepWorlds={}, giftSweepIndex=0, giftSweepTick=0,
    fpsHudEnabled = true,
	rewardSources = { daily_bonus=true, holiday_calendar=true, milestones=true, season_pass=true, countdown_pack=true, free_store=true, discoveries=true, gifts=false },
	lastRewardCheck = 0,
	autoSummon = false, summonBanner = "alien", summonCount = 10, summonBooster = "none", summonDelay = 0.1,
	skipAnimation = true, stopSummonTargets = {}, autoLockHigh = true, autoDismantle = false,
	dismantleRarities = { Common=true, Rare=true }, lastSummonTime = 0,
	autoTraitReroll = false, traitUnitUid = nil, traitSlot = 1, traitPool = "normal", targetTraits = {}, traitSafetyGuard = true, traitMinTokens = 0, lastTraitTime = 0,
	unitSelectedUid = nil, unitFeedFruit = "auto", unitBulkRarities = { Common=true, Rare=true }, unitShinyGuard = true,
	autoStatReroll = false, statLocks = {}, statTargetGrade = "S", lastStatTime = 0,
	autoEquipBestBase = false, lastEquipCheck = 0,
	dualTeamRaid = false, combatTeamIndex = 0, dropTeamIndex = 0, slotTeamIds = {}, combatTeamIds = {}, dropTeamIds = {}, dualTeamBusy = false, dualTeamStatus = "Disabled",
	autoRaid = false, raidBaseId = "offered", raidTier = 1, raidAutoStart = true, raidAutoEngage = true, raidSafeWeepingBud = false, raidAutoRotate=true, lastBudRetreatAt = 0,
	raidRotationFailed={}, raidOfferDayKey=nil, raidQueuePendingAt=nil, raidQueuePendingBase=nil, raidRecoveryRetryAt=0, raidRotationStatus="Auto-rotacao ativada",
	raidPriority = {}, raidSelectedMaps = {}, raidNoOfferedMatch = false,
	autoVoteBoons = true, autoReadyNextStage = true, boonPriority = getDefaultBoonPriority(),
	boonLabTargetId = "", boonLabForceUnlisted = false, boonLabStatus = "Aguardando cartas da Raid", boonLabProbe = nil,
	lastRaidAction = 0, lastIntermissionVoted = "", raidCooldownEnd = 0, raidCooldownUnixEnd = 0, raidWaitFallbackFarm = true, raidWaitWarped = false,
    raidStayInRaidOnCooldown = true, raidCooldownHoldMatchAt = nil, raidCooldownHoldUntil = nil,
    raidCooldownHoldPhase = nil, raidCooldownHoldLastLogAt = 0, raidCooldownHoldTrace = {},
    raidCooldownHoldLastProbeAt = 0, raidCooldownHoldLastVisibleAt = 0,
    raidCooldownHoldInvisibleLastLogAt = 0, raidFinalChestCompleted = false,
    raidRetryAfterDefeat = true, raidDefeatDetected = false, raidDefeatResultLogged = false, raidRegroupOnly = false,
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
    towerElementalDrop = false, towerElementalDropStatus = "Desativado",
    elementalTowerClaimBusy = false, elementalTowerClaimComplete = false,
	pendingTowerResult = nil, lastTowerAction = 0,
	autoStage = false, stageMissionId = "alien_rescue", stageAutoStart = true, stageAutoEngage = true,
	autoSkipCutscenes = true, afterMatchVote = "retry", lastCutsceneSkip = 0,
	returnServerMode = "lobby", savedServerPlaceId = 0, savedServerJobId = "", savedServerIsPrivate = false,
	preRunPlaceId = 0, preRunJobId = "", preRunIsPrivate = false,
	pendingPostRunReturn = false, autoReturnPostRun = true, lastReturnAttempt = 0,
	customReturnPending = false, customReturnAttemptAt = 0, customReturnFailed = false, customReturnFailedAt = 0,
	autoExecuteOnTeleport = true, queuedTeleportHook = false, antiAfk = true, connections = {},
    fpsPreset = "Off", fpsTextures = false, fpsShadows = false, fpsParticles = false,
    fpsPostFX = false, fpsMaterials = false, fpsStatus = "Desativada",
	configSubTab = "General", uiScale = 0, afkBlackScreen = false, afkSessionSeconds = 0,
	afkEarnedGems = 0, afkEarnedGold = 0, afkEarnedMedals = 0,
	afkLastGems = nil, afkLastGold = nil, afkLastMedals = nil,
	afkLastTickAt = 0, afkLastSaveAt = 0, afkHiddenGuis = {},
	webhookEnabled = false, webhookRaidDrops = true, webhookUrl = "", webhookInterval = 300, lastWebhookUnix = 0, webhookSending = false, webhookLastStatus = "Ready",
	raidRunDrops = {}, raidSessionDrops = {},
}

-- Persistence & Auto-Execute on Teleport
local CFG_FOLDER, CFG_PATH = "ACXStudio", "ACXStudio/config.json"
local PERSIST_KEYS = {
	"activeTab","infinityFarmEnabled","infinityInstantTP","infinitySyncTeamOnTeleport","infinityGemWorld","giftRestorePending","farmSubTab","raidsSubTab","configSubTab","uiScale","autoFarm","autoClick","autoAbilities","abilitySlots","smartCastEnabled","shieldBreakSlots","shieldBrokenSlots","smartBudgetCast","smartBudgetBasicHits","questPriority","prioritizeOverworldBoss","prioritizeGemCamps","hopForMiniBoss","spiritUserDropTeam","moveMode",
	"autoWorldTravel","autoRetreatOnStop","farmWorld","maxRange","tweenSpeed","abilityInterval","selectedEnemies",
	"autoOpenChests","openKeyChests","autoGetQuests","fullAutoQuest","includeDailyQuests","includeWeeklyQuests","includeStageQuests",
	"autoClaimFinishedQuests","autoNpcTravel","questMap","selectedQuestlines","autoBoss","bossWorld","autoRepairGate",
	"autoChallengeBoss","autoOpenChest","selectedMerchants","selectedMerchantItems","merchantItemQtys","autoBuyMerchants",
	"autoClaimRewards","autoChristmasGifts","giftLastSpawnUnix","giftEventPending","giftBusyUntilUnix","giftCombatSnapshot","giftLastResult","giftRaidSamples","giftRaidAverageSec","giftRaidRunStartUnix","giftRaidMeasured","giftSafetyBufferSec","giftActiveTickUnix","giftHandledTickUnix","giftOriginWorld","fpsHudEnabled","rewardSources","autoSummon","summonBanner","summonCount","summonBooster","summonDelay","skipAnimation",
	"stopSummonTargets","autoLockHigh","autoDismantle","dismantleRarities","traitUnitUid","traitSlot","targetTraits",
	"traitSafetyGuard","traitPool","traitMinTokens","unitSelectedUid","unitFeedFruit","unitBulkRarities","unitShinyGuard","statLocks","statTargetGrade","autoEquipBestBase",
	"dualTeamRaid","combatTeamIndex","dropTeamIndex","slotTeamIds","combatTeamIds","dropTeamIds","autoRaid","raidBaseId","raidTier","raidAutoStart","raidAutoEngage","raidSafeWeepingBud","raidAutoRotate","raidPriority","raidSelectedMaps","raidWaitFallbackFarm","raidStayInRaidOnCooldown","raidRetryAfterDefeat","raidCooldownUnixEnd","taskPriority","autoVoteBoons","autoReadyNextStage","boonPriority","boonLabTargetId","boonLabForceUnlisted","antiAfk",
	"autoTower","towerId","towerAutoStart","towerAutoEngage","towerAutoClaim","towerElementalDrop",
	"autoStage","stageMissionId","stageAutoStart","stageAutoEngage","autoSkipCutscenes","afterMatchVote",
	"returnServerMode","savedServerPlaceId","savedServerJobId","savedServerIsPrivate","preRunPlaceId","preRunJobId","preRunIsPrivate","pendingPostRunReturn",
	"autoReturnPostRun","autoExecuteOnTeleport","fpsPreset","fpsTextures","fpsShadows","fpsParticles","fpsPostFX","fpsMaterials","afkBlackScreen","afkSessionSeconds","afkEarnedGems","afkEarnedGold","afkEarnedMedals","afkLastGems","afkLastGold","afkLastMedals","webhookEnabled","webhookRaidDrops","webhookUrl","lastWebhookUnix",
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
		if state.raidSelectedMaps[id] == nil then state.raidSelectedMaps[id] = true end
	end
	state.raidPriority = clean
end

function state.getOfferedRaidCandidates()
    -- Inspect current daily offerings every new lobby attempt, including
    -- the daily 05:00 rotation. Never assume a stored Raid stays available.
    local set,order,found={}, {},false
    local okD,day=pcall(function()return QuestsConfig and QuestsConfig.dailyCurrentDay and QuestsConfig.dailyCurrentDay()end)
    if not okD then day=nil end
    if day~=nil then
        local dayText=tostring(day)
        if state.raidOfferDayKey and state.raidOfferDayKey~=dayText then
            state.raidRotationFailed={}
            state.raidQueuePendingAt=nil
            state.raidQueuePendingBase=nil
            state.raidRotationStatus="Dia de Raids atualizado: "..dayText
            warn("[B4N Raid] "..state.raidRotationStatus)
        end
        state.raidOfferDayKey=dayText
    end
    if RaidRunConfig and RaidRunConfig.offeredPairs and day~=nil then
        local ok,pairsNow=pcall(RaidRunConfig.offeredPairs,day)
        if ok and type(pairsNow)=="table" then
            for _,pair in ipairs(pairsNow) do
                local id=type(pair)=="table" and pair.baseId or nil
                if type(id)=="string" and id~="" and not set[id] then
                    set[id]=true
                    table.insert(order,id)
                    found=true
                end
            end
        end
    end
    state.syncRaidMapSettings()
    local out,added={},{}
    local rotate=state.raidAutoRotate~=false
    local now=os.clock()
    local blocked=state.raidRotationFailed or {}
    local function add(id,unlisted,disabled)
        if type(id)~="string" or id=="" or id=="offered" or added[id] then return end
        if (tonumber(blocked[id]) or 0)>now then return end
        if not disabled and state.raidSelectedMaps[id]==false then return end
        if found and not set[id] and not unlisted then return end
        added[id]=true
        table.insert(out,id)
    end
    local pref=state.raidBaseId
    if pref=="offered" or pref=="" then pref=nil end
    if pref then
        local event=false
        if RaidRunConfig and RaidRunConfig.isEventBase then
            local o,v=pcall(RaidRunConfig.isEventBase,pref)
            event=o and v==true
        end
        if not rotate or not found or set[pref] or event then
            add(pref,(not rotate) or event,true)
        end
    end
    for _,id in ipairs(state.raidPriority or {}) do
        add(id,(not rotate) or (not found),false)
    end
    for _,id in ipairs(order) do add(id,false,false) end
    if rotate and #out==0 then
        for _,id in ipairs(order) do add(id,false,true) end
    end
    if not found and #out==0 and not rotate then add("marines",true,true) end
    if #out>0 and pref and pref~=out[1] then
        state.raidRotationStatus="Selecionada "..tostring(pref).." indisponivel; proxima "..out[1]
    end
    return out, found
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

-- Anti-AFK (Idled hook + periodic VirtualUser/VIM heartbeat)
do
	local function pulseAntiAfk()
		if not state.antiAfk then return end
		local okVU, vu = pcall(game.GetService, game, "VirtualUser")
		if okVU and vu then
			pcall(function()
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
			end)
		elseif VirtualInputManager then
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

-- B4N HUB: reload THIS hub after teleport, never ACX Studio upstream.
-- Queue prior to departure; persisted state is restored in the destination.
local B4N_ONLINE_URL = "https://raw.githubusercontent.com/italo157/B4n-HUB/main/anime-champions-x/carregar-BoonLab-v1.3.7-beta24.lua"
local B4N_QUEUE_BODY = [[
task.spawn(function()
    if not game:IsLoaded() then game.Loaded:Wait() end
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
    if not player.Character then player.CharacterAdded:Wait() end
    task.wait(1)
    -- Queue requests cannot always be removed from the executor after creation.
    -- Check persisted shutdown state in the new place BEFORE loading anything.
    local function b4nResumeAllowed()
        if type(readfile) ~= "function" then
            warn("[B4N HUB] Sem readfile para confirmar estado de fechamento; nao recarregando.")
            return false
        end
        local ok, raw = pcall(readfile, "ACXStudio/config.json")
        if not ok or type(raw) ~= "string" then return false end
        local good, data = pcall(function()
            return game:GetService("HttpService"):JSONDecode(raw)
        end)
        return good and type(data) == "table" and data.autoExecuteOnTeleport == true
    end
    if not b4nResumeAllowed() then
        warn("[B4N HUB] Recarga cancelada: hub foi fechado ou autoexecucao desligada.")
        return
    end
    local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/main/anime-champions-x/carregar-BoonLab-v1.3.7-beta24.lua"
    -- Unique query prevents stale HTTP caches from reloading v0.9 after teleport.
    local fresh = url .. "?b4n=" .. tostring(os.time())
    local ok, body = pcall(function() return game:HttpGet(fresh) end)
    if not ok or type(body) ~= "string" or #body < 1000 then
        warn("[B4N HUB] Falha ao baixar script apos teleportar.", tostring(body))
        return
    end
    local loaded, func = pcall(loadstring, body)
    if not loaded or type(func) ~= "function" then
        warn("[B4N HUB] Falha ao carregar script apos teleportar.")
        return
    end
    -- Recheck after network delay, in case user closed the hub while downloading.
    if not b4nResumeAllowed() then return end
    local ran, why = pcall(func)
    if not ran then warn("[B4N HUB] Falha ao executar script apos teleportar: ", tostring(why)) end
end)
]]
local function queueTeleportReload()
    local qFunc = queue_on_teleport or queueonteleport
    if type(qFunc) ~= "function" and type(syn) == "table" then qFunc = syn.queue_on_teleport end
    if type(qFunc) ~= "function" and type(fluxus) == "table" then qFunc = fluxus.queue_on_teleport end
    if type(qFunc) ~= "function" then
        state.teleportResumeStatus = "Executor sem queue_on_teleport"
        return false
    end
    local env = (getgenv and getgenv()) or _G
    local key = tostring(game.PlaceId) .. ":" .. tostring(game.JobId)
    if env.__B4N_TP_KEY == key then return true end
    local ok, err = pcall(qFunc, B4N_QUEUE_BODY)
    if not ok then
        state.teleportResumeStatus = "Falha ao preparar recarga: " .. tostring(err)
        warn("[B4N HUB]", state.teleportResumeStatus)
        return false
    end
    env.__B4N_TP_KEY = key
    state.teleportResumeStatus = "Recarga automatica preparada"
    return true
end

local function syncAutoExecuteSetup()
    local ok, err = saveConfig()
    if not ok then warn("[B4N HUB] Config nao salva antes do teleport:", tostring(err)) end
    if not state.queuedTeleportHook then
        state.queuedTeleportHook = true
        table.insert(state.connections, LocalPlayer.OnTeleport:Connect(function(teleportState)
            if teleportState == Enum.TeleportState.Started then
                saveConfig()
                if state.autoExecuteOnTeleport then queueTeleportReload() end
            end
        end))
    end
    if state.autoExecuteOnTeleport then queueTeleportReload() end
end

-- Enabled automatically for people who had the old default disabled.
-- The UI toggle can still explicitly turn it off during the session.
state.autoExecuteOnTeleport = true
task.defer(syncAutoExecuteSetup)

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
	if (not state.autoWorldTravel and not state.giftBusy) or not targetWorld or targetWorld == "All" then return end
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
	if not prompt or not prompt.Parent then return end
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

function state._fn_getWorldChoices()
	local opts = { {label="Current World",value="Current"}, {label="All Worlds",value="All"} }
	local maps = workspace:FindFirstChild("Maps")
	if maps then for _, m in ipairs(maps:GetChildren()) do table.insert(opts, {label=m.Name,value=m.Name}) end end
	return opts
end

function state._fn_getRarityChoices()
	local order = (RarityConfig and RarityConfig.ORDER) or { "Common","Rare","Epic","Legendary","Mythic","Secret" }
	local out = {}
	for _, r in ipairs(order) do
		local d = (RarityConfig and RarityConfig.getDisplayName and RarityConfig.getDisplayName(r)) or r
		table.insert(out, { label = d, value = r })
	end
	return out
end

function state._fn_getBannerChoices()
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

function state._fn_getTraitChoices()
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

function state._fn_getAbilitySlotChoices()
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
		local now=os.time()
        local announced=state.giftAnnouncementWorlds
        if type(announced)=="table" then
            for worldId,expiry in pairs(announced) do
                if type(worldId)=="string" and worldId~="" and (tonumber(expiry) or 0)>=now then
                    worlds[worldId]=true
                else
                    announced[worldId]=nil
                end
            end
        end
        -- Older notifications are hints, not permanent active-present flags.
        if type(state.christmasGiftArea)=="string" and state.christmasGiftArea~=""
            and (tonumber(state.giftLastSpawnUnix) or 0)>now-210 then
            worlds[state.christmasGiftArea]=true
        end
        -- The event state is not always populated, even while breakable presents
        -- are visibly spawned. Discover actual live gift enemies as a fallback.
        local detected=state.giftScanLiveModels and state.giftScanLiveModels() or {}
        if #detected>0 then
            for _,target in ipairs(detected) do
                local hum=target.Parent and target:FindFirstChildOfClass("Humanoid")
                if target.Parent and (not hum or hum.Health>0) then
                    local wid=worldOfInstance(target) or
                        (LocalPlayer:GetAttribute("OverworldWorldId") or resolveWorldName("Current"))
                    if type(wid)=="string" and wid~="" then
                        worlds[wid]=true
                    end
                end
            end
            state.giftDetectionSource="Presente visivel no mapa"
        elseif next(worlds) then
            state.giftDetectionSource="Evento anunciado"
        else
            state.giftDetectionSource="Aguardando presentes"
        end
		local count=0
        for _ in pairs(worlds) do count+=1 end
        state.giftWorldCount=count
		return worlds
	end

	state.giftGetWorlds = getStandingChristmasGiftWorlds


    -- Identify live, breakable gifts from names, IDs, tags and hostile ECS units.
    -- Decorative Christmas props without enemy/health markers are excluded.
    local function b4nGiftNameLike(inst)
        if not inst then return false end
        local name=tostring(inst.Name or ""):lower()
        local parts={name}
        for _,key in ipairs({"CharacterId","EnemyId","UnitId","MonsterId","TypeId","DisplayName"}) do
            local ok,v=pcall(function()return inst:GetAttribute(key)end)
            if ok and v then table.insert(parts,tostring(v):lower()) end
        end
        local label=table.concat(parts," "):gsub("[^%w]","")
        return label:find("christmasgift",1,true)~=nil
            or label:find("xmasgift",1,true)~=nil
            or label:find("holidaygift",1,true)~=nil
            or label:find("giftbox",1,true)~=nil
            or label:find("presentbox",1,true)~=nil
            or label:find("christmaspresent",1,true)~=nil
            or label:find("xmaspresent",1,true)~=nil
            or label:find("gift",1,true)~=nil
            or label:find("present",1,true)~=nil
    end
    local function b4nGiftTagged(inst)
        if not inst then return false end
        for _,tag in ipairs({"ChristmasGift","ChristmasGifts","HolidayGift","XmasGift","GiftEnemy"}) do
            local ok,yes=pcall(function()return inst:HasTag(tag)end)
            if ok and yes then return true end
        end
        return false
    end
    local b4nGiftCache={time=-100,models={}}
    local function b4nGiftScanLiveModels(force)
        if not force and (os.clock()-b4nGiftCache.time)<2 then return b4nGiftCache.models end
        local found,seen={},{}
        local hostiles=scanEcsUnits()
        local function consider(model,fromTaggedPart)
            if not model or seen[model] or not model.Parent or not model:IsA("Model") then return end
            seen[model]=true
            local nameMatch=b4nGiftNameLike(model)
            local tagMatch=fromTaggedPart==true or b4nGiftTagged(model)
            if not nameMatch and not tagMatch then return end
            local hum=model:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health<=0 then return end
            local enemy=(hostiles[model]~=nil)
            -- A name alone is ambiguous: decorative gifts must not be attacked.
            local strongName=model.Name:lower():gsub("[^%w]","")
            local hasRoot=model:FindFirstChild("HumanoidRootPart")~=nil
            local hp=model:GetAttribute("Health") or model:GetAttribute("MaxHealth")
            local strongEnemy=hasRoot and (strongName:find("christmasgift",1,true)
                or strongName:find("xmasgift",1,true)
                or strongName:find("giftbox",1,true))
            if not (enemy or tagMatch or hum or hp or strongEnemy) then return end
            if isChampionModel(model) then return end
            local part=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                or model:FindFirstChildWhichIsA("BasePart",true)
            if part then table.insert(found,model) end
        end
        for model in pairs(hostiles) do consider(model) end
        for _,tag in ipairs({"ChristmasGift","ChristmasGifts","HolidayGift","XmasGift","GiftEnemy"}) do
            for _,inst in ipairs(CollectionService:GetTagged(tag)) do
                local model=inst:IsA("Model") and inst or inst:FindFirstAncestorOfClass("Model")
                consider(model,true)
            end
        end
        -- Workspaces may not expose Christmas models through the client gift state.
        -- Cache this expensive fallback for 2s to keep Potato PCs responsive.
        for _,inst in ipairs(workspace:GetDescendants()) do
            if inst:IsA("Model") then
                -- Fast name prefilter: skip six attribute lookups for most
                -- world models on low-spec PCs.
                local n=inst.Name:lower()
                if n:find("gift",1,true) or n:find("present",1,true)
                    or n:find("xmas",1,true) or n:find("christmas",1,true) then
                    consider(inst)
                end
            end
        end
        b4nGiftCache.time=os.clock()
        b4nGiftCache.models=found
        return found
    end
    state.giftScanLiveModels=b4nGiftScanLiveModels

    local function isChristmasGiftModel(inst,worldId)
        if not inst or not inst.Parent then return false end
        if worldId and worldId~="All" and not isModelInWorld(inst,worldId) then return false end
        return b4nGiftTagged(inst) or b4nGiftNameLike(inst)
    end
    local function findChristmasGiftTarget(worldId)
        -- Cached live model detection is shared with event discovery.
        for _,model in ipairs(b4nGiftScanLiveModels()) do
            local hum=model.Parent and model:FindFirstChildOfClass("Humanoid")
            if (not hum or hum.Health>0) and isChristmasGiftModel(model,worldId) then
                local part=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                    or model:FindFirstChildWhichIsA("BasePart",true)
                if part then return model,part,true end
            end
        end
        return nil,nil,false
    end

	function state.claimChristmasGiftsInOverworld(statusLabel, forcedWorlds)
		local targetWorlds = forcedWorlds or getStandingChristmasGiftWorlds()
		if next(targetWorlds) == nil then
            state.giftLastResult="Nao foi encontrado inimigo-presente; procurando novamente"
			state.christmasGiftArea = nil
			return 0
		end
		local opened = 0
        local ordered={}
        for worldId in pairs(targetWorlds) do
            if type(worldId)=="string" and worldId~="" then table.insert(ordered,worldId) end
        end
        local origin=resolveWorldName("Current")
        table.sort(ordered,function(a,b)
            if a==origin then return true end
            if b==origin then return false end
            return a<b
        end)
		for _,worldId in ipairs(ordered) do
			if not state.running or not state.autoChristmasGifts then break end
            local arrived=resolveWorldName("Current")==worldId or worldId=="All"
            if not arrived and (state.autoWorldTravel or state.giftBusy) then
                state.giftLastResult="Viajando ao mundo com presentes: "..tostring(worldId)
                if statusLabel then
                    statusLabel.Text="[Natal] Indo para "..tostring(worldId)
                end
                local deadline=os.clock()+7
                repeat
                    ensureWorldTravel(worldId,statusLabel)
                    if resolveWorldName("Current")==worldId then arrived=true break end
                    task.wait(0.35)
                until os.clock()>=deadline or not state.running
            end
            if not arrived then
                state.giftLastResult="Viagem nao confirmada: "..tostring(worldId)
                continue
            end
            if state.giftScanLiveModels then state.giftScanLiveModels(true) end
			local giftModel, gHrp = findChristmasGiftTarget(worldId)
			if not giftModel then
				task.wait(0.5)
                if state.giftScanLiveModels then state.giftScanLiveModels(true) end
				giftModel,gHrp=findChristmasGiftTarget(worldId)
			end
            if not giftModel and resolveWorldName("Current")==worldId then
                -- Some maps place enemies outside the Maps bounding box.
                giftModel,gHrp=findChristmasGiftTarget("All")
            end
			if giftModel and gHrp then
                local confirmed = false
				local startAt = os.clock()
				while state.running and state.autoChristmasGifts and (os.clock() - startAt) < 35 do
					local stillWorlds = getStandingChristmasGiftWorlds()
					if next(stillWorlds) ~= nil and not stillWorlds[worldId] then confirmed = true break end
					if not giftModel.Parent then confirmed = true break end
					local hum = giftModel:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health <= 0 then confirmed = true break end
					local _, _, hrp = getCharacterParts()
					gHrp = giftModel:FindFirstChild("HumanoidRootPart") or giftModel.PrimaryPart or giftModel:FindFirstChildWhichIsA("BasePart")
					if not hrp or not gHrp then break end
					if state.giftEnsureDrop and not state.giftEnsureDrop() then
                        state.giftLastResult = "Pausa: equipe de Drop nao confirmada durante quebra"
                        break
                    end
                    if statusLabel then pcall(function() statusLabel.Text = "  Quebrando presente de Natal (" .. tostring(worldId) .. ") com equipe de Drop..." end) end
					local dist = (hrp.Position - gHrp.Position).Magnitude
					if dist > (state.engageRange or 18) then
						moveToCFrame(hrp, CFrame.lookAt(gHrp.Position + Vector3.new(0, 0, state.offsetZ or 6), gHrp.Position), false)
					else
						cancelActiveTween()
						state._fn_engageEnemyModel(giftModel, gHrp)
						if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then
							state.lastAbilityTime = os.clock()
							state._fn_useChampionAbilities()
						end
					end
					task.wait(0.25)
				end
				cancelActiveTween()
                if confirmed then
                    opened+=1
                    if type(state.giftAnnouncementWorlds)=="table" then
                        state.giftAnnouncementWorlds[worldId]=nil
                    end
                    if state.christmasGiftArea==worldId then state.christmasGiftArea=nil end
                end
				if state.restoreIdentity then state.restoreIdentity() end
			end
		end
        if opened > 0 then state.christmasGiftArea = nil end
		return opened
	end
end

local function openEligibleChests(worldFilter, allowKeyChests, statusLabel)
	local net = ReplicatedStorage:FindFirstChild("Network")
	local openRemote = net and net:FindFirstChild("OpenChest")
	if not openRemote then return 0 end
	local opened = 0
	for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
        -- Reserve Spirit User's nearby chest for a confirmed Drop formation.
        local spiritReserved=state.spiritUserDropTeam
            and (workspace:GetAttribute("GamemodeId") or "overworld")=="overworld"
            and state._b4nSpiritProtectedChest and state._b4nSpiritProtectedChest(inst)
		if not spiritReserved and (not worldFilter or worldFilter == "All" or isModelInWorld(inst, worldFilter)) then
			local ok, cid, isKey = isChestEligible(inst, allowKeyChests)
			if ok then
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


-- Holiday Raid: collect secret chests that spawn AFTER their guards are defeated.
-- The regular chest collector handles tagged Chest / ChestId objects; this
-- fallback looks for interactive hidden chests that may use another hierarchy.
-- No arbitrary remote is called; paid/key chests remain protected.
local b4nSecretChestLastTry=setmetatable({}, {__mode="k"})
local b4nSecretChestCache={at=-100,items={}}
local function b4nSecretChestLabel(label)
    label=tostring(label or ""):lower()
    return label:find("chest",1,true)~=nil
        or label:find("treasure",1,true)~=nil
        or label:find("bau",1,true)~=nil
        or label:find("baú",1,true)~=nil
        or label:find("secretbox",1,true)~=nil
        or label:find("secret box",1,true)~=nil
end
local function b4nSecretChestRoot(inst)
    local cur=inst
    while cur and cur~=workspace do
        if cur:GetAttribute("ChestId")~=nil then return cur end
        cur=cur.Parent
    end
    return nil
end
local function b4nSecretChestCandidates()
    if os.clock()-b4nSecretChestCache.at<2.5 then return b4nSecretChestCache.items end
    b4nSecretChestCache.at=os.clock()
    local out={}
    local _,_,hrp=getCharacterParts()
    if not hrp then b4nSecretChestCache.items=out return out end
    local added={}
    -- Scan at most once per 2.5s (important for low-end PCs).
    for _,d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
            local labelBits={}
            local ancestor=d.Parent
            for _=1,4 do
                if not ancestor or ancestor==workspace then break end
                table.insert(labelBits,tostring(ancestor.Name))
                ancestor=ancestor.Parent
            end
            if d:IsA("ProximityPrompt") then
                table.insert(labelBits,tostring(d.ActionText))
                table.insert(labelBits,tostring(d.ObjectText))
            end
            if b4nSecretChestLabel(table.concat(labelBits," ")) then
                local part=d.Parent
                if part and part:IsA("Attachment") then part=part.Parent end
                local pos=part and part:IsA("BasePart") and part.Position
                    or (d:IsA("ProximityPrompt") and getPromptPosition(d) or nil)
                local root=b4nSecretChestRoot(part or d)
                if pos and (hrp.Position-pos).Magnitude<=180
                    and not (root and CollectionService:HasTag(root,"Chest"))
                    and not added[d] then
                    added[d]=true
                    table.insert(out,{interaction=d,part=part,root=root,pos=pos,
                        distance=(hrp.Position-pos).Magnitude})
                end
            end
        end
    end
    table.sort(out,function(a,b)return a.distance<b.distance end)
    b4nSecretChestCache.items=out
    return out
end

-- beta7: unifies mid-raid tagged Chest collection with the normal OpenChest
-- protocol. No team changes are attempted before the final results screen.
local b4nHolidayTrace={}
local function b4nHolidayLog(msg)
    local line=string.format("%s | %s",os.date("!%H:%M:%S"),tostring(msg))
    table.insert(b4nHolidayTrace,line)
    if #b4nHolidayTrace>160 then table.remove(b4nHolidayTrace,1) end
    print("[B4N Holiday beta8] "..line)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_HolidayRaid_beta19.txt",table.concat(b4nHolidayTrace,"\n"))
    end
end
local function b4nTaggedHolidayChests()
    local out={}
    local _,_,hrp=getCharacterParts()
    if not hrp then return out end
    for _,inst in ipairs(CollectionService:GetTagged("Chest")) do
        if inst and inst.Parent and b4nSecretChestLastTry[inst]==nil then
            local ok,cid,isKey=isChestEligible(inst,state.openKeyChests)
            local pos=findInstancePosition(inst)
            local distance=pos and (hrp.Position-pos).Magnitude or math.huge
            if ok and cid and pos and distance<=220 then
                table.insert(out,{obj=inst,cid=cid,key=isKey,pos=pos,distance=distance})
            end
        end
    end
    table.sort(out,function(a,b)return a.distance<b.distance end)
    return out
end
local function b4nTryTaggedHolidayChest(statusLabel)
    local items=b4nTaggedHolidayChests()
    local item=items[1]
    if not item then return false end
    local chest=item.obj
    -- One attempt per spawned instance, even if the game ignores the request.
    b4nSecretChestLastTry[chest]=os.clock()
    local _,_,hrp=getCharacterParts()
    if not hrp then return false end
    b4nHolidayLog("TAGGED FOUND cid="..tostring(item.cid)..
        " distance="..string.format("%.1f",item.distance)..
        " key="..tostring(item.key).." team=COMBAT")
    if item.distance>12 then
        moveToCFrame(hrp,CFrame.lookAt(item.pos+Vector3.new(0,1,5),item.pos),true)
        task.wait(0.15)
    end
    if not chest.Parent then
        b4nHolidayLog("TAGGED disappeared before interaction")
        return true
    end
    for _,p in ipairs(chest:GetDescendants()) do
        if p:IsA("ProximityPrompt") and p.Enabled then triggerPrompt(p) end
    end
    local network=ReplicatedStorage:FindFirstChild("Network")
    local remote=network and network:FindFirstChild("OpenChest")
    if remote and remote:IsA("RemoteEvent") then
        local ok,err=pcall(function()remote:FireServer(item.cid)end)
        b4nHolidayLog("OpenChest sent="..tostring(ok).." err="..tostring(err))
        state.holidaySecretChestResult="Baú intermediário: solicitação enviada ("..tostring(item.cid)..")"
    else
        b4nHolidayLog("OpenChest remote missing")
    end
    task.wait(0.35)
    if statusLabel then
        pcall(function()statusLabel.Text="  [Natal] Bau intermediario processado; continuando Raid..."end)
    end
    return true
end

local function b4nHasHolidaySecretChest()
    if #b4nTaggedHolidayChests()>0 then return true end
    for _,item in ipairs(b4nSecretChestCandidates()) do
        local obj=item.interaction
        if obj and obj.Parent
            and (not obj:IsA("ProximityPrompt") or obj.Enabled)
            and b4nSecretChestLastTry[obj]==nil then
            local root=item.root
            local locked=root and root:GetAttribute((ChestClaimants and ChestClaimants.KEY_ATTRIBUTE) or "LockKeyItemId")
            if not locked or tostring(locked)=="" then return true end
            if root and isChestEligible(root,state.openKeyChests) then return true end
        end
    end
    return false
end
local function b4nTryHolidaySecretChest(statusLabel)
    if (workspace:GetAttribute("GamemodeId") or "")~="raid" then return false end
    if b4nTryTaggedHolidayChest(statusLabel) then return true end
    for _,item in ipairs(b4nSecretChestCandidates()) do
        local obj=item.interaction
        if obj and obj.Parent
            and b4nSecretChestLastTry[obj]==nil
            and (not obj:IsA("ProximityPrompt") or obj.Enabled) then
            local root=item.root
            local key=root and root:GetAttribute((ChestClaimants and ChestClaimants.KEY_ATTRIBUTE) or "LockKeyItemId")
            if key~=nil and tostring(key)~="" and not isChestEligible(root,state.openKeyChests) then
                continue -- Never spend keys/Robux on an unapproved chest.
            end
            local _,_,hrp=getCharacterParts()
            if not hrp then return false end
            local pos=item.pos
            if not pos or (hrp.Position-pos).Magnitude>180 then continue end
            b4nSecretChestLastTry[obj]=os.clock()
            b4nHolidayLog("PROMPT found: "..obj:GetFullName())
            cancelActiveTween()
            if (hrp.Position-pos).Magnitude>8 then
                moveToCFrame(hrp,CFrame.lookAt(pos+Vector3.new(0,1.5,4),pos),true)
                task.wait(0.25)
            end
            local attempted=false
            if obj:IsA("ProximityPrompt") and obj.Enabled then
                triggerPrompt(obj)
                attempted=true
            elseif obj:IsA("ClickDetector") and type(fireclickdetector)=="function" then
                attempted=pcall(fireclickdetector,obj)
            end
            if root then
                local eligible,cid=isChestEligible(root,state.openKeyChests)
                local net=ReplicatedStorage:FindFirstChild("Network")
                local remote=net and net:FindFirstChild("OpenChest")
                if eligible and cid and remote and remote:IsA("RemoteEvent") then
                    attempted=pcall(function()remote:FireServer(cid)end) or attempted
                end
            end
            if attempted then
                b4nHolidayLog("PROMPT interaction attempted")
                state.holidaySecretChestResult="Tentativa de coleta: "..obj:GetFullName()
                if statusLabel then
                    pcall(function()statusLabel.Text="  [Natal] Interagindo com bau secreto..." end)
                end
                print("[B4N Holiday Secret Chest] "..state.holidaySecretChestResult)
                task.wait(0.6)
                if state.restoreIdentity then state.restoreIdentity() end
                return true
            end
        end
    end
    return false
end

-- Champions, Summon, Traits, Units
function state._fn_getChampionInfo(champId)
	if CharacterDefs and CharacterDefs.get then
		local ok, def = pcall(CharacterDefs.get, champId)
		if ok and def then return def.displayName or champId, def.rarity or "Common" end
	end
	return tostring(champId), "Common"
end

function state._fn_getEquippedSet(snap)
	local s = {}
	for _, uid in pairs((snap and snap.EquippedChampions) or {}) do s[uid] = true end
	return s
end

function state._fn_getChampTrait(ch, slot)
	local traits = ch and ch.traits
	if type(traits) ~= "table" then return nil end
	return traits[tostring(slot)] or traits[slot]
end

function state._fn_getChampionChoices()
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return {} end
	local eq, out = state._fn_getEquippedSet(snap), {}
	for uid, ch in pairs(snap.Champions) do
		local nm, rar = state._fn_getChampionInfo(ch.id)
		local lvl = (LevelConfig and LevelConfig.resolve) and LevelConfig.resolve(ch).level or 1
		local tags = {}
		if eq[uid] then table.insert(tags, "EQ") end
		if ch.locked then table.insert(tags, "LOCK") end
		if ch.shiny then table.insert(tags, "SHINY") end
		local tStr = #tags > 0 and (" [" .. table.concat(tags, ",") .. "]") or ""
		table.insert(out, { label = string.format("%s Lv.%d %d* (%s)%s [%s/%s]", nm, lvl, ch.stars or 0, rar, tStr, tostring(state._fn_getChampTrait(ch, 1) or "-"), tostring(state._fn_getChampTrait(ch, 2) or "-")), value = uid, level = lvl })
	end
	table.sort(out, function(a, b) if a.level ~= b.level then return a.level > b.level end return a.label < b.label end)
	return out
end

function state._fn_getSelectedChampionLabel(uid)
	if not uid then return "Select Champion" end
	local snap = getDataSnapshot()
	local ch = snap and snap.Champions and snap.Champions[uid]
	if not ch then return "Select Champion" end
	local nm, rar = state._fn_getChampionInfo(ch.id)
	local lvl = (LevelConfig and LevelConfig.resolve) and LevelConfig.resolve(ch).level or 1
	return string.format("%s Lv.%d (%s)", nm, lvl, rar)
end

function state._fn_getBannerPoolChoices()
	local out = {}
	if BannerRules and BannerRules.poolIds then
		local ok, pool = pcall(BannerRules.poolIds, state.summonBanner)
		if ok and type(pool) == "table" then
			for _, cid in ipairs(pool) do local n, r = state._fn_getChampionInfo(cid) table.insert(out, { label = string.format("%s [%s]", n, r), value = cid }) end
		end
	end
	return out
end

function state._fn_getFruitChoices()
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

function state._fn_lockHighRarityAndShiny()
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return 0 end
	local locks, cnt = {}, 0
	for uid, ch in pairs(snap.Champions) do
		if not ch.locked then
			local _, rar = state._fn_getChampionInfo(ch.id)
			if ch.shiny == true or rar == "Mythic" or rar == "Secret" then locks[uid] = true cnt = cnt + 1 end
		end
	end
	if cnt > 0 then
		local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("SetChampionLocks")
		if rem then pcall(function() rem:InvokeServer(locks) end) end
	end
	return cnt
end

function state._fn_dismantleByRarity(raritySet, shinyGuard, statusLabel)
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return 0 end
	local eq, uids = state._fn_getEquippedSet(snap), {}
	for uid, ch in pairs(snap.Champions) do
		if not ch.locked and not eq[uid] and not (shinyGuard and ch.shiny == true) then
			local _, rar = state._fn_getChampionInfo(ch.id)
			if raritySet[rar] then table.insert(uids, uid) end
		end
	end
	if #uids > 0 then
		local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("DismantleChampions")
		if rem then
			local ok, res = pcall(function() return rem:InvokeServer(uids) end)
			if ok and res and res.success and statusLabel then statusLabel.Text = string.format("  Dismantled %d champion(s)", #uids) return #uids end
		end
	end
	return 0
end

function state._fn_bulkLockByRarity(raritySet, lockState, statusLabel)
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return 0 end
	local locks, cnt = {}, 0
	for uid, ch in pairs(snap.Champions) do
		local _, rar = state._fn_getChampionInfo(ch.id)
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

function state._fn_equipBestBaseStatsAction(statusLabel, silent)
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
			for _, u in ipairs(best) do local c = snap.Champions[u] if c then table.insert(names, (state._fn_getChampionInfo(c.id))) end end
			statusLabel.Text = "  Base Best (" .. #best .. "): " .. table.concat(names, ", ")
		end
	end
end

function state._fn_dismissBannerCutsceneOverlay()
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
				if not anyBtn then
					for _, child in ipairs(gui:GetChildren()) do
						if child:IsA("GuiObject") and child.Visible then
							pcall(function() VirtualInputManager:SendMouseButtonEvent(400,300,0,true,game,1) VirtualInputManager:SendMouseButtonEvent(400,300,0,false,game,1) end)
							break
						end
					end
				end
			end
		end
	end
end

function state._fn_runOneSummon(statusLabel)
	local pullRemote = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("PullFromBanner")
	if not pullRemote then return end
	local pullCount = tonumber(state.summonCount) or 10
	local sSnap = getDataSnapshot()
	if BannerConfig and BannerRules and BannerRules.maxPulls and BannerConfig[state.summonBanner] then
		local okR, RepairsMod = pcall(function() return require(ReplicatedStorage.Config.Repairs) end)
		local okRR, RepairRulesMod = pcall(function() return require(ReplicatedStorage.Shared.RepairRules) end)
		if okR and okRR and RepairsMod and RepairsMod.summonSizes and RepairRulesMod and RepairRulesMod.isRepaired and sSnap then
			local bonus = 0
			for _, v in ipairs(RepairsMod.summonSizes()) do
				if RepairRulesMod.isRepaired(sSnap.Repaired, v.id) and v.opens and v.opens.kind == "summon_pulls" then
					bonus = bonus + (v.opens.amount or v.opens.pulls or 0)
				end
			end
			local maxAllowed = BannerRules.maxPulls(BannerConfig[state.summonBanner], bonus)
			if type(maxAllowed) == "number" and maxAllowed > 0 and pullCount > maxAllowed then
				pullCount = maxAllowed
			end
		end
	end
	local beforeUids = {}
	if sSnap and type(sSnap.Champions) == "table" then
		for uid in pairs(sSnap.Champions) do beforeUids[uid] = true end
	end
	local boosterArg = (state.summonBooster ~= "none") and state.summonBooster or nil
	if boosterArg and ((sSnap and sSnap.Items and sSnap.Items[boosterArg]) or 0) <= 0 then boosterArg = nil end
	local ok, res = pcall(function()
		if boosterArg then return pullRemote:InvokeServer(state.summonBanner, pullCount, boosterArg) end
		return pullRemote:InvokeServer(state.summonBanner, pullCount)
	end)
	if not ok or type(res) ~= "table" then if statusLabel then statusLabel.Text = "  Summon failed" end return end
	local pulls = (#res > 0 and res) or res.champions or res.pulls or res.results or res.pulled or {}
	local okPull = res.success or (type(pulls) == "table" and #pulls > 0)
	if not okPull then if statusLabel then statusLabel.Text = "  Summon: " .. tostring(res.reason or res.error or "stopped") end state.autoSummon = false return end
	if state.skipAnimation then state._fn_dismissBannerCutsceneOverlay() end
	local stopHit, pulled = nil, 0
	for _, entry in ipairs(pulls) do
		pulled = pulled + 1
		local cid = type(entry) == "table" and (entry.id or (type(entry.championData) == "table" and entry.championData.id) or entry.championId or entry.characterId) or entry
		if type(cid) == "string" and state.stopSummonTargets[cid] then
			stopHit = state._fn_getChampionInfo(cid)
		end
	end
	if not stopHit and next(state.stopSummonTargets) ~= nil then
		local afterSnap = getDataSnapshot()
		if afterSnap and type(afterSnap.Champions) == "table" then
			for uid, ch in pairs(afterSnap.Champions) do
				if not beforeUids[uid] and type(ch) == "table" and type(ch.id) == "string" and state.stopSummonTargets[ch.id] then
					stopHit = state._fn_getChampionInfo(ch.id)
					break
				end
			end
		end
	end
	if stopHit then state.autoSummon = false saveConfig() end
	if state.autoLockHigh then state._fn_lockHighRarityAndShiny() end
	if state.autoEquipBestBase then state._fn_equipBestBaseStatsAction(statusLabel, true) end
	if state.autoDismantle and next(state.dismantleRarities) ~= nil then state._fn_dismantleByRarity(state.dismantleRarities, true, nil) end
	if stopHit then state.autoSummon = false if statusLabel then statusLabel.Text = "  Summon: Got target " .. stopHit .. "!" end
	elseif statusLabel then statusLabel.Text = string.format("  Summoned %dx (%d new)", state.summonCount, pulled) end
end

function state._fn_runTraitRerollStep(statusLabel)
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
		local tr = state._fn_getChampTrait(ch, s)
		if tr and state.targetTraits[tr] then return true end
		if tr and state.traitSafetyGuard and TraitDefs and TraitDefs.get then
			local def = TraitDefs.get(tr)
			if def and (def.rarity == "Mythic" or def.rarity == "Secret") then return true end
		end
		return false
	end
	local slotToRoll
	if state.traitSlot == 1 or state.traitSlot == 2 then
		if kept(state.traitSlot) then if statusLabel then statusLabel.Text = string.format("  Traits: Slot %d kept (%s)", state.traitSlot, tostring(state._fn_getChampTrait(ch, state.traitSlot))) end state.autoTraitReroll = false return end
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
function state._fn_getChampStatGrades(ch)
	local sr = ch and ch.stat_rolls
	if type(sr) ~= "table" then return "-", "-", "-" end
	local function g(k) return (type(sr[k]) == "table" and sr[k].grade) or "-" end
	return tostring(g("strength")), tostring(g("spirit")), tostring(g("vitality"))
end

function state._fn_runStatRerollStep(statusLabel)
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
		local g1, g2, g3 = state._fn_getChampStatGrades(getDataSnapshot() and getDataSnapshot().Champions[uid] or ch)
		if statusLabel then statusLabel.Text = string.format("  Stats -> STR:%s SPI:%s VIT:%s (%d left)", g1, g2, g3, rerolls - 1) end
	else
		state.autoStatReroll = false
		if statusLabel then statusLabel.Text = "  Stats stopped: " .. tostring(ok and (res and res.reason) or res) end
	end
end

function state._fn_feedChampionAction(toCap, statusLabel)
	local uid = state.unitSelectedUid
	if not uid then if statusLabel then statusLabel.Text = "  Units: Select a champion first" end return end
	local snap = getDataSnapshot()
	local ch = snap and snap.Champions and snap.Champions[uid]
	if not ch then return end
	local items, fruitOrder = snap.Items or {}, {}
	if state.unitFeedFruit == "auto" then
		for _, c in ipairs(state._fn_getFruitChoices()) do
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

function state._fn_autoFillAscendAction(statusLabel)
	local uid = state.unitSelectedUid
	if not uid then return end
	local snap = getDataSnapshot()
	local target = snap and snap.Champions and snap.Champions[uid]
	if not target then return end
	local eq, mats = state._fn_getEquippedSet(snap), {}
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

function state._fn_evolveChampionAction(statusLabel)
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
                if state.recordRaidDuration then state.recordRaidDuration() end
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
			table.insert(state.connections, tr.OnClientEvent:Connect(function(res)
                state.pendingTowerResult = res
                state.elementalTowerClaimComplete = false
            end))
		end
		local rr = net:FindFirstChild("Gamemode_RunReset")
		if rr and rr:IsA("RemoteEvent") then
			table.insert(state.connections, rr.OnClientEvent:Connect(function()
                state.pendingTowerResult = nil
                state.raidRunDrops = {}
                state.elementalTowerClaimComplete = false
                state.elementalTowerClaimBusy = false
            end))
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


-- Dual-team raid: fail-closed switching before chest claims.
-- PRESET IDs ARE OWNED BY THE PLAYER (captured from client snapshot).
local function dualCopy(arr)
    local t = {}
    for i, uid in ipairs(arr or {}) do t[i] = uid end
    return t
end
local function dualSame(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or #a ~= #b then return false end
    local seen = {}
    for _, id in ipairs(a) do seen[id] = (seen[id] or 0) + 1 end
    for _, id in ipairs(b) do
        if not seen[id] or seen[id] < 1 then return false end
        seen[id] -= 1
    end
    return true
end
local function dualCurrent()
    local function normalize(entry)
        if type(entry) ~= "table" then return nil end
        local result, used = {}, {}
        for _, value in ipairs(entry) do
            local id = type(value) == "table" and (value.uid or value.UID or value.championUid) or value
            if (type(id) == "string" or type(id) == "number") and not used[id] then
                used[id] = true
                table.insert(result, id)
            end
        end
        return #result > 0 and result or nil
    end
    local snap = getDataSnapshot()
    local ids = snap and normalize(snap.EquippedChampions)
    if ids then return ids end
    if snap and type(snap.data) == "table" then
        ids = normalize(snap.data.EquippedChampions)
        if ids then return ids end
    end
    -- Some builds expose equipped units through Fusion rather than the store.
    local fusion = ClientDataService and ClientDataService.Fusion
    if type(fusion) == "table" then
        local fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
        if fu and type(fu.peek) == "function" then
            for _, key in ipairs({"EquippedChampions", "EquippedChampionUids", "EquippedUnits"}) do
                if fusion[key] then
                    local ok, value = pcall(fu.peek, fusion[key])
                    if ok then
                        ids = normalize(value)
                        if ids then return ids end
                    end
                end
            end
        end
    end
    -- Conservative fallback: inspect only matching snapshots with champion inventory.
    if type(getgc) == "function" then
        local ok, objects = pcall(getgc, true)
        if ok and type(objects) == "table" then
            for _, obj in ipairs(objects) do
                if type(obj) == "table" and type(rawget(obj, "Champions")) == "table" then
                    ids = normalize(rawget(obj, "EquippedChampions"))
                    if ids then return ids end
                end
            end
        end
    end
    return nil
end
-- Saved team slots are read from live ClientData, never assumed 1..5 are filled.
local function dualMembers(entry, known)
    if type(entry) ~= "table" then return nil end
    local source = entry
    for _, key in ipairs({"championUids","championIds","Champions","champions","members","Members","uids","slots","Slots","EquippedChampions"}) do
        if type(entry[key]) == "table" then source = entry[key] break end
    end
    local ids, seen = {}, {}
    for _, v in ipairs(source) do
        local uid = type(v) == "table" and (v.uid or v.championUid or v.UID) or v
        if (type(uid) == "string" or type(uid) == "number") and known[uid] and not seen[uid] then
            table.insert(ids, uid)
            seen[uid] = true
        end
    end
    if #ids == 0 then return nil end
    return ids
end
local function dualSavedTeams()
    local snap = getDataSnapshot()
    local out = {}
    if not snap or type(snap.Champions) ~= "table" then return out end
    for _, key in ipairs({"SavedTeams","ChampionTeams","TeamPresets","ChampionTeamPresets","Teams","SavedLineups","Lineups"}) do
        local teams = snap[key]
        if type(teams) == "table" then
            for index = 1,5 do
                local entry = teams[index] or teams[tostring(index)]
                if entry then
                    local ids = dualMembers(entry, snap.Champions)
                    if ids and #ids > 0 then
                        out[index] = ids
                    end
                end
            end
            if next(out) then return out end
        end
    end
    return out
end
-- Registered formation IDs take precedence over guessed saved-team keys.
-- The index corresponds to the actual player team slot chosen in the UI.
local function dualRegisteredSlot(index)
    local pool = state.slotTeamIds
    if type(pool) ~= "table" then return nil end
    local ids = pool[tostring(index)] or pool[index]
    if type(ids) == "table" and #ids > 0 then return ids end
    return nil
end
local function dualSelectIds(kind)
    local index = tonumber(kind == "combat" and state.combatTeamIndex or state.dropTeamIndex) or 0
    if index >= 1 and index <= 5 then
        return dualRegisteredSlot(index) or dualSavedTeams()[index]
    end
    return kind == "combat" and state.combatTeamIds or state.dropTeamIds
end
local function dualTeamChoices()
    local detected, choices = dualSavedTeams(), {}
    for i = 1, 5 do
        local ids = dualRegisteredSlot(i) or detected[i]
        local label = "Equipe " .. i
        if ids and #ids > 0 then
            label = label .. " (" .. #ids .. " campeoes)"
            if dualRegisteredSlot(i) then label = label .. " - registrada" end
        else
            label = label .. " - nao cadastrada"
        end
        table.insert(choices, {label = label, value = i})
    end
    table.insert(choices, {label = "Equipe manual anterior", value = 0})
    return choices
end
local function dualCapture(kind)
    local index = tonumber(kind == "combat" and state.combatTeamIndex or state.dropTeamIndex) or 0
    local a = dualCurrent()
    if not a or #a == 0 then
        state.dualTeamStatus = "Falha: equipe equipada nao encontrada (abra a tela de personagens)"
        warn("[B4N HUB] Falha ao ler campeoes equipados; nada modificado.")
        return false
    end
    if kind == "combat" then state.combatTeamIds = dualCopy(a) else state.dropTeamIds = dualCopy(a) end
    if index >= 1 and index <= 5 then
        if type(state.slotTeamIds) ~= "table" then state.slotTeamIds = {} end
        state.slotTeamIds[tostring(index)] = dualCopy(a)
    end
    local saved, err = saveConfig()
    local name = kind == "combat" and "Combate" or "Drop"
    local slotText = index >= 1 and index <= 5 and ("Equipe " .. index) or "equipe manual"
    state.dualTeamStatus = name .. " = " .. slotText .. " | " .. #a .. " campeoes" .. (saved and " - salvo" or " - FALHA AO SALVAR")
    if not saved then warn("[B4N HUB] Falha ao salvar formacao:", tostring(err)) end
    return saved
end
local function dualSwitch(target)
    if type(target) ~= "table" or #target == 0 then return false, "Preset missing" end
    local now = dualCurrent()
    if not now then return false, "EquippedChampions unavailable" end
    if dualSame(now, target) then return true end
    local network = ReplicatedStorage:FindFirstChild("Network")
    local remote = network and network:FindFirstChild("SetEquippedChampions")
    if not remote or not remote:IsA("RemoteEvent") then return false, "Equip remote missing" end
    local ok = pcall(function() remote:FireServer(dualCopy(target)) end)
    if not ok then return false, "Equip request failed" end
    local start = os.clock()
    repeat
        task.wait(0.12)
        if dualSame(dualCurrent(), target) then return true end
    until os.clock() - start > 3
    return false, "Equip confirmation timed out"
end
-- The present DROPS rewards on destruction, not on a later claim prompt.
-- Ensure that the combat loop never attacks it with the normal team.
state.giftEnsureDrop = function()
    local ids=dualSelectIds("drop")
    if not ids or #ids==0 then return false end
    if dualSame(dualCurrent(),ids) then return true end
    local ok=dualSwitch(ids)
    return ok and dualSame(dualCurrent(),ids)
end
-- Only the actual match result may trigger final-boss reward collection.
-- A mid-wave holiday chest must never stop Auto Raid.
local b4nFinalChestLastAttempt=setmetatable({}, {__mode="k"})
local function b4nRaidFinishedConfirmed()
    local pkg=ReplicatedStorage:FindFirstChild("Packages")
    local fusion=pkg and safeRequire(pkg:FindFirstChild("Fusion"))
    if fusion and type(fusion.peek)=="function" and ClientMatchResultsService then
        local live=ClientMatchResultsService.MatchOngoing
        local results=ClientMatchResultsService.HasMatchResults
        if live then
            local ok,val=pcall(fusion.peek,live)
            if ok and val==true then return false end
            if ok and val==false and results then
                local okResult,shown=pcall(fusion.peek,results)
                if okResult and shown==true then return true end
            end
        end
    end
    for _,gui in ipairs(PlayerGui:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Enabled
            and gui.Name:lower():find("matchresult",1,true) then
            local root=gui:FindFirstChild("MatchResultsRoot")
            local panel=root and root:FindFirstChild("MatchResults")
            if panel and panel:IsA("GuiObject") and panel.Visible then return true end
        end
    end
    return false
end

local function dualHasEligibleChest()
    if not b4nRaidFinishedConfirmed() then return false end
    for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
        if inst and inst.Parent and os.clock()-(b4nFinalChestLastAttempt[inst] or -100)>30 then
            local ok, allowed = pcall(function()
                local eligible = isChestEligible(inst, state.openKeyChests)
                return eligible
            end)
            if ok and allowed then return true end
        end
    end
    return false
end
local function dualRaidChestStep(statusLabel)
    if state.dualTeamBusy then return true end
    -- A completed result scene must not re-equip Combat every 30 seconds.
    -- Preserve any manual formation change made after the final chests.
    if not b4nRaidFinishedConfirmed() then
        -- A results-GUI flicker is not a new match; don't re-open the
        -- final chests and override a manually selected lineup.
        local running=false
        if ClientMatchResultsService and ClientMatchResultsService.MatchOngoing then
            local fu=safeRequire(ReplicatedStorage:FindFirstChild("Packages")
                and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
            if fu and fu.peek then
                local ok,value=pcall(fu.peek,ClientMatchResultsService.MatchOngoing)
                running=ok and value==true
            end
        end
        if not running and state.raidFinalChestCompleted
            and state.raidCooldownHoldPhase==nil then
            local _,_,hrp=getCharacterParts()
            if hrp then
                local ok,target=pcall(findNearestInstanceEnemy,hrp.Position)
                if ok and target and target.Parent then
                    running=true -- targetable wave confirms a new run
                end
            end
        end
        if running or (workspace:GetAttribute("GamemodeId") or "")~="raid" then
            state.raidFinalChestCompleted=false
        end
        return false
    end
    if state.raidFinalChestCompleted then return false end
    if not dualHasEligibleChest() then return false end
    if os.clock()<(state.raidRecoveryRetryAt or 0) then return true end
    local combatIds = dualSelectIds("combat")
    local dropIds = dualSelectIds("drop")
    if not combatIds or #combatIds == 0 or not dropIds or #dropIds == 0 then
        state.dualTeamStatus = "Aguardando registro dos times; Auto Raid continua ON"
        state.raidRecoveryRetryAt=os.clock()+9
        return true
    end
    if dualSame(combatIds, dropIds) then
        state.dualTeamStatus = "Times de Drop/Combate iguais; aguardando configuracao"
        state.raidRecoveryRetryAt=os.clock()+9
        return true
    end
    state.dualTeamBusy = true
    state.dualTeamStatus = "Equipping drop team"
    local switched, err = dualSwitch(dropIds)
    if switched then
        -- Only claim while the equipped snapshot agrees with the drop preset.
        if dualSame(dualCurrent(), dropIds) then
            state.dualTeamStatus = "Opening chest with drop team"
            for _,chest in ipairs(CollectionService:GetTagged("Chest")) do
                if chest and chest.Parent and isChestEligible(chest, state.openKeyChests) then
                    b4nFinalChestLastAttempt[chest]=os.clock()
                end
            end
            local claimed, opened = pcall(openEligibleChests, "All", state.openKeyChests, statusLabel)
            if claimed then
                if type(opened)=="number" and opened>0 then
                    state.raidFinalChestCompleted=true
                end
                state.dualTeamStatus = "Final reward attempted: " .. tostring(opened) .. " chest(s); restoring combat"
            else
                switched = false
                err = "Chest action failed"
            end
        else
            err = "Drop team not confirmed"
        end
    end
    local restored, restoreError = dualSwitch(combatIds)
    if not restored then
        state.dualTeamStatus = "Combate nao restaurado, nova tentativa: " .. tostring(restoreError)
        state.raidRecoveryRetryAt=os.clock()+9
        warn("[B4N Raid] "..state.dualTeamStatus)
    elseif not switched then
        state.dualTeamStatus = "Bau final pendente: " .. tostring(err)
        state.raidRecoveryRetryAt=os.clock()+9
    else
        state.dualTeamStatus = "Combat restored; ready for next raid"
    end
    state.dualTeamBusy = false
    return true
end


-- beta15: Spirit User boss uses the combat team, but its nearby chest
-- is opened only after confirming the configured Drop team.
do
function state._b4nSpiritProtectedChest(chest)
    if not chest or not chest.Parent then return false end
    local position=findInstancePosition(chest)
    if not position then return false end
    for _,marker in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
        if marker and marker.Parent and marker:GetAttribute("CampId")=="spirit_user" then
            local markerPos=findInstancePosition(marker)
            if markerPos and (position-markerPos).Magnitude<=110 then return true end
        end
    end
    return state.spiritLastBossPosition~=nil
        and (position-state.spiritLastBossPosition).Magnitude<=95
end
-- beta16: Spirit User collection is triggered by the boss model's actual
-- death/removal, not only by a rare combination of autoFarm loop variables.
local spiritWatch={model=nil,hum=nil,pos=nil,world="city",armed=false,
    lastTrigger=-100,lastScan=-100,lastFallback=-100,lastNoTarget=-100,connections={}}
local spiritLogLines={}
local function spiritLog(event,detail)
    local line=os.date("%H:%M:%S").." | "..tostring(event)..
        (detail and (" | "..tostring(detail)) or "")
    table.insert(spiritLogLines,line)
    if #spiritLogLines>150 then table.remove(spiritLogLines,1) end
    warn("[B4N Spirit beta19] "..line)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_SpiritDrop_beta19.txt",table.concat(spiritLogLines,"\n"))
    end
end
local function spiritDisconnect()
    for _,connection in ipairs(spiritWatch.connections) do
        pcall(function()connection:Disconnect()end)
    end
    table.clear(spiritWatch.connections)
end
local function spiritWorldOf(model)
    local maps=workspace:FindFirstChild("Maps")
    if maps then
        for _,folder in ipairs(maps:GetChildren()) do
            if model:IsDescendantOf(folder) then return folder.Name end
        end
    end
    return "city"
end
function state.spiritUserClaimChestWithDrop(world,bossPosition,statusLabel)
    if state.spiritDropBusy then return false end
    -- Do not start a Drop swap in another map while this chest is locked.
    if state.infinityFarmEnabled and state.infinitySpiritChestHold then
        local expected=state.infinitySpiritChestHold.world
        if expected and resolveWorldName("Current")~=expected then
            spiritLog("AGUARDANDO_RETORNO_SPIRIT","world="..tostring(expected))
            return false
        end
    end
    if not state.spiritUserDropTeam then
        return openEligibleChests(world,state.openKeyChests,statusLabel)>0
    end
    local combat=dualSelectIds("combat")
    local drop=dualSelectIds("drop")
    if not combat or #combat==0 or not drop or #drop==0 or dualSame(combat,drop) then
        state.spiritDropStatus="Equipes de Combate/Drop ausentes ou iguais"
        spiritLog("EQUIPES_INVALIDAS","combate="..tostring(combat and #combat)..
            " drop="..tostring(drop and #drop))
        return false
    end
    if not bossPosition then
        for _,marker in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
            if marker and marker.Parent and marker:GetAttribute("CampId")=="spirit_user" then
                bossPosition=findInstancePosition(marker)
                if bossPosition then break end
            end
        end
    end
    if not bossPosition then
        spiritLog("SEM_POSICAO_BOSS")
        return false
    end
    state.spiritDropBusy=true
    state.spiritDropStatus="Equipando Drop para Spirit User"
    spiritLog("INICIO_COLETA","world="..tostring(world).." pos="..tostring(bossPosition))
    local ok,claimed=xpcall(function()
        -- Infinity: HOLD the world/target while waiting for the chest.
        -- Change to Drop only once a real, eligible chest has appeared.
        -- Other hub modes retain their previous switch-first behavior.
        local function equipDrop()
            local switched,why
            if state.infinityFarmEnabled and state.infinityTeamSwitch then
                switched,why=state.infinityTeamSwitch(drop,"spirit -> drop",3)
            else
                switched,why=dualSwitch(drop)
            end
            if not switched or not dualSame(dualCurrent(),drop) then
                if state.infinityFarmEnabled and bossPosition and not state.infinitySpiritChestHold then
                    state.infinityPendingSpiritChest={
                        world=world or "city",position=bossPosition,expires=os.clock()+105}
                end
                spiritLog("TROCA_DROP_FALHOU",why)
                state.spiritDropStatus="Nao confirmou Drop: "..tostring(why)
                return false
            end
            spiritLog("TIME_DROP_CONFIRMADO")
            return true
        end
        local function waitChest(seconds)
            local found,foundId,foundPos=nil,nil,nil
            local deadline=os.clock()+seconds
            repeat
                if state.infinityFarmEnabled and state.autoChristmasGifts
                    and state.giftDetectDue then state.giftDetectDue() end
                if state.infinityFarmEnabled and (state.giftEventPending or state.giftBusy) then
                    spiritLog("PAUSA_COLETA_EVENTO","presentes prioritarios")
                    return nil,nil,nil
                end
                local best=math.huge
                for _,obj in ipairs(CollectionService:GetTagged("Chest")) do
                    if obj and obj.Parent then
                        local eligible,cid=isChestEligible(obj,state.openKeyChests)
                        local at=eligible and findInstancePosition(obj) or nil
                        local dist=at and (at-bossPosition).Magnitude or math.huge
                        if cid and dist<110 and dist<best then
                            best=dist
                            found,foundId,foundPos=obj,cid,at
                        end
                    end
                end
                if found then break end
                task.wait(0.25)
            until os.clock()>=deadline or not state.running
            return found,foundId,foundPos
        end
        local chest,id,pos
        if state.infinityFarmEnabled then
            state.spiritDropStatus="Esperando o bau do Spirit User no mesmo mapa"
            local hold=state.infinitySpiritChestHold
            if hold then hold.status="AGUARDANDO BAU" end
            spiritLog("ESPERANDO_BAU_NO_MAPA","world="..tostring(world))
            chest,id,pos=waitChest(35)
            if not chest then
                spiritLog("BAU_AINDA_NAO_APARECEU","35s; permanecendo em Curse City")
                state.spiritDropStatus="Baú ainda ausente; mantendo Curse City e repetindo"
                return false
            end
            spiritLog("BAU_DETECTADO_ANTES_DROP","id="..tostring(id))
            if hold then hold.status="EQUIPANDO DROP" end
            if not equipDrop() then return false end
        else
            if not equipDrop() then return false end
            state.spiritDropStatus="Aguardando baú do Spirit User"
            chest,id,pos=waitChest(12)
            if not chest then
                spiritLog("BAU_NAO_ENCONTRADO","12s no raio de 110 studs")
                state.spiritDropStatus="Bau Spirit User ausente; retornando Combate"
                return false
            end
        end
        spiritLog("BAU_ENCONTRADO","ChestId="..tostring(id).." pos="..tostring(pos))
        local _,_,hrp=getCharacterParts()
        if not hrp then
            spiritLog("PERSONAGEM_INDISPONIVEL")
            return false
        end
        if (hrp.Position-pos).Magnitude>14 then
            moveToCFrame(hrp,CFrame.lookAt(pos+Vector3.new(0,1,4),pos),true)
            task.wait(0.12)
        end
        if not chest.Parent then
            spiritLog("BAU_DESAPARECEU_ANTES_DE_ABRIR")
            return false
        end
        for _,prompt in ipairs(chest:GetDescendants()) do
            if prompt:IsA("ProximityPrompt") and prompt.Enabled then
                triggerPrompt(prompt)
            end
        end
        local net=ReplicatedStorage:FindFirstChild("Network")
        local remote=net and net:FindFirstChild("OpenChest")
        if not remote or not remote:IsA("RemoteEvent") then
            spiritLog("OPEN_CHEST_NAO_ENCONTRADO")
            return false
        end
        local sent,reason=pcall(function()remote:FireServer(id)end)
        spiritLog("OPEN_CHEST_SOLICITADO","sent="..tostring(sent)..
            " id="..tostring(id).." detail="..tostring(reason))
        if sent and state.infinityFarmEnabled then
            if state.infinitySpiritChestHold then
                state.infinitySpiritChestHold.openRequestAt=os.clock()
                state.infinitySpiritChestHold.openRequestChest=chest
                state.infinitySpiritChestHold.openRequestId=id
            end
            -- FireServer succeeded is not proof that the server awarded the
            -- chest. Wait briefly for removal or a changed eligibility flag.
            local confirmed=false
            local confirmUntil=os.clock()+3
            repeat
                if not chest.Parent then confirmed=true break end
                local eligible=isChestEligible(chest,state.openKeyChests)
                if not eligible then confirmed=true break end
                task.wait(0.15)
            until os.clock()>=confirmUntil or not state.running
            if not confirmed then
                spiritLog("BAU_ABERTURA_NAO_CONFIRMADA","OpenChest enviado; aguardando resposta visual")
                state.spiritDropStatus="Abertura nao confirmada; verificando o bau novamente"
                return false
            end
            spiritLog("BAU_COLETA_CONFIRMADA","baú removido ou nao elegivel")
            if state.infinitySpiritChestHold then
                state.infinitySpiritChestHold.claimRequested=true
                state.infinitySpiritChestHold.status="BAU CONFIRMADO; RESTAURANDO COMBATE"
            end
        elseif sent then
            task.wait(0.35)
        end
        return sent
    end,debug.traceback)
    local restored,restoreWhy
    if state.infinityFarmEnabled and state.infinityTeamSwitch then
        restored,restoreWhy=state.infinityTeamSwitch(combat,"spirit -> combate",2)
    else
        restored,restoreWhy=dualSwitch(combat)
    end
    if restored and dualSame(dualCurrent(),combat) then
        state.spiritDropRestorePending=nil
        spiritLog("COMBATE_RESTAURADO")
    else
        state.spiritDropRestorePending=dualCopy(combat)
        spiritLog("RESTAURACAO_PENDENTE",restoreWhy)
    end
    if not ok then
        spiritLog("COLETA_ERRO",claimed)
        state.spiritDropStatus="Erro coletando; ver registro"
    elseif claimed then
        state.spiritDropStatus="OpenChest enviado, resta confirmar recompensa"
    else
        state.spiritDropStatus="Sem coleta; time Combate restaurado/pendente"
    end
    state.spiritDropBusy=false
    if state.restoreIdentity then state.restoreIdentity() end
    if ok and claimed==true and state.infinityFarmEnabled then
        state.infinityPendingSpiritChest=nil
    end
    return ok and claimed==true and restored==true
end
local function spiritDeath(reason)
    if not spiritWatch.armed or state.spiritDropBusy
        or (os.clock()-spiritWatch.lastTrigger)<28 then return end
    spiritWatch.armed=false
    spiritWatch.lastTrigger=os.clock()
    local bossPosition,world=spiritWatch.pos,spiritWatch.world
    spiritDisconnect()
    spiritLog("MORTE_DETECTADA",reason.." world="..tostring(world))
    if state.infinityFarmEnabled then
        state.infinitySpiritKills=(tonumber(state.infinitySpiritKills) or 0)+1
        state.infinitySpiritLastDefeatedUnix=os.time()
        state.infinityNextSpiritProbeAt=os.time()+300
        state.spiritUserRespawnAt=os.time()+300 -- marker BossRespawnAt can supersede
        -- Lock synchronously in the death callback, BEFORE a spawned worker
        -- can yield. This blocks any gem travel between death and chest spawn.
        state.infinitySpiritChestHold={
            world=world or "city",position=bossPosition or state.spiritLastBossPosition,
            startedAt=os.clock(),retryAt=0,attempts=0,claimRequested=false,
            status="AGUARDANDO BAU"}
        state.infinityPendingSpiritChest=nil
        state.infinitySpiritCollectWorkerActive=true
        state.infinityPhase="COLETA SPIRIT"
        state.infinityStatus="Spirit derrotado: aguardando bau sem sair do mapa"
        state.currentTarget=nil
        state.clickedTarget=nil
        cancelActiveTween()
        spiritLog("INFINITY_TRAVA_ATIVADA","aguardando bau e restauracao antes das gemas")
    end
    task.spawn(function()
        task.wait(0.2)
        if not state.running then
            state.infinitySpiritCollectWorkerActive=false
            return
        end
        local success,result=xpcall(function()
            return state.spiritUserClaimChestWithDrop(world,bossPosition,nil)
        end,debug.traceback)
        if state.infinityFarmEnabled and state.infinitySpiritChestHold then
            local hold=state.infinitySpiritChestHold
            hold.attempts=(hold.attempts or 0)+1
            hold.retryAt=os.clock()+3
            if success and result then hold.claimRequested=true end
            if not success or not result then
                hold.status=hold.claimRequested and "RESTAURANDO COMBATE"
                    or "BAU PENDENTE; NOVA VERIFICACAO"
            end
        end
        state.infinitySpiritCollectWorkerActive=false
        if not success then spiritLog("WORKER_ERRO",result)
        else spiritLog("WORKER_ENCERRADO","success="..tostring(result)) end
    end)
end
local function spiritArm(model,source)
    if not state.spiritUserDropTeam or not model or not model.Parent
        or model.Name:lower()~="spirit_user" then return end
    local hum=model:FindFirstChildOfClass("Humanoid")
    local part=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not hum or not part or hum.Health<=0 then return end
    local _,_,hrp=getCharacterParts()
    if not hrp or (hrp.Position-part.Position).Magnitude>275 then return end
    if spiritWatch.model==model and spiritWatch.armed then
        spiritWatch.pos=part.Position
        return
    end
    if os.clock()-spiritWatch.lastTrigger<28 then return end
    spiritDisconnect()
    spiritWatch.model=model
    spiritWatch.hum=hum
    spiritWatch.pos=part.Position
    spiritWatch.world=spiritWorldOf(model)
    spiritWatch.armed=true
    spiritLog("BOSS_DETECTADO","source="..tostring(source).." pos="..
        tostring(spiritWatch.pos).." world="..spiritWatch.world)
    table.insert(spiritWatch.connections,hum.Died:Connect(function()
        spiritDeath("Humanoid.Died")
    end))
    table.insert(spiritWatch.connections,hum.HealthChanged:Connect(function(health)
        if health<=0 then spiritDeath("HealthChanged") end
    end))
    table.insert(spiritWatch.connections,model.AncestryChanged:Connect(function(_,parent)
        if not parent then spiritDeath("Model removed") end
    end))
end
function state.spiritWatchArm(model,source)
    spiritArm(model,source or "target")
end
function state.spiritWatchStep()
    if not state.spiritUserDropTeam or not state.running
        or (workspace:GetAttribute("GamemodeId") or "overworld")~="overworld" then return end
    local now=os.clock()
    if now-spiritWatch.lastScan<0.55 then return end
    spiritWatch.lastScan=now
    -- Observe the actual in-world boss, even if Auto Farm loses the cached
    -- lastMiniBossTarget or a camp marker stops saying CampStanding=true.
    local target=state.currentTarget
    if target and target.Parent then spiritArm(target,"currentTarget") end
    local last=state.lastMiniBossTarget
    if last and last~=target and last.Parent then spiritArm(last,"lastMiniBossTarget") end
    if not spiritWatch.armed then
        local hostiles=scanEcsUnits()
        for model in pairs(hostiles) do
            if model and model.Parent and model.Name:lower()=="spirit_user" then
                spiritArm(model,"ECS")
            end
        end
    end
    if not spiritWatch.armed and now-spiritWatch.lastFallback>=4 then
        spiritWatch.lastFallback=now
        -- The Boss model can be visible before its ECS entity appears.
        -- Perform a low-frequency fallback only in the mapped Curse City area.
        local maps=workspace:FindFirstChild("Maps")
        local city=maps and maps:FindFirstChild("city")
        if city then
            for _,inst in ipairs(city:GetDescendants()) do
                if inst:IsA("Model") and inst.Name:lower()=="spirit_user" then
                    spiritArm(inst,"Map city")
                    if spiritWatch.armed then break end
                end
            end
        end
    end
    if not spiritWatch.armed and now-spiritWatch.lastNoTarget>=90 then
        spiritWatch.lastNoTarget=now
        spiritLog("MONITOR_ATIVO","aguardando Spirit User no raio de 275 studs")
    end
    if spiritWatch.armed then
        if spiritWatch.hum and spiritWatch.hum.Health<=0 then
            spiritDeath("Health polled <= 0")
        elseif not spiritWatch.model or not spiritWatch.model.Parent then
            spiritDeath("Model disappeared")
        end
    end
end

end

-- beta12: isolate holiday logic in a short-lived lexical block to free
-- Luau registers before UI construction (avoids 200-register compilation limit).
do
-- Holiday hidden chest: short independent collection, never sets autoRaid=false.
-- Keep combat formation unchanged; final-boss claim retains original dual-team swap.
-- beta9: mapped-site holiday chest collector. The user has physically marked
-- the false-wall room. Do NOT infer a chest from that position alone.
-- Only a nearby, actually interactable chest object can trigger collection.
-- This replaces the old global mid-raid chest scanner to protect farming.
-- Verified manually marked inside both hidden rooms in Real Executor's JSON.
-- These are ROOM ANCHORS, not the precise physical chest coordinates.
local b4nMappedChestAnchors={
    ["Parede falsa"]=Vector3.new(-613.8,297,-108.4),
    ["Caverna"]=Vector3.new(-275.2,49.3,-224.2),
}
-- Observed possible cave chest in actual saved map; dynamic collection still
-- requires a valid current chest instance, never this coordinate alone.
local b4nMappedChestObserved={
    ["Caverna"]=Vector3.new(-295.7,46,-216.9),
}
local b4nMappedChestMapUpdated=-100
local b4nMappedChestLastAction=setmetatable({}, {__mode="k"})
local b4nMappedChestWorkerActive=false
local b4nMappedChestLastScan=0
local b4nMappedChestLastPlace=game.PlaceId
local b4nMappedChestCaught=0
-- beta9: protect the hidden room for 3.6 seconds after its last guard dies.
local b4nHolidayHold=nil
local b4nHolidayPendingKill=nil
local b4nHolidayGuardWatched=setmetatable({}, {__mode="k"})
local b4nHolidayGuardScanAt=-100
local b4nHolidayGuardScanResult={}
local b4nHolidayLastGuardSweep=-100
local b4nHolidayLastHeldSite=nil
local b4nHolidayLastHeldAt=-100
-- beta13: remember actual room combat; don't depend solely on Humanoid.Died.
local b4nHolidayRoomFight={}
local function b4nMappedChestLog(msg)
    b4nHolidayLog("[MAP beta19] "..msg)
end
local function b4nLoadHolidayMap()
    if os.clock()-b4nMappedChestMapUpdated<18 then return end
    b4nMappedChestMapUpdated=os.clock()
    if type(readfile)~="function" then return end
    local http=game:GetService("HttpService")
    for _,filename in ipairs({"B4N_HolidayChest_Map_v3.json","B4N_HolidayChest_Map_v2.json"}) do
        local ok,content=pcall(readfile,filename)
        if ok and type(content)=="string" then
            local parsedOk,parsed=pcall(function()return http:JSONDecode(content)end)
            if parsedOk and type(parsed)=="table" and tonumber(parsed.placeId)==game.PlaceId then
                local anchors=parsed.anchors
                if type(anchors)=="table" then
                    for _,name in ipairs({"Parede falsa","Caverna"}) do
                        local r=anchors[name]
                        local p=r and r.position
                        if type(p)=="table" and type(p.x)=="number"
                            and type(p.y)=="number" and type(p.z)=="number" then
                            b4nMappedChestAnchors[name]=Vector3.new(p.x,p.y,p.z)
                        end
                    end
                end
                return
            end
        end
    end
end
local function b4nIsChestName(label)
    label=tostring(label or ""):lower()
    -- Excludes "bauble": a decoration incorrectly matched by the old mapper.
    return label:find("chest",1,true)~=nil
        or label:find("treasure",1,true)~=nil
        or label:find("secretbox",1,true)~=nil
        or label:find("baú",1,true)~=nil
        or label:find("bau_",1,true)~=nil
        or label:find("bau ",1,true)~=nil
        or label:find("cofre",1,true)~=nil
end
local function b4nChestPromptRoot(prompt)
    local cur=prompt
    local best=nil
    for _=1,5 do
        if not cur or cur==workspace then break end
        if cur:GetAttribute("ChestId")~=nil then return cur end
        if (cur:IsA("Model") or cur:IsA("BasePart")) and b4nIsChestName(cur.Name) then
            best=best or cur
        end
        cur=cur.Parent
    end
    return best
end
local function b4nMapGetAnchorNearPlayer(hrp)
    b4nLoadHolidayMap()
    local bestName,bestPos,bestDist=nil,nil,math.huge
    for name,pos in pairs(b4nMappedChestAnchors) do
        local d=(pos-hrp.Position).Magnitude
        if d<=125 and d<bestDist then
            bestName,bestPos,bestDist=name,pos,d
        end
    end
    return bestName,bestPos,bestDist
end
local function b4nMappedChestCandidate(root,prompt,anchor,source)
    if not root or not root.Parent then return nil end
    local pos=prompt and getPromptPosition(prompt) or findInstancePosition(root)
    if not pos then return nil end
    if (pos-anchor).Magnitude>48 then return nil end
    local id=root:GetAttribute("ChestId")
    local eligible=false
    local isKey=false
    if id~=nil then
        eligible,id,isKey=isChestEligible(root,state.openKeyChests)
        if not eligible then return nil end
    elseif not prompt or not prompt.Enabled then
        return nil
    end
    if not id and not CollectionService:HasTag(root,"Chest")
        and not b4nIsChestName(root.Name)
        and not (prompt and b4nIsChestName(tostring(prompt.ObjectText).." "..tostring(prompt.ActionText))) then
        return nil
    end
    local stateInfo=b4nMappedChestLastAction[root]
    if stateInfo and (stateInfo.count or 0)>=3 then return nil end
    if stateInfo and (os.clock()-(stateInfo.at or 0))<7 then return nil end
    return {obj=root,prompt=prompt,pos=pos,id=id,isKey=isKey,source=source}
end
local function b4nFindMappedSecretChest(anchor)
    -- Primary normal-game mechanism: Chest tag + ChestId.
    for _,chest in ipairs(CollectionService:GetTagged("Chest")) do
        local prompt=chest:FindFirstChildWhichIsA("ProximityPrompt",true)
        local result=b4nMappedChestCandidate(chest,prompt,anchor,"Chest tag")
        if result then return result end
    end
    -- Fallback: some hidden chests receive ChestId/prompt before the tag.
    -- This scan runs only while inside a confirmed hiding room.
    for _,obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            local cid=obj:GetAttribute("ChestId")
            if cid~=nil then
                local result=b4nMappedChestCandidate(obj,obj:FindFirstChildWhichIsA("ProximityPrompt",true),anchor,"ChestId")
                if result then return result end
            end
        elseif obj:IsA("ProximityPrompt") and obj.Enabled then
            local label=tostring(obj.ActionText).." "..tostring(obj.ObjectText)
            if b4nIsChestName(label) then
                local root=b4nChestPromptRoot(obj)
                local result=root and b4nMappedChestCandidate(root,obj,anchor,"Prompt")
                if result then return result end
            end
        end
    end
    return nil
end
local function b4nCollectMappedChest(item,anchorName)
    if not item or not item.obj or not item.obj.Parent then return end
    local _,_,hrp=getCharacterParts()
    if not hrp then return end
    b4nMappedChestLog(string.format("Found %s at (%.1f,%.1f,%.1f) source=%s ChestId=%s",
        anchorName,item.pos.X,item.pos.Y,item.pos.Z,item.source,tostring(item.id)))
    local dist=(hrp.Position-item.pos).Magnitude
    if dist>17 then
        -- Capped, nonblocking travel. We never wait on Tween.Completed here.
        moveToCFrame(hrp,CFrame.lookAt(item.pos+Vector3.new(0,1,5),item.pos),false)
        local untilAt=os.clock()+1.2
        repeat
            task.wait(0.1)
            if not state.autoRaid then return end
            _,_,hrp=getCharacterParts()
            if not hrp then return end
            dist=(hrp.Position-item.pos).Magnitude
        until dist<=17 or os.clock()>=untilAt
        if dist>17 then
            b4nMappedChestLog("Not close enough yet; combat resumes")
            return
        end
    end
    local last=b4nMappedChestLastAction[item.obj] or {count=0}
    last.at=os.clock()
    last.count=(last.count or 0)+1
    b4nMappedChestLastAction[item.obj]=last
    local actionSent=false
    if item.id then
        local net=ReplicatedStorage:FindFirstChild("Network")
        local open=net and net:FindFirstChild("OpenChest")
        if open and open:IsA("RemoteEvent") then
            local ok,err=pcall(function()open:FireServer(item.id)end)
            actionSent=ok
            b4nMappedChestLog("OpenChest id="..tostring(item.id).." sent="..tostring(ok).." "..tostring(err or ""))
        end
    end
    if item.prompt and item.prompt.Parent and item.prompt.Enabled then
        -- Fire proximity prompt only as a fallback; no unbounded hold in main farm loop.
        if not actionSent and type(fireproximityprompt)=="function" then
            local ok=pcall(fireproximityprompt,item.prompt)
            actionSent=ok or actionSent
            b4nMappedChestLog("Prompt triggered="..tostring(ok))
        end
    end
    if actionSent then
        task.wait(0.25)
        if not item.obj.Parent then
            b4nMappedChestCaught+=1
            b4nMappedChestLog("Chest removed after claim ("..tostring(b4nMappedChestCaught)..")")
        else
            b4nMappedChestLog("Opening requested; reward not yet confirmed")
        end
    else
        b4nMappedChestLog("No usable chest interaction; combat resumes")
    end
end
local function b4nHolidayChestStep(statusLabel)
    if not state.autoRaid
        or (workspace:GetAttribute("GamemodeId") or "")~="raid"
        or b4nRaidFinishedConfirmed() then return false end
    -- beta14: RESTORE the proven beta12 opportunistic collection path.
    -- The beta13 hold path still waits its full 3.6 seconds in
    -- b4nHolidayPauseAfterGuards. If a guard disappears without triggering
    -- that hold, the visible baú is still claimed like in beta12.
    if b4nMappedChestWorkerActive then return true end
    local now=os.clock()
    if now-b4nMappedChestLastScan<(b4nHolidayHold and 0.28 or 0.65) then return false end
    b4nMappedChestLastScan=now
    local _,_,hrp=getCharacterParts()
    if not hrp then return false end
    local name,anchor=b4nMapGetAnchorNearPlayer(hrp)
    if not anchor then return false end
    local chest=b4nFindMappedSecretChest(anchor)
    if not chest then return false end
    if not b4nHolidayHold then
        b4nMappedChestLog("OPPORTUNISTIC beta12 path "..name..
            " ChestId="..tostring(chest.id).." (waiting hold not required)")
    else
        b4nMappedChestLog("POST-HOLD chest path "..name..
            " held="..string.format("%.2f",now-b4nHolidayHold.began).."s")
    end
    -- Never alter the combat/drop team during the raid.
    b4nMappedChestWorkerActive=true
    state.holidayChestBusy=true
    task.spawn(function()
        local ok,err=pcall(b4nCollectMappedChest,chest,name)
        if not ok then b4nMappedChestLog("ERROR "..tostring(err)) end
        -- Always release the raid combat loop.
        b4nMappedChestWorkerActive=false
        state.holidayChestBusy=false
        if statusLabel then
            pcall(function()statusLabel.Text="  [Raid] Retomando combate apos checar bau"end)
        end
    end)
    return true
end


-- beta9: observe kills near mapped hideouts, stay in the room 3.6 seconds,
-- attempt the spawned chest, then unconditionally resume Auto Raid.
-- Died/HealthChanged are connected only to hostiles near a mapped anchor.
local function b4nHolidayGuardsNear(anchor)
    if not anchor then return false end
    local hostiles=scanEcsUnits()
    for model in pairs(hostiles) do
        if model and model.Parent then
            local h=model:FindFirstChildOfClass("Humanoid")
            local part=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            if h and part and h.Health>0 and (part.Position-anchor).Magnitude<=95 then
                return true
            end
        end
    end
    return false
end
local function b4nHolidayRecordGuardDeath(humanoid,anchorName,anchor)
    if not state.autoRaid or workspace:GetAttribute("GamemodeId")~="raid" then return end
    if humanoid.Health>0 then return end
    -- The same hideout cannot pause farming repeatedly for one guard death.
    if b4nHolidayHold and b4nHolidayHold.name==anchorName then return end
    if b4nHolidayLastHeldSite==anchorName
        and os.clock()-b4nHolidayLastHeldAt<25 then return end
    b4nHolidayPendingKill={name=anchorName,anchor=anchor,at=os.clock()}
    b4nMappedChestLog("GUARD DOWN near "..anchorName.."; verify last mob before waiting")
end

-- beta13: real guards may vanish from ECS without Humanoid.Died firing.
-- Record evidence of an active room whenever Auto Raid encounters a mob in it.
local function b4nHolidayRememberEnemy(model,anchorName,anchor)
    if not model or not model.Parent or not anchor then return end
    local part=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not part or (part.Position-anchor).Magnitude>95 then return end
    local room=b4nHolidayRoomFight[anchorName]
    if not room then
        room={anchor=anchor,armed=false,lastSeenAt=-100}
        b4nHolidayRoomFight[anchorName]=room
    end
    if not room.armed then
        b4nMappedChestLog("ROOM ARMED "..anchorName.." mob="..tostring(model.Name))
    end
    room.armed=true
    room.anchor=anchor
    room.lastSeenAt=os.clock()
end

local function b4nHolidayWatchGuard(model,anchorName,anchor)
    if not model or not model.Parent or not anchor then return end
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    local root=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not humanoid or not root or humanoid.Health<=0 then return end
    if (root.Position-anchor).Magnitude>95 then return end
    b4nHolidayRememberEnemy(model,anchorName,anchor)
    if b4nHolidayGuardWatched[humanoid] then return end
    b4nHolidayGuardWatched[humanoid]=true
    local signaled=false
    local function onDead()
        if signaled then return end
        signaled=true
        b4nHolidayRecordGuardDeath(humanoid,anchorName,anchor)
    end
    humanoid.Died:Connect(onDead)
    humanoid.HealthChanged:Connect(function(health)
        if health<=0 then onDead() end
    end)
end
local function b4nHolidayObserveTarget(target)
    if not target or not target.Parent or not state.autoRaid
        or workspace:GetAttribute("GamemodeId")~="raid" then return end
    local _,_,hrp=getCharacterParts()
    if not hrp then return end
    local name,anchor=b4nMapGetAnchorNearPlayer(hrp)
    if name and anchor then b4nHolidayWatchGuard(target,name,anchor) end
end
local function b4nHolidayObserveArea()
    if os.clock()-b4nHolidayLastGuardSweep<0.85 then return end
    b4nHolidayLastGuardSweep=os.clock()
    local _,_,hrp=getCharacterParts()
    if not hrp then return end
    local name,anchor=b4nMapGetAnchorNearPlayer(hrp)
    if not name or not anchor then return end
    local hostiles=scanEcsUnits()
    for model in pairs(hostiles) do
        b4nHolidayWatchGuard(model,name,anchor)
    end
end

local function b4nHolidayBeginRoomHold(name,anchor,why,now,statusLabel)
    b4nHolidayPendingKill=nil
    b4nHolidayLastHeldSite=name
    b4nHolidayLastHeldAt=now
    local room=b4nHolidayRoomFight[name]
    if room then room.armed=false; room.lastSeenAt=-100 end
    b4nHolidayHold={
        name=name,anchor=anchor,
        began=now,readyAt=now+3.6,deadline=now+6.6,
        actionStarted=false
    }
    cancelActiveTween()
    local _,_,hrp=getCharacterParts()
    if hrp and (hrp.Position-anchor).Magnitude>36 then
        pcall(function()hrp.CFrame=CFrame.new(anchor+Vector3.new(0,2,0))end)
    end
    b4nMappedChestLastScan=-100
    b4nMappedChestLog("ROOM CLEAR "..name.." why="..tostring(why)..
       " | waiting 3.6s to spawn chest")
    if statusLabel then
        pcall(function()statusLabel.Text="  [Natal] Guardas derrotados: esperando bau"end)
    end
end

local function b4nHolidayPauseAfterGuards(statusLabel)
    if not state.autoRaid or workspace:GetAttribute("GamemodeId")~="raid"
        or b4nRaidFinishedConfirmed() then
        b4nHolidayHold=nil
        b4nHolidayPendingKill=nil
        return false
    end
    b4nHolidayObserveArea()
    local now=os.clock()
    local pending=b4nHolidayPendingKill
    if not b4nHolidayHold and pending then
        if now-pending.at>8 then
            b4nHolidayPendingKill=nil
        elseif not b4nHolidayGuardsNear(pending.anchor) then
            b4nHolidayBeginRoomHold(pending.name,pending.anchor,"Death event",now,statusLabel)
        end
    end
    if not b4nHolidayHold then
        -- The room was observed fighting, but the enemy was removed or
        -- became untargetable without a Died event. Catch that transition
        -- before choosing the next wave's enemy or teleporting elsewhere.
        local _,_,hrp=getCharacterParts()
        if hrp then
            for name,room in pairs(b4nHolidayRoomFight) do
                if room.armed and now-room.lastSeenAt<=8
                    and (hrp.Position-room.anchor).Magnitude<=250
                    and (b4nHolidayLastHeldSite~=name or now-b4nHolidayLastHeldAt>=25)
                    and not b4nHolidayGuardsNear(room.anchor) then
                    b4nHolidayBeginRoomHold(name,room.anchor,"Hostile despawn/clear",now,statusLabel)
                    break
                end
            end
        end
    end
    local hold=b4nHolidayHold
    if not hold then return false end
    if b4nHolidayGuardsNear(hold.anchor) then
        b4nMappedChestLog("More guards active: cancel hold, resume combat")
        b4nHolidayHold=nil
        return false
    end
    if now<hold.readyAt then
        if statusLabel then
            pcall(function()
                statusLabel.Text=string.format(
                    "  [Natal] Guardas derrotados. Aguardando bau: %.1fs",
                    math.max(0,hold.readyAt-now))
            end)
        end
        return true -- Crucial: do not teleport to the next room.
    end
    if hold.actionStarted then
        if b4nMappedChestWorkerActive or state.holidayChestBusy then return true end
        b4nMappedChestLog("Chest attempt ended; resume Auto Raid")
        b4nHolidayHold=nil
        return false
    end
    if b4nHolidayChestStep(statusLabel) then
        hold.actionStarted=true
        return true
    end
    if now<hold.deadline then
        if statusLabel then
            pcall(function()statusLabel.Text="  [Natal] Procurando bau secreto na sala..." end)
        end
        return true
    end
    b4nMappedChestLog("No interactable chest detected within 6.6s; resume combat")
    b4nHolidayHold=nil
    return false
end

-- Export only callable entries; all scratch locals are released after this scope.
state._b4nHolidayChestStep=b4nHolidayChestStep
state._b4nHolidayPauseAfterGuards=b4nHolidayPauseAfterGuards
state._b4nHolidayObserveTarget=b4nHolidayObserveTarget
state._b4nMappedChestAnchors=b4nMappedChestAnchors
state._b4nMappedChestLog=b4nMappedChestLog
end

-- Holiday scheduler: one priority controller arbitrates Raid and Christmas gifts.
-- A 30-minute phase is CALIBRATED by the actual game event; the UTC half-hour
-- fallback is marked estimated and must never be presented as server-confirmed.
local function b4nGiftEta()
    -- The game event is aligned to wall-clock :00/:30, not 30 min after
    -- a client receives a delayed spawn notification.
    local now = os.time()
    local nextTick = (math.floor(now/1800)+1)*1800
    return math.max(0,nextTick-now), "horario fixo :00 / :30", nextTick
end
state.getGiftEta = b4nGiftEta
local function b4nGiftEstimatedRaidTime()
    local samples=state.giftRaidSamples
    if type(samples)~="table" or #samples==0 then return 360 end
    local sorted={}
    for _,sample in ipairs(samples) do
        local n=tonumber(sample)
        if n and n>20 and n<1500 then table.insert(sorted,n) end
    end
    if #sorted==0 then return 360 end
    table.sort(sorted)
    local at=math.clamp(math.ceil(#sorted*0.85),1,#sorted)
    return math.max(60,math.ceil(sorted[at]))
end
state.getGiftEstimatedRaidTime = b4nGiftEstimatedRaidTime
function state.recordRaidDuration()
    if state.giftRaidMeasured then return end
    local begin=tonumber(state.giftRaidRunStartUnix) or 0
    local secs=os.time()-begin
    if begin < 1 or secs<20 or secs>1500 then return end
    state.giftRaidMeasured=true
    if type(state.giftRaidSamples)~="table" then state.giftRaidSamples={} end
    table.insert(state.giftRaidSamples,secs)
    while #state.giftRaidSamples>8 do table.remove(state.giftRaidSamples,1) end
    local total=0
    for _,n in ipairs(state.giftRaidSamples) do total+=n end
    state.giftRaidAverageSec=math.floor(total/#state.giftRaidSamples+0.5)
    saveConfig()
end
function state.giftShouldHoldRaid()
    if not state.running or not state.autoChristmasGifts or not state.autoRaid then return false end
    if state.giftBusy or state.giftEventPending then return true end
    if type(state.giftCombatSnapshot)=="table" and #state.giftCombatSnapshot>0 then return true end
    local now=os.time()
    if (tonumber(state.giftBusyUntilUnix) or 0)>now then return true end
    local remaining=b4nGiftEta()
    local expected=b4nGiftEstimatedRaidTime()
    local buffer=math.max(30, tonumber(state.giftSafetyBufferSec) or 90)
    return remaining<=expected+buffer
end
function state.giftShouldLeaveRaid()
    if not state.running or not state.autoChristmasGifts then return false end
    if state.giftEventPending then return true end
    local eta=b4nGiftEta()
    return eta<=90
end
function state.giftDetectDue()
    if not state.running or not state.autoChristmasGifts then return false end
    local worlds=state.giftGetWorlds and state.giftGetWorlds() or {}
    local now=os.time()
    local tick=math.floor(now/1800)*1800
    -- Live enemies always take priority, even if a previous attempt
    -- incorrectly marked the current window complete.
    if type(worlds)=="table" and next(worlds)~=nil then
        if not state.giftEventPending then
            state.giftActiveTickUnix=tick
            state.giftBusyUntilUnix=now+195
            state.giftEventPending=true
            saveConfig()
        end
        return true
    end
    if not state.giftEventPending
        and (tonumber(state.giftHandledTickUnix) or 0)==tick then return false end
    if state.giftEventPending then
        if (tonumber(state.giftBusyUntilUnix) or 0) < now then
            state.giftHandledTickUnix=state.giftActiveTickUnix
            state.giftEventPending=false
            state.giftBusyUntilUnix=0
            state.giftLastResult="Janela de presentes encerrada; retornando Raid"
            saveConfig()
            return false
        end
        return true
    end
    local remaining, _, nextTick=b4nGiftEta()
    local eventTick=nil
    if remaining<=15 then
        eventTick=nextTick
    elseif now-tick<=150 then
        -- Handles hub started just AFTER :00/:30, not only before it.
        eventTick=tick
    end
    if eventTick and (tonumber(state.giftHandledTickUnix) or 0)~=eventTick then
        state.giftActiveTickUnix=eventTick
        state.giftEventPending=true
        state.giftBusyUntilUnix=eventTick+180
        saveConfig()
        return true
    end
    return false
end
function state.giftStatusText()
    local eta,confidence=b4nGiftEta()
    local s=math.max(0,math.floor(eta))
    local count=type(state.giftRaidSamples)=="table" and #state.giftRaidSamples or 0
    local est=b4nGiftEstimatedRaidTime()
    local nextText=string.format("%02d:%02d",math.floor(s/60),s%60)
    return "Caixas: "..nextText.." ("..confidence..")"..
        "\nMundos indicados: "..tostring(state.giftWorldCount or 0)..
        " | Varredura: "..tostring(state.giftSweepIndex or 0)..
        "/"..tostring(#(state.giftSweepWorlds or {}))..
        "\nDeteccao: "..tostring(state.giftDetectionSource or "Aguardando")..
        "\nRaid media: "..tostring(math.floor(tonumber(state.giftRaidAverageSec) or 360)).."s / estimativa: "..est.."s"..
        "\nAmostras: "..count.." | Reserva: "..tostring(state.giftSafetyBufferSec).."s"..
        "\n"..tostring(state.giftLastResult or "")
end
-- Cross-world fallback: when the global gift-state API gives no world IDs,
-- probe released worlds after :00/:30. Keep a cursor so this stays interruptible.
function state.giftNextSweepWorld()
    local now=os.time()
    local tick=math.floor(now/1800)*1800
    if now-tick<4 or now-tick>180 then return nil end
    if state.giftSweepTick~=tick then
        state.giftSweepTick=tick
        state.giftSweepIndex=0
        local entries={}
        local seen={}
        local function add(id)
            if type(id)=="string" and id~="" and id~="All" and not seen[id] then
                seen[id]=true
                table.insert(entries,id)
            end
        end
        add(resolveWorldName("Current"))
        local ok,released=pcall(function()
            return OverworldMode and OverworldMode.getReleasedWorlds
                and OverworldMode.getReleasedWorlds()
        end)
        if ok and type(released)=="table" then
            for _,w in ipairs(released) do
                if type(w)=="table" then add(w.id or w.worldId)
                elseif type(w)=="string" then add(w) end
            end
        end
        if #entries<=1 then
            local maps=workspace:FindFirstChild("Maps")
            if maps then for _,m in ipairs(maps:GetChildren()) do add(m.Name) end end
        end
        state.giftSweepWorlds=entries
    end
    local list=state.giftSweepWorlds
    if type(list)~="table" then return nil end
    state.giftSweepIndex=(tonumber(state.giftSweepIndex) or 0)+1
    return list[state.giftSweepIndex],state.giftSweepIndex,#list
end
function state.giftDoCycle(statusLabel)
    if not state.autoChristmasGifts or not state.giftEventPending then return false end
    if (workspace:GetAttribute("GamemodeId") or "overworld")~="overworld" then return false end
    if state.giftRestorePending then
        if os.clock()<(tonumber(state.giftNextRecoveryTryAt) or 0) then return true end
        state.giftNextRecoveryTryAt=os.clock()+5
        if state.giftRestoreCombat() then
            state.giftRestorePending=false
            state.giftBusy=false
            state.giftHandledTickUnix=state.giftActiveTickUnix
            state.giftEventPending=false
            state.giftBusyUntilUnix=0
            state.giftLastResult="Presentes finalizados: Combate restaurado, Infinity liberado"
            state.infinityGiftSweepCollected=false
            saveConfig()
        end
        return true
    end
    if state.giftBusy then return true end
    local timeNow=os.time()
    if timeNow - (tonumber(state.giftLastAttemptUnix) or 0)<8 then return true end
    local worlds=state.giftGetWorlds and state.giftGetWorlds() or {}
    local fromSweep=false
    if type(worlds)~="table" or next(worlds)==nil then
        local nextWorld,index,total=state.giftNextSweepWorld()
        if not nextWorld then
            if state.infinityFarmEnabled and state.infinityGiftSweepCollected
                and type(state.giftCombatSnapshot)=="table"
                and #state.giftCombatSnapshot>0 then
                state.giftBusy=false
                state.giftRestorePending=true
                state.giftLastResult="Ultimo presente coletado; restaurando Combate"
                return true
            end
            -- Before spawn time: wait. After sweeping all released worlds:
            -- keep the priority through the remainder of the event window.
            state.giftLastResult="Natal: varredura concluida ou aguardando evento"
            return true
        end
        worlds={[nextWorld]=true}
        fromSweep=true
        state.giftLastResult="Procurando presentes em "..nextWorld..
            " ("..tostring(index).."/"..tostring(total)..")"
    end
    state.giftLastAttemptUnix=timeNow
    local dropIds=dualSelectIds("drop")
    if not dropIds or #dropIds==0 then
        state.giftLastResult="Aguardando configuracao do time de Drop"
        if statusLabel then statusLabel.Text="[Natal] Registre time de Drop antes da coleta" end
        return true
    end
    local original=state.giftCombatSnapshot
    if not state.giftOriginWorld then
        local current=resolveWorldName("Current")
        if type(current)=="string" and current~="All" then
            state.giftOriginWorld=current
        end
    end
    if type(original)~="table" or #original==0 then
        -- Before resuming Auto Raid, restore its configured combat formation.
        -- For players without a combat preset, preserve the prior equipped team.
        original=((state.autoRaid or state.infinityFarmEnabled) and dualSelectIds("combat")) or dualCurrent()
        if original and #original>0 then
            state.giftCombatSnapshot=dualCopy(original)
            saveConfig()
        end
    end
    if not original or #original==0 then
        state.giftLastResult="Aguardando time de Combate para restaurar"
        return true
    end
    state.giftBusy=true
    state.giftLastResult="Equipando time de Drop..."
    local ok,why=dualSwitch(dropIds)
    if not ok or not dualSame(dualCurrent(),dropIds) then
        state.giftLastResult="Erro ao equipar Drop: "..tostring(why or "nao confirmado")
        state.giftBusy=false
        return true
    end
    local broken=state.claimChristmasGiftsInOverworld(statusLabel,worlds)
    local remaining=state.giftGetWorlds and state.giftGetWorlds() or {}
    if fromSweep then
        if broken>0 then state.infinityGiftSweepCollected=true end
        state.giftBusy=false
        state.giftLastResult="Varredura: "..tostring(broken)..
            " presentes quebrados neste mundo; seguindo para proximo"
        saveConfig()
        -- This was only a probe; do not conclude the event after one empty map.
        return true
    end
    if type(remaining)=="table" and next(remaining)~=nil then
        state.giftBusy=false
        state.giftLastResult="Natal: "..tostring(broken)..
            " caixas quebradas; ainda ha presentes. Time Drop mantido."
        saveConfig()
        -- Next pass attempts pending boxes with Drop still equipped.
        return true
    end
    -- Only restore after every detected present has been destroyed or vanished.
    local restoreOk,restoreError
    if state.infinityFarmEnabled and state.infinityTeamSwitch then
        restoreOk,restoreError=state.infinityTeamSwitch(original,"presente -> combate",2)
    else
        restoreOk,restoreError=dualSwitch(original)
    end
    if not restoreOk or not dualSame(dualCurrent(),original) then
        state.giftLastResult="ERRO: combate nao restaurado: "..tostring(restoreError)
        -- beta21: queue recovery instead of a permanent giftBusy deadlock.
        state.giftBusy=false
        state.giftRestorePending=true
        state.giftNextRecoveryTryAt=0
        saveConfig()
        return true
    end
    state.giftCombatSnapshot={}
    state.giftRestorePending=false
    state.giftBusy=false
    local origin=state.giftOriginWorld
    if type(origin)=="string" and origin~="All" and resolveWorldName("Current")~=origin then
        state.giftBusy=true
        ensureWorldTravel(origin,statusLabel)
        state.giftBusy=false
    end
    state.giftOriginWorld=nil
    state.giftLastResult="Natal: "..tostring(broken)..
        " caixas destruidas (drop instantaneo); combate restaurado"
    state.giftHandledTickUnix=state.giftActiveTickUnix
    state.giftEventPending=false
    state.giftBusyUntilUnix=0
    state.infinityGiftSweepCollected=false
    saveConfig()
    return true
end
-- Recover combat after event expiry or an interrupted teleport, before resuming Raid.
function state.giftRestoreCombat()
    local target=state.giftCombatSnapshot
    if type(target)~="table" or #target==0 then return true end
    local ok,err
    if state.infinityFarmEnabled and state.infinityTeamSwitch then
        ok,err=state.infinityTeamSwitch(target,"recuperacao do combate",2)
    else
        ok,err=dualSwitch(target)
    end
    if not ok or not dualSame(dualCurrent(),target) then
        state.giftLastResult="Aguardando restauracao do Combate: "..tostring(err)
        return false
    end
    state.giftCombatSnapshot={}
    state.giftRestorePending=false
    state.giftBusy=false
    local origin=state.giftOriginWorld
    if type(origin)=="string" and origin~="All" and resolveWorldName("Current")~=origin then
        state.giftBusy=true
        ensureWorldTravel(origin)
        state.giftBusy=false
    end
    state.giftOriginWorld=nil
    state.giftLastResult="Evento encerrado; time de Combate restaurado"
    saveConfig()
    return true
end
-- Instant Teleports (Worlds, Hub Warps, NPCs, Boss Gates, Banners, Merchants, Machines)
function state._fn_getTeleportDestinations(category)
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

function state._fn_executeTeleport(entry, statusLabel)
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
function state._fn_getActiveMerchantSet()
	return { GoldMerchant = true, RaidMerchant = true, TowerMerchant = true, CandyCaneMerchant = true, DefenseMerchant = true, ShardMerchant = true }
end

function state._fn_getOfferPurchaseCap(mId, off, snap, weekNum)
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

function state._fn_getMerchantItemChoices()
	local seen, out = {}, {}
	if not MerchantCatalog or not MerchantCatalog.getAll then return out end
	local activeSet = state._fn_getActiveMerchantSet()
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
					local cap, pack = state._fn_getOfferPurchaseCap(mId, off, snap, weekNum)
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
	for _, it in ipairs(state._fn_getMerchantItemChoices()) do valid[it.value] = true end
	for itemId in pairs(state.selectedMerchantItems) do
		if not valid[itemId] then state.selectedMerchantItems[itemId] = nil end
	end
end

function state.getMerchantCostSummary()
	local snap = getDataSnapshot()
	local it = (snap and snap.Items) or {}
	local activeSet = state._fn_getActiveMerchantSet()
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
					local cap, pack = state._fn_getOfferPurchaseCap(mId, off, snap, weekNum)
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

function state._fn_runAutoBuyMerchants(statusLabel, manual)
	if not MerchantCatalog or not MerchantCatalog.getAll then return 0 end
	local buyRemote = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("PurchaseMerchantOffer")
	local snap = getDataSnapshot()
	if not buyRemote or not snap then return 0 end
	local activeSet = state._fn_getActiveMerchantSet()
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
					local cap, pack = state._fn_getOfferPurchaseCap(mId, off, snap, weekNum)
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
function state._fn_runAutoClaimRewards(statusLabel, manual)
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

function state._fn_redeemCodesBatch(rawText, statusLabel, resultLbl)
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

function state._fn_extractKeywords(text)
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

function state._fn_classifyObjective(text)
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

function state._fn_isQuestAllowedByFilter(qId)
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

function state._fn_parseQuestObjectives()
	local list, allKws = {}, {}
	local snap = getDataSnapshot()
	local targetWorld = resolveWorldName(state.questMap)
	if snap and snap.QuestProgress and QuestsConfig and QuestsConfig.getQuest and QuestLogic then
		local ctx = QuestLogic.contextOf and QuestLogic.contextOf(snap)
		for qId in pairs(snap.QuestProgress) do
			if not state._fn_isQuestAllowedByFilter(qId) then continue end
			local isDaily = ((QuestsConfig.isDailyId and QuestsConfig.isDailyId(qId)) or tostring(qId):lower():find("daily")) ~= nil
			if isDaily and not state.includeDailyQuests then continue end
			local isWeekly = ((QuestsConfig.isWeeklyId and QuestsConfig.isWeeklyId(qId)) or tostring(qId):lower():find("weekly")) ~= nil
			if isWeekly and not state.includeWeeklyQuests then continue end
			local okW, qWorld = pcall(QuestsConfig.worldOf, qId)
			if targetWorld ~= "All" and okW and qWorld and qWorld ~= targetWorld then continue end
			local st = ctx and QuestLogic.getQuestState and QuestLogic.getQuestState(qId, ctx)
			if st == "ready" or st == "ready_to_claim" or st == "complete" or st == "claimable" then
				local okQ, qDef = pcall(QuestsConfig.getQuest, qId)
				local kws = state._fn_extractKeywords(qDef and qDef.displayName or qId)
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
							for kw in pairs(state._fn_extractKeywords(fl:gsub("_", " "))) do kws[kw] = true end
						end
						if type(ob.questItemIds) == "table" then for _, qi in ipairs(ob.questItemIds) do kws[tostring(qi):lower()] = true end end
						if ob.goal then for kw in pairs(state._fn_extractKeywords(ob.goal)) do kws[kw] = true end end
						if next(kws) == nil and qDef.displayName then kws = state._fn_extractKeywords(qDef.displayName) end
						for kw in pairs(kws) do allKws[kw] = true end
						table.insert(list, {
							questId = qId, isDaily = isDaily, heading = qDef.displayName or qId,
							headingKeywords = state._fn_extractKeywords(qDef.displayName or ""), text = ob.goal or qDef.displayName or qId,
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
			if not state._fn_isQuestAllowedByFilter(qId) then continue end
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
					local kws = state._fn_extractKeywords(cleanText)
					for k in pairs(kws) do allKws[k] = true end
					table.insert(list, { questId=qId, isDaily=isDaily, heading=heading, headingKeywords=state._fn_extractKeywords(heading), text=cleanText, kind=state._fn_classifyObjective(cleanText), keywords=kws, actionBtn=lBtn or aBtn })
				end
			end
		end
	end
	return list, allKws
end

function state._fn_autoClaimFinishedQuestsAction()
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

function state._fn_scanQuestItemChoices()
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

function state._fn_getMatchScore(name, keywords)
	local l, sc = name:lower(), 0
	for kw in pairs(keywords) do if l:find(kw, 1, true) then sc = sc + 1 end end
	return sc
end

function state._fn_findMatchingSpawnCampPositions(keywords, worldName)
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
						local cs = state._fn_getMatchScore((cp.Name .. " " .. tostring(cp:GetAttribute("CampId") or "")):lower(), keywords)
						if cs > 0 then table.insert(matches, { position=cp.Position, campName=cp.Name, score=cs + (keywords[mw] and 1 or 0) }) end
					end
				end
			end
		end
	end
	table.sort(matches, function(a, b) return a.score > b.score end)
	return matches
end

function state._fn_collectEnemyModels()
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

function state._fn_scanEnemyChoices()
	local _, _, hrp = getCharacterParts()
	local origin, maxR, wn = hrp and hrp.Position, state.maxRange, resolveWorldName(state.farmWorld)
	local counts = {}
	for _, ch in ipairs(state._fn_collectEnemyModels()) do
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
		if campId == "spirit_user" or (not state.infinityFarmEnabled and m:GetAttribute("BossRespawnAt") ~= nil) then
			if m:GetAttribute("CampStanding") == true then
				state.spiritUserRespawnAt = nil
			else
				local ra = tonumber(m:GetAttribute("BossRespawnAt"))
				if ra and ra > 0 then state.spiritUserRespawnAt = ra end
			end
		end
	end
end

function state._fn_getLiveBossCampWorld()
	local maps = workspace:FindFirstChild("Maps")
	for _, m in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
		local campId = m:GetAttribute("CampId")
		local isBossCamp = (campId == "spirit_user") or (not state.infinityFarmEnabled and m:GetAttribute("BossRespawnAt") ~= nil)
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

function state._fn_findLiveOverworldCampBoss(wn, candidates)
	local list = candidates or state._fn_collectEnemyModels()
	for _, m in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
		local campId = m:GetAttribute("CampId")
		local isBossCamp = (campId == "spirit_user") or (not state.infinityFarmEnabled and m:GetAttribute("BossRespawnAt") ~= nil)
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

function state._fn_getBestTarget(originPos, overrideKeywords, allowFallback)
	local maxR, wn = state.maxRange, resolveWorldName(state.farmWorld)
	local _, qKws = state._fn_parseQuestObjectives()
	if overrideKeywords then qKws = overrideKeywords end
	local hasQ, useQ = next(qKws) ~= nil, state.questPriority or (overrideKeywords ~= nil)
	local candidates = state._fn_collectEnemyModels()

	if state.prioritizeOverworldBoss and not overrideKeywords then
		local bossM, bPos = state._fn_findLiveOverworldCampBoss(state.huntingMiniBossWorld or wn, candidates)
		if bossM and bPos then
			return bossM, (bPos - originPos).Magnitude, false, nil
		end
	end

	if useQ and hasQ then
		local camps = state._fn_findMatchingSpawnCampPositions(qKws, wn)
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

	local hasEnemyFilter = (not state.infinityFarmEnabled) and next(state.selectedEnemies) ~= nil
	local bQM, bQD, bQS, bSM, bSD = nil, math.huge, 0, nil, math.huge
	for _, child in ipairs(candidates) do
		if isModelInWorld(child, wn) then
			local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
			local dist = (tH.Position - originPos).Magnitude
			if maxR == 0 or dist <= maxR then
				if useQ and hasQ then
					local qs = state._fn_getMatchScore(child.Name, qKws)
					if qs > 0 and (qs > bQS or (qs == bQS and dist < bQD)) then bQS = qs bQD = dist bQM = child end
				end
				if (not hasEnemyFilter or state.selectedEnemies[child.Name]) and dist < bSD then bSD = dist bSM = child end
			end
		end
	end
	if useQ and bQM then return bQM, bQD, true, nil end
	if state.infinityFarmEnabled and not overrideKeywords and state.infinityPickGemTarget
        and state.infinityPhase=="GEMAS" then
        local best,bestD=state.infinityPickGemTarget(originPos,wn,candidates,false)
        if best then return best,bestD,false,nil end
        -- An empty profitable-camp list must never send the player to
        -- Veil Vessel, Weeping Bud, Spirit User or any unrelated boss.
        return nil,math.huge,false,nil
    end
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


-- B4N INFINITY FARM beta24: Spirit chest hold prevents premature travel.
-- Reuse the proven Spirit and Christmas collectors; do not implement competing workers.
do
    local session={spots={},top={},lastScan=-100,lastSample=-100,lastProfileSave=-100,
        lastGemAt=0,previousGem=nil,previousSampleAt=nil,activeCamp=nil}
    local PROFILE_FILE="B4N_InfinityFarm_Spots_beta24.json"
    local function saveProfile()
        if type(writefile)~="function" then return false end
        local profile={version=1,spots={}}
        for key,slot in pairs(session.spots) do
            if (tonumber(slot.seconds) or 0)>0 or (tonumber(slot.visits) or 0)>0 then
                profile.spots[key]={world=tostring(slot.world),name=tostring(slot.name),
                    gained=math.max(0,tonumber(slot.gained) or 0),
                    seconds=math.max(0,tonumber(slot.seconds) or 0),
                    visits=math.max(0,tonumber(slot.visits) or 0)}
            end
        end
        local ok,json=pcall(HttpService.JSONEncode,HttpService,profile)
        return ok and pcall(writefile,PROFILE_FILE,json)
    end
    if type(isfile)=="function" and type(readfile)=="function" then
        local ok,raw=pcall(function()
            return isfile(PROFILE_FILE) and readfile(PROFILE_FILE) or nil
        end)
        if ok and type(raw)=="string" and #raw<220000 then
            local valid,profile=pcall(HttpService.JSONDecode,HttpService,raw)
            if valid and type(profile)=="table" and type(profile.spots)=="table" then
                local count=0
                for key,slot in pairs(profile.spots) do
                    count=count+1
                    if count>300 then break end
                    if type(key)=="string" and #key<150 and type(slot)=="table" then
                        session.spots[key]={key=key,world=tostring(slot.world or ""),
                            name=tostring(slot.name or ""),gained=math.max(0,tonumber(slot.gained) or 0),
                            seconds=math.max(0,tonumber(slot.seconds) or 0),
                            visits=math.max(0,tonumber(slot.visits) or 0)}
                    end
                end
            end
        end
    end
    -- Team changes may be throttled/delayed by the game. A rejected or
    -- unconfirmed switch must never freeze the event scheduler permanently.
    local function teamLog(text)
        local line=os.date("%H:%M:%S").." | "..tostring(text)
        local rows=state.infinityTeamLog
        if type(rows)~="table" then rows={} state.infinityTeamLog=rows end
        table.insert(rows,line)
        while #rows>100 do table.remove(rows,1) end
        warn("[B4N Infinity Team] "..line)
        if type(writefile)=="function" then
            pcall(writefile,"B4N_InfinityTeam_beta24.txt",table.concat(rows,"\n"))
        end
    end
    function state.infinityTeamSwitch(ids,context,maxAttempts)
        if type(ids)~="table" or #ids==0 then return false,"Equipe nao configurada" end
        if dualSame(dualCurrent(),ids) then return true end
        local tries=math.clamp(tonumber(maxAttempts) or 2,1,4)
        local lastWhy="Time nao confirmado"
        for attempt=1,tries do
            if not state.running then return false,"HUB encerrado" end
            if attempt>1 then task.wait(math.min(8,2+2*attempt)) end
            if dualSame(dualCurrent(),ids) then
                teamLog(tostring(context).." time confirmado apos atraso")
                return true
            end
            local ok,reason=dualSwitch(ids)
            if ok and dualSame(dualCurrent(),ids) then
                teamLog(tostring(context).." OK tentativa "..attempt)
                return true
            end
            lastWhy=tostring(reason or "confirmacao pendente")
            teamLog(tostring(context).." tentativa "..attempt.."/"..tries.." falhou: "..lastWhy)
        end
        return false,lastWhy
    end

    -- Resolve travel identifiers from the game: Ant Invasion is the requested
    -- gem world, "ant_hive" may refer to a separate raid and is not hardcoded.
    local function antMatch(str)
        local t=tostring(str or ""):lower():gsub("[^a-z0-9]","")
        return t:find("ant",1,true)~=nil and (
            t:find("invas",1,true)~=nil or t:find("island",1,true)~=nil
            or t:find("colony",1,true)~=nil or t=="ant" or t=="ants"
            or t:find("anthive",1,true)~=nil)
    end
    local function gemWorldId()
        if state.infinityGemWorldResolved and
            os.clock()-(state.infinityLastGemWorldResolve or 0)<15 then
            return state.infinityGemWorldResolved
        end
        if os.clock()-(state.infinityLastGemWorldResolve or -100)<9 then return nil end
        state.infinityLastGemWorldResolve=os.clock()
        local choices,seen={},{}
        local function add(id,label,source)
            if type(id)~="string" or id=="" or id=="Current" or id=="All" or seen[id] then return end
            seen[id]=true
            if antMatch(id) or antMatch(label) then
                local score=(antMatch(id) and 4 or 0)+(antMatch(label) and 2 or 0)+source
                table.insert(choices,{id=id,score=score})
            end
        end
        if OverworldMode and OverworldMode.getReleasedWorlds then
            local ok,worlds=pcall(OverworldMode.getReleasedWorlds)
            if ok and type(worlds)=="table" then
                for _,item in pairs(worlds) do
                    if type(item)=="string" then add(item,item,10)
                    elseif type(item)=="table" then
                        add(item.id or item.worldId or item.value,
                            item.displayName or item.label or item.name,10)
                    end
                end
            end
        end
        if HubWarpShared and HubWarpShared.worldDestinations then
            local ok,worlds=pcall(HubWarpShared.worldDestinations)
            if ok and type(worlds)=="table" then
                for _,item in pairs(worlds) do
                    if type(item)=="string" then add(item,item,8)
                    elseif type(item)=="table" then
                        add(item.id or item.worldId or item.value,
                            item.displayName or item.label or item.name,8)
                    end
                end
            end
        end
        local maps=workspace:FindFirstChild("Maps")
        if maps then for _,map in ipairs(maps:GetChildren()) do add(map.Name,map.Name,3) end end
        for _,opt in ipairs(state._fn_getWorldChoices()) do
            if type(opt)=="table" then add(opt.value,opt.label,2) end
        end
        local current=LocalPlayer:GetAttribute("OverworldWorldId")
        if type(current)=="string" then add(current,current,1) end
        table.sort(choices,function(a,b)return a.score>b.score end)
        state.infinityGemWorldResolved=choices[1] and choices[1].id or nil
        return state.infinityGemWorldResolved
    end
    function state.infinityResolveGemWorld()
        local setting=state.infinityGemWorld
        if type(setting)=="string" and setting~="Ant Invasion"
            and setting~="city" and setting~="Current" and setting~="All" then
            return setting
        end
        return gemWorldId()
    end
    -- A zero-gem target must be excluded at discovery, target selection AND
    -- attack dispatch. Normalize IDs from names/attributes (Amber Deposit,
    -- amber_deposit, AmberDeposit_1 all refer to the same resource enemy).
    local function blockedGemName(value)
        local id=tostring(value or ""):lower():gsub("[^a-z0-9]","")
        if id:find("amber",1,true) and id:find("deposit",1,true) then return true end
        for _,bad in ipairs({"veilvessel","weepingbud","spirituser",
            "antking","christmas","present","gift","bossgate"}) do
            if id:find(bad,1,true) then return true end
        end
        return false
    end
    local function gemEligible(enemy)
        if not enemy or not enemy.Parent or not isEnemyAlive(enemy) then return false end
        if blockedGemName(enemy.Name) then return false end
        for _,key in ipairs({"CampId","EnemyId","UnitId","ModelId","MobId","Id"}) do
            if blockedGemName(enemy:GetAttribute(key)) then return false end
        end
        return true
    end
    state.infinityIsGemTargetEligible=gemEligible
    state.infinityBlockedGemName=blockedGemName
    local FLAGS={"autoFarm","autoRaid","autoStage","autoTower","autoBoss","fullAutoQuest",
        "autoChristmasGifts","prioritizeOverworldBoss","prioritizeGemCamps",
        "autoWorldTravel","hopForMiniBoss","autoOpenChests","moveMode","farmWorld"}
    local function worldOf(marker)
        local maps=workspace:FindFirstChild("Maps")
        if maps then
            for _,folder in ipairs(maps:GetChildren()) do
                if marker:IsDescendantOf(folder) then return folder.Name end
            end
        end
        return resolveWorldName("Current")
    end
    local function campKey(world,marker,pos)
        local id=tostring(marker:GetAttribute("CampId") or marker.Name)
        return string.format("%s/%s/%d/%d",tostring(world),id,math.floor(pos.X/18),math.floor(pos.Z/18))
    end
    local function combatReady()
        local ids=dualSelectIds("combat")
        if not ids or #ids==0 then return false,"Equipe de Combate nao configurada" end
        if dualSame(dualCurrent(),ids) then return true end
        if os.clock()-(state.infinityLastTeamTry or 0)<3 then return false,"Equipando Combate..." end
        state.infinityLastTeamTry=os.clock()
        local ok,why=dualSwitch(ids)
        if not ok or not dualSame(dualCurrent(),ids) then
            return false,"Erro ao restaurar Combate: "..tostring(why)
        end
        return true
    end
    local function sampleGems()
        local now=os.clock()
        if now-session.lastSample<1.5 then return end
        session.lastSample=now
        local snap=getDataSnapshot()
        local items=snap and snap.Items
        local gems=items and tonumber(items.gems)
        if not gems then return end
        if session.previousGem~=nil and gems>session.previousGem then
            local delta=gems-session.previousGem
            state.infinitySessionGems=(tonumber(state.infinitySessionGems) or 0)+delta
            if state.infinityPhase=="GEMAS" and session.activeCamp then
                local slot=session.spots[session.activeCamp]
                if slot then slot.gained=(slot.gained or 0)+delta end
            end
        end
        if session.previousSampleAt and state.infinityPhase=="GEMAS" and session.activeCamp then
            local slot=session.spots[session.activeCamp]
            if slot then slot.seconds=(slot.seconds or 0)+math.min(5,now-session.previousSampleAt) end
        end
        session.previousGem=gems
        session.previousSampleAt=now
        if now-session.lastProfileSave>=90 then
            session.lastProfileSave=now
            saveProfile()
        end
    end
    local function mapCamps(originPos,world,candidates,hasFilter,force)
        if not force and os.clock()-session.lastScan<3 then return session.top end
        session.lastScan=os.clock()
        local all={}
        local markerCount=0
        for _,marker in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
            markerCount=markerCount+1
            if markerCount>350 then break end
            local campId=tostring(marker:GetAttribute("CampId") or "")
            if marker.Parent and not blockedGemName(campId)
                and not blockedGemName(marker.Name)
                and marker:GetAttribute("BossRespawnAt")==nil
                and marker:GetAttribute("CampStanding")~=false
                and (world=="All" or isModelInWorld(marker,world)) then
                local pos=findInstancePosition(marker)
                if pos then
                    local tier=tostring(marker:GetAttribute("PackVariant") or "medium"):lower()
                    local worldId=worldOf(marker)
                    local perKill=(tier=="elite" and 1.2) or (tier=="weak" and 0.8) or 1
                    if OverworldMode and OverworldMode.killGems then
                        local ok,v=pcall(OverworldMode.killGems,worldId,tier)
                        if ok and type(v)=="number" then perKill=v end
                    end
                    local count,nearest,nearDist=0,nil,math.huge
                    for _,enemy in ipairs(candidates) do
                        if gemEligible(enemy) and (not hasFilter or state.selectedEnemies[enemy.Name]) then
                            local root=enemy:FindFirstChild("HumanoidRootPart") or enemy.PrimaryPart
                            if root and (root.Position-pos).Magnitude<=38 and isEnemyAlive(enemy) then
                                local dist=(root.Position-originPos).Magnitude
                                if (tonumber(state.maxRange) or 0)<=0 or dist<=state.maxRange then
                                    count=count+1
                                    if dist<nearDist then nearest,nearDist=enemy,dist end
                                end
                            end
                        end
                    end
                    local key=campKey(worldId,marker,pos)
                    local slot=session.spots[key]
                    if not slot then
                        slot={key=key,name=campId~="" and campId or marker.Name,
                            world=worldId,gained=0,seconds=0,visits=0}
                        session.spots[key]=slot
                    end
                    slot.count=count
                    slot.perKill=perKill
                    slot.target=nearest
                    slot.distance=nearDist
                    slot.lastSeen=os.clock()
                    slot.liveRate=(slot.seconds or 0)>15 and slot.gained/slot.seconds*60 or nil
                    local measured=slot.liveRate and (1+math.min(1.25,slot.liveRate/math.max(40,perKill*count*10))) or 1
                    slot.score=(count>0 and perKill>0) and (count*perKill*measured)/(1+nearDist/380) or 0
                    if nearest and perKill>0 then table.insert(all,slot) end
                end
            end
        end
        table.sort(all,function(a,b)
            if a.score==b.score then return a.distance<b.distance end
            return a.score>b.score
        end)
        session.top={}
        for i=1,math.min(8,#all) do session.top[i]=all[i] end
        state.infinityScannedCamps=markerCount
        return session.top
    end
    function state.infinityPickGemTarget(originPos,world,candidates,hasFilter)
        if not state.infinityFarmEnabled or state.infinityPhase~="GEMAS" then return nil,nil end
        local top=mapCamps(originPos,world,candidates,hasFilter,false)
        local chosen=top[1]
        if chosen and chosen.target and chosen.target.Parent then
            if session.activeCamp~=chosen.key then
                session.activeCamp=chosen.key
                state.infinityCurrentCampKey=chosen.key
                chosen.visits=(chosen.visits or 0)+1
            end
            return chosen.target,chosen.distance
        end
        session.activeCamp=nil
        state.infinityCurrentCampKey=nil
        -- Unmarked ant packs: only choose ordinary enemies on the intended map.
        if resolveWorldName("Current")==state.infinityResolveGemWorld() then
            local nearest,dist=nil,math.huge
            for _,enemy in ipairs(candidates) do
                if gemEligible(enemy) and isModelInWorld(enemy,world) then
                    local root=enemy:FindFirstChild("HumanoidRootPart") or enemy.PrimaryPart
                    local d=root and (root.Position-originPos).Magnitude or math.huge
                    if d<dist then nearest,dist=enemy,d end
                end
            end
            if nearest then return nearest,dist end
        end
        return nil,nil
    end
    function state.infinityExportProfile()
        return saveProfile()
    end
    function state.infinityMapNow()
        local _,_,hrp=getCharacterParts()
        if not hrp then return false end
        local current=resolveWorldName("Current")
        mapCamps(hrp.Position,current,state._fn_collectEnemyModels(),false,true)
        return true
    end
    function state.infinityGetStatus()
        local secs=math.max(1,os.clock()-(tonumber(state.infinitySessionStart) or os.clock()))
        local amount=tonumber(state.infinitySessionGems) or 0
        local rate=math.floor(amount*3600/secs)
        local respawn=tonumber(state.spiritUserRespawnAt)
        local bossLabel=respawn and respawn>os.time()
            and (tostring(math.max(0,respawn-os.time())).."s") or "verificando"
        local eta=state.getGiftEta and state.getGiftEta() or 0
        local eventEta=string.format("%02d:%02d",math.floor(eta/60),math.floor(eta%60))
        local status=string.format("FASE: %s\n%s\n\nGemas da sessao: %s | Gemas/h: %s\nSpirit User: %s | Derrotados: %s\nProximos presentes: %s",
            tostring(state.infinityPhase),tostring(state.infinityStatus),
            tostring(amount),tostring(rate),bossLabel,
            tostring(state.infinitySpiritKills or 0),eventEta)
        local rows={}
        for i,slot in ipairs(session.top) do
            if i>5 then break end
            local rateText=slot.liveRate and (string.format("%.0f gem/min",slot.liveRate)) or "medindo"
            table.insert(rows,string.format("#%d %s / %s | %d mobs | %s",
                i,tostring(slot.world),tostring(slot.name),tonumber(slot.count) or 0,rateText))
        end
        return status,#rows>0 and table.concat(rows,"\n") or
            "Sem acampamentos ativos mapeados neste mundo.\nUse MAPEAR SPOTS apos carregar o mapa."
    end
    local function applyMode()
        -- Migrate the Beta21 default Curse City to Ant Invasion.
        if state.infinityGemWorld=="city" then state.infinityGemWorld="Ant Invasion" end
        state.autoFarm=true
        state.autoRaid=false
        state.autoStage=false
        state.autoTower=false
        state.autoBoss=false
        state.fullAutoQuest=false
        state.autoChristmasGifts=true
        state.prioritizeOverworldBoss=true
        state.prioritizeGemCamps=true
        state.autoWorldTravel=true
        state.hopForMiniBoss=false
        state.autoOpenChests=false -- Spirit chest belongs to its own Drop collector.
        state.moveMode=state.infinityInstantTP~=false and "Instant" or "Tween"
        state.farmWorld=state.infinityCombatWorld or "Current"
        state.spiritUserDropTeam=true
    end
    function state.infinityToggle(enable)
        if enable==state.infinityFarmEnabled then return true end
        if enable then
            if (workspace:GetAttribute("GamemodeId") or "overworld")~="overworld" then
                state.infinityStatus="Inicie no mundo aberto, fora da Raid"
                return false
            end
            local combat,drop=dualSelectIds("combat"),dualSelectIds("drop")
            if not combat or #combat==0 or not drop or #drop==0 or dualSame(combat,drop) then
                state.infinityStatus="Configure equipes de Combate e Drop diferentes na aba Equipes"
                return false
            end
            state.infinityPrevious={}
            for _,key in ipairs(FLAGS) do state.infinityPrevious[key]=state[key] end
            state.infinityFarmEnabled=true
            state.infinitySessionStart=os.clock()
            state.infinitySessionGems=0
            state.infinitySpiritKills=0
            session.previousGem=nil
            session.previousSampleAt=nil
            state.infinityPhase="GEMAS"
            state.infinityStatus="Iniciado. Monitorando eventos e acampamentos."
            applyMode()
            saveConfig()
            return true
        end
        if state.giftBusy or state.giftEventPending or state.giftRestorePending
            or state.spiritDropBusy or state.spiritDropRestorePending
            or state.infinitySpiritChestHold then
            state.infinityStopRequested=true
            state.infinityStatus="Desligamento aguardando concluir coleta/restauracao"
            return false
        end
        state.infinityStopRequested=false
        state.infinityFarmEnabled=false
        state.infinityPhase="INATIVO"
        state.infinityStatus="Desligado pelo usuario"
        local previous=state.infinityPrevious
        if type(previous)=="table" then
            for _,key in ipairs(FLAGS) do
                if previous[key]~=nil then state[key]=previous[key] end
            end
        else
            state.autoFarm=false
            state.autoChristmasGifts=false
        end
        state.infinityPrevious=nil
        session.activeCamp=nil
        cancelActiveTween()
        saveConfig()
        return true
    end
    function state.infinityStep(statusLabel)
        if not state.infinityFarmEnabled or not state.running then return end
        if state.infinityStopRequested and not
            (state.giftBusy or state.giftEventPending or state.giftRestorePending
             or state.spiritDropBusy or state.spiritDropRestorePending
             or state.infinitySpiritChestHold) then
            state.infinityStopRequested=false
            state.infinityToggle(false)
            return
        end
        applyMode()
        if (tonumber(state.infinitySessionStart) or 0)<=0 then
            state.infinitySessionStart=os.clock()
            state.infinityPhase="GEMAS"
            state.infinityStatus="Sessao retomada; monitorando mundos e eventos"
        end
        if (workspace:GetAttribute("GamemodeId") or "overworld")~="overworld" then
            state.infinityPhase="AGUARDANDO"
            state.infinityStatus="Fora do mundo aberto; nenhuma viagem automatica"
            return
        end
        sampleGems()
        if state.spiritDropBusy or state.spiritDropRestorePending then
            state.infinityPhase="COLETA SPIRIT"
            state.infinityStatus="Aguardando baú e restauracao do time"
            return
        end
        if state.autoChristmasGifts and state.giftDetectDue then state.giftDetectDue() end
        if type(state.giftCombatSnapshot)=="table" and #state.giftCombatSnapshot>0
            and tostring(state.giftLastResult):lower():find("combate nao restaurado",1,true) then
            state.giftRestorePending=true
        end
        if state.giftEventPending or state.giftBusy or state.giftRestorePending then
            if state.infinityPhase~="PRESENTES" then
                cancelActiveTween()
                retreatUnits() -- stop old combat when a gift window preempts gems/Spirit
                state.currentTarget=nil
                state.clickedTarget=nil
                session.activeCamp=nil
            end
            state.infinityPhase="PRESENTES"
            state.infinityStatus="Prioridade absoluta aos presentes; aguardando coleta"
            return
        end
        -- After death, never change worlds to farm gems until the Spirit
        -- chest has been requested with Drop and Combat has been restored.
        local hold=state.infinitySpiritChestHold
        if hold then
            -- A server replication delay can exceed our initial 3s check.
            -- Accept a late removal/claim-eligibility update without ever
            -- reopening an already collected chest or farming prematurely.
            if not hold.claimRequested and hold.openRequestAt and hold.openRequestChest then
                local chest=hold.openRequestChest
                local eligible=isChestEligible(chest,state.openKeyChests)
                if not eligible then
                    hold.claimRequested=true
                    hold.status="BAU CONFIRMADO ATRASADO; RESTAURANDO COMBATE"
                end
            end
            local combat=dualSelectIds("combat")
            local restored=not state.spiritDropBusy and not state.spiritDropRestorePending
                and combat and dualSame(dualCurrent(),combat)
            if hold.claimRequested and restored then
                state.infinitySpiritClaimedAt=os.clock()
                state.infinityLastChestScan=os.clock()
                state.infinityPendingSpiritChest=nil
                state.infinitySpiritChestHold=nil
                state.infinitySpiritCollectWorkerActive=false
                teamLog("Spirit: bau solicitado com Drop, Combate restaurado; liberando Ant Invasion")
            else
                state.infinityPhase="COLETA SPIRIT"
                local elapsed=math.floor(os.clock()-(hold.startedAt or os.clock()))
                state.infinityStatus=tostring(hold.status or "AGUARDANDO BAU")..
                    " | "..tostring(elapsed).."s | Curse City bloqueada para coleta"
                state.currentTarget=nil
                state.clickedTarget=nil
                cancelActiveTween()
                local home=hold.world or "city"
                if not state.spiritDropBusy and not state.spiritDropRestorePending
                    and resolveWorldName("Current")~=home then
                    -- Only an actual gift event can preempt this location lock.
                    state.infinityStatus="Retornando a "..tostring(home).." para finalizar o bau"
                    ensureWorldTravel(home,statusLabel)
                    return
                end
                if not hold.claimRequested and not state.infinitySpiritCollectWorkerActive
                    and not state.spiritDropBusy and not state.spiritDropRestorePending
                    and os.clock()>=(hold.retryAt or 0) then
                    state.infinitySpiritCollectWorkerActive=true
                    hold.status="VERIFICANDO BAU"
                    local activeHold=hold
                    task.spawn(function()
                        local ok,completed=xpcall(function()
                            return state.spiritUserClaimChestWithDrop(
                                activeHold.world,activeHold.position,nil)
                        end,debug.traceback)
                        if state.infinitySpiritChestHold==activeHold then
                            activeHold.attempts=(activeHold.attempts or 0)+1
                            activeHold.retryAt=os.clock()+4
                            if ok and completed then activeHold.claimRequested=true end
                            if not activeHold.claimRequested then
                                activeHold.status="BAU PENDENTE; AGUARDANDO NOVO SPAWN"
                            elseif not completed then
                                activeHold.status="BAU SOLICITADO; RESTAURANDO COMBATE"
                            end
                        end
                        state.infinitySpiritCollectWorkerActive=false
                        if not ok then teamLog("Spirit: erro no coletor: "..tostring(completed)) end
                    end)
                end
                return
            end
        end
        -- Recover an orphan chest from an older session if the death watcher
        -- did not run. Ignore recently claimed chests to prevent double swap.
        local pending=state.infinityPendingSpiritChest
        if pending and os.clock()>=pending.expires then
            teamLog("Spirit: baú expirou antes de confirmar coleta")
            state.infinityPendingSpiritChest=nil
            pending=nil
        end
        if not pending and
            (os.clock()-(state.infinitySpiritClaimedAt or -1000))>320
            and (os.clock()-(state.infinityLastChestScan or -100))>12 then
            state.infinityLastChestScan=os.clock()
            for _,marker in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
                if marker.Parent and marker:GetAttribute("CampId")=="spirit_user"
                    and marker:GetAttribute("CampStanding")~=true then
                    local pos=findInstancePosition(marker)
                    if pos then
                        for _,chest in ipairs(CollectionService:GetTagged("Chest")) do
                            if chest.Parent then
                                local eligible=isChestEligible(chest,state.openKeyChests)
                                local chestPos=eligible and findInstancePosition(chest)
                                if chestPos and (chestPos-pos).Magnitude<=100 then
                                    pending={world=worldOf(marker),position=pos,expires=os.clock()+105}
                                    state.infinityPendingSpiritChest=pending
                                    teamLog("Spirit: baú não coletado detectado; recuperação agendada")
                                    break
                                end
                            end
                        end
                    end
                end
                if pending then break end
            end
        end
        if pending then
            state.infinityPhase="COLETA SPIRIT"
            state.infinityStatus="Tentando coletar baú pendente usando time de Drop"
            if os.clock()>=(tonumber(state.infinitySpiritChestRetryAt) or 0)
                and not state.spiritDropBusy then
                state.infinitySpiritChestRetryAt=os.clock()+24
                task.spawn(function()
                    local success=state.spiritUserClaimChestWithDrop(pending.world,pending.position,nil)
                    if success then state.infinityPendingSpiritChest=nil end
                end)
            end
            return
        end
        state.updateSpiritUserRespawnFromMarkers()
        local bossWorld=state._fn_getLiveBossCampWorld()
        local currentWorld=resolveWorldName("Current")
        local antWorld=state.infinityResolveGemWorld()
        local now=os.time()
        local respawn=tonumber(state.spiritUserRespawnAt)
        local due=(respawn and now>=respawn)
            or (not respawn and now>=(state.infinityNextSpiritProbeAt or 0))
        local targetWorld=bossWorld or (due and "city") or antWorld
        if targetWorld=="city" and not bossWorld and currentWorld=="city" then
            if (state.infinitySpiritProbeStartedAt or 0)==0 then
                state.infinitySpiritProbeStartedAt=os.clock()
            end
            if os.clock()-state.infinitySpiritProbeStartedAt>=10 then
                state.infinityNextSpiritProbeAt=now+60
                state.infinitySpiritProbeStartedAt=0
                if not respawn or now>=respawn then state.spiritUserRespawnAt=now+60 end
                targetWorld=antWorld
            end
        elseif currentWorld~="city" then
            state.infinitySpiritProbeStartedAt=0
        end
        if targetWorld==nil then
            state.farmWorld="Current"
            state.infinityCombatWorld=nil
            state.currentTarget=nil
            state.clickedTarget=nil
            state.infinityPhase="MAPA"
            state.infinityStatus="Ant Invasion nao identificado: escolha o mundo no menu"
            return
        end
        if targetWorld~="All" and targetWorld~="Current" and currentWorld~=targetWorld then
            state.infinityCombatWorld=targetWorld
            state.farmWorld=targetWorld
            state.currentTarget=nil
            state.clickedTarget=nil
            cancelActiveTween()
            state.infinityPhase="VIAGEM"
            state.infinityStatus="Indo de "..tostring(currentWorld).." para "..tostring(targetWorld)
            ensureWorldTravel(targetWorld,statusLabel)
            return
        end
        state.infinityCombatWorld=currentWorld
        state.farmWorld=currentWorld
        if bossWorld then
            state.infinityPhase="SPIRIT USER"
            state.infinityStatus="Boss detectado em "..tostring(bossWorld).."; usando Combate"
            session.activeCamp=nil
        else
            state.infinityPhase="GEMAS"
            state.infinityStatus="Farmando gemas no Ant Invasion"
        end
        local ready,why=combatReady()
        if not ready then
            state.infinityPhase="RESTAURANDO"
            state.infinityStatus=tostring(why)
        end
    end
end

function state._fn_leftClickEnemy(targetHRP)
	local cam = workspace.CurrentCamera
	if not cam or not targetHRP then return end
	local sp, onScr = cam:WorldToViewportPoint(targetHRP.Position)
	if not onScr or sp.Z <= 0 then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, targetHRP.Position) task.wait(0.03) sp = cam:WorldToViewportPoint(targetHRP.Position) end
	local x, y = math.floor(sp.X), math.floor(sp.Y)
	pcall(function()
		VirtualInputManager:SendMouseMoveEvent(x, y, game) task.wait(0.03)
		VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1) task.wait(0.05)
		VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
	end)
end

function state._fn_engageEnemyModel(model, targetHRP)
    -- Final safety gate: don't send EngagePack or click a zero-gem enemy,
    -- even when old cached targets or a separate fallback path select it.
    if state.infinityFarmEnabled and state.infinityPhase=="GEMAS"
        and state.infinityIsGemTargetEligible
        and not state.infinityIsGemTargetEligible(model) then return end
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
                    if (not alreadyFocused) or (os.clock() - (state.lastEngagePackAt or 0)) >= 1.5 then
                        state.lastEngagePackAt = os.clock()
                        local ok=pcall(function() ep:FireServer(srv) end)
                        engagedByEcs=ok
                    else
                        engagedByEcs=true
                    end
				end
			end
		end
	end
	if (not engagedByEcs) and state.autoClick and targetHRP then state._fn_leftClickEnemy(targetHRP) end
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

function state._fn_useChampionAbilities()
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

function state._fn_scanQuestNPCs(mapFilter)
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

function state._fn_scanQuestlineChoices()
	local out = {}
	for _, e in ipairs(state._fn_scanQuestNPCs(resolveWorldName(state.questMap))) do table.insert(out, { label = string.format("%s [%s]", e.displayName, e.mapName), value = e.key }) end
	return out
end

function state._fn_advanceQuestDialogueUI()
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

function state._fn_findBestPromptInWorld(keywords, actionHint)
	local wn = LocalPlayer:GetAttribute("OverworldWorldId") or "All"
	local root = (workspace:FindFirstChild("Maps") and workspace.Maps:FindFirstChild(wn)) or workspace
	local bestP, bestS = nil, -1
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Enabled then
			local act, obj = (d.ActionText or ""):lower(), (d.ObjectText or ""):lower()
			local pn = (d.Parent and d.Parent.Name:lower() or "") .. " " .. ((d.Parent and d.Parent.Parent and d.Parent.Parent.Name:lower()) or "")
			local sc = state._fn_getMatchScore(act .. " " .. obj .. " " .. pn, keywords) + ((actionHint and act:find(actionHint, 1, true)) and 3 or 0)
			if sc > bestS then bestS = sc bestP = d end
		end
	end
	return bestP, bestS
end

function state._fn_runAutoGetQuests(statusLabel)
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
		local npcs, hasF, targets = state._fn_scanQuestNPCs(wm), next(state.selectedQuestlines) ~= nil, {}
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
						triggerPrompt(entry.prompt) task.wait(0.35) state._fn_advanceQuestDialogueUI()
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
function state._fn_executeFullQuestObjective(obj, statusLabel)
	local _, _, hrp = getCharacterParts()
	if not hrp then return false end
	local net = ReplicatedStorage:FindFirstChild("Network")
	if obj.kind == "turn_in" then
		statusLabel.Text = "  Quest [Turn In]: " .. (obj.heading ~= "" and obj.heading or obj.text)
		local clR = net and net:FindFirstChild("ClaimQuest")
		if obj.questId and clR then pcall(function() clR:InvokeServer(obj.questId) end) end
		if obj.actionBtn then clickGuiButton(obj.actionBtn) task.wait(0.4) end
		local bestN, bestS = nil, 0
		for _, e in ipairs(state._fn_scanQuestNPCs(LocalPlayer:GetAttribute("OverworldWorldId") or "All")) do
			local sc = state._fn_getMatchScore(e.displayName .. " " .. e.npcName, obj.headingKeywords) + state._fn_getMatchScore(e.displayName .. " " .. e.npcName, obj.keywords)
			if sc > bestS then bestS = sc bestN = e end
		end
		if bestN then
			local p = bestN.model:GetPivot().Position
			moveToCFrame(hrp, CFrame.lookAt(p + Vector3.new(0,0,5), p), true) task.wait(0.15)
			triggerPrompt(bestN.prompt) task.wait(0.35) state._fn_advanceQuestDialogueUI()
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
			for _, c in ipairs(state._fn_getFruitChoices()) do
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
		local pr, sc = state._fn_findBestPromptInWorld(obj.keywords, "repair")
		if pr and sc > 0 then
			local pos = getPromptPosition(pr)
			if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,5), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.5) return true end
		end
	elseif obj.kind == "meet_npc" then
		local bestN, bestS = nil, 0
		for _, e in ipairs(state._fn_scanQuestNPCs(LocalPlayer:GetAttribute("OverworldWorldId") or "All")) do
			local sc = state._fn_getMatchScore(e.displayName .. " " .. e.npcName, obj.keywords)
			if sc > bestS then bestS = sc bestN = e end
		end
		if bestN then
			local p = bestN.model:GetPivot().Position
			moveToCFrame(hrp, CFrame.lookAt(p + Vector3.new(0,0,5), p), true) task.wait(0.15)
			triggerPrompt(bestN.prompt)
			local mr = net and net:FindFirstChild("MeetNpc")
			if mr then pcall(function() mr:FireServer(bestN.model:GetAttribute("NpcId") or bestN.npcName) end) end
			task.wait(0.35) state._fn_advanceQuestDialogueUI()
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
			local isWanted = (next(wantedSet) ~= nil and wantedSet[qid]) or (state._fn_getMatchScore(qid, obj.keywords) > 0)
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
					local nearE = state._fn_getBestTarget(pos, nil, true)
					if nearE then
						local tH = nearE:FindFirstChild("HumanoidRootPart") or nearE.PrimaryPart
						if tH and (tH.Position - pos).Magnitude <= 65 then
							state._fn_engageEnemyModel(nearE, tH)
							if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() state._fn_useChampionAbilities() end
							task.wait(0.25)
					if state.restoreIdentity then state.restoreIdentity() end
							return true
						end
					end
				end
			end
		end
		local pr, sc = state._fn_findBestPromptInWorld(obj.keywords, nil)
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
		local nearE, _, _, campF = state._fn_getBestTarget(hrp.Position, flagKws, false)
		if nearE then return false end
		if campF then
			moveToCFrame(hrp, CFrame.new(campF.position + Vector3.new(0, 0, 5)), true)
			task.wait(0.2)
		end
		local pr, sc = state._fn_findBestPromptInWorld(flagKws, nil)
		if pr and sc > 0 then
			local pos = getPromptPosition(pr)
			if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.4) return true end
		end
	elseif obj.kind == "boss" then
		local tw = obj.worldId or LocalPlayer:GetAttribute("OverworldWorldId") or "alien"
		if state.autoNpcTravel then ensureWorldTravel(tw, statusLabel) end
		if state._fn_getBestTarget(hrp.Position, obj.keywords, false) then return false end
		local gate = workspace:FindFirstChild("Maps") and workspace.Maps:FindFirstChild(tw) and workspace.Maps[tw]:FindFirstChild("BossGate")
		if gate and net then
			local repR, cb = net:FindFirstChild("RepairObject"), net:FindFirstChild("ChallengeBoss")
			if repR then pcall(function() repR:InvokeServer(gate:GetAttribute("RepairId") or (tw .. "_boss_portal")) end) end
			if cb then
				local okB, resB = pcall(function() return cb:InvokeServer(tw) end)
				if okB and resB then task.wait(1.2) return true end
			end
		end
		local pr, sc = state._fn_findBestPromptInWorld(obj.keywords, "boss")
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

function state._fn_runOverworldBossCycle(statusLabel)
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
				local bossM = state._fn_getBestTarget(pos, state._fn_extractKeywords(cp.ActionText or "boss"), false)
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
								if dist <= state.engageRange or state.moveMode == "Instant" then cancelActiveTween() state._fn_engageEnemyModel(bossM, bH) clicked = true end
							else
								statusLabel.Text = "  Boss: Fighting " .. bossM.Name
								state._fn_engageEnemyModel(bossM, bH)
								if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() state._fn_useChampionAbilities() end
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
	local out = { { label = "Today's Offered (Auto)", value = "offered" } }
	if RaidRunConfig and RaidRunConfig.getBaseIds then
		local ok, ids = pcall(RaidRunConfig.getBaseIds)
		if ok and type(ids) == "table" then
			for _, id in ipairs(ids) do local b = RaidRunConfig.getBase and RaidRunConfig.getBase(id) table.insert(out, { label = (b and b.displayName) or id, value = id }) end
		end
	end
	if #out <= 1 then
		for _, fb in ipairs(CHOICES.FALLBACK_RAIDS) do table.insert(out, fb) end
	end
	return out
end

local function getRaidTierChoices()
    local out = { { label = "Introducao (Nivel 0)", value = 0 } }
    -- No static 15-tier cap. Game server validates allowed tiers.
    local maxTier = 100
    if RaidRunConfig then
        for _, key in ipairs({"maxTier", "maxRaidTier", "MAX_TIER", "MaxTier"}) do
            local value = tonumber(RaidRunConfig[key])
            if value and value > 15 then maxTier = math.min(500, math.floor(value)) break end
        end
    end
    for i = 1, maxTier do
        table.insert(out, { label = "Nivel " .. i, value = i })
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
	for _, list in ipairs({ workspace:GetChildren(), workspace:FindFirstChild("Maps") and workspace.Maps:GetDescendants() or {} }) do
		for _, inst in ipairs(list) do
			local okE, alive = pcall(function() return inst:IsA("Model") and isEnemyAlive(inst) end)
			if okE and alive then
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
	end
	if bestM then return bestM, bestD end
	return budM, budD
end


-- beta12: isolated cave route scope to prevent Luau local-register overflow.
do
-- beta11: conditional cave entry. The cave is NOT active in every Raid.
-- Do not travel based solely on the saved coordinate. Require a real
-- targetable, non-sealed enemy at the cave OR a currently enabled chest prompt.
-- Instant entry is used only for this confirmed cave route because the
-- normal tween movement can be canceled repeatedly by the farm loop.
local b4nCaveRouteLastHop=-100
local b4nCaveRouteLastReason=""
local b4nCaveRouteHops=0
local b4nCaveRouteWindow=-100
-- Diagnostics only: do not change the cave-opening or combat conditions.
-- The event's door itself is not exposed here: absence of mobs/prompts
-- is logged as UNKNOWN, never as definite proof of a closed cave.
local b4nCaveLastSignal=""
local b4nCaveLastSignalLog=-100
local b4nCaveLastPassiveProbe=-100
local b4nCaveLastFightSkip=-100
local b4nCaveLastInsideLog=-100
local b4nCaveLastCooldownLog=-100
local function b4nCaveTrace(msg)
    if state._b4nMappedChestLog then
        state._b4nMappedChestLog("CAVERNA "..tostring(msg))
    end
end
local function b4nCaveLogSignal(signal,reason)
    local now=os.clock()
    if signal~=b4nCaveLastSignal or now-b4nCaveLastSignalLog>=35 then
        b4nCaveLastSignal=signal
        b4nCaveLastSignalLog=now
        b4nCaveTrace(signal.." | "..tostring(reason))
    end
end
local function b4nCaveTargetAvailable(anchor)
    local hostiles=scanEcsUnits() -- only targetable and not sealed
    local chosen,pos,closest=nil,nil,math.huge
    for mdl in pairs(hostiles) do
        if mdl and mdl.Parent and isEnemyAlive(mdl) then
            local root=mdl:FindFirstChild("HumanoidRootPart") or mdl.PrimaryPart
            if root then
                local dist=(root.Position-anchor).Magnitude
                if dist<78 and dist<closest then
                    chosen,pos,closest=mdl,root.Position,dist
                end
            end
        end
    end
    return chosen,pos
end
local function b4nCaveEnabledChest(anchor)
    for _,obj in ipairs(CollectionService:GetTagged("Chest")) do
        if obj and obj.Parent then
            local p=findInstancePosition(obj)
            if p and (p-anchor).Magnitude<48 then
                local prompt=obj:FindFirstChildWhichIsA("ProximityPrompt",true)
                if prompt and prompt.Enabled then
                    local eligible=isChestEligible(obj,state.openKeyChests)
                    if eligible then return p end
                end
            end
        end
    end
    return nil
end
local function b4nCaveRouteStep(hrp,normalTarget,statusLabel,engageFn)
    if not hrp or not state.autoRaid or not state.raidAutoEngage
        or workspace:GetAttribute("GamemodeId")~="raid"
        or b4nRaidFinishedConfirmed() then return false end
    local cave=state._b4nMappedChestAnchors and state._b4nMappedChestAnchors["Caverna"]
    if not cave then return false end
    local now=os.clock()
    local distance=(hrp.Position-cave).Magnitude
    if distance<=62 then
        if now-b4nCaveLastInsideLog>=35 then
            b4nCaveLastInsideLog=now
            b4nCaveTrace("REGIAO_INTERNA | personagem a "..string.format("%.1f",distance).." studs da ancora")
        end
        return false
    end
    -- Preserve combat priority. While fighting outside, check cave signals
    -- just once per 6s for diagnostics, without moving or stealing focus.
    local ordinary=normalTarget and (normalTarget:FindFirstChild("HumanoidRootPart") or normalTarget.PrimaryPart)
    if ordinary and (ordinary.Position-hrp.Position).Magnitude<=85
        and (ordinary.Position-cave).Magnitude>80 then
        if now-b4nCaveLastPassiveProbe>=6 then
            b4nCaveLastPassiveProbe=now
            local mob=b4nCaveTargetAvailable(cave)
            local chest=not mob and b4nCaveEnabledChest(cave) or nil
            if mob or chest then
                b4nCaveLogSignal("ABERTA_INDICIOS",mob and ("inimigo atacavel "..tostring(mob.Name)) or "bau habilitado")
            else
                b4nCaveLogSignal("FECHADA_OU_INDETERMINADA","sem inimigos atacaveis / bau habilitado")
            end
        end
        if now-b4nCaveLastFightSkip>=35 then
            b4nCaveLastFightSkip=now
            b4nCaveTrace("ENTRADA_ADIADA | combate prioritario fora da caverna")
        end
        return false
    end
    local caveMob,mobPosition=b4nCaveTargetAvailable(cave)
    local chestPosition
    if not caveMob then chestPosition=b4nCaveEnabledChest(cave) end
    if caveMob or chestPosition then
        b4nCaveLogSignal("ABERTA_INDICIOS",caveMob and ("inimigo atacavel "..tostring(caveMob.Name)) or "bau habilitado")
    else
        b4nCaveLogSignal("FECHADA_OU_INDETERMINADA","sem inimigos atacaveis / bau habilitado")
        return false
    end
    if now-b4nCaveRouteWindow>22 then
        b4nCaveRouteWindow=now
        b4nCaveRouteHops=0
    end
    -- Max 2 entry attempts per 22s, with a cooldown. Never loop teleports.
    if b4nCaveRouteHops>=2 or now-b4nCaveRouteLastHop<4.5 then
        if now-b4nCaveLastCooldownLog>=25 then
            b4nCaveLastCooldownLog=now
            b4nCaveTrace("ENTRADA_ADIADA | protecao anti-loop, tentativas="..tostring(b4nCaveRouteHops))
        end
        return false
    end
    local destination=mobPosition or chestPosition
    local reason=caveMob and ("targetable mob "..tostring(caveMob.Name)) or "enabled chest"
    b4nCaveRouteLastReason=reason
    b4nCaveRouteLastHop=now
    b4nCaveRouteHops+=1
    cancelActiveTween()
    local goal=CFrame.lookAt(destination+Vector3.new(0,2,5),destination)
    local ok,err=pcall(function() hrp.CFrame=goal end)
    b4nCaveTrace("TELEPORTE_SOLICITADO | motivo="..reason..
        " | tentativa="..b4nCaveRouteHops.." | executado_sem_erro="..tostring(ok)..
        " | "..tostring(err or ""))
    if ok then
        -- Delayed position verification, not a claim of server acceptance.
        local expected=destination
        task.delay(0.45,function()
            if not state.running then return end
            local _,_,currentHrp=getCharacterParts()
            if not currentHrp then return end
            local delta=(currentHrp.Position-expected).Magnitude
            if delta<=22 then
                b4nCaveTrace("ENTRADA_OBSERVADA | personagem a "..string.format("%.1f",delta).." studs do alvo")
            else
                b4nCaveTrace("ENTRADA_NAO_CONFIRMADA | distancia do alvo="..string.format("%.1f",delta).." studs")
            end
        end)
    end
    if statusLabel then
        pcall(function()
            statusLabel.Text="  [Natal] Caverna ativa: entrando ("..reason..")"
        end)
    end
    if not ok then return false end
    if caveMob and type(engageFn)=="function" then
        -- Attack the confirmed cave mob after arriving.
        engageFn(caveMob,statusLabel,"[Raid]")
    end
    return true
end
state._b4nCaveRouteStep=b4nCaveRouteStep
end

local function engageWaveEnemy(target, statusLabel, prefix)
	local _, _, hrp = getCharacterParts()
	if not hrp or not target then return end
	local tH = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
	if not tH then return end
	local goalCF = CFrame.lookAt((tH.CFrame * CFrame.new(0, state.offsetY, state.offsetZ)).Position, tH.Position)
	local dist = (hrp.Position - tH.Position).Magnitude
    if prefix=="[Raid]" and state._b4nHolidayObserveTarget then
        state._b4nHolidayObserveTarget(target)
    end
	if dist > state.engageRange then
		moveToCFrame(hrp, goalCF, false)
	end
	if dist <= state.engageRange or state.moveMode == "Instant" then
		cancelActiveTween()
		state._fn_engageEnemyModel(target, tH)
		if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() state._fn_useChampionAbilities() end
	else
		state._fn_engageEnemyModel(target, tH)
	end

    if prefix=="[Raid]" then
        local hum=target:FindFirstChildOfClass("Humanoid")
        local hp=hum and hum.Health
        if hp then
            if state.raidWatchTarget~=target or hp < (state.raidWatchHp or math.huge) - .1 then
                state.raidWatchTarget=target
                state.raidWatchHp=hp
                state.raidWatchAt=os.clock()
            elseif os.clock()-(state.raidWatchAt or 0)>3.2 then
                state.raidWatchAt=os.clock()
                state.raidWatchHp=hp
                b4nHolidayLog("ATTACK STALLED mob="..tostring(target.Name).." HP="..tostring(math.floor(hp)).." retry=click")
                state._fn_leftClickEnemy(tH)
                -- EngagePack continues running in the normal combat function.
            end
        end
    end
	if statusLabel then pcall(function() statusLabel.Text = string.format("  %s %s (%.1f)", prefix, tostring(target and target.Name or "?"), dist or 0) end) end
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
	local net = ReplicatedStorage:FindFirstChild("Network")
	local uidStr = tostring(LocalPlayer.UserId)
	local alreadyVoted = (state.lastIntermissionVoted == voteKey) or (type(data.votes) == "table" and data.votes[uidStr] ~= nil) or (data.chosen ~= nil)
	local alreadyReady = (type(data.ready) == "table" and data.ready[uidStr] == true)
	local cards = data.cards or data.options or data.choices or {}
	-- B4N Boon Lab (experimental): never assumes an unoffered boon is accepted.
	-- We observe the ordinary vote state and fall back to a valid offered boon.
	local probe = state.boonLabProbe
	if type(probe) == "table" and probe.voteKey == voteKey then
		local observedVote = type(data.votes) == "table" and data.votes[uidStr] or nil
		if observedVote ~= nil or data.chosen ~= nil then
                local observed = observedVote or data.chosen
                local observedId = type(observed)=="table" and (observed.id or observed.boonId or observed.cardId) or observed
                if observedVote == nil then
                    state.boonLabStatus = "Carta definida na Raid: "..tostring(observedId).." (nao confirma voto individual)"
                elseif tostring(observedId)==tostring(probe.requestedId) then
                    state.boonLabStatus = "Voto registrado: "..tostring(observedId).." (efeito ainda precisa ser conferido)"
                else
                    state.boonLabStatus = "Voto diferente registrado: "..tostring(observedId).." | pedido: "..tostring(probe.requestedId)
                end
			state.boonLabProbe = nil
		elseif os.clock() - probe.sentAt >= 3.5 then
			if probe.fallbackId and net and net:FindFirstChild("Raid_VoteCard") then
				pcall(function() net.Raid_VoteCard:FireServer(probe.fallbackId) end)
                state.boonLabStatus = "Carta fora das opcoes nao confirmada; tentativa de fallback: " .. tostring(probe.fallbackId)
			else
				state.boonLabStatus = "Sem confirmacao, sem carta oferecida para fallback"
			end
			state.boonLabProbe = nil
		end
	end
	if not alreadyVoted and state.autoVoteBoons and #cards > 0 then
		local bestCid, bestRk, rankMap = nil, math.huge, {}
		for i, id in ipairs(state.boonPriority) do rankMap[id] = i end
		local offeredIds = {}
		for _, c in ipairs(cards) do
			local cid = type(c) == "table" and (c.id or c.boonId or c.cardId) or c
			if cid then
				offeredIds[tostring(cid)] = true
				local rk = rankMap[cid] or 999
				if rk < bestRk then bestRk = rk bestCid = cid end
			end
		end
		local regularId = bestCid
		local wantedId = tostring(state.boonLabTargetId or "")
		local probeUnlisted = false
		if wantedId ~= "" then
			if offeredIds[wantedId] then
				bestCid = wantedId
			elseif state.boonLabForceUnlisted then
				bestCid = wantedId
				probeUnlisted = true
			end
		end
        if wantedId ~= "" then
            local offeredList={}
            for cid in pairs(offeredIds) do table.insert(offeredList,cid) end
            table.sort(offeredList)
            print("[B4N BoonLab] desejada="..wantedId.." | oferecidas="..table.concat(offeredList,",").." | tentativa="..tostring(bestCid).." | fora_das_opcoes="..tostring(probeUnlisted))
        end
        if bestCid and net and net:FindFirstChild("Raid_VoteCard") then
            local sentOk = pcall(function() net.Raid_VoteCard:FireServer(bestCid) end)
			if sentOk then
				state.lastIntermissionVoted = voteKey
				if probeUnlisted then
					state.boonLabProbe = {voteKey=voteKey, sentAt=os.clock(), requestedId=bestCid, fallbackId=regularId}
                    state.boonLabStatus = "Tentativa fora das 3 opcoes: " .. tostring(bestCid) .. "; esperando retorno"
				else
                    state.boonLabStatus = "Voto solicitado: " .. tostring(bestCid) .. (wantedId ~= "" and bestCid ~= wantedId and " (desejada nao oferecida)" or " (oferecida)")
				end
				if statusLabel then pcall(function() statusLabel.Text = "  Boon Voted: " .. tostring(bestCid) end) end
			else
				state.boonLabStatus = "Falha ao enviar voto de carta"
			end
		end
	end
	-- Give an experimental vote time to be acknowledged or fall back before advancing.
	if state.boonLabProbe and state.boonLabProbe.voteKey == voteKey then return true end
	if not alreadyReady and state.autoReadyNextStage and net and net:FindFirstChild("Raid_ReadyNextStage") then
		task.wait(0.2)
		pcall(function() net.Raid_ReadyNextStage:FireServer() end)
		if statusLabel then pcall(function() statusLabel.Text = "  Raid: Ready Next Stage" end) end
	end
	return true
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
	if not visible then
        local gm=(workspace:GetAttribute("GamemodeId") or "")
        -- A brief results-UI refresh must not erase the countdown.
        if gm=="raid" and state.autoRaid
            and (state.raidStayInRaidOnCooldown~=false
                or (state.raidRetryAfterDefeat~=false
                    and (state.raidDefeatDetected==true
                        or state.raidRegroupOnly==true)))
            and (state.raidCooldownHoldPhase=="waiting"
                or state.raidCooldownHoldPhase=="unknown"
                or state.raidCooldownHoldPhase=="ready") then
            local fu=safeRequire(ReplicatedStorage:FindFirstChild("Packages")
                and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
            local confirmedRunning=false
            if fu and fu.peek and ClientMatchResultsService
                and ClientMatchResultsService.MatchOngoing then
                local okV,val=pcall(fu.peek,ClientMatchResultsService.MatchOngoing)
                confirmedRunning=okV and val==true
            end
            if not confirmedRunning
                and state.raidCooldownHoldPhase=="ready"
                and os.clock()-(state.raidCooldownHoldLastVisibleAt or os.clock())>7 then
                local _,_,hrp=getCharacterParts()
                if hrp then
                    local ok,target=pcall(findNearestInstanceEnemy,hrp.Position)
                    if ok and target and target.Parent then
                        confirmedRunning=true -- new wave despite stale Fusion
                        warn("[B4N Raid Cooldown] Nova wave detectada; encerrando espera")
                    end
                end
            end
            if not confirmedRunning then
                local now=os.clock()
                local elapsed=now-(state.raidCooldownHoldLastVisibleAt or now)
                -- If the result GUI vanishes without MatchOngoing=true,
                -- keep monitoring live allowance and probe Retry in-place
                -- after refill. Never strand the farm in an invisible wait.
                local allowance=state.getLiveRaidCooldownSecs
                    and state.getLiveRaidCooldownSecs(state.raidTier) or nil
                if type(allowance)=="number" and allowance>0 then
                    state.raidCooldownHoldUntil=now+math.ceil(allowance)
                    state.raidCooldownHoldPhase="waiting"
                end
                local deadline=state.raidCooldownHoldUntil
                local stillWaiting=type(deadline)=="number" and deadline>now
                if not stillWaiting and state.raidCooldownHoldPhase=="waiting" then
                    state.raidCooldownHoldPhase="ready"
                    state.raidCooldownHoldUntil=nil
                    state.raidCooldownEnd=0
                    state.raidCooldownUnixEnd=0
                    state.matchVoteCastAt=0
                    warn("[B4N Raid Cooldown] Contador venceu sem GUI; tentando repetir no local")
                end
                if not stillWaiting
                    and (state.raidCooldownHoldPhase=="ready"
                        or state.raidCooldownHoldPhase=="unknown")
                    and now-(state.matchVoteCastAt or 0)>=30 then
                    state.matchVoteCastAt=now
                    local net=ReplicatedStorage:FindFirstChild("Network")
                    local vote=net and net:FindFirstChild("MatchResults_SetVote")
                    if vote then
                        local ok=pcall(function()vote:FireServer("retry",true)end)
                        warn("[B4N Raid Cooldown] Resultado oculto: Retry enviado="..tostring(ok))
                    else
                        warn("[B4N Raid Cooldown] Resultado oculto: remote Retry indisponivel")
                    end
                end
                if now-(state.raidCooldownHoldInvisibleLastLogAt or 0)>30 then
                    state.raidCooldownHoldInvisibleLastLogAt=now
                    warn("[B4N Raid Cooldown] Resultado invisivel; aguardando no mapa "..tostring(math.floor(elapsed)).."s")
                end
                if statusLabel then pcall(function()
                    statusLabel.Text="  [Raid] Resultado oculto: aguardando/tentando Retry"
                end)end
                return true
            end
        end
        state.matchVoteCastAt=0
        state.matchResultSeenAt=0
        state.raidCooldownHoldMatchAt=nil
        state.raidCooldownHoldUntil=nil
        state.raidCooldownHoldPhase=nil
        state.raidCooldownHoldLastProbeAt=0
        state.raidDefeatDetected=false
        state.raidDefeatResultLogged=false
        state.raidRegroupOnly=false
        return false
    end
    state.raidCooldownHoldLastVisibleAt=os.clock()
	if ClientMatchResultsService and ClientMatchResultsService.MatchOngoing then
		local okO, ongoing = pcall(function()
			local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
			return Fu and Fu.peek and Fu.peek(ClientMatchResultsService.MatchOngoing)
		end)
		if okO and ongoing then
            state.matchResultSeenAt=0
            state.raidCooldownHoldMatchAt=nil
            state.raidCooldownHoldUntil=nil
            state.raidCooldownHoldPhase=nil
            state.raidDefeatDetected=false
            state.raidDefeatResultLogged=false
            state.raidRegroupOnly=false
            return false
        end
	end
	if (state.matchResultSeenAt or 0) == 0 then
        state.matchResultSeenAt = os.clock()
        if (workspace:GetAttribute("GamemodeId") or "")=="raid"
            and state.recordRaidDuration then state.recordRaidDuration() end
    end
	local waitSec = tonumber(postWaitSec) or 0
	if waitSec > 0 and (os.clock() - state.matchResultSeenAt) < waitSec then
		if statusLabel then
			pcall(function() statusLabel.Text = string.format("  Waiting %.1fs post-raid...", math.max(0, waitSec - (os.clock() - state.matchResultSeenAt))) end)
		end
		return true
	end
	if (workspace:GetAttribute("GamemodeId") or "") == "raid" and state.autoRaid then
		local mrGui = PlayerGui and PlayerGui:FindFirstChild("MatchResults")
		local cdSecs, onlyRegroup, defeatResult = nil, false, false
		if mrGui then
			local sawRetryOrNext = false
			for _, d in ipairs(mrGui:GetDescendants()) do
                -- Read result banners, not enemy counters ("Enemies defeated").
                -- This is advisory: even when a banner is unavailable, Retry
                -- remains the preferred vote for an Auto Raid result.
                if (d:IsA("TextLabel") or d:IsA("TextButton"))
                    and d.Visible and type(d.Text)=="string" then
                    local outcome=d.Text:lower():gsub("^%s+",""):gsub("%s+$","")
                    if outcome:match("^defeat[%s!%.]*$")
                        or outcome:match("^derrota[%s!%.]*$")
                        or outcome:match("^game over[%s!%.]*$")
                        or outcome:match("^you lost[%s!%.]*$")
                        or outcome:match("^failed[%s!%.]*$")
                        or outcome:match("^defeated[%s!%.]*$")
                        or outcome:match("^perdeu[%s!%.]*$")
                        or outcome:find("you have been defeated",1,true)
                        or outcome:find("raid failed",1,true) then
                        defeatResult=true
                    end
                end
                local panelName=d.Name:lower()
                if (panelName=="defeat" or panelName=="defeatbanner"
                    or panelName=="losebanner" or panelName=="failurebanner")
                    and d:IsA("GuiObject") and d.Visible then
                    defeatResult=true
                end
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
        if defeatResult and not state.raidDefeatResultLogged then
            state.raidDefeatResultLogged=true
            warn("[B4N Raid beta19] DERROTA_DETECTADA: votar Retry na mesma Raid")
        end
        state.raidDefeatDetected=defeatResult or state.raidDefeatDetected==true
        state.raidRegroupOnly=onlyRegroup or state.raidRegroupOnly==true
        local liveWait = state.getLiveRaidCooldownSecs
            and state.getLiveRaidCooldownSecs(state.raidTier) or nil
        local now=os.clock()
        -- A defeated run stays in-place even if the optional general
        -- cooldown policy was disabled, while defeat Retry is enabled.
        local shouldStay=state.raidStayInRaidOnCooldown~=false
            or (state.raidRetryAfterDefeat~=false
                and (state.raidDefeatDetected==true or onlyRegroup))
        local function traceStay(kind,seconds)
            local line=os.date("%H:%M:%S").." | "..tostring(kind)..
                " | secs="..tostring(seconds).." | raid="..tostring(state.raidBaseId)
            warn("[B4N Raid Cooldown] "..line)
            local history=state.raidCooldownHoldTrace
            if type(history)~="table" then
                history={}
                state.raidCooldownHoldTrace=history
            end
            table.insert(history,line)
            if #history>90 then table.remove(history,1) end
            if type(writefile)=="function" then
                pcall(writefile,"B4N_RaidCooldown_beta19.txt",table.concat(history,"\n"))
            end
        end
        if shouldStay then
            -- One time window per result screen. A stale, static GUI label
            -- must NEVER restart the same hourly timer after expiration.
            if state.raidCooldownHoldMatchAt~=state.matchResultSeenAt then
                state.raidCooldownHoldMatchAt=state.matchResultSeenAt
                state.raidCooldownHoldUntil=nil
                state.raidCooldownHoldPhase=nil
                state.raidCooldownHoldLastLogAt=0
                state.raidCooldownHoldLastProbeAt=0
            end
            local phase=state.raidCooldownHoldPhase
            local remaining=0
            local canUseUiCountdown=phase~="ready"
            if type(liveWait)=="number" and liveWait>0 then
                -- Live RaidAllowance updates are trusted; a new positive
                -- allowance wait may be the next legitimate refill cycle.
                remaining=math.ceil(liveWait)
                state.raidCooldownHoldUntil=now+remaining
                canUseUiCountdown=false
            elseif canUseUiCountdown and type(cdSecs)=="number" and cdSecs>0 then
                -- Only anchor the UI clock ONCE, even if text never updates.
                if not state.raidCooldownHoldUntil then
                    state.raidCooldownHoldUntil=now+cdSecs
                end
                remaining=math.max(0,math.ceil(state.raidCooldownHoldUntil-now))
            elseif state.raidCooldownHoldUntil then
                remaining=math.max(0,math.ceil(state.raidCooldownHoldUntil-now))
            end
            if remaining>0 then
                local first=phase~="waiting"
                state.raidCooldownHoldPhase="waiting"
                state.raidCooldownEnd=now+remaining
                state.raidCooldownUnixEnd=os.time()+remaining
                state.raidWaitWarped=false
                if first then
                    saveConfig()
                    traceStay("AGUARDANDO_DENTRO_DA_RAID",remaining)
                elseif now-(state.raidCooldownHoldLastLogAt or 0)>60 then
                    traceStay("AGUARDANDO_RECARGA",remaining)
                end
                if first or now-(state.raidCooldownHoldLastLogAt or 0)>60 then
                    state.raidCooldownHoldLastLogAt=now
                end
                if statusLabel then pcall(function()
                    statusLabel.Text=string.format(
                        "  [Raid] Aguardando %d:%02d dentro da Raid",
                        math.floor(remaining/60),remaining%60)
                end)end
                -- No LeaveRun, SetVote lobby, warp or teleport.
                return true
            end
            local unknownProbe=false
            if onlyRegroup and liveWait==nil and not cdSecs
                and phase~="waiting" and phase~="ready" then
                -- Some seasonal results only show "Regroup" and no timer.
                -- Retry periodically WITHOUT leaving; otherwise a missing
                -- allowance signal could strand the farm all night.
                if phase~="unknown" then
                    state.raidCooldownHoldPhase="unknown"
                    -- Try Retry immediately on this result; if the server
                    -- rejects it for missing chances, probe again in 35s.
                    state.raidCooldownHoldLastProbeAt=now-35
                    traceStay("SEM_TEMPO_DE_RECARGA_REPETIR_IMEDIATAMENTE",nil)
                end
                if now-(state.raidCooldownHoldLastProbeAt or 0)<35 then
                    if statusLabel then pcall(function()
                        statusLabel.Text="  [Raid] Aguardando chances; teste em breve"
                    end)end
                    return true
                end
                state.raidCooldownHoldLastProbeAt=now
                unknownProbe=true
                voteOverride="retry"
                onlyRegroup=false
                traceStay("TENTANDO_REPETIR_SEM_SINAL_DE_COOLDOWN",nil)
            end
            if state.raidCooldownHoldPhase=="waiting"
                or (state.raidCooldownHoldPhase=="unknown"
                    and not unknownProbe and liveWait==0) then
                traceStay("CHANCES_LIBERADAS_TENTAR_REPETIR",0)
                state.raidCooldownHoldPhase="ready"
                state.raidCooldownHoldUntil=nil
                state.raidCooldownEnd=0
                state.raidCooldownUnixEnd=0
                state.matchVoteCastAt=0
            end
            if state.raidCooldownHoldPhase=="ready" then
                -- Retry from the SAME result instance, never the lobby.
                voteOverride="retry"
                onlyRegroup=false
            end
        else
            -- Backwards-compatible legacy behavior only when user explicitly
            -- disables the new "stay inside" setting.
            if (not cdSecs or cdSecs<=0) and liveWait and liveWait>0 then
                cdSecs=liveWait
            end
            if cdSecs and cdSecs>0 then
                state.raidCooldownEnd=now+cdSecs
                state.raidCooldownUnixEnd=os.time()+cdSecs
                if not state.raidWaitFallbackFarm
                    and not (state.giftShouldLeaveRaid and state.giftShouldLeaveRaid()) then
                    saveConfig()
                    if statusLabel then
                        pcall(function()statusLabel.Text=string.format(
                            "  [Raid] Waiting %d:%02d (Stay)",
                            math.floor(cdSecs/60),cdSecs%60)end)
                    end
                    return true
                end
                state.raidWaitWarped=false
                state.pendingPostRunReturn=true
                if state.autoExecuteOnTeleport then queueTeleportReload() end
                saveConfig()
                if state.returnServerMode~="lobby" and state.autoReturnPostRun
                    and returnToCustomServer(statusLabel) then return true end
                if state.matchVoteCastAt and now-state.matchVoteCastAt<12 then return true end
                state.matchVoteCastAt=now
                local net=ReplicatedStorage:FindFirstChild("Network")
                local lr=net and net:FindFirstChild("MatchResults_LeaveRun")
                if lr then pcall(function()lr:FireServer()end)end
                if ClientMatchResultsService and ClientMatchResultsService.RequestLeaveMatch then
                    pcall(ClientMatchResultsService.RequestLeaveMatch)
                end
                local vr2=net and net:FindFirstChild("MatchResults_SetVote")
                if vr2 then pcall(function()vr2:FireServer("lobby",true)end)end
                if statusLabel then pcall(function()statusLabel.Text=string.format(
                    "  [Raid] CD %d:%02d -> Leaving to Champion City",
                    math.floor(cdSecs/60),cdSecs%60)end)end
                return true
            elseif onlyRegroup then
                voteOverride="lobby"
            end
        end
	end
	if (workspace:GetAttribute("GamemodeId") or "")=="raid"
        and state.giftShouldLeaveRaid and state.giftShouldLeaveRaid()
        and not (state.raidStayInRaidOnCooldown~=false
            and state.raidCooldownHoldPhase~=nil)
        and not (state.raidRetryAfterDefeat~=false
            and (state.raidDefeatDetected==true or state.raidRegroupOnly==true)) then
        voteOverride="lobby"
    end
	local opt = voteOverride or state.afterMatchVote or "retry"
    -- Defeat has priority over next-stage, Christmas-gift lobby and regroup.
    -- Continue on the SAME Raid instance; use cooldown waiting when needed.
    if (workspace:GetAttribute("GamemodeId") or "")=="raid"
        and state.autoRaid and state.raidRetryAfterDefeat~=false
        and (state.raidDefeatDetected==true or state.raidRegroupOnly==true) then
        opt="retry"
    end
    -- While preserving the current result scene, never accept a lobby vote.
    if (workspace:GetAttribute("GamemodeId") or "")=="raid"
        and state.autoRaid and state.raidStayInRaidOnCooldown~=false
        and (state.raidCooldownHoldPhase=="ready"
            or state.raidCooldownHoldPhase=="unknown") then
        opt="retry"
    end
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
	if not clicked then
		pcall(function()
			local pos = hitbox.AbsolutePosition + (hitbox.AbsoluteSize * 0.5)
			VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
			VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
		end)
	end
	if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Continued past result popup" end) end
	return true
end

function state.getLiveRaidCooldownSecs(targetTier)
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
	local okL, left = pcall(RaidRunConfig.allowanceLeft, allow, nowSec)
	if not okL or type(left) ~= "number" then return nil end
	if left > 0 then return 0 end
	local okW, waitSec = pcall(RaidRunConfig.allowanceWait, allow, nowSec)
	if okW and type(waitSec) == "number" and waitSec > 0 then
		return math.ceil(waitSec)
	end
	return 0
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
			if low:find("raid ready in") or low:find("refills in") or low:find("cooldown") then isWait = true end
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

function state.getActivePriorityTask()
    if state.giftShouldHoldRaid and state.giftShouldHoldRaid() then return nil end
	for _, tid in ipairs(state.taskPriority or {}) do
		if tid == "autoRaid" then
			if state.autoRaid and (state.raidCooldownEnd or 0) <= os.clock() then return "autoRaid" end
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

local function stepAutoRaidAndStage(statusLabel)
	local gm = workspace:GetAttribute("GamemodeId") or "overworld"
	if state.autoSkipCutscenes and (gm == "stage" or gm == "raid") then skipStageCutscenesStep() end
	if gm == "stage" then
		if not state.pendingPostRunReturn then state.pendingPostRunReturn = true saveConfig() end
	end
	if gm == "raid" and state.autoRaid then
        -- Lobby queue reached a Raid: clear startup watchdog.
        state.raidQueuePendingAt=nil
        state.raidQueuePendingBase=nil
        if state.giftDetectDue then state.giftDetectDue() end
        if state.holidayChestBusy then return end
        if state.dualTeamRaid then
            if dualRaidChestStep(statusLabel) then return end
        elseif b4nRaidFinishedConfirmed()
            and (state.autoOpenChests or state.autoOpenChest)
            and (os.clock()-state.lastChestCheck)>=1.5 then
            state.lastChestCheck=os.clock()
            openEligibleChests("All",state.openKeyChests,statusLabel)
        end
        if state._b4nHolidayPauseAfterGuards and state._b4nHolidayPauseAfterGuards(statusLabel) then return end
        if state._b4nHolidayChestStep and state._b4nHolidayChestStep(statusLabel) then return end
		local raidVote = (state.afterMatchVote == "next") and "next" or "retry"
		if handleRaidIntermission(statusLabel) then return end
        if state.giftShouldLeaveRaid and state.giftShouldLeaveRaid() then raidVote="lobby" end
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
                if state._b4nCaveRouteStep
                    and state._b4nCaveRouteStep(hrp,t,statusLabel,engageWaveEnemy) then return end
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
							state._fn_engageEnemyModel(t, tH)
							if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() state._fn_useChampionAbilities() end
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
        local elementalDropMode = state.towerElementalDrop == true and state.towerId == "elemental"
        -- Elemental only: keep reward UI until the drop formation is confirmed.
        -- Infinite tower retains the exact original automatic-claim behavior.
        if state.towerAutoClaim and (not elementalDropMode or state.elementalTowerClaimComplete) then
            if state.dismissResourcesGetPopup(statusLabel) then return end
        end
        if state.pendingTowerResult and state.towerAutoClaim and type(state.pendingTowerResult) == "table" and state.pendingTowerResult.runId then
            if state.elementalTowerClaimBusy then return end
            local tc = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("Tower_Claim")
            if tc then
                state.elementalTowerClaimBusy = true
                local rid = state.pendingTowerResult.runId
                if elementalDropMode then
                    local ids = dualSelectIds("drop")
                    if type(ids) ~= "table" or #ids == 0 then
                        state.towerElementalDropStatus = "Time de Drop nao registrado. Recompensa aguardando."
                        state.autoTower = false
                        state.elementalTowerClaimBusy = false
                        if statusLabel then statusLabel.Text = "  [Torre Elemental] Time de Drop ausente; resgate pausado" end
                        return
                    end
                    state.towerElementalDropStatus = "Equipando time de Drop antes do resgate..."
                    local switched, why = dualSwitch(ids)
                    if not switched or not dualSame(dualCurrent(), ids) then
                        state.towerElementalDropStatus = "Troca falhou: " .. tostring(why or "equipe nao confirmada")
                        state.autoTower = false
                        state.elementalTowerClaimBusy = false
                        if statusLabel then statusLabel.Text = "  [Torre Elemental] Troca nao confirmada; resgate pausado" end
                        return
                    end
                    state.towerElementalDropStatus = "Time de Drop confirmado; resgatando..."
                end
                -- Reuse existing claim remote and runId; no chest logic for tower.
                local okClaim, result = pcall(function() return tc:InvokeServer(rid) end)
                state.elementalTowerClaimBusy = false
                if okClaim and result ~= false then
                    state.pendingTowerResult = nil
                    state.elementalTowerClaimComplete = true
                    if elementalDropMode then
                        state.towerElementalDropStatus = "Recompensas resgatadas com time de Drop. Sem restaurar time."
                    end
                    if statusLabel then statusLabel.Text = "  [Tower] Claimed floor rewards" end
                    task.delay(0.6, function()
                        if state.running and state.towerAutoClaim then state.dismissResourcesGetPopup(statusLabel) end
                    end)
                else
                    state.towerElementalDropStatus = "Falha no resgate: " .. tostring(result)
                    if elementalDropMode then state.autoTower = false end
                    if statusLabel then statusLabel.Text = "  [Tower] Claim failed - reward pending" end
                end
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
        if not state.giftEventPending and state.giftRestoreCombat
            and not state.giftRestoreCombat() then return end
        if state.giftDetectDue and state.giftDetectDue() then
            if state.giftDoCycle and state.giftDoCycle(statusLabel) then return end
            if state.giftEventPending then return end
        end
        if state.giftShouldHoldRaid and state.giftShouldHoldRaid() then return end
		if state.pendingPostRunReturn and state.autoReturnPostRun and state.returnServerMode ~= "lobby" then
			if returnToCustomServer(statusLabel) then return end
		end
		-- A queued Raid should load within a bounded interval. When an old
		-- event has ended, abandon that lobby and try a different current offer.
		if not state.autoRaid then
			state.raidQueuePendingAt=nil
			state.raidQueuePendingBase=nil
		elseif state.raidQueuePendingAt then
			local elapsed=os.clock()-state.raidQueuePendingAt
			if elapsed<27 then return end
			local failed=state.raidQueuePendingBase
			state.raidQueuePendingAt=nil
			state.raidQueuePendingBase=nil
			if state.raidAutoRotate~=false and failed then
				state.raidRotationFailed[failed]=os.clock()+105
				state.raidRotationStatus="Lobby sem inicio em 27s: "..tostring(failed).." | procurando outra Raid"
				warn("[B4N Raid] "..state.raidRotationStatus)
			end
			local lobbyNet=ReplicatedStorage:FindFirstChild("Network")
			if ClientLobbyService and ClientLobbyService.SetReady then pcall(ClientLobbyService.SetReady,false) end
			if lobbyNet and lobbyNet:FindFirstChild("Lobby_Leave") then
				pcall(function()lobbyNet.Lobby_Leave:FireServer()end)
			end
			if statusLabel then pcall(function()statusLabel.Text="  [Raid] Lobby expirou; buscando Raid disponivel"end)end
			return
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
		if topTask == "autoRaid" and state.autoRaid and (state.raidAutoStart ~= false) and net then
            if os.clock()<(state.raidRecoveryRetryAt or 0) then return end
			if state.dualTeamRaid then
				local combatIds = dualSelectIds("combat")
				local okTeam, why = dualSwitch(combatIds)
				if not okTeam then
					state.dualTeamStatus = "Restaurando time de Combate: "..tostring(why)
                    state.raidRecoveryRetryAt=os.clock()+10
                    state.raidLastStopReason=state.dualTeamStatus
                    warn("[B4N Raid] "..state.dualTeamStatus.."; Auto Raid mantido ON")
                    if statusLabel then pcall(function()statusLabel.Text="  [Raid] Tentando recuperar equipe de combate"end)end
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
				if #candidates == 0 then
					state.raidNoOfferedMatch = true
					if statusLabel and not state.autoFarm and not state.fullAutoQuest and not state.autoBoss then
						pcall(function() statusLabel.Text = "  [Raid] Sem Raid confirmada; tentando novamente" end)
					end
					return
				end
				state.raidNoOfferedMatch = false
				if state.giftShouldHoldRaid and state.giftShouldHoldRaid() then return end
                state.giftRaidRunStartUnix=os.time()
                state.giftRaidMeasured=false
                saveConfig()
				recordPreRunServer()
				local chosenBase,hitWait=nil,false
                for _,bId in ipairs(candidates) do
                    local submitted=false
                    if ClientLobbyService and ClientLobbyService.SetChosenChallenge then
                        submitted=pcall(ClientLobbyService.SetChosenChallenge,bId,state.raidTier)
                    elseif net:FindFirstChild("Lobby_SetChosenChallenge") then
                        submitted=pcall(function()net.Lobby_SetChosenChallenge:FireServer(bId,state.raidTier)end)
                    end
                    if not submitted then
                        state.raidRotationFailed[bId]=os.clock()+75
                        state.raidRotationStatus="Falha ao selecionar "..bId
                    else
                        task.wait(0.35)
                        if state.restoreIdentity then state.restoreIdentity() end
                        local okL,curLob=pcall(function()
                            return (Fu and Fu.peek and ClientLobbyService and ClientLobbyService.CurrentLobby)
                                and Fu.peek(ClientLobbyService.CurrentLobby) or nil
                        end)
                        if not okL then curLob=nil end
                        local blk=curLob and curLob.memberBlockReasons
                        if state.checkRaidWaitFromReasons and state.checkRaidWaitFromReasons(blk,curLob) then
                            hitWait=true
                            break
                        end
                        local blocked=false
                        if type(blk)=="table" then
                            for _,reason in pairs(blk) do
                                if (type(reason)=="string" and reason~="") or type(reason)=="table" then
                                    blocked=true
                                    break
                                end
                            end
                        end
                        if blocked then
                            state.raidRotationFailed[bId]=os.clock()+90
                            state.raidRotationStatus="Raid "..bId.." bloqueada pelo lobby; proxima"
                            warn("[B4N Raid] "..state.raidRotationStatus)
                        else
                            chosenBase=bId
                            break
                        end
                    end
                end
                if not chosenBase and not hitWait then
                    state.raidNoOfferedMatch=true
                    if statusLabel then pcall(function()statusLabel.Text="  [Raid] Nenhum lobby aceitou; nova tentativa"end)end
                    return
                end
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
				local readySent=false
                if ClientLobbyService and ClientLobbyService.SetReady then
                    readySent=pcall(ClientLobbyService.SetReady,true)
                elseif net:FindFirstChild("Lobby_SetReady") then
                    readySent=pcall(function()net.Lobby_SetReady:FireServer(true)end)
                end
                if not readySent then
                    state.raidRotationFailed[chosenBase]=os.clock()+70
                    state.raidRotationStatus="Lobby nao confirmou Ready em "..chosenBase
                    warn("[B4N Raid] "..state.raidRotationStatus)
                    return
                end
                state.raidQueuePendingAt=os.clock()
                state.raidQueuePendingBase=chosenBase
                if state.raidAutoRotate~=false and state.raidBaseId~="offered"
                    and chosenBase~=state.raidBaseId then
                    local prior=state.raidBaseId
                    state.raidBaseId=chosenBase
                    state.raidRotationStatus="Trocou Raid "..tostring(prior).." -> "..chosenBase
                    warn("[B4N Raid] "..state.raidRotationStatus)
                    saveConfig()
                end
				if statusLabel then pcall(function() statusLabel.Text = string.format("  [Raid] Entrando %s (T%d)", tostring(chosenBase), state.raidTier) end) end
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
                state.elementalTowerClaimComplete = false
                state.elementalTowerClaimBusy = false
				recordPreRunServer()
				if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Starting " .. tostring(state.towerId) end) end
				pcall(function() ts:InvokeServer(state.towerId) end)
				if state.restoreIdentity then state.restoreIdentity() end
			end
		end
	end
end

-- B4N FPS: optional reversible client-side rendering optimization.
-- This never edits game remotes, hitboxes, character combat properties or server rewards.
local B4N_FPS_LIGHTING = game:GetService("Lighting")
local b4nFpsMemory = setmetatable({}, {__mode="k"})
local b4nFpsHooks = {}
local b4nFpsGeneration = 0
local b4nFpsBusy = false
local function b4nFpsKeep(obj, property, replacement)
    if not obj or not obj.Parent then return end
    local m = b4nFpsMemory[obj]
    if not m then m = {} b4nFpsMemory[obj] = m end
    if m[property] == nil then
        local ok, original = pcall(function() return obj[property] end)
        if not ok then return end
        m[property] = original
    end
    pcall(function() obj[property] = replacement end)
end
local function b4nFpsRestore()
    for obj, properties in pairs(b4nFpsMemory) do
        if obj and obj.Parent then
            for key, old in pairs(properties) do
                pcall(function() obj[key] = old end)
            end
        end
        b4nFpsMemory[obj] = nil
    end
end
-- B4N v1.3.6: Only optimize rendering properties that are ordinarily
-- adjustable in-game. No foliage hiding, model transparency or sky overrides.
-- Gray sky and grass distance are handled by allowed ClientAppSettings FastFlags,
-- which must be applied before launching Roblox.
local function b4nFpsApplyObject(obj)
    if not obj or not obj.Parent then return end
    if state.fpsTextures and (obj:IsA("Decal") or obj:IsA("Texture")) then
        b4nFpsKeep(obj, "Transparency", 1)
    end
    if state.fpsTextures and obj:IsA("SpecialMesh") then
        b4nFpsKeep(obj, "TextureId", "")
    end
    if state.fpsTextures and obj:IsA("MeshPart") then
        b4nFpsKeep(obj, "TextureID", "")
    end
    if state.fpsShadows and obj:IsA("BasePart") then
        b4nFpsKeep(obj, "CastShadow", false)
    end
    if state.fpsMaterials and obj:IsA("BasePart") and not obj:IsA("Terrain") then
        b4nFpsKeep(obj, "Material", Enum.Material.Plastic)
        b4nFpsKeep(obj, "MaterialVariant", "")
        b4nFpsKeep(obj, "Reflectance", 0)
    end
    if state.fpsParticles and (
        obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles")
    ) then
        b4nFpsKeep(obj, "Enabled", false)
    end
    if state.fpsPostFX and obj:IsA("PostEffect") then
        b4nFpsKeep(obj, "Enabled", false)
    end
end
local function b4nFpsDisconnect()
    for _, connection in ipairs(b4nFpsHooks) do pcall(function() connection:Disconnect() end) end
    table.clear(b4nFpsHooks)
end
local function b4nFpsIsActive()
    return state.fpsTextures or state.fpsShadows or state.fpsParticles or state.fpsPostFX
        or state.fpsMaterials
end
local function b4nFpsRefresh()
    b4nFpsGeneration += 1
    local generation = b4nFpsGeneration
    b4nFpsDisconnect()
    b4nFpsRestore()
    if not b4nFpsIsActive() then
        state.fpsStatus = "Graficos restaurados"
        return
    end
    if state.fpsShadows then b4nFpsKeep(B4N_FPS_LIGHTING, "GlobalShadows", false) end
    local processed = 0
    local function scan(tree)
        if generation ~= b4nFpsGeneration then return end
        for _, instance in ipairs(tree:GetDescendants()) do
            if generation ~= b4nFpsGeneration then return end
            b4nFpsApplyObject(instance)
            processed += 1
            if processed % 400 == 0 then task.wait() end
        end
    end
    task.spawn(function()
        scan(workspace)
        scan(B4N_FPS_LIGHTING)
        if generation ~= b4nFpsGeneration then return end
        table.insert(b4nFpsHooks, workspace.DescendantAdded:Connect(function(instance)
            if generation == b4nFpsGeneration then b4nFpsApplyObject(instance) end
        end))
        table.insert(b4nFpsHooks, B4N_FPS_LIGHTING.DescendantAdded:Connect(function(instance)
            if generation == b4nFpsGeneration then b4nFpsApplyObject(instance) end
        end))
        state.fpsStatus = "Otimizacao aplicada (" .. tostring(processed) .. " objetos verificados)"
    end)
    state.fpsStatus = "Aplicando otimizacao..."
end
local B4N_FPS_PRESETS = {
    Off = {false,false,false,false,false},
    Low = {false,true,false,true,false},
    Medium = {false,true,true,true,false},
    Hard = {true,true,true,true,false},
    Potato = {true,true,true,true,true},
}
local function b4nFpsPreset(preset)
    local values = B4N_FPS_PRESETS[preset] or B4N_FPS_PRESETS.Off
    state.fpsPreset = preset
    state.fpsTextures, state.fpsShadows, state.fpsParticles, state.fpsPostFX, state.fpsMaterials =
        values[1], values[2], values[3], values[4], values[5]
    b4nFpsRefresh()
    saveConfig()
end
local function b4nFpsSetFlag(key, enabled)
    state[key] = enabled == true
    state.fpsPreset = "Custom"
    b4nFpsRefresh()
    saveConfig()
end
-- Restore only what this optimizer changed, preserving default controls.
local function b4nFpsShutdown()
    b4nFpsGeneration += 1
    b4nFpsDisconnect()
    b4nFpsRestore()
end
task.defer(function()
    if b4nFpsIsActive() then b4nFpsRefresh() end
end)

-- ============================================================================
-- B4N HUB: clean LN-style navigation, rounded controls, dark interface
-- ============================================================================
local THEME = {
	bg = Color3.fromRGB(14, 13, 24), sidebar = Color3.fromRGB(21, 18, 37), card = Color3.fromRGB(31, 27, 49),
	control = Color3.fromRGB(46, 39, 69), controlHover = Color3.fromRGB(65, 51, 95),
	border = Color3.fromRGB(255, 255, 255), accent = Color3.fromRGB(141, 84, 255), accentSoft = Color3.fromRGB(177, 134, 255),
	green = Color3.fromRGB(40, 200, 64), red = Color3.fromRGB(255, 95, 87), amber = Color3.fromRGB(254, 188, 46),
	purple = Color3.fromRGB(175, 122, 255), text = Color3.fromRGB(244, 246, 252), muted = Color3.fromRGB(152, 162, 182),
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
-- GUI is now visible; subsequent clicks are handled by b4nFindRunningGui.
b4nBootEnv.__B4N_HUB_BOOT_AT = nil
state.needsElevatedUi = (screenGui.Parent ~= nil and not screenGui:IsDescendantOf(PlayerGui))

-- B4N HUB localization layer (UI only; gameplay identifiers remain untouched).
local B4N_PTBR = {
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


local WINDOW_W, WINDOW_H = 950, 595
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Size, mainFrame.Position = UDim2.fromOffset(WINDOW_W, WINDOW_H), UDim2.fromScale(0.5, 0.5)
mainFrame.BackgroundColor3, mainFrame.BackgroundTransparency, mainFrame.BorderSizePixel, mainFrame.ClipsDescendants, mainFrame.Parent = THEME.bg, 0.02, 0, true, screenGui
addCorner(mainFrame, 13) addStroke(mainFrame, THEME.border, 0.86)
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

-- B4N FPS HUD: remains visible when the main hub is minimized.
do
    local widget=Instance.new("TextButton")
    widget.Name="B4N_FPS_HUD"
    widget.Size=UDim2.fromOffset(126,48)
    widget.Position=UDim2.new(1,-145,0,50)
    widget.BackgroundColor3=Color3.fromRGB(21,17,38)
    widget.BorderSizePixel=0
    widget.AutoButtonColor=false
    widget.Text=""
    widget.ZIndex=90
    widget.Visible=state.fpsHudEnabled~=false
    widget.Parent=screenGui
    addCorner(widget,13)
    addStroke(widget,THEME.accentSoft,0.20)
    local grad=Instance.new("UIGradient",widget)
    grad.Color=ColorSequence.new(Color3.fromRGB(53,28,90),Color3.fromRGB(19,17,35))
    grad.Rotation=15
    local accent=Instance.new("Frame",widget)
    accent.Position=UDim2.fromOffset(9,10)
    accent.Size=UDim2.fromOffset(3,28)
    accent.BorderSizePixel=0
    accent.BackgroundColor3=THEME.accentSoft
    accent.ZIndex=91
    addCorner(accent,3)
    local title=mkLbl(widget,UDim2.fromOffset(19,4),UDim2.fromOffset(100,16),"B4N  /  FPS",
        THEME.accentSoft,10,false,Enum.Font.GothamBold)
    title.ZIndex=91
    local number=mkLbl(widget,UDim2.fromOffset(18,19),UDim2.fromOffset(99,24),"-- FPS",
        THEME.text,19,false,Enum.Font.GothamBold)
    number.ZIndex=91
    state.fpsHud=widget
    local frames,elapsed=0,0
    local rs=game:GetService("RunService")
    table.insert(state.connections,rs.RenderStepped:Connect(function(dt)
        frames+=1
        elapsed+=dt
        if elapsed>=0.55 then
            local fps=math.max(0,math.floor(frames/math.max(elapsed,0.001)+0.5))
            number.Text=tostring(fps).." FPS"
            number.TextColor3=fps>=55 and Color3.fromRGB(112,239,160)
                or (fps>=30 and Color3.fromRGB(255,207,101) or Color3.fromRGB(255,119,143))
            frames=0
            elapsed=0
        end
    end))
    local drag,started,original,moved=false,nil,nil,false
    table.insert(state.connections,widget.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1
            or input.UserInputType==Enum.UserInputType.Touch then
            drag=true; moved=false; started=input.Position; original=widget.Position
        end
    end))
    table.insert(state.connections,UserInputService.InputChanged:Connect(function(input)
        if not drag or not started then return end
        if input.UserInputType~=Enum.UserInputType.MouseMovement
            and input.UserInputType~=Enum.UserInputType.Touch then return end
        local d=input.Position-started
        if d.Magnitude>4 then moved=true end
        local viewport=(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize)
            or Vector2.new(1280,720)
        local x=math.clamp(original.X.Scale*viewport.X+original.X.Offset+d.X,
            0, math.max(0,viewport.X-widget.AbsoluteSize.X))
        local y=math.clamp(original.Y.Scale*viewport.Y+original.Y.Offset+d.Y,
            0, math.max(0,viewport.Y-widget.AbsoluteSize.Y))
        widget.Position=UDim2.fromOffset(x,y)
    end))
    table.insert(state.connections,UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1
            or input.UserInputType==Enum.UserInputType.Touch then
            drag=false
        end
    end))
end

-- Floating Mobile Toggle Pill (Touch & Mouse draggable)
local mobileToggleBtn = Instance.new("TextButton", screenGui)
mobileToggleBtn.Name = "B4N_HUB_Toggle"
mobileToggleBtn.Size = UDim2.fromOffset(56, 56)
mobileToggleBtn.Position = UDim2.new(0, 14, 0.5, -21)
mobileToggleBtn.BackgroundColor3 = THEME.bg
mobileToggleBtn.BackgroundTransparency = 0.03
mobileToggleBtn.Text = "B4N"
mobileToggleBtn.TextColor3 = THEME.accentSoft
mobileToggleBtn.Font = Enum.Font.GothamBold
mobileToggleBtn.TextSize = 18
mobileToggleBtn.AutoButtonColor = false
mobileToggleBtn.ZIndex = 90
mobileToggleBtn.Visible = false
addCorner(mobileToggleBtn, 17) addStroke(mobileToggleBtn, THEME.accentSoft, 0.12)
local b4nFloatGlow = Instance.new("UIGradient", mobileToggleBtn)
b4nFloatGlow.Color = ColorSequence.new(Color3.fromRGB(58, 29, 104), Color3.fromRGB(15, 11, 34))
b4nFloatGlow.Rotation = 35
local b4nFloatBadge = Instance.new("TextLabel", mobileToggleBtn)
b4nFloatBadge.Name = "B4N_Badge"
b4nFloatBadge.Size = UDim2.new(1,0,0,13)
b4nFloatBadge.Position = UDim2.new(0,0,1,-15)
b4nFloatBadge.BackgroundTransparency = 1
b4nFloatBadge.Text = "HUB"
b4nFloatBadge.Font = Enum.Font.GothamBold
b4nFloatBadge.TextSize = 9
b4nFloatBadge.TextColor3 = Color3.fromRGB(224,206,255)
b4nFloatBadge.ZIndex = 91
do
	local grad = Instance.new("UIGradient", mainFrame)
	grad.Color = ColorSequence.new(Color3.fromRGB(25, 21, 43), Color3.fromRGB(12, 12, 21))
	grad.Rotation = 100
end

local header = Instance.new("Frame")
header.Size, header.BackgroundColor3, header.BackgroundTransparency, header.BorderSizePixel, header.Parent = UDim2.new(1, 0, 0, 49), THEME.sidebar, 0.06, 0, mainFrame
local b4nHeaderGlow = Instance.new("Frame", header)
b4nHeaderGlow.Name = "B4N_Acento"
b4nHeaderGlow.Size, b4nHeaderGlow.Position = UDim2.new(1,0,0,2), UDim2.new(0,0,0,0)
b4nHeaderGlow.BackgroundColor3, b4nHeaderGlow.BorderSizePixel = THEME.accent, 0
local headerDiv = Instance.new("Frame", header)
headerDiv.Position, headerDiv.Size, headerDiv.BackgroundColor3, headerDiv.BackgroundTransparency, headerDiv.BorderSizePixel = UDim2.new(0,0,1,-1), UDim2.new(1,0,0,1), THEME.border, 0.90, 0

local function mkTrafficDot(xPos, col, glyph)
	local d = Instance.new("TextButton")
	d.Size, d.Position, d.BackgroundColor3, d.Text, d.TextColor3 = UDim2.fromOffset(12, 12), UDim2.fromOffset(xPos, 18), col, "", Color3.fromRGB(30,18,18)
	d.Font, d.TextSize, d.AutoButtonColor, d.Parent = Enum.Font.GothamBold, 9, false, header
	addCorner(d, 99) addStroke(d, Color3.fromRGB(0,0,0), 0.78)
	d.MouseEnter:Connect(function() d.Text = glyph end)
	d.MouseLeave:Connect(function() d.Text = "" end)
	return d
end
local closeBtn = mkTrafficDot(14, THEME.red, "x")
local minBtn = mkTrafficDot(34, THEME.amber, "-")
local glassBtn = mkTrafficDot(54, THEME.green, "+")

mkLbl(header, UDim2.fromOffset(80, 2), UDim2.fromOffset(258, 28), "B4N HUB  /  ANIME CHAMPIONS X", THEME.text, 14, false, Enum.Font.GothamBold)
mkLbl(header, UDim2.fromOffset(80, 27), UDim2.fromOffset(260, 15), "V1.3.7-BETA24  |  SPIRIT CHEST HOLD", THEME.accentSoft, 10, false, Enum.Font.GothamBold)

local statusPill = Instance.new("Frame", header)
statusPill.Position, statusPill.Size, statusPill.BackgroundColor3, statusPill.BackgroundTransparency, statusPill.BorderSizePixel = UDim2.new(0, 356, 0, 12), UDim2.new(1, -454, 0, 25), THEME.control, 0.16, 0
addCorner(statusPill, 99) addStroke(statusPill, THEME.border, 0.88)
local statusDot = Instance.new("Frame", statusPill)
statusDot.Position, statusDot.Size, statusDot.BackgroundColor3, statusDot.BorderSizePixel = UDim2.fromOffset(9, 8), UDim2.fromOffset(8, 8), THEME.green, 0
addCorner(statusDot, 99)
local statusBadge = mkLbl(statusPill, UDim2.fromOffset(20, 0), UDim2.new(1, -26, 1, 0), "  Idle", THEME.text, 11, false, Enum.Font.GothamSemibold)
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
	bagBtn.Position, bagBtn.Size, bagBtn.BackgroundColor3, bagBtn.BackgroundTransparency, bagBtn.BorderSizePixel = UDim2.new(1, -89, 0, 11), UDim2.fromOffset(78, 27), THEME.accent, 0.12, 0
	bagBtn.Text, bagBtn.TextColor3, bagBtn.Font, bagBtn.TextSize, bagBtn.AutoButtonColor = "Items", THEME.text, Enum.Font.GothamBold, 11, false
	addCorner(bagBtn, 99) addStroke(bagBtn, THEME.accentSoft, 0.45)
	bagBtn.MouseButton1Click:Connect(function() task.spawn(state.openItemsBag) end)
end

local contentRoot = Instance.new("Frame")
contentRoot.Position, contentRoot.Size, contentRoot.BackgroundTransparency, contentRoot.Parent = UDim2.fromOffset(0, 49), UDim2.new(1, 0, 1, -49), 1, mainFrame

local sidebar = Instance.new("ScrollingFrame")
sidebar.Position, sidebar.Size, sidebar.BackgroundColor3, sidebar.BackgroundTransparency, sidebar.BorderSizePixel = UDim2.fromOffset(12, 79), UDim2.new(0, 188, 1, -91), THEME.sidebar, 0.08, 0
sidebar.ScrollBarThickness, sidebar.AutomaticCanvasSize, sidebar.CanvasSize, sidebar.Parent = 2, Enum.AutomaticSize.Y, UDim2.fromOffset(0,0), contentRoot
addCorner(sidebar, 10) addStroke(sidebar, THEME.border, 0.96)
local navCaption = mkLbl(contentRoot, UDim2.fromOffset(19, 8), UDim2.fromOffset(176, 15),
    "NAVEGAÇÃO", THEME.muted, 10, false, Enum.Font.GothamBold)
local b4nSearchBox = Instance.new("TextBox", contentRoot)
b4nSearchBox.Name = "B4N_Busca"
b4nSearchBox.Position, b4nSearchBox.Size = UDim2.fromOffset(12, 29), UDim2.fromOffset(188, 37)
b4nSearchBox.BackgroundColor3 = THEME.control
b4nSearchBox.BackgroundTransparency = 0.06
b4nSearchBox.BorderSizePixel = 0
b4nSearchBox.ClearTextOnFocus = false
b4nSearchBox.Font, b4nSearchBox.TextSize = Enum.Font.Gotham, 13
b4nSearchBox.TextColor3, b4nSearchBox.PlaceholderColor3 = THEME.text, THEME.muted
b4nSearchBox.TextXAlignment, b4nSearchBox.Text = Enum.TextXAlignment.Left, ""
b4nSearchBox.PlaceholderText = "Buscar função..."
addCorner(b4nSearchBox, 9) addStroke(b4nSearchBox, THEME.border, 0.94)
local b4nSearchPad = Instance.new("UIPadding", b4nSearchBox)
b4nSearchPad.PaddingLeft = UDim.new(0, 10)
local sbLayout = Instance.new("UIListLayout", sidebar) sbLayout.Padding = UDim.new(0, 6) sbLayout.SortOrder = Enum.SortOrder.LayoutOrder
local sbPad = Instance.new("UIPadding", sidebar) sbPad.PaddingTop, sbPad.PaddingBottom, sbPad.PaddingLeft, sbPad.PaddingRight = UDim.new(0,12), UDim.new(0,10), UDim.new(0,8), UDim.new(0,8)

local pageHolder = Instance.new("Frame")
pageHolder.Position, pageHolder.Size, pageHolder.BackgroundTransparency, pageHolder.Parent = UDim2.fromOffset(212, 12), UDim2.new(1, -225, 1, -24), 1, contentRoot

local activePopup = nil
local function closeActiveDropdown() if activePopup then activePopup:Destroy() activePopup = nil end end

local B4N_CARDS = {}
local B4N_CARD_TITLES = {
    "Infinity Farm — Controle", "Infinity Farm — Spots",
    "Farm Automático", "Combate e Prioridades", "Chefes do Mundo", "Baús e Reparos",
    "Missões Automáticas", "Tipos de Missões", "Teleportes", "Comerciantes",
    "Recompensas", "Códigos e Presentes", "Invocação Rápida", "Proteção de Personagens",
    "Atributos", "Passivas", "Equipe de Drop", "Auto Raid", "Regras da Raid",
    "Prioridade de Bônus", "Auto Tower", "Configuração da Torre",
    "Missões de Fases", "Opções das Fases", "Servidores", "Retorno Automático",
    "Habilidades", "Escudos e Habilidades", "Configurações Gerais", "Prioridade de Tarefas",
    "Modo AFK", "Estatísticas AFK", "Webhooks", "Relatórios e Alertas"
}
local function createCard(parent, pos, size, scrollable)
    local c = Instance.new("ScrollingFrame")
    c.Position, c.Size, c.BackgroundColor3, c.BackgroundTransparency, c.BorderSizePixel, c.Parent = pos, size, THEME.card, 0.06, 0, parent
    c.ScrollBarThickness = 3
    c.AutomaticCanvasSize = Enum.AutomaticSize.Y
    c.CanvasSize = UDim2.fromOffset(0, 0)
    c.ScrollingDirection = Enum.ScrollingDirection.Y
    addCorner(c, 12) addStroke(c, THEME.border, 0.94)
    table.insert(B4N_CARDS, c)
    return c
end

local function createToggleRow(parent, labelText, pos, size, initialVal, accentColor, onChange)
	local val = initialVal
	local btn = Instance.new("TextButton")
	btn.Position, btn.Size, btn.BackgroundColor3, btn.BackgroundTransparency, btn.Text, btn.AutoButtonColor, btn.Parent = pos, size, THEME.control, 0.18, "", false, parent
	addCorner(btn, 8) addStroke(btn, THEME.border, 0.94)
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
	addCorner(btn, 8) addStroke(btn, THEME.border, 0.90)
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

local B4N_NAV_TITLES = {
    Inicio = "Início", Farm = "Auto Farm", Infinity = "Infinity Farm", Quests = "Missões", World = "Teleportes",
    Rewards = "Recompensas", Summon = "Invocações", Units = "Equipes e Personagens",
    RaidPro = "Raids", Raids = "Raids Avançadas", Boost = "Otimização", Config = "Configurações"
}
-- B4N HUB v1.2: icons drawn from Roblox UI primitives, independent of
-- emoji fonts (Gotham and executor overlays may lack unicode glyph coverage).
local function b4nDrawNavIcon(button, kind)
    local root = Instance.new("Frame")
    root.Name = "B4N_Icon_" .. kind
    root.Position = UDim2.fromOffset(9, 7)
    root.Size = UDim2.fromOffset(27, 27)
    root.BackgroundColor3 = THEME.card
    root.BackgroundTransparency = 0.08
    root.BorderSizePixel = 0
    root.Active = false
    root.Parent = button
    addCorner(root, 8)
    addStroke(root, THEME.accentSoft, 0.62)
    local color = THEME.accentSoft
    local function shape(x, y, w, h, rot, round)
        local f = Instance.new("Frame")
        f.Position = UDim2.fromOffset(x, y)
        f.Size = UDim2.fromOffset(w, h)
        f.BackgroundColor3 = color
        f.BorderSizePixel = 0
        f.Rotation = rot or 0
        f.Active = false
        f.Parent = root
        if round then addCorner(f, round) end
        return f
    end
    local function circle(x,y,d,filled)
        local f=shape(x,y,d,d,0,d)
        if not filled then
            f.BackgroundTransparency=1
            addStroke(f,color,0)
        end
        return f
    end
    if kind == "Inicio" then
        shape(4,11,11,3,-42,2)
        shape(12,11,11,3,42,2)
        shape(7,14,13,9,0,2)
        shape(12,18,4,5,0,1).BackgroundColor3=THEME.card
    elseif kind == "Infinity" then
        circle(2,8,10,false)
        circle(15,8,10,false)
        shape(11,11,6,3,0,2)
    elseif kind == "Farm" then
        shape(12,4,3,11,30,2)
        shape(9,13,10,3,0,2)
        shape(12,13,3,10,28,2)
    elseif kind == "Quests" then
        shape(6,14,3,8,-42,2)
        shape(12,8,3,15,45,2)
    elseif kind == "World" then
        shape(8,7,12,12,45,2)
        shape(10,9,8,8,45,2).BackgroundColor3=THEME.card
    elseif kind == "Rewards" then
        shape(12,4,3,19,0,2)
        shape(4,12,19,3,0,2)
        shape(9,9,9,9,45,2)
    elseif kind == "Summon" then
        circle(5,5,17,false)
        circle(11,11,5,true)
    elseif kind == "Units" then
        circle(6,6,7,true)
        circle(16,7,6,true)
        shape(3,16,12,7,0,4)
        shape(14,17,10,6,0,4)
    elseif kind == "RaidPro" or kind == "Raids" then
        shape(5,12,20,3,43,2)
        shape(5,12,20,3,-43,2)
        shape(4,19,9,3,43,2)
        shape(14,19,9,3,-43,2)
    elseif kind == "Boost" then
        shape(5,14,4,8,0,2)
        shape(12,8,4,14,0,2)
        shape(19,4,4,18,0,2)
    elseif kind == "Config" then
        circle(7,7,13,false)
        circle(12,12,3,true)
        shape(12,3,3,5,0,2)
        shape(12,20,3,5,0,2)
        shape(3,12,5,3,0,2)
        shape(20,12,5,3,0,2)
    else
        circle(8,8,11,true)
    end
    return root
end
local pages, tabButtons, tabStrokes = {}, {}, {}
local function createTab(name, order)
	local p = Instance.new("Frame") p.Size, p.BackgroundTransparency, p.Visible, p.Parent = UDim2.new(1,0,1,0), 1, (name == state.activeTab), pageHolder pages[name] = p
	local active = (name == state.activeTab)
	local b = Instance.new("TextButton")
	b.Size, b.LayoutOrder, b.BackgroundColor3, b.BackgroundTransparency, b.Text, b.TextColor3, b.Font, b.TextSize, b.AutoButtonColor, b.Parent =
		UDim2.new(1,0,0,42), order, active and THEME.accent or THEME.control, active and 0.08 or 0.74, name, active and THEME.text or THEME.muted, active and Enum.Font.GothamBold or Enum.Font.GothamSemibold, 12, false, sidebar
	addCorner(b, 8)
	b.TextXAlignment = Enum.TextXAlignment.Left
    -- Dedicated icon area, aligned on all display sizes; no emoji fallback needed.
    b.Text = B4N_NAV_TITLES[name] or name
    local textPad = Instance.new("UIPadding", b)
    textPad.PaddingLeft = UDim.new(0, 43)
    b4nDrawNavIcon(b, name)
	tabStrokes[name] = addStroke(b, active and THEME.accentSoft or THEME.border, active and 0.42 or 1)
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

-- Existing Raid and subtab internals are preserved under a hidden advanced page.
if state.activeTab == "Raids" then state.activeTab = "RaidPro" end
createTab("Inicio",0)
createTab("Infinity",1) createTab("Farm",2) createTab("Quests",3) createTab("World",4) createTab("Rewards",5)
createTab("Summon",6) createTab("Units",7)
createTab("RaidPro",8) createTab("Raids",9) createTab("Boost",10) createTab("Config",11)
tabButtons.Raids.Visible = false
b4nSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local typed = b4nSearchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
    for key, button in pairs(tabButtons) do
        local title = (B4N_NAV_TITLES[key] or key):lower()
        button.Visible = key ~= "Raids" and (typed == "" or title:find(typed, 1, true) ~= nil or key:lower():find(typed, 1, true) ~= nil)
    end
end)

local function makeSubTabBtn(parent, holder, btnMap, viewMap, key, label, idx, total, activeK, cb)
	local v = Instance.new("Frame") v.Position, v.Size, v.BackgroundTransparency, v.Visible, v.Parent = UDim2.fromOffset(0,32), UDim2.new(1,0,1,-32), 1, (key==activeK), holder viewMap[key] = v
	local w = 1 / total
	local sel = (key == activeK)
	local b = Instance.new("TextButton")
	b.Position, b.Size, b.BackgroundColor3, b.BackgroundTransparency, b.Text, b.TextColor3, b.Font, b.TextSize, b.AutoButtonColor, b.Parent =
		UDim2.new((idx-1)*w, idx>1 and 2 or 0, 0, 0), UDim2.new(w, (idx>1 and idx<total) and -4 or -2, 1, 0), sel and THEME.accent or THEME.card, sel and 0.10 or 0.28, label, sel and THEME.text or THEME.muted, Enum.Font.GothamBold, 11, false, parent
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

-- Infinity Farm: independent top-level control centre, no second farm loop.
do
    local root=pages.Infinity
    local summaryPanel=createCard(root,UDim2.fromOffset(0,0),UDim2.new(0.5,-5,1,0),true)
    local spotsPanel=createCard(root,UDim2.new(0.5,5,0,0),UDim2.new(0.5,-5,1,0),true)
    local title=mkLbl(summaryPanel,UDim2.fromOffset(13,12),UDim2.new(1,-26,0,34),
        "B4N  /  INFINITY FARM BETA24",THEME.accentSoft,17,false,Enum.Font.GothamBold)
    local subtitle=mkLbl(summaryPanel,UDim2.fromOffset(13,49),UDim2.new(1,-26,0,45),
        "Prioridade: Presentes > Spirit User > Gemas",THEME.muted,12,true)
    local power
    local function refreshPower()
        if power then
            power.Text=state.infinityFarmEnabled and "DESLIGAR INFINITY FARM" or "INICIAR INFINITY FARM"
            power.BackgroundColor3=state.infinityFarmEnabled and THEME.green or THEME.accent
        end
    end
    power=createPrimaryButton(summaryPanel,"INICIAR INFINITY FARM",
        UDim2.fromOffset(12,103),UDim2.new(1,-24,0,42),THEME.accent,function()
            local enabled=not state.infinityFarmEnabled
            local ok=state.infinityToggle(enabled)
            refreshPower()
            if not ok and statusBadge then statusBadge.Text="[Infinity] "..state.infinityStatus end
        end)
    refreshPower()
    local modeLabel=mkLbl(summaryPanel,UDim2.fromOffset(12,156),UDim2.new(1,-24,0,178),
        "Aguardando...",THEME.text,12,true,Enum.Font.Code)
    local tip=mkLbl(summaryPanel,UDim2.fromOffset(12,348),UDim2.new(1,-24,0,65),
        "Equipes diferentes obrigatorias: Combate e Drop.\nComece no mundo aberto. A Beta 19 segue disponivel.",THEME.muted,11,true)
    local heading=mkLbl(spotsPanel,UDim2.fromOffset(12,13),UDim2.new(1,-24,0,36),
        "SPOTS / RENDIMENTO OBSERVADO",THEME.accentSoft,14,false,Enum.Font.GothamBold)
    local spotLabel=mkLbl(spotsPanel,UDim2.fromOffset(12,58),UDim2.new(1,-24,0,216),
        "Aguardando varredura dos acampamentos...",THEME.text,11,true,Enum.Font.Code)
    createPrimaryButton(spotsPanel,"MAPEAR SPOTS AGORA",UDim2.fromOffset(12,293),
        UDim2.new(1,-24,0,38),THEME.control,function()
            state.infinityMapNow()
        end)
    createPrimaryButton(spotsPanel,"SALVAR MAPA / RENDIMENTO",UDim2.fromOffset(12,337),
        UDim2.new(1,-24,0,35),THEME.control,function()
            local ok=state.infinityExportProfile()
            if statusBadge then statusBadge.Text=ok and "[Infinity] Perfil salvo" or "[Infinity] Arquivo indisponivel" end
        end)
    createToggleRow(spotsPanel,"Teleporte instantaneo nos mobs",UDim2.fromOffset(12,380),
        UDim2.new(1,-24,0,32),state.infinityInstantTP,THEME.green,function(v)
            state.infinityInstantTP=v
            saveConfig()
        end)
    createToggleRow(spotsPanel,"Antecipar ataque dos campeoes",UDim2.fromOffset(12,419),
        UDim2.new(1,-24,0,32),state.infinitySyncTeamOnTeleport~=false,THEME.green,function(v)
            state.infinitySyncTeamOnTeleport=v
            saveConfig()
        end)
    local note=mkLbl(spotsPanel,UDim2.fromOffset(12,456),UDim2.new(1,-24,0,64),
        "Ignora Amber Deposit, Veil Vessel e Weeping Bud.\nAntecipar ataque nao move campeoes manualmente.",THEME.muted,10,true)
    createDropdown({parent=spotsPanel,title="Mundo das gemas",
        pos=UDim2.fromOffset(12,526),size=UDim2.new(1,-24,0,33),
        multi=false,stateKey="infinityGemWorld",
        getItems=function()
            local list={{label="Ant Invasion (automatico)",value="Ant Invasion"}}
            for _,v in ipairs(state._fn_getWorldChoices()) do table.insert(list,v) end
            return list
        end,
        getDisplayText=function() return tostring(state.infinityGemWorld or "Ant Invasion") end,
        onToggle=function(v)
            state.infinityGemWorld=v
            state.infinityGemWorldResolved=nil
            state.infinityLastGemWorldResolve=-100
            state.currentTarget=nil
            state.clickedTarget=nil
            saveConfig()
        end})
    uiRefs.infinityRefresh=function()
        refreshPower()
        if root.Visible then
            local status,spots=state.infinityGetStatus()
            modeLabel.Text=status
            spotLabel.Text=spots
        end
    end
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
	uiRefs.enemyDropdown = createDropdown({ parent=farmL, title="Enemies", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.selectedEnemies, getItems=state._fn_scanEnemyChoices, getDisplayText=function() local c=0 for _ in pairs(state.selectedEnemies) do c=c+1 end return c==0 and "None" or (c.." selected") end })
	uiRefs.farmWorldDropdown = createDropdown({ parent=farmL, title="World", pos=UDim2.fromOffset(8,80), size=UDim2.new(1,-16,0,28), multi=false, stateKey="farmWorld", getItems=state._fn_getWorldChoices, getDisplayText=function() return state.farmWorld=="Current" and ("Current ("..resolveWorldName("Current")..")") or state.farmWorld end })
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
    createToggleRow(farmR, "Spirit User: Abrir Bau com Drop", UDim2.fromOffset(8,260), UDim2.new(1,-16,0,30), state.spiritUserDropTeam, THEME.green, function(v) state.spiritUserDropTeam=v saveConfig() end)

	local bL, bR = createCard(fBossV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(fBossV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	createStateButton(bL, "Auto Overworld Boss", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoBoss", function(on) if not on then cancelActiveTween() retreatUnits() statusBadge.Text="  Idle" end end)
	uiRefs.bossWorldDropdown = createDropdown({ parent=bL, title="Boss World", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="bossWorld", getItems=state._fn_getWorldChoices, getDisplayText=function() return state.bossWorld=="Current" and ("Current ("..resolveWorldName("Current")..")") or state.bossWorld end })
	createPrimaryButton(bL, "Run Boss Cycle Now", UDim2.fromOffset(8,80), UDim2.new(1,-16,0,30), THEME.accent, function() task.spawn(state._fn_runOverworldBossCycle, statusBadge) end)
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

-- 2. QUESTS PAGE
do
	local qL, qR = createCard(pages.Quests, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true), createCard(pages.Quests, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
	createStateButton(qL, "Full Auto Quest", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "fullAutoQuest", function(on) if not on then cancelActiveTween() state.currentTarget=nil state.clickedTarget=nil retreatUnits() statusBadge.Text="  Idle" end end)
	uiRefs.questMapDropdown = createDropdown({ parent=qL, title="Quest Map", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="questMap", getItems=state._fn_getWorldChoices, getDisplayText=function() return state.questMap=="Current" and ("Current ("..resolveWorldName("Current")..")") or state.questMap end })
	uiRefs.questlineDropdown = createDropdown({ parent=qL, title="Questlines", pos=UDim2.fromOffset(8,80), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.selectedQuestlines, getItems=state._fn_scanQuestlineChoices, getDisplayText=function() local c=0 for _ in pairs(state.selectedQuestlines) do c=c+1 end return c==0 and "All in Map" or (c.." selected") end })
	createPrimaryButton(qL, "Get / Turn-In Quests Now", UDim2.fromOffset(8,114), UDim2.new(1,-16,0,30), THEME.accent, function() task.spawn(state._fn_runAutoGetQuests, statusBadge) end)
	createToggleRow(qL, "Auto Claim Finished Quests", UDim2.fromOffset(8,150), UDim2.new(1,-16,0,30), state.autoClaimFinishedQuests, THEME.green, function(v) state.autoClaimFinishedQuests=v end)
	local selQuestItem = nil
	createDropdown({ parent=qL, title="Quest Item", pos=UDim2.fromOffset(8,186), size=UDim2.new(1,-16,0,28), multi=false, getItems=state._fn_scanQuestItemChoices, isSelected=function(v) return selQuestItem and selQuestItem.value==v end, onToggle=function(v,it) selQuestItem=it end, getDisplayText=function() return selQuestItem and selQuestItem.label or "Pick Quest Item" end })
	createPrimaryButton(qL, "TP to Selected Quest Item", UDim2.fromOffset(8,220), UDim2.new(1,-16,0,28), THEME.purple, function() task.spawn(function() local items=state._fn_scanQuestItemChoices() local t=selQuestItem or items[1] if t then state._fn_executeTeleport({kind="inst",instance=t.instance,worldId=t.worldId,label=t.label}, statusBadge) else statusBadge.Text="  Quests: No Quest Items spawned" end end) end)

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
	tpDestDrop = createDropdown({ parent=wL, title="Location", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,30), multi=false, getItems=function() return state._fn_getTeleportDestinations(state.tpCategory) end, isSelected=function(v) return selTp and selTp.value==v end, onToggle=function(_,it) selTp=it end, getDisplayText=function() return selTp and selTp.label or "Select Location" end })
	createPrimaryButton(wL, "Instant Teleport Now", UDim2.fromOffset(8,84), UDim2.new(1,-16,0,32), THEME.accent, function() task.spawn(state._fn_executeTeleport, selTp, statusBadge) end)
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
		local items = state._fn_getMerchantItemChoices()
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
	createPrimaryButton(wR, "Buy Selected Offers Now", UDim2.fromOffset(8,200), UDim2.new(1,-16,0,28), THEME.green, function() task.spawn(state._fn_runAutoBuyMerchants, statusBadge, true) end)
	uiRefs.merchBalanceLbl = mkLbl(wR, UDim2.fromOffset(10,234), UDim2.new(1,-20,0,130), "Gold: 0 | Medals: 0 | Tower: 0", THEME.muted, 11, true)
end

-- 4. REWARDS PAGE
do
	local rwL, rwR = createCard(pages.Rewards, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(pages.Rewards, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	createToggleRow(rwL, "Auto Claim Rewards", UDim2.fromOffset(8,10), UDim2.new(1,-16,0,32), state.autoClaimRewards, THEME.green, function(v) state.autoClaimRewards=v end)
	createDropdown({ parent=rwL, title="Sources", pos=UDim2.fromOffset(8,48), size=UDim2.new(1,-16,0,30), multi=true, setTable=state.rewardSources, getItems=function() return CHOICES.REWARD_SOURCE end, getDisplayText=function() local c=0 for _,v in pairs(state.rewardSources) do if v then c=c+1 end end return c.." enabled" end })
	createPrimaryButton(rwL, "Claim All Selected Now", UDim2.fromOffset(8,86), UDim2.new(1,-16,0,32), THEME.accent, function() task.spawn(state._fn_runAutoClaimRewards, statusBadge, true) end)
	createToggleRow(rwL, "Auto Collect Christmas Gifts (30m)", UDim2.fromOffset(8,124), UDim2.new(1,-16,0,30), state.autoChristmasGifts, THEME.amber, function(v) state.autoChristmasGifts=v if v then state.lastChristmasGiftCheck=0 end end)
	local eventStatus = mkLbl(rwL, UDim2.fromOffset(12,171), UDim2.new(1,-24,0,121),
        "Natal: aguardando horario",THEME.accentSoft,11,true,Enum.Font.GothamSemibold)
    task.spawn(function()
        while state.running and eventStatus.Parent do
            eventStatus.Text=state.giftStatusText and state.giftStatusText()
                or "Natal: evento aguardando"
            task.wait(1)
        end
    end)
	mkLbl(rwR, UDim2.fromOffset(10,8), UDim2.new(1,-20,0,20), "Code Redeemer (Single or Batch):", THEME.text, 11, false, Enum.Font.GothamBold)
	local codeBox = Instance.new("TextBox", rwR)
	codeBox.Position, codeBox.Size, codeBox.BackgroundColor3, codeBox.BackgroundTransparency, codeBox.TextColor3 = UDim2.fromOffset(8,32), UDim2.new(1,-16,0,130), THEME.bg, 0.34, THEME.text
	codeBox.PlaceholderText, codeBox.PlaceholderColor3, codeBox.Text, codeBox.Font, codeBox.TextSize = "Enter 1 code or multiple (newline / comma)...", THEME.muted, "", Enum.Font.Code, 11
	codeBox.MultiLine, codeBox.ClearTextOnFocus, codeBox.TextWrapped, codeBox.TextXAlignment, codeBox.TextYAlignment = true, false, true, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	addCorner(codeBox, 8) addStroke(codeBox, THEME.border, 0.90)
	local codeResLbl = mkLbl(rwR, UDim2.fromOffset(10,204), UDim2.new(1,-20,0,32), "Ready to redeem", Color3.fromRGB(147,197,253), 11, true)
	createPrimaryButton(rwR, "Redeem Code(s)", UDim2.fromOffset(8,168), UDim2.new(0.65,-10,0,30), THEME.green, function() task.spawn(state._fn_redeemCodesBatch, codeBox.Text, statusBadge, codeResLbl) end)
	createPrimaryButton(rwR, "Clear", UDim2.new(0.65,2,0,168), UDim2.new(0.35,-10,0,30), THEME.control, function() codeBox.Text="" codeResLbl.Text="Cleared" end)
end

-- 5. SUMMON PAGE
do
	local sL, sR = createCard(pages.Summon, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0)), createCard(pages.Summon, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0))
	uiRefs.summonStartBtn = createStateButton(sL, "Fast Auto Summon", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoSummon")
	uiRefs.bannerDropdown = createDropdown({ parent=sL, title="Banner", pos=UDim2.fromOffset(8,46), size=UDim2.new(1,-16,0,28), multi=false, stateKey="summonBanner", getItems=state._fn_getBannerChoices, getDisplayText=function() local c=BannerConfig and BannerConfig[state.summonBanner] return (c and c.displayName) or state.summonBanner end })
	createDropdown({ parent=sL, title="Pull Count", pos=UDim2.fromOffset(8,80), size=UDim2.new(1,-16,0,28), multi=false, stateKey="summonCount", getItems=function() return CHOICES.PULL_COUNT end, getDisplayText=function() return state.summonCount.."x" end })
	createDropdown({ parent=sL, title="Booster", pos=UDim2.fromOffset(8,114), size=UDim2.new(1,-16,0,28), multi=false, stateKey="summonBooster", getItems=function() return CHOICES.BOOSTER end, getDisplayText=function() for _,c in ipairs(CHOICES.BOOSTER) do if c.value==state.summonBooster then return c.label end end return "None" end })
	createDropdown({ parent=sL, title="Delay", pos=UDim2.fromOffset(8,148), size=UDim2.new(1,-16,0,28), multi=false, stateKey="summonDelay", getItems=function() return CHOICES.PULL_DELAY end, getDisplayText=function() return math.floor(state.summonDelay*1000).." ms" end })
	uiRefs.stopTargetDropdown = createDropdown({ parent=sL, title="Stop At", pos=UDim2.fromOffset(8,182), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.stopSummonTargets, getItems=state._fn_getBannerPoolChoices, getDisplayText=function() local c=0 for _ in pairs(state.stopSummonTargets) do c=c+1 end return c==0 and "Never Stop" or (c.." target(s)") end })
	uiRefs.summonGemsLbl = mkLbl(sL, UDim2.fromOffset(10,218), UDim2.new(1,-20,0,24), "Gems: 0 | Units: 0", Color3.fromRGB(147,197,253), 11, false, Enum.Font.GothamSemibold)

	createToggleRow(sR, "Skip Summon Animation", UDim2.fromOffset(8,10), UDim2.new(1,-16,0,32), state.skipAnimation, THEME.green, function(v) state.skipAnimation=v end)
	createToggleRow(sR, "Auto-Lock Mythic/Secret/Shiny", UDim2.fromOffset(8,48), UDim2.new(1,-16,0,32), state.autoLockHigh, THEME.green, function(v) state.autoLockHigh=v end)
	createToggleRow(sR, "Auto-Dismantle Rarities", UDim2.fromOffset(8,86), UDim2.new(1,-16,0,32), state.autoDismantle, THEME.amber, function(v) state.autoDismantle=v end)
	createDropdown({ parent=sR, title="Dismantle", pos=UDim2.fromOffset(8,126), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.dismantleRarities, getItems=state._fn_getRarityChoices, getDisplayText=function() local t={} for k in pairs(state.dismantleRarities) do table.insert(t,k) end table.sort(t) return #t==0 and "None" or table.concat(t,", ") end })
	createPrimaryButton(sR, "Pull Once Now", UDim2.fromOffset(8,164), UDim2.new(1,-16,0,30), THEME.accent, function() task.spawn(state._fn_runOneSummon, statusBadge) end)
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
		local nm = state._fn_getChampionInfo(ch.id)
		local lvl = (LevelConfig and LevelConfig.resolve) and LevelConfig.resolve(ch).level or 1
		return string.format("%s Lv.%d", nm, lvl)
	end

	uiRefs.unitDrop = createDropdown({ parent=uL, title="Unit", pos=UDim2.fromOffset(8,8), size=UDim2.new(1,-16,0,28), multi=false, stateKey="unitSelectedUid", getItems=state._fn_getChampionChoices, getDisplayText=function() return champLabelByUid(state.unitSelectedUid) end })
	createDropdown({ parent=uL, title="Min Grade", pos=UDim2.fromOffset(8,40), size=UDim2.new(1,-16,0,28), multi=false, stateKey="statTargetGrade", getItems=function() return CHOICES.STAT_GRADE end, getDisplayText=function() return tostring(state.statTargetGrade or "S").."+" end })
	createDropdown({ parent=uL, title="Lock Stats", pos=UDim2.fromOffset(8,72), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.statLocks, getItems=function() return CHOICES.STAT_NAMES end, getDisplayText=function() local t={} for k,v in pairs(state.statLocks) do if v then table.insert(t,k) end end table.sort(t) return #t==0 and "None" or table.concat(t,", ") end })
	uiRefs.statRollBtn = createStateButton(uL, "Auto Reroll Stats", UDim2.fromOffset(8,106), UDim2.new(1,-16,0,32), "autoStatReroll")
	createPrimaryButton(uL, "Roll Stats Once", UDim2.fromOffset(8,142), UDim2.new(1,-16,0,28), THEME.accent, function() task.spawn(state._fn_runStatRerollStep, statusBadge) end)
	uiRefs.unitStatInfoLbl = mkLbl(uL, UDim2.fromOffset(10,176), UDim2.new(1,-20,0,84), "Stat Rerolls: 0 | Locks: 0\nUnit: None selected", Color3.fromRGB(147,197,253), 11, true, Enum.Font.GothamSemibold)

	uiRefs.traitUnitDrop = createDropdown({ parent=uR, title="Trait Unit", pos=UDim2.fromOffset(8,8), size=UDim2.new(1,-16,0,28), multi=false, stateKey="traitUnitUid", getItems=state._fn_getChampionChoices, getDisplayText=function() return champLabelByUid(state.traitUnitUid) end })
	createDropdown({ parent=uR, title="Trait Pool", pos=UDim2.fromOffset(8,40), size=UDim2.new(1,-16,0,28), multi=false, stateKey="traitPool", getItems=function() return CHOICES.TRAIT_POOL end, getDisplayText=function() return state.traitPool == "holiday" and "Holiday" or "Normal" end })
	createDropdown({ parent=uR, title="Trait Slot", pos=UDim2.fromOffset(8,72), size=UDim2.new(1,-16,0,28), multi=false, stateKey="traitSlot", getItems=function() return CHOICES.TRAIT_SLOT end, getDisplayText=function() for _,c in ipairs(CHOICES.TRAIT_SLOT) do if c.value==state.traitSlot then return c.label end end return tostring(state.traitSlot) end })
	createDropdown({ parent=uR, title="Target Traits", pos=UDim2.fromOffset(8,104), size=UDim2.new(1,-16,0,28), multi=true, setTable=state.targetTraits, getItems=state._fn_getTraitChoices, getDisplayText=function() local c=0 for _,v in pairs(state.targetTraits) do if v then c=c+1 end end return c==0 and "Select Traits..." or (c.." target(s)") end })
	createToggleRow(uR, "Safety Guard (Keep Mythic/Secret)", UDim2.fromOffset(8,136), UDim2.new(1,-16,0,28), state.traitSafetyGuard, THEME.amber, function(v) state.traitSafetyGuard=v end)
	uiRefs.traitRollBtn = createStateButton(uR, "Auto Roll Trait", UDim2.fromOffset(8,168), UDim2.new(1,-16,0,32), "autoTraitReroll")
	createPrimaryButton(uR, "Roll Trait Once", UDim2.fromOffset(8,204), UDim2.new(1,-16,0,28), THEME.accent, function() task.spawn(state._fn_runTraitRerollStep, statusBadge) end)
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

    local dualV = makeSubTabBtn(raidSubBar, pages.Raids, raidSubBtns, raidSubViews, "Drop Team", "Drop Team", 6, 6, state.raidsSubTab, function(k) state.raidsSubTab=k end)
    state.openTowerSettings = function()
        state.raidsSubTab = "Tower"
        for k, view in pairs(raidSubViews) do view.Visible = k == "Tower" end
        for k, button in pairs(raidSubBtns) do
            local active = k == "Tower"
            button.BackgroundColor3 = active and THEME.accent or THEME.card
            button.BackgroundTransparency = active and 0.10 or 0.28
            button.TextColor3 = active and THEME.text or THEME.muted
        end
        saveConfig()
    end
    local dualCard = createCard(dualV, UDim2.fromOffset(0,0), UDim2.new(1,0,1,0), true)
    createToggleRow(dualCard, "Smart Raid: swap before opening chest", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,34), state.dualTeamRaid, THEME.green, function(v)
        state.dualTeamRaid = v
        if v then state.dualTeamStatus = "Confirme que as equipes selecionadas estao registradas" end
        saveConfig()
    end)
    createDropdown({ parent=dualCard, title="Equipe de combate", pos=UDim2.fromOffset(8,52), size=UDim2.new(1,-16,0,30), multi=false, stateKey="combatTeamIndex", getItems=dualTeamChoices, onToggle=function(v) state.combatTeamIndex=v saveConfig() end,
        getDisplayText=function()
            local i=tonumber(state.combatTeamIndex) or 0
            return i > 0 and ("Equipe " .. i) or "Selecione equipe"
        end })
    createDropdown({ parent=dualCard, title="Equipe de DROP", pos=UDim2.fromOffset(8,92), size=UDim2.new(1,-16,0,30), multi=false, stateKey="dropTeamIndex", getItems=dualTeamChoices, onToggle=function(v) state.dropTeamIndex=v saveConfig() end,
        getDisplayText=function()
            local i=tonumber(state.dropTeamIndex) or 0
            return i > 0 and ("Equipe " .. i) or "Selecione equipe"
        end })
    createPrimaryButton(dualCard, "Registrar time EQUIPADO como COMBATE", UDim2.fromOffset(8,132), UDim2.new(1,-16,0,27), THEME.accent, function()
        dualCapture("combat")
    end)
    createPrimaryButton(dualCard, "Registrar time EQUIPADO como DROP", UDim2.fromOffset(8,166), UDim2.new(1,-16,0,27), THEME.green, function()
        dualCapture("drop")
    end)
    local dualStatus = mkLbl(dualCard, UDim2.fromOffset(12,204), UDim2.new(1,-24,0,70), "Drop Team: waiting", THEME.muted, 12, true, Enum.Font.GothamSemibold)
    task.spawn(function()
        while dualStatus and dualStatus.Parent do
            pcall(function()
                local c = dualSelectIds("combat")
                local d = dualSelectIds("drop")
                local ci = tonumber(state.combatTeamIndex) or 0
                local di = tonumber(state.dropTeamIndex) or 0
                local cTag = ci > 0 and ("#" .. ci) or "manual"
                local dTag = di > 0 and ("#" .. di) or "manual"
                dualStatus.Text = "Combate " .. cTag .. ": " .. (c and (#c .. " campeoes OK") or "NAO CADASTRADO") .. " | Drop " .. dTag .. ": " .. (d and (#d .. " campeoes OK") or "NAO CADASTRADO") .. "\n" .. tostring(state.dualTeamStatus)
            end)
            task.wait(0.5)
        end
    end)

	local rL, rR = createCard(rV, UDim2.fromOffset(0,0), UDim2.new(0.5,-4,1,0), true), createCard(rV, UDim2.new(0.5,4,0,0), UDim2.new(0.5,-4,1,0), true)
	uiRefs.raidLegacyToggleBtn = createStateButton(rL, "Auto Raid", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,32), "autoRaid", function(v) if v then state.raidLastStopReason = nil end end)
	createDropdown({ parent=rL, title="Raid", pos=UDim2.fromOffset(8,44), size=UDim2.new(1,-16,0,28), multi=false, stateKey="raidBaseId", getItems=getRaidChoices, getDisplayText=function() if state.raidBaseId=="offered" then return "Offered (Map Priority)" end local b=RaidRunConfig and RaidRunConfig.getBase and RaidRunConfig.getBase(state.raidBaseId) if b and b.displayName then return b.displayName end for _,fb in ipairs(CHOICES.FALLBACK_RAIDS) do if fb.value==state.raidBaseId then return fb.label end end return state.raidBaseId end })
	createDropdown({ parent=rL, title="Tier", pos=UDim2.fromOffset(8,76), size=UDim2.new(1,-16,0,28), multi=false, stateKey="raidTier", getItems=getRaidTierChoices, getDisplayText=function() return state.raidTier==0 and "Intro (0)" or ("Tier "..state.raidTier) end })
	createToggleRow(rL, "Farm fora da Raid no cooldown", UDim2.fromOffset(8,108), UDim2.new(1,-16,0,28), state.raidWaitFallbackFarm, THEME.amber, function(v) state.raidWaitFallbackFarm=v saveConfig() end)
    createToggleRow(rL, "Esperar chances dentro da Raid", UDim2.fromOffset(8,140), UDim2.new(1,-16,0,28), state.raidStayInRaidOnCooldown, THEME.green, function(v) state.raidStayInRaidOnCooldown=v saveConfig() end)
	uiRefs.raidCooldownLbl = mkLbl(rL, UDim2.fromOffset(10,172), UDim2.new(1,-20,0,20), "Raid Status: Ready", THEME.muted, 11, false, Enum.Font.GothamSemibold)
	mkLbl(rL, UDim2.fromOffset(10,194), UDim2.new(1,-20,0,16), "Map Priority (Toggle & ^/v):", THEME.muted, 10, false, Enum.Font.GothamSemibold)
	local raidMapScroll = Instance.new("ScrollingFrame", rL)
	raidMapScroll.Position, raidMapScroll.Size, raidMapScroll.BackgroundColor3, raidMapScroll.BackgroundTransparency, raidMapScroll.BorderSizePixel, raidMapScroll.ScrollBarThickness, raidMapScroll.CanvasSize = UDim2.fromOffset(8,212), UDim2.new(1,-16,0,88), THEME.bg, 0.36, 0, 4, UDim2.fromOffset(0,0) addCorner(raidMapScroll, 7) addStroke(raidMapScroll, THEME.border, 0.90)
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
			local lbl = mkLbl(row, UDim2.fromOffset(39,0), UDim2.new(1,-92,1,0), string.format("#%d %s", idx, (bDef and bDef.displayName) or bId), enabled and THEME.text or THEME.muted, 11, false, Enum.Font.GothamSemibold)
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			createPrimaryButton(row, "^", UDim2.new(1,-48,0,2), UDim2.fromOffset(21,20), THEME.card, function() if idx>1 then list[idx],list[idx-1]=list[idx-1],list[idx] if state.autoExecuteOnTeleport then saveConfig() end uiRefs.rebuildRaidMapListUI() end end).TextSize = 10
			createPrimaryButton(row, "v", UDim2.new(1,-24,0,2), UDim2.fromOffset(21,20), THEME.card, function() if idx<#list then list[idx],list[idx+1]=list[idx+1],list[idx] if state.autoExecuteOnTeleport then saveConfig() end uiRefs.rebuildRaidMapListUI() end end).TextSize = 10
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
    createToggleRow(rR, "Trocar Raid ao fechar/virar dia", UDim2.fromOffset(8,260), UDim2.new(1,-16,0,30), state.raidAutoRotate, THEME.green, function(v) state.raidAutoRotate=v saveConfig() end)
    createToggleRow(rR, "Repetir sem sair apos derrota", UDim2.fromOffset(8,296), UDim2.new(1,-16,0,30), state.raidRetryAfterDefeat, THEME.green, function(v) state.raidRetryAfterDefeat=v saveConfig() end)

	local boonsCard = createCard(bV, UDim2.fromOffset(0,0), UDim2.new(1,0,1,0))
	mkLbl(boonsCard, UDim2.fromOffset(10,6), UDim2.new(0.65,0,0,22), "Prioridade das cartas (#1 = maior)", THEME.muted, 11, false, Enum.Font.GothamSemibold)
	createDropdown({
		parent=boonsCard, title="Carta desejada", pos=UDim2.fromOffset(8,33),
		size=UDim2.new(1,-16,0,28), multi=false, stateKey="boonLabTargetId",
		getItems=function()
			local out={{label="Automatico (prioridades)",value=""}}
			for _, id in ipairs(getDefaultBoonPriority()) do
				local def = RaidRunConfig and RaidRunConfig.getBoon and RaidRunConfig.getBoon(id)
				table.insert(out,{label=(def and def.name) or tostring(id),value=id})
			end
			return out
		end,
		getDisplayText=function()
			local id=tostring(state.boonLabTargetId or "")
			if id=="" then return "Automatico" end
			local def=RaidRunConfig and RaidRunConfig.getBoon and RaidRunConfig.getBoon(id)
			return (def and def.name) or id
		end
	})
	createToggleRow(boonsCard,"Laboratorio: tentar carta fora das opcoes",UDim2.fromOffset(8,68),UDim2.new(1,-16,0,28),
		state.boonLabForceUnlisted,THEME.amber,function(v)
			state.boonLabForceUnlisted=v;saveConfig()
		end)
	local boonLabLbl=mkLbl(boonsCard,UDim2.fromOffset(10,102),UDim2.new(1,-20,0,23),state.boonLabStatus,THEME.muted,10,false,Enum.Font.GothamSemibold)
	boonLabLbl.TextTruncate=Enum.TextTruncate.AtEnd
	task.spawn(function()
		while state.running and boonLabLbl.Parent do
			boonLabLbl.Text=tostring(state.boonLabStatus or "")
			task.wait(0.4)
		end
	end)
	local boonScroll = Instance.new("ScrollingFrame", boonsCard)
	boonScroll.Position, boonScroll.Size, boonScroll.BackgroundColor3, boonScroll.BackgroundTransparency, boonScroll.BorderSizePixel, boonScroll.ScrollBarThickness, boonScroll.CanvasSize = UDim2.fromOffset(8,132), UDim2.new(1,-16,1,-140), THEME.bg, 0.36, 0, 4, UDim2.fromOffset(0,0) addCorner(boonScroll, 8) addStroke(boonScroll, THEME.border, 0.90)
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
        createToggleRow(twR, "Torre Elemental: usar time de Drop antes do resgate",
            UDim2.fromOffset(8,121), UDim2.new(1,-16,0,38), state.towerElementalDrop, THEME.accentSoft, function(v)
                state.towerElementalDrop=v
                state.towerElementalDropStatus = v and "Aguardando resultado da Torre Elemental" or "Desativado"
                saveConfig()
            end)
        createDropdown({parent=twL,title="Time de Drop",pos=UDim2.fromOffset(8,85),
            size=UDim2.new(1,-16,0,31),multi=false,stateKey="dropTeamIndex",
            getItems=dualTeamChoices,
            onToggle=function(v)state.dropTeamIndex=v;saveConfig()end,
            getDisplayText=function()
                local n=tonumber(state.dropTeamIndex) or 0
                return n>0 and ("Equipe "..n) or "Time manual"
            end})
        createPrimaryButton(twL,"Registrar time EQUIPADO como Drop",
            UDim2.fromOffset(8,126),UDim2.new(1,-16,0,32),THEME.accent,
            function() dualCapture("drop") end)
        local elementalStatus=mkLbl(twL,UDim2.fromOffset(10,172),UDim2.new(1,-20,0,90),
            "Aguardando Torre Elemental",THEME.muted,11,true,Enum.Font.GothamSemibold)
        task.spawn(function()
            while state.running and elementalStatus.Parent do
                elementalStatus.Text = "Torre Elemental: "..tostring(state.towerElementalDropStatus or "Aguardando")..
                    "\nTime de Drop: "..(dualSelectIds("drop") and "registrado" or "NAO registrado")..
                    "\nTorre Infinita: sem alteracoes"
                task.wait(1.0)
            end
        end)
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
		getItems=state._fn_getAbilitySlotChoices, isSelected=function(v) return state.abilitySlots[v]==true end,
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
		getItems=state._fn_getAbilitySlotChoices, isSelected=function(v) return state.shieldBreakSlots[v]==true end,
		onToggle=function(v) state.shieldBreakSlots[v]=not(state.shieldBreakSlots[v]==true) end,
		onSelectAll=function() for i=1,10 do state.shieldBreakSlots[i]=true end end, onClear=function() for i=1,10 do state.shieldBreakSlots[i]=false end end,
		getDisplayText=function() local t={} for i=1,10 do if state.shieldBreakSlots[i] then table.insert(t,tostring(i)) end end return #t==0 and "None" or (#t==10 and "All (1-10)" or table.concat(t,",")) end,
	})
	uiRefs.shieldBrokenDropdown = createDropdown({
		parent=scR, title="After Break", pos=UDim2.fromOffset(8,82), size=UDim2.new(1,-16,0,28), multi=true,
		getItems=state._fn_getAbilitySlotChoices, isSelected=function(v) return state.shieldBrokenSlots[v]==true end,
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
	createToggleRow(whL, "Auto Send Webhook (5m)", UDim2.fromOffset(8,8), UDim2.new(1,-16,0,30), state.webhookEnabled, THEME.green, function(v)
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
	mkLbl(whL, UDim2.fromOffset(10,180), UDim2.new(1,-20,1,-186), "Sends a 5m status report + instant Raid Drops embeds with items earned per raid.", THEME.muted, 11, true)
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
end

-- Live Refresh & Controls
local function updateLiveLabels()
	if state.updateAfkStats then state.updateAfkStats() end
    if uiRefs.infinityRefresh then pcall(uiRefs.infinityRefresh) end
	if not (mainFrame.Visible and contentRoot.Visible) then return end
	uiRefs.farmWorldDropdown.refresh() uiRefs.questMapDropdown.refresh() uiRefs.bossWorldDropdown.refresh() uiRefs.enemyDropdown.refresh()
	uiRefs.questlineDropdown.refresh() uiRefs.abilitySlotDropdown.refresh() uiRefs.shieldBreakDropdown.refresh() uiRefs.shieldBrokenDropdown.refresh() uiRefs.bannerDropdown.refresh() uiRefs.stopTargetDropdown.refresh() uiRefs.unitDrop.refresh() uiRefs.traitUnitDrop.refresh()
	if uiRefs.refreshTaskPriorityStatus then uiRefs.refreshTaskPriorityStatus() end
	if uiRefs.webhookStatusLbl then
		local remWh = math.max(0, (state.webhookInterval or 300) - (os.time() - (tonumber(state.lastWebhookUnix) or 0)))
		uiRefs.webhookStatusLbl.Text = string.format(
			"Auto Send (5m): %s\nNext Send: %s\nLast Status: %s\n\nIncludes:\n• Player, World & Gamemode\n• Gems, Gold, Raid Medals, Tokens\n• AFK Time & Farmed Totals",
			state.webhookEnabled and "ON" or "OFF",
			state.webhookEnabled and string.format("%d:%02d", math.floor(remWh / 60), remWh % 60) or "-",
			tostring(state.webhookLastStatus or "Ready")
		)
	end
	local objs = state._fn_parseQuestObjectives()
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
				local nm = state._fn_getChampionInfo(ch.id)
				local s1, s2, s3 = state._fn_getChampStatGrades(ch)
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
				local nm = state._fn_getChampionInfo(ch.id)
				local t1 = tostring(state._fn_getChampTrait(ch, 1) or "None")
				local t2 = tostring(state._fn_getChampTrait(ch, 2) or "None")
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
local function b4nSetMinimized(value)
    minimized = value == true
    closeActiveDropdown()
    -- The whole window is hidden; only the draggable B4N logo remains.
    mainFrame.Visible = not minimized
    mobileToggleBtn.Visible = minimized
end
-- Called by repeated Execute clicks: show the existing window without restarting any task.
b4nBootEnv.__ACX_SHOW_PANEL = function()
    if not state.running or not screenGui or not screenGui.Parent then return false end
    screenGui.Enabled = true
    screenGui.DisplayOrder = 100000
    mainFrame.AnchorPoint = Vector2.new(0.5,0.5)
    mainFrame.Position = UDim2.fromScale(0.5,0.5)
    b4nSetMinimized(false)
    return mainFrame.Visible and screenGui.Enabled
end
minBtn.MouseButton1Click:Connect(function()
    b4nSetMinimized(true)
end)
glassBtn.MouseButton1Click:Connect(function()
	highGlass = not highGlass
	uiTween(mainFrame, 0.16, { BackgroundTransparency = highGlass and 0.30 or 0.16 })
	uiTween(sidebar, 0.16, { BackgroundTransparency = highGlass and 0.42 or 0.28 })
end)
local function shutdownHub(shouldRetreat)
    b4nFpsShutdown()
    -- Explicit close is permanent across teleport until the user runs B4N again.
    -- Persist selected task settings BEFORE clearing runtime-only flags.
    state.autoExecuteOnTeleport = false
    local saved, saveErr = saveConfig()
    if not saved then warn("[B4N HUB] Nao salvou cancelamento de autoexecucao:", tostring(saveErr)) end
    local env = (getgenv and getgenv()) or _G
    env.__B4N_TP_KEY = nil
    env.__ACX_SHOW_PANEL = nil
    env.__B4N_HUB_BOOT_AT = nil
	closeActiveDropdown() state.running=false state.autoFarm=false state.fullAutoQuest=false state.autoGetQuests=false
	state.autoBoss=false state.autoSummon=false state.autoTraitReroll=false state.autoStatReroll=false state.autoEquipBestBase=false state.autoRaid=false state.autoStage=false state.autoTower=false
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
        b4nSetMinimized(not minimized)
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
            local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
            local oldX = pPos.X.Scale * viewport.X + pPos.X.Offset
            local oldY = pPos.Y.Scale * viewport.Y + pPos.Y.Offset
            local x = math.clamp(oldX + d.X, 0, math.max(0, viewport.X - mobileToggleBtn.AbsoluteSize.X))
            local y = math.clamp(oldY + d.Y, 0, math.max(0, viewport.Y - mobileToggleBtn.AbsoluteSize.Y))
            mobileToggleBtn.Position = UDim2.fromOffset(x, y)
		end
	end))
	table.insert(state.connections, UserInputService.InputEnded:Connect(function(i)
		if pDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			pDrag = false
            if not pMoved then b4nSetMinimized(false) end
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
            local now=os.time()
            if type(state.giftAnnouncementWorlds)~="table" then
                state.giftAnnouncementWorlds={}
            end
            local function announce(id)
                if type(id)=="string" and id~="" then
                    state.giftAnnouncementWorlds[id]=now+210
                    state.christmasGiftArea=id
                end
            end
            if type(areaId)=="table" then
                announce(areaId.worldId or areaId.areaId or areaId.world)
                local list=areaId.worlds or areaId.areas or areaId.worldIds or areaId
                if type(list)=="table" then
                    for key,value in pairs(list) do
                        if type(value)=="string" then announce(value)
                        elseif value==true and type(key)=="string" then announce(key) end
                    end
                end
            else
                announce(areaId)
            end
            state.giftLastSpawnUnix=now
            state.giftEventPending=true
            state.giftActiveTickUnix=math.floor(now/1800)*1800
            state.giftBusyUntilUnix=now+210
			state.lastChristmasGiftCheck = 0
		end))
	end
end

-- Fast Loop
function state.fastStep()
	if not state.running then return end
	if state.restoreIdentity then state.restoreIdentity() end
	if state.skipAnimation and state.autoSummon then state._fn_dismissBannerCutsceneOverlay() end
    -- Fast loop must not dismiss the Elemental Tower rewards before team switch.
    local holdElementalPopup = state.towerElementalDrop == true
        and state.towerId == "elemental"
        and (workspace:GetAttribute("GamemodeId") or "") == "tower"
        and state.pendingTowerResult ~= nil
        and not state.elementalTowerClaimComplete
    if state.towerAutoClaim and not holdElementalPopup then
        state.dismissResourcesGetPopup(statusBadge)
    end
	if state.autoSummon and (os.clock() - state.lastSummonTime) >= state.summonDelay then state.lastSummonTime = os.clock() state._fn_runOneSummon(statusBadge) end
	if state.autoTraitReroll and not state._traitBusy and (os.clock() - state.lastTraitTime) >= 0.18 then
		state.lastTraitTime = os.clock()
		state._traitBusy = true
		task.spawn(function() pcall(state._fn_runTraitRerollStep, statusBadge) state._traitBusy = false end)
	end
	if state.autoStatReroll and not state._statBusy and (os.clock() - state.lastStatTime) >= 0.25 then
		state.lastStatTime = os.clock()
		state._statBusy = true
		task.spawn(function() pcall(state._fn_runStatRerollStep, statusBadge) state._statBusy = false end)
	end
	if state.autoEquipBestBase and (os.clock() - state.lastEquipCheck) >= 3.0 then state.lastEquipCheck = os.clock() state._fn_equipBestBaseStatsAction(statusBadge, true) end
	if state.autoBuyMerchants and (os.clock() - state.lastMerchantCheck) >= 5.0 then state.lastMerchantCheck = os.clock() state._fn_runAutoBuyMerchants(statusBadge, false) end
	if state.autoClaimRewards and (os.clock() - state.lastRewardCheck) >= 6.0 then state.lastRewardCheck = os.clock() state._fn_runAutoClaimRewards(statusBadge, false) end
end
task.spawn(function()
	while state.running do
		local okF, errF = xpcall(state.fastStep, debug.traceback)
		if not okF then warn("[ACX FastLoop]", errF) task.wait(0.5) end
		task.wait((state.autoSummon or state.autoTraitReroll or state.autoStatReroll) and 0.05 or 0.25)
	end
end)

-- Main Gameplay Loop
local lastUiRefresh = 0
function state.mainStep()
	if not state.running then return end
	if state.restoreIdentity then state.restoreIdentity() end
	if (os.clock() - lastUiRefresh) >= 1.2 then lastUiRefresh = os.clock() updateLiveLabels() end
	if state.webhookEnabled and not state.webhookSending and type(state.webhookUrl) == "string" and state.webhookUrl:match("^https?://") and (os.time() - (tonumber(state.lastWebhookUnix) or 0)) >= (state.webhookInterval or 300) then
		state.lastWebhookUnix = os.time()
		task.spawn(function() state.sendDiscordWebhook(false) end)
	end
	if state.autoClaimFinishedQuests and (os.clock() - state.lastClaimQuestCheck) >= 2.0 then
		state.lastClaimQuestCheck = os.clock()
		state._fn_autoClaimFinishedQuestsAction()
	end
	local gm = workspace:GetAttribute("GamemodeId") or "overworld"
    if state.infinityFarmEnabled and state.infinityStep then
        state.infinityStep(statusBadge)
        if state.infinityPhase~=state.infinityLastLoggedPhase then
            state.infinityLastLoggedPhase=state.infinityPhase
            local line=os.date("%Y-%m-%d %H:%M:%S").." | "..tostring(state.infinityPhase)..
                " | "..tostring(state.infinityStatus)
            if type(state.infinityTrace)~="table" then state.infinityTrace={} end
            table.insert(state.infinityTrace,line)
            while #state.infinityTrace>120 do table.remove(state.infinityTrace,1) end
            warn("[B4N Infinity] "..line)
            if type(writefile)=="function" then
                pcall(writefile,"B4N_InfinityFarm_beta24.txt",table.concat(state.infinityTrace,"\n"))
            end
        end
    end
    if gm=="overworld" and state.spiritWatchStep then state.spiritWatchStep() end
    -- Block Auto Farm while collecting the Spirit chest with the Drop team.
    if gm=="overworld" and state.spiritDropBusy then return end
    -- The Spirit Drop collector never leaves the wrong formation running.
    -- Retry recovery before any new raid or overworld combat activity.
    if gm=="overworld" and state.spiritDropRestorePending then
        local ok,why
        if state.infinityFarmEnabled and state.infinityTeamSwitch then
            ok,why=state.infinityTeamSwitch(state.spiritDropRestorePending,"recuperar Spirit",2)
        else
            ok,why=dualSwitch(state.spiritDropRestorePending)
        end
        if ok and dualSame(dualCurrent(),state.spiritDropRestorePending) then
            state.spiritDropRestorePending=nil
            state.spiritDropStatus="Combate restaurado apos coleta Spirit User"
        else
            state.spiritDropStatus="Recuperando time de Combate: "..tostring(why)
            if statusBadge then pcall(function()statusBadge.Text="  [Spirit] Restaurando time de Combate"end)end
            return
        end
    end
    if gm=="raid" and state.autoRaid and (tonumber(state.giftRaidRunStartUnix) or 0)==0 then
        state.giftRaidRunStartUnix=os.time()
        state.giftRaidMeasured=false
        saveConfig()
    end
    if state.autoChristmasGifts and state.giftDetectDue then state.giftDetectDue() end
	if state.autoRaid or state.autoStage or state.autoTower or state.autoChristmasGifts
        or (state.fullAutoQuest and state.includeStageQuests) then
        stepAutoRaidAndStage(statusBadge)
    end
    if gm=="overworld" and state.infinityFarmEnabled
        and (state.giftEventPending or state.giftBusy) then return end
    if gm=="overworld" and state.infinityFarmEnabled
        and (state.infinitySpiritChestHold or state.infinityPhase=="COLETA SPIRIT"
            or state.infinityPhase=="RESTAURANDO" or state.infinityPhase=="VIAGEM"
            or state.infinityPhase=="MAPA") then return end
	if not state.running then return end
	if state.restoreIdentity then state.restoreIdentity() end
			if gm == "overworld" then
				if state.syncRaidCooldown then state.syncRaidCooldown(true) end
				local topTask = state.getActivePriorityTask and state.getActivePriorityTask() or nil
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
						else
							uiRefs.raidCooldownLbl.Text = "Raid Status: Ready"
							uiRefs.raidCooldownLbl.TextColor3 = THEME.muted
						end
					end)
				end
                -- Christmas collection is coordinated by giftDoCycle before Raid launch.
                -- Never collect directly here or the two automations will fight.

				if allowOther and state.autoOpenChests and not state.isDoingBossRun and not state.isDoingQuestAction
                    and not (state.autoFarm and state.spiritUserDropTeam and state.lastMiniBossTarget)
                    and (os.clock() - state.lastChestCheck) >= 2.5 then
					state.lastChestCheck = os.clock() openEligibleChests(resolveWorldName(state.farmWorld), state.openKeyChests, statusBadge)
				end
				if topTask == "autoBoss" and state.autoBoss and not state.isDoingBossRun and not state.isDoingQuestAction and os.clock() >= state.bossCooldownEnd then
					state._fn_runOverworldBossCycle(statusBadge)
				end
				if allowOther and state.autoGetQuests and not state.isDoingQuestAction and not state.isDoingBossRun and (os.clock() - state.lastQuestCheck) >= state.questCheckInterval then
					state.lastQuestCheck = os.clock() state._fn_runAutoGetQuests(statusBadge)
				end
			end
			local activeTaskNow = (gm == "overworld" and state.getActivePriorityTask) and state.getActivePriorityTask() or nil
			if gm == "overworld" and (activeTaskNow == "autoFarm" or activeTaskNow == "fullAutoQuest") and (not ((state.autoRaid and (state.raidCooldownEnd or 0) > os.clock()) and state.raidWaitFallbackFarm == false)) and (state.autoFarm or state.fullAutoQuest) and not state.isDoingQuestAction and not state.isDoingBossRun then
				local char, _, hrp = getCharacterParts()
				if char and hrp then
					local activeQKws, activeQWorld, allowAnyMob, skipCombat = nil, nil, false, false
					if state.fullAutoQuest then
						local objs = state._fn_parseQuestObjectives()
						if #objs == 0 then statusBadge.Text="  No active quest, talking to NPC..." state._fn_runAutoGetQuests(statusBadge) skipCombat = true
						else
							for _, o in ipairs(objs) do if o.kind=="turn_in" and state._fn_executeFullQuestObjective(o, statusBadge) then skipCombat=true break end end
							if not skipCombat then for _, o in ipairs(objs) do if o.kind~="combat" and o.kind~="turn_in" and (o.kind~="stage" or (state.includeStageQuests and not (o.text:lower():find("raid") and not state.autoRaid))) and state._fn_executeFullQuestObjective(o, statusBadge) then skipCombat=true break end end end
							if not skipCombat then
								for _, o in ipairs(objs) do if o.kind=="combat" or o.kind=="boss" or o.kind=="flag" then local m,_,_,cf = state._fn_getBestTarget(hrp.Position, o.keywords, false) if m or cf then activeQKws=o.keywords activeQWorld=o.worldId break end end end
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
							local bossWorld = state._fn_getLiveBossCampWorld()
							if (not bossWorld) and state.huntingMiniBossWorld and state.lastMiniBossTarget then
								local huntW = state.huntingMiniBossWorld
								statusBadge.Text = "  Spirit User derrotado: verificando coletor de Drop..."
                                -- The dedicated beta16 death watcher owns the
                                -- chest and switching; no duplicate collection.
                                -- Do not farm with the Drop team if restoration failed.
                                if state.spiritDropRestorePending then return end
								state.updateSpiritUserRespawnFromMarkers()
								if not state.spiritUserRespawnAt then state.spiritUserRespawnAt = os.time() + 120 end
								state.huntingMiniBossWorld = nil
								state.lastMiniBossTarget = nil
							end
							if (not state.infinityFarmEnabled) and (not bossWorld) and state.prioritizeOverworldBoss and state.autoWorldTravel and wn ~= "city" and (not state.spiritUserRespawnAt or os.time() >= state.spiritUserRespawnAt) and (os.clock() - (state.lastSpiritCheckAt or 0)) >= 15 then
								state.lastSpiritCheckAt = os.clock()
								statusBadge.Text = "  Checking Spirit User in Curse City..."
								ensureWorldTravel("city", statusBadge)
								task.wait(0.6)
								state.updateSpiritUserRespawnFromMarkers()
								bossWorld = state._fn_getLiveBossCampWorld()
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
                        -- An older target may still be alive and cached. Clear it
                        -- immediately when the Infinity gem blacklist applies.
                        if state.infinityFarmEnabled and state.infinityPhase=="GEMAS"
                            and target and state.infinityIsGemTargetEligible
                            and not state.infinityIsGemTargetEligible(target) then
                            if state.infinityLastBlockedTarget~=target then
                                state.infinityLastBlockedTarget=target
                                retreatUnits()
                            end
                            target=nil
                            state.currentTarget=nil
                            state.clickedTarget=nil
                            cancelActiveTween()
                        end
						local liveMiniBoss = nil
						if (state.prioritizeOverworldBoss or state.hopForMiniBoss) and state.autoFarm and not state.fullAutoQuest then
							liveMiniBoss = state._fn_findLiveOverworldCampBoss(wn)
							if liveMiniBoss then
								state.sawMiniBossAt = os.clock()
								state.lastMiniBossTarget = liveMiniBoss
                                if state.spiritWatchArm then state.spiritWatchArm(liveMiniBoss,"Auto Farm") end
                                local bossPart=liveMiniBoss:FindFirstChild("HumanoidRootPart") or liveMiniBoss.PrimaryPart
                                if bossPart then state.spiritLastBossPosition=bossPart.Position end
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
										-- Do not claim Spirit chest with combat formation before Drop swap.
                                        if not state.spiritUserDropTeam then
                                            openEligibleChests(wn,state.openKeyChests,statusBadge)
                                        end
										if hopToNextPublicServer(statusBadge) then skipCombat = true end
									end
								end
							end
						end
						local hostilesNow, _, _, sealedHostiles = scanEcsUnits()
						local hasEcsHostiles = next(hostilesNow) ~= nil
						local targetValid = isEnemyAlive(target) and not sealedHostiles[target] and (not hasEcsHostiles or hostilesNow[target] ~= nil)
                        if state.infinityFarmEnabled and state.infinityPhase=="GEMAS"
                            and state.infinityIsGemTargetEligible
                            and not state.infinityIsGemTargetEligible(target) then
                            targetValid=false
                        end
						if not skipCombat and not targetValid then
							state.currentTarget = nil state.clickedTarget = nil
							target, _, isQ, campF = state._fn_getBestTarget(hrp.Position, activeQKws, (not state.fullAutoQuest) or state.autoFarm or allowAnyMob)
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
                                    -- Send normal EngagePack focus before the player's instant
                                    -- teleport; this starts the team's response earlier.
                                    -- Champion positions remain owned by the game's systems.
                                    if state.infinityFarmEnabled and state.infinityPhase=="GEMAS"
                                        and state.infinitySyncTeamOnTeleport~=false
                                        and state.moveMode=="Instant"
                                        and os.clock()-(state.infinityLastPreEngageAt or 0)>=0.30 then
                                        state.infinityLastPreEngageAt=os.clock()
                                        state.infinityPreEngageCount=(state.infinityPreEngageCount or 0)+1
                                        state._fn_engageEnemyModel(target,tH)
                                    end
									statusBadge.Text = string.format("  %sMoving: %s (%.1f)", isQ and "[Quest] " or "", target.Name, dist)
									moveToCFrame(hrp, goalCF, false)
									if dist <= state.engageRange or state.moveMode == "Instant" then
										cancelActiveTween()
										state._fn_engageEnemyModel(target, tH)
										state.clickedTarget = target
									elseif dist <= 100 then
										state._fn_engageEnemyModel(target, tH)
									end
								else
									statusBadge.Text = string.format("  Waiting for %s to die...", target.Name)
									state._fn_engageEnemyModel(target, tH)
									if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() state._fn_useChampionAbilities() end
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
-- B4N HUB v0.9: actual Raid Pro workspace, not just a recolored legacy UI.
local function b4nShowPage(key)
    closeActiveDropdown()
    state.activeTab = key
    for name, page in pairs(pages) do page.Visible = name == key end
    for name, btn in pairs(tabButtons) do
        local selected = name == key
        btn.BackgroundColor3 = selected and THEME.accent or THEME.control
        btn.BackgroundTransparency = selected and 0.06 or 0.70
        btn.TextColor3 = selected and THEME.text or THEME.muted
        btn.Font = selected and Enum.Font.GothamBold or Enum.Font.GothamSemibold
    end
    saveConfig()
end
local function b4nNewPanel(parent, title, x, y, w, h)
    local p = Instance.new("Frame")
    -- x/w are UDim2, whose components are X.Scale and X.Offset.
    -- v0.9 incorrectly read x.Scale / w.Scale and aborted UI rendering.
    p.Position = UDim2.new(x.X.Scale, x.X.Offset, 0, y)
    p.Size = UDim2.new(w.X.Scale, w.X.Offset, 0, h)
    p.BackgroundColor3 = Color3.fromRGB(25, 19, 38)
    p.BackgroundTransparency = 0.02
    p.BorderSizePixel = 0
    p.Parent = parent
    addCorner(p, 13) addStroke(p, THEME.accentSoft, 0.68)
    local head = Instance.new("Frame",p)
    head.Size = UDim2.new(1,0,0,40)
    head.BackgroundColor3 = Color3.fromRGB(40, 22, 64)
    head.BackgroundTransparency = 0.05
    head.BorderSizePixel = 0
    addCorner(head, 12)
    mkLbl(head,UDim2.fromOffset(13,0),UDim2.new(1,-25,1,0),title,THEME.text,14,false,Enum.Font.GothamBold)
    local divider = Instance.new("Frame",p)
    divider.Position = UDim2.fromOffset(0,40)
    divider.Size = UDim2.new(1,0,0,1)
    divider.BorderSizePixel=0
    divider.BackgroundColor3=THEME.accent
    divider.BackgroundTransparency=0.76
    return p
end
local function b4nText(parent,text,x,y,w,h,size,color,font)
    return mkLbl(parent,UDim2.fromOffset(x,y),UDim2.new(1,-w,0,h),text,color or THEME.text,size or 11,false,font or Enum.Font.GothamSemibold)
end
local function b4nDrop(parent,title,y,key,itemsFn,displayFn)
    return createDropdown({
        parent=parent,title=title,pos=UDim2.fromOffset(12,y),
        size=UDim2.new(1,-24,0,34),multi=false,stateKey=key,
        getItems=itemsFn,getDisplayText=displayFn,
        onToggle=function(value) state[key]=value saveConfig() end,
    })
end
local b4nRaidUiOkay, b4nRaidUiError = pcall(function()
do
    local root = pages.RaidPro
    local canvas = Instance.new("ScrollingFrame",root)
    canvas.Name = "B4N_RaidPro"
    canvas.Size = UDim2.new(1,0,1,0)
    canvas.BackgroundTransparency=1
    canvas.ScrollBarThickness=3
    canvas.CanvasSize=UDim2.fromOffset(0,1005)
    local hero=Instance.new("Frame",canvas)
    hero.Position,hero.Size=UDim2.fromOffset(0,0),UDim2.new(1,-4,0,85)
    hero.BackgroundColor3=Color3.fromRGB(29,16,51)
    hero.BackgroundTransparency=0
    hero.BorderSizePixel=0
    addCorner(hero,12) addStroke(hero,THEME.accentSoft,0.57)
    b4nText(hero,"RAIDS  /  CENTRO DE CONTROLE",17,10,35,29,19,THEME.text,Enum.Font.GothamBold)
    b4nText(hero,"Automatize as Raids, organize os times e acompanhe o ciclo.",17,46,35,22,11,THEME.muted)
    local left=b4nNewPanel(canvas,"AUTO RAID",UDim2.new(0,0,0,0),96,UDim2.new(.5,-8,0,0),400)
    local right=b4nNewPanel(canvas,"EQUIPE DE DROP",UDim2.new(.5,6,0,0),96,UDim2.new(.5,-10,0,0),400)
    local raidStatus=mkLbl(left,UDim2.fromOffset(16,48),UDim2.new(1,-32,0,26),"Raid: aguardando",THEME.accentSoft,12,false,Enum.Font.GothamBold)
    local toggleRaid=createToggleRow(left,"Auto Raid",UDim2.fromOffset(12,81),UDim2.new(1,-24,0,36),state.autoRaid,THEME.accentSoft,function(v)
        state.autoRaid=v
        if v then state.raidLastStopReason=nil end
        saveConfig()
    end)
    local lastRaidToggleValue=state.autoRaid
    b4nDrop(left,"Raid",124,"raidBaseId",getRaidChoices,function()
        if state.raidBaseId=="offered" then return "Raid do dia (automatica)" end
        local base=RaidRunConfig and RaidRunConfig.getBase and RaidRunConfig.getBase(state.raidBaseId)
        return base and base.displayName or tostring(state.raidBaseId)
    end)
    b4nDrop(left,"Tier",164,"raidTier",getRaidTierChoices,function()
        return "Tier "..tostring(state.raidTier)
    end)
    b4nDrop(left,"Depois de vencer",204,"afterMatchVote",function() return CHOICES.AFTER_MATCH_VOTE end,function()
        return state.afterMatchVote=="retry" and "Repetir Raid" or state.afterMatchVote=="next" and "Proxima fase" or tostring(state.afterMatchVote)
    end)
    createToggleRow(left,"Iniciar lobby automaticamente",UDim2.fromOffset(12,250),UDim2.new(1,-24,0,33),state.raidAutoStart,THEME.accent,function(v)state.raidAutoStart=v;saveConfig()end)
    createToggleRow(left,"Abrir baus da Raid",UDim2.fromOffset(12,291),UDim2.new(1,-24,0,33),state.autoOpenChests,THEME.accent,function(v)state.autoOpenChests=v;state.autoOpenChest=v;saveConfig()end)
    createPrimaryButton(left,"Configuracoes avancadas da Raid",UDim2.fromOffset(12,342),UDim2.new(1,-24,0,43),THEME.control,function()
        b4nShowPage("Raids")
    end)

    local dropStatus=mkLbl(right,UDim2.fromOffset(15,46),UDim2.new(1,-28,0,26),"Selecione os dois times",THEME.muted,11,false,Enum.Font.GothamSemibold)
    b4nDrop(right,"Equipe de Combate",77,"combatTeamIndex",dualTeamChoices,function()
        return (tonumber(state.combatTeamIndex) or 0)>0 and ("Equipe "..state.combatTeamIndex) or "Manual"
    end)
    b4nDrop(right,"Equipe de Drop",119,"dropTeamIndex",dualTeamChoices,function()
        return (tonumber(state.dropTeamIndex) or 0)>0 and ("Equipe "..state.dropTeamIndex) or "Manual"
    end)
    createToggleRow(right,"Trocar para o time de drop antes do bau",UDim2.fromOffset(12,168),UDim2.new(1,-24,0,34),
        state.dualTeamRaid,THEME.accentSoft,function(v)state.dualTeamRaid=v;saveConfig()end)
    createPrimaryButton(right,"Registrar time equipado como COMBATE",
        UDim2.fromOffset(12,211),UDim2.new(1,-24,0,32),THEME.control,function()dualCapture("combat")end)
    createPrimaryButton(right,"Registrar time equipado como DROP",
        UDim2.fromOffset(12,252),UDim2.new(1,-24,0,32),THEME.control,function()dualCapture("drop")end)
    local teamHint=mkLbl(right,UDim2.fromOffset(13,293),UDim2.new(1,-26,0,87),
        "1. Selecione Equipe 2, equipe-a no jogo e registre COMBATE.\n2. Equipe a 3 e registre DROP.\nO time e restaurado apos abrir o bau.",
        THEME.muted,11,true,Enum.Font.GothamSemibold)

    local stats=b4nNewPanel(canvas,"STATUS DA RAID",UDim2.new(0,0,0,0),509,UDim2.new(.5,-8,0,0),183)
    local statusInfo=mkLbl(stats,UDim2.fromOffset(16,52),UDim2.new(1,-32,0,117),"",THEME.text,12,true)
    local optim=b4nNewPanel(canvas,"BOOST FPS / OTIMIZACAO",UDim2.new(.5,6,0,0),509,UDim2.new(.5,-10,0,0),183)
    mkLbl(optim,UDim2.fromOffset(15,53),UDim2.new(1,-30,0,44),
        "Perfis Low, Medium, Hard e Potato.\nTexturas, sombras, particulas e efeitos.",
        THEME.muted,11,true)
    createPrimaryButton(optim,"Abrir Boost FPS",UDim2.fromOffset(14,119),UDim2.new(1,-28,0,43),
        THEME.accent,function()b4nShowPage("Boost")end)
    local towerPanel=b4nNewPanel(canvas,"TORRE ELEMENTAL  /  TIME DE DROP",
        UDim2.new(0,0,0,0),707,UDim2.new(1,-5,0,0),120)
    mkLbl(towerPanel,UDim2.fromOffset(16,46),UDim2.new(1,-32,0,24),
        "Usa a equipe de Drop registrada antes do resgate; nao interfere na Torre Infinita.",THEME.muted,11,false)
    createPrimaryButton(towerPanel,"Configurar Torre Elemental",
        UDim2.fromOffset(15,74),UDim2.new(1,-30,0,34),THEME.accent,
        function()
            if state.openTowerSettings then state.openTowerSettings() end
            b4nShowPage("Raids")
        end)
    local future=b4nNewPanel(canvas,"MELHOR TIME INTELIGENTE  /  EM BREVE",
        UDim2.new(0,0,0,0),839,UDim2.new(1,-5,0,0),105)
    mkLbl(future,UDim2.fromOffset(16,50),UDim2.new(1,-32,0,41),
        "Planejado: otimizar dano por Raid com vanguarda e cura obrigatorias.\nA logica sera implementada em outra etapa.",
        THEME.muted,12,true)
    task.spawn(function()
        while state.running and canvas.Parent do
            if lastRaidToggleValue ~= state.autoRaid then
                toggleRaid.setValue(state.autoRaid)
                lastRaidToggleValue = state.autoRaid
            end
            if uiRefs.raidLegacyToggleBtn then
                local b=uiRefs.raidLegacyToggleBtn
                b.Text="Auto Raid: "..(state.autoRaid and "ON" or "OFF")
                b.BackgroundColor3=state.autoRaid and THEME.green or THEME.red
            end
            raidStatus.Text=state.autoRaid and "STATUS: RAID AUTOMATICA ATIVA" or (state.raidLastStopReason and ("PARADA: "..state.raidLastStopReason) or "STATUS: RAID DESLIGADA")
            local c=dualSelectIds("combat")
            local d=dualSelectIds("drop")
            dropStatus.Text=(c and "Combate OK" or "Combate nao configurado")..
                "  |  "..(d and "Drop OK" or "Drop nao configurado")
            local rem=math.max(0,math.floor((state.raidCooldownEnd or 0)-os.clock()))
            local giftSecs=state.getGiftEta and state.getGiftEta() or 0
            local avg=state.getGiftEstimatedRaidTime and state.getGiftEstimatedRaidTime() or 360
            statusInfo.Text="Raid: "..(state.autoRaid and "Ativa" or "Desligada")..
                "\nTier: "..tostring(state.raidTier).."  |  Cooldown: "..(rem>0 and (tostring(rem).."s") or "Pronta")..
                "\nDuracao estimada: "..tostring(math.floor(avg)).."s"..
                "\nNatal: "..string.format("%02d:%02d",math.floor(giftSecs/60),giftSecs%60)..
                (state.giftShouldHoldRaid and state.giftShouldHoldRaid() and " (RESERVADO)" or "")..
                "\nDrop: "..(state.dualTeamRaid and "Ativo" or "Inativo")
            task.wait(0.8)
        end
    end)
end
end)
if not b4nRaidUiOkay then
    warn("[B4N HUB] Erro ao montar a tela Raids Pro:", tostring(b4nRaidUiError))
    local fallback = Instance.new("TextButton", pages.RaidPro)
    fallback.Name = "B4N_RaidFallback"
    fallback.Position = UDim2.fromOffset(18,16)
    fallback.Size = UDim2.new(1,-36,0,68)
    fallback.BackgroundColor3 = THEME.accent
    fallback.Text = "RAID PRO: erro na interface. Clique para abrir Raid Avancada."
    fallback.TextColor3 = THEME.text
    fallback.Font = Enum.Font.GothamBold
    fallback.TextSize = 13
    addCorner(fallback,12)
    fallback.MouseButton1Click:Connect(function() b4nShowPage("Raids") end)
end

-- Dedicated Boost FPS page with real reversible Roblox rendering controls.
local b4nBoostUiOkay, b4nBoostUiError = pcall(function()
do
    local parent=pages.Boost
    local canvas=Instance.new("ScrollingFrame",parent)
    canvas.Name="B4N_BoostFPS"
    canvas.Size=UDim2.new(1,0,1,0)
    canvas.BackgroundTransparency=1
    canvas.ScrollBarThickness=3
    canvas.CanvasSize=UDim2.fromOffset(0,960)
    local hero=b4nNewPanel(canvas,"BOOST FPS  /  CENTRAL DE OTIMIZACAO",
        UDim2.new(0,0,0,0),0,UDim2.new(1,-5,0,0),104)
    mkLbl(hero,UDim2.fromOffset(16,48),UDim2.new(1,-32,0,42),
        "Otimizacao visual local e reversivel. Ideal para PCs fracos.\nNao altera rede, servidores, drops nem hitboxes.",
        THEME.muted,11,true)
    local modes=b4nNewPanel(canvas,"ESCOLHA UM PERFIL",UDim2.new(0,0,0,0),117,UDim2.new(1,-5,0,0),151)
    local presets={{"Desligado","Off"},{"Low","Low"},{"Medium","Medium"},{"Hard","Hard"},{"POTATO","Potato"}}
    local activeLbl=mkLbl(modes,UDim2.fromOffset(12,48),UDim2.new(1,-24,0,21),
        "Perfil ativo: "..tostring(state.fpsPreset),THEME.accentSoft,12,false,Enum.Font.GothamBold)
    local references={}
    for i,entry in ipairs(presets) do
        createPrimaryButton(modes,entry[1],UDim2.new((i-1)/5,8,0,83),
            UDim2.new(0.2,-16,0,50),entry[2]=="Potato" and THEME.accent or THEME.control,
            function()
                b4nFpsPreset(entry[2])
                for key,ref in pairs(references) do ref.setValue(state[key] == true) end
                activeLbl.Text="Perfil ativo: "..entry[1]
            end)
    end
    local effects=b4nNewPanel(canvas,"CONTROLES INDIVIDUAIS",UDim2.new(0,0,0,0),282,UDim2.new(1,-5,0,0),440)
    local controls={
        {"Remover texturas e decals","fpsTextures"},
        {"Desativar sombras","fpsShadows"},
        {"Remover particulas, trails e beams","fpsParticles"},
        {"Desativar efeitos de pos-processamento","fpsPostFX"},
        {"Simplificar materiais para Plastic","fpsMaterials"}
    }
    for i,row in ipairs(controls) do
        references[row[2]]=createToggleRow(effects,row[1],
            UDim2.fromOffset(13,44+(i-1)*47),UDim2.new(1,-26,0,39),
            state[row[2]],THEME.accentSoft,function(value)
                b4nFpsSetFlag(row[2],value)
                activeLbl.Text="Perfil ativo: Personalizado"
            end)
    end
    local black=createToggleRow(effects,"Tela preta no farm (3D desligado)",
        UDim2.fromOffset(13,44+5*47),UDim2.new(1,-26,0,39),
        state.afkBlackScreen,THEME.accentSoft,function(value)
            state.afkBlackScreen=value
            if state.applyAfkBlackScreen then state.applyAfkBlackScreen(value) end
            saveConfig()
        end)
    mkLbl(effects,UDim2.fromOffset(16,340),UDim2.new(1,-32,0,58),
        "Ceu cinza e distancia de grama: FastFlags permitidas no cliente.\nValem somente apos reiniciar o Roblox.",
        THEME.muted,11,true)
    effects.Size=UDim2.new(1,-5,0,440)
    local footer=b4nNewPanel(canvas,"RESTAURACAO E STATUS",UDim2.new(0,0,0,0),734,UDim2.new(1,-5,0,0),194)
    local status=mkLbl(footer,UDim2.fromOffset(15,47),UDim2.new(1,-30,0,35),
        tostring(state.fpsStatus),THEME.muted,12,true)
    createToggleRow(footer,"Exibir medidor de FPS flutuante",
        UDim2.fromOffset(15,86),UDim2.new(1,-30,0,31),state.fpsHudEnabled,THEME.accentSoft,
        function(v)
            state.fpsHudEnabled=v
            if state.fpsHud then state.fpsHud.Visible=v end
            saveConfig()
        end)
    createPrimaryButton(footer,"RESTAURAR GRAFICOS",UDim2.fromOffset(15,137),UDim2.new(1,-30,0,43),
        THEME.accent,function()
            b4nFpsPreset("Off")
            for key,ref in pairs(references) do ref.setValue(false) end
            state.afkBlackScreen = false
            if state.applyAfkBlackScreen then state.applyAfkBlackScreen(false) end
            black.setValue(false)
            saveConfig()
            activeLbl.Text="Perfil ativo: Desligado"
        end)
    task.spawn(function()
        while state.running and canvas.Parent do
            status.Text=tostring(state.fpsStatus)
            task.wait(0.9)
        end
    end)
end
end)
if not b4nBoostUiOkay then
    warn("[B4N HUB] Erro ao montar a tela de Otimizacao:", tostring(b4nBoostUiError))
    local fallback=mkLbl(pages.Boost,UDim2.fromOffset(16,16),UDim2.new(1,-32,0,60),
        "Falha ao carregar o Boost FPS. Os controles antigos continuam disponiveis em Configuracoes > AFK.",
        THEME.amber,13,true,Enum.Font.GothamBold)
end

-- B4N HUB v0.6: Home dashboard powered by the existing state and game snapshot.
do
    local home = pages.Inicio
    local hero = Instance.new("Frame", home)
    hero.Position, hero.Size = UDim2.fromOffset(0,0), UDim2.new(1,0,0,102)
    hero.BackgroundColor3, hero.BackgroundTransparency, hero.BorderSizePixel = THEME.sidebar, 0.04, 0
    addCorner(hero, 13) addStroke(hero, THEME.accentSoft, 0.64)
    local heroTitle = mkLbl(hero, UDim2.fromOffset(19,13), UDim2.new(1,-36,0,31), "B4N HUB  |  Painel de Controle",
        THEME.text, 19, false, Enum.Font.GothamBold)
    mkLbl(hero, UDim2.fromOffset(19,47), UDim2.new(1,-36,0,25),
        "Automacao de Raids, farm, equipes e recompensas.", THEME.muted, 12, false)
    mkLbl(hero, UDim2.fromOffset(19,78), UDim2.new(1,-36,0,14),
        "TODAS AS ESTATISTICAS ABAIXO SAO LIDAS DO JOGO", THEME.accentSoft, 9, false, Enum.Font.GothamBold)

    local tiles = {}
    local names = {"Raid", "Combate", "Equipe de Drop", "Farm"}
    for i, name in ipairs(names) do
        local tile = Instance.new("Frame",home)
        tile.Position = UDim2.new((i-1)*0.25, i==1 and 0 or 6,0,113)
        tile.Size = UDim2.new(0.25,-8,0,88)
        tile.BackgroundColor3, tile.BackgroundTransparency, tile.BorderSizePixel = THEME.card, 0.04,0
        addCorner(tile,11) addStroke(tile,THEME.border,0.92)
        mkLbl(tile,UDim2.fromOffset(12,12),UDim2.new(1,-24,0,17),name,THEME.muted,11,false,Enum.Font.GothamBold)
        tiles[i]=mkLbl(tile,UDim2.fromOffset(12,33),UDim2.new(1,-24,0,43),"--",THEME.text,15,false,Enum.Font.GothamBold)
    end
    local quick = Instance.new("Frame",home)
    quick.Position, quick.Size = UDim2.fromOffset(0,213),UDim2.new(1,0,1,-213)
    quick.BackgroundColor3,quick.BackgroundTransparency,quick.BorderSizePixel = THEME.card,0.06,0
    addCorner(quick,12) addStroke(quick,THEME.border,0.9)
    mkLbl(quick,UDim2.fromOffset(18,14),UDim2.new(1,-36,0,26),
        "Acesso rapido",THEME.text,15,false,Enum.Font.GothamBold)
    local function gotoTab(name)
        closeActiveDropdown()
        state.activeTab = name
        for key, pg in pairs(pages) do pg.Visible = key == name end
        for key, button in pairs(tabButtons) do
            local selected = key == name
            button.BackgroundColor3 = selected and THEME.accent or THEME.control
            button.BackgroundTransparency = selected and 0.20 or 0.72
            button.TextColor3 = selected and THEME.text or THEME.muted
        end
    end
    local buttons={{"Ligar/Desligar Raid","RaidPro"},{"Farm Automatico","Farm"},{"Gerenciar Equipes","Units"},{"Boost FPS","Boost"}}
    for i, pair in ipairs(buttons) do
        local b = createPrimaryButton(quick,pair[1],
            UDim2.new(0.5*((i-1)%2),10,0,57+math.floor((i-1)/2)*60),
            UDim2.new(0.5,-20,0,46),
            i==1 and THEME.accent or THEME.control,
            function()
                if i==1 and state.infinityFarmEnabled then
                    gotoTab("Infinity")
                    return
                end
                if i==1 then
                    state.autoRaid = not state.autoRaid
                    if state.autoRaid then state.raidLastStopReason=nil end
                    saveConfig()
                end
                gotoTab(pair[2])
            end)
        b.TextSize = 13
    end
    local smartText=mkLbl(quick,UDim2.new(0,18,1,-50),UDim2.new(1,-36,0,36),
        "Melhor Time Inteligente: planejado para a proxima atualizacao.",THEME.muted,11,true)
    task.spawn(function()
        while state.running and home.Parent do
            tiles[1].Text=state.autoRaid and "ATIVA" or "DESLIGADA"
            tiles[2].Text=state.combatTeamIndex>0 and ("Equipe "..state.combatTeamIndex) or "Manual"
            tiles[3].Text=state.dropTeamIndex>0 and ("Equipe "..state.dropTeamIndex) or "Manual"
            tiles[4].Text=state.autoFarm and "ATIVO" or "DESLIGADO"
            task.wait(1)
        end
    end)
end

-- B4N HUB: accordion-like card headers, preserving all existing control callbacks.
local function b4nInstallCardSections()
    for idx, card in ipairs(B4N_CARDS) do
        local content = {}
        for _, child in ipairs(card:GetChildren()) do
            if child:IsA("GuiObject") then
                table.insert(content, child)
                local pp = child.Position
                child.Position = UDim2.new(pp.X.Scale, pp.X.Offset, pp.Y.Scale, pp.Y.Offset + 38)
            end
        end
        local labelText = B4N_CARD_TITLES[idx] or ("Seção " .. idx)
        local headerButton = Instance.new("TextButton")
        headerButton.Name = "B4N_Section_" .. idx
        headerButton.Size = UDim2.new(1, -8, 0, 33)
        headerButton.Position = UDim2.fromOffset(4, 1)
        headerButton.BackgroundColor3 = THEME.sidebar
        headerButton.BackgroundTransparency = 0.02
        headerButton.BorderSizePixel = 0
        headerButton.Text = "  " .. labelText .. "    [-]"
        headerButton.TextColor3 = THEME.text
        headerButton.TextSize = 12
        headerButton.Font = Enum.Font.GothamBold
        headerButton.TextXAlignment = Enum.TextXAlignment.Left
        headerButton.AutoButtonColor = false
        headerButton.ZIndex = 5
        headerButton.Parent = card
        addCorner(headerButton, 9)
        local accentStrip = Instance.new("Frame", headerButton)
        accentStrip.Name = "B4N_Indicador"
        accentStrip.Position = UDim2.fromOffset(7, 9)
        accentStrip.Size = UDim2.fromOffset(3, 16)
        accentStrip.BackgroundColor3 = THEME.accentSoft
        accentStrip.BorderSizePixel = 0
        addCorner(accentStrip, 3)
        local expanded = true
        headerButton.MouseButton1Click:Connect(function()
            expanded = not expanded
            for _, item in ipairs(content) do
                if item.Parent == card then item.Visible = expanded end
            end
            headerButton.Text = "  " .. labelText .. (expanded and "    [-]" or "    [+]")
            if not expanded then card.CanvasPosition = Vector2.zero end
        end)
    end
end
task.defer(b4nInstallCardSections)

task.spawn(function()
	while state.running do
		local okM, errM = xpcall(state.mainStep, debug.traceback)
		if not okM then warn("[ACX MainLoop]", errM) task.wait(0.5) end
		task.wait(0.15)
	end
end)