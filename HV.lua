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
-- dock categories for Huss Valley: each game tab goes into the category that matches what it is for
D.CATS = {
    {name = "Gameplay", icon = "Game", pages = {"Runner", "Catcher"}},
    {name = "Rewards", icon = "Trophy", pages = {"Rewards", "Journey", "Wheel"}},
    {name = "Utility", icon = "Tools", pages = {"Map Vote", "Utilities", "Misc"}},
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
