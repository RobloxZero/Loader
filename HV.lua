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
    TabSide = "Right", -- where the tab list (Huss Valley tabs, Settings) sits: "Right" or "Left"
}
local LOGO = "rbxassetid://" .. Config.LogoId
-- Games supported by SILO (shown in Home -> "SILO games supported").
-- Source = the game script (embedded). Logo and name are shown on the Games page.
Config.Games = {
    {Key = "HUSS", Name = "Huss Valley", Blurb = "Huss Valley",
     HideCategories = {}, Source = [==[
local globalEnv = (getgenv and getgenv()) or _G
--[[
    SILO — Huss Valley
    UI: Orion (mobile-friendly)
    Lethal circle runner
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local SUPPORTED = {
    [107535308163741] = true, -- Huss Valley (from Midnight Hub DB)
}

local function safeWait(parent, name, timeout)
    timeout = timeout or 12
    local obj = parent:FindFirstChild(name)
    if obj then return obj end
    local ok, res = pcall(function()
        return parent:WaitForChild(name, timeout)
    end)
    if ok and res then return res end
    return nil
end

local function requireChild(parent, name, timeout)
    local mod = safeWait(parent, name, timeout)
    if not mod then
        error("[SILO] Missing module: " .. tostring(name) .. " under " .. tostring(parent and parent:GetFullName()))
    end
    return require(mod)
end

-- Shared state (one table = stays under Luau local limit)
local Hub = {
    genv = (getgenv and getgenv()) or _G,
    registry = {},
    cleaned = false,
    version = "Constipation-2.7-CatchPred",
}

if Hub.genv.HussValleyUnload then
    pcall(Hub.genv.HussValleyUnload)
end

if not SUPPORTED[game.PlaceId] then
    warn("[SILO] PlaceId " .. tostring(game.PlaceId) .. " may not be Huss Valley — continuing anyway")
end

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    LocalPlayer = Players.PlayerAdded:Wait()
end

local COH = safeWait(ReplicatedStorage, "ChickenOrHero", 15)
if not COH then
    error("[SILO] ChickenOrHero not found — join Huss Valley and re-execute")
end

local Movement = safeWait(COH, "Movement", 10)
local MovementProfiles = requireChild(Movement, "MovementProfiles", 8)
local BoostInput = requireChild(Movement, "BoostInput", 8)
local Game = safeWait(COH, "Game", 10)
local Session = safeWait(Game, "Session", 8)
local MapVoteState = safeWait(Game, "MapVoteState", 8)
local MapVoteEvent = safeWait(Game, "MapVoteEvent", 8)
local ContactCatchConfig = requireChild(Game, "ContactCatchConfig", 8)
local TacklePrediction = requireChild(Game, "TacklePrediction", 8)
local MeleeEvent = safeWait(Game, "MeleeEvent", 8)
local RescueConfig = requireChild(Game, "RescueConfig", 8)
local RESCUE_RANGE = math.max(3, tonumber(RescueConfig.Range) or 6) - 0.25
local RESCUE_HOLD = math.max(0.1, tonumber(RescueConfig.HoldSeconds) or 1.2)
local RESCUE_FINISH_GRACE = math.max(0.1, tonumber(RescueConfig.FinishGrace) or 0.5)
local RescueEvent = safeWait(Game, "RescueEvent", 8)
local Gear = safeWait(COH, "Gear", 8)
local GearCatalog = requireChild(Gear, "GearCatalog", 8)
local Weapons = safeWait(COH, "Weapons", 8)
local ArmoryEvent = safeWait(Weapons, "ArmoryEvent", 8)
local SpinWheelEvent = safeWait(COH, "SpinWheelEvent", 8)
local Progression = safeWait(COH, "Progression", 8)
local JourneyConfig = requireChild(Progression, "JourneyConfig", 8)
local JourneyEvent = safeWait(Progression, "JourneyEvent", 8)
local PlayerPreferences = safeWait(Game, "PlayerPreferences", 8)
local Presentation = safeWait(COH, "Presentation", 8)
local HudNavigation = requireChild(Presentation, "HudNavigation", 8)
local WindUI

local SETTINGS = {
    runnerEnabled = true,
    strategy = "Hero",
    customSpeed = false,
    speedMultiplier = 1.0,
    autoGems = true,
    gemScanInterval = 0.25,
    gemMaxDistance = 220,
    gemCollectDistance = 4.5,
    autoRevive = true,
    reviveBeforeGems = true,
    reviveMaxDistance = 220,
    avoidCatchers = true,
    predictionTime = 1.18,
    avoidStrength = 4.8,
    panicDistance = 24,
    jukeEnabled = true,
    jukeDistance = 18,
    crossCommitTime = 0.75,
    minProgress = 0.28,
    antiDanceWindow = 0.4,
    centerBailDistance = 18,
    corridorEnabled = false, -- was pulling runners mid-map

    safezoneDepthRatio = 0.55,
    safezoneValidationRatio = 0.46,
    safezoneEdgeMargin = 4.0,
    edgeRayHeight = 12,
    edgeRayDepth = 52,
    edgeLookAhead = 16,
    edgeSecondLookAhead = 32,
    autoDash = true,
    dashCooldown = 0.32,
    dashDistance = 60,
    lethalCircle = true,
    lethalRadius = 18,
    lethalDashOnlyCatchers = true,
    lethalScanHz = 120,
    lethalObjectHz = 120,
    lethalVisual = true,
        lethalReDashGap = 0.18,
    bushPhase = true,
    bushProbeCount = 9,
    bushSlideStrength = 3.2,
    stuckEscapeBoost = true,
    dashClosingSpeed = 11,
    avoidObjects = true,
    objectLookAhead = 20,
    objectAvoidStrength = 2.8,
    autoShield = true,
    shieldDistance = 14,
    shieldCooldown = 2.4,
    smoothMovement = true,
    turnRate = 11,
    emergencySafeZone = true,
    showThreats = true,
    showGoal = true,
    corridorEnabled = false,
    corridorMinWidth = 4.25,
    corridorCenterRange = 26,
    corridorLockTime = 1.65,
    corridorPassDistance = 20,
    corridorApproachDistance = 60,
    sideGapEnabled = true,
    sideGapAngles = {18, 30, 42, 54, 68, 82},
    sideGapMinClearance = 3.5,
    sideGapCommitTime = 0.28,
    sideGapForwardBias = 6.5,

        catcherChase = false, -- bin
    catcherPredSlider = 70, -- 0-100: prediction aggression; 100 => speed 1.2 + max lead

    catcherCustomSpeed = false,
    catcherSpeedMultiplier = 1.0,
    catcherPrediction = 0.72,
    catcherSmoothing = 10,
    smartPriority = true,
    catcherAttackPriority = "Smart",
    autoTackle = false,
    tackleRange = 15.5,
    tackleCooldown = 0.8,
    autoMelee = false,
    meleeRange = 11.5,
    meleeCooldown = 0.22,
    smoothTurn = true,
    turnRateCatcher = 22,
    followTarget = false,
    catcherCutOff = true,
    catcherStickTarget = true,
    catcherIgnoreSafeRunners = false,
    catcherMaxRetargetScore = 5,
    catcherInterceptStrength = 0.85,
    catcherReacquireRate = 0.08,
    catcherChaseAggression = 1.35,

    showHitboxes = true,
    showGoalUtility = true,
    showThreatUtility = false,
    showDebugUI = false,
    cameraFollow = true,
    cameraResponse = 0.25,
    autoSpinWheel = false,
    wheelSpinInterval = 6,
    wheelMinimumCredits = 1,
    wheelAnnounce = true,
    autoClaimJourneyRewards = false,
    journeyClaimAnnounce = true,
    autoMapVote = false,
    mapVoteAnnounce = true,
    mapVoteSelections = {},
    disableBuiltinAFK = false,
}

local runtime = {
    profile = nil,
    profileRole = nil,
    runnerTick = 0,
    runnerPlanAt = -math.huge,
    runnerPlanDirection = Vector3.zero,
    runnerPlanGoal = Vector3.zero,
    catcherTick = 0,
    utilityTick = 0,
    lastMove = os.clock(),
    lastMovePosition = nil,
    moveCommandAt = -math.huge,
    stuck = false,
    path = Vector3.zero,
    goal = nil,
    goalMode = "SafeZone",
    goalSide = nil,
    assistMode = nil,
    assistTarget = nil,
    assistSince = -math.huge,
    gemTarget = nil,
    gemIgnored = {},
    gemScanAt = -math.huge,
    reviveTarget = nil,
    reviveStarted = false,
    reviveStartAt = 0,
    reviveInputToken = 0,
    catchers = {},
    catcherCacheAt = 0,
    threats = {},
    threatAt = 0,
    threatHistory = {},
    dashAt = -math.huge,
    dashStatus = "idle",
    dashLastRequestAt = -math.huge,
    dashLastCount = nil,
    lethalAt = -math.huge,
    lethalHit = false,
    lethalNearest = math.huge,
    lethalDir = Vector3.zero,
    lethalPart = nil,
    objectScanAt = -math.huge,
    objectBlockDir = Vector3.zero,
    objectBlocked = false,
    shieldAt = -math.huge,
    shieldStatus = "idle",
    obstacleHit = false,
    obstacleDir = Vector3.zero,
    ping = 0,
    pingAt = 0,
    armory = {loaded = false, abilities = {}},
    armoryAt = -math.huge,
    catcherTargets = {},
    catcherTargetAt = 0,
    catcherTarget = nil,
    edgeRisk = false,
    edgeDirection = Vector3.zero,
    catcherPath = Vector3.zero,
    catcherVelocity = {},
    meleeId = 0,
    lastMelee = -math.huge,
    lastTackle = -math.huge,
    mapCacheAt = -math.huge,
    mapCache = nil,
    edgeCheckAt = -math.huge,
    edgeCheckPosition = nil,
    edgeCheckDirection = Vector3.zero,
    edgeCheckGoal = Vector3.zero,
    edgeRecoveryAt = -math.huge,
    edgeRecoveryDirection = Vector3.zero,
    edgeRecoveryUntil = -math.huge,
    stuckRecoveryUntil = -math.huge,
    stuckRecoveryDirection = Vector3.zero,
    safeCheckAt = -math.huge,
    safeCheckPosition = nil,
    safeCheckA = false,
    safeCheckB = false,
    routeActive = false,
    routeComplete = false,
    routeStartSide = nil,
    routeTargetSide = nil,
    routeCompletePosition = nil,
    routeCompleteAt = -math.huge,
    lastCommitDir = Vector3.zero,
    commitUntil = -math.huge,
    flipCount = 0,
    lastFlipAt = -math.huge,
    crossBias = 1.0,
    corridorActive = false,
    corridorGoal = Vector3.zero,
    corridorCenter = Vector3.zero,
    corridorAxis = Vector3.zero,
    corridorGapWidth = 0,
    corridorStartedAt = -math.huge,
    sideGapDirection = Vector3.zero,
    sideGapUntil = -math.huge,
    sideGapReason = "",
    wheelScanAt = -math.huge,
    wheelActionAt = -math.huge,
    wheelStatus = "disabled",
    wheelLastButton = nil,
    wheelSpinCount = 0,
    wheelCredits = 0,
    wheelNextFreeAt = 0,
    wheelPurchasesAvailable = false,
    wheelDiscountAvailable = false,
    wheelStateRequestAt = -math.huge,
    wheelSpinRequestAt = -math.huge,
    wheelEventReady = false,
    wheelSpinning = false,
    wheelLastStateAt = -math.huge,
    wheelStatusAt = -math.huge,
    wheelNextAttemptAt = -math.huge,
    wheelMinimumCredits = 1,
    afkOverrideStatus = "disabled",
    afkOverrideLastRequestAt = -math.huge,
    afkOverrideRequestInterval = 2.0,
    afkOverrideInLobby = false,
    afkOverrideRequestCount = 0,
    journeyScanAt = -math.huge,
    journeyStatus = "disabled",
    journeyClaimCount = 0,
    journeyLastClaimAt = -math.huge,
    journeyClaimedButtons = {},
    journeyLoaded = false,
    journeySeasonId = nil,
    journeyRequestAt = -math.huge,
    journeyClaimInFlight = false,
    journeyLastStateAt = -math.huge,
    journeyTier = 1,
    journeyPremium = false,
    journeyClaims = {},
    journeyLastClaimResultAt = -math.huge,
    mapVoteScanAt = -math.huge,
    mapVoteStatus = "disabled",
    mapVoteOptions = {},
    mapVoteLastActionAt = -math.huge,
    mapVoteOpen = false,
    mapVotePhase = "Waiting",
    mapVoteToken = nil,
    mapVoteOptionIds = {},
    mapVoteLastStateAt = -math.huge,
    debugLastError = nil,
    debugLastErrorAt = -math.huge,
    debugEnabled = false,
    debugGui = nil,
    debugLabel = nil,
    debugPanelAt = -math.huge,
    journeyNextClaimAt = -math.huge,
    journeyManualPending = false,
}

local safezone = {
    map = nil,
    a = nil,
    b = nil,
    cached = false,
}

local visuals = {
    goal = nil,
    threats = {},
    hitboxes = {},
}

local MAP_VOTE_SLOT_IDS = {
    "Map 1",
    "Map 2",
    "Map 3",
}

local MapVoteDropdown

local function flat(v)
    return Vector3.new(v.X, 0, v.Z)
end

local function getCharacter(player)
    return (player or LocalPlayer).Character
end

local function getHumanoid(player)
    local c = getCharacter(player)
    return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function getRoot(player)
    local c = getCharacter(player)
    return c and c:FindFirstChild("HumanoidRootPart") or nil
end

local function getRole()
    return LocalPlayer:GetAttribute("GameRole") or "Lobby"
end

local function getRunState()
    return LocalPlayer:GetAttribute("RunState") or "Idle"
end

local function isRunnerActive()
    if LocalPlayer:GetAttribute("InMatch") ~= true then
        return false
    end
    local role = getRole()
    if role ~= "Runner" then
        return false
    end
    return getRunState() == "Active"
end

local function isCatcherActive()
    if LocalPlayer:GetAttribute("InMatch") ~= true then
        return false
    end
    if getRole() ~= "Catcher" then
        return false
    end
    return getRunState() == "Active"
end

local function canMove()
    if LocalPlayer:GetAttribute("ClientReady") ~= true then
        return false
    end
    if Session:GetAttribute("GlobalPaused") == true then
        return false
    end
    if Session:GetAttribute("MapChanging") == true then
        return false
    end
    local c = getCharacter()
    if not c then
        return false
    end
    if c:GetAttribute("Ragdolled") == true then
        return false
    end
    if c:GetAttribute("GearMotion") == true then
        return false
    end
    if c:GetAttribute("MovementLocked") == true then
        return false
    end
    local h = getHumanoid()
    if not h or h.Health <= 0 then
        return false
    end
    if h.PlatformStand or h.Sit then
        return false
    end
    return true
end

local function getBaseSpeed(role)
    role = role or getRole()
    if runtime.profile and runtime.profileRole == role then
        return runtime.profile.MaxSpeed or 16
    end
    local ok, profile = pcall(MovementProfiles.get, role, LocalPlayer)
    if ok and profile then
        runtime.profile = profile
        runtime.profileRole = role
        return profile.MaxSpeed or 16
    end
    return 16
end

local function getRunnerSpeed()
    local speed = math.max(getBaseSpeed("Runner"), 1)
    if SETTINGS.customSpeed then
        speed *= math.clamp(SETTINGS.speedMultiplier, 1, 2)
    end
    return speed
end

local function getCatcherSpeed()
    local speed = math.max(getBaseSpeed("Catcher"), 1)
    if SETTINGS.catcherCustomSpeed then
        speed *= math.clamp(SETTINGS.catcherSpeedMultiplier, 1, 2)
    end
    return speed
end

local function restoreNativeWalkSpeed()
    local hum = getHumanoid()
    local character = getCharacter()
    if not hum or not character then
        return
    end
    local native = tonumber(character:GetAttribute("MovementSpeed"))
    if native and native > 0 then
        hum.WalkSpeed = native
    end
end

local function refreshPing(now)
    if now - runtime.pingAt < 0.5 then
        return
    end
    runtime.pingAt = now
    local value = 0
    pcall(function()
        value = LocalPlayer:GetNetworkPing() * 0.5
    end)
    runtime.ping = math.max(value, 0)
end

local function getMap()
    local now = os.clock()
    if now - runtime.mapCacheAt < 0.35 then
        return runtime.mapCache
    end
    runtime.mapCacheAt = now
    local handle = Game:FindFirstChild("ActiveMap")
    if handle and handle:IsA("ObjectValue") and handle.Value and handle.Value:IsDescendantOf(workspace) then
        runtime.mapCache = handle.Value
        return runtime.mapCache
    end
    local found = nil
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:FindFirstChild("Field") then
            found = obj
            break
        end
    end
    runtime.mapCache = found
    return found
end

local edgeRayCache = {
    map = nil,
    field = nil,
    invisWall = nil,
    params = nil,
    wallParams = nil,
}

local function resolveActiveField(map)
    if not map then
        return nil
    end
    local field = map:FindFirstChild("Field")
    if field then
        return field
    end
    return map:FindFirstChild("Field", true)
end

local function resolveActiveInvisWall(field)
    if not field then
        return nil
    end
    return field:FindFirstChild("InvisWall", true)
end

local function refreshEdgeRayCache()
    local map = getMap()
    local field = resolveActiveField(map)
    local wall = resolveActiveInvisWall(field)
    local include = field or map

    if edgeRayCache.map == map
        and edgeRayCache.field == field
        and edgeRayCache.invisWall == wall
        and edgeRayCache.params then
        return
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = include and {include} or {}
    params.IgnoreWater = true

    edgeRayCache.map = map
    edgeRayCache.field = field
    edgeRayCache.invisWall = wall
    edgeRayCache.params = params
    edgeRayCache.wallParams = nil
end

local function getEdgeRayParams()
    refreshEdgeRayCache()
    return edgeRayCache.params
end

local function getInvisWallParams()
    refreshEdgeRayCache()
    local wall = edgeRayCache.invisWall
    if not wall or not wall:IsDescendantOf(workspace) then
        edgeRayCache.invisWall = nil
        edgeRayCache.wallParams = nil
        return nil
    end
    if edgeRayCache.wallParams then
        return edgeRayCache.wallParams
    end
    local wallParams = RaycastParams.new()
    wallParams.FilterType = Enum.RaycastFilterType.Include
    wallParams.FilterDescendantsInstances = {wall}
    wallParams.IgnoreWater = true
    edgeRayCache.wallParams = wallParams
    return wallParams
end

local function invisWallHit(position, direction, distance)
    local dir = flat(direction)
    if dir.Magnitude < 0.05 then
        return nil
    end
    local params = getInvisWallParams()
    if not params then
        return nil
    end
    dir = dir.Unit
    local origin = Vector3.new(position.X, position.Y + 2.5, position.Z)
    return workspace:Raycast(origin, dir * distance, params)
end

local function floorRay(point, y)
    local map = getMap()
    if not map then
        return true
    end
    local params = getEdgeRayParams()
    if not params or #params.FilterDescendantsInstances == 0 then
        return false
    end
    local origin = Vector3.new(point.X, math.max(y + 12, point.Y + 10), point.Z)
    local direction = Vector3.new(0, -(SETTINGS.edgeRayHeight + SETTINGS.edgeRayDepth), 0)
    local hit = workspace:Raycast(origin, direction, params)
    return hit ~= nil and hit.Normal.Y >= 0.35
end

local function hasFloorAt(point, y)
    return floorRay(point, y)
end

local function getPlayfieldCenter()
    if safezone.a and safezone.b then
        return (safezone.a.center + safezone.b.center) * 0.5
    end
    if safezone.a then
        return safezone.a.center
    end
    if safezone.b then
        return safezone.b.center
    end
    return nil
end

local function groundSupportScore(position, direction, y)
    local dir = flat(direction)
    if dir.Magnitude < 0.05 then
        return 0
    end
    dir = dir.Unit
    local side = Vector3.new(-dir.Z, 0, dir.X)
    local score = 0
    if hasFloorAt(position + dir * 6, y) then score += 2 end
    if hasFloorAt(position + dir * 14, y) then score += 2 end
    if hasFloorAt(position + dir * 24, y) then score += 1 end
    if hasFloorAt(position + dir * 14 + side * 3, y) then score += 1 end
    if hasFloorAt(position + dir * 14 - side * 3, y) then score += 1 end
    return score
end

local function boundaryInwardDirection(position, y)
    local dirs = {
        Vector3.new(1, 0, 0),
        Vector3.new(-1, 0, 0),
        Vector3.new(0, 0, 1),
        Vector3.new(0, 0, -1),
    }
    local outward = Vector3.zero
    local missing = 0
    for _, dir in ipairs(dirs) do
        local wallHit = invisWallHit(position, dir, 9)
        if wallHit or not hasFloorAt(position + dir * 7, y) then
            outward += dir
            missing += 1
        end
    end
    if missing == 0 or outward.Magnitude < 0.05 then
        return Vector3.zero
    end
    local inward = flat(-outward)
    if inward.Magnitude < 0.05 then
        return Vector3.zero
    end
    inward = inward.Unit
    if groundSupportScore(position, inward, y) < 3 then
        return Vector3.zero
    end
    return inward
end

local function edgeDirectionClear(position, direction, y, distance)
    local dir = flat(direction)
    if dir.Magnitude < 0.05 then
        return false
    end
    dir = dir.Unit
    if invisWallHit(position, dir, math.max(8, distance)) then
        return false
    end
    local score = groundSupportScore(position, dir, y)
    if distance <= 14 then
        return score >= 4
    end
    return score >= 5
end

local function edgeRiskForDirection(position, direction, y)
    local dir = flat(direction)
    if dir.Magnitude < 0.05 then
        return true
    end
    dir = dir.Unit
    return not edgeDirectionClear(position, dir, y, SETTINGS.edgeLookAhead)
        or not edgeDirectionClear(position, dir, y, SETTINGS.edgeSecondLookAhead)
end

local function rotateEdge(dir, angle)
    local r = math.rad(angle)
    local c = math.cos(r)
    local s = math.sin(r)
    return Vector3.new(dir.X * c - dir.Z * s, 0, dir.X * s + dir.Z * c)
end

local function chooseEdgeDirection(position, desired, goal, y)
    local dir = flat(desired)
    if dir.Magnitude < 0.05 then
        return Vector3.zero, false
    end
    dir = dir.Unit

    local now = os.clock()
    if runtime.edgeCheckPosition and runtime.edgeCheckDirection.Magnitude > 0.05
        and now - runtime.edgeCheckAt < 0.055
        and flat(position - runtime.edgeCheckPosition).Magnitude < 2.5
        and runtime.edgeCheckDirection:Dot(dir) > 0.96
        and runtime.edgeCheckGoal.Magnitude > 0.05
        and flat(goal - runtime.edgeCheckGoal).Magnitude < 8 then
        return runtime.edgeDirection, runtime.edgeRisk
    end

    local boundary = boundaryInwardDirection(position, y)
    local desiredRisk = edgeRiskForDirection(position, dir, y)
    local nearBoundary = boundary.Magnitude > 0.05 and boundary:Dot(dir) < 0.35

    runtime.edgeCheckAt = now
    runtime.edgeCheckPosition = position
    runtime.edgeCheckDirection = dir
    runtime.edgeCheckGoal = flat(goal)

    if not desiredRisk and not nearBoundary then
        runtime.edgeDirection = dir
        runtime.edgeRisk = false
        return dir, false
    end

    local toGoal = flat(goal - position)
    if toGoal.Magnitude < 0.05 then
        toGoal = dir
    else
        toGoal = toGoal.Unit
    end

    local inward = boundary
    if inward.Magnitude < 0.05 then
        local center = getPlayfieldCenter()
        if center then
            inward = flat(center - position)
            if inward.Magnitude > 0.05 then
                inward = inward.Unit
            end
        end
    end

    local candidates = {}
    local function addCandidate(v)
        v = flat(v)
        if v.Magnitude < 0.05 then
            return
        end
        v = v.Unit
        for _, item in ipairs(candidates) do
            if item:Dot(v) > 0.985 then
                return
            end
        end
        candidates[#candidates + 1] = v
    end

    addCandidate(inward)
    addCandidate(toGoal)
    addCandidate(dir)
    local base = inward.Magnitude > 0.05 and inward or dir
    for _, angle in ipairs({-35, 35, -70, 70, 90, -90, 135, -135, 180}) do
        addCandidate(rotateEdge(base, angle))
    end

    local best = nil
    local bestScore = -math.huge
    for _, candidate in ipairs(candidates) do
        local support = groundSupportScore(position, candidate, y)
        if support >= 6 then
            local score = support * 4.5 + candidate:Dot(toGoal) * 5
            if inward.Magnitude > 0.05 then
                score += candidate:Dot(inward) * (nearBoundary and 10 or 5)
            end
            if candidate:Dot(dir) > 0 then
                score += 2
            end
            if score > bestScore then
                bestScore = score
                best = candidate
            end
        end
    end

    if best then
        runtime.edgeDirection = best
        runtime.edgeRisk = true
        runtime.edgeRecoveryAt = now
        return best, true
    end

    if inward.Magnitude > 0.05 then
        runtime.edgeDirection = inward
        runtime.edgeRisk = true
        runtime.edgeRecoveryAt = now
        return inward, true
    end

    runtime.edgeDirection = -dir
    runtime.edgeRisk = true
    runtime.edgeRecoveryAt = now
    return -dir, true
end

local function findZone(parent, names)
    for _, name in ipairs(names) do
        local direct = parent:FindFirstChild(name)
        if direct then
            return direct
        end
    end
    for _, obj in ipairs(parent:GetDescendants()) do
        local lower = obj.Name:lower()
        for _, name in ipairs(names) do
            if lower == name:lower() then
                return obj
            end
        end
    end
    return nil
end

local function getBounds(instance)
    if not instance then
        return nil
    end
    local minP = Vector3.new(math.huge, math.huge, math.huge)
    local maxP = Vector3.new(-math.huge, -math.huge, -math.huge)
    local found = false
    local function add(part)
        local p = part.Position
        local h = part.Size * 0.5
        minP = Vector3.new(
            math.min(minP.X, p.X - h.X),
            math.min(minP.Y, p.Y - h.Y),
            math.min(minP.Z, p.Z - h.Z)
        )
        maxP = Vector3.new(
            math.max(maxP.X, p.X + h.X),
            math.max(maxP.Y, p.Y + h.Y),
            math.max(maxP.Z, p.Z + h.Z)
        )
        found = true
    end
    if instance:IsA("BasePart") then
        add(instance)
    end
    for _, obj in ipairs(instance:GetDescendants()) do
        if obj:IsA("BasePart") then
            add(obj)
        end
    end
    if not found then
        return nil
    end
    return minP, maxP
end

local function buildZone(instance)
    local minP, maxP = getBounds(instance)
    if not minP then
        return nil
    end
    return {
        instance = instance,
        name = instance.Name,
        min = minP,
        max = maxP,
        center = (minP + maxP) * 0.5,
    }
end

local function refreshSafezones()
    local map = getMap()
    if safezone.cached and safezone.map == map
        and safezone.a and safezone.b
        and safezone.a.instance and safezone.a.instance.Parent
        and safezone.b.instance and safezone.b.instance.Parent then
        return
    end
    safezone.map = map
    safezone.a = nil
    safezone.b = nil
    safezone.cached = true
    local field = map and map:FindFirstChild("Field")
    if not field then
        return
    end
    local a = findZone(field, {"SafezoneASide", "SafeZoneASide"})
    local b = findZone(field, {"SafezoneBSide", "SafeZoneBSide"})
    safezone.a = buildZone(a)
    safezone.b = buildZone(b)
end

local function inZone(position, zone)
    if not zone then
        return false
    end
    return position.X >= zone.min.X
        and position.X <= zone.max.X
        and position.Z >= zone.min.Z
        and position.Z <= zone.max.Z
        and position.Y >= zone.min.Y - 8
        and position.Y <= zone.max.Y + 8
end

local function currentZone(position)
    if inZone(position, safezone.a) then
        return safezone.a
    end
    if inZone(position, safezone.b) then
        return safezone.b
    end
    return nil
end

local function zoneInwardDirection(zone, other)
    if not zone then
        return Vector3.zero
    end
    local delta = other and flat(zone.center - other.center) or Vector3.zero
    if delta.Magnitude > 0.05 then
        if math.abs(delta.X) >= math.abs(delta.Z) then
            return Vector3.new(delta.X >= 0 and 1 or -1, 0, 0)
        end
        return Vector3.new(0, 0, delta.Z >= 0 and 1 or -1)
    end
    if zone.instance and zone.instance:IsA("BasePart") then
        local look = flat(zone.instance.CFrame.LookVector)
        if look.Magnitude > 0.05 then
            if math.abs(look.X) >= math.abs(look.Z) then
                return Vector3.new(look.X >= 0 and 1 or -1, 0, 0)
            end
            return Vector3.new(0, 0, look.Z >= 0 and 1 or -1)
        end
    end
    return Vector3.zero
end

local function zoneAxisHalfExtent(zone, inward)
    if not zone then
        return 0
    end
    local size = zone.max - zone.min
    if math.abs(inward.X) >= math.abs(inward.Z) then
        return math.abs(size.X) * 0.5
    end
    return math.abs(size.Z) * 0.5
end

local function zoneDeepPoint(zone, other, y)
    if not zone then
        return nil
    end
    local inward = zoneInwardDirection(zone, other)
    local half = zoneAxisHalfExtent(zone, inward)
    local edgeMargin = math.min(SETTINGS.safezoneEdgeMargin, math.max(0, half - 0.75))
    local depth = math.min(math.max(0, half - edgeMargin), half * SETTINGS.safezoneDepthRatio)
    local xMargin = math.min(edgeMargin, math.max(0, (zone.max.X - zone.min.X) * 0.5 - 0.75))
    local zMargin = math.min(edgeMargin, math.max(0, (zone.max.Z - zone.min.Z) * 0.5 - 0.75))
    local ratios = {SETTINGS.safezoneDepthRatio, 0.46, 0.40, 0.34}
    for _, ratio in ipairs(ratios) do
        local candidateDepth = math.min(math.max(0, half - edgeMargin), half * ratio)
        local point = zone.center + inward * candidateDepth
        point = Vector3.new(
            math.clamp(point.X, zone.min.X + xMargin, zone.max.X - xMargin),
            y,
            math.clamp(point.Z, zone.min.Z + zMargin, zone.max.Z - zMargin)
        )
        if edgeDirectionClear(point, inward, y, 6) and edgeDirectionClear(point, -inward, y, 4) then
            return point
        end
    end
    local point = zone.center + inward * depth
    return Vector3.new(
        math.clamp(point.X, zone.min.X + xMargin, zone.max.X - xMargin),
        y,
        math.clamp(point.Z, zone.min.Z + zMargin, zone.max.Z - zMargin)
    )
end

local function inValidatedZone(position, zone, other)
    if not zone or not inZone(position, zone) then
        return false
    end
    local inward = zoneInwardDirection(zone, other)
    if inward.Magnitude < 0.05 then
        return false
    end
    local half = zoneAxisHalfExtent(zone, inward)
    local margin = math.min(SETTINGS.safezoneEdgeMargin, math.max(0, half - 0.75))
    local xOk = position.X >= zone.min.X + margin and position.X <= zone.max.X - margin
    local zOk = position.Z >= zone.min.Z + margin and position.Z <= zone.max.Z - margin
    if not xOk or not zOk then
        return false
    end
    local depth = flat(position - zone.center):Dot(inward)
    local required = math.min(math.max(0, half - margin), half * SETTINGS.safezoneValidationRatio)
    return depth >= required and hasFloorAt(position, position.Y)
end

local function zoneCenter(zone, y)
    if not zone then
        return nil
    end
    return Vector3.new(zone.center.X, y, zone.center.Z)
end

local function detectRoundStartZone(position, a, b)
    local inA = inZone(position, a)
    local inB = inZone(position, b)
    if inA and not inB then
        return a
    end
    if inB and not inA then
        return b
    end
    local da = flat(position - a.center).Magnitude
    local db = flat(position - b.center).Magnitude
    return da <= db and a or b
end

local function beginRunnerRound(position)
    refreshSafezones()
    local a = safezone.a
    local b = safezone.b
    if not a or not b then
        runtime.routeActive = false
        runtime.routeComplete = false
        runtime.routeStartSide = nil
        runtime.routeTargetSide = nil
        runtime.routeCompletePosition = nil
        runtime.routeCompleteAt = -math.huge
        runtime.goalSide = nil
        runtime.goal = nil
        return nil, nil
    end

    local start = detectRoundStartZone(position, a, b)
    local target = start == a and b or a

    runtime.routeActive = true
    runtime.routeComplete = false
    runtime.routeStartSide = start.name
    runtime.routeTargetSide = target.name
    runtime.routeCompletePosition = nil
    runtime.routeCompleteAt = -math.huge
    runtime.goalSide = target.name
    runtime.goal = zoneDeepPoint(target, start, position.Y) or zoneCenter(target, position.Y)
    runtime.safeCheckAt = -math.huge
    runtime.safeCheckPosition = nil
    return runtime.goal, target
end

local function chooseSafeGoal(position)
    refreshSafezones()
    local a = safezone.a
    local b = safezone.b
    if not a or not b then
        runtime.goal = nil
        runtime.goalSide = nil
        runtime.routeActive = false
        runtime.routeComplete = false
        runtime.routeStartSide = nil
        runtime.routeTargetSide = nil
        runtime.routeCompletePosition = nil
        runtime.routeCompleteAt = -math.huge
        return nil, nil
    end

    if not runtime.routeActive or not runtime.routeTargetSide then
        return beginRunnerRound(position)
    end

    if runtime.routeComplete then
        return nil, nil
    end

    local now = os.clock()
    if not runtime.safeCheckPosition
        or now - runtime.safeCheckAt >= 0.08
        or flat(position - runtime.safeCheckPosition).Magnitude >= 2.0 then
        runtime.safeCheckAt = now
        runtime.safeCheckPosition = position
        runtime.safeCheckA = inValidatedZone(position, a, b)
        runtime.safeCheckB = inValidatedZone(position, b, a)
    end

    local target = runtime.routeTargetSide == a.name and a or b
    local other = target == a and b or a

    if (target == a and runtime.safeCheckA) or (target == b and runtime.safeCheckB) then
        runtime.routeComplete = true
        runtime.routeCompletePosition = position
        runtime.routeCompleteAt = now
        runtime.goal = nil
        runtime.goalSide = target.name
        return nil, target
    end

    runtime.goalSide = target.name
    -- Always aim deep into target zone (prevents mid-map floating goal)
    local deep = zoneDeepPoint(target, other, position.Y) or zoneCenter(target, position.Y)
    if deep then
        runtime.goal = Vector3.new(deep.X, position.Y, deep.Z)
    elseif runtime.goal then
        runtime.goal = Vector3.new(runtime.goal.X, position.Y, runtime.goal.Z)
    end

    return runtime.goal, target
end

local function getSafeFallback(position)
    refreshSafezones()
    local a = safezone.a
    local b = safezone.b
    if not a or not b then
        return nil
    end
    local target
    if runtime.routeTargetSide == a.name then
        target = a
    elseif runtime.routeTargetSide == b.name then
        target = b
    elseif runtime.goalSide == a.name then
        target = a
    elseif runtime.goalSide == b.name then
        target = b
    elseif inZone(position, a) and not inZone(position, b) then
        target = b
    elseif inZone(position, b) and not inZone(position, a) then
        target = a
    else
        target = b
    end
    return zoneDeepPoint(target, target == a and b or a, position.Y) or zoneCenter(target, position.Y)
end

local function isGemObject(obj)
    local name = obj.Name:lower()
    return obj:IsA("BasePart") and (
        name:sub(1, 4) == "gem_"
        or name == "gem"
        or name == "gems"
        or name:find("gempickup", 1, true) ~= nil
    )
end

local function refreshGems(now, position)
    if now - runtime.gemScanAt < SETTINGS.gemScanInterval then
        return
    end
    runtime.gemScanAt = now
    local folder = workspace:FindFirstChild("LocalRunnerGems")
    local best, bestDistance
    if folder then
        for _, obj in ipairs(folder:GetChildren()) do
            if isGemObject(obj) and obj.Parent then
                local d = flat(obj.Position - position).Magnitude
                local ignored = runtime.gemIgnored[obj]
                if d <= SETTINGS.gemMaxDistance and (not ignored or now >= ignored) then
                    if not bestDistance or d < bestDistance then
                        best = obj
                        bestDistance = d
                    end
                end
            end
        end
    end
    if not best then
        local generic = workspace:FindFirstChild("Gems") or workspace:FindFirstChild("Gem")
        if generic then
            for _, obj in ipairs(generic:GetDescendants()) do
                if isGemObject(obj) and obj.Parent then
                    local d = flat(obj.Position - position).Magnitude
                    local ignored = runtime.gemIgnored[obj]
                    if d <= SETTINGS.gemMaxDistance and (not ignored or now >= ignored) then
                        if not bestDistance or d < bestDistance then
                            best = obj
                            bestDistance = d
                        end
                    end
                end
            end
        end
    end
    runtime.gemTarget = best
end

local function findDownedPlayer(position)
    local best, bestDistance
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Parent then
            local c = player.Character
            local root = c and c:FindFirstChild("HumanoidRootPart")
            if root and c:GetAttribute("RescueAvailable") == true and c:GetAttribute("Ragdolled") == true then
                local helper = c:GetAttribute("RescueHelperId")
                if helper == nil or helper == LocalPlayer.UserId then
                    local d = flat(root.Position - position).Magnitude
                    if d <= SETTINGS.reviveMaxDistance and (not bestDistance or d < bestDistance) then
                        best = player
                        bestDistance = d
                    end
                end
            end
        end
    end
    return best
end

local function cancelRevive()
    if runtime.reviveTarget and runtime.reviveStarted then
        pcall(function()
            RescueEvent:FireServer("Cancel", runtime.reviveTarget.UserId)
        end)
    end
    runtime.reviveTarget = nil
    runtime.reviveStarted = false
    runtime.reviveStartAt = 0
end

local function hasReviveLineOfSight(target)
    local myRoot = getRoot()
    local targetRoot = target and getRoot(target)
    if not myRoot or not targetRoot then
        return false
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {myRoot.Parent, targetRoot.Parent}
    params.RespectCanCollide = true
    local ok, result = pcall(function()
        return workspace:Raycast(myRoot.Position, targetRoot.Position - myRoot.Position, params)
    end)
    return ok and result == nil
end

local function updateRevive(now, position)
    if not SETTINGS.autoRevive then
        cancelRevive()
        return nil
    end
    local target = runtime.reviveTarget
    local root = target and getRoot(target)
    if not target or not target.Parent or not root or target.Character:GetAttribute("RescueAvailable") ~= true or target.Character:GetAttribute("Ragdolled") ~= true then
        cancelRevive()
        target = nil
    end
    if not target then
        target = findDownedPlayer(position)
        if not target then
            return nil
        end
        runtime.reviveTarget = target
    end
    root = getRoot(target)
    if not root then
        cancelRevive()
        return nil
    end
    runtime.goalMode = "Revive"
    local distance = flat(root.Position - position).Magnitude
    if distance > math.max(RESCUE_RANGE, SETTINGS.reviveMaxDistance) then
        cancelRevive()
        return nil
    end
    if distance <= RESCUE_RANGE then
        if not runtime.reviveStarted and now < runtime.reviveStartAt then
            return root.Position
        end
        if hasReviveLineOfSight(target) then
            if not runtime.reviveStarted then
                runtime.reviveStarted = true
                runtime.reviveStartAt = now
                pcall(function()
                    RescueEvent:FireServer("Begin", target.UserId)
                end)
            elseif now - runtime.reviveStartAt >= RESCUE_HOLD then
                pcall(function()
                    RescueEvent:FireServer("Finish", target.UserId)
                end)
                runtime.reviveStarted = false
                runtime.reviveStartAt = now + RESCUE_FINISH_GRACE + 0.5
            end
        end
    else
        if runtime.reviveStarted then
            cancelRevive()
        end
    end
    return root.Position
end

local function refreshCatchers(now)
    if now - runtime.catcherCacheAt < 0.12 then
        return
    end
    runtime.catcherCacheAt = now
    local list = runtime.catchers
    table.clear(list)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Parent and player:GetAttribute("GameRole") == "Catcher" and player:GetAttribute("RunState") == "Active" then
            local c = player.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if h and h.Health > 0 and r and c:GetAttribute("Ragdolled") ~= true and c:GetAttribute("MovementLocked") ~= true then
                list[#list + 1] = player
            end
        end
    end
end

local function updateThreats(now, position)
    if now - runtime.threatAt < 0.045 then
        return runtime.threats
    end
    runtime.threatAt = now
    table.clear(runtime.threats)
    local runRoot = getRoot()
    local runVelocity = runRoot and flat(runRoot.AssemblyLinearVelocity) or Vector3.zero
    local runSpeed = math.max(getRunnerSpeed(), 1)
    if runVelocity.Magnitude < 3 and runtime.path.Magnitude > 0.05 then
        runVelocity = runtime.path.Unit * runSpeed
    end

    local nowServer = 0
    pcall(function()
        nowServer = workspace:GetServerTimeNow()
    end)

    for _, player in ipairs(runtime.catchers) do
        local root = getRoot(player)
        if root then
            local current = flat(root.Position)
            local offset = current - position
            local distance = offset.Magnitude
            if distance <= 105 then
                local velocity = flat(root.AssemblyLinearVelocity)
                local history = runtime.threatHistory[player]
                if not history then
                    history = {position = current, velocity = velocity, time = now}
                    runtime.threatHistory[player] = history
                end
                local historyDt = now - history.time
                local acceleration = Vector3.zero
                if historyDt > 0.025 and historyDt < 0.25 then
                    acceleration = (velocity - history.velocity) / historyDt
                    if acceleration.Magnitude > 70 then
                        acceleration = acceleration.Unit * 70
                    end
                end
                history.position = current
                history.velocity = velocity
                history.time = now

                local relative = current - position
                local relativeVelocity = velocity - runVelocity
                local relSpeedSq = relativeVelocity:Dot(relativeVelocity)
                local closestTime = 0
                if relSpeedSq > 0.25 then
                    closestTime = math.clamp(-relative:Dot(relativeVelocity) / relSpeedSq, 0, 1.8)
                end

                local prediction = math.clamp(SETTINGS.predictionTime + runtime.ping * 1.05, 0.32, 1.35)
                local velocityFactor = math.clamp(velocity.Magnitude / math.max(runSpeed, 1), 0.65, 1.25)
                prediction = math.clamp(prediction * velocityFactor, 0.28, 1.15)
                local character = player.Character
                local tackle = character and character:GetAttribute("TackleActive") == true
                local tackleDirection = character and character:GetAttribute("TackleDirection")
                if typeof(tackleDirection) ~= "Vector3" then
                    tackleDirection = Vector3.zero
                end
                tackleDirection = flat(tackleDirection)
                if tackleDirection.Magnitude < 0.05 then
                    tackleDirection = velocity
                end
                if tackleDirection.Magnitude < 0.05 then
                    tackleDirection = flat(root.CFrame.LookVector)
                end
                if tackleDirection.Magnitude > 0.05 then
                    tackleDirection = tackleDirection.Unit
                end

                if tackle then
                    prediction = math.min(1.8, prediction + 0.32)
                end

                local relativeFuture = relative + relativeVelocity * prediction + acceleration * (0.5 * prediction * prediction)
                local futureDistance = relativeFuture.Magnitude

                local danger = math.max(8, tonumber(ContactCatchConfig.MinForward) or 0)
                    + math.max(0, tonumber(ContactCatchConfig.HandRadius) or 0)
                    + math.max(0, tonumber(ContactCatchConfig.ContactPadding) or 0)
                    + math.max(0, tonumber(ContactCatchConfig.RunnerRadius) or 0)
                if tackle then
                    local reach = tonumber(character:GetAttribute("TackleReach")) or 0
                    danger += 8 + math.min(reach, 8)
                elseif velocity.Magnitude > runSpeed * 0.8 then
                    danger += 2
                end

                local closing = 0
                if distance > 0.05 then
                    closing = math.max(0, velocity:Dot(-offset.Unit))
                end
                local timeToDanger = math.huge
                if closing > 0.5 then
                    timeToDanger = math.max(0, (distance - danger) / closing)
                elseif distance <= danger then
                    timeToDanger = 0
                end

                local interceptTime = math.min(closestTime, prediction)
                if timeToDanger < interceptTime then
                    interceptTime = timeToDanger
                end

                local interceptCatcher = current + velocity * interceptTime + acceleration * (0.5 * interceptTime * interceptTime)
                local interceptRunner = position + runVelocity * interceptTime
                local interceptGap = flat(interceptCatcher - interceptRunner).Magnitude
                local predicted = current + velocity * prediction + acceleration * (0.5 * prediction * prediction)

                if tackle and tackleDirection.Magnitude > 0.05 then
                    local duration = tonumber(character:GetAttribute("TackleDuration")) or 0.45
                    local started = tonumber(character:GetAttribute("TackleStartedAt")) or 0
                    local elapsed = nowServer > 0 and math.max(0, nowServer - started) or 0
                    local activeTime = math.clamp(duration - elapsed, 0, prediction)
                    local dashSpeed = math.max(velocity.Magnitude, runSpeed * 2.2)
                    local tackleTravel = math.min(dashSpeed * activeTime, danger + 18)
                    predicted = current + tackleDirection * tackleTravel
                    local tackleTime = math.min(interceptTime, activeTime)
                    interceptCatcher = current + tackleDirection * math.min(dashSpeed * tackleTime, danger + 18)
                    interceptGap = flat(interceptCatcher - interceptRunner).Magnitude
                end

                local collisionRisk = timeToDanger <= math.min(prediction + 0.04, 0.72)
                    or interceptGap <= danger * 1.35
                    or (tackle and interceptGap <= danger * 2.15)
                local preTackle = closing >= math.max(6.5, runSpeed * 0.34) and distance <= 50
                runtime.threats[#runtime.threats + 1] = {
                    player = player,
                    root = root,
                    position = current,
                    velocity = velocity,
                    acceleration = acceleration,
                    distance = distance,
                    closing = closing,
                    predicted = predicted,
                    intercept = interceptCatcher,
                    interceptRunner = interceptRunner,
                    interceptTime = math.max(0, interceptTime),
                    interceptGap = interceptGap,
                    danger = danger,
                    tackle = tackle,
                    collisionRisk = collisionRisk,
                    preTackle = preTackle,
                    timeToDanger = timeToDanger,
                }
            end
        end
    end

    table.sort(runtime.threats, function(a, b)
        if a.collisionRisk ~= b.collisionRisk then
            return a.collisionRisk
        end
        if a.timeToDanger ~= b.timeToDanger then
            return a.timeToDanger < b.timeToDanger
        end
        if a.tackle ~= b.tackle then
            return a.tackle
        end
        if a.interceptGap ~= b.interceptGap then
            return a.interceptGap < b.interceptGap
        end
        return a.distance < b.distance
    end)

    for player, history in pairs(runtime.threatHistory) do
        if not player.Parent or now - history.time > 1.2 then
            runtime.threatHistory[player] = nil
        end
    end
    return runtime.threats
end

local function rotate(dir, angle)
    local r = math.rad(angle)
    local c = math.cos(r)
    local s = math.sin(r)
    return Vector3.new(dir.X * c - dir.Z * s, 0, dir.X * s + dir.Z * c)
end

local function routeClear(position, direction, threats)
    if direction.Magnitude < 0.05 then
        return -math.huge
    end
    local dir = direction.Unit
    local speed = math.max(getRunnerSpeed(), 1)
    local clearance = math.huge
    local samples = {0.10, 0.22, 0.36, 0.52, 0.70, 0.90}
    for _, t in ipairs(samples) do
        local runner = position + dir * speed * t
        for _, threat in ipairs(threats) do
            local catchPos
            if threat.tackle and flat(threat.intercept - threat.position).Magnitude > 0.05 then
                local tackleDir = flat(threat.intercept - threat.position).Unit
                local tackleTime = math.min(t, math.max(threat.interceptTime, 0.12))
                local tackleSpeed = math.max(threat.velocity.Magnitude, speed * 2.2)
                catchPos = threat.position + tackleDir * math.min(tackleSpeed * tackleTime, threat.danger + 18)
            else
                catchPos = threat.position + threat.velocity * t + threat.acceleration * (0.5 * t * t)
            end
            local safe = flat(runner - catchPos).Magnitude - threat.danger
            if safe < clearance then
                clearance = safe
            end
        end
    end
    return clearance
end

local function addDirection(list, direction)
    direction = flat(direction)
    if direction.Magnitude < 0.05 then
        return
    end
    direction = direction.Unit
    for _, item in ipairs(list) do
        if item:Dot(direction) > 0.985 then
            return
        end
    end
    list[#list + 1] = direction
end

local function corridorAxes(position, goal)
    refreshSafezones()
    local a = safezone.a
    local b = safezone.b
    if not a or not b then
        return nil, nil, nil
    end
    local axis = flat(b.center - a.center)
    if axis.Magnitude < 0.05 then
        return nil, nil, nil
    end
    if math.abs(axis.X) >= math.abs(axis.Z) then
        axis = Vector3.new(axis.X >= 0 and 1 or -1, 0, 0)
    else
        axis = Vector3.new(0, 0, axis.Z >= 0 and 1 or -1)
    end
    local toGoal = flat(goal - position)
    if toGoal.Magnitude > 0.05 and axis:Dot(toGoal) < 0 then
        axis = -axis
    end
    local lateral = Vector3.new(-axis.Z, 0, axis.X)
    local center = (a.center + b.center) * 0.5
    return axis, lateral, center
end

local function clearCorridorLock()
    runtime.corridorActive = false
    runtime.corridorGoal = Vector3.zero
    runtime.corridorCenter = Vector3.zero
    runtime.corridorAxis = Vector3.zero
    runtime.corridorGapWidth = 0
    runtime.corridorStartedAt = -math.huge
end

local function findCorridorGoal(position, goal, threats, now)
    if not SETTINGS.corridorEnabled or #threats < 2 then
        clearCorridorLock()
        return nil
    end

    local axis, lateral, center = corridorAxes(position, goal)
    if not axis then
        clearCorridorLock()
        return nil
    end

    local forwardDistance = (center - position):Dot(axis)
    if forwardDistance < -12 or forwardDistance > SETTINGS.corridorApproachDistance then
        clearCorridorLock()
        return nil
    end

    local lineLat = center:Dot(lateral)
    local blockers = {}
    for _, threat in ipairs(threats) do
        local longitudinal = math.abs((threat.position - center):Dot(axis))
        local lateralPos = (threat.position - center):Dot(lateral)
        if longitudinal <= SETTINGS.corridorCenterRange and threat.distance <= 100 then
            blockers[#blockers + 1] = {
                threat = threat,
                lateral = lateralPos,
                buffer = math.clamp(threat.danger * 0.38, 2.25, 5.25),
            }
        end
    end
    if #blockers < 2 then
        if runtime.corridorActive and now - runtime.corridorStartedAt <= SETTINGS.corridorLockTime then
            return runtime.corridorGoal
        end
        clearCorridorLock()
        return nil
    end

    table.sort(blockers, function(x, y)
        return x.lateral < y.lateral
    end)

    local bestCenter = nil
    local bestWidth = -math.huge
    local bestScore = -math.huge
    local low = math.huge
    local high = -math.huge
    for _, item in ipairs(blockers) do
        low = math.min(low, item.lateral - item.buffer)
        high = math.max(high, item.lateral + item.buffer)
    end

    local gaps = {}
    for i = 1, #blockers - 1 do
        local left = blockers[i].lateral + blockers[i].buffer
        local right = blockers[i + 1].lateral - blockers[i + 1].buffer
        if right > left then
            gaps[#gaps + 1] = {left = left, right = right, center = (left + right) * 0.5}
        end
    end

    local lateralMin = math.min(low - 9, lineLat - 28)
    local lateralMax = math.max(high + 9, lineLat + 28)
    if blockers[1].lateral - blockers[1].buffer > lateralMin then
        gaps[#gaps + 1] = {
            left = lateralMin,
            right = blockers[1].lateral - blockers[1].buffer,
            center = (lateralMin + blockers[1].lateral - blockers[1].buffer) * 0.5,
        }
    end
    if blockers[#blockers].lateral + blockers[#blockers].buffer < lateralMax then
        gaps[#gaps + 1] = {
            left = blockers[#blockers].lateral + blockers[#blockers].buffer,
            right = lateralMax,
            center = (blockers[#blockers].lateral + blockers[#blockers].buffer + lateralMax) * 0.5,
        }
    end

    for _, gap in ipairs(gaps) do
        local width = gap.right - gap.left
        if width >= SETTINGS.corridorMinWidth then
            local lateralOffset = gap.center - lineLat
            local linePoint = center + lateral * lateralOffset
            local aheadPoint = linePoint + axis * SETTINGS.corridorPassDistance
            local entryPoint = linePoint - axis * math.min(12, math.max(6, forwardDistance * 0.15))
            local entryClear = routeClear(position, flat(entryPoint - position), threats)
            local passClear = routeClear(position, flat(aheadPoint - position), threats)
            local edgeSafe = edgeDirectionClear(linePoint - axis * 4, axis, position.Y, 8)
            local centrality = 1 - math.min(math.abs(lateralOffset) / 28, 1)
            local score = width * 2.8 + centrality * 6 + math.min(passClear, 15) * 1.4 + math.min(entryClear, 10)
            if edgeSafe then
                score += 4
            else
                score -= 6
            end
            if passClear < -1.5 or entryClear < -1.5 then
                score -= 20
            end
            if score > bestScore then
                bestScore = score
                bestCenter = gap.center
                bestWidth = width
            end
        end
    end

    if not bestCenter then
        if runtime.corridorActive and now - runtime.corridorStartedAt <= SETTINGS.corridorLockTime then
            local lockedProgress = (position - runtime.corridorCenter):Dot(runtime.corridorAxis)
            if lockedProgress > -8 and lockedProgress < SETTINGS.corridorPassDistance + 10 then
                return runtime.corridorGoal
            end
        end
        clearCorridorLock()
        return nil
    end

    if runtime.corridorActive then
        local sameAxis = runtime.corridorAxis:Dot(axis) > 0.98
        local sameCenter = math.abs((runtime.corridorCenter - center):Dot(lateral) - (bestCenter - lineLat)) <= 5
        local progress = (position - runtime.corridorCenter):Dot(runtime.corridorAxis)
        if sameAxis and sameCenter and progress > -10 and progress < SETTINGS.corridorPassDistance + 12 then
            return runtime.corridorGoal
        end
    end

    local gapOffset = bestCenter - lineLat
    local linePoint = center + lateral * gapOffset
    local passPoint = linePoint + axis * SETTINGS.corridorPassDistance
    runtime.corridorActive = true
    runtime.corridorGoal = Vector3.new(passPoint.X, position.Y, passPoint.Z)
    runtime.corridorCenter = linePoint
    runtime.corridorAxis = axis
    runtime.corridorGapWidth = bestWidth
    runtime.corridorStartedAt = now
    return runtime.corridorGoal
end

local function corridorDirection(position, goal, threats)
    local desired = flat(goal - position)
    if desired.Magnitude < 0.05 then
        return Vector3.zero
    end
    desired = desired.Unit
    local candidates = {}
    if runtime.sideGapDirection.Magnitude > 0.05 and os.clock() < runtime.sideGapUntil then
        addDirection(candidates, runtime.sideGapDirection)
    end
    addDirection(candidates, desired)
    for _, angle in ipairs({12, -12, 24, -24, 38, -38, 52, -52, 70, -70, 90, -90}) do
        addDirection(candidates, rotate(desired, angle))
    end
    local best = desired
    local bestScore = -math.huge
    for _, candidate in ipairs(candidates) do
        local progress = candidate:Dot(desired)
        if progress >= -0.05 then
            local clearance = routeClear(position, candidate, threats)
            local score = progress * 8 + math.min(clearance, 16) * 2.2
            if clearance < 0 then
                score -= math.abs(clearance) * 16
            elseif clearance < 4 then
                score -= (4 - clearance) * 7
            end
            if score > bestScore then
                bestScore = score
                best = candidate
            end
        end
    end
    return best.Unit
end

local function chooseSideGapDirection(position, desired, threats)
    if not SETTINGS.sideGapEnabled or #threats == 0 then
        return nil, nil, -math.huge
    end
    local front = flat(desired)
    if front.Magnitude < 0.05 then
        return nil, nil, -math.huge
    end
    front = front.Unit
    local lateral = Vector3.new(-front.Z, 0, front.X)

    local nearest = nil
    local nearestDistance = math.huge
    for _, threat in ipairs(threats) do
        local rel = flat(threat.predicted - position)
        if rel.Magnitude > 0.05 then
            local forward = rel:Dot(front)
            local lateralOffset = math.abs(rel:Dot(lateral))
            if forward > 0 and forward <= 34 and lateralOffset <= 16 and threat.distance < nearestDistance then
                nearest = threat
                nearestDistance = threat.distance
            end
        end
    end
    if not nearest then
        return nil, nil, -math.huge
    end

    local rel = flat(nearest.predicted - position)
    local forwardGap = rel:Dot(front)
    local lateralOffset = rel:Dot(lateral)
    local frontBlocked = forwardGap > 0 and forwardGap < math.max(12, nearest.danger * 2.2)
        and math.abs(lateralOffset) < 13
    if not frontBlocked then
        return nil, nil, -math.huge
    end

    local candidates = {}
    for _, angle in ipairs(SETTINGS.sideGapAngles) do
        local rad = math.rad(angle)
        local c = math.cos(rad)
        local sn = math.sin(rad)
        local leftDir = (front * c + lateral * sn)
        local rightDir = (front * c - lateral * sn)
        candidates[#candidates + 1] = {dir = leftDir.Unit, side = "left"}
        candidates[#candidates + 1] = {dir = rightDir.Unit, side = "right"}
    end

    local best, bestScore, bestSide = nil, -math.huge, nil
    for _, item in ipairs(candidates) do
        local candidate = item.dir
        local clearance = routeClear(position, candidate, threats)
        local support = groundSupportScore(position, candidate, position.Y)
        local wallBlocked = invisWallHit(position, candidate, 16) ~= nil
        if not wallBlocked and support >= 3 and clearance >= -1 then
            local forwardProgress = candidate:Dot(front)
            local sideProgress = math.abs(candidate:Dot(lateral))
            local score = forwardProgress * SETTINGS.sideGapForwardBias
                + sideProgress * 7
                + math.min(clearance, 14) * 3.2
                + support * 1.4
            local towardCatcher = rel:Dot(lateral)
            local away = item.side == "left" and -towardCatcher or towardCatcher
            score += math.clamp(away / 10, -1, 1) * 4
            if clearance >= SETTINGS.sideGapMinClearance then
                score += 5
            end
            if score > bestScore then
                best = candidate
                bestScore = score
                bestSide = item.side
            end
        end
    end

    if best then
        return best, bestSide, bestScore
    end
    return nil, nil, -math.huge
end

local function chooseRunnerDirection(position, goal, threats)
    local desired = flat(goal - position)
    if desired.Magnitude < 0.05 then
        return Vector3.zero
    end
    desired = desired.Unit

    -- Auto Dodge steer: catcher inside trigger range → bias away while still crossing
    if SETTINGS.lethalCircle and runtime.lethalHit and runtime.lethalDir.Magnitude > 0.05 then
        local away = runtime.lethalDir
        local blend = (desired * 0.35 + away * 0.65)
        if blend.Magnitude > 0.05 then
            desired = blend.Unit
        end
    end

    local sideGap, sideName = chooseSideGapDirection(position, desired, threats)
    if sideGap then
        runtime.sideGapDirection = sideGap
        runtime.sideGapUntil = os.clock() + SETTINGS.sideGapCommitTime
        runtime.sideGapReason = "front-blocked:" .. tostring(sideName)
        return sideGap
    elseif runtime.sideGapDirection.Magnitude > 0.05 and os.clock() < runtime.sideGapUntil then
        local clear = routeClear(position, runtime.sideGapDirection, threats)
        if clear >= 0 and not invisWallHit(position, runtime.sideGapDirection, 14) then
            return runtime.sideGapDirection
        end
    else
        runtime.sideGapDirection = Vector3.zero
        runtime.sideGapReason = ""
    end

    if not SETTINGS.avoidCatchers or #threats == 0 then
        runtime.sideGapDirection = Vector3.zero
        runtime.sideGapUntil = -math.huge
        runtime.sideGapReason = ""
        return desired
    end

    local candidates = {}
    addDirection(candidates, desired)

    for _, angle in ipairs({
        8, -8, 16, -16, 24, -24, 32, -32, 40, -40, 52, -52, 64, -64, 78, -78, 90, -90, 105, -105, 120, -120
    }) do
        addDirection(candidates, rotate(desired, angle))
    end

    local blocker = threats[1]
    local nearestScore = math.huge
    local nearestThreat = threats[1]
    for _, threat in ipairs(threats) do
        local toThreat = flat(threat.position - position)
        local ahead = toThreat:Dot(desired)
        local distance = toThreat.Magnitude
        if distance < (nearestThreat and nearestThreat.distance or math.huge) then
            nearestThreat = threat
        end
        if ahead > -2 and distance < nearestScore then
            nearestScore = distance
            blocker = threat
        end
    end

    if blocker then
        local toBlocker = flat(blocker.position - position)
        if toBlocker.Magnitude > 0.05 then
            local lateral = Vector3.new(-desired.Z, 0, desired.X)
            local side = toBlocker:Dot(lateral) >= 0 and -1 or 1
            addDirection(candidates, (desired + lateral * side * 0.55).Unit)
            addDirection(candidates, (desired + lateral * side * 0.95).Unit)
            addDirection(candidates, (desired + lateral * side * 1.35).Unit)
            addDirection(candidates, (desired - lateral * side * 0.55).Unit)
            addDirection(candidates, (desired - lateral * side * 0.95).Unit)
            -- Hard flee opposite of tackle intercept
            local away = flat(position - (blocker.intercept or blocker.predicted or blocker.position))
            if away.Magnitude > 0.05 then
                addDirection(candidates, away.Unit)
                addDirection(candidates, (away.Unit * 0.7 + desired * 0.3).Unit)
                addDirection(candidates, (away.Unit * 0.55 + lateral * side * 0.45).Unit)
            end
        end
    end

    -- Juke: sharp lateral when a catcher is closing fast
    if SETTINGS.jukeEnabled and nearestThreat and nearestThreat.distance <= (SETTINGS.jukeDistance or 14) then
        local lat = Vector3.new(-desired.Z, 0, desired.X)
        if lat.Magnitude > 0.05 then
            local side = 1
            local toN = flat(nearestThreat.position - position)
            if toN.Magnitude > 0.05 and toN:Dot(lat) >= 0 then
                side = -1
            end
            addDirection(candidates, (desired * 0.25 + lat * side).Unit)
            addDirection(candidates, (desired * 0.1 + lat * side).Unit)
            addDirection(candidates, (lat * side).Unit)
        end
    end

    if runtime.stuck then
        local lateral = Vector3.new(-desired.Z, 0, desired.X)
        addDirection(candidates, lateral)
        addDirection(candidates, -lateral)
        local center = getPlayfieldCenter()
        if center then
            addDirection(candidates, flat(center - position))
        end
    end

    local best = desired
    local bestScore = -math.huge
    local emergency = false
    local purePanic = false
    for _, threat in ipairs(threats) do
        if threat.collisionRisk or threat.tackle then
            emergency = true
            if threat.distance <= 10 or (threat.timeToDanger or 99) <= 0.35 then
                purePanic = true
            end
        elseif threat.preTackle and threat.closing and threat.closing > 0 and threat.distance <= 16 then
            emergency = true
        end
    end

    local minProg = purePanic and -0.15 or (emergency and 0.08 or (SETTINGS.minProgress or 0.22))

    -- Anti-dance: keep last committed direction briefly
    local nowClock = os.clock()
    if runtime.lastCommitDir.Magnitude > 0.05 and nowClock < (runtime.commitUntil or 0) then
        local keep = runtime.lastCommitDir
        local keepClear = routeClear(position, keep, threats)
        local keepProg = keep:Dot(desired)
        if keepClear >= -1 and keepProg >= minProg - 0.05 and not invisWallHit(position, keep, 14) then
            return keep
        end
    end

    for _, candidate in ipairs(candidates) do
        local progress = candidate:Dot(desired)
        local clearance = routeClear(position, candidate, threats)
        local wallBlocked = invisWallHit(position, candidate, 18) ~= nil
        if wallBlocked then
            continue
        end

        -- Never go mostly backward unless pure panic
        if progress < minProg then
            continue
        end

        -- GOD-TIER bias: always prefer paths that finish the cross
        local score = progress * 26
        score += math.min(clearance, 24) * 2.5 * SETTINGS.avoidStrength

        if clearance < 0 then
            score -= math.abs(clearance) * 20 * SETTINGS.avoidStrength
        elseif clearance < 6 then
            score -= (6 - clearance) * 5 * SETTINGS.avoidStrength
        end

        if progress > 0.5 then
            score += 12
        elseif progress > 0.35 then
            score += 8
        end
        if progress > 0.2 and math.abs(candidate:Dot(desired)) < 0.97 then
            score += math.min(math.max(clearance, 0), 10) * 1.1
        end

        -- Extra: punish near-wall slides that don't advance
        if progress < 0.4 and clearance < 3 then
            score -= 10
        end

        for _, threat in ipairs(threats) do
            local away = flat(position - threat.intercept)
            if away.Magnitude > 0.05 then
                local urgency = math.clamp(
                    1 - math.min(
                        threat.interceptGap,
                        threat.timeToDanger * math.max(threat.closing, 1)
                    ) / math.max(threat.danger * 3, 1),
                    0,
                    1
                )
                local weight = (threat.collisionRisk and 18 or 6.0) * SETTINGS.avoidStrength
                if threat.tackle then
                    weight *= 1.7
                end
                if threat.distance and threat.distance <= 14 then
                    weight *= 1.35
                end
                score += candidate:Dot(away.Unit) * urgency * weight
            end
        end

        if runtime.edgeRisk then
            local inward = runtime.edgeDirection
            if inward.Magnitude > 0.05 then
                score += candidate:Dot(inward.Unit) * 7
            end
        end

        if score > bestScore then
            bestScore = score
            best = candidate
        end
    end

    if best.Magnitude < 0.05 then
        best = desired
    else
        best = best.Unit
    end

    -- Commit direction to stop left/right dancing
    local nowClock = os.clock()
    if runtime.lastCommitDir.Magnitude > 0.05 then
        local flip = runtime.lastCommitDir:Dot(best)
        if flip < 0.15 then
            if nowClock - (runtime.lastFlipAt or 0) < (SETTINGS.antiDanceWindow or 0.35) then
                runtime.flipCount = (runtime.flipCount or 0) + 1
            else
                runtime.flipCount = 1
            end
            runtime.lastFlipAt = nowClock
            if runtime.flipCount >= 2 then
                -- force keep previous heading with slight goal blend
                local blended = (runtime.lastCommitDir * 0.7 + desired * 0.3)
                if blended.Magnitude > 0.05 then
                    best = blended.Unit
                else
                    best = runtime.lastCommitDir
                end
                runtime.commitUntil = nowClock + (SETTINGS.crossCommitTime or 0.55)
            end
        else
            runtime.flipCount = 0
        end
    end

    runtime.lastCommitDir = best
    runtime.commitUntil = math.max(runtime.commitUntil or 0, nowClock + 0.18)
    return best
end

local function chooseDashDirection(position, direction, threats)
    local desired = flat(direction)
    local root = getRoot()
    if desired.Magnitude < 0.05 and root then
        desired = flat(root.CFrame.LookVector)
    end
    if desired.Magnitude < 0.05 then
        return Vector3.zero
    end
    desired = desired.Unit

    local candidates = {}
    addDirection(candidates, desired)
    for _, angle in ipairs({
        18, -18, 32, -32, 48, -48, 64, -64, 82, -82, 90, -90
    }) do
        addDirection(candidates, rotate(desired, angle))
    end

    if runtime.edgeRisk and runtime.edgeDirection.Magnitude > 0.05 then
        addDirection(candidates, runtime.edgeDirection)
        addDirection(candidates, rotate(runtime.edgeDirection, 28))
        addDirection(candidates, rotate(runtime.edgeDirection, -28))
    end

    local awaySum = Vector3.zero
    for i = 1, math.min(6, #threats) do
        local threat = threats[i]
        local away = flat(position - threat.predicted)
        if away.Magnitude > 0.05 then
            local weight = math.clamp(1 - threat.distance / 60, 0.2, 1)
            if threat.tackle then
                weight *= 2.2
            elseif threat.preTackle then
                weight *= 1.5
            end
            awaySum += away.Unit * weight
        end
    end
    if awaySum.Magnitude > 0.05 then
        addDirection(candidates, awaySum.Unit)
        addDirection(candidates, rotate(awaySum.Unit, 28))
        addDirection(candidates, rotate(awaySum.Unit, -28))
    end

    local best = desired
    local bestScore = -math.huge
    for _, candidate in ipairs(candidates) do
        local clearance = routeClear(position, candidate, threats)
        local progress = candidate:Dot(desired)
        local score = progress * 4.5 + math.min(clearance, 20) * 5.0

        if progress < -0.05 then
            score -= 18
        end

        if clearance < 0 then
            score -= math.abs(clearance) * 22
        elseif clearance < 5 then
            score -= (5 - clearance) * 5
        end

        if awaySum.Magnitude > 0.05 then
            score += candidate:Dot(awaySum.Unit) * 7
        end

        if runtime.edgeRisk and runtime.edgeDirection.Magnitude > 0.05 then
            score += candidate:Dot(runtime.edgeDirection.Unit) * 10
        end

        for _, threat in ipairs(threats) do
            local predicted = threat.predicted
            local dashPoint = position + candidate * math.min(getRunnerSpeed() * 0.45, 11)
            local gap = flat(dashPoint - predicted).Magnitude
            if gap <= threat.danger * (threat.tackle and 1.55 or 1.2) then
                score -= threat.tackle and 14 or 8
            end
        end

        if score > bestScore then
            bestScore = score
            best = candidate
        end
    end

    return best.Unit
end

local function getAbilityKey()
    local state = runtime.armory
    if type(state) ~= "table" or state.loaded ~= true then
        return nil
    end

    local candidates = {}
    local function add(value)
        if type(value) ~= "string" or value == "" then
            return
        end
        for i = 1, #candidates do
            if candidates[i] == value then
                return
            end
        end
        candidates[#candidates + 1] = value
    end

    local ok, value = pcall(GearCatalog.equippedForRole, state, "Runner")
    if ok then add(value) end
    ok, value = pcall(GearCatalog.equippedForRole, "Runner", state)
    if ok then add(value) end
    ok, value = pcall(GearCatalog.equippedForRole, "Runner")
    if ok then add(value) end

    add(state.equippedAbility)
    add(state.RunnerAbility)
    add(state.runnerAbility)

    local equipped = state.equipped or state.Equipped or state.loadout or state.Loadout
    if type(equipped) == "table" then
        add(equipped.Runner)
        add(equipped.runner)
        add(equipped.Ability)
        add(equipped.ability)
    end

    for i = 1, #candidates do
        local key = candidates[i]
        local okDef, def = pcall(GearCatalog.get, key)
        if okDef and def and def.Kind == "Ability" then
            if (not def.UseRole or def.UseRole == "Runner")
                and type(state.abilities) == "table"
                and state.abilities[key] == true then
                return key
            end
        end
    end
    return nil
end

local function isShieldAbility(key)
    if type(key) ~= "string" then
        return false
    end
    local lower = string.lower(key)
    if lower:find("shield", 1, true) or lower:find("barrier", 1, true) or lower:find("guard", 1, true) or lower:find("bubble", 1, true) then
        return true
    end
    local ok, def = pcall(GearCatalog.get, key)
    if ok and type(def) == "table" then
        local blob = string.lower(tostring(def.Name or "") .. " " .. tostring(def.DisplayName or "") .. " " .. tostring(def.Id or key))
        if blob:find("shield", 1, true) or blob:find("barrier", 1, true) or blob:find("guard", 1, true) then
            return true
        end
        if def.Kind == "Ability" and (def.Defensive == true or def.Category == "Defense") then
            return true
        end
    end
    return false
end

local function getShieldAbilityKey()
    local key = getAbilityKey()
    if key and isShieldAbility(key) then
        return key
    end
    local state = runtime.armory
    if type(state) ~= "table" then
        return key
    end
    -- Scan owned abilities for anything shield-like
    if type(state.abilities) == "table" then
        for abKey, owned in pairs(state.abilities) do
            if owned == true and isShieldAbility(abKey) then
                return abKey
            end
        end
    end
    return key
end

local function requestAbility(key, now)
    if not key then
        runtime.shieldStatus = "no-ability"
        return false
    end
    now = now or os.clock()
    if now - (runtime.shieldAt or 0) < (SETTINGS.shieldCooldown or 2.4) then
        runtime.shieldStatus = "cooldown"
        return false
    end

    local fired = false
    -- Try common armory / ability remotes used by CoH-style games
    local attempts = {
        function() ArmoryEvent:FireServer("Use", key) end,
        function() ArmoryEvent:FireServer("UseAbility", key) end,
        function() ArmoryEvent:FireServer("Ability", key) end,
        function() ArmoryEvent:FireServer("Activate", key) end,
        function() ArmoryEvent:FireServer("EquipAndUse", key) end,
    }
    for _, fn in ipairs(attempts) do
        local ok = pcall(fn)
        if ok then
            fired = true
            break
        end
    end

    -- Fallback: character attribute / Bindable if present
    if not fired then
        pcall(function()
            local c = getCharacter()
            if c then
                c:SetAttribute("RequestAbility", key)
            end
        end)
    end

    runtime.shieldAt = now
    runtime.shieldStatus = fired and ("used:" .. tostring(key)) or ("attempted:" .. tostring(key))
    return true
end

local function senseObstacles(position, direction, y)
    runtime.obstacleHit = false
    runtime.obstacleDir = Vector3.zero
    if not SETTINGS.avoidObjects then
        return false, direction
    end
    direction = flat(direction)
    if direction.Magnitude < 0.05 then
        return false, direction
    end
    direction = direction.Unit
    local look = math.clamp(SETTINGS.objectLookAhead or 12, 4, 28)
    local origin = Vector3.new(position.X, (y or position.Y) + 2.2, position.Z)

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclude = {}
    local char = getCharacter()
    if char then
        exclude[#exclude + 1] = char
    end
    -- ignore other players' characters for object ray (players handled separately)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            exclude[#exclude + 1] = p.Character
        end
    end
    params.FilterDescendantsInstances = exclude
    params.IgnoreWater = true

    local hit = workspace:Raycast(origin, direction * look, params)
    if not hit then
        -- slight downward angle for low props
        hit = workspace:Raycast(origin, (direction * look + Vector3.new(0, -2, 0)), params)
    end
    if not hit or not hit.Instance then
        return false, direction
    end

    local inst = hit.Instance
    -- Ignore floors / giant baseplates
    if inst.Size.Y < 1.2 and inst.Size.X > 40 and inst.Size.Z > 40 then
        return false, direction
    end
    local name = string.lower(inst.Name or "")
    if name:find("baseplate") or name:find("terrain") or name:find("floor") or name:find("spawn") then
        return false, direction
    end

    runtime.obstacleHit = true
    local n = hit.Normal
    local slide = flat(direction - n * direction:Dot(n))
    if slide.Magnitude < 0.08 then
        -- blocked head-on: pick left/right
        local lateral = Vector3.new(-direction.Z, 0, direction.X)
        local leftClear = not workspace:Raycast(origin, lateral * look * 0.7, params)
        slide = leftClear and lateral or -lateral
    end
    if slide.Magnitude > 0.05 then
        runtime.obstacleDir = slide.Unit
        local strength = math.clamp(SETTINGS.objectAvoidStrength or 1.6, 0.5, 3)
        local blended = (direction + runtime.obstacleDir * strength)
        if blended.Magnitude > 0.05 then
            return true, blended.Unit
        end
        return true, runtime.obstacleDir
    end
    return true, direction
end

local function nearestCatcherDistance(position, threats)
    local best = math.huge
    for _, t in ipairs(threats or {}) do
        local d = tonumber(t.distance) or math.huge
        if d < best then
            best = d
        end
    end
    -- also scan live catchers if threats empty
    if best == math.huge then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p:GetAttribute("GameRole") == "Catcher" then
                local r = getRoot(p)
                if r then
                    local d = flat(r.Position - position).Magnitude
                    if d < best then
                        best = d
                    end
                end
            end
        end
    end
    return best
end

local function maybeUseShield(position, threats, now)
    if not SETTINGS.autoShield or not isRunnerActive() then
        return false
    end
    local dist = nearestCatcherDistance(position, threats)
    local trigger = SETTINGS.shieldDistance or 11
    if dist > trigger then
        runtime.shieldStatus = "far:" .. string.format("%.1f", dist)
        return false
    end
    local key = getShieldAbilityKey()
    if not key then
        -- refresh armory occasionally
        if now - (runtime.armoryAt or 0) > 3 then
            runtime.armoryAt = now
            pcall(function() ArmoryEvent:FireServer("Get") end)
        end
        runtime.shieldStatus = "no-shield-key"
        return false
    end
    return requestAbility(key, now)
end


-- ============================================================
-- LETHAL CIRCLE ENGINE
-- High-Hz catcher ring + object part scan (runners ignored)
-- ============================================================
local function ensureLethalVisual()
    if not SETTINGS.lethalVisual then
        if runtime.lethalPart and runtime.lethalPart.Parent then
            pcall(function() runtime.lethalPart:Destroy() end)
        end
        runtime.lethalPart = nil
        return
    end
    if runtime.lethalPart and runtime.lethalPart.Parent then
        return
    end
    local part = Instance.new("Part")
    part.Name = "ConstipationLethalCircle"
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.Material = Enum.Material.ForceField
    part.Color = Color3.fromRGB(255, 60, 80)
    part.Transparency = 0.55
    part.Shape = Enum.PartType.Cylinder
    part.Size = Vector3.new(0.35, (SETTINGS.lethalRadius or 16) * 2, (SETTINGS.lethalRadius or 16) * 2)
    part.CFrame = CFrame.new(0, -500, 0) * CFrame.Angles(0, 0, math.rad(90))
    part.Parent = workspace
    runtime.lethalPart = part
end

local function updateLethalVisual(position, hot)
    ensureLethalVisual()
    local part = runtime.lethalPart
    if not part then return end
    local r = (SETTINGS.lethalRadius or 16) * 2
    part.Size = Vector3.new(0.35, r, r)
    part.Color = hot and Color3.fromRGB(255, 40, 40) or Color3.fromRGB(80, 200, 255)
    part.Transparency = hot and 0.35 or 0.65
    part.CFrame = CFrame.new(position.X, position.Y + 0.15, position.Z) * CFrame.Angles(0, 0, math.rad(90))
end

local function scanCatchersInCircle(position, now)
    runtime.lethalHit = false
    runtime.lethalNearest = math.huge
    runtime.lethalDir = Vector3.zero
    if not SETTINGS.lethalCircle then
        return false
    end
    local radius = SETTINGS.lethalRadius or 16
    local bestDist = math.huge
    local bestAway = Vector3.zero
    local bestPlayer = nil

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then
            continue
        end
        -- ONLY catchers — ignore runners completely
        if SETTINGS.lethalDashOnlyCatchers ~= false then
            if player:GetAttribute("GameRole") ~= "Catcher" then
                continue
            end
        end
        local root = getRoot(player)
        if not root then
            continue
        end
        local char = player.Character
        if char and (char:GetAttribute("Ragdolled") == true or char:GetAttribute("MovementLocked") == true) then
            continue
        end
        local offset = flat(root.Position - position)
        local dist = offset.Magnitude
        if dist <= radius and dist < bestDist then
            bestDist = dist
            bestPlayer = player
            -- dash AWAY from catcher, blend with their velocity opposite
            local vel = flat(root.AssemblyLinearVelocity)
            local away = -offset
            if away.Magnitude < 0.05 then
                away = vel.Magnitude > 1 and -vel or Vector3.new(1, 0, 0)
            end
            -- bias away from where they're moving toward us
            if vel.Magnitude > 2 then
                away = (away.Unit * 0.65 + (-vel.Unit) * 0.35)
            end
            bestAway = away
        end
    end

    runtime.lethalNearest = bestDist
    if bestDist <= radius and bestAway.Magnitude > 0.05 then
        runtime.lethalHit = true
        runtime.lethalDir = bestAway.Unit
        return true
    end
    return false
end

local function isIgnorableWorldPart(inst)
    if not inst then return true end
    local sz = inst.Size
    if sz.Y < 1.0 and sz.X > 40 and sz.Z > 40 then
        return true
    end
    local n = string.lower(inst.Name or "")
    if n:find("baseplate") or n:find("floor") or n:find("terrain") or n:find("spawn")
        or n:find("safezone") or n:find("safe_zone") or n:find("water") then
        return true
    end
    return false
end

local function isBushLike(inst)
    if not inst then return false end
    local n = string.lower(inst.Name or "")
    local parentName = inst.Parent and string.lower(inst.Parent.Name or "") or ""
    local blob = n .. " " .. parentName
    if blob:find("bush") or blob:find("plant") or blob:find("foliage") or blob:find("shrub")
        or blob:find("grass") or blob:find("weed") or blob:find("flower") or blob:find("tree")
        or blob:find("leaf") or blob:find("hedge") or blob:find("rock") or blob:find("prop")
        or blob:find("barrier") or blob:find("fence") or blob:find("crate") or blob:find("box") then
        return true
    end
    -- small-ish tall props that trap runners
    local sz = inst.Size
    if sz.Y >= 1.5 and sz.Y <= 14 and sz.X <= 18 and sz.Z <= 18 then
        return true
    end
    return false
end

local function buildWorldRayParams()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclude = {}
    local me = getCharacter()
    if me then exclude[#exclude + 1] = me end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then exclude[#exclude + 1] = p.Character end
    end
    if runtime.lethalPart then exclude[#exclude + 1] = runtime.lethalPart end
    params.FilterDescendantsInstances = exclude
    params.IgnoreWater = true
    return params
end

local function scanWorldObjects(position, moveDir, now)
    runtime.objectBlocked = false
    runtime.objectBlockDir = Vector3.zero
    if not SETTINGS.avoidObjects then
        return false
    end
    local hz = SETTINGS.lethalObjectHz or 120
    if now - (runtime.objectScanAt or 0) < (1 / math.max(hz, 1)) then
        return runtime.objectBlocked
    end
    runtime.objectScanAt = now

    moveDir = flat(moveDir)
    if moveDir.Magnitude < 0.05 then
        local hum = getHumanoid()
        if hum and flat(hum.MoveDirection).Magnitude > 0.05 then
            moveDir = flat(hum.MoveDirection).Unit
        else
            return false
        end
    else
        moveDir = moveDir.Unit
    end

    local look = math.clamp(SETTINGS.objectLookAhead or 20, 8, 32)
    local params = buildWorldRayParams()
    local heights = {1.2, 2.2, 3.4} -- catch low bushes + mid props
    local hit, hitHeight = nil, 2.2
    for _, h in ipairs(heights) do
        local origin = Vector3.new(position.X, position.Y + h, position.Z)
        local result = workspace:Raycast(origin, moveDir * look, params)
        if result and result.Instance and not isIgnorableWorldPart(result.Instance) then
            hit = result
            hitHeight = h
            break
        end
    end

    -- fan probes (left/right) so we don't only see the front face of a bush
    if not hit then
        local probes = {18, -18, 36, -36, 55, -55}
        for _, ang in ipairs(probes) do
            local dir = rotate(moveDir, ang)
            local origin = Vector3.new(position.X, position.Y + 2.0, position.Z)
            local result = workspace:Raycast(origin, dir * (look * 0.75), params)
            if result and result.Instance and not isIgnorableWorldPart(result.Instance) then
                hit = result
                break
            end
        end
    end

    if not hit or not hit.Instance then
        return false
    end

    runtime.objectBlocked = true
    local normal = flat(hit.Normal)
    if normal.Magnitude < 0.05 then
        normal = -moveDir
    else
        normal = normal.Unit
    end

    -- prefer the open side with multi-probe clearance
    local lat = Vector3.new(-moveDir.Z, 0, moveDir.X)
    if lat.Magnitude < 0.05 then
        lat = Vector3.new(1, 0, 0)
    else
        lat = lat.Unit
    end

    local function sideClear(dir)
        local origin = Vector3.new(position.X, position.Y + 2.0, position.Z)
        local r = workspace:Raycast(origin, dir * look * 0.7, params)
        if not r or not r.Instance or isIgnorableWorldPart(r.Instance) then
            return look
        end
        return r.Distance or 0
    end

    local leftClear = sideClear(lat)
    local rightClear = sideClear(-lat)
    local slide
    if leftClear > rightClear + 1 then
        slide = lat
    elseif rightClear > leftClear + 1 then
        slide = -lat
    else
        -- wall slide along normal
        slide = flat(moveDir - normal * moveDir:Dot(normal))
        if slide.Magnitude < 0.08 then
            slide = (leftClear >= rightClear) and lat or -lat
        end
    end

    -- for bush-like props: stronger lateral escape + slight back-out
    local strength = SETTINGS.objectAvoidStrength or 2.8
    if isBushLike(hit.Instance) then
        strength = math.max(strength, SETTINGS.bushSlideStrength or 3.2)
        if slide.Magnitude > 0.05 then
            slide = (slide.Unit * 0.85 + (-moveDir) * 0.15)
        end
    end

    if slide.Magnitude > 0.05 then
        -- blend open direction with forward progress so we don't orbit the bush
        local blended = slide.Unit * strength + moveDir * 0.55
        if blended.Magnitude > 0.05 then
            runtime.objectBlockDir = blended.Unit
        else
            runtime.objectBlockDir = slide.Unit
        end
    end
    return true
end

local function lethalCircleStep(position, pathDir, threats, now)
    local hz = SETTINGS.lethalScanHz or 120
    -- always scan; throttle only visual
    local inCircle = scanCatchersInCircle(position, now)
    scanWorldObjects(position, pathDir, now)

    if SETTINGS.lethalVisual then
        updateLethalVisual(position, inCircle)
    end

    if not SETTINGS.autoDash or not isRunnerActive() then
        return false
    end

    if inCircle and runtime.lethalDir.Magnitude > 0.05 then
        if now - (runtime.lethalAt or 0) >= (SETTINGS.lethalReDashGap or 0.22) then
            -- aim dash away from catcher, keep slight cross progress
            local away = runtime.lethalDir
            if pathDir and pathDir.Magnitude > 0.05 then
                away = (away * 0.8 + pathDir.Unit * 0.2)
                if away.Magnitude > 0.05 then
                    away = away.Unit
                else
                    away = runtime.lethalDir
                end
            end
            -- if object blocks the escape, slide along object
            if runtime.objectBlocked and runtime.objectBlockDir.Magnitude > 0.05 then
                away = (away * 0.45 + runtime.objectBlockDir * 0.55)
                if away.Magnitude > 0.05 then
                    away = away.Unit
                end
            end
            if requestDash(away, now) then
                runtime.lethalAt = now
                runtime.dashStatus = "lethal-circle"
                runtime.lastCommitDir = away
                runtime.commitUntil = now + 0.4
                return true
            end
        end
    end
    return false
end

local function requestDash(direction, now)
    if not SETTINGS.autoDash or not isRunnerActive() then
        return false
    end

    local character = getCharacter()
    local root = getRoot()
    if not character or not root then
        runtime.dashStatus = "no-character"
        return false
    end

    local okAvailable, available = pcall(BoostInput.available, LocalPlayer)
    if not okAvailable then
        runtime.dashStatus = "available-error: " .. tostring(available)
        return false
    end
    if available ~= true then
        local cooldownUntil = tonumber(character:GetAttribute("DashCooldownUntil")) or 0
        runtime.dashStatus = cooldownUntil > os.clock() and "cooldown" or "not-available"
        return false
    end

    local cooldownUntil = tonumber(character:GetAttribute("DashCooldownUntil")) or 0
    if os.clock() < cooldownUntil then
        runtime.dashStatus = "cooldown"
        return false
    end

    if now - runtime.dashAt < SETTINGS.dashCooldown then
        runtime.dashStatus = "local-cooldown"
        return false
    end

    local hum = getHumanoid()
    local dir = hum and flat(hum.MoveDirection) or Vector3.zero
    if dir.Magnitude < 0.05 then
        dir = flat(direction)
    end
    if dir.Magnitude < 0.05 then
        dir = flat(root.CFrame.LookVector)
    end
    if dir.Magnitude < 0.05 then
        runtime.dashStatus = "no-direction"
        return false
    end

    local beforeCount = tonumber(character:GetAttribute("DashCount")) or 0
    local okRequest, result = pcall(BoostInput.request, nil)
    runtime.dashLastRequestAt = now
    runtime.dashLastCount = beforeCount

    if not okRequest then
        runtime.dashStatus = "request-error: " .. tostring(result)
        return false
    end
    if result == false then
        runtime.dashStatus = "request-rejected"
        return false
    end

    runtime.dashAt = now
    runtime.dashStatus = "requested:waiting-game-client"
    return true
end

local function shouldDash(position, threats, goalDistance)
    if not SETTINGS.autoDash or not isRunnerActive() then
        return false
    end

    local now = os.clock()
    if now - runtime.dashAt < 0.18 then
        return false
    end

    if #threats == 0 and not (SETTINGS.avoidObjects and runtime.obstacleHit) then
        return false
    end

    local nearestDistance = math.huge
    local nearestThreat = nil
    local immediateDanger = false
    local hardBlock = false
    local imminentTime = math.huge

    for _, threat in ipairs(threats) do
        if threat.distance < nearestDistance then
            nearestDistance = threat.distance
            nearestThreat = threat
        end
        local gap = tonumber(threat.interceptGap) or math.huge
        local danger = math.max(tonumber(threat.danger) or 4, 4)
        imminentTime = math.min(imminentTime, tonumber(threat.timeToDanger) or math.huge)

        if threat.tackle and (
            gap <= danger * 1.12
            or (threat.timeToDanger or math.huge) <= 0.38
            or threat.distance <= 10
        ) then
            immediateDanger = true
        elseif threat.preTackle and (
            gap <= danger * 1.05
            and (threat.timeToDanger or math.huge) <= 0.48
        ) then
            immediateDanger = true
        elseif threat.collisionRisk and (
            gap <= danger * 1.02
            and (threat.timeToDanger or math.huge) <= 0.42
        ) then
            immediateDanger = true
        end
    end

    local currentPath = runtime.path
    if currentPath.Magnitude > 0.05 then
        local pathClearance = routeClear(position, currentPath, threats)
        if pathClearance < -2.0 and nearestDistance <= 18 then
            hardBlock = true
        end
    end

    if runtime.sideGapDirection.Magnitude > 0.05
        and os.clock() < runtime.sideGapUntil
        and nearestDistance <= 14 then
        local sideClearance = routeClear(position, runtime.sideGapDirection, threats)
        if sideClearance >= SETTINGS.sideGapMinClearance and imminentTime <= 0.55 then
            return true
        end
    end

    if immediateDanger then
        return true
    end

    if hardBlock and nearestDistance <= 17 and imminentTime <= 0.62 then
        return true
    end

    if nearestThreat and nearestDistance <= 15 and imminentTime <= 0.65 then
        return true
    end
    if nearestThreat and nearestThreat.closing and nearestThreat.closing > 6 and nearestDistance <= 20 then
        return true
    end
    if nearestThreat and nearestThreat.tackle and nearestDistance <= 18 then
        return true
    end

    -- Panic dash when multiple threats close in
    local closeCount = 0
    for _, threat in ipairs(threats) do
        if threat.distance <= 16 then
            closeCount += 1
        end
    end
    if closeCount >= 2 and nearestDistance <= 14 and imminentTime <= 0.7 then
        return true
    end

    -- Object / bush dead-end: dash out
    if SETTINGS.avoidObjects and (runtime.obstacleHit or runtime.objectBlocked) then
        return true
    end

    -- Point-blank catcher
    if nearestDistance <= 7.5 then
        return true
    end

    return false
end
local function runnerGoal(position, now)
    runtime.goalMode = "SafeZone"
    local goal = select(1, chooseSafeGoal(position))
    if not goal and SETTINGS.emergencySafeZone then
        goal = getSafeFallback(position)
    end
    runtime.goal = goal
    return goal
end

local function routeDistance(position, goal, target)
    local a = flat(position)
    local b = flat(goal)
    local p = flat(target)
    local line = b - a
    local lengthSquared = line:Dot(line)
    if lengthSquared < 0.01 then
        return (p - a).Magnitude, 0
    end
    local t = math.clamp((p - a):Dot(line) / lengthSquared, 0, 1)
    local closest = a + line * t
    return (p - closest).Magnitude, t
end

local function validReviveTarget(target)
    if not target or not target.Parent then
        return false
    end
    local character = target.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        return false
    end
    if character:GetAttribute("RescueAvailable") ~= true or character:GetAttribute("Ragdolled") ~= true then
        return false
    end
    local helper = character:GetAttribute("RescueHelperId")
    return helper == nil or helper == LocalPlayer.UserId
end

local function chooseAssistTarget(position, safeGoal, now)
    if not safeGoal then
        runtime.assistMode = nil
        runtime.assistTarget = nil
        return nil, nil
    end

    local currentAssist = runtime.assistTarget
    if runtime.assistMode == "Revive" then
        if validReviveTarget(currentAssist) then
            local targetRoot = getRoot(currentAssist)
            if targetRoot then
                local distance = flat(targetRoot.Position - position).Magnitude
                local lateral = routeDistance(position, safeGoal, targetRoot.Position)
                if runtime.reviveStarted or distance <= SETTINGS.reviveMaxDistance and (lateral <= 24 or distance <= RESCUE_RANGE + 5) then
                    return currentAssist, "Revive"
                end
            end
        end
        if runtime.reviveStarted then
            return currentAssist, "Revive"
        end
        runtime.assistMode = nil
        runtime.assistTarget = nil
    elseif runtime.assistMode == "Gem" then
        if currentAssist and currentAssist.Parent then
            local distance = flat(currentAssist.Position - position).Magnitude
            local lateral = routeDistance(position, safeGoal, currentAssist.Position)
            if distance <= SETTINGS.gemMaxDistance and lateral <= 18 then
                return currentAssist, "Gem"
            end
        end
        runtime.assistMode = nil
        runtime.assistTarget = nil
    end

    local reviveCandidate
    if SETTINGS.autoRevive then
        local target = findDownedPlayer(position)
        if target then
            local targetRoot = getRoot(target)
            if targetRoot then
                local distance = flat(targetRoot.Position - position).Magnitude
                local lateral, t = routeDistance(position, safeGoal, targetRoot.Position)
                if distance <= SETTINGS.reviveMaxDistance and t <= 1.05 and (lateral <= 24 or distance <= RESCUE_RANGE + 5) then
                    reviveCandidate = target
                end
            end
        end
    end

    local gemCandidate
    if SETTINGS.autoGems then
        refreshGems(now, position)
        local gem = runtime.gemTarget
        if gem and gem.Parent then
            local distance = flat(gem.Position - position).Magnitude
            local lateral, t = routeDistance(position, safeGoal, gem.Position)
            if distance <= SETTINGS.gemMaxDistance and t <= 1.05 and lateral <= 18 then
                gemCandidate = gem
            end
        end
    end

    if SETTINGS.reviveBeforeGems and reviveCandidate then
        runtime.assistMode = "Revive"
        runtime.assistTarget = reviveCandidate
        runtime.assistSince = now
        return reviveCandidate, "Revive"
    end
    if gemCandidate then
        runtime.assistMode = "Gem"
        runtime.assistTarget = gemCandidate
        runtime.assistSince = now
        return gemCandidate, "Gem"
    end
    if reviveCandidate then
        runtime.assistMode = "Revive"
        runtime.assistTarget = reviveCandidate
        runtime.assistSince = now
        return reviveCandidate, "Revive"
    end

    return nil, nil
end

local function handleGemArrival(position, now)
    local gem = runtime.gemTarget
    if not gem or not gem.Parent then
        return
    end
    if flat(gem.Position - position).Magnitude <= SETTINGS.gemCollectDistance then
        runtime.gemIgnored[gem] = now + 0.7
        runtime.gemTarget = nil
    end
end

local function movementStuck(now, position)
    local previous = runtime.lastMovePosition
    if not previous then
        runtime.lastMovePosition = position
        runtime.lastMove = now
        runtime.stuck = false
        return
    end
    if flat(position - previous).Magnitude >= 0.5 then
        runtime.lastMovePosition = position
        runtime.lastMove = now
        runtime.stuck = false
    elseif now - runtime.lastMove > 0.55 then
        runtime.stuck = true
        runtime.lastMove = now
        runtime.lastMovePosition = position
    end
end

local function runnerStep(now, dt)

    local role = getRole()
    local state = getRunState()

    if role ~= "Runner" or state ~= "Active" then
        runtime.path = Vector3.zero
        runtime.runnerPlanAt = -math.huge
        runtime.runnerPlanDirection = Vector3.zero
        runtime.runnerPlanGoal = Vector3.zero
        runtime.goal = nil
        runtime.goalSide = nil
        runtime.goalMode = "SafeZone"
        runtime.routeActive = false
        runtime.routeComplete = false
        runtime.routeStartSide = nil
        runtime.routeTargetSide = nil
        runtime.routeCompletePosition = nil
        runtime.routeCompleteAt = -math.huge
        clearCorridorLock()
        runtime.edgeRisk = false
        runtime.edgeDirection = Vector3.zero
        runtime.sideGapDirection = Vector3.zero
        runtime.sideGapUntil = -math.huge
        runtime.sideGapReason = ""
        runtime.assistMode = nil
        runtime.assistTarget = nil
        if runtime.reviveStarted then
            cancelRevive()
        end
        return
    end

    if not SETTINGS.runnerEnabled then
        return
    end

    local root = getRoot()
    local hum = getHumanoid()
    if not root or not hum then
        return
    end

    if not canMove() then
        runtime.path = Vector3.zero
        return
    end

    refreshPing(now)
    refreshSafezones()
    refreshCatchers(now)
    local position = root.Position

    local baseGoal = runnerGoal(position, now)
    if runtime.routeComplete then
        local targetZone = runtime.routeTargetSide == (safezone.a and safezone.a.name) and safezone.a or safezone.b
        local movedFromCompletion = runtime.routeCompletePosition and flat(position - runtime.routeCompletePosition).Magnitude or 0
        local newRoundPosition = targetZone and inZone(position, targetZone) and movedFromCompletion >= 5 and now - runtime.routeCompleteAt >= 0.25
        if newRoundPosition then
            runtime.routeActive = false
            runtime.routeComplete = false
            runtime.routeStartSide = nil
            runtime.routeTargetSide = nil
            runtime.routeCompletePosition = nil
            runtime.routeCompleteAt = -math.huge
            runtime.goal = nil
            runtime.goalSide = nil
            baseGoal = runnerGoal(position, now)
        end
        if runtime.routeComplete then
            clearCorridorLock()
            runtime.path = Vector3.zero
            runtime.goalMode = "SafeZone"
            runtime.assistMode = nil
            runtime.assistTarget = nil
            if runtime.reviveStarted then
                cancelRevive()
            end
            hum:Move(Vector3.zero, false)
                            return
        end
    end
    if not baseGoal then
        local fallback = getSafeFallback(position)
        if fallback then
            baseGoal = fallback
            runtime.goal = fallback
            runtime.goalMode = "SafeZone"
        else
            local forward = flat(root.CFrame.LookVector)
            if forward.Magnitude > 0.05 then
                baseGoal = position + forward.Unit * 40
            end
        end
    end

    if not baseGoal then
        hum:Move(Vector3.zero, false)
        runtime.path = Vector3.zero
        return
    end

    local assistTarget, assistMode = chooseAssistTarget(position, baseGoal, now)
    local movementGoal = baseGoal

    if assistTarget and assistMode == "Revive" then
        runtime.reviveTarget = assistTarget
        local targetRoot = getRoot(assistTarget)
        if targetRoot then
            local targetPosition = targetRoot.Position
            local distance = flat(targetPosition - position).Magnitude
            if distance <= RESCUE_RANGE + 0.75 or runtime.reviveStarted then
                updateRevive(now, position)
            end
            if not runtime.reviveStarted and distance > RESCUE_RANGE then
                movementGoal = targetPosition
            elseif runtime.reviveStarted then
                movementGoal = targetPosition
            end
        end
    elseif assistTarget and assistMode == "Gem" and assistTarget.Parent then
        movementGoal = assistTarget.Position
        runtime.goalMode = "Gem"
    else
        runtime.goalMode = "SafeZone"
    end

    if runtime.reviveStarted then
        local targetRoot = runtime.reviveTarget and getRoot(runtime.reviveTarget)
        if targetRoot then
            local reviveDistance = flat(targetRoot.Position - position).Magnitude
            if reviveDistance > RESCUE_RANGE + 1.25 then
                cancelRevive()
            else
                hum:Move(Vector3.zero, false)
                runtime.path = Vector3.zero
                                        return
            end
        else
            cancelRevive()
        end
    end

    movementStuck(now, position)
    local threats = updateThreats(now, position)

    -- SUPER recovery: stuck / dancing / lost route → hard re-lock cross
    if runtime.stuck or (runtime.flipCount or 0) >= 2 or not runtime.routeActive then
        refreshSafezones()
        local a, b = safezone.a, safezone.b
        if a and b then
            local inA = inZone(position, a)
            local inB = inZone(position, b)
            if not runtime.routeActive or not runtime.routeTargetSide then
                beginRunnerRound(position)
            elseif not inA and not inB then
                local target = runtime.routeTargetSide == a.name and a or b
                local other = target == a and b or a
                runtime.goal = zoneDeepPoint(target, other, position.Y) or zoneCenter(target, position.Y)
                if runtime.stuck or (runtime.flipCount or 0) >= 2 then
                    runtime.flipCount = 0
                    runtime.lastCommitDir = flat(runtime.goal - position)
                    if runtime.lastCommitDir.Magnitude > 0.05 then
                        runtime.lastCommitDir = runtime.lastCommitDir.Unit
                    end
                    runtime.commitUntil = now + 0.9
                end
            end
        end
    end

    local distanceToGoal = flat(movementGoal - position).Magnitude
    local arriveDistance = runtime.goalMode == "Gem" and SETTINGS.gemCollectDistance or 2.5

    if distanceToGoal <= arriveDistance then
        if runtime.goalMode == "Gem" then
            handleGemArrival(position, now)
            runtime.assistMode = nil
            runtime.assistTarget = nil
            runtime.goalMode = "SafeZone"
            movementGoal = baseGoal
        elseif runtime.goalMode == "SafeZone" then
            local nextGoal = select(1, chooseSafeGoal(position))
            if runtime.routeComplete then
                hum:Move(Vector3.zero, false)
                runtime.path = Vector3.zero
                                        return
            end
            movementGoal = nextGoal or baseGoal
            runtime.goal = movementGoal
        end
    end

    if not movementGoal then
        hum:Move(Vector3.zero, false)
        runtime.path = Vector3.zero
        return
    end

    local direction = flat(movementGoal - position)
    if direction.Magnitude < 0.05 then
        hum:Move(Vector3.zero, false)
        runtime.path = Vector3.zero
        return
    end
    if runtime.goalMode == "SafeZone" and runtime.goal then
        movementGoal = Vector3.new(runtime.goal.X, position.Y, runtime.goal.Z)
        direction = flat(movementGoal - position)
        if direction.Magnitude < 0.05 then
            local nextGoal = select(1, chooseSafeGoal(position))
            movementGoal = nextGoal or movementGoal
            runtime.goal = movementGoal
            direction = flat(movementGoal - position)
            if direction.Magnitude < 0.05 then
                hum:Move(Vector3.zero, false)
                runtime.path = Vector3.zero
                return
            end
        end
    end
    direction = direction.Unit

    local corridorGoal = nil
    if runtime.goalMode == "SafeZone" and SETTINGS.avoidCatchers and #threats >= 2 then
        corridorGoal = findCorridorGoal(position, movementGoal, threats, now)
        if corridorGoal then
            movementGoal = corridorGoal
            direction = flat(corridorGoal - position)
            if direction.Magnitude > 0.05 then
                direction = corridorDirection(position, corridorGoal, threats)
            end
        end
    elseif runtime.corridorActive then
        clearCorridorLock()
    end

    if SETTINGS.avoidCatchers and #threats > 0 and not (corridorGoal and direction.Magnitude > 0.05) then
        direction = chooseRunnerDirection(position, movementGoal, threats)
    elseif SETTINGS.avoidCatchers and #threats > 0 and corridorGoal then
        direction = chooseRunnerDirection(position, movementGoal, threats)
        if runtime.corridorActive then
            direction = corridorDirection(position, movementGoal, threats)
        end
    end

    if runtime.corridorActive then
        local axis = runtime.corridorAxis
        local progress = (position - runtime.corridorCenter):Dot(axis)
        if progress >= SETTINGS.corridorPassDistance + 3 then
            clearCorridorLock()
        end
    end

    local hardThreat = threats[1]
    local hardDodge = false
    if SETTINGS.avoidCatchers and hardThreat and (hardThreat.collisionRisk or hardThreat.tackle or hardThreat.preTackle and hardThreat.closing > 0) then
        local escape = flat(position - hardThreat.intercept)
        if escape.Magnitude > 0.05 then
            local escapeDir = escape.Unit
            local candidates = {escapeDir, rotate(escapeDir, 35), rotate(escapeDir, -35), rotate(escapeDir, 70), rotate(escapeDir, -70)}
            if runtime.corridorActive then
                local forward = flat(runtime.corridorGoal - position)
                if forward.Magnitude > 0.05 then
                    local keep = {}
                    for _, candidate in ipairs(candidates) do
                        if candidate:Dot(forward.Unit) > 0.05 then
                            keep[#keep + 1] = candidate
                        end
                    end
                    candidates = keep
                end
            end
            local best = direction
            local bestClearance = routeClear(position, direction, threats)
            local forward = flat(movementGoal - position)
            local forwardUnit = forward.Magnitude > 0.05 and forward.Unit or direction
            local nearestGap = hardThreat.interceptGap
            local allowReverse = nearestGap <= hardThreat.danger * 0.52
            local foundForward = false

            for _, candidate in ipairs(candidates) do
                local progress = candidate:Dot(forwardUnit)
                if progress >= 0.08 then
                    foundForward = true
                elseif not allowReverse then
                    continue
                end
                local clear = routeClear(position, candidate, threats)
                local adjusted = clear + progress * 2.5
                local bestAdjusted = bestClearance + best:Dot(forwardUnit) * 2.5
                if adjusted > bestAdjusted then
                    best = candidate
                    bestClearance = clear
                end
            end
            local emergency = hardThreat.interceptGap <= hardThreat.danger * (runtime.corridorActive and 1.05 or 1.35)
            if emergency or bestClearance < 3 then
                direction = best
                hardDodge = true
            elseif foundForward then
                hardDodge = false
            end
        end
    end

    local nearestThreat
    local nearestDistance = math.huge
    for _, threat in ipairs(threats) do
        if threat.distance < nearestDistance then
            nearestDistance = threat.distance
            nearestThreat = threat
        end
    end

    if SETTINGS.emergencySafeZone and nearestThreat and nearestDistance <= SETTINGS.panicDistance and runtime.stuck then
        local fallback = getSafeFallback(position)
        if fallback then
            local safeDirection = flat(fallback - position)
            if safeDirection.Magnitude > 0.05 then
                direction = safeDirection.Unit
                movementGoal = fallback
                runtime.goalMode = "SafeZone"
                runtime.assistMode = nil
                runtime.assistTarget = nil
            end
        end
    end

    local nowEdge = now
    local edgeDirection, edgeRisk = chooseEdgeDirection(position, direction, movementGoal, position.Y)
    runtime.edgeRisk = edgeRisk
    runtime.edgeDirection = edgeDirection
    if edgeRisk and edgeDirection.Magnitude > 0.05 then
        if runtime.edgeRecoveryDirection.Magnitude < 0.05
            or nowEdge >= runtime.edgeRecoveryUntil
            or runtime.edgeRecoveryDirection:Dot(edgeDirection) < 0.92 then
            runtime.edgeRecoveryDirection = edgeDirection.Unit
            runtime.edgeRecoveryAt = nowEdge
            runtime.edgeRecoveryUntil = nowEdge + 0.72
        end
        direction = runtime.edgeRecoveryDirection
        hardDodge = true
    elseif nowEdge >= runtime.edgeRecoveryUntil then
        runtime.edgeRecoveryDirection = Vector3.zero
    end

    if runtime.stuck and movementGoal then
        local center = getPlayfieldCenter()
        local recovery = center and flat(center - position) or flat(movementGoal - position)
        if recovery.Magnitude > 0.05 then
            recovery = recovery.Unit
            if runtime.stuckRecoveryDirection.Magnitude < 0.05
                or nowEdge >= runtime.stuckRecoveryUntil
                or runtime.stuckRecoveryDirection:Dot(recovery) < 0.75 then
                local candidates = {
                    recovery,
                    rotateEdge(recovery, 35),
                    rotateEdge(recovery, -35),
                    rotateEdge(recovery, 70),
                    rotateEdge(recovery, -70),
                }
                local best = recovery
                local bestScore = -math.huge
                for _, candidate in ipairs(candidates) do
                    local support = groundSupportScore(position, candidate, position.Y)
                    local progress = candidate:Dot(recovery)
                    local score = support * 5 + progress * 4
                    if score > bestScore then
                        bestScore = score
                        best = candidate.Unit
                    end
                end
                runtime.stuckRecoveryDirection = best
                runtime.stuckRecoveryUntil = nowEdge + 0.85
            end
            direction = runtime.stuckRecoveryDirection
            hardDodge = true
        end
    elseif nowEdge >= runtime.stuckRecoveryUntil then
        runtime.stuckRecoveryDirection = Vector3.zero
    end

    -- Sense world objects / props / bushes and STEER HARD around them
    do
        local blocked, avoidDir = senseObstacles(position, direction, position.Y)
        if runtime.objectBlocked and runtime.objectBlockDir.Magnitude > 0.05 then
            direction = runtime.objectBlockDir
            hardDodge = true
        elseif blocked and avoidDir and avoidDir.Magnitude > 0.05 then
            direction = avoidDir
            hardDodge = true
        end
    end

    -- If still stuck against a bush-like prop, micro-strafe + dash candidate
    if runtime.stuck and runtime.objectBlocked and runtime.objectBlockDir.Magnitude > 0.05 then
        direction = runtime.objectBlockDir
        hardDodge = true
        if SETTINGS.stuckEscapeBoost and SETTINGS.autoDash and isRunnerActive() then
            if now - (runtime.dashAt or 0) > 0.35 then
                requestDash(runtime.objectBlockDir, now)
            end
        end
    end

    if SETTINGS.smoothMovement and not hardDodge and runtime.path.Magnitude > 0.05 and not runtime.stuck then
        local alpha = math.clamp(SETTINGS.turnRate * math.clamp(dt or (1 / 60), 0.001, 0.1), 0, 1)
        local blended = flat(runtime.path:Lerp(direction, alpha))
        if blended.Magnitude > 0.05 then
            direction = blended.Unit
        end
    end

    runtime.path = direction

    if hum.AutoRotate ~= true then
        hum.AutoRotate = true
    end
    hum:Move(direction, false)

    local character = getCharacter()
    local dashCount = character and tonumber(character:GetAttribute("DashCount")) or nil
    if dashCount and runtime.dashLastCount ~= nil and dashCount ~= runtime.dashLastCount then
        runtime.dashStatus = "active:count " .. tostring(dashCount)
        runtime.dashLastCount = dashCount
    elseif runtime.dashLastRequestAt > 0 and now - runtime.dashLastRequestAt > 0.35
        and now - runtime.dashAt > 0.35 and runtime.dashStatus == "requested:waiting-game-client" then
        runtime.dashStatus = "no-dash-state-change"
    end

    local goalDistance = flat(movementGoal - position).Magnitude

    -- Auto shield when a chaser is too close
    maybeUseShield(position, threats, now)

    -- LETHAL CIRCLE: if catcher enters ring → dash away (priority over normal dash)
    local lethalFired = lethalCircleStep(position, direction, threats, now)

    if not lethalFired and shouldDash(position, threats, goalDistance) then
        local dashDir = chooseDashDirection(position, direction, threats)
        if runtime.objectBlocked and runtime.objectBlockDir.Magnitude > 0.05 then
            dashDir = runtime.objectBlockDir
        elseif runtime.obstacleHit and runtime.obstacleDir.Magnitude > 0.05 then
            dashDir = runtime.obstacleDir
        elseif runtime.sideGapDirection.Magnitude > 0.05 and os.clock() < runtime.sideGapUntil then
            dashDir = runtime.sideGapDirection
        elseif runtime.edgeRisk and runtime.edgeRecoveryDirection.Magnitude > 0.05 then
            dashDir = runtime.edgeRecoveryDirection
        elseif runtime.stuck and runtime.stuckRecoveryDirection.Magnitude > 0.05 then
            dashDir = runtime.stuckRecoveryDirection
        end
        requestDash(dashDir, now)
    end

end
local function refreshRunnerTargets(now)
    local rate = tonumber(SETTINGS.catcherReacquireRate) or 0.08
    if now - runtime.catcherTargetAt < rate then
        return
    end
    runtime.catcherTargetAt = now
    table.clear(runtime.catcherTargets)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Parent and player:GetAttribute("GameRole") == "Runner" and player:GetAttribute("RunState") == "Active" then
            local c = player.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if h and h.Health > 0 and r and c:GetAttribute("Ragdolled") ~= true then
                runtime.catcherTargets[#runtime.catcherTargets + 1] = player
            end
        end
    end
end

local function catcherVelocity(player, now)
    local root = getRoot(player)
    if not root then
        return Vector3.zero
    end
    local data = runtime.catcherVelocity[player]
    if not data then
        data = {velocity = flat(root.AssemblyLinearVelocity), time = now}
        runtime.catcherVelocity[player] = data
        return data.velocity
    end
    local raw = flat(root.AssemblyLinearVelocity)
    local dt = math.clamp(now - data.time, 0.01, 0.25)
    local alpha = math.clamp(dt * SETTINGS.catcherSmoothing, 0, 1)
    data.velocity = data.velocity:Lerp(raw, alpha)
    data.time = now
    return data.velocity
end

local function runnerSafeForCatcher(player)
    refreshSafezones()
    local root = getRoot(player)
    return root and currentZone(root.Position) ~= nil and (
        inZone(root.Position, safezone.a) or inZone(root.Position, safezone.b)
    )
end

local function estimateRunnerEscapePoint(position, velocity)
    refreshSafezones()
    local a, b = safezone.a, safezone.b
    if not a or not b then
        if velocity.Magnitude > 1 then
            return position + velocity.Unit * 28
        end
        return position
    end
    local inA = inZone(position, a)
    local inB = inZone(position, b)
    local targetZone = nil
    if inA then
        targetZone = b
    elseif inB then
        targetZone = a
    else
        -- outside: pick farther zone along velocity, else nearer opposite
        local da = flat(a.center - position).Magnitude
        local db = flat(b.center - position).Magnitude
        if velocity.Magnitude > 2 then
            local toA = flat(a.center - position)
            local toB = flat(b.center - position)
            targetZone = (toA:Dot(velocity) >= toB:Dot(velocity)) and a or b
        else
            targetZone = da >= db and a or b
        end
    end
    local goal = zoneDeepPoint and zoneDeepPoint(targetZone, targetZone == a and b or a, position.Y) or targetZone.center
    return goal or targetZone.center
end

local function selectCatcherTarget(now, myPosition)
    refreshRunnerTargets(now)
    local best, bestScore
    local currentScore
    local currentTarget = runtime.catcherTarget
    local chaseSpeed = math.max(getCatcherSpeed(), 1) * (SETTINGS.catcherChaseAggression or 1.2)
    local predT = math.clamp(SETTINGS.catcherPrediction + (runtime.ping or 0) * 0.55, 0.25, 1.25)

    for _, player in ipairs(runtime.catcherTargets) do
        local root = getRoot(player)
        if root then
            local position = root.Position
            local velocity = catcherVelocity(player, now)
            local escape = estimateRunnerEscapePoint(position, velocity)
            local toEscape = flat(escape - position)
            local escapeDir = toEscape.Magnitude > 0.05 and toEscape.Unit or (velocity.Magnitude > 0.05 and velocity.Unit or Vector3.zero)
            -- Dual prediction: physics + escape route
            local predicted = position + velocity * predT
            if escapeDir.Magnitude > 0.05 then
                local routeLead = math.min(toEscape.Magnitude, chaseSpeed * predT * 0.9)
                predicted = predicted:Lerp(position + escapeDir * routeLead, 0.55)
            end
            local distance = flat(position - myPosition).Magnitude
            local predictedDistance = flat(predicted - myPosition).Magnitude
            local interceptPoint = predicted
            local toIntercept = flat(interceptPoint - myPosition)
            local timeToReach = toIntercept.Magnitude / math.max(chaseSpeed, 1)
            local safe = runnerSafeForCatcher(player)
            local closing = distance - predictedDistance

            local score = predictedDistance * 0.95
                + math.min(timeToReach * 8.5, 26)
                + distance * 0.03

            if closing > 0.4 then
                score -= math.min(closing * 1.7, 18)
            end
            if SETTINGS.smartPriority and velocity.Magnitude >= 3 then
                score -= 10
            end
            if velocity.Magnitude >= 7 then
                score -= 6
            end
            if distance <= 12 then
                score -= 16
            elseif distance <= 20 then
                score -= 7
            elseif distance <= 32 then
                score -= 2
            end
            -- Prefer runners not already safe
            if safe then
                if SETTINGS.catcherIgnoreSafeRunners then
                    score += 90
                else
                    score += 12
                end
            end
            -- Bonus if we can cut them off before safezone
            if escapeDir.Magnitude > 0.05 then
                local myToEscape = flat(escape - myPosition)
                if myToEscape.Magnitude + 4 < toEscape.Magnitude then
                    score -= 9 -- we are closer to their goal than they are
                end
            end

            if player == currentTarget then
                currentScore = score
            end
            if not bestScore or score < bestScore then
                best = player
                bestScore = score
            end
        end
    end

    local stick = SETTINGS.catcherStickTarget ~= false
    local margin = tonumber(SETTINGS.catcherMaxRetargetScore) or 5
    if stick and currentTarget and currentScore and bestScore and currentTarget ~= best and currentScore <= bestScore + margin then
        best = currentTarget
    end

    runtime.catcherTarget = best
    return best
end

local function catcherDirection(root, predicted, dt, targetVelocity, targetRoot)
    local myPos = root.Position
    local toPred = flat(predicted - myPos)
    if toPred.Magnitude < 0.05 then
        return Vector3.zero
    end
    local direction = toPred.Unit
    local strength = math.clamp(SETTINGS.catcherInterceptStrength or 0.8, 0.3, 1.2)
    local speed = math.max(getCatcherSpeed(), 1) * (SETTINGS.catcherChaseAggression or 1.2)

    if SETTINGS.catcherCutOff ~= false then
        local dist = toPred.Magnitude
        local eta = dist / speed
        local lead = Vector3.zero
        if targetVelocity and targetVelocity.Magnitude > 1.5 then
            lead = targetVelocity * math.min(eta * 0.75, 1.1)
        end
        -- Aim toward estimated escape/safe path
        if targetRoot then
            local escape = estimateRunnerEscapePoint(targetRoot.Position, targetVelocity or Vector3.zero)
            local toEsc = flat(escape - myPos)
            if toEsc.Magnitude > 0.05 then
                local cutPoint = targetRoot.Position + (flat(escape - targetRoot.Position).Unit * math.min(20, toEsc.Magnitude * 0.45))
                cutPoint = cutPoint + lead * 0.5
                local toCut = flat(cutPoint - myPos)
                if toCut.Magnitude > 0.05 then
                    local w = math.clamp((dist / 32) * strength, 0.35, 0.9)
                    direction = (toPred.Unit * (1 - w) + toCut.Unit * w)
                    if direction.Magnitude > 0.05 then
                        direction = direction.Unit
                    else
                        direction = toPred.Unit
                    end
                end
            end
        elseif lead.Magnitude > 0.05 then
            local cut = flat(predicted + lead - myPos)
            if cut.Magnitude > 0.05 then
                local w = math.clamp((dist / 28) * strength, 0.3, 0.85)
                direction = (toPred.Unit * (1 - w) + cut.Unit * w).Unit
            end
        end
    end

    if SETTINGS.smoothTurn and runtime.catcherPath and runtime.catcherPath.Magnitude > 0.05 then
        local rate = math.max(SETTINGS.turnRateCatcher or 18, 1)
        -- Snap harder when close
        if toPred.Magnitude < 12 then
            rate *= 1.6
        end
        local alpha = math.clamp(1 - math.exp(-rate * math.max(dt, 0.01)), 0, 1)
        local blended = runtime.catcherPath:Lerp(direction, alpha)
        if blended.Magnitude > 0.05 then
            direction = blended.Unit
        end
    end
    runtime.catcherPath = direction
    return direction
end

local function tackleRunning()
    local c = getCharacter()
    return c and c:GetAttribute("TackleActive") == true
end

local function catcherAttack(target, now, root)
    if not target or not root or tackleRunning() then
        return
    end
    local targetRoot = getRoot(target)
    if not targetRoot then
        return
    end

    local targetVelocity = catcherVelocity(target, now)
    local ping = math.clamp(runtime.ping or 0, 0, 0.35)
    local meleeLead = (ContactCatchConfig.Windup or 0.15) + (ContactCatchConfig.ActiveDuration or 0.1) * 0.55 + ping
    local tackleLead = ping + 0.08
    local meleePos = targetRoot.Position + targetVelocity * meleeLead
    local tacklePos = targetRoot.Position + targetVelocity * tackleLead
    local distNow = flat(targetRoot.Position - root.Position).Magnitude
    local distMelee = flat(meleePos - root.Position).Magnitude
    local distTackle = flat(tacklePos - root.Position).Magnitude

    local meleeReady = SETTINGS.autoMelee and now - runtime.lastMelee >= SETTINGS.meleeCooldown
        and distMelee <= SETTINGS.meleeRange
    local tackleReady = SETTINGS.autoTackle and now - runtime.lastTackle >= SETTINGS.tackleCooldown
        and distTackle <= SETTINGS.tackleRange

    -- Extra: if already overlapping hard, force melee/tackle attempt
    if distNow <= 7.5 and SETTINGS.autoMelee and now - runtime.lastMelee >= 0.15 then
        meleeReady = true
    end
    if distNow <= 11 and SETTINGS.autoTackle and now - runtime.lastTackle >= 0.45 then
        tackleReady = true
    end

    local function doTackle()
        pcall(function()
            if TacklePrediction and TacklePrediction.request then
                TacklePrediction.request()
            end
        end)
        runtime.lastTackle = now
    end
    local function doMelee()
        runtime.meleeId += 1
        pcall(function()
            MeleeEvent:FireServer(runtime.meleeId)
        end)
        runtime.lastMelee = now
    end

    if SETTINGS.catcherAttackPriority == "Tackle First" then
        if tackleReady then doTackle(); return end
        if meleeReady then doMelee() end
    elseif SETTINGS.catcherAttackPriority == "Melee First" then
        if meleeReady then doMelee(); return end
        if tackleReady then doTackle() end
    else
        -- Smart: tackle escaping/fast runners, melee when glued close
        local escaping = targetVelocity.Magnitude >= 3.8 or (distNow > 7 and distTackle < distNow - 0.5)
        if distNow <= 8 and meleeReady then
            doMelee()
        elseif escaping and tackleReady then
            doTackle()
        elseif meleeReady then
            doMelee()
        elseif tackleReady then
            doTackle()
        end
    end
end

local function catcherStep(now, dt)
    if not isCatcherActive() then
        runtime.catcherTarget = nil
        runtime.catcherPath = Vector3.zero
        return
    end
    local root = getRoot()
    local hum = getHumanoid()
    if not root or not hum or hum.Health <= 0 or hum.PlatformStand or hum.Sit then
        return
    end
    refreshPing(now)
    local needsTarget = SETTINGS.catcherChase or SETTINGS.autoTackle or SETTINGS.autoMelee or SETTINGS.followTarget
    if not needsTarget then
        runtime.catcherTarget = nil
        runtime.catcherPath = Vector3.zero
        return
    end

    local target = selectCatcherTarget(now, root.Position)
    if not target then
        runtime.catcherTarget = nil
        return
    end
    local targetRoot = getRoot(target)
    if not targetRoot then
        runtime.catcherTarget = nil
        return
    end

    local velocity = catcherVelocity(target, now)
    local slider = math.clamp(tonumber(SETTINGS.catcherPredSlider) or 70, 0, 100) / 100
    -- Map slider: 0 = weak follow, 1 = max intercept lead in FRONT of runner
    local predT = math.clamp(
        (0.25 + slider * 0.95) + (runtime.ping or 0) * (0.35 + slider * 0.4),
        0.2,
        1.4
    )
    SETTINGS.catcherPrediction = predT
    SETTINGS.catcherInterceptStrength = 0.35 + slider * 0.85
    SETTINGS.catcherChaseAggression = 1.0 + slider * 0.45

    -- At high slider, force speed multiplier toward 1.2
    if slider >= 0.99 then
        SETTINGS.catcherCustomSpeed = true
        SETTINGS.catcherSpeedMultiplier = 1.2
    elseif slider >= 0.7 then
        SETTINGS.catcherCustomSpeed = true
        SETTINGS.catcherSpeedMultiplier = 1.0 + (slider - 0.7) / 0.3 * 0.2
    end

    local escape = estimateRunnerEscapePoint(targetRoot.Position, velocity)
    local toEsc = flat(escape - targetRoot.Position)
    local predicted = targetRoot.Position + velocity * predT

    -- Run at the FRONT of the person: lead along velocity + escape
    if velocity.Magnitude > 1.2 then
        local frontLead = velocity.Unit * (6 + slider * 22)
        predicted = predicted + frontLead * slider
    end
    if toEsc.Magnitude > 0.05 then
        local routeLead = math.min(toEsc.Magnitude, getCatcherSpeed() * predT * (0.6 + slider * 0.6))
        predicted = predicted:Lerp(targetRoot.Position + toEsc.Unit * routeLead, 0.35 + slider * 0.5)
    end
    local direction = catcherDirection(root, predicted, dt, velocity, targetRoot)

    if SETTINGS.catcherChase and direction.Magnitude > 0.05 then
        hum.AutoRotate = true
        hum:Move(direction, false)
    end

    if SETTINGS.autoTackle or SETTINGS.autoMelee then
        catcherAttack(target, now, root)
    end

    if SETTINGS.followTarget then
        local camera = workspace.CurrentCamera
        if camera then
            camera.CFrame = camera.CFrame:Lerp(
                CFrame.lookAt(camera.CFrame.Position, predicted + Vector3.new(0, 1.5, 0)),
                math.clamp(SETTINGS.cameraResponse, 0.01, 1)
            )
        end
    end
end

local function ensurePart(store, key, size, color, transparency)
    local part = store[key]
    if part and part.Parent then
        return part
    end
    part = Instance.new("Part")
    part.Name = "CoH_Utility"
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.new(size, size, size)
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.Material = Enum.Material.ForceField
    part.Color = color
    part.Transparency = transparency
    part.Parent = workspace
    store[key] = part
    return part
end

local function cleanupVisuals()
    if visuals.goal and visuals.goal.Parent then
        visuals.goal:Destroy()
    end
    visuals.goal = nil
    for key, part in pairs(visuals.threats) do
        if part.Parent then
            part:Destroy()
        end
        visuals.threats[key] = nil
    end
    for key, part in pairs(visuals.hitboxes) do
        if part.Parent then
            part:Destroy()
        end
        visuals.hitboxes[key] = nil
    end
end

local function getGuiText(gui)
    if not gui then
        return ""
    end
    local ok, value = pcall(function()
        if gui:IsA("TextButton") or gui:IsA("TextLabel") then
            return gui.Text or ""
        end
        return gui:GetAttribute("Text") or ""
    end)
    return ok and tostring(value or "") or ""
end

local function wheelNameScore(gui, mode)
    if not gui or not gui:IsA("GuiButton") then
        return -math.huge
    end
    local name = string.lower(gui.Name or "")
    local text = string.lower(getGuiText(gui))
    local all = name .. " " .. text
    local score = 0

    if mode == "spin" then
        if all:find("spin", 1, true) then score += 100 end
        if all:find("free", 1, true) then score += 20 end
        if all:find("roll", 1, true) then score += 12 end
        if all:find("claim", 1, true) then score -= 25 end
        if all:find("close", 1, true) then score -= 80 end
        if all:find("back", 1, true) then score -= 60 end
    else
        if all:find("spin", 1, true) then score += 90 end
        if all:find("wheel", 1, true) then score += 70 end
        if all:find("daily", 1, true) then score += 10 end
        if all:find("emote", 1, true) then score -= 100 end
        if all:find("close", 1, true) then score -= 50 end
    end

    if not gui.Visible then score -= 100 end
    if not gui.Active then score -= 20 end
    return score
end

local function findWheelButton(mode)
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then
        return nil
    end

    local best, bestScore = nil, -math.huge
    local ok, descendants = pcall(function()
        return playerGui:GetDescendants()
    end)
    if not ok then
        return nil
    end

    for _, gui in ipairs(descendants) do
        if gui:IsA("GuiButton") and gui.Visible and gui.Active then
            local score = wheelNameScore(gui, mode)
            if score > bestScore then
                best, bestScore = gui, score
            end
        end
    end

    if bestScore >= (mode == "spin" and 90 or 70) then
        return best
    end

    return nil
end


local function guiContextText(gui, depth)
    local parts = {}
    local current = gui
    local levels = depth or 5
    for _ = 1, levels do
        if not current then
            break
        end
        local name = tostring(current.Name or "")
        local text = getGuiText(current)
        if name ~= "" then
            table.insert(parts, name)
        end
        if text ~= "" then
            table.insert(parts, text)
        end
        current = current.Parent
    end
    return string.lower(table.concat(parts, " "))
end

local function getGuiLabelText(gui)
    local direct = getGuiText(gui)
    if direct ~= "" then
        return direct
    end

    local ok, descendants = pcall(function()
        return gui:GetDescendants()
    end)
    if not ok then
        return ""
    end

    for index = 1, math.min(#descendants, 12) do
        local child = descendants[index]
        if child:IsA("TextLabel") or child:IsA("TextButton") then
            local text = tostring(child.Text or "")
            if text ~= "" then
                return text
            end
        end
    end

    return ""
end

local function requestJourneyState(force)
    local now = os.clock()
    if not force and now - runtime.journeyRequestAt < 1.5 then
        return false
    end
    runtime.journeyRequestAt = now
    local ok = pcall(function()
        JourneyEvent:FireServer("Get")
    end)
    if not ok then
        runtime.journeyStatus = "Journey state request failed"
        return false
    end
    return true
end

local function journeyClaimableCount()
    if not runtime.journeyLoaded then
        return 0
    end

    local trackId = JourneyConfig.TrackId
    local tier = math.max(1, tonumber(runtime.journeyTier) or 1)
    local premium = runtime.journeyPremium == true
    local claims = runtime.journeyClaims or {}
    local count = 0

    for index = 1, tier do
        local rewardTier = JourneyConfig.Rewards[index]
        if rewardTier then
            local freeReward = rewardTier.Free
            if freeReward and claims[trackId .. ":" .. tostring(freeReward.Key)] ~= true then
                count += 1
            end
            if premium then
                local premiumReward = rewardTier.Premium
                if premiumReward and claims[trackId .. ":" .. tostring(premiumReward.Key)] ~= true then
                    count += 1
                end
            end
        end
    end

    return count
end

local function journeyClaimOnce(manual)
    if not SETTINGS.autoClaimJourneyRewards and not manual then
        runtime.journeyStatus = "disabled"
        return false
    end

    if LocalPlayer:GetAttribute("InMatch") == true then
        runtime.journeyStatus = "waiting for lobby"
        return false
    end

    local now = os.clock()
    if now < (runtime.journeyNextClaimAt or -math.huge) then
        return false
    end

    if runtime.journeyClaimInFlight then
        runtime.journeyStatus = "claim request pending"
        return false
    end

    if not runtime.journeyLoaded then
        runtime.journeyManualPending = manual == true or runtime.journeyManualPending
        runtime.journeyStatus = "loading journey state"
        requestJourneyState(true)
        return false
    end

    local seasonId = runtime.journeySeasonId or JourneyConfig.SeasonId
    if type(seasonId) ~= "string" or seasonId == "" then
        runtime.journeyStatus = "season unavailable"
        return false
    end

    local available = journeyClaimableCount()
    if available <= 0 and not manual then
        runtime.journeyStatus = "no claimable rewards"
        runtime.journeyNextClaimAt = now + 2.5
        return false
    end

    runtime.journeyClaimInFlight = true
    runtime.journeyManualPending = false
    runtime.journeyLastClaimAt = now
    runtime.journeyNextClaimAt = now + 2.5
    runtime.journeyStatus = available > 0 and string.format("claiming %d reward%s", available, available == 1 and "" or "s") or "claiming available rewards"

    local fired = pcall(function()
        JourneyEvent:FireServer("ClaimAll", nil, seasonId)
    end)

    if not fired then
        runtime.journeyClaimInFlight = false
        runtime.journeyStatus = "claim request failed"
        runtime.journeyNextClaimAt = now + 1
        return false
    end

    task.delay(1.25, function()
        if runtime.journeyClaimInFlight then
            runtime.journeyClaimInFlight = false
            runtime.journeyStatus = "waiting for confirmation"
            requestJourneyState(true)
        end
    end)

    return true
end

local function getSelectedMapSlot()
    local selections = SETTINGS.mapVoteSelections or {}
    local selected = selections[1]
    if selected and table.find(MAP_VOTE_SLOT_IDS, selected) then
        return selected
    end
    return nil
end

local function setDebugError(value)
    runtime.debugLastError = tostring(value or "")
    runtime.debugLastErrorAt = os.clock()
end

local function getDebugGui()
    if runtime.debugGui and runtime.debugGui.Parent and runtime.debugLabel and runtime.debugLabel.Parent then
        return runtime.debugGui, runtime.debugLabel
    end

    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
    if not playerGui then
        return nil, nil
    end

    local old = playerGui:FindFirstChild("CoH_FullDebug")
    if old then
        old:Destroy()
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "CoH_FullDebug"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9999
    gui.Enabled = false
    gui.Parent = playerGui

    local frame = Instance.new("Frame")
    frame.Name = "Panel"
    frame.Size = UDim2.fromOffset(470, 360)
    frame.Position = UDim2.fromOffset(10, 70)
    frame.BackgroundTransparency = 0.12
    frame.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame

    local label = Instance.new("TextLabel")
    label.Name = "Status"
    label.Size = UDim2.new(1, -20, 1, -20)
    label.Position = UDim2.fromOffset(10, 10)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(235, 240, 250)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.Font = Enum.Font.Code
    label.TextSize = 12
    label.TextWrapped = false
    label.Text = "Huss Valley | FULL DEBUG"
    label.Parent = frame

    runtime.debugGui = gui
    runtime.debugLabel = label
    return gui, label
end

local function updateDebugPanel(now)
    if not runtime.debugEnabled then
        if runtime.debugGui then
            runtime.debugGui.Enabled = false
        end
        return
    end

    local gui, label = getDebugGui()
    if not gui or not label then
        return
    end

    gui.Enabled = true

    local character = getCharacter()
    local humanoid = getHumanoid()
    local root = getRoot()
    local position = root and root.Position or Vector3.zero
    local goalDistance = runtime.goal and flat(runtime.goal - position).Magnitude or -1
    local speed = humanoid and humanoid.WalkSpeed or -1
    local health = humanoid and humanoid.Health or -1
    local safeA = safezone.a and safezone.a.name or "nil"
    local safeB = safezone.b and safezone.b.name or "nil"
    local threat = runtime.threats[1]
    local errorText = runtime.debugLastError ~= nil and runtime.debugLastError ~= "" and runtime.debugLastError or "none"
    local errorAge = runtime.debugLastErrorAt > 0 and math.max(0, now - runtime.debugLastErrorAt) or -1
    local wheelStateAge = runtime.wheelLastStateAt > 0 and math.max(0, now - runtime.wheelLastStateAt) or -1
    local journeyAge = runtime.journeyLastStateAt > 0 and math.max(0, now - runtime.journeyLastStateAt) or -1
    local mapAge = runtime.mapVoteLastStateAt > 0 and math.max(0, now - runtime.mapVoteLastStateAt) or -1
    local selectedMap = getSelectedMapSlot() or "none"
    local path = runtime.path or Vector3.zero

    label.Text = table.concat({
        "Huss Valley | FULL DEBUG",
        string.format("Role=%s | RunState=%s | InMatch=%s | ClientReady=%s", tostring(getRole()), tostring(getRunState()), tostring(LocalPlayer:GetAttribute("InMatch")), tostring(LocalPlayer:GetAttribute("ClientReady"))),
        string.format("MovementLocked=%s | Ragdolled=%s | GearMotion=%s | HP=%.1f | WalkSpeed=%.1f", tostring(character and character:GetAttribute("MovementLocked")), tostring(character and character:GetAttribute("Ragdolled")), tostring(character and character:GetAttribute("GearMotion")), health, speed),
        string.format("Position=%.1f, %.1f, %.1f | GoalMode=%s | GoalDistance=%.1f", position.X, position.Y, position.Z, tostring(runtime.goalMode), goalDistance),
        string.format("SafeA=%s | SafeB=%s | Cached=%s", safeA, safeB, tostring(safezone.cached)),
        string.format("Route=%s -> %s | Complete=%s | Stuck=%s | EdgeRisk=%s", tostring(runtime.routeStartSide or "none"), tostring(runtime.routeTargetSide or "none"), tostring(runtime.routeComplete), tostring(runtime.stuck), tostring(runtime.edgeRisk)),
        string.format("Assist=%s | Revive=%s | Gem=%s | SideGap=%s", tostring(runtime.assistMode or "none"), runtime.reviveStarted and "started" or "idle", runtime.gemTarget and runtime.gemTarget.Parent and runtime.gemTarget.Name or "none", runtime.sideGapReason ~= "" and runtime.sideGapReason or "none"),
        string.format("Threats=%d | Threat0=%s", #runtime.threats, threat and string.format("d=%.1f gap=%.1f t=%.2f risk=%s", threat.distance or -1, threat.interceptGap or -1, threat.interceptTime or -1, tostring(threat.collisionRisk)) or "none"),
        string.format("Dash=%s | DashCount=%s | Path=%.2f, %.2f", tostring(runtime.dashStatus), tostring(runtime.dashLastCount), path.X, path.Z),
        string.format("CatcherTarget=%s | Chase=%s | Tackle=%s | Melee=%s", runtime.catcherTarget and runtime.catcherTarget.Name or "none", tostring(SETTINGS.catcherChase), tostring(SETTINGS.autoTackle), tostring(SETTINGS.autoMelee)),
        string.format("Wheel=%s | Credits=%d | Spins=%d | Spinning=%s | StateAge=%.2fs", tostring(runtime.wheelStatus), math.floor(tonumber(runtime.wheelCredits) or 0), tonumber(runtime.wheelSpinCount) or 0, tostring(runtime.wheelSpinning), wheelStateAge),
        string.format("Journey=%s | Loaded=%s | Tier=%d | Claims=%d | StateAge=%.2fs", tostring(runtime.journeyStatus), tostring(runtime.journeyLoaded), tonumber(runtime.journeyTier) or 1, tonumber(runtime.journeyClaimCount) or 0, journeyAge),
        string.format("MapVote=%s | Phase=%s | Selected=%s | StateAge=%.2fs", tostring(runtime.mapVoteStatus), tostring(runtime.mapVotePhase), selectedMap, mapAge),
        string.format("AutoRun=%s | AutoSpin=%s | AutoClaim=%s | AutoVote=%s", tostring(SETTINGS.runnerEnabled), tostring(SETTINGS.autoSpinWheel), tostring(SETTINGS.autoClaimJourneyRewards), tostring(SETTINGS.autoMapVote)),
        string.format("Ping=%d ms | LastErrorAge=%.2fs | LastError=%s", math.floor((tonumber(runtime.ping) or 0) * 1000 + 0.5), errorAge, errorText),
    }, "\n")
end


local function readMapVoteState()
    if not MapVoteState or not MapVoteState:IsA("StringValue") then
        runtime.mapVoteOpen = false
        runtime.mapVotePhase = "Unavailable"
        return nil
    end

    local ok, state = pcall(function()
        return HttpService:JSONDecode(MapVoteState.Value)
    end)
    if not ok or type(state) ~= "table" then
        runtime.mapVoteOpen = false
        runtime.mapVotePhase = "Waiting"
        return nil
    end

    local options = type(state.options) == "table" and state.options or {}
    local ids = {}
    for index = 1, math.min(#options, #MAP_VOTE_SLOT_IDS) do
        local option = options[index]
        if type(option) == "table" then
            ids[index] = option.id or option.Id or option.key or option.Key
        end
    end

    runtime.mapVoteOptionIds = ids
    runtime.mapVoteToken = state.token
    runtime.mapVotePhase = tostring(state.phase or "Waiting")
    runtime.mapVoteOpen = runtime.mapVotePhase == "Voting"
    runtime.mapVoteLastStateAt = os.clock()
    return state
end

local function mapVoteOnce(manual)
    if not SETTINGS.autoMapVote and not manual then
        runtime.mapVoteStatus = "disabled"
        return false
    end

    if LocalPlayer:GetAttribute("InMatch") == true then
        runtime.mapVoteStatus = "waiting for lobby"
        return false
    end

    if LocalPlayer:GetAttribute("ClientReady") ~= true then
        runtime.mapVoteStatus = "waiting for client"
        return false
    end

    if LocalPlayer:GetAttribute("AFK") == true then
        runtime.mapVoteStatus = "waiting - AFK"
        return false
    end

    if Session:GetAttribute("GlobalPaused") == true then
        runtime.mapVoteStatus = "paused"
        return false
    end

    local state = readMapVoteState()
    if not state or runtime.mapVotePhase ~= "Voting" then
        runtime.mapVoteStatus = "waiting for vote"
        return false
    end

    local selected = getSelectedMapSlot()
    if not selected then
        runtime.mapVoteStatus = "choose Map 1, Map 2, or Map 3"
        return false
    end

    local index = table.find(MAP_VOTE_SLOT_IDS, selected)
    local optionId = index and runtime.mapVoteOptionIds[index]
    if optionId == nil then
        runtime.mapVoteStatus = selected .. " is unavailable"
        return false
    end

    local token = runtime.mapVoteToken
    if token == nil then
        runtime.mapVoteStatus = "vote token unavailable"
        return false
    end

    local votes = type(state.votes) == "table" and state.votes or nil
    local currentVote = votes and (votes[tostring(LocalPlayer.UserId)] or votes[LocalPlayer.UserId]) or nil
    if currentVote == optionId then
        runtime.mapVoteStatus = selected .. " already selected"
        return true
    end

    local now = os.clock()
    if now - runtime.mapVoteLastActionAt < 0.75 then
        return false
    end

    local fired = pcall(function()
        MapVoteEvent:FireServer("Vote", optionId, token)
    end)

    if not fired then
        runtime.mapVoteStatus = "vote request failed"
        return false
    end

    runtime.mapVoteLastActionAt = now
    runtime.mapVoteStatus = selected .. " vote sent"
    if SETTINGS.mapVoteAnnounce then
        pcall(function()
            WindUI:Notify({
                Title = "Map Vote",
                Content = selected .. " selected.",
                Duration = 2.5,
                Icon = "map",
            })
        end)
    end
    return true
end

local function wheelServerNow()
    local ok, value = pcall(function()
        return workspace:GetServerTimeNow()
    end)
    if ok and type(value) == "number" then
        return value
    end
    return os.time()
end

local function wheelCooldownRemaining()
    local nextFreeAt = tonumber(runtime.wheelNextFreeAt) or 0
    if nextFreeAt <= 0 then
        return 0
    end
    if nextFreeAt < 100000000 then
        return math.max(0, nextFreeAt)
    end
    return math.max(0, nextFreeAt - wheelServerNow())
end

local function wheelUpdateStatus(status)
    runtime.wheelStatus = tostring(status or runtime.wheelStatus or "waiting")
    runtime.wheelStatusAt = os.clock()
end

local function wheelRequestState(now, force)
    if not force and now - runtime.wheelStateRequestAt < 1.25 then
        return false
    end

    runtime.wheelStateRequestAt = now
    local ok = pcall(function()
        SpinWheelEvent:FireServer("State")
    end)
    runtime.wheelEventReady = ok

    if ok then
        return true
    end

    wheelUpdateStatus("state request failed")
    return false
end

local function wheelApplyState(payload)
    if type(payload) ~= "table" then
        return
    end
    runtime.wheelCredits = tonumber(payload.credits) or 0
    runtime.wheelNextFreeAt = tonumber(payload.nextFreeAt) or 0
    runtime.wheelPurchasesAvailable = payload.purchasesAvailable == true
    runtime.wheelDiscountAvailable = payload.discountAvailable == true
end

local function wheelCanSpinNow(manual)
    if not SETTINGS.autoSpinWheel and not manual then
        return false, "disabled"
    end

    if LocalPlayer:GetAttribute("InMatch") == true then
        return false, "cannot spin in match"
    end

    if runtime.wheelSpinning then
        return false, "spinning"
    end

    local now = os.clock()
    local nextAttempt = tonumber(runtime.wheelNextAttemptAt) or -math.huge
    if now < nextAttempt then
        return false, string.format("cooldown %.1fs", nextAttempt - now)
    end

    local minimum = math.max(1, math.floor(tonumber(SETTINGS.wheelMinimumCredits) or 1))
    local credits = math.floor(tonumber(runtime.wheelCredits) or 0)
    if credits < minimum then
        return false, string.format("not enough credits (%d/%d)", credits, minimum)
    end

    return true, "ready"
end

local function wheelNotify(title, content, icon)
    if not SETTINGS.wheelAnnounce then
        return
    end
    pcall(function()
        WindUI:Notify({
            Title = title,
            Content = content,
            Duration = 2.5,
            Icon = icon or "circle-dot",
        })
    end)
end

local function wheelSpinOnce(manual)
    local allowed, reason = wheelCanSpinNow(manual)
    if not allowed then
        wheelUpdateStatus(reason)
        return false
    end

    local now = os.clock()
    local delay = math.clamp(tonumber(SETTINGS.wheelSpinInterval) or 6, 5.5, 30)
    runtime.wheelSpinning = true
    runtime.wheelSpinRequestAt = now
    runtime.wheelNextAttemptAt = now + delay
    runtime.wheelActionAt = now
    runtime.wheelSpinCount += 1
    wheelUpdateStatus("spin requested")

    local fired = pcall(function()
        SpinWheelEvent:FireServer("Spin")
    end)

    if not fired then
        runtime.wheelSpinning = false
        runtime.wheelNextAttemptAt = now + 1
        wheelUpdateStatus("spin request failed")
        return false
    end

    if manual then
        wheelNotify("Wheel", "Spin request sent.", "zap")
    else
        wheelNotify("Auto Spin", string.format("Spin #%d fired.", runtime.wheelSpinCount), "circle-dot")
    end

    task.delay(0.85, function()
        runtime.wheelSpinning = false
        wheelRequestState(os.clock(), true)
    end)

    return true
end

local function autoSpinWheelStep(now)
    if not SETTINGS.autoSpinWheel then
        wheelUpdateStatus("disabled")
        return
    end

    wheelRequestState(now, false)

    local allowed, reason = wheelCanSpinNow(false)
    if allowed then
        wheelSpinOnce(false)
        return
    end

    wheelUpdateStatus(reason)
end

local function utilityStep(now)
    if now - runtime.utilityTick < 0.25 then
        return
    end
    runtime.utilityTick = now
    if SETTINGS.autoSpinWheel then
        autoSpinWheelStep(now)
    end
    if SETTINGS.showThreats or SETTINGS.showThreatUtility then
        if isRunnerActive() then
            local root = getRoot()
            local threats = root and updateThreats(now, root.Position) or {}
            for i = 1, math.min(#threats, 8) do
                local threat = threats[i]
                local part = ensurePart(visuals.threats, i, threat.danger * 2, Color3.fromRGB(255, 90, 90), 0.82)
                part.CFrame = CFrame.new(threat.position)
            end
            for i = #threats + 1, #visuals.threats do
                local part = visuals.threats[i]
                if part and part.Parent then
                    part:Destroy()
                end
                visuals.threats[i] = nil
            end
        end
    else
        for i, part in pairs(visuals.threats) do
            if part.Parent then
                part:Destroy()
            end
            visuals.threats[i] = nil
        end
    end

    local goalEnabled = SETTINGS.showGoal and SETTINGS.showGoalUtility
    if goalEnabled and runtime.goal then
        local part = visuals.goal
        if not part or not part.Parent then
            part = Instance.new("Part")
            part.Name = "CoH_Goal"
            part.Shape = Enum.PartType.Ball
            part.Size = Vector3.new(2.5, 2.5, 2.5)
            part.Anchored = true
            part.CanCollide = false
            part.CanTouch = false
            part.CanQuery = false
            part.CastShadow = false
            part.Material = Enum.Material.ForceField
            part.Color = Color3.fromRGB(80, 200, 255)
            part.Transparency = 0.45
            part.Parent = workspace
            visuals.goal = part
        end
        part.CFrame = CFrame.new(runtime.goal)
    elseif visuals.goal then
        if visuals.goal.Parent then
            visuals.goal:Destroy()
        end
        visuals.goal = nil
    end

    if SETTINGS.showHitboxes then
        local role = getRole()
        local seen = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Parent then
                local targetRole = player:GetAttribute("GameRole")
                local relevant = (role == "Runner" and targetRole == "Catcher") or (role == "Catcher" and targetRole == "Runner")
                local root = relevant and getRoot(player) or nil
                if root then
                    seen[player] = true
                    local part = visuals.hitboxes[player]
                    if not part or not part.Parent then
                        part = Instance.new("Part")
                        part.Name = "CoH_Hitbox"
                        part.Shape = Enum.PartType.Ball
                        part.Anchored = true
                        part.CanCollide = false
                        part.CanTouch = false
                        part.CanQuery = false
                        part.CastShadow = false
                        part.Material = Enum.Material.ForceField
                        part.Color = Color3.fromRGB(255, 180, 80)
                        part.Transparency = 0.75
                        part.Parent = workspace
                        visuals.hitboxes[player] = part
                    end
                    local radius = ContactCatchConfig.RunnerRadius * 2
                    part.Size = Vector3.new(radius, radius, radius)
                    part.CFrame = CFrame.new(root.Position)
                end
            end
        end
        for player, part in pairs(visuals.hitboxes) do
            if not seen[player] then
                if part.Parent then
                    part:Destroy()
                end
                visuals.hitboxes[player] = nil
            end
        end
    else
        for player, part in pairs(visuals.hitboxes) do
            if part.Parent then
                part:Destroy()
            end
            visuals.hitboxes[player] = nil
        end
    end
end

ArmoryEvent.OnClientEvent:Connect(function(kind, state)
    if kind == "State" and type(state) == "table" then
        runtime.armory = state
        runtime.armory.abilities = runtime.armory.abilities or {}
    end
end)

RescueEvent.OnClientEvent:Connect(function(kind, id)
    if kind == "Cancelled" and runtime.reviveTarget and runtime.reviveTarget.UserId == id then
        runtime.reviveStarted = false
        runtime.reviveStartAt = 0
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    runtime.profile = nil
    runtime.profileRole = nil
    runtime.lastMovePosition = nil
    runtime.moveCommandAt = -math.huge
    runtime.goal = nil
    runtime.goalMode = "SafeZone"
    runtime.goalSide = nil
    runtime.routeActive = false
    runtime.routeComplete = false
    runtime.routeStartSide = nil
    runtime.routeTargetSide = nil
    runtime.routeCompletePosition = nil
    runtime.routeCompleteAt = -math.huge
    runtime.gemTarget = nil
    runtime.reviveTarget = nil
    runtime.reviveStarted = false
    runtime.reviveStartAt = 0
    runtime.threatHistory = {}
    runtime.threats = {}
    runtime.catchers = {}
    runtime.catcherTargets = {}
    runtime.dashAt = -math.huge
    runtime.dashStatus = "idle"
    runtime.dashLastRequestAt = -math.huge
    runtime.dashLastCount = nil
    runtime.edgeRecoveryDirection = Vector3.zero
    runtime.edgeRecoveryUntil = -math.huge
    runtime.stuckRecoveryDirection = Vector3.zero
    runtime.stuckRecoveryUntil = -math.huge
    runtime.armoryAt = -math.huge
    runtime.armory = {loaded = false, abilities = {}}
    runtime.wheelScanAt = -math.huge
    runtime.wheelActionAt = -math.huge
    runtime.wheelStatus = SETTINGS.autoSpinWheel and "starting" or "disabled"
    runtime.wheelLastButton = nil
    runtime.wheelCredits = 0
    runtime.wheelNextFreeAt = 0
    runtime.wheelPurchasesAvailable = false
    runtime.wheelDiscountAvailable = false
    runtime.wheelStateRequestAt = -math.huge
    runtime.wheelSpinRequestAt = -math.huge
    runtime.wheelNextAttemptAt = -math.huge
    runtime.wheelEventReady = false
    runtime.wheelSpinning = false
    runtime.wheelLastStateAt = -math.huge
    runtime.wheelStatusAt = -math.huge
    runtime.wheelMinimumCredits = 1
end)

do
    local handle = Game:FindFirstChild("ActiveMap")
    if handle and handle:IsA("ObjectValue") then
        handle.Changed:Connect(function()
            safezone.cached = false
            safezone.map = nil
            runtime.mapCache = nil
            runtime.mapCacheAt = -math.huge
            runtime.safeCheckAt = -math.huge
            runtime.safeCheckPosition = nil
            edgeRayCache.map = nil
            edgeRayCache.params = nil
            runtime.goal = nil
            runtime.goalSide = nil
            runtime.routeActive = false
            runtime.routeComplete = false
            runtime.routeStartSide = nil
            runtime.routeTargetSide = nil
            runtime.routeCompletePosition = nil
            runtime.routeCompleteAt = -math.huge
        end)
    end
end

pcall(function()
    ArmoryEvent:FireServer("Get")
end)

task.spawn(function()
    pcall(function()
        local GemEvent = COH:WaitForChild("Collectibles"):WaitForChild("GemEvent")
        GemEvent:FireServer("Sync")
    end)
end)

SpinWheelEvent.OnClientEvent:Connect(function(kind, payload)
    if kind == "State" and type(payload) == "table" then
        wheelApplyState(payload)
        runtime.wheelLastStateAt = os.clock()
        if payload.result or payload.message then
            runtime.wheelSpinning = false
        end
        if SETTINGS.autoSpinWheel then
            local credits = tonumber(runtime.wheelCredits) or 0
            local minimum = math.max(1, math.floor(tonumber(SETTINGS.wheelMinimumCredits) or 1))
            if credits >= minimum then
                wheelUpdateStatus("ready")
            else
                wheelUpdateStatus(string.format("waiting - credits %d/%d", math.floor(credits), minimum))
            end
            task.defer(function()
                if SETTINGS.autoSpinWheel and LocalPlayer:GetAttribute("InMatch") ~= true then
                    autoSpinWheelStep(os.clock())
                end
            end)
        end
        return
    end

    if kind == "PromptProduct" then
        runtime.wheelPurchasesAvailable = true
        wheelUpdateStatus("free credits unavailable")
        return
    end

    if type(kind) == "table" and payload == nil then
        wheelApplyState(kind)
        if SETTINGS.autoSpinWheel then
            wheelUpdateStatus("state refreshed")
            task.defer(function()
                autoSpinWheelStep(os.clock())
            end)
        end
    end
end)

local function isLobbyForAFKOverride()
    return SETTINGS.disableBuiltinAFK and LocalPlayer:GetAttribute("InMatch") ~= true
end

local function forceBuiltinAFKOff(reason)
    if not isLobbyForAFKOverride() then
        runtime.afkOverrideInLobby = false
        if not SETTINGS.disableBuiltinAFK then
            runtime.afkOverrideStatus = "disabled"
        end
        return false
    end

    runtime.afkOverrideInLobby = true

    local now = os.clock()
    if reason ~= "attribute" and now - runtime.afkOverrideLastRequestAt < runtime.afkOverrideRequestInterval then
        return false
    end

    local ok, err = pcall(function()
        PlayerPreferences:FireServer("SetAFK", false)
    end)

    runtime.afkOverrideLastRequestAt = now

    if ok then
        runtime.afkOverrideRequestCount = (runtime.afkOverrideRequestCount or 0) + 1
        runtime.afkOverrideStatus = "AFK OFF"
        return true
    end

    runtime.afkOverrideStatus = "request failed"
    return false
end

LocalPlayer:GetAttributeChangedSignal("AFK"):Connect(function()
    if not SETTINGS.disableBuiltinAFK then
        runtime.afkOverrideStatus = "disabled"
        return
    end

    if LocalPlayer:GetAttribute("InMatch") == true then
        runtime.afkOverrideInLobby = false
        runtime.afkOverrideStatus = "in match"
        return
    end

    if LocalPlayer:GetAttribute("AFK") == true then
        forceBuiltinAFKOff("attribute")
    else
        runtime.afkOverrideStatus = "AFK OFF confirmed"
    end
end)

LocalPlayer:GetAttributeChangedSignal("InMatch"):Connect(function()
    if not SETTINGS.disableBuiltinAFK then
        return
    end

    if LocalPlayer:GetAttribute("InMatch") == true then
        runtime.afkOverrideInLobby = false
        runtime.afkOverrideStatus = "in match"
    else
        runtime.afkOverrideInLobby = true
        runtime.afkOverrideLastRequestAt = -math.huge
        forceBuiltinAFKOff("lobby")
    end
end)

task.spawn(function()
    while LocalPlayer.Parent do
        task.wait(0.5)
        if SETTINGS.disableBuiltinAFK then
            if LocalPlayer:GetAttribute("InMatch") == true then
                runtime.afkOverrideInLobby = false
                runtime.afkOverrideStatus = "in match"
            else
                runtime.afkOverrideInLobby = true
                forceBuiltinAFKOff("poll")
            end
        end
    end
end)




-- ============================================================================
-- SILO MENU ADAPTER
-- The script below was written for the Orion UI library (Window:MakeTab, Tab:AddToggle...).
-- This adapter implements that API and registers every control as a SILO feature.
-- Like Orion, toggles and sliders call their callback once with the default value when created.
-- ============================================================================
local SILO_API, OrionLib
do
SILO_API = { Features = {} }

local function siloToast(title, content)
	local fn = globalEnv.SILO_NOTIFY
	if type(fn) ~= "function" then
		return
	end
	local msg = tostring(title or "SILO")
	if content and content ~= "" then
		msg = msg .. ": " .. tostring(content)
	end
	pcall(fn, msg)
end

local function runCb(cb, ...)
	if type(cb) ~= "function" then
		return
	end
	local ok, err = pcall(cb, ...)
	if not ok then
		warn("[SILO Huss] " .. tostring(err))
	end
end

local PAGE_NAMES = { Settings = "Misc" } -- the hub already has its own Settings tab

local function newTab(rawName)
	local pageName = PAGE_NAMES[rawName] or rawName
	local tab = {}
	local function add(f)
		f.page = pageName
		table.insert(SILO_API.Features, f)
		return f
	end

	function tab:AddParagraph(title, text)
		add({ kind = "section", label = tostring(title) })
		add({ kind = "info", label = tostring(text), lines = 2 })
	end

	-- a status card whose title and text can change while the script runs
	function tab:AddStatus(title, desc)
		local binders = {}
		local t, d = tostring(title), tostring(desc)
		local f = add({ kind = "info", label = "", lines = 3, bind = function(fn) table.insert(binders, fn) end })
		local function push()
			f.label = t .. "\n" .. d
			for _, b in ipairs(binders) do pcall(b, f.label) end
		end
		f.label = t .. "\n" .. d
		local obj = {}
		function obj:SetTitle(x) x = tostring(x); if x ~= t then t = x; push() end end
		function obj:SetDesc(x) x = tostring(x); if x ~= d then d = x; push() end end
		return obj
	end

	function tab:AddDropdown(cfg)
		local options = {}
		for _, o in ipairs(cfg.Options or {}) do table.insert(options, o) end
		local value = cfg.Default or options[1]
		local binders = {}
		add({
			kind = "cycle", label = cfg.Name, desc = cfg.Desc, opts = { options = options },
			get = function() return value end,
			set = function(v)
				value = v
				runCb(cfg.Callback, v)
			end,
			bind = function(fn) table.insert(binders, fn) end,
		})
		local ctrl = {}
		function ctrl:Set(v)
			value = v
			for _, b in ipairs(binders) do pcall(b, value) end
			runCb(cfg.Callback, v)
		end
		return ctrl
	end

	function tab:AddLabel(text)
		add({ kind = "info", label = tostring(text), lines = 1 })
	end

	function tab:AddButton(cfg)
		add({ kind = "button", label = cfg.Name, set = function() task.spawn(runCb, cfg.Callback) end })
	end

	function tab:AddToggle(cfg)
		local value = cfg.Default == true
		local binders = {}
		add({
			kind = "toggle", label = cfg.Name, desc = cfg.Desc,
			get = function() return value end,
			set = function(v)
				value = v and true or false
				runCb(cfg.Callback, value)
			end,
			bind = function(fn) table.insert(binders, fn) end,
		})
		runCb(cfg.Callback, value) -- Orion applies the default through the callback
		local ctrl = {}
		function ctrl:Set(v)
			value = v and true or false
			for _, b in ipairs(binders) do pcall(b, value) end
			runCb(cfg.Callback, value)
		end
		return ctrl
	end

	function tab:AddSlider(cfg)
		local low, high = cfg.Min, cfg.Max
		local inc = cfg.Increment or 1
		local function snap(v)
			v = math.clamp(tonumber(v) or low, low, high)
			v = low + math.floor((v - low) / inc + 0.5) * inc
			return tonumber(string.format("%.4f", math.clamp(v, low, high)))
		end
		local value = snap(cfg.Default or low)
		local binders = {}
		local unit = cfg.ValueName
		add({
			kind = "slider", label = cfg.Name,
			desc = cfg.Desc or ((unit and unit ~= "") and ("Unit: " .. unit) or nil),
			opts = { min = low, max = high, step = inc },
			get = function() return value end,
			set = function(v)
				value = snap(v)
				runCb(cfg.Callback, value)
			end,
			bind = function(fn) table.insert(binders, fn) end,
		})
		runCb(cfg.Callback, value)
		local ctrl = {}
		function ctrl:Set(v)
			value = snap(v)
			for _, b in ipairs(binders) do pcall(b, value) end
			runCb(cfg.Callback, value)
		end
		return ctrl
	end

	return tab
end

OrionLib = {}
function OrionLib:MakeNotification(p)
	if SETTINGS.notifications == false then
		return
	end
	siloToast(p.Name, p.Content)
end
function OrionLib:Init() end
function OrionLib:Destroy() end
function OrionLib:MakeWindow()
	local window = {}
	function window:MakeTab(cfg)
		return newTab(cfg.Name)
	end
	return window
end

-- the original used WindUI:Notify in a few places
WindUI = { Notify = function(_, p)
	if SETTINGS.notifications == false then
		return
	end
	siloToast(p.Title, p.Content)
end }
end

function Hub.setAntiIdle(on)
    if Hub.idleConn then
        Hub.idleConn:Disconnect()
        Hub.idleConn = nil
    end
    if on then
        Hub.idleConn = LocalPlayer.Idled:Connect(function()
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end)
        end)
    end
end

local Window = OrionLib:MakeWindow({
    Name = "SILO | Huss Valley",
    HidePremium = true,
    SaveConfig = true,
    ConfigFolder = "ConstipationHub",
    IntroEnabled = false,
})

local TabRunner = Window:MakeTab({
    Name = "Runner",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false,
})
local TabCatcher = Window:MakeTab({
    Name = "Catcher",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false,
})
local TabRewards = Window:MakeTab({
    Name = "Rewards",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false,
})
local TabSettings = Window:MakeTab({
    Name = "Settings",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false,
})

Hub.ui = {}
Hub.ui.runnerStatus = TabRunner:AddStatus("Runner: Lobby", "State: Idle\nGoal: None | Assist: None")

-- ===== RUNNER (big mobile toggles) =====
TabRunner:AddParagraph("Master", "Drives the real Humanoid toward the far safe zone using the game movement model. Auto Dodge dashes when a Catcher enters Trigger Range.")

TabRunner:AddToggle({
    Name = "AutoFarm (OP)",
    Default = SETTINGS.runnerEnabled == true,
    Callback = function(v) SETTINGS.runnerEnabled = v end,
})
TabRunner:AddToggle({
    Name = "Avoid Catchers",
    Default = SETTINGS.avoidCatchers ~= false,
    Callback = function(v) SETTINGS.avoidCatchers = v end,
})
TabRunner:AddToggle({
    Name = "Auto Dash",
    Default = SETTINGS.autoDash ~= false,
    Callback = function(v) SETTINGS.autoDash = v end,
})
TabRunner:AddToggle({
    Name = "Auto Dodge",
    Default = SETTINGS.lethalCircle ~= false,
    Callback = function(v)
        SETTINGS.lethalCircle = v
        if not v and runtime.lethalPart then
            pcall(function() runtime.lethalPart:Destroy() end)
            runtime.lethalPart = nil
        end
    end,
})
TabRunner:AddToggle({
    Name = "Show Dodge Range",
    Default = SETTINGS.lethalVisual ~= false,
    Callback = function(v)
        SETTINGS.lethalVisual = v
        if not v and runtime.lethalPart then
            pcall(function() runtime.lethalPart:Destroy() end)
            runtime.lethalPart = nil
        end
    end,
})
TabRunner:AddSlider({
    Name = "Trigger Range",
    Min = 8,
    Max = 28,
    Default = SETTINGS.lethalRadius or 18,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 1,
    ValueName = "studs",
    Callback = function(v) SETTINGS.lethalRadius = v end,
})
TabRunner:AddToggle({
    Name = "Avoid Objects",
    Default = SETTINGS.avoidObjects ~= false,
    Callback = function(v) SETTINGS.avoidObjects = v end,
})
TabRunner:AddToggle({
    Name = "Auto Shield",
    Default = SETTINGS.autoShield ~= false,
    Callback = function(v) SETTINGS.autoShield = v end,
})
TabRunner:AddToggle({
    Name = "Juke",
    Default = SETTINGS.jukeEnabled ~= false,
    Callback = function(v) SETTINGS.jukeEnabled = v end,
})
TabRunner:AddToggle({
    Name = "Auto Gems",
    Default = SETTINGS.autoGems ~= false,
    Callback = function(v)
        SETTINGS.autoGems = v
        if not v then runtime.gemTarget = nil end
    end,
})
TabRunner:AddToggle({
    Name = "Auto Revive",
    Default = SETTINGS.autoRevive ~= false,
    Callback = function(v) SETTINGS.autoRevive = v end,
})
TabRunner:AddToggle({
    Name = "Custom Speed",
    Default = SETTINGS.customSpeed == true,
    Callback = function(v)
        SETTINGS.customSpeed = v
        if not v then pcall(restoreNativeWalkSpeed) end
    end,
})
TabRunner:AddSlider({
    Name = "Speed Multiplier",
    Min = 1,
    Max = 2,
    Default = SETTINGS.speedMultiplier or 1,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 0.05,
    ValueName = "x",
    Callback = function(v) SETTINGS.speedMultiplier = v end,
})
TabRunner:AddSlider({
    Name = "Threat Prediction",
    Min = 25,
    Max = 120,
    Default = math.floor((SETTINGS.predictionTime or 1.1) * 100),
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 1,
    ValueName = "%",
    Callback = function(v) SETTINGS.predictionTime = v / 100 end,
})
TabRunner:AddSlider({
    Name = "Avoid Strength",
    Min = 1,
    Max = 5,
    Default = SETTINGS.avoidStrength or 4.8,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 0.1,
    ValueName = "",
    Callback = function(v) SETTINGS.avoidStrength = v end,
})
TabRunner:AddButton({
    Name = "Force Re-Cross",
    Callback = function()
        local root = getRoot()
        if root then
            runtime.routeActive = false
            runtime.routeComplete = false
            runtime.flipCount = 0
            runtime.lastCommitDir = Vector3.zero
            beginRunnerRound(root.Position)
            OrionLib:MakeNotification({
                Name = "Runner",
                Content = "Re-cross locked",
                Image = "rbxassetid://4483345998",
                Time = 3,
            })
        end
    end,
})

Hub.ui.catcherStatus = TabCatcher:AddStatus("Catcher: Lobby", "State: Idle\nTarget: None")

-- ===== CATCHER =====
TabCatcher:AddParagraph("Catcher", "Prediction slider: 100 = 1.2x speed + run in FRONT of runner")
TabCatcher:AddToggle({
    Name = "Auto Chase",
    Default = SETTINGS.catcherChase == true,
    Callback = function(v)
        SETTINGS.catcherChase = v
        if not v then runtime.catcherTarget = nil end
    end,
})
TabCatcher:AddSlider({
    Name = "Runner Prediction",
    Min = 0,
    Max = 100,
    Default = SETTINGS.catcherPredSlider or 70,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 1,
    ValueName = "%",
    Callback = function(v)
        SETTINGS.catcherPredSlider = v
        local s = v / 100
        SETTINGS.catcherPrediction = 0.25 + s * 0.95
        SETTINGS.catcherInterceptStrength = 0.35 + s * 0.85
        SETTINGS.catcherChaseAggression = 1.0 + s * 0.45
        if v >= 99 then
            SETTINGS.catcherCustomSpeed = true
            SETTINGS.catcherSpeedMultiplier = 1.2
        elseif v >= 70 then
            SETTINGS.catcherCustomSpeed = true
            SETTINGS.catcherSpeedMultiplier = 1.0 + (v - 70) / 30 * 0.2
        else
            -- leave speed alone at low values
        end
    end,
})
TabCatcher:AddToggle({
    Name = "Auto Tackle",
    Default = SETTINGS.autoTackle == true,
    Callback = function(v) SETTINGS.autoTackle = v end,
})
TabCatcher:AddToggle({
    Name = "Auto Melee",
    Default = SETTINGS.autoMelee == true,
    Callback = function(v) SETTINGS.autoMelee = v end,
})
TabCatcher:AddToggle({
    Name = "Cut-Off Intercept",
    Default = SETTINGS.catcherCutOff ~= false,
    Callback = function(v) SETTINGS.catcherCutOff = v end,
})
TabCatcher:AddSlider({
    Name = "Tackle Range",
    Min = 6,
    Max = 20,
    Default = SETTINGS.tackleRange or 15,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 0.5,
    ValueName = "studs",
    Callback = function(v) SETTINGS.tackleRange = v end,
})

-- ===== REWARDS =====
TabRewards:AddToggle({
    Name = "Auto Spin Wheel",
    Default = SETTINGS.autoSpinWheel == true,
    Callback = function(v)
        SETTINGS.autoSpinWheel = v == true
        runtime.wheelSpinning = false
        runtime.wheelSpinRequestAt = -math.huge
        runtime.wheelNextAttemptAt = -math.huge
        if SETTINGS.autoSpinWheel then
            runtime.wheelStatus = "refreshing state"
            pcall(function() wheelRequestState(os.clock(), true) end)
        else
            runtime.wheelStatus = "disabled"
        end
    end,
})
TabRewards:AddToggle({
    Name = "Auto Claim Journey",
    Default = SETTINGS.autoClaimJourneyRewards == true,
    Callback = function(v)
        SETTINGS.autoClaimJourneyRewards = v == true
        runtime.journeyClaimInFlight = false
        runtime.journeyNextClaimAt = -math.huge
        if SETTINGS.autoClaimJourneyRewards then
            runtime.journeyStatus = "checking rewards"
            pcall(requestJourneyState, true)
        else
            runtime.journeyManualPending = false
            runtime.journeyStatus = "disabled"
        end
    end,
})
TabRewards:AddToggle({
    Name = "Auto Map Vote",
    Default = SETTINGS.autoMapVote == true,
    Callback = function(v)
        SETTINGS.autoMapVote = v == true
        runtime.mapVoteLastActionAt = -math.huge
        if SETTINGS.autoMapVote then
            runtime.mapVoteStatus = "starting"
            pcall(readMapVoteState)
            task.defer(function() pcall(mapVoteOnce, false) end)
        else
            runtime.mapVoteStatus = "disabled"
        end
    end,
})
TabRewards:AddButton({
    Name = "Spin Once",
    Callback = function()
        task.spawn(function()
            pcall(function()
                wheelRequestState(os.clock(), true)
                task.wait(0.1)
                wheelSpinOnce(true)
            end)
        end)
    end,
})
TabRewards:AddButton({
    Name = "Claim Journey",
    Callback = function() pcall(function() journeyClaimOnce(true) end) end,
})

-- ===== SETTINGS =====
TabSettings:AddToggle({
    Name = "Show Goal",
    Default = SETTINGS.showGoal ~= false,
    Callback = function(v) SETTINGS.showGoal = v end,
})
TabSettings:AddToggle({
    Name = "Show Threats",
    Default = SETTINGS.showThreats ~= false,
    Callback = function(v) SETTINGS.showThreats = v end,
})
TabSettings:AddToggle({
    Name = "Anti Idle Kick",
    Default = true,
    Callback = function(v) Hub.setAntiIdle(v == true) end,
})
TabSettings:AddButton({
    Name = "Rejoin Server",
    Callback = function()
        pcall(function()
            local ts = game:GetService("TeleportService")
            if #Players:GetPlayers() <= 1 then
                ts:Teleport(game.PlaceId, LocalPlayer)
            else
                ts:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
            end
        end)
    end,
})

pcall(function() OrionLib:Init() end)

-- ============================================
-- OZIOHUB ADDITIONS (features missing from the first port)
-- ============================================
do
    Hub.extraConns = Hub.extraConns or {}
    local function track(conn)
        table.insert(Hub.extraConns, conn)
        return conn
    end

    -- ===== RUNNER extras =====
    TabRunner:AddToggle({
        Name = "Revive Before Gems",
        Desc = "Prioritize downed players before collecting Gems.",
        Default = SETTINGS.reviveBeforeGems ~= false,
        Callback = function(v) SETTINGS.reviveBeforeGems = v == true end,
    })
    TabRunner:AddSlider({
        Name = "Emergency Threat Distance",
        Desc = "Distance at which emergency avoidance becomes more aggressive.",
        Min = 8, Max = 25, Increment = 1, ValueName = "studs",
        Default = math.clamp(tonumber(SETTINGS.panicDistance) or 15, 8, 25),
        Callback = function(v) SETTINGS.panicDistance = math.clamp(tonumber(v) or 15, 8, 25) end,
    })
    TabRunner:AddToggle({
        Name = "Smooth Direction Changes",
        Desc = "Blend turns to reduce sudden movement changes.",
        Default = SETTINGS.smoothMovement ~= false,
        Callback = function(v) SETTINGS.smoothMovement = v == true end,
    })
    TabRunner:AddToggle({
        Name = "Emergency Safe Zone",
        Desc = "When movement stalls under heavy pressure, temporarily favor the nearest Safe Zone.",
        Default = SETTINGS.emergencySafeZone ~= false,
        Callback = function(v) SETTINGS.emergencySafeZone = v == true end,
    })

    -- ===== CATCHER extras =====
    TabCatcher:AddDropdown({
        Name = "Attack Priority",
        Desc = "Smart, Tackle First or Melee First when attacking.",
        Options = {"Smart", "Tackle First", "Melee First"},
        Default = SETTINGS.catcherAttackPriority or "Smart",
        Callback = function(v)
            if type(v) == "table" then v = v[1] end
            if v == "Smart" or v == "Tackle First" or v == "Melee First" then
                SETTINGS.catcherAttackPriority = v
            end
        end,
    })
    TabCatcher:AddToggle({
        Name = "Smart Targeting",
        Desc = "Prefer targets that can be intercepted instead of just the nearest Runner.",
        Default = SETTINGS.smartPriority ~= false,
        Callback = function(v) SETTINGS.smartPriority = v == true end,
    })
    TabCatcher:AddSlider({
        Name = "Melee Range",
        Desc = "Distance used before an automatic melee attack is attempted.",
        Min = 3, Max = 15, Increment = 0.5, ValueName = "studs",
        Default = math.clamp(tonumber(SETTINGS.meleeRange) or 9, 3, 15),
        Callback = function(v) SETTINGS.meleeRange = math.clamp(tonumber(v) or 9, 3, 15) end,
    })
    TabCatcher:AddSlider({
        Name = "Target Prediction",
        Desc = "How far ahead the Catcher predicts the Runner (the Runner Prediction slider also moves this).",
        Min = 0.1, Max = 1.0, Increment = 0.05, ValueName = "s",
        Default = math.clamp(tonumber(SETTINGS.catcherPrediction) or 0.45, 0.1, 1.0),
        Callback = function(v) SETTINGS.catcherPrediction = math.clamp(tonumber(v) or 0.45, 0.1, 1.0) end,
    })
    TabCatcher:AddToggle({
        Name = "Catcher Speed Override",
        Desc = "Multiply the game's Catcher speed without replacing its acceleration or dash.",
        Default = SETTINGS.catcherCustomSpeed == true,
        Callback = function(v)
            SETTINGS.catcherCustomSpeed = v == true
            if not SETTINGS.catcherCustomSpeed then pcall(restoreNativeWalkSpeed) end
        end,
    })
    TabCatcher:AddSlider({
        Name = "Catcher Speed Multiplier",
        Desc = "1.0x keeps the native speed; maximum is 2.0x.",
        Min = 1.0, Max = 2.0, Increment = 0.05, ValueName = "x",
        Default = math.clamp(tonumber(SETTINGS.catcherSpeedMultiplier) or 1, 1, 2),
        Callback = function(v) SETTINGS.catcherSpeedMultiplier = math.clamp(tonumber(v) or 1, 1, 2) end,
    })
    TabCatcher:AddToggle({
        Name = "Smooth Turning",
        Desc = "Rotate toward the predicted Runner position without snapping.",
        Default = SETTINGS.smoothTurn ~= false,
        Callback = function(v) SETTINGS.smoothTurn = v == true end,
    })
    TabCatcher:AddSlider({
        Name = "Turn Response",
        Desc = "How quickly the Catcher turns toward the target.",
        Min = 5, Max = 30, Increment = 1, ValueName = "",
        Default = math.clamp(tonumber(SETTINGS.turnRateCatcher) or 14, 5, 30),
        Callback = function(v) SETTINGS.turnRateCatcher = math.clamp(tonumber(v) or 14, 5, 30) end,
    })

    -- live Runner / Catcher status cards
    local function updateRoleStatusUI()
        local role = getRole()
        local state = getRunState()
        local goal = runtime.goalMode or "None"
        local assist = runtime.assistMode or "None"
        local target = runtime.catcherTarget and runtime.catcherTarget.Name or "None"
        Hub.ui.runnerStatus:SetTitle("Runner: " .. tostring(role))
        Hub.ui.runnerStatus:SetDesc(string.format("State: %s\nGoal: %s | Assist: %s", tostring(state), tostring(goal), tostring(assist)))
        Hub.ui.catcherStatus:SetTitle("Catcher: " .. tostring(role))
        Hub.ui.catcherStatus:SetDesc(string.format("State: %s\nTarget: %s", tostring(state), tostring(target)))
    end
    task.spawn(function()
        while not Hub.cleaned do
            task.wait(0.4)
            pcall(updateRoleStatusUI)
        end
    end)

    -- ===== WHEEL =====
    local TabWheel = Window:MakeTab({ Name = "Wheel" })
    local WheelStatus = TabWheel:AddStatus("Wheel Ready", "Spins: 0 | Free spin: ready\nMatch: No | Spinning: No | State: not received")
    local function updateWheelStatusUI()
        local credits = math.floor(tonumber(runtime.wheelCredits) or 0)
        local minimum = math.max(1, math.floor(tonumber(SETTINGS.wheelMinimumCredits) or 1))
        local free = wheelCooldownRemaining()
        local freeText = free > 0 and string.format("%d:%02d", math.floor(free / 60), math.floor(free % 60)) or "ready"
        local stateAge = (runtime.wheelLastStateAt or 0) > 0 and math.max(0, os.clock() - runtime.wheelLastStateAt) or math.huge
        local stateText = stateAge < math.huge and string.format("%.1fs ago", stateAge) or "not received"
        WheelStatus:SetTitle(string.format("%s | Credits %d/%d", tostring(runtime.wheelStatus or "waiting"), credits, minimum))
        WheelStatus:SetDesc(string.format(
            "Spins: %d | Free spin: %s\nMatch: %s | Spinning: %s | State: %s",
            tonumber(runtime.wheelSpinCount) or 0,
            freeText,
            LocalPlayer:GetAttribute("InMatch") == true and "Yes" or "No",
            runtime.wheelSpinning and "Yes" or "No",
            stateText
        ))
    end
    TabWheel:AddSlider({
        Name = "Delay Between Spins",
        Desc = "Seconds to wait between automatic spin requests (turn on Auto Spin Wheel in Rewards).",
        Min = 5.5, Max = 30, Increment = 0.5, ValueName = "s",
        Default = math.clamp(tonumber(SETTINGS.wheelSpinInterval) or 6, 5.5, 30),
        Callback = function(v) SETTINGS.wheelSpinInterval = math.clamp(tonumber(v) or 6, 5.5, 30) end,
    })
    TabWheel:AddSlider({
        Name = "Minimum Credits",
        Desc = "Do not spin unless the wheel has at least this many credits.",
        Min = 1, Max = 50, Increment = 1, ValueName = "",
        Default = math.clamp(tonumber(SETTINGS.wheelMinimumCredits) or 1, 1, 50),
        Callback = function(v)
            SETTINGS.wheelMinimumCredits = math.max(1, math.floor(tonumber(v) or 1))
            runtime.wheelMinimumCredits = SETTINGS.wheelMinimumCredits
        end,
    })
    TabWheel:AddToggle({
        Name = "Spin Notifications",
        Desc = "Show a notification when an automatic spin is sent.",
        Default = SETTINGS.wheelAnnounce ~= false,
        Callback = function(v) SETTINGS.wheelAnnounce = v == true end,
    })
    TabWheel:AddButton({
        Name = "Refresh Wheel State",
        Callback = function()
            pcall(function() wheelRequestState(os.clock(), true) end)
            task.delay(0.2, function() pcall(updateWheelStatusUI) end)
        end,
    })
    task.spawn(function()
        while not Hub.cleaned do
            task.wait(0.5)
            pcall(function()
                if SETTINGS.autoSpinWheel then
                    local allowed, reason = wheelCanSpinNow(false)
                    if runtime.wheelSpinning then
                        runtime.wheelStatus = "spinning"
                    elseif allowed then
                        runtime.wheelStatus = "ready"
                    else
                        runtime.wheelStatus = reason
                    end
                end
                updateWheelStatusUI()
            end)
        end
    end)

    -- ===== JOURNEY =====
    local TabJourney = Window:MakeTab({ Name = "Journey" })
    local JourneyStatus = TabJourney:AddStatus("Journey", "State: Loading\nAvailable rewards: 0")
    TabJourney:AddToggle({
        Name = "Announce Claims",
        Desc = "Show a notification after Journey rewards are claimed (turn on Auto Claim Journey in Rewards).",
        Default = SETTINGS.journeyClaimAnnounce ~= false,
        Callback = function(v) SETTINGS.journeyClaimAnnounce = v == true end,
    })
    -- the Journey state feed and the claim loop (the first port never connected these)
    if JourneyEvent and JourneyConfig then track(JourneyEvent.OnClientEvent:Connect(function(action, data)
        if action ~= "State" or type(data) ~= "table" then
            return
        end
        local seasonId = data.seasonId or JourneyConfig.SeasonId
        if JourneyConfig.SeasonId and seasonId ~= JourneyConfig.SeasonId then
            return
        end
        local wasClaiming = runtime.journeyClaimInFlight
        runtime.journeyLoaded = data.loaded == true
        runtime.journeySeasonId = seasonId
        runtime.journeyTier = tonumber(data.tier) or 1
        runtime.journeyPremium = data.premium == true
        runtime.journeyClaims = type(data.claims) == "table" and data.claims or {}
        runtime.journeyLastStateAt = os.clock()
        if wasClaiming then
            runtime.journeyClaimInFlight = false
            runtime.journeyClaimCount += 1
            runtime.journeyLastClaimResultAt = os.clock()
        end
        if data.message and tostring(data.message) ~= "" then
            runtime.journeyStatus = tostring(data.message)
        elseif runtime.journeyLoaded then
            local remaining = journeyClaimableCount()
            runtime.journeyStatus = remaining > 0 and string.format("%d reward%s available", remaining, remaining == 1 and "" or "s") or "ready"
        else
            runtime.journeyStatus = "loading journey state"
        end
        if (SETTINGS.autoClaimJourneyRewards or runtime.journeyManualPending) and runtime.journeyLoaded
            and LocalPlayer:GetAttribute("InMatch") ~= true and not runtime.journeyClaimInFlight then
            local remaining = journeyClaimableCount()
            if remaining > 0 or runtime.journeyManualPending then
                local manualPending = runtime.journeyManualPending == true
                task.delay(0.15, function()
                    if (SETTINGS.autoClaimJourneyRewards or manualPending) and LocalPlayer:GetAttribute("InMatch") ~= true then
                        pcall(journeyClaimOnce, manualPending)
                    end
                end)
            end
        end
    end)) end
    task.spawn(function()
        pcall(requestJourneyState, true)
        while not Hub.cleaned do
            task.wait(1.5)
            pcall(function()
                if LocalPlayer:GetAttribute("InMatch") ~= true then
                    requestJourneyState(false)
                    if SETTINGS.autoClaimJourneyRewards and runtime.journeyLoaded and not runtime.journeyClaimInFlight then
                        journeyClaimOnce(false)
                    end
                end
                JourneyStatus:SetTitle("Journey: " .. tostring(runtime.journeyStatus or "disabled"))
                JourneyStatus:SetDesc(string.format("Tier %d | Claims sent: %d\nAvailable rewards: %d",
                    tonumber(runtime.journeyTier) or 1, tonumber(runtime.journeyClaimCount) or 0,
                    runtime.journeyLoaded and journeyClaimableCount() or 0))
            end)
        end
    end)

    -- ===== MAP VOTE =====
    local TabMapVote = Window:MakeTab({ Name = "Map Vote" })
    local MapVoteStatus = TabMapVote:AddStatus("Map Vote", "Selection: Map 1\nStatus: ready")
    SETTINGS.mapVoteSelections = { MAP_VOTE_SLOT_IDS[1] }
    local function updateMapVoteStatusUI()
        MapVoteStatus:SetTitle("Map Vote: " .. tostring(runtime.mapVotePhase or "Waiting"))
        MapVoteStatus:SetDesc(string.format("Selection: %s\nStatus: %s", tostring(getSelectedMapSlot() or "None"), tostring(runtime.mapVoteStatus or "ready")))
    end
    TabMapVote:AddDropdown({
        Name = "Preferred Map",
        Desc = "Choose Map 1, Map 2 or Map 3 (turn on Auto Map Vote in Rewards).",
        Options = MAP_VOTE_SLOT_IDS,
        Default = MAP_VOTE_SLOT_IDS[1],
        Callback = function(value)
            local selected = value
            if type(value) == "table" then
                selected = value[1] or value.Title or value.Name or value.Value
            end
            selected = tostring(selected or "")
            if table.find(MAP_VOTE_SLOT_IDS, selected) then
                SETTINGS.mapVoteSelections = { selected }
                runtime.mapVoteStatus = selected .. " selected"
                if SETTINGS.autoMapVote then
                    task.defer(function() pcall(mapVoteOnce, false) end)
                end
            end
        end,
    })
    TabMapVote:AddToggle({
        Name = "Vote Notifications",
        Desc = "Show a notification after a vote is sent.",
        Default = SETTINGS.mapVoteAnnounce ~= false,
        Callback = function(v) SETTINGS.mapVoteAnnounce = v == true end,
    })
    TabMapVote:AddButton({
        Name = "Vote Selected Map",
        Callback = function()
            pcall(mapVoteOnce, true)
            pcall(updateMapVoteStatusUI)
        end,
    })
    if MapVoteState and MapVoteState:IsA("StringValue") then
        track(MapVoteState.Changed:Connect(function()
            pcall(readMapVoteState)
            if SETTINGS.autoMapVote then
                task.defer(function() pcall(mapVoteOnce, false) end)
            end
            pcall(updateMapVoteStatusUI)
        end))
    end
    pcall(readMapVoteState)
    task.spawn(function()
        while not Hub.cleaned do
            task.wait(0.5)
            pcall(function()
                readMapVoteState()
                if SETTINGS.autoMapVote then
                    mapVoteOnce(false)
                end
                updateMapVoteStatusUI()
            end)
        end
    end)

    -- ===== UTILITIES =====
    local TabUtil = Window:MakeTab({ Name = "Utilities" })
    TabUtil:AddToggle({
        Name = "Follow Target",
        Desc = "Smoothly point the camera toward the active Catcher target.",
        Default = SETTINGS.followTarget ~= false,
        Callback = function(v)
            SETTINGS.followTarget = v == true
            SETTINGS.cameraFollow = SETTINGS.followTarget
        end,
    })
    TabUtil:AddSlider({
        Name = "Camera Follow Speed",
        Desc = "How quickly the camera follows the target.",
        Min = 0.05, Max = 1.0, Increment = 0.05, ValueName = "",
        Default = math.clamp(tonumber(SETTINGS.cameraResponse) or 0.25, 0.05, 1.0),
        Callback = function(v) SETTINGS.cameraResponse = v end,
    })
    local AFKStatus = TabUtil:AddStatus("Game AFK: OFF", "Override: disabled\nLobby: No | Remote Requests: 0")
    TabUtil:AddToggle({
        Name = "Disable Anti AFK Flag",
        Desc = "Turns off the game's built-in AFK state while you are in the lobby and reapplies it if the game turns it back on.",
        Default = false,
        Callback = function(v)
            SETTINGS.disableBuiltinAFK = v == true
            runtime.afkOverrideLastRequestAt = -math.huge
            if v then
                if LocalPlayer:GetAttribute("InMatch") == true then
                    runtime.afkOverrideStatus = "in match"
                    runtime.afkOverrideInLobby = false
                else
                    runtime.afkOverrideStatus = "starting"
                    pcall(forceBuiltinAFKOff, "toggle")
                end
            else
                runtime.afkOverrideInLobby = false
                runtime.afkOverrideStatus = "disabled"
            end
        end,
    })
    task.spawn(function()
        while not Hub.cleaned do
            task.wait(0.5)
            pcall(function()
                local afk = LocalPlayer:GetAttribute("AFK") == true
                AFKStatus:SetTitle(string.format("Game AFK: %s", afk and "ON" or "OFF"))
                AFKStatus:SetDesc(string.format("Override: %s\nLobby: %s | Remote Requests: %d",
                    tostring(runtime.afkOverrideStatus or "disabled"),
                    runtime.afkOverrideInLobby and "Yes" or "No",
                    tonumber(runtime.afkOverrideRequestCount) or 0))
            end)
        end
    end)
    TabUtil:AddToggle({
        Name = "Full Debug Panel",
        Desc = "Shows the detailed Runner, Catcher, Wheel, Journey and Map Vote panel on screen.",
        Default = false,
        Callback = function(v)
            runtime.debugEnabled = v == true
            SETTINGS.showDebugUI = runtime.debugEnabled
            if runtime.debugEnabled then
                task.spawn(function()
                    while runtime.debugEnabled and not Hub.cleaned do
                        pcall(updateDebugPanel, os.clock())
                        task.wait(0.25)
                    end
                end)
            elseif runtime.debugGui then
                runtime.debugGui.Enabled = false
            end
        end,
    })
    TabUtil:AddToggle({
        Name = "Show Hitboxes",
        Desc = "Show simple visual spheres around players relevant to your current role.",
        Default = SETTINGS.showHitboxes ~= false,
        Callback = function(v)
            SETTINGS.showHitboxes = v == true
            if not SETTINGS.showHitboxes then
                for player, part in pairs(visuals.hitboxes) do
                    if part.Parent then part:Destroy() end
                    visuals.hitboxes[player] = nil
                end
            end
        end,
    })

    -- ===== MISC extra =====
    TabSettings:AddToggle({
        Name = "Notifications",
        Desc = "Show SILO alerts from this script (wheel, journey, map vote, status).",
        Default = SETTINGS.notifications ~= false,
        Callback = function(v) SETTINGS.notifications = v == true end,
    })
end


-- ============================================
-- RENDER LOOPS
-- ============================================
-- RENDER LOOPS
-- ============================================
-- RENDER LOOPS
-- ============================================
local SPEED_RENDER_NAME = "CoH_SpeedOverride"
RunService:UnbindFromRenderStep(SPEED_RENDER_NAME)
RunService:BindToRenderStep(SPEED_RENDER_NAME, Enum.RenderPriority.Input.Value + 2, function()
    local role = getRole()
    local character = getCharacter()
    local hum = getHumanoid()
    if not character or not hum or hum.Health <= 0 then
        return
    end
    local state = character:GetAttribute("MovementState")
    if state == "Dashing" or state == "Boosting" then
        return
    end
    local nativeOutput = tonumber(character:GetAttribute("MovementSpeed"))
    if nativeOutput and nativeOutput > 0 then
        local desiredSpeed = nativeOutput
        if role == "Runner" and SETTINGS.customSpeed and SETTINGS.speedMultiplier > 1.0001 then
            desiredSpeed = nativeOutput * math.clamp(SETTINGS.speedMultiplier, 1, 2)
        elseif role == "Catcher" and SETTINGS.catcherCustomSpeed and SETTINGS.catcherSpeedMultiplier > 1.0001 then
            desiredSpeed = nativeOutput * math.clamp(SETTINGS.catcherSpeedMultiplier, 1, 2)
        end
        if math.abs(hum.WalkSpeed - desiredSpeed) > 0.05 then
            hum.WalkSpeed = desiredSpeed
        end
    end
end)

local RENDER_NAME = "CoH_StableController"
RunService:UnbindFromRenderStep(RENDER_NAME)
RunService:BindToRenderStep(RENDER_NAME, Enum.RenderPriority.Input.Value, function(dt)
    local now = os.clock()
    pcall(runnerStep, now, dt)
    pcall(catcherStep, now, dt)
    if now - (runtime.utilityTick or 0) >= 0.25 then
        runtime.utilityTick = now
        pcall(utilityStep, now)
    end
end)

Hub.cleanup = function()
    if Hub.cleaned then return end
    Hub.cleaned = true
    for _, c in ipairs(Hub.extraConns or {}) do
        pcall(function() c:Disconnect() end)
    end
    runtime.debugEnabled = false
    pcall(function() if runtime.debugGui then runtime.debugGui:Destroy() end end)
    for key, value in pairs(SETTINGS) do
        if type(value) == "boolean" then
            SETTINGS[key] = false
        end
    end
    pcall(cancelRevive)
    pcall(function() RunService:UnbindFromRenderStep(RENDER_NAME) end)
    pcall(function() RunService:UnbindFromRenderStep(SPEED_RENDER_NAME) end)
    pcall(restoreNativeWalkSpeed)
    pcall(cleanupVisuals)
    if runtime.lethalPart then
        pcall(function() runtime.lethalPart:Destroy() end)
        runtime.lethalPart = nil
    end
    if Hub.idleConn then
        pcall(function() Hub.idleConn:Disconnect() end)
        Hub.idleConn = nil
    end
    if Hub.genv.HussValleyUnload == Hub.cleanup then
        Hub.genv.HussValleyUnload = nil
    end
    pcall(function() OrionLib:Destroy() end)
end

Hub.genv.HussValleyUnload = Hub.cleanup
Hub.genv.ConstipationUnload = Hub.cleanup

SILO_API.Unload = Hub.cleanup
globalEnv.SILO_GAME_API = SILO_API
]==]},
}

-- Centralized icon table. Every icon is vector line-art on a 24x24 grid (no emojis, no image ids needed).
-- Primitives: {"l",x1,y1,x2,y2} line | {"p",x1,y1,x2,y2,...} polyline | {"c",cx,cy,r} ring | {"d",cx,cy,r} filled dot
--             {"r",x,y,w,h,radius} rounded rect outline | {"a",cx,cy,r,deg1,deg2} arc (0deg = right, 90deg = down)
do
    local gear = {{"c", 12, 12, 3}, {"c", 12, 12, 6.5}}
    for i = 0, 7 do
        local a = math.rad(i * 45)
        table.insert(gear, {"l", 12 + math.cos(a) * 6.5, 12 + math.sin(a) * 6.5, 12 + math.cos(a) * 9.5, 12 + math.sin(a) * 9.5})
    end
    local chip = {{"r", 7, 7, 10, 10, 2}, {"r", 10, 10, 4, 4, 1}}
    for _, v in ipairs({9.5, 14.5}) do
        table.insert(chip, {"l", v, 3, v, 7}); table.insert(chip, {"l", v, 17, v, 21})
        table.insert(chip, {"l", 3, v, 7, v}); table.insert(chip, {"l", 17, v, 21, v})
    end
    local sun = {{"c", 12, 12, 4}}
    for i = 0, 7 do
        local a = math.rad(i * 45)
        table.insert(sun, {"l", 12 + math.cos(a) * 7, 12 + math.sin(a) * 7, 12 + math.cos(a) * 10, 12 + math.sin(a) * 10})
    end
    local lifering = {{"c", 12, 12, 9}, {"c", 12, 12, 4}}
    for _, q in ipairs({{5.6, 5.6, 8.8, 8.8}, {18.4, 5.6, 15.2, 8.8}, {5.6, 18.4, 8.8, 15.2}, {18.4, 18.4, 15.2, 15.2}}) do
        table.insert(lifering, {"l", q[1], q[2], q[3], q[4]})
    end
    Config.Icons = {
        -- navigation / chrome
        Home = {{"p", 3, 11, 12, 3, 21, 11}, {"p", 5, 10, 5, 20, 19, 20, 19, 10}, {"p", 10, 20, 10, 14, 14, 14, 14, 20}},
        Cloud = {{"p", 7, 19, 17.5, 19}, {"a", 7, 15.5, 3.5, 90, 270}, {"a", 12, 11, 5.5, 190, 360}, {"a", 17.5, 15.5, 3.5, 270, 450}},
        Settings = gear,
        Globe = {{"c", 12, 12, 9}, {"l", 3, 12, 21, 12}, {"l", 12, 3, 12, 21}, {"l", 4.5, 7.5, 19.5, 7.5}, {"l", 4.5, 16.5, 19.5, 16.5}},
        Resize = {{"r", 5, 5, 14, 14, 3}},
        Close = {{"l", 6, 6, 18, 18}, {"l", 18, 6, 6, 18}},
        Back = {{"p", 14, 6, 8, 12, 14, 18}},
        -- stat cards
        Gravity = {{"l", 12, 4, 12, 16}, {"p", 7, 11, 12, 16, 17, 11}, {"l", 5, 20, 19, 20}},
        Jump = {{"l", 12, 20, 12, 8}, {"p", 7, 13, 12, 8, 17, 13}, {"l", 6, 4, 18, 4}},
        Speed = {{"p", 13, 3, 6, 13, 12, 13, 11, 21, 18, 10, 12, 10, 13, 3}},
        -- hub categories
        Feather = {{"p", 5, 19, 5, 12, 12, 5, 19, 5, 19, 12, 12, 19, 5, 19}, {"l", 5, 19, 16, 8}, {"l", 10, 14, 10, 10}, {"l", 13, 11, 13, 8}},
        Eye = {{"a", 12, 20, 12.8, 218.7, 321.3}, {"a", 12, 4, 12.8, 38.7, 141.3}, {"c", 12, 12, 3}},
        Compass = {{"c", 12, 12, 9}, {"p", 15.5, 8.5, 13, 13, 8.5, 15.5, 11, 11, 15.5, 8.5}},
        User = {{"c", 12, 8, 4}, {"a", 12, 21, 8, 180, 360}},
        Server = {{"r", 4, 4, 16, 6, 2}, {"r", 4, 14, 16, 6, 2}, {"d", 8, 7, 1}, {"d", 8, 17, 1}},
        -- badges / misc
        Verified = {{"c", 12, 12, 9}, {"p", 8, 12.5, 11, 15.5, 16.5, 9}},
        Key = {{"c", 8, 15, 4}, {"l", 11, 12, 20, 3}, {"l", 16, 7, 19, 10}},
        Keyless = {{"r", 5, 11, 14, 10, 2}, {"a", 12, 8, 4, 180, 360}, {"l", 8, 8, 8, 11}, {"d", 12, 16, 1}},
        ScriptBlox = {{"r", 3, 3, 18, 18, 5}, {"p", 9, 8, 6, 12, 9, 16}, {"p", 15, 8, 18, 12, 15, 16}},
        Search = {{"c", 10.5, 10.5, 6.5}, {"l", 15.5, 15.5, 20.5, 20.5}},
        Trophy = {{"a", 12, 10, 5, 0, 180}, {"l", 7, 4, 17, 4}, {"l", 7, 4, 7, 10}, {"l", 17, 4, 17, 10}, {"l", 12, 15, 12, 19}, {"l", 8, 20, 16, 20}},
        Play = {{"p", 8, 5, 19, 12, 8, 19, 8, 5}},
        Copy = {{"r", 9, 9, 11, 11, 2}, {"p", 15, 9, 15, 5, 5, 5, 5, 15, 9, 15}},
        Game = {{"r", 3, 8, 18, 10, 5}, {"l", 8, 11, 8, 15}, {"l", 6, 13, 10, 13}, {"d", 15, 12, 1}, {"d", 17.5, 14, 1}},
        Palette = {{"c", 12, 12, 9}, {"d", 8, 10, 1.2}, {"d", 12, 7.5, 1.2}, {"d", 16, 10, 1.2}, {"d", 15, 15, 1.2}},
        Brush = {{"l", 19, 5, 10, 14}, {"p", 10, 14, 7, 13, 5, 17, 5, 19, 9, 19, 11, 17, 10, 14}},
        Rocket = {{"p", 12, 3, 16, 8, 16, 15, 8, 15, 8, 8, 12, 3}, {"l", 8, 12, 5, 16}, {"l", 16, 12, 19, 16}, {"d", 12, 10, 1.5}, {"l", 11, 18, 11, 21}, {"l", 13, 18, 13, 21}},
        Tools = {{"l", 4, 8, 20, 8}, {"l", 4, 16, 20, 16}, {"c", 9, 8, 2}, {"c", 15, 16, 2}},
        -- 32 universal features
        Fly = {{"p", 2, 10, 8, 6, 12, 12, 16, 6, 22, 10}, {"l", 12, 12, 12, 19}},
        Noclip = {{"a", 12, 11, 6, 180, 360}, {"l", 6, 11, 6, 19}, {"l", 18, 11, 18, 19}, {"p", 6, 19, 9, 17, 12, 19, 15, 17, 18, 19}, {"d", 10, 11, 0.8}, {"d", 14, 11, 0.8}},
        InfJump = {{"p", 6, 10, 12, 4, 18, 10}, {"p", 6, 18, 12, 12, 18, 18}},
        ClickTP = {{"p", 5, 4, 5, 18, 9, 14, 12, 20, 14, 19, 11, 13, 16, 13, 5, 4}},
        Swim = {{"p", 2, 10, 5, 7, 8, 10, 11, 7, 14, 10, 17, 7, 20, 10}, {"p", 2, 16, 5, 13, 8, 16, 11, 13, 14, 16, 17, 13, 20, 16}},
        Platform = {{"r", 3, 15, 18, 4, 1.5}, {"l", 12, 4, 12, 12}, {"p", 9, 9, 12, 12, 15, 9}},
        Spider = {{"l", 4, 3, 4, 21}, {"c", 14, 12, 2.5}, {"l", 11.5, 10, 7, 7}, {"l", 11.5, 14, 7, 17}, {"l", 16.5, 10, 20, 7}, {"l", 16.5, 14, 20, 17}},
        Sprint = {{"p", 5, 6, 11, 12, 5, 18}, {"p", 13, 6, 19, 12, 13, 18}},
        Fullbright = {{"c", 12, 10, 5.5}, {"l", 9.5, 18, 14.5, 18}, {"l", 10.5, 21, 13.5, 21}, {"l", 12, 1.5, 12, 2.5}},
        NoFog = {{"l", 3, 8, 15, 8}, {"l", 7, 12, 21, 12}, {"l", 3, 16, 15, 16}},
        Chams = {{"c", 12, 8, 3.5}, {"a", 12, 21, 7, 180, 360}, {"c", 12, 12, 10.5}},
        Tags = {{"p", 3, 12, 12, 3, 21, 3, 21, 12, 12, 21, 3, 12}, {"d", 16.5, 7.5, 1.3}},
        Freecam = {{"r", 3, 7, 18, 12, 3}, {"c", 12, 13, 3.5}, {"p", 8, 7, 9.5, 4, 14.5, 4, 16, 7}},
        FOV = {{"l", 12, 20, 4, 5}, {"l", 12, 20, 20, 5}, {"a", 12, 20, 10, 242, 298}},
        Zoom = {{"c", 10.5, 10.5, 6.5}, {"l", 15.5, 15.5, 20.5, 20.5}, {"l", 8, 10.5, 13, 10.5}, {"l", 10.5, 8, 10.5, 13}},
        XRay = {{"p", 12, 4, 3, 9, 12, 14, 21, 9, 12, 4}, {"p", 3, 13, 12, 18, 21, 13}},
        Selector = {{"c", 12, 12, 6.5}, {"l", 12, 2, 12, 7}, {"l", 12, 17, 12, 22}, {"l", 2, 12, 7, 12}, {"l", 17, 12, 22, 12}, {"d", 12, 12, 1}},
        TPPlayer = {{"l", 3, 12, 12, 12}, {"p", 8, 8, 12, 12, 8, 16}, {"c", 18, 8, 2.5}, {"a", 18, 20, 4, 180, 360}},
        Spectate = {{"r", 3, 5, 18, 12, 2}, {"l", 8, 21, 16, 21}, {"l", 12, 17, 12, 21}, {"c", 12, 11, 2.5}},
        Orbit = {{"c", 12, 12, 9}, {"d", 12, 12, 2}, {"d", 19, 7, 1.8}},
        Waypoint = {{"a", 12, 10, 6.5, 150, 390}, {"p", 6.4, 13.25, 12, 21, 17.6, 13.25}, {"c", 12, 10, 2.2}},
        Spawn = {{"l", 6, 3, 6, 21}, {"p", 6, 4, 18, 4, 15, 8, 18, 12, 6, 12}},
        Prompt = {{"r", 3, 5, 18, 14, 4}, {"p", 15, 9, 10, 9, 10, 15, 15, 15}, {"l", 10, 12, 14, 12}},
        Magnet = {{"a", 12, 10, 6, 180, 360}, {"l", 6, 10, 6, 21}, {"l", 18, 10, 18, 21}, {"l", 3.5, 17, 8.5, 17}, {"l", 15.5, 17, 20.5, 17}},
        AntiVoid = lifering,
        Respawn = {{"a", 12, 12, 8, 30, 330}, {"p", 19, 3, 19, 8, 14, 8}},
        State = {{"c", 8, 6, 2}, {"p", 8, 9, 8, 15, 14, 15, 14, 20}, {"l", 8, 12, 16, 12}},
        Spin = {{"a", 12, 12, 8, 20, 300}, {"p", 21, 5, 19, 11, 14, 8}},
        Rejoin = {{"l", 4, 9, 18, 9}, {"p", 14, 5, 18, 9, 14, 13}, {"l", 20, 15, 6, 15}, {"p", 10, 11, 6, 15, 10, 19}},
        Hop = {{"c", 12, 12, 9}, {"l", 3, 12, 21, 12}, {"l", 12, 3, 12, 21}, {"a", 3, 12, 9, 310, 410}, {"a", 21, 12, 9, 130, 230}},
        Potato = chip,
        AFK = {{"c", 12, 12, 9}, {"p", 12, 7, 12, 12, 16, 14}},
        AutoClick = {{"p", 6, 4, 6, 17, 10, 13, 13, 19, 15, 18, 12, 12, 17, 12, 6, 4}, {"l", 16, 5, 19, 3}, {"l", 18, 8, 21, 8}},
        Trash = {{"l", 4, 7, 20, 7}, {"p", 9, 7, 9, 4, 15, 4, 15, 7}, {"p", 6, 7, 7, 20, 17, 20, 18, 7}, {"l", 10, 11, 10, 16}, {"l", 14, 11, 14, 16}},
        Sun = sun,
        Map = {{"p", 3, 6, 9, 4, 15, 6, 21, 4, 21, 18, 15, 20, 9, 18, 3, 20, 3, 6}, {"l", 9, 4, 9, 18}, {"l", 15, 6, 15, 20}},
        Info = {{"c", 12, 12, 9}, {"l", 12, 11, 12, 17}, {"d", 12, 7.5, 1}},
        Snow = {{"l", 12, 3, 12, 21}, {"l", 4.2, 7.5, 19.8, 16.5}, {"l", 4.2, 16.5, 19.8, 7.5}},
        Mute = {{"p", 4, 9, 8, 9, 13, 5, 13, 19, 8, 15, 4, 15, 4, 9}, {"l", 16, 9, 21, 15}, {"l", 21, 9, 16, 15}},
        Save = {{"r", 4, 4, 16, 16, 2}, {"p", 8, 4, 8, 9, 15, 9, 15, 4}, {"r", 8, 13, 8, 7, 1}},
        Minus = {{"l", 6, 12, 18, 12}},
        Players = {{"c", 12, 8, 4}, {"a", 12, 20, 8, 180, 360}, {"l", 4, 20, 20, 20}},
        Keyboard = {{"r", 3, 6, 18, 12, 2}, {"d", 7, 10, 0.8}, {"d", 11, 10, 0.8}, {"d", 15, 10, 0.8}, {"d", 18, 10, 0.8}, {"l", 8, 14, 16, 14}},
        Folder = {{"p", 3, 7, 3, 19, 21, 19, 21, 9, 11, 9, 9, 6, 3, 6, 3, 7}},
        Light = {{"c", 12, 10, 5.5}, {"l", 9.5, 18, 14.5, 18}, {"l", 10.5, 21, 13.5, 21}},
        Shield = {{"p", 12, 3, 19, 6, 19, 12, 12, 21, 5, 12, 5, 6, 12, 3}, {"p", 9, 12, 11.5, 14.5, 15.5, 9.5}},
    }
end
for k, v in pairs({
    Box = {{"r", 3, 8, 13, 13, 1.5}, {"p", 3, 8, 8, 3, 21, 3, 16, 8}, {"p", 21, 3, 21, 16, 16, 21}},
    Crosshair = {{"c", 12, 12, 5}, {"l", 12, 2, 12, 7}, {"l", 12, 17, 12, 22}, {"l", 2, 12, 7, 12}, {"l", 17, 12, 22, 12}},
    Dash = {{"l", 3, 8, 12, 8}, {"l", 2, 12, 10, 12}, {"l", 3, 16, 12, 16}, {"p", 13, 6, 21, 12, 13, 18}},
    Glide = {{"p", 3, 9, 12, 4, 21, 9, 12, 12, 3, 9}, {"l", 12, 12, 12, 20}, {"l", 9, 20, 15, 20}},
    Follow = {{"c", 6, 12, 3}, {"c", 18, 12, 3}, {"l", 9, 12, 15, 12}, {"p", 12, 9, 15, 12, 12, 15}},
    Bell = {{"a", 12, 10, 6, 180, 360}, {"l", 6, 10, 6, 16}, {"l", 18, 10, 18, 16}, {"l", 4, 17, 20, 17}, {"c", 12, 20, 1.5}},
    Notes = {{"r", 5, 3, 14, 18, 2}, {"l", 8, 8, 16, 8}, {"l", 8, 12, 16, 12}, {"l", 8, 16, 13, 16}},
    Code = {{"p", 8, 6, 3, 12, 8, 18}, {"p", 16, 6, 21, 12, 16, 18}, {"l", 14, 4, 10, 20}},
}) do Config.Icons[k] = v end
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

local XMAS = 11 -- default theme

local T = THEMES[11]
local themeIndex = 11
local Accent = T.accent
local S = {anim = true, low = false, quality = "High", mult = 1, opac = 1, uiScale = 1, toasts = true, toggleKey = Enum.KeyCode.RightShift,
    panicKey = Enum.KeyCode.End, dashKey = Enum.KeyCode.X, round = 0, remember = false, toastPos = "Top", snow = true}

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
    corner(b, "s")
    style(b, function()
        b.Font = fontB()
        if isAccent then
            b.BackgroundColor3 = Accent; b.BackgroundTransparency = 0; b.TextColor3 = WHITE
        else
            b.BackgroundColor3 = T.input; b.BackgroundTransparency = math.min(1, T.cardT * 0.6) * S.mult; b.TextColor3 = T.text
        end
    end)
    if cb then b.MouseButton1Click:Connect(function() safeCall(cb) end) end
    return b
end

-- Vector icon renderer: draws Config.Icons entries with thin rounded Frames / UIStrokes
local function resolveColor(c)
    if type(c) == "function" then return c() end
    if typeof(c) == "Color3" then return c end
    if c == "accent" then return Accent end
    return T[c or "text"] or T.text
end

local function drawIcon(parent, name, px, color, props)
    local def = Config.Icons[name] or Config.Icons.Home
    local holder = New("Frame", {Parent = parent, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(px, px), Name = "Icon_" .. tostring(name)})
    for k, v in pairs(props or {}) do holder[k] = v end
    local sc = px / 24
    local th = math.max(1.5, px / 13)
    local strokes, fills = {}, {}

    local function line(x1, y1, x2, y2)
        x1, y1, x2, y2 = x1 * sc, y1 * sc, x2 * sc, y2 * sc
        local dx, dy = x2 - x1, y2 - y1
        local len = math.sqrt(dx * dx + dy * dy) + th * 0.6
        local f = New("Frame", {Parent = holder, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2), Size = UDim2.fromOffset(len, th), Rotation = math.deg(math.atan2(dy, dx))})
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0.5, 0)})
        table.insert(fills, f)
    end
    local function ring(cx, cy, r)
        local rr = r * sc - th / 2
        local f = New("Frame", {Parent = holder, BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.fromOffset(cx * sc - rr, cy * sc - rr), Size = UDim2.fromOffset(rr * 2, rr * 2)})
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0.5, 0)})
        table.insert(strokes, New("UIStroke", {Parent = f, Thickness = th, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}))
    end
    local function dot(cx, cy, r)
        local rr = math.max(r * sc, th * 0.6)
        local f = New("Frame", {Parent = holder, BorderSizePixel = 0, Position = UDim2.fromOffset(cx * sc - rr, cy * sc - rr), Size = UDim2.fromOffset(rr * 2, rr * 2)})
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0.5, 0)})
        table.insert(fills, f)
    end
    local function rect(x, y, w, h, rad)
        local f = New("Frame", {Parent = holder, BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.fromOffset(x * sc + th / 2, y * sc + th / 2), Size = UDim2.fromOffset(w * sc - th, h * sc - th)})
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0, math.max(0, (rad or 0) * sc - th / 2))})
        table.insert(strokes, New("UIStroke", {Parent = f, Thickness = th, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}))
    end

    for _, pr in ipairs(def) do
        local k = pr[1]
        if k == "l" then
            line(pr[2], pr[3], pr[4], pr[5])
        elseif k == "p" then
            for i = 2, #pr - 3, 2 do line(pr[i], pr[i + 1], pr[i + 2], pr[i + 3]) end
        elseif k == "c" then
            ring(pr[2], pr[3], pr[4])
        elseif k == "d" then
            dot(pr[2], pr[3], pr[4])
        elseif k == "r" then
            rect(pr[2], pr[3], pr[4], pr[5], pr[6])
        elseif k == "a" then
            local cx, cy, r, a1, a2 = pr[2], pr[3], pr[4], pr[5], pr[6]
            local n = math.max(4, math.ceil(math.abs(a2 - a1) / 22))
            local px0, py0
            for i = 0, n do
                local a = math.rad(a1 + (a2 - a1) * i / n)
                local x, y = cx + math.cos(a) * r, cy + math.sin(a) * r
                if px0 then line(px0, py0, x, y) end
                px0, py0 = x, y
            end
        end
    end

    local function paint()
        local col = resolveColor(color)
        for _, f in ipairs(fills) do f.BackgroundColor3 = col end
        for _, st in ipairs(strokes) do st.Color = col end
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

-- Buttons with vector icons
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
    local track = New("TextButton", {Parent = parent, Size = UDim2.fromOffset(40, 22), Text = "", AutoButtonColor = false, BorderSizePixel = 0})
    corner(track, "p")
    local knob = New("Frame", {Parent = track, Size = UDim2.fromOffset(16, 16), BackgroundColor3 = WHITE, BorderSizePixel = 0,
        Position = on and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)})
    New("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    style(track, function() track.BackgroundColor3 = on and Accent or T.off end)
    local obj = {}
    function obj.Set(v, silent)
        on = v
        tw(knob, {Position = on and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)}, 0.15)
        tw(track, {BackgroundColor3 = on and Accent or T.off}, 0.15)
        if not silent and cb then safeCall(cb, on) end
    end
    function obj.Get() return on end
    track.MouseButton1Click:Connect(function() obj.Set(not on) end)
    obj.Frame = track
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

local function slider(parent, min, max, val, cb, size, pos, step)
    local bar = New("Frame", {Parent = parent, Size = size or UDim2.new(1, 0, 0, 6), Position = pos or UDim2.new(), BorderSizePixel = 0})
    paintBG(bar, "off"); corner(bar, "p")
    local fill = New("Frame", {Parent = bar, Size = UDim2.fromScale(0, 1), BorderSizePixel = 0})
    accentBG(fill); corner(fill, "p")
    local knob = New("Frame", {Parent = bar, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0})
    New("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    local hit = New("TextButton", {Parent = bar, Size = UDim2.new(1, 0, 0, 24), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundTransparency = 1, Text = ""})
    local v, dragging = val, false
    local function render()
        local a = math.clamp((v - min) / (max - min), 0, 1)
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
    end
    local function setFrom(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
        local raw = min + (max - min) * a
        if step and step > 0 then
            v = math.clamp(min + math.floor((raw - min) / step + 0.5) * step, min, max)
        else
            v = math.floor(raw + 0.5)
        end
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
local toastHolder = New("Frame", {Parent = gui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10),
    Size = UDim2.fromOffset(340, 10), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 50})
list(toastHolder, 6, nil, Enum.HorizontalAlignment.Center)
toast = function(text, kind, dur)
    if S.toasts == false and kind ~= "bad" then return end
    local col = kind == "bad" and BAD or (kind == "good" and GOOD or Accent)
    local f = New("Frame", {Parent = toastHolder, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0,
        BackgroundColor3 = T.card, BackgroundTransparency = 1, ZIndex = 51})
    New("UICorner", {Parent = f, CornerRadius = UDim.new(0, 10)})
    local st = New("UIStroke", {Parent = f, Color = col, Thickness = 1.5, Transparency = 1})
    pad(f, 9)
    local l = New("TextLabel", {Parent = f, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text,
        TextWrapped = true, TextSize = 13, Font = Enum.Font.GothamBold, TextColor3 = T.text, TextTransparency = 1, ZIndex = 52})
    tw(f, {BackgroundTransparency = 0.05}, 0.2); tw(st, {Transparency = 0}, 0.2); tw(l, {TextTransparency = 0}, 0.2)
    task.delay(dur or 3, function()
        if f.Parent then
            tw(f, {BackgroundTransparency = 1}, 0.25); tw(st, {Transparency = 1}, 0.25); tw(l, {TextTransparency = 1}, 0.25)
            task.wait(0.3)
            f:Destroy()
        end
    end)
end

-- Main window
local DESIGN_W, DESIGN_H = 660, 420
local SIZE_ORDER = {"Small", "Medium", "Large"}
-- Medium is exactly 2x Small, Large is exactly 2x Medium. Tune Small here; everything else follows.
local SMALL_SCALE = 0.6
local SIZE_SCALE = {Small = SMALL_SCALE, Medium = SMALL_SCALE * 2, Large = SMALL_SCALE * 4}
local sizeName = "Medium"
local function targetScale()
    local v = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    return math.max(0.35, math.min(SIZE_SCALE[sizeName] * S.uiScale, (v.X - 24) / DESIGN_W, (v.Y - 24) / DESIGN_H))
end

local shadow = New("ImageLabel", {Parent = gui, BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ImageColor3 = Color3.new(0, 0, 0),
    ImageTransparency = 0.5, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 0})

local main = New("Frame", {Name = "Main", Parent = gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(DESIGN_W, DESIGN_H), BorderSizePixel = 0, ClipsDescendants = true, Visible = false})
local mainScale = New("UIScale", {Parent = main, Scale = targetScale()})
local mainGrad = New("UIGradient", {Parent = main, Enabled = false})
corner(main); stroke(main)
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

-- Header
local header = frame(main, "panel", UDim2.new(1, 0, 0, 46))
local logo = New("ImageLabel", {Parent = header, BackgroundTransparency = 1, BorderSizePixel = 0, ImageTransparency = 0, Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(12, 8), ScaleType = Enum.ScaleType.Fit})
applyLogo(logo)
label(header, "SILO", 17, "text", true, {Position = UDim2.fromOffset(46, 8), Size = UDim2.fromOffset(60, 30), TextYAlignment = Enum.TextYAlignment.Center})

local tabHolder = New("Frame", {Parent = header, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(318, 30)})
list(tabHolder, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

local winCtl = New("Frame", {Parent = header, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(66, 28)})
list(winCtl, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

local content = New("Frame", {Parent = main, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 1, -46), ClipsDescendants = true})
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
        if not main.Visible or not back.Visible then return end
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

-- Open / close
local isOpen = false
ENV.SILO_MENU_OPEN = function() return isOpen end
local function setOpen(v)
    isOpen = v
    if v then
        main.Visible = true
        local ts = targetScale()
        mainScale.Scale = ts * 0.92
        tw(mainScale, {Scale = ts}, 0.22)
    else
        tw(mainScale, {Scale = targetScale() * 0.92}, 0.18)
        task.delay(S.anim and 0.19 or 0, function() if not isOpen then main.Visible = false end end)
    end
end

-- Window controls
iconButton(winCtl, "Resize", UDim2.fromOffset(28, 28), function()
    local idx = table.find(SIZE_ORDER, sizeName) or 2
    sizeName = SIZE_ORDER[idx % #SIZE_ORDER + 1]
    tw(mainScale, {Scale = targetScale()}, 0.3)
    if UI.sizeSync then UI.sizeSync() end
    toast("Window size: " .. sizeName, "good", 1.2)
end, false, 14)
iconButton(winCtl, "Close", UDim2.fromOffset(28, 28), function() setOpen(false) end, false, 14)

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
    if gp then return end
    if i.KeyCode == S.toggleKey then setOpen(not isOpen)
    elseif i.KeyCode == S.panicKey then UI.panic() end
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

local TAB_RIGHT = (Config.TabSide ~= "Left")
local sidebar = frame(hubPage, "panel", UDim2.new(0, 124, 1, 0), {Position = TAB_RIGHT and UDim2.new(1, -124, 0, 0) or UDim2.new(0, 0, 0, 0)})
list(sidebar, 3); pad(sidebar, 8)

local hubContent = New("Frame", {Parent = hubPage, BackgroundTransparency = 1, Position = TAB_RIGHT and UDim2.fromOffset(0, 0) or UDim2.fromOffset(124, 0), Size = UDim2.new(1, -124, 1, 0)})
-- Settings page lives inside the content area, it is shown by its sidebar button like any other tab
local settingsFrame = New("Frame", {Name = "SettingsTab", Parent = hubContent, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36),
    Size = UDim2.new(1, 0, 1, -36), Visible = false})

local function newTabFrame()
    local sf = New("ScrollingFrame", {Parent = hubContent, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36),
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ScrollingDirection = Enum.ScrollingDirection.Y})
    list(sf, 8); pad(sf, 10)
    return sf
end

local featureToggles, featureCards, featureCount = {}, {}, 0
local updateActive
local searchBox = textbox(hubContent, "", UDim2.new(1, -20, 0, 26), {Position = UDim2.fromOffset(10, 6), PlaceholderText = "Search features...", TextXAlignment = Enum.TextXAlignment.Left})
New("UIPadding", {Parent = searchBox, PaddingLeft = UDim.new(0, 28)})
drawIcon(searchBox, "Search", 14, "sub", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -20, 0.5, 0)})
local searchTab = newTabFrame()
local searchEmpty = label(searchTab, "No features match your search", 12, "sub", false, {Size = UDim2.new(1, 0, 0, 20), Visible = false, LayoutOrder = 0})

local HUB_FROM = {slide = {14, 36}, rise = {0, 50}, drop = {0, 22}, swing = {-14, 36}, zoom = {0, 44}}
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
                    tw(t, {Position = UDim2.fromOffset(0, 36)}, 0.24, easeStyle())
                else
                    t.Position = UDim2.fromOffset(0, 36)
                end
            end
        else
            t.Visible = false
        end
    end
    for n, b in pairs(hubBtns) do
        tw(b, {BackgroundTransparency = (n == name) and 0 or 1}, 0.18)
        if hubRepaint[n] then hubRepaint[n]() end
    end
    if hubOnSelect[name] then pcall(hubOnSelect[name]) end
end

local function runSearch(q)
    q = string.lower(q or ""):match("^%s*(.-)%s*$")
    local hits = 0
    for _, fc in ipairs(featureCards) do
        local hit = q ~= "" and (string.find(string.lower(fc.title), q, 1, true) or string.find(string.lower(fc.desc), q, 1, true))
        if hit then hits += 1; fc.card.Parent = searchTab else fc.card.Parent = fc.parent end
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
    local b = New("TextButton", {Parent = sidebar, Size = UDim2.new(1, 0, 0, 32), Text = name, TextSize = 12, BorderSizePixel = 0, AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1})
    corner(b, "s")
    New("UIPadding", {Parent = b, PaddingLeft = UDim.new(0, 30)})
    local _, hubIconPaint = drawIcon(b, icon, 16, function() return (hubCurrent == name) and WHITE or T.text end, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -22, 0.5, 0)})
    local cnt = New("TextLabel", {Parent = b, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(16, 14),
        TextSize = 10, Text = "", TextXAlignment = Enum.TextXAlignment.Right})
    local function paintB()
        local a = (hubCurrent == name)
        b.BackgroundColor3 = Accent
        b.TextColor3 = a and WHITE or T.text
        b.Font = fontB()
        cnt.Font = fontB()
        cnt.TextColor3 = a and WHITE or T.sub
        if hubIconPaint then hubIconPaint() end
    end
    style(b, paintB)
    hubRepaint[name] = paintB
    -- no applyAll() here any more: re-styling the whole GUI on every click caused the hitch and fought the tweens
    b.MouseButton1Click:Connect(function() selectHub(name) end)
    b.MouseEnter:Connect(function() if hubCurrent ~= name then tw(b, {BackgroundTransparency = 0.82}, 0.12) end end)
    b.MouseLeave:Connect(function() if hubCurrent ~= name then tw(b, {BackgroundTransparency = 1}, 0.12) end end)
    hubBtns[name] = b
    return cnt
end

local function addHubTab(name, icon, builder, blurb)
    local tf = newTabFrame()
    local cnt = addHubButton(name, icon, tf)

    -- tab header: title, blurb and a per-tab "All off" button
    local keys = {}
    tabKeys[name] = keys
    curTabKeys = keys
    local hdr = New("Frame", {Parent = tf, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 0})
    local lf = New("Frame", {Parent = hdr, BackgroundTransparency = 1, Size = UDim2.new(1, -84, 1, 0)})
    list(lf, 8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    label(lf, string.upper(name), 12, "text", true, {Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1})
    label(lf, blurb or "", 10, "sub", false, {Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2})
    local ab = button(hdr, "All off", UDim2.fromOffset(74, 22), function()
        for _, k in ipairs(keys) do if offs[k] then pcall(offs[k]) end end
        toast(name .. ": all features off", "good", 1.2)
    end)
    ab.AnchorPoint = Vector2.new(1, 0.5); ab.Position = UDim2.fromScale(1, 0.5); ab.TextSize = 11

    local before = featureCount
    builder(tf)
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
    label(head, desc or "", 10, "sub", false, {Position = UDim2.fromOffset(34, 21), Size = UDim2.new(0.52, -34, 0, 14)})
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
-- HUSS VALLEY. The script runs hidden (embedded mode) and every one of its categories
-- becomes a tab in the sidebar: Runner, Catcher, Rewards, Wheel, Journey, Map Vote, Utilities, Misc.
-- Settings follows below them.
------------------------------------------------------------------------
do
    local huss = Config.Games[1]
    local HUSS_ICONS = {Runner = "Sprint", Catcher = "Crosshair", Rewards = "Trophy", Wheel = "Spin", Journey = "Map", ["Map Vote"] = "Compass", Utilities = "Tools", Misc = "Settings"}
    local HUSS_ORDER = {"Runner", "Catcher", "Rewards", "Wheel", "Journey", "Map Vote", "Utilities", "Misc"}
    local hussKeyN = 0
    local st, api, loadError

    if not loadstring then
        loadError = "loadstring is not supported by your executor"
        toast(loadError, "bad")
    else
        local fn, err = loadstring(huss.Source)
        if not fn then
            loadError = "Compile error: " .. tostring(err)
            toast("Script compile error: " .. toastErr(err), "bad")
        else
            ENV.SILO_EMBED = true
            ENV.SILO_GAME_API = nil
            -- alerts can come from threads with a lowered permission level, which cannot build GUI:
            -- queue them and show them from this (full permission) thread
            local notifyQueue, notifyAlive = {}, true
            ENV.SILO_NOTIFY = function(msg) table.insert(notifyQueue, msg) end
            table.insert(unloadHooks, function() notifyAlive = false end)
            task.spawn(function()
                while notifyAlive do
                    local msg = table.remove(notifyQueue, 1)
                    if msg then pcall(toast, msg, nil, 2.5) else task.wait(0.15) end
                end
            end)

            -- the game script lowers its thread permission level while it loads (setthreadidentity);
            -- run it in its own thread so the hub keeps its permissions, and restore them afterwards
            local savedId = type(getthreadidentity) == "function" and getthreadidentity() or nil
            local finished, ok, e = false, false, nil
            task.spawn(function()
                ok, e = pcall(fn)
                finished = true
            end)
            local t0 = os.clock()
            while not finished and os.clock() - t0 < 40 do task.wait() end
            if not finished then ok, e = false, "the game script took longer than 40 seconds to start" end
            if savedId and type(setthreadidentity) == "function" then pcall(setthreadidentity, savedId) end
            ENV.SILO_EMBED = nil
            if not ok then
                loadError = "Runtime error: " .. tostring(e)
                toast("Script runtime error: " .. toastErr(e), "bad")
            else
                api = ENV.SILO_GAME_API
                ENV.SILO_GAME_API = nil
                if api and type(api.Features) == "table" then
                    st = {features = api.Features, refreshers = {}}
                    -- unload also stops every Huss Valley loop / hook / ESP
                    table.insert(unloadHooks, function()
                        if api.Unload then pcall(api.Unload) end
                    end)
                else
                    loadError = "The game script loaded but did not publish any features"
                    toast(loadError, "bad")
                end
            end
        end
    end

    local function featureRow(parent, f, order, st)
        -- category sub-heading (the "sections" of the original menu)
        if f.kind == "section" then
            return label(parent, string.upper(f.label), 10, "sub", true, {Size = UDim2.new(1, 0, 0, 20), LayoutOrder = order,
                TextYAlignment = Enum.TextYAlignment.Bottom})
        end
        if f.kind == "info" then
            local n = 0
            for line in (f.label .. "\n"):gmatch("(.-)\n") do n += math.max(1, math.ceil(#line / 44)) end
            local lines = math.max(f.lines or 1, n)
            local nc = card(parent, UDim2.new(1, 0, 0, lines * 15 + 14), {LayoutOrder = order})
            local il = label(nc, f.label, 11, "sub", false, {Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -24, 1, -14),
                TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top})
            if f.bind then f.bind(function(t) if il.Parent then il.Text = t end end) end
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

        -- multi select: a header row with a summary button; tapping it opens a scrollable checklist
        if f.kind == "multi" then
            local options = f.opts.options
            local nc = card(parent, UDim2.new(1, 0, 0, 36), {LayoutOrder = order})
            nc.AutomaticSize = Enum.AutomaticSize.Y
            New("UIListLayout", {Parent = nc, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0)})
            local head = New("Frame", {Parent = nc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, (f.desc and f.desc ~= "") and 52 or 36), LayoutOrder = 1})
            label(head, f.label, 12, "text", false, {Position = UDim2.fromOffset(12, (f.desc and f.desc ~= "") and 6 or 0), Size = UDim2.new(1, -150, 0, (f.desc and f.desc ~= "") and 18 or 36),
                TextYAlignment = Enum.TextYAlignment.Center})
            if f.desc and f.desc ~= "" then
                label(head, f.desc, 10, "sub", false, {Position = UDim2.fromOffset(12, 25), Size = UDim2.new(1, -150, 0, 24),
                    TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Top})
            end
            local panel = New("Frame", {Parent = nc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = 2, Visible = false})
            New("UIListLayout", {Parent = panel, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)})
            New("UIPadding", {Parent = panel, PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)})
            local selected = {}
            local summaryBtn
            local rows = {}
            local function summary()
                local n = 0
                for _ in pairs(selected) do n += 1 end
                if n == 0 then return f.placeholder or "None" end
                return n .. " selected"
            end
            local function paint(b, on)
                b.BackgroundColor3 = on and Accent or T.input
                b.BackgroundTransparency = on and 0 or b.BackgroundTransparency
                b.TextColor3 = on and WHITE or T.text
            end
            local function reload()
                selected = {}
                for k in pairs(f.get()) do selected[k] = true end
                for o, b in pairs(rows) do paint(b, selected[o] and true or false) end
                if summaryBtn then summaryBtn.Text = summary() end
            end
            local function commit()
                f.set(selected)
                if summaryBtn then summaryBtn.Text = summary() end
            end
            summaryBtn = button(head, summary(), UDim2.fromOffset(112, 24), function()
                panel.Visible = not panel.Visible
            end, false, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), TextTruncate = Enum.TextTruncate.AtEnd})
            button(panel, "Clear selection", UDim2.new(1, 0, 0, 26), function()
                selected = {}
                for o, b in pairs(rows) do paint(b, false) end
                commit()
            end, false, {LayoutOrder = 0})
            local listH = math.min(#options * 30, 180)
            local list = New("ScrollingFrame", {Parent = panel, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, listH),
                CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, LayoutOrder = 1})
            New("UIListLayout", {Parent = list, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)})
            for i, o in ipairs(options) do
                local ob = button(list, tostring(o), UDim2.new(1, -6, 0, 26), function()
                    selected[o] = (not selected[o]) or nil
                    paint(rows[o], selected[o] and true or false)
                    commit()
                end, false, {LayoutOrder = i, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
                rows[o] = ob
            end
            reload()
            table.insert(st.refreshers, reload)
            return nc
        end

        local isSlider = f.kind == "slider"
        local hasDesc = f.desc ~= nil and f.desc ~= ""
        local rowH = isSlider and (hasDesc and 64 or 52) or (hasDesc and 58 or 36)
        local row = card(parent, UDim2.new(1, 0, 0, rowH), {LayoutOrder = order})
        if hasDesc or isSlider then
            label(row, f.label, 12, "text", false, {Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -150, 0, 18),
                TextYAlignment = Enum.TextYAlignment.Center})
        else
            label(row, f.label, 12, "text", false, {Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -150, 0, 36),
                TextYAlignment = Enum.TextYAlignment.Center})
        end
        if hasDesc then
            if isSlider then
                label(row, f.desc, 10, "sub", false, {Position = UDim2.fromOffset(12, 26), Size = UDim2.new(1, -24, 0, 14)})
            else
                label(row, f.desc, 10, "sub", false, {Position = UDim2.fromOffset(12, 25), Size = UDim2.new(1, -150, 0, 28),
                    TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Top})
            end
        end
        local midY = (isSlider and 0) or (hasDesc and 0.5 or 0.5)

        if f.kind == "toggle" then
            local tg = toggle(row, f.get() and true or false, function(v) f.set(v) end)
            tg.Frame.AnchorPoint = Vector2.new(1, 0.5)
            tg.Frame.Position = UDim2.new(1, -12, midY, 0)
            if f.bind then f.bind(function(v) tg.Set(v and true or false, true) end) end
            table.insert(st.refreshers, function() tg.Set(f.get() and true or false, true) end)
            -- "All off" / Panic / unload switch the Huss Valley toggles off too
            hussKeyN += 1
            local key = "huss_" .. hussKeyN
            offs[key] = function()
                if f.get() then pcall(f.set, false) end
                tg.Set(false, true)
            end
            if curTabKeys then table.insert(curTabKeys, key) end

        elseif f.kind == "button" then
            button(row, "Run", UDim2.fromOffset(64, 24), function()
                f.set()
                for _, r in ipairs(st.refreshers) do pcall(r) end
            end, true,
                {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, midY, 0)})

        elseif f.kind == "cycle" then
            local opts = f.opts.options
            local cb = button(row, tostring(f.get()), UDim2.fromOffset(112, 24), function()
                if #opts == 0 then return end
                local i = table.find(opts, f.get()) or 0
                f.set(opts[i % #opts + 1])
                for _, r in ipairs(st.refreshers) do pcall(r) end
            end, false, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, midY, 0),
                TextTruncate = Enum.TextTruncate.AtEnd})
            if f.bind then f.bind(function(v) cb.Text = tostring(v) end) end
            table.insert(st.refreshers, function() cb.Text = tostring(f.get()) end)

        elseif f.kind == "input" then
            local box = textbox(row, tostring(f.get() or ""), UDim2.fromOffset(120, 24),
                {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, midY, 0)})
            if f.placeholder then box.PlaceholderText = f.placeholder; box.TextSize = 11 end
            box.FocusLost:Connect(function(enter) if enter or (f.opts and f.opts.commitOnBlur) then f.set(box.Text) end end)
            if f.bind then f.bind(function(v) box.Text = tostring(v) end) end
            table.insert(st.refreshers, function() box.Text = tostring(f.get() or "") end)

        elseif isSlider then
            local stp = f.opts.step or 1
            local fmt = stp >= 1 and "%d" or (stp >= 0.01 and "%.2f" or "%.3f")
            local valueLbl = label(row, "", 11, "sub", false, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6),
                Size = UDim2.fromOffset(80, 20), TextXAlignment = Enum.TextXAlignment.Right})
            local sl = slider(row, f.opts.min, f.opts.max, f.get(), function(v)
                f.set(v)
                valueLbl.Text = string.format(fmt, f.get())
            end, UDim2.new(1, -24, 0, 6), UDim2.new(0, 12, 0, hasDesc and 50 or 34), stp)
            valueLbl.Text = string.format(fmt, f.get())
            if f.bind then f.bind(function(v) sl.Set(v); valueLbl.Text = string.format(fmt, v) end) end
            table.insert(st.refreshers, function() sl.Set(f.get()); valueLbl.Text = string.format(fmt, f.get()) end)
        end
        return row
    end

    if st then
        local hidden = {}
        for _, n in ipairs(huss.HideCategories or {}) do hidden[n] = true end
        local byName, seen = {}, {}
        for _, f in ipairs(st.features) do
            if not hidden[f.page] then
                local g = byName[f.page]
                if not g then g = {name = f.page, items = {}}; byName[f.page] = g; table.insert(seen, g) end
                table.insert(g.items, f)
            end
        end
        -- tab order: the Huss Valley categories in their fixed order, then anything else
        local ordered, used = {}, {}
        for _, n in ipairs(HUSS_ORDER) do
            if byName[n] then table.insert(ordered, byName[n]); used[n] = true end
        end
        for _, g in ipairs(seen) do
            if not used[g.name] then table.insert(ordered, g); used[g.name] = true end
        end

        for _, g in ipairs(ordered) do
            addHubTab(g.name, HUSS_ICONS[g.name] or "Game", function(tab)
                for fi, f in ipairs(g.items) do
                    local c = featureRow(tab, f, fi, st)
                    if c and f.kind ~= "info" and f.kind ~= "grid" and f.kind ~= "section" then
                        featureCount += 1
                        table.insert(featureCards, {card = c, parent = tab, title = f.label, desc = g.name .. " " .. tostring(f.desc or "")})
                    end
                end
            end, "Huss Valley")
            hubOnSelect[g.name] = function()
                for _, r in ipairs(st.refreshers) do pcall(r) end
            end
        end
    end

    -- if the game script could not start, say why instead of showing an empty window
    if not st then
        addHubTab("Error", "Info", function(tab)
            local msg = tostring(loadError or "unknown error")
            featureRow(tab, {kind = "info", label = "The game script could not start.\n\n" .. msg, lines = 6}, 1, {refreshers = {}})
            featureRow(tab, {kind = "button", label = "Copy error", set = function()
                pcall(function()
                    if setclipboard then setclipboard(msg) elseif toclipboard then toclipboard(msg) end
                end)
                toast("Error copied", "good", 1.5)
            end}, 2, {refreshers = {}})
        end, "script error")
    end
end


------------------------------------------------------------------------
-- Settings tab (page is built further down into settingsFrame) + first tab
------------------------------------------------------------------------
addHubButton("Settings", "Settings", settingsFrame)
selectHub(hubFirst or "Settings")


------------------------------------------------------------------------
-- 7. SETTINGS
------------------------------------------------------------------------
local fpsLabel
local loadConfigFn
local function buildSettings()
    local sc = New("ScrollingFrame", {Parent = settingsFrame, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y})
    list(sc, 8); pad(sc, 12)

    local function section(icon, title, desc)
        local c = card(sc, UDim2.new(1, 0, 0, 0), {AutomaticSize = Enum.AutomaticSize.Y})
        pad(c, 10); list(c, 8)
        local hd = New("Frame", {Parent = c, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = 0})
        drawIcon(hd, icon, 18, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0)})
        label(hd, title, 14, "text", true, {Position = UDim2.fromOffset(26, 0), Size = UDim2.new(0.6, -26, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
        if desc then label(hd, desc, 10, "sub", false, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center}) end
        return c
    end
    local function row(parent, text, order, subText)
        local r = New("Frame", {Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, subText and 36 or 28), LayoutOrder = order})
        label(r, text, 12, "text", false, {Size = UDim2.new(1, -130, 0, subText and 18 or 28), TextYAlignment = subText and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center})
        if subText then label(r, subText, 10, "sub", false, {Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, -130, 0, 14)}) end
        local rt = New("Frame", {Parent = r, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X})
        list(rt, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
        return rt
    end
    local function sliderRow(parent, text, min, max, val, order, fmt, cb)
        local r = New("Frame", {Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = order})
        label(r, text, 12, "text", false, {Size = UDim2.new(1, -70, 0, 18)})
        local vl = label(r, fmt(val), 11, "sub", true, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(64, 18), TextXAlignment = Enum.TextXAlignment.Right})
        local sl = slider(r, min, max, val, function(v) vl.Text = fmt(v); cb(v) end, UDim2.new(1, 0, 0, 6), UDim2.fromOffset(0, 28))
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
    local qa = section("Rocket", "Quick Actions")
    local qr = New("Frame", {Parent = qa, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 1})
    New("UIGridLayout", {Parent = qr, CellSize = UDim2.new(0.25, -6, 1, 0), CellPadding = UDim2.fromOffset(8, 0), SortOrder = Enum.SortOrder.LayoutOrder})
    textIconButton(qr, "Shield", "Panic", UDim2.new(), function() UI.panic() end, true, {LayoutOrder = 1})
    textIconButton(qr, "Save", "Save", UDim2.new(), function() if saveConfig then saveConfig() end end, false, {LayoutOrder = 2})
    textIconButton(qr, "Respawn", "Recenter", UDim2.new(), function()
        main.Position = UDim2.fromScale(0.5, 0.5)
        float.Position = UDim2.new(0, 16, 0.5, -22)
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

    ------------------------------------------------ Themes (with previews)
    local des = section("Brush", "Design Changer", #THEMES .. " themes")
    local ddHolder = New("Frame", {Parent = des, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1})
    local themeDD
    local function setTheme(i, silent)
        themeIndex = i
        T = THEMES[i]
        Accent = T.accent
        if themeDD then themeDD.Set(T.name) end
        syncHSV()
        applyAll()
        if not silent then toast("Theme: " .. T.name, "good", 1.8) end
    end
    themeDD = dropdown(ddHolder, function()
        local t = {}
        for i, th in ipairs(THEMES) do t[i] = th.name end
        return t
    end, function(name)
        for i, th in ipairs(THEMES) do if th.name == name then setTheme(i) break end end
    end, T.name, 260)

    ------------------------------------------------ AI Design Builder v2 (describe it -> get a full design)
    local BUILTIN = #THEMES
    local TM_FILE, KEY_FILE = "SILO_custom_themes.json", "SILO_ai.key"
    local customSpecs = {}
    local KIND_LIST = {"snow", "stars", "sparkle", "bokeh", "embers", "shapes", "rain", "neon", "crt", "sweep", "comet", "lights",
        "petals", "bubbles", "fireflies", "aurora", "pixels", "scan", "glitch", "ripples", "confetti", "orbits", "waves", "dust", "mist", "grid", "eq", "lightning"}
    local KINDS = {}
    for _, k in ipairs(KIND_LIST) do KINDS[k] = true end
    local FONT_LIST = {"Nunito", "Jura", "Ubuntu", "Oswald", "Michroma", "Arcade", "SciFi", "Merriweather", "FredokaOne", "TitilliumWeb", "JosefinSans", "Sarpanch", "SpecialElite", "Roboto", "Kalam"}
    local TRANS_LIST = {"slide", "rise", "drop", "zoom", "swing"}
    local EASE_LIST = {"Quad", "Sine", "Back", "Quint", "Quart", "Elastic", "Linear", "Exponential", "Cubic", "Circular"}
    local function setOf(l) local s = {} for _, v in ipairs(l) do s[v] = true end return s end
    local FONT_OK, TRANS_OK, EASE_OK = setOf(FONT_LIST), setOf(TRANS_LIST), setOf(EASE_LIST)
    local rngAI = Random.new()

    local function H(hx)
        if type(hx) ~= "string" then return nil end
        local ok, c = pcall(function() return Color3.fromHex(hx) end)
        return ok and c or nil
    end
    local function lum(x) return 0.299 * x.R + 0.587 * x.G + 0.114 * x.B end
    local function hexOf(c) return c:ToHex() end
    local function shiftHex(hx, d)
        local c = H(hx)
        if not c then return hx end
        local h, s, v = c:ToHSV()
        return Color3.fromHSV((h + d) % 1, s, v):ToHex()
    end

    -- colour words -> {hue, saturation, value}
    local COLORS = {
        red = {0.99, 0.85, 0.95}, crimson = {0.97, 0.85, 0.85}, ruby = {0.97, 0.8, 0.85}, scarlet = {0.0, 0.9, 1}, blood = {0.99, 0.9, 0.7},
        orange = {0.07, 0.9, 1}, sunset = {0.04, 0.85, 1}, coral = {0.02, 0.6, 1}, peach = {0.06, 0.4, 1}, lava = {0.03, 0.95, 1}, fire = {0.05, 0.95, 1},
        gold = {0.12, 0.8, 0.95}, golden = {0.12, 0.8, 0.95}, amber = {0.1, 0.9, 1}, yellow = {0.15, 0.85, 1}, lime = {0.25, 0.9, 0.95}, sand = {0.1, 0.45, 0.95},
        green = {0.36, 0.8, 0.9}, emerald = {0.40, 0.85, 0.85}, mint = {0.45, 0.55, 0.95}, forest = {0.35, 0.7, 0.6}, toxic = {0.24, 0.95, 1},
        teal = {0.5, 0.8, 0.85}, cyan = {0.52, 0.85, 1}, aqua = {0.52, 0.75, 1}, ocean = {0.56, 0.8, 0.95}, ice = {0.55, 0.4, 1},
        blue = {0.6, 0.75, 1}, navy = {0.62, 0.8, 0.6}, indigo = {0.68, 0.7, 0.95},
        purple = {0.75, 0.65, 0.95}, violet = {0.76, 0.6, 0.98}, lavender = {0.73, 0.35, 1}, galaxy = {0.75, 0.6, 0.95},
        pink = {0.92, 0.5, 1}, magenta = {0.86, 0.9, 1}, rose = {0.95, 0.55, 0.95}, sakura = {0.94, 0.35, 1}, candy = {0.92, 0.7, 1},
        silver = {0.6, 0.08, 0.78}, gray = {0.6, 0.08, 0.7}, grey = {0.6, 0.08, 0.7}, steel = {0.6, 0.15, 0.75},
        white = {0.6, 0.04, 1}, brown = {0.08, 0.6, 0.6}, chocolate = {0.07, 0.65, 0.5}, spotify = {0.4, 0.86, 0.84}, youtube = {0.0, 0.85, 1},
    }
    -- mood words -> look (fx, font, transition, ease, corner ...)
    local MOODS = {
        {{"neon", "cyber", "cyberpunk"}, fx = {"neon", "eq"}, corner = 4, pulse = 3, font = "Jura", trans = "swing", ease = "Quart", accent = {0.88, 1, 1}},
        {{"matrix", "hacker", "terminal", "hacking"}, fx = {"rain", "scan"}, corner = 0, code = true, pulse = 1.6, trans = "swing", ease = "Linear", accent = {0.36, 0.9, 1}},
        {{"fire", "lava", "ember", "hell", "volcano", "inferno", "magma"}, fx = {"embers", "sweep"}, pulse = 1.4, font = "Oswald", trans = "rise", ease = "Quint", spin = 10, accent = {0.04, 0.95, 1}},
        {{"space", "galaxy", "cosmic", "universe", "nebula", "astro"}, fx = {"stars", "orbits", "comet"}, pulse = 0.9, font = "Ubuntu", trans = "zoom", ease = "Quint", spin = 7, accent = {0.72, 0.6, 1}},
        {{"snow", "winter", "frost", "frozen", "christmas", "xmas", "blizzard"}, fx = {"snow", "sparkle"}, pulse = 0.8, trans = "drop", ease = "Sine", accent = {0.55, 0.5, 1}},
        {{"gold", "royal", "luxury", "premium", "rich", "luxurious"}, fx = {"sparkle", "sweep"}, pulse = 1, font = "Merriweather", trans = "rise", ease = "Sine", accent = {0.12, 0.8, 0.95}},
        {{"retro", "vaporwave", "synthwave", "80s", "outrun"}, fx = {"grid", "sweep"}, pulse = 2, font = "Michroma", corner = 2, trans = "swing", ease = "Quart", accent = {0.9, 0.85, 1}},
        {{"ocean", "sea", "water", "underwater", "bubble", "bubbles", "deep"}, fx = {"bubbles", "mist"}, pulse = 0.8, font = "Jura", trans = "rise", ease = "Sine", spin = 6, accent = {0.56, 0.8, 0.95}},
        {{"forest", "nature", "jungle", "fairy", "firefly", "fireflies", "magic"}, fx = {"fireflies", "dust"}, pulse = 0.8, font = "Merriweather", trans = "rise", ease = "Sine", accent = {0.3, 0.75, 0.9}},
        {{"sakura", "blossom", "spring", "petal", "petals", "cherry"}, fx = {"petals", "sparkle"}, pulse = 0.7, font = "Nunito", corner = 18, trans = "rise", ease = "Back", accent = {0.94, 0.6, 0.95}},
        {{"cute", "kawaii", "candy", "party", "confetti", "fun", "bubbly"}, fx = {"confetti", "bubbles"}, pulse = 1.4, font = "FredokaOne", corner = 20, trans = "zoom", ease = "Elastic", accent = {0.92, 0.7, 1}},
        {{"glass", "frosted", "crystal", "transparent", "blur"}, fx = {"bokeh", "aurora"}, glass = true, pulse = 0.7, trans = "zoom", ease = "Quint"},
        {{"crt", "old tv", "scanline", "scanlines"}, fx = {"crt", "scan"}, code = true, pulse = 2.4, trans = "swing", ease = "Linear"},
        {{"disco", "rainbow", "festive", "lights"}, fx = {"lights", "confetti"}, pulse = 1.5, trans = "zoom", ease = "Back"},
        {{"shiny", "glow", "gleam"}, fx = {"sweep", "sparkle"}, pulse = 1.2},
        {{"dream", "cloud", "calm", "soft", "misty", "fog", "mist", "pastel"}, fx = {"mist", "petals"}, pulse = 0.7, font = "Nunito", corner = 20, trans = "zoom", ease = "Back", spin = 6, accent = {0.75, 0.45, 1}},
        {{"arcade", "pixel", "8bit", "8-bit", "gameboy", "pixels"}, fx = {"pixels", "scan"}, corner = 0, pulse = 3, font = "Arcade", bw = 2, trans = "swing", ease = "Linear", accent = {0.14, 0.95, 1}},
        {{"glitch", "error", "broken", "corrupt", "corrupted"}, fx = {"glitch", "neon"}, corner = 0, pulse = 3, font = "SciFi", bw = 1.5, trans = "swing", ease = "Exponential", accent = {0.98, 0.85, 1}},
        {{"storm", "thunder", "lightning", "stormy"}, fx = {"lightning", "dust"}, pulse = 2.2, font = "Oswald", corner = 6, trans = "drop", ease = "Back", accent = {0.13, 0.75, 1}},
        {{"aurora", "northern"}, fx = {"aurora", "stars"}, pulse = 1, font = "Ubuntu", trans = "zoom", ease = "Quint", spin = 8, accent = {0.42, 0.75, 1}},
        {{"music", "spotify", "audio", "beat", "equalizer", "dj", "song"}, fx = {"eq", "dust"}, pulse = 1, trans = "rise", ease = "Quint", accent = {0.4, 0.86, 0.84}},
        {{"ripple", "ripples", "zen", "pond"}, fx = {"ripples", "sparkle"}, pulse = 0.8, font = "TitilliumWeb", trans = "drop", ease = "Sine", accent = {0.54, 0.8, 0.95}},
        {{"ghost", "haunted", "spooky", "halloween", "horror"}, fx = {"mist", "lightning", "fireflies"}, pulse = 1.3, font = "SpecialElite", corner = 8, trans = "drop", ease = "Sine", accent = {0.07, 0.9, 1}},
        {{"desert", "dune", "mirage"}, fx = {"dust", "sweep"}, pulse = 0.6, font = "JosefinSans", corner = 6, trans = "swing", ease = "Sine", accent = {0.05, 0.75, 0.85}},
        {{"steel", "carbon", "metal", "industrial", "chrome"}, fx = {"sweep", "scan"}, pulse = 1, font = "Oswald", corner = 4, bw = 1.5, trans = "swing", ease = "Quart", accent = {0.08, 1, 1}},
        {{"solar", "sun", "flare"}, fx = {"orbits", "sparkle"}, pulse = 1.2, font = "Michroma", trans = "zoom", ease = "Back", accent = {0.11, 1, 1}},
        {{"toxic", "acid", "radioactive", "slime"}, fx = {"bubbles", "glitch"}, pulse = 1.8, font = "Sarpanch", corner = 6, trans = "drop", ease = "Back", accent = {0.24, 1, 1}},
        {{"wave", "waves", "liquid"}, fx = {"waves", "bubbles"}, pulse = 1, trans = "rise", ease = "Sine"},
        {{"minimal", "clean", "paper", "simple"}, fx = {"dust"}, pulse = 0.4, font = "Roboto", corner = 6, trans = "slide", ease = "Quad"},
    }
    local function has(str, words)
        for _, w in ipairs(words) do if str:find("%f[%w]" .. w) then return true end end
        return false
    end
    local function findBase(d)
        local best, bl = nil, 0
        for _, th in ipairs(THEMES) do
            local nm = th.name:lower()
            if #nm > bl and d:find(nm, 1, true) then best, bl = th, #nm end
        end
        return best
    end
    local function specFromTheme(th)
        local fxd = Config.ThemeFX[th.name] or {}
        local sp = {name = th.name, dark = lum(th.bg) < 0.55, accent = hexOf(th.accent), accent2 = th.accent2 and hexOf(th.accent2) or nil,
            corner = th.corner, pulse = fxd.pulse or 1.1, spin = fxd.spin, fx = {}, code = th.code, font = th.fontR, trans = th.trans, ease = th.ease, bw = th.bw,
            bgT = th.bgT, cardT = th.cardT, strokeT = th.strokeT, gflag = th.glass,
            c = {bg = hexOf(th.bg), panel = hexOf(th.panel), card = hexOf(th.card), input = hexOf(th.input), off = hexOf(th.off), text = hexOf(th.text), sub = hexOf(th.sub), stroke = hexOf(th.stroke)}}
        for _, k in ipairs(fxd) do if KINDS[k] and #sp.fx < 3 then table.insert(sp.fx, k) end end
        if th.grad then sp.grad = {hexOf(th.grad[1]), hexOf(th.grad[2]), th.grad[3]} end
        return sp
    end
    local function dropPalette(sp) sp.c, sp.grad, sp.bgT, sp.cardT, sp.strokeT, sp.gflag = nil, nil, nil, nil, nil, nil end

    -- offline generator: colours, moods, fonts, motion and shape words, optionally "like <existing design>"
    local function keywordSpec(desc)
        local d = desc:lower()
        local base = findBase(d)
        local sp = base and specFromTheme(base) or {dark = true, fx = {}, pulse = 1.1, corner = 12}
        local found = {}
        for name, hsv in pairs(COLORS) do
            local pos = d:find("%f[%w]" .. name)
            if pos then table.insert(found, {pos = pos, hsv = hsv}) end
        end
        table.sort(found, function(a, b) return a.pos < b.pos end)
        local fx, moodAccent = {}, nil
        for _, m in ipairs(MOODS) do
            if has(d, m[1]) then
                for _, k in ipairs(m.fx or {}) do if #fx < 3 and not table.find(fx, k) then table.insert(fx, k) end end
                sp.corner = m.corner or sp.corner
                sp.code = sp.code or m.code
                if m.glass then sp.glass = true end
                sp.font = m.font or sp.font; sp.trans = m.trans or sp.trans; sp.ease = m.ease or sp.ease
                sp.bw = m.bw or sp.bw; sp.spin = m.spin or sp.spin
                if m.pulse then sp.pulse = base and m.pulse or math.max(sp.pulse, m.pulse) end
                moodAccent = moodAccent or m.accent
            end
        end
        if base then for _, k in ipairs(sp.fx) do if #fx < 3 and not table.find(fx, k) then table.insert(fx, k) end end end
        sp.fx = fx
        local light = has(d, {"light", "bright", "pastel", "paper", "clean", "daylight", "white"}) and not has(d, {"dark", "black", "night", "amoled", "midnight"})
        local dark = has(d, {"dark", "black", "night", "amoled", "midnight"})
        if light and sp.dark then sp.dark = false; dropPalette(sp) elseif dark and not sp.dark then sp.dark = true; dropPalette(sp) end
        if found[1] or not base then
            local a = found[1] and found[1].hsv or moodAccent or {0.62, 0.7, 1}
            sp.accent = Color3.fromHSV(a[1], a[2], a[3]):ToHex()
            if found[1] and base then dropPalette(sp) end
        end
        if found[2] then sp.accent2 = Color3.fromHSV(found[2].hsv[1], found[2].hsv[2], found[2].hsv[3]):ToHex() end
        if has(d, {"round", "pill", "bubbly", "soft"}) then sp.corner = 20 end
        if has(d, {"sharp", "square", "boxy", "brutal"}) then sp.corner = 0 end
        if has(d, {"thick", "bold", "outline", "outlined"}) then sp.bw = 2 end
        if has(d, {"animated", "flowing", "shifting", "moving"}) then sp.spin = 8 end
        if has(d, {"bouncy", "bounce", "springy", "elastic"}) then sp.ease = "Elastic"; sp.trans = "zoom" end
        if has(d, {"snappy", "fast", "quick"}) then sp.ease = "Quart" end
        if has(d, {"slow", "smooth", "gentle"}) then sp.ease = "Sine" end
        if has(d, {"wild", "crazy", "intense", "extreme"}) then sp.pulse = 3 end
        if has(d, {"serif", "elegant", "classic"}) then sp.font = "Merriweather" end
        if has(d, {"handwritten", "hand"}) then sp.font = "Kalam" end
        if has(d, {"futuristic", "scifi", "sci-fi", "tech"}) then sp.font = "Michroma" end
        if has(d, {"typewriter", "vintage"}) then sp.font = "SpecialElite" end
        if has(d, {"condensed", "athletic"}) then sp.font = "Oswald" end
        if has(d, {"friendly", "rounded"}) then sp.font = "Nunito" end
        if #sp.fx == 0 then sp.fx = {"sparkle"} end
        local words = {}
        for w in desc:gmatch("%a+") do if #words < 3 then table.insert(words, w:sub(1, 1):upper() .. w:sub(2):lower()) end end
        sp.name = ("AI " .. table.concat(words, " ")):sub(1, 22)
        sp.rot = 30 + (#desc * 17) % 60
        return sp
    end

    local function surpriseSpec()
        local r = rngAI
        local h = r:NextNumber()
        local sp = {dark = r:NextNumber() < 0.8, fx = {}, corner = r:NextInteger(0, 20), pulse = r:NextNumber(0.6, 3), rot = r:NextInteger(20, 160),
            accent = Color3.fromHSV(h, r:NextNumber(0.5, 0.95), 1):ToHex(),
            accent2 = Color3.fromHSV((h + r:NextNumber(0.1, 0.5)) % 1, r:NextNumber(0.5, 0.95), 1):ToHex(),
            trans = TRANS_LIST[r:NextInteger(1, #TRANS_LIST)], ease = EASE_LIST[r:NextInteger(1, #EASE_LIST)],
            bw = ({1, 1.5, 2})[r:NextInteger(1, 3)]}
        local fi = r:NextInteger(1, #FONT_LIST + 1)
        sp.font = FONT_LIST[fi]
        if r:NextNumber() < 0.4 then sp.spin = r:NextInteger(5, 12) end
        local pool = table.clone(KIND_LIST)
        for _ = 1, r:NextInteger(2, 3) do
            local i = r:NextInteger(1, #pool)
            table.insert(sp.fx, table.remove(pool, i))
        end
        sp.name = ("Surprise " .. r:NextInteger(100, 999))
        return sp
    end

    local function remixSpec(th)
        local sp = specFromTheme(th)
        local d = rngAI:NextNumber(0.08, 0.9)
        sp.accent = shiftHex(sp.accent, d)
        if sp.accent2 then sp.accent2 = shiftHex(sp.accent2, d) end
        for k, v in pairs(sp.c) do sp.c[k] = shiftHex(v, d) end
        if sp.grad then sp.grad = {shiftHex(sp.grad[1], d), shiftHex(sp.grad[2], d), sp.grad[3]} end
        sp.fx[math.max(1, math.min(#sp.fx, rngAI:NextInteger(1, math.max(1, #sp.fx))))] = KIND_LIST[rngAI:NextInteger(1, #KIND_LIST)]
        sp.name = ("Remix " .. th.name):sub(1, 22)
        return sp
    end

    -- optional smarter generator: your own Anthropic API key (stored only in your executor workspace)
    local function readKey()
        if isfile and readfile and isfile(KEY_FILE) then
            local ok, k = pcall(readfile, KEY_FILE)
            if ok and type(k) == "string" and #k > 10 then return (k:gsub("%s", "")) end
        end
    end
    local function aiSpec(desc, key)
        local req = request or http_request or (syn and syn.request)
        if not req then return nil, "no request()" end
        local names = {}
        for _, th in ipairs(THEMES) do table.insert(names, th.name) end
        local sys = 'You design complete themes for a Roblox GUI. Reply with ONLY one JSON object, no prose, no code fences: '
            .. '{"name":str max 20 chars,"dark":bool,"bg":"#hex","panel":"#hex","card":"#hex","input":"#hex","off":"#hex","text":"#hex","sub":"#hex","stroke":"#hex",'
            .. '"accent":"#hex","accent2":"#hex","gradient":["#hex","#hex",rotationDegrees],"corner":0-20,"glass":bool,"code":bool,"pulse":0.5-3,'
            .. '"effects":[1 to 3 of ' .. table.concat(KIND_LIST, ",") .. '],"font":one of ' .. table.concat(FONT_LIST, ",") .. ' or null,'
            .. '"transition":one of ' .. table.concat(TRANS_LIST, ",") .. ',"ease":one of ' .. table.concat(EASE_LIST, ",") .. ',"border":0.5-3,"gradientSpin":0-12}. '
            .. 'Choose effects, font and transition that match the mood. Keep text strongly readable on bg. Existing designs for style reference: ' .. table.concat(names, ", ") .. '.'
        local ok, res = pcall(req, {Url = "https://api.anthropic.com/v1/messages", Method = "POST",
            Headers = {["Content-Type"] = "application/json", ["x-api-key"] = key, ["anthropic-version"] = "2023-06-01"},
            Body = HttpService:JSONEncode({model = "claude-haiku-5-5", max_tokens = 900, system = sys, messages = {{role = "user", content = desc}}})})
        if not ok or not res then return nil, "request failed" end
        if res.StatusCode ~= 200 then return nil, "HTTP " .. tostring(res.StatusCode) end
        local ok2, j = pcall(function()
            local d = HttpService:JSONDecode(res.Body)
            local txt = (d.content and d.content[1] and d.content[1].text) or ""
            txt = txt:gsub("```json", ""):gsub("```", "")
            return HttpService:JSONDecode(txt)
        end)
        if not ok2 or type(j) ~= "table" or not H(j.accent) then return nil, "bad reply" end
        local sp = {name = tostring(j.name or "AI Theme"):sub(1, 22), dark = j.dark ~= false, accent = j.accent, accent2 = j.accent2, glass = j.glass == true, code = j.code == true,
            corner = math.clamp(tonumber(j.corner) or 12, 0, 20), pulse = math.clamp(tonumber(j.pulse) or 1.1, 0.5, 3), grad = j.gradient, fx = {}, c = {},
            bw = j.border and math.clamp(tonumber(j.border) or 1, 0.5, 3) or nil, spin = j.gradientSpin and math.clamp(tonumber(j.gradientSpin) or 0, 0, 12) or nil}
        if FONT_OK[j.font] then sp.font = j.font end
        if TRANS_OK[j.transition] then sp.trans = j.transition end
        if EASE_OK[j.ease] then sp.ease = j.ease end
        for _, k in ipairs(type(j.effects) == "table" and j.effects or {}) do if KINDS[k] and #sp.fx < 3 and not table.find(sp.fx, k) then table.insert(sp.fx, k) end end
        if #sp.fx == 0 then sp.fx = {"sparkle"} end
        for _, k in ipairs({"bg", "panel", "card", "input", "off", "text", "sub", "stroke"}) do if H(j[k]) then sp.c[k] = j[k] end end
        return sp
    end

    local function themeFromSpec(sp)
        local fromHSV = Color3.fromHSV
        local ac = H(sp.accent) or C3(99, 102, 241)
        local h, s = ac:ToHSV()
        local ac2 = sp.accent2 and H(sp.accent2) or nil
        local h2 = ac2 and select(1, ac2:ToHSV()) or (h + 0.07) % 1
        local sa = math.clamp(s, 0.35, 0.7)
        local dark = sp.dark ~= false
        local c = {}
        if dark then
            c.bg = fromHSV(h, sa * 0.55, 0.07); c.panel = fromHSV(h, sa * 0.5, 0.115); c.card = fromHSV(h, sa * 0.45, 0.165); c.input = fromHSV(h, sa * 0.5, 0.095)
            c.off = fromHSV(h, sa * 0.3, 0.3); c.text = fromHSV(h, 0.05, 0.96); c.sub = fromHSV(h, 0.18, 0.7); c.stroke = fromHSV(h, sa * 0.6, 0.4)
        else
            c.bg = fromHSV(h, 0.05, 0.97); c.panel = fromHSV(h, 0.07, 0.93); c.card = fromHSV(h, 0.02, 1); c.input = fromHSV(h, 0.06, 0.95)
            c.off = fromHSV(h, 0.1, 0.82); c.text = fromHSV(h, 0.55, 0.16); c.sub = fromHSV(h, 0.3, 0.42); c.stroke = fromHSV(h, 0.12, 0.86)
        end
        for k, hx in pairs(sp.c or {}) do local col = H(hx); if col then c[k] = col end end
        -- readability guard
        if math.abs(lum(c.text) - lum(c.bg)) < 0.4 then c.text = lum(c.bg) > 0.5 and C3(20, 24, 34) or C3(240, 244, 252) end
        if math.abs(lum(c.sub) - lum(c.bg)) < 0.25 then c.sub = lum(c.bg) > 0.5 and C3(90, 98, 115) or C3(160, 168, 190) end
        local g1, g2, rot
        if type(sp.grad) == "table" and H(sp.grad[1]) and H(sp.grad[2]) then
            g1, g2, rot = H(sp.grad[1]), H(sp.grad[2]), tonumber(sp.grad[3]) or 45
        else
            g1 = c.bg; g2 = dark and fromHSV(h2, sa * 0.6, 0.15) or fromHSV(h2, 0.1, 0.92); rot = sp.rot or 45
        end
        local glassy = sp.glass and not sp.gflag
        return {bg = c.bg, panel = c.panel, card = c.card, input = c.input, off = c.off, text = c.text, sub = c.sub, stroke = c.stroke,
            accent = ac, accent2 = ac2, corner = sp.corner or 12,
            bgT = sp.bgT or (glassy and 0.25 or 0), cardT = sp.cardT or (glassy and 0.55 or 0), strokeT = sp.strokeT or (glassy and 0.55 or nil),
            grad = {g1, g2, rot}, code = sp.code or nil, glass = sp.gflag or nil,
            fontR = FONT_OK[sp.font] and sp.font or nil, trans = TRANS_OK[sp.trans] and sp.trans or nil, ease = EASE_OK[sp.ease] and sp.ease or nil, bw = sp.bw}
    end

    local function saveCustom()
        if not writefile then return end
        pcall(function() writefile(TM_FILE, HttpService:JSONEncode(customSpecs)) end)
    end
    local function registerTheme(sp, apply)
        local th = themeFromSpec(sp)
        local nm, n = sp.name, 1
        local function taken(x) for _, t in ipairs(THEMES) do if t.name == x then return true end end end
        while taken(nm) do n += 1; nm = sp.name:sub(1, 19) .. " " .. n end
        sp.name = nm; th.name = nm
        table.insert(THEMES, th)
        local def = {pulse = sp.pulse or 1.1, spin = sp.spin}
        for _, k in ipairs(sp.fx or {}) do if KINDS[k] and #def < 3 then table.insert(def, k) end end
        Config.ThemeFX[nm] = def
        if apply then setTheme(#THEMES) end
        return th
    end
    if isfile and readfile and isfile(TM_FILE) then
        pcall(function()
            for _, sp in ipairs(HttpService:JSONDecode(readfile(TM_FILE))) do
                if type(sp) == "table" and sp.name then table.insert(customSpecs, sp); registerTheme(sp, false) end
            end
        end)
    end

    local mk = New("Frame", {Parent = des, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 4})
    list(mk, 6)
    label(mk, "AI Design Builder - describe the look you want (" .. #KIND_LIST .. " effects, " .. #FONT_LIST .. " fonts)", 11, "text", true, {Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1})
    local descBox = textbox(mk, "", UDim2.new(1, 0, 0, 30), {PlaceholderText = "e.g. dark sunset with glowing embers, rounded  -  or  'synthwave but light'", TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2})

    local modeSel, motionSel = "Auto", "Normal"
    local function pillRow(order, title, opts, default, onPick)
        local r = New("Frame", {Parent = mk, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = order})
        list(r, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
        label(r, title, 11, "sub", false, {Size = UDim2.fromOffset(52, 26), LayoutOrder = 0, TextYAlignment = Enum.TextYAlignment.Center})
        local setters = {}
        for i, o in ipairs(opts) do
            local b, set = pill(r, o, function()
                for k, s in pairs(setters) do s(k == o) end
                onPick(o)
            end)
            b.LayoutOrder = i; b.Size = UDim2.fromOffset(74, 24)
            setters[o] = set
            set(o == default)
        end
    end
    pillRow(3, "Mode", {"Auto", "Dark", "Light"}, "Auto", function(o) modeSel = o end)
    pillRow(4, "Motion", {"Calm", "Normal", "Wild"}, "Normal", function(o) motionSel = o end)

    local tmStatus = label(mk, "", 10, "sub", false, {Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 7})
    local busy = false
    local function finish(sp, used)
        if modeSel == "Dark" and not sp.dark then sp.dark = true; dropPalette(sp) elseif modeSel == "Light" and sp.dark then sp.dark = false; dropPalette(sp) end
        if motionSel == "Calm" then
            sp.pulse = (sp.pulse or 1) * 0.6
            while #sp.fx > 1 do table.remove(sp.fx) end
        elseif motionSel == "Wild" then
            sp.pulse = math.min(3, (sp.pulse or 1) * 1.6); sp.spin = sp.spin or 10
        end
        registerTheme(sp, true)
        table.insert(customSpecs, sp); saveCustom()
        tmStatus.Text = "Made \"" .. sp.name .. "\" with " .. used .. " - fx: " .. table.concat(sp.fx, ", ") .. (sp.font and (" - font " .. sp.font) or "") .. " - saved"
        busy = false
    end
    local function generate()
        local desc = descBox.Text
        if #(desc:gsub("%s", "")) < 3 then toast("Describe the theme first", "bad", 1.6) return end
        if busy then return end
        busy = true; tmStatus.Text = "Designing your theme..."
        task.spawn(function()
            local sp, why
            local key = readKey()
            if key then sp, why = aiSpec(desc .. "\n[mode: " .. modeSel .. ", motion: " .. motionSel .. "]", key) end
            local used = "AI"
            if not sp then
                sp = keywordSpec(desc); used = "built-in generator"
                if key then tmStatus.Text = "AI unavailable (" .. tostring(why) .. ") - using built-in generator" end
            end
            finish(sp, used)
        end)
    end
    local btnRow = New("Frame", {Parent = mk, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 5})
    list(btnRow, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    button(btnRow, "Generate", UDim2.fromOffset(92, 28), generate, true, {LayoutOrder = 1})
    button(btnRow, "Surprise me", UDim2.fromOffset(92, 28), function()
        if busy then return end
        busy = true; finish(surpriseSpec(), "random mix")
    end, false, {LayoutOrder = 2})
    button(btnRow, "Remix current", UDim2.fromOffset(100, 28), function()
        if busy then return end
        busy = true; finish(remixSpec(T), "remix")
    end, false, {LayoutOrder = 3})
    button(btnRow, "Delete custom", UDim2.fromOffset(104, 28), function()
        if themeIndex <= BUILTIN then toast("Only custom themes can be deleted", "bad", 1.6) return end
        local nm = T.name
        table.remove(THEMES, themeIndex)
        Config.ThemeFX[nm] = nil
        for i = #customSpecs, 1, -1 do if customSpecs[i].name == nm then table.remove(customSpecs, i) end end
        saveCustom(); setTheme(XMAS)
    end, false, {LayoutOrder = 4})
    local exRow = New("Frame", {Parent = mk, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 6})
    local exLay = list(exRow, 5, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    exLay.Wraps = true
    for i, ex in ipairs({"deep ocean bubbles", "thunder storm", "sakura petals light", "retro arcade pixel", "music equalizer green", "synthwave but light", "haunted fog", "aurora glass"}) do
        local b = button(exRow, ex, UDim2.fromOffset(#ex * 6 + 18, 22), function() descBox.Text = ex end, false, {LayoutOrder = i})
        b.TextSize = 10
    end
    local keyBox = textbox(mk, "", UDim2.new(1, 0, 0, 26), {PlaceholderText = "Optional: paste your Anthropic API key + Enter (smarter AI mode)", TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 8})
    keyBox.TextSize = 10
    keyBox.FocusLost:Connect(function(enter)
        if not enter then return end
        local k = keyBox.Text:gsub("%s", "")
        keyBox.Text = ""
        if k == "" then
            if writefile then pcall(writefile, KEY_FILE, "") end
            toast("API key removed - using built-in generator", "good", 1.8)
        elseif writefile then
            pcall(writefile, KEY_FILE, k)
            toast("Key saved locally - AI mode on", "good", 1.8)
        else
            toast("File saving not supported by this executor", "bad", 2)
        end
    end)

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

        local fontSec = section("Brush", "Font", "every Roblox font")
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

    ------------------------------------------------ Interface
    local ui = section("Settings", "Interface")
    local scaleSl = sliderRow(ui, "UI Scale", 70, 130, 100, 1, function(v) return v .. "%" end, function(v)
        S.uiScale = v / 100
        tw(mainScale, {Scale = targetScale()}, 0.12)
    end)
    local opacSl = sliderRow(ui, "Window Opacity", 40, 100, 100, 2, function(v) return v .. "%" end, function(v)
        S.opac = v / 100
        requestApply()
    end)
    local roundSl = sliderRow(ui, "Corner Roundness", -8, 12, 0, 3, function(v) return (v > 0 and "+" or "") .. v end, function(v)
        S.round = v
        requestApply()
    end)
    local tgAnim = toggle(row(ui, "UI Tween Animations", 4, "Smooth opening, sliders and toggles"), true, function(v) S.anim = v end)
    local tgToast = toggle(row(ui, "Toast Notifications", 5, "Status popups on screen"), true, function(v) S.toasts = v end)
    local tgSnow = toggle(row(ui, "Theme Effects", 11, "Animated ambience and border glow for every theme"), true, function(v) S.snow = v; applyAll() end)

    local function setToastPos(p)
        S.toastPos = p
        local lay = toastHolder:FindFirstChildOfClass("UIListLayout")
        if p == "Bottom" then
            toastHolder.AnchorPoint = Vector2.new(0.5, 1)
            toastHolder.Position = UDim2.new(0.5, 0, 1, -44)
            if lay then lay.VerticalAlignment = Enum.VerticalAlignment.Bottom end
        else
            toastHolder.AnchorPoint = Vector2.new(0.5, 0)
            toastHolder.Position = UDim2.new(0.5, 0, 0, 10)
            if lay then lay.VerticalAlignment = Enum.VerticalAlignment.Top end
        end
    end
    local tpBtn
    tpBtn = button(row(ui, "Notification Position", 6), "Top", UDim2.fromOffset(80, 26), function()
        setToastPos(S.toastPos == "Top" and "Bottom" or "Top")
        tpBtn.Text = S.toastPos
        toast("Notifications appear here", "good", 1.4)
    end)

    local qBtn = button(row(ui, "Acrylic / Transparency Quality", 7), "High", UDim2.fromOffset(80, 26), function()
        local order = {High = "Medium", Medium = "Low", Low = "High"}
        S.quality = order[S.quality]
        S.mult = ({High = 1, Medium = 0.5, Low = 0})[S.quality]
        applyAll()
    end)
    style(qBtn, function() qBtn.Text = S.quality end)

    local szRow = row(ui, "Window Size", 8, "Same as the resize button")
    local szSet = {}
    for _, n in ipairs(SIZE_ORDER) do
        local b, setA = pill(szRow, n, function()
            sizeName = n
            for k, f in pairs(szSet) do f(k == n) end
            tw(mainScale, {Scale = targetScale()}, 0.3)
        end)
        b.Size = UDim2.fromOffset(56, 24)
        szSet[n] = setA
    end
    UI.sizeSync = function() for k, f in pairs(szSet) do f(k == sizeName) end end
    UI.sizeSync()

    toggle(row(ui, "Floating Button", 9, "The round SILO button on your screen"), true, function(v) float.Visible = v end)
    sliderRow(ui, "Floating Button Size", 36, 72, 45, 10, function(v) return v .. " px" end, function(v)
        float.Size = UDim2.fromOffset(v, v)
        local il = float:FindFirstChildOfClass("ImageLabel")
        if il then il.Size = UDim2.fromOffset(math.floor(v * 0.65), math.floor(v * 0.65)) end
    end)

    ------------------------------------------------ Language
    do
        local lg = section("Globe", "Language", #LANGS .. " languages")
        local lgCur = label(lg, "", 11, "sub", true, {LayoutOrder = 1})
        lgCur:SetAttribute("NoI18N", true)
        local lgSearch = textbox(lg, "", UDim2.new(1, 0, 0, 28), {PlaceholderText = "Search languages...", TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2})
        New("UIPadding", {Parent = lgSearch, PaddingLeft = UDim.new(0, 10)})
        local lgList = New("ScrollingFrame", {Parent = lg, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 190),
            ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, LayoutOrder = 3, ScrollingDirection = Enum.ScrollingDirection.Y})
        lgList:SetAttribute("NoI18N", true)
        list(lgList, 3)
        local lgSet, lgBtns = {}, {}
        for i, L in ipairs(LANGS) do
            local txt = (L[2] == L[3]) and L[2] or (L[2] .. "  -  " .. L[3])
            local b, setA = pill(lgList, txt, function() I18N.set(L[1]) end)
            b.Size = UDim2.new(1, -8, 0, 28); b.TextXAlignment = Enum.TextXAlignment.Left; b.LayoutOrder = i
            New("UIPadding", {Parent = b, PaddingLeft = UDim.new(0, 10)})
            lgSet[L[1]] = setA; lgBtns[i] = b
        end
        lgSearch:GetPropertyChangedSignal("Text"):Connect(function()
            local q = lgSearch.Text:lower()
            for i, L in ipairs(LANGS) do
                local hit = q == "" or L[2]:lower():find(q, 1, true) or L[3]:lower():find(q, 1, true) or L[1]:lower() == q
                lgBtns[i].Visible = hit and true or false
            end
        end)
        I18N.updateUI = function()
            local L = LANG_BY[I18N.code]
            lgCur.Text = "Current:  " .. L[2] .. ((L[2] ~= L[3]) and ("  (" .. L[3] .. ")") or "")
            for c, st in pairs(lgSet) do st(c == I18N.code) end
        end
        I18N.updateUI()
        local lgr = New("Frame", {Parent = lg, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 4})
        list(lgr, 8, Enum.FillDirection.Horizontal)
        textIconButton(lgr, "Respawn", "English", UDim2.fromOffset(100, 28), function() I18N.set("en") end, false)
        textIconButton(lgr, "Trash", "Clear cache", UDim2.fromOffset(120, 28), function() I18N.clearCache() end, false)
        label(lg, "Auto-translated online (needs HTTP access) and cached on your device after the first use.", 10, "sub", false,
            {LayoutOrder = 5, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, Size = UDim2.new(1, 0, 0, 28), TextYAlignment = Enum.TextYAlignment.Top})
    end

    ------------------------------------------------ Performance
    local perf = section("Rocket", "Performance")
    local tgLow = toggle(row(perf, "Low-Graphics UI Mode", 1, "No shadows or gradients"), false, function(v) S.low = v; applyAll() end)

    fpsLabel = New("TextLabel", {Parent = gui, BackgroundTransparency = 0.25, BackgroundColor3 = Color3.new(0, 0, 0), AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -10), Size = UDim2.fromOffset(130, 24), Text = "", TextSize = 12, Font = Enum.Font.GothamBold, TextColor3 = WHITE, Visible = false, BorderSizePixel = 0, ZIndex = 30})
    New("UICorner", {Parent = fpsLabel, CornerRadius = UDim.new(0, 8)})
    toggle(row(perf, "Live FPS / Ping Overlay", 2, "Small counter in the bottom-left"), false, function(v)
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
        local r = row(perf, "FPS Cap", 3, "0 = unlimited")
        stepper(r, 60, 0, 360, 15, function(v) pcall(setfpscap, v) end)
    else
        label(perf, "FPS cap is not supported by this executor", 10, "sub", false, {LayoutOrder = 3})
    end

    ------------------------------------------------ Keybinds
    local kb = section("Keyboard", "Keybinds", "click a button, then press a key")
    local function keyRow(text, sub, order, getKey, setKey)
        local btn
        btn = button(row(kb, text, order, sub), getKey().Name, UDim2.fromOffset(120, 26), function()
            btn.Text = "Press a key..."
            S.binding = function(kc)
                if kc == Enum.KeyCode.Escape or kc == Enum.KeyCode.Unknown then btn.Text = getKey().Name return end
                setKey(kc)
                btn.Text = kc.Name
                toast(text .. ": " .. kc.Name, "good", 1.5)
            end
        end)
        return btn
    end
    local keyBtn = keyRow("Toggle window key", "Mobile: tap the floating SILO button", 1, function() return S.toggleKey end, function(k) S.toggleKey = k end)
    local panicBtn = keyRow("Panic key", "Turns every feature off and hides the window", 2, function() return S.panicKey end, function(k) S.panicKey = k end)
    local dashBtn = keyRow("Dash key", "Used by the Dash feature when it is switched on", 3, function() return S.dashKey end, function(k) S.dashKey = k end)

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
        P(function() if d.toastPos then setToastPos(d.toastPos); tpBtn.Text = S.toastPos end end)
        P(function() if d.key and Enum.KeyCode[d.key] then S.toggleKey = Enum.KeyCode[d.key]; keyBtn.Text = d.key end end)
        P(function() if d.panic and Enum.KeyCode[d.panic] then S.panicKey = Enum.KeyCode[d.panic]; panicBtn.Text = d.panic end end)
        P(function() if d.dash and Enum.KeyCode[d.dash] then S.dashKey = Enum.KeyCode[d.dash]; dashBtn.Text = d.dash end end)
        P(function() if d.lang and LANG_BY[d.lang] then I18N.set(d.lang, true) end end)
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
    textIconButton(cr, "Save", "Save", UDim2.fromOffset(90, 28), saveConfig, true)
    textIconButton(cr, "Folder", "Load", UDim2.fromOffset(90, 28), function() loadConfigFn(false) end, false)
    textIconButton(cr, "Respawn", "Reset", UDim2.fromOffset(90, 28), function()
        applyCfg({theme = XMAS, snow = true, anim = true, toasts = true, low = false, quality = "High", opac = 1, round = 0, scale = 1, toastPos = "Top",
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

applyAll()
if loadConfigFn then pcall(loadConfigFn, true) end
showPage("Hub")

------------------------------------------------------------------------
-- OPEN (no loading screen)
------------------------------------------------------------------------
pcall(function()
    setOpen(true)
    toast("SILO v2 loaded  -  " .. S.toggleKey.Name .. " or the logo toggles the window", "good", 3.5)
end)
