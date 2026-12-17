--[[
	Mochi UI for Roblox
	Ported from the web preview in "MOCHI UI/UI" (mochi.js and mochi.css).

	local Mochi = loadstring(game:HttpGet("<url>"))()
	Mochi:Notify({ Title = "Hi", Content = "Mochi is loaded", Type = "Success" })

	local Window = Mochi:CreateWindow({ Title = "Mochi Hub", SubTitle = "v1.0" })
	local Main = Window:AddTab({ Title = "Main", Icon = "home" })
	Main:AddToggle("AutoFarm", { Title = "Auto Farm", Icon = "zap" })

	The mochi-ui skill and the docs folder have the whole API. fresh-starter-ui.lua is the
	starter every hub is copied from.

	Everything is drawn with Frames, UICorner, UIStroke, UIGradient and TweenService.
]]

local Mochi = {
	Version = "1.2.1",
	Themes = { "Mochi", "Sakura", "Matcha", "Ube", "Hojicha", "Yuzu" },
	-- Colours for the theme cards in Settings (same as ThemePreviews in mochi.js)
	ThemePreviews = {
		Mochi = { bg = "#15111e", panel = "#1a1525", el = "#251f34", a1 = "#ff8fcf", a2 = "#a78bfa", text = "#f7f1ff" },
		Sakura = { bg = "#fff7fa", panel = "#ffeef5", el = "#ffffff", a1 = "#f0609f", a2 = "#f78fc0", text = "#3b2333" },
		Matcha = { bg = "#121813", panel = "#161e17", el = "#1f2a21", a1 = "#a6dd9c", a2 = "#e3f0a0", text = "#eef6ea" },
		Ube = { bg = "#170e25", panel = "#1c122d", el = "#281a43", a1 = "#d4b3ff", a2 = "#9b7bff", text = "#f3ecff" },
		Hojicha = { bg = "#1a1411", panel = "#1f1814", el = "#2a211b", a1 = "#f0b07c", a2 = "#f8d9a8", text = "#f8eee6" },
		Yuzu = { bg = "#fffbef", panel = "#fff4d8", el = "#ffffff", a1 = "#f5b324", a2 = "#ffd66b", text = "#3a2f12" },
	},
	Theme = "Mochi",
	Options = {},
	Windows = {},
	Unloaded = false,
	-- Multiplies every corner radius (1 = the original design). Pills and circles stay
	-- round. Set it before CreateWindow: Mochi.Roundness = 0.8
	Roundness = 0.55,
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")

-- Executor functions. Any of them can be missing, so everything checks first.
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

-- Lets every method work with both Mochi:Method{...} and Mochi.Method{...}
local function args(self, o, owner)
	if o == nil and type(self) == "table" and self ~= owner then return self end
	return o or {}
end

-- User callbacks run in their own thread with no pcall around them. Some executors'
-- pcall can't yield, and this way an error prints with a stack trace.
local function safeCall(f, ...)
	if type(f) == "function" then task.spawn(f, ...) end
end

------------------------------------------------------------------------
-- Themes (same tokens as mochi.css)
-- Colours with an alpha are { r, g, b, alpha } and become T.name plus T.nameA.
------------------------------------------------------------------------

local THEMES = {
	Mochi = {
		bg = "#15111e", panel = "#1a1525", el = "#1f1a2c", elTop = "#251f34", elHover = "#2a2339", elActive = "#342b48",
		input = "#120e1a", stroke = { 255, 255, 255, 0.06 }, strokeStrong = { 255, 255, 255, 0.11 }, hi = { 255, 255, 255, 0.05 },
		text = "#f7f1ff", sub = "#aca3c4", faint = "#6f6788",
		acc1 = "#ff8fcf", acc2 = "#a78bfa", onAcc = "#1a1029", knob = "#fff6fb", leaf = "#6ee7c8", glow = "#ff8fcf",
		inset = { 0, 0, 0, 0.3 }, shadow = { 8, 4, 20, 0.85 }, edge = { 0, 0, 0, 0.3 },
		ok = "#5fd3a0", warn = "#f5c15a", bad = "#ff6b86", info = "#8fb8ff",
	},
	Sakura = {
		bg = "#fff7fa", panel = "#ffeef5", el = "#ffffff", elTop = "#ffffff", elHover = "#fff5f9", elActive = "#ffe2ef",
		input = "#fff2f7", stroke = { 214, 90, 150, 0.12 }, strokeStrong = { 214, 90, 150, 0.22 }, hi = { 255, 255, 255, 0.9 },
		text = "#3b2333", sub = "#8a6578", faint = "#b996a9",
		acc1 = "#f0609f", acc2 = "#f78fc0", onAcc = "#ffffff", knob = "#ffffff", leaf = "#6fbf7f", glow = "#ff9fca",
		inset = { 150, 60, 100, 0.14 }, shadow = { 150, 50, 100, 0.5 }, edge = { 214, 90, 150, 0.08 },
		ok = "#1f9d6b", warn = "#c98a0b", bad = "#d6334f", info = "#3d74d6",
		light = true,
	},
	Matcha = {
		bg = "#121813", panel = "#161e17", el = "#1a231c", elTop = "#1f2a21", elHover = "#233026", elActive = "#2c3b2e",
		input = "#0d120e", stroke = { 210, 255, 210, 0.06 }, strokeStrong = { 210, 255, 210, 0.11 }, hi = { 230, 255, 230, 0.045 },
		text = "#eef6ea", sub = "#9db39a", faint = "#62775f",
		acc1 = "#a6dd9c", acc2 = "#e3f0a0", onAcc = "#13200f", knob = "#f7fbef", leaf = "#a6dd9c", glow = "#a6dd9c",
		inset = { 0, 0, 0, 0.3 }, shadow = { 0, 10, 0, 0.85 }, edge = { 0, 0, 0, 0.3 },
		ok = "#7fe0a8", warn = "#f0cf6a", bad = "#ff7d8f", info = "#9cc4ff",
		chip1 = "#5aa85e", chip2 = "#8fbf55",
	},
	Ube = {
		bg = "#170e25", panel = "#1c122d", el = "#22163a", elTop = "#281a43", elHover = "#2d1f4a", elActive = "#382757",
		input = "#120a1e", stroke = { 210, 180, 255, 0.07 }, strokeStrong = { 210, 180, 255, 0.13 }, hi = { 230, 210, 255, 0.05 },
		text = "#f3ecff", sub = "#b3a3cf", faint = "#776992",
		acc1 = "#d4b3ff", acc2 = "#9b7bff", onAcc = "#170b28", knob = "#f8f2ff", leaf = "#d4b3ff", glow = "#9b7bff",
		inset = { 0, 0, 0, 0.3 }, shadow = { 10, 0, 30, 0.85 }, edge = { 0, 0, 0, 0.3 },
		ok = "#6fe0b0", warn = "#f5c76a", bad = "#ff7b96", info = "#9fbfff",
		chip1 = "#b088ff", chip2 = "#7c5cff",
	},
	Hojicha = {
		bg = "#1a1411", panel = "#1f1814", el = "#241c17", elTop = "#2a211b", elHover = "#2e241e", elActive = "#3a2e25",
		input = "#130e0b", stroke = { 255, 220, 190, 0.06 }, strokeStrong = { 255, 220, 190, 0.11 }, hi = { 255, 235, 215, 0.05 },
		text = "#f8eee6", sub = "#bba796", faint = "#7d6b5e",
		acc1 = "#f0b07c", acc2 = "#f8d9a8", onAcc = "#2a1a0f", knob = "#fff7ee", leaf = "#9bc48a", glow = "#f0b07c",
		inset = { 0, 0, 0, 0.3 }, shadow = { 15, 5, 0, 0.85 }, edge = { 0, 0, 0, 0.3 },
		ok = "#8fd6a0", warn = "#f5c86a", bad = "#ff8a80", info = "#a5c3ff",
		chip1 = "#c97d48", chip2 = "#dba066",
	},
	Yuzu = {
		bg = "#fffbef", panel = "#fff4d8", el = "#ffffff", elTop = "#ffffff", elHover = "#fffaeb", elActive = "#ffeec0",
		input = "#fff8e6", stroke = { 200, 150, 30, 0.15 }, strokeStrong = { 200, 150, 30, 0.27 }, hi = { 255, 255, 255, 0.9 },
		text = "#3a2f12", sub = "#85744a", faint = "#b5a67c",
		acc1 = "#f5b324", acc2 = "#ffd66b", onAcc = "#3a2a00", knob = "#ffffff", leaf = "#8cc46a", glow = "#ffd66b",
		inset = { 150, 110, 0, 0.14 }, shadow = { 150, 110, 0, 0.45 }, edge = { 200, 150, 30, 0.1 },
		ok = "#1f9d6b", warn = "#b87700", bad = "#d6334f", info = "#3d74d6",
		chip1 = "#e3960c", chip2 = "#f2b52e",
		light = true,
	},
}

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

local function hex(s)
	s = s:gsub("#", "")
	return Color3.fromRGB(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16))
end

-- Same as CSS color-mix(in srgb, a p, b) for solid colours
local function mix(a, p, b)
	return b:Lerp(a, p)
end

-- color-mix of two see-through colours. Returns the colour and its opacity.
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
			T[k] = Color3.fromRGB(v[1], v[2], v[3])
			T[k .. "A"] = v[4]
		end
	end
	-- The active tab chip: a deeper gradient on some themes so a white icon stays readable
	T.chip1 = T.chip1 or T.acc1
	T.chip2 = T.chip2 or T.acc2
	-- Overlay behind dialogs. Sakura and Yuzu wash it with the accent instead of darkening.
	if T.light then
		T.overlay, T.overlayA = amix(T.acc1, 1, 0.14, WHITE, 0.55)
	else
		T.overlay, T.overlayA = hex("#0a0612"), 0.5
	end
	return T
end

local CUR = buildTheme("Mochi") -- the theme in use

------------------------------------------------------------------------
-- Live theme. Themed properties are "painted" with a token: a key of the theme
-- table ("acc1") or a function(T) that returns the value. SetTheme repaints them all.
-- Rule: any themed colour change (hover too) goes through paint, so the registry
-- always knows the current token.
------------------------------------------------------------------------

-- Strong keys on purpose. With weak keys Roblox could collect the Lua handle of an
-- element that's still on screen, which dropped it from here, so it kept the old
-- theme's colours after SetTheme. Destroyed elements (no parent) get dropped instead,
-- by prunePainted and by SetTheme.
local painted = {}
local paintedCount = 0
local fonted = {} -- text elements for SetFont (see Fonts below)
local function prunePainted()
	for o in pairs(painted) do
		if o.Parent == nil then painted[o] = nil end
	end
	paintedCount = 0
	for _ in pairs(painted) do paintedCount = paintedCount + 1 end
	-- Notifications and dropdown lists make labels all the time: drop the gone ones here
	-- too, or they'd stay in fonted until the next SetFont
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

-- 1 - alpha, as a token when alpha is one
local function invA(a)
	if a == nil then return 0 end
	if type(a) == "number" then return 1 - a end
	return function(T) return 1 - resolve(a, T) end
end

local OUT = Enum.EasingDirection.Out
local INOUT = Enum.EasingDirection.InOut
local QUART = Enum.EasingStyle.Quart -- close to the preview's --ease curve
local BACK = Enum.EasingStyle.Back -- close to --spring and --soft
local SINE = Enum.EasingStyle.Sine
local LINEAR = Enum.EasingStyle.Linear

-- Hover, press and fade tweens reuse a few TweenInfos, so each is built once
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

local function tw(o, t, props, style, dir, delay)
	if not t or t <= 0 then
		for k, v in pairs(props) do o[k] = v end
		return nil
	end
	local tween = TweenService:Create(o, tweenInfo(t, style or QUART, dir or OUT, delay or 0), props)
	tween:Play()
	return tween
end

local function paint(o, prop, v, t, style)
	local entry = painted[o]
	if isToken(v) then
		if not entry then
			entry = {}
			painted[o] = entry
			paintedCount = paintedCount + 1
			-- Notifications, popups and dialogs come and go: tidy up now and then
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
	end
	return o
end

local THEME_TWEEN = TweenInfo.new(0.35, SINE, OUT) -- html.is-theming: 0.35s colour transition

function Mochi.SetTheme(self, name)
	if name == nil and type(self) == "string" then name = self end
	if not THEMES[name] then
		warn("[Mochi] SetTheme: no theme called " .. tostring(name))
		return
	end
	local changed = name ~= Mochi.Theme
	Mochi.Theme = name
	CUR = buildTheme(name)
	prunePainted()
	for o, props in pairs(painted) do
		local goal, n = {}, 0
		local live = changed
		for prop, token in pairs(props) do
			local v = resolve(token)
			local kind = typeof(v)
			if live and (kind == "Color3" or kind == "number") then
				goal[prop] = v
				n = n + 1
			else
				o[prop] = v -- gradients can't tween; CSS can't transition them either
			end
		end
		if n > 0 then TweenService:Create(o, THEME_TWEEN, goal):Play() end
	end
	for _, f in ipairs(themeListeners) do safeCall(f, name) end
end

------------------------------------------------------------------------
-- Fonts. A font set is a heading font plus three body weights: s for descriptions,
-- b for labels, x for small caps and values. Sizes in the code are the design's CSS
-- ones; headK and bodyK scale them, because fonts render at different widths in
-- Roblox. They're set so a line of text is about as wide in every set, so layouts
-- still fit. headEnum and bodyEnum are the legacy fonts measure() sizes text with.
-- Mochi.SetFont switches sets live.
------------------------------------------------------------------------

local FW = Enum.FontWeight
local FONT_SETS = {
	Builder = { -- Builder Sans, Roblox's own UI font
		head = { "BuilderSans", FW.Bold }, s = { "BuilderSans", FW.Regular }, b = { "BuilderSans", FW.Medium }, x = { "BuilderSans", FW.Bold },
		headK = 1.13, bodyK = 1.2, headEnum = "BuilderSansBold", bodyEnum = "BuilderSansMedium",
	},
	Gotham = {
		head = { "GothamSSm", FW.Bold }, s = { "GothamSSm", FW.Regular }, b = { "GothamSSm", FW.Medium }, x = { "GothamSSm", FW.Bold },
		headK = 0.98, bodyK = 1.05, headEnum = "GothamBold", bodyEnum = "GothamMedium",
	},
	Mochi = { -- Montserrat, the default
		head = { "Montserrat", FW.Bold }, s = { "Montserrat", FW.Medium }, b = { "Montserrat", FW.SemiBold }, x = { "Montserrat", FW.Bold },
		headK = 0.98, bodyK = 1.05, headEnum = "GothamBold", bodyEnum = "GothamMedium",
	},
	Ubuntu = {
		head = { "Ubuntu", FW.Bold }, s = { "Ubuntu", FW.Regular }, b = { "Ubuntu", FW.Medium }, x = { "Ubuntu", FW.Bold },
		headK = 1.02, bodyK = 1.09, headEnum = "Ubuntu", bodyEnum = "Ubuntu",
	},
	Roboto = {
		head = { "Roboto", FW.Bold }, s = { "Roboto", FW.Regular }, b = { "Roboto", FW.Medium }, x = { "Roboto", FW.Bold },
		headK = 1.09, bodyK = 1.16, headEnum = "Roboto", bodyEnum = "Roboto",
	},
	Classic = { -- the original: Fredoka One headings, Nunito body
		head = { "FredokaOne", FW.Regular }, s = { "Nunito", FW.SemiBold }, b = { "Nunito", FW.Bold }, x = { "Nunito", FW.ExtraBold },
		headK = 1.06, bodyK = 1.3, headEnum = "FredokaOne", bodyEnum = "Nunito",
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

-- Every text element and its role ("head", "s", "b" or "x") and design size, so
-- SetFont can restyle it. Strong keys for the same reason as painted (below);
-- destroyed ones are dropped when the font changes and by prunePainted.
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

------------------------------------------------------------------------
-- Small helpers
------------------------------------------------------------------------

local C = Vector2.new(0.5, 0.5)
local FULL = UDim.new(1, 0)
local LEFT = Enum.TextXAlignment.Left
local TOP = Enum.TextYAlignment.Top

-- Connections that get dropped when the GUI goes away
local conns = {}
local function track(c)
	conns[#conns + 1] = c
	return c
end

local function make(class, props)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	local parent = nil
	for k, v in pairs(props) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	if props.FontFace and (class == "TextLabel" or class == "TextButton" or class == "TextBox") then
		local r = fontRole(props.FontFace)
		if r then fonted[o] = { r, o.TextSize / (r == "head" and HEAD_K or BODY_K) } end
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

-- A filled frame. color and alpha can be tokens.
local function box(parent, color, props, alpha)
	props = props or {}
	props.BackgroundTransparency = 0
	local f = frame(parent, props)
	paint(f, "BackgroundColor3", color)
	if alpha ~= nil then paint(f, "BackgroundTransparency", invA(alpha)) end
	return f
end

-- A design (CSS) size in the current font set's pixels
local function textSize(font, size)
	if font == F_HEAD then return size * HEAD_K end
	return size * BODY_K
end

-- TextColor3 can be a token (default "text")
local function label(parent, props)
	local color = props.TextColor3 or "text"
	props.TextColor3 = nil
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	if props.FontFace == nil then props.FontFace = F_BODY end
	props.TextSize = textSize(props.FontFace, props.TextSize or 14)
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

-- A number radius is scaled by Mochi.Roundness, unless it makes a pill: a radius of at
-- least half the frame's fixed height or width stays as it is. UDim radii (FULL,
-- UDim.new(0.5, 0), icon and mascot shapes) are never scaled.
local function corner(o, r)
	local u = r
	if typeof(r) ~= "UDim" then
		r = r or 0
		local k = Mochi.Roundness or 1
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

-- color and alpha can be tokens: stroke(f, "strokeStrong", "strokeStrongA")
local function stroke(o, color, alpha, thickness)
	local s = make("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = o,
	})
	paint(s, "Color", color)
	paint(s, "Transparency", invA(alpha or 1))
	return s
end

-- linear-gradient(135deg, a, b) is Rotation 45 here. a and b can be tokens.
local function gradient(o, a, b, rot)
	local g = make("UIGradient", { Rotation = rot or 45, Parent = o })
	paint(g, "Color", function(T) return ColorSequence.new(resolve(a, T), resolve(b, T)) end)
	return g
end

-- Runs fn(eased 0..1) every frame for dur seconds. Only for short one-off fades of
-- small things: per-frame property changes lag on slow devices.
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

-- Keyframes: a list of { time, props, style, dir } played one after another.
-- A new sequence with the same key on the same object cancels the old one.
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

-- Fading a group: remember every transparency under root, then scale them by alpha
local function capture(root, includeRoot)
	local list = {}
	local function add(o)
		if o:IsA("GuiObject") then
			list[#list + 1] = { o, "BackgroundTransparency", o.BackgroundTransparency }
			if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
				list[#list + 1] = { o, "TextTransparency", o.TextTransparency }
			elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
				list[#list + 1] = { o, "ImageTransparency", o.ImageTransparency }
			end
		elseif o:IsA("UIStroke") then
			list[#list + 1] = { o, "Transparency", o.Transparency }
		end
	end
	if includeRoot ~= false then add(root) end
	for _, d in ipairs(root:GetDescendants()) do add(d) end
	return list
end

local function applyAlpha(list, a)
	for _, e in ipairs(list) do
		if e[3] < 1 then e[1][e[2]] = 1 - (1 - e[3]) * a end
	end
end

-- Tweens a captured group to alpha a over t seconds. The engine runs one tween per
-- object, so nothing runs in Lua each frame. Icons and mascots are dozens of frames
-- each, and setting all of them from Lua every frame is what made fades stutter.
-- A newer fade on the same group cancels the older one.
local function fadeTo(list, a, t, style, delay)
	local goals = {}
	for _, e in ipairs(list) do
		if e[3] < 1 then
			local g = goals[e[1]]
			if not g then
				g = {}
				goals[e[1]] = g
			end
			g[e[2]] = 1 - (1 - e[3]) * a
		end
	end
	for o, g in pairs(goals) do
		if o.Parent then tw(o, t, g, style or QUART, OUT, delay) end
	end
end

-- A tween that plays back and forth forever (ease-in-out), run by the engine
local function loopTween(o, half, props)
	local t = TweenService:Create(o, TweenInfo.new(half, SINE, INOUT, -1, true), props)
	t:Play()
	return t
end

-- Per-ring opacities so a stack of growing circles fades linearly from maxA to 0
local function radialAlphas(n, maxA)
	local O = {}
	for j = 1, n do O[j] = maxA * (1 - (j - 0.5) / n) end
	O[n + 1] = 0
	local a = {}
	for j = 1, n do a[j] = 1 - (1 - O[j]) / (1 - O[j + 1]) end
	return a
end

-- The design's soft shadow (CSS box-shadow) as stacked rounded frames. Put it in the
-- holder before the card so it draws underneath. color is a token (default the
-- theme's shadow colour, whose own alpha is multiplied in).
-- grow and layers give the spread (grow * layers / 2 px each side) and alpha the
-- strength per layer, as before. The frames are 3px steps whose alphas make a linear
-- fade from the card edge out, so it reads as one soft shadow instead of a few
-- darker rings.
local function softShadow(parent, radius, grow, offY, alpha, layers, color)
	layers = layers or 4
	local spread = grow * layers / 2
	local n = math.max(4, math.ceil(spread / 3))
	local step = spread * 2 / n
	-- the old shadow's darkest point, now right at the card edge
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

-- Text size in pixels. Uses the sync GetTextSize with the matching legacy font, so
-- building never yields. Nunito's legacy enum is the regular weight, so bold text is
-- measured a bit wider (and wrapped a bit narrower) to stay safe.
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
	-- Notification texts change all the time (counts, names): start over now and then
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
	local real = textSize(font, size) -- the size the label really uses
	local ok, v = pcall(function()
		return TextService:GetTextSize(text, math.ceil(real), enum, Vector2.new(width / k, 10000))
	end)
	if not ok then v = Vector2.new(#text * real * 0.6, real * 1.3) end
	v = Vector2.new(math.ceil(v.X * k), v.Y)
	measureCache[key] = v
	return v
end

-- Mochi:SetFont("Builder") switches every text element to another font set live
-- (Mochi.Fonts lists them). Sizes set from measure() when an element was built keep
-- the old font's widths until the hub is run again; the windows save the choice.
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

-- Number of lines and a height for wrapped text. lh is the TextLabel.LineHeight used.
local function textBlock(text, font, size, width, lh)
	local single = measure("Ag", font, size).Y
	local b = measure(text, font, size, width)
	local lines = math.max(1, math.floor(b.Y / single + 0.5))
	return lines, math.ceil(lines * single * (lh or 1)) + 2, b.X
end

------------------------------------------------------------------------
-- Files
------------------------------------------------------------------------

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
		-- Make every missing folder on the way ("A/B/c.json" makes A, then A/B)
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

local function clip(text)
	if not X.setclipboard then return false end
	return (pcall(X.setclipboard, text))
end

------------------------------------------------------------------------
-- Shapes. Icons and the mascot are drawn from Frames.
-- Coordinates are in "units" (24 for icons, 64x58 for the mascot) and turn into
-- Scale positions, so a shape follows its holder's size.
--   line  x1 y1 x2 y2 width     rounded line (stroke segment)
--   edge  x1 y1 x2 y2           1px line that softens the steps of a fill
--   dot   cx cy rx ry           filled oval
--   ring  cx cy r width         circle outline
--   rect  x y w h radius rot    filled rounded rect ("full" radius = pill)
--   box   x y w h radius width  rounded rect outline
--   span  x y w h               plain filled strip (fills are built from these)
-- color and alpha can be theme tokens.
------------------------------------------------------------------------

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

------------------------------------------------------------------------
-- Icons: the preview's Lucide SVG markup, turned into shapes when first used.
-- Stroked paths become short rounded segments. Filled paths become horizontal strips
-- with a 1px edge line, since Frames can't draw a filled polygon.
------------------------------------------------------------------------

-- $F is the preview's F constant: fill="currentColor" stroke="none"
local ICONS = {
	home = [[<path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><path d="M9 22V12h6v10"/>]],
	user = [[<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>]],
	users = [[<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>]],
	sword = [[<path d="M14.5 17.5 3 6V3h3l11.5 11.5"/><path d="m13 19 6-6"/><path d="m16 16 4 4"/><path d="m19 21 2-2"/>]],
	eye = [[<path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/>]],
	["map-pin"] = [[<path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/>]],
	settings = [[<path d="M20 7h-9"/><path d="M14 17H5"/><circle cx="17" cy="17" r="3"/><circle cx="7" cy="7" r="3"/>]],
	minus = [[<path d="M5 12h14"/>]],
	square = [[<rect width="13" height="13" x="5.5" y="5.5" rx="2.5"/>]],
	x = [[<path d="M18 6 6 18"/><path d="m6 6 12 12"/>]],
	["chevron-right"] = [[<path d="m9 18 6-6-6-6"/>]],
	["chevron-down"] = [[<path d="m6 9 6 6 6-6"/>]],
	check = [[<path d="M20 6 9 17l-5-5"/>]],
	circle = [[<circle cx="12" cy="12" r="8"/>]],
	search = [[<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>]],
	["panel-left"] = [[<rect width="18" height="18" x="3" y="3" rx="3"/><path d="M9 3v18"/>]],
	lock = [[<rect width="16" height="11" x="4" y="11" rx="2.5"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>]],
	info = [[<circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/>]],
	["check-circle"] = [[<circle cx="12" cy="12" r="10"/><path d="m9 12 2 2 4-4"/>]],
	alert = [[<path d="m21.7 18-8-14a2 2 0 0 0-3.4 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.7-3Z"/><path d="M12 9v4"/><path d="M12 17h.01"/>]],
	["x-circle"] = [[<circle cx="12" cy="12" r="10"/><path d="m15 9-6 6"/><path d="m9 9 6 6"/>]],
	coins = [[<circle cx="8" cy="8" r="6"/><path d="M18.09 10.37A6 6 0 1 1 10.34 18"/><path d="M7 6h1v4"/>]],
	star = [[<path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/>]],
	clock = [[<circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/>]],
	zap = [[<path d="M13 2 3 14h9l-1 8 10-12h-9l1-8z"/>]],
	palette = [[<circle cx="13.5" cy="6.5" r="1"/><circle cx="17.5" cy="10.5" r="1"/><circle cx="8.5" cy="7.5" r="1"/><circle cx="6.5" cy="12.5" r="1"/><path d="M12 2C6.5 2 2 6.5 2 12s4.5 10 10 10c.93 0 1.65-.75 1.65-1.69 0-.44-.18-.84-.44-1.13-.29-.29-.44-.65-.44-1.13a1.64 1.64 0 0 1 1.67-1.67h2c3.05 0 5.56-2.5 5.56-5.55C21.96 6.01 17.46 2 12 2z"/>]],
	save = [[<path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z"/><path d="M17 21v-8H7v8"/><path d="M7 3v5h8"/>]],
	target = [[<circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="6"/><circle cx="12" cy="12" r="2"/>]],
	gift = [[<rect x="3" y="8" width="18" height="4" rx="1"/><path d="M12 8v13"/><path d="M19 12v7a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-7"/><path d="M7.5 8a2.5 2.5 0 0 1 0-5C11 3 12 8 12 8s1-5 4.5-5a2.5 2.5 0 0 1 0 5"/>]],
	wind = [[<path d="M17.7 7.7a2.5 2.5 0 1 1 1.8 4.3H2"/><path d="M9.6 4.6A2 2 0 1 1 11 8H2"/><path d="M12.6 19.4A2 2 0 1 0 14 16H2"/>]],
	["arrow-up"] = [[<path d="m5 12 7-7 7 7"/><path d="M12 19V5"/>]],
	ghost = [[<path d="M9 10h.01"/><path d="M15 10h.01"/><path d="M12 2a8 8 0 0 0-8 8v12l3-3 2.5 2.5L12 19l2.5 2.5L17 19l3 3V10a8 8 0 0 0-8-8z"/>]],
	plane = [[<path d="M17.8 19.2 16 11l3.5-3.5C21 6 21.5 4 21 3c-1-.5-3 0-4.5 1.5L13 8 4.8 6.2c-.5-.1-.9.1-1.1.5l-.3.5c-.2.5-.1 1 .3 1.3L9 12l-2 3H4l-1 1 3 2 2 3 1-1v-3l3-2 3.5 5.3c.3.4.8.5 1.3.3l.5-.2c.4-.3.6-.7.5-1.2z"/>]],
	pointer = [[<path d="m9 9 5 12 1.8-5.2L21 14Z"/><path d="M7.2 2.2 8 5.1"/><path d="m5.1 8-2.9-.8"/><path d="M14 4.1 12 6"/><path d="m6 12-1.9 2"/>]],
	refresh = [[<path d="M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8"/><path d="M21 3v5h-5"/><path d="M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16"/><path d="M8 16H3v5"/>]],
	trash = [[<path d="M3 6h18"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6"/><path d="M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>]],
	folder = [[<path d="M4 20h16a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.93a2 2 0 0 1-1.66-.9l-.82-1.2A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13c0 1.1.9 2 2 2Z"/>]],
	message = [[<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>]],
	sparkles = [[<path d="m12 3-1.9 5.8a2 2 0 0 1-1.3 1.3L3 12l5.8 1.9a2 2 0 0 1 1.3 1.3L12 21l1.9-5.8a2 2 0 0 1 1.3-1.3L21 12l-5.8-1.9a2 2 0 0 1-1.3-1.3Z"/>]],
	layers = [[<path d="m12 2 10 5-10 5L2 7z"/><path d="m2 17 10 5 10-5"/><path d="m2 12 10 5 10-5"/>]],
	mountain = [[<path d="m8 3 4 8 5-5 5 15H2L8 3z"/>]],
	flag = [[<path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><path d="M4 22v-7"/>]],
	keyboard = [[<rect width="20" height="16" x="2" y="4" rx="2"/><path d="M6 8h.01"/><path d="M10 8h.01"/><path d="M14 8h.01"/><path d="M18 8h.01"/><path d="M7 16h10"/>]],
	contrast = [[<circle cx="12" cy="12" r="10"/><path d="M12 18a6 6 0 0 0 0-12v12z"/>]],
	scroll = [[<path d="M8 21h12a2 2 0 0 0 2-2v-2H10v2a2 2 0 1 1-4 0V5a2 2 0 1 0-4 0v3h4"/><path d="M19 17V5a2 2 0 0 0-2-2H4"/>]],
	activity = [[<path d="M22 12h-4l-3 9L9 3l-3 9H2"/>]],
	gauge = [[<path d="m12 14 4-4"/><path d="M3.34 19a10 10 0 1 1 17.32 0"/>]],
	hourglass = [[<path d="M5 22h14"/><path d="M5 2h14"/><path d="M17 22v-4.17a2 2 0 0 0-.59-1.42L12 12l-4.41 4.41A2 2 0 0 0 7 17.83V22"/><path d="M7 2v4.17a2 2 0 0 0 .59 1.42L12 12l4.41-4.41A2 2 0 0 0 17 6.17V2"/>]],
	key = [[<circle cx="7.5" cy="15.5" r="5.5"/><path d="m21 2-9.6 9.6"/><path d="m15.5 7.5 3 3L22 7l-3-3"/>]],
	bell = [[<path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/>]],
	type = [[<path d="M4 7V4h16v3"/><path d="M9 20h6"/><path d="M12 4v16"/>]],
}

-- Filled versions for active states. Icons without one fall back to the outline.
local ICONS_FILL = {
	home = [[<path $F d="M11.4 2.47a1 1 0 0 1 1.2 0l8.6 6.7A2 2 0 0 1 22 10.75V20a2 2 0 0 1-2 2h-5v-7a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v7H4a2 2 0 0 1-2-2v-9.25a2 2 0 0 1 .77-1.58z"/>]],
	user = [[<circle $F cx="12" cy="7" r="4.6"/><path $F d="M4 21.5a1 1 0 0 1-1-1V19a5.5 5.5 0 0 1 5.5-5.5h7A5.5 5.5 0 0 1 21 19v1.5a1 1 0 0 1-1 1z"/>]],
	sword = [[<path $F d="M2.5 2.5h4.6L18.4 13.8l-4.6 4.6L2.5 7.1z"/><path d="m12.5 19.5 7-7"/><path d="m16 16 4 4"/><path d="m19 21 2-2"/>]],
	eye = [[<path $F fill-rule="evenodd" d="M12 4.5C5.6 4.5 2.2 10.6 1.6 11.6a.9.9 0 0 0 0 .8c.6 1 4 7.1 10.4 7.1s9.8-6.1 10.4-7.1a.9.9 0 0 0 0-.8C21.8 10.6 18.4 4.5 12 4.5zm0 4.3a3.2 3.2 0 1 0 0 6.4 3.2 3.2 0 1 0 0-6.4z"/>]],
	["map-pin"] = [[<path $F fill-rule="evenodd" d="M12 1.5A8.5 8.5 0 0 0 3.5 10c0 6.4 7.6 12.1 7.9 12.3a1 1 0 0 0 1.2 0c.3-.2 7.9-5.9 7.9-12.3A8.5 8.5 0 0 0 12 1.5zm0 5.5a3 3 0 1 0 0 6 3 3 0 1 0 0-6z"/>]],
	settings = [[<path d="M20 7h-9"/><path d="M14 17H5"/><circle $F cx="17" cy="17" r="3.6"/><circle $F cx="7" cy="7" r="3.6"/>]],
	circle = [[<circle $F cx="12" cy="12" r="8.5"/>]],
	zap = [[<path fill="currentColor" d="M13 2 3 14h9l-1 8 10-12h-9l1-8z"/>]],
	flag = [[<path fill="currentColor" d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><path d="M4 22v-7"/>]],
	ghost = [[<path $F fill-rule="evenodd" d="M12 2a8 8 0 0 0-8 8v11.3a.7.7 0 0 0 1.2.5L7 20l2.2 2.2a.7.7 0 0 0 1 0L12 20.4l1.8 1.8a.7.7 0 0 0 1 0L17 20l1.8 1.8a.7.7 0 0 0 1.2-.5V10a8 8 0 0 0-8-8zM9 8.5a1.5 1.5 0 1 0 0 3 1.5 1.5 0 0 0 0-3zm6 0a1.5 1.5 0 1 0 0 3 1.5 1.5 0 0 0 0-3z"/>]],
	["arrow-up"] = [[<path $F d="M12 3.5a1 1 0 0 1 .7.3l7 7a1 1 0 0 1-.7 1.7H15V20a1 1 0 0 1-1 1h-4a1 1 0 0 1-1-1v-7.5H5a1 1 0 0 1-.7-1.7l7-7a1 1 0 0 1 .7-.3z"/>]],
	sparkles = [[<path fill="currentColor" d="m12 3-1.9 5.8a2 2 0 0 1-1.3 1.3L3 12l5.8 1.9a2 2 0 0 1 1.3 1.3L12 21l1.9-5.8a2 2 0 0 1 1.3-1.3L21 12l-5.8-1.9a2 2 0 0 1-1.3-1.3Z"/>]],
	contrast = [[<path $F fill-rule="evenodd" d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm0 4a6 6 0 0 0 0 12z"/>]],
	["panel-left"] = [[<path $F fill-rule="evenodd" d="M6 3h12a3 3 0 0 1 3 3v12a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3V6a3 3 0 0 1 3-3zm4.5 2v14H18a1 1 0 0 0 1-1V6a1 1 0 0 0-1-1z"/>]],
	bell = [[<path fill="currentColor" d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/>]],
	save = [[<path $F fill-rule="evenodd" d="M5 3h11.2a1 1 0 0 1 .7.3l3.8 3.8a1 1 0 0 1 .3.7V19a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zm3 1.5v3.5h6.5V4.5zm-.5 9V19.5h9v-6z"/>]],
	star = [[<path fill="currentColor" d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/>]],
	lock = [[<rect fill="currentColor" width="16" height="11" x="4" y="11" rx="2.5"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>]],
	gift = [[<rect fill="currentColor" x="3" y="8" width="18" height="4" rx="1"/><path fill="currentColor" d="M5 12h14v7a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2z"/><path d="M7.5 8a2.5 2.5 0 0 1 0-5C11 3 12 8 12 8s1-5 4.5-5a2.5 2.5 0 0 1 0 5"/>]],
	["check-circle"] = [[<path $F fill-rule="evenodd" d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm4.7 7.7a1 1 0 0 0-1.4-1.4L11 12.6l-1.3-1.3a1 1 0 0 0-1.4 1.4l2 2a1 1 0 0 0 1.4 0z"/>]],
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

-- SVG elliptical arc (endpoint form) as points, using the spec's centre conversion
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
	-- land exactly on the end point
	add(x2, y2)
end

-- Path "d" string to a list of subpaths { pts = { {x, y}, ... }, closed = bool }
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
		if cmd ~= up then ox, oy = x, y end -- lower case = relative
		if up == "M" then
			local nx = num() + ox
			local ny = num() + oy
			x, y = nx, ny
			cur = { pts = { { x, y } } }
			subs[#subs + 1] = cur
			sx, sy = x, y
			-- more pairs after a moveto are linetos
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

-- Scanline fill: horizontal strips between edge crossings, merged downwards while
-- they line up. evenodd follows fill-rule, otherwise nonzero.
local FILL_ROW = 0.6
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

-- SVG markup to shapes. sw is the stroke width (the preview uses 2.1).
local function svgShapes(src, sw)
	src = src:gsub("%$F", 'fill="currentColor" stroke="none"')
	local out = {}
	local function put(s) out[#out + 1] = s end
	for tag, attrs in src:gmatch("<(%a+)(.-)/>") do
		local a = {}
		for k, v in attrs:gmatch('([%w%-]+)="([^"]*)"') do a[k] = v end
		local function n(k) return tonumber(a[k]) or 0 end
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

local iconCache = {}
local function iconShapes(name, filled, sw)
	sw = sw or 2.1
	local key = (filled and "F|" or "O|") .. name .. "|" .. sw
	local hit = iconCache[key]
	if hit then return hit end
	local src = ICONS[name]
	if filled then src = ICONS_FILL[name] or src end
	if not src then src = filled and ICONS_FILL.circle or ICONS.circle end
	local ok, shapes = pcall(svgShapes, src, sw)
	if not ok then
		warn("[Mochi] icon " .. tostring(name) .. " didn't build: " .. tostring(shapes))
		shapes = { { "ring", 12, 12, 8, sw } }
	end
	iconCache[key] = shapes
	return shapes
end

-- Icon(parent, name, size, color, opts) -> { Frame, SetColor(c, t), SetAlpha(a, t) }
-- opts: Fill = true for the filled twin, Stroke = width (default 2.1), Alpha
local function Icon(parent, name, size, color, opts)
	opts = opts or {}
	local f = frame(parent, { Size = UDim2.fromOffset(size, size) })
	local parts = draw(f, { 0, 0, 24, 24 }, size / 24, iconShapes(name, opts.Fill, opts.Stroke), color or "text", opts.Alpha or 1)
	local I = { Frame = f }
	function I.SetColor(c, t)
		for _, p in ipairs(parts) do paint(p[1], p[2], c, t) end
	end
	function I.SetAlpha(a, t)
		for _, p in ipairs(parts) do paint(p[1], p[3], invA(a), t) end
	end
	return I
end

local function center(o, x, y)
	o.AnchorPoint = C
	o.Position = UDim2.new(x or 0.5, 0, y or 0.5, 0)
	return o
end

------------------------------------------------------------------------
-- The mascot (same shapes as the preview's SVG, viewBox 64x58).
------------------------------------------------------------------------

local BOX = { 0, 0, 64, 58 }
local EYE = hex("#2b1b2b")
local MOUTH_FILL = hex("#7a2b4a")
local BLUSH = hex("#ff8fbf")
local DROP = hex("#8fd0ff")

local function isAlive(o)
	return o.Parent ~= nil and o:FindFirstAncestorWhichIsA("LayerCollector") ~= nil
end

local function newMascot(parent, w, mood)
	local h = math.floor(w * 58 / 64 + 0.5)
	local px = w / 64
	local M = { looking = false, talking = false, mood = nil }
	local root = frame(parent, { Size = UDim2.fromOffset(w, h) })
	-- Body is anchored at the bottom so squash and stretch keep the feet planted
	local body = frame(root, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(1, 1) })
	M.Root, M.Body = root, body

	draw(body, BOX, px, { { "line", 32.5, 11, 39.5, 4.5, 5.5 } }, "leaf")
	-- A tall rounded base (52x37 pill) with one circle on top for the dome. Outline
	-- first (a little bigger), then the fill on top, so the shapes read as one.
	-- Light themes outline in the accent at 40%, dark ones in black at 12%.
	local function bodyShapes(e)
		return {
			{ "rect", 6 - e, 18 - e, 52 + e * 2, 37 + e * 2, "full" },
			{ "dot", 32, 33.25, 21.25 + e, 21.25 + e },
		}
	end
	local e = (CUR.light and 1.6 or 1) / 2
	draw(body, BOX, px, bodyShapes(e),
		function(T) return T.light and T.acc1 or BLACK end,
		function(T) return T.light and 0.4 or 0.12 end)
	draw(body, BOX, px, bodyShapes(0), "knob")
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
			-- D-shaped open smile: a pill plus a square-cornered top half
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
		else -- sad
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

	-- mascotPop: squash, stretch, settle
	function M.Pop()
		seq(body, {
			{ 0.15, { Size = UDim2.fromScale(1.2, 0.82), Position = UDim2.fromScale(0.5, 1) } },
			{ 0.15, { Size = UDim2.fromScale(0.94, 1.08), Position = UDim2.new(0.5, 0, 1, -4) } },
			{ 0.2, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 1) } },
		}, "pop")
	end
	-- Mouth moves while talking: an engine tween back and forth every 0.16s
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

	-- Blink every 4.6s (normal face only). A timer plus two short tweens, nothing per frame.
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

-- The "drop" keyframes: falls in, squashes, bounces, settles
local function dropIn(M, delay)
	local list = capture(M.Root)
	applyAlpha(list, 0)
	local b = M.Body
	b.Size = UDim2.fromScale(0.9, 1.1)
	b.Position = UDim2.new(0.5, 0, 1, -160)
	task.delay(delay or 0, function()
		fadeTo(list, 1, 0.45)
		seq(b, {
			{ 0.45, { Size = UDim2.fromScale(1.25, 0.72), Position = UDim2.fromScale(0.5, 1) }, QUART, OUT },
			{ 0.2, { Size = UDim2.fromScale(0.92, 1.08), Position = UDim2.new(0.5, 0, 1, -14) }, QUART, OUT },
			{ 0.2, { Size = UDim2.fromScale(1.05, 0.95), Position = UDim2.fromScale(0.5, 1) }, QUART, OUT },
			{ 0.15, { Size = UDim2.fromScale(1, 1) }, QUART, OUT },
		}, "pop")
	end)
end

-- shadowIn keyframes: the UIScale pops 0.3 > 1.2 > 1 while the shadow fades in
local function shadowIn(scale, shadow, delay)
	local baseT = shadow.BackgroundTransparency
	scale.Scale = 0.3
	shadow.BackgroundTransparency = 1
	task.delay(delay or 0, function()
		tw(shadow, 0.45, { BackgroundTransparency = baseT })
		seq(scale, { { 0.45, { Scale = 1.2 }, QUART, OUT }, { 0.55, { Scale = 1 }, QUART, OUT } }, "pop")
	end)
end

------------------------------------------------------------------------
-- The ScreenGui and screen scale
------------------------------------------------------------------------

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
local scales = {} -- { UIScale, fit(viewSize) -> number or nil }

-- Sizes in this file are the design's, made at 1080p. On any screen:
--   * taller than 1080: scale up with the height, so it keeps the same proportions
--   * smaller (phones, emulators): shrink only as much as needed to fit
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

-- Gives o a UIScale that follows the screen. fit(viewSize) returns the biggest scale
-- that still fits on screen, for example function(vs) return (vs.X - 32) / 320 end.
local function addScale(o, fit)
	local u = make("UIScale", { Parent = o })
	scales[#scales + 1] = { u, fit }
	u.Scale = scaleFor(fit)
	return u
end

local function cleanup()
	Mochi.Unloaded = true
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	conns = {}
	-- The windows are gone with the GUI: mark them destroyed and run their OnUnload
	local wins = Mochi.Windows
	for i = #wins, 1, -1 do
		local w = table.remove(wins, i)
		if w._unloaded then w._unloaded() end
	end
end

-- The one ScreenGui every Mochi window and notification lives in.
-- Running the script again replaces the old one.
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
	-- If a newer copy (or anything else) removes the GUI, stop everything this copy runs
	local g = Gui
	track(g.AncestryChanged:Connect(function()
		if not g.Parent then cleanup() end
	end))
	return Gui
end

------------------------------------------------------------------------
-- Notifications (mochi.js Mochi.Notify, mochi.css .mn)
------------------------------------------------------------------------

local MOODS = { info = "normal", success = "happy", warning = "worried", error = "sad" }
local TYPE_COLOR = { info = "acc1", success = "ok", warning = "warn", error = "bad" }
local NW = 320 -- .mn-stack width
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
		tw(n.holder, 0.35, { Position = UDim2.new(0, 0, 1, -y) }, QUART)
		y = y + n.h + 8
	end
end

-- Mochi:Notify({ Title, Content, SubContent, Duration = 5, Type = "Info", Image })
-- Type is Info, Success, Warning or Error and picks the colour and the mochi's mood.
-- Image replaces the mochi with a picture: an image id ("rbxassetid://..."), a GuiObject
-- (parented into the square and sized to fill it), or a function(square) that draws into
-- the square itself. With an image the square is 46 px instead of 38.
-- Duration 0 keeps it up until closed. Returns { Close = function }.
function Mochi.Notify(self, o)
	o = args(self, o, Mochi)
	local title = tostring(o.Title or "Mochi Hub")
	local content = o.Content ~= nil and tostring(o.Content) or ""
	local subc = o.SubContent ~= nil and tostring(o.SubContent) or ""
	local dur = tonumber(o.Duration) or 5
	local kind = string.lower(tostring(o.Type or "Info"))
	if not MOODS[kind] then kind = "info" end
	local acc = TYPE_COLOR[kind]
	local stack = notifLayer()
	local image = o.Image
	if not (type(image) == "string" or type(image) == "function" or (typeof(image) == "Instance" and image:IsA("GuiObject"))) then image = nil end
	local FACE = image and 46 or 38

	-- Layout: padding 12 10 15 12, face 38 (46 with an image), gap 10, body, gap 10, close 24
	local bodyX = 12 + FACE + 10
	local bodyW = NW - bodyX - 10 - 24 - 10
	local _, titleH = textBlock(title, F_HEAD, 14.5, bodyW, 1)
	local y = 13
	local titleY = y
	y = y + titleH
	local contentY, contentH, subY, subH = 0, 0, 0, 0
	if content ~= "" then
		_, contentH = textBlock(content, F_BODY, 12.5, bodyW, 1.15)
		contentY = y + 2
		y = contentY + contentH
	end
	if subc ~= "" then
		_, subH = textBlock(subc, F_BODY_S, 12, bodyW, 1.15)
		subY = y + 1
		y = subY + subH
	end
	local H = math.max(y, 12 + FACE) + 15

	local n = { h = H, y = 0 }
	local holder = frame(stack, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, NW * 1.1, 1, 0), Size = UDim2.fromOffset(NW, H) })
	n.holder = holder
	softShadow(holder, 17, 6, 10, 0.07, 4)
	local card = box(holder, "bg", { Size = UDim2.fromScale(1, 1) })
	center(card)
	corner(card, 17)
	stroke(card, "strokeStrong", "strokeStrongA", 1)
	local cardScale = make("UIScale", { Scale = 0.9, Parent = card })

	local face = box(card, acc, { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(FACE, FACE) }, 0.16)
	corner(face, 12)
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
		local m = newMascot(face, 28, MOODS[kind])
		center(m.Root)
	end

	label(card, {
		Position = UDim2.fromOffset(bodyX, titleY),
		Size = UDim2.fromOffset(bodyW, titleH),
		Text = title,
		FontFace = F_HEAD,
		TextSize = 14.5,
		TextXAlignment = LEFT,
		TextYAlignment = TOP,
		TextWrapped = true,
	})
	if content ~= "" then
		label(card, {
			Position = UDim2.fromOffset(bodyX, contentY),
			Size = UDim2.fromOffset(bodyW, contentH),
			Text = content,
			TextSize = 12.5,
			TextXAlignment = LEFT,
			TextYAlignment = TOP,
			TextWrapped = true,
			LineHeight = 1.15,
		})
	end
	if subc ~= "" then
		label(card, {
			Position = UDim2.fromOffset(bodyX, subY),
			Size = UDim2.fromOffset(bodyW, subH),
			Text = subc,
			FontFace = F_BODY_S,
			TextSize = 12,
			TextColor3 = "sub",
			TextXAlignment = LEFT,
			TextYAlignment = TOP,
			TextWrapped = true,
			LineHeight = 1.15,
		})
	end

	-- Close button: faint X, el-hover background on hover
	local xb = button(card, { Position = UDim2.fromOffset(NW - 10 - 24, 12), Size = UDim2.fromOffset(24, 24) })
	paint(xb, "BackgroundColor3", "elHover")
	corner(xb, 8)
	local xi = Icon(xb, "x", 13, "faint")
	center(xi.Frame)
	xb.MouseEnter:Connect(function()
		xb.BackgroundTransparency = 0
		xi.SetColor("text", 0.15)
	end)
	xb.MouseLeave:Connect(function()
		xb.BackgroundTransparency = 1
		xi.SetColor("faint", 0.15)
	end)

	-- Timer bar along the bottom. Inset from the rounded corners because Frames can't
	-- clip to them (at 1px up, the 17px corner leaves about 9px each side).
	local barN, barTween = nil, nil
	if dur > 0 then
		local track_ = box(card, acc, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 9, 1, -1), Size = UDim2.new(1, -18, 0, 3) }, 0.15)
		corner(track_, 2)
		barN = box(track_, acc, { Size = UDim2.fromScale(1, 1) })
		corner(barN, 2)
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
		closed = true
		token = token + 1
		for i, v in ipairs(notifs) do
			if v == n then
				table.remove(notifs, i)
				break
			end
		end
		if barTween then barTween:Pause() end
		fadeTo(capture(holder), 0, 0.3)
		tw(holder, 0.5, { Position = UDim2.new(0, NW * 1.1, 1, -n.y) }, QUART)
		tw(cardScale, 0.5, { Scale = 0.9 }, QUART)
		layoutNotifs()
		task.delay(0.5, function() holder:Destroy() end)
	end
	n.close = close
	xb.Activated:Connect(close)

	-- Hovering pauses the timer (.mn.is-paused)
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

	-- Enter: slides in from the right with a little overshoot and fades in
	local list = capture(holder)
	applyAlpha(list, 0)
	notifs[#notifs + 1] = n
	layoutNotifs()
	tw(holder, 0.55, { Position = UDim2.new(0, 0, 1, 0) }, BACK)
	tw(cardScale, 0.55, { Scale = 1 }, BACK)
	fadeTo(list, 1, 0.3)
	if #notifs > NOTIF_MAX then notifs[1].close() end
	run()
	return { Close = close }
end

------------------------------------------------------------------------
-- Input helpers
------------------------------------------------------------------------

local UserInputService = game:GetService("UserInputService")
local MB1 = Enum.UserInputType.MouseButton1
local TOUCH = Enum.UserInputType.Touch
local MOVE = Enum.UserInputType.MouseMovement

local function v2(p)
	return Vector2.new(p.X, p.Y)
end

-- Drag on a handle, with the mouse or a finger. onStart(input) can return false to
-- ignore a press. onMove(delta) gets the movement since the press, onEnd(delta) runs
-- on release.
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
				if onMove then onMove(last) end
			end
		end)
		endConn = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				moveConn:Disconnect()
				endConn:Disconnect()
				if onEnd then onEnd(last) end
			end
		end)
	end)
end

-- Where a press is, in the same coordinates as AbsolutePosition. The mouse location
-- is in screen pixels; a touch position leaves out the top bar inset. Screen pixels
-- become AbsolutePosition by adding the ScreenGui's own AbsolutePosition: (0, 0) when
-- it covers the top bar, but on some executors (Trigon on MuMu) it's (0, -58), and
-- assuming 0 there put every tap 58px too low, so dropdown items near the bottom of
-- the list closed the list instead of being picked.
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

-- Shrinks target a little while btn is held (CSS :active scale)
local function pressScale(btn, target, down)
	local sc = make("UIScale", { Parent = target or btn })
	local function up()
		tw(sc, 0.25, { Scale = 1 }, BACK)
	end
	btn.MouseButton1Down:Connect(function()
		tw(sc, 0.1, { Scale = down or 0.96 })
	end)
	btn.MouseButton1Up:Connect(up)
	btn.MouseLeave:Connect(up)
	return sc
end

-- Square icon button (.mw-icon-btn, .mw-ctrls button): sub-coloured icon, el-hover
-- background and text-coloured icon on hover, 0.92 while pressed.
-- hover = { bg = token, a = alpha, fg = token } changes the hover look.
local function iconButton(parent, name, size, iconSize, radius, hover)
	hover = hover or {}
	local b = button(parent, { Size = UDim2.fromOffset(size, size) })
	paint(b, "BackgroundColor3", hover.bg or "elHover")
	corner(b, radius or 9)
	local ic = Icon(b, name, iconSize or 15, "sub")
	center(ic.Frame)
	onHover(b, function()
		tw(b, 0.15, { BackgroundTransparency = 1 - (hover.a or 1) })
		ic.SetColor(hover.fg or "text", 0.15)
	end, function()
		tw(b, 0.15, { BackgroundTransparency = 1 })
		ic.SetColor("sub", 0.15)
	end)
	pressScale(b, b, 0.92)
	return b, ic
end

-- Text for RichText labels
local function esc(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

-- rise keyframes: fade in and slide up dist px (default 8)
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

-- A gentle sway (rotate -3 to 3 degrees and back), run by the engine. It used to
-- squash and lift the body by about 1.5px, but Roblox snaps sizes and positions to
-- whole pixels, so that only moved a couple of times a second and looked like a few
-- fps. Rotation isn't snapped, so this stays smooth.
local function bob(M, period)
	M.Body.Rotation = -3
	return loopTween(M.Body, period / 2, { Rotation = 3 })
end

------------------------------------------------------------------------
-- Elements: option registry, the shared row and sections (mochi.js containerAPI)
------------------------------------------------------------------------

-- obj.M(x) and obj:M(x) both work
local function method(obj, f)
	return function(a, ...)
		if a == obj then return f(...) end
		return f(a, ...)
	end
end

local function trim(s)
	return (string.match(s, "^%s*(.-)%s*$"))
end

-- string.upper only knows a to z. upperText also capitalizes accented Latin (Vietnamese,
-- Indonesian, European languages) and Cyrillic, so translated labels in capitals don't come
-- out half lowercase. Scripts without capitals (Chinese, Thai) pass through unchanged.
local function upperText(s)
	s = tostring(s or "")
	if not s:find("[\128-\255]") then return string.upper(s) end
	-- utf8.codes errors on bytes that aren't valid UTF-8; such text gets plain string.upper
	-- instead of breaking the element that shows it
	local ok, result = pcall(function()
		local out = {}
		for _, c in utf8.codes(s) do
			if (c >= 0x61 and c <= 0x7A) or (c >= 0xE0 and c <= 0xFE and c ~= 0xF7) or (c >= 0x430 and c <= 0x44F) then
				c = c - 0x20
			elseif c >= 0x450 and c <= 0x45F then
				c = c - 0x50
			elseif c % 2 == 1 and ((c >= 0x100 and c <= 0x137) or (c >= 0x14A and c <= 0x177) or (c >= 0x1EA0 and c <= 0x1EF9)) then
				c = c - 1
			elseif c == 0x1A1 or c == 0x1B0 then -- ơ ư
				c = c - 1
			end
			out[#out + 1] = utf8.char(c)
		end
		return table.concat(out)
	end)
	return ok and result or string.upper(s)
end

-- Runs the element's Callback and every OnChanged function with its value
local function fire(obj)
	safeCall(obj.Callback, obj.Value)
	for _, f in ipairs(obj._cbs) do safeCall(f, obj.Value) end
end

-- Gives an element its Id and OnChanged and puts it in Mochi.Options[id].
-- OnChanged(fn) runs fn once right away with the current value, like Fluent.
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

-- Greyscale of a colour, for locked rows (CSS filter: grayscale(1))
local function grey(c)
	local l = c.R * 0.299 + c.G * 0.587 + c.B * 0.114
	return Color3.new(l, l, l)
end

local function elBg(top)
	return function(T) return ColorSequence.new(T[top], T.el) end
end

-- Title pill (.el-badge). lock = true gives the warning-coloured lock badge.
local function rowBadge(parent, text, lock, order)
	text = upperText(text)
	local tw0 = measure(text, F_BODY_X, 9.5).X
	local w = tw0 + 14 + (lock and 13 or 0)
	local b = box(parent, lock and "warn" or WHITE, { Size = UDim2.fromOffset(w, 15), LayoutOrder = order }, lock and 0.18 or nil)
	corner(b, 8)
	if not lock then gradient(b, "acc1", "acc2") end
	local x = 7
	if lock then
		local ic = Icon(b, "lock", 10, "warn", { Stroke = 2.8 })
		ic.Frame.AnchorPoint = Vector2.new(0, 0.5)
		ic.Frame.Position = UDim2.new(0, 7, 0.5, 0)
		x = 20
	end
	label(b, {
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.new(0, tw0 + 2, 1, 0),
		Text = text,
		FontFace = F_BODY_X,
		TextSize = 9.5,
		TextColor3 = lock and "warn" or "onAcc",
		TextXAlignment = LEFT,
	})
	return b
end

-- The shared row (.el) every element is built on:
--   [icon chip] [title + badges / description] [controls]
-- opts: Click (shrinks when pressed, OnClick runs), Hover (default true), OnHover(on),
-- Top (align to the top), DescGap, IndexDesc = false (search skips the description).
-- Elements put their controls in R.Right(w, h) and call R.Finish() at the end.
local function buildRow(W, ctx, o, kind, opts)
	opts = opts or {}
	local R = {
		Title = tostring(o.Title or ""),
		Description = o.Description and tostring(o.Description) or "",
		Kind = kind,
		Border = { "stroke", "strokeA" },
		BorderHover = { "strokeStrong", "strokeStrongA" },
	}
	local locked = o.Locked
	if locked ~= nil and locked ~= false then
		locked = type(locked) == "string" and locked or true
	else
		locked = nil
	end
	R.Locked = locked

	-- The slot is what the list lays out. The card sits inside so it can shake and shrink.
	local slot = frame(ctx.holder, { Name = kind, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ctx.next() })

	local card = button(slot, { Name = "Card", Size = UDim2.new(1, 0, 0, 56), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 0, BackgroundColor3 = WHITE })
	local bg = make("UIGradient", { Rotation = 90, Parent = card })
	paint(bg, "Color", elBg("elTop"))
	corner(card, 15)
	local cs = stroke(card, R.Border[1], R.Border[2], 1)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 14),
		Parent = card,
	})
	-- The card stacks the main line and an optional second line (the slider track),
	-- 12px apart. The main line holds the chip, the text and the controls.
	local valign = opts.Top and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Center
	make("UIListLayout", { Padding = UDim.new(0, 12), VerticalAlignment = valign, SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })
	local line = frame(card, { Name = "Line", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 })
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = valign,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = line,
	})
	R._slot, R._card, R._bg, R._stroke = slot, card, bg, cs
	function R.Below(h)
		return frame(card, { Name = "Below", Size = UDim2.new(1, 0, 0, h), LayoutOrder = 2 })
	end

	-- Icon chip (.el-ic): 34px, acc-soft background, 17px accent icon. The filled twin
	-- is made the first time style 2 turns on. Paragraphs pass a smaller chip in their
	-- callout colour (opts.ChipSize, ChipRadius, ChipColor, ChipAlpha).
	local iconCut = 0
	local chip, icOut, icFill, popScale = nil, nil, nil, nil
	if o.Icon then
		local cz = opts.ChipSize or 34
		iconCut = cz + 12
		chip = box(line, opts.ChipColor or "acc1", { Name = "Icon", Size = UDim2.fromOffset(cz, cz), LayoutOrder = 1 }, opts.ChipAlpha or 0.15)
		corner(chip, opts.ChipRadius or 11)
		icOut = Icon(chip, o.Icon, 17, opts.ChipColor or "acc1")
		center(icOut.Frame)
	end

	-- Text column: title row (title and badges) and the wrapping description
	local text = frame(line, { Name = "Text", Size = UDim2.new(1, -iconCut, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
	make("UIListLayout", { Padding = UDim.new(0, opts.DescGap or 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = text })
	local titleRow = frame(text, { Size = UDim2.new(1, 0, 0, 17), LayoutOrder = 1, Visible = R.Title ~= "" })
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = titleRow,
	})
	local titleL = label(titleRow, {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = R.Title,
		FontFace = F_BODY_X,
		TextSize = 13.5,
		TextXAlignment = LEFT,
		LayoutOrder = 1,
	})
	if o.Badge then rowBadge(titleRow, tostring(o.Badge), false, 2) end
	if locked then rowBadge(titleRow, locked == true and "Locked" or locked, true, 3) end
	local descL = label(text, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = R.Description,
		FontFace = F_BODY_S,
		TextSize = 12,
		TextColor3 = "sub",
		TextXAlignment = LEFT,
		TextYAlignment = TOP,
		TextWrapped = true,
		LineHeight = 1.15,
		LayoutOrder = 2,
		Visible = R.Description ~= "",
	})
	R._titleL, R._descL, R._chip, R._icon = titleL, descL, chip, icOut

	-- Controls on the right. A locked row dims them to 35%, so they go in a CanvasGroup.
	local right, rightCut = nil, 0
	function R.Right(w, h)
		if not right then
			right = make(locked and "CanvasGroup" or "Frame", { Name = "Controls", BackgroundTransparency = 1, LayoutOrder = 3, Parent = line })
		end
		right.Size = UDim2.fromOffset(w, h)
		rightCut = w > 0 and (w + 12) or 0
		text.Size = UDim2.new(1, -(iconCut + rightCut), 0, 0)
		return right
	end

	-- Border colour for the current state (normal, hover, flash)
	local hovered, flashing = false, false
	local function paintBorder(t)
		if flashing then return end
		local b = hovered and R.BorderHover or R.Border
		paint(cs, "Color", b[1], t)
		paint(cs, "Transparency", invA(b[2]), t)
	end
	R.PaintBorder = paintBorder
	if opts.Hover ~= false then
		onHover(card, function()
			hovered = true
			paint(bg, "Color", elBg("elHover"))
			paintBorder(0.2)
			if opts.OnHover then opts.OnHover(true) end
		end, function()
			hovered = false
			paint(bg, "Color", elBg("elTop"))
			paintBorder(0.2)
			if opts.OnHover then opts.OnHover(false) end
		end)
	end
	if opts.Click then
		card.Activated:Connect(function()
			if opts.OnClick then opts.OnClick() end
		end)
	end

	-- Search jump: accent border for 55% of 1.6s, then eases back
	local flashTok = 0
	function R.Flash()
		flashTok = flashTok + 1
		local my = flashTok
		flashing = true
		paint(cs, "Color", "acc1")
		paint(cs, "Transparency", 0)
		task.delay(0.88, function()
			if my ~= flashTok then return end
			flashing = false
			paintBorder(0.72)
		end)
	end

	-- Style 2 (on toggles and Primary buttons): accent chip at 24%, filled accent icon,
	-- tilted -6deg
	function R.SetStyle2(on, animate)
		if not chip or locked then return end
		local t = animate and 0.25 or 0
		paint(chip, "BackgroundTransparency", on and 0.76 or 0.85, t)
		tw(chip, animate and 0.3 or 0, { Rotation = on and -6 or 0 })
		if on then
			if not icFill then
				icFill = Icon(chip, o.Icon, 17, "acc1", { Fill = true })
				center(icFill.Frame)
				popScale = make("UIScale", { Parent = icFill.Frame })
			end
			icOut.Frame.Visible = false
			icFill.Frame.Visible = true
		else
			icOut.Frame.Visible = true
			if icFill then icFill.Frame.Visible = false end
		end
	end

	-- Shared text API
	local entry = nil
	R.SetTitle = function(t)
		R.Title = tostring(t or "")
		titleL.Text = R.Title
		titleRow.Visible = R.Title ~= ""
		if entry then entry.title = R.Title end
	end
	R.SetDesc = function(d)
		R.Description = tostring(d or "")
		descL.Text = R.Description
		descL.Visible = R.Description ~= ""
		if entry and opts.IndexDesc ~= false then entry.desc = R.Description end
	end

	-- Search index entry
	if R.Title ~= "" then
		entry = { title = R.Title, desc = opts.IndexDesc == false and "" or R.Description, type = kind, R = R, icon = o.Icon, tab = ctx.tab, section = ctx.section }
		W._index[#W._index + 1] = entry
	end

	-- Locked: grey chip at 60%, dimmed controls, and a click shakes the row and warns
	function R.Finish()
		if not locked then return end
		if chip then
			paint(chip, "BackgroundColor3", function(T) return grey(T.acc1) end)
			paint(chip, "BackgroundTransparency", 1 - 0.15 * 0.6)
			icOut.SetColor(function(T) return grey(T.acc1) end)
			icOut.SetAlpha(0.6)
		end
		if right then right.GroupTransparency = 0.65 end
		local catcher = button(slot, { Name = "Locked", Size = UDim2.fromScale(1, 1) })
		catcher.Activated:Connect(function()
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
		end)
	end
	return R
end

-- Section header (.mw-section): gradient diamond, Fredoka title, fading line.
-- first = it's the first thing on the page (4px on top instead of 20).
local function sectionHeader(page, title, first, order)
	-- The list already puts 7px between items: 20px above (4 when first), 9 below
	local top = first and 4 or 13
	local h = frame(page, { Name = "Section", Size = UDim2.new(1, 0, 0, top + 17 + 2), LayoutOrder = order })
	local d = box(h, WHITE, { AnchorPoint = C, Position = UDim2.fromOffset(8, top + 8.5), Size = UDim2.fromOffset(8, 8), Rotation = 45 })
	corner(d, 3)
	gradient(d, "acc1", "acc2")
	local w = measure(title, F_HEAD, 13.5).X
	label(h, {
		Position = UDim2.fromOffset(21, top),
		Size = UDim2.fromOffset(w + 2, 17),
		Text = title,
		FontFace = F_HEAD,
		TextSize = 13.5,
		TextColor3 = "sub",
		TextXAlignment = LEFT,
	})
	local x = 21 + w + 9
	local line = box(h, "strokeStrong", { Position = UDim2.fromOffset(x, top + 8), Size = UDim2.new(1, -(x + 4), 0, 1) }, "strokeStrongA")
	make("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = line })
	return h
end

-- SetTitle and SetDesc on an element object, from its row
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

-- Paragraph types: colour token and icon
local PARA = {
	info = { "info", "info" },
	success = { "ok", "check-circle" },
	warning = { "warn", "alert" },
	error = { "bad", "x-circle" },
}

local TG_BLUSH = hex("#ff86b8") -- toggle knob cheeks

local SL_BLUSH = hex("#ff9fc8") -- slider knob cheeks
local MODES_KB = { Toggle = true, Hold = true, Always = true }

-- Key name for keybinds: "F", "LeftShift" (Enum.KeyCode names). nil for none.
local function keyName(v)
	if v == nil then return nil end
	if typeof(v) == "EnumItem" then return v.Name end
	v = tostring(v)
	if v == "" or v == "None" then return nil end
	return v
end

-- Border for a text field. Focus and hover only make it a little stronger: no accent
-- colour and no glow ring.
local function strongBorder(T) return 1 - math.min(T.strokeStrongA * 2, 1) end
local function fieldRing(o)
	return stroke(o, "strokeStrong", "strokeStrongA", 1)
end

local function fieldFocus(s, _, on)
	paint(s, "Transparency", on and strongBorder or invA("strokeStrongA"), 0.15)
end

-- Checkerboard under see-through colours (.checker): white with #d9d3e3 squares,
-- 4px each. w and h are the area's size.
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

-- Colour picker presets (same as the preview)
local CP_PRESETS = { "#ff8fcf", "#a78bfa", "#6ee7c8", "#8fb8ff", "#fbbf6a", "#ff6b86", "#ffffff", "#2b2236" }

-- "#ff8fcf", "ff8fcf" or a Color3 to a Color3 (nil if it isn't one)
local function toColor(v)
	if typeof(v) == "Color3" then return v end
	if type(v) ~= "string" then return nil end
	local h = string.match(v, "^#?(%x%x%x%x%x%x)$")
	if not h then return nil end
	return hex(h)
end

-- A Default for a list of values: the value itself when the list has it, otherwise a
-- number counts from 1 in the list. Lists of numbers ({ 1, 5, 10 }) keep working.
local function listDefault(values, def)
	if def == nil then return nil end
	if table.find(values, def) then return def end
	if type(def) == "number" then return values[def] end
	return def
end

-- Multi dropdown values: a list { "A", "B" } or a set { A = true } to a set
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

-- Puts the element methods on owner (a tab or a section). Elements go in holder.
local function containerAPI(owner, W, holder, tab, section)
	local n = 0
	local ctx = {
		holder = holder,
		tab = tab,
		section = section,
		next = function()
			n = n + 1
			return n
		end,
		count = function() return n end,
	}
	owner._ctx = ctx

	-- Tab:AddParagraph({ Title, Content, Type, Icon }). Type (Info, Success, Warning,
	-- Error) tints the row and picks the icon. Content can have "\n" line breaks.
	owner.AddParagraph = method(owner, function(o)
		o = o or {}
		local kind = o.Type and string.lower(tostring(o.Type)) or nil
		local p = kind and PARA[kind]
		local c = kind and (p and p[1] or "info") or nil
		local R = buildRow(W, ctx, { Title = o.Title, Icon = o.Icon or (p and p[2]), Description = o.Content }, "Paragraph", {
			Hover = false,
			Top = true,
			DescGap = 3,
			IndexDesc = false,
			ChipSize = c and 30,
			ChipRadius = c and 10,
			ChipColor = c,
			ChipAlpha = c and 0.18,
		})
		if c then
			-- color-mix(c 9%, el) background, c at 28% border
			paint(R._bg, "Color", function(T)
				local m = mix(T[c], 0.09, T.el)
				return ColorSequence.new(m, m)
			end)
			R.Border = { c, 0.28 }
			R.PaintBorder()
		else
			-- el at 55%
			R._card.BackgroundTransparency = 0.45
			paint(R._bg, "Color", function(T) return ColorSequence.new(T.el, T.el) end)
		end
		R.Finish()
		return textApi(R)
	end)

	-- Tab:AddButton({ Title, Description, Icon, Callback, Style = "Primary" or "Accent", Badge, Locked })
	-- Accent fills the whole row with the theme's accent gradient, for the one button on a
	-- page that has to stand out.
	owner.AddButton = method(owner, function(o)
		o = o or {}
		local primary = o.Style == "Primary"
		local accent = o.Style == "Accent" and not o.Locked
		local chev = nil
		local R = buildRow(W, ctx, o, "Button", {
			Click = true,
			OnClick = function() safeCall(o.Callback) end,
			-- The chevron turns accent and nudges 3px right. An accent row has its own hover
			-- (below), since the row's hover tint would cover the gradient.
			Hover = not accent,
			OnHover = function(on)
				if not chev then return end
				tw(chev.Frame, 0.3, { Position = UDim2.fromOffset(on and 3 or 0, 0) }, BACK)
				if not primary then chev.SetColor(on and "acc1" or "faint", 0.2) end
			end,
		})
		chev = Icon(R.Right(16, 16), "chevron-right", 16, accent and "onAcc" or primary and "acc1" or "faint")
		if accent then
			local card, bg = R._card, R._bg
			bg.Rotation = 0
			paint(bg, "Color", function(T) return ColorSequence.new(T.acc1, T.acc2) end)
			R.Border = { "acc1", 1 }
			R.PaintBorder()
			paint(R._titleL, "TextColor3", "onAcc")
			paint(R._descL, "TextColor3", "onAcc")
			R._descL.TextTransparency = 0.22
			if R._chip then
				paint(R._chip, "BackgroundColor3", "onAcc")
				R._chip.BackgroundTransparency = 0.86
				R._icon.SetColor("onAcc")
			end
			-- On hover the gradient slides toward the second accent, the border follows it,
			-- and the chevron nudges right
			onHover(card, function()
				tw(bg, 0.35, { Offset = Vector2.new(-0.3, 0) })
				paint(R._stroke, "Color", "acc2", 0.2)
				tw(chev.Frame, 0.3, { Position = UDim2.fromOffset(3, 0) }, BACK)
			end, function()
				tw(bg, 0.35, { Offset = Vector2.new(0, 0) })
				paint(R._stroke, "Color", "acc1", 0.2)
				tw(chev.Frame, 0.3, { Position = UDim2.fromOffset(0, 0) }, BACK)
			end)
		elseif primary then
			-- Style 2 chip, accent border at 32% that goes full on hover
			R.Border = { "acc1", 0.32 }
			R.BorderHover = { "acc1", 1 }
			R.PaintBorder()
			R.SetStyle2(true, false)
		end
		R.Finish()
		return textApi(R)
	end)

	-- Tab:AddToggle(id, { Title, Description, Icon, Default, Callback, Badge, Locked })
	-- The knob is a tiny mochi: asleep when off, awake and blushing when on.
	owner.AddToggle = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local obj = nil
		local R = buildRow(W, ctx, o, "Toggle", {
			Click = true,
			OnClick = function() obj.SetValue(not obj.Value) end,
		})
		local hold = R.Right(48, 28)
		-- Track: 48x28 with its 1px border (the stroke sits outside the frame)
		local trk = box(hold, "input", { Position = UDim2.fromOffset(1, 1), Size = UDim2.fromOffset(46, 26) })
		corner(trk, 13)
		local ts = stroke(trk, "strokeStrong", "strokeStrongA", 1)
		local onBg = box(trk, WHITE, { Size = UDim2.fromScale(1, 1) })
		onBg.BackgroundTransparency = 1
		corner(onBg, FULL)
		gradient(onBg, "acc1", "acc2")

		-- Knob: 22px, 2px in from the edge. The body squashes for the squish keyframes,
		-- so the face is placed in fractions of it.
		local kn = frame(trk, { Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(22, 22) })
		local ksh = box(kn, BLACK, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0.5, 2), Size = UDim2.new(1, 2, 1, 2) }, 0.16)
		corner(ksh, UDim.new(0.5, 0))
		local body = box(kn, "knob", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
		corner(body, UDim.new(0.5, 0))
		local function part(color, x, y, w, h)
			local f = box(body, color, { Position = UDim2.fromScale(x / 22, y / 22), Size = UDim2.fromOffset(w, h) })
			corner(f, UDim.new(0.5, 0))
			return f
		end
		local blushL = part(TG_BLUSH, 1.5, 12, 4.5, 2.4)
		local blushR = part(TG_BLUSH, 16, 12, 4.5, 2.4)
		local eyeL = part(EYE, 5, 9, 4, 1.6)
		local eyeR = part(EYE, 13, 9, 4, 1.6)

		local function look(on, animate)
			local t = animate and 0.3 or 0
			tw(onBg, t, { BackgroundTransparency = on and 0 or 1 })
			paint(ts, "Transparency", on and 1 or invA("strokeStrongA"), t)
			tw(kn, animate and 0.3 or 0, { Position = UDim2.fromOffset(on and 22 or 2, 2) })
			-- Eyes open from sleepy lines; the blush shows
			local et = animate and 0.2 or 0
			local ey, ew, eh = on and 7.5 or 9, on and 3.6 or 4, on and 4 or 1.6
			tw(eyeL, et, { Position = UDim2.fromScale(5 / 22, ey / 22), Size = UDim2.fromOffset(ew, eh) })
			tw(eyeR, et, { Position = UDim2.fromScale((17 - ew) / 22, ey / 22), Size = UDim2.fromOffset(ew, eh) })
			tw(blushL, animate and 0.25 or 0, { BackgroundTransparency = on and 0.05 or 1 })
			tw(blushR, animate and 0.25 or 0, { BackgroundTransparency = on and 0.05 or 1 })
			-- The knob just slides: no squash, no overshoot, nothing changes size
			R.SetStyle2(on, animate)
		end

		obj = register(id, textApi(R, { Type = "Toggle", Value = o.Default == true, Callback = o.Callback }))
		obj.SetValue = method(obj, function(v, silent)
			obj.Value = v and true or false
			look(obj.Value, true)
			if not silent then fire(obj) end
		end)
		look(obj.Value, false)
		R.Finish()
		return obj
	end)

	-- Tab:AddBanner({ Title, Content, Mood, Buttons = { { Title, Icon, Callback } } })
	owner.AddBanner = method(owner, function(o)
		o = o or {}
		-- The height comes from the text (min 118), set by fit() below. Roblox's automatic
		-- size can't be used here: the circles and the glow hang past the bottom edge, and
		-- an automatic height keeps growing to include them.
		local slot = frame(holder, { Name = "Banner", Size = UDim2.new(1, 0, 0, 118), LayoutOrder = ctx.next() })
		-- The card is a CanvasGroup, the only thing that clips to rounded corners
		local cg = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = slot })
		corner(cg, 18)
		local deco = frame(cg, { Size = UDim2.fromScale(1, 1) })
		local bgf = box(deco, WHITE, { Size = UDim2.fromScale(1, 1) })
		gradient(bgf, "acc1", "acc2")
		-- Two soft white circles
		local c1 = box(deco, WHITE, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 40, 0, -70), Size = UDim2.fromOffset(180, 180) }, 0.16)
		corner(c1, UDim.new(0.5, 0))
		local c2 = box(deco, WHITE, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -120, 1, 50), Size = UDim2.fromOffset(90, 90) }, 0.16)
		corner(c2, UDim.new(0.5, 0))
		-- Mascot at the bottom right, tilted -8deg, bobbing (bannerBob, 3.6s). It lives
		-- outside the CanvasGroup: anything that moves inside one makes the group redraw
		-- its whole texture every frame. A plain clipping frame cuts its feet off at the
		-- bottom edge instead (it sits 18px in from the right, past the rounded corner).
		local mClip = frame(slot, { Name = "MascotClip", Size = UDim2.fromScale(1, 1), ClipsDescendants = true })
		local M = newMascot(mClip, 112, o.Mood or "happy")
		M.Root.AnchorPoint = Vector2.new(1, 1)
		M.Root.Position = UDim2.new(1, -18, 1, 6)
		M.Root.Rotation = -8
		-- sways between -8 and -3 degrees: rotation stays smooth where a 4px bob snapped
		loopTween(M.Root, 1.8, { Rotation = -3 })

		local content = frame(cg, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
		make("UIPadding", {
			PaddingTop = UDim.new(0, 18),
			PaddingBottom = UDim.new(0, 18),
			PaddingLeft = UDim.new(0, 20),
			PaddingRight = UDim.new(0, 130),
			Parent = content,
		})
		make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = content })
		local title = label(content, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(o.Title or ""),
			FontFace = F_HEAD,
			TextSize = 21,
			TextColor3 = "onAcc",
			TextXAlignment = LEFT,
			TextWrapped = true,
			LayoutOrder = 1,
		})
		local text = label(content, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(o.Content or ""),
			TextSize = 12.5,
			TextColor3 = "onAcc",
			TextTransparency = 0.18,
			TextXAlignment = LEFT,
			TextYAlignment = TOP,
			TextWrapped = true,
			LineHeight = 1.15,
			LayoutOrder = 2,
		})
		make("UISizeConstraint", { MaxSize = Vector2.new(360, math.huge), Parent = text })
		text.Visible = text.Text ~= ""

		-- Buttons: the first is white, the rest are see-through ghosts
		local btns = o.Buttons or {}
		if #btns > 0 then
			local row = frame(content, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3 })
			make("UIPadding", { PaddingTop = UDim.new(0, 8), Parent = row })
			local ll = make("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = row,
			})
			pcall(function() ll.Wraps = true end)
			for i, bt in ipairs(btns) do
				local ghost = i > 1
				local name = tostring(bt.Title or "")
				local tw0 = measure(name, F_BODY_X, 12).X
				local iw = bt.Icon and 20 or 0
				local bw = 12 + iw + tw0 + 12
				local outer = frame(row, { Size = UDim2.fromOffset(bw, 30), LayoutOrder = i })
				local b = button(outer, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = ghost and 0.78 or 0.08, BackgroundColor3 = WHITE })
				corner(b, FULL)
				local fg = ghost and "onAcc" or EYE
				if bt.Icon then
					local ic = Icon(b, bt.Icon, 14, fg)
					ic.Frame.AnchorPoint = Vector2.new(0, 0.5)
					ic.Frame.Position = UDim2.new(0, 12, 0.5, 0)
				end
				label(b, { Position = UDim2.fromOffset(12 + iw, 0), Size = UDim2.new(0, tw0 + 2, 1, 0), Text = name, FontFace = F_BODY_X, TextSize = 12, TextColor3 = fg, TextXAlignment = LEFT })
				onHover(b, function()
					tw(b, 0.25, { Position = UDim2.fromOffset(0, -2) }, BACK)
				end, function()
					tw(b, 0.25, { Position = UDim2.fromOffset(0, 0) }, BACK)
				end)
				pressScale(b, b, 0.95)
				b.Activated:Connect(function() safeCall(bt.Callback) end)
			end
		end

		-- Banner height = text height in unscaled pixels (tab buttons are 40 tall)
		local function fit()
			local k = tab._btn.AbsoluteSize.Y / 40
			if k <= 0 then return end
			slot.Size = UDim2.new(1, 0, 0, math.max(118, math.ceil(content.AbsoluteSize.Y / k)))
		end
		content:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		tab._btn:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()

		local api = {}
		api.SetTitle = method(api, function(t) title.Text = tostring(t or "") end)
		api.SetDesc = method(api, function(t)
			text.Text = tostring(t or "")
			text.Visible = text.Text ~= ""
		end)
		return api
	end)

	-- Tab:AddStats({ Items = { { Title, Value, Icon } }, Columns }) -> { Set(title, value, bump) }
	-- Tiles fill the width, at least 104 wide each, unless Columns is given.
	owner.AddStats = method(owner, function(o)
		o = o or {}
		local items = o.Items or {}
		local grid = frame(holder, { Name = "Stats", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ctx.next() })
		local gl = make("UIGridLayout", {
			CellPadding = UDim2.fromOffset(7, 7),
			CellSize = UDim2.new(1, 0, 0, 59),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = grid,
		})
		local cols = 0
		local function relayout()
			local n = tonumber(o.Columns)
			if not n then
				-- grid width in unscaled pixels (tab buttons are 40 tall)
				local k = tab._btn.AbsoluteSize.Y / 40
				if k <= 0 or grid.AbsoluteSize.X <= 0 then return end
				local w = grid.AbsoluteSize.X / k
				n = math.max(1, math.min(math.max(#items, 1), math.floor((w + 7) / 111)))
			end
			if n == cols then return end
			cols = n
			gl.CellSize = UDim2.new(1 / n, -7 * (n - 1) / n - 1, 0, 59)
			gl.FillDirectionMaxCells = n
		end
		grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
		relayout()

		local map = {}
		for i, it in ipairs(items) do
			local tile = box(grid, WHITE, { LayoutOrder = i })
			local tg = make("UIGradient", { Rotation = 90, Parent = tile })
			paint(tg, "Color", elBg("elTop"))
			corner(tile, 14)
			stroke(tile, "stroke", "strokeA", 1)
			-- Corner circle in acc-soft, clipped to the tile's rounded corner
			local clipG = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = tile })
			corner(clipG, 14)
			local circ = box(clipG, "acc1", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 18, 0, -18), Size = UDim2.fromOffset(54, 54) }, 0.15)
			corner(circ, UDim.new(0.5, 0))
			-- Key: accent icon and the uppercase title
			local ic = Icon(tile, it.Icon or "star", 13, "acc1")
			ic.Frame.AnchorPoint = Vector2.new(0, 0.5)
			ic.Frame.Position = UDim2.new(0, 12, 0, 17)
			label(tile, {
				Position = UDim2.fromOffset(30, 10),
				Size = UDim2.new(1, -42, 0, 14),
				Text = upperText(it.Title),
				FontFace = F_BODY_X,
				TextSize = 10.5,
				TextColor3 = "faint",
				TextXAlignment = LEFT,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			-- Value: Fredoka 18. It grows from its left edge on bump.
			local v = label(tile, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(12, 37.5),
				Size = UDim2.new(1, -24, 0, 21),
				Text = tostring(it.Value or ""),
				FontFace = F_HEAD,
				TextSize = 18,
				TextXAlignment = LEFT,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			map[tostring(it.Title)] = { v = v, sc = make("UIScale", { Parent = v }), tok = 0 }
		end

		local api = {}
		-- A new value tints the text with the accent for a moment. Nothing moves or
		-- changes size.
		api.Set = method(api, function(title, value, bump)
			local e = map[tostring(title)]
			value = tostring(value)
			if not e or e.v.Text == value then return end
			e.v.Text = value
			if bump == false then return end
			e.tok = e.tok + 1
			local my = e.tok
			paint(e.v, "TextColor3", "acc1", 0.18)
			task.delay(0.18, function()
				if my == e.tok then paint(e.v, "TextColor3", "text", 0.27) end
			end)
		end)
		return api
	end)

	-- Tab:AddSlider(id, { Title, Description, Icon, Min, Max, Default, Rounding, Suffix, Callback })
	-- Rounding is decimal places. The value box takes typed numbers too.
	owner.AddSlider = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local Min, Max = tonumber(o.Min) or 0, tonumber(o.Max) or 100
		if Max <= Min then Max = Min + 1 end
		local Rounding = math.max(0, math.floor(tonumber(o.Rounding) or 0))
		local Suffix = tostring(o.Suffix or "")
		local R = buildRow(W, ctx, o, "Slider", {})

		-- Value box (.sl-val): 76x28, accent ring while focused
		local vb = R.Right(76, 28)
		local valBox = make("TextBox", {
			Position = UDim2.fromOffset(1, 1),
			Size = UDim2.fromOffset(74, 26),
			BackgroundTransparency = 0,
			Text = "",
			FontFace = F_BODY_X,
			TextSize = textSize(F_BODY_X, 12),
			ClearTextOnFocus = false,
			Parent = vb,
		})
		paint(valBox, "BackgroundColor3", "input")
		paint(valBox, "TextColor3", "text")
		corner(valBox, 9)
		local vs, vRingS = fieldRing(valBox, 9)

		-- Track (.sl-track): 8px, 4px in from the sides, 6px above the card padding
		local below = R.Below(14)
		local trk = box(below, "input", { Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -8, 0, 8) })
		corner(trk, 9)
		local fill = box(trk, WHITE, { Size = UDim2.fromScale(0, 1) })
		corner(fill, FULL)
		gradient(fill, "acc1", "acc2")
		-- A taller invisible hit area (.sl-track::before). It stops 6px below the track so
		-- it stays inside the row and never stretches the row height.
		local hit = button(trk, { Position = UDim2.fromOffset(0, -10), Size = UDim2.new(1, 0, 1, 16) })

		-- Knob: a 24x21 mochi with a ring and a soft shadow. The body squashes while dragging.
		local kn = frame(trk, { AnchorPoint = C, Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(24, 21) })
		local ksh = box(kn, BLACK, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0.5, 3), Size = UDim2.new(1, 4, 1, 4) }, 0.14)
		corner(ksh, UDim.new(0.5, 0))
		local body = box(kn, "knob", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
		corner(body, UDim.new(0.5, 0))
		stroke(body, "acc1", 0.3, 4)
		local function dot(color, x, y, w, h)
			local f = box(body, color, { AnchorPoint = C, Position = UDim2.fromScale(x, y), Size = UDim2.fromOffset(w, h) })
			corner(f, UDim.new(0.5, 0))
		end
		dot(SL_BLUSH, 0.22, 0.7, 6, 3.6)
		dot(SL_BLUSH, 0.78, 0.7, 6, 3.6)
		dot(EYE, 0.34, 0.54, 3, 3)
		dot(EYE, 0.66, 0.54, 3, 3)

		-- Bubble with the value, above the knob while dragging
		local bubAt = frame(trk, { Size = UDim2.fromOffset(0, 0) }) -- follows the knob
		local bub = box(bubAt, "text", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(0, -6), Size = UDim2.fromOffset(40, 21) })
		bub.BackgroundTransparency = 1
		corner(bub, 8)
		local bubL = label(bub, { Size = UDim2.fromScale(1, 1), FontFace = F_BODY_X, TextSize = 11, TextColor3 = "bg", TextTransparency = 1 })
		local bubS = make("UIScale", { Scale = 0.6, Parent = bub })

		local obj = nil
		local function fmt(v) return tostring(v) .. Suffix end
		obj = register(id, textApi(R, {
			Type = "Slider",
			Min = Min,
			Max = Max,
			Rounding = Rounding,
			Callback = o.Callback,
			Value = tonumber(o.Default) or Min,
		}))
		obj.SetValue = method(obj, function(v, silent)
			local p = 10 ^ Rounding
			v = math.floor(math.clamp(tonumber(v) or 0, Min, Max) * p + 0.5) / p
			local changed = v ~= obj.Value
			obj.Value = v
			local pct = (v - Min) / (Max - Min)
			fill.Size = UDim2.fromScale(pct, 1)
			kn.Position = UDim2.fromScale(pct, 0.5)
			bubAt.Position = UDim2.fromScale(pct, 0)
			bubL.Text = fmt(v)
			bub.Size = UDim2.fromOffset(measure(bubL.Text, F_BODY_X, 11).X + 16, 21)
			if not valBox:IsFocused() then valBox.Text = fmt(v) end
			if not silent and changed then fire(obj) end
		end)
		obj.Value = nil
		obj.SetValue(tonumber(o.Default) or Min, true)

		-- Dragging: knob squashes (1.2 x 0.86) and the bubble pops up
		local startX = 0
		local function setFromX(x)
			local a, s = trk.AbsolutePosition.X, trk.AbsoluteSize.X
			if s <= 0 then return end
			obj.SetValue(Min + math.clamp((x - a) / s, 0, 1) * (Max - Min))
		end
		local function dragLook(on)
			tw(body, 0.3, { Size = on and UDim2.fromScale(1.2, 0.86) or UDim2.fromScale(1, 1) }, BACK)
			tw(bub, 0.15, { BackgroundTransparency = on and 0 or 1 })
			tw(bubL, 0.15, { TextTransparency = on and 0 or 1 })
			tw(bub, 0.3, { Position = UDim2.fromOffset(0, on and -12 or -6) }, BACK)
			tw(bubS, 0.3, { Scale = on and 1 or 0.6 }, BACK)
		end
		dragger(hit, function(input)
			if R.Locked then return false end
			startX = pointerPos(input).X
			tab._page.ScrollingEnabled = false
			dragLook(true)
			setFromX(startX)
		end, function(d)
			setFromX(startX + d.X)
		end, function()
			tab._page.ScrollingEnabled = true
			dragLook(false)
		end)

		valBox.Focused:Connect(function()
			valBox.Text = tostring(obj.Value)
			valBox.SelectionStart = 1
			valBox.CursorPosition = #valBox.Text + 1
			fieldFocus(vs, vRingS, true)
		end)
		valBox.FocusLost:Connect(function()
			fieldFocus(vs, vRingS, false)
			local n = tonumber((string.gsub(valBox.Text, "[^%d%.%-]", "")))
			obj.SetValue(n or obj.Value)
			valBox.Text = fmt(obj.Value)
		end)
		R.Finish()
		return obj
	end)

	-- Tab:AddSegmented(id, { Title, Description, Icon, Values, Default, Callback })
	-- Default is a value or its number in the list.
	owner.AddSegmented = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local Values = o.Values or {}
		local R = buildRow(W, ctx, o, "Segmented", {})
		-- Button widths come from the text: 13px padding each side
		local xs, ws, total = {}, {}, 3
		for i, v in ipairs(Values) do
			ws[i] = measure(tostring(v), F_BODY_X, 12).X + 26
			xs[i] = total
			total = total + ws[i]
		end
		total = total + 3
		local hold = R.Right(total + 2, 36)
		local seg = box(hold, "input", { Position = UDim2.fromOffset(1, 1), Size = UDim2.fromOffset(total, 34) })
		corner(seg, 12)
		stroke(seg, "strokeStrong", "strokeStrongA", 1)
		-- Gradient pill
		local pill = box(seg, WHITE, { Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(10, 28) })
		corner(pill, 9)
		gradient(pill, "acc1", "acc2")
		local btns = {}
		local obj = nil
		local function drawSeg(animate)
			local idx = nil
			for i, v in ipairs(Values) do
				if v == obj.Value then idx = i end
			end
			for i, b in ipairs(btns) do
				paint(b.l, "TextColor3", i == idx and "onAcc" or (b.hover and "text" or "sub"), animate and 0.25 or 0)
			end
			pill.Visible = idx ~= nil
			if not idx then return end
			local t = animate and 0.45 or 0
			tw(pill, t, { Position = UDim2.fromOffset(xs[idx], 3), Size = UDim2.fromOffset(ws[idx], 28) }, BACK)
		end
		for i, v in ipairs(Values) do
			local b = button(seg, { Position = UDim2.fromOffset(xs[i], 3), Size = UDim2.fromOffset(ws[i], 28) })
			local l = label(b, { Size = UDim2.fromScale(1, 1), Text = tostring(v), FontFace = F_BODY_X, TextSize = 12, TextColor3 = "sub" })
			local e = { l = l, hover = false }
			btns[i] = e
			onHover(b, function()
				e.hover = true
				if obj.Value ~= v then paint(l, "TextColor3", "text", 0.25) end
			end, function()
				e.hover = false
				if obj.Value ~= v then paint(l, "TextColor3", "sub", 0.25) end
			end)
			b.Activated:Connect(function() obj.SetValue(v) end)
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
		drawSeg(false)
		R.Finish()
		return obj
	end)

	-- Tab:AddInput(id, { Title, Description, Icon, Default, Placeholder, Numeric, Finished,
	-- MaxLength, Callback }). Finished = true fires when the box loses focus instead of
	-- on every change.
	owner.AddInput = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local maxLen = tonumber(o.MaxLength)
		local R = buildRow(W, ctx, o, "Input", {})
		-- Field (.mw-field): 184x34, clear X once there's text
		local hold = R.Right(184, 34)
		local field = box(hold, "input", { Position = UDim2.fromOffset(1, 1), Size = UDim2.fromOffset(182, 32) })
		corner(field, 11)
		local fs, fRingS = fieldRing(field, 11)
		local x = button(field, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 0, Visible = false })
		paint(x, "BackgroundColor3", "elActive")
		corner(x, 6)
		center(Icon(x, "x", 11, "sub").Frame)
		local inp = make("TextBox", {
			Position = UDim2.fromOffset(11, 0),
			Size = UDim2.new(1, -19, 1, 0),
			BackgroundTransparency = 1,
			Text = tostring(o.Default or ""),
			PlaceholderText = tostring(o.Placeholder or ""),
			FontFace = F_BODY,
			TextSize = textSize(F_BODY, 12.5),
			TextXAlignment = LEFT,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			Parent = field,
		})
		paint(inp, "TextColor3", "text")
		paint(inp, "PlaceholderColor3", "faint")
		local function hasText(on)
			x.Visible = on
			inp.Size = UDim2.new(1, on and -(11 + 8 + 18 + 6) or -19, 1, 0)
		end

		local obj = nil
		local muted = false
		obj = register(id, textApi(R, { Type = "Input", Callback = o.Callback, Value = inp.Text }))
		obj.SetValue = method(obj, function(v)
			v = tostring(v or "")
			muted = true
			inp.Text = v
			muted = false
			obj.Value = v
			hasText(v ~= "")
			fire(obj)
		end)
		hasText(inp.Text ~= "")
		inp:GetPropertyChangedSignal("Text"):Connect(function()
			if muted then return end
			local t = inp.Text
			if o.Numeric then t = string.gsub(t, "[^%d%.%-]", "") end
			if maxLen and #t > maxLen then t = string.sub(t, 1, maxLen) end
			if t ~= inp.Text then
				muted = true
				inp.Text = t
				muted = false
			end
			hasText(t ~= "")
			if not o.Finished then obj.SetValue(t) end
		end)
		inp.Focused:Connect(function() fieldFocus(fs, fRingS, true) end)
		inp.FocusLost:Connect(function()
			fieldFocus(fs, fRingS, false)
			if o.Finished and inp.Text ~= obj.Value then obj.SetValue(inp.Text) end
		end)
		x.Activated:Connect(function()
			obj.SetValue("")
			inp:CaptureFocus()
		end)
		-- Clicking the row focuses the field
		R._card.Activated:Connect(function()
			if not R.Locked then inp:CaptureFocus() end
		end)
		R.Finish()
		return obj
	end)

	-- Tab:AddKeybind(id, { Title, Description, Icon, Default, Mode, Callback, ChangedCallback })
	-- Click to rebind (Esc cancels). Right-click, or tap the mode pill, to cycle Toggle,
	-- Hold and Always. Callback gets the state on every press.
	owner.AddKeybind = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local obj = nil
		local listen = nil -- function(on) set below
		local function stopMe() listen(false) end
		local R = buildRow(W, ctx, o, "Keybind", {
			Click = true,
			OnClick = function() listen(true) end,
		})
		local hold = R.Right(80, 30)
		-- Keycap (.kb): pressed look while the key is held
		-- box-shadow 0 3px 0 strokeStrong: the cap's outline shape, 3px lower
		local capShadow = box(hold, "strokeStrong", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 1), Size = UDim2.fromOffset(36, 30) }, "strokeStrongA")
		corner(capShadow, 9)
		local cap = box(hold, WHITE, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -1, 0, -1), Size = UDim2.fromOffset(34, 28) })
		corner(cap, 9)
		local capG = make("UIGradient", { Rotation = 90, Parent = cap })
		paint(capG, "Color", function(T) return ColorSequence.new(T.elTop, T.input) end)
		local capS = stroke(cap, "strokeStrong", "strokeStrongA", 1)
		local capL = label(cap, { Size = UDim2.fromScale(1, 1), FontFace = F_BODY_X, TextSize = 12 })
		-- Mode pill (.kb-mode). Tapping it cycles the mode (the touch stand-in for right-click).
		local modeB = button(hold, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0), Size = UDim2.fromOffset(40, 17), BackgroundTransparency = 0 })
		paint(modeB, "BackgroundColor3", "input")
		corner(modeB, 9)
		stroke(modeB, "stroke", "strokeA", 1)
		local modeL = label(modeB, { Size = UDim2.fromScale(1, 1), FontFace = F_BODY_X, TextSize = 10.5, TextColor3 = "sub" })

		local listening, down, blinkT = false, false, nil
		local function capLook()
			local hot = listening or down
			paint(capS, "Color", hot and "acc1" or "strokeStrong", 0.15)
			paint(capS, "Transparency", hot and 0 or invA("strokeStrongA"), 0.15)
			paint(capL, "TextColor3", hot and "acc1" or "text", 0.15)
			-- .kb sits 2px up on its 3px edge; pressed, it drops onto it
			tw(cap, 0.1, { Position = UDim2.new(1, -1, 0, down and 1 or -1) })
			tw(capShadow, 0.1, { Position = UDim2.new(1, 0, 0, down and 0 or 1) })
		end
		local function drawKb()
			local key = listening and "…" or tostring(obj.Value)
			capL.Text = key
			modeL.Text = obj.Mode
			local cw = math.max(34, measure(key, F_BODY_X, 12).X + 22)
			local mw = measure(obj.Mode, F_BODY_X, 10.5).X + 14
			cap.Size = UDim2.fromOffset(cw, 28)
			capShadow.Size = UDim2.fromOffset(cw + 2, 30)
			modeB.Size = UDim2.fromOffset(mw, 17)
			modeB.Position = UDim2.new(1, -(cw + 2 + 8), 0.5, 0)
			R.Right(mw + 1 + 8 + cw + 2, 30)
		end
		-- blink: the keycap fades to 45% and back every second while listening
		function listen(on)
			if R.Locked then return end
			listening = on
			if blinkT then
				blinkT:Cancel()
				blinkT = nil
			end
			capL.TextTransparency = 0
			if on then
				-- Only one keybind listens at a time
				if W._listenStop and W._listenStop ~= stopMe then W._listenStop() end
				W._listenStop = stopMe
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
		-- Like Fluent: OnChanged fires when the key changes, not on every press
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
		obj.SetValue = method(obj, function(key, mode)
			obj.Value = keyName(key) or "None"
			if MODES_KB[mode] then obj.Mode = mode end
			drawKb()
			safeCall(o.ChangedCallback, obj.Value)
			for _, f in ipairs(obj._cbs) do safeCall(f, obj.Value) end
		end)
		local function emit()
			local s = obj.GetState()
			safeCall(obj.Callback, s)
			for _, f in ipairs(clicks) do safeCall(f, s) end
		end
		function obj._down(name)
			if name ~= obj.Value then return end
			down = true
			capLook()
			if obj.Mode == "Always" then return end
			if obj.Mode == "Toggle" then obj.Toggled = not obj.Toggled else held = true end
			emit()
		end
		function obj._up(name)
			if name ~= obj.Value then return end
			down = false
			capLook()
			if obj.Mode ~= "Hold" then return end
			held = false
			emit()
		end
		local function cycle()
			if R.Locked then return end
			local nextMode = { Toggle = "Hold", Hold = "Always", Always = "Toggle" }
			obj.Mode = nextMode[obj.Mode]
			obj.Toggled = false
			drawKb()
		end
		R._card.MouseButton2Click:Connect(cycle)
		modeB.Activated:Connect(cycle)
		W._keybinds[#W._keybinds + 1] = obj
		drawKb()
		R.Finish()
		return obj
	end)

	-- Tab:AddDropdown(id, { Title, Description, Icon, Values, Default, Multi, AllowNull,
	-- Searchable, Callback }). Multi values are { [name] = true }, like Fluent.
	owner.AddDropdown = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local Multi, AllowNull = o.Multi == true, o.AllowNull == true
		local R = buildRow(W, ctx, o, "Dropdown", {})
		-- The box (.dd-box): 132 to 190 wide, text, "+N" pill for multi, chevron
		local hold = R.Right(134, 36)
		local bx = button(hold, { Position = UDim2.fromOffset(1, 1), Size = UDim2.fromOffset(132, 34), BackgroundTransparency = 0 })
		paint(bx, "BackgroundColor3", "input")
		corner(bx, 11)
		local bs, bRing = fieldRing(bx, 11)
		local txt = label(bx, { Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -40, 1, 0), TextSize = 12.5, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
		local more = box(bx, WHITE, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -31, 0.5, 0), Size = UDim2.fromOffset(24, 16), Visible = false })
		corner(more, 8)
		gradient(more, "acc1", "acc2")
		local moreL = label(more, { Size = UDim2.fromScale(1, 1), FontFace = F_BODY_X, TextSize = 10.5, TextColor3 = "onAcc" })
		local chev = Icon(bx, "chevron-down", 16, "sub")
		chev.Frame.AnchorPoint = Vector2.new(1, 0.5)
		chev.Frame.Position = UDim2.new(1, -9, 0.5, 0)
		local isOpen, hovered = false, false

		local obj = nil
		obj = register(id, textApi(R, { Type = "Dropdown", Values = {}, Multi = Multi, Callback = o.Callback, Value = Multi and {} or nil }))
		for i, v in ipairs(o.Values or {}) do obj.Values[i] = v end

		local function boxLook()
			local hot = isOpen or hovered
			-- a slightly stronger border on hover and while open, no glow
			paint(bs, "Transparency", hot and strongBorder or invA("strokeStrongA"), 0.15)
			tw(chev.Frame, 0.35, { Rotation = isOpen and 180 or 0 }, BACK)
			chev.SetColor(isOpen and "text" or "sub", 0.15)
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
				moreL.Text = "+" .. extra
				mw = measure(moreL.Text, F_BODY_X, 10.5).X + 12
				more.Size = UDim2.fromOffset(mw, 16)
				mw = mw + 6
			end
			-- Width: padding 11 + text + pill + 6 + chevron 16 + 9, kept between 132 and 190
			local w = math.clamp(11 + measure(shown, F_BODY, 12.5).X + mw + 6 + 16 + 9, 132, 190)
			bx.Size = UDim2.fromOffset(w - 2, 34)
			txt.Size = UDim2.new(1, -(11 + mw + 6 + 16 + 9), 1, 0)
			R.Right(w, 36)
		end

		obj.SetValues = method(obj, function(list)
			obj.Values = {}
			for i, v in ipairs(list or {}) do obj.Values[i] = v end
			render()
		end)
		obj.SetValue = method(obj, function(v)
			if Multi then
				obj.Value = toSet(v)
			else
				obj.Value = v
			end
			render()
			fire(obj)
		end)
		if Multi then
			obj.Value = toSet(o.Default)
		else
			obj.Value = listDefault(obj.Values, o.Default)
		end
		render()

		-- The list popup
		local function buildList(inner, P)
			local q = ""
			local y = 0
			local searchable = o.Searchable
			if searchable == nil then searchable = #obj.Values > 6 end
			-- Search field (.dd-search)
			if searchable then
				local sf = box(inner, "input", { Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 0, 30) })
				corner(sf, 10)
				local sfs = stroke(sf, "stroke", "strokeA", 1)
				local sic = Icon(sf, "search", 16, "faint")
				sic.Frame.AnchorPoint = Vector2.new(0, 0.5)
				sic.Frame.Position = UDim2.new(0, 9, 0.5, 0)
				local si = make("TextBox", {
					Position = UDim2.fromOffset(32, 0),
					Size = UDim2.new(1, -42, 1, 0),
					BackgroundTransparency = 1,
					Text = "",
					PlaceholderText = "Search…",
					FontFace = F_BODY,
					TextSize = textSize(F_BODY, 12.5),
					TextXAlignment = LEFT,
					ClearTextOnFocus = false,
					Parent = sf,
				})
				paint(si, "TextColor3", "text")
				paint(si, "PlaceholderColor3", "faint")
				si.Focused:Connect(function()
					paint(sfs, "Color", "acc1", 0.15)
					paint(sfs, "Transparency", 0, 0.15)
					sic.SetColor("acc1", 0.15)
				end)
				si.FocusLost:Connect(function()
					paint(sfs, "Color", "stroke", 0.15)
					paint(sfs, "Transparency", invA("strokeA"), 0.15)
					sic.SetColor("faint", 0.15)
				end)
				si:GetPropertyChangedSignal("Text"):Connect(function()
					q = string.lower(si.Text)
					P.redraw()
				end)
				-- Focus it right away where there's a keyboard (a phone would pop its keyboard up)
				if UserInputService.KeyboardEnabled then
					task.delay(0.03, function()
						if si.Parent then si:CaptureFocus() end
					end)
				end
				y = 38
			end
			local list = make("ScrollingFrame", {
				Position = UDim2.fromOffset(0, y),
				Size = UDim2.new(1, 0, 0, 40),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Parent = inner,
			})
			paint(list, "ScrollBarImageColor3", "elActive")
			-- the items keep 6px clear of the scrollbar when it shows
			make("UIPadding", { PaddingRight = UDim.new(0, 6), Parent = list })
			make("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
			-- Footer for multi (.dd-foot): Select all and Clear
			local foot = nil
			if Multi then
				foot = frame(inner, { Size = UDim2.new(1, 0, 0, 35) })
				box(foot, "stroke", { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 1) }, "strokeA")
				local function footBtn(text, xa, onClick)
					local w = measure(text, F_BODY_X, 11.5).X + 12
					local b = button(foot, { AnchorPoint = Vector2.new(xa, 0), Position = UDim2.new(xa, xa == 0 and 4 or -4, 0, 13), Size = UDim2.fromOffset(w, 22) })
					paint(b, "BackgroundColor3", "acc1")
					corner(b, 7)
					local l = label(b, { Size = UDim2.fromScale(1, 1), Text = text, FontFace = F_BODY_X, TextSize = 11.5, TextColor3 = "sub" })
					onHover(b, function()
						tw(b, 0.12, { BackgroundTransparency = 0.85 })
						paint(l, "TextColor3", "acc1", 0.12)
					end, function()
						tw(b, 0.12, { BackgroundTransparency = 1 })
						paint(l, "TextColor3", "sub", 0.12)
					end)
					b.Activated:Connect(onClick)
				end
				footBtn("Select all", 0, function()
					obj.Value = {}
					for _, k in ipairs(obj.Values) do obj.Value[k] = true end
					render()
					fire(obj)
					P.redraw()
				end)
				footBtn("Clear", 1, function()
					obj.Value = {}
					render()
					fire(obj)
					P.redraw()
				end)
			end

			local items = {}
			-- Rebuilds the list. tickV is a value whose new check box pops (the tick keyframes).
			function P.redraw(tickV)
				for _, it in ipairs(items) do it:Destroy() end
				items = {}
				local n = 0
				for _, v in ipairs(obj.Values) do
					if q == "" or string.find(string.lower(tostring(v)), q, 1, true) then
						n = n + 1
						local sel = (Multi and obj.Value[v] == true) or (not Multi and obj.Value == v)
						-- Item (.dd-item): acc-soft when selected, el-hover on hover
						local it = button(list, { Size = UDim2.new(1, 0, 0, 32), LayoutOrder = n, BackgroundTransparency = sel and 0.85 or 1 })
						paint(it, "BackgroundColor3", sel and "acc1" or "elHover")
						corner(it, 9)
						items[#items + 1] = it
						-- Check (.dd-check). Multi shows a box that fills with the gradient.
						local ck = frame(it, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), Size = UDim2.fromOffset(17, 17) })
						local ckSc = make("UIScale", { Parent = ck })
						if Multi then
							local cb = box(ck, WHITE, { Position = UDim2.fromOffset(1, 1), Size = UDim2.fromOffset(15, 15) })
							corner(cb, 6)
							if sel then
								gradient(cb, "acc1", "acc2")
							else
								cb.BackgroundTransparency = 1
								stroke(cb, "strokeStrong", "strokeStrongA", 1.5)
							end
						end
						if sel then
							center(Icon(ck, "check", 12, Multi and "onAcc" or "acc1", { Stroke = 3.2 }).Frame)
						end
						if Multi and sel and tickV == v then
							ckSc.Scale = 1
							seq(ckSc, { { 0.12, { Scale = 1.25 }, SINE, OUT }, { 0.18, { Scale = 1 }, BACK, OUT } }, "tick")
						end
						local l = label(it, {
							Position = UDim2.fromOffset(35, 0),
							Size = UDim2.new(1, -44, 1, 0),
							Text = tostring(v),
							TextSize = 12.5,
							TextColor3 = sel and "text" or "sub",
							TextXAlignment = LEFT,
							TextTruncate = Enum.TextTruncate.AtEnd,
						})
						if not sel then
							onHover(it, function()
								tw(it, 0.12, { BackgroundTransparency = 0 })
								paint(l, "TextColor3", "text", 0.12)
							end, function()
								tw(it, 0.12, { BackgroundTransparency = 1 })
								paint(l, "TextColor3", "sub", 0.12)
							end)
						end
						it.Activated:Connect(function()
							if Multi then
								if obj.Value[v] then obj.Value[v] = nil else obj.Value[v] = true end
								render()
								fire(obj)
								P.redraw(v)
							else
								if sel and AllowNull then obj.Value = nil else obj.Value = v end
								render()
								fire(obj)
								W.ClosePopup()
							end
						end)
					end
				end
				if n == 0 then
					items[#items + 1] = label(list, { Size = UDim2.new(1, 0, 0, 40), Text = "No matches", TextSize = 12, TextColor3 = "faint" })
				end
				local lh = n == 0 and 40 or math.min(204, n * 32 + (n - 1))
				list.Size = UDim2.new(1, 0, 0, lh)
				local total = y + lh
				if foot then
					foot.Position = UDim2.fromOffset(0, total)
					total = total + 35
				end
				P.Resize(total)
				return total
			end
			return P.redraw()
		end
		bx.Activated:Connect(function()
			if R.Locked then return end
			W._openPopup(bx, buildList, nil, function()
				isOpen = false
				boxLook()
			end)
			isOpen = W._popupAnchor() == bx
			boxLook()
		end)
		R.Finish()
		return obj
	end)

	-- Tab:AddColorpicker(id, { Title, Description, Icon, Default, Transparency, Callback })
	-- Value is a Color3. Default takes a Color3 or a hex string. Transparency (0 to 1)
	-- adds an alpha bar to the picker.
	owner.AddColorpicker = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local obj = nil
		local openPicker = nil
		local sw = nil
		local R = buildRow(W, ctx, o, "Colorpicker", {
			Click = true,
			OnClick = function() openPicker() end,
			-- The swatch tilts and grows a little on hover
			OnHover = function(on)
				if sw then tw(sw, 0.3, { Rotation = on and -8 or 0, Size = UDim2.fromOffset(on and 32 or 30, on and 32 or 30) }, BACK) end
			end,
		})
		-- Swatch (.cp-swatch): 34px with a 2px border, the colour over a checker
		local hold = R.Right(34, 34)
		sw = frame(hold, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(30, 30) })
		corner(sw, 9)
		stroke(sw, "strokeStrong", "strokeStrongA", 2)
		local swClip = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = sw })
		corner(swClip, 9)
		checker(swClip, 32, 32)
		local swC = frame(swClip, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })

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

		-- The picker dialog
		openPicker = function()
			if R.Locked then return end
			local hh, s, v = obj.Value:ToHSV()
			local a = obj.Transparency or 0
			local hasA = obj.Transparency ~= nil
			local cw = math.min(340, W._size().X - 32)
			local inner = cw - 40
			local ch = 20 + 24 + 14 + 150 + 12 + 12 + (hasA and 24 or 0) + 14 + 28 + 12 + 32 + 18 + 38 + 20
			W._openDialog(cw, ch, function(card)
				local y = 20
				local updateRef = nil -- update(), defined further down
				label(card, { Position = UDim2.fromOffset(20, y), Size = UDim2.new(1, -40, 0, 24), Text = R.Title, FontFace = F_HEAD, TextSize = 19, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
				y = y + 24 + 14

				-- Saturation and value square: the hue, white from the left, black from the bottom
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

				-- Bars: a 12px pill with an 18px dot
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

				-- Presets: 8 squares, up to 28px
				local pz = math.min(28, (inner - 7 * 6) / 8)
				for i, hx in ipairs(CP_PRESETS) do
					local p = button(card, { Position = UDim2.fromOffset(20 + (i - 1) * (pz + 6) + 2, y + 2), Size = UDim2.fromOffset(pz - 4, pz - 4), BackgroundTransparency = 0, BackgroundColor3 = hex(hx) })
					corner(p, 7)
					stroke(p, "strokeStrong", "strokeStrongA", 2)
					local base = p.Position
					onHover(p, function()
						tw(p, 0.3, { Position = base + UDim2.fromOffset(0, -2), Rotation = -6 }, BACK)
					end, function()
						tw(p, 0.3, { Position = base, Rotation = 0 }, BACK)
					end)
					p.Activated:Connect(function()
						hh, s, v = hex(hx):ToHSV()
						updateRef()
					end)
				end
				y = y + 28 + 12

				-- Old and new preview over a checker
				local prev = frame(card, { Position = UDim2.fromOffset(21, y + 1), Size = UDim2.fromOffset(54, 30) })
				stroke(prev, "strokeStrong", "strokeStrongA", 1)
				corner(prev, 10)
				local pClip = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = prev })
				corner(pClip, 10)
				checker(pClip, 54, 30)
				frame(pClip, { Size = UDim2.fromScale(0.5, 1), BackgroundTransparency = obj.Transparency or 0, BackgroundColor3 = obj.Value })
				local neu = frame(pClip, { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1), BackgroundTransparency = 0 })

				-- Hex field and the alpha % field
				local function field(x, w)
					local f = box(card, "input", { Position = UDim2.fromOffset(x + 1, y + 1), Size = UDim2.fromOffset(w - 2, 30) })
					corner(f, 10)
					local fs = stroke(f, "strokeStrong", "strokeStrongA", 1)
					local tb = make("TextBox", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = "",
						FontFace = F_BODY_X,
						TextSize = textSize(F_BODY_X, 12.5),
						ClearTextOnFocus = false,
						Parent = f,
					})
					paint(tb, "TextColor3", "text")
					tb.Focused:Connect(function()
						paint(fs, "Color", "acc1", 0.15)
						paint(fs, "Transparency", 0, 0.15)
					end)
					tb.FocusLost:Connect(function()
						paint(fs, "Color", "strokeStrong", 0.15)
						paint(fs, "Transparency", invA("strokeStrongA"), 0.15)
					end)
					return f, tb
				end
				local aW = hasA and 58 or 0
				local hexW = inner - 56 - 8 - (hasA and (aW + 8) or 0)
				local hexF, hexIn = field(20 + 56 + 8, hexW)
				label(hexF, { Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(10, 30), Text = "#", FontFace = F_BODY_X, TextSize = 12.5, TextColor3 = "faint", TextXAlignment = LEFT })
				hexIn.Position = UDim2.fromOffset(22, 0)
				hexIn.Size = UDim2.new(1, -30, 1, 0)
				hexIn.TextXAlignment = LEFT
				local aIn = nil
				if hasA then
					local _, tb = field(20 + inner - aW, aW)
					aIn = tb
				end
				y = y + 32 + 18

				local muted = false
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
						hexIn.Text = string.upper(col:ToHex())
						muted = false
					end
				end
				updateRef = update
				-- Drag on the square and the bars, with the mouse or a finger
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
					if muted then return end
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
				W._dialogButton(card, 20, y, bw, "primary", "Done", function()
					W._closeDialog()
					obj.SetValueRGB(Color3.fromHSV(hh, s, v), hasA and math.floor(a * 100 + 0.5) / 100 or nil)
				end)
				W._dialogButton(card, 20 + bw + 8, y, bw, "normal", "Cancel", function() W._closeDialog() end)
			end)
		end
		R.Finish()
		return obj
	end)

	-- Tab:AddThemePicker(id, { Title, Description, Icon, Callback }): a 3x2 grid of theme
	-- cards, each a tiny window in that theme's colours. A click calls Mochi:SetTheme.
	owner.AddThemePicker = method(owner, function(id, o)
		if type(id) == "table" and o == nil then id, o = nil, id end
		o = o or {}
		local R = buildRow(W, ctx, o, "Theme", { Hover = false })
		local rows = math.ceil(#Mochi.Themes / 3)
		local below = R.Below(rows * 93 + (rows - 1) * 8)
		make("UIGridLayout", {
			-- 1px of slack per card: rounding to whole pixels can't push the third one
			-- onto a new row, and FillDirectionMaxCells keeps 3 per row
			CellSize = UDim2.new(1 / 3, -16 / 3 - 1, 0, 93),
			FillDirectionMaxCells = 3,
			CellPadding = UDim2.fromOffset(8, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = below,
		})
		local cards = {}
		local obj = nil
		for i, name in ipairs(Mochi.Themes) do
			local p = Mochi.ThemePreviews[name]
			local cell = frame(below, { Name = name, LayoutOrder = i })
			-- Card (.th-card): 2px border, input background. The cell holds it so it can lift.
			local card = button(cell, { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), BackgroundTransparency = 0 })
			paint(card, "BackgroundColor3", "input")
			corner(card, 11)
			local cs = stroke(card, "stroke", "strokeA", 2)
			-- The mini window (.th-mini): sidebar with three bars, body with three rows
			local mini = frame(card, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 54), BackgroundTransparency = 0, BackgroundColor3 = hex(p.bg) })
			corner(mini, 9)
			make("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), Parent = mini })
			local side = frame(mini, { Size = UDim2.new(0.28, 0, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = hex(p.panel) })
			corner(side, 6)
			make("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), Parent = side })
			make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = side })
			local function accent(f)
				f.BackgroundColor3 = WHITE
				make("UIGradient", { Rotation = 45, Color = ColorSequence.new(hex(p.a1), hex(p.a2)), Parent = f })
			end
			for j = 1, 3 do
				local bar = frame(side, { Size = UDim2.new(1, 0, 0, 5), LayoutOrder = j, BackgroundTransparency = j == 1 and 0 or 0.75, BackgroundColor3 = hex(p.text) })
				corner(bar, 3)
				if j == 1 then accent(bar) end
			end
			local body = frame(mini, { Position = UDim2.new(0.28, 4, 0, 2), Size = UDim2.new(0.72, -4, 1, -2) })
			make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = body })
			for j = 1, 3 do
				local r = frame(body, { Size = UDim2.new(1, 0, 0, 12), LayoutOrder = j, BackgroundTransparency = 0, BackgroundColor3 = hex(p.el) })
				corner(r, 4)
				if j ~= 2 then
					local pill = frame(r, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -3, 0.5, 0), Size = UDim2.fromOffset(12, 7), BackgroundTransparency = 0 })
					corner(pill, 4)
					accent(pill)
				end
			end
			label(card, { Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 0, 15), Text = name, FontFace = F_BODY_X, TextSize = 12 })
			-- Check bubble (.th-check) at the top right, pops in on the active card
			local check = box(card, WHITE, { AnchorPoint = C, Position = UDim2.new(1, -1, 0, 1), Size = UDim2.fromOffset(20, 20), ZIndex = 2 })
			corner(check, UDim.new(0.5, 0))
			gradient(check, "acc1", "acc2")
			center(Icon(check, "check", 11, "onAcc", { Stroke = 3.4 }).Frame)
			local csc = make("UIScale", { Scale = 0, Parent = check })
			local hovered = false
			local c = { card = card, cs = cs, csc = csc, active = false }
			function c.look(animate)
				local t = animate and 0.2 or 0
				if c.active then
					paint(cs, "Color", "acc1", t)
					paint(cs, "Transparency", 0, t)
				else
					local b = hovered and { "strokeStrong", "strokeStrongA" } or { "stroke", "strokeA" }
					paint(cs, "Color", b[1], t)
					paint(cs, "Transparency", invA(b[2]), t)
				end
				tw(csc, animate and 0.35 or 0, { Scale = c.active and 1 or 0 }, BACK)
			end
			onHover(card, function()
				hovered = true
				tw(card, 0.3, { Position = UDim2.fromOffset(2, 0) }, BACK)
				c.look(true)
			end, function()
				hovered = false
				tw(card, 0.3, { Position = UDim2.fromOffset(2, 2) }, BACK)
				c.look(true)
			end)
			card.Activated:Connect(function() obj.SetValue(name) end)
			cards[name] = c
		end

		obj = register(id, { Type = "Theme", Title = R.Title, Value = Mochi.Theme, Callback = o.Callback })
		obj.SetValue = method(obj, function(name) Mochi.SetTheme(name) end)
		local function drawCards(name, animate)
			obj.Value = name
			for n, c in pairs(cards) do
				c.active = n == name
				c.look(animate)
			end
		end
		themeListeners[#themeListeners + 1] = function(name)
			if W.Destroyed then return end
			local changed = name ~= obj.Value
			drawCards(name, true)
			if changed then fire(obj) end
		end
		drawCards(Mochi.Theme, false)
		R.Finish()
		return obj
	end)
	return owner
end

------------------------------------------------------------------------
-- Window (mochi.js Mochi.CreateWindow, mochi.css .mw)
------------------------------------------------------------------------

local SIDE_W, SIDE_W_MIN = 184, 62
local TOP_H = 55 -- top bar: 2 padding, 43 tall row, 10 padding
local MIN_W, MIN_H = 340, 320 -- smallest size when placing on a small screen
local GRIP_MIN_W, GRIP_MIN_H = 380, 340 -- smallest size with the resize grip
local AUTO_COLLAPSE_W = 560

-- Enum.KeyCode from an EnumItem or a name like "LeftControl"
local function toKeyCode(v, fallback)
	if typeof(v) == "EnumItem" then return v end
	if type(v) == "string" then
		local ok, k = pcall(function() return Enum.KeyCode[v] end)
		if ok and k then return k end
	end
	return fallback
end

local function firstLetter(s)
	local ok, c = pcall(function() return utf8.char(utf8.codepoint(s, 1)) end)
	if ok and c then return string.upper(c) end
	return "?"
end

-- Size option: UDim2.fromOffset(w, h) or { w, h }
-- Save folder for a hub title: letters, numbers, _ and - only ("Mochi Hub" -> "MochiHub")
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
		-- Whose headshot the avatar shows: User.UserId, or the local player
		UserId = user.Avatar ~= false and tonumber(user.UserId or (lp and lp.UserId)) or nil,
	}
	opt.Badge = opt.Badge and tostring(opt.Badge) or ""
	local W0, H0 = sizeOf(o.Size, 700, 500)
	-- The theme saved in <Title>/theme.txt (the last one picked) wins over the Theme option
	local dir = saveDir(opt.Title)
	local savedTheme = trim(fileRead(dir .. "/theme.txt") or "")
	if THEMES[savedTheme] then
		Mochi.SetTheme(savedTheme)
	elseif THEMES[o.Theme] then
		Mochi.SetTheme(o.Theme)
	end

	-- The font saved in <Title>/font.txt wins over the Font option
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
		_dir = dir, -- save folder
		_index = {}, -- search entries, one per titled element
		_searching = false,
		_keybinds = {},
		_listening = nil, -- set while a keybind waits for a key
	}
	Mochi.Windows[#Mochi.Windows + 1] = W
	-- Every theme change is saved for next time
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
	-- W.Method(x) and W:Method(x) both work
	local function arg1(a, b)
		if a == W then return b end
		return a
	end
	function W.ClosePopup() end -- replaced by the popup code under "Popups" below

	---------------- Frame ----------------
	-- holder: placed in screen pixels, with the screen-size UIScale.
	-- body: the whole window, with its own UIScale for the open and minimize animations
	-- (scaled from the top centre, like transform-origin 50% 0).
	local holder = frame(gui, { Name = "MochiWindow", ZIndex = 10 })
	local winScale = make("UIScale", { Parent = holder })
	local body = frame(holder, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1) })
	local animScale = make("UIScale", { Parent = body })

	-- A small, tight shadow in plain black (the theme's tinted one read as a glow): 40%
	-- at the edge fading out over 12px, 4px down. Plus a 1px dark edge.
	local WIN_SHADOW = { 22, 6, 4, 0.12, 4, BLACK }
	local shadows = softShadow(body, table.unpack(WIN_SHADOW))
	local edge = box(body, "edge", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 2, 1, 2) }, "edgeA")
	corner(edge, 23)
	local shell = box(body, "bg", { Size = UDim2.fromScale(1, 1) })
	corner(shell, 22)
	local shellStroke = stroke(shell, "strokeStrong", "strokeStrongA", 1)

	-- Background behind the pages (Window:SetBackground). It all sits in one
	-- CanvasGroup, which clips it to the rounded corner and draws it as one picture.
	-- Roblox only redraws that picture when the theme, the style or the window size
	-- changes, so a busy background costs nothing while the hub is open. Nothing moves.
	--   Grid      a faint line grid fading in towards the top right, over a tint
	--   Ribbons   three soft diagonal bands of light
	--   Sparkles  scattered dots and a few twinkles over a faint tint
	--   Duo       acc1 tint from the top left, acc2 from the bottom right
	--   Soft      a plain accent tint from the top right
	--   Plain     just the background colour
	-- The sidebar covers the left of the window, so the shapes sit further right.
	local glowGroup = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = body })
	corner(glowGroup, 22)
	local bgStyles = {}
	do -- its helpers are scoped here: the window function is near Luau's 200-local limit
	-- Light themes need a stronger tint to show on a pale background
	local function strength(T) return T.light and 1.4 or 1 end
	local function layer(name)
		local f = frame(glowGroup, { Name = name, Size = UDim2.fromScale(1, 1), Visible = false })
		bgStyles[name] = f
		return f
	end
	-- Opacities for n stacked layers that add up to a straight fade from peak in the
	-- middle to nothing at the edge, cached per peak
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
	-- A full-size tint: a white frame coloured by a UIGradient and faded by its
	-- Transparency. stops are { position, opacity } pairs.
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
	-- Rotation -45 runs from the bottom left to the top right, 45 from the top left
	-- to the bottom right, 90 from top to bottom

	-- Ribbons: each band is n stacked strips (soft top and bottom edges), faded out
	-- at both ends along its length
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
			make("UIGradient", { Transparency = lengthFade, Parent = f })
		end
	end
	ribbon(-130, 170, "acc1", 0.17)
	ribbon(0, 100, "acc2", 0.15)
	ribbon(105, 64, "glow", 0.13)

	-- Sparkles: the same dots every time (fixed seed), more towards the top right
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
	-- Twinkles: two crossed thin pills that fade out towards their tips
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

	-- Grid: lines in their own CanvasGroup, so one UIGradient fades the whole grid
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

	-- Duo and Soft
	tint(layer("Duo"), 45, "acc1", "acc2", { { 0, 0.12 }, { 0.5, 0 }, { 1, 0.12 } })
	tint(layer("Soft"), -45, "glow", nil, { { 0, 0 }, { 0.45, 0 }, { 1, 0.14 } })
	end

	local content = frame(body, { Name = "Content", Size = UDim2.fromScale(1, 1) })

	---------------- Sidebar ----------------
	local side = box(content, "panel", { Name = "Sidebar", Position = UDim2.fromOffset(8, 8), Size = UDim2.new(0, SIDE_W, 1, -16), ClipsDescendants = true })
	corner(side, 16)
	stroke(side, "stroke", "strokeA", 1)
	local main = frame(content, { Name = "Main", Position = UDim2.fromOffset(8 + SIDE_W + 8, 8), Size = UDim2.new(1, -(SIDE_W + 24), 1, -16) })

	-- Brand: bobbing mochi, title, subtitle pill. Padding 10 8 (sidebar) + 2 4 14 5.
	local brand = frame(side, { Name = "Brand", Size = UDim2.new(1, 0, 0, 60) })
	local brandM = newMascot(brand, 38, "normal")
	brandM.Root.Position = UDim2.fromOffset(13, 12)
	bob(brandM, 3.4)
	local brandText = frame(brand, { Position = UDim2.fromOffset(61, 0), Size = UDim2.new(1, -69, 1, 0) })
	local nameH, pillH = 20, 0
	if opt.SubTitle ~= "" then pillH = math.ceil(measure("Ag", F_BODY_X, 10.5).Y) + 2 end
	local textH = nameH + (pillH > 0 and 4 + pillH or 0)
	local ty = 12 + math.floor((34 - textH) / 2)
	label(brandText, {
		Position = UDim2.fromOffset(0, ty),
		Size = UDim2.new(1, 0, 0, nameH),
		Text = opt.Title,
		FontFace = F_HEAD,
		TextSize = 17,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	if pillH > 0 then
		local pw = math.min(measure(opt.SubTitle, F_BODY_X, 10.5).X + 14, SIDE_W - 69)
		local pill = box(brandText, "acc1", { Position = UDim2.fromOffset(0, ty + nameH + 4), Size = UDim2.fromOffset(pw, pillH) }, 0.15)
		corner(pill, FULL)
		label(pill, {
			Position = UDim2.fromOffset(7, 0),
			Size = UDim2.new(1, -14, 1, 0),
			Text = opt.SubTitle,
			FontFace = F_BODY_X,
			TextSize = 10.5,
			TextColor3 = "acc1",
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
	end

	-- User card at the bottom: avatar with the online dot, name, badge and handle.
	-- The avatar is the player's Roblox headshot inside a 2px accent gradient ring,
	-- on a soft accent tint. The first letter shows until the headshot loads, or for
	-- good with User.Avatar = false.
	local userCard = box(side, "el", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 46) })
	corner(userCard, 13)
	local userStroke = stroke(userCard, "stroke", "strokeA", 1)
	local avatar = box(userCard, WHITE, { Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(32, 32) })
	corner(avatar, FULL)
	gradient(avatar, "acc1", "acc2")
	local avIn = box(avatar, "el", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(28, 28) })
	corner(avIn, FULL)
	local avTint = box(avIn, WHITE, { Size = UDim2.fromScale(1, 1) })
	avTint.BackgroundTransparency = 0.6
	corner(avTint, FULL)
	gradient(avTint, "acc1", "acc2")
	local letter = label(avIn, { Size = UDim2.fromScale(1, 1), Text = firstLetter(opt.UserName), FontFace = F_HEAD, TextSize = 13, TextColor3 = "text" })
	if opt.UserId then
		local head = make("ImageLabel", {
			Name = "Headshot",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = "rbxthumb://type=AvatarHeadShot&id=" .. opt.UserId .. "&w=150&h=150",
			ScaleType = Enum.ScaleType.Crop,
			Parent = avIn,
		})
		corner(head, FULL)
		local function loaded()
			if head.IsLoaded then letter.Visible = false end
		end
		head:GetPropertyChangedSignal("IsLoaded"):Connect(loaded)
		loaded()
	end
	local online = box(avatar, "ok", { Position = UDim2.fromOffset(25, 25), Size = UDim2.fromOffset(6, 6) })
	corner(online, FULL)
	stroke(online, "el", 1, 2)
	local userText = frame(userCard, { Position = UDim2.fromOffset(48, 7), Size = UDim2.new(1, -55, 0, 32) })
	label(userText, {
		Size = UDim2.new(1, 0, 0, 17),
		Text = opt.UserName,
		FontFace = F_BODY_X,
		TextSize = 12.5,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local userSub = label(userText, {
		Position = UDim2.fromOffset(0, 17),
		Size = UDim2.new(1, 0, 0, 15),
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
			t = '<font color="#' .. CUR.acc1:ToHex() .. '"><b>' .. esc(opt.Badge) .. "</b></font> · " .. t
		end
		userSub.Text = t
	end
	paintUserSub()
	themeListeners[#themeListeners + 1] = paintUserSub

	---------------- Top bar ----------------
	local top = frame(main, { Name = "TopBar", Size = UDim2.new(1, 0, 0, TOP_H) })
	local sideBtn = iconButton(top, "panel-left", 30, 15, 9)
	sideBtn.Position = UDim2.fromOffset(2, 8)

	local ctrls = box(top, "input", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 8), Size = UDim2.fromOffset(92, 32) })
	corner(ctrls, 12)
	stroke(ctrls, "stroke", "strokeA", 1)
	local minBtn = iconButton(ctrls, "minus", 28, 15, 9)
	minBtn.Position = UDim2.fromOffset(2, 2)
	local maxBtn = iconButton(ctrls, "square", 28, 15, 9)
	maxBtn.Position = UDim2.fromOffset(32, 2)
	local closeBtn = iconButton(ctrls, "x", 28, 15, 9, { bg = "bad", a = 0.18, fg = "bad" })
	closeBtn.Position = UDim2.fromOffset(62, 2)

	-- Search box. It widens to 220 with an accent ring while focused (search code is
	-- after the tabs).
	local search = box(top, "input", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -100, 0, 7), Size = UDim2.fromOffset(168, 34) })
	corner(search, 11)
	-- A faint border, a little stronger while typing
	local searchStroke = stroke(search, "stroke", "strokeA", 1)
	-- Clear X (.mw-search-x), shown while there's text
	local searchX = button(search, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 0, Visible = false })
	paint(searchX, "BackgroundColor3", "elActive")
	corner(searchX, 6)
	center(Icon(searchX, "x", 11, "sub").Frame)
	local searchIcon = Icon(search, "search", 16, "faint")
	searchIcon.Frame.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Frame.Position = UDim2.new(0, 10, 0.5, 0)
	local searchBox = make("TextBox", {
		Position = UDim2.fromOffset(33, 0),
		Size = UDim2.new(1, -41, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Search features",
		FontFace = F_BODY,
		TextSize = textSize(F_BODY, 12.5),
		TextXAlignment = LEFT,
		ClearTextOnFocus = false,
		Parent = search,
	})
	paint(searchBox, "TextColor3", "text")
	paint(searchBox, "PlaceholderColor3", "faint")

	-- Tab title and description
	local head = frame(top, { Position = UDim2.fromOffset(42, 2), Size = UDim2.new(1, -(42 + 8 + 168 + 8 + 92), 0, 43) })
	local tTitle = label(head, { Size = UDim2.new(1, 0, 0, 24), FontFace = F_HEAD, TextSize = 21, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
	local tDesc = label(head, { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 17), TextSize = 12, TextColor3 = "sub", TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
	-- headIn: the new title rises 6px and fades in over 0.35s
	function W._setHeader(title, desc)
		desc = desc or ""
		tTitle.Text = title or ""
		tDesc.Text = desc
		tDesc.Visible = desc ~= ""
		local y0 = desc ~= "" and 0 or 10
		tTitle.Position = UDim2.fromOffset(0, y0 + 6)
		tDesc.Position = UDim2.fromOffset(0, 32)
		tTitle.TextTransparency = 1
		tDesc.TextTransparency = 1
		tw(tTitle, 0.35, { Position = UDim2.fromOffset(0, y0), TextTransparency = 0 })
		tw(tDesc, 0.35, { Position = UDim2.fromOffset(0, 26), TextTransparency = 0 })
	end

	local pages = frame(main, { Name = "Pages", Position = UDim2.fromOffset(0, TOP_H), Size = UDim2.new(1, 0, 1, -TOP_H) })

	-- Resize grip, bottom right: a small faint corner mark
	local grip = button(body, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(18, 18) })
	local g1 = box(grip, "faint", { Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(2, 6) }, 0.5)
	corner(g1, 1)
	local g2 = box(grip, "faint", { Position = UDim2.fromOffset(6, 10), Size = UDim2.fromOffset(4, 2) }, 0.5)
	corner(g2, 1)

	-- Dialog overlay: tints the window, a click outside the card closes it
	local overlay = button(body, { Name = "Overlay", Size = UDim2.fromScale(1, 1), Visible = false })
	paint(overlay, "BackgroundColor3", "overlay")
	corner(overlay, 22)

	W._body, W._content, W._side, W._main, W._pages, W._top = body, content, side, main, pages, top
	W._searchBox, W._search, W._head = searchBox, search, head

	---------------- Placement and screen scale ----------------
	local size = Vector2.new(W0, H0)
	local moved = false
	local function viewSize()
		return gui.AbsoluteSize
	end
	-- 1 up to 1080p, then grows with the screen height
	local function baseScale()
		return math.max(1, viewSize().Y / 1080)
	end
	local function applySize(w, h)
		size = Vector2.new(w, h)
		holder.Size = UDim2.fromOffset(w, h)
	end
	local function autoCollapse()
		if size.X < AUTO_COLLAPSE_W and not W.Collapsed and W.SetCollapsed then W.SetCollapsed(true) end
	end
	-- Like place() in mochi.js: as big as asked, but no bigger than the screen minus 32.
	-- Only when even the smallest size doesn't fit does the whole window shrink.
	local function place()
		local vs = viewSize()
		if vs.X < 2 or vs.Y < 2 then return end
		local s0 = baseScale()
		local fw = math.floor(math.max(MIN_W, math.min(W0, (vs.X - 32) / s0)))
		local fh = math.floor(math.max(MIN_H, math.min(H0, (vs.Y - 32) / s0)))
		local s = math.clamp(math.min(s0, (vs.X - 32) / fw, (vs.Y - 32) / fh), 0.3, 3)
		winScale.Scale = s
		applySize(fw, fh)
		holder.Position = UDim2.fromOffset(math.floor((vs.X - fw * s) / 2), math.floor((vs.Y - fh * s) / 2))
		autoCollapse()
	end
	local function clampPos(x, y)
		local vs = viewSize()
		local s = winScale.Scale
		return math.clamp(x, 80 - size.X * s, math.max(80 - size.X * s, vs.X - 80)), math.clamp(y, 0, math.max(0, vs.Y - 60))
	end

	---------------- Drag, maximize, resize ----------------
	local dragFrom = nil
	-- Presses on the top bar's buttons and search box are theirs, not a drag
	local function onControl(input)
		local p = pointerPos(input)
		return isOver(sideBtn, p) or isOver(ctrls, p) or isOver(search, p)
	end
	local function startDrag(input)
		if W.Maximized or onControl(input) then return false end
		dragFrom = holder.Position
	end
	local function moveDrag(d)
		moved = true
		local x, y = clampPos(dragFrom.X.Offset + d.X, dragFrom.Y.Offset + d.Y)
		holder.Position = UDim2.fromOffset(x, y)
		W.ClosePopup()
	end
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
			applySize(restore.w, restore.h)
		else
			restore = { pos = holder.Position, w = size.X, h = size.Y }
			maximizeFill()
		end
		W.Maximized = not W.Maximized
		W.ClosePopup()
	end
	-- Double-click the top bar to maximize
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

	local gripFrom = nil
	dragger(grip, function()
		if W.Maximized then return false end
		gripFrom = size
	end, function(d)
		moved = true
		local s = winScale.Scale
		applySize(math.max(GRIP_MIN_W, math.floor(gripFrom.X + d.X / s)), math.max(GRIP_MIN_H, math.floor(gripFrom.Y + d.Y / s)))
		autoCollapse()
	end)

	---------------- Compact sidebar ----------------
	-- The sidebar width animates 184 > 62 over 0.4s. Labels hide straight away, like
	-- the CSS display:none, and the sidebar clips them while it grows back.
	local collapseHooks = {}
	W._collapseHooks = collapseHooks
	function W.SetCollapsed(a, b)
		local v = arg1(a, b) == true
		W.Collapsed = v
		local sw = v and SIDE_W_MIN or SIDE_W
		tw(side, 0.4, { Size = UDim2.new(0, sw, 1, -16) })
		tw(main, 0.4, { Position = UDim2.fromOffset(8 + sw + 8, 8), Size = UDim2.new(1, -(sw + 24), 1, -16) })
		brandText.Visible = not v
		userText.Visible = not v
		userCard.BackgroundTransparency = v and 1 or 0
		userStroke.Enabled = not v
		tw(brandM.Root, 0.4, { Position = UDim2.fromOffset(v and 12 or 13, 12) })
		for _, f in ipairs(collapseHooks) do f(v) end
		local opt2 = Mochi.Options.CompactSidebar
		if opt2 and opt2.Value ~= v and opt2.SetValue then opt2:SetValue(v, true) end
		W.ClosePopup()
	end
	sideBtn.Activated:Connect(function() W.SetCollapsed(not W.Collapsed) end)

	---------------- Transparency ----------------
	-- Lets a little of the game show through: window 80%, sidebar 70%
	function W.SetTransparency(a, b)
		local on = arg1(a, b) == true
		W.Transparent = on
		tw(shell, 0.25, { BackgroundTransparency = on and 0.2 or 0 })
		tw(side, 0.25, { BackgroundTransparency = on and 0.3 or 0 })
	end

	W.Backgrounds = { "Plain", "Grid", "Ribbons", "Sparkles", "Duo", "Soft" }
	function W.SetBackground(a, b)
		local name = tostring(arg1(a, b) or "Plain")
		-- an unknown name (like Aurora or Glow from an old config) falls back to Plain
		if not bgStyles[name] then name = "Plain" end
		W.Background = name
		for k, f in pairs(bgStyles) do f.Visible = k == name end
	end
	W.SetBackground(opt.Background)

	---------------- Show and hide ----------------
	-- Fading every element of the window from Lua each frame lags on slow devices, so
	-- the window fades with a cover frame in the background colour (one tween) and the
	-- shell parts (shadow, edge, frame, border, glow) tween on their own.
	local cover -- made last so it sits on top
	local minTok, fullyShown, shellList = 0, false, nil
	local function captureShell()
		local list = {}
		local function add(obj, prop)
			list[#list + 1] = { obj, prop, obj[prop] }
		end
		for _, f in ipairs(shadows) do add(f, "BackgroundTransparency") end
		add(edge, "BackgroundTransparency")
		add(shell, "BackgroundTransparency")
		add(shellStroke, "Transparency")
		add(glowGroup, "GroupTransparency")
		return list
	end
	local function fadeShell(a, t)
		for _, e in ipairs(shellList) do
			tw(e[1], t, { [e[2]] = 1 - (1 - e[3]) * a })
		end
	end

	-- Minimize and restore animate a stand-in instead of the window: just the shadow,
	-- edge and a shell in the background colour, which is what the window looks like
	-- under the cover anyway. Scaling body makes Roblox resize all ~5000 elements in it
	-- every frame, hidden ones too, which held a fast PC to about 40 fps. The stand-in
	-- is 10 frames. The real window swaps in, unscaled, once it lands.
	local ghost = frame(holder, { Name = "Ghost", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1), Visible = false })
	local ghostScale = make("UIScale", { Parent = ghost })
	local ghostParts = {}
	for _, f in ipairs(softShadow(ghost, table.unpack(WIN_SHADOW))) do ghostParts[#ghostParts + 1] = { f, "BackgroundTransparency" } end
	local ghostEdge = box(ghost, "edge", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 2, 1, 2) }, "edgeA")
	corner(ghostEdge, 23)
	ghostParts[#ghostParts + 1] = { ghostEdge, "BackgroundTransparency" }
	local ghostShell = box(ghost, "bg", { Size = UDim2.fromScale(1, 1) })
	corner(ghostShell, 22)
	ghostParts[#ghostParts + 1] = { ghostShell, "BackgroundTransparency" }
	ghostParts[#ghostParts + 1] = { stroke(ghostShell, "strokeStrong", "strokeStrongA", 1), "Transparency" }
	-- Fades the stand-in to alpha a. Full alpha comes from the theme tokens each time,
	-- so a theme change while minimized is picked up.
	local function ghostFade(a, t, delay)
		for _, e in ipairs(ghostParts) do
			local entry = painted[e[1]]
			local token = entry and entry[e[2]]
			local full = token ~= nil and resolve(token) or 0
			tw(e[1], t, { [e[2]] = 1 - (1 - full) * a }, QUART, OUT, delay)
		end
	end

	-- .is-min: the cover hides the content, then the stand-in shrinks towards the top
	-- and fades out
	local function hideWindow(after)
		minTok = minTok + 1
		local my = minTok
		if fullyShown then shellList = captureShell() end
		fullyShown = false
		local function shrink()
			if my ~= minTok then return end
			if not ghost.Visible then
				ghost.Visible = true
				ghostScale.Scale = animScale.Scale
				ghost.Position = body.Position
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
			shrink() -- still restoring: shrink from where the stand-in is
		else
			cover.Visible = true
			tw(cover, 0.1, { BackgroundTransparency = 0 })
			task.delay(0.1, shrink)
		end
	end

	-- Coming back from minimized: the stand-in grows back with a little overshoot,
	-- then the window takes its place under the cover and the cover fades away
	local function restoreWindow(fromScale, fromY)
		minTok = minTok + 1
		local my = minTok
		if holder.Visible and body.Visible and not ghost.Visible then
			-- minimized and restored before the shrink started: just lift the cover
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
		animScale.Scale = 1
		body.Position = UDim2.fromScale(0.5, 0)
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
		tw(ghostScale, 0.38, { Scale = 1 }, BACK)
		tw(ghost, 0.38, { Position = UDim2.fromScale(0.5, 0) }, BACK)
		task.delay(0.38, function()
			if my ~= minTok then return end
			body.Visible = true
			ghost.Visible = false
			tw(cover, 0.22, { BackgroundTransparency = 1 })
			task.delay(0.22, function()
				if my ~= minTok then return end
				cover.Visible = false
				fullyShown = true
			end)
		end)
	end

	-- Opening (plop keyframes). It plays once, so it scales the real window.
	local function showWindow(fromScale, fromY, plop)
		minTok = minTok + 1
		local my = minTok
		holder.Visible = true
		body.Visible = true
		ghost.Visible = false
		content.Visible = false
		cover.Visible = true
		cover.BackgroundTransparency = 1
		fadeShell(0, 0)
		animScale.Scale = fromScale
		body.Position = UDim2.new(0.5, 0, 0, fromY)
		fadeShell(1, 0.12)
		tw(cover, 0.12, { BackgroundTransparency = 0 })
		if plop then
			-- plop: 0.7 > 1.04 > 0.99 > 1 while rising 24px, overshooting by 4
			seq(animScale, {
				{ 0.315, { Scale = 1.04 }, QUART, OUT },
				{ 0.175, { Scale = 0.99 }, SINE, INOUT },
				{ 0.21, { Scale = 1 }, SINE, INOUT },
			}, "plop")
			seq(body, {
				{ 0.315, { Position = UDim2.new(0.5, 0, 0, -4) }, QUART, OUT },
				{ 0.385, { Position = UDim2.fromScale(0.5, 0) }, SINE, INOUT },
			}, "plop")
		else
			seq(animScale, { { 0.5, { Scale = 1 }, BACK, OUT } }, "plop")
			seq(body, { { 0.5, { Position = UDim2.fromScale(0.5, 0) }, BACK, OUT } }, "plop")
		end
		task.delay(0.12, function()
			if my ~= minTok then return end
			content.Visible = true
			tw(cover, 0.25, { BackgroundTransparency = 1 })
			task.delay(0.25, function()
				if my ~= minTok then return end
				cover.Visible = false
				fullyShown = true
			end)
		end)
	end

	---------------- Floating open button ----------------
	-- Shows while minimized. Drag it anywhere, tap it to bring the window back.
	local floatHolder = frame(gui, { Name = "MochiFloat", Size = UDim2.fromOffset(56, 56), Visible = false, ZIndex = 40 })
	local floatScale = make("UIScale", { Parent = floatHolder })
	local floatInner = frame(floatHolder, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
	local floatPop = make("UIScale", { Scale = 0.4, Parent = floatInner })
	local floatBtn = button(floatInner, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
	paint(floatBtn, "BackgroundColor3", "bg")
	corner(floatBtn, 19)
	-- A plain 1px border, like the window's
	stroke(floatBtn, "strokeStrong", "strokeStrongA", 1)
	local floatM = newMascot(floatBtn, 36, "happy")
	center(floatM.Root)
	local floatList = capture(floatInner)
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
	local function showFloat()
		floatTok = floatTok + 1
		floatScale.Scale = baseScale()
		if not floatPlaced then
			floatPlaced = true
			floatHolder.Position = UDim2.fromOffset(math.floor(viewSize().X / 2 - 28 * floatScale.Scale), 16)
		end
		floatHolder.Visible = true
		floatPop.Scale = 0.4
		tw(floatPop, 0.5, { Scale = 1 }, BACK)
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
			local vs = viewSize()
			local edgeMax = 60 * floatScale.Scale
			floatHolder.Position = UDim2.fromOffset(
				math.clamp(fFrom.X.Offset + d.X, 4, math.max(4, vs.X - edgeMax)),
				math.clamp(fFrom.Y.Offset + d.Y, 4, math.max(4, vs.Y - edgeMax)))
		end
	end, function()
		if not fMoved then W.Minimize(false) end
	end)

	---------------- Minimize ----------------
	function W.Minimize(a, b)
		local state = arg1(a, b)
		if state == nil then state = not W.Minimized end
		state = state == true
		if W.Destroyed or state == W.Minimized then return end
		W.Minimized = state
		if state then
			W.ClosePopup()
			hideWindow()
			showFloat()
		else
			hideFloat()
			restoreWindow(0.5, -30)
		end
	end
	minBtn.Activated:Connect(function() W.Minimize(true) end)
	maxBtn.Activated:Connect(function() W.Maximize() end)

	-- Keys: a keybind that's listening gets the next key (Esc cancels). Otherwise
	-- MinimizeKey toggles the window and keybinds fire, except while typing in a text box.
	local KEYBOARD = Enum.UserInputType.Keyboard
	wtrack(UserInputService.InputBegan:Connect(function(input)
		if W.Destroyed or input.UserInputType ~= KEYBOARD then return end
		if input.KeyCode == Enum.KeyCode.Unknown then return end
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

	---------------- Popups (dropdown lists) ----------------
	-- One popup at a time, owned by the window. It opens under its anchor, or above it
	-- when there's no room below, and stays inside the window. A click outside, a page
	-- scroll, a window drag, a tab switch or a dialog closes it.
	local pop, popAnchor, popOnClose = nil, nil, nil
	overlay.ZIndex = 3 -- dialogs above popups
	function W._popupAnchor() return popAnchor end
	function W._size() return size end
	function W.ClosePopup()
		if not pop then return end
		local p, f = pop, popOnClose
		pop, popAnchor, popOnClose = nil, nil, nil
		p:Destroy()
		if f then f() end
	end
	-- W._openPopup(anchor, build, width, onClose). build(inner, P) fills the popup and
	-- returns its content height. P.Resize(h) changes the height later. Opening the
	-- same anchor again closes it.
	function W._openPopup(anchor, build, width, onClose)
		local same = popAnchor == anchor
		W.ClosePopup()
		if same then return end
		-- Window coordinates in unscaled pixels
		local k = body.AbsoluteSize.X / size.X
		if k <= 0 then k = 1 end
		local ax = (anchor.AbsolutePosition.X - body.AbsolutePosition.X) / k
		local ay = (anchor.AbsolutePosition.Y - body.AbsolutePosition.Y) / k
		local aw, ah = anchor.AbsoluteSize.X / k, anchor.AbsoluteSize.Y / k
		local pw = math.max(width or 0, aw, 200)
		local left = math.clamp(ax + aw - pw, 8, size.X - pw - 8)

		local h = frame(body, { Name = "Popup", ZIndex = 2, Size = UDim2.fromOffset(pw, 40) })
		pop, popAnchor, popOnClose = h, anchor, onClose
		-- A button, so clicks inside don't fall through to the page
		local card = button(h, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
		paint(card, "BackgroundColor3", "bg")
		corner(card, 15)
		stroke(card, "strokeStrong", "strokeStrongA", 1)
		local inner = frame(card, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12) })
		local up = false
		local P = {}
		function P.Resize(ch)
			local ph = ch + 12
			h.Size = UDim2.fromOffset(pw, ph)
			if up then
				h.AnchorPoint = Vector2.new(1, 1)
				h.Position = UDim2.fromOffset(left + pw, ay - 6)
			else
				h.AnchorPoint = Vector2.new(1, 0)
				h.Position = UDim2.fromOffset(left + pw, math.min(ay + ah + 6, size.Y - ph - 8))
			end
		end
		local ch = build(inner, P) or 0
		local below = ay + ah + 6
		up = below + ch + 12 > size.Y - 8 and ay > ch + 12 + 8
		P.Resize(ch)
		-- popIn: scale 0.9 and 6px up, fading in, from the corner next to the anchor
		local sc = make("UIScale", { Scale = 0.9, Parent = h })
		local list = capture(h)
		applyAlpha(list, 0)
		local base = h.Position
		h.Position = base + UDim2.fromOffset(0, up and 6 or -6)
		tw(h, 0.3, { Position = base }, BACK)
		tw(sc, 0.3, { Scale = 1 }, BACK)
		fadeTo(list, 1, 0.2)
		return h
	end
	-- Click or tap outside the popup and its anchor closes it
	wtrack(UserInputService.InputBegan:Connect(function(input)
		if not pop then return end
		local t = input.UserInputType
		if t ~= MB1 and t ~= TOUCH and t ~= Enum.UserInputType.MouseButton2 then return end
		local p = pointerPos(input)
		if isOver(pop, p) or (popAnchor and isOver(popAnchor, p)) then return end
		W.ClosePopup()
	end))

	---------------- Dialogs ----------------
	local dlgTok, dlgCard = 0, nil
	-- Opens a cw x ch card on the overlay. fill(card) builds what's inside.
	function W._openDialog(cw, ch, fill)
		W.ClosePopup()
		dlgTok = dlgTok + 1
		if dlgCard then dlgCard:Destroy() end
		overlay.Visible = true
		paint(overlay, "BackgroundTransparency", invA("overlayA"), 0.25)
		local h = frame(overlay, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0.5, 16), Size = UDim2.fromOffset(cw, ch) })
		dlgCard = h
		local sc = make("UIScale", { Scale = 0.9, Parent = h })
		softShadow(h, 20, 10, 14, 0.06, 4)
		-- A button, so clicks on the card don't reach the overlay behind it
		local card = button(h, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
		paint(card, "BackgroundColor3", "bg")
		corner(card, 20)
		stroke(card, "strokeStrong", "strokeStrongA", 1)
		fill(card)
		local list = capture(h)
		applyAlpha(list, 0)
		fadeTo(list, 1, 0.25)
		tw(h, 0.45, { Position = UDim2.fromScale(0.5, 0.5) }, BACK)
		tw(sc, 0.45, { Scale = 1 }, BACK)
		return card
	end
	function W._closeDialog()
		local my = dlgTok
		local h = dlgCard
		paint(overlay, "BackgroundTransparency", 1, 0.25)
		if h then
			fadeTo(capture(h), 0, 0.2)
			local sc = h:FindFirstChildOfClass("UIScale")
			if sc then tw(sc, 0.25, { Scale = 0.9 }) end
			tw(h, 0.25, { Position = UDim2.new(0.5, 0, 0.5, 16) })
		end
		task.delay(0.3, function()
			if my ~= dlgTok then return end
			overlay.Visible = false
			if h then h:Destroy() end
			if dlgCard == h then dlgCard = nil end
		end)
	end
	overlay.Activated:Connect(function()
		if dlgCard then W._closeDialog() end
	end)

	-- One dialog button (.dlg-btn): kind is "primary" (gradient), "danger" (red) or "normal"
	function W._dialogButton(card, x, y, w, kind, title, onClick)
		local bh = frame(card, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 38) })
		local bb = button(bh, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0 })
		corner(bb, 12)
		local fg = "text"
		if kind == "primary" then
			bb.BackgroundColor3 = WHITE
			gradient(bb, "acc1", "acc2")
			fg = "onAcc"
		elseif kind == "danger" then
			paint(bb, "BackgroundColor3", "bad")
			fg = WHITE
		else
			paint(bb, "BackgroundColor3", "el")
			stroke(bb, "strokeStrong", "strokeStrongA", 1)
		end
		label(bb, { Size = UDim2.fromScale(1, 1), Text = title, FontFace = F_BODY_X, TextSize = 13, TextColor3 = fg })
		onHover(bb, function()
			if kind == "normal" then paint(bb, "BackgroundColor3", "elHover", 0.15) end
			tw(bb, 0.25, { Position = UDim2.fromOffset(0, -1) }, BACK)
		end, function()
			if kind == "normal" then paint(bb, "BackgroundColor3", "el", 0.15) end
			tw(bb, 0.25, { Position = UDim2.fromOffset(0, 0) }, BACK)
		end)
		pressScale(bb, bb, 0.96)
		bb.Activated:Connect(onClick)
		return bb
	end

	-- Window:Dialog({ Title, Content, Mood, Buttons = { { Title, Style, Callback } } })
	-- The first button is the primary one. Style = "Danger" makes a red button.
	function W.Dialog(a, b)
		local d = arg1(a, b) or {}
		local title = tostring(d.Title or "")
		local text = tostring(d.Content or "")
		local btns = type(d.Buttons) == "table" and #d.Buttons > 0 and d.Buttons or { { Title = "OK" } }
		local cw = math.min(340, size.X - 32)
		local inner = cw - 40
		local _, th = textBlock(title, F_HEAD, 19, inner, 1)
		local y = 18 + 56 + 6
		local titleY = y
		y = y + th
		local textY, ch = 0, 0
		if text ~= "" then
			_, ch = textBlock(text, F_BODY_S, 13, inner, 1.25)
			textY = y + 6
			y = textY + ch
		end
		local btnY = y + 18
		W._openDialog(cw, btnY + 38 + 20, function(card)
			local m = newMascot(card, 62, d.Mood or "normal")
			m.Root.AnchorPoint = Vector2.new(0.5, 0)
			m.Root.Position = UDim2.new(0.5, 0, 0, 18)
			bob(m, 2.6)
			label(card, {
				Position = UDim2.fromOffset(20, titleY),
				Size = UDim2.new(1, -40, 0, th),
				Text = title,
				FontFace = F_HEAD,
				TextSize = 19,
				TextWrapped = true,
			})
			if text ~= "" then
				label(card, {
					Position = UDim2.fromOffset(20, textY),
					Size = UDim2.new(1, -40, 0, ch),
					Text = text,
					FontFace = F_BODY_S,
					TextSize = 13,
					TextColor3 = "sub",
					TextWrapped = true,
					LineHeight = 1.25,
					TextYAlignment = TOP,
				})
			end
			local n = #btns
			local bw = (inner - 8 * (n - 1)) / n
			for i, bt in ipairs(btns) do
				local kind = "normal"
				if bt.Style == "Danger" then
					kind = "danger"
				elseif i == 1 then
					kind = "primary"
				end
				W._dialogButton(card, 20 + (i - 1) * (bw + 8), btnY, bw, kind, tostring(bt.Title or "OK"), function()
					W._closeDialog()
					safeCall(bt.Callback)
				end)
			end
		end)
	end

	---------------- Close and destroy ----------------
	function W.OnUnload(a, b)
		local f = arg1(a, b)
		if type(f) == "function" then unloadFns[#unloadFns + 1] = f end
	end
	-- Called when the GUI itself is removed (the script ran again): no animation, just
	-- stop everything and run the OnUnload functions
	function W._unloaded()
		if W.Destroyed then return end
		W.Destroyed = true
		for _, c in ipairs(wconns) do c:Disconnect() end
		for _, f in ipairs(unloadFns) do safeCall(f) end
	end
	-- Window:Destroy(true) closes without the "Unloaded" notification (the key system uses
	-- it when the hub closes for a new key, which shows its own message).
	function W.Destroy(a, b)
		local quiet = a == true or b == true
		if W.Destroyed then return end
		W.Destroyed = true
		for _, c in ipairs(wconns) do c:Disconnect() end
		hideFloat()
		hideWindow(function()
			holder:Destroy()
			floatHolder:Destroy()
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

	---------------- Intro splash ----------------
	if opt.Intro then
		local intro = box(body, "bg", { Name = "Intro", Size = UDim2.fromScale(1, 1), ClipsDescendants = true })
		corner(intro, 22)
		-- radial-gradient(circle at 50% 45%, glow, transparent 55%) at 18%
		local ig = frame(intro, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(500, 500) })
		local IN = 6
		local ia = radialAlphas(IN, 0.18)
		for j = IN, 1, -1 do
			local k = j / IN
			local f = box(ig, "glow", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(k, k) }, ia[j])
			corner(f, FULL)
		end
		-- Mochi 92 wide, shadow 64x8, title, status line, loading bar (175 tall in all)
		local col = frame(intro, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -40, 0, 175) })
		local im = newMascot(col, 92, "happy")
		im.Root.AnchorPoint = Vector2.new(0.5, 0)
		im.Root.Position = UDim2.fromScale(0.5, 0)
		local sh = box(col, BLACK, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 85), Size = UDim2.fromOffset(64, 8) }, 0.25)
		corner(sh, FULL)
		local shScale = make("UIScale", { Parent = sh })
		local iTitle = label(col, { Position = UDim2.fromOffset(0, 107), Size = UDim2.new(1, 0, 0, 28), Text = opt.Title, FontFace = F_HEAD, TextSize = 24 })
		local iSub = label(col, { Position = UDim2.fromOffset(0, 138), Size = UDim2.new(1, 0, 0, 17), Text = "Waking up the mochi…", TextSize = 12.5, TextColor3 = "sub" })
		local bar = box(col, "input", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 169), Size = UDim2.fromOffset(170, 6) })
		corner(bar, 9)
		local fill = box(bar, WHITE, { Size = UDim2.fromScale(0, 1) })
		corner(fill, FULL)
		gradient(fill, "acc1", "acc2")

		dropIn(im, 0)
		shadowIn(shScale, sh, 0)
		task.delay(1.05, function()
			if isAlive(im.Root) then bob(im, 1.6) end
		end)
		rise(iTitle, 0.45)
		rise(iSub, 0.55)
		rise(bar, 0.6)
		tw(fill, 1.3, { Size = UDim2.fromScale(1, 1) }, QUART, OUT, 0.6)
		task.delay(0.9, function() iSub.Text = "Loading features…" end)
		task.delay(1.65, function() iSub.Text = "Ready!" end)
		task.delay(2.05, function()
			fadeTo(capture(intro), 0, 0.4)
		end)
		task.delay(2.5, function() intro:Destroy() end)
	end

	cover = box(body, "bg", { Name = "Cover", Size = UDim2.fromScale(1, 1), Visible = false })
	corner(cover, 22)

	---------------- Sidebar tabs and pages ----------------
	-- Highlight pill (.mw-pill): soft accent gradient with an accent border. It slides
	-- to the selected tab and sits under the tab buttons.
	local pill = box(side, WHITE, { Name = "Pill", Position = UDim2.fromOffset(8, 60), Size = UDim2.new(1, -16, 0, 40) })
	pill.BackgroundTransparency = 1
	corner(pill, 12)
	-- linear-gradient(90deg, acc1 at 15%, acc2 at 6%)
	local pillGrad = gradient(pill, "acc1", "acc2", 0)
	pillGrad.Transparency = NumberSequence.new(0.85, 0.94)
	local pillStroke = stroke(pill, "acc1", 0.22, 1)
	paint(pillStroke, "Transparency", 1)
	local pillShown = false
	local function showPill(on)
		if on == pillShown then return end
		pillShown = on
		tw(pill, 0.2, { BackgroundTransparency = on and 0 or 1 })
		paint(pillStroke, "Transparency", on and 0.78 or 1, 0.2)
	end

	local nav = make("ScrollingFrame", {
		Name = "Nav",
		Position = UDim2.fromOffset(8, 60),
		Size = UDim2.new(1, -16, 1, -122),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = side,
	})
	make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = nav })
	-- Bottom tabs (Bottom = true) sit above the user card, 6px under the list
	local navBot = frame(side, { Name = "NavBottom", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -62), Size = UDim2.new(1, -16, 0, 0) })
	make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = navBot })
	make("UIPadding", { PaddingTop = UDim.new(0, 6), Parent = navBot })
	local nBottom = 0
	local function navBotH()
		if nBottom == 0 then return 0 end
		return 6 + nBottom * 40 + (nBottom - 1) * 2
	end

	-- Items in the nav list, in order, for working out where a tab sits before Roblox
	-- has laid the list out
	local navItems, navOrder = {}, 0
	local function navAdd(o, h)
		navOrder = navOrder + 1
		o.LayoutOrder = navOrder
		local item = { o = o, h = h }
		navItems[#navItems + 1] = item
		return item
	end
	local function navOffset(item)
		local y = 0
		for _, it in ipairs(navItems) do
			if it == item then return y end
			y = y + it.h() + 2
		end
		return y
	end

	-- Moves the pill to the selected tab. Tabs are always 40 tall, so a tab's on-screen
	-- height gives the scale, which keeps this right even mid-animation.
	local function movePill(animate)
		local t = W.Selected
		if not t or W._searching then
			showPill(false)
			return
		end
		local btn = t._btn
		local y, visible = nil, true
		if btn.AbsoluteSize.Y > 1 then
			local k = btn.AbsoluteSize.Y / 40
			y = (btn.AbsolutePosition.Y - side.AbsolutePosition.Y) / k
			if not t.Bottom then
				local navTop = (nav.AbsolutePosition.Y - side.AbsolutePosition.Y) / k
				local navH = nav.AbsoluteSize.Y / k
				visible = not (y + 40 < navTop + 4 or y > navTop + navH - 4)
			end
		elseif t.Bottom then
			y = (size.Y - 16) - 62 - navBotH() + 6 + (t._bottomIndex - 1) * 42
		else
			y = 60 + navOffset(t._item)
		end
		showPill(visible)
		local pos = UDim2.fromOffset(8, y)
		if animate then
			tw(pill, 0.5, { Position = pos })
		else
			pill.Position = pos
		end
	end
	W._movePill = movePill
	nav:GetPropertyChangedSignal("CanvasPosition"):Connect(function() movePill(false) end)
	side:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() movePill(false) end)
	collapseHooks[#collapseHooks + 1] = function()
		task.delay(0.42, function() movePill(false) end)
	end

	-- Window:AddTabGroup(label): small uppercase label above a group of tabs. In compact
	-- mode it turns into a thin line.
	function W.AddTabGroup(a, b)
		local text = tostring(arg1(a, b) or "")
		local first = #navItems == 0 -- :first-child gets less space on top
		local normalH = first and 22 or 32
		local g = frame(nav, { Name = "Group", Size = UDim2.new(1, 0, 0, W.Collapsed and 17 or normalH) })
		local lbl = label(g, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 10, 1, -6),
			Size = UDim2.new(1, -20, 0, 15),
			Text = upperText(text),
			FontFace = F_BODY_X,
			TextSize = 10.5,
			TextColor3 = "faint",
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Visible = not W.Collapsed,
		})
		local line = box(g, "strokeStrong", { Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, 1), Visible = W.Collapsed }, "strokeStrongA")
		navAdd(g, function() return g.Size.Y.Offset end)
		collapseHooks[#collapseHooks + 1] = function(v)
			lbl.Visible = not v
			line.Visible = v
			g.Size = UDim2.new(1, 0, 0, v and 17 or normalH)
		end
	end

	-- Page enter (pageIn): the page slides up 12px while a cover in the background
	-- colour fades away, so the page looks like it fades in with one tween
	pages.ClipsDescendants = true
	local pageCover = box(pages, "bg", { Name = "PageCover", Size = UDim2.fromScale(1, 1), ZIndex = 5, Visible = false })
	local enterTok = 0
	local function pageEnter(page)
		enterTok = enterTok + 1
		local my = enterTok
		page.Position = UDim2.fromOffset(0, 12)
		tw(page, 0.38, { Position = UDim2.fromOffset(0, 0) })
		pageCover.Visible = true
		pageCover.BackgroundTransparency = shell.BackgroundTransparency
		tw(pageCover, 0.38, { BackgroundTransparency = 1 })
		task.delay(0.38, function()
			if my == enterTok then pageCover.Visible = false end
		end)
	end

	-- Window:AddTab({ Title, Icon, Description, Bottom }) -> Tab
	function W.AddTab(a, b)
		local d = arg1(a, b) or {}
		local tab = {
			Title = tostring(d.Title or "Tab"),
			Icon = d.Icon or "circle",
			Description = d.Description and tostring(d.Description) or "",
			Bottom = d.Bottom == true,
			Active = false,
		}
		local btn = button(tab.Bottom and navBot or nav, { Name = tab.Title, Size = UDim2.new(1, 0, 0, 40) })
		paint(btn, "BackgroundColor3", "elHover")
		corner(btn, 12)

		-- Icon chip (28x28). In compact mode it moves to the middle (x 9 instead of 7).
		local chipBox = frame(btn, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, W.Collapsed and 9 or 7, 0.5, 0), Size = UDim2.fromOffset(28, 28) })
		local chip = box(chipBox, WHITE, { Size = UDim2.fromScale(1, 1) })
		chip.BackgroundTransparency = 1
		corner(chip, 9)
		gradient(chip, "chip1", "chip2")
		local icOut = Icon(chip, tab.Icon, 16, "sub")
		center(icOut.Frame)
		local icFill, popScale = nil, nil

		local lbl = label(btn, {
			Position = UDim2.fromOffset(45, 0),
			Size = UDim2.new(1, -52, 1, 0),
			Text = tab.Title,
			TextSize = 13.5,
			TextColor3 = "sub",
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Visible = not W.Collapsed,
		})

		-- Active: gradient chip tilted -7deg, white filled icon that pops, text colour label
		local function setActive(on)
			tab.Active = on
			btn.BackgroundTransparency = 1
			tw(chip, 0.25, { BackgroundTransparency = on and 0 or 1 })
			tw(chip, 0.45, { Rotation = on and -7 or 0 }, BACK)
			paint(lbl, "TextColor3", on and "text" or "sub", 0.2)
			if on then
				if not icFill then
					icFill = Icon(chip, tab.Icon, 16, WHITE, { Fill = true })
					center(icFill.Frame)
					popScale = make("UIScale", { Parent = icFill.Frame })
				end
				icOut.Frame.Visible = false
				icFill.Frame.Visible = true
				popScale.Scale = 1
				seq(popScale, { { 0.16, { Scale = 1.22 }, SINE, OUT }, { 0.24, { Scale = 1 }, BACK, OUT } }, "pop")
			else
				icOut.Frame.Visible = true
				icOut.SetColor("sub", 0.2)
				if icFill then icFill.Frame.Visible = false end
			end
		end

		-- Hover (not when active): el-hover at 75% and text-coloured label and icon
		onHover(btn, function()
			if tab.Active then return end
			tw(btn, 0.2, { BackgroundTransparency = 0.25 })
			paint(lbl, "TextColor3", "text", 0.2)
			icOut.SetColor("text", 0.2)
		end, function()
			if tab.Active then return end
			tw(btn, 0.2, { BackgroundTransparency = 1 })
			paint(lbl, "TextColor3", "sub", 0.2)
			icOut.SetColor("sub", 0.2)
		end)

		local page = make("ScrollingFrame", {
			Name = tab.Title,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageTransparency = 0,
			-- the cards get narrower when the bar shows, so they never sit under it
			VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Visible = false,
			ZIndex = 1,
			Parent = pages,
		})
		paint(page, "ScrollBarImageColor3", "elActive")
		make("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 10), -- gap between the cards and the scrollbar
			PaddingBottom = UDim.new(0, 16),
			Parent = page,
		})
		make("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page })
		page:GetPropertyChangedSignal("CanvasPosition"):Connect(function() W.ClosePopup() end)

		-- Elements go straight on the tab, or in a section: Tab:AddSection(title)
		tab._W = W
		containerAPI(tab, W, page, tab, nil)
		tab.AddSection = method(tab, function(title)
			title = tostring(title or "")
			local ctx = tab._ctx
			sectionHeader(page, title, ctx.count() == 0, ctx.next())
			local group = frame(page, { Name = title, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ctx.next() })
			make("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = group })
			local sec = { Title = title }
			return containerAPI(sec, W, group, tab, title)
		end)

		tab._btn, tab._page, tab._setActive = btn, page, setActive
		W.Tabs[#W.Tabs + 1] = tab
		if tab.Bottom then
			nBottom = nBottom + 1
			tab._bottomIndex = nBottom
			btn.LayoutOrder = nBottom
			navBot.Size = UDim2.new(1, -16, 0, navBotH())
			nav.Size = UDim2.new(1, -16, 1, -(122 + navBotH()))
		else
			tab._item = navAdd(btn, function() return 40 end)
		end
		collapseHooks[#collapseHooks + 1] = function(v)
			lbl.Visible = not v
			tw(chipBox, 0.4, { Position = UDim2.new(0, v and 9 or 7, 0.5, 0) })
		end
		btn.Activated:Connect(function() W.SelectTab(tab) end)
		if not W.Selected then W.SelectTab(tab) end
		return tab
	end

	-- Window:SelectTab(n or tab). n counts from 1 in the order the tabs were added.
	function W.SelectTab(a, b)
		local t = arg1(a, b)
		if type(t) == "number" then t = W.Tabs[t] end
		if type(t) ~= "table" or not t._btn then return end
		if W._searching and W._clearSearch then W._clearSearch() end
		if t == W.Selected then return end
		W.ClosePopup()
		for _, x in ipairs(W.Tabs) do
			if x ~= t and x.Active then x._setActive(false) end
			x._page.Visible = x == t
		end
		t._setActive(true)
		W._setHeader(t.Title, t.Description)
		pageEnter(t._page)
		local first = W.Selected == nil
		W.Selected = t
		movePill(not first)
	end

	---------------- Search ----------------
	-- Typing lists matching elements from every tab on a results page. Picking one
	-- jumps to its tab, scrolls it to the middle and flashes its border.
	local results = make("ScrollingFrame", {
		Name = "Results",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = pages,
	})
	paint(results, "ScrollBarImageColor3", "elActive")
	make("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 16),
		Parent = results,
	})
	make("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = results })

	-- No matches (.sr-empty): worried mascot, title and a line of text
	local empty = frame(results, { Name = "Empty", Size = UDim2.new(1, 0, 0, 208), Visible = false })
	local emptyM = newMascot(empty, 64, "worried")
	emptyM.Root.AnchorPoint = Vector2.new(0.5, 0)
	emptyM.Root.Position = UDim2.new(0.5, 0, 0, 40)
	label(empty, { Position = UDim2.fromOffset(0, 108), Size = UDim2.new(1, 0, 0, 20), Text = "No matches", FontFace = F_HEAD, TextSize = 16 })
	local emptyText = label(empty, {
		Position = UDim2.fromOffset(10, 132),
		Size = UDim2.new(1, -20, 0, 36),
		TextSize = 12.5,
		TextColor3 = "sub",
		TextYAlignment = TOP,
		TextWrapped = true,
	})

	-- Title with the match in the accent colour (<mark>)
	local function highlight(text, q, c)
		local i = string.find(string.lower(text), q, 1, true)
		if not i then return esc(text) end
		local j = i + #q - 1
		return esc(text:sub(1, i - 1)) .. '<font color="#' .. c:ToHex() .. '">' .. esc(text:sub(i, j)) .. "</font>" .. esc(text:sub(j + 1))
	end

	local pick -- set below
	-- One result button per index entry, made the first time it matches
	local function srFor(it)
		if it._sr then return it._sr end
		local slot = frame(results, { Name = it.title, Size = UDim2.new(1, 0, 0, 50) })
		local b = button(slot, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = WHITE })
		local g = make("UIGradient", { Rotation = 90, Parent = b })
		paint(g, "Color", elBg("elTop"))
		corner(b, 13)
		local s = stroke(b, "stroke", "strokeA", 1)
		local chip = box(b, "acc1", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), Size = UDim2.fromOffset(30, 30) }, 0.15)
		corner(chip, 10)
		center(Icon(chip, it.icon or it.tab.Icon, 17, "acc1").Frame)
		-- Type pill on the right (.sr-type)
		local pw = measure(it.type, F_BODY_X, 10.5).X + 16
		local tp = box(b, "input", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(pw, 19) })
		corner(tp, 10)
		stroke(tp, "stroke", "strokeA", 1)
		label(tp, { Size = UDim2.fromScale(1, 1), Text = it.type, FontFace = F_BODY_X, TextSize = 10.5, TextColor3 = "sub" })
		local tx = 9 + 30 + 11
		local title = label(b, {
			Position = UDim2.fromOffset(tx, 8),
			Size = UDim2.new(1, -(tx + 11 + pw + 12), 0, 17),
			FontFace = F_BODY_X,
			TextSize = 13,
			RichText = true,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		label(b, {
			Position = UDim2.fromOffset(tx, 26),
			Size = UDim2.new(1, -(tx + 11 + pw + 12), 0, 15),
			Text = it.tab.Title .. (it.section and it.section ~= "" and (" › " .. it.section) or ""),
			TextSize = 11.5,
			TextColor3 = "faint",
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		-- Hover: accent border and a 3px nudge right
		onHover(b, function()
			paint(s, "Color", "acc1", 0.15)
			paint(s, "Transparency", 0, 0.15)
			tw(b, 0.25, { Position = UDim2.fromOffset(3, 0) }, BACK)
		end, function()
			paint(s, "Color", "stroke", 0.15)
			paint(s, "Transparency", invA("strokeA"), 0.15)
			tw(b, 0.25, { Position = UDim2.fromOffset(0, 0) }, BACK)
		end)
		b.Activated:Connect(function() pick(it) end)
		it._sr = { slot = slot, title = title }
		return it._sr
	end

	local muted = false -- set while clearSearch empties the box
	local shown = {} -- entries listed right now
	local function setX(on)
		searchX.Visible = on
		searchBox.Size = UDim2.new(1, on and -66 or -41, 1, 0)
	end

	local function clearSearch()
		muted = true
		searchBox.Text = ""
		muted = false
		setX(false)
		W._searching = false
		results.Visible = false
		if W.Selected then
			W.Selected._page.Visible = true
			W._setHeader(W.Selected.Title, W.Selected.Description)
		end
		movePill(false)
	end
	W._clearSearch = clearSearch

	local function runSearch()
		if muted then return end
		local raw = searchBox.Text
		local shownText = trim(raw)
		local q = string.lower(shownText)
		setX(raw ~= "")
		if q == "" then
			if W._searching then clearSearch() end
			return
		end
		W.ClosePopup()
		if not W._searching then
			W._searching = true
			for _, x in ipairs(W.Tabs) do x._page.Visible = false end
			results.Visible = true
			results.CanvasPosition = Vector2.new()
			movePill(false)
		end
		for _, it in ipairs(shown) do it._sr.slot.Visible = false end
		shown = {}
		for _, it in ipairs(W._index) do
			if string.find(string.lower(it.title .. " " .. it.desc), q, 1, true) then
				shown[#shown + 1] = it
			end
		end
		local n = #shown
		W._setHeader("Search", n > 0 and (n .. " result" .. (n > 1 and "s" or "") .. ' for "' .. shownText .. '"') or "")
		empty.Visible = n == 0
		emptyText.Text = 'Nothing called "' .. shownText .. '" in this hub.'
		for i, it in ipairs(shown) do
			local sr = srFor(it)
			sr.slot.LayoutOrder = i
			sr.slot.Visible = true
			paint(sr.title, "Text", function(T) return highlight(it.title, q, T.acc1) end)
		end
	end

	-- Opens the result's tab, scrolls the element to the middle and flashes it
	pick = function(it)
		clearSearch()
		W.SelectTab(it.tab)
		task.spawn(function()
			RunService.Heartbeat:Wait() -- let the page lay out first
			if W.Destroyed then return end
			local page = it.tab._page
			local slot = it.R._slot
			-- CanvasPosition is in unscaled pixels, so divide by the GUI scale (tabs are 40 tall)
			local k = it.tab._btn.AbsoluteSize.Y / 40
			if k <= 0 then k = 1 end
			local delta = (slot.AbsolutePosition.Y + slot.AbsoluteSize.Y / 2) - (page.AbsolutePosition.Y + page.AbsoluteSize.Y / 2)
			local maxY = math.max(0, (page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y) / k)
			local y = math.clamp(page.CanvasPosition.Y + delta / k, 0, maxY)
			tw(page, 0.45, { CanvasPosition = Vector2.new(0, y) })
			it.R.Flash()
		end)
	end

	-- Focus look: 168 to 220 wide, a slightly stronger border and the icon in text colour
	local function focusLook(on)
		local w = on and 220 or 168
		tw(search, 0.35, { Size = UDim2.fromOffset(w, 34) }, BACK)
		tw(head, 0.35, { Size = UDim2.new(1, -(42 + 8 + w + 8 + 92), 0, 43) }, BACK)
		paint(searchStroke, "Transparency", on and invA("strokeStrongA") or invA("strokeA"), 0.15)
		searchIcon.SetColor(on and "sub" or "faint", 0.15)
	end
	searchBox:GetPropertyChangedSignal("Text"):Connect(runSearch)
	searchBox.Focused:Connect(function() focusLook(true) end)
	-- Enter opens the first result
	searchBox.FocusLost:Connect(function(enter)
		focusLook(false)
		if enter and W._searching and shown[1] then pick(shown[1]) end
	end)
	-- Esc clears
	wtrack(UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Escape and searchBox:IsFocused() then
			clearSearch()
			searchBox:ReleaseFocus()
		end
	end))
	searchX.Activated:Connect(clearSearch)

	---------------- Open ----------------
	place()
	wtrack(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if W.Destroyed then return end
		floatScale.Scale = baseScale()
		if W.Maximized then
			maximizeFill()
		elseif not moved then
			place()
		else
			local p = holder.Position
			local x, y = clampPos(p.X.Offset, p.Y.Offset)
			holder.Position = UDim2.fromOffset(x, y)
		end
	end))
	if opt.Transparency then
		W.Transparent = true
		shell.BackgroundTransparency = 0.2
		side.BackgroundTransparency = 0.3
	end
	shellList = captureShell()
	showWindow(0.7, 24, true)
	return W
end

------------------------------------------------------------------------
-- InterfaceManager: live session info and the interface settings (mochi.js)
------------------------------------------------------------------------

-- M:Fn(tab) and M.Fn(tab) both work
local function managerArg(M, a, b)
	if a == M then return b end
	return a
end

local function two(n)
	return string.format("%02d", n)
end
-- 75 -> "1:15", 3725 -> "1:02:05"
local function clockText(s)
	s = math.max(0, math.floor(s))
	local head = s >= 3600 and (math.floor(s / 3600) .. ":" .. two(math.floor(s / 60) % 60)) or tostring(math.floor(s / 60))
	return head .. ":" .. two(s % 60)
end
-- 7500 -> "2h 05m"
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

-- InterfaceManager:BuildInfoSection(tab, { Key = { Premium, ExpiresIn } }): a Session
-- section with session time, players, ping, FPS, server uptime and either the key's
-- time left (when Key is given) or the executor's name. Works in every game. Call it
-- first so it sits at the top of Settings.
-- Key from the key system (the Key a built game script's hub gets) also adds a "Get a new
-- key" button under the stats: it asks first, then Key.GetNewKey() closes the hub (this
-- window, through Key.OnStop) and opens the key screen for a new key.
function InterfaceManager.BuildInfoSection(a, b, c)
	local tab, o = a, b
	if a == InterfaceManager then tab, o = b, c end
	o = type(o) == "table" and o or {}
	local W = tab._W
	local sec = tab:AddSection("Session")
	local t0 = os.clock()
	-- Key time left: Lifetime for premium, a countdown for a free key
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
	-- "Get a new key", right under Key left, when the hub runs through the key system
	if type(o.Key) == "table" and type(o.Key.GetNewKey) == "function" and not o.Key.Premium then
		-- The key system closes this window when the hub stops for a new key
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
	-- Frames counted per second, read once a second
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
			-- Key.TimeLeft (from the key system) follows a key extended on the key page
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

-- InterfaceManager:BuildInterfaceSection(tab): theme cards, Transparency, Compact
-- sidebar and the Minimize bind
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
	return sec
end

------------------------------------------------------------------------
-- SaveManager: configs as JSON files (Folder/configs/<name>.json)
------------------------------------------------------------------------

local HttpService = game:GetService("HttpService")
local SaveManager = { Folder = nil, Ignore = {} }
Mochi.SaveManager = SaveManager
-- The config section's own options never go in a config
local CONFIG_OWN = { ConfigName = true, ConfigList = true }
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

-- SaveManager:SetFolder("MochiHub/BloxFruits")
function SaveManager.SetFolder(a, b)
	SaveManager.Folder = cleanFolder(managerArg(SaveManager, a, b))
end

-- SaveManager:SetIgnoreIndexes({ "SomeOption" }): options that never go in a config
function SaveManager.SetIgnoreIndexes(a, b)
	for _, id in ipairs(managerArg(SaveManager, a, b) or {}) do SaveManager.Ignore[id] = true end
end

-- SaveManager:IgnoreThemeSettings(): leave the theme and interface settings out of configs
function SaveManager.IgnoreThemeSettings()
	for _, id in ipairs(THEME_SETTINGS) do SaveManager.Ignore[id] = true end
end

-- One option as plain JSON data, by its Type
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
			-- Selected values that aren't in the list right now are kept too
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
	elseif t == "Dropdown" and d.multi then
		obj:SetValue(type(d.value) == "table" and d.value or {})
	elseif d.value ~= nil or t == "Dropdown" then
		obj:SetValue(d.value)
	end
end

-- SaveManager:Save(name) -> ok, error
function SaveManager.Save(a, b)
	local name = cfgName(managerArg(SaveManager, a, b))
	if not name then return false, "Type a config name first." end
	if not X.writefile then return false, "This executor can't write files." end
	local data = { objects = {} }
	for id, obj in pairs(Mochi.Options) do
		if type(id) == "string" and not CONFIG_OWN[id] and not SaveManager.Ignore[id] then
			local d = packOption(obj)
			if d then data.objects[id] = d end
		end
	end
	local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
	if not ok then return false, "Couldn't encode the config." end
	if not fileWrite(cfgDir() .. "/" .. name .. ".json", json) then return false, "Couldn't write the file." end
	return true
end

-- SaveManager:Load(name) -> ok, error
function SaveManager.Load(a, b)
	local name = cfgName(managerArg(SaveManager, a, b))
	if not name then return false, "Pick a config first." end
	local raw = fileRead(cfgDir() .. "/" .. name .. ".json")
	if not raw or raw == "" then return false, "Couldn't find \"" .. name .. "\"." end
	local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
	if not ok or type(data) ~= "table" or type(data.objects) ~= "table" then return false, "That config file is broken." end
	for id, d in pairs(data.objects) do
		local obj = Mochi.Options[id]
		if obj and not CONFIG_OWN[id] and not SaveManager.Ignore[id] then unpackOption(obj, d) end
	end
	return true
end

-- SaveManager:Delete(name)
function SaveManager.Delete(a, b)
	local name = cfgName(managerArg(SaveManager, a, b))
	if name then fileDelete(cfgDir() .. "/" .. name .. ".json") end
end

-- SaveManager:List() -> config names, sorted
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
	if name then fileWrite(cfgDir() .. "/autoload.txt", name) else fileDelete(cfgDir() .. "/autoload.txt") end
end

-- SaveManager:LoadAutoloadConfig(): loads the autoload config, if there is one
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

-- SaveManager:BuildConfigSection(tab): config name, config list, Create, Load, Delete,
-- Set as autoload and the autoload paragraph
function SaveManager.BuildConfigSection(a, b)
	local tab = managerArg(SaveManager, a, b)
	local W = tab._W
	if not SaveManager.Folder then SaveManager.Folder = W._dir end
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
			SaveManager.SetAutoload(name)
			autoload:SetDesc(autoText())
		end,
	})
	autoload = sec:AddParagraph({ Title = "Autoload", Content = autoText(), Type = "Info" })
	return sec
end

------------------------------------------------------------------------
-- Internals for tests and tools. Not part of the public API.
------------------------------------------------------------------------

local ICON_NAMES = {}
for k in pairs(ICONS) do ICON_NAMES[#ICON_NAMES + 1] = k end
table.sort(ICON_NAMES)

Mochi._internal = {
	THEMES = THEMES, buildTheme = buildTheme, theme = function() return CUR end,
	paint = paint, resolve = resolve, invA = invA, onTheme = function(f) themeListeners[#themeListeners + 1] = f end,
	make = make, frame = frame, box = box, label = label, button = button, corner = corner, stroke = stroke,
	gradient = gradient, tw = tw, anim = anim, seq = seq, capture = capture, applyAlpha = applyAlpha, fadeTo = fadeTo,
	loopTween = loopTween, radialAlphas = radialAlphas, softShadow = softShadow, center = center,
	measure = measure, textBlock = textBlock, track = track, dragger = dragger, onHover = onHover,
	pressScale = pressScale, iconButton = iconButton, rise = rise, bob = bob, esc = esc,
	Icon = Icon, ICON_NAMES = ICON_NAMES, HAS_FILL = ICONS_FILL, iconShapes = iconShapes,
	newMascot = newMascot, dropIn = dropIn, shadowIn = shadowIn,
	getGui = getGui, addScale = addScale, register = register, fire = fire, method = method, trim = trim,
	fileRead = fileRead, fileWrite = fileWrite, fileDelete = fileDelete, clip = clip,
	F_HEAD = F_HEAD, F_BODY = F_BODY, F_BODY_S = F_BODY_S, F_BODY_X = F_BODY_X,
	mix = mix, amix = amix, hex = hex, WHITE = WHITE, BLACK = BLACK,
}

log("loaded version " .. Mochi.Version)
return Mochi
