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
    {Key = "RIVALS", Name = "Rivals", Blurb = "Rivals",
     HideCategories = {}, Source = [==[
local globalEnv = (type(getgenv) == "function" and getgenv()) or _G

-- ============================================================================
-- SILO UI ADAPTER
-- The Rivals modules below were written against a Rayfield-style API
-- (window:CreateTab(name) -> tab:CreateToggle / Slider / Dropdown / Input /
-- ColorPicker / Button / Label). This adapter implements that API and turns every
-- control into a SILO hub feature. Each original page becomes a hub category and
-- each original group box becomes a section header inside it.
-- ============================================================================
local SILO_API = { Features = {} }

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

local function createSiloUI()
	local ui = { destroyed = false }
	local layout = {
		{ "Combat", { "Aimlock", "Silent Aim", "Weapons", "Fire Assist" } },
		{ "Ragebot", { "Main", "Movement", "Melee" } },
		{ "Visuals", { "ESP", "Crosshair", "Effects", "Viewmodel" } },
		{ "Player", { "Movement", "Camera" } },
		{ "Skins", { "Changer", "Inventory" } },
		{ "Extras", { "Automation", "Detectors", "Session" } },
	}
	local pageIndex, subIndex = {}, {}
	for pi, entry in ipairs(layout) do
		pageIndex[entry[1]] = pi
		subIndex[entry[1]] = {}
		for si, name in ipairs(entry[2]) do
			subIndex[entry[1]][name] = si
		end
	end

	local routes={
	["Silent Aim"]={"Combat","Silent Aim","Left","Silent aim"},
	Aimlock={"Combat","Aimlock","Left","Aimlock"},
	["Combat Extras"]={"Combat","Fire Assist","Right","Shared target filters"},
	["Gun Mods"]={"Combat","Weapons","Left","Weapon handling"},
	Ragebot={"Ragebot","Main","Left","Ragebot controls"},
	["Rage Extras"]={"Ragebot","Movement","Left","Target movement"},
	Melee={"Ragebot","Melee","Left","Melee tools"},
	Crosshair={"Visuals","Crosshair","Left","Custom crosshair"},
	["Hit Feedback"]={"Visuals","Crosshair","Right","Hitmarker overlay"},
	ESP={"Visuals","ESP","Left","ESP appearance"},
	["ESP Extras"]={"Visuals","ESP","Right","Labels and filters"},
	["Target HUD"]={"Visuals","Effects","Right","Target display"},
	Viewmodel={"Visuals","Viewmodel","Left","Weapon appearance"},
	World={"Visuals","Effects","Left","World and feedback"},
	Movement={"Player","Movement","Left","Character movement"},
	Camera={"Player","Camera","Left","Camera controls"},
	["Skin Changer"]={"Skins","Changer","Left","Cosmetic selection"},
	["Cosmetic Preview"]={"Skins","Inventory","Left","Inventory preview"},
	Automation={"Extras","Automation","Left","Match automation"},
	["Auto Execute"]={"Extras","Automation","Right","Auto execute"},
	Detectors={"Extras","Detectors","Left","Detection settings"},
	Session={"Extras","Session","Left","Session tools"},
	["Feature Status"]={"Extras","Session","Right","Feature status"},
	}
	local flagRoutes={
	EX_rapidFire={"Combat","Weapons","Right","Rapid fire"},
	EX_rapidMultiplier={"Combat","Weapons","Right","Rapid fire"},
	EX_automatic={"Combat","Weapons","Right","Rapid fire"},
	EX_autoShoot={"Ragebot","Main","Right","Firing"},
	}
	for _,key in {"aimMode","aimScope","aimReload","aimInstant","aimContinuous","aimTrackWalls","aimPrediction","correctShots"} do
	flagRoutes["EX_"..key]={"Combat","Aimlock","Right","Activation and tracking"}
	end
	for _,key in {"silentMode","silentSticky","silentPriority","silentPrediction","headChance","healthLead","ragePriority"} do
	flagRoutes["EX_"..key]={"Combat","Silent Aim","Right","Silent aim options"}
	end
	for _,key in {"trigger","triggerDelay","flick"} do
	flagRoutes["EX_"..key]={"Combat","Fire Assist","Left","Trigger and flick"}
	end
	for _,key in {"preferred","meleeAttack","autoSwitch","autoReload","interval"} do
	flagRoutes["RB_"..key]={"Ragebot","Main","Right","Weapons and firing"}
	end
	for _,key in {"fly","flySpeed","noclip","antiAim","antiAimMode","spinSpeed"} do
	flagRoutes["EX_"..key]={"Player","Movement","Right","Flight and rotation"}
	end
	for _,key in {"freecam","freeSpeed"} do
	flagRoutes["EX_"..key]={"Player","Camera","Right","Free camera"}
	end
	for _,key in {"autoBan","bans","secondBans","autoVote","maps"} do
	flagRoutes["EX_"..key]={"Extras","Automation","Right","Voting and bans"}
	end
	for _,key in {"modDetector","notifyMods","groupId","minRank","modNames","modFriends"} do
	flagRoutes["EX_"..key]={"Extras","Detectors","Right","Staff filters"}
	end

	local entries, order, groups = {}, 0, {}
	local function route(name)
		return routes[name] or { "Extras", "Session", "Right", name }
	end
	local function addEntry(r, feature)
		order += 1
		table.insert(entries, { route = r, f = feature, n = order })
	end
	local function fire(binders, ...)
		for _, b in ipairs(binders) do
			pcall(b, ...)
		end
	end
	local function runCb(cb, ...)
		if type(cb) ~= "function" then
			return
		end
		local ok, err = pcall(cb, ...)
		if not ok then
			warn("[SILO Rivals] " .. tostring(err))
		end
	end

	function ui:FeatureLocation(name, key)
		local r = flagRoutes["EX_" .. key] or routes[name] or { "Extras", "Session", "Right", name }
		return r[1] .. " > " .. r[2] .. " > " .. r[4]
	end
	function ui:Notify(info)
		if ui.destroyed then
			return
		end
		siloToast(info.Title, info.Content)
	end
	function ui:IsVisible()
		local fn = globalEnv.SILO_MENU_OPEN
		return type(fn) == "function" and fn() and true or false
	end
	function ui:OnUnload() end
	function ui:Destroy()
		ui.destroyed = true
	end

	local PALETTE = {
		{ "White", Color3.fromRGB(255, 255, 255) }, { "Red", Color3.fromRGB(255, 70, 70) },
		{ "Orange", Color3.fromRGB(255, 150, 50) }, { "Yellow", Color3.fromRGB(255, 220, 80) },
		{ "Green", Color3.fromRGB(80, 230, 110) }, { "Cyan", Color3.fromRGB(70, 220, 240) },
		{ "Blue", Color3.fromRGB(70, 130, 255) }, { "Purple", Color3.fromRGB(170, 100, 255) },
		{ "Pink", Color3.fromRGB(255, 110, 190) }, { "Black", Color3.fromRGB(10, 10, 10) },
	}

	local function makeGroup(name)
		if groups[name] then
			return groups[name]
		end
		local baseRoute = route(name)
		local group = {}

		function group:CreateLabel(text)
			local binders = {}
			local f = { kind = "info", label = tostring(text), lines = 2, bind = function(fn) table.insert(binders, fn) end }
			addEntry(baseRoute, f)
			return {
				Set = function(_, value)
					f.label = tostring(value)
					fire(binders, f.label)
				end,
			}
		end

		function group:CreateButton(options)
			addEntry(baseRoute, {
				kind = "button",
				label = options.Name,
				set = function()
					if not ui.destroyed then
						runCb(options.Callback)
					end
				end,
			})
			return {}
		end

		function group:CreateColorPicker(options)
			local names, colors = { "Default" }, { Default = options.Color }
			for _, p in ipairs(PALETTE) do
				table.insert(names, p[1])
				colors[p[1]] = p[2]
			end
			local cur = "Default"
			local binders = {}
			addEntry(baseRoute, {
				kind = "cycle",
				label = options.Name,
				opts = { options = names },
				get = function() return cur end,
				set = function(v)
					cur = v
					if not ui.destroyed then
						runCb(options.Callback, colors[v])
					end
				end,
				bind = function(fn) table.insert(binders, fn) end,
			})
			return {
				Set = function(_, value)
					if typeof(value) ~= "Color3" then
						return
					end
					colors.Custom = value
					if not table.find(names, "Custom") then
						table.insert(names, "Custom")
					end
					cur = "Custom"
					fire(binders, cur)
					runCb(options.Callback, value)
				end,
			}
		end

		local function control(kind, options)
			local r = flagRoutes[options.Flag] or baseRoute
			local binders = {}
			local f = { label = options.Name, bind = function(fn) table.insert(binders, fn) end }
			local value
			local proxy = {}

			if kind == "Toggle" then
				f.kind = "toggle"
				value = options.CurrentValue == true
				f.get = function() return value end
				f.set = function(v)
					value = v and true or false
					if not ui.destroyed then
						runCb(options.Callback, value)
					end
				end
				function proxy:Set(v)
					value = v == true
					fire(binders, value)
					if not ui.destroyed then
						runCb(options.Callback, value)
					end
				end
				if options.Flag == "RB_enabled" then
					-- the original bound the ragebot switch to Right Alt by default
					table.insert(ui.keyConns, game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
						if not processed and input.KeyCode == Enum.KeyCode.RightAlt then
							proxy:Set(not value)
						end
					end))
				end

			elseif kind == "Slider" then
				f.kind = "slider"
				local low, high = options.Range[1], options.Range[2]
				local inc = options.Increment or 1
				local function normalize(v)
					v = tonumber(v) or low
					v = math.clamp(low + math.floor((v - low) / inc + 0.5) * inc, low, high)
					return tonumber(string.format("%.4f", v))
				end
				value = normalize(options.CurrentValue or low)
				f.opts = { min = low, max = high, step = inc }
				if options.Suffix and options.Suffix ~= "" then
					f.desc = "Unit: " .. options.Suffix
				end
				f.get = function() return value end
				f.set = function(v)
					value = normalize(v)
					if not ui.destroyed then
						runCb(options.Callback, value)
					end
				end
				function proxy:Set(v)
					value = normalize(v)
					fire(binders, value)
					if not ui.destroyed then
						runCb(options.Callback, value)
					end
				end

			elseif kind == "Dropdown" then
				f.kind = "cycle"
				local opts = {}
				for _, o in ipairs(options.Options or {}) do
					table.insert(opts, o)
				end
				local initial = options.CurrentOption
				value = type(initial) == "table" and initial[1] or initial or opts[1]
				f.opts = { options = opts } -- same table is edited by Refresh, the hub reads it live
				f.get = function() return value end
				f.set = function(v)
					value = v
					if not ui.destroyed then
						runCb(options.Callback, { v })
					end
				end
				function proxy:Set(v)
					value = type(v) == "table" and v[1] or v
					fire(binders, value)
					if not ui.destroyed then
						runCb(options.Callback, { value })
					end
				end
				function proxy:Refresh(values)
					table.clear(opts)
					for _, o in ipairs(values or {}) do
						table.insert(opts, o)
					end
					if not table.find(opts, value) then
						value = opts[1]
					end
					fire(binders, value)
				end

			else -- Input
				f.kind = "input"
				value = tostring(options.CurrentValue or "")
				f.placeholder = options.PlaceholderText
				f.opts = { commitOnBlur = true }
				f.get = function() return value end
				f.set = function(text)
					value = tostring(text)
					if not ui.destroyed then
						runCb(options.Callback, value)
					end
				end
				function proxy:Set(v)
					value = tostring(v)
					fire(binders, value)
					if not ui.destroyed then
						runCb(options.Callback, value)
					end
				end
			end

			addEntry(r, f)
			return proxy
		end

		for _, kind in ipairs({ "Toggle", "Slider", "Dropdown", "Input" }) do
			group["Create" .. kind] = function(_, options) return control(kind, options) end
		end
		groups[name] = group
		return group
	end

	ui.keyConns = {}

	function ui:CreateWindow()
		local window = {}
		function window:CreateTab(name)
			return makeGroup(name)
		end
		return window
	end

	-- sort everything into page / sub tab / group box order and publish it to the hub
	function ui:Build()
		local firstSeen = {}
		for _, e in ipairs(entries) do
			local key = table.concat(e.route, "/")
			if not firstSeen[key] or e.n < firstSeen[key] then
				firstSeen[key] = e.n
			end
		end
		table.sort(entries, function(a, b)
			local ra, rb = a.route, b.route
			if pageIndex[ra[1]] ~= pageIndex[rb[1]] then
				return (pageIndex[ra[1]] or 99) < (pageIndex[rb[1]] or 99)
			end
			local sa, sb = subIndex[ra[1]][ra[2]] or 99, subIndex[rb[1]][rb[2]] or 99
			if sa ~= sb then
				return sa < sb
			end
			local da, db = ra[3] == "Left" and 1 or 2, rb[3] == "Left" and 1 or 2
			if da ~= db then
				return da < db
			end
			local fa, fb = firstSeen[table.concat(ra, "/")], firstSeen[table.concat(rb, "/")]
			if fa ~= fb then
				return fa < fb
			end
			return a.n < b.n
		end)
		local out, lastKey = {}, nil
		for _, e in ipairs(entries) do
			local r = e.route
			local key = table.concat(r, "/")
			if key ~= lastKey then
				lastKey = key
				local title = r[2] == r[4] and r[2] or (r[2] .. " - " .. r[4])
				table.insert(out, { kind = "section", page = (r[1] == "Player" and "Player " or "") .. r[2], label = title })
			end
			e.f.page = (r[1] == "Player" and "Player " or "") .. r[2]
			table.insert(out, e.f)
		end
		return out
	end

	function ui:Cleanup()
		for _, c in ipairs(ui.keyConns) do
			pcall(function() c:Disconnect() end)
		end
	end

	return ui
end


-- ============================================================================
-- RIVALS MODULES (ported from demo.lua)
-- ============================================================================
local function validateOverlayConfig(saved)
    assert(type(saved)=="table","Overlay settings are missing")
    local out={}
    for _,key in {"enabled","rotate","hideADS","hitmarker"}do
        assert(type(saved[key])=="boolean","Invalid overlay setting: "..key)out[key]=saved[key]
    end
    assert(saved.style=="Cross"or saved.style=="Dot"or saved.style=="Circle","Invalid crosshair style")out.style=saved.style
    for key,range in {size={2,30},gap={0,20},thickness={1,5},speed={0,180},duration={0.1,1},markerSize={4,20}}do
        local value=saved[key]
        assert(type(value)=="number"and value==value and value>=range[1]and value<=range[2],"Invalid overlay setting: "..key)
        out[key]=value
    end
    for _,key in {"color","markerColor"}do
        local color=saved[key]
        assert(type(color)=="table"and #color==3,"Invalid overlay colour")out[key]={}
        for i=1,3 do
            local v=color[i]assert(type(v)=="number"and v==v and v>=0 and v<=255 and v%1==0,"Invalid overlay colour channel")out[key][i]=v
        end
    end
    return out
end

local function installOverlays(window,ui,player)
    local Run=game:GetService("RunService")
    local Input=game:GetService("UserInputService")
    local state={enabled=false,style="Cross",size=8,gap=4,thickness=2,color={255,255,255},
        rotate=false,speed=45,hideADS=true,hitmarker=false,duration=0.25,markerSize=8,markerColor={255,220,100}}
    local alive,hitUntil,angle=true,0,0
    local widgets={}
    local binding="SiloOverlay_"..game:GetService("HttpService"):GenerateGUID(false)
    local gui=Instance.new("ScreenGui")gui.Name="SiloCrosshair"gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=90 gui.Parent=player:WaitForChild("PlayerGui")
    local function frame(name)
        local f=Instance.new("Frame")f.Name=name f.AnchorPoint=Vector2.new(0.5,0.5)f.BorderSizePixel=0 f.Visible=false f.Parent=gui return f
    end
    local lines,markers={},{}
    for i=1,4 do lines[i]=frame("CrosshairLine"..i)markers[i]=frame("NativeHitMarker"..i)end
    local dot=frame("CrosshairDot")local ring=frame("CrosshairRing")ring.BackgroundTransparency=1
    local rounded=Instance.new("UICorner")rounded.CornerRadius=UDim.new(1,0)rounded.Parent=ring
    local outline=Instance.new("UIStroke")outline.Parent=ring
    local tab=window:CreateTab("Crosshair",4483362458)
    local hitTab=window:CreateTab("Hit Feedback",4483362458)
    local function toggle(where,name,key)
        widgets[key]=where:CreateToggle({Name=name,Flag="OV_"..key,CurrentValue=state[key],Callback=function(value)state[key]=value if key=="hitmarker"and not value then hitUntil=0 end end})
    end
    local function slider(where,name,key,low,high,step,suffix)
        widgets[key]=where:CreateSlider({Name=name,Flag="OV_"..key,Range={low,high},Increment=step,CurrentValue=state[key],Suffix=suffix or "",Callback=function(value)state[key]=value end})
    end
    local function color(where,name,key)
        widgets[key]=where:CreateColorPicker({Name=name,Flag="OV_"..key,Color=Color3.fromRGB(table.unpack(state[key])),Callback=function(value)
            state[key]={math.floor(value.R*255+0.5),math.floor(value.G*255+0.5),math.floor(value.B*255+0.5)}
        end})
    end
    toggle(tab,"Custom crosshair","enabled")
    widgets.style=tab:CreateDropdown({Name="Crosshair style",Flag="OV_style",Options={"Cross","Dot","Circle"},CurrentOption={state.style},Callback=function(value)state.style=type(value)=="table"and value[1]or value end})
    slider(tab,"Size","size",2,30,1,"px")slider(tab,"Gap","gap",0,20,1,"px")slider(tab,"Thickness","thickness",1,5,1,"px")
    color(tab,"Crosshair colour","color")toggle(tab,"Hide while aiming down sights","hideADS")
    toggle(tab,"Rotate crosshair","rotate")slider(tab,"Rotation speed","speed",0,180,5,"deg/s")
    toggle(hitTab,"Native hitmarker overlay","hitmarker")
    slider(hitTab,"Hitmarker fade time","duration",0.1,1,0.05,"s")slider(hitTab,"Hitmarker size","markerSize",4,20,1,"px")color(hitTab,"Hitmarker colour","markerColor")
    hitTab:CreateLabel("Triggered by the game's native local hit feedback, not by sending a shot. Requires a supported feedback method.")
    local api={}
    function api:wantsHitmarker()return state.hitmarker end
    function api:pulse()
        if alive and state.hitmarker then hitUntil=os.clock()+state.duration end
    end
    function api:export()return validateOverlayConfig(state)end
    function api:prepare(saved)
        local validated=validateOverlayConfig(saved)
        return function()
            for key,value in pairs(validated)do
                if key=="color"or key=="markerColor"then value=Color3.fromRGB(table.unpack(value))elseif key=="style"then value={value}end
                widgets[key]:Set(value)
            end
        end
    end
    local function hide()
        dot.Visible=false ring.Visible=false
        for i=1,4 do lines[i].Visible=false markers[i].Visible=false end
    end
    Run:BindToRenderStep(binding,Enum.RenderPriority.Last.Value+25,function(dt)
        if not alive then return end
        hide()
        local camera=workspace.CurrentCamera
        if not camera or Input:GetFocusedTextBox()then return end
        local cx,cy=camera.ViewportSize.X/2,camera.ViewportSize.Y/2
        local visible=state.enabled and not(state.hideADS and Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
        if state.rotate then angle=(angle+state.speed*math.min(dt,0.1))%360 else angle=0 end
        local tint=Color3.fromRGB(table.unpack(state.color))
        if visible then
            if state.style=="Dot"then
                dot.Size=UDim2.fromOffset(state.thickness+2,state.thickness+2)dot.Position=UDim2.fromOffset(cx,cy)dot.BackgroundColor3=tint dot.Visible=true
            elseif state.style=="Circle"then
                ring.Size=UDim2.fromOffset(state.size*2,state.size*2)ring.Position=UDim2.fromOffset(cx,cy)
                outline.Color=tint outline.Thickness=state.thickness ring.Visible=true
            else
                for i=1,4 do
                    local degrees=angle+(i-1)*90 local rad=math.rad(degrees)local distance=state.gap+state.size/2
                    local line=lines[i]line.Size=UDim2.fromOffset(state.size,state.thickness)line.Position=UDim2.fromOffset(cx+math.cos(rad)*distance,cy+math.sin(rad)*distance)
                    line.Rotation=degrees line.BackgroundColor3=tint line.Visible=true
                end
            end
        end
        local remaining=hitUntil-os.clock()
        if state.hitmarker and remaining>0 then
            local tint=Color3.fromRGB(table.unpack(state.markerColor))
            for i=1,4 do
                local degrees=45+(i-1)*90 local rad=math.rad(degrees)local distance=3+state.markerSize/2
                local line=markers[i]line.Size=UDim2.fromOffset(state.markerSize,2)line.Position=UDim2.fromOffset(cx+math.cos(rad)*distance,cy+math.sin(rad)*distance)
                line.Rotation=degrees line.BackgroundColor3=tint line.BackgroundTransparency=1-math.clamp(remaining/state.duration,0,1)line.Visible=true
            end
        end
    end)
    local function cleanup()
        if not alive then return end alive=false Run:UnbindFromRenderStep(binding)gui:Destroy()
    end
    return cleanup,api
end


local extraSchema = {
    {"Combat Extras","aimMode","Aimlock activation","Always",{"Always","Hold","Toggle"}},
    {"Combat Extras","aimScope","Aimlock only while scoped",false},
    {"Combat Extras","aimReload","Pause aimlock while reloading",true},
    {"Combat Extras","aimInstant","Instant aimlock",false},
    {"Combat Extras","aimContinuous","Continuously pick closest target",false},
    {"Combat Extras","aimTrackWalls","Track aimlock through walls",false},
    {"Combat Extras","aimPrediction","Aimlock prediction (seconds)",0,0,0.5,0.01},
    {"Combat Extras","correctShots","Correct shots toward aimlock target",false},
    {"Combat Extras","silentMode","Silent aim activation","Always",{"Always","Hold","Toggle"}},
    {"Combat Extras","silentSticky","Sticky silent target",true},
    {"Combat Extras","silentPriority","Silent target priority","Crosshair",{"Crosshair","Distance","Health"}},
    {"Combat Extras","silentPrediction","Silent prediction (seconds)",0,0,0.5,0.01},
    {"Combat Extras","headChance","Random head percentage",50,0,100,1},
    {"Combat Extras","vulnerable","Skip spawn protection",true},
    {"Combat Extras","ignoreShield","Skip shielded targets",false},
    {"Combat Extras","ignoreDeflect","Skip deflecting targets",true},
    {"Combat Extras","healthLead","Prefer lower-health silent targets",false},
    {"Combat Extras","ragePriority","Stronger low-health preference",false},
    {"Combat Extras","maxDistance","General target distance",2000,100,5000,50},
    {"Combat Extras","trigger","Triggerbot (crosshair target)",false},
    {"Combat Extras","triggerDelay","Trigger interval (ms)",120,20,1000,10},
    {"Combat Extras","flick","Flickbot (hold F)",false},
    {"Rage Extras","autoShoot","Ragebot auto shoot",true},
    {"Rage Extras","strafe","Orbit ragebot target",false},
    {"Rage Extras","strafeRadius","Orbit radius (studs)",14,6,30,1},
    {"Rage Extras","strafeSpeed","Orbit speed",6,2,15,0.5},
    {"Rage Extras","autoplay","Pathfind toward a target",false},
    {"Rage Extras","stopDistance","Autoplay stop distance",18,8,40,1},
    {"Melee","meleeAura","Melee aura",false},
    {"Melee","knifeRage","Knife auto attack",false},
    {"Melee","extendMelee","Extend aura acquisition range",false},
    {"Melee","backstab","Face target for heavy attacks",false},
    {"Melee","meleeRange","Melee acquisition range",14,6,30,1},
    {"Movement","speed","Override walk speed",false},
    {"Movement","walkSpeed","Walk speed",16,8,200,1},
    {"Movement","jump","Override jump power",false},
    {"Movement","jumpPower","Jump power",50,0,300,5},
    {"Movement","infiniteJump","Extra jumps",false},
    {"Movement","bhop","Bunny hop while holding Space",false},
    {"Movement","fly","Fly",false},
    {"Movement","flySpeed","Fly speed",50,10,150,5},
    {"Movement","noclip","Noclip",false},
    {"Movement","antiAim","Rotate character",false},
    {"Movement","antiAimMode","Rotation mode","Spin",{"Spin","Jitter","Backwards"}},
    {"Movement","spinSpeed","Rotation speed",10,1,100,1},
    {"Gun Mods","noRecoil","No recoil",false},
    {"Gun Mods","noSpread","No spread",false},
    {"Gun Mods","antiShake","Suppress viewmodel recoil shake",false},
    {"Gun Mods","fastReload","Fast reload (client stats)",false},
    {"Gun Mods","rapidFire","Rapid fire",false},
    {"Gun Mods","rapidMultiplier","Rapid fire speed multiplier",2,1,10,1},
    {"Gun Mods","instantEquip","Instant equip (client stats)",false},
    {"Gun Mods","automatic","Automatic input while holding fire",false},
    {"Gun Mods","infiniteAmmo","Expanded ammo capacity (client stats)",false},
    {"ESP Extras","espNames","Player names",true},
    {"ESP Extras","espDistance","Distance labels",true},
    {"ESP Extras","espHealth","Health bars",true},
    {"ESP Extras","espWeapon","Weapon labels",false},
    {"ESP Extras","espSkeleton","Skeletons",false},
    {"ESP Extras","espHead","Head dots",false},
    {"ESP Extras","espTripmines","Tripmine highlights",false},
    {"ESP Extras","espLobby","Show outside duels",true},
    {"ESP Extras","espRange","ESP distance limit",500,100,5000,50},
    {"Target HUD","targetVisuals","Enable target display",false},
    {"Target HUD","targetHUD","Target health/name card",true},
    {"Target HUD","targetPath","Ground path and arrows",false},
    {"Target HUD","arrowSpacing","Arrow spacing",10,5,25,1},
    {"Target HUD","arrowSpeed","Arrow travel speed",14,5,30,1},
    {"Viewmodel","rainbow","Rainbow weapon colors",false},
    {"Viewmodel","weaponChams","Neon weapon chams",false},
    {"Viewmodel","hideWeapon","Hide local viewmodel",false},
    {"Viewmodel","viewZoom","Viewmodel zoom approximation",false},
    {"Viewmodel","viewFOV","Viewmodel zoom angle",70,50,110,1},
    {"Viewmodel","viewX","Viewmodel X offset",0,-3,3,0.1},
    {"Viewmodel","viewY","Viewmodel Y offset",0,-3,3,0.1},
    {"Viewmodel","viewZ","Viewmodel Z offset",0,-3,3,0.1},
    {"World","fullbright","Fullbright",false},
    {"World","noFog","Remove fog / atmosphere",false},
    {"World","cameraFOV","Override camera FOV",false},
    {"World","fov","Camera FOV",90,50,120,1},
    {"World","bulletTracers","Local shot tracers",false},
    {"World","tracerWidth","Tracer width",0.05,0.01,0.3,0.01},
    {"World","tracerLifetime","Tracer lifetime",0.35,0.05,2,0.05},
    {"World","hitSound","Hit sound","Off",{"Off","Skeet","Rust","Ding"}},
    {"Camera","thirdPerson","Third person",false},
    {"Camera","thirdDistance","Third-person distance",12,5,30,1},
    {"Camera","freecam","Freecam",false},
    {"Camera","freeSpeed","Freecam speed",40,10,100,5},
    {"Automation","autoRespawn","Auto respawn",false},
    {"Automation","autoQueue","Auto queue",false},
    {"Automation","queueMode","Queue mode","1v1",{"1v1","2v2","3v3","4v4","5v5"}},
    {"Automation","autoVote","Auto vote preferred maps",false},
    {"Automation","maps","Map priority","Arena, Onyx, Crossroads"},
    {"Automation","autoBan","Auto ban preferred weapons",false},
    {"Automation","bans","Weapon ban priority","Grenade Launcher, Minigun, RPG"},
    {"Automation","secondBans","Second ban priority","Grenade Launcher, Minigun, RPG"},
    {"Automation","autoLoadout","Auto loadout",false},
    {"Automation","mapsOnly","Loadout only on selected maps",false},
    {"Automation","enabledMaps","Selected maps","Arena, Crossroads"},
    {"Automation","autoPickup","Pick up nearby drops",false},
    {"Automation","pickupRange","Pickup radius",25,10,60,1},
    {"Detectors","speedDetector","Unusual-speed detector",false},
    {"Detectors","notifySpeed","Notify on unusual speed",true},
    {"Detectors","loadOnDetect","Load config on detection",false},
    {"Detectors","detectProfile","Config to load","rage"},
    {"Detectors","speedThreshold","Speed threshold",180,50,400,5},
    {"Detectors","speedDuration","Required duration (seconds)",0.75,0.1,3,0.05},
    {"Detectors","modDetector","Staff-name / rank detector",false},
    {"Detectors","notifyMods","Notify on matching staff",true},
    {"Detectors","groupId","Staff group ID (0 uses creator group)",0,0,1000000000,1},
    {"Detectors","minRank","Minimum staff group rank",200,1,255,1},
    {"Detectors","modNames","Staff usernames",""},
    {"Detectors","modFriends","Staff friend account names",""},
    {"Cosmetic Preview","unlockInventory","Preview unlocked client inventory",false},
    {"Auto Execute","autoEachMatch","Auto execute each match",false},
    {"Auto Execute","matchProfile","Match setup config","match_auto"},
    {"Auto Execute","resumeTeleport","Auto execute after server teleport",false},
    {"Session","watermark","FPS / ping watermark",true},
}

local SKIP_KEYS = {autoEachMatch = true, matchProfile = true, resumeTeleport = true, loadOnDetect = true, detectProfile = true}

local function validateExtras(saved)
    assert(type(saved) == "table", "Feature-pack settings must be a table.")
    local normalized = {}
    for _, entry in extraSchema do
        local key, default = entry[2], entry[4]
        local value = saved[key]
        if value == nil then value = default end
        assert(type(value) == type(default), "Invalid feature setting: " .. key)
        if type(default) == "number" then
            assert(value == value and value >= entry[5] and value <= entry[6], "Out-of-range feature setting: " .. key)
        elseif type(default) == "string" then
            assert(#value <= 2000, "Feature setting is too long: " .. key)
            if type(entry[5]) == "table" then assert(table.find(entry[5], value), "Invalid option: " .. key) end
        end
        normalized[key] = value
    end
    return normalized
end


local function validateRageConfig(saved)
    assert(type(saved) == "table", "Ragebot settings are missing.")
    local result = {}
    for _, key in { "enabled", "holdV", "teamCheck", "wallCheck", "autoSwitch", "autoReload", "snapCamera" } do
        assert(type(saved[key]) == "boolean", "Invalid ragebot setting: " .. key)
        result[key] = saved[key]
    end
    -- Profiles saved before point-blank mode keep their original firing behavior.
    for key, default in pairs({ pointBlank = false, skipDeflect = true, sticky = true }) do
        assert(saved[key] == nil or type(saved[key]) == "boolean", "Invalid ragebot setting: " .. key)
        if saved[key] == nil then result[key] = default else result[key] = saved[key] end
    end
    result.settleMs=saved.settleMs==nil and 50 or saved.settleMs
    assert(type(result.settleMs)=="number" and result.settleMs==result.settleMs and result.settleMs>=0 and result.settleMs<=250,"Invalid point-blank settling time.")
    result.holdMs=saved.holdMs==nil and 150 or saved.holdMs
    assert(type(result.holdMs)=="number" and result.holdMs==result.holdMs and result.holdMs>=0 and result.holdMs<=1000,"Invalid post-attack hold time.")
    result.meleeDispatch=saved.meleeDispatch==nil and "Native controller" or saved.meleeDispatch
    assert(result.meleeDispatch=="Native controller" or result.meleeDispatch=="Direct UseItem" or result.meleeDispatch=="Planned UseItem","Invalid melee dispatch mode.")
    result.meleeDispatch="Planned UseItem"
    result.settleMs,result.holdMs=0,0
    result.meleeAttack=saved.meleeAttack==nil and "Light" or saved.meleeAttack
    assert(result.meleeAttack=="Light" or result.meleeAttack=="Heavy","Invalid melee attack mode.")
    for key, bounds in { range = { 10, 2000 }, intervalMs = { 20, 1000 } } do
        local value = saved[key]
        assert(type(value) == "number" and value == value and value >= bounds[1]
            and value <= bounds[2], "Invalid ragebot setting: " .. key)
        result[key] = key=="intervalMs" and math.max(50,value) or value
    end
    assert(saved.part == "Head" or saved.part == "Body" or saved.part == "Random", "Invalid ragebot hit part.")
    assert(saved.priority == "Distance" or saved.priority == "Health" or saved.priority == "Flagged", "Invalid ragebot target priority.")
    assert(saved.preferred == "Primary" or saved.preferred == "Secondary" or saved.preferred == "Melee", "Invalid preferred weapon.")
    result.part, result.priority, result.preferred = saved.part, saved.priority, saved.preferred
    return result
end

local function installRagebot(window, Rayfield, player)
    local RS = game:GetService("ReplicatedStorage")
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local Input = game:GetService("UserInputService")
    local state = { enabled = false, holdV = false, teamCheck = true, wallCheck = false,
        pointBlank = true, skipDeflect = true, sticky = true, settleMs = 0, holdMs = 0, meleeDispatch = "Planned UseItem", meleeAttack = "Light",
        autoSwitch = true, autoReload = true, snapCamera = false, range = 2000,
        intervalMs = 100, part = "Head", priority = "Distance", preferred = "Primary" }
    local tab = window:CreateTab("Ragebot", 4483362458)
    local label = tab:CreateLabel("Loading weapon controller…")
    local widgets, connections, patches = {}, {}, {}
    local alive, ready = true, false
    local targetPlayer, targetPart, shootingItem, shootingAction
    local fighterController, mechanics
    local featurePack
    local lastFire, lastEquip, lastReload = -math.huge, -math.huge, -math.huge
    local now = os.clock
    local nextScan=0
    local nextAttackAt=0
    local renderName = "SiloRage_" .. game:GetService("HttpService"):GenerateGUID(false)
    local restoreName = renderName .. "_Restore"
    local steadyName=renderName.."_SteadyCamera"
    local pendingRestore,pendingAttack,pendingRecovery
    local controllerDecision,acceptedMelee= nil,0
    local sentCount, directMeleeCount = 0, 0
    local message, lastLabel, sinceLabel = "Off", nil, 0
    local function clearTarget()
        targetPlayer, targetPart = nil, nil
        nextScan=0
    end
    local function finishShooting()
        -- Direct actions do not own native controller input or animation state.
        shootingItem,shootingAction=nil,nil
    end
    local function restorePosition()
        RunService:UnbindFromRenderStep(steadyName)
        pendingAttack=nil
        pendingRecovery=nil
        local saved = pendingRestore
        pendingRestore = nil
        if saved and saved.root.Parent and player.Character == saved.character then
            saved.root.CFrame = saved.cframe
        end
    end
    local function pause(text)
        nextAttackAt=0
        restorePosition()
        clearTarget()
        finishShooting()
        message = text
    end
    local function cleanup()
        if not alive then return end
        alive = false
        pause("Unloaded")
        RunService:UnbindFromRenderStep(renderName)
        RunService:UnbindFromRenderStep(restoreName)
        for _, connection in connections do connection:Disconnect() end
        for index = #patches, 1, -1 do
            local patch = patches[index]
            if patch.module[patch.key] == patch.wrapper then patch.module[patch.key] = patch.ownOriginal end
        end
    end
    local function toggle(name, key)
        widgets[key] = tab:CreateToggle({ Name = name, CurrentValue = state[key], Flag = "RB_" .. key,
            Callback = function(value)
                state[key] = value
                restorePosition()
                clearTarget()
                if key == "pointBlank" and not value then restorePosition() end
                if key == "enabled" and not value then pause("Off") end
                if key == "enabled" and value and not ready then
                    Rayfield:Notify({ Title = "Ragebot", Content = "Read the weapon-controller status in this tab.", Duration = 6 })
                end
            end })
    end
    local function dropdown(name, key, options)
        widgets[key] = tab:CreateDropdown({ Name = name, Options = options, CurrentOption = { state[key] },
            MultipleOptions = false, Flag = "RB_" .. key, Callback = function(value)
                state[key] = type(value) == "table" and value[1] or value
                restorePosition()
                clearTarget()
            end })
    end
    toggle("Enable ragebot", "enabled")
    toggle("Only while holding V", "holdV")
    toggle("Point-blank attacks (near-target position)", "pointBlank")
    toggle("Keep target until invalid", "sticky")
    dropdown("Target part", "part", { "Head", "Body", "Random" })
    dropdown("Target priority", "priority", { "Distance", "Health", "Flagged" })
    dropdown("Preferred weapon slot", "preferred", { "Primary", "Secondary", "Melee" })
    dropdown("Melee attack", "meleeAttack", { "Light", "Heavy" })
    tab:CreateButton({Name="Apply rewritten ragebot preset",Callback=function()
        widgets.enabled:Set(false)
        widgets.preferred:Set({"Melee"})
        widgets.meleeAttack:Set({"Light"})
        widgets.part:Set({"Head"})
        widgets.pointBlank:Set(true)
        widgets.snapCamera:Set(false)
        widgets.wallCheck:Set(false)
        widgets.holdV:Set(false)
        widgets.sticky:Set(true)
        widgets.intervalMs:Set(50)
        widgets.enabled:Set(true)
        Rayfield:Notify({Title="Rewritten ragebot",Content="Separate melee/gun plans; early render restoration; no camera hold. Change Preferred weapon slot for guns. Sends are not confirmed hits.",Duration=8})
    end})
    toggle("Switch guns when empty", "autoSwitch")
    toggle("Auto reload", "autoReload")
    toggle("Ignore teammates / allies", "teamCheck")
    toggle("Check line of sight", "wallCheck")
    toggle("Skip deflecting katana", "skipDeflect")
    toggle("Snap camera to target", "snapCamera")
    widgets.range = tab:CreateSlider({ Name = "Maximum target distance", Range = { 10, 2000 },
        Increment = 10, Suffix = "studs", CurrentValue = state.range, Flag = "RB_range",
        Callback = function(value) state.range = value end })
    widgets.intervalMs = tab:CreateSlider({ Name = "Minimum firing interval", Range = { 50, 1000 },
        Increment = 10, Suffix = "ms", CurrentValue = state.intervalMs, Flag = "RB_interval",
        Callback = function(value) state.intervalMs = value end })
    tab:CreateLabel("Choose a weapon and target settings. Assign a key beside Enable ragebot; V is the optional extra hold condition.")
    tab:CreateLabel("Speed multiplier: Combat → Weapons → Rapid fire.")

    local function path(root, names)
        for _, name in names do
            root = root:FindFirstChild(name)
            if not root then error("Missing ragebot module: " .. table.concat(names, ".")) end
        end
        return root
    end
    local loaded, failure = pcall(function()
        fighterController=require(path(player.PlayerScripts,{"Controllers","FighterController"}))
        local utility=require(path(RS,{"Modules","Utility"}))
        local enums=require(path(RS,{"Modules","EnumLibrary"}))
        local useItem=path(RS,{"Remotes","Replication","Fighter","UseItem"})
        assert(useItem:IsA("RemoteEvent"),"UseItem must be a RemoteEvent")
        assert(type(utility.EncodeCFrame)=="function","Utility.EncodeCFrame is unavailable")
        local function enumValue(name)
            local ok,value=pcall(function()return enums:ToEnum(name)end)
            if ok then return value end
        end
        local actions={light=enumValue("StartShooting"),heavy=enumValue("StartAiming"),reload=enumValue("StartReloading")}
        assert(actions.light~=nil,"StartShooting is unavailable")
        local animations={light=enumValue("AttackAnimation1") or enumValue("Attack1"),
            heavy=enumValue("HeavyAttackAnimation1") or enumValue("HeavyAttack1")}
        local spectate
        local controllers=player.PlayerScripts:FindFirstChild("Controllers")
        local module=controllers and controllers:FindFirstChild("SpectateController")
        if module then local ok,value=pcall(require,module) if ok then spectate=value end end
        local function getRoot(character)
            return character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("HRP"))
        end
        local function getPart(character)
            local names = state.part == "Body" and { "HitboxBody", "PhysicalHitboxBody", "UpperTorso", "Torso", "HumanoidRootPart", "HRP" }
                or { "PhysicalHitboxHead", "HitboxHead", "HitboxHeadSmall", "Head" }
            for _, name in names do
                local part = character:FindFirstChild(name, true)
                if part and part:IsA("BasePart") then return part end
            end
        end
        local function fighterFor(other)
            if type(fighterController.GetFighter) == "function" then
                local fighter = fighterController:GetFighter(other)
                if fighter then return fighter end
            end
            if other == player then return fighterController.LocalFighter end
        end
        local function immune(other, character)
            if character:FindFirstChildOfClass("ForceField") then return true end
            local fighter = fighterFor(other)
            local data = fighter and (fighter.Data or (fighter.Entity and fighter.Entity.Data))
            return data and data.IsInvincible == true
        end
        local function isEnemy(other)
            if other == player then return false end
            if not state.teamCheck then return true end
            local duel = spectate and spectate.CurrentDuelSubject
            if duel and type(duel.GetDueler) == "function" then
                local dueler = duel:GetDueler(player)
                local localTeam = dueler and dueler:Get("TeamID")
                if localTeam ~= nil then
                    for _, opponent in pairs(duel.Duelers or {}) do
                        if opponent.Player == other then
                            local otherTeam = opponent:Get("TeamID")
                            if otherTeam ~= nil then return localTeam ~= otherTeam end
                        end
                    end
                end
            end
            local localTeam, otherTeam = player:GetAttribute("TeamID"), other:GetAttribute("TeamID")
            if localTeam ~= nil and otherTeam ~= nil then return localTeam ~= otherTeam end
            if not player.Neutral and not other.Neutral and player.Team and player.Team == other.Team then return false end
            return not (other.Character and other.Character:GetAttribute("IsAlly") == true)
        end
        local function candidate(other, origin, params)
            if not isEnemy(other) then return end
            local character = other.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if not humanoid or humanoid.Health <= 0 or immune(other, character) then return end
            if state.skipDeflect then
                local otherFighter = fighterFor(other)
                local equipped = otherFighter and otherFighter.EquippedItem
                local model = equipped and equipped.ViewModel
                if model and model.Name == "Katana" and type(equipped._attack_cooldown) == "number"
                    and equipped._attack_cooldown > tick() then return end
            end
            local root, part = getRoot(character), getPart(character)
            if not root or not part then return end
            if featurePack and not featurePack:qualifies(other,part) then return end
            local distance = (root.Position - origin).Magnitude
            if distance > state.range or (part.Position - origin).Magnitude < 0.01 then return end
            if state.wallCheck then
                local hit = workspace:Raycast(origin, part.Position - origin, params)
                if hit and not hit.Instance:IsDescendantOf(character) then return end
            end
            local score=state.priority=="Health" and humanoid.Health or distance
            if state.priority=="Flagged" and ((featurePack and featurePack.suspects[other]) or other:GetAttribute("Hacker")==true) then score-=1000000 end
            return part, score, distance
        end
        local function chooseTarget(root)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            local excluded = { player.Character }
            if workspace.CurrentCamera then table.insert(excluded, workspace.CurrentCamera) end
            params.FilterDescendantsInstances = excluded
            if state.sticky and targetPlayer and targetPlayer.Parent==Players then
                local part=candidate(targetPlayer,root.Position,params)
                if part then return targetPlayer,part end
            end
            local bestPlayer, bestPart, bestScore, bestDistance = nil, nil, math.huge, math.huge
            for _, other in Players:GetPlayers() do
                local part, score, distance = candidate(other, root.Position, params)
                if part and (score < bestScore or (score == bestScore and distance < bestDistance)) then
                    bestPlayer, bestPart, bestScore, bestDistance = other, part, score, distance
                end
            end
            return bestPlayer, bestPart
        end
        local function ammo(item, key)
            if not item or type(item.Get) ~= "function" then return end
            local value = item:Get(key)
            return type(value) == "number" and value or nil
        end
        local function available(item)
            if not item then return false end
            local count = ammo(item, "Ammo")
            return count == nil or count > 0 or (ammo(item, "AmmoReserve") or 0) > 0
        end
        local function equipGun(fighter, time)
            local preferred = state.preferred == "Melee" and 3 or (state.preferred == "Secondary" and 2 or 1)
            local items = fighter.Items or {}
            local desiredSlot = preferred
            local desired = items[preferred]
            local alternate = items[preferred == 1 and 2 or 1]
            if preferred~=3 and state.autoSwitch and alternate then
                local empty = desired and ammo(desired, "Ammo") == 0
                local alternateLoaded = (ammo(alternate, "Ammo") or 0) > 0
                if not available(desired) or (empty and alternateLoaded) then
                    desiredSlot, desired = preferred == 1 and 2 or 1, alternate
                end
            end
            if not desired then return nil, "No item found in the selected weapon slot" end
            if fighter.EquippedItem ~= desired then
                finishShooting()
                if time - lastEquip >= 0.25 then
                    assert(type(fighter.EquipItem) == "function", "Local fighter EquipItem is missing.")
                    fighter:EquipItem(desiredSlot)
                    lastEquip = time
                end
                return nil, "Equipping " .. tostring(desired.Name or desiredSlot)
            end
            return desired
        end

        local function exclusions(other)
            local params=RaycastParams.new()
            params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances={player.Character,other.Character,workspace.CurrentCamera}
            params.RespectCanCollide=true
            params.IgnoreWater=true
            return params
        end
        local function attackPart(other,base)
            if state.part~="Random" or math.random(1,2)==1 then return base end
            return other.Character:FindFirstChild("HitboxBody",true)
                or other.Character:FindFirstChild("UpperTorso",true)
                or other.Character:FindFirstChild("Torso",true) or getRoot(other.Character) or base
        end
        local function choosePose(other,part)
            local root=getRoot(other.Character)
            if not root then return end
            local params=exclusions(other)
            for _,offset in {Vector3.new(0,1,2),Vector3.new(0,1,-2),Vector3.new(2,1,0),Vector3.new(-2,1,0),Vector3.new(0,3,0)} do
                local point=(root.CFrame*CFrame.new(offset)).Position
                local segment=point-part.Position
                if segment.Magnitude>0.001 and not workspace:Raycast(part.Position,segment,params) then
                    return CFrame.lookAt(point,part.Position)
                end
            end
        end
        local function makePlan(item,other,part,root)
            local melee=state.preferred=="Melee"
            local heavy=melee and state.meleeAttack=="Heavy"
            local kind=heavy and "heavy" or "light"
            local pose=root.CFrame
            if state.pointBlank then pose=choosePose(other,part) end
            if not pose then return nil,"No clear near-target attack position" end
            local objectID=item:Get("ObjectID")
            if objectID==nil then return nil,"Equipped item has no ObjectID" end
            local meta=melee and animations[kind] or nil
            if melee and meta==nil then return nil,"Melee animation enum is unavailable: "..kind end
            local action=actions[kind]
            if action==nil then return nil,"Weapon action enum is unavailable: "..kind end
            local cf=part.CFrame
            local origin=pose.Position
            if (part.Position-origin).Magnitude<0.001 then return nil,"Attack origin is too close to the target center" end
            local hit={}
            hit[utf8.char(0)]=utility:EncodeCFrame(CFrame.lookAt(origin,part.Position))
            hit[utf8.char(1)]=utility:EncodeCFrame(cf)
            hit[utf8.char(2)]=part
            hit[utf8.char(3)]=utility:EncodeCFrame(cf:ToObjectSpace(CFrame.new(part.Position)))
            if not melee and item.Name=="Revolver" then hit[utf8.char(4)]=true end
            local payload={[utf8.char(1)]=hit}
            if melee then payload[utf8.char(2)]=meta
            elseif item.IsRaycast==true or (item.Info and item.Info.IsRaycast==true) then payload[utf8.char(2)]=true end
            return {item=item,other=other,part=part,pose=pose,origin=origin,payload=payload,
                objectID=objectID,action=action,melee=melee,heavy=heavy}
        end
        local function executePlan(plan,root)
            if state.pointBlank then
                pendingRestore={root=root,character=player.Character,cframe=root.CFrame}
                root.CFrame=plan.pose
            end
            -- Keep the existing silent-aim hook from replacing this fully planned envelope.
            shootingItem=plan.item
            useItem:FireServer(plan.objectID,plan.action,plan.payload,nil)
            shootingItem=nil
            sentCount+=1
            if plan.melee then directMeleeCount+=1 end
            if featurePack then featurePack:onShot(plan.origin,plan.part.Position) end
            message=(plan.melee and (plan.heavy and "Heavy melee" or "Light melee") or "Gun")
                .." request sent: "..sentCount.." | target: "..plan.other.Name.." (hits unconfirmed)"
        end
        local function step()
            -- Restoration also runs here if rendering is throttled or no render frame occurred.
            restorePosition()
            if not state.enabled then pause("Off") return end
            if featurePack and featurePack.state.freecam then pause("Paused: freecam") return end
            if Input:GetFocusedTextBox() then pause("Paused: text input focused") return end
            if state.holdV and not Input:IsKeyDown(Enum.KeyCode.V) then pause("Hold V to run") return end
            local root=getRoot(player.Character)
            local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if not root or not humanoid or humanoid.Health<=0 then pause("Waiting for your character") return end
            local time=now()
            -- Do not repeat target scans, raycasts or encoding while an attack is rate-limited.
            if time<nextAttackAt then return end
            if featurePack and not featurePack.state.autoShoot then pause("Auto shoot is OFF in Rage Extras") return end
            local fighter=fighterFor(player)
            if not fighter then pause("Waiting for local fighter") return end
            if not targetPlayer or not targetPart or not targetPart.Parent or time>=nextScan then
                targetPlayer,targetPart=chooseTarget(root)
                nextScan=time+0.1
            end
            if not targetPart then message="No eligible target" nextAttackAt=time+0.1 return end
            -- Revalidate cached ownership, character and protection state before every action.
            local part=candidate(targetPlayer,root.Position,exclusions(targetPlayer))
            if not part then clearTarget() message="Target became ineligible" return end
            targetPart=part
            local item,status=equipGun(fighter,time)
            if not item then message=status return end
            local melee=state.preferred=="Melee"
            if not melee and ammo(item,"Ammo")==0 then
                if state.autoReload and (ammo(item,"AmmoReserve") or 0)>0 and time-lastReload>=0.75 then
                    local id=item:Get("ObjectID")
                    local reloadKind=enumValue("Reload")
                    if id~=nil and actions.reload~=nil and reloadKind~=nil then
                        useItem:FireServer(id,actions.reload,{[utf8.char(1)]=reloadKind,[utf8.char(2)]=reloadKind},nil)
                        lastReload=time
                    end
                end
                message="Waiting for gun ammo / reload" nextAttackAt=time+0.1 return
            end
            local plan,reason=makePlan(item,targetPlayer,attackPart(targetPlayer,targetPart),root)
            if not plan then message=reason nextAttackAt=time+0.1 return end
            -- No catch-up loop after a slow frame: at most one action is sent per Heartbeat.
            local multiplier=featurePack and featurePack.state.rapidFire and featurePack.state.rapidMultiplier or 1
            local interval=math.max(0.001,math.max(0.05,state.intervalMs/1000)/multiplier)
            nextAttackAt=time+interval
            executePlan(plan,root)
        end
        local first=Enum.RenderPriority.First and Enum.RenderPriority.First.Value or 0
        RunService:BindToRenderStep(restoreName,first,restorePosition)
        RunService:BindToRenderStep(renderName,Enum.RenderPriority.Last.Value+3,function()
            if alive and state.enabled and state.snapCamera and targetPart and targetPart.Parent then
                local camera=workspace.CurrentCamera
                if camera and (targetPart.Position-camera.CFrame.Position).Magnitude>0.001 then
                    camera.CFrame=CFrame.lookAt(camera.CFrame.Position,targetPart.Position)
                end
            end
        end)
        ready=true
        local busy=false
        table.insert(connections,RunService.Heartbeat:Connect(function(dt)
            if not alive or busy then return end
            busy=true
            local ok,reason=pcall(step)
            busy=false
            if not ok then
                state.enabled=false
                pause("Ragebot error: "..tostring(reason))
                widgets.enabled:Set(false)
                message="Ragebot error: "..tostring(reason)
                warn(message)
            end
            sinceLabel+=dt
            if sinceLabel>=0.2 then
                sinceLabel=0
                local text=message.." | Point-blank: "..(state.pointBlank and "ON" or "OFF")
                    .." | LOS: "..(state.wallCheck and "ON" or "OFF").." | planner-1"
                if text~=lastLabel then lastLabel=text label:Set(text) end
            end
        end))
    end)
    if not loaded then
        cleanup()
        label:Set("Unavailable: " .. tostring(failure))
        Rayfield:Notify({ Title = "Ragebot", Content = tostring(failure), Duration = 8 })
        return cleanup, nil
    end
    label:Set(message)
    table.insert(connections, Input.InputBegan:Connect(function(input, processed)
        if not Rayfield.supportsKeybinds and not processed and not Input:GetFocusedTextBox() and input.KeyCode == Enum.KeyCode.RightAlt then
            widgets.enabled:Set(not state.enabled)
        end
    end))
    local api = {}
    function api:setFeaturePack(value) featurePack=value end
    function api:getTarget() return targetPlayer,targetPart end
    function api:getDiagnostics()
        return {status=message,sent=sentCount,acceptedMelee=0,settling=false,holding=false,
            directMelee=directMeleeCount,meleeDispatch="Planned UseItem",pointBlank=state.pointBlank,
            wallCheck=state.wallCheck,revision="planner-1",nextAttackAt=nextAttackAt}
    end
    function api:isActive() return alive and ready and state.enabled and targetPart ~= nil end
    function api:hasShotOverride() return self:isActive() and (shootingItem ~= nil or pendingAttack~=nil) end
    function api:export() return validateRageConfig(state) end
    function api:prepare(saved)
        local normalized = validateRageConfig(saved)
        return function()
            widgets.enabled:Set(false)
            for key, value in pairs(normalized) do
                if key ~= "enabled" then
                    local dropdownValue = key == "part" or key == "priority" or key == "preferred" or key == "meleeAttack" or key == "meleeDispatch"
                    if widgets[key] then widgets[key]:Set(dropdownValue and { value } or value) else state[key]=value end
                end
            end
            widgets.enabled:Set(normalized.enabled)
        end
    end
    return cleanup, api
end


local function aimlockAlpha(smoothing, dt)
    -- A larger smoothing value gives a longer response time, independent of FPS.
    return 1 - math.exp(-60 * math.clamp(dt, 0, 0.1) / smoothing)
end

local function validateVisualAimConfig(saved)
    assert(type(saved) == "table", "ESP/aimlock settings are missing.")
    local normalized = {}
    for _, key in { "esp", "tracers", "boxes", "fill", "chams", "espTeamCheck",
        "aimlock", "holdRightMouse", "aimTeamCheck", "wallCheck" } do
        assert(type(saved[key]) == "boolean", "Invalid ESP/aimlock setting: " .. key)
        normalized[key] = saved[key]
    end
    for key, bounds in { smoothing = { 1, 100 }, radius = { 20, 800 }, opacity = { 0, 100 } } do
        local value = saved[key]
        assert(type(value) == "number" and value == value and value >= bounds[1]
            and value <= bounds[2], "Invalid ESP/aimlock setting: " .. key)
        normalized[key] = value
    end
    assert(saved.part == "Head" or saved.part == "Body" or saved.part == "Closest", "Invalid aimlock target part.")
    local color=saved.color or {90,200,255}
    assert(type(color)=="table" and #color==3,"Invalid ESP colour")
    normalized.color={}
    for i=1,3 do
        local channel=color[i]
        assert(type(channel)=="number" and channel==channel and channel>=0 and channel<=255 and channel%1==0,"Invalid ESP colour channel")
        normalized.color[i]=channel
    end
    normalized.part = saved.part
    return normalized
end

local function installVisualAim(window, Rayfield, player)
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local Input = game:GetService("UserInputService")
    local state = { esp = false, tracers = false, boxes = true, fill = false, chams = true,
        espTeamCheck = false, aimlock = false, holdRightMouse = false, aimTeamCheck = false,
        wallCheck = true, smoothing = 10, radius = 300, opacity = 25, part = "Head",color={90,200,255} }
    local widgets, actors, connections = {}, {}, {}
    local alive, lockedPlayer, lastError = true, nil, nil
    local featurePack, aimSuppressed
    local trackedPart
    local binding = "SandboxVisualAim_" .. game:GetService("HttpService"):GenerateGUID(false)
    local gui = Instance.new("ScreenGui")
    gui.Name = "SandboxESP"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 80
    gui.Parent = player:WaitForChild("PlayerGui")
    local tint = Color3.fromRGB(90, 200, 255)
    local tab = window:CreateTab("ESP", 4483362458)
    local aimTab = window:CreateTab("Aimlock", 4483362458)
    local status = aimTab:CreateLabel("Enable aimlock to track players. Higher smoothing = slower tracking.")
    local function toggle(where, name, key)
        widgets[key] = where:CreateToggle({ Name = name, CurrentValue = state[key], Flag = "VA_" .. key,
            Callback = function(value)
                state[key] = value
                if key == "aimlock" then lockedPlayer = nil end
            end })
    end
    widgets.color=tab:CreateColorPicker({Name="ESP colour",Flag="VA_Color",Color=tint,Callback=function(value)
        state.color={math.floor(value.R*255+0.5),math.floor(value.G*255+0.5),math.floor(value.B*255+0.5)}
        tint=Color3.fromRGB(table.unpack(state.color))
        for _,actor in pairs(actors)do
            actor.box.BackgroundColor3=tint actor.outline.Color=tint actor.tracer.BackgroundColor3=tint
            actor.info.TextColor3=tint actor.dot.BackgroundColor3=tint
            if actor.highlight then actor.highlight.FillColor=tint actor.highlight.OutlineColor=tint end
            for _,line in pairs(actor.skeleton)do line.BackgroundColor3=tint end
        end
    end})
    toggle(tab, "Enable ESP", "esp")
    toggle(tab, "Tracers", "tracers")
    toggle(tab, "Boxes", "boxes")
    toggle(tab, "Box fill", "fill")
    toggle(tab, "Chams (through walls)", "chams")
    toggle(tab, "Ignore teammates", "espTeamCheck")
    widgets.opacity = tab:CreateSlider({ Name = "Fill / chams opacity", Range = { 0, 100 }, Increment = 1,
        Suffix = "%", CurrentValue = state.opacity, Flag = "VA_opacity",
        Callback = function(value) state.opacity = value end })
    toggle(aimTab, "Enable aimlock", "aimlock")
    toggle(aimTab, "Only while holding right mouse", "holdRightMouse")
    toggle(aimTab, "Ignore teammates", "aimTeamCheck")
    toggle(aimTab, "Check line of sight", "wallCheck")
    widgets.smoothing = aimTab:CreateSlider({ Name = "Smoothing (higher = slower)", Range = { 1, 100 },
        Increment = 1, CurrentValue = state.smoothing, Flag = "VA_smoothing",
        Callback = function(value) state.smoothing = value end })
    widgets.radius = aimTab:CreateSlider({ Name = "Aimlock radius", Range = { 20, 800 }, Increment = 10,
        CurrentValue = state.radius, Suffix = "pixels", Flag = "VA_radius",
        Callback = function(value) state.radius = value end })
    widgets.part = aimTab:CreateDropdown({ Name = "Target part", Options = { "Head", "Body", "Closest" },
        CurrentOption = { state.part }, MultipleOptions = false, Flag = "VA_part",
        Callback = function(value)
            state.part = type(value) == "table" and value[1] or value
            lockedPlayer = nil
        end })

    local function opponent(other, teamCheck)
        if other~=player and teamCheck and featurePack and featurePack.isTeammate and featurePack:isTeammate(other) then return false end
        return other ~= player and (not teamCheck or player.Neutral or other.Neutral
            or not player.Team or other.Team ~= player.Team)
    end
    local function removeActor(other)
        local actor = actors[other]
        if not actor then return end
        actor.box:Destroy()
        actor.tracer:Destroy()
        for _,instance in actor.extras do instance:Destroy() end
        if actor.highlight then actor.highlight:Destroy() end
        actors[other] = nil
        if lockedPlayer == other then lockedPlayer = nil end
    end
    local function makeActor(other)
        local box = Instance.new("Frame")
        box.Name = "PlayerBox"
        box.BorderSizePixel = 0
        box.BackgroundColor3 = tint
        box.Visible = false
        box.Parent = gui
        local outline = Instance.new("UIStroke")
        outline.Color = tint
        outline.Thickness = 2
        outline.Parent = box
        local tracer = Instance.new("Frame")
        tracer.Name = "PlayerTracer"
        tracer.AnchorPoint = Vector2.new(0.5, 0.5)
        tracer.BorderSizePixel = 0
        tracer.BackgroundColor3 = tint
        tracer.Visible = false
        tracer.Parent = gui
        local info=Instance.new("TextLabel") info.Name="PlayerInfo" info.BackgroundTransparency=1 info.TextColor3=tint
        info.TextSize=13 info.TextWrapped=true info.Size=UDim2.fromOffset(220,48) info.Visible=false info.Parent=gui
        local health=Instance.new("Frame") health.BorderSizePixel=0 health.BackgroundColor3=Color3.fromRGB(25,25,25) health.Visible=false health.Parent=gui
        local healthFill=Instance.new("Frame") healthFill.BorderSizePixel=0 healthFill.BackgroundColor3=Color3.fromRGB(60,255,100) healthFill.Parent=health
        local dot=Instance.new("Frame") dot.BorderSizePixel=0 dot.BackgroundColor3=tint dot.Size=UDim2.fromOffset(7,7) dot.AnchorPoint=Vector2.new(0.5,0.5) dot.Visible=false dot.Parent=gui
        local dotCorner=Instance.new("UICorner") dotCorner.CornerRadius=UDim.new(1,0) dotCorner.Parent=dot
        local actor = { box = box, outline = outline, tracer = tracer, info=info,health=health,healthFill=healthFill,dot=dot,
            skeleton={},extras={info,health,dot} }
        actors[other] = actor
        return actor
    end
    local function getBounds(camera, character)
        local cf, size = character:GetBoundingBox()
        local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
        for _, x in { -1, 1 } do
            for _, y in { -1, 1 } do
                for _, z in { -1, 1 } do
                    local point = camera:WorldToViewportPoint(cf * Vector3.new(size.X * x / 2, size.Y * y / 2, size.Z * z / 2))
                    -- Skip boxes intersecting the camera plane to avoid huge inverted rectangles.
                    if point.Z <= 0.05 then return end
                    minX, minY = math.min(minX, point.X), math.min(minY, point.Y)
                    maxX, maxY = math.max(maxX, point.X), math.max(maxY, point.Y)
                end
            end
        end
        local viewport = camera.ViewportSize
        if maxX < 0 or maxY < 0 or minX > viewport.X or minY > viewport.Y then return end
        return minX, minY, maxX, maxY
    end
    local function drawActor(other, camera)
        local actor = actors[other] or makeActor(other)
        actor.box.Visible, actor.tracer.Visible = false, false
        for _,instance in actor.extras do instance.Visible=false end
        local character = other.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local show = state.esp and opponent(other, state.espTeamCheck) and character
            and character.Parent and humanoid and humanoid.Health > 0
        local extras=featurePack and featurePack.state
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if show and extras then
            if not root or (root.Position-camera.CFrame.Position).Magnitude>extras.espRange then show=false end
            if not extras.espLobby and featurePack:isInDuel()==false then show=false end
        end
        if actor.character ~= character then
            if actor.highlight then actor.highlight:Destroy() actor.highlight = nil end
            actor.character = character
        end
        if show and state.chams and not actor.highlight then
            local highlight = Instance.new("Highlight")
            highlight.Name = "SandboxCham"
            highlight.Adornee = character
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.FillColor, highlight.OutlineColor = tint, tint
            highlight.OutlineTransparency = 0
            highlight.Parent = character
            actor.highlight = highlight
        end
        if actor.highlight then
            actor.highlight.Enabled = not not (show and state.chams)
            actor.highlight.FillTransparency = 1 - state.opacity / 100
        end
        if not show or not (state.boxes or state.fill or state.tracers or extras) then return end
        local left, top, right, bottom = getBounds(camera, character)
        if not left then return end
        actor.box.Position = UDim2.fromOffset(left, top)
        actor.box.Size = UDim2.fromOffset(math.max(1, right - left), math.max(1, bottom - top))
        actor.box.BackgroundTransparency = state.fill and (1 - state.opacity / 100) or 1
        actor.outline.Enabled = state.boxes
        actor.box.Visible = state.boxes or state.fill
        if extras then
            local text={}
            if extras.espNames then table.insert(text,other.DisplayName or other.Name) end
            if extras.espDistance then table.insert(text,string.format("%.0f studs",(root.Position-camera.CFrame.Position).Magnitude)) end
            if extras.espHealth then table.insert(text,string.format("%d HP",humanoid.Health)) end
            if extras.espWeapon then
                local name=featurePack:getWeaponName(other)
                if name then table.insert(text,name) end
            end
            actor.info.Text=table.concat(text," | ") actor.info.Position=UDim2.fromOffset((left+right)/2-110,top-48) actor.info.Visible=#text>0
            actor.health.Position=UDim2.fromOffset(left-7,top) actor.health.Size=UDim2.fromOffset(4,math.max(1,bottom-top))
            local fraction=math.clamp(humanoid.Health/math.max(1,humanoid.MaxHealth),0,1)
            actor.healthFill.Position=UDim2.fromScale(0,1-fraction) actor.healthFill.Size=UDim2.fromScale(1,fraction)
            actor.health.Visible=extras.espHealth
            local head=character:FindFirstChild("Head")
            if extras.espHead and head then
                local point,onScreen=camera:WorldToViewportPoint(head.Position)
                actor.dot.Position=UDim2.fromOffset(point.X,point.Y) actor.dot.Visible=onScreen and point.Z>0
            end
            if extras.espSkeleton then
                local pairsR15={{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},
                    {"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
                    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},
                    {"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}}
                local pairsR6={{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
                for index,pair in character:FindFirstChild("UpperTorso") and pairsR15 or pairsR6 do
                    local a,b=character:FindFirstChild(pair[1]),character:FindFirstChild(pair[2])
                    if a and b then
                        local p,onA=camera:WorldToViewportPoint(a.Position) local q,onB=camera:WorldToViewportPoint(b.Position)
                        if onA and onB and p.Z>0 and q.Z>0 then
                            local line=actor.skeleton[index]
                            if not line then
                                line=Instance.new("Frame") line.BorderSizePixel=0 line.BackgroundColor3=tint line.AnchorPoint=Vector2.new(0.5,0.5) line.Parent=gui
                                actor.skeleton[index]=line table.insert(actor.extras,line)
                            end
                            local delta=Vector2.new(q.X-p.X,q.Y-p.Y)
                            line.Position=UDim2.fromOffset((p.X+q.X)/2,(p.Y+q.Y)/2) line.Size=UDim2.fromOffset(delta.Magnitude,1)
                            line.Rotation=math.deg(math.atan2(delta.Y,delta.X)) line.Visible=true
                        end
                    end
                end
            end
        end
        if state.tracers then
            local origin = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y - 5)
            local destination = Vector2.new((left + right) / 2, bottom)
            local delta = destination - origin
            actor.tracer.Position = UDim2.fromOffset((origin.X + destination.X) / 2, (origin.Y + destination.Y) / 2)
            actor.tracer.Size = UDim2.fromOffset(delta.Magnitude, 2)
            actor.tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
            actor.tracer.Visible = true
        end
    end
    local function aimPart(other, camera, params)
        if not other or other.Parent ~= Players or not opponent(other, state.aimTeamCheck) then return end
        local character = other.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return end
        local part
        if state.part == "Head" or state.part=="Closest" then part = character:FindFirstChild("Head", true)
            or (state.part=="Closest" and (character:FindFirstChild("UpperTorso",true) or character:FindFirstChild("HumanoidRootPart",true)))
        else
            part = character:FindFirstChild("UpperTorso", true) or character:FindFirstChild("Torso", true)
                or character:FindFirstChild("HumanoidRootPart", true)
        end
        if not part or not part:IsA("BasePart") then return end
        if state.part=="Closest" then
            local head=character:FindFirstChild("Head",true)
            local body=character:FindFirstChild("UpperTorso",true) or character:FindFirstChild("HumanoidRootPart",true)
            local best=math.huge
            for _,candidate in {head,body} do
                if candidate then local p,onScreen=camera:WorldToViewportPoint(candidate.Position)
                    local d=(Vector2.new(p.X,p.Y)-camera.ViewportSize/2).Magnitude
                    if onScreen and d<best then part,best=candidate,d end
                end
            end
        end
        if featurePack and not featurePack:qualifies(other,part) then return end
        local point, visible = camera:WorldToViewportPoint(part.Position)
        if not visible or point.Z <= 0 then return end
        local distance = (Vector2.new(point.X, point.Y) - camera.ViewportSize / 2).Magnitude
        if distance > state.radius then return end
        if state.wallCheck and not (featurePack and featurePack.state.aimTrackWalls) then
            local result = workspace:Raycast(camera.CFrame.Position, part.Position - camera.CFrame.Position, params)
            if result and not result.Instance:IsDescendantOf(character) then return end
        end
        return part, distance
    end
    local function track(camera, dt)
        if (aimSuppressed and aimSuppressed()) or not state.aimlock or Input:GetFocusedTextBox()
            or (featurePack and not featurePack:allowsAim())
            or (state.holdRightMouse and not Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)) then
            lockedPlayer = nil
            return
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local excluded = { camera }
        if player.Character then table.insert(excluded, player.Character) end
        params.FilterDescendantsInstances = excluded
        if featurePack and featurePack.state.aimContinuous then lockedPlayer=nil end
        local part = aimPart(lockedPlayer, camera, params)
        if not part then
            lockedPlayer = nil
            local best = state.radius
            for _, other in Players:GetPlayers() do
                local candidate, distance = aimPart(other, camera, params)
                if candidate and distance <= best then
                    part, lockedPlayer, best = candidate, other, distance
                end
            end
        end
        trackedPart=part
        if part then
            local origin = camera.CFrame.Position
            if (part.Position - origin).Magnitude > 0.001 then
                local position=featurePack and featurePack:prediction(part,featurePack.state.aimPrediction) or part.Position
                local goal=CFrame.lookAt(origin,position)
                camera.CFrame = featurePack and featurePack.state.aimInstant and goal or camera.CFrame:Lerp(goal, aimlockAlpha(state.smoothing, dt))
            end
        end
    end
    local function cleanup()
        if not alive then return end
        alive = false
        RunService:UnbindFromRenderStep(binding)
        for _, connection in connections do connection:Disconnect() end
        local keys = {}
        for other in pairs(actors) do table.insert(keys, other) end
        for _, other in keys do removeActor(other) end
        gui:Destroy()
    end
    table.insert(connections, Players.PlayerRemoving:Connect(removeActor))
    local statusElapsed = 0
    RunService:BindToRenderStep(binding, Enum.RenderPriority.Last.Value + 2, function(dt)
        if not alive then return end
        local ok, message = pcall(function()
            local camera = workspace.CurrentCamera
            if not camera then return end
            for _, other in Players:GetPlayers() do
                if other ~= player then drawActor(other, camera) end
            end
            track(camera, dt)
            statusElapsed += dt
            if statusElapsed >= 0.25 then
                statusElapsed = 0
                if lastError then status:Set(lastError)
                elseif not state.aimlock then status:Set("Aimlock off. Higher smoothing = slower tracking.")
                elseif lockedPlayer then status:Set("Tracking " .. lockedPlayer.Name .. " | smoothing " .. state.smoothing)
                elseif state.holdRightMouse and not Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                    status:Set("Hold right mouse to acquire a target.")
                else status:Set("No target: check radius, team filter, visibility, and living players.") end
            end
        end)
        if not ok then
            state.esp, state.aimlock = false, false
            lockedPlayer = nil
            lastError = "ESP/aimlock error: " .. tostring(message)
            status:Set(lastError)
            for _, actor in pairs(actors) do
                actor.box.Visible, actor.tracer.Visible = false, false
                if actor.highlight then actor.highlight.Enabled = false end
                for _,instance in actor.extras do instance.Visible=false end
            end
            warn(lastError)
        end
    end)
    local api = {}
    function api:setFeaturePack(value) featurePack=value end
    function api:setAimSuppressed(callback) aimSuppressed=callback end
    function api:getLockTarget()
        local camera=workspace.CurrentCamera
        if not alive or not state.aimlock or not lockedPlayer or not camera or not trackedPart or not trackedPart.Parent then return end
        local humanoid=lockedPlayer.Character and lockedPlayer.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health<=0 then return end
        return trackedPart
    end
    function api:export() return validateVisualAimConfig(state) end
    function api:prepare(saved)
        local normalized = validateVisualAimConfig(saved)
        return function()
            for key, value in pairs(normalized) do
                widgets[key]:Set(key == "color" and Color3.fromRGB(table.unpack(value)) or (key == "part" and { value } or value))
            end
            lockedPlayer = nil
        end
    end
    return cleanup, api
end





-- Local skin presentation, adapted to the module interfaces in the supplied source.
local function installSkinChanger(window, Rayfield, player, dependencies)
    dependencies = dependencies or {}
    local RS = dependencies.replicatedStorage or game:GetService("ReplicatedStorage")
    local loadModule = dependencies.requireModule or require
    local tab = window:CreateTab("Skin Changer", 4483362458)
    local status = tab:CreateLabel("Loading skin catalog…")
    local patches, overrides = {}, {}
    local active, enabled = true, true
    local configAPI
    local constructingWeapon
    local function notify(message)
        Rayfield:Notify({ Title = "Skin Changer", Content = message, Duration = 6 })
    end
    local function cleanup()
        if not active then return end
        active = false
        table.clear(overrides)
        for index = #patches, 1, -1 do
            local patch = patches[index]
            -- Respect a later script that may have replaced this method.
            if patch.module[patch.key] == patch.wrapper then
                patch.module[patch.key] = patch.original
            end
        end
        table.clear(patches)
    end
    local function path(root, names)
        for _, name in names do
            root = root:FindFirstChild(name)
            if not root then error("Missing module path: " .. table.concat(names, ".")) end
        end
        return root
    end
    local function patch(module, key, factory)
        assert(type(module[key]) == "function", "Missing weapon method: " .. key)
        local original = module[key]
        local wrapper = factory(original)
        table.insert(patches, { module = module, key = key, original = original, wrapper = wrapper })
        module[key] = wrapper
    end
    local ok, reason = pcall(function()
        local cosmetics = loadModule(path(RS, { "Modules", "CosmeticLibrary" }))
        local enums = loadModule(path(RS, { "Modules", "EnumLibrary" }))
        local replicatedClass = loadModule(path(RS, { "Modules", "ReplicatedClass" }))
        local playerData = loadModule(path(player.PlayerScripts, { "Controllers", "PlayerDataController" }))
        local itemModule = path(player.PlayerScripts,
            { "Modules", "ClientReplicatedClasses", "ClientFighter", "ClientItem" })
        local clientItem = loadModule(itemModule)
        local viewModel = loadModule(path(itemModule, { "ClientViewModel" }))
        assert(type(cosmetics.Cosmetics) == "table", "CosmeticLibrary.Cosmetics is missing.")
        local dataKey = assert(replicatedClass:ToEnum("Data"), "Data enum is missing.")
        local skinKey = assert(replicatedClass:ToEnum("Skin"), "Skin enum is missing.")
        local nameKey = assert(replicatedClass:ToEnum("Name"), "Name enum is missing.")

        local cosmeticTypes={ "Skin", "Wrap", "Charm", "Finisher" }
        local enumKeys={ Skin=skinKey }
        for _,kind in { "Wrap", "Charm", "Finisher" } do
            local ok,key=pcall(function()return replicatedClass:ToEnum(kind)end)
            if ok then enumKeys[kind]=key end
        end
        local globalCatalog={ Wrap={}, Charm={}, Finisher={} }
        local catalog, weapons = {}, {}
        for name, info in pairs(cosmetics.Cosmetics) do
            if type(name)=="string" and type(info)=="table" and globalCatalog[info.Type] and not name:find("MISSING_",1,true) then
                table.insert(globalCatalog[info.Type],name)
            end
            if type(name) == "string" and type(info) == "table" and info.Type == "Skin"
                and type(info.ItemName) == "string" and not name:find("MISSING_", 1, true) then
                if not catalog[info.ItemName] then
                    catalog[info.ItemName] = {}
                    table.insert(weapons, info.ItemName)
                end
                table.insert(catalog[info.ItemName], name)
            end
        end
        for _,list in pairs(globalCatalog) do table.sort(list) end
        table.sort(weapons)
        assert(#weapons > 0, "No weapon skins with Type=Skin and ItemName were found.")
        for _, list in pairs(catalog) do table.sort(list) end
        local function skinData(name)
            local record = table.clone(assert(cosmetics.Cosmetics[name], "Unknown skin: " .. name))
            record.Name = name
            record.Type = record.Type or "Skin"
            record.Seed = math.random(1, 1000000)
            local enumOK, enum = pcall(function() return enums:ToEnum(name) end)
            if enumOK and enum ~= nil then record.Enum, record.ObjectID = enum, enum end
            return record
        end
        local function selection(weapon)
            if active and enabled then return overrides[weapon] end
        end
        local function localItem(item)
            return item and item.ClientFighter and item.ClientFighter.Player == player
        end
        local function rewriteReference(reference, selected, weapon, replaceName)
            assert(type(reference) == "table", "Unexpected weapon reference format.")
            -- Copy only the branches being changed, leaving replicated data untouched.
            local copy = table.clone(reference)
            local key = copy[dataKey] ~= nil and dataKey or (copy.Data ~= nil and "Data" or dataKey)
            local originalData = copy[key]
            assert(originalData == nil or type(originalData) == "table", "Unexpected weapon Data format.")
            local data = originalData and table.clone(originalData) or {}
            copy[key] = data
            if selected.skin ~= nil then
                local field=key=="Data" and "Skin" or skinKey
                data[field]=selected.skin and table.clone(selected.skin) or nil
                if replaceName then data[key=="Data" and "Name" or nameKey]=selected.skin and selected.skin.Name or weapon end
            end
            for _,kind in { "Wrap", "Charm", "Finisher" } do
                if selected[kind]~=nil then
                    local field=key=="Data" and kind or assert(enumKeys[kind],kind.." enum unavailable")
                    data[field]=selected[kind] and table.clone(selected[kind]) or nil
                end
            end
            return copy
        end
        patch(playerData, "GetWeaponData", function(original)
            return function(self, weapon, ...)
                local result = table.pack(original(self, weapon, ...))
                local selected = selection(weapon)
                if selected and type(result[1]) == "table" then
                    result[1] = table.clone(result[1])
                    if selected.skin~=nil then result[1].Skin = selected.skin and table.clone(selected.skin) or nil end
                    for _,kind in { "Wrap", "Charm", "Finisher" } do
                        if selected[kind]~=nil then result[1][kind]=selected[kind] and table.clone(selected[kind]) or nil end
                    end
                end
                return table.unpack(result, 1, result.n)
            end
        end)
        patch(clientItem, "_CreateViewModel", function(original)
            return function(self, reference, ...)
                local selected = localItem(self) and selection(self.Name)
                if not selected then return original(self, reference, ...) end
                local previous = constructingWeapon
                constructingWeapon = self.Name
                local result = table.pack(pcall(function(...)
                    return original(self, rewriteReference(reference, selected, self.Name, true), ...)
                end, ...))
                constructingWeapon = previous
                if not result[1] then error(result[2], 0) end
                return table.unpack(result, 2, result.n)
            end
        end)
        patch(viewModel, "new", function(original)
            return function(reference, item, ...)
                local weapon = constructingWeapon or (item and item.Name)
                local selected = localItem(item) and selection(weapon)
                if selected then reference = rewriteReference(reference, selected, weapon, false) end
                return original(reference, item, ...)
            end
        end)

        for _,kind in { "Wrap", "Charm" } do
            local method="Get"..kind
            if type(viewModel[method])=="function" then
                patch(viewModel,method,function(original)
                    return function(self,...)
                        local item=self.ClientItem
                        local selected=localItem(item) and selection(item.Name)
                        if selected and selected[kind]~=nil then return selected[kind] or nil end
                        return original(self,...)
                    end
                end)
            end
        end
        local selectedWeapon, selectedSkin, selectedType = weapons[1], "Use equipped skin", "Skin"
        local skinDropdown
        local function skinOptions(weapon,kind)
            kind=kind or selectedType
            local list = { "Use equipped skin", "No skin", "Random" }
            for _, name in (kind=="Skin" and catalog[weapon] or globalCatalog[kind]) or {} do table.insert(list, name) end
            return list
        end
        local function refreshNotice(message)
            status:Set(message .. " Switch to another weapon and back to rebuild its model.")
            -- The supplied source uses this local data notification to refresh inventory UI.
            local current = playerData.CurrentData
            if current and type(current.Replicate) == "function" then
                local refreshed, refreshError = pcall(function() current:Replicate("WeaponInventory") end)
                if not refreshed then warn("[Skin Changer] Inventory refresh: " .. tostring(refreshError)) end
            end
        end
        local enableWidget = tab:CreateToggle({ Name = "Enable skin overrides", CurrentValue = true, Flag = "SC_Enabled",
            Callback = function(value)
                enabled = value
                refreshNotice(value and "Overrides enabled." or "Overrides disabled.")
            end })
        local typeWidget = tab:CreateDropdown({Name="Cosmetic type",Options=cosmeticTypes,CurrentOption={"Skin"},MultipleOptions=false,Flag="SC_Type",
            Callback=function(value)
                selectedType=type(value)=="table" and value[1] or value
                selectedSkin="Use equipped skin"
                if skinDropdown then skinDropdown:Refresh(skinOptions(selectedWeapon)) skinDropdown:Set({selectedSkin}) end
            end})
        local weaponWidget = tab:CreateDropdown({ Name = "Weapon", Options = weapons, CurrentOption = { selectedWeapon },
            MultipleOptions = false, Flag = "SC_Weapon", Callback = function(value)
                local weapon = type(value) == "table" and value[1] or value
                if not catalog[weapon] then return end
                selectedWeapon, selectedSkin = weapon, "Use equipped skin"
                if skinDropdown then
                    skinDropdown:Refresh(skinOptions(weapon))
                    skinDropdown:Set({ selectedSkin })
                end
            end })
        skinDropdown = tab:CreateDropdown({ Name = "Skin / cosmetic", Options = skinOptions(selectedWeapon),
            CurrentOption = { selectedSkin }, MultipleOptions = false, Flag = "SC_Skin",
            Callback = function(value) selectedSkin = type(value) == "table" and value[1] or value end })
        local function apply()
            local name = selectedSkin
            local key=selectedType=="Skin" and "skin" or selectedType
            if not enumKeys[selectedType] then notify(selectedType.." is unavailable in this game's replicated schema.") return end
            local selected=overrides[selectedWeapon] or {}
            if name == "Use equipped skin" then
                selected[key]=nil
            elseif name == "No skin" then
                selected[key]=false
            else
                if name == "Random" then
                    local list=selectedType=="Skin" and catalog[selectedWeapon] or globalCatalog[selectedType]
                    if #list==0 then notify("No matching cosmetics found.") return end
                    name=list[math.random(1,#list)]
                end
                local info=cosmetics.Cosmetics[name]
                if not info or info.Type~=selectedType or (selectedType=="Skin" and info.ItemName~=selectedWeapon) then
                    notify("Select a compatible cosmetic.") return
                end
                selected[key]=skinData(name)
            end
            overrides[selectedWeapon]=next(selected) and selected or nil
            refreshNotice(selectedWeapon.." | "..selectedType..": "..tostring(name)..(enabled and "." or " (overrides disabled)."))
        end
        tab:CreateButton({ Name = "Apply selected cosmetic", Callback = apply })
        tab:CreateButton({ Name = "Apply a random cosmetic", Callback = function()
            selectedSkin = "Random"
            skinDropdown:Set({ "Random" })
            apply()
        end })
        tab:CreateButton({ Name = "Reset this weapon", Callback = function()
            overrides[selectedWeapon] = nil
            selectedSkin = "Use equipped skin"
            skinDropdown:Set({ selectedSkin })
            refreshNotice(selectedWeapon .. " restored to its equipped skin.")
        end })
        tab:CreateButton({ Name = "Reset all skins", Callback = function()
            table.clear(overrides)
            refreshNotice("All weapons restored to their equipped skins.")
        end })
        configAPI = {}
        function configAPI:export()
            local saved = { enabled = enabled, selectedWeapon = selectedWeapon,
                selectedSkin = selectedSkin, selectedType=selectedType, overrides = {} }
            for weapon, selected in pairs(overrides) do
                local record={cosmetics={}}
                if selected.skin~=nil then record.name=selected.skin and selected.skin.Name or "" record.seed=selected.skin and selected.skin.Seed or nil end
                for _,kind in { "Wrap", "Charm", "Finisher" } do
                    if selected[kind]~=nil then record.cosmetics[kind]={name=selected[kind] and selected[kind].Name or "",seed=selected[kind] and selected[kind].Seed or nil} end
                end
                saved.overrides[weapon]=record
            end
            return saved
        end
        function configAPI:prepare(saved)
            assert(type(saved) == "table" and type(saved.enabled) == "boolean"
                and type(saved.overrides) == "table", "Invalid skin config.")
            local importedType=saved.selectedType or "Skin"
            assert(table.find(cosmeticTypes,importedType),"Invalid saved cosmetic type.")
            assert(type(saved.selectedWeapon) == "string" and catalog[saved.selectedWeapon], "Saved weapon is unavailable.")
            assert(type(saved.selectedSkin) == "string"
                and table.find(skinOptions(saved.selectedWeapon,importedType), saved.selectedSkin), "Saved skin selection is unavailable.")
            local staged = {}
            for weapon, record in pairs(saved.overrides) do
                assert(type(weapon)=="string" and catalog[weapon] and type(record)=="table","Invalid saved weapon override.")
                local selected={}
                local function decode(kind,entry)
                    assert(type(entry)=="table" and type(entry.name)=="string","Invalid saved cosmetic.")
                    assert(enumKeys[kind],"Saved cosmetic type is unavailable.")
                    if entry.name=="" then return false end
                    local info=cosmetics.Cosmetics[entry.name]
                    assert(info and info.Type==kind and (kind~="Skin" or info.ItemName==weapon),"Saved cosmetic unavailable for "..weapon)
                    assert(type(entry.seed)=="number" and entry.seed>=1 and entry.seed<=1000000 and entry.seed%1==0,"Invalid cosmetic seed.")
                    local data=skinData(entry.name) data.Seed=entry.seed return data
                end
                if record.name~=nil then selected.skin=decode("Skin",record) end
                assert(record.cosmetics==nil or type(record.cosmetics)=="table","Invalid saved cosmetic map.")
                for kind,entry in pairs(record.cosmetics or {}) do
                    assert(kind=="Wrap" or kind=="Charm" or kind=="Finisher","Unsupported saved cosmetic type.")
                    selected[kind]=decode(kind,entry)
                end
                if next(selected) then staged[weapon]=selected end
            end
            local savedEnabled, savedWeapon, savedSkin, savedType = saved.enabled, saved.selectedWeapon, saved.selectedSkin, importedType
            -- Validate the complete config before applying any overrides or changing controls.
            return function()
                table.clear(overrides)
                for weapon, selected in pairs(staged) do overrides[weapon] = selected end
                enabled = savedEnabled
                enableWidget:Set(savedEnabled)
                typeWidget:Set({savedType})
                weaponWidget:Set({ savedWeapon })
                skinDropdown:Set({ savedSkin })
                refreshNotice("Skin config loaded.")
            end
        end
        status:Set("Ready: " .. #weapons .. " weapons. Choose a weapon and skin, apply, then switch weapons.")
    end)
    if not ok then
        cleanup()
        status:Set("Skin changer unavailable: " .. tostring(reason))
        notify(tostring(reason))
    end
    return cleanup, configAPI
end


local function installFeaturePack(window, Rayfield, player, endpoints)
    local Players = game:GetService("Players")
    local Run = game:GetService("RunService")
    local Input = game:GetService("UserInputService")
    local RS = game:GetService("ReplicatedStorage")
    local Lighting = game:GetService("Lighting")
    local Http = game:GetService("HttpService")
    local Teleport = game:GetService("TeleportService")
    local state = validateExtras({})
    local widgets, tabs, connections, patches, groups = {}, {}, {}, {}, {}
    local originalStats=setmetatable({}, {__mode="k"})
    local owned=setmetatable({}, {__mode="k"})
    local alive, aimToggle, silentToggle = true, false, true
    local binding = "SiloFeatures_" .. Http:GenerateGUID(false)
    local environment=type(getgenv)=="function" and getgenv() or _G
    local teleportScope=tostring(game.GameId).."_"..tostring(player.UserId)
    local teleportFlag="SandboxHubConfigs/"..teleportScope.."_teleport.txt"
    environment.__SiloTeleportQueues=environment.__SiloTeleportQueues or {}
    local problems, modules = {}, {}
    local api = { state = state, suspects = {} }
    local sticky, target, pathPoints, pathIndex = nil, nil, {}, 1
    local pathBusy, pathAt, automationAt, statsAt = false, 0, 0, 0
    local lastTrigger, lastMelee, lastAutomatic = 0, 0, 0
    local freePosition, freeYaw, freePitch
    local flyVelocity, flyGyro
    local speedSince, notified, friendIds = {}, {}, {}
    local lastNotice = {}
    local rootGui = Instance.new("ScreenGui")
    rootGui.Name = "SiloFeatureVisuals"
    rootGui.IgnoreGuiInset = true
    rootGui.ResetOnSpawn = false
    rootGui.Parent = player:WaitForChild("PlayerGui")
    local statusTab = window:CreateTab("Feature Status", 4483362458)
    local statusLabel = statusTab:CreateLabel("Loading additional features…")
    local function notify(text)
        if not alive then return end
        Rayfield:Notify({ Title = "SILO", Content = text, Duration = 6 })
    end
    local function problem(key, text)
        if not alive then return end
        problems[key] = tostring(text)
        local time = os.clock()
        if time - (lastNotice[key] or -math.huge) >= 10 then
            lastNotice[key] = time
            statusLabel:Set(key .. ": " .. tostring(text))
            warn("[SILO] " .. key .. ": " .. tostring(text))
        end
    end
    local function safe(key, callback, ...)
        local result = table.pack(pcall(callback, ...))
        if not result[1] then problem(key, result[2]) return end
        return table.unpack(result, 2, result.n)
    end
    local function path(root, names)
        for _, name in names do root = root and root:FindFirstChild(name) end
        return root
    end
    local function load(key, root, names)
        local node = path(root, names)
        if not node then return end
        local ok, module = pcall(require, node)
        if ok and type(module) == "table" then modules[key] = module return module end
        problem(key, ok and "Module did not return a table" or module)
    end
    local fighter = load("Fighter", player.PlayerScripts, {"Controllers","FighterController"})
    local mechanics = load("Mechanics", player.PlayerScripts, {"Controllers","MechanicsController"})
    local itemLibrary = load("Items", RS, {"Modules","ItemLibrary"})
    local gun = load("Gun", player.PlayerScripts, {"Modules","ItemTypes","Gun"})
    local clientItem = load("ClientItem", player.PlayerScripts, {"Modules","ClientReplicatedClasses","ClientFighter","ClientItem"})
    local viewModel = load("Viewmodel", player.PlayerScripts, {"Modules","ClientReplicatedClasses","ClientFighter","ClientItem","ClientViewModel"})
    local cosmetics = load("Cosmetics", RS, {"Modules","CosmeticLibrary"})
    local playerData = load("PlayerData", player.PlayerScripts, {"Controllers","PlayerDataController"})
    local function override(group, object, key, value)
        local byObject = groups[group]
        if not byObject then byObject = setmetatable({}, {__mode="k"}) groups[group] = byObject end
        local record = byObject[object]
        if not record then record = {} byObject[object] = record end
        if not record[key] then record[key] = { original = object[key] } end
        object[key] = value
        record[key].last = value
    end
    local function restore(group)
        for object, properties in pairs(groups[group] or {}) do
            for key, record in pairs(properties) do
                pcall(function() if object[key] == record.last then object[key] = record.original end end)
            end
        end
        groups[group] = nil
    end
    local function patch(module, key, factory)
        if not module or type(module[key]) ~= "function" then return false end
        local original = module[key]
        local wrapper = factory(original)
        table.insert(patches, { module=module, key=key, original=original, wrapper=wrapper })
        module[key] = wrapper
        return true
    end
    local function localFighter()
        return fighter and ((fighter.GetFighter and fighter:GetFighter(player)) or fighter.LocalFighter)
    end
    local function getRoot(character) return character and character:FindFirstChild("HumanoidRootPart") end
    local function team(other)
        if other == player then return true end
        local character=other.Character
        if character and (character:GetAttribute("IsAlly")==true or character:FindFirstChild("TeammateLabel",true) or character:FindFirstChild("AllyLabel",true)) then return true end
        local a, b = player:GetAttribute("TeamID"), other:GetAttribute("TeamID")
        if a ~= nil and b ~= nil then return a == b end
        return not player.Neutral and not other.Neutral and player.Team ~= nil and other.Team == player.Team
    end
    function api:qualifies(other, part)
        local character = other and other.Character
        if not character or not part then return false end
        if state.vulnerable and (character:FindFirstChildOfClass("ForceField") or character:GetAttribute("SpawnImmunity")) then return false end
        if state.ignoreShield and (character:GetAttribute("Shielded") or character:FindFirstChild("Shield") or character:FindFirstChild("EnergyShield")) then return false end
        if state.ignoreDeflect then
            if character:GetAttribute("Deflecting") or character:FindFirstChild("Deflect") or character:FindFirstChild("KatanaDeflect") then return false end
            local fo = fighter and fighter.GetFighter and fighter:GetFighter(other)
            local item = fo and fo.EquippedItem
            if item and item.ViewModel and item.ViewModel.Name == "Katana" and type(item._attack_cooldown)=="number"
                and item._attack_cooldown > tick() then return false end
        end
        local root, mine = getRoot(character), getRoot(player.Character)
        return root ~= nil and mine ~= nil and (root.Position - mine.Position).Magnitude <= state.maxDistance
    end
    local function visible(part)
        local camera = workspace.CurrentCamera
        if not camera then return false end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = player.Character and {player.Character,camera} or {camera}
        local hit = workspace:Raycast(camera.CFrame.Position, part.Position-camera.CFrame.Position, params)
        return not hit or hit.Instance:IsDescendantOf(part:FindFirstAncestorOfClass("Model"))
    end
    local function partFor(character, mode, camera)
        local head = character:FindFirstChild("PhysicalHitboxHead",true) or character:FindFirstChild("HitboxHead",true)
            or character:FindFirstChild("Head",true)
        local body = character:FindFirstChild("UpperTorso",true) or character:FindFirstChild("Torso",true) or getRoot(character)
        if mode == "Body" then return body or head end
        if mode == "Closest" and head and body then
            local h,hOn = camera:WorldToViewportPoint(head.Position)
            local b,bOn = camera:WorldToViewportPoint(body.Position)
            if bOn and (not hOn or (Vector2.new(b.X,b.Y)-camera.ViewportSize/2).Magnitude < (Vector2.new(h.X,h.Y)-camera.ViewportSize/2).Magnitude) then return body end
        end
        return head or body
    end
    function api:selectSilent(config)
        local camera = workspace.CurrentCamera
        if not camera then return end
        local function evaluate(other)
            if other == player or (config.teamCheck and team(other)) then return end
            local character = other.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if not humanoid or humanoid.Health <= 0 then return end
            local part = partFor(character, config.hitPart, camera)
            if not self:qualifies(other, part) then return end
            local point,onScreen = camera:WorldToViewportPoint(part.Position)
            local cross = (Vector2.new(point.X,point.Y)-camera.ViewportSize/2).Magnitude
            if not onScreen or point.Z <= 0 or cross > config.radius or (config.wallCheck and not visible(part)) then return end
            local mine = getRoot(player.Character)
            local score = state.silentPriority=="Health" and humanoid.Health
                or (state.silentPriority=="Distance" and (part.Position-mine.Position).Magnitude or cross)
            if state.healthLead then score += humanoid.Health*0.15 end
            if state.ragePriority then score -= (humanoid.MaxHealth-humanoid.Health)*0.5 end
            return part,score
        end
        if state.silentSticky and sticky then
            local part=evaluate(sticky)
            if part then return part end
        end
        local best,bestScore,bestPlayer=nil,math.huge,nil
        for _,other in Players:GetPlayers() do
            local part,score=evaluate(other)
            if part and score<bestScore then best,bestScore,bestPlayer=part,score,other end
        end
        sticky=bestPlayer
        return best
    end
    function api:prediction(part, seconds)
        return part.Position + part.AssemblyLinearVelocity * seconds
    end
    function api:allowsAim()
        if state.freecam then return false end
        if state.aimMode=="Hold" and not Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) and not Input:IsKeyDown(Enum.KeyCode.E) then return false end
        if state.aimMode=="Toggle" and not aimToggle then return false end
        local camera=workspace.CurrentCamera
        if state.aimScope and not Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) and (not camera or camera.FieldOfView>=70) then return false end
        if state.aimReload then
            local lf=localFighter()
            local item=lf and lf.EquippedItem
            if (player.Character and player.Character:GetAttribute("Reloading")) or (item and item.Get and item:Get("IsReloading")) then return false end
        end
        return true
    end
    function api:allowsSilent()
        if state.silentMode=="Hold" then return Input:IsKeyDown(Enum.KeyCode.C) end
        return state.silentMode~="Toggle" or silentToggle
    end
    function api:getTarget()
        local part
        if endpoints.rage then local _,found=endpoints.rage:getTarget() part=found end
        if part then return part end
        part=endpoints.visual and endpoints.visual:getLockTarget()
        if part then return part end
        return target
    end
    local function inputAction(action)
        if not mechanics or type(mechanics.EquippedItemInput)~="function" then
            problem("Weapon input","MechanicsController.EquippedItemInput is unavailable") return
        end
        mechanics:EquippedItemInput(action)
    end
    local function cooldown()
        local lf=localFighter()
        local item=lf and lf.EquippedItem
        local info=item and item.Info
        local original=info and originalStats[info]
        local base=original and original.ShootCooldown or (info and tonumber(info.ShootCooldown)) or 0.12
        return math.max(0.001,base/(state.rapidFire and state.rapidMultiplier or 1))
    end
    local function restoreMovement()
        for _,name in {"speed","jump","noclip","fly","freecam","thirdPerson"} do restore(name) end
        if flyVelocity then flyVelocity:Destroy() flyVelocity=nil end
        if flyGyro then flyGyro:Destroy() flyGyro=nil end
    end
    local function directional(camera, flat)
        local cf=camera.CFrame
        local direction=Vector3.zero
        if Input:IsKeyDown(Enum.KeyCode.W) then direction+=cf.LookVector end
        if Input:IsKeyDown(Enum.KeyCode.S) then direction-=cf.LookVector end
        if Input:IsKeyDown(Enum.KeyCode.D) then direction+=cf.RightVector end
        if Input:IsKeyDown(Enum.KeyCode.A) then direction-=cf.RightVector end
        if flat then direction=Vector3.new(direction.X,0,direction.Z) end
        if Input:IsKeyDown(Enum.KeyCode.Space) then direction+=Vector3.yAxis end
        if Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.LeftShift) then direction-=Vector3.yAxis end
        return direction.Magnitude>0 and direction.Unit or direction
    end
    local function movement(dt, root, humanoid, camera)
        if state.speed then override("speed",humanoid,"WalkSpeed",state.walkSpeed) else restore("speed") end
        if state.jump then
            override("jump",humanoid,"UseJumpPower",true)
            override("jump",humanoid,"JumpPower",state.jumpPower)
        else restore("jump") end
        if state.noclip then
            for _,part in player.Character:GetDescendants() do if part:IsA("BasePart") then override("noclip",part,"CanCollide",false) end end
        else restore("noclip") end
        if state.bhop and Input:IsKeyDown(Enum.KeyCode.Space) and humanoid.FloorMaterial~=Enum.Material.Air then humanoid.Jump=true end
        if state.fly then
            if flyVelocity and flyVelocity.Parent~=root then flyVelocity:Destroy() flyVelocity=nil end
            if flyGyro and flyGyro.Parent~=root then flyGyro:Destroy() flyGyro=nil end
            if not flyVelocity then
                flyVelocity=Instance.new("BodyVelocity") flyVelocity.MaxForce=Vector3.new(1e8,1e8,1e8) flyVelocity.Parent=root
                flyGyro=Instance.new("BodyGyro") flyGyro.MaxTorque=Vector3.new(1e8,1e8,1e8) flyGyro.P=90000 flyGyro.Parent=root
            end
            override("fly",humanoid,"PlatformStand",true)
            flyVelocity.Velocity=Input:GetFocusedTextBox() and Vector3.zero or directional(camera)*state.flySpeed
            flyGyro.CFrame=camera.CFrame
        else
            if flyVelocity then flyVelocity:Destroy() flyVelocity=nil end
            if flyGyro then flyGyro:Destroy() flyGyro=nil end
            restore("fly")
        end
        if state.antiAim and not state.freecam and not (endpoints.rage and endpoints.rage:isActive()) then
            local angle=state.antiAimMode=="Jitter" and math.rad(math.random(-45,45)) or math.rad(state.spinSpeed*6*dt)
            if state.antiAimMode=="Backwards" then
                local flat=Vector3.new(camera.CFrame.LookVector.X,0,camera.CFrame.LookVector.Z)
                if flat.Magnitude>0.001 then root.CFrame=CFrame.lookAt(root.Position,root.Position-flat) end
            else root.CFrame*=CFrame.Angles(0,angle,0) end
        end
    end
    local function cameraStep(dt, root, camera)
        if state.cameraFOV then override("cameraFOV",camera,"FieldOfView",state.fov) else restore("cameraFOV") end
        if state.freecam then
            if not freePosition then
                freePosition=camera.CFrame.Position
                freePitch,freeYaw=camera.CFrame:ToOrientation()
            end
            override("freecam",camera,"CameraType",Enum.CameraType.Scriptable)
            if root then override("freecam",root,"Anchored",true) end
            local menuOpen=Rayfield:IsVisible()
            override("freecam",Input,"MouseBehavior",menuOpen and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCurrentPosition)
            if not Input:GetFocusedTextBox() and not menuOpen then
                local delta=Input:GetMouseDelta()
                freeYaw-=math.rad(delta.X*0.25)
                freePitch=math.clamp(freePitch-math.rad(delta.Y*0.25),math.rad(-89),math.rad(89))
                freePosition+=directional(camera)*state.freeSpeed*dt
            end
            camera.CFrame=CFrame.new(freePosition)*CFrame.Angles(0,freeYaw,0)*CFrame.Angles(freePitch,0,0)
        else freePosition=nil restore("freecam") end
        if state.thirdPerson and root and not state.freecam then
            local head=player.Character:FindFirstChild("Head") or root
            local origin=head.Position+Vector3.new(0,0.5,0)
            local direction=-camera.CFrame.LookVector*state.thirdDistance
            local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances={player.Character,camera}
            local hit=workspace:Raycast(origin,direction,params)
            local position=hit and hit.Position+hit.Normal*0.4 or origin+direction
            camera.CFrame=CFrame.lookAt(position,origin+camera.CFrame.LookVector*100)
        end
        if (state.thirdPerson or state.freecam) and player.Character then
            for _,part in player.Character:GetDescendants() do if part:IsA("BasePart") then override("thirdPerson",part,"LocalTransparencyModifier",0) end end
        else restore("thirdPerson") end
    end
    local function lightingStep()
        if state.fullbright then
            override("lighting",Lighting,"Brightness",2)
            override("lighting",Lighting,"ClockTime",14)
            override("lighting",Lighting,"GlobalShadows",false)
            override("lighting",Lighting,"OutdoorAmbient",Color3.fromRGB(150,150,150))
        else restore("lighting") end
        if state.noFog then
            override("fog",Lighting,"FogEnd",1000000)
            for _,child in Lighting:GetChildren() do if child:IsA("Atmosphere") then override("fog",child,"Density",0) end end
        else restore("fog") end
    end
    local function weaponStats()
        if not itemLibrary or type(itemLibrary.Items)~="table" then
            if state.noRecoil or state.noSpread or state.fastReload or state.rapidFire or state.instantEquip or state.infiniteAmmo then
                problem("Gun mods","ReplicatedStorage.Modules.ItemLibrary.Items is unavailable")
            end
            return
        end
        local flags={ShootRecoil="noRecoil",ShootSpread="noSpread",AimSpreadMultiplier="noSpread",
            ShootSpreadPerVelocityUnit="noSpread",ShootSpreadPerVelocityLimit="noSpread",
            EquipCooldown="instantEquip",ReloadLength="fastReload",EmptyReloadLength="fastReload",
            ReloadActionTimestamp="fastReload",EmptyReloadActionTimestamp="fastReload",ShootCooldown="rapidFire",
            QuickShotCooldown="rapidFire",BurstCooldown="rapidFire",ShootBurstCooldown="rapidFire",
            MaxAmmo="infiniteAmmo",MaxAmmoReserve="infiniteAmmo"}
        for _,item in pairs(itemLibrary.Items) do
            if type(item)=="table" then
                for key,flag in pairs(flags) do
                    if type(item[key])=="number" then
                        local original=originalStats[item]
                        if not original then original={} originalStats[item]=original end
                        if original[key]==nil then original[key]=item[key] end
                        local value=original[key]
                        if state[flag] then
                            if flag=="rapidFire" then value=math.max(0.001,value/state.rapidMultiplier)
                            elseif flag=="infiniteAmmo" then value=9999
                            elseif flag=="fastReload" or flag=="instantEquip" then value=0.05
                            else value=0 end
                            override("weaponStats_"..key,item,key,value)
                        else restore("weaponStats_"..key) end
                    end
                end
            end
        end
    end
    patch(gun,"StartShooting",function(original)
        return function(self,...)
            local lf=localFighter()
            local owner=self.ClientFighter
            local isLocal=(lf and lf.EquippedItem==self) or (owner and (owner.Player==player or owner.IsLocalPlayer==true))
            if not alive or not state.rapidFire or not isLocal or type(self.Info)~="table" then
                return original(self,...)
            end
            local info=self.Info
            local before=info.ShootCooldown
            if type(before)~="number" then return original(self,...) end
            local cached=originalStats[info]
            local base=cached and cached.ShootCooldown or before
            local adjusted=math.max(0.001,base/state.rapidMultiplier)
            info.ShootCooldown=adjusted
            local result=table.pack(pcall(original,self,...))
            if info.ShootCooldown==adjusted then info.ShootCooldown=before end
            if not result[1] then error(result[2],0) end
            return table.unpack(result,2,result.n)
        end
    end)
    local function inputFeatures(time, root, camera)
        if Input:GetFocusedTextBox() or state.freecam or (endpoints.rage and endpoints.rage:isActive()) then return end
        if state.flick and (Input.TouchEnabled or Input:IsKeyDown(Enum.KeyCode.F)) then
            local config=endpoints.getAimConfig()
            local part=api:selectSilent(config)
            if part then camera.CFrame=CFrame.lookAt(camera.CFrame.Position,api:prediction(part,state.silentPrediction)) end
        end
        if state.trigger and time-lastTrigger>=math.max(state.triggerDelay/1000,cooldown()) then
            local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances={player.Character,camera}
            local hit=workspace:Raycast(camera.CFrame.Position,camera.CFrame.LookVector*state.maxDistance,params)
            if hit then
                local character=hit.Instance:FindFirstAncestorOfClass("Model")
                local other=character and Players:GetPlayerFromCharacter(character)
                local humanoid=character and character:FindFirstChildOfClass("Humanoid")
                if other and not team(other) and humanoid and humanoid.Health>0 and api:qualifies(other,hit.Instance) then
                    inputAction("FinishShooting") inputAction("StartShooting") lastTrigger=time
                end
            end
        end
        if state.automatic and Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and time-lastAutomatic>=cooldown() then
            inputAction("FinishShooting") inputAction("StartShooting") lastAutomatic=time
        end
        if (state.meleeAura or state.knifeRage) and time-lastMelee>=0.2 then
            local best,distance=nil,state.meleeRange+(state.extendMelee and 6 or 0)
            for _,other in Players:GetPlayers() do
                local r=getRoot(other.Character)
                local h=other.Character and other.Character:FindFirstChildOfClass("Humanoid")
                if r and h and h.Health>0 and not team(other) and (r.Position-root.Position).Magnitude<distance then best,distance=r,(r.Position-root.Position).Magnitude end
            end
            if best then
                local lf=localFighter()
                local melee=lf and lf.Items and lf.Items[3]
                if not melee then problem("Melee","No melee item is available in slot 3") return end
                if lf.EquippedItem~=melee then lf:EquipItem(3) lastMelee=time return end
                camera.CFrame=CFrame.lookAt(camera.CFrame.Position,best.Position)
                inputAction(state.backstab and "StartAiming" or "StartShooting")
                lastMelee=time
            end
        end
    end
    local viewPivots=setmetatable({}, {__mode="k"})
    local function viewmodelStep(camera)
        local folder=workspace:FindFirstChild("ViewModels")
        local first=folder and folder:FindFirstChild("FirstPerson")
        if not first then
            for _,child in camera:GetChildren() do if child:IsA("Model") then first=child break end end
        end
        local appearance=state.rainbow or state.weaponChams or state.hideWeapon
        if first and appearance then
            for _,part in first:GetDescendants() do
                if part:IsA("BasePart") then
                    if state.hideWeapon then override("viewHide",part,"LocalTransparencyModifier",1) end
                    if state.rainbow or state.weaponChams then
                        override("viewColor",part,"Color",state.weaponChams and Color3.fromRGB(226,120,152) or Color3.fromHSV(os.clock()*0.4%1,0.8,1))
                    end
                    if state.weaponChams then override("viewMaterial",part,"Material",Enum.Material.Neon) end
                end
            end
        end
        if not state.hideWeapon then restore("viewHide") end
        if not state.rainbow and not state.weaponChams then restore("viewColor") end
        if not state.weaponChams then restore("viewMaterial") end
        local offsetActive=state.viewX~=0 or state.viewY~=0 or state.viewZ~=0 or state.viewZoom
        local models={}
        if first then
            if first:IsA("Model") then table.insert(models,first)
            else for _,child in first:GetChildren() do if child:IsA("Model") then table.insert(models,child) end end end
        end
        for _,model in models do
            local current=model:GetPivot()
            local previous=viewPivots[model]
            local base=previous and current==previous.applied and previous.base or current
            if offsetActive then
                -- Models share the world camera: use local Z offset as a zoom approximation.
                local zoom=state.viewZoom and (70-state.viewFOV)/30 or 0
                local applied=camera.CFrame*CFrame.new(state.viewX,state.viewY,state.viewZ+zoom)*camera.CFrame:ToObjectSpace(base)
                model:PivotTo(applied) viewPivots[model]={base=base,applied=applied}
            elseif previous then
                if current==previous.applied then model:PivotTo(previous.base) end
                viewPivots[model]=nil
            end
        end
    end
    local soundIds={Skeet="rbxassetid://4817809188",Rust="rbxassetid://1255040462",Ding="rbxassetid://9114223175"}
    local lastSound=0
    local function hitSound()
        if not alive or state.hitSound=="Off" or os.clock()-lastSound<0.04 then return end
        lastSound=os.clock()
        local sound=Instance.new("Sound") sound.SoundId=soundIds[state.hitSound] sound.Volume=0.7
        sound.Parent=game:GetService("SoundService") sound:Play()
        owned[sound]=true
        game:GetService("Debris"):AddItem(sound,2)
    end
    local feedback=patch(clientItem,"_PlayHitmarkerQueue",function(original)
        return function(self,...)
            local owner=self.ClientFighter or self.Fighter or self._fighter
            if owner and owner.Player==player then safe("Hit sound",hitSound) end
            return original(self,...)
        end
    end)
    local crosshair=load("Hit feedback",player.PlayerScripts,{"Modules","ClientReplicatedClasses","ClientFighter","ClientItem","ItemInterface","Mouse","MouseCrosshair"})
    local markerReady=patch(crosshair,"DamageEffect",function(original)
        return function(self,...)
            local result=table.pack(original(self,...))
            safe("Hit sound",hitSound)
            if endpoints.overlays then endpoints.overlays:pulse()end
            return table.unpack(result,1,result.n)
        end
    end)
    feedback=markerReady or feedback
    local markerMissingReported=false
    patch(viewModel,"ApplyRecoil",function(original)
        return function(self,...) if alive and (state.noRecoil or state.antiShake) then return end return original(self,...) end
    end)
    function api:onShot(origin,destination)
        if not alive or not state.bulletTracers or (destination-origin).Magnitude<0.01 then return end
        local p=Instance.new("Part") p.Name="SiloShotTracer" p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
        p.Material=Enum.Material.Neon p.Color=Color3.fromRGB(226,120,152)
        p.Size=Vector3.new(state.tracerWidth,state.tracerWidth,(destination-origin).Magnitude)
        p.CFrame=CFrame.lookAt((origin+destination)/2,destination) p.Parent=workspace
        owned[p]=true game:GetService("Debris"):AddItem(p,state.tracerLifetime)
    end
    patch(gun,"_LocalTracers",function(original)
        return function(self,...)
            if state.bulletTracers then safe("Shot tracers",function()
                local camera=workspace.CurrentCamera
                local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances={player.Character,camera}
                local hit=workspace:Raycast(camera.CFrame.Position,camera.CFrame.LookVector*1000,params)
                api:onShot(camera.CFrame.Position,hit and hit.Position or camera.CFrame.Position+camera.CFrame.LookVector*1000)
            end) end
            return original(self,...)
        end
    end)
    local hud=Instance.new("TextLabel") hud.Size=UDim2.fromOffset(350,50) hud.Position=UDim2.new(0.5,-175,1,-100)
    hud.BackgroundColor3=Color3.fromRGB(20,20,28) hud.TextColor3=Color3.new(1,1,1) hud.TextSize=15 hud.TextWrapped=true hud.Visible=false hud.Parent=rootGui
    local watermark=Instance.new("TextLabel") watermark.Size=UDim2.fromOffset(340,24) watermark.Position=UDim2.new(1,-350,0,8)
    watermark.BackgroundColor3=Color3.fromRGB(20,20,28) watermark.TextColor3=Color3.fromRGB(226,120,152) watermark.TextSize=13 watermark.Parent=rootGui
    local fpsFrames,fpsAt=0,os.clock()
    local pathFolder=Instance.new("Folder") pathFolder.Name="SiloTargetPath" pathFolder.Parent=workspace owned[pathFolder]=true
    local lines,arrows={},{}
    local function pathPart(list,index)
        if list[index] then return list[index] end
        local part=Instance.new("Part") part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false
        part.Material=Enum.Material.Neon part.Color=Color3.fromRGB(226,120,152) part.Transparency=1 part.Parent=pathFolder
        list[index]=part return part
    end
    local function closestWorld(root)
        local best,distance=nil,state.maxDistance
        for _,other in Players:GetPlayers() do
            local character=other.Character
            local r=getRoot(character)
            local h=character and character:FindFirstChildOfClass("Humanoid")
            if r and h and h.Health>0 and not team(other) and api:qualifies(other,r) and (r.Position-root.Position).Magnitude<distance then
                best=character:FindFirstChild("Head") or r distance=(r.Position-root.Position).Magnitude
            end
        end
        return best
    end
    local lastMovePosition,stuckTime=nil,0
    local lastAutoplayShot=0
    local moved=false
    local function targetMovement(dt,root,humanoid)
        local part=api:getTarget()
        local rageActive=endpoints.rage and endpoints.rage:isActive()
        local pointBlank=rageActive and endpoints.rage:export().pointBlank
        if state.freecam or Input:GetFocusedTextBox() or pointBlank then
            if moved then humanoid:Move(Vector3.zero,false) moved=false end
            return
        end
        if state.strafe and rageActive and part then
            local angle=os.clock()*state.strafeSpeed
            local goal=part.Position+Vector3.new(math.cos(angle)*state.strafeRadius,0,math.sin(angle)*state.strafeRadius)
            local delta=Vector3.new(goal.X-root.Position.X,0,goal.Z-root.Position.Z)
            humanoid:Move(delta.Magnitude>0.5 and delta.Unit or Vector3.zero,false) moved=true
        elseif state.autoplay and part then
            local camera=workspace.CurrentCamera
            if camera then
                camera.CFrame=CFrame.lookAt(camera.CFrame.Position,part.Position)
                local time=os.clock()
                if state.autoShoot and visible(part) and time-lastAutoplayShot>=cooldown() then
                    inputAction("FinishShooting") inputAction("StartShooting") lastAutoplayShot=time
                end
            end
            if (part.Position-root.Position).Magnitude>state.stopDistance then
                local waypoint=pathPoints[pathIndex]
                if waypoint and (Vector3.new(waypoint.Position.X,root.Position.Y,waypoint.Position.Z)-root.Position).Magnitude<4 then
                    pathIndex=math.min(pathIndex+1,#pathPoints) waypoint=pathPoints[pathIndex]
                end
                local position=waypoint and waypoint.Position or part.Position
                local delta=Vector3.new(position.X-root.Position.X,0,position.Z-root.Position.Z)
                humanoid:Move(delta.Magnitude>0.5 and delta.Unit or Vector3.zero,false) moved=true
                if waypoint and waypoint.Action==Enum.PathWaypointAction.Jump then humanoid.Jump=true end
                if lastMovePosition and (root.Position-lastMovePosition).Magnitude<0.02 then stuckTime+=dt else stuckTime=0 end
                lastMovePosition=root.Position
                if stuckTime>0.35 then humanoid.Jump=true stuckTime=0 end
            elseif moved then humanoid:Move(Vector3.zero,false) moved=false end
        elseif moved then humanoid:Move(Vector3.zero,false) moved=false end
    end
    local function updatePath(root,part,time)
        if pathBusy or time-pathAt<0.5 then return end
        pathAt=time
        if not part or not (state.autoplay or (state.targetVisuals and state.targetPath)) then pathPoints={} return end
        pathBusy=true
        local from,to=root.Position,part.Position
        task.spawn(function()
            local ok,points=pcall(function()
                local path=game:GetService("PathfindingService"):CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=4})
                path:ComputeAsync(from,to)
                if path.Status==Enum.PathStatus.Success then return path:GetWaypoints() end
                return {{Position=from},{Position=to}}
            end)
            if alive and ok then pathPoints=points pathIndex=math.min(2,#points) end
            pathBusy=false
        end)
    end
    local function targetDisplay(root,time)
        local part=api:getTarget()
        local character=part and part:FindFirstAncestorOfClass("Model")
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        hud.Visible=not not (state.targetVisuals and state.targetHUD and humanoid and humanoid.Health>0)
        if hud.Visible then
            local other=Players:GetPlayerFromCharacter(character)
            hud.Text=string.format("%s  |  %d/%d HP  |  %.0f studs",other and other.DisplayName or character.Name,humanoid.Health,humanoid.MaxHealth,(part.Position-root.Position).Magnitude)
        end
        local show=state.targetVisuals and state.targetPath and part and #pathPoints>=2
        for _,line in lines do line.Transparency=1 end
        for _,arrow in arrows do arrow.Transparency=1 end
        if not show then return end
        local segments,total={},0
        local rayParams=RaycastParams.new() rayParams.FilterType=Enum.RaycastFilterType.Exclude rayParams.FilterDescendantsInstances={player.Character,pathFolder}
        for index=1,math.min(#pathPoints-1,24) do
            local a,b=pathPoints[index].Position,pathPoints[index+1].Position
            local hA=workspace:Raycast(a+Vector3.new(0,3,0),Vector3.new(0,-10,0),rayParams)
            local hB=workspace:Raycast(b+Vector3.new(0,3,0),Vector3.new(0,-10,0),rayParams)
            a=hA and hA.Position+Vector3.new(0,0.1,0) or a
            b=hB and hB.Position+Vector3.new(0,0.1,0) or b
            local distance=(b-a).Magnitude
            if distance>0.01 then
                local line=pathPart(lines,index) line.Size=Vector3.new(0.12,0.06,distance) line.CFrame=CFrame.lookAt((a+b)/2,b) line.Transparency=0
                table.insert(segments,{a=a,b=b,length=distance,start=total}) total+=distance
            end
        end
        local offset=time*state.arrowSpeed%state.arrowSpacing
        for index=1,math.min(16,math.floor(total/state.arrowSpacing)) do
            local travel=(index-1)*state.arrowSpacing+offset
            for _,segment in segments do
                if travel>=segment.start and travel<=segment.start+segment.length then
                    local position=segment.a:Lerp(segment.b,(travel-segment.start)/segment.length)
                    local base=CFrame.lookAt(position,position+segment.b-segment.a)
                    for side=1,2 do
                        local arrow=pathPart(arrows,index*2-2+side)
                        arrow.Size=Vector3.new(0.12,0.06,1)
                        arrow.CFrame=base*CFrame.Angles(0,math.rad(side==1 and -140 or 140),0)*CFrame.new(0,0,0.5)
                        arrow.Transparency=0
                    end
                    break
                end
            end
        end
    end
    local tripHighlights=setmetatable({}, {__mode="k"})
    local function tripmines()
        if state.espTripmines then
            for _,object in workspace:GetDescendants() do
                if object.Name:lower():find("tripmine",1,true) and (object:IsA("Model") or object:IsA("BasePart"))
                    and not (object.Parent and object.Parent.Name:lower():find("tripmine",1,true)) then
                    if not tripHighlights[object] then
                        local highlight=Instance.new("Highlight") highlight.Name="SiloTripmine" highlight.Adornee=object
                        highlight.FillColor=Color3.fromRGB(255,80,80) highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop highlight.Parent=rootGui
                        tripHighlights[object]=highlight
                    end
                end
            end
        end
        for object,highlight in pairs(tripHighlights) do
            if not state.espTripmines or not object.Parent then highlight:Destroy() tripHighlights[object]=nil end
        end
    end
    local pendingCalls={}
    local function remoteCall(key,remote,...)
        if not remote then problem(key,"Expected game remote is unavailable") return end
        if remote:IsA("RemoteEvent") then remote:FireServer(...)
        elseif remote:IsA("RemoteFunction") and not pendingCalls[key] then
            pendingCalls[key]=true local args=table.pack(...)
            task.spawn(function() safe(key,function() remote:InvokeServer(table.unpack(args,1,args.n)) end) pendingCalls[key]=nil end)
        end
    end
    local function split(text)
        local result={}
        for value in text:gmatch("[^,]+") do table.insert(result,value:match("^%s*(.-)%s*$")) end
        return result
    end
    local function inventoryPreview()
        if not state.unlockInventory then restore("inventory") return end
        local data=playerData and playerData.CurrentData and playerData.CurrentData.Data
        if not data or not cosmetics or not cosmetics.Cosmetics then problem("Inventory preview","PlayerDataController/skin catalog is unavailable") return end
        local inventory=table.clone(data.CosmeticInventory or {})
        for name in pairs(cosmetics.Cosmetics) do inventory[name]=true end
        override("inventory",data,"CosmeticInventory",inventory)
        if itemLibrary and itemLibrary.Items then
            local weapons,seen={},{}
            for _,record in pairs(data.WeaponInventory or {}) do
                if type(record)=="table" and record.Name then table.insert(weapons,table.clone(record)) seen[record.Name]=true end
            end
            for name in pairs(itemLibrary.Items) do if not seen[name] then table.insert(weapons,{Name=name,Level=1,XP=0,IsFavorited=false}) end end
            override("inventory",data,"WeaponInventory",weapons)
        end
    end
    local matchWatchAt=0
    local matchWatch={}
    local autoStatus
    local function matchIdentity()
        local active=api:isInDuel()
        if active==false then return end
        local character=player.Character
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health<=0 then return end
        local function attribute(name)
            local value=player:GetAttribute(name)
            if value==nil and character then value=character:GetAttribute(name) end
            if value==nil or value==false or value==0 or value=="" then return nil end
            return tostring(value)
        end
        local match=attribute("MatchId") or attribute("DuelId") or attribute("MatchUUID")
        local round=attribute("RoundId") or attribute("RoundNumber")
        if active~=true and not match and not round then return end
        return (match or "active").."/"..(round or "round"),character
    end
    local function matchAutoExecute(time)
        if not state.autoEachMatch then
            matchWatch={}
            return
        end
        local token,character=matchIdentity()
        if not token then matchWatch={} return end
        if matchWatch.token==token and matchWatch.character==character then return end
        if matchWatch.pending~=token or matchWatch.pendingCharacter~=character then
            matchWatch.pending,matchWatch.pendingCharacter,matchWatch.since=token,character,time
            return
        end
        if time-matchWatch.since<0.25 or not endpoints.loadConfig then return end
        matchWatch.token,matchWatch.character=token,character
        local profile=state.matchProfile
        task.spawn(function()
            if not alive or not state.autoEachMatch then return end
            local ok,reason=pcall(endpoints.loadConfig,profile)
            if not alive then return end
            if ok then autoStatus:Set("Applied "..profile.." for this match.")
            else
                autoStatus:Set("Auto execute could not load "..profile..": "..tostring(reason))
                problem("Auto execute",reason)
            end
        end)
    end
    local function automation()
        local remotes=RS:FindFirstChild("Remotes")
        local duels=remotes and remotes:FindFirstChild("Duels")
        local matchmaking=remotes and remotes:FindFirstChild("Matchmaking")
        local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if state.autoRespawn and (not h or h.Health<=0) then remoteCall("Respawn",duels and duels:FindFirstChild("RespawnNow")) end
        if state.autoQueue then remoteCall("Queue",matchmaking and matchmaking:FindFirstChild("JoinQueue"),state.queueMode) end
        if state.autoVote then remoteCall("Map voting",duels and duels:FindFirstChild("Vote"),"Map",split(state.maps)[1]) end
        if state.autoBan then
            local second=player:GetAttribute("BanRound")==2
            remoteCall("Weapon voting",duels and duels:FindFirstChild("Vote"),"Weapon",split(second and state.secondBans or state.bans)[1])
        end
        if state.autoLoadout then
            local map=workspace:GetAttribute("Map") or player:GetAttribute("Map")
            if not state.mapsOnly or state.enabledMaps=="All Maps" or (map and table.find(split(state.enabledMaps),tostring(map))) then
                remoteCall("Loadout",duels and duels:FindFirstChild("PickWeaponsAheadOfTime"))
            end
        end
        if state.autoPickup then
            local root=getRoot(player.Character)
            if type(firetouchinterest)~="function" then problem("Pickup","This executor does not support firetouchinterest")
            elseif root then
                for _,object in workspace:GetChildren() do
                    local name=object.Name:lower()
                    if name:find("drop") or name:find("ammo") or name:find("tripmine") then
                        local part=object:IsA("BasePart") and object or object:FindFirstChildWhichIsA("BasePart")
                        if part and (part.Position-root.Position).Magnitude<=state.pickupRange then firetouchinterest(root,part,0) firetouchinterest(root,part,1) end
                    end
                end
            end
        end
    end
    local detectorBusy=false
    local function detectors(time)
        if detectorBusy or not (state.speedDetector or state.modDetector) then return end
        detectorBusy=true
        task.spawn(function()
            safe("Detectors",function()
                for _,other in Players:GetPlayers() do
                    if not alive then return end
                    if other~=player then
                        local root=getRoot(other.Character)
                        if state.speedDetector and root and root.AssemblyLinearVelocity.Magnitude>state.speedThreshold then
                            speedSince[other]=speedSince[other] or time
                            if time-speedSince[other]>=state.speedDuration then
                                api.suspects[other]=true
                                if not notified[other] or time-notified[other]>12 then
                                    notified[other]=time
                                    if state.notifySpeed then notify("Unusual speed: "..other.DisplayName.." (movement alone is not proof of cheating)") end
                                    if state.loadOnDetect and endpoints.loadConfig then endpoints.loadConfig(state.detectProfile) end
                                end
                            end
                        else speedSince[other]=nil api.suspects[other]=nil end
                        if state.modDetector and not notified["staff_"..other.UserId] then
                            local match=false
                            for _,name in split(state.modNames) do if other.Name:lower()==name:lower() or other.DisplayName:lower()==name:lower() then match=true end end
                            local group=state.groupId
                            if group==0 and game.CreatorType==Enum.CreatorType.Group then group=game.CreatorId end
                            local rank=other:GetAttribute("GroupRank")
                            if rank==nil and group>0 then local ok,value=pcall(function()return other:GetRankInGroup(group)end) if ok then rank=value end end
                            if type(rank)=="number" and rank>=state.minRank then match=true end
                            for _,name in split(state.modFriends) do
                                if name~="" then
                                    if friendIds[name]==nil then local ok,id=pcall(function()return Players:GetUserIdFromNameAsync(name)end) friendIds[name]=ok and id or false end
                                    if friendIds[name] then local ok,value=pcall(function()return other:IsFriendsWith(friendIds[name])end) if ok and value then match=true end end
                                end
                            end
                            if match then
                                notified["staff_"..other.UserId]=true
                                if state.notifyMods then notify("Staff filter matched: "..other.Name) end
                            end
                        end
                    end
                end
            end)
            detectorBusy=false
        end)
    end
    local function cleanup()
        if not alive then return end
        alive=false
        if type(writefile)=="function" and type(isfile)=="function" and isfile(teleportFlag) then pcall(writefile,teleportFlag,"false") end
        Run:UnbindFromRenderStep(binding)
        for _,connection in connections do connection:Disconnect() end
        for index=#patches,1,-1 do local p=patches[index] if p.module[p.key]==p.wrapper then p.module[p.key]=p.original end end
        restoreMovement()
        local keys={} for name in pairs(groups) do table.insert(keys,name) end
        for _,name in keys do restore(name) end
        for model,pivot in pairs(viewPivots) do pcall(function()if model:GetPivot()==pivot.applied then model:PivotTo(pivot.base) end end) end
        for instance in pairs(owned) do pcall(function()instance:Destroy()end) end
        if moved then local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid") if h then h:Move(Vector3.zero,false) end end
        rootGui:Destroy()
    end
    local onChange
    for _,entry in extraSchema do
        if SKIP_KEYS[entry[2]] then continue end
        local where,key,label,default=entry[1],entry[2],entry[3],entry[4]
        if not tabs[where] then tabs[where]=window:CreateTab(where,4483362458) end
        local callback=function(value)
            if type(entry[5])=="table" then value=type(value)=="table" and value[1] or value end
            local candidate=table.clone(state) candidate[key]=value
            local validated=validateExtras(candidate)
            state[key]=validated[key]
            if onChange then onChange(key) end
        end
        local options={Name=label,Flag="EX_"..key,Callback=callback}
        if type(default)=="boolean" then options.CurrentValue=default widgets[key]=tabs[where]:CreateToggle(options)
        elseif type(default)=="number" then options.CurrentValue=default options.Range={entry[5],entry[6]} options.Increment=entry[7] widgets[key]=tabs[where]:CreateSlider(options)
        elseif type(entry[5])=="table" then options.CurrentOption={default} options.Options=entry[5] options.MultipleOptions=false widgets[key]=tabs[where]:CreateDropdown(options)
        else options.CurrentValue=default options.PlaceholderText=label options.RemoveTextAfterFocusLost=false widgets[key]=tabs[where]:CreateInput(options) end
    end
    tabs["Rage Extras"]:CreateLabel("Point-blank attacks take priority over orbiting and pathfinding. Use current-position attacks for orbit/autoplay.")
    tabs["Combat Extras"]:CreateLabel("Aimlock hold/toggle: RMB or E. Silent hold/toggle: C. Flickbot: hold F.")
    tabs["Gun Mods"]:CreateLabel("Rapid fire multiplier scales local gun cooldowns and ragebot intervals. Frame rate and server cooldowns limit the actual firing rate.")
    tabs["Viewmodel"]:CreateLabel("Weapons share the world camera. Zoom uses a local depth approximation rather than an independent camera FOV.")
    tabs["Cosmetic Preview"]:CreateLabel("Client inventory previews do not grant server ownership or purchases.")
    statusTab:CreateButton({Name="Show unavailable features",Callback=function()
        local messages={}
        for key,value in pairs(problems) do table.insert(messages,key..": "..value) end
        notify(#messages>0 and table.concat(messages,"\n") or "No runtime problems recorded yet.")
    end})
    tabs.Session:CreateButton({Name="Rejoin this server",Callback=function()
        safe("Rejoin",function()Teleport:TeleportToPlaceInstance(game.PlaceId,game.JobId,player)end)
    end})
    tabs.Session:CreateLabel("Account: "..player.Name.." | place: "..game.PlaceId)
    tabs.Session:CreateInput({Name="Find a feature",Flag="EX_Search",CurrentValue="",RemoveTextAfterFocusLost=false,PlaceholderText="e.g. recoil, strafe, health",
        Callback=function(query)
            query=tostring(query):lower()
            if query=="" then return end
            local matches={}
            for _,entry in extraSchema do
                if entry[3]:lower():find(query,1,true) or entry[1]:lower():find(query,1,true) then table.insert(matches,(Rayfield.FeatureLocation and Rayfield:FeatureLocation(entry[1],entry[2]) or entry[1]).." → "..entry[3]) end
                if #matches>=12 then break end
            end
            notify(#matches>0 and table.concat(matches,"\n") or "No additional setting matched. Base aim, ESP and skin settings have their own tabs.")
        end})
    tabs.Session:CreateButton({Name="Join lowest reported-ping public server",Callback=function()
        task.spawn(function() safe("Server search",function()
            local data=Http:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100"))
            local best
            for _,server in data.data or {} do
                if server.id~=game.JobId and server.playing<server.maxPlayers and (not best or (server.ping or math.huge)<(best.ping or math.huge)) then best=server end
            end
            assert(best,"No other available server was returned")
            Teleport:TeleportToPlaceInstance(game.PlaceId,best.id,player)
        end) end)
    end})
    local teleportQueued=environment.__SiloTeleportQueues[teleportScope]==true
    onChange=function(key)
        if key=="rapidFire" or key=="rapidMultiplier" then
            safe("Rapid fire",weaponStats)
        end
        if key=="hitSound" and state.hitSound~="Off" and not feedback then problem("Hit sound","No supported local hit-feedback method was found") end
    end
    table.insert(connections,Input.InputBegan:Connect(function(input,processed)
        if processed or Input:GetFocusedTextBox() then return end
        if input.UserInputType==Enum.UserInputType.MouseButton2 or input.KeyCode==Enum.KeyCode.E then aimToggle=not aimToggle end
        if input.KeyCode==Enum.KeyCode.C then silentToggle=not silentToggle end
    end))
    table.insert(connections,Input.JumpRequest:Connect(function()
        if state.infiniteJump and alive then
            local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health>0 then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end))
    table.insert(connections,Players.PlayerRemoving:Connect(function(other)
        api.suspects[other]=nil speedSince[other]=nil notified[other]=nil
        if sticky==other then sticky=nil end
    end))
    local engineBusy=false
    Run:BindToRenderStep(binding,Enum.RenderPriority.Last.Value+10,function(dt)
        if not alive or engineBusy then return end
        engineBusy=true
        safe("Feature frame",function()
            local camera=workspace.CurrentCamera
            local character=player.Character
            local root=getRoot(character)
            local humanoid=character and character:FindFirstChildOfClass("Humanoid")
            if not camera then return end
            local time=os.clock()
            watermark.Visible=state.watermark
            fpsFrames+=1
            if time-fpsAt>=0.5 then
                local ping="n/a"
                if type(player.GetNetworkPing)=="function" then local ok,value=pcall(function()return player:GetNetworkPing()end) if ok then ping=tostring(math.floor(value*1000+0.5)) end end
                watermark.Text=string.format("SILO | %d FPS | %s ms | %d players",math.floor(fpsFrames/(time-fpsAt)+0.5),ping,#Players:GetPlayers())
                fpsFrames=0 fpsAt=time
            end
            if root and humanoid and humanoid.Health>0 then
                safe("Movement",movement,dt,root,humanoid,camera)
                target=closestWorld(root)
                safe("Inputs",inputFeatures,time,root,camera)
                safe("Autoplay movement",targetMovement,dt,root,humanoid)
                updatePath(root,api:getTarget(),time)
                safe("Target display",targetDisplay,root,time)
            else hud.Visible=false restoreMovement() end
            safe("Camera",cameraStep,dt,root,camera)
            safe("Viewmodel",viewmodelStep,camera)
            if time-matchWatchAt>=0.5 then
                matchWatchAt=time safe("Auto execute",matchAutoExecute,time)
            end
            if time-statsAt>=0.5 then
                statsAt=time safe("Lighting",lightingStep) safe("Weapon stats",weaponStats)
                if endpoints.overlays and endpoints.overlays:wantsHitmarker() and not markerReady and not markerMissingReported then
                    markerMissingReported=true problem("Hitmarker","This game does not expose MouseCrosshair.DamageEffect")
                end
            end
            if time-automationAt>=2 then
                automationAt=time safe("Automation",automation) safe("Inventory preview",inventoryPreview)
                safe("Tripmines",tripmines) detectors(time)
            end
        end)
        engineBusy=false
    end)
    function api:enableAutoExecute()
        widgets.matchProfile:Set("match_auto")
        widgets.autoEachMatch:Set(true)
        widgets.resumeTeleport:Set(true)
    end
    function api:export() return validateExtras(state) end
    function api:prepare(saved)
        local validated=validateExtras(saved)
        return function()
            for _,entry in extraSchema do
                local key=entry[2]
                widgets[key]:Set(type(entry[5])=="table" and {validated[key]} or validated[key])
            end
        end
    end
    function api:setLoadConfig(callback) endpoints.loadConfig=callback end
    function api:setAutoSetup(callback) endpoints.autoSetup=callback end
    function api:getWeaponName(other)
        local fo=fighter and fighter.GetFighter and fighter:GetFighter(other)
        local item=fo and fo.EquippedItem
        if item then return item.Name end
        local tool=other.Character and other.Character:FindFirstChildOfClass("Tool")
        return tool and tool.Name
    end
    function api:isTeammate(other) return team(other) end
    function api:isInDuel()
        local lf=localFighter()
        if lf and type(lf.Get)=="function" then
            local value=lf:Get("IsInDuel")
            if type(value)=="boolean" then return value end
        end
        return player:GetAttribute("IsInDuel")
    end
    statusLabel:Set("Feature pack ready. Game-specific actions report missing modules/remotes here.")
    return cleanup,api
end

-- ============================================================================
-- STARTUP
-- ============================================================================
-- Adapted from the weapon interface supplied in chat.
-- Requires the same game modules/remotes and executor hook APIs as that example.
local startupOK, startupError = xpcall(function()
    if not game:IsLoaded() then game.Loaded:Wait() end
    local Players = game:GetService("Players")
    local RS = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local Tags = game:GetService("CollectionService")
    local player = assert(Players.LocalPlayer, "Run this on the client.")
    local playerGui = player:WaitForChild("PlayerGui")
    local environment = type(getgenv) == "function" and getgenv() or _G
    local sharedState = environment.__SandboxSilentAim
    if not sharedState then
        sharedState = {}
        environment.__SandboxSilentAim = sharedState
    end
    if sharedState.cleanup then sharedState.cleanup() end

    local Rayfield = createSiloUI()
    local config = { enabled = false, chance = 100, hitPart = "Head", radius = 300,
        showFOV = true, teamCheck = false, wallCheck = true }
    local context = { config = config, active = true, ready = false }
    sharedState.context = context
    local rng = Random.new()
    local connections = {}
    local alive = true
    local gui
    local skinCleanup, skinConfig
    local visualCleanup, visualConfig
    local rageCleanup, rageConfig
    local featureCleanup, featureConfig
    local overlayCleanup, overlayConfig
    local function cleanup()
        if not alive then return end
        alive = false
        if rageCleanup then rageCleanup() end
        if featureCleanup then featureCleanup() end
        if overlayCleanup then overlayCleanup() end
        if skinCleanup then skinCleanup() end
        if visualCleanup then visualCleanup() end
        context.active = false
        config.enabled = false
        for _, connection in connections do connection:Disconnect() end
        if gui then gui:Destroy() end
        pcall(function() Rayfield:Cleanup() Rayfield:Destroy() end)
    end
    sharedState.cleanup = cleanup
    Rayfield:OnUnload(cleanup)
    context.cleanup = cleanup
    local window = Rayfield:CreateWindow({
        Name = "SILO", LoadingTitle = "SILO",
        LoadingSubtitle = "SILO", Theme = "Ocean", ShowText = "SILO",
        ToggleUIKeybind = "K", ConfigurationSaving = { Enabled = false },
        Discord = { Enabled = false }, KeySystem = false,
    })
    skinCleanup, skinConfig = installSkinChanger(window, Rayfield, player)
    visualCleanup, visualConfig = installVisualAim(window, Rayfield, player)
    rageCleanup, rageConfig = installRagebot(window, Rayfield, player)
    visualConfig:setAimSuppressed(function() return rageConfig and rageConfig:isActive() end)
    overlayCleanup, overlayConfig = installOverlays(window, Rayfield, player)
    featureCleanup, featureConfig = installFeaturePack(window, Rayfield, player, {
        rage = rageConfig, visual = visualConfig, overlays = overlayConfig,
        getAimConfig = function() return config end,
    })
    visualConfig:setFeaturePack(featureConfig)
    if rageConfig then rageConfig:setFeaturePack(featureConfig) end
    local tab = window:CreateTab("Silent Aim", 4483362458)
    local status = tab:CreateLabel("Checking weapon modules…")
    local function notify(message)
        Rayfield:Notify({ Title = "Silent Aim", Content = message, Duration = 7 })
    end
    local aimEnabledWidget = tab:CreateToggle({ Name = "Enable silent aim", CurrentValue = false, Flag = "SA_Enabled",
        Callback = function(value)
            config.enabled = value
            if value and not context.ready then notify("Weapon hook is not ready. Read the status in this tab.") end
        end })
    local chanceWidget = tab:CreateSlider({ Name = "Silent aim hit chance", Range = { 0, 100 }, Increment = 1,
        Suffix = "%", CurrentValue = 100, Flag = "SA_Chance",
        Callback = function(value) config.chance = math.clamp(value, 0, 100) end })
    local hitPartWidget = tab:CreateDropdown({ Name = "Where to hit", Options = { "Random", "Head", "Body", "Closest" },
        CurrentOption = { "Head" }, MultipleOptions = false, Flag = "SA_HitPart",
        Callback = function(value)
            config.hitPart = type(value) == "table" and value[1] or value
        end })
    local radiusWidget = tab:CreateSlider({ Name = "Target radius", Range = { 20, 800 }, Increment = 10,
        Suffix = "pixels", CurrentValue = 300, Flag = "SA_Radius",
        Callback = function(value) config.radius = value end })
    local circleWidget = tab:CreateToggle({ Name = "Show target circle", CurrentValue = true, Flag = "SA_Circle",
        Callback = function(value) config.showFOV = value end })
    local teamWidget = tab:CreateToggle({ Name = "Ignore teammates", CurrentValue = false, Flag = "SA_Teams",
        Callback = function(value) config.teamCheck = value end })
    local wallWidget = tab:CreateToggle({ Name = "Check line of sight", CurrentValue = true, Flag = "SA_Walls",
        Callback = function(value) config.wallCheck = value end })

    -- Native Roblox circle avoids an additional Drawing API dependency.
    gui = Instance.new("ScreenGui")
    gui.Name = "SandboxSilentAimCircle"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.Parent = playerGui
    local circle = Instance.new("Frame")
    circle.BackgroundTransparency = 1
    circle.AnchorPoint = Vector2.new(0.5, 0.5)
    circle.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = circle
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(100, 200, 255)
    stroke.Thickness = 1
    stroke.Parent = circle
    table.insert(connections, RunService.RenderStepped:Connect(function()
        local camera = workspace.CurrentCamera
        circle.Visible = config.showFOV and camera ~= nil
        if camera then
            circle.Position = UDim2.fromOffset(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
            circle.Size = UDim2.fromOffset(config.radius * 2, config.radius * 2)
        end
    end))

    -- Do not wait forever for paths that may not exist in this experience.
    local function path(root, names)
        for _, name in names do
            root = root:FindFirstChild(name)
            if not root then error("Missing weapon path: " .. table.concat(names, ".")) end
        end
        return root
    end
    local ready, reason = pcall(function()
        assert(type(hookfunction) == "function" and type(newcclosure) == "function",
            "Executor lacks hookfunction/newcclosure. These APIs are unavailable in normal Studio scripts.")
        local utility = require(path(RS, { "Modules", "Utility" }))
        local enums = require(path(RS, { "Modules", "EnumLibrary" }))
        local useItem = path(RS, { "Remotes", "Replication", "Fighter", "UseItem" })
        assert(useItem:IsA("RemoteEvent"), "UseItem must be a RemoteEvent.")
        assert(type(utility.EncodeCFrame) == "function", "Utility.EncodeCFrame is missing.")
        local startShooting = enums:ToEnum("StartShooting")
        assert(startShooting ~= nil, "StartShooting enum is missing.")

        local function bodyPart(model)
            for _, name in { "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart" } do
                local part = model:FindFirstChild(name, true)
                if part and part:IsA("BasePart") then return part end
            end
        end
        local function getPart(model, mode)
            if mode == "Body" then return bodyPart(model) end
            local head = model:FindFirstChild("Head", true)
            if head and head:IsA("BasePart") then return head end
        end
        local function chooseTarget(origin)
            if featureConfig then return featureConfig:selectSilent(config) end
            local camera = workspace.CurrentCamera
            if not camera then return end
            local center = camera.ViewportSize / 2
            local best, bestDistance = nil, config.radius
            local candidates, seen = {}, {}
            local function add(model)
                if model and model:IsA("Model") and not seen[model] then
                    seen[model] = true
                    table.insert(candidates, model)
                end
            end
            for _, entity in Tags:GetTagged("Entity") do add(entity) end
            for _, other in Players:GetPlayers() do add(other.Character) end
            -- Random means one 50/50 Head/Body choice for this firing event.
            local mode = config.hitPart
            if mode == "Random" then mode = rng:NextInteger(0, 1) == 0 and "Head" or "Body" end
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            local excluded = { camera }
            if player.Character then table.insert(excluded, player.Character) end
            params.FilterDescendantsInstances = excluded
            for _, model in candidates do
                if model == player.Character then continue end
                local owner = Players:GetPlayerFromCharacter(model)
                if config.teamCheck and owner and not player.Neutral and not owner.Neutral
                    and player.Team ~= nil and player.Team == owner.Team then continue end
                local humanoid = model:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health <= 0 then continue end
                local part = getPart(model, mode)
                if not part then continue end
                local point, visible = camera:WorldToViewportPoint(part.Position)
                if not visible or point.Z <= 0 then continue end
                local distance = (Vector2.new(point.X, point.Y) - center).Magnitude
                if distance > bestDistance then continue end
                if (part.Position - origin).Magnitude < 0.001 then continue end
                if config.wallCheck then
                    local hit = workspace:Raycast(origin, part.Position - origin, params)
                    if hit and not hit.Instance:IsDescendantOf(model) then continue end
                end
                best, bestDistance = part, distance
            end
            return best
        end
        context.rewrite = function(...)
            -- Preserve every argument, including trailing arguments and nil values.
            local args = table.pack(...)
            if args[1] ~= useItem or args[3] ~= startShooting then return end
            if rageConfig and rageConfig:hasShotOverride() then return end
            local lock = featureConfig.state.correctShots and visualConfig:getLockTarget() or nil
            local silentActive = config.enabled and featureConfig:allowsSilent()
            if not lock and (not silentActive or config.chance <= 0) then return end
            if not lock and config.chance < 100 and rng:NextNumber(0, 100) >= config.chance then return end
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if not root or not root:IsA("BasePart") then return end
            local target = lock or chooseTarget(root.Position)
            if target and not lock and config.hitPart=="Random" then
                local character=target:FindFirstAncestorOfClass("Model")
                if character then
                    local head=character:FindFirstChild("PhysicalHitboxHead",true) or character:FindFirstChild("Head",true)
                    local body=character:FindFirstChild("UpperTorso",true) or character:FindFirstChild("Torso",true) or character:FindFirstChild("HumanoidRootPart",true)
                    target=rng:NextNumber(0,100)<featureConfig.state.headChance and (head or body) or (body or head)
                end
            end
            if not target then return end
            local cf = target.CFrame
            local position=featureConfig:prediction(target,lock and featureConfig.state.aimPrediction or featureConfig.state.silentPrediction)
            if (position-root.Position).Magnitude<0.001 then return end
            featureConfig:onShot(root.Position,position)
            args[4] = {
                [utf8.char(1)] = {
                    [utf8.char(0)] = utility:EncodeCFrame(CFrame.lookAt(root.Position, position)),
                    [utf8.char(1)] = utility:EncodeCFrame(cf),
                    [utf8.char(2)] = target,
                    [utf8.char(3)] = utility:EncodeCFrame(cf:ToObjectSpace(CFrame.new(target.Position))),
                },
            }
            return args
        end
        -- Install once. Re-executing swaps the context rather than stacking hooks.
        if not sharedState.installed then
            local original
            original = hookfunction(useItem.FireServer, newcclosure(function(...)
                local current = sharedState.context
                if current and current.active and current.ready then
                    local ok, rewritten = pcall(current.rewrite, ...)
                    if ok and rewritten then return original(table.unpack(rewritten, 1, rewritten.n)) end
                    if not ok then
                        current.lastError = tostring(rewritten)
                        -- Preserve the original shot if rewriting fails.
                    end
                end
                return original(...)
            end))
            sharedState.installed = true
        end
    end)
    if not alive then return end
    context.ready = ready
    if ready then
        status:Set("Ready | Hit chance applies per StartShooting event. Enable silent aim above.")
    else
        status:Set("Unavailable: " .. tostring(reason))
        notify(tostring(reason))
    end
    SILO_API.Features = Rayfield:Build()
    SILO_API.Unload = cleanup
    environment.SILO_GAME_API = SILO_API
    local accumulated = 0
    table.insert(connections, RunService.Heartbeat:Connect(function(dt)
        accumulated += dt
        if accumulated < 0.5 then return end
        accumulated = 0
        if context.lastError then status:Set("Shot rewrite failed: " .. context.lastError) end
    end))
end, function(message) return debug.traceback(tostring(message), 2) end)
if not startupOK then
    local environment = type(getgenv) == "function" and getgenv() or _G
    local state = environment.__SandboxSilentAim
    if state and state.cleanup then pcall(state.cleanup) end
    error(tostring(startupError), 0)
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
    {name = "Aim", icon = "Crosshair", pages = {"Aimlock", "Silent Aim", "Weapons", "Fire Assist"}},
    {name = "Ragebot", icon = "Fly", pages = {"Main", "Melee", "Movement"}},
    {name = "Visuals", icon = "Eye", pages = {"ESP", "Crosshair", "Effects", "Viewmodel"}},
    {name = "Player", icon = "User", pages = {"Player Movement", "Player Camera"}},
    {name = "Skins", icon = "Palette", pages = {"Changer", "Inventory"}},
    {name = "Extras", icon = "Tools", pages = {"Automation", "Detectors", "Session"}},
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
    label(misc, string.format("%d features across %d hub categories", featureCount, nTabs), 11, "sub", false, {LayoutOrder = 1})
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
