local options = ...
local MochiKey = assert(loadstring([===[
local MochiKey = { Version = "2.6" }
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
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
	setclipboard = fnOrNil(setclipboard) or fnOrNil(toclipboard),
}
local SAY = {
	hello = "Hiii~ I'm Mochi! Bring me a key and I'll open the script just for you!",
	get = "Go grab a key, okay? I'll wait right here~",
	empty = "Hehe, you forgot the key, silly!",
	checking = "Ooh, a key! Lemme take a peek…",
	invalid = "Aww, that key doesn't fit… wanna try again?",
	expired = "Oh no, this key fell asleep! Grab a fresh one~",
	revoked = "Oh… this key was turned off. Grab a new one~",
	replaced = "Oops, that's your old key! Paste your new one~",
	wrongDevice = "Hmm, this key belongs to another device… grab your own, it's free~",
	banned = "Sorry… this device isn't allowed to use the script.",
	offline = "Uh oh, I can't reach the key kitchen… try again in a minute?",
	slow = "Whoa, too many tries! Wait a minute and try again~",
	ok = "Yaaay, it fits! Come on in~",
	help = "Don't worry! My friends on Discord will help you~",
}
local STEPS = {
	{ "Get a key", "One click on the key page" },
	{ "Copy your key", "Shows up right away" },
	{ "Paste it here", "Then press the arrow" },
}
local HINT = "Your key is saved, so you only enter it once."
local THEMES = {
	Mochi = {
		bg = "#15111e", deep = "#0d0a14", el = "#1f1a2c", elTop = "#251f34", elHover = "#2a2339", input = "#120e1a",
		ss = { 255, 255, 255, 0.12 }, s = { 255, 255, 255, 0.07 },
		text = "#f7f1ff", sub = "#aca3c4", faint = "#6f6788",
		acc1 = "#ff8fcf", acc2 = "#a78bfa", knob = "#fff6fb", leaf = "#6ee7c8", glow = "#a78bfa",
		ok = "#5fd3a0", warn = "#f5c15a", bad = "#ff6b86",
		btn1 = "#e4579f", btn2 = "#8f6ef0",
	},
	Sakura = {
		bg = "#1e1219", deep = "#120a10", el = "#2a1922", elTop = "#311d28", elHover = "#36202c", input = "#170d13",
		ss = { 255, 180, 210, 0.14 }, s = { 255, 180, 210, 0.08 },
		text = "#fff0f6", sub = "#c9a3b5", faint = "#8a6878",
		acc1 = "#ff7eb6", acc2 = "#f9a8d4", knob = "#fff6fb", leaf = "#6fbf7f", glow = "#f9a8d4",
		ok = "#5fd3a0", warn = "#f5c15a", bad = "#ff6b86",
		btn1 = "#e0457f", btn2 = "#f06fa8",
	},
	Matcha = {
		bg = "#121813", deep = "#0a0e0a", el = "#1a231c", elTop = "#1f2a21", elHover = "#233026", input = "#0d120e",
		ss = { 210, 255, 210, 0.12 }, s = { 210, 255, 210, 0.07 },
		text = "#eef6ea", sub = "#9db39a", faint = "#62775f",
		acc1 = "#a6dd9c", acc2 = "#e3f0a0", knob = "#f7fbef", leaf = "#a6dd9c", glow = "#e3f0a0",
		ok = "#7fe0a8", warn = "#f0cf6a", bad = "#ff7d8f",
		btn1 = "#4b9455", btn2 = "#74a03c",
	},
	Ube = {
		bg = "#170e25", deep = "#0e0818", el = "#22163a", elTop = "#281a43", elHover = "#2d1f4a", input = "#120a1e",
		ss = { 210, 180, 255, 0.14 }, s = { 210, 180, 255, 0.08 },
		text = "#f3ecff", sub = "#b3a3cf", faint = "#776992",
		acc1 = "#d4b3ff", acc2 = "#9b7bff", knob = "#f8f2ff", leaf = "#d4b3ff", glow = "#9b7bff",
		ok = "#6fe0b0", warn = "#f5c76a", bad = "#ff7b96",
		btn1 = "#9a6cf0", btn2 = "#6e4fe0",
	},
	Hojicha = {
		bg = "#1a1411", deep = "#100c0a", el = "#241c17", elTop = "#2a211b", elHover = "#2e241e", input = "#130e0b",
		ss = { 255, 220, 190, 0.12 }, s = { 255, 220, 190, 0.07 },
		text = "#f8eee6", sub = "#bba796", faint = "#7d6b5e",
		acc1 = "#f0b07c", acc2 = "#f8d9a8", knob = "#fff7ee", leaf = "#9bc48a", glow = "#f8d9a8",
		ok = "#8fd6a0", warn = "#f5c86a", bad = "#ff8a80",
		btn1 = "#c06f38", btn2 = "#cf8a4c",
	},
	Yuzu = {
		bg = "#1a160b", deep = "#0e0b04", el = "#251f10", elTop = "#2b2413", elHover = "#302816", input = "#120f06",
		ss = { 255, 220, 140, 0.14 }, s = { 255, 220, 140, 0.08 },
		text = "#fff8e6", sub = "#c4b38a", faint = "#85774f",
		acc1 = "#f5b324", acc2 = "#ffd66b", knob = "#fffaf0", leaf = "#8cc46a", glow = "#ffd66b",
		ok = "#6fe0a8", warn = "#f5c86a", bad = "#ff7d8f",
		btn1 = "#c98a0b", btn2 = "#e0a21a",
	},
}
local WHITE = Color3.new(1, 1, 1)
local BLURPLE = Color3.fromRGB(88, 101, 242)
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
	local T = {}
	for k, v in pairs(d) do
		if type(v) == "string" then T[k] = hex(v) end
	end
	T.ss = Color3.fromRGB(d.ss[1], d.ss[2], d.ss[3])
	T.ssA = d.ss[4]
	T.s = Color3.fromRGB(d.s[1], d.s[2], d.s[3])
	T.sA = d.s[4]
	T.accText = d.accText and hex(d.accText) or T.acc1
	T.light = d.light == true
	T.okDeep = mix(T.ok, 0.7, hex("#0b4a35"))
	T.sayBg = mix(T.acc1, 0.13, T.elTop)
	return T
end
local F_HEAD = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local F_BODY = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
local F_BODY_X = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local F_MONO = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
local F_MONO_SEMI = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Medium)
local C = Vector2.new(0.5, 0.5)
local SMOOTH = 0.02
local FULL = UDim.new(1, 0)
local OUT = Enum.EasingDirection.Out
local INOUT = Enum.EasingDirection.InOut
local IN_ = Enum.EasingDirection.In
local QUART = Enum.EasingStyle.Quart
local BACK = Enum.EasingStyle.Back
local SINE = Enum.EasingStyle.Sine
local LINEAR = Enum.EasingStyle.Linear
local LEFT = Enum.TextXAlignment.Left
local AUTO_X = Enum.AutomaticSize.X
local function trim(s)
	return (tostring(s or ""):match("^%s*(.-)%s*$"))
end
local function log(...)
	print("[MochiKey]", ...)
end
local function safeCall(f, ...)
	if type(f) == "function" then task.spawn(f, ...) end
end
local function timeLeft(r)
	if r.Premium == true then return "Premium key, never expires" end
	local s = tonumber(r.ExpiresIn)
	if not s then return "Key accepted" end
	return string.format("%dh %dm left on your key", math.floor(s / 3600), math.floor(s / 60) % 60)
end
local function keyNotice(opt, r, welcomeBack)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = opt.Title,
			Text = (welcomeBack and "Welcome back! " or "Key accepted! ") .. timeLeft(r) .. ".",
			Duration = 6,
		})
	end)
end
local function callAndWait(f, ...)
	local args = table.pack(...)
	local state = { done = false }
	local thread = task.spawn(function()
		state.result = f(table.unpack(args, 1, args.n))
		state.done = true
	end)
	while not state.done and coroutine.status(thread) ~= "dead" do
		task.wait()
	end
	return state.done, state.result
end
local function make(class, props)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	local parent = nil
	for k, v in pairs(props) do
		if k == "Parent" then parent = v else o[k] = v end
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
local function box(parent, color, props)
	props = props or {}
	props.BackgroundColor3 = color
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 0 end
	return frame(parent, props)
end
local TEXT_K = 1.15
local TEXT_MIN = 13
local MONO_K = 1.3
local function textSize(font, size)
	if font and font.Family:find("Mono") then return size * MONO_K end
	return math.max(size * TEXT_K, TEXT_MIN)
end
local function label(parent, props)
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	if props.FontFace == nil then props.FontFace = F_BODY end
	props.TextSize = textSize(props.FontFace, props.TextSize or 14)
	if props.Text == nil then props.Text = "" end
	props.Parent = parent
	return make("TextLabel", props)
end
local function button(parent, props)
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	props.Text = props.Text or ""
	props.AutoButtonColor = false
	if props.TextSize then props.TextSize = textSize(props.FontFace or F_BODY, props.TextSize) end
	props.Parent = parent
	return make("TextButton", props)
end
local function corner(o, r)
	local u = r
	if typeof(r) ~= "UDim" then u = UDim.new(0, r or 0) end
	return make("UICorner", { CornerRadius = u, Parent = o })
end
local function stroke(o, color, alpha, thickness)
	return make("UIStroke", {
		Color = color,
		Transparency = 1 - (alpha or 1),
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = o,
	})
end
local function gradient(o, c1, c2, rot)
	return make("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rot or 45, Parent = o })
end
local function tw(o, t, props, style, dir, delay)
	if not t or t <= 0 then
		for k, v in pairs(props) do o[k] = v end
		return nil
	end
	local tween = TweenService:Create(o, TweenInfo.new(t, style or QUART, dir or OUT, 0, false, delay or 0), props)
	tween:Play()
	return tween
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
local function legacyFont(name, fallback)
	local ok, v = pcall(function() return Enum.Font[name] end)
	if ok and v then return v end
	return fallback
end
local E_BOLD = Enum.Font.GothamBold
local E_MEDIUM = Enum.Font.GothamMedium
local E_MONO = legacyFont("RobotoMono", Enum.Font.Code)
local measureCache = {}
local function measure(text, font, size, width)
	width = width or 10000
	local key = text .. "|" .. font.Family .. "|" .. tostring(font.Weight) .. "|" .. size .. "|" .. width
	local hit = measureCache[key]
	if hit then return hit end
	local enum, k = E_MEDIUM, 1.06
	if font.Family:find("Mono") then
		enum, k = E_MONO, 1
	elseif font.Weight == Enum.FontWeight.Bold then
		enum, k = E_BOLD, 1.04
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
local function textBlock(text, font, size, width, lh)
	local single = measure("Ag", font, size).Y
	local b = measure(text, font, size, width)
	local lines = math.max(1, math.floor(b.Y / single + 0.5))
	return lines, math.ceil(lines * single * (lh or 1)) + 2, b.X
end
local function wave(now, period, shift)
	return 0.5 - 0.5 * math.cos(2 * math.pi * ((now + (shift or 0)) / period))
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
		props.BackgroundColor3 = color
		props.BackgroundTransparency = 1 - alpha
		local f = frame(holder, props)
		corner(f, radius)
		parts[#parts + 1] = { f, "BackgroundColor3" }
		return f
	end
	local function outline(props, radius, sw)
		local f = frame(holder, props)
		corner(f, radius)
		local s = stroke(f, color, alpha, thick(sw))
		parts[#parts + 1] = { s, "Color" }
		return f
	end
	for _, s in ipairs(shapes) do
		local k = s[1]
		if k == "line" then
			local x1, y1, x2, y2 = s[2], s[3], s[4], s[5]
			local w = thick(s[6]) / px
			local dx, dy = x2 - x1, y2 - y1
			local len = math.sqrt(dx * dx + dy * dy)
			solid({
				AnchorPoint = C,
				Position = P((x1 + x2) / 2, (y1 + y2) / 2),
				Size = S(len + w, w),
				Rotation = math.deg(math.atan2(dy, dx)),
			}, FULL)
		elseif k == "dot" then
			solid({ AnchorPoint = C, Position = P(s[2], s[3]), Size = S(s[4] * 2, s[5] * 2) }, FULL)
		elseif k == "ring" then
			local sw = thick(s[5]) / px
			local d = math.max(s[4] * 2 - sw, 0.1)
			outline({ AnchorPoint = C, Position = P(s[2], s[3]), Size = S(d, d) }, FULL, s[5])
		elseif k == "rect" then
			local x, y, w, h, r, rot = s[2], s[3], s[4], s[5], s[6], s[7]
			local rad = FULL
			if r ~= "full" then rad = UDim.new(0, (r or 0) * px) end
			solid({ AnchorPoint = C, Position = P(x + w / 2, y + h / 2), Size = S(w, h), Rotation = rot or 0 }, rad)
		elseif k == "box" then
			local x, y, w, h, r, sw0, rot = s[2], s[3], s[4], s[5], s[6], s[7], s[8]
			local sw = thick(sw0) / px
			outline({
				AnchorPoint = C,
				Position = P(x + w / 2, y + h / 2),
				Size = S(w - sw, h - sw),
				Rotation = rot or 0,
			}, UDim.new(0, math.max(r - sw / 2, 0) * px), sw0)
		elseif k == "arc" or k == "cap" then
			local x1, x2, y, sag = s[2], s[3], s[4], s[5]
			local sw, dir = 0, s[6]
			if k == "arc" then
				sw = thick(s[6]) / px
				dir = s[7]
			end
			local c = x2 - x1
			local R = (c * c / 4 + sag * sag) / (2 * sag)
			local cx = (x1 + x2) / 2
			local cy, top, bottom
			if dir == "up" then
				cy, top, bottom = y - sag + R, y - sag - sw / 2, y
			else
				cy, top, bottom = y + sag - R, y, y + sag + sw / 2
			end
			local cb = { x1 - sw, top, c + sw * 2, bottom - top }
			local clipF = frame(holder, { Position = P(cb[1], cb[2]), Size = S(cb[3], cb[4]), ClipsDescendants = true })
			local inner
			if k == "arc" then
				inner = draw(clipF, cb, px, { { "ring", cx, cy, R, s[6] } }, color, alpha)
				local ends = draw(holder, bx, px, { { "dot", x1, y, sw / 2, sw / 2 }, { "dot", x2, y, sw / 2, sw / 2 } }, color, alpha)
				for _, p in ipairs(ends) do parts[#parts + 1] = p end
			else
				inner = draw(clipF, cb, px, { { "dot", cx, cy, R, R } }, color, alpha)
			end
			for _, p in ipairs(inner) do parts[#parts + 1] = p end
		elseif k == "dome" then
			local cx, cy, r, cut = s[2], s[3], s[4], s[5]
			local cb = { cx - r, cy - r, r * 2, cut - (cy - r) }
			local clipF = frame(holder, { Position = P(cb[1], cb[2]), Size = S(cb[3], cb[4]), ClipsDescendants = true })
			for _, p in ipairs(draw(clipF, cb, px, { { "dot", cx, cy, r, r } }, color, alpha)) do
				parts[#parts + 1] = p
			end
		elseif k == "text" then
			local t = label(holder, {
				AnchorPoint = C,
				Position = P(s[2], s[3]),
				Size = S(s[4] * 1.3, s[4] * 1.3),
				Text = s[5],
				FontFace = F_BODY_X,
				TextSize = s[4] * px,
				TextColor3 = color,
				TextTransparency = 1 - alpha,
			})
			t.TextSize = s[4] * px
			parts[#parts + 1] = { t, "TextColor3" }
		end
	end
	return parts
end
local ICONS = {
	key = {
		{ "ring", 7.5, 15.5, 5.5, 2 },
		{ "line", 21, 2, 11.4, 11.6, 2 },
		{ "line", 15.5, 7.5, 18.5, 10.5, 2 },
		{ "line", 18.5, 10.5, 22, 7, 2 },
		{ "line", 22, 7, 19, 4, 2 },
	},
	keyFill = {
		{ "ring", 7.5, 15.5, 4.1, 3.8 },
		{ "line", 11.6, 11.4, 21, 2, 2.6 },
		{ "line", 15.5, 7.5, 18.5, 10.5, 2.6 },
		{ "line", 18.5, 4.5, 21, 7, 2.6 },
	},
	x = { { "line", 18, 6, 6, 18, 2 }, { "line", 6, 6, 18, 18, 2 } },
	check = { { "line", 20, 6, 9, 17, 2 }, { "line", 9, 17, 4, 12, 2 } },
	checkFill = { { "line", 20, 6, 9, 17, 3 }, { "line", 9, 17, 4, 12, 3 } },
	arrow = { { "line", 4.5, 12, 18.5, 12, 2.8 }, { "line", 12, 5, 19, 12, 2.8 }, { "line", 19, 12, 12, 19, 2.8 } },
	alert = {
		{ "line", 12, 3.2, 2.6, 19.6, 2 },
		{ "line", 2.6, 19.6, 21.4, 19.6, 2 },
		{ "line", 21.4, 19.6, 12, 3.2, 2 },
		{ "line", 12, 9, 12, 13, 2 },
		{ "dot", 12, 16.8, 1.15, 1.15 },
	},
	xCircle = { { "ring", 12, 12, 10, 2 }, { "line", 15, 9, 9, 15, 2 }, { "line", 9, 9, 15, 15, 2 } },
	checkCircle = { { "ring", 12, 12, 10, 2 }, { "line", 9, 12, 11, 14, 2 }, { "line", 11, 14, 15, 10, 2 } },
	clock = { { "ring", 12, 12, 10, 2 }, { "line", 12, 6, 12, 12, 2 }, { "line", 12, 12, 16, 14, 2 } },
	help = { { "ring", 12, 12, 10, 2 }, { "text", 12, 12, 13, "?" } },
	chevronLeft = { { "line", 15, 18, 9, 12, 2 }, { "line", 9, 12, 15, 6, 2 } },
	arrowLeft = { { "line", 19.5, 12, 5.5, 12, 2.6 }, { "line", 12, 5, 5, 12, 2.6 }, { "line", 5, 12, 12, 19, 2.6 } },
	discord = {
		{ "rect", 3, 7, 18, 11.5, 5.5 },
		{ "rect", 4.4, 4.8, 6, 6, 2, -18 },
		{ "rect", 13.6, 4.8, 6, 6, 2, 18 },
		{ "rect", 2.4, 11, 5, 8.6, 2.5, 12 },
		{ "rect", 16.6, 11, 5, 8.6, 2.5, -12 },
	},
	external = { { "line", 7, 17, 17, 7, 2.4 }, { "line", 8, 7, 17, 7, 2.4 }, { "line", 17, 7, 17, 16, 2.4 } },
	chevronRight = { { "line", 9, 18, 15, 12, 2 }, { "line", 15, 12, 9, 6, 2 } },
	clipboard = { { "box", 4, 4, 16, 18, 2, 2 }, { "box", 8, 2, 8, 4, 1, 2 } },
	clipboardFill = { { "rect", 3.5, 4, 17, 18, 2.5 }, { "rect", 8.5, 1.5, 7, 4.5, 1.2 } },
	link = { { "box", 11.5, 2.5, 7, 13, 3.5, 2.6, 45 }, { "box", 5.5, 8.5, 7, 13, 3.5, 2.6, 45 } },
	message = { { "rect", 3, 3, 18, 14, 2.5 }, { "rect", 3, 11, 5, 10, 1.5 } },
	heart = { { "dot", 7.7, 9.6, 4.7, 4.7 }, { "dot", 16.3, 9.6, 4.7, 4.7 }, { "rect", 7.1, 9.4, 9.8, 9.8, 1.5, 45 } },
}
local function Icon(parent, name, size, color, alpha)
	local f = frame(parent, { Size = UDim2.fromOffset(size, size) })
	local parts = draw(f, { 0, 0, 24, 24 }, size / 24, ICONS[name], color, alpha or 1)
	local I = { Frame = f }
	function I.SetColor(c, t)
		for _, p in ipairs(parts) do
			if t and t > 0 then
				tw(p[1], t, { [p[2]] = c })
			else
				p[1][p[2]] = c
			end
		end
	end
	return I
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
local function newMascot(parent, w, T, mood)
	local h = math.floor(w * 58 / 64 + 0.5)
	local px = w / 64
	local M = { looking = false, talking = false, mood = nil }
	local root = frame(parent, { Size = UDim2.fromOffset(w, h) })
	local body = frame(root, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(1, 1) })
	M.Root, M.Body, M.H = root, body, h
	draw(body, BOX, px, { { "line", 32.5, 11, 39.5, 4.5, 5.5 } }, T.leaf)
	local function bodyShapes(e)
		return {
			{ "rect", 6 - e, 18 - e, 52 + e * 2, 37 + e * 2, "full" },
			{ "dot", 32, 33.25, 21.25 + e, 21.25 + e },
		}
	end
	local e = (T.light and 1.6 or 1) / 2
	draw(body, BOX, px, bodyShapes(e), T.light and T.acc1 or BLACK, T.light and 0.4 or 0.12)
	draw(body, BOX, px, bodyShapes(0), T.knob)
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
		M.eyes, M.mouth, M.look, M.blinkK = nil, nil, nil, 1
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
			{ 0.15, { Size = UDim2.fromScale(0.94, 1.08), Position = UDim2.fromScale(0.5, 1 - 4 / h) } },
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
	task.spawn(function()
		while true do
			task.wait(4.3)
			if not root:IsDescendantOf(game) then break end
			for _, e in ipairs(M.eyes or {}) do
				local s = e.size
				seq(e.f, {
					{ 0.11, { Size = UDim2.fromScale(s.X.Scale, s.Y.Scale * 0.1) }, QUART, OUT },
					{ 0.2, { Size = s }, QUART, OUT },
				}, "blink")
			end
			task.wait(0.3)
		end
	end)
	return M
end
local function dropIn(M, delay)
	local list = capture(M.Root)
	applyAlpha(list, 0)
	local b, h = M.Body, M.H
	b.Size = UDim2.fromScale(0.9, 1.1)
	b.Position = UDim2.fromScale(0.5, 1 - 160 / h)
	task.delay(delay or 0, function()
		anim(0.45, function(a) applyAlpha(list, a) end, QUART)
		seq(b, {
			{ 0.45, { Size = UDim2.fromScale(1.25, 0.72), Position = UDim2.fromScale(0.5, 1) }, QUART, OUT },
			{ 0.2, { Size = UDim2.fromScale(0.92, 1.08), Position = UDim2.fromScale(0.5, 1 - 14 / h) }, QUART, OUT },
			{ 0.2, { Size = UDim2.fromScale(1.05, 0.95), Position = UDim2.fromScale(0.5, 1) }, QUART, OUT },
			{ 0.15, { Size = UDim2.fromScale(1, 1) }, QUART, OUT },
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
local function softShadow(parent, pos, size, radius, color, alpha)
	for i = 0, 3 do
		local g = i * 7
		local f = box(parent, color, {
			AnchorPoint = C,
			Position = pos,
			Size = size + UDim2.fromOffset(g, g),
			BackgroundTransparency = 1 - alpha,
			ZIndex = 0,
		})
		corner(f, radius + g / 2)
	end
end
local function shine(btn)
	local s = stroke(btn, WHITE, 1, 1)
	pcall(function() s.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
	make("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(0.3, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = s,
	})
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
		if dir and X.makefolder and not (X.isfolder and X.isfolder(dir)) then X.makefolder(dir) end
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
local KNOWN_REASONS = { Expired = true, Revoked = true, Replaced = true, Invalid = true, WrongDevice = true, Banned = true, Offline = true, RateLimited = true }
local function validate(opt, key)
	local ok, r = callAndWait(opt.Validate, key)
	if not ok then
		warn("[MochiKey] Validate errored (the error is printed above), so the key counts as wrong")
		return { Valid = false, Reason = "Invalid" }, true
	end
	if type(r) ~= "table" then r = { Valid = r == true } end
	r.Valid = r.Valid == true
	r.Premium = r.Premium == true
	r.ExpiresIn = tonumber(r.ExpiresIn)
	if not r.Valid and not KNOWN_REASONS[r.Reason] then r.Reason = "Invalid" end
	return r, false
end
local function keyLink(opt)
	if type(opt.KeyLink) ~= "function" then return tostring(opt.KeyLink) end
	local ok, url = callAndWait(opt.KeyLink)
	if ok and type(url) == "string" and url ~= "" then return url end
	warn("[MochiKey] KeyLink function failed, using KeyLinkFallback")
	return opt.KeyLinkFallback
end
local COL_W = 520
local PAD_X = 32
local CONTENT_W = COL_W - PAD_X * 2
local HERO_X = 8
local MASCOT_W = 88
local MASCOT_H = 80
local HERO_GAP = 18
local SAY_W = COL_W - HERO_X * 2 - MASCOT_W - HERO_GAP
local SAY_TEXT_W = SAY_W - 36
local CARD_GAP = 22
local HERO_SIDE_W = 360
local SIDE_GAP = 20
local SIDE_MIN = 0.6
local DC_SOFT = hex("#8c95ff")
local ORBIT_SHAPES = {
	ring = { { "ring", 50, 50, 38, 9 } },
	rsquare = { { "box", 14, 14, 72, 72, 16, 9 } },
	tri = { { "line", 50, 14, 88, 82, 9 }, { "line", 88, 82, 12, 82, 9 }, { "line", 12, 82, 50, 14, 9 } },
	plus = { { "line", 50, 16, 50, 84, 13 }, { "line", 16, 50, 84, 50, 13 } },
	dot = { { "dot", 50, 50, 32, 32 } },
}
local ORBIT_LIST = {
	{ "rsquare", 10, 18, 70, 18, 40, 1, 0.45 },
	{ "tri", 85, 16, 64, -12, 46, 2, 0.45 },
	{ "plus", 20, 74, 38, 0, 30, 2, 0.5 },
	{ "ring", 82, 72, 56, 0, 0, 1, 0.45 },
	{ "plus", 90, 44, 28, 20, 28, 1, 0.5 },
	{ "dot", 6, 48, 16, 0, 0, 1, 0.6 },
	{ "dot", 72, 8, 12, 0, 0, 2, 0.6 },
	{ "dot", 30, 92, 14, 0, 0, 2, 0.5 },
	{ "tri", 6, 88, 40, 40, 36, 1, 0.35 },
	{ "rsquare", 94, 90, 44, -20, 34, 2, 0.35 },
}
local function spin(o, period, reverse)
	local from = o.Rotation
	local to = reverse and from - 360 or from + 360
	local t = TweenService:Create(o, TweenInfo.new(period, LINEAR, OUT, -1), { Rotation = to })
	t:Play()
	return t
end
local function buildScreen(opt, K, T, keyPath)
	local reduced = false
	pcall(function() reduced = GuiService.ReducedMotionEnabled == true end)
	local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local alive, leaving = true, false
	local conns, scales = {}, {}
	K.view, K.busy, K.done, K.lastSay = "key", false, false, "hello"
	local layoutMode = "column"
	local function heroWidth(mode) return (mode or layoutMode) == "side" and HERO_SIDE_W or COL_W end
	local function sayWidth(mode) return heroWidth(mode) - HERO_X * 2 - MASCOT_W - HERO_GAP end
	local show, say, check, success, leave, notify, toast, setMsg, setField, stepDone, copyDiscord, openKeyPage
	local parent = guiParent()
	if parent then
		local old = parent:FindFirstChild("MochiKey")
		if old then old:Destroy() end
	end
	local oldBlur = Lighting:FindFirstChild("MochiKeyBlur")
	if oldBlur then oldBlur:Destroy() end
	local gui = make("ScreenGui", {
		Name = "MochiKey",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1000,
	})
	local blur = make("BlurEffect", { Name = "MochiKeyBlur", Size = 0, Parent = Lighting })
	local function addScale(o)
		local u = make("UIScale", { Parent = o })
		scales[#scales + 1] = u
		return u
	end
	local root = button(gui, { Name = "Root", Size = UDim2.fromScale(1, 1), Modal = true, Selectable = false })
	local backdrop = frame(root, { Name = "Backdrop", Size = UDim2.fromScale(1, 1) })
	box(backdrop, T.deep, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.14 })
	local topLight = box(backdrop, T.bg, { Size = UDim2.fromScale(1, 0.7) })
	make("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
		Parent = topLight,
	})
	local glow, orbitScale, shapeHolders
	do
		glow = frame(backdrop, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(900, 900) })
		local GLOW_N = 18
		local glowA = radialAlphas(GLOW_N, 0.14)
		for j = GLOW_N, 1, -1 do
			local k = j / GLOW_N
			local f = box(glow, T.glow, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(k, k), BackgroundTransparency = 1 - glowA[j] })
			corner(f, FULL)
		end
		local orbit = frame(backdrop, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(0, 0) })
		orbitScale = make("UIScale", { Parent = orbit })
		local function planet(ring, pos, size, color)
			for _, g in ipairs({ { 4.2, 0.06 }, { 2.6, 0.12 }, { 1.7, 0.22 } }) do
				local f = box(ring, color, { AnchorPoint = C, Position = pos, Size = UDim2.fromOffset(size * g[1], size * g[1]), BackgroundTransparency = 1 - g[2] })
				corner(f, FULL)
			end
			local d = box(ring, color, { AnchorPoint = C, Position = pos, Size = UDim2.fromOffset(size, size) })
			corner(d, FULL)
		end
		local function ring(size, color, alpha, dashed)
			local r = frame(orbit, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), Rotation = SMOOTH })
			if dashed then
				local n = math.floor(size * math.pi / 16)
				for i = 0, n - 1 do
					local a = (i / n) * 2 * math.pi
					local d = box(r, color, {
						AnchorPoint = C,
						Position = UDim2.new(0.5, math.cos(a) * size / 2, 0.5, math.sin(a) * size / 2),
						Size = UDim2.fromOffset(7, 1.5),
						Rotation = math.deg(a) + 90,
						BackgroundTransparency = 1 - alpha,
					})
					corner(d, FULL)
				end
			else
				local c = frame(r, { Size = UDim2.fromScale(1, 1) })
				corner(c, FULL)
				stroke(c, color, alpha, 1.5)
			end
			return r
		end
		local ringC = ring(1260, T.acc1, 0.12, false)
		local ringB = ring(940, T.acc2, 0.3, true)
		planet(ringB, UDim2.fromScale(0.5, 0), 18, T.acc2)
		planet(ringB, UDim2.fromScale(0.5, 1), 12, T.acc1)
		local ringA = ring(660, T.acc1, 0.26, false)
		planet(ringA, UDim2.fromScale(0.5, 0), 18, T.acc1)
		local _ = ringC
		shapeHolders = {}
		for _, sh in ipairs(ORBIT_LIST) do
			local kind, x, y, size, rot, period, c, o = table.unpack(sh)
			local holder = frame(backdrop, { AnchorPoint = C, Position = UDim2.fromScale(x / 100, y / 100), Size = UDim2.fromOffset(size, size), Rotation = rot + SMOOTH })
			draw(holder, { 0, 0, 100, 100 }, size / 100, ORBIT_SHAPES[kind], c == 2 and T.acc2 or T.acc1, o)
			shapeHolders[#shapeHolders + 1] = { f = holder, size = size, period = period }
		end
		for _, rot in ipairs({ 0, 90 }) do
			local v = box(backdrop, BLACK, { Size = UDim2.fromScale(1, 1) })
			make("UIGradient", {
				Rotation = rot,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.62),
					NumberSequenceKeypoint.new(0.22, 1),
					NumberSequenceKeypoint.new(0.78, 1),
					NumberSequenceKeypoint.new(1, 0.62),
				}),
				Parent = v,
			})
		end
		if not reduced then
			spin(ringA, 50)
			spin(ringB, 80, true)
			for _, s in ipairs(shapeHolders) do
				if s.period > 0 then spin(s.f, s.period) end
			end
		end
	end
	local layer = frame(root, { Name = "Content", Size = UDim2.fromScale(1, 1) })
	local function cornerPill(o)
		corner(o, 10)
		stroke(o, T.ss, T.ssA, 1)
	end
	local closeHolder = frame(layer, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 20), Size = UDim2.fromOffset(40, 40), ZIndex = 3 })
	addScale(closeHolder)
	local closeBtn = button(closeHolder, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.bg, BackgroundTransparency = 0.25 })
	center(closeBtn)
	cornerPill(closeBtn)
	local closeIcon = Icon(closeBtn, "x", 17, T.sub)
	center(closeIcon.Frame)
	local footer = label(layer, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -20),
		Size = UDim2.fromOffset(360, 16),
		Text = opt.Title .. "   ·   " .. opt.Footer,
		TextSize = 12,
		TextColor3 = T.faint,
		ZIndex = 2,
	})
	addScale(footer)
	local column = frame(layer, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(COL_W, 600) })
	local colScale = addScale(column)
	local hero = nil
	local heroRow = frame(column, { Size = UDim2.new(1, 0, 0, 100) })
	local heroStack = frame(heroRow, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, HERO_X, 0.5, 0), Size = UDim2.fromOffset(MASCOT_W, MASCOT_H + 16) })
	local heroFloat = frame(heroStack, { Size = UDim2.fromOffset(MASCOT_W, MASCOT_H), Rotation = SMOOTH })
	hero = newMascot(heroFloat, MASCOT_W, T, "normal")
	local heroShadowHolder = frame(heroStack, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0, MASCOT_H + 8), Size = UDim2.fromOffset(58, 8), Rotation = SMOOTH })
	local heroShadowScale = make("UIScale", { Parent = heroShadowHolder })
	local heroShadow = box(heroShadowHolder, BLACK, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.65 })
	corner(heroShadow, FULL)
	local bubbleHolder = frame(heroRow, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, HERO_X + MASCOT_W + HERO_GAP, 0.5, 0), Size = UDim2.fromOffset(SAY_W, 70) })
	local bubble = box(bubbleHolder, T.elTop, { Size = UDim2.fromScale(1, 1), ZIndex = 1 })
	corner(bubble, 12)
	stroke(bubble, T.ss, T.ssA, 1)
	softShadow(bubbleHolder, UDim2.new(0.5, 0, 0.5, 12), UDim2.new(1, -36, 1, -36), 12, BLACK, 0.08)
	local bubbleScale = make("UIScale", { Parent = bubble })
	local tail = box(bubble, T.elTop, { AnchorPoint = C, Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 12), Rotation = 45, ZIndex = 2 })
	corner(tail, 2)
	stroke(tail, T.ss, T.ssA, 1)
	box(bubble, T.elTop, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(10, 20), ZIndex = 3 })
	label(bubble, {
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.new(1, -36, 0, 15),
		Text = "Mochi",
		FontFace = F_BODY_X,
		TextSize = 12,
		TextColor3 = T.acc1,
		TextXAlignment = LEFT,
		ZIndex = 4,
	})
	local sayLabel = label(bubble, {
		Position = UDim2.fromOffset(18, 29),
		Size = UDim2.new(1, -36, 1, -43),
		FontFace = F_BODY,
		TextSize = 16,
		TextColor3 = T.text,
		TextWrapped = true,
		TextXAlignment = LEFT,
		TextYAlignment = Enum.TextYAlignment.Top,
		LineHeight = 1.1,
		ZIndex = 4,
	})
	loopTween(heroFloat, 2, { Position = UDim2.fromScale(0, -5 / (MASCOT_H + 16)) })
	loopTween(heroShadow, 2, { Size = UDim2.fromScale(0.82, 1) })
	local cardHolder = frame(column, { Position = UDim2.fromOffset(0, 100 + CARD_GAP), Size = UDim2.fromOffset(COL_W, 500) })
	softShadow(cardHolder, UDim2.new(0.5, 0, 0.5, 30), UDim2.new(1, -60, 1, -60), 16, BLACK, 0.12)
	local card = box(cardHolder, T.bg, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.12 })
	corner(card, 16)
	stroke(card, T.ss, T.ssA, 1)
	local cardGlow = box(card, T.acc1, { Size = UDim2.new(1, 0, 0, 220) })
	corner(cardGlow, 16)
	make("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 1) }),
		Parent = cardGlow,
	})
	local topLine = box(card, WHITE, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.22, 0, 0, 0), Size = UDim2.new(0.56, 0, 0, 2), ZIndex = 3 })
	corner(topLine, 2)
	make("UIGradient", {
		Color = ColorSequence.new(T.acc1, T.acc2),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.2),
			NumberSequenceKeypoint.new(0.7, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = topLine,
	})
	local body = frame(card, { Position = UDim2.fromOffset(PAD_X, 34), Size = UDim2.fromOffset(CONTENT_W, 400), ZIndex = 2 })
	local y = 0
	do
		local tagText = opt.Tag:upper()
		local tagTextW = measure(tagText, F_BODY_X, 11.5).X
		local tagHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 26) })
		local tag = box(tagHolder, mix(T.acc1, 0.15, T.bg), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(math.ceil(11 + 13 + 6 + tagTextW + 11), 26) })
		corner(tag, 7)
		local tagIcon = Icon(tag, "keyFill", 13, T.acc1)
		tagIcon.Frame.AnchorPoint = Vector2.new(0, 0.5)
		tagIcon.Frame.Position = UDim2.new(0, 11, 0.5, 0)
		label(tag, {
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(0, tagTextW + 4, 1, 0),
			Text = tagText,
			FontFace = F_BODY_X,
			TextSize = 11.5,
			TextColor3 = T.acc1,
			TextXAlignment = LEFT,
		})
		y = y + 26 + 12
		local h1a, h1b = opt.Heading[1], opt.Heading[2]
		local headH = math.ceil(measure("Ag", F_HEAD, 34).Y)
		local headHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, headH) })
		local headRow = frame(headHolder, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, headH), AutomaticSize = Enum.AutomaticSize.X })
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, math.ceil(textSize(F_HEAD, 34) * 0.28)),
			Parent = headRow,
		})
		label(headRow, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, Text = h1a, FontFace = F_HEAD, TextSize = 34, TextColor3 = T.text })
		local headB = label(headRow, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = h1b, FontFace = F_HEAD, TextSize = 34, TextColor3 = WHITE })
		gradient(headB, T.btn1, T.btn2, 0)
		y = y + headH + 6
		local _, subH = textBlock(opt.Subtitle, F_BODY, 15, 380, 1.15)
		local subLabel = label(body, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, y),
			Size = UDim2.fromOffset(380, subH),
			Text = opt.Subtitle,
			TextSize = 15,
			TextColor3 = T.sub,
			TextWrapped = true,
			LineHeight = 1.15,
			TextYAlignment = Enum.TextYAlignment.Top,
		})
		y = y + subH + 22
	end
	local stepsHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 90) })
	local colW = (CONTENT_W - 16) / 3
	local lineX0, lineX1 = colW / 2, CONTENT_W - colW / 2
	local stepLine = box(stepsHolder, T.ss, { Position = UDim2.fromOffset(lineX0, 17), Size = UDim2.fromOffset(lineX1 - lineX0, 2), BackgroundTransparency = 1 - T.ssA })
	corner(stepLine, 2)
	local stepFill = box(stepsHolder, WHITE, { Position = UDim2.fromOffset(lineX0, 17), Size = UDim2.fromOffset(0, 2) })
	corner(stepFill, 2)
	gradient(stepFill, T.btn1, T.btn2, 0)
	local steps = {}
	local stepsH = 0
	for i, st in ipairs(opt.Steps) do
		local x = (i - 1) * (colW + 8)
		local chipHolder = frame(stepsHolder, { AnchorPoint = C, Position = UDim2.fromOffset(x + colW / 2, 18), Size = UDim2.fromOffset(36, 36), ZIndex = 2 })
		local chip = box(chipHolder, mix(T.acc1, 0.14, T.bg), { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 2 })
		corner(chip, 8)
		local chipStroke = stroke(chip, T.acc1, 0.26, 1)
		local fill = box(chip, WHITE, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 })
		corner(fill, 8)
		gradient(fill, T.btn1, T.btn2)
		local num = label(chip, { Size = UDim2.fromScale(1, 1), Text = tostring(i), FontFace = F_HEAD, TextSize = 15, TextColor3 = T.acc1, ZIndex = 3 })
		local chk = Icon(chip, "checkFill", 15, WHITE)
		center(chk.Frame).ZIndex = 4
		chk.Frame.Visible = false
		local chkScale = make("UIScale", { Parent = chk.Frame })
		local _, th = textBlock(st[1], F_BODY_X, 13, colW, 1)
		local _, sh = textBlock(st[2], F_BODY, 11.5, colW, 1)
		label(stepsHolder, {
			Position = UDim2.fromOffset(x, 44),
			Size = UDim2.fromOffset(colW, th),
			Text = st[1],
			FontFace = F_BODY_X,
			TextSize = 13,
			TextColor3 = T.text,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		})
		label(stepsHolder, {
			Position = UDim2.fromOffset(x, 44 + th + 2),
			Size = UDim2.fromOffset(colW, sh),
			Text = st[2],
			TextSize = 11.5,
			TextColor3 = T.faint,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		})
		stepsH = math.max(stepsH, 44 + th + 2 + sh)
		steps[i] = { chip = chip, stroke = chipStroke, fill = fill, num = num, check = chk, checkScale = chkScale, done = false }
	end
	stepsHolder.Size = UDim2.new(1, 0, 0, stepsH)
	y = y + stepsH + 20
	local FIELD_H = 58
	local fieldHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, FIELD_H) })
	local field = button(fieldHolder, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.input, BackgroundTransparency = 0 })
	corner(field, 12)
	local fieldStroke = stroke(field, T.acc1, 0.45, 1)
	softShadow(fieldHolder, UDim2.new(0.5, 0, 0.5, 14), UDim2.new(1, -44, 1, -44), 10, T.btn1, 0.06)
	local keyIcon = Icon(field, "key", 18, T.faint)
	keyIcon.Frame.AnchorPoint = Vector2.new(0, 0.5)
	keyIcon.Frame.Position = UDim2.new(0, 16, 0.5, 0)
	local inputW = CONTENT_W - 44 - 10 - 52
	local input = make("TextBox", {
		Position = UDim2.fromOffset(44, 0),
		Size = UDim2.new(0, inputW, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Paste your key here",
		PlaceholderColor3 = T.faint,
		TextColor3 = T.text,
		FontFace = F_BODY,
		TextSize = textSize(F_BODY, 14),
		TextXAlignment = LEFT,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		Parent = field,
	})
	local go = button(field, { Size = UDim2.fromOffset(42, 42), BackgroundColor3 = WHITE, BackgroundTransparency = 0 })
	go.AnchorPoint = C
	go.Position = UDim2.new(1, -29, 0.5, 0)
	corner(go, 10)
	gradient(go, T.btn1, T.btn2)
	shine(go)
	local goOk = box(go, T.okDeep, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1 })
	corner(goOk, 10)
	local goArrow = Icon(go, "arrow", 18, WHITE)
	center(goArrow.Frame).ZIndex = 2
	local goCheck = Icon(go, "checkFill", 18, WHITE)
	center(goCheck.Frame).ZIndex = 2
	goCheck.Frame.Visible = false
	local goCheckScale = make("UIScale", { Parent = goCheck.Frame })
	local function makeDots(parent, size, gap, color)
		local holder = frame(parent, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size * 3 + gap * 2, size + 8), Visible = false, ZIndex = 2 })
		local list = {}
		for i = 1, 3 do
			local d = box(holder, color, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, (i - 1) * (size + gap), 0.5, 0), Size = UDim2.fromOffset(size, size) })
			corner(d, FULL)
			list[i] = d
		end
		task.spawn(function()
			while alive do
				if holder.Visible then
					for i, d in ipairs(list) do
						local x = (i - 1) * (size + gap)
						task.delay((i - 1) * 0.12, function()
							seq(d, {
								{ 0.27, { Position = UDim2.new(0, x, 0.5, -4) }, SINE, OUT },
								{ 0.27, { Position = UDim2.new(0, x, 0.5, 0) }, SINE, IN_ },
							}, "hop")
						end)
					end
				end
				task.wait(0.9)
			end
		end)
		return holder
	end
	local goDots = makeDots(go, 4, 3, WHITE)
	local goDim = box(go, T.input, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.55, ZIndex = 5 })
	corner(goDim, 10)
	local goScale = make("UIScale", { Parent = go })
	local goEmpty = true
	y = y + FIELD_H + 8
	local msgHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 20) })
	local msgRow = frame(msgHolder, { Size = UDim2.fromScale(1, 1) })
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = msgRow,
	})
	y = y + 20 + 14
	local BTN_H = 64
	local linkHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, BTN_H) })
	local linkBtn = button(linkHolder, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0 })
	center(linkBtn)
	corner(linkBtn, 12)
	gradient(linkBtn, T.btn1, T.btn2)
	shine(linkBtn)
	softShadow(linkHolder, UDim2.new(0.5, 0, 0.5, 16), UDim2.new(1, -36, 1, -36), 12, T.btn1, 0.1)
	local linkScale = make("UIScale", { Parent = linkBtn })
	local linkOk = box(linkBtn, T.okDeep, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	corner(linkOk, 12)
	local linkFlash = box(linkBtn, WHITE, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 })
	corner(linkFlash, 12)
	local sheen = box(linkBtn, WHITE, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
	corner(sheen, 12)
	local sheenG = make("UIGradient", {
		Rotation = 15,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.35, 1),
			NumberSequenceKeypoint.new(0.5, 0.78),
			NumberSequenceKeypoint.new(0.65, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = sheen,
	})
	local linkChip = box(linkBtn, WHITE, { AnchorPoint = C, Position = UDim2.new(0, 10 + 22, 0.5, 0), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 0.8, ZIndex = 3 })
	corner(linkChip, 9)
	local linkChipScale = make("UIScale", { Parent = linkChip })
	local linkIcon = Icon(linkChip, "keyFill", 20, WHITE)
	center(linkIcon.Frame)
	local linkCheck = Icon(linkChip, "checkFill", 20, WHITE)
	center(linkCheck.Frame)
	linkCheck.Frame.Visible = false
	local linkCheckScale = make("UIScale", { Parent = linkCheck.Frame })
	local LINK_TEXT_X = 10 + 44 + 12
	local linkTitle = label(linkBtn, {
		Position = UDim2.fromOffset(LINK_TEXT_X, 13),
		Size = UDim2.new(1, -LINK_TEXT_X - 46, 0, 20),
		Text = "Get a key",
		FontFace = F_BODY_X,
		TextSize = 16,
		TextColor3 = WHITE,
		TextXAlignment = LEFT,
		ZIndex = 3,
	})
	local linkSub = label(linkBtn, {
		Position = UDim2.fromOffset(LINK_TEXT_X, 34),
		Size = UDim2.new(1, -LINK_TEXT_X - 46, 0, 16),
		Text = opt.LinkNote,
		FontFace = F_BODY,
		TextSize = 12,
		TextColor3 = WHITE,
		TextTransparency = 0.2,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	})
	local linkArrow = Icon(linkBtn, "arrow", 20, WHITE, 0.9)
	linkArrow.Frame.AnchorPoint = Vector2.new(1, 0.5)
	linkArrow.Frame.Position = UDim2.new(1, -18, 0.5, 0)
	linkArrow.Frame.ZIndex = 3
	y = y + BTN_H + 10
	local DC_H = 58
	local discordHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, DC_H) })
	local discordBtn = button(discordHolder, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = mix(BLURPLE, 0.14, T.bg), BackgroundTransparency = 0 })
	center(discordBtn)
	corner(discordBtn, 12)
	local discordStroke = stroke(discordBtn, BLURPLE, 0.45, 1)
	local discordScale = make("UIScale", { Parent = discordBtn })
	local discordChip = box(discordBtn, BLURPLE, { AnchorPoint = C, Position = UDim2.new(0, 9 + 20, 0.5, 0), Size = UDim2.fromOffset(40, 40) })
	corner(discordChip, 8)
	local discordChipScale = make("UIScale", { Parent = discordChip })
	local discordLogo = Icon(discordChip, "discord", 22, WHITE)
	center(discordLogo.Frame)
	draw(discordLogo.Frame, { 0, 0, 24, 24 }, 22 / 24, { { "dot", 9.1, 12.9, 1.75, 2 }, { "dot", 14.9, 12.9, 1.75, 2 } }, BLURPLE)
	local DC_TEXT_X = 9 + 40 + 12
	label(discordBtn, {
		Position = UDim2.fromOffset(DC_TEXT_X, 11),
		Size = UDim2.new(1, -DC_TEXT_X - 40, 0, 19),
		Text = "Stuck? Join the Discord",
		FontFace = F_BODY_X,
		TextSize = 14.5,
		TextColor3 = T.text,
		TextXAlignment = LEFT,
	})
	local discordSub = label(discordBtn, {
		Position = UDim2.fromOffset(DC_TEXT_X, 31),
		Size = UDim2.new(1, -DC_TEXT_X - 40, 0, 16),
		Text = "We'll help you get your key",
		FontFace = F_BODY,
		TextSize = 12,
		TextColor3 = DC_SOFT,
		TextXAlignment = LEFT,
	})
	local discordEnd = Icon(discordBtn, "external", 18, DC_SOFT)
	discordEnd.Frame.AnchorPoint = Vector2.new(1, 0.5)
	discordEnd.Frame.Position = UDim2.new(1, -14, 0.5, 0)
	y = y + DC_H + 12
	local function quietButton(parent, y0, iconName, text)
		local padL, padR, gap = 11, 11, 4
		local holder = frame(parent, { Position = UDim2.fromOffset(0, y0), Size = UDim2.new(1, 0, 0, 28) })
		local tw_ = measure(text, F_BODY_X, 13).X
		local w = math.ceil(padL + 15 + gap + tw_ + padR)
		local b = button(holder, { Size = UDim2.fromOffset(w, 28), BackgroundColor3 = mix(T.acc1, 0.15, T.bg), BackgroundTransparency = 1 })
		center(b)
		corner(b, 8)
		local ic = Icon(b, iconName, 15, T.sub)
		ic.Frame.AnchorPoint = C
		ic.Frame.Position = UDim2.new(0, padL + 7.5, 0.5, 0)
		local l = label(b, {
			Position = UDim2.fromOffset(padL + 15 + gap, 0),
			Size = UDim2.new(0, tw_ + 4, 1, 0),
			Text = text,
			FontFace = F_BODY_X,
			TextSize = 13,
			TextColor3 = T.sub,
			TextXAlignment = LEFT,
		})
		return holder, b, ic, l
	end
	local helpHolder, helpBtn, helpIcon, helpText = quietButton(body, y, "help", "Having trouble?")
	y = y + 28
	local BODY_H = y
	body.Size = UDim2.fromOffset(CONTENT_W, BODY_H)
	local CARD_H = 34 + BODY_H + 26
	cardHolder.Size = UDim2.fromOffset(COL_W, CARD_H)
	local views = { key = { frame = body, h = BODY_H } }
	local function bubbleHeight(str, mode)
		local _, h = textBlock(str, F_BODY, 16, sayWidth(mode) - 36, 1.1)
		return math.max(12 + 15 + 2 + h + 14, 62)
	end
	local heroH, lastBubH = 100, 62
	local function relayout(t, bubH)
		bubH = bubH or lastBubH
		lastBubH = bubH
		heroH = math.max(MASCOT_H + 16, bubH)
		tw(bubbleHolder, t, { Size = UDim2.fromOffset(sayWidth(), bubH) }, QUART)
		if layoutMode == "side" then
			local h = math.max(heroH, CARD_H)
			tw(heroRow, t, { Size = UDim2.fromOffset(HERO_SIDE_W, heroH), Position = UDim2.fromOffset(0, (h - heroH) / 2) }, QUART)
			tw(cardHolder, t, { Position = UDim2.fromOffset(HERO_SIDE_W + SIDE_GAP, (h - CARD_H) / 2) }, QUART)
			tw(column, t, { Size = UDim2.fromOffset(HERO_SIDE_W + SIDE_GAP + COL_W, h) }, QUART)
		else
			tw(heroRow, t, { Size = UDim2.new(1, 0, 0, heroH), Position = UDim2.fromOffset(0, 0) }, QUART)
			tw(cardHolder, t, { Position = UDim2.fromOffset(0, heroH + CARD_GAP) }, QUART)
			tw(column, t, { Size = UDim2.fromOffset(COL_W, heroH + CARD_GAP + CARD_H) }, QUART)
		end
	end
	local belowSteps = { fieldHolder, msgHolder, linkHolder, discordHolder, helpHolder }
	local fullY = {}
	for _, o in ipairs(belowSteps) do fullY[o] = o.Position.Y.Offset end
	local STEPS_SPACE = stepsH + 20
	local FULL_BODY_H = BODY_H
	local function cardHeight(mode)
		return 34 + FULL_BODY_H - (mode == "side" and STEPS_SPACE or 0) + 26
	end
	local setLayout
	local done = frame(layer, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(460, 264), Visible = false })
	local doneScale = addScale(done)
	local doneMascotHolder = frame(done, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(104, 94), Rotation = SMOOTH })
	local doneMascot = newMascot(doneMascotHolder, 104, T, "happy")
	local doneShadow = box(done, BLACK, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0, 100.5), Size = UDim2.fromOffset(70, 9), BackgroundTransparency = 0.65, Rotation = SMOOTH })
	corner(doneShadow, FULL)
	local doneShadowScale = make("UIScale", { Parent = doneShadow })
	local doneTitle = frame(done, { Position = UDim2.fromOffset(0, 121), Size = UDim2.new(1, 0, 0, 36) })
	local doneTitleRow = frame(doneTitle, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, 36), AutomaticSize = AUTO_X })
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, math.ceil(textSize(F_HEAD, 32) * 0.28)),
		Parent = doneTitleRow,
	})
	label(doneTitleRow, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AUTO_X, LayoutOrder = 1, Text = "You're", FontFace = F_HEAD, TextSize = 32, TextColor3 = T.text })
	local doneIn = label(doneTitleRow, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AUTO_X, LayoutOrder = 2, Text = "in!", FontFace = F_HEAD, TextSize = 32, TextColor3 = WHITE })
	gradient(doneIn, T.btn1, T.btn2, 0)
	local doneSub = frame(done, { Position = UDim2.fromOffset(0, 165), Size = UDim2.new(1, 0, 0, 22) })
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = doneSub,
	})
	local doneNote = label(done, { Position = UDim2.fromOffset(0, 192), Size = UDim2.new(1, 0, 0, 17), Text = "", TextSize = 12.5, TextColor3 = T.faint })
	local barTrack = box(done, T.text, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 231), Size = UDim2.fromOffset(200, 6), BackgroundTransparency = 0.9 })
	corner(barTrack, 9)
	local barFill = box(barTrack, WHITE, { Size = UDim2.fromScale(0, 1) })
	corner(barFill, 9)
	gradient(barFill, T.btn1, T.btn2, 0)
	local doneLaunch = label(done, { Position = UDim2.fromOffset(0, 246), Size = UDim2.new(1, 0, 0, 17), Text = "Launching " .. opt.Title .. "…", FontFace = F_BODY_X, TextSize = 12.5, TextColor3 = T.sub })
	local notifStack
	do
		local toastHolder = frame(layer, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -52), Size = UDim2.fromOffset(240, 37), ZIndex = 4 })
		addScale(toastHolder)
		local toastBox = box(toastHolder, T.elTop, { Size = UDim2.fromScale(1, 1), Visible = false })
		center(toastBox)
		corner(toastBox, 10)
		local toastStroke = stroke(toastBox, T.ss, T.ssA, 1)
		local toastScale = make("UIScale", { Parent = toastBox })
		local toastToken, toastAnim = 0, nil
		toast = function(text, iconName)
			toastToken = toastToken + 1
			local my = toastToken
			if toastAnim then toastAnim.stopped = true end
			for _, c in ipairs(toastBox:GetChildren()) do
				if c:IsA("GuiObject") then c:Destroy() end
			end
			local textW = measure(text, F_BODY_X, 12.5).X
			toastHolder.Size = UDim2.fromOffset(math.ceil(16 + 15 + 7 + textW + 16), 37)
			local ic = Icon(toastBox, iconName, 15, T.ok)
			ic.Frame.AnchorPoint = Vector2.new(0, 0.5)
			ic.Frame.Position = UDim2.new(0, 16, 0.5, 0)
			label(toastBox, {
				Position = UDim2.fromOffset(38, 0),
				Size = UDim2.new(0, textW + 4, 1, 0),
				Text = text,
				FontFace = F_BODY_X,
				TextSize = 12.5,
				TextColor3 = T.text,
				TextXAlignment = LEFT,
			})
			toastBox.BackgroundTransparency = 0
			toastStroke.Transparency = 1 - T.ssA
			local list = capture(toastBox)
			applyAlpha(list, 0)
			toastBox.Visible = true
			toastBox.Position = UDim2.new(0.5, 0, 0.5, 20)
			toastScale.Scale = 0.9
			tw(toastBox, 0.45, { Position = UDim2.fromScale(0.5, 0.5) }, BACK)
			tw(toastScale, 0.45, { Scale = 1 }, BACK)
			toastAnim = anim(0.2, function(a) applyAlpha(list, a) end, QUART)
			task.delay(2.2, function()
				if my ~= toastToken or not alive then return end
				toastAnim = anim(0.2, function(a) applyAlpha(list, 1 - a) end, QUART)
				tw(toastBox, 0.45, { Position = UDim2.new(0.5, 0, 0.5, 20) }, BACK)
				tw(toastScale, 0.45, { Scale = 0.9 }, BACK)
				task.delay(0.45, function()
					if my == toastToken then toastBox.Visible = false end
				end)
			end)
		end
		local stack = frame(layer, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.fromOffset(320, 10), ZIndex = 5 })
		addScale(stack)
		notifStack = stack
		local notifs = {}
		local function layoutNotifs()
			local yy = 0
			for i = #notifs, 1, -1 do
				local n = notifs[i]
				tw(n.holder, 0.35, { Position = UDim2.new(0, n.x, 1, -yy) }, QUART)
				yy = yy + n.h + 8
			end
		end
		notify = function(o)
			local dur = o.Duration or 8
			local W = 320
			local bodyW = W - 12 - 38 - 10 - 24 - 10
			local _, contentH = textBlock(o.Content or "", F_BODY, 12.5, bodyW, 1.15)
			local actionW = 0
			if o.Action then actionW = math.ceil(12 + 13 + 6 + measure(o.Action.Title, F_BODY_X, 12).X + 12) end
			local H = 12 + 1 + 18 + 2 + contentH + (o.Action and 39 or 0) + 15
			local n = { h = H, x = 0 }
			local holder = frame(stack, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, W * 1.1, 1, 0), Size = UDim2.fromOffset(W, H) })
			n.holder = holder
			local ncard = box(holder, T.elTop, { Size = UDim2.fromScale(1, 1) })
			center(ncard)
			corner(ncard, 12)
			stroke(ncard, T.ss, T.ssA, 1)
			local cardScale = make("UIScale", { Scale = 0.9, Parent = ncard })
			local accent = T.warn
			if o.Type == "success" then
				accent = T.ok
			elseif o.Type == "error" then
				accent = T.bad
			elseif o.Type == "info" then
				accent = T.acc1
			end
			local face = box(ncard, accent, { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 0.84 })
			corner(face, 9)
			local nm = newMascot(face, 28, T, o.Mood or "normal")
			nm.Root.AnchorPoint = C
			nm.Root.Position = UDim2.fromScale(0.5, 0.5)
			label(ncard, {
				Position = UDim2.fromOffset(60, 13),
				Size = UDim2.fromOffset(bodyW, 18),
				Text = o.Title or "",
				FontFace = F_HEAD,
				TextSize = 14.5,
				TextColor3 = T.text,
				TextXAlignment = LEFT,
			})
			label(ncard, {
				Position = UDim2.fromOffset(60, 33),
				Size = UDim2.fromOffset(bodyW, contentH),
				Text = o.Content or "",
				TextSize = 12.5,
				TextColor3 = T.sub,
				TextXAlignment = LEFT,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true,
				LineHeight = 1.15,
			})
			local closed = false
			local function close()
				if closed then return end
				closed = true
				for i, v in ipairs(notifs) do
					if v == n then
						table.remove(notifs, i)
						break
					end
				end
				local list = capture(holder)
				anim(0.3, function(a) applyAlpha(list, 1 - a) end, QUART)
				tw(cardScale, 0.3, { Scale = 0.95 }, QUART)
				layoutNotifs()
				task.delay(0.5, function() holder:Destroy() end)
			end
			if o.Action then
				local ab = button(ncard, {
					Position = UDim2.fromOffset(60, 33 + contentH + 9),
					Size = UDim2.fromOffset(actionW, 30),
					BackgroundColor3 = WHITE,
					BackgroundTransparency = 0,
				})
				corner(ab, 8)
				gradient(ab, T.btn1, T.btn2)
				local ai = Icon(ab, o.Action.Icon or "message", 13, WHITE)
				ai.Frame.AnchorPoint = Vector2.new(0, 0.5)
				ai.Frame.Position = UDim2.new(0, 12, 0.5, 0)
				label(ab, {
					Position = UDim2.fromOffset(31, 0),
					Size = UDim2.new(1, -31, 1, 0),
					Text = o.Action.Title,
					FontFace = F_BODY_X,
					TextSize = 12,
					TextColor3 = WHITE,
					TextXAlignment = LEFT,
				})
				ab.Activated:Connect(function()
					safeCall(o.Action.Callback)
					close()
				end)
			end
			local xb = button(ncard, { Position = UDim2.fromOffset(W - 10 - 24, 12), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = T.elHover })
			corner(xb, 7)
			local xi = Icon(xb, "x", 13, T.faint)
			center(xi.Frame)
			xb.MouseEnter:Connect(function()
				xb.BackgroundTransparency = 0
				xi.SetColor(T.text)
			end)
			xb.MouseLeave:Connect(function()
				xb.BackgroundTransparency = 1
				xi.SetColor(T.faint)
			end)
			xb.Activated:Connect(close)
			local track = box(ncard, accent, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -1), Size = UDim2.new(1, -24, 0, 3), BackgroundTransparency = 0.85 })
			corner(track, 2)
			local barN = box(track, accent, { Size = UDim2.fromScale(1, 1) })
			corner(barN, 2)
			local list = capture(holder)
			applyAlpha(list, 0)
			notifs[#notifs + 1] = n
			layoutNotifs()
			tw(holder, 0.55, { Position = UDim2.new(0, 0, 1, 0) }, BACK)
			tw(cardScale, 0.55, { Scale = 1 }, BACK)
			anim(0.3, function(a) applyAlpha(list, a) end, QUART)
			tw(barN, dur, { Size = UDim2.fromScale(0, 1) }, LINEAR)
			task.delay(dur, close)
			return close
		end
	end
	local fitSizes = {}
	local function fitFor(mode, vs)
		local f = fitSizes[mode]
		if not f then
			local maxBubble = 0
			for _, line in pairs(SAY) do
				maxBubble = math.max(maxBubble, bubbleHeight(line, mode))
			end
			local hero = math.max(MASCOT_H + 16, maxBubble)
			if mode == "side" then
				f = { h = math.max(hero, cardHeight("side")), mh = 40, w = HERO_SIDE_W + SIDE_GAP + COL_W, mw = 120 }
			else
				f = { h = hero + CARD_GAP + cardHeight("column") + 140, mh = 0, w = COL_W, mw = 24 }
			end
			fitSizes[mode] = f
		end
		return math.min((vs.Y - f.mh) / f.h, (vs.X - f.mw) / f.w)
	end
	setLayout = function(mode)
		if mode == layoutMode then return end
		layoutMode = mode
		local side = mode == "side"
		stepsHolder.Visible = not side
		footer.Visible = not side
		local cut = side and STEPS_SPACE or 0
		for _, o in ipairs(belowSteps) do
			o.Position = UDim2.fromOffset(0, fullY[o] - cut)
		end
		BODY_H = FULL_BODY_H - cut
		body.Size = UDim2.fromOffset(CONTENT_W, BODY_H)
		CARD_H = cardHeight(mode)
		cardHolder.Size = UDim2.fromOffset(COL_W, CARD_H)
		notifStack.AnchorPoint = side and Vector2.new(0, 1) or Vector2.new(1, 1)
		notifStack.Position = side and UDim2.new(0, 16, 1, -16) or UDim2.new(1, -16, 1, -16)
		relayout(0, bubbleHeight(sayLabel.Text ~= "" and sayLabel.Text or SAY.hello))
	end
	local function updateScale()
		local vs = gui.AbsoluteSize
		if vs.X < 2 or vs.Y < 2 then return end
		local mode = opt.Layout
		if mode ~= "column" and mode ~= "side" then
			local colFit = fitFor("column", vs)
			mode = (colFit < SIDE_MIN and fitFor("side", vs) > colFit) and "side" or "column"
		end
		setLayout(mode)
		local fit = fitFor(mode, vs)
		local s = math.clamp(math.min(fit, math.max(1, vs.Y / 1080)), 0.3, 3)
		K.scale = s
		for _, u in ipairs(scales) do u.Scale = s end
		if K.done then colScale.Scale = s * 0.98 end
		doneScale.Scale = math.min(s, (vs.X - 24) / 460)
		glow.Size = UDim2.fromOffset(900 * s, 900 * s)
		orbitScale.Scale = s
		for _, sh in ipairs(shapeHolders) do
			sh.f.Size = UDim2.fromOffset(sh.size * s, sh.size * s)
		end
	end
	local fieldState = nil
	local focused = false
	local sayId, sayToken, typeTween = nil, 0, nil
	local function paintField()
		local bg, sc, sa, ic
		if fieldState == "error" then
			bg, sc, sa, ic = mix(T.bad, 0.05, T.input), T.bad, 0.55, T.bad
		elseif fieldState == "warn" then
			bg, sc, sa, ic = mix(T.warn, 0.05, T.input), T.warn, 0.55, T.warn
		elseif fieldState == "ok" then
			bg, sc, sa, ic = mix(T.ok, 0.05, T.input), T.ok, 0.55, T.ok
		elseif focused then
			bg, sc, sa, ic = mix(T.acc1, 0.05, T.input), T.acc1, 0.8, T.acc1
		else
			bg, sc, sa, ic = T.input, T.acc1, 0.45, T.faint
		end
		tw(field, 0.25, { BackgroundColor3 = bg })
		tw(fieldStroke, 0.25, { Color = sc, Transparency = 1 - sa })
		keyIcon.SetColor(ic, 0.25)
	end
	local function shake()
		seq(field, {
			{ 0.08, { Position = UDim2.fromOffset(-4, 0) } },
			{ 0.08, { Position = UDim2.fromOffset(4, 0) } },
			{ 0.08, { Position = UDim2.fromOffset(-4, 0) } },
			{ 0.08, { Position = UDim2.fromOffset(4, 0) } },
			{ 0.08, { Position = UDim2.fromOffset(0, 0) } },
		}, "shake")
	end
	setField = function(state)
		fieldState = state
		paintField()
		if state == "error" or state == "warn" then shake() end
	end
	local basePos = {}
	local function rise(o, delay, dur, dist)
		dur = dur or 0.6
		local base = basePos[o]
		if not base then
			base = o.Position
			basePos[o] = base
		end
		local list = capture(o)
		applyAlpha(list, 0)
		o.Position = base + UDim2.fromOffset(0, dist or 10)
		tw(o, dur, { Position = base }, QUART, OUT, delay)
		return anim(dur, function(a) applyAlpha(list, a) end, QUART, OUT, delay)
	end
	local msgKids, msgAnim = {}, nil
	setMsg = function(kind, text, iconName, linkText, linkFn, quiet)
		if msgAnim then msgAnim.stopped = true end
		for _, c in ipairs(msgKids) do c:Destroy() end
		msgKids = {}
		local color = T.faint
		if kind == "error" then
			color = T.bad
		elseif kind == "warn" then
			color = T.warn
		elseif kind == "ok" then
			color = T.ok
		end
		if iconName then
			local ic = Icon(msgRow, iconName, 15, color)
			ic.Frame.LayoutOrder = 1
			msgKids[#msgKids + 1] = ic.Frame
		end
		msgKids[#msgKids + 1] = label(msgRow, {
			AutomaticSize = AUTO_X,
			Size = UDim2.fromOffset(0, 20),
			Text = text,
			TextSize = 12.5,
			TextColor3 = color,
			LayoutOrder = 2,
		})
		if linkText then
			local b = button(msgRow, {
				AutomaticSize = AUTO_X,
				Size = UDim2.fromOffset(0, 20),
				RichText = true,
				Text = "<u>" .. linkText .. "</u>",
				FontFace = F_BODY_X,
				TextSize = 12.5,
				TextColor3 = T.acc1,
				LayoutOrder = 3,
			})
			b.Activated:Connect(linkFn)
			msgKids[#msgKids + 1] = b
		end
		if not quiet then msgAnim = rise(msgRow, 0, 0.3, 6) end
	end
	local function resetMsg()
		setMsg(nil, HINT, nil, nil, nil, true)
	end
	local nowTween, nowChip = nil, nil
	local function paintSteps(t)
		local reach = 0
		for i = 1, #steps do
			if steps[i].done then reach = i else break end
		end
		local fill = math.clamp((reach - 1) / (#steps - 1), 0, 1)
		if reach == 0 then fill = 0 end
		tw(stepFill, t or 0.8, { Size = UDim2.fromOffset((lineX1 - lineX0) * fill, 2) }, QUART)
		local now = nil
		for i = 1, #steps do
			if not steps[i].done then
				now = steps[i]
				break
			end
		end
		if nowChip ~= (now and now.chip) then
			if nowTween then nowTween:Cancel() end
			nowTween = nil
			if nowChip then tw(nowChip, 0.3, { Position = UDim2.fromScale(0.5, 0.5) }, QUART) end
			nowChip = now and now.chip
			for _, s in ipairs(steps) do
				tw(s.stroke, 0.35, { Transparency = s.done and 1 or (s == now and 0.45 or 0.74) })
			end
			if nowChip and not reduced then
				nowTween = TweenService:Create(nowChip, TweenInfo.new(0.9, SINE, INOUT, -1, true), { Position = UDim2.new(0.5, 0, 0.5, -3) })
				nowTween:Play()
			end
		end
	end
	stepDone = function(n, on)
		local s = steps[n]
		if s.done == on then return end
		s.done = on
		tw(s.fill, 0.35, { BackgroundTransparency = on and 0 or 1 })
		tw(s.chip, 0.5, { Rotation = on and -8 or 0 }, BACK)
		s.num.Visible = not on
		s.check.Frame.Visible = on
		if on then
			s.checkScale.Scale = 1
			seq(s.checkScale, { { 0.16, { Scale = 1.22 } }, { 0.24, { Scale = 1 } } }, "pop")
		end
		paintSteps()
	end
	local function setGoEmpty(empty)
		if goEmpty == empty then return end
		goEmpty = empty
		tw(goDim, 0.25, { BackgroundTransparency = empty and 0.55 or 1 })
	end
	say = function(id)
		if id ~= "get" then K.lastSay = id end
		if sayId == id then return end
		sayId = id
		sayToken = sayToken + 1
		local my = sayToken
		local str = (SAY[id] or tostring(id)):gsub("{title}", function() return opt.Title end)
		if typeTween then typeTween:Cancel() end
		bubble.Position = UDim2.fromOffset(-4, 0)
		tw(bubble, 0.35, { Position = UDim2.fromOffset(0, 0) }, QUART)
		bubbleScale.Scale = 0.98
		tw(bubbleScale, 0.35, { Scale = 1 }, BACK)
		task.spawn(function()
			local h = bubbleHeight(str)
			if my ~= sayToken or not alive then return end
			sayLabel.Text = str
			relayout(0.35, h)
			if reduced then
				sayLabel.MaxVisibleGraphemes = -1
				return
			end
			local count = utf8.len(str) or #str
			local function finished()
				if my == sayToken then
					hero.Talk(false)
					sayLabel.MaxVisibleGraphemes = -1
				end
			end
			sayLabel.MaxVisibleGraphemes = 0
			hero.Talk(true)
			local ok, tween = pcall(function()
				return TweenService:Create(sayLabel, TweenInfo.new(count * 0.024, LINEAR), { MaxVisibleGraphemes = count })
			end)
			if ok and tween then
				typeTween = tween
				tween.Completed:Connect(finished)
				tween:Play()
			else
				typeTween = nil
				task.spawn(function()
					for i = 1, count do
						if my ~= sayToken then return end
						sayLabel.MaxVisibleGraphemes = i
						task.wait(0.024)
					end
					finished()
				end)
			end
		end)
	end
	show = function(name, focus)
		if name ~= "key" then
			if not K.done then say(name) end
			return
		end
		if focus ~= false and not touchOnly then
			task.delay(0.3, function()
				if alive and not leaving and not K.done then input:CaptureFocus() end
			end)
		end
	end
	local settingText = false
	local function fitInput()
		local t = input.Text
		if t == "" then
			input.FontFace = F_BODY
			input.TextSize = textSize(F_BODY, 14)
			return
		end
		input.FontFace = F_MONO
		input.TextSize = math.clamp(math.floor(inputW / (#t * 0.62)), 10, textSize(F_MONO, 15))
	end
	local function onInput()
		if K.done then return end
		if fieldState then
			setField(nil)
			hero.SetMood("normal")
			hero.Look(true)
			resetMsg()
			say("hello")
		end
		local has = trim(input.Text) ~= ""
		if has then
			stepDone(1, true)
			stepDone(2, true)
		end
		stepDone(3, has)
		setGoEmpty(not has)
	end
	conns[#conns + 1] = input:GetPropertyChangedSignal("Text"):Connect(function()
		if settingText then return end
		local raw = input.Text
		local fixed = string.upper(raw)
		if #fixed > 64 then fixed = string.sub(fixed, 1, 64) end
		if fixed ~= raw then
			settingText = true
			local cp = input.CursorPosition
			input.Text = fixed
			if cp > 0 then input.CursorPosition = math.min(cp, #fixed + 1) end
			settingText = false
		end
		fitInput()
		onInput()
	end)
	input.Focused:Connect(function()
		focused = true
		paintField()
		if hero.mood ~= "happy" then hero.Look(true) end
	end)
	input.FocusLost:Connect(function(enter)
		focused = false
		paintField()
		hero.Look(false)
		if enter then check() end
	end)
	field.Activated:Connect(function()
		if not K.done then input:CaptureFocus() end
	end)
	local function flashLink()
		seq(linkFlash, { { 0.24, { BackgroundTransparency = 0.88 } }, { 0.48, {} }, { 0.88, { BackgroundTransparency = 1 } } }, "flash")
		seq(linkBtn, { { 0.24, { Position = UDim2.new(0.5, 0, 0.5, -3) } }, { 0.48, {} }, { 0.88, { Position = UDim2.fromScale(0.5, 0.5) } } }, "flash")
	end
	local function goIcon(which)
		goArrow.Frame.Visible = which == "arrow"
		goCheck.Frame.Visible = which == "check"
		goDots.Visible = which == "dots"
	end
	local function showRefused(r)
		goIcon("arrow")
		stepDone(3, false)
		if r.Reason == "Expired" then
			setField("warn")
			hero.SetMood("worried")
			say("expired")
			setMsg("warn", "This key ran out.", "clock", "Get a fresh one", function()
				if alive then flashLink() end
			end)
		elseif r.Reason == "Revoked" then
			setField("error")
			hero.SetMood("sad")
			say("revoked")
			setMsg("error", "This key was turned off.", "xCircle", "Get a new one", function()
				if alive then flashLink() end
			end)
		elseif r.Reason == "Replaced" then
			setField("warn")
			hero.SetMood("worried")
			say("replaced")
			setMsg("warn", "That's your old key. Paste your newest one.", "alert", "Open the key page", function()
				if alive then flashLink() end
			end)
		elseif r.Reason == "WrongDevice" then
			setField("error")
			hero.SetMood("worried")
			say("wrongDevice")
			setMsg("error", "This key belongs to another device.", "xCircle", "Get your own", function()
				if alive then flashLink() end
			end)
		elseif r.Reason == "Banned" then
			setField("error")
			hero.SetMood("sad")
			say("banned")
			setMsg("error", "This device is banned. Ask on Discord if that's a mistake.", "alert")
		elseif r.Reason == "Offline" or r.Reason == "RateLimited" then
			setField("warn")
			hero.SetMood("worried")
			say(r.Reason == "Offline" and "offline" or "slow")
			setMsg("warn", r.Reason == "Offline" and "Can't reach the key server. Try again in a minute." or "Too many tries. Wait a minute.", "alert")
		else
			setField("error")
			hero.SetMood("sad")
			say("invalid")
			setMsg("error", "That key doesn't work. Check it for typos.", "xCircle")
		end
	end
	K.showRefused = showRefused
	check = function()
		if K.busy or K.done or leaving then return end
		local key = string.upper(trim(input.Text))
		if key == "" then
			setField("warn")
			hero.SetMood("worried")
			say("empty")
			setMsg("warn", "Paste your key first.", "alert")
			if not touchOnly then input:CaptureFocus() end
			return
		end
		K.busy = true
		goIcon("dots")
		input.TextTransparency = 0.45
		setField(nil)
		hero.SetMood("normal")
		say("checking")
		setMsg(nil, "Checking your key…", "clock")
		task.spawn(function()
			local started = os.clock()
			local r = validate(opt, key)
			local left = 1.2 - (os.clock() - started)
			if left > 0 then task.wait(left) end
			if not alive or leaving then return end
			K.busy = false
			input.TextTransparency = 0
			if r.Valid then
				r.Key = key
				success(r)
				return
			end
			showRefused(r)
		end)
	end
	go.Activated:Connect(check)
	local function showDone(r)
		local prem = r.Premium == true
		local bt = prem and "PREMIUM" or "FREE KEY"
		local bw = math.ceil(measure(bt, F_BODY_X, 11).X + 20)
		local badge = box(doneSub, prem and WHITE or mix(T.acc1, 0.15, T.bg), { Size = UDim2.fromOffset(bw, 26), LayoutOrder = 1 })
		corner(badge, 6)
		if prem then gradient(badge, T.btn1, T.btn2) end
		label(badge, { Size = UDim2.fromScale(1, 1), Text = bt, FontFace = F_BODY_X, TextSize = 11, TextColor3 = prem and WHITE or T.acc1 })
		local txt = ""
		if prem then
			txt = "Never expires"
		elseif r.ExpiresIn then
			txt = string.format("Valid for %dh %dm", math.floor(r.ExpiresIn / 3600), math.floor(r.ExpiresIn / 60) % 60)
		end
		if txt ~= "" then
			local chipW = math.ceil(measure(txt, F_BODY, 12).X + 20)
			local chip = box(doneSub, T.text, { Size = UDim2.fromOffset(chipW, 26), BackgroundTransparency = 0.93, LayoutOrder = 2 })
			corner(chip, 6)
			label(chip, { Size = UDim2.fromScale(1, 1), Text = txt, TextSize = 12, TextColor3 = T.sub })
		end
		doneNote.Text = prem and "Key saved. You won't see this screen again."
			or "Key saved. You won't see this screen until it runs out."
		local list = capture(column)
		anim(0.45, function(a) applyAlpha(list, 1 - a) end, QUART)
		tw(column, 0.6, { Position = UDim2.new(0.5, 0, 0.5, -18) })
		tw(colScale, 0.6, { Scale = (K.scale or 1) * 0.98 })
		task.delay(0.6, function()
			if alive and not leaving then column.Visible = false end
		end)
		done.Visible = true
		dropIn(doneMascot, 0.2)
		shadowIn(doneShadowScale, doneShadow, 0.2)
		task.delay(1.2, function()
			if alive and not leaving then
				loopTween(doneMascot.Body, 0.8, { Size = UDim2.fromScale(1.04, 0.96), Position = UDim2.fromScale(0.5, 1 - 1.5 / doneMascot.H) })
			end
		end)
		rise(doneTitle, 0.55, 0.5)
		rise(doneSub, 0.65, 0.5)
		rise(doneNote, 0.7, 0.5)
		rise(barTrack, 0.75, 0.5)
		rise(doneLaunch, 0.75, 0.5)
		tw(barFill, 2, { Size = UDim2.fromScale(1, 1) }, QUART, OUT, 0.6)
	end
	success = function(r)
		K.done = true
		input.TextEditable = false
		pcall(function() input:ReleaseFocus() end)
		setField("ok")
		hero.SetMood("happy")
		stepDone(1, true)
		stepDone(2, true)
		stepDone(3, true)
		say("ok")
		setMsg("ok", "Key accepted!", "checkCircle")
		goIcon("check")
		tw(goOk, 0.3, { BackgroundTransparency = 0 })
		goCheckScale.Scale = 1
		seq(goCheckScale, { { 0.16, { Scale = 1.22 } }, { 0.24, { Scale = 1 } } }, "pop")
		fileWrite(keyPath, r.Key)
		if opt.SuccessScreen then
			task.delay(0.65, function()
				if alive and not leaving then showDone(r) end
			end)
			task.delay(3.5, function()
				if not alive or leaving then return end
				leave()
				task.spawn(safeCall, opt.OnSuccess, r)
			end)
		else
			task.delay(0.9, function()
				if not alive or leaving then return end
				leave()
				keyNotice(opt, r, false)
				task.spawn(safeCall, opt.OnSuccess, r)
			end)
		end
	end
	local function cleanup()
		alive = false
		for _, c in ipairs(conns) do c:Disconnect() end
		gui:Destroy()
		blur:Destroy()
	end
	leave = function(after)
		if leaving then return end
		leaving = true
		root.Modal = false
		pcall(function() input:ReleaseFocus() end)
		tw(blur, 0.9, { Size = 0 })
		local fgList = capture(layer)
		local bgList = capture(backdrop)
		anim(0.45, function(a) applyAlpha(fgList, 1 - a) end, LINEAR)
		anim(0.8, function(a) applyAlpha(bgList, 1 - a) end, QUART)
		for _, o in ipairs({ column, done }) do
			tw(o, 0.6, { Position = o.Position + UDim2.fromOffset(0, 14) })
		end
		task.delay(0.9, function()
			cleanup()
			if after then after() end
		end)
	end
	K.Close = function()
		if leaving or not alive then return end
		leave(function() safeCall(opt.OnClose) end)
	end
	K.Say = function(id) say(id) end
	K.Show = function(name) show(name) end
	K.Notify = function(o) return notify(o) end
	local function press(btn, sc, to)
		btn.MouseButton1Down:Connect(function() tw(sc, 0.12, { Scale = to }, Enum.EasingStyle.Quad) end)
		local function up() tw(sc, 0.3, { Scale = 1 }, BACK) end
		btn.MouseButton1Up:Connect(up)
		btn.MouseLeave:Connect(up)
	end
	local function pressPulse(sc, to)
		seq(sc, { { 0.12, { Scale = to }, QUART, OUT }, { 0.18, { Scale = 1 }, QUART, OUT } }, "press")
	end
	local closeScale = make("UIScale", { Parent = closeBtn })
	press(closeBtn, closeScale, 0.92)
	closeBtn.MouseEnter:Connect(function()
		tw(closeBtn, 0.2, { BackgroundColor3 = mix(T.bad, 0.12, T.bg), BackgroundTransparency = 0 })
		closeIcon.SetColor(T.bad, 0.2)
	end)
	closeBtn.MouseLeave:Connect(function()
		tw(closeBtn, 0.2, { BackgroundColor3 = T.bg, BackgroundTransparency = 0.25 })
		closeIcon.SetColor(T.sub, 0.2)
	end)
	closeBtn.Activated:Connect(function() K.Close() end)
	press(go, goScale, 0.9)
	go.MouseEnter:Connect(function()
		if goEmpty then
			tw(goDim, 0.2, { BackgroundTransparency = 0.4 })
		else
			tw(goArrow.Frame, 0.3, { Position = UDim2.new(0.5, 2, 0.5, 0) }, BACK)
		end
	end)
	go.MouseLeave:Connect(function()
		tw(goDim, 0.2, { BackgroundTransparency = goEmpty and 0.55 or 1 })
		tw(goArrow.Frame, 0.3, { Position = UDim2.fromScale(0.5, 0.5) }, BACK)
	end)
	openKeyPage = function()
		local link = keyLink(opt)
		local copied = clip(link)
		local content
		if copied then
			content = "The key link is copied. Paste it in your browser to get your key."
		else
			content = "Open this link in your browser: " .. link
		end
		notify({
			Type = "success",
			Title = "Get your key",
			Content = content,
			Mood = "happy",
			Duration = 10,
		})
		stepDone(1, true)
		return copied
	end
	local linkTok = 0
	press(linkBtn, linkScale, 0.97)
	linkBtn.Activated:Connect(function()
		if K.done then return end
		local ok = openKeyPage()
		if not K.done then say("get") end
		linkTok = linkTok + 1
		local my = linkTok
		tw(linkOk, 0.3, { BackgroundTransparency = 0 })
		linkTitle.Text = ok and "Link copied" or "Get a key"
		linkSub.Text = "Paste it in your browser, then come back"
		linkIcon.Frame.Visible = false
		linkCheck.Frame.Visible = true
		linkCheckScale.Scale = 1
		seq(linkCheckScale, { { 0.16, { Scale = 1.22 } }, { 0.24, { Scale = 1 } } }, "pop")
		linkArrow.Frame.Visible = false
		pressPulse(linkScale, 0.97)
		task.delay(2.6, function()
			if my ~= linkTok or not alive then return end
			tw(linkOk, 0.3, { BackgroundTransparency = 1 })
			linkTitle.Text = "Get a key"
			linkSub.Text = opt.LinkNote
			linkIcon.Frame.Visible = true
			linkCheck.Frame.Visible = false
			linkArrow.Frame.Visible = true
		end)
	end)
	linkBtn.MouseEnter:Connect(function()
		sheenG.Offset = Vector2.new(-1, 0)
		tw(sheenG, 0.8, { Offset = Vector2.new(1, 0) })
		tw(linkBtn, 0.25, { Position = UDim2.new(0.5, 0, 0.5, -2) }, BACK)
		tw(linkChip, 0.4, { Rotation = -8 }, BACK)
		tw(linkChipScale, 0.4, { Scale = 1.05 }, BACK)
		tw(linkArrow.Frame, 0.3, { Position = UDim2.new(1, -14, 0.5, 0) }, BACK)
	end)
	linkBtn.MouseLeave:Connect(function()
		sheenG.Offset = Vector2.new(-1, 0)
		tw(linkBtn, 0.25, { Position = UDim2.fromScale(0.5, 0.5) }, BACK)
		tw(linkChip, 0.4, { Rotation = 0 }, BACK)
		tw(linkChipScale, 0.4, { Scale = 1 }, BACK)
		tw(linkArrow.Frame, 0.3, { Position = UDim2.new(1, -18, 0.5, 0) }, BACK)
	end)
	local dcTok = 0
	press(discordBtn, discordScale, 0.985)
	copyDiscord = function()
		local copied = clip(opt.Discord)
		dcTok = dcTok + 1
		local my = dcTok
		discordSub.Text = copied and "Invite copied! Paste it in your browser" or opt.Discord
		tw(discordSub, 0.2, { TextColor3 = copied and T.ok or DC_SOFT })
		pressPulse(discordScale, 0.97)
		task.delay(2.2, function()
			if my ~= dcTok or not alive then return end
			discordSub.Text = "We'll help you get your key"
			tw(discordSub, 0.2, { TextColor3 = DC_SOFT })
		end)
	end
	discordBtn.Activated:Connect(function()
		copyDiscord()
		if not K.done then
			hero.SetMood("normal")
			say("help")
		end
	end)
	local dcEndBase = discordEnd.Frame.Position
	discordBtn.MouseEnter:Connect(function()
		tw(discordBtn, 0.2, { BackgroundColor3 = mix(BLURPLE, 0.24, T.bg) })
		tw(discordStroke, 0.2, { Transparency = 0.3 })
		tw(discordChip, 0.4, { Rotation = -8 }, BACK)
		tw(discordChipScale, 0.4, { Scale = 1.05 }, BACK)
		tw(discordEnd.Frame, 0.3, { Position = dcEndBase + UDim2.fromOffset(2, -2) }, BACK)
	end)
	discordBtn.MouseLeave:Connect(function()
		tw(discordBtn, 0.2, { BackgroundColor3 = mix(BLURPLE, 0.14, T.bg) })
		tw(discordStroke, 0.2, { Transparency = 0.55 })
		tw(discordChip, 0.4, { Rotation = 0 }, BACK)
		tw(discordChipScale, 0.4, { Scale = 1 }, BACK)
		tw(discordEnd.Frame, 0.3, { Position = dcEndBase }, BACK)
	end)
	local helpIconBase = helpIcon.Frame.Position
	helpBtn.MouseEnter:Connect(function()
		tw(helpBtn, 0.15, { BackgroundTransparency = 0 })
		tw(helpText, 0.15, { TextColor3 = T.text })
		helpIcon.SetColor(T.text, 0.15)
		tw(helpIcon.Frame, 0.3, { Rotation = -12 }, BACK)
	end)
	helpBtn.MouseLeave:Connect(function()
		tw(helpBtn, 0.15, { BackgroundTransparency = 1 })
		tw(helpText, 0.15, { TextColor3 = T.sub })
		helpIcon.SetColor(T.sub, 0.15)
		tw(helpIcon.Frame, 0.3, { Rotation = 0, Position = helpIconBase }, BACK)
	end)
	helpBtn.Activated:Connect(function()
		if K.done then return end
		hero.SetMood("worried")
		say("help")
		notify({
			Title = "Having trouble?",
			Content = "Join our Discord and open a ticket. We'll help you get your key.",
			Mood = "worried",
			Action = { Title = "Copy Discord invite", Icon = "message", Callback = function() copyDiscord() end },
		})
	end)
	resetMsg()
	paintField()
	paintSteps(0)
	relayout(0, bubbleHeight(SAY.hello))
	gui.Parent = parent
	updateScale()
	conns[#conns + 1] = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale)
	local backList = capture(backdrop)
	applyAlpha(backList, 0)
	anim(0.8, function(a) applyAlpha(backList, a) end, QUART)
	tw(blur, 0.9, { Size = opt.Blur })
	dropIn(hero, 0.2)
	shadowIn(heroShadowScale, heroShadow, 0.2)
	rise(bubbleHolder, 0.5)
	rise(cardHolder, 0.62, 0.7)
	rise(closeHolder, 0.85)
	rise(footer, 0.85)
	task.delay(0.65, function()
		if alive and not leaving then say("hello") end
	end)
	if not touchOnly then
		task.delay(1.1, function()
			if alive and not leaving and not K.done then input:CaptureFocus() end
		end)
	end
	if K._closeRequested then K.Close() end
	local _ = views
end
local function saveDir(title)
	local dir = tostring(title or "Mochi Hub"):gsub("[^%w_%-]", "")
	if dir == "" then dir = "MochiHub" end
	return dir
end
local function run(opt, K)
	local dir = saveDir(opt.Title)
	local keyPath = dir .. "/key.txt"
	local savedTheme = trim(fileRead(dir .. "/theme.txt") or "")
	if THEMES[savedTheme] then opt.Theme = savedTheme end
	local saved = string.upper(trim(fileRead(keyPath) or ""))
	local startReason = type(opt.StartReason) == "string" and opt.StartReason or nil
	if saved ~= "" then
		log("Found a saved key, checking it")
		local r, errored = validate(opt, saved)
		if r.Valid then
			r.Key = saved
			K.Skipped = true
			K.done = true
			log("Saved key is still valid, so the key screen is skipped. MochiKey:ResetKey(\"" .. opt.Title .. "\") shows it again.")
			keyNotice(opt, r, true)
			safeCall(opt.OnSuccess, r)
			return
		elseif r.Reason == "Offline" or r.Reason == "RateLimited" then
			log("Couldn't check the saved key (" .. r.Reason .. "), keeping it")
		elseif not errored then
			log("Saved key is " .. string.lower(r.Reason) .. ", deleting it")
			fileDelete(keyPath)
			if r.Reason ~= "Invalid" then startReason = r.Reason end
		end
	end
	buildScreen(opt, K, buildTheme(opt.Theme), keyPath)
	log("Key screen open (theme " .. opt.Theme .. ")")
	if startReason and K.showRefused then
		task.delay(1.2, function() pcall(K.showRefused, { Valid = false, Reason = startReason }) end)
	end
end
function MochiKey:ResetKey(title)
	if type(self) == "string" and title == nil then title = self end
	fileDelete(saveDir(title) .. "/key.txt")
end
local function buildUnsupported(opt, T)
	local reduced = false
	pcall(function() reduced = GuiService.ReducedMotionEnabled == true end)
	local alive = true
	local conns, scales = {}, {}
	local parent = guiParent()
	if parent then
		local old = parent:FindFirstChild("MochiUnsupported")
		if old then old:Destroy() end
	end
	local oldBlur = Lighting:FindFirstChild("MochiUnsupportedBlur")
	if oldBlur then oldBlur:Destroy() end
	local gui = make("ScreenGui", { Name = "MochiUnsupported", IgnoreGuiInset = true, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000 })
	local blur = make("BlurEffect", { Name = "MochiUnsupportedBlur", Size = 0, Parent = Lighting })
	local function addScale(o)
		local u = make("UIScale", { Parent = o })
		scales[#scales + 1] = u
		return u
	end
	local root = button(gui, { Name = "Root", Size = UDim2.fromScale(1, 1), Modal = true, Selectable = false })
	local shade = box(root, T.deep, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	local glow = frame(root, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(820, 820) })
	do
		local N = 14
		local ga = radialAlphas(N, 0.16)
		for j = N, 1, -1 do
			local k = j / N
			local f = box(glow, T.glow, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(k, k), BackgroundTransparency = 1 - ga[j] })
			corner(f, FULL)
		end
	end
	local closeHolder = frame(root, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 20), Size = UDim2.fromOffset(40, 40), ZIndex = 3 })
	addScale(closeHolder)
	local closeBtn = button(closeHolder, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.bg, BackgroundTransparency = 0.25 })
	center(closeBtn)
	corner(closeBtn, 10)
	stroke(closeBtn, T.ss, T.ssA, 1)
	center(Icon(closeBtn, "x", 17, T.sub).Frame)
	local footer = label(root, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -20), Size = UDim2.fromOffset(360, 16), Text = opt.Title .. "   ·   " .. opt.Website, TextSize = 12, TextColor3 = T.faint })
	addScale(footer)
	local column = frame(root, { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(COL_W, 600) })
	local colScale = addScale(column)
	local heroRow = frame(column, { Size = UDim2.new(1, 0, 0, 100) })
	local heroStack = frame(heroRow, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, HERO_X, 0.5, 0), Size = UDim2.fromOffset(MASCOT_W, MASCOT_H + 16) })
	local heroFloat = frame(heroStack, { Size = UDim2.fromOffset(MASCOT_W, MASCOT_H), Rotation = SMOOTH })
	local hero = newMascot(heroFloat, MASCOT_W, T, "worried")
	local heroShadow = box(heroStack, BLACK, { AnchorPoint = C, Position = UDim2.new(0.5, 0, 0, MASCOT_H + 8), Size = UDim2.fromOffset(58, 8), BackgroundTransparency = 0.65, Rotation = SMOOTH })
	corner(heroShadow, FULL)
	if not reduced then
		loopTween(heroFloat, 2, { Position = UDim2.fromScale(0, -5 / (MASCOT_H + 16)) })
		loopTween(heroShadow, 2, { Size = UDim2.fromOffset(48, 8) })
	end
	local sayText = opt.Say
	local _, sayH = textBlock(sayText, F_BODY, 16, SAY_TEXT_W, 1.1)
	local bubbleH = math.max(12 + 15 + 2 + sayH + 14, 62)
	local heroH = math.max(MASCOT_H + 16, bubbleH)
	heroRow.Size = UDim2.new(1, 0, 0, heroH)
	local bubbleHolder = frame(heroRow, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, HERO_X + MASCOT_W + HERO_GAP, 0.5, 0), Size = UDim2.fromOffset(SAY_W, bubbleH) })
	local bubble = box(bubbleHolder, T.elTop, { Size = UDim2.fromScale(1, 1), ZIndex = 1 })
	corner(bubble, 12)
	stroke(bubble, T.ss, T.ssA, 1)
	local tail = box(bubble, T.elTop, { AnchorPoint = C, Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 12), Rotation = 45, ZIndex = 2 })
	corner(tail, 2)
	stroke(tail, T.ss, T.ssA, 1)
	box(bubble, T.elTop, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(10, 20), ZIndex = 3 })
	label(bubble, { Position = UDim2.fromOffset(18, 12), Size = UDim2.new(1, -36, 0, 15), Text = "Mochi", FontFace = F_BODY_X, TextSize = 12, TextColor3 = T.acc1, TextXAlignment = LEFT, ZIndex = 4 })
	local sayLabel = label(bubble, { Position = UDim2.fromOffset(18, 29), Size = UDim2.new(1, -36, 1, -43), Text = sayText, TextSize = 16, TextColor3 = T.text, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, LineHeight = 1.1, ZIndex = 4 })
	local cardHolder = frame(column, { Position = UDim2.fromOffset(0, heroH + CARD_GAP), Size = UDim2.fromOffset(COL_W, 500) })
	softShadow(cardHolder, UDim2.new(0.5, 0, 0.5, 30), UDim2.new(1, -60, 1, -60), 16, BLACK, 0.12)
	local card = box(cardHolder, T.bg, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.06 })
	corner(card, 16)
	stroke(card, T.ss, T.ssA, 1)
	local cardGlow = box(card, T.warn, { Size = UDim2.new(1, 0, 0, 200) })
	corner(cardGlow, 16)
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 1) }), Parent = cardGlow })
	local topLine = box(card, WHITE, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.22, 0, 0, 0), Size = UDim2.new(0.56, 0, 0, 2), ZIndex = 3 })
	corner(topLine, 2)
	make("UIGradient", { Color = ColorSequence.new(T.warn, T.acc1), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.2), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) }), Parent = topLine })
	local body = frame(card, { Position = UDim2.fromOffset(PAD_X, 32), Size = UDim2.fromOffset(CONTENT_W, 400), ZIndex = 2 })
	local y = 0
	do
		local tagHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 26) })
		local row = frame(tagHolder, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, 26), AutomaticSize = AUTO_X })
		make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = row })
		local function tagPill(order, color, iconName, text)
			local tag = box(row, mix(color, 0.16, T.bg), { Size = UDim2.fromOffset(0, 26), AutomaticSize = AUTO_X, LayoutOrder = order })
			corner(tag, 7)
			make("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11), Parent = tag })
			make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = tag })
			Icon(tag, iconName, 13, color).Frame.LayoutOrder = 1
			label(tag, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AUTO_X, LayoutOrder = 2, Text = text, FontFace = F_BODY_X, TextSize = 11.5, TextColor3 = color })
		end
		tagPill(1, T.warn, "alert", "NO SCRIPT FOR THIS GAME YET")
		y = y + 26 + 12
	end
	do
		local headH = math.ceil(measure("Ag", F_HEAD, 32).Y)
		local headHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, headH) })
		local headRow = frame(headHolder, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, headH), AutomaticSize = AUTO_X })
		make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, math.ceil(textSize(F_HEAD, 32) * 0.28)), Parent = headRow })
		label(headRow, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AUTO_X, LayoutOrder = 1, Text = "Not here", FontFace = F_HEAD, TextSize = 32, TextColor3 = T.text })
		local b = label(headRow, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AUTO_X, LayoutOrder = 2, Text = "yet", FontFace = F_HEAD, TextSize = 32, TextColor3 = WHITE })
		gradient(b, T.btn1, T.btn2, 0)
		y = y + headH + 6
		local sub = "Mochi Hub doesn't have a script for this game yet. Ask for it and we'll take a look, or tell us on Discord if you expected it to work."
		local _, subH = textBlock(sub, F_BODY, 14.5, 400, 1.15)
		label(body, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.fromOffset(400, subH), Text = sub, TextSize = 14.5, TextColor3 = T.sub, TextWrapped = true, LineHeight = 1.15, TextYAlignment = Enum.TextYAlignment.Top })
		y = y + subH + 20
	end
	local GAME_H = 72
	local gameLabel
	do
		local holder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, GAME_H) })
		local g = box(holder, T.input, { Size = UDim2.fromScale(1, 1) })
		corner(g, 12)
		stroke(g, T.warn, 0.35, 1)
		local iconBox = box(g, T.el, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(48, 48) })
		corner(iconBox, 10)
		center(Icon(iconBox, "help", 22, T.faint).Frame)
		if opt.UniverseId and opt.UniverseId > 0 then
			local img = make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxthumb://type=GameIcon&id=" .. opt.UniverseId .. "&w=150&h=150", ZIndex = 2, Parent = iconBox })
			corner(img, 10)
		end
		local tx = 12 + 48 + 12
		label(g, { Position = UDim2.fromOffset(tx, 14), Size = UDim2.new(1, -tx - 118, 0, 13), Text = "YOU'RE IN", FontFace = F_BODY_X, TextSize = 10.5, TextColor3 = T.faint, TextXAlignment = LEFT })
		gameLabel = label(g, { Position = UDim2.fromOffset(tx, 28), Size = UDim2.new(1, -tx - 118, 0, 19), Text = opt.Game, FontFace = F_BODY_X, TextSize = 15.5, TextColor3 = T.text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
		label(g, { Position = UDim2.fromOffset(tx, 49), Size = UDim2.new(1, -tx - 118, 0, 13), Text = "Place " .. tostring(opt.PlaceId), FontFace = F_MONO_SEMI, TextSize = 10, TextColor3 = T.faint, TextXAlignment = LEFT })
		local pillW = math.ceil(measure("No script yet", F_BODY_X, 11).X + 20)
		local pill = box(g, mix(T.warn, 0.16, T.bg), { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(pillW, 24) })
		corner(pill, 6)
		label(pill, { Size = UDim2.fromScale(1, 1), Text = "No script yet", FontFace = F_BODY_X, TextSize = 11, TextColor3 = T.warn })
		y = y + GAME_H + 16
	end
	local function bigButton(y0, h, iconName, title, subText, style)
		local holder = frame(body, { Position = UDim2.fromOffset(0, y0), Size = UDim2.new(1, 0, 0, h) })
		local b
		local main, soft = style == "main", style == "soft"
		if main then
			b = button(holder, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0 })
			gradient(b, T.btn1, T.btn2)
			shine(b)
			softShadow(holder, UDim2.new(0.5, 0, 0.5, 16), UDim2.new(1, -36, 1, -36), 12, T.btn1, 0.1)
		elseif soft then
			b = button(holder, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = mix(T.acc1, 0.12, T.bg), BackgroundTransparency = 0 })
			stroke(b, T.acc1, 0.45, 1)
		else
			b = button(holder, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = mix(BLURPLE, 0.14, T.bg), BackgroundTransparency = 0 })
			stroke(b, BLURPLE, 0.45, 1)
		end
		center(b)
		corner(b, 12)
		local sc = make("UIScale", { Parent = b })
		local chipSize = main and 44 or 40
		local chip = box(b, (main or soft) and WHITE or BLURPLE, { AnchorPoint = C, Position = UDim2.new(0, 10 + chipSize / 2, 0.5, 0), Size = UDim2.fromOffset(chipSize, chipSize), BackgroundTransparency = main and 0.8 or 0, ZIndex = 2 })
		corner(chip, 9)
		if soft then gradient(chip, T.btn1, T.btn2) end
		local ic = Icon(chip, iconName, main and 20 or 22, WHITE)
		center(ic.Frame)
		if iconName == "discord" then
			draw(ic.Frame, { 0, 0, 24, 24 }, 22 / 24, { { "dot", 9.1, 12.9, 1.75, 2 }, { "dot", 14.9, 12.9, 1.75, 2 } }, BLURPLE)
		end
		local okIcon = Icon(chip, "checkFill", 20, WHITE)
		center(okIcon.Frame)
		okIcon.Frame.Visible = false
		local tx = 10 + chipSize + 12
		local subColor = main and WHITE or soft and T.acc1 or DC_SOFT
		local titleL = label(b, { Position = UDim2.fromOffset(tx, h / 2 - 19), Size = UDim2.new(1, -tx - 46, 0, 20), Text = title, FontFace = F_BODY_X, TextSize = main and 16 or 14.5, TextColor3 = main and WHITE or T.text, TextXAlignment = LEFT, ZIndex = 2 })
		local subL = label(b, { Position = UDim2.fromOffset(tx, h / 2 + 2), Size = UDim2.new(1, -tx - 46, 0, 16), Text = subText, TextSize = 12, TextColor3 = subColor, TextTransparency = main and 0.2 or 0, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2 })
		local endIcon = Icon(b, (main or soft) and "arrow" or "external", main and 20 or 18, subColor, 0.9)
		endIcon.Frame.AnchorPoint = Vector2.new(1, 0.5)
		endIcon.Frame.Position = UDim2.new(1, -16, 0.5, 0)
		endIcon.Frame.ZIndex = 2
		conns[#conns + 1] = b.MouseEnter:Connect(function() tw(sc, 0.2, { Scale = 1.015 }) end)
		conns[#conns + 1] = b.MouseLeave:Connect(function() tw(sc, 0.2, { Scale = 1 }) end)
		local B = { Button = b, Title = titleL, Sub = subL, Holder = holder, Icon = ic, Scale = sc }
		local busy = false
		function B.Done(newTitle, newSub)
			if busy then return end
			busy = true
			local t0, s0 = titleL.Text, subL.Text
			ic.Frame.Visible, okIcon.Frame.Visible = false, true
			titleL.Text, subL.Text = newTitle, newSub
			if not reduced then seq(sc, { { 0.08, { Scale = 0.97 } }, { 0.25, { Scale = 1 }, BACK, OUT } }) end
			task.delay(2.6, function()
				if not alive then return end
				ic.Frame.Visible, okIcon.Frame.Visible = true, false
				titleL.Text, subL.Text = t0, s0
				busy = false
			end)
		end
		return B
	end
	local request = bigButton(y, 64, "heart", "Request this game", "Copies a link with this game filled in", "main")
	y = y + 64 + 10
	local discord = bigButton(y, 58, "discord", "Tell us on Discord", "Report a problem, or ask for this game", "discord")
	y = y + 58 + 12
	local quietHolder = frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 28) })
	local quietRow = frame(quietHolder, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, 28), AutomaticSize = AUTO_X })
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = quietRow })
	local function quietLink(order, iconName, text)
		local b = button(quietRow, { Size = UDim2.fromOffset(0, 28), AutomaticSize = AUTO_X, LayoutOrder = order, BackgroundColor3 = mix(T.acc1, 0.15, T.bg), BackgroundTransparency = 1 })
		corner(b, 8)
		make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = b })
		make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5), Parent = b })
		Icon(b, iconName, 14, T.faint).Frame.LayoutOrder = 1
		local l = label(b, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AUTO_X, LayoutOrder = 2, Text = text, FontFace = F_BODY, TextSize = 12.5, TextColor3 = T.sub })
		conns[#conns + 1] = b.MouseEnter:Connect(function() tw(b, 0.15, { BackgroundTransparency = 0 }) end)
		conns[#conns + 1] = b.MouseLeave:Connect(function() tw(b, 0.15, { BackgroundTransparency = 1 }) end)
		return b, l
	end
	local gamesText = "See every supported game"
	local gamesBtn, gamesLabel = quietLink(1, "link", gamesText)
	local uniText = "Universal script (no key)"
	local uniBtn, uniLabel
	if opt.Universal then
		label(quietRow, { Size = UDim2.fromOffset(8, 28), LayoutOrder = 2, Text = "·", TextSize = 12.5, TextColor3 = T.faint })
		uniBtn, uniLabel = quietLink(3, "chevronRight", uniText)
	end
	y = y + 28
	body.Size = UDim2.fromOffset(CONTENT_W, y)
	local CARD_H = 32 + y + 24
	cardHolder.Size = UDim2.fromOffset(COL_W, CARD_H)
	local COL_H = heroH + CARD_GAP + CARD_H
	column.Size = UDim2.fromOffset(COL_W, COL_H)
	local toastHolder = frame(root, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 24), Size = UDim2.fromOffset(460, 40), ZIndex = 4 })
	addScale(toastHolder)
	local toastBox = box(toastHolder, T.elTop, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, 40), AutomaticSize = AUTO_X, Visible = false })
	corner(toastBox, 10)
	stroke(toastBox, T.ss, T.ssA, 1)
	make("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 16), Parent = toastBox })
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = toastBox })
	local toastIcon = Icon(toastBox, "checkFill", 16, T.ok)
	toastIcon.Frame.LayoutOrder = 1
	local toastBad = Icon(toastBox, "alert", 16, T.bad)
	toastBad.Frame.LayoutOrder = 1
	local toastLabel = label(toastBox, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AUTO_X, LayoutOrder = 2, TextSize = 13, FontFace = F_BODY_X, TextColor3 = T.text })
	local toastToken = 0
	local function toast(text, kind)
		local isLink = kind == "link"
		toastToken = toastToken + 1
		local my = toastToken
		toastIcon.Frame.Visible = kind == nil
		toastBad.Frame.Visible = kind == "error"
		toastLabel.FontFace = isLink and F_MONO_SEMI or F_BODY_X
		toastLabel.Text = text
		toastBox.Visible = true
		task.delay(isLink and 8 or 3, function() if my == toastToken and alive then toastBox.Visible = false end end)
	end
	local function copyLink(link, btn, doneTitle)
		local ok = clip(link)
		print("[Mochi] " .. link)
		if ok then
			if btn then btn.Done(doneTitle or "Link copied!", "Paste it in your browser") end
			toast("Link copied. Paste it in your browser")
		else
			toast(link, "link")
		end
		return ok
	end
	local function sayLine(text, mood)
		sayLabel.Text = text
		if mood then hero.SetMood(mood) end
	end
	conns[#conns + 1] = request.Button.Activated:Connect(function()
		copyLink(opt.RequestLink, request, "Request link copied!")
		sayLine("Yay, thank you! Paste the link in your browser and tell us what you'd like~", "happy")
	end)
	conns[#conns + 1] = discord.Button.Activated:Connect(function()
		copyLink(opt.Discord, discord, "Discord link copied!")
		sayLine("My friends on Discord will help you out, see you there~", "happy")
	end)
	conns[#conns + 1] = gamesBtn.Activated:Connect(function()
		if copyLink(opt.GamesLink) then
			gamesLabel.Text = "Link copied!"
			task.delay(2.6, function() if alive then gamesLabel.Text = gamesText end end)
		end
		sayLine("Here's every game I know! Maybe you'll find a new favourite~", "normal")
	end)
	local function updateScale()
		local vs = gui.AbsoluteSize
		if vs.X < 2 or vs.Y < 2 then return end
		local fit = math.min(vs.Y / (COL_H + 140), (vs.X - 24) / COL_W)
		local s = math.clamp(math.min(fit, math.max(1, vs.Y / 1080)), 0.3, 3)
		for _, u in ipairs(scales) do u.Scale = s end
		glow.Size = UDim2.fromOffset(820 * s, 820 * s)
	end
	gui.Parent = parent
	conns[#conns + 1] = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale)
	updateScale()
	local list = capture(column)
	applyAlpha(list, 0)
	local s0 = colScale.Scale
	tw(shade, reduced and 0 or 0.35, { BackgroundTransparency = 0.18 })
	tw(blur, reduced and 0 or 0.35, { Size = 16 })
	if reduced then
		applyAlpha(list, 1)
	else
		colScale.Scale = s0 * 0.94
		tw(colScale, 0.55, { Scale = s0 }, BACK, OUT)
		anim(0.4, function(a) applyAlpha(list, a) end, QUART, OUT)
	end
	local closing = false
	local function close()
		if closing then return end
		closing = true
		alive = false
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		local d = reduced and 0 or 0.3
		anim(d, function(a) applyAlpha(list, 1 - a) end, QUART, OUT)
		tw(shade, d, { BackgroundTransparency = 1 })
		tw(blur, d, { Size = 0 })
		if d > 0 then tw(colScale, d, { Scale = colScale.Scale * 0.96 }) end
		task.delay(d + 0.05, function()
			pcall(function() gui:Destroy() end)
			pcall(function() blur:Destroy() end)
		end)
		safeCall(opt.OnClose)
	end
	closeBtn.Activated:Connect(close)
	if uniBtn then
		local loading = false
		conns[#conns + 1] = uniBtn.Activated:Connect(function()
			if loading or closing then return end
			loading = true
			uniLabel.Text = "Starting the universal script…"
			sayLine("Okay! Starting the universal script~", "normal")
			task.spawn(function()
				local ok, src = pcall(game.HttpGet, game, opt.Universal)
				local fn = ok and type(src) == "string" and #src > 0 and loadstring(src) or nil
				if not fn then
					loading = false
					if not alive then return end
					uniLabel.Text = uniText
					toast("Couldn't load the universal script. Try again in a minute.", "error")
					sayLine("Uh oh, it didn't load… try again in a minute?", "worried")
					return
				end
				close()
				task.wait(0.35)
				task.spawn(fn)
			end)
		end)
	end
	if opt.LookupName then
		task.spawn(function()
			local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(opt.PlaceId) end)
			if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" and gameLabel.Parent then
				gameLabel.Text = info.Name
			end
		end)
	end
	return { Close = close, Gui = gui }
end
function MochiKey:Unsupported(o)
	if o == nil and type(self) == "table" and self ~= MochiKey then o = self end
	o = o or {}
	local placeId = tonumber(o.PlaceId) or game.PlaceId
	local site = tostring(o.Website or "mochihub.net"):gsub("^https?://", ""):gsub("/+$", "")
	local opt = {
		Title = tostring(o.Title or "Mochi Hub"),
		Theme = THEMES[o.Theme] and o.Theme or "Mochi",
		Game = o.Game and tostring(o.Game) or ("Place " .. placeId),
		LookupName = o.Game == nil,
		PlaceId = placeId,
		UniverseId = tonumber(o.UniverseId) or (placeId == game.PlaceId and game.GameId) or 0,
		Website = site,
		RequestLink = tostring(o.RequestLink or ("https://" .. site .. "/request-script?place=" .. placeId)),
		Discord = tostring(o.Discord or ("https://" .. site .. "/discord")),
		GamesLink = tostring(o.GamesLink or ("https://" .. site .. "/scripts")),
		Universal = type(o.Universal) == "string" and o.Universal ~= "" and o.Universal or nil,
		Say = tostring(o.Say or "Aww… I don't know this game yet! Tell us you want it and I'll pass it on~"),
		OnClose = o.OnClose,
	}
	local savedTheme = trim(fileRead(saveDir(opt.Title) .. "/theme.txt") or "")
	if THEMES[savedTheme] then opt.Theme = savedTheme end
	return buildUnsupported(opt, buildTheme(opt.Theme))
end
function MochiKey:Init(o)
	if o == nil and type(self) == "table" and self ~= MochiKey then o = self end
	o = o or {}
	local opt = {
		Title = tostring(o.Title or "Mochi Hub"),
		Theme = THEMES[o.Theme] and o.Theme or "Mochi",
		KeyLink = type(o.KeyLink) == "function" and o.KeyLink or tostring(o.KeyLink or "https://example.com/get-key"),
		KeyLinkFallback = tostring(o.KeyLinkFallback or (type(o.KeyLink) == "string" and o.KeyLink) or "https://mochihub.net/key/"),
		Discord = tostring(o.Discord or "mochihub.net/discord"),
		Blur = tonumber(o.Blur) or 16,
		Tag = tostring(o.Tag or "Key system"),
		Heading = type(o.Heading) == "table" and { tostring(o.Heading[1] or ""), tostring(o.Heading[2] or "") } or { "Enter your", "key" },
		Subtitle = tostring(o.Subtitle or "Paste the key from the key page, then press the arrow to open the script."),
		Footer = tostring(o.Footer or "Free keys last 24h"),
		LinkNote = tostring(o.LinkNote or "Copies the link to your key page"),
		Steps = (type(o.Steps) == "table" and #o.Steps == 3) and o.Steps or STEPS,
		Validate = o.Validate or function() return { Valid = false, Reason = "Invalid" } end,
		SuccessScreen = o.SuccessScreen == true,
		Layout = (o.Layout == "column" or o.Layout == "side") and o.Layout or "auto",
		OnSuccess = o.OnSuccess,
		StartReason = type(o.StartReason) == "string" and o.StartReason or nil,
		OnClose = o.OnClose,
	}
	local K = {}
	K.Close = function() K._closeRequested = true end
	task.spawn(run, opt, K)
	return K
end
return MochiKey
]===], "=MochiKey"))()
return MochiKey:Unsupported(type(options) == "table" and options or { Title = "Mochi Hub" })
