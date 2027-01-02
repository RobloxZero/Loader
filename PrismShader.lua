-- Prism Shaders (one-shot): executes once and applies every look at the same time.
-- Running it again first restores the previous run, so nothing stacks.
-- Client-side visuals only.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local env = (getgenv and getgenv()) or _G

if env.PrismShadersUnload then pcall(env.PrismShadersUnload) end

local rgb = Color3.fromRGB
local terrain = workspace.Terrain

local CONFIG = {
	glossMultiplier = 1,                           -- scales every material's gloss reflectance
	wetReflectance = 0.14,                         -- reflectance added to horizontal floors
	batchSize = 200,                               -- parts handled per frame while sweeping the workspace
	qualityLevel = Enum.QualityLevel.Level21,      -- rendering quality used by Max Mesh Detail
}

local connections = {}    -- RBXScriptConnections, disconnected on unload
local createdEffects = {} -- instances added to Lighting, destroyed on unload
local saved = {}          -- [object] = {property = original value}

-- Sets a property and remembers its first original value so unload can restore it
local function setProp(object, property, value)
	local store = saved[object]
	if not store then
		store = {}
		saved[object] = store
	end
	if store[property] == nil then
		local ok, current = pcall(function() return object[property] end)
		if not ok then return end
		store[property] = current
	end
	pcall(function() object[property] = value end)
end

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function addEffect(class, props)
	local effect = make(class, props, Lighting)
	table.insert(createdEffects, effect)
end

---------------------------------------------------------------- Workspace sweeps (batched)
-- Runs handle() on every existing and newly added descendant, CONFIG.batchSize per frame.
local Pipeline = {}
Pipeline.__index = Pipeline

function Pipeline.new(handle)
	return setmetatable({handle = handle, queue = {}, head = 1, running = false, alive = true}, Pipeline)
end

function Pipeline:drain()
	local done = 0
	while self.alive and self.head <= #self.queue do
		pcall(self.handle, self.queue[self.head])
		self.head += 1
		done += 1
		if done % CONFIG.batchSize == 0 then task.wait() end
	end
	table.clear(self.queue)
	self.head, self.running = 1, false
end

function Pipeline:push(item)
	if not self.alive then return end
	table.insert(self.queue, item)
	if not self.running then
		self.running = true
		task.spawn(self.drain, self)
	end
end

function Pipeline:stop()
	self.alive = false
	if not self.running then table.clear(self.queue) end
end

-- Returns a function that stops the sweep and its DescendantAdded listener
local function sweep(handle)
	local pipe = Pipeline.new(handle)
	local connection = workspace.DescendantAdded:Connect(function(item) pipe:push(item) end)
	for _, item in ipairs(workspace:GetDescendants()) do pipe:push(item) end
	return function()
		connection:Disconnect()
		pipe:stop()
	end
end

---------------------------------------------------------------- Realistic engine style + Future lighting
local styleSaved, techSaved, warnedTech = nil, nil, false

local function setRealisticStyle(on)
	if not (sethiddenproperty and gethiddenproperty) then return end
	pcall(function()
		if on then
			styleSaved = styleSaved or {
				gethiddenproperty(Lighting, "LightingStyle"),
				gethiddenproperty(Lighting, "PrioritizeLightingQuality"),
			}
			sethiddenproperty(Lighting, "LightingStyle", Enum.LightingStyle.Realistic)
			sethiddenproperty(Lighting, "PrioritizeLightingQuality", true)
		elseif styleSaved then
			sethiddenproperty(Lighting, "LightingStyle", styleSaved[1])
			sethiddenproperty(Lighting, "PrioritizeLightingQuality", styleSaved[2])
			styleSaved = nil
		end
	end)
end

-- Most clients make Technology read-only, so try a direct write, then the hidden-property API
local function setFuture(on)
	local ok = pcall(function()
		if on then
			if techSaved == nil then techSaved = Lighting.Technology end
			Lighting.Technology = Enum.Technology.Future
		elseif techSaved ~= nil then
			Lighting.Technology = techSaved
			techSaved = nil
		end
	end)
	if not ok and sethiddenproperty and gethiddenproperty then
		ok = pcall(function()
			if on then
				if techSaved == nil then techSaved = gethiddenproperty(Lighting, "Technology") end
				sethiddenproperty(Lighting, "Technology", Enum.Technology.Future)
			elseif techSaved ~= nil then
				sethiddenproperty(Lighting, "Technology", techSaved)
				techSaved = nil
			end
		end)
	end
	if not ok and not warnedTech then
		warnedTech = true
		warn("Prism Shaders: this executor cannot change Lighting.Technology, skipping")
	end
end

---------------------------------------------------------------- Glossy surfaces
-- Reflectance is the only value changed here. Several passes (gloss, wet floors)
-- can touch one part, so each part keeps its original value once and takes the
-- highest value any active pass asks for.
local glossOn, wetOn = false, false
local stopGloss, stopWet
local reflectOrig = {} -- part -> original Reflectance
local reflectWant = {} -- part -> {[pass] = value}

local function applyReflect(part)
	local want = reflectWant[part]
	if not want then return end
	local value = reflectOrig[part]
	for _, v in pairs(want) do
		if v > value then value = v end
	end
	pcall(function() part.Reflectance = math.min(1, value) end)
end

local function setReflectWant(part, pass, value)
	local want = reflectWant[part]
	if value == nil then
		if not want or want[pass] == nil then return end
		want[pass] = nil
		if next(want) == nil then
			local original = reflectOrig[part]
			reflectWant[part], reflectOrig[part] = nil, nil
			pcall(function() part.Reflectance = original end)
		else
			applyReflect(part)
		end
		return
	end
	if not want then
		want = {}
		reflectWant[part] = want
		reflectOrig[part] = part.Reflectance
	end
	want[pass] = value
	applyReflect(part)
end

local function clearReflectPass(pass)
	local parts = {}
	for part, want in pairs(reflectWant) do
		if want[pass] ~= nil then table.insert(parts, part) end
	end
	for _, part in ipairs(parts) do setReflectWant(part, pass, nil) end
end

local SHINE = {}
for _, entry in ipairs({
	{"SmoothPlastic", 0.18}, {"Plastic", 0.12}, {"Metal", 0.45}, {"DiamondPlate", 0.35},
	{"Foil", 0.6}, {"Glass", 0.4}, {"Ice", 0.3}, {"Marble", 0.25}, {"CeramicTiles", 0.25},
	{"Granite", 0.15}, {"Slate", 0.1}, {"WoodPlanks", 0.08}, {"Wood", 0.05},
}) do
	pcall(function() SHINE[Enum.Material[entry[1]]] = entry[2] end)
end

-- Materials that read as wet when rained on
local WET = {}
for _, name in ipairs({"Concrete", "Asphalt", "Pavement", "Slate", "Marble", "Granite",
	"Cobblestone", "Brick", "CeramicTiles", "SmoothPlastic", "Plastic"}) do
	pcall(function() WET[Enum.Material[name]] = true end)
end

local function isPolishable(part)
	if not part:IsA("BasePart") or part:IsA("Terrain") then return false end
	if part.Transparency > 0.5 then return false end
	local camera = workspace.CurrentCamera
	if camera and part:IsDescendantOf(camera) then return false end
	local model = part:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then return false end
	return true
end

local function glossFor(part)
	local base = SHINE[part.Material]
	if not base then return nil end
	-- Huge surfaces look like mirrors at full gloss, so they get less
	if part.Size.X * part.Size.Z > 600 then base *= 0.5 end
	return math.min(1, base * CONFIG.glossMultiplier)
end

local function wetFor(part)
	if not WET[part.Material] or part.CFrame.UpVector.Y < 0.98 then return nil end
	local value = CONFIG.wetReflectance
	if part.Size.X * part.Size.Z > 600 then value *= 0.6 end
	return value
end

-- Sets or clears one pass on one part, depending on whether the part qualifies
local function refreshPass(part, pass, valueFor)
	local value = isPolishable(part) and valueFor(part) or nil
	setReflectWant(part, pass, value)
end

local function setGloss(on)
	if stopGloss then stopGloss() stopGloss = nil end
	glossOn = on
	clearReflectPass("gloss")
	if on then
		stopGloss = sweep(function(part) refreshPass(part, "gloss", glossFor) end)
	end
end

local function setWetFloor(on)
	if stopWet then stopWet() stopWet = nil end
	wetOn = on
	clearReflectPass("wet")
	if on then
		stopWet = sweep(function(part) refreshPass(part, "wet", wetFor) end)
	end
end

---------------------------------------------------------------- PBR materials
-- Swaps flat plastic for Roblox's built-in textured materials, picked by name or color.
local swapped, stopPBR = {}, nil

local HINTS = {
	{"brick", "Brick"}, {"cobble", "Cobblestone"}, {"plank", "WoodPlanks"}, {"wood", "Wood"},
	{"trunk", "Wood"}, {"crate", "WoodPlanks"}, {"fence", "WoodPlanks"}, {"leaf", "Grass"},
	{"leaves", "Grass"}, {"grass", "Grass"}, {"sand", "Sand"}, {"dirt", "Ground"},
	{"rock", "Rock"}, {"stone", "Slate"}, {"road", "Asphalt"}, {"street", "Asphalt"},
	{"sidewalk", "Pavement"}, {"concrete", "Concrete"}, {"metal", "Metal"}, {"pipe", "Metal"},
	{"rail", "Metal"}, {"marble", "Marble"}, {"tile", "CeramicTiles"}, {"roof", "RoofShingles"},
	{"carpet", "Carpet"}, {"rug", "Carpet"}, {"couch", "Fabric"}, {"sofa", "Fabric"},
	{"snow", "Snow"}, {"ice", "Ice"},
	{"wall", "Plaster"}, {"path", "Pavement"}, {"mountain", "Rock"}, {"cliff", "Rock"},
	{"gravel", "Pebble"}, {"barrel", "Metal"}, {"door", "Wood"}, {"table", "Wood"},
	{"bench", "WoodPlanks"},
}

local function hinted(name)
	-- Split "OakWood_Floor2" into words so "ice" does not match "Price"
	local words = " " .. name:gsub("(%l)(%u)", "%1 %2"):lower():gsub("[^%a]+", " ") .. " "
	for _, hint in ipairs(HINTS) do
		if words:find(" " .. hint[1] .. " ", 1, true) or words:find(" " .. hint[1] .. "s ", 1, true) then
			local ok, material = pcall(function() return Enum.Material[hint[2]] end)
			if ok then return material end
		end
	end
end

local function byColor(color)
	local h, sat, val = color:ToHSV()
	if sat > 0.25 and h > 0.2 and h < 0.45 then return Enum.Material.Grass end
	if sat > 0.3 and h > 0.03 and h < 0.12 and val < 0.7 then return Enum.Material.Wood end
	if sat < 0.15 and val < 0.3 then return Enum.Material.Slate end
	if sat < 0.15 and val < 0.75 then return Enum.Material.Concrete end
	return Enum.Material.SmoothPlastic
end

local function retexture(part)
	if not part:IsA("BasePart") or part:IsA("Terrain") or swapped[part] then return end
	if part.Material ~= Enum.Material.Plastic and part.Material ~= Enum.Material.SmoothPlastic then return end
	local camera = workspace.CurrentCamera
	if camera and part:IsDescendantOf(camera) then return end
	-- Meshes with their own textures would not change
	if part:IsA("MeshPart") and (part.TextureID ~= "" or part:FindFirstChildOfClass("SurfaceAppearance")) then return end
	local model = part:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then return end
	local material = hinted(part.Name) or (part.Parent and hinted(part.Parent.Name)) or byColor(part.Color)
	swapped[part] = {part.Material, part.CustomPhysicalProperties}
	part.CustomPhysicalProperties = part.CurrentPhysicalProperties -- keep the same physics
	part.Material = material
	-- A new material means new gloss and wetness values
	if glossOn then refreshPass(part, "gloss", glossFor) end
	if wetOn then refreshPass(part, "wet", wetFor) end
end

-- Newer high-detail built-in materials, if the executor allows it
local old2022
local function set2022(on)
	pcall(function()
		local service = game:GetService("MaterialService")
		if on then
			if old2022 == nil then old2022 = gethiddenproperty(service, "Use2022Materials") end
			sethiddenproperty(service, "Use2022Materials", true)
		elseif old2022 ~= nil then
			sethiddenproperty(service, "Use2022Materials", old2022)
			old2022 = nil
		end
	end)
end

local function setPBR(on)
	if stopPBR then stopPBR() stopPBR = nil end
	set2022(on)
	if on then
		stopPBR = sweep(retexture)
		return
	end
	for part, old in pairs(swapped) do
		pcall(function()
			part.Material, part.CustomPhysicalProperties = old[1], old[2]
			if glossOn then refreshPass(part, "gloss", glossFor) end
			if wetOn then refreshPass(part, "wet", wetFor) end
		end)
	end
	table.clear(swapped)
end

---------------------------------------------------------------- Planar reflections
-- Makes the floor under the character see-through and draws the world mirrored below it.
local mirror, mirrorConnection, mirrorFloor, floorAlpha
local mirrorHeight, mirrorCharacter

-- true while a character is jumping or falling
local function airborne(character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then return false end
	local standing = humanoid.RigType == Enum.HumanoidRigType.R15 and humanoid.HipHeight + root.Size.Y / 2 or 3
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {character, workspace.CurrentCamera}
	params.RespectCanCollide = true
	return workspace:Raycast(root.Position, Vector3.new(0, -(standing + 0.6), 0), params) == nil
end

local function buildMirror()
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {character, workspace.CurrentCamera}
	rayParams.RespectCanCollide = true
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -20, 0), rayParams)
	-- Needs a flat part: terrain cannot be made see-through
	if not hit or hit.Instance:IsA("Terrain") or hit.Normal.Y < 0.99 then return false end
	local height = hit.Position.Y
	mirrorHeight, mirrorCharacter = height, character

	local function reflect(v)
		return Vector3.new(v.X, -v.Y, v.Z)
	end
	local function mirrored(cf)
		local p = cf.Position
		return CFrame.fromMatrix(Vector3.new(p.X, 2 * height - p.Y, p.Z),
			-reflect(cf.XVector), reflect(cf.YVector), reflect(cf.ZVector))
	end
	local function passive(p)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	end

	mirror = make("Folder", {Name = "NS_Reflection"}, workspace.CurrentCamera)

	-- Characters (moving)
	local pairsList, characters = {}, {}
	for _, player in ipairs(Players:GetPlayers()) do
		local model = player.Character
		if model then
			characters[model] = true
			local was = model.Archivable
			model.Archivable = true
			local copy = model:Clone()
			model.Archivable = was
			local function partsOf(m)
				local list = {}
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("BasePart") and d.Archivable then table.insert(list, d) end
				end
				return list
			end
			local sources, copies = partsOf(model), partsOf(copy)
			for _, d in ipairs(copy:GetDescendants()) do
				if d:IsA("BaseScript") then d:Destroy() end
			end
			for i, p in ipairs(copies) do
				passive(p)
				table.insert(pairsList, {sources[i], p, p.Transparency, model})
			end
			local humanoid = copy:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.EvaluateStateMachine = false -- the copy must never collide with you
				humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
			copy.Parent = mirror
		end
	end

	-- Nearby scenery (snapshot)
	local overlap = OverlapParams.new()
	overlap.FilterDescendantsInstances = {workspace.CurrentCamera, hit.Instance}
	local nearby = workspace:GetPartBoundsInBox(CFrame.new(hit.Position + Vector3.new(0, 30, 0)),
		Vector3.new(120, 59, 120), overlap)
	local count = 0
	for _, part in ipairs(nearby) do
		if count >= 400 then break end
		local model = part:FindFirstAncestorOfClass("Model")
		if part.Transparency < 1 and part.Position.Y > height and not part:IsA("Terrain")
			and not (model and characters[model]) and part.Archivable then
			local copy = part:Clone()
			for _, child in ipairs(copy:GetChildren()) do
				if not (child:IsA("DataModelMesh") or child:IsA("Decal") or child:IsA("SurfaceAppearance")) then
					child:Destroy()
				end
			end
			passive(copy)
			copy.CFrame = mirrored(part.CFrame)
			copy.Parent = mirror
			count += 1
		end
	end

	mirrorFloor, floorAlpha = hit.Instance, hit.Instance.Transparency
	mirrorFloor.Transparency = math.max(floorAlpha, 0.18)

	-- a matching layer deep below, so the see-through floor does not look like a pale patch
	local backing = mirrorFloor:Clone()
	if backing then
		for _, child in ipairs(backing:GetChildren()) do
			if not (child:IsA("DataModelMesh") or child:IsA("Texture") or child:IsA("SurfaceAppearance")) then
				child:Destroy()
			end
		end
		passive(backing)
		backing.Transparency = floorAlpha
		if backing:IsA("Part") and backing.Shape == Enum.PartType.Block and backing.CFrame.UpVector.Y > 0.99 then
			backing.Size += Vector3.new(16, 0, 16)
		end
		backing.CFrame = mirrorFloor.CFrame - Vector3.new(0, 14, 0)
		backing.Parent = mirror
	end

	mirrorConnection = RunService.RenderStepped:Connect(function()
		local inAir = {}
		for _, pair in ipairs(pairsList) do
			local owner = pair[4]
			if inAir[owner] == nil then inAir[owner] = airborne(owner) end
			if pair[1] and pair[1].Parent then
				pair[2].CFrame = mirrored(pair[1].CFrame)
				-- anything lower than the floor would flip to above it, so hide it
				pair[2].Transparency = (inAir[owner] or pair[1].Position.Y < height - 0.2) and 1 or pair[3]
			else
				pair[2].Transparency = 1
			end
		end
	end)
	return true
end

-- Tears down any existing mirror, then builds one under the current character if on
local function setMirror(on)
	if mirrorConnection then mirrorConnection:Disconnect() mirrorConnection = nil end
	if mirror then mirror:Destroy() mirror = nil end
	if mirrorFloor then mirrorFloor.Transparency = floorAlpha mirrorFloor = nil end
	mirrorHeight, mirrorCharacter = nil, nil
	if on then buildMirror() end
end

-- rebuild when you step onto another floor or respawn
local function followFloor()
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or (mirrorHeight and airborne(character) and root.Position.Y >= mirrorHeight) then return end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {character, workspace.CurrentCamera}
	params.RespectCanCollide = true
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -20, 0), params)
	if not hit or hit.Instance:IsA("Terrain") or hit.Normal.Y < 0.99 then
		-- no usable floor here: remove the mirror if you have dropped below it
		if mirrorHeight and root.Position.Y < mirrorHeight then setMirror(false) end
		return
	end
	if character ~= mirrorCharacter or hit.Instance ~= mirrorFloor
		or math.abs(hit.Position.Y - mirrorHeight) > 0.3 then
		setMirror(true)
	end
end

---------------------------------------------------------------- Skin glow (imitates subsurface scattering)
-- ColorCorrectionEffect is global, so the warm lift is applied per character:
-- a faint highlight plus a short-range warm point light on each player.
local glows, glowConnection = {}, nil

local function dropGlow(player)
	local glow = glows[player]
	if not glow then return end
	glows[player] = nil
	if glow.highlight then glow.highlight:Destroy() end
	if glow.light then glow.light:Destroy() end
end

local function setSSS(on)
	if glowConnection then glowConnection:Disconnect() glowConnection = nil end
	for player in pairs(glows) do dropGlow(player) end
	if not on then return end
	glowConnection = RunService.Heartbeat:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local glow = glows[player]
			if not character then
				if glow then dropGlow(player) end
			elseif not glow or glow.character ~= character or not glow.highlight.Parent then
				dropGlow(player)
				local root = character:FindFirstChild("HumanoidRootPart")
				glows[player] = {
					character = character,
					highlight = make("Highlight", {Adornee = character, FillColor = rgb(255, 150, 110),
						FillTransparency = 0.9, OutlineTransparency = 1,
						DepthMode = Enum.HighlightDepthMode.Occluded}, workspace.CurrentCamera),
					light = root and make("PointLight", {Color = rgb(255, 214, 190), Brightness = 0.35,
						Range = 7, Shadows = false}, root) or nil,
				}
			end
		end
		for player in pairs(glows) do
			if not player.Parent then dropGlow(player) end
		end
	end)
end

---------------------------------------------------------------- Max mesh detail
-- Stops distant meshes dropping to low detail and keeps MeshPart geometry at full
-- precision. Original values are cached and restored on unload.
local savedDetail, savedQuality, stopFidelity
local fidelityOrig = {} -- MeshPart -> original RenderFidelity

local function setFidelity(item)
	if not item:IsA("MeshPart") or fidelityOrig[item] ~= nil then return end
	fidelityOrig[item] = item.RenderFidelity
	item.RenderFidelity = Enum.RenderFidelity.Precise
end

local function setDetail(on)
	pcall(function()
		local rendering = settings().Rendering
		if on then
			savedDetail = savedDetail or rendering.MeshPartDetailLevel
			rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
		elseif savedDetail then
			rendering.MeshPartDetailLevel = savedDetail
			savedDetail = nil
		end
	end)
	pcall(function()
		local rendering = settings().Rendering
		if on then
			savedQuality = savedQuality or rendering.QualityLevel
			rendering.QualityLevel = CONFIG.qualityLevel
		elseif savedQuality then
			rendering.QualityLevel = savedQuality
			savedQuality = nil
		end
	end)
	if on then
		if not stopFidelity then stopFidelity = sweep(setFidelity) end
	else
		if stopFidelity then stopFidelity() stopFidelity = nil end
		for part, value in pairs(fidelityOrig) do
			pcall(function() part.RenderFidelity = value end)
		end
		table.clear(fidelityOrig)
	end
end

---------------------------------------------------------------- Glossy avatars
local function glossAvatars()
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character then
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") and part.Transparency < 1 then
					if part.Material == Enum.Material.Plastic then
						setProp(part, "CustomPhysicalProperties", part.CurrentPhysicalProperties) -- same physics
						setProp(part, "Material", Enum.Material.SmoothPlastic)
					end
					setProp(part, "Reflectance", 0.18)
				end
			end
		end
	end
end

---------------------------------------------------------------- Apply everything
local function applyAll()
	-- Shadows: Shadow Mapping's 0.2 softness is the final value (Soft and Crisp would cancel each other)
	setProp(Lighting, "GlobalShadows", true)
	setProp(Lighting, "ShadowSoftness", 0.2)
	setProp(Lighting, "ExposureCompensation", Lighting.ExposureCompensation - 0.25) -- lower = darker
	setProp(Lighting, "Ambient", rgb(34, 38, 50))
	setProp(Lighting, "OutdoorAmbient", rgb(112, 118, 130))

	-- Glossy environment for Realistic World, Layered, Photoreal, PBR and Glossy Environment
	setProp(Lighting, "EnvironmentDiffuseScale", 1)
	setProp(Lighting, "EnvironmentSpecularScale", 1)
	setRealisticStyle(true)
	setFuture(true)

	-- Color: each grade is its own ColorCorrectionEffect, so they stack
	addEffect("ColorCorrectionEffect", {Enabled = true, Saturation = -0.25, Brightness = 0.02}) -- Faded
	addEffect("ColorCorrectionEffect", {Enabled = true, Saturation = 0.3}) -- Vibrant
	addEffect("ColorCorrectionEffect", {Enabled = true, TintColor = rgb(212, 230, 255)}) -- Cool Tone
	addEffect("ColorCorrectionEffect", {Enabled = true, Contrast = 0.06, Saturation = -0.08}) -- Photoreal Surfaces
	addEffect("ColorGradingEffect", {Enabled = true, TonemapperPreset = Enum.TonemapperPreset.Retro}) -- Retro Tonemap

	-- Ultra RTX
	addEffect("SunRaysEffect", {Intensity = 0.1, Spread = 0.8})
	addEffect("BloomEffect", {Intensity = 0.25, Size = 22, Threshold = 2})
	addEffect("ColorCorrectionEffect", {Contrast = 0.12, Saturation = 0.18, TintColor = rgb(255, 246, 236)})

	-- Glossy Water
	setProp(terrain, "WaterReflectance", 1)
	setProp(terrain, "WaterTransparency", 0.35)
	setProp(terrain, "WaterWaveSize", 0.12)
	setProp(terrain, "WaterWaveSpeed", 14)
	setProp(terrain, "WaterColor", rgb(38, 88, 98))
	setProp(terrain, "Decoration", true)

	setDetail(true)       -- Max Mesh Detail
	setGloss(true)        -- Glossy Surfaces and gloss pass for the PBR looks
	setPBR(true)          -- PBR Materials, Layered Materials
	setWetFloor(true)     -- Planar Reflections floor pass
	setMirror(true)       -- Planar Reflections mirror
	setSSS(true)          -- Skin Glow
	glossAvatars()        -- Glossy avatars
end

applyAll()

-- keeps the mirror on your floor and glosses anyone who joins or respawns
local running = true
task.spawn(function()
	local clock = 0
	while running do
		task.wait(0.5)
		if not running then break end
		followFloor()
		clock += 1
		if clock % 4 == 0 then glossAvatars() end
	end
end)

local function unload()
	running = false
	for _, c in ipairs(connections) do c:Disconnect() end
	table.clear(connections)
	setSSS(false)
	setMirror(false)
	setWetFloor(false)
	setGloss(false)
	setPBR(false)
	setDetail(false)
	setFuture(false)
	setRealisticStyle(false)
	for _, effect in ipairs(createdEffects) do
		if effect then effect:Destroy() end
	end
	table.clear(createdEffects)
	for object, props in pairs(saved) do
		for property, value in pairs(props) do
			pcall(function() object[property] = value end)
		end
	end
	table.clear(saved)
	env.PrismShadersUnload = nil
end

env.PrismShadersUnload = unload
