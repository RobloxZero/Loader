local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local PPS = game:GetService("ProximityPromptService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer
-- Optional: if the emblem PNG has a white background baked into the pixels, the script removes it at runtime
-- (needs an executor with EditableImage). Best long-term fix: re-upload a transparent PNG and paste its id here.
local Config = {
    LogoId = "105985635131868",
    LogoStyle = "silhouette", -- "silhouette" = clean glyph tinted by the theme text color, "original" = keep original colors, only remove white
    DockSide = "Left", -- default side of the category dock: "Left", "Right", "Top" or "Bottom"
}
local LOGO = "rbxassetid://" .. Config.LogoId
-- Games supported by SILO (shown in Home -> "SILO games supported").
-- Source = the game script (embedded). Logo and name are shown on the Games page.
Config.Games = {
    {Key = "APL", Name = "Anime Pixel Legends", Blurb = "Anime Pixel Legends",
     HideCategories = {}, Source = [==[
-- Anime Pixel Legends (APL) features for SILO. The original APL script runs unchanged; only its window was
-- replaced by an adapter that turns every control into a SILO hub feature (split into categories).
-- =========================================================================
-- Anime Pixel Legends | Fast AFK Raid Hub (v11.2: Timed Specials & Gear Abilities)
-- =========================================================================
if not game:IsLoaded() then game.Loaded:Wait() end

local ALLOWED_PLACE_IDS = {
    [127888232241302] = true,
    [119794779241962] = true,
}
local IN_APL_PLACE = ALLOWED_PLACE_IDS[game.PlaceId] == true
if not IN_APL_PLACE then
    -- outside the game the hub only shows a note (this script needs the game's remotes and modules)
    local genv = (type(getgenv) == "function" and getgenv()) or _G
    genv.SILO_GAME_API = {
        Features = {
            {page = "APL", kind = "info", lines = 3,
             label = "Anime Pixel Legends features only work inside Anime Pixel Legends.\nJoin the game, then run SILO again and they will appear here."},
        },
        Unload = function() end,
    }
    return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

while not LocalPlayer do task.wait() end

-- ==================== Single Instance Cleanup ====================
local env = (getgenv and getgenv()) or _G
if type(env.APL_SmartHub_Cleanup) == "function" then
    pcall(env.APL_SmartHub_Cleanup)
    task.wait(0.15)
end

local scriptAlive = true
local instanceToken = {}
env.APL_SmartHub_Token = instanceToken
local function isAlive() return scriptAlive and env.APL_SmartHub_Token == instanceToken end

local globalConnections = {}
local function bindGlobal(conn)
    if conn then globalConnections[#globalConnections + 1] = conn end
    return conn
end

-- Anti-AFK
do
    local okVU, VirtualUser = pcall(function() return game:GetService("VirtualUser") end)
    if okVU and VirtualUser then
        pcall(function()
            bindGlobal(LocalPlayer.Idled:Connect(function()
                if not isAlive() then return end
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
            end))
        end)
    end
end

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local RaidRemote = Remotes:WaitForChild("Raid")
local SetTeamRemote = Remotes:WaitForChild("SetTeam")
local TeamSlotRemote = Remotes:FindFirstChild("TeamSlot")
local TeamSaveRemote = Remotes:FindFirstChild("TeamSave")
local SettingRemote = Remotes:WaitForChild("Setting")
local SpecialRemote = Remotes:WaitForChild("Special")
local GearAbilityRemote = Remotes:WaitForChild("GearAbility")
local StoryFunc = Remotes:WaitForChild("Story")
local RushFunc = Remotes:WaitForChild("Rush")
local WorldBossFunc = Remotes:WaitForChild("WorldBoss")
local ReviveFunc = Remotes:WaitForChild("Revive")
local ClaimFunc = Remotes:WaitForChild("Claim")
local GuildFunc = Remotes:WaitForChild("Guild")
local PetFunc = Remotes:WaitForChild("Pet", 10)
local GearFunc = Remotes:WaitForChild("Gear", 10)
local CrestFunc = Remotes:WaitForChild("Crest", 10)
local RollFunc = Remotes:WaitForChild("Roll", 10)
local PartyEv = Remotes:WaitForChild("Party", 10)
local BattleEv = Remotes:FindFirstChild("Battle", 10)

local PartyState = { ids = {}, names = {}, emptyTeam = {}, count = 0, at = 0, id = nil, state = nil }
if PartyEv and PartyEv:IsA("RemoteEvent") then
    bindGlobal(PartyEv.OnClientEvent:Connect(function(kind, data)
        if kind ~= "party" or type(data) ~= "table" or type(data.members) ~= "table" then return end
        local ids, names, emptyTeam, c = {}, {}, {}, 0
        for _, m in pairs(data.members) do
            if type(m) == "table" then
                c += 1
                local isEmpty = (type(m.team) ~= "table" or #m.team == 0)
                if m.id ~= nil then
                    local uid = tonumber(m.id) or m.id
                    ids[uid] = true
                    emptyTeam[uid] = isEmpty
                end
                if m.name ~= nil then
                    local lname = tostring(m.name):lower()
                    names[lname] = true
                    emptyTeam[lname] = isEmpty
                end
            end
        end
        PartyState.ids = ids
        PartyState.names = names
        PartyState.emptyTeam = emptyTeam
        PartyState.count = c
        PartyState.at = os.clock()
        PartyState.id = data.id
        PartyState.state = data.state
    end))
end

local RaidModule = require(Shared:WaitForChild("Raid"))
local StoryModule = require(Shared:WaitForChild("Story"))
local BossRushModule = require(Shared:WaitForChild("BossRush"))
local Defs = require(Shared:WaitForChild("Defs"))
local Meta = require(Shared:WaitForChild("Meta"))

local ElementsModule = nil
pcall(function() ElementsModule = require(Shared:FindFirstChild("Elements")) end)

local BalanceModule = nil
pcall(function() BalanceModule = require(Shared:FindFirstChild("Balance")) end)

local EquipModule = nil
pcall(function() EquipModule = require(Shared:FindFirstChild("Equip")) end)

local function normKey(v)
    return tostring(v or ""):lower():gsub("[^%w]", "")
end

local function normalizeElementName(raw)
    local s = tostring(raw or ""):lower()
    if s:find("fire", 1, true) then return "Fire" end
    if s:find("water", 1, true) then return "Water" end
    if s:find("nature", 1, true) or s:find("wind", 1, true) then return "Nature" end
    if s:find("light", 1, true) then return "Light" end
    if s:find("dark", 1, true) then return "Dark" end
    return "Neutral"
end

local function mapGameClassToRole(rawClass)
    local k = tostring(rawClass or ""):lower()
    if type(BalanceModule) == "table" and type(BalanceModule.ClassRole) == "table" and BalanceModule.ClassRole[k] then
        k = tostring(BalanceModule.ClassRole[k]):lower()
    end
    if k == "tank" then return "Tank" end
    if k == "healer" or k == "support" then return "Healer" end
    return "DPS"
end

-- ==================== Tier List & Role / Counter Maps ====================
local UNIT_ROLE_OVERRIDES = {
    hawk = "Healer",
    scientist = "Healer",
    goddess = "Healer",
    rctdoc = "Healer",
    rejector = "Healer",
    braid = "Healer",
    blossom = "Healer",
    sealer = "Healer",
    namek = "Healer",
    cherry = "Healer",
    golden = "Healer",
    reindeer = "Healer",
    cleaver = "Healer",
    twilight = "Healer",
    gemmaster = "Healer",
    diamond = "Healer",
    shieldhero = "Tank",
    overseer = "Tank",
    knight = "Tank",
    paladin = "Tank",
    dragonsaint = "Tank",
}

local UNIT_TIER_BONUS = {
    soulking = 250000,
    herox = 240000,
    moonfang = 230000,
    knight = 220000,
    overseer = 215000,
    scientist = 225000,
    lioness = 150000,
    windspirit = 145000,
    shieldhero = 140000,
    hawk = 135000,
    golden = 135000,
    goddess = 135000,
    rejector = 135000,
}

local GEAR_TYPE_TIER_BONUS = {
    eq_sb_cannon = 200000,
    eq_tw_scythe = 195000,
    eq_sk_sword = 190000,
    eq_gl_staff = 185000,
    eq_gl_katana = 180000,
    eq_tw_claws = 175000,
    eq_rd_maw = 170000,
    eq_sk_bulwark = 185000,
    eq_wb_carapace = 180000,
    eq_sb_halo = 185000,
    eq_wb_crown = 180000,
}

local function lookupBonus(map, key, info)
    if type(key) == "string" and map[normKey(key)] then
        return map[normKey(key)]
    end
    if type(info) == "table" then
        for _, f in ipairs({ "id", "key", "name", "unit", "gear", "t" }) do
            if type(info[f]) == "string" and map[normKey(info[f])] then
                return map[normKey(info[f])]
            end
        end
    end
    return 0
end

local function detectUnitRole(charKey, info)
    local k = normKey(charKey)
    if k ~= "" and UNIT_ROLE_OVERRIDES[k] then
        return UNIT_ROLE_OVERRIDES[k]
    end
    if type(Defs) == "table" and type(Defs.Chars) == "table" and k ~= "" then
        local cDef = Defs.Chars[k] or Defs.Chars[charKey]
        if type(cDef) == "table" and cDef.class then
            return mapGameClassToRole(cDef.class)
        end
    end
    if type(info) == "table" then
        local raw = tostring(info.role or info.class or info.type or ""):lower()
        if raw ~= "" then return mapGameClassToRole(raw) end
    end
    return "DPS"
end

local function detectUnitElement(charKey, info)
    local k = normKey(charKey)
    if type(ElementsModule) == "table" and type(ElementsModule.Chars) == "table" and k ~= "" then
        local el = ElementsModule.Chars[k] or ElementsModule.Chars[charKey]
        if type(el) == "string" and el ~= "" then
            return normalizeElementName(el)
        end
    end
    if type(info) == "table" then
        local el = info.element or info.elem or info.el or info.attr
        if el then return normalizeElementName(el) end
    end
    return "Neutral"
end

local function getBossWeakElement(targetKey)
    local tLower = tostring(targetKey or ""):lower()
    if tLower == "" then return nil end
    if type(ElementsModule) == "table" and type(ElementsModule.Foes) == "table" then
        local foeEl = ElementsModule.Foes[tLower] or ElementsModule.Foes[normKey(targetKey)]
        if type(foeEl) == "string" and type(ElementsModule.Beats) == "table" then
            local fNorm = foeEl:lower()
            for attackerEl, defenderEl in pairs(ElementsModule.Beats) do
                if tostring(defenderEl):lower() == fNorm then
                    return normalizeElementName(attackerEl)
                end
            end
        end
    end
    if tLower:find("golem", 1, true) then
        return "Fire"
    end
    return nil
end

-- ==================== Theme ====================
local TH = {
    Font = Enum.Font.GothamBlack,
    BodyFont = Enum.Font.GothamBold,
    SubFont = Enum.Font.GothamMedium,
    Back = Color3.fromRGB(10, 12, 18),
    Panel = Color3.fromRGB(18, 21, 31),
    Main = Color3.fromRGB(28, 32, 46),
    Hover = Color3.fromRGB(44, 50, 72),
    Border = Color3.fromRGB(78, 88, 122),
    Gold = Color3.fromRGB(255, 214, 70),
    Green = Color3.fromRGB(74, 232, 134),
    Red = Color3.fromRGB(255, 92, 108),
    Cyan = Color3.fromRGB(86, 224, 255),
    Purple = Color3.fromRGB(196, 146, 255),
    Line = Color3.fromRGB(10, 11, 16),
    Text = Color3.fromRGB(255, 255, 255),
    SubText = Color3.fromRGB(224, 232, 245),
    Muted = Color3.fromRGB(185, 196, 218),
    BackTrans = 0.16,
    PanelTrans = 0.14,
    ItemTrans = 0.22,
}

-- ==================== Player Data & Power Engine ====================
local ClientUI = nil
pcall(function() ClientUI = require(ReplicatedStorage:WaitForChild("Client"):WaitForChild("UI")) end)

local function getPlayerData()
    if ClientUI and type(ClientUI.Data) == "function" then
        local ok, d = pcall(ClientUI.Data)
        if ok and type(d) == "table" then return d end
    end
    return {}
end

do
    local t0 = os.clock()
    local hasTeam, hasOwned = false, false
    repeat
        task.wait(0.5)
        local d = getPlayerData()
        hasTeam = type(d.team) == "table" and #d.team > 0
        hasOwned = type(d.owned) == "table" and next(d.owned) ~= nil
    until hasTeam or hasOwned or (os.clock() - t0 > 30) or not isAlive()
end
if not isAlive() then return end

local function withGameIdentity(fn)
    local setId = setthreadidentity or set_thread_identity or setidentity or (syn and syn.set_thread_identity)
    local getId = getthreadidentity or get_thread_identity or getidentity or (syn and syn.get_thread_identity)
    if not setId then return pcall(fn) end
    local old = getId and getId() or 8
    pcall(setId, 2)
    local res = table.pack(pcall(fn))
    pcall(setId, old)
    return table.unpack(res, 1, res.n)
end

local function teamPowerOf(d, team)
    if type(Meta) ~= "table" or type(Meta.TeamPower) ~= "function" or type(d) ~= "table" then return nil end
    local copy = {}
    for k, v in pairs(d) do copy[k] = v end
    copy.team = team
    local ok, p = withGameIdentity(function() return Meta.TeamPower(copy) end)
    return (ok and tonumber(p)) or nil
end

local function getTeamPower()
    local d = getPlayerData()
    if type(Meta) ~= "table" or type(Meta.TeamPower) ~= "function" or type(d) ~= "table" then return 0 end
    local ok, pwr = withGameIdentity(function() return Meta.TeamPower(d) end)
    return (ok and tonumber(pwr)) or 0
end

local unitPowerCache, unitPowerAt = {}, 0
local function refreshUnitPowers(d, maxAge)
    if (os.clock() - unitPowerAt) < (maxAge or 30) and next(unitPowerCache) then return unitPowerCache end
    local cache, n = {}, 0
    for key in pairs((type(d) == "table" and d.owned) or {}) do
        if type(key) == "string" then
            local p = teamPowerOf(d, { key })
            if p then cache[key] = p end
            n += 1
            if n % 12 == 0 then task.wait() end
        end
    end
    unitPowerCache, unitPowerAt = cache, os.clock()
    return cache
end

local function getRaidOnlyList()
    if type(RaidModule) == "table" and type(RaidModule.Refresh) == "function" then
        pcall(RaidModule.Refresh)
    end
    local out, seen = {}, {}
    if type(RaidModule) == "table" and type(RaidModule.List) == "table" then
        for _, key in ipairs(RaidModule.List) do
            local def = RaidModule.Bosses and RaidModule.Bosses[key]
            if type(def) == "table" and def.raid == true and not def.secret and not seen[key] then
                seen[key] = true
                out[#out + 1] = key
            end
        end
    end
    if #out == 0 and type(RaidModule) == "table" and type(RaidModule.Bosses) == "table" then
        for key, def in pairs(RaidModule.Bosses) do
            if type(def) == "table" and def.raid == true and not def.secret and not seen[key] then
                seen[key] = true
                out[#out + 1] = key
                if #out >= 3 then break end
            end
        end
    end
    return out
end

local RaidOnlyKeys = getRaidOnlyList()
local TARGET_ROLL_KEYS = { elias = true }

local function getRollBannersList()
    local out, seen = {}, {}
    local function addBanner(val, lbl)
        local key = tostring(val or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if key == "" or seen[key] then return end
        seen[key] = true
        out[#out + 1] = {
            label = lbl and (tostring(lbl) .. " (" .. key .. ")") or key,
            value = key,
        }
    end
    addBanner("cloverrivals", "Limited: Clover Rivals")
    addBanner("standard", "Standard")
    addBanner("elias", "Target: Elias")
    for _, modChild in ipairs(Shared:GetChildren()) do
        if modChild:IsA("ModuleScript") and modChild.Name:lower():find("summon", 1, true) then
            pcall(function()
                local m = require(modChild)
                if type(m) == "table" then
                    if type(m.Banners) == "table" then
                        for k, v in pairs(m.Banners) do
                            if type(v) == "table" then addBanner(v.id or k, v.name or k)
                            else addBanner(k, tostring(v)) end
                        end
                    end
                    if type(m.List) == "table" then
                        for _, item in ipairs(m.List) do
                            if type(item) == "table" then addBanner(item.id or item.key or item.banner, item.name)
                            elseif type(item) == "string" then addBanner(item, item) end
                        end
                    end
                end
            end)
        end
    end
    return out
end

local RollBannersList = getRollBannersList()

-- ==================== Config Manager ====================
local ConfigFolder = "APL_SmartHub_Configs"
if writefile and isfolder and makefolder then
    pcall(function() if not isfolder(ConfigFolder) then makefolder(ConfigFolder) end end)
end

local function getDefaultConfig()
    return {
        Paused = false,
        UIScale = 1.25,
        UIOpacity = 1.0,
        ToggleKeybind = "RightShift",
        ShowMobileButton = false,
        StartHidden = false,
        StartHiddenButton = false,

        -- Raid Mode: "None" | "AutoCreateLeader" | "AutoJoinLeader" | "SoloRaid"
        RaidMode = "None",
        LeaderName = LocalPlayer.Name,
        Members = {},
        BossKey = RaidOnlyKeys[1] or "raid_gun",
        DifficultyIndex = 2,
        RaidMedalHunt = false,
        AutoVoteLeaderPet = false,
        LobbyWait = 20,

        -- Team 1 / 2 / 3 / 4 Toggle + Clean Raid Unequip
        AutoSelectedTeamPreset = false,
        SelectedTeamSlot = 1,
        TeamSlotPresets = { [1] = {}, [2] = {}, [3] = {}, [4] = {} },

        -- Smart Auto-Equip & Power Protection
        SmartAutoEquip = false,
        LeaderOnlyAutoEquip = false,
        AutoEquipRoleGear = false,
        SmartTeamComp = "MaxPower",
        MaxPowerDropPct = 15,
        TargetElement = "Auto",
        AvoidWeakCounters = false,

        -- Sub Team Cycle
        AutoSubTeamCycle = false,
        SavedSubTeam = {},

        -- Story
        AutoStory = false,
        StoryMode = "Progress",
        StoryChapter = 1,
        StoryStage = 1,
        StoryDiff = 1,
        StoryPowerGate = false,

        -- Boss Rush, Guild Boss & Priority Queue
        PriorityOrder = "Guild>Rush>Raid",
        AutoGuildBoss = false,
        GuildBossCooldownMin = 60,
        AutoBossRush = false,
        RushId = (BossRushModule.Rushes and BossRushModule.Rushes[1] and BossRushModule.Rushes[1].id) or "bijuu",
        RushBankAfter = 5,
        RushPowerGate = false,
        RushPriorityOverRaid = false,
        RushCooldownMinutes = 60,
        RushMaxSeconds = 45,
        AutoEquipBestForRush = false,

        -- World & Secret Boss
        AutoWorldBoss = false,
        SecretBossMode = "Fight",

        -- Combat, Revive & Roll (Timing: "Always" | "BossOnly" | "Wave1" | "Wave2" | "Wave1+2" | "Off")
        GameAutoBattle = false,
        BattleSpeed = 2,
        AutoSpecials = false,
        SpecialTiming = "BossOnly",
        AutoGearAbilities = false,
        GearTiming = "BossOnly",
        AutoRetry = false,
        AutoReviveToken = false,
        AutoGiveUp = false,
        AutoRoll = false,
        RollBanner = "cloverrivals",
        RollCount = 50,
        RollMode = "normal",
        ReviveTokenReserve = 2,
        ReviveSessionLimit = 5,
        ActionDelay = 1.0,

        -- Claims, Gear, Pet & Crest
        AutoClaimAll = false,
        AutoOpenLootBags = false,
        AutoHatchBeastEggs = false,
        AutoUpgradeGear = false,
        AutoReforgeGear = false,
        ReforgeTargetGrade = "S",
        AutoRollCrests = false,
        CrestTargetTier = 5,
    }
end

local Config = getDefaultConfig()
local RuntimeState = {
    InActiveParty = false,
    PartyCreatedAt = 0,
    FightStartedAt = 0,
    RevivesUsed = 0,
    ActiveProfile = "Account_" .. LocalPlayer.Name,
    RaidRoundCount = 0,
    WasInRaidFight = false,
    SubUnequippedForRaid2 = false,
    UnequippedForCurrentRaid = false,
    LastTeamAction = 0,
    LastRoleGearEquipAt = 0,
    LastProgressAt = os.time(),
    LastReason = "startup",
    StoryActive = false,
    StoryRounds = 0,
    RushActive = false,
    RushStartedAt = 0,
    PriorityWaitStartedAt = 0,
    LastRushAutoMode = nil,
    WantBossRush = false,
    LastRushRunAt = 0,
    GuildBossActive = false,
    GuildBossStartedAt = 0,
    LastGuildBossAt = 0,
    WantGuildBoss = false,
    LastWbAt = 0,
    LastVoteRound = 0,
    UsingBestTeam = false,
    LastBestEquipAt = 0,
    DropStrikes = {},
    IgnoredUntil = {},
    LastList = nil,
    CurrentWave = 0,
    CurrentWaveHasBoss = false,
}

local function markProgress(reason)
    RuntimeState.LastProgressAt = os.time()
    RuntimeState.LastReason = tostring(reason or "event")
end

local function clearSideModeStuck(reason)
    RuntimeState.RushActive = false
    RuntimeState.RushStartedAt = 0
    RuntimeState.WantBossRush = false
    RuntimeState.PriorityWaitStartedAt = 0
    RuntimeState.LastRushRunAt = os.time()
    markProgress(reason or "side_mode_released")
end

local function clearGuildBossState(reason)
    RuntimeState.GuildBossActive = false
    RuntimeState.GuildBossStartedAt = 0
    RuntimeState.WantGuildBoss = false
    RuntimeState.LastGuildBossAt = os.time()
    markProgress(reason or "guild_boss_done")
end

local statusLabel = nil
local function setStatus(txt)
    if statusLabel and statusLabel.Parent then
        statusLabel.Text = "Status: " .. tostring(txt)
    end
end

local equipSelectedTeamPreset
local unequipTeamForActiveRaid

local function payloadHasBoss(p)
    if type(p) ~= "table" then return false end
    if p.boss == true or (type(p.bossKey) == "string" and p.bossKey ~= "") then return true end
    if type(p.foes) == "table" then
        for _, foe in pairs(p.foes) do
            if type(foe) == "table" and foe.boss == true then
                return true
            end
        end
    end
    return false
end

if BattleEv and BattleEv:IsA("RemoteEvent") then
    bindGlobal(BattleEv.OnClientEvent:Connect(function(kind, payload)
        if not isAlive() or Config.Paused then return end
        if kind == "wave" and type(payload) == "table" then
            RuntimeState.CurrentWave = tonumber(payload.wave) or RuntimeState.CurrentWave
            RuntimeState.CurrentWaveHasBoss = payloadHasBoss(payload)
        elseif kind == "raidend" and type(payload) == "table" then
            local resStr = tostring(payload.result or "done")
            RuntimeState.WasInRaidFight = false
            RuntimeState.FightStartedAt = 0
            RuntimeState.UnequippedForCurrentRaid = false
            RuntimeState.CurrentWave = 0
            RuntimeState.CurrentWaveHasBoss = false
            markProgress("raidend_" .. resStr)
            if Config.AutoSelectedTeamPreset then
                task.defer(function()
                    if isAlive() and Config.AutoSelectedTeamPreset then
                        equipSelectedTeamPreset(true, true)
                    end
                end)
            end
        elseif kind == "state" and type(payload) == "table" then
            if type(payload.wave) == "number" then
                RuntimeState.CurrentWave = payload.wave
            end
            if payload.state == "fight" then
                RuntimeState.CurrentWaveHasBoss = payloadHasBoss(payload)
                if payload.raid ~= nil then
                    if not RuntimeState.WasInRaidFight then
                        RuntimeState.WasInRaidFight = true
                        RuntimeState.FightStartedAt = os.clock()
                        markProgress("fight_state")
                    end
                    if Config.AutoSelectedTeamPreset and not RuntimeState.UnequippedForCurrentRaid then
                        task.defer(function()
                            if isAlive() and Config.AutoSelectedTeamPreset and not RuntimeState.UnequippedForCurrentRaid then
                                unequipTeamForActiveRaid(true)
                            end
                        end)
                    end
                end
            elseif payload.state == "idle" then
                RuntimeState.WasInRaidFight = false
                RuntimeState.CurrentWave = 0
                RuntimeState.CurrentWaveHasBoss = false
            end
        end
    end))
end

local function shouldTriggerAbility(enabledFlag, timingMode)
    if not enabledFlag then return false end
    local mode = tostring(timingMode or "BossOnly")
    if mode == "Off" then return false end
    if mode == "Always" then return true end
    local w = tonumber(RuntimeState.CurrentWave) or 0
    local isBoss = RuntimeState.CurrentWaveHasBoss == true
    if mode == "BossOnly" then
        return isBoss
    elseif mode == "Wave1" then
        return w == 1
    elseif mode == "Wave2" then
        return w == 2
    elseif mode == "Wave1+2" then
        return w == 1 or w == 2
    end
    return isBoss
end

local ACCOUNT_PROFILE = "Account_" .. LocalPlayer.Name
local function sanitizeProfileName(name)
    local clean = tostring(name or ""):gsub("[^%w_%-%s]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    return clean ~= "" and clean or ACCOUNT_PROFILE
end
local function getProfilePath(name) return ConfigFolder .. "/" .. sanitizeProfileName(name) .. ".json" end

local function saveConfigProfile()
    if not writefile then return false end
    local ok, encoded = pcall(function()
        local copy = {}
        for k, v in pairs(Config) do copy[k] = v end
        copy._owner = LocalPlayer.Name
        return HttpService:JSONEncode(copy)
    end)
    if not (ok and encoded) then return false end
    return pcall(writefile, getProfilePath(ACCOUNT_PROFILE), encoded)
end

local function loadConfigProfile(name)
    if not (readfile and isfile) then return false end
    local path = getProfilePath(name)
    local okEx, ex = pcall(isfile, path)
    if not (okEx and ex) then return false end
    local okR, raw = pcall(readfile, path)
    if not (okR and type(raw) == "string") then return false end
    local okD, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
    if not (okD and type(decoded) == "table") then return false end
    if decoded._owner ~= nil and decoded._owner ~= LocalPlayer.Name then return false end
    local def = getDefaultConfig()
    for k, v in pairs(def) do
        Config[k] = (decoded[k] ~= nil and type(decoded[k]) == type(v)) and decoded[k] or v
    end
    if type(Config.TeamSlotPresets) ~= "table" then
        Config.TeamSlotPresets = { [1] = {}, [2] = {}, [3] = {}, [4] = {} }
    end
    return true
end

local loadedExisting = loadConfigProfile(ACCOUNT_PROFILE)
Config.Paused = false
if not loadedExisting then saveConfigProfile() end

-- ==================== Share Settings ====================
local ACCOUNT_ONLY = {
    Paused = true, SavedSubTeam = true, TeamSlotPresets = true, RaidMode = true,
    UIScale = true, UIOpacity = true, ToggleKeybind = true,
    ShowMobileButton = true, StartHidden = true, StartHiddenButton = true,
}

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64enc(data)
    local out = {}
    for i = 1, #data, 3 do
        local a, b, c = data:byte(i, i + 2)
        local n = bit32.lshift(a, 16) + bit32.lshift(b or 0, 8) + (c or 0)
        local i1 = bit32.band(bit32.rshift(n, 18), 63)
        local i2 = bit32.band(bit32.rshift(n, 12), 63)
        local i3 = bit32.band(bit32.rshift(n, 6), 63)
        local i4 = bit32.band(n, 63)
        out[#out + 1] = B64:sub(i1 + 1, i1 + 1) .. B64:sub(i2 + 1, i2 + 1)
            .. (b and B64:sub(i3 + 1, i3 + 1) or "=") .. (c and B64:sub(i4 + 1, i4 + 1) or "=")
    end
    return table.concat(out)
end
local function b64dec(str)
    str = str:gsub("[^%w%+/=]", "")
    local function val(ch)
        if ch == "" or ch == "=" then return nil end
        local pos = B64:find(ch, 1, true)
        return pos and (pos - 1) or nil
    end
    local out = {}
    for i = 1, #str, 4 do
        local n1, n2 = val(str:sub(i, i)), val(str:sub(i + 1, i + 1))
        local n3, n4 = val(str:sub(i + 2, i + 2)), val(str:sub(i + 3, i + 3))
        if not n1 or not n2 then return nil end
        local n = bit32.lshift(n1, 18) + bit32.lshift(n2, 12) + bit32.lshift(n3 or 0, 6) + (n4 or 0)
        out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 16), 255))
        if n3 then out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 8), 255)) end
        if n4 then out[#out + 1] = string.char(bit32.band(n, 255)) end
    end
    return table.concat(out)
end

local function buildShareCode()
    local payload = {}
    for k, v in pairs(Config) do
        if not ACCOUNT_ONLY[k] then payload[k] = v end
    end
    local ok, json = pcall(function() return HttpService:JSONEncode(payload) end)
    if not (ok and json) then return nil end
    return "APL1:" .. b64enc(json)
end

local function applyShareCode(code)
    code = tostring(code or ""):gsub("%s+", "")
    local body = code:match("^APL1:(.+)$")
    if not body then return false, "Invalid code (it must start with APL1:)" end
    local json = b64dec(body)
    if not json or json == "" then return false, "Corrupted code" end
    local ok, decoded = pcall(function() return HttpService:JSONDecode(json) end)
    if not (ok and type(decoded) == "table") then return false, "Corrupted code" end

    local def, n = getDefaultConfig(), 0
    for k, v in pairs(def) do
        if not ACCOUNT_ONLY[k] and decoded[k] ~= nil and type(decoded[k]) == type(v) then
            Config[k] = decoded[k]
            n += 1
        end
    end
    clearSideModeStuck("imported_code")
    clearGuildBossState("imported_code")
    RuntimeState.StoryActive = false
    saveConfigProfile()
    pcall(function()
        SettingRemote:FireServer("auto", Config.GameAutoBattle)
        SettingRemote:FireServer("speed", Config.BattleSpeed)
    end)
    return true, n
end

-- Heartbeat writer
task.spawn(function()
    local hbFile = "APL_heartbeat_" .. LocalPlayer.Name .. ".txt"
    while isAlive() do
        if writefile then
            local active = (Config.RaidMode ~= "None") or Config.AutoStory or Config.AutoBossRush or Config.AutoGuildBoss or Config.AutoWorldBoss
            local stamp = active and RuntimeState.LastProgressAt or os.time()
            local reason = active and RuntimeState.LastReason or "idle"
            pcall(writefile, hbFile, tostring(stamp) .. "|" .. reason)
        end
        task.wait(10)
    end
end)

-- ==================== Cached UI Checks ====================
local cachedUi = {
    leaveRaid = nil,
    leaveParty = nil,
    raidHud = nil,
    raidPanel = nil,
    raidParty = nil,
    results = { raid = {}, story = {}, rush = {} },
    genericResult = nil,
    continueButtons = {},
    reviveGui = nil,
    lastFullScan = 0,
}

local function refreshCachedGuis(minInterval)
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not pg or (os.clock() - cachedUi.lastFullScan) < (minInterval or 5) then return end
    cachedUi.lastFullScan = os.clock()
    local found, contBtns = { raid = {}, story = {}, rush = {} }, {}
    for _, obj in ipairs(pg:GetDescendants()) do
        if obj:IsA("GuiObject") then
            local n = obj.Name
            if n == "LeaveRaid" then cachedUi.leaveRaid = obj
            elseif n == "LeaveParty" then cachedUi.leaveParty = obj
            elseif n == "RaidHUD" then cachedUi.raidHud = obj
            elseif n == "Raid" and obj:IsA("TextLabel") then cachedUi.raidPanel = obj
            elseif n == "RaidParty" then cachedUi.raidParty = obj
            elseif n == "RaidResult" or n == "DungeonResult" or n == "ResParty" then found.raid[#found.raid + 1] = obj
            elseif n == "StoryResult" then found.story[#found.story + 1] = obj
            elseif n == "RushResult" then found.rush[#found.rush + 1] = obj
            elseif n == "Result" then cachedUi.genericResult = obj
            elseif n == "Revive" then cachedUi.reviveGui = obj
            end
            if obj:IsA("TextButton") or obj:IsA("TextLabel") then
                local up = string.upper(tostring(obj.Text or ""))
                if up:find("CONTINUE!", 1, true) and not up:find("AUTO", 1, true) then contBtns[#contBtns + 1] = obj end
            end
        end
    end
    cachedUi.results, cachedUi.continueButtons = found, contBtns
end

local function isEffectivelyVisible(obj)
    if not (obj and obj:IsDescendantOf(game)) then return false end
    local cur = obj
    while cur and cur ~= game do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        if cur:IsA("ScreenGui") and not cur.Enabled then return false end
        cur = cur.Parent
    end
    return true
end

local function isResultOpen(kind)
    if kind == "rush" then
        for _, o in ipairs(cachedUi.continueButtons) do if isEffectivelyVisible(o) then return true end end
    end
    local list = cachedUi.results[kind]
    if list and #list > 0 then
        for _, o in ipairs(list) do if isEffectivelyVisible(o) then return true end end
        return false
    end
    return isEffectivelyVisible(cachedUi.genericResult)
end

local function isRaidUiActive()
    if (not cachedUi.leaveRaid or not cachedUi.leaveRaid.Parent) or (os.clock() - cachedUi.lastFullScan) > 8 then
        refreshCachedGuis(2)
    end
    local freshParty = (PartyState.count > 0) and ((os.clock() - PartyState.at) <= 12)
    local inFight = isEffectivelyVisible(cachedUi.leaveRaid)
        or isEffectivelyVisible(cachedUi.raidHud)
        or (freshParty and tostring(PartyState.state or ""):lower() == "fight")
    return inFight, isResultOpen("raid")
end

local function isReviveVisible()
    if not cachedUi.reviveGui or not cachedUi.reviveGui.Parent then refreshCachedGuis() end
    return isEffectivelyVisible(cachedUi.reviveGui)
end

-- ==================== Remotes & Party Sync Helpers ====================
local function isRemoteSuccess(res)
    if type(res) == "table" then
        if res.ok == true or res.success == true then return true end
        if res.ok == false or res.success == false or res.err or res.error then return false end
        return next(res) ~= nil
    end
    return res == true
end

local function safeInvoke(rf, ...)
    local args = table.pack(...)
    local done, result = false, nil
    task.spawn(function()
        local ok, res = pcall(function() return rf:InvokeServer(table.unpack(args, 1, args.n)) end)
        if ok then
            if type(res) == "table" then
                result = res
            elseif res ~= nil then
                result = { ok = true, value = res }
            else
                result = { ok = true }
            end
        else
            result = nil
        end
        done = true
    end)
    local t = os.clock()
    while not done and (os.clock() - t) < 10 and isAlive() do task.wait(0.05) end
    return result
end

local function invokeConfiguredRoll()
    if not RollFunc then return nil end
    local count = tonumber(Config.RollCount) or 50
    local mode = tostring(Config.RollMode or "normal")
    local sel = tostring(Config.RollBanner or "cloverrivals")
    if TARGET_ROLL_KEYS[sel:lower()] then
        return safeInvoke(RollFunc, count, nil, nil, sel, mode)
    end
    return safeInvoke(RollFunc, count, sel, nil, nil, mode)
end

local function keepGameRaidAutoOn()
    pcall(function() SettingRemote:FireServer("raidAuto", true) end)
    pcall(function() SettingRemote:FireServer("opt", { "raidAuto", true }) end)
end

local function leaveRaidNow()
    RuntimeState.InActiveParty = false
    RuntimeState.PartyCreatedAt = 0
    RuntimeState.FightStartedAt = 0
    RuntimeState.RaidRoundCount = 0
    RuntimeState.SubUnequippedForRaid2 = false
    RuntimeState.UnequippedForCurrentRaid = false
    RuntimeState.CurrentWave = 0
    RuntimeState.CurrentWaveHasBoss = false
    keepGameRaidAutoOn()
    safeInvoke(RaidRemote, "leave", nil, nil)
    if cachedUi.leaveRaid and isEffectivelyVisible(cachedUi.leaveRaid) and cachedUi.leaveRaid:IsA("GuiButton") then
        pcall(function()
            if firesignal then firesignal(cachedUi.leaveRaid.Activated) firesignal(cachedUi.leaveRaid.MouseButton1Click) end
        end)
    end
    if cachedUi.leaveParty and isEffectivelyVisible(cachedUi.leaveParty) and cachedUi.leaveParty:IsA("GuiButton") then
        pcall(function()
            if firesignal then firesignal(cachedUi.leaveParty.Activated) firesignal(cachedUi.leaveParty.MouseButton1Click) end
        end)
    end
end

local function voteLeaderPet()
    if not Config.AutoVoteLeaderPet then return end
    local leaderPlr = Players:FindFirstChild(Config.LeaderName)
    if leaderPlr and leaderPlr.UserId then
        safeInvoke(RaidRemote, "vote", leaderPlr.UserId, nil)
    end
end

local function pressLeaveRaidButton()
    RuntimeState.InActiveParty = false
    RuntimeState.PartyCreatedAt = 0
    RuntimeState.FightStartedAt = 0
    RuntimeState.RaidRoundCount = 0
    RuntimeState.SubUnequippedForRaid2 = false
    RuntimeState.UnequippedForCurrentRaid = false
    RuntimeState.CurrentWave = 0
    RuntimeState.CurrentWaveHasBoss = false
    keepGameRaidAutoOn()

    safeInvoke(RaidRemote, "leave", nil, nil)

    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local function tryClick(btn)
        if not (btn and btn.Parent and btn:IsA("GuiButton")) then return false end
        local clicked = false
        pcall(function()
            if firesignal then
                firesignal(btn.Activated)
                firesignal(btn.MouseButton1Click)
                firesignal(btn.MouseButton1Down)
                firesignal(btn.MouseButton1Up)
                clicked = true
            end
        end)
        return clicked
    end

    if cachedUi.leaveRaid and tryClick(cachedUi.leaveRaid) then return true end
    if cachedUi.leaveParty and tryClick(cachedUi.leaveParty) then return true end

    if pg then
        for _, obj in ipairs(pg:GetDescendants()) do
            if obj:IsA("GuiButton") then
                local n = obj.Name:lower()
                local t = tostring(obj.Text or ""):lower()
                if n:find("leaveraid", 1, true) or n:find("leaveparty", 1, true) or t:find("leave raid", 1, true) then
                    if tryClick(obj) then return true end
                end
            end
        end
    end
    return false
end

local function isIgnoredMember(name)
    local t = RuntimeState.IgnoredUntil and RuntimeState.IgnoredUntil[name]
    return t ~= nil and os.clock() < t
end

local function getDroppedMembersInRaid()
    if Config.RaidMode == "SoloRaid" or #Config.Members == 0 then return {} end
    if PartyState.count == 0 or (os.clock() - PartyState.at) > 12 then return {} end
    if tostring(PartyState.state or ""):lower() ~= "fight" then return {} end
    RuntimeState.DropStrikes = RuntimeState.DropStrikes or {}

    local dropped = {}
    for _, name in ipairs(Config.Members) do
        if name ~= "" and name ~= LocalPlayer.Name and not isIgnoredMember(name) then
            local plr = Players:FindFirstChild(name)
            if plr then
                local inParty = PartyState.ids[plr.UserId] or PartyState.names[plr.Name:lower()]
                if inParty then
                    RuntimeState.DropStrikes[name] = 0
                else
                    dropped[#dropped + 1] = name
                end
            end
        end
    end
    return dropped
end

local function getMissingServerMembers()
    if Config.RaidMode == "SoloRaid" or #Config.Members == 0 then return {} end
    local missing = {}
    for _, name in ipairs(Config.Members) do
        if name ~= "" and name ~= LocalPlayer.Name and not Players:FindFirstChild(name) then
            missing[#missing + 1] = name
        end
    end
    return missing
end

local function readCurrentTeamKeys()
    local d = getPlayerData()
    if type(d.team) == "table" and #d.team > 0 then
        local copy = {}
        for i, v in ipairs(d.team) do copy[i] = v end
        return copy
    end
    return nil
end

local function equipAnyFallbackUnit(silent)
    if readCurrentTeamKeys() then return true end
    local d = getPlayerData()
    if type(d.owned) ~= "table" then return false end
    for charKey in pairs(d.owned) do
        if type(charKey) == "string" and charKey ~= "" then
            pcall(function() SetTeamRemote:FireServer({ charKey }) end)
            task.wait(0.25)
            if readCurrentTeamKeys() then
                if not silent then setStatus("Equipped fallback unit: " .. charKey) end
                return true
            end
        end
    end
    return false
end

local function snapshotTeamIfEquipped()
    if RuntimeState.UsingBestTeam then return end
    local cur = readCurrentTeamKeys()
    if cur and #cur > 0 then
        Config.SavedSubTeam = cur
        local slot = math.clamp(tonumber(Config.SelectedTeamSlot) or 1, 1, 4)
        Config.TeamSlotPresets = Config.TeamSlotPresets or {}
        if type(Config.TeamSlotPresets[slot]) ~= "table" or #Config.TeamSlotPresets[slot] == 0 then
            Config.TeamSlotPresets[slot] = cur
        end
        saveConfigProfile()
    end
end
snapshotTeamIfEquipped()

local function saveCurrentTeamToSlot(slotNum)
    local cur = readCurrentTeamKeys()
    if not cur or #cur == 0 then
        setStatus("No equipped team to save to Team " .. tostring(slotNum))
        return false
    end
    local s = math.clamp(tonumber(slotNum) or 1, 1, 4)
    Config.TeamSlotPresets = Config.TeamSlotPresets or {}
    local copy = {}
    for i, v in ipairs(cur) do copy[i] = v end
    Config.TeamSlotPresets[s] = copy
    Config.SavedSubTeam = copy
    saveConfigProfile()
    if TeamSlotRemote then
        pcall(function() TeamSlotRemote:FireServer(s) end)
    end
    if TeamSaveRemote then
        pcall(function() TeamSaveRemote:FireServer(s, copy) end)
    end
    setStatus("Saved Team " .. tostring(s) .. " (" .. tostring(#copy) .. " units)")
    return true
end

local function getPresetTeamForSlot(slotNum)
    local s = math.clamp(tonumber(slotNum) or 1, 1, 4)
    local d = getPlayerData()
    if type(d.teams) == "table" then
        local entry = d.teams[s] or d.teams[tostring(s)]
        local arr = (type(entry) == "table" and type(entry.team) == "table") and entry.team or entry
        if type(arr) == "table" and #arr > 0 then
            local copy = {}
            for i, v in ipairs(arr) do copy[i] = v end
            return copy
        end
    end
    if type(Config.TeamSlotPresets) == "table" and type(Config.TeamSlotPresets[s]) == "table" and #Config.TeamSlotPresets[s] > 0 then
        local copy = {}
        for i, v in ipairs(Config.TeamSlotPresets[s]) do copy[i] = v end
        return copy
    end
    if type(Config.SavedSubTeam) == "table" and #Config.SavedSubTeam > 0 then
        local copy = {}
        for i, v in ipairs(Config.SavedSubTeam) do copy[i] = v end
        return copy
    end
    return nil
end

equipSelectedTeamPreset = function(silent, force)
    local slot = math.clamp(tonumber(Config.SelectedTeamSlot) or 1, 1, 4)
    local targetTeam = getPresetTeamForSlot(slot)
    if not targetTeam or #targetTeam == 0 then
        return equipAnyFallbackUnit(silent)
    end

    local cur = readCurrentTeamKeys()
    if not force and cur and #cur == #targetTeam then
        local same = true
        for i = 1, #targetTeam do
            if cur[i] ~= targetTeam[i] then same = false break end
        end
        if same then
            RuntimeState.SubUnequippedForRaid2 = false
            RuntimeState.UnequippedForCurrentRaid = false
            return true
        end
    end

    RuntimeState.LastTeamAction = os.clock()
    if TeamSlotRemote then
        pcall(function() TeamSlotRemote:FireServer(slot) end)
        task.wait(0.2)
    end
    for _ = 1, 2 do
        pcall(function() SetTeamRemote:FireServer(targetTeam) end)
        task.wait(0.35)
        local after = readCurrentTeamKeys()
        if after and #after > 0 then
            RuntimeState.SubUnequippedForRaid2 = false
            RuntimeState.UnequippedForCurrentRaid = false
            if not silent then
                setStatus("Equipped Team " .. tostring(slot) .. " (" .. tostring(#after) .. " units)")
            end
            return true
        end
    end
    return equipAnyFallbackUnit(silent)
end

local function equipSavedTeam(silent)
    if Config.AutoSelectedTeamPreset then
        return equipSelectedTeamPreset(silent, false)
    end
    if type(Config.SavedSubTeam) == "table" and #Config.SavedSubTeam > 0 then
        if readCurrentTeamKeys() then
            RuntimeState.SubUnequippedForRaid2 = false
            return true
        end
        RuntimeState.LastTeamAction = os.clock()
        for _ = 1, 2 do
            pcall(function() SetTeamRemote:FireServer(Config.SavedSubTeam) end)
            task.wait(0.35)
            if readCurrentTeamKeys() then
                RuntimeState.SubUnequippedForRaid2 = false
                if not silent then setStatus("Equipped team") end
                return true
            end
        end
    end
    return equipAnyFallbackUnit(silent)
end

unequipTeamForActiveRaid = function(silent)
    if RuntimeState.UnequippedForCurrentRaid then
        if not readCurrentTeamKeys() then return true end
    end
    snapshotTeamIfEquipped()
    RuntimeState.LastTeamAction = os.clock()
    pcall(function() SetTeamRemote:FireServer({}) end)
    task.wait(0.35)
    if not readCurrentTeamKeys() then
        RuntimeState.UnequippedForCurrentRaid = true
        RuntimeState.SubUnequippedForRaid2 = true
        if not silent then setStatus("Unequipped team inside Raid") end
        return true
    end
    return false
end

-- ==================== Mode, Counter & Power Scoring ====================
local function getActiveModeContext()
    if RuntimeState.GuildBossActive or RuntimeState.WantGuildBoss then
        return "GuildBoss", "guild_boss"
    end
    if RuntimeState.RushActive or RuntimeState.WantBossRush then
        return "BossRush", tostring(Config.RushId or "")
    end
    if Config.RaidMode ~= "None" or RuntimeState.WasInRaidFight then
        return "Raid", tostring(Config.BossKey or "")
    end
    if RuntimeState.StoryActive or Config.AutoStory then
        return "Story", tostring(Config.StoryStage or "")
    end
    return "General", ""
end

local function getCounterAdjustment(modeName, targetKey, charKey, info)
    local elem = detectUnitElement(charKey, info)
    local preferredElem = tostring(Config.TargetElement or "Auto")
    local adj = 0
    if preferredElem ~= "" and preferredElem ~= "Auto" then
        if elem == preferredElem then adj += 0.30
        elseif Config.AvoidWeakCounters and elem ~= "Neutral" then adj -= 0.30 end
    end
    local weakEl = getBossWeakElement(targetKey)
    if weakEl and elem ~= "Neutral" then
        if elem == weakEl then
            adj += 0.30
        elseif Config.AvoidWeakCounters and type(ElementsModule) == "table" and type(ElementsModule.Beats) == "table" then
            local beatsWeak = tostring(ElementsModule.Beats[elem:lower()] or ""):lower() == weakEl:lower()
            if not beatsWeak then adj -= 0.25 end
        end
    end
    if modeName == "BossRush" or modeName == "GuildBoss" then
        local role = detectUnitRole(charKey, info)
        if role == "DPS" then adj += 0.08 elseif role == "Healer" then adj += 0.05 end
    elseif modeName == "Story" then
        if detectUnitRole(charKey, info) == "DPS" then adj += 0.05 end
    end
    return adj
end

local function getUnitPowerScore(d, charKey, info)
    local power = unitPowerCache[charKey] or 1
    local modeName, targetKey = getActiveModeContext()
    return power * math.max(0.1, 1 + getCounterAdjustment(modeName, targetKey, charKey, info))
end

local function canThisAccountRunSmartEquip()
    if not Config.SmartAutoEquip then return false end
    if Config.LeaderOnlyAutoEquip and Config.RaidMode == "AutoJoinLeader" then
        return false
    end
    return true
end

local function buildSmartTeamForComp(candidates, maxSlots, compMode)
    local picked, used = {}, {}
    local function pickByRole(targetRole, limitCount)
        local added = 0
        for _, item in ipairs(candidates) do
            if added >= limitCount then break end
            if not used[item.key] and item.role == targetRole then
                picked[#picked + 1] = item.key
                used[item.key] = true
                added += 1
            end
        end
    end

    compMode = tostring(compMode or "MaxPower")
    if compMode == "MaxPower" then
        -- no forced roles: the fill loop below takes the strongest units
    elseif compMode == "DPSOnly" then
        pickByRole("DPS", maxSlots)
    elseif compMode == "DPS+Tank" then
        pickByRole("Tank", 1)
        pickByRole("DPS", math.max(0, maxSlots - #picked))
    elseif compMode == "DPS+Healer" then
        pickByRole("Healer", 1)
        pickByRole("DPS", math.max(0, maxSlots - #picked))
    else
        pickByRole("Tank", 1)
        pickByRole("Healer", 1)
        pickByRole("DPS", math.max(0, maxSlots - #picked))
    end

    for _, item in ipairs(candidates) do
        if #picked >= maxSlots then break end
        if not used[item.key] then
            picked[#picked + 1] = item.key
            used[item.key] = true
        end
    end

    return picked
end

local function getMaxTeamSlots(d, curTeam)
    local slots = 4
    if type(Defs) == "table" then
        local defMax = tonumber(Defs.TeamSize or Defs.MaxTeam or Defs.MaxTeamSize or Defs.TEAM_SIZE)
        if defMax and defMax >= 1 then slots = math.max(slots, defMax) end
    end
    if type(Meta) == "table" then
        if type(Meta.TeamSlots) == "function" then
            local ok, v = withGameIdentity(function() return Meta.TeamSlots(d) end)
            if ok and tonumber(v) and tonumber(v) >= 1 then slots = math.max(slots, tonumber(v)) end
        elseif type(Meta.MaxTeam) == "function" then
            local ok, v = withGameIdentity(function() return Meta.MaxTeam(d) end)
            if ok and tonumber(v) and tonumber(v) >= 1 then slots = math.max(slots, tonumber(v)) end
        elseif tonumber(Meta.MaxTeam) then
            slots = math.max(slots, tonumber(Meta.MaxTeam))
        end
    end
    if type(d) == "table" then
        local dMax = tonumber(d.teamSlots or d.maxTeam or d.maxSlots)
        if dMax and dMax >= 1 then slots = math.max(slots, dMax) end
    end
    slots = math.max(slots, #(curTeam or {}), #(Config.SavedSubTeam or {}))
    return math.clamp(slots, 1, 6)
end

local function sameTeamSet(a, b)
    if #(a or {}) ~= #(b or {}) then return false end
    local map = {}
    for _, k in ipairs(a) do map[k] = true end
    for _, k in ipairs(b) do if not map[k] then return false end end
    return true
end

local function equipBestUnits(silent, allowMember)
    if not allowMember and not canThisAccountRunSmartEquip() then
        return equipSavedTeam(silent)
    end

    local d = getPlayerData()
    local curTeam = readCurrentTeamKeys() or {}
    if type(d.owned) ~= "table" or next(d.owned) == nil then
        if not silent then setStatus("No owned units found") end
        return false
    end

    refreshUnitPowers(d, 20)

    local maxSlots = getMaxTeamSlots(d, curTeam)
    local candidates = {}
    for charKey, info in pairs(d.owned) do
        if type(charKey) == "string" and unitPowerCache[charKey] then
            candidates[#candidates + 1] = {
                key = charKey,
                role = detectUnitRole(charKey, info),
                score = getUnitPowerScore(d, charKey, info),
            }
        end
    end
    if #candidates == 0 then
        if not silent then setStatus("No valid units to equip") end
        return false
    end
    table.sort(candidates, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return tostring(a.key) < tostring(b.key)
    end)

    local bestTeam = buildSmartTeamForComp(candidates, maxSlots, Config.SmartTeamComp)

    if sameTeamSet(bestTeam, curTeam) then
        return true
    end

    local before = getTeamPower()
    local projected = teamPowerOf(d, bestTeam)
    local maxDrop = (tonumber(Config.MaxPowerDropPct) or 15) / 100
    if before > 0 and projected and projected < before * (1 - maxDrop) then
        if not silent then
            setStatus("Smart equip skipped: power " .. tostring(math.floor(before)) .. " -> " .. tostring(math.floor(projected)))
        end
        return false
    end

    if #curTeam > 0 and not RuntimeState.UsingBestTeam then
        Config.SavedSubTeam = curTeam
    end

    RuntimeState.LastTeamAction = os.clock()
    local bestExpected = #bestTeam
    for attempt = 1, 3 do
        pcall(function() SetTeamRemote:FireServer(bestTeam) end)
        task.wait(0.35)
        local afterTeam = readCurrentTeamKeys() or {}
        if sameTeamSet(afterTeam, bestTeam) or (attempt == 3 and #afterTeam > 0 and #afterTeam >= #curTeam) then
            RuntimeState.UsingBestTeam = true
            RuntimeState.SubUnequippedForRaid2 = false
            saveConfigProfile()
            if not silent then
                setStatus("Smart Equip (" .. tostring(Config.SmartTeamComp) .. ", " .. tostring(#afterTeam) .. "/" .. tostring(bestExpected) .. ") " .. tostring(math.floor(before)) .. " -> " .. tostring(math.floor(projected or 0)))
            end
            return true
        end
    end
    if not silent then setStatus("Failed to equip smart units") end
    return false
end

local function restoreSavedTeam(silent)
    if not RuntimeState.UsingBestTeam then return false end
    RuntimeState.UsingBestTeam = false
    if Config.AutoSelectedTeamPreset then
        return equipSelectedTeamPreset(silent, true)
    end
    if type(Config.SavedSubTeam) ~= "table" or #Config.SavedSubTeam == 0 then return false end
    RuntimeState.LastTeamAction = os.clock()
    pcall(function() SetTeamRemote:FireServer(Config.SavedSubTeam) end)
    task.wait(0.35)
    if not silent then setStatus("Restored saved team") end
    return true
end

local function equipBestAll(silent, force, allowMember)
    if not Config.AutoEquipBestForRush and not force then
        return equipSavedTeam(silent)
    end
    if not force and (os.clock() - (RuntimeState.LastBestEquipAt or 0)) < 30 then
        return true
    end
    RuntimeState.LastBestEquipAt = os.clock()
    return equipBestUnits(silent, allowMember)
end

local function unequipSubTeam(silent)
    if Config.RaidMode ~= "AutoJoinLeader" then return false end
    snapshotTeamIfEquipped()
    RuntimeState.LastTeamAction = os.clock()
    pcall(function() SetTeamRemote:FireServer({}) end)
    task.wait(0.35)
    if not readCurrentTeamKeys() then
        RuntimeState.SubUnequippedForRaid2 = true
        if not silent then setStatus("Unequipped sub team for Raid 1+") end
        return true
    end
    return false
end

local function hasNeededRaidMedals()
    if not Config.RaidMedalHunt then return false end
    local d = getPlayerData()
    local foundTarget = false
    for charKey in pairs(d.owned or {}) do
        if not (d.evo and d.evo[charKey]) then
            local req = Defs.AwakenReq and Defs.AwakenReq(charKey)
            local boss = Defs.MedalBoss and Defs.MedalBoss(charKey)
            if req and req.medal and boss == Config.BossKey then
                foundTarget = true
                if ((d.medals and d.medals[charKey]) or 0) < req.medal then return false end
            end
        end
    end
    return foundTarget
end

local function createAndStartRaid(isSolo)
    keepGameRaidAutoOn()
    local freshParty = (PartyState.count > 0) and ((os.clock() - PartyState.at) <= 10)
    if freshParty then
        RuntimeState.InActiveParty = true
        safeInvoke(RaidRemote, "start", nil, nil)
        return true
    end

    local diffIdx = math.clamp(tonumber(Config.DifficultyIndex) or 2, 1, 3)
    local bossKey = Config.BossKey or RaidOnlyKeys[1] or "raid_gun"
    local res = safeInvoke(RaidRemote, "create", diffIdx, bossKey)
    if isRemoteSuccess(res) then
        RuntimeState.InActiveParty = true
        RuntimeState.PartyCreatedAt = os.clock()
        RuntimeState.RaidRoundCount = 0
        RuntimeState.RevivesUsed = 0
        markProgress("raid_created")

        if not isSolo and #Config.Members > 0 then
            local lobbyWait = tonumber(Config.LobbyWait) or 20
            local waitStart = os.clock()
            while (os.clock() - waitStart) < lobbyWait and isAlive() do
                local allIn, inCount, total = true, 0, 0
                for _, name in ipairs(Config.Members) do
                    local plr = (not isIgnoredMember(name)) and Players:FindFirstChild(name) or nil
                    if plr then
                        total += 1
                        local inP = PartyState.ids[plr.UserId] or PartyState.names[plr.Name:lower()]
                        if inP then inCount += 1 else allIn = false end
                    end
                end
                setStatus("Lobby: " .. inCount .. "/" .. total .. " joined (" .. math.floor(lobbyWait - (os.clock() - waitStart)) .. "s left)")
                markProgress("lobby_waiting")
                if allIn then break end
                task.wait(0.25)
            end
        else
            task.wait(0.25)
        end

        if not isAlive() then return false end
        safeInvoke(RaidRemote, "start", nil, nil)
        keepGameRaidAutoOn()
        return true
    end
    return false
end

local function forceRestartRaid()
    leaveRaidNow()
    task.wait(0.35)
    if Config.RaidMode == "SoloRaid" then
        createAndStartRaid(true)
    elseif Config.RaidMode == "AutoCreateLeader" then
        createAndStartRaid(false)
    end
    setStatus("Force restarted raid")
end

local function findLeaderPartyId(leaderName)
    local res = safeInvoke(RaidRemote, "list")
    RuntimeState.LastList = res
    if not (res and type(res.parties) == "table") then return nil end
    local target = tostring(leaderName):lower()
    for _, p in ipairs(res.parties) do
        if tostring(p.leader or ""):lower() == target and p.id ~= nil then return p.id end
    end
    return nil
end

local function getBestClearedStory()
    local d = getPlayerData()
    for diffIdx = #StoryModule.Diffs, 1, -1 do
        if StoryModule.DiffUnlocked(d, diffIdx) then
            local prog = StoryModule.Prog(d, diffIdx)
            for stg = StoryModule.Count, 1, -1 do
                if (prog[stg] or 0) > 0 then return stg, diffIdx end
            end
        end
    end
    return 1, 1
end

-- ==================== SILO ADAPTER (replaces the APL window) ====================
-- Every APL control (toggle / choice row / dropdown / button / input / live monitor) is registered as a SILO
-- hub feature. Each old APL tab is its own category; card titles are section headers.
local PAGE = "General" -- category that newly registered controls go into
local Features = {}
local registry = {}   -- functions that re-read a control from Config (used after "Import Settings")

local function fire(binders, ...)
    for _, b in ipairs(binders) do pcall(b, ...) end
end
local function warnErr(where, err)
    warn("[APL] " .. tostring(where) .. ": " .. tostring(err))
end
local function initOf(v)
    if type(v) == "function" then
        local ok, r = pcall(v)
        if ok then return r end
        return nil
    end
    return v
end
local function refreshAll()
    for _, fn in ipairs(registry) do pcall(fn) end
end

local function stripBtnText(t)
    t = tostring(t or "")
    t = t:gsub("^%s+", "")
    t = t:gsub("%s+v$", "")
    t = t:gsub("%s+$", "")
    return t
end
local function normLabel(s)
    s = tostring(s or "")
    s = s:gsub("^%[.%] ", "")
    s = s:gsub("%s+%(You%)$", "")
    return s
end

local pageTitle = {}
local RaidPage, StoryPage, BossesPage, CombatPage, LootPage, ConfigsPage = {}, {}, {}, {}, {}, {}
pageTitle[RaidPage] = "Raid"
pageTitle[StoryPage] = "Story"
pageTitle[BossesPage] = "Bosses"
pageTitle[CombatPage] = "Combat"
pageTitle[LootPage] = "Loot"
pageTitle[ConfigsPage] = "Config"

local function AddSection(text)
    Features[#Features + 1] = {page = PAGE, kind = "section", label = tostring(text)}
end

local function MakeCard(page, titleText)
    PAGE = pageTitle[page] or PAGE -- switch category
    if titleText then AddSection(titleText) end
    return page, function() return 0 end
end

-- info line; returns a setter that updates the text live
local function AddInfo(text, lines)
    local binders = {}
    local f = {page = PAGE, kind = "info", label = tostring(text), lines = lines or 2,
        bind = function(fn) binders[#binders + 1] = fn end}
    Features[#Features + 1] = f
    return function(t)
        f.label = tostring(t)
        fire(binders, f.label)
    end
end

local function MakeToggle(_, _, text, initial, onChanged)
    local binders = {}
    local value = initOf(initial) == true
    local f = {page = PAGE, kind = "toggle", label = text, bind = function(fn) binders[#binders + 1] = fn end}
    local function setVisual(s)
        value = s == true
        fire(binders, value)
    end
    f.get = function()
        if type(initial) == "function" then value = initOf(initial) == true end
        return value
    end
    f.set = function(v)
        value = v == true
        local ok, err = pcall(function()
            if onChanged then onChanged(value, setVisual) end
        end)
        if not ok then warnErr(text, err) end
        saveConfigProfile()
    end
    Features[#Features + 1] = f
    registry[#registry + 1] = function() setVisual(f.get()) end
    return setVisual
end

local function MakeChoiceRow(_, _, labelText, choices, initial, onChanged)
    local binders, opts = {}, {}
    for _, c in ipairs(choices) do opts[#opts + 1] = tostring(c) end
    local cur = tostring(initOf(initial) or opts[1])
    local f = {page = PAGE, kind = "cycle", label = labelText, opts = {options = opts},
        bind = function(fn) binders[#binders + 1] = fn end}
    f.get = function()
        if type(initial) == "function" then
            local v = initOf(initial)
            if v ~= nil then cur = tostring(v) end
        end
        return cur
    end
    f.set = function(v)
        cur = tostring(v)
        local ok, err = pcall(function()
            if onChanged then onChanged(cur) end
        end)
        if not ok then warnErr(labelText, err) end
        saveConfigProfile()
        fire(binders, cur)
    end
    Features[#Features + 1] = f
    registry[#registry + 1] = function() fire(binders, f.get()) end
end

local function MakeActionBtn(_, _, text, _, onClick)
    local proxy = setmetatable({}, {
        __index = function(_, k) if k == "Parent" then return true end end,
        __newindex = function() end,
    })
    Features[#Features + 1] = {page = PAGE, kind = "button", label = text, set = function()
        local ok, err = pcall(function()
            if onClick then onClick(proxy) end
        end)
        if not ok then warnErr(text, err) end
    end}
    return proxy
end

-- dropdown -> cycle button with a live option list (labels), values stay the original values
local function MakeDropdownRow(_, _, labelText, getOptions, currentText, onPicked, exTxt, onEx, ex2Txt, onEx2)
    local binders, opts, byLabel = {}, {}, {}
    local curText = stripBtnText(initOf(currentText))
    local f = {page = PAGE, kind = "cycle", label = labelText, opts = {options = opts, wide = true},
        bind = function(fn) binders[#binders + 1] = fn end}

    local function rebuild()
        table.clear(opts)
        table.clear(byLabel)
        local ok, list = pcall(getOptions)
        if ok and type(list) == "table" then
            for _, it in ipairs(list) do
                local lbl = tostring(it.label)
                opts[#opts + 1] = lbl
                byLabel[lbl] = it
            end
        end
    end
    local function matchLabel(text)
        local nt = normLabel(text):lower()
        for _, lbl in ipairs(opts) do
            local it = byLabel[lbl]
            if normLabel(lbl):lower() == nt or tostring(it.value):lower() == nt then return lbl end
        end
        for _, lbl in ipairs(opts) do
            if normLabel(lbl):lower():sub(1, #nt + 2) == nt .. " (" then return lbl end
        end
        return nil
    end
    f.get = function()
        rebuild()
        if type(currentText) == "function" then curText = stripBtnText(initOf(currentText)) end
        return matchLabel(curText) or curText
    end

    -- stands in for the old dropdown button (onPicked sets btn.Text = "  label  v")
    local proxy = setmetatable({}, {
        __index = function(_, k)
            if k == "Parent" then return true end
            if k == "Text" then return "  " .. curText .. "  v" end
        end,
        __newindex = function(_, k, v)
            if k == "Text" then
                curText = stripBtnText(v)
                fire(binders, f.get())
            end
        end,
    })

    f.set = function(label)
        local it = byLabel[label]
        if not it then
            rebuild()
            it = byLabel[label]
        end
        if not it then return end
        curText = tostring(it.label)
        local ok, err = pcall(onPicked, it.value, it.label, proxy)
        if not ok then warnErr(labelText, err) end
        saveConfigProfile()
        fire(binders, f.get())
    end
    Features[#Features + 1] = f
    registry[#registry + 1] = function() fire(binders, f.get()) end

    if exTxt then
        Features[#Features + 1] = {page = PAGE, kind = "button", label = labelText .. ": " .. exTxt,
            set = function() if onEx then pcall(onEx) end end}
    end
    if ex2Txt then
        Features[#Features + 1] = {page = PAGE, kind = "button", label = labelText .. ": " .. ex2Txt,
            set = function() if onEx2 then pcall(onEx2) end end}
    end
    return proxy
end

-- text box; returns a setter that puts text into the box
local function MakeInput(text, placeholder, initial, onSet)
    local binders = {}
    local value = tostring(initOf(initial) or "")
    local f = {page = PAGE, kind = "input", label = text, placeholder = placeholder, opts = {commitOnBlur = true},
        bind = function(fn) binders[#binders + 1] = fn end}
    f.get = function() return value end
    f.set = function(t)
        value = tostring(t or "")
        local ok, err = pcall(function()
            if onSet then onSet(value) end
        end)
        if not ok then warnErr(text, err) end
    end
    Features[#Features + 1] = f
    return function(t)
        value = tostring(t or "")
        fire(binders, value)
    end
end

-- ==================== Status + Pause ====================
do
    local statusText = "Status: " .. (Config.RaidMode == "None" and "Idle" or tostring(Config.RaidMode))
    local lastText = "starting"
    AddSection("Status")
    local pushStatus = AddInfo(statusText .. "\n" .. lastText, 2)
    statusLabel = setmetatable({}, {
        __index = function(_, k) if k == "Parent" then return true end end,
        __newindex = function(_, k, v)
            if k == "Text" then
                statusText = tostring(v)
                pushStatus(statusText .. "\n" .. lastText)
            end
        end,
    })
    MakeToggle(nil, nil, "Pause All Automation", function() return Config.Paused == true end, function(v)
        Config.Paused = v
        if not v then markProgress("resumed") end
    end)
    task.spawn(function()
        while isAlive() do
            local age = os.time() - RuntimeState.LastProgressAt
            local wTag = RuntimeState.CurrentWave > 0 and ("W" .. tostring(RuntimeState.CurrentWave) .. (RuntimeState.CurrentWaveHasBoss and "B" or "")) or ""
            lastText = tostring(RuntimeState.LastReason) .. (wTag ~= "" and (" [" .. wTag .. "]") or "") .. "  " .. tostring(age) .. "s ago"
            pushStatus(statusText .. "\n" .. lastText)
            task.wait(1)
        end
    end)
end

-- ==================== 1. Fast Raid ====================
do
    local modeCard, mOrd = MakeCard(RaidPage, "1. Choose Role (Lobby Unequip + Always Auto Raid)", TH.Gold)
    local setLeaderVis, setJoinVis, setSoloVis

    local function setRaidMode(newMode)
        Config.RaidMode = newMode
        if setLeaderVis then setLeaderVis(newMode == "AutoCreateLeader") end
        if setJoinVis   then setJoinVis(newMode == "AutoJoinLeader") end
        if setSoloVis   then setSoloVis(newMode == "SoloRaid") end

        if newMode == "AutoCreateLeader" then
            Config.LeaderName = LocalPlayer.Name
            RuntimeState.InActiveParty = false
            keepGameRaidAutoOn()
            markProgress("mode_leader")
            setStatus("Auto Create Leader ON (Auto Raid ON)")
        elseif newMode == "AutoJoinLeader" then
            RuntimeState.SubUnequippedForRaid2 = false
            RuntimeState.UnequippedForCurrentRaid = false
            RuntimeState.RaidRoundCount = 0
            RuntimeState.InActiveParty = false
            keepGameRaidAutoOn()
            markProgress("mode_join")
            setStatus("Auto Join with Leader ON (Lobby Unequip)")
        elseif newMode == "SoloRaid" then
            RuntimeState.InActiveParty = false
            keepGameRaidAutoOn()
            markProgress("mode_solo")
            setStatus("Solo Raid ON")
        else
            setStatus("Idle")
        end
        saveConfigProfile()
    end

    setLeaderVis = MakeToggle(modeCard, mOrd, "Auto Create Leader (Always Auto Raid)", function() return Config.RaidMode == "AutoCreateLeader" end, function(v)
        setRaidMode(v and "AutoCreateLeader" or "None")
    end)
    setJoinVis = MakeToggle(modeCard, mOrd, "Auto Join with Leader (Lobby Unequip)", function() return Config.RaidMode == "AutoJoinLeader" end, function(v)
        setRaidMode(v and "AutoJoinLeader" or "None")
    end)
    setSoloVis = MakeToggle(modeCard, mOrd, "Solo Raid (Enter Alone)", function() return Config.RaidMode == "SoloRaid" end, function(v)
        setRaidMode(v and "SoloRaid" or "None")
    end)

    local teamSlotCard, tsOrd = MakeCard(RaidPage, "Team 1 / 2 / 3 / 4 Slot (Unequip Inside Raid)", TH.Cyan)
    MakeToggle(teamSlotCard, tsOrd, "Enable Selected Team (Unequip When In Raid)", function() return Config.AutoSelectedTeamPreset == true end, function(v)
        Config.AutoSelectedTeamPreset = v
        RuntimeState.UnequippedForCurrentRaid = false
        if v then
            local inFight = select(1, isRaidUiActive())
            if inFight then
                unequipTeamForActiveRaid(false)
            else
                equipSelectedTeamPreset(false, true)
            end
        end
    end)
    MakeChoiceRow(teamSlotCard, tsOrd, "Team Slot", { "Team 1", "Team 2", "Team 3", "Team 4" }, function() return "Team " .. tostring(Config.SelectedTeamSlot or 1) end, function(v)
        local s = tonumber(v:match("%d+")) or 1
        Config.SelectedTeamSlot = s
        if TeamSlotRemote then
            pcall(function() TeamSlotRemote:FireServer(s) end)
        end
        if Config.AutoSelectedTeamPreset then
            local inFight = select(1, isRaidUiActive())
            if not inFight then
                equipSelectedTeamPreset(false, true)
            end
        end
    end)
    MakeActionBtn(teamSlotCard, tsOrd, "Save Current Team to Selected Slot", TH.Green, function()
        saveCurrentTeamToSlot(Config.SelectedTeamSlot)
    end)

    -- Party Monitor (Live): two live text lines instead of the old row widgets
    MakeCard(RaidPage, "Party Monitor (Live)", TH.Green)
    local setMonSummary = AddInfo("Idle", 1)
    local setMonRows = AddInfo("...", 6)

    local function monStatusFor(name)
        local plr = Players:FindFirstChild(name)
        if not plr then return "OFFLINE" end
        if isIgnoredMember(name) then return "IGNORED" end
        local fresh = (PartyState.count > 0) and ((os.clock() - PartyState.at) <= 12)
        if not fresh then return "ONLINE" end
        if PartyState.ids[plr.UserId] or PartyState.names[plr.Name:lower()] then return "IN RAID" end
        return "NOT IN RAID"
    end

    local function monNames()
        local list = { LocalPlayer.Name }
        if Config.RaidMode == "AutoJoinLeader" and Config.LeaderName ~= "" and Config.LeaderName ~= LocalPlayer.Name then
            list[#list + 1] = Config.LeaderName
        end
        for _, n in ipairs(Config.Members) do
            if n ~= "" and not table.find(list, n) then list[#list + 1] = n end
        end
        return list
    end

    task.spawn(function()
        while isAlive() do
            local names = monNames()
            local inCount, lines = 0, {}
            for _, nm in ipairs(names) do
                local txt = monStatusFor(nm)
                if txt == "IN RAID" then inCount += 1 end
                local tag = ""
                if nm == LocalPlayer.Name then tag = " (You)"
                elseif Config.RaidMode == "AutoJoinLeader" and nm == Config.LeaderName then tag = " (Leader)" end
                lines[#lines + 1] = nm .. tag .. "  -  " .. txt
            end
            local modeTxt = (Config.RaidMode == "AutoCreateLeader" and "Leader") or (Config.RaidMode == "AutoJoinLeader" and "Member")
                or (Config.RaidMode == "SoloRaid" and "Solo") or "Idle"
            local eqTag = readCurrentTeamKeys() and "TEAM_ON" or "TEAM_EMPTY"
            setMonSummary(modeTxt .. "  -  " .. tostring(inCount) .. "/" .. tostring(#names) .. " in raid  -  round " .. tostring(RuntimeState.RaidRoundCount) .. "  -  " .. eqTag)
            setMonRows(table.concat(lines, "\n"))
            task.wait(1.5)
        end
    end)

    local setCard, sOrd = MakeCard(RaidPage, "2. Raid Settings", TH.Gold)
    MakeDropdownRow(setCard, sOrd, "Leader Name", function()
        local t = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            t[#t + 1] = { label = plr.Name .. (plr == LocalPlayer and " (You)" or ""), value = plr.Name }
        end
        return t
    end, function() return Config.LeaderName end, function(val, _, btn)
        Config.LeaderName = tostring(val)
        btn.Text = "  " .. Config.LeaderName .. "  v"
    end)

    -- Members: type a player name to add / remove it (the old multi-select popup can't be shown in the hub)
    local setMembersInfo
    local function membersText()
        if #Config.Members == 0 then return "Members: none (optional - the leader waits for these players)" end
        return "Members (" .. #Config.Members .. "): " .. table.concat(Config.Members, ", ")
    end
    local function refreshMembers()
        if setMembersInfo then setMembersInfo(membersText()) end
    end
    local function resolvePlayerName(q)
        q = tostring(q or ""):lower()
        q = q:gsub("^%s+", "")
        q = q:gsub("%s+$", "")
        if q == "" then return nil end
        local best
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local n, d = plr.Name:lower(), plr.DisplayName:lower()
                if n == q or d == q then return plr.Name end
                if not best and (n:sub(1, #q) == q or d:sub(1, #q) == q) then best = plr.Name end
            end
        end
        return best
    end
    setMembersInfo = AddInfo(membersText(), 2)
    registry[#registry + 1] = refreshMembers
    local setMemberBox
    setMemberBox = MakeInput("Add / Remove Member (player name)", "player name", "", function(text)
        if tostring(text or ""):gsub("%s+", "") == "" then return end
        local name = resolvePlayerName(text)
        if not name then
            setStatus("No player in this server matches \"" .. tostring(text) .. "\"")
        else
            local idx = table.find(Config.Members, name)
            if idx then
                table.remove(Config.Members, idx)
                setStatus("Removed member " .. name)
            else
                table.insert(Config.Members, name)
                setStatus("Added member " .. name)
            end
            saveConfigProfile()
        end
        refreshMembers()
        setMemberBox("")
    end)
    MakeActionBtn(setCard, sOrd, "Members: Refresh Server Players", TH.Cyan, function()
        refreshMembers()
        setStatus("Refreshed server players (" .. #Players:GetPlayers() .. " online)")
    end)
    MakeActionBtn(setCard, sOrd, "Members: Clear All", TH.Green, function()
        table.clear(Config.Members)
        refreshMembers()
        saveConfigProfile()
    end)

    MakeDropdownRow(setCard, sOrd, "Difficulty", function()
        local t = {}
        for i = 1, math.min(3, #RaidModule.Diffs) do
            t[#t + 1] = { label = tostring(i) .. " - " .. tostring(RaidModule.Diffs[i].name), value = i }
        end
        return t
    end, function()
        return tostring(Config.DifficultyIndex) .. " - " .. tostring(RaidModule.Diffs[Config.DifficultyIndex] and RaidModule.Diffs[Config.DifficultyIndex].name or "NIGHTMARE")
    end, function(val, lbl, btn)
        Config.DifficultyIndex = tonumber(val) or 2
        btn.Text = "  " .. lbl .. "  v"
    end)

    MakeDropdownRow(setCard, sOrd, "Raid Boss", function()
        local t = {}
        for _, k in ipairs(RaidOnlyKeys) do
            local def = RaidModule.Bosses and RaidModule.Bosses[k]
            t[#t + 1] = { label = tostring(def and def.name or k) .. " (" .. k .. ")", value = k }
        end
        return t
    end, function()
        local def = RaidModule.Bosses and RaidModule.Bosses[Config.BossKey]
        return tostring(def and def.name or Config.BossKey)
    end, function(val, lbl, btn)
        Config.BossKey = tostring(val)
        btn.Text = "  " .. lbl .. "  v"
    end)

    MakeChoiceRow(setCard, sOrd, "Lobby Wait", { "10s", "20s", "40s" }, function() return tostring(Config.LobbyWait or 20) .. "s" end, function(v)
        Config.LobbyWait = tonumber(v:match("%d+")) or 20
    end)

    MakeToggle(setCard, sOrd, "Auto Vote Leader Pet", function() return Config.AutoVoteLeaderPet == true end, function(v) Config.AutoVoteLeaderPet = v end)
    MakeToggle(setCard, sOrd, "Stop When Awakening Medals Owned", function() return Config.RaidMedalHunt == true end, function(v) Config.RaidMedalHunt = v end)

    MakeActionBtn(setCard, sOrd, "Leave Raid Now", TH.Cyan, function()
        leaveRaidNow()
        setStatus("Left Raid")
    end)
    MakeActionBtn(setCard, sOrd, "Force Restart Raid", TH.Purple, function()
        forceRestartRaid()
    end)
    MakeActionBtn(setCard, sOrd, "Reset Ignored Members", TH.Gold, function()
        table.clear(RuntimeState.IgnoredUntil)
        table.clear(RuntimeState.DropStrikes)
        setStatus("Ignored members cleared")
    end)
end

-- ==================== 2. Story ====================
do
    local card, ord = MakeCard(StoryPage, "Auto Story", TH.Cyan)
    MakeToggle(card, ord, "Enable Auto Story", function() return Config.AutoStory == true end, function(v)
        Config.AutoStory = v
        RuntimeState.StoryActive = false
        if v then markProgress("story_enabled") end
        pcall(function() SettingRemote:FireServer("storyAuto", v and (Config.StoryMode == "Progress" and true or "repeat") or false) end)
    end)
    MakeChoiceRow(card, ord, "Mode", { "Progress", "RepeatSelected", "BestCleared" }, function() return Config.StoryMode end, function(v) Config.StoryMode = v end)
    MakeDropdownRow(card, ord, "Chapter", function()
        local t = {}
        for i, ch in ipairs(StoryModule.Chapters or {}) do t[#t + 1] = { label = "Ch " .. i .. " - " .. tostring(ch.name), value = i } end
        return t
    end, function()
        local ch = StoryModule.Chapters and StoryModule.Chapters[Config.StoryChapter]
        return "Ch " .. tostring(Config.StoryChapter) .. " - " .. tostring(ch and ch.name or "Chapter")
    end, function(val, lbl, btn)
        Config.StoryChapter = tonumber(val) or 1
        Config.StoryStage = (Config.StoryChapter - 1) * (StoryModule.PerChapter or 5) + 1
        btn.Text = "  " .. lbl .. "  v"
    end)
    MakeDropdownRow(card, ord, "Stage", function()
        local t = {}
        local per = StoryModule.PerChapter or 5
        local startIdx = (Config.StoryChapter - 1) * per + 1
        for i = 0, per - 1 do
            local stg = StoryModule.Stage(startIdx + i)
            if stg then t[#t + 1] = { label = tostring(stg.code) .. " - " .. tostring(stg.name), value = startIdx + i } end
        end
        return t
    end, function()
        local stg = StoryModule.Stage(Config.StoryStage)
        return stg and (tostring(stg.code) .. " - " .. tostring(stg.name)) or "1-1"
    end, function(val, lbl, btn)
        Config.StoryStage = tonumber(val) or 1
        btn.Text = "  " .. lbl .. "  v"
    end)
    MakeDropdownRow(card, ord, "Difficulty", function()
        local t, d = {}, getPlayerData()
        for i, diff in ipairs(StoryModule.Diffs or {}) do
            t[#t + 1] = { label = tostring(i) .. " - " .. tostring(diff.name) .. (StoryModule.DiffUnlocked(d, i) and "" or " [Locked]"), value = i }
        end
        return t
    end, function()
        local sd = StoryModule.Diffs and StoryModule.Diffs[Config.StoryDiff]
        return tostring(Config.StoryDiff) .. " - " .. tostring(sd and sd.name or "NORMAL")
    end, function(val, lbl, btn)
        Config.StoryDiff = tonumber(val) or 1
        btn.Text = "  " .. lbl .. "  v"
    end)
    MakeToggle(card, ord, "Story Power Gate", function() return Config.StoryPowerGate == true end, function(v) Config.StoryPowerGate = v end)
end

-- ==================== 3. Boss Modes ====================
do
    local prioCard, pOrd = MakeCard(BossesPage, "Priority Queue (Cooldown Modes > Infinite Raid)", TH.Gold)
    MakeChoiceRow(prioCard, pOrd, "Priority", { "Guild>Rush>Raid", "Rush>Guild>Raid" }, function() return tostring(Config.PriorityOrder or "Guild>Rush>Raid") end, function(v)
        Config.PriorityOrder = tostring(v)
    end)
    MakeToggle(prioCard, pOrd, "Auto Guild Boss (When Ready)", function() return Config.AutoGuildBoss == true end, function(v)
        Config.AutoGuildBoss = v
        if v then markProgress("guild_boss_enabled") else clearGuildBossState("guild_boss_off") end
    end)
    MakeChoiceRow(prioCard, pOrd, "Guild CD (Min)", { "30", "60", "120" }, function() return tostring(Config.GuildBossCooldownMin or 60) end, function(v)
        Config.GuildBossCooldownMin = tonumber(v) or 60
    end)

    local card, ord = MakeCard(BossesPage, "Boss Rush & World Boss", TH.Purple)
    MakeToggle(card, ord, "Enable Auto Boss Rush", function() return Config.AutoBossRush == true end, function(v)
        Config.AutoBossRush = v
        clearSideModeStuck(v and "rush_enabled" or "rush_disabled")
    end)
    MakeToggle(card, ord, "Priority: Leave Raid for Boss Rush", function() return Config.RushPriorityOverRaid == true end, function(v)
        Config.RushPriorityOverRaid = v
        if not v then
            RuntimeState.WantBossRush = false
            RuntimeState.PriorityWaitStartedAt = 0
        end
    end)
    MakeToggle(card, ord, "Auto Equip Best Units for Rush", function() return Config.AutoEquipBestForRush == true end, function(v)
        Config.AutoEquipBestForRush = v
    end)
    MakeChoiceRow(card, ord, "Rush CD (Min)", { "30", "60", "90" }, function() return tostring(Config.RushCooldownMinutes or 60) end, function(v)
        Config.RushCooldownMinutes = tonumber(v) or 60
    end)
    MakeChoiceRow(card, ord, "Rush Cap (Sec)", { "30", "45", "60" }, function() return tostring(Config.RushMaxSeconds or 45) end, function(v)
        Config.RushMaxSeconds = tonumber(v) or 45
    end)
    MakeDropdownRow(card, ord, "Rush Tier", function()
        local t = {}
        for _, r in ipairs(BossRushModule.Rushes or {}) do t[#t + 1] = { label = tostring(r.name), value = r.id } end
        return t
    end, function() return tostring(Config.RushId) end, function(val, lbl, btn)
        Config.RushId = tostring(val)
        btn.Text = "  " .. lbl .. "  v"
    end)
    MakeChoiceRow(card, ord, "Bank After", { "3", "5", "7", "10" }, function() return tostring(Config.RushBankAfter) end, function(v) Config.RushBankAfter = tonumber(v) or 5 end)
    MakeToggle(card, ord, "Rush Power Gate", function() return Config.RushPowerGate == true end, function(v) Config.RushPowerGate = v end)
    MakeToggle(card, ord, "Auto World Boss", function() return Config.AutoWorldBoss == true end, function(v) Config.AutoWorldBoss = v if v then markProgress("wb_enabled") end end)
    MakeChoiceRow(card, ord, "Secret Boss", { "Fight", "Ignore" }, function() return Config.SecretBossMode end, function(v)
        Config.SecretBossMode = v
        pcall(function() SettingRemote:FireServer("opt", { "sbAuto", v == "Fight" }) SettingRemote:FireServer("opt", { "sbIgnore", v == "Ignore" }) end)
    end)
end

-- ==================== 4. Combat, Revive & Roll ====================
do
    local card, ord = MakeCard(CombatPage, "Combat, Revive & Roll", TH.Green)
    MakeToggle(card, ord, "Game Auto Battle", function() return Config.GameAutoBattle == true end, function(v) Config.GameAutoBattle = v pcall(function() SettingRemote:FireServer("auto", v) end) end)
    MakeChoiceRow(card, ord, "Speed", { "1x", "2x", "3x" }, function() return tostring(Config.BattleSpeed) .. "x" end, function(v)
        local spd = tonumber(v:match("%d+")) or 2 Config.BattleSpeed = spd pcall(function() SettingRemote:FireServer("speed", spd) end)
    end)
    MakeToggle(card, ord, "Auto Specials", function() return Config.AutoSpecials == true end, function(v) Config.AutoSpecials = v end)
    MakeChoiceRow(card, ord, "Special When", { "BossOnly", "Always", "Wave1", "Wave2", "Wave1+2" }, function() return tostring(Config.SpecialTiming or "BossOnly") end, function(v)
        Config.SpecialTiming = tostring(v)
    end)
    MakeToggle(card, ord, "Auto Gear Abilities", function() return Config.AutoGearAbilities == true end, function(v) Config.AutoGearAbilities = v end)
    MakeChoiceRow(card, ord, "Gear When", { "BossOnly", "Always", "Wave1", "Wave2", "Wave1+2" }, function() return tostring(Config.GearTiming or "BossOnly") end, function(v)
        Config.GearTiming = tostring(v)
    end)
    MakeToggle(card, ord, "Auto Retry on Defeat", function() return Config.AutoRetry == true end, function(v) Config.AutoRetry = v end)
    MakeToggle(card, ord, "Auto Use Revive Tokens", function() return Config.AutoReviveToken == true end, function(v) Config.AutoReviveToken = v end)
    MakeToggle(card, ord, "Auto Give Up (No Token)", function() return Config.AutoGiveUp == true end, function(v) Config.AutoGiveUp = v end)
    MakeToggle(card, ord, "Auto Summon (Roll)", function() return Config.AutoRoll == true end, function(v) Config.AutoRoll = v end)
    MakeDropdownRow(card, ord, "Roll Banner", function()
        return RollBannersList
    end, function() return tostring(Config.RollBanner or "cloverrivals") end, function(val, lbl, btn)
        Config.RollBanner = tostring(val)
        btn.Text = "  " .. lbl .. "  v"
    end)
    MakeChoiceRow(card, ord, "Roll Count", { "1", "10", "50" }, function() return tostring(Config.RollCount) end, function(v) Config.RollCount = tonumber(v) or 50 end)
    MakeChoiceRow(card, ord, "Roll Mode", { "normal", "free" }, function() return tostring(Config.RollMode) end, function(v) Config.RollMode = tostring(v) end)
end

-- ==================== 5. Gear, Smart Auto-Equip & Claims ====================
do
    local smartCard, smOrd = MakeCard(LootPage, "Smart Auto-Equip (Identity 2 Meta.TeamPower)", TH.Gold)
    MakeToggle(smartCard, smOrd, "Enable Smart Auto-Equip", function() return Config.SmartAutoEquip == true end, function(v)
        Config.SmartAutoEquip = v
    end)
    MakeToggle(smartCard, smOrd, "Auto Equip Gear by Role (Experimental)", function() return Config.AutoEquipRoleGear == true end, function(v)
        Config.AutoEquipRoleGear = v
    end)
    MakeToggle(smartCard, smOrd, "Leader Only Smart Equip (No Member Overlap)", function() return Config.LeaderOnlyAutoEquip == true end, function(v)
        Config.LeaderOnlyAutoEquip = v
    end)
    MakeToggle(smartCard, smOrd, "Avoid Weak Elements vs Boss/Mode", function() return Config.AvoidWeakCounters == true end, function(v)
        Config.AvoidWeakCounters = v
    end)
    MakeDropdownRow(smartCard, smOrd, "Target Element", function()
        return {
            { label = "Auto (Boss Weakness / Mode)", value = "Auto" },
            { label = "Fire", value = "Fire" },
            { label = "Water", value = "Water" },
            { label = "Nature", value = "Nature" },
            { label = "Light", value = "Light" },
            { label = "Dark", value = "Dark" },
        }
    end, function() return tostring(Config.TargetElement or "Auto") end, function(val, lbl, btn)
        Config.TargetElement = tostring(val)
        btn.Text = "  " .. lbl .. "  v"
    end)
    MakeChoiceRow(smartCard, smOrd, "Team Comp", { "MaxPower", "DPSOnly", "DPS+Tank", "DPS+Healer", "DPS+Tank+Healer" }, function() return tostring(Config.SmartTeamComp or "MaxPower") end, function(v)
        Config.SmartTeamComp = tostring(v)
    end)
    MakeActionBtn(smartCard, smOrd, "Apply Smart Comp Now", TH.Gold, function()
        unitPowerAt = 0
        equipBestUnits(false, true)
    end)

    local card, ord = MakeCard(LootPage, "Auto Claims", TH.Cyan)
    MakeToggle(card, ord, "Auto Claim Daily, Quests & Index", function() return Config.AutoClaimAll == true end, function(v) Config.AutoClaimAll = v end)
    MakeToggle(card, ord, "Auto Open World & Guild Loot Bags", function() return Config.AutoOpenLootBags == true end, function(v) Config.AutoOpenLootBags = v end)

    local gCard, gOrd = MakeCard(LootPage, "Auto Gear, Pet & Crest (Verified)", TH.Green)
    MakeToggle(gCard, gOrd, "Auto Upgrade Equipped Gear", function() return Config.AutoUpgradeGear == true end, function(v) Config.AutoUpgradeGear = v end)
    MakeToggle(gCard, gOrd, "Auto Reforge Equipped Gear", function() return Config.AutoReforgeGear == true end, function(v) Config.AutoReforgeGear = v end)
    MakeChoiceRow(gCard, gOrd, "Reforge Grade", { "A", "S" }, function() return tostring(Config.ReforgeTargetGrade or "S") end, function(v) Config.ReforgeTargetGrade = tostring(v) end)
    MakeToggle(gCard, gOrd, "Auto Roll Team Crests", function() return Config.AutoRollCrests == true end, function(v) Config.AutoRollCrests = v end)
    MakeChoiceRow(gCard, gOrd, "Crest Tier", { "4", "5" }, function() return tostring(Config.CrestTargetTier or 5) end, function(v) Config.CrestTargetTier = tonumber(v) or 5 end)
    MakeToggle(gCard, gOrd, "Auto Hatch Beast Eggs", function() return Config.AutoHatchBeastEggs == true end, function(v) Config.AutoHatchBeastEggs = v end)
end

-- ==================== 6. Account Config & Share ====================
-- (APL's own window options - UI scale, opacity, window position, mobile button, hold UI, hide key - are not
--  needed here: the SILO window and its Settings tab cover all of that.)
do
    local card, ord = MakeCard(ConfigsPage, "Account Config (Auto-Save) & Share", TH.Gold)
    AddInfo("This account's own config: " .. ACCOUNT_PROFILE .. ".json\nSaved automatically on every change. It only works for " .. LocalPlayer.Name .. "; a new account gets its own config on first run.", 3)

    local codeValue = ""
    local setCodeBox = MakeInput("Settings Code (APL1:...)", "paste a shared code", "", function(text)
        codeValue = tostring(text or "")
    end)

    MakeActionBtn(card, ord, "Export My Settings (Copy Code)", TH.Green, function()
        local code = buildShareCode()
        if not code then setStatus("Could not build the settings code") return end
        codeValue = code
        setCodeBox(code)
        local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
        if clip and pcall(clip, code) then
            setStatus("Settings code copied to clipboard - send it to your other account")
        else
            setStatus("Code is in the box above - copy it manually")
        end
    end)

    local pending = false
    MakeActionBtn(card, ord, "Import Settings (Replaces This Account's Config)", TH.Cyan, function()
        if not pending then
            pending = true
            setStatus("Press Import again within 5s to REPLACE this account's settings")
            task.delay(5, function() pending = false end)
            return
        end
        pending = false
        local ok, info2 = applyShareCode(codeValue)
        if ok then
            refreshAll()
            setStatus("Imported " .. tostring(info2) .. " settings and saved to " .. ACCOUNT_PROFILE)
        else
            setStatus(tostring(info2))
        end
    end)
end

env.APL_SmartHub_Cleanup = function()
    scriptAlive = false
    for _, c in ipairs(globalConnections) do pcall(function() c:Disconnect() end) end
    table.clear(globalConnections)
end

-- hand the feature list to the SILO hub
env.SILO_GAME_API = { Features = Features, Unload = function() pcall(env.APL_SmartHub_Cleanup) end }

local function isSideModeBlockingRaid()
    if RuntimeState.GuildBossActive or RuntimeState.WantGuildBoss then return true end
    if Config.AutoBossRush and Config.RushPriorityOverRaid and (RuntimeState.RushActive or RuntimeState.WantBossRush) then
        return true
    end
    return false
end

-- ==================== Automation Loops ====================

-- 1) Fast Raid Loop
task.spawn(function()
    local dropConfirmCount = 0
    local leaderStuckSince = 0
    while isAlive() do
        if not Config.Paused and Config.RaidMode ~= "None" then
            keepGameRaidAutoOn()
            local inFight, resultOpen = isRaidUiActive()

            if isSideModeBlockingRaid() then
                if inFight or RuntimeState.InActiveParty then
                    setStatus("Priority mode active -> Leaving Raid...")
                    leaveRaidNow()
                end
                task.wait(2.0)
                continue
            end

            if not inFight and not readCurrentTeamKeys() then
                equipAnyFallbackUnit(true)
            end

            if Config.AutoSelectedTeamPreset then
                if inFight then
                    if not RuntimeState.UnequippedForCurrentRaid then
                        unequipTeamForActiveRaid(true)
                    end
                elseif not resultOpen and not RuntimeState.InActiveParty then
                    equipSelectedTeamPreset(true, false)
                end
            end

            if inFight and not RuntimeState.WasInRaidFight then
                RuntimeState.WasInRaidFight = true
                RuntimeState.FightStartedAt = os.clock()
                RuntimeState.RaidRoundCount += 1
                RuntimeState.RevivesUsed = 0
                dropConfirmCount = 0
                leaderStuckSince = 0
                markProgress("raid_round_" .. tostring(RuntimeState.RaidRoundCount))
                if Config.AutoSelectedTeamPreset and not RuntimeState.UnequippedForCurrentRaid then
                    unequipTeamForActiveRaid(true)
                elseif Config.RaidMode == "AutoJoinLeader" then
                    snapshotTeamIfEquipped()
                end
                if RuntimeState.LastVoteRound ~= RuntimeState.RaidRoundCount then
                    RuntimeState.LastVoteRound = RuntimeState.RaidRoundCount
                    task.delay(1.2, function()
                        if isAlive() and Config.RaidMode ~= "None" then
                            voteLeaderPet()
                        end
                    end)
                end
            elseif RuntimeState.WasInRaidFight and not inFight then
                RuntimeState.WasInRaidFight = false
                RuntimeState.FightStartedAt = 0
                RuntimeState.UnequippedForCurrentRaid = false
                RuntimeState.CurrentWave = 0
                RuntimeState.CurrentWaveHasBoss = false
                dropConfirmCount = 0
                markProgress("raid_ended_" .. tostring(RuntimeState.RaidRoundCount))
                if Config.AutoSelectedTeamPreset then
                    equipSelectedTeamPreset(true, true)
                end
            end

            if Config.RaidMode == "AutoJoinLeader" and Config.AutoSubTeamCycle and not Config.AutoSelectedTeamPreset then
                if not inFight and not resultOpen and not RuntimeState.InActiveParty and RuntimeState.RaidRoundCount == 0 then
                    equipSavedTeam(true)
                elseif (resultOpen or not inFight) and RuntimeState.RaidRoundCount >= 1 and not RuntimeState.SubUnequippedForRaid2 and (os.clock() - RuntimeState.LastTeamAction) > 4 then
                    unequipSubTeam(true)
                end
            end

            if Config.RaidMode == "SoloRaid" then
                if not inFight and not RuntimeState.InActiveParty then
                    setStatus("Starting Solo Raid...")
                    createAndStartRaid(true)
                else
                    setStatus("Solo Raid active (Auto Raid ON)")
                end

            elseif Config.RaidMode == "AutoCreateLeader" then
                if hasNeededRaidMedals() then
                    setStatus("Medals owned! Stopping.")
                    Config.RaidMode = "None"
                    saveConfigProfile()
                else
                    local missingServer = getMissingServerMembers()
                    local hasFreshPartyRoster = (PartyState.count > 0) and ((os.clock() - PartyState.at) <= 12)
                    local isFightState = tostring(PartyState.state or ""):lower() == "fight"
                    local droppedInFight = (inFight and isFightState and hasFreshPartyRoster and (os.clock() - RuntimeState.FightStartedAt) > 20) and getDroppedMembersInRaid() or {}

                    if #droppedInFight > 0 then
                        dropConfirmCount += 1
                        if dropConfirmCount >= 4 then
                            dropConfirmCount = 0
                            RuntimeState.DropStrikes = RuntimeState.DropStrikes or {}
                            RuntimeState.IgnoredUntil = RuntimeState.IgnoredUntil or {}
                            for _, n in ipairs(droppedInFight) do
                                RuntimeState.DropStrikes[n] = (RuntimeState.DropStrikes[n] or 0) + 1
                                if RuntimeState.DropStrikes[n] >= 3 then
                                    RuntimeState.IgnoredUntil[n] = os.clock() + 600
                                    RuntimeState.DropStrikes[n] = 0
                                end
                            end
                            setStatus("Member confirmed missing (" .. table.concat(droppedInFight, ", ") .. ") -> Pressing Leave Raid!")
                            pressLeaveRaidButton()
                            markProgress("rejoin_members")
                        end
                    else
                        dropConfirmCount = 0
                        local freshParty = (PartyState.count > 0) and ((os.clock() - PartyState.at) <= 12)
                        if RuntimeState.InActiveParty and not inFight and not resultOpen and not freshParty and (os.clock() - RuntimeState.PartyCreatedAt) > 25 then
                            RuntimeState.InActiveParty = false
                        end

                        if not inFight and not RuntimeState.InActiveParty and not freshParty and not RuntimeState.RushActive and not RuntimeState.GuildBossActive then
                            if leaderStuckSince == 0 then leaderStuckSince = os.clock() end
                            if (os.clock() - leaderStuckSince) > 22 then
                                leaderStuckSince = os.clock()
                                RuntimeState.InActiveParty = false
                                pcall(function() safeInvoke(RaidRemote, "leave", nil, nil) end)
                                setStatus("Leader unstuck -> Recreating raid...")
                                createAndStartRaid(false)
                                task.wait(1.0)
                                continue
                            end
                        else
                            leaderStuckSince = 0
                        end

                        if inFight or RuntimeState.InActiveParty or freshParty then
                            if #missingServer > 0 then
                                setStatus("Offline: " .. table.concat(missingServer, ", ") .. " -> continuing, will re-invite when back")
                            else
                                setStatus("Leader Raid active (Auto Raid ON)")
                            end
                        elseif #missingServer > 0 then
                            setStatus("Waiting for: " .. table.concat(missingServer, ", "))
                            markProgress("waiting_members")
                        else
                            setStatus("Creating room & starting...")
                            createAndStartRaid(false)
                        end
                    end
                end

            elseif Config.RaidMode == "AutoJoinLeader" then
                local leaderPlr = Players:FindFirstChild(Config.LeaderName)
                local pid = leaderPlr and findLeaderPartyId(Config.LeaderName) or nil
                local hasFreshParty = (PartyState.count > 0) and ((os.clock() - PartyState.at) <= 12)
                local leaderInMyParty = leaderPlr and (PartyState.ids[leaderPlr.UserId] or PartyState.names[leaderPlr.Name:lower()])

                if not leaderPlr then
                    if inFight or RuntimeState.InActiveParty then
                        setStatus("Leader offline -> Leave Raid!")
                        leaveRaidNow()
                    else
                        setStatus("Waiting for " .. Config.LeaderName .. " online...")
                    end
                    equipSavedTeam(true)
                    markProgress("waiting_leader_online")
                elseif hasFreshParty and tostring(PartyState.state or ""):lower() == "fight" and (os.clock() - RuntimeState.FightStartedAt) > 10 and not leaderInMyParty then
                    setStatus("Leader left raid -> Leaving!")
                    leaveRaidNow()
                    markProgress("leader_left_sync")
                elseif hasFreshParty and pid ~= nil and tostring(pid) ~= tostring(PartyState.id) and tostring(PartyState.state or ""):lower() ~= "fight" then
                    setStatus("Leader opened new room -> Leave Raid to join!")
                    leaveRaidNow()
                    equipSavedTeam(true)
                elseif not inFight then
                    if not RuntimeState.InActiveParty then
                        setStatus("Waiting for " .. Config.LeaderName .. " room...")
                        markProgress("waiting_leader_room")
                    else
                        if Config.AutoSubTeamCycle and not RuntimeState.SubUnequippedForRaid2 then
                            unequipSubTeam(true)
                        end
                        if not hasFreshParty and pid == nil and (os.clock() - RuntimeState.PartyCreatedAt) > 25 then
                            RuntimeState.InActiveParty = false
                        end
                        setStatus("In lobby -> Waiting for Start...")
                    end
                else
                    setStatus("In Raid with " .. Config.LeaderName .. " (Auto Raid ON)")
                end
            end
        else
            RuntimeState.WasInRaidFight = false
            dropConfirmCount = 0
            leaderStuckSince = 0
        end
        task.wait(2.0)
    end
end)

-- 1b) Fast Join Loop (members)
task.spawn(function()
    local lastDbg = 0
    while isAlive() do
        if not Config.Paused and not isSideModeBlockingRaid() and Config.RaidMode == "AutoJoinLeader"
            and not RuntimeState.InActiveParty and not RuntimeState.WasInRaidFight and Players:FindFirstChild(Config.LeaderName) then
            if not readCurrentTeamKeys() then
                equipAnyFallbackUnit(true)
            end
            local pid = findLeaderPartyId(Config.LeaderName)
            if pid then
                setStatus("Joining " .. Config.LeaderName .. "...")
                local res = safeInvoke(RaidRemote, "join", pid, nil)
                if isRemoteSuccess(res) then
                    RuntimeState.InActiveParty = true
                    RuntimeState.PartyCreatedAt = os.clock()
                    markProgress("joined_leader")
                    if Config.AutoSubTeamCycle then
                        task.wait(0.25)
                        unequipSubTeam(true)
                    end
                    setStatus("Joined! Waiting for Start...")
                end
            elseif os.clock() - lastDbg > 30 then
                lastDbg = os.clock()
                pcall(function() print("[APL] raid list:", HttpService:JSONEncode(RuntimeState.LastList or {})) end)
            end
            task.wait(0.8)
        else
            task.wait(1)
        end
    end
end)

-- 2) Priority Queue: Guild Boss / Boss Rush / Story / World Boss Loop
task.spawn(function()
    while isAlive() do
        if not Config.Paused then
            local d, myPower, acted = getPlayerData(), getTeamPower(), false
            isRaidUiActive()

            local sideBusy = RuntimeState.RushActive or RuntimeState.WantBossRush or RuntimeState.GuildBossActive or RuntimeState.WantGuildBoss
            if RuntimeState.UsingBestTeam and not sideBusy and (os.clock() - (RuntimeState.LastBestEquipAt or 0)) > 60 then
                restoreSavedTeam(true)
            end
            if Config.AutoBossRush and RuntimeState.RushActive then refreshCachedGuis(2) end

            if Config.AutoWorldBoss then
                if RuntimeState.LastWbAt == 0 or (os.time() - RuntimeState.LastWbAt) >= 45 then
                    local wb = safeInvoke(WorldBossFunc, "view")
                    if wb and wb.ok and not wb.dead then
                        local res = safeInvoke(WorldBossFunc, "fight")
                        if isRemoteSuccess(res) then
                            acted = true
                            RuntimeState.LastWbAt = os.time()
                            markProgress("world_boss")
                        end
                    end
                end
            end

            local guildCdSec = (tonumber(Config.GuildBossCooldownMin) or 60) * 60
            local guildReady = Config.AutoGuildBoss and ((os.time() - (RuntimeState.LastGuildBossAt or 0)) >= guildCdSec)

            local rushInfo = (Config.AutoBossRush and BossRushModule.Rush) and BossRushModule.Rush(Config.RushId) or nil
            local rushCdSec = (tonumber(Config.RushCooldownMinutes) or 60) * 60
            local rushReady = rushInfo and ((os.time() - (RuntimeState.LastRushRunAt or 0)) >= rushCdSec)

            local guildFirst = (tostring(Config.PriorityOrder or "Guild>Rush>Raid") ~= "Rush>Guild>Raid")

            local function runGuildStep()
                if not guildReady and not RuntimeState.GuildBossActive then return false end
                if (os.clock() - (RuntimeState.GuildBossStartedAt or 0)) > 45 and RuntimeState.GuildBossActive then
                    clearGuildBossState("guild_boss_timeout")
                    return false
                end
                RuntimeState.WantGuildBoss = true
                if not RuntimeState.GuildBossActive then
                    RuntimeState.GuildBossActive = true
                    RuntimeState.GuildBossStartedAt = os.clock()
                    equipBestAll(true, true, true)
                    local res = safeInvoke(GuildFunc, "boss")
                    if isRemoteSuccess(res) then
                        acted = true
                        markProgress("guild_boss_start")
                        return true
                    else
                        clearGuildBossState("guild_boss_cd_or_done")
                        return false
                    end
                else
                    if (os.clock() - (RuntimeState.GuildBossStartedAt or 0)) > 18 then
                        clearGuildBossState("guild_boss_finished")
                    else
                        acted = true
                        setStatus("Fighting Guild Boss...")
                    end
                    return true
                end
            end

            local function runRushStep()
                if not rushInfo then return false end
                if not rushReady and not RuntimeState.RushActive then return false end

                local totalBosses = (type(rushInfo.bosses) == "table" and #rushInfo.bosses) or 10
                local lastRec = (BossRushModule.RecPower and BossRushModule.RecPower(rushInfo, totalBosses)) or 0
                local canFullClear = (Config.RushBankAfter >= totalBosses) and ((not Config.RushPowerGate) or (myPower >= lastRec))
                if RuntimeState.LastRushAutoMode ~= canFullClear then
                    RuntimeState.LastRushAutoMode = canFullClear
                    pcall(function() SettingRemote:FireServer("opt", { "rushAuto", canFullClear }) end)
                end

                local rushMax = tonumber(Config.RushMaxSeconds) or 45
                if Config.RushPriorityOverRaid and not RuntimeState.RushActive and not RuntimeState.WantBossRush then
                    RuntimeState.WantBossRush = true
                    RuntimeState.PriorityWaitStartedAt = os.clock()
                    markProgress("rush_priority_check")
                end
                if RuntimeState.WantBossRush and not RuntimeState.RushActive and (os.clock() - (RuntimeState.PriorityWaitStartedAt or 0)) > 8 then
                    clearSideModeStuck("rush_priority_skip")
                    return false
                end

                local allowRushRun = (Config.RaidMode == "None") or RuntimeState.RushActive or (Config.RushPriorityOverRaid and RuntimeState.WantBossRush)
                if not allowRushRun then return false end

                local nextIdx = ((d.rush and d.rush[Config.RushId]) or 0) + 1
                local rec = (BossRushModule.RecPower and BossRushModule.RecPower(rushInfo, math.min(nextIdx, totalBosses))) or 0
                local mustBank = nextIdx > Config.RushBankAfter or (Config.RushPowerGate and myPower < rec)
                local rushRes = isResultOpen("rush")
                if rushRes and not RuntimeState.RushActive then
                    RuntimeState.RushActive = true
                    RuntimeState.RushStartedAt = RuntimeState.RushStartedAt > 0 and RuntimeState.RushStartedAt or os.clock()
                end

                if RuntimeState.RushActive then
                    if (os.clock() - (RuntimeState.RushStartedAt or 0)) > rushMax then
                        pcall(function() safeInvoke(RushFunc, "quit") end)
                        clearSideModeStuck("rush_max_cap")
                    elseif rushRes then
                        if mustBank then
                            local res = safeInvoke(RushFunc, "quit")
                            if isRemoteSuccess(res) then clearSideModeStuck("rush_banked") end
                        else
                            local res = safeInvoke(RushFunc, "continue", nil)
                            if isRemoteSuccess(res) then markProgress("rush_continue_" .. nextIdx) end
                        end
                    elseif (os.time() - RuntimeState.LastProgressAt) > 35 then
                        clearSideModeStuck("rush_stalled")
                    end
                    acted = true
                    return true
                elseif not mustBank then
                    equipBestAll(true)
                    local res = safeInvoke(RushFunc, "start", Config.RushId)
                    if isRemoteSuccess(res) then
                        RuntimeState.RushActive = true
                        RuntimeState.RushStartedAt = os.clock()
                        markProgress("rush_start_" .. nextIdx)
                        acted = true
                        return true
                    else
                        clearSideModeStuck("rush_start_failed")
                    end
                else
                    clearSideModeStuck("rush_power_skip")
                end
                return false
            end

            if not acted then
                if guildFirst then
                    if not runGuildStep() then
                        runRushStep()
                    end
                else
                    if not runRushStep() then
                        runGuildStep()
                    end
                end
            end

            if Config.AutoStory and not acted and not RuntimeState.RushActive and not RuntimeState.GuildBossActive and not RuntimeState.WasInRaidFight then
                local stg, diff = Config.StoryStage, Config.StoryDiff
                if Config.StoryMode == "BestCleared" then stg, diff = getBestClearedStory()
                elseif Config.StoryMode == "Progress" then local cD, cS = StoryModule.Continue(d) diff, stg = cD or diff, cS or stg end
                local recPwr = StoryModule.RecPower and StoryModule.RecPower(stg, diff) or 0
                local storyRes = isResultOpen("story")
                if RuntimeState.StoryActive and storyRes then
                    local act = (Config.StoryMode == "Progress") and "next" or "retry"
                    local res = safeInvoke(StoryFunc, act)
                    if isRemoteSuccess(res) then RuntimeState.StoryRounds += 1 markProgress("story_" .. act) else RuntimeState.StoryActive = false end
                elseif not RuntimeState.StoryActive then
                    if not Config.StoryPowerGate or myPower >= recPwr then
                        local res = safeInvoke(StoryFunc, "start", stg, diff)
                        if isRemoteSuccess(res) then RuntimeState.StoryActive = true markProgress("story_start") end
                    else
                        markProgress("story_power_wait")
                    end
                elseif (os.time() - RuntimeState.LastProgressAt) > 60 then
                    RuntimeState.StoryActive = false
                end
            end
        end
        task.wait(4)
    end
end)

-- 3) Combat, Revive & Roll Loop
task.spawn(function()
    while isAlive() do
        if not Config.Paused then
            local d = getPlayerData()
            if shouldTriggerAbility(Config.AutoSpecials, Config.SpecialTiming) then
                for _, charId in ipairs(d.team or {}) do pcall(function() SpecialRemote:FireServer(charId) end) end
            end
            if shouldTriggerAbility(Config.AutoGearAbilities, Config.GearTiming) then
                for _, charId in ipairs(d.team or {}) do
                    local eq = (d.equip and d.equip[charId]) or {}
                    for slotIdx = 1, 4 do if eq[slotIdx] and eq[slotIdx] ~= "" then pcall(function() GearAbilityRemote:FireServer(charId, slotIdx) end) end end
                end
            end
            if isReviveVisible() then
                local tokens = tonumber(d.reviveTokens or d.tokens or 0) or 0
                if Config.AutoReviveToken and tokens > Config.ReviveTokenReserve and RuntimeState.RevivesUsed < Config.ReviveSessionLimit then
                    local res = safeInvoke(ReviveFunc, "token")
                    if isRemoteSuccess(res) then RuntimeState.RevivesUsed += 1 markProgress("revive_token") end
                elseif Config.AutoRetry then
                    local res = safeInvoke(ReviveFunc, "again")
                    if isRemoteSuccess(res) then markProgress("revive_retry") end
                elseif Config.AutoGiveUp then
                    safeInvoke(ReviveFunc, "giveup")
                end
            end
            if Config.AutoRoll and RollFunc then
                local res = invokeConfiguredRoll()
                if isRemoteSuccess(res) then markProgress("rolled_" .. tostring(Config.RollCount)) end
            end
        end
        task.wait(Config.ActionDelay)
    end
end)

-- 4) Claims Loop
task.spawn(function()
    while isAlive() do
        if not Config.Paused then
            if Config.AutoClaimAll then
                safeInvoke(ClaimFunc, "daily") safeInvoke(ClaimFunc, "all") safeInvoke(ClaimFunc, "offline") safeInvoke(ClaimFunc, "group")
                local d = getPlayerData()
                for _, ms in ipairs(Meta.IndexRewards or {}) do
                    if not (d.ms and d.ms[ms.id]) and Meta.MilestoneProgress(d, ms) >= ms.goal then safeInvoke(ClaimFunc, "milestone", ms.id) end
                end
            end
            if Config.AutoOpenLootBags then safeInvoke(WorldBossFunc, "openbag") safeInvoke(GuildFunc, "openbag") end
        end
        task.wait(15)
    end
end)

-- 5) Gear, Pet & Crest Loop
task.spawn(function()
    while isAlive() do
        if not Config.Paused then
            local d = getPlayerData()

            if Config.AutoHatchBeastEggs and PetFunc then
                for _ = 1, 10 do
                    local res = safeInvoke(PetFunc, "beast", 1, nil)
                    if isRemoteSuccess(res) then
                        markProgress("beast_egg")
                        task.wait(0.8)
                    else
                        break
                    end
                end
            end

            if GearFunc and type(d.gear) == "table" then
                local gearTargets = {}
                for gearUid, gInfo in pairs(d.gear) do
                    if type(gearUid) == "string" and type(gInfo) == "table" then
                        local gType = tostring(gInfo.t or "")
                        local prio = lookupBonus(GEAR_TYPE_TIER_BONUS, gType, gInfo) + ((tonumber(gInfo.r) or 0) * 1000)
                        gearTargets[#gearTargets + 1] = { id = gearUid, prio = prio }
                    end
                end
                table.sort(gearTargets, function(a, b) return a.prio > b.prio end)

                for i = 1, math.min(#gearTargets, 12) do
                    local g = gearTargets[i]
                    if Config.AutoUpgradeGear then
                        local res = safeInvoke(GearFunc, "upgrade", g.id)
                        if isRemoteSuccess(res) then markProgress("gear_upgrade_" .. g.id) end
                        task.wait(0.35)
                    end
                    if Config.AutoReforgeGear then
                        local targetGrade = tostring(Config.ReforgeTargetGrade or "S")
                        local res = safeInvoke(GearFunc, "autoreforge", { g.id, targetGrade })
                        if isRemoteSuccess(res) then markProgress("gear_reforge_" .. g.id) end
                        task.wait(0.35)
                    end
                end
            end

            if Config.AutoRollCrests and CrestFunc and type(d.team) == "table" then
                local tier = tonumber(Config.CrestTargetTier) or 5
                local crestTargets = {}
                for _, charId in ipairs(d.team) do
                    if type(charId) == "string" and charId ~= "" then
                        local uInfo = d.owned and d.owned[charId]
                        crestTargets[#crestTargets + 1] = { id = charId, prio = lookupBonus(UNIT_TIER_BONUS, charId, uInfo) }
                    end
                end
                table.sort(crestTargets, function(a, b) return a.prio > b.prio end)

                for _, u in ipairs(crestTargets) do
                    local res = safeInvoke(CrestFunc, "auto", { u.id, tier })
                    if isRemoteSuccess(res) then markProgress("crest_auto_" .. u.id) end
                    task.wait(0.5)
                end
            end
        end
        task.wait(10)
    end
end)

]==]},
}

-- Centralized icon table: Lucide icons (https://lucide.dev, ISC License), 48px sprites from
-- latte-soft/lucide-roblox (MIT). Entry = {sheet asset id, x offset, y offset}; comment = Lucide name.
Config.Icons = {
    -- sidebar tabs (game categories, Settings)
    ESP = {16898613353, 771, 563}, -- eye
    Aim = {16898613869, 514, 771}, -- target
    Combat = {16898613777, 967, 759}, -- swords
    Move = {16898613353, 918, 710}, -- footprints
    Config = {16898613699, 918, 453}, -- save
    Farm = {16898613044, 869, 612}, -- coins
    Teleports = {16898613613, 820, 257}, -- map-pin
    Radio = {16898613699, 306, 918}, -- radio
    Crosshair = {16898613044, 453, 869}, -- crosshair
    Shaders = {16898613777, 918, 49}, -- sparkles
    Extras = {16898613869, 820, 906}, -- wrench
    Fling = {16898613869, 820, 857}, -- wind
    Animations = {16898613699, 563, 771}, -- person-standing
    Settings = {16898613777, 771, 257}, -- settings
    -- settings sections
    QuickActions = {16898613869, 918, 906}, -- zap
    Palette = {16898613613, 453, 918}, -- palette
    Brush = {16898612819, 404, 820}, -- brush
    Font = {16898613869, 967, 257}, -- type
    Interface = {16898613613, 404, 820}, -- monitor
    Language = {16898613509, 710, 820}, -- languages
    Performance = {16898613353, 771, 955}, -- gauge
    Keyboard = {16898613509, 453, 820}, -- keyboard
    Save = {16898613699, 918, 453}, -- save
    Info = {16898613509, 612, 869}, -- info
    -- navigation and window controls
    Home = {16898613509, 820, 147}, -- home
    Cloud = {16898613044, 918, 306}, -- cloud
    Globe = {16898613509, 771, 563}, -- globe
    Resize = {16898613613, 820, 514}, -- maximize-2
    Close = {16898613869, 869, 906}, -- x
    Back = {16898612819, 404, 967}, -- chevron-left
    Search = {16898613699, 918, 857}, -- search
    Copy = {16898613044, 918, 612}, -- copy
    Folder = {16898613353, 404, 967}, -- folder
    Trash = {16898613869, 257, 918}, -- trash-2
    Minus = {16898613613, 771, 196}, -- minus
    Play = {16898613699, 918, 257}, -- play
    -- stats and badges
    Gravity = {16898612629, 661, 820}, -- arrow-down-to-line
    Jump = {16898612629, 820, 710}, -- arrow-up-from-line
    Speed = {16898613869, 918, 906}, -- zap
    Verified = {16898612629, 967, 147}, -- badge-check
    Key = {16898613509, 869, 404}, -- key
    Keyless = {16898613869, 771, 710}, -- unlock
    ScriptBlox = {16898613777, 820, 196}, -- square-code
    Code = {16898613044, 355, 869}, -- code
    Bell = {16898612819, 820, 257}, -- bell
    Notes = {16898613353, 869, 355}, -- file-text
    Trophy = {16898613869, 820, 147}, -- trophy
    Game = {16898613353, 710, 967}, -- gamepad-2
    -- player and movement features
    Feather = {16898613353, 771, 98}, -- feather
    Compass = {16898613044, 514, 967}, -- compass
    User = {16898613869, 661, 869}, -- user
    Players = {16898613869, 967, 98}, -- users
    Server = {16898613777, 771, 0}, -- server
    Fly = {16898613699, 98, 820}, -- plane
    Noclip = {16898613353, 869, 906}, -- ghost
    InfJump = {16898612819, 869, 808}, -- chevrons-up
    Swim = {16898613869, 820, 808}, -- waves
    Platform = {16898613777, 771, 710}, -- square-arrow-up
    Spider = {16898612819, 257, 967}, -- bug
    Sprint = {16898612819, 967, 710}, -- chevrons-right
    Dash = {16898613353, 820, 49}, -- fast-forward
    Glide = {16898612819, 869, 0}, -- bird
    Follow = {16898613869, 918, 98}, -- user-check
    Spin = {16898613699, 869, 453}, -- rotate-cw
    AFK = {16898613044, 771, 661}, -- clock
    AutoClick = {16898613613, 771, 710}, -- mouse-pointer-click
    -- visual and world features
    Eye = {16898613353, 771, 563}, -- eye
    Fullbright = {16898613509, 918, 196}, -- lightbulb
    Light = {16898613509, 918, 196}, -- lightbulb
    NoFog = {16898613044, 771, 196}, -- cloud-off
    Chams = {16898613699, 820, 808}, -- scan-face
    Tags = {16898613777, 967, 906}, -- tag
    Freecam = {16898612819, 967, 563}, -- camera
    FOV = {16898613699, 967, 196}, -- scan
    Zoom = {16898613869, 869, 955}, -- zoom-in
    XRay = {16898613509, 98, 967}, -- layers
    Box = {16898612819, 771, 196}, -- box
    Sun = {16898613777, 967, 453}, -- sun
    Down = {16898612819, 196, 918}, -- chevron-down
    Moon = {16898613613, 306, 918}, -- moon
    Snow = {16898613777, 771, 661}, -- snowflake
    Map = {16898613613, 306, 771}, -- map
    -- targeting, teleport and utility features
    Selector = {16898613044, 453, 869}, -- crosshair
    Shield = {16898613777, 869, 0}, -- shield
    TPPlayer = {16898613869, 355, 918}, -- user-round-search
    Spectate = {16898613869, 98, 869}, -- tv
    Orbit = {16898613613, 967, 612}, -- orbit
    Waypoint = {16898613613, 820, 257}, -- map-pin
    Spawn = {16898613353, 98, 918}, -- flag
    ClickTP = {16898613613, 820, 661}, -- mouse-pointer-2
    Prompt = {16898613613, 355, 820}, -- message-square
    Magnet = {16898613509, 967, 906}, -- magnet
    AntiVoid = {16898613509, 661, 918}, -- life-buoy
    Respawn = {16898613699, 967, 355}, -- rotate-ccw
    State = {16898612629, 514, 771}, -- activity
    Rejoin = {16898613699, 820, 710}, -- repeat
    Hop = {16898613777, 257, 869}, -- shuffle
    Potato = {16898613044, 196, 869}, -- cpu
    Mute = {16898613869, 710, 869}, -- volume-x
    Tools = {16898613869, 820, 906}, -- wrench
    Rocket = {16898613699, 918, 147}, -- rocket
}
local ENV = (getgenv and getgenv()) or _G

-- Unload any previous copy
if ENV.SILO_UNLOAD then pcall(ENV.SILO_UNLOAD) end

local C3 = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local GOOD, BAD = C3(70, 200, 120), C3(235, 80, 90)
local MB1, TOUCH, MMOVE = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.UserInputType.MouseMovement

------------------------------------------------------------------------
-- 1. CORE: connections, themes, style registry
------------------------------------------------------------------------
local conns = {}      -- global connections (cleaned on unload)
local loops = {}      -- named feature connections
local offs = {}       -- feature shutdown callbacks
local unloadHooks = {} -- run once on unload
local UI = {}          -- shared hooks (panic, sizeSync)

local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(conns, c)
    return c
end
local function loop(name, sig, fn)
    if loops[name] then loops[name]:Disconnect() end
    loops[name] = sig:Connect(fn)
end
local function unloop(name)
    if loops[name] then loops[name]:Disconnect() loops[name] = nil end
end

local THEMES = {
    {name = "SILO Midnight", bg = C3(14,16,26), panel = C3(19,22,35), card = C3(27,31,47), input = C3(19,22,34), off = C3(56,62,86),
     text = C3(236,239,250), sub = C3(145,152,178), stroke = C3(52,58,88), accent = C3(99,102,241), corner = 12, bgT = 0, cardT = 0},
    {name = "Frosted Glass", bg = C3(110,130,170), panel = C3(255,255,255), card = C3(255,255,255), input = C3(255,255,255), off = C3(150,165,195),
     text = C3(255,255,255), sub = C3(228,236,250), stroke = C3(255,255,255), strokeT = 0.55, accent = C3(120,200,255), corner = 16, bgT = 0.3, cardT = 0.82,
     grad = {C3(110,130,175), C3(160,120,200), 35}},
    {name = "AMOLED Void", bg = C3(0,0,0), panel = C3(7,7,7), card = C3(14,14,14), input = C3(5,5,5), off = C3(42,42,42),
     text = C3(240,240,240), sub = C3(130,130,130), stroke = C3(38,38,38), accent = C3(0,230,160), corner = 10, bgT = 0, cardT = 0},
    {name = "Cyberpunk Neon", bg = C3(12,6,24), panel = C3(20,8,38), card = C3(30,12,54), input = C3(16,6,30), off = C3(64,30,96),
     text = C3(240,255,255), sub = C3(150,205,235), stroke = C3(255,0,170), strokeT = 0.35, accent = C3(255,0,200), corner = 4, bgT = 0, cardT = 0,
     grad = {C3(20,4,44), C3(2,24,52), 45}},
    {name = "Emerald Matrix", bg = C3(4,16,10), panel = C3(6,24,14), card = C3(8,32,20), input = C3(5,20,12), off = C3(20,70,44),
     text = C3(200,255,220), sub = C3(110,190,140), stroke = C3(20,90,50), accent = C3(0,255,110), corner = 6, bgT = 0, cardT = 0},
    {name = "Crimson Obsidian", bg = C3(14,8,10), panel = C3(22,10,13), card = C3(32,14,18), input = C3(20,9,12), off = C3(74,32,40),
     text = C3(248,235,236), sub = C3(180,140,146), stroke = C3(96,22,34), accent = C3(220,30,60), corner = 10, bgT = 0, cardT = 0,
     grad = {C3(26,8,12), C3(8,6,8), 60}},
    {name = "Arctic Light", bg = C3(243,246,250), panel = C3(232,238,245), card = C3(255,255,255), input = C3(236,240,246), off = C3(200,208,220),
     text = C3(28,36,52), sub = C3(100,112,135), stroke = C3(210,218,230), accent = C3(52,120,246), corner = 14, bgT = 0, cardT = 0},
    {name = "Royal Gold", bg = C3(12,12,14), panel = C3(20,20,22), card = C3(29,27,23), input = C3(18,17,15), off = C3(70,62,40),
     text = C3(246,236,206), sub = C3(176,160,118), stroke = C3(120,96,40), accent = C3(212,175,55), corner = 8, bgT = 0, cardT = 0,
     grad = {C3(22,20,16), C3(8,8,10), 90}},
    {name = "Vaporwave Dusk", bg = C3(50,18,90), panel = C3(70,26,110), card = C3(96,40,130), input = C3(66,24,104), off = C3(130,70,160),
     text = C3(255,240,255), sub = C3(210,180,235), stroke = C3(255,150,120), strokeT = 0.4, accent = C3(255,110,199), corner = 14, bgT = 0, cardT = 0.1,
     grad = {C3(60,20,115), C3(180,62,122), 50}},
    {name = "Retro Terminal", bg = C3(0,10,0), panel = C3(0,16,0), card = C3(0,22,0), input = C3(0,12,0), off = C3(0,70,0),
     text = C3(60,255,60), sub = C3(40,170,40), stroke = C3(40,140,40), accent = C3(60,255,60), corner = 0, bgT = 0, cardT = 0, code = true},
    {name = "Christmas", bg = C3(11,21,34), panel = C3(15,28,44), card = C3(22,40,62), input = C3(14,26,42), off = C3(58,78,104),
     text = C3(240,248,255), sub = C3(150,184,210), stroke = C3(200,232,255), strokeT = 0.55, accent = C3(56,189,248), accent2 = C3(239,68,68), gold = C3(250,204,21),
     corner = 14, bgT = 0, cardT = 0.18, grad = {C3(11,21,34), C3(17,33,54), 60}, xmas = true},
    {name = "Winter Frost", bg = C3(236,244,250), panel = C3(222,235,245), card = C3(255,255,255), input = C3(232,240,248), off = C3(196,210,224),
     text = C3(24,48,40), sub = C3(92,116,110), stroke = C3(200,214,226), accent = C3(200,32,50), accent2 = C3(56,189,248), corner = 14, bgT = 0, cardT = 0,
     grad = {C3(242,249,255), C3(220,235,246), 60}, xmas = true},
}

-- ===== SILO v2.18: 27 extra designs (colour + font + border + page transition + animated effects)
Config.DesignFX = Config.DesignFX or {}
Config.CustomFont = Config.CustomFont or nil           -- nil = theme font; otherwise an Enum.Font name
Config.AvatarFrame = Config.AvatarFrame or "None"
Config.Greeting = Config.Greeting or {Morning = "Good morning", Afternoon = "Good afternoon", Evening = "Good evening", Night = "Good night"}
do
    local function hx(s) return Color3.fromHex(s) end
    local function DESIGN(name, o)
        local bg, ac, tx = hx(o.bg), hx(o.accent), hx(o.text)
        local black = Color3.new(0, 0, 0)
        local th = {name = name, bg = bg, accent = ac, text = tx, corner = o.corner or 12, bgT = o.bgT or 0, cardT = o.cardT or 0,
            strokeT = o.strokeT, code = o.code, fontR = o.font, fontB = o.fontB, trans = o.trans, ease = o.ease, bw = o.bw,
            accent2 = o.accent2 and hx(o.accent2) or nil, glass = o.glass}
        local light = (0.299 * bg.R + 0.587 * bg.G + 0.114 * bg.B) > 0.6
        if o.glass then
            th.panel, th.card, th.input = WHITE, WHITE, WHITE
            th.off = o.off and hx(o.off) or bg:Lerp(WHITE, 0.35); th.sub = tx:Lerp(bg, 0.2); th.stroke = WHITE
            th.bgT = o.bgT or 0.3; th.cardT = o.cardT or 0.82; th.strokeT = o.strokeT or 0.55
        elseif light then
            th.panel = bg:Lerp(tx, 0.05); th.card = bg:Lerp(WHITE, 0.65); th.input = bg:Lerp(tx, 0.05)
            th.off = bg:Lerp(tx, 0.18); th.sub = tx:Lerp(bg, 0.42); th.stroke = bg:Lerp(tx, 0.16)
        else
            th.panel = bg:Lerp(tx, 0.05); th.card = bg:Lerp(tx, 0.10); th.input = bg:Lerp(black, 0.3)
            th.off = bg:Lerp(tx, 0.24); th.sub = tx:Lerp(bg, 0.42); th.stroke = bg:Lerp(ac, 0.38)
        end
        if o.stroke then th.stroke = hx(o.stroke) end
        if o.grad then th.grad = {hx(o.grad[1]), hx(o.grad[2]), o.grad[3]} end
        table.insert(THEMES, th)
        Config.DesignFX[name] = o.fx
    end

    DESIGN("Sakura Bloom", {bg = "#FDF1F5", accent = "#E8548C", text = "#4A2538", accent2 = "#F7A8C4", corner = 18, font = "Nunito",
        trans = "rise", ease = "Back", grad = {"#FFF4F8", "#FBD3E3", 70}, fx = {pulse = 0.7, "petals", "sparkle"}})
    DESIGN("Deep Ocean", {bg = "#04121F", accent = "#1FB6FF", text = "#DDF3FF", accent2 = "#00E0C6", corner = 14, font = "Jura",
        trans = "rise", ease = "Sine", grad = {"#04182B", "#02070F", 80}, fx = {pulse = 0.8, spin = 6, "bubbles", "mist"}})
    DESIGN("Aurora Borealis", {bg = "#060B1A", accent = "#3DF5A5", text = "#E6FFF5", accent2 = "#8B5CFF", corner = 12, font = "Ubuntu",
        trans = "zoom", ease = "Quint", grad = {"#07102A", "#04121A", 60}, fx = {pulse = 1, spin = 8, "aurora", "stars"}})
    DESIGN("Thunderstorm", {bg = "#0E1219", accent = "#F5C542", text = "#E9EEF7", accent2 = "#6C8CFF", corner = 6, font = "Oswald",
        trans = "drop", ease = "Back", grad = {"#141B27", "#080B10", 90}, fx = {pulse = 2.2, "lightning", "dust"}})
    DESIGN("Synthwave Grid", {bg = "#140827", accent = "#FF2BD6", text = "#FFE9FB", accent2 = "#19E6FF", corner = 2, font = "Michroma",
        trans = "swing", ease = "Quart", bw = 1.5, stroke = "#FF2BD6", strokeT = 0.35, grad = {"#1B0838", "#2C0B4F", 90}, fx = {pulse = 2, "grid", "sweep"}})
    DESIGN("Retro Arcade", {bg = "#0A0A18", accent = "#FFD400", text = "#FFFFFF", accent2 = "#FF3B30", corner = 0, font = "Arcade",
        trans = "swing", ease = "Linear", bw = 2, stroke = "#FFD400", fx = {pulse = 3, "pixels", "scan"}})
    DESIGN("Glitch Core", {bg = "#07070B", accent = "#FF2E4D", text = "#F4F4F8", accent2 = "#00F0FF", corner = 0, font = "SciFi",
        trans = "swing", ease = "Exponential", bw = 1.5, stroke = "#00F0FF", strokeT = 0.4, fx = {pulse = 3, "glitch", "neon"}})
    DESIGN("Firefly Forest", {bg = "#07140C", accent = "#B8F25C", text = "#E8F7D8", accent2 = "#3DDC84", corner = 14, font = "Merriweather",
        trans = "rise", ease = "Sine", grad = {"#0B2112", "#050D08", 70}, fx = {pulse = 0.8, "fireflies", "dust"}})
    DESIGN("Candy Pop", {bg = "#FFF3FB", accent = "#FF4FA3", text = "#3B1A4A", accent2 = "#3DD9EB", corner = 20, font = "FredokaOne",
        trans = "zoom", ease = "Elastic", bw = 1.5, stroke = "#FF4FA3", strokeT = 0.3, fx = {pulse = 1.4, "confetti", "bubbles"}})
    DESIGN("Lava Flow", {bg = "#130604", accent = "#FF5A1F", text = "#FFE8DC", accent2 = "#FFC21F", corner = 8, font = "Oswald",
        trans = "rise", ease = "Quint", grad = {"#2A0A04", "#0C0302", 100}, fx = {pulse = 1.5, spin = 10, "embers", "sweep"}})
    DESIGN("Solar Flare", {bg = "#120B02", accent = "#FFB300", text = "#FFF3D6", accent2 = "#FF6B00", corner = 10, font = "Michroma",
        trans = "zoom", ease = "Back", grad = {"#241502", "#0B0701", 45}, fx = {pulse = 1.2, "orbits", "sparkle"}})
    DESIGN("Neon Tokyo", {bg = "#0B0618", accent = "#B14CFF", text = "#F3E8FF", accent2 = "#FF3D9A", corner = 4, font = "Jura",
        trans = "swing", ease = "Quart", stroke = "#B14CFF", strokeT = 0.35, fx = {pulse = 2.6, "neon", "eq"}})
    DESIGN("Ice Crystal", {bg = "#EAF7FF", accent = "#1AA6E8", text = "#0F3550", accent2 = "#7DE0FF", corner = 12, font = "TitilliumWeb",
        trans = "drop", ease = "Sine", grad = {"#F2FBFF", "#D3EEFB", 60}, fx = {pulse = 0.8, "ripples", "sparkle"}})
    DESIGN("Spotify Dark", {bg = "#0B0B0B", accent = "#1ED760", text = "#FFFFFF", accent2 = "#1DB954", corner = 10,
        trans = "rise", ease = "Quint", stroke = "#1ED760", strokeT = 0.55, fx = {pulse = 1, "eq", "dust"}})
    DESIGN("YouTube Red", {bg = "#0F0F0F", accent = "#FF1A1A", text = "#F1F1F1", accent2 = "#FF6B6B", corner = 8,
        trans = "slide", ease = "Quad", stroke = "#3A3A3A", fx = {pulse = 1.1, "scan", "dust"}})
    DESIGN("Cosmic Nebula", {bg = "#0A0618", accent = "#A66BFF", text = "#EFE8FF", accent2 = "#4DA3FF", corner = 14, font = "Ubuntu",
        trans = "zoom", ease = "Quint", grad = {"#190A38", "#050A22", 50}, fx = {pulse = 0.9, spin = 7, "stars", "orbits", "comet"}})
    DESIGN("Desert Mirage", {bg = "#FBEBD0", accent = "#D9622B", text = "#4A2A12", accent2 = "#E9A23B", corner = 6, font = "JosefinSans",
        trans = "swing", ease = "Sine", grad = {"#FFF1D8", "#F2C58D", 80}, fx = {pulse = 0.6, "dust", "sweep"}})
    DESIGN("Toxic Waste", {bg = "#070D05", accent = "#9DFF00", text = "#EFFFD0", accent2 = "#B000FF", corner = 6, font = "Sarpanch",
        trans = "drop", ease = "Back", stroke = "#9DFF00", strokeT = 0.4, fx = {pulse = 1.8, "bubbles", "glitch"}})
    DESIGN("Rose Gold", {bg = "#FBEDE8", accent = "#C9766B", text = "#3E211F", accent2 = "#E8B4A0", corner = 16, font = "JosefinSans",
        trans = "rise", ease = "Sine", grad = {"#FFF3EE", "#F2CFC5", 60}, fx = {pulse = 0.8, "sparkle", "petals"}})
    DESIGN("Paper Minimal", {bg = "#F6F6F4", accent = "#111111", text = "#1B1B1B", accent2 = "#666666", corner = 6, font = "Roboto",
        trans = "slide", ease = "Quad", fx = {pulse = 0.4, "dust"}})
    DESIGN("Hacker Blue", {bg = "#00060F", accent = "#2E9BFF", text = "#BFE0FF", corner = 0, code = true,
        trans = "swing", ease = "Linear", stroke = "#2E9BFF", strokeT = 0.45, fx = {pulse = 2, "rain", "scan"}})
    DESIGN("Haunted Mansion", {bg = "#0D0912", accent = "#FF7A18", text = "#EFE6F7", accent2 = "#7B3FE4", corner = 8, font = "SpecialElite",
        trans = "drop", ease = "Sine", fx = {pulse = 1.3, "mist", "lightning", "fireflies"}})
    DESIGN("Blood Moon", {bg = "#100507", accent = "#E01E37", text = "#FBE4E7", accent2 = "#FF7A59", corner = 12, font = "Oswald",
        trans = "zoom", ease = "Quint", grad = {"#220509", "#0A0204", 120}, fx = {pulse = 1, "mist", "embers", "orbits"}})
    DESIGN("Mint Chocolate", {bg = "#1B120E", accent = "#5FF2C2", text = "#F3EAE2", accent2 = "#A0603C", corner = 16, font = "Nunito",
        trans = "rise", ease = "Back", fx = {pulse = 0.9, "bubbles", "dust"}})
    DESIGN("Galaxy Glass", {bg = "#4B5C93", accent = "#9CC9FF", text = "#FFFFFF", accent2 = "#C79BFF", corner = 18, glass = true,
        trans = "zoom", ease = "Quint", grad = {"#4B5C93", "#8B5FBF", 40}, fx = {pulse = 0.7, spin = 6, "aurora", "bokeh"}})
    DESIGN("Carbon Steel", {bg = "#0F1113", accent = "#FF8A00", text = "#E7E9EC", accent2 = "#8E99A6", corner = 4, font = "Oswald",
        trans = "swing", ease = "Quart", bw = 1.5, stroke = "#2B3036", grad = {"#171A1D", "#0B0C0E", 135}, fx = {pulse = 1, "sweep", "scan"}})
    DESIGN("Pastel Dream", {bg = "#F4EFFF", accent = "#8F6BFF", text = "#2D2350", accent2 = "#FF9ED8", corner = 20, font = "Nunito",
        trans = "zoom", ease = "Back", grad = {"#F8F2FF", "#E4DAFF", 60}, fx = {pulse = 0.7, spin = 6, "mist", "petals", "sparkle"}})
end

-- ===== Design tokens: the two core surfaces driven by the Moon / Sun switch
table.insert(THEMES, {name = "Full Dark", bg = C3(14,11,22), panel = C3(14,11,22), card = C3(26,20,38), input = C3(20,16,31), off = C3(52,46,66),
    text = C3(242,240,248), sub = C3(143,137,158), stroke = C3(46,40,62), accent = C3(167,139,250), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Light", bg = C3(250,249,254), panel = C3(250,249,254), card = C3(255,255,255), input = C3(240,237,249), off = C3(206,200,224),
    text = C3(27,22,40), sub = C3(112,105,132), stroke = C3(222,216,238), accent = C3(124,92,240), corner = 16, bgT = 0, cardT = 0})
-- ===== Theme list (Settings > Profiles > Theme)
table.insert(THEMES, {name = "Celestial", bg = C3(10,14,32), panel = C3(10,14,32), card = C3(18,24,52), input = C3(14,19,42), off = C3(48,58,100),
    text = C3(236,242,255), sub = C3(140,156,196), stroke = C3(40,52,98), accent = C3(125,170,255), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Crimson", bg = C3(22,8,12), panel = C3(22,8,12), card = C3(40,14,20), input = C3(32,11,16), off = C3(88,40,50),
    text = C3(255,238,240), sub = C3(190,140,148), stroke = C3(80,28,38), accent = C3(239,68,90), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Aurora", bg = C3(10,28,22), panel = C3(10,28,22), card = C3(17,44,35), input = C3(13,36,29), off = C3(40,86,70),
    text = C3(228,250,240), sub = C3(130,180,160), stroke = C3(30,70,56), accent = C3(34,214,140), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Nebula", bg = C3(18,10,32), panel = C3(18,10,32), card = C3(32,18,56), input = C3(25,14,45), off = C3(72,48,110),
    text = C3(244,236,255), sub = C3(160,138,196), stroke = C3(64,40,100), accent = C3(192,132,252), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Solar", bg = C3(24,16,6), panel = C3(24,16,6), card = C3(42,28,10), input = C3(33,22,8), off = C3(100,72,24),
    text = C3(255,245,224), sub = C3(196,170,120), stroke = C3(84,58,18), accent = C3(251,191,36), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Starlight", bg = C3(14,14,34), panel = C3(14,14,34), card = C3(24,24,58), input = C3(19,19,46), off = C3(60,60,118),
    text = C3(238,240,255), sub = C3(150,154,200), stroke = C3(52,52,104), accent = C3(165,180,252), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Cyberpunk", bg = C3(12,6,22), panel = C3(12,6,22), card = C3(26,10,42), input = C3(19,8,33), off = C3(80,30,92),
    text = C3(255,235,250), sub = C3(180,130,190), stroke = C3(70,24,84), accent = C3(255,46,151), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Abyss", bg = C3(4,14,20), panel = C3(4,14,20), card = C3(8,26,36), input = C3(6,20,28), off = C3(24,70,86),
    text = C3(220,246,252), sub = C3(120,168,182), stroke = C3(18,58,72), accent = C3(45,212,235), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Sunset", bg = C3(26,12,20), panel = C3(26,12,20), card = C3(46,20,30), input = C3(36,15,24), off = C3(104,52,56),
    text = C3(255,238,228), sub = C3(200,150,140), stroke = C3(90,40,46), accent = C3(251,113,60), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Ocean", bg = C3(6,18,38), panel = C3(6,18,38), card = C3(11,32,64), input = C3(8,25,52), off = C3(34,74,128),
    text = C3(228,242,255), sub = C3(130,164,206), stroke = C3(26,62,112), accent = C3(56,152,255), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Lavender", bg = C3(42,30,84), panel = C3(42,30,84), card = C3(60,44,112), input = C3(50,36,96), off = C3(100,80,164),
    text = C3(245,240,255), sub = C3(184,170,224), stroke = C3(90,70,152), accent = C3(196,181,253), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Toxic", bg = C3(8,16,6), panel = C3(8,16,6), card = C3(15,30,10), input = C3(11,24,8), off = C3(52,86,24),
    text = C3(236,252,214), sub = C3(150,184,110), stroke = C3(42,72,18), accent = C3(163,230,53), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Royal", bg = C3(22,16,56), panel = C3(22,16,56), card = C3(36,26,88), input = C3(29,20,72), off = C3(80,64,150),
    text = C3(248,244,255), sub = C3(176,164,214), stroke = C3(70,54,134), accent = C3(250,204,21), corner = 20, bgT = 0.16, cardT = 0.28})
table.insert(THEMES, {name = "Shadow", bg = C3(10,10,12), panel = C3(10,10,12), card = C3(22,22,26), input = C3(17,17,20), off = C3(58,58,66),
    text = C3(238,238,242), sub = C3(140,140,152), stroke = C3(46,46,54), accent = C3(170,170,184), corner = 20, bgT = 0.16, cardT = 0.28})

local XMAS = #THEMES - 1 -- default theme (Full Dark)

local T = THEMES[XMAS]
local themeIndex = XMAS
local Accent = T.accent
local S = {anim = true, low = false, quality = "High", mult = 1, opac = 1, uiScale = 1, toasts = true, toggleKey = Enum.KeyCode.RightShift,
    panicKey = Enum.KeyCode.End, dashKey = Enum.KeyCode.X, round = 0, remember = false, toastPos = "Bottom", snow = true,
    animSpeed = 56, dock = Config.DockSide or "Left", rememberPage = true, descriptions = true, tooltips = true,
    savePower = true, pauseHidden = true, lowCpu = false, autoRate = true, blur = false, backdrop = true, tilt = false, menuHold = false, escClose = false, panicConfirm = false, ambience = "Off"}
S.uiScale = 1.14
local D = {descs = {}, lastInput = os.clock(), fps = 60, page = nil, subTab = "Interface"} -- design-system state

local styles = {}
local function style(inst, fn)
    pcall(fn)
    table.insert(styles, {inst, fn})
end
local function applyAll()
    for i = #styles, 1, -1 do
        local s = styles[i]
        if s[1] and s[1].Parent then pcall(s[2]) else table.remove(styles, i) end
    end
end
local fontCache = {}
local function resolveFont(name, fallback)
    if not name then return fallback end
    local f = fontCache[name]
    if f == nil then
        local ok, v = pcall(function() return Enum.Font[name] end)
        f = ok and v or false
        fontCache[name] = f
    end
    return f or fallback
end
local function fontR()
    local cf = resolveFont(Config.CustomFont, nil)
    if cf then return cf end
    if Config.NonLatin then return Enum.Font.SourceSans end
    if T.code then return Enum.Font.Code end
    return resolveFont(T.fontR, Enum.Font.GothamMedium)
end
local function fontB()
    local cf = resolveFont(Config.CustomFont, nil)
    if cf then return cf end
    if Config.NonLatin then return Enum.Font.SourceSansBold end
    if T.code then return Enum.Font.Code end
    return resolveFont(T.fontB or T.fontR, Enum.Font.GothamBold)
end

------------------------------------------------------------------------
-- 2. UI LIBRARY
------------------------------------------------------------------------
local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do if k ~= "Parent" then o[k] = v end end
    for _, c in ipairs(children or {}) do c.Parent = o end
    if props and props.Parent then o.Parent = props.Parent end
    return o
end

-- v2.18: one tween per property, and a new tween cancels the old one on the same property
-- (overlapping tweens were the main cause of jittery / stuck animations)
local activeTw = setmetatable({}, {__mode = "k"})
local function easeStyle()
    local ok, e = pcall(function() return Enum.EasingStyle[T.ease or "Quad"] end)
    return ok and e or Enum.EasingStyle.Quad
end
local function tw(inst, props, t, es, ed)
    if not inst then return end
    t = (t or 0.2) * (56 / math.max(10, S.animSpeed)) -- Animation Speed: 56% = 1x
    local reg = activeTw[inst]
    if not reg then reg = {}; activeTw[inst] = reg end
    for k, v in pairs(props) do
        local old = reg[k]
        if old then pcall(function() old:Cancel() end); reg[k] = nil end
        if not S.anim then
            inst[k] = v
        else
            local tween = TweenService:Create(inst, TweenInfo.new(t or 0.2, es or Enum.EasingStyle.Quad, ed or Enum.EasingDirection.Out), {[k] = v})
            reg[k] = tween
            tween.Completed:Connect(function() if reg[k] == tween then reg[k] = nil end end)
            tween:Play()
        end
    end
end

local function toastErr(e) return tostring(e):sub(1, 90) end
local toast -- forward

local function safeCall(fn, ...)
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(fn, table.unpack(args, 1, args.n))
        if not ok then
            warn("[SILO] " .. tostring(err))
            if toast then toast("Error: " .. toastErr(err), "bad") end
        end
    end)
end

local function paintBG(inst, role)
    style(inst, function()
        inst.BackgroundColor3 = T[role]
        if role == "bg" then inst.BackgroundTransparency = T.bgT * S.mult
        elseif role == "panel" then inst.BackgroundTransparency = (T.bgT * 0.5 + ((T.name == "Frosted Glass" or T.glass) and 0.85 or 0)) * S.mult
        elseif role == "card" then inst.BackgroundTransparency = T.cardT * S.mult
        elseif role == "input" then inst.BackgroundTransparency = math.min(1, T.cardT * 0.6) * S.mult
        else inst.BackgroundTransparency = 0 end
        if role == "bg" or role == "panel" or role == "card" or role == "input" then
            inst.BackgroundTransparency = math.min(1, inst.BackgroundTransparency + (1 - S.opac) * 0.7)
        end
    end)
end

local function accentBG(inst)
    style(inst, function() inst.BackgroundColor3 = Accent end)
end

local function corner(p, kind)
    local c = New("UICorner", {Parent = p})
    style(c, function()
        local r = T.corner > 0 and math.max(0, T.corner + (S.round or 0)) or 0
        if kind == "p" then c.CornerRadius = UDim.new(0, T.corner > 0 and 999 or 0)
        elseif kind == "s" then c.CornerRadius = UDim.new(0, math.floor(r * 0.65))
        else c.CornerRadius = UDim.new(0, r) end
    end)
    return c
end

local function stroke(p)
    local s = New("UIStroke", {Parent = p, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(s, function() s.Color = T.stroke; s.Transparency = T.strokeT or 0.25; s.Thickness = T.bw or 1 end)
    return s
end

local function pad(p, n)
    return New("UIPadding", {Parent = p, PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n), PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n)})
end

local function list(p, gap, dir, ha, va)
    return New("UIListLayout", {Parent = p, Padding = UDim.new(0, gap or 0), FillDirection = dir or Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = ha or Enum.HorizontalAlignment.Left,
        VerticalAlignment = va or Enum.VerticalAlignment.Top})
end

local function label(parent, text, size, role, bold, props)
    local l = New("TextLabel", {Parent = parent, BackgroundTransparency = 1, Text = text, TextSize = size, BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, 0, 0, size + 4)})
    for k, v in pairs(props or {}) do l[k] = v end
    style(l, function() l.TextColor3 = T[role or "text"]; l.Font = bold and fontB() or fontR() end)
    return l
end

local function frame(parent, role, size, props)
    local f = New("Frame", {Parent = parent, Size = size or UDim2.new(1, 0, 1, 0), BorderSizePixel = 0})
    for k, v in pairs(props or {}) do f[k] = v end
    paintBG(f, role)
    return f
end

local function card(parent, size, props)
    local f = frame(parent, "card", size, props)
    corner(f); stroke(f)
    return f
end

local function button(parent, text, size, cb, isAccent, props)
    local b = New("TextButton", {Parent = parent, Size = size or UDim2.fromOffset(80, 28), Text = text, TextSize = 12,
        BorderSizePixel = 0, AutoButtonColor = true})
    for k, v in pairs(props or {}) do b[k] = v end
    corner(b, isAccent and "p" or "s")
    local as_, hov_
    if isAccent then
        as_ = New("UIStroke", {Parent = b, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        b.AutoButtonColor = false
        b.MouseEnter:Connect(function()
            hov_ = true
            tw(as_, {Transparency = 0.05, Thickness = 1.6}, 0.16)
            tw(b, {BackgroundColor3 = T.input:Lerp(Accent, 0.32), BackgroundTransparency = 0.1}, 0.16)
        end)
        b.MouseLeave:Connect(function()
            hov_ = false
            tw(as_, {Transparency = 0.5, Thickness = 1}, 0.22)
            tw(b, {BackgroundColor3 = T.input, BackgroundTransparency = 0.3}, 0.22)
        end)
    end
    style(b, function()
        b.Font = fontB()
        if isAccent then
            b.BackgroundColor3 = hov_ and T.input:Lerp(Accent, 0.32) or T.input; b.BackgroundTransparency = hov_ and 0.1 or 0.3
            b.TextColor3 = T.text:Lerp(Accent, 0.35)
            as_.Color = Accent; as_.Transparency = hov_ and 0.05 or 0.5
        else
            b.BackgroundColor3 = T.input; b.BackgroundTransparency = math.min(1, T.cardT * 0.6) * S.mult; b.TextColor3 = T.text
        end
    end)
    if cb then b.MouseButton1Click:Connect(function() safeCall(cb) end) end
    D.press(b)
    return b
end

-- Press feedback: a small spring-like squash on any clickable surface
function D.monoLabel(parent, text, props)
    local l = New("TextLabel", {Parent = parent, BackgroundTransparency = 1, Text = text, TextSize = 11, BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.None})
    for k, v in pairs(props or {}) do l[k] = v end
    style(l, function() l.TextColor3 = T.sub; l.Font = Enum.Font.Code end)
    return l
end
local glideTok = setmetatable({}, {__mode = "k"})
function D.glide(inst, pos, size)
    if not S.anim then inst.Position, inst.Size = pos, size return end
    local p0, s0 = inst.Position, inst.Size
    local x1, y1 = math.min(p0.X.Offset, pos.X.Offset), math.min(p0.Y.Offset, pos.Y.Offset)
    local x2 = math.max(p0.X.Offset + s0.X.Offset, pos.X.Offset + size.X.Offset)
    local y2 = math.max(p0.Y.Offset + s0.Y.Offset, pos.Y.Offset + size.Y.Offset)
    local tok = (glideTok[inst] or 0) + 1
    glideTok[inst] = tok
    tw(inst, {Position = UDim2.fromOffset(x1, y1), Size = UDim2.fromOffset(x2 - x1, y2 - y1)}, 0.12, Enum.EasingStyle.Quad)
    task.delay(0.12 * 56 / math.max(10, S.animSpeed), function()
        if glideTok[inst] == tok then tw(inst, {Position = pos, Size = size}, 0.38, Enum.EasingStyle.Back) end
    end)
end
function D.press(b, amount)
    local sc = New("UIScale", {Parent = b, Scale = 1})
    b.InputBegan:Connect(function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then tw(sc, {Scale = amount or 0.95}, 0.08) end
    end)
    b.InputEnded:Connect(function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then tw(sc, {Scale = 1}, 0.22, Enum.EasingStyle.Back) end
    end)
    return sc
end

-- Description text that "Show Descriptions" can hide
function D.desc(l)
    table.insert(D.descs, l)
    l.Visible = S.descriptions
    return l
end

-- Lucide icon renderer: one tinted ImageLabel per Config.Icons entry
local function resolveColor(c)
    if type(c) == "function" then return c() end
    if typeof(c) == "Color3" then return c end
    if c == "accent" then return Accent end
    return T[c or "text"] or T.text
end

local function drawIcon(parent, name, px, color, props)
    local def = Config.Icons[name] or Config.Icons.Home
    local holder = New("ImageLabel", {Parent = parent, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(px, px), Name = "Icon_" .. tostring(name),
        Image = "rbxassetid://" .. def[1], ImageRectSize = Vector2.new(48, 48), ImageRectOffset = Vector2.new(def[2], def[3]), ScaleType = Enum.ScaleType.Fit})
    for k, v in pairs(props or {}) do holder[k] = v end

    local function paint()
        holder.ImageColor3 = resolveColor(color)
    end
    style(holder, paint)
    return holder, paint
end

-- Emblem: removes the white box that is baked into the PNG (runtime knock-out via EditableImage), then tints it per theme
local logoLabels, logoContent = {}, nil
local function applyLogo(img)
    img.BackgroundTransparency = 1
    img.ImageTransparency = 0
    img.Image = LOGO
    New("UICorner", {Parent = img, CornerRadius = UDim.new(0.2, 0)})
    table.insert(logoLabels, img)
    style(img, function()
        img.ImageColor3 = (logoContent and Config.LogoStyle == "silhouette") and T.text or WHITE
    end)
    if logoContent then pcall(function() img.ImageContent = logoContent end) end
end
task.spawn(function()
    pcall(function()
        local AS = game:GetService("AssetService")
        local ei
        pcall(function() ei = AS:CreateEditableImageAsync(Content.fromAssetId(tonumber(Config.LogoId))) end)
        if not ei then pcall(function() ei = AS:CreateEditableImageAsync(LOGO) end) end
        if not ei then return end
        local size = ei.Size
        if size.X * size.Y > 2048 * 2048 then return end
        local buf = ei:ReadPixelsBuffer(Vector2.new(0, 0), size)
        local silhouette = Config.LogoStyle == "silhouette"
        for i = 0, size.X * size.Y - 1 do
            local o = i * 4
            local r, g, b, a = buffer.readu8(buf, o), buffer.readu8(buf, o + 1), buffer.readu8(buf, o + 2), buffer.readu8(buf, o + 3)
            local m = math.min(r, g, b)
            if silhouette then
                local na = (m >= 235) and 0 or math.min(a, 255, math.floor((255 - m) * 2))
                buffer.writeu8(buf, o, 255); buffer.writeu8(buf, o + 1, 255); buffer.writeu8(buf, o + 2, 255); buffer.writeu8(buf, o + 3, na)
            elseif m >= 238 then
                buffer.writeu8(buf, o + 3, 0)
            elseif m > 214 then
                buffer.writeu8(buf, o + 3, math.floor(a * (238 - m) / 24))
            end
            if i % 65536 == 0 then task.wait() end
        end
        ei:WritePixelsBuffer(Vector2.new(0, 0), size, buf)
        logoContent = Content.fromObject(ei)
        for _, l in ipairs(logoLabels) do pcall(function() l.ImageContent = logoContent end) end
        applyAll()
    end)
end)

-- Buttons with Lucide icons
local function iconButton(parent, name, size, cb, isAccent, px, props)
    local b = button(parent, "", size, cb, isAccent, props)
    drawIcon(b, name, px or 16, function() return isAccent and WHITE or T.text end, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
    return b
end
local function textIconButton(parent, name, text, size, cb, isAccent, props)
    local b = button(parent, text, size, cb, isAccent, props)
    New("UIPadding", {Parent = b, PaddingLeft = UDim.new(0, 20)})
    drawIcon(b, name, 14, function() return isAccent and WHITE or T.text end, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -14 + 0, 0.5, 0)})
    return b
end

-- A pill whose highlight state is controlled externally
local function pill(parent, text, cb)
    local active = false
    local b = New("TextButton", {Parent = parent, Size = UDim2.fromOffset(86, 26), Text = text, TextSize = 12, BorderSizePixel = 0, AutoButtonColor = false})
    corner(b, "p")
    local function paint()
        b.Font = fontB()
        b.BackgroundColor3 = active and Accent or T.input
        b.BackgroundTransparency = active and 0 or math.min(1, T.cardT * 0.6) * S.mult
        b.TextColor3 = active and WHITE or T.text
    end
    style(b, paint)
    b.MouseButton1Click:Connect(function() safeCall(cb) end)
    return b, function(v) active = v; paint() end
end

local function toggle(parent, default, cb)
    local on = default or false
    local track = New("TextButton", {Parent = parent, Size = UDim2.fromOffset(36, 20), Text = "", AutoButtonColor = false, BorderSizePixel = 0})
    corner(track, "p")
    local ts = New("UIStroke", {Parent = track, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    local halo = New("Frame", {Parent = track, Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 1})
    New("UICorner", {Parent = halo, CornerRadius = UDim.new(1, 0)})
    local knob = New("Frame", {Parent = track, Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 2})
    New("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    local function place() return on and UDim2.fromOffset(26, 10) or UDim2.fromOffset(10, 10) end
    knob.Position, halo.Position = place(), place()
    local function paint()
        track.BackgroundColor3 = on and T.input:Lerp(Accent, 0.3) or T.input
        ts.Color = on and Accent or T.stroke
        ts.Transparency = on and 0.6 or 0.25
        knob.BackgroundColor3 = on and Accent or T.sub
        halo.BackgroundColor3 = Accent
        halo.BackgroundTransparency = on and 0.72 or 1
    end
    style(track, paint)
    local obj = {}
    function obj.Set(v, silent)
        on = v
        tw(track, {BackgroundColor3 = on and T.input:Lerp(Accent, 0.3) or T.input}, 0.24)
        tw(ts, {Color = on and Accent or T.stroke, Transparency = on and 0.6 or 0.25}, 0.24)
        tw(knob, {Position = place(), BackgroundColor3 = on and Accent or T.sub}, 0.24, Enum.EasingStyle.Back)
        tw(halo, {Position = place(), BackgroundTransparency = on and 0.72 or 1}, 0.24, Enum.EasingStyle.Back)
        if not silent and cb then safeCall(cb, on) end
    end
    function obj.Get() return on end
    track.MouseButton1Click:Connect(function() obj.Set(not on) end)
    obj.Frame = track
    D.press(track, 0.9)
    return obj
end

local function textbox(parent, text, size, props)
    local b = New("TextBox", {Parent = parent, Size = size, Text = text, TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0,
        PlaceholderText = "", TextXAlignment = Enum.TextXAlignment.Center})
    for k, v in pairs(props or {}) do b[k] = v end
    corner(b, "s"); paintBG(b, "input")
    style(b, function() b.TextColor3 = T.text; b.PlaceholderColor3 = T.sub; b.Font = fontR() end)
    return b
end

local function stepper(parent, val, min, max, step, cb)
    local f = New("Frame", {Parent = parent, Size = UDim2.fromOffset(104, 26), BackgroundTransparency = 1})
    local v = val
    local minus = button(f, "-", UDim2.fromOffset(26, 26))
    local box = textbox(f, tostring(v), UDim2.fromOffset(48, 26), {Position = UDim2.fromOffset(28, 0)})
    local plus = button(f, "+", UDim2.fromOffset(26, 26), nil, false, {Position = UDim2.fromOffset(78, 0)})
    local function set(n, silent)
        n = math.clamp(n, min, max)
        v = n; box.Text = tostring(v)
        if not silent and cb then safeCall(cb, v) end
    end
    minus.MouseButton1Click:Connect(function() set(v - step) end)
    plus.MouseButton1Click:Connect(function() set(v + step) end)
    box.FocusLost:Connect(function()
        local n = tonumber(box.Text)
        if n then set(n) else box.Text = tostring(v) end
    end)
    return {Set = function(n) set(n, true) end, Get = function() return v end, Frame = f}
end

local function slider(parent, min, max, val, cb, size, pos)
    local bar = New("Frame", {Parent = parent, Size = size or UDim2.new(1, 0, 0, 6), Position = pos or UDim2.new(), BorderSizePixel = 0})
    paintBG(bar, "off"); corner(bar, "p")
    local fill = New("Frame", {Parent = bar, Size = UDim2.fromScale(0, 1), BorderSizePixel = 0})
    accentBG(fill); corner(fill, "p")
    local knob = New("Frame", {Parent = bar, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0})
    New("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    local ks = New("UIStroke", {Parent = knob, Thickness = 3, Transparency = 0.7})
    style(ks, function() ks.Color = Accent; knob.BackgroundColor3 = Accent end)
    local hit = New("TextButton", {Parent = bar, Size = UDim2.new(1, 0, 0, 24), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundTransparency = 1, Text = ""})
    local v, dragging = val, false
    local function render()
        local a = math.clamp((v - min) / (max - min), 0, 1)
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
    end
    local function setFrom(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
        v = math.floor(min + (max - min) * a + 0.5)
        render()
        if cb then cb(v) end
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then dragging = true; setFrom(i.Position.X) end
    end)
    connect(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == MMOVE or i.UserInputType == TOUCH) then setFrom(i.Position.X) end
    end)
    connect(UIS.InputEnded, function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then dragging = false end
    end)
    render()
    return {Set = function(n) v = math.clamp(n, min, max); render() end, Get = function() return v end, Bar = bar}
end

-- In-flow dropdown (expands downward inside AutomaticSize containers)
local function dropdown(parent, getOptions, onSelect, default, width)
    local holder = New("Frame", {Parent = parent, Size = UDim2.fromOffset(width or 150, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
    list(holder, 3)
    local cur = default or "Select"
    local btn = button(holder, cur .. "  v", UDim2.new(1, 0, 0, 28))
    local box = New("Frame", {Parent = holder, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false})
    list(box, 2)
    local obj = {}
    function obj.Rebuild()
        for _, c in ipairs(box:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for _, o in ipairs(getOptions()) do
            button(box, o, UDim2.new(1, 0, 0, 24), function()
                cur = o; btn.Text = o .. "  v"; box.Visible = false
                onSelect(o)
            end)
        end
    end
    function obj.Set(o) cur = o; btn.Text = o .. "  v" end
    function obj.Get() return cur end
    btn.MouseButton1Click:Connect(function() obj.Rebuild(); box.Visible = not box.Visible end)
    obj.holder = holder
    return obj
end

local function draggable(handle, target, onTap)
    local drag, moved, start, orig = false, false, nil, nil
    connect(handle.InputBegan, function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then
            drag, moved, start, orig = true, false, i.Position, target.Position
            local c
            c = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    drag = false
                    c:Disconnect()
                    if not moved and onTap then onTap() end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(i)
        if drag and (i.UserInputType == MMOVE or i.UserInputType == TOUCH) then
            local d = i.Position - start
            if d.Magnitude > 6 then moved = true end
            if moved then
                target.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
            end
        end
    end)
end

------------------------------------------------------------------------
-- 3. WINDOW SHELL
------------------------------------------------------------------------
local gui = New("ScreenGui", {Name = "SILO", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 999})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
do
    local targets = {
        function() return game:GetService("CoreGui") end,
        function() return gethui and gethui() end,
        function() return LP:WaitForChild("PlayerGui", 10) end,
    }
    for _, get in ipairs(targets) do
        local ok, p = pcall(get)
        if ok and p then
            pcall(function() gui.Parent = p end)
            if gui.Parent then break end
        end
    end
end

-- Toasts
local toastHolder = New("Frame", {Parent = gui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
    Size = UDim2.fromOffset(300, 10), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 50})
do
    local lay = New("UIListLayout", {Parent = toastHolder, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom})
end
local toastN = 0
-- glass notification cards that spring in from the right edge (same look as the window: translucent fill, hairline border, violet accent)
toast = function(text, kind, dur)
    if S.toasts == false and kind ~= "bad" then return end
    dur = dur or 3
    toastN += 1
    local col = kind == "bad" and BAD or (kind == "good" and GOOD or Accent)
    local wrap = New("Frame", {Parent = toastHolder, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = S.toastPos == "Top" and -toastN or toastN, ZIndex = 51})
    local f = New("TextButton", {Parent = wrap, Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0, BackgroundColor3 = T.card, BackgroundTransparency = 0.12, Position = UDim2.fromOffset(340, 0), ZIndex = 51})
    New("UICorner", {Parent = f, CornerRadius = UDim.new(0, 14)})
    local st = New("UIStroke", {Parent = f, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1,
        Color = (0.299 * T.bg.R + 0.587 * T.bg.G + 0.114 * T.bg.B) > 0.6 and T.stroke or Color3.new(1, 1, 1),
        Transparency = (0.299 * T.bg.R + 0.587 * T.bg.G + 0.114 * T.bg.B) > 0.6 and 0.2 or 0.9})
    New("UIPadding", {Parent = f, PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 11), PaddingBottom = UDim.new(0, 15)})
    -- violet / green / red accent bar
    local bar = New("Frame", {Parent = f, BorderSizePixel = 0, BackgroundColor3 = col, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -13, 0.5, -2),
        Size = UDim2.new(0, 3, 1, -8), ZIndex = 53})
    New("UICorner", {Parent = bar, CornerRadius = UDim.new(1, 0)})
    local l = New("TextLabel", {Parent = f, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12, Font = Enum.Font.GothamMedium, TextColor3 = T.text, ZIndex = 52})
    -- time-left line along the bottom edge
    local track = New("Frame", {Parent = f, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -8, 1, 10), Size = UDim2.new(1, 16, 0, 2), ZIndex = 53})
    local prog = New("Frame", {Parent = track, BorderSizePixel = 0, BackgroundColor3 = col, BackgroundTransparency = 0.35, Size = UDim2.new(1, 0, 1, 0), ZIndex = 53})
    New("UICorner", {Parent = prog, CornerRadius = UDim.new(1, 0)})
    tw(f, {Position = UDim2.fromOffset(0, 0)}, 0.42, Enum.EasingStyle.Back)
    tw(prog, {Size = UDim2.new(0, 0, 1, 0)}, dur, Enum.EasingStyle.Linear)
    local closing = false
    local function close()
        if closing then return end
        closing = true
        tw(f, {Position = UDim2.fromOffset(340, 0), BackgroundTransparency = 1}, 0.3, Enum.EasingStyle.Quad)
        tw(l, {TextTransparency = 1}, 0.2); tw(st, {Transparency = 1}, 0.2); tw(bar, {BackgroundTransparency = 1}, 0.2)
        task.wait(0.34)
        wrap:Destroy()
    end
    f.MouseButton1Click:Connect(close)
    task.delay(dur, function() if wrap.Parent then close() end end)
end

-- Main window
local DESIGN_W, DESIGN_H = 790, 520
D.HEAD, D.DOCKW, D.DOCKH, D.GAP = 66, 156, 56, 22
local SIZE_ORDER = {"Small", "Medium", "Large"}
-- Medium is exactly 2x Small, Large is exactly 2x Medium. Tune Small here; everything else follows.
local SMALL_SCALE = 0.45
local SIZE_SCALE = {Small = SMALL_SCALE, Medium = SMALL_SCALE * 2, Large = SMALL_SCALE * 4}
local sizeName = "Medium"
local function targetScale()
    local v = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local side = S.dock == "Left" or S.dock == "Right"
    local w = DESIGN_W + (side and (D.DOCKW + D.GAP) or 0)
    local h = DESIGN_H + (side and 0 or (D.DOCKH + D.GAP))
    return math.max(0.35, math.min(SIZE_SCALE[sizeName] * S.uiScale, (v.X - 20) / w, (v.Y - 20) / h))
end

local shadow = New("ImageLabel", {Parent = gui, BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ImageColor3 = Color3.new(0, 0, 0),
    ImageTransparency = 0.5, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 0})

do
------------------------------------------------------------------------
-- SCREEN AMBIENCE: decorative layer drawn behind the glass window (Settings -> Window)
------------------------------------------------------------------------
local AMB = {mode = "Off", paints = {}, t = 0, bw = 0, bh = 0}
AMB.MODES = {"Off", "Starfield", "Snowfall", "Rain", "Aurora / Nebula", "Embers / Sparks",
    "Digital Rain", "Sakura / Petals", "Dot Grid / Mesh", "Vignette Glow", "Scanlines"}
AMB.layer = New("Frame", {Name = "ScreenAmbience", Parent = gui, BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, 0), Visible = false, ClipsDescendants = true})

local function ambView()
    local cam = workspace.CurrentCamera
    local v = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    return math.max(v.X, 1), math.max(v.Y, 1)
end
local function ambRand(a, b) return a + math.random() * (b - a) end
local function ambRound(f, r) New("UICorner", {Parent = f, CornerRadius = UDim.new(r or 1, 0)}) end
-- colours by role, so every particle re-tints when the theme changes
local function ambColor(role)
    if role == "accent" then return T.accent
    elseif role == "text" then return T.text
    elseif role == "pink" then return Color3.fromRGB(255, 184, 212)
    elseif role == "warm" then return Color3.fromRGB(255, 160, 80)
    elseif role == "rain" then return Color3.fromRGB(190, 205, 235)
    elseif role == "bg" then return Color3.new(0, 0, 0) end
    return Color3.fromRGB(240, 244, 255) -- "white"
end
local function ambNew(props, role, prop)
    props.Parent = AMB.layer; props.BorderSizePixel = 0
    if not prop then props.BackgroundColor3 = ambColor(role) end
    local f = New("Frame", props)
    table.insert(AMB.paints, {f = f, role = role, prop = prop or "BackgroundColor3"})
    return f
end
-- generic particle system: make(w, h) -> particle table with .f ; step(p, dt, t, w, h)
local function ambSystem(count, make, step)
    return function(w, h)
        local list = {}
        for i = 1, count do list[i] = make(w, h) end
        return function(dt, t, cw, ch)
            for i = 1, #list do step(list[i], dt, t, cw, ch) end
        end
    end
end

local BUILD = {}

BUILD["Starfield"] = ambSystem(110, function(w, h)
    local s = ambRand(1.5, 3.2)
    local p = {}
    p.f = ambNew({Size = UDim2.fromOffset(s, s), AnchorPoint = Vector2.new(0.5, 0.5)}, "white")
    ambRound(p.f)
    p.x, p.y = math.random() * w, math.random() * h
    p.vx, p.vy = ambRand(-9, -3), ambRand(2, 7)
    p.base, p.ph, p.sp = ambRand(0.25, 0.55), math.random() * 6.28, ambRand(0.8, 2.2)
    return p
end, function(p, dt, t, cw, ch)
    p.x = (p.x + p.vx * dt) % cw
    p.y = (p.y + p.vy * dt) % ch
    p.f.Position = UDim2.fromOffset(p.x, p.y)
    p.f.BackgroundTransparency = math.clamp(p.base + 0.3 * math.sin(t * p.sp + p.ph), 0, 0.92)
end)

BUILD["Snowfall"] = ambSystem(70, function(w, h)
    local s = ambRand(3, 7)
    local p = {}
    p.f = ambNew({Size = UDim2.fromOffset(s, s), AnchorPoint = Vector2.new(0.5, 0.5)}, "white")
    ambRound(p.f)
    p.x, p.y = math.random() * w, math.random() * h
    p.vy, p.sw = ambRand(22, 55), ambRand(6, 16)
    p.base, p.ph, p.sp = ambRand(0.45, 0.7), math.random() * 6.28, ambRand(0.4, 1.1)
    return p
end, function(p, dt, t, cw, ch)
    p.y = p.y + p.vy * dt
    if p.y > ch + 10 then p.y = -10; p.x = math.random() * cw end
    p.x = (p.x + math.sin(t * p.sp + p.ph) * p.sw * dt) % cw
    p.f.Position = UDim2.fromOffset(p.x, p.y)
    p.f.BackgroundTransparency = p.base
end)

BUILD["Rain"] = ambSystem(90, function(w, h)
    local p = {}
    p.f = ambNew({Size = UDim2.fromOffset(1, ambRand(12, 26)), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = -12,
        BackgroundTransparency = ambRand(0.45, 0.75)}, "rain")
    -- fading tail at the top of each streak
    New("UIGradient", {Parent = p.f, Rotation = 90,
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.2)})})
    p.x, p.y = math.random() * w, math.random() * h
    p.vy = ambRand(550, 850)
    p.vx = p.vy * 0.2
    return p
end, function(p, dt, t, cw, ch)
    p.y = p.y + p.vy * dt
    p.x = (p.x + p.vx * dt) % cw
    if p.y > ch + 30 then p.y = -30; p.x = math.random() * cw end
    p.f.Position = UDim2.fromOffset(p.x, p.y)
end)

BUILD["Aurora / Nebula"] = function(w, h)
    local blobs = {}
    for i = 1, 4 do
        local f = ambNew({AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = ambRand(0.86, 0.92)}, "accent")
        ambRound(f)
        blobs[i] = {f = f, bw = ambRand(0.45, 0.7), bh = ambRand(0.35, 0.55), sp = ambRand(0.05, 0.12), ph = math.random() * 6.28}
    end
    return function(dt, t, cw, ch)
        for _, b in ipairs(blobs) do
            local k = 1 + 0.08 * math.sin(t * b.sp * 2 + b.ph)
            b.f.Size = UDim2.fromOffset(cw * b.bw * k, ch * b.bh * k)
            b.f.Position = UDim2.fromOffset(cw * (0.5 + 0.3 * math.sin(t * b.sp + b.ph)),
                ch * (0.5 + 0.25 * math.cos(t * b.sp * 0.8 + b.ph * 1.3)))
        end
    end
end

BUILD["Embers / Sparks"] = ambSystem(55, function(w, h)
    local s = ambRand(2, 4.5)
    local p = {}
    p.f = ambNew({Size = UDim2.fromOffset(s, s), AnchorPoint = Vector2.new(0.5, 0.5)}, "warm")
    ambRound(p.f)
    p.base = ambRand(0.1, 0.3)
    p.x, p.y = math.random() * w, math.random() * h
    p.vy = -ambRand(35, 110)
    p.sw, p.ph, p.sp = ambRand(6, 14), math.random() * 6.28, ambRand(0.6, 1.8)
    return p
end, function(p, dt, t, cw, ch)
    p.y = p.y + p.vy * dt
    p.x = (p.x + math.sin(t * p.sp + p.ph) * p.sw * dt) % cw
    if p.y < -10 then p.y = ch + ambRand(0, 20); p.x = math.random() * cw end
    local r = math.clamp(p.y / ch, 0, 1)
    p.f.BackgroundTransparency = math.clamp(p.base + (1 - r) * 0.7, 0, 0.95)
    p.f.Position = UDim2.fromOffset(p.x, p.y)
end)

BUILD["Digital Rain"] = function(w, h)
    local cols = math.min(60, math.floor(w / 20))
    local pool, list, lh = "0123456789ABCDEF", {}, 15
    for i = 1, math.max(cols, 1) do
        local rows, chars = math.random(8, 22), {}
        for r = 1, rows do
            local k = math.random(1, #pool)
            chars[r] = pool:sub(k, k)
        end
        local f = New("TextLabel", {Parent = AMB.layer, BackgroundTransparency = 1, BorderSizePixel = 0,
            Font = Enum.Font.Code, TextSize = 13, Text = table.concat(chars, "\n"), TextTransparency = 0.72,
            TextColor3 = ambColor("accent"), TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Top, AnchorPoint = Vector2.new(0.5, 0),
            Size = UDim2.fromOffset(16, rows * lh)})
        table.insert(AMB.paints, {f = f, role = "accent", prop = "TextColor3"})
        list[i] = {f = f, x = (i - 0.5) * (w / math.max(cols, 1)), y = -ambRand(0, h), vy = ambRand(60, 170), hh = rows * lh}
    end
    return function(dt, t, cw, ch)
        for _, c in ipairs(list) do
            c.y = c.y + c.vy * dt
            if c.y > ch then c.y = -c.hh; c.vy = ambRand(60, 170) end
            c.f.Position = UDim2.fromOffset(c.x, c.y)
        end
    end
end

BUILD["Sakura / Petals"] = ambSystem(26, function(w, h)
    local p = {}
    p.f = ambNew({Size = UDim2.fromOffset(ambRand(7, 10), ambRand(5, 7)), AnchorPoint = Vector2.new(0.5, 0.5),
        Rotation = math.random(0, 359), BackgroundTransparency = ambRand(0.25, 0.5)}, "pink")
    ambRound(p.f, 0.5)
    p.x, p.y = math.random() * w, math.random() * h
    p.vx, p.vy = ambRand(35, 80), ambRand(45, 85)
    p.spin, p.ph, p.sp = ambRand(-120, 120), math.random() * 6.28, ambRand(0.5, 1.4)
    return p
end, function(p, dt, t, cw, ch)
    p.x = p.x + (p.vx + 15 * math.sin(t * p.sp + p.ph)) * dt
    p.y = p.y + p.vy * dt
    p.f.Rotation = (p.f.Rotation + p.spin * dt) % 360
    if p.x > cw + 12 or p.y > ch + 12 then
        p.x = ambRand(-cw * 0.25, cw * 0.5); p.y = ambRand(-40, -5)
    end
    p.f.Position = UDim2.fromOffset(p.x, p.y)
end)

BUILD["Dot Grid / Mesh"] = function(w, h)
    local sp, dots = 56, {}
    for gx = sp / 2, w, sp do
        for gy = sp / 2, h, sp do
            local f = ambNew({Size = UDim2.fromOffset(2, 2), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(gx, gy), BackgroundTransparency = 0.8}, "accent")
            ambRound(f)
            table.insert(dots, {f = f, x = gx, y = gy, lit = false})
        end
    end
    return function(dt, t, cw, ch)
        local m = UIS:GetMouseLocation()
        for _, d in ipairs(dots) do
            local dx, dy = d.x - m.X, d.y - m.Y
            local k = math.max(0, 1 - math.sqrt(dx * dx + dy * dy) / 170)
            if k > 0 or d.lit then
                d.lit = k > 0
                d.f.Size = UDim2.fromOffset(2 + 5 * k, 2 + 5 * k)
                d.f.BackgroundTransparency = 0.8 - 0.6 * k
            end
        end
    end
end

BUILD["Vignette Glow"] = function(w, h)
    local edges = {}
    local function edge(size, pos, anchor, rot)
        local f = ambNew({Size = size, Position = pos, AnchorPoint = anchor, BackgroundTransparency = 0.3}, "bg")
        New("UIGradient", {Parent = f, Rotation = rot,
            Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})})
        table.insert(edges, f)
    end
    edge(UDim2.new(1, 0, 0.22, 0), UDim2.fromScale(0, 0), Vector2.new(0, 0), 90)
    edge(UDim2.new(1, 0, 0.22, 0), UDim2.fromScale(0, 1), Vector2.new(0, 1), 270)
    edge(UDim2.new(0.14, 0, 1, 0), UDim2.fromScale(0, 0), Vector2.new(0, 0), 0)
    edge(UDim2.new(0.14, 0, 1, 0), UDim2.fromScale(1, 0), Vector2.new(1, 0), 180)
    return function(dt, t)
        local a = 0.22 + 0.12 * math.sin(t * 0.6) -- gentle breathing
        for _, f in ipairs(edges) do f.BackgroundTransparency = a end
    end
end

BUILD["Scanlines"] = function(w, h)
    for y = 0, h, 3 do
        ambNew({Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, y), BackgroundTransparency = 0.86}, "bg")
    end
    return function() end
end

function AMB.set(name)
    local build = BUILD[name]
    if not build then name = "Off" end
    for _, c in ipairs(AMB.layer:GetChildren()) do c:Destroy() end
    AMB.paints, AMB.update, AMB.theme = {}, nil, nil
    AMB.mode = name
    S.ambience = name
    if name == "Off" then AMB.layer.Visible = false; return end
    local w, h = ambView()
    AMB.bw, AMB.bh = w, h
    AMB.update = build(w, h)
    AMB.layer.Visible = true
end

AMB.conn = RunService.RenderStepped:Connect(function(dt)
    if not AMB.layer.Parent then AMB.conn:Disconnect(); return end
    if not AMB.update then return end
    if S.pauseHidden and AMB.win and not AMB.win.Visible then return end
    local w, h = ambView()
    if math.abs(w - AMB.bw) > 4 or math.abs(h - AMB.bh) > 4 then AMB.set(AMB.mode); return end
    if T ~= AMB.theme then
        AMB.theme = T
        for _, p in ipairs(AMB.paints) do
            if p.f.Parent then p.f[p.prop] = ambColor(p.role) end
        end
    end
    AMB.t = AMB.t + dt
    AMB.update(dt, AMB.t, w, h)
end)

D.amb = AMB
end

local main = New("Frame", {Name = "Main", Parent = gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(DESIGN_W, DESIGN_H), BorderSizePixel = 0, ClipsDescendants = true, Visible = false})
local mainScale = New("UIScale", {Parent = main, Scale = targetScale()})
local mainGrad = New("UIGradient", {Parent = main, Enabled = false})
corner(main)
function D.isLight() return (0.299 * T.bg.R + 0.587 * T.bg.G + 0.114 * T.bg.B) > 0.6 end
-- double border: crisp outer hairline (white 8%) + a faint inner highlight along the top edge (white 12%)
function D.glassEdge(host, rad)
    local hs = New("UIStroke", {Parent = host, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(hs, function()
        if D.isLight() then hs.Color = T.stroke; hs.Transparency = 0.2
        else hs.Color = WHITE; hs.Transparency = 0.92 end
    end)
    local hl = New("Frame", {Parent = host, BorderSizePixel = 0, Size = UDim2.new(1, -(rad * 2), 0, 1), Position = UDim2.fromOffset(rad, 1), ZIndex = 6, Active = false})
    New("UIGradient", {Parent = hl, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})})
    style(hl, function() hl.BackgroundColor3 = WHITE; hl.BackgroundTransparency = D.isLight() and 1 or 0.88 end)
    return hs
end
do
    D.glassEdge(main, 18)
    style(shadow, function() shadow.ImageColor3 = Color3.new(0, 0, 0):Lerp(Accent, 0.35) end)
    -- very faint blurred violet glow behind the top-left corner (stacked soft discs, no asset needed)
    for i = 1, 8 do
        local d = 460 - (i - 1) * 52
        local disc = New("Frame", {Parent = main, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(46, 26),
            Size = UDim2.fromOffset(d, d), ZIndex = 4, Active = false})
        New("UICorner", {Parent = disc, CornerRadius = UDim.new(1, 0)})
        style(disc, function() disc.BackgroundColor3 = Accent; disc.BackgroundTransparency = D.isLight() and 1 or 0.978 end)
    end
end
style(main, function()
    if T.grad and not S.low then
        main.BackgroundColor3 = WHITE
        mainGrad.Color = ColorSequence.new(T.grad[1], T.grad[2])
        mainGrad.Rotation = T.grad[3]
        mainGrad.Enabled = true
    else
        main.BackgroundColor3 = T.bg
        mainGrad.Enabled = false
    end
    main.BackgroundTransparency = math.min(1, T.bgT * S.mult + (1 - S.opac) * 0.7)
    shadow.Visible = main.Visible and not S.low
end)
local function syncShadow()
    shadow.Position = main.Position
    shadow.Size = UDim2.fromOffset(DESIGN_W * mainScale.Scale + 46, DESIGN_H * mainScale.Scale + 46)
    shadow.Visible = main.Visible and not S.low
end
mainScale:GetPropertyChangedSignal("Scale"):Connect(syncShadow)
main:GetPropertyChangedSignal("Position"):Connect(syncShadow)
main:GetPropertyChangedSignal("Visible"):Connect(syncShadow)

-- Header: logo | page tabs | search | theme | close
local header = frame(main, "panel", UDim2.new(1, 0, 0, D.HEAD))
corner(header)
local logo = New("ImageLabel", {Parent = header, BackgroundTransparency = 1, BorderSizePixel = 0, ImageTransparency = 0, Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(18, 18), ScaleType = Enum.ScaleType.Fit})
applyLogo(logo)
label(header, "SILO", 21, "text", true, {Position = UDim2.fromOffset(54, 18), Size = UDim2.fromOffset(58, 30), TextYAlignment = Enum.TextYAlignment.Center})
do
    local rule = New("Frame", {Parent = header, BorderSizePixel = 0, Position = UDim2.fromOffset(118, 22), Size = UDim2.fromOffset(1, 22)})
    style(rule, function() rule.BackgroundColor3 = T.stroke end)
end

local tabHolder = New("Frame", {Parent = header, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Visible = false})

local winCtl = New("Frame", {Parent = header, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 17), Size = UDim2.fromOffset(100, 32)})
list(winCtl, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

local content = New("Frame", {Parent = main, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, D.HEAD), Size = UDim2.new(1, 0, 1, -D.HEAD), ClipsDescendants = true})
local pages = {}
local pageUS = {}
for _, n in ipairs({"Hub"}) do
    pages[n] = New("Frame", {Name = n, Parent = content, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
    pageUS[n] = New("UIScale", {Parent = pages[n], Scale = 1})
end

-- Theme effects: every theme has its own animated ambience (particles + a pulsing window border)
do
    local rng = Random.new()
    local NSK = NumberSequenceKeypoint.new
    local W, H = DESIGN_W, DESIGN_H
    local FX = {
        ["SILO Midnight"] = {pulse = 0.9, "stars", "comet"},
        ["Frosted Glass"] = {pulse = 0.6, "bokeh"},
        ["AMOLED Void"] = {pulse = 1.1, "stars", "comet", "sweep"},
        ["Cyberpunk Neon"] = {pulse = 3, "neon"},
        ["Emerald Matrix"] = {pulse = 1.6, "rain"},
        ["Crimson Obsidian"] = {pulse = 1.2, "embers"},
        ["Arctic Light"] = {pulse = 0.7, "sparkle"},
        ["Royal Gold"] = {pulse = 1, "sparkle", "sweep"},
        ["Vaporwave Dusk"] = {pulse = 1.8, "shapes"},
        ["Retro Terminal"] = {pulse = 2.4, "crt"},
        ["Christmas"] = {pulse = 0.8, "snow", "lights"},
        ["Winter Frost"] = {pulse = 0.7, "snow", "sparkle"},
    }
    Config.ThemeFX = FX
    for n, d in pairs(Config.DesignFX or {}) do FX[n] = d end
    local KIND = {snow = {40, "back"}, stars = {28, "back"}, sparkle = {22, "back"}, bokeh = {12, "back"}, embers = {26, "back"},
        shapes = {14, "back"}, rain = {26, "back"}, neon = {9, "top"}, comet = {2, "back"}, lights = {9, "top"}, crt = {2, "top"}, sweep = {1, "top"},
        petals = {26, "back"}, bubbles = {16, "back"}, fireflies = {16, "back"}, aurora = {3, "back"}, pixels = {20, "back"}, scan = {1, "top"}, glitch = {3, "top"},
        ripples = {4, "back"}, confetti = {30, "back"}, orbits = {10, "back"}, waves = {18, "back"}, dust = {24, "back"}, mist = {5, "back"}, grid = {10, "back"}, eq = {20, "back"}, lightning = {1, "top"}}
    local LIGHTS = {C3(239, 68, 68), C3(250, 204, 21), C3(74, 222, 128), C3(56, 189, 248)}
    local SHAPE = {C3(255, 110, 199), C3(90, 220, 255), C3(170, 100, 255)}
    local CH = "01ABCDEF<>/+*"
    local function rc() local n = rng:NextInteger(1, #CH) return CH:sub(n, n) end

    -- ===== extra effect kinds (v2.18): petals bubbles fireflies aurora pixels scan glitch ripples confetti orbits waves dust mist grid eq lightning
    local NEWINIT, NEWUPD, NEWCOL = {}, {}, {}
    local function acc2()
        if T.accent2 then return T.accent2 end
        local h, s, v = Accent:ToHSV()
        return Color3.fromHSV((h + 0.12) % 1, s, v)
    end
    local CONF = {C3(255, 79, 163), C3(61, 217, 235), C3(255, 214, 10), C3(139, 92, 255), C3(74, 222, 128)}
    local function snap8(n) return math.floor(n / 8) * 8 end

    NEWINIT.petals = function(p, f, g, idx)
        local n = rng:NextInteger(5, 9)
        f.Size = UDim2.fromOffset(n, math.floor(n * 0.6)); p.sz = n
        p.v = rng:NextNumber(14, 34); p.sw = rng:NextNumber(10, 30); p.spin = rng:NextNumber(-90, 90)
        p.rot = rng:NextNumber(0, 360); p.base = rng:NextNumber(0.1, 0.4)
    end
    NEWUPD.petals = function(p, f, dt, t)
        p.y += p.v * dt
        if p.y > H + 10 then p.y = -10; p.x = rng:NextNumber(0, W) end
        p.rot += p.spin * dt
        f.Rotation = p.rot; f.BackgroundTransparency = p.base
        f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.8 + p.ph) * p.sw, p.y)
    end
    NEWCOL.petals = function(p) return (p.idx % 2 == 0) and Accent:Lerp(WHITE, 0.45) or acc2():Lerp(WHITE, 0.3) end

    NEWINIT.bubbles = function(p, f, g, idx)
        local n = rng:NextInteger(8, 26)
        f.Size = UDim2.fromOffset(n, n); p.sz = n
        p.vy = -rng:NextNumber(10, 30); p.sw = rng:NextNumber(4, 14)
        p.st.Enabled = true; p.st.Thickness = 1; p.st.Transparency = 0.45
    end
    NEWUPD.bubbles = function(p, f, dt, t)
        p.y += p.vy * dt
        if p.y < -p.sz then p.y = H + p.sz; p.x = rng:NextNumber(0, W) end
        f.BackgroundTransparency = 0.88
        f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.9 + p.ph) * p.sw, p.y)
    end
    NEWCOL.bubbles = function(p) return Accent:Lerp(WHITE, 0.5) end

    NEWINIT.fireflies = function(p, f, g, idx)
        local n = rng:NextInteger(3, 5)
        f.Size = UDim2.fromOffset(n, n)
        p.bx, p.by = rng:NextNumber(0, W), rng:NextNumber(20, H)
        p.ax, p.ay = rng:NextNumber(20, 70), rng:NextNumber(14, 40)
        p.fa, p.fb, p.pv = rng:NextNumber(0.15, 0.5), rng:NextNumber(0.2, 0.6), rng:NextNumber(1, 3)
    end
    NEWUPD.fireflies = function(p, f, dt, t)
        f.Position = UDim2.fromOffset(p.bx + math.sin(t * p.fa + p.ph) * p.ax, p.by + math.cos(t * p.fb + p.ph * 1.7) * p.ay)
        f.BackgroundTransparency = 0.1 + 0.85 * (0.5 + 0.5 * math.sin(t * p.pv + p.ph))
    end
    NEWCOL.fireflies = function(p) return C3(210, 255, 110):Lerp(Accent, 0.3) end

    NEWINIT.aurora = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(W * 1.2, rng:NextInteger(50, 90))
        p.cr.CornerRadius = UDim.new(0.5, 0)
        p.x = W / 2; p.y = H * (0.12 + 0.22 * ((idx - 1) % 3))
        f.Rotation = rng:NextNumber(-8, 8); f.BackgroundTransparency = 0.1
        g.Enabled = true; g.Rotation = 0; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.72), NSK(1, 1)})
    end
    NEWUPD.aurora = function(p, f, dt, t)
        f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.25 + p.ph) * 50, p.y + math.sin(t * 0.4 + p.ph) * 14)
    end
    NEWCOL.aurora = function(p)
        local m = p.idx % 3
        if m == 1 then return Accent elseif m == 2 then return acc2() end
        return Accent:Lerp(acc2(), 0.5)
    end

    NEWINIT.pixels = function(p, f, g, idx)
        local n = rng:NextInteger(4, 6)
        f.Size = UDim2.fromOffset(n, n); p.cr.CornerRadius = UDim.new(0, 0)
        p.v = rng:NextNumber(0.6, 2); p.last = -1
        p.x, p.y = snap8(p.x), snap8(p.y)
    end
    NEWUPD.pixels = function(p, f, dt, t)
        local ph = math.floor(t * p.v + p.ph)
        if ph ~= p.last then
            p.last = ph
            if ph % 2 == 0 then p.x = snap8(rng:NextNumber(0, W)); p.y = snap8(rng:NextNumber(0, H)) end
        end
        f.BackgroundTransparency = (ph % 2 == 0) and 0.15 or 1
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.pixels = function(p) return (p.idx % 3 == 0) and acc2() or Accent end

    NEWINIT.scan = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(W, 14); p.cr.CornerRadius = UDim.new(0, 0)
        p.x = W / 2; p.y = -10; p.v = rng:NextNumber(70, 110); f.BackgroundTransparency = 0.1
        g.Enabled = true; g.Rotation = 90; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.55), NSK(1, 1)})
    end
    NEWUPD.scan = function(p, f, dt, t)
        p.y += p.v * dt
        if p.y > H + 14 then p.y = -14 end
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.scan = function(p) return Accent end

    NEWINIT.glitch = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(80, 3); p.cr.CornerRadius = UDim.new(0, 0)
        p.wait = rng:NextNumber(0.3, 2); p.on = false; f.BackgroundTransparency = 1
    end
    NEWUPD.glitch = function(p, f, dt, t)
        p.wait -= dt
        if p.wait > 0 then return end
        if p.on then
            p.on = false; p.wait = rng:NextNumber(0.4, 2.5); f.BackgroundTransparency = 1
        else
            p.on = true; p.wait = rng:NextNumber(0.04, 0.12)
            f.Size = UDim2.fromOffset(rng:NextInteger(60, 220), rng:NextInteger(2, 8))
            f.Position = UDim2.fromOffset(rng:NextNumber(0, W), rng:NextNumber(0, H))
            f.BackgroundTransparency = 0.3
        end
    end
    NEWCOL.glitch = function(p) return (p.idx % 2 == 0) and acc2() or Accent end

    NEWINIT.ripples = function(p, f, g, idx)
        f.BackgroundTransparency = 1
        p.st.Enabled = true
        p.life = rng:NextNumber(2.2, 3.6); p.age = rng:NextNumber(0, p.life)
    end
    NEWUPD.ripples = function(p, f, dt, t)
        p.age += dt
        if p.age >= p.life then p.age = 0; p.x = rng:NextNumber(0, W); p.y = rng:NextNumber(0, H) end
        local k = p.age / p.life
        local r = 8 + k * 80
        f.Size = UDim2.fromOffset(r * 2, r * 2)
        p.st.Transparency = 0.25 + 0.75 * k
        p.st.Thickness = math.max(0.5, 2 * (1 - k))
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.ripples = function(p) return Accent end

    NEWINIT.confetti = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(4, 8); p.cr.CornerRadius = UDim.new(0, 0)
        p.v = rng:NextNumber(30, 70); p.sw = rng:NextNumber(8, 24); p.spin = rng:NextNumber(-240, 240)
        p.rot = rng:NextNumber(0, 360)
    end
    NEWUPD.confetti = function(p, f, dt, t)
        p.y += p.v * dt
        if p.y > H + 10 then p.y = -10; p.x = rng:NextNumber(0, W) end
        p.rot += p.spin * dt
        f.Rotation = p.rot; f.BackgroundTransparency = 0.1
        f.Size = UDim2.fromOffset(2 + 4 * math.abs(math.sin(t * 3 + p.ph)), 8)
        f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.9 + p.ph) * p.sw, p.y)
    end
    NEWCOL.confetti = function(p) return CONF[p.idx % 5 + 1] end

    NEWINIT.orbits = function(p, f, g, idx)
        local n = rng:NextInteger(3, 5)
        f.Size = UDim2.fromOffset(n, n)
        local cs = {Vector2.new(W * 0.78, H * 0.5), Vector2.new(W * 0.2, H * 0.7), Vector2.new(W * 0.5, H * 0.3)}
        p.c = cs[idx % 3 + 1]; p.R = 22 + (idx % 4) * 14
        p.w = (0.4 + 0.15 * (idx % 5)) * ((idx % 2 == 0) and 1 or -1)
        p.a = rng:NextNumber(0, 6.28); p.base = rng:NextNumber(0.2, 0.6)
    end
    NEWUPD.orbits = function(p, f, dt, t)
        p.a += p.w * dt
        f.BackgroundTransparency = p.base
        f.Position = UDim2.fromOffset(p.c.X + math.cos(p.a) * p.R, p.c.Y + math.sin(p.a) * p.R * 0.55)
    end
    NEWCOL.orbits = function(p) return (p.idx % 2 == 0) and Accent or acc2() end

    NEWINIT.waves = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(4, 4); p.x = (idx - 0.5) * (W / 18); p.y0 = H - 16
    end
    NEWUPD.waves = function(p, f, dt, t)
        local s = math.sin(t * 1.8 + p.idx * 0.55)
        f.BackgroundTransparency = 0.35 + 0.3 * (0.5 + 0.5 * s)
        f.Position = UDim2.fromOffset(p.x, p.y0 + s * 9)
    end
    NEWCOL.waves = function(p) return Accent:Lerp(acc2(), p.idx / 18) end

    NEWINIT.dust = function(p, f, g, idx)
        local n = rng:NextInteger(1, 2)
        f.Size = UDim2.fromOffset(n, n)
        p.vx, p.vy = rng:NextNumber(-8, 8), rng:NextNumber(-8, 8); p.base = rng:NextNumber(0.4, 0.8)
    end
    NEWUPD.dust = function(p, f, dt, t)
        p.x += p.vx * dt; p.y += p.vy * dt
        if p.x < -4 then p.x = W + 4 elseif p.x > W + 4 then p.x = -4 end
        if p.y < -4 then p.y = H + 4 elseif p.y > H + 4 then p.y = -4 end
        f.BackgroundTransparency = math.clamp(p.base + 0.2 * math.sin(t + p.ph), 0, 1)
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.dust = function(p, light) return light and Accent or WHITE end

    NEWINIT.mist = function(p, f, g, idx)
        local n = rng:NextInteger(100, 170)
        f.Size = UDim2.fromOffset(n, n); p.sz = n
        p.vx = rng:NextNumber(4, 14) * ((idx % 2 == 0) and 1 or -1); p.base = rng:NextNumber(0.93, 0.97)
    end
    NEWUPD.mist = function(p, f, dt, t)
        p.x += p.vx * dt
        if p.x > W + p.sz then p.x = -p.sz elseif p.x < -p.sz then p.x = W + p.sz end
        f.BackgroundTransparency = p.base
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.mist = function(p) return (p.idx % 2 == 0) and Accent or acc2() end

    NEWINIT.grid = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(W, 1); p.cr.CornerRadius = UDim.new(0, 0)
        p.x = W / 2; p.phase0 = (idx - 1) / 10
    end
    NEWUPD.grid = function(p, f, dt, t)
        local ph = (p.phase0 + t * 0.12) % 1
        f.Size = UDim2.fromOffset(W, 1 + 2 * ph)
        f.BackgroundTransparency = 0.15 + 0.75 * (1 - ph)
        f.Position = UDim2.fromOffset(W / 2, H * 0.5 + H * 0.5 * ph * ph)
    end
    NEWCOL.grid = function(p) return (p.idx % 2 == 0) and Accent or acc2() end

    NEWINIT.eq = function(p, f, g, idx)
        f.AnchorPoint = Vector2.new(0.5, 1)
        p.cr.CornerRadius = UDim.new(0, 2)
        p.bw = W / 20 * 0.7
        f.Size = UDim2.fromOffset(p.bw, 10)
        p.x = (idx - 0.5) * (W / 20); p.y = H; p.fr = rng:NextNumber(1.8, 5)
    end
    NEWUPD.eq = function(p, f, dt, t)
        local h = 6 + (0.5 + 0.5 * math.sin(t * p.fr + p.ph)) * (0.5 + 0.5 * math.sin(t * 0.7 + p.idx)) * 40
        f.Size = UDim2.fromOffset(p.bw, h)
        f.BackgroundTransparency = 0.55
        f.Position = UDim2.fromOffset(p.x, H)
    end
    NEWCOL.eq = function(p) return Accent:Lerp(acc2(), p.idx / 20) end

    NEWINIT.lightning = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(W, H); p.cr.CornerRadius = UDim.new(0, 0)
        p.x, p.y = W / 2, H / 2; p.wait = rng:NextNumber(2, 6); p.flash = 0; f.BackgroundTransparency = 1
    end
    NEWUPD.lightning = function(p, f, dt, t)
        if p.flash > 0 then
            p.flash -= dt
            local k = math.max(p.flash, 0) / 0.4
            local flick = (math.floor(p.flash * 30) % 2 == 0) and 1 or 0.55
            f.BackgroundTransparency = 1 - 0.28 * k * flick
        else
            f.BackgroundTransparency = 1
            p.wait -= dt
            if p.wait <= 0 then p.flash = 0.4; p.wait = rng:NextNumber(2.5, 7) end
        end
    end
    NEWCOL.lightning = function(p) return C3(210, 225, 255) end

    local back = New("Frame", {Name = "ThemeFXBack", Parent = main,  BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 0, ClipsDescendants = true})
    local top = New("Frame", {Name = "ThemeFXTop", Parent = main, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 20, ClipsDescendants = true})
    back:SetAttribute("NoI18N", true); top:SetAttribute("NoI18N", true)

    local pool = {}
    for i = 1, 96 do
        local f = New("TextLabel", {Parent = back, BackgroundColor3 = WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Text = "", TextSize = 12,
            Font = Enum.Font.Code, TextColor3 = WHITE, ZIndex = 1, Visible = false})
        local cr = New("UICorner", {Parent = f, CornerRadius = UDim.new(1, 0)})
        pool[i] = {f = f, cr = cr, g = New("UIGradient", {Parent = f, Enabled = false}), st = New("UIStroke", {Parent = f, Enabled = false, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})}
    end

    local function init(p, kind, idx)
        local f, g = p.f, p.g
        p.kind, p.idx = kind, idx
        p.x, p.y = rng:NextNumber(0, W), rng:NextNumber(0, H)
        p.ph, p.sw, p.ice, p.rot = rng:NextNumber(0, 6.28), rng:NextNumber(6, 16), rng:NextNumber() < 0.4, 0
        f.Parent = (KIND[kind][2] == "top") and top or back
        f.Rotation = 0; f.Text = ""; f.TextTransparency = 0; f.BackgroundTransparency = 0
        g.Enabled = false; g.Rotation = 0
        f.AnchorPoint = Vector2.new(0.5, 0.5); p.st.Enabled = false
        p.cr.CornerRadius = UDim.new(1, 0)
        local function sz(n) p.sz = n; f.Size = UDim2.fromOffset(n, n) end
        if kind == "snow" then
            sz(rng:NextInteger(2, 5)); p.v = rng:NextNumber(16, 42); p.base = rng:NextNumber(0.15, 0.5)
        elseif kind == "stars" then
            sz(rng:NextInteger(1, 3)); p.v = rng:NextNumber(1, 3.2)
        elseif kind == "sparkle" then
            sz(rng:NextInteger(3, 5)); f.Rotation = 45; p.cr.CornerRadius = UDim.new(0, 0); p.v = rng:NextNumber(1.2, 3.5)
        elseif kind == "bokeh" then
            sz(rng:NextInteger(14, 40)); p.vy = -rng:NextNumber(6, 18); p.base = rng:NextNumber(0.86, 0.94)
        elseif kind == "embers" then
            sz(rng:NextInteger(2, 4)); p.vy = -rng:NextNumber(18, 46)
        elseif kind == "shapes" then
            sz(rng:NextInteger(8, 18)); p.cr.CornerRadius = UDim.new(0, p.ice and 0 or 99); p.vy = -rng:NextNumber(10, 24)
            p.spin = rng:NextNumber(-40, 40); p.base = rng:NextNumber(0.55, 0.75)
        elseif kind == "rain" then
            f.BackgroundTransparency = 1; f.Size = UDim2.fromOffset(12, 14); f.Text = rc(); p.sz = 14
            p.x = math.floor(rng:NextNumber(0, W) / 14) * 14 + 7; p.v = rng:NextNumber(50, 120)
        elseif kind == "neon" then
            f.Size = UDim2.fromOffset(rng:NextInteger(40, 120), rng:NextInteger(1, 2)); p.cr.CornerRadius = UDim.new(0, 0)
            p.v = rng:NextNumber(150, 380) * (p.ice and 1 or -1); p.base = rng:NextNumber(0.35, 0.7); p.y = rng:NextNumber(50, H - 10)
            g.Enabled = true; g.Rotation = p.ice and 0 or 180; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(1, 0)})
        elseif kind == "crt" then
            f.Size = UDim2.fromOffset(W, 26); p.cr.CornerRadius = UDim.new(0, 0); p.x = W / 2; p.y = (idx == 1) and -13 or H / 2; p.v = rng:NextNumber(35, 60)
            g.Enabled = true; g.Rotation = 90; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.9), NSK(1, 1)})
        elseif kind == "comet" then
            f.Size = UDim2.fromOffset(70, 2); f.Rotation = 25; p.cr.CornerRadius = UDim.new(0, 0)
            p.wait = rng:NextNumber(0, 4); p.x = rng:NextNumber(-100, W * 0.5); p.y = rng:NextNumber(0, H * 0.4); p.v = rng:NextNumber(320, 480)
            g.Enabled = true; g.Rotation = 0; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(1, 0)})
        elseif kind == "lights" then
            sz(6); p.x = (idx - 0.5) * (W / 9); p.y = 6 + (idx % 2) * 5; p.v = rng:NextNumber(1.5, 3)
        elseif kind == "sweep" then
            f.Size = UDim2.fromOffset(70, H * 1.8); f.Rotation = 18; p.cr.CornerRadius = UDim.new(0, 0); p.x = -150; p.y = H / 2
            g.Enabled = true; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.84), NSK(1, 1)})
        elseif NEWINIT[kind] then
            NEWINIT[kind](p, f, g, idx)
        end
        f.Position = UDim2.fromOffset(p.x, p.y)
        f.Visible = true
    end

    local current = nil
    local function rebuild(def)
        for _, p in ipairs(pool) do p.kind = nil; p.f.Visible = false end
        if not def then return end
        local n = 0
        for _, kind in ipairs(def) do
            for k = 1, KIND[kind][1] do
                n += 1
                if pool[n] then init(pool[n], kind, k) end
            end
        end
    end

    local function recolor()
        local light = T.bg.R > 0.7
        for _, p in ipairs(pool) do
            local k = p.kind
            if k then
                local c = WHITE
                if k == "snow" then c = light and C3(140, 175, 215) or (p.ice and C3(190, 230, 255) or WHITE)
                elseif k == "stars" then c = light and Accent or (p.ice and Accent:Lerp(WHITE, 0.5) or WHITE)
                elseif k == "sparkle" then c = (T.name == "Royal Gold") and C3(255, 214, 90) or Accent:Lerp(WHITE, light and 0 or 0.4)
                elseif k == "bokeh" then c = p.ice and Accent:Lerp(WHITE, 0.5) or WHITE
                elseif k == "embers" then c = p.ice and C3(255, 140, 60) or Accent
                elseif k == "shapes" then c = SHAPE[p.idx % 3 + 1]
                elseif k == "rain" or k == "crt" then c = Accent
                elseif k == "neon" then c = p.ice and C3(0, 230, 255) or C3(255, 0, 200)
                elseif k == "comet" then c = WHITE
                elseif k == "lights" then c = LIGHTS[p.idx % 4 + 1]
                elseif k == "sweep" then c = light and Accent or WHITE
                elseif NEWCOL[k] then c = NEWCOL[k](p, light) end
                if k == "rain" then p.f.TextColor3 = c else p.f.BackgroundColor3 = c end
                if p.st.Enabled then p.st.Color = c end
            end
        end
    end

    style(back, function()
        local def = FX[T.name]
        local on = def ~= nil and S.snow and not S.low
        back.Visible = on; top.Visible = on
        local key = on and T.name or ""
        if key ~= current then current = key; rebuild(on and def or nil) end
        recolor()
    end)

    local ms = main:FindFirstChildOfClass("UIStroke")
    loop("themefx", RunService.Heartbeat, function(dt)
        D.fps = D.fps * 0.95 + (1 / math.max(dt, 1 / 240)) * 0.05
        if (S.pauseHidden and not main.Visible) or not back.Visible then return end
        if S.savePower and os.clock() - D.lastInput > 45 then return end -- idle
        D.acc = (D.acc or 0) + dt
        local step = S.lowCpu and 1 / 20 or ((S.autoRate and D.fps < 45) and 1 / 30 or 0)
        if D.acc < step then return end
        dt, D.acc = D.acc, 0
        local def = FX[T.name]
        if not def then return end
        local t = os.clock()
        if ms and S.anim then
            local a = 0.5 + 0.5 * math.sin(t * def.pulse * 2)
            ms.Color = T.stroke:Lerp(Accent, 0.2 + 0.8 * a)
            ms.Transparency = math.clamp((T.strokeT or 0.25) - 0.2 * a, 0, 1)
        end
        if def.spin and S.anim and mainGrad.Enabled and T.grad then mainGrad.Rotation = (T.grad[3] + t * def.spin) % 360 end
        for _, p in ipairs(pool) do
            local k, f = p.kind, p.f
            if k == "snow" then
                p.y += p.v * dt
                if p.y > H + 6 then p.y = -6; p.x = rng:NextNumber(0, W) end
                local fade = math.clamp((p.y - H * 0.72) / (H * 0.28), 0, 1)
                f.BackgroundTransparency = p.base + (1 - p.base) * fade
                f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.9 + p.ph) * p.sw, p.y)
            elseif k == "stars" or k == "sparkle" then
                f.BackgroundTransparency = 0.12 + 0.85 * (0.5 + 0.5 * math.sin(t * p.v + p.ph))
            elseif k == "bokeh" or k == "embers" or k == "shapes" then
                p.y += p.vy * dt
                if p.y < -p.sz then p.y = H + p.sz; p.x = rng:NextNumber(0, W) end
                if k == "embers" then f.BackgroundTransparency = 0.1 + 0.9 * (1 - math.clamp(p.y / H, 0, 1))
                else f.BackgroundTransparency = p.base end
                if k == "shapes" then p.rot += p.spin * dt; f.Rotation = p.rot end
                f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.5 + p.ph) * p.sw, p.y)
            elseif k == "rain" then
                p.y += p.v * dt
                if p.y > H + 14 then p.y = -14; p.x = math.floor(rng:NextNumber(0, W) / 14) * 14 + 7 end
                if rng:NextNumber() < dt * 3 then f.Text = rc() end
                f.TextTransparency = 0.1 + 0.8 * math.clamp(p.y / H, 0, 1)
                f.Position = UDim2.fromOffset(p.x, p.y)
            elseif k == "neon" then
                p.x += p.v * dt
                if (p.v > 0 and p.x > W + 140) or (p.v < 0 and p.x < -140) then
                    p.x = p.v > 0 and -140 or W + 140; p.y = rng:NextNumber(50, H - 10)
                end
                f.BackgroundTransparency = p.base + 0.15 * math.sin(t * 20 + p.ph)
                f.Position = UDim2.fromOffset(p.x, p.y)
            elseif k == "crt" then
                p.y += p.v * dt
                if p.y > H + 20 then p.y = -20 end
                f.Position = UDim2.fromOffset(p.x, p.y)
            elseif k == "comet" then
                if p.wait > 0 then
                    p.wait -= dt; f.BackgroundTransparency = 1
                else
                    local a = math.rad(25)
                    p.x += math.cos(a) * p.v * dt; p.y += math.sin(a) * p.v * dt
                    f.BackgroundTransparency = 0.05
                    f.Position = UDim2.fromOffset(p.x, p.y)
                    if p.x > W + 100 or p.y > H + 50 then
                        p.wait = rng:NextNumber(2, 6); p.x = rng:NextNumber(-100, W * 0.5); p.y = rng:NextNumber(-20, H * 0.4)
                    end
                end
            elseif k == "lights" then
                f.BackgroundTransparency = 0.05 + 0.75 * (0.5 + 0.5 * math.sin(t * p.v + p.ph))
            elseif k == "sweep" then
                p.x += 150 * dt
                if p.x > W + 420 then p.x = -150 end
                f.Position = UDim2.fromOffset(p.x, p.y)
            elseif NEWUPD[k] then
                NEWUPD[k](p, f, dt, t)
            end
        end
    end)
end

-- Tabs
local TABS = {} -- the window has a single page (the tab list lives in the sidebar)
local tabBtns, tabIconPaint, currentPage = {}, {}, "Hub"
local tabWas = {}
local function refreshTabs()
    local hl = (currentPage == "Hub" or currentPage == "Games" or currentPage == "GameDetail") and "Home" or currentPage
    for n, b in pairs(tabBtns) do
        local a = (n == hl)
        b.BackgroundColor3 = Accent
        if tabWas[n] == nil or tabWas[n] == a then b.BackgroundTransparency = a and 0 or 1
        else tw(b, {BackgroundTransparency = a and 0 or 1}, 0.2) end
        tabWas[n] = a
        b.TextColor3 = a and WHITE or T.sub
        b.Font = fontB()
        if tabIconPaint[n] then tabIconPaint[n]() end
    end
end
local PAGE_FROM = {slide = {18, 0}, rise = {0, 16}, drop = {0, -16}, swing = {-18, 0}, zoom = {0, 0}}
local function showPage(name)
    local prev = currentPage
    currentPage = name
    for n, p in pairs(pages) do
        if n == name then
            if prev ~= name or not p.Visible then
                local us = pageUS[n]
                local from = PAGE_FROM[T.trans or "slide"] or PAGE_FROM.slide
                p.Visible = true
                us.Scale = 1
                p.Position = UDim2.new(0.5, 0, 0.5, 0)
                if S.anim then
                    p.Position = UDim2.new(0.5, from[1], 0.5, from[2])
                    if T.trans == "zoom" then us.Scale = 0.94; tw(us, {Scale = 1}, 0.28, easeStyle()) end
                    tw(p, {Position = UDim2.new(0.5, 0, 0.5, 0)}, 0.26, easeStyle())
                end
            end
        else
            p.Visible = false
        end
    end
    refreshTabs()
end
for _, t in ipairs(TABS) do
    local b = New("TextButton", {Parent = tabHolder, Size = UDim2.fromOffset(102, 30), Text = t[1], TextSize = 13, BorderSizePixel = 0, AutoButtonColor = false})
    corner(b, "s")
    New("UIPadding", {Parent = b, PaddingLeft = UDim.new(0, 22)})
    local _, ipaint = drawIcon(b, t[2], 16, function() return (((currentPage == "Hub" or currentPage == "Games" or currentPage == "GameDetail") and "Home" or currentPage) == t[1]) and WHITE or T.sub end,
        {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -12, 0.5, 0)})
    tabIconPaint[t[1]] = ipaint
    b.MouseButton1Click:Connect(function() showPage(t[1]) end)
    tabBtns[t[1]] = b
end
style(header, refreshTabs)

-- ===== Detached category sidebar (lives outside the window and follows it)
D.amb.win = main
D.dock = New("Frame", {Name = "Dock", Parent = gui, BorderSizePixel = 0, Visible = false, Size = UDim2.fromOffset(D.DOCKW, 300)})
style(D.dock, function()
    D.dock.BackgroundColor3 = T.panel
    D.dock.BackgroundTransparency = math.min(1, (T.bgT * 0.5 + 0.1) * S.mult + (1 - S.opac) * 0.7)
end)
New("UICorner", {Parent = D.dock, CornerRadius = UDim.new(0, 22)})
D.glassEdge(D.dock, 22)
do
    -- soft violet frost along the dock rim
    local fs = New("UIStroke", {Parent = D.dock, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round})
    style(fs, function() fs.Color = Accent; fs.Transparency = D.isLight() and 0.85 or 0.82 end)
end
D.dockScale = New("UIScale", {Parent = D.dock, Scale = targetScale()})
D.slide = New("NumberValue", {Value = 0}) -- 0 = tucked behind the window, 1 = fully out
D.ANCHOR = {Left = Vector2.new(1, 0.5), Right = Vector2.new(0, 0.5), Top = Vector2.new(0.5, 1), Bottom = Vector2.new(0.5, 0)}
function D.dockTarget()
    local k = mainScale.Scale
    local side, p = S.dock, main.Position
    local out = D.GAP - (1 - D.slide.Value) * (D.GAP + 22)
    local dx, dy = 0, 0
    if side == "Left" then dx = -(DESIGN_W / 2 + out) * k
    elseif side == "Right" then dx = (DESIGN_W / 2 + out) * k
    elseif side == "Top" then dy = -(DESIGN_H / 2 + out) * k
    else dy = (DESIGN_H / 2 + out) * k end
    return D.ANCHOR[side], UDim2.new(p.X.Scale, p.X.Offset + dx, p.Y.Scale, p.Y.Offset + dy)
end
function D.placeDock()
    if D.dragging then return end
    local a, pos = D.dockTarget()
    D.dockScale.Scale = mainScale.Scale
    D.dock.AnchorPoint = a
    D.dock.Position = pos
    D.dock.Visible = main.Visible
end
mainScale:GetPropertyChangedSignal("Scale"):Connect(D.placeDock)
main:GetPropertyChangedSignal("Position"):Connect(D.placeDock)
main:GetPropertyChangedSignal("Visible"):Connect(D.placeDock)
D.slide.Changed:Connect(D.placeDock)

-- keep window + sidebar centred together until the user drags the window somewhere else
D.lastCentred = main.Position
function D.centre(animate)
    if main.Position ~= D.lastCentred then return end
    local k = targetScale()
    local half = (S.dock == "Left" or S.dock == "Right") and (D.DOCKW + D.GAP) / 2 * k or (D.DOCKH + D.GAP) / 2 * k
    local dx = S.dock == "Left" and half or (S.dock == "Right" and -half or 0)
    local dy = S.dock == "Top" and half or (S.dock == "Bottom" and -half or 0)
    local pos = UDim2.new(0.5, dx, 0.5, dy)
    D.lastCentred = pos
    if animate then tw(main, {Position = pos}, 0.3, Enum.EasingStyle.Quart) else main.Position = pos end
end

-- ===== Starry backdrop behind the menu
do
    local back = New("Frame", {Name = "Backdrop", Parent = gui, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = -1})
    back:SetAttribute("NoI18N", true)
    style(back, function()
        back.BackgroundColor3 = T.bg:Lerp(Accent, 0.16)
        back.BackgroundTransparency = 0.3
    end)
    local rng = Random.new()
    for i = 1, 70 do
        local size = i <= 5 and 16 or rng:NextInteger(1, 3)
        local star = New("TextLabel", {Parent = back, BorderSizePixel = 0, Text = i <= 5 and "+" or "", TextSize = 22, Font = Enum.Font.Gotham,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(rng:NextNumber(), rng:NextNumber()), Size = UDim2.fromOffset(size, size), ZIndex = -1})
        New("UICorner", {Parent = star, CornerRadius = UDim.new(1, 0)})
        style(star, function()
            local c = Accent:Lerp(WHITE, 0.6)
            star.BackgroundColor3 = c; star.TextColor3 = c
            star.BackgroundTransparency = i <= 5 and 1 or 0.25
        end)
        if i <= 24 then
            TweenService:Create(star, TweenInfo.new(rng:NextNumber(1, 3), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                i <= 5 and {TextTransparency = 0.75} or {BackgroundTransparency = 0.9}):Play()
        end
    end
    D.backdrop = back
end

-- ===== Blur behind the menu
function D.syncBlur(open)
    if S.blur and open then
        if not D.blurFx then D.blurFx = New("BlurEffect", {Name = "SILOBlur", Size = 0, Parent = Lighting}) end
        tw(D.blurFx, {Size = 18}, 0.3)
    elseif D.blurFx then
        tw(D.blurFx, {Size = 0}, 0.2)
    end
end
table.insert(unloadHooks, function() if D.blurFx then D.blurFx:Destroy() end end)

-- Open / close: the window springs in, then the dock slides out from behind it
local isOpen = false
local function setOpen(v)
    isOpen = v
    if D.syncFloat then D.syncFloat() end
    D.syncBlur(v)
    D.backdrop.Visible = v and S.backdrop
    if v then D.centre(false) end
    if v then
        main.Visible = true
        local ts = targetScale()
        mainScale.Scale = ts * 0.9
        D.slide.Value = 0
        tw(mainScale, {Scale = ts}, 0.34, Enum.EasingStyle.Back)
        task.delay(S.anim and 0.1 or 0, function() if isOpen then tw(D.slide, {Value = 1}, 0.36, Enum.EasingStyle.Back) end end)
    else
        tw(D.slide, {Value = 0}, 0.14)
        tw(mainScale, {Scale = targetScale() * 0.9}, 0.18)
        task.delay(S.anim and 0.2 * 56 / S.animSpeed or 0, function() if not isOpen then main.Visible = false end end)
    end
end

-- ===== Theme cross-fade: capture every colour, apply the new tokens, tween from old to new
D.FADE = {Frame = {"BackgroundColor3"}, ScrollingFrame = {"BackgroundColor3", "ScrollBarImageColor3"}, TextLabel = {"BackgroundColor3", "TextColor3"},
    TextButton = {"BackgroundColor3", "TextColor3"}, TextBox = {"BackgroundColor3", "TextColor3"}, ImageLabel = {"ImageColor3"}, UIStroke = {"Color"}}
function D.crossFade(apply)
    if not (S.anim and main.Visible) then apply() return end
    local snap = {}
    for _, o in ipairs(gui:GetDescendants()) do
        local props = D.FADE[o.ClassName]
        if props then
            for _, p in ipairs(props) do table.insert(snap, {o, p, o[p]}) end
        end
    end
    apply()
    for _, e in ipairs(snap) do
        local o, p, old = e[1], e[2], e[3]
        local new = o[p]
        if new ~= old then
            o[p] = old
            tw(o, {[p] = new}, 0.35, Enum.EasingStyle.Sine)
        end
    end
end

-- ===== Header controls: search, Moon / Sun switch, close
do
    local sw = New("TextButton", {Parent = winCtl, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.fromOffset(62, 30), LayoutOrder = 1})
    New("UICorner", {Parent = sw, CornerRadius = UDim.new(1, 0)})
    style(sw, function() sw.BackgroundColor3 = T.input end)
    local knob = New("Frame", {Parent = sw, Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(2, 2), BorderSizePixel = 0, ZIndex = 2})
    New("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    local function isLight() return (0.299 * T.bg.R + 0.587 * T.bg.G + 0.114 * T.bg.B) > 0.6 end
    local icons = {}
    for i, name in ipairs({"Moon", "Sun"}) do
        local ic = drawIcon(sw, name, 14, function() return ((i == 2) == isLight()) and T.bg or T.sub end,
            {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(i == 1 and 15 or 47, 15), ZIndex = 3})
        icons[i] = {ic = ic, sc = New("UIScale", {Parent = ic, Scale = 1})}
    end
    local last
    style(knob, function()
        local i = isLight() and 2 or 1
        knob.BackgroundColor3 = T.text
        for n, o in ipairs(icons) do o.ic.ImageColor3 = (n == i) and T.bg or T.sub end
        if last == i then return end
        local first = last == nil
        last = i
        local pos = UDim2.fromOffset(i == 1 and 2 or 34, 2)
        if first then knob.Position = pos return end
        knob.Size = UDim2.fromOffset(38, 22)
        tw(knob, {Position = pos, Size = UDim2.fromOffset(26, 26)}, 0.42, Enum.EasingStyle.Back)
        local o = icons[i]
        o.ic.Rotation = (i == 2) and -120 or 120
        o.sc.Scale = 0.4
        tw(o.ic, {Rotation = 0}, 0.5, Enum.EasingStyle.Back)
        tw(o.sc, {Scale = 1}, 0.5, Enum.EasingStyle.Back)
    end)
    sw.MouseButton1Click:Connect(function() if D.setThemeByName then D.setThemeByName(isLight() and "Full Dark" or "Light") end end)
    D.press(sw, 0.92)
end

iconButton(winCtl, "Close", UDim2.fromOffset(28, 28), function() setOpen(false) end, false, 13, {LayoutOrder = 2})

draggable(header, main)

-- Floating button (transparent, draggable)
local float = New("ImageButton", {Name = "SiloToggle", Parent = gui, Size = UDim2.fromOffset(45, 45), Position = UDim2.new(0, 16, 0.5, -22),
    Image = "", BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 20})
New("UICorner", {Parent = float, CornerRadius = UDim.new(0, 14)})
do
    local fs = New("UIStroke", {Parent = float, Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(float, function() float.BackgroundColor3 = T.panel; float.BackgroundTransparency = 0.12; fs.Color = Accent; fs.Transparency = 0.35 end)
    local fl = New("ImageLabel", {Parent = float, BackgroundTransparency = 1, BorderSizePixel = 0, ImageTransparency = 0, Active = false, ZIndex = 21,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(29, 29), ScaleType = Enum.ScaleType.Fit})
    applyLogo(fl)
end

S.floatOn = true
function D.syncFloat() float.Visible = S.floatOn ~= false and not isOpen end
D.syncFloat()

-- Floating button: drag it anywhere, tap it to open / close the window
do
    local drag, moved, start, orig = false, false, nil, nil
    connect(float.InputBegan, function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then
            drag, moved, start, orig = true, false, i.Position, float.Position
            local c
            c = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    drag = false
                    c:Disconnect()
                    if not moved then setOpen(not isOpen) end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(i)
        if drag and (i.UserInputType == MMOVE or i.UserInputType == TOUCH) then
            local d = i.Position - start
            if d.Magnitude > 6 then moved = true end
            if moved then
                float.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
            end
        end
    end)
end

connect(UIS.InputBegan, function(i, gp)
    if S.binding and i.UserInputType == Enum.UserInputType.Keyboard then
        local f = S.binding; S.binding = nil; f(i.KeyCode)
        return
    end
    if S.escClose and i.KeyCode == Enum.KeyCode.Escape and isOpen then setOpen(false) end
    if gp then return end
    if i.KeyCode == S.toggleKey then
        if S.menuHold then setOpen(true) else setOpen(not isOpen) end
    elseif i.KeyCode == S.panicKey then
        if S.panicConfirm then
            if tick() - (D.lastPanic or 0) < 2 then D.lastPanic = 0; UI.panic()
            else D.lastPanic = tick(); toast("Press the panic key again to confirm", "bad", 1.8) end
        else UI.panic() end
    end
end)
connect(UIS.InputEnded, function(i)
    if S.menuHold and i.KeyCode == S.toggleKey then setOpen(false) end
end)
UI.panic = function()
    for _, f in pairs(offs) do pcall(f) end
    setOpen(false)
    toast("Panic: all features off", "bad", 2)
end

------------------------------------------------------------------------
-- Character helpers
------------------------------------------------------------------------
local function hrp() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function cam() return Workspace.CurrentCamera end
local prevPos
local function markPos() local r = hrp() if r then prevPos = r.CFrame end end

local charHooks = {}
connect(LP.CharacterAdded, function(c)
    c:WaitForChild("HumanoidRootPart", 10)
    c:WaitForChild("Humanoid", 10)
    task.wait(0.3)
    for _, fn in ipairs(charHooks) do pcall(fn) end
end)

-- Shared: camera-relative movement vector (works for keyboard, gamepad and mobile thumbstick)
local function camMove()
    local h, c = hum(), cam()
    if not h or not c then return Vector3.zero end
    local md = h.MoveDirection
    if md.Magnitude < 0.01 then return Vector3.zero end
    local look = c.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.001 then return md end
    flat = flat.Unit
    local right = flat:Cross(Vector3.yAxis)
    return look * md:Dot(flat) + c.CFrame.RightVector * md:Dot(right)
end

local function clipboardSet(txt)
    local c = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if c and txt then return (pcall(c, txt)) end
    return false
end

-- HTTP helper (executor request -> HttpGet -> HttpService)
local function httpGet(url)
    local req = request or http_request or (syn and syn.request) or (http and http.request)
    if req then
        local ok, res = pcall(req, {Url = url, Method = "GET"})
        if ok and res and res.Body and (res.StatusCode == 200 or res.Success) then return res.Body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and body then return body end
    ok, body = pcall(function() return HttpService:GetAsync(url) end)
    if ok then return body end
    return nil
end

------------------------------------------------------------------------
-- 4. SILO HUB  (5 categories, 32 features)
------------------------------------------------------------------------
local hubPage = pages.Hub
local hubTabs, hubBtns, hubRepaint = {}, {}, {}
local hubCurrent, hubFirst, hubOnSelect = nil, nil, {}

-- the window body: tab pages, with the search field sliding in above them
local hubContent = New("Frame", {Parent = hubPage, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true})
local settingsFrame = New("Frame", {Name = "SettingsTab", Parent = hubContent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Visible = false})

-- sidebar categories; the pages inside each one become the tabs in the header
-- dock categories for Anime Pixel Legends: each APL tab goes into the category that matches what it is for
D.CATS = {
    {name = "Farming", icon = "Rocket", pages = {"Raid", "Story", "Bosses"}},
    {name = "Combat", icon = "Game", pages = {"Combat", "Loot"}},
    {name = "Utility", icon = "Tools", pages = {"General", "Config"}},
    {name = "Settings", icon = "Settings", pages = {"Settings"}, divider = true},
}
D.SUBS = {"Interface", "Config", "Profiles", "Overlay", "Keybinds"}
D.catOf, D.lastPage, D.catBtns = {}, {}, {}

D.tip = New("TextLabel", {Parent = D.dock, BorderSizePixel = 0, Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X,
    TextSize = 11, Visible = false, ZIndex = 30, Text = ""})
New("UICorner", {Parent = D.tip, CornerRadius = UDim.new(0, 8)})
New("UIPadding", {Parent = D.tip, PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})
stroke(D.tip)
style(D.tip, function() D.tip.BackgroundColor3 = T.card; D.tip.TextColor3 = T.sub; D.tip.Font = fontR() end)

D.rtip = New("TextLabel", {Parent = gui, BorderSizePixel = 0, Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, TextSize = 11,
    Visible = false, ZIndex = 90, Text = ""})
New("UICorner", {Parent = D.rtip, CornerRadius = UDim.new(0, 8)})
New("UIPadding", {Parent = D.rtip, PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})
stroke(D.rtip)
style(D.rtip, function() D.rtip.BackgroundColor3 = T.card; D.rtip.BackgroundTransparency = 0; D.rtip.TextColor3 = T.text; D.rtip.Font = fontR() end)
function D.rowTip(row, text)
    row.MouseEnter:Connect(function()
        if not S.tooltips then return end
        D.rtip.Text = text
        local p = row.AbsolutePosition - gui.AbsolutePosition
        D.rtip.Position = UDim2.fromOffset(p.X + 14, math.max(4, p.Y - 28))
        D.rtip.Visible = true
    end)
    row.MouseLeave:Connect(function() D.rtip.Visible = false end)
end

D.ind = New("Frame", {Parent = D.dock, BorderSizePixel = 0, ZIndex = 1})
New("UICorner", {Parent = D.ind, CornerRadius = UDim.new(0, 16)})
do
    local is = New("UIStroke", {Parent = D.ind, Thickness = 1})
    style(D.ind, function()
        D.ind.BackgroundColor3 = Accent; D.ind.BackgroundTransparency = 0.82
        is.Color = Accent; is.Transparency = 0.6
    end)
end

local function vertical() return S.dock == "Left" or S.dock == "Right" end
function D.layoutDock()
    local v = vertical()
    local along = 16
    for _, c in ipairs(D.CATS) do
        local e = D.catBtns[c.name]
        if e then
            if c.divider then
                e.rule.Position = v and UDim2.fromOffset(18, along + 5) or UDim2.fromOffset(along + 5, 16)
                e.rule.Size = v and UDim2.fromOffset(D.DOCKW - 36, 1) or UDim2.fromOffset(1, D.DOCKH - 32)
                along += 12
            end
            e.b.Position = v and UDim2.fromOffset(6, along) or UDim2.fromOffset(along, 6)
            e.b.Size = v and UDim2.fromOffset(D.DOCKW - 12, 46) or UDim2.fromOffset(112, D.DOCKH - 12)
            along += v and 50 or 116
        end
    end
    along += 4
    D.dock.Size = v and UDim2.fromOffset(D.DOCKW, along) or UDim2.fromOffset(along, D.DOCKH)
    if D.grip then
        D.grip.Position = v and UDim2.fromOffset(0, 0) or UDim2.fromOffset(0, 0)
        D.grip.Size = v and UDim2.new(1, 0, 0, 14) or UDim2.new(0, 14, 1, 0)
        D.gripDot.Size = v and UDim2.fromOffset(26, 3) or UDim2.fromOffset(3, 26)
        D.gripDot.Position = v and UDim2.new(0.5, 0, 0, 7) or UDim2.new(0, 7, 0.5, 0)
    end
    local cur = D.catBtns[D.curCat or ""]
    if cur then D.ind.Position, D.ind.Size = cur.b.Position, cur.b.Size end
end
function D.setDock(side)
    if not D.ANCHOR[side] then return end
    if side == S.dock then D.layoutDock(); D.centre(false); D.placeDock() return end
    D.tip.Visible = false
    tw(D.slide, {Value = 0}, 0.16) -- tuck in, re-orient, spring back out
    task.delay(S.anim and 0.17 * 56 / S.animSpeed or 0, function()
        S.dock = side
        D.layoutDock()
        tw(mainScale, {Scale = targetScale()}, 0.25)
        D.centre(true)
        tw(D.slide, {Value = 1}, 0.36, Enum.EasingStyle.Back)
        D.placeDock()
        if D.dockSync then D.dockSync() end
    end)
    if not S.anim then D.slide.Value = 1 end
end
function D.showTip(text, b)
    if not S.tooltips then return end
    D.tip.Text = text
    local x, y = b.Position.X.Offset, b.Position.Y.Offset
    local midX, midY = x + b.Size.X.Offset / 2, y + b.Size.Y.Offset / 2
    if S.dock == "Left" then D.tip.AnchorPoint = Vector2.new(1, 0.5); D.tip.Position = UDim2.fromOffset(-10, midY)
    elseif S.dock == "Right" then D.tip.AnchorPoint = Vector2.new(0, 0.5); D.tip.Position = UDim2.fromOffset(D.DOCKW + 10, midY)
    elseif S.dock == "Top" then D.tip.AnchorPoint = Vector2.new(0.5, 1); D.tip.Position = UDim2.fromOffset(midX, -8)
    else D.tip.AnchorPoint = Vector2.new(0.5, 0); D.tip.Position = UDim2.fromOffset(midX, D.DOCKH + 8) end
    D.tip.Visible = true
end

-- ===== drag the dock by its grip toward any window edge: violet drop zone + magnetic snap
do
    D.grip = New("TextButton", {Parent = D.dock, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 5})
    D.gripDot = New("Frame", {Parent = D.grip, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(30, 4)})
    New("UICorner", {Parent = D.gripDot, CornerRadius = UDim.new(1, 0)})
    style(D.gripDot, function() D.gripDot.BackgroundColor3 = T.sub; D.gripDot.BackgroundTransparency = 0.6 end)
    local zone = New("Frame", {Parent = gui, BorderSizePixel = 0, Visible = false, ZIndex = 8, Active = false})
    New("UICorner", {Parent = zone, CornerRadius = UDim.new(0, 22)})
    local zst = New("UIStroke", {Parent = zone, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(zone, function() zone.BackgroundColor3 = Accent; zone.BackgroundTransparency = 0.86; zst.Color = Accent; zst.Transparency = 0.15 end)
    local dragging, startIn, startCenter, nearest = false, nil, nil, "Left"
    local function slots()
        local k = mainScale.Scale
        local mp, ms = main.AbsolutePosition - gui.AbsolutePosition, main.AbsoluteSize
        local gap = D.GAP * k
        local vw, vh = D.DOCKW * k, DESIGN_H * k
        local hw, hh = DESIGN_W * k, D.DOCKH * k
        return {
            Left = {Vector2.new(mp.X - gap - vw, mp.Y), Vector2.new(vw, vh)},
            Right = {Vector2.new(mp.X + ms.X + gap, mp.Y), Vector2.new(vw, vh)},
            Top = {Vector2.new(mp.X, mp.Y - gap - hh), Vector2.new(hw, hh)},
            Bottom = {Vector2.new(mp.X, mp.Y + ms.Y + gap), Vector2.new(hw, hh)},
        }, mp, ms
    end
    D.grip.InputBegan:Connect(function(i)
        if i.UserInputType ~= MB1 and i.UserInputType ~= TOUCH then return end
        dragging = true; D.dragging = true; D.tip.Visible = false
        startIn = i.Position
        startCenter = (D.dock.AbsolutePosition - gui.AbsolutePosition) + D.dock.AbsoluteSize / 2
        D.dock.AnchorPoint = Vector2.new(0.5, 0.5)
        local c; c = i.Changed:Connect(function()
            if i.UserInputState ~= Enum.UserInputState.End then return end
            c:Disconnect()
            if not dragging then return end
            dragging = false
            zone.Visible = false
            D.snap(nearest)
        end)
    end)
    connect(UIS.InputChanged, function(i)
        if not dragging or (i.UserInputType ~= MMOVE and i.UserInputType ~= TOUCH) then return end
        local cursor = startCenter + Vector2.new(i.Position.X - startIn.X, i.Position.Y - startIn.Y)
        local sl, mp, ms = slots()
        local mc = mp + ms / 2
        local dx, dy = (cursor.X - mc.X) / ms.X, (cursor.Y - mc.Y) / ms.Y
        nearest = math.abs(dx) > math.abs(dy) and (dx < 0 and "Left" or "Right") or (dy < 0 and "Top" or "Bottom")
        local s = sl[nearest]
        local zc = s[1] + s[2] / 2
        -- magnetic pull: the closer to the zone, the more the dock is drawn into it
        local dist = (zc - cursor).Magnitude
        local pull = math.clamp(1 - dist / (180 * mainScale.Scale + 60), 0, 1)
        local pos = cursor:Lerp(zc, pull * 0.75)
        D.dock.Position = UDim2.fromOffset(pos.X, pos.Y)
        zone.Position = UDim2.fromOffset(s[1].X, s[1].Y)
        zone.Size = UDim2.fromOffset(s[2].X, s[2].Y)
        zone.Visible = true
    end)
    function D.snap(side)
        local changed = side ~= S.dock
        local function settle()
            local a, pos = D.dockTarget()
            D.dockScale.Scale = mainScale.Scale
            tw(D.dock, {AnchorPoint = a, Position = pos}, 0.32, Enum.EasingStyle.Back)
            task.delay(S.anim and 0.34 * 56 / math.max(10, S.animSpeed) or 0, function() D.dragging = false; D.placeDock() end)
        end
        if changed then
            S.dock = side
            D.layoutDock()
            tw(mainScale, {Scale = targetScale()}, 0.25)
            D.centre(true)
            if D.dockSync then D.dockSync() end
            if D.savePrefs then D.savePrefs() end
            task.delay(S.anim and 0.3 * 56 / math.max(10, S.animSpeed) or 0, settle)
        else
            settle()
        end
    end
    -- optional 3D hover tilt (off by default): the window leans slightly toward the cursor
    local tx, ty = 0, 0
    connect(game:GetService("RunService").RenderStepped, function(dt)
        if not (S.tilt and main.Visible) then
            if tx ~= 0 or ty ~= 0 then tx, ty = 0, 0; main.Rotation = 0; D.dock.Rotation = 0 end
            return
        end
        local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local m = UIS:GetMouseLocation()
        local nx, ny = (m.X - vp.X / 2) / (vp.X / 2), (m.Y - vp.Y / 2) / (vp.Y / 2)
        local goal = math.clamp(nx, -1, 1) * 1.4 + math.clamp(ny, -1, 1) * 0.4
        tx += (goal - tx) * math.min(1, dt * 8)
        main.Rotation = tx; D.dock.Rotation = tx
    end)
end

-- ===== header page tabs (segmented pill) =====
D.tabs = New("Frame", {Parent = header, BorderSizePixel = 0, Position = UDim2.fromOffset(130, 14), Size = UDim2.fromOffset(100, 38)})
style(D.tabs, function() D.tabs.BackgroundColor3 = T.input; D.tabs.BackgroundTransparency = 0.35 end)
New("UICorner", {Parent = D.tabs, CornerRadius = UDim.new(1, 0)})
stroke(D.tabs)
D.tabInd = New("Frame", {Parent = D.tabs, BorderSizePixel = 0, Size = UDim2.fromOffset(60, 30), Position = UDim2.fromOffset(4, 4)})
New("UICorner", {Parent = D.tabInd, CornerRadius = UDim.new(1, 0)})
do
    local ts_ = New("UIStroke", {Parent = D.tabInd, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(D.tabInd, function()
        D.tabInd.BackgroundColor3 = T.input:Lerp(Accent, 0.2); D.tabInd.BackgroundTransparency = 0.18
        ts_.Color = Accent; ts_.Transparency = 0.6
    end)
end
D.tabBtns = {}
function D.showTabs(names, current, pick)
    for _, b in ipairs(D.tabBtns) do b.b:Destroy() end
    D.tabBtns = {}
    local x = 4
    for _, n in ipairs(names) do
        local w = math.max(62, #n * 7 + 24)
        local b = New("TextButton", {Parent = D.tabs, BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = n, TextSize = 12,
            Position = UDim2.fromOffset(x, 4), Size = UDim2.fromOffset(w, 30), ZIndex = 2})
        b.Font = fontB()
        b.TextColor3 = n == current and WHITE or T.sub
        b.TextTransparency = n == current and 0 or 0.35
        b.MouseButton1Click:Connect(function() pick(n) end)
        D.press(b)
        table.insert(D.tabBtns, {b = b, name = n, x = x, w = w})
        x += w
    end
    D.tabs.Size = UDim2.fromOffset(x + 4, 38)
    D.markTab(current, false)
    if D.search then
        local left = 130 + x + 4 + 10
        local width = math.min(190, DESIGN_W - left - 118)
        D.search.Position = UDim2.fromOffset(DESIGN_W - 122 - width, 16)
        D.search.Size = UDim2.fromOffset(width, 34)
    end
end
function D.markTab(current, animate)
    for _, t in ipairs(D.tabBtns) do
        local on = t.name == current
        tw(t.b, {TextColor3 = on and (D.isLight() and T.text or WHITE) or T.sub, TextTransparency = on and 0 or 0.35}, 0.2)
        if on then
            local goal = {Position = UDim2.fromOffset(t.x, 4), Size = UDim2.fromOffset(t.w, 30)}
            if animate then D.glide(D.tabInd, goal.Position, goal.Size)
            else D.tabInd.Position, D.tabInd.Size = goal.Position, goal.Size end
        end
    end
end
style(D.tabs, function()
    for _, t in ipairs(D.tabBtns) do t.b.Font = fontB(); t.b.TextColor3 = t.name == D.curTab and T.text or T.sub end
end)

function D.syncNav(page)
    local cat = D.catOf[page]
    if not cat then return end
    local e = D.catBtns[cat]
    local newCat = cat ~= D.curCat
    D.curCat = cat
    D.lastPage[cat] = page
    D.glide(D.ind, e.b.Position, e.b.Size)
    for _, o in pairs(D.catBtns) do o.paint() end
    local settings = cat == "Settings"
    D.curTab = settings and D.subTab or page
    if newCat or #D.tabBtns == 0 then
        if settings then
            D.showTabs(D.SUBS, D.subTab, function(n) if D.page ~= "Settings" then D.go("Settings") end D.selectSub(n) end)
        else
            D.showTabs(e.pages, page, function(n) D.go(n) end)
        end
    else
        D.markTab(D.curTab, true)
    end
end

function D.buildNav()
    local used = {}
    for _, c in ipairs(D.CATS) do for _, p in ipairs(c.pages) do used[p] = true end end
    for name in pairs(hubTabs) do
        if not used[name] then table.insert(D.CATS[#D.CATS - 1].pages, name) end
    end
    for _, c in ipairs(D.CATS) do
        local pagesHere = {}
        for _, p in ipairs(c.pages) do
            if hubTabs[p] then table.insert(pagesHere, p); D.catOf[p] = c.name end
        end
        if #pagesHere > 0 then
            local e = {pages = pagesHere}
            e.b = New("TextButton", {Parent = D.dock, Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 2})
            New("UICorner", {Parent = e.b, CornerRadius = UDim.new(0, 16)})
            local ic, paintIcon = drawIcon(e.b, c.icon, 20, function() return D.curCat == c.name and T.text or T.sub end,
                {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), ZIndex = 3})
            local txt = New("TextLabel", {Parent = e.b, BackgroundTransparency = 1, Text = c.name, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
                Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -48, 1, 0), ZIndex = 3})
            local grow = New("UIScale", {Parent = ic, Scale = 1})
            e.paint = function()
                txt.Font = fontB()
                txt.TextColor3 = D.curCat == c.name and T.text or T.sub
                paintIcon()
            end
            style(e.b, e.paint)
            e.b.MouseButton1Click:Connect(function() D.go(D.lastPage[c.name] or pagesHere[1]) end)
            e.b.MouseEnter:Connect(function()
                tw(grow, {Scale = 1.18}, 0.2, Enum.EasingStyle.Back)
                if c.name ~= "Settings" then D.showTip(table.concat(pagesHere, "  /  "), e.b) end
            end)
            e.b.MouseLeave:Connect(function() tw(grow, {Scale = 1}, 0.15); D.tip.Visible = false end)
            D.press(e.b, 0.95)
            if c.divider then
                e.rule = New("Frame", {Parent = D.dock, BorderSizePixel = 0})
                style(e.rule, function() e.rule.BackgroundColor3 = T.stroke end)
            end
            D.catBtns[c.name] = e
        end
    end
    D.layoutDock()
end

local function newTabFrame()
    local sf = New("ScrollingFrame", {Parent = hubContent, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0),
        ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(139, 92, 246), ScrollBarImageTransparency = 0.45, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ScrollingDirection = Enum.ScrollingDirection.Y})
    list(sf, 8); pad(sf, 10)
    return sf
end

local featureToggles, featureCards, featureCount = {}, {}, 0
local updateActive
local searchBox = textbox(header, "", UDim2.fromOffset(150, 34), {Position = UDim2.fromOffset(500, 16), PlaceholderText = "Search settings", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
D.search = searchBox
stroke(searchBox)
New("UIPadding", {Parent = searchBox, PaddingLeft = UDim.new(0, 28)})
drawIcon(searchBox, "Search", 14, "sub", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -20, 0.5, 0)})
local searchTab = newTabFrame()
local searchEmpty = label(searchTab, "No features match your search", 12, "sub", false, {Size = UDim2.new(1, 0, 0, 20), Visible = false, LayoutOrder = 0})

local HUB_FROM = {slide = {18, 0}, rise = {0, 16}, drop = {0, -14}, swing = {-18, 0}, zoom = {0, 10}}
local function selectHub(name)
    if hubCurrent == name and hubTabs[name] and hubTabs[name].Visible and searchBox.Text == "" then return end
    local prev = hubCurrent
    hubCurrent = name -- set BEFORE clearing the search box, otherwise the old tab flashes for a frame
    if searchBox.Text ~= "" then searchBox.Text = "" end
    for n, t in pairs(hubTabs) do
        if n == name then
            t.Visible = true
            if prev ~= name then
                if t:IsA("ScrollingFrame") then t.CanvasPosition = Vector2.new(0, 0) end
                if S.anim then
                    local from = HUB_FROM[T.trans or "slide"] or HUB_FROM.slide
                    t.Position = UDim2.fromOffset(from[1], from[2])
                    tw(t, {Position = UDim2.fromOffset(0, 0)}, 0.28, easeStyle())
                else
                    t.Position = UDim2.fromOffset(0, 0)
                end
            end
        else
            t.Visible = false
        end
    end
    for n in pairs(hubBtns) do
        if hubRepaint[n] then hubRepaint[n]() end
    end
    D.page = name
    D.syncNav(name)
    if D.savePrefs then D.savePrefs() end
    if hubOnSelect[name] then pcall(hubOnSelect[name]) end
end

D.go = selectHub -- the navigation above is built before selectHub exists

local searchLit = {}
local function runSearch(q)
    q = string.lower(q or ""):match("^%s*(.-)%s*$")
    local hits = 0
    for l in pairs(searchLit) do pcall(function() l.TextColor3 = T.text end); searchLit[l] = nil end
    for _, fc in ipairs(featureCards) do
        local hit = q ~= "" and (string.find(string.lower(fc.title), q, 1, true) or string.find(string.lower(fc.desc), q, 1, true))
        if hit then
            hits += 1; fc.card.Parent = searchTab
            for _, d in ipairs(fc.card:GetDescendants()) do
                if d:IsA("TextLabel") and d.Text ~= "" and string.find(string.lower(d.Text), q, 1, true) then
                    searchLit[d] = true; tw(d, {TextColor3 = Accent}, 0.15)
                end
            end
        else fc.card.Parent = fc.parent end
    end
    searchTab.Visible = q ~= ""
    searchEmpty.Visible = q ~= "" and hits == 0
    for n, t in pairs(hubTabs) do t.Visible = (q == "") and (n == hubCurrent) end
end
searchBox:GetPropertyChangedSignal("Text"):Connect(function() runSearch(searchBox.Text) end)
local tabKeys = {}       -- feature keys per hub tab (for each tab's "All off" button)
local curTabKeys = nil

local function addHubButton(name, icon, tf)
    hubTabs[name] = tf
    if not hubFirst then hubFirst = name end
    table.insert(D.order, name)
    return New("TextLabel", {Visible = false, Text = ""}) -- page counter, not shown
end
D.order = {}

function D.twoColumns(tab, keep, registry)
    local items = {}
    for _, ch in ipairs(tab:GetChildren()) do
        if ch ~= keep and ch:IsA("GuiObject") then table.insert(items, ch) end
    end
    table.sort(items, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
    local row = New("Frame", {Parent = tab, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1})
    local cols, height = {}, {0, 0}
    for i = 1, 2 do
        cols[i] = New("Frame", {Parent = row, BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Position = UDim2.new((i - 1) * 0.5, (i - 1) * 5, 0, 0)})
        list(cols[i], 8)
    end
    for _, item in ipairs(items) do
        local c = height[1] <= height[2] and 1 or 2
        height[c] += 1 + #item:GetDescendants() / 25
        item.Parent = cols[c]
        for _, fc in ipairs(registry) do
            if fc.card == item then fc.parent = cols[c] end
        end
    end
end

local function addHubTab(name, icon, builder, blurb)
    local tf = newTabFrame()
    local cnt = addHubButton(name, icon, tf)

    -- tab header: title, blurb and a per-tab "All off" button
    local keys = {}
    tabKeys[name] = keys
    curTabKeys = keys
    local hdr = New("Frame", {Parent = tf, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 100000, Visible = false})
    local lf = New("Frame", {Parent = hdr, BackgroundTransparency = 1, Size = UDim2.new(1, -84, 1, 0), Visible = false})
    list(lf, 8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    label(lf, string.upper(name), 12, "text", true, {Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1})
    label(lf, blurb or "", 10, "sub", false, {Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2})

    local before = featureCount
    builder(tf)
    if name == "Fling" or name == "Animations" then D.twoColumns(tf, hdr, featureCards) end
    cnt.Text = tostring(featureCount - before)
    curTabKeys = nil
end

-- Feature card: header (icon, title, desc, right-side controls) + optional wrapping body.
-- A slim bar on the left and the card outline light up in the accent color while the feature is ON.
local function feature(parent, icon, title, desc)
    local c = frame(parent, "card", UDim2.new(1, 0, 0, 0), {AutomaticSize = Enum.AutomaticSize.Y})
    corner(c)
    local cs = New("UIStroke", {Parent = c, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    pad(c, 8); list(c, 6)
    featureCount += 1
    c.LayoutOrder = featureCount
    table.insert(featureCards, {card = c, parent = parent, title = title, desc = desc or ""})
    local head = New("Frame", {Parent = c, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 1})
    local ind = New("Frame", {Parent = head, BorderSizePixel = 0, Position = UDim2.fromOffset(-8, 3), Size = UDim2.fromOffset(3, 32)})
    New("UICorner", {Parent = ind, CornerRadius = UDim.new(1, 0)})
    local fon = false
    local function paintF(animate)
        local bc, bt = fon and Accent or T.off, fon and 0 or 0.55
        local sc, st = fon and Accent or T.stroke, fon and 0.2 or (T.strokeT or 0.25)
        if animate == true then
            tw(ind, {BackgroundColor3 = bc, BackgroundTransparency = bt}, 0.2)
            tw(cs, {Color = sc, Transparency = st}, 0.2)
        else
            ind.BackgroundColor3 = bc; ind.BackgroundTransparency = bt
            cs.Color = sc; cs.Transparency = st
        end
    end
    style(cs, paintF)
    drawIcon(head, icon, 20, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0)})
    label(head, title, 13, "text", true, {Position = UDim2.fromOffset(34, 3), Size = UDim2.new(0.52, -34, 0, 18)})
    D.desc(label(head, desc or "", 10, "sub", false, {Position = UDim2.fromOffset(34, 21), Size = UDim2.new(0.52, -34, 0, 14)}))
    local right = New("Frame", {Parent = head, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X})
    list(right, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
    local bodyF
    local obj = {Frame = c, Right = right, Title = title, Icon = icon}
    function obj.Body()
        if not bodyF then
            bodyF = New("Frame", {Parent = c, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2})
            list(bodyF, 6, Enum.FillDirection.Horizontal).Wraps = true
        end
        return bodyF
    end
    function obj.Paint(v)
        fon = v
        paintF(true)
    end
    return obj
end

-- Toggle that registers a shutdown callback
local function featToggle(f, key, onFn, offFn)
    local t
    t = toggle(f.Right, false, function(v)
        if v then onFn() else offFn() end
        if f.Paint then f.Paint(v) end
        if updateActive then updateActive() end
    end)
    offs[key] = function()
        pcall(offFn)
        t.Set(false, true)
        if f.Paint then f.Paint(false) end
        if updateActive then updateActive() end
    end
    -- Off(): switch the toggle back off from inside its own on-callback (e.g. "select a player first")
    t.Off = function()
        t.Set(false, true)
        if f.Paint then f.Paint(false) end
        if updateActive then updateActive() end
    end
    t.Title = f.Title; t.Icon = f.Icon
    featureToggles[key] = t
    if curTabKeys then table.insert(curTabKeys, key) end
    return t
end

-- Per-player hook helper (PlayerAdded / CharacterAdded / PlayerRemoving). Returns a stopper.
local function perPlayer(key, make, clear)
    local pc = {}
    local function hook(p)
        if p == LP then return end
        pc[p] = p.CharacterAdded:Connect(function() task.wait(0.2); pcall(make, p) end)
        if p.Character then pcall(make, p) end
    end
    for _, p in ipairs(Players:GetPlayers()) do hook(p) end
    loops[key .. "_add"] = Players.PlayerAdded:Connect(hook)
    loops[key .. "_rem"] = Players.PlayerRemoving:Connect(function(p)
        if pc[p] then pc[p]:Disconnect() pc[p] = nil end
        pcall(clear, p)
    end)
    return function()
        for _, c in pairs(pc) do c:Disconnect() end
        table.clear(pc)
        unloop(key .. "_add"); unloop(key .. "_rem")
        for _, p in ipairs(Players:GetPlayers()) do pcall(clear, p) end
    end
end

local function holdButton(parent, text, onChange)
    local b = button(parent, text, UDim2.fromOffset(90, 28))
    b.InputBegan:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then onChange(true) end end)
    b.InputEnded:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then onChange(false) end end)
    return b
end


------------------------------------------------------------------------
-- The game script runs hidden (embedded mode) and every one of its
-- categories becomes a tab in the sidebar: ESP, Aim, Combat, Move, Config, Extras.
-- Settings follows below them.
------------------------------------------------------------------------
do
    local mmv = Config.Games[1]
    local MMV_ICONS = {}
    local MMV_ORDER = {}
    local mmvKeyN = 0
    local st

    if not loadstring then
        toast("loadstring is not supported by your executor", "bad")
    else
        local fn, err = loadstring(mmv.Source)
        if not fn then
            toast("Game compile error: " .. toastErr(err), "bad")
        else
            ENV.SILO_EMBED = true
            ENV.SILO_GAME_API = nil
            ENV.SILO_NOTIFY = function(msg) toast(msg, nil, 2.5) end
            local ok, e = pcall(fn)
            ENV.SILO_EMBED = nil
            if not ok then
                toast("Game runtime error: " .. toastErr(e), "bad")
            else
                local api = ENV.SILO_GAME_API or ENV.ForgeMM2
                ENV.SILO_GAME_API = nil
                if api and type(api.Features) == "table" then
                    st = {features = api.Features, refreshers = {}}
                else
                    toast("Game did not expose its features", "bad")
                end
            end
        end
    end

    -- dropdown list that floats above the window, next to the button that opened it
    function D.popup(anchor, options, current, pick)
        if D.pop then D.pop:Destroy(); D.pop = nil end
        local k = mainScale.Scale
        local x = (anchor.AbsolutePosition.X - main.AbsolutePosition.X) / k
        local y = (anchor.AbsolutePosition.Y - main.AbsolutePosition.Y) / k
        local h = math.min(#options * 28 + 8, 200)
        local veil = New("TextButton", {Parent = main, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 40})
        D.pop = veil
        local box = New("ScrollingFrame", {Parent = veil, BorderSizePixel = 0, Position = UDim2.fromOffset(x, math.min(y + 32, DESIGN_H - h - 8)),
            Size = UDim2.fromOffset(130, 0), ScrollBarThickness = 2, CanvasSize = UDim2.fromOffset(0, #options * 28 + 8), ZIndex = 41})
        box.BackgroundColor3 = T.card
        New("UICorner", {Parent = box, CornerRadius = UDim.new(0, 10)})
        New("UIStroke", {Parent = box, Color = T.stroke, Thickness = 1})
        for i, o in ipairs(options) do
            local b = New("TextButton", {Parent = box, Text = tostring(o), TextSize = 12, Font = fontB(), AutoButtonColor = true, BorderSizePixel = 0,
                TextColor3 = o == current and Accent or T.text, BackgroundColor3 = T.input, BackgroundTransparency = o == current and 0 or 1,
                Position = UDim2.fromOffset(4, 4 + (i - 1) * 28), Size = UDim2.new(1, -8, 0, 26), ZIndex = 42})
            New("UICorner", {Parent = b, CornerRadius = UDim.new(0, 8)})
            b.MouseButton1Click:Connect(function() veil:Destroy(); D.pop = nil; pick(o) end)
        end
        veil.MouseButton1Click:Connect(function() veil:Destroy(); D.pop = nil end)
        tw(box, {Size = UDim2.fromOffset(130, h)}, 0.2, Enum.EasingStyle.Quart)
    end

    function D.hover(row)
        local s_ = row:FindFirstChildOfClass("UIStroke")
        local l_ = row:FindFirstChildWhichIsA("TextLabel")
        row.MouseEnter:Connect(function()
            if s_ then tw(s_, {Color = Color3.fromRGB(167, 139, 250), Transparency = 0.7}, 0.15) end
            if l_ then tw(l_, {TextColor3 = WHITE}, 0.15) end
        end)
        row.MouseLeave:Connect(function()
            if s_ then tw(s_, {Color = T.stroke, Transparency = T.strokeT or 0.25}, 0.25) end
            if l_ then tw(l_, {TextColor3 = T.text}, 0.25) end
        end)
    end

    local function featureRow(parent, f, order, st)
        if f.kind == "info" then
            local lines = math.max(1, math.ceil(#f.label / 44))
            local nc = card(parent, UDim2.new(1, 0, 0, lines * 15 + 14), {LayoutOrder = order})
            label(nc, f.label, 11, "sub", false, {Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -24, 1, -14),
                TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top})
            return nc
        end
        if f.kind == "grid" then
            local cols = f.cols or 3
            local holder = New("Frame", {Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order})
            New("UIGridLayout", {Parent = holder, CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder,
                CellSize = UDim2.new(1 / cols, -math.ceil(6 * (cols - 1) / cols), 0, 30)})
            local sel, selT
            for i, it in ipairs(f.items) do
                local gb = button(holder, it[1], nil, nil, false, {LayoutOrder = i, TextSize = 11, TextWrapped = true,
                    TextTruncate = Enum.TextTruncate.AtEnd})
                local baseT = gb.BackgroundTransparency
                gb.MouseButton1Click:Connect(function()
                    if f.toggleable then
                        if sel and sel ~= gb then
                            sel.BackgroundColor3 = T.input; sel.BackgroundTransparency = selT; sel.TextColor3 = T.text
                        end
                        sel, selT = gb, baseT
                        gb.BackgroundColor3 = Accent; gb.BackgroundTransparency = 0; gb.TextColor3 = WHITE
                    end
                    if it[2] then task.spawn(it[2]) end
                end)
            end
            return holder
        end
        if f.kind == "section" then
            return label(parent, string.upper(f.label), 10, "sub", true, {Size = UDim2.new(1, 0, 0, 20), LayoutOrder = order,
                TextYAlignment = Enum.TextYAlignment.Bottom})
        end
        local isSlider = f.kind == "slider"
        local row = card(parent, UDim2.new(1, 0, 0, 42), {LayoutOrder = order})
        local reserve = ({toggle = 60, button = 88, cycle = 148, input = 148, slider = 196})[f.kind] or 24
        label(row, f.label, 12, "text", true, {Position = UDim2.fromOffset(14, 0),
            Size = UDim2.new(1, -(reserve + 14), 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
        D.hover(row)
        if #f.label > 24 then D.rowTip(row, f.label) end
        local right = {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0)}

        if f.kind == "toggle" then
            local tg = toggle(row, f.get() and true or false, function(v) f.set(v) end)
            tg.Frame.AnchorPoint = right.AnchorPoint
            tg.Frame.Position = right.Position
            if f.bind then f.bind(function(v) tg.Set(v and true or false, true) end) end
            table.insert(st.refreshers, function() tg.Set(f.get() and true or false, true) end)
            -- "All off" / Panic / unload switch the game toggles off too
            mmvKeyN += 1
            local key = "mmv_" .. mmvKeyN
            offs[key] = function()
                if f.get() then pcall(f.set, false) end
                tg.Set(false, true)
            end
            if curTabKeys then table.insert(curTabKeys, key) end

        elseif f.kind == "button" then
            button(row, "Run", UDim2.fromOffset(64, 26), function()
                f.set()
                for _, r in ipairs(st.refreshers) do pcall(r) end
            end, true, right)

        elseif f.kind == "cycle" then
            local drop = button(row, tostring(f.get()), UDim2.fromOffset(130, 28), nil, false, right)
            drop.TextTruncate = Enum.TextTruncate.AtEnd
            stroke(drop)
            drawIcon(drop, "Down", 12, "sub", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0)})
            drop.MouseButton1Click:Connect(function()
                D.popup(drop, f.opts.options, f.get(), function(v)
                    f.set(v)
                    for _, r in ipairs(st.refreshers) do pcall(r) end
                end)
            end)
            table.insert(st.refreshers, function() drop.Text = tostring(f.get()) end)

        elseif f.kind == "input" then
            local box = textbox(row, tostring(f.get() or ""), UDim2.fromOffset(130, 28), right)
            stroke(box)
            box.TextTruncate = Enum.TextTruncate.AtEnd
            if f.placeholder then box.PlaceholderText = f.placeholder; box.TextSize = 11 end
            box.FocusLost:Connect(function(enter) if enter or (f.opts and f.opts.commitOnBlur) then f.set(box.Text) end end)
            table.insert(st.refreshers, function() box.Text = tostring(f.get() or "") end)

        elseif isSlider then
            local fmt = (f.opts.step or 1) < 1 and "%.2f" or "%d"
            local valueLbl = D.monoLabel(row, "", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(50, 20)})
            local sl = slider(row, f.opts.min, f.opts.max, f.get(), function(v)
                f.set(v)
                valueLbl.Text = string.format(fmt, f.get())
            end, UDim2.fromOffset(112, 3), UDim2.new(1, -188, 0.5, -1))
            valueLbl.Text = string.format(fmt, f.get())
            table.insert(st.refreshers, function() sl.Set(f.get()); valueLbl.Text = string.format(fmt, f.get()) end)
        end
        return row
    end

    if st then
        local hidden = {}
        for _, n in ipairs(mmv.HideCategories or {}) do hidden[n] = true end
        local byName, seen, visuals = {}, {}, {}
        for _, f in ipairs(st.features) do
            if not hidden[f.page] then
                local g = byName[f.page]
                if not g then g = {name = f.page, items = {}}; byName[f.page] = g; table.insert(seen, g) end
                table.insert(g.items, f)
            elseif f.page == "Visuals" then
                table.insert(visuals, f)
            end
        end
        -- "Shaders" is a mixed tab: the shader / skybox / fog controls plus MMV's look presets and effects
        if byName.Shaders and #visuals > 0 then
            table.insert(byName.Shaders.items, {page = "Shaders", kind = "section", label = "Look presets & effects"})
            for _, f in ipairs(visuals) do table.insert(byName.Shaders.items, f) end
        end
        -- tab order: ESP, Aim, Combat, Move, Config, anything else, Extras last
        local ordered, used = {}, {}
        for _, n in ipairs(MMV_ORDER) do
            if byName[n] then table.insert(ordered, byName[n]); used[n] = true end
        end
        for _, g in ipairs(seen) do
            if not used[g.name] and g.name ~= "Extras" then table.insert(ordered, g); used[g.name] = true end
        end
        if byName.Extras then table.insert(ordered, byName.Extras) end

        for _, g in ipairs(ordered) do
            addHubTab(g.name, MMV_ICONS[g.name] or "Game", function(tab)
                -- two columns: whole sections go to the shorter column; a lone long section is split
                local row = New("Frame", {Parent = tab, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1})
                local cols, height = {}, {0, 0}
                for i = 1, 2 do
                    cols[i] = New("Frame", {Parent = row, BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                        Position = UDim2.new((i - 1) * 0.5, (i - 1) * 5, 0, 0)})
                    list(cols[i], 8)
                end
                local function weight(f)
                    if f.kind == "section" then return 28 elseif f.kind == "grid" then return math.ceil(#f.items / (f.cols or 3)) * 36 end
                    return 50
                end
                local blocks, total = {}, 0
                for fi, f in ipairs(g.items) do
                    if f.kind == "section" or #blocks == 0 then table.insert(blocks, {h = 0}) end
                    local blk = blocks[#blocks]
                    table.insert(blk, {f, fi}); blk.h += weight(f); total += weight(f)
                end
                -- Runner / Catcher: every section is spread over both columns (its header stays with its first item)
                local forceTwo = g.name == "Runner" or g.name == "Catcher"
                for _, blk in ipairs(blocks) do
                    local c = height[1] <= height[2] and 1 or 2
                    local split = blk.h > total * 0.6 and #blk > 3
                    for ei, e in ipairs(blk) do
                        local f, fi = e[1], e[2]
                        if forceTwo then
                            if ei > 1 then c = height[1] <= height[2] and 1 or 2 end
                        elseif split and c == 1 and height[1] >= total / 2 then c = 2 end
                        local card_ = featureRow(cols[c], f, fi, st)
                        height[c] += weight(f)
                        if card_ and f.kind ~= "info" and f.kind ~= "grid" and f.kind ~= "section" then
                            featureCount += 1
                            table.insert(featureCards, {card = card_, parent = cols[c], title = f.label, desc = g.name})
                        end
                    end
                end
            end, g.name)
            hubOnSelect[g.name] = function()
                for _, r in ipairs(st.refreshers) do pcall(r) end
            end
        end
    end
end


------------------------------------------------------------------------
-- Settings tab (page is built further down into settingsFrame) + first tab
------------------------------------------------------------------------
addHubButton("Settings", "Settings", settingsFrame)
selectHub(hubFirst)


------------------------------------------------------------------------
-- 7. SETTINGS
------------------------------------------------------------------------
local fpsLabel
local loadConfigFn
local function buildSettings()
    local SUBS = {"Interface", "Config", "Profiles", "Overlay", "Keybinds"}
    local subs = {}
    for _, name in ipairs(SUBS) do
        local sc = New("ScrollingFrame", {Name = name, Parent = settingsFrame, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
            ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(139, 92, 246), ScrollBarImageTransparency = 0.45, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = name == "Interface"})
        local page = {frame = sc}
        for i = 1, 2 do
            local col = New("Frame", {Parent = sc, BackgroundTransparency = 1, Size = UDim2.new(0.5, -15, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                Position = UDim2.new((i - 1) * 0.5, i == 1 and 10 or 5, 0, 10)})
            list(col, 8)
            page[i] = col
        end
        subs[name] = page
    end

    local function selectSub(name)
        D.subTab = name
        for _, n in ipairs(D.SUBS) do
            local on = n == name
            subs[n].frame.Visible = on
            if on and S.anim then
                subs[n].frame.Position = UDim2.fromOffset(0, 12)
                tw(subs[n].frame, {Position = UDim2.fromOffset(0, 0)}, 0.26, Enum.EasingStyle.Quart)
            end
        end
        if D.curCat == "Settings" then D.curTab = name; D.markTab(name, true) end
        if D.savePrefs then D.savePrefs() end
    end
    D.selectSub = selectSub

    local PLACE = {["Quick Actions"] = {"Config", 1}, ["Configuration"] = {"Config", 1}, ["About SILO"] = {"Config", 2},
        ["GUI Color Changer"] = {"Profiles", 1}, ["Font"] = {"Profiles", 2}, ["Theme"] = {"Profiles", 2},
        ["Overlay"] = {"Overlay", 1}, ["Screen Ambience"] = {"Overlay", 1}, ["Window"] = {"Overlay", 2}, ["Performance"] = {"Overlay", 2}, ["Keybinds"] = {"Keybinds", 1}, ["Key Behaviour"] = {"Keybinds", 2}}

    local function section(icon, title, desc)
        local where = PLACE[title] or {"Config", 2}
        local column = subs[where[1]][where[2]]
        D.sectionN = (D.sectionN or 0) + 1
        local c = card(column, UDim2.new(1, 0, 0, 0), {AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = D.sectionN})
        pad(c, 10); list(c, 8)
        local hd = New("Frame", {Parent = c, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = 0})
        drawIcon(hd, icon, 18, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0)})
        label(hd, title, 14, "text", true, {Position = UDim2.fromOffset(26, 0), Size = UDim2.new(0.6, -26, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
        if desc and #title + #desc < 28 then label(hd, desc, 10, "sub", false, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center}) end
        return c
    end
    D.boxed = {}
    function D.box(r)
        paintBG(r, "card"); corner(r, "s"); stroke(r)
        New("UIPadding", {Parent = r, PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 12)})
    end
    local function row(parent, text, order, subText)
        local boxed = D.boxed[parent]
        local r = New("Frame", {Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, boxed and 42 or (subText and 36 or 28)), LayoutOrder = order})
        if boxed then D.box(r) end
        label(r, text, 12, "text", boxed and true or false, {Size = UDim2.new(1, -96, 0, boxed and 42 or (subText and 18 or 28)), TextYAlignment = subText and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center})
        if subText then D.desc(label(r, subText, 10, "sub", false, {Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, -96, 0, 14)})) end
        local rt = New("Frame", {Name = "Right", Parent = r, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X})
        list(rt, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
        return rt
    end
    local function sliderRow(parent, text, min, max, val, order, fmt, cb)
        local boxed = D.boxed[parent]
        local r = New("Frame", {Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, boxed and 42 or 36), LayoutOrder = order})
        if boxed then D.box(r) end
        label(r, text, 12, "text", boxed and true or false, {Size = UDim2.new(0.44, 0, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
        local vl = D.monoLabel(r, fmt(val), {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(54, 20)})
        local sl = slider(r, min, max, val, function(v) vl.Text = fmt(v); cb(v) end, UDim2.new(0.56, -66, 0, 3), UDim2.new(0.44, 4, 0.5, -1))
        return sl, vl
    end

    -- the HSV sliders can fire dozens of times per second; re-style at most ~16x/s
    local applyQueued = false
    local function requestApply()
        if applyQueued then return end
        applyQueued = true
        task.delay(0.06, function() applyQueued = false; applyAll() end)
    end
    local syncHSV
    local function setAccent(c) Accent = c; if syncHSV then syncHSV() end; applyAll() end
    local saveConfig -- forward
    local LANGS, LANG_BY, I18N = nil, {}, nil

    ------------------------------------------------ Language engine (online auto-translate)
    LANGS = {
        {"en", "English", "English"}, {"af", "Afrikaans", "Afrikaans"}, {"sq", "Shqip", "Albanian"}, {"am", "አማርኛ", "Amharic"},
        {"ar", "العربية", "Arabic"}, {"hy", "Հայերեն", "Armenian"}, {"az", "Azərbaycan", "Azerbaijani"}, {"eu", "Euskara", "Basque"},
        {"be", "Беларуская", "Belarusian"}, {"bn", "বাংলা", "Bengali"}, {"bs", "Bosanski", "Bosnian"}, {"bg", "Български", "Bulgarian"},
        {"ca", "Català", "Catalan"}, {"ceb", "Cebuano", "Cebuano"}, {"zh-CN", "简体中文", "Chinese (Simplified)"},
        {"zh-TW", "繁體中文", "Chinese (Traditional)"}, {"co", "Corsu", "Corsican"}, {"hr", "Hrvatski", "Croatian"},
        {"cs", "Čeština", "Czech"}, {"da", "Dansk", "Danish"}, {"nl", "Nederlands", "Dutch"}, {"eo", "Esperanto", "Esperanto"},
        {"et", "Eesti", "Estonian"}, {"tl", "Filipino", "Filipino"}, {"fi", "Suomi", "Finnish"}, {"fr", "Français", "French"},
        {"fy", "Frysk", "Frisian"}, {"gl", "Galego", "Galician"}, {"ka", "ქართული", "Georgian"}, {"de", "Deutsch", "German"},
        {"el", "Ελληνικά", "Greek"}, {"gu", "ગુજરાતી", "Gujarati"}, {"ht", "Kreyòl ayisyen", "Haitian Creole"}, {"ha", "Hausa", "Hausa"},
        {"haw", "ʻŌlelo Hawaiʻi", "Hawaiian"}, {"iw", "עברית", "Hebrew"}, {"hi", "हिन्दी", "Hindi"}, {"hmn", "Hmoob", "Hmong"},
        {"hu", "Magyar", "Hungarian"}, {"is", "Íslenska", "Icelandic"}, {"ig", "Igbo", "Igbo"}, {"id", "Bahasa Indonesia", "Indonesian"},
        {"ga", "Gaeilge", "Irish"}, {"it", "Italiano", "Italian"}, {"ja", "日本語", "Japanese"}, {"jw", "Basa Jawa", "Javanese"},
        {"kn", "ಕನ್ನಡ", "Kannada"}, {"kk", "Қазақ тілі", "Kazakh"}, {"km", "ខ្មែរ", "Khmer"}, {"rw", "Kinyarwanda", "Kinyarwanda"},
        {"ko", "한국어", "Korean"}, {"ku", "Kurdî", "Kurdish"}, {"ky", "Кыргызча", "Kyrgyz"}, {"lo", "ລາວ", "Lao"},
        {"la", "Latina", "Latin"}, {"lv", "Latviešu", "Latvian"}, {"lt", "Lietuvių", "Lithuanian"}, {"lb", "Lëtzebuergesch", "Luxembourgish"},
        {"mk", "Македонски", "Macedonian"}, {"mg", "Malagasy", "Malagasy"}, {"ms", "Bahasa Melayu", "Malay"}, {"ml", "മലയാളം", "Malayalam"},
        {"mt", "Malti", "Maltese"}, {"mi", "Māori", "Maori"}, {"mr", "मराठी", "Marathi"}, {"mn", "Монгол", "Mongolian"},
        {"my", "မြန်မာ", "Myanmar (Burmese)"}, {"ne", "नेपाली", "Nepali"}, {"no", "Norsk", "Norwegian"}, {"ny", "Chichewa", "Chichewa"},
        {"or", "ଓଡ଼ିଆ", "Odia"}, {"ps", "پښتو", "Pashto"}, {"fa", "فارسی", "Persian"}, {"pl", "Polski", "Polish"},
        {"pt", "Português", "Portuguese"}, {"pa", "ਪੰਜਾਬੀ", "Punjabi"}, {"ro", "Română", "Romanian"}, {"ru", "Русский", "Russian"},
        {"sm", "Gagana Samoa", "Samoan"}, {"gd", "Gàidhlig", "Scots Gaelic"}, {"sr", "Српски", "Serbian"}, {"st", "Sesotho", "Sesotho"},
        {"sn", "Shona", "Shona"}, {"sd", "سنڌي", "Sindhi"}, {"si", "සිංහල", "Sinhala"}, {"sk", "Slovenčina", "Slovak"},
        {"sl", "Slovenščina", "Slovenian"}, {"so", "Soomaali", "Somali"}, {"es", "Español", "Spanish"}, {"su", "Basa Sunda", "Sundanese"},
        {"sw", "Kiswahili", "Swahili"}, {"sv", "Svenska", "Swedish"}, {"tg", "Тоҷикӣ", "Tajik"}, {"ta", "தமிழ்", "Tamil"},
        {"tt", "Татарча", "Tatar"}, {"te", "తెలుగు", "Telugu"}, {"th", "ไทย", "Thai"}, {"tr", "Türkçe", "Turkish"},
        {"tk", "Türkmen", "Turkmen"}, {"uk", "Українська", "Ukrainian"}, {"ur", "اردو", "Urdu"}, {"ug", "ئۇيغۇرچە", "Uyghur"},
        {"uz", "Oʻzbek", "Uzbek"}, {"vi", "Tiếng Việt", "Vietnamese"}, {"cy", "Cymraeg", "Welsh"}, {"xh", "isiXhosa", "Xhosa"},
        {"yi", "ייִדיש", "Yiddish"}, {"yo", "Yorùbá", "Yoruba"}, {"zu", "isiZulu", "Zulu"},
    }
    for _, l in ipairs(LANGS) do LANG_BY[l[1]] = l end
    I18N = {code = "en", cache = {}, tracked = setmetatable({}, {__mode = "k"}), queue = {}, queued = {}, running = false,
        hooked = false, dead = false, fails = 0, announce = false, dirty = false}
    table.insert(unloadHooks, function() I18N.dead = true end)

    do
        local refresh, enqueue, worker

        local function isProtected(s)
            local low = s:lower()
            for _, p in ipairs(Players:GetPlayers()) do
                local n, d = p.Name:lower(), p.DisplayName:lower()
                if low == n or low == d or (#n >= 4 and low:find(n, 1, true)) or (#d >= 4 and low:find(d, 1, true)) then return true end
            end
            return false
        end
        local function excluded(inst)
            local cur = inst
            while cur and cur ~= gui do
                if cur:GetAttribute("NoI18N") then return true end
                cur = cur.Parent
            end
            return false
        end
        local function shouldTranslate(s)
            if type(s) ~= "string" or #s < 2 or #s > 180 then return false end
            if s:find("%d") or s:find("@") or s:find("\n") then return false end
            if not s:find("%a%a") then return false end
            if s:find("^%u%l+%u") then return false end
            if s:upper() == "SILO" then return false end
            return not isProtected(s)
        end

        local function cacheFile(code) return "SILO_lang_" .. code .. ".json" end
        local function loadCache(code)
            if I18N.cache[code] then return end
            local c = {}
            if isfile and readfile and isfile(cacheFile(code)) then
                pcall(function()
                    local d = HttpService:JSONDecode(readfile(cacheFile(code)))
                    if type(d) == "table" then c = d end
                end)
            end
            I18N.cache[code] = c
        end
        local function saveCache(code)
            if not (writefile and I18N.dirty and I18N.cache[code]) then return end
            I18N.dirty = false
            pcall(function() writefile(cacheFile(code), HttpService:JSONEncode(I18N.cache[code])) end)
        end
        I18N.cacheFile = cacheFile

        local lastErr = ""
        local function urlenc(s)
            return (s:gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", c:byte()) end))
        end
        local function httpRaw(url)
            local req = request or http_request or (syn and syn.request) or (http and http.request)
            if req then
                local ok, res = pcall(req, {Url = url, Method = "GET", Headers = {["User-Agent"] = "Mozilla/5.0"}})
                if ok and res then
                    if res.Body and res.Body ~= "" and (res.StatusCode == 200 or res.Success) then return res.Body end
                    lastErr = "HTTP " .. tostring(res.StatusCode)
                else
                    lastErr = ok and "no response" or tostring(res):sub(1, 50)
                end
            end
            local ok, body = pcall(function() return game:HttpGet(url) end)
            if ok and type(body) == "string" and body ~= "" then return body end
            if not req then lastErr = "no HTTP function in this executor" end
            return nil
        end
        local function gtx(code, text)
            local body = httpRaw("https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=" .. urlenc(code) .. "&dt=t&q=" .. urlenc(text))
            if not body then return nil end
            local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
            if not ok or type(data) ~= "table" or type(data[1]) ~= "table" then lastErr = "bad reply"; return nil end
            local parts = {}
            for _, seg in ipairs(data[1]) do
                if type(seg) == "table" and type(seg[1]) == "string" then table.insert(parts, seg[1]) end
            end
            if #parts == 0 then return nil end
            return table.concat(parts)
        end
        local MM_CODE = {iw = "he", jw = "jv", ["zh-CN"] = "zh-CN", ["zh-TW"] = "zh-TW"}
        local function mymemory(code, text)
            if #text > 450 then return nil end
            local body = httpRaw("https://api.mymemory.translated.net/get?langpair=en%7C" .. urlenc(MM_CODE[code] or code) .. "&q=" .. urlenc(text))
            if not body then return nil end
            local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
            local tr = ok and type(data) == "table" and type(data.responseData) == "table" and data.responseData.translatedText
            if type(tr) ~= "string" or tr == "" or tr:find("MYMEMORY WARNING", 1, true) then return nil end
            return tr
        end
        local function translateOne(code, text)
            local r = gtx(code, text)
            if r and r ~= "" then return r end
            return mymemory(code, text)
        end
        local function translateBatch(code, batch)
            local cores, edges = {}, {}
            for i, s in ipairs(batch) do
                local l, c, t = s:match("^(%s*)(.-)(%s*)$")
                cores[i] = c; edges[i] = {l, t}
            end
            I18N.cache[code] = I18N.cache[code] or {}
            local cache, got = I18N.cache[code], 0
            local out = gtx(code, table.concat(cores, "\n"))
            local lines
            if out then
                lines = {}
                for ln in (out .. "\n"):gmatch("(.-)\n") do table.insert(lines, (ln:gsub("\r", ""))) end
                while #lines > #cores and lines[#lines] == "" do table.remove(lines) end
                -- every line identical to the English source = the service ignored us; retry one by one
                local same = (#lines == #cores)
                if same and #cores >= 3 then
                    same = false
                    for i = 1, #cores do if lines[i] ~= cores[i] then same = true break end end
                end
                if not same then lines = nil end
            end
            if lines and #lines == #cores then
                for i, s in ipairs(batch) do
                    if lines[i] ~= "" then cache[s] = edges[i][1] .. lines[i] .. edges[i][2]; got += 1 end
                end
            else
                for i, s in ipairs(batch) do
                    if I18N.code ~= code or I18N.dead then break end
                    local one = translateOne(code, cores[i])
                    if one and one ~= "" then cache[s] = edges[i][1] .. one .. edges[i][2]; got += 1 end
                    task.wait(0.08)
                end
            end
            return got
        end

        local function setProp(inst, rec, p, v)
            rec.shown[p] = v
            if inst[p] ~= v then inst[p] = v end
        end
        refresh = function(inst, p)
            local rec = I18N.tracked[inst]
            if not rec then return end
            local src = rec.src[p]
            if I18N.code == "en" or excluded(inst) or not shouldTranslate(src) then
                setProp(inst, rec, p, src)
                return
            end
            local tr = I18N.cache[I18N.code] and I18N.cache[I18N.code][src]
            if tr then
                setProp(inst, rec, p, tr)
            else
                setProp(inst, rec, p, src)
                enqueue(src)
            end
        end
        local function applyBatch(batch)
            local set = {}
            for _, s in ipairs(batch) do set[s] = true end
            for inst, rec in pairs(I18N.tracked) do
                if inst.Parent then
                    for p, src in pairs(rec.src) do
                        if set[src] then refresh(inst, p) end
                    end
                end
            end
        end
        enqueue = function(src)
            if I18N.queued[src] then return end
            I18N.queued[src] = true
            table.insert(I18N.queue, src)
            worker()
        end
        worker = function()
            if I18N.running then return end
            I18N.running = true
            task.spawn(function()
                task.wait(0.1)
                local code = I18N.code
                local okRun, err = pcall(function()
                    while #I18N.queue > 0 and I18N.code == code and not I18N.dead do
                        local batch, chars = {}, 0
                        while #I18N.queue > 0 and #batch < 20 and chars < 700 do
                            local s = table.remove(I18N.queue, 1)
                            I18N.queued[s] = nil
                            if not (I18N.cache[code] and I18N.cache[code][s]) then table.insert(batch, s); chars += #s end
                        end
                        if #batch > 0 then
                            local got = translateBatch(code, batch)
                            if got > 0 then
                                I18N.dirty = true; I18N.fails = 0
                                applyBatch(batch)
                            elseif I18N.code == code and not I18N.dead then
                                I18N.fails += 1
                                if I18N.fails >= 3 then
                                    table.clear(I18N.queue); table.clear(I18N.queued)
                                    I18N.announce = false
                                    toast("Translation failed (" .. tostring(lastErr) .. ") - check HTTP access, then tap the language again", "bad", 5)
                                end
                            end
                            task.wait(0.1)
                        end
                    end
                end)
                I18N.running = false
                if not okRun then
                    table.clear(I18N.queue); table.clear(I18N.queued)
                    I18N.announce = false
                    toast("Translation error: " .. tostring(err):sub(1, 60), "bad", 4)
                end
                saveCache(code)
                if I18N.code ~= code and #I18N.queue > 0 and not I18N.dead then worker() end
                if I18N.announce and I18N.code == code and #I18N.queue == 0 and I18N.fails == 0 then
                    I18N.announce = false
                    toast("Language ready: " .. LANG_BY[code][3], "good", 2)
                end
            end)
        end

        local function track(inst)
            if I18N.dead or I18N.tracked[inst] then return end
            local props
            if inst:IsA("TextLabel") or inst:IsA("TextButton") then props = {"Text"}
            elseif inst:IsA("TextBox") then props = {"PlaceholderText"}
            else return end
            local rec = {src = {}, shown = {}}
            I18N.tracked[inst] = rec
            for _, p in ipairs(props) do
                rec.src[p] = inst[p]
                inst:GetPropertyChangedSignal(p):Connect(function()
                    if inst[p] == rec.shown[p] then return end
                    rec.src[p] = inst[p]
                    refresh(inst, p)
                end)
                refresh(inst, p)
            end
        end
        local function ensureHooked()
            if I18N.hooked then return end
            I18N.hooked = true
            connect(gui.DescendantAdded, function(d) task.defer(track, d) end)
            local n = 0
            local cp = pages[currentPage]
            if cp then for _, d in ipairs(cp:GetDescendants()) do track(d) end end
            for _, d in ipairs(gui:GetDescendants()) do
                track(d)
                n += 1
                if n % 300 == 0 then task.wait() end
            end
        end

        function I18N.set(code, silent)
            local L = LANG_BY[code]
            if not L then return end
            I18N.code = code
            table.clear(I18N.queue); table.clear(I18N.queued)
            I18N.fails = 0
            local NONLATIN = {}
            for c in ("am ar hy bn bg be ka el gu iw hi kn kk km ko ky lo mk ml mr mn my ne or ps fa pa ru sd si sr ta tt te th tg uk ur ug yi zh-CN zh-TW ja"):gmatch("%S+") do NONLATIN[c] = true end
            local wasNL = Config.NonLatin
            Config.NonLatin = NONLATIN[code] or false
            if wasNL ~= Config.NonLatin then applyAll() end
            if code == "en" then
                I18N.announce = false
                for inst, rec in pairs(I18N.tracked) do
                    for p in pairs(rec.src) do refresh(inst, p) end
                end
            else
                loadCache(code)
                I18N.announce = not silent
                task.spawn(function()
                    ensureHooked()
                    for inst, rec in pairs(I18N.tracked) do
                        for p in pairs(rec.src) do refresh(inst, p) end
                    end
                    if not silent then
                        if #I18N.queue == 0 and not I18N.running then
                            I18N.announce = false
                            toast("Language: " .. L[3], "good", 1.5)
                        else
                            toast("Translating to " .. L[3] .. "...", "good", 1.6)
                        end
                    end
                end)
            end
            if I18N.updateUI then I18N.updateUI() end
        end
        function I18N.clearCache()
            local code = I18N.code
            if code == "en" then return end
            I18N.cache[code] = {}
            if delfile and isfile and isfile(cacheFile(code)) then pcall(delfile, cacheFile(code)) end
            I18N.set(code)
        end
    end

    ------------------------------------------------ Quick actions
    local qa = section("QuickActions", "Quick Actions")
    local qr = New("Frame", {Parent = qa, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 64), LayoutOrder = 1})
    New("UIGridLayout", {Parent = qr, CellSize = UDim2.new(0.5, -4, 0, 28), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder})
    textIconButton(qr, "Shield", "Panic", UDim2.new(), function() UI.panic() end, true, {LayoutOrder = 1})
    textIconButton(qr, "Save", "Save", UDim2.new(), function() if saveConfig then saveConfig() end end, false, {LayoutOrder = 2})
    textIconButton(qr, "Respawn", "Recenter", UDim2.new(), function()
        main.Position = UDim2.fromScale(0.5, 0.5)
        float.Position = UDim2.new(0, 16, 0.5, -22)
        D.lastCentred = main.Position; D.centre(false)
        toast("Window and button recentered", "good", 1.3)
    end, false, {LayoutOrder = 3})
    textIconButton(qr, "Close", "Unload", UDim2.new(), function() if ENV.SILO_UNLOAD then ENV.SILO_UNLOAD() end end, false, {LayoutOrder = 4})

    ------------------------------------------------ Accent color
    local col = section("Palette", "GUI Color Changer", "accent, tabs, bars, Chams")
    local sw = New("Frame", {Parent = col, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1})
    New("UIGridLayout", {Parent = sw, CellSize = UDim2.fromOffset(30, 30), CellPadding = UDim2.fromOffset(8, 8)})
    local PRESETS = {C3(99,102,241), C3(59,130,246), C3(14,165,233), C3(16,185,129), C3(132,204,22), C3(245,158,11), C3(239,68,68), C3(236,72,153), C3(168,85,247), C3(255,255,255)}
    for _, c in ipairs(PRESETS) do
        local b = New("TextButton", {Parent = sw, Text = "", BackgroundColor3 = c, BorderSizePixel = 0, AutoButtonColor = true})
        New("UICorner", {Parent = b, CornerRadius = UDim.new(0, 9)})
        b.MouseButton1Click:Connect(function() setAccent(c) end)
    end

    local hsvBox = New("Frame", {Parent = col, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2})
    list(hsvBox, 2)
    local hsv = {h = 0, s = 0, v = 1}
    local function fromHSV() Accent = Color3.fromHSV(math.min(hsv.h, 0.999), hsv.s, hsv.v); requestApply() end
    local hueSl, hueL = sliderRow(hsvBox, "Hue", 0, 360, 0, 1, function(v) return v .. " deg" end, function(v) hsv.h = v / 360; fromHSV() end)
    local satSl, satL = sliderRow(hsvBox, "Saturation", 0, 100, 0, 2, function(v) return v .. "%" end, function(v) hsv.s = v / 100; fromHSV() end)
    local valSl, valL = sliderRow(hsvBox, "Brightness", 20, 100, 100, 3, function(v) return v .. "%" end, function(v) hsv.v = v / 100; fromHSV() end)
    syncHSV = function()
        local h, s, v = Accent:ToHSV()
        hsv.h, hsv.s, hsv.v = h, s, v
        hueSl.Set(h * 360); hueL.Text = math.floor(h * 360 + 0.5) .. " deg"
        satSl.Set(s * 100); satL.Text = math.floor(s * 100 + 0.5) .. "%"
        valSl.Set(math.max(v * 100, 20)); valL.Text = math.floor(math.max(v * 100, 20) + 0.5) .. "%"
    end
    syncHSV()

    local hexRow = New("Frame", {Parent = col, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 4})
    list(hexRow, 8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    local hex = textbox(hexRow, "", UDim2.new(1, -90, 0, 28), {PlaceholderText = "#RRGGBB   or   R, G, B"})
    button(hexRow, "Apply", UDim2.fromOffset(78, 28), function()
        local str = hex.Text:gsub("%s", "")
        local r, g, b
        local h = str:match("^#?(%x%x%x%x%x%x)$")
        if h then
            r, g, b = tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16)
        else
            local a1, b1, c1 = str:match("^(%d+),(%d+),(%d+)$")
            if a1 then r, g, b = tonumber(a1), tonumber(b1), tonumber(c1) end
        end
        if r and g and b and r <= 255 and g <= 255 and b <= 255 then setAccent(C3(r, g, b)) else toast("Invalid color. Use #RRGGBB or R,G,B", "bad") end
    end, true)

    local rainbow = {hue = 0, speed = 30, acc = 0}
    toggle(row(col, "Rainbow Accent", 5, "Slowly cycles the accent color (uses more CPU)"), false, function(v)
        if v then
            rainbow.hue = Accent:ToHSV()
            rainbow.acc = 0
            loop("rainbow", RunService.Heartbeat, function(dt)
                rainbow.acc += dt
                if rainbow.acc < 0.14 then return end
                rainbow.hue = (rainbow.hue + rainbow.acc * rainbow.speed / 100) % 1
                rainbow.acc = 0
                Accent = Color3.fromHSV(rainbow.hue, 0.7, 1)
                applyAll()
            end)
        else
            unloop("rainbow")
            syncHSV()
        end
    end)
    sliderRow(col, "Rainbow Speed", 5, 100, 30, 6, function(v) return v .. "%" end, function(v) rainbow.speed = v end)

    ------------------------------------------------ Theme core (Moon / Sun switch + saved config)
    local function setTheme(i, silent)
        themeIndex = i
        T = THEMES[i]
        Accent = T.accent
        syncHSV()
        applyAll()
        if not silent then toast("Theme: " .. T.name, "good", 1.8) end
    end
    function D.setThemeByName(name)
        for i, th in ipairs(THEMES) do
            if th.name == name then
                if i ~= themeIndex then D.crossFade(function() setTheme(i, true) end) end
                return
            end
        end
    end

    ------------------------------------------------ Theme list
    do
        local PICK = {"Default", "Celestial", "Crimson", "Aurora", "Nebula", "Solar", "Starlight", "Cyberpunk", "Abyss", "Sunset", "Ocean", "Lavender", "Toxic", "Royal", "Shadow"}
        local th = section("Brush", "Theme", #PICK .. " themes")
        local sc = New("ScrollingFrame", {Parent = th, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 250), LayoutOrder = 1,
            ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(139, 92, 246), ScrollBarImageTransparency = 0.45, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y})
        list(sc, 3)
        local rows = {}
        local function realName(n) return n == "Default" and "Full Dark" or n end
        for i, n in ipairs(PICK) do
            local b = New("TextButton", {Parent = sc, Size = UDim2.new(1, -8, 0, 34), BackgroundColor3 = Accent, BackgroundTransparency = 1, AutoButtonColor = false,
                Text = "", LayoutOrder = i, BorderSizePixel = 0})
            New("UICorner", {Parent = b, CornerRadius = UDim.new(0, 10)})
            local bs = New("UIStroke", {Parent = b, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 1})
            local txt = New("TextLabel", {Parent = b, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -44, 1, 0), Text = n,
                TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left})
            local dot = New("Frame", {Parent = b, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(7, 7), BorderSizePixel = 0})
            New("UICorner", {Parent = dot, CornerRadius = UDim.new(1, 0)})
            rows[n] = {b = b, bs = bs, txt = txt, dot = dot, hover = false}
            b.MouseEnter:Connect(function() rows[n].hover = true; if D.themeRepaint then D.themeRepaint() end end)
            b.MouseLeave:Connect(function() rows[n].hover = false; if D.themeRepaint then D.themeRepaint() end end)
            b.MouseButton1Click:Connect(function() D.setThemeByName(realName(n)) end)
        end
        D.themeRepaint = function()
            for n, r in pairs(rows) do
                local on = realName(n) == T.name
                tw(r.b, {BackgroundTransparency = on and 0.8 or 1, BackgroundColor3 = Accent}, 0.18)
                tw(r.bs, {Transparency = on and 0.55 or 1, Color = Accent}, 0.18)
                tw(r.txt, {TextColor3 = on and Accent or (r.hover and WHITE or T.sub)}, 0.15)
                r.txt.Font = on and fontB() or fontR()
                r.dot.BackgroundColor3 = Accent
                r.dot.Visible = on
            end
        end
        style(sc, D.themeRepaint)
    end

    ------------------------------------------------ Font, avatar frame, greetings
    do
        local function applyFontTo(obj)
            if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return end
            if obj:GetAttribute("SiloBaseFont") == nil then obj:SetAttribute("SiloBaseFont", obj.Font.Name) end
            local f = resolveFont(Config.CustomFont, nil) or resolveFont(obj:GetAttribute("SiloBaseFont"), nil)
            if f then obj.Font = f end
        end
        local fontConn
        local function applyCustomFont()
            for _, d in ipairs(gui:GetDescendants()) do applyFontTo(d) end
            if Config.CustomFont and not fontConn then
                fontConn = gui.DescendantAdded:Connect(applyFontTo)
            elseif not Config.CustomFont and fontConn then
                fontConn:Disconnect(); fontConn = nil
            end
        end
        Config.applyFont = applyCustomFont

        local fontSec = section("Font", "Font", "every Roblox font")
        local fontNames, all = {"Default (theme)"}, {}
        for _, f in ipairs(Enum.Font:GetEnumItems()) do all[#all + 1] = f.Name end
        table.sort(all)
        for _, n in ipairs(all) do fontNames[#fontNames + 1] = n end
        Config.fontDD = dropdown(fontSec, function() return fontNames end, function(name)
            Config.CustomFont = (name ~= "Default (theme)") and name or nil
            applyCustomFont()
            applyAll()
            toast("Font: " .. name, "good", 1.5)
        end, Config.CustomFont or "Default (theme)", 260)
    end

    ------------------------------------------------ Interface (left + right column)
    local function group(column, order)
        local c = New("Frame", {Parent = column, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order})
        list(c, 7)
        D.boxed[c] = true
        return c
    end
    local left, right = group(subs.Interface[1], 1), group(subs.Interface[2], 1)
    local function sw(parent, text, order, default, cb)
        local t = toggle(row(parent, text, order), default, cb)
        local r = t.Frame.Parent.Parent
        local l = r:FindFirstChildOfClass("TextLabel")
        l.Size = UDim2.new(1, -48, 1, 0); l.TextYAlignment = Enum.TextYAlignment.Center; l.TextTruncate = Enum.TextTruncate.AtEnd
        return t
    end
    local prefs = {}
    local function pref(key, text, order, apply)
        prefs[key] = sw(left, text, order, S[key], function(v)
            S[key] = v
            if apply then apply(v) end
            if D.savePrefs then D.savePrefs() end
        end)
    end
    pref("rememberPage", "Remember Last Page", 1)
    local tgAnim = sw(left, "Animations", 2, true, function(v) S.anim = v end)
    pref("descriptions", "Show Descriptions", 3, function(v)
        for _, l in ipairs(D.descs) do l.Visible = v end
    end)
    pref("tooltips", "Show Tooltips", 4, function(v) if not v then D.tip.Visible = false end end)
    local speedSl = sliderRow(left, "Animation Speed", 10, 100, S.animSpeed, 5, function(v) return v .. "%" end, function(v)
        S.animSpeed = v
        if D.savePrefs then D.savePrefs() end
    end)
    pref("savePower", "Save Power When Idle", 6)
    pref("pauseHidden", "Pause When Menu Hidden", 7)
    pref("lowCpu", "Lower CPU Use", 8)
    pref("autoRate", "Auto Refresh Rate", 9)

    pref = nil
    prefs.blur = sw(right, "Blur", 1, S.blur, function(v) S.blur = v; D.syncBlur(isOpen); if D.savePrefs then D.savePrefs() end end)
    local menuKeyBtn
    do
        local r = New("Frame", {Parent = right, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 42), LayoutOrder = 2})
        D.box(r)
        label(r, "Menu Key", 12, "text", true, {Size = UDim2.new(0, 100, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
        local tag = New("TextButton", {Parent = r, AutoButtonColor = false, Text = S.menuHold and "HOLD" or "TOGGLE", TextSize = 10, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -122, 0.5, 0), Size = UDim2.fromOffset(58, 22), BorderSizePixel = 0})
        stroke(tag)
        D.menuTag = tag
        tag.MouseButton1Click:Connect(function() S.menuHold = not S.menuHold; if D.menuModeSync then D.menuModeSync() end end)
        New("UICorner", {Parent = tag, CornerRadius = UDim.new(1, 0)})
        style(tag, function() tag.BackgroundColor3 = T.input; tag.TextColor3 = T.sub; tag.Font = fontB() end)
        menuKeyBtn = button(r, S.toggleKey.Name, UDim2.fromOffset(112, 28), nil, false, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5)})
        corner(menuKeyBtn, "p")
        stroke(menuKeyBtn)
    end
    local scaleSl = sliderRow(right, "UI Scale", 70, 130, math.floor(S.uiScale * 100 + 0.5), 3, function(v) return v .. "%" end, function(v)
        S.uiScale = v / 100
        tw(mainScale, {Scale = targetScale()}, 0.12)
    end)
    prefs.tilt = sw(right, "3D Hover Tilt", 4, S.tilt, function(v) S.tilt = v; if D.savePrefs then D.savePrefs() end end)

    ------------------------------------------------ Overlay + Window
    local ov = section("Bell", "Overlay")
    local tgToast = toggle(row(ov, "Toast Notifications", 1), true, function(v) S.toasts = v end)
    local tgSnow = toggle(row(ov, "Theme Effects", 2), true, function(v) S.snow = v; applyAll() end)

    local function setToastPos(p) -- kept internal: toasts stay on the right edge, bottom corner
        p = "Bottom"
        S.toastPos = p
        local lay = toastHolder:FindFirstChildOfClass("UIListLayout")
        if p == "Bottom" then
            toastHolder.AnchorPoint = Vector2.new(1, 1)
            toastHolder.Position = UDim2.new(1, -16, 1, -16)
            if lay then lay.VerticalAlignment = Enum.VerticalAlignment.Bottom end
        else
            toastHolder.AnchorPoint = Vector2.new(1, 0)
            toastHolder.Position = UDim2.new(1, -16, 0, 16)
            if lay then lay.VerticalAlignment = Enum.VerticalAlignment.Top end
        end
    end
    toggle(row(ov, "Floating Button", 4), true, function(v) S.floatOn = v; D.syncFloat() end)
    prefs.backdrop = toggle(row(ov, "Starry Backdrop", 6), S.backdrop, function(v)
        S.backdrop = v; D.backdrop.Visible = v and isOpen
        if D.savePrefs then D.savePrefs() end
    end)
    sliderRow(ov, "Floating Button Size", 36, 72, 45, 5, function(v) return v .. " px" end, function(v)
        float.Size = UDim2.fromOffset(v, v)
        local il = float:FindFirstChildOfClass("ImageLabel")
        if il then il.Size = UDim2.fromOffset(math.floor(v * 0.65), math.floor(v * 0.65)) end
    end)

    local win = section("Interface", "Window")
    D.dockSync = function() if D.savePrefs then D.savePrefs() end end
    local ambSec = section("Palette", "Screen Ambience")
    local ambDD = dropdown(ambSec, function() return D.amb.MODES end, function(n)
        D.amb.set(n)
        if D.savePrefs then D.savePrefs() end
    end, "Off", nil)
    D.ambSet = function(n) D.amb.set(n); ambDD.Set(n) end
    local opacSl = sliderRow(win, "Window Opacity", 40, 100, 100, 3, function(v) return v .. "%" end, function(v)
        S.opac = v / 100
        requestApply()
    end)
    local roundSl = sliderRow(win, "Corner Roundness", -8, 12, 0, 4, function(v) return (v > 0 and "+" or "") .. v end, function(v)
        S.round = v
        requestApply()
    end)
    local qBtn = button(row(win, "Glass Quality", 5), "High", UDim2.fromOffset(72, 26), function()
        local order = {High = "Medium", Medium = "Low", Low = "High"}
        S.quality = order[S.quality]
        S.mult = ({High = 1, Medium = 0.5, Low = 0})[S.quality]
        applyAll()
    end)
    style(qBtn, function() qBtn.Text = S.quality end)

    label(win, "Window Size", 12, "text", false, {LayoutOrder = 6})
    local szRow = New("Frame", {Parent = win, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 7})
    list(szRow, 6, Enum.FillDirection.Horizontal)
    local szSet = {}
    for _, n in ipairs(SIZE_ORDER) do
        local b, setA = pill(szRow, n, function()
            sizeName = n
            for k, f in pairs(szSet) do f(k == n) end
            tw(mainScale, {Scale = targetScale()}, 0.3)
        end)
        b.Size = UDim2.new(0.333, -4, 0, 24)
        szSet[n] = setA
    end
    UI.sizeSync = function() for k, f in pairs(szSet) do f(k == sizeName) end end
    UI.sizeSync()

    -- interface preferences persist on their own (no manual Save needed)
    local PREF_FILE = "SILO_ui.json"
    local PREF_KEYS = {"rememberPage", "descriptions", "tooltips", "animSpeed", "savePower", "pauseHidden", "lowCpu", "autoRate", "blur", "dock", "backdrop", "ambience"}
    local queued = false
    function D.loadPrefs()
        if not (isfile and readfile and isfile(PREF_FILE)) then return end
        local ok, d = pcall(function() return HttpService:JSONDecode(readfile(PREF_FILE)) end)
        if not (ok and type(d) == "table") then return end
        for key, t in pairs(prefs) do if type(d[key]) == "boolean" then t.Set(d[key]) end end
        if tonumber(d.animSpeed) then S.animSpeed = math.clamp(d.animSpeed, 10, 100); speedSl.Set(S.animSpeed) end
        if d.dock then S.dock = D.ANCHOR[d.dock] and d.dock or S.dock; D.layoutDock(); D.centre(false); D.dockSync() end
        if d.ambience and D.ambSet then D.ambSet(d.ambience) end
        return d
    end
    D.enableSave = function()
        D.savePrefs = function()
            if queued or not writefile then return end
            queued = true
            task.delay(0.5, function()
                queued = false
                local d = {page = D.page, sub = D.subTab}
                for _, k in ipairs(PREF_KEYS) do d[k] = S[k] end
                pcall(function() writefile(PREF_FILE, HttpService:JSONEncode(d)) end)
            end)
        end
    end

    I18N.updateUI = function() end

    ------------------------------------------------ Performance
    local perf = section("Performance", "Performance")
    local tgLow = toggle(row(perf, "Low-Graphics Mode", 1, "No shadows or gradients"), false, function(v) S.low = v; applyAll() end)

    fpsLabel = New("TextLabel", {Parent = gui, BackgroundTransparency = 0.25, BackgroundColor3 = Color3.new(0, 0, 0), AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -10), Size = UDim2.fromOffset(130, 24), Text = "", TextSize = 12, Font = Enum.Font.GothamBold, TextColor3 = WHITE, Visible = false, BorderSizePixel = 0, ZIndex = 30})
    New("UICorner", {Parent = fpsLabel, CornerRadius = UDim.new(0, 8)})
    toggle(row(perf, "FPS / Ping Counter", 2, "Bottom-left corner"), false, function(v)
        fpsLabel.Visible = v
        if v then
            local frames, t0 = 0, os.clock()
            loop("fps", RunService.RenderStepped, function()
                frames += 1
                local now = os.clock()
                if now - t0 >= 0.5 then
                    local ping = 0
                    pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
                    fpsLabel.Text = string.format("FPS %d  |  Ping %dms", frames / (now - t0), ping)
                    frames, t0 = 0, now
                end
            end)
        else
            unloop("fps")
        end
    end)
    if setfpscap then
        local r = row(perf, "FPS Cap", 3)
        stepper(r, 60, 0, 360, 15, function(v) pcall(setfpscap, v) end)
    else
        label(perf, "FPS cap is not supported by this executor", 10, "sub", false, {LayoutOrder = 3})
    end

    ------------------------------------------------ Keybinds
    local kb = section("Keyboard", "Keybinds", "click a button, then press a key")
    local function keyRow(text, sub, order, getKey, setKey)
        local btn
        local rt_ = row(kb, text, order, sub)
        local chip = New("TextLabel", {Parent = rt_, Text = (order == 1) and "TOGGLE" or "PRESS", TextSize = 10, Size = UDim2.fromOffset(54, 22), BorderSizePixel = 0, LayoutOrder = 0})
        New("UICorner", {Parent = chip, CornerRadius = UDim.new(1, 0)})
        stroke(chip)
        style(chip, function() chip.BackgroundColor3 = T.input; chip.TextColor3 = T.sub; chip.Font = fontB() end)
        btn = button(rt_, getKey().Name, UDim2.fromOffset(100, 26), function()
            btn.Text = "Press a key..."
            S.binding = function(kc)
                if kc == Enum.KeyCode.Escape or kc == Enum.KeyCode.Unknown then btn.Text = getKey().Name return end
                setKey(kc)
                btn.Text = kc.Name
                if D.keySync then D.keySync() end
                toast(text .. ": " .. kc.Name, "good", 1.5)
            end
        end)
        corner(btn, "p"); stroke(btn); btn.LayoutOrder = 1
        return btn
    end
    local keyBtn = keyRow("Toggle window key", "Or tap the SILO button", 1, function() return S.toggleKey end, function(k) S.toggleKey = k end)
    local panicBtn = keyRow("Panic key", "All features off + hide", 2, function() return S.panicKey end, function(k) S.panicKey = k end)
    local dashBtn = keyRow("Dash key", "For the Dash feature", 3, function() return S.dashKey end, function(k) S.dashKey = k end)
    local kbh = section("Shield", "Key Behaviour", "how the keys act")
    toggle(row(kbh, "Close With Escape", 1, "Esc hides the window"), S.escClose, function(v) S.escClose = v end)
    toggle(row(kbh, "Double-Press Panic", 2, "Press twice to confirm"), S.panicConfirm, function(v) S.panicConfirm = v end)
    local modeBtn = button(row(kbh, "Menu Key Mode", 3, "Toggle, or hold to show"), S.menuHold and "HOLD" or "TOGGLE", UDim2.fromOffset(92, 26), function()
        S.menuHold = not S.menuHold
        if D.menuModeSync then D.menuModeSync() end
    end)
    corner(modeBtn, "p"); stroke(modeBtn)
    D.menuModeSync = function()
        local t = S.menuHold and "HOLD" or "TOGGLE"
        modeBtn.Text = t
        if D.menuTag then D.menuTag.Text = t end
    end

    D.keySync = function() menuKeyBtn.Text = S.toggleKey.Name; keyBtn.Text = S.toggleKey.Name end
    menuKeyBtn.MouseButton1Click:Connect(function()
        menuKeyBtn.Text = "Press..."
        S.binding = function(kc)
            if kc ~= Enum.KeyCode.Escape and kc ~= Enum.KeyCode.Unknown then S.toggleKey = kc end
            D.keySync()
        end
    end)

    ------------------------------------------------ Config
    local cf = section("Save", "Configuration", "theme, accent, interface")
    local slot = 1
    local function cfgName() return slot == 1 and "SILO_config.json" or ("SILO_config_" .. slot .. ".json") end
    local slotRow = New("Frame", {Parent = cf, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1})
    list(slotRow, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    local slotSet = {}
    for n = 1, 3 do
        local _, setA = pill(slotRow, "Slot " .. n, function()
            slot = n
            for k, f in pairs(slotSet) do f(k == n) end
        end)
        slotSet[n] = setA
    end
    for _, b in ipairs(slotRow:GetChildren()) do if b:IsA("TextButton") then b.Size = UDim2.new(0.333, -4, 0, 26) end end
    slotSet[1](true)
    local tgRemember = toggle(row(cf, "Remember Enabled Features", 3, "Re-enable hub features when this config loads"), false, function(v) S.remember = v end)

    local function applyCfg(d)
        local function P(f) pcall(f) end
        P(function()
            local idx
            if d.themeName then for i, th in ipairs(THEMES) do if th.name == d.themeName then idx = i break end end end
            idx = idx or d.theme
            if idx and THEMES[idx] then setTheme(idx, true) end
        end)
        P(function() if d.accent then setAccent(C3(d.accent[1], d.accent[2], d.accent[3])) end end)
        P(function()
            if d.font then
                Config.CustomFont = (d.font ~= "Default (theme)") and d.font or nil
                if Config.fontDD then Config.fontDD.Set(d.font) end
                if Config.applyFont then Config.applyFont() end
                applyAll()
            end
        end)
        P(function() if d.frame and Config.setAvatarFrame then Config.setAvatarFrame(d.frame) end end)
        P(function()
            if type(d.greet) == "table" then
                for k, v in pairs(d.greet) do Config.Greeting[k] = v end
                if Config.refreshGreeting then Config.refreshGreeting() end
            end
        end)
        P(function() if d.anim ~= nil then tgAnim.Set(d.anim) end end)
        P(function() if d.toasts ~= nil then tgToast.Set(d.toasts) end end)
        P(function() if d.snow ~= nil then tgSnow.Set(d.snow) end end)
        P(function() if d.low ~= nil then tgLow.Set(d.low) end end)
        P(function()
            if d.quality and ({High = 1, Medium = 0.5, Low = 0})[d.quality] then
                S.quality = d.quality; S.mult = ({High = 1, Medium = 0.5, Low = 0})[d.quality]; applyAll()
            end
        end)
        P(function() if d.opac then S.opac = math.clamp(d.opac, 0.4, 1); opacSl.Set(S.opac * 100); applyAll() end end)
        P(function() if d.round then S.round = math.clamp(d.round, -8, 12); roundSl.Set(S.round); applyAll() end end)
        P(function() if d.scale then S.uiScale = math.clamp(d.scale, 0.7, 1.3); scaleSl.Set(S.uiScale * 100); tw(mainScale, {Scale = targetScale()}, 0.12) end end)
        P(function() if d.key and Enum.KeyCode[d.key] then S.toggleKey = Enum.KeyCode[d.key]; D.keySync() end end)
        P(function() if d.panic and Enum.KeyCode[d.panic] then S.panicKey = Enum.KeyCode[d.panic]; panicBtn.Text = d.panic end end)
        P(function() if d.dash and Enum.KeyCode[d.dash] then S.dashKey = Enum.KeyCode[d.dash]; dashBtn.Text = d.dash end end)
        P(function() if d.remember ~= nil then tgRemember.Set(d.remember) end end)
        P(function()
            if d.remember and type(d.features) == "table" then
                for _, k in ipairs(d.features) do
                    local tg = featureToggles[k]
                    if tg and not tg.Get() then tg.Set(true) end
                end
            end
        end)
    end
    saveConfig = function()
        if not writefile then toast("File saving is not supported by this executor", "bad") return end
        local feats = {}
        if S.remember then
            for k, t in pairs(featureToggles) do if t.Get() then table.insert(feats, k) end end
        end
        local d = {theme = themeIndex, themeName = T.name, accent = {math.floor(Accent.R * 255 + 0.5), math.floor(Accent.G * 255 + 0.5), math.floor(Accent.B * 255 + 0.5)},
            anim = S.anim, toasts = S.toasts, snow = S.snow, low = S.low, quality = S.quality, opac = S.opac, scale = S.uiScale, key = S.toggleKey.Name,
            panic = S.panicKey.Name, dash = S.dashKey.Name, round = S.round, toastPos = S.toastPos, remember = S.remember, features = feats, lang = I18N.code, font = Config.CustomFont or "Default (theme)", frame = Config.AvatarFrame, greet = Config.Greeting}
        local ok = pcall(function() writefile(cfgName(), HttpService:JSONEncode(d)) end)
        toast(ok and ("Config saved (slot " .. slot .. ")") or "Could not save config", ok and "good" or "bad", 1.8)
    end
    loadConfigFn = function(silent)
        local name = cfgName()
        if not (isfile and readfile and isfile(name)) then
            if not silent then toast("No saved config in slot " .. slot, "bad") end
            return
        end
        local ok, d = pcall(function() return HttpService:JSONDecode(readfile(name)) end)
        if ok and type(d) == "table" then
            applyCfg(d)
            if not silent then toast("Config loaded (slot " .. slot .. ")", "good", 1.8) end
        elseif not silent then
            toast("Config file is corrupted", "bad")
        end
    end
    local cr = New("Frame", {Parent = cf, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 2})
    list(cr, 8, Enum.FillDirection.Horizontal)
    textIconButton(cr, "Save", "Save", UDim2.new(0.333, -6, 0, 28), saveConfig, true)
    textIconButton(cr, "Folder", "Load", UDim2.new(0.333, -6, 0, 28), function() loadConfigFn(false) end, false)
    textIconButton(cr, "Respawn", "Reset", UDim2.new(0.333, -6, 0, 28), function()
        applyCfg({theme = XMAS, snow = true, anim = true, toasts = true, low = false, quality = "High", opac = 1, round = 0, scale = 1.14, toastPos = "Top",
            key = "RightShift", panic = "End", dash = "X", lang = "en"})
        toast("Settings reset", "good", 1.5)
    end, false)

    ------------------------------------------------ About / utilities
    local nTabs = 0
    for _ in pairs(hubTabs) do nTabs += 1 end
    local misc = section("Info", "About SILO", "v2")
    label(misc, string.format("%d universal features across %d hub categories", featureCount, nTabs), 11, "sub", false, {LayoutOrder = 1})
    local mr = New("Frame", {Parent = misc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 2})
    list(mr, 8, Enum.FillDirection.Horizontal)
    textIconButton(mr, "Close", "Unload", UDim2.fromOffset(100, 28), function() if ENV.SILO_UNLOAD then ENV.SILO_UNLOAD() end end, true)
    textIconButton(mr, "Copy", "Debug info", UDim2.fromOffset(110, 28), function()
        local exec = "unknown"
        pcall(function() if identifyexecutor then exec = tostring(identifyexecutor()) end end)
        local ok = clipboardSet(string.format("SILO v2 | executor %s | place %d | features %d | theme %s", exec, game.PlaceId, featureCount, T.name))
        if ok then toast("Debug info copied", "good", 1.5) else toast("Clipboard not supported", "bad") end
    end, false)
end
buildSettings()

------------------------------------------------------------------------
-- 8. BOOT / UNLOAD
------------------------------------------------------------------------
local function unload()
    if ENV.ForgeMM2 and ENV.ForgeMM2.Unload then pcall(ENV.ForgeMM2.Unload) end
    for _, f in pairs(offs) do pcall(f) end
    for _, f in ipairs(unloadHooks) do pcall(f) end
    for k in pairs(loops) do unloop(k) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    pcall(function() shadow:Destroy() end)
    pcall(function() gui:Destroy() end)
    ENV.SILO_UNLOAD = nil
end
ENV.SILO_UNLOAD = unload

connect(UIS.InputBegan, function() D.lastInput = os.clock() end)
connect(UIS.InputChanged, function() D.lastInput = os.clock() end)
D.buildNav()
applyAll()
if loadConfigFn then pcall(loadConfigFn, true) end
showPage("Hub")
do
    local ok, saved = pcall(D.loadPrefs)
    local page, sub_
    if ok and saved and S.rememberPage then page, sub_ = saved.page, saved.sub end
    if sub_ and table.find(D.SUBS, sub_) then D.selectSub(sub_) end
    D.curCat = nil
    selectHub(hubTabs[page] and page or (hubTabs.Aim and "Aim" or hubFirst))
    D.enableSave()
end

------------------------------------------------------------------------
local function finishBoot()
    setOpen(true)
    toast("SILO v2 loaded  -  " .. S.toggleKey.Name .. " or the logo toggles the window", "good", 3.5)
end

task.spawn(function()
    pcall(finishBoot)
end)
