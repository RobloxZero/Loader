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
    {Key = "BROOKHAVEN", Name = "Brookhaven RP", Blurb = "Brookhaven RP",
     HideCategories = {"Avatar", "Required Heads", "Avatar Effects / Fires / Smokes", "Gamepass - Avatar Effects", "Fires", "Fires and Smokes", "Shaders", "Troll Players / Anti Tools / Sign", "Anti Tools", "Sign", "Props", "House", "Vehicles", "Teleports", "Information", "Name & Bio", "Items / Tools", "Music", "Phonk", "Funk", "Random Music & Memes", "Forro"}, Source = [==[
do
	if not game:IsLoaded() then game.Loaded:Wait() end
	while not game:GetService("Players").LocalPlayer do task.wait() end
end

--// Brookhaven RP features for SILO GAMES.
--// The feature code below is the original Brookhaven module; this small adapter turns its
--// UI calls (UI.Toggle / UI.Button / UI.Input / UI.Slider / Grid ...) into SILO feature rows.
local ENV = (getgenv and getgenv()) or _G
if ENV.SILO_BROOKHAVEN and ENV.SILO_BROOKHAVEN.Unload then pcall(ENV.SILO_BROOKHAVEN.Unload) end

local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local Lighting        = game:GetService("Lighting")
local Workspace       = game:GetService("Workspace")
local TweenService    = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local StarterGui      = game:GetService("StarterGui")
local LP = Players.LocalPlayer
local function svc(n) return game:GetService(n) end

local Features, Cleanups = {}, {}
local function notify(msg)
	local f = ENV.SILO_NOTIFY
	if f then
		local ok = pcall(f, tostring(msg))
		if ok then return end
	end
	pcall(function() StarterGui:SetCore("SendNotification", {Title = "SILO", Text = tostring(msg), Duration = 3}) end)
end
local function addCleanup(fn) Cleanups[#Cleanups + 1] = fn end

local function makeCatTab(name)
	local tab = {}
	function tab.add(id, pill, full) return {id = id, cur = full} end
	return tab
end

local UI = {}
function UI.Header(p, text) p.cur = text end
function UI.Info(p, text)
	Features[#Features + 1] = {page = p.cur, kind = "info", label = text}
end
function UI.Button(p, text, fn)
	Features[#Features + 1] = {page = p.cur, kind = "button", label = text, set = function() task.spawn(fn) end}
end
function UI.Toggle(p, text, default, fn)
	local value, bound = default and true or false, nil
	Features[#Features + 1] = {page = p.cur, kind = "toggle", label = text,
		get = function() return value end,
		set = function(v) value = v and true or false; task.spawn(fn, value) end,
		bind = function(setter) bound = setter end}
	local obj = {}
	function obj.Set(v, silent)
		value = v and true or false
		if bound then pcall(bound, value) end
		if not silent then task.spawn(fn, value) end
	end
	function obj.Get() return value end
	return obj
end
function UI.Input(p, placeholder, btn, fn)
	local text = ""
	Features[#Features + 1] = {page = p.cur, kind = "input", label = btn, placeholder = placeholder,
		get = function() return text end,
		set = function(v) text = tostring(v or ""); task.spawn(fn, text) end}
end
function UI.Slider(p, text, min, max, default, fn)
	local value = default
	Features[#Features + 1] = {page = p.cur, kind = "slider", label = text, opts = {min = min, max = max, step = 1},
		get = function() return value end,
		set = function(v) value = math.clamp(math.floor((tonumber(v) or min) + 0.5), min, max); task.spawn(fn, value) end}
end
local function Grid(p, cols, items, toggleable)
	Features[#Features + 1] = {page = p.cur, kind = "grid", label = "", cols = cols, items = items, toggleable = toggleable}
end

local API = {Features = Features, Embedded = true}
function API.Unload()
	for _, fn in ipairs(Cleanups) do pcall(fn) end
	table.clear(Cleanups)
	if ENV.SILO_BROOKHAVEN == API then ENV.SILO_BROOKHAVEN = nil end
end
ENV.SILO_BROOKHAVEN = API
ENV.SILO_GAME_API = API

do
	local ok, err = pcall(function()
		local ReplicatedStorage = svc("ReplicatedStorage")
		local SoundService = svc("SoundService")
		local Debris = svc("Debris")

		local BHAlive = true
		local startTick = tick()
		local BHConns = setmetatable({}, {__mode = "k"}) -- weak: finished connections are collected, live ones get disconnected on unload
		local BHCreated = {} -- instances made by the shader pack, destroyed on unload
		local RealInstance = Instance
		local function BHHeartbeat(fn)
			local c = RunService.Heartbeat:Connect(fn)
			BHConns[c] = true
			return c
		end

		-- ---------- tab + categories ----------
		local BHTab = makeCatTab("Brookhaven")
		local function cat(id, pill, full)
			local p = BHTab.add(id, pill, full)
			UI.Header(p, full)
			return p
		end
		local pInfo   = cat("Info",     "Info",       "Information")
		local pShade  = cat("Shaders",  "Shaders",    "Shaders")
		local pFx     = cat("Effects",  "Effects",    "Avatar Effects / Fires / Smokes")
		local pAvatar = cat("Avatar",   "Avatar",     "Avatar")
		local pTroll  = cat("Troll",    "Troll",      "Troll Players / Anti Tools / Sign")
		local pProps  = cat("Props",    "Props",      "Props")
		local pName   = cat("NameBio",  "Name & Bio", "Name & Bio")
		local pMusic  = cat("Music",    "Music",      "Music")
		local pHouse  = cat("House",    "House",      "House")
		local pCars   = cat("Vehicles", "Vehicles",   "Vehicles")
		local pTools  = cat("Tools",    "Items",      "Items / Tools")
		local pTP     = cat("Teleports", "Teleports", "Teleports")

		-- ---------- state ----------
		local State = {
			Target = nil, SelectedEffect = nil, SelectedFire = "Green", FireEnabled = false, FireLoop = nil,
			SelectedFireColor = "White", SelectedSmokeColor = "White", SelectedSkin = nil, SelectedVehicle = nil,
			PlacaText = "", RGBSpeed = 3, CarSpeed = 200, CarTurbo = 11.3,
			LoopTP = false, NameRGB = false, BioRGB = false, NameBioRGB = false, BicycleRGB = false, RadioRGB = false,
			KillAllCars = false, AntiToolsSingle = false, AntiToolsAll = false, GarageLoop = false, ShadersOn = false,
			PropRGBConn = nil, OrbitConn = nil, SpectateConn = nil, HouseRGB = nil, HouseTextRGB = nil, Hack3dHouseText = nil, VehicleRGB = nil,
			CamOrigSubject = nil, CamOrigType = nil,
		}

		-- ---------- helpers ----------
		local function resolveTarget(name)
			name = tostring(name or "")
			if name == "" then return nil end
			local direct = Players:FindFirstChild(name)
			if direct then return direct end
			local q, best = name:lower(), nil
			for _, p in ipairs(Players:GetPlayers()) do
				local n, d = p.Name:lower(), p.DisplayName:lower()
				if n == q or d == q then return p end
				if not best and (n:sub(1, #q) == q or d:sub(1, #q) == q) then best = p end
			end
			return best
		end
		local function setTarget(text)
			local p = resolveTarget(text)
			if p then
				State.Target = p.Name
				notify("Target set to: " .. p.Name)
			else
				State.Target = nil
				notify("No player matches \"" .. tostring(text) .. "\"")
			end
		end

		local function fireRE(remote, ...)
			pcall(function(...)
				local r = ReplicatedStorage:WaitForChild("RE", 5)
				if r and r:FindFirstChild(remote) then r[remote]:FireServer(...) end
			end, ...)
		end
		local function invokeRE(remote, ...)
			pcall(function(...)
				local r = ReplicatedStorage:WaitForChild("RE", 5)
				if r and r:FindFirstChild(remote) then r[remote]:InvokeServer(...) end
			end, ...)
		end
		local function findPath(root, names)
			local cur = root
			for _, n in ipairs(names) do
				cur = cur and cur:FindFirstChild(n)
			end
			return cur
		end
		local function waitPath(root, names, t)
			local cur = root
			for _, n in ipairs(names) do
				cur = cur and cur:WaitForChild(n, t or 5)
			end
			return cur
		end
		local function getRainbowColor(speed)
			return Color3.fromHSV(((tick() * (speed or 1)) % 5) / 5, 1, 1)
		end

		-- ---------- copy avatar ----------
		local function copyAvatar()
			local TPlayer = resolveTarget(State.Target)
			if not TPlayer then notify("No target selected.") return end
			if not TPlayer.Character then notify("Target has no character.") return end
			local LHumanoid = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			local THumanoid = TPlayer.Character:FindFirstChildOfClass("Humanoid")
			if not (LHumanoid and THumanoid) then return end
			local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
			if not Remotes then notify("Remotes folder not found.") return end

			local LDesc = LHumanoid:GetAppliedDescription()
			for _, acc in ipairs(LDesc:GetAccessories(true)) do
				if acc.AssetId and tonumber(acc.AssetId) then
					pcall(function() Remotes.Wear:InvokeServer(tonumber(acc.AssetId)) end)
					task.wait(0.2)
				end
			end
			if tonumber(LDesc.Shirt) then pcall(function() Remotes.Wear:InvokeServer(tonumber(LDesc.Shirt)) end) task.wait(0.2) end
			if tonumber(LDesc.Pants) then pcall(function() Remotes.Wear:InvokeServer(tonumber(LDesc.Pants)) end) task.wait(0.2) end
			if tonumber(LDesc.Face)  then pcall(function() Remotes.Wear:InvokeServer(tonumber(LDesc.Face))  end) task.wait(0.2) end

			local PDesc = THumanoid:GetAppliedDescription()
			local body = {PDesc.Torso, PDesc.RightArm, PDesc.LeftArm, PDesc.RightLeg, PDesc.LeftLeg, PDesc.Head}
			pcall(function() Remotes.ChangeCharacterBody:InvokeServer(body) end)
			task.wait(0.5)

			if tonumber(PDesc.Shirt) then pcall(function() Remotes.Wear:InvokeServer(tonumber(PDesc.Shirt)) end) task.wait(0.3) end
			if tonumber(PDesc.Pants) then pcall(function() Remotes.Wear:InvokeServer(tonumber(PDesc.Pants)) end) task.wait(0.3) end
			if tonumber(PDesc.Face)  then pcall(function() Remotes.Wear:InvokeServer(tonumber(PDesc.Face))  end) task.wait(0.3) end
			for _, v in ipairs(PDesc:GetAccessories(true)) do
				if v.AssetId and tonumber(v.AssetId) then
					pcall(function() Remotes.Wear:InvokeServer(tonumber(v.AssetId)) end)
					task.wait(0.3)
				end
			end
			local skin = TPlayer.Character:FindFirstChild("Body Colors")
			if skin then
				pcall(function() Remotes.ChangeBodyColor:FireServer(tostring(skin.HeadColor)) end)
				task.wait(0.3)
			end
			if tonumber(PDesc.IdleAnimation) then
				pcall(function() Remotes.Wear:InvokeServer(tonumber(PDesc.IdleAnimation)) end)
				task.wait(0.3)
			end
			local Bag = TPlayer:FindFirstChild("PlayersBag")
			if Bag then
				if Bag:FindFirstChild("RPName") and Bag.RPName.Value ~= "" then
					pcall(function() Remotes.RPNameText:FireServer("RolePlayName", Bag.RPName.Value) end) task.wait(0.3)
				end
				if Bag:FindFirstChild("RPBio") and Bag.RPBio.Value ~= "" then
					pcall(function() Remotes.RPNameText:FireServer("RolePlayBio", Bag.RPBio.Value) end) task.wait(0.3)
				end
				if Bag:FindFirstChild("RPNameColor") then
					pcall(function() Remotes.RPNameColor:FireServer("PickingRPNameColor", Bag.RPNameColor.Value) end) task.wait(0.3)
				end
				if Bag:FindFirstChild("RPBioColor") then
					pcall(function() Remotes.RPNameColor:FireServer("PickingRPBioColor", Bag.RPBioColor.Value) end) task.wait(0.3)
				end
			end
			notify("Avatar copied from " .. TPlayer.Name .. ".")
		end

		-- ---------- props ----------
		local function GetMyProps()
			local props = {}
			local wsCom = Workspace:FindFirstChild("WorkspaceCom")
			if not wsCom then return props end
			local myName = LP.Name
			for _, folder in ipairs(wsCom:GetChildren()) do
				for _, prop in ipairs(folder:GetChildren()) do
					if prop.Name:find(myName, 1, true) and prop:FindFirstChild("SetCurrentCFrame") then
						table.insert(props, prop)
					end
				end
			end
			return props
		end

		-- ---------- music ----------
		local function playMusic(id)
			id = tostring(id or "")
			fireRE("PlayerToolEvent", "ToolMusicText", id)
			fireRE("1Player1sHous1e", "PickHouseMusicText", id)
			fireRE("1Player1sCa1r", "PickingCarMusicText", id)
			fireRE("1NoMoto1rVehicle1s", "PickingScooterMusicText", id)
		end

		-- ---------- shaders (client-sided; every instance / loop / connection it makes is tracked and removed on unload) ----------
		local function enableShaders()
			local Instance = {new = function(...)
				local o = RealInstance.new(...)
				BHCreated[#BHCreated + 1] = o
				return o
			end}
			local player = LP
			local model = Workspace:FindFirstChild("Model")
	
			if model then
				local function setMat(obj)
					for _, c in pairs(obj:GetChildren()) do
						if c:IsA("BasePart") then c.Material = Enum.Material.Basalt
						elseif c:IsA("Model") or c:IsA("Folder") then setMat(c) end
					end
				end
				if model:FindFirstChild("001_SnowStreet") then setMat(model["001_SnowStreet"]) end
				if model:FindFirstChild("Street") then
					for _, o in pairs(model.Street:GetDescendants()) do
						if o:IsA("BasePart") then o.Material = Enum.Material.Basalt end
					end
				end
				for _, o in pairs(model:GetChildren()) do
					if o:IsA("BasePart") and (o.Name == "Sidewalk" or o.Name == "Wedge") and o.Material == Enum.Material.SmoothPlastic then
						o.Material = Enum.Material.Cobblestone
					end
				end
				model.ChildAdded:Connect(function(obj)
					if obj:IsA("BasePart") and (obj.Name == "Sidewalk" or obj.Name == "Wedge") and obj.Material == Enum.Material.SmoothPlastic then
						obj.Material = Enum.Material.Cobblestone
					end
				end)
			end
	
			local soundPart = Instance.new("Part")
			soundPart.Size = Vector3.new(1, 1, 1)
			soundPart.Transparency = 1
			soundPart.Anchored = true
			soundPart.CanCollide = false
			soundPart.Parent = Workspace
			local character = player.Character or player.CharacterAdded:Wait()
			local hrp = character:WaitForChild("HumanoidRootPart")
	
			local birdSound = Instance.new("Sound")
			birdSound.Name = "BirdsSound"
			birdSound.SoundId = "rbxassetid://1237969272"
			birdSound.Looped = true
			birdSound.Volume = 0.05
			birdSound.Parent = soundPart
	
			local wolfSound = Instance.new("Sound")
			wolfSound.SoundId = "rbxassetid://6654360741"
			wolfSound.Volume = 0.05
			wolfSound.Looped = false
			wolfSound.Parent = Workspace
	
			BHHeartbeat(function()
				if hrp and hrp.Parent then soundPart.Position = hrp.Position + Vector3.new(0, 10, 0) end
			end)
	
			local function isNight()
				local t = Lighting.ClockTime
				return (t >= 18 or t <= 6)
			end
			task.spawn(function()
				while BHAlive do
					if isNight() then
						if birdSound.IsPlaying then birdSound:Stop() end
						if wolfSound.IsPlaying then wolfSound:Stop() end
						wolfSound:Play()
					else
						if wolfSound.IsPlaying then wolfSound:Stop() end
						if not birdSound.IsPlaying then birdSound:Play() end
					end
					task.wait(20)
				end
			end)
	
			local fountainPart = Instance.new("Part")
			fountainPart.Anchored = true
			fountainPart.CanCollide = false
			fountainPart.Transparency = 1
			fountainPart.Size = Vector3.new(1, 1, 1)
			fountainPart.Position = Vector3.new(-27, 19, 15)
			fountainPart.Parent = Workspace
			local attachment = Instance.new("Attachment")
			attachment.Position = Vector3.new(-27, 19, 15)
			attachment.Parent = fountainPart
			local fountainSound = Instance.new("Sound")
			fountainSound.Name = "FountainSound"
			fountainSound.SoundId = "rbxassetid://4766793559"
			fountainSound.Looped = true
			fountainSound.Volume = 0.03
			fountainSound.EmitterSize = 10
			fountainSound.RollOffMode = Enum.RollOffMode.Linear
			fountainSound.MaxDistance = 100
			fountainSound.Parent = attachment
			fountainSound:Play()
	
			local customSound = Instance.new("Sound")
			customSound.Name = "MyCustomSound"
			customSound.SoundId = "rbxassetid://9048659736"
			customSound.Volume = 0.01
			customSound.Looped = true
			customSound.PlayOnRemove = false
			customSound.Parent = Workspace
			customSound:Play()
	
			local active = false
			local stars = {}
			local shootingStarsFolder = Instance.new("Folder", Workspace)
			shootingStarsFolder.Name = "ShootingStars"
			local STAR_COUNT = 300
			local SHOOTING_STAR_CHANCE = 0.3
			local SHOOTING_STAR_MAX = 12
			local shootingStarCooldown = 0.1
	
			local spaceSound = Instance.new("Sound", Workspace)
			spaceSound.SoundId = "rbxassetid://1843520836"
			spaceSound.Volume = 0.3
			spaceSound.Looped = true
			spaceSound.Name = "SpaceAmbience"
	
			local function createStar()
				local star = Instance.new("Part")
				local size = math.random(1, 3) * 0.5
				star.Size = Vector3.new(size, size, size)
				star.Position = Vector3.new(math.random(-1000, 1000), math.random(300, 700), math.random(-1000, 1000))
				star.Anchored = true
				star.CanCollide = false
				star.Material = Enum.Material.Neon
				local colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 180), Color3.fromRGB(180, 200, 255) }
				star.Color = colors[math.random(1, #colors)]
				star.Name = "Star"
				star.Parent = Workspace
				local light = Instance.new("PointLight", star)
				light.Brightness = 2 + math.random() * 1.5
				light.Range = 12
				task.spawn(function()
					while star.Parent and active do
						star.Transparency = 0.2 + math.sin(tick() * math.random(2, 5)) * 0.2
						RunService.Heartbeat:Wait()
					end
					if star.Parent then star:Destroy() end
				end)
				table.insert(stars, star)
			end
	
			local function createShootingStar()
				if not active then return end
				local startPos = Vector3.new(math.random(-1000, 1000), math.random(350, 600), math.random(-1000, 1000))
				local dir = Vector3.new(math.random(-1, 1), math.random(-0.1, 0.1), math.random(-1, 1)).Unit
				local speed = math.random(350, 550)
				local isFire = math.random() <= SHOOTING_STAR_CHANCE
				local color = isFire and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(255, 255, 220)
				local trailColor = isFire and ColorSequence.new(Color3.fromRGB(255, 120, 0), Color3.fromRGB(255, 230, 50))
					or ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 180))
				local star = Instance.new("Part")
				star.Size = Vector3.new(0.5, 0.5, 3)
				star.Position = startPos
				star.Anchored = true
				star.CanCollide = false
				star.Material = Enum.Material.Neon
				star.Color = color
				star.Name = "ShootingStar"
				star.Parent = shootingStarsFolder
				local att0 = Instance.new("Attachment", star)
				local att1 = Instance.new("Attachment", star)
				att1.Position = Vector3.new(0, 0, -3)
				local trail = Instance.new("Trail", star)
				trail.Attachment0 = att0
				trail.Attachment1 = att1
				trail.Lifetime = 0.35
				trail.Color = trailColor
				trail.LightEmission = 1
				trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
				local light = Instance.new("PointLight", star)
				light.Brightness = isFire and 12 or 7
				light.Range = 35
				light.Color = color
				if isFire then
					local fire = Instance.new("Fire", star)
					fire.Heat = 15
					fire.Size = 3.5
					fire.Color = Color3.fromRGB(255, 110, 0)
					fire.SecondaryColor = Color3.fromRGB(255, 210, 0)
				end
				local lifetime = math.random(1, 1.5)
				local timePassed = 0
				local conn
				conn = BHHeartbeat(function(dt)
					if not active then conn:Disconnect(); if star.Parent then star:Destroy() end; return end
					timePassed = timePassed + dt
					if timePassed >= lifetime then conn:Disconnect(); if star.Parent then star:Destroy() end; return end
					local curve = math.sin(timePassed * 20) * 0.5
					star.Position = star.Position + (dir + Vector3.new(0, curve, 0)).Unit * speed * dt
				end)
				Debris:AddItem(star, 4)
			end
	
			local function updateSky()
				local hour = Lighting.ClockTime
				local shouldBeActive = hour >= 18 or hour < 6
				if shouldBeActive and not active then
					active = true
					Lighting.FogColor = Color3.fromRGB(10, 10, 30)
					Lighting.FogEnd = 5000
					Lighting.Brightness = 2
					for _, s in ipairs(stars) do if s and s.Parent then s:Destroy() end end
					stars = {}
					for _, p in ipairs(shootingStarsFolder:GetChildren()) do p:Destroy() end
					for _ = 1, STAR_COUNT do createStar() end
					spaceSound:Play()
				elseif not shouldBeActive and active then
					active = false
					for _, s in ipairs(stars) do if s and s.Parent then s:Destroy() end end
					stars = {}
					for _, p in ipairs(shootingStarsFolder:GetChildren()) do p:Destroy() end
					spaceSound:Stop()
					Lighting.FogColor = Color3.fromRGB(192, 192, 192)
					Lighting.FogEnd = 100000
					Lighting.Brightness = 2
				end
			end
	
			task.spawn(function()
				while BHAlive do
					if active then
						for _ = 1, SHOOTING_STAR_MAX do
							createShootingStar()
							task.wait(shootingStarCooldown)
						end
					else task.wait(1) end
				end
			end)
			task.spawn(function() while BHAlive do updateSky(); task.wait(1) end end)
	
			local rainFolder = Instance.new("Folder", Workspace)
			rainFolder.Name = "FakeRain"
			local isRaining = false
	
			local birds = Instance.new("Sound", SoundService)
			birds.SoundId = "rbxassetid://9111139882"
			birds.Volume = 0.2
			birds.Looped = true
			birds:Play()
	
			local rainSound = Instance.new("Sound", SoundService)
			rainSound.SoundId = "rbxassetid://9118823106"
			rainSound.Volume = 0.3
			rainSound.Looped = true
			rainSound:Play()
	
			local thunder = Instance.new("Sound", SoundService)
			thunder.SoundId = "rbxassetid://9120018695"
			thunder.Volume = 0.4
	
			local function updateBirdSound() birds.Volume = isRaining and 0 or 0.2 end
	
			local function spawnRain()
				isRaining = true
				updateBirdSound()
				for _ = 1, 120 do
					local drop = Instance.new("Part")
					drop.Size = Vector3.new(0.1, 2, 0.1)
					drop.Anchored = true
					drop.CanCollide = false
					drop.Material = Enum.Material.Glass
					drop.Transparency = 0.5
					drop.Color = Color3.fromRGB(160, 160, 255)
					drop.Position = Vector3.new(math.random(-150, 150), 100, math.random(-150, 150))
					drop.Parent = rainFolder
					TweenService:Create(drop, TweenInfo.new(1), { Position = drop.Position - Vector3.new(0, 60, 0) }):Play()
					Debris:AddItem(drop, 1.5)
				end
				task.wait(1.5)
				isRaining = false
				updateBirdSound()
			end
	
			local function lightningStrike()
				local flash = Instance.new("Part")
				flash.Size = Vector3.new(1, 1000, 1)
				flash.Anchored = true
				flash.CanCollide = false
				flash.Transparency = 0.4
				flash.Material = Enum.Material.Neon
				flash.Color = Color3.new(1, 1, 1)
				flash.Position = Vector3.new(math.random(-100, 100), 500, math.random(-100, 100))
				flash.Parent = Workspace
				Lighting.Brightness = Lighting.Brightness + 1.5
				thunder:Play()
				task.wait(0.1)
				Lighting.Brightness = Lighting.Brightness - 1.5
				flash:Destroy()
			end
	
			for _, part in pairs(Workspace:GetDescendants()) do
				if part:IsA("BasePart") and part.Material == Enum.Material.SmoothPlastic then
					part.Reflectance = 0.25
				end
			end
	
			task.spawn(function()
				while BHAlive do
					spawnRain()
					if math.random() < 0.2 then lightningStrike() end
					task.wait(1)
				end
			end)
	
			Lighting.Brightness = 2
			Lighting.GlobalShadows = true
			Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
			Lighting.FogColor = Color3.fromRGB(120, 130, 140)
			Lighting.FogStart = 80
			Lighting.FogEnd = 600
			Lighting.EnvironmentSpecularScale = 1
			Lighting.EnvironmentDiffuseScale = 0.5
	
			local sky = Instance.new("Sky")
			sky.SkyboxBk = "rbxassetid://159454299"
			sky.SkyboxDn = "rbxassetid://159454296"
			sky.SkyboxFt = "rbxassetid://159454293"
			sky.SkyboxLf = "rbxassetid://159454286"
			sky.SkyboxRt = "rbxassetid://159454300"
			sky.SkyboxUp = "rbxassetid://159454304"
			sky.Parent = Lighting
	
			local color = Instance.new("ColorCorrectionEffect", Lighting)
			color.Brightness = 0.03
			color.Contrast = 0.15
			color.Saturation = 0.05
			color.TintColor = Color3.fromRGB(255, 240, 220)
	
			local bloom = Instance.new("BloomEffect", Lighting)
			bloom.Intensity = 0.8
			bloom.Size = 56
			bloom.Threshold = 0.9
	
			local sunRays = Instance.new("SunRaysEffect", Lighting)
			sunRays.Intensity = 0.05
			sunRays.Spread = 0.8
	
			local blur = Instance.new("BlurEffect", Lighting)
			blur.Size = 0
		end

		local TOOLS_LIST = {
			{ "Glider",            "Glider" },
			{ "Cannon",            "Cannon" },
			{ "Golden Basketball", "GoldenBasketball" },
			{ "Water Balloon",     "Water Balloon", "Function" },
			{ "Egg Launcher",      "EggLauncher" },
			{ "Green Crystal",     "UraniumRod" },
			{ "Chainsaw",          "Chainsaw" },
			{ "Ski",               "Skis" },
			{ "Money Gun",         "MoneyGun" },
			{ "Snowboard",         "Snowboard" },
		}

		local TELEPORTS = {
			{ "Hotel",                 CFrame.new(192, 4, 272) },
			{ "Urban Center",          CFrame.new(136, 4, 117) },
			{ "Criminal Area",         CFrame.new(-119, -28, 235) },
			{ "Abandoned House",       CFrame.new(986, 4, 63) },
			{ "Agency Portal",         CFrame.new(672, 4, -296) },
			{ "Hideout",               CFrame.new(505, -75, 143) },
			{ "School",                CFrame.new(-312, 4, 211) },
			{ "Burger Barn",           CFrame.new(161, 8, 52) },
			{ "Starting Point",        CFrame.new(-26, 4, -23) },
			{ "Main Arch",             CFrame.new(-589, 141, -59) },
			{ "Hospital",              CFrame.new(-309, 4, 71) },
			{ "Agency Base",           CFrame.new(179, 4, -464) },
			{ "Hidden Workshop Place", CFrame.new(0, 4, -495) },
			{ "Secret Place",          CFrame.new(-343, 4, -613) },
			{ "Isolated Island",       CFrame.new(-1925, 23, 127) },
			{ "Hotel Square",          CFrame.new(182, 4, 150) },
			{ "Climb Mountain",        CFrame.new(-670, 251, 765) },
			{ "Main Bank",             CFrame.new(2.28, 4.65, 254.58) },
			{ "Clothing Store",        CFrame.new(-46.15, 4.65, 253.20) },
			{ "Veterinary",            CFrame.new(-88.48, 22.05, 262.34) },
			{ "Dental Clinic",         CFrame.new(-53.58, 22.15, 265.61) },
			{ "Coffee",                CFrame.new(-97.12, 4.65, 254.99) },
		}

		local EFFECTS = {
			{ name = "Yellow Hearts",       id = "18635672195", code = "001HeartsYellow" },
			{ name = "Green Hearts",        id = "18635727693", code = "002HeartsGreen" },
			{ name = "Blue Hearts",         id = "18635732186", code = "003HeartsBlue" },
			{ name = "Purple Hearts",       id = "18635723426", code = "004HeartsPurple" },
			{ name = "Pink Hearts",         id = "18635726250", code = "005HeartsPink" },
			{ name = "Red Hearts",          id = "18635729673", code = "006HeartsRed" },
			{ name = "Orange Dots",         id = "18637252424", code = "010DotsOrange" },
			{ name = "Yellow Dots",         id = "18637263004", code = "011DotsYellow" },
			{ name = "Green Dots",          id = "18637265264", code = "013DotsGreen" },
			{ name = "Blue Dots",           id = "18637256859", code = "014DotsBlue" },
			{ name = "Purple Dots",         id = "18637261058", code = "015DotsPurple" },
			{ name = "Pink Dots",           id = "18637259328", code = "016DotsPink" },
			{ name = "Red Dots",            id = "18637267290", code = "017DotsRed" },
			{ name = "White Twinkle",       id = "18637115654", code = "020TwinkleWhite" },
			{ name = "Yellow Twinkle",      id = "18637118923", code = "021TwinkleYellow" },
			{ name = "Green Twinkle",       id = "18637151114", code = "022TwinkleGreen" },
			{ name = "Purple Twinkle",      id = "18637153880", code = "023TwinklePurple" },
			{ name = "Pink Twinkle",        id = "18637157071", code = "024TwinklePink" },
			{ name = "Red Twinkle",         id = "18637155247", code = "025TwinkleRed" },
			{ name = "White Fire",          id = "18637074370", code = "030FireWhite" },
			{ name = "Orange Fire",         id = "18637025451", code = "031FireOrange" },
			{ name = "Green Fire",          id = "18637078598", code = "032FireGreen" },
			{ name = "Blue Fire",           id = "18637076370", code = "033FireBlue" },
			{ name = "Purple Fire",         id = "18637070174", code = "034FirePurple" },
			{ name = "Black Fire",          id = "18637072603", code = "035FireBlack" },
			{ name = "Small Yellow Hearts", id = "18637339451", code = "040SmallHeartsYellow" },
			{ name = "Small Green Hearts",  id = "18637337576", code = "041SmallHeartsGreen" },
			{ name = "Small Blue Hearts",   id = "18637345162", code = "042SmallHeartsBlue" },
			{ name = "Small Purple Hearts", id = "18637335865", code = "043SmallHeartsPurple" },
			{ name = "Small Pink Hearts",   id = "18637343416", code = "044SmallHeartsPink" },
			{ name = "Small Red Hearts",    id = "18637341847", code = "045SmallHeartsRed" },
			{ name = "White Sparks",        id = "18637383085", code = "050SparksWhite" },
			{ name = "Green Sparks",        id = "18637385236", code = "051SparksGreen" },
			{ name = "Blue Sparks",         id = "18637386856", code = "052SparksBlue" },
			{ name = "Purple Sparks",       id = "18637442447", code = "053SparksPurple" },
			{ name = "Pink Sparks",         id = "18637445897", code = "054SparksPink" },
			{ name = "Red Sparks",          id = "18637447550", code = "055SparksRed" },
			{ name = "Green Bubbles",       id = "18637493072", code = "061BubbleGreen" },
			{ name = "Blue Bubbles",        id = "18637499282", code = "062BubbleBlue" },
			{ name = "Purple Bubbles",      id = "18637497343", code = "063BubblePurple" },
			{ name = "Red Bubbles",         id = "18637500927", code = "064BubbleRed" },
			{ name = "White Music",         id = "18637675173", code = "070MusicWhite" },
			{ name = "Green Music",         id = "18637677789", code = "071MusicGreen" },
			{ name = "Blue Music",          id = "18637680960", code = "072MusicBlue" },
			{ name = "Purple Music",        id = "18637679384", code = "073MusicPurple" },
			{ name = "Red Music",           id = "18637672698", code = "074MusicRed" },
			{ name = "White Smoke",         id = "18637791748", code = "080SmokeWhite" },
			{ name = "Yellow Smoke",        id = "18637800482", code = "081SmokeYellow" },
			{ name = "Orange Smoke",        id = "18637793920", code = "082SmokeOrange" },
			{ name = "Green Smoke",         id = "18637789299", code = "083SmokeGreen" },
			{ name = "Blue Smoke",          id = "18637803021", code = "084SmokeBlue" },
			{ name = "Purple Smoke",        id = "18637813360", code = "085SmokePurple" },
			{ name = "Red Smoke",           id = "18637796598", code = "086SmokeRed" },
			{ name = "Black Smoke",         id = "18637798529", code = "087SmokeBlack" },
			{ name = "White Star",          id = "18637942956", code = "090StarWhite" },
			{ name = "Orange Star",         id = "18637946172", code = "091StarOrange" },
			{ name = "Green Star",          id = "18637934500", code = "092StarGreen" },
			{ name = "Blue Star",           id = "18637940338", code = "093StarBlue" },
			{ name = "Purple Star",         id = "18637944796", code = "094StarPurple" },
			{ name = "Pink Star",           id = "18637947820", code = "095StarPink" },
			{ name = "Red Star",            id = "18637949457", code = "096StarRed" },
		}

		local MUSIC = {
			Forro = {
				{ name = "forro mt bom",           id = "106412079335663" },
				{ name = "memories",               id = "111551362636063" },
				{ name = "Passinho do barão",      id = "127786586963377" },
				{ name = "Bloquinho Macumbeira",   id = "138345050819224" },
				{ name = "eu já tava bem",         id = "93590122047380" },
				{ name = "PISEIRO ESTOURADO",      id = "133190351316780" },
				{ name = "forro ja cansou",        id = "74812784884330" },
				{ name = "GRELO E O FE",           id = "72200166265935" },
				{ name = "lembro ate hoje",        id = "71531533552899" },
				{ name = "escolha certa",          id = "107088620814881" },
				{ name = "forro da rezenha",       id = "120973520531216" },
				{ name = "forro dudu",             id = "74404168179733" },
				{ name = "forro sao joao",         id = "106364874935196" },
				{ name = "forro engraçado paia",   id = "76524290482399" },
				{ name = "100% forro vaquejada",   id = "92295159623916" },
				{ name = "PASTOR MIRIM E A LÍNGUA DOS ANJOS", id = "71153532555470" },
				{ name = "PARA NÃO ESQUECER QUEM SOMOS", id = "88937498361674" },
				{ name = "Uno zero",               id = "112959083808887" },
				{ name = "Iate do neymar",         id = "135738534706063" },
				{ name = "Batidao na aldeia",      id = "79953696595578" },
			},
			Random = {
				{ name = "desca dai seu corno",    id = "119738878921996" },
				{ name = "GTA ESTOURADO",          id = "109337680029292" },
				{ name = "ANXIETY (Amapiano Re-fix)", id = "101483901475189" },
				{ name = "My body, my rules",      id = "127587901595282" },
				{ name = "Megalovania but its only the melodies", id = "104500091160463" },
				{ name = "androphono strikes back", id = "78312089943968" },
				{ name = "Bamm Bamm",              id = "128730685516895" },
				{ name = "longe de mais",          id = "124478512057763" },
				{ name = "Garoto de Copacabana",   id = "135648634110254" },
				{ name = "CELL!",                  id = "117634275895085" },
				{ name = "Boa vibe em Ubatuba",    id = "139059061493558" },
				{ name = "SLIP AWAY",              id = "126152928520174" },
				{ name = "Alone in Motion",        id = "122379348696948" },
				{ name = "Fade Away",              id = "81002139735874" },
				{ name = "Wounds & Wishes",        id = "109347979566607" },
				{ name = "Ascensão do Monarca",    id = "101864243033211" },
				{ name = "carro do ovo",           id = "3148329638" },
				{ name = "english bus",            id = "123268013026823" },
				{ name = "MIKU MIKU HATSUNE",      id = "112783541496955" },
				{ name = "Escalando a Seleção Brasileira para a Copa", id = "116546457407236" },
				{ name = "por supuesto deitei no seu sorriso", id = "8057071414" },
				{ name = "baile do cinga do 12",   id = "6514652603" },
				{ name = "let the word burn",      id = "72945904762370" },
			},
			Funk = {
				{ name = "Meu Hd Chei De Cp",      id = "118351471702293" },
				{ name = "157",                    id = "122488203955460" },
				{ name = "157 cafajeste",          id = "100162235063839" },
				{ name = "Terranova",              id = "82746224492420" },
				{ name = "Virtual Love",           id = "95504533309589" },
				{ name = "Insonia - Hungria",      id = "113039342592508" },
				{ name = "Spit In My Face",        id = "106869028772242" },
				{ name = "Fall Into The Sky",      id = "139748606209287" },
				{ name = "Nuts - Lil Peep",        id = "140637230317256" },
				{ name = "WingRiddenAngel - XXXtentacion", id = "78309234849039" },
				{ name = "I Don't wanna do this anymore", id = "119554282991865" },
				{ name = "MOONLIGHT - xxxtentacion", id = "99806916812608" },
				{ name = "Mega dos beats",         id = "112164486056611" },
				{ name = "eu tô apaixonado",       id = "89460438416730" },
				{ name = "quem não bafora nao transa", id = "125154299082694" },
				{ name = "sla",                    id = "134763052215450" },
				{ name = "tls",                    id = "126036553384258" },
				{ name = "hoje eu acordei",        id = "127870629973068" },
				{ name = "aquela sister",          id = "97708834121472" },
				{ name = "set mc mn funk",         id = "78631447496051" },
				{ name = "tô com o piru desgovernado", id = "115837046053738" },
				{ name = "eu tô doida pra te dar", id = "11505819302675" },
				{ name = "eu não sou gay",         id = "82816587043443" },
				{ name = "i like trains",          id = "94410505324605" },
				{ name = "quem gosta de bucetão",  id = "84434631780133" },
				{ name = "vai mamar o bonde",      id = "137888824649807" },
				{ name = "sla",                    id = "92524227941055" },
				{ name = "vem me fudendo",         id = "136574160308808" },
				{ name = "matar os policia e nossa meta", id = "72559750723073" },
				{ name = "AURA!",                  id = "112984167725214" },
				{ name = "Carnavel - mc mamãe",    id = "96934467275534" },
				{ name = "o sossego acabou",       id = "125354466627612" },
				{ name = "Uniao Flasco",           id = "81628621752701" },
				{ name = "ANALONG FUNK",           id = "112214814544629" },
				{ name = "LALALALA",               id = "107314654399868" },
				{ name = "BALINHA",                id = "112406825739796" },
				{ name = "Amor Hospitalar",        id = "96259351729049" },
				{ name = "Assobio Turbulento",     id = "88975584625558" },
				{ name = "Tentar",                 id = "131267110896054" },
				{ name = "FUNK NARUTO",            id = "89473100926016" },
				{ name = "eu gosto de tu fy",      id = "73937969824874" },
				{ name = "MACET 2 FUNK",           id = "97063553131882" },
				{ name = "Não Trate a Natalia mal", id = "76860168288557" },
				{ name = "ou ou ou",               id = "126196231406971" },
				{ name = "meca",                   id = "108226178439659" },
				{ name = "antares",                id = "122938948937941" },
				{ name = "Piranha Piranha",        id = "123238370098753" },
				{ name = "Batida do Tal Do Tbt",   id = "91007045451630" },
				{ name = "comeno uma prkinha",     id = "94214367115154" },
				{ name = "soca na danada",         id = "100337717591420" },
				{ name = "desce talarica",         id = "110363768678499" },
				{ name = "RITMADA DE VILAO",       id = "121405804171398" },
				{ name = "Paredao morcegao",       id = "138120757806690" },
				{ name = "Jogo",                   id = "73198805524530" },
				{ name = "BEM VINDO AO HELIPA",    id = "94672348312515" },
				{ name = "de sainha bem curtinha", id = "140655042547224" },
				{ name = "Ajoelha",                id = "127052251825619" },
				{ name = "Eu não nasci pra trabalhar", id = "95197852052116" },
				{ name = "BITCH!",                 id = "103288558732219" },
				{ name = "arabe funk",             id = "93451391025129" },
				{ name = "PUXANDO CBL",            id = "78631447496051" },
				{ name = "REBOLA",                 id = "121046655523341" },
				{ name = "JOGA NO PAI",            id = "128011871344522" },
				{ name = "RADINHO",                id = "139693447546059" },
				{ name = "ESTOURADAO",             id = "86839065790068" },
				{ name = "TIPO NINO",              id = "140336018782383" },
				{ name = "NINO PT2",               id = "97708834121472" },
				{ name = "EXCITADINHA?",           id = "110176270788146" },
				{ name = "BERIMBAU",               id = "77712236704085" },
				{ name = "NAT FUNK",               id = "107416893652681" },
				{ name = "MTG EXPLODE",            id = "81384105684889" },
				{ name = "envolvidão",             id = "127775034804421" },
				{ name = "RAIL GRIND ESTOURADOOO", id = "135958179501280" },
				{ name = "CLYXAL X NYT",           id = "100258273816054" },
				{ name = "SENTA E RBL",            id = "107513285979080" },
				{ name = "chairy",                 id = "130071638363509" },
				{ name = "Seu Pedreiro",           id = "116272171755349" },
				{ name = "fuga na viatura",        id = "131891110268352" },
				{ name = "funkphonk fumando verde", id = "112143944982807" },
				{ name = "que que sharke",         id = "129546408528391" },
				{ name = "pre treino",             id = "136869502216760" },
				{ name = "CVRL",                   id = "124244582950595" },
				{ name = "batida Brega Violino",   id = "99399643204701" },
				{ name = "Dança do Canguru",       id = "86876136192157" },
				{ name = "MONTAGEM ARABIANA",      id = "78076624091098" },
				{ name = "Manda o papo",           id = "132642647937688" },
				{ name = "Viver bem",              id = "82805460494325" },
				{ name = "Faixa estronda",         id = "121187736532042" },
				{ name = "Ritmo Pixelado",         id = "93928823862203" },
				{ name = "Viagem Sonora",          id = "79349174602261" },
				{ name = "Melodia Virtual",        id = "139147474886402" },
				{ name = "Melodia Serena",         id = "97011217688307" },
				{ name = "SENTA",                  id = "124085422276732" },
				{ name = "crazy-lol",              id = "106958630419629" },
				{ name = "V7",                     id = "80348640826643" },
				{ name = "UIUAH",                  id = "82894376737849" },
				{ name = "meta ritmo",             id = "110091098283354" },
				{ name = "CAPPUCCINO ASSASSINO (SPEDUP)", id = "132733033157915" },
				{ name = "haha",                   id = "122114766584918" },
				{ name = "Olha a Foto, Faz a Pose", id = "6696589252" },
			},
			Phonk = {
				{ name = "wyles",                  id = "85385155970460" },
				{ name = "Vai Que E No Vapor!",    id = "94845998956451" },
				{ name = "phonk kawai",            id = "91502410121438" },
				{ name = "querendo da a bucet@",   id = "72720721570850" },
				{ name = "vem no pocpoc",          id = "102333419023382" },
				{ name = "tatiu wim",              id = "122871512353520" },
				{ name = "novinha sapeca",         id = "111668097052966" },
				{ name = "novinha representa",     id = "93786060174790" },
				{ name = "phonk1",                 id = "77501611905348" },
				{ name = "phonk2",                 id = "126887144190812" },
				{ name = "phonk sarra",            id = "132436320685732" },
				{ name = "phonk3",                 id = "90323407842935" },
				{ name = "novinha dançapanpa",     id = "132245626038510" },
				{ name = "phonk sexoagreçivo",     id = "111995323199676" },
				{ name = "phonk4",                 id = "115016589376700" },
				{ name = "phonk5",                 id = "118740708757685" },
				{ name = "phonk6",                 id = "139435437308948" },
				{ name = "phonk chapaquente",      id = "109189438638906" },
				{ name = "phonk rajada",           id = "105126065014034" },
				{ name = "rede globo",             id = "138487820505005" },
				{ name = "phonk indiano",          id = "87968531262747" },
				{ name = "vapo do vapo",           id = "106317184644394" },
				{ name = "tutatatutata",           id = "112068892721408" },
				{ name = "phonk slower",           id = "122852029094656" },
				{ name = "phonk9",                 id = "91760524161503" },
				{ name = "phonk10",                id = "73140398421340" },
				{ name = "phonk11",                id = "137962454483542" },
				{ name = "phonk12",                id = "84733736048142" },
				{ name = "phonk13",                id = "106322173003761" },
				{ name = "phonk14",                id = "94604796823780" },
				{ name = "phonk15",                id = "118063577904953" },
				{ name = "phonk16",                id = "115567432786512" },
				{ name = "phonk toq",              id = "71304501822029" },
				{ name = "phonk hey",              id = "132218979961283" },
				{ name = "phonk17",                id = "102708912256857" },
				{ name = "phonk18",                id = "140642559093189" },
				{ name = "phonk neve",             id = "13530439660" },
				{ name = "phonk19",                id = "87863924786534" },
				{ name = "phonk20",                id = "133135085604736" },
				{ name = "phonk lento",            id = "97258811783169" },
				{ name = "phonk21",                id = "92308400487695" },
				{ name = "tipo wym",               id = "88064647826500" },
				{ name = "estouradassa1",          id = "92175624643620" },
				{ name = "estouradassa2",          id = "108099943758978" },
				{ name = "trem",                   id = "114608169341947" },
				{ name = "eoropa",                 id = "111346133543699" },
				{ name = "atimosphekika",          id = "77857496821844" },
				{ name = "phonk ALL THE TIME",     id = "123809083385992" },
				{ name = "Automotivo Blondie",     id = "74564219749776" },
				{ name = "MTG TU VAI SENTAR",      id = "115317874112657" },
				{ name = "Catuquanvan",            id = "88038595663211" },
				{ name = "F-D-1 (slowed)",         id = "124958445624871" },
				{ name = "Sucessagem",             id = "88551699463723" },
				{ name = "ILOVE phonksla",         id = "82148953715595" },
				{ name = "SPEED SLIDE",            id = "118959437310311" },
				{ name = "TOMA FUNK PHONK",        id = "126291069838831" },
				{ name = "PASSO BEM SOLTO X NEW JAZZ", id = "122706595087279" },
				{ name = "MONTAGEM BIONICA DIAMANTE", id = "122338822665007" },
				{ name = "BALA SELVAGEM!",         id = "96180057167470" },
				{ name = "COMO TU",                id = "86928685812280" },
				{ name = "MONTAGEM SOLAR TROPICANO (SPEED UP)", id = "116461681407294" },
				{ name = "MONTAGEM SOLAR TROPICANO (SLOWED)", id = "109308273341422" },
				{ name = "YO DE TI",               id = "125181345407169" },
				{ name = "Beauty (Phonk) Super sped up", id = "71123357599630" },
				{ name = "BRAZIL DO FUNK",         id = "133498554139200" },
				{ name = "FUNK DO RAVE 1.0",       id = "137135395010424" },
				{ name = "Portao Funk",            id = "70900514961735" },
				{ name = "FUTABA",                 id = "91834632690710" },
				{ name = "Melódica Explosão De Melodia", id = "98371771055411" },
				{ name = "HIPNOTIZA",              id = "117668905142866" },
				{ name = "CRISTAL NOTURNO",        id = "103695219371872" },
				{ name = "SKY HIGH",               id = "123517126955383" },
				{ name = "GOTH FUNK",              id = "97662362226511" },
				{ name = "SUBURBANA",              id = "139825057894568" },
				{ name = "STORYMODECOOL",          id = "87115976125426" },
				{ name = "KOBALT",                 id = "79381341943021" },
				{ name = "andante bacterial",      id = "105882833374061" },
				{ name = "ANGEL Speed Up",         id = "139593870988593" },
				{ name = "MALDITA",                id = "133814632960968" },
				{ name = "HIPNOTIZA v2",           id = "132015050363205" },
				{ name = "MIDZUKI speed up",       id = "129151948619922" },
				{ name = "CRISTAL",                id = "103445348511856" },
				{ name = "MONTAGEM DANCE RAT",     id = "112903678064836" },
				{ name = "505",                    id = "123731848829725" },
				{ name = "melodia de verão",       id = "118507373399694" },
			},
		}

		State.SelectedEffect = EFFECTS[1]

		local function giveTool(title, toolName, remoteType)
			if remoteType == "Function" then
				invokeRE("1Too1l", "PickingTools", toolName)
			else
				fireRE("1Playe1rTrigge1rEven1t", "AcceptedToolToServer", toolName, LP)
			end
			notify("Equipped: " .. title)
		end

		-- ---------- anti tools loop ----------
		local function startAntiToolsLoop(onlySingle)
			task.spawn(function()
				while BHAlive and ((onlySingle and State.AntiToolsSingle) or (not onlySingle and State.AntiToolsAll)) do
					local targets = onlySingle and {resolveTarget(State.Target)} or Players:GetPlayers()
					for _, t in ipairs(targets) do
						if t and t ~= LP and t.Character then
							local tool = t.Character:FindFirstChildOfClass("Tool")
							if tool then
								pcall(function()
									ReplicatedStorage.RE:FindFirstChild("1Playe1rTrigge1rEven1t"):FireServer("AcceptedToolToServer", tool.Name, t)
									ReplicatedStorage.RE:FindFirstChild("1Clea1rTool1s"):FireServer("ClearAllTools")
								end)
							end
						end
					end
					task.wait(0.01)
				end
			end)
		end

		-- ---------- vehicle helpers ----------
		local function vehiclesFolder() return Workspace:FindFirstChild("Vehicles") end
		-- sits in an empty car, then moves the whole car to `dest` (void if nil); returns true on success
		local function moveCar(car, dest, hrp, hum, originalPos)
			local seat = car:FindFirstChildWhichIsA("VehicleSeat", true)
			if not seat or seat.Occupant then return false end
			hrp.CFrame = seat.CFrame + Vector3.new(0, 5, 0)
			task.wait(0.1)
			seat:Sit(hum)
			task.wait(0.5)
			if hum.SeatPart ~= seat then return false end
			local body = car:FindFirstChild("Body", true) or car:FindFirstChild("Chassis", true)
			if body and body:IsA("BasePart") then car.PrimaryPart = car.PrimaryPart or body end
			if car.PrimaryPart then car:SetPrimaryPartCFrame(dest) end
			task.wait(0.1)
			hum.Sit = false
			task.wait(0.1)
			hrp.CFrame = CFrame.new(originalPos)
			return true
		end
		local function applyToAllCars(valueType, value)
			local n = 0
			local folder = vehiclesFolder()
			if folder then
				for _, v in pairs(folder:GetChildren()) do
					local seat = v:FindFirstChild("Seats") and v.Seats:FindFirstChild("VehicleSeat")
					if seat then
						local target = seat:FindFirstChild(valueType)
						if target and target.Value ~= nil then
							target.Value = value
							n = n + 1
						else
							pcall(function() seat[valueType] = value n = n + 1 end)
						end
					end
				end
			end
			notify(n .. " cars modified.")
		end

		-- ============================ INFO ============================
		UI.Info(pInfo, "These features only work inside Brookhaven RP. Remotes that don't exist in other games just fail silently.")
		UI.Button(pInfo, "Show Script Usage Time", function()
			local elapsed = math.floor(tick() - startTick)
			notify(string.format("Script Usage Time: %02d:%02d:%02d", math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), elapsed % 60))
		end)
		UI.Button(pInfo, "Show Server Time", function()
			local secs = math.floor(Workspace.DistributedGameTime)
			notify(string.format("Time on Server: %02d:%02d:%02d", math.floor(secs / 3600), math.floor((secs % 3600) / 60), secs % 60))
		end)
		UI.Button(pInfo, "Rejoin Server", function()
			pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
			notify("Rejoining...")
		end)

		-- ============================ SHADERS ============================
		UI.Info(pShade, "Type 1 (Client-Sided). Changes lighting, sky, rain, stars and ambience on your screen only. Unloading SILO removes what it added.")
		UI.Button(pShade, "Enable Shaders (Irreversible)", function()
			if State.ShadersOn then notify("Shaders already enabled.") return end
			State.ShadersOn = true
			notify("Enabling shaders...")
			local good, e = pcall(enableShaders)
			if good then notify("Shaders enabled!") else State.ShadersOn = false notify("Shaders failed: " .. tostring(e)) end
		end)

		-- ============================ EFFECTS / FIRES / SMOKES ============================
		UI.Header(pFx, "Gamepass - Avatar Effects")
		do
			local items = {}
			for _, e in ipairs(EFFECTS) do
				items[#items + 1] = {e.name, function()
					State.SelectedEffect = e
					notify("Selected effect: " .. e.name)
				end}
			end
			Grid(pFx, 4, items, true)
		end
		UI.Button(pFx, "Equip Selected Effect", function()
			if not State.SelectedEffect then notify("Select an effect first.") return end
			pcall(function() ReplicatedStorage.Remotes.ApplyEmmiter:InvokeServer(State.SelectedEffect.id, State.SelectedEffect.code) end)
			notify("Equipped: " .. State.SelectedEffect.name)
		end)

		UI.Header(pFx, "Fires")
		Grid(pFx, 4, {
			{"Red",    function() State.SelectedFire = "Red"    notify("Fire: Red") end},
			{"Purple", function() State.SelectedFire = "Purple" notify("Fire: Purple") end},
			{"Blue",   function() State.SelectedFire = "Blue"   notify("Fire: Blue") end},
			{"Green",  function() State.SelectedFire = "Green"  notify("Fire: Green") end},
		}, true)
		UI.Toggle(pFx, "Active Fire", false, function(value)
			State.FireEnabled = value
			local FIRE_TYPES = {
				Red    = {id = "18637500927", emitter = "064BubbleRed"},
				Purple = {id = "18637497343", emitter = "063BubblePurple"},
				Blue   = {id = "18637499282", emitter = "062BubbleBlue"},
				Green  = {id = "18637493072", emitter = "061BubbleGreen"},
			}
			if value then
				local data = FIRE_TYPES[State.SelectedFire]
				if data then
					pcall(function() ReplicatedStorage.Remotes.ApplyEmmiter:InvokeServer(data.id, data.emitter) end)
					task.wait(0.5)
					if State.FireLoop then pcall(task.cancel, State.FireLoop) end
					State.FireLoop = task.spawn(function()
						while BHAlive and State.FireEnabled do
							pcall(function()
								ReplicatedStorage.Remotes.SaveOutfit:InvokeServer(25, "Outfit 25")
								ReplicatedStorage.Remotes.LoadOutfit:InvokeServer(25)
							end)
							task.wait(0.1)
						end
					end)
				end
			else
				if State.FireLoop then pcall(task.cancel, State.FireLoop) State.FireLoop = nil end
			end
		end)

		UI.Header(pFx, "Fires and Smokes")
		Grid(pFx, 3, {
			{"White",  function() State.SelectedFireColor = "White"  notify("Fire color: White") end},
			{"Orange", function() State.SelectedFireColor = "Orange" notify("Fire color: Orange") end},
			{"Green",  function() State.SelectedFireColor = "Green"  notify("Fire color: Green") end},
			{"Blue",   function() State.SelectedFireColor = "Blue"   notify("Fire color: Blue") end},
			{"Purple", function() State.SelectedFireColor = "Purple" notify("Fire color: Purple") end},
			{"Black",  function() State.SelectedFireColor = "Black"  notify("Fire color: Black") end},
		}, true)
		UI.Button(pFx, "Equip Fire Color", function()
			local FIRE_COLORS = {
				White  = {id = "18637074370", code = "030FireWhite"},
				Orange = {id = "18637025451", code = "031FireOrange"},
				Green  = {id = "18637078598", code = "032FireGreen"},
				Blue   = {id = "18637076370", code = "033FireBlue"},
				Purple = {id = "18637070174", code = "034FirePurple"},
				Black  = {id = "18637072603", code = "035FireBlack"},
			}
			local c = FIRE_COLORS[State.SelectedFireColor or "White"]
			if c then
				pcall(function() ReplicatedStorage.Remotes.ApplyEmmiter:InvokeServer(c.id, c.code) end)
				notify("Equipped: " .. State.SelectedFireColor .. " Fire")
			end
		end)
		Grid(pFx, 4, {
			{"White",  function() State.SelectedSmokeColor = "White"  notify("Smoke color: White") end},
			{"Yellow", function() State.SelectedSmokeColor = "Yellow" notify("Smoke color: Yellow") end},
			{"Orange", function() State.SelectedSmokeColor = "Orange" notify("Smoke color: Orange") end},
			{"Green",  function() State.SelectedSmokeColor = "Green"  notify("Smoke color: Green") end},
			{"Blue",   function() State.SelectedSmokeColor = "Blue"   notify("Smoke color: Blue") end},
			{"Purple", function() State.SelectedSmokeColor = "Purple" notify("Smoke color: Purple") end},
			{"Red",    function() State.SelectedSmokeColor = "Red"    notify("Smoke color: Red") end},
			{"Black",  function() State.SelectedSmokeColor = "Black"  notify("Smoke color: Black") end},
		}, true)
		UI.Button(pFx, "Equip Smoke Color", function()
			local SMOKE_COLORS = {
				White  = {id = "18637791748", code = "080SmokeWhite"},
				Yellow = {id = "18637800482", code = "081SmokeYellow"},
				Orange = {id = "18637793920", code = "082SmokeOrange"},
				Green  = {id = "18637789299", code = "083SmokeGreen"},
				Blue   = {id = "18637803021", code = "084SmokeBlue"},
				Purple = {id = "18637813360", code = "085SmokePurple"},
				Red    = {id = "18637796598", code = "086SmokeRed"},
				Black  = {id = "18637798529", code = "087SmokeBlack"},
			}
			local c = SMOKE_COLORS[State.SelectedSmokeColor or "White"]
			if c then
				pcall(function() ReplicatedStorage.Remotes.ApplyEmmiter:InvokeServer(c.id, c.code) end)
				notify("Equipped: " .. State.SelectedSmokeColor .. " Smoke")
			end
		end)

		-- ============================ AVATAR ============================
		UI.Input(pAvatar, "Target player's username", "Select Target", function(text) setTarget(text) end)
		UI.Button(pAvatar, "Copy Avatar From Target", function() pcall(copyAvatar) end)
		UI.Header(pAvatar, "Required Heads")
		Grid(pAvatar, 3, {
			{"Headless Head",     function() State.SelectedSkin = "Headless Head"     notify("Selected: Headless Head") end},
			{"Korblox Blue Eye",  function() State.SelectedSkin = "Korblox Blue Eye"  notify("Selected: Korblox Blue Eye") end},
			{"Blaze Burner Head", function() State.SelectedSkin = "Blaze Burner Head" notify("Selected: Blaze Burner Head") end},
		}, true)
		UI.Button(pAvatar, "Change Skin", function()
			local SKINS = {["Headless Head"] = 134082579, ["Korblox Blue Eye"] = 16580493236, ["Blaze Burner Head"] = 3210773801}
			if not State.SelectedSkin or not SKINS[State.SelectedSkin] then notify("Select a skin first.") return end
			local id = SKINS[State.SelectedSkin]
			pcall(function() ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ChangeCharacterBody"):InvokeServer({0, 0, 0, 0, 0, id}) end)
			notify("Skin changed to " .. State.SelectedSkin)
		end)

		-- ============================ TROLL PLAYERS ============================
		UI.Input(pTroll, "Target player's username", "Select Target", function(text) setTarget(text) end)
		local function restoreCamera()
			local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			if h and Workspace.CurrentCamera then Workspace.CurrentCamera.CameraSubject = h end
		end
		UI.Toggle(pTroll, "Spectate Target", false, function(value)
			if State.SpectateConn then State.SpectateConn:Disconnect() State.SpectateConn = nil end
			if value then
				State.SpectateConn = RunService.Heartbeat:Connect(function()
					local t = resolveTarget(State.Target)
					local h = t and t.Character and t.Character:FindFirstChildOfClass("Humanoid")
					if h and Workspace.CurrentCamera then Workspace.CurrentCamera.CameraSubject = h end
				end)
			else
				restoreCamera()
			end
		end)
		UI.Button(pTroll, "Teleport To Target", function()
			local t = resolveTarget(State.Target)
			if not (t and t.Character) then notify("No valid target.") return end
			local myHRP, tHRP = root(), t.Character:FindFirstChild("HumanoidRootPart")
			if myHRP and tHRP then myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 3) end
		end)
		UI.Toggle(pTroll, "Loop Teleport To Player", false, function(state)
			State.LoopTP = state
			if not state then return end
			task.spawn(function()
				while BHAlive and State.LoopTP and State.Target do
					local t = resolveTarget(State.Target)
					local tHRP = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
					local myHRP = root()
					if tHRP and myHRP then myHRP.CFrame = tHRP.CFrame end
					task.wait(0.02)
				end
			end)
		end)
		UI.Header(pTroll, "Anti Tools")
		UI.Toggle(pTroll, "Anti Tools (Single Target)", false, function(state)
			State.AntiToolsSingle = state
			if state then startAntiToolsLoop(true) end
		end)
		UI.Toggle(pTroll, "Anti Tools (ALL Players)", false, function(state)
			State.AntiToolsAll = state
			if state then startAntiToolsLoop(false) end
		end)
		UI.Header(pTroll, "Sign")
		UI.Input(pTroll, "Text to display on sign", "Save Text", function(value)
			State.PlacaText = value
			notify("Sign text set to: " .. value)
		end)
		UI.Button(pTroll, "Apply Sign Text To Everyone", function()
			local txt = State.PlacaText or ""
			for _, v in ipairs(Players:GetPlayers()) do
				if v.Character and v.Character:FindFirstChild("Sign") then
					pcall(function() v.Character:FindFirstChild("Sign").ToolSound:FireServer("Sign", "SignWords", txt) end)
				end
			end
			notify("Applied sign text to all players.")
		end)

		-- ============================ PROPS ============================
		UI.Toggle(pProps, "Prop RGB", false, function(value)
			if State.PropRGBConn then State.PropRGBConn:Disconnect() State.PropRGBConn = nil end
			if not value then return end
			State.PropRGBConn = RunService.Heartbeat:Connect(function()
				local color = Color3.fromHSV((tick() * 0.5) % 1, 1, 1)
				for _, prop in ipairs(GetMyProps()) do
					if prop.Parent and prop:FindFirstChild("ChangePropColor") then
						pcall(function() prop.ChangePropColor:InvokeServer(color) end)
					end
				end
				pcall(function()
					local r = findPath(LP, {"PlayerGui", "NoResetGUIHandler", "PropColorPicker", "SetColor"})
					if r then r:FireServer(color) end
				end)
			end)
		end)
		UI.Toggle(pProps, "Orbit Prop", false, function(value)
			if State.OrbitConn then State.OrbitConn:Disconnect() State.OrbitConn = nil end
			if not value then return end
			local speed, radius, heightOffset, angle = 2, 6, -3, 0
			State.OrbitConn = RunService.Heartbeat:Connect(function(delta)
				local rt = root()
				if not rt then return end
				local props = GetMyProps()
				if #props == 0 then return end
				angle = angle + delta * speed
				local spacing = (math.pi * 2) / #props
				for i, prop in ipairs(props) do
					if prop.Parent then
						local a = angle + i * spacing
						local pos = rt.Position + Vector3.new(math.cos(a) * radius, heightOffset, math.sin(a) * radius)
						local remote = prop:FindFirstChild("SetCurrentCFrame")
						if remote then pcall(function() remote:InvokeServer(CFrame.lookAt(pos, rt.Position)) end) end
					end
				end
			end)
		end)

		-- ============================ NAME & BIO ============================
		local RGB_LIST = {
			Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255),
			Color3.fromRGB(255, 255, 0), Color3.fromRGB(255, 0, 255), Color3.fromRGB(0, 255, 255),
			Color3.fromRGB(255, 165, 0), Color3.fromRGB(128, 0, 128), Color3.fromRGB(255, 20, 147),
		}
		UI.Slider(pName, "RGB Speed (1-5)", 1, 5, State.RGBSpeed, function(value)
			State.RGBSpeed = tonumber(value) or 1
		end, "", 1)
		UI.Toggle(pName, "Name + Bio RGB", false, function(state)
			State.NameBioRGB = state
			if not state then return end
			task.spawn(function()
				while BHAlive and State.NameBioRGB do
					local c = getRainbowColor(State.RGBSpeed)
					fireRE("1RPNam1eColo1r", "PickingRPNameColor", c)
					fireRE("1RPNam1eColo1r", "PickingRPBioColor", c)
					task.wait(0.03)
				end
			end)
		end)
		UI.Toggle(pName, "Name RGB", false, function(value)
			State.NameRGB = value
			if not value then return end
			task.spawn(function()
				while BHAlive and State.NameRGB do
					fireRE("1RPNam1eColo1r", "PickingRPNameColor", RGB_LIST[math.random(#RGB_LIST)])
					task.wait(0.1)
				end
			end)
		end)
		UI.Toggle(pName, "Bio RGB", false, function(value)
			State.BioRGB = value
			if not value then return end
			task.spawn(function()
				while BHAlive and State.BioRGB do
					fireRE("1RPNam1eColo1r", "PickingRPBioColor", RGB_LIST[math.random(#RGB_LIST)])
					task.wait(0.1)
				end
			end)
		end)
		UI.Toggle(pName, "Bicycle RGB", false, function(value)
			State.BicycleRGB = value
			if not value then return end
			task.spawn(function()
				while BHAlive and State.BicycleRGB do
					fireRE("1Player1sCa1r", "NoMotorColor", getRainbowColor(State.RGBSpeed))
					task.wait(0.1)
				end
			end)
		end)
		UI.Toggle(pName, "Radio RGB", false, function(state)
			State.RadioRGB = state
			if not state then return end
			task.spawn(function()
				while BHAlive and State.RadioRGB and LP.Character do
					local c = getRainbowColor(State.RGBSpeed)
					pcall(function()
						local r = findPath(LP, {"PlayerGui", "ToolGui", "ToolSettings", "Settings", "PropsColor", "SetColor"})
						if r then r:FireServer(c) end
					end)
					task.wait(0.03)
				end
			end)
		end)

		-- ============================ MUSIC ============================
		UI.Input(pMusic, "Music ID and press Enter", "Play Music ID", function(value)
			if value and value ~= "" then playMusic(value) end
		end)
		UI.Button(pMusic, "Stop All Music", function()
			playMusic("")
			notify("All music stopped.")
		end)
		local function addMusicGrid(title, list)
			local items = {}
			for _, entry in ipairs(list) do
				if entry.name ~= "" and entry.id ~= "" and entry.id ~= "4354908569" then
					items[#items + 1] = {entry.name, function() playMusic(entry.id) end}
				end
			end
			UI.Header(pMusic, title)
			Grid(pMusic, 3, items, false)
		end
		addMusicGrid("Forro", MUSIC.Forro)
		addMusicGrid("Random Music & Memes", MUSIC.Random)
		addMusicGrid("Funk", MUSIC.Funk)
		addMusicGrid("Phonk", MUSIC.Phonk)

		-- ============================ HOUSE ============================
		UI.Toggle(pHouse, "House RGB", false, function(value)
			if State.HouseRGB then State.HouseRGB:Disconnect() State.HouseRGB = nil end
			if not value then return end
			State.HouseRGB = RunService.RenderStepped:Connect(function()
				fireRE("1Player1sHous1e", "ColorPickHouse", Color3.fromHSV(math.random(), 1, 1))
			end)
		end)
		UI.Toggle(pHouse, "House Text RGB", false, function(value)
			if State.HouseTextRGB then State.HouseTextRGB:Disconnect() State.HouseTextRGB = nil end
			if not value then return end
			State.HouseTextRGB = RunService.RenderStepped:Connect(function()
				fireRE("1RPHous1eEven1tColo1r", "PickingBusinessNameColor", Color3.fromHSV(math.random(), 1, 1))
			end)
		end)
		UI.Toggle(pHouse, "Apply Glitched House Text", false, function(value)
			if State.Hack3dHouseText then State.Hack3dHouseText:Disconnect() State.Hack3dHouseText = nil end
			if not value then return end
			local lastUpdate, flag = 0, false
			local texts = {"Hello!", "Home Sweet Home", "Welcome", "Boom!!!", "Hi", "Come in!"}
			State.Hack3dHouseText = RunService.RenderStepped:Connect(function()
				if tick() - lastUpdate < 0.35 then return end
				lastUpdate = tick()
				flag = not flag
				fireRE("1RPHous1eEven1t", "BusinessName", texts[math.random(1, #texts)])
				fireRE("1RPHous1eEven1tColo1r", "PickingBusinessNameColor", flag and Color3.new(0, 0, 0) or Color3.new(0, 1, 0))
			end)
		end)
		UI.Button(pHouse, "Remove Ban From All Houses", function()
			local good, fail = 0, 0
			for i = 1, 37 do
				local b = Workspace:FindFirstChild("BannedBlock" .. i, true)
				if b then
					if pcall(function() b:Destroy() end) then good = good + 1 else fail = fail + 1 end
				end
			end
			for _, h in pairs(Workspace:GetDescendants()) do
				if h.Name:match("BannedBlock") then
					if pcall(function() h:Destroy() end) then good = good + 1 else fail = fail + 1 end
				end
			end
			if good > 0 then notify("Removed bans from " .. good .. " houses!") end
			if fail > 0 then notify("Failed to remove bans from " .. fail .. " houses.") end
			if good == 0 and fail == 0 then notify("No bans found to remove.") end
		end)
		UI.Toggle(pHouse, "Disable Prop Spawn (others)", false, function(value)
			pcall(function()
				local r = waitPath(Workspace, {"001_Lots", LP.Name .. "House", "HousePickedByPlayer", "HouseModel", "Permissions:SetPropPlacementBlockedForOthers"}, 5)
				if r then r:InvokeServer(value) else notify("House permissions not found (do you own a house?)") end
			end)
		end)
		UI.Button(pHouse, "Delete All Props (house)", function()
			pcall(function()
				local r = waitPath(Workspace, {"001_Lots", LP.Name .. "House", "HousePickedByPlayer", "HouseModel", "Permissions:ClearProps"}, 5)
				if r then r:InvokeServer() notify("Props cleared.") else notify("House permissions not found (do you own a house?)") end
			end)
		end)
		UI.Toggle(pHouse, "Loop Garage Door", false, function(value)
			State.GarageLoop = value
			if not value then return end
			task.spawn(function()
				while BHAlive and State.GarageLoop do
					fireRE("1Player1sHous1e", "GarageDoor")
					task.wait(7)
				end
			end)
		end)

		-- ============================ VEHICLES ============================
		UI.Input(pCars, "Car Speed (e.g. 300)", "Set Speed", function(text)
			local n = tonumber(text)
			if n then State.CarSpeed = n notify("Speed set to " .. n) else notify("Invalid number.") end
		end)
		UI.Input(pCars, "Turbo Power (e.g. 15)", "Set Turbo", function(text)
			local n = tonumber(text)
			if n then State.CarTurbo = n notify("Turbo set to " .. n) else notify("Invalid number.") end
		end)
		UI.Button(pCars, "Apply Speed", function() applyToAllCars("MaxSpeed", State.CarSpeed) end)
		UI.Button(pCars, "Apply Turbo", function() applyToAllCars("Turbo", State.CarTurbo) end)

		local killToggle
		killToggle = UI.Toggle(pCars, "Kill All Server Cars", false, function(state)
			State.KillAllCars = state
			if not state then return end
			local char = LP.Character
			local charHRP = char and char:FindFirstChild("HumanoidRootPart")
			local humanoid = char and char:FindFirstChildOfClass("Humanoid")
			local folder = vehiclesFolder()
			if not (charHRP and humanoid) then notify("Character not found!") killToggle.Set(false, true) State.KillAllCars = false return end
			if not folder then notify("Vehicles folder not found!") killToggle.Set(false, true) State.KillAllCars = false return end
			local originalPos = charHRP.Position
			humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
			humanoid.PlatformStand = false
			for _, car in ipairs(folder:GetChildren()) do
				if not (BHAlive and State.KillAllCars) then break end
				if car.Name:match("Car$") or car:IsA("Model") then
					if moveCar(car, CFrame.new(0, -1000, 0), charHRP, humanoid, originalPos) then task.wait(0.5) end
				end
			end
			humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
			State.KillAllCars = false
			killToggle.Set(false, true)
			notify("Car cleanup finished!")
		end)

		UI.Input(pCars, "Vehicle name (e.g. PlayerNameCar)", "Select Vehicle", function(text)
			State.SelectedVehicle = text
			notify("Selected vehicle: " .. text)
		end)
		local camToggle
		camToggle = UI.Toggle(pCars, "View Selected Vehicle Camera", false, function(state)
			local cam = Workspace.CurrentCamera
			if state then
				local v = State.SelectedVehicle
				local function fail(msg) notify(msg) camToggle.Set(false, true) end
				if not v or v == "" then return fail("No vehicle selected!") end
				local folder = vehiclesFolder()
				if not folder then return fail("Vehicles folder not found!") end
				local vehicle = folder:FindFirstChild(v)
				if not vehicle then return fail("Vehicle not found!") end
				local seat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
				if not seat then return fail("Vehicle seat not found!") end
				State.CamOrigSubject, State.CamOrigType = cam.CameraSubject, cam.CameraType
				cam.CameraSubject = seat
				cam.CameraType = Enum.CameraType.Follow
				notify("Camera following " .. v)
			elseif State.CamOrigSubject then
				cam.CameraSubject = State.CamOrigSubject
				cam.CameraType = State.CamOrigType or Enum.CameraType.Custom
				State.CamOrigSubject = nil
				notify("Camera restored.")
			end
		end)
		UI.Button(pCars, "Destroy Selected Vehicle", function()
			local v = State.SelectedVehicle
			if not v then notify("No vehicle selected!") return end
			local folder = vehiclesFolder()
			if not folder then notify("No Vehicles folder.") return end
			local vehicle = folder:FindFirstChild(v)
			if not vehicle then notify("Vehicle not found.") return end
			local seat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
			if not seat then notify("No seat in vehicle.") return end
			if seat.Occupant then notify("Driver seat is occupied!") return end
			local hrp, hum = root(), hum()
			if not (hrp and hum) then return end
			if moveCar(vehicle, CFrame.new(0, -1000, 0), hrp, hum, hrp.Position) then notify("Vehicle " .. v .. " sent to the void.") else notify("Failed to sit in vehicle.") end
		end)
		UI.Button(pCars, "Bring Selected Vehicle", function()
			local v = State.SelectedVehicle
			if not v then notify("No vehicle selected!") return end
			local folder = vehiclesFolder()
			if not folder then notify("No Vehicles folder.") return end
			local vehicle = folder:FindFirstChild(v)
			if not vehicle then notify("Vehicle not found.") return end
			local seat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
			if not seat then notify("No seat in vehicle.") return end
			if seat.Occupant then notify("Driver seat is occupied!") return end
			local hrp, hm = root(), hum()
			if not (hrp and hm) then return end
			local originalPos = hrp.Position
			if moveCar(vehicle, CFrame.new(originalPos + Vector3.new(5, 0, 5)), hrp, hm, originalPos) then notify("Vehicle " .. v .. " brought to you.") else notify("Failed to sit in vehicle.") end
		end)
		UI.Button(pCars, "Bring All Vehicles", function()
			local hrp, hm = root(), hum()
			if not (hrp and hm) then return end
			local originalPos = hrp.Position
			local folder = vehiclesFolder()
			if not folder then notify("No Vehicles folder.") return end
			for _, car in ipairs(folder:GetChildren()) do
				if car.Name:match("Car$") then
					if moveCar(car, CFrame.new(originalPos + Vector3.new(5, 0, 5)), hrp, hm, originalPos) then notify("Brought " .. car.Name) end
					task.wait(1)
				end
			end
		end)
		local vehRgbToggle
		vehRgbToggle = UI.Toggle(pCars, "Vehicle RGB", false, function(value)
			if State.VehicleRGB then State.VehicleRGB:Disconnect() State.VehicleRGB = nil end
			if not value then return end
			local remote = waitPath(LP, {"PlayerGui", "MainGUIHandler", "VehicleControl", "UIColorPicker", "SetColor"}, 5)
			if not remote then notify("Vehicle color remote not found (spawn a car first).") vehRgbToggle.Set(false, true) return end
			State.VehicleRGB = RunService.RenderStepped:Connect(function()
				pcall(function() remote:FireServer(Color3.fromRGB(math.random(0, 255), math.random(0, 255), math.random(0, 255))) end)
			end)
		end)

		-- ============================ ITEMS / TOOLS ============================
		do
			local items = {}
			for _, t in ipairs(TOOLS_LIST) do
				items[#items + 1] = {t[1], function() giveTool(t[1], t[2], t[3]) end}
			end
			Grid(pTools, 3, items, false)
		end

		-- ============================ TELEPORTS ============================
		do
			local items = {}
			for _, tp in ipairs(TELEPORTS) do
				items[#items + 1] = {tp[1], function()
					local hrp = root()
					if hrp then hrp.CFrame = tp[2] notify("Teleported to " .. tp[1]) end
				end}
			end
			Grid(pTP, 3, items, false)
		end

		-- ---------- cleanup on SILO unload ----------
		addCleanup(function()
			BHAlive = false
			State.LoopTP, State.NameRGB, State.BioRGB, State.NameBioRGB, State.BicycleRGB, State.RadioRGB = false, false, false, false, false, false
			State.KillAllCars, State.AntiToolsSingle, State.AntiToolsAll, State.GarageLoop, State.FireEnabled = false, false, false, false, false
			if State.FireLoop then pcall(task.cancel, State.FireLoop) end
			for _, k in ipairs({"PropRGBConn", "OrbitConn", "SpectateConn", "HouseRGB", "HouseTextRGB", "Hack3dHouseText", "VehicleRGB"}) do
				if State[k] then pcall(function() State[k]:Disconnect() end) end
			end
			for c in pairs(BHConns) do pcall(function() c:Disconnect() end) end
			for _, o in ipairs(BHCreated) do pcall(function() o:Destroy() end) end
			pcall(restoreCamera)
		end)
	end)
	if not ok then warn("[SILO] Brookhaven failed to load: " .. tostring(err)) end
end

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
-- dock categories for Brookhaven RP: each category header of the game goes into the dock group it belongs to
-- (sub-headers such as "Fires" or "Sign" stay with their parent group; anything else lands in the last group)
D.CATS = {
    {name = "Home", icon = "Home", pages = {"Home"}},
    {name = "Movement", icon = "Sprint", pages = {"Movement"}},
    {name = "Visuals", icon = "Eye", pages = {"Visuals"}},
    {name = "Teleport", icon = "ClickTP", pages = {"Teleport"}},
    {name = "Character", icon = "User", pages = {"Character", "Outfit"}},
    {name = "Server", icon = "Globe", pages = {"Server"}},
    {name = "Utility", icon = "Tools", pages = {"Utility", "ANTI", "Fling", "Animations"}},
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
        -- pages that are not in a dock group are not shown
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
------------------------------------------------------------------------
-- MOVEMENT tab (ported from universal.lua): the same features, built on the SILO hub
------------------------------------------------------------------------
do
    local Workspace = game:GetService("Workspace")
    local MB1, TOUCH, MMOVE = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.UserInputType.MouseMovement
    local WHITE = Color3.new(1, 1, 1)
    local dashKey = Enum.KeyCode.X
    local loops, conns, charHooks = {}, {}, {}
    local function connect(sig, fn) local c = sig:Connect(fn); table.insert(conns, c); return c end
    local function loop(name, sig, fn) if loops[name] then loops[name]:Disconnect() end; loops[name] = sig:Connect(fn) end
    local function unloop(name) if loops[name] then loops[name]:Disconnect(); loops[name] = nil end end
    local function hrp() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
    local function hum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
    local function cam() return Workspace.CurrentCamera end
    local prevPos
    local function markPos() local r = hrp() if r then prevPos = r.CFrame end end
    connect(LP.CharacterAdded, function(c)
        c:WaitForChild("HumanoidRootPart", 10)
        c:WaitForChild("Humanoid", 10)
        task.wait(0.3)
        for _, fn in ipairs(charHooks) do pcall(fn) end
    end)
    local function safeCall(f, ...) pcall(f, ...) end
    local function corner(p, r) New("UICorner", {Parent = p, CornerRadius = UDim.new(0, r or 12)}) end
    local function paintBG(obj, key) style(obj, function() obj.BackgroundColor3 = T[key] end) end
    local function accentBG(obj) style(obj, function() obj.BackgroundColor3 = Accent end) end
    local function textbox(parent, text, size, props)
        local b = New("TextBox", {Parent = parent, Size = size, Text = text, TextSize = 12, ClearTextOnFocus = false,
            BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Center})
        for k, v in pairs(props or {}) do b[k] = v end
        corner(b, 6)
        style(b, function() b.BackgroundColor3 = T.input; b.TextColor3 = T.text end)
        return b
    end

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

local function toggle(parent, default, cb)
    local on = default or false
    local track = New("TextButton", {Parent = parent, Size = UDim2.fromOffset(40, 22), Text = "", AutoButtonColor = false, BorderSizePixel = 0})
    corner(track, 11)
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
    paintBG(bar, "off"); corner(bar, 3)
    local fill = New("Frame", {Parent = bar, Size = UDim2.fromScale(0, 1), BorderSizePixel = 0})
    accentBG(fill); corner(fill, 3)
    local knob = New("Frame", {Parent = bar, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0,
        Position = UDim2.fromScale(0, 0.5)})
    New("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    local hit = New("TextButton", {Parent = bar, Size = UDim2.new(1, 0, 0, 24), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false})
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

local function holdButton(parent, text, onChange)
    local b = button(parent, text, UDim2.fromOffset(90, 28))
    b.InputBegan:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then onChange(true) end end)
    b.InputEnded:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then onChange(false) end end)
    return b
end

-- feature card: icon, title, description and right-side controls; the bar and outline light up while ON
local function feature(parent, icon, title, desc)
    local c = frame(parent, "card", UDim2.new(1, 0, 0, 0), {AutomaticSize = Enum.AutomaticSize.Y})
    corner(c, 14)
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
    local right = New("Frame", {Parent = head, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5),
        Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X})
    list(right, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
    local bodyF
    local obj = {Frame = c, Right = right, Title = title, Icon = icon}
    function obj.Body()
        if not bodyF then
            bodyF = New("Frame", {Parent = c, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2})
            local lay = list(bodyF, 6, Enum.FillDirection.Horizontal)
            if lay then lay.Wraps = true end
        end
        return bodyF
    end
    function obj.Paint(v) fon = v; paintF(true) end
    return obj
end

-- toggle that registers its shutdown with the hub's "All off" / Panic / unload
local function featToggle(f, key, onFn, offFn)
    local t
    t = toggle(f.Right, false, function(v)
        if v then onFn() else offFn() end
        if f.Paint then f.Paint(v) end
    end)
    offs[key] = function()
        pcall(offFn)
        t.Set(false, true)
        if f.Paint then f.Paint(false) end
    end
    t.Off = function()
        t.Set(false, true)
        if f.Paint then f.Paint(false) end
    end
    t.Title = f.Title; t.Icon = f.Icon
    featureToggles[key] = t
    if curTabKeys then table.insert(curTabKeys, key) end -- so the tab's "All off" reaches it
    return t
end

addHubTab("Movement", "Sprint", function(tab)
    -- 1. Universal Fly
    local fly = {on = false, speed = 5, mode = "Default", up = false, down = false}
    local f1 = feature(tab, "Fly", "Universal Fly", "Fly with camera-relative controls")
    local bv, bgy
    local function flyStop()
        unloop("fly")
        if bv then bv:Destroy() bv = nil end
        if bgy then bgy:Destroy() bgy = nil end
        local h = hum()
        if h then h.PlatformStand = false end
    end
    local function flyStart()
        flyStop()
        local r, h = hrp(), hum()
        if not r or not h then toast("No character found", "bad") return end
        if fly.mode == "Default" then
            bv = Instance.new("BodyVelocity"); bv.MaxForce = Vector3.new(1e9, 1e9, 1e9); bv.Velocity = Vector3.zero; bv.Parent = r
            bgy = Instance.new("BodyGyro"); bgy.MaxTorque = Vector3.new(1e9, 1e9, 1e9); bgy.P = 9e4; bgy.CFrame = r.CFrame; bgy.Parent = r
            h.PlatformStand = true
        end
        loop("fly", RunService.RenderStepped, function(dt)
            local rr, hh, c = hrp(), hum(), cam()
            if not rr or not hh or not c then return end
            local dir = camMove() + Vector3.new(0, (fly.up and 1 or 0) - (fly.down and 1 or 0), 0)
            if dir.Magnitude > 1 then dir = dir.Unit end
            local spd = fly.speed * 10
            if fly.mode == "Default" then
                if bv then bv.Velocity = dir * spd end
                if bgy then
                    local l = c.CFrame.LookVector
                    bgy.CFrame = CFrame.lookAt(rr.Position, rr.Position + Vector3.new(l.X, 0, l.Z))
                end
            elseif fly.mode == "CFrame" then
                rr.AssemblyLinearVelocity = Vector3.zero
                rr.CFrame = rr.CFrame + dir * spd * dt
            else
                rr.AssemblyLinearVelocity = dir * spd
            end
        end)
    end
    local flyPad = New("Frame", {Parent = gui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(70, 130), Visible = false, ZIndex = 15})
    list(flyPad, 8)
    local function padBtn(txt, key)
        local b = button(flyPad, txt, UDim2.fromOffset(70, 56), nil, true, {TextSize = 14, ZIndex = 16})
        b.InputBegan:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then fly[key] = true end end)
        b.InputEnded:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then fly[key] = false end end)
    end
    padBtn("UP", "up"); padBtn("DOWN", "down")
    featToggle(f1, "fly", function() fly.on = true; flyStart(); flyPad.Visible = UIS.TouchEnabled end,
        function() fly.on = false; flyStop(); flyPad.Visible = false; fly.up = false; fly.down = false end)
    local b1 = f1.Body()
    holdButton(b1, "Fly UP", function(v) fly.up = v end)
    holdButton(b1, "Fly DOWN", function(v) fly.down = v end)
    stepper(b1, 5, 1, 50, 1, function(v) fly.speed = v end)
    dropdown(b1, function() return {"Default", "CFrame", "Velocity"} end, function(m)
        fly.mode = m
        if fly.on then flyStart() end
    end, "Default", 110)
    connect(UIS.InputBegan, function(i, gp)
        if gp then return end
        if i.KeyCode == Enum.KeyCode.E then fly.up = true elseif i.KeyCode == Enum.KeyCode.Q then fly.down = true end
    end)
    connect(UIS.InputEnded, function(i)
        if i.KeyCode == Enum.KeyCode.E then fly.up = false elseif i.KeyCode == Enum.KeyCode.Q then fly.down = false end
    end)
    table.insert(charHooks, function() if fly.on then flyStart() end end)

    -- 2. Noclip
    local f2 = feature(tab, "Noclip", "Noclip", "Walk through walls")
    featToggle(f2, "noclip", function()
        loop("noclip", RunService.Stepped, function()
            local c = LP.Character
            if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    end, function() unloop("noclip") end)

    -- 3. Infinite Jump
    local f3 = feature(tab, "InfJump", "Infinite Jump", "Jump again while airborne")
    featToggle(f3, "infjump", function()
        loop("infjump", UIS.JumpRequest, function()
            local h = hum()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end, function() unloop("infjump") end)

    -- 4. Click-TP / Tap-TP
    local f4 = feature(tab, "ClickTP", "Click-TP / Tap-TP", "Ctrl+Click (PC) or tap (mobile)")
    featToggle(f4, "clicktp", function()
        loop("clicktp", UIS.InputBegan, function(i, gp)
            local r, c = hrp(), cam()
            if not r or not c then return end
            local pos
            if i.UserInputType == MB1 and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
                local m = LP:GetMouse()
                pos = m.Hit.Position
            elseif i.UserInputType == TOUCH and not gp then
                local ray = c:ScreenPointToRay(i.Position.X, i.Position.Y)
                local rp = RaycastParams.new()
                rp.FilterType = Enum.RaycastFilterType.Exclude
                rp.FilterDescendantsInstances = {LP.Character}
                local hit = Workspace:Raycast(ray.Origin, ray.Direction * 2000, rp)
                if hit then pos = hit.Position end
            end
            if pos then markPos(); r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end
        end)
    end, function() unloop("clicktp") end)

    -- 5. Swim in Air
    local f5 = feature(tab, "Swim", "Swim in Air", "Forces the swimming state mid-air")
    featToggle(f5, "swim", function()
        local h = hum()
        if h then h:SetStateEnabled(Enum.HumanoidStateType.Swimming, true) end
        loop("swim", RunService.Heartbeat, function()
            local hh = hum()
            if hh then hh:ChangeState(Enum.HumanoidStateType.Swimming) end
        end)
    end, function()
        unloop("swim")
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end)

    -- 6. Platform / Float Pad
    local f6 = feature(tab, "Platform", "Platform / Float Pad", "Invisible pad that follows your X/Z")
    local plat
    featToggle(f6, "platform", function()
        local r, h = hrp(), hum()
        if not r or not h then return end
        local y = r.Position.Y - (h.HipHeight + r.Size.Y / 2) - 0.6
        plat = Instance.new("Part")
        plat.Name = "SiloPad"; plat.Size = Vector3.new(10, 1, 10); plat.Anchored = true; plat.CanCollide = true
        plat.Transparency = 0.85; plat.Material = Enum.Material.SmoothPlastic; plat.Color = Accent
        plat.CFrame = CFrame.new(r.Position.X, y, r.Position.Z)
        plat.Parent = Workspace
        local level = y
        loop("platform", RunService.Heartbeat, function()
            local rr = hrp()
            if rr and plat then plat.CFrame = CFrame.new(rr.Position.X, level, rr.Position.Z) end
        end)
    end, function()
        unloop("platform")
        if plat then plat:Destroy() plat = nil end
    end)

    -- 7. Wall Walk (Spider)
    local f7 = feature(tab, "Spider", "Wall Walk (Spider)", "Climb vertical surfaces while moving")
    featToggle(f7, "wallwalk", function()
        loop("wallwalk", RunService.Heartbeat, function()
            local r, h = hrp(), hum()
            if not r or not h or h.MoveDirection.Magnitude < 0.1 then return end
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            rp.FilterDescendantsInstances = {LP.Character}
            local hit = Workspace:Raycast(r.Position, r.CFrame.LookVector * 3, rp)
            if hit and math.abs(hit.Normal.Y) < 0.5 then
                local v = r.AssemblyLinearVelocity
                r.AssemblyLinearVelocity = Vector3.new(v.X, 40, v.Z)
            end
        end)
    end, function() unloop("wallwalk") end)

    -- 8. Auto-Sprint Lock
    local lock = {on = false, val = 16}
    local f8 = feature(tab, "Sprint", "Auto-Sprint Lock", "Games can't reset your WalkSpeed")
    local function lockHook()
        unloop("lock")
        local h = hum()
        if lock.on and h then
            h.WalkSpeed = lock.val
            loops.lock = h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                if lock.on and h.WalkSpeed ~= lock.val then h.WalkSpeed = lock.val end
            end)
        end
    end
    featToggle(f8, "lock", function() lock.on = true; lockHook() end, function() lock.on = false; unloop("lock") end)
    local lockSl = slider(f8.Body(), 16, 150, 16, function(v) lock.val = v; if lock.on then lockHook() end end, UDim2.new(1, -10, 0, 6))
    table.insert(charHooks, lockHook)

    -- NEW: Bunny Hop
    local fbh = feature(tab, "InfJump", "Bunny Hop", "Auto-jump while Space is held (mobile: while moving)")
    featToggle(fbh, "bhop", function()
        loop("bhop", RunService.Heartbeat, function()
            local h = hum()
            if not h or h.Health <= 0 then return end
            local want = UIS:IsKeyDown(Enum.KeyCode.Space) or (UIS.TouchEnabled and not UIS.KeyboardEnabled and h.MoveDirection.Magnitude > 0.1)
            if want and h.FloorMaterial ~= Enum.Material.Air then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end, function() unloop("bhop") end)

    -- NEW: Dash
    local dash = {power = 80, keyOn = false}
    local fdash = feature(tab, "Dash", "Dash", "Burst forward - button, or the dash key when ON")
    local function doDash()
        local r, c = hrp(), cam()
        if not r or not c then return end
        local m = camMove()
        local d = Vector3.new(m.X, 0, m.Z)
        if d.Magnitude < 0.1 then
            local l = c.CFrame.LookVector
            d = Vector3.new(l.X, 0, l.Z)
        end
        if d.Magnitude < 0.01 then return end
        d = d.Unit
        local v = r.AssemblyLinearVelocity
        r.AssemblyLinearVelocity = Vector3.new(d.X * dash.power, math.max(v.Y, 10), d.Z * dash.power)
    end
    button(fdash.Right, "Dash", UDim2.fromOffset(56, 28), doDash, true)
    featToggle(fdash, "dashkey", function() dash.keyOn = true end, function() dash.keyOn = false end)
    stepper(fdash.Body(), 80, 20, 300, 10, function(v) dash.power = v end)
    connect(UIS.InputBegan, function(i, gp)
        if not gp and dash.keyOn and i.KeyCode == dashKey then doDash() end
    end)

    -- NEW: Glide / Slow Fall
    local gl = {limit = 12}
    local fgl = feature(tab, "Glide", "Glide / Slow Fall", "Caps your falling speed")
    featToggle(fgl, "glide", function()
        loop("glide", RunService.Heartbeat, function()
            local r, h = hrp(), hum()
            if not r or not h or h.FloorMaterial ~= Enum.Material.Air then return end
            local v = r.AssemblyLinearVelocity
            if v.Y < -gl.limit then r.AssemblyLinearVelocity = Vector3.new(v.X, -gl.limit, v.Z) end
        end)
    end, function() unloop("glide") end)
    slider(fgl.Body(), 2, 60, gl.limit, function(v) gl.limit = v end, UDim2.new(1, -10, 0, 6))
end, "speed, flight & physics")

------------------------------------------------------------------------
-- TAB B: Visuals & Camera
------------------------------------------------------------------------
local function toastErr(e) return tostring(e):sub(1, 90) end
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
local function clipboardSet(txt)
    local c = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if c and txt then return (pcall(c, txt)) end
    return false
end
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
local function copyText(txt)
    local c = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if c and txt then pcall(c, txt) toast("Copied to clipboard", "good") else toast("Clipboard not supported", "bad") end
end
local function badge(parent, text, col, order, iconName)
    local f = New("Frame", {Parent = parent, Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = col,
        BackgroundTransparency = 0.8, BorderSizePixel = 0, LayoutOrder = order})
    New("UICorner", {Parent = f, CornerRadius = UDim.new(0, 8)})
    New("UIStroke", {Parent = f, Color = col, Thickness = 1, Transparency = 0.4})
    New("UIPadding", {Parent = f, PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8)})
    list(f, 4, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    local ic = drawIcon(f, iconName or "Verified", 12, col)
    ic.LayoutOrder = 1
    New("TextLabel", {Parent = f, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, Text = text,
        TextSize = 10, Font = Enum.Font.GothamBold, TextColor3 = col, LayoutOrder = 2})
    return f
end

-- universal's shared state (same defaults as the original script)
local ENV = (getgenv and getgenv()) or _G
local S = {anim = true, low = false, dashKey = Enum.KeyCode.X, toasts = true, hooked = false, kick = false, log = false}
local UI = {}
local Hub = {cleanup = function() end}
local SKIP_HELPERS = nil

addHubTab("Visuals", "Eye", function(tab)
    -- 9. Fullbright
    local f9 = feature(tab, "Fullbright", "Fullbright", "Max brightness, no shadows")
    local lightCache
    featToggle(f9, "fullbright", function()
        lightCache = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient}
        loop("fullbright", RunService.Heartbeat, function()
            Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.GlobalShadows = false; Lighting.Ambient = Color3.new(1, 1, 1)
        end)
    end, function()
        unloop("fullbright")
        if lightCache then for k, v in pairs(lightCache) do Lighting[k] = v end lightCache = nil end
    end)

    -- 10. No Fog / Clear Sky
    local f10 = feature(tab, "NoFog", "No Fog / Clear Sky", "Removes fog and atmosphere haze")
    local fogCache, atmCache = nil, {}
    featToggle(f10, "nofog", function()
        fogCache = Lighting.FogEnd
        for _, a in ipairs(Lighting:GetChildren()) do
            if a:IsA("Atmosphere") then atmCache[a] = {a.Density, a.Haze, a.Glare} end
        end
        loop("nofog", RunService.Heartbeat, function()
            Lighting.FogEnd = 100000
            for a in pairs(atmCache) do if a.Parent then a.Density = 0; a.Haze = 0; a.Glare = 0 end end
        end)
    end, function()
        unloop("nofog")
        if fogCache then Lighting.FogEnd = fogCache fogCache = nil end
        for a, v in pairs(atmCache) do if a.Parent then a.Density, a.Haze, a.Glare = v[1], v[2], v[3] end end
        table.clear(atmCache)
    end)

    -- 11. Player Highlights (Chams)
    local f11 = feature(tab, "Chams", "Player Highlights (Chams)", "Highlights follow your accent color")
    local chams, stopCh = {}, nil
    featToggle(f11, "chams", function()
        stopCh = perPlayer("chams", function(p)
            local c = p.Character
            if not c then return end
            if chams[p] then chams[p]:Destroy() end
            local h = Instance.new("Highlight")
            h.FillColor = Accent; h.OutlineColor = WHITE; h.FillTransparency = 0.5
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = c
            chams[p] = h
        end, function(p) if chams[p] then chams[p]:Destroy() chams[p] = nil end end)
    end, function() if stopCh then stopCh() stopCh = nil end end)
    style(gui, function() for _, h in pairs(chams) do if h.Parent then h.FillColor = Accent end end end)

    -- 12. Name & Distance Tags
    local f12 = feature(tab, "Tags", "Name & Distance Tags", "Name, health and live distance")
    local tags, stopTg = {}, nil
    featToggle(f12, "tags", function()
        stopTg = perPlayer("tags", function(p)
            local c = p.Character
            local head = c and c:FindFirstChild("Head")
            if not head then return end
            if tags[p] then tags[p].gui:Destroy() end
            local b = New("BillboardGui", {Size = UDim2.fromOffset(160, 40), StudsOffset = Vector3.new(0, 2.6, 0), AlwaysOnTop = true, Adornee = head, Parent = gui})
            local l = New("TextLabel", {Parent = b, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), TextSize = 13, Font = Enum.Font.GothamBold,
                TextColor3 = WHITE, TextStrokeTransparency = 0.4, Text = ""})
            tags[p] = {gui = b, lbl = l}
        end, function(p) if tags[p] then tags[p].gui:Destroy() tags[p] = nil end end)
        local acc = 0
        loop("tags_upd", RunService.Heartbeat, function(dt)
            acc += dt
            if acc < 0.15 then return end
            acc = 0
            local r = hrp()
            for p, t in pairs(tags) do
                local c = p.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                local pr = c and c:FindFirstChild("HumanoidRootPart")
                if h and pr and r then
                    t.lbl.Text = string.format("%s\nHP %d/%d  |  %d studs", p.DisplayName, h.Health, h.MaxHealth, (pr.Position - r.Position).Magnitude)
                end
            end
        end)
    end, function()
        unloop("tags_upd")
        if stopTg then stopTg() stopTg = nil end
    end)

    -- 13. Freecam
    local f13 = feature(tab, "Freecam", "Freecam", "Detach camera; character stays anchored")
    local fc = {pos = Vector3.zero, yaw = 0, pitch = 0}
    featToggle(f13, "freecam", function()
        local c = cam()
        local rx, ry = c.CFrame:ToOrientation()
        fc.pos, fc.pitch, fc.yaw = c.CFrame.Position, rx, ry
        local r = hrp()
        if r then r.Anchored = true end
        c.CameraType = Enum.CameraType.Scriptable
        loop("fc", RunService.RenderStepped, function(dt)
            local cc = cam()
            local dir = camMove()
            local v = (UIS:IsKeyDown(Enum.KeyCode.E) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.Q) and 1 or 0)
            dir = dir + Vector3.new(0, v, 0)
            local spd = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 150 or 50
            fc.pos = fc.pos + dir * spd * dt
            cc.CFrame = CFrame.new(fc.pos) * CFrame.fromOrientation(fc.pitch, fc.yaw, 0)
        end)
        loop("fc_look", UIS.InputChanged, function(i, gp)
            if i.UserInputType == MMOVE and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                fc.yaw -= i.Delta.X * 0.004
                fc.pitch = math.clamp(fc.pitch - i.Delta.Y * 0.004, -1.5, 1.5)
            elseif i.UserInputType == TOUCH and not gp then
                fc.yaw -= i.Delta.X * 0.005
                fc.pitch = math.clamp(fc.pitch - i.Delta.Y * 0.005, -1.5, 1.5)
            end
        end)
    end, function()
        unloop("fc"); unloop("fc_look")
        local r, h, c = hrp(), hum(), cam()
        if r then r.Anchored = false end
        if c then
            c.CameraType = Enum.CameraType.Custom
            if h then c.CameraSubject = h end
        end
    end)

    -- 14. FOV Changer
    local f14 = feature(tab, "FOV", "FOV Changer", "Field of view 30 - 120")
    local fov = {v = math.floor(cam().FieldOfView + 0.5)}
    local fovSl
    local fovStep = stepper(f14.Right, fov.v, 30, 120, 5, function(v)
        fov.v = v; fovSl.Set(v)
        loop("fov", RunService.RenderStepped, function() local c = cam() if c and c.FieldOfView ~= fov.v then c.FieldOfView = fov.v end end)
    end)
    fovSl = slider(f14.Body(), 30, 120, fov.v, function(v)
        fov.v = v; fovStep.Set(v)
        loop("fov", RunService.RenderStepped, function() local c = cam() if c and c.FieldOfView ~= fov.v then c.FieldOfView = fov.v end end)
    end, UDim2.new(1, -10, 0, 6))
    offs.fov = function() unloop("fov") end

    -- 15. Infinite Zoom
    local f15 = feature(tab, "Zoom", "Infinite Zoom", "Removes the max zoom limit")
    local zoomOrig
    featToggle(f15, "zoom", function()
        zoomOrig = LP.CameraMaxZoomDistance
        LP.CameraMaxZoomDistance = 99999
    end, function()
        if zoomOrig then LP.CameraMaxZoomDistance = zoomOrig zoomOrig = nil end
    end)

    -- 16. X-Ray Mode
    local f16 = feature(tab, "XRay", "X-Ray Mode", "See through the map (LocalTransparencyModifier)")
    local xr = {parts = {}, on = false}
    local function xrOK(d)
        if not d:IsA("BasePart") or d:IsA("Terrain") then return false end
        for _, p in ipairs(Players:GetPlayers()) do
            local c = p.Character
            if c and d:IsDescendantOf(c) then return false end
        end
        return true
    end
    featToggle(f16, "xray", function()
        xr.on = true
        loops.xray_add = Workspace.DescendantAdded:Connect(function(d)
            if xr.on and xrOK(d) then d.LocalTransparencyModifier = 0.65; xr.parts[d] = true end
        end)
        task.spawn(function()
            for i, d in ipairs(Workspace:GetDescendants()) do
                if not xr.on then break end
                if xrOK(d) then d.LocalTransparencyModifier = 0.65; xr.parts[d] = true end
                if i % 400 == 0 then task.wait() end
            end
        end)
    end, function()
        xr.on = false
        unloop("xray_add")
        for d in pairs(xr.parts) do pcall(function() d.LocalTransparencyModifier = 0 end) end
        table.clear(xr.parts)
    end)

    -- NEW: Box ESP
    local fbx = feature(tab, "Box", "Box ESP", "Accent-colored boxes around players")
    local boxes, stopBx = {}, nil
    featToggle(fbx, "boxesp", function()
        stopBx = perPlayer("boxesp", function(p)
            local c = p.Character
            if not c then return end
            if boxes[p] then boxes[p]:Destroy() end
            local sb = Instance.new("SelectionBox")
            sb.Adornee = c; sb.LineThickness = 0.03; sb.Color3 = Accent; sb.SurfaceTransparency = 1
            sb.Parent = gui
            boxes[p] = sb
        end, function(p) if boxes[p] then boxes[p]:Destroy() boxes[p] = nil end end)
    end, function() if stopBx then stopBx() stopBx = nil end end)
    style(gui, function() for _, b in pairs(boxes) do if b.Parent then b.Color3 = Accent end end end)

    -- NEW: Custom Crosshair
    local fch = feature(tab, "Crosshair", "Custom Crosshair", "Accent-colored crosshair in the screen center")
    local ch = {size = 10, holder = nil}
    local function buildCross()
        if ch.holder then ch.holder:Destroy() end
        local h = New("Frame", {Parent = gui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4), ZIndex = 5})
        local parts = {}
        local len, gap, th = ch.size, 4, 2
        local function bar(w, hgt, ox, oy)
            local f = New("Frame", {Parent = h, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, ox, 0.5, oy), Size = UDim2.fromOffset(w, hgt), ZIndex = 5})
            New("UIStroke", {Parent = f, Thickness = 1, Color = Color3.new(0, 0, 0), Transparency = 0.35})
            table.insert(parts, f)
        end
        local off = gap + len / 2
        bar(th, len, 0, -off); bar(th, len, 0, off); bar(len, th, -off, 0); bar(len, th, off, 0); bar(th, th, 0, 0)
        style(h, function() for _, p in ipairs(parts) do p.BackgroundColor3 = Accent end end)
        ch.holder = h
    end
    featToggle(fch, "crosshair", function() buildCross() end, function()
        if ch.holder then ch.holder:Destroy() ch.holder = nil end
    end)
    stepper(fch.Body(), 10, 4, 40, 2, function(v) ch.size = v; if ch.holder then buildCross() end end)

    -- NEW: No Post-Processing
    local fpx = feature(tab, "Sun", "No Post-Processing", "Disables blur, bloom, color grading, DoF, sun rays")
    local fxCache = {}
    featToggle(fpx, "nopost", function()
        local function kill(d)
            if (d:IsA("BlurEffect") or d:IsA("BloomEffect") or d:IsA("ColorCorrectionEffect") or d:IsA("DepthOfFieldEffect") or d:IsA("SunRaysEffect")) and d.Name ~= "SiloGrade" then
                if fxCache[d] == nil then fxCache[d] = d.Enabled end
                d.Enabled = false
            end
        end
        for _, d in ipairs(Lighting:GetDescendants()) do kill(d) end
        local c = cam()
        if c then for _, d in ipairs(c:GetChildren()) do kill(d) end end
        loops.nopost = Lighting.DescendantAdded:Connect(kill)
    end, function()
        unloop("nopost")
        for d, v in pairs(fxCache) do if d.Parent then d.Enabled = v end end
        table.clear(fxCache)
    end)

    -- NEW: Color Grade
    local fcg = feature(tab, "Palette", "Color Grade", "Saturation and contrast boost")
    local cg = {sat = 40, con = 10, fx = nil}
    local function cgApply() if cg.fx then cg.fx.Saturation = cg.sat / 100; cg.fx.Contrast = cg.con / 100 end end
    featToggle(fcg, "grade", function()
        cg.fx = Instance.new("ColorCorrectionEffect"); cg.fx.Name = "SiloGrade"; cg.fx.Parent = Lighting; cgApply()
    end, function() if cg.fx then cg.fx:Destroy() cg.fx = nil end end)
    label(fcg.Body(), "Saturation", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    slider(fcg.Body(), -100, 100, cg.sat, function(v) cg.sat = v; cgApply() end, UDim2.new(1, -10, 0, 6))
    label(fcg.Body(), "Contrast", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    slider(fcg.Body(), -50, 50, cg.con, function(v) cg.con = v; cgApply() end, UDim2.new(1, -10, 0, 6))

    -- NEW: Camera Clip
    local fcc = feature(tab, "Freecam", "Camera Clip", "Walls fade out between you and the camera")
    local ccOrig
    featToggle(fcc, "camclip", function()
        ccOrig = LP.DevCameraOcclusionMode
        LP.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
    end, function()
        if ccOrig then LP.DevCameraOcclusionMode = ccOrig ccOrig = nil end
    end)

    -- NEW: Sky / Skybox Picker
    local fsk = feature(tab, "Sun", "Sky / Skybox Picker", "Preset skies or your own skybox image IDs")
    local skb = fsk.Body()
    local FACES = {"Bk", "Dn", "Ft", "Lf", "Rt", "Up"}
    local SKY_PRESETS = {
        Sunset   = {time = 17.9, top = C3(255,140,70),  amb = C3(110,70,80),  out = C3(170,105,100), atmo = C3(255,160,100), decay = C3(160,70,60),  dens = 0.35, haze = 1.8, glare = 0.6, stars = 0},
        Dawn     = {time = 5.8,  top = C3(255,190,150), amb = C3(100,90,110), out = C3(160,140,150), atmo = C3(255,200,170), decay = C3(150,110,120), dens = 0.3,  haze = 1.4, glare = 0.3, stars = 400},
        Midnight = {time = 0,    top = C3(60,80,160),   amb = C3(30,35,60),   out = C3(50,60,100),   atmo = C3(60,80,140),   decay = C3(20,30,70),    dens = 0.25, haze = 0.6, glare = 0,   stars = 5000},
        Neon     = {time = 0,    top = C3(255,0,200),   amb = C3(70,20,110),  out = C3(110,40,160),  atmo = C3(200,60,255),  decay = C3(90,0,160),    dens = 0.4,  haze = 1.2, glare = 0.5, stars = 3500},
        Overcast = {time = 12.5, top = C3(0,0,0),       amb = C3(120,125,135), out = C3(150,155,165), atmo = C3(185,190,200), decay = C3(130,135,145), dens = 0.55, haze = 3,   glare = 0,   stars = 0, bodies = false},
        Void     = {time = 0,    top = C3(0,0,0),       amb = C3(8,8,12),    out = C3(14,14,20),    atmo = C3(0,0,0),       decay = C3(0,0,0),       dens = 0.2,  haze = 0,   glare = 0,   stars = 0, bodies = false},
    }
    local PRESET_ORDER = {"Sunset", "Dawn", "Midnight", "Neon", "Overcast", "Void"}
    local sky = {mode = "Sunset", custom = "", own = nil, customActive = false, hidden = {}, skyBak = {}, atmoBak = {}, atmoMade = nil, lightBak = nil, stars = 3000, sun = 21}
    local skyTg

    local function skyBackupLight()
        if sky.lightBak then return end
        sky.lightBak = {ClockTime = Lighting.ClockTime, ColorShift_Top = Lighting.ColorShift_Top, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient}
    end
    local function skyShowOthers()
        for _, c in ipairs(sky.hidden) do if c then c.Parent = Lighting end end
        table.clear(sky.hidden)
    end
    local function skyGet(custom)
        if custom then
            if not sky.own then
                sky.own = Instance.new("Sky"); sky.own.Name = "SiloSky"; sky.own.Parent = Lighting
            end
            for _, c in ipairs(Lighting:GetChildren()) do
                if c:IsA("Sky") and c ~= sky.own then table.insert(sky.hidden, c); c.Parent = nil end
            end
            sky.customActive = true
            return sky.own
        end
        if sky.customActive then
            if sky.own then sky.own:Destroy(); sky.own = nil end
            skyShowOthers(); sky.customActive = false
        end
        local s = Lighting:FindFirstChildOfClass("Sky")
        if not s then s = Instance.new("Sky"); s.Name = "SiloSky"; s.Parent = Lighting; sky.own = s end
        if not sky.skyBak[s] then
            sky.skyBak[s] = {StarCount = s.StarCount, SunAngularSize = s.SunAngularSize, MoonAngularSize = s.MoonAngularSize, CelestialBodiesShown = s.CelestialBodiesShown}
        end
        return s
    end
    local function skyAtmo()
        local a = Lighting:FindFirstChildOfClass("Atmosphere")
        if not a then a = Instance.new("Atmosphere"); a.Name = "SiloSkyAtmo"; a.Parent = Lighting; sky.atmoMade = a end
        if a ~= sky.atmoMade and not sky.atmoBak[a] then
            sky.atmoBak[a] = {Color = a.Color, Decay = a.Decay, Density = a.Density, Haze = a.Haze, Glare = a.Glare}
        end
        return a
    end
    local function skyApplyPreset(name)
        local p = SKY_PRESETS[name]
        if not p then return end
        skyBackupLight()
        Lighting.ClockTime = p.time
        Lighting.ColorShift_Top = p.top
        Lighting.Ambient = p.amb
        Lighting.OutdoorAmbient = p.out
        local s = skyGet(false)
        s.StarCount = p.stars
        s.CelestialBodiesShown = p.bodies ~= false
        local a = skyAtmo()
        a.Color = p.atmo; a.Decay = p.decay; a.Density = p.dens; a.Haze = p.haze; a.Glare = p.glare
    end
    local function skyApplyBox(txt)
        local ids = {}
        for n in tostring(txt):gmatch("%d+") do table.insert(ids, n) end
        if #ids ~= 1 and #ids ~= 6 then
            toast("Enter 1 image ID (all faces) or 6 IDs: bk, dn, ft, lf, rt, up", "bad", 3)
            return false
        end
        skyBackupLight()
        local s = skyGet(true)
        for i, f in ipairs(FACES) do
            s["Skybox" .. f] = "rbxassetid://" .. (ids[i] or ids[1])
        end
        s.StarCount = 0
        return true
    end
    local function skyApply()
        if sky.mode == "custom" then
            if not skyApplyBox(sky.custom) then return false end
        else
            skyApplyPreset(sky.mode)
        end
        return true
    end
    local function skyRestore()
        if sky.own then sky.own:Destroy(); sky.own = nil end
        skyShowOthers(); sky.customActive = false
        for s, b in pairs(sky.skyBak) do
            if s.Parent then for k, v in pairs(b) do pcall(function() s[k] = v end) end end
        end
        table.clear(sky.skyBak)
        for a, b in pairs(sky.atmoBak) do
            if a.Parent then for k, v in pairs(b) do pcall(function() a[k] = v end) end end
        end
        table.clear(sky.atmoBak)
        if sky.atmoMade then sky.atmoMade:Destroy(); sky.atmoMade = nil end
        if sky.lightBak then
            for k, v in pairs(sky.lightBak) do pcall(function() Lighting[k] = v end) end
            sky.lightBak = nil
        end
    end

    skyTg = featToggle(fsk, "customsky", function()
        if not skyApply() then skyTg.Off() end
    end, function() skyRestore() end)

    local skPills = {}
    for _, name in ipairs(PRESET_ORDER) do
        local _, setP = pill(skb, name, function()
            sky.mode = name
            for k, st in pairs(skPills) do st(k == name) end
            if skyTg.Get() then skyApply() else skyTg.Set(true) end
        end)
        skPills[name] = setP
    end
    skPills.Sunset(true)

    local skBox = textbox(skb, "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Skybox image ID, or 6 IDs (bk dn ft lf rt up)"})
    button(skb, "Apply Skybox", UDim2.fromOffset(110, 28), function()
        sky.custom = skBox.Text
        sky.mode = "custom"
        for _, st in pairs(skPills) do st(false) end
        if skyTg.Get() then skyApply() else skyTg.Set(true) end
    end, true)
    button(skb, "Reset Sky", UDim2.fromOffset(90, 28), function()
        if skyTg.Get() then skyTg.Set(false) else skyRestore() end
    end)
    label(skb, "Stars", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    slider(skb, 0, 5000, sky.stars, function(v)
        sky.stars = v
        if skyTg.Get() then
            local s = skyGet(sky.customActive)
            s.StarCount = v
        end
    end, UDim2.new(1, -10, 0, 6))
    label(skb, "Sun / Moon size", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    slider(skb, 5, 60, sky.sun, function(v)
        sky.sun = v
        if skyTg.Get() then
            local s = skyGet(sky.customActive)
            s.SunAngularSize = v; s.MoonAngularSize = v
        end
    end, UDim2.new(1, -10, 0, 6))
end, "camera, lighting & ESP")

------------------------------------------------------------------------
-- TAB C: Teleports & Interactions
------------------------------------------------------------------------
addHubTab("Teleport", "ClickTP", function(tab)
    local sel = {p = nil}
    local function names()
        local t = {}
        for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(t, p.Name) end end
        return t
    end

    -- 17. Player Selector
    local refreshPI
    local f17 = feature(tab, "Selector", "Player Selector", "Live list of players in the server")
    local dd = dropdown(f17.Body(), names, function(n) sel.p = Players:FindFirstChild(n); if refreshPI then refreshPI() end end, "Select player", 200)
    local function refresh()
        if sel.p and sel.p.Parent ~= Players then sel.p = nil; dd.Set("Select player") end
        if f17.Frame.Parent then dd.Rebuild() end
        if refreshPI then refreshPI() end
    end
    connect(Players.PlayerAdded, function() task.wait(0.1); refresh() end)
    connect(Players.PlayerRemoving, function() task.wait(0.1); refresh() end)

    local function target()
        if not sel.p then toast("Select a player first", "bad") return nil end
        local c = sel.p.Character
        return c, c and c:FindFirstChild("HumanoidRootPart")
    end

    -- 18. Teleport to Player
    local f18 = feature(tab, "TPPlayer", "Teleport to Player", "CFrame to the selected player")
    button(f18.Right, "TP", UDim2.fromOffset(60, 28), function()
        local c, tr = target()
        local r = hrp()
        if tr and r then markPos(); r.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end
    end, true)

    -- shared with the Players window (same teleport as the button above)
    UI.tpTo = function(p)
        local c = p and p.Character
        local tr = c and c:FindFirstChild("HumanoidRootPart")
        local r = hrp()
        if tr and r then markPos(); r.CFrame = tr.CFrame * CFrame.new(0, 0, 3) return true end
        toast("Player has no loaded character", "bad")
        return false
    end

    -- 19. Spectate
    local f19 = feature(tab, "Spectate", "Spectate / View Player", "Locks camera onto their Humanoid")
    featToggle(f19, "spectate", function()
        if not sel.p then toast("Select a player first", "bad") featureToggles.spectate.Off() return end
        loop("spectate", RunService.RenderStepped, function()
            local c = sel.p and sel.p.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local cc = cam()
            if h and cc and cc.CameraSubject ~= h then cc.CameraSubject = h end
        end)
    end, function()
        unloop("spectate")
        local h, cc = hum(), cam()
        if h and cc then cc.CameraSubject = h end
    end)

    -- 20. Orbit
    local f20 = feature(tab, "Orbit", "Orbit Player", "Circle the selected player")
    local orbit = {radius = 10, ang = 0}
    featToggle(f20, "orbit", function()
        if not sel.p then toast("Select a player first", "bad") featureToggles.orbit.Off() return end
        loop("orbit", RunService.RenderStepped, function(dt)
            local c = sel.p and sel.p.Character
            local tr = c and c:FindFirstChild("HumanoidRootPart")
            local r = hrp()
            if not tr or not r then return end
            orbit.ang += dt * 2
            local pos = tr.Position + Vector3.new(math.cos(orbit.ang) * orbit.radius, 0, math.sin(orbit.ang) * orbit.radius)
            r.CFrame = CFrame.lookAt(pos, tr.Position)
            r.AssemblyLinearVelocity = Vector3.zero
        end)
    end, function() unloop("orbit") end)
    local radiusStep = stepper(f20.Body(), 10, 3, 80, 1, function(v) orbit.radius = v end)

    -- 21. Waypoint Saver (5 slots)
    local f21 = feature(tab, "Waypoint", "Waypoint Saver", "5 slots - save and return to positions")
    local wps, wslot = {}, 1
    local wpDD
    wpDD = dropdown(f21.Body(), function()
        local t = {}
        for i = 1, 5 do t[i] = "Slot " .. i .. (wps[i] and " *" or "") end
        return t
    end, function(o) wslot = tonumber(o:match("%d")) or 1 end, "Slot 1", 110)
    button(f21.Right, "Save Pos", UDim2.fromOffset(70, 28), function()
        local r = hrp()
        if r then wps[wslot] = r.CFrame; wpDD.Set("Slot " .. wslot .. " *"); toast("Saved to slot " .. wslot, "good") end
    end)
    button(f21.Right, "Load Pos", UDim2.fromOffset(70, 28), function()
        local r = hrp()
        if r and wps[wslot] then markPos(); r.CFrame = wps[wslot] elseif not wps[wslot] then toast("Slot " .. wslot .. " is empty", "bad") end
    end, true)

    -- 22. Teleport to Spawn
    local f22 = feature(tab, "Spawn", "Teleport to Spawn", "Finds a SpawnLocation or safe origin")
    button(f22.Right, "Go", UDim2.fromOffset(60, 28), function()
        local r = hrp()
        if not r then return end
        markPos()
        local sp = Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
        if sp then
            r.CFrame = sp.CFrame + Vector3.new(0, 5, 0)
        else
            local hit = Workspace:Raycast(Vector3.new(0, 500, 0), Vector3.new(0, -1000, 0))
            r.CFrame = CFrame.new(hit and hit.Position + Vector3.new(0, 4, 0) or Vector3.new(0, 20, 0))
        end
    end, true)

    -- 23. Instant ProximityPrompts
    local f23 = feature(tab, "Prompt", "Instant ProximityPrompts", "HoldDuration = 0 and auto-fire")
    local pp = {orig = {}, on = false}
    local function ppApply(d)
        if d:IsA("ProximityPrompt") then
            if pp.orig[d] == nil then pp.orig[d] = d.HoldDuration end
            d.HoldDuration = 0
        end
    end
    featToggle(f23, "pp", function()
        pp.on = true
        loops.pp_add = Workspace.DescendantAdded:Connect(ppApply)
        loops.pp_hold = PPS.PromptButtonHoldBegan:Connect(function(prompt)
            if fireproximityprompt then pcall(fireproximityprompt, prompt) end
        end)
        task.spawn(function()
            for i, d in ipairs(Workspace:GetDescendants()) do
                if not pp.on then break end
                ppApply(d)
                if i % 500 == 0 then task.wait() end
            end
        end)
    end, function()
        pp.on = false
        unloop("pp_add"); unloop("pp_hold")
        for d, v in pairs(pp.orig) do if d.Parent then d.HoldDuration = v end end
        table.clear(pp.orig)
    end)

    -- 24. Auto-Collect / Magnet Touch
    local f24 = feature(tab, "Magnet", "Auto-Collect / Magnet Touch", "firetouchinterest within 30 studs")
    local mg = {parts = {}, last = {}, on = false}
    local function mgAdd(d)
        if d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") then mg.parts[d.Parent] = true end
    end
    featToggle(f24, "magnet", function()
        if not firetouchinterest then toast("firetouchinterest not supported by your executor", "bad") end
        mg.on = true
        loops.mg_add = Workspace.DescendantAdded:Connect(mgAdd)
        task.spawn(function()
            for i, d in ipairs(Workspace:GetDescendants()) do
                if not mg.on then break end
                mgAdd(d)
                if i % 500 == 0 then task.wait() end
            end
        end)
        local acc = 0
        loop("magnet", RunService.Heartbeat, function(dt)
            acc += dt
            if acc < 0.3 or not firetouchinterest then return end
            acc = 0
            local r = hrp()
            if not r then return end
            local now = os.clock()
            for part in pairs(mg.parts) do
                if not part.Parent then
                    mg.parts[part] = nil
                elseif (part.Position - r.Position).Magnitude <= 30 and (mg.last[part] or 0) + 1 < now and not part:IsDescendantOf(LP.Character) then
                    local m = part:FindFirstAncestorOfClass("Model")
                    if not (m and m:FindFirstChildOfClass("Humanoid")) then
                        mg.last[part] = now
                        pcall(firetouchinterest, r, part, 0)
                        pcall(firetouchinterest, r, part, 1)
                    end
                end
            end
        end)
    end, function()
        mg.on = false
        unloop("magnet"); unloop("mg_add")
        table.clear(mg.parts); table.clear(mg.last)
    end)

    -- NEW: Return to previous spot
    local fback = feature(tab, "Respawn", "Return to Previous Spot", "Undo your last teleport (press again to swap back)")
    button(fback.Right, "Back", UDim2.fromOffset(60, 28), function()
        local r = hrp()
        if not r then return end
        if not prevPos then toast("No previous position yet", "bad") return end
        local cur = r.CFrame
        r.CFrame = prevPos
        prevPos = cur
    end, true)

    -- NEW: Follow Player
    local fol = {dist = 6}
    local ffol = feature(tab, "Follow", "Follow Player", "Stick behind the selected player")
    featToggle(ffol, "follow", function()
        if not sel.p then toast("Select a player first", "bad") featureToggles.follow.Off() return end
        loop("follow", RunService.Heartbeat, function()
            local c = sel.p and sel.p.Character
            local tr = c and c:FindFirstChild("HumanoidRootPart")
            local r = hrp()
            if not tr or not r then return end
            r.CFrame = tr.CFrame * CFrame.new(0, 0, fol.dist)
            r.AssemblyLinearVelocity = Vector3.zero
        end)
    end, function() unloop("follow") end)
    stepper(ffol.Body(), 6, 2, 50, 1, function(v) fol.dist = v end)

    -- NEW: Player Info
    local fpi = feature(tab, "User", "Player Info", "Details about the selected player")
    local pinfo = label(fpi.Body(), "Select a player in the selector above", 11, "sub", false,
        {Size = UDim2.new(1, -4, 0, 30), TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top})
    refreshPI = function()
        local p = sel.p
        if not p then pinfo.Text = "Select a player in the selector above" return end
        local dist = "n/a"
        local r = hrp()
        local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if r and tr then dist = string.format("%d studs away", (r.Position - tr.Position).Magnitude) end
        pinfo.Text = string.format("%s (@%s)\nUserId %d  |  Age %d days  |  Team %s  |  %s", p.DisplayName, p.Name, p.UserId, p.AccountAge, p.Team and p.Team.Name or "none", dist)
    end
    button(fpi.Right, "Refresh", UDim2.fromOffset(60, 26), function() refreshPI() end)
    button(fpi.Right, "Copy ID", UDim2.fromOffset(60, 26), function()
        if not sel.p then toast("Select a player first", "bad") return end
        if clipboardSet(tostring(sel.p.UserId)) then toast("UserId copied", "good", 1.2) else toast("Clipboard not supported", "bad") end
    end)
end, "players, waypoints & touch")

------------------------------------------------------------------------
-- TAB D: Character & Fun Physics
------------------------------------------------------------------------
addHubTab("Character", "User", function(tab)
    -- 25. Anti-Void
    local f25 = feature(tab, "AntiVoid", "Anti-Void / Auto-Save", "Returns you to the last safe ground")
    featToggle(f25, "antivoid", function()
        local r0 = hrp()
        local safe = r0 and r0.CFrame
        local last = 0
        loop("antivoid", RunService.Heartbeat, function()
            local r, h = hrp(), hum()
            if not r or not h then return end
            local limit = Workspace.FallenPartsDestroyHeight + 25
            if r.Position.Y < limit then
                if safe then
                    r.CFrame = safe
                    r.AssemblyLinearVelocity = Vector3.zero
                end
            elseif h.FloorMaterial ~= Enum.Material.Air and os.clock() - last > 0.5 then
                safe = r.CFrame + Vector3.new(0, 3, 0)
                last = os.clock()
            end
        end)
    end, function() unloop("antivoid") end)

    -- 26. Fast Respawn (In-Place)
    local f26 = feature(tab, "Respawn", "Fast Respawn (In-Place)", "Reset and return to the same spot")
    button(f26.Right, "Respawn", UDim2.fromOffset(80, 28), function()
        local r, h = hrp(), hum()
        if not r or not h then return end
        local cf = r.CFrame
        local c
        c = LP.CharacterAdded:Connect(function(newChar)
            c:Disconnect()
            local nr = newChar:WaitForChild("HumanoidRootPart", 10)
            if not nr then return end
            local t0 = os.clock()
            while os.clock() - t0 < 0.6 and nr.Parent do
                nr.CFrame = cf
                task.wait()
            end
        end)
        h.Health = 0
    end, true)

    -- 27. Character State Trigger
    local f27 = feature(tab, "State", "Character State Trigger", "Sit, lay down or ragdoll")
    local st = {lay = false, plat = false}
    local b27 = f27.Body()
    local sitP, setSit
    sitP, setSit = pill(b27, "Sit", function()
        local h = hum()
        if h then h.Sit = not h.Sit; setSit(h.Sit) end
    end)
    local layP, setLay
    layP, setLay = pill(b27, "Lay", function()
        local r, h = hrp(), hum()
        if not r or not h then return end
        st.lay = not st.lay
        if st.lay then
            h.PlatformStand = true
            r.CFrame = r.CFrame * CFrame.Angles(-math.pi / 2, 0, 0)
        else
            local _, yaw = r.CFrame:ToOrientation()
            r.CFrame = CFrame.new(r.Position + Vector3.new(0, 3, 0)) * CFrame.Angles(0, yaw, 0)
            h.PlatformStand = false
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
        setLay(st.lay)
    end)
    local psP, setPS
    psP, setPS = pill(b27, "PlatformStand", function()
        local h = hum()
        if not h then return end
        st.plat = not st.plat
        h.PlatformStand = st.plat
        setPS(st.plat)
    end)
    psP.Size = UDim2.fromOffset(112, 26)
    table.insert(charHooks, function() st.lay = false; st.plat = false; setLay(false); setPS(false); setSit(false) end)

    -- 28. Custom Spinbot
    local f28 = feature(tab, "Spin", "Custom Spinbot", "Smooth rotation of your root part")
    local spin = {rpm = 10}
    featToggle(f28, "spin", function()
        loop("spin", RunService.Heartbeat, function(dt)
            local r = hrp()
            if r then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(spin.rpm * 6 * dt), 0) end
        end)
    end, function() unloop("spin") end)
    stepper(f28.Body(), 10, 1, 500, 5, function(v) spin.rpm = v end)

    -- Anti-Fling / NoFling: nobody can push, spin or fling you
    local faf = feature(tab, "Shield", "Anti-Fling", "Blocks other players from pushing, spinning or flinging you")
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
        featToggle(faf, "antifling", function()
            loop("antifling", RunService.Stepped, function()
                afStep(featureToggles.fly and featureToggles.fly.Get())
            end)
        end, function() unloop("antifling"); afRestore() end)
    end

    -- NEW: Fix / Unstick
    local fus = feature(tab, "Respawn", "Fix / Unstick", "Clears anchor, sit and platform-stand, then lifts you up")
    button(fus.Right, "Fix", UDim2.fromOffset(60, 28), function()
        local r, h = hrp(), hum()
        if not r or not h then return end
        r.Anchored = false
        h.PlatformStand = false; h.Sit = false
        r.AssemblyLinearVelocity = Vector3.zero
        r.CFrame = r.CFrame + Vector3.new(0, 6, 0)
        h:ChangeState(Enum.HumanoidStateType.GettingUp)
        if featureToggles.freeze and featureToggles.freeze.Get() then featureToggles.freeze.Off() end
        st.lay = false; st.plat = false
        setLay(false); setPS(false); setSit(false)
        toast("Character fixed", "good", 1.2)
    end, true)
end, "physics fun & safety")

------------------------------------------------------------------------
-- TAB E: Performance & Server Utilities
------------------------------------------------------------------------
-- AVATAR tab: remove accessories/hair, apply shirt, pants, accessory or hair by Roblox ID, save/load configs.
-- If the game has a Remotes.Wear remote (the same one used by the Brookhaven code above), IDs are sent
-- to the server, so other players see them. Otherwise the item is added on your own client only.
do
    local RS = game:GetService("ReplicatedStorage")
    local InsertService = game:GetService("InsertService")
    local HttpService = game:GetService("HttpService")
    local AV = {saved = {}, applied = {}, shirtTpl = nil, pantsTpl = nil, shirtOrig = nil, pantsOrig = nil,
                orig = nil, wear = {acc = {}}, conn = nil}

    -- avatar notices always show, even when the Settings "toasts" option is off
    local function avNotice(text, kind, dur)
        local prev = S.toasts
        S.toasts = true
        local ok = pcall(toast, text, kind, dur)
        S.toasts = prev
        if not ok then warn("[SILO avatar] " .. tostring(text)) end
    end

    local function avId(str)
        return tonumber(tostring(str or ""):match("%d+"))
    end

    local function avName(box)
        local n = (tostring(box.Text or ""):gsub("[^%w_%-]", ""))
        if n == "" then n = "default" end
        return n
    end

    local function avPath(name)
        return "SILO_avatar_" .. name .. ".json"
    end

    local function avWearRemote()
        local rem = RS:FindFirstChild("Remotes")
        local w = rem and rem:FindFirstChild("Wear")
        if w and (w:IsA("RemoteFunction") or w:IsA("RemoteEvent")) then return w end
        return nil
    end

    -- sends an ID to the game's Wear remote; true means the server did not refuse it
    local function avServerWear(id)
        local w = avWearRemote()
        if not w or not id or id <= 0 then return false end
        local ok, res = pcall(function()
            if w:IsA("RemoteFunction") then return w:InvokeServer(id) end
            w:FireServer(id)
            return true
        end)
        return ok and res ~= false
    end

    -- read the outfit the character is actually wearing: shirt, pants and accessory/hair IDs
    local function avReadOutfit(char)
        local out = {shirt = nil, pants = nil, acc = {}}
        local h = char and char:FindFirstChildOfClass("Humanoid")
        local ok, d = pcall(function() return h:GetAppliedDescription() end)
        if not (ok and d) then return nil end
        local sh, pa = tonumber(d.Shirt), tonumber(d.Pants)
        if sh and sh > 0 then out.shirt = sh end
        if pa and pa > 0 then out.pants = pa end
        for _, a in ipairs(d:GetAccessories(true)) do
            local id = tonumber(a.AssetId)
            if id and id > 0 then table.insert(out.acc, id) end
        end
        return out
    end

    -- remember what the character wore before the first change (Restore uses it)
    local function avSnapshot(char)
        if AV.orig then return end
        AV.orig = avReadOutfit(char) or {shirt = nil, pants = nil, acc = {}}
    end

    -- loads an asset and returns (container, item). Tries game:GetObjects first (works from an executor),
    -- then InsertService:LoadAsset; a loader that "succeeds" with an empty model no longer stops the other one.
    local function avLoad(id, want)
        local cls = (want == "shirt" and "Shirt") or (want == "pants" and "Pants") or "Accessory"
        local tries = {
            function() return game:GetObjects("rbxassetid://" .. id) end,
            function() return {InsertService:LoadAsset(id)} end,
            function() return game:GetObjects("rbxassetid://" .. id .. "?version=latest") end,
        }
        for n, try in ipairs(tries) do
            local ok, list = pcall(try)
            if not ok then
                warn("[SILO avatar] loader " .. n .. " failed for " .. id .. ": " .. tostring(list))
            elseif type(list) ~= "table" or #list == 0 then
                warn("[SILO avatar] loader " .. n .. " returned nothing for " .. id)
            end
            if ok and type(list) == "table" then
                for _, r in ipairs(list) do
                    if typeof(r) == "Instance" then
                        local item = r:IsA(cls) and r or r:FindFirstChildWhichIsA(cls, true)
                        if item then return r, item end
                    end
                end
            end
        end
        return nil, nil
    end

    local function avSetShirt(char, tpl)
        local sh = char:FindFirstChildOfClass("Shirt")
        if not sh then
            sh = Instance.new("Shirt")
            sh.Parent = char
        end
        sh.ShirtTemplate = tpl
    end

    local function avSetPants(char, tpl)
        local pt = char:FindFirstChildOfClass("Pants")
        if not pt then
            pt = Instance.new("Pants")
            pt.Parent = char
        end
        pt.PantsTemplate = tpl
    end

    -- attaches an accessory/hair: Humanoid:AddAccessory first; if it did not weld the Handle, weld it by hand
    local function avAdd(char, acc)
        local h = char and char:FindFirstChildOfClass("Humanoid")
        if not (h and acc) then return false end
        local handle = acc:FindFirstChild("Handle")
        if not (handle and handle:IsA("BasePart")) then return false end
        pcall(function() handle.Anchored = false; handle.CanCollide = false end)
        local function welded()
            return acc.Parent == char and handle.Parent == acc
                and (handle:FindFirstChild("AccessoryWeld") ~= nil or handle:FindFirstChildWhichIsA("JointInstance") ~= nil)
        end
        pcall(function() h:AddAccessory(acc) end)
        if welded() then return true end

        pcall(function() acc.Parent = char end)
        if acc.Parent ~= char then return false end
        local a1 = handle:FindFirstChildWhichIsA("Attachment")
        local p0, c0, c1
        if a1 then
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("Attachment") and d.Name == a1.Name and d.Parent and d.Parent:IsA("BasePart")
                    and not d:FindFirstAncestorWhichIsA("Accessory") then
                    p0, c0, c1 = d.Parent, d.CFrame, a1.CFrame
                    break
                end
            end
        end
        if not p0 then
            local head = char:FindFirstChild("Head")
            if not head then return false end
            p0, c0, c1 = head, CFrame.new(0, head.Size.Y / 2, 0), acc.AttachmentPoint
        end
        local okW = pcall(function()
            local w = Instance.new("Weld")
            w.Name = "AccessoryWeld"
            w.Part0, w.Part1, w.C0, w.C1 = p0, handle, c0, c1
            w.Parent = handle
        end)
        return okW
    end

    -- last resort: add the item through the character's HumanoidDescription
    local function avDescAdd(char, id, accType, layered)
        local h = char and char:FindFirstChildOfClass("Humanoid")
        if not h then return false end
        local ok = pcall(function()
            local d = h:GetAppliedDescription()
            local list = d:GetAccessories(true)
            table.insert(list, {
                AssetId = id,
                AccessoryType = accType or Enum.AccessoryType.Hat,
                IsLayered = layered and true or false,
                Order = #list + 1,
            })
            d:SetAccessories(list, true)
            h:ApplyDescription(d)
        end)
        return ok
    end

    local function avAccSet(char)
        local s = {}
        for _, c in ipairs(char:GetChildren()) do
            if c:IsA("Accessory") then s[c] = true end
        end
        return s
    end

    -- applies one accessory/hair ID. Returns ok, how ("server" / "local" / "desc" / "load" / "attach")
    local function avApplyAcc(char, id)
        -- 1) game Wear remote (visible to others); only counts if a NEW accessory actually shows up
        if avWearRemote() then
            local before = avAccSet(char)
            if avServerWear(id) then
                local t0 = os.clock()
                repeat
                    task.wait(0.15)
                    local c2 = LP.Character or char
                    for c in pairs(avAccSet(c2)) do
                        if not before[c] then
                            if not table.find(AV.wear.acc, id) then table.insert(AV.wear.acc, id) end
                            return true, "server"
                        end
                    end
                until os.clock() - t0 > 1.5
            end
        end

        -- 2) load the item and put it on yourself
        local res, acc = avLoad(id, "acc")
        warn("[SILO avatar] id " .. id .. ": loaded=" .. tostring(acc ~= nil) .. " wearRemote=" .. tostring(avWearRemote() ~= nil))
        local accType, layered
        if acc then
            pcall(function() accType = acc.AccessoryType end)
            layered = acc:FindFirstChildWhichIsA("WrapLayer", true) ~= nil
            for _, c in ipairs(char:GetChildren()) do -- replace an older copy of the same ID
                if c:IsA("Accessory") and c:GetAttribute("SILOId") == id then c:Destroy() end
            end
            local tpl = acc:Clone()
            tpl:SetAttribute("SILOId", id)
            if avAdd(char, tpl:Clone()) then
                for i = #AV.applied, 1, -1 do
                    if AV.applied[i]:GetAttribute("SILOId") == id then table.remove(AV.applied, i) end
                end
                table.insert(AV.applied, tpl)
                if not table.find(AV.wear.acc, id) then table.insert(AV.wear.acc, id) end
                pcall(function() res:Destroy() end)
                return true, "local"
            end
            warn("[SILO avatar] id " .. id .. ": could not attach (no Handle or AddAccessory blocked)")
            pcall(function() res:Destroy() end)
        end

        -- 3) avatar description fallback
        if avDescAdd(char, id, accType or Enum.AccessoryType.Hat, layered) then
            if not table.find(AV.wear.acc, id) then table.insert(AV.wear.acc, id) end
            return true, "desc"
        end
        return false, acc and "attach" or "load"
    end

    local function avParseHex(str)
        local t = tostring(str or ""):gsub("#", "")
        if #t ~= 6 or not t:match("^%x+$") then return nil end
        return Color3.fromRGB(tonumber(t:sub(1, 2), 16), tonumber(t:sub(3, 4), 16), tonumber(t:sub(5, 6), 16))
    end

    local function avColorHex(c)
        return string.format("%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
    end

    local function avSkinRemote()
        local rem = RS:FindFirstChild("Remotes")
        local r = rem and rem:FindFirstChild("ChangeBodyColor")
        if r and (r:IsA("RemoteFunction") or r:IsA("RemoteEvent")) then return r end
        return nil
    end

    local function avCurrentSkinHex(char)
        local bc = char and char:FindFirstChildOfClass("BodyColors")
        return bc and avColorHex(bc.HeadColor3) or nil
    end

    -- game has ChangeBodyColor: the server sets it (BrickColor name, like the Brookhaven code); otherwise local only
    local function avSetSkin(char, c)
        local r = avSkinRemote()
        if r then
            local name = BrickColor.new(c).Name
            if r:IsA("RemoteFunction") then
                pcall(function() r:InvokeServer(name) end)
            else
                pcall(function() r:FireServer(name) end)
            end
            return true
        end
        if not char then return false end
        local bc = char:FindFirstChildOfClass("BodyColors")
        if not bc then
            bc = Instance.new("BodyColors")
            bc.Parent = char
        end
        bc.HeadColor3 = c
        bc.TorsoColor3 = c
        bc.LeftArmColor3 = c
        bc.RightArmColor3 = c
        bc.LeftLegColor3 = c
        bc.RightLegColor3 = c
        return true
    end

    local function avApplySkin(hex, quiet)
        local function say(t, k, d) if not quiet then avNotice(t, k, d) end end
        local c = avParseHex(hex)
        if not c then say("Enter a color like #C68642", "bad", 2.5) return false end
        local char = LP.Character
        if not char then say("No character yet", "bad", 2) return false end
        if AV.skinOrig == nil then AV.skinOrig = avCurrentSkinHex(char) or false end
        if not avSetSkin(char, c) then say("Could not change skin color", "bad", 2.5) return false end
        AV.skin = avColorHex(c)
        say(avSkinRemote() and "Skin sent to the server" or "Skin changed (local only)", "good", 2)
        return true
    end

    local function avStrip(char)
        avSnapshot(char)
        local n = 0
        for _, c in ipairs(char:GetChildren()) do
            if c:IsA("Accessory") then
                table.insert(AV.saved, c:Clone())
                c:Destroy()
                n += 1
            end
        end
        AV.applied = {}
        AV.wear.acc = {}
        return n
    end

    local function avRestore(char)
        local n = 0
        if char and AV.orig and avWearRemote() then
            if AV.orig.shirt then avServerWear(AV.orig.shirt) task.wait(0.2) end
            if AV.orig.pants then avServerWear(AV.orig.pants) task.wait(0.2) end
            for _, id in ipairs(AV.orig.acc) do
                avServerWear(id)
                task.wait(0.2)
                n += 1
            end
        end
        if char then
            for _, c in ipairs(AV.saved) do
                if avAdd(char, c:Clone()) then n += 1 end
            end
            if AV.shirtOrig then avSetShirt(char, AV.shirtOrig)
            elseif AV.shirtOrig == false then
                local sh = char:FindFirstChildOfClass("Shirt")
                if sh then sh:Destroy() end
            end
            if AV.pantsOrig then avSetPants(char, AV.pantsOrig)
            elseif AV.pantsOrig == false then
                local pt = char:FindFirstChildOfClass("Pants")
                if pt then pt:Destroy() end
            end
        end
        if char and AV.skinOrig then
            local c = avParseHex(AV.skinOrig)
            if c then avSetSkin(char, c) end
        end
        AV.skin, AV.skinOrig = nil, nil
        AV.saved = {}
        AV.orig = nil
        AV.wear = {acc = {}}
        AV.applied = {}
        AV.shirtOrig, AV.shirtTpl = nil, nil
        AV.pantsOrig, AV.pantsTpl = nil, nil
        return n
    end

    -- returns true when the item was applied; quiet = no toasts (used by Load config)
    local function avApply(id, want, quiet)
        local function say(t, k, d) if not quiet then avNotice(t, k, d) end end
        local char = LP.Character
        if not char then say("No character yet", "bad", 2) return false end
        if not id then say("Enter a valid ID or link", "bad", 2) return false end
        avSnapshot(char)

        if want == "acc" then
            local okA, how = avApplyAcc(char, id)
            AV.lastHow = okA and how or nil
            if okA then
                if how == "server" then say("Applied - EVERYONE can see it (sent to the server)", "good", 3)
                else say("Applied - only YOU can see it (this game has no way to share it)", "good", 3.5) end
            elseif how == "load" then
                say("Could not load ID " .. id .. " (not an accessory/hair, or it cannot be loaded here)", "bad", 3)
            else
                say("Loaded ID " .. id .. " but could not attach it", "bad", 3)
            end
            return okA
        end

        -- game has a Wear remote: the server applies it, so everyone can see it
        if avWearRemote() then
            if not avServerWear(id) then say("The server refused ID " .. id, "bad", 2.5) return false end
            if want == "shirt" then AV.wear.shirt = id
            elseif want == "pants" then AV.wear.pants = id
            else table.insert(AV.wear.acc, id) end
            say("Sent to the server (others can see it)", "good", 2)
            return true
        end

        -- no Wear remote: local only (visible to you)
        local res = avLoad(id, want)
        if not res then say("Could not load ID " .. id, "bad", 2.5) return false end
        local shirt = res:IsA("Shirt") and res or res:FindFirstChildWhichIsA("Shirt", true)
        local pants = res:IsA("Pants") and res or res:FindFirstChildWhichIsA("Pants", true)
        local acc = nil
        local done = false

        if want == "shirt" and shirt then
            if AV.shirtOrig == nil then
                local old = char:FindFirstChildOfClass("Shirt")
                AV.shirtOrig = old and old.ShirtTemplate or false
            end
            avSetShirt(char, shirt.ShirtTemplate)
            AV.shirtTpl = shirt.ShirtTemplate
            AV.wear.shirt = id
            done = true
        elseif want == "pants" and pants then
            if AV.pantsOrig == nil then
                local old = char:FindFirstChildOfClass("Pants")
                AV.pantsOrig = old and old.PantsTemplate or false
            end
            avSetPants(char, pants.PantsTemplate)
            AV.pantsTpl = pants.PantsTemplate
            AV.wear.pants = id
            done = true
        elseif want == "acc" and acc then
            local tpl = acc:Clone()
            if avAdd(char, tpl:Clone()) then
                table.insert(AV.applied, tpl)
                table.insert(AV.wear.acc, id)
                done = true
            end
        end

        pcall(function() res:Destroy() end)
        if done then
            say("Applied (local only: this game has no Wear remote)", "good", 2.5)
        elseif want == "shirt" then
            say("No shirt found in that ID", "bad", 2.5)
        elseif want == "pants" then
            say("No pants found in that ID", "bad", 2.5)
        else
            say("No accessory or hair found in that ID", "bad", 2.5)
        end
        return done
    end

    local function avReapply(char)
        if not char:WaitForChild("Humanoid", 5) then return end
        task.wait(1) -- let the new character finish loading
        if AV.skin then
            local c = avParseHex(AV.skin)
            if c then avSetSkin(char, c) end
        end
        if avWearRemote() then
            if AV.wear.shirt then avServerWear(AV.wear.shirt) task.wait(0.3) end
            if AV.wear.pants then avServerWear(AV.wear.pants) task.wait(0.3) end
            for _, id in ipairs(AV.wear.acc) do
                avServerWear(id)
                task.wait(0.3)
            end
        else
            if AV.shirtTpl then avSetShirt(char, AV.shirtTpl) end
            if AV.pantsTpl then avSetPants(char, AV.pantsTpl) end
            for _, tpl in ipairs(AV.applied) do avAdd(char, tpl:Clone()) end
        end
    end

    local function avSaveConfig(name)
        local char = LP.Character
        if not char then avNotice("No character yet", "bad", 2) return end
        if not writefile then avNotice("File saving not supported here", "bad", 2.5) return end
        local out = avReadOutfit(char)
        if not out then avNotice("Could not read your outfit", "bad", 2.5) return end
        out.skin = avCurrentSkinHex(char)
        for _, id in ipairs(AV.wear.acc) do
            if not table.find(out.acc, id) then table.insert(out.acc, id) end
        end
        local okE, json = pcall(function() return HttpService:JSONEncode(out) end)
        if not okE then avNotice("Could not encode the outfit", "bad", 2.5) return end
        local okW = pcall(writefile, avPath(name), json)
        if okW then
            avNotice("Saved '" .. name .. "' (" .. #out.acc .. " accessories)", "good", 2)
        else
            avNotice("Could not write the config file", "bad", 2.5)
        end
    end

    local function avLoadConfig(name)
        if not (isfile and readfile and isfile(avPath(name))) then
            avNotice("No saved config named '" .. name .. "'", "bad", 2.5)
            return
        end
        local okR, data = pcall(function() return HttpService:JSONDecode(readfile(avPath(name))) end)
        if not okR or type(data) ~= "table" then avNotice("Config file is damaged", "bad", 2.5) return end
        avNotice("Loading '" .. name .. "'...", "good", 1.5)
        task.spawn(function()
            local n, total = 0, 0
            local function go(id, kind)
                id = tonumber(id)
                if not id or id <= 0 then return end
                total += 1
                if avApply(id, kind, true) then n += 1 end
                task.wait(0.3)
            end
            go(data.shirt, "shirt")
            go(data.pants, "pants")
            if type(data.skin) == "string" then
                total += 1
                if avApplySkin(data.skin, true) then n += 1 end
                task.wait(0.3)
            end
            if type(data.acc) == "table" then
                for _, id in ipairs(data.acc) do go(id, "acc") end
            end
            avNotice("Loaded " .. n .. " of " .. total .. " items", (total > 0 and n == total) and "good" or "bad", 2.5)
        end)
    end

    addHubTab("Outfit", "Palette", function(tab)
        local fr = feature(tab, "Palette", "Remove Accessories & Hair", "Takes off every accessory and hair on your character")
        button(fr.Right, "Remove", UDim2.fromOffset(74, 28), function()
            local char = LP.Character
            if not char then avNotice("No character yet", "bad", 2) return end
            local n = avStrip(char)
            avNotice("Removed " .. n .. " item(s) on your screen", "good", 1.5)
        end, true)
        button(fr.Right, "Restore", UDim2.fromOffset(74, 28), function()
            local n = avRestore(LP.Character)
            avNotice("Restored (" .. n .. " item(s))", "good", 1.5)
        end)

        local fs = feature(tab, "Palette", "Shirt by Roblox ID", "Paste a shirt ID or catalog link, then Apply")
        local sBox = textbox(fs.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Shirt ID or link"})
        button(fs.Right, "Apply", UDim2.fromOffset(74, 28), function()
            avApply(avId(sBox.Text), "shirt")
        end, true)

        local fp = feature(tab, "Palette", "Pants by Roblox ID", "Paste a pants ID or catalog link, then Apply")
        local pBox = textbox(fp.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Pants ID or link"})
        button(fp.Right, "Apply", UDim2.fromOffset(74, 28), function()
            avApply(avId(pBox.Text), "pants")
        end, true)

        local fa = feature(tab, "Palette", "Accessories / Hair (4 slots)", "Fill up to 4 accessory or hair IDs, then Apply All")
        local slots = {}
        for i = 1, 4 do
            slots[i] = textbox(fa.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Slot " .. i .. ": accessory or hair ID or link"})
        end
        button(fa.Right, "Apply All", UDim2.fromOffset(80, 28), function()
            if AV.busy then avNotice("Still applying, one moment...", "bad", 1.5) return end
            local ids, seen = {}, {}
            for i, b in ipairs(slots) do
                local txt = tostring(b.Text or "")
                local id = avId(txt)
                if txt:match("%S") and not id then
                    avNotice("Slot " .. i .. ": enter a valid ID or link", "bad", 2.5)
                    return
                end
                if id and not seen[id] then
                    seen[id] = true
                    table.insert(ids, id)
                end
            end
            if #ids == 0 then avNotice("Enter at least one ID", "bad", 2) return end
            AV.busy = true
            task.spawn(function()
                local okN, failed, shared, mine = 0, {}, 0, 0
                pcall(function()
                    for _, id in ipairs(ids) do
                        if avApply(id, "acc", true) then
                            okN += 1
                            if AV.lastHow == "server" then shared += 1 else mine += 1 end
                        else
                            table.insert(failed, tostring(id))
                        end
                        task.wait(0.25)
                    end
                end)
                AV.busy = false
                if #failed == 0 then
                    local vis = (mine == 0 and "EVERYONE can see them")
                        or (shared == 0 and "only YOU can see them")
                        or (shared .. " visible to everyone, " .. mine .. " only to you")
                    avNotice("Applied " .. okN .. " of " .. #ids .. " - " .. vis, "good", 4)
                else
                    avNotice("Applied " .. okN .. " of " .. #ids .. " (failed: " .. table.concat(failed, ", ") .. ")", "bad", 4)
                end
            end)
        end, true)
        button(fa.Right, "Clear", UDim2.fromOffset(60, 28), function()
            for _, b in ipairs(slots) do b.Text = "" end
        end)

        local fc = feature(tab, "Palette", "Save / Load Avatar", "Saves your current shirt, pants and accessories/hair to a named config")
        local cBox = textbox(fc.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Config name (blank = default)"})
        button(fc.Right, "Save", UDim2.fromOffset(60, 28), function()
            avSaveConfig(avName(cBox))
        end, true)
        button(fc.Right, "Load", UDim2.fromOffset(60, 28), function()
            avLoadConfig(avName(cBox))
        end)

        local fsk = feature(tab, "Palette", "Skin Color", "Paste a hex color like #C68642, then Apply (Restore undoes it)")
        local kBox = textbox(fsk.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "#RRGGBB"})
        button(fsk.Right, "Apply", UDim2.fromOffset(74, 28), function()
            avApplySkin(kBox.Text, false)
        end, true)

        local fk = feature(tab, "Palette", "Keep Look on Respawn", "Re-applies your items after you respawn")
        featToggle(fk, "av_keep", function()
            AV.conn = LP.CharacterAdded:Connect(function(c) task.spawn(avReapply, c) end)
        end, function()
            if AV.conn then AV.conn:Disconnect(); AV.conn = nil end
        end)
    end, "avatar editor")
end

addHubTab("Server", "Globe", function(tab)
    -- 29. Rejoin
    local f29 = feature(tab, "Rejoin", "Rejoin Server", "Rejoin this exact server (new one if you are alone)")
    button(f29.Right, "Rejoin", UDim2.fromOffset(70, 28), function()
        toast("Rejoining...")
        if #Players:GetPlayers() <= 1 then
            LP:Kick("\nSILO: Rejoining...")
            task.wait()
            TeleportService:Teleport(game.PlaceId, LP)
        else
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
        end
    end, true)

    -- 30. Server Hop
    local f30 = feature(tab, "Hop", "Server Hop", "Random or lowest-population server")
    local function hop(lowest)
        toast("Searching servers...")
        local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100"):format(game.PlaceId, lowest and "Asc" or "Desc")
        local body = httpGet(url)
        if not body then toast("Server list request failed", "bad") return end
        local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok or type(data) ~= "table" or not data.data then toast("Unexpected server response", "bad") return end
        local c = {}
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers then table.insert(c, s) end
        end
        if #c == 0 then toast("No suitable server found", "bad") return end
        local pick
        if lowest then
            table.sort(c, function(a, b) return a.playing < b.playing end)
            pick = c[1]
        else
            pick = c[math.random(#c)]
        end
        toast("Joining server (" .. pick.playing .. " players)", "good")
        TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, LP)
    end
    local b30 = f30.Body()
    button(b30, "Hop Random", UDim2.fromOffset(110, 28), function() hop(false) end, true)
    button(b30, "Lowest Server", UDim2.fromOffset(110, 28), function() hop(true) end)

    -- NEW: Server Finder (filters: low population / best ping / random)
    local function fetchServers(order, pages)
        local out, cursor = {}, nil
        for _ = 1, pages do
            local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100"):format(game.PlaceId, order)
            if cursor then url = url .. "&cursor=" .. HttpService:UrlEncode(cursor) end
            local body = httpGet(url)
            if not body then break end
            local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
            if not ok or type(data) ~= "table" or not data.data then break end
            for _, s in ipairs(data.data) do table.insert(out, s) end
            cursor = data.nextPageCursor
            if not cursor then break end
        end
        return out
    end
    local function joinServer(s)
        toast("Joining server (" .. s.playing .. " players)", "good", 2)
        TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
    end

    local fsf = feature(tab, "Hop", "Server Finder", "Filter by players or ping, then pick a server")
    local sfb = fsf.Body()
    local sfState = {mode = "Low pop", minP = 1, maxP = 100}
    local modePills = {}
    for _, m in ipairs({"Low pop", "Best ping", "Random"}) do
        local _, setP = pill(sfb, m, function()
            sfState.mode = m
            for k, st in pairs(modePills) do st(k == m) end
        end)
        modePills[m] = setP
    end
    modePills["Low pop"](true)
    label(sfb, "Players", 11, "sub", false, {Size = UDim2.fromOffset(48, 26)})
    stepper(sfb, 1, 0, 100, 1, function(v) sfState.minP = v end)
    label(sfb, "to", 11, "sub", false, {Size = UDim2.fromOffset(16, 26), TextXAlignment = Enum.TextXAlignment.Center})
    stepper(sfb, 100, 1, 200, 1, function(v) sfState.maxP = v end)

    local sfResults = New("Frame", {Parent = sfb, BackgroundTransparency = 1, Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 100})
    list(sfResults, 3)
    local function findServers()
        local pool = fetchServers(sfState.mode == "Low pop" and "Asc" or "Desc", 3)
        if #pool == 0 then toast("Server list request failed", "bad") return nil end
        local c = {}
        for _, s in ipairs(pool) do
            if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers
                and s.playing >= sfState.minP and s.playing <= sfState.maxP then
                table.insert(c, s)
            end
        end
        if sfState.mode == "Low pop" then
            table.sort(c, function(a, b) return a.playing < b.playing end)
        elseif sfState.mode == "Best ping" then
            table.sort(c, function(a, b) return (a.ping or 1e9) < (b.ping or 1e9) end)
        else
            for i = #c, 2, -1 do local j = math.random(i); c[i], c[j] = c[j], c[i] end
        end
        return c
    end
    local function showResults(c)
        for _, ch in ipairs(sfResults:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
        if #c == 0 then toast("No server matches those filters", "bad") return end
        for i = 1, math.min(8, #c) do
            local s = c[i]
            local row = New("Frame", {Parent = sfResults, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i})
            local pingTxt = s.ping and (math.floor(s.ping) .. " ms") or "ping n/a"
            label(row, ("%d/%d players  |  %s"):format(s.playing, s.maxPlayers, pingTxt), 11, "text", false,
                {Size = UDim2.new(1, -64, 1, 0), Position = UDim2.fromOffset(2, 0)})
            local jb = button(row, "Join", UDim2.fromOffset(56, 24), function() joinServer(s) end, true)
            jb.AnchorPoint = Vector2.new(1, 0.5); jb.Position = UDim2.fromScale(1, 0.5)
        end
        toast(#c .. " servers found", "good", 1.5)
    end
    button(sfb, "Find Servers", UDim2.fromOffset(110, 28), function()
        toast("Searching servers...")
        local c = findServers()
        if c then showResults(c) end
    end, true)
    button(sfb, "Join Best Match", UDim2.fromOffset(120, 28), function()
        toast("Searching servers...")
        local c = findServers()
        if c and #c > 0 then joinServer(c[1]) elseif c then toast("No server matches those filters", "bad") end
    end)

    -- NEW: Private-Server Finder
    -- Roblox only lists PUBLIC servers without a login cookie, so this finds near-empty public servers
    -- (the closest thing to a private one) and can also join any server by Job ID.
    local fpv = feature(tab, "Key", "Private-Server Finder", "Near-empty servers + join by Job ID")
    local pvb = fpv.Body()
    local pvMax = 3
    label(pvb, "Max players", 11, "sub", false, {Size = UDim2.fromOffset(72, 26)})
    stepper(pvb, 3, 1, 15, 1, function(v) pvMax = v end)
    button(pvb, "Find Quiet Server", UDim2.fromOffset(130, 28), function()
        toast("Searching quiet servers...")
        local pool = fetchServers("Asc", 5)
        if #pool == 0 then toast("Server list request failed", "bad") return end
        local best
        for _, s in ipairs(pool) do
            if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing >= 1 and s.playing <= pvMax and s.playing < s.maxPlayers then
                if not best or s.playing < best.playing then best = s end
            end
        end
        if best then joinServer(best) else toast("No server with " .. pvMax .. " or fewer players", "bad") end
    end, true)
    local jobBox = textbox(pvb, "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Paste a server Job ID"})
    button(pvb, "Join Job ID", UDim2.fromOffset(100, 28), function()
        local id = jobBox.Text:gsub("%s", "")
        if #id < 10 then toast("Enter a valid Job ID", "bad") return end
        toast("Joining server...", "good", 1.5)
        TeleportService:TeleportToPlaceInstance(game.PlaceId, id, LP)
    end, true)
    button(pvb, "Copy My Job ID", UDim2.fromOffset(120, 28), function()
        if clipboardSet(game.JobId) then toast("Job ID copied", "good", 1.5) else toast("Clipboard not supported", "bad") end
    end)

    -- 31. FPS Booster
    local f31 = feature(tab, "Potato", "FPS Booster (Potato Mode)", "One-way: strips effects and textures")
    button(f31.Right, "Boost", UDim2.fromOffset(70, 28), function()
        toast("Optimizing...")
        pcall(function() Lighting.GlobalShadows = false end)
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        local chars = {}
        for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(chars, p.Character) end end
        local function inChar(d) for _, c in ipairs(chars) do if d:IsDescendantOf(c) then return true end end return false end
        local n = 0
        for i, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") then
                d:Destroy(); n += 1
            elseif (d:IsA("Decal") or d:IsA("Texture")) and not inChar(d) then
                d:Destroy(); n += 1
            elseif d:IsA("BasePart") and not d:IsA("Terrain") then
                d.Material = Enum.Material.SmoothPlastic
            end
            if i % 400 == 0 then task.wait() end
        end
        toast("FPS Booster done (" .. n .. " effects removed)", "good")
    end, true)

    -- 32. Anti-Staff / Mod Detector
    local f32 = feature(tab, "Shield", "Anti-Staff / Mod Detector", "Alerts when group rank >= 200 joins")
    local stopSt, alerted = nil, {}
    local function checkStaff(p)
        if alerted[p] then return end
        task.spawn(function()
            local ok, rank = pcall(function() return p:GetRankInGroup(game.CreatorId) end)
            if ok and rank and rank >= 200 then
                alerted[p] = true
                toast("STAFF DETECTED: " .. p.DisplayName .. " (@" .. p.Name .. ") - rank " .. rank, "bad", 8)
            end
        end)
    end
    featToggle(f32, "antistaff", function()
        stopSt = perPlayer("antistaff", checkStaff, function(p) alerted[p] = nil end)
        loops.antistaff_join = Players.PlayerAdded:Connect(checkStaff)
        for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then checkStaff(p) end end
    end, function()
        unloop("antistaff_join")
        if stopSt then stopSt() stopSt = nil end
        table.clear(alerted)
    end)

    -- NEW: Join / Leave Alerts
    local fja = feature(tab, "Bell", "Join / Leave Alerts", "Popup when players join or leave")
    featToggle(fja, "joinalerts", function()
        loops.ja_add = Players.PlayerAdded:Connect(function(p) toast(p.DisplayName .. " joined", "good", 3) end)
        loops.ja_rem = Players.PlayerRemoving:Connect(function(p) toast(p.DisplayName .. " left", nil, 3) end)
    end, function() unloop("ja_add"); unloop("ja_rem") end)

    -- NEW: Auto-Rejoin
    local far = feature(tab, "Rejoin", "Auto-Rejoin", "Rejoin automatically if you get disconnected")
    featToggle(far, "autorejoin", function()
        loops.autorejoin = game:GetService("GuiService").ErrorMessageChanged:Connect(function(msg)
            if msg and msg ~= "" then
                task.wait(2)
                pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
                task.wait(5)
                pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
            end
        end)
    end, function() unloop("autorejoin") end)

    -- NEW: Copy Join Script
    local fjs = feature(tab, "Copy", "Copy Join Script", "Copies a snippet that rejoins this exact server")
    button(fjs.Right, "Copy", UDim2.fromOffset(60, 28), function()
        local code = string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game.Players.LocalPlayer)', game.PlaceId, game.JobId)
        if clipboardSet(code) then toast("Join script copied", "good", 1.5) else toast("Clipboard not supported", "bad") end
    end, true)
end, "rejoin, hop & alerts")

------------------------------------------------------------------------
-- TAB F: Utility (new)
------------------------------------------------------------------------
addHubTab("Utility", "Tools", function(tab)
    local function clip(txt)
        local c = setclipboard or toclipboard or (Clipboard and Clipboard.set)
        if c and txt then pcall(c, txt) toast("Copied to clipboard", "good", 1.5) else toast("Clipboard not supported", "bad") end
    end

    -- Keybinds: floating squircle panel with the features you pick, plus a "+" to customize them
    local fkb = feature(tab, "Keyboard", "Keybinds", "Floating quick panel - tap + to pick features and keys")
    local kbd = {on = false, shown = {fly = true, noclip = true, infjump = true, fullbright = true}, keys = {}, last = 0, paints = {}, min = false}
    local KBFILE = "SILO_keybinds.json"
    if isfile and readfile and isfile(KBFILE) then
        pcall(function()
            local d = HttpService:JSONDecode(readfile(KBFILE))
            if type(d.shown) == "table" then
                kbd.shown = {}
                for _, k in ipairs(d.shown) do kbd.shown[k] = true end
            end
            if type(d.keys) == "table" then
                for k, n in pairs(d.keys) do
                    local ok, kc = pcall(function() return Enum.KeyCode[n] end)
                    if ok and kc then kbd.keys[k] = kc end
                end
            end
        end)
    end
    local function kbSave()
        if not writefile then return end
        local sh, ks = {}, {}
        for k in pairs(kbd.shown) do table.insert(sh, k) end
        for k, kc in pairs(kbd.keys) do ks[k] = kc.Name end
        pcall(function() writefile(KBFILE, HttpService:JSONEncode({shown = sh, keys = ks})) end)
    end
    local function kbTitle(k) local t = featureToggles[k] return (t and t.Title) or k end
    local function kbSorted(src)
        local out = {}
        for k in pairs(src) do if featureToggles[k] and k ~= "keybinds" then table.insert(out, k) end end
        table.sort(out, function(a, b) return kbTitle(a):lower() < kbTitle(b):lower() end)
        return out
    end

    local NSK = NumberSequenceKeypoint.new
    local KBW = 178
    local function styled(f, r, strokeThk)
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0, r)})
        local st = New("UIStroke", {Parent = f, Thickness = strokeThk or 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        style(st, function() st.Color = T.stroke; st.Transparency = 0.4 end)
        return st
    end

    -- soft accent glow that sits behind the panels
    local function makeGlow()
        return New("ImageLabel", {Parent = gui, BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450), AnchorPoint = Vector2.new(0.5, 0.5), ImageTransparency = 0.6, Visible = false, ZIndex = 15})
    end
    local pGlow, kGlow = makeGlow(), makeGlow()
    style(pGlow, function() pGlow.ImageColor3 = Accent end)
    style(kGlow, function() kGlow.ImageColor3 = Accent end)

    local panel = New("Frame", {Name = "SiloKeybinds", Parent = gui, Position = UDim2.new(0, 84, 0.3, 0), Size = UDim2.fromOffset(KBW, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Visible = false, ZIndex = 16})
    local pGrad = New("UIGradient", {Parent = panel, Rotation = 60})
    style(panel, function()
        panel.BackgroundColor3 = WHITE
        pGrad.Color = ColorSequence.new(T.card:Lerp(Accent, 0.07), T.panel:Lerp(T.bg, 0.5))
        panel.BackgroundTransparency = 0.04
    end)
    local pStroke = styled(panel, 22, 1.6)
    pad(panel, 8); list(panel, 6, nil, Enum.HorizontalAlignment.Center)

    -- header: icon, title, live count, minimise + close, animated shine, drag handle
    local kh = New("Frame", {Parent = panel, Size = UDim2.new(1, 0, 0, 32), BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = 0})
    New("UICorner", {Parent = kh, CornerRadius = UDim.new(0, 16)})
    style(kh, function() kh.BackgroundColor3 = Accent; kh.BackgroundTransparency = 0.78 end)
    local shine = New("Frame", {Parent = kh, BackgroundColor3 = WHITE, BackgroundTransparency = 0, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.new(0, 36, 1.8, 0), Rotation = 20, Position = UDim2.new(-0.3, 0, 0.5, 0)})
    New("UIGradient", {Parent = shine, Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.82), NSK(1, 1)})})
    drawIcon(kh, "Keyboard", 15, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0)})
    label(kh, "Keybinds", 12, "text", true, {Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -92, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
    local cntL = label(kh, "", 9, "sub", false, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -56, 0.5, 0), Size = UDim2.fromOffset(18, 14), TextXAlignment = Enum.TextXAlignment.Right})
    draggable(kh, panel)
    local minBtn = iconButton(kh, "Minus", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0)})
    local maxBtn = iconButton(kh, "Resize", UDim2.fromOffset(22, 22), nil, false, 11, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0), Visible = false})
    local closeBtn = iconButton(kh, "Close", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0)})

    local rowsF = New("Frame", {Parent = panel, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1})
    list(rowsF, 4)

    local function kbRebuild()
        for _, c in ipairs(rowsF:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
        kbd.paints = {}
        local ks = kbSorted(kbd.shown)
        cntL.Text = tostring(#ks)
        if #ks == 0 then
            label(rowsF, "Tap + to add features", 10, "sub", false, {Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 1})
        end
        for i, k in ipairs(ks) do
            local tg = featureToggles[k]
            local r = New("TextButton", {Parent = rowsF, Size = UDim2.new(1, 0, 0, 28), Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = i, ClipsDescendants = true})
            New("UICorner", {Parent = r, CornerRadius = UDim.new(0, 12)})
            local rs = New("UIStroke", {Parent = r, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
            local bar = New("Frame", {Parent = r, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 6), Size = UDim2.fromOffset(3, 16)})
            New("UICorner", {Parent = bar, CornerRadius = UDim.new(1, 0)})
            local nameL = New("TextLabel", {Parent = r, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -56, 1, 0), Text = kbTitle(k),
                TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
            local cap = New("Frame", {Parent = r, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(40, 18), BorderSizePixel = 0})
            New("UICorner", {Parent = cap, CornerRadius = UDim.new(0, 7)})
            local cs = New("UIStroke", {Parent = cap, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
            local keyL = New("TextLabel", {Parent = cap, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = kbd.keys[k] and kbd.keys[k].Name or "-", TextSize = 9,
                TextTruncate = Enum.TextTruncate.AtEnd})
            local hover = false
            local function paint()
                local on = tg.Get()
                tw(r, {BackgroundColor3 = on and Accent or T.input, BackgroundTransparency = on and 0.12 or (hover and 0.05 or 0.25)}, 0.15)
                rs.Color = on and Accent or T.stroke; rs.Transparency = on and 0.1 or 0.55
                bar.BackgroundColor3 = on and WHITE or Accent; bar.BackgroundTransparency = on and 0.1 or 0.5
                nameL.TextColor3 = on and WHITE or T.text
                cap.BackgroundColor3 = on and WHITE or T.bg; cap.BackgroundTransparency = on and 0.8 or 0.2
                cs.Color = on and WHITE or T.stroke; cs.Transparency = on and 0.5 or 0.4
                keyL.TextColor3 = on and WHITE or T.sub
                nameL.Font = fontB(); keyL.Font = fontB()
            end
            style(r, paint)
            kbd.paints[k] = paint
            r.MouseEnter:Connect(function() hover = true; paint() end)
            r.MouseLeave:Connect(function() hover = false; paint() end)
            r.MouseButton1Click:Connect(function() tg.Set(not tg.Get()); paint() end)
        end
    end

    -- "+" button (customize)
    local addB = New("TextButton", {Parent = panel, Size = UDim2.new(1, 0, 0, 28), Text = "+", TextSize = 20, BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = 2})
    New("UICorner", {Parent = addB, CornerRadius = UDim.new(0, 14)})
    style(addB, function() addB.BackgroundColor3 = Accent; addB.TextColor3 = WHITE; addB.Font = fontB() end)
    addB.MouseEnter:Connect(function() tw(addB, {BackgroundTransparency = 0.25}, 0.12) end)
    addB.MouseLeave:Connect(function() tw(addB, {BackgroundTransparency = 0}, 0.12) end)

    -- customize window (same look, close button)
    local picker, pickBuild
    picker = New("Frame", {Name = "SiloKeybindPicker", Parent = gui, Position = UDim2.new(0, 84 + KBW + 10, 0.3, 0), Size = UDim2.fromOffset(272, 284), BorderSizePixel = 0, Visible = false, ZIndex = 17})
    local kGrad = New("UIGradient", {Parent = picker, Rotation = 60})
    style(picker, function()
        picker.BackgroundColor3 = WHITE
        kGrad.Color = ColorSequence.new(T.card:Lerp(Accent, 0.07), T.panel:Lerp(T.bg, 0.5))
        picker.BackgroundTransparency = 0.03
    end)
    local kStroke = styled(picker, 20, 1.6)
    pad(picker, 8)
    local pHead = New("Frame", {Parent = picker, Size = UDim2.new(1, 0, 0, 36), BorderSizePixel = 0})
    New("UICorner", {Parent = pHead, CornerRadius = UDim.new(0, 14)})
    style(pHead, function() pHead.BackgroundColor3 = Accent; pHead.BackgroundTransparency = 0.78 end)
    label(pHead, "Customize Keybinds", 12, "text", true, {Position = UDim2.fromOffset(12, 3), Size = UDim2.new(1, -44, 0, 16)})
    label(pHead, "Toggle = show on panel  |  tap a key to bind (Esc clears)", 8, "sub", false, {Position = UDim2.fromOffset(12, 20), Size = UDim2.new(1, -44, 0, 12)})
    iconButton(pHead, "Close", UDim2.fromOffset(22, 22), function() picker.Visible = false; kGlow.Visible = false end, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0)})
    draggable(pHead, picker)
    local pScroll = New("ScrollingFrame", {Parent = picker, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 1, -42),
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y})
    list(pScroll, 4)
    pickBuild = function()
        for _, c in ipairs(pScroll:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
        for i, k in ipairs(kbSorted(featureToggles)) do
            local r = New("Frame", {Parent = pScroll, Size = UDim2.new(1, -6, 0, 30), BorderSizePixel = 0, LayoutOrder = i})
            New("UICorner", {Parent = r, CornerRadius = UDim.new(0, 10)})
            paintBG(r, "input")
            list(r, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center); pad(r, 4)
            local tg = toggle(r, kbd.shown[k] == true, function(v)
                kbd.shown[k] = v or nil
                kbSave(); kbRebuild()
            end)
            tg.Frame.LayoutOrder = 1
            label(r, kbTitle(k), 11, "text", true, {Size = UDim2.fromOffset(102, 22), LayoutOrder = 2})
            local kb2
            kb2 = button(r, kbd.keys[k] and kbd.keys[k].Name or "none", UDim2.fromOffset(70, 22), function()
                kb2.Text = "Press key..."
                S.binding = function(kc)
                    kbd.last = os.clock()
                    if kc == Enum.KeyCode.Escape then kbd.keys[k] = nil
                    elseif kc ~= Enum.KeyCode.Unknown then kbd.keys[k] = kc end
                    kb2.Text = kbd.keys[k] and kbd.keys[k].Name or "none"
                    kbSave(); kbRebuild()
                end
            end, false, {LayoutOrder = 3})
            kb2.TextSize = 10
        end
    end
    addB.MouseButton1Click:Connect(function()
        local pp = panel.Position
        picker.Position = UDim2.new(pp.X.Scale, pp.X.Offset + KBW + 10, pp.Y.Scale, pp.Y.Offset)
        picker.Visible = not picker.Visible
        if picker.Visible then pickBuild() end
    end)

    -- minimise / restore / close
    local function setMin(v)
        kbd.min = v
        rowsF.Visible = not v; addB.Visible = not v
        minBtn.Visible = not v; maxBtn.Visible = v
        if v then picker.Visible = false; kGlow.Visible = false end
    end
    minBtn.MouseButton1Click:Connect(function() setMin(true) end)
    maxBtn.MouseButton1Click:Connect(function() setMin(false) end)
    closeBtn.MouseButton1Click:Connect(function()
        if offs.keybinds then offs.keybinds() end
        toast("Keybinds panel closed", "good", 1.2)
    end)

    connect(UIS.InputBegan, function(i, gp)
        if gp or not kbd.on or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if S.binding or os.clock() - kbd.last < 0.2 then return end
        for k, kc in pairs(kbd.keys) do
            local tg = featureToggles[k]
            if kc == i.KeyCode and tg then tg.Set(not tg.Get()) end
        end
    end)

    featToggle(fkb, "keybinds", function()
        kbd.on = true
        setMin(false)
        panel.Visible = true; pGlow.Visible = true
        kbRebuild()
        local acc = 0
        loop("kbpaint", RunService.Heartbeat, function(dt)
            acc += dt
            if acc < 0.25 then return end
            acc = 0
            for _, fn in pairs(kbd.paints) do fn() end
        end)
        loop("kbfx", RunService.Heartbeat, function()
            local t = os.clock()
            local a = 0.5 + 0.5 * math.sin(t * 1.8)
            if S.anim then
                pStroke.Color = T.stroke:Lerp(Accent, 0.35 + 0.65 * a); pStroke.Transparency = 0.45 - 0.35 * a
                pGrad.Rotation = 60 + math.sin(t * 0.6) * 25
                shine.Position = UDim2.new(((t * 0.45) % 2.2) - 0.5, 0, 0.5, 0)
            end
            local function follow(g, f, show)
                g.Visible = show and f.Visible
                if g.Visible then
                    local p = f.Position
                    g.Position = UDim2.new(p.X.Scale, p.X.Offset + f.AbsoluteSize.X / 2, p.Y.Scale, p.Y.Offset + f.AbsoluteSize.Y / 2)
                    g.Size = UDim2.fromOffset(f.AbsoluteSize.X + 44, f.AbsoluteSize.Y + 44)
                    g.ImageTransparency = 0.72 - 0.3 * a
                end
            end
            follow(pGlow, panel, not S.low)
            if picker.Visible then
                if S.anim then kStroke.Color = T.stroke:Lerp(Accent, 0.35 + 0.65 * a); kStroke.Transparency = 0.45 - 0.35 * a end
                follow(kGlow, picker, not S.low)
            else
                kGlow.Visible = false
            end
        end)
    end, function()
        kbd.on = false
        unloop("kbpaint"); unloop("kbfx")
        panel.Visible = false; picker.Visible = false
        pGlow.Visible = false; kGlow.Visible = false
    end)

    -- Real Time Shaders: RTX-style look built from Future lighting + live post effects
    local frt = feature(tab, "Sun", "Real Time Shaders", "RTX-style glossy lighting, bloom, light shafts, auto-focus")
    local rt = {on = false, preset = "RTX Ultra", bloom = 45, rays = 40, gloss = 60, con = 14, sat = 24, exp = 0, dof = 30, haze = 25, soft = 45, surf = 0, tint = C3(255, 250, 244)}
    local PRESET_ORDER = {"RTX Ultra", "Cinematic", "Glossy Chrome", "Vivid HDR", "Neon Night", "Golden Hour", "Photoreal", "Noir"}
    local PRESETS = {
        ["RTX Ultra"]     = {bloom = 45, rays = 40, gloss = 60,  con = 14, sat = 24,  exp = 0,   dof = 30, haze = 25, soft = 45, surf = 0,  tint = C3(255, 250, 244)},
        ["Cinematic"]     = {bloom = 35, rays = 30, gloss = 35,  con = 28, sat = -8,  exp = -10, dof = 55, haze = 40, soft = 60, surf = 0,  tint = C3(255, 236, 214)},
        ["Glossy Chrome"] = {bloom = 60, rays = 25, gloss = 100, con = 22, sat = 18,  exp = 4,   dof = 15, haze = 15, soft = 30, surf = 18, tint = C3(238, 246, 255)},
        ["Vivid HDR"]     = {bloom = 50, rays = 45, gloss = 55,  con = 32, sat = 55,  exp = 6,   dof = 20, haze = 20, soft = 40, surf = 0,  tint = C3(255, 255, 255)},
        ["Neon Night"]    = {bloom = 85, rays = 20, gloss = 75,  con = 22, sat = 42,  exp = -18, dof = 35, haze = 30, soft = 35, surf = 10, tint = C3(222, 205, 255)},
        ["Golden Hour"]   = {bloom = 48, rays = 70, gloss = 50,  con = 18, sat = 30,  exp = 2,   dof = 25, haze = 45, soft = 55, surf = 0,  tint = C3(255, 212, 160)},
        ["Photoreal"]     = {bloom = 22, rays = 28, gloss = 45,  con = 10, sat = 8,   exp = -4,  dof = 40, haze = 30, soft = 65, surf = 0,  tint = C3(250, 252, 255)},
        ["Noir"]          = {bloom = 30, rays = 25, gloss = 65,  con = 40, sat = -100, exp = -8, dof = 45, haze = 25, soft = 50, surf = 8,  tint = C3(255, 255, 255)},
    }
    local fx, orig, adapt, focusD, frameN = {}, nil, 0, 120, 0
    local gl = {cache = {}, tok = 0}

    local function glossApply(v)
        gl.tok += 1
        local my = gl.tok
        task.spawn(function()
            local n = 0
            for _, d in ipairs(Workspace:GetDescendants()) do
                if gl.tok ~= my then return end
                if d:IsA("BasePart") and not d:IsA("Terrain") and d.Transparency < 0.9 then
                    local m = d:FindFirstAncestorOfClass("Model")
                    if not (m and m:FindFirstChildOfClass("Humanoid")) then
                        if gl.cache[d] == nil then gl.cache[d] = d.Reflectance end
                        d.Reflectance = (v == 0) and gl.cache[d] or math.max(gl.cache[d], v / 100 * 0.35)
                    end
                end
                n += 1
                if n % 400 == 0 then task.wait() end
            end
            if v == 0 and gl.tok == my then table.clear(gl.cache) end
        end)
    end

    local function rtApply()
        if not rt.on then return end
        pcall(function()
            local b = rt.bloom / 100
            fx.bloom.Intensity = b * 1.6; fx.bloom.Size = 20 + b * 36; fx.bloom.Threshold = 1.1 - b * 0.5
            fx.cc.Contrast = rt.con / 100; fx.cc.Saturation = rt.sat / 100; fx.cc.TintColor = rt.tint
            fx.dof.Enabled = rt.dof > 0
            fx.dof.NearIntensity = rt.dof / 100 * 0.35; fx.dof.FarIntensity = rt.dof / 100 * 0.4
            fx.dof.InFocusRadius = 14 + (100 - rt.dof) * 0.5
            local h = rt.haze / 100
            fx.at.Density = 0.1 + h * 0.3; fx.at.Offset = 0.25; fx.at.Haze = h * 1.6; fx.at.Glare = rt.rays / 100 * 0.8
            fx.at.Color = C3(199, 214, 235):Lerp(rt.tint, 0.35)
            Lighting.EnvironmentSpecularScale = rt.gloss / 100
            Lighting.EnvironmentDiffuseScale = 0.45 + 0.55 * rt.gloss / 100
            Lighting.ShadowSoftness = rt.soft / 100 * 0.6
        end)
    end

    local sl = {}
    local ddPreset
    local function applyPreset(name)
        local p = PRESETS[name]
        if not p then return end
        rt.preset = name
        for k, v in pairs(p) do rt[k] = v end
        for k, s in pairs(sl) do if rt[k] ~= nil then s.Set(rt[k]) end end
        rtApply()
        if rt.on then glossApply(rt.surf) end
        if ddPreset then ddPreset.Set(name) end
    end

    featToggle(frt, "rtshaders", function()
        rt.on = true
        orig = {Tech = nil, Exposure = Lighting.ExposureCompensation, Spec = Lighting.EnvironmentSpecularScale, Diff = Lighting.EnvironmentDiffuseScale,
            Soft = Lighting.ShadowSoftness, Shadows = Lighting.GlobalShadows}
        pcall(function() orig.Tech = gethiddenproperty(Lighting, "Technology") end)
        pcall(function() sethiddenproperty(Lighting, "Technology", Enum.Technology.Future) end)
        pcall(function() Lighting.GlobalShadows = true end)
        fx.bloom = Instance.new("BloomEffect"); fx.bloom.Name = "SiloRTXBloom"; fx.bloom.Parent = Lighting
        fx.rays = Instance.new("SunRaysEffect"); fx.rays.Name = "SiloRTXRays"; fx.rays.Spread = 0.65; fx.rays.Parent = Lighting
        fx.cc = Instance.new("ColorCorrectionEffect"); fx.cc.Name = "SiloRTXGrade"; fx.cc.Parent = Lighting
        fx.dof = Instance.new("DepthOfFieldEffect"); fx.dof.Name = "SiloRTXDof"; fx.dof.FocusDistance = focusD; fx.dof.Parent = Lighting
        local at = Lighting:FindFirstChildOfClass("Atmosphere")
        fx.atOwn = at == nil
        if at then
            fx.atOrig = {Density = at.Density, Offset = at.Offset, Haze = at.Haze, Glare = at.Glare, Color = at.Color}
        else
            at = Instance.new("Atmosphere"); at.Name = "SiloRTXAtmo"; at.Decay = C3(106, 112, 125); at.Parent = Lighting
        end
        fx.at = at
        adapt = rt.exp / 50
        rtApply()
        if rt.surf > 0 then glossApply(rt.surf) end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        loop("rtx", RunService.RenderStepped, function(dt)
            local c = cam()
            if not c then return end
            frameN += 1
            local sd = Lighting:GetSunDirection()
            local facing = math.clamp(c.CFrame.LookVector:Dot(sd), -1, 1)
            local up = sd.Y > 0
            -- light shafts swell when you look toward the sun
            fx.rays.Intensity = (rt.rays / 100) * 0.4 * (up and (0.2 + 0.8 * math.max(0, facing)) or 0.1)
            -- eye adaptation: exposure eases down when facing a bright sun, then recovers
            local target = rt.exp / 50 - (up and 0.4 * math.max(0, facing) or 0)
            adapt += (target - adapt) * math.clamp(dt * 1.6, 0, 1)
            Lighting.ExposureCompensation = adapt
            -- bloom breathing
            fx.bloom.Intensity = (rt.bloom / 100) * 1.6 * (0.92 + 0.08 * math.sin(os.clock() * 0.8))
            -- auto focus on whatever is under the screen center
            if fx.dof.Enabled and frameN % 4 == 0 then
                rp.FilterDescendantsInstances = {LP.Character}
                local r = Workspace:Raycast(c.CFrame.Position, c.CFrame.LookVector * 400, rp)
                local d = r and (r.Position - c.CFrame.Position).Magnitude or 400
                focusD += (d - focusD) * 0.35
                fx.dof.FocusDistance = focusD
            end
        end)
        toast("Real Time Shaders: " .. rt.preset, "good", 1.6)
    end, function()
        rt.on = false
        unloop("rtx")
        glossApply(0)
        for k, v in pairs(fx) do
            if typeof(v) == "Instance" and k ~= "at" then pcall(function() v:Destroy() end) end
        end
        if fx.at then
            if fx.atOwn then pcall(function() fx.at:Destroy() end)
            elseif fx.atOrig then pcall(function() for k, v in pairs(fx.atOrig) do fx.at[k] = v end end) end
        end
        table.clear(fx)
        if orig then
            pcall(function()
                Lighting.ExposureCompensation = orig.Exposure
                Lighting.EnvironmentSpecularScale = orig.Spec
                Lighting.EnvironmentDiffuseScale = orig.Diff
                Lighting.ShadowSoftness = orig.Soft
                Lighting.GlobalShadows = orig.Shadows
            end)
            if orig.Tech then pcall(function() sethiddenproperty(Lighting, "Technology", orig.Tech) end) end
        end
    end)

    local function rtSlider(key, title, min, max)
        label(frt.Body(), title, 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
        sl[key] = slider(frt.Body(), min, max, rt[key], function(v) rt[key] = v; rtApply() end, UDim2.new(1, -10, 0, 6))
    end
    label(frt.Body(), "Preset", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    ddPreset = dropdown(frt.Body(), function() return PRESET_ORDER end, applyPreset, rt.preset, 220)
    rtSlider("bloom", "Bloom / Glow", 0, 100)
    rtSlider("rays", "Sun Rays (light shafts)", 0, 100)
    rtSlider("gloss", "Glossy Reflections", 0, 100)
    rtSlider("con", "Contrast", -30, 60)
    rtSlider("sat", "Saturation", -100, 100)
    rtSlider("exp", "Exposure", -100, 100)
    rtSlider("dof", "Depth of Field (auto-focus)", 0, 100)
    rtSlider("haze", "Atmosphere Haze", 0, 100)
    rtSlider("soft", "Soft Shadows", 0, 100)
    label(frt.Body(), "Surface Gloss (shiny parts)", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    sl.surf = slider(frt.Body(), 0, 100, rt.surf, function(v)
        rt.surf = v
        task.delay(0.35, function() if rt.on and rt.surf == v then glossApply(v) end end)
    end, UDim2.new(1, -10, 0, 6))

    ------------------------------------------------------------------
    -- Arcade: offline mini games to play while you wait for the round
    ------------------------------------------------------------------
    local fa = feature(tab, "Game", "Arcade", "9 offline games for when you're dead - Snake, Flappy, 2048, Runner...")
    do
        math.randomseed(math.floor(os.clock() * 1000) % 100000)
        local AFILE = "SILO_arcade.json"
        local arc = {open = false, min = false, hi = {}, conns = {}, hintTok = 0, ctlUsed = false}
        if isfile and readfile and isfile(AFILE) then
            pcall(function() local d = HttpService:JSONDecode(readfile(AFILE)); if type(d) == "table" then arc.hi = d end end)
        end
        local function saveHi() if writefile then pcall(function() writefile(AFILE, HttpService:JSONEncode(arc.hi)) end) end end

        local function box(parent, x, y, w, h, col, tr, r)
            local f = New("Frame", {Parent = parent, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = col, BackgroundTransparency = tr or 0, BorderSizePixel = 0})
            if r and r > 0 then New("UICorner", {Parent = f, CornerRadius = UDim.new(0, r)}) end
            return f
        end
        local function tbtn(parent, x, y, w, h, r, ts)
            local b = New("TextButton", {Parent = parent, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), AutoButtonColor = false, BorderSizePixel = 0,
                Text = "", TextSize = ts or 20, Font = Enum.Font.GothamBold, BackgroundColor3 = T.card, TextColor3 = T.text})
            New("UICorner", {Parent = b, CornerRadius = UDim.new(0, r or 10)})
            return b
        end

        ---------------------------------------------------------- window
        local AW = 296
        local win = New("Frame", {Name = "SiloArcade", Parent = gui, Position = UDim2.new(0.5, -AW / 2, 0.06, 0), Size = UDim2.fromOffset(AW, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Visible = false, ZIndex = 18})
        local wGrad = New("UIGradient", {Parent = win, Rotation = 60})
        style(win, function()
            win.BackgroundColor3 = WHITE
            wGrad.Color = ColorSequence.new(T.card:Lerp(Accent, 0.07), T.panel:Lerp(T.bg, 0.5))
            win.BackgroundTransparency = 0.03
        end)
        local wStroke = styled(win, 22, 1.6)
        pad(win, 8); list(win, 6, nil, Enum.HorizontalAlignment.Center)

        local kh = New("Frame", {Parent = win, Size = UDim2.new(1, 0, 0, 32), BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = 0})
        New("UICorner", {Parent = kh, CornerRadius = UDim.new(0, 16)})
        style(kh, function() kh.BackgroundColor3 = Accent; kh.BackgroundTransparency = 0.78 end)
        local gameIcon = drawIcon(kh, "Game", 16, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0)})
        local titleL = label(kh, "Arcade", 12, "text", true, {Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -96, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
        draggable(kh, win)
        local doRestart, showMenu
        local backBtn = iconButton(kh, "Back", UDim2.fromOffset(22, 22), function() showMenu() end, false, 12, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 5, 0.5, 0), Visible = false})
        local minBtn = iconButton(kh, "Minus", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0)})
        local maxBtn = iconButton(kh, "Resize", UDim2.fromOffset(22, 22), nil, false, 11, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0), Visible = false})
        local closeBtn = iconButton(kh, "Close", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0)})

        local sRow = New("Frame", {Parent = win, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 1})
        local scoreL = label(sRow, "Score  0", 12, "text", true, {Size = UDim2.fromOffset(92, 24), TextYAlignment = Enum.TextYAlignment.Center})
        local bestL = label(sRow, "Pick a game", 11, "sub", false, {Position = UDim2.fromOffset(94, 0), Size = UDim2.fromOffset(110, 24), TextYAlignment = Enum.TextYAlignment.Center})
        local restartBtn = button(sRow, "Restart", UDim2.fromOffset(72, 24), function() doRestart() end, true, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Visible = false})
        restartBtn.TextSize = 11

        local stage = New("Frame", {Parent = win, Size = UDim2.fromOffset(280, 280), BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = 2})
        New("UICorner", {Parent = stage, CornerRadius = UDim.new(0, 16)})
        style(stage, function() stage.BackgroundColor3 = T.bg:Lerp(Color3.new(0, 0, 0), T.bg.R > 0.7 and 0.05 or 0.3); stage.BackgroundTransparency = 0 end)
        local stStroke = New("UIStroke", {Parent = stage, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        style(stStroke, function() stStroke.Color = T.stroke; stStroke.Transparency = 0.5 end)

        local menu = New("Frame", {Parent = stage, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)})
        pad(menu, 4)
        New("UIGridLayout", {Parent = menu, CellSize = UDim2.fromOffset(129, 48), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder})

        local overlay = New("TextButton", {Parent = stage, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
            BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 10})
        local bigL = New("TextLabel", {Parent = overlay, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.new(1, -20, 0, 34),
            Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = WHITE, Text = "", ZIndex = 11})
        New("TextLabel", {Parent = overlay, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.58), Size = UDim2.new(1, -20, 0, 18),
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C3(220, 224, 235), Text = "Tap to play again", ZIndex = 11})
        local hintL = New("TextLabel", {Parent = stage, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamMedium,
            TextSize = 10, Text = "", ZIndex = 9})
        style(hintL, function() hintL.TextColor3 = T.sub end)

        local ctl = New("Frame", {Parent = win, BackgroundTransparency = 1, Size = UDim2.fromOffset(280, 64), LayoutOrder = 3, Visible = false})

        ---------------------------------------------------------- engine
        local function ctlClear()
            for _, c in ipairs(ctl:GetChildren()) do c:Destroy() end
            arc.ctlUsed = false; ctl.Visible = false
        end
        local function stopGame()
            arc.tickFn, arc.keyFn, arc.restart = nil, nil, nil
            for _, c in ipairs(arc.conns) do pcall(function() c:Disconnect() end) end
            arc.conns = {}
            if arc.play then arc.play:Destroy(); arc.play = nil end
            ctlClear()
            overlay.Visible = false; hintL.Text = ""; arc.name = nil
        end

        local GAMES = {}
        local G = {}
        local function refreshBest()
            local v = arc.name and arc.hi[arc.name]
            bestL.Text = "Best  " .. (v ~= nil and tostring(v) or "-")
        end
        function G.score(n) scoreL.Text = "Score  " .. tostring(n) end
        function G.hint(t)
            hintL.Text = t; arc.hintTok += 1
            local my = arc.hintTok
            task.delay(2.6, function() if arc.hintTok == my then hintL.Text = "" end end)
        end
        function G.over(t) bigL.Text = t; overlay.Visible = true end
        function G.finish(n)
            local g = GAMES[arc.name]
            if not g then return end
            local cur = arc.hi[arc.name]
            if cur == nil or (g.lower and n > 0 and n < cur) or (not g.lower and n > cur) then arc.hi[arc.name] = n; saveHi() end
            refreshBest()
        end
        function G.tick(fn) arc.tickFn = fn end
        function G.keys(fn) arc.keyFn = fn end
        function G.onRestart(fn) arc.restart = fn end
        function G.tap(fn)
            arc.play.InputBegan:Connect(function(i)
                if i.UserInputType == TOUCH or i.UserInputType == MB1 then fn(i.Position.X - arc.play.AbsolutePosition.X) end
            end)
        end
        function G.drag(fn)
            local down = false
            arc.play.InputBegan:Connect(function(i)
                if i.UserInputType == TOUCH or i.UserInputType == MB1 then down = true; fn(i.Position.X - arc.play.AbsolutePosition.X) end
            end)
            arc.play.InputChanged:Connect(function(i)
                if (i.UserInputType == TOUCH and down) or i.UserInputType == MMOVE then fn(i.Position.X - arc.play.AbsolutePosition.X) end
            end)
            arc.play.InputEnded:Connect(function(i) if i.UserInputType == TOUCH or i.UserInputType == MB1 then down = false end end)
        end
        function G.swipe(fn)
            local sx, sy
            arc.play.InputBegan:Connect(function(i)
                if i.UserInputType == TOUCH or i.UserInputType == MB1 then sx, sy = i.Position.X, i.Position.Y end
            end)
            arc.play.InputEnded:Connect(function(i)
                if sx and (i.UserInputType == TOUCH or i.UserInputType == MB1) then
                    local dx, dy = i.Position.X - sx, i.Position.Y - sy
                    sx = nil
                    if math.max(math.abs(dx), math.abs(dy)) < 22 then return end
                    if math.abs(dx) > math.abs(dy) then fn(dx > 0 and "right" or "left") else fn(dy > 0 and "down" or "up") end
                end
            end)
        end
        function G.dpad(fn)
            ctl.Visible = not arc.min; arc.ctlUsed = true
            local function mk(t, x, y, d) button(ctl, t, UDim2.fromOffset(44, 28), function() fn(d) end, false, {Position = UDim2.fromOffset(x, y)}).TextSize = 14 end
            mk("^", 118, 0, "up"); mk("<", 72, 32, "left"); mk("v", 118, 32, "down"); mk(">", 164, 32, "right")
        end
        function G.wide(text, fn)
            ctl.Visible = not arc.min; arc.ctlUsed = true
            local b = button(ctl, text, UDim2.fromOffset(280, 50), fn, true, {Position = UDim2.fromOffset(0, 8)})
            b.TextSize = 16
            return b
        end
        function G.btn(text, fn)
            ctl.Visible = not arc.min; arc.ctlUsed = true
            local b = button(ctl, text, UDim2.fromOffset(180, 34), fn, false, {Position = UDim2.fromOffset(50, 14)})
            b.TextSize = 12
            return b
        end

        ---------------------------------------------------------- games
        local DIRS = {up = {x = 0, y = -1}, down = {x = 0, y = 1}, left = {x = -1, y = 0}, right = {x = 1, y = 0}}

        GAMES["Snake"] = {desc = "swipe or arrows", run = function(play)
            local N, C = 14, 20
            local cells = {}
            for y = 1, N do
                cells[y] = {}
                for x = 1, N do cells[y][x] = box(play, (x - 1) * C, (y - 1) * C, C - 2, C - 2, T.card, 0.4, 5) end
            end
            local snake, dir, nd, food, acc, alive, score
            local function place()
                local occ, free = {}, {}
                for _, s in ipairs(snake) do occ[s.y * 100 + s.x] = true end
                for y = 1, N do for x = 1, N do if not occ[y * 100 + x] then free[#free + 1] = {x = x, y = y} end end end
                if #free == 0 then alive = false; G.finish(score); G.over("You win!") return end
                food = free[math.random(#free)]
            end
            local function draw()
                for y = 1, N do for x = 1, N do local c = cells[y][x]; c.BackgroundColor3 = T.card; c.BackgroundTransparency = 0.4 end end
                if food then local c = cells[food.y][food.x]; c.BackgroundColor3 = BAD; c.BackgroundTransparency = 0 end
                for i, s in ipairs(snake) do
                    local c = cells[s.y][s.x]
                    c.BackgroundColor3 = i == 1 and Accent:Lerp(WHITE, 0.4) or Accent; c.BackgroundTransparency = 0
                end
            end
            local function step()
                dir = nd
                local h = snake[1]
                local nx, ny = (h.x - 1 + dir.x) % N + 1, (h.y - 1 + dir.y) % N + 1
                local eat = food ~= nil and nx == food.x and ny == food.y
                local len = #snake
                for i = 1, eat and len or len - 1 do
                    local s = snake[i]
                    if s.x == nx and s.y == ny then alive = false; draw(); G.finish(score); G.over("Game over") return end
                end
                table.insert(snake, 1, {x = nx, y = ny})
                if eat then score += 1; G.score(score); place() else table.remove(snake) end
                draw()
            end
            local function turn(d)
                local m = DIRS[d]
                if not m or not alive then return end
                if m.x == -dir.x and m.y == -dir.y then return end
                nd = m
            end
            local function reset()
                snake = {{x = 7, y = 7}, {x = 6, y = 7}, {x = 5, y = 7}}
                dir = DIRS.right; nd = dir; score = 0; acc = 0; alive = true
                G.score(0); place(); draw()
            end
            G.onRestart(reset); G.dpad(turn); G.swipe(turn); G.keys(turn)
            G.tick(function(dt)
                if not alive then return end
                acc += dt
                local sp = math.max(0.07, 0.16 - score * 0.003)
                if acc >= sp then acc -= sp; step() end
            end)
            reset(); G.hint("Eat the red dots")
        end}

        GAMES["Flappy"] = {desc = "tap to flap", run = function(play)
            local GAP = 94
            local bird = box(play, 70, 130, 20, 20, C3(250, 204, 21), 0, 10)
            local pipes = {}
            for i = 1, 3 do pipes[i] = {top = box(play, 0, 0, 46, 10, GOOD, 0, 4), bot = box(play, 0, 0, 46, 10, GOOD, 0, 4), x = 0, gy = 0, passed = false} end
            local by, vy, state, score
            local function layout(p)
                p.top.Position = UDim2.fromOffset(p.x, p.gy - 280); p.top.Size = UDim2.fromOffset(46, 280)
                p.bot.Position = UDim2.fromOffset(p.x, p.gy + GAP); p.bot.Size = UDim2.fromOffset(46, 280)
            end
            local function reset()
                by, vy, state, score = 130, 0, "wait", 0
                for i, p in ipairs(pipes) do p.x = 320 + (i - 1) * 150; p.gy = math.random(40, 280 - 40 - GAP); p.passed = false; layout(p) end
                bird.Position = UDim2.fromOffset(70, by); bird.Rotation = 0
                G.score(0); G.hint("Tap to start")
            end
            local function die() state = "dead"; G.finish(score); G.over("Crashed - " .. score) end
            local function flap()
                if state == "wait" then state = "play" end
                if state == "play" then vy = -300 end
            end
            G.onRestart(reset); G.tap(flap); G.wide("FLAP", flap)
            G.keys(function(d) if d == "up" or d == "action" then flap() end end)
            G.tick(function(dt)
                if state == "dead" then return end
                if state == "wait" then
                    bird.Position = UDim2.fromOffset(70, 130 + math.sin(os.clock() * 4) * 6)
                    return
                end
                vy += 900 * dt; by += vy * dt
                for _, p in ipairs(pipes) do
                    p.x -= 110 * dt
                    if p.x < -50 then p.x += 450; p.gy = math.random(40, 280 - 40 - GAP); p.passed = false end
                    if not p.passed and p.x + 46 < 70 then p.passed = true; score += 1; G.score(score) end
                    if p.x < 88 and p.x + 46 > 72 and (by < p.gy or by + 20 > p.gy + GAP) then die() end
                    layout(p)
                end
                if by > 260 or by < -10 then die() end
                bird.Position = UDim2.fromOffset(70, by); bird.Rotation = math.clamp(vy * 0.1, -25, 70)
            end)
            reset()
        end}

        GAMES["2048"] = {desc = "swipe tiles", run = function(play)
            local g, tiles, score = {}, {}, 0
            for r = 1, 4 do
                g[r], tiles[r] = {}, {}
                for c = 1, 4 do
                    g[r][c] = 0
                    local t = New("TextLabel", {Parent = play, Position = UDim2.fromOffset(6 + (c - 1) * 68, 6 + (r - 1) * 68), Size = UDim2.fromOffset(62, 62), BorderSizePixel = 0,
                        Text = "", Font = Enum.Font.GothamBold, TextSize = 26, BackgroundColor3 = T.card})
                    New("UICorner", {Parent = t, CornerRadius = UDim.new(0, 12)})
                    tiles[r][c] = t
                end
            end
            local over = false
            local function draw()
                for r = 1, 4 do for c = 1, 4 do
                    local v, t = g[r][c], tiles[r][c]
                    if v == 0 then t.Text = ""; t.BackgroundColor3 = T.card; t.BackgroundTransparency = 0.4
                    else
                        local k = math.min(1, 0.15 + 0.85 * (math.log(v, 2) - 1) / 10)
                        t.Text = tostring(v); t.BackgroundTransparency = 0
                        t.BackgroundColor3 = T.card:Lerp(Accent, k)
                        t.TextColor3 = k < 0.4 and T.text or WHITE
                        t.TextSize = v >= 1024 and 18 or (v >= 128 and 22 or 26)
                    end
                end end
            end
            local function spawn()
                local free = {}
                for r = 1, 4 do for c = 1, 4 do if g[r][c] == 0 then free[#free + 1] = {r, c} end end end
                if #free == 0 then return end
                local p = free[math.random(#free)]
                g[p[1]][p[2]] = math.random() < 0.9 and 2 or 4
            end
            local function slide(line)
                local t, out, gain = {}, {}, 0
                for _, v in ipairs(line) do if v ~= 0 then t[#t + 1] = v end end
                local i = 1
                while i <= #t do
                    if t[i + 1] == t[i] then out[#out + 1] = t[i] * 2; gain += t[i] * 2; i += 2
                    else out[#out + 1] = t[i]; i += 1 end
                end
                while #out < 4 do out[#out + 1] = 0 end
                return out, gain
            end
            local function pos(d, k, j)
                if d == "left" then return k, j elseif d == "right" then return k, 5 - j elseif d == "up" then return j, k end
                return 5 - j, k
            end
            local function canMove()
                for r = 1, 4 do for c = 1, 4 do
                    if g[r][c] == 0 then return true end
                    if c < 4 and g[r][c] == g[r][c + 1] then return true end
                    if r < 4 and g[r][c] == g[r + 1][c] then return true end
                end end
                return false
            end
            local function move(d)
                if over or not DIRS[d] then return end
                local changed = false
                for k = 1, 4 do
                    local line = {}
                    for j = 1, 4 do local r, c = pos(d, k, j); line[j] = g[r][c] end
                    local out, gain = slide(line)
                    score += gain
                    for j = 1, 4 do
                        local r, c = pos(d, k, j)
                        if g[r][c] ~= out[j] then changed = true end
                        g[r][c] = out[j]
                    end
                end
                if changed then
                    spawn(); draw(); G.score(score)
                    if not canMove() then over = true; G.finish(score); G.over("No moves left") end
                end
            end
            local function reset()
                for r = 1, 4 do for c = 1, 4 do g[r][c] = 0 end end
                score = 0; over = false; spawn(); spawn(); draw(); G.score(0)
            end
            G.onRestart(reset); G.dpad(move); G.swipe(move); G.keys(move)
            reset(); G.hint("Merge tiles to reach 2048")
        end}

        GAMES["Runner"] = {desc = "tap to jump", run = function(play)
            local GY = 230
            box(play, 0, GY, 280, 2, T.sub, 0.3, 0)
            local pl = box(play, 40, GY - 26, 22, 26, Accent, 0, 5)
            local obs = {}
            for i = 1, 3 do obs[i] = {f = box(play, -100, GY - 30, 16, 30, BAD, 0, 3), x = -100, w = 16, h = 30} end
            local y, vy, alive, score, speed, spawnT
            local function reset()
                y, vy, alive, score, speed, spawnT = GY - 26, 0, true, 0, 150, 0.8
                for _, o in ipairs(obs) do o.x = -100; o.f.Position = UDim2.fromOffset(-100, GY - 30) end
                pl.Position = UDim2.fromOffset(40, y); G.score(0)
            end
            local function jump() if alive and y >= GY - 26 - 0.5 then vy = -430 end end
            G.onRestart(reset); G.tap(jump); G.wide("JUMP", jump)
            G.keys(function(d) if d == "up" or d == "action" then jump() end end)
            G.tick(function(dt)
                if not alive then return end
                score += dt * 10; G.score(math.floor(score)); speed = math.min(380, 150 + score * 0.6)
                vy += 1400 * dt; y += vy * dt
                if y >= GY - 26 then y = GY - 26; vy = 0 end
                pl.Position = UDim2.fromOffset(40, y)
                spawnT -= dt
                if spawnT <= 0 then
                    for _, o in ipairs(obs) do
                        if o.x < -50 then
                            o.w, o.h = math.random(12, 24), math.random(22, 42); o.x = 290
                            o.f.Size = UDim2.fromOffset(o.w, o.h)
                            spawnT = math.random(8, 14) / 10 * (200 / speed) + 0.35
                            break
                        end
                    end
                end
                for _, o in ipairs(obs) do
                    if o.x > -60 then
                        o.x -= speed * dt
                        o.f.Position = UDim2.fromOffset(o.x, GY - o.h)
                        if o.x < 58 and o.x + o.w > 44 and y + 26 > GY - o.h + 3 then
                            alive = false; G.finish(math.floor(score)); G.over("Crashed - " .. math.floor(score))
                        end
                    end
                end
            end)
            reset(); G.hint("Jump over the red blocks")
        end}

        GAMES["Breakout"] = {desc = "drag the paddle", run = function(play)
            local COLS, ROWS, BW, BH, PW = 6, 5, 42, 14, 64
            local bricks = {}
            local paddle = box(play, 108, 262, PW, 8, Accent, 0, 4)
            local ball = box(play, 136, 250, 8, 8, WHITE, 0, 4)
            local px, bx, by, vx, vy, state, score, lives, speed, left
            local function build()
                for _, b in ipairs(bricks) do b.f:Destroy() end
                bricks = {}
                for r = 1, ROWS do for c = 1, COLS do
                    local x, y = 4 + (c - 1) * (BW + 4), 34 + (r - 1) * (BH + 4)
                    bricks[#bricks + 1] = {f = box(play, x, y, BW, BH, Color3.fromHSV(((r - 1) / ROWS * 0.75 + 0.02) % 1, 0.65, 1), 0, 3), x = x, y = y, alive = true}
                end end
                left = #bricks
            end
            local function serve() state = "wait"; vx, vy = 0, 0; bx = px + PW / 2 - 4; by = 250 end
            local function reset()
                px, score, lives, speed = 108, 0, 3, 210
                build(); serve(); G.score(0); G.hint("Drag to move - tap to launch")
            end
            local function launch()
                if state == "wait" then
                    state = "play"
                    local a = math.rad(math.random(-25, 25))
                    vx, vy = math.sin(a) * speed, -math.cos(a) * speed
                end
            end
            G.onRestart(reset)
            G.drag(function(x) px = math.clamp(x - PW / 2, 0, 280 - PW) end)
            G.tap(launch)
            G.keys(function(d) if d == "action" or d == "up" then launch() end end)
            G.tick(function(dt)
                if state == "dead" then return end
                local mv = 0
                if UIS:IsKeyDown(Enum.KeyCode.Left) or UIS:IsKeyDown(Enum.KeyCode.A) then mv -= 1 end
                if UIS:IsKeyDown(Enum.KeyCode.Right) or UIS:IsKeyDown(Enum.KeyCode.D) then mv += 1 end
                px = math.clamp(px + mv * 300 * dt, 0, 280 - PW)
                if state == "wait" then
                    bx = px + PW / 2 - 4; by = 250
                else
                    for _ = 1, 2 do
                        local sdt = dt / 2
                        bx += vx * sdt; by += vy * sdt
                        if bx < 0 then bx = 0; vx = math.abs(vx) elseif bx > 272 then bx = 272; vx = -math.abs(vx) end
                        if by < 0 then by = 0; vy = math.abs(vy) end
                        if vy > 0 and by + 8 >= 262 and by + 8 <= 272 and bx + 8 >= px and bx <= px + PW then
                            local a = math.rad(math.clamp(((bx + 4) - (px + PW / 2)) / (PW / 2), -1, 1) * 60)
                            vx, vy = math.sin(a) * speed, -math.cos(a) * speed; by = 254
                        end
                        for _, b in ipairs(bricks) do
                            if b.alive and bx + 8 > b.x and bx < b.x + BW and by + 8 > b.y and by < b.y + BH then
                                b.alive = false; b.f.Visible = false; left -= 1; score += 10; G.score(score)
                                local ox = math.min(bx + 8 - b.x, b.x + BW - bx)
                                local oy = math.min(by + 8 - b.y, b.y + BH - by)
                                if ox < oy then vx = -vx else vy = -vy end
                                break
                            end
                        end
                        if left == 0 then speed = math.min(380, speed + 30); build(); serve(); G.hint("Level up!") break end
                        if by > 284 then
                            lives -= 1
                            if lives <= 0 then state = "dead"; G.finish(score); G.over("Game over - " .. score)
                            else serve(); G.hint("Lives left: " .. lives) end
                            break
                        end
                    end
                end
                paddle.Position = UDim2.fromOffset(px, 262)
                ball.Position = UDim2.fromOffset(bx, by)
            end)
            reset()
        end}

        GAMES["Tic-Tac-Toe"] = {desc = "you are X vs AI", run = function(play)
            local LINES = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}, {1, 4, 7}, {2, 5, 8}, {3, 6, 9}, {1, 5, 9}, {3, 5, 7}}
            local b, btns, wins, over = {}, {}, 0, false
            local function winner(bd)
                for _, l in ipairs(LINES) do
                    local a = bd[l[1]]
                    if a ~= "" and a == bd[l[2]] and a == bd[l[3]] then return a end
                end
                for i = 1, 9 do if bd[i] == "" then return nil end end
                return "draw"
            end
            local function minimax(bd, turn)
                local w = winner(bd)
                if w == "O" then return 1 elseif w == "X" then return -1 elseif w == "draw" then return 0 end
                local best = turn == "O" and -2 or 2
                for i = 1, 9 do
                    if bd[i] == "" then
                        bd[i] = turn
                        local v = minimax(bd, turn == "O" and "X" or "O")
                        bd[i] = ""
                        if turn == "O" then best = math.max(best, v) else best = math.min(best, v) end
                    end
                end
                return best
            end
            local function refresh()
                for i = 1, 9 do btns[i].Text = b[i]; btns[i].TextColor3 = b[i] == "X" and Accent or BAD end
            end
            local function check()
                local w = winner(b)
                if not w then return false end
                over = true
                if w == "X" then wins += 1; G.score(wins); G.finish(wins); G.over("You win!")
                elseif w == "O" then G.over("AI wins") else G.over("Draw") end
                return true
            end
            local function aiMove()
                local empt = {}
                for i = 1, 9 do if b[i] == "" then empt[#empt + 1] = i end end
                if #empt == 0 then return end
                local pick
                if math.random() < 0.2 then pick = empt[math.random(#empt)]
                else
                    local best, bestv = {}, -2
                    for _, i in ipairs(empt) do
                        b[i] = "O"
                        local v = minimax(b, "X")
                        b[i] = ""
                        if v > bestv then bestv = v; best = {i} elseif v == bestv then best[#best + 1] = i end
                    end
                    pick = best[math.random(#best)]
                end
                b[pick] = "O"
            end
            for i = 1, 9 do
                local r, c = math.floor((i - 1) / 3), (i - 1) % 3
                local bt = tbtn(play, 3 + c * 93, 3 + r * 93, 88, 88, 16, 44)
                bt.BackgroundTransparency = 0.2
                btns[i] = bt
                b[i] = ""
                bt.MouseButton1Click:Connect(function()
                    if over or b[i] ~= "" then return end
                    b[i] = "X"; refresh()
                    if check() then return end
                    aiMove(); refresh(); check()
                end)
            end
            local function reset() for i = 1, 9 do b[i] = "" end over = false; refresh(); G.hint("Your move") end
            G.onRestart(reset); G.score(0); reset()
        end}

        GAMES["Minesweeper"] = {desc = "8x8, 10 mines", run = function(play)
            local N, M, CS = 8, 10, 34
            local cells, mines, nums, shown, flagged = {}, {}, {}, {}, {}
            local started, alive, flagMode, count = false, true, false, 0
            local NUMC = {C3(80, 140, 255), C3(70, 200, 120), C3(235, 80, 90), C3(160, 100, 255), C3(255, 150, 60), C3(60, 210, 210), WHITE, C3(160, 168, 190)}
            local function nbrs(x, y, fn)
                for dy = -1, 1 do for dx = -1, 1 do
                    local nx, ny = x + dx, y + dy
                    if (dx ~= 0 or dy ~= 0) and nx >= 1 and nx <= N and ny >= 1 and ny <= N then fn(nx, ny) end
                end end
            end
            local function paint(x, y)
                local b = cells[x][y]
                if shown[x][y] then
                    b.BackgroundTransparency = 0
                    if mines[x][y] then b.BackgroundColor3 = BAD; b.Text = "*"; b.TextColor3 = WHITE
                    else
                        b.BackgroundColor3 = T.bg:Lerp(T.card, 0.5)
                        if nums[x][y] > 0 then b.Text = tostring(nums[x][y]); b.TextColor3 = NUMC[nums[x][y]] else b.Text = "" end
                    end
                else
                    b.BackgroundColor3 = T.card; b.BackgroundTransparency = 0.15
                    b.Text = flagged[x][y] and "F" or ""; b.TextColor3 = Accent
                end
            end
            local function reveal(x, y)
                local stack = {{x, y}}
                while #stack > 0 do
                    local p = table.remove(stack)
                    local cx, cy = p[1], p[2]
                    if not shown[cx][cy] and not flagged[cx][cy] then
                        shown[cx][cy] = true; count += 1; paint(cx, cy)
                        if nums[cx][cy] == 0 then
                            nbrs(cx, cy, function(nx, ny) if not shown[nx][ny] then stack[#stack + 1] = {nx, ny} end end)
                        end
                    end
                end
            end
            local function placeMines(sx, sy)
                local n = 0
                while n < M do
                    local x, y = math.random(N), math.random(N)
                    if not mines[x][y] and not (math.abs(x - sx) <= 1 and math.abs(y - sy) <= 1) then mines[x][y] = true; n += 1 end
                end
                for x = 1, N do for y = 1, N do
                    local k = 0
                    nbrs(x, y, function(nx, ny) if mines[nx][ny] then k += 1 end end)
                    nums[x][y] = k
                end end
            end
            local function click(x, y)
                if not alive or shown[x][y] then return end
                if flagMode then flagged[x][y] = not flagged[x][y]; paint(x, y) return end
                if flagged[x][y] then return end
                if not started then placeMines(x, y); started = true end
                if mines[x][y] then
                    alive = false
                    for ax = 1, N do for ay = 1, N do if mines[ax][ay] then shown[ax][ay] = true; paint(ax, ay) end end end
                    G.finish(count); G.over("Boom!") return
                end
                reveal(x, y); G.score(count)
                if count >= N * N - M then alive = false; G.finish(count); G.over("You win!") end
            end
            for x = 1, N do
                cells[x] = {}
                for y = 1, N do
                    local b = tbtn(play, 4 + (x - 1) * CS, 4 + (y - 1) * CS, CS - 2, CS - 2, 6, 16)
                    cells[x][y] = b
                    b.MouseButton1Click:Connect(function() click(x, y) end)
                end
            end
            local modeBtn
            local function reset()
                started, alive, flagMode, count = false, true, false, 0
                for x = 1, N do
                    mines[x], nums[x], shown[x], flagged[x] = {}, {}, {}, {}
                    for y = 1, N do mines[x][y] = false; nums[x][y] = 0; shown[x][y] = false; flagged[x][y] = false; paint(x, y) end
                end
                G.score(0)
                if modeBtn then modeBtn.Text = "Mode: Dig (tap to switch)" end
            end
            modeBtn = G.btn("Mode: Dig (tap to switch)", function()
                flagMode = not flagMode
                modeBtn.Text = flagMode and "Mode: Flag (tap to switch)" or "Mode: Dig (tap to switch)"
            end)
            modeBtn.Size = UDim2.fromOffset(220, 34); modeBtn.Position = UDim2.fromOffset(30, 14)
            G.onRestart(reset); reset(); G.hint("Clear the field without hitting a mine")
        end}

        GAMES["Memory"] = {desc = "fewest moves wins", lower = true, run = function(play)
            local SYM = {"A", "B", "C", "D", "E", "F", "G", "H"}
            local cards, first, lock, moves, matched, tok = {}, nil, false, 0, 0, 0
            local function show(i)
                local c = cards[i]
                if c.up or c.done then
                    c.b.Text = SYM[c.v]; c.b.BackgroundColor3 = Color3.fromHSV((c.v - 1) / 8, 0.6, 1); c.b.TextColor3 = WHITE; c.b.BackgroundTransparency = 0
                else
                    c.b.Text = ""; c.b.BackgroundColor3 = T.card; c.b.BackgroundTransparency = 0.15
                end
            end
            local function flip(i)
                local c = cards[i]
                if lock or c.up or c.done then return end
                c.up = true; show(i)
                if not first then first = i return end
                moves += 1; G.score(moves)
                local a = cards[first]
                if a.v == c.v then
                    a.done = true; c.done = true; matched += 1; first = nil
                    if matched == 8 then G.finish(moves); G.over("Cleared in " .. moves .. " moves") end
                else
                    lock = true
                    local my, f = tok, first
                    task.delay(0.7, function()
                        if tok ~= my then return end
                        cards[f].up = false; c.up = false; show(f); show(i); first = nil; lock = false
                    end)
                end
            end
            for i = 1, 16 do
                local r, c = math.floor((i - 1) / 4), (i - 1) % 4
                local b = tbtn(play, 6 + c * 68, 6 + r * 68, 62, 62, 12, 28)
                cards[i] = {b = b, v = 1, up = false, done = false}
                b.MouseButton1Click:Connect(function() flip(i) end)
            end
            local function reset()
                tok += 1; first = nil; lock = false; moves = 0; matched = 0
                local deck = {}
                for v = 1, 8 do deck[#deck + 1] = v; deck[#deck + 1] = v end
                for i = #deck, 2, -1 do local j = math.random(i); deck[i], deck[j] = deck[j], deck[i] end
                for i = 1, 16 do cards[i].v = deck[i]; cards[i].up = false; cards[i].done = false; show(i) end
                G.score(0)
            end
            G.onRestart(reset); reset(); G.hint("Find all 8 pairs")
        end}

        GAMES["Simon"] = {desc = "repeat the pattern", run = function(play)
            local COLS = {C3(235, 80, 90), C3(70, 200, 120), C3(80, 140, 255), C3(250, 204, 21)}
            local pads, seq, pos, listening, tok = {}, {}, 0, false, 0
            local function flash(i, t)
                pads[i].BackgroundTransparency = 0
                task.wait(t or 0.35)
                pads[i].BackgroundTransparency = 0.6
            end
            local nextRound
            local function playSeq()
                listening = false
                local my = tok
                task.spawn(function()
                    task.wait(0.6)
                    for _, i in ipairs(seq) do
                        if tok ~= my then return end
                        flash(i, math.max(0.15, 0.4 - #seq * 0.015)); task.wait(0.15)
                    end
                    if tok == my then pos = 0; listening = true; G.hint("Your turn") end
                end)
            end
            nextRound = function() seq[#seq + 1] = math.random(4); G.score(#seq - 1); playSeq() end
            local function press(i)
                if not listening then return end
                task.spawn(flash, i, 0.18)
                pos += 1
                if seq[pos] ~= i then listening = false; G.finish(#seq - 1); G.over("Wrong! Score " .. (#seq - 1)) return end
                if pos == #seq then
                    listening = false; G.score(#seq)
                    local my = tok
                    task.delay(0.6, function() if tok == my then nextRound() end end)
                end
            end
            for i = 1, 4 do
                local r, c = math.floor((i - 1) / 2), (i - 1) % 2
                local b = tbtn(play, 6 + c * 138, 6 + r * 138, 130, 130, 22)
                b.BackgroundColor3 = COLS[i]; b.BackgroundTransparency = 0.6
                pads[i] = b
                b.MouseButton1Click:Connect(function() press(i) end)
            end
            local function reset() tok += 1; seq = {}; pos = 0; G.score(0); G.hint("Watch the pattern..."); nextRound() end
            G.onRestart(reset); reset()
        end}

        ---------------------------------------------------------- menu + flow
        local ORDER = {"Snake", "Flappy", "2048", "Runner", "Breakout", "Tic-Tac-Toe", "Minesweeper", "Memory", "Simon"}
        local menuBest = {}
        local function refreshMenu()
            for name, l in pairs(menuBest) do
                local v = arc.hi[name]
                l.Text = v ~= nil and ("Best " .. v) or ""
            end
        end
        showMenu = function()
            stopGame()
            menu.Visible = true; titleL.Text = "Arcade"
            backBtn.Visible = false; gameIcon.Visible = true; restartBtn.Visible = false
            scoreL.Text = "Score  0"; bestL.Text = "Pick a game"
            refreshMenu()
        end
        local function startGame(name)
            stopGame()
            arc.name = name
            menu.Visible = false; titleL.Text = name
            backBtn.Visible = true; gameIcon.Visible = false; restartBtn.Visible = true
            arc.play = New("Frame", {Parent = stage, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true})
            G.score(0); refreshBest()
            local ok, err = pcall(GAMES[name].run, arc.play)
            if not ok then
                toast("Game error: " .. tostring(err):sub(1, 70), "bad", 3)
                showMenu()
            end
        end
        doRestart = function()
            overlay.Visible = false
            if arc.restart then arc.restart() end
        end
        overlay.MouseButton1Click:Connect(doRestart)

        for i, name in ipairs(ORDER) do
            local b = New("TextButton", {Parent = menu, BorderSizePixel = 0, AutoButtonColor = false, Text = "", LayoutOrder = i})
            New("UICorner", {Parent = b, CornerRadius = UDim.new(0, 12)})
            local bs = New("UIStroke", {Parent = b, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
            local nl = label(b, name, 13, "text", true, {Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -16, 0, 16)})
            label(b, GAMES[name].desc, 9, "sub", false, {Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -16, 0, 12)})
            menuBest[name] = label(b, "", 9, "accent", true, {Position = UDim2.fromOffset(10, 33), Size = UDim2.new(1, -16, 0, 11)})
            local hover = false
            local function paintM()
                b.BackgroundColor3 = hover and Accent or T.card
                b.BackgroundTransparency = hover and 0.82 or 0.1
                bs.Color = hover and Accent or T.stroke; bs.Transparency = hover and 0.1 or 0.5
            end
            style(b, paintM)
            b.MouseEnter:Connect(function() hover = true; paintM() end)
            b.MouseLeave:Connect(function() hover = false; paintM() end)
            b.MouseButton1Click:Connect(function() startGame(name) end)
        end

        -- keyboard
        connect(UIS.InputBegan, function(i, gp)
            if gp or not arc.open or arc.min or not arc.keyFn or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
            local K = Enum.KeyCode
            local map = {[K.Up] = "up", [K.W] = "up", [K.Down] = "down", [K.S] = "down", [K.Left] = "left", [K.A] = "left", [K.Right] = "right", [K.D] = "right", [K.Space] = "action"}
            local d = map[i.KeyCode]
            if d then arc.keyFn(d) end
        end)

        -- minimise / close
        local function setMin(v)
            arc.min = v
            sRow.Visible = not v; stage.Visible = not v; ctl.Visible = (not v) and arc.ctlUsed
            minBtn.Visible = not v; maxBtn.Visible = v
        end
        minBtn.MouseButton1Click:Connect(function() setMin(true) end)
        maxBtn.MouseButton1Click:Connect(function() setMin(false) end)
        closeBtn.MouseButton1Click:Connect(function() if offs.arcade then offs.arcade() end end)

        featToggle(fa, "arcade", function()
            arc.open = true; setMin(false); win.Visible = true
            showMenu()
            loop("arcade", RunService.Heartbeat, function(dt)
                if S.anim then
                    local a = 0.5 + 0.5 * math.sin(os.clock() * 1.8)
                    wStroke.Color = T.stroke:Lerp(Accent, 0.35 + 0.65 * a); wStroke.Transparency = 0.45 - 0.35 * a
                end
                if arc.tickFn and not arc.min then
                    local ok, e = pcall(arc.tickFn, math.min(dt, 0.05))
                    if not ok then arc.tickFn = nil; toast("Game error: " .. tostring(e):sub(1, 70), "bad", 3) end
                end
            end)
        end, function()
            arc.open = false
            unloop("arcade"); stopGame(); win.Visible = false
        end)
    end

    -- 33. Anti-AFK
    local f33 = feature(tab, "AFK", "Anti-AFK", "Prevents the idle kick (virtual input)")
    featToggle(f33, "antiafk", function()
        loops.antiafk = LP.Idled:Connect(function()
            pcall(function()
                local VU = game:GetService("VirtualUser")
                VU:CaptureController()
                VU:ClickButton2(Vector2.new())
            end)
        end)
    end, function() unloop("antiafk") end)

    -- 34. Auto-Clicker
    local f34 = feature(tab, "AutoClick", "Auto-Clicker", "Clicks at your cursor, 1 - 30 per second")
    local ac = {on = false, cps = 10}
    stepper(f34.Right, 10, 1, 30, 1, function(v) ac.cps = v end)
    featToggle(f34, "autoclick", function()
        ac.on = true
        task.spawn(function()
            while ac.on do
                pcall(function()
                    if mouse1click then
                        mouse1click()
                    else
                        local VIM = game:GetService("VirtualInputManager")
                        local pos = UIS:GetMouseLocation()
                        VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                        VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
                    end
                end)
                task.wait(1 / ac.cps)
            end
        end)
    end, function() ac.on = false end)

    -- 35. Click Delete (local only)
    local f35 = feature(tab, "Trash", "Click Delete", "Click a part to remove it locally (Undo restores)")
    local deleted = {}
    button(f35.Right, "Undo", UDim2.fromOffset(52, 26), function()
        local last = table.remove(deleted)
        if last and last.part then last.part.Parent = last.parent toast("Restored", "good", 1.2) end
    end)
    featToggle(f35, "clickdelete", function()
        loops.clickdelete = UIS.InputBegan:Connect(function(i, gp)
            if gp then return end
            if i.UserInputType == MB1 or i.UserInputType == TOUCH then
                if not (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS.TouchEnabled) then return end
                local c = cam()
                if not c then return end
                local ray = c:ViewportPointToRay(i.Position.X, i.Position.Y)
                local params = RaycastParams.new()
                if LP.Character then params.FilterDescendantsInstances = {LP.Character} end
                local res = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
                if res and res.Instance and res.Instance:IsA("BasePart") and not res.Instance:IsA("Terrain") then
                    table.insert(deleted, {part = res.Instance, parent = res.Instance.Parent})
                    res.Instance.Parent = nil
                end
            end
        end)
    end, function() unloop("clickdelete") end)

    -- 36. Time of Day
    local f36 = feature(tab, "Sun", "Time of Day", "Set the clock time, optionally lock it")
    local tod = {v = math.floor(Lighting.ClockTime)}
    slider(f36.Body(), 0, 24, tod.v, function(v) tod.v = v; Lighting.ClockTime = v end, UDim2.new(1, -10, 0, 6))
    featToggle(f36, "timelock", function()
        loop("timelock", RunService.RenderStepped, function() if Lighting.ClockTime ~= tod.v then Lighting.ClockTime = tod.v end end)
    end, function() unloop("timelock") end)

    -- 37. Coordinates HUD
    local f37 = feature(tab, "Map", "Coordinates HUD", "Live X / Y / Z readout, tap Copy to grab it")
    local hud
    button(f37.Right, "Copy", UDim2.fromOffset(52, 26), function()
        local r = hrp()
        if r then clip(string.format("%.1f, %.1f, %.1f", r.Position.X, r.Position.Y, r.Position.Z)) end
    end)
    featToggle(f37, "coords", function()
        if not hud then
            hud = New("TextLabel", {Parent = gui, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.3, AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(220, 24), TextSize = 12, Font = Enum.Font.GothamBold, TextColor3 = WHITE, BorderSizePixel = 0, ZIndex = 30})
            New("UICorner", {Parent = hud, CornerRadius = UDim.new(0, 8)})
        end
        hud.Visible = true
        loop("coords", RunService.RenderStepped, function()
            local r = hrp()
            if r then local q = r.Position; hud.Text = string.format("X %.1f   Y %.1f   Z %.1f", q.X, q.Y, q.Z) end
        end)
    end, function() unloop("coords"); if hud then hud.Visible = false end end)

    -- 38. Server Info
    local f38 = feature(tab, "Info", "Server Info", "Place, players and job id")
    local info = label(f38.Body(), "", 11, "sub", false, {Size = UDim2.new(1, -4, 0, 30), TextWrapped = true, TextTruncate = Enum.TextTruncate.None})
    local function refreshInfo()
        info.Text = string.format("PlaceId %d   |   Players %d/%d   |   Job %s", game.PlaceId, #Players:GetPlayers(), Players.MaxPlayers, string.sub(game.JobId, 1, 8))
    end
    refreshInfo()
    button(f38.Right, "JobId", UDim2.fromOffset(52, 26), function() refreshInfo(); clip(game.JobId) end)
    button(f38.Right, "PlaceId", UDim2.fromOffset(60, 26), function() refreshInfo(); clip(tostring(game.PlaceId)) end)

    -- 39. Freeze Character
    local f39 = feature(tab, "Snow", "Freeze Character", "Anchors your root part in place")
    featToggle(f39, "freeze", function() local r = hrp() if r then r.Anchored = true end end,
        function() local r = hrp() if r then r.Anchored = false end end)

    -- 40. Mute Game Audio
    local f40 = feature(tab, "Mute", "Mute Game Audio", "Silences all Sound objects (restored when off)")
    local muted = {}
    featToggle(f40, "mute", function()
        local function mute(d)
            if d:IsA("Sound") then
                if muted[d] == nil then muted[d] = d.Volume end
                d.Volume = 0
            end
        end
        for _, d in ipairs(game:GetDescendants()) do mute(d) end
        loops.mute = game.DescendantAdded:Connect(mute)
    end, function()
        unloop("mute")
        for snd, v in pairs(muted) do if snd.Parent then snd.Volume = v end end
        table.clear(muted)
    end)

    -- NEW: Quick Notes
    local fnote = feature(tab, "Notes", "Quick Notes", "Scratchpad, saved to SILO_notes.txt")
    local nb = New("TextBox", {Parent = fnote.Body(), Size = UDim2.new(1, -10, 0, 70), Text = "", TextSize = 12, MultiLine = true, TextWrapped = true, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, BorderSizePixel = 0, PlaceholderText = "Type notes here..."})
    corner(nb, "s"); paintBG(nb, "input")
    New("UIPadding", {Parent = nb, PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 6)})
    style(nb, function() nb.TextColor3 = T.text; nb.PlaceholderColor3 = T.sub; nb.Font = fontR() end)
    if isfile and readfile and isfile("SILO_notes.txt") then pcall(function() nb.Text = readfile("SILO_notes.txt") end) end
    button(fnote.Right, "Save", UDim2.fromOffset(52, 26), function()
        if writefile then pcall(writefile, "SILO_notes.txt", nb.Text) toast("Notes saved", "good", 1.2) else toast("File saving not supported", "bad") end
    end, true)
    button(fnote.Right, "Copy", UDim2.fromOffset(52, 26), function() clip(nb.Text) end)

    -- NEW: Mini Executor
    local fex = feature(tab, "Code", "Mini Executor", "Run a Lua snippet in this session")
    local eb = New("TextBox", {Parent = fex.Body(), Size = UDim2.new(1, -10, 0, 70), Text = "", TextSize = 12, MultiLine = true, TextWrapped = true, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, BorderSizePixel = 0, PlaceholderText = "print('hello')"})
    corner(eb, "s"); paintBG(eb, "input")
    New("UIPadding", {Parent = eb, PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 6)})
    style(eb, function() eb.TextColor3 = T.text; eb.PlaceholderColor3 = T.sub; eb.Font = Enum.Font.Code end)
    button(fex.Right, "Run", UDim2.fromOffset(52, 26), function()
        if eb.Text == "" then toast("Nothing to run", "bad") return end
        if not loadstring then toast("loadstring is not supported by your executor", "bad") return end
        local fn, err = loadstring(eb.Text)
        if not fn then toast("Compile error: " .. toastErr(err), "bad") return end
        local ok, e = pcall(fn)
        if ok then toast("Executed", "good", 1.5) else toast("Runtime error: " .. toastErr(e), "bad") end
    end, true)
    button(fex.Right, "Clear", UDim2.fromOffset(52, 26), function() eb.Text = "" end)
end, "tools & helpers")

-- Sidebar footer: active count + All Off
do
    local foot = New("Frame", {Parent = sidebar, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 50), LayoutOrder = 100})
    list(foot, 4)
    local al = label(foot, "0 active", 10, "sub", true, {Size = UDim2.new(1, 0, 0, 14), TextXAlignment = Enum.TextXAlignment.Center})
    textIconButton(foot, "Close", "All Off", UDim2.new(1, 0, 0, 28), function()
        for _, f in pairs(offs) do pcall(f) end
        toast("All features off", "good", 1.5)
    end, false)
    updateActive = function()
        local n = 0
        for _, t in pairs(featureToggles) do if t.Get() then n += 1 end end
        al.Text = n .. " active"
    end
    updateActive()
end

selectHub("Movement")

------------------------------------------------------------------------
-- TAB: ANTI (protection features). Client-side: server-enforced effects can only be hidden or corrected locally.
------------------------------------------------------------------------
addHubTab("ANTI", "Shield", function(tab)
    local ord = 0
    local lastT = {}
    local function due(k, secs)
        if os.clock() - (lastT[k] or 0) < secs then return false end
        lastT[k] = os.clock()
        return true
    end
    local function head(text)
        ord += 1
        label(tab, string.upper(text), 11, "sub", true, {Size = UDim2.new(1, 0, 0, 20), LayoutOrder = ord})
    end
    local function anti(key, icon, title, desc, onFn, offFn)
        local f = feature(tab, icon, title, desc)
        ord += 1
        f.Frame.LayoutOrder = ord
        featToggle(f, key, onFn, offFn)
        return f
    end
    local DEBUFFS = {"poison", "debuff", "burn", "stun", "slow", "freeze", "blind", "curse", "bleed", "weak"}
    local function isDebuff(name)
        name = string.lower(name)
        for _, w in ipairs(DEBUFFS) do
            if string.find(name, w, 1, true) then return true end
        end
        return false
    end
    local prevKB, prevPush, safeCF, safeHP, fallingSeen = nil, nil, nil, nil, false
    local pushHit, touchRoot, touchConn = nil, nil, nil
    local COLL = "SILO_Players"
    local collT = 0
    local function setGroupFor(char, group)
        if not char then return end
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then pcall(function() d.CollisionGroup = group end) end
        end
    end
    local function collApply()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then setGroupFor(plr.Character, COLL) end
        end
    end
    local function ensureHook()
        local S = ENV.SILO_ANTI
        if S then return S end
        S = {kick = false, log = false, hooked = false}
        ENV.SILO_ANTI = S
        if hookmetamethod and getnamecallmethod and newcclosure then
            local old
            old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                local m = getnamecallmethod()
                if not (checkcaller and checkcaller()) then
                    if S.kick and m == "Kick" and self == LP then return nil end
                    if S.log and (m == "FireServer" or m == "InvokeServer") and typeof(self) == "Instance"
                        and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
                        local n = string.lower(self.Name)
                        if string.find(n, "log", 1, true) or string.find(n, "analytic", 1, true)
                            or string.find(n, "telemetry", 1, true) or string.find(n, "report", 1, true) then
                            return nil
                        end
                    end
                end
                return old(self, ...)
            end))
            S.hooked = true
        end
        return S
    end

    --------------------------------------------------------------------
    head("Movement & Physics")
    local afkConn
    anti("anti_afk", "Eye", "Anti-AFK / Anti-Idle", "Stops the Roblox idle disconnect", function()
        local vu = game:GetService("VirtualUser")
        afkConn = LP.Idled:Connect(function()
            pcall(function() vu:CaptureController(); vu:ClickButton2(Vector2.zero) end)
        end)
    end, function()
        if afkConn then afkConn:Disconnect(); afkConn = nil end
    end)

    anti("anti_void", "Feather", "Anti-Void", "Returns you to the last solid ground if you fall off the map", function()
        loop("anti_void", RunService.Heartbeat, function()
            local r, h = hrp(), hum()
            if not r or not h then return end
            if h.FloorMaterial ~= Enum.Material.Air then safeCF = r.CFrame end
            local lowY = (Workspace.FallenPartsDestroyHeight or -500) + 80
            if safeCF and (r.Position.Y < lowY or (safeCF.Position.Y - r.Position.Y) > 150) then
                r.CFrame = safeCF + Vector3.new(0, 4, 0)
                r.AssemblyLinearVelocity = Vector3.zero
            end
        end)
    end, function() unloop("anti_void") end)

    anti("anti_ragdoll", "Feather", "Anti-Ragdoll", "Stops the ragdoll and fall-down states", function()
        loop("anti_ragdoll", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            h.PlatformStand = false
            local st = h:GetState()
            if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
                h:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end)
    end, function()
        unloop("anti_ragdoll")
        local h = hum()
        if h then
            h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        end
    end)

    anti("anti_knockback", "Gravity", "Anti-Knockback / Anti-Velocity", "Cancels sudden sideways shoves", function()
        loop("anti_kb", RunService.Heartbeat, function()
            local r = hrp()
            if not r then return end
            local v = r.AssemblyLinearVelocity
            local prev = prevKB or v
            local dh = Vector3.new(v.X - prev.X, 0, v.Z - prev.Z)
            if dh.Magnitude > 120 then r.AssemblyLinearVelocity = Vector3.new(prev.X, v.Y, prev.Z) end
            prevKB = r.AssemblyLinearVelocity
        end)
    end, function() unloop("anti_kb"); prevKB = nil end)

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
        anti("anti_fling", "Rocket", "Anti-Fling", "Stops spin and launch velocity applied to your body", function()
            loop("anti_fling", RunService.Stepped, function() afStep(false) end)
        end, function() unloop("anti_fling"); afRestore() end)
    end

    anti("anti_push", "Gravity", "Anti-Slap / Anti-Push", "Cancels sideways pushes from another player touching you", function()
        loop("anti_push", RunService.Heartbeat, function()
            local r = hrp()
            if not r then return end
            if touchRoot ~= r then
                if touchConn then touchConn:Disconnect() end
                touchRoot = r
                touchConn = r.Touched:Connect(function(other)
                    local m = other:FindFirstAncestorOfClass("Model")
                    if m and m ~= LP.Character and Players:GetPlayerFromCharacter(m) then pushHit = os.clock() end
                end)
            end
            local v = r.AssemblyLinearVelocity
            if pushHit and prevPush and os.clock() - pushHit < 0.15 then
                r.AssemblyLinearVelocity = Vector3.new(prevPush.X, v.Y, prevPush.Z)
            end
            prevPush = r.AssemblyLinearVelocity
        end)
    end, function()
        unloop("anti_push")
        if touchConn then touchConn:Disconnect(); touchConn = nil end
        touchRoot, prevPush, pushHit = nil, nil, nil
    end)

    anti("anti_sit", "Feather", "Anti-Sit", "Stops seats from holding you and makes you jump off", function()
        loop("anti_sit", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            h:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            if h.SeatPart then h.Sit = false; h.Jump = true end
        end)
    end, function()
        unloop("anti_sit")
        local h = hum()
        if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end
    end)

    anti("anti_stun", "Tools", "Anti-Stun / Anti-Freeze", "Clears PlatformStand and physics-state freezes (your root is not unanchored)", function()
        loop("anti_stun", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            local flyOn = featureToggles.fly and featureToggles.fly.Get()
            if h.PlatformStand and not flyOn then h.PlatformStand = false end
            if h:GetState() == Enum.HumanoidStateType.Physics and not flyOn then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
        end)
    end, function() unloop("anti_stun") end)

    anti("anti_slow", "Speed", "Anti-Slow", "Keeps walk speed and jump power from dropping below the default", function()
        loop("anti_slow", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            if h.WalkSpeed < 16 then h.WalkSpeed = 16 end
            if h.UseJumpPower and h.JumpPower < 50 then h.JumpPower = 50 end
        end)
    end, function() unloop("anti_slow") end)

    anti("anti_fall", "Gravity", "Anti-Fall Damage", "Restores your health after a landing (display-side; the server may still apply damage)", function()
        loop("anti_fall", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            if h:GetState() == Enum.HumanoidStateType.Freefall then
                fallingSeen = true
            else
                if fallingSeen and safeHP and h.Health < safeHP then
                    pcall(function() h.Health = safeHP end)
                else
                    safeHP = h.Health
                end
                fallingSeen = false
            end
        end)
    end, function() unloop("anti_fall"); safeHP = nil; fallingSeen = false end)

    local grav = {val = 196.2, orig = nil}
    local fg = feature(tab, "Gravity", "Anti-Gravity (override)", "Forces your gravity to the slider value, ignoring game changes")
    ord += 1
    fg.Frame.LayoutOrder = ord
    local gravRow = New("Frame", {Parent = fg.Body(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24)})
    slider(gravRow, 0, 400, grav.val, function(v) grav.val = v end, UDim2.new(1, -20, 0, 8), UDim2.new(0, 10, 0.5, -4))
    featToggle(fg, "anti_grav", function()
        grav.orig = Workspace.Gravity
        loop("anti_grav", RunService.Heartbeat, function() Workspace.Gravity = grav.val end)
    end, function()
        unloop("anti_grav")
        if grav.orig then Workspace.Gravity = grav.orig; grav.orig = nil end
    end)

    anti("anti_coll", "Compass", "Anti-Clip / Anti-Collision", "Players pass through each other (client-side, your view only)", function()
        local PS = game:GetService("PhysicsService")
        pcall(function() PS:RegisterCollisionGroup(COLL) end)
        pcall(function() PS:CollisionGroupSetCollidable(COLL, COLL, false) end)
        collApply()
        loop("anti_coll", RunService.Heartbeat, function()
            if os.clock() - collT < 1 then return end
            collT = os.clock()
            collApply()
        end)
    end, function()
        unloop("anti_coll")
        for _, plr in ipairs(Players:GetPlayers()) do setGroupFor(plr.Character, "Default") end
    end)

    --------------------------------------------------------------------
    head("Combat & Status")
    anti("anti_god", "Verified", "Anti-Damage / Godmode", "Keeps your health topped up to max (local view)", function()
        loop("anti_god", RunService.Heartbeat, function()
            local h = hum()
            if h and h.Health > 0 and h.Health < h.MaxHealth then h.Health = h.MaxHealth end
        end)
    end, function() unloop("anti_god") end)

    anti("anti_death", "Verified", "Anti-Death / Anti-Kill", "Pulls your health back up when it reaches zero", function()
        loop("anti_death", RunService.Heartbeat, function()
            local h = hum()
            if h and h.Health <= 0 then h.Health = h.MaxHealth end
        end)
    end, function() unloop("anti_death") end)

    anti("anti_fire", "Tools", "Anti-Fire / Anti-Burn", "Removes fire and smoke effects attached to your character", function()
        loop("anti_fire", RunService.Heartbeat, function()
            if not due("fire", 0.5) then return end
            local c = LP.Character
            if not c then return end
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("Fire") or d:IsA("Smoke") then d:Destroy() end
            end
        end)
    end, function() unloop("anti_fire") end)

    anti("anti_drown", "Feather", "Anti-Drown", "Turns off the built-in swimming state (games with custom drowning timers still apply)", function()
        loop("anti_drown", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            h:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
            if h:GetState() == Enum.HumanoidStateType.Swimming then h:ChangeState(Enum.HumanoidStateType.Running) end
        end)
    end, function()
        unloop("anti_drown")
        local h = hum()
        if h then h:SetStateEnabled(Enum.HumanoidStateType.Swimming, true) end
    end)

    anti("anti_debuff", "Tools", "Anti-Poison / Anti-Debuff", "Removes poison, burn, slow, stun, blind and similar debuff values", function()
        loop("anti_debuff", RunService.Heartbeat, function()
            if not due("debuff", 0.5) then return end
            local c = LP.Character
            if not c then return end
            for name in pairs(c:GetAttributes()) do
                if isDebuff(name) then c:SetAttribute(name, nil) end
            end
            for _, d in ipairs(c:GetChildren()) do
                if (d:IsA("BoolValue") or d:IsA("NumberValue") or d:IsA("IntValue") or d:IsA("StringValue")) and isDebuff(d.Name) then
                    d:Destroy()
                end
            end
        end)
    end, function() unloop("anti_debuff") end)

    anti("anti_grab", "Key", "Anti-Grab / Anti-Carry", "Breaks welds and constraints that link your body to another player", function()
        loop("anti_grab", RunService.Heartbeat, function()
            if not due("grab", 0.2) then return end
            local mine = LP.Character
            if not mine then return end
            local function otherPlayerPart(p)
                if not p then return false end
                local m = p:FindFirstAncestorOfClass("Model")
                return m ~= nil and m ~= mine and Players:GetPlayerFromCharacter(m) ~= nil
            end
            local chars = {mine}
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and plr.Character then table.insert(chars, plr.Character) end
            end
            for _, c in ipairs(chars) do
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("WeldConstraint") or d:IsA("Weld") or d:IsA("RopeConstraint") or d:IsA("BallSocketConstraint") then
                        local p0, p1 = d.Part0, d.Part1
                        local mine0, mine1 = p0 and p0:IsDescendantOf(mine), p1 and p1:IsDescendantOf(mine)
                        if (mine0 and otherPlayerPart(p1)) or (mine1 and otherPlayerPart(p0)) then d:Destroy() end
                    end
                end
            end
        end)
    end, function() unloop("anti_grab") end)

    anti("anti_aim", "Compass", "Anti-Aim / Anti-Lock", "Turns your body to random angles so aim prediction misses (visual)", function()
        loop("anti_aim", RunService.Heartbeat, function()
            if not due("aim", 0.12) then return end
            local r = hrp()
            if not r then return end
            r.CFrame = CFrame.new(r.Position) * CFrame.Angles(0, math.rad(math.random(0, 359)), 0)
        end)
    end, function() unloop("anti_aim") end)

    --------------------------------------------------------------------
    head("Visual & Camera")
    anti("anti_blind", "Eye", "Anti-Blind / Anti-Flash", "Hides full-screen white flash overlays and resets flash brightness", function()
        loop("anti_blind", RunService.Heartbeat, function()
            if not due("blind", 0.3) then return end
            local pg = LP:FindFirstChildOfClass("PlayerGui")
            if pg then
                for _, g in ipairs(pg:GetDescendants()) do
                    if (g:IsA("Frame") or g:IsA("ImageLabel")) and g.Visible and g.Size.X.Scale >= 0.95 and g.Size.Y.Scale >= 0.95
                        and g.BackgroundTransparency < 0.5 and (g.BackgroundColor3.R + g.BackgroundColor3.G + g.BackgroundColor3.B) > 2.6
                        and g:FindFirstAncestorOfClass("ScreenGui") ~= gui then
                        g.BackgroundTransparency = 1
                        if g:IsA("ImageLabel") then g.ImageTransparency = 1 end
                    end
                end
            end
            for _, e in ipairs(Lighting:GetChildren()) do
                if e:IsA("ColorCorrectionEffect") and e.Brightness > 0.3 then e.Brightness = 0 end
            end
        end)
    end, function() unloop("anti_blind") end)

    local blurOff = {}
    anti("anti_blur", "Zoom", "Anti-Blur", "Turns off blur and depth-of-field effects", function()
        loop("anti_blur", RunService.Heartbeat, function()
            if not due("blur", 0.5) then return end
            for _, parent in ipairs({Lighting, cam()}) do
                if parent then
                    for _, e in ipairs(parent:GetChildren()) do
                        if (e:IsA("BlurEffect") or e:IsA("DepthOfFieldEffect")) and e.Enabled then
                            e.Enabled = false
                            blurOff[e] = true
                        end
                    end
                end
            end
        end)
    end, function()
        unloop("anti_blur")
        for e in pairs(blurOff) do pcall(function() e.Enabled = true end) end
        table.clear(blurOff)
    end)

    local fogSaved = nil
    anti("anti_fog", "Eye", "Anti-Fog", "Removes fog and atmosphere haze", function()
        fogSaved = {s = Lighting.FogStart, e = Lighting.FogEnd, atm = {}}
        loop("anti_fog", RunService.Heartbeat, function()
            if not due("fog", 0.5) then return end
            Lighting.FogStart, Lighting.FogEnd = 100000, 100000
            for _, a in ipairs(Lighting:GetChildren()) do
                if a:IsA("Atmosphere") then
                    if fogSaved.atm[a] == nil then fogSaved.atm[a] = a.Density end
                    a.Density = 0
                end
            end
        end)
    end, function()
        unloop("anti_fog")
        if fogSaved then
            Lighting.FogStart, Lighting.FogEnd = fogSaved.s, fogSaved.e
            for a, d in pairs(fogSaved.atm) do pcall(function() a.Density = d end) end
            fogSaved = nil
        end
    end)

    anti("anti_shake", "Freecam", "Anti-Shake / Anti-Recoil", "Removes camera roll and shake (game-scripted recoil may still show)", function()
        pcall(function()
            RunService:BindToRenderStep("SILO_AntiShake", Enum.RenderPriority.Camera.Value + 2, function()
                local c = cam()
                if not c then return end
                local p = c.CFrame.Position
                c.CFrame = CFrame.lookAt(p, p + c.CFrame.LookVector)
            end)
        end)
    end, function() pcall(function() RunService:UnbindFromRenderStep("SILO_AntiShake") end) end)

    anti("anti_camlock", "Eye", "Anti-Camera Lock", "Keeps the camera on your character in Custom mode (turn off while spectating)", function()
        loop("anti_camlock", RunService.Heartbeat, function()
            local c, h = cam(), hum()
            if not c then return end
            if c.CameraType ~= Enum.CameraType.Custom then c.CameraType = Enum.CameraType.Custom end
            if h and c.CameraSubject ~= h then c.CameraSubject = h end
        end)
    end, function() unloop("anti_camlock") end)

    --------------------------------------------------------------------
    head("Security & Session")
    anti("anti_kick", "Server", "Anti-Kick", "Blocks Kick calls the game makes from its own client scripts (server kicks cannot be blocked)", function()
        local S = ensureHook()
        S.kick = true
        if not S.hooked then toast("Your executor does not support hooks", "bad") end
    end, function() if ENV.SILO_ANTI then ENV.SILO_ANTI.kick = false end end)

    anti("anti_log", "Keyless", "Anti-Log / Anti-Chat Log", "Blocks game remotes that send logs, reports or analytics (chat history is not hidden)", function()
        local S = ensureHook()
        S.log = true
        if not S.hooked then toast("Your executor does not support hooks", "bad") end
    end, function() if ENV.SILO_ANTI then ENV.SILO_ANTI.log = false end end)

    local staffConn
    local staffGroup, staffMin = 0, 1
    local fs = feature(tab, "User", "Anti-Staff / Anti-Admin", "Enter a staff group ID. If someone at or above the rank joins, you get an alert and rejoin a new server")
    ord += 1
    fs.Frame.LayoutOrder = ord
    local staffRow = New("Frame", {Parent = fs.Body(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28)})
    list(staffRow, 6, Enum.FillDirection.Horizontal)
    local gBox = textbox(staffRow, "", UDim2.new(0.5, -3, 1, 0), {PlaceholderText = "Group ID"})
    local rBox = textbox(staffRow, "1", UDim2.new(0.5, -3, 1, 0), {PlaceholderText = "Min rank"})
    local function checkPlayer(plr)
        if plr == LP or staffGroup == 0 then return end
        task.spawn(function()
            local ok, rank = pcall(function() return plr:GetRankInGroup(staffGroup) end)
            if ok and rank and rank >= staffMin then
                toast("Staff detected: " .. plr.Name .. " (rank " .. rank .. ") - rejoining", "bad", 4)
                task.wait(0.5)
                pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
            end
        end)
    end
    local tgStaff
    tgStaff = featToggle(fs, "anti_staff", function()
        staffGroup = tonumber(gBox.Text) or 0
        staffMin = tonumber(rBox.Text) or 1
        if staffGroup == 0 then
            toast("Enter a staff group ID first", "bad")
            tgStaff.Off()
            return
        end
        for _, p in ipairs(Players:GetPlayers()) do checkPlayer(p) end
        staffConn = Players.PlayerAdded:Connect(checkPlayer)
    end, function()
        if staffConn then staffConn:Disconnect(); staffConn = nil end
    end)

    local crashConn
    anti("anti_crash", "Trash", "Anti-Crash", "Caps new particle and sound spam in the workspace (partial protection)", function()
        crashConn = Workspace.DescendantAdded:Connect(function(d)
            if d:IsA("ParticleEmitter") and d.Rate > 300 then d.Rate = 300 end
            if d:IsA("Sound") and d.Volume > 10 then d.Volume = 1 end
        end)
    end, function()
        if crashConn then crashConn:Disconnect(); crashConn = nil end
    end)
end, "Protection and anti-features")

------------------------------------------------------------------------
-- TAB: FLING (pick a player, fling them, tune power) - ported from the sources script
------------------------------------------------------------------------
addHubTab("Fling", "Fly", function(tab)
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
addHubTab("Animations", "Play", function(tab)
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
-- 5. CLOUD SCRIPTS (ScriptBlox)
------------------------------------------------------------------------
local BASE = "https://scriptblox.com"

local MOCK = {
    {title = "Universal Fly GUI (Sample)", game = "Universal", verified = true, key = false, code = 'print("SILO sample: Fly")', views = 12400},
    {title = "Infinite Yield (Sample)", game = "Universal", verified = true, key = false, code = 'print("SILO sample: Admin")', views = 98000},
    {title = "Auto Farm Hub (Sample)", game = "Blox Game", verified = false, key = true, code = 'print("SILO sample: Auto Farm")', views = 5300},
    {title = "ESP + Aimbot Lite (Sample)", game = "Shooter Game", verified = false, key = false, code = 'print("SILO sample: ESP")', views = 8100},
    {title = "Simulator Gems (Sample)", game = "Simulator X", verified = true, key = true, code = 'print("SILO sample: Gems")', views = 2900},
    {title = "Teleport Menu (Sample)", game = "Universal", verified = false, key = false, code = 'print("SILO sample: TP")', views = 1700},
}

local function normalize(item)
    local g = item.game
    return {
        title = item.title or "Untitled",
        game = (type(g) == "table" and g.name) or "Universal",
        img = type(g) == "table" and g.imageUrl or nil,
        verified = item.verified == true,
        key = item.key == true,
        code = item.script,
        views = item.views or 0,
        likes = item.likeCount or 0,
    }
end

local function decodeScripts(body)
    if not body then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or type(data) ~= "table" or type(data.result) ~= "table" then return nil end
    local arr = data.result.scripts or data.result.script or data.result
    if type(arr) ~= "table" then return nil end
    local out = {}
    for _, it in ipairs(arr) do if type(it) == "table" then table.insert(out, normalize(it)) end end
    return out
end

local function fetchScripts(mode, query)
    local res
    if query and query ~= "" then
        res = decodeScripts(httpGet(BASE .. "/api/script/search?q=" .. HttpService:UrlEncode(query) .. "&max=20"))
    elseif mode == "Trending" then
        res = decodeScripts(httpGet(BASE .. "/api/script/trending"))
    elseif mode == "Best" then
        res = {}
        for page = 1, 2 do
            local part = decodeScripts(httpGet(BASE .. "/api/script/fetch?page=" .. page .. "&max=20"))
            if part then for _, s in ipairs(part) do table.insert(res, s) end end
        end
        table.sort(res, function(a, b) return (a.views + a.likes * 10) > (b.views + b.likes * 10) end)
        if #res > 20 then for i = #res, 21, -1 do res[i] = nil end end
        if #res == 0 then res = nil end
    else
        res = decodeScripts(httpGet(BASE .. "/api/script/fetch?page=1&max=20"))
    end
    if not res or #res == 0 then return MOCK, true end
    return res, false
end

-- Thumbnail download (needs executor file functions; otherwise a symbol placeholder stays visible)
local function loadThumb(img, placeholder, rel)
    if not rel or not (writefile and getcustomasset) then return end
    task.spawn(function()
        pcall(function()
            local url = rel:sub(1, 4) == "http" and rel or (BASE .. rel)
            local name = "silo_" .. (url:sub(-18):gsub("%W", "_")) .. ".png"
            local body = httpGet(url)
            if not body then return end
            writefile(name, body)
            img.ImageTransparency = 0; img.ImageColor3 = Color3.new(1, 1, 1)
            img.Image = getcustomasset(name)
            placeholder.Visible = false
        end)
    end)
end

local function runScript(code)
    if not code or code == "" then toast("This entry has no script body", "bad") return end
    local fn, err = loadstring(code)
    if not fn then toast("Compile error: " .. toastErr(err), "bad") return end
    local ok, e = pcall(fn)
    if ok then toast("Script executed", "good") else toast("Runtime error: " .. toastErr(e), "bad") end
end
local function copyText(txt)
    local c = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if c and txt then pcall(c, txt) toast("Copied to clipboard", "good") else toast("Clipboard not supported", "bad") end
end

local function badge(parent, text, col, order, iconName)
    local f = New("Frame", {Parent = parent, Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = col,
        BackgroundTransparency = 0.8, BorderSizePixel = 0, LayoutOrder = order})
    New("UICorner", {Parent = f, CornerRadius = UDim.new(0, 8)})
    New("UIStroke", {Parent = f, Color = col, Thickness = 1, Transparency = 0.4})
    New("UIPadding", {Parent = f, PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8)})
    list(f, 4, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    local ic = drawIcon(f, iconName or "Verified", 12, col)
    ic.LayoutOrder = 1
    New("TextLabel", {Parent = f, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, Text = text,
        TextSize = 10, Font = Enum.Font.GothamBold, TextColor3 = col, LayoutOrder = 2})
    return f
end

local function thumbFrame(parent, size, pos)
    local bg = New("Frame", {Parent = parent, Size = size, Position = pos, BorderSizePixel = 0, BackgroundColor3 = WHITE})
    corner(bg, "s")
    local g = New("UIGradient", {Parent = bg, Rotation = 45})
    style(bg, function() g.Color = ColorSequence.new(Accent:Lerp(T.card, 0.6), T.card:Lerp(T.bg, 0.35)) end)
    local th = New("ImageLabel", {Parent = parent, Size = size, Position = pos, BackgroundTransparency = 1, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop,
        ImageColor3 = WHITE, ImageTransparency = 0, ZIndex = 3})
    corner(th, "s")
    th.Changed:Connect(function(prop)
        if prop == "Image" and th.Image ~= "" then
            bg.Visible = false -- hide the tinted backing so nothing darkens the picture
            th.ImageColor3 = WHITE; th.ImageTransparency = 0; th.BackgroundTransparency = 1
        end
    end)
    return th
end

local function scriptCard(parent, d, compact)
    local c = card(parent, UDim2.new(1, 0, 0, compact and 50 or 78))
    c.Active = false
    local x = 8
    if not compact then
        local th = thumbFrame(c, UDim2.fromOffset(62, 62), UDim2.fromOffset(8, 8))
        local ph = drawIcon(th, "Game", 28, "sub", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
        loadThumb(th, ph, d.img)
        x = 78
    end
    local nameW = compact and -(x + 84) or -(x + 8)
    label(c, d.title, compact and 12 or 13, "text", true, {Position = UDim2.fromOffset(x, compact and 5 or 7), Size = UDim2.new(1, nameW, 0, 18)})
    local row = New("Frame", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(x, compact and 27 or 29), Size = UDim2.new(1, nameW, 0, 18)})
    list(row, 5, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    if d.verified then
        badge(row, "Verified", C3(29, 161, 242), 1, "Verified")
    end
    if d.key then badge(row, "Key System", BAD, 2, "Key") else badge(row, "Keyless", GOOD, 2, "Keyless") end
    if not compact then
        local meta = New("Frame", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(x, 56), Size = UDim2.new(1, -(x + 170), 0, 14)})
        list(meta, 4, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
        local mi = drawIcon(meta, "Game", 12, "sub"); mi.LayoutOrder = 1
        local gl = label(meta, d.game, 10, "sub", false, {Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2})
        New("UISizeConstraint", {Parent = gl, MaxSize = Vector2.new(150, 14)})
        local vi = drawIcon(meta, "Eye", 12, "sub"); vi.LayoutOrder = 3
        label(meta, tostring(d.views), 10, "sub", false, {Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 4})
        textIconButton(c, "Play", "Execute", UDim2.fromOffset(84, 26), function() runScript(d.code) end, true, {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -84, 1, -7)})
        textIconButton(c, "Copy", "Copy", UDim2.fromOffset(68, 26), function() copyText(d.code) end, false, {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -7)})
    else
        iconButton(c, "Play", UDim2.fromOffset(34, 28), function() runScript(d.code) end, true, 14, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0)})
        iconButton(c, "Copy", UDim2.fromOffset(34, 28), function() copyText(d.code) end, false, 14, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0)})
    end
    return c
end

local function scriptTile(parent, d, w, h)
    local c = card(parent, UDim2.fromOffset(w, h))
    c.Active = false
    local thH = math.floor(h * 0.42)
    local th = thumbFrame(c, UDim2.fromOffset(w - 12, thH), UDim2.fromOffset(6, 6))
    local ph = drawIcon(th, "Game", 26, "sub", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
    loadThumb(th, ph, d.img)
    label(c, d.title, 12, "text", true, {Position = UDim2.fromOffset(8, thH + 10), Size = UDim2.new(1, -16, 0, 16)})
    local row = New("Frame", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(8, thH + 30), Size = UDim2.new(1, -16, 0, 20)})
    list(row, 4, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    if d.verified then badge(row, "Verified", C3(29, 161, 242), 1, "Verified") end
    if d.key then badge(row, "Key System", BAD, 2, "Key") else badge(row, "Keyless", GOOD, 2, "Keyless") end
    textIconButton(c, "Play", "Execute", UDim2.new(1, -54, 0, 26), function() runScript(d.code) end, true, {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -6)})
    iconButton(c, "Copy", UDim2.fromOffset(34, 26), function() copyText(d.code) end, false, 14, {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -6, 1, -6)})
    return c
end

local function fillScripts(scroll, status, mode, query, compact)
    local token = {}
    scroll:SetAttribute("tok", (scroll:GetAttribute("tok") or 0) + 1)
    local mine = scroll:GetAttribute("tok")
    for _, c in ipairs(scroll:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    status.Text = "Loading..."
    task.spawn(function()
        local items, mocked = fetchScripts(mode, query)
        if scroll:GetAttribute("tok") ~= mine then return end
        status.Text = mocked and "HTTP unavailable - showing sample entries" or ""
        for i, d in ipairs(items) do
            local c = scriptCard(scroll, d, compact)
            c.LayoutOrder = i
            if i % 5 == 0 then task.wait() end
        end
    end)
end


end

-- ===== HOME: real FPS (rendered frames per second), real ping (server Data Ping), server info and quick actions =====
do
    local homeTf = newTabFrame()
    addHubButton("Home", "Home", homeTf)
    local Stats = game:GetService("Stats")
    local TeleportService = game:GetService("TeleportService")
    local MarketplaceService = game:GetService("MarketplaceService")
    local startedAt = os.clock()

    -- live numbers: FPS and ping
    local row = New("Frame", {Parent = homeTf, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 84), LayoutOrder = 1})
    local function statBox(xScale, offset, title)
        local box = card(row, UDim2.new(0.5, -5, 1, 0), {Position = UDim2.new(xScale, offset, 0, 0)})
        label(box, title, 11, "sub", false, {Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 16), TextXAlignment = Enum.TextXAlignment.Left})
        return label(box, "--", 24, "text", true, {Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 34), TextXAlignment = Enum.TextXAlignment.Left})
    end
    local fpsValue = statBox(0, 0, "FPS")
    local pingValue = statBox(0.5, 5, "PING")

    -- server info
    local info = card(homeTf, UDim2.new(1, 0, 0, 0), {AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2})
    pad(info, 12); list(info, 6)
    local function infoRow(order, title)
        local r = New("Frame", {Parent = info, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = order})
        label(r, title, 11, "sub", false, {Size = UDim2.new(0.45, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Left})
        return label(r, "...", 12, "text", true, {Position = UDim2.new(0.45, 0, 0, 0), Size = UDim2.new(0.55, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right})
    end
    local placeValue = infoRow(1, "Game")
    local playersValue = infoRow(2, "Players in server")
    local serverValue = infoRow(3, "Server")
    local timeValue = infoRow(4, "Local time")
    local sessionValue = infoRow(5, "Session")
    local executorValue = infoRow(6, "Executor")
    serverValue.Text = string.sub(game.JobId ~= "" and game.JobId or "Studio", 1, 8) .. "..."
    local okExec, exec = pcall(function() return identifyexecutor and identifyexecutor() end)
    executorValue.Text = (okExec and exec) and tostring(exec) or "unknown"
    task.spawn(function()
        local ok, product = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
        if ok and product and placeValue.Parent then placeValue.Text = product.Name end
    end)

    -- quick actions
    local actions = New("Frame", {Parent = homeTf, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 3})
    list(actions, 8, Enum.FillDirection.Horizontal)
    button(actions, "Rejoin", UDim2.new(0.5, -4, 1, 0), function()
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
    end)
    button(actions, "Copy Job ID", UDim2.new(0.5, -4, 1, 0), function()
        local copy = setclipboard or toclipboard
        if copy then pcall(copy, game.JobId); toast("Job ID copied", "good", 1.5)
        else toast("Clipboard not supported", "bad") end
    end)

    -- FPS = frames rendered in the last half second; ping = server Data Ping; the rest refresh once a second
    local frames, t0, tick = 0, os.clock(), 0
    RunService.RenderStepped:Connect(function(dt)
        frames += 1
        tick += dt
        local now = os.clock()
        if now - t0 >= 0.5 then
            local fps = math.floor(frames / (now - t0) + 0.5)
            frames, t0 = 0, now
            if fpsValue.Parent then fpsValue.Text = tostring(fps) end
            local ok, ms = pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
            if pingValue.Parent then pingValue.Text = ok and (tostring(ms) .. " ms") or "n/a" end
        end
        if tick >= 1 then
            tick = 0
            if playersValue.Parent then playersValue.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers end
            if timeValue.Parent then timeValue.Text = os.date("%H:%M:%S") end
            if sessionValue.Parent then
                local s = math.floor(now - startedAt)
                sessionValue.Text = string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
            end
        end
    end)
end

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
