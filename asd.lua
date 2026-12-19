-- HANX HUB v4 - FLOATING ICON DRAGGABLE + SAVE VIP + TOF VIP FULL SLIDERS & INSTANT RELOAD INSIDE OMNI-AIM
--=====HANX HUB V4 CORE & SERVICES FREE======----
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local Stats             = game:GetService("Stats")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local HttpService       = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService   = game:GetService("TeleportService")
local VirtualUser       = game:GetService("VirtualUser")
local CoreGui           = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local LP = LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local LOCAL_TEST_ENABLED = false
local LOCAL_TEST_KEY = "HANX-VIP-10S"
local LOCAL_TEST_SEC = 10

local HANX_ASSETS = {
	logo_id          = "rbxassetid://122823093583910",
	bg_id            = "rbxassetid://127355236328933",
	bg_transparency  = 0.12,
	minisize_logo_id = "rbxassetid://122823093583910",
}

local HANX_ENDPOINTS = {
	auto_activate = "https://hannxhub.vercel.app/api/auto-activate",
	verify_key    = "https://hannxhub.vercel.app/api/verify-key",
	youtube       = "https://www.youtube.com/@HANNXHUB",
	discord       = "https://discord.gg/VV3Pfnbc5D",
	website       = "https://hannxhub.vercel.app",
}

local GUARD_TOKEN = tostring(os.clock()) .. "_" .. tostring(math.random(100000, 999999))
local SharedEnv = (type(getgenv) == "function") and getgenv() or _G
SharedEnv.HanxHubV4_ActiveToken = GUARD_TOKEN
SharedEnv.HanxHubV4_SurvivorDefaultsSet = false -- reset tiap script dijalankan ulang
SharedEnv.HanxHubV4_UsedKeys = SharedEnv.HanxHubV4_UsedKeys or {}
SharedEnv.HanxHubV4_SavedVip = SharedEnv.HanxHubV4_SavedVip or {}
SharedEnv.HanxHubV4_ConfigSlots = SharedEnv.HanxHubV4_ConfigSlots or {}
SharedEnv.HanxHubV4_AutoLoadSlot = SharedEnv.HanxHubV4_AutoLoadSlot

local function safeClamp(val, minBound, maxBound)
	local a = tonumber(minBound)
	local b = tonumber(maxBound)
	if not a or a ~= a then a = 0 end
	if not b or b ~= b then b = a end
	if a > b then
		a, b = b, a
	end
	local n = tonumber(val)
	if not n or n ~= n then
		return a
	end
	if n < a then return a end
	if n > b then return b end
	return n
end

local function safeFind(parent, name, recursive)
	if not parent then return nil end
	local ok, res = pcall(function()
		return parent:FindFirstChild(name, recursive)
	end)
	return ok and res or nil
end

local function safeToString(val, fallback)
	local t = typeof(val)
	if t == "string" then
		return val
	elseif t == "buffer" then
		return fallback or ""
	elseif val ~= nil then
		local ok, out = pcall(tostring, val)
		if ok and type(out) == "string" then
			return out
		end
	end
	return fallback or ""
end

local function isTokenValid()
	return SharedEnv.HanxHubV4_ActiveToken == GUARD_TOKEN
end

local GUIParent
pcall(function() if type(gethui) == "function" then GUIParent = gethui() end end)
if not GUIParent then pcall(function() GUIParent = CoreGui end) end
if not GUIParent then pcall(function() GUIParent = PlayerGui end) end

local function purgeOldGui()
	local targets = { PlayerGui, CoreGui }
	if GUIParent and not table.find(targets, GUIParent) then
		table.insert(targets, GUIParent)
	end
	for _, container in ipairs(targets) do
		pcall(function()
			for _, obj in ipairs(container:GetChildren()) do
				if obj.Name == "HANX_HUB_V4_MAIN"
					or obj.Name == "HANX_HUB_GUI"
					or obj.Name == "HanxRedeemToast"
					or obj.Name == "HanxHubV4_TOFSilentFOV"
					or obj.Name == "HanxHubV4_TOFTargetOverlay"
					or obj.Name == "HanxHub_FreeFovCircle"
					or obj.Name == "HanxHub_TofTargetBox"
					or obj.Name == "HanxHub_TofHitTag" then
					pcall(function() obj:Destroy() end)
				end
			end
		end)
	end
end
purgeOldGui()

-- [SPLASH] Notifikasi loading modern (bukan layar penuh), hilang sendiri saat menu siap.
local HanxSplashGui
pcall(function()
	if not GUIParent then return end
	local sg = Instance.new("ScreenGui")
	sg.Name = "HanxHubSplash"
	sg.IgnoreGuiInset = true
	sg.ResetOnSpawn = false
	sg.DisplayOrder = 999
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.new(0.5, 0, 0, 22)
	card.Size = UDim2.fromOffset(300, 62)
	card.BackgroundColor3 = Color3.fromRGB(11, 7, 22)
	card.BackgroundTransparency = 0.08
	card.BorderSizePixel = 0
	card.Parent = sg
	local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 16); cc.Parent = card
	local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(150, 110, 255); st.Thickness = 1; st.Transparency = 0.55; st.Parent = card
	local bar = Instance.new("Frame")
	bar.Name = "Accent"
	bar.Position = UDim2.new(0, 14, 0, 14)
	bar.Size = UDim2.fromOffset(4, 34)
	bar.BackgroundColor3 = Color3.fromRGB(170, 120, 255)
	bar.BorderSizePixel = 0
	bar.Parent = card
	local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bar
	local grad = Instance.new("UIGradient"); grad.Rotation = 90; grad.Color = ColorSequence.new(Color3.fromRGB(190, 140, 255), Color3.fromRGB(255, 196, 84)); grad.Parent = bar
	local lb = Instance.new("TextLabel")
	lb.Position = UDim2.new(0, 30, 0, 11)
	lb.Size = UDim2.new(1, -44, 0, 20)
	lb.BackgroundTransparency = 1
	lb.Font = Enum.Font.GothamBold
	lb.TextSize = 15
	lb.TextXAlignment = Enum.TextXAlignment.Left
	lb.TextColor3 = Color3.fromRGB(245, 240, 255)
	lb.Text = "HANX HUB"
	lb.Parent = card
	local sub = Instance.new("TextLabel")
	sub.Position = UDim2.new(0, 30, 0, 31)
	sub.Size = UDim2.new(1, -44, 0, 16)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 12
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = Color3.fromRGB(168, 152, 208)
	sub.Text = "Loading..."
	sub.Parent = card
	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 30, 1, -8)
	track.Size = UDim2.new(1, -44, 0, 2)
	track.BackgroundColor3 = Color3.fromRGB(40, 28, 70)
	track.BorderSizePixel = 0
	track.Parent = card
	local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = Color3.fromRGB(180, 130, 255)
	fill.BorderSizePixel = 0
	fill.Parent = track
	local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill
	local fg = Instance.new("UIGradient"); fg.Color = ColorSequence.new(Color3.fromRGB(170, 120, 255), Color3.fromRGB(255, 196, 84)); fg.Parent = fill
	sg.Parent = GUIParent
	HanxSplashGui = sg
	task.spawn(function()
		local dots = 0
		while sg.Parent do
			dots = (dots % 3) + 1
			sub.Text = "Loading" .. string.rep(".", dots)
			TweenService:Create(fill, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 1) }):Play()
			task.wait(1.2)
			if not sg.Parent then break end
			fill.Size = UDim2.fromScale(0, 1)
		end
	end)
end)

-- Unduhan ikon dipisah. GUI ditampilkan dulu, ikon menyusul di belakang layar.
local Lucide

local function loadLucideLibrary()
	pcall(function()
		-- Cache lintas-execute: unduhan + loadstring ikon cuma sekali, execute berikutnya tidak berat.
		local cached = SharedEnv.HanxHubV4_Lucide
		if type(cached) == "table" then Lucide = cached; return end
		local function wrapReq(fn) return function(u) local r = fn({ Url = u, Method = "GET" }); return r and (r.Body or r.body) end end
		local httpGetFn = (typeof(game.HttpGet) == "function" and function(u) return game:HttpGet(u) end)
			or (type(request) == "function" and wrapReq(request))
			or (type(http_request) == "function" and wrapReq(http_request))
			or (type(http) == "table" and type(http.request) == "function" and wrapReq(http.request))
			or (type(syn) == "table" and type(syn.request) == "function" and wrapReq(syn.request))
		if httpGetFn then
			local src = httpGetFn("https://github.com/latte-soft/lucide-roblox/releases/latest/download/lucide-roblox.luau")
			if type(src) == "string" and #src > 0 then
				local fn = loadstring(src)
				if type(fn) == "function" then
					Lucide = fn()
					if type(Lucide) == "table" then SharedEnv.HanxHubV4_Lucide = Lucide end
				end
			end
		end
	end)
end

local Callbacks = {}
local Connections = {}
local unloaded = false

local function trackConn(conn)
	if conn then table.insert(Connections, conn) end
	return conn
end

local WHITE = Color3.fromRGB(255, 255, 255)
local MUTED_PURPLE = Color3.fromRGB(168, 152, 208)

local Theme = {
	Background    = Color3.fromRGB(6, 3, 14),
	Sidebar       = Color3.fromRGB(12, 6, 25),
	Panel         = Color3.fromRGB(14, 7, 29),
	Section       = Color3.fromRGB(20, 10, 42),
	Control       = Color3.fromRGB(29, 15, 60),
	Hover         = Color3.fromRGB(41, 22, 82),
	Stroke        = Color3.fromRGB(104, 48, 204),
	StrokeSoft    = Color3.fromRGB(64, 28, 130),
	Text          = WHITE,
	Muted         = MUTED_PURPLE,
	Accent        = Color3.fromRGB(92, 36, 194),
	AccentDeep    = Color3.fromRGB(56, 20, 124),
	AccentBright  = WHITE,
	Gold          = WHITE,
	GoldSoft      = Color3.fromRGB(44, 22, 88),
	FreeTag       = WHITE,
	FreePillBg    = Color3.fromRGB(26, 44, 56),
	ExpireAlert   = WHITE,
	ExpireAmber   = WHITE,
	Danger        = WHITE,
	Off           = Color3.fromRGB(30, 16, 58),
}

local State = {
	IsVip = false,
	RoleText = "FREE",
	Key = "",
	ExpiresAt = nil,
	TotalDuration = nil,
	StartedAt = os.clock(),
	StatusMsg = "1 key = 1 ID • FREE limited • VIP unlocks all",
	ExpiringSoon = false,
	RedeemLocked = false,
}

local FeatureState = {
	PlayerESP          = false,
	KillerOutline      = false,
	AutoParry          = false,
	Tracker            = false,
	AntiAFK            = false,
	AntiLag            = false,
	BoostFPS           = false,
	PingBooster        = false,
	Fullbright         = false,
	ParryLowFps        = false,
	CamDBD             = false,
	CamDBDSide         = 1,
	CamDBDSideOffset   = 2.6,
	CamDBDHeight       = 1.2,
	CamDBDZoom         = 9,
	CamDBDFov          = 75,
	CamDBDLean         = 0.35,
	CamDBDFreeCursor   = false,
	HDMode             = false,
	TofFreeEnable      = false,
	TrapSkill          = false,
	TrapSkillMode      = "Legit",
	VaultEnabled       = false,
	VaultMode          = "Fast",
	VaultUnlimited     = false,
	ButcherFreeEnabled = false,
	ButcherVipEnabled  = false,
	ButcherPrediction  = true,
	ButcherPredMult    = 1,
	ButcherRange       = 50,
	ButcherSpeed       = 140,
	ButcherAimHeight   = 0.5,
	ButcherLowHp       = false,
	ButcherAimHead     = false,
	VeilFreeEnabled    = false,
	VeilVipEnabled     = false,
	VeilVipPredict     = true,
	VeilVipZig         = true,
	VeilVipRange       = 500,
	VeilVipFov         = 230,
	VeilVipSpeed       = 280,
	VeilVipDrop        = 0.5,
	VeilVipMarker      = true,
	VeilVipLine        = true,
	GenSkill           = false,
	GenSkillMode       = "Normal",
	GenSkillSpeed      = 1,
	TofFreeFov         = 90,
	TofFreeZigZag      = false,
	TofFreeShowCircle  = false,
	TofFreeShowLaser   = false,
	TofVipEnable       = false,
	TofVipCamLock      = false,
	TofVipRange        = 1000,
	TofVipFov          = 180,
	TofVipIgnoreFov    = false,
	TofVipLeadScale    = 100,
	TofVipLineSmooth   = 70,
	TofVipZigZag       = false,
	TofVipLaser        = false,
	TofVipLaserOnlyAim = false,
	TofVipLaserLen     = 550,
	TofVipLaserThick   = 16,
	TofVipTargetBox    = false,
	TofVipHitText      = false,
	TofVipBulletSpeed   = 800,
	TofVipPingComp      = 60,
	TofVipDropComp      = 100,
	SkipLoading        = false,
	ParryFreeEnable    = false,
	ParryFreeRange     = 14,
	ParryFreeFace      = 8,
	ParryFreeFaceOn    = false,
	ParryFreeAggr      = 0,
	ParryFreeRing      = false,
	ParryVipEnable     = false,
	ParryVipRange      = 16,
	ParryVipDelayMs    = 0,
	ParryVipExtend     = 6,
	ParryVipFace       = 9,
	ParryVipPingComp   = 75,
	ParryVipOffset     = 0,
	ParryVipRing       = false,
	ParryVipWarn       = true,
	ParryVipAntiFake   = true,
	ParryVipAntiMiss   = true,
	ParryVipPing       = true,
	ParryVipHighPing   = false,
	ParryVipNewAnim    = false,
	ParryVipAggr       = false,
	ActiveSlotName     = "default",
	AutoLoadEnabled    = false,
	AutoLoadSlotName   = "default",
}

local function isVipUnlocked()
	return State.IsVip == true
end

local function setPropSafe(obj, prop, value)
	obj[prop] = value
end

local function make(className, properties, parent)
	local object = Instance.new(className)
	if properties then
		for property, value in pairs(properties) do
			pcall(setPropSafe, object, property, value)
		end
	end
	if parent then object.Parent = parent end
	return object
end

local function corner(parent, radius)
	return make("UICorner", { CornerRadius = UDim.new(0, radius or 16) }, parent)
end

local function stroke(parent, color, thickness, transparency)
	return make("UIStroke", {
		Color = color or Theme.Stroke,
		Thickness = thickness or 1,
		Transparency = transparency or 0.35,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function pad(parent, left, right, top, bottom)
	return make("UIPadding", {
		PaddingLeft = UDim.new(0, left or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingTop = UDim.new(0, top or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
	}, parent)
end

local function listLayout(parent, direction, gap, horizontalAlignment)
	return make("UIListLayout", {
		FillDirection = direction or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap or 0),
		HorizontalAlignment = horizontalAlignment or Enum.HorizontalAlignment.Left,
	}, parent)
end

local function tween(object, properties, duration, style, dir)
	if not object or not object.Parent then return end
	local ok, tw = pcall(function()
		return TweenService:Create(
			object,
			TweenInfo.new(
				duration or 0.22,
				style or Enum.EasingStyle.Quint,
				dir or Enum.EasingDirection.Out
			),
			properties
		)
	end)
	if ok and tw then tw:Play() end
	return tw
end

-- Efek hover dimatikan: hemat performa di HP.
local function addHover(btn, normalColor, hoverColor, normalStroke, hoverStroke)
	if not btn then return end
	hoverColor = hoverColor or Theme.Hover
	if normalStroke and hoverStroke then
		trackConn(btn.MouseEnter:Connect(function()
			if btn:GetAttribute("Locked") == true then return end
			btn.BackgroundColor3 = hoverColor
			normalStroke.Color = hoverStroke
		end))
		trackConn(btn.MouseLeave:Connect(function()
			if btn:GetAttribute("Locked") == true then return end
			btn.BackgroundColor3 = normalColor
			normalStroke.Color = Theme.Stroke
		end))
	end
end

local iconJobs = {}
local iconJobOf = {}

local ICON_GLYPHS = {
	search = "⌕", ["square-pen"] = "✎", crown = "♛", plus = "+", minus = "−", x = "✕",
	gauge = "◎", activity = "∿", ["sliders-horizontal"] = "≡", lock = "⚿", sparkles = "✦",
	link = "⛓", ["key-round"] = "⚿", ["alert-triangle"] = "⚠", eye = "◉", flame = "◈",
	shield = "⛨", radar = "◎", zap = "⚡", clock = "⏱", monitor = "▣", ["fast-forward"] = "▶▶",
	["rotate-ccw"] = "↺", copy = "⎘", crosshair = "⊕", home = "⌂", settings = "⚙",
	user = "👤", heart = "♥", star = "★", info = "ℹ", check = "✓", chevron = "›",
	["chevron-down"] = "▾", ["chevron-up"] = "▴", ["chevron-left"] = "◂", ["chevron-right"] = "▸",
	["mouse-pointer"] = "➤",
}
local function glyphFor(name)
	local n = tostring(name or ""):lower()
	if ICON_GLYPHS[n] then return ICON_GLYPHS[n] end
	-- fallback: first letter uppercased
	if #n > 0 then return string.upper(string.sub(n, 1, 1)) end
	return "•"
end

local function applyIconJob(job)
	if not job or not job.obj or not job.obj.Parent then return end
	if not (Lucide and type(Lucide.ImageLabel) == "function") then return end
	-- Ikon yang sudah benar tidak dibuat ulang (mencegah ikon berkedip).
	if job.image and job.image.Parent ~= nil then
		if job.appliedName == job.name and job.appliedSize == job.size then
			pcall(function() job.image.ImageColor3 = job.color end)
			return
		end
		pcall(function() job.image:Destroy() end)
		job.image = nil
	end
	pcall(function()
		local img = Lucide.ImageLabel(job.name, job.size, {
			BackgroundTransparency = 1,
			ImageColor3 = job.color,
			Size = UDim2.fromOffset(job.size, job.size),
			Position = job.position or UDim2.new(),
			AnchorPoint = job.anchor or Vector2.zero,
			Parent = job.parent,
		})
		if img then
			job.obj.Visible = false
			job.image = img
			job.appliedName = job.name
			job.appliedSize = job.size
		end
	end)
end

local function refreshAllIcons()
	task.spawn(function()
		for i, job in ipairs(iconJobs) do
			pcall(applyIconJob, job)
			if i % 15 == 0 then task.wait() end
		end
	end)
end

local function addIcon(parent, iconName, size, color, position, anchor)
	local sz = size or 18
	local col = color or WHITE
	if Lucide and type(Lucide.ImageLabel) == "function" then
		local ok, icon = pcall(function()
			return Lucide.ImageLabel(iconName, sz, {
				BackgroundTransparency = 1,
				ImageColor3 = col,
				Size = UDim2.fromOffset(sz, sz),
				Position = position or UDim2.new(),
				AnchorPoint = anchor or Vector2.zero,
				Parent = parent,
			})
		end)
		if ok and icon then
			icon.ImageColor3 = col
			return icon
		end
	end
	local lbl = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(sz, sz),
		Position = position or UDim2.new(),
		AnchorPoint = anchor or Vector2.zero,
		Text = glyphFor(iconName),
		TextColor3 = col,
		TextSize = math.floor(sz * 0.9),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = parent,
	})
	local job = {
		parent = parent,
		name = iconName,
		size = sz,
		color = col,
		position = position,
		anchor = anchor,
		obj = lbl,
	}
	table.insert(iconJobs, job)
	iconJobOf[lbl] = job
	return lbl
end

local function setIconGlyph(iconObj, iconName, size, color)
	if not iconObj then return end
	local job = iconJobOf[iconObj]
	if job then
		local changed = (job.name ~= iconName) or (size ~= nil and job.size ~= size)
		job.name = iconName
		job.size = size or job.size
		if color then job.color = color end
		if changed then
			pcall(applyIconJob, job)
		elseif job.image and job.image.Parent ~= nil and color then
			pcall(function() job.image.ImageColor3 = color end)
		end
		return
	end
	if iconObj:IsA("TextLabel") then
		local g = glyphFor(iconName)
		if iconObj.Text ~= g then iconObj.Text = g end
		if color then iconObj.TextColor3 = color end
		if size then iconObj.TextSize = math.floor(size * 0.9) end
		return
	end
	if not iconObj:IsA("ImageLabel") then return end
	if color then pcall(function() iconObj.ImageColor3 = color end) end
	if iconObj:GetAttribute("HanxIconName") == iconName then return end
	if Lucide and type(Lucide.ImageLabel) == "function" then
		pcall(function()
			local temp = Lucide.ImageLabel(iconName, size or 14, { BackgroundTransparency = 1 })
			if temp and temp.Image and temp.Image ~= "" then
				iconObj.Image = temp.Image
				iconObj.ImageRectOffset = temp.ImageRectOffset
				iconObj.ImageRectSize = temp.ImageRectSize
			end
			if temp then temp:Destroy() end
		end)
		pcall(function() iconObj:SetAttribute("HanxIconName", iconName) end)
	end
end

local function invokeCallback(key, value)
	local callback = Callbacks[key]
	if type(callback) == "function" then
		task.spawn(function()
			local ok, err = pcall(callback, value)
			if not ok then warn("Callback error [" .. safeToString(key, "?") .. "]:", safeToString(err, "unknown")) end
		end)
	end
end

local function copyToClip(txt)
	local clean = safeToString(txt, "")
	pcall(function()
		if type(setclipboard) == "function" then
			setclipboard(clean)
		elseif type(toclipboard) == "function" then
			toclipboard(clean)
		elseif type(set_clipboard) == "function" then
			set_clipboard(clean)
		end
	end)
end

local function formatDuration(sec)
	local total = math.max(0, math.floor((tonumber(sec) or 0) + 0.5))
	local h = math.floor(total / 3600)
	local m = math.floor((total % 3600) / 60)
	local s = total % 60
	if h > 0 then return string.format("%02d:%02d:%02d", h, m, s) end
	return string.format("%02d:%02d", m, s)
end

local function parseIsoToUnix(isoStr)
	if type(isoStr) ~= "string" then return nil end
	local y, mo, d, h, mi, s = string.match(isoStr, "(%d+)%-(%d+)%-(%d+)[T ](%d+):(%d+):(%d+)")
	if not y then return nil end
	local ok, ts = pcall(function()
		return os.time({
			year = tonumber(y), month = tonumber(mo), day = tonumber(d),
			hour = tonumber(h), min = tonumber(mi), sec = tonumber(s),
		})
	end)
	return ok and ts or nil
end

--=====VIP SAVE & AUTO ACTIVATE VIP======----
local VIP_FOLDER_NAME = "HANX_HUB_V4_CONFIGS"

local function hasVipFileIO()
	return type(isfolder) == "function"
		and type(makefolder) == "function"
		and type(isfile) == "function"
		and type(readfile) == "function"
		and type(writefile) == "function"
end

local function ensureVipFolder()
	if not hasVipFileIO() then return false end
	local ok = pcall(function()
		if not isfolder(VIP_FOLDER_NAME) then
			makefolder(VIP_FOLDER_NAME)
		end
	end)
	return ok
end

local function getSavedVipKey()
	return tostring(LocalPlayer.UserId)
end

local function getVipFilePath()
	return VIP_FOLDER_NAME .. "/vip_" .. getSavedVipKey() .. ".json"
end

local function writeVipRecordToDisk(rec)
	if not hasVipFileIO() or not ensureVipFolder() then return end
	pcall(function()
		local path = getVipFilePath()
		if type(rec) == "table" then
			writefile(path, HttpService:JSONEncode(rec))
		elseif type(delfile) == "function" and isfile(path) then
			delfile(path)
		end
	end)
end

local function readVipRecordFromDisk()
	if not hasVipFileIO() or not ensureVipFolder() then return nil end
	local path = getVipFilePath()
	local ok, raw = pcall(function()
		if isfile(path) then return readfile(path) end
		return nil
	end)
	if ok and type(raw) == "string" and #raw > 0 then
		local decOk, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
		if decOk and type(decoded) == "table" then
			return decoded
		end
	end
	return nil
end

local function clearSavedVip()
	SharedEnv.HanxHubV4_SavedVip[getSavedVipKey()] = nil
	writeVipRecordToDisk(nil)
end

local lastVipWriteKey, lastVipWriteAt = nil, 0
local function saveActiveVip(cleanedKey, expClock, totalDuration)
	local uidKey = getSavedVipKey()
	if expClock and expClock <= os.clock() then
		clearSavedVip()
		return
	end
	local rec
	if expClock and expClock > os.clock() then
		local remainingSec = math.max(0, expClock - os.clock())
		rec = {
			key = safeToString(cleanedKey, State.Key or ""),
			expiresUnix = os.time() + remainingSec,
			totalDuration = math.max(1, tonumber(totalDuration) or remainingSec),
			permanent = false,
		}
	else
		rec = {
			key = safeToString(cleanedKey, State.Key or ""),
			expiresUnix = nil,
			totalDuration = nil,
			permanent = true,
		}
	end
	SharedEnv.HanxHubV4_SavedVip[uidKey] = rec
	local nowWv = os.clock()
	local kNow = safeToString(cleanedKey, State.Key or "")
	if kNow ~= lastVipWriteKey or (nowWv - lastVipWriteAt) >= 20 then
		lastVipWriteKey, lastVipWriteAt = kNow, nowWv
		writeVipRecordToDisk(rec)
	end
end

local function loadSavedVip()
	local uidKey = getSavedVipKey()
	local rec = SharedEnv.HanxHubV4_SavedVip[uidKey]
	if type(rec) ~= "table" then
		rec = readVipRecordFromDisk()
		if type(rec) == "table" then
			SharedEnv.HanxHubV4_SavedVip[uidKey] = rec
		end
	end
	if type(rec) ~= "table" then return nil end

	if rec.permanent == true then
		return {
			key = safeToString(rec.key, ""),
			expClock = nil,
			totalDuration = nil,
		}
	end

	local expUnix = tonumber(rec.expiresUnix)
	if not expUnix or expUnix <= os.time() then
		clearSavedVip()
		return nil
	end
	local rem = expUnix - os.time()
	return {
		key = safeToString(rec.key, ""),
		expClock = os.clock() + rem,
		totalDuration = math.max(rem, tonumber(rec.totalDuration) or rem),
	}
end

--=====CONFIG MANAGER FREE======----
local ConfigManager = {}
local CounterParryFree, CounterParryVIP, HanxMoonwalk
do
	local FOLDER_NAME = VIP_FOLDER_NAME
	local AUTO_FILE = FOLDER_NAME .. "/autoload_" .. tostring(LocalPlayer.UserId) .. ".json"

	local function hasFileIO()
		return type(isfolder) == "function"
			and type(makefolder) == "function"
			and type(isfile) == "function"
			and type(readfile) == "function"
			and type(writefile) == "function"
	end

	local function sanitizeSlotName(raw)
		local cleaned = string.match(safeToString(raw, ""), "^%s*(.-)%s*$") or ""
		cleaned = string.gsub(cleaned, "[^%w_%-]", "_")
		if cleaned == "" then cleaned = "default" end
		return string.sub(cleaned, 1, 24)
	end

	local function slotFilePath(slotName)
		return FOLDER_NAME .. "/slot_" .. tostring(LocalPlayer.UserId) .. "_" .. sanitizeSlotName(slotName) .. ".json"
	end

	local function ensureFolder()
		if not hasFileIO() then return false end
		local ok = pcall(function()
			if not isfolder(FOLDER_NAME) then
				makefolder(FOLDER_NAME)
			end
		end)
		return ok
	end

	local function collectSnapshot()
		return {
			PlayerESP          = FeatureState.PlayerESP == true,
			KillerOutline      = FeatureState.KillerOutline == true,
			AutoParry          = FeatureState.AutoParry == true,
			Tracker            = FeatureState.Tracker == true,
			AntiAFK            = FeatureState.AntiAFK == true,
			AntiLag            = FeatureState.AntiLag == true,
			BoostFPS           = FeatureState.BoostFPS == true,
			PingBooster        = FeatureState.PingBooster == true,
			Fullbright         = FeatureState.Fullbright == true,
			HDMode             = FeatureState.HDMode == true,
			TofFreeEnable      = FeatureState.TofFreeEnable == true,
			TofFreeFov         = safeClamp(FeatureState.TofFreeFov, 15, 180),
			TofFreeZigZag      = FeatureState.TofFreeZigZag == true,
			TofFreeShowCircle  = FeatureState.TofFreeShowCircle == true,
			TofFreeShowLaser   = FeatureState.TofFreeShowLaser == true,
			TofVipEnable       = FeatureState.TofVipEnable == true,
			TofVipCamLock      = FeatureState.TofVipCamLock == true,
			TofVipRange        = safeClamp(FeatureState.TofVipRange, 50, 2000),
			TofVipFov          = safeClamp(FeatureState.TofVipFov, 15, 180),
			TofVipIgnoreFovV2 = FeatureState.TofVipIgnoreFov == true,
			TofVipLeadScale    = safeClamp(FeatureState.TofVipLeadScale, 30, 300),
			TofVipLineSmooth   = safeClamp(FeatureState.TofVipLineSmooth, 0, 100),
			TofVipZigZag       = FeatureState.TofVipZigZag == true,
			TofVipLaser        = FeatureState.TofVipLaser == true,
			TofVipLaserOnlyAim = FeatureState.TofVipLaserOnlyAim == true,
			TofVipLaserLen     = safeClamp(FeatureState.TofVipLaserLen, 50, 1200),
			TofVipLaserThick   = safeClamp(FeatureState.TofVipLaserThick, 5, 60),
			TofVipTargetBox    = FeatureState.TofVipTargetBox == true,
			TofVipHitText      = FeatureState.TofVipHitText == true,
			TofVipBulletSpeed = safeClamp(FeatureState.TofVipBulletSpeed, 200, 3000),
			TofVipPingComp = safeClamp(FeatureState.TofVipPingComp, 0, 200),
			TofVipDropComp = safeClamp(FeatureState.TofVipDropComp, 0, 200),
			ParryVipOffset = safeClamp(tonumber(FeatureState.ParryVipOffset) or 0, -80, 80),
			VaultEnabled = FeatureState.VaultEnabled == true,
			VaultMode = (FeatureState.VaultMode == "Always") and "Always" or "Fast",
			VaultUnlimited = FeatureState.VaultUnlimited == true,
			ButcherFreeEnabled = FeatureState.ButcherFreeEnabled == true,
			ButcherVipEnabled = FeatureState.ButcherVipEnabled == true,
			ButcherPrediction = FeatureState.ButcherPrediction ~= false,
			ButcherPredMult = safeClamp(tonumber(FeatureState.ButcherPredMult) or 1, 0, 3),
			ButcherRange = safeClamp(tonumber(FeatureState.ButcherRange) or 50, 10, 200),
			ButcherSpeed = safeClamp(tonumber(FeatureState.ButcherSpeed) or 140, 50, 300),
			ButcherAimHeight = safeClamp(tonumber(FeatureState.ButcherAimHeight) or 0.5, -2, 3),
			ButcherLowHp = FeatureState.ButcherLowHp == true,
			ButcherAimHead = FeatureState.ButcherAimHead == true,
			VeilFreeEnabled = FeatureState.VeilFreeEnabled == true,
			VeilVipEnabled = FeatureState.VeilVipEnabled == true,
			VeilVipPredict = FeatureState.VeilVipPredict ~= false,
			VeilVipZig = FeatureState.VeilVipZig ~= false,
			VeilVipRange = safeClamp(tonumber(FeatureState.VeilVipRange) or 500, 30, 800),
			VeilVipFov = safeClamp(tonumber(FeatureState.VeilVipFov) or 230, 100, 420),
			VeilVipSpeed = safeClamp(tonumber(FeatureState.VeilVipSpeed) or 280, 60, 400),
			VeilVipDrop = safeClamp(tonumber(FeatureState.VeilVipDrop) or 0.5, 0, 1),
			VeilVipMarker = FeatureState.VeilVipMarker ~= false,
			VeilVipLine = FeatureState.VeilVipLine ~= false,
			CamDBD = FeatureState.CamDBD == true,
			CamDBDSide = FeatureState.CamDBDSide or 1,
			CamDBDSideOffset = FeatureState.CamDBDSideOffset or 2.6,
			CamDBDHeight = FeatureState.CamDBDHeight or 1.2,
			CamDBDZoom = FeatureState.CamDBDZoom or 9,
			CamDBDFov = FeatureState.CamDBDFov or 75,
			CamDBDLean = FeatureState.CamDBDLean or 0.35,
			CamDBDFreeCursor = FeatureState.CamDBDFreeCursor == true,
			SkipLoading = FeatureState.SkipLoading == true,
			TrapSkill = FeatureState.TrapSkill == true,
			TrapSkillMode = (FeatureState.TrapSkillMode == "Instant") and "Instant" or "Legit",
			GenSkill = FeatureState.GenSkill == true,
			GenSkillMode = FeatureState.GenSkillMode or "Normal",
			GenSkillSpeed = safeClamp(tonumber(FeatureState.GenSkillSpeed) or 1, 1, 3),
			ParryFreeEnable = FeatureState.ParryFreeEnable == true,
			ParryFreeRange = safeClamp(tonumber(FeatureState.ParryFreeRange) or 14, 5, 35),
			ParryFreeFace = safeClamp(tonumber(FeatureState.ParryFreeFace) or 8, 0, 10),
			ParryFreeFaceOn = FeatureState.ParryFreeFaceOn == true,
			ParryFreeAggr = safeClamp(tonumber(FeatureState.ParryFreeAggr) or 0, 0, 100),
			ParryFreeRing = FeatureState.ParryFreeRing == true,
			ParryVipEnable = FeatureState.ParryVipEnable == true,
			ParryVipRange = safeClamp(tonumber(FeatureState.ParryVipRange) or 16, 8, 45),
			ParryVipDelayMs = safeClamp(tonumber(FeatureState.ParryVipDelayMs) or 0, 0, 350),
			ParryVipExtend = safeClamp(tonumber(FeatureState.ParryVipExtend) or 6, 0, 25),
			ParryVipFace = safeClamp(tonumber(FeatureState.ParryVipFace) or 9, 0, 10),
			ParryVipPingComp = safeClamp(tonumber(FeatureState.ParryVipPingComp) or 75, 0, 200),
			ParryVipRing = FeatureState.ParryVipRing == true,
			ParryVipWarn = FeatureState.ParryVipWarn ~= false,
			ParryVipAntiFake = FeatureState.ParryVipAntiFake ~= false,
			ParryVipAntiMiss = FeatureState.ParryVipAntiMiss ~= false,
			ParryVipPing = FeatureState.ParryVipPing ~= false,
			ParryVipHighPing = FeatureState.ParryVipHighPing == true,
			ParryVipNewAnim = FeatureState.ParryVipNewAnim == true,
			ParryVipAggr = FeatureState.ParryVipAggr == true,
			CP_Free_Enabled = (CounterParryFree and CounterParryFree.Enabled == true),
			CP_Free_ShowInd = (CounterParryFree and CounterParryFree.ShowIndicator ~= false),
			CP_Free_AutoFace = (CounterParryFree and CounterParryFree.AutoFace == true),
			CP_Free_OnlyAttack = (CounterParryFree and CounterParryFree.OnlyWhenAttacking == true),
			CP_Free_Range = (CounterParryFree and CounterParryFree.Range) or 22,
			CP_VIP_Enabled = (CounterParryVIP and CounterParryVIP.Enabled == true),
			CP_VIP_ShowInd = (CounterParryVIP and CounterParryVIP.ShowIndicator ~= false),
			CP_VIP_AutoFace = (CounterParryVIP and CounterParryVIP.AutoFace ~= false),
			CP_VIP_OnlyAttack = (CounterParryVIP and CounterParryVIP.OnlyWhenAttacking == true),
			CP_VIP_Ring = (CounterParryVIP and CounterParryVIP.ShowRangeRing == true),
			CP_VIP_Glow = (CounterParryVIP and CounterParryVIP.GlowEnabled ~= false),
			CP_VIP_Range = (CounterParryVIP and CounterParryVIP.Range) or 24,
			CP_VIP_FaceSmooth = math.floor(((CounterParryVIP and CounterParryVIP.FaceSmoothing) or 0.18) * 10 + 0.5),
			CP_VIP_Pulse = math.floor(((CounterParryVIP and CounterParryVIP.PulseSpeed) or 1.6) * 10 + 0.5),
			MW_V2 = (HanxMoonwalk and HanxMoonwalk.V2 and HanxMoonwalk.V2.On == true),
			MW_V2_Float = (HanxMoonwalk and HanxMoonwalk.V2 and HanxMoonwalk.V2.Float ~= nil),
			MW_V1 = (HanxMoonwalk and HanxMoonwalk.V1 and HanxMoonwalk.V1.On == true),
			MW_V1_Float = (HanxMoonwalk and HanxMoonwalk.V1 and HanxMoonwalk.V1.Float ~= nil),
			MW_V1_Spam = (HanxMoonwalk and HanxMoonwalk.V1 and HanxMoonwalk.V1.Spam) or 35,
			MW_V1_Intensity = (HanxMoonwalk and HanxMoonwalk.V1 and HanxMoonwalk.V1.Intensity) or 30,
		}
	end

	local function readSlotData(slotName)
		local name = sanitizeSlotName(slotName)
		if hasFileIO() and ensureFolder() then
			local path = slotFilePath(name)
			local ok, raw = pcall(function()
				if isfile(path) then return readfile(path) end
				return nil
			end)
			if ok and type(raw) == "string" and #raw > 0 then
				local decOk, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
				if decOk and type(decoded) == "table" then
					SharedEnv.HanxHubV4_ConfigSlots[name] = decoded
					return decoded
				end
			end
		end
		local mem = SharedEnv.HanxHubV4_ConfigSlots[name]
		return type(mem) == "table" and mem or nil
	end

	function ConfigManager.ListSlots()
		local seen = { ["default"] = true, ["survivor"] = true, ["killer"] = true }
		local list = { "default", "survivor", "killer" }
		for k in pairs(SharedEnv.HanxHubV4_ConfigSlots) do
			local clean = sanitizeSlotName(k)
			if not seen[clean] then
				seen[clean] = true
				table.insert(list, clean)
			end
		end
		if hasFileIO() and type(listfiles) == "function" then
			pcall(function()
				if isfolder(FOLDER_NAME) then
					local prefix = "slot_" .. tostring(LocalPlayer.UserId) .. "_"
					for _, filePath in ipairs(listfiles(FOLDER_NAME)) do
						local baseName = string.match(safeToString(filePath, ""), "([^/\\]+)%.json$")
						if baseName and string.sub(baseName, 1, #prefix) == prefix then
							local slot = sanitizeSlotName(string.sub(baseName, #prefix + 1))
							if not seen[slot] then
								seen[slot] = true
								table.insert(list, slot)
							end
						end
					end
				end
			end)
		end
		return list
	end

	function ConfigManager.SaveSlot(slotName)
		local name = sanitizeSlotName(slotName)
		local snap = collectSnapshot()
		SharedEnv.HanxHubV4_ConfigSlots[name] = snap
		FeatureState.ActiveSlotName = name

		if hasFileIO() and ensureFolder() then
			local ok = pcall(function()
				writefile(slotFilePath(name), HttpService:JSONEncode(snap))
			end)
			if ok then
				return true, "Saved slot '" .. name .. "' (file)"
			end
		end
		return true, "Saved slot '" .. name .. "' (session)"
	end

	function ConfigManager.ApplySnapshot(data)
		if type(data) ~= "table" then return false end
		local vip = isVipUnlocked()
		-- Beri jeda kecil tiap 10 fitur supaya load/auto load tidak bikin lag spike.
		local __rawInvoke = invokeCallback
		local __count = 0
		local function invokeCallback(k, v)
			__rawInvoke(k, v)
			__count += 1
			if __count % 10 == 0 then task.wait() end
		end

		FeatureState.PlayerESP          = (data.PlayerESP == true)
		FeatureState.AntiAFK            = (data.AntiAFK == true)
		FeatureState.AntiLag            = (data.AntiLag == true)
		FeatureState.BoostFPS           = (data.BoostFPS == true)
		FeatureState.PingBooster        = (data.PingBooster == true)
		FeatureState.Fullbright         = (data.Fullbright == true)
		FeatureState.HDMode             = vip and (data.HDMode == true) or false
		FeatureState.KillerOutline      = vip and (data.KillerOutline == true) or false
		FeatureState.AutoParry          = vip and (data.AutoParry == true) or false
		FeatureState.Tracker            = vip and (data.Tracker == true) or false
		FeatureState.TofFreeEnable      = (data.TofFreeEnable == true)
		FeatureState.TofFreeFov         = safeClamp(data.TofFreeFov, 15, 180)
		FeatureState.TofFreeZigZag      = (data.TofFreeZigZag == true)
		FeatureState.TofFreeShowCircle  = (data.TofFreeShowCircle == true)
		FeatureState.TofFreeShowLaser   = (data.TofFreeShowLaser == true)
		FeatureState.TofVipEnable       = vip and (data.TofVipEnable == true) or false
		FeatureState.TofVipCamLock      = (data.TofVipCamLock == true)
		FeatureState.TofVipRange        = safeClamp(data.TofVipRange or 450, 50, 2000)
		FeatureState.TofVipFov          = safeClamp(data.TofVipFov or 180, 15, 180)
		FeatureState.TofVipIgnoreFov = (data.TofVipIgnoreFovV2 == true)
		FeatureState.TofVipLeadScale    = safeClamp(data.TofVipLeadScale or 100, 30, 300)
		FeatureState.TofVipLineSmooth   = safeClamp(data.TofVipLineSmooth or 70, 0, 100)
		FeatureState.TofVipZigZag       = (data.TofVipZigZag == true)
		FeatureState.TofVipLaser        = (data.TofVipLaser == true)
		FeatureState.TofVipLaserOnlyAim = (data.TofVipLaserOnlyAim == true)
		FeatureState.TofVipLaserLen     = safeClamp(data.TofVipLaserLen or 550, 50, 1200)
		FeatureState.TofVipLaserThick   = safeClamp(data.TofVipLaserThick or 16, 5, 60)
		FeatureState.TofVipTargetBox    = (data.TofVipTargetBox == true)
		FeatureState.TofVipHitText      = (data.TofVipHitText == true)
		FeatureState.TofVipBulletSpeed = safeClamp(data.TofVipBulletSpeed or 800, 200, 3000)
		FeatureState.TofVipPingComp = safeClamp(data.TofVipPingComp or 60, 0, 200)
		FeatureState.TofVipDropComp = safeClamp(data.TofVipDropComp or 100, 0, 200)
		FeatureState.ParryVipOffset = safeClamp(tonumber(data.ParryVipOffset) or 0, -80, 80)
		FeatureState.VaultEnabled = (data.VaultEnabled == true)
		FeatureState.VaultMode = (data.VaultMode == "Always") and "Always" or "Fast"
		FeatureState.VaultUnlimited = (data.VaultUnlimited == true)
		FeatureState.ButcherFreeEnabled = (data.ButcherFreeEnabled == true)
		FeatureState.ButcherVipEnabled = vip and (data.ButcherVipEnabled == true) or false
		FeatureState.ButcherPrediction = (data.ButcherPrediction ~= false)
		FeatureState.ButcherPredMult = safeClamp(tonumber(data.ButcherPredMult) or 1, 0, 3)
		FeatureState.ButcherRange = safeClamp(tonumber(data.ButcherRange) or 50, 10, 200)
		FeatureState.ButcherSpeed = safeClamp(tonumber(data.ButcherSpeed) or 140, 50, 300)
		FeatureState.ButcherAimHeight = safeClamp(tonumber(data.ButcherAimHeight) or 0.5, -2, 3)
		FeatureState.ButcherLowHp = (data.ButcherLowHp == true)
		FeatureState.ButcherAimHead = vip and (data.ButcherAimHead == true) or false
		FeatureState.VeilFreeEnabled = (data.VeilFreeEnabled == true)
		FeatureState.VeilVipEnabled = vip and (data.VeilVipEnabled == true) or false
		FeatureState.VeilVipPredict = (data.VeilVipPredict ~= false)
		FeatureState.VeilVipZig = (data.VeilVipZig ~= false)
		FeatureState.VeilVipRange = safeClamp(tonumber(data.VeilVipRange) or 500, 30, 800)
		FeatureState.VeilVipFov = safeClamp(tonumber(data.VeilVipFov) or 230, 100, 420)
		FeatureState.VeilVipSpeed = safeClamp(tonumber(data.VeilVipSpeed) or 280, 60, 400)
		FeatureState.VeilVipDrop = safeClamp(tonumber(data.VeilVipDrop) or 0.5, 0, 1)
		FeatureState.VeilVipMarker = (data.VeilVipMarker ~= false)
		FeatureState.VeilVipLine = (data.VeilVipLine ~= false)
		FeatureState.CamDBD = (data.CamDBD == true)
		FeatureState.CamDBDSide = tonumber(data.CamDBDSide) or 1
		FeatureState.CamDBDSideOffset = tonumber(data.CamDBDSideOffset) or 2.6
		FeatureState.CamDBDHeight = tonumber(data.CamDBDHeight) or 1.2
		FeatureState.CamDBDZoom = tonumber(data.CamDBDZoom) or 9
		FeatureState.CamDBDFov = tonumber(data.CamDBDFov) or 75
		FeatureState.CamDBDLean = tonumber(data.CamDBDLean) or 0.35
		FeatureState.CamDBDFreeCursor = (data.CamDBDFreeCursor == true)
		FeatureState.SkipLoading = (data.SkipLoading == true)
		FeatureState.TrapSkill = (data.TrapSkill == true)
		FeatureState.TrapSkillMode = (data.TrapSkillMode == "Instant") and "Instant" or "Legit"
		FeatureState.GenSkill = (data.GenSkill == true)
		FeatureState.GenSkillMode = data.GenSkillMode or "Normal"
		FeatureState.GenSkillSpeed = safeClamp(tonumber(data.GenSkillSpeed) or 1, 1, 3)
		FeatureState.ParryFreeEnable = (data.ParryFreeEnable == true)
		FeatureState.ParryFreeRange = safeClamp(tonumber(data.ParryFreeRange) or 14, 5, 35)
		FeatureState.ParryFreeFace = safeClamp(tonumber(data.ParryFreeFace) or 8, 0, 10)
		FeatureState.ParryFreeFaceOn = (data.ParryFreeFaceOn == true)
		FeatureState.ParryFreeAggr = safeClamp(tonumber(data.ParryFreeAggr) or 0, 0, 100)
		FeatureState.ParryFreeRing = (data.ParryFreeRing == true)
		FeatureState.ParryVipEnable = vip and (data.ParryVipEnable == true) or false
		FeatureState.ParryVipRange = safeClamp(tonumber(data.ParryVipRange) or 16, 8, 45)
		FeatureState.ParryVipDelayMs = safeClamp(tonumber(data.ParryVipDelayMs) or 0, 0, 350)
		FeatureState.ParryVipExtend = safeClamp(tonumber(data.ParryVipExtend) or 6, 0, 25)
		FeatureState.ParryVipFace = safeClamp(tonumber(data.ParryVipFace) or 9, 0, 10)
		FeatureState.ParryVipPingComp = safeClamp(tonumber(data.ParryVipPingComp) or 75, 0, 200)
		FeatureState.ParryVipRing = (data.ParryVipRing == true)
		FeatureState.ParryVipWarn = (data.ParryVipWarn ~= false)
		FeatureState.ParryVipAntiFake = (data.ParryVipAntiFake ~= false)
		FeatureState.ParryVipAntiMiss = (data.ParryVipAntiMiss ~= false)
		FeatureState.ParryVipPing = (data.ParryVipPing ~= false)
		FeatureState.ParryVipHighPing = (data.ParryVipHighPing == true)
		FeatureState.ParryVipNewAnim = (data.ParryVipNewAnim == true)
		FeatureState.ParryVipAggr = (data.ParryVipAggr == true)

		invokeCallback("Visuals / ESP", FeatureState.PlayerESP)
		invokeCallback("Visuals / KillerOutline", FeatureState.KillerOutline)
		invokeCallback("Killer / AutoParry", FeatureState.AutoParry)
		invokeCallback("Killer / Tracker", FeatureState.Tracker)
		invokeCallback("Misc / AntiAFK", FeatureState.AntiAFK)
		invokeCallback("Misc / AntiLag", FeatureState.AntiLag)
		invokeCallback("Misc / BoostFPS", FeatureState.BoostFPS)
		invokeCallback("Misc / PingBooster", FeatureState.PingBooster)
		invokeCallback("Misc / Fullbright", FeatureState.Fullbright)
		invokeCallback("Misc / HDMode", FeatureState.HDMode)
		invokeCallback("TOF / FreeFOV", FeatureState.TofFreeFov)
		invokeCallback("TOF / FreeZigZag", FeatureState.TofFreeZigZag)
		invokeCallback("TOF / FreeShowCircle", FeatureState.TofFreeShowCircle)
		invokeCallback("TOF / FreeShowLaser", FeatureState.TofFreeShowLaser)
		invokeCallback("TOF / FreeEnable", FeatureState.TofFreeEnable)
		invokeCallback("TOF / VipCamLock", FeatureState.TofVipCamLock)
		invokeCallback("TOF / VipRange", FeatureState.TofVipRange)
		invokeCallback("TOF / VipFov", FeatureState.TofVipFov)
		invokeCallback("TOF / VipIgnoreFov", FeatureState.TofVipIgnoreFov)
		invokeCallback("TOF / VipLeadScale", FeatureState.TofVipLeadScale)
		invokeCallback("TOF / VipLineSmooth", FeatureState.TofVipLineSmooth)
		invokeCallback("TOF / VipZigZag", FeatureState.TofVipZigZag)
		invokeCallback("TOF / VipShowLaser", FeatureState.TofVipLaser)
		invokeCallback("TOF / VipLaserOnlyAim", FeatureState.TofVipLaserOnlyAim)
		invokeCallback("TOF / VipLaserLen", FeatureState.TofVipLaserLen)
		invokeCallback("TOF / VipLaserThick", FeatureState.TofVipLaserThick)
		invokeCallback("TOF / VipTargetBox", FeatureState.TofVipTargetBox)
		invokeCallback("TOF / VipHitText", FeatureState.TofVipHitText)
		invokeCallback("TOF / VipBulletSpeed", FeatureState.TofVipBulletSpeed)
		invokeCallback("TOF / VipPingComp", FeatureState.TofVipPingComp)
		invokeCallback("TOF / VipDropComp", FeatureState.TofVipDropComp)
		invokeCallback("TOF / VipEnable", FeatureState.TofVipEnable)
		invokeCallback("Parry / VipOffset", FeatureState.ParryVipOffset)
		invokeCallback("Parry / FreeEnable", FeatureState.ParryFreeEnable)
		invokeCallback("Parry / FreeRange", FeatureState.ParryFreeRange)
		invokeCallback("Parry / FreeFace", FeatureState.ParryFreeFace)
		invokeCallback("Parry / FreeFaceOn", FeatureState.ParryFreeFaceOn)
		invokeCallback("Parry / FreeAggr", FeatureState.ParryFreeAggr)
		invokeCallback("Parry / FreeRing", FeatureState.ParryFreeRing)
		invokeCallback("Parry / VipRange", FeatureState.ParryVipRange)
		invokeCallback("Parry / VipDelayMs", FeatureState.ParryVipDelayMs)
		invokeCallback("Parry / VipExtend", FeatureState.ParryVipExtend)
		invokeCallback("Parry / VipFace", FeatureState.ParryVipFace)
		invokeCallback("Parry / VipPingComp", FeatureState.ParryVipPingComp)
		invokeCallback("Parry / VipRing", FeatureState.ParryVipRing)
		invokeCallback("Parry / VipWarn", FeatureState.ParryVipWarn)
		invokeCallback("Parry / VipAntiFake", FeatureState.ParryVipAntiFake)
		invokeCallback("Parry / VipAntiMiss", FeatureState.ParryVipAntiMiss)
		invokeCallback("Parry / VipPing", FeatureState.ParryVipPing)
		invokeCallback("Parry / VipPingHigh", FeatureState.ParryVipHighPing)
		invokeCallback("Parry / VipNewAnim", FeatureState.ParryVipNewAnim)
		invokeCallback("Parry / VipAggr", FeatureState.ParryVipAggr)
		invokeCallback("Parry / VipEnable", FeatureState.ParryVipEnable)
		invokeCallback("Misc / CamDBD", FeatureState.CamDBD)
		invokeCallback("Misc / CamDBDSide", FeatureState.CamDBDSide)
		invokeCallback("Misc / CamDBDSideOffset", FeatureState.CamDBDSideOffset)
		invokeCallback("Misc / CamDBDHeight", FeatureState.CamDBDHeight)
		invokeCallback("Misc / CamDBDZoom", FeatureState.CamDBDZoom)
		invokeCallback("Misc / CamDBDFov", FeatureState.CamDBDFov)
		invokeCallback("Misc / CamDBDLean", FeatureState.CamDBDLean)
		invokeCallback("Misc / CamDBDFreeCursor", FeatureState.CamDBDFreeCursor)
		invokeCallback("Misc / SkipLoading", FeatureState.SkipLoading)
		invokeCallback("Survivor / GenSkillSpeed", FeatureState.GenSkillSpeed)
		if FeatureState.GenSkillMode == "Instant" and vip then
			invokeCallback("Survivor / GenInstant", true)
		elseif FeatureState.GenSkillMode == "Perfect" then
			invokeCallback("Survivor / GenPerfect", true)
		else
			invokeCallback("Survivor / GenNormal", true)
		end
		invokeCallback("Survivor / GenSkill", FeatureState.GenSkill)
		if FeatureState.TrapSkillMode == "Instant" then
			invokeCallback("Survivor / TrapInstant", true)
		else
			invokeCallback("Survivor / TrapInstant", false)
		end
		invokeCallback("Survivor / TrapSkill", FeatureState.TrapSkill)
		invokeCallback("Killer / CP_Free_ShowInd", data.CP_Free_ShowInd ~= false)
		invokeCallback("Killer / CP_Free_AutoFace", data.CP_Free_AutoFace == true)
		invokeCallback("Killer / CP_Free_OnlyAttack", data.CP_Free_OnlyAttack == true)
		invokeCallback("Killer / CP_Free_Range", tonumber(data.CP_Free_Range) or 22)
		invokeCallback("Killer / CounterParryFree", data.CP_Free_Enabled == true)
		invokeCallback("Killer / CP_VIP_ShowInd", data.CP_VIP_ShowInd ~= false)
		invokeCallback("Killer / CP_VIP_AutoFace", data.CP_VIP_AutoFace ~= false)
		invokeCallback("Killer / CP_VIP_OnlyAttack", data.CP_VIP_OnlyAttack == true)
		invokeCallback("Killer / CP_VIP_Ring", data.CP_VIP_Ring == true)
		invokeCallback("Killer / CP_VIP_Glow", data.CP_VIP_Glow ~= false)
		invokeCallback("Killer / CP_VIP_Range", tonumber(data.CP_VIP_Range) or 24)
		invokeCallback("Killer / CP_VIP_FaceSmooth", tonumber(data.CP_VIP_FaceSmooth) or 2)
		invokeCallback("Killer / CP_VIP_Pulse", tonumber(data.CP_VIP_Pulse) or 16)
		invokeCallback("Killer / CounterParryVIP", vip and data.CP_VIP_Enabled == true)
		invokeCallback("Survivor / MW2_Float", data.MW_V2_Float == true)
		invokeCallback("Survivor / MoonwalkV2", data.MW_V2 == true)
		invokeCallback("Survivor / MW1_Float", data.MW_V1_Float == true)
		invokeCallback("Survivor / MW1_Spam", tonumber(data.MW_V1_Spam) or 35)
		invokeCallback("Survivor / MW1_Intensity", tonumber(data.MW_V1_Intensity) or 30)
		invokeCallback("Survivor / MoonwalkV1", data.MW_V1 == true)
		invokeCallback("Survivor / VaultModeAlways", FeatureState.VaultMode == "Always")
		invokeCallback("Survivor / VaultFast", FeatureState.VaultEnabled)
		invokeCallback("Survivor / VaultUnlimited", FeatureState.VaultUnlimited)
		invokeCallback("Killer / ButcherFree", FeatureState.ButcherFreeEnabled)
		invokeCallback("Killer / ButcherVip", FeatureState.ButcherVipEnabled)
		invokeCallback("Killer / ButcherPredict", FeatureState.ButcherPrediction)
		invokeCallback("Killer / ButcherPredMult", FeatureState.ButcherPredMult)
		invokeCallback("Killer / ButcherRange", FeatureState.ButcherRange)
		invokeCallback("Killer / ButcherSpeed", FeatureState.ButcherSpeed)
		invokeCallback("Killer / ButcherAimH", FeatureState.ButcherAimHeight)
		invokeCallback("Killer / ButcherLowHp", FeatureState.ButcherLowHp)
		invokeCallback("Killer / ButcherAimHead", FeatureState.ButcherAimHead)
		invokeCallback("Killer / VeilFree", FeatureState.VeilFreeEnabled)
		invokeCallback("Killer / VeilVip", FeatureState.VeilVipEnabled)
		invokeCallback("Killer / VeilPredict", FeatureState.VeilVipPredict)
		invokeCallback("Killer / VeilZig", FeatureState.VeilVipZig)
		invokeCallback("Killer / VeilRange", FeatureState.VeilVipRange)
		invokeCallback("Killer / VeilFov", FeatureState.VeilVipFov)
		invokeCallback("Killer / VeilSpeed", FeatureState.VeilVipSpeed)
		invokeCallback("Killer / VeilDrop", math.floor((tonumber(FeatureState.VeilVipDrop) or 0.5) * 10 + 0.5))
		invokeCallback("Killer / VeilMarker", FeatureState.VeilVipMarker)
		invokeCallback("Killer / VeilLine", FeatureState.VeilVipLine)
		
		return true
	end

	function ConfigManager.LoadSlot(slotName)
		local name = sanitizeSlotName(slotName)
		local data = readSlotData(name)
		if not data then
			return false, "Slot '" .. name .. "' not found"
		end
		FeatureState.ActiveSlotName = name
		ConfigManager.ApplySnapshot(data)
		return true, "Loaded slot '" .. name .. "'"
	end

	function ConfigManager.SetAutoLoad(enabled, slotName)
		local name = sanitizeSlotName(slotName or FeatureState.AutoLoadSlotName or FeatureState.ActiveSlotName or "default")
		FeatureState.AutoLoadEnabled = (enabled == true)
		FeatureState.AutoLoadSlotName = name
		SharedEnv.HanxHubV4_AutoLoadSlot = {
			enabled = FeatureState.AutoLoadEnabled,
			slot = name,
		}
		if hasFileIO() and ensureFolder() then
			pcall(function()
				writefile(AUTO_FILE, HttpService:JSONEncode(SharedEnv.HanxHubV4_AutoLoadSlot))
			end)
		end
		if FeatureState.AutoLoadEnabled then
			return true, "Auto Load ON • Slot '" .. name .. "'"
		end
		return true, "Auto Load OFF"
	end

	function ConfigManager.ReadAutoLoadState()
		if hasFileIO() and ensureFolder() then
			local ok, raw = pcall(function()
				if isfile(AUTO_FILE) then return readfile(AUTO_FILE) end
				return nil
			end)
			if ok and type(raw) == "string" and #raw > 0 then
				local decOk, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
				if decOk and type(decoded) == "table" then
					FeatureState.AutoLoadEnabled = (decoded.enabled == true)
					FeatureState.AutoLoadSlotName = sanitizeSlotName(decoded.slot or "default")
					return FeatureState.AutoLoadEnabled, FeatureState.AutoLoadSlotName
				end
			end
		end
		local mem = SharedEnv.HanxHubV4_AutoLoadSlot
		if type(mem) == "table" then
			FeatureState.AutoLoadEnabled = (mem.enabled == true)
			FeatureState.AutoLoadSlotName = sanitizeSlotName(mem.slot or "default")
		end
		return FeatureState.AutoLoadEnabled, FeatureState.AutoLoadSlotName
	end
end

local function httpRequestJson(url, payloadTable)
	local reqFn = (type(request) == "function" and request)
		or (type(http_request) == "function" and http_request)
		or (type(http) == "table" and type(http.request) == "function" and http.request)
		or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
	if not reqFn then return false, nil end
	local ok, res = pcall(function()
		return reqFn({
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(payloadTable or {}),
		})
	end)
	if not ok or not res then return false, nil end
	if type(res.Body) ~= "string" then res = { Body = res.body } end
	if type(res.Body) ~= "string" then return false, nil end
	local decOk, decoded = pcall(function() return HttpService:JSONDecode(res.Body) end)
	if decOk and type(decoded) == "table" then
		if type(decoded.data) == "table" then
			for k, v in pairs(decoded.data) do
				if decoded[k] == nil then decoded[k] = v end
			end
		end
		return true, decoded
	end
	local lower = string.lower(res.Body)
	if string.find(lower, "\"valid\":true", 1, true) or string.find(lower, "\"active\":true", 1, true) then
		return true, { valid = true }
	end
	return false, nil
end

local function supabaseRpc(fnName, bodyTable)
	local reqFn = (type(request) == "function" and request)
		or (type(http_request) == "function" and http_request)
		or (type(http) == "table" and type(http.request) == "function" and http.request)
		or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
	if not reqFn then return false, nil end
	local SUPABASE_URL = "https://ufirwkocznxrstcezbug.supabase.co"
	local SUPABASE_ANON = "sb_publishable_vaXrn6g08VoMLSLzZwl2SA_H4zOtT19"
	local ok, res = pcall(function()
		return reqFn({
			Url = SUPABASE_URL .. "/rest/v1/rpc/" .. fnName,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
				["apikey"] = SUPABASE_ANON,
				["Authorization"] = "Bearer " .. SUPABASE_ANON,
			},
			Body = HttpService:JSONEncode(bodyTable or {}),
		})
	end)
	if not ok or not res then return false, nil end
	if type(res.Body) ~= "string" then res = { Body = res.body } end
	if type(res.Body) ~= "string" then return false, nil end
	local decOk, decoded = pcall(function() return HttpService:JSONDecode(res.Body) end)
	if decOk and type(decoded) == "table" then return true, decoded end
	return false, nil
end

local function extractExpiryClock(data)
	if type(data) ~= "table" then return nil end
	if data.expired == true or string.lower(safeToString(data.status, "")) == "expired" then return -1 end
	local rem = tonumber(
		data.remainingSeconds or data.remaining_seconds or data.expiresIn
		or data.expires_in or data.secondsLeft or data.seconds_left
		or data.durationSeconds or data.duration_seconds
	)
	if rem then
		if rem <= 0 then return -1 end
		return os.clock() + rem
	end
	local exp = data.expiresAt or data.expires_at or data.expiredAt or data.expired_at
	if type(exp) == "string" then exp = tonumber(exp) or parseIsoToUnix(exp) end
	if type(exp) == "number" then
		if exp > 1e11 then
			local diffSec = (exp - (os.time() * 1000)) / 1000
			return diffSec > 0 and (os.clock() + diffSec) or -1
		elseif exp > 1e8 then
			local diffSec = exp - os.time()
			return diffSec > 0 and (os.clock() + diffSec) or -1
		elseif exp > 0 then
			return os.clock() + exp
		end
	end
	return nil
end

local function isPayloadVipSuccess(data)
	if type(data) ~= "table" then return false end
	if data.valid == true or data.active == true or data.success == true or data.vip == true then return true end
	local roleLower = string.lower(safeToString(data.role or data.plan or data.tier, ""))
	return roleLower == "vip" or roleLower == "premium"
end

--=====GUI LAYOUT & FLOATING DRAG FREE======----
local GUIRefs = {}
GUIRefs.ScreenGui = make("ScreenGui", {
	Name = "HANX_HUB_V4_MAIN",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	Enabled = false, -- baru ditampilkan setelah halaman pertama siap (anti freeze di HP kentang)
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, GUIParent)

GUIRefs.camera = workspace.CurrentCamera
GUIRefs.viewport = (GUIRefs.camera and GUIRefs.camera.ViewportSize) or Vector2.new(1280, 720)
GUIRefs.baseWidth, GUIRefs.baseHeight = 1040, 500
GUIRefs.screenMargin = 10
GUIRefs.floatTopSafeMargin = 62

local function computeSafeScale(vp)
	local isCompact = math.min(vp.X, vp.Y) <= 560
	local maxCap = isCompact and 0.68 or 0.82
	local minFloor = 0.28
	local availW = math.max(240, vp.X - GUIRefs.screenMargin * 2)
	local availH = math.max(180, vp.Y - GUIRefs.screenMargin * 2)
	local mobileFactor = isCompact and 0.85 or 1.0
	return safeClamp(math.min((availW / GUIRefs.baseWidth) * mobileFactor, (availH / GUIRefs.baseHeight) * mobileFactor, maxCap), minFloor, maxCap)
end

-- Hanya teks yang diperbesar di layar HP. Panel diperlebar ke 1040x500 agar judul fitur tidak terpotong.
local FONT_BOOST = (math.min(GUIRefs.viewport.X, GUIRefs.viewport.Y) <= 560) and 1.25 or 1
local function fsz(px)
	return math.floor((px * FONT_BOOST) + 0.5)
end

GUIRefs.UIScale = make("UIScale", { Scale = computeSafeScale(GUIRefs.viewport) }, nil)

GUIRefs.Root = make("Frame", {
	Name = "Root",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(GUIRefs.baseWidth, GUIRefs.baseHeight),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, GUIRefs.ScreenGui)
GUIRefs.UIScale.Parent = GUIRefs.Root

local function lockRootInsideScreen()
	if not GUIRefs.Root or not GUIRefs.Root.Parent then return end
	local cam = workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
	local sc = math.max(GUIRefs.UIScale.Scale or 1, 0.05)

	local maxAllowedScale = safeClamp(
		math.min(math.max(120, vp.X - GUIRefs.screenMargin * 2) / GUIRefs.baseWidth, math.max(120, vp.Y - GUIRefs.screenMargin * 2) / GUIRefs.baseHeight),
		0.24, 1.0
	)
	if sc > maxAllowedScale then
		GUIRefs.UIScale.Scale = maxAllowedScale
		sc = maxAllowedScale
	end

	local scaledW = GUIRefs.Root.Size.X.Offset * sc
	local scaledH = GUIRefs.Root.Size.Y.Offset * sc

	if scaledW > vp.X - GUIRefs.screenMargin * 2 then
		local newW = math.max(360, (vp.X - GUIRefs.screenMargin * 2) / sc)
		GUIRefs.Root.Size = UDim2.fromOffset(newW, GUIRefs.Root.Size.Y.Offset)
		scaledW = GUIRefs.Root.Size.X.Offset * sc
	end
	if scaledH > vp.Y - GUIRefs.screenMargin * 2 then
		local newH = math.max(260, (vp.Y - GUIRefs.screenMargin * 2) / sc)
		GUIRefs.Root.Size = UDim2.fromOffset(GUIRefs.Root.Size.X.Offset, newH)
		scaledH = GUIRefs.Root.Size.Y.Offset * sc
	end

	local halfW = scaledW * 0.5
	local halfH = scaledH * 0.5
	local minCenterX = GUIRefs.screenMargin + halfW
	local maxCenterX = math.max(minCenterX, vp.X - GUIRefs.screenMargin - halfW)
	local minCenterY = GUIRefs.screenMargin + halfH
	local maxCenterY = math.max(minCenterY, vp.Y - GUIRefs.screenMargin - halfH)

	local rawCenterX = (vp.X * GUIRefs.Root.Position.X.Scale) + (GUIRefs.Root.Position.X.Offset * sc)
	local rawCenterY = (vp.Y * GUIRefs.Root.Position.Y.Scale) + (GUIRefs.Root.Position.Y.Offset * sc)

	local lockedCenterX = safeClamp(rawCenterX, minCenterX, maxCenterX)
	local lockedCenterY = safeClamp(rawCenterY, minCenterY, maxCenterY)

	GUIRefs.Root.Position = UDim2.new(
		0.5, math.floor(((lockedCenterX - vp.X * 0.5) / sc) + 0.5),
		0.5, math.floor(((lockedCenterY - vp.Y * 0.5) / sc) + 0.5)
	)
end

GUIRefs.FloatButton = nil
local function lockFloatInsideScreen()
	if not GUIRefs.FloatButton or not GUIRefs.FloatButton.Parent then return end
	local cam = workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
	local w = GUIRefs.FloatButton.AbsoluteSize.X > 0 and GUIRefs.FloatButton.AbsoluteSize.X or GUIRefs.FloatButton.Size.X.Offset
	local h = GUIRefs.FloatButton.AbsoluteSize.Y > 0 and GUIRefs.FloatButton.AbsoluteSize.Y or GUIRefs.FloatButton.Size.Y.Offset

	local minX = GUIRefs.screenMargin
	local maxX = math.max(minX, vp.X - GUIRefs.screenMargin - w)
	local minY = GUIRefs.floatTopSafeMargin
	local maxY = math.max(minY, vp.Y - GUIRefs.screenMargin - h)

	local curX = GUIRefs.FloatButton.Position.X.Offset
	local curY = GUIRefs.FloatButton.Position.Y.Offset

	local clampedX = safeClamp(curX, minX, maxX)
	local clampedY = safeClamp(curY, minY, maxY)

	GUIRefs.FloatButton.AnchorPoint = Vector2.new(0, 0)
	GUIRefs.FloatButton.Position = UDim2.fromOffset(math.floor(clampedX + 0.5), math.floor(clampedY + 0.5))
end

if GUIRefs.camera then
	trackConn(GUIRefs.camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		GUIRefs.UIScale.Scale = computeSafeScale(GUIRefs.camera.ViewportSize)
		lockRootInsideScreen()
		lockFloatInsideScreen()
	end))
end

GUIRefs.sidebarWidth = 220
GUIRefs.panelGap = 14
GUIRefs.panelRadius = 22

local function attachStaticRoundedBg(parentFrame, tintAlpha, radius)
	local r = radius or GUIRefs.panelRadius
	local bgClip = make("Frame", {
		Name = "HanxRoundedBgClip",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 0,
	}, parentFrame)
	corner(bgClip, r)

	local bgImg = make("ImageLabel", {
		Name = "HanxStaticBg",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		Image = HANX_ASSETS.bg_id,
		ImageColor3 = Color3.fromRGB(185, 152, 245),
		ImageTransparency = HANX_ASSETS.bg_transparency,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 0,
	}, bgClip)
	corner(bgImg, r)

	local tint = make("Frame", {
		Name = "HanxStaticTint",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(10, 4, 22),
		BackgroundTransparency = tintAlpha or 0.62,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, bgClip)
	corner(tint, r)
end

local function createRoundedImage(parent, sizeOffset, posOffset, radius, imageId, scaleType, padInner)
	local holder = make("Frame", {
		Size = sizeOffset,
		Position = posOffset,
		BackgroundColor3 = Theme.Control,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, parent)
	corner(holder, radius or 14)
	stroke(holder, Theme.Stroke, 1, 0.35)

	local p = padInner or 0
	local img = make("ImageLabel", {
		Size = UDim2.new(1, -p * 2, 1, -p * 2),
		Position = UDim2.fromOffset(p, p),
		BackgroundTransparency = 1,
		Image = imageId or "",
		ScaleType = scaleType or Enum.ScaleType.Crop,
	}, holder)
	corner(img, math.max(4, (radius or 14) - p))
	return holder, img
end

-- ================= SIDEBAR KIRI =================
local Sidebar = make("Frame", {
	Name = "Sidebar",
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(0, GUIRefs.sidebarWidth, 1, 0),
	BackgroundColor3 = Theme.Sidebar,
	BackgroundTransparency = 0.24,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2,
}, GUIRefs.Root)
corner(Sidebar, GUIRefs.panelRadius)
GUIRefs.SidebarOutline = stroke(Sidebar, Theme.Stroke, 1.25, 0.32)
attachStaticRoundedBg(Sidebar, 0.62, GUIRefs.panelRadius)

GUIRefs.SidebarTop = make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 12),
	Size = UDim2.new(1, -24, 0, 46),
	ZIndex = 3,
}, Sidebar)

createRoundedImage(GUIRefs.SidebarTop, UDim2.fromOffset(42, 42), UDim2.fromOffset(0, 2), 12, HANX_ASSETS.logo_id, Enum.ScaleType.Crop, 2)

GUIRefs.TitleLabel = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(50, 2),
	Size = UDim2.new(1, -50, 0, 18),
	Text = "HANX HUB",
	TextColor3 = WHITE,
	TextSize = fsz(14),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
}, GUIRefs.SidebarTop)
GUIRefs.TitleGradient = Instance.new("UIGradient")
GUIRefs.TitleGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 178, 198)),
	ColorSequenceKeypoint.new(0.32, Color3.fromRGB(165, 178, 198)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.68, Color3.fromRGB(165, 178, 198)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 178, 198)),
})
GUIRefs.TitleGradient.Offset = Vector2.new(-0.6, 0)
GUIRefs.TitleGradient.Parent = GUIRefs.TitleLabel

make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(50, 21),
	Size = UDim2.new(1, -50, 0, 20),
	Text = "THANK YOU FOR USING HANX HUB",
	TextColor3 = Theme.Muted,
	TextSize = fsz(7.8),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextWrapped = true,
}, GUIRefs.SidebarTop)

GUIRefs.SearchBox = make("Frame", {
	Position = UDim2.fromOffset(12, 64),
	Size = UDim2.new(1, -24, 0, 32),
	BackgroundColor3 = Theme.Control,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	ZIndex = 3,
}, Sidebar)
corner(GUIRefs.SearchBox, 11)
GUIRefs.SearchStroke = stroke(GUIRefs.SearchBox, Theme.Stroke, 1, 0.42)
addIcon(GUIRefs.SearchBox, "search", 13, WHITE, UDim2.fromOffset(10, 9.5))

GUIRefs.SearchInput = make("TextBox", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(28, 0),
	Size = UDim2.new(1, -34, 1, 0),
	ClearTextOnFocus = false,
	PlaceholderText = "Search features...",
	PlaceholderColor3 = Theme.Muted,
	Text = "",
	TextColor3 = WHITE,
	TextSize = fsz(10.5),
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
}, GUIRefs.SearchBox)

trackConn(GUIRefs.SearchInput.Focused:Connect(function()
	tween(GUIRefs.SearchBox, { BackgroundColor3 = Theme.Hover, BackgroundTransparency = 0.18 }, 0.16)
	tween(GUIRefs.SearchStroke, { Color = WHITE, Transparency = 0.25 }, 0.16)
end))
trackConn(GUIRefs.SearchInput.FocusLost:Connect(function()
	tween(GUIRefs.SearchBox, { BackgroundColor3 = Theme.Control, BackgroundTransparency = 0.3 }, 0.2)
	tween(GUIRefs.SearchStroke, { Color = Theme.Stroke, Transparency = 0.42 }, 0.2)
end))

GUIRefs.NavScroll = make("ScrollingFrame", {
	Name = "Navigation",
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Position = UDim2.fromOffset(12, 114),
	Size = UDim2.new(1, -24, 1, -204),
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = Theme.Stroke,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ZIndex = 3,
}, Sidebar)
pad(GUIRefs.NavScroll, 0, 0, 4, 4)
listLayout(GUIRefs.NavScroll, Enum.FillDirection.Vertical, 10)

GUIRefs.ProfileCard = make("Frame", {
	Name = "ProfileCard",
	Position = UDim2.new(0, 12, 1, -80),
	Size = UDim2.new(1, -24, 0, 68),
	BackgroundColor3 = Theme.Section,
	BackgroundTransparency = 0.28,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 3,
}, Sidebar)
corner(GUIRefs.ProfileCard, 15)
GUIRefs.ProfileStroke = stroke(GUIRefs.ProfileCard, Color3.fromRGB(110, 170, 230), 1.2, 0.25)
GUIRefs.ProfileGlowGrads = {}
GUIRefs.ProfileGlowBars = {}
;(function()
	-- Garis cahaya yang muter mengelilingi kartu profil
	local glowColor = Color3.fromRGB(135, 210, 255)
	local function addGlowBar(name, size, position, vertical, index)
		local bar = make("Frame", {
			Name = name,
			Size = size,
			Position = position,
			BackgroundColor3 = glowColor,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, GUIRefs.ProfileCard)
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(glowColor)
		if vertical then g.Rotation = 90 end
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.7, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = bar
		GUIRefs.ProfileGlowGrads[index] = g
		GUIRefs.ProfileGlowBars[index] = bar
	end
	-- ujung tiap sisi masuk sedikit supaya tidak nembus sudut bulat kartu
	addGlowBar("GlowTop", UDim2.new(1, -16, 0, 2), UDim2.new(0, 8, 0, 0), false, 1)
	addGlowBar("GlowRight", UDim2.new(0, 2, 1, -16), UDim2.new(1, -2, 0, 8), true, 2)
	addGlowBar("GlowBottom", UDim2.new(1, -16, 0, 2), UDim2.new(0, 8, 1, -2), false, 3)
	addGlowBar("GlowLeft", UDim2.new(0, 2, 1, -16), UDim2.new(0, 0, 0, 8), true, 4)
	-- Ekor cahaya yang jalan terus mengelilingi kartu, nyambung dari sisi ke sisi
	GUIRefs.ProfileGlowUpdate = function(now, ringCol)
		local card = GUIRefs.ProfileCard
		if not card then return end
		local grads = GUIRefs.ProfileGlowGrads
		local bars = GUIRefs.ProfileGlowBars
		local bw = math.max(card.AbsoluteSize.X - 16, 1)
		local bh = math.max(card.AbsoluteSize.Y - 16, 1)
		local perim = 2 * (bw + bh)
		local trail = math.min(80, perim * 0.45)
		local head = (now * 90) % perim
		local starts = {0, bw, bw + bh, bw * 2 + bh}
		local lens = {bw, bh, bw, bh}
		for i = 1, 4 do
			local g = grads[i]
			local bar = bars[i]
			if g and bar then
				local b0, len = starts[i], lens[i]
				local b1 = b0 + len
				local pts = {{0, 1}, {1, 1}}
				for copy = 0, 1 do
					local hp = head + copy * perim
					local lo = math.max(b0, hp - trail)
					local hi = math.min(b1, hp)
					if hi > lo + 0.001 then
						local function toG(p)
							local q = (p - b0) / len
							if i > 2 then q = 1 - q end
							return math.clamp(q, 0, 1)
						end
						table.insert(pts, {toG(lo), math.clamp((hp - lo) / trail, 0, 1)})
						table.insert(pts, {toG(hi), math.clamp((hp - hi) / trail, 0, 1)})
					end
				end
				table.sort(pts, function(a, b) return a[1] < b[1] end)
				local keys = {}
				for k = 1, #pts do
					local t, v = pts[k][1], pts[k][2]
					if #keys > 0 and math.abs(t - keys[#keys][1]) < 0.001 then
						if v < keys[#keys][2] then keys[#keys][2] = v end
					else
						table.insert(keys, {t, v})
					end
				end
				local kp = {}
				for k = 1, #keys do
					table.insert(kp, NumberSequenceKeypoint.new(keys[k][1], keys[k][2]))
				end
				g.Transparency = NumberSequence.new(kp)
				g.Color = ColorSequence.new(ringCol)
				bar.BackgroundColor3 = ringCol
			end
		end
	end
end)()

local _, AvatarImg = createRoundedImage(GUIRefs.ProfileCard, UDim2.fromOffset(34, 34), UDim2.fromOffset(9, 7), 11, HANX_ASSETS.logo_id, Enum.ScaleType.Crop, 0)
pcall(function()
	local image = Players:GetUserThumbnailAsync(
		LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100
	)
	if image then AvatarImg.Image = image end
end)

GUIRefs.GetProfileName = function()
	local saved = SharedEnv.HanxHubV4_ProfileName
	if type(saved) == "string" and saved ~= "" then return saved end
	return tostring(LocalPlayer.DisplayName or LocalPlayer.Name)
end

GUIRefs.ProfileName = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(49, 6),
	Size = UDim2.new(1, -72, 0, 15),
	Text = GUIRefs.GetProfileName(),
	TextColor3 = WHITE,
	TextSize = fsz(11),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, GUIRefs.ProfileCard)

GUIRefs.ProfileHandle = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(49, 21),
	Size = UDim2.new(1, -74, 0, 14),
	Text = "@" .. tostring(LocalPlayer.Name) .. " [FREE]",
	TextColor3 = Theme.Muted,
	TextSize = fsz(9),
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, GUIRefs.ProfileCard)

GUIRefs.ProfileMeta = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(10, 46),
	Size = UDim2.new(1, -20, 0, 14),
	Text = "Time: 00:00 | VIP: --:--",
	TextColor3 = WHITE,
	TextSize = fsz(9),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, GUIRefs.ProfileCard)

GUIRefs.ProfileActionBtn = make("TextButton", {
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -9, 0, 10),
	Size = UDim2.fromOffset(20, 20),
	Text = "",
}, GUIRefs.ProfileCard)
addIcon(GUIRefs.ProfileActionBtn, "square-pen", 12, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

trackConn(GUIRefs.ProfileActionBtn.MouseButton1Click:Connect(function()
	if GUIRefs.ProfileNamePopup and GUIRefs.ProfileNamePopup.Parent then
		GUIRefs.ProfileNamePopup:Destroy()
		GUIRefs.ProfileNamePopup = nil
		return
	end
	local popup = make("Frame", {
		Name = "ProfileNamePopup",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(320, 150),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 60,
	}, GUIRefs.Root)
	corner(popup, 14)
	stroke(popup, Theme.Stroke, 1.2, 0.2)
	GUIRefs.ProfileNamePopup = popup

	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 12),
		Size = UDim2.new(1, -32, 0, 20),
		Text = "Change Name",
		TextColor3 = WHITE,
		TextSize = fsz(12),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 61,
	}, popup)

	local box = make("TextBox", {
		Position = UDim2.fromOffset(16, 40),
		Size = UDim2.new(1, -32, 0, 34),
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.1,
		Text = GUIRefs.GetProfileName(),
		PlaceholderText = "Enter your name...",
		PlaceholderColor3 = Theme.Muted,
		TextColor3 = WHITE,
		TextSize = fsz(11),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 61,
	}, popup)
	corner(box, 9)
	stroke(box, Theme.Stroke, 1, 0.35)

	local function closePopup()
		if popup and popup.Parent then popup:Destroy() end
		if GUIRefs.ProfileNamePopup == popup then GUIRefs.ProfileNamePopup = nil end
	end

	local function saveName()
		local clean = string.gsub(safeToString(box.Text, ""), "^%s*(.-)%s*$", "%1")
		clean = string.sub(clean, 1, 24)
		if clean ~= "" then
			SharedEnv.HanxHubV4_ProfileName = clean
			if GUIRefs.ProfileName then GUIRefs.ProfileName.Text = clean end
		end
		closePopup()
	end

	local saveBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Accent,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 88),
		Size = UDim2.fromOffset(88, 28),
		Text = "Save",
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
		ZIndex = 61,
	}, popup)
	corner(saveBtn, 9)

	local cancelBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Control,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -112, 0, 88),
		Size = UDim2.fromOffset(88, 28),
		Text = "Cancel",
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
		ZIndex = 61,
	}, popup)
	corner(cancelBtn, 9)

	trackConn(saveBtn.MouseButton1Click:Connect(saveName))
	trackConn(cancelBtn.MouseButton1Click:Connect(closePopup))
	trackConn(box.FocusLost:Connect(function(enterPressed)
		if enterPressed then saveName() end
	end))
	task.defer(function()
		if box and box.Parent then pcall(function() box:CaptureFocus() end) end
	end)
end))

-- ================= PANEL KANAN =================
GUIRefs.Right = make("Frame", {
	Name = "RightContent",
	Position = UDim2.new(0, GUIRefs.sidebarWidth + GUIRefs.panelGap, 0, 0),
	Size = UDim2.new(1, -(GUIRefs.sidebarWidth + GUIRefs.panelGap), 1, 0),
	BackgroundColor3 = Theme.Panel,
	BackgroundTransparency = 0.26,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2,
}, GUIRefs.Root)
corner(GUIRefs.Right, GUIRefs.panelRadius)
GUIRefs.RightOutline = stroke(GUIRefs.Right, Theme.Stroke, 1.25, 0.32)
attachStaticRoundedBg(GUIRefs.Right, 0.64, GUIRefs.panelRadius)

GUIRefs.PageHeader = make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 10),
	Size = UDim2.new(1, -36, 0, 46),
	ZIndex = 3,
}, GUIRefs.Right)

GUIRefs.DragHeaderStrip = make("TextButton", {
	Name = "DragHeaderStrip",
	AutoButtonColor = false,
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, -240, 1, 0),
	Text = "",
	ZIndex = 2,
}, GUIRefs.PageHeader)

GUIRefs.PageTitle = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 1),
	Size = UDim2.new(1, -245, 0, 20),
	Text = "Home",
	TextColor3 = WHITE,
	TextSize = fsz(15),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
}, GUIRefs.PageHeader)

GUIRefs.PageSubTitle = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 22),
	Size = UDim2.new(1, -245, 0, 16),
	Text = "Script information, links & redeem key",
	TextColor3 = Theme.Muted,
	TextSize = fsz(10),
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 3,
}, GUIRefs.PageHeader)

GUIRefs.VipBadge = make("Frame", {
	Name = "VipBadge",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -112, 0.5, 0),
	Size = UDim2.fromOffset(106, 30),
	BackgroundColor3 = Theme.GoldSoft,
	BackgroundTransparency = 0.25,
	ClipsDescendants = true,
	ZIndex = 4,
}, GUIRefs.PageHeader)
corner(GUIRefs.VipBadge, 99)
GUIRefs.VipBadgeStroke = stroke(GUIRefs.VipBadge, Theme.Stroke, 1.1, 0.32)

GUIRefs.VipExpBar = make("Frame", {
	Name = "VipExpBar",
	Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = Theme.Accent,
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 1,
}, GUIRefs.VipBadge)
corner(GUIRefs.VipExpBar, 99)

GUIRefs.VipBadgeIcon = addIcon(GUIRefs.VipBadge, "crown", 13, WHITE, UDim2.fromOffset(10, 8.5))
GUIRefs.VipBadgeIcon.ZIndex = 2

GUIRefs.VipBadgeLabel = make("TextLabel", {
	Position = UDim2.fromOffset(26, 0),
	Size = UDim2.new(1, -30, 1, 0),
	BackgroundTransparency = 1,
	Text = "FREE",
	TextColor3 = WHITE,
	TextSize = fsz(10.5),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 2,
}, GUIRefs.VipBadge)

GUIRefs.ExpandBtn = make("TextButton", {
	Name = "Expand",
	AutoButtonColor = false,
	BackgroundColor3 = Theme.Control,
	BackgroundTransparency = 0.3,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -72, 0.5, 0),
	Size = UDim2.fromOffset(30, 30),
	Text = "",
	ZIndex = 4,
}, GUIRefs.PageHeader)
corner(GUIRefs.ExpandBtn, 10)
GUIRefs.ExpandStroke = stroke(GUIRefs.ExpandBtn, Theme.Stroke, 1, 0.4)
addIcon(GUIRefs.ExpandBtn, "plus", 14, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
addHover(GUIRefs.ExpandBtn, Theme.Control, Theme.Hover, GUIRefs.ExpandStroke, WHITE)

GUIRefs.Minimize = make("TextButton", {
	Name = "Minimize",
	AutoButtonColor = false,
	BackgroundColor3 = Theme.Control,
	BackgroundTransparency = 0.3,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -36, 0.5, 0),
	Size = UDim2.fromOffset(30, 30),
	Text = "",
	ZIndex = 4,
}, GUIRefs.PageHeader)
corner(GUIRefs.Minimize, 10)
GUIRefs.MinStroke = stroke(GUIRefs.Minimize, Theme.Stroke, 1, 0.4)
addIcon(GUIRefs.Minimize, "minus", 14, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
addHover(GUIRefs.Minimize, Theme.Control, Theme.Hover, GUIRefs.MinStroke, WHITE)

GUIRefs.Close = make("TextButton", {
	Name = "Close",
	AutoButtonColor = false,
	BackgroundColor3 = Theme.Control,
	BackgroundTransparency = 0.3,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, 0, 0.5, 0),
	Size = UDim2.fromOffset(30, 30),
	Text = "",
	ZIndex = 4,
}, GUIRefs.PageHeader)
corner(GUIRefs.Close, 10)
GUIRefs.CloseStroke = stroke(GUIRefs.Close, Theme.Stroke, 1, 0.4)
addIcon(GUIRefs.Close, "x", 14, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
addHover(GUIRefs.Close, Theme.Control, Theme.Hover, GUIRefs.CloseStroke, WHITE)

;(function()
-- ===== TOMBOL BAHASA (EN / ID) DI SAMPING LOGO VIP =====
GUIRefs.LangBtn = make("TextButton", {
	Name = "LangBtn",
	AutoButtonColor = false,
	BackgroundColor3 = Theme.Control,
	BackgroundTransparency = 0.3,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -222, 0.5, 0),
	Size = UDim2.fromOffset(42, 30),
	Text = "EN",
	TextColor3 = WHITE,
	TextSize = fsz(10.5),
	Font = Enum.Font.GothamBold,
	ZIndex = 4,
}, GUIRefs.PageHeader)
corner(GUIRefs.LangBtn, 10)
GUIRefs.LangStroke = stroke(GUIRefs.LangBtn, Theme.Stroke, 1, 0.4)
addHover(GUIRefs.LangBtn, Theme.Control, Theme.Hover, GUIRefs.LangStroke, WHITE)

-- ===== TERJEMAHAN ID / EN =====
local LangState = { Code = "EN" }
local ID_DICT = {
	["Home"] = "Beranda", ["Visuals"] = "Visual", ["Misc"] = "Lainnya", ["Config"] = "Konfigurasi",
	["Script information, links & redeem key"] = "Info script, link & redeem key",
	["Player, killer & object ESP"] = "ESP player, killer & objek",
	["Combat & killer tracking tools"] = "Alat tempur & pelacak killer",
	["Save presets, multi load & auto load"] = "Simpan preset, multi load & auto load",
	["OBJECTS"] = "OBJEK", ["KILLER COMBAT"] = "TEMPUR KILLER", ["KILLER TRACKING"] = "PELACAK KILLER",
	["SKILL CHECK GENERATOR"] = "GENERATOR SKILL CHECK", ["SKILL CHECK TRAPS"] = "TRAP SKILL CHECK",
	["CONFIG PRESETS (SAVE & MULTI LOAD)"] = "PRESET CONFIG (SIMPAN & MULTI LOAD)",
	["AUTO LOAD & WINDOW"] = "AUTO LOAD & JENDELA",
	["SESSION & QUICK ACTIONS"] = "SESI & AKSI CEPAT", ["Status Fitur"] = "Status Fitur",
	["Highlight survivor"] = "Tandai survivor", ["Show name & distance tag"] = "Tampilkan nama & jarak",
	["Status + hook count"] = "Status + jumlah hook", ["Isi transparan, outline"] = "Isi transparan, outline",
	["Highlight generator"] = "Tandai generator", ["Highlight pallet"] = "Tandai pallet",
	["Highlight vault"] = "Tandai vault", ["Highlight SCP objects"] = "Tandai objek SCP",
	["Highlight bear trap"] = "Tandai bear trap", ["Auto parry survivor"] = "Auto parry survivor",
	["Anti kick idle • FREE"] = "Anti idle • FREE",
	["Lewati animasi kamera saat masuk map • VIP"] = "Lewati animasi kamera waktu masuk map • VIP",
	["Copy UserId • FREE"] = "Salin UserId • FREE", ["Cincin parry • FREE"] = "Ring parry • FREE",
	["Cincin ganda • anti fake • anti miss"] = "Ring ganda • anti fake • anti miss",
	["Save Config"] = "Simpan Config", ["Load Config"] = "Muat Config",
	["Reset Position"] = "Reset Posisi", ["Copy Link"] = "Salin Link", ["Copy User ID"] = "Salin User ID",
	["Redeem VIP Key"] = "Redeem Key VIP", ["Close HANX HUB?"] = "Tutup HANX HUB?",
	["All active features and GUI will be unloaded."] = "Semua fitur aktif & GUI akan ditutup.",
	["No, Keep"] = "Tidak, Tetap", ["Yes, Close"] = "Ya, Tutup",
	["Search features..."] = "Cari fitur...", ["GUI ke tengah layar"] = "GUI ke tengah layar",
	["Status & Hooks"] = "Status & Hook", ["Anti AFK"] = "Anti AFK", ["Anti Lag"] = "Anti Lag",
	["Extreme graphics low, FPS up • FREE"] = "Grafis turun ekstrem, FPS naik • FREE",
	["Stabilize ping, less lag spike • FREE"] = "Stabilkan ping, kurangi spike • FREE",
	["Loading..."] = "Memuat...", ["Loading"] = "Memuat",
	["THANK YOU FOR USING HANX HUB"] = "TERIMA KASIH SUDAH PAKAI HANX HUB",
	["Time: 00:00 | VIP: --:--"] = "Waktu: 00:00 | VIP: --:--",
	["FREE"] = "GRATIS", ["ROLE: FREE"] = "ROLE: GRATIS",
	["Copied"] = "Tersalin", ["ID Copied"] = "ID Tersalin",
	["LOCKED • EXP "] = "TERKUNCI • EXP ", ["EXPIRING IN "] = "HABIS DALAM ",
	["LOCKED • SAVED VIP"] = "TERKUNCI • VIP TERSIMPAN", ["LOCKED • REDEEMED"] = "TERKUNCI • TERPAKAI",
	["Verifying..."] = "Memeriksa...", ["Checking ID bind, EXP & usage..."] = "Cek ikatan ID, EXP & penggunaan...",
	["Survivor ESP"] = "ESP Survivor", ["Survivor Color"] = "Warna Survivor",
	["Killer ESP"] = "ESP Killer", ["Killer Color"] = "Warna Killer",
	["Name & Distance"] = "Nama & Jarak", ["Outline Only"] = "Outline Saja",
	["Player Max Distance"] = "Jarak Maks Player", ["Show Progress Gen"] = "Tampilkan Progress Gen",
	["Generator Color"] = "Warna Generator", ["Pallet Color"] = "Warna Pallet",
	["Vault Color"] = "Warna Vault", ["SCP Color"] = "Warna SCP",
	["Bear Trap Color"] = "Warna Bear Trap", ["Object Distance"] = "Jarak Objek",
	["Fill Transparency"] = "Transparansi Isi",
	["Silent Aim Butcher (Free)"] = "Silent Aim Butcher (Gratis)",
	["Chain Throw auto aim • aim dasar"] = "Chain Throw auto aim • bidik dasar",
	["Silent Veil (Free)"] = "Silent Veil (Gratis)",
	["Lempar tombak auto aim • hanya dalam lingkaran FOV • anti zigzag"] = "Lempar tombak auto aim • hanya dalam lingkaran FOV • anti zigzag",
	["Lock target melayang • jarak jauh bebas arah • anti zigzag"] = "Lock target melayang • jarak jauh bebas arah • anti zigzag",
	["Terkunci"] = "Terkunci", ["Mode: terdekat"] = "Mode: terdekat", ["Mode: otomatis"] = "Mode: otomatis",
	["Belum ada survivor"] = "Belum ada survivor", ["Lepas Kunci"] = "Lepas Kunci",
	["SURVIVOR DI SERVER"] = "SURVIVOR DI SERVER", ["Daftar target gagal dimuat"] = "Daftar target gagal dimuat",
	["Drop"] = "Drop", ["Target Marker"] = "Penanda Target", ["Target Line"] = "Garis Target",
	["Target Box"] = "Kotak Target", ["Zigzag Brutal"] = "Zigzag Brutal", ["FOV Circle"] = "Lingkaran FOV",
	["Counter Parry (Free)"] = "Counter Parry (Gratis)",
	["Deteksi survivor parry + indicator + auto face"] = "Deteksi parry survivor + indikator + auto hadap",
	["Show Indicator"] = "Tampilkan Indikator", ["Auto Face"] = "Auto Hadap",
	["Only When Attacking"] = "Hanya Saat Menyerang", ["Range"] = "Jarak",
	["Survivor Tracker"] = "Pelacak Survivor",
	["Full: prediction • range • speed • aim height"] = "Full: prediksi • jarak • kecepatan • tinggi bidik",
	["Prediction"] = "Prediksi", ["Pred Multiplier"] = "Pengali Prediksi", ["Speed"] = "Kecepatan",
	["Aim Height Offset"] = "Offset Tinggi Bidik",
	["Deteksi maximal + pulse glow + ring jarak + smooth face"] = "Deteksi maksimal + pulse glow + ring jarak + hadap halus",
	["Show Range Ring"] = "Tampilkan Ring Jarak", ["Face Smooth"] = "Halus Hadap",
	["Pulse Speed"] = "Kecepatan Pulse", ["Fullbright"] = "Terang Penuh",
	["Free Cursor"] = "Kursor Bebas", ["Camera DBD"] = "Kamera DBD",
	["Config Slot Name"] = "Nama Slot Config",
	["Multi Load Slots (tap to load):"] = "Multi Load Slot (ketuk untuk muat):",
	["Active slot: "] = "Slot aktif: ", ["Auto load slot"] = "Slot auto load",
	["Moonwalk glitch V2 + floating button • FREE"] = "Moonwalk glitch V2 + tombol melayang • FREE",
	["Show Floating Button V2"] = "Tampilkan Tombol Melayang V2",
	["Show Floating Button V1"] = "Tampilkan Tombol Melayang V1",
	["V1 Spam Speed"] = "Kecepatan Spam V1", ["V1 Intensity"] = "Intensitas V1",
	["Show FOV Circle"] = "Tampilkan Lingkaran FOV", ["Show Aim Laser"] = "Tampilkan Laser Bidik",
	["Auto Parry Ring"] = "Ring Auto Parry", ["Ring Size"] = "Ukuran Ring",
	["Face Killer"] = "Hadap Killer", ["Face Sensitivity"] = "Sensitivitas Hadap",
	["Aggressive Slider"] = "Slider Agresif", ["Show Ring"] = "Tampilkan Ring",
	["Mode Fast (No Anim)"] = "Mode Fast (Tanpa Animasi)",
	["Skill Speed"] = "Kecepatan Skill",
	["Max Lock Range"] = "Jarak Maks Lock", ["Ignore FOV (360° Omni)"] = "Abaikan FOV (360° Omni)",
	["Lead Scale"] = "Skala Lead", ["Line Smooth"] = "Halus Garis",
	["Bullet Speed"] = "Kecepatan Peluru", ["Ping Comp"] = "Kompensasi Ping",
	["Laser Only When Aim"] = "Laser Hanya Saat Bidik", ["Laser Length"] = "Panjang Laser",
	["Laser Thickness"] = "Ketebalan Laser", ["Target Box ESP"] = "Kotak Target ESP",
	["HIT! Floating Tag"] = "Tag Melayang HIT!",
	["Parry Range"] = "Jarak Parry", ["Delay Timing"] = "Waktu Delay",
	["Reach Extend"] = "Tambah Jangkauan", ["Ping Compensation"] = "Kompensasi Ping",
	["Show VIP Dual Ring"] = "Tampilkan Dual Ring VIP",
	["Killer Warning Icon"] = "Ikon Peringatan Killer",
	["Anti Miss Dagger"] = "Anti Miss Dagger",
	["High Ping Mode (100ms+)"] = "Mode Ping Tinggi (100ms+)",
	["Detect New Anim"] = "Deteksi Anim Baru", ["Aggressive Mode"] = "Mode Agresif",
	["Player, killer & object ESP"] = "ESP player, killer & objek",
	["Server setting, anti lag & anti AFK"] = "Setting server, anti lag & anti AFK",
	["Fast Rejoin"] = "Rejoin Cepat", ["Server Low"] = "Server Sepi",
	["VIP SAVED • EXP: "] = "VIP TERSIMPAN • EXP: ",
	["Change Name"] = "Ganti Nama", ["Save"] = "Simpan", ["Cancel"] = "Batal",
	["Enter your name..."] = "Masukkan nama...",
}

local function langTranslate(text)
	if LangState.Code ~= "ID" then return text end
	local t = ID_DICT[text]
	if t then return t end
	-- Pola pesan dinamis (slot, VIP, dll)
	local s = text
	s = string.gsub(s, "^Saved slot '(.+)' %(file%)$", "Tersimpan slot '%1' (file)")
	s = string.gsub(s, "^Saved slot '(.+)' %(session%)$", "Tersimpan slot '%1' (sesi)")
	s = string.gsub(s, "^Loaded slot '(.+)'$", "Dimuat slot '%1'")
	s = string.gsub(s, "^Slot '(.+)' not found$", "Slot '%1' tidak ada")
	s = string.gsub(s, "^Auto Load ON • Slot '(.+)'$", "Auto Load NYALA • Slot '%1'")
	s = string.gsub(s, "^Auto Load OFF$", "Auto Load MATI")
	s = string.gsub(s, "^VIP SAVED • EXP: ", "VIP TERSIMPAN • EXP: ")
	s = string.gsub(s, "^EXPIRING IN ", "HABIS DALAM ")
	s = string.gsub(s, "^LOCKED • EXP ", "TERKUNCI • EXP ")
	s = string.gsub(s, "^LOCKED • SAVED VIP$", "TERKUNCI • VIP TERSIMPAN")
	s = string.gsub(s, "^LOCKED • REDEEMED$", "TERKUNCI • TERPAKAI")
	return s
end
SharedEnv.HanxLangTranslate = langTranslate

local function langApplyLabel(inst)
	if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
	local base = inst:GetAttribute("HanxBase")
	local shown = inst:GetAttribute("HanxShown")
	if base == nil or inst.Text ~= shown then
		base = inst.Text
		inst:SetAttribute("HanxBase", base)
	end
	local target = base
	if LangState.Code == "ID" then target = langTranslate(base) end
	if inst.Text ~= target then
		inst.Text = target
		inst:SetAttribute("HanxShown", target)
	end
end

local function langApplyAll()
	if not GUIRefs.Root then return end
	for _, d in ipairs(GUIRefs.Root:GetDescendants()) do
		pcall(langApplyLabel, d)
	end
end

GUIRefs.LangBtn.MouseButton1Click:Connect(function()
	LangState.Code = (LangState.Code == "ID") and "EN" or "ID"
	GUIRefs.LangBtn.Text = LangState.Code
	GUIRefs.LangBtn:SetAttribute("HanxBase", LangState.Code)
	GUIRefs.LangBtn:SetAttribute("HanxShown", LangState.Code)
	langApplyAll()
end)

task.defer(function()
	if not GUIRefs.Root then return end
	langApplyAll()
	GUIRefs.Root.DescendantAdded:Connect(function(d)
		if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
			task.defer(function() pcall(langApplyLabel, d) end)
		end
	end)
end)

end)()

GUIRefs.HeaderDivider = make("Frame", {
	BackgroundColor3 = Theme.Stroke,
	BackgroundTransparency = 0.55,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 18, 0, 60),
	Size = UDim2.new(1, -36, 0, 1),
	ZIndex = 3,
}, GUIRefs.Right)

GUIRefs.Columns = make("Frame", {
	Name = "Columns",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 70),
	Size = UDim2.new(1, -36, 1, -114),
	ClipsDescendants = true,
	ZIndex = 3,
}, GUIRefs.Right)

listLayout(GUIRefs.Columns, Enum.FillDirection.Horizontal, 14)

local function nextOrder(parent)
	if not parent then return 0 end
	local n = (tonumber(parent:GetAttribute("HanxOrder")) or 0) + 1
	parent:SetAttribute("HanxOrder", n)
	return n
end

local function createColumn(parent, order)
	local column = make("ScrollingFrame", {
		Name = "Column" .. tostring(order),
		LayoutOrder = order,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.new(0.5, -7, 1, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Stroke,
	}, parent)
	pad(column, 2, 2, 2, 8)
	listLayout(column, Enum.FillDirection.Vertical, 12)
	return column
end

GUIRefs.LeftColumn = createColumn(GUIRefs.Columns, 1)
GUIRefs.RightColumn = createColumn(GUIRefs.Columns, 2)

-- FOOTER 3 PILL SEJAJAR
GUIRefs.FooterBar = make("Frame", {
	Name = "FooterBar",
	Position = UDim2.new(0, 18, 1, -36),
	Size = UDim2.new(1, -36, 0, 26),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 3,
}, GUIRefs.Right)

GUIRefs.FpsPill = make("Frame", {
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(0.24, -5, 1, 0),
	BackgroundColor3 = Theme.Section,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
}, GUIRefs.FooterBar)
corner(GUIRefs.FpsPill, 99)
stroke(GUIRefs.FpsPill, Theme.Stroke, 1, 0.42)
addIcon(GUIRefs.FpsPill, "gauge", 12, WHITE, UDim2.fromOffset(10, 7))
GUIRefs.FpsLabel = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(26, 0),
	Size = UDim2.new(1, -30, 1, 0),
	Text = "FPS: 60",
	TextColor3 = WHITE,
	TextSize = fsz(10),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
}, GUIRefs.FpsPill)

GUIRefs.PingPill = make("Frame", {
	Position = UDim2.new(0.24, 2.5, 0, 0),
	Size = UDim2.new(0.32, -5, 1, 0),
	BackgroundColor3 = Theme.Section,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
}, GUIRefs.FooterBar)
corner(GUIRefs.PingPill, 99)
stroke(GUIRefs.PingPill, Theme.Stroke, 1, 0.42)
addIcon(GUIRefs.PingPill, "activity", 12, WHITE, UDim2.fromOffset(10, 7))
GUIRefs.PingLabel = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(26, 0),
	Size = UDim2.new(1, -30, 1, 0),
	Text = "PING: 0ms",
	TextColor3 = WHITE,
	TextSize = fsz(10),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
}, GUIRefs.PingPill)

GUIRefs.RolePill = make("Frame", {
	Name = "RolePill",
	Position = UDim2.new(0.56, 2.5, 0, 0),
	Size = UDim2.new(0.44, -2.5, 1, 0),
	BackgroundColor3 = Theme.GoldSoft,
	BackgroundTransparency = 0.25,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, GUIRefs.FooterBar)
corner(GUIRefs.RolePill, 99)
GUIRefs.RolePillStroke = stroke(GUIRefs.RolePill, Theme.Stroke, 1, 0.38)

GUIRefs.RolePillIcon = addIcon(GUIRefs.RolePill, "crown", 12, WHITE, UDim2.fromOffset(10, 7))
GUIRefs.RoleLabel = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(26, 0),
	Size = UDim2.new(1, -32, 1, 0),
	Text = "ROLE: FREE",
	TextColor3 = WHITE,
	TextSize = fsz(10),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, GUIRefs.RolePill)

local DynamicVipHooks = {}
local PageSyncHooks = {}

local function refreshToggleVisuals()
	for _, fn in ipairs(PageSyncHooks) do
		pcall(fn)
	end
end
local animTick = 0
local lastVipHookState = nil

--=====BASE ESP & KILLER PARRY/TRACKER VIP======----
local EspHighlights = {}
local TrackerBillboard = nil

local function isKillerPlayer(plr)
	if not plr or plr == LocalPlayer then return false end
	local team = plr.Team and string.lower(safeToString(plr.Team.Name, "")) or ""
	if string.find(team, "killer", 1, true) then return true end
	local ch = plr.Character
	return ch and safeFind(ch, "Lookscriptkiller", true) ~= nil
end

local function clearAllEsp()
	for plr, hl in pairs(EspHighlights) do
		if hl then pcall(function() hl:Destroy() end) end
		EspHighlights[plr] = nil
	end
end

local function refreshEsp()
	clearAllEsp()
	if not FeatureState.PlayerESP and not (isVipUnlocked() and FeatureState.KillerOutline) then
		return
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character and plr.Character.Parent then
			local killer = isKillerPlayer(plr)
			local shouldShow = (killer and isVipUnlocked() and FeatureState.KillerOutline) or (FeatureState.PlayerESP and not killer)
			if shouldShow then
				local hl = Instance.new("Highlight")
				hl.Name = "HanxHubV4_ESP_" .. tostring(plr.UserId)
				hl.Adornee = plr.Character
				hl.FillColor = killer and Color3.fromRGB(165, 58, 196) or Color3.fromRGB(108, 72, 214)
				hl.OutlineColor = WHITE
				hl.FillTransparency = 0.72
				hl.OutlineTransparency = 0.15
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.Parent = plr.Character
				EspHighlights[plr] = hl
			end
		end
	end
end

local function ensureTrackerGui()
	if TrackerBillboard and TrackerBillboard.Parent then return TrackerBillboard end
	local bb = Instance.new("BillboardGui")
	bb.Name = "HanxHubV4_TrackerGui"
	bb.Size = UDim2.fromOffset(170, 28)
	bb.StudsOffset = Vector3.new(0, 3.6, 0)
	bb.AlwaysOnTop = true
	bb.Parent = GUIParent

	local lbl = make("TextLabel", {
		Name = "Info",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.25,
		Text = "",
		TextColor3 = WHITE,
		TextSize = fsz(11),
		Font = Enum.Font.GothamBold,
	}, bb)
	corner(lbl, 8)
	stroke(lbl, Theme.Stroke, 1, 0.35)
	TrackerBillboard = bb
	return bb
end

local lastParryAt = 0
trackConn(RunService.Heartbeat:Connect(function()
	if unloaded or not isTokenValid() then return end

	if FeatureState.PlayerESP or (isVipUnlocked() and FeatureState.KillerOutline) then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local killer = isKillerPlayer(plr)
				local want = (killer and isVipUnlocked() and FeatureState.KillerOutline) or (FeatureState.PlayerESP and not killer)
				local cur = EspHighlights[plr]
				if want and (not cur or not cur.Parent or cur.Adornee ~= plr.Character) then
					if cur then pcall(function() cur:Destroy() end) end
					local hl = Instance.new("Highlight")
					hl.Name = "HanxHubV4_ESP_" .. tostring(plr.UserId)
					hl.Adornee = plr.Character
					hl.FillColor = killer and Color3.fromRGB(165, 58, 196) or Color3.fromRGB(108, 72, 214)
					hl.OutlineColor = WHITE
					hl.FillTransparency = 0.72
					hl.OutlineTransparency = 0.15
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.Parent = plr.Character
					EspHighlights[plr] = hl
				elseif not want and cur then
					pcall(function() cur:Destroy() end)
					EspHighlights[plr] = nil
				end
			end
		end
	elseif next(EspHighlights) ~= nil then
		clearAllEsp()
	end

	if isVipUnlocked() and FeatureState.Tracker then
		local myHrp = LocalPlayer.Character and safeFind(LocalPlayer.Character, "HumanoidRootPart", false)
		local nearestChar, nearestDist = nil, math.huge
		if myHrp then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character and not isKillerPlayer(plr) then
					local hrp = safeFind(plr.Character, "HumanoidRootPart", false)
					local hum = plr.Character:FindFirstChildOfClass("Humanoid")
					if hrp and hum and hum.Health > 0 then
						local dist = (hrp.Position - myHrp.Position).Magnitude
						if dist < nearestDist then
							nearestDist = dist
							nearestChar = plr.Character
						end
					end
				end
			end
		end
		local bb = ensureTrackerGui()
		local targetHrp = nearestChar and safeFind(nearestChar, "HumanoidRootPart", false)
		if targetHrp then
			bb.Adornee = targetHrp
			bb.Enabled = true
			local lbl = safeFind(bb, "Info", false)
			if lbl and lbl:IsA("TextLabel") then
				lbl.Text = string.format("%s • %.0fm", safeToString(nearestChar.Name, "Survivor"), nearestDist)
			end
		else
			bb.Enabled = false
		end
	elseif TrackerBillboard then
		TrackerBillboard.Enabled = false
	end

end))

--=====ANTI AFK FREE======----
trackConn(LocalPlayer.Idled:Connect(function()
	if not FeatureState.AntiAFK or unloaded then return end
	pcall(function()
		local cam = workspace.CurrentCamera
		VirtualUser:CaptureController()
		if cam then VirtualUser:ClickButton2(Vector2.zero, cam.CFrame) end
	end)
end))

local function applyVipVisuals(isVip, expiringSoon, remainingSec)
	animTick += 1
	local pulse = (animTick % 2 == 0)

	State.RoleText = isVip and "VIP" or "FREE"
	State.RedeemLocked = (isVip == true)

	local ratio = 0
	if isVip and remainingSec and remainingSec > 0 then
		if State.TotalDuration and State.TotalDuration > 0 then
			ratio = safeClamp(remainingSec / State.TotalDuration, 0, 1)
		else
			ratio = 1
		end
	elseif isVip then
		ratio = 1
	end

	local modeKey = tostring(isVip) .. "_" .. tostring(expiringSoon)
	if lastVipHookState ~= modeKey then
		lastVipHookState = modeKey
		setIconGlyph(GUIRefs.VipBadgeIcon, "crown", 13, WHITE)
		setIconGlyph(GUIRefs.RolePillIcon, "crown", 12, WHITE)
	end

	GUIRefs.VipBadgeLabel.Text = expiringSoon
		and string.format("%.1fs", math.max(0, remainingSec or 0))
		or (isVip and "VIP" or "FREE")
	GUIRefs.VipBadgeLabel.TextColor3 = WHITE
	GUIRefs.VipBadgeStroke.Color = Theme.Stroke
	GUIRefs.VipBadgeStroke.Transparency = expiringSoon and 0.18 or 0.32
	GUIRefs.VipBadge.BackgroundColor3 = isVip and Theme.AccentDeep or Theme.Control
	GUIRefs.VipExpBar.BackgroundColor3 = Theme.Accent
	tween(GUIRefs.VipExpBar, { Size = isVip and UDim2.new(ratio, 0, 1, 0) or UDim2.new(0, 0, 1, 0) }, 0.16)

	GUIRefs.SidebarOutline.Color = Theme.Stroke
	GUIRefs.SidebarOutline.Transparency = 0.32
	GUIRefs.RightOutline.Color = Theme.Stroke
	GUIRefs.RightOutline.Transparency = 0.32
	GUIRefs.RolePillStroke.Color = Theme.Stroke
	GUIRefs.RolePillStroke.Transparency = 0.38

	GUIRefs.RoleLabel.Text = expiringSoon
		and string.format("ROLE: VIP (%.1fs)", math.max(0, remainingSec or 0))
		or ("ROLE: " .. State.RoleText)
	GUIRefs.RoleLabel.TextColor3 = WHITE
	GUIRefs.RolePill.BackgroundColor3 = isVip and Theme.AccentDeep or Theme.Control

	GUIRefs.ProfileHandle.Text = "@" .. tostring(LocalPlayer.Name) .. " [" .. State.RoleText .. "]"

	local elapsedStr = formatDuration(os.clock() - (State.StartedAt or os.clock()))
	local vipStr = "--:--"
	if isVip and remainingSec and remainingSec > 0 then
		vipStr = formatDuration(remainingSec)
	elseif isVip then
		vipStr = "ALL"
	end
	GUIRefs.ProfileMeta.Text = "Time: " .. elapsedStr .. " | VIP: " .. vipStr
	GUIRefs.ProfileMeta.TextColor3 = WHITE

	for _, fn in ipairs(DynamicVipHooks) do
		pcall(fn, isVip, expiringSoon, remainingSec, pulse)
	end
end

local TOFDowngradeHooks = {}
local TOFCleanupHooks = {}

local function tickVipState()
	local isVip = State.IsVip == true
	local expiringSoon = false
	local remSec = nil

	if isVip and State.ExpiresAt then
		remSec = State.ExpiresAt - os.clock()
		if remSec <= 0 then
			if State.Key and State.Key ~= "" then
				SharedEnv.HanxHubV4_UsedKeys[State.Key] = true
			end
			clearSavedVip()
			State.IsVip = false
			State.ExpiresAt = nil
			State.TotalDuration = nil
			State.ExpiringSoon = false
			State.RedeemLocked = false
			State.StatusMsg = "Key expired — VIP unsaved, FREE active"
			FeatureState.KillerOutline = false
			FeatureState.AutoParry = false
			FeatureState.Tracker = false
			FeatureState.TofVipEnable = false
			isVip = false
			remSec = nil
			refreshEsp()
			for _, fn in ipairs(TOFDowngradeHooks) do
				pcall(fn)
			end
			invokeCallback("Home / VipExpired", { key = State.Key })
		else
			saveActiveVip(State.Key, State.ExpiresAt, State.TotalDuration)
			if remSec < 5 then
				expiringSoon = true
			end
		end
	elseif isVip then
		saveActiveVip(State.Key, nil, nil)
	end

	State.ExpiringSoon = expiringSoon
	applyVipVisuals(isVip, expiringSoon, remSec)
end

-- ================= SECTION CARD & FEATURE ROW =================
local function pulseLockedCard(card, lockIcon)
	if not card or not card.Parent then return end
	local cStroke = card:FindFirstChildOfClass("UIStroke")
	if cStroke then tween(cStroke, { Color = WHITE, Transparency = 0.15 }, 0.08) end
	if lockIcon then tween(lockIcon, { ImageColor3 = WHITE }, 0.08) end
	tween(card, { Position = card.Position + UDim2.fromOffset(4, 0) }, 0.06)
	task.delay(0.06, function()
		if card and card.Parent then
			tween(card, { Position = card.Position - UDim2.fromOffset(8, 0) }, 0.06)
			task.delay(0.06, function()
				if card and card.Parent then
					tween(card, { Position = card.Position + UDim2.fromOffset(4, 0) }, 0.06)
				end
				if cStroke and cStroke.Parent then
					tween(cStroke, { Color = Theme.Stroke, Transparency = 0.44 }, 0.18)
				end
			end)
		end
	end)
end

local function sectionCard(parent, titleText, accent)
	local cleanTitle = safeToString(titleText, "SECTION")
	local outer = make("Frame", {
		Name = "Section_" .. string.gsub(cleanTitle, "%W", ""),
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(parent),
	}, parent)
	corner(outer, 16)
	local pageCol = accent or Color3.fromRGB(234, 236, 242)
	stroke(outer, pageCol, 1.15, 0.35)
	pad(outer, 12, 12, 10, 12)
	listLayout(outer, Enum.FillDirection.Vertical, 8)

	make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Text = "-- " .. string.upper(cleanTitle) .. " --",
		TextColor3 = pageCol,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 0,
	}, outer)

	return outer
end

local function addFeatureRow(parentSection, opts)
	local titleText = safeToString(opts.Title, "Feature")
	local subText = safeToString(opts.Subtitle, "")
	local iconName = safeToString(opts.Icon, "layers")
	local key = opts.Key or titleText
	local vipRequired = (opts.Vip == true)
	local defaultOn = (opts.Default == true)
	local subControls = opts.Controls or {}

	local enabled = false

	local card = make("Frame", {
		Name = "Row_" .. string.gsub(titleText, "%W", ""),
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(parentSection),
	}, parentSection)
	corner(card, 14)
	local cStroke = stroke(card, Theme.Stroke, 1, 0.44)
	listLayout(card, Enum.FillDirection.Vertical, 0)

	local topRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 60),
		LayoutOrder = 1,
	}, card)
	pad(topRow, 10, 10, 0, 0)

	addIcon(topRow, vipRequired and "crown" or iconName, 15, WHITE, UDim2.fromOffset(2, 15))

	local rowTitle = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(24, 11),
		Size = UDim2.new(1, -116, 0, 18),
		Text = titleText,
		TextColor3 = WHITE,
		TextSize = fsz(12),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextScaled = true,
	}, topRow)
	make("UITextSizeConstraint", { MaxTextSize = fsz(12), MinTextSize = 7 }, rowTitle)

	local rowSub = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(24, 31),
		Size = UDim2.new(1, -116, 0, 16),
		Text = subText,
		TextColor3 = Theme.Muted,
		TextSize = fsz(9.5),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextScaled = true,
	}, topRow)
	make("UITextSizeConstraint", { MaxTextSize = fsz(9.5), MinTextSize = 7 }, rowSub)

	local expandBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.25,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -62, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		Text = "",
	}, topRow)
	corner(expandBtn, 9)
	local expStroke = stroke(expandBtn, Theme.Stroke, 1, 0.42)
	addIcon(expandBtn, "sliders-horizontal", 12, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	addHover(expandBtn, Theme.Section, Theme.Hover, expStroke, WHITE)

	local pillBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = vipRequired and Theme.GoldSoft or Theme.FreePillBg,
		BackgroundTransparency = 0.22,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(54, 28),
		Text = "",
	}, topRow)
	corner(pillBtn, 99)
	local pillStroke = stroke(pillBtn, Theme.Stroke, 1, 0.35)
	local pillGlow = stroke(pillBtn, Theme.Accent, 2, 1)

	-- Ukuran genap + posisi bulat: ikon 11px di tengah 28px berada di setengah piksel dan terlihat berkedut di HP.
	local pillIcon = addIcon(pillBtn, vipRequired and "lock" or "sparkles", 12, WHITE, UDim2.fromOffset(6, 8))
	local pillLabel = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(19, 0),
		Size = UDim2.new(1, -21, 1, 0),
		Text = vipRequired and "VIP" or "FREE",
		TextColor3 = WHITE,
		TextSize = fsz(9.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, pillBtn)

	local drawer = make("Frame", {
		Name = "SubDrawer",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		ClipsDescendants = true,
		LayoutOrder = 2,
	}, card)
	pad(drawer, 10, 10, 2, 10)
	listLayout(drawer, Enum.FillDirection.Vertical, 7)

	local powerRow = make("Frame", {
		Name = "PowerRow",
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.28,
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = 0,
	}, drawer)
	corner(powerRow, 11)
	pad(powerRow, 10, 10, 0, 0)
	stroke(powerRow, Theme.Stroke, 1, 0.45)

	make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -72, 1, 0),
		Text = "Status Fitur",
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, powerRow)

	local powerBtn = make("TextButton", {
		Name = "OnOffButton",
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Off,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(48, 26),
		Text = "",
		TextColor3 = Theme.Muted,
		TextSize = fsz(10),
		Font = Enum.Font.GothamBold,
	}, powerRow)
	corner(powerBtn, 99)
	local powerStroke = stroke(powerBtn, Theme.Stroke, 1, 0.4)
	local powerGlow = stroke(powerBtn, Theme.Accent, 2, 1)
	local powerKnob = make("Frame", {
		BackgroundColor3 = WHITE,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
	}, powerBtn)
	corner(powerKnob, 99)

	local function canUse()
		return (not vipRequired) or (State.IsVip == true)
	end

	local lastVisualKey = nil
	local function refreshStateVisual()
		local unlocked = canUse()
		-- Kalau status tidak berubah, jangan tween/ubah ikon lagi (biar tidak berkedip).
		local visKey = tostring(unlocked) .. "|" .. tostring(enabled)
		if lastVisualKey == visKey then return end
		lastVisualKey = visKey
		if vipRequired then
			cStroke.Color = Theme.Stroke
			cStroke.Transparency = unlocked and 0.34 or 0.48
							if unlocked then
					setIconGlyph(pillIcon, enabled and "check" or "crown", 12, WHITE)
					pillLabel.Text = enabled and "ON" or "VIP"
				pillLabel.TextColor3 = WHITE
				pillStroke.Color = WHITE
				tween(pillBtn, { BackgroundColor3 = enabled and Theme.Accent or Theme.GoldSoft }, 0.18)
							else
					setIconGlyph(pillIcon, "lock", 12, WHITE)
					pillLabel.Text = "VIP"
				pillLabel.TextColor3 = WHITE
				pillStroke.Color = Theme.Stroke
				tween(pillBtn, { BackgroundColor3 = Theme.GoldSoft }, 0.18)
				if enabled then
					enabled = false
					invokeCallback(key, false)
				end
			end
		else
			cStroke.Color = Theme.Stroke
			cStroke.Transparency = 0.44
			setIconGlyph(pillIcon, enabled and "check" or "sparkles", 12, WHITE)
			pillLabel.Text = enabled and "ON" or "FREE"
			pillLabel.TextColor3 = WHITE
			pillStroke.Color = Theme.Stroke
			tween(pillBtn, { BackgroundColor3 = enabled and Theme.AccentDeep or Theme.FreePillBg }, 0.18)
		end

		pillGlow.Transparency = (enabled and unlocked) and 0.5 or 1
		if enabled and unlocked then
			tween(powerBtn, { BackgroundColor3 = Theme.Accent }, 0.14)
			tween(powerKnob, { Position = UDim2.new(1, -22, 0.5, 0) }, 0.14)
			powerStroke.Color = WHITE
			powerStroke.Transparency = 0.55
			powerGlow.Transparency = 0.45
		else
			tween(powerBtn, { BackgroundColor3 = Theme.Off }, 0.14)
			tween(powerKnob, { Position = UDim2.new(0, 4, 0.5, 0) }, 0.14)
			powerStroke.Color = Theme.Stroke
			powerStroke.Transparency = 0.4
			powerGlow.Transparency = 1
		end
	end

	table.insert(DynamicVipHooks, refreshStateVisual)
	refreshStateVisual()

	local function setEnabled(v, silent)
		if not canUse() then
			if not silent then pulseLockedCard(card, pillIcon) end
			enabled = false
			refreshStateVisual()
			return
		end
		enabled = (v == true)
		refreshStateVisual()
		if type(opts.OnToggle) == "function" then
			pcall(opts.OnToggle, enabled)
		end
		if not silent then invokeCallback(key, enabled) end
	end

	if opts.SyncKey then
		table.insert(PageSyncHooks, function()
			local curVal = opts.GetState and opts.GetState()
			if type(curVal) == "boolean" then
				enabled = curVal and canUse()
				refreshStateVisual()
			end
		end)
	end

	trackConn(pillBtn.MouseButton1Click:Connect(function()
		setEnabled(not enabled, false)
	end))

	trackConn(powerBtn.MouseButton1Click:Connect(function()
		setEnabled(not enabled, false)
	end))

	local drawerOpen = false
	trackConn(expandBtn.MouseButton1Click:Connect(function()
		if not canUse() then
			pulseLockedCard(card, pillIcon)
			return
		end
		drawerOpen = not drawerOpen
		drawer.Visible = drawerOpen
		if drawerOpen then
			tween(card, { BackgroundColor3 = Theme.Hover, BackgroundTransparency = 0.25 }, 0.18)
		else
			tween(card, { BackgroundColor3 = Theme.Control, BackgroundTransparency = 0.3 }, 0.18)
		end
	end))

	local toggleRefreshers = {}

	for idx, ctrl in ipairs(subControls) do
		if ctrl.Type == "toggle" then
			local subRow = make("Frame", {
				BackgroundColor3 = Theme.Section,
				BackgroundTransparency = 0.28,
				Size = UDim2.new(1, 0, 0, 32),
				LayoutOrder = idx,
			}, drawer)
			corner(subRow, 10)
			pad(subRow, 10, 10, 0, 0)
			stroke(subRow, Theme.Stroke, 1, 0.45)

			make("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -54, 1, 0),
				Text = safeToString(ctrl.Label, "Option"),
				TextColor3 = WHITE,
				TextSize = fsz(10.5),
				Font = Enum.Font.GothamSemibold,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, subRow)

			local st = (ctrl.GetState and ctrl.GetState()) or (ctrl.Default == true)
			local tBtn = make("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = st and Theme.Accent or Theme.Off,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(46, 22),
				Text = "",
			}, subRow)
			corner(tBtn, 99)
			local tGlow = stroke(tBtn, Theme.Accent, 1.5, st and 0.4 or 1)

			local knob = make("Frame", {
				BackgroundColor3 = WHITE,
				Position = st and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.fromOffset(16, 16),
			}, tBtn)
			corner(knob, 99)

			local function drawToggle()
				tween(tBtn, { BackgroundColor3 = st and Theme.Accent or Theme.Off }, 0.14)
				tween(knob, { Position = st and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, 0.14)
				tGlow.Transparency = st and 0.4 or 1
			end

			-- [UX FIX] satu kartu hanya boleh satu mode ON: setelah klik, semua toggle
			-- di kartu ini baca ulang state aslinya.
			table.insert(toggleRefreshers, function()
				local now = ctrl.GetState and ctrl.GetState()
				if type(now) == "boolean" and now ~= st then
					st = now
					drawToggle()
				end
			end)

			trackConn(tBtn.MouseButton1Click:Connect(function()
				if not canUse() then
					pulseLockedCard(card, pillIcon)
					return
				end
				st = not st
				drawToggle()
				invokeCallback(ctrl.Key, st)
				for _, refresh in ipairs(toggleRefreshers) do
					pcall(refresh)
				end
			end))
		elseif ctrl.Type == "slider" then
			local minV = tonumber(ctrl.Min) or 0
			local maxV = tonumber(ctrl.Max) or 100
			if minV > maxV then minV, maxV = maxV, minV end
			if maxV <= minV then maxV = minV + 1 end
			local initVal = (ctrl.GetState and ctrl.GetState()) or ctrl.Default or minV
			local curV = safeClamp(tonumber(initVal) or minV, minV, maxV)

			local sRow = make("Frame", {
				BackgroundColor3 = Theme.Section,
				BackgroundTransparency = 0.28,
				Size = UDim2.new(1, 0, 0, 44),
				LayoutOrder = idx,
			}, drawer)
			corner(sRow, 10)
			pad(sRow, 10, 10, 6, 6)
			stroke(sRow, Theme.Stroke, 1, 0.45)

			make("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(0.65, 0, 0, 15),
				Text = safeToString(ctrl.Label, "Slider"),
				TextColor3 = WHITE,
				TextSize = fsz(10.5),
				Font = Enum.Font.GothamSemibold,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, sRow)

			local vLbl = make("TextLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0),
				Position = ctrl.StepButtons and UDim2.new(1, -62, 0, 0) or UDim2.new(1, 0, 0, 0),
				Size = ctrl.StepButtons and UDim2.new(0.5, 0, 0, 15) or UDim2.new(0.35, 0, 0, 15),
				Text = tostring(curV) .. safeToString(ctrl.Suffix, ""),
				TextColor3 = WHITE,
				TextSize = fsz(10),
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Right,
			}, sRow)

			local bar = make("TextButton", {
				AutoButtonColor = false,
				Text = "",
				BackgroundColor3 = Theme.Off,
				Position = UDim2.fromOffset(0, 22),
				Size = UDim2.new(1, 0, 0, 6),
			}, sRow)
			corner(bar, 99)

			local ratio = safeClamp((curV - minV) / (maxV - minV), 0, 1)
			local fill = make("Frame", {
				BackgroundColor3 = WHITE,
				Size = UDim2.new(ratio, 0, 1, 0),
				BorderSizePixel = 0,
			}, bar)
			corner(fill, 99)

			local dragging = false
			local function setCurVal(newVal)
				curV = safeClamp(newVal, minV, maxV)
				local r = safeClamp((curV - minV) / (maxV - minV), 0, 1)
				tween(fill, { Size = UDim2.new(r, 0, 1, 0) }, 0.08)
				vLbl.Text = tostring(curV) .. safeToString(ctrl.Suffix, "")
				invokeCallback(ctrl.Key, curV)
			end
			-- Sinkronkan slider waktu load/auto load config (tanpa memanggil callback).
			table.insert(PageSyncHooks, function()
				local now = ctrl.GetState and ctrl.GetState()
				if now == nil then return end
				local nv = safeClamp(tonumber(now) or curV, minV, maxV)
				if nv ~= curV then
					curV = nv
					local r = safeClamp((curV - minV) / (maxV - minV), 0, 1)
					tween(fill, { Size = UDim2.new(r, 0, 1, 0) }, 0.08)
					vLbl.Text = tostring(curV) .. safeToString(ctrl.Suffix, "")
				end
			end)
			local function updateVal(x)
				if not canUse() then pulseLockedCard(card, pillIcon); return end
				local a = safeClamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
				setCurVal(math.floor(minV + (maxV - minV) * a + 0.5))
			end

			-- [TOMBOL -/+] buat HP: ketuk untuk kurang/tambah, tidak perlu geser bar kecil.
			if ctrl.StepButtons then
				local step = tonumber(ctrl.Step) or 5
				local function mkStepBtn(txt, dx, delta)
					local b = make("TextButton", {
						AutoButtonColor = false,
						Text = txt,
						TextColor3 = WHITE,
						TextSize = fsz(14),
						Font = Enum.Font.GothamBold,
						BackgroundColor3 = Theme.Control,
						BackgroundTransparency = 0.15,
						Position = UDim2.new(1, dx, 0, -2),
						Size = UDim2.fromOffset(27, 20),
					}, sRow)
					corner(b, 7)
					stroke(b, Theme.Stroke, 1, 0.35)
					trackConn(b.Activated:Connect(function()
						if not canUse() then pulseLockedCard(card, pillIcon); return end
						setCurVal(curV + delta)
					end))
					return b
				end
				mkStepBtn("-", -58, -step)
				mkStepBtn("+", -29, step)
			end

			trackConn(bar.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					if not canUse() then pulseLockedCard(card, pillIcon); return end
					dragging = true
					updateVal(inp.Position.X)
				end
			end))
			trackConn(UserInputService.InputChanged:Connect(function(inp)
				if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
					updateVal(inp.Position.X)
				end
			end))
			trackConn(UserInputService.InputEnded:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end))
		end
	end

	-- Sinkronkan semua toggle di kartu ini waktu load/auto load config.
	table.insert(PageSyncHooks, function()
		for _, refresh in ipairs(toggleRefreshers) do pcall(refresh) end
	end)

	if defaultOn and canUse() then
		setEnabled(true, false)
	end

	return card
end

local function addLinkCard(parent, titleText, iconName, linkText, key)
	local cleanLink = safeToString(linkText, "")
	local card = make("Frame", {
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.28,
		Size = UDim2.new(1, 0, 0, 86),
		LayoutOrder = nextOrder(parent),
	}, parent)
	corner(card, 16)
	local cStroke = stroke(card, Theme.Stroke, 1.05, 0.4)
	pad(card, 12, 12, 10, 10)

	addIcon(card, iconName or "link", 14, WHITE, UDim2.fromOffset(0, 1))

	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -20, 0, 17),
		Text = safeToString(titleText, "LINK"),
		TextColor3 = WHITE,
		TextSize = fsz(11.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, card)

	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 18),
		Size = UDim2.new(1, 0, 0, 14),
		Text = cleanLink,
		TextColor3 = Theme.Muted,
		TextSize = fsz(9.5),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, card)

	local copyBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Accent,
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, 0, 0, 26),
		Text = "Copy Link",
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
	}, card)
	corner(copyBtn, 10)
	addHover(copyBtn, Theme.Accent, Theme.Hover, cStroke, WHITE)

	trackConn(copyBtn.MouseButton1Click:Connect(function()
		copyToClip(cleanLink)
		copyBtn.Text = "Copied"
		tween(copyBtn, { BackgroundColor3 = Theme.AccentDeep }, 0.16)
		invokeCallback(key or titleText, cleanLink)
		task.delay(1.2, function()
			if copyBtn and copyBtn.Parent then
				copyBtn.Text = "Copy Link"
				tween(copyBtn, { BackgroundColor3 = Theme.Accent }, 0.2)
			end
		end)
	end))
end

local function clearColumns()
	table.clear(DynamicVipHooks)
	table.clear(PageSyncHooks)
	lastVipHookState = nil
	for _, child in ipairs(GUIRefs.LeftColumn:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	for _, child in ipairs(GUIRefs.RightColumn:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
end

local function activateVipSession(cleanedKey, expClock, msg, totalDurationOverride)
	if cleanedKey and cleanedKey ~= "" then
		SharedEnv.HanxHubV4_UsedKeys[cleanedKey] = true
		State.Key = cleanedKey
	end
	State.IsVip = true
	State.RedeemLocked = true
	if expClock and expClock > os.clock() then
		State.ExpiresAt = expClock
		State.TotalDuration = math.max(1, tonumber(totalDurationOverride) or (expClock - os.clock()))
	else
		State.ExpiresAt = nil
		State.TotalDuration = nil
	end
	saveActiveVip(State.Key, State.ExpiresAt, State.TotalDuration)
	State.StatusMsg = safeToString(msg, "VIP saved • FREE & VIP unlocked")
	refreshEsp()
	tickVipState()
end

local function restoreSavedVipIfValid()
	local saved = loadSavedVip()
	if saved then
		activateVipSession(saved.key, saved.expClock, "VIP saved • EXP active", saved.totalDuration)
		return true
	end
	-- fallback: cek Supabase jika simpanan lokal hilang
	local ok, data = supabaseRpc("hanx_get_active_key", {
		p_roblox_username = LocalPlayer.Name,
	})
	if ok and type(data) == "table" and data.ok == true and data.key_code then
		local expClock = nil
		if data.expires_at then
			local ts = parseIsoToUnix(data.expires_at)
			if ts then
				local diff = ts - os.time()
				if diff > 0 then expClock = os.clock() + diff end
			end
		end
		if expClock then
			activateVipSession(string.upper(data.key_code), expClock, "VIP restored from server", data.days or 1)
			return true
		end
	end
	return false
end

local function verifyKeyAgainstWeb(rawKey)
	if State.IsVip == true or State.RedeemLocked == true then
		return false, "Key already redeemed & locked"
	end

	local cleaned = string.upper(string.match(safeToString(rawKey, ""), "^%s*(.-)%s*$") or "")
	if cleaned == "" then return false, "Key cannot be empty" end
	if SharedEnv.HanxHubV4_UsedKeys[cleaned] == true then
		return false, "Key already used (double redeem blocked)"
	end

	if LOCAL_TEST_ENABLED and cleaned == string.upper(LOCAL_TEST_KEY) then
		activateVipSession(cleaned, os.clock() + LOCAL_TEST_SEC, "Redeemed & saved • EXP countdown started", LOCAL_TEST_SEC)
		return true, State.StatusMsg
	end

	local ok, data = supabaseRpc("hanx_redeem_key", {
		p_key_code = cleaned,
		p_roblox_username = LocalPlayer.Name,
		p_single_use = true,
	})
	-- fallback ke endpoint lama jika RPC gagal
	if not ok or type(data) ~= "table" then
		ok, data = httpRequestJson(HANX_ENDPOINTS.verify_key, {
			key = cleaned,
			userId = LocalPlayer.UserId,
			username = LocalPlayer.Name,
		})
	end

	if ok and type(data) == "table" then
		local boundId = data.boundUserId or data.bound_user_id or data.ownerId or data.owner_id or data.usedByUserId or data.used_by_user_id
		if boundId ~= nil and tonumber(boundId) ~= nil and tonumber(boundId) ~= LocalPlayer.UserId then
			return false, "Key bound to another ID (1 key = 1 ID)"
		end

		local boundName = data.boundUsername or data.bound_username or data.ownerUsername or data.owner_username or data.boundName or data.bound_name
		if type(boundName) == "string" and boundName ~= "" and string.lower(boundName) ~= string.lower(LocalPlayer.Name) then
			return false, "Key bound to another username (" .. boundName .. ")"
		end

		local usedFlag = (data.alreadyUsed == true) or (data.already_used == true) or (data.used == true) or (string.lower(safeToString(data.status, "")) == "used")
		if usedFlag and safeToString(data.boundUserId or data.usedBy, "") ~= tostring(LocalPlayer.UserId) then
			return false, safeToString(data.message, "Key already used — double redeem blocked")
		end

		local expClock = extractExpiryClock(data)
		if expClock == -1 or data.expired == true or string.lower(safeToString(data.status, "")) == "expired" then
			clearSavedVip()
			return false, safeToString(data.message, "Key expired — redeem failed")
		end

		if isPayloadVipSuccess(data) or data.ok == true then
			activateVipSession(cleaned, expClock, data.message or "VIP redeemed, saved & locked to ID")
			return true, State.StatusMsg
		end

		return false, safeToString(data.message or data.error, "Invalid / expired / used key")
	end

	return false, "Cannot verify key with server"
end

local function runAutoActivate()
	local hasSaved = restoreSavedVipIfValid()
	task.spawn(function()
		local ok, data = httpRequestJson(HANX_ENDPOINTS.auto_activate, {
			userId = LocalPlayer.UserId,
			username = LocalPlayer.Name,
		})
		if unloaded or not isTokenValid() then return end
		if ok and type(data) == "table" then
			local expClock = extractExpiryClock(data)
			if expClock == -1 or data.expired == true or string.lower(safeToString(data.status, "")) == "expired" then
				-- Jangan hapus sesi VIP lokal yang masih berlaku hanya karena
				-- server auto-activate gagal atau menjawab expired.
				if not hasSaved then
					clearSavedVip()
					if State.IsVip then
						State.ExpiresAt = os.clock()
						tickVipState()
					end
				end
				return
			end
			if isPayloadVipSuccess(data) then
				local k = (type(data.key) == "string" and data.key ~= "") and string.upper(data.key) or State.Key
				activateVipSession(k, expClock, data.message or "Auto-activated & saved to ID")
				invokeCallback("Home / AutoActivate", data)
			elseif not hasSaved and not State.IsVip then
				clearSavedVip()
			end
		end
	end)
end

-- ================= CALLBACK SEMUA FITUR TERISI =================
Callbacks["Visuals / ESP"] = function(v)
	FeatureState.PlayerESP = (v == true)
	refreshEsp()
end
Callbacks["Visuals / KillerOutline"] = function(v)
	FeatureState.KillerOutline = (v == true) and isVipUnlocked()
	refreshEsp()
end

Callbacks["Killer / AutoParry"] = function(v)
	FeatureState.AutoParry = (v == true) and isVipUnlocked()
end
Callbacks["Killer / Tracker"] = function(v)
	FeatureState.Tracker = (v == true) and isVipUnlocked()
	if not FeatureState.Tracker and TrackerBillboard then
		TrackerBillboard.Enabled = false
	end
end

Callbacks["Misc / AntiAFK"] = function(v)
	FeatureState.AntiAFK = (v == true)
end

local antiLagOff, setGraphicsQuality, fullbrightOff
;(function()
-- ===== ANTI LAG (ringan: lampu, efek, tekstur, pohon) =====
-- Versi hemat: tiap objek diproses sekali, antrean diproses bertahap,
-- dan material part tidak diubah (dulu ini yang bikin lag saat execute).
local antiLagSaved = setmetatable({}, { __mode = "k" })
local antiLagQueue = {}
local antiLagDone = setmetatable({}, { __mode = "k" })
local antiLagConns = {}
local antiLagLighting = {}
local antiLagOn = false
local antiLagQualitySaved = nil
local antiLagUndo = {}

local ANTI_LAG_DECOR = {
	"tree", "palm", "pine", "oak", "leaves", "leaf", "foliage", "bush",
	"grass", "plant", "flower", "branch", "shrub", "hedge", "weed", "fern",
	"moss", "ivy", "vine", "cactus", "decor", "detail",
}

local function antiLagRemember(inst, prop, value)
	if not inst then return end
	local ok, current = pcall(function() return inst[prop] end)
	if not ok then return end
	local list = antiLagSaved[inst]
	if not list then
		list = {}
		antiLagSaved[inst] = list
	end
	for i = 1, #list do
		if list[i].prop == prop then return end
	end
	list[#list + 1] = { prop = prop, value = current }
	pcall(function() inst[prop] = value end)
end

-- Mode kuat untuk Boost FPS: material dibuat polos, pantulan & efek kamera dimatikan.
local boostMode = false
local function boostExtraClean(inst)
	if not inst then return end
	local ok, className = pcall(function() return inst.ClassName end)
	if not ok or type(className) ~= "string" then return end
	if className == "BlurEffect" or className == "BloomEffect" or className == "SunRaysEffect"
		or className == "DepthOfFieldEffect" then
		if not antiLagDone[inst] then
			antiLagDone[inst] = true
			antiLagRemember(inst, "Enabled", false)
		end
		return
	end
	if className ~= "Part" and className ~= "MeshPart" then return end
	pcall(function()
		local mat = inst.Material
		if mat ~= Enum.Material.SmoothPlastic and mat ~= Enum.Material.Glass then
			antiLagRemember(inst, "Material", Enum.Material.SmoothPlastic)
		end
	end)
	pcall(function()
		if inst.Reflectance ~= 0 then antiLagRemember(inst, "Reflectance", 0) end
	end)
end

local function antiLagClean(inst)
	if not inst then return end
	if boostMode then pcall(boostExtraClean, inst) end
	if antiLagDone[inst] then return end
	local ok, className = pcall(function() return inst.ClassName end)
	if not ok or type(className) ~= "string" then return end
	if className == "PointLight" or className == "SpotLight" or className == "SurfaceLight" then
		antiLagDone[inst] = true
		antiLagRemember(inst, "Enabled", false)
		return
	end
	if className == "ParticleEmitter" or className == "Fire" or className == "Smoke"
		or className == "Sparkles" or className == "Beam" or className == "Trail" then
		-- Jangan matikan efek rantai / hook supaya visual rantai tidak terlihat patah-patah.
		local visName = string.lower(safeToString(inst.Name, "") .. " " .. safeToString(inst.Parent and inst.Parent.Name, ""))
		if string.find(visName, "chain", 1, true) or string.find(visName, "rantai", 1, true)
			or string.find(visName, "hook", 1, true) or string.find(visName, "butcher", 1, true) then
			return
		end
		antiLagDone[inst] = true
		antiLagRemember(inst, "Enabled", false)
		return
	end
	if className == "Decal" or className == "Texture" or className == "SurfaceAppearance" then
		antiLagDone[inst] = true
		antiLagRemember(inst, "Transparency", 1)
		return
	end
	if className ~= "Part" and className ~= "MeshPart" and className ~= "WedgePart"
		and className ~= "CornerWedgePart" and className ~= "TrussPart" and className ~= "UnionOperation" then
		return
	end
	antiLagDone[inst] = true
	antiLagRemember(inst, "CastShadow", false)
	local lower = string.lower(safeToString(inst.Name, ""))
	local isDecor = false
	for i = 1, #ANTI_LAG_DECOR do
		if string.find(lower, ANTI_LAG_DECOR[i], 1, true) then
			isDecor = true
			break
		end
	end
	if not isDecor then
		local okMat, mat = pcall(function() return inst.Material end)
		if okMat and mat == Enum.Material.Grass then isDecor = true end
	end
	if isDecor then
		antiLagRemember(inst, "Transparency", 1)
	end
end

local function antiLagDrain()
	local i = 1
	local processed = 0
	while antiLagOn and i <= #antiLagQueue do
		antiLagClean(antiLagQueue[i])
		i += 1
		processed += 1
		if processed % 150 == 0 then
			task.wait()
			if not antiLagOn then return end
		end
	end
	antiLagQueue = {}
end

local function antiLagScan(root)
	if not root then return end
	local ok, list = pcall(function() return root:GetDescendants() end)
	if not ok or type(list) ~= "table" then return end
	for i = 1, #list do
		antiLagQueue[#antiLagQueue + 1] = list[i]
	end
end

local function antiLagLightingOn()
	local lighting = game:GetService("Lighting")
	if not lighting then return end
	for _, prop in ipairs({ "GlobalShadows", "ShadowSoftness", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }) do
		antiLagLighting[#antiLagLighting + 1] = { lighting, prop, lighting[prop] }
	end
	pcall(function()
		lighting.GlobalShadows = false
		lighting.ShadowSoftness = 0
		lighting.EnvironmentDiffuseScale = 0
		lighting.EnvironmentSpecularScale = 0
	end)
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		for _, prop in ipairs({ "WaterWaveSize", "WaterWaveSpeed", "WaterReflectance", "WaterTransparency" }) do
			antiLagLighting[#antiLagLighting + 1] = { terrain, prop, terrain[prop] }
		end
		pcall(function()
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterReflectance = 0
			terrain.WaterTransparency = 1
		end)
		pcall(function()
			local grassCol = terrain:GetMaterialColor(Enum.Material.Grass)
			local leafyCol = terrain:GetMaterialColor(Enum.Material.LeafyGrass)
			terrain:SetMaterialColor(Enum.Material.Grass, Color3.new(0, 0, 0))
			terrain:SetMaterialColor(Enum.Material.LeafyGrass, Color3.new(0, 0, 0))
			table.insert(antiLagUndo, function()
				pcall(function()
					terrain:SetMaterialColor(Enum.Material.Grass, grassCol)
					terrain:SetMaterialColor(Enum.Material.LeafyGrass, leafyCol)
				end)
			end)
		end)
	end
	for _, child in ipairs(lighting:GetChildren()) do
		local name = child.ClassName
		if name == "Atmosphere" or name == "Clouds" or name == "SunRaysEffect"
			or name == "BloomEffect" or name == "BlurEffect" or name == "DepthOfFieldEffect" then
			antiLagSaved[child] = { { prop = "Parent", value = child.Parent } }
			pcall(function() child.Parent = nil end)
		end
	end
end

antiLagOff = function()
	if not antiLagOn then return end
	antiLagOn = false
	pcall(function()
		local s = settings()
		if s and s.Rendering and antiLagQualitySaved then
			s.Rendering.QualityLevel = antiLagQualitySaved
		end
	end)
	antiLagQualitySaved = nil
	for _, conn in ipairs(antiLagConns) do pcall(function() conn:Disconnect() end) end
	table.clear(antiLagConns)
	antiLagQueue = {}
	for inst, list in pairs(antiLagSaved) do
		for _, item in ipairs(list) do
			pcall(function() inst[item.prop] = item.value end)
		end
	end
	table.clear(antiLagSaved)
	table.clear(antiLagDone)
	for _, item in ipairs(antiLagLighting) do
		pcall(function() item[1][item[2]] = item[3] end)
	end
	table.clear(antiLagLighting)
	for _, fn in ipairs(antiLagUndo) do pcall(fn) end
	table.clear(antiLagUndo)
end

-- Kualitas grafis Roblox diturunkan ke paling rendah (paling besar hematnya).
setGraphicsQuality = function(level)
	pcall(function()
		local s = settings()
		if s and s.Rendering then s.Rendering.QualityLevel = level end
	end)
	pcall(function()
		UserSettings():GetService("UserGameSettings").SavedQualityLevel = level
	end)
end

local function antiLagOnRun()
	if antiLagOn then return end
	antiLagOn = true
	pcall(function()
		local s = settings()
		if s and s.Rendering then antiLagQualitySaved = s.Rendering.QualityLevel end
	end)
	setGraphicsQuality(Enum.QualityLevel.Level01)
	antiLagLightingOn()
	antiLagScan(workspace)
	antiLagScan(game:GetService("Lighting"))
	table.insert(antiLagConns, workspace.DescendantAdded:Connect(function(inst)
		if antiLagOn then antiLagQueue[#antiLagQueue + 1] = inst end
	end))
	table.insert(antiLagConns, game:GetService("Lighting").DescendantAdded:Connect(function(inst)
		if antiLagOn then antiLagQueue[#antiLagQueue + 1] = inst end
	end))
	-- antrean diproses bertahap di background, tidak membekukan game
	table.insert(antiLagConns, task.spawn(function()
		while antiLagOn and not unloaded do
			if #antiLagQueue > 0 then
				antiLagDrain()
			end
			task.wait(0.4)
		end
	end))
end

Callbacks["Misc / AntiLag"] = function(v)
	FeatureState.AntiLag = (v == true)
	if FeatureState.AntiLag then
		if FeatureState.BoostFPS then
			FeatureState.BoostFPS = false
			boostMode = false
			if refreshToggleVisuals then pcall(refreshToggleVisuals) end
		end
		if FeatureState.HDMode then
			FeatureState.HDMode = false
			invokeCallback("Misc / HDMode", false)
		end
		antiLagOnRun()
	else
		if not FeatureState.BoostFPS then antiLagOff() end
	end
end

-- ===== BOOST FPS (FREE): anti lag versi kuat =====
Callbacks["Misc / BoostFPS"] = function(v)
	FeatureState.BoostFPS = (v == true)
	if FeatureState.BoostFPS then
		FeatureState.AntiLag = false
		if FeatureState.HDMode then
			FeatureState.HDMode = false
			invokeCallback("Misc / HDMode", false)
		end
		if refreshToggleVisuals then pcall(refreshToggleVisuals) end
		boostMode = true
		if antiLagOn then antiLagOff() end
		antiLagOnRun()
	else
		boostMode = false
		if not FeatureState.AntiLag then antiLagOff() end
	end
end

-- ===== PING BOOSTER (FREE): kurangi spike & naik-turun ping =====
local pingBoosterOn = false
local pingBoosterTask = nil
local pingSavedRadius = nil
local pingSavedPause = nil
local pingSavedFpsCap = nil

Callbacks["Misc / PingBooster"] = function(v)
	FeatureState.PingBooster = (v == true)
	if FeatureState.PingBooster then
		pingBoosterOn = true
		-- Radius streaming dikecilkan supaya game tidak mengunduh map terlalu banyak sekaligus.
		pcall(function()
			if workspace.StreamingEnabled then
				if pingSavedRadius == nil then
					local ok, cur = pcall(function() return workspace.StreamingTargetRadius end)
					if ok and type(cur) == "number" then pingSavedRadius = cur end
				end
				workspace.StreamingTargetRadius = 256
			end
		end)
		-- GC dikurangi frekuensinya supaya tidak ada jeda mendadak.
		pcall(function()
			local prev = collectgarbage("setpause", 400)
			if type(prev) == "number" then pingSavedPause = prev end
		end)
		-- Batasi FPS ke 60 supaya HP tidak panas dan ping lebih rata.
		pcall(function()
			if type(setfpscap) == "function" then
				if pingSavedFpsCap == nil and type(getfpscap) == "function" then
					local ok, cur = pcall(getfpscap)
					if ok and type(cur) == "number" then pingSavedFpsCap = cur end
				end
				setfpscap(60)
			end
		end)
		if pingBoosterTask == nil then
			pingBoosterTask = task.spawn(function()
				while pingBoosterOn and not unloaded do
					pcall(function()
						if workspace.StreamingEnabled and workspace.StreamingTargetRadius > 256 then
							workspace.StreamingTargetRadius = 256
						end
					end)
					pcall(function() collectgarbage("setpause", 400) end)
					task.wait(2)
				end
				pingBoosterTask = nil
			end)
		end
	else
		pingBoosterOn = false
		pcall(function()
			if pingSavedRadius ~= nil and workspace.StreamingEnabled then
				workspace.StreamingTargetRadius = pingSavedRadius
			end
		end)
		pingSavedRadius = nil
		pcall(function() collectgarbage("setpause", pingSavedPause or 200) end)
		pingSavedPause = nil
		pcall(function()
			if pingSavedFpsCap ~= nil and type(setfpscap) == "function" then
				setfpscap(pingSavedFpsCap)
			end
		end)
		pingSavedFpsCap = nil
	end
end

-- ===== FULLBRIGHT (terang penuh, tanpa kabut & bayangan) =====
local fullbrightSaved = nil
local fullbrightOn = false
local fullbrightConns = {}

local function fullbrightHide(child)
	if not child or child.Parent == nil then return end
	if not fullbrightSaved then fullbrightSaved = {} end
	fullbrightSaved.hidden = fullbrightSaved.hidden or {}
	fullbrightSaved.hidden[#fullbrightSaved.hidden + 1] = child
	pcall(function() child.Parent = nil end)
end

local function fullbrightApply()
	local lighting = game:GetService("Lighting")
	if not lighting then return end
	if not fullbrightSaved then
		fullbrightSaved = {}
		for _, prop in ipairs({ "Brightness", "ClockTime", "TimeOfDay", "Ambient", "OutdoorAmbient",
			"FogEnd", "FogStart", "FogColor", "GlobalShadows", "EnvironmentDiffuseScale",
			"EnvironmentSpecularScale", "ExposureCompensation" }) do
			local ok, val = pcall(function() return lighting[prop] end)
			if ok then fullbrightSaved[prop] = val end
		end
	end
	pcall(function()
		lighting.Brightness = 2
		lighting.ClockTime = 14
		lighting.TimeOfDay = "14:00:00"
		lighting.Ambient = Color3.fromRGB(255, 255, 255)
		lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		lighting.FogEnd = 1e6
		lighting.FogStart = 0
		lighting.GlobalShadows = false
		lighting.EnvironmentDiffuseScale = 1
		lighting.EnvironmentSpecularScale = 1
		lighting.ExposureCompensation = 0
	end)
	for _, child in ipairs(lighting:GetChildren()) do
		local cn = child.ClassName
		if cn == "Atmosphere" or cn == "Clouds" or cn == "Sky" or cn == "BloomEffect"
			or cn == "BlurEffect" or cn == "DepthOfFieldEffect" or cn == "SunRaysEffect"
			or cn == "ColorCorrectionEffect" then
			fullbrightHide(child)
		end
	end
end

fullbrightOff = function()
	if not fullbrightOn then return end
	fullbrightOn = false
	for _, conn in ipairs(fullbrightConns) do pcall(function() conn:Disconnect() end) end
	table.clear(fullbrightConns)
	local lighting = game:GetService("Lighting")
	if lighting and fullbrightSaved then
		for prop, val in pairs(fullbrightSaved) do
			if prop ~= "hidden" then pcall(function() lighting[prop] = val end) end
		end
		if fullbrightSaved.hidden then
			for _, child in ipairs(fullbrightSaved.hidden) do
				pcall(function() if child.Parent == nil then child.Parent = lighting end end)
			end
		end
	end
	fullbrightSaved = nil
end

Callbacks["Misc / Fullbright"] = function(v)
	FeatureState.Fullbright = (v == true)
	if FeatureState.Fullbright then
		fullbrightOn = true
		fullbrightApply()
		local lighting = game:GetService("Lighting")
		if lighting then
			table.insert(fullbrightConns, lighting.DescendantAdded:Connect(function(child)
				if not fullbrightOn then return end
				local cn = child.ClassName
				if cn == "Atmosphere" or cn == "Clouds" or cn == "Sky" or cn == "BloomEffect"
					or cn == "BlurEffect" or cn == "DepthOfFieldEffect" or cn == "SunRaysEffect"
					or cn == "ColorCorrectionEffect" then
					fullbrightHide(child)
				end
			end))
		end
	else
		fullbrightOff()
	end
end


end)()

-- ===== HD MODE (VIP): kebalikan anti lag, semua tekstur & grafis maksimal =====

local camDBDState = { fov = nil, minZoom = nil, maxZoom = nil, mode = nil, lean = 0, lastYaw = nil, smoothFov = nil }
Callbacks["Misc / CamDBDFov"] = function(v)
	FeatureState.CamDBDFov = safeClamp(tonumber(v) or 75, 50, 100)
end
Callbacks["Misc / CamDBDZoom"] = function(v)
	FeatureState.CamDBDZoom = safeClamp(tonumber(v) or 9, 4, 20)
end
Callbacks["Misc / CamDBDSideOffset"] = function(v)
	FeatureState.CamDBDSideOffset = safeClamp(tonumber(v) or 2.6, 0, 6)
end
Callbacks["Misc / CamDBDHeight"] = function(v)
	FeatureState.CamDBDHeight = safeClamp(tonumber(v) or 1.2, -2, 4)
end
Callbacks["Misc / CamDBDSide"] = function(v)
	FeatureState.CamDBDSide = (v == true) and 1 or -1
end
Callbacks["Misc / CamDBDLean"] = function(v)
	FeatureState.CamDBDLean = safeClamp(tonumber(v) or 0.35, 0, 1)
end
Callbacks["Misc / CamDBDFreeCursor"] = function(v)
	FeatureState.CamDBDFreeCursor = (v == true)
	pcall(function()
		if FeatureState.CamDBDFreeCursor then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserInputService.MouseIconEnabled = true
		else
			-- Saat dimatikan, kursor harus hilang lagi dan kembali ke tengah layar.
			UserInputService.MouseIconEnabled = false
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		end
	end)
end

local function camDBDCapture()
	local lp = LP
	camDBDState.mode = lp.CameraMode
	camDBDState.minZoom = lp.CameraMinZoomDistance
	camDBDState.maxZoom = lp.CameraMaxZoomDistance
	local cam = workspace.CurrentCamera
	camDBDState.fov = cam and cam.FieldOfView or 70
	camDBDState.smoothFov = cam and cam.FieldOfView or 70
	camDBDState.lean, camDBDState.lastYaw = 0, nil
end
local function camDBDRestore()
	pcall(function()
		LP.CameraMode = camDBDState.mode or Enum.CameraMode.Classic
		LP.CameraMinZoomDistance = camDBDState.minZoom or 0.5
		LP.CameraMaxZoomDistance = camDBDState.maxZoom or 400
		local cam = workspace.CurrentCamera
		if cam and camDBDState.fov then cam.FieldOfView = camDBDState.fov end
	end)
end
Callbacks["Misc / CamDBD"] = function(v)
	FeatureState.CamDBD = (v == true)
	if not FeatureState.CamDBD then
		camDBDRestore()
	else
		camDBDCapture()
	end
end
trackConn(RunService.RenderStepped:Connect(function(dt)
	-- [HEMAT FRAME / LUA PROTECT] kalau dua fitur mati, jangan sentuh UIS tiap frame.
	if not FeatureState.CamDBDFreeCursor and not FeatureState.CamDBD then return end
	if FeatureState.CamDBDFreeCursor then
		-- Jangan paksa saat tahan klik kanan (untuk putar kamera) agar tidak macet.
		if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then UserInputService.MouseBehavior = Enum.MouseBehavior.Default end
			if not UserInputService.MouseIconEnabled then UserInputService.MouseIconEnabled = true end
		end
	end
	if unloaded or not FeatureState.CamDBD then return end
	local cam = workspace.CurrentCamera
	local char = LP.Character
	if not (cam and char) then return end
	pcall(function()
		LP.CameraMode = Enum.CameraMode.Classic
		local z = safeClamp(tonumber(FeatureState.CamDBDZoom) or 9, 4, 20)
		LP.CameraMinZoomDistance = z
		LP.CameraMaxZoomDistance = z
		-- Ikuti FOV kamera player asli dengan sedikit jeda (smooth) supaya tidak kaget.
		local playerFov = cam.FieldOfView
		if not camDBDState.smoothFov then camDBDState.smoothFov = playerFov end
		local alpha = math.clamp((dt or 0.016) * 2.4, 0, 1)
		camDBDState.smoothFov = camDBDState.smoothFov + (playerFov - camDBDState.smoothFov) * alpha
		cam.FieldOfView = safeClamp(camDBDState.smoothFov, 30, 120)
		local lookVector = cam.CFrame.LookVector
		local yaw = math.atan2(lookVector.X, lookVector.Z)
		if camDBDState.lastYaw then
			local delta = yaw - camDBDState.lastYaw
			if delta > math.pi then delta -= 2 * math.pi end
			if delta < -math.pi then delta += 2 * math.pi end
			camDBDState.lean = camDBDState.lean * 0.85 + delta * 6
		end
		camDBDState.lastYaw = yaw
		local rightVec = cam.CFrame.RightVector
		local upVec = cam.CFrame.UpVector
		local side = (FeatureState.CamDBDSide == 1) and 1 or -1
		local offset = rightVec * (safeClamp(tonumber(FeatureState.CamDBDSideOffset) or 2.6, 0, 6) * side) + upVec * safeClamp(tonumber(FeatureState.CamDBDHeight) or 1.2, -2, 4)
		local leanRoll = math.clamp(camDBDState.lean, -1, 1) * math.rad(safeClamp(tonumber(FeatureState.CamDBDLean) or 0.35, 0, 1) * 4 * side)
		cam.CFrame = (cam.CFrame + offset) * CFrame.Angles(0, 0, leanRoll)
	end)
end))
	trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.K then
		local cb = Callbacks["Misc / CamDBDFreeCursor"]
		if type(cb) == "function" then cb(not (FeatureState.CamDBDFreeCursor == true)) else FeatureState.CamDBDFreeCursor = not (FeatureState.CamDBDFreeCursor == true) end
		pcall(refreshToggleVisuals)
	end
end))

table.insert(TOFCleanupHooks, function()
	FeatureState.CamDBDFreeCursor = false
	pcall(function()
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	end)
end)
;(function()
local hdSavedLevel = nil
Callbacks["Misc / HDMode"] = function(v)
	FeatureState.HDMode = (v == true) and isVipUnlocked()
	if FeatureState.HDMode then
		FeatureState.AntiLag = false
		antiLagOff()
		if FeatureState.BoostFPS then invokeCallback("Misc / BoostFPS", false) end
		if hdSavedLevel == nil then
			pcall(function()
				local s = settings()
				if s and s.Rendering then hdSavedLevel = s.Rendering.QualityLevel end
			end)
		end
		setGraphicsQuality(Enum.QualityLevel.Level10)
	else
		-- Saat HD Mode mati, kembalikan kualitas grafis seperti sebelumnya (bukan maksimal).
		if hdSavedLevel ~= nil then
			pcall(function()
				local s = settings()
				if s and s.Rendering then s.Rendering.QualityLevel = hdSavedLevel end
			end)
			hdSavedLevel = nil
		end
	end
end
end)()

table.insert(TOFCleanupHooks, function() antiLagOff() if fullbrightOff then fullbrightOff() end pcall(function() if type(Callbacks["Misc / PingBooster"]) == "function" then Callbacks["Misc / PingBooster"](false) end end) end)
;(function()
-- ===== SKIP LOADING (VIP) =====
FeatureState.SkipLoading = false
local skipHidden = {}
local skipBtnAt = {}
local skipScripts = {}
local function skipRestoreLoading()
	for inst, data in pairs(skipHidden) do
		pcall(function()
			if inst and inst.Parent then
				inst.Visible = data.visible
				inst.Enabled = data.enabled
			end
		end)
	end
	table.clear(skipHidden)
	for inst, wasEnabled in pairs(skipScripts) do
		pcall(function()
			if inst and inst.Parent then inst.Enabled = wasEnabled end
		end)
	end
	table.clear(skipScripts)
end

-- Script intro / cutscene dimatikan sementara saat skip aktif.
local function skipDisableIntroScripts()
	for _, root in ipairs({ LP:FindFirstChild("PlayerScripts"), LP:FindFirstChild("PlayerGui") }) do
		if root then
			pcall(function()
				for _, d in ipairs(root:GetDescendants()) do
					if d:IsA("LocalScript") and not skipScripts[d] then
						local n = string.lower(tostring(d.Name))
						if string.find(n, "intro", 1, true) or string.find(n, "cutscene", 1, true)
							or string.find(n, "cinematic", 1, true) or string.find(n, "splash", 1, true) then
							skipScripts[d] = d.Enabled
							d.Enabled = false
						end
					end
				end
			end)
		end
	end
end

-- Kamera dipegang hub tiap frame, jadi animasi kamera intro tidak bisa jalan.
local skipCamBound = false
local skipSpawnedAt = nil
local skipBindName = "HanxSkipCamera"

local function skipCameraStep()
	if unloaded or not FeatureState.SkipLoading then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
	if not hum then
		skipSpawnedAt = nil
		return
	end
	local now = os.clock()
	if not skipSpawnedAt then skipSpawnedAt = now end
	-- 8 detik pertama setelah karakter muncul, kamera dipegang penuh
	if root and (now - skipSpawnedAt) < 8 then
		cam.CameraType = Enum.CameraType.Scriptable
		local look = root.Position + Vector3.new(0, 1.2, 0)
		local dir = root.CFrame.LookVector
		cam.CFrame = CFrame.new(look - dir * 12 + Vector3.new(0, 3, 0), look)
		return
	end
	if cam.CameraSubject ~= hum then cam.CameraSubject = hum end
	if cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end
end

local function setSkipCamera(on)
	if on then
		if skipCamBound then return end
		skipCamBound = true
		skipSpawnedAt = nil
		pcall(function() RunService:UnbindFromRenderStep(skipBindName) end)
		pcall(function()
			RunService:BindToRenderStep(skipBindName, Enum.RenderPriority.Camera.Value + 20, skipCameraStep)
		end)
	elseif skipCamBound then
		skipCamBound = false
		skipSpawnedAt = nil
		pcall(function() RunService:UnbindFromRenderStep(skipBindName) end)
	end
end

Callbacks["Misc / SkipLoading"] = function(v)
	FeatureState.SkipLoading = (v == true) and isVipUnlocked()
	setSkipCamera(FeatureState.SkipLoading)
	if not FeatureState.SkipLoading then pcall(skipRestoreLoading) end
end

task.spawn(function()
	while not unloaded do
		task.wait(0.6)
		if FeatureState.SkipLoading and isVipUnlocked() then
			pcall(function()
				local pg = LP:FindFirstChildOfClass("PlayerGui")
				if not pg then return end
				-- 1. sembunyikan layar loading / intro / cinematic yang menutup game
				local charNow = LP.Character
				local humNow = charNow and charNow:FindFirstChildOfClass("Humanoid")
				local introTime = (humNow == nil)
				for _, g in ipairs(pg:GetChildren()) do
					if g:IsA("ScreenGui") then
						local n = string.lower(tostring(g.Name))
						local looksIntro = string.find(n, "load", 1, true) or string.find(n, "intro", 1, true)
							or string.find(n, "cinematic", 1, true) or string.find(n, "transition", 1, true)
							or string.find(n, "cutscene", 1, true) or string.find(n, "story", 1, true)
							or string.find(n, "location", 1, true) or string.find(n, "splash", 1, true)
							or string.find(n, "title", 1, true) or string.find(n, "mapname", 1, true)
							or string.find(n, "camera", 1, true) or string.find(n, "map", 1, true)
							or string.find(n, "info", 1, true) or string.find(n, "tip", 1, true)
							or string.find(n, "hint", 1, true) or string.find(n, "announce", 1, true)
							or string.find(n, "notif", 1, true)
						local isOurs = string.find(n, "hanx", 1, true) ~= nil
						-- saat karakter belum muncul, semua HUD disembunyikan supaya tidak ada animasi
						if not isOurs and (looksIntro or introTime) then
							if not skipHidden[g] then
								skipHidden[g] = { visible = g.Visible, enabled = g.Enabled, intro = introTime }
							end
							g.Visible = false
							g.Enabled = false
						end
					end
				end
				-- karakter sudah muncul: HUD yang tadi disembunyikan karena intro dikembalikan
				if not introTime then
					for inst, data in pairs(skipHidden) do
						if data.intro then
							pcall(function()
								if inst and inst.Parent then
									inst.Visible = data.visible
									inst.Enabled = data.enabled
								end
							end)
							skipHidden[inst] = nil
						end
					end
				end
				-- 1a. saat masih intro: tekan spasi dan klik, script intro dimatikan
				if introTime then
					local lastSpam = skipBtnAt.__spam or 0
					if (os.clock() - lastSpam) > 0.6 then
						skipBtnAt.__spam = os.clock()
						pcall(function()
							local vim = game:GetService("VirtualInputManager")
							vim:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
							vim:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
						end)
						skipDisableIntroScripts()
					end
				end
				-- 1b. lewati animasi kamera: kamera langsung ikut karakter sendiri
				local cam = workspace.CurrentCamera
				local char = LP.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if cam and hum then
					pcall(function()
						if cam.CameraSubject ~= hum then cam.CameraSubject = hum end
						if cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end
					end)
				end
				-- 2. tekan tombol skip / lewati / continue di mana saja
				-- 3. tekan tombol Ready / Start / Play, TAPI hanya di dalam GUI lobby / intermission
				for _, d in ipairs(pg:GetDescendants()) do
					if d:IsA("TextButton") and d.Visible then
						local t = string.lower(tostring(d.Name) .. " " .. tostring(d.Text or ""))
						local isSkip = string.find(t, "skip", 1, true) or string.find(t, "lewati", 1, true)
							or string.find(t, "continue", 1, true)
						local isReady = false
						if not isSkip and (string.find(t, "ready", 1, true) or string.find(t, "start", 1, true)
							or string.find(t, "play", 1, true)) then
							local par = d.Parent
							for _ = 1, 4 do
								if not par or par == pg then break end
								local pn = string.lower(tostring(par.Name))
								if string.find(pn, "lobby", 1, true) or string.find(pn, "intermission", 1, true)
									or string.find(pn, "waiting", 1, true) or string.find(pn, "ready", 1, true)
									or string.find(pn, "vote", 1, true) then
									isReady = true
									break
								end
								par = par.Parent
							end
						end
						if isSkip or isReady then
							local lastAt = skipBtnAt[d] or 0
							if (os.clock() - lastAt) > 1.5 then
								skipBtnAt[d] = os.clock()
								pcall(function()
									local conns = getconnections(d.MouseButton1Click)
									for _, c in ipairs(conns) do pcall(function() c:Fire() end) end
								end)
							end
						end
					end
				end
			end)
		end
	end
end)
	
end)()

-- ===== AUTO SKILL CHECK TRAP (BEAR TRAP) =====
-- Logic saja; atur lewat toggle hub atau getgenv().HanxTrap.Enabled / .Mode ("Legit"/"Instant").
;(function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local GS = game:GetService("GuiService")
	local VIM = game:GetService("VirtualInputManager")
	local LP = Players.LocalPlayer
	local isMob = UIS.TouchEnabled and not UIS.KeyboardEnabled

	local old = SharedEnv.HanxTrap
	if old and old.Stop then pcall(old.Stop) end
	local S = { Enabled = FeatureState.TrapSkill == true, Mode = FeatureState.TrapSkillMode or "Legit" }
	SharedEnv.HanxTrap = S

	local function findCheck()
		local pg = LP:FindFirstChildOfClass("PlayerGui")
		if not pg then return nil end
		for _, gn in ipairs({ "SkillCheckPromptGui", "SkillCheckPromptGui-con" }) do
			local root = pg:FindFirstChild(gn, true)
			if root and root.Enabled ~= false then
				local c = root:FindFirstChild("Check", true)
				if c and c.Visible then return c, pg end
			end
		end
	end

	local function press(pg)
		if isMob and pg then
			local btn = pg:FindFirstChild("check", true)
			if btn and btn:IsA("GuiObject") and btn.Visible then
				local p, s, ins = btn.AbsolutePosition, btn.AbsoluteSize, GS:GetGuiInset()
				local x, y = p.X + s.X / 2 + ins.X, p.Y + s.Y / 2 + ins.Y
				pcall(function()
					VIM:SendTouchEvent(8822, Enum.UserInputState.Begin.Value, x, y)
					task.wait(0.01)
					VIM:SendTouchEvent(8822, Enum.UserInputState.End.Value, x, y)
				end)
				if firesignal and btn:IsA("GuiButton") then pcall(function() firesignal(btn.MouseButton1Click) end) end
				return
			end
		end
		pcall(function()
			VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
			task.wait(0.01)
			VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
		end)
	end

	local function delta(a, b)
		local d = b - a
		if d > 180 then d = d - 360 elseif d < -180 then d = d + 360 end
		return d
	end

	-- apakah jarum lewat jendela [sp, ep] (derajat, boleh melewati 360) antara frame lalu dan sekarang
	local function crossed(prev, now, sp, ep)
		local function inside(r)
			if sp > ep then return r >= sp or r <= ep end
			return r >= sp and r <= ep
		end
		if inside(now) then return true end
		if prev == nil then return false end
		local d = delta(prev, now)
		local steps = math.abs(math.floor(d))
		if steps < 2 then return false end
		local step = d / steps
		for i = 1, steps do
			if inside((prev + step * i) % 360) then return true end
		end
		return false
	end

	local lastLine, lastPress, busy = nil, 0, false
	local conn = RunService.RenderStepped:Connect(function()
		if unloaded or not S.Enabled or busy then return end
		local check, pg = findCheck()
		if not check then lastLine = nil return end
		local line = check:FindFirstChild("Line", true)
		-- target skill check trap: TrapPerfect kalau tampil, kalau tidak TrapGoal
		local target = check:FindFirstChild("TrapPerfect", true)
		if not (target and target.Visible) then target = check:FindFirstChild("TrapGoal", true) end
		if not (line and target and target.Visible) then lastLine = nil return end

		local lr, tr = line.Rotation % 360, target.Rotation % 360
		local fire
		if S.Mode == "Instant" then
			pcall(function() line.Rotation = target.Rotation + 109 end)
			fire = true
		else
			fire = crossed(lastLine, lr, (tr + 102) % 360, (tr + 116) % 360)
		end
		lastLine = lr
		if fire and os.clock() - lastPress > 0.25 then
			busy, lastPress = true, os.clock()
			task.spawn(function()
				press(pg)
				task.wait(S.Mode == "Instant" and 0.35 or 0.08)
				busy, lastLine = false, nil
			end)
		end
	end)

	S.Stop = function() conn:Disconnect() end

	-- Bridge toggle hub ke logic trap.
	Callbacks["Survivor / TrapSkill"] = function(v)
		S.Enabled = (v == true)
		FeatureState.TrapSkill = S.Enabled
		lastLine, busy = nil, false
	end
	local function setTrapMode(mode)
		S.Mode = mode
		FeatureState.TrapSkillMode = mode
		lastLine, busy = nil, false
		refreshToggleVisuals()
	end
	Callbacks["Survivor / TrapLegit"] = function(v)
		setTrapMode("Legit")
	end
	Callbacks["Survivor / TrapInstant"] = function(v)
		if v == true then
			setTrapMode("Instant")
		else
			setTrapMode("Legit")
		end
	end
end)()

-- ===== FAST VAULT / ALWAYS VAULT / UNLIMITED VAULT =====
-- Logic saja; atur lewat toggle hub atau getgenv().HanxVault.Fast / .Always / .Unlimited.
;(function()
	local RS = game:GetService("ReplicatedStorage")
	local CS = game:GetService("CollectionService")

	local old = SharedEnv.HanxVault
	if old and old.Stop then pcall(old.Stop) end
	local S = {
		Enabled = FeatureState.VaultEnabled == true,
		Mode = FeatureState.VaultMode or "Fast",
		Unlimited = FeatureState.VaultUnlimited == true,
		Fast = false,
		Always = false,
	}
	SharedEnv.HanxVault = S
	-- Mode Fast dan Always tidak bisa aktif bersamaan; Unlimited ikut toggle utama.
	local function applyModes()
		local en = FeatureState.VaultEnabled == true
		local always = (FeatureState.VaultMode or "Fast") == "Always"
		S.Enabled = en
		S.Mode = FeatureState.VaultMode or "Fast"
		S.Fast = en and not always
		S.Always = en and always
		S.Unlimited = en and FeatureState.VaultUnlimited == true
	end
	applyModes()

	local patched, conn = {}, nil
	local function patch(tbl, key)
		if type(tbl) ~= "table" or type(tbl[key]) ~= "function" then return end
		for _, p in ipairs(patched) do
			if p.t == tbl and p.k == key then return end
		end
		local orig = tbl[key]
		tbl[key] = function(self, ...)
			if not (S.Fast or S.Always) then return orig(self, ...) end
			local ok, _, _, dist = pcall(orig, self, ...)
			if S.Always then return true, "ready", 5 end
			return true, "ready", (ok and dist) or 15
		end
		patched[#patched + 1] = { t = tbl, k = key, o = orig }
	end

	local function install()
		pcall(function()
			local sv = RS:WaitForChild("Modules", 5)
			sv = sv and sv:WaitForChild("Survivors", 5)
			if not sv then return end
			local vaultMod = sv:WaitForChild("SurvivorVault", 5)
			if vaultMod then patch(require(vaultMod), "evaluate") end
			local animMod = sv:WaitForChild("SurvivorAnimationsController", 5)
			if animMod then patch(require(animMod), "_validateFastVault") end
		end)
		if getgc then -- cadangan
			pcall(function()
				for _, t in ipairs(getgc(true)) do
					if type(t) == "table" and rawget(t, "evaluate") and rawget(t, "REPEAT_WINDOW_TIME") then
						patch(t, "evaluate")
					end
				end
			end)
		end
	end

	task.spawn(function()
		for _ = 1, 20 do
			if #patched >= 2 then break end
			install()
			task.wait(0.5)
		end
	end)

	-- Unlimited Vault: cabut tag Blocked yang ada + yang baru muncul
	conn = CS:GetInstanceAddedSignal("Blocked"):Connect(function(inst)
		if S.Unlimited then pcall(function() CS:RemoveTag(inst, "Blocked") end) end
	end)
	task.spawn(function()
		while SharedEnv.HanxVault == S do
			if S.Unlimited then
				for _, inst in ipairs(CS:GetTagged("Blocked")) do
					pcall(function() CS:RemoveTag(inst, "Blocked") end)
				end
			end
			task.wait(0.5)
		end
	end)

	-- Mode Fast: hapus animasi vault. Mode Always: animasi tetap jalan.
	local Players = game:GetService("Players")
	local animTask = task.spawn(function()
		local lp = Players.LocalPlayer
		local lastAnim, animConn = nil, nil
		local function stopVaultTrack(tr)
			local nm = ""
			pcall(function()
				local a = tr.Animation
				nm = string.lower(tostring((a and a.Name) or "") .. " " .. tostring(tr.Name or ""))
			end)
			if string.find(nm, "vault", 1, true) then pcall(function() tr:Stop(0) end) end
		end
		while SharedEnv.HanxVault == S do
			if S.Fast then
				local ch = lp and lp.Character
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				local animator = hum and hum:FindFirstChildOfClass("Animator")
				if animator and animator ~= lastAnim then
					if animConn then pcall(function() animConn:Disconnect() end) end
					lastAnim = animator
					animConn = animator.AnimationPlayed:Connect(function(tr)
						if S.Fast then stopVaultTrack(tr) end
					end)
				end
				if animator then
					local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
					if ok and type(tracks) == "table" then
						for _, tr in ipairs(tracks) do stopVaultTrack(tr) end
					end
				end
				task.wait(0.03)
			else
				if animConn then pcall(function() animConn:Disconnect() end) end
				animConn, lastAnim = nil, nil
				task.wait(0.2)
			end
		end
		if animConn then pcall(function() animConn:Disconnect() end) end
	end)

	S.Stop = function()
		if conn then conn:Disconnect() end
		if animTask then pcall(task.cancel, animTask) end
		for _, p in ipairs(patched) do pcall(function() p.t[p.k] = p.o end) end
		patched = {}
		if SharedEnv.HanxVault == S then SharedEnv.HanxVault = nil end
	end

	-- Bridge toggle hub ke logic vault.
	Callbacks["Survivor / VaultFast"] = function(v)
		FeatureState.VaultEnabled = (v == true)
		applyModes()
		refreshToggleVisuals()
	end
	Callbacks["Survivor / VaultModeFast"] = function(v)
		if v == true then
			FeatureState.VaultMode = "Fast"
		elseif FeatureState.VaultMode == "Fast" then
			FeatureState.VaultMode = "Always"
		end
		applyModes()
		refreshToggleVisuals()
	end
	Callbacks["Survivor / VaultModeAlways"] = function(v)
		if v == true then
			FeatureState.VaultMode = "Always"
		elseif FeatureState.VaultMode == "Always" then
			FeatureState.VaultMode = "Fast"
		end
		applyModes()
		refreshToggleVisuals()
	end
	Callbacks["Survivor / VaultUnlimited"] = function(v)
		FeatureState.VaultUnlimited = (v == true)
		applyModes()
		refreshToggleVisuals()
	end
end)()

-- ===== SILENT AIM BUTCHER (CHAIN THROW) =====
-- Logic saja; atur lewat toggle hub atau getgenv().HanxButcher.Enabled / .Prediction / .PredMultiplier / .Range / .Speed / .AimHeightOffset.
;(function()
	local Players = game:GetService("Players")
	local CS = game:GetService("CollectionService")
	local Teams = game:GetService("Teams")
	local RunService = game:GetService("RunService")
	local LP = Players.LocalPlayer

	local old = SharedEnv.HanxButcher
	if old and old.Stop then pcall(old.Stop) end
	local Cfg = {
		Enabled = FeatureState.ButcherVipEnabled == true,
		FreeEnabled = FeatureState.ButcherFreeEnabled == true,
		Prediction = FeatureState.ButcherPrediction ~= false,
		PredMultiplier = tonumber(FeatureState.ButcherPredMult) or 1.0,
		Range = tonumber(FeatureState.ButcherRange) or 50,
		Speed = tonumber(FeatureState.ButcherSpeed) or 140,
		AimHeightOffset = tonumber(FeatureState.ButcherAimHeight) or 0.5,
		LowHp = FeatureState.ButcherLowHp == true,
		AimHead = FeatureState.ButcherAimHead == true,
	}
	SharedEnv.HanxButcher = Cfg

	-- kecepatan datar (XZ) dihaluskan biar prediksi stabil
	local velCache = setmetatable({}, { __mode = "k" })
	local function smoothVel(hrp)
		local raw = hrp.AssemblyLinearVelocity
		local flat = Vector3.new(raw.X, 0, raw.Z)
		if flat.Magnitude > 50 then flat = flat.Unit * 50 end
		local c = velCache[hrp]
		if not c then velCache[hrp] = { v = flat }; return flat end
		local v = c.v:Lerp(flat, 0.5)
		if v.Magnitude < 0.5 then v = Vector3.zero end
		c.v = v
		return v
	end

	-- target yang masih bisa dilempar chain
	local function canLatch(char)
		if not char or not char.Parent then return false end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return false end
		for _, a in ipairs({ "Knocked", "IsHooked", "IsCarried", "IsCarrying", "Trapped" }) do
			if char:GetAttribute(a) then return false end
		end
		return true
	end

	local KILLER_WORDS = { "killer", "murderer", "hunter", "assassin", "slasher", "psycho", "enemy" }
	local function isSurvivor(plr)
		if plr == LP then return false end
		local team = plr.Team
		if team then
			local n = team.Name:lower()
			for _, w in ipairs(KILLER_WORDS) do
				if n:find(w, 1, true) then return false end
			end
			return true
		end
		return #Teams:GetTeams() > 0
	end

	local function getTarget(range, preferLowHp)
		local my = LP.Character
		local myRoot = my and my:FindFirstChild("HumanoidRootPart")
		if not myRoot then return nil end
		local best, bestD, bestHp = nil, range, math.huge
		local function check(char)
			if not char or char == my or not canLatch(char) then return end
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then return end
			local d = (root.Position - myRoot.Position).Magnitude
			if d > range then return end
			if preferLowHp then
				local hum = char:FindFirstChildOfClass("Humanoid")
				local hp = hum and hum.Health or math.huge
				if hp < bestHp then best, bestD, bestHp = root, d, hp end
			elseif d < bestD then
				best, bestD = root, d
			end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if isSurvivor(p) then check(p.Character) end
		end
		for _, bot in ipairs(CS:GetTagged("SurvivorBot")) do check(bot) end
		return best
	end

	-- ubah argumen ChainThrow: arg1 = Vector3 arah, atau arg3 = tabel {Origin, Direction}
	-- VIP: pakai semua setting. Free: aim dasar saja (tanpa prediksi, range 50, speed 140).
	local function redirect(args, isVip)
		local range = isVip and Cfg.Range or 50
		local speed = isVip and Cfg.Speed or 140
		local aimOff = isVip and Cfg.AimHeightOffset or 0.5
		local usePred = isVip and Cfg.Prediction and Cfg.PredMultiplier > 0
		local lowHp = isVip and Cfg.LowHp
		local aimHead = isVip and Cfg.AimHead
		local target = getTarget(range, lowHp)
		if not target then return false end
		local head = LP.Character and (LP.Character:FindFirstChild("Head") or LP.Character:FindFirstChild("HumanoidRootPart"))
		if not head then return false end

		local origin = head.Position
		local basePos = target.Position
		if aimHead then
			local tHead = target.Parent and target.Parent:FindFirstChild("Head")
			if tHead then basePos = tHead.Position end
		end
		local aim = basePos + Vector3.new(0, aimOff, 0)
		if usePred then
			local vel = smoothVel(target)
			-- 2 pass: hitung waktu tempuh, lead, lalu hitung ulang biar makin akurat.
			for _ = 1, 2 do
				local travel = math.min((aim - origin).Magnitude / math.max(speed, 1), 0.8)
				local lead = vel * travel * Cfg.PredMultiplier
				if lead.Magnitude > 20 then lead = lead.Unit * 20 end
				aim = basePos + Vector3.new(0, aimOff, 0) + lead
			end
		end
		local v = aim - origin
		if v.Magnitude < 0.001 then return false end
		local dir = v.Unit

		if typeof(args[1]) == "Vector3" then
			args[1] = dir
			return true
		end
		if type(args[1]) == "table" then
			if typeof(args[1].Origin) == "Vector3" then args[1].Origin = origin end
			if typeof(args[1].Direction) == "Vector3" then
				args[1].Direction = dir
				return true
			end
		end
		if type(args[3]) == "table" then
			if typeof(args[3].Origin) == "Vector3" then args[3].Origin = origin end
			if typeof(args[3].Direction) == "Vector3" then
				args[3].Direction = dir
				return true
			end
		end
		return false
	end

	-- Highlight putih ke target (sama seperti logic referensi).
	local highlight = Instance.new("Highlight")
	highlight.Name = "HanxButcherHighlight"
	highlight.FillColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = 0.6
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Adornee = nil
	pcall(function() highlight.Parent = workspace.CurrentCamera end)

	local alive = true
	local hooked = false

	task.spawn(function()
		while alive and highlight and highlight.Parent do
			local on = (Cfg.Enabled and isVipUnlocked()) or Cfg.FreeEnabled
			if on and not unloaded then
				local range = (Cfg.Enabled and isVipUnlocked()) and Cfg.Range or 50
				local t = getTarget(range)
				highlight.Adornee = t and t.Parent or nil
				task.wait(0.05)
			else
				highlight.Adornee = nil
				task.wait(0.5)
			end
		end
	end)

	local function installHook()
		if hooked then return end
		if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return end
		local okHook = pcall(function()
			local original
			original = hookmetamethod(game, "__namecall", (newcclosure or function(f) return f end)(function(self, ...)
				local mOk, method = pcall(getnamecallmethod)
				if not mOk then return original(self, ...) end
				local vipOn = Cfg.Enabled and isVipUnlocked()
				if alive and not unloaded and (vipOn or Cfg.FreeEnabled) and method == "FireServer" then
					local okC, cls, nm = pcall(function() return self.ClassName, self.Name end)
					if okC and cls == "RemoteEvent" and nm == "ChainThrow" then
						local args = table.pack(...)
						local ok, changed = pcall(redirect, args, vipOn)
						if ok and changed then
							if setnamecallmethod then setnamecallmethod(method) end
							return original(self, table.unpack(args, 1, args.n))
						end
					end
				end
				if setnamecallmethod then setnamecallmethod(method) end
				return original(self, ...)
			end))
		end)
		hooked = okHook
	end
	-- Hook baru dipasang saat fitur dinyalakan, supaya client yang tidak memakai tidak berat.

	Cfg.Stop = function()
		alive = false
		pcall(function() highlight:Destroy() end)
		for k in pairs(Cfg) do Cfg[k] = nil end
	end
	Cfg.Hooked = hooked

	-- Bridge toggle hub ke logic butcher.
	Callbacks["Killer / ButcherFree"] = function(v)
		Cfg.FreeEnabled = (v == true)
		FeatureState.ButcherFreeEnabled = Cfg.FreeEnabled
		if Cfg.FreeEnabled then installHook() end
	end
	Callbacks["Killer / ButcherVip"] = function(v)
		local on = (v == true) and isVipUnlocked()
		Cfg.Enabled = on
		FeatureState.ButcherVipEnabled = on
		if on then installHook() end
	end
	Callbacks["Killer / ButcherPredict"] = function(v)
		Cfg.Prediction = (v == true)
		FeatureState.ButcherPrediction = Cfg.Prediction
	end
	Callbacks["Killer / ButcherPredMult"] = function(v)
		Cfg.PredMultiplier = safeClamp(tonumber(v) or 10, 0, 30) / 10
		FeatureState.ButcherPredMult = Cfg.PredMultiplier
	end
	Callbacks["Killer / ButcherRange"] = function(v)
		Cfg.Range = safeClamp(tonumber(v) or 50, 10, 200)
		FeatureState.ButcherRange = Cfg.Range
	end
	Callbacks["Killer / ButcherSpeed"] = function(v)
		Cfg.Speed = safeClamp(tonumber(v) or 140, 50, 300)
		FeatureState.ButcherSpeed = Cfg.Speed
	end
	Callbacks["Killer / ButcherAimH"] = function(v)
		Cfg.AimHeightOffset = safeClamp((tonumber(v) or 1) / 2, -2, 3)
		FeatureState.ButcherAimHeight = Cfg.AimHeightOffset
	end
	Callbacks["Killer / ButcherLowHp"] = function(v)
		Cfg.LowHp = (v == true)
		FeatureState.ButcherLowHp = Cfg.LowHp
	end
	Callbacks["Killer / ButcherAimHead"] = function(v)
		Cfg.AimHead = (v == true) and isVipUnlocked()
		FeatureState.ButcherAimHead = Cfg.AimHead
	end
end)()

-- ===== SILENT VEIL (SPEAR THROW AUTO AIM) — FREE + VIP =====
-- Logic V1 penuh: history tracker, deteksi berdiri/interaksi, prediksi gerak,
-- solver ballistic 5 iterasi + gravitasi, charge time, viewDelay, trail, hook SpearThrow.
-- FREE : target hanya di dalam lingkaran FOV, prediksi zigzag dasar, ringan saat aktif.
-- VIP  : tanpa FOV, lock target via panel melayang (Auto / Nearest / pilih player),
--        tombak lebih cepat + prediksi agresif anti zigzag.
;(function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local UIS = game:GetService("UserInputService")
	local LP = Players.LocalPlayer
	local wrap = (type(newcclosure) == "function") and newcclosure or function(f) return f end
	local tr = function(s)
		local f = SharedEnv.HanxLangTranslate
		if type(f) == "function" then return f(s) end
		return s
	end

	local old = SharedEnv.HanxVeil
	if old and old.Stop then pcall(old.Stop) end

	local Cfg = {
		Enabled = FeatureState.VeilVipEnabled == true,
		FreeEnabled = FeatureState.VeilFreeEnabled == true,
		Predict = FeatureState.VeilVipPredict ~= false,
		Zigzag = FeatureState.VeilVipZig ~= false,
		Range = tonumber(FeatureState.VeilVipRange) or 500,
		Fov = tonumber(FeatureState.VeilVipFov) or 230,
		Speed = tonumber(FeatureState.VeilVipSpeed) or 280,
		Drop = tonumber(FeatureState.VeilVipDrop) or 0.5,
		ShowMarker = FeatureState.VeilVipMarker ~= false,
		ShowLine = FeatureState.VeilVipLine ~= false,
		Mode = "auto",
		LockedUserId = nil,
		LockedChar = nil,
	}
	SharedEnv.HanxVeil = Cfg

	local BAL = {
		SpawnOffset = 3,
		MinChargeTime = 0.3,
		FullChargeTime = 1,
		YVelClamp = 14,
		VelMagCap = 32,
		FreeFov = 230,
		FreeRange = 420,
		FreeSpeed = 215,
		TrailLife = 1.3,
	}

	local alive = true
	local hooked = false
	local target = nil
	local targetInfo = nil
	local tracker = { char = nil, samples = {} }
	local cleanupConns = {}
	local function addConn(c)
		table.insert(cleanupConns, c)
		return c
	end

	local function getGravity()
		local g = math.max(0, tonumber(workspace.Gravity) or 196.2)
		return Vector3.new(0, -g * math.clamp(tonumber(Cfg.Drop) or 0.5, 0, 1), 0)
	end

	local function getPingHalf()
		local ok, ping = pcall(function() return LP:GetNetworkPing() end)
		if ok and type(ping) == "number" and ping > 0 then
			return math.clamp(ping * 0.5, 0, 0.25)
		end
		return 0.035
	end

	local function clampVelY(v)
		return Vector3.new(v.X, math.clamp(v.Y, -BAL.YVelClamp, BAL.YVelClamp), v.Z)
	end

	local function isKillerChar(char)
		if char:GetAttribute("Role") == "Killer" or char:GetAttribute("IsKiller") == true or char:GetAttribute("IsMonster") == true then return true end
		local plr = Players:GetPlayerFromCharacter(char)
		if plr ~= nil then return plr.Team ~= nil and plr.Team.Name == "Killer" end
		local okT, tagged = pcall(function()
			local cs = game:GetService("CollectionService")
			return cs:HasTag(char, "Killer") or cs:HasTag(char, "KillerBot") or cs:HasTag(char, "Monster")
		end)
		if okT and tagged then return true end
		local killersFolder = workspace:FindFirstChild("Killers")
		if killersFolder and char:IsDescendantOf(killersFolder) then return true end
		local n = string.lower(safeToString(char.Name, ""))
		for _, kw in ipairs({ "killer", "zombie", "slasher", "stalker", "hunter", "monster", "abysswalker", "masked" }) do
			if string.find(n, kw, 1, true) then return true end
		end
		return false
	end

	local function isSurvivorBot(char)
		if not char or not char:IsA("Model") then return false end
		if isKillerChar(char) then return false end
		local okT, tagged = pcall(function()
			local cs = game:GetService("CollectionService")
			return cs:HasTag(char, "SurvivorBot") or cs:HasTag(char, "Survivor")
		end)
		if okT and tagged then return true end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return false end
		local n = string.lower(safeToString(char.Name, ""))
		if string.find(n, "killer", 1, true) then return false end
		return true
	end

	-- Cache bot/NPC: scan workspace maksimal tiap 0.7 detik supaya tidak lag saat fitur aktif.
	local botCache, botCacheAt = {}, 0
	local function refreshBots()
		local now = os.clock()
		if now - botCacheAt < 0.7 then return botCache end
		botCacheAt = now
		local list, seen = {}, {}
		local function add(d)
			if d and not seen[d] and isSurvivorBot(d) then
				seen[d] = true
				list[#list + 1] = d
			end
		end
		pcall(function()
			local cs = game:GetService("CollectionService")
			for _, bot in ipairs(cs:GetTagged("SurvivorBot")) do add(bot) end
		end)
		for _, folderName in ipairs({ "Characters", "NPCs", "Bots", "Entities", "Survivors" }) do
			local F = workspace:FindFirstChild(folderName)
			if F then
				for _, d in ipairs(F:GetChildren()) do add(d) end
			end
		end
		local count = 0
		for _, d in ipairs(workspace:GetChildren()) do
			if d:IsA("Model") and add(d) then
				count = count + 1
				if count >= 40 then break end
			end
		end
		botCache = list
		return list
	end

	local function candidates(isVip, range)
		local list = {}
		local camera = workspace.CurrentCamera
		if not camera then return list end
		local center = camera.ViewportSize / 2
		local myChar = LP.Character
		local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not myHRP then return list end
		local fovRadius = isVip and math.huge or math.clamp(tonumber(Cfg.Fov) or BAL.FreeFov, 100, 420)
		local function check(char)
			if not char or char == myChar then return end
			if isKillerChar(char) then return end
			local hum = char:FindFirstChildOfClass("Humanoid")
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not (hum and hum.Health > 0 and hrp) then return end
			if char:GetAttribute("Immobile") or char:GetAttribute("IsHooked") or char:GetAttribute("Knocked") then return end
			local dist = (hrp.Position - myHRP.Position).Magnitude
			if dist > range then return end
			local px, onScreen = 1e9, false
			local s, vis = camera:WorldToViewportPoint(hrp.Position)
			if vis and s.Z > 0 then
				onScreen = true
				px = (Vector2.new(s.X, s.Y) - center).Magnitude
			end
			if not isVip then
				if not onScreen then return end
				if px > fovRadius then return end
			end
			list[#list + 1] = { char = char, hrp = hrp, hum = hum, px = px, dist = dist, onScreen = onScreen }
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then check(plr.Character) end
		end
		for _, bot in ipairs(refreshBots()) do check(bot) end
		return list
	end

	local function findLocked()
		local char = Cfg.LockedChar
		local uid = Cfg.LockedUserId
		if uid then
			local plr = Players:GetPlayerByUserId(uid)
			if plr then char = plr.Character end
		end
		if not (char and char.Parent) then return nil end
		if isKillerChar(char) then return nil end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not (hum and hum.Health > 0 and hrp) then return nil end
		return char, hrp, hum
	end

	local function pick(list, mode)
		local n = #list
		if n == 0 then return nil end
		local best
		if mode == "nearest" then
			best = list[1]
			for i = 2, n do
				if list[i].dist < best.dist then best = list[i] end
			end
		else
			local bestOn
			for i = 1, n do
				local c = list[i]
				if c.onScreen and (not bestOn or c.px < bestOn.px) then bestOn = c end
			end
			if bestOn then
				best = bestOn
			else
				best = list[1]
				for i = 2, n do
					if list[i].dist < best.dist then best = list[i] end
				end
			end
		end
		if target and target ~= best.char then
			for i = 1, n do
				local c = list[i]
				if c.char == target then
					local a = (mode == "nearest") and c.dist or (c.onScreen and c.px or 1e8)
					local b = (mode == "nearest") and best.dist or (best.onScreen and best.px or 1e8)
					if a <= b + 8 then return c end
					break
				end
			end
		end
		return best
	end

	local function trackTarget(char, hrp)
		local now = os.clock()
		if tracker.char ~= char then tracker.char, tracker.samples = char, {} end
		local smp = tracker.samples
		smp[#smp + 1] = { t = now, p = hrp.Position }
		while #smp > 2 and now - smp[1].t > 0.9 do table.remove(smp, 1) end
	end

	local function windowVelocity(smp, window)
		local last = smp[#smp]
		local first = smp[1]
		for i = #smp, 1, -1 do
			if last.t - smp[i].t >= window then first = smp[i]; break end
		end
		local dt = last.t - first.t
		if dt < 0.03 then return nil end
		return (last.p - first.p) / dt
	end

	local INTERACT_ATTR = { "repair", "generator", "heal", "unhook", "rescu", "gate", "interact", "opening", "working", "search", "chest", "sabotage", "cleanse", "totem", "pickup" }
	local INTERACT_ANIM = { "repair", "generator", "heal", "unhook", "rescue", "gate", "search", "chest", "sabotage", "cleanse", "totem", "pickup" }

	local function isInteracting(char)
		local okA, attrs = pcall(function() return char:GetAttributes() end)
		if okA and type(attrs) == "table" then
			for name, value in pairs(attrs) do
				if value == true then
					local n = string.lower(tostring(name))
					if not (n:find("^can") or n:find("^has") or n:find("^allow")) then
						for _, key in ipairs(INTERACT_ATTR) do
							if n:find(key, 1, true) then return true end
						end
					end
				end
			end
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator then
			local okT, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
			if okT and type(tracks) == "table" then
				for _, t in ipairs(tracks) do
					local label = ""
					pcall(function()
						label = string.lower(tostring(t.Name) .. " " .. tostring(t.Animation and t.Animation.Name or ""))
					end)
					if label ~= "" then
						for _, key in ipairs(INTERACT_ANIM) do
							if label:find(key, 1, true) then return true end
						end
					end
				end
			end
		end
		return false
	end

	local function stationaryByHistory(char)
		local smp = tracker.samples
		if tracker.char ~= char or #smp < 6 then return false end
		local last = smp[#smp]
		local first
		for i = #smp, 1, -1 do
			if last.t - smp[i].t >= 0.5 then first = smp[i]; break end
		end
		if not first then return false end
		local d = last.p - first.p
		return Vector3.new(d.X, 0, d.Z).Magnitude < 0.9
	end

	-- Prediksi gerak: gabungkan window history pendek/panjang + velocity langsung.
	-- Saat zigzag agresif, window pendek + velocity langsung lebih dominan.
	local function estimateVelocity(char, hrp, aggressive)
		local live = hrp.AssemblyLinearVelocity or Vector3.zero
		local liveFlat = Vector3.new(live.X, 0, live.Z)
		local smp = tracker.samples
		if tracker.char == char and #smp >= 4 then
			local vLong = windowVelocity(smp, aggressive and 0.20 or 0.30)
			local vShort = windowVelocity(smp, aggressive and 0.09 or 0.14)
			local vNow = windowVelocity(smp, aggressive and 0.06 or 0.10) or vShort
			if vLong and vShort and vNow then
				local flatLong = Vector3.new(vLong.X, 0, vLong.Z)
				local flatShort = Vector3.new(vShort.X, 0, vShort.Z)
				local flatNow = Vector3.new(vNow.X, 0, vNow.Z)
				local noInput = false
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum then
					pcall(function() noInput = hum.MoveDirection.Magnitude < 0.05 end)
				end
				local vel
				if flatNow.Magnitude < 1.2 and liveFlat.Magnitude < 2 then
					vel = Vector3.zero
				elseif noInput and flatShort.Magnitude < 4 and liveFlat.Magnitude < 4 then
					vel = Vector3.zero
				elseif flatShort.Magnitude < flatLong.Magnitude * 0.45 and liveFlat.Magnitude < flatLong.Magnitude * 0.6 then
					vel = (vNow + live) * 0.5
				else
					local cosA = 1
					if flatLong.Magnitude > 1 and flatShort.Magnitude > 1 then
						cosA = flatLong.Unit:Dot(flatShort.Unit)
					end
					if aggressive then
						-- zigzag: ikuti arah terbaru secepat mungkin
						if liveFlat.Magnitude > 1 then
							vel = vNow * 0.35 + live * 0.65
						else
							vel = vLong * 0.15 + vShort * 0.85
						end
					elseif cosA < 0.5 and liveFlat.Magnitude > 1 and flatShort.Unit:Dot(liveFlat.Unit) > 0.5 then
						vel = (vNow + live) * 0.5
					else
						vel = vLong * 0.3 + vShort * 0.7
						if liveFlat.Magnitude > 2 then
							vel = vel * 0.6 + live * 0.4
						end
					end
				end
				if vel.Magnitude > BAL.VelMagCap then
					vel = vel.Unit * BAL.VelMagCap
				end
				return vel
			end
		end
		local fallback = live
		if fallback.Magnitude > BAL.VelMagCap then
			fallback = fallback.Unit * BAL.VelMagCap
		end
		return fallback
	end

	-- Solver ballistic: prediksi posisi target (termasuk zigzag), kompensasi ping,
	-- lalu hitung arah lempar dengan gravitasi map.
	-- Kecepatan lempar ditentukan server dari charge (maks sekitar 180). Arah saja yang kita kirim.
	-- Solver memakai model V1 yang sudah terbukti: maks 180, turun ke 150 saat jauh.
	local function solveThrow(targetChar, origin, chargeTime, isVip)
		local hrp = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
		if not hrp then return nil end
		local dist = (hrp.Position - origin).Magnitude
		local farFactor = math.clamp((dist - 45) / 35, 0, 1)
		local baseSpeed
		if isVip then
			baseSpeed = math.clamp(tonumber(Cfg.Speed) or 180, 60, 180)
		else
			baseSpeed = math.clamp(BAL.FreeSpeed, 60, 180)
		end
		local speed = baseSpeed + (math.min(150, baseSpeed) - baseSpeed) * farFactor
		local launchSpeed = math.clamp((chargeTime or BAL.FullChargeTime) * speed, 1, speed)
		local gVec = getGravity()
		local gMag = math.abs(gVec.Y)
		local latency = getPingHalf() + 0.07 + 0.07 * farFactor
		local aimPoint = hrp.Position + Vector3.new(0, 0.2, 0)

		local vel = Vector3.zero
		local doPredict = isVip and (Cfg.Predict ~= false) or (not isVip)
		local aggressive = isVip and (Cfg.Zigzag ~= false)
		if doPredict and not (isInteracting(targetChar) or stationaryByHistory(targetChar)) then
			vel = estimateVelocity(targetChar, hrp, aggressive)
		end
		local predMult = 1.1 + 0.3 * farFactor
		local predVel = clampVelY(vel * predMult)
		if predVel.Magnitude > BAL.VelMagCap then
			predVel = predVel.Unit * BAL.VelMagCap
		end

		local rel = aimPoint + predVel * latency - origin
		local t = math.max(0.04, rel.Magnitude / launchSpeed)
		local ballisticOK = true
		for _ = 1, 5 do
			local toTarget = aimPoint + predVel * (t + latency) - origin
			local hMag = Vector3.new(toTarget.X, 0, toTarget.Z).Magnitude
			local yOff = toTarget.Y
			local a = 0.25 * gMag * gMag
			local b = yOff * gMag - launchSpeed * launchSpeed
			local c = hMag * hMag + yOff * yOff
			local disc = b * b - 4 * a * c
			if gMag < 0.001 then
				t = math.max(0.04, toTarget.Magnitude / launchSpeed)
			elseif disc >= 0 then
				local r = (-b - math.sqrt(disc)) / (2 * a)
				if r > 0 then t = math.sqrt(r) else t = math.max(0.04, toTarget.Magnitude / launchSpeed) end
			else
				ballisticOK = false
				t = math.max(0.04, toTarget.Magnitude / launchSpeed)
				break
			end
		end

		local finalRel = (aimPoint + predVel * (t + latency)) - origin
		if not ballisticOK and gMag > 0.001 then
			local flat = Vector3.new(finalRel.X, 0, finalRel.Z)
			local flatDir = flat.Magnitude > 0.001 and flat.Unit or Vector3.new(0, 0, -1)
			local num = launchSpeed * launchSpeed - 2 * gMag * finalRel.Y
			local angle = num > 0 and math.atan(launchSpeed / math.sqrt(num)) or math.rad(45)
			local dir = (flatDir * math.cos(angle) + Vector3.new(0, math.sin(angle), 0)).Unit
			return dir, launchSpeed
		end
		local dirVec = (finalRel - 0.5 * gVec * t * t) / t
		if dirVec.Magnitude < 0.001 then return nil end
		return dirVec.Unit, launchSpeed
	end

	local function isSpearActive(char)
		if not char then return false end
		local morph = char:GetAttribute("MorphedKiller")
		if morph == "Veil" or char:GetAttribute("Veil") == true then return true end
		if char:GetAttribute("spearmode") == true or char:GetAttribute("VeilSpearEquipped") == true then return true end
		local spear = char:FindFirstChild("Spear")
		if spear then
			local inner = spear:FindFirstChild("Spear")
			if inner and inner:IsA("BasePart") then return inner.Transparency < 0.5 end
			return true
		end
		return false
	end

	local endAttackCache, endAttackAnims, endAttackSearched = nil, nil, false
	local function ensureChargeFn()
		local char = LP.Character
		local anims = char and char:FindFirstChild("Animations")
		if not anims then return end
		if type(getgc) ~= "function" or type(getupvalues) ~= "function" then return end
		if endAttackAnims ~= anims then
			endAttackAnims, endAttackCache, endAttackSearched = anims, nil, false
		end
		if endAttackCache or endAttackSearched then return end
		endAttackSearched = true
		pcall(function()
			for _, fn in ipairs(getgc()) do
				if type(fn) == "function" and (not islclosure or islclosure(fn)) then
					if debug.info(fn, "n") == "endAttack" and getfenv(fn).script == anims then
						endAttackCache = fn
						break
					end
				end
			end
		end)
	end

	local function getChargeTime()
		if not endAttackCache then return BAL.FullChargeTime end
		local ok, ups = pcall(getupvalues, endAttackCache)
		if ok and ups then
			local isThrown = ups[2] == true
			local startTime = tonumber(ups[9]) or 0
			if isThrown and startTime > 0 then
				return math.max(BAL.MinChargeTime, workspace:GetServerTimeNow() - startTime)
			end
		end
		return BAL.FullChargeTime
	end

	local viewDelayFn = nil
	task.spawn(function()
		for _ = 1, 16 do
			if not alive or unloaded or viewDelayFn then return end
			pcall(function()
				local mods = ReplicatedStorage:FindFirstChild("Modules")
				local world = mods and mods:FindFirstChild("World")
				local vis = world and world:FindFirstChild("ProjectileVisualsClient")
				if vis and vis:IsA("ModuleScript") then
					local m = require(vis)
					if m and type(m.viewDelay) == "function" then viewDelayFn = m.viewDelay end
				end
			end)
			task.wait(0.25)
		end
	end)

	-- Trail visual tombak (beam, hanya saat lempar).
	local function showTrail(origin, dir, speed)
		if typeof(origin) ~= "Vector3" or typeof(dir) ~= "Vector3" or dir.Magnitude < 0.01 then return end
		speed = tonumber(speed) or 200
		task.spawn(function()
			local gravity = getGravity()
			local v0 = dir.Unit * speed
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.RespectCanCollide = true
			local ignore = {}
			if LP.Character then ignore[#ignore + 1] = LP.Character end
			params.FilterDescendantsInstances = ignore

			local points = { origin }
			local prev = origin
			local steps, dt = 120, 0.0175
			for i = 1, steps do
				local tt = i * dt
				local nxt = origin + v0 * tt + 0.5 * gravity * tt * tt
				local delta = nxt - prev
				local stop = false
				if delta.Magnitude > 0.01 then
					local hit = workspace:Raycast(prev, delta, params)
					if hit then nxt = hit.Position; stop = true end
				end
				points[#points + 1] = nxt
				prev = nxt
				if stop then break end
			end
			if #points < 2 then return end

			local folder = Instance.new("Folder")
			folder.Name = "Hanx_SpearTrail"
			folder.Parent = workspace
			local terrain = workspace.Terrain
			local p0, p3 = points[1], points[#points]
			local totalTime = (#points - 1) * dt
			local quadraticControl = origin + v0 * (totalTime * 0.5)
			local c0 = p0 + (quadraticControl - p0) * (2 / 3)
			local c1 = p3 + (quadraticControl - p3) * (2 / 3)
			local function frameAt(pos, direction)
				local right = direction.Magnitude > 0.001 and direction.Unit or Vector3.xAxis
				local refUp = math.abs(right:Dot(Vector3.yAxis)) > 0.98 and Vector3.xAxis or Vector3.yAxis
				local back = right:Cross(refUp).Unit
				local up = back:Cross(right).Unit
				return CFrame.fromMatrix(pos, right, up, back)
			end
			local a0 = Instance.new("Attachment")
			a0.Name = "TrailStart"
			a0.Parent = terrain
			a0.WorldCFrame = frameAt(p0, c0 - p0)
			local a1 = Instance.new("Attachment")
			a1.Name = "TrailEnd"
			a1.Parent = terrain
			a1.WorldCFrame = frameAt(p3, c1 - p3)
			local function makeBeam(name, color, w0, w1, trans, emission)
				local b = Instance.new("Beam")
				b.Name = name
				b.Attachment0, b.Attachment1 = a0, a1
				b.CurveSize0 = (c0 - p0).Magnitude
				b.CurveSize1 = (c1 - p3).Magnitude
				b.Color = ColorSequence.new(color)
				b.LightEmission = emission
				b.LightInfluence = 0
				b.FaceCamera = true
				b.Segments = 48
				b.Width0, b.Width1 = w0, w1
				b.Transparency = NumberSequence.new(trans)
				b.Parent = folder
				return b
			end
			local glow = makeBeam("VeilGlow", Color3.fromRGB(135, 55, 255), 2.8, 1.8, 0.55, 1)
			local outline = makeBeam("VeilOutline", Color3.fromRGB(8, 6, 14), 1.5, 1.0, 0.08, 0.7)
			local core = makeBeam("VeilCore", Color3.fromRGB(205, 135, 255), 1.25, 0.85, 0.03, 1)
			local started = os.clock()
			while folder.Parent and alive and not unloaded do
				local alpha = (os.clock() - started) / BAL.TrailLife
				if alpha >= 1 then break end
				local function fade(base) return NumberSequence.new(math.clamp(base + alpha * (1 - base), 0, 1)) end
				glow.Transparency = fade(0.55)
				outline.Transparency = fade(0.08)
				core.Transparency = fade(0.03)
				RunService.Heartbeat:Wait()
			end
			if folder.Parent then folder:Destroy() end
			a0:Destroy()
			a1:Destroy()
		end)
	end

	local function applyPayload(payload, origin, dir, speed)
		payload.Origin = origin
		payload.Direction = dir
		if payload.Velocity ~= nil then payload.Velocity = dir * speed end
		if viewDelayFn then pcall(function() payload.ViewDelay = viewDelayFn(origin, dir) end) end
	end

	local function handleSpear(args, isVip)
		local camera = workspace.CurrentCamera
		local char = LP.Character
		if not (camera and char and isSpearActive(char)) then return nil end
		local targetChar = target
		local payload = type(args[1]) == "table" and args[1] or nil
		local origin
		if payload and typeof(payload.Origin) == "Vector3" then
			origin = payload.Origin
		elseif typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
			origin = args[1]
		elseif typeof(args[1]) == "Vector3" and type(args[2]) == "number" and typeof(args[3]) == "Vector3" then
			origin = args[3]
		else
			origin = camera.CFrame.Position + camera.CFrame.LookVector * BAL.SpawnOffset
		end

		local speedForm = payload == nil and typeof(args[1]) == "Vector3" and type(args[2]) == "number"
		local charge = speedForm and BAL.FullChargeTime or getChargeTime()
		local trailOrigin, trailDir, trailSpeed

		-- Free tidak boleh kena target di luar lingkaran FOV: cek ulang tepat sebelum lempar.
		local canHit = false
		if targetChar and targetChar.Parent then
			if isVip then
				canHit = true
			else
				local hrp = targetChar:FindFirstChild("HumanoidRootPart")
				if hrp then
					local s, vis = camera:WorldToViewportPoint(hrp.Position)
					if vis and s.Z > 0 then
						local fovR = math.clamp(tonumber(Cfg.Fov) or BAL.FreeFov, 100, 420)
						local px = (Vector2.new(s.X, s.Y) - camera.ViewportSize / 2).Magnitude
						canHit = px <= fovR
					end
				end
			end
		end

		if canHit then
			local dir, speed = solveThrow(targetChar, origin, charge, isVip)
			if dir then
				local redirected = false
				if payload then
					local ok = pcall(applyPayload, payload, origin, dir, speed)
					if ok then
						redirected = true
					else
						local clone = table.clone and table.clone(payload) or nil
						if clone and pcall(applyPayload, clone, origin, dir, speed) then
							args[1] = clone
							redirected = true
						end
					end
				elseif typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
					args[1], args[2] = origin, dir
					redirected = true
				elseif speedForm then
					args[1], args[2] = dir, speed
					redirected = true
				elseif typeof(args[1]) == "Vector3" then
					args[1] = dir
					redirected = true
				end
				if redirected then
					trailOrigin, trailDir, trailSpeed = origin, dir, speed
				end
			end
		end

		if not trailOrigin then
			if payload and typeof(payload.Direction) == "Vector3" then
				trailOrigin = origin
				trailDir = payload.Direction
				trailSpeed = typeof(payload.Velocity) == "Vector3" and payload.Velocity.Magnitude or 200
			elseif typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
				trailOrigin, trailDir = args[1], args[2]
				trailSpeed = 200
			end
		end
		return trailOrigin, trailDir, trailSpeed
	end

	local function installHook()
		if hooked then return end
		if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return end
		local okHook = pcall(function()
			local original
			original = hookmetamethod(game, "__namecall", wrap(function(self, ...)
				local mOk, method = pcall(getnamecallmethod)
				if not mOk then return original(self, ...) end
				local vipOn = Cfg.Enabled and isVipUnlocked()
				if alive and not unloaded and (vipOn or Cfg.FreeEnabled) and method == "FireServer" then
					local okC, nm = pcall(function() return self.Name end)
					if okC and type(nm) == "string" and string.lower(nm) == "spearthrow" then
						local notCaller = true
						pcall(function() notCaller = not (checkcaller and checkcaller()) end)
						if notCaller then
							local args = table.pack(...)
							local tO, tD, tS
							pcall(function() tO, tD, tS = handleSpear(args, vipOn) end)
							if setnamecallmethod then pcall(setnamecallmethod, method) end
							local ret = original(self, table.unpack(args, 1, args.n))
							if tO then task.defer(showTrail, tO, tD, tS) end
							return ret
						end
					end
				end
				if setnamecallmethod then pcall(setnamecallmethod, method) end
				return original(self, ...)
			end))
		end)
		hooked = okHook
	end

	-- ===== VISUAL: marker, garis target, lingkaran FOV =====
	local guiParent
	pcall(function() guiParent = (gethui and gethui()) or game:GetService("CoreGui") end)
	guiParent = guiParent or LP:WaitForChild("PlayerGui")

	local sg = Instance.new("ScreenGui")
	sg.Name = "HanxVeilVisuals"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = guiParent

	local VEIL_COLOR = Color3.fromRGB(120, 140, 255)

	local line = Instance.new("Frame")
	line.Name = "TargetLine"
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.BackgroundColor3 = VEIL_COLOR
	line.BackgroundTransparency = 0.25
	line.BorderSizePixel = 0
	line.Visible = false
	line.Parent = sg

	local marker = Instance.new("BillboardGui")
	marker.Name = "HanxVeilMarker"
	marker.AlwaysOnTop = true
	marker.LightInfluence = 0
	marker.ResetOnSpawn = false
	marker.Size = UDim2.fromOffset(48, 48)
	marker.Enabled = false
	local markerCircle = Instance.new("Frame")
	markerCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	markerCircle.Position = UDim2.fromScale(0.5, 0.5)
	markerCircle.Size = UDim2.fromScale(1, 1)
	markerCircle.BackgroundTransparency = 1
	markerCircle.BorderSizePixel = 0
	markerCircle.Parent = marker
	Instance.new("UICorner", markerCircle).CornerRadius = UDim.new(1, 0)
	local markerStroke = Instance.new("UIStroke")
	markerStroke.Color = VEIL_COLOR
	markerStroke.Thickness = 2
	markerStroke.Transparency = 0.05
	markerStroke.Parent = markerCircle
	local markerDot = Instance.new("Frame")
	markerDot.AnchorPoint = Vector2.new(0.5, 0.5)
	markerDot.Position = UDim2.fromScale(0.5, 0.5)
	markerDot.Size = UDim2.fromOffset(5, 5)
	markerDot.BackgroundColor3 = VEIL_COLOR
	markerDot.BorderSizePixel = 0
	markerDot.Parent = marker
	Instance.new("UICorner", markerDot).CornerRadius = UDim.new(1, 0)

	-- Kotak sudut untuk VIP: tengah kosong, hanya 4 bracket sudut (tanpa laser, tanpa lingkaran).
	local boxMarker = Instance.new("BillboardGui")
	boxMarker.Name = "HanxVeilBox"
	boxMarker.AlwaysOnTop = true
	boxMarker.LightInfluence = 0
	boxMarker.ResetOnSpawn = false
	boxMarker.Size = UDim2.fromOffset(56, 56)
	boxMarker.Enabled = false
	local function addBoxBar(anchor, pos, size)
		local bar = Instance.new("Frame")
		bar.AnchorPoint = anchor
		bar.Position = pos
		bar.Size = size
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = VEIL_COLOR
		bar.BackgroundTransparency = 0.05
		bar.Parent = boxMarker
		return bar
	end
	local BOX_LEN, BOX_THICK = 0.28, 2
	for _, corner in ipairs({
		{ Vector2.new(0, 0), UDim2.fromScale(0, 0) },
		{ Vector2.new(1, 0), UDim2.fromScale(1, 0) },
		{ Vector2.new(0, 1), UDim2.fromScale(0, 1) },
		{ Vector2.new(1, 1), UDim2.fromScale(1, 1) },
	}) do
		addBoxBar(corner[1], corner[2], UDim2.new(BOX_LEN, 0, 0, BOX_THICK))
		addBoxBar(corner[1], corner[2], UDim2.new(0, BOX_THICK, BOX_LEN, 0))
	end

	-- Lingkaran FOV untuk FREE
	local fovGui = Instance.new("ScreenGui")
	fovGui.Name = "HanxVeilFovCircle"
	fovGui.ResetOnSpawn = false
	fovGui.IgnoreGuiInset = true
	fovGui.DisplayOrder = 18
	fovGui.Parent = guiParent
	local fovRing = Instance.new("Frame")
	fovRing.Name = "FovRing"
	fovRing.AnchorPoint = Vector2.new(0.5, 0.5)
	fovRing.Position = UDim2.fromScale(0.5, 0.5)
	fovRing.BackgroundTransparency = 1
	fovRing.BorderSizePixel = 0
	fovRing.Visible = false
	fovRing.Parent = fovGui
	Instance.new("UICorner", fovRing).CornerRadius = UDim.new(1, 0)
	local fovStroke = Instance.new("UIStroke")
	fovStroke.Color = Color3.fromRGB(190, 115, 255)
	fovStroke.Thickness = 2
	fovStroke.Transparency = 0.15
	fovStroke.Parent = fovRing

	-- ===== FLOATING MINI LOCK TARGET (VIP, ramah HP, ikon Lucide/vektor) =====
	local lockState = { lockedName = nil, mode = "auto" }
	local lockGui = Instance.new("ScreenGui")
	lockGui.Name = "HanxVeilLock"
	lockGui.ResetOnSpawn = false
	lockGui.IgnoreGuiInset = true
	lockGui.DisplayOrder = 45
	lockGui.Parent = guiParent

	local PANEL_W, PANEL_H = 250, 332
	local floatBtn = Instance.new("TextButton")
	floatBtn.Name = "VeilFloatButton"
	floatBtn.AutoButtonColor = false
	floatBtn.Text = ""
	floatBtn.Size = UDim2.fromOffset(58, 58)
	floatBtn.BackgroundColor3 = Color3.fromRGB(24, 20, 42)
	floatBtn.BorderSizePixel = 0
	floatBtn.Visible = false
	floatBtn.Parent = lockGui
	Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)
	local floatGrad = Instance.new("UIGradient")
	floatGrad.Color = ColorSequence.new(Color3.fromRGB(120, 70, 240), Color3.fromRGB(60, 130, 255))
	floatGrad.Rotation = 135
	floatGrad.Parent = floatBtn
	local floatStroke = Instance.new("UIStroke")
	floatStroke.Color = Color3.fromRGB(200, 180, 255)
	floatStroke.Thickness = 1.5
	floatStroke.Transparency = 0.25
	floatStroke.Parent = floatBtn
	if type(addIcon) == "function" then addIcon(floatBtn, "crosshair", 26, Color3.fromRGB(255, 255, 255), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)) end
	local floatDot = Instance.new("Frame")
	floatDot.Name = "LockDot"
	floatDot.AnchorPoint = Vector2.new(0.5, 0.5)
	floatDot.Position = UDim2.new(1, -8, 1, -8)
	floatDot.Size = UDim2.fromOffset(13, 13)
	floatDot.BackgroundColor3 = Color3.fromRGB(90, 90, 110)
	floatDot.BorderSizePixel = 0
	floatDot.Visible = false
	floatDot.Parent = floatBtn
	Instance.new("UICorner", floatDot).CornerRadius = UDim.new(1, 0)
	local floatDotStroke = Instance.new("UIStroke")
	floatDotStroke.Color = Color3.fromRGB(24, 20, 42)
	floatDotStroke.Thickness = 2
	floatDotStroke.Parent = floatDot

	local panel = Instance.new("Frame")
	panel.Name = "VeilLockPanel"
	panel.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
	panel.BackgroundColor3 = Color3.fromRGB(17, 14, 28)
	panel.BackgroundTransparency = 0.04
	panel.BorderSizePixel = 0
	panel.Visible = false
	panel.Active = true
	panel.Parent = lockGui
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)
	local panelStroke = Instance.new("UIStroke")
	panelStroke.Color = Color3.fromRGB(120, 90, 230)
	panelStroke.Thickness = 1.2
	panelStroke.Transparency = 0.35
	panelStroke.Parent = panel
	local panelPad = Instance.new("UIPadding")
	panelPad.PaddingTop = UDim.new(0, 10)
	panelPad.PaddingBottom = UDim.new(0, 10)
	panelPad.PaddingLeft = UDim.new(0, 10)
	panelPad.PaddingRight = UDim.new(0, 10)
	panelPad.Parent = panel

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 34)
	header.BackgroundTransparency = 1
	header.Parent = panel
	local headIcon = Instance.new("Frame")
	headIcon.Size = UDim2.fromOffset(26, 26)
	headIcon.BackgroundColor3 = Color3.fromRGB(45, 34, 82)
	headIcon.BorderSizePixel = 0
	headIcon.Parent = header
	Instance.new("UICorner", headIcon).CornerRadius = UDim.new(0, 8)
	if type(addIcon) == "function" then addIcon(headIcon, "crosshair", 16, Color3.fromRGB(200, 185, 255), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)) end
	local headTitle = Instance.new("TextLabel")
	headTitle.BackgroundTransparency = 1
	headTitle.Position = UDim2.fromOffset(34, 0)
	headTitle.Size = UDim2.new(1, -70, 1, 0)
	headTitle.Text = "SILENT VEIL"
	headTitle.TextColor3 = Color3.fromRGB(240, 236, 255)
	headTitle.TextSize = 13
	headTitle.Font = Enum.Font.GothamBold
	headTitle.TextXAlignment = Enum.TextXAlignment.Left
	headTitle.Parent = header
	local closeBtn = Instance.new("TextButton")
	closeBtn.AutoButtonColor = false
	closeBtn.Text = ""
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.Position = UDim2.new(1, 0, 0.5, 0)
	closeBtn.Size = UDim2.fromOffset(30, 30)
	closeBtn.BackgroundColor3 = Color3.fromRGB(32, 27, 52)
	closeBtn.BorderSizePixel = 0
	closeBtn.Parent = header
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 9)
	if type(addIcon) == "function" then addIcon(closeBtn, "x", 14, Color3.fromRGB(200, 195, 220), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)) end

	local statusLabel = Instance.new("TextLabel")
	statusLabel.BackgroundTransparency = 1
	statusLabel.Position = UDim2.fromOffset(0, 38)
	statusLabel.Size = UDim2.new(1, 0, 0, 20)
	statusLabel.Text = ""
	statusLabel.TextColor3 = Color3.fromRGB(160, 150, 200)
	statusLabel.TextSize = 11
	statusLabel.Font = Enum.Font.Gotham
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.Parent = panel

	local modeRow = Instance.new("Frame")
	modeRow.Position = UDim2.fromOffset(0, 64)
	modeRow.Size = UDim2.new(1, 0, 0, 40)
	modeRow.BackgroundTransparency = 1
	modeRow.Parent = panel

	local function makeModeButton(text, iconName, xPos, xSize)
		local b = Instance.new("TextButton")
		b.AutoButtonColor = false
		b.Text = ""
		b.Position = UDim2.fromOffset(xPos, 0)
		b.Size = UDim2.new(xSize, 0, 1, 0)
		b.BackgroundColor3 = Color3.fromRGB(30, 25, 48)
		b.BorderSizePixel = 0
		b.Parent = modeRow
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(70, 60, 110)
		st.Thickness = 1
		st.Parent = b
		if type(addIcon) == "function" then addIcon(b, iconName, 15, Color3.fromRGB(215, 208, 240), UDim2.fromOffset(12, 0), Vector2.new(0, 0.5)) end
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.fromOffset(32, 0)
		lbl.Size = UDim2.new(1, -34, 1, 0)
		lbl.Text = text
		lbl.TextColor3 = Color3.fromRGB(235, 230, 250)
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = b
		return b, st
	end
	local autoBtn, autoStroke = makeModeButton("Auto", "navigation", 0, 0.485)
	local nearBtn, nearStroke = makeModeButton("Nearest", "locate-fixed", 0.515, 0.485)

	local unlockBtn = Instance.new("TextButton")
	unlockBtn.AutoButtonColor = false
	unlockBtn.Text = ""
	unlockBtn.Position = UDim2.fromOffset(0, 110)
	unlockBtn.Size = UDim2.new(1, 0, 0, 34)
	unlockBtn.BackgroundColor3 = Color3.fromRGB(52, 30, 60)
	unlockBtn.BorderSizePixel = 0
	unlockBtn.Visible = false
	unlockBtn.Parent = panel
	Instance.new("UICorner", unlockBtn).CornerRadius = UDim.new(0, 10)
	local unlockStroke = Instance.new("UIStroke")
	unlockStroke.Color = Color3.fromRGB(190, 100, 170)
	unlockStroke.Thickness = 1
	unlockStroke.Transparency = 0.3
	unlockStroke.Parent = unlockBtn
	if type(addIcon) == "function" then addIcon(unlockBtn, "lock-open", 15, Color3.fromRGB(255, 190, 230), UDim2.fromOffset(12, 0), Vector2.new(0, 0.5)) end
	local unlockLbl = Instance.new("TextLabel")
	unlockLbl.BackgroundTransparency = 1
	unlockLbl.Position = UDim2.fromOffset(32, 0)
	unlockLbl.Size = UDim2.new(1, -34, 1, 0)
	unlockLbl.Text = "Lepas Kunci"
	unlockLbl.TextColor3 = Color3.fromRGB(255, 220, 240)
	unlockLbl.TextSize = 12
	unlockLbl.Font = Enum.Font.GothamMedium
	unlockLbl.TextXAlignment = Enum.TextXAlignment.Left
	unlockLbl.Parent = unlockBtn

	local listLabel = Instance.new("TextLabel")
	listLabel.BackgroundTransparency = 1
	listLabel.Position = UDim2.fromOffset(2, 112)
	listLabel.Size = UDim2.new(1, -4, 0, 18)
	listLabel.Text = "SURVIVOR DI SERVER"
	listLabel.TextColor3 = Color3.fromRGB(135, 125, 180)
	listLabel.TextSize = 10
	listLabel.Font = Enum.Font.GothamBold
	listLabel.TextXAlignment = Enum.TextXAlignment.Left
	listLabel.Visible = true
	listLabel.Parent = panel

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "TargetList"
	scroll.Position = UDim2.fromOffset(0, 134)
	scroll.Size = UDim2.new(1, 0, 1, -134)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = Color3.fromRGB(130, 100, 230)
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarImageTransparency = 0.2
	scroll.Parent = panel
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 6)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = scroll

	local lockConns = {}

	local function setPanelsVisible()
		local vipOn = Cfg.Enabled and isVipUnlocked()
		floatBtn.Visible = vipOn
		if not vipOn then panel.Visible = false end
	end

	local function positionPanel()
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
		local bx = floatBtn.Position.X.Offset
		local by = floatBtn.Position.Y.Offset
		local px = bx - PANEL_W - 10
		if px < 8 then px = bx + 58 + 10 end
		if px + PANEL_W > vp.X - 8 then px = math.max(8, vp.X - PANEL_W - 8) end
		local py = math.clamp(by + 29 - PANEL_H / 2, 8, math.max(8, vp.Y - PANEL_H - 8))
		panel.Position = UDim2.fromOffset(px, py)
	end

	local function updateLockUI()
		local locked = Cfg.LockedUserId or Cfg.LockedChar
		if locked then
			local nm = lockState.lockedName or "Target"
			statusLabel.Text = tr("Terkunci") .. ": " .. nm
		else
			statusLabel.Text = (Cfg.Mode == "nearest") and tr("Mode: terdekat") or tr("Mode: otomatis")
		end
		unlockBtn.Visible = locked ~= nil
		listLabel.Position = UDim2.fromOffset(2, locked and 148 or 112)
		scroll.Position = UDim2.fromOffset(0, locked and 170 or 134)
		scroll.Size = UDim2.new(1, 0, 1, locked and -170 or -134)
		local autoOn = Cfg.Mode ~= "nearest"
		autoBtn.BackgroundColor3 = autoOn and Color3.fromRGB(64, 42, 130) or Color3.fromRGB(30, 25, 48)
		autoStroke.Color = autoOn and Color3.fromRGB(170, 130, 255) or Color3.fromRGB(70, 60, 110)
		autoStroke.Transparency = autoOn and 0 or 0.4
		nearBtn.BackgroundColor3 = (not autoOn) and Color3.fromRGB(64, 42, 130) or Color3.fromRGB(30, 25, 48)
		nearStroke.Color = (not autoOn) and Color3.fromRGB(170, 130, 255) or Color3.fromRGB(70, 60, 110)
		nearStroke.Transparency = (not autoOn) and 0 or 0.4
		floatDot.Visible = locked ~= nil
		floatDot.BackgroundColor3 = locked and Color3.fromRGB(70, 230, 140) or Color3.fromRGB(90, 90, 110)
		floatDotStroke.Parent = floatDot
	end

	local refreshList
	local function lockTo(char, displayName)
		if char then
			local plr = Players:GetPlayerFromCharacter(char)
			Cfg.LockedChar = char
			Cfg.LockedUserId = plr and plr.UserId or nil
			lockState.lockedName = displayName or (plr and plr.DisplayName) or char.Name
		else
			Cfg.LockedChar = nil
			Cfg.LockedUserId = nil
			lockState.lockedName = nil
		end
		updateLockUI()
		pcall(refreshList)
	end

	local function rebuildList()
		for _, c in ipairs(scroll:GetChildren()) do
			if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
		end
		local myChar = LP.Character
		local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
		local entries, seen = {}, {}
		local function consider(char)
			if not char or char == myChar or seen[char] then return end
			seen[char] = true
			if isKillerChar(char) then return end
			local hum = char:FindFirstChildOfClass("Humanoid")
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not (hum and hum.Health > 0 and hrp) then return end
			local plr = Players:GetPlayerFromCharacter(char)
			local dist = myHRP and math.floor((hrp.Position - myHRP.Position).Magnitude + 0.5) or 0
			entries[#entries + 1] = {
				char = char,
				name = plr and plr.DisplayName or char.Name,
				dist = dist,
			}
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then consider(plr.Character) end
		end
		for _, bot in ipairs(refreshBots()) do consider(bot) end
		table.sort(entries, function(a, b) return a.dist < b.dist end)
		if #entries == 0 then
			local empty = Instance.new("TextLabel")
			empty.Size = UDim2.new(1, 0, 0, 40)
			empty.BackgroundTransparency = 1
			empty.Text = tr("Belum ada survivor")
			empty.TextColor3 = Color3.fromRGB(120, 112, 160)
			empty.TextSize = 11
			empty.Font = Enum.Font.Gotham
			empty.Parent = scroll
			return
		end
		local lockedChar = Cfg.LockedChar
		if Cfg.LockedUserId then
			local plr = Players:GetPlayerByUserId(Cfg.LockedUserId)
			lockedChar = plr and plr.Character or lockedChar
		end
		for i, e in ipairs(entries) do
			local selected = (e.char == lockedChar)
			local row = Instance.new("TextButton")
			row.AutoButtonColor = false
			row.Text = ""
			row.LayoutOrder = i
			row.Size = UDim2.new(1, -4, 0, 42)
			row.BackgroundColor3 = selected and Color3.fromRGB(58, 40, 110) or Color3.fromRGB(28, 24, 44)
			row.BorderSizePixel = 0
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
			local rowStroke = Instance.new("UIStroke")
			rowStroke.Color = selected and Color3.fromRGB(170, 130, 255) or Color3.fromRGB(55, 48, 82)
			rowStroke.Thickness = 1
			rowStroke.Transparency = selected and 0 or 0.5
			rowStroke.Parent = row
			local avatar = Instance.new("Frame")
			avatar.AnchorPoint = Vector2.new(0, 0.5)
			avatar.Position = UDim2.fromOffset(8, 0)
			avatar.Position = UDim2.new(0, 8, 0.5, 0)
			avatar.Size = UDim2.fromOffset(28, 28)
			avatar.BackgroundColor3 = selected and Color3.fromRGB(90, 60, 175) or Color3.fromRGB(42, 36, 66)
			avatar.BorderSizePixel = 0
			avatar.Parent = row
			Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)
			if type(addIcon) == "function" then addIcon(avatar, "user", 15, Color3.fromRGB(220, 210, 255), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)) end
			local nameLbl = Instance.new("TextLabel")
			nameLbl.BackgroundTransparency = 1
			nameLbl.Position = UDim2.fromOffset(44, 0)
			nameLbl.Size = UDim2.new(1, -86, 1, 0)
			nameLbl.Text = e.name
			nameLbl.TextColor3 = Color3.fromRGB(238, 234, 250)
			nameLbl.TextSize = 12
			nameLbl.Font = Enum.Font.GothamMedium
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.Parent = row
			local distLbl = Instance.new("TextLabel")
			distLbl.BackgroundTransparency = 1
			distLbl.AnchorPoint = Vector2.new(1, 0.5)
			distLbl.Position = UDim2.new(1, -8, 0.5, 0)
			distLbl.Size = UDim2.fromOffset(40, 20)
			distLbl.Text = tostring(e.dist) .. "m"
			distLbl.TextColor3 = selected and Color3.fromRGB(190, 235, 210) or Color3.fromRGB(150, 140, 190)
			distLbl.TextSize = 11
			distLbl.Font = Enum.Font.GothamBold
			distLbl.TextXAlignment = Enum.TextXAlignment.Right
			distLbl.Parent = row
			if selected then
				local check = Instance.new("Frame")
				check.AnchorPoint = Vector2.new(1, 0.5)
				check.Position = UDim2.new(1, -52, 0.5, 0)
				check.Size = UDim2.fromOffset(16, 16)
				check.BackgroundTransparency = 1
				check.Parent = row
				if type(addIcon) == "function" then addIcon(check, "check", 14, Color3.fromRGB(110, 240, 170), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)) end
			end
			row.MouseButton1Click:Connect(function()
				lockTo(e.char, e.name)
			end)
		end
	end

	refreshList = function()
		if not panel.Visible then return end
		local ok, err = pcall(rebuildList)
		if not ok then pcall(function() statusLabel.Text = tr("Daftar target gagal dimuat") end) end
	end

	local function togglePanel()
		panel.Visible = not panel.Visible
		if panel.Visible then
			positionPanel()
			updateLockUI()
			refreshList()
		end
	end

	closeBtn.MouseButton1Click:Connect(function()
		panel.Visible = false
	end)
	autoBtn.MouseButton1Click:Connect(function()
		Cfg.Mode = "auto"
		if Cfg.LockedUserId or Cfg.LockedChar then lockTo(nil) end
		updateLockUI()
		refreshList()
	end)
	nearBtn.MouseButton1Click:Connect(function()
		Cfg.Mode = "nearest"
		if Cfg.LockedUserId or Cfg.LockedChar then lockTo(nil) end
		updateLockUI()
		refreshList()
	end)
	unlockBtn.MouseButton1Click:Connect(function()
		lockTo(nil)
	end)

	-- Drag tombol melayang (mouse + touch), tap = buka/tutup panel.
	local dragging, dragMoved, dragStart, startPos, placeInit = false, false, nil, nil, false
	floatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, dragMoved = true, false
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = floatBtn.Position
		end
	end)
	lockConns[#lockConns + 1] = UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local cur = Vector2.new(input.Position.X, input.Position.Y)
			local delta = cur - dragStart
			if delta.Magnitude > 8 then dragMoved = true end
			if dragMoved then
				local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
				local nx = math.clamp(startPos.X.Offset + delta.X, 6, math.max(6, vp.X - 64))
				local ny = math.clamp(startPos.Y.Offset + delta.Y, 6, math.max(6, vp.Y - 64))
				floatBtn.Position = UDim2.fromOffset(nx, ny)
				if panel.Visible then positionPanel() end
			end
		end
	end)
	lockConns[#lockConns + 1] = UIS.InputEnded:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			if not dragMoved then togglePanel() end
		end
	end)

	-- ===== LOOP UTAMA =====
	local lastListRefresh = 0
	local renderConn = RunService.RenderStepped:Connect(function()
		if not alive or unloaded then return end
		local camera = workspace.CurrentCamera
		if camera and not placeInit then
			placeInit = true
			local vp = camera.ViewportSize
			floatBtn.Position = UDim2.fromOffset(math.max(6, vp.X - 72), math.floor(vp.Y * 0.62))
		end
		local vipOn = Cfg.Enabled and isVipUnlocked()
		local freeOn = Cfg.FreeEnabled == true
		local active = vipOn or freeOn
		floatBtn.Visible = vipOn
		if not vipOn and panel.Visible then panel.Visible = false end
		fovRing.Visible = freeOn and not vipOn
		if fovRing.Visible then
			local size = math.clamp(tonumber(Cfg.Fov) or BAL.FreeFov, 100, 420) * 2
			fovRing.Size = UDim2.fromOffset(size, size)
		end
		if not active then
			if target or targetInfo then
				target, targetInfo = nil, nil
				marker.Enabled = false
				boxMarker.Enabled = false
				line.Visible = false
				tracker.char, tracker.samples = nil, {}
			end
			return
		end

		local isVip = vipOn
		local chosen
		if isVip then
			local lc, lhrp, lhum = findLocked()
			if (Cfg.LockedUserId or Cfg.LockedChar) and not lc then
				-- target lock hilang (mati/keluar): lepas otomatis
				Cfg.LockedUserId, Cfg.LockedChar, lockState.lockedName = nil, nil, nil
				updateLockUI()
				lc = nil
				if panel.Visible then refreshList() end
			end
			if lc then
				local myChar = LP.Character
				local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
				local dist = myHRP and (lhrp.Position - myHRP.Position).Magnitude or 0
				chosen = { char = lc, hrp = lhrp, hum = lhum, dist = dist, px = 0, onScreen = true }
			else
				local list = candidates(true, tonumber(Cfg.Range) or 500)
				chosen = pick(list, Cfg.Mode)
			end
		else
			local list = candidates(false, BAL.FreeRange)
			chosen = pick(list, "auto")
		end

		target = chosen and chosen.char or nil
		targetInfo = chosen
		if chosen then
			trackTarget(chosen.char, chosen.hrp)
			if isVip then
				-- VIP: kotak sudut, tengah kosong. Tanpa laser, tanpa lingkaran.
				marker.Enabled = false
				local bsize = math.clamp(46 + chosen.dist * 0.05, 46, 84)
				boxMarker.Size = UDim2.fromOffset(bsize, bsize)
				if boxMarker.Parent ~= chosen.hrp or boxMarker.Adornee ~= chosen.hrp then
					boxMarker.Parent = chosen.hrp
					boxMarker.Adornee = chosen.hrp
				end
				boxMarker.Enabled = Cfg.ShowMarker == true
			else
				boxMarker.Enabled = false
				local msize = math.clamp(42 + chosen.dist * 0.045, 42, 68)
				marker.Size = UDim2.fromOffset(msize, msize)
				if marker.Parent ~= chosen.hrp or marker.Adornee ~= chosen.hrp then
					marker.Parent = chosen.hrp
					marker.Adornee = chosen.hrp
				end
				marker.Enabled = true
			end
			line.Visible = false
		else
			marker.Enabled = false
			boxMarker.Enabled = false
			line.Visible = false
			tracker.char, tracker.samples = nil, {}
		end

		if panel.Visible then
			local now = os.clock()
			if now - lastListRefresh > 0.6 then
				lastListRefresh = now
				refreshList()
			end
		end
	end)

	-- ===== CALLBACKS =====
	Callbacks["Killer / VeilFree"] = function(v)
		Cfg.FreeEnabled = (v == true)
		FeatureState.VeilFreeEnabled = Cfg.FreeEnabled
	end
	Callbacks["Killer / VeilVip"] = function(v)
		local on = (v == true) and isVipUnlocked()
		Cfg.Enabled = on
		FeatureState.VeilVipEnabled = on
		if not on then
			Cfg.LockedUserId, Cfg.LockedChar, lockState.lockedName = nil, nil, nil
			panel.Visible = false
			floatBtn.Visible = false
			updateLockUI()
		end
	end
	Callbacks["Killer / VeilPredict"] = function(v)
		Cfg.Predict = (v == true)
		FeatureState.VeilVipPredict = Cfg.Predict
	end
	Callbacks["Killer / VeilZig"] = function(v)
		Cfg.Zigzag = (v == true)
		FeatureState.VeilVipZig = Cfg.Zigzag
	end
	Callbacks["Killer / VeilRange"] = function(v)
		Cfg.Range = safeClamp(tonumber(v) or 500, 30, 800)
		FeatureState.VeilVipRange = Cfg.Range
	end
	Callbacks["Killer / VeilFov"] = function(v)
		Cfg.Fov = safeClamp(tonumber(v) or 230, 100, 420)
		FeatureState.VeilVipFov = Cfg.Fov
	end
	Callbacks["Killer / VeilSpeed"] = function(v)
		Cfg.Speed = safeClamp(tonumber(v) or 280, 60, 400)
		FeatureState.VeilVipSpeed = Cfg.Speed
	end
	Callbacks["Killer / VeilDrop"] = function(v)
		Cfg.Drop = safeClamp((tonumber(v) or 5) / 10, 0, 1)
		FeatureState.VeilVipDrop = Cfg.Drop
	end
	Callbacks["Killer / VeilMarker"] = function(v)
		Cfg.ShowMarker = (v == true)
		FeatureState.VeilVipMarker = Cfg.ShowMarker
	end
	Callbacks["Killer / VeilLine"] = function(v)
		Cfg.ShowLine = (v == true)
		FeatureState.VeilVipLine = Cfg.ShowLine
	end

	installHook()
	updateLockUI()
	setPanelsVisible()

	-- loop ringan: scan fungsi charge hanya saat fitur aktif
	task.spawn(function()
		while alive and not unloaded do
			if (Cfg.Enabled and isVipUnlocked()) or Cfg.FreeEnabled then
				local ok, err = pcall(ensureChargeFn)
			end
			task.wait(0.9)
		end
	end)

	Cfg.Hooked = hooked
	Cfg.Stop = function()
		alive = false
		if renderConn then pcall(function() renderConn:Disconnect() end) end
		for _, c in ipairs(lockConns) do pcall(function() c:Disconnect() end) end
		for _, c in ipairs(cleanupConns) do pcall(function() c:Disconnect() end) end
		pcall(function() marker:Destroy() end)
		pcall(function() boxMarker:Destroy() end)
		pcall(function() sg:Destroy() end)
		pcall(function() fovGui:Destroy() end)
		pcall(function() lockGui:Destroy() end)
		for k in pairs(Cfg) do Cfg[k] = nil end
	end
end)()

-- ===== AUTO SKILL CHECK GENERATOR (HANX) =====
-- Logic HANX: zona sukses = Goal + 102..116 (sama seperti skill check trap).
-- Normal  : tekan saat garis masuk zona sukses.
-- Perfect : tekan saat garis di tengah zona (Goal + 107..111).
-- Instant : paksa garis ke Goal + 109, tekan, lalu tutup prompt (VIP).
local genState = {
	speedChar = nil,
	speedOrig = nil,
	instantBusy = false,
	lastTrigger = 0,
	hookOn = false,
	busy = false,
	prevVisible = false,
	check = nil,
	line = nil,
	goal = nil,
	action = nil,
	normal = { wasActive = false },
	perfect = { wasActive = false },
}

local GEN_TRIGGER_DELAY = 0.035
local GEN_SUCCESS_MIN, GEN_SUCCESS_MAX = 102, 116
local GEN_PERFECT_MIN, GEN_PERFECT_MAX = 107, 111

genState.refresh = function()
	pcall(function()
		local pg = (LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")) or PlayerGui
		if not pg then return end
		local gui = pg:FindFirstChild("SkillCheckPromptGui")
		if not gui then
			genState.check, genState.line, genState.goal = nil, nil, nil
			return
		end
		local chk = gui:FindFirstChild("Check")
		if chk then
			genState.check = chk
			genState.line = chk:FindFirstChild("Line")
			genState.goal = chk:FindFirstChild("Goal")
		end
		local surv = pg:FindFirstChild("Survivor-mob")
		if surv then
			local ctl = surv:FindFirstChild("Controls")
			if ctl then genState.action = ctl:FindFirstChild("action") end
		end
	end)
end

-- Prompt trap punya frame sendiri. Generator tidak boleh menyentuhnya.
genState.isTrapCheck = function(chk)
	if not chk then return false end
	local tp = chk:FindFirstChild("TrapPerfect", true)
	local tg = chk:FindFirstChild("TrapGoal", true)
	if tp and tp:IsA("GuiObject") and tp.Visible then return true end
	if tg and tg:IsA("GuiObject") and tg.Visible then return true end
	return false
end

genState.trigger = function()
	local now = os.clock()
	if (now - genState.lastTrigger) < GEN_TRIGGER_DELAY then return false end
	genState.lastTrigger = now
	pcall(function()
		local vim = game:GetService("VirtualInputManager")
		vim:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
		task.wait(0.01)
		vim:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
	end)
	local action = genState.action
	if action then
		pcall(function()
			if action:IsA("GuiButton") then action:Activate() end
		end)
		if type(firesignal) == "function" then
			pcall(function() firesignal(action.MouseButton1Down) end)
		end
	end
	return true
end

genState.inZone = function(lr, gr, lo, hi)
	local d = (lr - gr) % 360
	return d >= lo and d <= hi
end

genState.instant = function()
	local check, line, goal = genState.check, genState.line, genState.goal
	if not (check and line and goal and check.Parent and check.Visible) then return end
	pcall(function() line.Rotation = (tonumber(goal.Rotation) or 0) + 109 end)
	genState.trigger()
	task.delay(0.05, function()
		pcall(function()
			if check and check.Parent then check.Visible = false end
		end)
	end)
end

genState.reset = function()
	genState.busy = false
	genState.prevVisible = false
	genState.instantBusy = false
	genState.normal.wasActive = false
	genState.perfect.wasActive = false
end

genState.applySpeed = function(on)
	local char = LocalPlayer.Character
	if on and char then
		if genState.speedChar ~= char then
			if genState.speedChar and genState.speedOrig then
				pcall(function()
					genState.speedChar:SetAttribute("skillcheckspeed", genState.speedOrig.lower)
					genState.speedChar:SetAttribute("SkillCheckSpeed", genState.speedOrig.upper)
				end)
			end
			genState.speedChar = char
			genState.speedOrig = {
				lower = char:GetAttribute("skillcheckspeed"),
				upper = char:GetAttribute("SkillCheckSpeed"),
			}
		end
		local spd = math.clamp(tonumber(FeatureState.GenSkillSpeed) or 1, 1, 3)
		if genState.appliedSpd ~= spd or genState.appliedChar ~= char then
			genState.appliedSpd, genState.appliedChar = spd, char
			if spd <= 1 then
				pcall(function()
					char:SetAttribute("skillcheckspeed", genState.speedOrig and genState.speedOrig.lower)
					char:SetAttribute("SkillCheckSpeed", genState.speedOrig and genState.speedOrig.upper)
				end)
			else
				pcall(function() char:SetAttribute("skillcheckspeed", spd) end)
				pcall(function() char:SetAttribute("SkillCheckSpeed", spd) end)
			end
		end
	elseif genState.speedChar then
		local oldChar, oldVals = genState.speedChar, genState.speedOrig
		pcall(function()
			oldChar:SetAttribute("skillcheckspeed", oldVals and oldVals.lower)
			oldChar:SetAttribute("SkillCheckSpeed", oldVals and oldVals.upper)
		end)
		genState.speedChar, genState.speedOrig = nil, nil
		genState.appliedSpd, genState.appliedChar = nil, nil
	end
end

genState.installHook = function()
	if genState.hookOn then return end
	if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return end
	local nowHook = os.clock()
	if (nowHook - (genState.hookAt or 0)) < 3 then return end
	genState.hookAt = nowHook
	local ok = pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			-- [ARCEUS FIX] getnamecallmethod / checkcaller bisa error di layer protect executor
			local mOk, method = pcall(getnamecallmethod)
			if not mOk then return oldNamecall(self, ...) end
			if method == "FireServer" and FeatureState.GenSkill == true then
				local callerOk = true
				if type(checkcaller) == "function" then
					local cOk, cVal = pcall(checkcaller)
					callerOk = cOk and cVal == true
				end
				if not callerOk then
					local okName, name = pcall(function() return self.Name end)
					if okName and name then
						local n = string.lower(tostring(name))
						if string.find(n, "skillcheck", 1, true) or string.find(n, "skill check", 1, true) then
							local isFail = string.find(n, "fail", 1, true) ~= nil
							local isResult = string.find(n, "result", 1, true) or string.find(n, "valid", 1, true)
								or string.find(n, "success", 1, true)
							if isFail then
								local okP, parent = pcall(function() return self.Parent end)
								local valid = nil
								if okP and parent then
									valid = parent:FindFirstChild("Skillcheckvalidated") or parent:FindFirstChild("SkillCheckResultEvent")
								end
								if valid then
									return oldNamecall(valid, true)
								end
								return
							elseif isResult then
								local args = { ... }
								args[1] = true
								return oldNamecall(self, table.unpack(args))
							end
						end
					end
				end
			end
			return oldNamecall(self, ...)
		end)
	end)
	genState.hookOn = ok
end

genState.lastApplySpeed = nil
trackConn(RunService.RenderStepped:Connect(function()
	local gsOn = FeatureState.GenSkill == true
	if genState.lastApplySpeed ~= gsOn then
		genState.lastApplySpeed = gsOn
		genState.applySpeed(gsOn)
	end
	if unloaded or not FeatureState.GenSkill then
		genState.prevVisible = false
		genState.busy = false
		return
	end
	genState.installHook()
	-- refresh berkala: prompt bisa dibuat ulang tiap skill check
	local nowT = os.clock()
	if not (genState.check and genState.check.Parent) or (nowT - (genState.refreshAt or 0)) > 0.5 then
		genState.refreshAt = nowT
		genState.refresh()
	end
	local check, line, goal = genState.check, genState.line, genState.goal
	if not (check and line and goal and check.Parent) then
		genState.prevVisible = false
		return
	end
	if genState.isTrapCheck(check) then
		genState.prevVisible = false
		return
	end
	local visible = check.Visible
	if visible and not genState.prevVisible then
		genState.busy = false
	end
	genState.prevVisible = visible
	if not visible then return end

	if FeatureState.GenSkillMode == "Instant" and isVipUnlocked() then
		if not genState.instantBusy then
			genState.instantBusy = true
			genState.instant()
			task.delay(0.12, function() genState.instantBusy = false end)
		end
		return
	end
	if genState.busy then return end

	local lr = tonumber(line.Rotation) or 0
	local gr = tonumber(goal.Rotation) or 0
	local lo, hi = GEN_SUCCESS_MIN, GEN_SUCCESS_MAX
	if FeatureState.GenSkillMode == "Perfect" then
		lo, hi = GEN_PERFECT_MIN, GEN_PERFECT_MAX
	end
	if genState.inZone(lr, gr, lo, hi) then
		genState.busy = true
		genState.trigger()
		task.delay(0.07, function() genState.busy = false end)
	end
end))

Callbacks["Survivor / GenSkill"] = function(v)
	FeatureState.GenSkill = (v == true)
	genState.reset()
	genState.instantBusy = false
	if FeatureState.GenSkill then
		pcall(genState.installHook)
	end
end
Callbacks["Survivor / GenSkillSpeed"] = function(v)
	FeatureState.GenSkillSpeed = math.clamp(tonumber(v) or 1, 1, 3)
end
genState.setMode = function(mode)
	FeatureState.GenSkillMode = mode
	genState.reset()
	genState.instantBusy = false
	refreshToggleVisuals()
end
Callbacks["Survivor / GenNormal"] = function()
	genState.setMode("Normal")
end
Callbacks["Survivor / GenPerfect"] = function(v)
	if v == true then
		genState.setMode("Perfect")
	elseif FeatureState.GenSkillMode == "Perfect" then
		genState.setMode("Normal")
	end
end
Callbacks["Survivor / GenInstant"] = function(v)
	if v == true and isVipUnlocked() then
		genState.setMode("Instant")
	elseif FeatureState.GenSkillMode == "Instant" then
		genState.setMode("Normal")
	else
		refreshToggleVisuals()
	end
end

-- ===== REJOIN / SERVER HOP (FREE) =====
local rejoinBusy = false

-- Notifikasi "Teleport Failed" dari Roblox disembunyikan kalau bisa diakses.
local function hideTeleportPopup(duration)
	task.spawn(function()
		local stopAt = os.clock() + (duration or 12)
		while os.clock() < stopAt and not unloaded do
			pcall(function()
				local coreGui = game:GetService("CoreGui")
				for _, gui in ipairs(coreGui:GetChildren()) do
					if gui:IsA("ScreenGui") or gui:IsA("Folder") then
						local found = false
						for _, d in ipairs(gui:GetDescendants()) do
							if d:IsA("TextLabel") then
								local t = string.lower(safeToString(d.Text, ""))
								if string.find(t, "teleport failed", 1, true)
									or string.find(t, "attempted to teleport", 1, true) then
									found = true
									break
								end
							end
						end
						if found then
							pcall(function() gui.Enabled = false end)
							pcall(function() gui.Visible = false end)
						end
					end
				end
			end)
			task.wait(0.25)
		end
	end)
end

-- Cara 1: teleport ke server yang sama. Cara 2 dipakai kalau cara 1 ditolak game.
local function teleportToServer(jobId)
	if rejoinBusy then return end
	rejoinBusy = true
	hideTeleportPopup(14)
	local startJob = game.JobId
	if jobId and jobId ~= "" then
		pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer)
		end)
	end
	task.delay(5, function()
		if game.JobId ~= startJob then
			rejoinBusy = false
			return
		end
		-- game menolak teleport ke server tertentu, coba teleport biasa
		pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
		task.delay(5, function() rejoinBusy = false end)
	end)
end

Callbacks["Misc / Rejoin"] = function(v)
	if v ~= true then return end
	teleportToServer(game.JobId)
end

local function fetchPublicServers()
	local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
		.. "/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true"
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if not ok or type(body) ~= "string" or #body == 0 then return {} end
	local decOk, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not decOk or type(data) ~= "table" or type(data.data) ~= "table" then return {} end
	local list = {}
	for _, srv in ipairs(data.data) do
		if type(srv) == "table" and type(srv.id) == "string"
			and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 0) then
			table.insert(list, srv)
		end
	end
	return list
end

Callbacks["Misc / ServerHop"] = function(v)
	if v ~= true then return end
	task.spawn(function()
		local servers = fetchPublicServers()
		if #servers == 0 then
			teleportToServer(nil)
			return
		end
		teleportToServer(servers[math.random(1, #servers)].id)
	end)
end

Callbacks["Misc / ServerLow"] = function(v)
	if v ~= true then return end
	task.spawn(function()
		local servers = fetchPublicServers()
		if #servers == 0 then
			teleportToServer(nil)
			return
		end
		table.sort(servers, function(a, b) return (a.playing or 0) < (b.playing or 0) end)
		teleportToServer(servers[1].id)
	end)
end

Callbacks["Config / ResetPos"] = function()
	GUIRefs.Root.Position = UDim2.fromScale(0.5, 0.5)
	lockRootInsideScreen()
end
Callbacks["Config / CopyUserId"] = function()
	copyToClip(tostring(LocalPlayer.UserId))
end
Callbacks["Config / CopyBuyUrl"] = function()
	copyToClip(HANX_ENDPOINTS.website)
end

-- ============================================================================
-- -- HOME --
-- ============================================================================
--=====HOME & REDEEM KEY FREE/VIP======----
local function buildHome()
	local heroCard = make("Frame", {
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.28,
		Size = UDim2.new(1, 0, 0, 98),
	}, GUIRefs.LeftColumn)
	corner(heroCard, 16)
	stroke(heroCard, Theme.Stroke, 1.05, 0.4)
	pad(heroCard, 12, 12, 10, 10)

	createRoundedImage(heroCard, UDim2.fromOffset(58, 58), UDim2.fromOffset(0, 8), 14, HANX_ASSETS.logo_id, Enum.ScaleType.Crop, 2)

	GUIRefs.HeroTitleLabel = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(68, 2),
		Size = UDim2.new(1, -68, 0, 18),
		Text = "HANX HUB",
		TextColor3 = WHITE,
		TextSize = fsz(13.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, heroCard)
	GUIRefs.HeroTitleGradient = Instance.new("UIGradient")
	GUIRefs.HeroTitleGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 178, 198)),
		ColorSequenceKeypoint.new(0.32, Color3.fromRGB(165, 178, 198)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.68, Color3.fromRGB(165, 178, 198)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 178, 198)),
	})
	GUIRefs.HeroTitleGradient.Offset = Vector2.new(-0.6, 0)
	GUIRefs.HeroTitleGradient.Parent = GUIRefs.HeroTitleLabel

	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(68, 21),
		Size = UDim2.new(1, -68, 0, 22),
		Text = State.IsVip and "THANK YOU FOR CHOOSING HANX HUB — ALL UNLOCKED" or "THANK YOU FOR USING HANX HUB — FREE + VIP TIERS",
		TextColor3 = WHITE,
		TextSize = fsz(9),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	}, heroCard)

	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(68, 46),
		Size = UDim2.new(1, -68, 0, 26),
		Text = "Engine: Hanx Hub\nPlace ID: " .. tostring(game.PlaceId),
		TextColor3 = Theme.Muted,
		TextSize = fsz(9.5),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, heroCard)

	addLinkCard(GUIRefs.LeftColumn, "YOUTUBE", "play-circle", HANX_ENDPOINTS.youtube, "Home / CopyYoutube")

	local quickCard = make("Frame", {
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.28,
		Size = UDim2.new(1, 0, 0, 102),
	}, GUIRefs.LeftColumn)
	corner(quickCard, 16)
	stroke(quickCard, Theme.Stroke, 1.05, 0.4)
	pad(quickCard, 12, 12, 10, 10)

	addIcon(quickCard, "sparkles", 14, WHITE, UDim2.fromOffset(0, 1))
	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -20, 0, 17),
		Text = "SESSION & QUICK ACTIONS",
		TextColor3 = WHITE,
		TextSize = fsz(11.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, quickCard)

	local sessionInfo = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 32),
		Text = "Tier: FREE • Auto Load: OFF\nUser ID: " .. tostring(LocalPlayer.UserId),
		TextColor3 = Theme.Muted,
		TextSize = fsz(9.5),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	}, quickCard)

	local copyIdBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Control,
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 0, 26),
		Text = "Copy User ID",
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
	}, quickCard)
	corner(copyIdBtn, 10)
	local copyIdStroke = stroke(copyIdBtn, Theme.Stroke, 1, 0.4)
	addHover(copyIdBtn, Theme.Control, Theme.Hover, copyIdStroke, WHITE)

	trackConn(copyIdBtn.MouseButton1Click:Connect(function()
		copyToClip(tostring(LocalPlayer.UserId))
		copyIdBtn.Text = "ID Copied"
		task.delay(1.2, function()
			if copyIdBtn and copyIdBtn.Parent then
				copyIdBtn.Text = "Copy User ID"
			end
		end)
	end))

	table.insert(DynamicVipHooks, function(isVip, _, remSec)
		if not sessionInfo or not sessionInfo.Parent then return end
		local autoStr = FeatureState.AutoLoadEnabled and ("ON (" .. safeToString(FeatureState.AutoLoadSlotName, "default") .. ")") or "OFF"
		local tierStr = isVip and ("VIP" .. ((remSec and remSec > 0) and (" • " .. formatDuration(remSec)) or "")) or "FREE"
		sessionInfo.Text = "Tier: " .. tierStr .. " • Auto Load: " .. autoStr .. "\nUser ID: " .. tostring(LocalPlayer.UserId)
	end)

	addLinkCard(GUIRefs.RightColumn, "DISCORD", "message-square", HANX_ENDPOINTS.discord, "Home / CopyDiscord")
	addLinkCard(GUIRefs.RightColumn, "WEBSITE", "globe", HANX_ENDPOINTS.website, "Home / CopyWebsite")

	local redeemCard = make("Frame", {
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.28,
		Size = UDim2.new(1, 0, 0, 138),
	}, GUIRefs.RightColumn)
	corner(redeemCard, 16)
	local redeemStroke = stroke(redeemCard, Theme.Stroke, 1.05, 0.4)
	pad(redeemCard, 12, 12, 10, 10)

	addIcon(redeemCard, "key-round", 14, WHITE, UDim2.fromOffset(0, 1))
	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -20, 0, 17),
		Text = "REDEEM KEY",
		TextColor3 = WHITE,
		TextSize = fsz(11.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, redeemCard)

	local keyInput = make("TextBox", {
		ClearTextOnFocus = false,
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.25,
		Position = UDim2.fromOffset(0, 25),
		Size = UDim2.new(1, 0, 0, 30),
		PlaceholderText = "HANX-XXXX-XXXX",
		PlaceholderColor3 = Theme.Muted,
		Text = State.Key,
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
		TextEditable = not State.RedeemLocked,
	}, redeemCard)
	corner(keyInput, 10)
	local keyInputStroke = stroke(keyInput, Theme.Stroke, 1, 0.42)

	trackConn(keyInput.Focused:Connect(function()
		tween(keyInput, { BackgroundColor3 = Theme.Hover }, 0.16)
		tween(keyInputStroke, { Color = WHITE, Transparency = 0.2 }, 0.16)
	end))
	trackConn(keyInput.FocusLost:Connect(function()
		tween(keyInput, { BackgroundColor3 = Theme.Control }, 0.2)
		tween(keyInputStroke, { Color = Theme.Stroke, Transparency = 0.42 }, 0.2)
	end))

	local redeemBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = State.RedeemLocked and Theme.AccentDeep or Theme.Accent,
		Position = UDim2.fromOffset(0, 61),
		Size = UDim2.new(1, 0, 0, 30),
		Text = State.RedeemLocked and "LOCKED • REDEEMED" or "Redeem VIP Key",
		TextColor3 = WHITE,
		TextSize = fsz(11),
		Font = Enum.Font.GothamBold,
	}, redeemCard)
	corner(redeemBtn, 10)

	local statusSub = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 96),
		Size = UDim2.new(1, 0, 0, 17),
		Text = State.StatusMsg,
		TextColor3 = Theme.Muted,
		TextSize = fsz(9),
		Font = Enum.Font.GothamSemibold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, redeemCard)

	local isBusy = false
	local function syncHomeVip(isVip, expiringSoon, remSec, pulse)
		if not redeemCard or not redeemCard.Parent then return end
		keyInput.TextEditable = (not State.RedeemLocked) and (not isBusy)
		if expiringSoon then
			local secLabel = string.format("%.1fs", math.max(0, remSec or 0))
			redeemStroke.Color = WHITE
			redeemBtn.BackgroundColor3 = pulse and Theme.Accent or Theme.AccentDeep
			redeemBtn.TextColor3 = WHITE
			redeemBtn.Text = "LOCKED • EXP " .. secLabel
			statusSub.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)("EXPIRING IN " .. secLabel)
			statusSub.TextColor3 = WHITE
		elseif isVip then
			redeemStroke.Color = WHITE
			tween(redeemBtn, { BackgroundColor3 = Theme.AccentDeep }, 0.2)
			redeemBtn.TextColor3 = WHITE
			redeemBtn.Text = "LOCKED • SAVED VIP"
			statusSub.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)((remSec and remSec > 0) and ("VIP SAVED • EXP: " .. formatDuration(remSec)) or State.StatusMsg)
			statusSub.TextColor3 = WHITE
		elseif not isBusy then
			redeemStroke.Color = Theme.Stroke
			tween(redeemBtn, { BackgroundColor3 = Theme.Accent }, 0.2)
			redeemBtn.TextColor3 = WHITE
			redeemBtn.Text = "Redeem VIP Key"
			statusSub.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)(State.StatusMsg)
			statusSub.TextColor3 = Theme.Muted
		end
	end

	table.insert(DynamicVipHooks, syncHomeVip)
	syncHomeVip(State.IsVip, State.ExpiringSoon, State.ExpiresAt and (State.ExpiresAt - os.clock()) or nil, true)

	trackConn(redeemBtn.MouseButton1Click:Connect(function()
		if State.IsVip == true or State.RedeemLocked == true or isBusy then return end
		isBusy = true
		local raw = keyInput.Text or ""
		redeemBtn.Text = "Verifying..."
		statusSub.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)("Checking ID bind, EXP & usage...")
		statusSub.TextColor3 = WHITE
		task.spawn(function()
			local ok, msg = verifyKeyAgainstWeb(raw)
			isBusy = false
			if not redeemBtn or not redeemBtn.Parent then return end
			State.StatusMsg = msg
			if not ok then
				statusSub.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)(msg)
				statusSub.TextColor3 = WHITE
				redeemBtn.Text = "Redeem VIP Key"
				tween(redeemBtn, { BackgroundColor3 = Theme.Accent }, 0.2)
				redeemBtn.TextColor3 = WHITE
			else
				tickVipState()
			end
			invokeCallback("Home / RedeemKey", { key = State.Key, valid = ok, message = msg })
		end)
	end))
end

-- ============================================================================
-- ======= HANX HUB: FULL VISUALS (ACCURATE GEN + SPECTRUM COLOR + MERGED) =====
-- ============================================================================
--=====FULL VISUALS & ESP FREE======----
local Workspace = workspace

local HanxFullVisuals = {
	SurvivorEsp     = false,
	KillerEsp       = false,
	ShowNameDist    = true,
	ShowStatusHooks = false,
	OutlineOnly     = true,
	PlayerMaxDist   = 500,
	SurvivorColor   = Color3.fromRGB(64, 224, 208),
	KillerColor     = Color3.fromRGB(255, 55, 55),

	GeneratorEsp    = false,
	ShowGenProgress = true,
	GenColor        = Color3.fromRGB(255, 255, 255),

	Pallet          = false,
	Vault           = false,
	SCP             = false,
	BearTrap        = false,
	Distance        = 500,
	Transparency    = 0.7,

	Colors = {
		Pallet   = Color3.fromRGB(60, 255, 255),
		Window   = Color3.fromRGB(60, 255, 255),
		SCP      = Color3.fromRGB(255, 0, 255),
		BearTrap = Color3.fromRGB(180, 120, 255),
	},

	PlayerHighlights = {},
	PlayerTags       = {},
	GenHighlights    = setmetatable({}, { __mode = "k" }),
	GenLabels        = setmetatable({}, { __mode = "k" }),
	CachedGenerators = {},
	ESPObjects       = {},
	CachedSCP        = {},
	CachedPallet     = {},
	CachedTrap       = {},
	WindowObjects    = {},
	TrapHighlights   = setmetatable({}, { __mode = "k" }),

	CacheReady   = false,
	Elapsed      = 0,
	LastScan     = 0,
	GenLastScan  = 0,
	TrapLastScan = 0,
	Initialized  = false,
}

local _VisualConnections = {}
local function trackVisualConn(conn)
	if conn then
		table.insert(_VisualConnections, conn)
	end
	return conn
end

local function isVisualStale()
	return unloaded or not isTokenValid()
end

local function destroySafe(inst)
	if inst and inst.Parent then
		pcall(function() inst:Destroy() end)
	end
end

local function isValidObj(obj)
	return typeof(obj) == "Instance" and obj.Parent ~= nil
end

local function isInsideMap(inst)
	if not isValidObj(inst) then return false end
	local map = Workspace:FindFirstChild("Map")
	if not map then return inst:IsDescendantOf(Workspace) end
	return inst:IsDescendantOf(map)
end

local function isBearTrapObj(obj)
	if not isValidObj(obj) then return false end
	local name = string.lower(safeToString(obj.Name, ""))
	name = string.gsub(name, "[%s_%-]", "")
	return name == "beartrap" or name == "beartrapmodel" or string.find(name, "beartrap", 1, true) ~= nil
end

local function getCharacterRoot(char)
	if not char or not char.Parent then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
		or char.PrimaryPart
end

local function getGeneratorCorePart(obj)
	if not isValidObj(obj) or not isInsideMap(obj) then return nil end

	if obj:IsA("BasePart") then
		if obj.Name == "Generator" then
			return obj
		end
		local parentGen = obj:FindFirstAncestorWhichIsA("Model")
		if parentGen and parentGen.Name == "Generator" then
			return obj
		end
		return nil
	end

	if obj:IsA("Model") or obj:IsA("Folder") then
		if obj.Name ~= "Generator" then return nil end

		local hasGenSignature = false
		if obj:GetAttribute("RepairProgress") ~= nil
			or obj:GetAttribute("ProgressRepair") ~= nil
			or obj:GetAttribute("Progress") ~= nil
			or obj:GetAttribute("Repair") ~= nil
			or obj:GetAttribute("Completed") ~= nil
			or obj:GetAttribute("Repaired") ~= nil then
			hasGenSignature = true
		end

		local genPart = obj:FindFirstChild("Generator", true)
		local genPoint = obj:FindFirstChild("GeneratorPoint", true)
		local hookPoint = obj:FindFirstChild("HookPoint", true)

		if genPart or genPoint or hookPoint then
			hasGenSignature = true
		end

		if not hasGenSignature then
			for _, desc in ipairs(obj:GetDescendants()) do
				if string.find(desc.Name, "GeneratorPoint", 1, true)
					or desc.Name == "RepairProgress"
					or desc.Name == "ProgressRepair"
					or desc.Name == "Progress"
					or desc.Name == "Repair" then
					hasGenSignature = true
					break
				end
			end
		end

		if not hasGenSignature then return nil end

		if genPart and genPart:IsA("BasePart") then return genPart end
		if genPoint and genPoint:IsA("BasePart") then return genPoint end
		if obj:IsA("Model") and obj.PrimaryPart and obj.PrimaryPart:IsA("BasePart") then
			return obj.PrimaryPart
		end
		for _, child in ipairs(obj:GetChildren()) do
			if child:IsA("BasePart") and child.Name ~= "Hitbox" and child.Name ~= "inviswall" then
				return child
			end
		end
		return obj:FindFirstChildWhichIsA("BasePart", true)
	end

	return nil
end

local function cacheObject(obj)
	if not obj then return end
	local ln = string.lower(safeToString(obj.Name, ""))
	if string.find(ln, "scp", 1, true) then
		HanxFullVisuals.CachedSCP[obj] = true
	end
	if obj.Name == "Pallet" or obj.Name == "Palletwrong" then
		HanxFullVisuals.CachedPallet[obj] = true
	end
	if isBearTrapObj(obj) then
		HanxFullVisuals.CachedTrap[obj] = true
	end
end

local function removeESP(obj)
	if not obj then return end
	local h = HanxFullVisuals.ESPObjects[obj]
	if h then
		destroySafe(h)
		HanxFullVisuals.ESPObjects[obj] = nil
	end
end

local function createESP(obj, color)
	if not isValidObj(obj) then return end
	local h = HanxFullVisuals.ESPObjects[obj]
	if h and h.Parent then
		h.FillColor = color
		h.OutlineColor = color
		h.FillTransparency = HanxFullVisuals.Transparency
		return
	end

	local hl = Instance.new("Highlight")
	hl.Name = "__HanxObjectESP__"
	hl.FillColor = color
	hl.OutlineColor = color
	hl.FillTransparency = HanxFullVisuals.Transparency
	hl.OutlineTransparency = 0.3
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = obj
	HanxFullVisuals.ESPObjects[obj] = hl

	trackVisualConn(obj.AncestryChanged:Connect(function(_, parent)
		if not parent then
			removeESP(obj)
		end
	end))
end

local function getObjectPosition(obj)
	if not isValidObj(obj) then return nil end
	if obj.Name == "Generator" then
		local core = getGeneratorCorePart(obj)
		if core then return core.Position end
		return nil
	end
	if obj:IsA("BasePart") then
		return obj.Position
	end
	if obj:IsA("Model") then
		local ok, pivot = pcall(function() return obj:GetPivot().Position end)
		if ok then return pivot end
		local part = obj:FindFirstChildWhichIsA("BasePart", true)
		return part and part.Position or nil
	end
	local part = obj:FindFirstChildWhichIsA("BasePart", true)
	return part and part.Position or nil
end

local function removeWindowESP(model)
	if not model then return end
	local data = HanxFullVisuals.WindowObjects[model]
	if data then
		destroySafe(data.highlight)
		destroySafe(data.box)
		if data.bottomPart and data.bottomPart.Parent then
			pcall(function()
				local original = data.bottomPart:GetAttribute("ESP_OrigTrans")
				if original ~= nil then
					data.bottomPart.Transparency = original
					data.bottomPart:SetAttribute("ESP_OrigTrans", nil)
				end
			end)
		end
		HanxFullVisuals.WindowObjects[model] = nil
	end
end

local function handleWindowObject(child)
	if not HanxFullVisuals.Vault or not child or child.Name ~= "VaultTrigger" then return end
	local model = child.Parent
	if not model or not model:IsA("Model") or HanxFullVisuals.WindowObjects[model] then return end

	local bottomPart = model:FindFirstChild("Bottom")
	if not bottomPart or not bottomPart:IsA("BasePart") then
		local bestSize = 0
		for _, part in ipairs(model:GetChildren()) do
			if part:IsA("BasePart") and part.Name ~= "VaultTrigger" and part.Name ~= "inviswall" and part.Size.Magnitude > bestSize then
				bestSize = part.Size.Magnitude
				bottomPart = part
			end
		end
	end
	if not bottomPart then return end

	if bottomPart:GetAttribute("ESP_OrigTrans") == nil then
		bottomPart:SetAttribute("ESP_OrigTrans", bottomPart.Transparency)
	end
	if bottomPart.Transparency > 0.5 then
		bottomPart.Transparency = 0.5
	end

	local box = Instance.new("BoxHandleAdornment")
	box.Name = "HanxWindowBox"
	box.Adornee = bottomPart
	box.Size = bottomPart.Size
	box.Color3 = HanxFullVisuals.Colors.Window
	box.Transparency = 0.3
	box.AlwaysOnTop = true
	box.ZIndex = 5
	box.Parent = bottomPart

	local hl = Instance.new("Highlight")
	hl.Name = "HanxWindowHighlight"
	hl.Adornee = model
	hl.FillColor = HanxFullVisuals.Colors.Window
	hl.FillTransparency = HanxFullVisuals.Transparency
	hl.OutlineColor = HanxFullVisuals.Colors.Window
	hl.OutlineTransparency = 0.1
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = model

	HanxFullVisuals.WindowObjects[model] = {
		highlight = hl,
		box = box,
		bottomPart = bottomPart,
	}
end

local function scanAllWindows()
	if not HanxFullVisuals.Vault then return end
	local map = Workspace:FindFirstChild("Map")
	if not map then return end
	for _, obj in ipairs(map:GetDescendants()) do
		if obj.Name == "VaultTrigger" then
			handleWindowObject(obj)
		end
	end
end

local function clearAllBearTrapESP()
	for obj, h in pairs(HanxFullVisuals.TrapHighlights) do
		destroySafe(h)
		if obj then
			destroySafe(obj:FindFirstChild("__HanxBearTrapLabel"))
		end
		HanxFullVisuals.TrapHighlights[obj] = nil
	end
end

local function applyBearTrapESP(obj, root)
	if not isBearTrapObj(obj) then return end
	local adornee = obj:IsA("BasePart") and obj
		or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)))
		or obj:FindFirstChildWhichIsA("BasePart", true)
	if not adornee or not root then return end
	if (adornee.Position - root.Position).Magnitude > HanxFullVisuals.Distance then
		local existing = HanxFullVisuals.TrapHighlights[obj]
		if existing then
			destroySafe(existing)
			HanxFullVisuals.TrapHighlights[obj] = nil
		end
		return
	end

	local h = HanxFullVisuals.TrapHighlights[obj]
	if not h or not h.Parent then
		h = Instance.new("Highlight")
		h.Name = "Hanx_BearTrap_ESP"
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.OutlineTransparency = 0
		h.Parent = obj
		HanxFullVisuals.TrapHighlights[obj] = h
	end
	h.Adornee = obj
	h.FillColor = HanxFullVisuals.Colors.BearTrap
	h.OutlineColor = HanxFullVisuals.Colors.BearTrap
	h.FillTransparency = HanxFullVisuals.Transparency
	h.Enabled = true
end

local function normalizeGenPercent(raw)
	local num = tonumber(raw)
	if not num then return nil end
	if num >= 0 and num <= 1 then
		return math.floor(safeClamp(num * 100, 0, 100) + 0.5)
	end
	return math.floor(safeClamp(num, 0, 100) + 0.5)
end

local function computeGeneratorProgress(model)
	if not isValidObj(model) then return 0 end
	if model:GetAttribute("Completed") == true or model:GetAttribute("Repaired") == true then
		return 100
	end

	local keys = { "RepairProgress", "ProgressRepair", "Progress", "Repair", "CurrentProgress", "Percent" }
	for _, k in ipairs(keys) do
		local attr = model:GetAttribute(k)
		if typeof(attr) == "number" then
			return normalizeGenPercent(attr) or 0
		elseif typeof(attr) == "string" then
			local p = normalizeGenPercent(string.match(attr, "[%d%.]+"))
			if p then return p end
		end
	end

	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BoolValue") and (desc.Name == "Completed" or desc.Name == "Repaired") and desc.Value == true then
			return 100
		end
		if desc:IsA("NumberValue") or desc:IsA("IntValue") then
			for _, k in ipairs(keys) do
				if desc.Name == k then
					return normalizeGenPercent(desc.Value) or 0
				end
			end
		elseif desc:IsA("StringValue") then
			for _, k in ipairs(keys) do
				if desc.Name == k then
					local p = normalizeGenPercent(string.match(safeToString(desc.Value, ""), "[%d%.]+"))
					if p then return p end
				end
			end
		end
	end

	local totalPts, donePts = 0, 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and string.find(d.Name, "GeneratorPoint", 1, true) then
			totalPts += 1
			local done = (d:GetAttribute("Completed") == true) or (d:GetAttribute("Repaired") == true)
			local flag = d:FindFirstChild("Completed") or d:FindFirstChild("Repaired")
			if flag and flag:IsA("BoolValue") and flag.Value then done = true end
			if done then donePts += 1 end
		end
	end
	if totalPts > 0 then
		return math.floor((donePts / totalPts) * 100)
	end

	return 0
end

local function clearGeneratorESP()
	for obj, h in pairs(HanxFullVisuals.GenHighlights) do
		destroySafe(h)
		HanxFullVisuals.GenHighlights[obj] = nil
	end
	for obj, gui in pairs(HanxFullVisuals.GenLabels) do
		destroySafe(gui)
		HanxFullVisuals.GenLabels[obj] = nil
	end
end

local function updateGeneratorESP(root, now)
	if not HanxFullVisuals.GeneratorEsp then
		clearGeneratorESP()
		return
	end

	if #HanxFullVisuals.CachedGenerators == 0 or (now - HanxFullVisuals.GenLastScan) >= 8 then
		HanxFullVisuals.GenLastScan = now
		table.clear(HanxFullVisuals.CachedGenerators)
		local scanRoot = Workspace:FindFirstChild("Map") or Workspace
		for _, obj in ipairs(scanRoot:GetDescendants()) do
			if obj.Name == "Generator" and (obj:IsA("Model") or obj:IsA("Folder") or obj:IsA("BasePart")) then
				if getGeneratorCorePart(obj) ~= nil then
					table.insert(HanxFullVisuals.CachedGenerators, obj)
				end
			end
		end
		table.sort(HanxFullVisuals.CachedGenerators, function(a, b)
			local pa = getObjectPosition(a) or Vector3.zero
			local pb = getObjectPosition(b) or Vector3.zero
			if math.abs(pa.X - pb.X) > 2 then return pa.X < pb.X end
			return pa.Z < pb.Z
		end)
	end

	local activeGens = {}
	local idx = 0
	for _, genObj in ipairs(HanxFullVisuals.CachedGenerators) do
		local corePart = getGeneratorCorePart(genObj)
		if isValidObj(genObj) and corePart and corePart.Parent then
			local pos = corePart.Position
			if (pos - root.Position).Magnitude <= HanxFullVisuals.Distance then
				idx += 1
				activeGens[genObj] = true

				local pct = computeGeneratorProgress(genObj)
				local col = (pct >= 100) and Color3.fromRGB(0, 255, 0) or HanxFullVisuals.GenColor

				local h = HanxFullVisuals.GenHighlights[genObj]
				if not h or not h.Parent then
					h = Instance.new("Highlight")
					h.Name = "Hanx_Gen_ESP"
					h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					h.OutlineTransparency = 0.2
					h.Parent = genObj
					HanxFullVisuals.GenHighlights[genObj] = h
				end
				h.Adornee = genObj
				h.FillColor = col
				h.OutlineColor = col
				h.FillTransparency = HanxFullVisuals.Transparency
				h.Enabled = true

				if HanxFullVisuals.ShowGenProgress then
					local gui = HanxFullVisuals.GenLabels[genObj]
					if not gui or not gui.Parent then
						gui = Instance.new("BillboardGui")
						gui.Name = "Hanx_Gen_Progress"
						gui.Size = UDim2.fromOffset(120, 22)
						gui.StudsOffset = Vector3.new(0, 2.5, 0)
						gui.AlwaysOnTop = true
						gui.Adornee = corePart
						gui.Parent = corePart

						local lbl = Instance.new("TextLabel")
						lbl.Name = "Lbl"
						lbl.Size = UDim2.fromScale(1, 1)
						lbl.BackgroundTransparency = 1
						lbl.Font = Enum.Font.GothamBold
						lbl.TextSize = fsz(10)
						lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
						lbl.TextStrokeTransparency = 0
						lbl.Parent = gui

						HanxFullVisuals.GenLabels[genObj] = gui
					end
					if gui.Adornee ~= corePart then gui.Adornee = corePart end
					if gui.Parent ~= corePart then gui.Parent = corePart end
					local lbl = gui:FindFirstChild("Lbl")
					if lbl and lbl:IsA("TextLabel") then
						lbl.Text = string.format("GEN%d [%d%%]", idx, pct)
						lbl.TextColor3 = col
					end
				else
					local gui = HanxFullVisuals.GenLabels[genObj]
					if gui then
						destroySafe(gui)
						HanxFullVisuals.GenLabels[genObj] = nil
					end
				end
			end
		end
	end

	for obj, h in pairs(HanxFullVisuals.GenHighlights) do
		if not activeGens[obj] then
			destroySafe(h)
			HanxFullVisuals.GenHighlights[obj] = nil
		end
	end
	for obj, gui in pairs(HanxFullVisuals.GenLabels) do
		if not activeGens[obj] or not HanxFullVisuals.ShowGenProgress then
			destroySafe(gui)
			HanxFullVisuals.GenLabels[obj] = nil
		end
	end
end

local function isKillerPlayerVisual(plr)
	if not plr or plr == LocalPlayer then return false end
	local okTeam, tName = pcall(function()
		return plr.Team and string.lower(safeToString(plr.Team.Name, "")) or ""
	end)
	if okTeam and string.find(tName, "killer", 1, true) then
		return true
	end
	local char = plr.Character
	if char and char.Parent then
		if char:GetAttribute("IsKiller") == true then return true end
		if char:FindFirstChild("Lookscriptkiller") ~= nil then return true end
	end
	return false
end

local function getSurvivorStatus(char)
	if not char then return nil end
	if char:GetAttribute("IsHooked") == true then return "HOOKED" end
	if char:GetAttribute("Knocked") == true then return "DOWN" end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 and hum.Health < hum.MaxHealth then
		return "INJURED"
	end
	return nil
end

local function clearPlayerESP()
	for plr, h in pairs(HanxFullVisuals.PlayerHighlights) do
		destroySafe(h)
		HanxFullVisuals.PlayerHighlights[plr] = nil
	end
	for plr, tag in pairs(HanxFullVisuals.PlayerTags) do
		destroySafe(tag)
		HanxFullVisuals.PlayerTags[plr] = nil
	end
end

local function isBotCharacter(char)
	if not char or not char.Parent or not char:IsA("Model") then return false end
	if Players:GetPlayerFromCharacter(char) then return false end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = getCharacterRoot(char)
	if not hum or not root or not root:IsA("BasePart") or hum.Health <= 0 then
		return false
	end

	if LocalPlayer.Character and char == LocalPlayer.Character then
		return false
	end

	local n = string.lower(safeToString(char.Name, ""))
	if string.find(n, "bot", 1, true)
		or string.find(n, "npc", 1, true)
		or string.find(n, "dummy", 1, true)
		or string.find(n, "survivor", 1, true)
		or string.find(n, "killer", 1, true)
		or string.find(n, "ai", 1, true) then
		return true
	end

	local attrBot = char:GetAttribute("IsBot") or char:GetAttribute("Bot") or char:GetAttribute("NPC") or char:GetAttribute("IsNPC")
	if attrBot == true then
		return true
	end

	local role = char:GetAttribute("Role") or char:GetAttribute("role")
	if type(role) == "string" then
		local lr = string.lower(role)
		if lr == "survivor" or lr == "killer" or lr == "bot" then
			return true
		end
	end

	local parentName = char.Parent and string.lower(safeToString(char.Parent.Name, "")) or ""
	if string.find(parentName, "bot", 1, true)
		or string.find(parentName, "npc", 1, true)
		or string.find(parentName, "survivor", 1, true)
		or string.find(parentName, "killer", 1, true)
		or string.find(parentName, "ai", 1, true) then
		return true
	end

	if char:FindFirstChildOfClass("Animator") or char:FindFirstChild("Animate") then
		return true
	end

	return false
end

local function isKillerCharacter(char)
	if not char then return false end
	local plr = Players:GetPlayerFromCharacter(char)
	if plr then
		local ok, res = pcall(isKillerPlayerVisual, plr)
		if ok and res == true then return true end
	end

	local role = char:GetAttribute("Role") or char:GetAttribute("role")
	if type(role) == "string" and string.lower(role) == "killer" then
		return true
	end
	if char:GetAttribute("IsKiller") == true or char:GetAttribute("Killer") == true then
		return true
	end
	if char:FindFirstChild("Lookscriptkiller") ~= nil then
		return true
	end

	local n = string.lower(safeToString(char.Name, ""))
	if string.find(n, "killer", 1, true) then
		return true
	end

	return false
end

local function updatePlayerESP(camPos)
	if not HanxFullVisuals.SurvivorEsp and not HanxFullVisuals.KillerEsp then
		clearPlayerESP()
		return
	end

	local active = {}

	local function applyEsp(key, char, killer, displayName, plrRef)
		if not char or not char.Parent then return end
		local root = getCharacterRoot(char)
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then return end

		local allowed = (killer and HanxFullVisuals.KillerEsp)
			or ((not killer) and HanxFullVisuals.SurvivorEsp)
		if not allowed then return end

		local dist = (camPos - root.Position).Magnitude
		if dist > (HanxFullVisuals.PlayerMaxDist or 500) then return end

		active[key] = true
		local col = killer and HanxFullVisuals.KillerColor or HanxFullVisuals.SurvivorColor

		local h = HanxFullVisuals.PlayerHighlights[key]
		if not h or not h.Parent then
			h = Instance.new("Highlight")
			h.Name = "Hanx_Player_ESP"
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.Parent = char
			HanxFullVisuals.PlayerHighlights[key] = h
		end
		h.Adornee = char
		h.FillColor = col
		h.OutlineColor = col
		h.FillTransparency = HanxFullVisuals.OutlineOnly and 1 or (HanxFullVisuals.Transparency or 0.5)
		h.OutlineTransparency = 0
		h.Enabled = true

		local tag = HanxFullVisuals.PlayerTags[key]
		if not tag or not tag.Parent then
			tag = Instance.new("BillboardGui")
			tag.Name = "Hanx_Player_Tag"
			tag.Size = UDim2.fromOffset(150, 24)
			tag.StudsOffset = Vector3.new(0, 1.4, 0)
			tag.AlwaysOnTop = true
			tag.Parent = char

			local lbl = Instance.new("TextLabel")
			lbl.Name = "TagLbl"
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = fsz(9.5)
			lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
			lbl.TextStrokeTransparency = 0.25
			lbl.RichText = true
			lbl.Parent = tag

			HanxFullVisuals.PlayerTags[key] = tag
		end

		local headOrRoot = char:FindFirstChild("Head") or root
		if tag.Adornee ~= headOrRoot then
			tag.Adornee = headOrRoot
		end

		local lbl = tag:FindFirstChild("TagLbl")
		if lbl and lbl:IsA("TextLabel") then
			local parts = {}
			if HanxFullVisuals.ShowStatusHooks and not killer then
				if type(getSurvivorStatus) == "function" then
					local okS, st = pcall(getSurvivorStatus, char)
					if okS and st then
						table.insert(parts, string.format('<font color="#FFD166">[%s]</font>', safeToString(st, "")))
					end
				end
				local hc = tonumber(char:GetAttribute("HookCount"))
					or (plrRef and tonumber(plrRef:GetAttribute("HookCount")))
					or 0
				if hc > 0 then
					table.insert(parts, string.format('<font color="#FF5555">[H:%d]</font>', hc))
				end
				if char:GetAttribute("IsHooked") == true
					or char:GetAttribute("Hooked") == true
					or char:GetAttribute("OnHook") == true then
					table.insert(parts, '<font color="#FF5555">[HOOKED]</font>')
				end
			end
			if HanxFullVisuals.ShowNameDist then
				table.insert(parts, safeToString(displayName or char.Name, "Player"))
				table.insert(parts, string.format('<font color="#80FFB0">[%dm]</font>', math.floor(dist + 0.5)))
			end
			if not plrRef then
				table.insert(parts, '<font color="#9AD0FF">[BOT]</font>')
			end
			lbl.TextColor3 = col
			lbl.Text = table.concat(parts, " ")
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Parent and plr.Character then
			local killer = false
			local okK, resK = pcall(isKillerPlayerVisual, plr)
			killer = okK and resK == true
			applyEsp(plr, plr.Character, killer, plr.Name, plr)
		end
	end

	if HanxFullVisuals.SurvivorEsp or HanxFullVisuals.KillerEsp then
		local scanned = 0
		for _, inst in ipairs(Workspace:GetDescendants()) do
			scanned += 1
			if scanned > 6000 then break end
			if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then
				if not Players:GetPlayerFromCharacter(inst) and isBotCharacter(inst) then
					applyEsp(inst, inst, isKillerCharacter(inst), inst.Name, nil)
				end
			end
		end
	end

	for key, h in pairs(HanxFullVisuals.PlayerHighlights) do
		if not active[key] then
			destroySafe(h)
			HanxFullVisuals.PlayerHighlights[key] = nil
			destroySafe(HanxFullVisuals.PlayerTags[key])
			HanxFullVisuals.PlayerTags[key] = nil
		end
	end
end

local function ensureObjectCache()
	if HanxFullVisuals.CacheReady then return end
	HanxFullVisuals.CacheReady = true
	local descendants = Workspace:GetDescendants()
	for i = 1, #descendants do
		cacheObject(descendants[i])
	end
end

local function updatePalletAndSCP(root)
	if HanxFullVisuals.Pallet then
		for obj in pairs(HanxFullVisuals.CachedPallet) do
			if obj and obj.Parent then
				local pos = getObjectPosition(obj)
				if pos and (pos - root.Position).Magnitude <= HanxFullVisuals.Distance then
					createESP(obj, HanxFullVisuals.Colors.Pallet)
				else
					removeESP(obj)
				end
			else
				HanxFullVisuals.CachedPallet[obj] = nil
				removeESP(obj)
			end
		end
	end

	if HanxFullVisuals.SCP then
		for obj in pairs(HanxFullVisuals.CachedSCP) do
			if obj and obj.Parent then
				local pos = getObjectPosition(obj)
				if pos and (pos - root.Position).Magnitude <= HanxFullVisuals.Distance then
					createESP(obj, HanxFullVisuals.Colors.SCP)
				else
					removeESP(obj)
				end
			else
				HanxFullVisuals.CachedSCP[obj] = nil
				removeESP(obj)
			end
		end
	end
end

local function updateBearTrapPass(root, now)
	if not HanxFullVisuals.BearTrap then return end
	if (now - HanxFullVisuals.TrapLastScan) >= 2.5 then
		HanxFullVisuals.TrapLastScan = now
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if isBearTrapObj(obj) then
				HanxFullVisuals.CachedTrap[obj] = true
			end
		end
	end

	for obj in pairs(HanxFullVisuals.CachedTrap) do
		if obj and obj.Parent then
			pcall(applyBearTrapESP, obj, root)
		else
			HanxFullVisuals.CachedTrap[obj] = nil
			local h = HanxFullVisuals.TrapHighlights[obj]
			if h then
				destroySafe(h)
				HanxFullVisuals.TrapHighlights[obj] = nil
			end
		end
	end
end

local function ensureVisualRuntime()
	if HanxFullVisuals.Initialized then return end
	HanxFullVisuals.Initialized = true

	trackVisualConn(Workspace.DescendantAdded:Connect(function(obj)
		if isVisualStale() then return end
		if HanxFullVisuals.CacheReady or HanxFullVisuals.Pallet or HanxFullVisuals.SCP or HanxFullVisuals.BearTrap then
			cacheObject(obj)
		end
		if obj.Name == "VaultTrigger" and HanxFullVisuals.Vault then
			task.defer(function()
				if not isVisualStale() then
					handleWindowObject(obj)
				end
			end)
		end
	end))

	trackVisualConn(Workspace.DescendantRemoving:Connect(function(obj)
		HanxFullVisuals.CachedSCP[obj] = nil
		HanxFullVisuals.CachedPallet[obj] = nil
		HanxFullVisuals.CachedTrap[obj] = nil
		removeESP(obj)
		if HanxFullVisuals.TrapHighlights[obj] then
			destroySafe(HanxFullVisuals.TrapHighlights[obj])
			HanxFullVisuals.TrapHighlights[obj] = nil
		end
		if HanxFullVisuals.WindowObjects[obj] then
			removeWindowESP(obj)
		end
	end))

	trackVisualConn(RunService.Heartbeat:Connect(function(dt)
		if isVisualStale() then return end
		HanxFullVisuals.Elapsed += dt
		if HanxFullVisuals.Elapsed < (FeatureState.SlowMode and 1.15 or 0.75) then return end
		HanxFullVisuals.Elapsed = 0

		local now = os.clock()
		local cam = Workspace.CurrentCamera
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local camPos = cam and cam.CFrame.Position or (root and root.Position or Vector3.zero)

		updatePlayerESP(camPos)

		if not root then return end

		local anyObj = HanxFullVisuals.Pallet or HanxFullVisuals.Vault or HanxFullVisuals.SCP or HanxFullVisuals.BearTrap or HanxFullVisuals.GeneratorEsp
		if not anyObj then return end

		ensureObjectCache()
		if (now - HanxFullVisuals.LastScan) >= 10 then
			HanxFullVisuals.LastScan = now
			if HanxFullVisuals.Vault then
				scanAllWindows()
			end
		end

		updatePalletAndSCP(root)
		updateBearTrapPass(root, now)
		updateGeneratorESP(root, now)
	end))
end

local function addSpectrumBoxColorControl(parentContainer, opts)
	if not parentContainer then return end
	local initCol = opts.Default or Color3.fromRGB(255, 255, 255)
	local hInit, sInit, vInit = Color3.toHSV(initCol)
	local hue = hInit or 0
	local sat = sInit or 1
	local val = safeClamp(vInit or 1, 0.08, 1)

	local expanded = false
	local collapsedHeight = 34
	local expandedHeight = 148

	local function buildColor()
		return Color3.fromHSV(hue, sat, val)
	end

	local function formatHex(col)
		local r = math.floor(safeClamp(col.R * 255, 0, 255) + 0.5)
		local g = math.floor(safeClamp(col.G * 255, 0, 255) + 0.5)
		local b = math.floor(safeClamp(col.B * 255, 0, 255) + 0.5)
		return string.format("#%02X%02X%02X", r, g, b)
	end

	local ctrlBg = Theme.Control
	local strokeCol = Theme.Stroke
	local textCol = Theme.Text
	local mutedCol = Theme.Muted

	local card = make("Frame", {
		Size = UDim2.new(1, 0, 0, collapsedHeight),
		BackgroundColor3 = ctrlBg,
		BackgroundTransparency = 0.56,
		ClipsDescendants = true,
		Visible = true,
		ZIndex = 10,
	}, parentContainer)
	corner(card, 11)
	stroke(card, strokeCol, 1, 0.42)

	local headerBtn = make("TextButton", {
		Size = UDim2.new(1, 0, 0, collapsedHeight),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 12,
	}, card)

	local swatch = make("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(9, 9),
		BackgroundColor3 = buildColor(),
		BorderSizePixel = 0,
		ZIndex = 13,
	}, headerBtn)
	corner(swatch, 5)
	stroke(swatch, Color3.new(1, 1, 1), 1, 0.25)

	make("TextLabel", {
		Size = UDim2.new(1, -96, 0, 18),
		Position = UDim2.fromOffset(31, 8),
		BackgroundTransparency = 1,
		Text = safeToString(opts.Title, "Box Color"),
		TextColor3 = textCol,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(9.5),
		ZIndex = 13,
	}, headerBtn)

	local hexLbl = make("TextLabel", {
		Size = UDim2.fromOffset(56, 18),
		Position = UDim2.new(1, -78, 0, 8),
		BackgroundTransparency = 1,
		Text = formatHex(buildColor()),
		TextColor3 = mutedCol,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(8.8),
		ZIndex = 13,
	}, headerBtn)

	local arrowLbl = make("TextLabel", {
		Size = UDim2.fromOffset(16, 18),
		Position = UDim2.new(1, -21, 0, 8),
		BackgroundTransparency = 1,
		Text = "▾",
		TextColor3 = textCol,
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(11),
		ZIndex = 13,
	}, headerBtn)

	local pickerPanel = make("Frame", {
		Size = UDim2.new(1, 0, 0, expandedHeight - collapsedHeight),
		Position = UDim2.fromOffset(0, collapsedHeight),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 11,
	}, card)

	local specBtn = make("TextButton", {
		Size = UDim2.new(1, -34, 0, 96),
		Position = UDim2.fromOffset(8, 6),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 12,
	}, pickerPanel)
	corner(specBtn, 4)
	stroke(specBtn, Color3.fromRGB(48, 48, 60), 1, 0.15)

	make("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
		}),
	}, specBtn)

	local satOverlay = make("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(165, 165, 175),
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, specBtn)
	corner(satOverlay, 4)

	local crossHolder = make("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromScale(hue, safeClamp(1 - sat, 0.04, 0.96)),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 15,
	}, specBtn)

	make("Frame", {
		Size = UDim2.fromOffset(14, 2),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 15,
	}, crossHolder)
	make("Frame", {
		Size = UDim2.fromOffset(2, 14),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 15,
	}, crossHolder)

	local valBar = make("TextButton", {
		Size = UDim2.fromOffset(10, 96),
		Position = UDim2.new(1, -20, 0, 6),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 12,
	}, pickerPanel)
	corner(valBar, 3)
	stroke(valBar, Color3.fromRGB(48, 48, 60), 1, 0.15)

	local valGrad = make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.50, buildColor()),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(16, 16, 20)),
		}),
	}, valBar)

	local valArrow = make("Frame", {
		Size = UDim2.fromOffset(6, 6),
		Position = UDim2.new(1, 3, safeClamp(1 - val, 0.04, 0.96), 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Rotation = 45,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 14,
	}, valBar)

	local function pushColor(fireCb)
		local colNow = buildColor()
		swatch.BackgroundColor3 = colNow
		hexLbl.Text = formatHex(colNow)
		crossHolder.Position = UDim2.fromScale(hue, safeClamp(1 - sat, 0.04, 0.96))
		valArrow.Position = UDim2.new(1, 3, safeClamp(1 - val, 0.04, 0.96), 0)
		valGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.50, Color3.fromHSV(hue, sat, 1)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(16, 16, 20)),
		})
		if fireCb ~= false and type(opts.Callback) == "function" then
			pcall(opts.Callback, colNow)
		end
	end

	local pickingSpec = false
	local pickingVal = false

	local function setExpanded(openState)
		expanded = (openState == true)
		pickerPanel.Visible = expanded
		card.Size = UDim2.new(1, 0, 0, expanded and expandedHeight or collapsedHeight)
		arrowLbl.Text = expanded and "▴" or "▾"
		if not expanded then
			pickingSpec = false
			pickingVal = false
		end
	end

	trackVisualConn(headerBtn.MouseButton1Click:Connect(function()
		setExpanded(not expanded)
	end))

	local function updateSpecAt(px, py)
		local w = math.max(specBtn.AbsoluteSize.X, 1)
		local h = math.max(specBtn.AbsoluteSize.Y, 1)
		local rx = safeClamp((px - specBtn.AbsolutePosition.X) / w, 0, 1)
		local ry = safeClamp((py - specBtn.AbsolutePosition.Y) / h, 0, 1)
		hue = rx
		sat = safeClamp(1 - (ry * 0.72), 0.15, 1)
		pushColor(true)
	end

	trackVisualConn(specBtn.InputBegan:Connect(function(inp)
		if not expanded then return end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			pickingSpec = true
			updateSpecAt(inp.Position.X, inp.Position.Y)
		end
	end))

	local function updateValAt(py)
		local h = math.max(valBar.AbsoluteSize.Y, 1)
		local ry = safeClamp((py - valBar.AbsolutePosition.Y) / h, 0, 1)
		val = safeClamp(1 - ry, 0.08, 1)
		pushColor(true)
	end

	trackVisualConn(valBar.InputBegan:Connect(function(inp)
		if not expanded then return end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			pickingVal = true
			updateValAt(inp.Position.Y)
		end
	end))

	trackVisualConn(UserInputService.InputChanged:Connect(function(inp)
		if not expanded then return end
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
			if pickingSpec then
				updateSpecAt(inp.Position.X, inp.Position.Y)
			elseif pickingVal then
				updateValAt(inp.Position.Y)
			end
		end
	end))

	trackVisualConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			pickingSpec = false
			pickingVal = false
		end
	end))

	return card
end

local function addVisualSliderControl(parentContainer, opts)
	if not parentContainer then return end
	local minVal = tonumber(opts.Min) or 0
	local maxVal = tonumber(opts.Max) or 100
	if minVal > maxVal then minVal, maxVal = maxVal, minVal end
	if maxVal <= minVal then maxVal = minVal + 1 end
	local step = math.max(0.01, tonumber(opts.Step) or 1)
	local curVal = safeClamp(tonumber(opts.Default) or minVal, minVal, maxVal)
	local suffix = safeToString(opts.Suffix, "")

	local function snapVal(v)
		local snapped = minVal + math.floor(((v - minVal) / step) + 0.5) * step
		return safeClamp(math.floor(snapped * 100 + 0.5) / 100, minVal, maxVal)
	end

	local function formatVal(v)
		if step >= 1 and math.floor(v) == v then
			return tostring(math.floor(v)) .. suffix
		end
		return tostring(v) .. suffix
	end

	local ctrlBg = Theme.Control
	local strokeCol = Theme.Stroke
	local textCol = Theme.Text
	local accentCol = Theme.Accent

	local card = make("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = ctrlBg,
		BackgroundTransparency = 0.56,
		Visible = true,
		ZIndex = 10,
	}, parentContainer)
	corner(card, 10)
	stroke(card, strokeCol, 1, 0.42)

	make("TextLabel", {
		Size = UDim2.new(0.65, -8, 0, 16),
		Position = UDim2.fromOffset(10, 5),
		BackgroundTransparency = 1,
		Text = safeToString(opts.Title, "Slider"),
		TextColor3 = textCol,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(9.5),
		ZIndex = 11,
	}, card)

	local valLbl = make("TextLabel", {
		Size = UDim2.new(0.35, -10, 0, 16),
		Position = UDim2.new(0.65, 0, 0, 5),
		BackgroundTransparency = 1,
		Text = formatVal(curVal),
		TextColor3 = accentCol,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(9.5),
		ZIndex = 11,
	}, card)

	local track = make("TextButton", {
		Size = UDim2.new(1, -20, 0, 8),
		Position = UDim2.fromOffset(10, 27),
		BackgroundColor3 = Color3.fromRGB(20, 18, 30),
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 11,
	}, card)
	corner(track, 4)

	local fill = make("Frame", {
		Size = UDim2.fromScale(safeClamp((curVal - minVal) / (maxVal - minVal), 0, 1), 1),
		BackgroundColor3 = accentCol,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, track)
	corner(fill, 4)

	local dragging = false
	local function setFromPos(px)
		local w = math.max(track.AbsoluteSize.X, 1)
		local ratio = safeClamp((px - track.AbsolutePosition.X) / w, 0, 1)
		curVal = snapVal(minVal + ratio * (maxVal - minVal))
		local fillRatio = safeClamp((curVal - minVal) / (maxVal - minVal), 0, 1)
		fill.Size = UDim2.fromScale(fillRatio, 1)
		valLbl.Text = formatVal(curVal)
		if type(opts.Callback) == "function" then
			pcall(opts.Callback, curVal)
		end
	end

	trackVisualConn(track.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromPos(inp.Position.X)
		end
	end))

	trackVisualConn(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			setFromPos(inp.Position.X)
		end
	end))

	trackVisualConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	return card
end

local function buildVisuals()
	ensureVisualRuntime()

	local vSurv = sectionCard(GUIRefs.LeftColumn, "SURVIVOR")
	local vKiller = sectionCard(GUIRefs.LeftColumn, "KILLER")
	local vPlayer = sectionCard(GUIRefs.LeftColumn, "PLAYER & TAG")
	local vGen = sectionCard(GUIRefs.RightColumn, "GENERATOR")
	local vObj = sectionCard(GUIRefs.RightColumn, "OBJECTS")

	addFeatureRow(vSurv, {
		Title = "Survivor ESP",
		Subtitle = "Highlight survivor",
		Icon = "eye",
		Key = "Visuals / SurvivorESP",
		Vip = false,
		SyncKey = "PlayerESP",
		GetState = function()
			return HanxFullVisuals.SurvivorEsp or (FeatureState and FeatureState.PlayerESP == true)
		end,
		OnToggle = function(v)
			HanxFullVisuals.SurvivorEsp = (v == true)
			if typeof(FeatureState) == "table" then
				FeatureState.PlayerESP = HanxFullVisuals.SurvivorEsp or HanxFullVisuals.KillerEsp
			end
			if not HanxFullVisuals.SurvivorEsp and not HanxFullVisuals.KillerEsp then
				clearPlayerESP()
			end
		end,
	})
	addSpectrumBoxColorControl(vSurv, {
		Title = "Survivor Color",
		Default = HanxFullVisuals.SurvivorColor,
		Callback = function(col) HanxFullVisuals.SurvivorColor = col end,
	})

	addFeatureRow(vKiller, {
		Title = "Killer ESP",
		Subtitle = "Killer + jarak real-time",
		Icon = "flame",
		Key = "Visuals / KillerESP",
		Vip = false,
		SyncKey = "KillerOutline",
		GetState = function()
			return HanxFullVisuals.KillerEsp or (FeatureState and FeatureState.KillerOutline == true)
		end,
		OnToggle = function(v)
			HanxFullVisuals.KillerEsp = (v == true)
			if typeof(FeatureState) == "table" then
				FeatureState.KillerOutline = HanxFullVisuals.KillerEsp
			end
			if not HanxFullVisuals.SurvivorEsp and not HanxFullVisuals.KillerEsp then
				clearPlayerESP()
			end
		end,
	})
	addSpectrumBoxColorControl(vKiller, {
		Title = "Killer Color",
		Default = HanxFullVisuals.KillerColor,
		Callback = function(col) HanxFullVisuals.KillerColor = col end,
	})

	addFeatureRow(vPlayer, {
		Title = "Name & Distance",
		Subtitle = "Show name & distance tag",
		Icon = "eye",
		Key = "Visuals / NameDist",
		Vip = false,
		GetState = function() return HanxFullVisuals.ShowNameDist end,
		OnToggle = function(v) HanxFullVisuals.ShowNameDist = (v == true) end,
	})
	addFeatureRow(vPlayer, {
		Title = "Status & Hooks",
		Subtitle = "Status + hook count",
		Icon = "flame",
		Key = "Visuals / StatusHooks",
		Vip = false,
		GetState = function() return HanxFullVisuals.ShowStatusHooks end,
		OnToggle = function(v) HanxFullVisuals.ShowStatusHooks = (v == true) end,
	})
	addFeatureRow(vPlayer, {
		Title = "Outline Only",
		Subtitle = "Isi transparan, outline",
		Icon = "eye",
		Key = "Visuals / OutlineOnly",
		Vip = false,
		GetState = function() return HanxFullVisuals.OutlineOnly end,
		OnToggle = function(v) HanxFullVisuals.OutlineOnly = (v == true) end,
	})
	addVisualSliderControl(vPlayer, {
		Title = "Player Max Distance",
		Min = 50,
		Max = 1000,
		Step = 25,
		Default = HanxFullVisuals.PlayerMaxDist,
		Suffix = "m",
		Callback = function(v) HanxFullVisuals.PlayerMaxDist = tonumber(v) or 500 end,
	})

	addFeatureRow(vGen, {
		Title = "ESP Generator",
		Subtitle = "Highlight generator",
		Icon = "flame",
		Key = "Visuals / GeneratorESP",
		Vip = false,
		GetState = function() return HanxFullVisuals.GeneratorEsp end,
		OnToggle = function(v)
			HanxFullVisuals.GeneratorEsp = (v == true)
			if HanxFullVisuals.GeneratorEsp then
				ensureObjectCache()
				HanxFullVisuals.GenLastScan = 0
			else
				clearGeneratorESP()
			end
		end,
	})
	addFeatureRow(vGen, {
		Title = "Show Progress Gen",
		Subtitle = "Label progress GEN#",
		Icon = "eye",
		Key = "Visuals / ShowGenProgress",
		Vip = false,
		GetState = function() return HanxFullVisuals.ShowGenProgress end,
		OnToggle = function(v)
			HanxFullVisuals.ShowGenProgress = (v == true)
			if not HanxFullVisuals.ShowGenProgress then
				for _, gui in pairs(HanxFullVisuals.GenLabels) do
					destroySafe(gui)
				end
				table.clear(HanxFullVisuals.GenLabels)
			end
		end,
	})
	addSpectrumBoxColorControl(vGen, {
		Title = "Generator Color",
		Default = HanxFullVisuals.GenColor,
		Callback = function(col) HanxFullVisuals.GenColor = col end,
	})

	addFeatureRow(vObj, {
		Title = "ESP Pallet",
		Subtitle = "Highlight pallet",
		Icon = "eye",
		Key = "Visuals / PalletESP",
		Vip = false,
		GetState = function() return HanxFullVisuals.Pallet end,
		OnToggle = function(v)
			HanxFullVisuals.Pallet = (v == true)
			if HanxFullVisuals.Pallet then
				ensureObjectCache()
			else
				for obj in pairs(HanxFullVisuals.CachedPallet) do removeESP(obj) end
			end
		end,
	})
	addSpectrumBoxColorControl(vObj, {
		Title = "Pallet Color",
		Default = HanxFullVisuals.Colors.Pallet,
		Callback = function(col) HanxFullVisuals.Colors.Pallet = col end,
	})

	addFeatureRow(vObj, {
		Title = "ESP Vault",
		Subtitle = "Highlight vault",
		Icon = "eye",
		Key = "Visuals / VaultESP",
		Vip = false,
		GetState = function() return HanxFullVisuals.Vault end,
		OnToggle = function(v)
			HanxFullVisuals.Vault = (v == true)
			if HanxFullVisuals.Vault then
				ensureObjectCache()
				scanAllWindows()
			else
				for model in pairs(HanxFullVisuals.WindowObjects) do removeWindowESP(model) end
			end
		end,
	})
	addSpectrumBoxColorControl(vObj, {
		Title = "Vault Color",
		Default = HanxFullVisuals.Colors.Window,
		Callback = function(col)
			HanxFullVisuals.Colors.Window = col
			for _, data in pairs(HanxFullVisuals.WindowObjects) do
				if data.highlight then data.highlight.FillColor = col; data.highlight.OutlineColor = col end
				if data.box then data.box.Color3 = col end
			end
		end,
	})

	addFeatureRow(vObj, {
		Title = "ESP SCP",
		Subtitle = "Highlight SCP objects",
		Icon = "flame",
		Key = "Visuals / SCPESP",
		Vip = false,
		GetState = function() return HanxFullVisuals.SCP end,
		OnToggle = function(v)
			HanxFullVisuals.SCP = (v == true)
			if HanxFullVisuals.SCP then
				ensureObjectCache()
			else
				for obj in pairs(HanxFullVisuals.CachedSCP) do removeESP(obj) end
			end
		end,
	})
	addSpectrumBoxColorControl(vObj, {
		Title = "SCP Color",
		Default = HanxFullVisuals.Colors.SCP,
		Callback = function(col) HanxFullVisuals.Colors.SCP = col end,
	})

	addFeatureRow(vObj, {
		Title = "ESP Bear Trap",
		Subtitle = "Highlight bear trap",
		Icon = "flame",
		Key = "Visuals / BearTrapESP",
		Vip = false,
		GetState = function() return HanxFullVisuals.BearTrap end,
		OnToggle = function(v)
			HanxFullVisuals.BearTrap = (v == true)
			if HanxFullVisuals.BearTrap then
				ensureObjectCache()
				HanxFullVisuals.TrapLastScan = 0
			else
				clearAllBearTrapESP()
			end
		end,
	})
	addSpectrumBoxColorControl(vObj, {
		Title = "Bear Trap Color",
		Default = HanxFullVisuals.Colors.BearTrap,
		Callback = function(col) HanxFullVisuals.Colors.BearTrap = col end,
	})

	addVisualSliderControl(vObj, {
		Title = "Object Distance",
		Min = 50,
		Max = 1000,
		Step = 25,
		Default = HanxFullVisuals.Distance,
		Suffix = "m",
		Callback = function(v) HanxFullVisuals.Distance = tonumber(v) or 500 end,
	})
	addVisualSliderControl(vObj, {
		Title = "Fill Transparency",
		Min = 0.1,
		Max = 0.95,
		Step = 0.05,
		Default = HanxFullVisuals.Transparency,
		Suffix = "",
		Callback = function(v) HanxFullVisuals.Transparency = tonumber(v) or 0.7 end,
	})
end

-- ================= COUNTER PARRY MODULES (FREE + VIP) =================
CounterParryFree = (function()
-- ============================================================
--  COUNTER AUTO PARRY (KILLER TAB)
--  Deteksi survivor yang sedang parry + indicator + optional face
--  Suara dihapus. Diperbaiki: cleanup aman, tidak mutasi tabel saat iterasi,
--  guard duplikat indicator, implement OnlyWhenAttacking, PlayerRemoving.
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local CounterParry = {
	Enabled = false,
	Range = 22,
	ShowIndicator = true,
	AutoFace = false,
	OnlyWhenAttacking = false, -- kalau true, hanya aktif saat kamu lagi attack
	RequireKiller = false,     -- kalau true, hanya jalan saat local player killer
}

local Connections = {}
local Indicators = {} -- [character] = BillboardGui
local SeenParry = {}

local function cleanConnections()
	for _, c in ipairs(Connections) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(Connections)
end

local function removeIndicator(char)
	local gui = Indicators[char]
	if gui then
		pcall(function() if gui.Parent then gui:Destroy() end end)
		Indicators[char] = nil
	end
	SeenParry[char] = nil
end

local function clearIndicators()
	local chars = {}
	for char in pairs(Indicators) do chars[#chars + 1] = char end
	for _, char in ipairs(chars) do removeIndicator(char) end
	table.clear(SeenParry)
end

local function isKiller()
	local plr = LocalPlayer
	if not plr then return false end
	if plr.Team and (plr.Team.Name:lower():find("killer") or plr.Team.Name:lower():find("slasher")) then
		return true
	end
	local char = plr.Character
	if char and (char:GetAttribute("Role") == "Killer" or char:GetAttribute("IsKiller") == true) then
		return true
	end
	return false
end

local function isSurvivor(char)
	if not char or char == LocalPlayer.Character then return false end
	local plr = Players:GetPlayerFromCharacter(char)
	if not plr then return false end

	-- Filter killer
	if plr.Team and (plr.Team.Name:lower():find("killer") or plr.Team.Name:lower():find("slasher")) then
		return false
	end
	if char:GetAttribute("Role") == "Killer" or char:GetAttribute("IsKiller") == true then
		return false
	end
	return true
end

local function isParrying(char)
	if not char then return false end

	-- Cek tool parry di tangan
	local tool = char:FindFirstChildOfClass("Tool")
	if tool then
		local n = tool.Name:lower()
		if n:find("parry") or n:find("dagger") then
			return true
		end
	end

	-- Cek attribute
	if char:GetAttribute("IsParrying") == true
		or char:GetAttribute("Parrying") == true
		or char:GetAttribute("UsingParry") == true then
		return true
	end

	-- Cek animation (hanya track yang sedang playing)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if animator then
		local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
		if ok and tracks then
			for _, track in ipairs(tracks) do
				if track.IsPlaying then
					local name = ""
					pcall(function()
						name = string.lower(tostring(track.Name or "") .. " " .. tostring(track.Animation and track.Animation.Name or ""))
					end)
					if name:find("parry") or name:find("dagger") or name:find("block") then
						return true
					end
				end
			end
		end
	end

	return false
end

local function isLocalAttacking()
	local char = LocalPlayer.Character
	if not char then return false end

	for _, attr in ipairs({"IsAttacking", "Attacking", "InAttack", "IsSwinging"}) do
		if char:GetAttribute(attr) == true then return true end
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if animator then
		local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
		if ok and tracks then
			for _, t in ipairs(tracks) do
				if t.IsPlaying then
					local name = ""
					pcall(function()
						name = string.lower(tostring(t.Name or "") .. " " .. tostring(t.Animation and t.Animation.Name or ""))
					end)
					if name:find("attack") or name:find("swing") or name:find("slash") or name:find("stab") then
						return true
					end
				end
			end
		end
	end
	return false
end

local function createIndicator(char)
	-- guard: jika sudah ada dan masih valid, pakai yang lama
	local existing = Indicators[char]
	if existing and existing.Parent then return existing end
	if existing then Indicators[char] = nil end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end

	-- guard duplikat berdasarkan nama
	local found = hrp:FindFirstChild("HanxCounterParryIndicator")
	if found then Indicators[char] = found; return found end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HanxCounterParryIndicator"
	billboard.Adornee = hrp
	billboard.Size = UDim2.fromOffset(120, 36)
	billboard.StudsOffset = Vector3.new(0, 3.2, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 80
	billboard.Parent = hrp

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(255, 60, 80)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.Parent = billboard
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Thickness = 1.2
	stroke.Transparency = 0.3
	stroke.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "PARRYING!"
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.5
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.Parent = frame

	Indicators[char] = billboard
	return billboard
end

local function faceTarget(char)
	if not CounterParry.AutoFace then return end
	local myChar = LocalPlayer.Character
	local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local targetHRP = char and char:FindFirstChild("HumanoidRootPart")
	if not myHRP or not targetHRP then return end

	pcall(function()
		local pos = myHRP.Position
		local lookAt = Vector3.new(targetHRP.Position.X, pos.Y, targetHRP.Position.Z)
		myHRP.CFrame = CFrame.lookAt(pos, lookAt)
	end)
end

local function startCounterParry()
	cleanConnections()
	clearIndicators()

	-- guard: jangan double-start
	if CounterParry._running then return end
	CounterParry._running = true

	local conn = RunService.Heartbeat:Connect(function()
		if not CounterParry.Enabled then return end
		if CounterParry.RequireKiller and not isKiller() then
			-- tetap bersihkan indicator jika ada
			clearIndicators()
			return
		end
		if CounterParry.OnlyWhenAttacking and not isLocalAttacking() then
			clearIndicators()
			table.clear(SeenParry)
			return
		end

		local myChar = LocalPlayer.Character
		local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not myHRP then return end

		local range = math.clamp(tonumber(CounterParry.Range) or 22, 8, 50)
		local seen = {}

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local char = plr.Character
				if char and isSurvivor(char) then
					local hrp = char:FindFirstChild("HumanoidRootPart")
					local hum = char:FindFirstChildOfClass("Humanoid")
					if hrp and hum and hum.Health > 0 then
						local dist = (hrp.Position - myHRP.Position).Magnitude
						if dist <= range and isParrying(char) then
							seen[char] = true

							if CounterParry.ShowIndicator then
								createIndicator(char)
							end

							if not SeenParry[char] then
								SeenParry[char] = true
							end
							faceTarget(char)
						end
					end
				end
			end
		end

		-- bersihkan yang sudah tidak parry (kumpulkan key dulu, baru mutasi)
		local toRemove = {}
		for char in pairs(Indicators) do
			if not seen[char] then toRemove[#toRemove + 1] = char end
		end
		for _, char in ipairs(toRemove) do removeIndicator(char) end

		local toUnsee = {}
		for char in pairs(SeenParry) do
			if not seen[char] then toUnsee[#toUnsee + 1] = char end
		end
		for _, char in ipairs(toUnsee) do SeenParry[char] = nil end
	end)

	table.insert(Connections, conn)

	-- cleanup saat player keluar
	local leaveConn = Players.PlayerRemoving:Connect(function(plr)
		local char = plr.Character
		if char then removeIndicator(char) end
	end)
	table.insert(Connections, leaveConn)
end

local function stopCounterParry()
	CounterParry.Enabled = false
	CounterParry._running = false
	cleanConnections()
	clearIndicators()
end

-- ============================================================
--  API
-- ============================================================
function CounterParry.SetEnabled(value)
	CounterParry.Enabled = value == true
	if CounterParry.Enabled then
		startCounterParry()
	else
		stopCounterParry()
	end
end

function CounterParry.SetRange(value)
	CounterParry.Range = math.clamp(tonumber(value) or 22, 8, 50)
end

function CounterParry.SetShowIndicator(value)
	CounterParry.ShowIndicator = value == true
	if not CounterParry.ShowIndicator then
		clearIndicators()
	end
end

function CounterParry.SetAutoFace(value)
	CounterParry.AutoFace = value == true
end

function CounterParry.SetOnlyWhenAttacking(value)
	CounterParry.OnlyWhenAttacking = value == true
end

function CounterParry.SetRequireKiller(value)
	CounterParry.RequireKiller = value == true
end

function CounterParry.Destroy()
	stopCounterParry()
end

-- contoh pemakaian:
-- CounterParry.SetEnabled(true)
-- CounterParry.SetRange(25)
-- CounterParry.SetAutoFace(true)

return CounterParry

end)()

CounterParryVIP = (function()
-- ============================================================
--  COUNTER AUTO PARRY - VIP (HANX HUB)
--  Versi premium: deteksi lebih akurat, indicator halus (pulse + glow),
--  auto-face smooth (lerp), ring jarak, callback event, performa tinggi.
--  Suara dihapus. Hanya informasi/visual, tidak mem-bypass mekanik game.
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local VIP = {
	Enabled = false,
	Range = 24,
	ShowIndicator = true,
	AutoFace = true,
	OnlyWhenAttacking = false,
	RequireKiller = false,

	-- Visual premium
	IndicatorSize = UDim2.fromOffset(132, 40),
	MaxIndicatorDistance = 90,
	PulseSpeed = 1.6,
	GlowEnabled = true,
	ShowRangeRing = false,
	RangeRingColor = Color3.fromRGB(255, 80, 100),

	-- Auto-face
	FaceSmoothing = 0.18, -- 0..1, makin besar makin cepat
	FaceOnlyOnNew = false,

	-- Callback opsional
	OnParryDetected = nil, -- function(char, player)
	OnParryEnd = nil,      -- function(char, player)
}

local Connections = {}
local Indicators = {}   -- [character] = { gui, frame, stroke, label, tween }
local SeenParry = {}    -- [character] = tick()
local ParryCount = {}   -- [character] = jumlah deteksi
local RangeRing = nil

local function cleanConnections()
	for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
	table.clear(Connections)
end

local function safeDestroy(obj)
	if obj and obj.Parent then pcall(function() obj:Destroy() end) end
end

local function removeIndicator(char)
	local data = Indicators[char]
	if data then
		if data.tween then pcall(function() data.tween:Cancel() end) end
		safeDestroy(data.gui)
		Indicators[char] = nil
	end
	local wasSeen = SeenParry[char] ~= nil
	SeenParry[char] = nil
	if wasSeen and type(VIP.OnParryEnd) == "function" then
		pcall(VIP.OnParryEnd, char, Players:GetPlayerFromCharacter(char))
	end
end

local function clearIndicators()
	local chars = {}
	for c in pairs(Indicators) do chars[#chars + 1] = c end
	for _, c in ipairs(chars) do removeIndicator(c) end
	table.clear(SeenParry)
	table.clear(ParryCount)
end

local function isKiller()
	local plr = LocalPlayer
	if not plr then return false end
	if plr.Team and (plr.Team.Name:lower():find("killer") or plr.Team.Name:lower():find("slasher")) then
		return true
	end
	local char = plr.Character
	if char and (char:GetAttribute("Role") == "Killer" or char:GetAttribute("IsKiller") == true) then
		return true
	end
	return false
end

local function isSurvivor(char)
	if not char or char == LocalPlayer.Character then return false end
	local plr = Players:GetPlayerFromCharacter(char)
	if not plr then return false end
	if plr.Team and (plr.Team.Name:lower():find("killer") or plr.Team.Name:lower():find("slasher")) then
		return false
	end
	if char:GetAttribute("Role") == "Killer" or char:GetAttribute("IsKiller") == true then
		return false
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	return true
end

local function hasParryTool(char)
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then return false end
	local n = tool.Name:lower()
	return n:find("parry") ~= nil or n:find("dagger") ~= nil or n:find("block") ~= nil
end

local function hasParryAttribute(char)
	return char:GetAttribute("IsParrying") == true
		or char:GetAttribute("Parrying") == true
		or char:GetAttribute("UsingParry") == true
		or char:GetAttribute("IsBlocking") == true
		or char:GetAttribute("Blocking") == true
end

local function hasParryAnimation(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then return false end
	local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
	if not (ok and tracks) then return false end
	for _, track in ipairs(tracks) do
		if track.IsPlaying then
			local name = ""
			pcall(function()
				name = string.lower(tostring(track.Name or "") .. " " .. tostring(track.Animation and track.Animation.Name or ""))
			end)
			if name:find("parry") or name:find("dagger") or name:find("block") or name:find("guard") then
				return true
			end
		end
	end
	return false
end

local function isParrying(char)
	if not char then return false end
	return hasParryTool(char) or hasParryAttribute(char) or hasParryAnimation(char)
end

local function isLocalAttacking()
	local char = LocalPlayer.Character
	if not char then return false end
	for _, attr in ipairs({"IsAttacking", "Attacking", "InAttack", "IsSwinging", "Swinging"}) do
		if char:GetAttribute(attr) == true then return true end
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if animator then
		local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
		if ok and tracks then
			for _, t in ipairs(tracks) do
				if t.IsPlaying then
					local name = ""
					pcall(function()
						name = string.lower(tostring(t.Name or "") .. " " .. tostring(t.Animation and t.Animation.Name or ""))
					end)
					if name:find("attack") or name:find("swing") or name:find("slash") or name:find("stab") then
						return true
					end
				end
			end
		end
	end
	return false
end

-- ---------- Visual premium ----------
local function colorForDistance(dist, range)
	-- merah dekat, oranye jauh
	local t = math.clamp(dist / math.max(range, 1), 0, 1)
	return Color3.fromRGB(255, math.floor(60 + 120 * (1 - t)), 80)
end

local function createIndicator(char)
	local existing = Indicators[char]
	if existing and existing.gui and existing.gui.Parent then return existing end
	if existing then Indicators[char] = nil end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end

	local found = hrp:FindFirstChild("HanxCounterParryVIP")
	if found then
		-- rebuild data minimal
		Indicators[char] = { gui = found, frame = found:FindFirstChildOfClass("Frame"), stroke = nil, label = nil, tween = nil }
		return Indicators[char]
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HanxCounterParryVIP"
	billboard.Adornee = hrp
	billboard.Size = VIP.IndicatorSize
	billboard.StudsOffset = Vector3.new(0, 3.6, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = VIP.MaxIndicatorDistance
	billboard.Parent = hrp

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(255, 60, 80)
	frame.BackgroundTransparency = 0.12
	frame.BorderSizePixel = 0
	frame.Parent = billboard
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Thickness = 1.6
	stroke.Transparency = 0.25
	stroke.Parent = frame

	-- glow
	if VIP.GlowEnabled then
		local glow = Instance.new("ImageLabel")
		glow.Name = "Glow"
		glow.Size = UDim2.fromScale(1.6, 2.2)
		glow.Position = UDim2.fromScale(-0.3, -0.6)
		glow.BackgroundTransparency = 1
		glow.Image = "rbxassetid://5028857084" -- soft glow
		glow.ImageColor3 = Color3.fromRGB(255, 80, 100)
		glow.ImageTransparency = 0.55
		glow.ZIndex = 0
		glow.Parent = frame
	end

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "PARRYING"
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.4
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 14
	label.ZIndex = 2
	label.Parent = frame

	local sub = Instance.new("TextLabel")
	sub.Name = "Sub"
	sub.Size = UDim2.new(1, 0, 0, 12)
	sub.Position = UDim2.new(0, 0, 1, -14)
	sub.BackgroundTransparency = 1
	sub.Text = ""
	sub.TextColor3 = Color3.fromRGB(255, 220, 220)
	sub.TextStrokeTransparency = 0.6
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 10
	sub.ZIndex = 2
	sub.Parent = frame

	local data = { gui = billboard, frame = frame, stroke = stroke, label = label, sub = sub, tween = nil, pulseTween = nil }
	Indicators[char] = data

	-- pulse loop (scale size sedikit)
	task.spawn(function()
		while Indicators[char] == data and data.gui and data.gui.Parent do
			local up = TweenService:Create(frame, TweenInfo.new(VIP.PulseSpeed / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = 0.05 })
			local down = TweenService:Create(frame, TweenInfo.new(VIP.PulseSpeed / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = 0.22 })
			up:Play(); up.Completed:Wait()
			if not (Indicators[char] == data) then break end
			down:Play(); down.Completed:Wait()
		end
	end)

	return data
end

local function updateIndicator(char, dist, range)
	local data = Indicators[char]
	if not data or not data.gui or not data.gui.Parent then return end
	local color = colorForDistance(dist, range)
	data.frame.BackgroundColor3 = color
	if data.stroke then data.stroke.Color = color:Lerp(Color3.new(1,1,1), 0.35) end
	if data.sub then
		data.sub.Text = string.format("%.0f st", dist)
	end
end

local function faceTargetSmooth(char)
	if not VIP.AutoFace then return end
	local myChar = LocalPlayer.Character
	local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local targetHRP = char and char:FindFirstChild("HumanoidRootPart")
	if not myHRP or not targetHRP then return end

	pcall(function()
		local pos = myHRP.Position
		local lookAt = Vector3.new(targetHRP.Position.X, pos.Y, targetHRP.Position.Z)
		local targetCF = CFrame.lookAt(pos, lookAt)
		myHRP.CFrame = myHRP.CFrame:Lerp(targetCF, math.clamp(VIP.FaceSmoothing, 0.01, 1))
	end)
end

-- ---------- Range ring ----------
local function ensureRangeRing()
	if not VIP.ShowRangeRing then
		if RangeRing and RangeRing.Parent then RangeRing:Destroy() end
		RangeRing = nil
		return
	end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		if RangeRing and RangeRing.Parent then RangeRing:Destroy(); RangeRing = nil end
		return
	end
	if not RangeRing or not RangeRing.Parent or RangeRing.Parent ~= hrp then
		if RangeRing then pcall(function() RangeRing:Destroy() end) end
		local ring = Instance.new("Part")
		ring.Name = "HanxRangeRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanTouch = false
		ring.CanQuery = false
		ring.CastShadow = false
		ring.Material = Enum.Material.Neon
		ring.Color = VIP.RangeRingColor
		ring.Transparency = 0.75
		ring.Size = Vector3.new(0.2, VIP.Range * 2, VIP.Range * 2)
		ring.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, 0, math.rad(90))
		ring.Parent = workspace
		RangeRing = ring
	end
	-- update pos
	pcall(function()
		RangeRing.Size = Vector3.new(0.2, VIP.Range * 2, VIP.Range * 2)
		RangeRing.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, 0, math.rad(90))
		RangeRing.Color = VIP.RangeRingColor
	end)
end

local function updateRangeRing()
	if not VIP.ShowRangeRing then
		if RangeRing and RangeRing.Parent then RangeRing:Destroy(); RangeRing = nil end
		return
	end
	ensureRangeRing()
end

-- ---------- Main loop ----------
local function startVIP()
	cleanConnections()
	clearIndicators()
	if VIP._running then return end
	VIP._running = true

	local conn = RunService.Heartbeat:Connect(function()
		if not VIP.Enabled then return end
		if VIP.RequireKiller and not isKiller() then
			clearIndicators()
			return
		end
		if VIP.OnlyWhenAttacking and not isLocalAttacking() then
			clearIndicators()
			table.clear(SeenParry)
			return
		end

		local myChar = LocalPlayer.Character
		local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not myHRP then return end

		local range = math.clamp(tonumber(VIP.Range) or 24, 8, 60)
		local seen = {}

		-- kumpulkan survivor + jarak, urutkan terdekat
		local list = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local char = plr.Character
				if char and isSurvivor(char) then
					local hrp = char:FindFirstChild("HumanoidRootPart")
					if hrp then
						local dist = (hrp.Position - myHRP.Position).Magnitude
						if dist <= range and isParrying(char) then
							list[#list + 1] = { char = char, plr = plr, dist = dist }
						end
					end
				end
			end
		end
		table.sort(list, function(a, b) return a.dist < b.dist end)

		for _, e in ipairs(list) do
			local char, plr, dist = e.char, e.plr, e.dist
			seen[char] = true

			if VIP.ShowIndicator then
				local data = createIndicator(char)
				if data then updateIndicator(char, dist, range) end
			end

			if not SeenParry[char] then
				SeenParry[char] = tick()
				ParryCount[char] = (ParryCount[char] or 0) + 1
				if type(VIP.OnParryDetected) == "function" then
					pcall(VIP.OnParryDetected, char, plr)
				end
			end

			-- face: hanya target terdekat jika FaceOnlyOnNew
			if VIP.AutoFace then
				if not VIP.FaceOnlyOnNew or not SeenParry[char] then
					-- lerp ke target terdekat saja (list[1])
				end
			end
		end

		-- auto face ke target terdekat
		if VIP.AutoFace and #list > 0 then
			faceTargetSmooth(list[1].char)
		end

		-- cleanup
		local toRemove = {}
		for char in pairs(Indicators) do
			if not seen[char] then toRemove[#toRemove + 1] = char end
		end
		for _, c in ipairs(toRemove) do removeIndicator(c) end

		local toUnsee = {}
		for char in pairs(SeenParry) do
			if not seen[char] then toUnsee[#toUnsee + 1] = char end
		end
		for _, c in ipairs(toUnsee) do SeenParry[c] = nil end

		-- range ring
		updateRangeRing()
	end)

	table.insert(Connections, conn)

	local leaveConn = Players.PlayerRemoving:Connect(function(plr)
		local char = plr.Character
		if char then removeIndicator(char) end
	end)
	table.insert(Connections, leaveConn)
end

local function stopVIP()
	VIP.Enabled = false
	VIP._running = false
	cleanConnections()
	clearIndicators()
	if RangeRing and RangeRing.Parent then RangeRing:Destroy() end
	RangeRing = nil
end

-- ---------- API ----------
function VIP.SetEnabled(value)
	VIP.Enabled = value == true
	if VIP.Enabled then startVIP() else stopVIP() end
end
function VIP.SetRange(value) VIP.Range = math.clamp(tonumber(value) or 24, 8, 60) end
function VIP.SetShowIndicator(value)
	VIP.ShowIndicator = value == true
	if not VIP.ShowIndicator then clearIndicators() end
end
function VIP.SetAutoFace(value) VIP.AutoFace = value == true end
function VIP.SetOnlyWhenAttacking(value) VIP.OnlyWhenAttacking = value == true end
function VIP.SetRequireKiller(value) VIP.RequireKiller = value == true end
function VIP.SetShowRangeRing(value) VIP.ShowRangeRing = value == true end
function VIP.SetRangeRingColor(color) if typeof(color) == "Color3" then VIP.RangeRingColor = color end end
function VIP.SetFaceSmoothing(value) VIP.FaceSmoothing = math.clamp(tonumber(value) or 0.18, 0.01, 1) end
function VIP.SetPulseSpeed(value) VIP.PulseSpeed = math.clamp(tonumber(value) or 1.6, 0.4, 4) end
function VIP.SetGlowEnabled(value) VIP.GlowEnabled = value == true end
function VIP.Destroy() stopVIP() end

-- helper: daftar survivor yang sedang parry (untuk UI)
function VIP.GetParryingList()
	local out = {}
	for char in pairs(SeenParry) do
		local plr = Players:GetPlayerFromCharacter(char)
		if plr then out[#out + 1] = { player = plr, char = char, count = ParryCount[char] or 0 } end
	end
	return out
end

-- contoh pemakaian:
-- VIP.SetEnabled(true)
-- VIP.SetRange(28)
-- VIP.SetAutoFace(true)
-- VIP.SetShowRangeRing(true)
-- VIP.OnParryDetected = function(char, plr) print("PARRY:", plr and plr.Name) end

return VIP

end)()

-- ============================================================================
-- -- MOONWALK (Hanx) -- floating button = kotak panjang rounded --
-- ============================================================================
HanxMoonwalk = (function()
	local MW1 = { On = false, Spam = 35, Intensity = 30, Float = nil, MoveConn = nil }
	local MW2 = { On = false, Float = nil, MoveConn = nil, CharConn = nil }
	local HANX_SIDE_SPEED, HANX_BACK_SPEED = 1.3, 1.5
	local HANX_INTERVAL, HANX_ROT_INTENSITY = 0.07, 0.9

	local function stopV1()
		if MW1.MoveConn then MW1.MoveConn:Disconnect(); MW1.MoveConn = nil end
		local c = LocalPlayer.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if hum then hum.AutoRotate = true end
	end
	local function startV1()
		stopV1()
		MW1.MoveConn = RunService.RenderStepped:Connect(function()
			if not MW1.On then return end
			local c = LocalPlayer.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			local cam = workspace.CurrentCamera
			if not hum or not hrp or not cam or hum.Health <= 0 then return end
			local st = c:GetAttribute("State")
			if st == "Downed" or st == "Dead" then return end
			if hum.AutoRotate ~= false then hum.AutoRotate = false end
			local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
			local unit = Vector3.new(look.X, 0, look.Z)
			if unit.Magnitude > 0.001 then unit = unit.Unit end
			local unit2 = Vector3.new(right.X, 0, right.Z)
			if unit2.Magnitude > 0.001 then unit2 = unit2.Unit end
			local sw = math.sin(tick() * MW1.Spam)
			local face = CFrame.Angles(0, math.rad(MW1.Intensity * sw), 0) * unit
			hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + face)
			hum:Move(-unit * 1.2 + unit2 * (sw * 1.05), false)
		end)
	end
	local function setV1(v)
		MW1.On = v == true
		if MW1.On then startV1() else stopV1() end
		if MW1.Float and MW1.Float.SetText then MW1.Float.SetText(MW1.On and "MOON V1 ON" or "MOON V1 OFF") end
	end

	local function stopV2()
		if MW2.MoveConn then MW2.MoveConn:Disconnect(); MW2.MoveConn = nil end
		local c = LocalPlayer.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		if hum then hum.AutoRotate = true end
		if hrp then
			local gyro = hrp:FindFirstChild("Hanx_MoonwalkV2Gyro")
			if gyro then gyro:Destroy() end
		end
	end
	local function startV2()
		stopV2()
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		local lastSwitch, direction = 0, 1
		MW2.MoveConn = RunService.RenderStepped:Connect(function()
			if not MW2.On then return end
			local c = LocalPlayer.Character
			local root = c and c:FindFirstChild("HumanoidRootPart")
			local h = c and c:FindFirstChildOfClass("Humanoid")
			if not root or not h or h.Health <= 0 then return end
			local moveDir = h.MoveDirection
			if moveDir.Magnitude > 0 then
				h.AutoRotate = false
				local gyro = root:FindFirstChild("Hanx_MoonwalkV2Gyro")
				if not gyro then
					gyro = Instance.new("BodyGyro")
					gyro.Name = "Hanx_MoonwalkV2Gyro"
					gyro.MaxTorque = Vector3.new(0, 100000, 0)
					gyro.P = 50000
					gyro.Parent = root
				end
				local now = tick()
				if now - lastSwitch >= HANX_INTERVAL then
					direction = -direction
					lastSwitch = now
				end
				local baseLook = CFrame.lookAt(root.Position, root.Position - moveDir)
				local glitchAngle = math.atan2(HANX_SIDE_SPEED, HANX_BACK_SPEED) * HANX_ROT_INTENSITY
				gyro.CFrame = baseLook * CFrame.Angles(0, direction * glitchAngle, 0)
				local forwardGlitch = moveDir * HANX_BACK_SPEED
				local sideGlitch = baseLook.RightVector * (direction * HANX_SIDE_SPEED)
				h:Move(forwardGlitch + sideGlitch, false)
			else
				h.AutoRotate = true
				local gyro = root:FindFirstChild("Hanx_MoonwalkV2Gyro")
				if gyro then gyro:Destroy() end
			end
		end)
	end
	local function setV2(v)
		MW2.On = v == true
		if MW2.On then startV2() else stopV2() end
		if MW2.Float and MW2.Float.SetText then MW2.Float.SetText(MW2.On and "MOON V2 ON" or "MOON V2 OFF") end
	end

	-- floating button: kotak panjang rounded (bukan lancip)
	local function makeFloatButton(text, onClick)
		local btn = make("TextButton", {
			Name = "HanxMoonwalkFloat",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromOffset(18, 140),
			Size = UDim2.fromOffset(150, 40),
			BackgroundColor3 = Theme.Sidebar,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			Text = text or "MOON",
			TextColor3 = WHITE,
			TextSize = fsz(11),
			Font = Enum.Font.GothamBold,
			ZIndex = 60,
		}, GUIRefs.ScreenGui)
		corner(btn, 12)
		stroke(btn, WHITE, 1.2, 0.25)
		local dragging, dragStart, startPos = false, nil, nil
		btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = btn.Position
			end
		end)
		btn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - dragStart
				btn.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
			end
		end)
		btn.MouseButton1Click:Connect(function()
			if onClick then onClick() end
		end)
		return {
			SetText = function(t) if btn and btn.Parent then btn.Text = t end end,
			Destroy = function() if btn and btn.Parent then btn:Destroy() end end,
		}
	end

	local function setFloatV1(on)
		if MW1.Float then MW1.Float.Destroy(); MW1.Float = nil end
		if on then
			MW1.Float = makeFloatButton(MW1.On and "MOON V1 ON" or "MOON V1 OFF", function()
				setV1(not MW1.On)
				if MW1.Float then MW1.Float.SetText(MW1.On and "MOON V1 ON" or "MOON V1 OFF") end
			end)
		end
	end
	local function setFloatV2(on)
		if MW2.Float then MW2.Float.Destroy(); MW2.Float = nil end
		if on then
			MW2.Float = makeFloatButton(MW2.On and "MOON V2 ON" or "MOON V2 OFF", function()
				setV2(not MW2.On)
				if MW2.Float then MW2.Float.SetText(MW2.On and "MOON V2 ON" or "MOON V2 OFF") end
			end)
		end
	end

	local charConnV1 = LocalPlayer.CharacterAdded:Connect(function()
		if MW1.On then task.wait(0.5); if MW1.On then startV1() end end
	end)
	local charConnV2 = LocalPlayer.CharacterAdded:Connect(function()
		if MW2.On then task.wait(0.5); if MW2.On then startV2() end end
	end)
	trackConn(charConnV1); trackConn(charConnV2)

	trackConn(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == Enum.KeyCode.B then
			setV1(not MW1.On)
			if MW1.Float then MW1.Float.SetText(MW1.On and "MOON V1 ON" or "MOON V1 OFF") end
		end
	end))

	return {
		V1 = MW1, V2 = MW2,
		SetV1 = setV1, SetV2 = setV2,
		SetV1Float = setFloatV1, SetV2Float = setFloatV2,
		SetV1Spam = function(v) MW1.Spam = tonumber(v) or 35 end,
		SetV1Intensity = function(v) MW1.Intensity = tonumber(v) or 30 end,
		Destroy = function()
			stopV1(); stopV2()
			if MW1.Float then MW1.Float.Destroy(); MW1.Float = nil end
			if MW2.Float then MW2.Float.Destroy(); MW2.Float = nil end
		end,
	}
end)()

-- ============================================================================
-- -- KILLER --
-- ============================================================================
--=====KILLER COMBAT & TRACKER VIP======----
local function buildKiller()
	local kLeft = sectionCard(GUIRefs.LeftColumn, "KILLER COMBAT")
	addFeatureRow(kLeft, {
		Title = "Auto Parry",
		Subtitle = "Auto parry survivor",
		Icon = "shield",
		Key = "Killer / AutoParry",
		Vip = true,
		SyncKey = "AutoParry",
		GetState = function() return FeatureState.AutoParry end,
	})

	addFeatureRow(kLeft, {
		Title = "Silent Aim Butcher (Free)",
		Subtitle = "Chain Throw auto aim • aim dasar",
		Icon = "target",
		Key = "Killer / ButcherFree",
		Vip = false,
		SyncKey = "ButcherFreeEnabled",
		GetState = function() return FeatureState.ButcherFreeEnabled == true end,
	})

	addFeatureRow(kLeft, {
		Title = "Silent Veil (Free)",
		Subtitle = "Lempar tombak auto aim • hanya dalam lingkaran FOV • anti zigzag",
		Icon = "target",
		Key = "Killer / VeilFree",
		Vip = false,
		SyncKey = "VeilFreeEnabled",
		GetState = function() return FeatureState.VeilFreeEnabled == true end,
		Controls = {
			{ Type = "slider", Label = "FOV Circle", Key = "Killer / VeilFov", Min = 100, Max = 420, Default = 230, Suffix = "px",
			  GetState = function() return FeatureState.VeilVipFov or 230 end },
		},
	})

	-- Counter Parry FREE
	addFeatureRow(kLeft, {
		Title = "Counter Parry (Free)",
		Subtitle = "Deteksi survivor parry + indicator + auto face",
		Icon = "shield",
		Key = "Killer / CounterParryFree",
		Vip = false,
		SyncKey = "CounterParryFree",
		GetState = function() return (CounterParryFree and CounterParryFree.Enabled == true) end,
		OnToggle = function(v)
			if CounterParryFree then CounterParryFree.SetEnabled(v == true) end
		end,
		Controls = {
			{ Type = "toggle", Label = "Show Indicator", Key = "Killer / CP_Free_ShowInd", Default = true,
			  GetState = function() return (CounterParryFree and CounterParryFree.ShowIndicator == true) end },
			{ Type = "toggle", Label = "Auto Face", Key = "Killer / CP_Free_AutoFace", Default = false,
			  GetState = function() return (CounterParryFree and CounterParryFree.AutoFace == true) end },
			{ Type = "toggle", Label = "Only When Attacking", Key = "Killer / CP_Free_OnlyAttack", Default = false,
			  GetState = function() return (CounterParryFree and CounterParryFree.OnlyWhenAttacking == true) end },
			{ Type = "slider", Label = "Range", Key = "Killer / CP_Free_Range", Min = 8, Max = 50, Default = 22, Suffix = " st",
			  GetState = function() return (CounterParryFree and CounterParryFree.Range) or 22 end },
		},
	})

	local kRight = sectionCard(GUIRefs.RightColumn, "KILLER TRACKING")
	addFeatureRow(kRight, {
		Title = "Survivor Tracker",
		Subtitle = "Lacak survivor di map",
		Icon = "radar",
		Key = "Killer / Tracker",
		Vip = true,
		SyncKey = "Tracker",
		GetState = function() return FeatureState.Tracker end,
	})

	addFeatureRow(kRight, {
		Title = "Silent Aim Butcher (VIP)",
		Subtitle = "Full: prediction • range • speed • aim height",
		Icon = "crown",
		Key = "Killer / ButcherVip",
		Vip = true,
		SyncKey = "ButcherVipEnabled",
		GetState = function() return isVipUnlocked() and FeatureState.ButcherVipEnabled == true end,
		Controls = {
			{ Type = "toggle", Label = "Prediction", Key = "Killer / ButcherPredict", Default = true,
			  GetState = function() return FeatureState.ButcherPrediction ~= false end },
			{ Type = "slider", Label = "Pred Multiplier", Key = "Killer / ButcherPredMult", Min = 0, Max = 30, Default = 10, Suffix = "x",
			  GetState = function() return math.floor((tonumber(FeatureState.ButcherPredMult) or 1) * 10 + 0.5) end },
			{ Type = "slider", Label = "Range", Key = "Killer / ButcherRange", Min = 10, Max = 200, Default = 50, Suffix = "m",
			  GetState = function() return FeatureState.ButcherRange or 50 end },
			{ Type = "slider", Label = "Speed", Key = "Killer / ButcherSpeed", Min = 50, Max = 300, Default = 140, Suffix = "",
			  GetState = function() return FeatureState.ButcherSpeed or 140 end },
			{ Type = "slider", Label = "Aim Height Offset", Key = "Killer / ButcherAimH", Min = -4, Max = 6, Default = 1, Suffix = "",
			  GetState = function() return math.floor((tonumber(FeatureState.ButcherAimHeight) or 0.5) * 2 + 0.5) end },
			{ Type = "toggle", Label = "Prioritas HP Rendah", Key = "Killer / ButcherLowHp", Default = false,
			  GetState = function() return FeatureState.ButcherLowHp == true end },
			{ Type = "toggle", Label = "Aim ke Kepala", Key = "Killer / ButcherAimHead", Default = false,
			  GetState = function() return FeatureState.ButcherAimHead == true end },
		},
	})

	addFeatureRow(kRight, {
		Title = "Silent Veil (VIP)",
		Subtitle = "Lock target melayang • jarak jauh bebas arah • anti zigzag",
		Icon = "crown",
		Key = "Killer / VeilVip",
		Vip = true,
		SyncKey = "VeilVipEnabled",
		GetState = function() return isVipUnlocked() and FeatureState.VeilVipEnabled == true end,
		Controls = {
			{ Type = "toggle", Label = "Prediction", Key = "Killer / VeilPredict", Default = true,
			  GetState = function() return FeatureState.VeilVipPredict ~= false end },
			{ Type = "toggle", Label = "Zigzag Brutal", Key = "Killer / VeilZig", Default = true,
			  GetState = function() return FeatureState.VeilVipZig ~= false end },
			{ Type = "slider", Label = "Range", Key = "Killer / VeilRange", Min = 30, Max = 800, Default = 500, Suffix = "m",
			  GetState = function() return FeatureState.VeilVipRange or 500 end },
			{ Type = "slider", Label = "Speed", Key = "Killer / VeilSpeed", Min = 60, Max = 400, Default = 280, Suffix = "",
			  GetState = function() return FeatureState.VeilVipSpeed or 280 end },
			{ Type = "slider", Label = "Drop", Key = "Killer / VeilDrop", Min = 0, Max = 10, Default = 5, Suffix = "x",
			  GetState = function() return math.floor((tonumber(FeatureState.VeilVipDrop) or 0.5) * 10 + 0.5) end },
			{ Type = "toggle", Label = "Target Box", Key = "Killer / VeilMarker", Default = true,
			  GetState = function() return FeatureState.VeilVipMarker ~= false end },
		},
	})

	-- Counter Parry VIP
	addFeatureRow(kRight, {
		Title = "Counter Parry (VIP)",
		Subtitle = "Deteksi maximal + pulse glow + ring jarak + smooth face",
		Icon = "crown",
		Key = "Killer / CounterParryVIP",
		Vip = true,
		SyncKey = "CounterParryVIP",
		GetState = function() return (CounterParryVIP and CounterParryVIP.Enabled == true) end,
		OnToggle = function(v)
			if CounterParryVIP then CounterParryVIP.SetEnabled(v == true) end
		end,
		Controls = {
			{ Type = "toggle", Label = "Show Indicator", Key = "Killer / CP_VIP_ShowInd", Default = true,
			  GetState = function() return (CounterParryVIP and CounterParryVIP.ShowIndicator == true) end },
			{ Type = "toggle", Label = "Auto Face", Key = "Killer / CP_VIP_AutoFace", Default = true,
			  GetState = function() return (CounterParryVIP and CounterParryVIP.AutoFace == true) end },
			{ Type = "toggle", Label = "Only When Attacking", Key = "Killer / CP_VIP_OnlyAttack", Default = false,
			  GetState = function() return (CounterParryVIP and CounterParryVIP.OnlyWhenAttacking == true) end },
			{ Type = "toggle", Label = "Show Range Ring", Key = "Killer / CP_VIP_Ring", Default = false,
			  GetState = function() return (CounterParryVIP and CounterParryVIP.ShowRangeRing == true) end },
			{ Type = "toggle", Label = "Glow", Key = "Killer / CP_VIP_Glow", Default = true,
			  GetState = function() return (CounterParryVIP and CounterParryVIP.GlowEnabled == true) end },
			{ Type = "slider", Label = "Range", Key = "Killer / CP_VIP_Range", Min = 8, Max = 60, Default = 24, Suffix = " st",
			  GetState = function() return (CounterParryVIP and CounterParryVIP.Range) or 24 end },
			{ Type = "slider", Label = "Face Smooth", Key = "Killer / CP_VIP_FaceSmooth", Min = 1, Max = 10, Default = 2, Suffix = "",
			  GetState = function() return math.floor(((CounterParryVIP and CounterParryVIP.FaceSmoothing) or 0.18) * 10 + 0.5) end },
			{ Type = "slider", Label = "Pulse Speed", Key = "Killer / CP_VIP_Pulse", Min = 4, Max = 40, Default = 16, Suffix = "",
			  GetState = function() return math.floor(((CounterParryVIP and CounterParryVIP.PulseSpeed) or 1.6) * 10 + 0.5) end },
		},
	})

	-- Register callbacks (controls invoke Callbacks[key])
	Callbacks = Callbacks or {}
	Callbacks["Killer / CounterParryFree"] = function(v)
		if CounterParryFree then CounterParryFree.SetEnabled(v == true) end
	end
	Callbacks["Killer / CP_Free_ShowInd"] = function(v)
		if CounterParryFree then CounterParryFree.SetShowIndicator(v == true) end
	end
	Callbacks["Killer / CP_Free_AutoFace"] = function(v)
		if CounterParryFree then CounterParryFree.SetAutoFace(v == true) end
	end
	Callbacks["Killer / CP_Free_OnlyAttack"] = function(v)
		if CounterParryFree then CounterParryFree.SetOnlyWhenAttacking(v == true) end
	end
	Callbacks["Killer / CP_Free_Range"] = function(v)
		if CounterParryFree then CounterParryFree.SetRange(v) end
	end

	Callbacks["Killer / CounterParryVIP"] = function(v)
		if CounterParryVIP then CounterParryVIP.SetEnabled(v == true) end
	end
	Callbacks["Killer / CP_VIP_ShowInd"] = function(v)
		if CounterParryVIP then CounterParryVIP.SetShowIndicator(v == true) end
	end
	Callbacks["Killer / CP_VIP_AutoFace"] = function(v)
		if CounterParryVIP then CounterParryVIP.SetAutoFace(v == true) end
	end
	Callbacks["Killer / CP_VIP_OnlyAttack"] = function(v)
		if CounterParryVIP then CounterParryVIP.SetOnlyWhenAttacking(v == true) end
	end
	Callbacks["Killer / CP_VIP_Ring"] = function(v)
		if CounterParryVIP then CounterParryVIP.SetShowRangeRing(v == true) end
	end
	Callbacks["Killer / CP_VIP_Glow"] = function(v)
		if CounterParryVIP then CounterParryVIP.SetGlowEnabled(v == true) end
	end
	Callbacks["Killer / CP_VIP_Range"] = function(v)
		if CounterParryVIP then CounterParryVIP.SetRange(v) end
	end
	Callbacks["Killer / CP_VIP_FaceSmooth"] = function(v)
		if CounterParryVIP then CounterParryVIP.SetFaceSmoothing((tonumber(v) or 2) / 10) end
	end
	Callbacks["Killer / CP_VIP_Pulse"] = function(v)
		if CounterParryVIP then CounterParryVIP.SetPulseSpeed((tonumber(v) or 16) / 10) end
	end
end

-- ============================================================================
-- -- MISC --
-- ============================================================================
--=====MISC FREE & REJOIN & VIP======----
local function addActionRow(parentSection, titleText, subText, iconName, onClick)
	local btn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 48),
		Text = "",
		LayoutOrder = nextOrder(parentSection),
	}, parentSection)
	corner(btn, 14)
	local bStroke = stroke(btn, Theme.Stroke, 1, 0.44)

	addIcon(btn, iconName, 14, WHITE, UDim2.fromOffset(12, 24), Vector2.new(0, 0.5))
	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(34, 7),
		Size = UDim2.new(1, -92, 0, 17),
		Text = titleText,
		TextColor3 = WHITE,
		TextSize = fsz(11.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, btn)
	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(34, 26),
		Size = UDim2.new(1, -92, 0, 15),
		Text = subText,
		TextColor3 = Theme.Muted,
		TextSize = fsz(9.5),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, btn)
	make("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(52, 16),
		Text = "KLIK",
		TextColor3 = WHITE,
		TextSize = fsz(9),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, btn)

	addHover(btn, Theme.Control, Theme.Hover, bStroke, WHITE)
	trackConn(btn.MouseButton1Click:Connect(function()
		pcall(onClick)
	end))
	return btn
end

local function buildMisc()
	local mLeft = sectionCard(GUIRefs.LeftColumn, "SERVER SETTING")
	addActionRow(mLeft, "Fast Rejoin", "Masuk lagi ke server ini • FREE", "refresh-cw", function()
		Callbacks["Misc / Rejoin"](true)
	end)
	addActionRow(mLeft, "Server Hop", "Pindah ke server lain • FREE", "shuffle", function()
		Callbacks["Misc / ServerHop"](true)
	end)
	addActionRow(mLeft, "Server Low", "Pindah ke server paling sepi • FREE", "users", function()
		Callbacks["Misc / ServerLow"](true)
	end)
	addFeatureRow(mLeft, {
		Title = "Anti Lag",
		Subtitle = "Hapus lampu, efek, tekstur & pohon • FREE",
		Icon = "zap",
		Key = "Misc / AntiLag",
		Vip = false,
		SyncKey = "AntiLag",
		GetState = function() return FeatureState.AntiLag == true end,
	})
	addFeatureRow(mLeft, {
		Title = "Boost FPS",
		Subtitle = "Extreme graphics low, FPS up • FREE",
		Icon = "gauge",
		Key = "Misc / BoostFPS",
		Vip = false,
		SyncKey = "BoostFPS",
		GetState = function() return FeatureState.BoostFPS == true end,
	})
	addFeatureRow(mLeft, {
		Title = "Ping Booster",
		Subtitle = "Stabilize ping, less lag spike • FREE",
		Icon = "activity",
		Key = "Misc / PingBooster",
		Vip = false,
		SyncKey = "PingBooster",
		GetState = function() return FeatureState.PingBooster == true end,
	})
	addFeatureRow(mLeft, {
		Title = "Fullbright",
		Subtitle = "Terang penuh, tanpa kabut & bayangan • FREE",
		Icon = "sun",
		Key = "Misc / Fullbright",
		Vip = false,
		SyncKey = "Fullbright",
		GetState = function() return FeatureState.Fullbright == true end,
	})
	addFeatureRow(mLeft, {
		Title = "Free Cursor",
		Subtitle = "Kursor mouse bebas • tombol K • FREE",
		Icon = "mouse-pointer",
		Key = "Misc / CamDBDFreeCursor",
		Vip = false,
		SyncKey = "CamDBDFreeCursor",
		GetState = function() return FeatureState.CamDBDFreeCursor == true end,
	})
	addFeatureRow(mLeft, {
		Title = "Camera DBD",
		Subtitle = "Kamera bahu ala DBD • FREE",
		Icon = "camera",
		Key = "Misc / CamDBD",
		Vip = false,
		SyncKey = "CamDBD",
		GetState = function() return FeatureState.CamDBD == true end,
		Controls = {
			{ Type = "slider", Label = "Jarak", Min = 4, Max = 20, Default = FeatureState.CamDBDZoom or 9, Suffix = "m", Key = "Misc / CamDBDZoom", GetState = function() return FeatureState.CamDBDZoom end },
			{ Type = "slider", Label = "Samping", Min = 0, Max = 6, Default = FeatureState.CamDBDSideOffset or 2.6, Suffix = "m", Key = "Misc / CamDBDSideOffset", GetState = function() return FeatureState.CamDBDSideOffset end },
			{ Type = "slider", Label = "Tinggi", Min = -2, Max = 4, Default = FeatureState.CamDBDHeight or 1.2, Suffix = "m", Key = "Misc / CamDBDHeight", GetState = function() return FeatureState.CamDBDHeight end },
			{ Type = "toggle", Label = "Sisi Kanan", Default = true, Key = "Misc / CamDBDSide", GetState = function() return FeatureState.CamDBDSide == 1 end },
			{ Type = "slider", Label = "Miring", Min = 0, Max = 1, Default = FeatureState.CamDBDLean or 0.35, Suffix = "", Key = "Misc / CamDBDLean", GetState = function() return FeatureState.CamDBDLean end },
		},
	})
	addFeatureRow(mLeft, {
		Title = "Anti AFK",
		Subtitle = "Anti kick idle • FREE",
		Icon = "clock",
		Key = "Misc / AntiAFK",
		Vip = false,
		SyncKey = "AntiAFK",
		GetState = function() return FeatureState.AntiAFK end,
	})

	local mRight = sectionCard(GUIRefs.RightColumn, "SERVER SETTING VIP")
	addFeatureRow(mRight, {
		Title = "Skip Animasi",
		Subtitle = "Lewati animasi kamera saat masuk map • VIP",
		Icon = "fast-forward",
		Key = "Misc / SkipLoading",
		Vip = true,
		SyncKey = "SkipLoading",
		GetState = function() return FeatureState.SkipLoading == true end,
	})
	addFeatureRow(mRight, {
		Title = "HD Mode",
		Subtitle = "Grafis, tekstur & bayangan maksimal • VIP",
		Icon = "monitor",
		Key = "Misc / HDMode",
		Vip = true,
		SyncKey = "HDMode",
		GetState = function() return FeatureState.HDMode == true end,
	})
end

-- ============================================================================
-- -- CONFIG (SAVE + MULTI LOAD + AUTO LOAD) --
-- ============================================================================
--=====CONFIG PRESETS & AUTO LOAD FREE======----
local function buildConfig()
	local cLeft = sectionCard(GUIRefs.LeftColumn, "CONFIG PRESETS (SAVE & MULTI LOAD)")

	local presetCard = make("Frame", {
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 168),
	}, cLeft)
	corner(presetCard, 14)
	stroke(presetCard, Theme.Stroke, 1, 0.42)
	pad(presetCard, 10, 10, 10, 10)

	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "Config Slot Name",
		TextColor3 = WHITE,
		TextSize = fsz(11),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, presetCard)

	local slotInput = make("TextBox", {
		ClearTextOnFocus = false,
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.22,
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 30),
		PlaceholderText = "default / survivor / killer...",
		PlaceholderColor3 = Theme.Muted,
		Text = FeatureState.ActiveSlotName or "default",
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
	}, presetCard)
	corner(slotInput, 9)
	stroke(slotInput, Theme.Stroke, 1, 0.4)

	local saveBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Accent,
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(0.49, -2, 0, 28),
		Text = "Save Config",
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
	}, presetCard)
	corner(saveBtn, 9)

	local loadBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.AccentDeep,
		Position = UDim2.new(0.51, 2, 0, 56),
		Size = UDim2.new(0.49, -2, 0, 28),
		Text = "Load Config",
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamBold,
	}, presetCard)
	corner(loadBtn, 9)
	stroke(loadBtn, Theme.Stroke, 1, 0.35)

	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 90),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Multi Load Slots (tap to load):",
		TextColor3 = Theme.Muted,
		TextSize = fsz(9.5),
		Font = Enum.Font.GothamSemibold,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, presetCard)

	local slotChipsRow = make("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 106),
		Size = UDim2.new(1, 0, 0, 26),
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Stroke,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
	}, presetCard)
	listLayout(slotChipsRow, Enum.FillDirection.Horizontal, 6)

	local cfgStatusLbl = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 134),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Active slot: " .. safeToString(FeatureState.ActiveSlotName, "default"),
		TextColor3 = WHITE,
		TextSize = fsz(9),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, presetCard)

	local function rebuildSlotChips()
		for _, child in ipairs(slotChipsRow:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		for _, slotName in ipairs(ConfigManager.ListSlots()) do
			local isSelected = (slotName == FeatureState.ActiveSlotName)
			local chip = make("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = isSelected and Theme.Accent or Theme.Section,
				Size = UDim2.fromOffset(78, 22),
				Text = slotName,
				TextColor3 = WHITE,
				TextSize = fsz(9.5),
				Font = Enum.Font.GothamBold,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, slotChipsRow)
			corner(chip, 7)
			stroke(chip, Theme.Stroke, 1, isSelected and 0.15 or 0.45)

			trackConn(chip.MouseButton1Click:Connect(function()
				slotInput.Text = slotName
				local ok, msg = ConfigManager.LoadSlot(slotName)
				cfgStatusLbl.Text = safeToString(msg, "")
				if ok then rebuildSlotChips() end
			end))
		end
	end

	trackConn(saveBtn.MouseButton1Click:Connect(function()
		local ok, msg = ConfigManager.SaveSlot(slotInput.Text)
		cfgStatusLbl.Text = safeToString(msg, "")
		if ok then rebuildSlotChips() end
	end))

	trackConn(loadBtn.MouseButton1Click:Connect(function()
		local ok, msg = ConfigManager.LoadSlot(slotInput.Text)
		cfgStatusLbl.Text = safeToString(msg, "")
		if ok then rebuildSlotChips() end
	end))

	rebuildSlotChips()

	local cRight = sectionCard(GUIRefs.RightColumn, "AUTO LOAD & WINDOW")

	addFeatureRow(cRight, {
		Title = "Auto Load Config",
		Subtitle = "Auto load slot",
		Icon = "zap",
		Key = "Config / AutoLoadToggle",
		Vip = false,
		SyncKey = "AutoLoadEnabled",
		GetState = function() return FeatureState.AutoLoadEnabled == true end,
	})

	addFeatureRow(cRight, {
		Title = "Reset Position",
		Subtitle = "GUI ke tengah layar",
		Icon = "rotate-ccw",
		Key = "Config / ResetPos",
		Vip = false,
	})

	addFeatureRow(cRight, {
		Title = "Copy User ID",
		Subtitle = "Copy UserId • FREE",
		Icon = "copy",
		Key = "Config / CopyUserId",
		Vip = false,
	})
end

Callbacks["Config / AutoLoadToggle"] = function(v)
	local slotName = FeatureState.ActiveSlotName or FeatureState.AutoLoadSlotName or "default"
	if v == true and not SharedEnv.HanxHubV4_ConfigSlots[slotName] then
		ConfigManager.SaveSlot(slotName)
	end
	ConfigManager.SetAutoLoad(v == true, slotName)
end


-- ============================================================================
-- -- SURVIVOR (TWIST OF FATE — FREE FOV-BOUND AIM & VIP 360° OMNI-AIM) --
-- ============================================================================

local function buildSurvivor()
	local LP = LocalPlayer
	local ReplicatedStorageRef = ReplicatedStorage
	local ProximityPromptService = game:GetService("ProximityPromptService")
	local rawSpawn = task.spawn

	-- MOONWALK (Hanx) - di tab Survivor, kaya auto parry
	local moveSec = sectionCard(GUIRefs.LeftColumn, "MOVEMENT")
	addFeatureRow(moveSec, {
		Title = "Moonwalk V2",
		Subtitle = "Moonwalk glitch V2 + floating button • FREE",
		Icon = "fast-forward",
		Key = "Survivor / MoonwalkV2",
		Vip = false,
		SyncKey = "MoonwalkV2",
		GetState = function() return (HanxMoonwalk and HanxMoonwalk.V2 and HanxMoonwalk.V2.On == true) end,
		OnToggle = function(v)
			if HanxMoonwalk then HanxMoonwalk.SetV2(v == true) end
		end,
		Controls = {
			{ Type = "toggle", Label = "Show Floating Button V2", Key = "Survivor / MW2_Float", Default = false,
			  GetState = function() return (HanxMoonwalk and HanxMoonwalk.V2 and HanxMoonwalk.V2.Float ~= nil) end },
		},
	})
	addFeatureRow(moveSec, {
		Title = "Moonwalk V1",
		Subtitle = "Moonwalk klasik (tombol B) • FREE",
		Icon = "rotate-ccw",
		Key = "Survivor / MoonwalkV1",
		Vip = false,
		SyncKey = "MoonwalkV1",
		GetState = function() return (HanxMoonwalk and HanxMoonwalk.V1 and HanxMoonwalk.V1.On == true) end,
		OnToggle = function(v)
			if HanxMoonwalk then HanxMoonwalk.SetV1(v == true) end
		end,
		Controls = {
			{ Type = "toggle", Label = "Show Floating Button V1", Key = "Survivor / MW1_Float", Default = false,
			  GetState = function() return (HanxMoonwalk and HanxMoonwalk.V1 and HanxMoonwalk.V1.Float ~= nil) end },
			{ Type = "slider", Label = "V1 Spam Speed", Key = "Survivor / MW1_Spam", Min = 1, Max = 50, Default = 35, Suffix = "",
			  GetState = function() return (HanxMoonwalk and HanxMoonwalk.V1 and HanxMoonwalk.V1.Spam) or 35 end },
			{ Type = "slider", Label = "V1 Intensity", Key = "Survivor / MW1_Intensity", Min = 1, Max = 60, Default = 30, Suffix = "",
			  GetState = function() return (HanxMoonwalk and HanxMoonwalk.V1 and HanxMoonwalk.V1.Intensity) or 30 end },
		},
	})

	Callbacks = Callbacks or {}
	Callbacks["Survivor / MoonwalkV2"] = function(v)
		if HanxMoonwalk then HanxMoonwalk.SetV2(v == true) end
	end
	Callbacks["Survivor / MW2_Float"] = function(v)
		if HanxMoonwalk then HanxMoonwalk.SetV2Float(v == true) end
	end
	Callbacks["Survivor / MoonwalkV1"] = function(v)
		if HanxMoonwalk then HanxMoonwalk.SetV1(v == true) end
	end
	Callbacks["Survivor / MW1_Float"] = function(v)
		if HanxMoonwalk then HanxMoonwalk.SetV1Float(v == true) end
	end
	Callbacks["Survivor / MW1_Spam"] = function(v)
		if HanxMoonwalk then HanxMoonwalk.SetV1Spam(v) end
	end
	Callbacks["Survivor / MW1_Intensity"] = function(v)
		if HanxMoonwalk then HanxMoonwalk.SetV1Intensity(v) end
	end

	-- [HANX PATCH] status debug: baca getgenv().HanxHubV4_TofStatus kapan saja
	SharedEnv.HanxHubV4_TofStatus = SharedEnv.HanxHubV4_TofStatus or {}
	local tofStatus = SharedEnv.HanxHubV4_TofStatus
	local function setTofStatus(k, v)
		tofStatus[k] = v
	end

	-- [HANX PATCH] pencari nama toleran (beda huruf besar/kecil, beda versi modul)
	local function fuzzyChild(parent, wanted, recursive)
		if not parent then return nil end
		local direct = safeFind(parent, wanted, recursive)
		if direct then return direct end
		local lw = string.lower(safeToString(wanted, ""))
		local ok, kids = pcall(function() return parent:GetChildren() end)
		if ok then
			for _, c in ipairs(kids) do
				local n = string.lower(safeToString(c.Name, ""))
				if n == lw or string.find(n, lw, 1, true) then return c end
			end
		end
		if recursive then
			local okD, descs = pcall(function() return parent:GetDescendants() end)
			if okD then
				for _, d in ipairs(descs) do
					local n = string.lower(safeToString(d.Name, ""))
					if string.find(n, lw, 1, true) then return d end
				end
			end
		end
		return nil
	end

	local function findTofFolder()
		local mods = safeFind(ReplicatedStorageRef, "Modules", false) or fuzzyChild(ReplicatedStorageRef, "modules", false)
		local items = mods and (safeFind(mods, "Items", false) or fuzzyChild(mods, "items", false))
		if not items then return nil end
		return safeFind(items, "TwistOfFate", false)
			or safeFind(items, "Twistoffate", false)
			or fuzzyChild(items, "twist", false)
			or fuzzyChild(items, "fate", false)
	end

	local function findTofModuleScript(keyword)
		local tof = findTofFolder()
		local found = tof and fuzzyChild(tof, keyword, true)
		if found and found:IsA("ModuleScript") then return found end
		local ok, descs = pcall(function() return ReplicatedStorageRef:GetDescendants() end)
		if not ok then return nil end
		local lk = string.lower(safeToString(keyword, ""))
		for _, d in ipairs(descs) do
			if d:IsA("ModuleScript") then
				local n = string.lower(safeToString(d.Name, ""))
				if string.find(n, lk, 1, true) then
					local fn = string.lower(safeToString(d:GetFullName(), ""))
					if string.find(fn, "twist", 1, true) or string.find(fn, "fate", 1, true) then
						return d
					end
				end
			end
		end
		return nil
	end

	-- [HANX PATCH] daftar RemoteEvent TOF yang arahnya boleh diubah (nama apa pun)
	local tofRemoteSet = setmetatable({}, { __mode = "k" })
	local function refreshTofRemoteSet()
		local remotes = safeFind(ReplicatedStorageRef, "Remotes", false) or fuzzyChild(ReplicatedStorageRef, "remotes", false)
		if not remotes then return end
		local roots = {}
		local items = safeFind(remotes, "Items", false) or fuzzyChild(remotes, "items", false)
		if items then table.insert(roots, items) end
		local tof = findTofFolder()
		if tof then table.insert(roots, tof) end
		local function consider(inst)
			if not inst or not inst:IsA("RemoteEvent") then return end
			local n = string.lower(safeToString(inst.Name, ""))
			local fn = string.lower(safeToString(inst:GetFullName(), ""))
			if string.find(n, "twist", 1, true) or string.find(n, "fate", 1, true)
				or string.find(n, "emperor", 1, true) or string.find(n, "cast", 1, true)
				or string.find(fn, "twist", 1, true) or string.find(fn, "fate", 1, true) then
				tofRemoteSet[inst] = true
			end
		end
		local count = 0
		for _, root in ipairs(roots) do
			local ok, descs = pcall(function() return root:GetDescendants() end)
			if ok then
				for _, d in ipairs(descs) do
					if count < 400 then consider(d); count += 1 end
				end
			end
		end
		setTofStatus("remoteCount", count)
	end

	local function isTofRemote(inst)
		if tofRemoteSet[inst] then return true end
		local n = string.lower(safeToString(inst.Name, ""))
		if string.find(n, "twist", 1, true) or string.find(n, "fate", 1, true)
			or string.find(n, "emperor", 1, true) or string.find(n, "castray", 1, true) then
			tofRemoteSet[inst] = true
			return true
		end
		return false
	end

	local function isOn(v)
		return v == true
	end

	-- Paksa semua toggle default OFF saat awal (SEKALI SAJA, jangan reset tiap ganti tab)
	if not SharedEnv.HanxHubV4_SurvivorDefaultsSet then
		SharedEnv.HanxHubV4_SurvivorDefaultsSet = true
		FeatureState.TofFreeEnable = false
		FeatureState.TofFreeZigZag = false
		FeatureState.TofFreeShowCircle = false
		FeatureState.TofFreeShowLaser = false

		FeatureState.TofVipEnable = false
		FeatureState.TofVipCamLock = false
		FeatureState.TofVipIgnoreFov = false
		FeatureState.TofVipZigZag = false
		FeatureState.TofVipLaser = false
		FeatureState.TofVipLaserOnlyAim = false
		FeatureState.TofVipTargetBox = false
		FeatureState.TofVipHitText = false

		-- Default state Auto Parry (FREE & VIP)
		FeatureState.ParryFreeEnable = false
		FeatureState.ParryFreeRing = false
		FeatureState.ParryFreeRange = safeClamp(tonumber(FeatureState.ParryFreeRange) or 14, 5, 35)
		FeatureState.ParryFreeFace = safeClamp(tonumber(FeatureState.ParryFreeFace) or 8, 0, 10)
		FeatureState.ParryFreeFaceOn = true
		FeatureState.ParryFreeAggr = safeClamp(tonumber(FeatureState.ParryFreeAggr) or 0, 0, 100)

		FeatureState.ParryVipEnable = false
		FeatureState.ParryVipRange = safeClamp(tonumber(FeatureState.ParryVipRange) or 16, 8, 45)
		FeatureState.ParryVipDelayMs = safeClamp(tonumber(FeatureState.ParryVipDelayMs) or 0, 0, 350)
		FeatureState.ParryVipExtend = safeClamp(tonumber(FeatureState.ParryVipExtend) or 6, 0, 25)
		FeatureState.ParryVipFace = safeClamp(tonumber(FeatureState.ParryVipFace) or 9, 0, 10)
		FeatureState.ParryVipPingComp = safeClamp(tonumber(FeatureState.ParryVipPingComp) or 75, 0, 200)
		FeatureState.ParryVipOffset = safeClamp(tonumber(FeatureState.ParryVipOffset) or 0, -80, 80)
		FeatureState.ParryVipRing = false
		FeatureState.ParryVipWarn = false
		FeatureState.ParryVipAntiFake = false
		FeatureState.ParryVipAntiMiss = false
		FeatureState.ParryVipPing = false
		FeatureState.ParryVipHighPing = false
		FeatureState.ParryVipNewAnim = false
		FeatureState.ParryVipAggr = false
	end

	local lastReloadAt = 0
	local lastShotAt = 0 -- [VIP FIX] waktu tembakan terakhir; remote reload hanya dikirim sesudah menembak

	-- [ANTI SELF-HIT] Selama tembakan, badan sendiri dibuat "tembus" untuk raycast/query (CanQuery=false sebentar),
	-- lalu dikembalikan otomatis. Mencegah peluru membentur badan sendiri saat membidik ke belakang.
	-- [DIMATIKAN] dua trik anti self-hit di bawah belum terbukti dan kemungkinan memperparah (peluru memantul / origin ditolak).
	-- Ubah ke true hanya untuk eksperimen.
	local ANTI_SELF_EXPERIMENT = false
	

	-- Debug log tembakan: jalankan `getgenv().HANX_TOF_DEBUG = true` sebelum menembak, lihat console (F9) / kirim hasilnya.
	local function dbgFmt(v, d)
		local t = typeof(v)
		if t == "Vector3" then
			return string.format("V3(%.2f,%.2f,%.2f |%.2f|)", v.X, v.Y, v.Z, v.Magnitude)
		elseif t == "CFrame" then
			local p, l = v.Position, v.LookVector
			return string.format("CF(pos %.1f,%.1f,%.1f look %.2f,%.2f,%.2f)", p.X, p.Y, p.Z, l.X, l.Y, l.Z)
		elseif t == "Instance" then
			return "Inst(" .. v:GetFullName() .. ")"
		elseif t == "table" then
			if (d or 0) > 1 then return "{...}" end
			local out = {}
			for k, x in pairs(v) do out[#out + 1] = tostring(k) .. "=" .. dbgFmt(x, (d or 0) + 1) end
			return "{" .. table.concat(out, ", ") .. "}"
		end
		return tostring(v)
	end

	local selfQueryOff = {}
	local selfQueryUntil = 0
	local selfQueryWatching = false
	local function clearSelfQuery(duration)
		if not ANTI_SELF_EXPERIMENT then return end
		local ch = LP.Character
		if not ch then return end
		selfQueryUntil = math.max(selfQueryUntil, os.clock() + (duration or 0.45))
		for _, d in ipairs(ch:GetDescendants()) do
			if d:IsA("BasePart") and d.CanQuery and not selfQueryOff[d] then
				selfQueryOff[d] = true
				pcall(function() d.CanQuery = false end)
			end
		end
		if selfQueryWatching then return end
		selfQueryWatching = true
		task.spawn(function()
			while os.clock() < selfQueryUntil and not unloaded do task.wait(0.05) end
			for part in pairs(selfQueryOff) do
				pcall(function() if part and part.Parent then part.CanQuery = true end end)
				selfQueryOff[part] = nil
			end
			selfQueryWatching = false
		end)
	end

	-- Jika garis tembak dari moncong melewati badan sendiri, geser titik asal ke luar badan.
	-- [HANX PATCH] SELALU AKTIF. Ini yang mencegah peluru kena diri sendiri saat nembak
	-- ke samping/belakang: titik lahir peluru digeser sampai lewat seluruh bagian badan.
	SharedEnv.HanxHubV4_SelfClear = function(origin, dir, targetPos)
		local ch = LP.Character
		if not ch or typeof(origin) ~= "Vector3" or typeof(dir) ~= "Vector3" then return origin end
		if dir.Magnitude < 0.01 then return origin end
		local d = dir.Unit
		local shift = 0
		local function testPart(p)
			if not (p and p:IsA("BasePart")) then return end
			local r = (p.Size.Magnitude * 0.5) + 0.45
			local t = (p.Position - origin):Dot(d)
			if t > -1 then
				local closest = origin + d * math.max(t, 0)
				if (p.Position - closest).Magnitude <= r then
					shift = math.max(shift, t + r + 0.8)
				end
			end
		end
		for _, p in ipairs(ch:GetChildren()) do
			testPart(p)
			-- [HANX FIX] senjata juga dicek: peluru tidak boleh lahir di dalam gun sendiri
			if p:IsA("Tool") then
				for _, dsc in ipairs(p:GetDescendants()) do testPart(dsc) end
			end
		end
		if shift <= 0 then return origin end
		-- [HANX FIX] Jangan pernah geser titik asal sampai LEWAT target. Dulu di jarak
		-- dekat titik asal pindah ke belakang killer, jadi arah tembak berbalik.
		local cap = 7
		if typeof(targetPos) == "Vector3" then
			cap = math.min(cap, math.max(0, (targetPos - origin).Magnitude - 2))
		end
		return origin + d * math.min(shift, cap)
	end
	local hitCache = setmetatable({}, { __mode = "k" })
	local zzSign = 1
	local zzAt = 0

	local function isFreeActive()
		return (not unloaded) and isTokenValid() and isOn(FeatureState.TofFreeEnable)
	end

	local function isVipActive()
		return (not unloaded) and isTokenValid() and isOn(FeatureState.TofVipEnable) and isVipUnlocked()
	end

	local function getVipRange()
		return safeClamp(tonumber(FeatureState.TofVipRange) or 450, 50, 2000)
	end

	local function getVipFov()
		return safeClamp(tonumber(FeatureState.TofVipFov) or 180, 15, 180)
	end

	local function getFreeFov()
		return safeClamp(tonumber(FeatureState.TofFreeFov) or 90, 15, 180)
	end

	local function getLaserMaxLen()
		return safeClamp(tonumber(FeatureState.TofVipLaserLen) or 550, 50, 1200)
	end

	local function getLaserThick()
		return safeClamp((tonumber(FeatureState.TofVipLaserThick) or 16) / 100, 0.05, 0.6)
	end

	local function getTOFTool(ch)
		if ch and ch.Parent then
			local direct = ch:FindFirstChild("Twist of Fate", true)
			if direct then return direct end
			for _, d in ipairs(ch:GetChildren()) do
				if d:IsA("Tool") then
					local n = string.lower(safeToString(d.Name, ""))
					if string.find(n, "twist", 1, true) or string.find(n, "fate", 1, true) or string.find(n, "emperor", 1, true) then
						return d
					end
				end
			end
		end
		local bp = LP and LP:FindFirstChildOfClass("Backpack")
		if bp then
			for _, d in ipairs(bp:GetChildren()) do
				if d:IsA("Tool") then
					local n = string.lower(safeToString(d.Name, ""))
					if string.find(n, "twist", 1, true) or string.find(n, "fate", 1, true) or string.find(n, "emperor", 1, true) then
						return d
					end
				end
			end
		end
		return nil
	end

	local function hasTOFEquippedOrOwned(ch)
		if ch and ch.Parent then
			if ch:FindFirstChild("Twist of Fate", true) then return true end
			for _, d in ipairs(ch:GetChildren()) do
				if d:IsA("Tool") then
					local n = string.lower(safeToString(d.Name, ""))
					if string.find(n, "twist", 1, true) or string.find(n, "fate", 1, true) or string.find(n, "emperor", 1, true) then
						return true
					end
				end
			end
		end
		local eq = string.lower(safeToString(LP:GetAttribute("EquippedItem"), ""))
		if string.find(eq, "twist", 1, true) or string.find(eq, "fate", 1, true) then
			return true
		end
		return false
	end

	local function getTOFGunPart(ch)
		local tool = ch and getTOFTool(ch)
		if not tool then return nil end
		local rightArm = tool:FindFirstChild("Right Arm", true)
		if rightArm then
			for _, name in ipairs({ "gun", "EmperorGun" }) do
				local gun = rightArm:FindFirstChild(name)
				if gun then
					if gun:IsA("BasePart") then return gun end
					local part = gun:FindFirstChildWhichIsA("BasePart", true)
					if part then return part end
				end
			end
		end
		if tool:IsA("BasePart") then return tool end
		return tool:FindFirstChildWhichIsA("BasePart", true)
	end

	-- Muzzle origin sama persis engine Twist of Fate (hindari self-hit)
	local function getOriginPos(ch)
		if ch and ch.Parent then
			local hrp = ch:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:IsA("BasePart") then
				-- dari TwistoffateEffects: HRP * (0.7, 1.373, -2.5)
				return (hrp.CFrame * CFrame.new(0.7, 1.373, -2.5)).Position
			end
			local gunPart = getTOFGunPart(ch)
			if gunPart and gunPart.Parent then return gunPart.Position end
			local head = ch:FindFirstChild("Head")
			if head and head:IsA("BasePart") then return head.Position end
		end
		local cam = workspace.CurrentCamera
		return cam and cam.CFrame.Position or nil
	end

	local killerFolderCache = nil
	local function killerFolder()
		if killerFolderCache and killerFolderCache.Parent then return killerFolderCache end
		killerFolderCache = nil
		for _, n in ipairs({ "Killers", "Killer", "Monsters", "Monster", "Enemies", "Enemy", "Zombies", "Bots" }) do
			local f = workspace:FindFirstChild(n)
			if f then
				killerFolderCache = f
				break
			end
		end
		return killerFolderCache
	end

	-- [HANX PATCH] VIP: HANYA model killer. Survivor / pemain biasa tidak boleh dikunci.
	local function isKillerModel(p, char)
		if not char or not char.Parent then return false end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health <= 0 then return false end

		local function txt(v) return string.lower(safeToString(v, "")) end
		local function hasWord(t, w) return string.find(t, w, 1, true) ~= nil end
		local function isKillerText(t)
			return hasWord(t, "killer") or hasWord(t, "monster") or hasWord(t, "enemy") or hasWord(t, "zombie")
		end
		local function isSurvivorText(t)
			return hasWord(t, "survivor") or hasWord(t, "innocent") or hasWord(t, "civilian") or hasWord(t, "human")
		end

		-- 0. Penanda survivor yang jelas: langsung tolak
		local marks = { "Role", "role", "TeamRole", "Type", "Kind", "kind" }
		for _, k in ipairs(marks) do
			local v = char:GetAttribute(k)
			if type(v) == "string" and isSurvivorText(txt(v)) then return false end
		end
		if p then
			for _, k in ipairs(marks) do
				local v = p:GetAttribute(k)
				if type(v) == "string" and isSurvivorText(txt(v)) then return false end
			end
			if p.Team and isSurvivorText(txt(p.Team.Name)) then return false end
		end

		-- 1. Script / penanda di dalam model killer
		for _, n in ipairs({ "Lookscriptkiller", "KillerScript", "Killerscript", "KillerAI" }) do
			if char:FindFirstChild(n, true) then return true end
		end

		-- 2. Tag Roblox (CollectionService)
		local okT, tags = pcall(function()
			return game:GetService("CollectionService"):GetTags(char)
		end)
		if okT and type(tags) == "table" then
			for _, t in ipairs(tags) do
				if isKillerText(txt(t)) then return true end
			end
		end

		-- 3. Atribut di model
		for _, k in ipairs({ "Role", "role", "TeamRole", "IsKiller", "Killer", "IsMonster", "Monster", "Type", "Kind" }) do
			local v = char:GetAttribute(k)
			if type(v) == "string" then
				if isKillerText(txt(v)) then return true end
			elseif typeof(v) == "boolean" and v == true then
				return true
			end
		end

		-- 4. Atribut pemain + team
		if p then
			for _, k in ipairs({ "Role", "role", "TeamRole", "IsKiller", "Killer", "IsMonster" }) do
				local v = p:GetAttribute(k)
				if type(v) == "string" then
					if isKillerText(txt(v)) then return true end
				elseif typeof(v) == "boolean" and v == true then
					return true
				end
			end
			if p.Team and isKillerText(txt(p.Team.Name)) then return true end
			if type(isKillerPlayer) == "function" then
				local ok, res = pcall(isKillerPlayer, p)
				if ok and res == true then return true end
			end
		end

		-- 5. Folder killer di workspace
		local kf = killerFolder()
		if kf and char:IsDescendantOf(kf) then return true end

		-- 6. Nama keyword: HANYA model bot, bukan karakter pemain
		if not p then
			local n = txt(char.Name)
			for _, kw in ipairs({ "killer", "zombie", "slasher", "stalker", "hunter", "monster", "abysswalker", "masked" }) do
				if hasWord(n, kw) then return true end
			end
		end
		return false
	end

	local function getKillerAnchor(kc)
		if not kc or not kc.Parent then return nil, nil end
		local hrp = kc:FindFirstChild("HumanoidRootPart")
		local torso = kc:FindFirstChild("UpperTorso") or kc:FindFirstChild("Torso")
		local head = kc:FindFirstChild("Head")
		local base = (torso and torso:IsA("BasePart") and torso)
			or (hrp and hrp:IsA("BasePart") and hrp)
			or (head and head:IsA("BasePart") and head)
			or kc:FindFirstChildWhichIsA("BasePart", true)
		if not (base and base:IsA("BasePart")) then return nil, nil end

		local center = base.Position
		if hrp and hrp:IsA("BasePart") then
			center = hrp.Position + Vector3.new(0, 0.25, 0)
		elseif head and head:IsA("BasePart") then
			center = head.Position - Vector3.new(0, 0.4, 0)
		end
		return base, center
	end

	-- Radius lingkaran FOV di layar (piksel). Dipakai untuk MENGGAMBAR dan untuk MENGUNCI,
	-- supaya killer yang terlihat di dalam lingkaran pasti ikut terkunci.
	SharedEnv.HanxHubV4_FovRadius = function(cam, fovDeg)
		if not cam then return 0 end
		local halfFov = math.rad(safeClamp(fovDeg * 0.5, 1, 85))
		local halfV = math.rad(safeClamp(cam.FieldOfView * 0.5, 5, 60))
		local r = (cam.ViewportSize.Y * 0.5) * math.tan(halfFov) / math.tan(halfV)
		local cap = math.max(16, math.min(cam.ViewportSize.X, cam.ViewportSize.Y) * 0.48)
		return safeClamp(r, 12, cap)
	end

	-- [HANX FIX] Cek FOV pakai lingkaran layar, bukan sudut kerucut kamera.
	-- Dulu killer di sisi kiri/kanan lingkaran terlihat di dalam tapi tidak terkunci.
	local function isPosInFov(pos, fovDeg)
		local cam = workspace.CurrentCamera
		if not cam or typeof(pos) ~= "Vector3" then return false end
		local sp, onScreen = cam:WorldToViewportPoint(pos)
		if not onScreen or sp.Z <= 0 then return false end
		local r = SharedEnv.HanxHubV4_FovRadius(cam, fovDeg)
		if r <= 0 then return false end
		local d = (Vector2.new(sp.X, sp.Y) - cam.ViewportSize * 0.5).Magnitude
		return d <= r
	end

	-- FREE: wajib ada di dalam FOV kamera (kalau killer tidak ada di FOV, return nil agar nembak arah kamera biasa)
	-- VIP: bebas hadap ke arah mana aja (360° omni) dalam Max Lock Range
	-- Cache target singkat agar saat pitch kamera ekstrem / 1 frame miss scan, VIP tetap lock
	local lastKillCache = { char = nil, part = nil, pos = nil, at = 0 }
	-- [HANX PATCH] target lengket: sekali kena, tetap target yang itu supaya tembakan berikutnya tidak pindah orang
	local vipStickyTarget, freeStickyTarget = nil, nil

	local function considerKiller(char, originPos, maxDist, isOmni, ignoreFov, fovDeg, best)
		if not char or not char.Parent then return best end
		local part, pos = getKillerAnchor(char)
		if not (part and typeof(pos) == "Vector3") then return best end
		local dist = typeof(originPos) == "Vector3" and (pos - originPos).Magnitude or 0
		if dist > maxDist then return best end
		local allowed = false
		if isOmni then
			allowed = ignoreFov or isPosInFov(pos, fovDeg)
		else
			allowed = isPosInFov(pos, fovDeg)
		end
		if allowed and dist < best.dist then
			best.dist = dist
			best.char = char
			best.part = part
			best.pos = pos
		end
		return best
	end

	local function stickyAnchor(char, needFov, fovDeg, originPos)
		if not (char and char.Parent) then return nil, nil end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return nil, nil end
		if not isKillerModel(Players:GetPlayerFromCharacter(char), char) then return nil, nil end
		local part, pos = getKillerAnchor(char)
		if not (part and typeof(pos) == "Vector3") then return nil, nil end
		if needFov and not isPosInFov(pos, fovDeg) then return nil, nil end
		if typeof(originPos) == "Vector3" and (pos - originPos).Magnitude > 2000 then return nil, nil end
		return part, pos
	end

	local function findTargetKiller(originPos, isOmni, maxDist, fovDeg, ignoreFov)
		local best = { char = nil, part = nil, pos = nil, dist = math.huge }

		-- [HANX PATCH] cache 0.1s: tembakan beruntun tidak perlu scan ulang map (lebih responsif)
		if lastKillCache.char and lastKillCache.char.Parent and (os.clock() - lastKillCache.at) < 0.10 then
			local part, pos = getKillerAnchor(lastKillCache.char)
			if part and typeof(pos) == "Vector3" then
				local dist = typeof(originPos) == "Vector3" and (pos - originPos).Magnitude or 0
				local okFov = isOmni and (ignoreFov or isPosInFov(pos, fovDeg)) or (not isOmni and isPosInFov(pos, fovDeg))
				if dist <= maxDist and okFov then
					return lastKillCache.char, part, pos, dist
				end
			end
		end

		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP and p.Character then
				if isKillerModel(p, p.Character) then
					best = considerKiller(p.Character, originPos, maxDist, isOmni, ignoreFov, fovDeg, best)
				end
			end
		end

		-- Scan model non-player (bot killer) di Map/Workspace
		if best.char == nil then
			local root = workspace:FindFirstChild("Map") or workspace
			local okD, descs = pcall(function() return root:GetDescendants() end)
			if okD and type(descs) == "table" then
				local limit = math.min(#descs, 2200)
				for i = 1, limit do
					local inst = descs[i]
					if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then
						if not Players:GetPlayerFromCharacter(inst) and isKillerModel(nil, inst) then
							best = considerKiller(inst, originPos, maxDist, isOmni, ignoreFov, fovDeg, best)
						end
					end
				end
			end
		end

		if best.char and typeof(best.pos) == "Vector3" then
			lastKillCache.char = best.char
			lastKillCache.part = best.part
			lastKillCache.pos = best.pos
			lastKillCache.at = os.clock()
			return best.char, best.part, best.pos, best.dist
		end

		-- Fallback cache 0.85s (fix pitch atas/bawah: scan 1 frame gagal tidak bikin aimDirection balik ke kamera)
		if isOmni and ignoreFov and lastKillCache.char and lastKillCache.char.Parent and (os.clock() - lastKillCache.at) < 0.85 then
			local part, pos = getKillerAnchor(lastKillCache.char)
			if part and typeof(pos) == "Vector3" then
				local dist = typeof(originPos) == "Vector3" and (pos - originPos).Magnitude or 0
				if dist <= maxDist then
					return lastKillCache.char, part, pos, dist
				end
			end
		end

		return nil, nil, nil, math.huge
	end

	local function showHitTag(kc, hitPos)
		if not (isVipActive() and isOn(FeatureState.TofVipHitText)) or not kc or not kc.Parent then return end
		pcall(function()
			local adornee = kc:FindFirstChild("Head") or kc:FindFirstChild("HumanoidRootPart") or kc:FindFirstChildWhichIsA("BasePart", true)
			if not adornee then return end

			local entry = hitCache[kc]
			if not entry or not entry.gui or not entry.gui.Parent then
				local bb = Instance.new("BillboardGui")
				bb.Name = "HanxHub_TofHitTag"
				bb.Size = UDim2.fromOffset(110, 32)
				bb.StudsOffset = Vector3.new(0, 3.2, 0)
				bb.AlwaysOnTop = true
				bb.MaxDistance = safeClamp(getVipRange() + 80, 150, 1200)
				bb.Adornee = adornee

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.fromScale(1, 1)
				lbl.BackgroundTransparency = 1
				lbl.Font = Enum.Font.GothamBlack
				lbl.Text = "HIT!"
				lbl.TextScaled = true
				lbl.TextColor3 = Color3.fromRGB(224, 130, 255)
				lbl.TextStrokeTransparency = 0.15
				lbl.TextStrokeColor3 = Color3.fromRGB(20, 8, 35)
				lbl.Parent = bb

				local parent = (type(gethui) == "function" and gethui()) or CoreGui or LP:FindFirstChildOfClass("PlayerGui")
				if not parent then bb:Destroy(); return end
				bb.Parent = parent
				entry = { gui = bb, label = lbl, seq = 0 }
				hitCache[kc] = entry
			end

			entry.seq += 1
			local seq = entry.seq
			entry.gui.Adornee = adornee

			local distTxt = ""
			local myRoot = LP.Character and (LP.Character:FindFirstChild("HumanoidRootPart") or LP.Character:FindFirstChild("Head"))
			if typeof(hitPos) == "Vector3" and myRoot and myRoot:IsA("BasePart") then
				distTxt = string.format(" [%dm]", math.floor((hitPos - myRoot.Position).Magnitude))
			end

			entry.label.Text = "HIT!" .. distTxt
			entry.label.TextTransparency = 0
			entry.label.TextStrokeTransparency = 0.15
			entry.gui.StudsOffset = Vector3.new(0, 3.2, 0)

			task.spawn(function()
				local t0 = os.clock()
				while os.clock() - t0 < 0.7 do
					if unloaded or not isTokenValid() or entry.seq ~= seq or not entry.gui or not entry.gui.Parent then return end
					local a = safeClamp((os.clock() - t0) / 0.7, 0, 1)
					entry.gui.StudsOffset = Vector3.new(0, 3.2 + a * 1.3, 0)
					entry.label.TextTransparency = a * 0.85
					entry.label.TextStrokeTransparency = 0.15 + a * 0.7
					task.wait(0.03)
				end
				if entry.seq == seq and entry.gui and entry.gui.Parent then
					entry.label.TextTransparency = 1
					entry.label.TextStrokeTransparency = 1
				end
			end)
		end)
	end

	local function clearHitTags()
		for k, v in pairs(hitCache) do
			if v and v.gui then pcall(function() v.gui:Destroy() end) end
			hitCache[k] = nil
		end
	end

	-- Target Box ESP (VIP)
	local boxGui, boxFrame, boxCorners
	local function ensureBoxGui()
		if boxGui and boxGui.Parent then return true end
		local parent = (type(gethui) == "function" and gethui()) or CoreGui or LP:FindFirstChildOfClass("PlayerGui")
		if not parent then return false end

		local sg = Instance.new("ScreenGui")
		sg.Name = "HanxHub_TofTargetBox"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 21
		sg.Enabled = false

		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Parent = sg

		local boxStroke = Instance.new("UIStroke")
		boxStroke.Color = Color3.fromRGB(168, 72, 255)
		boxStroke.Thickness = 1.6
		boxStroke.Transparency = 0.2
		boxStroke.Parent = frame

		local function mk(name)
			local f = Instance.new("Frame")
			f.Name = name
			f.BackgroundColor3 = WHITE
			f.BorderSizePixel = 0
			f.Parent = sg
			return f
		end

		boxCorners = {
			TLH = mk("TLH"), TLV = mk("TLV"),
			TRH = mk("TRH"), TRV = mk("TRV"),
			BLH = mk("BLH"), BLV = mk("BLV"),
			BRH = mk("BRH"), BRV = mk("BRV"),
		}

		local ok = pcall(function() sg.Parent = parent end)
		if not ok then return false end
		boxGui, boxFrame = sg, frame
		return true
	end

	local function hideBoxGui()
		if boxGui then pcall(function() boxGui.Enabled = false end) end
	end

	local function renderTargetBox(kc)
		if not (isVipActive() and isOn(FeatureState.TofVipTargetBox)) or not kc or not kc.Parent then
			hideBoxGui()
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then hideBoxGui(); return end

		local cf, size
		pcall(function() cf, size = kc:GetBoundingBox() end)
		if not cf or not size then
			local hrp = kc:FindFirstChild("HumanoidRootPart") or kc:FindFirstChild("Head")
			if not (hrp and hrp:IsA("BasePart")) then hideBoxGui(); return end
			cf = hrp.CFrame
			size = Vector3.new(4, 5.5, 2.5)
		end

		local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
		local minX, minY = math.huge, math.huge
		local maxX, maxY = -math.huge, -math.huge
		local anyVis = false

		for _, sx in ipairs({ -hx, hx }) do
			for _, sy in ipairs({ -hy, hy }) do
				for _, sz in ipairs({ -hz, hz }) do
					local sp, vis = cam:WorldToViewportPoint(cf:PointToWorldSpace(Vector3.new(sx, sy, sz)))
					if sp.Z > 0.1 then
						if vis then anyVis = true end
						minX = math.min(minX, sp.X)
						minY = math.min(minY, sp.Y)
						maxX = math.max(maxX, sp.X)
						maxY = math.max(maxY, sp.Y)
					end
				end
			end
		end

		if not anyVis or maxX <= minX or maxY <= minY or not ensureBoxGui() then
			hideBoxGui()
			return
		end

		local vp = cam.ViewportSize
		minX = safeClamp(minX, 2, math.max(3, vp.X - 2))
		minY = safeClamp(minY, 2, math.max(3, vp.Y - 2))
		maxX = safeClamp(maxX, 2, math.max(3, vp.X - 2))
		maxY = safeClamp(maxY, 2, math.max(3, vp.Y - 2))

		local w = safeClamp(maxX - minX, 14, math.max(14, vp.X * 0.85))
		local h = safeClamp(maxY - minY, 18, math.max(18, vp.Y * 0.92))
		local arm = safeClamp(math.min(w, h) * 0.24, 8, 22)
		local t = 2

		boxGui.Enabled = true
		boxFrame.Position = UDim2.fromOffset(minX, minY)
		boxFrame.Size = UDim2.fromOffset(w, h)

		boxCorners.TLH.Position = UDim2.fromOffset(minX, minY); boxCorners.TLH.Size = UDim2.fromOffset(arm, t)
		boxCorners.TLV.Position = UDim2.fromOffset(minX, minY); boxCorners.TLV.Size = UDim2.fromOffset(t, arm)
		boxCorners.TRH.Position = UDim2.fromOffset(maxX - arm, minY); boxCorners.TRH.Size = UDim2.fromOffset(arm, t)
		boxCorners.TRV.Position = UDim2.fromOffset(maxX - t, minY); boxCorners.TRV.Size = UDim2.fromOffset(t, arm)
		boxCorners.BLH.Position = UDim2.fromOffset(minX, maxY - t); boxCorners.BLH.Size = UDim2.fromOffset(arm, t)
		boxCorners.BLV.Position = UDim2.fromOffset(minX, maxY - arm); boxCorners.BLV.Size = UDim2.fromOffset(t, arm)
		boxCorners.BRH.Position = UDim2.fromOffset(maxX - arm, maxY - t); boxCorners.BRH.Size = UDim2.fromOffset(arm, t)
		boxCorners.BRV.Position = UDim2.fromOffset(maxX - t, maxY - arm); boxCorners.BRV.Size = UDim2.fromOffset(t, arm)
	end

	-- FOV Circle (FREE)
	local fovGui, fovCircle
	local function ensureFovGui()
		if fovGui and fovGui.Parent then return true end
		local parent = (type(gethui) == "function" and gethui()) or CoreGui or LP:FindFirstChildOfClass("PlayerGui")
		if not parent then return false end

		local sg = Instance.new("ScreenGui")
		sg.Name = "HanxHub_FreeFovCircle"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 20
		sg.Enabled = false

		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Parent = sg

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = f

		local s = Instance.new("UIStroke")
		s.Color = WHITE
		s.Thickness = 1.5
		s.Transparency = 0.2
		s.Parent = f

		local ok = pcall(function() sg.Parent = parent end)
		if not ok then return false end
		fovGui, fovCircle = sg, f
		return true
	end

	local function hideFovGui()
		if fovGui then pcall(function() fovGui.Enabled = false end) end
	end

	local function renderFreeFov()
		if not (isFreeActive() and not isVipActive() and isOn(FeatureState.TofFreeShowCircle)) then
			hideFovGui()
			return
		end
		local cam = workspace.CurrentCamera
		if not cam or not ensureFovGui() then return end

		local r = SharedEnv.HanxHubV4_FovRadius(cam, getFreeFov())
		local cap = math.max(16, math.min(cam.ViewportSize.X, cam.ViewportSize.Y) * 0.48)
		local diam = safeClamp(r * 2, 24, cap * 2)

		fovGui.Enabled = true
		fovCircle.Size = UDim2.fromOffset(diam, diam)
	end

	-- Laser Beam (1 laser tunggal dikelola aman tanpa spam)
	local laserPart
	local function hideLaser()
		if laserPart and laserPart.Parent then
			pcall(function() laserPart.Transparency = 1 end)
		end
	end

	local function renderLaser(fromPos, toPos, thick, maxLen)
		if typeof(fromPos) ~= "Vector3" or typeof(toPos) ~= "Vector3" then
			hideLaser()
			return
		end
		if not (laserPart and laserPart.Parent) then
			local p = Instance.new("Part")
			p.Name = "HanxHub_TofLaser"
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material = Enum.Material.Neon
			p.Color = Color3.fromRGB(168, 72, 255)
			p.Transparency = 1
			p.Parent = workspace
			laserPart = p
		end

		local delta = toPos - fromPos
		local dist = delta.Magnitude
		if dist < 0.5 then hideLaser(); return end
		local safeMax = math.max(10, tonumber(maxLen) or 550)
		if dist > safeMax then
			toPos = fromPos + (delta.Unit * safeMax)
			dist = safeMax
		end
		local safeThick = safeClamp(tonumber(thick) or 0.16, 0.05, 0.65)

		pcall(function()
			laserPart.Size = Vector3.new(safeThick, safeThick, dist)
			laserPart.CFrame = CFrame.new((fromPos + toPos) * 0.5, toPos)
			laserPart.Transparency = 0.15
		end)
	end

	-- ========================================================================
	-- -- AUTO PARRY (FREE RING + VIP ANTI-FAKE / ANTI-DELAY / ANTI-MISS / WARN) --
	-- ========================================================================
	local PARRY_LUNGE_IDS = {}
	for _, id in ipairs({
		"71008020992570","72742711718023","72908958549833","73923929500477","74968262036854",
		"75857500533792","76385865186777","76503974441748","77081789642514","78432063483146",
		"78935059863801","79935565590141","79965656177566","80411309607666","82666958311998",
		"83873880822918","84525330720658","85030641905220","89185525343404","92125118598365",
		"92362656727126","92554564590253","96839438835309","99472251587670","102055678391920",
		"104689417033027","105374834496520","109402730355822","111920872708571","112166042383605",
		"112633191985365","112840768179724","113255068724446","115244153053858","117042998468241",
		"117207742458428","118907603246885","119752564209631","121216847022485","121571390309073",
		"122812055447896","123047897844134","123812278891591","124706657239027","124735239320776",
		"125224839697689","126081405469607","126497551689502","126527634689050","126626340093785",
		"126751859125353","128241974219045","129784271201071","130012819736632","130585295123651",
		"130593238885843","132817836308238","133002120549396","133881825716964","133963973694098",
		"134838390519433","135002183282873","135403091566760","135727476735024","136365031119137",
		"137504605181913","137688077908355","137795837089724","137846825408335","138045669415653",
		"138720291317243","117187218825161","105221485497534","86868198964957","134758728973154",
		"132636403911470","125350153877085","2874840706","110850539331763","72042024",
		"139369275981139","129626174716003","75618342544502","93902163029544",
		"79310600168078","104540716539347","101636125032002","125430111937587","81963230963908",
		"84926129581106","83333467665074","127417297154354",
		"139845102938471","139912847561029","140028374651920","140192837465102","140384756192837",
		"140519283746512","140692837461523","140847561928340","141029384756192","141283746519284",
		"106871536134254","117070354890871","73681849513551","100014992013740",
	}) do PARRY_LUNGE_IDS[id] = true end

	local PARRY_SKIP_IDS = {}
	for _, id in ipairs({
		"86266790353635","84093948968516","102746205979822","99210996402874","121108316060822",
		"109928123357793","110466971021611","110355011987939","135181748009911","77210283630654",
		"108211560927158","104192089592095","109257644640676","98163597193511","111223305405046",
		"75258958842388","93136435416899","92098503722633","117886494230451",
		"101443662521580","127622545856523","76744850905644","71001061734896","129669521834246",
	}) do PARRY_SKIP_IDS[id] = true end

	local PARRY_ACTION_KW = { "repair","generator","unhook","hooking","rescu","gate","vault","pallet","dropping","interact","opening" }
	local PARRY_ANIM_KW   = { "repair","generator","unhook","rescue","hook","gate","exit","vault","window","pallet","drop" }
	local PARRY_ATK_KW    = { "attack","slash","swing","lunge","stab","strike","hit","combo","chop","cleave","swipe","bite","claw" }
	local PARRY_FAKE_KW   = { "fake","feint","cancel","abort","windup_cancel","stop","bait","pretend","dummy","interrupt","false","miss" }
	local PARRY_NOTATK_KW = { "taunt","laugh","emote","dance","idle","walking","running","sprint","jog","crouch","carry","grabbing","grab","pickup","throw","stun","hurt","flinch","hitreact","stagger","knockback","vault","climb","jumping","falling","landing","hook","heal","wiggle","struggle","skill","ability","power","spell","scan","detect","teleport","roar","scream","shout","breath","fear","cast","channel","ritual","summon","curse","hex","aura","mark","blink","special","ultimate","shoot","pull","chain","spirit","lift" }
	local PARRY_BODY_PARTS = { "HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso", "Head", "RightHand", "LeftHand", "Right Arm", "Left Arm", "RightUpperArm", "LeftUpperArm", "RightLowerArm", "LeftLowerArm" }
	local PARRY_BODY_EXPAND = Vector3.new(2.4, 2.6, 2.4)

	local function getParryMode()
		if unloaded or not isTokenValid() then return nil end
		if isVipUnlocked() and (isOn(FeatureState.ParryVipEnable) or isOn(FeatureState.AutoParry)) then return "vip" end
		if isOn(FeatureState.ParryFreeEnable) then return "free" end
		return nil
	end

	local parryPingCache, parryPingAt = 0, 0
	local parryPingSamples, parryPingIdx = {}, 0
	local parryTouch = false
	pcall(function() parryTouch = UserInputService.TouchEnabled == true and not UserInputService.KeyboardEnabled end)
	local parryFrameSec, parryFrameAt = 0, 0
	local function getParryPingMs()
		local t = os.clock()
		if t - parryPingAt > 0.20 then
			parryPingAt = t
			local ms = 0
			pcall(function()
				local dp = Stats:FindFirstChild("Network") and Stats.Network:FindFirstChild("ServerStatsItem") and Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
				if dp then ms = tonumber(dp:GetValue()) or 0 end
			end)
			if ms <= 0 then pcall(function() ms = (LP:GetNetworkPing() or 0) * 1000 end) end
			parryPingCache = safeClamp(ms, 0, 999)
			parryPingIdx = (parryPingIdx % 8) + 1
			parryPingSamples[parryPingIdx] = parryPingCache
		end
		return parryPingCache
	end
	-- Ping HP naik-turun dan beda dari PC. Pakai nilai puncak beberapa detik terakhir supaya tidak telat.
	local function getParryPingSafeMs()
		getParryPingMs()
		local mx = parryPingCache
		for i = 1, 8 do
			local v = tonumber(parryPingSamples[i]) or 0
			if v > mx then mx = v end
		end
		return mx
	end
	local parryGapByTrack = setmetatable({}, { __mode = "k" })

	local parryState = {
		LastAttempt = 0, LastSuccess = 0, BusyUntil = 0, RotUntil = 0,
		FiredTrack = setmetatable({}, { __mode = "k" }),
		SeenAnim = setmetatable({}, { __mode = "k" }),
		SeenModel = setmetatable({}, { __mode = "k" }),
		LastFireByKiller = setmetatable({}, { __mode = "k" }),
		Client = nil, ClientMod = nil, ClientHooked = false, LastGc = 0,
	}
	local parryTrackCache = setmetatable({}, { __mode = "k" })
	local parryPrompt = { Holding = false, Since = 0, UntilT = 0 }
	trackConn(ProximityPromptService.PromptButtonHoldBegan:Connect(function(_, plr)
		if plr == LP then parryPrompt.Holding = true; parryPrompt.Since = os.clock() end
	end))
	trackConn(ProximityPromptService.PromptButtonHoldEnded:Connect(function(_, plr)
		if plr == LP then parryPrompt.Holding = false; parryPrompt.UntilT = math.max(parryPrompt.UntilT, os.clock() + 0.35) end
	end))
	trackConn(ProximityPromptService.PromptTriggered:Connect(function(_, plr)
		if plr == LP then parryPrompt.Holding = false; parryPrompt.UntilT = os.clock() + 1.2 end
	end))

	local function isParryKillerChar(char)
		if not char or not char:IsA("Model") or char == LP.Character then return false end
		local hum, hrp = char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
		if not hum or not hrp or hum.Health <= 0 then return false end
		local plr = Players:GetPlayerFromCharacter(char)
		if plr == LP then return false end
		if isKillerModel(plr, char) then return true end
		local K = workspace:FindFirstChild("Killers")
		if K and char:IsDescendantOf(K) then return true end
		local n = string.lower(safeToString(char.Name, ""))
		for _, kw in ipairs({ "zombie","slasher","monster","killer","veil","stalker","masked","abysswalker","hunter" }) do
			if string.find(n, kw, 1, true) then return true end
		end
		return false
	end

	local function getParryKillers()
		local list, seen = {}, {}
		for _, p in ipairs(Players:GetPlayers()) do
			local c = p.Character
			if c and not seen[c] and isParryKillerChar(c) then seen[c] = true; list[#list + 1] = c end
		end
		local K = workspace:FindFirstChild("Killers")
		if K then
			for _, d in ipairs(K:GetDescendants()) do
				if d:IsA("Model") and not seen[d] and isParryKillerChar(d) then seen[d] = true; list[#list + 1] = d end
			end
		end
		for _, c in ipairs(workspace:GetChildren()) do
			if c:IsA("Model") and not seen[c] and isParryKillerChar(c) then seen[c] = true; list[#list + 1] = c end
		end
		return list
	end

	local function parryBodyDist(myChar, pt)
		local best = math.huge
		for _, name in ipairs(PARRY_BODY_PARTS) do
			local part = myChar:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				local half = (part.Size + PARRY_BODY_EXPAND) * 0.5
				local lp = part.CFrame:PointToObjectSpace(pt)
				local cl = Vector3.new(safeClamp(lp.X, -half.X, half.X), safeClamp(lp.Y, -half.Y, half.Y), safeClamp(lp.Z, -half.Z, half.Z))
				local d = (pt - part.CFrame:PointToWorldSpace(cl)).Magnitude
				if d < best then best = d end
			end
		end
		return best
	end

	local function parrySegHitsBody(myChar, a, b, radius)
		for i = 0, 6 do
			if parryBodyDist(myChar, a:Lerp(b, i / 6)) <= radius then return true end
		end
		return false
	end

	local function parryBodyGap(myChar, pt, pad)
		local best = math.huge
		local expand = Vector3.new(pad, pad, pad)
		for _, name in ipairs(PARRY_BODY_PARTS) do
			local part = myChar:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				local half = (part.Size + expand) * 0.5
				local lp = part.CFrame:PointToObjectSpace(pt)
				local cl = Vector3.new(safeClamp(lp.X, -half.X, half.X), safeClamp(lp.Y, -half.Y, half.Y), safeClamp(lp.Z, -half.Z, half.Z))
				local d = (pt - part.CFrame:PointToWorldSpace(cl)).Magnitude
				if d < best then best = d end
			end
		end
		return best
	end

	-- Bagian serang killer: tangan, lengan, dan senjata yang sedang dipegang.
	local parryWeaponCache = setmetatable({}, { __mode = "k" })
	local function parryWeaponParts(kChar)
		if not kChar then return {} end
		local nowW = os.clock()
		local cc = parryWeaponCache[kChar]
		if cc and (nowW - cc.t) < 0.25 and cc.parts[1] and cc.parts[1].Parent then return cc.parts end
		local list = {}
		for _, nm in ipairs({ "RightHand", "LeftHand", "Right Arm", "Left Arm", "RightLowerArm", "LeftLowerArm", "RightUpperArm", "LeftUpperArm" }) do
			local p = kChar:FindFirstChild(nm)
			if p and p:IsA("BasePart") then list[#list + 1] = p end
		end
		for _, c in ipairs(kChar:GetChildren()) do
			if c:IsA("Tool") then
				for _, b in ipairs(c:GetDescendants()) do
					if b:IsA("BasePart") then list[#list + 1] = b end
				end
			end
		end
		parryWeaponCache[kChar] = { t = nowW, parts = list }
		return list
	end

	-- Kalau game menandai target lain, jangan parry. Tidak ada tanda = anggap kita.
	local function parryKillerTargetOk(kChar, myChar)
		if not kChar then return true end
		local ok, val = pcall(function()
			local hum = kChar:FindFirstChildOfClass("Humanoid")
			for _, key in ipairs({ "TargetCharacter", "Target", "TargetPlayer", "AttackTarget", "CurrentTarget" }) do
				local v = kChar:GetAttribute(key)
				if v ~= nil then return v end
				v = hum and hum:GetAttribute(key) or nil
				if v ~= nil then return v end
			end
			return nil
		end)
		if not ok or val == nil then return true end
		if val == LP or val == myChar then return true end
		if typeof(val) == "Instance" then
			return val == myChar or val == LP or (val.Parent ~= nil and val.Parent == myChar)
		end
		local s = string.lower(tostring(val))
		if s == string.lower(tostring(LP.Name)) then return true end
		if myChar and s == string.lower(tostring(myChar.Name)) then return true end
		return false
	end

	local function parryFaceOk(kHRP, myHRP, sens, aggrFactor)
		if not kHRP or not myHRP then return false end
		local toMe = myHRP.Position - kHRP.Position
		local flatToMe = Vector3.new(toMe.X, 0, toMe.Z)
		local flatLook = Vector3.new(kHRP.CFrame.LookVector.X, 0, kHRP.CFrame.LookVector.Z)
		if flatToMe.Magnitude <= 0.05 or flatLook.Magnitude <= 0.01 then return true end
		local dot = flatLook.Unit:Dot(flatToMe.Unit)
		local s = safeClamp(tonumber(sens) or 8, 0, 10)
		local baseMin = 0.66 - (s / 10) * 0.36
		local aggrShift = safeClamp((tonumber(aggrFactor) or 0) / 100, 0, 1) * 0.45
		return dot >= (baseMin - aggrShift)
	end

	-- Arah hadap killer ke kita. Dipakai untuk menolak ayunan saat killer membelakangi kita.
	local function parryFacingDot(kChar, kHRP, myHRP)
		if not (kHRP and myHRP) then return 0 end
		local toMe = myHRP.Position - kHRP.Position
		local flatToMe = Vector3.new(toMe.X, 0, toMe.Z)
		if flatToMe.Magnitude <= 0.05 then return 1 end
		local dirTo = flatToMe.Unit
		local best = -2
		local head = kChar and kChar:FindFirstChild("Head")
		local upper = kChar and kChar:FindFirstChild("UpperTorso")
		local torso = kChar and kChar:FindFirstChild("Torso")
		for _, src in ipairs({ kHRP, head, upper, torso }) do
			if src and src:IsA("BasePart") then
				local lv = src.CFrame.LookVector
				local flat = Vector3.new(lv.X, 0, lv.Z)
				if flat.Magnitude > 0.05 then
					local d = flat.Unit:Dot(dirTo)
					if d > best then best = d end
				end
			end
		end
		if best < -1.5 then best = 0 end
		return best
	end

	local function parryTrackIsKnownLunge(track)
		if not track then return false end
		local ok, known = pcall(function()
			local id = tostring(track.Animation and track.Animation.AnimationId or ""):match("%d+") or ""
			return id ~= "" and PARRY_LUNGE_IDS[id] == true
		end)
		return ok and known == true
	end

	local PARRY_FAKE_ATTR_KW = { "fake", "feint", "cancel", "abort", "bait", "pretend", "dummy", "false", "stun", "frozen", "rooted", "parried", "blocked", "dodged" }
	local function parryIsFakeAnim(track, kChar)
		if kChar then
			local hum = kChar:FindFirstChildOfClass("Humanoid")
			for _, inst in ipairs({ kChar, hum }) do
				if inst then
					for _, attr in ipairs({ "IsFaking", "FakeAttack", "Feint", "IsFeinting", "AttackCanceled", "Canceling", "AttackAborted", "IsBaiting" }) do
						local ok, v = pcall(function() return inst:GetAttribute(attr) end)
						if ok and v == true then return true end
					end
					local okA, attrs = pcall(function() return inst:GetAttributes() end)
					if okA and type(attrs) == "table" then
						for k, v in pairs(attrs) do
							if v == true then
								local kn = string.lower(tostring(k))
								for _, kw in ipairs(PARRY_FAKE_ATTR_KW) do
									if string.find(kn, kw, 1, true) then return true end
								end
							elseif v == false then
								local kn = string.lower(tostring(k))
								if string.find(kn, "attacking", 1, true) or string.find(kn, "isattack", 1, true) then return true end
							end
						end
					end
					local okC, kids = pcall(function() return inst:GetChildren() end)
					if okC and type(kids) == "table" then
						for _, c in ipairs(kids) do
							if c:IsA("BoolValue") and c.Value == true then
								local cn = string.lower(c.Name)
								for _, kw in ipairs(PARRY_FAKE_ATTR_KW) do
									if string.find(cn, kw, 1, true) then return true end
								end
							end
						end
					end
				end
			end
		end
		if track and not parryTrackIsKnownLunge(track) then
			local s = ""
			pcall(function() s = string.lower(tostring(track.Name or "") .. " " .. tostring(track.Animation and track.Animation.Name or "")) end)
			if s ~= "" then
				for _, kw in ipairs(PARRY_FAKE_KW) do if string.find(s, kw, 1, true) then return true end end
				-- [ANTI MISS] serangan sambil lari/kejar (mis. "SprintAttack"/"RunAttack"/"GrabAttack")
				-- dulu ikut ditolak karena ada kata running/sprint/grab. Kalau jelas serangan, izinkan.
				local hasAtkKw = false
				for _, kw in ipairs(PARRY_ATK_KW) do if string.find(s, kw, 1, true) then hasAtkKw = true; break end end
				if not hasAtkKw then
					for _, kw in ipairs(PARRY_NOTATK_KW) do if string.find(s, kw, 1, true) then return true end end
				end
			end
		end
		return false
	end

	-- Satu sumber titik serang: tangan, lengan, dan senjata killer.
	local function parryScanStrike(kChar, kHRP, contactPad, lookDir, velEst)
		local myChar = LP.Character
		local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not (myChar and myHRP and kHRP) then return nil end

		local nowT = os.clock()
		local prevCache = parryTrackCache[kChar]
		local dtPrev = 0
		if prevCache and prevCache.t and nowT > prevCache.t then dtPrev = safeClamp(nowT - prevCache.t, 0, 0.4) end

		local partsCache = {}
		local candidates = parryWeaponParts(kChar)
		if #candidates == 0 then candidates = { kHRP } end

		local attackPos, attackGap, attackVel = nil, math.huge, Vector3.zero
		local bestScore = math.huge
		for _, wp in ipairs(candidates) do
			local p = wp.Position
			local g = parryBodyGap(myChar, p, 0)
			local toB = myHRP.Position - p
			local dirB = toB.Magnitude > 0.05 and toB.Unit or Vector3.zero
			local v = Vector3.zero
			if dtPrev > 0 and prevCache and prevCache.parts and prevCache.parts[wp] then
				v = (p - prevCache.parts[wp]) / dtPrev
			end
			partsCache[wp] = p
			local toward = v.Magnitude > 0.3 and v:Dot(dirB) or 0
			local score = g - safeClamp(toward * 0.20, -1.2, 1.2)
			if score < bestScore then bestScore, attackPos, attackGap, attackVel = score, p, g, v end
		end
		if not attackPos then return nil end

		local gapRate = 0
		if prevCache and prevCache.gap and dtPrev > 0 then gapRate = (prevCache.gap - attackGap) / dtPrev end
		local prevGapRate = (prevCache and tonumber(prevCache.gapRate)) or 0
		parryTrackCache[kChar] = { t = nowT, parts = partsCache, gap = attackGap, gapRate = gapRate }

		local toBody = myHRP.Position - attackPos
		local toBodyDir = toBody.Magnitude > 0.05 and toBody.Unit or Vector3.zero
		local closing = attackVel.Magnitude > 0.4 and attackVel:Dot(toBodyDir) or 0
		local killerClosing = 0
		if velEst and velEst.Magnitude > 0.5 then killerClosing = velEst:Dot(toBodyDir) end
		if killerClosing ~= killerClosing then killerClosing = 0 end

		local reach = 3.0 + safeClamp(attackVel.Magnitude * 0.25, 0, 6)
		local segDir = (attackVel.Magnitude > 1.2 and attackVel.Unit) or lookDir or toBodyDir
		local pathHit = parrySegHitsBody(myChar, attackPos, attackPos + segDir * reach, contactPad)
		if not pathHit and attackGap <= (contactPad + 0.9) then
			pathHit = parrySegHitsBody(myChar, attackPos, myHRP.Position, contactPad)
		end

		return { pos = attackPos, gap = attackGap, vel = attackVel, gapRate = gapRate, prevGapRate = prevGapRate, closing = closing, killerClosing = killerClosing, pathHit = pathHit }
	end

	local function parryLineOfSight(kChar, myChar, fromPos, toPos)
		local ok, hit = pcall(function()
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { kChar, myChar }
			params.IgnoreWater = true
			return workspace:Raycast(fromPos, toPos - fromPos, params)
		end)
		if not ok then return true end
		return hit == nil
	end

	local function evaluateParryVerdict(m, kChar, kHRP, myHRP, velEst, track)
		if not kHRP or not myHRP then return "no" end
		local myChar = LP.Character
		if not myChar then return "no" end

		local tp, spd, len = 0, 1, 0
		if track then pcall(function() tp = track.TimePosition or 0; spd = track.Speed or 1; len = track.Length or 0 end) end
		if spd <= 0.15 then return "no" end
		local lenNow = (len > 0) and len or 0.55

		local highPing = isOn(FeatureState.ParryVipHighPing)
		local pingOn = highPing or isOn(FeatureState.ParryVipPing)
		-- [GABUNG PC + HP] selalu pakai ping nyata yang diukur, jadi timing ikut ping HP.
		local pingMs = getParryPingSafeMs()
		if highPing and pingMs < 120 then pingMs = 120 end
		local pingSec = pingMs / 1000
		local compScale = safeClamp((tonumber(FeatureState.ParryVipPingComp) or 75) / 100, 0, 2)
		if pingMs >= 60 or pingOn then compScale = math.max(compScale, 0.75) end
		if highPing then compScale = math.max(compScale, 1.15) end
		-- [AUTO HP 120ms+] ping tinggi otomatis dikompensasi lebih besar, tanpa perlu toggle.
		-- [KONSISTEN] histeresis: nyala di >=110ms, baru mati kalau turun di bawah 95ms,
		-- supaya tidak bolak-balik nyala-mati saat ping goyang di sekitar 110ms.
		if parryTouch then
			if pingMs >= 110 then FeatureState.ParryHPingLatch = true
			elseif pingMs < 95 then FeatureState.ParryHPingLatch = false end
		end
		local autoHighPing = (parryTouch and FeatureState.ParryHPingLatch == true) or ((not parryTouch) and pingMs >= 110)
		if autoHighPing then compScale = math.max(compScale, parryTouch and 1.15 or 1.0) end
		local frameSec = math.max(parryFrameSec, tonumber(FeatureState.ParryFrameSec) or 0)
		local lowFps = (FeatureState.ParryLowFps == true) or (pingMs >= 90) or (frameSec > 0.045) or (parryTouch and frameSec > 0.030)
		if lowFps then compScale = math.max(compScale, 1.0) end
		local pad = 0.55 + safeClamp((pingSec + frameSec * 1.5) * 3.0 * compScale, 0, 1.9)
		local contactPad = 0.75 + pad * 0.6
		local hardCap = contactPad + 1.1
		local lungeCap = hardCap + 1.5

		local flatLook = Vector3.new(kHRP.CFrame.LookVector.X, 0, kHRP.CFrame.LookVector.Z)
		local lookDir = flatLook.Magnitude > 0.01 and flatLook.Unit or nil
		local aggr = isOn(FeatureState.ParryVipAggr)
		local antiMiss = isOn(FeatureState.ParryVipAntiMiss)

		-- [ANTI FAKE HIT] selalu aktif (free & vip)
		if parryIsFakeAnim(track, kChar) then return "no" end
		if not parryKillerTargetOk(kChar, myChar) then return "no" end

		if m == "free" then
			local baseR = safeClamp(tonumber(FeatureState.ParryFreeRange) or 14, 5, 35)
			if (kHRP.Position - myHRP.Position).Magnitude > baseR then return "wait" end
			local aggrPct = safeClamp(tonumber(FeatureState.ParryFreeAggr) or 0, 0, 100)
			if isOn(FeatureState.ParryFreeFaceOn) and not parryFaceOk(kHRP, myHRP, FeatureState.ParryFreeFace, aggrPct) then return "wait" end
			if (tp / lenNow) < 0.10 then return "wait" end
			local strike = parryScanStrike(kChar, kHRP, contactPad, lookDir, velEst)
			if not strike then return "no" end
			if not parryLineOfSight(kChar, myChar, strike.pos, myHRP.Position) then return "wait" end
			if not strike.pathHit then return "wait" end
			local fwdRate = tonumber(strike.gapRate) or 0
			local fwdPrev = tonumber(strike.prevGapRate) or 0
			local prevMin = lowFps and 0.2 or 0.5
			if strike.gap <= contactPad and fwdRate >= 1.0 and (fwdPrev >= prevMin or fwdRate >= 2.2) then return "fire" end
			local incoming = math.max(strike.closing, strike.killerClosing)
			if strike.gap <= lungeCap and incoming >= 5.0 and fwdRate >= 1.2 and (fwdPrev >= prevMin or fwdRate >= 2.5) then return "fire" end
			return "wait"
		end

		if lenNow > 0 and tp > lenNow then return "no" end
		-- [ANTI FAKE] ayunan yang dibatalkan di awal belum sampai fase serangan
		local prog = tp / lenNow
		if prog < (lowFps and 0.06 or 0.10) then return "wait" end

		local baseRange = safeClamp(tonumber(FeatureState.ParryVipRange) or 16, 8, 45)
		local extendRange = safeClamp(tonumber(FeatureState.ParryVipExtend) or 6, 0, 25)
		local effRange = baseRange + extendRange
		local toMeDist = (myHRP.Position - kHRP.Position).Magnitude
		if toMeDist > (effRange + 3.0) then return "wait" end

		local strike = parryScanStrike(kChar, kHRP, contactPad, lookDir, velEst)
		if not strike then return "no" end
		if track then parryGapByTrack[track] = strike.gap end
		-- [ANTI FAKE] serangan lewat tembok/palet tidak dihitung
		if not parryLineOfSight(kChar, myChar, strike.pos, myHRP.Position) then return "wait" end
		if not strike.pathHit then return "wait" end
		if strike.gap > lungeCap then return "wait" end

		local toward = math.max(strike.closing, strike.killerClosing, 0)
		local gapRate = tonumber(strike.gapRate) or 0
		local prevGapRate = tonumber(strike.prevGapRate) or 0
		local swingSpd = strike.vel and strike.vel.Magnitude or 0

		-- [ANTI FAKE HIT] killer harus menghadap ke arah kita. Kalau membelakangi / ayun ke arah lain, jangan parry.
		local faceDot = parryFacingDot(kChar, kHRP, myHRP)
		local strongIncoming = (strike.closing >= 5.0 and gapRate >= 1.6) or (strike.gap <= contactPad * 0.85 and toward >= 4.0)
		if faceDot < -0.55 then return "no" end
		if faceDot < (aggr and -0.25 or -0.05) and not strongIncoming then return "no" end

		-- [ANTI FAKE HIT VIP] ayunan harus nyata: senjata melaju cepat ke arah badan kita.
		local minSwing = lowFps and 2.2 or 3.0
		local rateMin = lowFps and 0.7 or 1.0
		local prevRateMin = lowFps and 0.12 or 0.40
		local rateFastMin = lowFps and 1.5 or 2.0
		local towardMin = lowFps and 2.0 or 2.5
		-- [AUTO HP 120ms+] di HP + ping tinggi, sample antar frame lebih jarang.
		-- Ambang dilonggarkan supaya dagger tidak telat menunggu data.
		local hpTouch = parryTouch and autoHighPing
		if hpTouch then
			minSwing = math.min(minSwing, 1.8)
			rateMin = math.min(rateMin, 0.55)
			prevRateMin = math.min(prevRateMin, 0.08)
			rateFastMin = math.min(rateFastMin, 1.1)
			towardMin = math.min(towardMin, 1.8)
		end
		-- [HP 110ms+ TANPA DELAY] kalau killer jelas melaju ke kita dengan senjata
		-- mengarah ke badan dan animasi sudah masuk fase serangan, jangan tunggu sample kedua.
		local quickHp = hpTouch and prog >= 0.10 and strike.gap <= lungeCap and toward >= 2.5
		if not quickHp then
			if swingSpd < minSwing and toward < minSwing then return "wait" end
			if gapRate < rateMin then return "wait" end
			-- butuh 2 sample yang menutup jarak (bukan lonjakan 1 frame)
			if prevGapRate < prevRateMin and gapRate < rateFastMin then return "wait" end
			if toward < towardMin then return "wait" end
		end

		-- [ANTI MISS DAGGER] jangan tembak kalau senjata masih jauh dari badan.
		if strike.gap > hardCap and toward < (hpTouch and 2.2 or 4.0) then return "wait" end

		-- Presisi: hitung waktu sampai kontak (TTI), tembak lebih awal saat serangan valid.
		local closingSpeed = math.max(gapRate, toward, 1.0)
		local tti = (strike.gap - contactPad) / closingSpeed
		-- [ANTI MISS DAGGER] react = perkiraan waktu tempuh ke server (ping) + 1 frame + margin kecil.
		-- Kalau react kegedean, dagger habis sebelum hit (miss). Kalau kekecilan, telat.
		local netLead = pingSec * compScale
		local react
		if antiMiss then
			react = safeClamp(netLead + frameSec * 1.0 + 0.045, 0.06, 0.34)
		else
			react = safeClamp(netLead + frameSec * 0.9 + 0.075, 0.06, 0.36)
		end
		if aggr then react = react + 0.02 end
		if lowFps then react = react + 0.02 end
		-- [AUTO HP 110ms+] ping tinggi di HP: tambah sedikit supaya tidak telat.
		if autoHighPing then react = react + (parryTouch and (antiMiss and 0.02 or 0.04) or 0.01) end
		-- [OFFSET PARRY] tuning manual: plus = parry lebih lambat, minus = parry lebih awal.
		local offSec = safeClamp(tonumber(FeatureState.ParryVipOffset) or 0, -80, 80) / 1000
		react = react - offSec
		if react < 0.02 then react = 0.02 end
		react = math.min(react, 0.45)
		-- Sample pertama (belum ada gapRate) di HP ping tinggi: kalau senjata sudah nempel
		-- dan killer melaju ke kita, langsung tembak. Kalau offset plus, ikut aturan TTI.
		if hpTouch and prevGapRate == 0 and strike.gap <= contactPad * 0.9 and toward >= towardMin and (offSec <= 0 or tti <= react) then return "fire" end
		-- [HP 120ms+ ANTI TELAT] jarak tembak diperlebar. Dulu nunggu senjata sampai
		-- ~2 stud dari badan; di ping tinggi itu artinya server sudah kena duluan.
		-- Sekarang tembak saat TTI (perkiraan waktu kontak) masih cukup untuk ping.
		if hpTouch then
			-- Anti miss: jarak tembak dirapatkan supaya dagger tidak habis sebelum hit.
			if quickHp and strike.gap <= contactPad + (antiMiss and 2.4 or 3.2) and toward >= 2.2 and tti <= react then return "fire" end
			if strike.gap <= contactPad + (antiMiss and 3.0 or 3.8) and toward >= 4.0 and tti <= (react + (antiMiss and 0.03 or 0.06)) then return "fire" end
			if strike.gap <= contactPad + 2.0 and toward >= towardMin and gapRate >= rateMin and tti <= react then return "fire" end
		end
		if strike.gap <= contactPad * 0.85 and toward >= towardMin and gapRate >= rateMin then return "fire" end
		if strike.gap <= contactPad + 0.6 and toward >= towardMin and gapRate >= rateMin and tti <= react then return "fire" end
		if strike.gap <= contactPad + 1.2 and toward >= (lowFps and 4.5 or 5.5) and gapRate >= (lowFps and 1.8 or 2.2) and tti <= (react + 0.04) then return "fire" end
		return "wait"
	end

	local function getParryTool()
		local char, bp = LP.Character, LP:FindFirstChildOfClass("Backpack")
		for _, c in ipairs({ char, bp }) do
			if c then
				for _, child in ipairs(c:GetChildren()) do
					if child:IsA("Tool") then
						local n = string.lower(safeToString(child.Name, ""))
						if string.find(n, "parry", 1, true) or string.find(n, "dagger", 1, true) then return child end
					end
				end
			end
		end
		local eq = string.lower(safeToString(LP:GetAttribute("EquippedItem"), ""))
		if string.find(eq, "parry", 1, true) or string.find(eq, "dagger", 1, true) then return true end
		return nil
	end

	local function isParryClientValid(c)
		return type(c) == "table" and type(c.Parry) == "function" and c.tool and c.tool.Parent ~= nil
	end

	local function getParryClient(forceRescan)
		if not forceRescan and isParryClientValid(parryState.Client) then return parryState.Client end
		if not parryState.ClientMod then
			pcall(function()
				local PC = ReplicatedStorageRef:FindFirstChild("Modules") and ReplicatedStorageRef.Modules:FindFirstChild("Items")
					and ReplicatedStorageRef.Modules.Items:FindFirstChild("ParryingDagger")
					and ReplicatedStorageRef.Modules.Items.ParryingDagger:FindFirstChild("ParryClient")
				if PC then parryState.ClientMod = require(PC) end
			end)
		end
		if type(parryState.ClientMod) == "table" and not parryState.ClientHooked then
			parryState.ClientHooked = true
			pcall(function()
				local origNew = parryState.ClientMod.new
				if type(origNew) == "function" then
					parryState.ClientMod.new = function(...) local c = origNew(...); parryState.Client = c; return c end
				end
			end)
		end
		-- [HP ANTI FREEZE] getgc itu scan seluruh memori Lua dan berat banget di HP.
		-- Dulu ini jalan tiap 0.7 dtk dan tiap kali dagger gagal -> game beku.
		-- Sekarang hanya scan kalau client belum ketemu, maksimal sekali tiap 2 dtk.
		local needScan = not isParryClientValid(parryState.Client)
		if needScan and type(getgc) == "function" then
			local nowGc = os.clock()
			if (nowGc - parryState.LastGc) > 2.0 then
				parryState.LastGc = nowGc
				local ok, gc = pcall(getgc, true)
				if ok and type(gc) == "table" then
					for _, c in ipairs(gc) do
						if isParryClientValid(c) and (getmetatable(c) == parryState.ClientMod or rawget(c, "parryEvent") or rawget(c, "daggerFolder") or rawget(c, "tool")) then
							if (LP.Character and c.tool:IsDescendantOf(LP.Character)) or c.tool:IsDescendantOf(LP) then
								parryState.Client = c; return c
							end
						end
					end
				end
			end
		end
		return isParryClientValid(parryState.Client) and parryState.Client or nil
	end

	local parryBtnCache, parryBtnAt = nil, 0
	local function findParryButton()
		local nowBtn = os.clock()
		if parryBtnCache and parryBtnCache.Parent and (nowBtn - parryBtnAt) < 3 then return parryBtnCache end
		parryBtnCache, parryBtnAt = nil, nowBtn
		local pg = LP:FindFirstChildOfClass("PlayerGui")
		if not pg then return nil end
		local mob = pg:FindFirstChild("Survivor-mob") or pg:FindFirstChild("Survivor")
		local ctrl = mob and mob:FindFirstChild("Controls")
		local btn = ctrl and (ctrl:FindFirstChild("Gui-mob") or ctrl:FindFirstChild("action"))
		if btn then parryBtnCache = btn; return btn end
		-- Scan PlayerGui hanya sesekali (berat di HP kalau dipanggil tiap percobaan parry).
		if (nowBtn - parryBtnAt) >= 2.5 then
			parryBtnAt = nowBtn
			local ok, descs = pcall(function() return pg:GetDescendants() end)
			if ok and type(descs) == "table" then
				for _, d in ipairs(descs) do
					if d:IsA("GuiButton") then
						local n = string.lower(d.Name)
						if string.find(n, "parry", 1, true) or string.find(n, "dagger", 1, true) then parryBtnCache = d; parryBtnAt = nowBtn; return d end
					end
				end
			end
		end
		return nil
	end

	local function doParryFallback()
		local fired = false
		local btn = findParryButton()
		if btn then
			if type(firesignal) == "function" then
				pcall(function() firesignal(btn.MouseButton1Down) end)
				task.defer(function() pcall(function() firesignal(btn.MouseButton1Up) end) end)
				fired = true
			end
			if type(getconnections) == "function" then
				for _, ev in ipairs({ btn.MouseButton1Down, btn.MouseButton1Up }) do
					local ok, conns = pcall(function() return getconnections(ev) end)
					if ok and type(conns) == "table" then
						for _, c in ipairs(conns) do pcall(function() c:Fire(); fired = true end) end
					end
				end
			end
		end
		local tool = getParryTool()
		if typeof(tool) == "Instance" and tool:IsA("Tool") then pcall(function() tool:Activate(); fired = true end) end
		return fired
	end

	local function isParryDoingAction()
		local t = os.clock()
		if t < parryPrompt.UntilT or (parryPrompt.Holding and (t - parryPrompt.Since) < 15) then return true end
		local char = LP.Character
		if not char then return false end
		for _, inst in ipairs({ char, LP }) do
			local ok, attrs = pcall(function() return inst:GetAttributes() end)
			if ok and type(attrs) == "table" then
				for k, v in pairs(attrs) do
					if v == true then
						local n = string.lower(tostring(k))
						if not (string.find(n, "^can") or string.find(n, "^has") or string.find(n, "^allow")) then
							for _, kw in ipairs(PARRY_ACTION_KW) do
								if string.find(n, kw, 1, true) then return true end
							end
						end
					end
				end
			end
		end
		local animator = char:FindFirstChildOfClass("Humanoid") and char.Humanoid:FindFirstChildOfClass("Animator")
		if animator then
			local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
			if ok and tracks then
				for _, tr in ipairs(tracks) do
					local s = ""
					pcall(function()
						local p = tr.Priority
						if p == Enum.AnimationPriority.Action or p == Enum.AnimationPriority.Action2 or p == Enum.AnimationPriority.Action3 or p == Enum.AnimationPriority.Action4 then
							s = string.lower(tostring(tr.Name or "") .. " " .. tostring(tr.Animation and tr.Animation.Name or ""))
						end
					end)
					if s ~= "" and not string.find(s, "parry", 1, true) and not string.find(s, "dagger", 1, true) then
						for _, kw in ipairs(PARRY_ANIM_KW) do
							if string.find(s, kw, 1, true) then return true end
						end
					end
				end
			end
		end
		return false
	end

	local function faceKillerForParry(kChar, m)
		local char = LP.Character
		local hum, hrp = char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart")
		local kh = kChar and kChar:FindFirstChild("HumanoidRootPart")
		if not (hum and hrp and kh) then return end
		local dur = (m == "vip") and 0.08 or 0.04
		parryState.RotUntil = os.clock() + dur
		pcall(function() hum.AutoRotate = false end)
		if m == "vip" then
			local lookPos = Vector3.new(kh.Position.X, hrp.Position.Y, kh.Position.Z)
			if (lookPos - hrp.Position).Magnitude > 0.2 then pcall(function() hrp.CFrame = CFrame.lookAt(hrp.Position, lookPos) end) end
		end
		task.delay(dur + 0.01, function()
			if not unloaded and os.clock() >= parryState.RotUntil and hum and hum.Parent and char == LP.Character then
				pcall(function() hum.AutoRotate = true end)
			end
		end)
	end

	local function executeParryAction(m, kChar)
		local curMode = getParryMode()
		if not curMode or (m and curMode ~= m) then return false end
		local t = os.clock()
		local minGap = (isOn(FeatureState.ParryVipAntiMiss) or isOn(FeatureState.ParryVipHighPing)) and 0.12 or 0.075
		if t < parryState.BusyUntil or (t - parryState.LastAttempt) < 0.008 or (t - parryState.LastSuccess) < minGap then return false end
		if isParryDoingAction() then return false end
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not char or not hum or hum.Health <= 0 then return false end
		local ptool = getParryTool()
		if not ptool then return false end
		if typeof(ptool) == "Instance" and ptool.Parent ~= char then
			pcall(function() hum:EquipTool(ptool) end)
			local tw = os.clock()
			repeat RunService.Heartbeat:Wait() until ptool.Parent == char or (os.clock() - tw) > 0.10
			if ptool.Parent ~= char then return false end
		end
		for _, a in ipairs({ "Knocked", "IsHooked", "IsCarried", "IsDead" }) do
			if char:GetAttribute(a) or LP:GetAttribute(a) then return false end
		end
		local client = getParryClient(false)
		if client and (client.isParryOnCooldown or client.isParryResolving) then return false end

		parryState.LastAttempt = t
		parryState.BusyUntil = t + 0.085
		faceKillerForParry(kChar, curMode)

		if client then
			local ok, res = pcall(function()
				if client.character ~= char and type(client._bindCharacter) == "function" then pcall(function() client:_bindCharacter(char) end) end
				return client:Parry()
			end)
			if ok and res ~= false then parryState.LastSuccess = os.clock(); return true end
			if curMode == "vip" then
				local fresh = getParryClient(true)
				if fresh and fresh ~= client then
					local ok2, res2 = pcall(function()
						if fresh.character ~= char and type(fresh._bindCharacter) == "function" then pcall(function() fresh:_bindCharacter(char) end) end
						return fresh:Parry()
					end)
					if ok2 and res2 ~= false then parryState.LastSuccess = os.clock(); return true end
				end
			end
			-- [MOBILE] client gagal dipanggil: coba tombol / tool langsung
			local okFb2, resFb2 = pcall(doParryFallback)
			if okFb2 and resFb2 then parryState.LastSuccess = os.clock(); return true end
			return false
		end

		local okFb, resFb = pcall(doParryFallback)
		if okFb and resFb then parryState.LastSuccess = os.clock(); return true end
		return false
	end

	local function scheduleParry(m, kChar, velEst, track)
		local curMode = getParryMode()
		if not curMode or (m and curMode ~= m) then return false end
		if curMode == "vip" then
			local delayMs = safeClamp(tonumber(FeatureState.ParryVipDelayMs) or 0, 0, 350)
			local highPing = isOn(FeatureState.ParryVipHighPing)
			local pingSec = (highPing or isOn(FeatureState.ParryVipPing) or parryPingCache >= 60 or parryTouch) and (getParryPingSafeMs() / 1000) or 0
			if highPing and pingSec < 0.12 then pingSec = 0.12 end
			-- [KONSISTEN] pakai sinyal ping tinggi yang sama dengan evaluateParryVerdict.
			if parryTouch then
				local rawPing = getParryPingSafeMs()
				if rawPing >= 110 then FeatureState.ParryHPingLatch = true
				elseif rawPing < 95 then FeatureState.ParryHPingLatch = false end
			end
			-- [AUTO HP 120ms+] anggap ping minimal 120ms di HP, kompensasi lebih besar.
			local hpHigh = parryTouch and FeatureState.ParryHPingLatch == true
			if hpHigh and pingSec < 0.12 then pingSec = 0.12 end
			local compScale2 = safeClamp((tonumber(FeatureState.ParryVipPingComp) or 75) / 100, 0, 2)
			if highPing or hpHigh then compScale2 = math.max(compScale2, 1.15) end
			-- [DELAY TIMING HP 120ms+] di HP dengan ping tinggi, Delay Timing dipotong penuh
			-- sebesar ping (bukan setengah), jadi dagger tetap keluar tepat waktu.
			local compFactor = 0.5
			if parryTouch then compFactor = hpHigh and 1.0 or 0.65 end
			local compSec = pingSec * compScale2 * compFactor
			if hpHigh then compSec = math.max(compSec, 0.14) end
			local delaySec = math.max(0, (delayMs / 1000) - compSec)
			-- Di HP ping tinggi: tanpa delay. Langsung tembak saat timing serangan masuk.
			if hpHigh then delaySec = 0 end
			if delaySec <= 0.003 then return executeParryAction("vip", kChar) end
			task.delay(delaySec, function()
				if unloaded or not isTokenValid() or getParryMode() ~= "vip" then return end
				if track and not track.IsPlaying then return end
				local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
				local kHRP = kChar and kChar:FindFirstChild("HumanoidRootPart")
				if myHRP and kHRP and evaluateParryVerdict("vip", kChar, kHRP, myHRP, velEst, track) == "fire" then
					executeParryAction("vip", kChar)
				end
			end)
			return true
		end
		return executeParryAction("free", kChar)
	end

	local function looksLikeNewParryAnim(track)
		local ok, pr = pcall(function() return track.Priority end)
		if not ok or not (pr == Enum.AnimationPriority.Action or pr == Enum.AnimationPriority.Action2 or pr == Enum.AnimationPriority.Action3 or pr == Enum.AnimationPriority.Action4) then return false end
		local s = ""
		pcall(function() s = string.lower(tostring(track.Name or "") .. " " .. tostring(track.Animation and track.Animation.Name or "")) end)
		if s == "" then return false end
		for _, kw in ipairs(PARRY_ANIM_KW) do if string.find(s, kw, 1, true) then return false end end
		for _, kw in ipairs(PARRY_ATK_KW) do if string.find(s, kw, 1, true) then return true end end
		return false
	end

	local function handleParryTrack(track, kChar)
		local m = getParryMode()
		if not m or not track or not kChar or not kChar.Parent then return end
		if parryIsFakeAnim(track, kChar) then return end
		local id = ""
		pcall(function() id = tostring(track.Animation.AnimationId):match("%d+") or "" end)
		if id == "" or PARRY_SKIP_IDS[id] then return end
		if string.find(string.lower(safeToString(kChar.Name, "")), "veil", 1, true) then
			local s = ""
			pcall(function() s = string.lower(tostring(track.Name or "") .. " " .. tostring(track.Animation and track.Animation.Name or "")) end)
			if string.find(s, "spear", 1, true) or string.find(s, "throw", 1, true) or string.find(s, "charge", 1, true) then return end
		end
		local known = (PARRY_LUNGE_IDS[id] == true)
		local function looksLikeAnyAttack(tr, trackLen)
			local ok, pr = pcall(function() return tr.Priority end)
			if not ok or not (pr == Enum.AnimationPriority.Action or pr == Enum.AnimationPriority.Action2 or pr == Enum.AnimationPriority.Action3 or pr == Enum.AnimationPriority.Action4) then return false end
			local s = ""
			pcall(function() s = string.lower(tostring(tr.Name or "") .. " " .. tostring(tr.Animation and tr.Animation.Name or "")) end)
			for _, kw in ipairs(PARRY_ANIM_KW) do if string.find(s, kw, 1, true) then return false end end
			for _, kw in ipairs(PARRY_FAKE_KW) do if string.find(s, kw, 1, true) then return false end end
			local hasAtkKw = false
			for _, kw in ipairs(PARRY_ATK_KW) do if string.find(s, kw, 1, true) then hasAtkKw = true; break end end
			-- Serangan sambil lari/kejar (kejar dari belakang) tetap dihitung serangan.
			if not hasAtkKw then
				for _, kw in ipairs(PARRY_NOTATK_KW) do if string.find(s, kw, 1, true) then return false end end
			end
			-- Anim serangan cepat saat mengejar bisa < 0,30 dtk; VIP pakai batas lebih longgar.
			if trackLen > 0 and trackLen < (m == "vip" and 0.18 or 0.30) then return false end
			return true
		end
		local trackLen = 0
		pcall(function() trackLen = tonumber(track.Length) or 0 end)
		local allowNew = (m == "vip") and ((isOn(FeatureState.ParryVipNewAnim) and looksLikeNewParryAnim(track)) or looksLikeAnyAttack(track, trackLen))
		if not known and not allowNew then return end

		local maxTp = (m == "vip") and math.max(1.0, trackLen > 0 and (trackLen * 1.25 + 0.15) or 1.0) or 0.60
		local timeCap = (m == "vip") and math.max(1.5, trackLen * 1.6 + 0.4) or 1.0
		local tp0 = 0
		pcall(function() tp0 = track.TimePosition or 0 end)
		if tp0 > maxTp then return end

		if parryState.FiredTrack[track] then return end -- satu animasi cukup satu dagger
		rawSpawn(function()
			local startT = os.clock()
			local lastPos, lastT, velEst, confirms = nil, nil, nil, 0
			local lastTp, stallCount = -1, 0
			local lastLoopT, lowFps = os.clock(), false
			local firedHits, armed, lastFireT = 0, true, 0
			while not unloaded and isTokenValid() and track.IsPlaying do
				local curM = getParryMode()
				if not curM or parryIsFakeAnim(track, kChar) then return end
				local tp = 0
				pcall(function() tp = track.TimePosition or 0 end)
				if tp > maxTp or (os.clock() - startT) > timeCap then return end
				-- [ANTI FAKE] animasi yang dihentikan/diperlambat/dibekukan di tengah tidak diproses
				local spdT = 1
				pcall(function() spdT = tonumber(track.Speed) or 1 end)
				if spdT <= 0.15 then return end
				local loopNow = os.clock()
				local dtLoop = loopNow - lastLoopT
				if dtLoop > 0.045 then lowFps = true end
				if dtLoop > 0 and dtLoop < 0.5 then
					parryFrameAt = parryFrameAt == 0 and dtLoop or (parryFrameAt * 0.8 + dtLoop * 0.2)
					parryFrameSec = parryFrameAt
					FeatureState.ParryFrameSec = parryFrameSec
				end
				lastLoopT = loopNow
				FeatureState.ParryLowFps = lowFps
				if tp <= lastTp + 0.0005 then
					stallCount += 1
					if stallCount >= (lowFps and 8 or 4) then return end
				else
					stallCount = 0
				end
				lastTp = tp

				local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
				local kHRP = kChar:FindFirstChild("HumanoidRootPart")
				if myHRP and kHRP then
					local nowT, pos = os.clock(), kHRP.Position
					if lastPos and nowT > lastT then
						local v = (pos - lastPos) / (nowT - lastT)
						velEst = velEst and (velEst * 0.5 + v * 0.5) or v
					else
						velEst = kHRP.AssemblyLinearVelocity
					end
					lastPos, lastT = pos, nowT

					local verdict = evaluateParryVerdict(curM, kChar, kHRP, myHRP, velEst, track)
					if verdict == "fire" then
						confirms += 1
						-- [KONSISTEN] 1 frame "fire" langsung tembak. Anti fake sudah disaring
						-- di evaluateParryVerdict (anim palsu = "no"), jadi tidak perlu nunggu frame kedua.
						local needConf = 1
						if confirms >= needConf and armed then
							local lastK = parryState.LastFireByKiller[kChar] or 0
							local kGap = firedHits > 0 and 0.08 or 0.12
							if (os.clock() - lastK) >= kGap and scheduleParry(curM, kChar, velEst, track) then
								parryState.FiredTrack[track] = true
								parryState.LastFireByKiller[kChar] = os.clock()
								firedHits += 1
								lastFireT = os.clock()
								confirms = 0
								if curM ~= "vip" or firedHits >= 4 then return end
								-- [COMBO] tunggu senjata mundur dulu, baru parry ayunan combo berikutnya
								armed = false
							end
						end
					elseif verdict == "no" then
						if firedHits == 0 then return end
						confirms = 0
						if curM == "vip" and not armed and (os.clock() - lastFireT) > 0.05 then armed = true end
					else
						confirms = 0
						if firedHits > 0 and not armed and (os.clock() - lastFireT) > 0.05 and (parryGapByTrack[track] or 0) > 2.4 then
							-- [COMBO] senjata sudah ditarik/mundur, siap untuk hit combo berikutnya
							armed = true
						end
					end
				end
				RunService.RenderStepped:Wait()
			end
		end)
	end

	local function hookParryAnimator(animator, kChar)
		if not animator or parryState.SeenAnim[animator] then return end
		parryState.SeenAnim[animator] = true
		trackConn(animator.AnimationPlayed:Connect(function(tr) pcall(handleParryTrack, tr, kChar) end))
		pcall(function()
			for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do rawSpawn(handleParryTrack, tr, kChar) end
		end)
	end

	local function hookParryKillerModel(kChar)
		if not kChar or parryState.SeenModel[kChar] then return end
		parryState.SeenModel[kChar] = true
		local function bindHum(inst)
			if inst:IsA("Humanoid") then
				local an = inst:FindFirstChildOfClass("Animator")
				if an then hookParryAnimator(an, kChar) end
				trackConn(inst.ChildAdded:Connect(function(c) if c:IsA("Animator") then hookParryAnimator(c, kChar) end end))
			end
		end
		for _, c in ipairs(kChar:GetChildren()) do pcall(bindHum, c) end
		trackConn(kChar.ChildAdded:Connect(function(c) pcall(bindHum, c) end))
	end

	trackConn(task.spawn(function()
		while not unloaded do
			if getParryMode() then
				for _, k in ipairs(getParryKillers()) do pcall(hookParryKillerModel, k) end
				if getParryTool() then pcall(getParryClient, false) end
				task.wait(0.25)
			else
				task.wait(0.60)
			end
		end
	end))

	local parryRingFolder, parryRingMode, parryHub, parryDashes, parrySparks, parryGlowList, parryHairline = nil, nil, nil, nil, nil, nil, nil
	local parryBuiltR, parryBuiltExt, lastGlowT = 0, 0, 0
	local function clearParryRing()
		parryHub, parryDashes, parrySparks, parryGlowList, parryHairline, parryBuiltR, parryBuiltExt, lastGlowT = nil, nil, nil, nil, nil, 0, 0, 0
		if parryRingFolder then pcall(function() parryRingFolder:Destroy() end); parryRingFolder = nil end
		parryRingMode = nil
	end

	local function mkParrySeg(color, thick, alpha, folder)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Material, p.Color, p.Transparency = Enum.Material.Neon, color, alpha
		p.Size = Vector3.new(thick, 0.10, 1)
		p.Parent = folder
		return p
	end

	-- [PARRY RING V5] double ring ala versi lama, dirapikan:
	-- inti + glow halo + (VIP) cincin dash putih di luar yang muter.
	-- Ring/glow di-weld ke 1 hub (ringan di mobile); update tiap frame cuma dash VIP + nafas glow 10Hz.
	local function aroundPos(theta, R)
		return Vector3.new(math.sin(theta) * R, 0, -math.cos(theta) * R)
	end
	local function tangentRot(theta)
		return CFrame.Angles(0, math.pi * 0.5 - theta, 0)
	end

	local ringCore_N, ringGlow_N, dash_N = 88, 44, 48

	local function weldToHub(p, hub)
		p.Anchored = false
		p.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = hub, p, p
	end

	local function buildParryRing(m, radius, ext)
		clearParryRing()
		parryRingMode, parryBuiltR, parryBuiltExt = m, radius, ext or 0
		local folder = Instance.new("Folder")
		folder.Name = "HanxHubV4_ParryRing_" .. m
		folder.Parent = workspace
		parryRingFolder = folder
		local hub = Instance.new("Part")
		hub.Name = "Hub"
		hub.Anchored = true
		hub.CanCollide, hub.CanTouch, hub.CanQuery, hub.CastShadow = false, false, false, false
		hub.Transparency = 1
		hub.Size = Vector3.new(0.2, 0.2, 0.2)
		hub.CFrame = CFrame.new(0, 0, 0)
		hub.Parent = folder
		parryHub = hub
		local isVip = (m == "vip")
		-- VIP premium: zona killer = emas, dash animasi = putih-emas, spark = cyan
		local coreCol = isVip and Color3.fromRGB(255, 196, 84) or Color3.fromRGB(178, 100, 255)
		local glowCol = isVip and Color3.fromRGB(255, 140, 24) or Color3.fromRGB(140, 60, 240)
		-- [ZONA KILLER] ring inti+glow = batas masuk killer = range + extend (VIP)
		local zoneR = isVip and (radius + (ext or 0)) or radius
		radius = zoneR

		local coreLen = (2 * math.pi * radius / ringCore_N) * 1.55
		for i = 1, ringCore_N do
			local th = ((i - 1) / ringCore_N) * math.pi * 2
			local p = mkParrySeg(coreCol, isVip and 0.12 or 0.14, isVip and 0.04 or 0.10, folder)
			p.Name = "Ring"
			p.Size = Vector3.new(p.Size.X, 0.08, coreLen)
			p.CFrame = CFrame.new(aroundPos(th, radius)) * tangentRot(th)
			weldToHub(p, hub)
		end
		local glowLen = (2 * math.pi * radius / ringGlow_N) * 1.75
		local glowList = {}
		for i = 1, ringGlow_N do
			local th = ((i - 1) / ringGlow_N) * math.pi * 2
			local p = mkParrySeg(glowCol, isVip and 0.42 or 0.48, 0.80, folder)
			p.Name = "RingGlow"
			p.Size = Vector3.new(p.Size.X, 0.06, glowLen)
			p.CFrame = CFrame.new(aroundPos(th, radius)) * tangentRot(th)
			weldToHub(p, hub)
			glowList[i] = p
		end
		parryGlowList = glowList

		if isVip then
			-- [PIVOT SPIN] semua hiasan bergerak di-weld ke pivot yang diputar tiap frame.
			-- Cuma 4 pivot yang di-CFrame per frame -> dijamin muter mulus dan ringan.
			local dashR = math.max(2, radius - 1.8)
			local function mkPivot(name)
				local pv = Instance.new("Part")
				pv.Name = name
				pv.Anchored, pv.CanCollide, pv.CanTouch, pv.CanQuery, pv.CastShadow = true, false, false, false, false
				pv.Transparency = 1
				pv.Size = Vector3.new(0.2, 0.2, 0.2)
				pv.CFrame = CFrame.new(0, 0, 0)
				pv.Parent = folder
				return pv
			end
			-- 3 ekor comet putih-emas, tiap ekor 12 segmen, ekor makin pudar ke belakang
			local cometPivots, cometHalos, cometHeads = {}, {}, {}
			local perArc = 12
			local arcSpan = math.rad(38)
			for a = 0, 2 do
				local pv = mkPivot("Comet" .. a)
				local startTh = a * (math.pi * 2 / 3)
				for j = 1, perArc do
					local f = (j - 1) / (perArc - 1)
					local th = startTh + arcSpan * f
					local thick = 0.20 - 0.10 * f
					local plen = (2 * math.pi * dashR / 72) * (1.7 - 0.8 * f)
					local p = mkParrySeg(Color3.fromRGB(255, 238, 190), thick, 0.06 + 0.72 * (f ^ 1.4), folder)
					p.Name = "CometSeg"
					p.Size = Vector3.new(thick, 0.07, plen)
					p.CFrame = CFrame.new(aroundPos(th, dashR)) * tangentRot(th)
					weldToHub(p, pv)
				end
				-- kepala comet: kilau emas + inti putih panas berbentuk wajik
				local thHead = startTh + arcSpan + 0.05
				local glowHead = mkParrySeg(Color3.fromRGB(255, 200, 90), 0.56, 0.62, folder)
				glowHead.Name = "CometHalo"
				glowHead.Size = Vector3.new(0.56, 0.05, 0.56)
				glowHead.CFrame = CFrame.new(aroundPos(thHead, dashR)) * CFrame.Angles(0, math.rad(45), 0)
				weldToHub(glowHead, pv)
				local head = mkParrySeg(Color3.fromRGB(255, 252, 235), 0.30, 0.0, folder)
				head.Name = "CometHead"
				head.Size = Vector3.new(0.30, 0.06, 0.30)
				head.CFrame = CFrame.new(aroundPos(thHead, dashR)) * CFrame.Angles(0, math.rad(45), 0)
				weldToHub(head, pv)
				cometPivots[#cometPivots + 1] = pv
				cometHalos[#cometHalos + 1] = glowHead
				cometHeads[#cometHeads + 1] = head
			end
			parryDashes = { pivots = cometPivots, halos = cometHalos, heads = cometHeads }
			-- spark cyan muter berlawanan arah
			local sparkPv = mkPivot("Sparks")
			local sparkN = 16
			for i = 1, sparkN do
				local th = ((i - 1) / sparkN) * math.pi * 2
				local bright = (i % 2 == 0)
				local sz = bright and 0.26 or 0.16
				local p = mkParrySeg(Color3.fromRGB(140, 245, 255), sz, bright and 0.04 or 0.40, folder)
				p.Name = "Spark"
				p.Size = Vector3.new(sz, 0.07, sz)
				p.CFrame = CFrame.new(aroundPos(th, math.max(2, radius - 0.9))) * CFrame.Angles(0, math.rad(45), 0)
				weldToHub(p, sparkPv)
			end
			parrySparks = { pivot = sparkPv }
			-- garis tipis cyan di sisi dalam comet (hairline mewah), kedip pelan
			local hairR = math.max(2, radius - 2.8)
			local hairList = {}
			local hairN = 24
			for i = 1, hairN do
				local th = ((i - 1) / hairN) * math.pi * 2
				local p = mkParrySeg(Color3.fromRGB(150, 235, 255), 0.07, 0.34, folder)
				p.Name = "Hairline"
				p.Size = Vector3.new(0.07, 0.05, (2 * math.pi * hairR / hairN) * 1.6)
				p.CFrame = CFrame.new(aroundPos(th, hairR)) * tangentRot(th)
				weldToHub(p, hub)
				hairList[i] = p
			end
			parryHairline = hairList
		end
	end

	local function updateParryClock(pm, center)
		local ext = (pm == "vip") and safeClamp(tonumber(FeatureState.ParryVipExtend) or 6, 0, 25) or 0
		local R = (pm == "vip") and safeClamp(tonumber(FeatureState.ParryVipRange) or 16, 8, 45) or safeClamp(tonumber(FeatureState.ParryFreeRange) or 14, 5, 35)
		if parryRingMode ~= pm or not (parryHub and parryHub.Parent) or math.abs(R - parryBuiltR) > 0.2 or math.abs(ext - parryBuiltExt) > 0.2 then
			buildParryRing(pm, R, ext)
		end
		if not parryHub then return end
		parryHub.CFrame = CFrame.new(center)
		local tNow = os.clock()
		if parryGlowList and (tNow - lastGlowT) >= 0.2 and ((GUIRefs and GUIRefs.currentFps or 60) >= 20) then
			lastGlowT = tNow
			local a = 0.80 + 0.08 * math.sin(tNow * 2.4)
			for _, p in ipairs(parryGlowList) do p.Transparency = a end
			if parryHairline then
				local ha = 0.36 + 0.20 * math.sin(tNow * 2.4 + 1.0)
				for _, p in ipairs(parryHairline) do p.Transparency = ha end
			end
		end
		if parryDashes then
			-- [PIVOT SPIN] muter terus, kecepatan tetap, halus tiap frame
			local baseCF = parryHub.CFrame
			local ang = tNow * 1.35
			local pvs = parryDashes.pivots
			local halos, heads = parryDashes.halos, parryDashes.heads
			for i = 1, #pvs do
				pvs[i].CFrame = baseCF * CFrame.Angles(0, ang, 0)
				local ph = tNow * 3.2 + i * 2.1
				if halos and halos[i] then halos[i].Transparency = 0.52 + 0.26 * math.sin(ph) end
				if heads and heads[i] then heads[i].Transparency = 0.16 - 0.16 * math.sin(ph) end
			end
		end
		if parrySparks then
			parrySparks.pivot.CFrame = parryHub.CFrame * CFrame.Angles(0, -tNow * 0.85, 0)
		end
	end

	local parryWarnMap = setmetatable({}, { __mode = "k" })
	local function buildParryWarningGui()
		local bb = Instance.new("BillboardGui")
		bb.Name, bb.AlwaysOnTop, bb.ResetOnSpawn, bb.Enabled = "HanxHubV4_ParryWarn", true, false, false
		bb.Size, bb.StudsOffset, bb.MaxDistance = UDim2.fromOffset(62, 76), Vector3.new(0, 3.8, 0), 350

		local diamond = Instance.new("Frame")
		diamond.Name, diamond.AnchorPoint, diamond.Rotation, diamond.BorderSizePixel = "Diamond", Vector2.new(0.5, 0.5), 45, 0
		diamond.Position, diamond.Size, diamond.BackgroundColor3 = UDim2.fromOffset(31, 26), UDim2.fromOffset(34, 34), Color3.fromRGB(235, 55, 55)
		diamond.Parent = bb
		corner(diamond, 7); stroke(diamond, WHITE, 2.2, 0.05)

		local bangBar = Instance.new("Frame")
		bangBar.Name, bangBar.AnchorPoint, bangBar.BorderSizePixel = "BangBar", Vector2.new(0.5, 0.5), 0
		bangBar.Position, bangBar.Size, bangBar.BackgroundColor3 = UDim2.fromOffset(31, 21), UDim2.fromOffset(5, 15), WHITE
		bangBar.Parent = bb; corner(bangBar, 2)

		local bangDot = Instance.new("Frame")
		bangDot.Name, bangDot.AnchorPoint, bangDot.BorderSizePixel = "BangDot", Vector2.new(0.5, 0.5), 0
		bangDot.Position, bangDot.Size, bangDot.BackgroundColor3 = UDim2.fromOffset(31, 34), UDim2.fromOffset(5, 5), WHITE
		bangDot.Parent = bb; corner(bangDot, 99)

		local distLbl = Instance.new("TextLabel")
		distLbl.Name, distLbl.BackgroundTransparency, distLbl.Text = "DistTag", 1, ""
		distLbl.Position, distLbl.Size = UDim2.fromOffset(0, 52), UDim2.fromOffset(62, 16)
		distLbl.Font, distLbl.TextSize, distLbl.TextColor3, distLbl.TextStrokeTransparency = Enum.Font.GothamBold, fsz(11.5), WHITE, 0.25
		distLbl.Parent = bb

		local parent = (type(gethui) == "function" and gethui()) or CoreGui or LP:FindFirstChildOfClass("PlayerGui")
		if parent then pcall(function() bb.Parent = parent end) end
		return bb
	end

	local function hideAllParryWarn()
		for _, bb in pairs(parryWarnMap) do if bb then pcall(function() bb.Enabled = false end) end end
	end
	local function destroyAllParryWarn()
		for k, bb in pairs(parryWarnMap) do if bb then pcall(function() bb:Destroy() end) end; parryWarnMap[k] = nil end
	end

	-- [RELEASE PARRY] kalau survivor lepas dari gendongan killer (waktu angkat habis / diturunkan),
	-- auto parry langsung ke killer terdekat.
	local function parryAttrFlag(inst, keys)
		if not inst then return false end
		local ok, attrs = pcall(function() return inst:GetAttributes() end)
		if not ok or type(attrs) ~= "table" then return false end
		for k, v in pairs(attrs) do
			if v == true then
				local n = string.lower(tostring(k))
				if not (string.find(n, "can", 1, true) or string.find(n, "has", 1, true) or string.find(n, "was", 1, true)) then
					for _, kw in ipairs(keys) do
						if string.find(n, kw, 1, true) then return true end
					end
				end
			end
		end
		return false
	end

	local function isParryHooked(char)
		if not char then return false end
		local hum = char:FindFirstChildOfClass("Humanoid")
		for _, inst in ipairs({ char, LP, hum }) do
			if parryAttrFlag(inst, { "hooked", "onhook", "isdead" }) then return true end
		end
		return false
	end

	local function isParryCarried(char, killers)
		if not char then return false end
		local hum = char:FindFirstChildOfClass("Humanoid")
		for _, inst in ipairs({ char, LP, hum }) do
			if parryAttrFlag(inst, { "carried", "carrying", "grabbed", "grabbing", "pickedup", "beingheld" }) then return true end
		end
		if hum then
			local okSt, st = pcall(function() return hum:GetState() end)
			if okSt and (st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.PlatformStanding) then return true end
			if hum.PlatformStand == true then return true end
		end
		if killers then
			for _, k in ipairs(killers) do
				local kh = k:FindFirstChildOfClass("Humanoid")
				for _, inst in ipairs({ k, kh }) do
					if inst then
						local ok, attrs = pcall(function() return inst:GetAttributes() end)
						if ok and type(attrs) == "table" then
							for key, v in pairs(attrs) do
								local n = string.lower(tostring(key))
								if string.find(n, "carr", 1, true) or string.find(n, "grab", 1, true) or string.find(n, "hold", 1, true) or string.find(n, "pick", 1, true) then
									if v == char or v == LP or v == hum then return true end
									if typeof(v) == "Instance" and (v == char or v == hum or (v.Parent and v.Parent == char)) then return true end
									if type(v) == "string" and (string.lower(v) == string.lower(safeToString(LP.Name, "")) or string.lower(v) == string.lower(safeToString(char.Name, ""))) then return true end
								end
							end
						end
					end
				end
			end
		end
		return false
	end

	local function nearestParryKiller(myHRP, killers)
		local best, bestD = nil, math.huge
		for _, k in ipairs(killers) do
			local kh = k:FindFirstChild("HumanoidRootPart")
			if kh then
				local d = (kh.Position - myHRP.Position).Magnitude
				if d < bestD then bestD, best = d, k end
			end
		end
		return best, bestD
	end

	local parryCarryWas, parryCarrySince, parryReleaseUntil, parryReleaseNext, parryHookedWas = false, 0, 0, 0, false
	trackConn(task.spawn(function()
		while not unloaded do
			pcall(function()
				local m = getParryMode()
				local char = LP.Character
				local myHRP = char and char:FindFirstChild("HumanoidRootPart")
				if not (m and char and myHRP and isTokenValid()) then
					parryCarryWas, parryReleaseUntil, parryHookedWas = false, 0, false
					return
				end
				local nowT = os.clock()
				local killers = getParryKillers()
				local hooked = isParryHooked(char)
				-- [UNHOOK PARRY] baru lepas dari hook -> buka jendela parry langsung ke killer terdekat
				if hooked then
					parryHookedWas = true
				elseif parryHookedWas then
					parryHookedWas = false
					parryReleaseUntil = math.max(parryReleaseUntil, nowT + 0.9)
					parryReleaseNext = 0
				end
				local carried = (not hooked) and isParryCarried(char, killers)
				if carried then
					if not parryCarryWas then parryCarrySince = nowT end
					parryCarryWas = true
				else
					if parryCarryWas then
						parryCarryWas = false
						if (nowT - parryCarrySince) >= 0.12 then
							parryReleaseUntil = nowT + 0.7
							parryReleaseNext = 0
						end
					end
					-- [ANTI DAGGER SIA-SIA] saat lepas gendongan / unhook: JANGAN tembak parry ke killer terdekat.
					-- Parry hanya keluar kalau killer benar-benar memulai ayunan serangan yang valid
					-- (diproses monitor animasi + evaluateParryVerdict yang ketat).
				end
			end)
			task.wait(0.15)
		end
	end))

	local lastParryWarnAt = 0
	trackConn(RunService.Heartbeat:Connect(function()
		if unloaded or not isTokenValid() then clearParryRing(); hideAllParryWarn(); return end
		local ch = LP.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hum and hum.AutoRotate == false and os.clock() > parryState.RotUntil then pcall(function() hum.AutoRotate = true end) end
		local pm = getParryMode()
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if not pm or not hrp then clearParryRing(); hideAllParryWarn(); return end

		local wantRing = (pm == "vip" and isOn(FeatureState.ParryVipRing)) or (pm == "free" and isOn(FeatureState.ParryFreeRing))
		if wantRing then
			updateParryClock(pm, hrp.Position + Vector3.new(0, -2.8, 0))
		else
			clearParryRing()
		end

		if pm == "vip" and isOn(FeatureState.ParryVipWarn) then
			local nowT = os.clock()
			if (nowT - lastParryWarnAt) >= 0.12 then
				lastParryWarnAt = nowT
				local baseV = safeClamp(tonumber(FeatureState.ParryVipRange) or 16, 8, 45)
				local extV = safeClamp(tonumber(FeatureState.ParryVipExtend) or 6, 0, 25)
				local highPing = isOn(FeatureState.ParryVipHighPing)
				local pingSec = (highPing or isOn(FeatureState.ParryVipPing)) and (getParryPingMs() / 1000) or 0
				if highPing and pingSec < 0.12 then pingSec = 0.12 end
				local compScale = safeClamp((tonumber(FeatureState.ParryVipPingComp) or 75) / 100, 0, 2)
				if highPing then compScale = math.max(compScale, 1.15) end
				local warnRadius = baseV + extV + safeClamp(pingSec * 14.0 * compScale, 0, 6.0)
				local activeKillers = {}
				for _, k in ipairs(getParryKillers()) do
					local kh = k:FindFirstChild("HumanoidRootPart")
					if kh then
						local d = (kh.Position - hrp.Position).Magnitude
						if d <= warnRadius then
							activeKillers[k] = true
							local bb = parryWarnMap[k]
							if not bb or not bb.Parent then bb = buildParryWarningGui(); parryWarnMap[k] = bb end
							if bb and bb.Parent then
								bb.Adornee = k:FindFirstChild("Head") or kh
								bb.Enabled = true
								local dia = bb:FindFirstChild("Diamond")
								if dia then local sz = 34 + math.sin(nowT * 12) * 3; dia.Size = UDim2.fromOffset(sz, sz) end
								local lb = bb:FindFirstChild("DistTag")
								if lb then lb.Text = string.format("%dm", math.floor(d + 0.5)) end
							end
						end
					end
				end
				for k, bb in pairs(parryWarnMap) do if bb and not activeKillers[k] then pcall(function() bb.Enabled = false end) end end
			end
		else
			hideAllParryWarn()
		end
	end))

	-- ====== Tracker kecepatan killer: disampling TIAP FRAME (bukan cuma saat menembak) ======
	local velHist = setmetatable({}, { __mode = "k" })
	local freeSmoothOffset = Vector3.zero
	local vipSmoothPos = nil
	local HIST_WINDOW = 0.30
	
	local function trackKillerSample(kc, now)
		local hrp = kc and (kc:FindFirstChild("HumanoidRootPart") or kc:FindFirstChild("Torso"))
		if not (hrp and hrp:IsA("BasePart")) then return end
		local list = velHist[kc]
		if not list then
			list = {}
			velHist[kc] = list
		end
		local last = list[#list]
		if last and (now - last.t) < 0.004 then return end
		if last and (hrp.Position - last.p).Magnitude > 60 then
			for i = #list, 1, -1 do list[i] = nil end -- teleport/respawn: reset riwayat
		end
		list[#list + 1] = { t = now, p = hrp.Position }
		while #list > 0 and (now - list[1].t) > HIST_WINDOW do
			table.remove(list, 1)
		end
	end
	
	local function getSmoothedVel(kc)
		local list = velHist[kc]
		if not list or #list < 2 then return Vector3.zero end
		local now = os.clock()
		if now - list[#list].t > 0.25 then return Vector3.zero end -- data basi
		local sumW, sum = 0, Vector3.zero
		for i = 2, #list do
			local a, b = list[i - 1], list[i]
			local dt = b.t - a.t
			if dt > 0.002 then
				local v = (b.p - a.p) / dt
				if v.Magnitude < 150 then
					local w = math.exp((b.t - now) / 0.12)
					sum = sum + v * w
					sumW = sumW + w
				end
			end
		end
		if sumW <= 0 then return Vector3.zero end
		local v = sum / sumW
		return Vector3.new(v.X, v.Y * 0.35, v.Z) -- loncat/jatuh tidak ikut diprediksi penuh
	end

	-- [VIP FIX] Kecepatan reaktif (jendela ~0.10 detik) untuk killer yang zigzag / berhenti / banting arah mendadak.
	local function getReactiveVel(kc)
		local list = velHist[kc]
		if not list or #list < 2 then return Vector3.zero end
		local now = os.clock()
		local last = list[#list]
		if now - last.t > 0.25 then return Vector3.zero end
		local first = list[1]
		for i = #list, 1, -1 do
			if last.t - list[i].t >= 0.10 then first = list[i]; break end
		end
		local dt = last.t - first.t
		if dt < 0.03 then return Vector3.zero end
		local v = (last.p - first.p) / dt
		if v.Magnitude > 150 then return Vector3.zero end
		return Vector3.new(v.X, v.Y * 0.35, v.Z)
	end

	local lastTrackSample = 0
	trackConn(RunService.Heartbeat:Connect(function()
		if unloaded then return end
		if not (isVipActive() or isFreeActive()) then return end
		local now = os.clock()
		if (now - lastTrackSample) < (FeatureState.SlowMode and 0.05 or 0.03) then return end
		lastTrackSample = now
		for _, p in ipairs(Players:GetPlayers()) do
			local pc = p ~= LP and p.Character
			if pc and isKillerModel(p, pc) then
				trackKillerSample(pc, now)
			end
		end
	end))
	
	-- ====== Pengaturan prediksi ======
	local function getBulletSpeed()
		return safeClamp(tonumber(FeatureState.TofVipBulletSpeed) or 800, 200, 3000)
	end
	
	local pingCache, pingAt = 0, 0
	local function getLatency()
		local now = os.clock()
		if now - pingAt > 0.5 then
			pingAt = now
			local ms = 0
			pcall(function()
				ms = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
			end)
			pingCache = math.clamp((tonumber(ms) or 0) / 1000, 0, 0.6)
		end
		local comp = safeClamp(tonumber(FeatureState.TofVipPingComp) or 60, 0, 200) / 100
		return pingCache * comp
	end
	
	-- Titik temu peluru (kecepatan tetap) dengan target bergerak lurus; waktu terbang dihitung ulang tiap iterasi
	local function predictPoint(origin, anchorPos, vel, leadScale)
		local speed = getBulletSpeed()
		local latency = getLatency()
		local t = latency + (anchorPos - origin).Magnitude / speed
		local pos = anchorPos
		for _ = 1, 4 do
			pos = anchorPos + vel * (t * leadScale)
			t = latency + (pos - origin).Magnitude / speed
		end
		local offset = pos - anchorPos
		-- [HANX PATCH] ANTI MISS: batasi lead maksimal 18 stud supaya tidak menembak ke depan target
		local maxLead = math.min(18, math.max(4, (anchorPos - origin).Magnitude * 0.3))
		if offset.Magnitude > maxLead then
			pos = anchorPos + offset.Unit * maxLead
		end
		return pos
	end

	-- [HANX FIX] ANTI MISS SAAT JALAN: moncong peluru ikut bergerak bersama pemain.
	-- Server memakai posisi moncong saat paket sampai (terlambat sebesar ping),
	-- jadi titik asal digeser searah gerak pemain selama ping itu.
	SharedEnv.HanxHubV4_MoveComp = function(origin, ch)
		if typeof(origin) ~= "Vector3" then return origin end
		local c = ch or LP.Character
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		if not (hrp and hrp:IsA("BasePart")) then return origin end
		local v = hrp.AssemblyLinearVelocity
		local flat = Vector3.new(v.X, 0, v.Z)
		if flat.Magnitude < 1 then return origin end
		local lat = math.min(getLatency(), 0.25)
		if lat <= 0 then return origin end
		return origin + flat * lat
	end
	
	-- FREE: hanya menarget killer yang berada di dalam Aim FOV kamera (presisi prediksi sama dengan VIP)
	local function computeFreeAim(ch)
		local origin = getOriginPos(ch)
		if typeof(origin) ~= "Vector3" then return nil, nil, nil, origin end
		origin = SharedEnv.HanxHubV4_MoveComp(origin, ch)
	
		local kc, anchorPos, dist = nil, nil, nil
		local sp, spos = stickyAnchor(freeStickyTarget, true, getFreeFov(), origin)
		if sp and spos then
			kc, anchorPos = freeStickyTarget, spos
		end
		if not kc then
			local fkc, _, fpos, fdist = findTargetKiller(origin, false, 400, getFreeFov(), false)
			kc, anchorPos, dist = fkc, fpos, fdist
		end
		if kc and typeof(anchorPos) == "Vector3" and not dist then
			dist = (anchorPos - origin).Magnitude
		end
		if not kc or typeof(anchorPos) ~= "Vector3" then
			freeSmoothOffset = freeSmoothOffset:Lerp(Vector3.zero, 0.3)
			freeStickyTarget = nil
			return nil, nil, nil, origin
		end
		freeStickyTarget = kc
	
		local vel = getSmoothedVel(kc)
		-- [HANX FIX] ANTI ZIGZAG selalu aktif (tidak perlu toggle): killer yang banting
		-- arah / berhenti mendadak langsung pakai kecepatan reaktif 0.10 detik.
		local leadF = 1
		local fast = getReactiveVel(kc)
		if fast.Magnitude < 1.5 then
			vel = fast
		elseif vel.Magnitude > 1.5 and vel.Unit:Dot(fast.Unit) < 0.5 then
			vel = fast
			leadF = 0.6
		end
		if isOn(FeatureState.TofFreeZigZag) then leadF = leadF * 0.85 end
		-- [HANX] Sama seperti VIP: jarak dekat bidik langsung, tanpa lead.
		local aimPos
		if dist and dist < 35 then
			aimPos = anchorPos
		else
			aimPos = predictPoint(origin, anchorPos, vel, leadF)
		end
	
		if false then -- [FREE FIX] offset zigzag lama dimatikan (penyebab miss)
			local now = os.clock()
			if now - zzAt >= 0.14 then
				zzAt = now
				zzSign = -zzSign
			end
			local side = Vector3.new(-vel.Unit.Z, 0, vel.Unit.X)
			aimPos = aimPos + side * (safeClamp(dist * 0.012, 0.15, 1.4) * zzSign)
		end
	
		aimPos = Vector3.new(aimPos.X, safeClamp(aimPos.Y, anchorPos.Y - 0.6, anchorPos.Y + 1.0), aimPos.Z)
		freeSmoothOffset = (aimPos - anchorPos) -- [FREE FIX] tanpa smoothing, bidikan tidak tertinggal
		aimPos = anchorPos + freeSmoothOffset
	
		local dir = aimPos - origin
		if dir.Magnitude < 0.05 then
			dir = anchorPos - origin
		end
		if dir.Magnitude < 0.05 then return nil, nil, nil, origin end
		return dir.Unit, aimPos, kc, origin
	end
	
	-- [HANX PATCH] ANTI SELF-HIT: geser titik mulai tembak keluar dari badan sendiri,
	-- ke sisi yang menghadap killer. Peluru tidak boleh kena diri sendiri.
	local function selfClearShot(origin, dir, targetPos)
		local ch = LP.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if not (hrp and hrp:IsA("BasePart")) then return origin end
		if typeof(origin) ~= "Vector3" or typeof(dir) ~= "Vector3" or dir.Magnitude < 0.01 then return origin end
		if typeof(targetPos) ~= "Vector3" then return origin end
		local d = dir.Unit
		local bodyR = 2.2
		local t = (hrp.Position - origin):Dot(d)
		local closest = origin + d * math.max(t, 0)
		if (closest - hrp.Position).Magnitude > bodyR then return origin end
		-- mulai dari depan badan, di garis yang sama menuju killer
		local ahead = hrp.Position + d * (bodyR + 1.6)
		if (targetPos - ahead).Magnitude < 1.2 then return origin end
		-- jangan geser lebih jauh dari 60% jarak ke target (cegah arah berbalik)
		if (ahead - origin).Magnitude > (targetPos - origin).Magnitude * 0.6 then return origin end
		return ahead
	end

	-- VIP: 360° omni (atas/bawah/belakang), prediksi intercept + anti peluru mental ke diri sendiri
	local function computeVipAim(ch)
		local origin = getOriginPos(ch)
		if typeof(origin) ~= "Vector3" then return nil, nil, nil, origin end

		-- Naikkan titik asal sedikit agar ray tidak nembus torso sendiri saat pitch ekstrem
		origin = origin + Vector3.new(0, 0.35, 0)
		origin = SharedEnv.HanxHubV4_MoveComp(origin, ch)

		local ignoreFov = true -- VIP selalu 360°
		local kc, anchorPos, dist = nil, nil, nil
		-- target lengket dulu: killer yang sedang di-hit tetap jadi target
		local sp, spos = stickyAnchor(vipStickyTarget, false, 0, origin)
		if sp and spos then
			kc, anchorPos = vipStickyTarget, spos
		end
		if not kc then
			local vkc, _, vpos, vdist = findTargetKiller(origin, true, getVipRange(), getVipFov(), ignoreFov)
			kc, anchorPos, dist = vkc, vpos, vdist
		end
		if kc and typeof(anchorPos) == "Vector3" and not dist then
			dist = (anchorPos - origin).Magnitude
		end
		-- [HANX PATCH] ANTI MISS (VIP): kalau killer ada di luar Max Lock Range,
		-- tetap dikunci. Arah tembakan tidak pernah jatuh ke arah kamera selama killer ada.
		if not kc then
			kc, _, anchorPos, dist = findTargetKiller(origin, true, 1e6, 180, true)
		end
		if not kc or typeof(anchorPos) ~= "Vector3" then
			vipSmoothPos = nil
			vipStickyTarget = nil
			setTofStatus("target", "-")
			return nil, nil, nil, origin
		end

		vipStickyTarget = kc
		setTofStatus("target", safeToString(kc.Name, "?"))
		local vel = getSmoothedVel(kc)
		local leadScale = safeClamp((tonumber(FeatureState.TofVipLeadScale) or 100) / 100, 0.3, 3.0)

		-- [HANX FIX] ANTI ZIGZAG selalu aktif: killer yang banting arah / berhenti
		-- mendadak langsung pakai kecepatan reaktif (jendela 0.10 s), bukan rata-rata lama.
		local fast = getReactiveVel(kc)
		if fast.Magnitude < 1.5 then
			vel = fast
		elseif vel.Magnitude > 1.5 and vel.Unit:Dot(fast.Unit) < 0.5 then
			vel = fast
			leadScale = leadScale * 0.6
		end
		if isOn(FeatureState.TofVipZigZag) then leadScale = leadScale * 0.85 end

		-- [HANX] Jarak dekat: bidik langsung ke target. Lead bikin peluru lewat di jarak dekat.
		local lockedPos
		if dist and dist < 35 then
			lockedPos = anchorPos
		else
			lockedPos = predictPoint(origin, anchorPos, vel, leadScale)
		end

		-- Bidik pusat tubuh (bukan pure head-only), biarkan Y mengikuti target + lead (boleh beda jauh saat target loncat)
		lockedPos = Vector3.new(
			lockedPos.X,
			safeClamp(lockedPos.Y, anchorPos.Y - 1.2, anchorPos.Y + 2.2),
			lockedPos.Z
		)

		-- [HANX PATCH] ANTI MISS JARAK JAUH: peluru game jatuh karena gravitasi.
		-- Bidik sedikit di atas target sesuai waktu terbang peluru.
		local dropPct = safeClamp(tonumber(FeatureState.TofVipDropComp) or 100, 0, 200) / 100
		if dropPct > 0 then
			local travel = math.max(0, (lockedPos - origin).Magnitude / getBulletSpeed())
			lockedPos = lockedPos + Vector3.new(0, 0.5 * 196.2 * travel * travel * dropPct, 0)
		end

		vipSmoothPos = lockedPos

		local dir = vipSmoothPos - origin
		if dir.Magnitude < 0.05 then
			dir = anchorPos - origin
		end
		if dir.Magnitude < 0.05 then return nil, nil, nil, origin end

		-- Anti-jam: pastikan arah tidak mengarah ke HRP sendiri
		local ch2 = ch or LP.Character
		local hrp = ch2 and ch2:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then
			local unit = dir.Unit
			local toSelf = (hrp.Position - origin)
			local along = toSelf:Dot(unit)
			if along > 0 and along < 3.5 and (origin + unit * along - hrp.Position).Magnitude < 2.6 then
				-- [HANX FIX] dorongan dibatasi supaya tidak melewati killer di jarak dekat
				local cap = math.max(0, (vipSmoothPos - origin).Magnitude - 2)
				local push = math.min(along + 2.8, cap)
				if push > 0 then
					origin = origin + unit * push
					dir = vipSmoothPos - origin
					if dir.Magnitude < 0.05 then dir = anchorPos - origin end
				end
			end
		end

		-- [HANX PATCH] anti self-hit: garis tembak tidak boleh lewat badan sendiri
		local shotOrigin = selfClearShot(origin, dir.Unit, vipSmoothPos)
		if shotOrigin ~= origin then
			local nd = vipSmoothPos - shotOrigin
			if nd.Magnitude > 0.05 then
				origin = shotOrigin
				dir = nd
			end
		end

		if dir.Magnitude < 0.05 then return nil, nil, nil, origin end
		return dir.Unit, vipSmoothPos, kc, origin
	end

	-- ===== VIP: INSTANT CHARGE (skip hold 3 detik) + ANTI COOLDOWN JAM =====
	-- [HANX PATCH] cari modul tuning dengan nama toleran, simpan & pulihkan SEMUA field
	local tuningHooked = false
	local function applyTuningBypass(tuning)
		if type(tuning) ~= "table" or type(tuning.STEPS) ~= "table" then return false end
		if not SharedEnv.HanxHubV4_TofStepsBackup then
			local bak = {}
			for i, step in ipairs(tuning.STEPS) do
				bak[i] = {
					at = step.at, casual = step.casual, ranked = step.ranked,
					jam = step.jam, empty = step.empty,
				}
			end
			SharedEnv.HanxHubV4_TofStepsBackup = bak
			SharedEnv.HanxHubV4_TofJamLockBackup = tuning.JAM_LOCK
			SharedEnv.HanxHubV4_TofStepsCount = #tuning.STEPS
		end
		local bak = SharedEnv.HanxHubV4_TofStepsBackup
		local want = false -- [HANX PATCH] skip charge dimatikan: penyebab tembakan ditolak server
		if want then
			for i, step in ipairs(tuning.STEPS) do
				local at = (i == 1) and 0.02 or ((i == 2) and 0.04 or math.min(0.06 + (i - 3) * 0.01, 0.12))
				step.at = at
				step.casual = at
				if step.ranked ~= nil then step.ranked = at end
				step.jam = 0 -- [HANX PATCH] jam dimatikan, empty dibiarkan asli
			end
			if tuning.JAM_LOCK ~= nil then tuning.JAM_LOCK = 0 end
		elseif bak then
			for i, step in ipairs(tuning.STEPS) do
				if bak[i] then
					step.at = bak[i].at
					step.casual = bak[i].casual
					step.ranked = bak[i].ranked
					step.jam = bak[i].jam
					step.empty = bak[i].empty
				end
			end
			if SharedEnv.HanxHubV4_TofJamLockBackup ~= nil then
				tuning.JAM_LOCK = SharedEnv.HanxHubV4_TofJamLockBackup
			end
		end
		return true
	end

	local function installVipChargeBypass()
		pcall(function()
			local tuningMod = findTofModuleScript("tuning")
			if not tuningMod then return end
			local ok, tuning = pcall(require, tuningMod)
			if not ok or not applyTuningBypass(tuning) then return end
			tuningHooked = true
			setTofStatus("tuning", tuningMod:GetFullName())
			Callbacks["TOF / VipAntiJam_Tuning"] = function() pcall(applyTuningBypass, tuning) end
		end)
	end

	-- Hook TwistoffateEffects.aimDirection (sumber arah bidik utama Twist of Fate)
	local tofEffects, origAimDir
	local installingHook = false
	local lastVipTarget, lastVipAimPos = nil, nil

	local function restoreAimDir()
		if tofEffects and origAimDir then
			pcall(function() tofEffects.aimDirection = origAimDir end)
		end
	end

	local function installTofHook()
		if origAimDir or installingHook then return end
		installingHook = true
		task.spawn(function()
			pcall(installVipChargeBypass)
			pcall(function()
				-- [HANX PATCH] nama modul beda versi / beda huruf tetap ketemu
				local fxMod
				for _ = 1, 20 do
					fxMod = findTofModuleScript("effect")
					if fxMod then break end
					task.wait(0.5)
				end
				if not fxMod then
					setTofStatus("aimHook", "module not found")
					return
				end

				local e = require(fxMod)
				local oldFn = e.aimDirection
				if type(oldFn) ~= "function" then return end

				-- Hook effects.own juga: visual bullet + self raycast harus ikut arah VIP
				if type(e.own) == "function" and not e.__hanxOwnHooked then
					local oldOwn = e.own
					e.own = function(character, gun, dir)
						if isVipActive() then
							local d, aimPos, kc, origin = computeVipAim(character or LP.Character)
							if d and typeof(d) == "Vector3" then
								dir = d.Unit
								-- muzzle aman: dorong keluar badan sepanjang arah tembak
								if typeof(origin) == "Vector3" then
									origin = origin + dir * 0.9
								end
							end
						end
						return oldOwn(character, gun, dir)
					end
					e.__hanxOwnHooked = true
				end

				e.aimDirection = function(character, camCF)
					if unloaded or not isTokenValid() then
						return oldFn(character, camCF)
					end

					if isVipActive() then
						local dir, aimPos, kc = computeVipAim(character or LP.Character)
						-- Fallback: pakai last lock kalau scan gagal 1 frame (sering saat pitch atas/bawah ekstrem)
						if (not dir or not kc) and lastVipTarget and lastVipTarget.Parent and lastVipAimPos
							and (os.clock() - (tofStatus.aimAt or 0)) < 0.15 then
							local origin = getOriginPos(character or LP.Character) or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position)
							if typeof(origin) == "Vector3" and typeof(lastVipAimPos) == "Vector3" then
								local d = lastVipAimPos - origin
								if d.Magnitude > 0.05 then
									dir, aimPos, kc = d.Unit, lastVipAimPos, lastVipTarget
								end
							end
						end
						if dir and typeof(dir) == "Vector3" and dir.Magnitude > 0.01 then
							lastVipTarget, lastVipAimPos = kc, aimPos
							tofStatus.aimAt = os.clock()
							clearSelfQuery(0.55)
							if kc then showHitTag(kc, aimPos) end
							return dir.Unit
						end
					elseif isFreeActive() then
						-- FREE: hanya dalam FOV kamera
						local dir, _, kc = computeFreeAim(character or LP.Character)
						if kc then clearSelfQuery(0.45) end
						if dir and kc and typeof(dir) == "Vector3" and dir.Magnitude > 0.01 then
							return dir.Unit
						end
					end

					return oldFn(character, camCF)
				end

				tofEffects, origAimDir = e, oldFn
				setTofStatus("aimHook", "hooked: " .. safeToString(fxMod:GetFullName(), "?"))
			end)
			installingHook = false
		end)
	end



	-- Force Fire remote: arah = VIP lock, step = 3 (full charge, tanpa hold 3 detik)
	local fireWrapped = false
	local function wrapTofFireRemote()
		if fireWrapped then return end
		pcall(function()
			local remotes = ReplicatedStorageRef:WaitForChild("Remotes", 8)
			local items = remotes and remotes:WaitForChild("Items", 8)
			local tof = items and items:FindFirstChild("Twist of Fate")
			local fireEv = tof and tof:FindFirstChild("Fire")
			if not fireEv or not fireEv:IsA("RemoteEvent") then return end
			if fireEv.__hanxWrapped then fireWrapped = true return end

			local oldFire = fireEv.FireServer
			fireEv.FireServer = function(self, gun, dir, step, ...)
				if isVipActive() then
					local d, aimPos, kc, origin = computeVipAim(LP.Character)
					if d and typeof(d) == "Vector3" and d.Magnitude > 0.01 then
						dir = d.Unit
					elseif lastVipTarget and lastVipAimPos and typeof(lastVipAimPos) == "Vector3" then
						local origin2 = getOriginPos(LP.Character)
						if typeof(origin2) == "Vector3" then
							local dd = lastVipAimPos - origin2
							if dd.Magnitude > 0.05 then dir = dd.Unit end
						end
					end
					-- [HANX PATCH] Anti jam TIDAK menyentuh step/charge lagi.
					-- Memaksa step pernah membuat server menolak tembakan dan terlihat seperti meleset.
					lastShotAt = os.clock()
					setTofStatus("shots", (tonumber(tofStatus.shots) or 0) + 1)
				end
				return oldFire(self, gun, dir, step, ...)
			end
			fireEv.__hanxWrapped = true
			fireWrapped = true
		end)
	end

	-- Hook RemoteEvent tembakan VIP agar arah peluru juga diarahkan 360° ke killer
	local lastTofRefresh = 0
	trackConn(RunService.Heartbeat:Connect(function()
		if unloaded then return end
		if os.clock() - lastTofRefresh > 45 then
			lastTofRefresh = os.clock()
			pcall(refreshTofRemoteSet)
			if isVipActive() then
				if not origAimDir then pcall(installTofHook) end
				pcall(installVipChargeBypass)
			end
		end
	end))

	local remoteHooked = false
	local function installVipRemoteHook()
		if remoteHooked or SharedEnv.HanxHubV4_TofVipRemoteHook then
			remoteHooked = true
			return
		end
		if type(getnamecallmethod) ~= "function" then return end
		if type(hookmetamethod) ~= "function" and type(getrawmetatable) ~= "function" then return end

		local busy = false
		local callOld

		-- [ARCEUS FIX] badan hook dipakai untuk dua jalur pemasangan di bawah.
		local function ncHook(self, ...)
				-- Jalur cepat: saat VIP mati, jangan panggil pcall tiap namecall (ini dipanggil ribuan kali per detik).
				if busy or unloaded or not isVipActive() then
					return callOld(self, getnamecallmethod(), ...)
				end
				local mOk, method = pcall(getnamecallmethod) -- [FIX] ditangkap paling awal
				if not isTokenValid() then
					return callOld(self, method, ...)
				end

				if mOk and (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" and self:IsA("RemoteEvent") then
					local rn = string.lower(safeToString(self.Name, ""))
					local fn = string.lower(safeToString(self:GetFullName(), ""))
					-- [VIP FIX] remote reload jangan pernah ikut diubah arahnya
					if string.find(rn, "reload", 1, true) or string.find(fn, "reload", 1, true) then
						return callOld(self, method, ...)
					end
					if isTofRemote(self)
						or string.find(rn, "twistoffate", 1, true)
						or string.find(rn, "castray", 1, true)
						or string.find(rn, "emperorgun", 1, true)
						or string.find(fn, "twist of fate", 1, true) then

						local aimOk, dir, aimPos, kc, aimOrigin = pcall(computeVipAim, LP.Character)
						if not aimOk then dir, aimPos, kc = nil, nil, nil end
						if dir and typeof(aimPos) == "Vector3" then
							busy = true
							local args = table.pack(...) -- [FIX] aman untuk argumen nil
							local origArgs = table.pack(...)
							local safeOrigin, shotDir = aimOrigin, dir.Unit
							pcall(function()
								safeOrigin = SharedEnv.HanxHubV4_SelfClear(aimOrigin, dir.Unit, aimPos)
								if safeOrigin ~= aimOrigin then
									local d2 = aimPos - safeOrigin
									-- arah hanya diganti kalau masih menuju target (tidak berbalik)
									if d2.Magnitude > 0.5 and d2.Unit:Dot(dir.Unit) > 0.3 then shotDir = d2.Unit end
								end
							end)
							clearSelfQuery(0.45)
							-- [VIP FIX] dibungkus pcall: error di sini dulu membuat busy=true selamanya (hook macet) / tembakan gagal terkirim
							pcall(function()
							for i = 1, args.n do
								local val = args[i]
								if typeof(val) == "Vector3" then
									-- [FIX] klasifikasi per nilai, bukan per urutan argumen:
									-- vektor ~unit = arah tembak, vektor jauh dari muzzle = titik target, sisanya (posisi asal) dibiarkan
									local vm = val.Magnitude
									if vm >= 0.85 and vm <= 1.15 then
										args[i] = shotDir
									elseif vm > 0.01 and typeof(aimOrigin) == "Vector3" and (val - aimOrigin).Magnitude <= 8 and safeOrigin ~= aimOrigin then
										args[i] = safeOrigin -- titik asal tembakan digeser keluar dari badan sendiri
									elseif vm > 0.01 and typeof(aimOrigin) == "Vector3" and (val - aimOrigin).Magnitude > 4 then -- [VIP FIX] sebelumnya 15: target jarak dekat tidak ikut diganti
										args[i] = aimPos
									end
								elseif typeof(val) == "CFrame" then
									local cp = ((val.Position - aimOrigin).Magnitude <= 6) and safeOrigin or val.Position
									args[i] = CFrame.lookAt(cp, cp + shotDir) -- [FIX] posisi asli dipertahankan, hanya arah yang diubah
								elseif type(val) == "table" then
									if typeof(val.dir) == "Vector3" then val.dir = shotDir end
									if typeof(val.direction) == "Vector3" then val.direction = shotDir end
									if typeof(val.origin) == "Vector3" then val.origin = safeOrigin end
									if typeof(val.targetPos) == "Vector3" then val.targetPos = aimPos end
									if typeof(val.position) == "Vector3" then val.position = aimPos end
									if kc and kc.Parent then
										if val.target then val.target = kc end
										if val.character then val.character = kc end
										if val.enemy then val.enemy = kc end
									end
								end
							end
							end)
							if getgenv().HANX_TOF_DEBUG then
								pcall(function()
									print("[HANX TOF] remote:", self:GetFullName())
									print("[HANX TOF] muzzle:", dbgFmt(aimOrigin), "aimPos:", dbgFmt(aimPos), "dir:", dbgFmt(dir))
									for i = 1, args.n do
										print(string.format("[HANX TOF]  arg%d: %s  ->  %s", i, dbgFmt(origArgs[i]), dbgFmt(args[i])))
									end
								end)
							end
							lastShotAt = os.clock()
							-- [HANX FIX] tembakan berikutnya scan ulang target dari posisi terbaru,
							-- jangan pakai cache lama (penyebab tembakan kedua meleset).
							lastKillCache.at = 0
							setTofStatus("shots", (tonumber(tofStatus.shots) or 0) + 1)
							busy = false
							local rets = table.pack(pcall(callOld, self, method, table.unpack(args, 1, args.n)))
							-- reload & HIT tag dijalankan SETELAH tembakan terkirim, bukan sebelumnya
							task.delay(0.06, function()
								pcall(showHitTag, kc, aimPos)
							end)
							if not rets[1] then error(rets[2], 0) end
							return table.unpack(rets, 2, rets.n)
						end
					end
				end

				return callOld(self, method, ...)
		end

		local function markHooked()
			remoteHooked = true
			SharedEnv.HanxHubV4_TofVipRemoteHook = true
		end

		local ok = pcall(function()
			local setNcm = (type(setnamecallmethod) == "function") and setnamecallmethod or nil
			local function makeCallOld(fn)
				return function(self, method, ...)
					if method and setNcm then pcall(setNcm, method) end
					return fn(self, ...)
				end
			end

			-- Jalur utama: hookmetamethod (aman di Arceus / Delta). Metatable mentah +
			-- setreadonly sering memicu error "attempt to index nil" di layer protect mobile.
			if type(hookmetamethod) == "function" then
				local fnOld = hookmetamethod(game, "__namecall", ncHook)
				if type(fnOld) == "function" then
					callOld = makeCallOld(fnOld)
					markHooked()
					return
				end
			end

			if type(getrawmetatable) ~= "function" then return end
			local mt = getrawmetatable(game)
			if not mt or type(mt.__namecall) ~= "function" then return end
			callOld = makeCallOld(mt.__namecall)
			if type(setreadonly) == "function" then pcall(setreadonly, mt, false) end
			pcall(function() mt.__namecall = ncHook end)
			if type(setreadonly) == "function" then pcall(setreadonly, mt, true) end
			markHooked()
		end)

		if not ok then busy = false end
	end

	local function cleanupVisuals()
		hideLaser()
		hideBoxGui()
		hideFovGui()
		clearHitTags()
		restoreAimDir()
	end

	local function destroyVisuals()
		cleanupVisuals()
		clearParryRing()
		destroyAllParryWarn()
		if laserPart then pcall(function() laserPart:Destroy() end); laserPart = nil end
		if boxGui then pcall(function() boxGui:Destroy() end); boxGui = nil end
		if fovGui then pcall(function() fovGui:Destroy() end); fovGui = nil end
	end

	-- Dipasang setelah GUI tampil supaya execute di HP tidak terasa lama.
	task.spawn(function()
		task.wait(1.5)
		if unloaded then return end
		pcall(installTofHook)
		pcall(installVipRemoteHook)
		pcall(wrapTofFireRemote)
		pcall(installVipChargeBypass)
		pcall(refreshTofRemoteSet)
	end)

	trackConn(RunService.RenderStepped:Connect(function()
		if unloaded or not isTokenValid() then return end

		local vipOn = isVipActive()
		local freeOn = isFreeActive()

		if not vipOn and not freeOn then
			hideLaser()
			hideBoxGui()
			hideFovGui()
			return
		end

		local ch = LP.Character
		if not ch or not ch.Parent then
			hideLaser()
			hideBoxGui()
			hideFovGui()
			return
		end

		local cam = workspace.CurrentCamera
		local hasTof = hasTOFEquippedOrOwned(ch)

		if vipOn then
			hideFovGui()

			local dir, aimPos, kc, origin = computeVipAim(ch)
			if dir and typeof(origin) == "Vector3" then
				-- [HANX PATCH] CAMERA LOCK OPSIONAL (default OFF, halus, hanya sekitar tembakan).
				if isOn(FeatureState.TofVipCamLock) and cam and typeof(aimPos) == "Vector3"
					and (os.clock() - lastShotAt) < 0.6 then
					pcall(function()
						local cp = cam.CFrame.Position
						local toAim = aimPos - cp
						if toAim.Magnitude > 0.1 then
							cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cp, cp + toAim.Unit), 0.3)
						end
					end)
				end
				renderTargetBox(kc)
				local aiming = false
				pcall(function()
					aiming = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
						or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
						or UserInputService:IsKeyDown(Enum.KeyCode.F)
				end)
				local wantLaser = hasTof
					and isOn(FeatureState.TofVipLaser)
					and ((not isOn(FeatureState.TofVipLaserOnlyAim)) or aiming)
				if wantLaser then
					renderLaser(origin, aimPos or (origin + dir * getLaserMaxLen()), getLaserThick(), getLaserMaxLen())
				else
					hideLaser()
				end
			else
				hideBoxGui()
				hideLaser()
			end
			return
		end

		-- Mode FREE: arah hadap killer di dalam FOV + laser jika diaktifkan
		hideBoxGui()
		renderFreeFov()

		if not hasTof or not isOn(FeatureState.TofFreeShowLaser) then
			hideLaser()
			return
		end

		local origin = getOriginPos(ch)
		local dir, aimPos = computeFreeAim(ch)
		if typeof(origin) == "Vector3" and dir then
			renderLaser(origin, aimPos or (origin + dir * 400), 0.16, 400)
		elseif typeof(origin) == "Vector3" and cam then
			renderLaser(origin, origin + cam.CFrame.LookVector * 250, 0.14, 250)
		else
			hideLaser()
		end
	end))

	table.insert(TOFDowngradeHooks, function()
		FeatureState.TofVipEnable = false
		FeatureState.ParryVipEnable = false
		hideBoxGui()
		hideLaser()
		hideAllParryWarn()
		if parryRingMode == "vip" then clearParryRing() end
	end)

	table.insert(TOFCleanupHooks, function()
		FeatureState.TofFreeEnable = false
		FeatureState.TofVipEnable = false
		FeatureState.ParryFreeEnable = false
		FeatureState.ParryVipEnable = false
		destroyVisuals()
	end)

	-- Callbacks TOF
	Callbacks["TOF / FreeEnable"] = function(v)
		FeatureState.TofFreeEnable = isOn(v)
		if isOn(v) then
			installTofHook()
			pcall(wrapTofFireRemote)
			pcall(installVipChargeBypass)
		end
		if not isFreeActive() and not isVipActive() then cleanupVisuals() end
	end
	Callbacks["TOF / FreeFOV"] = function(v)
		FeatureState.TofFreeFov = safeClamp(tonumber(v) or 90, 15, 180)
	end
	Callbacks["TOF / FreeZigZag"] = function(v)
		FeatureState.TofFreeZigZag = isOn(v)
	end
	Callbacks["TOF / FreeShowCircle"] = function(v)
		FeatureState.TofFreeShowCircle = isOn(v)
	end
	Callbacks["TOF / FreeShowLaser"] = function(v)
		FeatureState.TofFreeShowLaser = isOn(v)
	end

	Callbacks["TOF / VipEnable"] = function(v)
		if not isVipUnlocked() then
			FeatureState.TofVipEnable = false
			return
		end
		FeatureState.TofVipEnable = isOn(v)
		if isOn(v) then
			installTofHook()
			installVipRemoteHook()
			pcall(wrapTofFireRemote)
			pcall(installVipChargeBypass)
		else
			hideBoxGui()
			hideLaser()
		end
	end
	Callbacks["TOF / VipCamLock"] = function(v)
		FeatureState.TofVipCamLock = isOn(v)
	end
	Callbacks["TOF / VipRange"] = function(v)
		FeatureState.TofVipRange = safeClamp(tonumber(v) or 450, 50, 2000)
	end
	Callbacks["TOF / VipFov"] = function(v)
		FeatureState.TofVipFov = safeClamp(tonumber(v) or 180, 15, 180)
	end
	Callbacks["TOF / VipIgnoreFov"] = function(v)
		FeatureState.TofVipIgnoreFov = isOn(v)
	end
	Callbacks["TOF / VipLeadScale"] = function(v)
		FeatureState.TofVipLeadScale = safeClamp(tonumber(v) or 100, 30, 300)
	end
	Callbacks["TOF / VipLineSmooth"] = function(v)
		FeatureState.TofVipLineSmooth = safeClamp(tonumber(v) or 70, 0, 100)
	end
	Callbacks["TOF / VipZigZag"] = function(v)
		FeatureState.TofVipZigZag = isOn(v)
	end
	Callbacks["TOF / VipShowLaser"] = function(v)
		FeatureState.TofVipLaser = isOn(v)
	end
	Callbacks["TOF / VipLaserOnlyAim"] = function(v)
		FeatureState.TofVipLaserOnlyAim = isOn(v)
	end
	Callbacks["TOF / VipLaserLen"] = function(v)
		FeatureState.TofVipLaserLen = safeClamp(tonumber(v) or 550, 50, 1200)
	end
	Callbacks["TOF / VipLaserThick"] = function(v)
		FeatureState.TofVipLaserThick = safeClamp(tonumber(v) or 16, 5, 60)
	end
	Callbacks["TOF / VipTargetBox"] = function(v)
		FeatureState.TofVipTargetBox = isOn(v)
	end
	Callbacks["TOF / VipBulletSpeed"] = function(v)
		FeatureState.TofVipBulletSpeed = safeClamp(tonumber(v) or 800, 200, 3000)
	end
	Callbacks["TOF / VipDropComp"] = function(v)
		FeatureState.TofVipDropComp = safeClamp(tonumber(v) or 100, 0, 200)
	end
	Callbacks["TOF / VipPingComp"] = function(v)
		FeatureState.TofVipPingComp = safeClamp(tonumber(v) or 60, 0, 200)
	end
	Callbacks["TOF / VipHitText"] = function(v)
		FeatureState.TofVipHitText = isOn(v)
	end

	-- Callbacks Auto Parry (FREE & VIP)
	Callbacks["Parry / FreeEnable"] = function(v)
		FeatureState.ParryFreeEnable = isOn(v)
		if isOn(v) then
			pcall(getParryClient, true)
		elseif not getParryMode() then
			clearParryRing()
			hideAllParryWarn()
		end
	end
	Callbacks["Parry / FreeRange"] = function(v)
		FeatureState.ParryFreeRange = safeClamp(tonumber(v) or 14, 5, 35)
	end
	Callbacks["Parry / FreeFace"] = function(v)
		FeatureState.ParryFreeFace = safeClamp(tonumber(v) or 8, 0, 10)
	end
	Callbacks["Parry / FreeFaceOn"] = function(v)
		FeatureState.ParryFreeFaceOn = isOn(v)
	end
	Callbacks["Parry / FreeAggr"] = function(v)
		FeatureState.ParryFreeAggr = safeClamp(tonumber(v) or 0, 0, 100)
	end
	Callbacks["Parry / FreeRing"] = function(v)
		FeatureState.ParryFreeRing = isOn(v)
		if not isOn(v) and parryRingMode == "free" then clearParryRing() end
	end

	Callbacks["Parry / VipEnable"] = function(v)
		if not isVipUnlocked() then
			FeatureState.ParryVipEnable = false
			return
		end
		FeatureState.ParryVipEnable = isOn(v)
		if isOn(v) then
			pcall(getParryClient, true)
		else
			hideAllParryWarn()
			if parryRingMode == "vip" then clearParryRing() end
		end
	end
	Callbacks["Parry / VipRange"] = function(v)
		FeatureState.ParryVipRange = safeClamp(tonumber(v) or 16, 8, 45)
	end
	Callbacks["Parry / VipDelayMs"] = function(v)
		FeatureState.ParryVipDelayMs = safeClamp(tonumber(v) or 0, 0, 350)
	end
	Callbacks["Parry / VipExtend"] = function(v)
		FeatureState.ParryVipExtend = safeClamp(tonumber(v) or 6, 0, 25)
	end
	Callbacks["Parry / VipFace"] = function(v)
		FeatureState.ParryVipFace = safeClamp(tonumber(v) or 9, 0, 10)
	end
	Callbacks["Parry / VipPingComp"] = function(v)
		FeatureState.ParryVipPingComp = safeClamp(tonumber(v) or 75, 0, 200)
	end
	Callbacks["Parry / VipOffset"] = function(v)
		FeatureState.ParryVipOffset = safeClamp(tonumber(v) or 0, -80, 80)
	end
	Callbacks["Parry / VipRing"] = function(v)
		FeatureState.ParryVipRing = isOn(v)
		if not isOn(v) and parryRingMode == "vip" then clearParryRing() end
	end
	Callbacks["Parry / VipWarn"] = function(v)
		FeatureState.ParryVipWarn = isOn(v)
		if not isOn(v) then hideAllParryWarn() end
	end
	Callbacks["Parry / VipAntiFake"] = function(v)
		FeatureState.ParryVipAntiFake = isOn(v)
	end
	Callbacks["Parry / VipAntiMiss"] = function(v)
		FeatureState.ParryVipAntiMiss = isOn(v)
	end
	Callbacks["Parry / VipPing"] = function(v)
		FeatureState.ParryVipPing = isOn(v)
	end
	Callbacks["Parry / VipPingHigh"] = function(v)
		FeatureState.ParryVipHighPing = isOn(v)
	end
	Callbacks["Parry / VipNewAnim"] = function(v)
		FeatureState.ParryVipNewAnim = isOn(v)
	end
	Callbacks["Parry / VipAggr"] = function(v)
		FeatureState.ParryVipAggr = isOn(v)
	end

	-- UI Cards (semua default OFF, kolom kiri = FREE, kolom kanan = VIP)
	local freeSec = sectionCard(GUIRefs.LeftColumn, "TWIST OF FATE (FREE)")
	addFeatureRow(freeSec, {
		Title = "TOF FOV Aim",
		Subtitle = "Target killer di FOV • FREE",
		Icon = "crosshair",
		Key = "TOF / FreeEnable",
		Vip = false,
		SyncKey = "TofFreeEnable",
		GetState = function() return isOn(FeatureState.TofFreeEnable) end,
		Controls = {
			{
				Type = "slider",
				Label = "Aim FOV",
				Min = 15,
				Max = 180,
				Default = FeatureState.TofFreeFov or 90,
				Suffix = "°",
				Key = "TOF / FreeFOV",
				GetState = function() return FeatureState.TofFreeFov end,
			},
			{
				Type = "toggle",
				Label = "Zig-Zag Dodge",
				Default = false,
				Key = "TOF / FreeZigZag",
				GetState = function() return isOn(FeatureState.TofFreeZigZag) end,
			},
			{
				Type = "toggle",
				Label = "Show FOV Circle",
				Default = false,
				Key = "TOF / FreeShowCircle",
				GetState = function() return isOn(FeatureState.TofFreeShowCircle) end,
			},
			{
				Type = "toggle",
				Label = "Show Aim Laser",
				Default = false,
				Key = "TOF / FreeShowLaser",
				GetState = function() return isOn(FeatureState.TofFreeShowLaser) end,
			},
		},
	})

	local parryFreeSec = sectionCard(GUIRefs.LeftColumn, "AUTO PARRY (FREE)")
	addFeatureRow(parryFreeSec, {
		Title = "Auto Parry Ring",
		Subtitle = "Cincin parry • FREE",
		Icon = "shield",
		Key = "Parry / FreeEnable",
		Vip = false,
		SyncKey = "ParryFreeEnable",
		GetState = function() return isOn(FeatureState.ParryFreeEnable) end,
		Controls = {
			{
				Type = "slider",
				Label = "Ring Size",
				Min = 5,
				Max = 35,
				Default = FeatureState.ParryFreeRange or 14,
				Suffix = "m",
				Key = "Parry / FreeRange",
				GetState = function() return FeatureState.ParryFreeRange end,
			},
			{
				Type = "toggle",
				Label = "Face Killer",
				Default = true,
				Key = "Parry / FreeFaceOn",
				GetState = function() return FeatureState.ParryFreeFaceOn ~= false end,
			},
			{
				Type = "slider",
				Label = "Face Sensitivity",
				Min = 0,
				Max = 10,
				Default = FeatureState.ParryFreeFace or 8,
				Suffix = "",
				Key = "Parry / FreeFace",
				GetState = function() return FeatureState.ParryFreeFace end,
			},
			{
				Type = "slider",
				Label = "Aggressive Slider",
				Min = 0,
				Max = 100,
				Default = FeatureState.ParryFreeAggr or 0,
				Suffix = "%",
				Key = "Parry / FreeAggr",
				GetState = function() return FeatureState.ParryFreeAggr end,
			},
			{
				Type = "toggle",
				Label = "Show Ring",
				Default = false,
				Key = "Parry / FreeRing",
				GetState = function() return isOn(FeatureState.ParryFreeRing) end,
			},
		},
	})

	local vaultSec = sectionCard(GUIRefs.LeftColumn, "FAST VAULT")
	addFeatureRow(vaultSec, {
		Title = "Fast Vault",
		Subtitle = "Fast • Always • Unlimited",
		Icon = "zap",
		Key = "Survivor / VaultFast",
		Vip = false,
		SyncKey = "VaultEnabled",
		GetState = function() return FeatureState.VaultEnabled == true end,
		Controls = {
			{
				Type = "toggle",
				Label = "Mode Fast (No Anim)",
				Default = true,
				Key = "Survivor / VaultModeFast",
				GetState = function() return (FeatureState.VaultMode or "Fast") == "Fast" end,
			},
			{
				Type = "toggle",
				Label = "Mode Always Vault",
				Default = false,
				Key = "Survivor / VaultModeAlways",
				GetState = function() return FeatureState.VaultMode == "Always" end,
			},
			{
				Type = "toggle",
				Label = "Unlimited Vault",
				Default = false,
				Key = "Survivor / VaultUnlimited",
				GetState = function() return FeatureState.VaultUnlimited == true end,
			},
		},
	})

	local genFreeSec = sectionCard(GUIRefs.LeftColumn, "SKILL CHECK GENERATOR")
	addFeatureRow(genFreeSec, {
		Title = "Auto Generator",
		Subtitle = "Normal • Perfect • Instant",
		Icon = "wrench",
		Key = "Survivor / GenSkill",
		Vip = false,
		SyncKey = "GenSkill",
		GetState = function() return FeatureState.GenSkill == true end,
		Controls = {
			{
				Type = "toggle",
				Label = "Mode Normal",
				Default = true,
				Key = "Survivor / GenNormal",
				GetState = function() return (FeatureState.GenSkillMode or "Normal") == "Normal" end,
			},
			{
				Type = "toggle",
				Label = "Mode Perfect",
				Default = false,
				Key = "Survivor / GenPerfect",
				GetState = function() return FeatureState.GenSkillMode == "Perfect" end,
			},
			{
				Type = "toggle",
				Label = "Mode Instant (VIP)",
				Default = false,
				Key = "Survivor / GenInstant",
				GetState = function() return FeatureState.GenSkillMode == "Instant" and isVipUnlocked() end,
			},
			{
				Type = "slider",
				Label = "Skill Speed",
				Min = 1,
				Max = 3,
				Default = 1,
				Suffix = "x",
				Key = "Survivor / GenSkillSpeed",
				GetState = function() return FeatureState.GenSkillSpeed end,
			},
		},
	})

	local vipSec = sectionCard(GUIRefs.RightColumn, "TWIST OF FATE (VIP)")
	addFeatureRow(vipSec, {
		Title = "TOF VIP Omni-Aim",
		Subtitle = "Omni 360° + presisi killer",
		Icon = "target",
		Key = "TOF / VipEnable",
		Vip = true,
		SyncKey = "TofVipEnable",
		GetState = function() return isOn(FeatureState.TofVipEnable) and isVipUnlocked() end,
		Controls = {
			{
				Type = "toggle",
				Label = "Camera Lock (Opsional)",
				Default = false,
				Key = "TOF / VipCamLock",
				GetState = function() return isOn(FeatureState.TofVipCamLock) end,
			},
			{
				Type = "slider",
				Label = "Max Lock Range",
				Min = 50,
				Max = 2000,
				Default = FeatureState.TofVipRange or 450,
				Suffix = "m",
				Key = "TOF / VipRange",
				GetState = function() return FeatureState.TofVipRange end,
			},
			{
				Type = "slider",
				Label = "Aim FOV",
				Min = 15,
				Max = 180,
				Default = FeatureState.TofVipFov or 180,
				Suffix = "°",
				Key = "TOF / VipFov",
				GetState = function() return FeatureState.TofVipFov end,
			},
			{
				Type = "toggle",
				Label = "Ignore FOV (360° Omni)",
				Default = false,
				Key = "TOF / VipIgnoreFov",
				GetState = function() return isOn(FeatureState.TofVipIgnoreFov) end,
			},
			{
				Type = "slider",
				Label = "Lead Scale",
				Min = 30,
				Max = 300,
				Default = FeatureState.TofVipLeadScale or 100,
				Suffix = "%",
				Key = "TOF / VipLeadScale",
				GetState = function() return FeatureState.TofVipLeadScale end,
			},
			{
				Type = "slider",
				Label = "Line Smooth",
				Min = 0,
				Max = 100,
				Default = FeatureState.TofVipLineSmooth or 70,
				Suffix = "%",
				Key = "TOF / VipLineSmooth",
				GetState = function() return FeatureState.TofVipLineSmooth end,
			},
			{
				Type = "slider",
				Label = "Bullet Speed",
				Min = 200,
				Max = 3000,
				Default = FeatureState.TofVipBulletSpeed or 800,
				Suffix = "",
				Key = "TOF / VipBulletSpeed",
				GetState = function() return FeatureState.TofVipBulletSpeed end,
			},
			{
				Type = "slider",
				Label = "Ping Comp",
				Min = 0,
				Max = 200,
				Default = FeatureState.TofVipPingComp or 60,
				Suffix = "%",
				Key = "TOF / VipPingComp",
				GetState = function() return FeatureState.TofVipPingComp end,
			},
			{
				Type = "toggle",
				Label = "Zig-Zag Dodge",
				Default = false,
				Key = "TOF / VipZigZag",
				GetState = function() return isOn(FeatureState.TofVipZigZag) end,
			},
			{
				Type = "toggle",
				Label = "Show Aim Laser",
				Default = false,
				Key = "TOF / VipShowLaser",
				GetState = function() return isOn(FeatureState.TofVipLaser) end,
			},
			{
				Type = "toggle",
				Label = "Laser Only When Aim",
				Default = false,
				Key = "TOF / VipLaserOnlyAim",
				GetState = function() return isOn(FeatureState.TofVipLaserOnlyAim) end,
			},
			{
				Type = "slider",
				Label = "Laser Length",
				Min = 50,
				Max = 1200,
				Default = FeatureState.TofVipLaserLen or 550,
				Suffix = "m",
				Key = "TOF / VipLaserLen",
				GetState = function() return FeatureState.TofVipLaserLen end,
			},
			{
				Type = "slider",
				Label = "Laser Thickness",
				Min = 5,
				Max = 60,
				Default = FeatureState.TofVipLaserThick or 16,
				Suffix = "",
				Key = "TOF / VipLaserThick",
				GetState = function() return FeatureState.TofVipLaserThick end,
			},
			{
				Type = "toggle",
				Label = "Target Box ESP",
				Default = false,
				Key = "TOF / VipTargetBox",
				GetState = function() return isOn(FeatureState.TofVipTargetBox) end,
			},
			{
				Type = "toggle",
				Label = "HIT! Floating Tag",
				Default = false,
				Key = "TOF / VipHitText",
				GetState = function() return isOn(FeatureState.TofVipHitText) end,
			},
		},
	})

	local parryVipSec = sectionCard(GUIRefs.RightColumn, "AUTO PARRY (VIP)")

	local trapSec = sectionCard(GUIRefs.RightColumn, "SKILL CHECK TRAPS")
	addFeatureRow(trapSec, {
		Title = "Auto Trap Check",
		Subtitle = "Legit • Instant • FREE",
		Icon = "bug",
		Key = "Survivor / TrapSkill",
		Vip = false,
		SyncKey = "TrapSkill",
		GetState = function() return FeatureState.TrapSkill == true end,
		Controls = {
			{
				Type = "toggle",
				Label = "Mode Legit",
				Default = true,
				Key = "Survivor / TrapLegit",
				GetState = function() return (FeatureState.TrapSkillMode or "Legit") == "Legit" end,
			},
			{
				Type = "toggle",
				Label = "Mode Instant",
				Default = false,
				Key = "Survivor / TrapInstant",
				GetState = function() return FeatureState.TrapSkillMode == "Instant" end,
			},
		},
	})
	addFeatureRow(parryVipSec, {
		Title = "Auto Parry VIP",
		Subtitle = "Cincin ganda • anti fake • anti miss",
		Icon = "shield-check",
		Key = "Parry / VipEnable",
		Vip = true,
		SyncKey = "ParryVipEnable",
		GetState = function() return isOn(FeatureState.ParryVipEnable) and isVipUnlocked() end,
		Controls = {
			{
				Type = "slider",
				Label = "Parry Range",
				Min = 8,
				Max = 45,
				Default = FeatureState.ParryVipRange or 16,
				Suffix = "m",
				Key = "Parry / VipRange",
				GetState = function() return FeatureState.ParryVipRange end,
			},
			{
				Type = "slider",
				Label = "Delay Timing",
				Min = 0,
				Max = 350,
				Default = FeatureState.ParryVipDelayMs or 0,
				Suffix = "ms",
				Key = "Parry / VipDelayMs",
				GetState = function() return FeatureState.ParryVipDelayMs end,
			},
			{
				Type = "slider",
				Label = "Offset Parry",
				Min = -80,
				Max = 80,
				Default = FeatureState.ParryVipOffset or 0,
				Suffix = "ms",
				Key = "Parry / VipOffset",
				StepButtons = true,
				Step = 5,
				GetState = function() return FeatureState.ParryVipOffset end,
			},
			{
				Type = "slider",
				Label = "Reach Extend",
				Min = 0,
				Max = 25,
				Default = FeatureState.ParryVipExtend or 6,
				Suffix = "m",
				Key = "Parry / VipExtend",
				GetState = function() return FeatureState.ParryVipExtend end,
			},
			{
				Type = "slider",
				Label = "Face Sensitivity",
				Min = 0,
				Max = 10,
				Default = FeatureState.ParryVipFace or 9,
				Suffix = "",
				Key = "Parry / VipFace",
				GetState = function() return FeatureState.ParryVipFace end,
			},
			{
				Type = "slider",
				Label = "Ping Compensation",
				Min = 0,
				Max = 200,
				Default = FeatureState.ParryVipPingComp or 75,
				Suffix = "%",
				Key = "Parry / VipPingComp",
				GetState = function() return FeatureState.ParryVipPingComp end,
			},
			{
				Type = "toggle",
				Label = "Show VIP Dual Ring",
				Default = false,
				Key = "Parry / VipRing",
				GetState = function() return isOn(FeatureState.ParryVipRing) end,
			},
			{
				Type = "toggle",
				Label = "Killer Warning Icon",
				Default = false,
				Key = "Parry / VipWarn",
				GetState = function() return isOn(FeatureState.ParryVipWarn) end,
			},
			{
				Type = "toggle",
				Label = "Anti Fake Hit",
				Default = false,
				Key = "Parry / VipAntiFake",
				GetState = function() return isOn(FeatureState.ParryVipAntiFake) end,
			},
			{
				Type = "toggle",
				Label = "Anti Miss Dagger",
				Default = false,
				Key = "Parry / VipAntiMiss",
				GetState = function() return isOn(FeatureState.ParryVipAntiMiss) end,
			},
			{
				Type = "toggle",
				Label = "Anti Delay Timing",
				Default = false,
				Key = "Parry / VipPing",
				GetState = function() return isOn(FeatureState.ParryVipPing) end,
			},
			{
				Type = "toggle",
				Label = "High Ping Mode (100ms+)",
				Default = false,
				Key = "Parry / VipPingHigh",
				GetState = function() return isOn(FeatureState.ParryVipHighPing) end,
			},
			{
				Type = "toggle",
				Label = "Detect New Anim",
				Default = false,
				Key = "Parry / VipNewAnim",
				GetState = function() return isOn(FeatureState.ParryVipNewAnim) end,
			},
			{
				Type = "toggle",
				Label = "Aggressive Mode",
				Default = false,
				Key = "Parry / VipAggr",
				GetState = function() return isOn(FeatureState.ParryVipAggr) end,
			},
		},
	})
end

-- ============================================================================
-- -- NAVIGASI HALAMAN --
-- ============================================================================
GUIRefs.Pages = {
	{ Name = "Home",     Subtitle = "Script information, links & redeem key",        Icon = "home",     Color = Color3.fromRGB(167, 139, 250), Build = buildHome },
	{ Name = "Survivor", Subtitle = "Twist of Fate • Parry • Skill Check", Icon = "shield",   Color = Color3.fromRGB(56, 218, 227), Build = buildSurvivor },
	{ Name = "Visuals",  Subtitle = "Player, killer & object ESP",                   Icon = "eye",      Color = Color3.fromRGB(96, 165, 250), Build = buildVisuals },
	{ Name = "Killer",   Subtitle = "Combat & killer tracking tools",                Icon = "flame",    Color = Color3.fromRGB(251, 113, 133), Build = buildKiller },
	{ Name = "Misc",     Subtitle = "Server setting, anti lag & anti AFK",            Icon = "layers",   Color = Color3.fromRGB(250, 204, 21), Build = buildMisc },
	{ Name = "Config",   Subtitle = "Save presets, multi load & auto load",          Icon = "settings", Color = Color3.fromRGB(74, 222, 160), Build = buildConfig },
}

local NAV_TEXT = Color3.fromRGB(234, 236, 242)

GUIRefs.navButtons = {}
GUIRefs.activePageName = nil

local function selectPage(page)
	if not page or GUIRefs.activePageName == page.Name then return end
	GUIRefs.activePageName = page.Name
	GUIRefs.PageTitle.Text = page.Name
	GUIRefs.PageSubTitle.Text = page.Subtitle
	GUIRefs.pageColor = page.Color or Color3.fromRGB(234, 236, 242)
	clearColumns()
	local ok, err = pcall(page.Build)
	if not ok then
		warn("Page build failed [" .. safeToString(page.Name, "?") .. "]:", safeToString(err, "unknown"))
	end
	for _, fn in ipairs(PageSyncHooks) do
		pcall(fn)
	end
	tickVipState()

	for name, entry in pairs(GUIRefs.navButtons) do
		local selected = (name == page.Name)
		tween(entry.button, {
			BackgroundColor3 = WHITE,
			BackgroundTransparency = selected and 0.85 or 1,
		}, 0.2)
		entry.stroke.Color = WHITE
		entry.stroke.Transparency = selected and 0.75 or 0.92
		entry.label.TextColor3 = selected and WHITE or NAV_TEXT
		setIconGlyph(entry.icon, entry.iconName, 15, selected and WHITE or NAV_TEXT)
	end
	GUIRefs.PageSubTitle.TextColor3 = NAV_TEXT
end

local navGap = 10
local navRowHeight = UDim2.new(1, 0, 1 / #GUIRefs.Pages, -((#GUIRefs.Pages - 1) * navGap + navGap) / #GUIRefs.Pages)

for idx, page in ipairs(GUIRefs.Pages) do
	local navBtn = make("TextButton", {
		Name = "Nav_" .. page.Name,
		LayoutOrder = idx,
		AutoButtonColor = false,
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = navRowHeight,
		Text = "",
	}, GUIRefs.NavScroll)
	corner(navBtn, 12)
	local nStroke = stroke(navBtn, WHITE, 1.15, 0.92)

	local icon = addIcon(navBtn, page.Icon, 15, NAV_TEXT, UDim2.new(0, 12, 0.5, 0), Vector2.new(0, 0.5))
	local label = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Text = page.Name,
		TextColor3 = NAV_TEXT,
		TextSize = fsz(11.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, navBtn)

	GUIRefs.navButtons[page.Name] = {
		button = navBtn,
		stroke = nStroke,
		icon = icon,
		iconName = page.Icon,
		label = label,
		color = NAV_TEXT,
	}

	trackConn(navBtn.MouseEnter:Connect(function()
		if GUIRefs.activePageName ~= page.Name then
			tween(navBtn, { BackgroundColor3 = WHITE, BackgroundTransparency = 0.94 }, 0.16)
		end
	end))
	trackConn(navBtn.MouseLeave:Connect(function()
		if GUIRefs.activePageName ~= page.Name then
			tween(navBtn, { BackgroundColor3 = WHITE, BackgroundTransparency = 1 }, 0.2)
		end
	end))
	trackConn(navBtn.MouseButton1Click:Connect(function()
		selectPage(page)
	end))
end

local function applySearchFilter(rawQuery)
	local q = string.lower(string.match(safeToString(rawQuery, ""), "^%s*(.-)%s*$") or "")
	local firstMatchPage = nil

	for _, page in ipairs(GUIRefs.Pages) do
		local entry = GUIRefs.navButtons[page.Name]
		if entry then
			local match = (q == "") or string.find(string.lower(page.Name), q, 1, true) ~= nil
			entry.button.Visible = match
			if match and not firstMatchPage then
				firstMatchPage = page
			end
		end
	end

	if q ~= "" and firstMatchPage and GUIRefs.activePageName ~= firstMatchPage.Name then
		selectPage(firstMatchPage)
	elseif q == "" and not GUIRefs.activePageName then
		selectPage(GUIRefs.Pages[1])
	end

	for _, col in ipairs({ GUIRefs.LeftColumn, GUIRefs.RightColumn }) do
		for _, sec in ipairs(col:GetChildren()) do
			if sec:IsA("Frame") and string.sub(sec.Name, 1, 8) == "Section_" then
				local anyItemVisible = false
				for _, child in ipairs(sec:GetChildren()) do
					if child:IsA("GuiObject") and child.LayoutOrder > 0 then
						local lbl = child:FindFirstChildWhichIsA("TextLabel", true)
						local itemMatch = (q == "")
							or (lbl and string.find(string.lower(safeToString(lbl.Text, "")), q, 1, true) ~= nil)
							or string.find(string.lower(safeToString(sec.Name, "")), q, 1, true) ~= nil
						child.Visible = itemMatch == true
						if child.Visible then anyItemVisible = true end
					end
				end
				sec.Visible = (q == "") or anyItemVisible
			end
		end
	end
end

trackConn(GUIRefs.SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
	applySearchFilter(GUIRefs.SearchInput.Text)
end))

-- ============================================================================
-- -- FLOATING ICON DRAGGABLE + DRAG WINDOW + MINIMIZE / EXPAND / CLOSE --
-- ============================================================================
GUIRefs.FloatButton = make("TextButton", {
	Name = "HanxHubV4_FloatingIcon",
	AutoButtonColor = false,
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromOffset(18, 86),
	Size = UDim2.fromOffset(52, 52),
	BackgroundColor3 = Theme.Sidebar,
	BackgroundTransparency = 0.12,
	BorderSizePixel = 0,
	Text = "",
	Visible = false,
	ZIndex = 60,
}, GUIRefs.ScreenGui)
corner(GUIRefs.FloatButton, 16)
GUIRefs.floatStroke = stroke(GUIRefs.FloatButton, WHITE, 1.5, 0.22)
attachStaticRoundedBg(GUIRefs.FloatButton, 0.52, 16)

GUIRefs.floatLogo = make("ImageLabel", {
	Name = "FloatLogo",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -10, 1, -10),
	BackgroundTransparency = 1,
	Image = HANX_ASSETS.minisize_logo_id,
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 62,
}, GUIRefs.FloatButton)
corner(GUIRefs.floatLogo, 12)

GUIRefs.isExpanded = false
GUIRefs.savedPreExpandSize = GUIRefs.Root.Size
GUIRefs.savedPreExpandPos = GUIRefs.Root.Position

local function setMainVisible(visible)
	if unloaded then return end
	if visible then
		lockRootInsideScreen()
		GUIRefs.Root.Visible = true
		GUIRefs.FloatButton.Visible = false
	else
		GUIRefs.Root.Visible = false
		GUIRefs.FloatButton.Visible = true
		lockFloatInsideScreen()
	end
end

local function toggleExpand()
	if not GUIRefs.Root or not GUIRefs.Root.Parent then return end
	local cam = workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
	local sc = math.max(GUIRefs.UIScale.Scale or 1, 0.05)

	if not GUIRefs.isExpanded then
		GUIRefs.savedPreExpandSize = GUIRefs.Root.Size
		GUIRefs.savedPreExpandPos = GUIRefs.Root.Position
		GUIRefs.isExpanded = true

		local targetW = math.floor(((vp.X - GUIRefs.screenMargin * 2) / sc))
		local targetH = math.floor(((vp.Y - GUIRefs.screenMargin * 2) / sc))
		GUIRefs.Root.Size = UDim2.fromOffset(math.max(420, targetW), math.max(300, targetH))
		GUIRefs.Root.Position = UDim2.fromScale(0.5, 0.5)
		lockRootInsideScreen()
	else
		GUIRefs.isExpanded = false
		GUIRefs.Root.Size = GUIRefs.savedPreExpandSize
		GUIRefs.Root.Position = GUIRefs.savedPreExpandPos
		lockRootInsideScreen()
	end
end

trackConn(GUIRefs.ExpandBtn.MouseButton1Click:Connect(function()
	toggleExpand()
end))

trackConn(GUIRefs.Minimize.MouseButton1Click:Connect(function()
	setMainVisible(false)
end))

GUIRefs.floatDragging = false
GUIRefs.floatDragStartInput = Vector2.zero
GUIRefs.floatDragStartPos = Vector2.zero
GUIRefs.floatMoved = false

trackConn(GUIRefs.FloatButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		GUIRefs.floatDragging = true
		GUIRefs.floatMoved = false
		GUIRefs.floatDragStartInput = Vector2.new(input.Position.X, input.Position.Y)
		GUIRefs.floatDragStartPos = Vector2.new(GUIRefs.FloatButton.Position.X.Offset, GUIRefs.FloatButton.Position.Y.Offset)
		tween(GUIRefs.FloatButton, { BackgroundColor3 = Theme.Hover }, 0.12)
		tween(GUIRefs.floatStroke, { Color = WHITE, Transparency = 0.08 }, 0.12)
	end
end))

trackConn(UserInputService.InputChanged:Connect(function(input)
	if not GUIRefs.floatDragging or not GUIRefs.FloatButton.Visible then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local delta = Vector2.new(input.Position.X, input.Position.Y) - GUIRefs.floatDragStartInput
		if delta.Magnitude > 5 then
			GUIRefs.floatMoved = true
		end
		GUIRefs.FloatButton.Position = UDim2.fromOffset(
			math.floor(GUIRefs.floatDragStartPos.X + delta.X + 0.5),
			math.floor(GUIRefs.floatDragStartPos.Y + delta.Y + 0.5)
		)
		lockFloatInsideScreen()
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if GUIRefs.floatDragging then
			GUIRefs.floatDragging = false
			lockFloatInsideScreen()
			tween(GUIRefs.FloatButton, { BackgroundColor3 = Theme.Sidebar }, 0.16)
			tween(GUIRefs.floatStroke, { Color = WHITE, Transparency = 0.22 }, 0.16)
			if not GUIRefs.floatMoved then
				setMainVisible(true)
			end
		end
	end
end))

GUIRefs.winDragging = false
GUIRefs.winDragStartInput = Vector2.zero
GUIRefs.winDragStartOffset = Vector2.zero

local function beginWinDrag(input)
	if GUIRefs.isExpanded or not GUIRefs.Root.Visible then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		GUIRefs.winDragging = true
		GUIRefs.winDragStartInput = Vector2.new(input.Position.X, input.Position.Y)
		GUIRefs.winDragStartOffset = Vector2.new(GUIRefs.Root.Position.X.Offset, GUIRefs.Root.Position.Y.Offset)
	end
end

trackConn(GUIRefs.DragHeaderStrip.InputBegan:Connect(beginWinDrag))

trackConn(UserInputService.InputChanged:Connect(function(input)
	if not GUIRefs.winDragging or GUIRefs.isExpanded or not GUIRefs.Root.Visible then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local sc = math.max(GUIRefs.UIScale.Scale or 1, 0.05)
		local delta = (Vector2.new(input.Position.X, input.Position.Y) - GUIRefs.winDragStartInput) / sc
		GUIRefs.Root.Position = UDim2.new(
			0.5, math.floor(GUIRefs.winDragStartOffset.X + delta.X + 0.5),
			0.5, math.floor(GUIRefs.winDragStartOffset.Y + delta.Y + 0.5)
		)
		lockRootInsideScreen()
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if GUIRefs.winDragging then
			GUIRefs.winDragging = false
			lockRootInsideScreen()
		end
	end
end))

-- ============================================================================
-- -- KONFIRMASI CLOSE --
-- ============================================================================
GUIRefs.ConfirmBackdrop = make("Frame", {
	Name = "CloseConfirmBackdrop",
	Size = UDim2.fromScale(1, 1),
	Position = UDim2.fromScale(0, 0),
	BackgroundColor3 = Color3.fromRGB(4, 2, 10),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 40,
}, GUIRefs.Root)
corner(GUIRefs.ConfirmBackdrop, GUIRefs.panelRadius)

GUIRefs.ConfirmBox = make("Frame", {
	Name = "CloseConfirmBox",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(310, 148),
	BackgroundColor3 = Theme.Sidebar,
	BackgroundTransparency = 0.14,
	BorderSizePixel = 0,
	ZIndex = 41,
}, GUIRefs.ConfirmBackdrop)
corner(GUIRefs.ConfirmBox, 18)
stroke(GUIRefs.ConfirmBox, WHITE, 1.25, 0.25)
attachStaticRoundedBg(GUIRefs.ConfirmBox, 0.58, 18)

addIcon(GUIRefs.ConfirmBox, "alert-triangle", 18, WHITE, UDim2.fromOffset(16, 16))

make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(42, 14),
	Size = UDim2.new(1, -56, 0, 22),
	Text = "Close HANX HUB?",
	TextColor3 = WHITE,
	TextSize = fsz(13.5),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 42,
}, GUIRefs.ConfirmBox)

make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 42),
	Size = UDim2.new(1, -32, 0, 38),
	Text = "All active features and GUI will be unloaded.",
	TextColor3 = Theme.Muted,
	TextSize = fsz(10.5),
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextWrapped = true,
	ZIndex = 42,
}, GUIRefs.ConfirmBox)

GUIRefs.YesCloseBtn = make("TextButton", {
	AutoButtonColor = false,
	BackgroundColor3 = Theme.Accent,
	Position = UDim2.fromOffset(16, 94),
	Size = UDim2.new(0.5, -22, 0, 34),
	Text = "Yes, Close",
	TextColor3 = WHITE,
	TextSize = fsz(11),
	Font = Enum.Font.GothamBold,
	ZIndex = 42,
}, GUIRefs.ConfirmBox)
corner(GUIRefs.YesCloseBtn, 10)
stroke(GUIRefs.YesCloseBtn, WHITE, 1, 0.3)

GUIRefs.NoKeepBtn = make("TextButton", {
	AutoButtonColor = false,
	BackgroundColor3 = Theme.Control,
	Position = UDim2.new(0.5, 6, 0, 94),
	Size = UDim2.new(0.5, -22, 0, 34),
	Text = "No, Keep",
	TextColor3 = WHITE,
	TextSize = fsz(11),
	Font = Enum.Font.GothamBold,
	ZIndex = 42,
}, GUIRefs.ConfirmBox)
corner(GUIRefs.NoKeepBtn, 10)
stroke(GUIRefs.NoKeepBtn, Theme.Stroke, 1, 0.35)

trackConn(GUIRefs.Close.MouseButton1Click:Connect(function()
	if unloaded then return end
	GUIRefs.ConfirmBackdrop.Visible = true
end))

trackConn(GUIRefs.NoKeepBtn.MouseButton1Click:Connect(function()
	GUIRefs.ConfirmBackdrop.Visible = false
end))

trackConn(GUIRefs.YesCloseBtn.MouseButton1Click:Connect(function()
	if unloaded then return end
	unloaded = true
	GUIRefs.winDragging = false
	GUIRefs.floatDragging = false
	GUIRefs.ConfirmBackdrop.Visible = false
	clearAllEsp()
	if TrackerBillboard then pcall(function() TrackerBillboard:Destroy() end) end
	for _, fn in ipairs(TOFCleanupHooks) do pcall(fn) end
	for _, conn in ipairs(_VisualConnections) do pcall(function() conn:Disconnect() end) end
	table.clear(_VisualConnections)
	clearPlayerESP()
	clearGeneratorESP()
	clearAllBearTrapESP()
	for obj in pairs(HanxFullVisuals.ESPObjects) do removeESP(obj) end
	for model in pairs(HanxFullVisuals.WindowObjects) do removeWindowESP(model) end
	for _, conn in ipairs(Connections) do pcall(function() conn:Disconnect() end) end
	table.clear(Connections)
	if GUIRefs.ScreenGui then pcall(function() GUIRefs.ScreenGui:Destroy() end) end
end))

-- Ikon diunduh setelah GUI tampil, jadi layar tidak menunggu unduhan.
task.spawn(function()
	-- Pastikan GUI tetap tampil walau ada bagian inisialisasi yang error.
	if GUIRefs.ScreenGui and not GUIRefs.ScreenGui.Enabled then GUIRefs.ScreenGui.Enabled = true end
	if HanxSplashGui then pcall(function() HanxSplashGui:Destroy() end); HanxSplashGui = nil end
	task.wait(3) -- beri napas dulu: game selesai load sebelum unduh ikon
	loadLucideLibrary()
	refreshAllIcons()
end)

-- ============================================================================
-- -- INISIALISASI & LOOP REALTIME --
-- ============================================================================
lockRootInsideScreen()
lockFloatInsideScreen()
selectPage(GUIRefs.Pages[1])
-- GUI baru ditampilkan setelah halaman pertama siap, baru splash loading ditutup.
if GUIRefs.ScreenGui then GUIRefs.ScreenGui.Enabled = true end
if HanxSplashGui then pcall(function() HanxSplashGui:Destroy() end); HanxSplashGui = nil end

local autoLoadSlot
GUIRefs.autoLoadOn, autoLoadSlot = ConfigManager.ReadAutoLoadState()
if GUIRefs.autoLoadOn then
	-- Ditunda 2 detik supaya semua fitur tersimpan tidak dinyalakan bersamaan dengan load game.
	task.delay(2, function()
		if unloaded then return end
		local ok, msg = ConfigManager.LoadSlot(autoLoadSlot)
		if ok then
			State.StatusMsg = safeToString(msg, State.StatusMsg)
			task.defer(function()
				local t = SharedEnv.HanxLangTranslate
				if t and GUIRefs and GUIRefs.StatusToastLabel then
					pcall(function() GUIRefs.StatusToastLabel.Text = t(State.StatusMsg) end)
				end
			end)
		end
	end)
end

task.spawn(function()
	task.wait(2) -- GUI tampil dulu, baru cek VIP ke server
	if unloaded then return end
	runAutoActivate()
end)
tickVipState()

GUIRefs.lastStatsUpdate = 0
GUIRefs.frameCount = 0
GUIRefs.fpsAccumulator = 0
GUIRefs.currentFps = 60

trackConn(RunService.RenderStepped:Connect(function(dt)
	if unloaded or not isTokenValid() then return end
	GUIRefs.frameCount += 1
	GUIRefs.fpsAccumulator += dt
	if GUIRefs.fpsAccumulator >= 0.5 then
		GUIRefs.currentFps = math.clamp(math.floor((GUIRefs.frameCount / GUIRefs.fpsAccumulator) + 0.5), 1, 999)
		GUIRefs.frameCount = 0
		GUIRefs.fpsAccumulator = 0
		-- [SLOW MODE OTOMATIS] HP berat / script terobfuscate (LuaProtect, dll):
		-- FPS di bawah 24 -> loop berat diperlambat supaya tidak makin lag.
		if GUIRefs.currentFps > 0 and GUIRefs.currentFps < 24 then
			FeatureState.SlowMode = true
		elseif GUIRefs.currentFps >= 32 then
			FeatureState.SlowMode = false
		end
	end

	local now = os.clock()
	if GUIRefs.ProfileGlowGrads and (not GUIRefs.ScreenGui or GUIRefs.ScreenGui.Enabled) then
		-- warna cincin ganti real time, cahayanya muter mengelilingi kartu profil
		local hue = (now * 0.16) % 1
		local ringCol = Color3.fromHSV(hue, 0.55, 1)
		if GUIRefs.ProfileStroke then GUIRefs.ProfileStroke.Color = ringCol end
		if GUIRefs.ProfileGlowUpdate then GUIRefs.ProfileGlowUpdate(now, ringCol) end
	end
	if GUIRefs.ScreenGui == nil or GUIRefs.ScreenGui.Enabled then
		-- kilau teks HANX HUB jalan maju mundur
		local shine = math.sin(now * 1.9) * 0.55
		if GUIRefs.TitleGradient then GUIRefs.TitleGradient.Offset = Vector2.new(shine, 0) end
		if GUIRefs.HeroTitleGradient then GUIRefs.HeroTitleGradient.Offset = Vector2.new(shine, 0) end
	end
	if now - GUIRefs.lastStatsUpdate >= (FeatureState.SlowMode and 0.9 or 0.45) then
		GUIRefs.lastStatsUpdate = now
		GUIRefs.FpsLabel.Text = "FPS: " .. tostring(GUIRefs.currentFps)

		local pingMs = 0
		pcall(function()
			local netItem = Stats and Stats.Network and Stats.Network.ServerStatsItem and Stats.Network.ServerStatsItem["Data Ping"]
			if netItem and type(netItem.GetValue) == "function" then
				pingMs = math.max(0, math.floor(netItem:GetValue() + 0.5))
			end
		end)
		GUIRefs.PingLabel.Text = "PING: " .. tostring(pingMs) .. "ms"

		tickVipState()
	end
end))
