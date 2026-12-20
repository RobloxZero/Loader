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
    TabSide = "Right", -- where the tab list (Brookhaven tabs, Settings) sits: "Right" or "Left"
}
local LOGO = "rbxassetid://" .. Config.LogoId
-- Games supported by SILO (shown in Home -> "SILO games supported").
-- Source = the game script (embedded). Brookhaven features become the sidebar tabs.
Config.Games = {
    {Key = "BROOKHAVEN", Name = "BROOKHAVEN", Blurb = "Brookhaven RP", Source = [==[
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
local sidebarPanel = frame(hubPage, "panel", UDim2.new(0, 124, 1, 0), {Position = TAB_RIGHT and UDim2.new(1, -124, 0, 0) or UDim2.new(0, 0, 0, 0)})
-- tab list scrolls when there are more tabs than fit (Settings stays last, at the bottom of the list)
local sidebar = New("ScrollingFrame", {Parent = sidebarPanel, Name = "TabList", BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3, ScrollBarImageColor3 = T.sub, ScrollingDirection = Enum.ScrollingDirection.Y,
    ElasticBehavior = Enum.ElasticBehavior.Never, ClipsDescendants = true})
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
-- BROOKHAVEN RP. The Brookhaven module runs hidden (embedded mode) and every one of its
-- categories becomes a tab in the sidebar. Settings follows below them.
------------------------------------------------------------------------
do
    local bh = Config.Games[1]
    -- category page name -> icon, short sidebar name
    local BH_ICONS = {
        Information = "Search", Shaders = "Palette", ["Avatar Effects / Fires / Smokes"] = "Feather",
        Avatar = "User", ["Troll Players / Anti Tools / Sign"] = "Fly", Props = "Game",
        ["Name & Bio"] = "Copy", Music = "Play", House = "Home", Vehicles = "Speed",
        ["Items / Tools"] = "Tools", Teleports = "ClickTP",
    }
    local BH_SHORT = {
        Information = "Info", ["Avatar Effects / Fires / Smokes"] = "Effects",
        ["Troll Players / Anti Tools / Sign"] = "Troll", ["Items / Tools"] = "Items",
    }
    local BH_ORDER = {"Information", "Shaders", "Avatar Effects / Fires / Smokes", "Avatar",
        "Troll Players / Anti Tools / Sign", "Props", "Name & Bio", "Music", "House", "Vehicles",
        "Items / Tools", "Teleports"}
    local mmvKeyN = 0
    local st

    if not loadstring then
        toast("loadstring is not supported by your executor", "bad")
    else
        local fn, err = loadstring(bh.Source)
        if not fn then
            toast("Brookhaven compile error: " .. toastErr(err), "bad")
        else
            ENV.SILO_EMBED = true
            ENV.SILO_GAME_API = nil
            ENV.SILO_NOTIFY = function(msg) toast(msg, nil, 2.5) end
            local ok, e = pcall(fn)
            ENV.SILO_EMBED = nil
            if not ok then
                toast("Brookhaven runtime error: " .. toastErr(e), "bad")
            else
                local api = ENV.SILO_GAME_API or ENV.ForgeMM2
                ENV.SILO_GAME_API = nil
                if api and type(api.Features) == "table" then
                    st = {features = api.Features, refreshers = {}}
                else
                    toast("Brookhaven did not expose its features", "bad")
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
            -- "All off" / Panic / unload switch the Brookhaven toggles off too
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
        for _, n in ipairs(bh.HideCategories or {}) do hidden[n] = true end
        local byName, seen = {}, {}
        for _, f in ipairs(st.features) do
            if not hidden[f.page] then
                local g = byName[f.page]
                if not g then g = {name = f.page, items = {}}; byName[f.page] = g; table.insert(seen, g) end
                table.insert(g.items, f)
            end
        end
        -- tab order: BH_ORDER first, anything else, Extras last
        local ordered, used = {}, {}
        for _, n in ipairs(BH_ORDER) do
            if byName[n] then table.insert(ordered, byName[n]); used[n] = true end
        end
        for _, g in ipairs(seen) do
            if not used[g.name] and g.name ~= "Extras" then table.insert(ordered, g); used[g.name] = true end
        end
        if byName.Extras then table.insert(ordered, byName.Extras) end

        for _, g in ipairs(ordered) do
            local tabName = BH_SHORT[g.name] or g.name
            addHubTab(tabName, BH_ICONS[g.name] or "Game", function(tab)
                for fi, f in ipairs(g.items) do
                    local c = featureRow(tab, f, fi, st)
                    if c and f.kind ~= "info" and f.kind ~= "grid" then
                        featureCount += 1
                        table.insert(featureCards, {card = c, parent = tab, title = f.label, desc = g.name})
                    end
                end
            end, g.name)
            hubOnSelect[tabName] = function()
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
    if ENV.SILO_BROOKHAVEN and ENV.SILO_BROOKHAVEN.Unload then pcall(ENV.SILO_BROOKHAVEN.Unload) end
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
