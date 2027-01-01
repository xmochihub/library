local Mochi = {
	Version = "2.1.0",
	Themes = { "Mochi", "Sakura", "Matcha", "Ube", "Hojicha", "Yuzu" },
	ThemePreviews = {
		Mochi = { bg = "#14101d", panel = "#1a1525", el = "#1d1926", a1 = "#ff8fcf", a2 = "#a78bfa", text = "#f7f1ff" },
		Sakura = { bg = "#fbe3ee", panel = "#fdf4f8", el = "#fffcfd", a1 = "#f0609f", a2 = "#f78fc0", text = "#3b2333" },
		Matcha = { bg = "#111712", panel = "#1a2a20", el = "#19201a", a1 = "#a6dd9c", a2 = "#e3f0a0", text = "#eef6ea" },
		Ube = { bg = "#170e25", panel = "#241840", el = "#1f162e", a1 = "#d4b3ff", a2 = "#9b7bff", text = "#f3ecff" },
		Hojicha = { bg = "#1a1411", panel = "#2b2019", el = "#231c19", a1 = "#f0b07c", a2 = "#f8d9a8", text = "#f8eee6" },
		Yuzu = { bg = "#f9e9c0", panel = "#fdf6e6", el = "#fefdf9", a1 = "#f5b324", a2 = "#ffd66b", text = "#3a2f12" },
	},
	Theme = "Mochi",
	Options = {},
	Windows = {},
	Unloaded = false,
	Roundness = 0.55,
}
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local function fnOrNil(f)
	if typeof(f) == "function" then return f end
	return nil
end
local X = {
	gethui = fnOrNil(gethui),
	isfile = fnOrNil(isfile),
	isfolder = fnOrNil(isfolder),
	readfile = fnOrNil(readfile),
	writefile = fnOrNil(writefile),
	makefolder = fnOrNil(makefolder),
	delfile = fnOrNil(delfile),
	listfiles = fnOrNil(listfiles),
	identifyexecutor = fnOrNil(identifyexecutor) or fnOrNil(getexecutorname),
	setclipboard = fnOrNil(setclipboard) or fnOrNil(toclipboard),
}
local function log(...)
	print("[Mochi]", ...)
end
local function args(self, o, owner)
	if o == nil and self ~= owner then o = self end
	if type(o) == "string" or type(o) == "number" then return { Content = o } end
	return type(o) == "table" and o or {}
end
local function listOf(v)
	return type(v) == "table" and v or {}
end
local function safeCall(f, ...)
	if type(f) == "function" then task.spawn(f, ...) end
end
local THEMES = {
	Mochi = {
		bg = "#14101d", pop = "#201634", tone = "#ffffff",
		text = "#f7f1ff", sub = "#b3aac9", faint = "#978eb0", soft = "#7f7697", accText = "#ff9fd6", onAcc = "#5c1140",
		acc1 = "#ff8fcf", acc2 = "#a78bfa", knob = "#fff6fb", leaf = "#6ee7c8",
		sky = "#1e142e", hillB = "#231835", hillF = "#291c3e", star = { "#ffffff", 0.5 }, sceneText = "#d3c7df",
		popSky = "#181026", moonA = 0.15, ringA = 0.05,
		tileS = "#7e3d66", tileSI = "#ffc9e6", tileF = "#7c5a30", tileFI = "#ffe0a8",
	},
	Ube = {
		bg = "#170e25", pop = "#241840", tone = "#ebd7ff",
		text = "#f3ecff", sub = "#b9aad4", faint = "#9a8db6", soft = "#807499", accText = "#d4b3ff", onAcc = "#32146b",
		acc1 = "#d4b3ff", acc2 = "#9b7bff", knob = "#f8f2ff", leaf = "#d4b3ff",
		sky = "#22173a", hillB = "#281b44", hillF = "#2e204d", star = { "#ffffff", 0.5 }, sceneText = "#d0c3e4",
		popSky = "#1a102e", moonA = 0.15, ringA = 0.05,
		tileS = "#5d4390", tileSI = "#e2cfff", tileF = "#7c5a30", tileFI = "#ffe0a8",
	},
	Matcha = {
		bg = "#111712", pop = "#1a2a20", tone = "#dcffdc",
		text = "#eef6ea", sub = "#a4b9a1", faint = "#869b83", soft = "#70826e", accText = "#a6dd9c", onAcc = "#1f4a1a",
		acc1 = "#a6dd9c", acc2 = "#e3f0a0", knob = "#f7fbef", leaf = "#a6dd9c",
		sky = "#16241b", hillB = "#1a2a20", hillF = "#1f3126", star = { "#ffffff", 0.45 }, sceneText = "#c3d4bf",
		popSky = "#121e16", moonA = 0.14, ringA = 0.05,
		tileS = "#3d6b3f", tileSI = "#cdf0c6", tileF = "#7c5a30", tileFI = "#ffe0a8",
	},
	Hojicha = {
		bg = "#1a1411", pop = "#2b2019", tone = "#ffe6cd",
		text = "#f8eee6", sub = "#c2ae9d", faint = "#a29084", soft = "#89796f", accText = "#f0b07c", onAcc = "#5a2f0c",
		acc1 = "#f0b07c", acc2 = "#f8d9a8", knob = "#fff7ee", leaf = "#9bc48a",
		sky = "#281d16", hillB = "#2e221a", hillF = "#35281f", star = { "#ffffff", 0.45 }, sceneText = "#dccabb",
		popSky = "#1e1611", moonA = 0.15, ringA = 0.05,
		tileS = "#7a4d2a", tileSI = "#ffd9b5", tileF = "#7d4348", tileFI = "#ffd0d0",
	},
	Sakura = {
		bg = "#fbe3ee", pop = "#fdf4f8", light = true,
		text = "#3b2333", sub = "#75505f", faint = "#875c72", soft = "#987286", accText = "#b52c69", onAcc = "#4a0d2c",
		ico = "#d58bab", icoOn = "#e23f86",
		acc1 = "#f0609f", acc2 = "#f78fc0", knob = "#ffffff", leaf = "#6fbf7f",
		sky = "#fff2f7", hillB = "#ffe5ef", hillF = "#ffd8e7", star = { "#ffffff", 0.95 }, sceneText = "#75505f",
		popSky = "#feeaf2", moonA = 0.18, ringA = 0.06,
		tileS = "#f6b9d6", tileSI = "#8e1f55", tileF = "#f8dda6", tileFI = "#7a4c00",
	},
	Yuzu = {
		bg = "#f9e9c0", pop = "#fdf6e6", light = true,
		text = "#3a2f12", sub = "#655630", faint = "#75653a", soft = "#8a7c57", accText = "#8f6200", onAcc = "#5a3d00",
		ico = "#cda24a", icoOn = "#dd8500",
		acc1 = "#f5b324", acc2 = "#ffd66b", knob = "#ffffff", leaf = "#8cc46a",
		sky = "#fff6e0", hillB = "#ffebc2", hillF = "#ffe2a8", star = { "#ffffff", 0.95 }, sceneText = "#655630",
		popSky = "#fff0d0", moonA = 0.3, ringA = 0.1,
		tileS = "#f5d27c", tileSI = "#6b4700", tileF = "#f5c4bc", tileFI = "#8e3226",
	},
}
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local function hex(s)
	s = s:gsub("#", "")
	return Color3.fromRGB(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16))
end
local function mix(a, p, b)
	return b:Lerp(a, p)
end
local function amix(c1, a1, p, c2, a2)
	local a = a1 * p + a2 * (1 - p)
	if a <= 0 then return c1, 0 end
	local w1, w2 = a1 * p / a, a2 * (1 - p) / a
	return Color3.new(c1.R * w1 + c2.R * w2, c1.G * w1 + c2.G * w2, c1.B * w1 + c2.B * w2), a
end
local function buildTheme(name)
	local d = THEMES[name] or THEMES.Mochi
	local T = { name = name, light = d.light == true }
	for k, v in pairs(d) do
		if type(v) == "string" then
			T[k] = hex(v)
		elseif type(v) == "table" then
			T[k], T[k .. "A"] = hex(v[1]), v[2]
		elseif type(v) == "number" then
			T[k] = v
		end
	end
	local function set(k, c, a) T[k], T[k .. "A"] = c, a end
	T.icoTab, T.icoRow = T.ico or T.sub, T.ico or T.faint
	T.icoHi = T.icoOn or T.text
	T.icoOn = T.icoOn or T.accText
	if T.light then
		set("card", WHITE, 0.9)
		set("cardHi", T.acc1, 0.13)
		set("tab", WHITE, 0.9)
		set("user", WHITE, 0.9)
		set("well", T.acc1, 0.11)
		set("groove", T.acc1, 0.16)
		set("tint", T.acc1, 0.2)
		set("line", T.text, 0.07)
		set("edge", WHITE, 0.7)
		set("edgeHi", WHITE, 0.9)
		set("lineWell", T.acc1, 0.4)
		set("quiet", WHITE, 0.75)
		set("hover", T.acc1, 0.07)
		T.glowA, T.rimA = 0.26, 0.45
		T.tileD, T.tileDI = hex("#c5cbf8"), hex("#3a45a8")
		T.okText, T.warnText, T.badText, T.infoText = hex("#17784f"), hex("#8a5a00"), hex("#b3263f"), hex("#2f5fb8")
	else
		set("card", T.tone, 0.04)
		set("cardHi", T.tone, 0.13)
		set("tab", T.tone, 0.13)
		set("user", T.tone, 0.08)
		set("well", BLACK, 0.3)
		set("groove", T.tone, 0.1)
		set("tint", T.acc1, 0.15)
		set("line", T.tone, 0.055)
		set("edge", T.tone, 0.08)
		set("edgeHi", T.tone, 0.13)
		set("lineWell", T.tone, 0.1)
		set("quiet", T.tone, 0.13)
		set("hover", T.tone, 0.045)
		T.glowA, T.rimA = 0.19, 0
		T.tileD, T.tileDI = hex("#434b8f"), hex("#cfd4ff")
		T.okText, T.warnText, T.badText, T.infoText = hex("#5fd3a0"), hex("#f5b95f"), hex("#ff7d8f"), hex("#8fb8ff")
	end
	T.ok, T.warn, T.bad, T.info = hex("#5fd3a0"), hex("#f5b95f"), hex("#ff7d8f"), hex("#8fb8ff")
	T.moon, T.ring, T.rim, T.glow = T.acc1, T.acc1, T.acc1, T.acc1
	T.shadow, T.shadowA = BLACK, T.light and 0.28 or 0.45
	T.overlay, T.overlayA = hex("#08050d"), T.light and 0.5 or 0.66
	T.cardSolid = mix(T.card, T.cardA, T.bg)
	return T
end
local CUR = buildTheme("Mochi")
local painted = {}
local paintedCount = 0
local fonted = {}
local function prunePainted()
	for o in pairs(painted) do
		if o.Parent == nil then painted[o] = nil end
	end
	paintedCount = 0
	for _ in pairs(painted) do paintedCount = paintedCount + 1 end
	for o in pairs(fonted) do
		if o.Parent == nil then fonted[o] = nil end
	end
end
local themeListeners = {}
local function resolve(v, T)
	T = T or CUR
	local kind = type(v)
	if kind == "string" then
		local r = T[v]
		if r == nil then warn("[Mochi] unknown theme token " .. v) end
		return r
	elseif kind == "function" then
		return v(T)
	end
	return v
end
local function isToken(v)
	local kind = type(v)
	return kind == "string" or kind == "function"
end
local function invA(a)
	if a == nil then return 0 end
	if type(a) == "number" then return 1 - a end
	return function(T) return 1 - resolve(a, T) end
end
local OUT = Enum.EasingDirection.Out
local INOUT = Enum.EasingDirection.InOut
local QUART = Enum.EasingStyle.Quart
local BACK = Enum.EasingStyle.Back
local SINE = Enum.EasingStyle.Sine
local LINEAR = Enum.EasingStyle.Linear
local infoCache = {}
local function tweenInfo(t, style, dir, delay)
	local key = t .. "|" .. style.Value .. "|" .. dir.Value .. "|" .. delay
	local info = infoCache[key]
	if not info then
		info = TweenInfo.new(t, style, dir, 0, false, delay)
		infoCache[key] = info
	end
	return info
end
local movingTill = setmetatable({}, { __mode = "k" })
Mochi._stepped = 0
Mochi._quick = setmetatable({}, { __mode = "k" })
function Mochi._countFrames()
	if Mochi._frames then return end
	local last = os.clock()
	Mochi._frames = RunService.Heartbeat:Connect(function()
		Mochi._stepped, last = last, os.clock()
		local w = Mochi.Windows[#Mochi.Windows]
		if not w or w.Destroyed then
			Mochi._frames:Disconnect()
			Mochi._frames, Mochi._stepped = nil, 0
		end
	end)
end
local function settle(o, props)
	local till = movingTill[o]
	if not till then return end
	local quick = Mochi._quick
	if till > Mochi._stepped then
		quick[o] = TweenService:Create(o, tweenInfo(0.01, LINEAR, OUT, 0), props)
		quick[o]:Play()
	else
		movingTill[o] = nil
		if quick[o] then
			quick[o]:Cancel()
			quick[o] = nil
		end
	end
end
local function tw(o, t, props, style, dir, delay)
	if not t or t <= 0 then
		for k, v in pairs(props) do o[k] = v end
		settle(o, props)
		return nil
	end
	movingTill[o] = math.max(movingTill[o] or 0, os.clock() + t + (delay or 0))
	local tween = TweenService:Create(o, tweenInfo(t, style or QUART, dir or OUT, delay or 0), props)
	tween:Play()
	return tween
end
function Mochi._nextFrame(fn, calm)
	task.spawn(function()
		RunService.Heartbeat:Wait()
		if calm then
			for _ = 1, 3 do
				if RunService.Heartbeat:Wait() < 0.03 then break end
			end
		end
		fn()
	end)
end
local function paint(o, prop, v, t, style)
	local entry = painted[o]
	if isToken(v) then
		if not entry then
			entry = {}
			painted[o] = entry
			paintedCount = paintedCount + 1
			if paintedCount % 4000 == 0 then task.defer(prunePainted) end
		end
		entry[prop] = v
	elseif entry then
		entry[prop] = nil
	end
	local val = resolve(v)
	if t and t > 0 then
		tw(o, t, { [prop] = val }, style)
	else
		o[prop] = val
		if movingTill[o] and (typeof(val) == "Color3" or type(val) == "number") then settle(o, { [prop] = val }) end
	end
	return o
end
local THEME_TWEEN = TweenInfo.new(0.35, SINE, OUT)
function Mochi.SetTheme(self, name)
	if name == nil and type(self) == "string" then name = self end
	if not THEMES[name] then
		warn("[Mochi] SetTheme: no theme called " .. tostring(name))
		return
	end
	local changed = name ~= Mochi.Theme
	Mochi.Theme = name
	if not changed then
		for _, f in ipairs(themeListeners) do safeCall(f, name) end
		return
	end
	CUR = buildTheme(name)
	prunePainted()
	local hidden = {}
	for _, w in ipairs(Mochi.Windows) do
		for _, t in ipairs(w.Tabs) do
			if t._page and not t._page.Visible then
				for _, d in ipairs(t._page:GetDescendants()) do hidden[d] = true end
			end
		end
		if w._layers then
			for _, f in ipairs(w._layers()) do
				if not f.Visible then
					for _, d in ipairs(f:GetDescendants()) do hidden[d] = true end
				end
			end
		end
	end
	for o, props in pairs(painted) do
		local goal, n = {}, 0
		local live = not hidden[o]
		for prop, token in pairs(props) do
			local v = resolve(token)
			local kind = typeof(v)
			if kind == "number" and Mochi._faded[o] then
			elseif live and (kind == "Color3" or kind == "number") then
				goal[prop] = v
				n = n + 1
			else
				o[prop] = v
				if movingTill[o] and (kind == "Color3" or kind == "number") then settle(o, { [prop] = v }) end
			end
		end
		if n > 0 then
			movingTill[o] = math.max(movingTill[o] or 0, os.clock() + 0.35)
			TweenService:Create(o, THEME_TWEEN, goal):Play()
		end
	end
	for _, f in ipairs(themeListeners) do safeCall(f, name) end
end
local FW = Enum.FontWeight
local FONT_SETS = {
	Builder = {
		head = { "BuilderSans", FW.Bold }, s = { "BuilderSans", FW.Regular }, b = { "BuilderSans", FW.Medium }, x = { "BuilderSans", FW.Bold },
		headK = 1.406, bodyK = 1.393, headEnum = "BuilderSansBold", bodyEnum = "BuilderSansMedium",
	},
	Gotham = {
		head = { "GothamSSm", FW.Bold }, s = { "GothamSSm", FW.Regular }, b = { "GothamSSm", FW.Medium }, x = { "GothamSSm", FW.Bold },
		headK = 1.219, bodyK = 1.219, headEnum = "GothamBold", bodyEnum = "GothamMedium",
	},
	Mochi = {
		head = { "Montserrat", FW.Bold }, s = { "Montserrat", FW.Medium }, b = { "Montserrat", FW.SemiBold }, x = { "Montserrat", FW.Bold },
		headK = 1.219, bodyK = 1.219, headEnum = "GothamBold", bodyEnum = "GothamMedium",
	},
	Ubuntu = {
		head = { "Ubuntu", FW.Bold }, s = { "Ubuntu", FW.Regular }, b = { "Ubuntu", FW.Medium }, x = { "Ubuntu", FW.Bold },
		headK = 1.269, bodyK = 1.265, headEnum = "Ubuntu", bodyEnum = "Ubuntu",
	},
	Roboto = {
		head = { "Roboto", FW.Bold }, s = { "Roboto", FW.Regular }, b = { "Roboto", FW.Medium }, x = { "Roboto", FW.Bold },
		headK = 1.356, bodyK = 1.347, headEnum = "Roboto", bodyEnum = "Roboto",
	},
	Classic = {
		head = { "FredokaOne", FW.Regular }, s = { "Nunito", FW.SemiBold }, b = { "Nunito", FW.Bold }, x = { "Nunito", FW.ExtraBold },
		headK = 1.319, bodyK = 1.509, headEnum = "FredokaOne", bodyEnum = "Nunito",
	},
}
Mochi.Fonts = { "Mochi", "Builder", "Gotham", "Ubuntu", "Roboto", "Classic" }
local FONT, F_HEAD, F_BODY_S, F_BODY, F_BODY_X, HEAD_K, BODY_K
local function fontOf(spec)
	return Font.new("rbxasset://fonts/families/" .. spec[1] .. ".json", spec[2])
end
local function useFont(name)
	FONT = FONT_SETS[name] and name or "Mochi"
	Mochi.Font = FONT
	local set = FONT_SETS[FONT]
	F_HEAD, F_BODY_S, F_BODY, F_BODY_X = fontOf(set.head), fontOf(set.s), fontOf(set.b), fontOf(set.x)
	HEAD_K, BODY_K = set.headK, set.bodyK
end
useFont("Mochi")
local function fontRole(f)
	if f == F_HEAD then return "head" end
	if f == F_BODY_S then return "s" end
	if f == F_BODY then return "b" end
	if f == F_BODY_X then return "x" end
	return nil
end
local function roleFont(r)
	if r == "head" then return F_HEAD end
	if r == "s" then return F_BODY_S end
	if r == "x" then return F_BODY_X end
	return F_BODY
end
local C = Vector2.new(0.5, 0.5)
local FULL = UDim.new(1, 0)
local LEFT = Enum.TextXAlignment.Left
local TOP = Enum.TextYAlignment.Top
local conns = {}
local function track(c)
	conns[#conns + 1] = c
	return c
end
local function make(class, props)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	local parent, role = nil, props.Role
	props.Role = nil
	for k, v in pairs(props) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	if props.FontFace and (class == "TextLabel" or class == "TextButton" or class == "TextBox") then
		local r = role or fontRole(props.FontFace)
		if r then fonted[o] = { r, (props.TextSize or o.TextSize) / (r == "head" and HEAD_K or BODY_K) } end
	end
	if parent then o.Parent = parent end
	return o
end
local function frame(parent, props)
	props = props or {}
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	props.Parent = parent
	return make("Frame", props)
end
local function box(parent, color, props, alpha)
	props = props or {}
	props.BackgroundTransparency = 0
	local f = frame(parent, props)
	paint(f, "BackgroundColor3", color)
	if alpha ~= nil then paint(f, "BackgroundTransparency", invA(alpha)) end
	return f
end
local function textSize(font, size)
	if font == F_HEAD then return size * HEAD_K end
	return size * BODY_K
end
local function label(parent, props)
	local color = props.TextColor3 or "text"
	props.TextColor3 = nil
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	if props.FontFace == nil then props.FontFace = F_BODY end
	props.TextSize = props.Role == "x" and (props.TextSize or 14) * BODY_K or textSize(props.FontFace, props.TextSize or 14)
	if props.Text == nil then props.Text = "" end
	props.Parent = parent
	local o = make("TextLabel", props)
	paint(o, "TextColor3", color)
	return o
end
local function button(parent, props)
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	props.Text = props.Text or ""
	props.AutoButtonColor = false
	if props.TextSize then props.TextSize = textSize(props.FontFace or F_BODY, props.TextSize) end
	props.Parent = parent
	return make("TextButton", props)
end
local HAS = {}
HAS.path = pcall(function()
	local o = Instance.new("Path2D")
	o:SetControlPoints({ Path2DControlPoint.new(UDim2.new()), Path2DControlPoint.new(UDim2.fromScale(1, 1)) })
	o.Color3, o.Thickness, o.Transparency = Color3.new(), 1.5, 0
	o:Destroy()
end)
HAS.shadow = pcall(function()
	local o = Instance.new("UIShadow")
	o.BlurRadius, o.Offset, o.Color, o.Transparency = UDim.new(0, 8), UDim2.fromOffset(0, 4), Color3.new(), 0.5
	o:Destroy()
end)
HAS.radial = pcall(function()
	local o = Instance.new("UIGradient")
	o.Type, o.Scale, o.Offset = Enum.GradientType.Radial, 1.1, Vector2.new(0.2, -0.5)
	o:Destroy()
end)
HAS.inner = pcall(function()
	local o = Instance.new("UIStroke")
	o.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	o:Destroy()
end)
if X.identifyexecutor then
	local ok, name = pcall(X.identifyexecutor)
	if ok and tostring(name):lower():find("spellex", 1, true) then HAS.path, HAS.radial = false, false end
end
local function corner(o, r)
	local u = r
	if typeof(r) ~= "UDim" then
		r = r or 0
		local k = (Mochi.Roundness or 0.55) / 0.55
		if k ~= 1 and r > 0 then
			local s = o.Size
			local pill = (s.Y.Scale == 0 and s.Y.Offset > 0 and r * 2 >= s.Y.Offset - 1)
				or (s.X.Scale == 0 and s.X.Offset > 0 and r * 2 >= s.X.Offset - 1)
			if not pill then r = math.floor(r * k + 0.5) end
		end
		u = UDim.new(0, r)
	end
	return make("UICorner", { CornerRadius = u, Parent = o })
end
local function stroke(o, color, alpha, thickness)
	local s = make("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
	if HAS.inner then s.BorderStrokePosition = Enum.BorderStrokePosition.Inner end
	s.Parent = o
	paint(s, "Color", color)
	paint(s, "Transparency", invA(alpha or 1))
	return s
end
local function gradient(o, a, b, rot)
	local g = make("UIGradient", { Rotation = rot or 0, Parent = o })
	paint(g, "Color", function(T) return ColorSequence.new(resolve(a, T), resolve(b, T)) end)
	return g
end
local function blend(o, a, b, rot)
	local function base(T)
		local x, y = resolve(a, T), resolve(b, T)
		return Color3.new(math.max(x.R, y.R), math.max(x.G, y.G), math.max(x.B, y.B))
	end
	local function part(c, B)
		return Color3.new(B.R > 0 and c.R / B.R or 1, B.G > 0 and c.G / B.G or 1, B.B > 0 and c.B / B.B or 1)
	end
	paint(o, "BackgroundColor3", base)
	return gradient(o, function(T) return part(resolve(a, T), base(T)) end, function(T) return part(resolve(b, T), base(T)) end, rot)
end
local function sheen(o, color, light)
	return blend(o, function(T) return mix(WHITE, light or 0.22, resolve(color, T)) end, color, 90)
end
local function anim(dur, fn, style, dir, delay)
	local h = { stopped = false }
	task.spawn(function()
		if delay and delay > 0 then task.wait(delay) end
		if h.stopped then return end
		local start = os.clock()
		while not h.stopped do
			local p = math.clamp((os.clock() - start) / dur, 0, 1)
			fn(TweenService:GetValue(p, style or QUART, dir or OUT))
			if p >= 1 then break end
			RunService.RenderStepped:Wait()
		end
	end)
	return h
end
local seqTokens = setmetatable({}, { __mode = "k" })
local function seq(o, steps, key)
	key = key or "main"
	local slot = seqTokens[o]
	if not slot then
		slot = {}
		seqTokens[o] = slot
	end
	local token = {}
	slot[key] = token
	task.spawn(function()
		for _, s in ipairs(steps) do
			if slot[key] ~= token then return end
			if next(s[2]) ~= nil then tw(o, s[1], s[2], s[3] or SINE, s[4] or INOUT) end
			task.wait(s[1])
		end
		if slot[key] == token then slot[key] = nil end
	end)
end
local function capture(root, includeRoot, into, back)
	local list = into or {}
	local function add(o)
		if o:IsA("GuiObject") then
			list[#list + 1] = { o, "BackgroundTransparency", o.BackgroundTransparency }
			if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
				list[#list + 1] = { o, "TextTransparency", o.TextTransparency }
			elseif o:IsA("ImageLabel") or o:IsA("ImageButton") or o:IsA("ViewportFrame") then
				list[#list + 1] = { o, "ImageTransparency", o.ImageTransparency }
			end
			if o:IsA("CanvasGroup") then list[#list + 1] = { o, "GroupTransparency", o.GroupTransparency } end
		elseif o:IsA("UIStroke") or o.ClassName == "UIShadow" then
			list[#list + 1] = { o, "Transparency", o.Transparency }
		elseif o.ClassName == "Path2D" and o.Visible then
			list[#list + 1] = { o, "Color3", 0, o.Color3, resolve(back or "pop") }
		end
	end
	if includeRoot ~= false then add(root) end
	if not into then
		for _, d in ipairs(root:GetDescendants()) do add(d) end
	end
	return list
end
local function lineColor(e, a)
	local entry = painted[e[1]]
	local token = entry and entry.Color3
	return e[5]:Lerp(token ~= nil and resolve(token) or e[4], a)
end
Mochi._faded = setmetatable({}, { __mode = "k" })
local function retheme(list)
	for _, e in ipairs(list) do
		local token = not e[4] and painted[e[1]] and painted[e[1]][e[2]]
		if token then e[3] = resolve(token) end
	end
end
local function applyAlpha(list, a)
	retheme(list)
	for _, e in ipairs(list) do
		Mochi._faded[e[1]] = a <= 0 or nil
		if e[4] then
			e[1].Visible = a > 0
			e[1].Color3 = lineColor(e, a)
		elseif e[3] < 1 then
			e[1][e[2]] = 1 - (1 - e[3]) * a
		end
	end
end
local function fadeTo(list, a, t, style, delay)
	local goals = {}
	retheme(list)
	list.tok = (list.tok or 0) + 1
	local my = list.tok
	for _, e in ipairs(list) do
		Mochi._faded[e[1]] = a <= 0 or nil
		if e[3] < 1 or movingTill[e[1]] then
			local g = goals[e[1]]
			if not g then
				g = {}
				goals[e[1]] = g
			end
			g[e[2]] = e[4] and lineColor(e, a) or 1 - (1 - e[3]) * a
			if e[4] and a > 0 then e[1].Visible = true end
		end
	end
	for o, g in pairs(goals) do
		if o.Parent then tw(o, t, g, style or QUART, OUT, delay) end
	end
	if a <= 0 then
		task.delay((delay or 0) + t * 0.45, function()
			if list.tok ~= my then return end
			for _, e in ipairs(list) do
				if e[4] then e[1].Visible = false end
			end
		end)
	end
end
local function loopTween(o, half, props)
	local t = TweenService:Create(o, TweenInfo.new(half, SINE, INOUT, -1, true), props)
	t:Play()
	return t
end
local function radialAlphas(n, maxA)
	local O = {}
	for j = 1, n do O[j] = maxA * (1 - (j - 0.5) / n) end
	O[n + 1] = 0
	local a = {}
	for j = 1, n do a[j] = 1 - (1 - O[j]) / (1 - O[j + 1]) end
	return a
end
local function softShadow(parent, radius, grow, offY, alpha, layers, color)
	layers = layers or 4
	local spread = grow * layers / 2
	local n = math.max(4, math.ceil(spread / 3))
	local step = spread * 2 / n
	local maxA = 1 - (1 - alpha) ^ layers
	local alphas = radialAlphas(n, maxA)
	local list = {}
	for i = 1, n do
		local g = i * step
		local a = alphas[i]
		local f = box(parent, color or "shadow", {
			AnchorPoint = C,
			Position = UDim2.new(0.5, 0, 0.5, offY),
			Size = UDim2.new(1, g, 1, g),
		}, function(T)
			if color then return a end
			return T.shadowA * a
		end)
		local r = corner(f, radius)
		r.CornerRadius = UDim.new(0, r.CornerRadius.Offset + g / 2)
		list[#list + 1] = f
	end
	return list
end
function HAS.light(parent, radius, T)
	local f = box(parent, T and T.glow or "glow", { Name = "Light", Size = UDim2.fromScale(1, 1) })
	corner(f, radius)
	local g = make("UIGradient", { Parent = f })
	if HAS.radial then
		g.Type, g.Offset, g.Scale = Enum.GradientType.Radial, Vector2.new(0.28, -0.5), 1.1
	else
		g.Rotation = -40
	end
	local function kp(t, a) return NumberSequenceKeypoint.new(t, 1 - a) end
	paint(g, "Transparency", function(cur)
		local a = (T or cur).glowA
		if HAS.radial then return NumberSequence.new({ kp(0, a * 0.9), kp(0.55, a * 0.32), kp(1, 0) }) end
		return NumberSequence.new({ kp(0, 0), kp(0.5, 0), kp(1, a * 0.75) })
	end)
	return f
end
HAS.blurs = setmetatable({}, { __mode = "k" })
function HAS.blur(o, blur, by)
	if not HAS.blurs[by] then
		HAS.blurs[by] = setmetatable({}, { __mode = "k" })
		by:GetPropertyChangedSignal("Scale"):Connect(function()
			for x, r in pairs(HAS.blurs[by] or {}) do x.BlurRadius = UDim.new(0, r * by.Scale) end
		end)
	end
	HAS.blurs[by][o] = blur
	o.BlurRadius = UDim.new(0, blur * by.Scale)
end
local function dropShadow(card, holder, radius, blur, offY, k, by)
	k = k or 1
	local function alpha(T) return T.shadowA * k end
	if HAS.shadow then
		local o = make("UIShadow", { BlurRadius = UDim.new(0, blur), Offset = UDim2.fromOffset(0, offY), Parent = card })
		paint(o, "Color", "shadow")
		paint(o, "Transparency", invA(alpha))
		if by then HAS.blur(o, blur, by) end
		return { o }
	end
	return softShadow(holder, radius, blur * 1.5, offY, 0.8 * k, 1)
end
local function legacyFont(name, fallback)
	local ok, v = pcall(function() return Enum.Font[name] end)
	if ok and v then return v end
	return fallback
end
local measureCache, measureCount = {}, 0
local function measure(text, font, size, width)
	width = width or 10000
	local key = text .. "|" .. font.Family .. "|" .. tostring(font.Weight) .. "|" .. size .. "|" .. width
	local hit = measureCache[key]
	if hit then return hit end
	measureCount = measureCount + 1
	if measureCount > 3000 then
		measureCache, measureCount = {}, 1
	end
	local set = FONT_SETS[FONT]
	local enum, k = legacyFont(set.bodyEnum, Enum.Font.GothamMedium), 1
	if font == F_HEAD then
		enum = legacyFont(set.headEnum, Enum.Font.GothamBold)
	elseif font.Weight == Enum.FontWeight.ExtraBold then
		k = 1.09
	elseif font.Weight == Enum.FontWeight.Bold then
		k = 1.05
	elseif font.Weight == Enum.FontWeight.SemiBold then
		k = 1.02
	end
	local real = textSize(font, size)
	local ok, v = pcall(function()
		return TextService:GetTextSize(text, math.ceil(real), enum, Vector2.new(width / k, 10000))
	end)
	if not ok then v = Vector2.new(#text * real * 0.6, real * 1.3) end
	v = Vector2.new(math.ceil(v.X * k), v.Y)
	measureCache[key] = v
	return v
end
local fontListeners = {}
function Mochi.SetFont(self, name)
	if name == nil and type(self) == "string" then name = self end
	if not FONT_SETS[name] then
		warn("[Mochi] SetFont: no font set called " .. tostring(name))
		return
	end
	useFont(name)
	for o, e in pairs(fonted) do
		if o.Parent == nil then
			fonted[o] = nil
		else
			o.FontFace = roleFont(e[1])
			o.TextSize = e[2] * (e[1] == "head" and HEAD_K or BODY_K)
		end
	end
	for _, f in ipairs(fontListeners) do pcall(f, name) end
end
local function textBlock(text, font, size, width, lh)
	local single = measure("Ag", font, size).Y
	local b = measure(text, font, size, width)
	local lines = math.max(1, math.floor(b.Y / single + 0.5))
	return lines, math.ceil(lines * single * (lh or 1)) + 2, b.X
end
local function textColumn(parent, x, y, width, onHeight)
	local room = frame(parent, { Name = "TextRoom", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, 2000) })
	local col = frame(room, { Name = "Text", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = col })
	local last = nil
	local function run()
		local a = col.AbsoluteSize
		if a.X <= 0 or a.Y <= 0 then return end
		local h = math.floor(a.Y * width / a.X + 0.5)
		if last and math.abs(h - last) < 2 then return end
		last = h
		onHeight(h)
	end
	col:GetPropertyChangedSignal("AbsoluteSize"):Connect(run)
	local n = 0
	return room, function(props)
		n = n + 1
		props.Size = UDim2.new(1, 0, 0, 0)
		props.AutomaticSize = Enum.AutomaticSize.Y
		props.TextWrapped = true
		props.LayoutOrder = n
		return label(col, props)
	end, run
end
local function fileRead(path)
	if not (X.isfile and X.readfile) then return nil end
	local ok, res = pcall(function()
		if X.isfile(path) then return X.readfile(path) end
		return nil
	end)
	if ok and type(res) == "string" then return res end
	return nil
end
local function fileWrite(path, data)
	if not X.writefile then return false end
	return (pcall(function()
		local dir = path:match("^(.*)/[^/]+$")
		if dir and X.makefolder then
			local at = ""
			for part in string.gmatch(dir, "[^/]+") do
				at = at == "" and part or (at .. "/" .. part)
				if not (X.isfolder and X.isfolder(at)) then X.makefolder(at) end
			end
		end
		X.writefile(path, data)
	end))
end
local function fileDelete(path)
	pcall(function()
		if X.isfile and X.isfile(path) then
			if X.delfile then X.delfile(path) elseif X.writefile then X.writefile(path, "") end
		end
	end)
end
do
	local folder = ({
		[10776692342] = "SnipeForAnimals", [3825332406] = "ElementalDungeons", [7660436108] = "AnimeCrusadersX",
		[994732206] = "BloxFruits", [10773149360] = "HalfPunch", [10563114921] = "StealAnEgg",
		[5750914919] = "Fisch", [10774764208] = "AnimePixelLegends", [4778845442] = "ToiletTowerDefense",
		[10774649708] = "ChopTreeGrowEgg", [10774046818] = "OperationZDay", [10773435967] = "ShinobiOrigins",
		[10066492989] = "Eleons", [3647333358] = "Evade", [7709344486] = "StealABrainrot",
		[66654135] = "MurderMystery2", [10775400864] = "NativeSoutherner",
	})[game.GameId]
	local file = folder and "MochiHub/" .. folder .. "/language.txt"
	if file and X.isfile then
		local ok, there = pcall(X.isfile, file)
		if ok and there == false or ok and there and fileRead(file) == "" then fileWrite(file, "English") end
	end
end
local function clip(text)
	if not X.setclipboard then return false end
	return (pcall(X.setclipboard, text))
end
local function draw(holder, bx, px, shapes, color, alpha)
	alpha = alpha or 1
	local ox, oy, W, H = bx[1], bx[2], bx[3], bx[4]
	local parts = {}
	local function P(x, y)
		return UDim2.fromScale((x - ox) / W, (y - oy) / H)
	end
	local function S(w, h)
		return UDim2.fromScale(w / W, h / H)
	end
	local function thick(w)
		return math.max(w * px, 1.4)
	end
	local function solid(props, radius)
		props.BackgroundTransparency = 0
		local f = frame(holder, props)
		paint(f, "BackgroundColor3", color)
		paint(f, "BackgroundTransparency", invA(alpha))
		if radius then corner(f, radius) end
		parts[#parts + 1] = { f, "BackgroundColor3", "BackgroundTransparency" }
		return f
	end
	local function outline(props, radius, sw)
		local f = frame(holder, props)
		corner(f, radius)
		local s = stroke(f, color, alpha, sw)
		parts[#parts + 1] = { s, "Color", "Transparency" }
		return f
	end
	local function seg(x1, y1, x2, y2, w)
		local dx, dy = x2 - x1, y2 - y1
		local len = math.sqrt(dx * dx + dy * dy)
		solid({
			AnchorPoint = C,
			Position = P((x1 + x2) / 2, (y1 + y2) / 2),
			Size = S(len + w, w),
			Rotation = math.deg(math.atan2(dy, dx)),
		}, FULL)
	end
	for _, s in ipairs(shapes) do
		local k = s[1]
		if k == "line" then
			seg(s[2], s[3], s[4], s[5], thick(s[6]) / px)
		elseif k == "edge" then
			seg(s[2], s[3], s[4], s[5], 1 / px)
		elseif k == "dot" then
			solid({ AnchorPoint = C, Position = P(s[2], s[3]), Size = S(s[4] * 2, s[5] * 2) }, FULL)
		elseif k == "ring" then
			local sw = thick(s[5]) / px
			local d = math.max(s[4] * 2 - sw, 0.1)
			outline({ AnchorPoint = C, Position = P(s[2], s[3]), Size = S(d, d) }, FULL, thick(s[5]))
		elseif k == "rect" then
			local x, y, w, h, r, rot = s[2], s[3], s[4], s[5], s[6], s[7]
			local rad = nil
			if r == "full" then
				rad = FULL
			elseif r and r > 0 then
				rad = UDim.new(0, r * px)
			end
			solid({ AnchorPoint = C, Position = P(x + w / 2, y + h / 2), Size = S(w, h), Rotation = rot or 0 }, rad)
		elseif k == "box" then
			local x, y, w, h, r, sw0, rot = s[2], s[3], s[4], s[5], s[6], s[7], s[8]
			local sw = thick(sw0) / px
			outline({
				AnchorPoint = C,
				Position = P(x + w / 2, y + h / 2),
				Size = S(w - sw, h - sw),
				Rotation = rot or 0,
			}, UDim.new(0, math.max(r - sw / 2, 0) * px), thick(sw0))
		elseif k == "span" then
			solid({ Position = P(s[2], s[3]), Size = S(s[4], s[5]) }, nil)
		end
	end
	return parts
end
local Icon, iconShapes
local ICON_NAMES = {}
do
local ICONS = {
	minus = [[<path d="M5 12h14"/>]],
	square = [[<rect width="13" height="13" x="5.5" y="5.5" rx="2.5"/>]],
	x = [[<path d="M18 6 6 18"/><path d="m6 6 12 12"/>]],
	["chevron-right"] = [[<path d="m9 18 6-6-6-6"/>]],
	["chevron-down"] = [[<path d="m6 9 6 6 6-6"/>]],
	click = [[<path d="M6.5 0.6 7.7 4.1"/><path d="M0.6 6.5 4.1 7.7"/><path d="M1.6 1.6 4.1 4.1"/>]],
	check = [[<path d="M20 6 9 17l-5-5"/>]],
	search = [[<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>]],
	["panel-left"] = [[<rect width="18" height="18" x="3" y="3" rx="3"/><path d="M9 3v18"/>]],
	wind = [[<path d="M17.7 7.7a2.5 2.5 0 1 1 1.8 4.3H2"/><path d="M9.6 4.6A2 2 0 1 1 11 8H2"/><path d="M12.6 19.4A2 2 0 1 0 14 16H2"/>]],
	["arrow-up"] = [[<path d="m5 12 7-7 7 7"/><path d="M12 19V5"/>]],
	refresh = [[<path d="M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8"/><path d="M21 3v5h-5"/><path d="M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16"/><path d="M8 16H3v5"/>]],
	activity = [[<path d="M22 12h-4l-3 9L9 3l-3 9H2"/>]],
	type = [[<path d="M4 7V4h16v3"/><path d="M9 20h6"/><path d="M12 4v16"/>]],
}
local LINE_W = { wind = 2.4, activity = 2.4, ["arrow-up"] = 2.5, refresh = 2.4, type = 2.5, check = 2.5, ["chevron-right"] = 2.4, ["chevron-down"] = 2.4 }
local ICONS_SOLID = {
	alert = "M236.8,188.09,149.35,36.22h0a24.76,24.76,0,0,0-42.7,0L19.2,188.09a23.51,23.51,0,0,0,0,23.72A24.35,24.35,0,0,0,40.55,224h174.9a24.35,24.35,0,0,0,21.33-12.19A23.51,23.51,0,0,0,236.8,188.09ZM120,104a8,8,0,0,1,16,0v40a8,8,0,0,1-16,0Zm8,88a12,12,0,1,1,12-12A12,12,0,0,1,128,192Z",
	bell = "M221.8,175.94C216.25,166.38,208,139.33,208,104a80,80,0,1,0-160,0c0,35.34-8.26,62.38-13.81,71.94A16,16,0,0,0,48,200H88.81a40,40,0,0,0,78.38,0H208a16,16,0,0,0,13.8-24.06ZM128,216a24,24,0,0,1-22.62-16h45.24A24,24,0,0,1,128,216Z",
	["check-circle"] = "M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm45.66,85.66-56,56a8,8,0,0,1-11.32,0l-24-24a8,8,0,0,1,11.32-11.32L112,148.69l50.34-50.35a8,8,0,0,1,11.32,11.32Z",
	circle = "M232,128A104,104,0,1,1,128,24,104.13,104.13,0,0,1,232,128Z",
	clock = "M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm56,112H128a8,8,0,0,1-8-8V72a8,8,0,0,1,16,0v48h48a8,8,0,0,1,0,16Z",
	coins = "M184,89.57V84c0-25.08-37.83-44-88-44S8,58.92,8,84v40c0,20.89,26.25,37.49,64,42.46V172c0,25.08,37.83,44,88,44s88-18.92,88-44V132C248,111.3,222.58,94.68,184,89.57ZM56,146.87C36.41,141.4,24,132.39,24,124V109.93c8.16,5.78,19.09,10.44,32,13.57Zm80-23.37c12.91-3.13,23.84-7.79,32-13.57V124c0,8.39-12.41,17.4-32,22.87Zm-16,71.37C100.41,189.4,88,180.39,88,172v-4.17c2.63.1,5.29.17,8,.17,3.88,0,7.67-.13,11.39-.35A121.92,121.92,0,0,0,120,171.41Zm0-44.62A163,163,0,0,1,96,152a163,163,0,0,1-24-1.75V126.46A183.74,183.74,0,0,0,96,128a183.74,183.74,0,0,0,24-1.54Zm64,48a165.45,165.45,0,0,1-48,0V174.4a179.48,179.48,0,0,0,24,1.6,183.74,183.74,0,0,0,24-1.54ZM232,172c0,8.39-12.41,17.4-32,22.87V171.5c12.91-3.13,23.84-7.79,32-13.57Z",
	contrast = "M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24ZM40,128a88.1,88.1,0,0,1,88-88V216A88.1,88.1,0,0,1,40,128Z",
	discord = "M492.5 69.8c-.2-.3-.4-.6-.8-.7-38.1-17.5-78.4-30-119.7-37.1-.4-.1-.8 0-1.1 .1s-.6 .4-.8 .8c-5.5 9.9-10.5 20.2-14.9 30.6-44.6-6.8-89.9-6.8-134.4 0-4.5-10.5-9.5-20.7-15.1-30.6-.2-.3-.5-.6-.8-.8s-.7-.2-1.1-.2c-41.3 7.1-81.6 19.6-119.7 37.1-.3 .1-.6 .4-.8 .7-76.2 113.8-97.1 224.9-86.9 334.5 0 .3 .1 .5 .2 .8s.3 .4 .5 .6c44.4 32.9 94 58 146.8 74.2 .4 .1 .8 .1 1.1 0s.7-.4 .9-.7c11.3-15.4 21.4-31.8 30-48.8 .1-.2 .2-.5 .2-.8s0-.5-.1-.8-.2-.5-.4-.6-.4-.3-.7-.4c-15.8-6.1-31.2-13.4-45.9-21.9-.3-.2-.5-.4-.7-.6s-.3-.6-.3-.9 0-.6 .2-.9 .3-.5 .6-.7c3.1-2.3 6.2-4.7 9.1-7.1 .3-.2 .6-.4 .9-.4s.7 0 1 .1c96.2 43.9 200.4 43.9 295.5 0 .3-.1 .7-.2 1-.2s.7 .2 .9 .4c2.9 2.4 6 4.9 9.1 7.2 .2 .2 .4 .4 .6 .7s.2 .6 .2 .9-.1 .6-.3 .9-.4 .5-.6 .6c-14.7 8.6-30 15.9-45.9 21.8-.2 .1-.5 .2-.7 .4s-.3 .4-.4 .7-.1 .5-.1 .8 .1 .5 .2 .8c8.8 17 18.8 33.3 30 48.8 .2 .3 .6 .6 .9 .7s.8 .1 1.1 0c52.9-16.2 102.6-41.3 147.1-74.2 .2-.2 .4-.4 .5-.6s.2-.5 .2-.8c12.3-126.8-20.5-236.9-86.9-334.5zm-302 267.7c-29 0-52.8-26.6-52.8-59.2s23.4-59.2 52.8-59.2c29.7 0 53.3 26.8 52.8 59.2 0 32.7-23.4 59.2-52.8 59.2zm195.4 0c-29 0-52.8-26.6-52.8-59.2s23.4-59.2 52.8-59.2c29.7 0 53.3 26.8 52.8 59.2 0 32.7-23.2 59.2-52.8 59.2z",
	eye = "M247.31,124.76c-.35-.79-8.82-19.58-27.65-38.41C194.57,61.26,162.88,48,128,48S61.43,61.26,36.34,86.35C17.51,105.18,9,124,8.69,124.76a8,8,0,0,0,0,6.5c.35.79,8.82,19.57,27.65,38.4C61.43,194.74,93.12,208,128,208s66.57-13.26,91.66-38.34c18.83-18.83,27.3-37.61,27.65-38.4A8,8,0,0,0,247.31,124.76ZM128,168a40,40,0,1,1,40-40A40,40,0,0,1,128,168Z",
	fish = "M168,76a12,12,0,1,1-12-12A12,12,0,0,1,168,76Zm42,79.08c-15.08,20.84-37.53,34.88-66.7,41.74-20.08,4.72-43.54,6-70.12,3.93q2.4,17.82,6.72,37.54a8,8,0,0,1-6.1,9.52,7.81,7.81,0,0,1-1.72.19,8,8,0,0,1-7.81-6.29q-4.89-22.36-7.41-42.62-20.22-2.51-42.58-7.41a8,8,0,0,1,3.43-15.63q19.7,4.32,37.5,6.73c-2.09-26.56-.78-50,3.93-70.06C66,83.55,80.05,61.1,100.88,46,115,35.76,140.14,23.64,179.27,24c21.19.21,40.83,4.33,43.81,6.08a8,8,0,0,1,2.83,2.83c1.75,3,5.87,22.59,6.08,43.78C232.21,98.31,228.57,129.44,210,155.08Zm2.43-111.52a175.75,175.75,0,0,0-39.22-3.51c-24.34.64-44.71,6.49-60.76,17.39a96,96,0,0,0,86.09,86.1c10.91-16,16.76-36.42,17.4-60.76A175.82,175.82,0,0,0,212.44,43.56Z",
	flag = "M232,56V176a8,8,0,0,1-2.76,6c-15.28,13.23-29.89,18-43.82,18-18.91,0-36.57-8.74-53-16.85C105.87,170,82.79,158.61,56,179.77V224a8,8,0,0,1-16,0V56a8,8,0,0,1,2.77-6h0c36-31.18,68.31-15.21,96.79-1.12C167,62.46,190.79,74.2,218.76,50A8,8,0,0,1,232,56Z",
	folder = "M216,72H131.31L104,44.69A15.88,15.88,0,0,0,92.69,40H40A16,16,0,0,0,24,56V200.62A15.41,15.41,0,0,0,39.39,216h177.5A15.13,15.13,0,0,0,232,200.89V88A16,16,0,0,0,216,72ZM40,56H92.69l16,16H40Z",
	gauge = "M240,152v24a16,16,0,0,1-16,16H115.93a4,4,0,0,1-3.24-6.35L174.27,101a8.21,8.21,0,0,0-1.37-11.3,8,8,0,0,0-11.37,1.61l-72,99.06A4,4,0,0,1,86.25,192H32a16,16,0,0,1-16-16V153.13c0-1.79,0-3.57.13-5.33a4,4,0,0,1,4-3.8H48a8,8,0,0,0,8-8.53A8.17,8.17,0,0,0,47.73,128H23.92a4,4,0,0,1-3.87-5c12-43.84,49.66-77.13,95.52-82.28a4,4,0,0,1,4.43,4V72a8,8,0,0,0,8.53,8A8.17,8.17,0,0,0,136,71.73V44.67a4,4,0,0,1,4.43-4A112.18,112.18,0,0,1,236.23,123a4,4,0,0,1-3.88,5H208.27a8.17,8.17,0,0,0-8.25,7.47,8,8,0,0,0,8,8.53h27.92a4,4,0,0,1,4,3.86C240,149.23,240,150.61,240,152Z",
	ghost = "M128,24a96.11,96.11,0,0,0-96,96v96a8,8,0,0,0,13.07,6.19l24.26-19.85L93.6,222.19a8,8,0,0,0,10.13,0L128,202.34l24.27,19.85a8,8,0,0,0,10.13,0l24.27-19.85,24.26,19.85A8,8,0,0,0,224,216V120A96.11,96.11,0,0,0,128,24ZM100,128a12,12,0,1,1,12-12A12,12,0,0,1,100,128Zm56,0a12,12,0,1,1,12-12A12,12,0,0,1,156,128Z",
	gift = "M216,72H180.92c.39-.33.79-.65,1.17-1A29.53,29.53,0,0,0,192,49.57,32.62,32.62,0,0,0,158.44,16,29.53,29.53,0,0,0,137,25.91a54.94,54.94,0,0,0-9,14.48,54.94,54.94,0,0,0-9-14.48A29.53,29.53,0,0,0,97.56,16,32.62,32.62,0,0,0,64,49.57,29.53,29.53,0,0,0,73.91,71c.38.33.78.65,1.17,1H40A16,16,0,0,0,24,88v32a16,16,0,0,0,16,16v64a16,16,0,0,0,16,16h60a4,4,0,0,0,4-4V120H40V88h80v32h16V88h80v32H136v92a4,4,0,0,0,4,4h60a16,16,0,0,0,16-16V136a16,16,0,0,0,16-16V88A16,16,0,0,0,216,72ZM84.51,59a13.69,13.69,0,0,1-4.5-10A16.62,16.62,0,0,1,96.59,32h.49a13.69,13.69,0,0,1,10,4.5c8.39,9.48,11.35,25.2,12.39,34.92C109.71,70.39,94,67.43,84.51,59Zm87,0c-9.49,8.4-25.24,11.36-35,12.4C137.7,60.89,141,45.5,149,36.51a13.69,13.69,0,0,1,10-4.5h.49A16.62,16.62,0,0,1,176,49.08,13.69,13.69,0,0,1,171.49,59Z",
	home = "M224,120v96a8,8,0,0,1-8,8H160a8,8,0,0,1-8-8V164a4,4,0,0,0-4-4H108a4,4,0,0,0-4,4v52a8,8,0,0,1-8,8H40a8,8,0,0,1-8-8V120a16,16,0,0,1,4.69-11.31l80-80a16,16,0,0,1,22.62,0l80,80A16,16,0,0,1,224,120Z",
	hourglass = "M200,75.64V40a16,16,0,0,0-16-16H72A16,16,0,0,0,56,40V76a16.08,16.08,0,0,0,6.41,12.8L114.67,128,62.4,167.2A16.07,16.07,0,0,0,56,180v36a16,16,0,0,0,16,16H184a16,16,0,0,0,16-16V180.36a16,16,0,0,0-6.36-12.77L141.26,128l52.38-39.59A16.05,16.05,0,0,0,200,75.64Z",
	info = "M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm-4,48a12,12,0,1,1-12,12A12,12,0,0,1,124,72Zm12,112a16,16,0,0,1-16-16V128a8,8,0,0,1,0-16,16,16,0,0,1,16,16v40a8,8,0,0,1,0,16Z",
	key = "M216.57,39.43A80,80,0,0,0,83.91,120.78L28.69,176A15.86,15.86,0,0,0,24,187.31V216a16,16,0,0,0,16,16H72a8,8,0,0,0,8-8V208H96a8,8,0,0,0,8-8V184h16a8,8,0,0,0,5.66-2.34l9.56-9.57A79.73,79.73,0,0,0,160,176h.1A80,80,0,0,0,216.57,39.43ZM180,92a16,16,0,1,1,16-16A16,16,0,0,1,180,92Z",
	keyboard = "M224,48H32A16,16,0,0,0,16,64V192a16,16,0,0,0,16,16H224a16,16,0,0,0,16-16V64A16,16,0,0,0,224,48ZM64,168H48a8,8,0,0,1,0-16H64a8,8,0,0,1,0,16Zm96,0H96a8,8,0,0,1,0-16h64a8,8,0,0,1,0,16Zm48,0H192a8,8,0,0,1,0-16h16a8,8,0,0,1,0,16Zm0-32H48a8,8,0,0,1,0-16H208a8,8,0,0,1,0,16Zm0-32H48a8,8,0,0,1,0-16H208a8,8,0,0,1,0,16Z",
	layers = "M220,169.09l-92,53.65L36,169.09A8,8,0,0,0,28,182.91l96,56a8,8,0,0,0,8.06,0l96-56A8,8,0,1,0,220,169.09Z M220,121.09l-92,53.65L36,121.09A8,8,0,0,0,28,134.91l96,56a8,8,0,0,0,8.06,0l96-56A8,8,0,1,0,220,121.09Z M28,86.91l96,56a8,8,0,0,0,8.06,0l96-56a8,8,0,0,0,0-13.82l-96-56a8,8,0,0,0-8.06,0l-96,56a8,8,0,0,0,0,13.82Z",
	lock = "M208,80H176V56a48,48,0,0,0-96,0V80H48A16,16,0,0,0,32,96V208a16,16,0,0,0,16,16H208a16,16,0,0,0,16-16V96A16,16,0,0,0,208,80Zm-80,84a12,12,0,1,1,12-12A12,12,0,0,1,128,164Zm32-84H96V56a32,32,0,0,1,64,0Z",
	["map-pin"] = "M128,16a88.1,88.1,0,0,0-88,88c0,75.3,80,132.17,83.41,134.55a8,8,0,0,0,9.18,0C136,236.17,216,179.3,216,104A88.1,88.1,0,0,0,128,16Zm0,56a32,32,0,1,1-32,32A32,32,0,0,1,128,72Z",
	message = "@M21.5 14.5a3 3 0 0 1-3 3H8l-4.2 3.6a.8.8 0 0 1-1.3-.6V5.5a3 3 0 0 1 3-3h13a3 3 0 0 1 3 3z",
	mountain = "M254.88,195.92l-54.56-92.08A15.87,15.87,0,0,0,186.55,96h0a15.85,15.85,0,0,0-13.76,7.84l-15.64,26.39a4,4,0,0,0,0,4.07l26.8,45.47a8.13,8.13,0,0,1-1.89,10.55,8,8,0,0,1-11.8-2.26L101.79,71.88a16,16,0,0,0-27.58,0L1.11,195.94a8,8,0,0,0,1,9.52A8.23,8.23,0,0,0,8.23,208H247.77a8.29,8.29,0,0,0,6.09-2.55A8,8,0,0,0,254.88,195.92ZM64.43,120,88,80l23.57,40ZM140,52a24,24,0,1,1,24,24A24,24,0,0,1,140,52Z",
	palette = "M200.77,53.89A103.27,103.27,0,0,0,128,24h-1.07A104,104,0,0,0,24,128c0,43,26.58,79.06,69.36,94.17A32,32,0,0,0,136,192a16,16,0,0,1,16-16h46.21a31.81,31.81,0,0,0,31.2-24.88,104.43,104.43,0,0,0,2.59-24A103.28,103.28,0,0,0,200.77,53.89ZM84,168a12,12,0,1,1,12-12A12,12,0,0,1,84,168Zm0-56a12,12,0,1,1,12-12A12,12,0,0,1,84,112Zm44-24a12,12,0,1,1,12-12A12,12,0,0,1,128,88Zm44,24a12,12,0,1,1,12-12A12,12,0,0,1,172,112Z",
	plane = "M215.52,197.26a8,8,0,0,1-1.86,8.39l-24,24A8,8,0,0,1,184,232a7.09,7.09,0,0,1-.79,0,8,8,0,0,1-5.87-3.52l-44.07-66.12L112,183.59V208a8,8,0,0,1-2.34,5.65s-14,14.06-15.88,15.88A7.91,7.91,0,0,1,91,231.41a8,8,0,0,1-10.41-4.35l-.06-.15-14.7-36.76L29,175.42a8,8,0,0,1-2.69-13.08l16-16A8,8,0,0,1,48,144H72.4l21.27-21.27L27.56,78.65a8,8,0,0,1-1.22-12.32l24-24a8,8,0,0,1,8.39-1.86l85.94,31.25L176.2,40.19a28,28,0,0,1,39.6,39.6l-31.53,31.53Z",
	pointer = "M220.49,207.8,207.8,220.49a12,12,0,0,1-17,0l-56.57-56.57L115,214.08l-.13.33A15.84,15.84,0,0,1,100.26,224l-.78,0a15.82,15.82,0,0,1-14.41-11L32.8,52.92A15.95,15.95,0,0,1,52.92,32.8L213,85.07a16,16,0,0,1,1.41,29.8l-.33.13-50.16,19.27,56.57,56.56A12,12,0,0,1,220.49,207.8Z",
	save = "M208,32H83.31A15.86,15.86,0,0,0,72,36.69L36.69,72A15.86,15.86,0,0,0,32,83.31V208a16,16,0,0,0,16,16H208a16,16,0,0,0,16-16V48A16,16,0,0,0,208,32ZM128,184a32,32,0,1,1,32-32A32,32,0,0,1,128,184ZM172,80a4,4,0,0,1-4,4H88a4,4,0,0,1-4-4V48h88Z",
	scroll = "M220.8,169.6A8,8,0,0,0,216,168h-8V64a32,32,0,0,0-32-32H40A32,32,0,0,0,8,64C8,77.61,18.05,85.54,19.2,86.4h0A7.89,7.89,0,0,0,24,88a8,8,0,0,0,4.87-14.33h0C28.83,73.62,24,69.74,24,64a16,16,0,0,1,32,0V192a32,32,0,0,0,32,32H200a32,32,0,0,0,32-32C232,178.39,222,170.46,220.8,169.6ZM104,96h64a8,8,0,0,1,0,16H104a8,8,0,0,1,0-16Zm-8,40a8,8,0,0,1,8-8h64a8,8,0,0,1,0,16H104A8,8,0,0,1,96,136Zm104,72H107.71A31.82,31.82,0,0,0,112,192a26.92,26.92,0,0,0-1.21-8h102a12.58,12.58,0,0,1,3.23,8A16,16,0,0,1,200,208Z",
	settings = "M237.94,107.21a8,8,0,0,0-3.89-5.4l-29.83-17-.12-33.62a8,8,0,0,0-2.83-6.08,111.91,111.91,0,0,0-36.72-20.67,8,8,0,0,0-6.46.59L128,41.85,97.88,25a8,8,0,0,0-6.47-.6A111.92,111.92,0,0,0,54.73,45.15a8,8,0,0,0-2.83,6.07l-.15,33.65-29.83,17a8,8,0,0,0-3.89,5.4,106.47,106.47,0,0,0,0,41.56,8,8,0,0,0,3.89,5.4l29.83,17,.12,33.63a8,8,0,0,0,2.83,6.08,111.91,111.91,0,0,0,36.72,20.67,8,8,0,0,0,6.46-.59L128,214.15,158.12,231a7.91,7.91,0,0,0,3.9,1,8.09,8.09,0,0,0,2.57-.42,112.1,112.1,0,0,0,36.68-20.73,8,8,0,0,0,2.83-6.07l.15-33.65,29.83-17a8,8,0,0,0,3.89-5.4A106.47,106.47,0,0,0,237.94,107.21ZM128,168a40,40,0,1,1,40-40A40,40,0,0,1,128,168Z",
	shoe = "M228.65,129.11l-28.06-9.35a4,4,0,0,0-2.63,0l-43.23,15.72A8.14,8.14,0,0,1,152,136a8,8,0,0,1-7.71-5.88,8.17,8.17,0,0,1,5.22-9.73L168,113.67a2.54,2.54,0,0,0-.06-4.8,23.93,23.93,0,0,1-8.8-5.25,4,4,0,0,0-4.17-.91l-24.22,8.8a8,8,0,0,1-10.44-5.39,8.17,8.17,0,0,1,5.22-9.73L146,88.93a4,4,0,0,0,2.31-5.34l-3.06-7.16a4,4,0,0,0-5.05-2.19l-25.5,9.27a8,8,0,0,1-10.44-5.39,8.17,8.17,0,0,1,5.22-9.73l24-8.73a4,4,0,0,0,2.31-5.33L130.39,41.6s0-.07,0-.1A16,16,0,0,0,110.25,33L34.53,60.49A16.05,16.05,0,0,0,24,75.53V192a16,16,0,0,0,16,16H240a16,16,0,0,0,16-16V167.06A40,40,0,0,0,228.65,129.11ZM240,192H40V176H240Z",
	sparkles = "@M12 2.2c.5 0 .9.3 1.1.8l1.7 4.6a2.7 2.7 0 0 0 1.6 1.6l4.6 1.7a1.15 1.15 0 0 1 0 2.2l-4.6 1.7a2.7 2.7 0 0 0-1.6 1.6l-1.7 4.6a1.15 1.15 0 0 1-2.2 0l-1.7-4.6a2.7 2.7 0 0 0-1.6-1.6L3 13.1a1.15 1.15 0 0 1 0-2.2l4.6-1.7a2.7 2.7 0 0 0 1.6-1.6L10.9 3c.2-.5.6-.8 1.1-.8Z",
	tree = "@M12,1.2L16.4,8.6L14.6,8.6L18.3,14.2L16.2,14.2L20,20L13.2,20L13.2,23L12,23L10.8,23L10.8,20L4,20L7.8,14.2L5.7,14.2L9.4,8.6L7.6,8.6Z",
	star = "M234.29,114.85l-45,38.83L203,211.75a16.4,16.4,0,0,1-24.5,17.82L128,198.49,77.47,229.57A16.4,16.4,0,0,1,53,211.75l13.76-58.07-45-38.83A16.46,16.46,0,0,1,31.08,86l59-4.76,22.76-55.08a16.36,16.36,0,0,1,30.27,0l22.75,55.08,59,4.76a16.46,16.46,0,0,1,9.37,28.86Z",
	sword = "M216,32H152a8,8,0,0,0-6.34,3.12l-64,83.21L72,108.69a16,16,0,0,0-22.64,0l-8.69,8.7a16,16,0,0,0,0,22.63l22,22-32,32a16,16,0,0,0,0,22.63l8.69,8.68a16,16,0,0,0,22.62,0l32-32,22,22a16,16,0,0,0,22.64,0l8.69-8.7a16,16,0,0,0,0-22.63l-9.64-9.64,83.21-64A8,8,0,0,0,224,104V40A8,8,0,0,0,216,32Zm-8,68.06-81.74,62.88L115.32,152l50.34-50.34a8,8,0,0,0-11.32-11.31L104,140.68,93.07,129.74,155.94,48H208Z",
	target = "@M12 2a10 10 0 1 0 0 20a10 10 0 1 0 0-20ZM12 5a7 7 0 1 0 0 14a7 7 0 1 0 0-14ZM12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8Z",
	trash = "M216,48H176V40a24,24,0,0,0-24-24H104A24,24,0,0,0,80,40v8H40a8,8,0,0,0,0,16h8V208a16,16,0,0,0,16,16H192a16,16,0,0,0,16-16V64h8a8,8,0,0,0,0-16ZM112,168a8,8,0,0,1-16,0V104a8,8,0,0,1,16,0Zm48,0a8,8,0,0,1-16,0V104a8,8,0,0,1,16,0Zm0-120H96V40a8,8,0,0,1,8-8h48a8,8,0,0,1,8,8Z",
	user = "M230.93,220a8,8,0,0,1-6.93,4H32a8,8,0,0,1-6.92-12c15.23-26.33,38.7-45.21,66.09-54.16a72,72,0,1,1,73.66,0c27.39,8.95,50.86,27.83,66.09,54.16A8,8,0,0,1,230.93,220Z",
	users = "M164.47,195.63a8,8,0,0,1-6.7,12.37H10.23a8,8,0,0,1-6.7-12.37,95.83,95.83,0,0,1,47.22-37.71,60,60,0,1,1,66.5,0A95.83,95.83,0,0,1,164.47,195.63Zm87.91-.15a95.87,95.87,0,0,0-47.13-37.56A60,60,0,0,0,144.7,54.59a4,4,0,0,0-1.33,6A75.83,75.83,0,0,1,147,150.53a4,4,0,0,0,1.07,5.53,112.32,112.32,0,0,1,29.85,30.83,23.92,23.92,0,0,1,3.65,16.47,4,4,0,0,0,3.95,4.64h60.3a8,8,0,0,0,7.73-5.93A8.22,8.22,0,0,0,252.38,195.48Z",
	["x-circle"] = "M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm37.66,130.34a8,8,0,0,1-11.32,11.32L128,139.31l-26.34,26.35a8,8,0,0,1-11.32-11.32L116.69,128,90.34,101.66a8,8,0,0,1,11.32-11.32L128,116.69l26.34-26.35a8,8,0,0,1,11.32,11.32L139.31,128Z",
	zap = "M213.85,125.46l-112,120a8,8,0,0,1-13.69-7l14.66-73.33L45.19,143.49a8,8,0,0,1-3-13l112-120a8,8,0,0,1,13.69,7L153.18,90.9l57.63,21.61a8,8,0,0,1,3,12.95Z",
}
local function dist(x1, y1, x2, y2)
	local dx, dy = x2 - x1, y2 - y1
	return math.sqrt(dx * dx + dy * dy)
end
local function cubicTo(add, x0, y0, x1, y1, x2, y2, x3, y3)
	local len = dist(x0, y0, x1, y1) + dist(x1, y1, x2, y2) + dist(x2, y2, x3, y3)
	local n = math.max(2, math.min(12, math.ceil(len / 1.6)))
	for i = 1, n do
		local t = i / n
		local u = 1 - t
		add(u * u * u * x0 + 3 * u * u * t * x1 + 3 * u * t * t * x2 + t * t * t * x3,
			u * u * u * y0 + 3 * u * u * t * y1 + 3 * u * t * t * y2 + t * t * t * y3)
	end
end
local function quadTo(add, x0, y0, x1, y1, x2, y2)
	local len = dist(x0, y0, x1, y1) + dist(x1, y1, x2, y2)
	local n = math.max(2, math.min(10, math.ceil(len / 1.6)))
	for i = 1, n do
		local t = i / n
		local u = 1 - t
		add(u * u * x0 + 2 * u * t * x1 + t * t * x2, u * u * y0 + 2 * u * t * y1 + t * t * y2)
	end
end
local function arcTo(add, x1, y1, rx, ry, phi, large, sweep, x2, y2)
	if (x1 == x2 and y1 == y2) then return end
	rx, ry = math.abs(rx), math.abs(ry)
	if rx == 0 or ry == 0 then
		add(x2, y2)
		return
	end
	local cp, sp = math.cos(math.rad(phi)), math.sin(math.rad(phi))
	local dx, dy = (x1 - x2) / 2, (y1 - y2) / 2
	local x1p = cp * dx + sp * dy
	local y1p = -sp * dx + cp * dy
	local lam = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry)
	if lam > 1 then
		local s = math.sqrt(lam)
		rx, ry = rx * s, ry * s
	end
	local num = rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p
	local den = rx * rx * y1p * y1p + ry * ry * x1p * x1p
	local co = 0
	if den > 0 then co = math.sqrt(math.max(0, num / den)) end
	if large == sweep then co = -co end
	local cxp = co * rx * y1p / ry
	local cyp = -co * ry * x1p / rx
	local cx = cp * cxp - sp * cyp + (x1 + x2) / 2
	local cy = sp * cxp + cp * cyp + (y1 + y2) / 2
	local ux, uy = (x1p - cxp) / rx, (y1p - cyp) / ry
	local vx, vy = (-x1p - cxp) / rx, (-y1p - cyp) / ry
	local t1 = math.atan2(uy, ux)
	local dt = math.atan2(ux * vy - uy * vx, ux * vx + uy * vy)
	if not sweep and dt > 0 then
		dt = dt - 2 * math.pi
	elseif sweep and dt < 0 then
		dt = dt + 2 * math.pi
	end
	local n = math.max(2, math.min(16, math.ceil(math.abs(dt) * math.max(rx, ry) / 1.5)))
	for i = 1, n do
		local t = t1 + dt * i / n
		local ex, ey = rx * math.cos(t), ry * math.sin(t)
		add(cx + cp * ex - sp * ey, cy + sp * ex + cp * ey)
	end
	add(x2, y2)
end
local function parsePath(d)
	local i, n = 1, #d
	local subs, cur = {}, nil
	local x, y, sx, sy = 0, 0, 0, 0
	local lcx, lcy, lqx, lqy, last = 0, 0, 0, 0, nil
	local function skip()
		local _, e = d:find("^[%s,]+", i)
		if e then i = e + 1 end
	end
	local function num()
		skip()
		local s, e = d:find("^[%+%-]?%d*%.?%d*", i)
		local v = s and tonumber(d:sub(s, e))
		if not v then error("bad number at " .. i) end
		i = e + 1
		return v
	end
	local function flag()
		skip()
		local c = d:sub(i, i)
		i = i + 1
		return c == "1"
	end
	local function start()
		if not cur then
			cur = { pts = { { x, y } } }
			subs[#subs + 1] = cur
		end
	end
	local function add(px, py)
		cur.pts[#cur.pts + 1] = { px, py }
	end
	local cmd = nil
	while true do
		skip()
		if i > n then break end
		local c = d:sub(i, i)
		if c:find("%a") then
			cmd = c
			i = i + 1
		elseif cmd == nil or cmd == "z" or cmd == "Z" then
			error("unexpected '" .. c .. "' at " .. i)
		end
		local up = cmd:upper()
		local ox, oy = 0, 0
		if cmd ~= up then ox, oy = x, y end
		if up == "M" then
			local nx = num() + ox
			local ny = num() + oy
			x, y = nx, ny
			cur = { pts = { { x, y } } }
			subs[#subs + 1] = cur
			sx, sy = x, y
			if cmd == "m" then cmd = "l" else cmd = "L" end
		elseif up == "Z" then
			if cur then cur.closed = true end
			x, y = sx, sy
			cur = nil
		else
			start()
			if up == "L" then
				local nx = num() + ox
				local ny = num() + oy
				x, y = nx, ny
				add(x, y)
			elseif up == "H" then
				x = num() + ox
				add(x, y)
			elseif up == "V" then
				y = num() + oy
				add(x, y)
			elseif up == "C" or up == "S" then
				local x1, y1
				if up == "C" then
					x1 = num() + ox
					y1 = num() + oy
				elseif last == "C" or last == "S" then
					x1, y1 = 2 * x - lcx, 2 * y - lcy
				else
					x1, y1 = x, y
				end
				local x2 = num() + ox
				local y2 = num() + oy
				local x3 = num() + ox
				local y3 = num() + oy
				cubicTo(add, x, y, x1, y1, x2, y2, x3, y3)
				lcx, lcy = x2, y2
				x, y = x3, y3
			elseif up == "Q" or up == "T" then
				local x1, y1
				if up == "Q" then
					x1 = num() + ox
					y1 = num() + oy
				elseif last == "Q" or last == "T" then
					x1, y1 = 2 * x - lqx, 2 * y - lqy
				else
					x1, y1 = x, y
				end
				local x2 = num() + ox
				local y2 = num() + oy
				quadTo(add, x, y, x1, y1, x2, y2)
				lqx, lqy = x1, y1
				x, y = x2, y2
			elseif up == "A" then
				local rx = num()
				local ry = num()
				local rot = num()
				local large = flag()
				local sweep = flag()
				local x2 = num() + ox
				local y2 = num() + oy
				arcTo(add, x, y, rx, ry, rot, large, sweep, x2, y2)
				x, y = x2, y2
			else
				error("unsupported path command " .. cmd)
			end
		end
		last = up
	end
	return subs
end
local FILL_ROW = 1.2
local function fillShapes(subs, evenodd)
	local edges, minY, maxY = {}, math.huge, -math.huge
	for _, s in ipairs(subs) do
		local p = s.pts
		local n = #p
		if n >= 3 then
			for k = 1, n do
				local a, b = p[k], p[k % n + 1]
				if a[2] ~= b[2] then edges[#edges + 1] = { a[1], a[2], b[1], b[2], b[2] > a[2] and 1 or -1 } end
				if a[2] < minY then minY = a[2] end
				if a[2] > maxY then maxY = a[2] end
			end
		end
	end
	if #edges == 0 then return {} end
	local rows = math.max(1, math.ceil((maxY - minY) / FILL_ROW))
	local h = (maxY - minY) / rows
	local strips, prev = {}, {}
	for r = 0, rows - 1 do
		local y0 = minY + r * h
		local yc = y0 + h / 2
		local xs = {}
		for _, e in ipairs(edges) do
			local y1, y2 = e[2], e[4]
			if (yc >= y1 and yc < y2) or (yc >= y2 and yc < y1) then
				xs[#xs + 1] = { e[1] + (yc - y1) * (e[3] - e[1]) / (y2 - y1), e[5] }
			end
		end
		table.sort(xs, function(a, b) return a[1] < b[1] end)
		local spans = {}
		if evenodd then
			for k = 1, #xs - 1, 2 do spans[#spans + 1] = { xs[k][1], xs[k + 1][1] } end
		else
			local w = 0
			for k = 1, #xs - 1 do
				w = w + xs[k][2]
				if w ~= 0 then
					local last = spans[#spans]
					if last and math.abs(last[2] - xs[k][1]) < 0.01 then
						last[2] = xs[k + 1][1]
					else
						spans[#spans + 1] = { xs[k][1], xs[k + 1][1] }
					end
				end
			end
		end
		local now = {}
		for _, sp in ipairs(spans) do
			if sp[2] - sp[1] > 0.05 then
				local hit = nil
				for _, q in ipairs(prev) do
					if math.abs(q.x0 - sp[1]) < 0.15 and math.abs(q.x1 - sp[2]) < 0.15 then
						hit = q
						break
					end
				end
				if hit then
					hit.h = hit.h + h
				else
					hit = { x0 = sp[1], x1 = sp[2], y = y0, h = h }
					strips[#strips + 1] = hit
				end
				now[#now + 1] = hit
			end
		end
		prev = now
	end
	local out = {}
	for _, q in ipairs(strips) do out[#out + 1] = { "span", q.x0, q.y, q.x1 - q.x0, q.h + 0.08 } end
	return out
end
local function simplify(pts, tol)
	local n = #pts
	if n < 4 then return pts end
	local keep = { [1] = true, [n] = true }
	local stack = { { 1, n } }
	while #stack > 0 do
		local r = table.remove(stack)
		local a, b = pts[r[1]], pts[r[2]]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local len = math.sqrt(dx * dx + dy * dy)
		local far, at = tol, nil
		for i = r[1] + 1, r[2] - 1 do
			local p = pts[i]
			local d
			if len < 1e-6 then
				d = dist(p[1], p[2], a[1], a[2])
			else
				d = math.abs(dx * (a[2] - p[2]) - dy * (a[1] - p[1])) / len
			end
			if d > far then far, at = d, i end
		end
		if at then
			keep[at] = true
			stack[#stack + 1] = { r[1], at }
			stack[#stack + 1] = { at, r[2] }
		end
	end
	local out = {}
	for i = 1, n do
		if keep[i] then out[#out + 1] = pts[i] end
	end
	return out
end
local EDGE_W, FILL_W = 1.1, 1.2
local ICON_LINES = {}
for name, lines in string.gmatch([==[
alert a#=^RS%G:,/FD+)EB*7D5)WC#)MAQ)W@D*7?B+)>L,/(4S%'TT2'JUX'SVP('WE)%XZ*9YV+^Z4YTZ6ZRZ,[aYM]bXZ^TWY_2VP_=UB_2T4a#4?I<P?X;D@H:=AO9MC#9=D79ME>:=F.;DF=<PF=G3F.H>E>IED3J8B8JD@JII?XH>?IG3a#7C'TWAPTJ@ET'?GS/>]R'>HPV>LOB?(N4?ZM0@^L?B+KcC?K_DPL3EXL_FPM]G4O'G@P;G.Q`F9S7E%T8b#7?Y+CF-+CGA-1>E-1=F.aH@.aI@0N<F0N;F2=J@2=K@4,:F4,9G5ZL?5ZM?7I8G7I7G98N?98O>;&F1;&b#%6H;&?U;&b#%5H<U?Q<Ub#'F5<UP><UQ>>DF5>Db#%4H>D?Q>Db#%3H@2?Q@2b#'F5@2R>@2S=AbF5Abb#%2IAb?QAbb#%1ICP?QCPb#'F5CPT=CPU=E>F5E>b#%0IE>?QE>b#%/JG-?QG-b#'F5G-V<G-W<H]F1H]b#%.JH]?UH]b#+-JJJX<JJY<L9EYL9G/N'Z;N'[;OVG5OVb#),JL9@,L9>YN'+KN'*KOV>POVb#-)KQE>RQE?)S3(LS3'WTc_/Tc^[VQ((VQ)9X?]MX?b#'G5QE];QE^:S3F]S3
bell a#]YYOXY(N2X2KXW*G,V:A6V0<_UW9)TR5CRa2.PG/4MM,[J9+*FS*$C#)L?3*$;M+*89,[5?/43&2.145C0/9)/V<_/LA6.]G,-TKX,_N2+`P4+RQ$+RQR+_R>,5S&,SSE-UT&.FT,9aT,:PVO;;X&<4Y5=:Z9>K[0@#[XAB]1C#]:DD]1F#[XG;[0HLZ9IRY5JKX&K6VOL&T,W@T,X3T%X[SUYQS&Z/R(Z3Q$a#,C#Zb@QZK>MYI=#Wc:_T,K(T,I#WcG9YIE5ZKb#5<&+@Ia+@M)-+8^-+6X.WO..WP_0C5(0C3P2.R62.S<3Z2J3Z1P5FT65FU#711#710B8^UD8^b#%0&:IUa:Ib#%/[<4V+<4b#%/Q=aV5=ab#%/K?LV;?Lb#%/GA7V?A7b#7/AC#VEC#VSDO/3DO/%F:VbF:W/H&.WH&.?IRWFIRWaK=.&K=-JM)X<M)XbNU-%NU,4P@YRP@YRR,,2R,
check-circle a#CC')L;L*S4_-_/=2_+H96)U@D*,G`,LNa1(T_7&Y:>'[ZEB]1LPZ>S(VIX(Q([3J:]:B`]2@D[Z>'[4;LZ>96Y:7&X(4_VI2_T_1(S(/=Q(-_Na,LLP+HJ:*RG`*,EB)Ta#7OU?-A.MS?UNG>#NG<JMS61G;5DF758D;64BI8&AM9cAY;&BF>]F=K:9cLJ9AN$9AON:9P@;DPP<XP@>-b#7;3+?K*+?NT-+7P-+4S.VQ;.VSA0A2]0A1&2-U02-VN3X/;3X.:5DW^5DX_7/-:7/,:8ZYW8ZZG:FP::Fb#++A:FJ&:FH:<1+&<1*K=^FO=^E#?H*0?Hb#)PE<1[-<1[L=^PC=^P&?H]$?Hb#))UA3C7A3AKB`<.B`=YDJ?`DJb#%N>A3]4A3b#%)YB`5LB`b#ALRB`]5B`]%DJK'DJI<F6[UF6[EGbGPGbF%IL[/ILZ<K8D9K8BNM#YIM#XVNO-'NO.6P:X#P:VCR%/FR%0VSQTcSQSAU<2IU<4ZW(Q6W(NCXS7+XS;4Z>K5Z>b#%)_DJ5CDJb#-*#F65CF66(Gb*@Gb+'IL7SIL9?K8+MK8,3M#;*M#
circle a#C]:B`[3J:X(Q(S(VILPZ>EB]1>'[Z7&Y:1(T_,LNa*,G`)U@D+H96/=2_4_-_;L*SC')LEB)TG`*,J:*RLP+HNa,LQ(-_S(/=T_1(VI2_X(4_Y:7&Z>96[4;L[Z>']2@Db#=;3+?K*+?NS-+7P-+4S.VQ;.VSA0A2]0A1&2-U02-VM3X/;3X.:5DW^5DX_7/-:7/,:8ZYV8ZZG:F+A:F+&<1[-<1[K=^*K=^*0?H]$?Hb#%)UA3]4A3b#')YB`]5B`]%DJ)_DJb#=*#F6[UF6[EGb*@Gb+'IL[/ILZ<K8+MK8,3M#YIM#XVNO-'NO.6P:X#P:VCR%/FR%0VSQTcSQSAU<2IU<4ZW(Q6W(NCXS7+XS;4Z>K5Z>
clock a#CC')L;L*S4_-_/=2_+H96)U@D*,G`,LNa1(T_7&Y:>'[ZEB]1LPZ>S(VIX(Q([3J:]:B`]2@D[Z>'[4;LZ>96Y:7&X(4_VI2_T_1(S(/=Q(-_Na,LLP+HJ:*RG`*,EB)Ta#8QHF=B[F=ATF1@=E3?UD.?IC+?I4B?X36@J2+B811D81=EX2LF;3`F=?IQD?IRP?XSW@HTIASTUCJT2D^S3E^b#1;3+?K*+?NT-+7P-+4S.VQ;.VSA0A2]0A1&2-@%2-?Q3X/;3X.:5D?Q5Db#'Ec2-U02-VN3XF33Xb#'F35DW^5DX_7/F47/b#%-:7/?Q7/b#%,:8Z?Q8Zb#'F48ZYW8ZZG:FF4:Fb#%+A:F?Q:Fb#%+&<1?Q<1b#'F5<1[-<1[L=^F5=^b#%*K=^?Q=^b#%*0?H?Q?Hb#%R_?H]$?Hb#%)UA3?QA3b#%TGA3]4A3b#%)YB`?QB`b#ATHB`]5B`]%DJTJDJS3F6[UF6[EGb*@Gb+'IL[/ILZ<K8+MK8,3M#YIM#XVNO-'NO.6P:X#P:VCR%/FR%0VSQTcSQSAU<2IU<4ZW(Q6W(NCXS7+XS;4Z>K5Z>b#')_DJ?SDJ@bF6*#F6
coins a$)P*:6OY6>O<53NJ4'MB2_L&1YJ70YH5/aF#/0CB.H@S.+=Y-Y:U-S7Q-Y4W.+2(.H/G/0-5/a+30Y)D1Y((2_&a4'&.53%P6@%E7U%EA^%LC$%bD$&DE$'5Ec(5F_)BGW,II?.:J)2EK.5]KQ6-OH6JPS7<Q`8DS(9aT-;OU-=QV&@#VVBDW>E3W[H-X-K1X3N5X-Q/W[S_W>V?VVXQV&ZSU-]BT-^_S(`&Q``XPSa6OFaAN1aAD)a:C#a&B#`DA$_S@&^U?)]I>1YC<IWQ;`SD:Ya#-1ZIT,EG[)PF5'SD='%B]&`B&&`;_*L>2,??)1Z@Za#.CP@ZI*?)J_>2NN;^NGBTN2COM5E&KZF6J&G;G^H9CPIQa#,B6V)<cT0:,RJ8/PR7AO17;N<7;K]=]KXB6M,a#-B6I_=bJ=:UJD7IJ=34I_34A*7UAF:UAL=UAFB6A*a#-RRV3N=VRK1VYH%VRCPV3CPM>H1M[K1MbN1M[RRM?a#-`'N<_bO1_3PR]6RJYAT0T,V)T,M/YGK>[:JG`'H3b#-/P/GEZ/GJ%13+E13(_2`LL2`N>4L',4L&(68OB68b#%%F8$Oc8$b#+%=9PP)9PT6;<%=;<)T=(KV=(HQ>U,Y>Ub#'NC=(Y<=(]@>UNC>Ub#%1R@ACX@Ab#'NC@A_?@A`NB-NAB-b#%N?CYa:CYb#%MDEEaIEEb#%K5G1aIG1b#%G;H_aIH_b#%1OJJZ/JJb#%@SL6ULL6
contrast a#CC')L;L*S4_-_/=2_+H96)U@D*,G`,LNa1(T_7&Y:>'[ZEB]1LPZ>S(VIX(Q([3J:]:B`]2@D[Z>'[4;LZ>96Y:7&X(4_VI2_T_1(S(/=Q(-_Na,LLP+HJ:*RG`*,EB)Ta#D+&C#+-@M+C>8,(<&,[9X-[7P/)5O0B3W2'2'3W0B5O/)7P-[9X,[<&,(>8+C@M+-D:*bD:[%@MZY>8ZC<&Y_9XY+7PX+5OV^3WUD2'S`0BR//)P7-[N6,[L.,(Ia+CGN+-E9b#'D2+?K*+?NT-+D2-+b#'D2.VQ;.VSA0AD20Ab#'D22-U02-VN3XD23Xb#'D25DW^5DX_7/D27/b#'D28ZYW8ZZG:FD2:Fb#'D2<1[-<1[L=^D2=^b#%D2?H]$?Hb#%D2A3]4A3b#'D2B`]5B`]%DJD2DJb#'D2F6[UF6[EGbD2Gbb#'D2IL[/ILZ<K8D2K8b#'D2M#YIM#XVNOD2NOb#'D2P:X#P:VCR%D2R%b#'D2SQTcSQSAU<D2U<b#'D2W(Q6W(NCXSD2XSb#%D2Z>K5Z>
discord a#`W&0bT?/YQA.XN@.#L6-FJN0PF901C#0)?L01;70P9O-99W-D7E-c4C.W1F/X.a0`-93B*<9.)4;`'EAF&bD5&6IY&0LG&>QC(2RX+TT`/AVS36X23VX;4^VR5`TZ6CUO4>TV19S.12Q?3AOS90Q[;KRC>&R`C#S7G`R`J9RCLSQ[RCOSTLQ?THS0P4U8Q4W+R,X9U0W5XaUH]FSG`DQG`QN``IHY`5Ea_*@3^6=F[-80Y[5Ma#89#LQ8$LL64L*4-JC2QH+20E52QB@4,@(63>A8#=`9#=Z:#=`;T>A=]@(?6B>?QD5?UE;?5H,=ZJC;SL*9cLLa#8M&LQL'LLJ7L*H/JCFTH+F3E5FTB@H.@(J6>AL&=`M&=ZN&=`OV>AQ`@(S8B>STD5SWE;S8H+Q_JCOVL*N%LLb#%4G/1:./1b#%K[/1Q</1b#=0)0`UX0`WF2M.=2M-84;XH4;YK6),?6)+F7WZD7W[99E*M9E)];3]%;3]Q<b)0<b(N>O5)>O3>@=(,@='JB+2MB+2:CY'0CY&YEG2=EGb#+<_>OI,>OGA@=>I@=?<B+FPB+F<CY?LCYb#+Pb>O^<>O^^@=RL@=S?B+_:B+_PCYSOCYb#%?KEGF@EGb#)SNEG`'EG`=G5SHG5S5I#`II#b#'&LG52@G52TI#&?I#b#+?FG5FCG5FWI#?2I#>2JRGWJRJ-L@;^L@b#'&2JR3UJR6+L@&,L@b#%R5JR`RJRb#%OaL@`TL@b#%&0N.`VN.b#+&5O]2>O]1?QJ'@QJ*%S81LS83ZU&-&U&b#%5%O]P`O]b#'SEO]`MO]_DQJTBQJb#%9NQJL5QJb#'T4S8[cS8X^U&Q_U&
eye a#Ma9BL_*>T[Q;HX#7TTL5.Q'3'M31AK80]G20(C#/W>T0(:N0]8S1A4`3'1:5..#7T*5;I(H=S&S@E%MBJ%HC'%WCR'4F6*6J>.#N21:PX4`R`8STE:NU*>TU_C#V/G2U_K8U*M3TEQ'R`TLPXX$N1YHLS]JI7_RF7a/CRa>C'a#;BbNL?KN,<ELO:#J<83G@7=D,7H@R8R=D:T:T=D8R@R7HD,7=G@83J<:#LO<EN,?KNLBbN=E4MSG@LNIAK2K2IALNG@MSE4N=b#59?1MLG1MPK3<5;3<2=5+SI5+Ub6Z0%6Z-_8I<W8I:B:8,2:8*F<'90<'88=V).=V'b?E7P?Eb#/I%8IX(8IYT:8K<:8L[<'[@<']U=VMO=VN0?E_'?E`'A4N@A4b#%&XA47JA4b#%%^C#7GC#b#'NCC#a(C#`,DRNADRb#7&ZDR7FDR7VFA'cFA)4H082H091I`*FI`,2KN:KKN<bM=-_M=0%O,UbO,SIP[2=P[5;RJPKRJLGT99?T9b#-N6FA_%FA]WH0MTH0L[I`[;I`YYKNKDKNI+M=X*M=
fish a#7K]5PKX6,KJ6IK56bJY72J:79IZ78I<7-Hc6ZHO6@HD5cHB5AHJ4cH[4GI241IO4#J.3`JV4&K84:KN4Wa#aVaI.TbKHS]LLQ@NKNQP9M5Q'J)R:E:SK?^T<;ATH36T458`Q55`b5.a/5%a74Ta=42a64+a14$a%2ZZ:1_T'+KS+&4R'%TQV%GQ<%HQ0%MQ%&&PP&4PN1SRP1AMO1?I$1RDM2*Aa2K?<3K;_4^8S6B5[8835982,;J/c=S.=?_-,BI+_ET*]IC*)MV)OQA)NSc)YW8*3YT*RZO+%Zb+6[4,2[R.M]333]971[c;[[;?/Z<BHX`E`a#;Y[,+U)+:Q/+'Lc++I_+?G$+cD5,U@F.;=C00>A5<@%9HB5=?E,@YHGCQL>EbPIGEUVHCWJEBXSC#Z#?#ZG<(Z[9#Z`4WZL0^b#;9^27=U27>)4$8<4$7.5R>=5R>^7?6)7?5.9,?F9,@4:Y4=:Y3Q<FA4<FB6>33/>32P?aCR?aE5AM27AM1cC:G7C:I[E'1SE'b#%HS5RKK5Rb#%1GFTM;FTb#'1@HAVZHAUAJ.18J.b#'19K[S^K[Q]MI1=MIb#'1DO6O?O6L7Q#1EQ#b#%*`RPGCRP
flag a#W]:0K]:O0]7OB]$O_Y;Q[VRS0U'SRS>T%PKT)N@SUK-RXG^QB?NMH<4L>8WK_6cL$5.L:39M#1CMa/-OI/*[Q.^]*.D]7.<]7-`](-X[_-S[E-S0O-]0,.'/`0-.923-,44,863+[8/+P:*+W<$,,=^,MAO.+JJ28N*3AO_3WQT3_SK3TUC38W<2GY61@[4/a[E/Y[P/Y](0$]709b#+2D-G?&-GC'/5/U/5-[1$FQ1$JK2R-K2Rb#%X)2R]B2Rb#%-K4A]B4Ab#%-K6/]B6/b#%-K7_]B7_b#%-K9L]B9Lb#%-K;;]B;;b#%-K=*]B=*b#%-K>X]B>Xb#%-K@G]B@Gb#%-KB5]BB5b#%-KD$]BD$b#%-KER]BERb#%-KGA]BGAb#%-KI/]BI/b#%-KJ_]BJ_b#%-KLM3*LMb#%>,LM]BLMb#)B>N;]<N;Z[P*F(P*I]QXX<QX
folder a#@YA5bC65b;T.A:H-Y9Y-S,C-S+I-]*[.2*3.V)b/0)U/N)L0J)LUF)TV=**W**<W@+%W_+TX0,7X3YRX3ZGX+[3WV[IWE]%V`]9U^]98E]#7=[G6WZL60a#'+&/-:B/-@,5B+&5bb#')D68YU68[Y8$)D8$b#%)D9P]@9Pb#%)D;<]A;<b#%)D=(]A=(b#%)D>U]A>Ub#%)D@A]A@Ab#%)DB-]AB-b#%)DCY]ACYb#%)DEE]AEEb#%)DG1]AG1b#%)DH_]AH_b#%)DJJ]AJJb#%)DL6]AL6b#%)DMc]AMcb#%)DON]AONb#%)DQ:]AQ:b#%)DS']AS'b#%)ITS]?TSb#%*0V?[VV?
gauge a$:_=I0_=O2_5P-_)PI^HQ6^1QI]@Qa[GR(@-R(@/R)@7R:@7R=P8<8PP:NP08bN]7QM-79KZ7MJK8K8'R)8(R()UR#)&QS(=Q4'`PM'JOE'IHV'JH:'GHB'JHA/,H>0SGL1RF+1[DX1ICO0_BN/AAS(EAM(FAM(PAa)@?>*F<`+]:H-@8:/1671.4@352U5G187c0):E/*=0.<?T-b?X-b?G-R?I-Y?K56@=6_A_7]C28&D;7SE;7(F65LF=-XF=-YF.-cH).1J&.NM`0%QG1aT[4;WT75Z0:H],>1][@)^;A`^EAM^FALW@ALV$B#U#BTT2D/T,E@TCFLU7GNVZH>_BHC_;H<b#%:$/T?Q/Tb#'F5/TKb/TOL1BF31Bb#%671B?Q1Bb#%3K3/?R3/b#'F23/R;3/TL4]F04]b#%1@4]?R4]b#%/N6J?Y6Jb#1F/6JV:6JW`87P387PE:%Y0:%Z;;RPB;RP+=@[5=@].?-N[?-ML@Z]Y@Zb#/..87J487I$:%,Z:%+Q;RGT;RFD=@*S=@)a?-E4?-D%@Z)4@Zb#'1=BHBUBHAED51QD5b#-L<BHTLBHT6D5K-D5I^F#T5F#TPGPHNGPG?I=_AI=b#'1PF#@5F#?%GP13GPb#''EI==UI=<FK+'AK+b#%F/K+_EK+b#)'BLX;6LX:&NF'GNF(3P38VP3b#%DaLX_ELXb#'CPNF_?NF^SP3BAP3
ghost a#]C#)L@Q)S>@*)<2*M:)+>8$,=6'-H41.`2E0A1#2./L4#.@5b-B8%,P:/,-<=+W>M+P@c+PYB+SYX+YYc,.Z1,GZ3,RZ03`T9:]Z%;=Z5;DZ5<&Z%C#T9IaZ%JBZ5JIZ5K*Z%R'T9Y'Z(Y;Z3YJZ5YUZ3Z-YcZ3YXZ6YBZ6@cZ/>MYY<=Y6:/XD8%WF5bV:4#U#2.SA0AQU.`O`-HMc,=K^+>IT*MGF*)E5)Sa#7;XD;:DD.98CK8;BR7PAK7;@:7??&7[=W8M<T9P<#:`;F<3;B=D;W>K<B?D=?@'>K@4?`?bAF>VC2=<D)a#7J1D;H^D.GQCKFSBRF(AKET@:EX?&F4=WG&<TH)<#I8;FJK;BK];WM$<BM]=?N@>KNM?cN.AaM-C3KTD)b#;;)+CJ^+CN;-17K-15).aP^.aR^0O3)0O1A2=TE2=UZ4,0,4,/%5[Vb5[W^7I.)7I-798XO98Y6;',P;',3<U8&<U7E>D+^>Db#'?J<UF?<UE^>D@*>Db#'Mc<UYS<UZ)>DNC>Db#%+N@37D@3b#%@'@3E^@3b#%N?@3Z8@3b#'+IAb7IAb8LCP+HCPb#'@#AbEbAbG$CP?#CPb#%N9AbZ=Abb#%M<CPZ>CPb#%+HE?Z>E?b#%+HG-Z>G-b#%+HH]Z>H]b#%+HJKZ>JKb#%+HL9Z>L9b#%+HN(Z>N(b#%+HOWZ>OWb#%+HQEZ>QEb#%+HS4Z>S4b#'+HU#26U#0.VQ+HVQb#)5GU#A;U#?3VQ7NVQ9VX@=,X@b#)DKU#P?U#N8VQFSVQHZX@L0X@b#%SPU#Z>U#b#%UWVQZ>VQb#%W_X@Z;X@
gift a$7YC5bN<5HQ&2+QR0PR'/,Qb-;QI,&PC*/N](RMM((L5'PJ['II3'YH((7G$)$F*)`E.+3C$/4@M*c?@)?>B(L=%'`;A'J9R'P7N(=6C).5C*.4R+94$->3_.W4(0)4C165,2<7F5E,C5b+I6**Y6A*B6T)c7?)Q8.)L@Y)UAR*+BA*LC%+LCH-SC]-SU:-cVH.;W0/1W^07X2?PX3?VX1?GX@?IX:?IB6+&B6+&7;B67;B6?ICP?ICP7;Za7;ZaB6F=B6F=X:F?X@F0X1F6X3U:X3VHX$W0WKW^VUX2UOX3C`ZLCA[EB[]+Ac]:@W]:8X]27b[P6b[+6@Z=6*a#46]245`1)58/25C-*60+F77*68S)>:=)#<B)/=C)M>L*H@1,bAA0>BA6*=J58;$4I8B3>a#6O,23ME3>Jc4HH;58CG6)D01cDY/<F5,*G<*IH-)]IA)1J^(cL2)*MU)NO**OP),'PJ-LPM/3P30Qb#'AG0:D=0:D)2(A[2(b#%6-5F=;5Fb#%HH5FOX5Fb#%-KE*?QE*b#%F5E*X;E*b#%-KFX?QFXb#%F5FXX;FXb#%-KHG?QHGb#%F5HGX:HGb#%-KJ6?QJ6b#%F5J6X:J6b#%-KL$?QL$b#%F5L$X:L$b#%-KMS?QMSb#%F5MSX:MSb#%-KOB?QOBb#%F5OBX:OBb#%-KQ0?QQ0b#%F5Q0X:Q0b#%-KR`?QR`b#%F5R`X:R`b#%-STN?QTNb#%F5TNX6TNb#%.<V<?QV<b#%F5V<WGV<
home a#HZ6A)Z6Y>Z.Y`Y`Z.Y>Z6K9Z6JcZ3JXZ-JGYUJDYBJDL%J-J_IAJ2H9IZ=MIZ<EJ2;YJ_;BL%;BY>;9Y`;*Z.:JZ6,HZ6,'Z.+XY`+PY>+PA)+c?T,I>^@c*DAP)cB?)QCG)QD6)cE$*DY=>^Z$?Tb#=@N+HE8+HG&-6>a-6=1/%HU/%JC0S;C0S9T2AL22AMa408&40675_OO5_Q=7M4I7M2Z9;S,9;TZ;*1,;*/=<XVI<XX7>G-O>G,0@5YV@5b#%+MB$Z9B$b#%+HCRZ>CRb#%+HEAZ>EAb#%+HG/Z>G/b#%+HH_Z>H_b#%+HJL;MJLb#%J9JLZ>JLb#%+HL;;JL;b#%J<L;Z>L;b#%+HN);JN)b#%J<N)Z>N)b#%+HOX;JOXb#%J<OXZ>OXb#%+HQF;JQFb#%J<QFZ>QFb#%+HS5;JS5b#%J<S5Z>S5b#%+HU#;JU#b#%J<U#Z>U#b#%+HVR;JVRb#%J<VRZ>VRb#%+LX@;EX@b#%J?X@Z:X@
hourglass a#MT,5?T'+XSV+*S6*?R`*+R.)UQ5)L4S)L3H)[2O*A2(+;1[,-1Z5H1^6*2.6[2J7D3$7]AXC#3$N*2JNB2,O-1cOH1ZP@1[YV21Z_2M[D3H]+4S]:Q3]:R>]+S9[DSUZ_T+YVT,PDT)ObSYO1S<NHS#N1D-C#S27HSG72S_6Gb#%2I+@S@+@b#%1X-+T/-+b#%1S.WT0.Wb#%1S0CT10Cb#%1S2.T12.b#%1S3ZT23Zb#E2#5FT#5FRY713(71538^PJ8^N<:I7C:I9R<4L.<4Ia=a;c=a>1?LGR?LEDA7@AA7@WC#E.C#EDDO@ADO>1F:GRF:IbH&;cH&9RIRL/IRN>K=7CK=53M)PLM)RXNU3(NU1bP@SbP@b#%1SR,T3R,b#%1SSXT3SXb#%1SUCT3UCb#%1SW/T3W/b#'1YX[T-X[S@ZF2FZF
info a#CC')L;L*S4_-_/=2_+H96)U@D*,G`,LNa1(T_7&Y:>'[ZEB]1LPZ>S(VIX(Q([3J:]:B`]2@D[Z>'[4;LZ>96Y:7&X(4_VI2_T_1(S(/=Q(-_Na,LLP+HJ:*RG`*,EB)Ta#7Aa33C43?D@4#E=4[F(6#F=74F98GE]9VE+:YD(;KBY<'AE<+@4;W?-;,>4:.=Q8c=D7L>#5M?$4:@<3Ea#<E)RSC?RDAHQD@2O]?NN7?ID*?KD+>DC;=TB4=D@`=T?K>G>@@1=GB%=KD#>?ED?aF8A_F=L-F;L-GBL^H2N$HBO8H2PLGBQTF;RCb#3;3+?K*+?NT-+7P-+4S.VQ;.VSA0A2]0A1&2-U02-VN3XE&3XF-5DW^5DX_7/F37/b#)/;3X>_3X=Y5D.:5D-:7/=O7/b#-,:8Z=Q8Z>&:F+A:F+&<1[-<1[L=^CY=^EQ?H]$?Hb#'F48ZYW8ZZG:FE`:Fb#'*K=^>G=^=N?H*0?Hb#%)UA3=QA3b#%F0A3]4A3b#')YB`=TB`?QDJ)_DJb#'F1B`]5B`]%DJF2DJb#%*#F6?RF6b#'F3F6[UF6[EGbF4Gbb#%*@Gb?RGbb#%+'IL?SILb#+F4IL[/ILZ<K8F5K8H*M#YIM#XVNOH8NOb#%+MK8?TK8b#%,3M#?UM#b#)-'NO?UNO@)P:.6P:/FR%ADR%b#'H5P:X#P:VCR%GZR%b#-0VSQTcSQSAU<2IU<4ZW(Q6W(NCXS7+XS;4Z>K5Z>
key a#ZXV-1V9+,SI)CPJ(:MA'QJ4'JG)(%D%(bA.*=>I,7<;.J:F12904,89728$:=82=J9.AG*FP/)WQ8)LR9)MYV*#Z_*@[F+(]#,0]94C]:4U]75*](55[P58V0:XV.;3Ub;8U[;BU7;BP'A/O`AGOQD?LXGXMNJYMbN'MTPWM,S?L+U]JRX+HcZ'F`[ODL]aB*^Y??_7<M_<9X_&7%^547],1RZL/9a#7P<;+NT:]M7:0L+9+K67RJ^6/Jc4HKE3'LB1TMU0WO504P]0/R@0HSX1=T^2IUJ4(UW6/U080T09FR@:Qb#1D0)>R/)>U7+*A*+*>Y,WWB,WY2.C=0.C;Y0/N60/KV1]:N1]9Z3HK)3Hb#+R40/ZL0/[P1]Tb1]UH3H]H3H^855UN55b#%9*55K%55b#'8L6bK'6bK98M818Mb#)UK6b^V6b_08MU78MS_::_=::b#%8&::LP::b#=8)<&_7<&_%=S8?=S8Y??^G??^#A+8^A+8MBX]-BX[/DD6aDD54F1Z#F1X>G^3HG^1[IJVBIJS]K60/K6.BLcCELcAYNO,VNO+)P;;JP;b#%)[R(;JR(b#%)EST;JSTb#%)EU@;$U@b#%)EW-5?W-b#%)KXY5>XYb#%*8ZF5=ZF
keyboard a#:[E/W*A/W)40&(H0@(20V'X1B'I2O'IS7'XTD(0U-)*U])DV'*?V/[GV/]>V'^<UF_*TN_5T4_=S9_<28_01F^I0K]P0&a#32TNK.7NK-,N<,$MM+5LE+$K1+6IY,BH<-UGZ2OGW3[H&4cHV5UIb5aKX5>M+4>N+a#3K>NK:*NI8[N(7_M+7=K]7=JB86HX9AH&:MGWK]GYM+H:N(I7NIJFNIK]N(M+M(N+a#3WSNKS7NKR+N<Q$MMP4LEP#K1P5IYQAH<RTGZWNGWXZH&YcHVZTIbZ`KXZ=M+Y=N+a#5WOF=.7F=-,F.,$E>+5D7+$C#+5AO,$@H-,?X.7?IWO?IXZ?XYc@HZQAOZcC#ZQD7YcE>XZF.a#5WO>/.7>/-,=a,$=0+5<)+$:U+59A,$89-,7J.77;WO7;XZ7JYc89ZQ9AZc:UZQ<)Yc=0XZ=ab#%(21M^Q1Mb#%'H3<_A3<b#%'A5+_D5+b#%'A6Z_D6Zb#%'A8I+78Ib#%ZO8I_D8Ib#%'A:8+1:8b#%ZU:8_D:8b#''A<'+/<'+b=V'A=Vb#%ZW<'_D<'b#%Z%=V_D=Vb#''A?E-,?E+2A4'AA4b#%XZ?E_E?Eb#%ZTA4_EA4b#%'AC#+.C#b#%ZXC#_EC#b#''ADR+2DR-,FA'AFAb#%ZTDR_EDRb#%XZFA_EFAb#''AH0+cH0+/I`'AI`b#%5&H086H0b#%MPH0PbH0b#%Z%H0_EH0b#%ZTI`_EI`b#%'AKN+1KNb#%ZUKN_EKNb#%'AM=+7M=b#%5MM=7OM=b#%N7M=P6M=b#%ZLM=_EM=b#%'AO,_EO,b#%'AP[_EP[b#''HRJ_@RJ^RT9(2T9
layers a#6[0NUC#]^*]NY*7NR*0NU)]O()WO>)`OX*,P$BC_2C#_:CD_2]'O[]9O>]:O2]4Nb])NU[ZNM[INMa#6[0B@C#PH*]BD*<B>*&BG)WB^)UC%)`CC*,COBCQ^C#R%CDQ^]'CF]9C)]:B]]4BL])B@[ZB8[IB7a#3*)78BCEGC#EPCDEG[Z7:]27#]76N]269[Z5bCD'TC#'LBC'T)b6+)R6@)P6U)[7,b#C@O)>E9)>H4++=T++:Y,XK/,XN*.E7`.E5$02Q%02Sa1`2)1`//3MV]3MYW5:,45:*K7'[<7'XA8T-F8T0A:AUF:ARK<.3<<.67=]OP=]LU?I92?I<-A6IZA6F`C#?(C#
lock a#MW>8%Mb8%Mb0HMT.:M,,7L+*=JS(SI)'<G0&;E,%SC#%E@Z%S>V&;<^'<;3(S9[*=8Z,782.:8%0H8%8$-]8*--8:,D8Y,$9D+X9a+P:[+PW>+`XK,7Y4-/Yc-aZ3.DZ6W>Z6XKZ'Y7YMYMY7Z'XKZ6W>Z5:FZ)9TYB8YXI84a#7C$MKAPM>@ELZ?GKc>]J[>HII>LH6?(G'?ZF$@^E2B+DVC?DRDPE&EXEQFPFOG4G[G@I2FbK0EaLCDHM8a#6LH8%9>8%9>0?9J.L:-,Y;%+/<1)R=N(F?8'MA+'*C#&_D['*FN'MH8(FIU)RJb+/KY,YL<.LLH0?b#%,49cYO9cb#%+M;OZ;;Ob#%+H=;Z==;b#%+H?(Z=?(b#%+H@TZ=@Tb#%+HB@Z=B@b#%+HD-Z=D-b#'+HEY?;EY>QGF+HGFb#%FLEYZ>EYb#%G5GFZ>GFb#%+HI2>QI2b#%G6I2Z>I2b#'+HJ`>QJ`?ALK+HLKb#%G2J`Z>J`b#%FBLKZ>LKb#%+HN8Z>N8b#%+HP$Z>P$b#%+HQPZ>QPb#%+HS=Z>S=b#%+HU)Z>U)b#'+PVVZ6VVYLXB,:XB
map-pin a#YC#'I@_'O>Z(#<X(D:[)18c**70+.5E,>3c-W2H/:191%042X/;4P.N6N..8O-Z:S-S<W.,A9/1EM0YIR2_MF55Q(7WT4::W(<VYA@U]^BA_/B`_:C8_6E1]^I0YAKLW(N/T4PQQ(S(MFU-IRVUEMWZA9X3<WX,:SWX8OW86NVK4PUR2XTM1%S>/:R$-WPA,>NV+.M$**K+)1I.(DG,(#E('Oa#;C%33EU3MH84ZJ=6SKZ9.LF;]L=>PK@A:IUCJGDE6D[F2B'F;?8EO<_D3;%B-9X?K9><^9A;X:,90;%7D<16'=N4[?83cA+3?b#9;E)>JA)>MQ++85++5[,XP+,XQb.E4%.E2F02S@02TO1`171`053L?.3L<35:/B5:.Y7':W7':&8T.98T-b:A9K:Ab#-FY3LUQ3LVD5:IM5:K*7'W-7'WM8TKa8TL;:AX%:Ab#%-R<.9G<.b#%L=<.X4<.b#%-Y=[9G=[b#%L<=[X-=[b#--c?H9S?H:0A6.7A6.SC#;(C#<PDP/.DP/ZF=@WF=b#%L7?HX$?Hb#+KUA6WOA6W3C#JYC#I0DPVXDPV,F=D.F=b#=0FH*U@H*TLIW1:IW25KDSQKDRSM233M24=N`QIN`P>PL5HPL6_R9O(R9MOT&87T&9[USL+USJBW@;DW@=4Y.HRY.FTZ[?2Z[A1]HDU]H
message a#6Y%I$XFK@W3M=U6NPRZO/8MO/.3X*->X0,bWD,b3,-@0P.S.S0P-@3,,bRZ,bU6-@W3.SXF0PY%3,b#)/I.WV=.WW[0E.+0E-524XQ24b#%,`3cY'3cb#%,Y5PY-5Pb#%,Y7?Y-7?b#%,Y9-Y-9-b#%,Y:[Y-:[b#%,Y<JY-<Jb#%,Y>8Y->8b#%,Y@&Y-@&b#%,YATY-ATb#%,YCCY-CCb#%,YE1Y-E1b#%,YF`Y-F`b#',YHNXbHNXKJ<,YJ<b#',YL*WFL*UMMX,YMXb#',YOG7=OG5<Q5,YQ5b#',YS#3;S#1;TR,YTR
mountain a#Hc8TbT8=:S<<DR1<-QG</Pa<;O`=,KUD.KUD,RIOPS$PWRZRER/SMQ0T?OKTXN>TIM>T$LSS1;,59:M4Q:)459?4$8Q3_8$4$7:456V4Q6759#NTc#DUH#FUS#LU^$$V-$8V/bJV/c+V(c;UYcAUCa#&06B68Q4#A-B6a#;G@/DGM.)H4,WI0+TJ=+&KU*PM/*UNC+3OL,)PA-1Pa.FQ$/aPN17Oa2DN^3AML4'L145K74/J=3_IH3AHY2[H32,GW17GE0>b#+I0,FO;,FPF.5Gb.5GM0$PW0$O^1RHG1Rb#;P$=YT(=YU,?HO#?HMbA7V-A7W/C&LaC&LMDTX1DTY2FCMNFCNOH2Z4H2[6IbOPIbPRKO]7KO^9M>QSM>RPO-_;O-`<P[RXP[b#9.RC&BQC&CRDT-QDT,PFCDSFCEUH2+NH2*MIbFVIbGWKO)LKO(KM>HXM>IZO-'JO-&HP[J[P[K]RJ%GRJ$FT9M%T9b#'RYRJa>RJb@T9R.T9
palette a$(TR0_R^/5P_-XNW,HLI+EJ5*PG]**E@)TBR)L@4)U=X*.;?*V9*+L6],Q4U.#2V/B0c1-/83#-Z5#,I7++F9:*Q;O*+>()T@E)LC#)UEH*.H(*WJA+PLT,WN`..Pb/RR[1CTL3BV25MWL8#X[;:Z+=#Z6=RZ2?=YV@'YBAAXCAcWbBaVFC4UYCBU*CVR:D+Q5E4OHFGNKGJN/I'MbTcMbV-M[W[M;XZLXYSL*ZEK3[,J4[HI/[[G_]1ER]:CD]7AF]'?([0;>Z99)Y46[W13Ra#77TNM6=N@51M]43M$3IK]34JK38I83TH)4FG&5IF46XEX8,ET9=F(:DFS;=GQ;aH^<-J1;[KT;%M-9RN.a#77Q@46=@'51?D43>K3I=D34<338:`3T9P4F8M5I7[6X7?8,7;9=7P:D8;;=98;a:D<-;[;N=Y:M?,95?ca#7C$:)AP9^@E99?G8A>]79>H6(>L4U?(3F?Z2C@^1QB+15C?11DP1EEX20FP3.G449G@5NG.71F78LDK9Wa#7N8@4M$@'KX?DJZ>KJ/=DI[<3I`:`J;9PK-8ML07[M?7?NR7;P#7PQ+8;R#98RG:DRS;XRA=<QJ>VO_?bb#1:Q+CK5+CN_-17%-14<.aQG.aSN0O250O0F2=?72=>Q4,/)4,-Y5[>P5[b#'FP2=U:2=V]4,G64,b#+G45[X'5[Y/7IPW7IR=98Z%98ZS;&RJ;&b#),W7I507I3J98+b98+3;&3>;&b#':17I>S7I?Q98;V98b#'G17IKV7IJ098F298b#%<$;&J$;&b#)*L<U3=<U3N>D*0>D)[@25a@2b#);a<UJ#<UJ5>D;P>D99@2LG@2b#)RH<U[9<U[S>DR6>DOa@2]-@2b#%)LAb]9Abb#%)KCP];CPb#+)YE>].E>[[G-;FG-;cH][9H]Z<JJ;bJJb#)*,G-3ZG-3=H]*IH]+0JJ3?JJb#3+_L93CL94LN(,XN(-`OVDGOVCZQE/4QE0ZS4CNS4C4Tc2UTc5.VQB4VQ@KX@82X@b#%;[L9XJL9b#%:QN(FTN(
plane a#[X-U)X0UHX'U`Qa](QO]4QH]6Q(]2PP[^DGIP=EPQ=EW?=BWT=<Wa90],8X]88O]888].8$[T4(Q_*/Mb)`MW)NM=)NM6)XLY.&HJ.2HD.GHA55HA<7A?**56)S4^)O4G)X4./].'0:-U0D-T0Y-XGK6*P6-@Q1,OR2,,S8+WTA+PUJ+WVP,,WP,OXI-=Y7.6YZ/6Z/0<Z61EZ/2NYZ3TY74TXF5PO]>;b#9Q$-FW_-FY;/4O1/4MB1#Z+1#Y_2RKS2RJ%4@X_4@W86/,;6/.b7_UI7_SZ9L1F9L4,;;R,;;P==*6R=*98>XP4>Xb#%/?/43K/4b#%-Q1#8<1#b#%,#2R=,2Rb#%*64@A]4@b#9;(@GP;@GQ#B5;4B5:AD$QKD$R4ES8RES7$GAR]GASDI0./I0,AJ`BIJ`@ZLM*SLM,<N<?+N<=MP+0QP+4<QY=MQYb#7E`J`T,J`TULMG)LMH3N<U=N<V%P+I<P+JFQYVMQYW5SHKPSHLZU6W_U6V2W%N#W%O-XTTDXTRVZBP7ZBb#%5(SH=MSHb#%5TU6=MU6b#)6@W%=>W%;YXT7-XT7YZB:*ZB
pointer a#GYQVKV0Z$U>Z4THZ*T#YQD(IV>=XI>$Y3=5Y]<*Z4:`Z,:5YV9_YC9KY+92X8+Z/<+Q.F+U-W,'-*,D,D-*,'-W+U.F+Q/<+ZX491Y>9_Z*:cZ3;OZ%<`Y5=bXH>=IVD)Y^T2Z0TWZ5U>Z+V$b#%,9-F35-Fb#%,)/48F/4b#%,M0b=V0bb#%-12OC'2Ob#%-U4=H74=b#%.96+MH6+b#%.]7YRX7Yb#-/@9GWZ9GYT;50$;50H=#Y<=#VL>P1,>P1P@>R.@>b#?24B,MPB,K%CZ2XCZ3<EHK1EHL3G63`G64CI$MbI$ONJR5'JR5KL@BRL@B(N-6/N-6SO[A>O[@TQI77QI7[S7@*S7?@U%8>U%8cVS>UVS=cXA9QXAb#3GBL@Q<L@S*N-I/N-J^O[TWO[VEQILKQIN9S7X3S7Y[U%P'U%QUVSXXVSW&XASCXA
save a#9W>+P7J+P6W+V6-,(5D,G,<5Q+[6H+P7L+PW>+`XI,DYB-=Z'.HZ6W>Z6XIZ'YBYBZ'XIZ6W>Z5.1Z)-?YB,DXI+`a#;BbRS@1R9=NQ,;IO3:,LX9@J*9IG6:FDL<1B<>B@PA+?TC`?KFN@7I(ASJbCYL.F;LHI)LEJ.KZLVJbNBIUO`H8Q+FNR$D[RGa#-OM6]O38*N+8`M;9&8D9&758M6A7D696U69-)OM-)b#%OE-EYI-Eb#%3H/36A/3b#%OE/3Z:/3b#%1Z0b6A0bb#%OE0bZ=0bb#%0,2O6A2Ob#%OE2OZ=2Ob#%.?4=6A4=b#%OE4=Z=4=b#%,Q6+6A6+b#%OE6+Z=6+b#%+T7Y6A7Yb#%OE7YZ=7Yb#%+H9GZ=9Gb#%+H;4Z=;4b#%+H<cZ><cb#%+H>PZ>>Pb#'+H@>>(@>;VB,+HB,b#%GY@>Z>@>b#%J+B,Z>B,b#'+HCZ:DCZ9^EH+HEHb#%K<CZZ>CZb#%L+EHZ>EHb#%+HG69MG6b#%L<G6Z>G6b#%+HI$9II$b#%L>I$Z>I$b#'+HJR9IJR9YL?+HL?b#%L?JRZ>JRb#%L-L?Z>L?b#'+HN-:>N-;CO[+HO[b#%KIN-Z>N-b#%JAO[Z>O[b#%+HQI=GQIb#%HBQIZ>QIb#%+HS7Z>S7b#%+HU%Z>U%b#'+PVSZ6VSYIXA,=XA
scroll a#ZZ&NWYMNMV0NJV-1_UM/^U%.ST0-RRE,CQ9,$O2+P+Q+R*?+c(I,Z'(.2&9/8%X0G%H1Y%P3^&(4b&^64'X7.(.77(G75(Q7/([7#(`6X(]6@'S5(&c3;'$1F':0=(A.R)=-b+8-.-=-..F-E05.N1A0@1Z2>1^T(2=V)3$W33ZX45EYC6PYc8XZ6U<Z6WDYcXPYCZ9X5[EVN]1TU]6RQ]%QH[5P+a#3<P9>Ma9AO/9cP+:_PL<.PL=HOT?1NI@$M=@3<-@0:_?O9c>S9A=C9A<):9:?;D9Ma#49=E'9KCX:HB@;MAX<QALN$AOONBGP@CRPPE'P@F;OPGBNIH2M=HA<2H?;+H%:0G49JF2a#1UGX^;QX^=1UB=AT9=CR[<_P%YEP%ZMQXZcS<ZSU#Z7V&Y;W7X(X4VIXVb#)/C-ES&-ETV/311/31P0bUQ0bb#%1R2OV-2Ob#%1R4=V54=b#%1S6+V56+b#%1S7YV57Yb#'1S9G:S9G9I;41S;4b#%O69GV59Gb#%PD;4V6;4b#%1S<c9I<cb#%PD<cV6<cb#%1S>P9J>Pb#%PC>PV6>Pb#%1S@>V6@>b#'1SB,:1B,9ICZ1TCZb#%O]B,V6B,b#%PDCZV6CZb#%1TEH9IEHb#%PDEHV6EHb#%1TG69RG6b#%P<G6V7G6b#%1TI$V7I$b#%1TJRV7JRb#%1TL?V7L?b#'1TN-V7N-Z8O[1TO[b#%1UQI=<QIb#)1^S7=@S7=%U%28U%34VS<HVSb#%5$XA<UXA
settings a#^^_>#^X=T^>=:U18OU//<U+/&U$.YSa-`PO+VM-*+KY)NKJ)NK6)UC#.>:P)U:;)N:.)M7K*K4S,*2(-_0`.c0W/A0T8P(E==(3=K(,=W'U?X'IB;'MD_'bG@(*H+(<HD0TM70VVK0ZVb0cW/1EWN4RY]8Y[]:-]9:;]9:P]1C#WHK6]1KK]8KX]8N;[;Q3Y]S_X(U'W$U/VEU2M6^AHI^SH;^ZH/_6EE_=C#_5@@a#;BbNL?KN,<ELO:#J<83G@7=D,7H@R8R=D:T:T=D8R@R7HD,7=G@83J<:#LO<EN,?KNLBbN=E4MSG@LNIAK2K2IALNG@MSE4N=b#)7%+A<P+A?P-,4--,1].XT..Xb#'I6+AN_+AQW-,F6-,b#%0R0DU50Db#%0N2/U82/b#%0N3[U83[b#%0M5FU85Fb#%0M72U972b#-0L8_<;8_:6:I.@:I+D<59&<584=a(O=a'_?L7O?Lb#-IF8_U98_WG:IKK:ILb<5ZD<5^4=aMT=aN1?L_)?Lb#%'LA77JA7b#%NAA7_9A7b#%'DC#7GC#b#%NCC#_AC#b#/'NDO7FDO7UF:']F:(LH&80H&9)IQ+CIQ.?K=:9K=<7M)0LM)b#%NBDO_8DOb#-N7F:_'F:^7H&MWH&M#IQZBIQWEK=KRK=IQM)U:M)b#%0MNTU9NTb#%0MP@U9P@b#%0NR+U8R+b#%0NSWU8SWb#+0PUCU4UCT*W.1UW.4-XZ?PXZ<PZE7+ZEb#'F6XZQYXZNaZEI6ZE
shoe a$(];DFU8B3IOF<GbF2FYEEF(DCETC8EZB+FL@NG^?XLM>*L9>7L3>RLF?5K.>IJ/=XJ6=YCC@2AP@&@4>_?P=S?I<E@*;$@c:'F`7UF`7UF[8%F26DF<6H?;9&=H8Y<-7R;H6F;A58;c3X<Z2[CX01CR04CN0<CN0=B>-?AS,BA-,&@?+U?N+Q>W+^+G2]*L3>*$4.)S4W)L5J)LS9)UT2*+Tb*LUE+LV',CV/`NV/aIV'b%U[bPU;c/TRc@T#cDM*c4JbbGI$a=G5_ZEX^PE*a#'b+TV+&TV+&Mbb+Mbb#';F-DA^-DBW/16]/1b#%230^@Z0^b#)-I2I<=2I;K45*I45)L5b;M5bb#%)D7M;O7Mb#')D99AN99?W;%)D;%b#%)D<R?R<Rb#')D>>?T>>@_@*)D@*b#%)DAVE^AVb#%)DCBE`CBb#%)DE.F&E.b#'N8E.]QE.`/FZ)DFZb#')DHGaPHGbPJ3)DJ3b#%)DK`c7K`
sparkles a#=C#,6CV,GDC-CHN8UJ@;FM1=8X7A>YAC#X7DHM1HNJ@J@HNM1DHX7C#YAA>X7=8M1;FJ@8UHN-ODH,EC#-OA>8U=8;F;F=88UAC-CB0,Gb#9AP.%D6.%E$/Q@c/Q@;1<EK1<F33'?S3'?+4SF[4SGB6>>D6>=]8*H*8*HU9U=19U<,;AIZ;AKc=,:$=,5_>XP(>Xb#+1;@CTK@CX4B.-RB.-TCZX2CZTEEE1AEEb#96$G1OcG1K_H]:(H]<.JHIXJHHTL3=2L3=^M`H)M`GBOJ>DOJ?,Q5FZQ5F2Rb?TRb@<TLEJTLE#V8A#V8A]X#D*X#
star a#K^6>PQ2I*TcY/TWZDT?[0SY[VS*]/R8]8Q$](C#SD4`]*4+]736]52D]$1[[F1/ZA1$Y/4UI*(9>8'Q=,'K<:'S;I(>:?)%9a)W9L:/84@E)%A>()BK'LC='LD0'[D^(9E?(cKV84[K9F]`9b^]:Y_3;F_;<7_*=Hb#7@Z)@E-)@Eb+,@$+,?7,XFN,XG;.E>J.E=^01H(01HU1^=01^<C3JIB3JJ056;V56;(6cJ^6cNV8O778Ob#5)::;]J:;_(<''b<'(D=T^<=T[J?@*@?@,=A,YMA,WOBY.:BY07DEURDESTF124F140G_QVG_b#%4CIJQDIJb#74?K6QHK6QbM#4&M#3LNOR:NORTP;33P;2ZR(S-R(SFSTD;STG,U@S`U@T9W-I^W-LNXYTRXYT9ZEO@ZEb#-2@STAKST>ZU@2'U@1MW-<)W-97XY14XY1TZE6FZE
sword a#TYB+PI5+PHc+SHC,*73BF31>M2C>81P>00^>800>M-IA.-(AZ,SBa,UCQ-'DA-IE04,KR+&TX*<UW*.VZ*<W`*WXL-+Zb-Y[D.H[T/P[T0>[D1-Zb:4Q[A(XMACX`B5Y1C'Y3D,X_DYX=F`V7GBUGGNU+GVT6GOSEG+RCC?NTY[=DZ3=$Z6<QZ5,5Z/,'Z&+[YY+Sa#1X^<BB?MT=XI.KR;0K[:QKY:DKR::K5:+K):+JY:1<XH.82CGID-)X^-)b#%/2@74.@7b#%-GB%8VB%b#1-*CR9(CR9:E?.HE?05G-;'G->WHZ2#HZ30JG>FJG@/L533L52LMcDCMcb#10_OOD6OOE6Q</1Q<-DS*85S*6GTW+VTW*AVD4ZVD3-X2+,X2,XY`1?Y`b#)<3S*G#S*G?TW=bTW?OVDEcVD
target a#CC#+S>A,/:)-D6(/N2G2G/N6(-D:),/>A+SC#,/GE-DK^/NO_2GS?6(V8:)XB>AYWC#Z3GEYWK^XBO_V8S?S?V8O_XBK^YWGEZ3C#YW>AXB:)V86(S?2GO_/NK^-DGE,/a#AC#0=?,0W;?2$8(3a5/6G2^9P17=30DA'0DD`17HS2^L65/O?8(R&;?Sc?,U/C#UIFZU/JGScM_R&PWO?S)L6TOHSUBD`UBA'TO=3S)9PPW6GM_3aJG2$FZ0Wa#5C#:E@*;&=F<D;M>T:MAE:MDA;MG2=FIB@*JaC#KAE]JaH@IBJ9G2K9DAK9AEJ9>TH@<DE];&b#;;.-HJX-HN//67W/6551#=71#912Q302Q1N4?6S4?4]6,046,/.7Z3L7Z2H9H.39H-=;51W;511=#,]=#,:>Q0Z>Q0L@>,$@>b#5HO1#PQ1#RV2QLU2QO34?T84?UR6,Q*6,R:7ZVX7ZWS9HS>9HT/;5XI;5Y*=#TU=#U,>QYL>Qb#3=V=#H0=#IL>Q<:>Q;;@>JK@>K3B,:SB,:SCZK3CZJKEH;;EH<:G5ILG5H0I#=VI#b#%U:@>Yc@>b#%+YB,0LB,b#%U:B,Z-B,b#%+YCZ0LCZb#%U:CZZ-CZb#;,$EH0LEH0ZG5,:G5,]I#11I#1WJQ-=JQ.3L>2HL>3LN,/.N,04OZ4]OZ6SQG1NQG30S591S5=7U#55U#7WVPN/VPJXX>;.X>b#%U:EHYcEHb#5U,G5YLG5Y*I#TUI#T/JQXIJQWSL>S>L>R:N,VXN,UROZQ*OZO3QGT8QGRVS5LUS5HOU#PQU#
tree a#3C#+'K@95F]95OcG'JXG'T/U9DIU9DI]QC#]QA=]QA=U91WU9;.G'6$G'?*95:F95b#MAU/VD1/VE<1T@J1T??3RFG3RGR5P>45P=)7NH^7NG+7NG+9L>[9L><;JGJ;JH)=H=^=H<I?FI=?FJPAD;6AD:#CCL#CCM7EA8OEA:`EA:`G?K'G?KFI=:@I=9bK;L%K;M8M98NM97<O7NJO7O^Q56)Q54WS3Q/S3RBU13DU1b#%C#+ZC#]I
trash a#PYA/WMc/WMa+`MT+#M=*+L[)9L1(OK>(-JI'WI''I<`'I;='W:H(-9U(O9+)98K**8,+@7b/W,E/W,,/]+_0%+U03+Q0C+U0T+[0_,91./W12/WW>0&XI0KYB1DZ'2OZ6S7Z6TBZ'U;YBUaXIV/W>V/10YA10YV1,Z,0ZZ40?Z103Z(0%YZ/]a#4@3M=@$NI?4OP>-P@<XPP;DP@:=OP9MNI9>M=9A<-9c:_:_9c<.9A=H9A?1:9@$;D@3<Pa#4LHM=L9NIKIOPJBP@I.PPGYP@FROPEcNIESM=EV<-F7:_G39cHC9AI^9AKG:9L9;DLH<Pa#-LH/W9:/W9G+2:J)S<.)$IT)$J[)>KV*/L<+1LH,5b#%/O1VV71Vb#%/O3BV73Bb#%/O5.V75.b#%/O6YV76Yb#%/O8EV78Eb#'/O:19a:19I;]/O;]b#'?O:1F5:1E_;]@+;]b#%L$:1V7:1b#%L@;]V7;]b#%/O=H9H=Hb#%@+=HE^=Hb#%L@=HV7=Hb#%/O?49H?4b#%@+?4E^?4b#%L@?4V7?4b#%/O@`9H@`b#%@+@`E^@`b#%L@@`V7@`b#%/OBK9HBKb#%@+BKE^BKb#%L@BKV7BKb#%/OD79GD7b#%@+D7E]D7b#%L@D7V7D7b#%/OF#9GF#b#%@+F#E]F#b#%L@F#V7F#b#%/OGN9GGNb#%@+GNE]GNb#%L@GNV7GNb#%/OI:9GI:b#%@+I:E]I:b#%L@I:V7I:b#%/OK&9FK&b#%@+K&E[K&b#%L@K&V7K&b#%/OLQ9FLQb#%@+LQE[LQb#%L@LQV7LQb#'/ON=9FN=:*P)/OP)b#'@+N=E[N=F?P)?GP)b#%L@N=V7N=b#%K]P)V7P)b#%/OQTV7QTb#%/OS@V7S@b#%/OU,V7U,b#'/XVWV.VWUAXC0EXC
user a#K]4Y][cZ.[BZ6*@Z6*.Z3)VYc)PYX)NYM)WY,+UV-,]TT/=R,0QQ$3JN`6OM3<,K)6#E^3*A.1^;S2B624W1/8K--=E*FC#)MHA*FM;--Q/1/SD62T);SR]A.P#E^IZK)O7M3R<N`U5Q$VIR,Y)TS[5WO]4Y8]7YUb#3<V+BI0+BL@-19F-17M.`N9.`Oc0N6$0N4M2=Q92=R,4,3Z4,3'5ZR`5ZSK7I2;7Ib#%2/98SW98b#52#;&T#;&SP<U26<U2O>DS7>DR_@23(@24*AbQ]AbPXCP5.CP63E>OSE>MPG-86G-::H]KLH]b#5:QJJK5JJK[L9:+L960N(OVN(RPOV36OV0_QEU(QEV`S4/'S4-=U#XIU#YaVQ+bVQ*XX@[2X@
users a#FK-U$K6UAK1UVJcV&JAV/$[V/$HV,$3U^$*UH$-U/%3SI'(QB).OI*LND-'M(1IK),LFD*BBJ)M>1*49V,15U/82H360E7P/W<*0E@'2HC/5UE,9VER>1D^BJBSFD=XK'C-MEF2OJHaR-a#SbSTc`ER,]XOIYSMDT7K$X+G[YXEY[*CE[`A%]5>=]+;T[A90Z:6VXW4MV]2XTM1=R00>OJ/_Lb/^J<0<H&1<H+10H(0[I[3HK46GL.9SLG=%L?@8KVCHJLFNI*I=I*I1I+I2K2J[M9LZO3O%PGPVQ=R-Q]S>R,TTR+VAR%V2R$V1Q]V/b<V-bGV)bYUTb^U?b#A2-1M=21M@+3</53<-H5+AW5+C56Z,*6Z+48ID+8IDc:8*>:8*$<'E<<'EK=V)U=V*%?EE:?EE&A4*:A4+.C#D1C#C4DR,+DR-;FAB%FA@-H0/3H00;I`?$I`b#/I,1MT)1MVP3<J/3<K#5+XE5+YW6ZKH6ZL(8IZU8I[G:8L5:8b#%L><']#<'b#%L?=V]5=Vb#1L=?E](?E[HA4L8A4L&C#Z_C#YbDRKNDRK%FAXMFAV^H0J4H0J[I`UKI`b#//^KN?BKNAVM=-DM=*OO,DJO,FWP[(FP[&URJHMRJJ$T9%6T9b#/LZKNV,KNX<M=NDM=O`O,[1O,^=P[Q+P[QZRJ`4RJaJT9R$T9
x-circle a#CC')L;L*S4_-_/=2_+H96)U@D*,G`,LNa1(T_7&Y:>'[ZEB]1LPZ>S(VIX(Q([3J:]:B`]2@D[Z>'[4;LZ>96Y:7&X(4_VI2_T_1(S(/=Q(-_Na,LLP+HJ:*RG`*,EB)Ta#DMQH^N<I^NNK5N*M,LJN;K1NMI^N<H^MQC#GW<LN+:YNN9AN<89MM7JLE78K-7[I:>/C#7_<O7=;@7=:*7_8[8_7[:U77<L7[C#>/I:7[K177M(7[N(8[NI:*NI;@N(<OGWC#b#5;3+?K*+?NT-+7P-+4S.VQ;.VSA0A2]0A1&2-U02-VN3X/;3X.:5DW^5DX_7/-:7/,:8Z7G8Zb#)><8ZGJ8ZE_:F@(:FAT<1D2<1b#'N?8ZYW8ZZG:FNA:Fb#%+A:F7E:Fb#++&<17E<18<=^*K=^*0?H:&?H;QA3)UA3b#)NA<1[-<1[L=^MJ=^Ka?H]$?Hb#%J5A3]4A3b#')YB`=<B`;YDJ)_DJb#/HJB`]5B`]%DJJ.DJKZF6[UF6[EGbMEGbNBIL[/ILZ<K8NAK8b#)*#F6:/F68DGb*@Gb+'IL7EILb#+A]ILD(ILETK8@0K8>DM#G?M#I]NO<(NOb#%+MK87DK8b#5,3M#7GM#9@NO-'NO.6P:X#P:VCR%/FR%0VSQTcSQSAU<2IU<4ZW(Q6W(NCXS7+XS;4Z>K5Z>b#'N<M#YIM#XVNOLFNO
zap a#<WbAD;;a-;(a;:Ya?:Ma>:3a-:-a#:*`T>(KN.-EM-XE7-UE,-UDb.'D?JI%[K'%IKB%JKL%OKT%XK]&5G_:8WX@9X-@NX/@UX+A4b#5H8)'K0)'J[*RFT*RE0,>JF,>J0.)CL.)B(/TI[/TIF1?@D1?>a3*I13*H[4V=;4V;W6AHF6Ab#%:38,H:8,b#)8O9WH79WIV;B7+;B5G=-N2=-b#%4#>YRN>Yb#+2?@DW*@DVLB/0[B//7CZU(CZSDEE/$EEb#'3@G1QaG1P<H]7]H]b#'<7JGNWJGM3L2=NL2b#7=LM^KOM^J+OI=?OI=*Q4HGQ4G#R`<UR`<@TJE?TJC[V5<*V5;UWbB7Wb@SYL;@YL;+[7?/[7=K]c:V]c
]==], "([%a%-]+) (%C+)") do ICON_LINES[name] = lines end
local function savedLines(s)
	local out, i = {}, 1
	local function num()
		local a, b = string.byte(s, i, i + 1)
		i = i + 2
		return (a < 92 and a - 35 or a - 36) * 64 + (b < 92 and b - 35 or b - 36)
	end
	while i <= #s do
		local closed = string.sub(s, i, i) == "a"
		i = i + 1
		local n = num()
		local pts = table.create(n)
		for k = 1, n do
			local x = num()
			pts[k] = { x * 26 / 4096 - 1, num() * 26 / 4096 - 1 }
		end
		out[#out + 1] = { pts, closed and EDGE_W or FILL_W, closed }
	end
	return out
end
local function svgShapes(src, sw)
	local out = {}
	local function put(s) out[#out + 1] = s end
	for tag, attrs in src:gmatch("<(%a+)(.-)/>") do
		local a = {}
		for k, v in attrs:gmatch('([%w%-]+)="([^"]*)"') do a[k] = v end
		local function n(k) return tonumber(a[k]) or 0 end
		if HAS.path then
			local d = a.d
			if tag == "circle" then
				local cx, cy, r = n("cx"), n("cy"), n("r")
				d = ("M%g %ga%g %g 0 1 0 %g 0a%g %g 0 1 0 %g 0z"):format(cx - r, cy, r, r, 2 * r, r, r, -2 * r)
			elseif tag == "rect" then
				local x, y, w, h, r = n("x"), n("y"), n("width"), n("height"), n("rx")
				d = ("M%g %gh%ga%g %g 0 0 1 %g %gv%ga%g %g 0 0 1 %g %gh%ga%g %g 0 0 1 %g %gv%ga%g %g 0 0 1 %g %gz"):format(
					x + r, y, w - 2 * r, r, r, r, r, h - 2 * r, r, r, -r, r, 2 * r - w, r, r, -r, -r, 2 * r - h, r, r, r, -r)
			end
			for _, p in ipairs(parsePath(d or "")) do
				local pts = simplify(p.pts, 0.04)
				if p.closed and #pts > 2 and dist(pts[1][1], pts[1][2], pts[#pts][1], pts[#pts][2]) < 0.02 then table.remove(pts) end
				out[#out + 1] = { pts, sw, p.closed, true }
			end
			attrs, tag = "", ""
		end
		local filled = a.fill == "currentColor"
		local stroked = a.stroke ~= "none"
		if tag == "circle" or tag == "ellipse" then
			local cx, cy = n("cx"), n("cy")
			local rx, ry = n("r"), n("r")
			if tag == "ellipse" then rx, ry = n("rx"), n("ry") end
			if filled then
				local e = stroked and sw / 2 or 0
				put({ "dot", cx, cy, rx + e, ry + e })
			elseif stroked then
				put({ "ring", cx, cy, rx, sw })
			end
		elseif tag == "rect" then
			local x, y, w, h, r = n("x"), n("y"), n("width"), n("height"), n("rx")
			if filled then
				local e = stroked and sw / 2 or 0
				put({ "rect", x - e, y - e, w + e * 2, h + e * 2, r + e })
			elseif stroked then
				put({ "box", x, y, w, h, r, sw })
			end
		elseif tag == "path" then
			local subs = parsePath(a.d or "")
			if filled then
				for _, s in ipairs(fillShapes(subs, a["fill-rule"] == "evenodd")) do put(s) end
			end
			for _, s in ipairs(subs) do
				local p = s.pts
				local count = #p
				if s.closed and count > 2 then count = count + 1 end
				for k = 1, count - 1 do
					local q1, q2 = p[k], p[(k % #p) + 1]
					if stroked then
						put({ "line", q1[1], q1[2], q2[1], q2[2], sw })
					elseif filled then
						put({ "edge", q1[1], q1[2], q2[1], q2[2] })
					end
				end
			end
		end
	end
	return out
end
local function drawLines(holder, polys, px, color, alpha)
	local parts = {}
	local P = Path2DControlPoint.new
	for _, l in ipairs(polys) do
		local pts = l.cp
		if not pts then
			pts = {}
			for i, p in ipairs(l[1]) do pts[i] = P(UDim2.fromScale(p[1] / 24, p[2] / 24)) end
			if l[3] then
				pts[#pts + 1] = pts[1]
				pts[#pts + 1] = pts[2]
			end
			l.cp = pts
		end
		local o = Instance.new("Path2D")
		o.Thickness = math.max(l[2] * px, l[4] and 1.4 or 0.6)
		paint(o, "Color3", color)
		paint(o, "Transparency", invA(alpha))
		o:SetControlPoints(pts)
		o.Parent = holder
		parts[#parts + 1] = { o, "Color3", "Transparency" }
	end
	return parts
end
Mochi._drawn = 0
function Mochi._iconsInSight(sf)
	local S, icons, seen, waiting = {}, {}, -1, false
	function S.scrolled()
		if seen ~= Mochi._drawn then S.changed() end
		local top = sf.CanvasPosition.Y
		local bottom = top + sf.AbsoluteSize.Y
		for _, e in ipairs(icons) do
			local v = e.free or e.y + e.h > top and e.y < bottom
			if e.v ~= v then
				e.v = v
				e.d.Visible = v
			end
		end
	end
	function S.look()
		if seen ~= Mochi._drawn then
			seen, icons = Mochi._drawn, {}
			for _, d in ipairs(sf:GetDescendants()) do
				if d.Name == "IconDrawing" then icons[#icons + 1] = { d = d, at = d.Parent, v = d.Visible } end
			end
		end
		local y0 = sf.CanvasPosition.Y - sf.AbsolutePosition.Y
		for _, e in ipairs(icons) do
			local o = e.at
			while o and o ~= sf and o.Visible do o = o.Parent end
			e.free = o ~= sf
			e.y, e.h = e.at.AbsolutePosition.Y + y0, e.at.AbsoluteSize.Y
		end
		S.scrolled()
	end
	function S.changed()
		if waiting then return end
		waiting = true
		Mochi._nextFrame(function()
			waiting = false
			if sf.Parent then S.look() end
		end)
	end
	sf:GetPropertyChangedSignal("CanvasPosition"):Connect(S.scrolled)
	sf:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(S.changed)
	sf:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(S.changed)
	return S
end
local iconCache = {}
function iconShapes(name, sw)
	if not (ICONS[name] or ICONS_SOLID[name]) then name = "circle" end
	local key = name .. "|" .. (sw or 0)
	local hit = iconCache[key]
	if hit then return hit end
	local solid = ICONS_SOLID[name]
	local out
	local ok, err = pcall(function()
		if solid and HAS.path and ICON_LINES[name] then
			out = savedLines(ICON_LINES[name])
		elseif solid then
			local k, ox, oy = 24 / 230, 13, 13
			if solid:sub(1, 1) == "@" then
				k, ox, oy, solid = 1, 0, 0, solid:sub(2)
			elseif name == "discord" then
				k, ox, oy = 24 / 576, 0, -32
			end
			local subs = parsePath(solid)
			for _, s in ipairs(subs) do
				for _, p in ipairs(s.pts) do p[1], p[2] = (p[1] - ox) * k, (p[2] - oy) * k end
				s.pts = simplify(s.pts, 0.2)
				local p = s.pts
				if #p > 2 and dist(p[1][1], p[1][2], p[#p][1], p[#p][2]) < 0.02 then table.remove(p) end
			end
			out = fillShapes(subs, true)
			for _, s in ipairs(subs) do
				local p = s.pts
				for i = 1, #p do
					local a, b = p[i], p[i % #p + 1]
					out[#out + 1] = { "edge", a[1], a[2], b[1], b[2] }
				end
			end
		else
			out = svgShapes(ICONS[name], sw or LINE_W[name] or 2.1)
		end
	end)
	if not ok then
		warn("[Mochi] icon " .. tostring(name) .. " didn't build: " .. tostring(err))
		out = HAS.path and { { { { 5, 12 }, { 19, 12 } }, 2.1, false, true } } or { { "ring", 12, 12, 8, 2.1 } }
	end
	iconCache[key] = out
	return out
end
function Icon(parent, name, size, color, opts)
	opts = opts or {}
	local f = frame(parent, { Size = UDim2.fromOffset(size, size) })
	local parts
	local shapes = iconShapes(name, opts.Stroke)
	local I = { Frame = f }
	f = frame(f, { Name = "IconDrawing", Size = UDim2.fromScale(1, 1) })
	Mochi._drawn = Mochi._drawn + 1
	local under = nil
	if name == "click" then
		local at = frame(f, { Position = UDim2.fromScale(0.28, 0.28), Size = UDim2.fromScale(0.74, 0.74) })
		local px, arrow = size * 0.74 / 24, iconShapes("pointer")
		under = HAS.path and drawLines(at, arrow, px, color or "text", opts.Alpha or 1) or draw(at, { 0, 0, 24, 24 }, px, arrow, color or "text", opts.Alpha or 1)
	end
	if HAS.path then
		parts = drawLines(f, shapes, size / 24, color or "text", opts.Alpha or 1)
	else
		parts = draw(f, { 0, 0, 24, 24 }, size / 24, shapes, color or "text", opts.Alpha or 1)
	end
	for _, p in ipairs(under or {}) do parts[#parts + 1] = p end
	function I.SetColor(c, t)
		for _, p in ipairs(parts) do paint(p[1], p[2], c, t) end
	end
	function I.SetAlpha(a, t)
		for _, p in ipairs(parts) do paint(p[1], p[3], invA(a), t) end
	end
	return I
end
for k in pairs(ICONS) do ICON_NAMES[#ICON_NAMES + 1] = k end
for k in pairs(ICONS_SOLID) do ICON_NAMES[#ICON_NAMES + 1] = k end
table.sort(ICON_NAMES)
end
local function center(o, x, y)
	o.AnchorPoint = C
	o.Position = UDim2.new(x or 0.5, 0, y or 0.5, 0)
	return o
end
local BOX = { 0, 0, 64, 58 }
local EYE = hex("#2b1b2b")
local MOUTH_FILL = hex("#7a2b4a")
local BLUSH = hex("#ff8fbf")
local DROP = hex("#8fd0ff")
local function isAlive(o)
	return o.Parent ~= nil and o:FindFirstAncestorWhichIsA("LayerCollector") ~= nil
end
local function newMascot(parent, w, mood, pal)
	local h = math.floor(w * 58 / 64 + 0.5)
	local px = w / 64
	local M = { looking = false, talking = false, mood = nil }
	local root = frame(parent, { Size = UDim2.fromOffset(w, h) })
	local body = frame(root, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(1, 1) })
	M.Root, M.Body = root, body
	draw(body, BOX, px, { { "line", 32.5, 11, 39.5, 4.5, 5.5 } }, pal and pal.leaf or "leaf")
	local function bodyShapes(e)
		return {
			{ "rect", 6 - e, 18 - e, 52 + e * 2, 37 + e * 2, "full" },
			{ "dot", 32, 33.25, 21.25 + e, 21.25 + e },
		}
	end
	local e = ((pal or CUR).light and 1.6 or 1) / 2
	draw(body, BOX, px, bodyShapes(e), pal and pal.rim or "rim", pal and pal.rimA or "rimA")
	draw(body, BOX, px, bodyShapes(0), pal and pal.knob or "knob")
	draw(body, BOX, px, { { "dot", 16.5, 41.5, 4.2, 2.4 }, { "dot", 47.5, 41.5, 4.2, 2.4 } }, BLUSH, 0.75)
	local face
	local function mouthBox(b)
		local f = frame(face, {
			AnchorPoint = C,
			Position = UDim2.fromScale((b[1] + b[3] / 2) / 64, (b[2] + b[4] / 2) / 58),
			Size = UDim2.fromScale(b[3] / 64, b[4] / 58),
		})
		M.mouth, M.mouthSize = f, f.Size
		return f
	end
	local function build(m)
		if face then face:Destroy() end
		face = frame(body, { Size = UDim2.fromScale(1, 1) })
		M.eyes, M.mouth, M.look = nil, nil, nil
		if m == "normal" then
			local look = frame(face, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, M.looking and 3 / 58 or 0) })
			M.look = look
			local eyes = draw(look, BOX, px, { { "dot", 23, 35, 2.6, 3.2 }, { "dot", 41, 35, 2.6, 3.2 } }, EYE)
			M.eyes = {}
			for _, p in ipairs(eyes) do
				M.eyes[#M.eyes + 1] = { f = p[1], size = p[1].Size }
			end
			local b = { 27, 38.5, 10, 4.5 }
			draw(mouthBox(b), b, px, {
				{ "line", 28.5, 40.5, 30.25, 41.7, 2 },
				{ "line", 30.25, 41.7, 32, 40.5, 2 },
				{ "line", 32, 40.5, 33.75, 41.7, 2 },
				{ "line", 33.75, 41.7, 35.5, 40.5, 2 },
			}, EYE)
		elseif m == "happy" then
			draw(face, BOX, px, {
				{ "line", 19.5, 36, 23, 33.6, 2 },
				{ "line", 23, 33.6, 26.5, 36, 2 },
				{ "line", 37.5, 36, 41, 33.6, 2 },
				{ "line", 41, 33.6, 44.5, 36, 2 },
			}, EYE)
			local b = { 27, 39, 10, 5 }
			draw(mouthBox(b), b, px, { { "rect", 28.3, 39.8, 7.4, 3.6, "full" }, { "rect", 28.3, 39.8, 7.4, 1.8, 0.4 } }, MOUTH_FILL)
		elseif m == "worried" then
			draw(face, BOX, px, {
				{ "dot", 23, 35.5, 2.4, 3 },
				{ "dot", 41, 35.5, 2.4, 3 },
				{ "line", 19, 29.5, 25.5, 27.3, 2 },
				{ "line", 45, 29.5, 38.5, 27.3, 2 },
			}, EYE)
			local b = { 29, 39.5, 6, 6 }
			draw(mouthBox(b), b, px, { { "dot", 32, 42.5, 1.9, 2.2 } }, EYE)
			draw(face, BOX, px, { { "dot", 51, 25.2, 2.3, 2.3 }, { "rect", 49.7, 20.9, 2.6, 2.6, 0.4, 45 } }, DROP)
		elseif m == "sleepy" then
			draw(face, BOX, px, { { "line", 20, 36, 26, 36, 2 }, { "line", 38, 36, 44, 36, 2 } }, EYE)
			local b = { 29, 39.5, 6, 5 }
			draw(mouthBox(b), b, px, { { "dot", 32, 42, 1.5, 1.2 } }, EYE)
		else
			draw(face, BOX, px, { { "dot", 23, 36, 2.4, 2.8 }, { "dot", 41, 36, 2.4, 2.8 } }, EYE)
			local b = { 27, 41, 10, 4.5 }
			draw(mouthBox(b), b, px, {
				{ "line", 28.5, 44, 30.4, 42.8, 2 },
				{ "line", 30.4, 42.8, 33.6, 42.8, 2 },
				{ "line", 33.6, 42.8, 35.5, 44, 2 },
			}, EYE)
			draw(face, BOX, px, { { "dot", 21, 44.4, 1.4, 1.4 }, { "rect", 20, 40.6, 2, 2, 0.3, 45 } }, DROP)
		end
	end
	function M.Pop()
		seq(body, {
			{ 0.15, { Size = UDim2.fromScale(1.2, 0.82), Position = UDim2.fromScale(0.5, 1) } },
			{ 0.15, { Size = UDim2.fromScale(0.94, 1.08), Position = UDim2.new(0.5, 0, 1, -4) } },
			{ 0.2, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 1) } },
		}, "pop")
	end
	local talkTween
	local function startTalk()
		if talkTween then talkTween:Cancel() end
		talkTween = nil
		if M.talking and M.mouth then
			local s = M.mouthSize
			talkTween = TweenService:Create(M.mouth, TweenInfo.new(0.16, SINE, INOUT, -1, true), {
				Size = UDim2.fromScale(s.X.Scale * 1.15, s.Y.Scale * 1.9),
			})
			talkTween:Play()
		end
	end
	function M.SetMood(m, instant)
		if M.mood == m then return end
		M.mood = m
		build(m)
		startTalk()
		if not instant then M.Pop() end
	end
	function M.Look(on)
		M.looking = on
		if M.look then tw(M.look, 0.35, { Position = UDim2.fromScale(0, on and 3 / 58 or 0) }, BACK) end
	end
	function M.Talk(on)
		if M.talking == on then return end
		M.talking = on
		startTalk()
		if not on and M.mouth then M.mouth.Size = M.mouthSize end
	end
	M.SetMood(mood or "normal", true)
	root.Destroying:Connect(function()
		if M.bobbing then M.bobbing:Cancel() end
		if talkTween then talkTween:Cancel() end
	end)
	task.spawn(function()
		while true do
			task.wait(4.3)
			if not isAlive(root) then break end
			for _, ey in ipairs(M.eyes or {}) do
				local s = ey.size
				seq(ey.f, {
					{ 0.11, { Size = UDim2.fromScale(s.X.Scale, s.Y.Scale * 0.1) }, QUART, OUT },
					{ 0.2, { Size = s }, QUART, OUT },
				}, "blink")
			end
			task.wait(0.3)
		end
	end)
	return M
end
local function dropIn(M, delay, k)
	k = k or 1
	local list = capture(M.Root)
	applyAlpha(list, 0)
	local b = M.Body
	b.Size = UDim2.fromScale(0.9, 1.1)
	b.Position = UDim2.new(0.5, 0, 1, -160)
	task.delay(delay or 0, function()
		fadeTo(list, 1, 0.45 * k)
		seq(b, {
			{ 0.45 * k, { Size = UDim2.fromScale(1.25, 0.72), Position = UDim2.fromScale(0.5, 1) }, QUART, OUT },
			{ 0.2 * k, { Size = UDim2.fromScale(0.92, 1.08), Position = UDim2.new(0.5, 0, 1, -14) }, QUART, OUT },
			{ 0.2 * k, { Size = UDim2.fromScale(1.05, 0.95), Position = UDim2.fromScale(0.5, 1) }, QUART, OUT },
			{ 0.15 * k, { Size = UDim2.fromScale(1, 1) }, QUART, OUT },
		}, "pop")
	end)
end
local function shadowIn(scale, shadow, delay)
	local baseT = shadow.BackgroundTransparency
	scale.Scale = 0.3
	shadow.BackgroundTransparency = 1
	task.delay(delay or 0, function()
		tw(shadow, 0.45, { BackgroundTransparency = baseT })
		seq(scale, { { 0.45, { Scale = 1.2 }, QUART, OUT }, { 0.55, { Scale = 1 }, QUART, OUT } }, "pop")
	end)
end
local function guiParent()
	if X.gethui then
		local ok, h = pcall(X.gethui)
		if ok and typeof(h) == "Instance" then return h end
	end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then
		local can = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = cg
			f:Destroy()
		end)
		if can then return cg end
	end
	local lp = Players.LocalPlayer
	return lp and lp:WaitForChild("PlayerGui")
end
local Gui = nil
local scales = {}
local function scaleFor(fit)
	if not Gui then return 1 end
	local vs = Gui.AbsoluteSize
	if vs.X < 2 or vs.Y < 2 then return 1 end
	local s = math.max(1, vs.Y / 1080)
	if fit then
		local f = fit(vs)
		if f then s = math.min(s, f) end
	end
	return math.clamp(s, 0.3, 3)
end
local function updateScales()
	for _, e in ipairs(scales) do
		if e[1].Parent then e[1].Scale = scaleFor(e[2]) end
	end
end
local function addScale(o, fit)
	local u = make("UIScale", { Parent = o })
	scales[#scales + 1] = { u, fit }
	u.Scale = scaleFor(fit)
	return u
end
local replaced = false
local function cleanup()
	replaced = true
	Mochi.Unloaded = true
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	conns = {}
	local wins = Mochi.Windows
	for i = #wins, 1, -1 do
		local w = table.remove(wins, i)
		if w._unloaded then w._unloaded() end
	end
	task.defer(prunePainted)
end
local function getGui()
	if Gui and Gui.Parent then return Gui end
	local parent = guiParent()
	if parent then
		local old = parent:FindFirstChild("MochiHub")
		if old then old:Destroy() end
	end
	Gui = make("ScreenGui", {
		Name = "MochiHub",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
	})
	Gui.Parent = parent
	track(Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScales))
	local g = Gui
	track(g.AncestryChanged:Connect(function()
		if not g.Parent then cleanup() end
	end))
	return Gui
end
local MOODS = { info = "normal", success = "happy", warning = "worried", error = "sad" }
local TYPE_COLOR = { info = "info", success = "ok", warning = "warn", error = "bad" }
local NW = 330
local NOTIF_MAX = 4
local notifStack, notifs = nil, {}
local function notifLayer()
	local gui = getGui()
	if notifStack and notifStack.Parent == gui then return notifStack end
	notifStack = frame(gui, {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(NW, 10),
		ZIndex = 50,
	})
	addScale(notifStack, function(vs) return (vs.X - 32) / NW end)
	notifs = {}
	return notifStack
end
local function layoutNotifs()
	local y = 0
	for i = #notifs, 1, -1 do
		local n = notifs[i]
		n.y = y
		tw(n.holder, 0.35, { Position = UDim2.new(1, 0, 1, -y) }, QUART)
		y = y + n.h + 8
	end
end
function Mochi.Notify(self, o)
	if replaced then return { Close = function() end } end
	o = args(self, o, Mochi)
	local title = tostring(o.Title or "Mochi Hub")
	local content = o.Content ~= nil and tostring(o.Content) or ""
	local subc = o.SubContent ~= nil and tostring(o.SubContent) or ""
	local dur = tonumber(o.Duration) or 5
	local kind = string.lower(tostring(o.Type or "Info"))
	if not MOODS[kind] then kind = "info" end
	local acc = TYPE_COLOR[kind]
	local stack = notifLayer()
	local gui0 = stack.Parent
	local image = o.Image
	if not (type(image) == "string" or type(image) == "function" or (typeof(image) == "Instance" and image:IsA("GuiObject"))) then image = nil end
	local FACE = image and 46 or 38
	local bodyX = 12 + FACE + 11
	local widest = 0
	for _, t in ipairs({ { title, F_BODY, 13 }, { content, F_BODY_S, 11.5 }, { subc, F_BODY_S, 11 } }) do
		for part in string.gmatch(t[1], "[^\n]+") do widest = math.max(widest, measure(part, t[2], t[3]).X) end
	end
	local w = math.clamp(bodyX + widest + 4 + 34, 270, NW)
	local bodyW = w - bodyX - 34
	local _, titleH = textBlock(title, F_BODY, 13, bodyW, 1)
	local contentH, subH = 0, 0
	if content ~= "" then _, contentH = textBlock(content, F_BODY_S, 11.5, bodyW, 1.08) end
	if subc ~= "" then _, subH = textBlock(subc, F_BODY_S, 11, bodyW, 1.08) end
	local tall = gui0.AbsoluteSize.Y
	if tall < 2 then
		local cam = workspace.CurrentCamera
		tall = cam and cam.ViewportSize.Y > 1 and cam.ViewportSize.Y or 720
	end
	local room = math.max(60, tall / math.max(0.1, stack:FindFirstChildOfClass("UIScale").Scale) - 130)
	contentH = math.min(contentH, room)
	local textH = titleH + (contentH > 0 and contentH + 1 or 0) + (subH > 0 and subH + 1 or 0)
	local function place(h)
		return 11 + math.max(0, math.floor((FACE - h) / 2)), 11 + math.max(h, FACE) + (dur > 0 and 13 or 11)
	end
	local textY, H = place(textH)
	local n = { h = H, y = 0 }
	local holder = frame(stack, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, NW * 1.1, 1, 0), Size = UDim2.fromOffset(w, H) })
	n.holder = holder
	local card = box(holder, "bg", { Name = "Notification", Size = UDim2.fromScale(1, 1) })
	center(card)
	corner(card, 15)
	for _, f in ipairs(dropShadow(card, holder, 15, 30, 14, 1, stack:FindFirstChildOfClass("UIScale"))) do
		if f:IsA("GuiObject") then f.ZIndex = 0 end
	end
	stroke(card, "edgeHi", "edgeHiA", 1)
	local face = box(card, acc, { Name = "Face", Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(FACE, FACE) }, 0.24)
	corner(face, 11)
	local drawn = false
	if image then
		drawn = pcall(function()
			local pic = make("Frame", { Name = "Picture", BackgroundTransparency = 1, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), Parent = face })
			if type(image) == "string" then
				make("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Fit, Image = image, Parent = pic })
			elseif type(image) == "function" then
				image(pic)
			else
				image.Size = UDim2.fromScale(1, 1)
				image.Position = UDim2.new()
				image.Parent = pic
			end
		end)
	end
	if not drawn then
		local m = newMascot(face, 29, MOODS[kind])
		center(m.Root)
	end
	local list = nil
	local col, line, readHeight
	col, line, readHeight = textColumn(card, bodyX, textY, bodyW, function(h)
		local y, H2 = place(h)
		col.Position = UDim2.fromOffset(bodyX, y)
		if H2 == n.h or n.gone then return end
		n.h = H2
		holder.Size = UDim2.fromOffset(w, H2)
		if list then layoutNotifs() end
	end)
	local function put(text, font, size, color)
		if text == "" then return end
		local l = line({ Text = text, FontFace = font, TextSize = size, TextColor3 = color, TextXAlignment = LEFT, TextYAlignment = TOP, LineHeight = color == "text" and 1 or 1.08 })
		if color == "sub" and contentH >= room then
			l.TextTruncate = Enum.TextTruncate.AtEnd
			make("UISizeConstraint", { MaxSize = Vector2.new(math.huge, room), Parent = l })
		end
	end
	put(title, F_BODY, 13, "text")
	put(content, F_BODY_S, 11.5, "sub")
	put(subc, F_BODY_S, 11, "faint")
	local xb = button(card, { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -7, 0, 9), Size = UDim2.fromOffset(24, 24) })
	paint(xb, "BackgroundColor3", "cardHi")
	corner(xb, 8)
	local xi = Icon(xb, "x", 12, "faint")
	center(xi.Frame)
	xb.MouseEnter:Connect(function()
		paint(xb, "BackgroundTransparency", invA("cardHiA"), 0.12)
		xi.SetColor("text", 0.12)
	end)
	xb.MouseLeave:Connect(function()
		paint(xb, "BackgroundTransparency", 1, 0.12)
		xi.SetColor("faint", 0.12)
	end)
	local barN, barTween = nil, nil
	if dur > 0 then
		local track_ = box(card, "groove", { Name = "Time", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -4), Size = UDim2.new(1, -28, 0, 2) }, "grooveA")
		corner(track_, 1)
		barN = box(track_, acc, { Size = UDim2.fromScale(1, 1) })
		corner(barN, 1)
		barTween = TweenService:Create(barN, TweenInfo.new(dur, LINEAR), { Size = UDim2.fromScale(0, 1) })
	end
	local closed, paused, token = false, false, 0
	local remaining, startedAt = dur, 0
	local close
	local function run()
		if dur <= 0 or closed then return end
		startedAt = os.clock()
		token = token + 1
		local my = token
		task.delay(remaining, function()
			if my == token then close() end
		end)
		if barTween then barTween:Play() end
	end
	close = function()
		if closed then return end
		closed, n.gone = true, true
		token = token + 1
		for i, v in ipairs(notifs) do
			if v == n then
				table.remove(notifs, i)
				break
			end
		end
		if barTween then barTween:Pause() end
		fadeTo(capture(holder, true, nil, "bg"), 0, 0.22)
		tw(holder, 0.3, { Position = UDim2.new(1, 60, 1, -n.y) })
		layoutNotifs()
		task.delay(0.3, function() holder:Destroy() end)
	end
	n.close = close
	xb.Activated:Connect(close)
	card.MouseEnter:Connect(function()
		if dur <= 0 or closed or paused then return end
		paused = true
		token = token + 1
		remaining = math.max(0.3, remaining - (os.clock() - startedAt))
		if barTween then barTween:Pause() end
	end)
	card.MouseLeave:Connect(function()
		if not paused or closed then return end
		paused = false
		run()
	end)
	list = capture(holder, true, nil, "bg")
	applyAlpha(list, 0)
	notifs[#notifs + 1] = n
	readHeight()
	Mochi._nextFrame(function()
		if n.gone then return end
		layoutNotifs()
		fadeTo(list, 1, 0.25)
	end)
	if #notifs > NOTIF_MAX then notifs[1].close() end
	run()
	return { Close = close }
end
local UserInputService = game:GetService("UserInputService")
local MB1 = Enum.UserInputType.MouseButton1
local TOUCH = Enum.UserInputType.Touch
local MOVE = Enum.UserInputType.MouseMovement
local function v2(p)
	return Vector2.new(p.X, p.Y)
end
local function dragger(handle, onStart, onMove, onEnd)
	return handle.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t ~= MB1 and t ~= TOUCH then return end
		if onStart and onStart(input) == false then return end
		local start = v2(input.Position)
		local last = Vector2.new()
		local moveConn, endConn
		moveConn = UserInputService.InputChanged:Connect(function(i2)
			if (t == TOUCH and i2 == input) or (t == MB1 and i2.UserInputType == MOVE) then
				last = v2(i2.Position) - start
				if onMove then onMove(last, input) end
			end
		end)
		endConn = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
				moveConn:Disconnect()
				endConn:Disconnect()
				if onEnd then onEnd(last) end
			end
		end)
	end)
end
local function pointerPos(input)
	local screen
	if input.UserInputType == TOUCH then
		screen = v2(input.Position) + GuiService:GetGuiInset()
	else
		screen = UserInputService:GetMouseLocation()
	end
	local origin = Gui and Gui.AbsolutePosition or Vector2.zero
	return screen + origin
end
local function isOver(o, p)
	local ap, as = o.AbsolutePosition, o.AbsoluteSize
	return p.X >= ap.X and p.Y >= ap.Y and p.X <= ap.X + as.X and p.Y <= ap.Y + as.Y
end
local function onHover(o, enter, leave)
	o.MouseEnter:Connect(enter)
	o.MouseLeave:Connect(leave)
end
function Mochi._tap(b, fn)
	local y = nil
	b.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == TOUCH then y = b.AbsolutePosition.Y elseif t == MB1 then y = nil end
	end)
	b.Activated:Connect(function()
		local was = y
		y = nil
		if not was or math.abs(b.AbsolutePosition.Y - was) <= 6 then fn() end
	end)
end
local function pressScale(btn, target, down)
	local sc = make("UIScale", { Parent = target or btn })
	local ended = nil
	local function up()
		if not ended then return end
		ended:Disconnect()
		ended = nil
		tw(sc, 0.25, { Scale = 1 }, BACK)
	end
	btn.MouseButton1Down:Connect(function()
		tw(sc, 0.1, { Scale = down or 0.96 })
		if ended then return end
		ended = UserInputService.InputEnded:Connect(function(input)
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then up() end
		end)
	end)
	btn.MouseButton1Up:Connect(up)
	btn.MouseLeave:Connect(up)
	return sc
end
local function iconButton(parent, name, size, iconSize, radius, hover)
	hover = hover or {}
	local b = button(parent, { Size = UDim2.fromOffset(size, size) })
	paint(b, "BackgroundColor3", hover.bg or "cardHi")
	corner(b, radius or 9)
	local ic = Icon(b, name, iconSize or 16, "sub")
	center(ic.Frame)
	onHover(b, function()
		paint(b, "BackgroundTransparency", invA(hover.a or "cardHiA"), 0.15)
		ic.SetColor(hover.fg or "text", 0.15)
	end, function()
		paint(b, "BackgroundTransparency", 1, 0.15)
		ic.SetColor("sub", 0.15)
	end)
	pressScale(b, b, 0.92)
	return b, ic
end
local function esc(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end
local function rise(o, delay, dist)
	local base = o.Position
	local list = capture(o)
	applyAlpha(list, 0)
	o.Position = base + UDim2.fromOffset(0, dist or 8)
	task.delay(delay or 0, function()
		tw(o, 0.5, { Position = base })
		fadeTo(list, 1, 0.5)
	end)
end
local function bob(M, period)
	M.Body.Rotation = -3
	M.bobbing = loopTween(M.Body, period / 2, { Rotation = 3 })
	return M.bobbing
end
local function method(obj, f)
	return function(a, ...)
		if a == obj then return f(...) end
		return f(a, ...)
	end
end
local function trim(s)
	return (string.match(s, "^%s*(.-)%s*$"))
end
Mochi._names = { XP = 1, EXP = 1, FPS = 1, HP = 1, MP = 1, KO = 1, KOS = 1, VIP = 1, ID = 1, NPC = 1, NPCS = 1, AFK = 1, PVP = 1, ESP = 1, DPS = 1, MVP = 1, UI = 1, GUI = 1, EV = 1, IV = 1, SP = 1, TP = 1 }
function Mochi._smallLetter(c)
	if (c >= 0x41 and c <= 0x5A) or (c >= 0xC0 and c <= 0xDE and c ~= 0xD7) or (c >= 0x410 and c <= 0x42F) then
		return c + 0x20
	elseif c >= 0x400 and c <= 0x40F then
		return c + 0x50
	elseif c % 2 == 0 and ((c >= 0x100 and c <= 0x137) or (c >= 0x14A and c <= 0x177) or (c >= 0x1EA0 and c <= 0x1EF9)) then
		return c + 1
	elseif c == 0x1A0 or c == 0x1AF then
		return c + 1
	end
	return nil
end
function Mochi._lower(s)
	s = string.lower(s)
	if not s:find("[\195-\225]") then return s end
	local ok, res = pcall(string.gsub, s, utf8.charpattern, function(ch)
		if #ch < 2 then return nil end
		local small = Mochi._smallLetter(utf8.codepoint(ch))
		return small and utf8.char(small) or nil
	end)
	return ok and res or s
end
function Mochi._has(text, q)
	text = Mochi._lower(text)
	if string.find(text, q, 1, true) then return true end
	if not (string.find(text, "\196\177", 1, true) or string.find(q, "\196\177", 1, true)) then return false end
	return string.find((string.gsub(text, "\196\177", "i")), (string.gsub(q, "\196\177", "i")), 1, true) ~= nil
end
function Mochi._cut(s, n)
	local len = utf8.len(s)
	if (len or #s) <= n then return s end
	return string.sub(s, 1, len and utf8.offset(s, n + 1) - 1 or n)
end
function Mochi._sentence(s)
	s = tostring(s or "")
	local ok, result = pcall(function()
		local out, word, capitals, started = {}, {}, false, false
		local function flush()
			if #word == 0 then return end
			local raw = {}
			for i, w in ipairs(word) do raw[i] = w[1] end
			local keep = Mochi._names[table.concat(raw)] ~= nil
			for i, w in ipairs(word) do out[#out + 1] = (keep or (i == 1 and not started)) and w[1] or w[2] end
			started = true
			word = {}
		end
		for _, c in utf8.codes(s) do
			local low = Mochi._smallLetter(c)
			if not low and ((c >= 0x61 and c <= 0x7A) or (c >= 0xE0 and c <= 0xFE and c ~= 0xF7) or (c >= 0x430 and c <= 0x45F)) then
				return s
			end
			if low then
				capitals = true
				word[#word + 1] = { utf8.char(c), utf8.char(low) }
			else
				flush()
				out[#out + 1] = utf8.char(c)
				if c >= 0x30 and c <= 0x39 then started = true end
			end
		end
		flush()
		return capitals and table.concat(out) or s
	end)
	return ok and result or s
end
local function fire(obj)
	safeCall(obj.Callback, obj.Value)
	for _, f in ipairs(obj._cbs) do safeCall(f, obj.Value) end
end
local function register(id, obj)
	obj.Id = id
	obj._cbs = {}
	obj.OnChanged = method(obj, function(fn)
		if type(fn) == "function" then
			obj._cbs[#obj._cbs + 1] = fn
			safeCall(fn, obj.Value)
		end
		return obj
	end)
	if id ~= nil then Mochi.Options[id] = obj end
	return obj
end
local function grey(c)
	local l = c.R * 0.299 + c.G * 0.587 + c.B * 0.114
	return Color3.new(l, l, l)
end
local ON_BAD = hex("#560f1f")
local function solidButton(parent, text, kind)
	local b = button(parent, { Name = text, Size = UDim2.fromOffset(measure(text, F_HEAD, 12.5).X + 28, 32) })
	local plate = frame(b, { Name = "Fill", AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
	corner(plate, 10)
	local fg = "text"
	if kind == "accent" then
		sheen(plate, "acc1")
		fg = "onAcc"
	elseif kind == "danger" then
		sheen(plate, "bad")
		fg = ON_BAD
	elseif kind == "scripts" then
		sheen(plate, "tileS", 0.1)
		fg = "tileSI"
	else
		paint(plate, "BackgroundColor3", kind)
		paint(plate, "BackgroundTransparency", invA(kind .. "A"))
	end
	local lift = frame(plate, { Name = "Lift", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE })
	corner(lift, 10)
	onHover(b, function() tw(lift, 0.15, { BackgroundTransparency = 0.88 }) end, function() tw(lift, 0.15, { BackgroundTransparency = 1 }) end)
	label(b, { Size = UDim2.fromScale(1, 1), Text = text, FontFace = F_HEAD, TextSize = 12.5, TextColor3 = fg, TextTruncate = Enum.TextTruncate.AtEnd })
	pressScale(b, plate, 0.96)
	return b
end
local onWidth
do
	local queue, waiting = {}, false
	local function flush(all)
		waiting = false
		local list, changed = queue, {}
		queue = {}
		for _, e in ipairs(list) do
			e.queued = false
			if e.page == nil then
				local p = e.o
				while p and not e.W._pageLate[p] do p = p.Parent end
				e.page = p
			end
			if e.page and not e.page.Visible and all ~= true then
				e.W._pageLate[e.page][e] = true
			else
				local ruler = e.page and e.page.Parent == e.W._shelf and e.W._shelfRuler or e.ruler
				local k = ruler.AbsoluteSize.Y / ruler.Size.Y.Offset
				local x = e.o.AbsoluteSize.X
				if k > 0 and x > 0 then
					local w = math.floor(x / k + 0.5)
					if w ~= e.last then
						e.last = w
						changed[#changed + 1] = e
					end
				elseif not e.waits and e.o.Parent then
					e.waits = e.ruler:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
						e.waits:Disconnect()
						e.waits = nil
						e.run()
					end)
				end
			end
		end
		for _, e in ipairs(changed) do task.spawn(e.fn, e.last) end
	end
	function Mochi._fitPage(W, page)
		for e in pairs(W._pageLate[page]) do
			if not e.queued then
				e.queued = true
				queue[#queue + 1] = e
			end
		end
		W._pageLate[page] = {}
		flush(true)
	end
	function Mochi._settle(W)
		if W._settling then return end
		W._settling = true
		local function ask()
			local page = W.Selected and W.Selected._page
			if W.Destroyed or not page then return end
			for _, e in ipairs(W._rowTexts) do
				if e.page == nil then
					local p = e.o
					while p and not W._pageLate[p] do p = p.Parent end
					e.page = p
				end
				if e.page == page then e.at = e.o.AbsolutePosition + e.title.AbsolutePosition end
			end
		end
		task.spawn(function()
			RunService.Heartbeat:Wait()
			ask()
			task.wait(0.35)
			W._settling = false
			ask()
		end)
	end
	function Mochi._fitAhead(W)
		local my = {}
		W._ahead = my
		task.spawn(function()
			task.wait(0.4)
			for _, t in ipairs(W.Tabs) do
				if W._ahead ~= my or W.Destroyed then return end
				if next(W._pageLate[t._page]) then
					Mochi._fitPage(W, t._page)
					for _ = 1, 3 do RunService.Heartbeat:Wait() end
				end
			end
		end)
	end
	function onWidth(W, o, fn)
		local e = { W = W, o = o, fn = fn, ruler = W._top }
		local function run()
			if e.queued then return end
			e.queued = true
			queue[#queue + 1] = e
			if not waiting then
				waiting = true
				task.defer(flush)
			end
		end
		e.run = run
		o:GetPropertyChangedSignal("AbsoluteSize"):Connect(run)
		W._widths[#W._widths + 1] = e
		run()
	end
	local parked = setmetatable({}, { __mode = "k" })
	local function kidOf(page, o)
		while o and o.Parent ~= page do o = o.Parent end
		return o
	end
	local function widthsNow(W, k, list, skip)
		local changed = {}
		for _, e in ipairs(list) do
			if not (skip and parked[e.kid]) then
				local w = math.floor(e.e.o.AbsoluteSize.X / k + 0.5)
				if w > 0 and w ~= e.e.last then
					e.e.last = w
					changed[#changed + 1] = e.e
				end
			end
		end
		for _, e in ipairs(changed) do safeCall(e.fn, e.last) end
	end
	local function begin(W, page)
		local L = { page = page, widths = {}, rows = {}, above = {} }
		local top, low = page.AbsolutePosition.Y, page.AbsolutePosition.Y + page.AbsoluteSize.Y
		local k = W._top.AbsoluteSize.Y / W._top.Size.Y.Offset
		for i = #W._widths, 1, -1 do
			local e = W._widths[i]
			local kid = kidOf(page, e.o)
			if kid then
				L.widths[#L.widths + 1] = { e = e, kid = kid }
			elseif e.o.Parent == nil then
				table.remove(W._widths, i)
			end
		end
		for i = #W._rows, 1, -1 do
			local r = W._rows[i]
			local kid = kidOf(page, r.slot)
			if kid and r.fold and r.fold.hidden() then
				kid = nil
			elseif kid then
				L.rows[#L.rows + 1] = { slot = r.slot, card = r.card, pad = r.pad, kid = kid, off = 0 }
			elseif r.slot.Parent == nil and r.shown then
				table.remove(W._rows, i)
			end
		end
		for _, f in ipairs(page:GetChildren()) do
			if f:IsA("GuiObject") and f.Visible and f.AbsoluteSize.Y > 0 then
				local y = f.AbsolutePosition.Y
				local over = y + f.AbsoluteSize.Y < top
				if over or y > low + 40 * k then
					parked[f] = parked[f] or f.Size
					L.above[f] = over or nil
					f.Size = UDim2.new(0, math.floor(f.AbsoluteSize.X / k + 0.5), f.Size.Y.Scale, f.Size.Y.Offset)
				elseif parked[f] then
					f.Size, parked[f] = parked[f], nil
				end
			end
		end
		return L
	end
	local function step(W, L)
		local page = L.page
		local k = W._top.AbsoluteSize.Y / W._top.Size.Y.Offset
		if k <= 0 or not page.Parent then return end
		local top, low = page.AbsolutePosition.Y, page.AbsolutePosition.Y + page.AbsoluteSize.Y
		for f, own in pairs(parked) do
			local y = f.AbsolutePosition.Y
			if f.Parent == page and y < low + 40 * k and (not L.above[f] or y + f.AbsoluteSize.Y > top) then
				f.Size, parked[f], L.above[f] = own, nil, nil
				L.moves = true
			end
		end
		widthsNow(W, k, L.widths, true)
		local todo, up = {}, 0
		for _, r in ipairs(L.rows) do
			if not parked[r.kid] and r.slot.Parent then
				local h = r.card.AbsoluteSize.Y / k + r.pad * 2
				if r.h and math.abs(h - r.h) > 0.5 then
					if r.slot.AbsolutePosition.Y + r.slot.AbsoluteSize.Y <= top + 1 then
						up = up + h - r.h
					else
						r.off = math.clamp(r.off + r.h - h, -100, 100)
						L.moves = true
					end
				end
				r.h = h
				todo[#todo + 1] = r
			end
		end
		for _, r in ipairs(todo) do
			local want = math.floor(r.h + r.off + 0.5)
			if r.set ~= want then
				r.set = want
				if r.slot.AutomaticSize ~= Enum.AutomaticSize.None then r.slot.AutomaticSize = Enum.AutomaticSize.None end
				r.slot.Size = UDim2.new(1, 0, 0, want)
				local cut = want < r.h - 1
				if r.cut ~= cut then r.cut, r.slot.ClipsDescendants = cut, cut end
			end
		end
		if math.abs(up) > 0.5 then page.CanvasPosition = Vector2.new(0, math.max(0, page.CanvasPosition.Y + up * k)) end
	end
	local highEnd
	local function done(W, L)
		highEnd()
		for _, r in ipairs(L.rows) do
			if r.set and r.slot.Parent then
				r.slot.Size, r.slot.AutomaticSize = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y
				r.slot.ClipsDescendants = false
			end
		end
		local page, list = L.page, {}
		for f in pairs(parked) do
			if f.Parent == page then list[#list + 1] = f end
		end
		task.spawn(function()
			for _, f in ipairs(list) do
				if W.Destroyed or W._live then return end
				if parked[f] and f.Parent == page then
					local k = W._top.AbsoluteSize.Y / W._top.Size.Y.Offset
					local was = f.AbsoluteSize.Y
					f.Size, parked[f] = parked[f], nil
					if page.Visible and k > 0 then
						local mine = {}
						for _, e in ipairs(L.widths) do
							if e.kid == f then mine[#mine + 1] = e end
						end
						widthsNow(W, k, mine)
						local by = f.AbsoluteSize.Y - was
						if f.AbsolutePosition.Y + was < page.AbsolutePosition.Y and math.abs(by) > 0.5 then
							page.CanvasPosition = Vector2.new(0, math.max(0, page.CanvasPosition.Y + by))
						end
						for _ = 1, 2 do RunService.Heartbeat:Wait() end
					end
				end
			end
			if not W.Destroyed then Mochi._settle(W) end
		end)
	end
	function Mochi._unfollow(W)
		local L = W._live
		if not L then return end
		if L.loop then L.loop:Disconnect() end
		W._live = nil
		for f, own in pairs(parked) do
			if f.Parent == L.page then f.Size, parked[f] = own, nil end
		end
		done(W, L)
	end
	local highs = setmetatable({}, { __mode = "k" })
	function Mochi._high(W, o, h)
		local e = highs[o] or { h = h, off = 0 }
		highs[o] = e
		if W._live and o.Parent and e.h ~= h then
			e.off = math.clamp(e.off + e.h - h, -120, 120)
			W._live.highs = true
		end
		e.h = h
		o.Size = UDim2.new(1, 0, 0, h + e.off)
		o.ClipsDescendants = e.off < 0
	end
	local function highOn(dt)
		local more, f = false, math.exp(-dt * 20)
		for o, e in pairs(highs) do
			if e.off ~= 0 then
				e.off = e.off * f
				if math.abs(e.off) < 0.6 then e.off = 0 else more = true end
				o.Size = UDim2.new(1, 0, 0, math.floor(e.h + e.off + 0.5))
				o.ClipsDescendants = e.off < 0
			end
		end
		return more
	end
	function highEnd()
		for o, e in pairs(highs) do
			if e.off ~= 0 then
				e.off = 0
				o.Size, o.ClipsDescendants = UDim2.new(1, 0, 0, e.h), false
			end
		end
	end
	function Mochi._follow(W)
		local t = W.Selected
		if W._homeNow then W._homeNow() end
		if W._live and (not t or W._live.page ~= t._page) then
			local L = W._live
			W._live = nil
			done(W, L)
		end
		if not t or t == W._homeTab then return end
		if not W._live then
			W._live = begin(W, t._page)
			local L = W._live
			L.loop = RunService.RenderStepped:Connect(function(dt)
				if W._live ~= L or W.Destroyed then return L.loop:Disconnect() end
				local more = false
				for _, r in ipairs(L.rows) do
					if r.off ~= 0 then
						r.off = r.off * math.exp(-dt * 20)
						if math.abs(r.off) < 0.6 then r.off = 0 else more = true end
					end
				end
				if L.highs then
					L.highs = highOn(dt)
					more = more or L.highs
				end
				if L.moves then
					L.moves = false
					for _, r in ipairs(L.rows) do if r.off ~= 0 then L.moves = true break end end
					step(W, L)
				end
				if not more and not W._gripTo and not W._foldRun then
					L.loop:Disconnect()
					W._live = nil
					done(W, L)
				end
			end)
		end
		step(W, W._live)
		W._barNow()
	end
end
Mochi._stripAt = { high = 36, most = 40, sections = 3, longer = 1.25 }
function Mochi._strip(W)
	local L, pages = Mochi._stripAt, W._pages
	local open, pin, pinY, glide = nil, nil, 0, nil
	W._stripH = 0
	local function scale() return math.max(0.01, W._top.AbsoluteSize.Y / W._top.Size.Y.Offset) end
	local function high() return math.clamp(math.ceil(30 / scale() - 0.01), L.high, L.most) end
	local function named(tab)
		local list = {}
		for _, s in ipairs(tab._sections) do
			if s.Title ~= "" and s._frame.Visible and #s._frame:GetChildren() > 2 then list[#list + 1] = s end
		end
		return list
	end
	local function here(S)
		local page, best = S.tab._page, S.items[1]
		local far = page.AbsoluteCanvasSize.Y - page.AbsoluteSize.Y
		if far > 2 and page.CanvasPosition.Y >= far - 2 then return S.items[#S.items] end
		local line = page.AbsolutePosition.Y + 44 * scale()
		for _, it in ipairs(S.items) do
			if it.sec._frame.AbsolutePosition.Y <= line then best = it end
		end
		return best
	end
	local function fades(S)
		local x, w = S.list.CanvasPosition.X / scale(), S.list.AbsoluteSize.X / scale()
		for _, it in ipairs(S.items) do
			local sight = math.min(it.x + it.w, x + w) - math.max(it.x, x)
			it.label.TextTransparency = 1 - math.clamp(sight / math.max(it.w, 1), 0, 1) ^ 0.7
		end
	end
	local function sight(S)
		local x, w, it = S.list.CanvasPosition.X / scale(), S.list.AbsoluteSize.X / scale(), S.now
		S.kept = it ~= nil and it.x >= x - 1 and it.x + it.w <= x + w + 1
	end
	local function bring(S, t)
		local it, k = S.now, scale()
		if not it or S.touched() then return end
		local x, w = S.list.CanvasPosition.X / k, S.list.AbsoluteSize.X / k
		local to = math.clamp(x, it.x + it.w + 56 - w, math.max(it.x - 56, it.x + it.w + 56 - w))
		to = math.clamp(to, 0, math.max(0, S.wide - w))
		if S.slide then S.slide:Cancel() end
		S.slide = nil
		if math.abs(to - x) > 0.5 then S.slide = tw(S.list, t, { CanvasPosition = Vector2.new(to * k, 0) }) end
		S.kept = true
	end
	local function look(it, t) paint(it.label, "TextColor3", (it == it.S.now or it.over) and "text" or "sub", t) end
	local function mark(S, it, t)
		if it == S.now then return end
		local old = S.now
		S.now = it
		if old then look(old, t > 0 and 0.15 or 0) end
		look(it, t > 0 and 0.15 or 0)
		tw(S.line, t, { Position = UDim2.fromOffset(it.x, S.high - 9), Size = UDim2.fromOffset(it.w, 2) })
		bring(S, t)
	end
	local function lay(S)
		local k, all = scale(), 0
		for _, it in ipairs(S.items) do
			local seen = it.label.TextBounds.X / k
			it.w = math.ceil(seen > 1 and seen or measure(it.sec.Title, F_BODY, 12).X)
			all = all + it.w
		end
		local room, gap = S.list.AbsoluteSize.X / k, 22
		if room > 1 and all + gap * (#S.items - 1) + 4 > room then
			for _, g in ipairs({ 22, 21, 23, 20, 24, 19, 25, 18, 26, 17, 27, 28, 29, 30, 32, 34 }) do
				local x, cut = 2, false
				for _, it in ipairs(S.items) do
					if room - x >= 14 and x + it.w - room >= 10 then cut = true end
					x = x + it.w + g
				end
				if cut then gap = g break end
			end
		end
		local x = 2
		for _, it in ipairs(S.items) do
			it.x = x
			local half = math.ceil(gap / 2)
			it.label.Position = UDim2.fromOffset(half, 6 + math.floor((S.high - L.high) / 2))
			it.b.Position, it.b.Size = UDim2.fromOffset(x - half, 0), UDim2.fromOffset(it.w + half * 2, S.high)
			x = x + it.w + gap
		end
		S.wide = x - gap + 2
		S.list.CanvasSize = UDim2.fromOffset(S.wide, 0)
		if S.now then tw(S.line, 0, { Position = UDim2.fromOffset(S.now.x, S.high - 9), Size = UDim2.fromOffset(S.now.w, 2) }) end
	end
	local function halt()
		if glide then glide() end
	end
	W._stripHalt = halt
	local function go(S, it)
		halt()
		W.ClosePopup()
		local page = S.tab._page
		local far = math.max(0, page.AbsoluteCanvasSize.Y - page.AbsoluteSize.Y)
		local top = it.sec._frame
		for _, o in ipairs(page:GetChildren()) do
			if o:IsA("GuiObject") and o.Visible and o.LayoutOrder < top.LayoutOrder then top = o end
		end
		local y = math.clamp(it.sec._frame.AbsolutePosition.Y - top.AbsolutePosition.Y, 0, far)
		pin, pinY = it, y / scale()
		mark(S, it, 0.25)
		local rolls = os.clock() - (W._movedAt or 0) < 0.15 or UserInputService:GetLastInputType() == TOUCH
		if math.abs(y - page.CanvasPosition.Y) < 1 and not rolls then return end
		local move = tw(page, 0.4, { CanvasPosition = Vector2.new(0, y) })
		local on = {}
		local function stop(cut)
			if glide == nil then return end
			glide = nil
			for _, c in ipairs(on) do c:Disconnect() end
			if cut then
				pin = nil
				move:Cancel()
			end
		end
		glide = function() stop(true) end
		on[1] = UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
			stop(true)
			W._stripMoved()
		end)
		on[2] = UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= TOUCH and input.UserInputType ~= MB1 then return end
			stop(true)
			W._stripMoved()
		end)
		on[3] = move.Completed:Connect(function(state)
			if not rolls or state ~= Enum.PlaybackState.Completed then stop(false) end
		end)
		if rolls then
			local from = os.clock()
			on[4] = RunService.Heartbeat:Connect(function()
				local t = os.clock() - from
				if W.Destroyed or t > 0.9 then return stop(false) end
				pcall(page.ClearInertialScrolling, page)
				if move.PlaybackState == Enum.PlaybackState.Completed and math.abs(page.CanvasPosition.Y - y) > 0.5 then page.CanvasPosition = Vector2.new(0, y) end
			end)
		end
	end
	local function build(tab, list)
		local S = { tab = tab, items = {}, high = high() }
		S.room = frame(pages, { Name = "Strip", Size = UDim2.new(1, 0, 0, S.high), Visible = false, ZIndex = 2 })
		S.list = make("ScrollingFrame", {
			Name = "Names",
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(1, -18, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			ScrollBarImageTransparency = 1,
			CanvasSize = UDim2.new(),
			ScrollingDirection = Enum.ScrollingDirection.X,
			Active = true,
			Parent = S.room,
		})
		local finger, since = nil, 0
		function S.touched()
			if finger and (finger.UserInputState == Enum.UserInputState.End or finger.UserInputState == Enum.UserInputState.Cancel or os.clock() - since > 3) then finger = nil end
			return finger ~= nil
		end
		local function held(input)
			if input.UserInputType ~= TOUCH then return end
			finger, since = input, os.clock()
			if not S.slide then return end
			S.slide:Cancel()
			S.slide = nil
		end
		S.list.InputBegan:Connect(held)
		for i, sec in ipairs(list) do
			local b = button(S.list, { Name = sec.Title })
			local it = { S = S, sec = sec, b = b, x = 0, w = 0 }
			it.label = label(b, { Position = UDim2.fromOffset(11, 6), Size = UDim2.new(1, -11, 0, 16), Text = sec.Title, TextSize = 12, TextColor3 = "sub", TextXAlignment = LEFT })
			S.items[i] = it
			onHover(b, function() it.over = true look(it, 0.12) end, function() it.over = false look(it, 0.2) end)
			local x = nil
			b.InputBegan:Connect(function(input)
				if input.UserInputType == TOUCH then
					held(input)
					x = b.AbsolutePosition.X
				elseif input.UserInputType == MB1 then
					x = nil
				end
			end)
			b.Activated:Connect(function()
				local was = x
				x, finger = nil, nil
				if open == S and (not was or math.abs(b.AbsolutePosition.X - was) <= 6) then go(S, it) end
			end)
		end
		S.line = box(S.list, "acc1", { Name = "Line", Size = UDim2.fromOffset(0, 2), ZIndex = 2 })
		corner(S.line, FULL)
		lay(S)
		local asked = false
		local function again()
			if asked or W.Destroyed then return end
			asked = true
			task.defer(function()
				asked = false
				if open ~= S or W.Destroyed then return end
				local kept = S.kept
				lay(S)
				sight(S)
				if kept and not S.kept then bring(S, 0) end
				fades(S)
			end)
		end
		for _, it in ipairs(S.items) do it.label:GetPropertyChangedSignal("TextBounds"):Connect(again) end
		S.list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			fades(S)
			if not S.slide or S.slide.PlaybackState ~= Enum.PlaybackState.Playing then sight(S) end
		end)
		S.list:GetPropertyChangedSignal("AbsoluteSize"):Connect(again)
		return S
	end
	local function same(S, list)
		if #S.items ~= #list then return false end
		for i, it in ipairs(S.items) do if it.sec ~= list[i] then return false end end
		return true
	end
	local function close()
		halt()
		pin = nil
		if open then open.room.Visible = false end
		open = nil
	end
	function W._stripMoved()
		local S = open
		if not S or glide or W.Destroyed or W.Selected ~= S.tab or W._scrolled then return end
		if pin and math.abs(S.tab._page.CanvasPosition.Y / scale() - pinY) <= 2 then return end
		pin = nil
		mark(S, here(S), 0.25)
	end
	local function decide(tab)
		if tab == W._homeTab or tab.Icon == "home" or tab._noStrip then return close() end
		local list = named(tab)
		local stays = open ~= nil and open.tab == tab
		if not stays and (#list < L.sections or tab._page.AbsoluteCanvasSize.Y <= pages.AbsoluteSize.Y * L.longer) then return close() end
		if #list == 0 then return close() end
		local S = tab._strip
		local at = stays and S and S.list.CanvasPosition or Vector2.zero
		local tall = high()
		if S and S.high ~= tall then
			S.high = tall
			S.room.Size = UDim2.new(1, 0, 0, tall)
			if open == S then lay(S) end
		end
		if S and open == S and same(S, list) then return end
		close()
		if S and not same(S, list) then
			S.room:Destroy()
			S = nil
		end
		S = S or build(tab, list)
		tab._strip, open = S, S
		S.now = nil
		S.room.Visible = true
		lay(S)
		for _, it in ipairs(S.items) do
			it.over = false
			look(it, 0)
		end
		if stays then S.list.CanvasPosition = at end
		mark(S, here(S), 0)
		fades(S)
	end
	function W._stripFor(tab)
		local ok, err = pcall(decide, tab)
		if not ok then
			pcall(close)
			tab._noStrip = true
			warn("[Mochi] strip: " .. tostring(err))
		end
		W._stripH = open and open.high or 0
		tab._stripOn = open ~= nil
		return W._stripH
	end
	function W._pageRoom(tab)
		local s = W._pageSize()
		if not tab._stripOn or s.Y.Offset <= L.most then return s end
		return UDim2.fromOffset(s.X.Offset, s.Y.Offset - high())
	end
	function W._stripAgain(tab)
		if W.Destroyed or W.Selected ~= tab then return end
		local was, is = W._stripH, W._stripFor(tab)
		if was == is then return W._stripMoved() end
		tab._page.Size = UDim2.new(1, 0, 1, -is)
		tab._page.Position = UDim2.fromOffset(0, tab._page.Position.Y.Offset - was + is)
		tw(tab._page, 0.3, { Position = UDim2.fromOffset(0, is) })
		W._barNow()
	end
	function W._stripAsk(tab)
		if W.Selected ~= tab or tab._stripAsks then return end
		tab._stripAsks = true
		task.delay(0.3, function()
			tab._stripAsks = nil
			if W.Destroyed then return end
			for _, s in ipairs(tab._sections) do
				if s.Title ~= "" and not s._waits and #s._frame:GetChildren() <= 2 then
					s._waits = true
					s._frame.ChildAdded:Once(function() W._stripAsk(tab) end)
				end
			end
			W._stripAgain(tab)
		end)
	end
end
function Mochi._art(slot, name, w, h, r)
	local clip = frame(slot, { Name = name, Size = UDim2.fromScale(1, 1), ClipsDescendants = true })
	local g = make("CanvasGroup", { Name = "Drawing", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Parent = clip })
	corner(g, r)
	return g, function(card) g.Size = UDim2.fromOffset(math.min(w, card), h) end
end
local function softCard(parent, props, radius)
	props.Name = props.Name or "Group"
	local c = box(parent, "card", props, "cardA")
	corner(c, radius or 15)
	local s = stroke(c, "line", 1, 1)
	local g = make("UIGradient", { Rotation = 90, Parent = s })
	paint(g, "Transparency", function(T)
		return NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - T.lineA), NumberSequenceKeypoint.new(0.35, 1), NumberSequenceKeypoint.new(1, 1) })
	end)
	return c
end
Mochi._bar = { over = 0.24, moving = 0.5, hot = 0.75, thin = 2, thick = 4 }
function Mochi._thinBar(parent, name, z)
	local bar = frame(parent, { Name = name, AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(4, 40), Visible = false, ZIndex = z or 1 })
	local fill = box(bar, "faint", { Name = "Fill", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 2, 1, 0) })
	fill.BackgroundTransparency = 1
	corner(fill, FULL)
	local is, now, wide, was = {}, 0, 2, nil
	local function aim()
		local L = Mochi._bar
		local to = is.hot and L.hot or is.moving and L.moving or is.over and L.over or 0
		if to ~= now then
			tw(fill, to > now and 0.16 or to == 0 and 0.45 or 0.3, { BackgroundTransparency = 1 - to })
			now = to
		end
		local w = is.hot and L.thick or L.thin
		if w ~= wide then
			wide = w
			tw(fill, 0.16, { Size = UDim2.new(0, w, 1, 0) })
		end
	end
	local toks = {}
	local function set(what, on)
		toks[what] = (toks[what] or 0) + 1
		local my = toks[what]
		if on then
			is[what] = true
			return aim()
		end
		if not is[what] then return end
		task.delay(what == "moving" and 0.7 or 0.18, function()
			if toks[what] ~= my or not bar.Parent then return end
			is[what] = nil
			aim()
		end)
	end
	return bar, function(show, x, y, track, share, at, quiet)
		bar.Visible = show
		if not show then
			was = nil
			return
		end
		local len = math.min(track, math.max(24, track * share))
		at = math.clamp(at, 0, 1)
		bar.Size = UDim2.fromOffset(4, len)
		bar.Position = UDim2.new(1, 1 - x, 0, y + (track - len) * at)
		if was and not quiet and math.abs(at - was) > 0.0005 then
			set("moving", true)
			set("moving", false)
		end
		was = at
	end, set
end
function Mochi._listBar(list, parent)
	local _, put, set = Mochi._thinBar(parent, "ScrollBar", 5)
	local born, on = os.clock(), false
	local moves = UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement or os.clock() - born < 0.3 then return end
		local over = parent.Visible and isOver(parent, pointerPos(input))
		if over ~= on then
			on = over
			set("over", over)
		end
	end)
	parent.Destroying:Connect(function() moves:Disconnect() end)
	local function look()
		local h, all = list.Size.Y.Scale == 0 and list.Size.Y.Offset or 0, list.CanvasSize.Y.Offset
		if h == 0 then h = parent.Size.Y.Offset + list.Size.Y.Offset end
		local k = h > 0 and list.AbsoluteSize.Y / h or 1
		put(all - h > 1 and list.ScrollingEnabled, 1 - list.Position.X.Offset - list.Size.X.Offset, list.Position.Y.Offset + 3, h - 6, h / math.max(all, 1), list.CanvasPosition.Y / math.max(k, 0.01) / math.max(all - h, 1), os.clock() - (Mochi._listNew or 0) < 0.3)
	end
	for _, prop in ipairs({ "CanvasPosition", "CanvasSize", "AbsoluteSize", "ScrollingEnabled" }) do list:GetPropertyChangedSignal(prop):Connect(look) end
	return look
end
local function rowBadge(parent, text, lock, order)
	text = tostring(text)
	local tw0 = measure(text, F_BODY_X, 10).X
	local x = lock and 18 or 6
	local b = box(parent, lock and "warn" or "tint", { Size = UDim2.fromOffset(x + tw0 + 6, 15), LayoutOrder = order }, lock and 0.18 or "tintA")
	corner(b, 6)
	if lock then
		local ic = Icon(b, "lock", 10, "warnText")
		ic.Frame.AnchorPoint = Vector2.new(0, 0.5)
		ic.Frame.Position = UDim2.new(0, 5, 0.5, 0)
	end
	local l = label(b, {
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.new(0, tw0 + 2, 1, 0),
		Text = text,
		Role = "x", FontFace = F_BODY_X,
		TextSize = 10,
		TextColor3 = lock and "warnText" or "accText",
		TextXAlignment = LEFT,
	})
	return b, function(t)
		local w = measure(t, F_BODY_X, 10).X
		l.Text, l.Size, b.Size = t, UDim2.new(0, w + 2, 1, 0), UDim2.fromOffset(x + w + 6, 15)
		return x + w + 6
	end
end
local function buildRow(W, ctx, o, kind, opts)
	opts = opts or {}
	local R = {
		Title = tostring(o.Title or ""),
		Description = o.Description and tostring(o.Description) or "",
		Kind = kind,
	}
	local locked = o.Locked
	if locked ~= nil and locked ~= false then
		locked = type(locked) == "string" and locked or true
	else
		locked = nil
	end
	R.Locked = locked
	local parent, first
	if opts.In then
		parent, first = opts.In, true
	elseif opts.Fill then
		parent, first = ctx.block(), true
	else
		parent, first = ctx.card()
	end
	local pad = opts.Fill and 0 or 4
	ctx.elements = ctx.elements + 1
	local slot = (opts.Click and button or frame)(nil, { Name = kind, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ctx.next() })
	if pad > 0 then
		local pd = UDim.new(0, pad)
		make("UIPadding", { PaddingTop = pd, PaddingBottom = pd, PaddingLeft = pd, PaddingRight = pd, Parent = slot })
		if not first then
			local lx = o.Icon and 43 or 14
			R._line = box(slot, "line", { Name = "Divider", Position = UDim2.fromOffset(lx - pad, -pad), Size = UDim2.new(1, pad * 2 - lx - 13, 0, 1) }, "lineA")
		end
	end
	local card = button(slot, { Name = "Card", Size = UDim2.new(1, 0, 0, 48 - pad * 2), AutomaticSize = Enum.AutomaticSize.Y })
	corner(card, opts.Fill and 15 or 11)
	paint(card, "BackgroundColor3", "hover")
	make("UIPadding", {
		PaddingTop = UDim.new(0, 9 - pad),
		PaddingBottom = UDim.new(0, 9 - pad),
		PaddingLeft = UDim.new(0, 14 - pad),
		PaddingRight = UDim.new(0, 13 - pad),
		Parent = card,
	})
	local valign = opts.Top and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Center
	make("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })
	local line = frame(card, { Name = "Line", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 })
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = valign,
		Padding = UDim.new(0, 11),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = line,
	})
	R._slot, R._card, R._fold = slot, card, ctx.fold
	local iconCut, icon = 0, nil
	if o.Icon then
		iconCut = 18 + 11
		icon = Icon(line, o.Icon, 18, opts.Color or "icoRow")
		icon.Frame.Name = "Icon"
		icon.Frame.LayoutOrder = 1
	end
	function R.Below(h)
		if not R._below then
			local f = frame(card, { Name = "Below", LayoutOrder = 2 })
			R._below = R._room(f, { Position = UDim2.fromOffset(iconCut, 0), Size = UDim2.new(1, -iconCut, 1, 0) })
		end
		R._below.Parent.Size = UDim2.new(1, 0, 0, h)
		R._below.Parent.Visible = h > 0
		return R._below
	end
	local text = frame(line, { Name = "Text", Size = UDim2.new(1, -iconCut, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
	make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = text })
	local titleL, titleTop
	local function titleLabel(parentRow, props)
		props.Text, props.FontFace, props.TextSize, props.TextXAlignment, props.LayoutOrder = R.Title, F_BODY, 13, LEFT, 1
		return label(parentRow, props)
	end
	local badges = 0
	if o.Badge or locked then
		titleTop = frame(text, { Size = UDim2.new(1, 0, 0, 17), LayoutOrder = 1, Visible = R.Title ~= "" })
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 7),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = titleTop,
		})
		titleL = titleLabel(titleTop, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X })
		local new, lockW, setLock = 0, 0, nil
		if o.Badge then new = 7 + rowBadge(titleTop, o.Badge, false, 2).Size.X.Offset end
		if locked then
			local pill
			pill, setLock = rowBadge(titleTop, locked == true and "Locked" or locked, true, 3)
			lockW = 7 + pill.Size.X.Offset
		end
		badges = new + lockW
		local last, short = nil, false
		local function fitTitle(w)
			last = w
			local need = measure(R.Title, F_BODY, 13).X + 2
			local tight = need + new + lockW > w
			local pills = new + lockW
			if locked and locked ~= true then
				if tight ~= short then
					short = tight
					setLock(tight and "Locked" or locked)
				end
				if tight then pills = new + 7 + 18 + measure("Locked", F_BODY_X, 10).X + 6 end
			end
			local cut = need + pills > w
			titleL.AutomaticSize = cut and Enum.AutomaticSize.None or Enum.AutomaticSize.X
			titleL.TextTruncate = cut and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None
			titleL.Size = UDim2.new(0, cut and math.max(24, w - pills) or 0, 1, 0)
		end
		onWidth(W, titleTop, fitTitle)
		titleL:GetPropertyChangedSignal("Text"):Connect(function()
			if last then fitTitle(last) end
		end)
	else
		titleL = titleLabel(text, { Size = UDim2.new(1, 0, 0, 17), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, Visible = R.Title ~= "" })
		titleTop = titleL
	end
	local descL = label(text, {
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = R.Description,
		FontFace = F_BODY_S,
		TextSize = 11.5,
		TextColor3 = kind == "Paragraph" and "sub" or "soft",
		TextXAlignment = LEFT,
		TextYAlignment = TOP,
		TextWrapped = true,
		LineHeight = 1.12,
		LayoutOrder = 2,
		Visible = R.Description ~= "",
	})
	make("UIPadding", { PaddingBottom = UDim.new(0, 2), Parent = descL })
	R._titleL, R._descL, R._icon, R._badges = titleL, descL, icon, badges
	W._rowTexts[#W._rowTexts + 1] = { o = text, title = titleL }
	function R._room(p, props)
		if not locked then return frame(p, props) end
		props.Parent, props.BackgroundTransparency, props.BorderSizePixel, props.GroupTransparency = p, 1, 0, 0.6
		return make("CanvasGroup", props)
	end
	local right = nil
	function R.Right(w, h)
		if not right then right = R._room(line, { Name = "Controls", LayoutOrder = 3 }) end
		right.Size = UDim2.fromOffset(w, h)
		right.Visible = w > 0
		text.Size = UDim2.new(1, -(iconCut + (w > 0 and w + 11 or 0)), 0, 0)
		return right
	end
	function R.Fit(ctl, w, h, place, least)
		R._ctl = ctl
		ctl.Parent = R.Right(w, h)
		place(true, w)
		local width = nil
		local function put(full)
			if W.Destroyed or not slot.Parent then return end
			width = full
			local need = measure(R.Title, F_BODY, 13).X + badges + 2
			local w = least and w > 190 and math.max(190, math.min(w, full - 38 - iconCut - math.max(least, need))) or w
			local room = full - 27 - iconCut - w - 11
			local beside = room >= (least or math.max(need, R.Description ~= "" and 118 or 0))
			if beside then
				ctl.Parent = R.Right(w, h)
				if R._below then R.Below(0) end
			else
				if right then R.Right(0, 0) end
				ctl.Parent = R.Below(h)
			end
			place(beside, beside and w or full - 27 - iconCut)
		end
		onWidth(W, slot, put)
		return function(w2)
			if w2 == w then return end
			w = w2
			if width then put(width) elseif not W.Destroyed then R.Right(w, h) end
		end
	end
	if opts.Hover ~= false then
		onHover(slot, function()
			if not ctx.quiet then paint(card, "BackgroundTransparency", invA("hoverA"), 0.12) end
			if opts.OnHover then opts.OnHover(true) end
		end, function()
			paint(card, "BackgroundTransparency", 1, 0.2)
			if opts.OnHover then opts.OnHover(false) end
		end)
	end
	if opts.Click then
		for _, b in ipairs({ card, slot }) do W._press(b, function() if not locked then opts.OnClick() elseif R._deny then R._deny() end end) end
	end
	local flashTok = 0
	function R.Flash()
		flashTok = flashTok + 1
		local my = flashTok
		if not R._flash then
			R._flash = box(card.Parent, opts.Fill and WHITE or "acc1", { Name = "Flash", Size = UDim2.fromScale(1, 1), ZIndex = opts.Fill and 5 or 0 }, 0)
			corner(R._flash, 11)
		end
		tw(R._flash, 0.15, { BackgroundTransparency = 0.74 })
		task.delay(0.88, function()
			if my ~= flashTok then return end
			tw(R._flash, 0.72, { BackgroundTransparency = 1 })
		end)
	end
	function R.SetOn(on, animate)
		if icon and not locked then icon.SetColor(on and "icoOn" or "icoRow", animate and 0.2 or 0) end
	end
	local entry = nil
	R.SetTitle = function(t)
		R.Title = tostring(t or "")
		titleL.Text = R.Title
		titleTop.Visible = R.Title ~= ""
		if entry then entry.title = R.Title end
	end
	R.SetDesc = function(d)
		R.Description = tostring(d or "")
		descL.Text = R.Description
		descL.Visible = R.Description ~= ""
		if entry and opts.IndexDesc ~= false then entry.desc = R.Description end
	end
	if R.Title ~= "" then
		entry = { title = R.Title, desc = opts.IndexDesc == false and "" or R.Description, type = kind, R = R, icon = o.Icon, tab = ctx.tab, section = ctx.section }
		W._index[#W._index + 1] = entry
	end
	function R.Finish()
		slot.Parent = parent
		W._rows[#W._rows + 1] = { slot = slot, card = card, pad = pad, shown = true, fold = ctx.fold }
		if not locked then return end
		if icon then icon.SetColor(function(T) return mix(grey(T.faint), 0.6, T.bg) end) end
		local catcher = button(slot, { Name = "Locked", Size = UDim2.fromScale(1, 1), ZIndex = 30 })
		function R._deny()
			seq(card, {
				{ 0.08, { Position = UDim2.fromOffset(-4, 0) } },
				{ 0.08, { Position = UDim2.fromOffset(4, 0) } },
				{ 0.08, { Position = UDim2.fromOffset(-4, 0) } },
				{ 0.08, { Position = UDim2.fromOffset(4, 0) } },
				{ 0.08, { Position = UDim2.fromOffset(0, 0) } },
			}, "shake")
			Mochi.Notify({
				Title = "Locked feature",
				Content = R.Title .. " needs " .. (locked == true and "an upgrade" or locked) .. ".",
				Type = "Warning",
				Duration = 4,
			})
		end
		W._press(catcher, R._deny)
	end
	return R
end
Mochi._onWord = {
	["Español"] = "%d activos", ["Português (Brasil)"] = "%d ativos", ["Bahasa Indonesia"] = "%d aktif", ["Filipino"] = "%d naka-on",
	["Tiếng Việt"] = "%d bật", ["ไทย"] = "เปิด %d", ["Русский"] = "%d вкл.", ["Türkçe"] = "%d açık", ["中文 (简体)"] = "开启 %d", ["العربية"] = "%d مفعّل",
}
Mochi._tallies = {}
Mochi._configWord = { ["Tiếng Việt"] = "Cấu hình", ["ไทย"] = "ตั้งค่า", ["Русский"] = "Настр.", ["Türkçe"] = "Ayarlar", ["中文 (简体)"] = "设置", ["العربية"] = "إعدادات" }
function Mochi._drawer(W, tab, body, inner, up, R, key, first, look)
	local D, tok = { open = false, first = first == true }, 0
	W._drawerKeys[key] = (W._drawerKeys[key] or 0) + 1
	if W._drawerKeys[key] > 1 then key = key .. " #" .. W._drawerKeys[key] end
	function D.hidden() return not D.open or up ~= nil and up.hidden() end
	local function scale() return math.max(0.01, W._top.AbsoluteSize.Y / W._top.Size.Y.Offset) end
	local function rest()
		body.AutomaticSize = D.open and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
		tw(body, 0, { Size = UDim2.new(1, 0, 0, 0) })
		body.ClipsDescendants = false
		body.Visible = D.open
		tab._icons.changed()
		Mochi._settle(W)
	end
	function D.set(on, still)
		on = on == true
		if on == D.open or W.Destroyed or on and R.Locked then return end
		D.open = on
		tok = tok + 1
		local my = tok
		if not on then
			local at = W._popupAnchor()
			if at and at:IsDescendantOf(body) then W.ClosePopup() end
			if W._listenAt and W._listenAt:IsDescendantOf(body) then W._stopWaiting() end
			local typing = UserInputService:GetFocusedTextBox()
			if typing and typing:IsDescendantOf(body) then typing:ReleaseFocus() end
		end
		still = still or W.Selected ~= tab or not tab._page.Visible or up ~= nil and up.hidden()
		look(on, still and 0 or 0.2)
		if still then return rest() end
		local from = body.Visible and body.AbsoluteSize.Y / scale() or 0
		body.AutomaticSize = Enum.AutomaticSize.None
		body.Size = UDim2.new(1, 0, 0, from)
		body.ClipsDescendants, body.Visible = true, true
		task.spawn(function()
			if on then
				for _ = 1, 2 do RunService.Heartbeat:Wait() end
				if my ~= tok or W.Destroyed then return end
				tab._icons.look()
			end
			tw(body, 0.2, { Size = UDim2.new(1, 0, 0, on and inner.AbsoluteSize.Y / scale() or 0) })
			task.wait(0.22)
			if my == tok and not W.Destroyed then rest() end
		end)
	end
	function D.shut() return up ~= nil and up.shut() or R.Locked and R or nil end
	function D.reveal()
		local moved = up ~= nil and up.reveal()
		if D.open then return moved end
		D.set(true, true)
		return true
	end
	function D.press()
		D.set(not D.open)
		W._leftOpen[key] = D.open
		if not Mochi.SaveManager.Folder then W._openEarly[key] = D.open end
		if W._openRead then Mochi._keepOpen(W) end
	end
	function D.start()
		if not W._openRead then
			if Mochi.SaveManager.Folder then
				Mochi._readOpen(W)
			elseif #W._drawers == 0 then
				task.delay(3, function()
					if not W._openRead and not W.Destroyed then Mochi._readOpen(W) end
				end)
			end
		end
		W._drawers[#W._drawers + 1] = D
		D.key = key
		local was = W._leftOpen[key]
		if was == nil then was = D.first end
		D.set(was, true)
	end
	return D
end
function Mochi._openFile(W) return (Mochi.SaveManager.Folder or W._dir or "MochiHub") .. "/open.json" end
function Mochi._readOpen(W)
	local before = W._leftOpen
	W._openRead, W._leftOpen = true, {}
	local text = fileRead(Mochi._openFile(W))
	local ok, list = pcall(function() return game:GetService("HttpService"):JSONDecode(text) end)
	for _, k in ipairs(text and ok and type(list) == "table" and list or {}) do
		if type(k) == "string" then
			if k:sub(1, 1) == "-" then W._leftOpen[k:sub(2)] = false else W._leftOpen[k] = true end
		end
	end
	local early = next(W._openEarly) ~= nil
	for k, v in pairs(W._openEarly) do W._leftOpen[k] = v end
	if Mochi.SaveManager.Folder then W._openEarly = {} end
	for _, D in ipairs(W._drawers) do
		local on = W._leftOpen[D.key]
		if on == nil and before[D.key] ~= nil then on = D.first end
		if on ~= nil then D.set(on, true) end
	end
	if early then Mochi._keepOpen(W) end
end
function Mochi._keepOpen(W)
	local first, list = {}, {}
	for _, D in ipairs(W._drawers) do first[D.key] = D.first end
	for k, v in pairs(W._leftOpen) do
		if v and not first[k] then list[#list + 1] = k elseif not v and first[k] ~= false then list[#list + 1] = "-" .. k end
	end
	table.sort(list)
	pcall(function() fileWrite(Mochi._openFile(W), game:GetService("HttpService"):JSONEncode(list)) end)
end
local function sectionHeader(page, title, order)
	local h = frame(page, { Name = "Header", Size = UDim2.new(1, 0, 0, 17), LayoutOrder = order })
	local t = label(h, {
		Position = UDim2.fromOffset(2, 0),
		Size = UDim2.new(1, -4, 1, 0),
		Text = title,
		FontFace = F_HEAD,
		TextSize = 13,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local count = label(h, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -2, 0, 0),
		Size = UDim2.new(0, 90, 1, 0),
		Text = "",
		TextSize = 11,
		TextColor3 = "accText",
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local function room()
		t.Size = UDim2.new(1, count.Text == "" and -4 or -(measure(count.Text, F_BODY, 11).X + 14), 1, 0)
	end
	count:GetPropertyChangedSignal("Text"):Connect(room)
	count:GetPropertyChangedSignal("FontFace"):Connect(room)
	return h, count
end
local function textApi(R, obj)
	obj = obj or {}
	obj.Title = R.Title
	obj.SetTitle = method(obj, function(t)
		R.SetTitle(t)
		obj.Title = R.Title
	end)
	obj.SetDesc = method(obj, function(d) R.SetDesc(d) end)
	return obj
end
local PARA = {
	info = { "infoText", "info" },
	success = { "okText", "check-circle" },
	warning = { "warnText", "alert" },
	error = { "badText", "x-circle" },
}
local TG_BLUSH = hex("#ff8fbf")
local MODES_KB = { Toggle = true, Hold = true, Always = true }
local function keyName(v)
	if v == nil then return nil end
	if typeof(v) == "EnumItem" then return v.Name end
	v = tostring(v)
	if v == "" or v == "None" then return nil end
	return v
end
local function well(parent, props, radius)
	local f = box(parent, "well", props, "wellA")
	corner(f, radius or 10)
	return f, stroke(f, "lineWell", "lineWellA", 1)
end
local function fieldFocus(s, on)
	paint(s, "Transparency", on and function(T) return 1 - math.min(T.lineWellA * 2.4, 1) end or invA("lineWellA"), 0.15)
end
local function knob(parent)
	local kn = box(parent, "knob", { Name = "Knob", Size = UDim2.fromOffset(18, 18) })
	corner(kn, UDim.new(0.5, 0))
	if HAS.shadow then
		make("UIShadow", { BlurRadius = UDim.new(0, 3), Offset = UDim2.fromOffset(0, 1), Color = BLACK, Transparency = 0.65, Parent = kn })
	end
	local function part(color, x, y, w, h)
		local f = box(kn, color, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) })
		corner(f, UDim.new(0.5, 0))
		return f
	end
	local bl, br = part(TG_BLUSH, 1.6, 10.6, 3.6, 2), part(TG_BLUSH, 12.8, 10.6, 3.6, 2)
	local el, er = part(EYE, 4.2, 6.4, 3, 3.6), part(EYE, 10.8, 6.4, 3, 3.6)
	return kn, function(awake, t)
		tw(kn, t, { BackgroundTransparency = awake and 0 or 0.28 })
		tw(el, t, { Position = UDim2.fromOffset(awake and 4.2 or 4, awake and 6.4 or 8.2), Size = UDim2.fromOffset(awake and 3 or 3.6, awake and 3.6 or 1.5) })
		tw(er, t, { Position = UDim2.fromOffset(awake and 10.8 or 10.4, awake and 6.4 or 8.2), Size = UDim2.fromOffset(awake and 3 or 3.6, awake and 3.6 or 1.5) })
		tw(bl, t, { BackgroundTransparency = awake and 0.1 or 1 })
		tw(br, t, { BackgroundTransparency = awake and 0.1 or 1 })
	end
end
local CHECK = hex("#d9d3e3")
local function checker(parent, w, h)
	local f = frame(parent, { Name = "Checker", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = WHITE })
	for y = 0, math.ceil(h / 4) - 1 do
		for x = 0, math.ceil(w / 4) - 1 do
			if (x + y) % 2 == 0 then
				frame(f, { Position = UDim2.fromOffset(x * 4, y * 4), Size = UDim2.fromOffset(4, 4), BackgroundTransparency = 0, BackgroundColor3 = CHECK })
			end
		end
	end
	return f
end
local CP_PRESETS = { "#ff8fcf", "#a78bfa", "#6ee7c8", "#8fb8ff", "#fbbf6a", "#ff6b86", "#ffffff", "#2b2236" }
local function toColor(v)
	if typeof(v) == "Color3" then return v end
	if type(v) ~= "string" then return nil end
	local h = string.match(v, "^#?(%x%x%x%x%x%x)$")
	if not h then return nil end
	return hex(h)
end
local function listDefault(values, def)
	if def == nil then return nil end
	if table.find(values, def) then return def end
	if type(def) == "number" then return values[def] end
	return def
end
local function toSet(v)
	local set = {}
	if type(v) ~= "table" then return set end
	if #v > 0 then
		for _, k in ipairs(v) do set[k] = true end
	else
		for k, on in pairs(v) do
			if on then set[k] = true end
		end
	end
	return set
end
local function containerAPI(owner, W, holder, tab, section, countL, inn)
	local n = 0
	local group, rows = nil, 0
	local toggles = {}
	local ctx = {
		holder = holder,
		tab = tab,
		section = section,
		next = function()
			n = n + 2
			return n
		end,
		fold = inn and inn.D or nil,
		quiet = inn and inn.quiet,
	}
	owner._ctx = ctx
	owner._made = {}
	local function note(kind, o, R)
		owner._made[#owner._made + 1] = { kind = kind, o = o, R = R }
		return R
	end
	function ctx.only(count) return ctx.elements == count end
	ctx.elements = 0
	function ctx.card()
		if inn then
			rows = rows + 1
			return holder, rows == 1 and not inn.line
		end
		if not group then
			group = softCard(holder, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ctx.next() })
			make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = group })
			rows = 0
		end
		rows = rows + 1
		return group, rows == 1
	end
	function ctx.block()
		group = nil
		if inn then
			rows = rows + 1
			local room = frame(holder, { Name = "Room", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ctx.next() })
			local by = UDim.new(0, 8)
			make("UIPadding", { PaddingTop = by, PaddingBottom = by, PaddingLeft = by, PaddingRight = by, Parent = room })
			return room
		end
		return holder
	end
	local function tally()
		if not countL then return end
		local on = 0
		for _, t in ipairs(toggles) do
			if t.Value then on = on + 1 end
		end
		countL.Text = on > 0 and string.format(Mochi._onWord[Mochi._language or ""] or "%d on", on) or ""
	end
	Mochi._tallies[#Mochi._tallies + 1] = tally
	local function count(obj, told)
		if not countL then return end
		toggles[#toggles + 1] = obj
		told[#told + 1] = tally
		if inn and inn.count then inn.count(obj, told) end
	end
	owner.AddFold = method(owner, function(o)
		o = o or {}
		if inn then return owner end
		ctx.block()
		local card = softCard(holder, { Name = "Fold", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ctx.next() })
		make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })
		local D
		local R = buildRow(W, ctx, o, "Fold", { Click = true, In = card, OnClick = function() D.press() end })
		local right = R.Right(16, 16)
		local chev = Icon(right, "chevron-down", 16, "sub")
		chev.Frame.AnchorPoint, chev.Frame.Position = Vector2.new(1, 0.5), UDim2.fromScale(1, 0.5)
		local on = label(right, { Size = UDim2.new(1, -24, 1, 0), Text = "", TextSize = 11, TextColor3 = "accText", TextXAlignment = Enum.TextXAlignment.Right })
		local function lit(t) R.SetOn(on.Text ~= "" or D ~= nil and D.open, t ~= 0) end
		local function room()
			R.Right(on.Text == "" and 16 or math.ceil(measure(on.Text, F_BODY, 11).X) + 26, 16)
			lit(0)
		end
		on:GetPropertyChangedSignal("Text"):Connect(room)
		on:GetPropertyChangedSignal("FontFace"):Connect(room)
		R.Finish()
		local body = frame(card, { Name = "Body", Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2 ^ 30, Visible = false })
		local list = frame(body, { Name = "Features", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
		make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
		local under = (section and section ~= "" and section .. ", " or "") .. R.Title
		D = Mochi._drawer(W, tab, body, list, nil, R, o.Id and "fold " .. tostring(o.Id) or "tab " .. tab.Title .. ", " .. under, o.Open == true, function(open, t)
			tw(chev.Frame, t, { Rotation = open and 180 or 0 })
			lit(t)
		end)
		local fold = textApi(R)
		fold.SetOpen = method(fold, function(v) D.set(v and true or false) end)
		fold.IsOpen = method(fold, function() return D.open end)
		containerAPI(fold, W, list, tab, under, on, { D = D, line = true, count = count })
		D.start()
		return fold
	end)
	owner.AddParagraph = method(owner, function(o)
		o = o or {}
		local kind = o.Type and string.lower(tostring(o.Type)) or nil
		local p = kind and (PARA[kind] or PARA.info)
		local R = buildRow(W, ctx, { Title = o.Title, Icon = o.Icon or (p and p[2]), Description = o.Content }, "Paragraph", {
			Hover = false,
			IndexDesc = false,
			Color = p and p[1],
		})
		R.Finish()
		note("Paragraph", o, R)
		return textApi(R)
	end)
	owner.AddButton = method(owner, function(o)
		o = o or {}
		local primary = o.Style == "Primary" and not o.Locked
		local accent = o.Style == "Accent" and not o.Locked
		local mark, lift = nil, nil
		local R = buildRow(W, ctx, o, "Button", {
			Click = true,
			OnClick = function() safeCall(o.Callback) end,
			Hover = not (accent or primary),
			Fill = accent,
			Color = accent and "onAcc" or primary and "icoOn" or nil,
			OnHover = function(on) mark.SetColor(on and "sub" or "icoRow", 0.2) end,
		})
		local wide = R.Locked and 16 or 18
		mark = Icon(R.Right(16, 16), "click", wide, accent and "onAcc" or primary and "icoOn" or "icoRow")
		mark.Frame.Position = UDim2.fromOffset(16 - wide, (16 - wide) / 2)
		if accent then
			R._card.BackgroundTransparency = 0
			sheen(R._card, "acc1")
			paint(R._titleL, "TextColor3", "onAcc")
			paint(R._descL, "TextColor3", "onAcc")
			lift = frame(R._slot, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ZIndex = 5 })
			corner(lift, 15)
		elseif primary then
			paint(R._card, "BackgroundColor3", "tint")
			paint(R._card, "BackgroundTransparency", function(T) return 1 - T.tintA * 0.6 end)
			paint(R._titleL, "TextColor3", "accText")
			paint(R._descL, "TextColor3", "faint")
		end
		if accent or primary then
			onHover(R._card, function()
				if lift then tw(lift, 0.15, { BackgroundTransparency = 0.88 }) else paint(R._card, "BackgroundTransparency", invA("tintA"), 0.12) end
			end, function()
				if lift then
					tw(lift, 0.15, { BackgroundTransparency = 1 })
				else
					paint(R._card, "BackgroundTransparency", function(T) return 1 - T.tintA * 0.6 end, 0.2)
				end
			end)
		end
		R.Finish()
		note("Button", o, R)
		return textApi(R)
	end)
	owner.AddToggle = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local obj = nil
		local R = buildRow(W, ctx, o, "Toggle", {
			Click = true,
			OnClick = function() obj.SetValue(not obj.Value) end,
		})
		if id == "CompactSidebar" then W._interfaceSec = owner end
		local trk, ts = well(R.Right(42, 24), { Name = "Switch", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(42, 24) }, 12)
		local onBg = frame(trk, { Size = UDim2.fromScale(1, 1) })
		corner(onBg, 12)
		blend(onBg, "acc1", "acc2")
		local kn, face = knob(trk)
		local function look(on, animate)
			local t = animate and 0.22 or 0
			tw(onBg, t, { BackgroundTransparency = on and 0 or 1 })
			paint(ts, "Transparency", on and 1 or invA("lineWellA"), t)
			tw(kn, t, { Position = UDim2.fromOffset(on and 21 or 3, 3) })
			face(on, t)
			R.SetOn(on, animate)
		end
		obj = register(id, textApi(R, { Type = "Toggle", Value = o.Default == true, Callback = o.Callback }))
		local told = {}
		if not R.Locked then count(obj, told) end
		local drawn = obj.Value
		obj.SetValue = method(obj, function(v, silent)
			obj.Value = v and true or false
			if obj.Value ~= drawn then
				drawn = obj.Value
				look(drawn, W.Selected ~= nil and R._slot:IsDescendantOf(W.Selected._page))
				for _, f in ipairs(told) do f() end
			end
			if not silent then fire(obj) end
		end)
		look(obj.Value, false)
		for _, f in ipairs(told) do f() end
		R.Finish()
		local settings
		obj.AddSettings = method(obj, function()
			if settings then return settings end
			if ctx.quiet then return owner end
			local D
			local soft = function(T) return T.wellA * 0.5 end
			local right = R.Right(100, 26)
			local hit = button(right, { Name = "Config", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -6, 0.5, 0), Size = UDim2.new(1, -(42 + 13) + 12, 0, 44), ZIndex = 2 })
			local pill = box(hit, "well", { Name = "Pill", AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -12, 0, 26) }, soft)
			corner(pill, 7)
			local gear, chev = Icon(pill, "settings", 13, "faint"), Icon(pill, "chevron-down", 12, "faint")
			gear.Frame.AnchorPoint, gear.Frame.Position = Vector2.new(0, 0.5), UDim2.new(0, 9, 0.5, 0)
			chev.Frame.AnchorPoint, chev.Frame.Position = Vector2.new(1, 0.5), UDim2.new(1, -9, 0.5, 0)
			local word = label(pill, { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -28 - 25, 1, 0), Text = "", TextSize = 11, TextColor3 = "faint", TextXAlignment = LEFT })
			local hov = false
			local function tint(t)
				local open = D ~= nil and D.open
				gear.SetColor(open and "icoOn" or hov and "sub" or "faint", t)
				chev.SetColor(hov and "sub" or "faint", t)
				paint(word, "TextColor3", (open or hov) and "sub" or "faint", t)
				paint(pill, "BackgroundTransparency", function(T) return 1 - T.wellA * (hov and 0.8 or 0.5) end, t)
			end
			onHover(hit, function() hov = true tint(0.12) end, function() hov = false tint(0.2) end)
			local list = R._slot.Parent or frame(nil, {})
			local body = frame(list, { Name = "Settings", Size = UDim2.new(1, 0, 0, 0), LayoutOrder = R._slot.LayoutOrder + 1, Visible = false })
			local room = frame(body, { Name = "Room", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
			local band = frame(room, { Name = "Band", Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true })
			local fill = box(band, "well", { Name = "Fill", Size = UDim2.new(1, 0, 0, 0) }, soft)
			local curve = corner(fill, 15)
			local round = curve.CornerRadius.Offset
			local dark = frame(room, { Name = "Rows", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
			make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = dark })
			local last, more = true, nil
			for _, x in ipairs(list:GetChildren()) do
				if x:IsA("GuiObject") and x.LayoutOrder > body.LayoutOrder then last = false break end
			end
			local function ends()
				local h = dark.AbsoluteSize.Y / math.max(0.01, W._top.AbsoluteSize.Y / W._top.Size.Y.Offset)
				local up = last and round or 0
				band.Size, curve.CornerRadius = UDim2.new(1, 0, 0, h), UDim.new(0, up)
				fill.Position, fill.Size = UDim2.fromOffset(0, -up), UDim2.new(1, 0, 0, h + up)
			end
			if last then
				more = list.ChildAdded:Connect(function(x)
					if not last or not x:IsA("GuiObject") or x.LayoutOrder <= body.LayoutOrder then return end
					last = false
					more:Disconnect()
					ends()
				end)
			end
			dark:GetPropertyChangedSignal("AbsoluteSize"):Connect(ends)
			ends()
			local under = (section and section ~= "" and section .. ", " or "") .. R.Title
			D = Mochi._drawer(W, tab, body, room, ctx.fold, R, id ~= nil and "config " .. tostring(id) or "tab " .. tab.Title .. ", " .. under .. ", config", false, function(open, t)
				tw(chev.Frame, t, { Rotation = open and 180 or 0 })
				tint(t)
			end)
			W._press(hit, function() if not R.Locked then D.press() elseif R._deny then R._deny() end end)
			settings = {}
			containerAPI(settings, W, dark, tab, under, nil, { D = D, quiet = true })
			settings.SetOpen = method(settings, function(v) D.set(v and true or false) end)
			settings.IsOpen = method(settings, function() return D.open end)
			local width
			local function fit(w)
				width = w or width
				local text = Mochi._configWord[Mochi._language or ""] or "Config"
				local long = 28 + math.ceil(measure(text, F_BODY, 11).X) + 1 + 6 + 12 + 9
				local left = (width or 518) - 27 - (o.Icon and 29 or 0) - (long + 13 + 42) - 11
				local tight = left < math.max(measure(R.Title, F_BODY, 13).X + 2 + R._badges, R.Description ~= "" and 118 or 0)
				word.Text = tight and "" or text
				R.Right((tight and 9 + 13 + 6 + 12 + 9 or long) + 13 + 42, 26)
			end
			Mochi._tallies[#Mochi._tallies + 1] = fit
			word:GetPropertyChangedSignal("FontFace"):Connect(function() fit() end)
			R._titleL:GetPropertyChangedSignal("Text"):Connect(function() fit() end)
			fit()
			onWidth(W, R._slot, fit)
			tint(0)
			D.start()
			return settings
		end)
		return obj
	end)
	owner.AddBanner = method(owner, function(o)
		o = o or {}
		local slot = frame(ctx.block(), { Name = "Banner", Size = UDim2.new(1, 0, 0, 138), LayoutOrder = ctx.next() })
		corner(box(slot, "sky", { Name = "Sky", Size = UDim2.fromScale(1, 1) }), 16)
		local sky, skyFor = Mochi._art(slot, "Night", 350, 200, 16)
		local function round(at, color, alpha, x, y, d)
			local f = box(at, color, { AnchorPoint = C, Position = UDim2.new(1, -x, 1, -y), Size = UDim2.fromOffset(d, d) }, alpha)
			corner(f, FULL)
			return f
		end
		round(sky, "ring", function(T) return T.ringA * 0.6 end, 98, 68, 250)
		round(sky, "ring", "ringA", 98, 68, 182)
		round(sky, "moon", "moonA", 98, 68, 122)
		for _, s in ipairs({ { 228, 126, 3, 1 }, { 194, 100, 2, 0.65 }, { 192, 122, 2, 0.85 }, { 178, 78, 2.5, 0.5 }, { 24, 120, 3, 1 }, { 14, 80, 2, 0.65 }, { 190, 52, 2, 0.45 } }) do
			round(sky, "star", function(T) return T.starA * s[4] end, s[1], s[2], s[3])
		end
		round(sky, "hillB", 1, 218, -352, 744)
		local art = frame(slot, { Name = "Art", Size = UDim2.fromScale(1, 1), ClipsDescendants = true })
		local M = newMascot(art, 96, o.Mood or "happy")
		M.Root.Name = "Mochi"
		M.Root.Position = UDim2.new(1, -146, 1, -110)
		bob(M, 4.4)
		local front, frontFor = Mochi._art(slot, "Hill", 350, 200, 16)
		round(front, "hillF", 1, 56, -280, 620)
		local content = frame(frame(slot, { Name = "TextRoom", Size = UDim2.new(1, 0, 0, 2000) }), { Name = "Content", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
		local pad = make("UIPadding", {
			PaddingTop = UDim.new(0, 18),
			PaddingBottom = UDim.new(0, 18),
			PaddingLeft = UDim.new(0, 20),
			PaddingRight = UDim.new(0, 200),
			Parent = content,
		})
		make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = content })
		local title = label(content, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(o.Title or ""),
			FontFace = F_HEAD,
			TextSize = 20,
			TextXAlignment = LEFT,
			TextWrapped = true,
			LayoutOrder = 1,
		})
		local text = label(content, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(o.Content or ""),
			TextSize = 12,
			TextColor3 = "sceneText",
			TextXAlignment = LEFT,
			TextYAlignment = TOP,
			TextWrapped = true,
			LineHeight = 1.07,
			LayoutOrder = 2,
		})
		make("UISizeConstraint", { MaxSize = Vector2.new(380, math.huge), Parent = text })
		text.Visible = text.Text ~= ""
		local btns, made = listOf(o.Buttons), {}
		local row, rowPad
		if #btns > 0 then
			row = frame(content, { Name = "Buttons", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3 })
			rowPad = make("UIPadding", { PaddingTop = UDim.new(0, 5), Parent = row })
			local ll = make("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = row,
			})
			pcall(function() ll.Wraps = true end)
			for i, bt in ipairs(btns) do
				local b = solidButton(row, tostring(bt.Title or ""), i == 1 and "accent" or "quiet")
				b.LayoutOrder = i
				W._press(b, function() safeCall(bt.Callback) end)
				made[i] = { b = b, o = bt }
			end
		end
		local it, narrow = { slot = slot, text = 0 }, false
		function it.width(w)
			local was = narrow
			narrow = w < (narrow and 444 or 430)
			skyFor(w)
			frontFor(w)
			pad.PaddingRight = UDim.new(0, narrow and 20 or 200)
			if narrow then
				pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 18), UDim.new(0, not row and 128 or 18)
			end
			if row then
				row.Size = UDim2.new(1, narrow and -110 or 0, 0, 0)
				rowPad.PaddingTop = UDim.new(0, narrow and 78 or 5)
			end
			return narrow ~= was
		end
		function it.measure(k)
			local h = math.ceil(content.AbsoluteSize.Y / k - 0.05)
			it.text = h - pad.PaddingTop.Offset - pad.PaddingBottom.Offset
			if narrow then return math.max(138, h), math.max(138, h) end
			return math.max(138, it.text + 36), math.max(118, it.text + 18)
		end
		function it.set(h)
			slot.Size = UDim2.new(1, 0, 0, h)
			if narrow then return end
			local p = UDim.new(0, math.clamp(math.floor((h - it.text) / 2), 1, 18))
			pad.PaddingTop, pad.PaddingBottom = p, p
		end
		local function changed() Mochi._cardChanged(W, it) end
		content:GetPropertyChangedSignal("AbsoluteSize"):Connect(changed)
		local c = W._top:GetPropertyChangedSignal("AbsoluteSize"):Connect(changed)
		slot.Destroying:Connect(function() c:Disconnect() end)
		changed()
		onWidth(W, slot, function(w)
			if it.refit then return end
			it.width(w)
			changed()
		end)
		local api = { _slot = slot, _title = title, _text = text, _buttons = made, _fit = it }
		api.SetTitle = method(api, function(t) title.Text = tostring(t or "") end)
		api.SetDesc = method(api, function(t)
			text.Text = tostring(t or "")
			text.Visible = text.Text ~= ""
		end)
		if owner._frame and tab == W.Tabs[1] and owner == tab._sections[1] and #owner._made == 0 and #tab._made == 0 then
			local head = owner._frame:FindFirstChild("Header")
			if head then head.Visible = false end
		end
		ctx.elements = ctx.elements + 1
		return note("Banner", o, api)
	end)
	owner.AddStats = method(owner, function(o)
		o = o or {}
		local items = listOf(o.Items)
		ctx.elements = ctx.elements + 1
		local GAP, HIGH = 8, 56
		local grid = frame(ctx.block(), { Name = "Stats", Size = UDim2.new(1, 0, 0, HIGH), LayoutOrder = ctx.next() })
		grid.Visible = #items > 0
		local STARS = {
			{ { 78, 14, 2.5, 1 }, { 56, 32, 2, 0.6 }, { 12, 9, 2, 0.8 } },
			{ { 74, 12, 2, 0.8 }, nil, { 53, 9, 2.5, 1 }, { 9, 10, 2, 0.6 } },
			{ { 62, 14, 2, 0.6 }, { 48, 39, 2, 0.7 }, { 38, 10, 2.5, 1 } },
			{ { 82, 11, 2, 0.7 }, nil, { 56, 13, 2.5, 1 }, { 14, 9, 2, 0.6 } },
			{ { 82, 13, 2.5, 1 }, nil, { 60, 10, 2, 0.6 }, { 9, 8, 2, 0.8 } },
			{ { 90, 13, 2, 0.7 }, { 62, 33, 2.5, 0.9 }, { 44, 12, 2, 0.6 } },
		}
		local map, cells = {}, {}
		for i, it in ipairs(items) do
			local cell = softCard(grid, { Name = "Stat" }, 12)
			local e = { cell = cell, stars = {}, w = 0, tok = 0 }
			local sky = STARS[(i - 1) % #STARS + 1]
			for n = 1, 4 do
				local s = sky[n]
				if s then
					local st = box(cell, function(T) return T.light and T.acc1 or T.star end, { Name = "Star", AnchorPoint = C, Position = UDim2.new(1, -s[1], 0, s[2]), Size = UDim2.fromOffset(s[3], s[3]) }, function(T) return (T.light and 0.45 or T.starA) * s[4] end)
					corner(st, FULL)
					e.stars[#e.stars + 1] = { st, s[1], n == 2 }
				end
			end
			if it.Icon then
				local pic = make("CanvasGroup", { Name = "Picture", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = cell })
				corner(pic, 12)
				paint(pic, "GroupTransparency", function(T) return T.light and 0.84 or 0.9 end)
				local ic = Icon(pic, it.Icon, 50, "acc1").Frame
				ic.Name, ic.AnchorPoint, ic.Position, ic.Rotation = "Icon", C, UDim2.new(1, -18, 0, 33), -10
			end
			e.t = label(cell, {
				Position = UDim2.fromOffset(14, 10),
				Size = UDim2.new(1, -24, 0, 14),
				Text = Mochi._sentence(it.Title),
				TextSize = 11,
				TextColor3 = "sub",
				TextXAlignment = LEFT,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			e.v = label(cell, {
				Position = UDim2.fromOffset(14, 26),
				Size = UDim2.new(1, -24, 0, 21),
				Text = tostring(it.Value or ""),
				FontFace = F_HEAD,
				TextSize = 17,
				TextXAlignment = LEFT,
				TextTruncate = Enum.TextTruncate.SplitWord,
			})
			cells[i] = e
			map[tostring(it.Title)] = e
		end
		local function fitValue(e)
			if e.w <= 0 then return end
			local w = measure(e.v.Text, F_HEAD, 17).X
			local size = math.max(12, math.min(17, 17 * (e.w - 24) / math.max(w, 1)))
			e.v.TextSize = textSize(F_HEAD, size)
			if fonted[e.v] then fonted[e.v][2] = size end
			for _, s in ipairs(e.stars) do
				local text = s[3] and w * size / 17 or e.tw
				s[1].Visible = e.w - s[2] > 14 + text + 6
			end
		end
		local beside
		onWidth(W, grid, function(w)
			local n = #items
			if n == 0 then return end
			local given = math.floor(tonumber(o.Columns) or 0)
			local tight = math.max(1, math.floor((w + GAP) / (100 + GAP)))
			local most = given >= 1 and math.min(given, tight) or math.max(1, math.floor((w + GAP) / (118 + GAP)))
			if given < 1 and beside then most = math.max(most, math.min(beside, tight)) end
			beside = most
			local lines = math.ceil(n / math.min(most, n))
			Mochi._high(W, grid, lines * (HIGH + GAP) - GAP)
			local i, thin = 0, math.huge
			for y = 0, lines - 1 do
				local cols = math.floor(n / lines) + (y < n % lines and 1 or 0)
				for x = 0, cols - 1 do
					i = i + 1
					local e = cells[i]
					e.w = (w - GAP * (cols - 1)) / cols
					thin = math.min(thin, e.w)
					e.cell.Position = UDim2.new(x / cols, GAP * x / cols, 0, y * (HIGH + GAP))
					e.cell.Size = UDim2.new(1 / cols, -GAP * (cols - 1) / cols, 0, HIGH)
				end
			end
			local small = 11
			for _, e in ipairs(cells) do
				small = math.min(small, 11 * (thin - 24) / math.max(measure(e.t.Text, F_BODY, 11).X + 1, 1))
			end
			small = math.max(9, small)
			for _, e in ipairs(cells) do
				e.t.TextSize = textSize(F_BODY, small)
				if fonted[e.t] then fonted[e.t][2] = small end
				e.tw = measure(e.t.Text, F_BODY, small).X
				fitValue(e)
			end
		end)
		local api = {}
		api.Set = method(api, function(title, value, bump)
			local e = map[tostring(title)]
			value = tostring(value)
			if not e or e.v.Text == value then return end
			e.v.Text = value
			fitValue(e)
			if bump == false then return end
			e.tok = e.tok + 1
			local my = e.tok
			paint(e.v, "TextColor3", "accText", 0.18)
			task.delay(0.18, function()
				if my == e.tok then paint(e.v, "TextColor3", "text", 0.27) end
			end)
		end)
		return api
	end)
	owner.AddSlider = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local Min, Max = tonumber(o.Min) or 0, tonumber(o.Max) or 100
		if Max <= Min then Max = Min + 1 end
		local Rounding = math.max(0, math.floor(tonumber(o.Rounding) or 0))
		local Suffix = tostring(o.Suffix or "")
		local R = buildRow(W, ctx, o, "Slider", {})
		local function fmt(v) return tostring(v) .. Suffix end
		local vw = 38
		for _, v in ipairs({ fmt(Min), fmt(Max), Rounding > 0 and fmt(Max - 10 ^ -Rounding) or "" }) do
			vw = math.max(vw, measure(v, F_BODY_X, 12).X + 3)
		end
		local ctl = frame(nil, { Name = "Slider", Size = UDim2.new(1, 0, 1, 0) })
		local valBox = make("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 6, 0.5, 0),
			Size = UDim2.fromOffset(vw + 12, 28),
			BackgroundTransparency = 1,
			Text = "",
			Role = "x", FontFace = F_BODY_X,
			TextSize = 12 * BODY_K,
			TextXAlignment = Enum.TextXAlignment.Right,
			ClearTextOnFocus = false,
			Parent = ctl,
		})
		make("UIPadding", { PaddingRight = UDim.new(0, 6), Parent = valBox })
		paint(valBox, "BackgroundColor3", "cardHi")
		paint(valBox, "TextColor3", "text")
		corner(valBox, 7)
		onHover(valBox, function() paint(valBox, "BackgroundTransparency", invA("cardHiA"), 0.15) end, function()
			if not valBox:IsFocused() then paint(valBox, "BackgroundTransparency", 1, 0.15) end
		end)
		local trk = box(ctl, "groove", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, -(vw + 11), 0, 6) }, "grooveA")
		corner(trk, 3)
		local fill = box(trk, "acc1", { Size = UDim2.new(0, 9, 1, 0) })
		corner(fill, 3)
		blend(fill, "acc1", "acc2")
		local hit = button(trk, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -6, 0.5, 0), Size = UDim2.new(1, 12, 0, 44) })
		local kn = knob(trk)
		kn.AnchorPoint = C
		local obj = nil
		obj = register(id, textApi(R, {
			Type = "Slider",
			Min = Min,
			Max = Max,
			Rounding = Rounding,
			Callback = o.Callback,
			Value = tonumber(o.Default) or Min,
		}))
		local glideT = 0
		obj.SetValue = method(obj, function(v, silent)
			local p = 10 ^ Rounding
			v = tonumber(v) or 0
			if v ~= v then v = obj.Value or Min end
			v = math.floor(math.clamp(v, Min, Max) * p + 0.5) / p
			local changed = v ~= obj.Value
			obj.Value = v
			local pct = (v - Min) / (Max - Min)
			tw(fill, glideT, { Size = UDim2.new(pct, 9 - 18 * pct, 1, 0) })
			tw(kn, glideT, { Position = UDim2.new(pct, 9 - 18 * pct, 0.5, 0) })
			if not valBox:IsFocused() then valBox.Text = fmt(v) end
			if not silent and changed then fire(obj) end
		end)
		obj.Value = nil
		obj.SetValue(tonumber(o.Default) or Min, true)
		glideT = 0.18
		local startX = 0
		local function setFromX(x)
			local a, s = trk.AbsolutePosition.X, trk.AbsoluteSize.X
			if s <= 0 then return end
			local r = kn.AbsoluteSize.X / 2
			obj.SetValue(Min + math.clamp((x - a - r) / math.max(s - 2 * r, 1), 0, 1) * (Max - Min))
		end
		dragger(hit, function(input)
			if R.Locked then return false end
			startX = pointerPos(input).X
			tab._page.ScrollingEnabled = false
			setFromX(startX)
		end, function(d)
			glideT = 0.06
			setFromX(startX + d.X)
		end, function()
			glideT = 0.18
			tab._page.ScrollingEnabled = true
		end)
		valBox.Focused:Connect(function()
			valBox.Text = tostring(obj.Value)
			valBox.SelectionStart = 1
			valBox.CursorPosition = #valBox.Text + 1
			paint(valBox, "BackgroundTransparency", invA("cardHiA"), 0.15)
		end)
		valBox.FocusLost:Connect(function()
			paint(valBox, "BackgroundTransparency", 1, 0.15)
			local n = tonumber((string.gsub(valBox.Text, "[^%d%.%-]", "")))
			obj.SetValue(n or obj.Value)
			valBox.Text = fmt(obj.Value)
		end)
		R.Fit(ctl, 138 + 11 + vw, 18, function() end)
		R.Finish()
		return obj
	end)
	owner.AddSegmented = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local Values = listOf(o.Values)
		local R = buildRow(W, ctx, o, "Segmented", {})
		local natural, xs, ws, total = {}, {}, {}, 6
		for i, v in ipairs(Values) do
			natural[i] = measure(tostring(v), F_BODY_X, 12).X + 24
			total = total + natural[i]
		end
		local seg = box(nil, "well", { Name = "Choices", Size = UDim2.fromOffset(total, 32) }, "wellA")
		corner(seg, 10)
		local pill = box(seg, "acc1", { Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(10, 26) })
		corner(pill, 7)
		sheen(pill, "acc1")
		local btns = {}
		local obj = nil
		local function drawSeg(animate)
			local idx = nil
			for i, v in ipairs(Values) do
				if v == obj.Value then idx = i end
			end
			for i, b in ipairs(btns) do
				paint(b.l, "TextColor3", i == idx and "onAcc" or (b.hover and "text" or "sub"), animate and 0.2 or 0)
			end
			pill.Visible = idx ~= nil
			if not idx or not xs[idx] then return end
			tw(pill, animate and 0.25 or 0, { Position = UDim2.fromOffset(xs[idx], 3), Size = UDim2.fromOffset(ws[idx], 26) })
		end
		for i, v in ipairs(Values) do
			local b = button(seg, { Size = UDim2.fromOffset(natural[i], 26) })
			local l = label(b, { Size = UDim2.fromScale(1, 1), Text = tostring(v), TextSize = 12, TextColor3 = "sub", TextTruncate = Enum.TextTruncate.AtEnd })
			local e = { b = b, l = l, hover = false }
			btns[i] = e
			onHover(b, function()
				e.hover = true
				if obj.Value ~= v then paint(l, "TextColor3", "text", 0.2) end
			end, function()
				e.hover = false
				if obj.Value ~= v then paint(l, "TextColor3", "sub", 0.2) end
			end)
			W._press(b, function() obj.SetValue(v) end)
		end
		local def = listDefault(Values, o.Default)
		if def == nil then def = Values[1] end
		obj = register(id, textApi(R, { Type = "Segmented", Values = Values, Callback = o.Callback, Value = def }))
		obj.SetValue = method(obj, function(v)
			local ok = false
			for _, x in ipairs(Values) do
				if x == v then ok = true end
			end
			if not ok then return end
			obj.Value = v
			drawSeg(true)
			fire(obj)
		end)
		R.Fit(seg, total, 32, function(beside, room)
			local n = math.max(#btns, 1)
			local texts = total - 6 - 24 * n
			local side = math.clamp((room - 6 - texts) / n, 8, 24)
			local k = math.clamp((room - 6 - side * n) / math.max(texts, 1), 0, 1)
			local x = 3
			for i, e in ipairs(btns) do
				xs[i], ws[i] = x, math.floor((natural[i] - 24) * k + side)
				e.b.Position, e.b.Size = UDim2.fromOffset(x, -3), UDim2.fromOffset(ws[i], 38)
				local size = k < 1 and math.max(9.5, math.floor(24 * k) / 2) or 12
				e.l.TextSize = textSize(F_BODY, size)
				if fonted[e.l] then fonted[e.l][2] = size end
				x = x + ws[i]
			end
			seg.Size = UDim2.fromOffset(x + 3, 32)
			drawSeg(false)
		end)
		R.Finish()
		return obj
	end)
	owner.AddInput = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local maxLen = tonumber(o.MaxLength)
		local focusField
		local R = buildRow(W, ctx, o, "Input", { Click = true, OnClick = function() focusField() end })
		local field, fs = well(nil, { Name = "Field", Size = UDim2.new(1, 0, 0, 30) }, 10)
		local x = button(field, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(18, 18), Visible = false })
		center(Icon(x, "x", 11, "sub").Frame)
		local inp = make("TextBox", {
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -20, 1, 0),
			BackgroundTransparency = 1,
			Text = tostring(o.Default or ""),
			PlaceholderText = tostring(o.Placeholder or ""),
			FontFace = F_BODY,
			TextSize = textSize(F_BODY, 12),
			TextXAlignment = LEFT,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			Parent = field,
		})
		paint(inp, "TextColor3", "text")
		paint(inp, "PlaceholderColor3", "faint")
		local function hasText(on)
			x.Visible = on
			inp.Size = UDim2.new(1, on and -(12 + 6 + 18 + 4) or -20, 1, 0)
		end
		local obj = nil
		local muted = false
		obj = register(id, textApi(R, { Type = "Input", Callback = o.Callback, Value = inp.Text }))
		obj.SetValue = method(obj, function(v)
			v = tostring(v or "")
			obj.Value = v
			muted = true
			inp.Text = v
			muted = false
			hasText(v ~= "")
			fire(obj)
		end)
		hasText(inp.Text ~= "")
		inp:GetPropertyChangedSignal("Text"):Connect(function()
			if muted then return end
			local t = inp.Text
			if o.Numeric then t = string.gsub(t, "[^%d%.%-]", "") end
			if maxLen then t = Mochi._cut(t, maxLen) end
			if t ~= inp.Text then
				muted = true
				inp.Text = t
				muted = false
			end
			hasText(t ~= "")
			if not o.Finished and t ~= obj.Value then obj.SetValue(t) end
		end)
		inp.Focused:Connect(function() fieldFocus(fs, true) end)
		inp.FocusLost:Connect(function()
			fieldFocus(fs, false)
			if o.Finished and inp.Text ~= obj.Value then obj.SetValue(inp.Text) end
		end)
		W._press(x, function()
			obj.SetValue("")
			inp:CaptureFocus()
		end)
		function focusField()
			if not R.Locked then inp:CaptureFocus() end
		end
		R.Fit(field, 184, 30, function() end)
		R.Finish()
		return obj
	end)
	owner.AddKeybind = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local obj = nil
		local listen = nil
		local listening = false
		local function stopMe() listen(false) end
		local R = buildRow(W, ctx, o, "Keybind", {
			Click = true,
			OnClick = function() listen(not listening) end,
		})
		local hold = frame(nil, { Name = "Keys", Size = UDim2.fromOffset(80, 26) })
		local setHold = R.Fit(hold, 80, 26, function() end, 60)
		local cap = box(hold, "cardHi", { Name = "Key", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(28, 26) }, "cardHiA")
		corner(cap, 8)
		local capS = stroke(cap, "edge", "edgeA", 1)
		local capL = label(cap, { Size = UDim2.fromScale(1, 1), Role = "x", FontFace = F_BODY_X, TextSize = 12 })
		local modeB = button(hold, { Name = "Mode", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -36, 0.5, 0), Size = UDim2.fromOffset(40, 40) })
		local modeL = label(modeB, { Size = UDim2.fromScale(1, 1), TextSize = 11, TextColor3 = "faint" })
		onHover(modeB, function() paint(modeL, "TextColor3", "text", 0.15) end, function() paint(modeL, "TextColor3", "faint", 0.15) end)
		local down, blinkT = false, nil
		local function capLook()
			local hot = listening or down
			paint(capS, "Color", hot and "acc1" or "edge", 0.15)
			paint(capS, "Transparency", hot and 0 or invA("edgeA"), 0.15)
			paint(capL, "TextColor3", hot and "accText" or "text", 0.15)
		end
		local function drawKb()
			local key = listening and "…" or tostring(obj.Value)
			capL.Text = key
			modeL.Text = obj.Mode
			local cw = math.max(28, measure(key, F_BODY_X, 12).X + 20)
			local mw = measure(obj.Mode, F_BODY, 11).X + 8
			cap.Size = UDim2.fromOffset(cw, 26)
			modeB.Size = UDim2.fromOffset(mw, 40)
			modeB.Position = UDim2.new(1, -(cw + 7), 0.5, 0)
			hold.Size = UDim2.fromOffset(mw + 7 + cw, 26)
			setHold(mw + 7 + cw)
		end
		function listen(on)
			if R.Locked then return end
			listening = on
			if blinkT then
				blinkT:Cancel()
				blinkT = nil
			end
			capL.TextTransparency = 0
			if on then
				if W._listenStop and W._listenStop ~= stopMe then W._listenStop() end
				W._listenStop, W._listenAt = stopMe, R._slot
				blinkT = loopTween(capL, 0.5, { TextTransparency = 0.55 })
				W._listening = function(name)
					listen(false)
					if name then obj.SetValue(name) end
				end
			elseif W._listenStop == stopMe then
				W._listening = nil
				W._listenStop = nil
			end
			capLook()
			drawKb()
		end
		obj = register(id, textApi(R, {
			Type = "Keybind",
			Value = keyName(o.Default) or "None",
			Mode = MODES_KB[o.Mode] and o.Mode or "Toggle",
			Toggled = false,
			Callback = o.Callback,
		}))
		local clicks, held = {}, false
		obj.OnChanged = method(obj, function(fn)
			if type(fn) == "function" then obj._cbs[#obj._cbs + 1] = fn end
			return obj
		end)
		obj.GetState = method(obj, function()
			if obj.Mode == "Always" then return true end
			if obj.Mode == "Hold" then return held end
			return obj.Toggled
		end)
		obj.OnClick = method(obj, function(fn)
			if type(fn) == "function" then clicks[#clicks + 1] = fn end
			return obj
		end)
		local function emit()
			local s = obj.GetState()
			safeCall(obj.Callback, s)
			for _, f in ipairs(clicks) do safeCall(f, s) end
		end
		local function letGo(newMode)
			down = false
			if newMode then obj.Toggled = false end
			if held then
				held = false
				emit()
			end
			capLook()
		end
		obj.SetValue = method(obj, function(key, mode)
			local newMode = MODES_KB[mode] ~= nil and mode ~= obj.Mode
			if newMode or (keyName(key) or "None") ~= obj.Value then letGo(newMode) end
			obj.Value = keyName(key) or "None"
			if MODES_KB[mode] then obj.Mode = mode end
			if listening then listen(false) end
			drawKb()
			safeCall(o.ChangedCallback, obj.Value)
			for _, f in ipairs(obj._cbs) do safeCall(f, obj.Value) end
		end)
		function obj._down(name)
			if name ~= obj.Value or R.Locked then return end
			down = true
			capLook()
			if obj.Mode == "Always" then return end
			if obj.Mode == "Toggle" then obj.Toggled = not obj.Toggled else held = true end
			emit()
		end
		function obj._up(name)
			if name ~= obj.Value or not down then return end
			down = false
			capLook()
			if obj.Mode ~= "Hold" then return end
			held = false
			emit()
		end
		local function cycle()
			if R.Locked then return end
			local nextMode = { Toggle = "Hold", Hold = "Always", Always = "Toggle" }
			letGo(true)
			obj.Mode = nextMode[obj.Mode]
			drawKb()
		end
		R._card.MouseButton2Click:Connect(cycle)
		W._press(modeB, cycle)
		W._keybinds[#W._keybinds + 1] = obj
		drawKb()
		capL:GetPropertyChangedSignal("FontFace"):Connect(drawKb)
		R.Finish()
		return obj
	end)
	owner.AddDropdown = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local Multi, AllowNull = o.Multi == true, o.AllowNull == true
		local openList = nil
		local R = buildRow(W, ctx, o, "Dropdown", { Click = true, OnClick = function() openList() end })
		local bx = button(nil, { Name = "Value", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
		local setWidth = R.Fit(bx, 128, 30, function() end, 150)
		paint(bx, "BackgroundColor3", "cardHi")
		paint(bx, "BackgroundTransparency", invA("cardHiA"))
		corner(bx, 10)
		local txt = label(bx, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -36, 1, 0), TextSize = 12, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
		local more = label(bx, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -29, 0, 0), Size = UDim2.new(0, 24, 1, 0), Role = "x", FontFace = F_BODY_X, TextSize = 11, TextColor3 = "accText", TextXAlignment = Enum.TextXAlignment.Right, Visible = false })
		local chev = Icon(bx, "chevron-down", 14, "sub")
		chev.Frame.AnchorPoint = Vector2.new(1, 0.5)
		chev.Frame.Position = UDim2.new(1, -9, 0.5, 0)
		local isOpen, hovered = false, false
		local obj = nil
		obj = register(id, textApi(R, { Type = "Dropdown", Values = {}, Multi = Multi, Callback = o.Callback, Value = Multi and {} or nil }))
		for i, v in ipairs(listOf(o.Values)) do obj.Values[i] = v end
		local function boxLook()
			local hot = isOpen or hovered
			paint(bx, "BackgroundTransparency", hot and function(T) return 1 - math.min(1, T.cardHiA * 1.5) end or invA("cardHiA"), 0.15)
			tw(chev.Frame, 0.25, { Rotation = isOpen and 180 or 0 })
			chev.SetColor(hot and "text" or "sub", 0.15)
		end
		onHover(bx, function()
			hovered = true
			boxLook()
		end, function()
			hovered = false
			boxLook()
		end)
		local function render()
			local shown, extra = "", 0
			if Multi then
				local sel = {}
				for _, k in ipairs(obj.Values) do
					if obj.Value[k] then sel[#sel + 1] = tostring(k) end
				end
				shown = sel[1] or "None"
				extra = #sel - 1
				paint(txt, "TextColor3", #sel == 0 and "faint" or "text")
			else
				shown = obj.Value ~= nil and tostring(obj.Value) or "Select…"
				paint(txt, "TextColor3", obj.Value == nil and "faint" or "text")
			end
			txt.Text = shown
			local mw = 0
			more.Visible = extra > 0
			if extra > 0 then
				more.Text = "+" .. extra
				mw = measure(more.Text, F_BODY_X, 11).X + 2
				more.Size = UDim2.new(0, mw, 1, 0)
				mw = mw + 5
			end
			local w = math.clamp(math.ceil(12 + measure(shown, F_BODY, 12).X + mw + 6 + 14 + 9), 128, 240)
			txt.Size = UDim2.new(1, -(12 + mw + 6 + 14 + 9), 1, 0)
			setWidth(w)
		end
		local openP = nil
		obj.SetValues = method(obj, function(list)
			obj.Values = {}
			for i, v in ipairs(listOf(list)) do obj.Values[i] = v end
			render()
			if openP and not openP.closed then openP.redraw(true) end
		end)
		obj.SetValue = method(obj, function(v)
			if Multi then
				obj.Value = toSet(v)
			else
				obj.Value = v
			end
			render()
			if openP and not openP.closed then openP.relook() end
			fire(obj)
		end)
		if Multi then
			obj.Value = toSet(o.Default)
		else
			obj.Value = listDefault(obj.Values, o.Default)
		end
		render()
		txt:GetPropertyChangedSignal("FontFace"):Connect(render)
		local function buildList(inner, P)
			openP = P
			local q, y = "", 0
			local values = obj.Values
			local searchable = o.Searchable
			if searchable == nil then searchable = #values > 6 end
			if searchable then
				local sf, sfs = well(inner, { Name = "Search", Size = UDim2.new(1, 0, 0, 30) }, 9)
				local sic = Icon(sf, "search", 14, "faint")
				sic.Frame.AnchorPoint = Vector2.new(0, 0.5)
				sic.Frame.Position = UDim2.new(0, 9, 0.5, 0)
				local si = make("TextBox", {
					Position = UDim2.fromOffset(29, 0),
					Size = UDim2.new(1, -37, 1, 0),
					BackgroundTransparency = 1,
					Text = "",
					PlaceholderText = "Search…",
					FontFace = F_BODY,
					TextSize = textSize(F_BODY, 12),
					TextXAlignment = LEFT,
					ClearTextOnFocus = false,
					ClipsDescendants = true,
					Parent = sf,
				})
				paint(si, "TextColor3", "text")
				paint(si, "PlaceholderColor3", "faint")
				si.Focused:Connect(function() fieldFocus(sfs, true) end)
				si.FocusLost:Connect(function() fieldFocus(sfs, false) end)
				si:GetPropertyChangedSignal("Text"):Connect(function()
					q = Mochi._lower(si.Text)
					P.redraw()
				end)
				if UserInputService.KeyboardEnabled then
					task.delay(0.03, function()
						if si.Parent and not P.closed then si:CaptureFocus() end
					end)
				end
				y = 36
			end
			local list = make("ScrollingFrame", {
				Name = "List",
				Position = UDim2.fromOffset(0, y),
				Size = UDim2.new(1, 0, 0, 40),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 0,
				ScrollBarImageTransparency = 1,
				CanvasSize = UDim2.new(),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Parent = inner,
			})
			local lookBar = Mochi._listBar(list, inner)
			local foot, setAll = nil, nil
			if Multi then
				foot = frame(inner, { Name = "Foot", Size = UDim2.new(1, 0, 0, 33) })
				box(foot, "line", { Position = UDim2.fromOffset(6, 5), Size = UDim2.new(1, -12, 0, 1) }, "lineA")
				local function footBtn(text, xa, on)
					local b = button(foot, { AnchorPoint = Vector2.new(xa, 0), Position = UDim2.new(xa, 0, 0, 10), Size = UDim2.fromOffset(measure(text, F_BODY, 11.5).X + 16, 24) })
					corner(b, 7)
					paint(b, "BackgroundColor3", "tint")
					local l = label(b, { Size = UDim2.fromScale(1, 1), Text = text, TextSize = 11.5, TextColor3 = "sub" })
					onHover(b, function()
						paint(b, "BackgroundTransparency", invA("tintA"), 0.12)
						paint(l, "TextColor3", "accText", 0.12)
					end, function()
						paint(b, "BackgroundTransparency", 1, 0.12)
						paint(l, "TextColor3", "sub", 0.12)
					end)
					b.Activated:Connect(function()
						if not P.closed then setAll(on) end
					end)
				end
				footBtn("Select all", 0, true)
				footBtn("Clear", 1, false)
			end
			local function picked(v)
				return (Multi and obj.Value[v] == true) or (not Multi and obj.Value == v)
			end
			local items = {}
			local ih = UserInputService.TouchEnabled and 36 or 30
			local fill = nil
			local function relook(t)
				if not P.closed then fill(t or 0.12) end
			end
			P.relook = relook
			local gut = 0
			local function item(i, v, at)
				local b = button(list, { Name = "Item", Position = UDim2.fromOffset(0, (at - 1) * (ih + 1)), Size = UDim2.new(1, -gut, 0, ih), LayoutOrder = i })
				corner(b, 8)
				local l = label(b, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -38, 1, 0), Text = tostring(v), TextSize = 12, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
				local slot = frame(b, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(15, 15) })
				local empty, full = nil, nil
				if Multi then
					empty = box(slot, "well", { Size = UDim2.fromScale(1, 1) }, "wellA")
					corner(empty, 5)
					stroke(empty, "lineWell", "lineWellA", 1)
				end
				local e = { b = b, v = v }
				local hover = false
				function e.look(t)
					if P.closed then return end
					local on = picked(v)
					e.on = on
					local alpha = on and invA("tintA") or hover and invA("hoverA") or 1
					paint(b, "BackgroundColor3", on and "tint" or "hover")
					paint(b, "BackgroundTransparency", alpha, t)
					paint(l, "TextColor3", (on or hover) and "text" or "sub", t)
					if on and not full then
						full = Multi and box(slot, "acc1", { Size = UDim2.fromScale(1, 1) }) or frame(slot, { Size = UDim2.fromScale(1, 1) })
						if Multi then
							corner(full, 5)
							sheen(full, "acc1")
						end
						center(Icon(full, "check", Multi and 11 or 14, Multi and "onAcc" or "accText", { Stroke = 3 }).Frame)
					end
					if full then full.Visible = on end
					if empty then empty.Visible = not on end
				end
				e.look(0)
				onHover(b, function()
					hover = true
					e.look(0.12)
				end, function()
					hover = false
					e.look(0.12)
				end)
				Mochi._tap(b, function()
					if P.closed then return end
					if Multi then
						if obj.Value[v] then obj.Value[v] = nil else obj.Value[v] = true end
						render()
						fire(obj)
						relook()
					else
						if picked(v) and AllowNull then obj.Value = nil else obj.Value = v end
						relook(0)
						render()
						fire(obj)
						W._pickedAt = os.clock()
						if not P.closed then W.ClosePopup() end
					end
				end)
				items[i] = e
				return e
			end
			function setAll(on)
				obj.Value = {}
				if on then
					for _, k in ipairs(obj.Values) do obj.Value[k] = true end
				end
				render()
				fire(obj)
				relook()
			end
			local none = label(list, { Name = "None", Size = UDim2.new(1, 0, 0, 40), Text = "No matches", TextSize = 12, TextColor3 = "faint", Visible = false })
			local order, lh = {}, 40
			function fill(t)
				local k = list.AbsoluteSize.Y / math.max(1, list.Size.Y.Offset)
				if k <= 0 or P.closed then return end
				local first = math.floor(list.CanvasPosition.Y / k / (ih + 1)) + 1
				for at = math.max(1, first - 2), math.min(#order, first + math.ceil(lh / ih) + 2) do
					local i = order[at]
					local e = items[i]
					if not e then
						item(i, values[i], at)
					elseif e.on ~= picked(e.v) then
						e.look(t or 0)
					end
				end
			end
			list:GetPropertyChangedSignal("CanvasPosition"):Connect(function() fill() end)
			local checks = Mochi._iconsInSight(list)
			local fillTok = 0
			function P.redraw(keep)
				fillTok = fillTok + 1
				local my = fillTok
				if values ~= obj.Values then
					values = obj.Values
					for i, e in pairs(items) do
						if e.v ~= values[i] then
							items[i] = nil
							e.b:Destroy()
						end
					end
				end
				order = {}
				local place = {}
				for i, v in ipairs(values) do
					if q == "" or Mochi._has(tostring(v), q) then
						order[#order + 1] = i
						place[i] = #order
					end
				end
				local n = #order
				local tall = n * ih + (n - 1)
				lh = n == 0 and 40 or math.min(ih == 36 and 240 or 204, tall)
				local long = n > 0 and tall > lh
				gut = long and 8 or 0
				for i, e in pairs(items) do
					e.b.Visible = place[i] ~= nil
					if place[i] then
						e.b.Position, e.b.Size = UDim2.fromOffset(0, (place[i] - 1) * (ih + 1)), UDim2.new(1, -gut, 0, ih)
					end
				end
				none.Visible = n == 0
				list.ScrollBarThickness = long and 3 or 0
				list.ScrollingEnabled = long
				list.CanvasSize = UDim2.fromOffset(0, long and tall or 0)
				lookBar()
				local t = P.live and 0.14 or 0
				if P.live then
					local k = list.AbsoluteSize.Y / math.max(1, list.Size.Y.Offset)
					Mochi._listNew = os.clock()
					list.CanvasPosition = Vector2.new(0, keep and math.min(list.CanvasPosition.Y, math.max(0, tall - lh) * k) or 0)
				end
				tw(list, t, { Size = UDim2.new(1, 0, 0, lh) })
				local total = y + lh
				if foot then
					tw(foot, t, { Position = UDim2.fromOffset(0, total) })
					total = total + 34
				end
				P.Resize(total)
				if not P.live then
					local at = not Multi and table.find(values, obj.Value)
					if at and at > 5 then
						local k = list.AbsoluteSize.Y / lh
						Mochi._listNew = os.clock()
						list.CanvasPosition = Vector2.new(0, math.max(0, ((at - 1) * (ih + 1) - 87) * k))
					end
				end
				fill()
				checks.changed()
				task.spawn(function()
					task.wait(0.25)
					local made = 0
					for at, i in ipairs(order) do
						if my ~= fillTok or P.closed or not isAlive(list) then return end
						if not items[i] then
							item(i, values[i], at)
							made = made + 1
							if made >= 120 then return end
							if made % 4 == 0 then RunService.Heartbeat:Wait() end
						end
					end
				end)
				return total
			end
			return P.redraw()
		end
		local function listWidth()
			local w = 0
			for i, v in ipairs(obj.Values) do
				if i > 80 then break end
				w = math.max(w, measure(tostring(v), F_BODY, 12).X)
			end
			return math.clamp(w + 12 + 10 + 38, Multi and 184 or 168, 270)
		end
		function openList()
			if R.Locked then return end
			W._openPopup(bx, buildList, listWidth(), function()
				isOpen = false
				boxLook()
			end, R._slot)
			isOpen = W._popupAnchor() == bx
			boxLook()
		end
		W._press(bx, openList, true)
		R.Finish()
		return obj
	end)
	owner.AddColorpicker = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local obj = nil
		local openPicker = nil
		local sw = nil
		local R = buildRow(W, ctx, o, "Colorpicker", {
			Click = true,
			OnClick = function() openPicker() end,
		})
		sw = frame(R.Right(42, 24), { Name = "Swatch", Size = UDim2.fromScale(1, 1) })
		corner(sw, 9)
		if o.Transparency ~= nil then
			local swClip = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = sw })
			corner(swClip, 9)
			checker(swClip, 42, 24)
		end
		local swC = frame(sw, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
		corner(swC, 9)
		stroke(swC, "edgeHi", "edgeHiA", 1)
		obj = register(id, textApi(R, {
			Type = "Colorpicker",
			Value = toColor(o.Default) or hex("#ff8fcf"),
			Transparency = tonumber(o.Transparency),
			Callback = o.Callback,
		}))
		local function paintSwatch()
			swC.BackgroundColor3 = obj.Value
			swC.BackgroundTransparency = obj.Transparency or 0
		end
		obj.SetValueRGB = method(obj, function(c, a)
			obj.Value = toColor(c) or obj.Value
			if a ~= nil and obj.Transparency ~= nil then obj.Transparency = math.clamp(tonumber(a) or 0, 0, 1) end
			paintSwatch()
			fire(obj)
		end)
		obj.SetValue = obj.SetValueRGB
		paintSwatch()
		openPicker = function()
			if R.Locked then return end
			local hh, s, v = obj.Value:ToHSV()
			local a = obj.Transparency or 0
			local hasA = obj.Transparency ~= nil
			local cw = math.min(340, W._size().X - 32)
			local inner = cw - 40
			local ch = 20 + 22 + 14 + 150 + 12 + 12 + (hasA and 24 or 0) + 14 + 28 + 12 + 32 + 18 + 32 + 20
			W._openDialog(cw, ch, function(card)
				local y = 20
				local updateRef = nil
				label(card, { Position = UDim2.fromOffset(20, y), Size = UDim2.new(1, -40, 0, 22), Text = R.Title, FontFace = F_HEAD, TextSize = 17, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
				y = y + 22 + 14
				local sv = button(card, { Position = UDim2.fromOffset(20, y), Size = UDim2.fromOffset(inner, 150), BackgroundTransparency = 0 })
				corner(sv, 12)
				local wl = frame(sv, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = WHITE })
				corner(wl, 12)
				make("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = wl })
				local bl = frame(sv, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = BLACK })
				corner(bl, 12)
				make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = bl })
				local svDot = frame(sv, { AnchorPoint = C, Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 0, BackgroundColor3 = WHITE })
				corner(svDot, UDim.new(0.5, 0))
				stroke(svDot, BLACK, 0.35, 1)
				local svIn = frame(svDot, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 0 })
				corner(svIn, UDim.new(0.5, 0))
				y = y + 150 + 12
				local function bar(yy)
					local b = button(card, { Position = UDim2.fromOffset(20, yy), Size = UDim2.fromOffset(inner, 12) })
					local dot = frame(b, { AnchorPoint = C, Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 0, BackgroundColor3 = WHITE, ZIndex = 3 })
					corner(dot, UDim.new(0.5, 0))
					stroke(dot, BLACK, 0.3, 1)
					local dIn = frame(dot, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 0, ZIndex = 3 })
					corner(dIn, UDim.new(0.5, 0))
					return b, dot, dIn
				end
				local hue, hueDot, hueIn = bar(y)
				local hueBg = frame(hue, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = WHITE })
				corner(hueBg, UDim.new(0.5, 0))
				local stops = {}
				for i = 0, 6 do stops[#stops + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 1, 1)) end
				make("UIGradient", { Color = ColorSequence.new(stops), Parent = hueBg })
				y = y + 12
				local alpha, alphaDot, alphaG = nil, nil, nil
				if hasA then
					y = y + 12
					local aIn0
					alpha, alphaDot, aIn0 = bar(y)
					aIn0.BackgroundTransparency = 1
					local aClip = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = alpha })
					corner(aClip, UDim.new(0.5, 0))
					checker(aClip, inner, 12)
					alphaG = frame(aClip, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
					make("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = alphaG })
					y = y + 12
				end
				y = y + 14
				local pz = math.min(28, (inner - 7 * 6) / 8)
				for i, hx in ipairs(CP_PRESETS) do
					local p = button(card, { Position = UDim2.fromOffset(20 + (i - 1) * (pz + 6) + 2, y + 2), Size = UDim2.fromOffset(pz - 4, pz - 4), BackgroundTransparency = 0, BackgroundColor3 = hex(hx) })
					corner(p, 7)
					stroke(p, "edgeHi", "edgeHiA", 1)
					pressScale(p, p, 0.92)
					p.Activated:Connect(function()
						hh, s, v = hex(hx):ToHSV()
						updateRef()
					end)
				end
				y = y + 28 + 12
				local prev = frame(card, { Position = UDim2.fromOffset(21, y + 1), Size = UDim2.fromOffset(54, 30) })
				stroke(prev, "edgeHi", "edgeHiA", 1)
				corner(prev, 10)
				local pClip = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = prev })
				corner(pClip, 10)
				checker(pClip, 54, 30)
				frame(pClip, { Size = UDim2.fromScale(0.5, 1), BackgroundTransparency = obj.Transparency or 0, BackgroundColor3 = obj.Value })
				local neu = frame(pClip, { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1), BackgroundTransparency = 0 })
				local function field(x, w)
					local f, fs = well(card, { Position = UDim2.fromOffset(x + 1, y + 1), Size = UDim2.fromOffset(w - 2, 30) }, 10)
					local tb = make("TextBox", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = "",
						Role = "x", FontFace = F_BODY_X,
						TextSize = 12 * BODY_K,
						ClearTextOnFocus = false,
						Parent = f,
					})
					paint(tb, "TextColor3", "text")
					tb.Focused:Connect(function() fieldFocus(fs, true) end)
					tb.FocusLost:Connect(function() fieldFocus(fs, false) end)
					return f, tb
				end
				local aW = hasA and 58 or 0
				local hexW = inner - 56 - 8 - (hasA and (aW + 8) or 0)
				local hexF, hexIn = field(20 + 56 + 8, hexW)
				label(hexF, { Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(10, 30), Text = "#", Role = "x", FontFace = F_BODY_X, TextSize = 12, TextColor3 = "faint", TextXAlignment = LEFT })
				hexIn.Position = UDim2.fromOffset(22, 0)
				hexIn.Size = UDim2.new(1, -30, 1, 0)
				hexIn.TextXAlignment = LEFT
				local aIn = nil
				if hasA then
					local _, tb = field(20 + inner - aW, aW)
					aIn = tb
				end
				y = y + 32 + 18
				local muted, shownHex = false, nil
				local function update(skipHex)
					local col = Color3.fromHSV(hh, s, v)
					sv.BackgroundColor3 = Color3.fromHSV(hh, 1, 1)
					svDot.Position = UDim2.fromScale(s, 1 - v)
					svIn.BackgroundColor3 = col
					hueDot.Position = UDim2.fromScale(hh, 0.5)
					hueIn.BackgroundColor3 = Color3.fromHSV(hh, 1, 1)
					if alpha then
						alphaG.BackgroundColor3 = col
						alphaDot.Position = UDim2.fromScale(a, 0.5)
						if not aIn:IsFocused() then aIn.Text = math.floor(a * 100 + 0.5) .. "%" end
					end
					neu.BackgroundColor3 = col
					neu.BackgroundTransparency = a
					if not skipHex then
						muted = true
						shownHex = string.upper(col:ToHex())
						hexIn.Text = shownHex
						muted = false
					end
				end
				updateRef = update
				local function area(o2, fn)
					local sx, sy = 0, 0
					local function at(px, py)
						local ap, as = o2.AbsolutePosition, o2.AbsoluteSize
						if as.X <= 0 or as.Y <= 0 then return end
						fn(math.clamp((px - ap.X) / as.X, 0, 1), math.clamp((py - ap.Y) / as.Y, 0, 1))
						update()
					end
					dragger(o2, function(input)
						local p = pointerPos(input)
						sx, sy = p.X, p.Y
						at(sx, sy)
					end, function(d)
						at(sx + d.X, sy + d.Y)
					end)
				end
				area(sv, function(x, yy)
					s = x
					v = 1 - yy
				end)
				area(hue, function(x) hh = math.min(x, 0.9997) end)
				if alpha then area(alpha, function(x) a = x end) end
				hexIn:GetPropertyChangedSignal("Text"):Connect(function()
					if muted or hexIn.Text == shownHex then return end
					shownHex = nil
					local c = toColor(hexIn.Text)
					if c then
						hh, s, v = c:ToHSV()
						update(true)
					end
				end)
				hexIn.FocusLost:Connect(function() update() end)
				if aIn then
					aIn.FocusLost:Connect(function()
						local n = tonumber((string.gsub(aIn.Text, "[^%d%.]", ""))) or 0
						a = math.clamp(n / 100, 0, 1)
						update()
					end)
				end
				update()
				local bw = (inner - 8) / 2
				W._dialogButton(card, 20, y, bw, "cardHi", "Cancel", function() W._closeDialog() end)
				W._dialogButton(card, 20 + bw + 8, y, bw, "accent", "Done", function()
					W._closeDialog()
					obj.SetValueRGB(Color3.fromHSV(hh, s, v), hasA and math.floor(a * 100 + 0.5) / 100 or nil)
				end)
			end)
		end
		R.Finish()
		return obj
	end)
	owner.AddThemePicker = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		ctx.elements = ctx.elements + 1
		local grid = frame(ctx.block(), { Name = "Theme", Size = UDim2.new(1, 0, 0, 154), LayoutOrder = ctx.next() })
		local R = { Title = tostring(o.Title or "Theme"), Description = tostring(o.Description or ""), _slot = grid, _fold = ctx.fold }
		W._index[#W._index + 1] = { title = R.Title, desc = R.Description, type = "Theme", R = R, icon = o.Icon, tab = tab, section = section }
		local cards = {}
		local obj = nil
		for i, name in ipairs(Mochi.Themes) do
			local T = buildTheme(name)
			local card = button(grid, { Name = name, BackgroundTransparency = 0, BackgroundColor3 = T.bg })
			corner(card, 13)
			HAS.light(card, 13, T)
			local m = newMascot(card, 38, "normal", T)
			m.Root.Position = UDim2.fromOffset(12, 17)
			local nameL = label(card, { Position = UDim2.fromOffset(60, 18), Size = UDim2.new(1, -86, 0, 17), Text = name, TextSize = 13, TextColor3 = T.text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
			local bar = frame(card, { Position = UDim2.fromOffset(60, 42), Size = UDim2.new(1, -110, 0, 8), BackgroundTransparency = 0 })
			corner(bar, 4)
			blend(bar, T.acc1, T.acc2)
			local bar2 = frame(card, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 42), Size = UDim2.fromOffset(26, 8), BackgroundTransparency = 1 - T.cardHiA, BackgroundColor3 = T.cardHi })
			corner(bar2, 4)
			local rim = frame(card, { Name = "Rim", Size = UDim2.fromScale(1, 1), ZIndex = 3 })
			corner(rim, 13)
			local s = stroke(rim, T.edgeHi, T.edgeHiA, 1)
			local check = frame(card, { Name = "Check", AnchorPoint = C, Position = UDim2.new(1, -19, 0, 19), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 0, BackgroundColor3 = T.acc1, ZIndex = 3 })
			corner(check, UDim.new(0.5, 0))
			center(Icon(check, "check", 11, T.onAcc, { Stroke = 3.2 }).Frame)
			local pop = make("UIScale", { Parent = check })
			local hovered = false
			local c = { card = card, active = false, hop = m.Pop }
			function c.fit(narrow)
				m.Root.Position = UDim2.fromOffset(narrow and 6 or 12, 17)
				nameL.Position, nameL.Size = UDim2.fromOffset(narrow and 48 or 60, narrow and 24 or 18), UDim2.new(1, narrow and -52 or -86, 0, 17)
				bar.Position, bar.Size = UDim2.fromOffset(narrow and 48 or 60, narrow and 46 or 42), UDim2.new(1, narrow and -90 or -110, 0, 8)
				bar2.Position = UDim2.new(1, narrow and -10 or -20, 0, narrow and 46 or 42)
				check.Position = UDim2.new(1, narrow and -14 or -19, 0, narrow and 14 or 19)
			end
			function c.look(animate, picked)
				local t = animate and 0.18 or 0
				s.Thickness = c.active and 2 or 1
				tw(s, t, {
					Color = (c.active or hovered) and T.acc1 or T.edgeHi,
					Transparency = c.active and 0 or hovered and 0.45 or 1 - T.edgeHiA,
				})
				check.Visible = c.active
				m.SetMood(c.active and "happy" or "normal", not picked)
				if picked then
					pop.Scale = 0.5
					tw(pop, 0.25, { Scale = 1 }, BACK)
				end
			end
			onHover(card, function()
				hovered = true
				c.look(true)
			end, function()
				hovered = false
				c.look(true)
			end)
			W._press(card, function() obj.SetValue(name) end)
			cards[name] = c
			c.i = i
		end
		onWidth(W, grid, function(w)
			local cols = w >= 380 and 3 or 2
			for _, c in pairs(cards) do
				local x, y = (c.i - 1) % cols, math.floor((c.i - 1) / cols)
				local cw = math.floor((w - 10 * (cols - 1)) / cols)
				c.card.Position, c.card.Size = UDim2.fromOffset(x * (cw + 10), y * 82), UDim2.fromOffset(cw, 72)
				c.fit(cw < 150)
			end
			Mochi._high(W, grid, math.ceil(#Mochi.Themes / cols) * 82 - 10)
		end)
		function R.Flash()
			local c = cards[Mochi.Theme]
			if c then c.hop() end
		end
		obj = register(id, { Type = "Theme", Title = R.Title, Value = Mochi.Theme, Callback = o.Callback })
		obj.SetValue = method(obj, function(name) Mochi.SetTheme(name) end)
		local function drawCards(name, animate)
			obj.Value = name
			for n, c in pairs(cards) do
				if c.active ~= (n == name) or not animate then
					c.active = n == name
					c.look(animate, animate and c.active)
				end
			end
		end
		themeListeners[#themeListeners + 1] = function(name)
			if W.Destroyed then return end
			local changed = name ~= obj.Value
			drawCards(name, true)
			if changed then fire(obj) end
		end
		drawCards(Mochi.Theme, false)
		return obj
	end)
	return owner
end
local SIDE_W, SIDE_W_MIN = 174, 58
local TOP_H = 56
local WIN_R = 18
local MIN_W, MIN_H = 340, 320
local GRIP_MIN_W, GRIP_MIN_H = 380, 340
Mochi._gripFold = 636
local AUTO_COLLAPSE_W = 560
Mochi._uiScale = { Small = 0.75, Medium = 0.87, Large = 1, Phone = 500 }
Mochi.UISizes = { "Small", "Medium", "Large" }
local function toKeyCode(v, fallback)
	if typeof(v) == "EnumItem" then return v end
	if type(v) == "string" then
		local ok, k = pcall(function() return Enum.KeyCode[v] end)
		if ok and k then return k end
	end
	return fallback
end
local function saveDir(title)
	local dir = tostring(title or "Mochi Hub"):gsub("[^%w_%-]", "")
	if dir == "" then dir = "MochiHub" end
	return dir
end
local function sizeOf(v, dw, dh)
	if typeof(v) == "UDim2" then return v.X.Offset, v.Y.Offset end
	if type(v) == "table" then return tonumber(v[1]) or dw, tonumber(v[2]) or dh end
	return dw, dh
end
function Mochi.CreateWindow(self, o)
	o = args(self, o, Mochi)
	local lp = Players.LocalPlayer
	local user = type(o.User) == "table" and o.User or {}
	local opt = {
		Title = tostring(o.Title or "Mochi Hub"),
		SubTitle = tostring(o.SubTitle or ""),
		MinimizeKey = toKeyCode(o.MinimizeKey, Enum.KeyCode.LeftControl),
		Transparency = o.Transparency == true,
		Background = o.Background or "Plain",
		Intro = o.Intro ~= false,
		UserName = tostring(user.Name or (lp and lp.DisplayName) or "Player"),
		Handle = tostring(user.Handle or (lp and ("@" .. lp.Name)) or "@player"),
		Badge = user.Badge,
		UserId = user.Avatar ~= false and tonumber(user.UserId or (lp and lp.UserId)) or nil,
	}
	opt.Badge = opt.Badge and tostring(opt.Badge) or ""
	local W0, H0 = sizeOf(o.Size, 700, 500)
	local dir = saveDir(opt.Title)
	local savedTheme = trim(fileRead(dir .. "/theme.txt") or "")
	if THEMES[savedTheme] then
		Mochi.SetTheme(savedTheme)
	elseif THEMES[o.Theme] then
		Mochi.SetTheme(o.Theme)
	end
	local savedFont = trim(fileRead(dir .. "/font.txt") or "")
	if FONT_SETS[savedFont] then
		Mochi.SetFont(savedFont)
	elseif FONT_SETS[o.Font] then
		Mochi.SetFont(o.Font)
	end
	local gui = getGui()
	local W = {
		Title = opt.Title,
		Tabs = {},
		Selected = nil,
		Minimized = false,
		Maximized = false,
		Collapsed = false,
		Destroyed = false,
		Transparent = false,
		MinimizeKey = opt.MinimizeKey,
		Options = Mochi.Options,
		_dir = dir,
		_index = {},
		_drawers = {}, _drawerKeys = {},
		_leftOpen = {}, _openEarly = {},
		_searching = false,
		_keybinds = {},
		_rowTexts = {},
		_rows = {}, _widths = {},
		_pageLate = {},
		_listening = nil,
		UISize = "Large",
		_sizePick = nil,
	}
	do
		local saved = trim(fileRead(dir .. "/ui-size.txt") or "")
		if table.find(Mochi.UISizes, saved) then W.UISize, W._sizePick = saved, saved end
	end
	Mochi.Windows[#Mochi.Windows + 1] = W
	Mochi._countFrames()
	themeListeners[#themeListeners + 1] = function(name)
		if not W.Destroyed then fileWrite(dir .. "/theme.txt", name) end
	end
	fontListeners[#fontListeners + 1] = function(name)
		if not W.Destroyed then fileWrite(dir .. "/font.txt", name) end
	end
	local wconns, unloadFns = {}, {}
	local function wtrack(c)
		wconns[#wconns + 1] = c
		return track(c)
	end
	local function arg1(a, b)
		if a == W then return b end
		return a
	end
	function W.ClosePopup() end
	local holder = frame(gui, { Name = "MochiWindow", ZIndex = 10 })
	local winScale = make("UIScale", { Parent = holder })
	local body = frame(holder, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1) })
	local shell = box(body, "bg", { Name = "Shell", Size = UDim2.fromScale(1, 1) })
	corner(shell, WIN_R)
	local shadows = dropShadow(shell, body, WIN_R, 50, 22, 1.2, winScale)
	for _, f in ipairs(shadows) do
		if f:IsA("GuiObject") then f.ZIndex = 0 end
	end
	local shellStroke = stroke(shell, "edge", "edgeA", 1)
	local light = HAS.light(body, WIN_R)
	local glowGroup = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = body })
	corner(glowGroup, WIN_R)
	local bgStyles = {}
	do
	local function strength(T) return T.light and 1.4 or 1 end
	local function layer(name)
		local f = frame(glowGroup, { Name = name, Size = UDim2.fromScale(1, 1), Visible = false })
		bgStyles[name] = f
		return f
	end
	local fadeCache = {}
	local function stackAlphas(n, peakA, T)
		local p = math.min(peakA * strength(T), 0.6)
		local key = n .. "|" .. p
		local a = fadeCache[key]
		if not a then
			a = radialAlphas(n, p)
			fadeCache[key] = a
		end
		return a
	end
	local function kp(t, v) return NumberSequenceKeypoint.new(t, v) end
	local function tint(parent, rot, c1, c2, stops)
		local f = box(parent, WHITE, { Size = UDim2.fromScale(1, 1) })
		local g = make("UIGradient", { Rotation = rot, Parent = f })
		paint(g, "Color", function(T) return ColorSequence.new(T[c1], T[c2 or c1]) end)
		paint(g, "Transparency", function(T)
			local list = {}
			for i, s in ipairs(stops) do list[i] = kp(s[1], 1 - math.min(s[2] * strength(T), 1)) end
			return NumberSequence.new(list)
		end)
		return f
	end
	local rib = layer("Ribbons")
	tint(rib, -45, "glow", nil, { { 0, 0 }, { 0.5, 0 }, { 1, 0.07 } })
	local bands = frame(rib, { AnchorPoint = C, Position = UDim2.fromScale(0.64, 0.42), Size = UDim2.fromOffset(1500, 640), Rotation = -22 })
	local lengthFade = NumberSequence.new({ kp(0, 1), kp(0.32, 0), kp(0.72, 0), kp(1, 1) })
	local function ribbon(y, h, color, peakA)
		local n = 12
		local hold = frame(bands, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0.5, y), Size = UDim2.new(1, 0, 0, h) })
		for j = n, 1, -1 do
			local f = box(hold, color, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, j / n) }, function(T)
				return stackAlphas(n, peakA, T)[j]
			end)
			make("UIGradient", { Transparency = lengthFade, Offset = Vector2.new((j * 5 % n / n - 0.5) * 0.3, 0), Parent = f })
		end
	end
	ribbon(-130, 170, "acc1", 0.17)
	ribbon(0, 100, "acc2", 0.15)
	ribbon(105, 64, "glow", 0.13)
	local spk = layer("Sparkles")
	tint(spk, -45, "glow", nil, { { 0, 0 }, { 0.45, 0 }, { 1, 0.08 } })
	local rng = Random.new(1205)
	for i = 1, 48 do
		local x = 1 - (rng:NextNumber() ^ 1.5) * 0.68
		local y = rng:NextNumber() ^ 1.5
		local s = rng:NextInteger(2, 4)
		local a = 0.1 + rng:NextNumber() * 0.25
		local color = i % 3 == 0 and "acc1" or "text"
		local d = box(spk, color, { AnchorPoint = C, Position = UDim2.fromScale(x, y), Size = UDim2.fromOffset(s, s) }, function(T)
			return a * strength(T)
		end)
		corner(d, FULL)
	end
	local function twinkle(x, y, len, color, a)
		local t = frame(spk, { AnchorPoint = C, Position = UDim2.fromScale(x, y), Size = UDim2.fromOffset(len, len) })
		for _, sz in ipairs({ UDim2.new(1, 0, 0, 2), UDim2.new(0, 2, 1, 0) }) do
			local bar = box(t, color, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = sz }, function(T) return a * strength(T) end)
			corner(bar, FULL)
			make("UIGradient", { Rotation = sz.X.Scale == 1 and 0 or 90, Transparency = NumberSequence.new({ kp(0, 1), kp(0.5, 0), kp(1, 1) }), Parent = bar })
		end
	end
	twinkle(0.86, 0.12, 22, "acc1", 0.8)
	twinkle(0.7, 0.3, 14, "text", 0.55)
	twinkle(0.95, 0.42, 12, "acc2", 0.7)
	twinkle(0.55, 0.08, 10, "text", 0.45)
	twinkle(0.8, 0.7, 16, "acc1", 0.5)
	local grd = layer("Grid")
	tint(grd, -45, "glow", nil, { { 0, 0 }, { 0.4, 0 }, { 1, 0.12 } })
	local lines = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = grd })
	make("UIGradient", { Rotation = -45, Transparency = NumberSequence.new({ kp(0, 1), kp(0.35, 1), kp(1, 0) }), Parent = lines })
	local GRID = 26
	local function lineColor(T) return T.light and T.acc1 or T.text end
	local function lineAlpha(T) return T.light and 0.16 or 0.07 end
	for i = 1, 62 do
		box(lines, lineColor, { Position = UDim2.fromOffset(i * GRID, 0), Size = UDim2.new(0, 1, 1, 0) }, lineAlpha)
	end
	for i = 1, 42 do
		box(lines, lineColor, { Position = UDim2.fromOffset(0, i * GRID), Size = UDim2.new(1, 0, 0, 1) }, lineAlpha)
	end
	tint(layer("Duo"), 45, "acc1", "acc2", { { 0, 0.12 }, { 0.5, 0 }, { 1, 0.12 } })
	tint(layer("Soft"), -45, "glow", nil, { { 0, 0 }, { 0.45, 0 }, { 1, 0.14 } })
	end
	local content = frame(frame(body, { Name = "Room", Size = UDim2.fromScale(1, 1) }), { Name = "Content", Size = UDim2.fromScale(1, 1) })
	local side = frame(content, { Name = "Sidebar", Position = UDim2.fromOffset(1, 1), Size = UDim2.new(0, SIDE_W, 1, -2), ClipsDescendants = true })
	local main = frame(content, { Name = "Main", Position = UDim2.fromOffset(1 + SIDE_W, 1), Size = UDim2.new(1, -(SIDE_W + 2), 1, -2), ClipsDescendants = true })
	local brand = frame(side, { Name = "Brand", Size = UDim2.new(1, 0, 0, 56) })
	local brandM = newMascot(brand, 34, "normal")
	brandM.Root.Position = UDim2.fromOffset(16, 14)
	bob(brandM, 3.4)
	local brandText = frame(brand, { Position = UDim2.fromOffset(59, 0), Size = UDim2.new(0, SIDE_W - 67, 1, 0) })
	do
		local sub = opt.SubTitle ~= ""
		label(brandText, {
			Position = UDim2.fromOffset(0, sub and 14 or 21),
			Size = UDim2.new(1, 0, 0, 17),
			Text = opt.Title,
			FontFace = F_HEAD,
			TextSize = 13,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		label(brandText, {
			Position = UDim2.fromOffset(0, 31),
			Size = UDim2.new(1, 0, 0, 14),
			Text = opt.SubTitle,
			TextSize = 11,
			TextColor3 = "faint",
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Visible = sub,
		})
	end
	local userCard = box(side, "user", { Name = "User", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10), Size = UDim2.new(1, -16, 0, 46), ClipsDescendants = true }, "userA")
	corner(userCard, 12)
	local avatar = box(userCard, "tint", { Name = "Avatar", Position = UDim2.fromOffset(8, 9), Size = UDim2.fromOffset(28, 28) }, "tintA")
	corner(avatar, UDim.new(0.5, 0))
	do
		local face = newMascot(avatar, 20, "happy")
		center(face.Root)
		if opt.UserId then
			local head = make("ImageLabel", {
				Name = "Headshot",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. opt.UserId .. "&w=150&h=150",
				ScaleType = Enum.ScaleType.Crop,
				Parent = avatar,
			})
			corner(head, UDim.new(0.5, 0))
			local function loaded()
				if head.IsLoaded then face.Root.Visible = false end
			end
			head:GetPropertyChangedSignal("IsLoaded"):Connect(loaded)
			loaded()
		end
	end
	local userText = frame(userCard, { Position = UDim2.fromOffset(44, 8), Size = UDim2.new(1, -52, 0, 30) })
	label(userText, {
		Size = UDim2.new(1, 0, 0, 16),
		Text = opt.UserName,
		Role = "x", FontFace = F_BODY_X,
		TextSize = 12,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local userSub = label(userText, {
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 14),
		TextSize = 11,
		TextColor3 = "faint",
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		RichText = true,
	})
	local function paintUserSub()
		if not isAlive(userSub) then return end
		local t = esc(opt.Handle)
		if opt.Badge ~= "" then
			t = '<font color="#' .. CUR.accText:ToHex() .. '"><b>' .. esc(opt.Badge) .. "</b></font> · " .. t
		end
		userSub.Text = t
	end
	paintUserSub()
	themeListeners[#themeListeners + 1] = paintUserSub
	local folds = {}
	function W._fold(o, away)
		away = away and true or false
		local e = folds[o]
		if not e then
			e = { away = not o.Visible }
			folds[o] = e
		end
		if e.away == away then return end
		e.away = away
		if not e.list or away and not e.busy then e.list = capture(o) end
		e.busy = true
		e.n = (e.n or 0) + 1
		local my = e.n
		if not away and not o.Visible then
			applyAlpha(e.list, 0)
			o.Visible = true
		end
		fadeTo(e.list, away and 0 or 1, away and 0.12 or 0.25)
		task.delay(0.26, function()
			if e.n ~= my then return end
			e.busy = false
			if away then o.Visible = false end
		end)
	end
	function W._drawCard(t)
		local v = W.Collapsed
		local gear = W._gear
		t = t or 0
		tw(userCard, t, { Size = v and UDim2.new(1, -16, 0, 42) or UDim2.new(1, -16, 0, 46) })
		userText.Size = UDim2.fromOffset(SIDE_W - 16 - (gear and 78 or 52), 30)
		W._fold(userText, v)
		W._fold(avatar, v and gear)
		tw(avatar, t, { Position = v and UDim2.fromOffset(7, 7) or UDim2.fromOffset(8, 9) })
		if gear then tw(gear, t, { Position = v and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(1, -17, 0.5, 0) }) end
	end
	local top = frame(main, { Name = "TopBar", Size = UDim2.new(1, 0, 0, TOP_H) })
	local sideBtn = iconButton(top, "panel-left", 30, 18, 9)
	sideBtn.Position = UDim2.fromOffset(0, 13)
	local ctrls = frame(top, { Name = "Controls", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 14), Size = UDim2.fromOffset(84, 28) })
	local minBtn = iconButton(ctrls, "minus", 28, 16, 8)
	local maxBtn = iconButton(ctrls, "square", 28, 16, 8)
	maxBtn.Position = UDim2.fromOffset(28, 0)
	local closeBtn = iconButton(ctrls, "x", 28, 16, 8, { bg = "bad", a = 0.2, fg = "badText" })
	closeBtn.Position = UDim2.fromOffset(56, 0)
	local search = box(top, "card", { Name = "Search", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -96, 0, 13), Size = UDim2.fromOffset(128, 30) }, "cardA")
	corner(search, 10)
	local searchStroke = stroke(search, "acc1", 0, 1.5)
	local searchX = button(search, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(20, 20), Visible = false })
	center(Icon(searchX, "x", 11, "sub").Frame)
	local searchIcon = Icon(search, "search", 14, "faint")
	searchIcon.Frame.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Frame.Position = UDim2.new(0, 10, 0.5, 0)
	local searchBox = make("TextBox", {
		Position = UDim2.fromOffset(31, 0),
		Size = UDim2.new(1, -39, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Search",
		FontFace = F_BODY,
		TextSize = textSize(F_BODY, 12),
		TextXAlignment = LEFT,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		Parent = search,
	})
	paint(searchBox, "TextColor3", "text")
	paint(searchBox, "PlaceholderColor3", "faint")
	local head = frame(top, { Name = "Heading", Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -(36 + 10 + 128 + 96), 1, 0) })
	local tTitle = label(head, { Size = UDim2.new(1, 0, 0, 21), FontFace = F_HEAD, TextSize = 17, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
	local tDesc = label(head, { Size = UDim2.new(1, 0, 0, 15), FontFace = F_BODY_S, TextSize = 11.5, TextColor3 = "faint", TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
	function W._setHeader(title, desc)
		desc = desc or ""
		tTitle.Text = title or ""
		tDesc.Text = desc
		tDesc.Visible = desc ~= ""
		local y0 = desc ~= "" and 10 or 17
		tTitle.Position = UDim2.fromOffset(0, y0 + 5)
		tDesc.Position = UDim2.fromOffset(0, 37)
		tTitle.TextTransparency = 1
		tDesc.TextTransparency = 1
		tw(tTitle, 0.3, { Position = UDim2.fromOffset(0, y0), TextTransparency = 0 })
		tw(tDesc, 0.3, { Position = UDim2.fromOffset(0, 32), TextTransparency = 0 })
	end
	local pages = frame(main, { Name = "Pages", Position = UDim2.fromOffset(0, TOP_H), Size = UDim2.new(1, 0, 1, -TOP_H) })
	function W._pageSize()
		local k = top.AbsoluteSize.Y / TOP_H
		if k <= 0 then return UDim2.fromScale(1, 1) end
		return UDim2.fromOffset(math.floor(pages.AbsoluteSize.X / k + 0.5), math.floor(pages.AbsoluteSize.Y / k + 0.5))
	end
	pages:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		local my = {}
		W._catchUp = my
		task.delay(0.3, function()
			while W._gripTo and W._catchUp == my and not W.Destroyed do task.wait(0.1) end
			for _, t in ipairs(W.Tabs) do
				if W._catchUp ~= my or W.Destroyed then return end
				local now = W._pageRoom(t)
				if t ~= W.Selected and t._page.Size ~= now then
					t._page.Size = now
					for _ = 1, 3 do RunService.Heartbeat:Wait() end
				end
			end
			if W._catchUp == my and not W.Destroyed then Mochi._fitAhead(W) end
		end)
	end)
	do
		local shelf = frame(gui, { Name = "ClosedTabs", Size = UDim2.fromScale(1, 1), Visible = false })
		local scale = make("UIScale", { Scale = winScale.Scale, Parent = shelf })
		winScale:GetPropertyChangedSignal("Scale"):Connect(function() scale.Scale = winScale.Scale end)
		W._shelf = shelf
		W._shelfRuler = frame(shelf, { Name = "Ruler", Size = UDim2.new(1, 0, 0, TOP_H) })
		holder.Destroying:Connect(function() shelf:Destroy() end)
	end
	local grip = button(body, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(18, 18) })
	local g1 = box(grip, "faint", { Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(2, 6) }, 0.5)
	corner(g1, 1)
	local g2 = box(grip, "faint", { Position = UDim2.fromOffset(6, 10), Size = UDim2.fromOffset(4, 2) }, 0.5)
	corner(g2, 1)
	local overlay = button(body, { Name = "Overlay", Size = UDim2.fromScale(1, 1), Visible = false })
	paint(overlay, "BackgroundColor3", "overlay")
	corner(overlay, WIN_R)
	W._body, W._content, W._side, W._main, W._pages, W._top = body, content, side, main, pages, top
	function W._layers()
		local l = { overlay }
		for _, f in pairs(bgStyles) do l[#l + 1] = f end
		return l
	end
	W._searchBox, W._search, W._head = searchBox, search, head
	local size = Vector2.new(W0, H0)
	local moved, sized = false, nil
	local function viewSize()
		return gui.AbsoluteSize
	end
	local function baseScale()
		return math.max(1, viewSize().Y / 1080)
	end
	local function applySize(w, h)
		size = Vector2.new(w, h)
		holder.Size = UDim2.fromOffset(w, h)
		if W._homeNow then W._homeNow() end
		if W._barNow and not W._inGrip then
			if W._live then Mochi._follow(W) end
			W._barNow()
		end
	end
	local function autoCollapse()
		if size.X < AUTO_COLLAPSE_W and not W.Collapsed and W.SetCollapsed then
			W.SetCollapsed(true)
			W._selfFold = true
		end
	end
	W._autoFold = autoCollapse
	local function fitSize()
		local vs = viewSize()
		local s0 = baseScale()
		if not W._sizePick then
			local phone = UserInputService.TouchEnabled and math.min(vs.X, vs.Y) < Mochi._uiScale.Phone
			W.UISize = phone and "Small" or "Large"
		end
		local ui = Mochi._uiScale[W.UISize]
		if sized then
			local lw, lh = math.min(MIN_W, sized.X), math.min(MIN_H, sized.Y)
			local s = math.max(0.3, math.clamp(math.min(s0, (vs.X - 32) / lw, (vs.Y - 32) / lh), 0.3, 3) * ui)
			return math.min(sized.X, math.max(lw, math.floor((vs.X - 32) / s))), math.min(sized.Y, math.max(lh, math.floor((vs.Y - 32) / s))), s
		end
		local fw = math.floor(math.max(MIN_W, math.min(W0, (vs.X - 32) / s0)))
		local fh = math.floor(math.max(MIN_H, math.min(H0, (vs.Y - 32) / s0)))
		local s = math.clamp(math.min(s0, (vs.X - 32) / fw, (vs.Y - 32) / fh), 0.3, 3)
		return fw, fh, math.max(0.3, s * ui)
	end
	local function inView(x, y, w, h, s)
		local vs = viewSize()
		return UDim2.fromOffset(
			math.floor(math.clamp(x, 0, math.max(0, vs.X - w * s))),
			math.floor(math.clamp(y, 0, math.max(0, vs.Y - h * s))))
	end
	local function place()
		local vs = viewSize()
		if vs.X < 2 or vs.Y < 2 then return end
		local fw, fh, s = fitSize()
		winScale.Scale = s
		applySize(fw, fh)
		if moved then
			holder.Position = inView(holder.Position.X.Offset, holder.Position.Y.Offset, fw, fh, s)
		else
			holder.Position = UDim2.fromOffset(math.floor((vs.X - fw * s) / 2), math.floor((vs.Y - fh * s) / 2))
		end
		autoCollapse()
		if W._sizeSync then W._sizeSync() end
	end
	local function clampPos(x, y)
		local vs = viewSize()
		local s = winScale.Scale
		return math.clamp(x, 80 - size.X * s, math.max(80 - size.X * s, vs.X - 80)), math.clamp(y, 0, math.max(0, vs.Y - 60))
	end
	local dragFrom = nil
	local function onControl(input)
		local p = pointerPos(input)
		return isOver(sideBtn, p) or isOver(ctrls, p) or isOver(search, p)
	end
	local function startDrag(input)
		if W.Maximized or onControl(input) then return false end
		dragFrom, W._dragBy = holder.Position, input
	end
	local function moveDrag(d, input)
		if W.Maximized or W.Destroyed or input ~= W._dragBy or not moved and d.Magnitude < 3 then return end
		moved = true
		local x, y = clampPos(dragFrom.X.Offset + d.X, dragFrom.Y.Offset + d.Y)
		holder.Position = UDim2.fromOffset(x, y)
		W.ClosePopup()
	end
	brand.Active, top.Active = true, true
	dragger(brand, startDrag, moveDrag)
	dragger(top, startDrag, moveDrag)
	local restore = nil
	local function maximizeFill()
		local vs = viewSize()
		local s = winScale.Scale
		applySize(math.floor((vs.X - 32) / s), math.floor((vs.Y - 32) / s))
		holder.Position = UDim2.fromOffset(16, 16)
	end
	function W.Maximize()
		if W.Destroyed then return end
		if W.Maximized then
			holder.Position = restore.pos
			if restore.vs ~= viewSize() then
				place()
			else
				applySize(restore.w, restore.h)
			end
		else
			restore = { pos = holder.Position, w = size.X, h = size.Y, vs = viewSize() }
			maximizeFill()
		end
		W.Maximized = not W.Maximized
		W.ClosePopup()
	end
	local lastClick = 0
	top.InputBegan:Connect(function(input)
		if input.UserInputType ~= MB1 or onControl(input) then return end
		local now = os.clock()
		if now - lastClick < 0.35 then
			lastClick = 0
			W.Maximize()
		else
			lastClick = now
		end
	end)
	local gripFrom, gripAt = nil, nil
	local function gripStep()
		local to = W._gripTo
		if not to or W.Maximized or W.Destroyed or to == gripAt then return end
		local was = gripAt.X
		gripAt, moved = to, true
		local v = nil
		if not W.Collapsed and (to.X < AUTO_COLLAPSE_W or was >= Mochi._gripFold and to.X < Mochi._gripFold) then
			v = true
		elseif W._foldedBySize and W.Collapsed and to.X >= Mochi._gripFold + 24 then
			v = false
		end
		if not W._live then Mochi._follow(W) end
		W._gripFolds = v ~= nil or nil
		W._inGrip = true
		applySize(to.X, to.Y)
		W._gripFolds, W._inGrip = nil, nil
		if v ~= nil then
			W.SetCollapsed(v)
			W._foldedBySize, W._selfFold = v, v
		end
		sized = size
		Mochi._follow(W)
	end
	local function gripEnd()
		gripStep()
		W._gripTo = nil
		if W._gripLoop then
			W._gripLoop:Disconnect()
			W._gripLoop = nil
			if not W._foldRun then W._navSettle() end
		end
	end
	function W._letGo()
		W._gripBy = nil
		gripEnd()
		Mochi._unfollow(W)
	end
	wtrack(UserInputService.InputBegan:Connect(function(input)
		if W._gripTo and input.UserInputType == TOUCH and input ~= W._gripBy and os.clock() - (W._gripMoved or 0) > 1 then W._letGo() end
	end))
	wtrack(UserInputService.WindowFocusReleased:Connect(function()
		if W._gripTo then W._letGo() end
	end))
	dragger(grip, function(input)
		if W.Maximized then return false end
		gripEnd()
		gripFrom, gripAt, W._gripBy = size, size, input
		W._gripMoved = os.clock()
		W._gripTo = size
		W._gripLoop = wtrack(RunService.RenderStepped:Connect(function()
			local by = W._gripBy
			local over = by and by.UserInputState
			if over == Enum.UserInputState.End or over == Enum.UserInputState.Cancel then return W._letGo() end
			gripStep()
		end))
	end, function(d, by)
		if by ~= W._gripBy or not W._gripTo then return end
		W._gripMoved = os.clock()
		local s = winScale.Scale
		W._gripTo = Vector2.new(math.max(GRIP_MIN_W, math.floor(gripFrom.X + d.X / s)), math.max(GRIP_MIN_H, math.floor(gripFrom.Y + d.Y / s)))
	end, gripEnd)
	function W.SetUISize(a, b)
		local name = arg1(a, b)
		if W.Destroyed or not table.find(Mochi.UISizes, name) then return end
		if W._sizePick ~= name then
			W._sizePick = name
			fileWrite(dir .. "/ui-size.txt", name)
		end
		if name == W.UISize then return end
		local k = Mochi._uiScale[name] / Mochi._uiScale[W.UISize]
		W.UISize = name
		W.ClosePopup()
		W._stripHalt()
		local scrolled, before = {}, W._scrolled or {}
		for _, t in ipairs(W.Tabs) do scrolled[t._page] = (before[t._page] or t._page.CanvasPosition.Y) * k end
		if W._nav then scrolled[W._nav] = (before[W._nav] or W._nav.CanvasPosition.Y) * k end
		W._scrolled = scrolled
		if moved or W.Maximized then
			local was = winScale.Scale
			local w, h, s = fitSize()
			local r = W.Maximized and restore or { pos = holder.Position, w = size.X, h = size.Y }
			local pos = inView(r.pos.X.Offset + (r.w * was - w * s) / 2, r.pos.Y.Offset + (r.h * was - h * s) / 2, w, h, s)
			winScale.Scale = s
			if W.Maximized then
				restore = { pos = pos, w = w, h = h, vs = restore.vs == viewSize() and restore.vs or nil }
				maximizeFill()
			else
				applySize(w, h)
				holder.Position = pos
			end
			autoCollapse()
			if W._sizeSync then W._sizeSync() end
		else
			place()
		end
		W._reseat()
		task.spawn(function()
			RunService.Heartbeat:Wait()
			if W.Destroyed or W._scrolled ~= scrolled then return end
			W._stripAgain(W.Selected)
			W._scrolled = nil
			for o, y in pairs(scrolled) do
				if y > 0 then o.CanvasPosition = Vector2.new(0, y) end
			end
			task.wait(0.1)
			if not W.Destroyed and W._movePill then W._movePill(false) end
		end)
	end
	local collapseHooks = {}
	W._collapseHooks = collapseHooks
	function W.SetCollapsed(a, b)
		local v = arg1(a, b) == true
		W.Collapsed, W._foldedBySize, W._selfFold = v, false, false
		local sw = v and SIDE_W_MIN or SIDE_W
		local along = W._gripTo ~= nil
		local function room(w)
			main.Position, main.Size = UDim2.fromOffset(1 + w, 1), UDim2.new(1, -(w + 2), 1, -2)
			if along then Mochi._follow(W) elseif W._homeNow then W._homeNow() end
		end
		local dx = main.Position.X.Offset - (1 + sw)
		W._folding, W._foldRun = along and v or nil, along or nil
		if along then dx = 0 else room(sw) end
		main.ClipsDescendants = v or along
		local slides = { { pages, 0, TOP_H }, { head, 36, 0 }, { sideBtn, 0, 13 } }
		for _, e in ipairs(slides) do
			tw(e[1], 0, { Position = UDim2.fromOffset(e[1].Position.X.Offset + dx, e[3]) })
		end
		W._navTok = (W._navTok or 0) + 1
		local my = W._navTok
		Mochi._nextFrame(function()
			if W._navTok ~= my then return end
			W._fold(brandText, v)
			W._drawCard(0.3)
			for _, f in ipairs(collapseHooks) do f(v) end
			W._navT = 0.3
			W._fitTabs(true)
			if W._pillAlong then W._pillAlong() end
			W._navT = nil
			tw(side, 0.3, { Size = UDim2.new(0, sw, 1, -2) })
			if along then
				local c
				c = wtrack(RunService.RenderStepped:Connect(function()
					if W._navTok ~= my or W.Destroyed then return c:Disconnect() end
					local w = side.Size.X.Offset
					if w == sw then
						c:Disconnect()
						W._folding = nil
					end
					room(w)
					if w == sw then
						W._foldRun = nil
						if not W._gripTo then W._navSettle() end
					end
				end))
			end
			tw(brandM.Root, 0.3, { Position = UDim2.fromOffset(v and 14 or 16, 14) })
			for _, e in ipairs(slides) do tw(e[1], 0.3, { Position = UDim2.fromOffset(e[2], e[3]) }) end
			task.delay(0.31, function()
				if W._navTok == my then main.ClipsDescendants = true end
			end)
			Mochi._fitAhead(W)
		end, true)
		local opt2 = Mochi.Options.CompactSidebar
		if opt2 and opt2.Value ~= v and opt2.SetValue then opt2:SetValue(v, true) end
		W.ClosePopup()
	end
	sideBtn.Activated:Connect(function() W.SetCollapsed(not W.Collapsed) end)
	function W._seeThrough() return not W.Transparent and 0 or CUR.light and 0.1 or 0.2 end
	themeListeners[#themeListeners + 1] = function()
		if not W.Destroyed and W.Transparent then tw(shell, 0.35, { BackgroundTransparency = W._seeThrough() }) end
	end
	function W.SetTransparency(a, b)
		local on = arg1(a, b) == true
		W.Transparent = on
		tw(shell, 0.25, { BackgroundTransparency = W._seeThrough() })
		if W._tabFades then W._tabFades() end
	end
	W.Backgrounds = { "Plain", "Grid", "Ribbons", "Sparkles", "Duo", "Soft" }
	function W.SetBackground(a, b)
		local name = tostring(arg1(a, b) or "Plain")
		if not bgStyles[name] then name = "Plain" end
		if name == W.Background then return end
		W.Background = name
		light.Visible = name == "Plain"
		glowGroup.Visible = name ~= "Plain"
		for k, f in pairs(bgStyles) do f.Visible = k == name end
		if W._tabFades then W._tabFades() end
	end
	W.SetBackground(opt.Background)
	local cover
	local minTok, fullyShown = 0, false
	local ghost = frame(holder, { Name = "Ghost", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1), Visible = false })
	local ghostScale = make("UIScale", { Parent = ghost })
	local ghostParts = {}
	do
		local ghostShell = box(ghost, "bg", { Size = UDim2.fromScale(1, 1) })
		corner(ghostShell, WIN_R)
		for _, f in ipairs(dropShadow(ghostShell, ghost, WIN_R, 50, 22, 1.2, winScale)) do
			local solid = f:IsA("GuiObject")
			if solid then f.ZIndex = 0 end
			ghostParts[#ghostParts + 1] = { f, solid and "BackgroundTransparency" or "Transparency" }
		end
		ghostParts[#ghostParts + 1] = { ghostShell, "BackgroundTransparency" }
		ghostParts[#ghostParts + 1] = { stroke(ghostShell, "edge", "edgeA", 1), "Transparency" }
	end
	local function ghostFade(a, t, delay)
		for _, e in ipairs(ghostParts) do
			local entry = painted[e[1]]
			local token = entry and entry[e[2]]
			local full = token ~= nil and resolve(token) or 0
			Mochi._faded[e[1]] = a <= 0 or nil
			tw(e[1], t, { [e[2]] = 1 - (1 - full) * a }, QUART, OUT, delay)
		end
	end
	local gliding = false
	local function settle()
		gliding = false
		if not content.Parent then return end
		tw(body, 0, { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1) })
		content.Size = UDim2.fromScale(1, 1)
		content.Parent.ClipsDescendants = false
		if W._movePill then W._movePill(false) end
	end
	local function hideWindow(after)
		minTok = minTok + 1
		local my = minTok
		fullyShown, gliding = false, false
		local function shrink()
			if my ~= minTok then return end
			if W._introHome then W._introHome() end
			seq(ghostScale, {}, "plop")
			seq(ghost, {}, "plop")
			if not ghost.Visible then
				ghost.Visible = true
				ghostScale.Scale = 1
				ghost.Position = UDim2.fromScale(0.5, 0)
				ghostFade(1, 0)
			end
			body.Visible = false
			tw(ghostScale, 0.3, { Scale = 0.5 })
			tw(ghost, 0.3, { Position = UDim2.new(0.5, 0, 0, -30) })
			ghostFade(0, 0.15, 0.05)
			task.delay(0.2, function()
				if my ~= minTok then return end
				holder.Visible = false
				ghost.Visible = false
				if after then after() end
			end)
		end
		if ghost.Visible or not body.Visible then
			shrink()
		else
			cover.Visible = true
			tw(cover, 0.07, { BackgroundTransparency = 0 })
			task.delay(0.07, shrink)
		end
	end
	local function land(my)
		body.Visible = true
		content.Visible = true
		cover.Visible = true
		cover.BackgroundTransparency = 0
		Mochi._nextFrame(function()
			if my ~= minTok then return end
			if W._introHome then W._introHome() end
			ghost.Visible = false
			if W._intro then W._intro() end
			tw(cover, 0.2, { BackgroundTransparency = 1 })
			task.delay(0.2, function()
				if my ~= minTok then return end
				cover.Visible = false
				fullyShown = true
				Mochi._fitAhead(W)
			end)
		end)
	end
	local function restoreWindow(fromScale, fromY)
		minTok = minTok + 1
		local my = minTok
		settle()
		if holder.Visible and body.Visible and not ghost.Visible then
			content.Visible = true
			tw(cover, 0.15, { BackgroundTransparency = 1 })
			task.delay(0.15, function()
				if my ~= minTok then return end
				cover.Visible = false
				fullyShown = true
			end)
			return
		end
		holder.Visible = true
		body.Visible = false
		content.Visible = true
		cover.Visible = true
		cover.BackgroundTransparency = 0
		if not ghost.Visible then
			ghost.Visible = true
			ghostScale.Scale = fromScale
			ghost.Position = UDim2.new(0.5, 0, 0, fromY)
			ghostFade(0, 0)
		end
		ghostFade(1, 0.12)
		tw(ghostScale, 0.3, { Scale = 1 }, BACK)
		tw(ghost, 0.3, { Position = UDim2.fromScale(0.5, 0) }, BACK)
		task.delay(0.3, function()
			if my == minTok then land(my) end
		end)
	end
	local function glide(change)
		local shows = not W.Destroyed and (fullyShown or gliding) and holder.Visible and body.Visible and not ghost.Visible
		local p, was = body.AbsolutePosition, body.AbsoluteSize
		local size0, k0, pos0 = size, winScale.Scale, holder.Position
		change()
		if not shows or size == size0 and winScale.Scale == k0 and holder.Position == pos0 then return end
		minTok = minTok + 1
		local my = minTok
		fullyShown, gliding = false, true
		local k, q = winScale.Scale, holder.AbsolutePosition
		local w = was.X / k
		content.Size = UDim2.fromOffset(size.X, size.Y)
		content.Parent.ClipsDescendants = true
		if W._barNow then W._barNow() end
		tw(body, 0, { Size = UDim2.fromOffset(w, was.Y / k), Position = UDim2.fromOffset((p.X - q.X) / k + w / 2, (p.Y - q.Y) / k) })
		cover.Visible = true
		tw(cover, 0, { BackgroundTransparency = 0.1 })
		Mochi._nextFrame(function()
			if my ~= minTok then return end
			tw(body, 0.28, { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1) })
			tw(cover, 0.28, { BackgroundTransparency = 1 }, SINE)
			task.delay(0.29, function()
				if my ~= minTok then return end
				settle()
				cover.Visible = false
				fullyShown = true
				Mochi._fitAhead(W)
			end)
		end)
	end
	do
		local maximize, setSize = W.Maximize, W.SetUISize
		function W.Maximize()
			if W._gripTo then W._letGo() end
			glide(maximize)
		end
		function W.SetUISize(a, b)
			if W._gripTo then W._letGo() end
			glide(function() setSize(a, b) end)
		end
	end
	local function showWindow(fromScale, fromY)
		minTok = minTok + 1
		local my = minTok
		holder.Visible = true
		body.Visible = false
		ghost.Visible = true
		ghostScale.Scale = fromScale
		ghost.Position = UDim2.new(0.5, 0, 0, fromY)
		ghostFade(0, 0)
		task.spawn(function()
			local calm, frames, till = 0, 0, os.clock() + 6
			while calm < 2 and frames < 14 and os.clock() < till do
				local dt = RunService.Heartbeat:Wait()
				frames = frames + 1
				calm = dt < 0.06 and calm + 1 or 0
			end
			if my ~= minTok or W.Destroyed then return end
			ghostFade(1, 0.12)
			seq(ghostScale, {
				{ 0.28, { Scale = 1.04 }, QUART, OUT },
				{ 0.12, { Scale = 0.99 }, SINE, INOUT },
				{ 0.12, { Scale = 1 }, SINE, INOUT },
			}, "plop")
			seq(ghost, {
				{ 0.28, { Position = UDim2.new(0.5, 0, 0, -4) }, QUART, OUT },
				{ 0.24, { Position = UDim2.fromScale(0.5, 0) }, SINE, INOUT },
			}, "plop")
			task.wait(0.1)
			if my ~= minTok or W.Destroyed then return end
			if W._intro then W._intro(true) end
			task.wait(0.44)
			if my == minTok then land(my) end
		end)
	end
	local floatHolder = frame(gui, { Name = "MochiFloat", Size = UDim2.fromOffset(58, 58), Visible = false, ZIndex = 40 })
	local floatScale = make("UIScale", { Parent = floatHolder })
	local floatInner = frame(floatHolder, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
	local floatPop = make("UIScale", { Scale = 0.4, Parent = floatInner })
	local floatBtn = button(floatInner, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
	paint(floatBtn, "BackgroundColor3", "bg")
	corner(floatBtn, UDim.new(0.5, 0))
	for _, f in ipairs(dropShadow(floatBtn, floatInner, 29, 28, 12, 1, floatScale)) do
		if f:IsA("GuiObject") then f.ZIndex = 0 end
	end
	stroke(floatBtn, "edgeHi", "edgeHiA", 1)
	local floatM = newMascot(floatBtn, 36, "happy")
	center(floatM.Root)
	floatM.Root.Position = UDim2.new(0.5, 0, 0.5, -1)
	local floatList = capture(floatInner)
	local function floatFull()
		for _, e in ipairs(floatList) do
			local token = painted[e[1]] and painted[e[1]][e[2]]
			if token ~= nil then e[3] = resolve(token) end
		end
	end
	local floatBob = nil
	onHover(floatBtn, function()
		if floatBob then floatBob:Cancel() end
		floatBob = bob(floatM, 0.7)
	end, function()
		if floatBob then floatBob:Cancel() end
		floatBob = nil
		tw(floatM.Body, 0.2, { Rotation = 0 })
	end)
	local floatTok, floatPlaced = 0, false
	function W._floatIn()
		local vs = viewSize()
		if vs.X < 2 or vs.Y < 2 then return end
		local k = baseScale()
		floatScale.Scale = k
		local p = floatPlaced and floatHolder.Position or UDim2.fromOffset(math.floor(vs.X / 2 - 29 * k), 16)
		floatHolder.Position = UDim2.fromOffset(
			math.clamp(p.X.Offset, 4, math.max(4, vs.X - 62 * k)),
			math.clamp(p.Y.Offset, 4, math.max(4, vs.Y - 62 * k)))
	end
	local function showFloat()
		floatTok = floatTok + 1
		W._floatIn()
		floatHolder.Visible = true
		floatPop.Scale = 0.4
		tw(floatPop, 0.5, { Scale = 1 }, BACK)
		floatFull()
		applyAlpha(floatList, 0)
		fadeTo(floatList, 1, 0.2)
	end
	local function hideFloat()
		floatTok = floatTok + 1
		local my = floatTok
		if not floatHolder.Visible then return end
		tw(floatPop, 0.2, { Scale = 0.4 })
		fadeTo(floatList, 0, 0.2)
		task.delay(0.2, function()
			if my == floatTok then floatHolder.Visible = false end
		end)
	end
	local fFrom, fMoved = nil, false
	dragger(floatBtn, function()
		fFrom = floatHolder.Position
		fMoved = false
	end, function(d)
		if not fMoved and math.abs(d.X) + math.abs(d.Y) > 5 then fMoved = true end
		if fMoved then
			floatPlaced = true
			local vs = viewSize()
			local edgeMax = 62 * floatScale.Scale
			floatHolder.Position = UDim2.fromOffset(
				math.clamp(fFrom.X.Offset + d.X, 4, math.max(4, vs.X - edgeMax)),
				math.clamp(fFrom.Y.Offset + d.Y, 4, math.max(4, vs.Y - edgeMax)))
		end
	end, function()
		if not fMoved then W.Minimize(false) end
	end)
	function W.Minimize(a, b)
		local state = arg1(a, b)
		if state == nil then state = not W.Minimized end
		state = state == true
		if W.Destroyed or state == W.Minimized then return end
		W.Minimized = state
		if state then
			W.ClosePopup()
			W._stopWaiting()
			local typing = UserInputService:GetFocusedTextBox()
			if typing and typing:IsDescendantOf(holder) then typing:ReleaseFocus() end
			hideWindow()
			showFloat()
		else
			hideFloat()
			restoreWindow(0.5, -30)
		end
	end
	minBtn.Activated:Connect(function() W.Minimize(true) end)
	maxBtn.Activated:Connect(function() W.Maximize() end)
	local KEYBOARD = Enum.UserInputType.Keyboard
	wtrack(UserInputService.InputBegan:Connect(function(input)
		if W.Destroyed or input.UserInputType ~= KEYBOARD then return end
		if input.KeyCode == Enum.KeyCode.Unknown then return end
		if W._listening and UserInputService:GetFocusedTextBox() then return W._stopWaiting() end
		if W._listening then
			local fn = W._listening
			W._listening = nil
			fn(input.KeyCode ~= Enum.KeyCode.Escape and input.KeyCode.Name or nil)
			return
		end
		if UserInputService:GetFocusedTextBox() then return end
		if input.KeyCode == toKeyCode(W.MinimizeKey, nil) then W.Minimize() end
		local name = input.KeyCode.Name
		for _, kb in ipairs(W._keybinds) do kb._down(name) end
	end))
	wtrack(UserInputService.InputEnded:Connect(function(input)
		if W.Destroyed or input.UserInputType ~= KEYBOARD then return end
		local name = input.KeyCode.Name
		for _, kb in ipairs(W._keybinds) do kb._up(name) end
	end))
	do
		local press, scrolledAt = nil, 0
		local function moved()
			return press and (press.rolling or math.abs(press.page.CanvasPosition.Y - press.y) > 6)
		end
		wtrack(UserInputService.InputBegan:Connect(function(input)
			local t = input.UserInputType
			if t ~= MB1 and t ~= TOUCH or not W.Selected then return end
			local page = W.Selected._page
			local old = press and press.input
			if old and old ~= input and old.UserInputType == TOUCH and old.UserInputState ~= Enum.UserInputState.End
				and old.UserInputState ~= Enum.UserInputState.Cancel and (t == MB1 or os.clock() - press.at < 5) then return end
			press = { at = os.clock(), input = input, page = page, y = page.CanvasPosition.Y, rolling = t == TOUCH and os.clock() - (W._movedAt or 0) < 0.05 }
		end))
		wtrack(UserInputService.InputEnded:Connect(function(input)
			if not press or input.UserInputType ~= press.input.UserInputType then return end
			if input.UserInputType == TOUCH and input ~= press.input then return end
			if moved() then scrolledAt = os.clock() end
			if input == W._shutBy then W._shutAt = os.clock() end
			press = nil
		end))
		function W._press(b, fn, always)
			b.Activated:Connect(function()
				local now = os.clock()
				if not always and (press and press.input == W._shutBy or now - (W._shutAt or 0) < 0.1) then return end
				if not moved() and now - scrolledAt > 0.1 and now - (W._pickedAt or 0) > 0.3 then fn() end
			end)
		end
	end
	local pop, popAnchor, popOnClose = nil, nil, nil
	overlay.ZIndex = 3
	function W._popupAnchor() return popAnchor end
	function W._stopWaiting()
		if W._listenStop then W._listenStop() end
	end
	function W._size() return size end
	function W.ClosePopup()
		if not pop then return end
		local p, f = pop, popOnClose
		pop, popAnchor, popOnClose = nil, nil, nil
		if W._popP then W._popP.closed = true end
		p.Name = "Closing"
		local list, top, bottom = {}, p.AbsolutePosition.Y, p.AbsolutePosition.Y + p.AbsoluteSize.Y
		local function add(o)
			if o:IsA("GuiObject") then
				local y, tall = o.AbsolutePosition.Y, o.AbsoluteSize.Y
				if not o.Visible or tall > 0 and (y > bottom or y + tall < top) then return end
				if o:IsA("GuiButton") or o:IsA("TextBox") then pcall(function() o.Interactable = false end) end
			end
			capture(o, true, list)
			for _, c in ipairs(o:GetChildren()) do add(c) end
		end
		add(p)
		fadeTo(list, 0, 0.12)
		task.spawn(function()
			task.wait(0.13)
			p.Visible = false
			local l = p:FindFirstChild("List", true)
			for i, c in ipairs(l and l:GetChildren() or {}) do
				c:Destroy()
				if i % 20 == 0 then RunService.Heartbeat:Wait() end
			end
			p:Destroy()
		end)
		if f then f() end
	end
	function W._openPopup(anchor, build, width, onClose, around)
		local same = popAnchor == anchor
		W.ClosePopup()
		W._stopWaiting()
		if same then return end
		local k = body.AbsoluteSize.X / size.X
		if k <= 0 then k = 1 end
		local ax = (anchor.AbsolutePosition.X - body.AbsolutePosition.X) / k
		local ay = (anchor.AbsolutePosition.Y - body.AbsolutePosition.Y) / k
		local aw, ah = anchor.AbsoluteSize.X / k, anchor.AbsoluteSize.Y / k
		local pw = math.min(math.max(width or 200, aw), size.X - 16)
		local left = math.clamp(ax + aw - pw, 8, size.X - pw - 8)
		local h = frame(body, { Name = "Popup", ZIndex = 2, Size = UDim2.fromOffset(pw, 40) })
		pop, popAnchor, popOnClose = h, anchor, onClose
		W._popAround = around or anchor
		local card = button(h, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
		paint(card, "BackgroundColor3", "pop")
		corner(card, 12)
		for _, f in ipairs(dropShadow(card, h, 12, 28, 12, 1, winScale)) do
			if f:IsA("GuiObject") then f.ZIndex = 0 end
		end
		stroke(card, "edgeHi", "edgeHiA", 1)
		local inner = frame(card, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12) })
		local up = false
		local P = {}
		W._popP = P
		function P.Resize(ch)
			local ph = ch + 12
			local at = up and UDim2.fromOffset(left + pw, math.max(ay - 6, ph + 8)) or UDim2.fromOffset(left + pw, math.min(ay + ah + 6, size.Y - ph - 8))
			h.AnchorPoint = Vector2.new(1, up and 1 or 0)
			tw(h, P.live and 0.14 or 0, { Size = UDim2.fromOffset(pw, ph), Position = at })
		end
		local ch = build(inner, P) or 0
		local below = ay + ah + 6
		up = below + ch + 12 > size.Y - 8 and ay > ch + 12 + 8
		P.Resize(ch)
		local list = capture(h)
		applyAlpha(list, 0)
		local base = h.Position
		h.Position = base + UDim2.fromOffset(0, up and 6 or -6)
		Mochi._nextFrame(function()
			if pop ~= h then return end
			P.live = true
			tw(h, 0.2, { Position = base })
			fadeTo(list, 1, 0.16)
		end)
		return h
	end
	wtrack(UserInputService.InputBegan:Connect(function(input)
		if not pop then return end
		local t = input.UserInputType
		if t ~= MB1 and t ~= TOUCH and t ~= Enum.UserInputType.MouseButton2 then return end
		local p = pointerPos(input)
		if isOver(pop, p) or (popAnchor and isOver(W._popAround, p)) then return end
		W._shutBy = t == TOUCH and input or nil
		W.ClosePopup()
	end))
	local dlgTok, dlgCard = 0, nil
	function W._openDialog(cw, ch, fill)
		W.ClosePopup()
		W._stopWaiting()
		dlgTok = dlgTok + 1
		if dlgCard then dlgCard:Destroy() end
		W._dlgShut = false
		W._dlgAt = os.clock()
		overlay.Visible = true
		paint(overlay, "BackgroundTransparency", invA("overlayA"), 0.25)
		local h = frame(overlay, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0.5, 16), Size = UDim2.fromOffset(cw, ch) })
		dlgCard = h
		local fit = make("UIScale", { Parent = h })
		local x, y = 0, 0
		local seated = false
		function W._seatDialog(tall, first)
			local vs, k = viewSize(), winScale.Scale
			local s = math.clamp((vs.Y - 16) / (tall * k), 0.5, 1)
			if not seated or s < fit.Scale - 0.01 then fit.Scale = s end
			seated = not first
			local mid = Vector2.new(holder.Position.X.Offset, holder.Position.Y.Offset) + size * k / 2
			local function off(at, room, len)
				local half = len * k * fit.Scale / 2 + 8
				return room > 2 * half and (math.clamp(at, half, room - half) - at) / k or (room / 2 - at) / k
			end
			x, y = off(mid.X, vs.X, cw), off(mid.Y, vs.Y, tall)
			W._dlgAtPos = Vector2.new(x, y)
			h.Size = UDim2.fromOffset(cw, tall)
		end
		W._seatDialog(ch, true)
		h.Position = UDim2.new(0.5, x, 0.5, y + 16)
		local card = button(h, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
		paint(card, "BackgroundColor3", "pop")
		corner(card, WIN_R)
		for _, f in ipairs(dropShadow(card, h, WIN_R, 28, 12, 1, winScale)) do
			if f:IsA("GuiObject") then f.ZIndex = 0 end
		end
		fill(card)
		local list = capture(h)
		applyAlpha(list, 0)
		Mochi._nextFrame(function()
			if dlgCard ~= h or W._dlgShut then return end
			fadeTo(list, 1, 0.2)
			tw(h, 0.32, { Position = UDim2.new(0.5, x, 0.5, y) })
		end)
		return card
	end
	function W._reseat()
		if not dlgCard or W._dlgShut then return end
		W._seatDialog(dlgCard.Size.Y.Offset, true)
		tw(dlgCard, 0, { Position = UDim2.new(0.5, W._dlgAtPos.X, 0.5, W._dlgAtPos.Y) })
	end
	function W._closeDialog()
		if W._dlgShut then return end
		W._dlgShut = true
		local my = dlgTok
		local h = dlgCard
		paint(overlay, "BackgroundTransparency", 1, 0.25)
		if h then
			fadeTo(capture(h), 0, 0.18)
			tw(h, 0.25, { Position = UDim2.new(0.5, W._dlgAtPos.X, 0.5, W._dlgAtPos.Y + 10) })
		end
		task.delay(0.3, function()
			if my ~= dlgTok then return end
			overlay.Visible = false
			if h then h:Destroy() end
			if dlgCard == h then dlgCard = nil end
		end)
	end
	overlay.Activated:Connect(function()
		if dlgCard and os.clock() - W._dlgAt > 0.35 then
			W._closeDialog()
			if W._langBack then W._langBack() end
		end
	end)
	function W._dialogButton(card, x, y, w, kind, title, onClick)
		local b = solidButton(card, title, kind)
		b.Position, b.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, 32)
		b.AnchorPoint = C
		b.Position = UDim2.fromOffset(x + w / 2, y + 16)
		b.Activated:Connect(function()
			if not W._dlgShut then onClick() end
		end)
		return b
	end
	function W.Dialog(a, b)
		local d = listOf(arg1(a, b))
		local title = tostring(d.Title or "")
		local text = tostring(d.Content or "")
		local btns = type(d.Buttons) == "table" and #d.Buttons > 0 and d.Buttons or { { Title = "OK" } }
		if W._sayYes then
			W._sayYes = nil
			return safeCall(btns[1].Callback)
		end
		local cw = math.min(320, size.X - 32)
		local inner = cw - 40
		local _, th = textBlock(title, F_HEAD, 17, inner, 1)
		local y = 94 + th
		if text ~= "" then
			local _, ch = textBlock(text, F_BODY, 12, inner, 1.12)
			y = y + 4 + ch
		end
		local btnY = y + 18
		local n = #btns
		local bw = n == 1 and 136 or math.floor((inner - 8 * (n - 1)) / n)
		local widest, danger = 0, false
		for _, bt in ipairs(btns) do
			widest = math.max(widest, measure(tostring(bt.Title or "OK"), F_HEAD, 12.5).X + 20)
			danger = danger or bt.Style == "Danger"
		end
		local stacked = false
		if widest > bw then
			if n == 1 then bw = math.min(widest, inner) else stacked, bw = true, inner end
		end
		local bottom = stacked and n * 32 + (n - 1) * 8 or 32
		W._openDialog(cw, btnY + bottom + 20, function(card)
			corner(box(card, "popSky", { Name = "Sky", Size = UDim2.new(1, 0, 0, 104) }), WIN_R)
			local art = frame(card, { Name = "Art", Size = UDim2.new(1, 0, 0, 104), ClipsDescendants = true })
			local function round(color, alpha, x, yy, dia)
				local f = box(art, color, { AnchorPoint = C, Position = UDim2.new(0.5, x, 0, yy), Size = UDim2.fromOffset(dia, dia) }, alpha)
				corner(f, FULL)
				return f
			end
			round(danger and "bad" or "ring", danger and 0.06 or "ringA", 0, 50, 128)
			round(danger and "bad" or "moon", danger and 0.18 or "moonA", 0, 50, 88)
			for _, s in ipairs({ { -130, 22, 2.5, 1 }, { -90, 40, 2, 0.6 }, { -60, 16, 2, 0.7 }, { 62, 20, 2, 0.75 }, { 98, 42, 2, 0.6 }, { 132, 18, 2.5, 1 } }) do
				round("star", function(T) return T.starA * s[4] end, s[1], s[2], s[3])
			end
			local m = newMascot(art, 66, d.Mood or "normal")
			m.Root.AnchorPoint = Vector2.new(0.5, 0)
			m.Root.Position = UDim2.new(0.5, 0, 0, 14)
			bob(m, 3)
			round("pop", 1, 0, 786, 1440)
			local foot = frame(card, { Name = "Buttons", Position = UDim2.fromOffset(0, btnY), Size = UDim2.new(1, 0, 0, bottom) })
			local _, line, readHeight = textColumn(card, 20, 94, inner, function(h)
				foot.Position = UDim2.fromOffset(0, 94 + h + 18)
				if card.Parent == dlgCard then W._seatDialog(94 + h + 18 + bottom + 20) end
			end)
			line({ Text = title, FontFace = F_HEAD, TextSize = 17 })
			if text ~= "" then
				make("UIPadding", {
					PaddingTop = UDim.new(0, 4),
					Parent = line({ Text = text, TextSize = 12, TextColor3 = "sub", LineHeight = 1.12, TextYAlignment = TOP }),
				})
			end
			local left = (cw - (stacked and bw or n * bw + (n - 1) * 8)) / 2
			for i, bt in ipairs(btns) do
				local kind = bt.Style == "Danger" and "danger" or i == 1 and "accent" or "cardHi"
				local x = stacked and left or left + (n - i) * (bw + 8)
				W._dialogButton(foot, x, stacked and (i - 1) * 40 or 0, bw, kind, tostring(bt.Title or "OK"), function()
					W._closeDialog()
					safeCall(bt.Callback)
				end)
			end
			readHeight()
		end)
	end
	function W.OnUnload(a, b)
		local f = arg1(a, b)
		if type(f) ~= "function" then return end
		if W.Destroyed then safeCall(f) else unloadFns[#unloadFns + 1] = f end
	end
	function W._unloaded()
		if W.Destroyed then return end
		W.Destroyed = true
		for _, c in ipairs(wconns) do c:Disconnect() end
		for _, f in ipairs(unloadFns) do safeCall(f) end
	end
	function W.Destroy(a, b)
		local quiet = a == true or b == true
		if W.Destroyed then return end
		W._stopWaiting()
		W.Destroyed = true
		for _, c in ipairs(wconns) do c:Disconnect() end
		hideFloat()
		hideWindow(function()
			local list, last = W._shelf:GetDescendants(), os.clock()
			table.move(holder:GetDescendants(), 1, #holder:GetDescendants(), #list + 1, list)
			for i = #list, 1, -1 do
				list[i]:Destroy()
				if i % 20 == 0 and os.clock() - last > 0.004 then
					task.wait()
					last = os.clock()
				end
			end
			holder:Destroy()
			floatHolder:Destroy()
			prunePainted()
		end)
		for i, w in ipairs(Mochi.Windows) do
			if w == W then
				table.remove(Mochi.Windows, i)
				break
			end
		end
		if #Mochi.Windows == 0 then Mochi.Unloaded = true end
		for _, f in ipairs(unloadFns) do safeCall(f) end
		if not quiet then
			Mochi.Notify({ Title = opt.Title, Content = "Unloaded. See you soon!", SubContent = "Run the script again to open it.", Type = "Info", Duration = 6 })
		end
	end
	closeBtn.Activated:Connect(function()
		W.Dialog({
			Title = "Leaving already?",
			Content = "Closing " .. opt.Title .. " turns off every feature that's running.",
			Mood = "sad",
			Buttons = {
				{ Title = "Close hub", Style = "Danger", Callback = function() W.Destroy() end },
				{ Title = "Stay" },
			},
		})
	end)
	if opt.Intro then
		local intro = box(body, "bg", { Name = "Intro", Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Active = true, ZIndex = 5 })
		corner(intro, WIN_R)
		local col = frame(intro, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -40, 0, 190) })
		local function disc(color, alpha, d)
			corner(box(col, color, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0, 48), Size = UDim2.fromOffset(d, d) }, alpha), FULL)
		end
		disc("ring", "ringA", 208)
		disc("moon", "moonA", 140)
		local im = newMascot(col, 92, "happy")
		im.Root.AnchorPoint = Vector2.new(0.5, 0)
		im.Root.Position = UDim2.fromScale(0.5, 0)
		local sh = box(col, BLACK, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 85), Size = UDim2.fromOffset(64, 8) }, 0.25)
		corner(sh, FULL)
		local shScale = make("UIScale", { Parent = sh })
		local iTitle = label(col, { Position = UDim2.fromOffset(0, 126), Size = UDim2.new(1, 0, 0, 26), Text = opt.Title, FontFace = F_HEAD, TextSize = 21, TextTruncate = Enum.TextTruncate.AtEnd })
		local iSub = label(col, { Position = UDim2.fromOffset(0, 154), Size = UDim2.new(1, 0, 0, 16), Text = "Waking up the mochi…", TextSize = 12, TextColor3 = "sub" })
		local bar = box(col, "groove", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 184), Size = UDim2.fromOffset(150, 6) }, "grooveA")
		corner(bar, 3)
		local fill = box(bar, "acc1", { Size = UDim2.fromScale(0, 1) })
		corner(fill, 3)
		blend(fill, "acc1", "acc2")
		function W._introHome()
			W._introHome = nil
			intro.Parent = body
		end
		function W._intro(early)
			W._intro = nil
			if early then intro.Parent = ghost end
			dropIn(im, 0)
			shadowIn(shScale, sh, 0)
			rise(iTitle, 0.1)
			rise(iSub, 0.15)
			rise(bar, 0.2)
			tw(fill, 0.85, { Size = UDim2.fromScale(1, 1) }, QUART, OUT, 0.25)
			task.delay(0.95, function() iSub.Text = "Ready!" end)
			task.delay(1.28, function() fadeTo(capture(intro), 0, 0.25) end)
			task.delay(1.55, function() intro:Destroy() end)
		end
	end
	cover = box(body, "bg", { Name = "Cover", Size = UDim2.fromScale(1, 1), Visible = false, Active = true, ZIndex = 4 })
	corner(cover, WIN_R)
	W._rowH = 34
	local pill = box(frame(side, { Name = "PillRoom", Position = UDim2.fromOffset(0, 57), Size = UDim2.new(1, 0, 1, -119), ClipsDescendants = true }), "tab", { Name = "Pill", Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -16, 0, W._rowH) })
	pill.BackgroundTransparency = 1
	corner(pill, 10)
	local pillShown = false
	local function showPill(on)
		if on == pillShown then return end
		pillShown = on
		paint(pill, "BackgroundTransparency", on and invA("tabA") or 1, 0.2)
	end
	local NAV_Y, NAV_CUT, NAV_GAP = 57, 119, 1
	local nav = make("ScrollingFrame", {
		Name = "Nav",
		Position = UDim2.fromOffset(10, NAV_Y),
		Size = UDim2.new(1, -16, 1, -NAV_CUT),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = side,
	})
	make("UIListLayout", { Padding = UDim.new(0, NAV_GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = nav })
	local navBot = frame(side, { Name = "NavBottom", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -62), Size = UDim2.new(1, -16, 0, 0) })
	make("UIListLayout", { Padding = UDim.new(0, NAV_GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = navBot })
	make("UIPadding", { PaddingTop = UDim.new(0, 11), Parent = navBot })
	local nBottom = 0
	function W._bottomRows() return nBottom == 1 and 0 or nBottom end
	local function navBotH()
		local n = W._bottomRows()
		if n == 0 then return 0 end
		return 11 + n * W._rowH + (n - 1) * NAV_GAP
	end
	local navItems, navOrder = {}, 0
	local function navAdd(o, h)
		navOrder = navOrder + 1
		o.LayoutOrder = navOrder
		local item = { o = o, h = h }
		navItems[#navItems + 1] = item
		return item
	end
	local function navOffset(item, now)
		local y = 0
		for _, it in ipairs(navItems) do
			if it == item then return y end
			y = y + (now and it.o.Size.Y.Offset or it.h()) + NAV_GAP
		end
		return y
	end
	local function movePill(animate)
		local t = W.Selected
		if not t or (t.Bottom and W._bottomRows() == 0) then
			showPill(false)
			return
		end
		if W._pillHold then
			if animate and pillShown and not t.Bottom then return W._pillAlong() end
			if not animate then return end
		end
		animate = animate and pillShown
		local y
		if t.Bottom then
			y = (size.Y - 2) - 62 - navBotH() + 11 + (t._bottomIndex - 1) * (W._rowH + NAV_GAP) - NAV_Y
		else
			y = navOffset(t._item, not animate)
			if nav.CanvasPosition.Y > 0 then
				local most = navOffset(nil, not animate) - NAV_GAP - nav.AbsoluteSize.Y / math.max(0.01, W._top.AbsoluteSize.Y / TOP_H)
				y = y - math.min(nav.CanvasPosition.Y / math.max(0.01, W._top.AbsoluteSize.Y / TOP_H), math.max(0, most))
			end
		end
		showPill(true)
		local pos = UDim2.fromOffset(10, y)
		if W._pillTween then W._pillTween:Cancel() end
		W._pillTween = nil
		if animate then
			W._pillTween = tw(pill, 0.35, { Position = pos })
		else
			pill.Position = pos
		end
	end
	W._movePill, W._nav = movePill, nav
	Mochi._iconsInSight(nav)
	function W._pillAlong()
		local t = W.Selected
		if not t or t.Bottom or not pillShown then return end
		local k = nav.AbsoluteSize.Y > 1 and nav.AbsoluteSize.Y / math.max(1, size.Y - 2 - NAV_CUT - navBotH()) or winScale.Scale
		W._pillHold = (W._pillHold or 0) + 1
		local my = W._pillHold
		if W._pillTween then W._pillTween:Cancel() end
		W._pillTween = tw(pill, 0.3, { Position = UDim2.fromOffset(10, navOffset(t._item) - nav.CanvasPosition.Y / k) })
		task.delay(0.31, function()
			if W._pillHold ~= my then return end
			W._pillHold = nil
			if not W.Destroyed then movePill(false) end
		end)
	end
	nav:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		movePill(false)
		W._tabFades()
	end)
	side:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		W._fitTabs()
		movePill(false)
	end)
	do
		local _, putBar, setBar = Mochi._thinBar(side, "ScrollBar")
		W._navBarSet = setBar
		local botLine = box(side, "edgeHi", { Name = "BottomLine", Size = UDim2.new(1, -36, 0, 1), Visible = false }, "edgeHiA")
		local function edgeFade(name, h, edgeAt)
			local f = box(side, "bg", { Name = name, Size = UDim2.new(1, -16, 0, h), ZIndex = 2, Visible = false })
			local keys = {}
			for i, k in ipairs({ { 0, 1 }, { 0.3, 0.76 }, { 0.6, 0.58 }, { 0.85, 0.36 }, { 1, 0 } }) do
				keys[edgeAt == 1 and i or 6 - i] = NumberSequenceKeypoint.new(edgeAt == 1 and k[1] or 1 - k[1], k[2])
			end
			make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(keys), Parent = f })
			return f
		end
		local fadeTop = edgeFade("FadeTop", 44, 0)
		fadeTop.Position = UDim2.fromOffset(10, NAV_Y)
		local fadeBot = edgeFade("FadeBottom", 60, 1)
		fadeBot.AnchorPoint = Vector2.new(0, 1)
		local function view()
			local h = size.Y - 2 - NAV_CUT - navBotH()
			local k = nav.AbsoluteSize.Y > 1 and nav.AbsoluteSize.Y / h or winScale.Scale
			return h, nav.CanvasPosition.Y / k, k
		end
		function W._tabFades()
			if W.Destroyed or not isAlive(nav) then return end
			local h, y = view()
			local all = navOffset() - NAV_GAP
			local plain = not W.Transparent and W.Background ~= "Duo"
			for f, hides in pairs({ [fadeTop] = y, [fadeBot] = all - (y + h) }) do
				f.Visible = hides > 1 and plain
				f.BackgroundTransparency = 1 - math.clamp(hides / 20, 0, 1)
			end
			putBar(all - h > 1, 0, NAV_Y + 4, h - 8, h / math.max(all, 1), y / math.max(all - h, 1), W._gripTo ~= nil or W._foldRun ~= nil)
		end
		local function try(rowH, cut)
			local n = W._bottomRows()
			local h = size.Y - 2 - NAV_CUT - (n > 0 and 11 + n * (rowH + NAV_GAP) - NAV_GAP or 0)
			local y, shows = 0, nil
			for _, it in ipairs(navItems) do
				local ih = it.at(rowH, cut)
				if it.tab and y < h and y + ih > h then shows = (h - y) / ih end
				y = y + ih + NAV_GAP
			end
			return y - NAV_GAP <= h, shows
		end
		local function pick()
			local full = math.clamp(math.ceil(30 / winScale.Scale), 34, 40)
			if try(full, 0) then return full, 0 end
			for rowH = full, math.clamp(math.ceil(30 / winScale.Scale), 31, 40), -1 do
				if try(rowH, 8) then return rowH, 8 end
			end
			local bestH, bestCut, best = full, 6, math.huge
			for rowH = full, full + 5 do
				for cut = 0, 8 do
					local _, shows = try(rowH, cut)
					local off = shows and math.abs(shows - 0.72) * rowH + (rowH - full)
					if off and off < best then bestH, bestCut, best = rowH, cut, off end
				end
			end
			return bestH, bestCut
		end
		local last, glide = nil, nil
		local function lay(rowH, cut)
			local t = W._navT or 0
			W._rowH, W._groupCut = rowH, cut
			for _, x in ipairs(W.Tabs) do tw(x._btn, t, { Size = UDim2.new(1, 0, 0, rowH) }) end
			for _, it in ipairs(navItems) do
				if it.fit then it.fit() end
			end
			tw(pill, t, { Size = UDim2.new(1, -16, 0, rowH) })
		end
		function W._navSettle()
			if W.Destroyed or not isAlive(nav) then return end
			last = nil
			local all, shows = try(W._rowH, W._groupCut or 0)
			local r1, c1 = pick()
			local r0, c0 = W._rowH, W._groupCut or 0
			if r0 == r1 and c0 == c1 or not all and shows and shows > 0.45 and shows < 0.9 then return W._tabFades() end
			if glide then glide:Disconnect() end
			local t = 0
			glide = wtrack(RunService.RenderStepped:Connect(function(dt)
				t = math.min(1, t + dt / 0.25)
				local e = 1 - (1 - t) ^ 3
				lay(t == 1 and r1 or r0 + (r1 - r0) * e, t == 1 and c1 or c0 + (c1 - c0) * e)
				movePill(false)
				W._tabFades()
				if t == 1 and glide then
					glide:Disconnect()
					glide = nil
				end
			end))
		end
		function W._fitTabs(now)
			if W.Destroyed or not isAlive(nav) then return end
			if W._gripTo or W._foldRun then
				if now == true then lay(W._rowH, W._groupCut or 0) end
				return W._tabFades()
			end
			if glide then
				glide:Disconnect()
				glide = nil
			end
			local key = table.concat({ size.Y, winScale.Scale, tostring(W.Collapsed), #navItems, nBottom }, "|")
			if key == last and now ~= true then return end
			last = key
			local rowH, cut = pick()
			lay(rowH, cut)
			local bot = navBotH()
			navBot.Size = UDim2.new(1, -16, 0, bot)
			nav.Size = UDim2.new(1, -16, 1, -(NAV_CUT + bot))
			local rows = W._bottomRows()
			navBot.Visible, botLine.Visible = rows > 0, rows > 0
			for _, t in ipairs(W.Tabs) do
				if t._card then t._card.Show(rows == 0) end
			end
			botLine.Position = UDim2.new(0, 20, 1, -(62 + bot) + 5)
			fadeBot.Position = UDim2.new(0, 10, 1, -(62 + bot))
			W._tabFades()
			task.spawn(function()
				RunService.Heartbeat:Wait()
				if W.Destroyed then return end
				movePill(false)
				W._tabFades()
			end)
		end
		function W._showTab(t)
			if t.Bottom or nav.AbsoluteSize.Y <= 1 then return false end
			local h, y, k = view()
			local top, peek = navOffset(t._item), W._rowH * 0.72
			local to = y
			if top + W._rowH + NAV_GAP + peek > y + h then to = top + W._rowH + NAV_GAP + peek - h end
			if top - peek < to then to = top - peek end
			to = math.clamp(to, 0, math.max(0, navOffset() - NAV_GAP - h))
			if math.abs(to - y) < 1 then return false end
			tw(nav, 0.35, { CanvasPosition = Vector2.new(0, to * k) })
			return true
		end
	end
	function W.AddTabGroup(a, b)
		local text = tostring(arg1(a, b) or "")
		local normalH = #navItems == 0 and 24 or 30
		local function heightAt(_, cut) return W.Collapsed and 17 or math.max(22, normalH - cut) end
		local function groupH() return heightAt(nil, W._groupCut or 0) end
		local g = frame(nav, { Name = "Group", Size = UDim2.new(1, 0, 0, groupH()) })
		local lbl = label(g, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 10, 1, -5),
			Size = UDim2.fromOffset(SIDE_W - 32, 14),
			Text = Mochi._sentence(text),
			TextSize = 11,
			TextColor3 = "faint",
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Visible = not W.Collapsed,
		})
		local line = box(g, "edgeHi", { Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, 1), Visible = W.Collapsed }, "edgeHiA")
		local item = navAdd(g, groupH)
		item.at = heightAt
		function item.fit() tw(g, W._navT or 0, { Size = UDim2.new(1, 0, 0, groupH()) }) end
		collapseHooks[#collapseHooks + 1] = function(v)
			W._fold(lbl, v)
			W._fold(line, not v)
		end
		W._fitTabs()
	end
	pages.ClipsDescendants = true
	local pageCover = frame(pages, { Name = "PageCover", Size = UDim2.fromScale(1, 1), ZIndex = 5, Visible = false })
	do
		local fill = box(pageCover, "bg", { Size = UDim2.fromScale(1, 1) })
		local glow = HAS.light(pageCover, 0)
		local enterTok = 0
		function W._pageEnter(page)
			enterTok = enterTok + 1
			local my = enterTok
			tw(page, 0, { Position = UDim2.fromOffset(0, W._stripH + 10) })
			pageCover.Visible = W.Background == "Plain"
			local sw = 1 + (W.Collapsed and SIDE_W_MIN or SIDE_W)
			glow.Position = UDim2.fromOffset(-sw, -(1 + TOP_H))
			glow.Size = UDim2.new(1, sw + 1, 1, 2 + TOP_H)
			tw(fill, 0, { BackgroundTransparency = shell.BackgroundTransparency })
			tw(glow, 0, { BackgroundTransparency = W.Transparent and 1 or 0 })
			Mochi._nextFrame(function()
				if my ~= enterTok then
					page.Position = UDim2.fromOffset(0, W._stripH)
					return
				end
				tw(page, 0.3, { Position = UDim2.fromOffset(0, W._stripH) })
				tw(fill, 0.3, { BackgroundTransparency = 1 })
				tw(glow, 0.3, { BackgroundTransparency = 1 })
				task.delay(0.3, function()
					if my == enterTok then pageCover.Visible = false end
				end)
			end)
		end
	end
	function W._cardTab(tab)
		local ic = Icon(userCard, tab.Icon, 18, "icoTab")
		ic.Frame.Name = "Gear"
		ic.Frame.AnchorPoint = C
		ic.Frame.Position = UDim2.new(1, -17, 0.5, 0)
		ic.Frame.Visible = false
		local hit = button(userCard, { Name = "CardButton", Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false })
		pressScale(hit, ic.Frame, 0.88)
		local hovered = false
		local function look()
			local on = tab.Active or hovered
			paint(userCard, "BackgroundColor3", on and "tab" or "user", 0.2)
			paint(userCard, "BackgroundTransparency", invA(on and "tabA" or "userA"), 0.2)
			ic.SetColor(tab.Active and "icoOn" or hovered and "icoHi" or "icoTab", 0.2)
		end
		onHover(hit, function()
			hovered = true
			look()
		end, function()
			hovered = false
			look()
		end)
		hit.Activated:Connect(function() W.SelectTab(tab) end)
		tab._card = {
			Show = function(on)
				ic.Frame.Visible, hit.Visible = on, on
				W._gear = on and ic.Frame or nil
				W._drawCard(W._navT)
			end,
			SetActive = look,
		}
	end
	do
		local bar, put, set = Mochi._thinBar(main, "PageBar", 3)
		local grab = button(main, { Name = "PageBarGrab", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(11, 40), Visible = false, ZIndex = 4 })
		local shown, track, len = nil, 1, 1
		function W._barNow()
			local t = W.Selected
			local page = t and t._page
			if W.Destroyed or not page or page.Parent ~= pages then return end
			local k = math.max(0.01, top.AbsoluteSize.Y / TOP_H)
			local h, all = page.AbsoluteSize.Y / k, page.AbsoluteCanvasSize.Y / k
			local show = all - h > 1 and h > 60 and (t ~= W._homeTab or W._homeLong == true)
			track = h - 4 - 20
			put(show, 5, TOP_H + W._stripH + 4, track, h / math.max(all, 1), page.CanvasPosition.Y / k / math.max(all - h, 1), page ~= shown or W._gripTo ~= nil or W._live ~= nil)
			shown = page
			len = bar.Size.Y.Offset
			grab.Visible = show and UserInputService.MouseEnabled
			grab.Size, grab.Position = UDim2.fromOffset(11, len), UDim2.new(1, 0, 0, bar.Position.Y.Offset)
		end
		local from, at = nil, 0
		grab.InputBegan:Connect(function(input)
			if input.UserInputType ~= MB1 or not W.Selected then return end
			from, at = input.Position.Y, W.Selected._page.CanvasPosition.Y
			set("hot", true)
		end)
		local onNav, onPage, onBar = false, false, false
		local function where(p)
			local free = p ~= nil and body.Visible and not W._gripTo
			local n, d = W._nav, side
			local a = free and p.Y >= n.AbsolutePosition.Y and p.Y <= n.AbsolutePosition.Y + n.AbsoluteSize.Y and p.X >= d.AbsolutePosition.X and p.X <= d.AbsolutePosition.X + d.AbsoluteSize.X
			local b = free and not a and isOver(pages, p) and W._popupAnchor() == nil and not W._searching
			local c = b and grab.Visible and isOver(grab, p) or from ~= nil
			if a ~= onNav then
				onNav = a
				W._navBarSet("over", a)
			end
			if b ~= onPage then
				onPage = b
				set("over", b)
			end
			if c ~= onBar then
				onBar = c
				set("hot", c)
			end
		end
		wtrack(UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement then where(pointerPos(input)) end
			if not from or input.UserInputType ~= Enum.UserInputType.MouseMovement or not W.Selected then return end
			local page = W.Selected._page
			local k = math.max(0.01, top.AbsoluteSize.Y / TOP_H)
			local far = page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y
			page.CanvasPosition = Vector2.new(0, math.clamp(at + (input.Position.Y - from) / k / math.max(track - len, 1) * far, 0, math.max(far, 0)))
		end))
		wtrack(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == MB1 then
				from = nil
				where(pointerPos(input))
			elseif input.UserInputType == Enum.UserInputType.Touch then
				where(nil)
			end
		end))
		wtrack(UserInputService.WindowFocusReleased:Connect(function()
			from = nil
			where(nil)
		end))
	end
	Mochi._strip(W)
	function W.AddTab(a, b)
		local d = arg1(a, b) or {}
		local tab = {
			Title = tostring(d.Title or "Tab"),
			Icon = d.Icon or "circle",
			Description = d.Description and tostring(d.Description) or "",
			Bottom = d.Bottom == true,
			Active = false,
			_noStrip = d.Strip == false,
			_sections = {},
		}
		local btn = button(tab.Bottom and navBot or nav, { Name = tab.Title, Size = UDim2.new(1, 0, 0, W._rowH) })
		paint(btn, "BackgroundColor3", "hover")
		corner(btn, 10)
		local ic = Icon(btn, tab.Icon, 18, "icoTab")
		ic.Frame.AnchorPoint = Vector2.new(0, 0.5)
		ic.Frame.Position = UDim2.new(0, W.Collapsed and 12 or 10, 0.5, 0)
		local lbl = label(btn, {
			Position = UDim2.fromOffset(38, 0),
			Size = UDim2.new(0, SIDE_W - 60, 1, 0),
			Text = tab.Title,
			TextSize = 13,
			TextColor3 = "sub",
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Visible = not W.Collapsed,
		})
		local hovered = false
		local function look()
			local on = tab.Active
			paint(btn, "BackgroundTransparency", hovered and not on and invA("hoverA") or 1, 0.15)
			paint(lbl, "TextColor3", (on or hovered) and "text" or "sub", 0.15)
			ic.SetColor(on and "icoOn" or hovered and "icoHi" or "icoTab", 0.15)
		end
		local function setActive(on)
			tab.Active = on
			look()
			if tab._card then tab._card.SetActive() end
		end
		onHover(btn, function()
			hovered = true
			look()
		end, function()
			hovered = false
			look()
		end)
		local page = make("ScrollingFrame", {
			Name = tab.Title,
			Size = W._pageSize(),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageTransparency = 1,
			VerticalScrollBarInset = Enum.ScrollBarInset.Always,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Visible = false,
			ZIndex = 1,
			Parent = W._shelf,
		})
		make("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 16),
			Parent = page,
		})
		make("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page })
		tab._icons = Mochi._iconsInSight(page)
		page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			W._movedAt = os.clock()
			if W._live then W._live.moves = true end
			W.ClosePopup()
			if W.Selected == tab then
				W._barNow()
				W._stripMoved()
			end
		end)
		page:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
			if W.Selected ~= tab then return end
			Mochi._settle(W)
			W._barNow()
			W._stripMoved()
		end)
		page:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
			if W.Selected == tab then W._barNow() end
		end)
		tab._W = W
		containerAPI(tab, W, page, tab, nil)
		tab.AddSection = method(tab, function(title)
			title = tostring(title or "")
			local ctx = tab._ctx
			ctx.block()
			local group = frame(page, { Name = title, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ctx.next() })
			make("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = group })
			local header, count = sectionHeader(group, title, 0)
			header.Visible = title ~= ""
			local sec = { Title = title, _frame = group }
			tab._sections[#tab._sections + 1] = sec
			W._stripAsk(tab)
			return containerAPI(sec, W, group, tab, title, count)
		end)
		tab._btn, tab._page, tab._setActive = btn, page, setActive
		W._pageLate[page] = {}
		W.Tabs[#W.Tabs + 1] = tab
		if tab.Bottom then
			nBottom = nBottom + 1
			tab._bottomIndex = nBottom
			btn.LayoutOrder = nBottom
			W._cardTab(tab)
		else
			tab._item = navAdd(btn, function() return W._rowH end)
			tab._item.at = function(rowH) return rowH end
			tab._item.tab = true
		end
		W._fitTabs()
		collapseHooks[#collapseHooks + 1] = function(v)
			W._fold(lbl, v)
			tw(ic.Frame, 0.3, { Position = UDim2.new(0, v and 12 or 10, 0.5, 0) })
		end
		Mochi._tap(btn, function() W.SelectTab(tab) end)
		if not W.Selected then W.SelectTab(tab) end
		return tab
	end
	function W.SetUpdateCard(a, b)
		Mochi.InterfaceManager._updateCard(W, arg1(a, b))
	end
	function W.SetEventCard(a, b)
		W._noEvent = arg1(a, b) == false
		Mochi.InterfaceManager._eventCard(W)
	end
	function W.SelectTab(a, b)
		local t = arg1(a, b)
		if type(t) == "number" then t = W.Tabs[t] end
		if type(t) ~= "table" or not t._btn or W.Destroyed then return end
		if W._searching and W._clearSearch then W._clearSearch() end
		if t == W.Selected then return end
		W.ClosePopup()
		W._stopWaiting()
		for _, x in ipairs(W.Tabs) do
			if x ~= t and x.Active then x._setActive(false) end
			if x ~= t then
				if x._page.Visible then x._page.Size = W._pageRoom(x) end
				x._page.Visible = false
				x._page.Parent = W._shelf
			end
		end
		t._page.Size, t._page.Parent = UDim2.new(1, 0, 1, -W._stripFor(t)), pages
		t._icons.look()
		t._page.Visible = true
		t._icons.changed()
		Mochi._fitPage(W, t._page)
		t._setActive(true)
		W._setHeader(t.Title, t.Description)
		Mochi._nextFrame(function() W._stripAgain(t) end)
		W._pageEnter(t._page)
		local first = W.Selected == nil
		W.Selected = t
		local scrolls = W._showTab(t)
		movePill(not first and not scrolls)
		Mochi._settle(W)
		W._barNow()
	end
	local panel = button(body, { Name = "Results", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -97, 0, 50), Size = UDim2.fromOffset(290, 58), BackgroundTransparency = 0, Visible = false, ZIndex = 2 })
	paint(panel, "BackgroundColor3", "pop")
	corner(panel, 14)
	stroke(panel, "edgeHi", "edgeHiA", 1)
	if HAS.shadow then dropShadow(panel, panel, 14, 28, 12, 1, winScale) end
	local results = make("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 1, -12),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = panel,
	})
	Mochi._listBar(results, panel)
	local empty = frame(results, { Name = "Empty", Size = UDim2.new(1, 0, 0, 62), Visible = false })
	do
		local m = newMascot(empty, 34, "worried")
		m.Root.Position = UDim2.fromOffset(10, 15)
		label(empty, { Position = UDim2.fromOffset(56, 14), Size = UDim2.new(1, -62, 0, 17), Text = "No matches", TextSize = 13, TextXAlignment = LEFT })
	end
	local emptyText = label(empty, {
		Position = UDim2.fromOffset(56, 32),
		Size = UDim2.new(1, -62, 0, 15),
		FontFace = F_BODY_S,
		TextSize = 11.5,
		TextColor3 = "sub",
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local function highlight(text, q, c)
		local i = string.find(Mochi._lower(text), q, 1, true)
		if not i then return esc(text) end
		local j = i + #q - 1
		return esc(text:sub(1, i - 1)) .. '<font color="#' .. c:ToHex() .. '">' .. esc(text:sub(i, j)) .. "</font>" .. esc(text:sub(j + 1))
	end
	local pick
	local shown = {}
	local function markRow(i)
		if #shown == 0 then return end
		W._pickRow = math.clamp(i, 1, #shown)
		for j, it in ipairs(shown) do
			if it._sr then
				local on = j == W._pickRow
				paint(it._sr.slot, "BackgroundTransparency", on and invA("tintA") or 1)
				it._sr.icon.SetColor(on and "icoOn" or "icoTab")
			end
		end
	end
	local function srFor(it)
		if it._sr then return it._sr end
		local b = button(results, { Name = it.title, Size = UDim2.new(1, 0, 0, 44) })
		paint(b, "BackgroundColor3", "tint")
		corner(b, 10)
		local ic = Icon(b, it.icon or it.tab.Icon, 18, "icoTab")
		ic.Frame.AnchorPoint = Vector2.new(0, 0.5)
		ic.Frame.Position = UDim2.new(0, 11, 0.5, 0)
		local title = label(b, {
			Position = UDim2.fromOffset(40, 6),
			Size = UDim2.new(1, -66, 0, 17),
			TextSize = 13,
			RichText = true,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		label(b, {
			Position = UDim2.fromOffset(40, 23),
			Size = UDim2.new(1, -66, 0, 14),
			Text = it.tab.Title .. (it.section and it.section ~= "" and (", " .. it.section) or ""),
			TextSize = 11,
			TextColor3 = "faint",
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local ch = Icon(b, "chevron-right", 14, "faint")
		ch.Frame.AnchorPoint = Vector2.new(1, 0.5)
		ch.Frame.Position = UDim2.new(1, -9, 0.5, 0)
		it._sr = { slot = b, title = title, icon = ic, at = 0 }
		b.MouseEnter:Connect(function()
			if os.clock() - (W._arrowAt or 0) > 0.2 then markRow(it._sr.at) end
		end)
		Mochi._tap(b, function() pick(it) end)
		return it._sr
	end
	local away = button(main, { Name = "Away", Position = UDim2.fromOffset(0, TOP_H), Size = UDim2.new(1, 0, 1, -TOP_H), ZIndex = 6, Visible = false })
	local muted = false
	local narrow, xOn = false, false
	local function setX(on)
		xOn = on
		searchX.Visible = on
		local open = on or not narrow or searchBox:IsFocused()
		searchBox.Position = UDim2.fromOffset(open and 31 or 0, 0)
		searchBox.Size = UDim2.new(1, open and (on and -61 or -39) or 0, 1, 0)
		searchBox.PlaceholderText = open and "Search" or ""
		searchIcon.Frame.Position = UDim2.new(0, open and 10 or 8, 0.5, 0)
	end
	local function clearSearch()
		muted = true
		searchBox.Text = ""
		muted = false
		setX(false)
		W._searching = false
		if panel.Visible and not W._panelBack then
			local list = capture(panel)
			fadeTo(list, 0, 0.12)
			W._panelBack = function()
				W._panelBack = nil
				panel.Visible = false
				fadeTo(list, 1, 0)
			end
			task.delay(0.13, function()
				if not W._searching and W._panelBack then W._panelBack() end
			end)
		end
		away.Visible = false
		if W._searchLook and not searchBox:IsFocused() then W._searchLook(false) end
	end
	W._clearSearch = clearSearch
	away.Activated:Connect(clearSearch)
	local ROWS_MAX = 60
	local wordNow, viewH, gutter = "", 0, 0
	local function fillRows()
		if not W._searching or #shown == 0 then return end
		local k = winScale.Scale
		local first = math.floor(results.CanvasPosition.Y / k / 46) + 1
		for i = math.max(1, first - 1), math.min(#shown, first + math.ceil(viewH / 46) + 2) do
			local it = shown[i]
			local sr = srFor(it)
			if sr.at ~= i or sr.word ~= wordNow then
				sr.at, sr.word = i, wordNow
				sr.slot.Position, sr.slot.Size = UDim2.fromOffset(0, (i - 1) * 46), UDim2.new(1, -gutter, 0, 44)
				sr.slot.Visible = true
				paint(sr.title, "Text", function(T) return highlight(it.title, sr.word, T.accText) end)
				local on = i == W._pickRow
				paint(sr.slot, "BackgroundTransparency", on and invA("tintA") or 1)
				sr.icon.SetColor(on and "icoOn" or "icoTab")
			end
		end
	end
	results:GetPropertyChangedSignal("CanvasPosition"):Connect(fillRows)
	local rowIcons = Mochi._iconsInSight(results)
	local function runSearch()
		if muted then return end
		local raw = searchBox.Text
		local shownText = trim(raw)
		local q = Mochi._lower(shownText)
		setX(raw ~= "")
		if q == "" then
			if W._searching then clearSearch() end
			return
		end
		W.ClosePopup()
		local pw = math.min(290, size.X - 113)
		if not W._searching then
			W._searching = true
			W._searchLook(true)
			if W._panelBack then W._panelBack() end
			panel.Size = UDim2.fromOffset(pw, 30)
		end
		panel.Visible = true
		away.Visible = true
		Mochi._listNew = os.clock()
		results.CanvasPosition = Vector2.new()
		for _, it in ipairs(shown) do
			if it._sr then
				it._sr.slot.Visible = false
				it._sr.at = 0
			end
		end
		shown = {}
		local rest = {}
		for _, it in ipairs(W._index) do
			if Mochi._has(it.title, q) then
				shown[#shown + 1] = it
			elseif Mochi._has(it.title .. " " .. it.desc, q) then
				rest[#rest + 1] = it
			end
		end
		for _, it in ipairs(rest) do shown[#shown + 1] = it end
		for i = #shown, ROWS_MAX + 1, -1 do shown[i] = nil end
		local n = #shown
		empty.Visible = n == 0
		emptyText.Text = 'Nothing called "' .. shownText .. '" in this hub.'
		viewH = n == 0 and 62 or math.min(n * 46 - 2, 252, size.Y - 90)
		local long = n > 0 and n * 46 - 2 > viewH
		gutter = long and 8 or 0
		wordNow, W._pickRow = q, 1
		results.ScrollBarThickness = long and 3 or 0
		results.ScrollingEnabled = long
		results.CanvasSize = UDim2.fromOffset(0, long and n * 46 - 2 or 0)
		fillRows()
		rowIcons.changed()
		tw(panel, 0.2, { Size = UDim2.fromOffset(pw, viewH + 12) })
	end
	wtrack(UserInputService.InputBegan:Connect(function(input)
		if not W._searching then return end
		if input.KeyCode == Enum.KeyCode.Down or input.KeyCode == Enum.KeyCode.Up then
			if not searchBox:IsFocused() or #shown == 0 then return end
			W._arrowAt = os.clock()
			markRow((W._pickRow or 1) + (input.KeyCode == Enum.KeyCode.Down and 1 or -1))
			local k = results.AbsoluteSize.X / math.max(1, panel.Size.X.Offset - 12)
			local y, h = (W._pickRow - 1) * 46 * k, viewH * k
			local at = results.CanvasPosition.Y
			if y < at then at = y elseif y + 44 * k > at + h then at = y + 44 * k - h end
			results.CanvasPosition = Vector2.new(0, at)
		end
	end))
	pick = function(it)
		W._pickedAt = os.clock()
		clearSearch()
		W.SelectTab(it.tab)
		local R = it.R
		local shut = R._fold and R._fold.shut()
		R = shut or R
		local opened = R._fold ~= nil and R._fold.reveal()
		R = shut or R
		task.spawn(function()
			for _ = 1, opened and 3 or 1 do RunService.Heartbeat:Wait() end
			if W.Destroyed then return end
			W._stripAgain(it.tab)
			local page = it.tab._page
			local slot = R._slot
			local delta = (slot.AbsolutePosition.Y + slot.AbsoluteSize.Y / 2) - (page.AbsolutePosition.Y + page.AbsoluteSize.Y / 2)
			local maxY = math.max(0, page.AbsoluteCanvasSize.Y - page.AbsoluteSize.Y)
			local y = math.clamp(page.CanvasPosition.Y + delta, 0, maxY)
			tw(page, 0.45, { CanvasPosition = Vector2.new(0, y) })
			R.Flash()
		end)
	end
	local function focusLook(on)
		on = on or W._searching
		local w = on and math.max(128, math.min(230, size.X - 260)) or 128
		if narrow then w = on and math.max(128, W._mainW - 142) or 30 end
		head.Visible = not (narrow and on)
		setX(xOn)
		tw(search, 0.25, { Size = UDim2.fromOffset(w, 30) })
		tw(head, 0.25, { Size = UDim2.new(1, -(46 + 10 + w + 96), 1, 0) })
		paint(search, "BackgroundColor3", on and "well" or "card", 0.15)
		paint(search, "BackgroundTransparency", invA(on and "wellA" or "cardA"), 0.15)
		paint(searchStroke, "Transparency", on and 0 or 1, 0.15)
		searchIcon.SetColor(on and "accText" or "faint", 0.15)
	end
	W._searchLook = focusLook
	W._mainW = 546
	onWidth(W, main, function(w)
		local was = narrow
		W._mainW, narrow = w, w < 430
		if narrow ~= was or narrow and searchBox:IsFocused() then focusLook(searchBox:IsFocused()) end
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(runSearch)
	searchBox.Focused:Connect(function() focusLook(true) end)
	searchBox.FocusLost:Connect(function(enter)
		focusLook(false)
		if enter and W._searching and shown[W._pickRow or 1] then pick(shown[W._pickRow or 1]) end
	end)
	wtrack(UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Escape and searchBox:IsFocused() then
			clearSearch()
			searchBox:ReleaseFocus()
		end
	end))
	searchX.Activated:Connect(clearSearch)
	place()
	W._viewW = viewSize().X
	wtrack(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		local vs = viewSize()
		if W.Destroyed or vs.X < 2 or vs.Y < 2 then return end
		W._floatIn()
		if W._viewW ~= vs.X then
			W.ClosePopup()
			if W._gripTo then W._letGo() end
			W._dragBy = nil
		end
		W._viewW = vs.X
		if W.Maximized then
			local _, _, s = fitSize()
			winScale.Scale = s
			maximizeFill()
			autoCollapse()
			if W._sizeSync then W._sizeSync() end
		else
			place()
		end
		W._reseat()
	end))
	if opt.Transparency then
		W.Transparent = true
		shell.BackgroundTransparency = W._seeThrough()
	end
	showWindow(0.7, 24)
	return W
end
local function managerArg(M, a, b)
	if a == M then return b end
	return a
end
local function two(n)
	return string.format("%02d", n)
end
local function clockText(s)
	s = math.max(0, math.floor(s))
	local head = s >= 3600 and (math.floor(s / 3600) .. ":" .. two(math.floor(s / 60) % 60)) or tostring(math.floor(s / 60))
	return head .. ":" .. two(s % 60)
end
local function hmText(s)
	s = math.max(0, math.floor(s))
	return math.floor(s / 3600) .. "h " .. two(math.floor(s / 60) % 60) .. "m"
end
local function pingMs()
	local lp = Players.LocalPlayer
	local ok, v = pcall(function() return lp:GetNetworkPing() end)
	if ok and type(v) == "number" and v > 0 then return math.floor(v * 1000 + 0.5) end
	ok, v = pcall(function()
		return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(v) == "number" then return math.floor(v + 0.5) end
	return nil
end
local InterfaceManager = {}
Mochi.InterfaceManager = InterfaceManager
do
local SIZE_TEXT = {
	["English"] = { "UI size", "A smaller window shows more of the game", "Small", "Medium", "Large" },
	["Español"] = { "Tamaño de la interfaz", "Una ventana más pequeña deja ver más del juego", "Pequeño", "Mediano", "Grande" },
	["Português (Brasil)"] = { "Tamanho da interface", "Uma janela menor mostra mais do jogo", "Pequeno", "Médio", "Grande" },
	["Bahasa Indonesia"] = { "Ukuran UI", "Jendela yang lebih kecil memperlihatkan lebih banyak game", "Kecil", "Sedang", "Besar" },
	["Filipino"] = { "Laki ng UI", "Mas kita ang laro kapag mas maliit ang window", "Maliit", "Katamtaman", "Malaki" },
	["Tiếng Việt"] = { "Cỡ giao diện", "Cửa sổ nhỏ hơn giúp thấy nhiều màn hình game hơn", "Nhỏ", "Vừa", "Lớn" },
	["ไทย"] = { "ขนาด UI", "หน้าต่างเล็กลงทำให้เห็นเกมมากขึ้น", "เล็ก", "กลาง", "ใหญ่" },
	["Русский"] = { "Размер интерфейса", "Чем меньше окно, тем лучше видно игру", "Маленький", "Средний", "Большой" },
	["Türkçe"] = { "Arayüz boyutu", "Küçük pencere oyunu daha çok gösterir", "Küçük", "Orta", "Büyük" },
	["中文 (简体)"] = { "界面大小", "窗口越小，看到的游戏画面越多", "小", "中", "大" },
	["العربية"] = { "حجم الواجهة", "النافذة الأصغر تُظهر المزيد من اللعبة", "صغير", "متوسط", "كبير" },
}
function InterfaceManager._addSizeRow(W)
	local sec = W._interfaceSec
	if not sec or W._sizeSync or Mochi.Options.UISize then return end
	local lang = Mochi.Options.HubLanguage
	local t = SIZE_TEXT[lang and lang.Value or "English"] or SIZE_TEXT.English
	local names = { t[3], t[4], t[5] }
	local function shown() return names[table.find(Mochi.UISizes, W.UISize)] end
	local opt = sec:AddSegmented("UISize", {
		Title = t[1],
		Description = t[2],
		Icon = "gauge",
		Values = names,
		Default = shown(),
		Callback = function(v)
			local i = table.find(names, v)
			if i then W.SetUISize(Mochi.UISizes[i]) end
		end,
	})
	W._sizeSync = function()
		if opt.Value == shown() then return end
		local pick = opt.Callback
		opt.Callback = nil
		opt:SetValue(shown())
		opt.Callback = pick
	end
end
end
do
local HOME_TEXT = {
	["English"] = { "More scripts", "Scripts for other games", "Join our Discord", "Report a bug or say hi", "Send feedback", "Best ideas get added" },
	["Español"] = { "Más scripts", "Scripts para muchos otros juegos", "Únete a Discord", "Avisa de un error o saluda", "Danos tu opinión", "Añadimos las mejores ideas" },
	["Português (Brasil)"] = { "Mais scripts", "Scripts para muitos outros jogos", "Entre no Discord", "Avise de um erro ou diga oi", "Mande sua opinião", "As melhores ideias entram" },
	["Bahasa Indonesia"] = { "Script lainnya", "Script untuk banyak game lain", "Gabung Discord", "Lapor bug atau sekadar sapa", "Kirim masukan", "Ide terbaik kami tambahkan" },
	["Filipino"] = { "Iba pang script", "Script para sa maraming ibang laro", "Sumali sa Discord", "Mag-report ng bug o bumati", "Magbigay ng feedback", "Idinadagdag ang pinakamagandang ideya" },
	["Tiếng Việt"] = { "Thêm script", "Script cho nhiều game khác", "Vào Discord", "Báo lỗi hoặc chào một câu", "Gửi góp ý", "Ý tưởng hay sẽ được thêm" },
	["ไทย"] = { "สคริปต์อื่น ๆ", "สคริปต์สำหรับอีกหลายเกม", "เข้าร่วม Discord", "แจ้งบั๊กหรือแค่ทักทาย", "ส่งความคิดเห็น", "ไอเดียดีที่สุดจะถูกเพิ่ม" },
	["Русский"] = { "Ещё скрипты", "Скрипты для многих других игр", "Наш Discord", "Сообщи об ошибке или поздоровайся", "Оставить отзыв", "Лучшие идеи добавляем" },
	["Türkçe"] = { "Daha çok script", "Birçok başka oyun için scriptler", "Discord'a katıl", "Hata bildir ya da selam ver", "Geri bildirim gönder", "En iyi fikirleri ekleriz" },
	["中文 (简体)"] = { "更多脚本", "很多其他游戏的脚本", "加入 Discord", "反馈问题或打个招呼", "提交建议", "好点子会加进来" },
	["العربية"] = { "المزيد من السكربتات", "سكربتات للعديد من الألعاب الأخرى", "انضم إلى Discord", "أبلغ عن خطأ أو ألقِ التحية", "أرسل رأيك", "نضيف أفضل الأفكار" },
}
local function piece(sheet, color, x, y, w, h, r, alpha)
	local f = box(sheet, color, { AnchorPoint = C, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, alpha)
	corner(f, r)
	return f
end
local DRAW = {
	tileS = function(sheet)
		for i, g in ipairs({ { "sword", "tileS", 42, 52, -12 }, { "fish", "tileD", 124, 53, 12 }, { "gift", "tileF", 83, 43, 0 } }) do
			local f = piece(sheet, g[2], g[3], g[4], 46, 46, 13)
			f.Rotation, f.ZIndex = g[5], i + 1
			center(Icon(f, g[1], 25, g[2] .. "I").Frame)
		end
	end,
	tileD = function(sheet)
		local a = piece(sheet, function(T) return mix(T.tileDI, T.light and 0.18 or 0.16, T.tileD) end, 68, 32, 84, 36, 14)
		local ic = Icon(a, "discord", 21, "tileDI").Frame
		ic.AnchorPoint, ic.Position = C, UDim2.fromOffset(22, 18)
		piece(a, "tileDI", 57, 14, 34, 4, FULL, 0.55)
		piece(a, "tileDI", 50, 23, 20, 4, FULL, 0.55)
		local b = piece(sheet, "acc1", 109, 56, 62, 28, 13)
		b.ZIndex = 2
		for _, x in ipairs({ 18, 31, 44 }) do piece(b, "onAcc", x, 14, 5, 5, FULL) end
	end,
	tileF = function(sheet)
		local n = piece(sheet, function(T) return T.light and WHITE or mix(WHITE, 0.45, T.tileFI) end, 83, 43, 62, 60, 9)
		n.Rotation = -6
		for i, w in ipairs({ 40, 34, 24 }) do piece(n, "tileF", 11 + w / 2, 7 + i * 9, w, 4, FULL, function(T) return T.light and 1 or 0.6 end) end
		local st = Icon(n, "star", 21, function() return hex("#e0982f") end).Frame
		st.AnchorPoint, st.Position = C, UDim2.fromOffset(44, 44)
	end,
}
local function homeCard(W, parent, tile, title, text, onClick)
	local c = softCard(parent, { Name = title, Size = UDim2.fromOffset(166, 150) })
	local back = frame(c, { Name = "Picture", ClipsDescendants = true })
	local fill = box(back, tile, { Name = "Color" }, function(T) return T.light and 0.42 or 0.36 end)
	corner(fill, 15)
	local sheet = frame(back, { Name = "Sheet", AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(166, 84) })
	local small = make("UIScale", { Parent = sheet })
	piece(sheet, tile, 83, 92, 150, 150, FULL, function(T) return T.light and 0.4 or 0.3 end)
	DRAW[tile](sheet)
	local room = frame(c, { Name = "TextRoom", ZIndex = 2 })
	local col = frame(room, { Name = "Text", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	make("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder, Parent = col })
	local function line(t, font, size, color, i)
		label(col, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = t, FontFace = font, TextSize = size, TextColor3 = color, TextXAlignment = LEFT, TextWrapped = true, LineHeight = i == 1 and 1 or 1.05, LayoutOrder = i })
	end
	line(title, F_BODY, 13, "text", 1)
	line(text, F_BODY_S, 11.5, "sub", 2)
	local function look(wide, high)
		high = high or 84
		back.Size = wide and UDim2.new(1, 0, 0, high) or UDim2.new(0, 112, 1, 0)
		fill.Size = wide and UDim2.new(1, 0, 1, 20) or UDim2.new(1, 20, 1, 0)
		small.Scale = wide and high / 84 or 0.74
		room.Size = wide and UDim2.new(1, -26, 0, 2000) or UDim2.new(1, -112 - 28, 0, 2000)
	end
	look(true)
	local hit = button(c, { Name = "Button", Size = UDim2.fromScale(1, 1), ZIndex = 3 })
	corner(hit, 15)
	paint(hit, "BackgroundColor3", "hover")
	W._press(hit, onClick)
	onHover(hit, function()
		paint(hit, "BackgroundTransparency", invA("hoverA"), 0.12)
	end, function()
		paint(hit, "BackgroundTransparency", 1, 0.2)
	end)
	return c, col, look
end
local function drawCommunity(W, tab, sec, discord, website)
	local lang = Mochi.Options.HubLanguage
	local t = HOME_TEXT[lang and lang.Value or "English"] or HOME_TEXT.English
	local hold = frame(sec._ctx.block(), { Name = "Community", Size = UDim2.new(1, 0, 0, 150), LayoutOrder = sec._ctx.next() })
	local cards = {}
	for i, d in ipairs({ { "tileS", "layers", website }, { "tileD", "discord", discord }, { "tileF", "star", discord } }) do
		local title, text = t[i * 2 - 1], t[i * 2]
		local c, col, look = homeCard(W, hold, d[1], title, text, function() safeCall(d[3].Callback) end)
		cards[i] = { c = c, col = col, look = look }
		local R = { Title = title, _slot = c }
		function R.Flash()
			local f = c:FindFirstChild("Button")
			paint(f, "BackgroundTransparency", 0.8, 0.15)
			task.delay(0.8, function() paint(f, "BackgroundTransparency", 1, 0.6) end)
		end
		W._index[#W._index + 1] = { title = title, desc = text, type = "Button", R = R, icon = d[2], tab = tab, section = sec.Title }
	end
	local wide = true
	local it, high = { slot = hold }, {}
	function it.width(w)
		local v = w >= (wide and 430 or 444)
		if v == wide and it.w then return false end
		wide = v
		for i, e in ipairs(cards) do
			e.look(wide)
			if wide then
				e.c.Position = UDim2.new((i - 1) / 3, (i - 1) * 10 / 3, 0, 0)
				e.c.Size = UDim2.new(1 / 3, -20 / 3, 0, e.c.Size.Y.Offset)
			else
				e.c.Size = UDim2.new(1, 0, 0, e.c.Size.Y.Offset)
			end
		end
		return true
	end
	function it.measure(k)
		for i, e in ipairs(cards) do high[i] = math.ceil(e.col.AbsoluteSize.Y / k - 0.05) end
		if wide then
			local h = math.max(high[1], high[2], high[3])
			return 84 + 10 + h + 12, 58 + 8 + h + 9
		end
		local y = -10
		for i in ipairs(cards) do y = y + math.max(74, high[i] + 24) + 10 end
		return y, y
	end
	function it.set(h)
		hold.Size = UDim2.new(1, 0, 0, h)
		if wide then
			local s = it.tall > it.least and math.clamp((it.tall - h) / (it.tall - it.least), 0, 1) or 0
			local pic = math.floor(84 - 26 * s + 0.5)
			for _, e in ipairs(cards) do
				e.look(true, pic)
				e.c.Size = UDim2.new(1 / 3, -20 / 3, 0, h)
				e.col.Parent.Position = UDim2.fromOffset(13, pic + math.floor(10 - 2 * s + 0.5))
			end
			return
		end
		local y = 0
		for i, e in ipairs(cards) do
			local one = math.max(74, high[i] + 24)
			e.c.Position, e.c.Size = UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, one)
			e.col.Parent.Position = UDim2.fromOffset(112 + 14, (one - high[i]) / 2)
			y = y + one + 10
		end
	end
	local function heights() Mochi._cardChanged(W, it) end
	for _, e in ipairs(cards) do e.col:GetPropertyChangedSignal("AbsoluteSize"):Connect(heights) end
	return it
end
function Mochi._cardChanged(W, it)
	if it.refit then return it.refit() end
	local k = W._top.AbsoluteSize.Y / W._top.Size.Y.Offset
	if k <= 0 then return end
	it.tall, it.least = it.measure(k)
	it.now = it.tall
	it.set(it.tall)
	if it.after then it.after(k) end
end
local function fitHome(W, tab, cards)
	local page, waiting, busy = tab._page, false, false
	local last, glide = {}, nil
	local function ask(all)
		for _, it in ipairs(all) do
			if not it.labels then
				it.labels = {}
				for _, l in ipairs(it.slot:GetDescendants()) do
					if l:IsA("TextLabel") then it.labels[#it.labels + 1] = l end
				end
			end
			for _, l in ipairs(it.labels) do it.at = l.AbsolutePosition end
		end
	end
	local list, pad = page:FindFirstChildOfClass("UIListLayout"), page:FindFirstChildOfClass("UIPadding")
	local function fit()
		local k = W._top.AbsoluteSize.Y / W._top.Size.Y.Offset
		if W.Destroyed or not page.Parent or not page.Visible or k <= 0 or page.AbsoluteSize.Y < 1 then return end
		local all = {}
		for _, it in ipairs(cards) do all[#all + 1] = it end
		for _, e in ipairs({ W._eventNow or false, W._updateNow or false }) do
			if e and e.fit then all[#all + 1] = e.fit end
		end
		local w = math.floor((page.AbsoluteSize.X / k) - pad.PaddingLeft.Offset - pad.PaddingRight.Offset - 3 + 0.5)
		if W._folding then w = math.max(w, 444) end
		for _, it in ipairs(all) do
			it.refit = W._fitHome
			if it.width and it.w ~= w then
				if it.width(w) then it.off, it.now = 0, nil end
				it.w = w
			end
		end
		W._homeAll = all
		for _, it in ipairs(all) do it.tall, it.least = it.measure(k) end
		local top, low, n = math.huge, -math.huge, 0
		for _, f in ipairs(page:GetChildren()) do
			if f:IsA("GuiObject") and f.Visible and f.AbsoluteSize.Y > 0 then
				n = n + 1
				top, low = math.min(top, f.AbsolutePosition.Y), math.max(low, f.AbsolutePosition.Y + f.AbsoluteSize.Y)
			end
		end
		if n == 0 then return end
		local need = (low - top) / k + (10 - list.Padding.Offset) * (n - 1) + pad.PaddingTop.Offset + 16
		local spare = 2 * (n - 1) + 8
		for _, it in ipairs(all) do
			need = need + it.tall - it.slot.Size.Y.Offset
			spare = spare + it.tall - it.least
		end
		local high = page.AbsoluteSize.Y / k
		local same = last.need == need and last.spare == spare and last.high == high and last.n == #all
		for _, it in ipairs(all) do same = same and it.now ~= nil and it.fitTall == it.tall and it.fitLeast == it.least end
		if same then return end
		local by = last.high and math.abs(high - last.high) or 0
		last = { need = need, spare = spare, high = high, n = #all }
		local share = math.clamp((need - high + 0.5) / spare, 0, 1)
		W._homeLong = need - spare > high + 0.5
		W._barNow()
		list.Padding = UDim.new(0, 10 - math.ceil(2 * share))
		pad.PaddingBottom = UDim.new(0, 16 - math.ceil(8 * share))
		for _, it in ipairs(all) do
			local was = it.now
			it.now = it.tall - math.ceil((it.tall - it.least) * share)
			it.fitTall, it.fitLeast = it.tall, it.least
			it.off = W._gripTo and was and it.off or 0
			if W._gripTo and was and math.abs(it.now - was) > by then it.off = math.clamp(it.off + was - it.now, -40, 40) end
			it.set(it.now + math.floor(it.off + 0.5))
			if it.after then it.after(k) end
			if it.off ~= 0 and not glide then
				glide = RunService.RenderStepped:Connect(function(dt)
					local more = false
					for _, c in ipairs(W._homeAll) do
						if c.off and c.off ~= 0 and c.now and c.slot.Parent then
							c.off = c.off * math.exp(-dt * 20)
							if math.abs(c.off) < 0.6 or W.Destroyed then c.off = 0 else more = true end
							c.set(c.now + math.floor(c.off + 0.5))
						end
					end
					ask(W._homeAll)
					if not more and glide then
						glide:Disconnect()
						glide = nil
					end
				end)
			end
		end
	end
	function W._homeNow()
		if busy or W._gripFolds then return end
		busy = true
		local ok, err = pcall(fit)
		if ok and W._homeAll and page.Visible then ask(W._homeAll) end
		busy = false
		if not ok and not W._homeErr then
			W._homeErr = true
			warn("[Mochi] " .. tostring(err))
		end
	end
	function W._fitHome()
		if waiting then return end
		waiting = true
		task.defer(function()
			waiting = false
			W._homeNow()
		end)
	end
	page:GetPropertyChangedSignal("AbsoluteSize"):Connect(W._fitHome)
	page:GetPropertyChangedSignal("Visible"):Connect(W._fitHome)
	list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(W._fitHome)
	W._homeNow()
end
local function topSpot(W, name, order)
	local tab = W._homeTab or W.Tabs[1]
	return tab, frame(tab._page, { Name = name, Size = UDim2.new(1, 0, 0, 52), LayoutOrder = order })
end
local function dropCard(W, e)
	for i = #W._index, 1, -1 do
		if W._index[i].R == e.R then table.remove(W._index, i) end
	end
	e.slot:Destroy()
end
InterfaceManager._events = {
	{ On = true, From = "2026-12-20", Until = "2026-12-31", Height = 62, Least = 54, Draw = function(card, kit) InterfaceManager._snowyNight(card, kit) end },
	{ On = true, From = "2027-01-01", Until = "2027-01-03", Height = 62, Least = 54, Draw = function(card, kit) InterfaceManager._newYear(card, kit) end },
}
local XMAS = {
	["English"] = { "Merry Christmas!", "Thanks for playing with Mochi Hub" },
	["Español"] = { "¡Feliz Navidad!", "Gracias por jugar con Mochi Hub" },
	["Português (Brasil)"] = { "Feliz Natal!", "Obrigado por jogar com o Mochi Hub" },
	["Bahasa Indonesia"] = { "Selamat Natal!", "Terima kasih sudah bermain dengan Mochi Hub" },
	["Filipino"] = { "Maligayang Pasko!", "Salamat sa paglalaro gamit ang Mochi Hub" },
	["Tiếng Việt"] = { "Giáng sinh vui vẻ!", "Cảm ơn bạn đã chơi cùng Mochi Hub" },
	["ไทย"] = { "สุขสันต์วันคริสต์มาส!", "ขอบคุณที่เล่นกับ Mochi Hub" },
	["Русский"] = { "С Рождеством!", "Спасибо, что играешь с Mochi Hub" },
	["Türkçe"] = { "Mutlu Noeller!", "Mochi Hub ile oynadığın için teşekkürler" },
	["中文 (简体)"] = { "圣诞快乐！", "感谢你使用 Mochi Hub" },
	["العربية"] = { "عيد ميلاد مجيد!", "شكرًا للعبك مع Mochi Hub" },
}
function InterfaceManager._snowyNight(card, kit)
	local pink, white, tree1, tree2 = hex("#ff8fcf"), hex("#fff6fb"), hex("#35506a"), hex("#2f4860")
	local slot = card
	kit.fill(hex("#1d1737"))
	local sky = kit.art("Night", 380, 112)
	local function at(o, x, y)
		o.AnchorPoint, o.Position = C, UDim2.new(1, -x, 1, -y)
		return o
	end
	local function round(color, x, y, d, alpha, on)
		local f = at(box(on or sky, color, { Size = UDim2.fromOffset(d, d) }, alpha), x, y)
		corner(f, FULL)
		return f
	end
	local soft = {}
	local function loose(o, left)
		soft[#soft + 1] = { o, left }
	end
	round(pink, 86, 22, 176, 0.045)
	round(pink, 86, 22, 120, 0.07)
	round(pink, 86, 22, 76, 0.17)
	for _, s in ipairs({ { 226, 50, 2.4, 0.45 }, { 200, 36, 3, 0.5 }, { 173, 53, 2.6, 0.5 }, { 146, 42, 3, 0.55 }, { 129, 24, 2.4, 0.4 }, { 42, 52, 3.2, 0.6 }, { 18, 38, 2.6, 0.45 }, { 184, 22, 2, 0.35 }, { 250, 32, 2.2, 0.35 }, { 56, 38, 2.2, 0.45 }, { 114, 54, 2.2, 0.45 } }) do
		loose(round(WHITE, s[1], s[2], s[3], s[4]), s[1] + 2)
	end
	round(hex("#2a2150"), 218, -685, 1400)
	local function tree(x, base, h, color)
		local o = at(Icon(sky, "tree", h * 1.1, color).Frame, x, base + h * 0.504)
		loose(o, x + h * 0.36)
	end
	tree(188, 8, 27, tree1)
	tree(171, 5, 21, tree2)
	tree(204, 6, 18, tree2)
	tree(22, 6, 30, tree1)
	tree(7, 4, 20, tree2)
	local red = hex("#e2558c")
	local M = newMascot(slot, 46, "happy", { leaf = red, rim = white, rimA = 0, knob = white })
	M.Root.Name, M.Root.Position = "Mochi", UDim2.new(1, -109, 1, -47)
	local hat = frame(slot, { Name = "Santa hat", Position = UDim2.new(1, -109, 1, -52.75), Size = UDim2.fromOffset(46, 41.7) })
	local HAT, k = { 0, 0, 130, 117.8 }, 46 / 130
	local dome = frame(hat, { Size = UDim2.fromScale(1, 46 / 117.8), ClipsDescendants = true })
	draw(dome, { 0, 0, 130, 46 }, k, { { "dot", 67, 45, 30.5, 38 } }, red)
	draw(hat, HAT, k, { { "line", 82, 20, 98, 25, 11 }, { "line", 98, 25, 107, 34, 9 } }, red)
	draw(hat, HAT, k, { { "rect", 28.4, 39.6, 75.2, 16.25, "full" }, { "dot", 111.7, 38.6, 9.35, 9.35 } }, white)
	local front = kit.art("Hill", 380, 112)
	round(hex("#3b2f66"), 63, -542, 1100, nil, front)
	local function gift(x, y, d, color)
		local g = at(frame(slot, { Name = "Gift", Size = UDim2.fromOffset(d, d) }), x, y)
		local k2, B = d / 24, { 0, 0, 24, 24 }
		draw(g, B, k2, { { "rect", 1.5, 9, 21, 14.6, 2.2 }, { "rect", 0, 5.8, 24, 5.8, 1.8 } }, color)
		draw(g, B, k2, { { "rect", 1.5, 11.6, 21, 1.4, 0 } }, Color3.new(), 0.12)
		draw(g, B, k2, { { "rect", 9.9, 5.8, 4.2, 17.8, 0 }, { "line", 12, 5.6, 7.4, 1.4, 2.2 }, { "line", 7.4, 1.4, 5.6, 4.2, 2.2 }, { "line", 5.6, 4.2, 12, 5.6, 2.2 }, { "line", 12, 5.6, 16.6, 1.4, 2.2 }, { "line", 16.6, 1.4, 18.4, 4.2, 2.2 }, { "line", 18.4, 4.2, 12, 5.6, 2.2 } }, white)
		return g
	end
	loose(gift(134.5, 12.5, 15, hex("#ff9fd6")), 142)
	gift(43.5, 14.5, 17, hex("#a78bfa"))
	InterfaceManager._eventText(card, kit, kit.say(XMAS), 118, soft)
end
function InterfaceManager._eventText(slot, kit, t, right, soft)
	local room = frame(slot, { Name = "TextRoom", Position = UDim2.fromOffset(20, 12), Size = UDim2.new(1, -20 - right, 0, 2000) })
	local col = frame(room, { Name = "Text", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	make("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder, Parent = col })
	local lines = {}
	for i, d in ipairs({ { F_HEAD, 16, hex("#f7f1ff") }, { F_BODY_S, 11.5, hex("#cfc6e6") } }) do
		lines[i] = label(col, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = t[i], FontFace = d[1], TextSize = d[2], TextColor3 = d[3], TextXAlignment = LEFT, TextWrapped = true, LayoutOrder = i })
	end
	local it, high = kit.card, 0
	function it.measure(k)
		high = math.ceil(col.AbsoluteSize.Y / k - 0.05)
		return math.max(62, high + 20), math.max(54, high + 12)
	end
	function it.set(h)
		slot.Size = UDim2.new(1, 0, 0, h)
		room.Position = UDim2.fromOffset(20, math.floor((h - high) / 2 + 0.5))
	end
	function it.after(k)
		local reach = 0
		for _, l in ipairs(lines) do reach = math.max(reach, l.AbsolutePosition.X + l.TextBounds.X) end
		local edge = slot.AbsolutePosition.X + slot.AbsoluteSize.X
		for _, e in ipairs(soft) do e[1].Visible = e[2] < 40 or edge - e[2] * k > reach + 8 * k end
	end
	col:GetPropertyChangedSignal("AbsoluteSize"):Connect(kit.changed)
	for _, l in ipairs(lines) do l:GetPropertyChangedSignal("TextBounds"):Connect(kit.changed) end
	kit.onWidth(kit.changed)
	kit.changed()
	return room
end
local NEW_YEAR = {
	["English"] = "Happy New Year!", ["Español"] = "¡Feliz Año Nuevo!", ["Português (Brasil)"] = "Feliz Ano Novo!",
	["Bahasa Indonesia"] = "Selamat Tahun Baru!", ["Filipino"] = "Manigong Bagong Taon!", ["Tiếng Việt"] = "Chúc mừng năm mới!",
	["ไทย"] = "สวัสดีปีใหม่!", ["Русский"] = "С Новым годом!", ["Türkçe"] = "Mutlu yıllar!", ["中文 (简体)"] = "新年快乐！", ["العربية"] = "سنة جديدة سعيدة!",
}
function InterfaceManager._newYear(card, kit)
	local pink, gold, violet, mint = hex("#ff9fd6"), hex("#ffd27a"), hex("#a78bfa"), hex("#6ee7c8")
	kit.fill(hex("#1d1737"))
	local sky, soft = kit.art("Night", 380, 112), {}
	local function at(o, x, y)
		o.AnchorPoint, o.Position = C, UDim2.new(1, -x, 1, -y)
		return o
	end
	for _, r in ipairs({ { 200, 0.06 }, { 132, 0.08 } }) do
		corner(at(box(sky, violet, { Size = UDim2.fromOffset(r[1], r[1]) }, r[2]), 86, 28), FULL)
	end
	for _, b in ipairs({ { 218, 50, pink, 20 }, { 200, 16, gold, -30 }, { 180, 40, violet, 60 }, { 234, 28, mint, 10 }, { 166, 54, gold, 45 }, { 127, 4, pink, 0 }, { 94, 56, mint, -20 }, { 52, 53, pink, 40 }, { 11, 50, violet, 15 }, { 9, 18, gold, -40 }, { 188, 7, mint, 70 }, { 252, 46, gold, 30 } }) do
		local f = at(box(sky, b[3], { Size = UDim2.fromOffset(6, 2.8), Rotation = b[4] }, 0.85), b[1], b[2])
		corner(f, 1.2)
		soft[#soft + 1] = { f, b[1] + 4 }
	end
	local year = frame(card, { Name = "Year", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -22, 0.5, 0), Size = UDim2.fromOffset(140, 52) })
	for _, d in ipairs({ { "2", 14.5, pink }, { "2", 91, gold }, { "7", 124.5, violet } }) do
		label(year, { Name = "Digit", AnchorPoint = C, Position = UDim2.new(0, d[2], 0.5, 1), Size = UDim2.fromOffset(44, 52), Role = "x", FontFace = F_BODY_X, Text = d[1], TextSize = 42, TextColor3 = d[3] })
	end
	local M = newMascot(year, 46, "happy")
	M.Root.Name, M.Root.Position = "Mochi", UDim2.new(0, 31.5, 0.5, -21.5)
	local scale = make("UIScale", { Parent = year })
	local room = InterfaceManager._eventText(card, kit, { NEW_YEAR[kit.lang] or NEW_YEAR.English, kit.say(XMAS)[2] }, 176, soft)
	kit.onWidth(function(w)
		scale.Scale = w < 340 and 0.7 or 1
		room.Size = UDim2.new(1, -20 - 36 - 140 * scale.Scale, 0, 2000)
	end)
end
function InterfaceManager._eventToday()
	local today = os.date("%Y-%m-%d", math.floor(workspace:GetServerTimeNow()))
	for _, c in ipairs(InterfaceManager._events) do
		if c.On and (not c.From or today >= c.From) and (not c.Until or today <= c.Until) then return c end
	end
	return nil
end
function InterfaceManager._eventCard(W)
	local had = W._eventNow
	if had then
		dropCard(W, had)
		W._eventNow = nil
	end
	if not W._homeTab or W._noEvent or W.Destroyed then return end
	local card = InterfaceManager._eventToday()
	W._eventIs = card
	if not W._eventWatch then
		W._eventWatch = true
		task.spawn(function()
			while not W.Destroyed do
				task.wait(InterfaceManager._eventEvery or 20)
				if not W.Destroyed and not W._noEvent and InterfaceManager._eventToday() ~= W._eventIs then InterfaceManager._eventCard(W) end
			end
		end)
	end
	if not card then
		if had and W._fitHome then W._fitHome() end
		return
	end
	local _, slot = topSpot(W, "Event card", -2000)
	local it = { slot = slot, refit = W._fitHome }
	function it.measure() return card.Height or 62, card.Least or card.Height or 62 end
	function it.set(h) slot.Size = UDim2.new(1, 0, 0, h) end
	it.set(card.Height or 62)
	local sheets = {}
	function it.width(w)
		for _, f in ipairs(sheets) do f(w) end
	end
	local lang = Mochi.Options.HubLanguage
	local ok, err = pcall(card.Draw, slot, {
		fill = function(color)
			local f = box(slot, color, { Name = "Color", Size = UDim2.fromScale(1, 1) })
			corner(f, 15)
			return f
		end,
		art = function(name, w, h)
			local g, f = Mochi._art(slot, name, w, h, 15)
			sheets[#sheets + 1] = f
			return g
		end,
		box = box, label = label, Icon = Icon, corner = corner, sheen = sheen, make = make,
		F_HEAD = F_HEAD, F_BODY = F_BODY, F_BODY_S = F_BODY_S, W = W,
		say = function(t) return t[lang and lang.Value or "English"] or t.English end,
		lang = lang and lang.Value or "English",
		onWidth = function(fn) onWidth(W, slot, fn) end,
		card = it,
		changed = function() if slot.Parent then Mochi._cardChanged(W, it) end end,
	})
	if not ok then
		slot:Destroy()
		warn("[Mochi] " .. tostring(err))
		return
	end
	if card.Callback then
		local hit = button(slot, { Name = "Button", Size = UDim2.fromScale(1, 1), ZIndex = 5 })
		corner(hit, 15)
		paint(hit, "BackgroundColor3", "hover")
		W._press(hit, function() safeCall(card.Callback, W) end)
		onHover(hit, function() paint(hit, "BackgroundTransparency", invA("hoverA"), 0.12) end, function() paint(hit, "BackgroundTransparency", 1, 0.2) end)
	end
	W._eventNow = { slot = slot, fit = it }
	if W._fitHome then W._fitHome() end
end
function InterfaceManager._updateCard(W, o)
	if not W.Tabs[1] or W.Destroyed then return end
	if type(o) ~= "table" then o = nil end
	local old = W._updateNow
	local icon, press = o and (o.Icon or "sparkles"), o ~= nil and (o.Tab ~= nil or o.Callback ~= nil)
	if old and o and old.icon == icon and old.press == press then
		old.o = o
		old.R.SetTitle(o.Title)
		old.R.SetDesc(o.Text)
		return old.R
	end
	if old then
		dropCard(W, old)
		W._updateNow = nil
	end
	if not o then return end
	local tab, slot = topSpot(W, "Update card", -1500)
	local e = { o = o, icon = icon, press = press, slot = slot, fit = { slot = slot, text = 0 } }
	corner(box(slot, "tileS", { Name = "Color", Size = UDim2.fromScale(1, 1) }, function(T) return T.light and 0.42 or 0.36 end), 15)
	local plate = make("CanvasGroup", { Name = "Plate", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 160, 1, 0), BackgroundTransparency = 1, Parent = slot })
	corner(plate, 15)
	local function round(color, x, y, d, alpha)
		local f = box(plate, color, { AnchorPoint = C, Position = UDim2.new(1, -x, 0.5, y), Size = UDim2.fromOffset(d, d) }, alpha)
		corner(f, FULL)
		return f
	end
	round("acc1", 27, 21, 190, function(T) return T.light and 0.12 or 0.07 end)
	local dots = { { 146, -12, 3 }, { 130, 10, 2.5 }, { 114, -5, 2.5 }, { 98, 15, 3 } }
	for _, d in ipairs(dots) do
		d.f = round(function(T) return T.light and T.acc1 or WHITE end, d[1], d[2], d[3], function(T) return T.light and 0.45 or 0.35 end)
	end
	local pic = make("CanvasGroup", { Name = "Picture", AnchorPoint = C, Position = UDim2.new(1, -36, 0.5, 3), Size = UDim2.fromOffset(100, 100), BackgroundTransparency = 1, Parent = plate })
	paint(pic, "GroupTransparency", function(T) return T.light and 0.8 or 0.87 end)
	local big = Icon(pic, icon, 74, "acc1").Frame
	big.AnchorPoint, big.Position, big.Rotation = C, UDim2.fromScale(0.5, 0.5), -10
	local tile = frame(slot, { Name = "Tile", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0), Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 0, ZIndex = 2 })
	corner(tile, 9)
	sheen(tile, "acc1")
	center(Icon(tile, icon, 18, "onAcc").Frame)
	local room = frame(slot, { Name = "TextRoom", Position = UDim2.fromOffset(55, 9), Size = UDim2.new(1, -55 - (press and 38 or 14), 0, 2000), ZIndex = 2 })
	local col = frame(room, { Name = "Text", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	make("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder, Parent = col })
	local function line(t, font, size, color, i)
		t = tostring(t or "")
		return label(col, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = t, Visible = t ~= "", FontFace = font, TextSize = size, TextColor3 = color, TextXAlignment = LEFT, TextWrapped = true, LayoutOrder = i })
	end
	local titleL, descL = line(o.Title, F_BODY, 13, "text", 1), line(o.Text, F_BODY_S, 11.5, "sub", 2)
	local it = e.fit
	it.refit = W._fitHome
	function it.measure(k)
		it.text = math.ceil(col.AbsoluteSize.Y / k - 0.05)
		return math.max(52, it.text + 18), math.max(46, it.text + 12)
	end
	function it.set(h)
		slot.Size = UDim2.new(1, 0, 0, h)
		room.Position = UDim2.fromOffset(55, math.floor((h - it.text) / 2 + 0.5))
	end
	function it.after(k)
		local reach = 0
		for _, l in ipairs({ titleL, descL }) do
			if l.Visible then reach = math.max(reach, l.AbsolutePosition.X + l.TextBounds.X) end
		end
		local right = slot.AbsolutePosition.X + slot.AbsoluteSize.X
		for _, d in ipairs(dots) do d.f.Visible = right - d[1] * k > reach + 8 * k end
	end
	local function changed()
		if slot.Parent then Mochi._cardChanged(W, it) end
	end
	col:GetPropertyChangedSignal("AbsoluteSize"):Connect(changed)
	for _, l in ipairs({ titleL, descL }) do l:GetPropertyChangedSignal("TextBounds"):Connect(changed) end
	onWidth(W, slot, changed)
	changed()
	local R = { _slot = slot }
	local entry = { title = tostring(o.Title or ""), desc = tostring(o.Text or ""), type = press and "Button" or "Paragraph", R = R, icon = icon, tab = tab, section = "" }
	R.SetTitle = method(R, function(t)
		titleL.Text = tostring(t or "")
		titleL.Visible, entry.title = titleL.Text ~= "", titleL.Text
	end)
	R.SetDesc = method(R, function(t)
		descL.Text = tostring(t or "")
		descL.Visible, entry.desc = descL.Text ~= "", descL.Text
	end)
	local hit = (press and button or frame)(slot, { Name = "Button", Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	corner(hit, 15)
	paint(hit, "BackgroundColor3", "hover")
	function R.Flash()
		paint(hit, "BackgroundTransparency", 0.8, 0.15)
		task.delay(0.8, function() paint(hit, "BackgroundTransparency", 1, 0.6) end)
	end
	if press then
		local arrow = Icon(slot, "chevron-right", 16, "tileSI")
		arrow.Frame.AnchorPoint, arrow.Frame.Position, arrow.Frame.ZIndex = Vector2.new(1, 0.5), UDim2.new(1, -13, 0.5, 0), 3
		W._press(hit, function()
			if e.o.Tab then W.SelectTab(e.o.Tab) end
			safeCall(e.o.Callback)
		end)
		onHover(hit, function()
			paint(hit, "BackgroundTransparency", invA("hoverA"), 0.12)
			tw(arrow.Frame, 0.2, { Position = UDim2.new(1, -10, 0.5, 0) })
		end, function()
			paint(hit, "BackgroundTransparency", 1, 0.2)
			tw(arrow.Frame, 0.2, { Position = UDim2.new(1, -13, 0.5, 0) })
		end)
	end
	W._index[#W._index + 1] = entry
	e.R = R
	W._updateNow = e
	return R
end
function InterfaceManager._drawHome(W)
	if W._homeDrawn then return end
	for _, tab in ipairs(W.Tabs) do
		for i = 2, #tab._sections do
			local talk, links = tab._sections[i - 1], tab._sections[i]
			local discord, website = nil, nil
			local fits = #links._made == 2 and #talk._made > 0
			for _, e in ipairs(links._made) do
				if e.kind ~= "Button" then fits = false end
				if e.o.Icon == "message" then discord = e.o elseif e.o.Icon == "star" then website = e.o end
			end
			local about = false
			for _, e in ipairs(talk._made) do
				if e.kind == "Banner" then
					for _, x in ipairs(e.R._buttons) do
						if x.o.Icon == "message" then about = true else fits = false end
					end
				elseif e.kind == "Paragraph" then
					local icon = e.o.Icon
					if icon == "message" then about = true elseif icon ~= nil and icon ~= "star" then fits = false end
				else
					fits = false
				end
			end
			if fits and about and discord and website and talk._ctx.only(#talk._made) and links._ctx.only(2) then
				W._homeDrawn = true
				local gone = {}
				for _, sec in ipairs({ talk, links }) do
					for _, e in ipairs(sec._made) do gone[e.R] = true end
				end
				for j = #W._index, 1, -1 do
					if gone[W._index[j].R] then table.remove(W._index, j) end
				end
				for _, f in ipairs(talk._frame:GetChildren()) do
					if f:IsA("GuiObject") and f.Name ~= "Header" then f:Destroy() end
				end
				links._frame:Destroy()
				local cards = { drawCommunity(W, tab, talk, discord, website) }
				for _, sec in ipairs(tab._sections) do
					for _, e in ipairs(sec._made) do
						if e.kind == "Banner" and sec ~= talk then
							for _, b in ipairs(e.R._buttons) do
								if b.o.Icon == "message" and #e.R._buttons > 1 then b.b.Visible = false end
							end
						end
					end
				end
				W._homeTab = tab
				for j = #tab._sections, 1, -1 do
					local sec = tab._sections[j]
					local e = sec._made[1]
					if sec ~= links and (sec == talk or sec._ctx.only(#sec._made)) then
						local head = sec._frame:FindFirstChild("Header")
						if head then head.Visible = false end
						if sec ~= talk and #sec._made == 1 and e.kind == "Button" and e.o.Style == "Accent" and not W._updateNow then
							dropCard(W, { R = e.R, slot = sec._frame })
							table.remove(tab._sections, j)
							local R = InterfaceManager._updateCard(W, { Title = e.R.Title, Text = e.R.Description, Icon = e.o.Icon, Callback = e.o.Callback })
							e.R.SetTitle, e.R.SetDesc = R.SetTitle, R.SetDesc
						end
					end
				end
				for _, sec in ipairs(tab._sections) do
					for _, e in ipairs(sec._made) do
						if e.kind == "Banner" and sec ~= talk then cards[#cards + 1] = e.R._fit end
					end
				end
				tab._page:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 10)
				InterfaceManager._eventCard(W)
				fitHome(W, tab, cards)
				return
			end
		end
	end
end
end
do
local OFFER = {
	es = { "Español", "¿Cambiar a español?", "Detectamos que tu idioma es el español. El hub se recarga y tus ajustes se quedan.", "Sí, cambiar", "No, gracias", "Spanish" },
	pt = { "Português (Brasil)", "Mudar para português?", "Detectamos que seu idioma é o português. O hub recarrega e suas configurações ficam.", "Sim, trocar", "Não, obrigado", "Portuguese" },
	id = { "Bahasa Indonesia", "Ganti ke Bahasa Indonesia?", "Sepertinya bahasamu Bahasa Indonesia. Hub dimuat ulang, pengaturanmu tetap.", "Ya, ganti", "Tidak, makasih", "Indonesian" },
	fil = { "Filipino", "Lumipat sa Filipino?", "Mukhang Filipino ang wika mo. Magre-reload ang hub at mananatili ang settings mo.", "Oo, palitan", "Huwag na", "Filipino" },
	vi = { "Tiếng Việt", "Đổi sang tiếng Việt?", "Có vẻ ngôn ngữ của bạn là tiếng Việt. Hub sẽ tải lại và cài đặt vẫn giữ nguyên.", "Có, đổi", "Không, cảm ơn", "Vietnamese" },
	th = { "ไทย", "เปลี่ยนเป็นภาษาไทยไหม?", "ดูเหมือนภาษาของคุณคือภาษาไทย ฮับจะโหลดใหม่ และการตั้งค่ายังอยู่", "เปลี่ยนเลย", "ไม่ ขอบคุณ", "Thai" },
	ru = { "Русский", "Переключить на русский?", "Похоже, твой язык русский. Меню перезагрузится, настройки останутся.", "Да, сменить", "Нет, спасибо", "Russian" },
	tr = { "Türkçe", "Türkçeye geçilsin mi?", "Görünüşe göre dilin Türkçe. Hub yeniden yüklenir, ayarların kalır.", "Evet, değiştir", "Hayır, sağ ol", "Turkish" },
	zh = { "中文 (简体)", "切换到中文？", "检测到你的语言是中文。菜单会重新加载，设置会保留。", "好，切换", "不用了", "Chinese" },
	ar = { "العربية", "التبديل إلى العربية؟", "يبدو أن لغتك هي العربية. سيُعاد تحميل القائمة وتبقى إعداداتك.", "نعم، غيّر", "لا، شكرًا", "Arabic" },
}
OFFER.tl, OFFER["in"] = OFFER.fil, OFFER.id
local LANDS = {
	es = "MX AR CO CL PE VE EC GT CU BO DO HN PY SV NI CR PA UY PR ES", pt = "BR PT AO MZ", id = "ID", fil = "PH", vi = "VN", th = "TH",
	ru = "RU BY KZ KG", tr = "TR", zh = "CN TW HK MO SG", ar = "SA AE EG IQ JO KW LB LY MA OM QA SY TN YE BH DZ SD PS",
}
function InterfaceManager._detect()
	local LS, lp = game:GetService("LocalizationService"), Players.LocalPlayer
	for _, get in ipairs({ function() return lp.LocaleId end, function() return LS.SystemLocaleId end }) do
		local ok, id = pcall(get)
		local code = ok and tostring(id):lower():match("^%a+")
		if code and code ~= "en" then return OFFER[code], false end
	end
	local ok, land = pcall(function() return LS:GetCountryRegionForPlayerAsync(lp) end)
	if not ok or type(land) ~= "string" or #land ~= 2 then return nil end
	for code, lands in pairs(LANDS) do
		if lands:find(land:upper(), 1, true) then return OFFER[code], true end
	end
	return nil
end
function InterfaceManager._language(W)
	local list = Mochi.Options.HubLanguage
	if not list or W._langBack or type(list.Values) ~= "table" then return end
	local now = list.Value
	function W._langBack()
		if list.Value ~= now then list:SetValue(now) end
	end
	if now ~= "English" then return end
	local file = (Mochi.SaveManager.Folder or W._dir or "MochiHub") .. "/language-asked.txt"
	if fileRead(file) then return end
	task.spawn(function()
		local o, byLand = InterfaceManager._detect()
		if not o or not table.find(list.Values, o[1]) then return end
		repeat task.wait(0.5) until W.Destroyed or not (W._intro or W._introHome or W.Minimized)
		task.wait(2)
		while not W.Destroyed and (W.Minimized or W._dlgShut == false or W._popP and not W._popP.closed or UserInputService:GetFocusedTextBox()) do task.wait(0.5) end
		if W.Destroyed or list.Value ~= now then return end
		if not fileWrite(file, o[1]) or fileRead(file) ~= o[1] then return end
		local text = byLand and o[3] .. "\nSwitch the menu to " .. o[6] .. "?" or o[3]
		W.Dialog({ Title = o[2], Content = text, Mood = "happy", Buttons = {
			{ Title = o[4], Callback = function()
				W._sayYes = true
				list:SetValue(o[1])
				W._sayYes = nil
			end },
			{ Title = o[5] },
		} })
	end)
end
end
function InterfaceManager._finish(W)
	for _, step in ipairs({ InterfaceManager._addSizeRow, InterfaceManager._drawHome, InterfaceManager._language }) do
		local ok, err = pcall(step, W)
		if not ok then warn("[Mochi] " .. tostring(err)) end
	end
	local lang = Mochi.Options.HubLanguage
	Mochi._language = lang and lang.Value or nil
	for _, f in ipairs(Mochi._tallies) do f() end
end
function InterfaceManager.BuildInfoSection(a, b, c)
	local tab, o = a, b
	if a == InterfaceManager then tab, o = b, c end
	o = type(o) == "table" and o or {}
	local W = tab._W
	InterfaceManager._finish(W)
	local sec = tab:AddSection("Session")
	local t0 = os.clock()
	local keyLeft = nil
	if type(o.Key) == "table" then
		if o.Key.Premium then
			keyLeft = math.huge
		else
			keyLeft = tonumber(o.Key.ExpiresIn)
		end
	end
	local function keyText(left)
		if left == nil then return "—" end
		if left == math.huge then return "Lifetime" end
		return clockText(left)
	end
	local function executorName()
		if not X.identifyexecutor then return "Unknown" end
		local ok, name = pcall(X.identifyexecutor)
		return ok and name and tostring(name) or "Unknown"
	end
	local fourth = { Title = "Executor", Value = executorName(), Icon = "sparkles" }
	if type(o.Key) == "table" then fourth = { Title = "Key left", Value = keyText(keyLeft), Icon = "key" } end
	local function players()
		return #Players:GetPlayers() .. " / " .. Players.MaxPlayers
	end
	local ping = pingMs()
	local stats = sec:AddStats({
		Columns = 3,
		Items = {
			{ Title = "Session", Value = "0:00", Icon = "clock" },
			fourth,
			{ Title = "Players", Value = players(), Icon = "users" },
			{ Title = "Ping", Value = ping and (ping .. " ms") or "—", Icon = "activity" },
			{ Title = "FPS", Value = "60", Icon = "gauge" },
			{ Title = "Server up", Value = hmText(workspace.DistributedGameTime), Icon = "hourglass" },
		},
	})
	if type(o.Key) == "table" and type(o.Key.GetNewKey) == "function" and not o.Key.Premium then
		if type(o.Key.OnStop) == "function" then
			o.Key.OnStop(function() if not W.Destroyed then W.Destroy(true) end end)
		end
		sec:AddButton({
			Title = "Get a new key",
			Description = "Closes the hub and copies the key page link",
			Icon = "refresh",
			Style = "Accent",
			Callback = function()
				W.Dialog({
					Title = "Get a new key?",
					Content = "The hub closes and the key page link is copied. Your current key stops working once you get the new one. Paste the new key and the hub opens again.",
					Mood = "normal",
					Buttons = {
						{ Title = "Get a new key", Callback = function() o.Key.GetNewKey() end },
						{ Title = "Not now" },
					},
				})
			end,
		})
	end
	local frames = 0
	local fpsConn = RunService.RenderStepped:Connect(function() frames = frames + 1 end)
	task.spawn(function()
		local n = 0
		while not W.Destroyed do
			task.wait(1)
			if W.Destroyed then break end
			n = n + 1
			local secs = os.clock() - t0
			stats:Set("Session", clockText(secs), false)
			if type(o.Key) == "table" and type(o.Key.TimeLeft) == "function" and not o.Key.Premium then
				local ok, left = pcall(o.Key.TimeLeft)
				if ok and tonumber(left) then stats:Set("Key left", keyText(tonumber(left)), false) end
			elseif keyLeft and keyLeft ~= math.huge then
				stats:Set("Key left", keyText(keyLeft - secs), false)
			end
			stats:Set("Players", players(), false)
			if n % 2 == 0 then
				local p = pingMs()
				if p then stats:Set("Ping", p .. " ms", false) end
			end
			stats:Set("FPS", tostring(frames), false)
			frames = 0
			stats:Set("Server up", hmText(workspace.DistributedGameTime), false)
		end
		fpsConn:Disconnect()
	end)
	return stats
end
function InterfaceManager.BuildInterfaceSection(a, b)
	local tab = managerArg(InterfaceManager, a, b)
	local W = tab._W
	local sec = tab:AddSection("Interface")
	sec:AddThemePicker("InterfaceTheme", { Title = "Theme", Description = "Every theme is a mochi flavour", Icon = "palette" })
	sec:AddToggle("Transparency", {
		Title = "Transparency",
		Description = "Lets a little of the game show through",
		Icon = "contrast",
		Default = W.Transparent,
		Callback = function(v) W.SetTransparency(v) end,
	})
	sec:AddDropdown("Background", {
		Title = "Background",
		Description = "The tint behind your features",
		Icon = "layers",
		Values = W.Backgrounds,
		Default = W.Background,
		Callback = function(v) if v then W.SetBackground(v) end end,
	})
	sec:AddToggle("CompactSidebar", {
		Title = "Compact sidebar",
		Description = "Icons only, more room for features",
		Icon = "panel-left",
		Default = W.Collapsed,
		Callback = function(v)
			if W.Collapsed ~= v then W.SetCollapsed(v) end
		end,
	})
	sec:AddKeybind("MenuKeybind", {
		Title = "Minimize bind",
		Icon = "keyboard",
		Default = W.MinimizeKey,
		Mode = "Always",
		ChangedCallback = function(k) W.MinimizeKey = k end,
	})
	sec:AddDropdown("InterfaceFont", {
		Title = "Font",
		Description = "The text style of the whole hub",
		Icon = "type",
		Values = Mochi.Fonts,
		Default = Mochi.Font,
		Callback = function(v) if v then Mochi.SetFont(v) end end,
	})
	pcall(InterfaceManager._addSizeRow, W)
	return sec
end
local HttpService = game:GetService("HttpService")
local SaveManager = { Folder = nil, Ignore = {} }
Mochi.SaveManager = SaveManager
local CONFIG_OWN = { ConfigName = true, ConfigList = true, UISize = true }
local THEME_SETTINGS = { "InterfaceTheme", "InterfaceFont", "Transparency", "Background", "CompactSidebar", "MenuKeybind" }
local function cleanFolder(p)
	p = tostring(p or ""):gsub("\\", "/"):gsub("^/+", ""):gsub("/+$", "")
	return p
end
local function cfgDir()
	return (SaveManager.Folder or "MochiHub") .. "/configs"
end
local function cfgName(name)
	name = trim(tostring(name or ""))
	if name == "" or name:find("[/\\]") then return nil end
	return name
end
function SaveManager.SetFolder(a, b)
	SaveManager.Folder = cleanFolder(managerArg(SaveManager, a, b))
	for _, W in ipairs(Mochi.Windows) do
		if not W.Destroyed and #W._drawers > 0 then Mochi._readOpen(W) end
	end
end
function SaveManager.SetIgnoreIndexes(a, b)
	for _, id in ipairs(listOf(managerArg(SaveManager, a, b))) do SaveManager.Ignore[id] = true end
end
function SaveManager.IgnoreThemeSettings()
	for _, id in ipairs(THEME_SETTINGS) do SaveManager.Ignore[id] = true end
end
local function packOption(obj)
	local t = obj.Type
	if t == "Toggle" or t == "Slider" or t == "Input" or t == "Segmented" or t == "Theme" then
		return { type = t, value = obj.Value }
	elseif t == "Dropdown" then
		if obj.Multi then
			local list = {}
			for _, k in ipairs(obj.Values) do
				if obj.Value[k] then list[#list + 1] = k end
			end
			for k, on in pairs(obj.Value) do
				if on and not table.find(list, k) then list[#list + 1] = k end
			end
			return { type = t, multi = true, value = list }
		end
		return { type = t, value = obj.Value }
	elseif t == "Keybind" then
		return { type = t, key = obj.Value, mode = obj.Mode }
	elseif t == "Colorpicker" then
		return { type = t, color = obj.Value:ToHex(), transparency = obj.Transparency }
	end
	return nil
end
local function unpackOption(obj, d)
	if type(d) ~= "table" or d.type ~= obj.Type then return end
	local t = d.type
	if t == "Keybind" then
		obj:SetValue(d.key, d.mode)
	elseif t == "Colorpicker" then
		obj:SetValueRGB(d.color, d.transparency)
	elseif t == "Dropdown" then
		local v = d.value
		if obj.Multi then
			v = type(v) == "table" and v or v ~= nil and { v } or {}
		elseif type(v) == "table" then
			v = v[1]
			if v == nil then return end
		end
		obj:SetValue(v)
	elseif d.value ~= nil then
		obj:SetValue(d.value)
	end
end
function SaveManager.Save(a, b)
	local name = cfgName(managerArg(SaveManager, a, b))
	if not name then return false, "Type a config name first." end
	if not X.writefile then return false, "This executor can't write files." end
	local data = { objects = {} }
	for id, obj in pairs(Mochi.Options) do
		if type(id) == "string" and not CONFIG_OWN[id] and not SaveManager.Ignore[id] then
			local d = packOption(obj)
			if d and id == "CompactSidebar" then
				for _, w in ipairs(Mochi.Windows) do
					if w._selfFold then d.value = false end
				end
			end
			if d then data.objects[id] = d end
		end
	end
	local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
	if not ok then
		for id, d in pairs(data.objects) do
			if not pcall(function() return HttpService:JSONEncode({ [id] = d }) end) then data.objects[id] = nil end
		end
		ok, json = pcall(function() return HttpService:JSONEncode(data) end)
	end
	if not ok then return false, "Couldn't encode the config." end
	if not fileWrite(cfgDir() .. "/" .. name .. ".json", json) then return false, "Couldn't write the file." end
	return true
end
function SaveManager.Load(a, b)
	local name = cfgName(managerArg(SaveManager, a, b))
	if not name then return false, "Pick a config first." end
	local raw = fileRead(cfgDir() .. "/" .. name .. ".json")
	if not raw or raw == "" then return false, "Couldn't find \"" .. name .. "\"." end
	local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
	if not ok or type(data) ~= "table" or type(data.objects) ~= "table" then return false, "That config file is broken." end
	for id, d in pairs(data.objects) do
		local obj = Mochi.Options[id]
		if obj and not CONFIG_OWN[id] and not SaveManager.Ignore[id] then
			local fine, err = pcall(unpackOption, obj, d)
			if not fine then warn("[Mochi] couldn't load " .. tostring(id) .. ": " .. tostring(err)) end
		end
	end
	for _, w in ipairs(Mochi.Windows) do
		if w._autoFold and not w.Destroyed then w._autoFold() end
	end
	return true
end
function SaveManager.Delete(a, b)
	local name = cfgName(managerArg(SaveManager, a, b))
	if name then fileDelete(cfgDir() .. "/" .. name .. ".json") end
end
function SaveManager.List()
	local out = {}
	if not X.listfiles then return out end
	local ok, files = pcall(X.listfiles, cfgDir())
	if not ok or type(files) ~= "table" then return out end
	for _, f in ipairs(files) do
		local n = tostring(f):gsub("\\", "/"):match("([^/]+)%.json$")
		if n then out[#out + 1] = n end
	end
	table.sort(out)
	return out
end
function SaveManager.GetAutoload()
	local n = trim(fileRead(cfgDir() .. "/autoload.txt") or "")
	return n ~= "" and n or nil
end
function SaveManager.SetAutoload(a, b)
	local name = cfgName(managerArg(SaveManager, a, b))
	if name then return fileWrite(cfgDir() .. "/autoload.txt", name) end
	fileDelete(cfgDir() .. "/autoload.txt")
	return true
end
function SaveManager.LoadAutoloadConfig()
	local name = SaveManager.GetAutoload()
	if not name then return false end
	local ok, err = SaveManager.Load(name)
	if ok then
		Mochi.Notify({ Title = "Config loaded", Content = "Autoloaded \"" .. name .. "\".", Type = "Success", Duration = 3 })
	else
		Mochi.Notify({ Title = "Autoload failed", Content = err, Type = "Error", Duration = 5 })
	end
	return ok
end
function SaveManager.BuildConfigSection(a, b)
	local tab = managerArg(SaveManager, a, b)
	local W = tab._W
	if not SaveManager.Folder then SaveManager.SetFolder(W._dir) end
	InterfaceManager._finish(W)
	local sec = tab:AddSection("Configuration")
	local nameIn = sec:AddInput("ConfigName", { Title = "Config name", Icon = "save", Placeholder = "my-config" })
	local list = sec:AddDropdown("ConfigList", { Title = "Config list", Icon = "folder", Values = SaveManager.List(), Default = 1 })
	local function refresh(select)
		local names = SaveManager.List()
		list:SetValues(names)
		if select ~= nil then
			list:SetValue(select)
		elseif not table.find(names, list.Value) then
			list:SetValue(names[1])
		end
	end
	local function say(title, content, kind)
		Mochi.Notify({ Title = title, Content = content, Type = kind, Duration = 3 })
	end
	sec:AddButton({
		Title = "Create config",
		Icon = "save",
		Style = "Primary",
		Callback = function()
			local name = cfgName(nameIn.Value)
			if not name then return say("Configs", "Type a config name first.", "Warning") end
			local ok, err = SaveManager.Save(name)
			if not ok then return say("Couldn't save", err, "Error") end
			refresh(name)
			say("Config saved", "Created \"" .. name .. "\".", "Success")
		end,
	})
	sec:AddButton({
		Title = "Load config",
		Icon = "folder",
		Callback = function()
			local name = list.Value
			if not name then return say("Configs", "Pick a config first.", "Warning") end
			local ok, err = SaveManager.Load(name)
			if not ok then return say("Couldn't load", err, "Error") end
			say("Config loaded", "Loaded \"" .. name .. "\".", "Success")
		end,
	})
	local autoload = nil
	local function autoText()
		local n = SaveManager.GetAutoload()
		return n and ("\"" .. n .. "\" loads when the hub starts.") or "No config loads automatically yet."
	end
	sec:AddButton({
		Title = "Delete config",
		Icon = "trash",
		Callback = function()
			local name = list.Value
			if not name then return say("Configs", "Pick a config first.", "Warning") end
			W:Dialog({
				Title = "Delete \"" .. name .. "\"?",
				Content = "This can't be undone.",
				Mood = "sad",
				Buttons = {
					{
						Title = "Delete",
						Style = "Danger",
						Callback = function()
							SaveManager.Delete(name)
							if SaveManager.GetAutoload() == name then
								SaveManager.SetAutoload(nil)
								autoload:SetDesc(autoText())
							end
							refresh()
							say("Config deleted", "Deleted \"" .. name .. "\".", "Error")
						end,
					},
					{ Title = "Keep it" },
				},
			})
		end,
	})
	sec:AddButton({
		Title = "Set as autoload",
		Icon = "check-circle",
		Callback = function()
			local name = list.Value
			if not name then return say("Configs", "Pick a config first.", "Warning") end
			if SaveManager.SetAutoload(name) == false then return say("Couldn't save", "Couldn't write the file.", "Error") end
			autoload:SetDesc(autoText())
		end,
	})
	autoload = sec:AddParagraph({ Title = "Autoload", Content = autoText(), Type = "Info" })
	return sec
end
Mochi._internal = {
	THEMES = THEMES, buildTheme = buildTheme, theme = function() return CUR end,
	paint = paint, resolve = resolve, invA = invA, onTheme = function(f) themeListeners[#themeListeners + 1] = f end,
	make = make, frame = frame, box = box, label = label, button = button, corner = corner, stroke = stroke,
	gradient = gradient, tw = tw, anim = anim, seq = seq, capture = capture, applyAlpha = applyAlpha, fadeTo = fadeTo,
	loopTween = loopTween, radialAlphas = radialAlphas, softShadow = softShadow, center = center,
	measure = measure, textBlock = textBlock, track = track, dragger = dragger, onHover = onHover,
	pressScale = pressScale, iconButton = iconButton, rise = rise, bob = bob, esc = esc,
	Icon = Icon, ICON_NAMES = ICON_NAMES, HAS = HAS, iconShapes = iconShapes,
	newMascot = newMascot, dropIn = dropIn, shadowIn = shadowIn,
	getGui = getGui, addScale = addScale, register = register, fire = fire, method = method, trim = trim,
	fileRead = fileRead, fileWrite = fileWrite, fileDelete = fileDelete, clip = clip,
	F_HEAD = F_HEAD, F_BODY = F_BODY, F_BODY_S = F_BODY_S, F_BODY_X = F_BODY_X,
	mix = mix, amix = amix, hex = hex, WHITE = WHITE, BLACK = BLACK,
}
log("loaded version " .. Mochi.Version)
return Mochi
