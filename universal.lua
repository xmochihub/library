local GAME_NAME = ""
local HUB_ID = "Universal"
local SCRIPT_URLS = {
	"https://raw.githubusercontent.com/xmochihub/library/refs/heads/main/universal.lua",
}
local MOCHI_URLS = {
	"https://raw.githubusercontent.com/xmochihub/library/refs/heads/main/mochi.lua",
}
local WEBSITE = "https://mochihub.net"
local DISCORD = "https://discord.gg/W2XyGrNQUe"
local AUTOSAVE = "autosave"
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local genv = (typeof(getgenv) == "function" and getgenv()) or _G
if GAME_NAME == "" then
	local ok, info = pcall(function()
		return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
	end)
	GAME_NAME = ok and type(info) == "table" and info.Name or ("Place " .. game.PlaceId)
end
local FOLDER = "MochiHub/" .. HUB_ID
do
	local t = os.clock()
	while not LocalPlayer.Character and os.clock() - t < 10 do task.wait(0.1) end
end
local LIGHT_KEYS = { "Brightness", "ClockTime", "FogEnd", "GlobalShadows", "Ambient", "OutdoorAmbient" }
local DEFAULTS = genv["Mochi" .. HUB_ID .. "Defaults"]
if not (type(DEFAULTS) == "table" and DEFAULTS.job == game.JobId) then
	local c = LocalPlayer.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera
	DEFAULTS = {
		job = game.JobId,
		speed = h and h.WalkSpeed or 16,
		jump = h and (h.UseJumpPower and h.JumpPower or 50) or 50,
		fov = cam and cam.FieldOfView or 70,
		gravity = workspace.Gravity,
		light = {},
	}
	for _, k in ipairs(LIGHT_KEYS) do DEFAULTS.light[k] = Lighting[k] end
	genv["Mochi" .. HUB_ID .. "Defaults"] = DEFAULTS
end
local function loadMochi()
	local errors = {}
	for _, url in ipairs(MOCHI_URLS) do
		local ok, src = pcall(game.HttpGet, game, url .. (url:find("^https") and "" or "?t=" .. os.clock()))
		if ok and type(src) == "string" and #src > 0 then
			local chunk, err = loadstring(src)
			if chunk then
				local lib = chunk()
				print("[Mochi " .. HUB_ID .. "] Mochi UI " .. tostring(lib.Version) .. " from " .. url)
				return lib
			end
			table.insert(errors, url .. ": " .. tostring(err))
		else
			table.insert(errors, url .. ": " .. tostring(src))
		end
	end
	error("[Mochi " .. HUB_ID .. "] Could not load Mochi UI:\n" .. table.concat(errors, "\n"), 0)
end
local Mochi = loadMochi()
local Options = Mochi.Options
local Window = Mochi:CreateWindow({
	Title = "Mochi Hub",
	SubTitle = GAME_NAME,
	Size = UDim2.fromOffset(720, 500),
	Theme = "Mochi",
	MinimizeKey = Enum.KeyCode.LeftControl,
	Intro = true,
})
genv["Mochi" .. HUB_ID .. "Options"] = Options
local Tabs = {}
Window:AddTabGroup("Universal")
Tabs.Misc = Window:AddTab({ Title = "Misc", Icon = "sparkles", Description = "Universal scripts for any game" })
Tabs.Credits = Window:AddTab({ Title = "Credits", Icon = "star", Description = "Our website and Discord" })
Tabs.Settings = Window:AddTab({ Title = "Settings", Icon = "settings", Description = "Themes and configs", Bottom = true })
local running = true
local connections = {}
local function track(c)
	connections[#connections + 1] = c
	return c
end
local function notify(title, content, kind, duration)
	Mochi:Notify({ Title = title, Content = content, Type = kind or "Info", Duration = duration or 4 })
end
local function character()
	return LocalPlayer.Character
end
local function humanoid()
	local c = character()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function rootPart()
	local c = character()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function teleportTo(where)
	local root = rootPart()
	if not root then return false end
	if typeof(where) == "Vector3" then where = CFrame.new(where) end
	root.CFrame = where
	return true
end
local function loop(id, step)
	local busy = false
	local function start()
		busy = true
		task.spawn(function()
			while running and Options[id].Value do
				local ok, wait = pcall(step)
				if not ok then
					warn("[Mochi " .. HUB_ID .. "] " .. id .. ": " .. tostring(wait))
					wait = 1
				end
				task.wait(tonumber(wait) or 0.2)
			end
			busy = false
			if running and Options[id].Value then start() end
		end)
	end
	Options[id]:OnChanged(function(on)
		if on and not busy then start() end
	end)
end
local Move = Tabs.Misc:AddSection("Movement")
local DEFAULT_SPEED = DEFAULTS.speed
local DEFAULT_JUMP = DEFAULTS.jump
local function applySpeed(v)
	local h = humanoid()
	if h then h.WalkSpeed = v end
end
local function applyJump(v)
	local h = humanoid()
	if h then
		h.UseJumpPower = true
		h.JumpPower = v
	end
end
Move:AddSlider("WalkSpeed", {
	Title = "WalkSpeed",
	Description = "How fast you walk",
	Icon = "wind",
	Min = 0,
	Max = 250,
	Default = DEFAULT_SPEED,
	Callback = applySpeed,
})
Move:AddSlider("JumpPower", {
	Title = "JumpPower",
	Description = "How high you jump",
	Icon = "arrow-up",
	Min = 0,
	Max = 300,
	Default = DEFAULT_JUMP,
	Callback = applyJump,
})
track(RunService.Heartbeat:Connect(function()
	local h = humanoid()
	if not h then return end
	local speed = Options.WalkSpeed.Value
	if speed ~= DEFAULT_SPEED and h.WalkSpeed ~= speed then h.WalkSpeed = speed end
end))
Move:AddToggle("InfJump", { Title = "Infinite Jump", Description = "Jump again in mid-air", Icon = "zap" })
track(UserInputService.JumpRequest:Connect(function()
	if not Options.InfJump.Value then return end
	local h = humanoid()
	if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end))
local noclipParts = {}
local function restoreCollisions()
	for part in pairs(noclipParts) do
		if part.Parent then part.CanCollide = true end
	end
	noclipParts = {}
end
Move:AddToggle("Noclip", {
	Title = "Noclip",
	Description = "Walk through walls",
	Icon = "ghost",
	Callback = function(on)
		if not on then restoreCollisions() end
	end,
})
track(RunService.Stepped:Connect(function()
	if not Options.Noclip.Value then return end
	local c = character()
	if not c then return end
	for _, part in ipairs(c:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			noclipParts[part] = true
			part.CanCollide = false
		end
	end
end))
local flyVelocity, flyGyro = nil, nil
local function stopFly()
	if flyVelocity then flyVelocity:Destroy() end
	if flyGyro then flyGyro:Destroy() end
	flyVelocity, flyGyro = nil, nil
	local h = humanoid()
	if h then h.PlatformStand = false end
end
local function startFly()
	local root, h = rootPart(), humanoid()
	if not (root and h) then return end
	stopFly()
	flyVelocity = Instance.new("BodyVelocity")
	flyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	flyVelocity.Velocity = Vector3.zero
	flyVelocity.Parent = root
	flyGyro = Instance.new("BodyGyro")
	flyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	flyGyro.P = 9e4
	flyGyro.CFrame = root.CFrame
	flyGyro.Parent = root
	h.PlatformStand = true
end
Move:AddToggle("Fly", {
	Title = "Fly",
	Description = "Space goes up, LeftShift goes down",
	Icon = "plane",
	Callback = function(on)
		if on then startFly() else stopFly() end
	end,
})
Move:AddSlider("FlySpeed", { Title = "Fly Speed", Icon = "gauge", Min = 10, Max = 300, Default = 60 })
Move:AddKeybind("FlyKey", {
	Title = "Fly key",
	Description = "Press it to fly or land",
	Icon = "keyboard",
	Default = "F",
	Mode = "Toggle",
	Callback = function(state)
		if Options.FlyKey.Mode == "Hold" then
			Options.Fly:SetValue(state)
		else
			Options.Fly:SetValue(not Options.Fly.Value)
		end
	end,
})
track(RunService.RenderStepped:Connect(function()
	if not (Options.Fly.Value and flyVelocity) then return end
	local h, cam = humanoid(), workspace.CurrentCamera
	if not (h and cam) then return end
	local look = cam.CFrame.LookVector
	local move = h.MoveDirection
	local dir = move + Vector3.new(0, look.Y * move.Magnitude, 0)
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
	if dir.Magnitude > 1 then dir = dir.Unit end
	flyVelocity.Velocity = dir * Options.FlySpeed.Value
	flyGyro.CFrame = cam.CFrame
end))
local PlayersSec = Tabs.Misc:AddSection("Players")
local function otherPlayers()
	local names = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then names[#names + 1] = p.Name end
	end
	table.sort(names)
	return names
end
local function targetPlayer()
	local name = Options.TargetPlayer.Value
	return name and Players:FindFirstChild(name)
end
PlayersSec:AddDropdown("TargetPlayer", {
	Title = "Player",
	Description = "Who to teleport to or watch",
	Icon = "user",
	Values = otherPlayers(),
	AllowNull = true,
})
local function refreshPlayers()
	local names = otherPlayers()
	Options.TargetPlayer:SetValues(names)
	if Options.TargetPlayer.Value and not table.find(names, Options.TargetPlayer.Value) then
		Options.TargetPlayer:SetValue(nil)
	end
end
track(Players.PlayerAdded:Connect(refreshPlayers))
track(Players.PlayerRemoving:Connect(function()
	task.defer(refreshPlayers)
end))
PlayersSec:AddButton({
	Title = "Teleport to player",
	Description = "Puts you right behind them",
	Icon = "map-pin",
	Callback = function()
		local p = targetPlayer()
		local their = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if not their then return notify("Teleport", "Pick a player who has spawned.", "Warning") end
		teleportTo(their.CFrame * CFrame.new(0, 0, 3))
	end,
})
local function setSpectate(on)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local p = on and targetPlayer()
	local h = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	cam.CameraSubject = h or humanoid()
end
PlayersSec:AddToggle("Spectate", {
	Title = "Spectate",
	Description = "Watch the picked player",
	Icon = "eye",
	Callback = setSpectate,
})
Options.TargetPlayer:OnChanged(function()
	if Options.Spectate.Value then setSpectate(true) end
end)
local World = Tabs.Misc:AddSection("World")
local DEFAULT_FOV = DEFAULTS.fov
local DEFAULT_GRAVITY = DEFAULTS.gravity
local fullbrightOn = false
World:AddSlider("FOV", {
	Title = "Field of View",
	Icon = "eye",
	Min = 30,
	Max = 120,
	Default = DEFAULT_FOV,
	Callback = function(v)
		local cam = workspace.CurrentCamera
		if cam then cam.FieldOfView = v end
	end,
})
World:AddSlider("Gravity", {
	Title = "Gravity",
	Description = "Lower floats, higher falls fast",
	Icon = "mountain",
	Min = 0,
	Max = 400,
	Default = DEFAULT_GRAVITY,
	Rounding = 1,
	Callback = function(v) workspace.Gravity = v end,
})
local function setFullbright(on)
	if on then
		fullbrightOn = true
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.FogEnd = 1e5
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(178, 178, 178)
		Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
	elseif fullbrightOn then
		fullbrightOn = false
		for k, v in pairs(DEFAULTS.light) do Lighting[k] = v end
	end
end
World:AddToggle("Fullbright", {
	Title = "Fullbright",
	Description = "See clearly at night and in dark places",
	Icon = "star",
	Callback = setFullbright,
})
track(RunService.Heartbeat:Connect(function()
	if Options.Fullbright.Value and Lighting.ClockTime ~= 14 then setFullbright(true) end
end))
local SaveManager = Mochi.SaveManager
SaveManager:SetFolder(FOLDER)
SaveManager:SetIgnoreIndexes({ "TargetPlayer", "Spectate", "AutoRemember" })
local REMEMBER_FILE = FOLDER .. "/remember.json"
local remember = { on = true, config = AUTOSAVE }
pcall(function()
	local data = HttpService:JSONDecode(readfile(REMEMBER_FILE))
	if type(data.on) == "boolean" then remember.on = data.on end
	if type(data.config) == "string" and data.config ~= "" then remember.config = data.config end
end)
local function saveRemember()
	pcall(function()
		local path = ""
		for part in FOLDER:gmatch("[^/]+") do
			path = path == "" and part or (path .. "/" .. part)
			if not isfolder(path) then makefolder(path) end
		end
		writefile(REMEMBER_FILE, HttpService:JSONEncode(remember))
	end)
end
local rememberNote = nil
local function rememberText()
	if not remember.on then return "Off. Changes are only saved when you press Create config." end
	return "\"" .. remember.config .. "\" is your current config. Every change is saved into it, and it loads the next time the hub starts."
end
local function setCurrent(name)
	if remember.config == name then return end
	remember.config = name
	saveRemember()
	if rememberNote then rememberNote:SetDesc(rememberText()) end
end
local function configName(a, b)
	local name = (a == SaveManager) and b or a
	return name and tostring(name):match("^%s*(.-)%s*$") or nil
end
local saveConfig, loadConfig, deleteConfig = SaveManager.Save, SaveManager.Load, SaveManager.Delete
SaveManager.Save = function(a, b)
	local name = configName(a, b)
	local ok, err = saveConfig(SaveManager, name)
	if ok then setCurrent(name) end
	return ok, err
end
SaveManager.Load = function(a, b)
	local name = configName(a, b)
	local ok, err = loadConfig(SaveManager, name)
	if ok then setCurrent(name) end
	return ok, err
end
SaveManager.Delete = function(a, b)
	local name = configName(a, b)
	deleteConfig(SaveManager, name)
	if name == remember.config then setCurrent(AUTOSAVE) end
end
local scheduleSave
local Load = Tabs.Misc:AddSection("Load")
local queueTeleport = nil
if typeof(queue_on_teleport) == "function" then
	queueTeleport = queue_on_teleport
elseif typeof(queueonteleport) == "function" then
	queueTeleport = queueonteleport
elseif typeof(syn) == "table" and typeof(syn.queue_on_teleport) == "function" then
	queueTeleport = syn.queue_on_teleport
end
local queuedJob = nil
local function queueSelf()
	if queuedJob == game.JobId or not queueTeleport then return end
	local code = string.format(
		[[
local g = getgenv and getgenv() or _G
if not game:IsLoaded() then game.Loaded:Wait() end
if g.Mochi%sRan == game.JobId then return end
g.Mochi%sRan = game.JobId
local errors = {}
for _, url in ipairs(%s) do
	local ok, src = pcall(game.HttpGet, game, url .. "?t=" .. os.clock())
	local chunk, err
	if ok and type(src) == "string" and #src > 0 then chunk, err = loadstring(src) else err = src end
	if chunk then
		local ran, rerr = pcall(chunk)
		if not ran then warn("[Mochi %s] auto reload failed: " .. tostring(rerr)) end
		return
	end
	table.insert(errors, url .. ": " .. tostring(err))
end
warn("[Mochi %s] auto reload failed:\n" .. table.concat(errors, "\n"))
]],
		HUB_ID,
		HUB_ID,
		"{ " .. table.concat((function()
			local q = {}
			for i, u in ipairs(SCRIPT_URLS) do q[i] = string.format("%q", u) end
			return q
		end)(), ", ") .. " }",
		HUB_ID,
		HUB_ID
	)
	local ok, err = pcall(queueTeleport, code)
	if ok then
		queuedJob = game.JobId
	else
		warn("[Mochi " .. HUB_ID .. "] queue_on_teleport failed: " .. tostring(err))
	end
end
genv["Mochi" .. HUB_ID .. "Ran"] = game.JobId
track(LocalPlayer.OnTeleport:Connect(function(state)
	if not Options.AutoReload.Value then return end
	if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
		queueSelf()
	end
end))
local loaded = false
Load:AddToggle("AutoReload", {
	Title = "Auto reload on teleport",
	Description = "Runs this hub again after every teleport, with the same settings",
	Icon = "refresh",
	Callback = function(on)
		if not (loaded and on) then return end
		if queueTeleport then
			notify("Auto reload", "The hub loads again after every teleport.", "Success", 3)
		else
			notify("Auto reload", "This executor has no queue_on_teleport.", "Error", 5)
		end
	end,
})
Load:AddToggle("AutoRejoin", {
	Title = "Auto rejoin if kicked",
	Description = "Joins the game again after a disconnect",
	Icon = "refresh",
})
pcall(function()
	local overlay = game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 5):WaitForChild("promptOverlay", 5)
	track(overlay.ChildAdded:Connect(function(child)
		if child.Name ~= "ErrorPrompt" or not Options.AutoRejoin.Value then return end
		notify("Auto rejoin", "Disconnected. Rejoining…", "Warning", 5)
		while running and Options.AutoRejoin.Value do
			pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
			task.wait(5)
		end
	end))
end)
local idledOff = {}
local function setIdledListeners(on)
	if typeof(getconnections) ~= "function" then return end
	for _, c in ipairs(idledOff) do pcall(function() c:Enable() end) end
	idledOff = {}
	if on then return end
	for _, c in ipairs(getconnections(LocalPlayer.Idled)) do
		if pcall(function() c:Disable() end) then idledOff[#idledOff + 1] = c end
	end
end
Load:AddToggle("AntiAFK", {
	Title = "Anti AFK",
	Description = "No idle kick or idle server hop",
	Icon = "clock",
	Default = true,
})
Options.AntiAFK:OnChanged(function(on) setIdledListeners(not on) end)
Window:OnUnload(function() setIdledListeners(true) end)
Load:AddToggle("AutoRemember", {
	Title = "Auto remember config",
	Description = "Saves every change into your current config and loads it next time",
	Icon = "save",
	Default = remember.on,
	Callback = function(on)
		remember.on = on
		saveRemember()
		rememberNote:SetDesc(rememberText())
		if on and scheduleSave then scheduleSave() end
	end,
})
rememberNote = Load:AddParagraph({ Title = "Current config", Content = rememberText(), Type = "Info" })
local Server = Tabs.Misc:AddSection("Server")
Server:AddButton({
	Title = "Rejoin",
	Description = "Joins this same server again",
	Icon = "refresh",
	Callback = function()
		notify("Rejoining", "See you in a second.", "Info", 3)
		if #Players:GetPlayers() <= 1 then
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end
	end,
})
local function serverHop(smallest)
	local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
	local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
	if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
		return notify("Server hop", "Couldn't get the server list.", "Error")
	end
	local list = {}
	for _, s in ipairs(data.data) do
		if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers then
			list[#list + 1] = s
		end
	end
	if #list == 0 then
		return notify("Server hop", "No other server has room right now.", "Warning")
	end
	local pick = list[math.random(1, #list)]
	if smallest then
		table.sort(list, function(a, b) return a.playing < b.playing end)
		pick = list[1]
	end
	notify("Server hop", "Joining a server with " .. pick.playing .. " players…", "Info", 3)
	TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, LocalPlayer)
end
Server:AddButton({
	Title = "Server hop",
	Description = "Joins a random other server",
	Icon = "map-pin",
	Callback = function() serverHop(false) end,
})
Server:AddButton({
	Title = "Smallest server",
	Description = "Joins the emptiest server",
	Icon = "users",
	Callback = function() serverHop(true) end,
})
Server:AddButton({
	Title = "Reset character",
	Icon = "x-circle",
	Callback = function()
		local h = humanoid()
		if h then h.Health = 0 end
	end,
})
track(LocalPlayer.CharacterAdded:Connect(function(c)
	local h = c:WaitForChild("Humanoid", 10)
	if not h then return end
	noclipParts = {}
	if Options.WalkSpeed.Value ~= DEFAULT_SPEED then applySpeed(Options.WalkSpeed.Value) end
	if Options.JumpPower.Value ~= DEFAULT_JUMP then applyJump(Options.JumpPower.Value) end
	if Options.Fly.Value then
		c:WaitForChild("HumanoidRootPart", 10)
		startFly()
	end
	if not Options.Spectate.Value then
		local cam = workspace.CurrentCamera
		if cam then cam.CameraSubject = h end
	end
end))
local function copyLink(what, link)
	local clip = setclipboard or toclipboard
	if typeof(clip) == "function" and pcall(clip, link) then
		notify(what, "Copied " .. link .. ". Paste it into your browser.", "Success", 6)
	else
		notify(what, link, "Info", 10)
	end
end
local Community = Tabs.Credits:AddSection("Community")
Community:AddBanner({
	Title = "Join our Discord!",
	Content = "Found a bug or want a new feature? Tell us on Discord. Every message gets a reply from us, 100% of the time.",
	Mood = "happy",
	Buttons = {
		{ Title = "Copy Discord invite", Icon = "message", Callback = function() copyLink("Discord", DISCORD) end },
	},
})
Community:AddBanner({
	Title = "We value your feedback",
	Content = "Every bug report and every request is read by the team, and the best ideas end up in the next update.",
	Mood = "normal",
})
Community:AddParagraph({
	Title = "Come talk to us",
	Content = "Questions, ideas, or just want to say hi? Join the Discord and chat with us. We're always around and we always reply.",
	Type = "Success",
})
local Links = Tabs.Credits:AddSection("Links")
Links:AddButton({
	Title = "Discord",
	Description = "Bugs, requests and chatting with the team",
	Icon = "message",
	Style = "Primary",
	Callback = function() copyLink("Discord", DISCORD) end,
})
Links:AddButton({
	Title = "Website",
	Description = "Every Mochi Hub script and update",
	Icon = "star",
	Callback = function() copyLink("Website", WEBSITE) end,
})
local Themes = Tabs.Settings:AddSection("Themes")
Themes:AddThemePicker("InterfaceTheme", { Title = "Theme", Description = "Every theme is a mochi flavour", Icon = "palette" })
local Interface = Tabs.Settings:AddSection("Interface")
Interface:AddToggle("Transparency", {
	Title = "Transparency",
	Description = "Lets a little of the game show through",
	Icon = "contrast",
	Default = Window.Transparent,
	Callback = function(on) Window:SetTransparency(on) end,
})
Interface:AddDropdown("Background", {
	Title = "Background",
	Description = "The tint behind your features",
	Icon = "layers",
	Values = Window.Backgrounds,
	Default = Window.Background,
	Callback = function(v) if v then Window:SetBackground(v) end end,
})
Interface:AddToggle("CompactSidebar", {
	Title = "Compact sidebar",
	Description = "Icons only, more room for features",
	Icon = "panel-left",
	Default = Window.Collapsed,
	Callback = function(on)
		if Window.Collapsed ~= on then Window:SetCollapsed(on) end
	end,
})
Interface:AddKeybind("MenuKeybind", {
	Title = "Minimize bind",
	Icon = "keyboard",
	Default = Window.MinimizeKey,
	Mode = "Always",
	ChangedCallback = function(key) Window.MinimizeKey = key end,
})
Interface:AddDropdown("InterfaceFont", {
	Title = "Font",
	Description = "The text style of the whole hub",
	Icon = "type",
	Values = Mochi.Fonts,
	Default = Mochi.Font,
	Callback = function(v) if v then Mochi:SetFont(v) end end,
})
Mochi.InterfaceManager:BuildInfoSection(Tabs.Settings, { Key = Key })
SaveManager:BuildConfigSection(Tabs.Settings)
local Hub = Tabs.Settings:AddSection("Hub")
Hub:AddButton({
	Title = "Unload hub",
	Description = "Turns every feature off and closes the hub",
	Icon = "x-circle",
	Callback = function()
		Window:Dialog({
			Title = "Unload the hub?",
			Content = "Every feature stops and the game goes back to normal.",
			Mood = "worried",
			Buttons = {
				{ Title = "Unload", Style = "Danger", Callback = function() Window:Destroy() end },
				{ Title = "Keep it" },
			},
		})
	end,
})
Window:OnUnload(function()
	running = false
	for _, c in ipairs(connections) do c:Disconnect() end
	stopFly()
	restoreCollisions()
	setFullbright(false)
	applySpeed(DEFAULT_SPEED)
	applyJump(DEFAULT_JUMP)
	workspace.Gravity = DEFAULT_GRAVITY
	local cam = workspace.CurrentCamera
	if cam then
		cam.FieldOfView = DEFAULT_FOV
		cam.CameraSubject = humanoid()
	end
end)
if not SaveManager:LoadAutoloadConfig() and remember.on then
	local name = remember.config
	if SaveManager:Load(name) then
		if name ~= AUTOSAVE then notify("Config loaded", "Remembered \"" .. name .. "\".", "Success", 3) end
	elseif name ~= AUTOSAVE then
		setCurrent(AUTOSAVE)
		SaveManager:Load(AUTOSAVE)
	end
end
local savePending = false
scheduleSave = function()
	if savePending or not running or not remember.on then return end
	savePending = true
	task.delay(1, function()
		savePending = false
		if running and remember.on then SaveManager:Save(remember.config) end
	end)
end
for id, obj in pairs(Options) do
	if type(id) == "string" and type(obj) == "table" and obj.OnChanged then
		obj:OnChanged(function()
			if loaded then scheduleSave() end
		end)
	end
end
loaded = true
Window:SelectTab(1)
