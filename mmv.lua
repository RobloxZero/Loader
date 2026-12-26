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
    TabSide = "Right", -- where the tab list (MMV tabs, Fling, Animations, Settings) sits: "Right" or "Left"
}
local LOGO = "rbxassetid://" .. Config.LogoId
-- Games supported by SILO (shown in Home -> "SILO games supported").
-- Source = the game script (embedded). Logo and name are shown on the Games page.
Config.Games = {
    {Key = "MMV", Name = "MMV", Blurb = "Murder Mystery 2",
     HideCategories = {"Safety", "World", "Players", "Cosmetics", "Visuals", "Misc", "Trade", "Tracker", "Weather"}, Source = [==[
do
	if not game:IsLoaded() then game.Loaded:Wait() end
	local plrs = game:GetService("Players")
	while not plrs.LocalPlayer do task.wait() end
	local t0 = os.clock()
	while not workspace.CurrentCamera and os.clock() - t0 < 10 do task.wait() end
end

local __ok, __err = xpcall(function()

--// Services
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")
local Lighting         = game:GetService("Lighting")
local StarterGui       = game:GetService("StarterGui")
local TextChatService  = game:GetService("TextChatService")

local LP   = Players.LocalPlayer

--// Single-instance guard
local ENV = (getgenv and getgenv()) or _G
local FN = {} -- helper functions used only once live here (keeps the chunk under the 200-local limit)
if ENV.ForgeMM2 and ENV.ForgeMM2.Unload then
	pcall(ENV.ForgeMM2.Unload)
end

--// Theme ---------------------------------------------------------------
local THEME = {
	Bg      = Color3.fromRGB(8, 8, 10),
	Panel   = Color3.fromRGB(22, 22, 25),
	Off     = Color3.fromRGB(48, 48, 53),
	Accent  = Color3.fromRGB(245, 245, 245),
	Accent2 = Color3.fromRGB(110, 110, 118),
	Text    = Color3.fromRGB(240, 240, 244),
	Sub     = Color3.fromRGB(140, 140, 148),
	White   = Color3.fromRGB(255, 255, 255),
}

local PRESETS = {
	["Monochrome"]   = { Color3.fromRGB(245, 245, 245), Color3.fromRGB(110, 110, 118) },
	["Cyber Cyan"]   = { Color3.fromRGB(0, 229, 255),  Color3.fromRGB(150, 90, 255) },
	["Neon Orange"]  = { Color3.fromRGB(255, 128, 0),  Color3.fromRGB(255, 45, 110) },
	["Matrix Green"] = { Color3.fromRGB(0, 255, 95),   Color3.fromRGB(0, 130, 60) },
	["Deep Purple"]  = { Color3.fromRGB(165, 95, 255), Color3.fromRGB(80, 40, 210) },
	["Blood Red"]    = { Color3.fromRGB(255, 40, 55),  Color3.fromRGB(130, 0, 20) },
}
local CurrentTheme = "Monochrome"

local ROLE_COLORS = {
	Murderer = Color3.fromRGB(255, 50, 50),
	Sheriff  = Color3.fromRGB(50, 150, 255),
	Innocent = Color3.fromRGB(50, 255, 100),
}

--// Config ----------------------------------------------------------------
local Config = {
	ESP    = { Murderer = false, Sheriff = false, Innocent = false, Gun = false, Tracers = false, Toast = true, Chat = false },
	Aim    = { Enabled = false, Speed = 12, Prediction = false, PredictionTime = 0.1, TouchHold = true },
	Silent = { Enabled = false, FOV = 120, ShowFOV = true },
	Auto   = { Enabled = false, Radius = 60, WallCheck = true },
	Hitbox = { Enabled = false, Size = 8, Target = "Murderer" },
	Reach  = { Enabled = false, Size = 10, Tool = "Knife" },
	Move   = {
		WalkEnabled = false, WalkSpeed = 32, JumpEnabled = false, JumpPower = 80,
		InfJump = false, Noclip = false, AutoGun = false, ReturnAfter = true,
	},
	Kill   = { Enabled = false, Delay = 0.3, Return = true },
	World  = { Fullbright = false, NoFog = false, FPS = false },
	AntiAim = { Enabled = false }, -- rotates your character so aim-predicting players/bots are thrown off
	Cosmetic = { Trail = false, KillFX = false, KillSoundId = "" },
	Spectate = { Enabled = false, Target = "Murderer" },
	Watch   = { Enabled = false, AutoHop = false },
	System  = { AntiAFK = false },
	UI      = { HopButton = true },
	Visual  = {
		Enabled = false, Preset = "Off", Bloom = 1.2, Contrast = 0.2, Saturation = 0.1, Blur = 0,
		Scanlines = false, Aberration = false, Vignette = false,
		Shadows = "Default", Sky = "Off", SkyId = "",
	},
	Trade   = { Mine = "", Theirs = "", Values = "", Margin = 10 },
	Tracker = { HUD = true, Weight = 0.5 },
	Weather = {
		Type = "Off", Intensity = 1, Wind = 0, Audio = true, Volume = 0.5,
		IdRain = "", IdSnow = "", IdBlossoms = "", IdEmbers = "", IdLofi = "",
	},
	Dodge   = { Enabled = false, Range = 16, Distance = 9, Cooldown = 0.7, Jump = true, Thrown = true },
	Extras  = {
		XRay = false, XRayAlpha = 0.7,
		DeathCam = false,
		Profiler = false,
		Lead = false, LeadTime = 0.15,
		KnifePath = false, Chime = true,
		AutoDodge = false, DodgeMode = "Smart", DodgeWindow = 0.4,
		DodgeBullets = false, EvadeAim = false, AimAngle = 8,
		AutoThrow = false, ThrowRange = 60, ThrowCooldown = 1.5, KnifeSpeed = 100,
		ThrowStable = true, PingComp = 1.0,
		RoundTimer = false, GameClock = false, TimerServer = true, TimerWarn = 30, TimerAlert = true,
		CreatorTools = true,
	},
}

local MenuKey = Enum.KeyCode.RightShift

local AIM_KEY = Enum.KeyCode.Q
local PanicKey = Enum.KeyCode.End

--// Helpers -----------------------------------------------------------------
local Connections = {}
local function track(conn)
	Connections[#Connections + 1] = conn
	return conn
end

-- Dot-path get/set on the Config table, used by the save/load config system below
local function getPath(tbl, path)
	local cur = tbl
	for key in path:gmatch("[^.]+") do
		if type(cur) ~= "table" then return nil end
		cur = cur[key]
	end
	return cur
end
function FN.setPath(tbl, path, value)
	local keys = {}
	for key in path:gmatch("[^.]+") do keys[#keys + 1] = key end
	local cur = tbl
	for i = 1, #keys - 1 do
		if type(cur[keys[i]]) ~= "table" then return end
		cur = cur[keys[i]]
	end
	cur[keys[#keys]] = value
end
-- UI controls register themselves here (path -> setter) so Load Config can refresh the menu
local ControlRegistry = {}

local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	if parent then inst.Parent = parent end
	return inst
end

local function tween(obj, time, props, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function corner(parent, radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function stroke(parent, color, transparency, thickness)
	return new("UIStroke", {
		Color = color, Transparency = transparency, Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

-- Theme registry: any element that uses the accent registers a refresher here
local ThemeHooks = {}
local function onTheme(fn)
	ThemeHooks[#ThemeHooks + 1] = fn
	fn()
end
local function themed(inst, prop, key)
	onTheme(function() inst[prop] = THEME[key] end)
end
function FN.applyTheme(name)
	local p = PRESETS[name]
	if not p then return end
	CurrentTheme = name
	THEME.Accent, THEME.Accent2 = p[1], p[2]
	for _, fn in ipairs(ThemeHooks) do pcall(fn) end
end

function FN.resolveGuiParent()
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and typeof(h) == "Instance" then return h end

	local probe = Instance.new("Folder")
	local canUseCoreGui = pcall(function() probe.Parent = CoreGui end)
	probe:Destroy()
	if canUseCoreGui then return CoreGui end

	return LP:WaitForChild("PlayerGui")
end

--// Root GUI + overlays ------------------------------------------------------
local Gui = new("ScreenGui", {
	Name = "ForgeMM2", ResetOnSpawn = false, IgnoreGuiInset = true,
	DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
Gui.Parent = FN.resolveGuiParent()

--// Logo loading: tries each URL and swaps every logo in place once one loads ----
local logoImage, LogoReady -- the only two names this module needs to expose
do
	local LOGO_ID = 134885781177002
	-- Tried in order: direct asset first, then the thumbnail URL (works even when the ID is a Decal)
	local LOGO_CANDIDATES = {
		"rbxassetid://" .. LOGO_ID,
		("rbxthumb://type=Asset&id=%d&w=420&h=420"):format(LOGO_ID),
	}
	local ContentProvider = game:GetService("ContentProvider")
	local LogoImages = {}
	local CurrentLogo, LogoFailed = LOGO_CANDIDATES[1], false
	LogoReady = false

	local function applyLogo(img)
		img.Image = CurrentLogo
	end

	function logoImage(class, props, parent)
		props.Image = CurrentLogo
		local img = new(class, props, parent)
		LogoImages[#LogoImages + 1] = img
		return img
	end

	task.spawn(function()
		local found
		for _, url in ipairs(LOGO_CANDIDATES) do
			local probe = Instance.new("ImageLabel")
			probe.Image = url
			pcall(function() ContentProvider:PreloadAsync({ probe }) end)
			local loaded = probe.IsLoaded
			probe:Destroy()
			if loaded then
				found = url
				break
			end
		end
		LogoFailed = (found == nil)
		CurrentLogo = found or LOGO_CANDIDATES[2]
		LogoReady = true
		for _, img in ipairs(LogoImages) do
			if img.Parent then applyLogo(img) end
		end
	end)
	task.delay(6, function() LogoReady = true end)
end

local ESPFolder    = new("Folder", { Name = "ESP" }, Gui)
local TracerFolder = new("Frame", { Name = "Tracers", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1 }, Gui)

-- Silent-aim FOV circle (screen centre)
local Fov = new("Frame", {
	Name = "FOV", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(240, 240), BackgroundTransparency = 1, Visible = false, ZIndex = 2,
}, Gui)
corner(Fov, 9999)
local FovStroke = stroke(Fov, THEME.Accent, 0.1, 2)

-- Toast notifications
local ToastHolder = new("Frame", {
	Name = "Toasts", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 18),
	Size = UDim2.fromOffset(300, 200), BackgroundTransparency = 1, ZIndex = 200,
}, Gui)
new("UIListLayout", {
	Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, ToastHolder)

local function notify(text, color)
	color = color or THEME.Accent
	local t = new("CanvasGroup", {
		Size = UDim2.fromOffset(280, 34), BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.1,
		GroupTransparency = 1, ZIndex = 200, BorderSizePixel = 0,
	}, ToastHolder)
	corner(t, 10)
	stroke(t, color, 0.3, 1.5)
	new("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0 }, t)
	new("TextLabel", {
		Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Text, BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -20, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
	}, t)
	tween(t, 0.25, { GroupTransparency = 0 })
	task.delay(4, function()
		pcall(function()
			tween(t, 0.3, { GroupTransparency = 1 })
			task.wait(0.3)
			t:Destroy()
		end)
	end)
end

local function chatSay(text, color)
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local ch = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
			if ch then ch:DisplaySystemMessage(text) end
		else
			StarterGui:SetCore("ChatMakeSystemMessage", { Text = text, Color = color or THEME.White, Font = Enum.Font.GothamBold })
		end
	end)
end

--// Dragging (mouse + touch) ---------------------------------------------------
local function makeDraggable(handle, target)
	local state = { Moved = false }
	local dragging, dragStart, startPos = false, nil, nil

	track(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, state.Moved = true, false
			dragStart, startPos = input.Position, target.Position
			local c
			c = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					c:Disconnect()
				end
			end)
		end
	end))

	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			if d.Magnitude > 8 then state.Moved = true end
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))

	return state
end

------------------------------------------------------------------------
-- CORE LOGIC
------------------------------------------------------------------------

--// Roles ------------------------------------------------------------------
local RoleCache, RoleNames = {}, {}
local Murderer = nil -- murderer other than the local player

function FN.refreshRoles()
	local m, mAny, s = nil, nil, nil
	for _, plr in ipairs(Players:GetPlayers()) do
		local role = "Innocent"
		local char = plr.Character
		local backpack = plr:FindFirstChildOfClass("Backpack")
		if (char and char:FindFirstChild("Knife")) or (backpack and backpack:FindFirstChild("Knife")) then
			role = "Murderer"
		elseif (char and char:FindFirstChild("Gun")) or (backpack and backpack:FindFirstChild("Gun")) then
			role = "Sheriff"
		end
		RoleCache[plr] = role
		if role == "Murderer" then
			mAny = plr
			if plr ~= LP then m = plr end
		elseif role == "Sheriff" then
			s = plr
		end
	end
	Murderer = m
	RoleNames.Murderer, RoleNames.Sheriff = mAny, s
end

local function holdingGun()
	local char = LP.Character
	return char ~= nil and char:FindFirstChild("Gun") ~= nil
end

local function aliveRoot(plr)
	local char = plr and plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hum and hrp and hum.Health > 0 then return hrp end
	return nil
end

--// ESP: whole-body highlight for the Murderer (red) and Sheriff (blue) -------------
local ESPStore = {}

local function removeESP(plr)
	local e = ESPStore[plr]
	if not e then return end
	pcall(function() e.Highlight:Destroy() end)
	pcall(function() e.Tag:Destroy() end)
	pcall(function() e.Tracer:Destroy() end)
	ESPStore[plr] = nil
end

function FN.createESP(plr, char, hrp)
	local hl = new("Highlight", {
		Name = plr.Name .. "_Highlight", Adornee = char, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		FillTransparency = 0.35, OutlineTransparency = 0, FillColor = THEME.White, OutlineColor = THEME.White,
	}, ESPFolder)

	local tracer = new("Frame", {
		Name = plr.Name .. "_Tracer", AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0,
		BackgroundTransparency = 0.15, Visible = false, Size = UDim2.fromOffset(0, 2),
	}, TracerFolder)
	local tracerGlow = stroke(tracer, THEME.White, 0.75, 3)

	local tag = new("BillboardGui", {
		Name = plr.Name .. "_Tag", Adornee = char:FindFirstChild("Head") or hrp, AlwaysOnTop = true,
		Size = UDim2.fromOffset(180, 24), StudsOffset = Vector3.new(0, 2.2, 0), LightInfluence = 0,
	}, ESPFolder)
	local nameLabel = new("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14,
		TextColor3 = THEME.White, TextStrokeTransparency = 0.35, Text = plr.DisplayName,
	}, tag)

	local e = { Highlight = hl, Tag = tag, NameLabel = nameLabel, Tracer = tracer, TracerGlow = tracerGlow, Root = hrp }
	ESPStore[plr] = e
	return e
end

function FN.roleWanted(role)
	-- Innocent ESP only applies once roles are known for the round, so it doesn't light up the lobby
	return (role == "Murderer" and Config.ESP.Murderer) or (role == "Sheriff" and Config.ESP.Sheriff)
		or (role == "Innocent" and Config.ESP.Innocent and RoleNames.Murderer ~= nil)
end

function FN.updateESP()
	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local role = RoleCache[plr] or "Innocent"
			local hrp = aliveRoot(plr)

			if not hrp or not FN.roleWanted(role) then
				removeESP(plr)
			else
				local char = plr.Character
				local e = ESPStore[plr]
				if e and (e.Highlight.Adornee ~= char or e.Root ~= hrp) then
					removeESP(plr) -- respawned: rebuild on the new character
					e = nil
				end
				e = e or FN.createESP(plr, char, hrp)

				local color = ROLE_COLORS[role]
				e.Highlight.FillColor = color
				e.Highlight.OutlineColor = color
				e.NameLabel.TextColor3 = color
				if myRoot then
					e.NameLabel.Text = string.format("%s [%dm]", plr.DisplayName, (hrp.Position - myRoot.Position).Magnitude)
				else
					e.NameLabel.Text = plr.DisplayName
				end
			end
		end
	end
end

-- Runs every frame so tracer lines stay glued to players
function FN.updateTracers()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local origin = Vector2.new(vp.X / 2, vp.Y)

	for plr, e in pairs(ESPStore) do
		local t = e.Tracer
		local hrp = e.Root
		if not (Config.ESP.Tracers and hrp and hrp.Parent) then
			t.Visible = false
		else
			local v, onScreen = cam:WorldToViewportPoint(hrp.Position)
			if onScreen then
				local d = Vector2.new(v.X, v.Y) - origin
				local color = ROLE_COLORS[RoleCache[plr] or "Innocent"]
				t.Visible = true
				t.Size = UDim2.fromOffset(d.Magnitude, 2)
				t.Position = UDim2.fromOffset(origin.X + d.X / 2, origin.Y + d.Y / 2)
				t.Rotation = math.deg(math.atan2(d.Y, d.X))
				t.BackgroundColor3 = color
				e.TracerGlow.Color = color
			else
				t.Visible = false
			end
		end
	end
end

--// ESP: dropped gun (yellow) -------------------------------------------------------------
local GUN_COLOR = Color3.fromRGB(255, 215, 0)
local GunESP = nil

-- The dropped gun may sit directly in workspace or inside the map, so search recursively,
-- cache the result and also catch it the instant it is added.
local gunDropCache, lastGunScan = nil, 0
local function isGunDropName(n)
	n = string.lower(n)
	return n == "gundrop" or n == "droppedgun" or n == "gun_drop"
end

local function findGunDrop()
	if gunDropCache and gunDropCache.Parent then return gunDropCache end
	gunDropCache = nil
	if os.clock() - lastGunScan < 0.3 then return nil end
	lastGunScan = os.clock()

	local found = workspace:FindFirstChild("GunDrop", true)
	if not found then
		for _, c in ipairs(workspace:GetChildren()) do
			if isGunDropName(c.Name) then
				found = c
				break
			end
		end
	end
	gunDropCache = found
	return found
end

track(workspace.DescendantAdded:Connect(function(inst)
	if isGunDropName(inst.Name) then gunDropCache = inst end
end))

local function removeGunESP()
	if not GunESP then return end
	pcall(function() GunESP.Highlight:Destroy() end)
	pcall(function() GunESP.Box:Destroy() end)
	pcall(function() GunESP.Tag:Destroy() end)
	GunESP = nil
end

function FN.updateGunESP()
	if not Config.ESP.Gun then
		removeGunESP()
		return
	end

	local drop = findGunDrop()
	local part = drop and (drop:IsA("BasePart") and drop or drop:FindFirstChildWhichIsA("BasePart", true))
	if not drop or not part then
		removeGunESP()
		return
	end

	if GunESP and GunESP.Part ~= part then removeGunESP() end

	if not GunESP then
		local hl = new("Highlight", {
			Name = "GunDrop_Highlight", Adornee = (drop:IsA("Model") or drop:IsA("BasePart")) and drop or part, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			FillColor = GUN_COLOR, OutlineColor = GUN_COLOR, FillTransparency = 0.25, OutlineTransparency = 0,
		}, ESPFolder)
		local tag = new("BillboardGui", {
			Name = "GunDrop_Tag", Adornee = part, AlwaysOnTop = true, Size = UDim2.fromOffset(140, 22),
			StudsOffset = Vector3.new(0, 2, 0), LightInfluence = 0,
		}, ESPFolder)
		local label = new("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14,
			TextColor3 = GUN_COLOR, TextStrokeTransparency = 0.35, Text = "GUN",
		}, tag)
		-- Solid box as a second layer so the gun is visible even if the Highlight can't draw on it
		local box = new("BoxHandleAdornment", {
			Name = "GunDrop_Box", Adornee = part, AlwaysOnTop = true, ZIndex = 3, Color3 = GUN_COLOR,
			Transparency = 0.4, Size = part.Size + Vector3.new(0.6, 0.6, 0.6),
		}, ESPFolder)
		GunESP = { Highlight = hl, Box = box, Tag = tag, Label = label, Part = part }
	end

	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if myRoot then
		GunESP.Label.Text = string.format("GUN [%dm]", (part.Position - myRoot.Position).Magnitude)
	end
end

--// Hitbox multiplier ----------------------------------------------------------------
local HB = {}

local function restoreHitbox(plr)
	local d = HB[plr]
	if d and d.Part and d.Part.Parent then
		pcall(function()
			d.Part.Size = d.Size
			d.Part.Transparency = d.Transparency
			d.Part.CanCollide = d.CanCollide
			d.Part.Massless = d.Massless
		end)
	end
	HB[plr] = nil
end

function FN.updateHitboxes()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local want = Config.Hitbox.Enabled and hrp
				and (Config.Hitbox.Target == "All Players" or RoleCache[plr] == "Murderer")

			if want then
				local d = HB[plr]
				if not d or d.Part ~= hrp then
					restoreHitbox(plr)
					HB[plr] = {
						Part = hrp, Size = hrp.Size, Transparency = hrp.Transparency,
						CanCollide = hrp.CanCollide, Massless = hrp.Massless,
					}
				end
				local s = Config.Hitbox.Size
				hrp.Size = Vector3.new(s, s, s)
				hrp.Transparency = 0.8
				hrp.CanCollide = false
				hrp.Massless = true
			else
				restoreHitbox(plr)
			end
		end
	end
end

--// Reach modifier (Knife / Gun handle) -------------------------------------------------
local ReachStore = {}

function FN.restoreReach(handle)
	local d = ReachStore[handle]
	ReachStore[handle] = nil
	if d then
		pcall(function()
			handle.Size = d.Size
			handle.CanCollide = d.CanCollide
			handle.Massless = d.Massless
		end)
	end
end

local function reachWants(name)
	local t = Config.Reach.Tool
	return t == name or (t == "Both" and (name == "Knife" or name == "Gun"))
end

local function updateReach()
	local char = LP.Character

	for handle in pairs(ReachStore) do
		local tool = handle.Parent
		if not (Config.Reach.Enabled and tool and tool.Parent == char and reachWants(tool.Name)) then
			FN.restoreReach(handle)
		end
	end

	if Config.Reach.Enabled and char then
		for _, tool in ipairs(char:GetChildren()) do
			if tool:IsA("Tool") and reachWants(tool.Name) then
				local h = tool:FindFirstChild("Handle")
				if h and h:IsA("BasePart") then
					if not ReachStore[h] then
						ReachStore[h] = { Size = h.Size, CanCollide = h.CanCollide, Massless = h.Massless }
					end
					local s = Config.Reach.Size
					h.Size = Vector3.new(s, s, s)
					h.CanCollide = false
					h.Massless = true
				end
			end
		end
	end
end

--// Smooth aimlock (camera) ---------------------------------------------------------------
local AimInputs = { Mouse = false, Key = false, Button = false }
local ActiveTouches = 0

function FN.isAimHeld()
	return AimInputs.Mouse or AimInputs.Key or AimInputs.Button or ActiveTouches > 0
end

RunService:BindToRenderStep("ForgeAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not Config.Aim.Enabled or not FN.isAimHeld() or not holdingGun() or not Murderer then return end

	local hrp = aliveRoot(Murderer)
	local cam = workspace.CurrentCamera
	if not hrp or not cam then return end

	local targetPos = hrp.Position
	if Config.Aim.Prediction then
		targetPos += hrp.AssemblyLinearVelocity * Config.Aim.PredictionTime
	end

	local goal = CFrame.lookAt(cam.CFrame.Position, targetPos)
	local alpha = 1 - math.exp(-Config.Aim.Speed * dt)
	cam.CFrame = cam.CFrame:Lerp(goal, alpha)
end)

--// Gun firing helper: calls the gun's remote directly (falls back to Tool:Activate) ---------
local function shootGun(targetPos)
	local char = LP.Character
	local gun = char and char:FindFirstChild("Gun")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not gun or not root then return false end

	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or root
	local origin = hand.Position

	-- Current MM2 gun: Gun.Shoot:FireServer(originCFrame, targetCFrame)
	local shoot = gun:FindFirstChild("Shoot", true)
	if shoot and shoot:IsA("RemoteEvent") then
		return (pcall(function() shoot:FireServer(CFrame.new(origin), CFrame.new(targetPos)) end))
	end

	-- Older MM2 gun: Gun.KnifeLocal.CreateBeam.RemoteFunction:InvokeServer(1, pos, "AH2")
	local rf = gun:FindFirstChild("RemoteFunction", true)
	if rf and rf:IsA("RemoteFunction") then
		task.spawn(function() pcall(function() rf:InvokeServer(1, targetPos, "AH2") end) end)
		return true
	end

	pcall(function() gun:Activate() end)
	return true
end

--// Silent aim: redirect the gun's shot to the Murderer while they are inside the FOV circle -----
-- Two hooks (either one is enough):
--   * __namecall : rewrites the target argument of the gun's Shoot / RemoteFunction call
--   * __index    : spoofs Mouse.Hit / Mouse.Target / Mouse.UnitRay for guns that read the mouse
-- Without any hook support, a tap/click fallback fires the gun remote at the target itself.
local HookAlive, HookOK = true, false
local IndexHookOK, RemoteHookOK = false, false
local SilentPos, SilentPart = nil, nil

do
	local mouse = LP:GetMouse()

	IndexHookOK = pcall(function()
		assert(hookmetamethod and newcclosure, "hookmetamethod unavailable")
		local old
		old = hookmetamethod(game, "__index", newcclosure(function(self, key)
			if HookAlive and SilentPos and self == mouse and not (checkcaller and checkcaller()) then
				if key == "Hit" then
					return CFrame.new(SilentPos)
				elseif key == "Target" then
					return SilentPart
				elseif key == "UnitRay" then
					local o = workspace.CurrentCamera.CFrame.Position
					return Ray.new(o, (SilentPos - o).Unit)
				end
			end
			return old(self, key)
		end))
	end)

	RemoteHookOK = pcall(function()
		assert(hookmetamethod and newcclosure and getnamecallmethod, "namecall hook unavailable")
		local old
		old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			if HookAlive and SilentPos and not (checkcaller and checkcaller()) and typeof(self) == "Instance" then
				local method = getnamecallmethod() -- read first, before touching the instance
				if method == "FireServer" and self.Name == "Shoot" then
					local args = table.pack(...)
					if typeof(args[2]) == "CFrame" then
						args[2] = CFrame.new(SilentPos)
						return old(self, table.unpack(args, 1, args.n))
					end
				elseif method == "InvokeServer" and self.Name == "RemoteFunction" then
					local args = table.pack(...)
					if typeof(args[2]) == "Vector3" then
						args[2] = SilentPos
						return old(self, table.unpack(args, 1, args.n))
					end
				end
			end
			return old(self, ...)
		end))
	end)

	HookOK = IndexHookOK or RemoteHookOK
end

function FN.updateSilent()
	SilentPos, SilentPart = nil, nil
	local show = Config.Silent.Enabled and Config.Silent.ShowFOV
	Fov.Visible = show
	if show then
		local d = Config.Silent.FOV * 2
		Fov.Size = UDim2.fromOffset(d, d)
	end

	local cam = workspace.CurrentCamera
	if Config.Silent.Enabled and cam and Murderer and holdingGun() then
		local hrp = aliveRoot(Murderer)
		if hrp then
			local v, onScreen = cam:WorldToViewportPoint(hrp.Position)
			if onScreen then
				local center = cam.ViewportSize / 2
				if (Vector2.new(v.X, v.Y) - center).Magnitude <= Config.Silent.FOV then
					local pos = hrp.Position
					if Config.Aim.Prediction then
						pos += hrp.AssemblyLinearVelocity * Config.Aim.PredictionTime
					end
					SilentPos, SilentPart = pos, hrp
				end
			end
		end
	end
	FovStroke.Color = SilentPos and THEME.White or THEME.Accent
end

-- Fallback when the executor has no hook support: fire the gun ourselves on tap / click
local lastClickShot = 0
track(UserInputService.InputBegan:Connect(function(input, processed)
	if HookOK or processed or not Config.Silent.Enabled then return end
	local t = input.UserInputType
	if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
	if SilentPos and os.clock() - lastClickShot > 0.3 then
		lastClickShot = os.clock()
		shootGun(SilentPos)
	end
end))

--// Auto-shoot: fires the gun remote straight at the Murderer (no camera movement needed) ----------
local lastShot = 0
local ShootParams = RaycastParams.new()
ShootParams.FilterType = Enum.RaycastFilterType.Exclude

function FN.autoShoot()
	if not Config.Auto.Enabled or not Murderer then return end
	if os.clock() - lastShot < 0.6 then return end

	local char = LP.Character
	if not char or not char:FindFirstChild("Gun") then return end

	local hrp = aliveRoot(Murderer)
	local cam = workspace.CurrentCamera
	if not hrp or not cam then return end

	local v, onScreen = cam:WorldToViewportPoint(hrp.Position)
	if not onScreen then return end
	if (Vector2.new(v.X, v.Y) - cam.ViewportSize / 2).Magnitude > Config.Auto.Radius then return end

	-- Optional line-of-sight check (ignores both characters)
	if Config.Auto.WallCheck then
		ShootParams.FilterDescendantsInstances = { char, Murderer.Character }
		local origin = cam.CFrame.Position
		if workspace:Raycast(origin, hrp.Position - origin, ShootParams) then return end
	end

	local pos = hrp.Position
	if Config.Aim.Prediction then
		pos += hrp.AssemblyLinearVelocity * Config.Aim.PredictionTime
	end

	lastShot = os.clock()
	shootGun(pos)
end

--// Movement ----------------------------------------------------------------------------------------
local MoveOrig = {}

local function updateMovement()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	if Config.Move.WalkEnabled then
		if MoveOrig.WalkSpeed == nil then MoveOrig.WalkSpeed = hum.WalkSpeed end
		hum.WalkSpeed = Config.Move.WalkSpeed
	elseif MoveOrig.WalkSpeed then
		hum.WalkSpeed = MoveOrig.WalkSpeed
		MoveOrig.WalkSpeed = nil
	end

	if Config.Move.JumpEnabled then
		if MoveOrig.JumpPower == nil then
			MoveOrig.JumpPower, MoveOrig.UseJumpPower = hum.JumpPower, hum.UseJumpPower
		end
		hum.UseJumpPower = true
		hum.JumpPower = Config.Move.JumpPower
	elseif MoveOrig.JumpPower then
		hum.UseJumpPower = MoveOrig.UseJumpPower
		hum.JumpPower = MoveOrig.JumpPower
		MoveOrig.JumpPower, MoveOrig.UseJumpPower = nil, nil
	end
end

track(UserInputService.JumpRequest:Connect(function()
	if not Config.Move.InfJump then return end
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

-- Noclip (remembers original collision so it restores cleanly)
local NoclipOrig = setmetatable({}, { __mode = "k" })

local function restoreNoclip()
	for part, cc in pairs(NoclipOrig) do
		pcall(function() part.CanCollide = cc end)
		NoclipOrig[part] = nil
	end
end

track(RunService.Stepped:Connect(function()
	if Config.Move.Noclip then
		local char = LP.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					if NoclipOrig[part] == nil then NoclipOrig[part] = part.CanCollide end
					part.CanCollide = false
				end
			end
		end
	elseif next(NoclipOrig) then
		restoreNoclip()
	end
end))

-- Anti-aim / anti-look (rotates your character so knife-throw / aimbot prediction is thrown off)
local AntiAimOrig = nil

local function updateAntiAim()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return end

	if Config.AntiAim.Enabled then
		if AntiAimOrig == nil then AntiAimOrig = hum.AutoRotate end
		hum.AutoRotate = false
		local yaw = math.sin(os.clock() * 6) * 180 -- fast visual sweep; does not affect your real hitbox or movement
		hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, math.rad(yaw), 0)
	elseif AntiAimOrig ~= nil then
		hum.AutoRotate = AntiAimOrig
		AntiAimOrig = nil
	end
end

-- Auto grab dropped gun (MM2 drops it as "GunDrop" in workspace)
local gunBusy = false

function FN.autoGun()
	if not Config.Move.AutoGun or gunBusy or RoleCache[LP] == "Murderer" then return end
	local drop = findGunDrop()
	if not drop then return end

	local part = drop:IsA("BasePart") and drop or drop:FindFirstChildWhichIsA("BasePart", true)
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not part or not hrp then return end

	gunBusy = true
	task.spawn(function()
		local back = hrp.CFrame

		-- 1) Touch-based pickup when the executor supports it
		if firetouchinterest then
			pcall(function()
				firetouchinterest(hrp, part, 0)
				task.wait()
				firetouchinterest(hrp, part, 1)
			end)
		end
		task.wait(0.15)

		-- 2) Fallback: teleport onto it
		if drop.Parent and hrp.Parent then
			hrp.CFrame = part.CFrame + Vector3.new(0, 2, 0)
			task.wait(0.35)
			if Config.Move.ReturnAfter and hrp.Parent then
				hrp.CFrame = back
			end
		end

		task.wait(1)
		gunBusy = false
	end)
end

--// World: fullbright / fog / FPS booster ------------------------------------------------------------
local LightOrig, AtmoOrig = {}, {}

local function lightSet(prop, value)
	if LightOrig[prop] == nil then LightOrig[prop] = Lighting[prop] end
	Lighting[prop] = value
end

local function lightRestore(props)
	for _, p in ipairs(props) do
		if LightOrig[p] ~= nil then
			Lighting[p] = LightOrig[p]
			LightOrig[p] = nil
		end
	end
end


local function applyWorld()
	pcall(function()
		if Config.World.Fullbright then
			lightSet("Brightness", 2)
			lightSet("ClockTime", 14)
			lightSet("Ambient", Color3.fromRGB(190, 190, 190))
			lightSet("OutdoorAmbient", Color3.fromRGB(190, 190, 190))
		else
			lightRestore({ "Brightness", "ClockTime", "Ambient", "OutdoorAmbient" })
		end

		if Config.World.NoFog then
			lightSet("FogEnd", 1e6)
			lightSet("FogStart", 0)
			for _, a in ipairs(Lighting:GetChildren()) do
				if a:IsA("Atmosphere") then
					if not AtmoOrig[a] then AtmoOrig[a] = { Density = a.Density, Haze = a.Haze } end
					a.Density, a.Haze = 0, 0
				end
			end
		else
			lightRestore({ "FogEnd", "FogStart" })
			for a, d in pairs(AtmoOrig) do
				pcall(function() a.Density, a.Haze = d.Density, d.Haze end)
				AtmoOrig[a] = nil
			end
		end
	end)
end

-- FPS booster: reversible (originals are remembered), applied in chunks to avoid hitches
local FPSStore = setmetatable({}, { __mode = "k" })
local fpsConn, fpsOn, fpsQuality = nil, false, nil

local function fpsApply(inst)
	if FPSStore[inst] then return end
	if inst:IsA("BasePart") then
		FPSStore[inst] = { Material = inst.Material, CastShadow = inst.CastShadow }
		inst.Material = Enum.Material.SmoothPlastic
		inst.CastShadow = false
	elseif inst:IsA("Decal") or inst:IsA("Texture") then
		FPSStore[inst] = { Transparency = inst.Transparency }
		inst.Transparency = 1
	elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Fire")
		or inst:IsA("Smoke") or inst:IsA("Sparkles") or inst:IsA("PostEffect") then
		FPSStore[inst] = { Enabled = inst.Enabled }
		inst.Enabled = false
	end
end

local function setFPS(on)
	if on == fpsOn then return end
	fpsOn = on

	if on then
		pcall(function() fpsQuality = settings().Rendering.QualityLevel end)
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		pcall(function() lightSet("GlobalShadows", false) end)
		fpsConn = workspace.DescendantAdded:Connect(function(i) pcall(fpsApply, i) end)

		task.spawn(function()
			local n = 0
			for _, inst in ipairs(workspace:GetDescendants()) do
				if not fpsOn then return end
				pcall(fpsApply, inst)
				n += 1
				if n % 400 == 0 then task.wait() end
			end
			for _, inst in ipairs(Lighting:GetDescendants()) do
				pcall(fpsApply, inst)
			end
		end)
	else
		if fpsConn then fpsConn:Disconnect() fpsConn = nil end
		pcall(function() lightRestore({ "GlobalShadows" }) end)
		if fpsQuality then pcall(function() settings().Rendering.QualityLevel = fpsQuality end) end

		task.spawn(function()
			local n = 0
			for inst, props in pairs(FPSStore) do
				if fpsOn then return end -- re-enabled mid-restore
				pcall(function()
					for k, v in pairs(props) do inst[k] = v end
				end)
				FPSStore[inst] = nil
				n += 1
				if n % 400 == 0 then task.wait() end
			end
		end)
	end
end

--// Server tools: rejoin / hop / anti-AFK ----------------------------------------------------------
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local function rejoinServer()
	pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
end
-- Smart hop: asks Roblox's public server list for servers with room, prefers the lowest ping, never picks the
-- current server or one already tried this session. Falls back to a plain random Teleport if the list is unavailable.
local Hop = { busy = false, tried = {}, setText = nil, cmds = {}, features = {}, embedded = (ENV.SILO_EMBED == true) } -- one table keeps this file under Lua's local-variable limit

-- Every UI control registers itself here so chat commands can drive it (see the chat command block)
function Hop.reg(page, label, run)
	Hop.cmds[#Hop.cmds + 1] = { key = (tostring(label):lower():gsub("[^%w]", "")), label = label, page = page.Name, run = run }
end

function Hop.get(url)
	local req = (syn and syn.request) or request or http_request or (http and http.request)
	if req then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and type(res) == "table" and res.Body and (res.StatusCode == nil or res.StatusCode == 200) then
			return res.Body
		end
	end
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" then return body end
	return nil
end

function Hop.find()
	local Http = game:GetService("HttpService")
	local good, loose, cursor = {}, {}, nil
	for _ = 1, 3 do -- up to 300 servers
		local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true%s")
			:format(game.PlaceId, cursor and ("&cursor=" .. cursor) or "")
		local body = Hop.get(url)
		if not body then break end
		local ok, data = pcall(function() return Http:JSONDecode(body) end)
		if not ok or type(data) ~= "table" or type(data.data) ~= "table" then break end
		for _, srv in ipairs(data.data) do
			local playing, maxp = tonumber(srv.playing) or 0, tonumber(srv.maxPlayers) or 0
			if srv.id and srv.id ~= game.JobId and not Hop.tried[srv.id] and playing < maxp - 1 then
				loose[#loose + 1] = srv
				if playing >= 3 then good[#good + 1] = srv end -- prefer servers where a round can actually run
			end
		end
		cursor = data.nextPageCursor
		if not cursor then break end
	end
	local pool = (#good > 0) and good or loose
	if #pool == 0 then return nil end
	table.sort(pool, function(a, b) return (tonumber(a.ping) or 9999) < (tonumber(b.ping) or 9999) end)
	return pool[math.random(1, math.min(3, #pool))] -- random among the 3 best so repeated taps don't collide
end

local function hopServer()
	if Hop.busy then return end
	Hop.busy = true
	if Hop.setText then Hop.setText("...") end
	task.spawn(function()
		local srv = Hop.find()
		if srv then
			Hop.tried[srv.id] = true
			notify(("Hopping: %d/%d players%s"):format(
				tonumber(srv.playing) or 0, tonumber(srv.maxPlayers) or 0,
				srv.ping and (" | " .. math.floor(tonumber(srv.ping) or 0) .. " ms") or ""), THEME.Accent)
			local ok = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP) end)
			if not ok then pcall(function() TeleportService:Teleport(game.PlaceId, LP) end) end
		else
			notify("Server list unavailable - random hop", THEME.Sub)
			pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
		end
		task.wait(8)
		Hop.busy = false
		if Hop.setText then Hop.setText("HOP") end
	end)
end
track(TeleportService.TeleportInitFailed:Connect(function()
	Hop.busy = false
	if Hop.setText then Hop.setText("HOP") end
	notify("Teleport failed - tap HOP to try another server", THEME.Sub)
end))

local antiAFKConn = nil
local function setAntiAFK(on)
	if on and not antiAFKConn then
		antiAFKConn = LP.Idled:Connect(function()
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end)
	elseif not on and antiAFKConn then
		antiAFKConn:Disconnect()
		antiAFKConn = nil
	end
end

--// Save / Load config (writes a JSON file through the executor's file functions) -----------------
local HttpService = game:GetService("HttpService")
local CONFIG_FILE = "ForgeMM2_Config.json"

function FN.saveConfig()
	if not (writefile and HttpService) then
		notify("This executor can't save files", THEME.Sub)
		return
	end
	local ok, enc = pcall(function() return HttpService:JSONEncode(Config) end)
	if ok and pcall(writefile, CONFIG_FILE, enc) then
		notify("Config saved", THEME.Accent)
	else
		notify("Save failed", THEME.Sub)
	end
end

-- merges saved data into the live Config and refreshes every registered menu control
local function applyConfigData(data)
	local function merge(dst, src)
		for k, v in pairs(src) do
			if type(v) == "table" and type(dst[k]) == "table" then
				merge(dst[k], v)
			elseif dst[k] ~= nil and type(v) == type(dst[k]) then
				dst[k] = v
			end
		end
	end
	merge(Config, data)
	for path, setter in pairs(ControlRegistry) do
		local v = getPath(Config, path)
		if v ~= nil then pcall(setter, v) end
	end
end

local function loadConfig(silent)
	if not (readfile and isfile and pcall(isfile, CONFIG_FILE) and isfile(CONFIG_FILE)) then
		if not silent then notify("No saved config found", THEME.Sub) end
		return
	end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
	if not ok or type(data) ~= "table" then
		if not silent then notify("Config load failed", THEME.Sub) end
		return
	end
	applyConfigData(data)
	if not silent then notify("Config loaded", THEME.Accent) end
end

--// Named config slots (Config tab): 2 slots, each stores a name + a full copy of Config ----------
local SLOT_FILE = "ForgeMM2_Config_Slot%d.json"
local function readSlot(n)
	if not (readfile and isfile) then return nil end
	local file = string.format(SLOT_FILE, n)
	local okF, has = pcall(isfile, file)
	if not (okF and has) then return nil end
	local ok, pack = pcall(function() return HttpService:JSONDecode(readfile(file)) end)
	if ok and type(pack) == "table" and type(pack.data) == "table" then return pack end
	return nil
end

function FN.saveSlot(n, name)
	if not (writefile and HttpService) then
		notify("This executor can't save files", THEME.Sub)
		return false
	end
	name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then name = "Config " .. n end
	local ok, enc = pcall(function() return HttpService:JSONEncode({ name = name, data = Config }) end)
	if ok and pcall(writefile, string.format(SLOT_FILE, n), enc) then
		notify("Saved \"" .. name .. "\" to slot " .. n, THEME.Accent)
		return true, name
	end
	notify("Save failed", THEME.Sub)
	return false
end

function FN.loadSlot(n)
	local pack = readSlot(n)
	if not pack then
		notify("Slot " .. n .. " is empty", THEME.Sub)
		return false
	end
	applyConfigData(pack.data)
	notify("Loaded \"" .. tostring(pack.name or ("Config " .. n)) .. "\" from slot " .. n, THEME.Accent)
	return true, pack.name
end

--// Cosmetics: weapon trail + local kill effects ---------------------------------------------------
local TrailStore = setmetatable({}, { __mode = "k" })
local Debris = game:GetService("Debris")

function FN.updateTrail()
	local char = LP.Character
	if not char then return end
	for _, tool in ipairs(char:GetChildren()) do
		if tool:IsA("Tool") then
			local handle = tool:FindFirstChild("Handle")
			if handle then
				local existing = handle:FindFirstChild("ForgeTrail")
				if Config.Cosmetic.Trail then
					if not existing then
						local a0 = new("Attachment", { Position = Vector3.new(0, 0, -handle.Size.Z / 2) }, handle)
						local a1 = new("Attachment", { Position = Vector3.new(0, 0, handle.Size.Z / 2) }, handle)
						local trail = new("Trail", {
							Name = "ForgeTrail", Attachment0 = a0, Attachment1 = a1, Lifetime = 0.35,
							MinLength = 0, FaceCamera = true, WidthScale = NumberSequence.new(1, 0),
						}, handle)
						onTheme(function() trail.Color = ColorSequence.new(THEME.Accent, THEME.Accent2) end)
						TrailStore[handle] = trail
					end
				elseif existing then
					existing:Destroy()
					TrailStore[handle] = nil
				end
			end
		end
	end
end

function FN.playKillEffect(atPos)
	if not atPos then return end
	if Config.Cosmetic.KillSoundId ~= "" then
		pcall(function()
			local snd = new("Sound", { SoundId = Config.Cosmetic.KillSoundId, Volume = 1 }, workspace)
			snd:Play()
			Debris:AddItem(snd, 4)
		end)
	end
	pcall(function()
		local part = new("Part", {
			Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1,
			Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(atPos),
		}, workspace)
		local emitter = new("ParticleEmitter", {
			Color = ColorSequence.new(THEME.Accent), Lifetime = NumberRange.new(0.3, 0.7),
			Speed = NumberRange.new(6, 14), Rate = 0, SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new(0.4), Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1),
			}),
		}, part)
		emitter:Emit(28)
		Debris:AddItem(part, 2)
	end)
end

local WasAlive = {}
function FN.checkKillEffects()
	if not Config.Cosmetic.KillFX then return end
	local myRole = RoleCache[LP]
	if myRole ~= "Murderer" and myRole ~= "Sheriff" then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local alive = aliveRoot(plr) ~= nil
			if WasAlive[plr] == nil then WasAlive[plr] = alive end
			if WasAlive[plr] and not alive then
				local char = plr.Character
				local pos = char and char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position
				FN.playKillEffect(pos)
			end
			WasAlive[plr] = alive
		end
	end
end

--// Target lock: live info panel for a chosen player --------------------------------------------
local Target = nil
local TargetInfoRefresh = nil -- set once the Players tab builds the labels

function FN.updateTarget()
	if TargetInfoRefresh then TargetInfoRefresh() end
end

--// Spectate: follow whoever holds the Knife or Gun, even after you die -------------------------
local SpectateOrigSubject, SpectateOrigType = nil, nil

local function updateSpectate()
	local cam = workspace.CurrentCamera
	if not cam then return end

	if Config.Spectate.Enabled then
		local plr = Config.Spectate.Target == "Murderer" and RoleNames.Murderer or RoleNames.Sheriff
		local hum = plr and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			if SpectateOrigSubject == nil then
				SpectateOrigSubject, SpectateOrigType = cam.CameraSubject, cam.CameraType
			end
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = hum
		end
	elseif SpectateOrigSubject ~= nil then
		cam.CameraType = SpectateOrigType
		cam.CameraSubject = SpectateOrigSubject
		SpectateOrigSubject, SpectateOrigType = nil, nil
	end
end

--// Player watchlist: notifies (and optionally server-hops) when a named player joins ------------
-- NOTE: this can only match specific names/IDs you add yourself. There is no reliable client-side
-- way to detect Roblox staff or "flagged" accounts, so this does not attempt that.
local WatchList = {} -- lowercase username -> true
local WatchListRefresh = nil

function FN.watchCheck(plr)
	if not Config.Watch.Enabled then return end
	if WatchList[string.lower(plr.Name)] then
		notify("Watchlisted player joined: " .. plr.Name, Color3.fromRGB(255, 80, 80))
		if Config.Watch.AutoHop then
			task.wait(1)
			hopServer()
		end
	end
end
track(Players.PlayerAdded:Connect(FN.watchCheck))

--// Round announcer --------------------------------------------------------------------------------------
local lastRoundKey, murdererMissing = nil, 0

function FN.announceRoles()
	local m, s = RoleNames.Murderer, RoleNames.Sheriff
	local function nm(p)
		if not p then return "Unknown" end
		return p.DisplayName .. (p == LP and " (you)" or "")
	end

	if Config.ESP.Toast and not (Hop.toastAt and os.clock() - Hop.toastAt < 5) then -- the tracker already toasted the instant roles were handed out
		notify("Murderer: " .. nm(m), ROLE_COLORS.Murderer)
		notify("Sheriff: " .. nm(s), ROLE_COLORS.Sheriff)
	end
	if Config.ESP.Chat then
		chatSay(string.format("[Forge] Murderer: %s | Sheriff: %s", nm(m), nm(s)), ROLE_COLORS.Murderer)
	end
end

function FN.checkRound(step)
	local m = RoleNames.Murderer
	if m then
		murdererMissing = 0
		if m.UserId ~= lastRoundKey then
			lastRoundKey = m.UserId
			task.delay(0.8, function() -- let the sheriff's gun replicate first
				if Gui.Parent then FN.announceRoles() end
			end)
		end
	else
		murdererMissing += step
		if murdererMissing > 6 then lastRoundKey = nil end
	end
end

--// Auto kill all (hold the Knife) ---------------------------------------------------------
-- While you hold the Knife the loop re-scans the server every cycle: if any other player is
-- still alive it teleports behind the nearest one (any distance) and stabs; when nobody is
-- left it announces VICTORY, returns you to where you started and idles until the next round.
local killRunning = false

function FN.stabTarget(knife, targetChar)
	pcall(function() knife:Activate() end)
	local handle = knife:FindFirstChild("Handle")
	local troot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
	if firetouchinterest and handle and troot then
		pcall(function()
			firetouchinterest(handle, troot, 0)
			firetouchinterest(handle, troot, 1)
		end)
	end
end

function FN.startKillAll()
	if killRunning then return end
	killRunning = true

	task.spawn(function()
		local home, victory = nil, false

		while Config.Kill.Enabled and Gui.Parent do
			local char = LP.Character
			local myRoot = char and char:FindFirstChild("HumanoidRootPart")
			local knife = char and char:FindFirstChild("Knife") -- must be equipped

			if not (knife and myRoot) then
				victory, home = false, nil -- not holding the knife: idle
				task.wait(0.3)
			else
				home = home or myRoot.CFrame

				-- Who is still alive?
				local targets = {}
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LP then
						local r = aliveRoot(plr)
						if r then targets[#targets + 1] = { plr = plr, root = r } end
					end
				end
				table.sort(targets, function(a, b)
					return (a.root.Position - myRoot.Position).Magnitude < (b.root.Position - myRoot.Position).Magnitude
				end)

				if #targets == 0 then
					-- Nobody left: victory
					if not victory then
						victory = true
						notify("VICTORY - no players left", Color3.fromRGB(255, 215, 0))
						if Config.Kill.Return and home then myRoot.CFrame = home end
						home = nil
					end
					task.wait(0.5)
				else
					victory = false
					for _, t in ipairs(targets) do
						if not Config.Kill.Enabled or not Gui.Parent then break end
						for _ = 1, 3 do -- up to 3 stabs per target
							local root = aliveRoot(t.plr)
							local c = LP.Character
							myRoot = c and c:FindFirstChild("HumanoidRootPart")
							knife = c and c:FindFirstChild("Knife")
							if not root or not myRoot or not knife then break end -- target dead / we lost the knife
							local behind = (root.CFrame * CFrame.new(0, 0, 2.5)).Position
							myRoot.CFrame = CFrame.lookAt(behind, root.Position)
							FN.stabTarget(knife, t.plr.Character)
							task.wait(Config.Kill.Delay)
						end
					end
				end
			end
			task.wait(0.05)
		end

		-- Stopped by the user: go back to where we started
		local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if r and home and Config.Kill.Return and Gui.Parent then r.CFrame = home end
		killRunning = false
	end)
end

--// Unload / panic ----------------------------------------------------------------------------------------------
local unloaded = false

local function unload()
	if unloaded then return end
	unloaded = true
	HookAlive = false
	SilentPos, SilentPart = nil, nil

	for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
	table.clear(Connections)
	pcall(function() RunService:UnbindFromRenderStep("ForgeAim") end)

	-- turn every feature off, then run each restore path once
	Config.Hitbox.Enabled, Config.Reach.Enabled = false, false
	Config.Move.WalkEnabled, Config.Move.JumpEnabled = false, false
	Config.Move.Noclip, Config.Move.InfJump, Config.Move.AutoGun = false, false, false
	Config.World.Fullbright, Config.World.NoFog = false, false
	Config.Kill.Enabled = false
	Config.AntiAim.Enabled = false
	Config.Cosmetic.Trail = false
	Config.Spectate.Enabled = false
	setAntiAFK(false)

	pcall(updateMovement)
	pcall(restoreNoclip)
	pcall(updateReach)
	pcall(updateAntiAim)
	pcall(updateSpectate)
	for plr in pairs(HB) do restoreHitbox(plr) end
	for plr in pairs(ESPStore) do removeESP(plr) end
	for handle, trail in pairs(TrailStore) do pcall(function() trail:Destroy() end) TrailStore[handle] = nil end
	removeGunESP()
	applyWorld()
	setFPS(false)

	for _, fn in ipairs(Hop.cleanups or {}) do pcall(fn) end
	pcall(function() Gui:Destroy() end)
	ENV.ForgeMM2 = nil
end

------------------------------------------------------------------------
-- UI
------------------------------------------------------------------------
local baseScale = math.clamp(workspace.CurrentCamera.ViewportSize.X / 720, 0.72, 1)

local Main = new("CanvasGroup", {
	Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(520, 340), BackgroundTransparency = 1,
	GroupTransparency = 1, Visible = false, BorderSizePixel = 0,
}, Gui)
corner(Main, 14)
stroke(Main, THEME.White, 0.75, 1)
-- Solid glass backdrop lives in its own Frame. A UIGradient placed directly on a
-- CanvasGroup tints everything inside it, which is what made the menu look invisible.
local MainBg = new("Frame", {
	Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = THEME.White,
	BackgroundTransparency = 0.05, BorderSizePixel = 0, ZIndex = 0,
}, Main)
new("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(26, 26, 29), Color3.fromRGB(4, 4, 5)), Rotation = 90,
}, MainBg)
logoImage("ImageLabel", { -- Forge logo watermark
	Name = "Watermark", BackgroundTransparency = 1, ImageTransparency = 0.9,
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -10), Size = UDim2.fromOffset(170, 170),
	ScaleType = Enum.ScaleType.Fit, ZIndex = 1,
}, Main)
local MainScale = new("UIScale", { Scale = baseScale * 0.9 }, Main)

-- Top bar
local TopBar = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1 }, Main)
logoImage("ImageLabel", {
	BackgroundTransparency = 1, Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(12, 8),
}, TopBar)
local Title = new("TextLabel", {
	Text = "", RichText = true, BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 0),
	Size = UDim2.new(0, 200, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = THEME.Text,
}, TopBar)
onTheme(function()
	Title.Text = string.format('FORGE <font color="#%s">MM2</font>', THEME.Accent:ToHex())
end)
local CloseBtn = new("TextButton", {
	Text = "–", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = THEME.Text, AutoButtonColor = false,
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = THEME.Panel, BackgroundTransparency = 0.3,
}, TopBar)
corner(CloseBtn, 8)
new("Frame", {
	Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = THEME.White, BackgroundTransparency = 0.9, BorderSizePixel = 0,
}, TopBar)
makeDraggable(TopBar, Main)

-- Sidebar + content
local Sidebar = new("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 42), Size = UDim2.new(0, 118, 1, -42), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
}, Main)
themed(Sidebar, "ScrollBarImageColor3", "Accent")
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Sidebar)
new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10) }, Sidebar)

local Content = new("Frame", {
	Position = UDim2.fromOffset(126, 50), Size = UDim2.new(1, -136, 1, -60), BackgroundTransparency = 1,
}, Main)

local pages, tabButtons, currentTab = {}, {}, nil

local function selectTab(name)
	currentTab = name
	for n, page in pairs(pages) do page.Visible = (n == name) end
	for n, btn in pairs(tabButtons) do
		local active = (n == name)
		tween(btn, 0.2, { BackgroundTransparency = active and 0.15 or 1, TextColor3 = active and THEME.Accent or THEME.Sub })
	end
end
onTheme(function() if currentTab then selectTab(currentTab) end end)

local function makePage(name, order)
	local page = new("ScrollingFrame", {
		Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
	}, Content)
	themed(page, "ScrollBarImageColor3", "Accent")
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	new("UIPadding", { PaddingBottom = UDim.new(0, 8), PaddingRight = UDim.new(0, 6) }, page)
	pages[name] = page

	local btn = new("TextButton", {
		Text = name, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = THEME.Sub, AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = THEME.Panel, BackgroundTransparency = 1, LayoutOrder = order,
	}, Sidebar)
	corner(btn, 8)
	btn.Activated:Connect(function() selectTab(name) end)
	tabButtons[name] = btn
	return page
end

-- Control builders
local function makeRow(page, height)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = THEME.Panel,
		BackgroundTransparency = 0.35, BorderSizePixel = 0,
	}, page)
	corner(row, 8)
	stroke(row, THEME.White, 0.92, 1)
	return row
end

local function rowLabel(row, text, widthOffset)
	return new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = THEME.Text,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, widthOffset or -70, 0, 36),
	}, row)
end

-- Every menu control is also recorded here so the SILO hub can list and drive it by category
function Hop.regFeature(page, label, kind, get, set, opts)
	Hop.features[#Hop.features + 1] = { page = page.Name, label = label, kind = kind, get = get, set = set, opts = opts }
end

local function addSection(page, text)
	new("TextLabel", {
		Text = string.upper(text), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = THEME.Sub,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 18),
	}, page)
end

local function addInfo(page, text)
	new("TextLabel", {
		Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.Sub, TextWrapped = true,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 44),
	}, page)
end

local function addToggle(page, text, default, callback, path)
	local row = makeRow(page, 36)
	rowLabel(row, text)
	local sw = new("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(40, 20), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0), BackgroundColor3 = THEME.Off,
	}, row)
	corner(sw, 10)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
		BackgroundColor3 = THEME.White,
	}, sw)
	corner(knob, 7)

	local state = default
	local function render(animate)
		local c = state and THEME.Accent or THEME.Off
		local p = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		local kc = state and Color3.fromRGB(10, 10, 12) or Color3.fromRGB(210, 210, 215)
		if animate then
			tween(sw, 0.18, { BackgroundColor3 = c })
			tween(knob, 0.18, { Position = p, BackgroundColor3 = kc })
		else
			sw.BackgroundColor3, knob.Position, knob.BackgroundColor3 = c, p, kc
		end
	end
	onTheme(function() render(false) end)

	sw.Activated:Connect(function()
		state = not state
		render(true)
		local ok, err = pcall(callback, state)
		if not ok then warn("[Forge MM2] toggle error:", err) end
	end)

	if path then
		ControlRegistry[path] = function(v)
			state = v
			render(false)
		end
	end
	Hop.reg(page, text, function(arg)
		local v
		if arg == "on" or arg == "1" or arg == "true" then v = true
		elseif arg == "off" or arg == "0" or arg == "false" then v = false
		else v = not state end
		state = v
		render(true)
		pcall(callback, v)
		return text .. (v and ": ON" or ": OFF")
	end)
	Hop.regFeature(page, text, "toggle", function() return state end, function(v) state = v; render(true); pcall(callback, v) end)
end

local function addSlider(page, text, min, max, default, step, callback, path)
	local row = makeRow(page, 52)
	rowLabel(row, text, -80).Size = UDim2.new(1, -80, 0, 26)
	local fmt = step < 1 and "%.2f" or "%d"
	local valueLabel = new("TextLabel", {
		Text = string.format(fmt, default), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = THEME.Accent,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 0), Size = UDim2.fromOffset(60, 26),
	}, row)
	themed(valueLabel, "TextColor3", "Accent")

	local hit = new("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 26), Size = UDim2.new(1, -24, 0, 22),
	}, row)
	local bar = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = THEME.Off, BorderSizePixel = 0,
	}, hit)
	corner(bar, 3)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = THEME.White, BorderSizePixel = 0 }, bar)
	corner(fill, 3)
	local grad = new("UIGradient", {}, fill)
	onTheme(function() grad.Color = ColorSequence.new(THEME.Accent2, THEME.Accent) end)
	local knob = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = THEME.White,
	}, bar)
	corner(knob, 7)
	themed(stroke(knob, THEME.Accent, 0.2, 2), "Color", "Accent")

	local cur = default
	local function setValue(v, fire)
		v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
		cur = v
		local rel = (v - min) / (max - min)
		fill.Size = UDim2.fromScale(rel, 1)
		knob.Position = UDim2.fromScale(rel, 0.5)
		valueLabel.Text = string.format(fmt, v)
		if fire then pcall(callback, v) end
	end
	setValue(default, false)

	local dragging = false
	local function fromX(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		setValue(min + (max - min) * rel, true)
	end

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			page.ScrollingEnabled = false
			fromX(input.Position.X)
		end
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			fromX(input.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			page.ScrollingEnabled = true
		end
	end))

	if path then
		ControlRegistry[path] = function(v) setValue(v, false) end
	end
	Hop.reg(page, text, function(arg)
		local n = tonumber(arg)
		if not n then return text .. ": " .. string.format(fmt, cur) .. "  (range " .. min .. " to " .. max .. ")" end
		setValue(n, true)
		return text .. ": " .. string.format(fmt, cur)
	end)
	Hop.regFeature(page, text, "slider", function() return cur end, function(v) setValue(v, true) end, { min = min, max = max, step = step })
end

local function addCycle(page, text, options, default, callback, path)
	local row = makeRow(page, 36)
	rowLabel(row, text, -120)
	local idx = table.find(options, default) or 1
	local btn = new("TextButton", {
		Text = options[idx], Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = THEME.Accent, AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(104, 24),
		BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.2,
	}, row)
	corner(btn, 6)
	themed(btn, "TextColor3", "Accent")
	themed(stroke(btn, THEME.Accent, 0.6, 1), "Color", "Accent")
	btn.Activated:Connect(function()
		idx = idx % #options + 1
		btn.Text = options[idx]
		pcall(callback, options[idx])
	end)

	if path then
		ControlRegistry[path] = function(v)
			local i = table.find(options, v)
			if i then
				idx = i
				btn.Text = options[idx]
			end
		end
	end
	Hop.reg(page, text, function(arg)
		local pick
		local want = (arg:lower():gsub("[^%w]", ""))
		if want ~= "" then
			for i, o in ipairs(options) do
				local key = (o:lower():gsub("[^%w]", ""))
				if key == want then pick = i break end
				if not pick and key:sub(1, #want) == want then pick = i end
			end
			if not pick then return text .. " options: " .. table.concat(options, ", ") end
		end
		idx = pick or (idx % #options + 1)
		btn.Text = options[idx]
		pcall(callback, options[idx])
		return text .. ": " .. options[idx]
	end)
	Hop.regFeature(page, text, "cycle", function() return options[idx] end, function(v)
		local i = table.find(options, v)
		if i then idx = i; btn.Text = options[idx]; pcall(callback, options[idx]) end
	end, { options = options })
end

local function addButton(page, text, callback)
	local btn = new("TextButton", {
		Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Text, AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = THEME.Panel, BackgroundTransparency = 0.35,
	}, page)
	corner(btn, 8)
	themed(stroke(btn, THEME.Accent, 0.6, 1), "Color", "Accent")
	btn.Activated:Connect(function() pcall(callback) end)
	Hop.reg(page, text, function()
		pcall(callback)
		return text
	end)
	Hop.regFeature(page, text, "button", nil, function() pcall(callback) end)
	return btn
end

local function addInput(page, text, default, placeholder, callback, path)
	local row = makeRow(page, 58)
	rowLabel(row, text, -12).Size = UDim2.new(1, -24, 0, 22)
	local box = new("TextBox", {
		Text = default or "", PlaceholderText = placeholder or "", ClearTextOnFocus = false,
		Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.Text, PlaceholderColor3 = THEME.Sub,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.2,
		Position = UDim2.fromOffset(12, 26), Size = UDim2.new(1, -24, 0, 24),
	}, row)
	corner(box, 6)
	themed(stroke(box, THEME.Accent, 0.6, 1), "Color", "Accent")
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
	box.FocusLost:Connect(function(enter)
		if enter then pcall(callback, box.Text) end
	end)
	if path then
		ControlRegistry[path] = function(v) box.Text = tostring(v) end
	end
	Hop.reg(page, text, function(_, raw)
		if raw == nil or raw == "" then return text .. ": " .. box.Text end
		box.Text = raw
		pcall(callback, raw)
		return text .. " set"
	end)
	Hop.regFeature(page, text, "input", function() return box.Text end, function(v) box.Text = tostring(v); pcall(callback, box.Text) end)
	return box
end

function FN.addSwatches(page)
	local row = makeRow(page, 58)
	rowLabel(row, "Accent Theme", -12).Size = UDim2.new(1, -140, 0, 26)
	local nameLabel = new("TextLabel", {
		Font = Enum.Font.GothamBold, TextSize = 12, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.fromOffset(120, 26), Text = "",
	}, row)
	onTheme(function()
		nameLabel.Text = CurrentTheme
		nameLabel.TextColor3 = THEME.Accent
	end)

	local holder = new("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 24),
	}, row)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }, holder)
	for _, name in ipairs({ "Monochrome", "Cyber Cyan", "Neon Orange", "Matrix Green", "Deep Purple", "Blood Red" }) do
		local b = new("TextButton", {
			Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(24, 24), BackgroundColor3 = PRESETS[name][1],
		}, holder)
		corner(b, 12)
		stroke(b, THEME.White, 0.6, 1)
		b.Activated:Connect(function() FN.applyTheme(name) end)
	end
end

-- Pages
local espPage      = makePage("ESP", 1)
local aimPage      = makePage("Aim", 2)
local combatPage   = makePage("Combat", 3)
local movePage     = makePage("Move", 4)
local worldPage    = makePage("World", 5)
local safetyPage   = makePage("Safety", 6)
local cosmeticPage = makePage("Cosmetics", 7)
local playersPage  = makePage("Players", 8)
local miscPage     = makePage("Misc", 9)

-- ESP
addSection(espPage, "Body highlight")
addToggle(espPage, "ESP Murderer (Red)", Config.ESP.Murderer, function(v) Config.ESP.Murderer = v end, "ESP.Murderer")
addToggle(espPage, "ESP Sheriff (Blue)", Config.ESP.Sheriff, function(v) Config.ESP.Sheriff = v end, "ESP.Sheriff")
addToggle(espPage, "ESP Innocent (Green)", Config.ESP.Innocent, function(v) Config.ESP.Innocent = v end, "ESP.Innocent")
addToggle(espPage, "ESP Dropped Gun (Yellow)", Config.ESP.Gun, function(v) Config.ESP.Gun = v end, "ESP.Gun")
addToggle(espPage, "Tracer Lines", Config.ESP.Tracers, function(v) Config.ESP.Tracers = v end, "ESP.Tracers")
addInfo(espPage, "Highlights the whole body and shows the player's name through walls. Tracers only draw to the roles you turn on.")
addSection(espPage, "Round announcer")
addToggle(espPage, "On-Screen Notification", Config.ESP.Toast, function(v) Config.ESP.Toast = v end, "ESP.Toast")
addToggle(espPage, "Local Chat Message", Config.ESP.Chat, function(v) Config.ESP.Chat = v end, "ESP.Chat")

-- Aim
addSection(aimPage, "Smooth aimlock")
addToggle(aimPage, "Enable Aimlock", Config.Aim.Enabled, function(v)
	Config.Aim.Enabled = v
end, "Aim.Enabled")
addSlider(aimPage, "Lock Speed (low = smoother)", 1, 30, Config.Aim.Speed, 1, function(v) Config.Aim.Speed = v end)
addToggle(aimPage, "Movement Prediction", Config.Aim.Prediction, function(v) Config.Aim.Prediction = v end, "Aim.Prediction")
addToggle(aimPage, "Touch: Hold Screen To Aim", Config.Aim.TouchHold, function(v) Config.Aim.TouchHold = v end, "Aim.TouchHold")
addSection(aimPage, "Silent aim")
addToggle(aimPage, "Enable Silent Aim", Config.Silent.Enabled, function(v) Config.Silent.Enabled = v end, "Silent.Enabled")
addSlider(aimPage, "FOV Radius (px)", 30, 400, Config.Silent.FOV, 5, function(v) Config.Silent.FOV = v end)
addToggle(aimPage, "Show FOV Circle", Config.Silent.ShowFOV, function(v) Config.Silent.ShowFOV = v end, "Silent.ShowFOV")
addInfo(aimPage, (RemoteHookOK and IndexHookOK) and "Silent aim: remote + mouse hooks ACTIVE. Shots go to the Murderer while they are inside the circle."
	or HookOK and ("Silent aim: " .. (RemoteHookOK and "remote" or "mouse") .. " hook ACTIVE (other hook unavailable).")
	or "Silent aim: no hook support in this executor, using tap/click fallback (taps fire the gun at the Murderer).")
addSection(aimPage, "Auto-shoot")
addToggle(aimPage, "Auto-Shoot Murderer", Config.Auto.Enabled, function(v) Config.Auto.Enabled = v end, "Auto.Enabled")
addSlider(aimPage, "Trigger Radius (px)", 5, 200, Config.Auto.Radius, 1, function(v) Config.Auto.Radius = v end)
addToggle(aimPage, "Wall Check", Config.Auto.WallCheck, function(v) Config.Auto.WallCheck = v end, "Auto.WallCheck")
addInfo(aimPage, "Fires when the Murderer is in your crosshair with a clear line of sight (Gun equipped).")

-- Combat
addSection(combatPage, "Hitbox multiplier")
addToggle(combatPage, "Enable Hitbox", Config.Hitbox.Enabled, function(v)
	Config.Hitbox.Enabled = v
	if not v then
		for plr in pairs(HB) do restoreHitbox(plr) end
	end
end)
addSlider(combatPage, "Hitbox Size", 2, 30, Config.Hitbox.Size, 1, function(v) Config.Hitbox.Size = v end)
addCycle(combatPage, "Target", { "Murderer", "All Players" }, Config.Hitbox.Target, function(v) Config.Hitbox.Target = v end)
addSection(combatPage, "Reach modifier")
addToggle(combatPage, "Enable Reach", Config.Reach.Enabled, function(v) Config.Reach.Enabled = v end, "Reach.Enabled")
addSlider(combatPage, "Reach Size", 2, 30, Config.Reach.Size, 1, function(v) Config.Reach.Size = v end)
addCycle(combatPage, "Tool", { "Knife", "Gun", "Both" }, Config.Reach.Tool, function(v) Config.Reach.Tool = v end)
addInfo(combatPage, "Reach enlarges the tool handle. Whether hits count depends on how the game validates them.")
addSection(combatPage, "Murderer tools")
addToggle(combatPage, "Auto Kill All", Config.Kill.Enabled, function(v)
	Config.Kill.Enabled = v
	if v then FN.startKillAll() end
end)
addSlider(combatPage, "Stab Delay (sec)", 0.1, 1, Config.Kill.Delay, 0.05, function(v) Config.Kill.Delay = v end)
addToggle(combatPage, "Return To Start When Done", Config.Kill.Return, function(v) Config.Kill.Return = v end, "Kill.Return")
addInfo(combatPage, "Hold the Knife: teleports behind every living player from any distance and stabs, rechecking until nobody is left, then shows VICTORY.")

-- Move
addSection(movePage, "Speed & jump")
addToggle(movePage, "Custom WalkSpeed", Config.Move.WalkEnabled, function(v) Config.Move.WalkEnabled = v end, "Move.WalkEnabled")
addSlider(movePage, "WalkSpeed", 16, 150, Config.Move.WalkSpeed, 1, function(v) Config.Move.WalkSpeed = v end)
addToggle(movePage, "Custom JumpPower", Config.Move.JumpEnabled, function(v) Config.Move.JumpEnabled = v end, "Move.JumpEnabled")
addSlider(movePage, "JumpPower", 50, 250, Config.Move.JumpPower, 1, function(v) Config.Move.JumpPower = v end)
addSection(movePage, "Mobility")
addToggle(movePage, "Infinite Jump", Config.Move.InfJump, function(v) Config.Move.InfJump = v end, "Move.InfJump")
addToggle(movePage, "Noclip", Config.Move.Noclip, function(v) Config.Move.Noclip = v end, "Move.Noclip")
addSection(movePage, "Gun pickup")
addToggle(movePage, "Auto-Grab Dropped Gun", Config.Move.AutoGun, function(v) Config.Move.AutoGun = v end, "Move.AutoGun")
addToggle(movePage, "Return After Pickup", Config.Move.ReturnAfter, function(v) Config.Move.ReturnAfter = v end, "Move.ReturnAfter")

-- World
addSection(worldPage, "Lighting")
addToggle(worldPage, "Fullbright", Config.World.Fullbright, function(v) Config.World.Fullbright = v end, "World.Fullbright")
addToggle(worldPage, "Remove Fog", Config.World.NoFog, function(v) Config.World.NoFog = v end, "World.NoFog")
addSection(worldPage, "Performance")
addToggle(worldPage, "FPS Booster", Config.World.FPS, function(v)
	Config.World.FPS = v
	setFPS(v)
end)
addInfo(worldPage, "FPS Booster flattens materials, hides decals/particles and disables shadows. Turning it off restores them.")

-- Safety
addSection(safetyPage, "Anti-detection")
addToggle(safetyPage, "Anti-Aim (random body rotation)", Config.AntiAim.Enabled, function(v) Config.AntiAim.Enabled = v end, "AntiAim.Enabled")
addInfo(safetyPage, "Decouples which way your character visually faces from your real movement, to throw off aim-predicting players or bots. It does not change your hitbox or movement.")
addSection(safetyPage, "Server")
addButton(safetyPage, "Rejoin This Server", rejoinServer)
addButton(safetyPage, "Hop To A New Server", hopServer)
addToggle(safetyPage, "Anti-AFK Kicker", Config.System.AntiAFK, function(v)
	Config.System.AntiAFK = v
	setAntiAFK(v)
end, "System.AntiAFK")
addSection(safetyPage, "Menu keybind")
addCycle(safetyPage, "Toggle Menu Key", { "RightShift", "RightAlt", "F4", "Backquote" }, "RightShift", function(v) MenuKey = Enum.KeyCode[v] end)
addSection(safetyPage, "Config file")
addButton(safetyPage, "Save Config", FN.saveConfig)
addButton(safetyPage, "Load Config", function() loadConfig(false) end)
addInfo(safetyPage, "Saving/loading needs an executor with file support (writefile/readfile). Your last saved config loads automatically on startup.")

-- Config tab: named config slots ------------------------------------------------------------------
do
	local configPage = makePage("Config", 14)
	local CS = { slot = 1 }
	local nameBox
	local function slotName(n)
		local pack = readSlot(n)
		return pack and tostring(pack.name or "") or ""
	end
	addSection(configPage, "Config slots")
	addInfo(configPage, "Pick a slot, type a name, then press Save. Load restores every setting you saved in that slot. Each slot keeps its own name and settings.")
	addCycle(configPage, "Slot", { "Slot 1", "Slot 2" }, "Slot 1", function(v)
		CS.slot = tonumber(tostring(v):match("%d+")) or 1
		local nm = slotName(CS.slot)
		if nameBox then nameBox.Text = nm end
		notify(nm ~= "" and ("Slot " .. CS.slot .. ": " .. nm) or ("Slot " .. CS.slot .. " is empty"), THEME.Sub)
	end)
	nameBox = addInput(configPage, "Config Name", slotName(1), "e.g. Legit Sheriff", function(t) end)
	Hop.features[#Hop.features].opts = { commitOnBlur = true } -- SILO hub commits this box without needing Enter
	addButton(configPage, "Save Config To Slot", function()
		local ok, nm = FN.saveSlot(CS.slot, nameBox and nameBox.Text or "")
		if ok and nameBox then nameBox.Text = nm end
	end)
	addButton(configPage, "Load Config From Slot", function()
		local ok, nm = FN.loadSlot(CS.slot)
		if ok and nameBox and nm then nameBox.Text = tostring(nm) end
	end)
end

-- Cosmetics
addSection(cosmeticPage, "Weapon trail")
addToggle(cosmeticPage, "Knife / Gun Trail", Config.Cosmetic.Trail, function(v) Config.Cosmetic.Trail = v end, "Cosmetic.Trail")
addInfo(cosmeticPage, "Adds a glowing trail to whatever tool you're holding, in your current accent colors. Visible to you only.")
addSection(cosmeticPage, "Kill effects")
addToggle(cosmeticPage, "Kill Particle + Sound", Config.Cosmetic.KillFX, function(v) Config.Cosmetic.KillFX = v end, "Cosmetic.KillFX")
addInput(cosmeticPage, "Kill Sound ID", Config.Cosmetic.KillSoundId, "rbxassetid://... (optional)",
	function(text) Config.Cosmetic.KillSoundId = text end, "Cosmetic.KillSoundId")
addInfo(cosmeticPage, "Plays locally whenever a player dies while you're the Murderer or Sheriff. Leave the Sound ID blank for particles only.")
addInfo(cosmeticPage, "No weapon-skin changer: real MM2 skins are paid Roblox assets and we don't have their IDs to swap in correctly. The trail above is a safe stand-in.")

-- Players
addSection(playersPage, "Target lock")
local targetListFrame = new("Frame", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
}, playersPage)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, targetListFrame)

local targetInfoRow = makeRow(playersPage, 76)
local targetNameLabel = new("TextLabel", {
	Text = "No target selected", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Text,
	BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 18),
}, targetInfoRow)
local targetDistLabel = new("TextLabel", {
	Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.Sub, BackgroundTransparency = 1,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 26), Size = UDim2.new(1, -24, 0, 16),
}, targetInfoRow)
local targetItemLabel = new("TextLabel", {
	Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.Sub, BackgroundTransparency = 1,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 44), Size = UDim2.new(1, -24, 0, 16),
}, targetInfoRow)
local targetHealthLabel = new("TextLabel", {
	Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.Sub, BackgroundTransparency = 1,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 60), Size = UDim2.new(1, -24, 0, 16),
}, targetInfoRow)

local function rebuildTargetList()
	targetListFrame:ClearAllChildren()
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, targetListFrame)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local row = makeRow(targetListFrame, 30)
			local btn = new("TextButton", {
				Text = plr.DisplayName, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.Text,
				AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
			}, row)
			new("UIPadding", { PaddingLeft = UDim.new(0, 12) }, btn)
			btn.Activated:Connect(function()
				Target = plr
				rebuildTargetList()
			end)
			if plr == Target then stroke(row, THEME.Accent, 0.3, 1) end
		end
	end
end
rebuildTargetList()
track(Players.PlayerAdded:Connect(rebuildTargetList))
track(Players.PlayerRemoving:Connect(function(plr)
	if Target == plr then Target = nil end
	task.defer(rebuildTargetList)
end))

TargetInfoRefresh = function()
	if not Target or not Target.Parent then
		targetNameLabel.Text, targetDistLabel.Text, targetItemLabel.Text, targetHealthLabel.Text = "No target selected", "", "", ""
		return
	end
	local char = Target.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")

	targetNameLabel.Text = Target.DisplayName .. " (" .. (RoleCache[Target] or "Innocent") .. ")"
	targetDistLabel.Text = (hrp and myRoot) and ("Distance: " .. math.floor((hrp.Position - myRoot.Position).Magnitude) .. " studs") or "Distance: --"
	local tool = char and char:FindFirstChildWhichIsA("Tool")
	targetItemLabel.Text = "Holding: " .. (tool and tool.Name or "None")
	targetHealthLabel.Text = hum and ("Health: " .. math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)) or "Health: --"
end

addSection(playersPage, "Spectate")
addToggle(playersPage, "Spectate Enabled", Config.Spectate.Enabled, function(v) Config.Spectate.Enabled = v end, "Spectate.Enabled")
addCycle(playersPage, "Spectate Target", { "Murderer", "Sheriff" }, Config.Spectate.Target, function(v) Config.Spectate.Target = v end, "Spectate.Target")
addInfo(playersPage, "Switches your camera to whoever holds the Knife or Gun. Works even after you die; turn it off to return to normal.")

addSection(playersPage, "Player watchlist")
addInput(playersPage, "Add Username", "", "exact username", function(text)
	text = text:gsub("%s+", "")
	if text ~= "" then
		WatchList[string.lower(text)] = true
		notify("Added to watchlist: " .. text, THEME.Accent)
		if WatchListRefresh then WatchListRefresh() end
	end
end)
local watchListFrame = new("Frame", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
}, playersPage)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, watchListFrame)
WatchListRefresh = function()
	watchListFrame:ClearAllChildren()
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, watchListFrame)
	for name in pairs(WatchList) do
		local row = makeRow(watchListFrame, 30)
		new("TextLabel", {
			Text = name, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.Text,
			BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -44, 1, 0),
		}, row)
		local x = new("TextButton", {
			Text = "x", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = THEME.Sub, AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(22, 22),
			BackgroundTransparency = 1,
		}, row)
		x.Activated:Connect(function()
			WatchList[name] = nil
			WatchListRefresh()
		end)
	end
end
addToggle(playersPage, "Enable Watchlist Alerts", Config.Watch.Enabled, function(v) Config.Watch.Enabled = v end, "Watch.Enabled")
addToggle(playersPage, "Auto-Hop On Match", Config.Watch.AutoHop, function(v) Config.Watch.AutoHop = v end, "Watch.AutoHop")
addInfo(playersPage, "Matches only the exact usernames you add above. There's no reliable way to detect Roblox staff or \"flagged\" accounts from a script, so this can't do that.")


--// EXTRAS: X-Ray, map teleports, death replay, murderer profiler, lead dot, knife predictor, auto-dodge
-- Kept inside one function so it doesn't use up the script's 200-local limit.
xpcall(function()
	local X = Config.Extras
	local Workspace = workspace
	local Debris = game:GetService("Debris")

	local cleanups = {}
	local function onCleanup(f) cleanups[#cleanups + 1] = f end
	track({ Disconnect = function() for _, f in ipairs(cleanups) do pcall(f) end end })

	local function myRoot()
		local c = LP.Character
		return c and c:FindFirstChild("HumanoidRootPart")
	end
	local function myHum()
		local c = LP.Character
		return c and c:FindFirstChildOfClass("Humanoid")
	end

	-- Client-side scratch folder for 3D drawings (trajectory arc, replay ghosts)
	local Draw = Instance.new("Folder")
	Draw.Name = "ForgeDraw"
	Draw.Parent = Workspace
	onCleanup(function() Draw:Destroy() end)

	local rayP = RaycastParams.new()
	rayP.FilterType = Enum.RaycastFilterType.Exclude
	local function setFilter(...)
		local t = { Draw }
		local c = LP.Character
		if c then t[#t + 1] = c end
		for _, inst in ipairs({ ... }) do t[#t + 1] = inst end
		rayP.FilterDescendantsInstances = t
	end

	-- Target velocity tracker (from real position history, more reliable than AssemblyLinearVelocity on other players)
	local hist = setmetatable({}, { __mode = "k" })
	track(RunService.Heartbeat:Connect(function()
		if not (X.AutoThrow or X.Lead) then return end
		local now = os.clock()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then
				local hrp = aliveRoot(plr)
				local h = hist[plr]
				if hrp then
					if not h then h = {} hist[plr] = h end
					h[#h + 1] = { t = now, p = hrp.Position }
					while #h > 0 and now - h[1].t > 0.8 do table.remove(h, 1) end
				elseif h then
					hist[plr] = nil
				end
			end
		end
	end))

	local function sampleAt(h, tt)
		for i = 1, #h do
			if h[i].t >= tt then return h[i] end
		end
		return h[#h]
	end

	-- returns horizontal velocity and whether the target has been moving steadily (not turning / starting / stopping)
	local function getVel(plr)
		local h = hist[plr]
		if not h or #h < 6 then
			local hrp = aliveRoot(plr)
			if hrp then
				local v = hrp.AssemblyLinearVelocity
				return Vector3.new(v.X, 0, v.Z), true
			end
			return Vector3.zero, true
		end
		local a = h[#h]
		local b, c = sampleAt(h, a.t - 0.25), sampleAt(h, a.t - 0.5)
		local dt1, dt0 = a.t - b.t, b.t - c.t
		if dt1 < 0.05 then return Vector3.zero, true end
		local v1 = (a.p - b.p) / dt1
		v1 = Vector3.new(v1.X, 0, v1.Z)
		local stable = true
		if dt0 > 0.05 then
			local v0 = (b.p - c.p) / dt0
			v0 = Vector3.new(v0.X, 0, v0.Z)
			local m1, m0 = v1.Magnitude, v0.Magnitude
			if m1 > 4 and m0 > 4 then
				stable = (v1:Dot(v0) / (m1 * m0)) > 0.8 and math.abs(m1 - m0) < 6
			elseif math.abs(m1 - m0) > 8 then
				stable = false
			end
		end
		return v1, stable
	end

	local function getPing()
		local ok, p = pcall(function() return LP:GetNetworkPing() end)
		if not ok or type(p) ~= "number" then return 0.08 end
		return math.clamp(p, 0, 0.4)
	end

	------------------------------------------------------------------
	-- 1) X-RAY VISION: makes big map parts (walls/floors) see-through, client-side only
	------------------------------------------------------------------
	local xrayOrig = setmetatable({}, { __mode = "k" }) -- part -> original LocalTransparencyModifier
	local xrayToken = 0

	local function xrayEligible(p)
		if not p:IsA("BasePart") or p:IsA("Terrain") then return false end
		if p.Transparency >= 0.95 or p.Size.Magnitude < 7 then return false end
		local m = p:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then return false end
		return true
	end
	local function xrayApply(p)
		if xrayOrig[p] == nil then xrayOrig[p] = p.LocalTransparencyModifier end
		p.LocalTransparencyModifier = X.XRayAlpha
	end
	local function xrayScan()
		xrayToken += 1
		local mine = xrayToken
		task.spawn(function()
			local n = 0
			for _, d in ipairs(Workspace:GetDescendants()) do
				if mine ~= xrayToken or not X.XRay then return end
				if xrayEligible(d) then pcall(xrayApply, d) end
				n += 1
				if n % 400 == 0 then task.wait() end
			end
		end)
	end
	local function xrayRestore()
		xrayToken += 1
		for p, v in pairs(xrayOrig) do
			pcall(function() p.LocalTransparencyModifier = v end)
			xrayOrig[p] = nil
		end
	end
	local function xrayRetint()
		for p in pairs(xrayOrig) do
			pcall(function() p.LocalTransparencyModifier = X.XRayAlpha end)
		end
	end
	onCleanup(xrayRestore)

	track(Workspace.DescendantAdded:Connect(function(d)
		if X.XRay and d:IsA("BasePart") then
			task.defer(function()
				if X.XRay and d.Parent and xrayEligible(d) then pcall(xrayApply, d) end
			end)
		end
	end))

	local xrayOn, xrayShownAlpha, xrayAcc = false, nil, 0
	track(RunService.Heartbeat:Connect(function(dt)
		xrayAcc += dt
		if xrayAcc < 0.4 then return end
		xrayAcc = 0
		if X.XRay and not xrayOn then
			xrayOn, xrayShownAlpha = true, X.XRayAlpha
			xrayScan()
		elseif not X.XRay and xrayOn then
			xrayOn = false
			xrayRestore()
		elseif xrayOn and xrayShownAlpha ~= X.XRayAlpha then
			xrayShownAlpha = X.XRayAlpha
			xrayRetint()
		end
	end))

	------------------------------------------------------------------
	-- 2) MAP TELEPORTS (auto-scans the loaded map + per-map saved spots)
	------------------------------------------------------------------
	local prevCF
	local slots, slotSel = {}, 1

	local function findMap()
		local cc = Workspace:FindFirstChild("CoinContainer", true)
		if cc and cc.Parent and cc.Parent ~= Workspace then return cc.Parent end
		for _, m in ipairs(Workspace:GetChildren()) do
			if m:IsA("Model") and not Players:GetPlayerFromCharacter(m)
				and (m:FindFirstChild("Spawns") or m:FindFirstChild("Spawn")) then
				return m
			end
		end
		return nil
	end

	local function teleportTo(pos, label)
		local hrp = myRoot()
		if not hrp then notify("No character to teleport", THEME.Sub) return end
		prevCF = hrp.CFrame
		hrp.CFrame = CFrame.new(pos)
		hrp.AssemblyLinearVelocity = Vector3.zero
		notify("Teleported: " .. label, THEME.Accent)
	end

	local function collectCandidates(map)
		local list = {}
		for _, d in ipairs(map:GetDescendants()) do
			if d:IsA("BasePart") and d.CanCollide and d.Transparency < 0.9 and d.Size.X >= 3 and d.Size.Z >= 3 then
				list[#list + 1] = { pos = Vector3.new(d.Position.X, d.Position.Y + d.Size.Y / 2 + 3.2, d.Position.Z), part = d }
				if #list >= 2500 then break end
			end
		end
		return list
	end

	local function validSpot(c)
		setFilter()
		local down = Workspace:Raycast(c.pos + Vector3.new(0, 1, 0), Vector3.new(0, -6, 0), rayP)
		if not down or down.Normal.Y < 0.7 then return false end
		if Workspace:Raycast(c.pos, Vector3.new(0, 5, 0), rayP) then return false end
		return true
	end

	local DIRS = {}
	for i = 0, 7 do
		local a = math.rad(i * 45)
		DIRS[i + 1] = Vector3.new(math.cos(a), 0, math.sin(a))
	end
	local function enclosure(pos) -- how many of 8 directions are blocked within 10 studs (higher = more hidden nook)
		setFilter()
		local n = 0
		for _, d in ipairs(DIRS) do
			if Workspace:Raycast(pos + Vector3.new(0, 1, 0), d * 10, rayP) then n += 1 end
		end
		return n
	end

	local function runTeleport(kind)
		local map = findMap()
		if not map then notify("No map found (is a round running?)", THEME.Sub) return end
		local hrp = myRoot()
		if not hrp then return end

		if kind == "spawn" then
			local sp = map:FindFirstChild("Spawns") or map:FindFirstChild("Spawn")
			local parts = {}
			if sp then
				for _, c in ipairs(sp:GetDescendants()) do
					if c:IsA("BasePart") then parts[#parts + 1] = c end
				end
			end
			if #parts == 0 then notify("No spawn points found on " .. map.Name, THEME.Sub) return end
			teleportTo(parts[math.random(#parts)].Position + Vector3.new(0, 4, 0), "spawn (" .. map.Name .. ")")
			return
		end

		local list = collectCandidates(map)
		if #list == 0 then notify("Couldn't read this map's geometry", THEME.Sub) return end
		local mr = Murderer and aliveRoot(Murderer)
		local ref = mr and mr.Position or hrp.Position
		for _, c in ipairs(list) do c.d = (c.pos - ref).Magnitude end

		if kind == "high" then
			table.sort(list, function(a, b) return a.pos.Y > b.pos.Y end)
			for i = 1, math.min(#list, 250) do
				if validSpot(list[i]) then teleportTo(list[i].pos, "high ground (" .. map.Name .. ")") return end
			end
		elseif kind == "far" then
			table.sort(list, function(a, b) return a.d > b.d end)
			for i = 1, math.min(#list, 250) do
				if validSpot(list[i]) then
					teleportTo(list[i].pos, (mr and "farthest from Murderer" or "farthest from you") .. " (" .. map.Name .. ")")
					return
				end
			end
		elseif kind == "hide" then
			for i = #list, 2, -1 do
				local j = math.random(i)
				list[i], list[j] = list[j], list[i]
			end
			local best, bestScore
			for i = 1, math.min(#list, 220) do
				local c = list[i]
				if validSpot(c) then
					local score = enclosure(c.pos) * 8 + math.min(c.d, 150) * 0.25
					if not bestScore or score > bestScore then best, bestScore = c, score end
				end
			end
			if best then teleportTo(best.pos, "hideout (" .. map.Name .. ")") return end
		end
		notify("No suitable spot found", THEME.Sub)
	end

	local function slotKey()
		local m = findMap()
		return (m and m.Name or "?") .. ":" .. slotSel
	end

	------------------------------------------------------------------
	-- 3) DEATH / REPLAY CAMERA (records the last 5s of every player, replays top-down)
	------------------------------------------------------------------
	local REC_SECONDS, REC_HZ = 5, 10
	local rec, recAcc = {}, 0
	local replaying, ghosts, replayLabel = false, {}, nil

	track(RunService.Heartbeat:Connect(function(dt)
		if replaying or not X.DeathCam then return end
		recAcc += dt
		if recAcc < 1 / REC_HZ then return end
		recAcc = 0
		local h = myHum()
		if not h or h.Health <= 0 then return end -- keep the footage from before we died
		local frame = { t = os.clock(), d = {}, role = {} }
		for _, plr in ipairs(Players:GetPlayers()) do
			local hrp = aliveRoot(plr)
			if hrp then
				frame.d[plr] = hrp.CFrame
				frame.role[plr] = RoleCache[plr] or "Innocent"
			end
		end
		rec[#rec + 1] = frame
		while #rec > 1 and rec[#rec].t - rec[1].t > REC_SECONDS do table.remove(rec, 1) end
	end))

	local function stopReplay()
		if not replaying then return end
		replaying = false
		pcall(function() RunService:UnbindFromRenderStep("ForgeReplay") end)
		for _, g in pairs(ghosts) do pcall(function() g:Destroy() end) end
		ghosts = {}
		if replayLabel then pcall(function() replayLabel:Destroy() end) replayLabel = nil end
		local c = Workspace.CurrentCamera
		if c then
			c.CameraType = Enum.CameraType.Custom
			local h = myHum()
			if h then c.CameraSubject = h end
		end
	end
	onCleanup(stopReplay)

	local function startReplay()
		if replaying then return end
		if #rec < 8 then notify("Not enough footage recorded yet", THEME.Sub) return end
		local c0 = Workspace.CurrentCamera
		if not c0 then return end
		local frames = rec
		rec = {}
		replaying = true
		c0.CameraType = Enum.CameraType.Scriptable

		for _, f in ipairs(frames) do
			for plr in pairs(f.d) do
				if not ghosts[plr] then
					local role = f.role[plr]
					local col = (plr == LP) and Color3.new(1, 1, 1) or (ROLE_COLORS[role] or ROLE_COLORS.Innocent)
					local g = Instance.new("Part")
					g.Shape = Enum.PartType.Ball
					g.Size = Vector3.new(3, 3, 3)
					g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow = true, false, false, false, false
					g.Material = Enum.Material.Neon
					g.Color = col
					g.Transparency = 0.15
					g.Parent = Draw
					local bb = Instance.new("BillboardGui")
					bb.Size = UDim2.fromOffset(120, 20)
					bb.StudsOffset = Vector3.new(0, 3, 0)
					bb.AlwaysOnTop = true
					bb.Adornee = g
					bb.Parent = g
					local tl = Instance.new("TextLabel")
					tl.Size = UDim2.fromScale(1, 1)
					tl.BackgroundTransparency = 1
					tl.Text = (plr == LP) and "YOU" or plr.DisplayName
					tl.TextColor3 = col
					tl.Font = Enum.Font.GothamBold
					tl.TextSize = 13
					tl.TextStrokeTransparency = 0.4
					tl.Parent = bb
					if plr == LP or role == "Murderer" then
						local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
						a0.Position, a1.Position = Vector3.new(0, 1, 0), Vector3.new(0, -1, 0)
						a0.Parent, a1.Parent = g, g
						local tr = Instance.new("Trail")
						tr.Attachment0, tr.Attachment1 = a0, a1
						tr.Lifetime = 1.5
						tr.Color = ColorSequence.new(col)
						tr.Transparency = NumberSequence.new(0.2, 1)
						tr.LightEmission = 1
						tr.Parent = g
					end
					ghosts[plr] = g
				end
			end
		end

		replayLabel = new("TextButton", {
			Text = "REPLAY  -  last 5s  (tap to skip)", Font = Enum.Font.GothamBold, TextSize = 14,
			TextColor3 = THEME.Text, BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.25,
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 70),
			Size = UDim2.fromOffset(280, 30), AutoButtonColor = false, ZIndex = 50,
		}, Gui)
		corner(replayLabel, 8)
		replayLabel.Activated:Connect(stopReplay)

		local t0 = frames[1].t
		local duration = frames[#frames].t - t0
		local elapsed, loops, focus = 0, 2, nil

		RunService:BindToRenderStep("ForgeReplay", Enum.RenderPriority.Camera.Value + 2, function(dt)
			elapsed += dt
			if elapsed > duration + 0.5 then
				loops -= 1
				if loops <= 0 then stopReplay() return end
				elapsed = 0
			end
			local t = math.min(elapsed, duration)
			local i = 1
			while i < #frames - 1 and frames[i + 1].t - t0 < t do i += 1 end
			local f1, f2 = frames[i], frames[i + 1]
			local span = f2.t - f1.t
			local a = span > 0 and math.clamp((t - (f1.t - t0)) / span, 0, 1) or 0

			local myPos, killerPos
			for plr, g in pairs(ghosts) do
				local c1, c2 = f1.d[plr], f2.d[plr]
				local cf = c1 and (c2 and c1:Lerp(c2, a) or c1) or c2
				if cf then
					g.CFrame = cf
					g.Transparency = 0.15
					if plr == LP then myPos = cf.Position end
					if plr ~= LP and f1.role[plr] == "Murderer" then killerPos = cf.Position end
				else
					g.Transparency = 1
				end
			end

			local target, sep = myPos or killerPos, 0
			if myPos and killerPos then
				target = (myPos + killerPos) / 2
				sep = (myPos - killerPos).Magnitude
			end
			if not target then return end
			focus = focus and focus:Lerp(target, 1 - math.exp(-6 * dt)) or target
			local height = 45 + sep * 0.6
			local yaw = elapsed * 0.35
			local off = Vector3.new(math.sin(yaw) * height * 0.3, height, math.cos(yaw) * height * 0.3)
			local cam = Workspace.CurrentCamera
			if cam then
				cam.CameraType = Enum.CameraType.Scriptable
				cam.CFrame = CFrame.lookAt(focus + off, focus)
			end
		end)
	end

	local diedConn
	local function hookChar(ch)
		local hum = ch:WaitForChild("Humanoid", 10)
		if not hum then return end
		if diedConn then diedConn:Disconnect() end
		diedConn = hum.Died:Connect(function()
			if X.DeathCam then task.delay(0.1, startReplay) end
		end)
	end
	if LP.Character then task.spawn(hookChar, LP.Character) end
	track(LP.CharacterAdded:Connect(function(ch)
		stopReplay()
		rec = {}
		hookChar(ch)
	end))
	onCleanup(function() if diedConn then diedConn:Disconnect() end end)

	------------------------------------------------------------------
	-- 4) MURDERER PLAYSTYLE PROFILER
	------------------------------------------------------------------
	local prof = { plr = nil, samples = {}, throws = {}, acc = 0, lastClass = nil, lastAlert = 0 }

	track(RunService.Heartbeat:Connect(function(dt)
		if not X.Profiler then return end
		prof.acc += dt
		if prof.acc < 0.25 then return end
		prof.acc = 0

		local m = Murderer
		if m ~= prof.plr then
			prof.plr, prof.samples, prof.throws, prof.lastClass = m, {}, {}, nil
		end
		if not m then return end
		local hrp = aliveRoot(m)
		if not hrp then return end

		local now = os.clock()
		local v = hrp.AssemblyLinearVelocity
		local nd = math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= m then
				local r = aliveRoot(p)
				if r then nd = math.min(nd, (r.Position - hrp.Position).Magnitude) end
			end
		end
		prof.samples[#prof.samples + 1] = { t = now, speed = Vector3.new(v.X, 0, v.Z).Magnitude, near = nd }
		while #prof.samples > 0 and now - prof.samples[1].t > 25 do table.remove(prof.samples, 1) end
		while #prof.throws > 0 and now - prof.throws[1] > 25 do table.remove(prof.throws, 1) end
		if #prof.samples < 40 then return end -- need roughly 10s of data first

		local still, sum, closing, n = 0, 0, 0, #prof.samples
		for i, s in ipairs(prof.samples) do
			sum += s.speed
			if s.speed < 2 then still += 1 end
			if i > 1 and s.near < prof.samples[i - 1].near and s.speed > 8 then closing += 1 end
		end
		local avg, stillR, closeR = sum / n, still / n, closing / n

		local class
		if #prof.throws >= 2 then class = "Knife Thrower"
		elseif stillR > 0.5 then class = "Camper"
		elseif avg > 13 and closeR > 0.35 then class = "Aggressive Rusher"
		else class = "Roamer" end

		if class ~= prof.lastClass and now - prof.lastAlert > 12 then
			prof.lastClass, prof.lastAlert = class, now
			notify(m.DisplayName .. ": " .. class, ROLE_COLORS.Murderer)
			chatSay("[Forge] Murderer profile - " .. m.DisplayName .. " looks like a " .. class, ROLE_COLORS.Murderer)
		end
	end))

	------------------------------------------------------------------
	-- 5) SHERIFF LEAD INDICATOR (dot ahead of the Murderer's velocity)
	------------------------------------------------------------------
	local leadLine = new("Frame", {
		Name = "ForgeLeadLine", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 2),
		BackgroundColor3 = Color3.fromRGB(255, 90, 90), BackgroundTransparency = 0.4, BorderSizePixel = 0,
		Visible = false, ZIndex = 5,
	}, Gui)
	local leadDot = new("Frame", {
		Name = "ForgeLead", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.fromRGB(255, 60, 60), BorderSizePixel = 0, Visible = false, ZIndex = 6,
	}, Gui)
	corner(leadDot, 6)
	stroke(leadDot, Color3.new(1, 1, 1), 0.1, 1.5)

	track(RunService.RenderStepped:Connect(function()
		local show = false
		local m = Murderer
		local cam = Workspace.CurrentCamera
		if X.Lead and m and cam and holdingGun() then
			local hrp = aliveRoot(m)
			if hrp then
				local v = getVel(m)
				local dist = (hrp.Position - cam.CFrame.Position).Magnitude
				local t = X.LeadTime + dist / 300 -- base lead + rough bullet flight time
				local leadPos = hrp.Position + Vector3.new(v.X, 0, v.Z) * t
				local a, onA = cam:WorldToViewportPoint(hrp.Position)
				local b, onB = cam:WorldToViewportPoint(leadPos)
				if onB and b.Z > 0 then
					show = true
					leadDot.Position = UDim2.fromOffset(b.X, b.Y)
					if onA then
						local d = Vector2.new(b.X - a.X, b.Y - a.Y)
						leadLine.Size = UDim2.fromOffset(d.Magnitude, 2)
						leadLine.Position = UDim2.fromOffset(a.X + d.X / 2, a.Y + d.Y / 2)
						leadLine.Rotation = math.deg(math.atan2(d.Y, d.X))
						leadLine.Visible = d.Magnitude > 4
					else
						leadLine.Visible = false
					end
				end
			end
		end
		leadDot.Visible = show
		if not show then leadLine.Visible = false end
	end))

	------------------------------------------------------------------
	-- 6 + 7) KNIFE TRAJECTORY PREDICTOR + AUTO-DODGE
	-- Detection is heuristic: any moving part/model with "knife" in its name that is not held by a player.
	------------------------------------------------------------------
	local knives = {}
	local STEP = 0.04
	local HIT_RADIUS = 3.0
	local OFFS = { 0, 1.6, -1.6 }
	local pool, marker = {}, nil
	local dodgeUntil = 0
	local knifeSpeedEst, knifeGravEst = nil, nil -- learned from your own thrown knives

	local function heldByPlayer(part)
		local tool = part:FindFirstAncestorOfClass("Tool")
		if tool then
			local par = tool.Parent
			if par and (par:IsA("Backpack") or par:FindFirstChildOfClass("Humanoid")) then return true end
		end
		local m = part:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then return true end
		if part:FindFirstAncestorOfClass("Backpack") then return true end
		return false
	end

	local function registerKnife(inst, kind)
		if not inst.Parent then return end
		local part = inst:IsA("BasePart") and inst
			or (inst:IsA("Model") and (inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)))
		if not part or knives[part] or heldByPlayer(part) then return end
		local nearest, nd = nil, math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if r then
				local d = (r.Position - part.Position).Magnitude
				if d < nd then nd, nearest = d, p end
			end
		end
		knives[part] = {
			inst = inst, part = part, kind = kind or "knife", pos = part.Position, vel = Vector3.zero, accY = 0,
			born = os.clock(), thrower = nearest, mine = (nearest == LP),
			hasPrev = false, confirmed = false, warned = false, slowSince = nil,
		}
	end

	local function projectileKind(name)
		name = string.lower(name)
		if string.find(name, "knife", 1, true) then return "knife" end
		if string.find(name, "bullet", 1, true) then return "bullet" end
		return nil
	end

	track(Workspace.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") or d:IsA("Model") then
			local kind = projectileKind(d.Name)
			if kind then task.defer(registerKnife, d, kind) end
		end
	end))

	local function ensurePool()
		if #pool > 0 then return end
		for i = 1, 40 do
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material = Enum.Material.Neon
			p.Size = Vector3.new(0.2, 0.2, 1)
			p.Transparency = 1
			p.Parent = Draw
			pool[i] = p
		end
		marker = Instance.new("Part")
		marker.Shape = Enum.PartType.Ball
		marker.Size = Vector3.new(1.6, 1.6, 1.6)
		marker.Anchored, marker.CanCollide, marker.CanQuery, marker.CanTouch, marker.CastShadow = true, false, false, false, false
		marker.Material = Enum.Material.Neon
		marker.Transparency = 1
		marker.Parent = Draw
	end

	local function hidePath()
		for _, p in ipairs(pool) do p.Transparency = 1 end
		if marker then marker.Transparency = 1 end
	end

	local function drawPath(points, hit, danger)
		ensurePool()
		local col = danger and Color3.fromRGB(255, 50, 50) or THEME.Accent
		local n = #points
		for i = 1, #pool do
			local seg = pool[i]
			if i < n then
				local a, b = points[i], points[i + 1]
				local len = (b - a).Magnitude
				if len > 0.01 then
					seg.Size = Vector3.new(0.2, 0.2, len)
					seg.CFrame = CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2)
					seg.Color = col
					seg.Transparency = 0.1 + 0.6 * (i / n)
				else
					seg.Transparency = 1
				end
			else
				seg.Transparency = 1
			end
		end
		if hit then
			marker.Position = hit
			marker.Color = col
			marker.Transparency = 0.2
		else
			marker.Transparency = 1
		end
	end

	local function simulate(k)
		local filter = { k.inst }
		if k.thrower and k.thrower.Character then filter[#filter + 1] = k.thrower.Character end
		setFilter(table.unpack(filter))
		local g = (k.accY < -Workspace.Gravity * 0.5) and k.accY or 0 -- only arc if it really is falling
		local pts, p, v, hit = { k.pos }, k.pos, k.vel, nil
		for _ = 1, 39 do
			local np = p + v * STEP + Vector3.new(0, 0.5 * g * STEP * STEP, 0)
			local res = Workspace:Raycast(p, np - p, rayP)
			if res then
				pts[#pts + 1] = res.Position
				hit = res.Position
				break
			end
			pts[#pts + 1] = np
			v = v + Vector3.new(0, g * STEP, 0)
			p = np
		end
		return pts, hit
	end

	local function threatOf(points)
		local hrp = myRoot()
		if not hrp then return math.huge, nil end
		local c = hrp.Position
		local best, bestT = math.huge, nil
		for i = 1, #points - 1 do
			local a, b = points[i], points[i + 1]
			local ab = b - a
			local len2 = ab:Dot(ab)
			for _, off in ipairs(OFFS) do
				local pt = c + Vector3.new(0, off, 0)
				local t = len2 > 0 and math.clamp((pt - a):Dot(ab) / len2, 0, 1) or 0
				local d = (a + ab * t - pt).Magnitude
				if d < best then best, bestT = d, (i - 1 + t) * STEP end
			end
		end
		return best, bestT
	end

	local function chime()
		if not X.Chime then return end
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/electronicpingshort.wav"
		s.Volume = 1.2
		s.Parent = Gui
		s:Play()
		Debris:AddItem(s, 2)
	end

	local function dash(move, jump)
		local hum = myHum()
		if not hum or hum.Health <= 0 then return end
		task.spawn(function()
			if jump then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
			if move then
				local t0 = os.clock()
				while os.clock() - t0 < 0.22 do
					local r = myRoot()
					if not r then break end
					r.AssemblyLinearVelocity = Vector3.new(move.X * 46, r.AssemblyLinearVelocity.Y, move.Z * 46)
					RunService.Heartbeat:Wait()
				end
			end
		end)
	end

	local function pickMove(dir, mode) -- dir = incoming horizontal direction (unit vector)
		local hrp = myRoot()
		if not hrp then return nil, false end
		setFilter()
		local function clear(d) return not Workspace:Raycast(hrp.Position, d * 7, rayP) end
		local right = Vector3.new(-dir.Z, 0, dir.X)
		local move, jump = nil, false
		if mode == "Jump" then
			jump = true
		elseif mode == "Back" then
			move = dir -- away from the shooter
		else -- Smart / Sidestep
			if clear(right) then move = right
			elseif clear(-right) then move = -right
			end
			if mode == "Smart" then jump = true end
		end
		return move, jump
	end

	local function doDodge(k)
		local hrp, hum = myRoot(), myHum()
		if not hrp or not hum or hum.Health <= 0 then return end
		dodgeUntil = os.clock() + 0.9
		local dir = Vector3.new(k.vel.X, 0, k.vel.Z)
		if dir.Magnitude < 0.1 then return end
		local move, jump = pickMove(dir.Unit, X.DodgeMode)
		dash(move, jump)
		notify("Dodged incoming " .. (k.kind == "bullet" and "bullet" or "knife"), Color3.fromRGB(255, 200, 60))
	end

	-- Evade when the Sheriff is holding the gun and facing you with a clear line of sight (jinks left/right)
	local aimedUntil, aimedSide, aimAcc = 0, 1, 0
	track(RunService.Heartbeat:Connect(function(dt)
		if not X.EvadeAim then return end
		aimAcc += dt
		if aimAcc < 0.1 then return end
		aimAcc = 0
		local sh = RoleNames.Sheriff
		if not sh or sh == LP then return end
		local sc = sh.Character
		if not sc or not sc:FindFirstChild("Gun") then return end
		local shr, me, hum = aliveRoot(sh), myRoot(), myHum()
		if not shr or not me or not hum or hum.Health <= 0 then return end
		local to = me.Position - shr.Position
		local dist = to.Magnitude
		if dist > 150 or dist < 3 then return end
		local flat = Vector3.new(to.X, 0, to.Z)
		local look = shr.CFrame.LookVector
		local fl = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.1 or fl.Magnitude < 0.1 then return end
		local angle = math.deg(math.acos(math.clamp(flat.Unit:Dot(fl.Unit), -1, 1)))
		if angle > X.AimAngle then return end
		setFilter(sc)
		if Workspace:Raycast(shr.Position, to, rayP) then return end -- wall in the way
		local now = os.clock()
		if now < aimedUntil then return end
		aimedUntil = now + 0.35
		aimedSide = -aimedSide
		local right = Vector3.new(-flat.Unit.Z, 0, flat.Unit.X) * aimedSide
		setFilter()
		local move = right
		if Workspace:Raycast(me.Position, right * 7, rayP) then move = -right end
		dash(move, math.random() < 0.3)
	end))

	-- Auto-throw: leads the target (intercept maths), needs a clear line of sight, then fires the knife's throw remote
	local function intercept(origin, tpos, tvel, speed)
		local rel = tpos - origin
		local a = tvel:Dot(tvel) - speed * speed
		local b = 2 * rel:Dot(tvel)
		local c = rel:Dot(rel)
		local t
		if math.abs(a) < 1e-3 then
			if math.abs(b) > 1e-6 then t = -c / b end
		else
			local disc = b * b - 4 * a * c
			if disc >= 0 then
				local sq = math.sqrt(disc)
				local t1, t2 = (-b - sq) / (2 * a), (-b + sq) / (2 * a)
				if t1 > 0 and t2 > 0 then t = math.min(t1, t2)
				elseif t1 > 0 then t = t1
				elseif t2 > 0 then t = t2 end
			end
		end
		if not t or t <= 0 or t > 3 then t = rel.Magnitude / speed end
		return tpos + tvel * t, t
	end

	local function findThrowRemote(knife)
		for _, d in ipairs(knife:GetDescendants()) do
			if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and string.find(string.lower(d.Name), "throw", 1, true) then
				return d
			end
		end
		return nil
	end

	local function fireThrow(knife, origin, aim)
		local remote = findThrowRemote(knife)
		if not remote then return false end
		return (pcall(function()
			if remote:IsA("RemoteEvent") then
				remote:FireServer(CFrame.new(origin), CFrame.new(aim))
			else
				task.spawn(function() pcall(function() remote:InvokeServer(CFrame.new(origin), CFrame.new(aim)) end) end)
			end
		end))
	end

	local function handPos()
		local c = LP.Character
		local h = c and (c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm") or c:FindFirstChild("HumanoidRootPart"))
		return h and h.Position
	end

	local nextThrow, throwAcc, lastThrowWarn = 0, 0, 0
	local leadGain, pending = 1, nil

	track(RunService.Heartbeat:Connect(function(dt)
		if not X.AutoThrow then return end
		throwAcc += dt
		if throwAcc < 0.05 then return end
		throwAcc = 0
		local now = os.clock()
		if now < nextThrow then return end
		local char = LP.Character
		local knife = char and char:FindFirstChild("Knife")
		local me, hum = myRoot(), myHum()
		if not knife or not me or not hum or hum.Health <= 0 then return end
		for _, k in pairs(knives) do
			if k.mine and k.confirmed then return end -- my last knife is still in the air
		end

		local origin = handPos()
		if not origin then return end
		local speed = math.clamp(knifeSpeedEst or X.KnifeSpeed, 30, 400)
		local ping = getPing() * X.PingComp

		local best, bestD, bestAim, bestT, bestV
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then
				local hrp = aliveRoot(plr)
				if hrp then
					local d = (hrp.Position - origin).Magnitude
					if d <= X.ThrowRange and (not bestD or d < bestD) then
						local th = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
						local airborne = th and th.FloorMaterial == Enum.Material.Air
						local v, stable = getVel(plr)
						if not airborne and (stable or not X.ThrowStable or d < 25) then
							-- our view of the target is ~ping old, so push it forward before leading the flight time
							local tpos = hrp.Position + v * ping
							local aim, t = intercept(origin, tpos, v * leadGain, speed)
							if knifeGravEst and knifeGravEst < 0 then
								aim = aim + Vector3.new(0, 0.5 * -knifeGravEst * t * t, 0) -- compensate knife drop
							end
							if t <= 1.2 then
								setFilter(plr.Character)
								if not Workspace:Raycast(origin, aim - origin, rayP) then
									best, bestD, bestAim, bestT, bestV = plr, d, aim, t, v
								end
							end
						end
					end
				end
			end
		end
		if not best then return end -- nobody hittable right now: keep the knife

		nextThrow = now + X.ThrowCooldown
		if not findThrowRemote(knife) then
			if now - lastThrowWarn > 10 then
				lastThrowWarn = now
				notify("Couldn't find the knife's throw remote", THEME.Sub)
			end
			return
		end
		if fireThrow(knife, origin, bestAim) then
			pending = { plr = best, t0 = now, flight = bestT, dir = bestV }
			notify("Knife thrown at " .. best.DisplayName, ROLE_COLORS.Murderer)
		end
	end))

	-- Self-correcting lead: after each throw, see whether the knife passed ahead of or behind the target and adjust
	track(RunService.Heartbeat:Connect(function()
		local pt = pending
		if not pt then return end
		local now = os.clock()
		local troot = aliveRoot(pt.plr)
		local kp
		for _, k in pairs(knives) do
			if k.mine and k.confirmed and k.kind == "knife" then kp = k.pos break end
		end
		if kp and troot then
			local err = Vector3.new(kp.X - troot.Position.X, 0, kp.Z - troot.Position.Z)
			local d = err.Magnitude
			if not pt.minD or d < pt.minD then
				pt.minD = d
				pt.minE = pt.dir.Magnitude > 0.1 and err:Dot(pt.dir.Unit) or 0
			end
		end
		if (not kp and now - pt.t0 > 0.15) or now - pt.t0 > pt.flight + 0.6 then
			pending = nil
			if pt.minD and pt.minD < 14 and pt.dir.Magnitude > 4 then
				local D = pt.dir.Magnitude * pt.flight
				local ratio = math.clamp(pt.minE / math.max(D, 1), -0.5, 0.5)
				leadGain = math.clamp(leadGain * (1 - ratio * 0.5), 0.5, 1.6) -- knife ahead of target => lead less
			end
		end
	end))

	------------------------------------------------------------------
	-- 5) SERVER TIME ELAPSED TRACKER (round HUD)
	--    * ROUND  : time since the current round started (first frame a Murderer exists)
	--    * LEFT   : the game's own countdown, read from its Timer label when one can be found
	--    * SERVER : how long this server has been running (workspace.DistributedGameTime)
	--    Colours shift amber / red as the round clock runs low, with an optional toast.
	------------------------------------------------------------------
	local RT = { roundStart = nil, lastM = nil, missing = 0, acc = 0, warned = false, urgent = false, last = nil }

	local function fmtClock(sec)
		sec = math.max(0, math.floor(sec + 0.5))
		local h, m, s = math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60
		if h > 0 then return string.format("%d:%02d:%02d", h, m, s) end
		return string.format("%d:%02d", m, s)
	end

	-- Best effort: MM2 shows its countdown in a TextLabel named "Timer" under PlayerGui.MainGUI.
	-- Returns remaining seconds or nil. Cached so we don't search the whole GUI every tick.
	local timerLabel, nextTimerScan = nil, 0
	local function readGameTimer()
		if not (timerLabel and timerLabel.Parent) then
			timerLabel = nil
			if os.clock() < nextTimerScan then return nil end
			nextTimerScan = os.clock() + 2
			pcall(function()
				local pg = LP:FindFirstChildOfClass("PlayerGui")
				local main = pg and pg:FindFirstChild("MainGUI")
				local t = main and main:FindFirstChild("Timer", true)
				if t and t:IsA("TextLabel") then timerLabel = t end
			end)
			if not timerLabel then return nil end
		end
		local txt = timerLabel.Text or ""
		local m, s = txt:match("(%d+):(%d+)")
		if m then return tonumber(m) * 60 + tonumber(s) end
		local only = txt:match("^%s*(%d+)%s*$")
		return only and tonumber(only) or nil
	end

	local RTHud = new("Frame", {
		Name = "ForgeRoundTimer", Size = UDim2.fromOffset(150, 74), AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 80), BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.2,
		Visible = false, ZIndex = 10, BorderSizePixel = 0,
	}, Gui)
	corner(RTHud, 10)
	local rtStroke = stroke(RTHud, THEME.Accent, 0.35, 1.5)
	onTheme(function() rtStroke.Color = THEME.Accent end)
	new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, RTHud)
	new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, RTHud)
	local function rtRow(order)
		return new("TextLabel", {
			LayoutOrder = order, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, RichText = true,
			Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Text, TextXAlignment = Enum.TextXAlignment.Left,
			Text = "", ZIndex = 11,
		}, RTHud)
	end
	local rtRound, rtLeft, rtServer = rtRow(1), rtRow(2), rtRow(3)
	makeDraggable(RTHud, RTHud)

	local function rtLine(label, value, color)
		return string.format('<font color="rgb(140,140,148)">%s</font>  <font color="rgb(%d,%d,%d)">%s</font>',
			label, math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255), value)
	end

	local function updateRoundTimer(step)
		if not X.RoundTimer then
			RTHud.Visible = false
			return
		end
		RTHud.Visible = true

		-- Round start / end detection from the role scan
		local m = RoleNames.Murderer
		if m then
			RT.missing = 0
			if m ~= RT.lastM or not RT.roundStart then
				RT.lastM, RT.roundStart = m, os.clock()
				RT.warned, RT.urgent = false, false
			end
		else
			RT.missing += step
			if RT.missing > 3 then RT.roundStart, RT.lastM = nil, nil end
		end

		local now = os.clock()
		local left = readGameTimer()
		local base = THEME.Text

		-- ROUND (elapsed)
		if RT.roundStart then
			rtRound.Text = rtLine("ROUND", fmtClock(now - RT.roundStart), base)
		else
			rtRound.Text = rtLine("ROUND", "waiting", THEME.Sub)
		end

		-- LEFT (game countdown) with warning colours
		if left then
			local col = base
			if left <= 10 then col = Color3.fromRGB(255, 70, 70)
			elseif left <= X.TimerWarn then col = Color3.fromRGB(255, 190, 60) end
			rtLeft.Text = rtLine("LEFT ", fmtClock(left), col)
			rtStroke.Color = (col == base) and THEME.Accent or col

			if X.TimerAlert and RT.roundStart then
				if left <= 10 and not RT.urgent then
					RT.urgent, RT.warned = true, true
					notify("Round ends in " .. math.floor(left) .. "s - expect a rush", Color3.fromRGB(255, 70, 70))
				elseif left <= X.TimerWarn and left > 10 and not RT.warned then
					RT.warned = true
					notify("Round ends in " .. math.floor(left) .. "s", Color3.fromRGB(255, 190, 60))
				end
			end
			if left > X.TimerWarn then RT.warned, RT.urgent = false, false end -- new countdown (next round)
		else
			rtLeft.Text = rtLine("LEFT ", "n/a", THEME.Sub)
			rtStroke.Color = THEME.Accent
		end

		-- SERVER uptime
		rtServer.Visible = X.TimerServer
		RTHud.Size = UDim2.fromOffset(150, X.TimerServer and 74 or 56)
		if X.TimerServer then
			rtServer.Text = rtLine("SERVER", fmtClock(workspace.DistributedGameTime), base)
		end
	end

	track(RunService.Heartbeat:Connect(function(dt)
		RT.acc += dt
		if RT.acc < 0.2 then return end
		local step = RT.acc
		RT.acc = 0
		local ok, err = pcall(updateRoundTimer, step)
		if not ok and err ~= RT.last then
			RT.last = err
			warn("[Forge MM2] round timer error:", err)
		end
	end))

	------------------------------------------------------------------
	-- Round Timer (from YARHM Hub): reads the game's own RoundTimerPart "Time" attribute
	------------------------------------------------------------------
	local function secondsToMinutes(seconds)
		if type(seconds) ~= "number" or seconds < 0 then return "" end
		return string.format("%dm %ds", math.floor(seconds / 60), math.floor(seconds % 60))
	end
	local GClock = new("TextLabel", {
		Name = "ForgeGameClock", BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.15),
		Size = UDim2.fromOffset(200, 35), Font = Enum.Font.Montserrat, Text = "", Visible = false, ZIndex = 10,
	}, Gui)
	new("UIStroke", { Thickness = 1.5, Color = Color3.new(0, 0, 0), Transparency = 0.3 }, GClock)
	local gcAcc = 0
	track(RunService.Heartbeat:Connect(function(dt)
		if not X.GameClock then
			GClock.Visible = false
			return
		end
		gcAcc += dt
		if gcAcc < 0.5 and GClock.Visible then return end
		gcAcc = 0
		local part = workspace:FindFirstChild("RoundTimerPart")
		local t = part and part:GetAttribute("Time")
		GClock.Text = secondsToMinutes(t)
		GClock.Visible = GClock.Text ~= ""
	end))

	------------------------------------------------------------------
	-- UI: Extras tab
	------------------------------------------------------------------
	local extraPage = makePage("Extras", 10)

	addSection(extraPage, "Server time elapsed tracker")
	addToggle(extraPage, "Round Timer (Game Clock)", X.GameClock, function(v) X.GameClock = v end, "Extras.GameClock")
	addToggle(extraPage, "Show Round Timer HUD", X.RoundTimer, function(v) X.RoundTimer = v end, "Extras.RoundTimer")
	addToggle(extraPage, "Show Server Uptime", X.TimerServer, function(v) X.TimerServer = v end, "Extras.TimerServer")
	addToggle(extraPage, "Low-Time Alerts", X.TimerAlert, function(v) X.TimerAlert = v end, "Extras.TimerAlert")
	addSlider(extraPage, "Warn When Time Left (sec)", 10, 90, X.TimerWarn, 5, function(v) X.TimerWarn = v end, "Extras.TimerWarn")
	addInfo(extraPage, "Draggable HUD: ROUND = time since the round started, LEFT = the game's own countdown (turns amber then red as it runs out; shows n/a if the game's timer label can't be found), SERVER = how long this server has been up. A toast fires at your warn time and again at 10s, when players tend to rush.")

	addSection(extraPage, "X-Ray vision")
	addToggle(extraPage, "X-Ray Walls", X.XRay, function(v) X.XRay = v end, "Extras.XRay")
	addSlider(extraPage, "Wall Transparency", 0.3, 0.95, X.XRayAlpha, 0.05, function(v) X.XRayAlpha = v end, "Extras.XRayAlpha")
	addInfo(extraPage, "Makes big map parts see-through (client-side only) so players and coins show through walls without ESP outlines. Turning it off restores everything.")

	addSection(extraPage, "Map teleports")
	addButton(extraPage, "TP: Highest Ground", function() runTeleport("high") end)
	addButton(extraPage, "TP: Hideout (enclosed nook, far from Murderer)", function() runTeleport("hide") end)
	addButton(extraPage, "TP: Farthest From Murderer", function() runTeleport("far") end)
	addButton(extraPage, "TP: Random Spawn", function() runTeleport("spawn") end)
	addButton(extraPage, "TP: Back To Previous Spot", function()
		local hrp = myRoot()
		if hrp and prevCF then
			local here = hrp.CFrame
			hrp.CFrame = prevCF
			prevCF = here
		else
			notify("No previous spot", THEME.Sub)
		end
	end)
	addCycle(extraPage, "Saved Spot Slot", { "1", "2", "3" }, "1", function(v) slotSel = tonumber(v) or 1 end)
	addButton(extraPage, "Save My Position As Spot (this map)", function()
		local hrp = myRoot()
		if not hrp then return end
		slots[slotKey()] = hrp.Position
		notify("Saved spot " .. slotSel, THEME.Accent)
	end)
	addButton(extraPage, "TP To Saved Spot (this map)", function()
		local p = slots[slotKey()]
		if p then teleportTo(p, "saved spot " .. slotSel) else notify("Nothing saved in this slot", THEME.Sub) end
	end)
	addInfo(extraPage, "Spots are found by scanning the loaded map, so they work on every map. I don't have verified hand-picked coordinates for each MM2 map, so save your own favourites with the slots above (remembered per map until you rejoin).")

	addSection(extraPage, "Death replay camera")
	addToggle(extraPage, "Replay Camera On Death", X.DeathCam, function(v)
		X.DeathCam = v
		if not v then rec = {} end
	end, "Extras.DeathCam")
	addButton(extraPage, "Replay Last 5s Now", function() startReplay() end)
	addInfo(extraPage, "Records everyone's movement while enabled. When you die it plays the last 5 seconds from a top-down orbit (white = you, red = Murderer). Tap the banner to skip.")

	addSection(extraPage, "Tactical intel")
	addToggle(extraPage, "Murderer Playstyle Profiler", X.Profiler, function(v) X.Profiler = v end, "Extras.Profiler")
	addInfo(extraPage, "After ~10s of data it labels the Murderer (Camper / Knife Thrower / Aggressive Rusher / Roamer) and posts it to your local chat.")
	addToggle(extraPage, "Sheriff Lead Indicator", X.Lead, function(v) X.Lead = v end, "Extras.Lead")
	addSlider(extraPage, "Lead Time (sec)", 0.05, 0.6, X.LeadTime, 0.05, function(v) X.LeadTime = v end, "Extras.LeadTime")
	addInfo(extraPage, "While holding the Gun, draws a dot where the Murderer will be based on their current velocity. Aim at the dot.")

	addSection(extraPage, "Knife defence")
	addToggle(extraPage, "Knife Trajectory + Warning", X.KnifePath, function(v) X.KnifePath = v end, "Extras.KnifePath")
	addToggle(extraPage, "Warning Chime", X.Chime, function(v) X.Chime = v end, "Extras.Chime")
	addToggle(extraPage, "Auto-Dodge Knives", X.AutoDodge, function(v) X.AutoDodge = v end, "Extras.AutoDodge")
	addCycle(extraPage, "Dodge Style", { "Smart", "Sidestep", "Jump", "Back" }, X.DodgeMode, function(v) X.DodgeMode = v end, "Extras.DodgeMode")
	addSlider(extraPage, "Dodge Window (sec)", 0.15, 0.8, X.DodgeWindow, 0.05, function(v) X.DodgeWindow = v end, "Extras.DodgeWindow")
	addInfo(extraPage, "Spots thrown knives by name + speed, draws their predicted path (red = heading at you) and dodges when the path crosses your body. Detection is heuristic and may need tuning if MM2 changes how knives are thrown.")

	addToggle(extraPage, "Auto-Dodge Bullets", X.DodgeBullets, function(v) X.DodgeBullets = v end, "Extras.DodgeBullets")
	addToggle(extraPage, "Evade When Sheriff Aims At You", X.EvadeAim, function(v) X.EvadeAim = v end, "Extras.EvadeAim")
	addSlider(extraPage, "Aim Detection Angle (deg)", 3, 20, X.AimAngle, 1, function(v) X.AimAngle = v end, "Extras.AimAngle")
	addInfo(extraPage, "Bullets are caught the same way as knives (moving parts named 'bullet'). If the gun is instant-hit there is nothing to see in flight, so 'Evade When Sheriff Aims At You' jinks left/right while the Sheriff faces you with a clear line of sight. Both are heuristics.")

	addSection(extraPage, "Auto knife throw (Murderer)")
	addToggle(extraPage, "Auto-Throw Knife (predicted aim)", X.AutoThrow, function(v) X.AutoThrow = v end, "Extras.AutoThrow")
	addSlider(extraPage, "Throw Range (studs)", 20, 200, X.ThrowRange, 5, function(v) X.ThrowRange = v end, "Extras.ThrowRange")
	addSlider(extraPage, "Throw Cooldown (sec)", 0.5, 5, X.ThrowCooldown, 0.1, function(v) X.ThrowCooldown = v end, "Extras.ThrowCooldown")
	addSlider(extraPage, "Knife Speed Fallback", 40, 250, X.KnifeSpeed, 5, function(v) X.KnifeSpeed = v end, "Extras.KnifeSpeed")
	addToggle(extraPage, "Only Throw At Steady Targets", X.ThrowStable, function(v) X.ThrowStable = v end, "Extras.ThrowStable")
	addSlider(extraPage, "Latency Compensation", 0, 2, X.PingComp, 0.1, function(v) X.PingComp = v end, "Extras.PingComp")
	addInfo(extraPage, "Hold the Knife. Throws only when a target is in range, on the ground, in a clear line of sight and moving steadily (close targets always count). Aim = their real position (latency-corrected) led by the knife's flight time, plus drop compensation. It also learns from each throw whether it passed ahead of or behind the target and corrects its lead automatically. Raise 'Latency Compensation' if it keeps missing behind targets, lower it if it leads too far.")
end, function(e) warn("[Forge MM2] Extras error: " .. tostring(e)) end)

------------------------------------------------------------------------
-- FOXNAME EXTRAS: features of the Foxname MM2 script that this script did not have yet.
-- New tabs: Farm, Teleports, Radio, Crosshair. More controls were added to ESP, Combat and Move.
-- Everything is polled from Config.Fox so saved configs and the SILO hub drive it the same way.
------------------------------------------------------------------------
xpcall(function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local SoundService = game:GetService("SoundService")

	local DEFAULTS = {
		Farm = false, FarmSpeed = 28, FarmMode = "Tween", FarmEnd = false, FarmEndMode = "Reset Character",
		HopLow = false, HopLowN = 6, HopTimer = false, HopMinutes = 30,
		BlackScreen = false, No3D = false, Prestige = false, Claim = false,
		MapVote = false, VoteBoard = "1", TPPlayer = "",
		RadioId = "", RadioMode = "Server (FE)", RadioVol = 50, RadioLoop = false, RadioMute = false,
		Fly = false, FlySpeed = 60, Glitch = false, GlitchPower = 20, Invis = false,
		FOVOn = false, FOV = 90, Spin = false, SpinSpeed = 20,
		InstantGun = false, Avoid = false, AvoidDist = 30,
		Tracer = false, TracerColor = "Cyan", TracerTime = 0.35,
		CoinESP = false, Arrows = false, GunNotify = false,
		Fog = false, FogColor = "Gray", FogDensity = "Medium",
		Cross = false, CrossStyle = "Plus", CrossSize = 12, CrossRGB = false, CrossColor = "White", CrossShow = "Always",
	}
	Config.Fox = Config.Fox or {}
	local X = Config.Fox
	for k, v in pairs(DEFAULTS) do if X[k] == nil then X[k] = v end end

	Hop.cleanups = Hop.cleanups or {}
	local function onCleanup(fn) Hop.cleanups[#Hop.cleanups + 1] = fn end
	local function alive() return not unloaded end

	local COLORS = {
		White = Color3.fromRGB(255, 255, 255), Red = Color3.fromRGB(255, 60, 60), Orange = Color3.fromRGB(255, 150, 40),
		Yellow = Color3.fromRGB(255, 230, 70), Green = Color3.fromRGB(70, 255, 110), Cyan = Color3.fromRGB(60, 230, 255),
		Blue = Color3.fromRGB(70, 110, 255), Purple = Color3.fromRGB(170, 90, 255), Pink = Color3.fromRGB(255, 110, 200),
		Gray = Color3.fromRGB(170, 170, 180), Black = Color3.fromRGB(0, 0, 0),
	}
	local COLOR_NAMES = { "White", "Red", "Orange", "Yellow", "Green", "Cyan", "Blue", "Purple", "Pink" }

	-- overlay gui for the black screen, crosshair and off-screen arrows
	local FoxGui = new("ScreenGui", { Name = "FoxExtras", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 40, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Gui.Parent or LP:WaitForChild("PlayerGui"))
	onCleanup(function() pcall(function() FoxGui:Destroy() end) end)

	local lastRoles = 0
	local function roles()
		if os.clock() - lastRoles > 0.25 then lastRoles = os.clock(); FN.refreshRoles() end
		return RoleNames
	end
	local function myParts()
		local c = LP.Character
		return c, c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
	end
	local function tpTo(cf)
		local c, hrp, hum = myParts()
		if not (c and hrp and hum and hum.Health > 0) then notify("Your character is not alive", THEME.Sub) return false end
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		pcall(function() c:PivotTo(cf) end)
		hrp.CFrame = cf
		return true
	end
	local function partOf(inst)
		if not inst then return nil end
		if inst:IsA("BasePart") then return inst end
		return inst:FindFirstChildWhichIsA("BasePart", true)
	end
	local remotesGameplay
	local function gameplay()
		if remotesGameplay and remotesGameplay.Parent then return remotesGameplay end
		local r = ReplicatedStorage:FindFirstChild("Remotes")
		remotesGameplay = r and r:FindFirstChild("Gameplay")
		return remotesGameplay
	end

	------------------------------------------------------------------
	-- Map / lobby helpers (shared by Teleports, Auto Map Vote and the coin farm)
	------------------------------------------------------------------
	local LOBBY_NAMES = { "RegularLobby", "SummerLobby", "Lobby", "NormalLobby", "HalloweenLobby", "ChristmasLobby", "EasterLobby" }
	local NOT_MAP = { Lobby = true, NormalLobby = true, SummerLobby = true, HalloweenLobby = true, ChristmasLobby = true, EasterLobby = true,
		RegularLobby = true, EffectLoader = true, ServerStatus = true, PetContainer = true, WeaponDisplays = true, RCCars = true, Terrain = true, Camera = true }
	local function isLobbyish(inst)
		return NOT_MAP[inst.Name] or string.find(string.lower(inst.Name), "lobby") ~= nil
	end

	local mapCache
	local function findMap()
		if mapCache and mapCache.Parent and mapCache:IsDescendantOf(workspace) and mapCache:FindFirstChild("CoinContainer", true) then return mapCache end
		mapCache = nil
		for _, child in ipairs(workspace:GetChildren()) do
			if (child:IsA("Model") or child:IsA("Folder")) and not isLobbyish(child) and not Players:GetPlayerFromCharacter(child) then
				if child:FindFirstChild("CoinContainer", true) then mapCache = child return child end
			end
		end
		return nil
	end
	local function findArenaCF()
		local map = findMap()
		if not map then
			for _, child in ipairs(workspace:GetChildren()) do
				if child:IsA("Model") and not isLobbyish(child) and not Players:GetPlayerFromCharacter(child) then
					local sp = child:FindFirstChild("Spawns")
					if sp and sp:FindFirstChildWhichIsA("BasePart") then map = child break end
				end
			end
		end
		if map then
			local spawns = map:FindFirstChild("Spawns")
			if spawns then
				local list = {}
				for _, c in ipairs(spawns:GetChildren()) do if c:IsA("BasePart") then list[#list + 1] = c end end
				if #list > 0 then return list[math.random(1, #list)].CFrame + Vector3.new(0, 3.5, 0), "Arena (" .. map.Name .. ")" end
			end
			local cc = map:FindFirstChild("CoinContainer", true)
			local bp = cc and cc:FindFirstChildWhichIsA("BasePart", true)
			if bp then return bp.CFrame + Vector3.new(0, 3, 0), "Arena (" .. map.Name .. ")" end
			local pp = map.PrimaryPart or map:FindFirstChildWhichIsA("BasePart", true)
			if pp then return pp.CFrame + Vector3.new(0, 5, 0), "Arena (" .. map.Name .. ")" end
		end
		local gd = partOf(findGunDrop())
		if gd then return gd.CFrame + Vector3.new(0, 3, 0), "Arena (gun)" end
		return nil
	end
	local function findLobbyCF()
		local spawns = workspace:FindFirstChild("Spawns")
		if spawns then
			local ls = spawns:FindFirstChild("LobbySpawn")
			if ls and ls:IsA("BasePart") then return ls.CFrame + Vector3.new(0, 3.5, 0) end
			local sl = spawns:FindFirstChildOfClass("SpawnLocation")
			if sl then return sl.CFrame + Vector3.new(0, 3.5, 0) end
		end
		for _, name in ipairs(LOBBY_NAMES) do
			local lob = workspace:FindFirstChild(name)
			if lob then
				local ls = lob:FindFirstChild("Spawns")
				local sp = ls and (ls:FindFirstChild("LobbySpawn") or ls:FindFirstChildOfClass("SpawnLocation") or ls:FindFirstChildWhichIsA("BasePart"))
				if sp then return sp.CFrame + Vector3.new(0, 3.5, 0) end
				local bp = partOf(lob:FindFirstChild("Lobby") or lob)
				if bp then return bp.CFrame + Vector3.new(0, 5, 0) end
			end
		end
		return CFrame.new(0, 50, 0)
	end
	local safePart
	local function safezoneCF()
		if not (safePart and safePart.Parent) then
			local _, hrp = myParts()
			local base = hrp and hrp.Position or Vector3.new(0, 200, 0)
			safePart = new("Part", { Name = "FoxSafezone", Size = Vector3.new(40, 1, 40), Anchored = true, CanCollide = true,
				Material = Enum.Material.Neon, Color = Color3.fromRGB(0, 170, 255), Transparency = 0.2,
				CFrame = CFrame.new(base + Vector3.new(10000, 150, 0)) }, workspace)
			onCleanup(function() pcall(function() safePart:Destroy() end) end)
		end
		return safePart.CFrame + Vector3.new(0, 3, 0)
	end
	local function votePads()
		for _, name in ipairs(LOBBY_NAMES) do
			local lob = workspace:FindFirstChild(name)
			if lob then
				if lob:FindFirstChild("VotePad1") then return lob end
				local vp = lob:FindFirstChild("VotePads")
				if vp and vp:FindFirstChild("VotePad1") then return vp end
			end
		end
		local p1 = workspace:FindFirstChild("VotePad1", true)
		return p1 and p1.Parent or nil
	end
	local function votePad(sel)
		local vp = votePads()
		return vp and vp:FindFirstChild("VotePad" .. (tostring(sel):match("%d") or "1"))
	end
	local function boardCF(pad)
		local pp = pad and pad:FindFirstChild("Pad")
		if not (pp and pp:IsA("BasePart")) then return nil end
		local info = pad:FindFirstChild("MapInfoGui")
		local ad = info and info.Adornee
		local pos = pp.Position + Vector3.new(0, 3, 0)
		if ad and ad:IsA("BasePart") then return CFrame.lookAt(pos, Vector3.new(ad.Position.X, pos.Y, ad.Position.Z)) end
		return pp.CFrame + Vector3.new(0, 3, 0)
	end
	local function padVotes(pad)
		local vi = pad and pad:FindFirstChild("VoteInfoGui")
		local ct = vi and vi:FindFirstChild("Container")
		local lbl = ct and ct:FindFirstChild("Votes")
		if lbl and lbl:IsA("TextLabel") then return tonumber(lbl.Text:match("%d+")) or 0 end
		return 0
	end
	local function votingActive()
		local vp = votePads()
		if not vp then return false end
		for i = 1, 3 do
			local pad = vp:FindFirstChild("VotePad" .. i)
			local vi = pad and pad:FindFirstChild("VoteInfoGui")
			if vi and vi:IsA("SurfaceGui") and vi.Enabled then return true end
		end
		return false
	end

	------------------------------------------------------------------
	-- TELEPORTS tab
	------------------------------------------------------------------
	local tpPage = makePage("Teleports", 12)
	addSection(tpPage, "Teleport to")
	addButton(tpPage, "TP to Murderer", function()
		local m = roles().Murderer
		local r = m and m ~= LP and aliveRoot(m)
		if r then tpTo(CFrame.new(r.Position - r.CFrame.LookVector * 15 + Vector3.new(0, 3, 0))) else notify("Murderer cannot be found", THEME.Sub) end
	end)
	addButton(tpPage, "TP to Sheriff", function()
		local s = roles().Sheriff
		local r = s and s ~= LP and aliveRoot(s)
		if r then tpTo(r.CFrame + Vector3.new(0, 3, 0)) else notify("Sheriff cannot be found", THEME.Sub) end
	end)
	addButton(tpPage, "TP to Gun", function()
		local p = partOf(findGunDrop())
		if p then tpTo(p.CFrame + Vector3.new(0, 3, 0)) else notify("No dropped gun right now", THEME.Sub) end
	end)
	addButton(tpPage, "TP to Safezone", function() tpTo(safezoneCF()) end)
	addButton(tpPage, "TP to Lobby", function() tpTo(findLobbyCF()) end)
	addButton(tpPage, "TP to Game Arena", function()
		local cf = findArenaCF()
		if cf then tpTo(cf) else notify("No active game arena map found", THEME.Sub) end
	end)
	addButton(tpPage, "TP to Voting Board", function()
		local cf = boardCF(votePad(X.VoteBoard))
		if cf then tpTo(cf) else notify("Voting board not found", THEME.Sub) end
	end)
	addSection(tpPage, "Map voting")
	addCycle(tpPage, "Voting Board", { "1", "2", "3" }, tostring(X.VoteBoard), function(v) X.VoteBoard = v end, "Fox.VoteBoard")
	addToggle(tpPage, "Auto Map Vote", X.MapVote, function(v) X.MapVote = v end, "Fox.MapVote")
	addSection(tpPage, "Players")
	local plrOpts = {}
	local function fillPlayers()
		table.clear(plrOpts)
		for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then plrOpts[#plrOpts + 1] = p.Name end end
		if #plrOpts == 0 then plrOpts[1] = "(none)" end
	end
	fillPlayers()
	track(Players.PlayerAdded:Connect(fillPlayers))
	track(Players.PlayerRemoving:Connect(function() task.defer(fillPlayers) end))
	addCycle(tpPage, "TP to Player", plrOpts, plrOpts[1], function(v) X.TPPlayer = v end)
	addButton(tpPage, "TP to Selected Player", function()
		local name = X.TPPlayer ~= "" and X.TPPlayer or plrOpts[1]
		local p = name and Players:FindFirstChild(name)
		local r = p and aliveRoot(p)
		if r then tpTo(r.CFrame + Vector3.new(0, 3, 0)) else notify("Player not found", THEME.Sub) end
	end)
	addButton(tpPage, "Refresh Player List", function() fillPlayers() notify("Player list refreshed (" .. #plrOpts .. ")", THEME.Accent) end)

	task.spawn(function()
		while alive() do
			if X.MapVote and votingActive() then
				local pad = votePad(X.VoteBoard)
				local cf = boardCF(pad)
				if cf then
					local start = padVotes(pad)
					tpTo(cf)
					local rose, t0 = false, os.clock()
					while alive() and X.MapVote and votingActive() and os.clock() - t0 < 3 do
						if padVotes(pad) > start then rose = true break end
						if os.clock() - t0 > 1.2 then tpTo(cf) end
						task.wait(0.05)
					end
					if rose and X.MapVote and votingActive() then
						local _, _, hum = myParts()
						if hum and hum.Health > 0 then hum.Health = 0 end
						local d = os.clock() + 6
						while alive() and X.MapVote and os.clock() < d do
							local _, hrp2, hum2 = myParts()
							if hrp2 and hum2 and hum2.Health > 0 then break end
							task.wait(0.1)
						end
					else
						task.wait(0.15)
					end
				else
					task.wait(0.5)
				end
			else
				task.wait(0.5)
			end
		end
	end)

	------------------------------------------------------------------
	-- FARM tab
	------------------------------------------------------------------
	local farmPage = makePage("Farm", 11)
	local bagFull, coinsCollected, farmPhase = false, 0, "Disabled"
	local skip = {}

	addSection(farmPage, "Coin Farm")
	addToggle(farmPage, "Coin Farm", X.Farm, function(v) X.Farm = v farmPhase = v and "Starting" or "Disabled" end, "Fox.Farm")
	addCycle(farmPage, "Coin Farm Mode", { "Tween", "Teleport" }, X.FarmMode, function(v) X.FarmMode = v end, "Fox.FarmMode")
	addSlider(farmPage, "Coin Farm Speed (studs/s)", 10, 80, X.FarmSpeed, 1, function(v) X.FarmSpeed = v end, "Fox.FarmSpeed")
	addToggle(farmPage, "End Round When Coin Bag Is Full", X.FarmEnd, function(v) X.FarmEnd = v end, "Fox.FarmEnd")
	addCycle(farmPage, "End Round Mode", { "Reset Character", "Wait In Safezone" }, X.FarmEndMode, function(v) X.FarmEndMode = v end, "Fox.FarmEndMode")
	addButton(farmPage, "Show Farm Stats", function()
		notify(("Farm: %s | coins this session: %d | bag full: %s"):format(farmPhase, coinsCollected, tostring(bagFull)), THEME.Accent)
	end)
	addSection(farmPage, "Server hop")
	addToggle(farmPage, "Server Hop If Low Players", X.HopLow, function(v) X.HopLow = v end, "Fox.HopLow")
	addSlider(farmPage, "Server Hop Player Threshold", 2, 20, X.HopLowN, 1, function(v) X.HopLowN = v end, "Fox.HopLowN")
	addToggle(farmPage, "Server Hop by Timer", X.HopTimer, function(v) X.HopTimer = v end, "Fox.HopTimer")
	addSlider(farmPage, "Server Hop Timer (Minutes)", 5, 120, X.HopMinutes, 1, function(v) X.HopMinutes = v end, "Fox.HopMinutes")
	addSection(farmPage, "Performance")
	addToggle(farmPage, "Black Screen", X.BlackScreen, function(v) X.BlackScreen = v end, "Fox.BlackScreen")
	addToggle(farmPage, "Disable 3D Rendering", X.No3D, function(v) X.No3D = v end, "Fox.No3D")
	addSection(farmPage, "Progression")
	addToggle(farmPage, "Auto Prestige", X.Prestige, function(v) X.Prestige = v end, "Fox.Prestige")
	addToggle(farmPage, "Auto Claim Rewards", X.Claim, function(v) X.Claim = v end, "Fox.Claim")
	addInfo(farmPage, "Coin Farm flies you to the nearest coin each round. Bag-full detection comes from the game's CoinCollected event.")

	-- bag state from the game's own events
	task.spawn(function()
		local gp
		for _ = 1, 40 do gp = gameplay() if gp then break end task.wait(0.5) if not alive() then return end end
		if not gp then return end
		local cc = gp:FindFirstChild("CoinCollected")
		if cc and cc:IsA("RemoteEvent") then
			track(cc.OnClientEvent:Connect(function(currency, a, b)
				if currency ~= "Coin" and currency ~= "Candy" then return end
				local cur, max = tonumber(a), tonumber(b)
				if cur and max then
					if cur > max then cur, max = max, cur end
					coinsCollected += 1
					if cur >= max then bagFull = true end
				end
			end))
		end
		for _, name in ipairs({ "RoundStart", "CoinsStarted" }) do
			local ev = gp:FindFirstChild(name)
			if ev and ev:IsA("RemoteEvent") then
				track(ev.OnClientEvent:Connect(function() bagFull = false table.clear(skip) end))
			end
		end
	end)

	local function coinAvailable(p)
		if not (p and p.Parent and p:IsA("BasePart")) then return false end
		if p.Name ~= "Coin_Server" and p.Name ~= "Candy_Server" then return false end
		if p:GetAttribute("Collected") == true then return false end
		local vis = p:FindFirstChild("CoinVisual")
		if vis and vis:GetAttribute("Collected") == true then return false end
		if skip[p] and skip[p] > os.clock() then return false end
		return true
	end
	local function nearestCoin(hrp)
		local map = findMap()
		local cc = map and map:FindFirstChild("CoinContainer", true)
		if not cc then return nil end
		local best, bd = nil, math.huge
		for _, p in ipairs(cc:GetChildren()) do
			if coinAvailable(p) then
				local d = (p.Position - hrp.Position).Magnitude
				if d < bd then best, bd = p, d end
			end
		end
		return best, bd
	end

	local farmTween
	local function stopTween() if farmTween then pcall(function() farmTween:Cancel() end) farmTween = nil end end
	onCleanup(stopTween)

	task.spawn(function()
		while alive() do
			if not X.Farm then
				stopTween()
				task.wait(0.4)
			else
				local char, hrp, hum = myParts()
				if not (char and hrp and hum and hum.Health > 0) then
					farmPhase = "Waiting for character"
					task.wait(0.5)
				elseif bagFull then
					farmPhase = "Bag full"
					stopTween()
					if X.FarmEnd then
						if X.FarmEndMode == "Wait In Safezone" then tpTo(safezoneCF()) task.wait(2) else hum.Health = 0 task.wait(3) end
					else
						task.wait(1)
					end
				else
					local coin, dist = nearestCoin(hrp)
					if not coin then
						farmPhase = "Waiting for coins"
						task.wait(0.5)
					else
						farmPhase = "Collecting"
						local target = CFrame.new(coin.Position)
						if X.FarmMode == "Teleport" then
							hrp.AssemblyLinearVelocity = Vector3.zero
							hrp.CFrame = target
							task.wait(0.18)
						else
							local dur = math.max(0.05, dist / math.max(10, X.FarmSpeed))
							farmTween = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), { CFrame = target })
							farmTween:Play()
							local t0 = os.clock()
							while alive() and X.Farm and os.clock() - t0 < dur + 0.25 do
								if not coinAvailable(coin) or bagFull then break end
								task.wait(0.03)
							end
							stopTween()
						end
						skip[coin] = os.clock() + 2.5
					end
				end
			end
		end
	end)

	-- noclip + no drift while the farm is flying
	track(RunService.Stepped:Connect(function()
		if not X.Farm then return end
		local char, hrp = myParts()
		if not char then return end
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false end
		end
		if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
	end))

	-- server hop rules
	local startedAt = os.clock()
	task.spawn(function()
		while alive() do
			task.wait(5)
			if X.HopLow and #Players:GetPlayers() < X.HopLowN then
				notify("Low players - hopping", THEME.Accent)
				hopServer()
				task.wait(20)
			elseif X.HopTimer and os.clock() - startedAt > X.HopMinutes * 60 then
				startedAt = os.clock()
				notify("Hop timer reached - hopping", THEME.Accent)
				hopServer()
				task.wait(20)
			end
		end
	end)

	-- black screen / 3D rendering
	local black = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 100, Visible = false }, FoxGui)
	local render3d = true
	task.spawn(function()
		while alive() do
			black.Visible = X.BlackScreen == true
			local want = not X.No3D
			if want ~= render3d then render3d = want pcall(function() RunService:Set3dRenderingEnabled(want) end) end
			task.wait(0.3)
		end
	end)
	onCleanup(function() pcall(function() RunService:Set3dRenderingEnabled(true) end) end)

	-- auto prestige
	local lastPrestige = 0
	task.spawn(function()
		while alive() do
			task.wait(3)
			if X.Prestige and os.clock() - lastPrestige > 15 then
				pcall(function()
					local inv = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("Inventory")
					local getData = inv and inv:FindFirstChild("GetProfileData")
					local presRemote = inv and inv:FindFirstChild("Prestige")
					if not (getData and presRemote and getData:IsA("RemoteFunction") and presRemote:IsA("RemoteEvent")) then return end
					local prof = getData:InvokeServer(LP.Name)
					local prestige = math.max(tonumber(LP:GetAttribute("Prestige")) or 0, type(prof) == "table" and tonumber(prof.Prestige) or 0)
					if prestige >= 10 then X.Prestige = false notify("Auto Prestige: maximum prestige reached", THEME.Accent) return end
					local xp = type(prof) == "table" and tonumber(prof.NewXP) or tonumber(LP:GetAttribute("XP"))
					local level = tonumber(LP:GetAttribute("Level")) or 1
					if xp then
						if xp >= 1237500 then level = 100
						else
							level = 1
							for i = 2, 100 do
								if xp < (1000 + 225 * i) * i - 225 * (i * (0.5 * (i - 1))) then break end
								level = i
							end
						end
					end
					if level >= 100 then
						lastPrestige = os.clock()
						presRemote:FireServer()
						notify("Auto Prestige requested", THEME.Accent)
					end
				end)
			end
		end
	end)

	-- auto claim rewards (new item popups)
	local function pressButton(btn)
		if not (btn and btn:IsA("GuiButton") and getconnections) then return false end
		local fired = false
		for _, sig in ipairs({ btn.Activated, btn.MouseButton1Click }) do
			local ok, conns = pcall(getconnections, sig)
			if ok and conns then for _, c in ipairs(conns) do pcall(function() c:Fire() end) fired = true end end
		end
		return fired
	end
	task.spawn(function()
		while alive() do
			task.wait(1)
			if X.Claim then
				pcall(function()
					local pg = LP:FindFirstChild("PlayerGui")
					if not pg then return end
					local cp = pg:FindFirstChild("CrossPlatform")
					local med = cp and cp:FindFirstChild("NewItem") and cp.NewItem:FindFirstChild("Medium")
					if med and med.Visible then
						local btn = med:FindFirstChild("Container") and med.Container:FindFirstChild("Claim")
						local n = 0
						while med.Visible and btn and n < 10 do n += 1 pressButton(btn) task.wait(0.1) end
					end
					local legacy = pg:FindFirstChild("MainGUI") and pg.MainGUI:FindFirstChild("Game") and pg.MainGUI.Game:FindFirstChild("NewItem")
					if legacy and legacy.Visible then
						pressButton(legacy:FindFirstChild("Container") and legacy.Container:FindFirstChild("Claim"))
					end
				end)
			end
		end
	end)

	------------------------------------------------------------------
	-- RADIO tab
	------------------------------------------------------------------
	local radioPage = makePage("Radio", 13)
	local localRadio
	local function radioSound()
		if localRadio and localRadio.Parent then return localRadio end
		local old = SoundService:FindFirstChild("FoxLocalRadio")
		if old then old:Destroy() end
		localRadio = new("Sound", { Name = "FoxLocalRadio", Volume = X.RadioVol / 100, Looped = X.RadioLoop }, SoundService)
		return localRadio
	end
	onCleanup(function() if localRadio then pcall(function() localRadio:Destroy() end) end end)
	local function playSongRemote()
		local r = ReplicatedStorage:FindFirstChild("Remotes")
		local inv = r and r:FindFirstChild("Inventory")
		return inv and inv:FindFirstChild("PlaySong")
	end
	local function playLocal(id)
		local s = radioSound()
		s:Stop()
		s.SoundId = "rbxassetid://" .. id
		s.TimePosition = 0
		s:Play()
	end

	addSection(radioPage, "FE Radio")
	addInfo(radioPage, "Server (FE) uses MM2's replicated radio and needs Radio access. Local plays only for you.")
	addInput(radioPage, "Audio ID", X.RadioId, "numbers only", function(v) X.RadioId = v end, "Fox.RadioId")
	addCycle(radioPage, "Radio Mode", { "Server (FE)", "Local" }, X.RadioMode, function(v) X.RadioMode = v end, "Fox.RadioMode")
	addSlider(radioPage, "Local Volume", 0, 100, X.RadioVol, 1, function(v)
		X.RadioVol = v
		if localRadio then localRadio.Volume = v / 100 end
	end, "Fox.RadioVol")
	addToggle(radioPage, "Loop Local Radio", X.RadioLoop, function(v)
		X.RadioLoop = v
		if localRadio then localRadio.Looped = v end
	end, "Fox.RadioLoop")
	addToggle(radioPage, "Mute Other Players' Radios", X.RadioMute, function(v) X.RadioMute = v end, "Fox.RadioMute")
	addButton(radioPage, "Play Radio", function()
		local id = tostring(X.RadioId or ""):match("(%d+)")
		if not id or tonumber(id) == 0 then notify("Enter a valid Roblox audio ID", THEME.Sub) return end
		local remote = playSongRemote()
		if X.RadioMode == "Server (FE)" then
			if LP:GetAttribute("Radio") and remote and remote:IsA("RemoteEvent") then
				remote:FireServer("https://www.roblox.com/asset/?id=" .. id)
				notify("Playing through MM2's server radio", THEME.Accent)
			else
				playLocal(id)
				notify("No Radio access detected - playing locally", THEME.Sub)
			end
		else
			playLocal(id)
		end
	end)
	addButton(radioPage, "Stop Radio", function()
		if localRadio then localRadio:Stop() localRadio.SoundId = "" end
		local remote = playSongRemote()
		if X.RadioMode == "Server (FE)" and LP:GetAttribute("Radio") and remote and remote:IsA("RemoteEvent") then remote:FireServer("") end
	end)

	local muted = setmetatable({}, { __mode = "k" })
	local function isOtherRadio(s)
		if not s:IsA("Sound") or s == localRadio then return false end
		for _, p in ipairs(Players:GetPlayers()) do
			local c = p ~= LP and p.Character
			if c and s:IsDescendantOf(c) then
				local n = s
				while n and n ~= c do
					local nm = n.Name:lower()
					if nm:find("radio", 1, true) or nm:find("boombox", 1, true) then return true end
					n = n.Parent
				end
				return false
			end
		end
		return false
	end
	task.spawn(function()
		while alive() do
			task.wait(1)
			if X.RadioMute then
				for _, d in ipairs(workspace:GetDescendants()) do
					if d:IsA("Sound") and not muted[d] and isOtherRadio(d) then muted[d] = d.Volume d.Volume = 0
					elseif d:IsA("Sound") and muted[d] and d.Volume ~= 0 then d.Volume = 0 end
				end
			else
				for s, v in pairs(muted) do
					if s.Parent then pcall(function() s.Volume = v end) end
					muted[s] = nil
				end
			end
		end
	end)

	------------------------------------------------------------------
	-- MOVE additions: Fly, Speed Glitch, Invisibility, FOV, Spinbot
	------------------------------------------------------------------
	addSection(movePage, "Foxname movement")
	addToggle(movePage, "Fly", X.Fly, function(v) X.Fly = v end, "Fox.Fly")
	addSlider(movePage, "Fly Speed", 10, 200, X.FlySpeed, 1, function(v) X.FlySpeed = v end, "Fox.FlySpeed")
	addToggle(movePage, "Speed Glitch (Jumping)", X.Glitch, function(v) X.Glitch = v end, "Fox.Glitch")
	addSlider(movePage, "Speed Glitch Power", 5, 80, X.GlitchPower, 1, function(v) X.GlitchPower = v end, "Fox.GlitchPower")
	addToggle(movePage, "Invisibility", X.Invis, function(v) X.Invis = v end, "Fox.Invis")
	addToggle(movePage, "Custom Field of View", X.FOVOn, function(v) X.FOVOn = v end, "Fox.FOVOn")
	addSlider(movePage, "Field of View", 40, 120, X.FOV, 1, function(v) X.FOV = v end, "Fox.FOV")
	addToggle(movePage, "Spinbot", X.Spin, function(v) X.Spin = v end, "Fox.Spin")
	addSlider(movePage, "Spin Speed", 1, 60, X.SpinSpeed, 1, function(v) X.SpinSpeed = v end, "Fox.SpinSpeed")

	local flyBV, flyBG
	local function stopFly()
		if flyBV then flyBV:Destroy() flyBV = nil end
		if flyBG then flyBG:Destroy() flyBG = nil end
		local _, _, hum = myParts()
		if hum then hum.PlatformStand = false end
	end
	onCleanup(stopFly)
	local origFOV
	track(RunService.Heartbeat:Connect(function()
		local char, hrp, hum = myParts()
		local cam = workspace.CurrentCamera
		-- fly
		if X.Fly and hrp and hum and hum.Health > 0 and cam then
			if not (flyBV and flyBV.Parent) then
				flyBV = new("BodyVelocity", { MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero }, hrp)
				flyBG = new("BodyGyro", { MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 9e4 }, hrp)
			end
			hum.PlatformStand = true
			local md = hum.MoveDirection
			local vel = Vector3.zero
			if md.Magnitude > 0 then
				local look = cam.CFrame.LookVector
				local flatLook = Vector3.new(look.X, 0, look.Z)
				flatLook = flatLook.Magnitude > 0 and flatLook.Unit or Vector3.zero
				local fwd = md:Dot(flatLook)
				local right = md:Dot(cam.CFrame.RightVector)
				vel = (look * fwd + cam.CFrame.RightVector * right) * X.FlySpeed
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel += Vector3.new(0, X.FlySpeed, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel -= Vector3.new(0, X.FlySpeed, 0) end
			flyBV.Velocity = vel
			flyBG.CFrame = cam.CFrame
		elseif flyBV then
			stopFly()
		end
		-- speed glitch
		if X.Glitch and hrp and hum and hum.Health > 0 and hum:GetState() == Enum.HumanoidStateType.Freefall and hum.MoveDirection.Magnitude > 0 then
			local v = hrp.AssemblyLinearVelocity
			local want = hum.MoveDirection * (hum.WalkSpeed + X.GlitchPower)
			hrp.AssemblyLinearVelocity = Vector3.new(want.X, v.Y, want.Z)
		end
		-- spinbot
		if X.Spin and hrp and not X.Fly then
			hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(X.SpinSpeed), 0)
		end
		-- field of view
		if cam then
			if X.FOVOn then
				origFOV = origFOV or cam.FieldOfView
				cam.FieldOfView = X.FOV
			elseif origFOV then
				cam.FieldOfView = origFOV
				origFOV = nil
			end
		end
	end))

	-- invisibility (seat trick from Foxname)
	local INVIS_POS = Vector3.new(-25.95, 400, 3537.55)
	local invisActive, invisChar = false, nil
	local function setTransparency(c, t)
		if not c then return end
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("BasePart") then
				if d.Name ~= "HumanoidRootPart" then d.Transparency = t end
				d.LocalTransparencyModifier = t
			elseif d:IsA("Decal") or d:IsA("Texture") then
				d.Transparency = t
			end
		end
	end
	local function killSeat() local s = workspace:FindFirstChild("invischair") if s then pcall(function() s:Destroy() end) end end
	local function invisOn(c)
		local hrp = c:FindFirstChild("HumanoidRootPart") or c:WaitForChild("HumanoidRootPart", 3)
		if not hrp then return false end
		setTransparency(c, 0.75)
		local cf = hrp.CFrame
		pcall(function() c:MoveTo(INVIS_POS) end)
		task.wait(0.05)
		local h2 = c:FindFirstChild("HumanoidRootPart")
		if not h2 or h2.Position.Y < -50 then pcall(function() c:MoveTo(cf.Position) end) setTransparency(c, 0) return false end
		killSeat()
		local seat = new("Seat", { Name = "invischair", Transparency = 1, CanCollide = false, Anchored = false, Position = INVIS_POS }, workspace)
		local torso = c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso")
		if not torso then seat:Destroy() return false end
		new("Weld", { Part0 = seat, Part1 = torso }, seat)
		new("Weld", { Part0 = seat, Part1 = hrp }, seat)
		task.wait()
		pcall(function() seat.CFrame = cf end)
		return true
	end
	local function invisOff()
		invisActive, invisChar = false, nil
		killSeat()
		setTransparency(LP.Character, 0)
	end
	onCleanup(invisOff)
	task.spawn(function()
		while alive() do
			task.wait(0.25)
			local c, _, hum = myParts()
			if X.Invis then
				if c and hum and hum.Health > 0 and (not invisActive or invisChar ~= c) then
					invisActive, invisChar = true, c
					if not invisOn(c) then X.Invis = false invisActive = false notify("Invisibility failed on this spawn", THEME.Sub) end
				elseif invisActive and c then
					setTransparency(c, 0.75)
				end
			elseif invisActive then
				invisOff()
			end
		end
	end)

	------------------------------------------------------------------
	-- COMBAT additions
	------------------------------------------------------------------
	addSection(combatPage, "Foxname combat")
	addToggle(combatPage, "Instant Auto Take Gun (Without Teleporting)", X.InstantGun, function(v) X.InstantGun = v end, "Fox.InstantGun")
	addToggle(combatPage, "Avoid Murderer", X.Avoid, function(v) X.Avoid = v end, "Fox.Avoid")
	addSlider(combatPage, "Avoid Murderer Distance", 10, 80, X.AvoidDist, 1, function(v) X.AvoidDist = v end, "Fox.AvoidDist")

	local frozen = {}
	local function bringFreeze(list, seconds, label)
		local _, hrp = myParts()
		if not hrp then return end
		local n = 0
		for _, p in ipairs(list) do
			local r = aliveRoot(p)
			if r and p ~= LP then
				r.Anchored = true
				r.CFrame = hrp.CFrame + hrp.CFrame.LookVector * 5
				frozen[p] = r
				n += 1
			end
		end
		notify((label or "Frozen") .. ": " .. n .. " player(s)", THEME.Accent)
		task.delay(seconds, function()
			for p, r in pairs(frozen) do
				if r and r.Parent then r.Anchored = false end
				frozen[p] = nil
			end
		end)
	end
	onCleanup(function() for p, r in pairs(frozen) do if r and r.Parent then r.Anchored = false end frozen[p] = nil end end)
	addButton(combatPage, "Bring + Freeze Sheriff (15s)", function()
		local s = roles().Sheriff
		if s and s ~= LP then bringFreeze({ s }, 15, "Sheriff brought") else notify("Sheriff cannot be found", THEME.Sub) end
	end)
	addButton(combatPage, "Knife Aura (Murderer: freeze everyone near you, 30s)", function()
		roles()
		if RoleCache[LP] ~= "Murderer" then notify("You must be Murderer for this", THEME.Sub) return end
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then list[#list + 1] = p end end
		bringFreeze(list, 30, "Knife Aura")
	end)

	local lastAvoid, lastGunTry = 0, 0
	task.spawn(function()
		while alive() do
			task.wait(0.15)
			local char, hrp, hum = myParts()
			if char and hrp and hum and hum.Health > 0 then
				-- instant gun pickup (touch only, no teleport)
				if X.InstantGun and firetouchinterest and RoleCache[LP] ~= "Murderer" and not holdingGun() and os.clock() - lastGunTry > 0.4 then
					local p = partOf(findGunDrop())
					if p then
						lastGunTry = os.clock()
						pcall(function() firetouchinterest(hrp, p, 0) task.wait() firetouchinterest(hrp, p, 1) end)
					end
				end
				-- avoid murderer
				if X.Avoid and os.clock() - lastAvoid > 0.6 then
					local m = roles().Murderer
					local mr = m and m ~= LP and aliveRoot(m)
					if mr and (mr.Position - hrp.Position).Magnitude < X.AvoidDist then
						lastAvoid = os.clock()
						local away = hrp.Position - mr.Position
						away = Vector3.new(away.X, 0, away.Z)
						away = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
						local ray = workspace:Raycast(hrp.Position, away * (X.AvoidDist + 10), RaycastParams.new())
						local dist = ray and math.max(6, ray.Distance - 4) or (X.AvoidDist + 10)
						hrp.CFrame = CFrame.new(hrp.Position + away * dist + Vector3.new(0, 1, 0))
					end
				end
			end
		end
	end)

	------------------------------------------------------------------
	-- ESP additions
	------------------------------------------------------------------
	addSection(espPage, "Foxname visuals")
	addToggle(espPage, "Bullet Tracer (your own shots)", X.Tracer, function(v) X.Tracer = v end, "Fox.Tracer")
	addCycle(espPage, "Bullet Tracer Color", COLOR_NAMES, X.TracerColor, function(v) X.TracerColor = v end, "Fox.TracerColor")
	addSlider(espPage, "Bullet Tracer Duration", 0.1, 3, X.TracerTime, 0.05, function(v) X.TracerTime = v end, "Fox.TracerTime")
	addToggle(espPage, "Coin ESP", X.CoinESP, function(v) X.CoinESP = v end, "Fox.CoinESP")
	addToggle(espPage, "360 ESP (off-screen arrows)", X.Arrows, function(v) X.Arrows = v end, "Fox.Arrows")
	addToggle(espPage, "Dropped Gun Notify", X.GunNotify, function(v) X.GunNotify = v end, "Fox.GunNotify")

	-- bullet tracer
	local tracerFolder
	local lastShot = 0
	local function posOf(a)
		if typeof(a) == "CFrame" then return a.Position end
		if typeof(a) == "Vector3" then return a end
		if typeof(a) == "Instance" then
			if a:IsA("Attachment") then return a.WorldPosition end
			if a:IsA("BasePart") then return a.Position end
		end
	end
	local function drawTracer(a, b, c)
		local char = LP.Character
		if not (X.Tracer and char) then return end
		if not ((a and typeof(a) == "Instance" and a:IsDescendantOf(char)) or char:FindFirstChild("Gun")) then return end
		if os.clock() - lastShot < 0.1 then return end
		lastShot = os.clock()
		local p1, p2 = posOf(b), posOf(c)
		if not (p1 and p2) then return end
		local d = p2 - p1
		if d.Magnitude < 0.05 then return end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { char }
		local hit = workspace:Raycast(p1, d, rp)
		if hit then p2 = hit.Position end
		local len = (p2 - p1).Magnitude
		if len < 0.05 then return end
		if not (tracerFolder and tracerFolder.Parent) then tracerFolder = new("Folder", { Name = "FoxTracers" }, workspace) end
		local dur = math.clamp(X.TracerTime, 0.05, 3)
		local part = new("Part", { Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false,
			Material = Enum.Material.Neon, Color = COLORS[X.TracerColor] or COLORS.Cyan, Transparency = 0.05,
			Size = Vector3.new(0.35, 0.35, len), CFrame = CFrame.lookAt(p1:Lerp(p2, 0.5), p2) }, tracerFolder)
		TweenService:Create(part, TweenInfo.new(dur), { Transparency = 1 }):Play()
		task.delay(dur + 0.05, function() pcall(function() part:Destroy() end) end)
	end
	onCleanup(function() if tracerFolder then pcall(function() tracerFolder:Destroy() end) end end)
	task.spawn(function()
		pcall(function()
			local we = ReplicatedStorage:WaitForChild("WeaponEvents", 5)
			local beam = we and we:WaitForChild("GunBeam", 5)
			if beam and beam:IsA("RemoteEvent") then track(beam.OnClientEvent:Connect(drawTracer)) end
		end)
		pcall(function()
			local cs = ReplicatedStorage:WaitForChild("ClientServices", 5)
			local ws = cs and cs:WaitForChild("WeaponService", 5)
			local gf = ws and (ws:FindFirstChild("GunFired") or ws:WaitForChild("GunFired", 1))
			if gf and gf.OnClientEvent then track(gf.OnClientEvent:Connect(drawTracer)) end
		end)
	end)

	-- coin esp (small dots, no highlight limit)
	local coinDots = {}
	task.spawn(function()
		while alive() do
			task.wait(1)
			if X.CoinESP then
				local map = findMap()
				local cc = map and map:FindFirstChild("CoinContainer", true)
				if cc then
					for _, p in ipairs(cc:GetChildren()) do
						if coinAvailable(p) and not coinDots[p] then
							coinDots[p] = new("BillboardGui", { Size = UDim2.fromOffset(9, 9), AlwaysOnTop = true, Adornee = p, ResetOnSpawn = false }, ESPFolder)
							local f = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 220, 60), BorderSizePixel = 0 }, coinDots[p])
							corner(f, 5)
						end
					end
				end
				for p, g in pairs(coinDots) do
					if not coinAvailable(p) then g:Destroy() coinDots[p] = nil end
				end
			elseif next(coinDots) then
				for p, g in pairs(coinDots) do g:Destroy() coinDots[p] = nil end
			end
		end
	end)
	onCleanup(function() for p, g in pairs(coinDots) do pcall(function() g:Destroy() end) coinDots[p] = nil end end)

	-- 360 esp arrows
	local arrows = {}
	local function arrowFor(key, color)
		if arrows[key] then return arrows[key] end
		local a = new("TextLabel", { Text = "^", Font = Enum.Font.GothamBlack, TextSize = 26, TextColor3 = color, BackgroundTransparency = 1,
			Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 50 }, FoxGui)
		arrows[key] = a
		return a
	end
	track(RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		if not (X.Arrows and cam) then
			for _, a in pairs(arrows) do a.Visible = false end
			return
		end
		local r = roles()
		local gp = partOf(findGunDrop())
		local targets = {
			{ "m", r.Murderer and r.Murderer ~= LP and aliveRoot(r.Murderer), Color3.fromRGB(255, 60, 60) },
			{ "s", r.Sheriff and r.Sheriff ~= LP and aliveRoot(r.Sheriff), Color3.fromRGB(70, 130, 255) },
			{ "g", gp, Color3.fromRGB(255, 220, 60) },
		}
		local vs = cam.ViewportSize
		local center = vs / 2
		for _, t in ipairs(targets) do
			local a = arrowFor(t[1], t[3])
			local part = t[2]
			if part then
				local v, on = cam:WorldToViewportPoint(part.Position)
				if on and v.X > 0 and v.X < vs.X and v.Y > 0 and v.Y < vs.Y then
					a.Visible = false
				else
					local dir = Vector2.new(v.X, v.Y) - center
					if v.Z < 0 then dir = -dir end
					if dir.Magnitude < 1 then dir = Vector2.new(0, -1) end
					dir = dir.Unit
					local s = math.min((center.X - 30) / math.max(math.abs(dir.X), 1e-3), (center.Y - 30) / math.max(math.abs(dir.Y), 1e-3))
					a.Position = UDim2.fromOffset(center.X + dir.X * s, center.Y + dir.Y * s)
					a.Rotation = math.deg(math.atan2(dir.X, -dir.Y))
					a.Visible = true
				end
			else
				a.Visible = false
			end
		end
	end))

	-- gun drop notify
	track(workspace.DescendantAdded:Connect(function(d)
		if X.GunNotify and isGunDropName(d.Name) then notify("Gun dropped!", Color3.fromRGB(255, 220, 60)) end
	end))

	-- fog
	local fogSaved
	local FOG_END = { Light = 900, Medium = 350, Heavy = 120 }
	task.spawn(function()
		while alive() do
			task.wait(0.4)
			if X.Fog then
				if not fogSaved then fogSaved = { Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor } end
				Lighting.FogStart = 0
				Lighting.FogEnd = FOG_END[X.FogDensity] or 350
				Lighting.FogColor = COLORS[X.FogColor] or COLORS.Gray
			elseif fogSaved then
				Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor = fogSaved[1], fogSaved[2], fogSaved[3]
				fogSaved = nil
			end
		end
	end)
	onCleanup(function()
		if fogSaved then Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor = fogSaved[1], fogSaved[2], fogSaved[3] fogSaved = nil end
	end)

	------------------------------------------------------------------
	-- CROSSHAIR tab
	------------------------------------------------------------------
	local crossPage = makePage("Crosshair", 14)
	addSection(crossPage, "Custom crosshair")
	addToggle(crossPage, "Custom Crosshair", X.Cross, function(v) X.Cross = v end, "Fox.Cross")
	addCycle(crossPage, "Crosshair Style", { "Plus", "Dot", "Circle", "X" }, X.CrossStyle, function(v) X.CrossStyle = v end, "Fox.CrossStyle")
	addCycle(crossPage, "Crosshair Visibility", { "Always", "Gun Equipped", "Knife Equipped" }, X.CrossShow, function(v) X.CrossShow = v end, "Fox.CrossShow")
	addSlider(crossPage, "Crosshair Size", 4, 60, X.CrossSize, 1, function(v) X.CrossSize = v end, "Fox.CrossSize")
	addToggle(crossPage, "RGB Crosshair", X.CrossRGB, function(v) X.CrossRGB = v end, "Fox.CrossRGB")
	addCycle(crossPage, "Crosshair Color", COLOR_NAMES, X.CrossColor, function(v) X.CrossColor = v end, "Fox.CrossColor")

	local cross = new("Frame", { Size = UDim2.fromOffset(80, 80), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1, Visible = false, ZIndex = 30 }, FoxGui)
	local parts = {}
	local function mk(props, rounded)
		local f = new("Frame", props, cross)
		if rounded then corner(f, 100) end
		parts[#parts + 1] = f
		return f
	end
	local barA = mk({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BorderSizePixel = 0 })
	local barB = mk({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BorderSizePixel = 0 })
	local dot = mk({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BorderSizePixel = 0 }, true)
	local ring = mk({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0 }, true)
	local ringStroke = new("UIStroke", { Thickness = 2 }, ring)
	track(RunService.RenderStepped:Connect(function()
		if not X.Cross then cross.Visible = false return end
		local show = true
		if X.CrossShow == "Gun Equipped" then show = holdingGun()
		elseif X.CrossShow == "Knife Equipped" then
			local c = LP.Character
			show = c ~= nil and c:FindFirstChild("Knife") ~= nil
		end
		cross.Visible = show
		if not show then return end
		local col = X.CrossRGB and Color3.fromHSV((os.clock() * 0.4) % 1, 1, 1) or (COLORS[X.CrossColor] or COLORS.White)
		local s = X.CrossSize
		local style = X.CrossStyle
		barA.Visible, barB.Visible, dot.Visible, ring.Visible = style == "Plus" or style == "X", style == "Plus" or style == "X", style == "Dot" or style == "Circle", style == "Circle"
		barA.BackgroundColor3, barB.BackgroundColor3, dot.BackgroundColor3, ringStroke.Color = col, col, col, col
		barA.Size, barB.Size = UDim2.fromOffset(s * 2, 2), UDim2.fromOffset(2, s * 2)
		local rot = style == "X" and 45 or 0
		barA.Rotation, barB.Rotation = rot, rot
		dot.Size = style == "Dot" and UDim2.fromOffset(4, 4) or UDim2.fromOffset(2, 2)
		ring.Size = UDim2.fromOffset(s * 2, s * 2)
	end))

	------------------------------------------------------------------
	-- Shaders & Lighting + Skybox (from Foxname)
	------------------------------------------------------------------
	X.Shader = X.Shader or "Default"
	X.Skybox = X.Skybox or "Default"
	X.Reflect = X.Reflect or 1
	local shaderPage = makePage("Shaders", 15)
	addSection(shaderPage, "Shaders & Lighting")
	addCycle(shaderPage, "Shader Preset", { "Default", "RTX Reflection & Shaders", "Realistic Shader", "Deep Shader", "Cinematic", "Soft Shader" }, X.Shader, function(v) X.Shader = v end, "Fox.Shader")
	addSlider(shaderPage, "Reflection Specular Scale", 0, 1, X.Reflect, 0.05, function(v) X.Reflect = v end, "Fox.Reflect")
	addSection(shaderPage, "Skybox")
	addCycle(shaderPage, "Skybox", { "Default", "Purple Nebula", "Dreamy Sunset", "Redshift" }, X.Skybox, function(v) X.Skybox = v end, "Fox.Skybox")
	addSection(shaderPage, "Fog")
	addToggle(shaderPage, "Fog", X.Fog, function(v) X.Fog = v end, "Fox.Fog")
	addCycle(shaderPage, "Fog Color", { "Gray", "White", "Red", "Orange", "Yellow", "Green", "Cyan", "Blue", "Purple", "Pink", "Black" }, X.FogColor, function(v) X.FogColor = v end, "Fox.FogColor")
	addCycle(shaderPage, "Fog Density", { "Light", "Medium", "Heavy" }, X.FogDensity, function(v) X.FogDensity = v end, "Fox.FogDensity")

	local SKIES = {
		["Purple Nebula"] = { Bk = "159454299", Dn = "159454296", Ft = "159454293", Lf = "159454286", Rt = "159454300", Up = "159454288" },
		["Dreamy Sunset"] = { Bk = "1417494030", Dn = "1417494146", Ft = "1417494253", Lf = "1417494402", Rt = "1417494499", Up = "1417494643" },
		Redshift = { Bk = "401664839", Dn = "401664862", Ft = "401664960", Lf = "401664881", Rt = "401664901", Up = "401664936" },
	}
	local orig = {
		Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
		ExposureCompensation = Lighting.ExposureCompensation, EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
		EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale, GlobalShadows = Lighting.GlobalShadows, ShadowSoftness = Lighting.ShadowSoftness,
	}
	local fx = {}
	local function effect(class, name)
		local e = fx[name]
		if e and e.Parent then return e end
		local old = Lighting:FindFirstChild(name)
		if old then old:Destroy() end
		e = new(class, { Name = name, Enabled = false }, Lighting)
		fx[name] = e
		return e
	end
	local PRESETS_FX = {
		["RTX Reflection & Shaders"] = { cc = { 0.12, 0.1, Color3.fromRGB(255, 255, 255) }, env = { 1, 1 }, shadow = 0.12, exposure = 0.1,
			bloom = { 0.18, 28, 1.05 }, rays = { 0.045, 0.8 }, dof = { 0.02, 55, 42, 0.02 }, atmo = { 0.3, 0.25, 0.15, Color3.fromRGB(199, 218, 255), Color3.fromRGB(106, 122, 160) } },
		["Realistic Shader"] = { cc = { 0.09, 0.06, Color3.fromRGB(248, 251, 255) }, env = { 1, 1 }, shadow = 0.18,
			bloom = { 0.12, 24, 1.15 }, rays = { 0.035, 0.76 }, dof = { 0.018, 60, 46, 0.025 }, atmo = { 0.25, 0.1, 0.1 } },
		["Deep Shader"] = { cc = { 0.145, 0.04, Color3.fromRGB(241, 247, 255) }, env = { 0.95, 1 }, shadow = 0.1,
			bloom = { 0.1, 22, 1.22 }, dof = { 0.025, 52, 38, 0.035 }, atmo = { 0.35, 0.15, 0.2 } },
		["Cinematic"] = { cc = { 0.16, -0.03, Color3.fromRGB(235, 242, 255) }, env = { 0.9, 0.98 }, shadow = 0.14,
			bloom = { 0.13, 26, 1.16 }, rays = { 0.028, 0.7 }, dof = { 0.04, 48, 34, 0.055 }, atmo = { 0.4, 0.3, 0.25 } },
		["Soft Shader"] = { cc = { 0.055, 0.03, Color3.fromRGB(255, 248, 243) }, env = { 0.95, 0.95 }, shadow = 0.28,
			bloom = { 0.09, 20, 1.28 }, dof = { 0.012, 64, 52, 0.018 } },
	}
	local appliedShader, appliedSky, appliedReflect = "Default", "Default", 1
	local hiddenSkies, customSky = {}, nil

	local function applyShader(name)
		local cc = effect("ColorCorrectionEffect", "FoxShaderColor")
		local bloom = effect("BloomEffect", "FoxShaderBloom")
		local rays = effect("SunRaysEffect", "FoxShaderRays")
		local dof = effect("DepthOfFieldEffect", "FoxShaderDOF")
		cc.Enabled = false bloom.Enabled = false rays.Enabled = false dof.Enabled = false
		for k, v in pairs(orig) do pcall(function() Lighting[k] = v end) end
		local p = PRESETS_FX[name]
		if not p then return end
		cc.Enabled = true
		cc.Contrast, cc.Saturation, cc.TintColor = p.cc[1], p.cc[2], p.cc[3]
		Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = p.env[1], p.env[2]
		Lighting.GlobalShadows = true
		Lighting.ShadowSoftness = p.shadow
		if p.exposure then Lighting.ExposureCompensation = p.exposure end
		if p.bloom then bloom.Enabled = true bloom.Intensity, bloom.Size, bloom.Threshold = p.bloom[1], p.bloom[2], p.bloom[3] end
		if p.rays then rays.Enabled = true rays.Intensity, rays.Spread = p.rays[1], p.rays[2] end
		if p.dof then dof.Enabled = true dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius, dof.NearIntensity = p.dof[1], p.dof[2], p.dof[3], p.dof[4] end
		local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmo and p.atmo then
			atmo.Density, atmo.Offset, atmo.Haze = p.atmo[1], p.atmo[2], p.atmo[3]
			if p.atmo[4] then atmo.Color = p.atmo[4] end
			if p.atmo[5] then atmo.Decay = p.atmo[5] end
		end
	end
	local function restoreSky()
		if customSky then pcall(function() customSky:Destroy() end) customSky = nil end
		for _, s in ipairs(hiddenSkies) do if s and s.Parent == nil then s.Parent = Lighting end end
		table.clear(hiddenSkies)
	end
	local function applySky(name)
		restoreSky()
		local def = SKIES[name]
		if not def then return end
		for _, c in ipairs(Lighting:GetChildren()) do
			if c:IsA("Atmosphere") then pcall(function() c:Destroy() end)
			elseif c:IsA("Sky") then hiddenSkies[#hiddenSkies + 1] = c c.Parent = nil end
		end
		customSky = new("Sky", { Name = "FoxSky", SkyboxBk = "rbxassetid://" .. def.Bk, SkyboxDn = "rbxassetid://" .. def.Dn,
			SkyboxFt = "rbxassetid://" .. def.Ft, SkyboxLf = "rbxassetid://" .. def.Lf, SkyboxRt = "rbxassetid://" .. def.Rt,
			SkyboxUp = "rbxassetid://" .. def.Up, CelestialBodiesShown = true, SunAngularSize = 0, MoonAngularSize = 0, StarCount = 3000 }, Lighting)
	end
	task.spawn(function()
		while alive() do
			task.wait(0.4)
			if X.Shader ~= appliedShader then appliedShader = X.Shader pcall(applyShader, appliedShader) end
			if X.Skybox ~= appliedSky then appliedSky = X.Skybox pcall(applySky, appliedSky) end
			if X.Reflect ~= appliedReflect then
				appliedReflect = X.Reflect
				local s = math.clamp(tonumber(X.Reflect) or 1, 0, 1)
				Lighting.EnvironmentSpecularScale = s
				Lighting.EnvironmentDiffuseScale = s
			end
		end
	end)
	onCleanup(function()
		restoreSky()
		for _, e in pairs(fx) do pcall(function() e:Destroy() end) end
		for k, v in pairs(orig) do pcall(function() Lighting[k] = v end) end
	end)
end, function(e) warn("[Forge MM2] Foxname extras error: " .. tostring(e)) end)


-- Misc
local menuOpen = false
local function setMenu(open)
	if Hop.embedded then open = false end
	menuOpen = open
	if open then
		Main.Visible = true
		tween(Main, 0.3, { GroupTransparency = 0 })
		tween(MainScale, 0.3, { Scale = baseScale }, Enum.EasingStyle.Back)
	else
		tween(Main, 0.2, { GroupTransparency = 1 })
		tween(MainScale, 0.2, { Scale = baseScale * 0.92 })
		task.delay(0.22, function()
			if not menuOpen then Main.Visible = false end
		end)
	end
end

addSection(miscPage, "Customization")
FN.addSwatches(miscPage)
addSection(miscPage, "Panic / killswitch")
addCycle(miscPage, "Panic Key", { "End", "Delete", "Insert", "RightControl" }, "End", function(v) PanicKey = Enum.KeyCode[v] end)
addButton(miscPage, "PANIC (restore + destroy GUI)", unload)
addInfo(miscPage, "Panic reverts every change, stops all loops and removes the GUI. It does not make you undetectable.")
addSection(miscPage, "Interface")
addButton(miscPage, "Hide Menu", function() setMenu(false) end)
addButton(miscPage, "Unload Forge MM2", unload)

selectTab("ESP")
CloseBtn.Activated:Connect(function() setMenu(false) end)

-- Floating logo button (draggable, toggles the menu)
local Mini = logoImage("ImageButton", {
	Name = "ForgeToggle", AutoButtonColor = false, Size = UDim2.fromOffset(46, 46),
	Position = UDim2.new(0, 14, 0.5, -23), BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.15,
	Visible = false, ZIndex = 10,
}, Gui)
corner(Mini, 23)
themed(stroke(Mini, THEME.Accent, 0.35, 2), "Color", "Accent")
local miniState = makeDraggable(Mini, Mini)
Mini.Activated:Connect(function()
	if not miniState.Moved then setMenu(not menuOpen) end
end)

do -- Quick Hop button (scoped: the main chunk is close to Lua's 200-local limit)
-- Auto-height note label (addInfo has a fixed height and clips long text)
function Hop.note(page, text)
	return new("TextLabel", {
		Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.Sub, TextWrapped = true,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	}, page)
end
--// Quick Hop button (floating, draggable, always one tap away) ------------------------------------------------
local HopBtn = new("TextButton", {
	Name = "ForgeHopButton", Text = "HOP", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = THEME.Accent,
	AutoButtonColor = false, Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 14, 0.5, 34),
	BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.15, Visible = false, ZIndex = 10,
}, Gui)
corner(HopBtn, 23)
themed(HopBtn, "TextColor3", "Accent")
themed(stroke(HopBtn, THEME.Accent, 0.35, 2), "Color", "Accent")
local hopBtnState = makeDraggable(HopBtn, HopBtn)
Hop.setText = function(text) HopBtn.Text = text end
local function syncHopBtn() HopBtn.Visible = Mini.Visible and Config.UI.HopButton end
track(Mini:GetPropertyChangedSignal("Visible"):Connect(syncHopBtn))
HopBtn.Activated:Connect(function()
	if not hopBtnState.Moved then hopServer() end
end)
syncHopBtn()

addSection(miscPage, "Quick access")
addToggle(miscPage, "Quick Hop Button", Config.UI.HopButton, function(v)
	Config.UI.HopButton = v
	syncHopBtn()
end, "UI.HopButton")
Hop.note(miscPage, "HOP (under the logo, draggable) jumps to the lowest-ping server with room.")
Hop.note(miscPage, "Chat commands (also /forge or /fg): every toggle, slider, dropdown and button has one. Type /e <setting name> [on|off|value], e.g. /e walk speed 50 or /e noclip off; names ignore case, spaces and dashes, and a unique start is enough. /e cmds lists tabs, /e cmds <tab> lists that tab's settings, /e tab <name> opens a tab. Shortcuts: hide, show, menu, reset (everything off, menu kept), esp, aim, silent, noclip, fb, dodge, hop, rejoin, panic, help.")
end -- Quick Hop button

do -- Chat commands
local C = {} -- all chat-command state lives in this one table (keeps the file under Lua's 200-local limit)
--// Chat commands ------------------------------------------------------------------------------------------------
-- Works as "/e <cmd>", "/forge <cmd>" or "/fg <cmd>". Everything is local - nothing is sent to other players.
C.RESET_PATHS = {
	"ESP.Murderer", "ESP.Sheriff", "ESP.Innocent", "ESP.Gun", "ESP.Tracers", "Aim.Enabled", "Silent.Enabled", "Auto.Enabled",
	"Hitbox.Enabled", "Reach.Enabled", "Move.WalkEnabled", "Move.JumpEnabled", "Move.InfJump", "Move.Noclip",
	"Move.AutoGun", "Kill.Enabled", "World.Fullbright", "World.NoFog", "World.FPS", "AntiAim.Enabled",
	"Cosmetic.Trail", "Spectate.Enabled", "Dodge.Enabled",
}
C.ESP_PATHS = { "ESP.Murderer", "ESP.Sheriff", "ESP.Innocent", "ESP.Gun" }
C.ESP_ALIAS = {
	murderer = "ESP.Murderer", murd = "ESP.Murderer", m = "ESP.Murderer",
	sheriff = "ESP.Sheriff", sher = "ESP.Sheriff", s = "ESP.Sheriff",
	innocent = "ESP.Innocent", innos = "ESP.Innocent", inno = "ESP.Innocent",
	gun = "ESP.Gun", g = "ESP.Gun", tracers = "ESP.Tracers", tracer = "ESP.Tracers", t = "ESP.Tracers",
}

function C.say(text) chatSay("[Forge] " .. text, THEME.White) end

-- Sets a config value, refreshes its menu switch and runs the same side effects the menu toggle would
function C.setFeature(path, v)
	FN.setPath(Config, path, v)
	local setter = ControlRegistry[path]
	if setter then pcall(setter, v) end
	if path == "Move.Noclip" then
		if not v then pcall(restoreNoclip) end
	elseif path == "World.FPS" then
		pcall(setFPS, v)
	elseif path:sub(1, 6) == "World." then
		pcall(applyWorld)
	end
end

function C.toggleFeature(path, label)
	local v = not getPath(Config, path)
	C.setFeature(path, v)
	C.say(label .. (v and ": ON" or ": OFF"))
end

function C.resetAll()
	for _, path in ipairs(C.RESET_PATHS) do C.setFeature(path, false) end
	pcall(updateMovement)
	pcall(restoreNoclip)
	pcall(updateReach)
	pcall(updateAntiAim)
	pcall(updateSpectate)
	for plr in pairs(HB) do pcall(restoreHitbox, plr) end
	for handle, trail in pairs(TrailStore) do pcall(function() trail:Destroy() end) TrailStore[handle] = nil end
	pcall(removeGunESP)
	pcall(applyWorld)
	pcall(setFPS, false)
	C.say("all features reset (menu kept)")
end

C.CHAT_HELP = "any setting by name: /e <name> [on|off|value] (e.g. /e walk speed 50) | /e cmds [tab] lists them | /e tab <name> | hide show menu reset esp aim silent noclip fb dodge hop rejoin panic"

C.ChatCommands = {
	hide   = function() Gui.Enabled = not Gui.Enabled; C.say(Gui.Enabled and "UI shown" or "UI hidden (type the same command to bring it back)") end,
	show   = function() Gui.Enabled = true; C.say("UI shown") end,
	menu   = function() Gui.Enabled = true; setMenu(not menuOpen) end,
	reset  = function() C.resetAll() end,
	esp    = function(arg)
		if arg ~= "" then
			local path = C.ESP_ALIAS[arg]
			if path then C.toggleFeature(path, "ESP " .. arg) else C.say("esp options: murd, sheriff, gun, tracers") end
			return
		end
		local anyOn = false
		for _, p in ipairs(C.ESP_PATHS) do if getPath(Config, p) then anyOn = true end end
		for _, p in ipairs(C.ESP_PATHS) do C.setFeature(p, not anyOn) end
		C.say("ESP: " .. (anyOn and "OFF" or "ON"))
	end,
	aim    = function() C.toggleFeature("Aim.Enabled", "Aimlock") end,
	silent = function() C.toggleFeature("Silent.Enabled", "Silent aim") end,
	noclip = function() C.toggleFeature("Move.Noclip", "Noclip") end,
	fb     = function() C.toggleFeature("World.Fullbright", "Fullbright") end,
	dodge  = function() C.toggleFeature("Dodge.Enabled", "Auto dodge") end,
	tab    = function(arg)
		local want = (arg:lower():gsub("[^%w]", ""))
		if want == "" then C.say("usage: /e tab <name>  (see /e cmds)") return end
		for name in pairs(pages) do
			if (name:lower():gsub("[^%w]", "")):sub(1, #want) == want then
				Gui.Enabled = true
				setMenu(true)
				selectTab(name)
				C.say("opened " .. name)
				return
			end
		end
		C.say("no such tab")
	end,
	cmds   = function(arg)
		local want = (arg:lower():gsub("[^%w]", ""))
		task.spawn(function()
			if want == "" then
				local seen, names = {}, {}
				for _, e in ipairs(Hop.cmds) do
					if not seen[e.page] then seen[e.page] = true; names[#names + 1] = e.page end
				end
				C.say("tabs: " .. table.concat(names, ", "))
				C.say("/e cmds <tab> lists a tab's settings. Use any setting by name: /e <name> [on|off|value]. Example: /e walk speed 50")
				return
			end
			local list = {}
			for _, e in ipairs(Hop.cmds) do
				if (e.page:lower():gsub("[^%w]", "")):sub(1, #want) == want then
					list[#list + 1] = (e.label:lower():gsub("[^%w]+", "-"):gsub("^%-+", ""):gsub("%-+$", ""))
				end
			end
			if #list == 0 then C.say("no such tab") return end
			local line = ""
			for _, name in ipairs(list) do
				if #line + #name > 170 then
					C.say(line)
					line = ""
					task.wait(0.4)
				end
				line = line .. (line == "" and "" or ", ") .. name
			end
			if line ~= "" then C.say(line) end
		end)
	end,
	hop    = function() hopServer() end,
	rejoin = function() C.say("rejoining..."); rejoinServer() end,
	panic  = function() unload() end,
	help   = function() C.say(C.CHAT_HELP) end,
}

C.lastText, C.lastAt = nil, 0

-- Finds a UI control from the typed words. Longest word-run wins; exact name beats prefix. Names ignore case/spaces/dashes.
function C.findControl(tokens, rawTokens, exactOnly, minN)
	local ambiguous
	for n = #tokens, minN, -1 do
		local typed = (table.concat(tokens, "", 1, n):gsub("[^%w]", ""))
		if typed ~= "" then
			local hit, partial = nil, {}
			for _, e in ipairs(Hop.cmds) do
				if e.key == typed then
					hit = hit or e
				elseif not exactOnly and #typed >= 3 and e.key:sub(1, #typed) == typed then
					partial[#partial + 1] = e
				end
			end
			local found = hit or (#partial == 1 and partial[1]) or nil
			if found then
				return found, table.concat(tokens, " ", n + 1), table.concat(rawTokens, " ", n + 1)
			end
			if #partial > 1 and not ambiguous then
				ambiguous = {}
				for i = 1, math.min(5, #partial) do ambiguous[i] = partial[i].label end
			end
		end
	end
	return nil, nil, nil, ambiguous
end

-- returns true when the text was one of our commands
function C.runChatCommand(raw)
	if type(raw) ~= "string" then return false end
	local clean = (raw:gsub("^%s+", ""))
	local text = clean:lower()
	local rest = text:match("^/e%s+(.-)%s*$") or text:match("^/forge%s*(.-)%s*$") or text:match("^/fg%s*(.-)%s*$")
	if not rest then return false end
	local rawRest = clean:match("^/[eE]%s+(.-)%s*$") or clean:match("^/[fF][oO][rR][gG][eE]%s*(.-)%s*$") or clean:match("^/[fF][gG]%s*(.-)%s*$") or ""
	local tokens, rawTokens = {}, {}
	for w in rest:gmatch("%S+") do tokens[#tokens + 1] = w end
	for w in rawRest:gmatch("%S+") do rawTokens[#rawTokens + 1] = w end
	local cmd = tokens[1] or "help"
	local arg = table.concat(tokens, " ", 2)
	local isForge = text:match("^/forge") or text:match("^/fg")

	local handler
	if #tokens >= 2 then -- multi-word setting names ("walk speed 50") beat the one-word shortcuts
		local e, a, ra = C.findControl(tokens, rawTokens, true, 2)
		if e then handler = function() return e.run(a, ra) end end
	end
	if not handler and C.ChatCommands[cmd] then
		local fn = C.ChatCommands[cmd]
		handler = function() return fn(arg) end
	end
	if not handler then
		local e, a, ra, amb = C.findControl(tokens, rawTokens, false, 1)
		if e then
			handler = function() return e.run(a, ra) end
		elseif amb then
			C.say("did you mean: " .. table.concat(amb, " | ") .. " ?")
			return true
		end
	end
	if not handler then
		if isForge then C.say("unknown command - try /e cmds") end
		return false
	end

	-- the same message can arrive through more than one chat hook; only run it once
	if text == C.lastText and os.clock() - C.lastAt < 0.5 then return true end
	C.lastText, C.lastAt = text, os.clock()
	local ok, res = pcall(handler)
	if not ok then
		warn("[Forge MM2] chat command error:", res)
	elseif type(res) == "string" and res ~= "" then
		C.say(res)
	end
	return true
end

-- Legacy chat (and some TextChatService setups) report your own messages through Player.Chatted
track(LP.Chatted:Connect(function(msg) C.runChatCommand(msg) end))
pcall(function() -- newer TextChatService event for messages you send (skipped if the engine doesn't have it)
	track(TextChatService.SendingMessage:Connect(function(m) C.runChatCommand(m.Text) end))
end)

-- TextChatService: register real slash commands. "/e" is Roblox's emote command, so while Forge is loaded we take
-- it over, run our commands, and forward anything else to Humanoid:PlayEmote so emotes keep working.
pcall(function()
	if TextChatService.ChatVersion ~= Enum.ChatVersion.TextChatService then return end
	local function register(name, primary, secondary, onUnhandled)
		local cmd = Instance.new("TextChatCommand")
		cmd.Name, cmd.PrimaryAlias, cmd.SecondaryAlias = name, primary, secondary or ""
		cmd.Triggered:Connect(function(_, text)
			if not C.runChatCommand(text) and onUnhandled then onUnhandled(text) end
		end)
		cmd.Parent = TextChatService
		track({ Disconnect = function() cmd:Destroy() end })
	end
	register("ForgeCommand", "/forge", "/fg")

	local builtin = TextChatService:FindFirstChild("RBXEmoteCommand")
	if builtin and builtin:IsA("TextChatCommand") then
		local wasEnabled = builtin.Enabled
		builtin.Enabled = false
		track({ Disconnect = function() builtin.Enabled = wasEnabled end })
		register("ForgeEmoteBridge", "/e", "/emote", function(text)
			local emote = text:match("^/%a+%s+(.-)%s*$")
			local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			if emote and hum then pcall(function() hum:PlayEmote(emote) end) end
		end)
	end
end)
end -- Quick Hop / chat commands

do -- Visuals: post-processing, shadows, skyboxes (one table + one page local keeps us under the local limit)
local V = { fx = nil, ov = nil, stash = {}, captured = false, sig = "" }
local rgb = Color3.fromRGB
local pg = makePage("Visuals", 10)

V.PRESET_NAMES = { "Off", "Cinematic", "Retro VHS", "Neon", "Noir" }
V.PRESETS = {
	["Cinematic"] = { Bloom = 1.6, Contrast = 0.25, Saturation = 0.15, Blur = 0,   Scan = false, Aber = false, Vig = true, Tint = rgb(255, 250, 245), Rays = 0.12, Thresh = 0.85 },
	["Retro VHS"] = { Bloom = 0.6, Contrast = 0.1,  Saturation = -0.2, Blur = 1.5, Scan = true,  Aber = true,  Vig = true, Tint = rgb(255, 232, 215), Rays = 0,    Thresh = 0.9 },
	["Neon"]      = { Bloom = 2.4, Contrast = 0.35, Saturation = 0.6,  Blur = 0,   Scan = false, Aber = true,  Vig = true, Tint = rgb(255, 225, 255), Rays = 0.05, Thresh = 0.7 },
	["Noir"]      = { Bloom = 0.5, Contrast = 0.45, Saturation = -1,   Blur = 0,   Scan = false, Aber = false, Vig = true, Tint = rgb(240, 240, 245), Rays = 0,    Thresh = 0.95 },
}
V.CONTROL_PATHS = { "Visual.Enabled", "Visual.Bloom", "Visual.Contrast", "Visual.Saturation", "Visual.Blur",
	"Visual.Scanlines", "Visual.Aberration", "Visual.Vignette" }

function V.refreshControls(paths)
	for _, path in ipairs(paths) do
		local setter = ControlRegistry[path]
		if setter then pcall(setter, getPath(Config, path)) end
	end
end

--// Post-processing effects (live in Lighting, client-side only)
function V.ensureFX()
	if V.fx and V.fx.Bloom.Parent then return end
	local function mk(class, name)
		local old = Lighting:FindFirstChild(name)
		if old then old:Destroy() end
		local e = Instance.new(class)
		e.Name, e.Enabled = name, false
		e.Parent = Lighting
		return e
	end
	V.fx = {
		Bloom = mk("BloomEffect", "ForgeFX_Bloom"), CC = mk("ColorCorrectionEffect", "ForgeFX_CC"),
		Blur = mk("BlurEffect", "ForgeFX_Blur"), Rays = mk("SunRaysEffect", "ForgeFX_Rays"),
	}
end

--// Screen overlays: scanlines, vignette, edge colour fringing (no assets needed)
function V.ensureOverlay()
	if V.ov and V.ov.Gui.Parent then return V.ov end
	local sg = Instance.new("ScreenGui")
	sg.Name, sg.IgnoreGuiInset, sg.ResetOnSpawn, sg.DisplayOrder = "ForgeFX", true, false, 50
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
	sg.Parent = Gui.Parent
	local ov = { Gui = sg }
	local function layer()
		local f = Instance.new("Frame")
		f.BackgroundTransparency, f.BorderSizePixel, f.Size, f.Visible = 1, 0, UDim2.fromScale(1, 1), false
		f.Parent = sg
		return f
	end
	ov.Scan, ov.Vig, ov.Aber = layer(), layer(), layer()

	for i = 0, 179 do
		local l = Instance.new("Frame")
		l.BackgroundColor3, l.BackgroundTransparency, l.BorderSizePixel = Color3.new(0, 0, 0), 0.8, 0
		l.Position, l.Size = UDim2.fromScale(0, i / 180), UDim2.new(1, 0, 0, 2)
		l.Parent = ov.Scan
	end
	local band = Instance.new("Frame")
	band.BackgroundColor3, band.BorderSizePixel, band.Size = Color3.new(1, 1, 1), 0, UDim2.fromScale(1, 0.08)
	local bg = Instance.new("UIGradient")
	bg.Rotation = 90
	bg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.9), NumberSequenceKeypoint.new(1, 1) })
	bg.Parent = band
	band.Parent = ov.Scan
	ov.Band = band

	local function edge(parent, pos, size, anchor, rot, color, a)
		local f = Instance.new("Frame")
		f.BackgroundColor3, f.BorderSizePixel, f.Position, f.Size, f.AnchorPoint = color, 0, pos, size, anchor
		local g = Instance.new("UIGradient")
		g.Rotation = rot
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = f
		f.Parent = parent
	end
	local black = Color3.new(0, 0, 0)
	edge(ov.Vig, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.22), Vector2.new(0, 0), 90, black, 0.35)
	edge(ov.Vig, UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.22), Vector2.new(0, 1), 270, black, 0.35)
	edge(ov.Vig, UDim2.fromScale(0, 0), UDim2.fromScale(0.16, 1), Vector2.new(0, 0), 0, black, 0.4)
	edge(ov.Vig, UDim2.fromScale(1, 0), UDim2.fromScale(0.16, 1), Vector2.new(1, 0), 180, black, 0.4)
	edge(ov.Aber, UDim2.fromScale(0, 0), UDim2.fromScale(0.07, 1), Vector2.new(0, 0), 0, rgb(255, 0, 90), 0.55)
	edge(ov.Aber, UDim2.fromScale(1, 0), UDim2.fromScale(0.07, 1), Vector2.new(1, 0), 180, rgb(0, 230, 255), 0.55)
	V.ov = ov
	return ov
end

track(RunService.RenderStepped:Connect(function()
	local ov = V.ov
	if ov and ov.Scan.Visible then
		ov.Band.Position = UDim2.fromScale(0, (os.clock() * 0.1) % 1.15 - 0.1) -- slow VHS tracking bar
	end
end))

function V.applyOverlay(on)
	local c = Config.Visual
	if not on and not V.ov then return end
	local ov = V.ensureOverlay()
	ov.Scan.Visible = on and c.Scanlines
	ov.Vig.Visible = on and c.Vignette
	ov.Aber.Visible = on and c.Aberration
end

--// Shadows
function V.applyShadows()
	local mode = Config.Visual.Shadows
	if mode == "Default" then
		if V.shadowOrig then
			pcall(function() Lighting.GlobalShadows, Lighting.ShadowSoftness = V.shadowOrig[1], V.shadowOrig[2] end)
			V.shadowOrig = nil
		end
		return
	end
	pcall(function()
		if not V.shadowOrig then V.shadowOrig = { Lighting.GlobalShadows, Lighting.ShadowSoftness } end
		if mode == "Hard" then
			Lighting.GlobalShadows, Lighting.ShadowSoftness = true, 0
		elseif mode == "Soft" then
			Lighting.GlobalShadows, Lighting.ShadowSoftness = true, 1
		else
			Lighting.GlobalShadows = false
		end
	end)
end

--// Sky / atmosphere presets
V.SKY_NAMES = { "Off", "Cyberpunk", "Deep Space", "Sunset Pink", "Midnight", "Custom ID" }
V.LPROPS = { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom", "FogColor" }
V.FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
V.SKIES = {
	["Cyberpunk"] = {
		L = { ClockTime = 21.5, Brightness = 1.4, Ambient = rgb(70, 25, 120), OutdoorAmbient = rgb(100, 40, 170),
			ColorShift_Top = rgb(255, 0, 170), ColorShift_Bottom = rgb(0, 220, 255), FogColor = rgb(40, 10, 70) },
		A = { Color = rgb(190, 70, 255), Decay = rgb(70, 0, 130), Density = 0.45, Haze = 1.8, Glare = 0.2, Offset = 0.25 },
		Stars = 1500, Bodies = false,
	},
	["Deep Space"] = {
		L = { ClockTime = 0, Brightness = 0.6, Ambient = rgb(10, 12, 28), OutdoorAmbient = rgb(25, 30, 60),
			ColorShift_Top = rgb(0, 0, 0), ColorShift_Bottom = rgb(0, 0, 0), FogColor = rgb(0, 0, 0) },
		A = { Color = rgb(10, 10, 30), Decay = rgb(0, 0, 0), Density = 0, Haze = 0, Glare = 0, Offset = 0 },
		Stars = 5000, Bodies = false,
	},
	["Sunset Pink"] = {
		L = { ClockTime = 18.2, Brightness = 2, Ambient = rgb(150, 90, 120), OutdoorAmbient = rgb(230, 130, 170),
			ColorShift_Top = rgb(255, 150, 190), ColorShift_Bottom = rgb(255, 190, 150), FogColor = rgb(255, 170, 200) },
		A = { Color = rgb(255, 170, 200), Decay = rgb(255, 110, 150), Density = 0.35, Haze = 1.2, Glare = 0.6, Offset = 0.1 },
		Stars = 0, Bodies = true,
	},
	["Midnight"] = {
		L = { ClockTime = 0, Brightness = 0, Ambient = rgb(6, 6, 10), OutdoorAmbient = rgb(10, 10, 16),
			ColorShift_Top = rgb(0, 0, 0), ColorShift_Bottom = rgb(0, 0, 0), FogColor = rgb(0, 0, 0) },
		A = { Color = rgb(0, 0, 0), Decay = rgb(0, 0, 0), Density = 0, Haze = 0, Glare = 0, Offset = 0 },
		Stars = 0, Bodies = false,
	},
}

function V.restoreSky()
	if not V.captured then return end
	V.captured = false
	pcall(function() for prop, val in pairs(V.lightOrig) do Lighting[prop] = val end end)
	pcall(function()
		if V.atmoMade then
			if V.atmo then V.atmo:Destroy() end
		elseif V.atmo and V.atmoOrig then
			for prop, val in pairs(V.atmoOrig) do V.atmo[prop] = val end
		end
	end)
	V.atmo, V.atmoOrig, V.atmoMade = nil, nil, false
	if V.mySky then pcall(function() V.mySky:Destroy() end) V.mySky = nil end
	for sky in pairs(V.stash) do
		pcall(function() sky.Parent = Lighting end)
		V.stash[sky] = nil
	end
end

function V.applySky()
	local name = Config.Visual.Sky
	local def = V.SKIES[name]
	if name == "Off" or (not def and name ~= "Custom ID") then
		V.restoreSky()
		return
	end
	pcall(function()
		if not V.captured then
			V.captured, V.lightOrig = true, {}
			for _, prop in ipairs(V.LPROPS) do V.lightOrig[prop] = Lighting[prop] end
			V.atmo = Lighting:FindFirstChildOfClass("Atmosphere")
			if V.atmo then
				local a = V.atmo
				V.atmoOrig = { Color = a.Color, Decay = a.Decay, Density = a.Density, Haze = a.Haze, Glare = a.Glare, Offset = a.Offset }
				V.atmoMade = false
			else
				V.atmoMade = true
			end
		end
		-- hide the map's own skyboxes (a new one can appear every round)
		for _, ch in ipairs(Lighting:GetChildren()) do
			if ch:IsA("Sky") and ch ~= V.mySky then
				V.stash[ch] = true
				ch.Parent = nil
			end
		end
		if not V.mySky or V.mySky.Parent ~= Lighting then
			V.mySky = Instance.new("Sky")
			V.mySky.Name = "ForgeSky"
			V.mySky.Parent = Lighting
		end
		local tex = ""
		if name == "Custom ID" then
			local id = (tostring(Config.Visual.SkyId or ""):gsub("%D", ""))
			if id ~= "" then tex = "rbxassetid://" .. id end
		end
		for _, face in ipairs(V.FACES) do V.mySky[face] = tex end
		V.mySky.StarCount = def and def.Stars or 0
		V.mySky.CelestialBodiesShown = def and def.Bodies or false
		if def then
			for prop, val in pairs(def.L) do Lighting[prop] = val end
			if not V.atmo or not V.atmo.Parent then
				V.atmo = Instance.new("Atmosphere")
				V.atmo.Name = "ForgeAtmo"
				V.atmo.Parent = Lighting
				V.atmoMade = true
			end
			for prop, val in pairs(def.A) do V.atmo[prop] = val end
		end
	end)
end

function V.apply()
	local c = Config.Visual
	local on = c.Enabled
	pcall(function()
		if on then
			V.ensureFX()
			local p = V.PRESETS[c.Preset] or {}
			local fx = V.fx
			fx.Bloom.Enabled, fx.Bloom.Intensity, fx.Bloom.Size, fx.Bloom.Threshold = c.Bloom > 0.01, c.Bloom, 40, p.Thresh or 0.85
			fx.CC.Enabled = true
			fx.CC.Contrast, fx.CC.Saturation, fx.CC.TintColor = c.Contrast, c.Saturation, p.Tint or rgb(255, 255, 255)
			fx.Blur.Enabled, fx.Blur.Size = c.Blur > 0.05, c.Blur
			fx.Rays.Enabled, fx.Rays.Intensity = (p.Rays or 0) > 0, p.Rays or 0
		elseif V.fx then
			for _, e in pairs(V.fx) do e.Enabled = false end
		end
	end)
	pcall(V.applyOverlay, on)
	V.applyShadows()
	V.applySky()
end

function V.pickPreset(name)
	local c = Config.Visual
	c.Preset = name
	local p = V.PRESETS[name]
	if p then
		c.Enabled = true
		c.Bloom, c.Contrast, c.Saturation, c.Blur = p.Bloom, p.Contrast, p.Saturation, p.Blur
		c.Scanlines, c.Aberration, c.Vignette = p.Scan, p.Aber, p.Vig
	else
		c.Enabled = false
	end
	V.refreshControls(V.CONTROL_PATHS)
	V.apply()
end

function V.destroy()
	pcall(function()
		local c = Config.Visual
		c.Enabled, c.Sky, c.Shadows = false, "Off", "Default"
	end)
	pcall(V.restoreSky)
	pcall(V.applyShadows)
	if V.fx then for _, e in pairs(V.fx) do pcall(function() e:Destroy() end) end V.fx = nil end
	if V.ov then pcall(function() V.ov.Gui:Destroy() end) V.ov = nil end
end
track({ Disconnect = V.destroy })

-- Re-applies when a config file is loaded, and re-asserts the sky because the map can reset Lighting each round
task.spawn(function()
	while Gui.Parent do
		task.wait(1)
		local c = Config.Visual
		local sig = table.concat({ tostring(c.Enabled), c.Preset, tostring(c.Bloom), tostring(c.Contrast), tostring(c.Saturation),
			tostring(c.Blur), tostring(c.Scanlines), tostring(c.Aberration), tostring(c.Vignette), c.Shadows, c.Sky, tostring(c.SkyId) }, "|")
		if sig ~= V.sig then
			V.sig = sig
			V.apply()
		elseif c.Sky ~= "Off" then
			V.applySky()
		end
	end
end)

-- UI
addSection(pg, "Post-processing")
addCycle(pg, "Look Preset", V.PRESET_NAMES, Config.Visual.Preset, function(v) V.pickPreset(v) end, "Visual.Preset")
addToggle(pg, "Enable Effects", Config.Visual.Enabled, function(v) Config.Visual.Enabled = v; V.apply() end, "Visual.Enabled")
addSlider(pg, "Bloom", 0, 3, Config.Visual.Bloom, 0.05, function(v) Config.Visual.Bloom = v; V.apply() end, "Visual.Bloom")
addSlider(pg, "Contrast", -1, 1, Config.Visual.Contrast, 0.05, function(v) Config.Visual.Contrast = v; V.apply() end, "Visual.Contrast")
addSlider(pg, "Saturation", -1, 1, Config.Visual.Saturation, 0.05, function(v) Config.Visual.Saturation = v; V.apply() end, "Visual.Saturation")
addSlider(pg, "Blur", 0, 12, Config.Visual.Blur, 0.5, function(v) Config.Visual.Blur = v; V.apply() end, "Visual.Blur")
addToggle(pg, "VHS Scanlines", Config.Visual.Scanlines, function(v) Config.Visual.Scanlines = v; V.apply() end, "Visual.Scanlines")
addToggle(pg, "Colour Fringe (aberration look)", Config.Visual.Aberration, function(v) Config.Visual.Aberration = v; V.apply() end, "Visual.Aberration")
addToggle(pg, "Vignette", Config.Visual.Vignette, function(v) Config.Visual.Vignette = v; V.apply() end, "Visual.Vignette")
Hop.note(pg, "Everything here is local to your screen. Roblox scripts can't run custom shaders, so 'aberration' is a red/cyan edge-fringe overlay on top of bloom + colour grading, not a true lens effect.")
addSection(pg, "Shadows")
addCycle(pg, "Shadow Style", { "Default", "Hard", "Soft", "No Shadows" }, Config.Visual.Shadows, function(v) Config.Visual.Shadows = v; V.apply() end, "Visual.Shadows")
addSection(pg, "Skybox & lighting")
addCycle(pg, "Atmosphere", V.SKY_NAMES, Config.Visual.Sky, function(v) Config.Visual.Sky = v; V.apply() end, "Visual.Sky")
addInput(pg, "Custom sky image ID (use with 'Custom ID')", Config.Visual.SkyId, "e.g. 1234567890", function(t)
	Config.Visual.SkyId = (t:gsub("%D", ""))
	V.apply()
end, "Visual.SkyId")
Hop.note(pg, "Presets recolour the sky, ambient light, fog and atmosphere (no downloaded assets). 'Custom ID' puts one image on all six sky faces. Fullbright overrides ambient light while both are on.")
addButton(pg, "Reset All Visuals", function()
	Config.Visual.Sky, Config.Visual.Shadows = "Off", "Default"
	V.refreshControls({ "Visual.Sky", "Visual.Shadows" })
	V.pickPreset("Off")
end)
V.apply()
end -- Visuals

do -- Trade evaluator
local T = {}
local pg = makePage("Trade", 11)

function T.norm(s) return (tostring(s):lower():gsub("[^%w]", "")) end

function T.num(str)
	local n, suf = tostring(str):match("^%s*([%d%.]+)%s*([kKmM]?)%s*$")
	n = tonumber(n)
	if not n then return nil end
	suf = (suf or ""):lower()
	if suf == "k" then n = n * 1e3 elseif suf == "m" then n = n * 1e6 end
	return n
end

function T.fmt(n)
	local s = tostring(math.floor(n + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

-- "name=value, name=value" (k/m suffixes allowed) -> { normalisedName = value }
function T.parseValues(str)
	local map = {}
	for part in tostring(str):gmatch("[^,;\n]+") do
		local name, val = part:match("^%s*(.-)%s*[=:]%s*(.-)%s*$")
		local n = name and T.num(val)
		if name and name ~= "" and n then map[T.norm(name)] = n end
	end
	return map
end

function T.lookup(map, key)
	if key == "" then return nil end
	if map[key] then return map[key] end
	local best, bestLen = nil, 0
	for k, v in pairs(map) do
		if #k >= 3 and #k > bestLen and (k:find(key, 1, true) or key:find(k, 1, true)) then
			best, bestLen = v, #k
		end
	end
	return best
end

-- "Harvester, Luger x2, 3x Knife, Godly=450" -> total value, unknown item names
function T.offer(str, vals)
	local total, unknown, count = 0, {}, 0
	for part in tostring(str):gmatch("[^,;\n]+") do
		local tok = part:match("^%s*(.-)%s*$")
		if tok ~= "" then
			local name, inline = tok, nil
			local a, b = tok:match("^(.-)%s*[=:]%s*(.-)$")
			if a then name, inline = a, T.num(b) end
			local qty = 1
			local q1, rest = name:match("^(%d+)%s*[xX*]%s*(.+)$")
			if q1 then
				qty, name = tonumber(q1), rest
			else
				local r2, q2 = name:match("^(.-)%s+[xX]%s*(%d+)$")
				if not r2 then r2, q2 = name:match("^(.-)%s*%*%s*(%d+)$") end
				if r2 and r2 ~= "" then name, qty = r2, tonumber(q2) end
			end
			name = name:match("^%s*(.-)%s*$")
			local val = inline or T.lookup(vals, T.norm(name))
			count += qty
			if val then total += val * qty else unknown[#unknown + 1] = name end
		end
	end
	return total, unknown, count
end

function T.evaluate()
	local vals = T.parseValues(T.vbox.Text)
	local giveT, giveU, giveN = T.offer(T.mine.Text, vals)
	local getT, getU, getN = T.offer(T.theirs.Text, vals)
	local c = Config.Trade
	c.Mine, c.Theirs, c.Values = T.mine.Text, T.theirs.Text, T.vbox.Text
	local m = (tonumber(c.Margin) or 10) / 100

	local verdict, color, word
	if giveN == 0 and getN == 0 then
		T.out.Text = "Enter what you give and what you get, plus your item values, then press Evaluate."
		return
	elseif getT >= giveT * (1 + m) and getT > 0 then
		verdict, color, word = "W", "#55ff77", "Win"
	elseif getT <= giveT * (1 - m) then
		verdict, color, word = "L", "#ff5555", "Loss"
	else
		verdict, color, word = "F", "#ffd84d", "Fair"
	end

	local lines = {
		string.format('<font color="%s"><b>%s  -  %s</b></font>', color, verdict, word),
		string.format("You give: <b>%s</b>   |   You get: <b>%s</b>", T.fmt(giveT), T.fmt(getT)),
	}
	if giveT > 0 then
		lines[#lines + 1] = string.format("Difference: %+.1f%%  (fair band +/-%d%%)", (getT - giveT) / giveT * 100, math.floor(m * 100 + 0.5))
	end
	local unk = {}
	for _, n in ipairs(giveU) do unk[#unk + 1] = n end
	for _, n in ipairs(getU) do unk[#unk + 1] = n end
	if #unk > 0 then
		local shown = {}
		for i = 1, math.min(5, #unk) do shown[i] = unk[i] end
		lines[#lines + 1] = string.format('<font color="#ff9f43">No value for: %s%s - counted as 0.</font>',
			table.concat(shown, ", "), #unk > 5 and (" +" .. (#unk - 5) .. " more") or "")
	end
	T.out.Text = table.concat(lines, "\n")
end

addSection(pg, "Trade evaluator")
T.mine = addInput(pg, "You give", Config.Trade.Mine, "Harvester, Luger x2", function() T.evaluate() end, "Trade.Mine")
T.theirs = addInput(pg, "You get", Config.Trade.Theirs, "Icepiercer, 2x Chroma Seer", function() T.evaluate() end, "Trade.Theirs")
T.vbox = addInput(pg, "Item values (name=value, ...)", Config.Trade.Values, "harvester=300, luger=120, seer=1.5k", function() T.evaluate() end, "Trade.Values")
addSlider(pg, "Fair margin (%)", 0, 50, Config.Trade.Margin, 1, function(v) Config.Trade.Margin = v; T.evaluate() end, "Trade.Margin")
addButton(pg, "Evaluate Trade", T.evaluate)
addButton(pg, "Clear Offers", function()
	T.mine.Text, T.theirs.Text = "", ""
	T.evaluate()
end)

local resultBox = new("Frame", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.Panel,
	BackgroundTransparency = 0.35, BorderSizePixel = 0,
}, pg)
corner(resultBox, 8)
new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, resultBox)
T.out = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Gotham,
	TextSize = 13, TextColor3 = THEME.Text, TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top, Text = "",
}, resultBox)
Hop.note(pg, "Item values change often, so the script ships none: type your own list once (it's saved with Save Config). Offers accept quantities like 'Luger x2' or '2x Luger', and a one-off value like 'Godly=450'. Names match loosely. You get at least +margin% = W, within the margin = F, below it = L.")
T.evaluate()
end -- Trade evaluator

do -- Role tracker: pre-round odds + instant live-round confirmation
local R = {
	round = 0, players = {}, phase = "lobby", roles = {}, inst = {}, conns = {}, cards = {},
	startedAt = 0, counted = false, idleSince = nil, WINDOW = 4,
}
local pg = makePage("Tracker", 12)

function R.hex(c)
	return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

function R.get(plr)
	local d = R.players[plr.UserId]
	if not d then
		d = { name = plr.DisplayName, seen = 0, m = 0, s = 0, lastM = 0, lastS = 0, streak = 0, sm = 0, ss = 0 }
		R.players[plr.UserId] = d
	end
	d.name = plr.DisplayName
	return d
end

--// Phase 1: lobby odds. Each role has its own streak (rounds in a row without that role); the longer the wait, the higher the weight.
-- Murderer odds = weight / total weight (they add up to 100%), same for Sheriff.
function R.predict()
	local list, totalM, totalS = {}, 0, 0
	local k = tonumber(Config.Tracker.Weight) or 0.5
	for _, plr in ipairs(Players:GetPlayers()) do
		local d = R.get(plr)
		local e = { plr = plr, d = d, wm = 1 + d.sm * k, ws = 1 + d.ss * k }
		list[#list + 1] = e
		totalM += e.wm
		totalS += e.ws
	end
	for _, e in ipairs(list) do
		e.pm = e.wm / math.max(totalM, 1e-6) * 100
		e.ps = e.ws / math.max(totalS, 1e-6) * 100
	end
	return list
end

function R.who(plr)
	if not plr then return "waiting..." end
	return plr.DisplayName .. (plr == LP and " (you)" or "")
end

function R.render()
	local title, body
	if R.phase == "live" then
		title = "CONFIRMED ROLES"
		body = string.format('<font color="%s"><b>Murderer</b></font>   %s\n<font color="%s"><b>Sheriff</b></font>   %s',
			R.hex(ROLE_COLORS.Murderer), R.who(R.roles.m), R.hex(ROLE_COLORS.Sheriff), R.who(R.roles.s))
	else
		title = "Next Round Predictions"
		local list = R.predict()
		local function top(key, label, col, streakKey)
			local sorted = table.clone(list)
			table.sort(sorted, function(x, y)
				if x[key] ~= y[key] then return x[key] > y[key] end
				return x.d.name < y.d.name
			end)
			local lines = { string.format('<font color="%s"><b>%s</b></font>', R.hex(col), label) }
			for i = 1, math.min(3, #sorted) do
				local e = sorted[i]
				lines[#lines + 1] = string.format('%d. %s  <b>%.0f%%</b>  <font color="#8c8c94">%d round%s without</font>',
					i, R.who(e.plr), e[key], e.d[streakKey], e.d[streakKey] == 1 and "" or "s")
			end
			return table.concat(lines, "\n")
		end
		if #list == 0 then
			body = "No players yet."
		else
			body = string.format('%s\n\n%s\n<font color="#8c8c94">estimate | %d in lobby | %d round%s tracked</font>',
				top("pm", "Likely Murderer", ROLE_COLORS.Murderer, "sm"), top("ps", "Likely Sheriff", ROLE_COLORS.Sheriff, "ss"),
				#list, R.round, R.round == 1 and "" or "s")
		end
	end
	for _, c in ipairs(R.cards) do
		c.title.Text, c.body.Text = title, body
		c.title.TextColor3 = R.phase == "live" and THEME.Accent or THEME.Text
	end
end

--// Phase 2: live round. Roles are known the moment the Knife / Gun lands in a Backpack or Character.
function R.assign(plr, role, silent)
	R.roles[role] = plr
	if silent then -- script loaded mid-round: show roles but don't touch the streaks
		R.counted = true
		R.render()
		return
	end
	if not R.counted then
		R.counted = true
		R.round += 1
		for _, q in ipairs(Players:GetPlayers()) do
			local d = R.get(q)
			d.seen += 1
			if q ~= plr then d.streak += 1 end -- everyone else played another round as Innocent
			if not (q == plr and role == "m") then d.sm += 1 end -- rounds in a row without Murderer
			if not (q == plr and role == "s") then d.ss += 1 end -- rounds in a row without Sheriff
		end
	end
	local d = R.get(plr)
	d.streak = 0 -- the Murderer / Sheriff goes back to 0
	if role == "m" then d.sm = 0 else d.ss = 0 end
	d[role] += 1
	d[role == "m" and "lastM" or "lastS"] = R.round
	Hop.toastAt = os.clock()
	if Config.ESP.Toast then
		notify((role == "m" and "Murderer: " or "Sheriff: ") .. R.who(plr), role == "m" and ROLE_COLORS.Murderer or ROLE_COLORS.Sheriff)
	end
	R.render()
end

function R.begin()
	R.phase, R.startedAt, R.counted, R.idleSince = "live", os.clock(), false, nil
	R.roles, R.inst = {}, {}
end

function R.endRound()
	R.phase, R.roles, R.inst, R.counted, R.idleSince = "lobby", {}, {}, false, nil
	R.render()
end

function R.onTool(plr, inst, silent)
	if not inst:IsA("Tool") then return end
	local role = (inst.Name == "Knife" and "m") or (inst.Name == "Gun" and "s") or nil
	if not role then return end
	if R.phase == "live" then
		local oldM, oldS = R.inst.m, R.inst.s
		local knifeGone = oldM ~= nil and oldM.Parent == nil
		local newRound = (role == "m" and oldM ~= inst and knifeGone)
			or (role == "s" and oldS ~= inst and knifeGone and (oldS == nil or oldS.Parent == nil))
		if newRound then
			R.endRound() -- last round's tools were destroyed and fresh ones appeared
		else
			-- equips move the same Tool between Backpack and Character; a Gun picked up later is a pickup, not a new role
			if R.roles[role] == nil and os.clock() - R.startedAt <= R.WINDOW then
				R.inst[role] = inst
				R.assign(plr, role, silent)
			end
			return
		end
	end
	R.begin()
	R.inst[role] = inst
	R.assign(plr, role, silent)
end

function R.hook(plr, list, container)
	if not container then return end
	list[#list + 1] = container.ChildAdded:Connect(function(ch) R.onTool(plr, ch) end)
end

function R.watch(plr)
	if R.conns[plr] then return end
	local list = {}
	R.conns[plr] = list
	R.hook(plr, list, plr:FindFirstChildOfClass("Backpack"))
	R.hook(plr, list, plr.Character)
	list[#list + 1] = plr.ChildAdded:Connect(function(ch) -- the Backpack is recreated on every respawn
		if ch:IsA("Backpack") then R.hook(plr, list, ch) end
	end)
	list[#list + 1] = plr.CharacterAdded:Connect(function(ch) R.hook(plr, list, ch) end)
end

function R.unwatch(plr)
	local list = R.conns[plr]
	if list then
		for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end
		R.conns[plr] = nil
	end
end

function R.holds(plr, name)
	local bp, ch = plr:FindFirstChildOfClass("Backpack"), plr.Character
	return (bp ~= nil and bp:FindFirstChild(name) ~= nil) or (ch ~= nil and ch:FindFirstChild(name) ~= nil)
end

for _, plr in ipairs(Players:GetPlayers()) do R.watch(plr) end
track(Players.PlayerAdded:Connect(function(plr) R.watch(plr); R.render() end))
track(Players.PlayerRemoving:Connect(function(plr) R.unwatch(plr); task.defer(R.render) end))
track({ Disconnect = function() for plr in pairs(R.conns) do R.unwatch(plr) end end })

-- Script loaded mid-round: pick up whoever already holds a Knife / Gun (no streak changes)
for _, name in ipairs({ "Knife", "Gun" }) do
	for _, plr in ipairs(Players:GetPlayers()) do
		local bp, ch = plr:FindFirstChildOfClass("Backpack"), plr.Character
		local tool = (bp and bp:FindFirstChild(name)) or (ch and ch:FindFirstChild(name))
		if tool then R.onTool(plr, tool, true) end
	end
end

-- Round over once nobody holds a Knife or Gun any more
task.spawn(function()
	while Gui.Parent do
		task.wait(0.5)
		if R.phase == "live" then
			local any = false
			for _, plr in ipairs(Players:GetPlayers()) do
				if R.holds(plr, "Knife") or R.holds(plr, "Gun") then any = true break end
			end
			if any then
				R.idleSince = nil
			else
				R.idleSince = R.idleSince or os.clock()
				if os.clock() - R.idleSince > 4 and os.clock() - R.startedAt > 5 then R.endRound() end
			end
		end
	end
end)

task.spawn(function() -- keeps the lobby list current as players join/leave
	while Gui.Parent do
		task.wait(1)
		R.render()
	end
end)

--// UI: one card on the Tracker tab, one floating card (draggable) on screen
function R.card(parent, width)
	local f = new("Frame", {
		Size = width and UDim2.fromOffset(width, 0) or UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = THEME.Panel, BackgroundTransparency = 0.25, BorderSizePixel = 0,
	}, parent)
	corner(f, 8)
	themed(stroke(f, THEME.Accent, 0.6, 1), "Color", "Accent")
	new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }, f)
	new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	local title = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13,
		TextColor3 = THEME.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = "", LayoutOrder = 1,
	}, f)
	local body = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Gotham,
		TextSize = 12, TextColor3 = THEME.Text, TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, Text = "", LayoutOrder = 2,
	}, f)
	local c = { frame = f, title = title, body = body }
	R.cards[#R.cards + 1] = c
	return c
end

addSection(pg, "Role card")
R.card(pg)
local hud = R.card(Gui, 250)
hud.frame.AnchorPoint, hud.frame.Position, hud.frame.Visible, hud.frame.ZIndex = Vector2.new(1, 0), UDim2.new(1, -14, 0, 64), false, 5
makeDraggable(hud.frame, hud.frame)
function R.syncHud() hud.frame.Visible = Config.Tracker.HUD and Mini.Visible end
track(Mini:GetPropertyChangedSignal("Visible"):Connect(R.syncHud))
R.syncHud()

addToggle(pg, "Role Card HUD", Config.Tracker.HUD, function(v) Config.Tracker.HUD = v; R.syncHud() end, "Tracker.HUD")
addSlider(pg, "Streak Weight", 0, 2, Config.Tracker.Weight, 0.1, function(v) Config.Tracker.Weight = v; R.render() end, "Tracker.Weight")
addButton(pg, "Clear History", function()
	R.players, R.round = {}, 0
	R.render()
end)
Hop.note(pg, "Before a round the card lists who is most likely to be Murderer and who is most likely to be Sheriff, ranked by how many rounds in a row each player has gone without that role, as an estimated % chance (each list adds up to 100%). When the Knife or Gun is handed out it switches to CONFIRMED ROLES and the streaks update. The script can't see how the server really picks roles, so the percentages are a guess, not a guarantee.")
R.render()
end -- Role tracker

do -- Auto dodge (knife stabs + thrown knives)
local D = { last = 0, count = 0, knives = {}, params = RaycastParams.new() }
D.params.FilterType = Enum.RaycastFilterType.Exclude

local function flat(v) return Vector3.new(v.X, 0, v.Z) end

-- True while the murderer's character is playing a stab/slash style animation
function D.isStabbing(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then return false end
	for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
		local n = (t.Name or ""):lower()
		if n:find("stab") or n:find("slash") or n:find("attack") or n:find("swing") or n:find("knife") then
			return true
		end
	end
	return false
end

-- Picks a safe spot to step to: sideways first (randomised), then straight away if allowed. Rejects walls and drops.
function D.pick(myPos, dirFlat, allowAway)
	local right = Vector3.new(-dirFlat.Z, 0, dirFlat.X)
	local opts = { right, -right }
	if math.random() < 0.5 then opts[1], opts[2] = opts[2], opts[1] end
	if allowAway then opts[3] = dirFlat end
	for _, dir in ipairs(opts) do
		local dist = Config.Dodge.Distance
		local wall = workspace:Raycast(myPos, dir * (dist + 1), D.params)
		if wall then dist = math.max(0, wall.Distance - 2) end
		if dist >= 4 then
			local target = myPos + dir * dist
			if workspace:Raycast(target + Vector3.new(0, 3, 0), Vector3.new(0, -14, 0), D.params) then
				return target
			end
		end
	end
	return nil
end

function D.dodge(dirFlat, allowAway)
	local now = os.clock()
	if now - D.last < Config.Dodge.Cooldown then return end
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end
	D.params.FilterDescendantsInstances = { char }
	local target = D.pick(hrp.Position, dirFlat, allowAway)
	if not target then return end
	D.last = now
	hrp.CFrame = CFrame.new(target) * (hrp.CFrame - hrp.CFrame.Position)
	if Config.Dodge.Jump then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
	D.count += 1
	if D.label then D.label.Text = "Dodges this session: " .. D.count end
end

-- Thrown knives: remember loose parts with "knife" in the name that are not held by a player
track(workspace.DescendantAdded:Connect(function(inst)
	if not Config.Dodge.Thrown or not inst:IsA("BasePart") or not inst.Name:lower():find("knife") then return end
	if inst:FindFirstAncestorOfClass("Tool") then return end
	local model = inst:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then return end
	D.knives[inst] = { pos = inst.Position, t = os.clock() }
end))

function D.checkThrown(myPos)
	for part, info in pairs(D.knives) do
		if not part.Parent then
			D.knives[part] = nil
		else
			local now = os.clock()
			local dt = now - info.t
			if dt > 0.016 then
				local vel = (part.Position - info.pos) / dt
				info.pos, info.t = part.Position, now
				if vel.Magnitude > 20 then
					local rel = myPos - part.Position
					local t = rel:Dot(vel) / vel:Dot(vel)
					if t > 0 and t < 0.7 then
						local closest = (part.Position + vel * t - myPos).Magnitude
						if closest < 6 and flat(vel).Magnitude > 1 then
							D.dodge(flat(vel).Unit, false) -- step perpendicular to its flight path
							return
						end
					end
				end
			end
		end
	end
end

track(RunService.RenderStepped:Connect(function()
	if not Config.Dodge.Enabled then return end
	pcall(function()
		local char = LP.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		if Config.Dodge.Thrown then D.checkThrown(hrp.Position) end

		local m = Murderer -- never the local player
		local mchar = m and m.Character
		local mhrp = mchar and mchar:FindFirstChild("HumanoidRootPart")
		local mhum = mchar and mchar:FindFirstChildOfClass("Humanoid")
		if not mhrp or not mhum or mhum.Health <= 0 or not mchar:FindFirstChild("Knife") then return end -- knife must be out

		local away = flat(hrp.Position - mhrp.Position)
		local d = away.Magnitude
		if d > Config.Dodge.Range or d < 0.1 then return end
		away = away.Unit

		local facing = flat(mhrp.CFrame.LookVector):Dot(away) -- > 0: he is facing you
		if facing < 0.3 then return end
		local closing = mhrp.AssemblyLinearVelocity:Dot(away) -- studs/s toward you
		if D.isStabbing(mchar) or d <= 7 or (d <= Config.Dodge.Range * 0.7 and closing > 10) then
			D.dodge(away, true)
		end
	end)
end))

addSection(safetyPage, "Auto dodge")
addToggle(safetyPage, "Auto Dodge Knife", Config.Dodge.Enabled, function(v) Config.Dodge.Enabled = v end, "Dodge.Enabled")
addToggle(safetyPage, "Dodge Thrown Knives", Config.Dodge.Thrown, function(v) Config.Dodge.Thrown = v end, "Dodge.Thrown")
addToggle(safetyPage, "Jump While Dodging", Config.Dodge.Jump, function(v) Config.Dodge.Jump = v end, "Dodge.Jump")
addSlider(safetyPage, "Detect Range", 8, 30, Config.Dodge.Range, 1, function(v) Config.Dodge.Range = v end, "Dodge.Range")
addSlider(safetyPage, "Sidestep Distance", 5, 15, Config.Dodge.Distance, 1, function(v) Config.Dodge.Distance = v end, "Dodge.Distance")
addSlider(safetyPage, "Cooldown (s)", 0.2, 2, Config.Dodge.Cooldown, 0.1, function(v) Config.Dodge.Cooldown = v end, "Dodge.Cooldown")
D.label = Hop.note(safetyPage, "Dodges this session: 0")
Hop.note(safetyPage, "Triggers when the murderer has the knife out, is facing you and is close, closing in, or playing a stab animation. It steps you sideways (or back) to a spot that has ground and no wall. Thrown knives are found by name, which is a best guess. The game's server may snap you back if it dislikes the move.")
end -- Auto dodge

do -- Weather & particle engine (client-side only)
local W = { part = nil, em = nil, prof = nil, curType = "Off", covered = false, lastCheck = 0, nextFlash = 0, sounds = {}, sig = "" }
local rgb = Color3.fromRGB
local pg = makePage("Weather", 13)
W.rp = RaycastParams.new()
W.rp.FilterType = Enum.RaycastFilterType.Exclude
W.rp.RespectCanCollide = true

W.TYPES = { "Off", "Rain", "Storm", "Snow", "Blizzard", "Blossoms", "Embers" }
-- which audio-ID setting each weather plays
W.AUDIO_KEYS = { Rain = "IdRain", Storm = "IdRain", Snow = "IdSnow", Blizzard = "IdSnow", Blossoms = "IdBlossoms", Embers = "IdEmbers" }
W.SOUND_KEYS = { "IdRain", "IdSnow", "IdBlossoms", "IdEmbers" }

W.PROFILES = {
	Rain = {
		area = Vector3.new(90, 1, 90), offset = Vector3.new(0, 38, 0), falling = true, rate = 420, vol = 0.8,
		accel = Vector3.new(0, -40, 0), windScale = 1.5,
		props = {
			Lifetime = NumberRange.new(1.0, 1.3), Speed = NumberRange.new(70, 85), Size = NumberSequence.new(0.16),
			Transparency = NumberSequence.new(0.35), Color = ColorSequence.new(rgb(170, 200, 255)), LightEmission = 0.25,
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-3),
			SpreadAngle = Vector2.new(2, 2), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Storm = {
		area = Vector3.new(100, 1, 100), offset = Vector3.new(0, 40, 0), falling = true, rate = 800, vol = 1,
		accel = Vector3.new(-12, -55, 0), windScale = 2,
		props = {
			Lifetime = NumberRange.new(0.8, 1.1), Speed = NumberRange.new(90, 110), Size = NumberSequence.new(0.18),
			Transparency = NumberSequence.new(0.3), Color = ColorSequence.new(rgb(150, 180, 240)), LightEmission = 0.2,
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-3),
			SpreadAngle = Vector2.new(3, 3), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Snow = {
		area = Vector3.new(90, 1, 90), offset = Vector3.new(0, 30, 0), falling = true, rate = 170, vol = 0.6,
		accel = Vector3.new(1, -1.5, 0.5), windScale = 0.4,
		props = {
			Lifetime = NumberRange.new(7, 9), Speed = NumberRange.new(3, 6), Size = NumberSequence.new(0.32),
			Transparency = NumberSequence.new(0.1), Color = ColorSequence.new(rgb(255, 255, 255)), LightEmission = 0.6,
			Orientation = Enum.ParticleOrientation.FacingCamera, RotSpeed = NumberRange.new(-60, 60), Rotation = NumberRange.new(0, 360),
			SpreadAngle = Vector2.new(15, 15), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Blizzard = {
		area = Vector3.new(100, 1, 100), offset = Vector3.new(0, 32, 0), falling = true, rate = 560, vol = 1,
		accel = Vector3.new(-35, -6, 8), windScale = 1.2,
		props = {
			Lifetime = NumberRange.new(3.5, 5), Speed = NumberRange.new(12, 20), Size = NumberSequence.new(0.36),
			Transparency = NumberSequence.new(0.2), Color = ColorSequence.new(rgb(245, 250, 255)), LightEmission = 0.7,
			Orientation = Enum.ParticleOrientation.FacingCamera, RotSpeed = NumberRange.new(-120, 120), Rotation = NumberRange.new(0, 360),
			SpreadAngle = Vector2.new(25, 25), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Blossoms = {
		area = Vector3.new(80, 1, 80), offset = Vector3.new(0, 26, 0), falling = true, rate = 45, vol = 0.5,
		accel = Vector3.new(3, -1.5, 2), windScale = 0.5,
		props = {
			Lifetime = NumberRange.new(9, 12), Speed = NumberRange.new(2, 4), Size = NumberSequence.new(0.5),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.05),
				NumberSequenceKeypoint.new(0.9, 0.05), NumberSequenceKeypoint.new(1, 1) }),
			Color = ColorSequence.new(rgb(255, 183, 197), rgb(255, 228, 234)), LightEmission = 0.1,
			Orientation = Enum.ParticleOrientation.FacingCamera, RotSpeed = NumberRange.new(-120, 120), Rotation = NumberRange.new(0, 360),
			SpreadAngle = Vector2.new(30, 30), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Embers = {
		area = Vector3.new(60, 1, 60), offset = Vector3.new(0, -6, 0), falling = false, rate = 55, vol = 0.6,
		accel = Vector3.new(0, 3, 0), windScale = 0.3,
		props = {
			Lifetime = NumberRange.new(4, 7), Speed = NumberRange.new(2, 5),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0.2), NumberSequenceKeypoint.new(1, 1) }),
			Color = ColorSequence.new(rgb(255, 170, 60), rgb(255, 60, 20)), LightEmission = 1,
			Orientation = Enum.ParticleOrientation.FacingCamera, RotSpeed = NumberRange.new(-90, 90), Rotation = NumberRange.new(0, 360),
			SpreadAngle = Vector2.new(35, 35), EmissionDirection = Enum.NormalId.Top,
		},
	},
}

function W.clear()
	if W.part then pcall(function() W.part:Destroy() end) end
	W.part, W.em, W.prof = nil, nil, nil
end

function W.build(prof)
	W.clear()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = "ForgeWX", true, false, false, false
	part.CastShadow, part.Transparency, part.Size = false, 1, prof.area
	local em = Instance.new("ParticleEmitter")
	for k, v in pairs(prof.props) do em[k] = v end
	em.Parent = part
	part.Parent = cam -- camera children are client-only and follow no one else
	W.part, W.em, W.prof = part, em, prof
end

function W.tune()
	local c, prof = Config.Weather, W.prof
	if not W.em or not prof then return end
	W.em.Rate = prof.rate * c.Intensity
	W.em.Acceleration = prof.accel + Vector3.new(c.Wind * prof.windScale, 0, 0)
end

--// Audio: one looped Sound per track, crossfaded when the weather changes
function W.setSound(name, id, vol)
	local snd = W.sounds[name]
	if id == "" or vol <= 0 then
		if snd then
			W.sounds[name] = nil
			TweenService:Create(snd, TweenInfo.new(1.2), { Volume = 0 }):Play()
			task.delay(1.4, function() pcall(function() snd:Stop(); snd:Destroy() end) end)
		end
		return
	end
	local want = "rbxassetid://" .. id
	if snd and snd.SoundId ~= want then
		pcall(function() snd:Destroy() end)
		snd = nil
	end
	if not snd then
		snd = Instance.new("Sound")
		snd.Name, snd.Looped, snd.Volume, snd.SoundId = "ForgeWX_" .. name, true, 0, want
		snd.Parent = game:GetService("SoundService")
		snd:Play()
		W.sounds[name] = snd
	end
	TweenService:Create(snd, TweenInfo.new(1.5), { Volume = vol }):Play()
end

function W.syncAudio()
	local c = Config.Weather
	local prof = W.PROFILES[c.Type]
	local function id(key) return (tostring(c[key] or ""):gsub("%D", "")) end
	local on = c.Audio and prof ~= nil
	local level = on and (c.Volume * prof.vol * (0.4 + 0.4 * c.Intensity) * (W.covered and 0.4 or 1)) or 0 -- heavier = louder, muffled indoors
	for _, key in ipairs(W.SOUND_KEYS) do
		W.setSound(key, id(key), (on and key == W.AUDIO_KEYS[c.Type]) and level or 0)
	end
	W.setSound("IdLofi", id("IdLofi"), on and c.Volume * 0.7 or 0)
end

function W.apply()
	local c = Config.Weather
	local prof = W.PROFILES[c.Type]
	if not prof then
		W.clear()
		W.curType = "Off"
	else
		if W.curType ~= c.Type or not W.part or not W.part.Parent then
			W.build(prof)
			W.curType = c.Type
		end
		W.tune()
	end
	W.syncAudio()
end

function W.flash() -- storm lightning
	local cc = Lighting:FindFirstChild("ForgeWX_Flash")
	if not cc then
		cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "ForgeWX_Flash"
		cc.Parent = Lighting
	end
	cc.Brightness = 0.5
	TweenService:Create(cc, TweenInfo.new(0.3), { Brightness = 0 }):Play()
	task.wait(0.14)
	cc.Brightness = 0.3
	TweenService:Create(cc, TweenInfo.new(0.5), { Brightness = 0 }):Play()
end

track(RunService.RenderStepped:Connect(function()
	local part, prof = W.part, W.prof
	if not part or not prof then return end
	if not part.Parent then W.curType = "Off" return end -- camera was replaced; the sync loop rebuilds
	local cam = workspace.CurrentCamera
	if not cam then return end
	local cp = cam.CFrame.Position
	part.CFrame = CFrame.new(cp + prof.offset)

	local now = os.clock()
	if now - W.lastCheck > 0.25 then
		W.lastCheck = now
		local covered = false
		if prof.falling then -- no rain/snow indoors: stop emitting while something solid is overhead
			local filter = { cam }
			if LP.Character then filter[2] = LP.Character end
			W.rp.FilterDescendantsInstances = filter
			covered = workspace:Raycast(cp, Vector3.new(0, 60, 0), W.rp) ~= nil
		end
		if covered ~= W.covered then
			W.covered = covered
			W.syncAudio()
		end
		if W.em then W.em.Enabled = not covered end
	end
	if Config.Weather.Type == "Storm" and now > W.nextFlash then
		W.nextFlash = now + math.random(6, 14)
		task.spawn(W.flash)
	end
end))

function W.destroy()
	pcall(function() Config.Weather.Type = "Off" end)
	W.clear()
	for name, snd in pairs(W.sounds) do
		pcall(function() snd:Stop(); snd:Destroy() end)
		W.sounds[name] = nil
	end
	local cc = Lighting:FindFirstChild("ForgeWX_Flash")
	if cc then cc:Destroy() end
end
track({ Disconnect = W.destroy })

task.spawn(function() -- picks up a loaded config and rebuilds the emitter if the camera was swapped
	while Gui.Parent do
		task.wait(1)
		local c = Config.Weather
		local sig = table.concat({ c.Type, tostring(c.Intensity), tostring(c.Wind), tostring(c.Audio), tostring(c.Volume),
			tostring(c.IdRain), tostring(c.IdSnow), tostring(c.IdBlossoms), tostring(c.IdEmbers), tostring(c.IdLofi) }, "|")
		if sig ~= W.sig or (c.Type ~= "Off" and (not W.part or not W.part.Parent)) then
			W.sig = sig
			pcall(W.apply)
		end
	end
end)

-- UI
local function idInput(label, key)
	addInput(pg, label, Config.Weather[key], "audio asset ID", function(t)
		Config.Weather[key] = (t:gsub("%D", ""))
		W.syncAudio()
	end, "Weather." .. key)
end

addSection(pg, "Weather")
addCycle(pg, "Weather", W.TYPES, Config.Weather.Type, function(v) Config.Weather.Type = v; W.apply() end, "Weather.Type")
addSlider(pg, "Intensity", 0.2, 2, Config.Weather.Intensity, 0.1, function(v) Config.Weather.Intensity = v; W.apply() end, "Weather.Intensity")
addSlider(pg, "Wind", -20, 20, Config.Weather.Wind, 1, function(v) Config.Weather.Wind = v; W.apply() end, "Weather.Wind")
addButton(pg, "Stop Weather", function()
	Config.Weather.Type = "Off"
	if ControlRegistry["Weather.Type"] then ControlRegistry["Weather.Type"]("Off") end
	W.apply()
end)
Hop.note(pg, "Particles follow your camera and only you see them. Rain, snow and blossoms pause while something solid is overhead. Storm adds lightning flashes.")
addSection(pg, "Ambient audio")
addToggle(pg, "Weather Audio", Config.Weather.Audio, function(v) Config.Weather.Audio = v; W.syncAudio() end, "Weather.Audio")
addSlider(pg, "Audio Volume", 0, 1, Config.Weather.Volume, 0.05, function(v) Config.Weather.Volume = v; W.syncAudio() end, "Weather.Volume")
idInput("Rain / Storm track ID", "IdRain")
idInput("Snow / Blizzard track ID", "IdSnow")
idInput("Blossoms track ID (lo-fi works well)", "IdBlossoms")
idInput("Embers track ID", "IdEmbers")
idInput("Lo-fi layer ID (plays under any weather)", "IdLofi")
Hop.note(pg, "No audio is bundled: paste IDs of audio assets you're allowed to play (your own uploads or public ones that work in-game). Each track fades in and out with its weather, gets louder with Intensity and is muffled indoors; the lo-fi layer plays under whatever weather is on.")
W.apply()
end -- Weather

------------------------------------------------------------------------
-- INPUT
------------------------------------------------------------------------
track(UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == PanicKey then
		unload()
		return
	end
	if input.KeyCode == MenuKey then
		setMenu(not menuOpen)
		return
	end
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		AimInputs.Mouse = true
	elseif input.KeyCode == AIM_KEY then
		AimInputs.Key = true
	end
end))

track(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		AimInputs.Mouse = false
	elseif input.KeyCode == AIM_KEY then
		AimInputs.Key = false
	end
end))

local heldTouches = {}
track(UserInputService.TouchStarted:Connect(function(touch, processed)
	if processed or not Config.Aim.TouchHold then return end
	heldTouches[touch] = true
	ActiveTouches += 1
end))
track(UserInputService.TouchEnded:Connect(function(touch)
	if heldTouches[touch] then
		heldTouches[touch] = nil
		ActiveTouches = math.max(ActiveTouches - 1, 0)
	end
end))

------------------------------------------------------------------------
-- LOOPS
------------------------------------------------------------------------
-- Slow loop (10 Hz): roles, ESP boxes, hitbox, reach, world, gun pickup, announcer
local acc = 0
track(RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.1 then return end
	local step = acc
	acc = 0
	local ok, err = pcall(function()
		FN.refreshRoles()
		FN.updateESP()
		FN.updateGunESP()
		FN.updateHitboxes()
		updateReach()
		applyWorld()
		FN.autoGun()
		FN.checkRound(step)
		FN.updateTrail()
		FN.checkKillEffects()
	end)
	if not ok then warn("[Forge MM2] loop error:", err) end
end))

-- Fast loop (every frame): tracers, silent target, auto-shoot, speed/jump
local lastErr
track(RunService.RenderStepped:Connect(function()
	local ok, err = pcall(function()
		FN.updateTracers()
		FN.updateSilent()
		FN.autoShoot()
		updateMovement()
		updateAntiAim()
		updateSpectate()
		FN.updateTarget()
	end)
	if not ok and err ~= lastErr then
		lastErr = err
		warn("[Forge MM2] frame error:", err)
	end
end))

track(Players.PlayerRemoving:Connect(function(plr)
	removeESP(plr)
	restoreHitbox(plr)
	RoleCache[plr] = nil
	if Murderer == plr then Murderer = nil end
end))

------------------------------------------------------------------------
-- CREATOR TOOLS: fixed star (bottom-left) opens a fixed panel with the MMV features
-- from the SILO Games page (ESP, Aim, Combat, Move, Extras). Toggle: Extras > Show Creator Tools Star.
------------------------------------------------------------------------
FN.creatorTools = (function() -- own function scope: avoids the 200-local limit of the MMV chunk
	local PANEL_W, HEAD_H, ROW_H = 300, 50, 36
	local PANEL_H = math.clamp(workspace.CurrentCamera.ViewportSize.Y - 170, 240, 420)
	local ALLOWED = { "ESP", "Aim", "Combat", "Move", "Extras" } -- the MMV tabs shown on SILO Games, up to Extras
	local ALLOWED_SET = {}
	for _, n in ipairs(ALLOWED) do ALLOWED_SET[n] = true end
	local KIND_OK = { toggle = true, slider = true, cycle = true, button = true, input = true }

	local C = {
		Panel = Color3.fromRGB(58, 58, 63), Top = Color3.fromRGB(70, 70, 76), Bot = Color3.fromRGB(48, 48, 53),
		Head  = Color3.fromRGB(44, 44, 49), Row = Color3.fromRGB(74, 74, 80), Chip = Color3.fromRGB(96, 96, 103),
		Hi    = Color3.fromRGB(244, 244, 247), Mid = Color3.fromRGB(190, 190, 196), Lo = Color3.fromRGB(132, 132, 140),
		Ink   = Color3.fromRGB(26, 26, 30),
	}

	local activeDrag = nil
	local minimized, acc, rowsBuilt, seq, panelToken = false, 0, -1, 0, 0
	local refreshers = {}

	local function nextOrder()
		seq += 1
		return seq
	end
	local function fade(obj, props, t)
		TweenService:Create(obj, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
	end

	-- star button (fixed)
	local starBtn = new("TextButton", {
		Name = "ForgeCreatorStar", Text = "★", Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = C.Hi,
		AutoButtonColor = false, AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(46, 46),
		Position = UDim2.new(0, 14, 1, -14), BackgroundColor3 = C.Panel, BackgroundTransparency = 0.05,
		Visible = false, ZIndex = 10,
	}, Gui)
	corner(starBtn, 23)
	stroke(starBtn, Color3.new(1, 1, 1), 0.7, 1.5)

	-- soft shadow behind the panel (sibling, so it can fade with it)
	local shadow = new("ImageLabel", {
		Name = "CreatorShadow", BackgroundTransparency = 1, Image = "rbxassetid://6014261993",
		ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450), ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14 - 22, 1, -48),
		Size = UDim2.fromOffset(PANEL_W + 44, PANEL_H + 44), Visible = false, ZIndex = 10,
	}, Gui)

	-- fixed panel
	local panel = new("CanvasGroup", {
		Name = "CreatorPanel", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -70),
		Size = UDim2.fromOffset(PANEL_W, PANEL_H), BackgroundTransparency = 1, BorderSizePixel = 0,
		GroupTransparency = 1, Visible = false, ClipsDescendants = true, ZIndex = 11,
	}, Gui)
	local back = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 11,
	}, panel)
	corner(back, 14)
	stroke(back, Color3.new(1, 1, 1), 0.85, 1)
	new("UIGradient", { Parent = back, Rotation = 90, Color = ColorSequence.new(C.Top, C.Bot) })

	-- header: title, count, minimize and close
	local head = new("Frame", { Size = UDim2.new(1, 0, 0, HEAD_H), BackgroundTransparency = 1, ZIndex = 12 }, panel)
	new("TextLabel", {
		Text = "Creator Tools", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Hi,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -100, 0, 18), ZIndex = 13,
	}, head)
	local headSub = new("TextLabel", {
		Text = "", Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.Lo,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(16, 27), Size = UDim2.new(1, -100, 0, 14), ZIndex = 13,
	}, head)
	local function headBtn(text, xOff)
		local b = new("TextButton", {
			Text = text, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.Hi, AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.Row, BackgroundTransparency = 0.1, ZIndex = 13,
		}, head)
		corner(b, 14)
		return b
	end
	local closeBtn = headBtn("×", -10)
	local minBtn = headBtn("–", -44)
	new("Frame", {
		Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 12,
	}, head)

	local body = new("ScrollingFrame", {
		Name = "Body", Position = UDim2.fromOffset(0, HEAD_H), Size = UDim2.new(1, 0, 1, -HEAD_H),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Mid,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 12,
	}, panel)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, body)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 10),
	}, body)

	local function chip(parent, text, xOff, w)
		local b = new("TextButton", {
			Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Hi, AutoButtonColor = false,
			TextTruncate = Enum.TextTruncate.AtEnd, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.fromOffset(w, 24),
			BackgroundColor3 = C.Chip, BackgroundTransparency = 0, ZIndex = 15,
		}, parent)
		corner(b, 7)
		return b
	end

	local function rowFrame(parent, text, rightPad, h)
		local row = new("Frame", {
			Size = UDim2.new(1, 0, 0, h or ROW_H), BackgroundColor3 = C.Row, BackgroundTransparency = 0.05,
			BorderSizePixel = 0, LayoutOrder = nextOrder(), ZIndex = 13,
		}, parent)
		corner(row, 9)
		if text then
			new("TextLabel", {
				Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Hi,
				TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -rightPad, 1, 0), ZIndex = 14,
			}, row)
		end
		return row
	end

	local function toggleRow(parent, f)
		local row = rowFrame(parent, f.label, 70)
		local sw = new("TextButton", {
			Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(42, 22), BackgroundColor3 = C.Chip, ZIndex = 15,
		}, row)
		corner(sw, 11)
		local knob = new("Frame", {
			Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = C.Hi, BorderSizePixel = 0, ZIndex = 16,
		}, sw)
		corner(knob, 8)
		local function paint()
			local on = f.get() and true or false
			sw.BackgroundColor3 = on and C.Hi or C.Chip
			knob.BackgroundColor3 = on and C.Ink or C.Hi
			knob.Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		end
		sw.Activated:Connect(function()
			f.set(not (f.get() and true or false))
			paint()
		end)
		refreshers[#refreshers + 1] = paint
		paint()
	end

	local function sliderRow(parent, f)
		local o = f.opts or { min = 0, max = 1, step = 1 }
		local step = o.step or 1
		local fmt = step < 1 and "%.2f" or "%d"
		local row = rowFrame(parent, nil, 0, 46)
		new("TextLabel", {
			Text = f.label, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Hi,
			TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -80, 0, 16), ZIndex = 14,
		}, row)
		local valueL = new("TextLabel", {
			Text = "", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Mid, BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 6), Size = UDim2.fromOffset(60, 16), ZIndex = 14,
		}, row)
		local hit = new("TextButton", {
			Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 12), ZIndex = 15,
		}, row)
		local bar = new("Frame", {
			BackgroundColor3 = C.Chip, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0.5, -2),
			Size = UDim2.new(1, 0, 0, 4), ZIndex = 15,
		}, hit)
		corner(bar, 2)
		local fill = new("Frame", {
			BackgroundColor3 = C.Hi, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), ZIndex = 16,
		}, bar)
		corner(fill, 2)
		local knob = new("Frame", {
			BackgroundColor3 = C.Hi, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 12), ZIndex = 17,
		}, bar)
		corner(knob, 6)

		local function paint()
			local cur = f.get() or o.min
			local p = math.clamp((cur - o.min) / math.max(o.max - o.min, 1e-6), 0, 1)
			fill.Size = UDim2.fromScale(p, 1)
			knob.Position = UDim2.fromScale(p, 0.5)
			valueL.Text = string.format(fmt, cur)
		end
		local function setFrom(x)
			local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
			local nv = math.floor((o.min + rel * (o.max - o.min)) / step + 0.5) * step
			f.set(math.clamp(nv, o.min, o.max))
			paint()
		end
		hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				body.ScrollingEnabled = false
				activeDrag = setFrom
				setFrom(input.Position.X)
			end
		end)
		refreshers[#refreshers + 1] = paint
		paint()
	end

	local function cycleRow(parent, f)
		local opts = (f.opts and f.opts.options) or {}
		local row = rowFrame(parent, f.label, 124)
		local b = chip(row, "", -12, 100)
		local function paint()
			b.Text = tostring(f.get() or "")
		end
		b.Activated:Connect(function()
			if #opts == 0 then return end
			local idx = table.find(opts, f.get()) or 0
			f.set(opts[idx % #opts + 1])
			paint()
		end)
		refreshers[#refreshers + 1] = paint
		paint()
	end

	local function buttonRow(parent, f)
		local row = rowFrame(parent, f.label, 110)
		local b = chip(row, "Run", -12, 84)
		b.BackgroundColor3 = C.Hi
		b.TextColor3 = C.Ink
		b.Activated:Connect(function() f.set() end)
	end

	local function inputRow(parent, f)
		local row = rowFrame(parent, f.label, 146)
		local box = new("TextBox", {
			Text = "", ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 12,
			TextColor3 = C.Hi, PlaceholderColor3 = C.Lo, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(122, 24),
			BackgroundColor3 = C.Chip, BorderSizePixel = 0, ZIndex = 15,
		}, row)
		corner(box, 7)
		local function paint()
			if not box:IsFocused() then box.Text = tostring(f.get() or "") end
		end
		box.FocusLost:Connect(function() f.set(box.Text) end)
		refreshers[#refreshers + 1] = paint
		paint()
	end

	local function addRowFor(f, parent)
		if f.kind == "toggle" then toggleRow(parent, f)
		elseif f.kind == "slider" then sliderRow(parent, f)
		elseif f.kind == "cycle" then cycleRow(parent, f)
		elseif f.kind == "button" then buttonRow(parent, f)
		elseif f.kind == "input" then inputRow(parent, f)
		end
	end

	-- only the features of the allowed MMV tabs
	local function collect()
		local groups, total = {}, 0
		for _, n in ipairs(ALLOWED) do groups[n] = {} end
		for _, f in ipairs(Hop.features) do
			if ALLOWED_SET[f.page] and KIND_OK[f.kind] then
				table.insert(groups[f.page], f)
				total += 1
			end
		end
		return groups, total
	end

	local function buildRows()
		for _, child in ipairs(body:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		refreshers = {}
		seq = 0
		local groups, total = collect()
		local tabs = 0
		for _, name in ipairs(ALLOWED) do
			local items = groups[name]
			if #items > 0 then
				tabs += 1
				local wrap = new("Frame", {
					BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = nextOrder(), ZIndex = 12,
				}, body)
				new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, wrap)

				local hdr = new("TextButton", {
					Text = "", AutoButtonColor = false, BackgroundColor3 = C.Head, BackgroundTransparency = 0.1,
					BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1, ZIndex = 13,
				}, wrap)
				corner(hdr, 8)
				new("TextLabel", {
					Text = string.upper(name), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Hi,
					BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
					Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -100, 1, 0), ZIndex = 14,
				}, hdr)
				new("TextLabel", {
					Text = #items .. " features", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Lo,
					BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -30, 0.5, 0), Size = UDim2.fromOffset(90, 14), ZIndex = 14,
				}, hdr)
				local arrow = new("TextLabel", {
					Text = "–", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Hi, BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(16, 18), ZIndex = 14,
				}, hdr)

				local list = new("Frame", {
					BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 2, ZIndex = 13,
				}, wrap)
				new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, list)
				for _, f in ipairs(items) do addRowFor(f, list) end

				local open = true
				hdr.Activated:Connect(function()
					open = not open
					list.Visible = open
					arrow.Text = open and "–" or "+"
				end)
			end
		end
		if tabs == 0 then
			new("TextLabel", {
				Text = "No features loaded yet", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Lo,
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1, ZIndex = 13,
			}, body)
		end
		headSub.Text = total .. " features  ·  " .. tabs .. " tabs"
		rowsBuilt = total
	end

	local function setSize(v)
		minimized = v
		body.Visible = not v
		local h = v and HEAD_H or PANEL_H
		panel.Size = UDim2.fromOffset(PANEL_W, h)
		shadow.Size = UDim2.fromOffset(PANEL_W + 44, h + 44)
	end

	local function showPanel(v)
		panelToken += 1
		local tok = panelToken
		if v then
			local _, total = collect()
			if total ~= rowsBuilt then buildRows() end
			for _, fn in ipairs(refreshers) do pcall(fn) end
			setSize(false)
			panel.Visible = true
			shadow.Visible = true
			fade(panel, { GroupTransparency = 0 })
			fade(shadow, { ImageTransparency = 0.55 })
		else
			fade(panel, { GroupTransparency = 1 })
			fade(shadow, { ImageTransparency = 1 })
			task.delay(0.2, function()
				if tok == panelToken then
					panel.Visible = false
					shadow.Visible = false
				end
			end)
		end
	end

	minBtn.Activated:Connect(function() setSize(not minimized) end)
	closeBtn.Activated:Connect(function() showPanel(false) end)
	starBtn.Activated:Connect(function() showPanel(not panel.Visible) end)

	-- slider dragging (global so the pointer can leave the bar)
	track(UserInputService.InputChanged:Connect(function(input)
		if activeDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			activeDrag(input.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeDrag = nil
			body.ScrollingEnabled = true
		end
	end))

	-- star visibility follows the Extras toggle (also after Load Config); live values refresh while open
	track(RunService.Heartbeat:Connect(function(dt)
		local on = Config.Extras.CreatorTools and true or false
		starBtn.Visible = on
		if not on then
			if panel.Visible then
				panelToken += 1
				panel.Visible = false
				shadow.Visible = false
				panel.GroupTransparency = 1
				shadow.ImageTransparency = 1
			end
			return
		end
		if not panel.Visible then return end
		acc += dt
		if acc < 0.25 then return end
		acc = 0
		local _, total = collect()
		if total ~= rowsBuilt then buildRows() end
		for _, fn in ipairs(refreshers) do pcall(fn) end
	end))

	-- the on/off switch lives in the MMV Extras tab
	addSection(pages.Extras, "Creator Tools")
	addToggle(pages.Extras, "Show Creator Tools Star", Config.Extras.CreatorTools, function(v)
		Config.Extras.CreatorTools = v
		starBtn.Visible = v
		if not v then showPanel(false) end
	end, "Extras.CreatorTools")
	Hop.note(pages.Extras, "Shows the star at the bottom-left. It opens a fixed Creator Tools panel with the ESP, Aim, Combat, Move and Extras features from SILO Games.")
end)() -- Creator Tools


ENV.ForgeMM2 = { Unload = unload, Config = Config, Features = Hop.features, Embedded = Hop.embedded }
task.defer(function() pcall(loadConfig, true) end)

------------------------------------------------------------------------
-- LOADING SCREEN
------------------------------------------------------------------------
function FN.runLoader()
	local rng = Random.new()
	local waited = os.clock()
	while not LogoReady and os.clock() - waited < 4 do task.wait(0.05) end

	-- Strict black / white / grey palette
	local INK   = Color3.fromRGB(245, 245, 245)
	local SILV  = Color3.fromRGB(185, 185, 185)
	local GREY  = Color3.fromRGB(130, 130, 130)
	local BLACK = Color3.fromRGB(0, 0, 0)
	local kp    = NumberSequenceKeypoint.new

	local alive, cleaned = true, false
	local conns = {}
	local loader, flash

	-- Depth-of-field blur behind the loader, removed again on exit
	local blur = Instance.new("BlurEffect")
	blur.Name, blur.Size = "ForgeLoadBlur", 0
	blur.Parent = Lighting
	TweenService:Create(blur, TweenInfo.new(0.5), { Size = 22 }):Play()

	local function cleanup()
		if cleaned then return end
		cleaned, alive = true, false
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		pcall(function() blur:Destroy() end)
		if flash then pcall(function() flash:Destroy() end) end
		if loader then pcall(function() loader:Destroy() end) end
	end
	track({ Disconnect = cleanup })

	local ok, err = pcall(function()
		loader = new("CanvasGroup", {
			Name = "Loader", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
			GroupTransparency = 1, ZIndex = 100, BorderSizePixel = 0,
		}, Gui)
		local function isAlive() return alive and loader.Parent ~= nil end

		--// 1. Cinematic backdrop + vignette
		new("Frame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(8, 8, 8),
			BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 1,
		}, loader)

		local vig = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 }, loader)
		local function edge(anchor, pos, size, rot)
			local f = new("Frame", { AnchorPoint = anchor, Position = pos, Size = size, BackgroundColor3 = BLACK, BorderSizePixel = 0 }, vig)
			new("UIGradient", { Rotation = rot, Transparency = NumberSequence.new({ kp(0, 0.04), kp(0.45, 0.55), kp(1, 1) }) }, f)
		end
		edge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.32), 90)
		edge(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.32), 270)
		edge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.28, 1), 0)
		edge(Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.28, 1), 180)
		-- corner boosters make the falloff feel radial
		edge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.45, 0.45), 45)
		edge(Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.45, 0.45), 135)
		edge(Vector2.new(1, 1), UDim2.fromScale(1, 1), UDim2.fromScale(0.45, 0.45), 225)
		edge(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(0.45, 0.45), 315)

		--// 2. Floating cyber-dust (28 glowing specks drifting up with a sine sway)
		local dust = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, loader)
		local specks = {}
		for i = 1, 28 do
			local f = new("Frame", {
				Size = UDim2.new(0, 4, 0, 4), BackgroundColor3 = (i % 2 == 0) and INK or SILV,
				BorderSizePixel = 0, BackgroundTransparency = 1,
			}, dust)
			if i % 3 ~= 0 then corner(f, 9999) end -- mix of round and square specks
			local glow = stroke(f, INK, 1, 2)
			specks[i] = {
				f = f, glow = glow, x = rng:NextNumber(), y = rng:NextNumber(), v = rng:NextNumber(0.025, 0.07),
				amp = rng:NextNumber(0.008, 0.03), freq = rng:NextNumber(0.6, 1.6), ph = rng:NextNumber(0, 6.28),
				base = rng:NextNumber(0.45, 0.9),
			}
		end
		local t0 = os.clock()
		conns[#conns + 1] = RunService.RenderStepped:Connect(function(dt)
			local t = os.clock() - t0
			for _, sp in ipairs(specks) do
				sp.y -= sp.v * dt
				if sp.y < -0.05 then sp.y, sp.x = 1.05, rng:NextNumber() end
				sp.f.Position = UDim2.fromScale(sp.x + math.sin(t * sp.freq + sp.ph) * sp.amp, sp.y)
				local fade = math.clamp(math.min(sp.y, 1 - sp.y) * 5, 0, 1) -- fades out at the top and bottom
				local twinkle = 0.75 + 0.25 * math.sin(t * 2.2 + sp.ph)
				local a = fade * twinkle
				sp.f.BackgroundTransparency = 1 - a * sp.base
				sp.glow.Transparency = 1 - a * 0.4
			end
		end)

		--// 3. Holographic core: counter-rotating rings + laser scanner
		local stage = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(420, 400), BackgroundTransparency = 1, ZIndex = 4,
		}, loader)
		new("UIScale", { Scale = baseScale }, stage)

		local core = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(210, 150),
			Size = UDim2.fromOffset(240, 240), BackgroundTransparency = 1,
		}, stage)
		local coreScale = new("UIScale", { Scale = 1 }, core)

		local function ring(scale, thickness, color, seconds, reverse)
			local fr = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(scale, scale), BackgroundTransparency = 1,
			}, core)
			corner(fr, 9999)
			stroke(fr, color, 0.88, thickness) -- faint full track
			local st = stroke(fr, color, 0, thickness) -- bright arc that travels around it
			local grad = new("UIGradient", {
				Transparency = NumberSequence.new({ kp(0, 0), kp(0.3, 0.55), kp(0.55, 1), kp(0.86, 1), kp(1, 0.15) }),
			}, st)
			TweenService:Create(grad, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
				{ Rotation = reverse and -360 or 360 }):Play()
		end
		ring(1, 3, INK, 4.2, false)      -- outer ring: bright white, clockwise
		ring(0.8, 2, GREY, 2.6, true)    -- inner ring: grey, counter-clockwise, faster

		-- Scanner: a laser line sweeping up and down inside a circular window
		local window = new("CanvasGroup", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.68, 0.68), BackgroundTransparency = 1,
		}, core)
		corner(window, 9999)
		local sweep = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.05),
			Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
		}, window)
		local glow = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, BorderSizePixel = 0 }, sweep)
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ kp(0, 1), kp(0.5, 0.8), kp(1, 1) }) }, glow)
		local beam = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = INK, BorderSizePixel = 0,
		}, sweep)
		new("UIGradient", { Transparency = NumberSequence.new({ kp(0, 1), kp(0.5, 0), kp(1, 1) }) }, beam)
		TweenService:Create(sweep, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Position = UDim2.fromScale(0.5, 0.95) }):Play()

		--// 4. Logo with a breathing pulse and an occasional hologram flicker
		local logo = logoImage("ImageLabel", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(96, 96), ScaleType = Enum.ScaleType.Fit, ImageTransparency = 1, ZIndex = 5,
		}, core)
		local logoScale = new("UIScale", { Scale = 0.6 }, logo)
		tween(logo, 0.6, { ImageTransparency = 0 })
		tween(logoScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
		local breathe
		task.delay(0.7, function()
			if isAlive() then
				breathe = TweenService:Create(logoScale, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.07 })
				breathe:Play()
			end
		end)
		task.spawn(function()
			task.wait(1.2)
			while isAlive() do
				task.wait(rng:NextNumber(1.4, 3))
				for _ = 1, 3 do
					if not isAlive() then return end
					logo.ImageTransparency = rng:NextNumber(0.35, 0.7)
					task.wait(0.04)
					logo.ImageTransparency = 0
					task.wait(0.03)
				end
			end
		end)

		-- Tiny corner brackets frame the stage
		for _, c in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
			for _, sz in ipairs({ UDim2.fromOffset(26, 2), UDim2.fromOffset(2, 26) }) do
				new("Frame", {
					AnchorPoint = Vector2.new(c[1], c[2]), Position = UDim2.fromScale(c[1], c[2]), Size = sz,
					BackgroundColor3 = INK, BackgroundTransparency = 0.5, BorderSizePixel = 0,
				}, stage)
			end
		end

		-- Status line (monospace) with hologram ghosts for the glitch effect
		local STATUS_Y = 292
		local function statusLabel(color, z)
			return new("TextLabel", {
				Text = "", Font = Enum.Font.Code, TextSize = 14, TextColor3 = color, BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, STATUS_Y), Size = UDim2.new(1, 0, 0, 18), ZIndex = z,
			}, stage)
		end
		local ghostA, ghostB = statusLabel(SILV, 1), statusLabel(GREY, 1)
		local status = statusLabel(INK, 2)
		ghostA.TextTransparency, ghostB.TextTransparency = 1, 1

		local GLYPHS = { "#", "%", "&", "@", "0", "1", "/", "\\", "|", "?", "<", ">", "=", "+" }
		local typeToken = 0
		local function showStatus(full)
			typeToken += 1
			local mine = typeToken
			task.spawn(function()
				for _ = 1, 7 do -- scramble + RGB-split style jitter
					if mine ~= typeToken or not isAlive() then return end
					local chars = {}
					for ch in full:gmatch(".") do
						chars[#chars + 1] = (ch ~= " " and rng:NextNumber() < 0.35) and GLYPHS[rng:NextInteger(1, #GLYPHS)] or ch
					end
					local scrambled = table.concat(chars)
					status.Text, ghostA.Text, ghostB.Text = scrambled, scrambled, scrambled
					local dx = rng:NextInteger(-4, 4)
					ghostA.Position = UDim2.new(0.5, dx, 0, STATUS_Y + rng:NextInteger(-1, 1))
					ghostB.Position = UDim2.new(0.5, -dx, 0, STATUS_Y + rng:NextInteger(-1, 1))
					ghostA.TextTransparency, ghostB.TextTransparency = 0.5, 0.7
					task.wait(0.035)
				end
				ghostA.TextTransparency, ghostB.TextTransparency = 1, 1
				ghostA.Position = UDim2.new(0.5, 0, 0, STATUS_Y)
				ghostB.Position = UDim2.new(0.5, 0, 0, STATUS_Y)
				status.Text, ghostA.Text, ghostB.Text = full, full, full
				status.MaxVisibleGraphemes = 0
				for i = 1, #full do
					if mine ~= typeToken or not isAlive() then return end
					status.MaxVisibleGraphemes = i
					task.wait(0.012)
				end
				status.MaxVisibleGraphemes = -1
			end)
		end

		-- Progress bar + live percentage
		local barBack = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 326), Size = UDim2.new(0.74, 0, 0, 3),
			BackgroundColor3 = Color3.fromRGB(35, 35, 35), BorderSizePixel = 0,
		}, stage)
		corner(barBack, 2)
		local barFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = INK, BorderSizePixel = 0 }, barBack)
		corner(barFill, 2)
		stroke(barFill, INK, 0.7, 2)
		local percent = new("TextLabel", {
			Text = "0%", Font = Enum.Font.Code, TextSize = 11, TextColor3 = GREY, BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 338), Size = UDim2.new(1, 0, 0, 14),
		}, stage)

		--// Intro
		tween(loader, 0.4, { GroupTransparency = 0 })
		task.wait(0.5)

		--// Boot sequence
		local PHASES = {
			{ 0,   "[INIT] Establishing secure memory hook..." },
			{ 35,  "[LOAD] Injecting Glassmorphism UI framework..." },
			{ 70,  "[SYNC] Mounting Role Odds & ESP modules..." },
			{ 100, "[SUCCESS] Welcome, operator." },
		}
		local phase, prog = 0, 0
		while prog < 100 and isAlive() do
			while phase < #PHASES and prog >= PHASES[phase + 1][1] do
				phase += 1
				showStatus(string.format("%d%% - %s", PHASES[phase][1], PHASES[phase][2]))
			end
			barFill.Size = UDim2.fromScale(prog / 100, 1)
			percent.Text = string.format("%d%%", math.floor(prog))
			local dt = RunService.RenderStepped:Wait()
			prog = math.min(100, prog + dt * (20 + 12 * math.abs(math.sin(prog * 0.13)))) -- ~4s with natural pacing
		end
		barFill.Size = UDim2.fromScale(1, 1)
		percent.Text = "100%"
		if phase < #PHASES then showStatus(string.format("%d%% - %s", PHASES[#PHASES][1], PHASES[#PHASES][2])) end
		task.wait(0.75)

		--// 5. Cinematic exit: light burst, core blows up, everything fades (0.4s), blur lifts, panel opens
		if breathe then breathe:Cancel() end
		flash = new("Frame", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
			ZIndex = 400, BorderSizePixel = 0,
		}, Gui)
		tween(flash, 0.08, { BackgroundTransparency = 0.2 })
		tween(coreScale, 0.4, { Scale = 2.8 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tween(loader, 0.4, { GroupTransparency = 1 })
		tween(blur, 0.4, { Size = 0 })
		task.delay(0.08, function()
			if flash and flash.Parent then tween(flash, 0.32, { BackgroundTransparency = 1 }) end
		end)
		task.wait(0.12) -- the main panel pops open right after we return, while the last of the fade plays out
	end)

	if ok then
		task.delay(0.5, cleanup)
	else
		cleanup()
		error(err, 0)
	end
end

task.spawn(function()
	math.randomseed(tick() % 1 * 1e6)
	local ok, err = true, nil
	if not Hop.embedded and not ENV.SILO_SKIP_LOADER then ok, err = pcall(FN.runLoader) end
	if not ok then warn("[Forge MM2] loader error:", err) end
	if Gui.Parent and not Hop.embedded then
		if ENV.SILO_SKIP_LOADER then
			-- the SILO loader is still on screen: wait until it is gone before showing the menu
			local t0 = os.clock()
			while not ENV.SILO_LOADER_DONE and os.clock() - t0 < 30 do task.wait(0.05) end
		end
		Mini.Visible = true
		setMenu(true)
	end
end)

task.delay(15, function()
	if Gui and Gui.Parent and not Main.Visible and not Hop.embedded and not (ENV.SILO_SKIP_LOADER and not ENV.SILO_LOADER_DONE) then
		local l = Gui:FindFirstChild("Loader")
		if l then l:Destroy() end
		local lb = Lighting:FindFirstChild("ForgeLoadBlur")
		if lb then lb:Destroy() end
		Mini.Visible = true
		setMenu(true)
	end
end)


end, function(e) return tostring(e) .. "\n" .. tostring(debug.traceback()) end)

if not __ok then
	warn("[Forge MM2] failed to load:\n" .. tostring(__err))
	pcall(function()
		local sg = Instance.new("ScreenGui")
		sg.Name = "ForgeMM2Error"; sg.ResetOnSpawn = false; sg.DisplayOrder = 10000; sg.IgnoreGuiInset = true
		local parent
		local okh, h = pcall(function() return gethui and gethui() end)
		if okh and typeof(h) == "Instance" then parent = h end
		if not parent then
			local okc = pcall(function() sg.Parent = game:GetService("CoreGui") end)
			if okc and sg.Parent then parent = sg.Parent end
		end
		sg.Parent = parent or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.9, 0, 0.5, 0); b.Position = UDim2.new(0.05, 0, 0.05, 0)
		b.BackgroundColor3 = Color3.fromRGB(20, 0, 0); b.BackgroundTransparency = 0.1
		b.TextColor3 = Color3.fromRGB(255, 120, 120); b.TextSize = 13; b.Font = Enum.Font.Code
		b.TextWrapped = true; b.TextXAlignment = Enum.TextXAlignment.Left; b.TextYAlignment = Enum.TextYAlignment.Top
		b.Text = "Forge MM2 failed to load (tap to close). Send this to Claude:\n\n" .. tostring(__err)
		b.Activated:Connect(function() sg:Destroy() end)
		b.Parent = sg
	end)
end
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

local function slider(parent, min, max, val, cb, size, pos)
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
local sidebarScroll = New("ScrollingFrame", {Parent = sidebar, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0),
    ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
    ElasticBehavior = Enum.ElasticBehavior.WhenScrollable})
list(sidebarScroll, 3); pad(sidebarScroll, 8)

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
    local b = New("TextButton", {Parent = sidebarScroll, Size = UDim2.new(1, 0, 0, 32), Text = name, TextSize = 12, BorderSizePixel = 0, AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1})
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
-- MMV (Murder Mystery 2). The MMV script runs hidden (embedded mode) and every one of its
-- categories becomes a tab in the sidebar: ESP, Aim, Combat, Move, Config, Extras.
-- Fling, Animations and Settings follow below them.
------------------------------------------------------------------------
do
    local mmv = Config.Games[1]
    local MMV_ICONS = {ESP = "Eye", Aim = "Selector", Combat = "Shield", Move = "Sprint", Config = "Save", Farm = "Trophy", Teleports = "Compass", Radio = "Game", Crosshair = "Crosshair", Shaders = "Palette", Extras = "Tools"}
    local MMV_ORDER = {"ESP", "Aim", "Combat", "Move", "Config", "Farm", "Teleports", "Radio", "Crosshair", "Shaders"}
    local mmvKeyN = 0
    local st

    if not loadstring then
        toast("loadstring is not supported by your executor", "bad")
    else
        local fn, err = loadstring(mmv.Source)
        if not fn then
            toast("MMV compile error: " .. toastErr(err), "bad")
        else
            ENV.SILO_EMBED = true
            ENV.SILO_GAME_API = nil
            ENV.SILO_NOTIFY = function(msg) toast(msg, nil, 2.5) end
            local ok, e = pcall(fn)
            ENV.SILO_EMBED = nil
            if not ok then
                toast("MMV runtime error: " .. toastErr(e), "bad")
            else
                local api = ENV.SILO_GAME_API or ENV.ForgeMM2
                ENV.SILO_GAME_API = nil
                if api and type(api.Features) == "table" then
                    st = {features = api.Features, refreshers = {}}
                else
                    toast("MMV did not expose its features", "bad")
                end
            end
        end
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
        local isSlider = f.kind == "slider"
        local row = card(parent, UDim2.new(1, 0, 0, isSlider and 52 or 36), {LayoutOrder = order})
        label(row, f.label, 12, "text", false, {Position = UDim2.fromOffset(12, isSlider and 6 or 0),
            Size = UDim2.new(1, -150, 0, isSlider and 20 or 36), TextYAlignment = Enum.TextYAlignment.Center})

        if f.kind == "toggle" then
            local tg = toggle(row, f.get() and true or false, function(v) f.set(v) end)
            tg.Frame.AnchorPoint = Vector2.new(1, 0.5)
            tg.Frame.Position = UDim2.new(1, -12, 0.5, 0)
            if f.bind then f.bind(function(v) tg.Set(v and true or false, true) end) end
            table.insert(st.refreshers, function() tg.Set(f.get() and true or false, true) end)
            -- "All off" / Panic / unload switch the MMV toggles off too
            mmvKeyN += 1
            local key = "mmv_" .. mmvKeyN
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
                {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0)})

        elseif f.kind == "cycle" then
            local opts = f.opts.options
            local cb = button(row, tostring(f.get()), UDim2.fromOffset(104, 24), function()
                local i = table.find(opts, f.get()) or 1
                f.set(opts[i % #opts + 1])
                for _, r in ipairs(st.refreshers) do pcall(r) end
            end, false, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0)})
            table.insert(st.refreshers, function() cb.Text = tostring(f.get()) end)

        elseif f.kind == "input" then
            local box = textbox(row, tostring(f.get() or ""), UDim2.fromOffset(120, 24),
                {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0)})
            if f.placeholder then box.PlaceholderText = f.placeholder; box.TextSize = 11 end
            box.FocusLost:Connect(function(enter) if enter or (f.opts and f.opts.commitOnBlur) then f.set(box.Text) end end)
            table.insert(st.refreshers, function() box.Text = tostring(f.get() or "") end)

        elseif isSlider then
            local fmt = (f.opts.step or 1) < 1 and "%.2f" or "%d"
            local valueLbl = label(row, "", 11, "sub", false, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6),
                Size = UDim2.fromOffset(80, 20), TextXAlignment = Enum.TextXAlignment.Right})
            local sl = slider(row, f.opts.min, f.opts.max, f.get(), function(v)
                f.set(v)
                valueLbl.Text = string.format(fmt, f.get())
            end, UDim2.new(1, -24, 0, 6), UDim2.new(0, 12, 0, 34))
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
                for fi, f in ipairs(g.items) do
                    local c = featureRow(tab, f, fi, st)
                    if c and f.kind ~= "info" and f.kind ~= "grid" then
                        featureCount += 1
                        table.insert(featureCards, {card = c, parent = tab, title = f.label, desc = g.name})
                    end
                end
            end, "MMV")
            hubOnSelect[g.name] = function()
                for _, r in ipairs(st.refreshers) do pcall(r) end
            end
        end
    end
end


------------------------------------------------------------------------
-- TAB: FLING (pick a player, fling them, tune power) - ported from the sources script
------------------------------------------------------------------------
addHubTab("Fling", "Rocket", function(tab)
    local ord = 0
    local function place(f) ord += 1; f.Frame.LayoutOrder = ord; return f end

    local CONFIG = {
        Power = 3000,          -- linear speed applied to your root while flinging
        Spin = 5000,           -- angular speed applied to your root
        Lift = 250,            -- small upward component
        Lead = 0.12,           -- seconds of target-velocity prediction
        Direction = 1,         -- 1 = away from your start position, -1 = toward
        MaxTime = 5,           -- auto-stop one target after this many seconds
        SwitchTime = 0.6,      -- seconds per target when several are active
        TargetLostGrace = 2,   -- seconds to wait for a target's character
        SuccessSpeed = 400,    -- target speed that counts as "flung"
        OwnershipFailFrames = 20,
        Mode = "Classic",      -- see MODE_LIST below
        DashDist = 14,         -- Dash: run-up distance behind the target (studs)
        BounceHeight = 4,      -- Bounce: vertical amplitude (studs)
        ImpulseGap = 0.18,     -- Impulse: seconds between bursts
        AimRadius = 70,        -- Click/Aim: screen radius (px) for aim-assist snapping
    }
    local lockOn = false       -- Target / Lock Fling
    local lockedPlr = nil
    local lockT = 0
    local GuiService = game:GetService("GuiService")
    local rng = Random.new()

    local Rows = {}            -- [Player] = {frame, stroke, dot, paint}
    local Selected = nil
    local ActiveList = {}      -- ordered array of flung players
    local ActiveData = {}      -- [Player] = {t0, lostSince}
    local originCF = nil
    local hbConn, rsConn = nil, nil
    local rotateIdx, lastSwitch, failCount = 1, 0, 0
    local targetLabel, statusLabel, listEmpty

    local function flingToast(content, kind)
        pcall(toast, content, kind, 2.5)
    end
    local function setStatus(msg)
        if statusLabel and statusLabel.Parent then
            statusLabel.Text = "Status: " .. tostring(msg)
        end
    end

    -- safe character / physics helpers
    local function getLocal()
        local char = LP and LP.Character
        if not char or not char.Parent then return nil, nil, nil, "No character" end
        local h = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not h or not hrp or not hrp:IsA("BasePart") then return nil, nil, nil, "Character not ready" end
        if h.Health <= 0 then return nil, nil, nil, "You are dead" end
        if hrp.Anchored then return nil, nil, nil, "Root part is anchored" end
        return char, h, hrp, nil
    end

    -- ReceiveAge ~ 0 means this client simulates the part
    local function ownsPhysics(part)
        local okA, age = pcall(function() return part.ReceiveAge end)
        if not okA or type(age) ~= "number" then return true end
        return age <= 0.1
    end

    local function getTargetParts(plr)
        local char = plr and plr.Character
        if not char then return nil, nil end
        local troot = char:FindFirstChild("HumanoidRootPart")
        local thum = char:FindFirstChildOfClass("Humanoid")
        if troot and troot:IsA("BasePart") and thum then return troot, thum end
        return nil, nil
    end

    -- row visuals
    local function refreshRow(plr)
        local r = Rows[plr]
        if not r or not r.frame.Parent then return end
        r.paint()
        r.dot.Visible = ActiveData[plr] ~= nil
    end

    local function selectPlayer(plr)
        local prev = Selected
        Selected = plr
        if prev then refreshRow(prev) end
        if plr then refreshRow(plr) end
        if targetLabel then
            targetLabel.Text = plr and ("Target: " .. plr.DisplayName .. "  (@" .. plr.Name .. ")") or "Target: none"
        end
    end

    -- fling engine
    local function endSession()
        if hbConn then hbConn:Disconnect(); hbConn = nil end
        if rsConn then rsConn:Disconnect(); rsConn = nil end
        local _, h, hrp = getLocal()
        if hrp then
            pcall(function()
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                if originCF then hrp.CFrame = originCF end
            end)
        end
        if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
        originCF = nil
        failCount = 0
        rotateIdx = 1
    end

    local function stopFling(plr)
        if not plr or not ActiveData[plr] then return end
        ActiveData[plr] = nil
        local idx = table.find(ActiveList, plr)
        if idx then table.remove(ActiveList, idx) end
        refreshRow(plr)
        if #ActiveList == 0 then endSession() end
    end

    local function stopAll()
        local copy = table.clone(ActiveList)
        for _, plr in ipairs(copy) do
            ActiveData[plr] = nil
            refreshRow(plr)
        end
        table.clear(ActiveList)
        endSession()
    end

    -- fling modes ----------------------------------------------------------
    local MODE_LIST = {"Classic", "Spin", "Impulse", "Magnet", "Bounce", "Dash", "Jump", "Teleport", "Void"}
    local MODE_DESC = {
        Classic  = "Sit inside the target and launch them away (or toward you) with spin.",
        Spin     = "Angular fling: heavy spin on every axis, light push. Best for tanky avatars.",
        Impulse  = "Short, strong bursts with a pause between them instead of constant force.",
        Magnet   = "Pull fling: drags the target toward where you started.",
        Bounce   = "Trampoline fling: bounces up and down through the target while pushing.",
        Dash     = "Runs up from behind the target, then dashes through them.",
        Jump     = "Super-jump fling: launches you straight up from under the target.",
        Teleport = "Flickers to random points around the target, hitting from every side.",
        Void     = "Drives the target downward and outward to push them out of bounds.",
    }

    -- applies one frame of the chosen mode to our root part
    local function applyMode(hrp, tRoot, pos, dir, from, now)
        local P, S, L, d = CONFIG.Power, CONFIG.Spin, CONFIG.Lift, CONFIG.Direction
        local m = CONFIG.Mode
        local up = Vector3.new(0, L, 0)

        if m == "Spin" then
            hrp.CFrame = CFrame.new(pos)
            hrp.AssemblyAngularVelocity = Vector3.new(S, S, S)
            hrp.AssemblyLinearVelocity = dir * P * 0.15 * d + up

        elseif m == "Impulse" then
            local burst = (math.floor(now / math.max(CONFIG.ImpulseGap, 0.05)) % 2) == 0
            hrp.CFrame = CFrame.new(pos)
            hrp.AssemblyAngularVelocity = burst and Vector3.new(0, S, 0) or Vector3.zero
            hrp.AssemblyLinearVelocity = burst and (dir * P * 2 * d + up) or Vector3.zero

        elseif m == "Magnet" then
            -- stand just behind the target and push it back toward where we started
            hrp.CFrame = CFrame.new(pos + dir * 2)
            hrp.AssemblyAngularVelocity = Vector3.new(0, S * 0.5, 0)
            hrp.AssemblyLinearVelocity = -dir * P * 0.6 + up

        elseif m == "Bounce" then
            local y = math.sin(now * 14)
            hrp.CFrame = CFrame.new(pos + Vector3.new(0, y * CONFIG.BounceHeight, 0))
            hrp.AssemblyAngularVelocity = Vector3.new(0, S * 0.6, 0)
            hrp.AssemblyLinearVelocity = Vector3.new(0, (y >= 0 and 1 or -1) * P * 0.5, 0) + dir * P * 0.3 * d + up

        elseif m == "Dash" then
            if (math.floor(now / 0.12) % 2) == 0 then
                -- run-up: back off behind the target, already moving forward
                hrp.CFrame = CFrame.new(pos - dir * CONFIG.DashDist)
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.AssemblyLinearVelocity = dir * P * 0.5
            else
                hrp.CFrame = CFrame.new(pos)
                hrp.AssemblyAngularVelocity = Vector3.new(0, S, 0)
                hrp.AssemblyLinearVelocity = dir * P * 1.5 * d + up
            end

        elseif m == "Jump" then
            hrp.CFrame = CFrame.new(pos - Vector3.new(0, 2.5, 0))
            hrp.AssemblyAngularVelocity = Vector3.new(0, S, 0)
            hrp.AssemblyLinearVelocity = Vector3.new(dir.X * P * 0.1 * d, P + L, dir.Z * P * 0.1 * d)

        elseif m == "Teleport" then
            local off = rng:NextUnitVector() * 3
            hrp.CFrame = CFrame.new(pos + off)
            hrp.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-S, S), S, rng:NextNumber(-S, S))
            hrp.AssemblyLinearVelocity = -off.Unit * P * d + up

        elseif m == "Void" then
            hrp.CFrame = CFrame.new(pos - Vector3.new(0, 2.8, 0))
            hrp.AssemblyAngularVelocity = Vector3.new(0, S, 0)
            hrp.AssemblyLinearVelocity = Vector3.new(dir.X * P * 0.4 * d, -P, dir.Z * P * 0.4 * d)

        else -- Classic
            hrp.CFrame = CFrame.new(pos)
            hrp.AssemblyAngularVelocity = Vector3.new(0, S, 0)
            hrp.AssemblyLinearVelocity = dir * P * d + up
        end
    end

    -- runs on Heartbeat (after physics) so this state is what replicates
    local function step()
        local _, _, hrp, err = getLocal()
        if not hrp then
            setStatus((err or "Character missing") .. " - stopped")
            stopAll()
            return
        end

        if not ownsPhysics(hrp) then
            failCount = failCount + 1
            if failCount > CONFIG.OwnershipFailFrames then
                setStatus("No physics ownership - stopped")
                flingToast("Fling stopped: no physics ownership of your character", "bad")
                stopAll()
                return
            end
        else
            failCount = 0
        end

        if #ActiveList == 0 then return end

        local now = os.clock()
        if now - lastSwitch >= CONFIG.SwitchTime then
            rotateIdx = (rotateIdx % #ActiveList) + 1
            lastSwitch = now
        end
        if rotateIdx > #ActiveList then rotateIdx = 1 end

        local target = ActiveList[rotateIdx]
        local data = target and ActiveData[target]
        if not target or not data then return end

        if now - data.t0 > CONFIG.MaxTime then
            if lockOn and target == lockedPlr then
                data.t0 = now -- locked target: keep going instead of timing out
            else
                setStatus("Timed out: " .. target.DisplayName)
                stopFling(target)
                return
            end
        end

        local tRoot, tHum = getTargetParts(target)
        if not tRoot or tHum.Health <= 0 then
            data.lostSince = data.lostSince or now
            if now - data.lostSince > CONFIG.TargetLostGrace then
                setStatus("Target unavailable: " .. target.DisplayName)
                stopFling(target)
            end
            return
        end
        data.lostSince = nil

        local tVel = tRoot.AssemblyLinearVelocity
        if tVel.Magnitude > CONFIG.SuccessSpeed then
            setStatus("Flung " .. target.DisplayName)
            flingToast("Flung " .. target.DisplayName, "good")
            stopFling(target)
            return
        end

        local pos = tRoot.Position + tVel * CONFIG.Lead
        local from = originCF and originCF.Position or hrp.Position
        local flat = tRoot.Position - from
        flat = Vector3.new(flat.X, 0, flat.Z)
        local dir = flat.Magnitude > 0.1 and flat.Unit or tRoot.CFrame.LookVector

        applyMode(hrp, tRoot, pos, dir, from, now)
    end

    local function startFling(plr)
        if not plr or plr == LP or not plr.Parent then
            setStatus("Select a player first")
            return
        end
        if ActiveData[plr] then
            setStatus("Already flinging " .. plr.DisplayName)
            return
        end

        local _, _, hrp, err = getLocal()
        if not hrp then
            setStatus(err or "Character not ready")
            return
        end
        if not getTargetParts(plr) then
            setStatus(plr.DisplayName .. " has no loaded character")
            return
        end

        if #ActiveList == 0 then
            originCF = hrp.CFrame
            failCount = 0
            lastSwitch = os.clock()
            hbConn = RunService.Heartbeat:Connect(function()
                local okS, e = pcall(step)
                if not okS then
                    warn("[SILO] fling step error: " .. tostring(e))
                    stopAll()
                    setStatus("Error - stopped")
                end
            end)
            -- zero local velocity before the next physics step so you don't fling yourself
            rsConn = RunService.RenderStepped:Connect(function()
                local char = LP.Character
                local rt = char and char:FindFirstChild("HumanoidRootPart")
                if rt and rt:IsA("BasePart") then
                    rt.AssemblyLinearVelocity = Vector3.zero
                    rt.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        end

        ActiveData[plr] = {t0 = os.clock(), lostSince = nil}
        table.insert(ActiveList, plr)
        refreshRow(plr)
        setStatus("Flinging " .. plr.DisplayName .. "  [" .. CONFIG.Mode .. "]")
    end

    -- "All off" and unload both release the forces
    offs["fling_all"] = function() pcall(stopAll) end
    -- shared with the Players window (uses the hub's fling engine and its current mode / power settings)
    UI.fling = {
        start = startFling,
        stop = stopFling,
        active = function(plr) return ActiveData[plr] ~= nil end,
    }
    if curTabKeys then table.insert(curTabKeys, "fling_all") end

    ---------------------------------------------------------------- Target + live player list
    local ftar = place(feature(tab, "Selector", "Target Player", "Tap a player in the live list to select them"))
    local tb = ftar.Body()
    targetLabel = label(tb, "Target: none", 11, "sub", false, {Size = UDim2.new(1, -10, 0, 16)})
    local listHolder = frame(tb, "input", UDim2.new(1, -10, 0, 210))
    corner(listHolder, "s")
    local plist = New("ScrollingFrame", {Parent = listHolder, Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y})
    New("UIListLayout", {Parent = plist, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.Name})
    New("UIPadding", {Parent = plist, PaddingRight = UDim.new(0, 4)})
    listEmpty = label(listHolder, "No other players in this server", 12, "sub", false,
        {Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Visible = false})

    local function updateEmpty()
        local n = 0
        for _ in pairs(Rows) do n += 1 end
        listEmpty.Visible = n == 0
    end

    local function removeRow(plr)
        local r = Rows[plr]
        if r then
            r.frame:Destroy()
            Rows[plr] = nil
        end
        updateEmpty()
    end

    local function addRow(plr)
        if plr == LP or Rows[plr] then return end
        local rf = frame(plist, "card", UDim2.new(1, 0, 0, 46), {Name = string.lower(plr.DisplayName) .. "_" .. plr.UserId})
        corner(rf, "s")
        local rowStroke = New("UIStroke", {Parent = rf, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        local function paint()
            local isSel = Selected == plr
            rowStroke.Color = isSel and Accent or T.stroke
            rowStroke.Thickness = isSel and 2 or 1
        end
        style(rowStroke, paint)

        local thumb = New("ImageLabel", {Parent = rf, Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 8, 0.5, -16),
            BorderSizePixel = 0, Image = ""})
        paintBG(thumb, "off")
        New("UICorner", {Parent = thumb, CornerRadius = UDim.new(1, 0)})
        label(rf, plr.DisplayName, 13, "text", true, {Position = UDim2.fromOffset(48, 6), Size = UDim2.new(1, -78, 0, 18)})
        label(rf, "@" .. plr.Name, 10, "sub", false, {Position = UDim2.fromOffset(48, 25), Size = UDim2.new(1, -78, 0, 14)})
        local dot = New("Frame", {Parent = rf, Size = UDim2.fromOffset(8, 8), Position = UDim2.new(1, -18, 0.5, -4),
            BackgroundColor3 = GOOD, BorderSizePixel = 0, Visible = false})
        New("UICorner", {Parent = dot, CornerRadius = UDim.new(1, 0)})
        local hit = New("TextButton", {Parent = rf, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3})
        hit.MouseButton1Click:Connect(function() selectPlayer(plr) end)

        Rows[plr] = {frame = rf, stroke = rowStroke, dot = dot, paint = paint}

        -- avatar thumbnail (async, guarded)
        task.spawn(function()
            local okT, content = pcall(function()
                return (Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48))
            end)
            if okT and content and thumb.Parent then thumb.Image = content end
        end)

        refreshRow(plr)
        updateEmpty()
    end

    ---------------------------------------------------------------- Controls
    local fact = place(feature(tab, "Rocket", "Fling Controls", "Fling the selected player. Stop returns you to where you started"))
    local ab = fact.Body()
    button(ab, "Fling Selected", UDim2.fromOffset(112, 28), function()
        if not Selected then setStatus("Select a player first") return end
        startFling(Selected)
    end, true)
    button(ab, "Stop (Selected)", UDim2.fromOffset(112, 28), function()
        if not Selected then setStatus("Select a player first") return end
        if ActiveData[Selected] then
            stopFling(Selected)
            setStatus("Stopped " .. Selected.DisplayName)
        else
            setStatus("Not flinging " .. Selected.DisplayName)
        end
    end)
    button(ab, "Stop All", UDim2.fromOffset(84, 28), function()
        stopAll()
        setStatus("Stopped all")
    end)
    statusLabel = label(ab, "Status: ready", 11, "sub", false, {Size = UDim2.new(1, -10, 0, 16)})

    ---------------------------------------------------------------- MM2 quick fling
    local mq = place(feature(tab, "Rocket", "MM2 Quick Fling", "Fling the Sheriff, the Murderer or everyone with the settings below"))
    local mb = mq.Body()
    local function mm2Role(plr)
        local c = plr.Character
        local bp = plr:FindFirstChildOfClass("Backpack")
        if (c and c:FindFirstChild("Knife")) or (bp and bp:FindFirstChild("Knife")) then return "Murderer" end
        if (c and c:FindFirstChild("Gun")) or (bp and bp:FindFirstChild("Gun")) then return "Sheriff" end
        return "Innocent"
    end
    local function flingRole(role)
        local n = 0
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and mm2Role(p) == role then startFling(p); n += 1 end
        end
        setStatus(n > 0 and ("Flinging the " .. role) or (role .. " not found"))
    end
    button(mb, "Fling Sheriff", UDim2.fromOffset(100, 28), function() flingRole("Sheriff") end, true)
    button(mb, "Fling Murderer", UDim2.fromOffset(104, 28), function() flingRole("Murderer") end, true)
    button(mb, "Fling All", UDim2.fromOffset(84, 28), function()
        local n = 0
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then startFling(p); n += 1 end
        end
        setStatus("Flinging " .. n .. " player(s)")
    end, true)

    ---------------------------------------------------------------- Power settings
    local fpow = place(feature(tab, "Dash", "Fling Power", "Power, spin, lift, prediction and time limit"))
    local pb = fpow.Body()
    local function addSl(text, min, max, val, show, apply)
        local lb = label(pb, text .. ": " .. show(val), 11, "sub", false, {Size = UDim2.new(1, -10, 0, 16)})
        slider(pb, min, max, val, function(v)
            apply(v)
            lb.Text = text .. ": " .. show(v)
        end, UDim2.new(1, -10, 0, 6))
    end
    local function plain(v) return tostring(v) end
    addSl("Power", 500, 9000, CONFIG.Power, plain, function(v) CONFIG.Power = v end)
    addSl("Spin", 1000, 9999, CONFIG.Spin, plain, function(v) CONFIG.Spin = v end)
    addSl("Lift", 0, 1000, CONFIG.Lift, plain, function(v) CONFIG.Lift = v end)
    addSl("Prediction", 0, 40, math.floor(CONFIG.Lead * 100 + 0.5), function(v) return string.format("%.2fs", v / 100) end,
        function(v) CONFIG.Lead = v / 100 end)
    addSl("Max time per target", 1, 15, CONFIG.MaxTime, function(v) return v .. "s" end, function(v) CONFIG.MaxTime = v end)
    addSl("Dash run-up", 4, 40, CONFIG.DashDist, function(v) return v .. " studs" end, function(v) CONFIG.DashDist = v end)
    addSl("Bounce height", 1, 12, CONFIG.BounceHeight, function(v) return v .. " studs" end, function(v) CONFIG.BounceHeight = v end)
    addSl("Impulse gap", 5, 60, math.floor(CONFIG.ImpulseGap * 100 + 0.5), function(v) return string.format("%.2fs", v / 100) end,
        function(v) CONFIG.ImpulseGap = v / 100 end)
    addSl("Aim assist radius", 20, 200, CONFIG.AimRadius, function(v) return v .. " px" end, function(v) CONFIG.AimRadius = v end)

    ---------------------------------------------------------------- Behaviour
    local fdir = place(feature(tab, "Follow", "Direction: Toward", "Off = launch the target away from you, on = toward you"))
    featToggle(fdir, "fling_dir", function() CONFIG.Direction = -1 end, function() CONFIG.Direction = 1 end)

    local fnc = place(feature(tab, "Shield", "Anti-Fling (No Collide)", "Other players stop colliding with you; huge velocity is zeroed"))
    do
        local afParts = setmetatable({}, {__mode = "k"}) -- parts whose collision we switched off (restored when turned off)
        local afPrevV, afPrevW = nil, nil
        local function afStep(skipSpikes)
            -- 1) other players' bodies stop colliding with yours, so their pushes can't reach you
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    for _, part in ipairs(p.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            pcall(function() part.CanCollide = false end)
                            afParts[part] = true
                        end
                    end
                end
            end
            -- 2) cancel velocity or spin you didn't produce yourself, before physics moves you this step
            local char = LP.Character
            local r = char and char:FindFirstChild("HumanoidRootPart")
            if not r then afPrevV, afPrevW = nil, nil return end
            if not skipSpikes then
                local v, w = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
                local pv = afPrevV and afPrevV.Magnitude or 0
                local pw = afPrevW and afPrevW.Magnitude or 0
                -- a fling is a sudden jump in speed within one physics step; gravity/jumps/landings are gentler
                if v.Magnitude - pv > 120 or (v.Magnitude > 300 and v.Magnitude > pv) then
                    r.AssemblyLinearVelocity = afPrevV or Vector3.zero
                end
                if w.Magnitude - pw > 40 then
                    r.AssemblyAngularVelocity = afPrevW or Vector3.zero
                end
            end
            afPrevV, afPrevW = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
        end
        local function afRestore()
            for part in pairs(afParts) do
                pcall(function() part.CanCollide = true end)
            end
            afParts = {}
            afPrevV, afPrevW = nil, nil
        end
        featToggle(fnc, "fling_nocollide", function()
            loop("fling_nocollide", RunService.Stepped, function() afStep(false) end)
        end, function() unloop("fling_nocollide"); afRestore() end)
    end

    ---------------------------------------------------------------- Fling mode picker
    local fmode = place(feature(tab, "Rocket", "Fling Mode", "Classic, Spin, Impulse, Magnet, Bounce, Dash, Jump, Teleport, Void"))
    local mb = fmode.Body()
    local modeDesc = label(mb, MODE_DESC.Classic, 11, "sub", false, {Size = UDim2.new(1, -10, 0, 30), TextWrapped = true})
    dropdown(mb, function() return MODE_LIST end, function(m)
        CONFIG.Mode = m
        modeDesc.Text = MODE_DESC[m] or ""
        -- switching mode mid-fling just changes the motion on the next frame
        if #ActiveList > 0 then setStatus("Mode: " .. m) end
    end, "Classic", 200)

    ---------------------------------------------------------------- Click / Aim fling
    -- tap or click a player (aim assist snaps to the nearest one on screen) to select + fling them
    local function pickPlayer(vp)
        local cam = Workspace.CurrentCamera
        if not cam then return nil end
        local ray = cam:ViewportPointToRay(vp.X, vp.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {LP.Character}
        local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
        if hit then
            local model = hit.Instance:FindFirstAncestorOfClass("Model")
            local p = model and Players:GetPlayerFromCharacter(model)
            if p and p ~= LP then return p end
        end
        local best, bestD = nil, CONFIG.AimRadius
        for _, p in ipairs(Players:GetPlayers()) do
            local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local sp, onScreen = cam:WorldToViewportPoint(r.Position)
                if onScreen then
                    local dd = (Vector2.new(sp.X, sp.Y) - vp).Magnitude
                    if dd < bestD then best, bestD = p, dd end
                end
            end
        end
        return best
    end
    local function clickFling(vp)
        local p = pickPlayer(vp)
        if p then
            selectPlayer(p)
            startFling(p)
        end
    end

    local fclick = place(feature(tab, "Selector", "Click / Aim Fling", "Click (or tap) a player to fling them. Aim assist snaps to the nearest player"))
    featToggle(fclick, "fling_click", function()
        loop("fling_click", UIS.InputBegan, function(input, processed)
            if processed then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                clickFling(UIS:GetMouseLocation())
            end
        end)
        loop("fling_tap", UIS.TouchTap, function(positions, processed)
            if processed or not positions[1] then return end
            clickFling(positions[1] + GuiService:GetGuiInset())
        end)
        flingToast("Click / Aim Fling on - click a player", "good")
    end, function()
        unloop("fling_click")
        unloop("fling_tap")
    end)

    ---------------------------------------------------------------- Target / Lock fling
    local flock = place(feature(tab, "Follow", "Target Lock Fling", "Stays locked on the selected player: no timeout, re-engages after respawn or a successful fling"))
    featToggle(flock, "fling_lock", function()
        if not Selected then
            setStatus("Select a player first")
            flingToast("Select a player first", "bad")
            featureToggles["fling_lock"].Off()
            return
        end
        lockOn = true
        lockedPlr = Selected
        lockT = 0
        loop("fling_lock", RunService.Heartbeat, function()
            local now = os.clock()
            if now - lockT < 0.8 then return end
            lockT = now
            if Selected ~= lockedPlr then
                if lockedPlr then stopFling(lockedPlr) end
                lockedPlr = Selected
            end
            if lockedPlr and lockedPlr.Parent and not ActiveData[lockedPlr] then
                startFling(lockedPlr)
            end
        end)
    end, function()
        lockOn = false
        unloop("fling_lock")
        if lockedPlr then stopFling(lockedPlr) end
        lockedPlr = nil
    end)

    ---------------------------------------------------------------- players + lifecycle
    for _, plr in ipairs(Players:GetPlayers()) do addRow(plr) end
    updateEmpty()

    connect(Players.PlayerAdded, addRow)
    connect(Players.PlayerRemoving, function(plr)
        stopFling(plr)
        if Selected == plr then selectPlayer(nil) end
        removeRow(plr)
    end)
    -- your own respawn resets everything
    connect(LP.CharacterRemoving, function()
        if #ActiveList > 0 then
            stopAll()
            setStatus("Character reset - stopped")
        end
    end)
end, "player fling modes & anti-fling")

------------------------------------------------------------------------
-- TAB: ANIMATIONS (Roblox built-in R15 animation packs, mix-and-match per movement state, 3 config slots)
-- IDs: Roblox catalog animation packs (create.roblox.com/docs/animation/using)
------------------------------------------------------------------------
addHubTab("Animations", "Dash", function(tab)
    local PACKS = {
        Astronaut  = {idle = {891621366, 891633237}, walk = 891636393,  run = 891636393,  jump = 891627522,  fall = 891617961,  climb = 891609353,  swim = 891639666,  swimidle = 891663592},
        Bubbly     = {idle = {910004836, 910009958}, walk = 910034870,  run = 910025107,  jump = 910016857,  fall = 910001910,  climb = 909997997,  swim = 910028158,  swimidle = 910030921},
        Cartoony   = {idle = {742637544, 742638445}, walk = 742640026,  run = 742638842,  jump = 742637942,  fall = 742637151,  climb = 742636889,  swim = 742639220,  swimidle = 742639812},
        Elder      = {idle = {845397899, 845400520}, walk = 845403856,  run = 845386501,  jump = 845398858,  fall = 845396048,  climb = 845392038,  swim = 845401742,  swimidle = 845403127},
        Knight     = {idle = {657595757, 657568135}, walk = 657552124,  run = 657564596,  jump = 658409194,  fall = 657600338,  climb = 658360781,  swim = 657560551,  swimidle = 657557095},
        Levitation = {idle = {616006778, 616008087}, walk = 616013216,  run = 616010382,  jump = 616008936,  fall = 616005863,  climb = 616003713,  swim = 616011509,  swimidle = 616012453},
        Mage       = {idle = {707742142, 707855907}, walk = 707897309,  run = 707861613,  jump = 707853694,  fall = 707829716,  climb = 707826056,  swim = 707876443,  swimidle = 707894699},
        Ninja      = {idle = {656117400, 656118341}, walk = 656121766,  run = 656118852,  jump = 656117878,  fall = 656115606,  climb = 656114359,  swim = 656119721,  swimidle = 656121397},
        Oldschool  = {idle = {5319828216, 5319831086}, walk = 5319847204, run = 5319844329, jump = 5319841935, fall = 5319839762, climb = 5319816685, swim = 5319850266, swimidle = 5319852613},
        Pirate     = {idle = {750781874, 750782770}, walk = 750785693,  run = 750783738,  jump = 750782230,  fall = 750780242,  climb = 750779899,  swim = 750784579,  swimidle = 750785176},
        Robot      = {idle = {616088211, 616089559}, walk = 616095330,  run = 616091570,  jump = 616090535,  fall = 616087089,  climb = 616086039,  swim = 616092998,  swimidle = 616094091},
        Rthro      = {idle = {2510197257, 2510196951}, walk = 2510202577, run = 2510198475, jump = 2510197830, fall = 2510195892, climb = 2510192778, swim = 2510199791, swimidle = 2510201162},
        Stylish    = {idle = {616136790, 616138447}, walk = 616146177,  run = 616140816,  jump = 616139451,  fall = 616134815,  climb = 616133594,  swim = 616143378,  swimidle = 616144772},
        Superhero  = {idle = {616111295, 616113536}, walk = 616122287,  run = 616117076,  jump = 616115533,  fall = 616108001,  climb = 616104706,  swim = 616119360,  swimidle = 616120861},
        Toy        = {idle = {782841498, 782845736}, walk = 782843345,  run = 782842708,  jump = 782847020,  fall = 782846423,  climb = 782843869,  swim = 782844582,  swimidle = 782845186},
        Vampire    = {idle = {1083445855, 1083450166}, walk = 1083473930, run = 1083462077, jump = 1083455352, fall = 1083443587, climb = 1083439238, swim = 1083464683, swimidle = 1083467779},
        Werewolf   = {idle = {1083195517, 1083214717}, walk = 1083178339, run = 1083216690, jump = 1083218792, fall = 1083189019, climb = 1083182000, swim = 1083222527, swimidle = 1083225406},
        Zombie     = {idle = {616158929, 616160636}, walk = 616168032,  run = 616163682,  jump = 616161997,  fall = 616157476,  climb = 616156119,  swim = 616165109,  swimidle = 616166655},
    }
    local PACK_LIST = {"Default"}
    do
        local names = {}
        for n in pairs(PACKS) do table.insert(names, n) end
        table.sort(names)
        for _, n in ipairs(names) do table.insert(PACK_LIST, n) end
    end

    -- movement states: key, title, icon, Animate folder, Animation children inside it
    local STATES = {
        {"idle",     "Idle",          "User",    "idle",     {"Animation1", "Animation2"}},
        {"walk",     "Walk",          "Feather", "walk",     {"WalkAnim"}},
        {"run",      "Run",           "Dash",    "run",      {"RunAnim"}},
        {"jump",     "Jump",          "Jump",    "jump",     {"JumpAnim"}},
        {"fall",     "Fall",          "Spin",    "fall",     {"FallAnim"}},
        {"climb",    "Climb",         "Tools",   "climb",    {"ClimbAnim"}},
        {"swim",     "Swim",          "Compass", "swim",     {"Swim"}},
        {"swimidle", "Swim Idle",     "Eye",     "swimidle", {"SwimIdle"}},
    }
    local choice = {}
    for _, st in ipairs(STATES) do choice[st[1]] = "Default" end
    local stateDD = {}
    local warnedRig = false
    local statusL, lastReport = nil, nil
    local function setStatus(t)
        if statusL and statusL.Parent then statusL.Text = t end
    end
    local function report(msg) -- shows problems on screen instead of failing silently
        setStatus(msg)
        if msg ~= lastReport then
            lastReport = msg
            toast(msg:sub(1, 90), "bad", 3.5)
        end
    end
    local prioMode = "Normal"
    local RUN_AT = 14 -- studs/s: slower movement plays Walk, normal / fast movement plays Run

    local function anyCustom()
        for _, st in ipairs(STATES) do if choice[st[1]] ~= "Default" then return true end end
        return false
    end

    ---------------------------------------------------------------- animation driver
    -- Instead of editing the game's Animate script (many games ignore or rebuild it), the default Animate is
    -- switched off and the chosen animations are played straight on the character's Animator. Animator tracks
    -- played by the local client replicate, so other players see them too.
    local D = {conn = nil, char = nil, seen = nil, seenT = 0, tracks = {}, orig = {}, cur = nil, curId = nil, acc = 0}
    local SIT = {"sit", "SitAnim"}

    local function readOrig(animate)
        D.orig = {}
        if not animate then return end
        for _, st in ipairs(STATES) do
            local folder = animate:FindFirstChild(st[4])
            local list = {}
            for i, nm in ipairs(st[5]) do
                local a = folder and folder:FindFirstChild(nm)
                if a and a:IsA("Animation") and a.AnimationId ~= "" then list[i] = a.AnimationId end
            end
            D.orig[st[1]] = list
        end
        local sf = animate:FindFirstChild(SIT[1])
        local sa = sf and sf:FindFirstChild(SIT[2])
        if sa and sa:IsA("Animation") and sa.AnimationId ~= "" then D.orig.sit = {sa.AnimationId} end
    end

    local function resolveId(key)
        local pack = PACKS[choice[key] or "Default"]
        if pack then
            local id = (key == "idle") and pack.idle[1] or pack[key]
            if id then return "rbxassetid://" .. id end
        end
        local o = D.orig[key]
        return o and o[1] or nil
    end

    local function getTrack(key)
        local id = resolveId(key)
        if not id then return nil end
        local ck = key .. "|" .. id
        local tr = D.tracks[ck]
        if tr == nil then
            local ok, res = pcall(function()
                local a = Instance.new("Animation")
                a.AnimationId = id
                return D.animator:LoadAnimation(a)
            end)
            if ok and res then
                local prio = Enum.AnimationPriority.Movement
                if prioMode == "Override game" then prio = Enum.AnimationPriority.Action
                elseif key == "idle" then prio = Enum.AnimationPriority.Idle end
                pcall(function() res.Priority = prio end)
                pcall(function() res.Looped = (key ~= "jump") end)
                tr = res
            else
                tr = false
                report("Could not load animation: " .. tostring(res))
            end
            D.tracks[ck] = tr
        end
        return tr or nil, ck
    end

    local function stopCur(fade)
        if D.curTrack then pcall(function() D.curTrack:Stop(fade or 0.2) end) end
        D.curTrack, D.cur, D.curId = nil, nil, nil
    end

    local function setAnimate(char, disabled)
        local an = char and char:FindFirstChild("Animate")
        if an and an:IsA("LocalScript") then pcall(function() an.Disabled = disabled end) end
    end

    local function bind(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if not (hum and root and animator) then return false end
        local animate = char:FindFirstChild("Animate")
        if not animate and os.clock() - D.seenT < 2 then return false end -- give the Animate script a moment to appear
        if hum.RigType ~= Enum.HumanoidRigType.R15 then
            report("Your character is R6 - these packs only work on R15")
            D.char = char; D.hum = nil
            return false
        end
        stopCur(0)
        D.tracks = {}
        D.char, D.hum, D.root, D.animator, D.animate = char, hum, root, animator, animate
        readOrig(animate)
        if animate then
            pcall(function() animate.Disabled = true end)
            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() tr:Stop(0) end) end
        end
        return true
    end

    local function wantedState()
        local hum, root = D.hum, D.root
        local ST = Enum.HumanoidStateType
        local st = hum:GetState()
        local v = root.AssemblyLinearVelocity
        local hs = Vector3.new(v.X, 0, v.Z).Magnitude
        if st == ST.Dead or st == ST.PlatformStanding or st == ST.Ragdoll or st == ST.FallingDown or st == ST.GettingUp or st == ST.Physics then
            return nil, 1
        elseif st == ST.Seated then
            return "sit", 1
        elseif st == ST.Climbing then
            return "climb", math.abs(v.Y) / 5
        elseif st == ST.Swimming then
            if hs > 1 then return "swim", 1 end
            return "swimidle", 1
        elseif st == ST.Jumping then
            return "jump", 1
        elseif st == ST.Freefall then
            return "fall", 1
        end
        if hs > 0.75 then
            return (hs >= RUN_AT) and "run" or "walk", math.clamp(hs / 16, 0.25, 3)
        end
        return "idle", 1
    end

    local function step()
        local char = LP.Character
        if char ~= D.seen then D.seen = char; D.seenT = os.clock(); D.char = nil; D.curTrack = nil; D.cur = nil end
        if not char then return end
        if D.char ~= char then
            if not bind(char) then return end
        end
        if not D.hum or not D.hum.Parent or not D.animator or not D.animator.Parent then D.char = nil return end
        if D.animate and D.animate.Parent and not D.animate.Disabled then D.animate.Disabled = true end -- the game turned it back on
        if D.hum.Health <= 0 then stopCur(0.1) return end
        local key, speed = wantedState()
        if not key then stopCur(0.1) return end
        local tr, ck = getTrack(key)
        if not tr then stopCur(0.1) return end
        if D.curTrack ~= tr then
            stopCur(0.2)
            D.curTrack, D.cur, D.curId = tr, key, ck
            D.zeroT = nil
            local okp, errp = pcall(function() tr:Play(0.2); tr:AdjustSpeed(speed) end)
            if not okp then report("Play failed: " .. tostring(errp)) end
        else
            if not tr.IsPlaying then pcall(function() tr:Play(0.2) end) end
            pcall(function() tr:AdjustSpeed(speed) end)
        end
        local len = 0
        pcall(function() len = tr.Length end)
        if len == 0 then
            D.zeroT = D.zeroT or os.clock()
            if os.clock() - D.zeroT > 3 then report("Animation did not load (" .. key .. ") - the game may block this asset") end
        else
            D.zeroT = nil
            lastReport = nil
            setStatus(string.format("Active  |  %s: %s  |  %s", key, tostring(choice[key] or "Default"), (tostring(D.hum.RigType):gsub("Enum%.HumanoidRigType%.", ""))))
        end
    end

    local function deactivate()
        if D.conn then D.conn:Disconnect(); D.conn = nil end
        stopCur(0.1)
        for _, tr in pairs(D.tracks) do if tr then pcall(function() tr:Stop(0); tr:Destroy() end) end end
        D.tracks = {}
        setAnimate(LP.Character, false) -- hand control back to the game's own Animate script
        D.char, D.seen, D.hum, D.animator, D.animate = nil, nil, nil, nil, nil
        setStatus("Off - all Default")
    end

    -- turns the driver on while any state uses a pack, off again when everything is Default
    local function refresh()
        if anyCustom() then
            if not D.conn then
                setStatus("Starting...")
                D.char, D.seen, D.curTrack = nil, nil, nil
                D.conn = RunService.Heartbeat:Connect(function(dt)
                    D.acc += dt
                    if D.acc < 0.04 then return end
                    D.acc = 0
                    local ok, err = pcall(step)
                    if not ok then report("Animation error: " .. tostring(err)) end
                end)
            end
        elseif D.conn then
            deactivate()
        end
    end
    local function applyNow() refresh() end

    local function setChoice(key, pack, silent)
        if pack ~= "Default" and not PACKS[pack] then return end
        choice[key] = pack
        if stateDD[key] then stateDD[key].Set(pack) end
        if not silent then applyNow() end
    end

    ---------------------------------------------------------------- all states at once
    local fst = feature(tab, "Eye", "Animation Status", "Live state of the animation engine")
    statusL = label(fst.Body(), "Off - all Default", 11, "sub", false, {Size = UDim2.new(1, 0, 0, 30), TextWrapped = true, TextTruncate = Enum.TextTruncate.None})
    local fpr = feature(tab, "Shield", "Override Mode", "Use Action priority if the game keeps overriding your animations")
    dropdown(fpr.Body(), function() return {"Normal", "Override game"} end, function(m)
        prioMode = m
        for _, tr in pairs(D.tracks) do if tr then pcall(function() tr:Stop(0); tr:Destroy() end) end end
        D.tracks = {}
        D.curTrack, D.cur = nil, nil
        toast("Override mode: " .. m, "good", 1.2)
    end, "Normal", 150)
    local fall = feature(tab, "Game", "Animation Pack", "Apply one built-in pack to every movement state")
    local allDD
    allDD = dropdown(fall.Body(), function() return PACK_LIST end, function(pack)
        for _, st in ipairs(STATES) do setChoice(st[1], pack, true) end
        applyNow()
        toast("Animations: " .. pack, "good", 1.4)
    end, "Default", 150)
    button(fall.Right, "Reset", UDim2.fromOffset(60, 28), function()
        for _, st in ipairs(STATES) do setChoice(st[1], "Default", true) end
        allDD.Set("Default")
        applyNow()
        toast("Animations reset to default", "good", 1.4)
    end)

    ---------------------------------------------------------------- one picker per movement state
    for _, st in ipairs(STATES) do
        local key = st[1]
        local f = feature(tab, st[3], st[2] .. " Animation", ({walk = "Slow movement (under 14 studs/s)", run = "Normal and fast movement"})[key] or ("Pick a pack just for " .. st[2]:lower()))
        stateDD[key] = dropdown(f.Body(), function() return PACK_LIST end, function(pack)
            choice[key] = pack
            applyNow()
            toast(st[2] .. ": " .. pack, "good", 1.2)
        end, "Default", 150)
    end

    ---------------------------------------------------------------- config: 3 slots
    local SLOT_FILE = "SILO_anim_slot%d.json"
    local slot = 1
    local function slotUsed(n)
        return isfile and select(2, pcall(isfile, string.format(SLOT_FILE, n))) == true
    end
    local fcfg = feature(tab, "Save", "Animation Config", "3 slots - save your animation picks and load them later")
    local slotDD
    slotDD = dropdown(fcfg.Body(), function()
        local t = {}
        for i = 1, 3 do t[i] = "Slot " .. i .. (slotUsed(i) and " *" or "") end
        return t
    end, function(o) slot = tonumber(o:match("%d")) or 1 end, "Slot 1", 110)
    button(fcfg.Right, "Save", UDim2.fromOffset(60, 28), function()
        if not writefile then toast("File saving not supported", "bad") return end
        local ok = pcall(function() writefile(string.format(SLOT_FILE, slot), HttpService:JSONEncode(choice)) end)
        if ok then
            slotDD.Set("Slot " .. slot .. " *")
            toast("Animations saved to slot " .. slot, "good", 1.6)
        else
            toast("Could not save", "bad")
        end
    end)
    button(fcfg.Right, "Load", UDim2.fromOffset(60, 28), function()
        local file = string.format(SLOT_FILE, slot)
        if not (readfile and slotUsed(slot)) then toast("Slot " .. slot .. " is empty", "bad") return end
        local ok, d = pcall(function() return HttpService:JSONDecode(readfile(file)) end)
        if not ok or type(d) ~= "table" then toast("Slot " .. slot .. " is corrupted", "bad") return end
        for _, st in ipairs(STATES) do setChoice(st[1], tostring(d[st[1]] or "Default"), true) end
        allDD.Set("Default")
        applyNow()
        toast("Animations loaded from slot " .. slot, "good", 1.6)
    end, true)

    -- "All off" / unload: put the original animations back
    local function resetAll()
        for _, st in ipairs(STATES) do setChoice(st[1], "Default", true) end
        allDD.Set("Default")
        refresh()
    end
    offs["anim_reset"] = resetAll
    if curTabKeys then table.insert(curTabKeys, "anim_reset") end
    table.insert(unloadHooks, function() pcall(resetAll) end)
end, "built-in packs per movement state")


------------------------------------------------------------------------
-- Settings tab (page is built further down into settingsFrame) + first tab
------------------------------------------------------------------------
addHubButton("Settings", "Settings", settingsFrame)
selectHub(hubFirst or "Fling")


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
-- LOADING SCREEN: full-screen solid cover, bunny logo beside the SILO name, status text and progress bar (10 seconds)
------------------------------------------------------------------------
local function finishBoot()
    setOpen(true)
    toast("SILO v2 loaded  -  " .. S.toggleKey.Name .. " or the logo toggles the window", "good", 3.5)
end

task.spawn(function()
    -- started by the SILO loader, which already showed the loading screen: skip this one
    if ENV.SILO_SKIP_LOADER then
        -- the SILO loader is still on screen: wait until it is gone before opening the menu
        local t0 = os.clock()
        while not ENV.SILO_LOADER_DONE and os.clock() - t0 < 30 do task.wait(0.05) end
        pcall(finishBoot)
        return
    end
    -- bunny logo (transparent PNG, white-grey), written to the executor workspace and loaded with getcustomasset
    local BUNNY_B64 = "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"

    local function bunnyAsset()
        local wf = writefile
        local ga = getcustomasset or getsynasset
        if not (wf and ga) then return nil end
        local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local lut = {}
        for i = 1, 64 do lut[chars:byte(i)] = i - 1 end
        local pad = (BUNNY_B64:sub(-2) == "==") and 2 or ((BUNNY_B64:sub(-1) == "=") and 1 or 0)
        local parts, n = {}, 0
        for i = 1, #BUNNY_B64, 4 do
            local a, b, c, d = BUNNY_B64:byte(i, i + 3)
            local x = (lut[a] or 0) * 262144 + (lut[b] or 0) * 4096 + (lut[c] or 0) * 64 + (lut[d] or 0)
            n = n + 1
            parts[n] = string.char(math.floor(x / 65536) % 256, math.floor(x / 256) % 256, x % 256)
        end
        local bytes = table.concat(parts)
        if pad > 0 then bytes = bytes:sub(1, #bytes - pad) end
        local ok, asset = pcall(function()
            wf("silo_bunny_logo.png", bytes)
            return ga("silo_bunny_logo.png")
        end)
        if ok and asset and asset ~= "" then return asset end
        return nil
    end

    local conn, sg
    local ok = pcall(function()
        local function tween(o, t, props, sty, dir, ...)
            local x = TweenService:Create(o, TweenInfo.new(t, sty or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out, ...), props)
            x:Play()
            return x
        end

        -- palette (white / grey on deep charcoal, clearly visible)
        local BAR_W    = 320
        local GREY_HI  = Color3.fromRGB(250, 250, 252)
        local GREY_MID = Color3.fromRGB(176, 176, 184)
        local GREY_LO  = Color3.fromRGB(64, 64, 70)

        -- own ScreenGui: covers the WHOLE screen (status bar, notch, safe areas) and sits above everything
        sg = New("ScreenGui", {Name = "SiloLoader", ResetOnSpawn = false, IgnoreGuiInset = true,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999999999})
        pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)
        local parent = gui.Parent
        if not parent then
            local okh, h = pcall(function() return gethui and gethui() end)
            parent = (okh and typeof(h) == "Instance") and h or game:GetService("CoreGui")
        end
        sg.Parent = parent
        table.insert(unloadHooks, function() pcall(function() sg:Destroy() end) end)

        -- fade registry: plain transparency tweens (no CanvasGroup, so nothing renders washed-out or black)
        local fades = {}
        local function reg(obj, prop, target)
            fades[#fades + 1] = {obj, prop, target}
            obj[prop] = 1
            return obj
        end
        local function fadeAll(t, out)
            for _, f in ipairs(fades) do
                tween(f[1], t, {[f[2]] = out and 1 or f[3]})
            end
        end

        -- solid, fully opaque full-screen background (visible instantly, blocks clicks underneath)
        local bg = New("Frame", {Name = "Cover", Parent = sg, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0),
            BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(20, 20, 24), BackgroundTransparency = 0,
            ZIndex = 1, Active = true})
        New("UIGradient", {Parent = bg, Rotation = 90,
            Color = ColorSequence.new(Color3.fromRGB(34, 34, 39), Color3.fromRGB(12, 12, 15))})

        -- scale the whole composition to the screen
        local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local ui = math.clamp(math.min(vp.X / 720, vp.Y / 420), 0.75, 1.35)

        local center = New("Frame", {Parent = bg, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(BAR_W + 40, 190), ZIndex = 2})
        New("UIScale", {Parent = center, Scale = ui})

        -- brand row: LOGO on the left, NAME on the right (side by side)
        local brand = New("Frame", {Parent = center, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 16), Size = UDim2.fromOffset(0, 92), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 3})
        New("UIListLayout", {Parent = brand, FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 16)})

        -- logo (bunny aspect ratio 201:300)
        local logoHolder = New("Frame", {Parent = brand, BackgroundTransparency = 1, Size = UDim2.fromOffset(62, 92), LayoutOrder = 1, ZIndex = 3})
        local logoImg = New("ImageLabel", {Parent = logoHolder, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Fit,
            ImageColor3 = Color3.new(1, 1, 1), ZIndex = 4})
        local logoScale = New("UIScale", {Parent = logoImg, Scale = 0.8})
        local asset = bunnyAsset()
        if asset then
            logoImg.Image = asset
        else
            applyLogo(logoImg)          -- fallback: the normal SILO logo if the executor has no file functions
            logoImg.ImageColor3 = GREY_HI
        end
        reg(logoImg, "ImageTransparency", 0)

        -- name block: SILO + small GAMES tag
        local nameCol = New("Frame", {Parent = brand, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 92),
            AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, ZIndex = 3})
        New("UIListLayout", {Parent = nameCol, FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Left, VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 0)})
        local nameL = New("TextLabel", {Parent = nameCol, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 56),
            AutomaticSize = Enum.AutomaticSize.X, Text = "SILO", TextSize = 54, Font = Enum.Font.GothamBlack,
            TextColor3 = GREY_HI, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 4})
        reg(nameL, "TextTransparency", 0)
        local tagL = New("TextLabel", {Parent = nameCol, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X, Text = "G  A  M  E  S", TextSize = 13, Font = Enum.Font.GothamMedium,
            TextColor3 = GREY_MID, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 4})
        reg(tagL, "TextTransparency", 0.1)

        -- status (left) + percent (right)
        local statusL = New("TextLabel", {Parent = center, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0),
            Position = UDim2.new(0.5, -BAR_W / 2, 0, 124), Size = UDim2.fromOffset(BAR_W - 60, 18), Text = "Fetching Roblox Server...",
            TextSize = 13, Font = Enum.Font.GothamMedium, TextColor3 = GREY_MID, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4})
        reg(statusL, "TextTransparency", 0)
        local pctL = New("TextLabel", {Parent = center, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(0.5, BAR_W / 2, 0, 124), Size = UDim2.fromOffset(56, 18), Text = "0%",
            TextSize = 13, Font = Enum.Font.GothamBold, TextColor3 = GREY_HI, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4})
        reg(pctL, "TextTransparency", 0)

        -- progress bar with moving shine
        local bar = New("Frame", {Parent = center, BackgroundColor3 = GREY_LO, BorderSizePixel = 0, ClipsDescendants = true,
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 150), Size = UDim2.fromOffset(BAR_W, 6), ZIndex = 4})
        New("UICorner", {Parent = bar, CornerRadius = UDim.new(1, 0)})
        reg(bar, "BackgroundTransparency", 0)
        local fill = New("Frame", {Parent = bar, BackgroundColor3 = GREY_HI, BorderSizePixel = 0, ClipsDescendants = true,
            Size = UDim2.fromScale(0, 1), ZIndex = 5})
        New("UICorner", {Parent = fill, CornerRadius = UDim.new(1, 0)})
        reg(fill, "BackgroundTransparency", 0)
        local shine = New("Frame", {Parent = fill, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            Size = UDim2.new(0, 70, 1, 0), Position = UDim2.new(0, -70, 0, 0), ZIndex = 6})
        New("UIGradient", {Parent = shine, Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1)})})
        reg(shine, "BackgroundTransparency", 0)

        -- intro: content fades in (the cover is already solid), brand glides up, logo pops
        local brandBase = brand.Position
        brand.Position = brandBase + UDim2.fromOffset(0, 14)
        fadeAll(0.6, false)
        tween(brand, 0.7, {Position = brandBase}, Enum.EasingStyle.Quart)
        tween(logoScale, 0.7, {Scale = 1}, Enum.EasingStyle.Back)
        task.wait(0.75)

        -- idle loops are tweens (smooth, no per-frame flicker)
        local breathe = tween(logoScale, 1.2, {Scale = 1.06}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
        local sweep = tween(shine, 1.3, {Position = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1)

        -- percent text follows the real bar size every frame
        conn = RunService.Heartbeat:Connect(function()
            pctL.Text = string.format("%d%%", math.floor(math.clamp(fill.Size.X.Scale, 0, 1) * 100 + 0.5))
        end)

        -- status text cross-fades when it changes
        local statusToken = 0
        local function setStatus(txt)
            if statusL.Text == txt then return end
            statusToken += 1
            local mine = statusToken
            tween(statusL, 0.15, {TextTransparency = 1})
            task.delay(0.16, function()
                if mine ~= statusToken or not statusL.Parent then return end
                statusL.Text = txt
                tween(statusL, 0.25, {TextTransparency = 0})
            end)
        end

        -- 10 second timeline: {bar target, seconds to get there, status shown on arrival}
        local stages = {
            {0.18, 2.0, nil},
            {0.42, 2.4, "Connecting to SILO..."},
            {0.64, 2.0, "Loading modules..."},
            {0.86, 2.2, "Preparing games..."},
            {1.00, 1.4, "Almost ready..."},
        }
        for _, st in ipairs(stages) do
            if st[3] then setStatus(st[3]) end
            tween(fill, st[2], {Size = UDim2.fromScale(st[1], 1)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
            task.wait(st[2])
        end
        fill.Size = UDim2.fromScale(1, 1)
        setStatus("Ready!")
        task.wait(0.5)

        -- exit: everything fades out smoothly, then the cover is removed
        breathe:Cancel(); sweep:Cancel()
        fadeAll(0.5, true)
        tween(bg, 0.5, {BackgroundTransparency = 1})
        tween(logoScale, 0.5, {Scale = 1.15}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.wait(0.55)
        if conn then conn:Disconnect(); conn = nil end
        sg:Destroy()
    end)
    if conn then pcall(function() conn:Disconnect() end) end
    if not ok then pcall(function() if sg then sg:Destroy() end end) end
    pcall(finishBoot)
end)
