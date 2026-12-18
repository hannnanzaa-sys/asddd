-- HANX HUB v7.0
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
			sub.Text = "Loading / Memuat" .. string.rep(".", dots)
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
local MUTED_PURPLE = Color3.fromRGB(198, 186, 236)

local Theme = {
	Background    = Color3.fromRGB(6, 3, 14),
	Sidebar       = Color3.fromRGB(12, 6, 25),
	Panel         = Color3.fromRGB(14, 7, 29),
	Section       = Color3.fromRGB(20, 10, 42),
	Control       = Color3.fromRGB(29, 15, 60),
	Hover         = Color3.fromRGB(41, 22, 82),
	Stroke        = Color3.fromRGB(140, 92, 255),
	StrokeSoft    = Color3.fromRGB(64, 28, 130),
	Text          = WHITE,
	Muted         = MUTED_PURPLE,
	Accent        = Color3.fromRGB(118, 62, 235),
	AccentDeep    = Color3.fromRGB(78, 34, 172),
	AccentBright  = WHITE,
	Gold          = WHITE,
	GoldSoft      = Color3.fromRGB(96, 64, 16),
	FreeTag       = WHITE,
	FreePillBg    = Color3.fromRGB(14, 100, 88),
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
	Tracker            = false,
	AntiAFK            = false,
	AntiLag            = false,
	BoostFPS           = false,
	PingBooster        = false,
	Fullbright         = false,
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
	GenSkill           = false,
	GenSkillMode       = "Normal",
	GenSkillSpeed      = 1,
	FarmEnabled        = false,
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

	local function encColor(c)
		if typeof(c) ~= "Color3" then return nil end
		return { math.floor(c.R * 1000 + 0.5), math.floor(c.G * 1000 + 0.5), math.floor(c.B * 1000 + 0.5) }
	end
	local function decColor(t, fallback)
		if type(t) ~= "table" then return fallback end
		local r, g, b = tonumber(t[1]), tonumber(t[2]), tonumber(t[3])
		if not (r and g and b) then return fallback end
		return Color3.new(safeClamp(r, 0, 1000) / 1000, safeClamp(g, 0, 1000) / 1000, safeClamp(b, 0, 1000) / 1000)
	end

	local function collectSnapshot()
		local HV = SharedEnv.HanxFullVisuals
		return {
			PlayerESP          = FeatureState.PlayerESP == true,
			KillerOutline      = FeatureState.KillerOutline == true,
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
			FarmEnabled = FeatureState.FarmEnabled == true,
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
			-- Visuals (HanxFullVisuals) supaya save/load mencakup semua fitur visual.
			VisSurvivorEsp = (HV and HV.SurvivorEsp == true),
			VisKillerEsp = (HV and HV.KillerEsp == true),
			NameDist = (HV and HV.ShowNameDist == true),
			StatusHooks = (HV and HV.ShowStatusHooks == true),
			OutlineOnly = (HV and HV.OutlineOnly == true),
			PlayerMaxDist = (HV and tonumber(HV.PlayerMaxDist)) or 500,
			SurvivorColor = encColor(HV and HV.SurvivorColor),
			KillerColor = encColor(HV and HV.KillerColor),
			GenEsp = (HV and HV.GeneratorEsp == true),
			ShowGenProgress = (HV and HV.ShowGenProgress == true),
			GenColor = encColor(HV and HV.GenColor),
			PalletEsp = (HV and HV.Pallet == true),
			VaultEsp = (HV and HV.Vault == true),
			ScpEsp = (HV and HV.SCP == true),
			BearTrapEsp = (HV and HV.BearTrap == true),
			ObjDistance = (HV and tonumber(HV.Distance)) or 500,
			ObjTransparency = (HV and tonumber(HV.Transparency)) or 0.7,
			ColorPallet = encColor(HV and HV.Colors and HV.Colors.Pallet),
			ColorWindow = encColor(HV and HV.Colors and HV.Colors.Window),
			ColorScp = encColor(HV and HV.Colors and HV.Colors.SCP),
			ColorBearTrap = encColor(HV and HV.Colors and HV.Colors.BearTrap),
			AutoLoadEnabled = FeatureState.AutoLoadEnabled == true,
			AutoLoadSlotName = safeToString(FeatureState.AutoLoadSlotName, "default"),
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

	function ConfigManager.ListSavedSlots()
		local seen, list = {}, {}
		for k, v in pairs(SharedEnv.HanxHubV4_ConfigSlots) do
			if v ~= nil then
				local clean = sanitizeSlotName(k)
				if not seen[clean] then
					seen[clean] = true
					table.insert(list, clean)
				end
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
		table.sort(list)
		return list
	end

	function ConfigManager.HasSlot(slotName)
		return readSlotData(slotName) ~= nil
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
		FeatureState.FarmEnabled = vip and (data.FarmEnabled == true) or false

		-- Restore semua state HanxFullVisuals (ESP lanjutan, warna, jarak, transparansi).
		local HV = SharedEnv.HanxFullVisuals
		if type(HV) == "table" then
			HV.SurvivorEsp = (data.VisSurvivorEsp == true)
			HV.KillerEsp = vip and (data.VisKillerEsp == true) or false
			if data.NameDist ~= nil then HV.ShowNameDist = (data.NameDist == true) end
			if data.StatusHooks ~= nil then HV.ShowStatusHooks = (data.StatusHooks == true) end
			if data.OutlineOnly ~= nil then HV.OutlineOnly = (data.OutlineOnly == true) end
			HV.PlayerMaxDist = safeClamp(tonumber(data.PlayerMaxDist) or HV.PlayerMaxDist or 500, 50, 1000)
			HV.SurvivorColor = decColor(data.SurvivorColor, HV.SurvivorColor)
			HV.KillerColor = decColor(data.KillerColor, HV.KillerColor)
			HV.GeneratorEsp = (data.GenEsp == true)
			if data.ShowGenProgress ~= nil then HV.ShowGenProgress = (data.ShowGenProgress == true) end
			HV.GenColor = decColor(data.GenColor, HV.GenColor)
			HV.Pallet = (data.PalletEsp == true)
			HV.Vault = (data.VaultEsp == true)
			HV.SCP = (data.ScpEsp == true)
			HV.BearTrap = (data.BearTrapEsp == true)
			HV.Distance = safeClamp(tonumber(data.ObjDistance) or HV.Distance or 500, 50, 1000)
			HV.Transparency = safeClamp(tonumber(data.ObjTransparency) or HV.Transparency or 0.7, 0.1, 0.95)
			if type(HV.Colors) == "table" then
				HV.Colors.Pallet = decColor(data.ColorPallet, HV.Colors.Pallet)
				HV.Colors.Window = decColor(data.ColorWindow, HV.Colors.Window)
				HV.Colors.SCP = decColor(data.ColorScp, HV.Colors.SCP)
				HV.Colors.BearTrap = decColor(data.ColorBearTrap, HV.Colors.BearTrap)
			end
		end

		invokeCallback("Visuals / ESP", FeatureState.PlayerESP)
		invokeCallback("Visuals / KillerOutline", FeatureState.KillerOutline)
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
		invokeCallback("Survivor / FarmEnable", FeatureState.FarmEnabled)
		if FeatureState.TrapSkillMode == "Instant" then
			invokeCallback("Survivor / TrapInstant", true)
		else
			invokeCallback("Survivor / TrapInstant", false)
			invokeCallback("Survivor / TrapLegit", true)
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
		invokeCallback("Survivor / VaultModeFast", FeatureState.VaultMode == "Fast")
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
		if data.AutoLoadEnabled ~= nil then
			pcall(ConfigManager.SetAutoLoad, data.AutoLoadEnabled == true, safeToString(data.AutoLoadSlotName, FeatureState.ActiveSlotName or "default"))
		end
		if SharedEnv.HanxVisualEnsure then pcall(SharedEnv.HanxVisualEnsure) end
		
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

	function ConfigManager.RenameSlot(oldName, newName)
		local old = sanitizeSlotName(oldName)
		local new = sanitizeSlotName(newName)
		local data = readSlotData(old)
		if not data then
			return false, "Slot '" .. old .. "' not found"
		end
		if new == old then
			return true, "Slot name unchanged"
		end
		if readSlotData(new) then
			return false, "Slot '" .. new .. "' already exists"
		end
		SharedEnv.HanxHubV4_ConfigSlots[new] = data
		if hasFileIO() and ensureFolder() then
			pcall(function()
				writefile(slotFilePath(new), HttpService:JSONEncode(data))
			end)
			if type(delfile) == "function" then
				pcall(function()
					local p = slotFilePath(old)
					if isfile(p) then delfile(p) end
				end)
			end
		end
		SharedEnv.HanxHubV4_ConfigSlots[old] = nil
		if FeatureState.ActiveSlotName == old then
			FeatureState.ActiveSlotName = new
		end
		if FeatureState.AutoLoadSlotName == old then
			pcall(ConfigManager.SetAutoLoad, FeatureState.AutoLoadEnabled == true, new)
		end
		return true, "Renamed '" .. old .. "' to '" .. new .. "'"
	end

	function ConfigManager.DeleteSlot(slotName)
		local name = sanitizeSlotName(slotName)
		local data = readSlotData(name)
		if not data then
			return false, "Slot '" .. name .. "' not found"
		end
		SharedEnv.HanxHubV4_ConfigSlots[name] = nil
		if hasFileIO() and ensureFolder() and type(delfile) == "function" then
			pcall(function()
				local p = slotFilePath(name)
				if isfile(p) then delfile(p) end
			end)
		end
		if FeatureState.ActiveSlotName == name then
			FeatureState.ActiveSlotName = "default"
		end
		if FeatureState.AutoLoadSlotName == name then
			local fallback = "default"
			local hasDefault = (ConfigManager.HasSlot and ConfigManager.HasSlot(fallback)) == true
			pcall(ConfigManager.SetAutoLoad, hasDefault and (FeatureState.AutoLoadEnabled == true) or false, fallback)
		end
		return true, "Deleted slot '" .. name .. "'"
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
-- [GUI SIZE] Ukuran dasar lebar 900x520 (landscape, tidak terlalu lebar). Zoom hanya mengubah UIScale.
GUIRefs.baseWidth, GUIRefs.baseHeight = 900, 520
GUIRefs.screenMargin = 10
GUIRefs.floatTopSafeMargin = 62
GUIRefs.zoom = 1
GUIRefs.zoomMin, GUIRefs.zoomMax = 0.5, 1.35
GUIRefs.compactMode = false
GUIRefs.headerCompact = false
GUIRefs.currentFps = 60
GUIRefs.currentPingMs = 0

local function computeSafeScale(vp)
	local isCompact = math.min(vp.X, vp.Y) <= 560
	local maxCap = isCompact and 0.68 or 0.82
	local minFloor = 0.28
	local availW = math.max(240, vp.X - GUIRefs.screenMargin * 2)
	local availH = math.max(180, vp.Y - GUIRefs.screenMargin * 2)
	local mobileFactor = 1.0
	return safeClamp(math.min((availW / GUIRefs.baseWidth) * mobileFactor, (availH / GUIRefs.baseHeight) * mobileFactor, maxCap), minFloor, maxCap)
end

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
		GUIRefs.viewport = GUIRefs.camera.ViewportSize
		if type(GUIRefs.applyResponsiveLayout) == "function" then
			GUIRefs.applyResponsiveLayout()
		else
			GUIRefs.UIScale.Scale = computeSafeScale(GUIRefs.viewport)
			lockRootInsideScreen()
		end
		lockFloatInsideScreen()
	end))
end

GUIRefs.sidebarWidth = 150
GUIRefs.panelGap = 10
GUIRefs.panelRadius = 20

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
GUIRefs.Sidebar = Sidebar

GUIRefs.SidebarTop = make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 12),
	Size = UDim2.new(1, -24, 0, 46),
	ZIndex = 3,
}, Sidebar)

GUIRefs.SidebarLogo = createRoundedImage(GUIRefs.SidebarTop, UDim2.fromOffset(42, 42), UDim2.fromOffset(0, 2), 12, HANX_ASSETS.logo_id, Enum.ScaleType.Crop, 2)

GUIRefs.TitleLabel = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(50, 2),
	Size = UDim2.new(1, -50, 0, 18),
	Text = "HANX HUB",
	TextColor3 = WHITE,
	TextSize = fsz(18),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextWrapped = true,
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

GUIRefs.SidebarSubTitle = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(50, 21),
	Size = UDim2.new(1, -50, 0, 22),
	Text = "THANK YOU FOR USING HANX HUB",
	TextColor3 = Theme.Muted,
	TextSize = fsz(12),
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
GUIRefs.SearchIcon = addIcon(GUIRefs.SearchBox, "search", 12, WHITE, UDim2.fromOffset(8, 8.5))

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
	Size = UDim2.new(1, -24, 0, 78),
	BackgroundColor3 = Color3.fromRGB(40, 24, 92),
	BackgroundTransparency = 0.02,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 3,
}, Sidebar)
corner(GUIRefs.ProfileCard, 16)
GUIRefs.ProfileStroke = stroke(GUIRefs.ProfileCard, Color3.fromRGB(196, 166, 255), 1.4, 0.04)
do
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(106, 68, 214)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(52, 32, 126)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 16, 62)),
	})
	grad.Rotation = 135
	grad.Parent = GUIRefs.ProfileCard
	GUIRefs.ProfileGradient = grad
end
-- Animasi cincin putar dihapus supaya kartu profil ringan di HP.
GUIRefs.ProfileGlowGrads = nil
GUIRefs.ProfileGlowBars = nil
GUIRefs.ProfileGlowUpdate = nil
-- Garis aksen statis di bagian atas kartu profil
do
	local topSheen = make("Frame", {
		Name = "TopSheen",
		BackgroundColor3 = Color3.fromRGB(205, 180, 255),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -28, 0, 2),
		Position = UDim2.fromOffset(14, 0),
		ZIndex = 6,
	}, GUIRefs.ProfileCard)
	corner(topSheen, 99)
end

local ProfileAvatarHolder, AvatarImg = createRoundedImage(GUIRefs.ProfileCard, UDim2.fromOffset(44, 44), UDim2.fromOffset(10, 12), 14, HANX_ASSETS.logo_id, Enum.ScaleType.Crop, 0)
GUIRefs.ProfileAvatarHolder = ProfileAvatarHolder
GUIRefs.ProfileAvatar = AvatarImg
do
	local hs = ProfileAvatarHolder:FindFirstChildOfClass("UIStroke")
	if hs then
		hs.Color = Color3.fromRGB(190, 160, 255)
		hs.Thickness = 1.8
		hs.Transparency = 0.02
	end
end
local ProfileOnlineDot = make("Frame", {
	Name = "OnlineDot",
	Size = UDim2.fromOffset(11, 11),
	Position = UDim2.fromOffset(45, 45),
	BackgroundColor3 = Color3.fromRGB(90, 240, 140),
	BorderSizePixel = 0,
	ZIndex = 5,
}, GUIRefs.ProfileCard)
corner(ProfileOnlineDot, 5)
stroke(ProfileOnlineDot, Color3.fromRGB(26, 18, 52), 1.6, 0)
GUIRefs.ProfileOnlineDot = ProfileOnlineDot
pcall(function()
	local image = Players:GetUserThumbnailAsync(
		LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100
	)
	if image then AvatarImg.Image = image end
end)

-- Samarkan username di kartu profil. Contoh: FTW_Npz -> ft***pz
GUIRefs.MaskUsername = function(raw)
	local name = safeToString(raw, "")
	if name == "" then return "user" end
	local n = #name
	local low = string.lower(name)
	if n <= 2 then
		return string.sub(low, 1, 1) .. "***"
	elseif n <= 4 then
		return string.sub(low, 1, 1) .. "***" .. string.sub(low, n, n)
	elseif n <= 7 then
		return string.sub(low, 1, 2) .. "***" .. string.sub(low, n - 1, n)
	end
	return string.sub(low, 1, 3) .. "***" .. string.sub(low, n - 2, n)
end

do
	-- Nama display disimpan ke file supaya tetap ada setelah rejoin.
	if type(isfile) == "function" and type(readfile) == "function" and type(isfolder) == "function" then
		pcall(function()
			if isfolder(VIP_FOLDER_NAME) then
				local path = VIP_FOLDER_NAME .. "/profile_" .. tostring(LocalPlayer.UserId) .. ".txt"
				if isfile(path) then
					local raw = readfile(path)
					if type(raw) == "string" then
						local clean = string.gsub(raw, "^%s*(.-)%s*$", "%1")
						if clean ~= "" then SharedEnv.HanxHubV4_ProfileName = string.sub(clean, 1, 24) end
					end
				end
			end
		end)
	end
end

GUIRefs.GetProfileName = function()
	local saved = SharedEnv.HanxHubV4_ProfileName
	if type(saved) == "string" and saved ~= "" then return saved end
	return tostring(LocalPlayer.DisplayName or LocalPlayer.Name)
end

GUIRefs.ProfileName = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(58, 8),
	Size = UDim2.new(1, -90, 0, 15),
	Text = GUIRefs.GetProfileName(),
	TextColor3 = WHITE,
	TextSize = fsz(12),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextWrapped = true,
}, GUIRefs.ProfileCard)

GUIRefs.ProfileHandle = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(58, 24),
	Size = UDim2.new(1, -90, 0, 14),
	Text = "@" .. GUIRefs.MaskUsername(LocalPlayer.Name) .. " [FREE]",
	TextColor3 = Color3.fromRGB(206, 196, 246),
	TextSize = fsz(9),
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, GUIRefs.ProfileCard)

GUIRefs.ProfileMetaBox = make("Frame", {
	Name = "ProfileMetaBox",
	Position = UDim2.fromOffset(10, 56),
	Size = UDim2.new(1, -20, 0, 22),
	BackgroundColor3 = Color3.fromRGB(22, 12, 52),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	ZIndex = 4,
}, GUIRefs.ProfileCard)
corner(GUIRefs.ProfileMetaBox, 8)
stroke(GUIRefs.ProfileMetaBox, Color3.fromRGB(186, 160, 255), 1, 0.55)

GUIRefs.ProfileMeta = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(8, 0),
	Size = UDim2.new(1, -16, 1, 0),
	Text = "Time: 00:00 | VIP: --:--",
	TextColor3 = WHITE,
	TextSize = fsz(9),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 5,
}, GUIRefs.ProfileMetaBox)

GUIRefs.ProfileActionBtn = make("TextButton", {
	AutoButtonColor = false,
	BackgroundColor3 = Theme.AccentDeep,
	BackgroundTransparency = 0.02,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 12),
	Size = UDim2.fromOffset(24, 24),
	Text = "",
	ZIndex = 5,
}, GUIRefs.ProfileCard)
corner(GUIRefs.ProfileActionBtn, 8)
GUIRefs.ProfileBtnStroke = stroke(GUIRefs.ProfileActionBtn, Color3.fromRGB(198, 178, 255), 1.1, 0.3)
addIcon(GUIRefs.ProfileActionBtn, "square-pen", 11, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
addHover(GUIRefs.ProfileActionBtn, Theme.AccentDeep, Theme.Accent, GUIRefs.ProfileBtnStroke, WHITE)

trackConn(GUIRefs.ProfileActionBtn.MouseButton1Click:Connect(function()
	if GUIRefs.ProfileNamePopup and GUIRefs.ProfileNamePopup.Parent then
		GUIRefs.ProfileNamePopup:Destroy()
		GUIRefs.ProfileNamePopup = nil
		return
	end

	local overlay = make("Frame", {
		Name = "ProfileNamePopup",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundColor3 = Color3.fromRGB(6, 3, 16),
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 60,
	}, GUIRefs.Root)
	GUIRefs.ProfileNamePopup = overlay

	local popup = make("Frame", {
		Name = "ProfileNameCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(340, 182),
		BackgroundColor3 = Color3.fromRGB(36, 21, 84),
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 61,
	}, overlay)
	corner(popup, 16)
	stroke(popup, Color3.fromRGB(186, 158, 255), 1.2, 0.12)

	local accentBar = make("Frame", {
		BackgroundColor3 = Color3.fromRGB(205, 180, 255),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -40, 0, 2),
		Position = UDim2.fromOffset(20, 0),
		ZIndex = 62,
	}, popup)
	corner(accentBar, 99)

	local popupTitle = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.new(1, -64, 0, 18),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "Display Name",
		TextColor3 = WHITE,
		TextSize = fsz(15),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		ZIndex = 62,
	}, popup)
	make("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 13 }, popupTitle)

	local popupSub = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 34),
		Size = UDim2.new(1, -36, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "Tampil di kartu profil. Username tetap disamarkan.",
		TextColor3 = Theme.Muted,
		TextSize = fsz(10),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		ZIndex = 62,
	}, popup)
	make("UITextSizeConstraint", { MaxTextSize = 10, MinTextSize = 8 }, popupSub)

	local closeBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.2,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(24, 24),
		Text = "",
		ZIndex = 63,
	}, popup)
	corner(closeBtn, 8)
	stroke(closeBtn, Theme.Stroke, 1, 0.35)
	addIcon(closeBtn, "x", 11, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

	local inputWrap = make("Frame", {
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(18, 62),
		Size = UDim2.new(1, -36, 0, 38),
		ZIndex = 62,
	}, popup)
	corner(inputWrap, 10)
	local inputStroke = stroke(inputWrap, Theme.Stroke, 1, 0.35)
	addIcon(inputWrap, "square-pen", 12, Color3.fromRGB(198, 186, 236), UDim2.fromOffset(11, 13))

	local box = make("TextBox", {
		Position = UDim2.fromOffset(31, 0),
		Size = UDim2.new(1, -42, 1, 0),
		BackgroundTransparency = 1,
		Text = GUIRefs.GetProfileName(),
		PlaceholderText = "Masukkan nama display...",
		PlaceholderColor3 = Theme.Muted,
		TextColor3 = WHITE,
		TextSize = fsz(13),
		Font = Enum.Font.GothamSemibold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		TextWrapped = false,
		TextScaled = false,
		ZIndex = 63,
	}, inputWrap)
	trackConn(box.Focused:Connect(function()
		inputStroke.Color = WHITE
		inputStroke.Transparency = 0.2
	end))
	trackConn(box.FocusLost:Connect(function()
		inputStroke.Color = Theme.Stroke
		inputStroke.Transparency = 0.35
	end))

	local hintLbl = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 106),
		Size = UDim2.new(0.45, 0, 0, 12),
		Text = "Maks. 24 karakter",
		TextColor3 = Theme.Muted,
		TextSize = fsz(9),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 62,
	}, popup)

	local function closePopup()
		if overlay and overlay.Parent then overlay:Destroy() end
		if GUIRefs.ProfileNamePopup == overlay then GUIRefs.ProfileNamePopup = nil end
	end

	local function saveName()
		local clean = string.gsub(safeToString(box.Text, ""), "^%s*(.-)%s*$", "%1")
		if clean == "" then clean = tostring(LocalPlayer.DisplayName or LocalPlayer.Name) end
		clean = string.sub(clean, 1, 24)
		SharedEnv.HanxHubV4_ProfileName = clean
		if GUIRefs.ProfileName then GUIRefs.ProfileName.Text = clean end
		pcall(function()
			if type(isfolder) == "function" and type(makefolder) == "function" and type(writefile) == "function" then
				if not isfolder(VIP_FOLDER_NAME) then makefolder(VIP_FOLDER_NAME) end
				writefile(VIP_FOLDER_NAME .. "/profile_" .. tostring(LocalPlayer.UserId) .. ".txt", clean)
			end
		end)
		closePopup()
		if type(GUIRefs.applyResponsiveLayout) == "function" then pcall(GUIRefs.applyResponsiveLayout) end
	end

	local saveBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Accent,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 126),
		Size = UDim2.fromOffset(96, 34),
		Text = "Save",
		TextColor3 = WHITE,
		TextSize = fsz(13),
		Font = Enum.Font.GothamBold,
		TextWrapped = true,
		TextScaled = false,
		ZIndex = 62,
	}, popup)
	corner(saveBtn, 10)
	stroke(saveBtn, Color3.fromRGB(198, 178, 255), 1, 0.4)
	addHover(saveBtn, Theme.Accent, Theme.Hover, nil, nil)

	local cancelBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.05,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -122, 0, 126),
		Size = UDim2.fromOffset(96, 34),
		Text = "Cancel",
		TextColor3 = WHITE,
		TextSize = fsz(13),
		Font = Enum.Font.GothamBold,
		TextWrapped = true,
		TextScaled = false,
		ZIndex = 62,
	}, popup)
	corner(cancelBtn, 10)
	stroke(cancelBtn, Theme.Stroke, 1, 0.35)
	addHover(cancelBtn, Theme.Control, Theme.Hover, nil, nil)

	trackConn(saveBtn.MouseButton1Click:Connect(saveName))
	trackConn(cancelBtn.MouseButton1Click:Connect(closePopup))
	trackConn(closeBtn.MouseButton1Click:Connect(closePopup))
	trackConn(box.FocusLost:Connect(function(enterPressed)
		if enterPressed then saveName() end
	end))
	if type(GUIRefs.applyTextPolicy) == "function" then pcall(GUIRefs.applyTextPolicy, popup) end
	if type(GUIRefs.applyResponsiveLayout) == "function" then pcall(GUIRefs.applyResponsiveLayout) end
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
	Position = UDim2.fromOffset(14, 10),
	Size = UDim2.new(1, -28, 0, 46),
	ZIndex = 3,
}, GUIRefs.Right)

GUIRefs.DragHeaderStrip = make("TextButton", {
	Name = "DragHeaderStrip",
	AutoButtonColor = false,
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, -264, 1, 0),
	Text = "",
	ZIndex = 2,
}, GUIRefs.PageHeader)

GUIRefs.PageTitle = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 1),
	Size = UDim2.new(1, -270, 0, 20),
	Text = "Home",
	TextColor3 = WHITE,
	TextSize = fsz(20),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
}, GUIRefs.PageHeader)

GUIRefs.PageSubTitle = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 22),
	Size = UDim2.new(1, -270, 0, 16),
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
	TextSize = fsz(14),
	Font = Enum.Font.GothamBold,
	ZIndex = 4,
}, GUIRefs.PageHeader)
corner(GUIRefs.LangBtn, 10)
GUIRefs.LangStroke = stroke(GUIRefs.LangBtn, Theme.Stroke, 1, 0.4)
addHover(GUIRefs.LangBtn, Theme.Control, Theme.Hover, GUIRefs.LangStroke, WHITE)

-- ===== TERJEMAHAN ID / EN =====
local LangState = { Code = "EN" }
do
	local saved = SharedEnv.HanxLangCode
	if type(saved) ~= "string" then
		pcall(function()
			if type(isfolder) == "function" and type(isfile) == "function" and type(readfile) == "function" and isfolder(VIP_FOLDER_NAME) then
				local path = VIP_FOLDER_NAME .. "/lang_" .. tostring(LocalPlayer.UserId) .. ".txt"
				if isfile(path) then saved = readfile(path) end
			end
		end)
	end
	LangState.Code = (string.upper(safeToString(saved, "EN")) == "ID") and "ID" or "EN"
end
local ID_DICT = {
	["Home"] = "Beranda", ["Visuals"] = "Visual", ["Misc"] = "Lainnya", ["Config"] = "Konfigurasi",
	["Script information, links & redeem key"] = "Info script, link & redeem key",
	["Player, killer & object ESP"] = "ESP player, killer & objek",
	["Combat & killer tracking tools"] = "Alat tempur & pelacak killer",
	["Save presets, multi load & auto load"] = "Simpan preset, multi load & auto load",
	["OBJECTS"] = "OBJEK", ["KILLER COMBAT"] = "TEMPUR KILLER", ["KILLER TRACKING"] = "PELACAK KILLER",
	["SKILL CHECK GENERATOR"] = "GENERATOR SKILL CHECK", ["SKILL CHECK TRAPS"] = "TRAP SKILL CHECK",
	["AUTO FARM (VIP)"] = "AUTO FARM (VIP)",
	["Auto Farm Gen"] = "Auto Farm Gen",
	["Auto repair generator • VIP"] = "Auto repair generator • VIP",
	["CONFIG PRESETS (SAVE & MULTI LOAD)"] = "PRESET CONFIG (SIMPAN & MULTI LOAD)",
	["AUTO LOAD & WINDOW"] = "AUTO LOAD & JENDELA",
	["SESSION & QUICK ACTIONS"] = "SESI & AKSI CEPAT", ["Status Fitur"] = "Status Fitur",
	["Highlight survivor"] = "Tandai survivor", ["Show name & distance tag"] = "Tampilkan nama & jarak",
	["Status + hook count"] = "Status + jumlah hook", ["Isi transparan, outline"] = "Isi transparan, outline",
	["Highlight generator"] = "Tandai generator", ["Highlight pallet"] = "Tandai pallet",
	["Highlight vault"] = "Tandai vault", ["Highlight SCP objects"] = "Tandai objek SCP",
	["Highlight bear trap"] = "Tandai bear trap",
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
	["Spear throw auto aim • bidik dasar"] = "Lempar tombak auto aim • bidik dasar",
	["Full: prediction • range • FOV • speed • drop"] = "Full: prediksi • jarak • FOV • kecepatan • drop",
	["Drop"] = "Drop", ["Target Marker"] = "Penanda Target", ["Target Line"] = "Garis Target", ["Lock Panel (Floating)"] = "Panel Lock (Floating)",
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
	["Delay Timing"] = "Waktu Delay",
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
	["Butcher Aim (Free)"] = "Butcher Aim (Gratis)",
	["Butcher Aim (VIP)"] = "Butcher Aim (VIP)",
	["Chain auto aim • basic"] = "Chain auto aim • dasar",
	["Spear auto aim • basic"] = "Spear auto aim • dasar",
	["Full: pred • range • speed • height"] = "Full: prediksi • jarak • speed • tinggi",
	["Full: pred • range • FOV • speed"] = "Full: prediksi • jarak • FOV • speed",
	["Detect parry • indicator • autoface"] = "Deteksi parry • indikator • autoface",
	["Max detect • glow • ring • smooth"] = "Deteksi max • glow • ring • smooth",
	["Track survivors on map"] = "Lacak survivor di map",
	["Parry detect • FREE"] = "Deteksi parry • FREE",
	["Max detect + glow • VIP"] = "Deteksi max + glow • VIP",
	["Pred • range • speed • aim"] = "Pred • jarak • speed • bidik",
	["Pred • range • FOV • speed"] = "Pred • jarak • FOV • speed",
	["Less lights, effects & trees"] = "Lampu, efek & pohon dikurangi",
	["Low graphics, FPS up"] = "Grafis low, FPS naik",
	["Stabilize ping, less lag"] = "Stabilkan ping, kurangi lag",
	["No fog & shadows"] = "Tanpa kabut & bayangan",
	["Free mouse • K key"] = "Mouse bebas • tombol K",
	["Shoulder camera DBD"] = "Kamera bahu DBD",
	["Skip map intro camera • VIP"] = "Lewati kamera awal map • VIP",
	["Max graphics & shadows"] = "Grafis & bayangan maksimal",
	["Glitch + floating button"] = "Glitch + tombol melayang",
	["Classic moonwalk • B key"] = "Moonwalk klasik • tombol B",
	["Double ring • anti fake"] = "Ring ganda • anti fake",
	["HIT!"] = "HIT!",
	["PARRYING!"] = "MENANGKIS!", ["PARRYING"] = "MENANGKIS",
	["Silent Aim Butcher (VIP)"] = "Silent Aim Butcher (VIP)",
	["Counter Parry (VIP)"] = "Counter Parry (VIP)",
	["ESP Generator"] = "ESP Generator", ["ESP Pallet"] = "ESP Pallet",
	["ESP Vault"] = "ESP Vault", ["ESP SCP"] = "ESP SCP", ["ESP Bear Trap"] = "ESP Bear Trap",
	["FOV"] = "FOV", ["Glow"] = "Glow", ["Boost FPS"] = "Boost FPS", ["Ping Booster"] = "Ping Booster",
	["HD Mode"] = "Mode HD", ["Auto Load Config"] = "Auto Load Config",
	["Moonwalk V2"] = "Moonwalk V2", ["Moonwalk V1"] = "Moonwalk V1",
	["TOF FOV Aim"] = "TOF FOV Aim", ["Aim FOV"] = "FOV Bidik",
	["Zig-Zag Dodge"] = "Zig-Zag Dodge", ["Fast Vault"] = "Fast Vault",
	["Mode Always Vault"] = "Mode Vault Always", ["Unlimited Vault"] = "Vault Unlimited",
	["Auto Generator"] = "Auto Generator",
	["Mode Normal"] = "Mode Normal", ["Mode Perfect"] = "Mode Perfect",
	["Mode Instant (VIP)"] = "Mode Instan (VIP)",
	["TOF VIP Omni-Aim"] = "TOF VIP Omni-Aim",
	["Camera Lock (Optional)"] = "Camera Lock (Opsional)",
	["Auto Trap Check"] = "Cek Trap Otomatis",
	["Legit • Instant • FREE"] = "Legit • Instan • FREE",
	["Mode Legit"] = "Mode Legit", ["Mode Instant"] = "Mode Instan",
	["Twist of Fate • Parry • Skill Check"] = "Twist of Fate • Parry • Skill Check",
	["REDEEM KEY"] = "REDEEM KEY",
	["LOCK SURVIVOR"] = "KUNCI SURVIVOR", ["LOCK"] = "KUNCI",
	["AUTO (Nearest)"] = "AUTO (Terdekat)",
	["Killer + realtime distance"] = "Killer + jarak real-time",
	["VIP • pick target"] = "VIP • pilih target",
	["Full: prediction • range • FOV • speed • drop"] = "Full: prediksi • jarak • FOV • kecepatan • drop",
	["Free View (All Directions)"] = "Free View (Semua Arah)",
	["Track survivor on map"] = "Lacak survivor di map",
	["Low HP Priority"] = "Prioritas HP Rendah", ["Aim Head"] = "Aim ke Kepala",
	["Remove lights, effects, textures & trees • FREE"] = "Hapus lampu, efek, tekstur & pohon • FREE",
	["Fullbright, no fog & shadows • FREE"] = "Terang penuh, tanpa kabut & bayangan • FREE",
	["Free mouse cursor • K key • FREE"] = "Kursor mouse bebas • tombol K • FREE",
	["DBD-style shoulder camera • FREE"] = "Kamera bahu ala DBD • FREE",
	["Skip Animation"] = "Skip Animasi",
	["Max graphics, textures & shadows • VIP"] = "Grafis, tekstur & bayangan maksimal • VIP",
	["Classic moonwalk (B key) • FREE"] = "Moonwalk klasik (tombol B) • FREE",
	["Distance"] = "Jarak", ["Side"] = "Samping", ["Height"] = "Tinggi",
	["Right Side"] = "Sisi Kanan", ["Lean"] = "Miring",
	["CLICK"] = "KLIK",

	-- Tambahan (v6.2) supaya semua label UI ikut diterjemahkan.
	["SURVIVOR"] = "SURVIVOR", ["KILLER"] = "KILLER", ["MOVEMENT"] = "GERAKAN",
	["PLAYER & TAG"] = "PLAYER & TAG",
	["SERVER SETTING"] = "SETTING SERVER", ["SERVER SETTING VIP"] = "SETTING SERVER VIP",
	["TWIST OF FATE (FREE)"] = "TWIST OF FATE (GRATIS)", ["TWIST OF FATE (VIP)"] = "TWIST OF FATE (VIP)",
	["FAST VAULT"] = "VAULT CEPAT",
	["Fast • Always • Unlimited"] = "Cepat • Selalu • Tanpa Batas",
	["Normal • Perfect • Instant"] = "Normal • Perfect • Instan",
	["Target killer di FOV • FREE"] = "Target killer di FOV • GRATIS",
	["Butcher Aim"] = "Butcher Aim", ["Counter Parry"] = "Counter Parry",
	["default / survivor / killer..."] = "default / survivor / killer...",
	["Label progress GEN#"] = "Label progress GEN#",
	["Omni 360° + presisi killer"] = "Omni 360° + presisi killer",
	["Time: "] = "Waktu: ", ["Tier: "] = "Tier: ", ["User ID: "] = "User ID: ",
	[" • Auto Load: "] = " • Auto Load: ",
	["ROLE: FREE"] = "ROLE: GRATIS",
	["Auto load slot"] = "Slot auto load", ["Status Fitur"] = "Status Fitur",
}

-- Kamus balik: literal Indonesia di kode -> English (buat mode EN)
local EN_DICT = {
	["Lacak survivor di map"] = "Track survivor on map",
	["Full: prediction • range • FOV • speed • drop • arc lewat penghalang"] = "Full: prediction • range • FOV • speed • drop",
	["Free View (Semua Arah)"] = "Free View (All Directions)",
	["Hapus lampu, efek, tekstur & pohon • FREE"] = "Remove lights, effects, textures & trees • FREE",
	["Terang penuh, tanpa kabut & bayangan • FREE"] = "Fullbright, no fog & shadows • FREE",
	["Kursor mouse bebas • tombol K • FREE"] = "Free mouse cursor • K key • FREE",
	["Kamera bahu ala DBD • FREE"] = "DBD-style shoulder camera • FREE",
	["Jarak"] = "Distance", ["Samping"] = "Side", ["Tinggi"] = "Height",
	["Sisi Kanan"] = "Right Side", ["Miring"] = "Lean",
	["Skip Animasi"] = "Skip Animation",
	["Grafis, tekstur & bayangan maksimal • VIP"] = "Max graphics, textures & shadows • VIP",
	["Moonwalk klasik (tombol B) • FREE"] = "Classic moonwalk (B key) • FREE",
	["Prioritas HP Rendah"] = "Low HP Priority",
	["Aim ke Kepala"] = "Aim Head",
	["VIP • pilih target"] = "VIP • pick target",
	["KLIK"] = "CLICK",
	["Killer + jarak real-time"] = "Killer + realtime distance",
	["Deteksi survivor parry + indicator + auto face"] = "Detect survivor parry + indicator + auto face",
	["Deteksi maximal + pulse glow + ring jarak + smooth face"] = "Max detect + pulse glow + range ring + smooth face",
	["Full: prediction • range • FOV • speed • drop"] = "Full: prediction • range • FOV • speed • drop",
	["Cincin ganda • anti fake • anti miss"] = "Dual ring • anti fake • anti miss",
	["Masukkan nama..."] = "Enter your name...",

	-- Tambahan (v6.2) untuk mode EN: literal Indonesia -> English.
	["Active slot: "] = "Active slot: ",
	["Auto load slot"] = "Auto load slot",
	["Cincin parry • FREE"] = "Parry ring • FREE",
	["Config Slot Name"] = "Config Slot Name",
	["Copy Link"] = "Copy Link",
	["Delay Timing"] = "Delay Timing",
	["GUI ke tengah layar"] = "Center GUI on screen",
	["Isi transparan, outline"] = "Transparent fill, outline",
	["Killer + realtime distance"] = "Killer + realtime distance",
	["Loading / Memuat"] = "Loading...",
	["Mode Always Vault"] = "Always Vault Mode",
	["Mode Fast (No Anim)"] = "Fast Mode (No Anim)",
	["Mode Instant"] = "Instant Mode",
	["Mode Instant (VIP)"] = "Instant Mode (VIP)",
	["Mode Legit"] = "Legit Mode",
	["Mode Normal"] = "Normal Mode",
	["Mode Perfect"] = "Perfect Mode",
	["Multi Load Slots (tap to load):"] = "Multi Load Slots (tap to load):",
	["Omni 360° + presisi killer"] = "Omni 360° + killer precision",
	["Target killer di FOV • FREE"] = "Target killer in FOV • FREE",
	["Status Fitur"] = "Feature Status",
	["Slot auto load"] = "Auto load slot",
	["Tampilkan Lingkaran FOV"] = "Show FOV Circle",
	["Tampilkan Laser Bidik"] = "Show Aim Laser",
	["Tampilkan Indikator"] = "Show Indicator",
	["Tampilkan Ring Jarak"] = "Show Range Ring",
	["Tampilkan Tombol Melayang V2"] = "Show Floating Button V2",
	["Tampilkan Tombol Melayang V1"] = "Show Floating Button V1",
	["Tampilkan Dual Ring VIP"] = "Show VIP Dual Ring",
	["Tampilkan Ring"] = "Show Ring",
	["Tampilkan Penanda Target"] = "Show Target Marker",
	["Auto Hadap"] = "Auto Face",
	["Jarak"] = "Distance", ["Kecepatan"] = "Speed",
	["Kamera DBD"] = "Camera DBD", ["Terang Penuh"] = "Fullbright",
	["Simpan Config"] = "Save Config", ["Muat Config"] = "Load Config",
	["Salin Link"] = "Copy Link", ["Salin User ID"] = "Copy User ID",
	["Reset Posisi"] = "Reset Position", ["Redeem Key VIP"] = "Redeem VIP Key",
	["Warna Survivor"] = "Survivor Color", ["Warna Killer"] = "Killer Color",
	["Nama & Jarak"] = "Name & Distance", ["Outline Saja"] = "Outline Only",
	["Jarak Maks Player"] = "Player Max Distance", ["Jarak Objek"] = "Object Distance",
	["Transparansi Isi"] = "Fill Transparency",
	["Waktu: "] = "Time: ", ["Tier: "] = "Tier: ", ["User ID: "] = "User ID: ",
}
local LangRoots = {}
SharedEnv.HanxLangCode = LangState.Code
GUIRefs.LangBtn.Text = LangState.Code
GUIRefs.LangBtn:SetAttribute("HanxBase", LangState.Code)
GUIRefs.LangBtn:SetAttribute("HanxShown", LangState.Code)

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
	s = string.gsub(s, "^Time: (.-) | VIP: (.*)$", "Waktu: %1 | VIP: %2")
	s = string.gsub(s, "^Tier: FREE", "Tier: GRATIS")
	return s
end
SharedEnv.HanxLangTranslate = langTranslate

local langApplyLabel
local function langTr(text)
	local base = tostring(text or "")
	-- Header section ditulis "-- JUDUL --" oleh sectionCard: terjemahkan bagian dalamnya saja.
	local pre, inner, post = string.match(base, "^(%-%- )(.+)( %-%-)$")
	if inner then return pre .. langTr(inner) .. post end
	if LangState.Code == "ID" then return langTranslate(base) end
	local e = EN_DICT[base]
	if e then return e end
	return base
end
SharedEnv.HanxTr = langTr

local function langSetText(inst, base)
	if not inst then return end
	base = tostring(base or "")
	inst:SetAttribute("HanxBase", base)
	local target = langTr(base)
	inst.Text = target
	inst:SetAttribute("HanxShown", target)
end
SharedEnv.HanxSetText = langSetText

local function langRegister(root)
	if not root then return end
	local ok = true
	for _, r in ipairs(LangRoots) do
		if r == root then ok = false break end
	end
	if ok then table.insert(LangRoots, root) end
	pcall(function()
		for _, d in ipairs(root:GetDescendants()) do
			pcall(langApplyLabel, d)
		end
		root.DescendantAdded:Connect(function(d)
			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
				task.defer(function() pcall(langApplyLabel, d) end)
			end
		end)
	end)
end
SharedEnv.HanxLangRegister = langRegister

langApplyLabel = function(inst)
	if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
	local base = inst:GetAttribute("HanxBase")
	local shown = inst:GetAttribute("HanxShown")
	if base == nil or inst.Text ~= shown then
		base = inst.Text
		inst:SetAttribute("HanxBase", base)
	end
	local target = langTr(base)
	if inst.Text ~= target then
		inst.Text = target
		inst:SetAttribute("HanxShown", target)
	end
end

local function langApplyAll()
	if GUIRefs.Root then
		for _, d in ipairs(GUIRefs.Root:GetDescendants()) do
			pcall(langApplyLabel, d)
		end
	end
	for _, root in ipairs(LangRoots) do
		if root and root.Parent then
			for _, d in ipairs(root:GetDescendants()) do
				pcall(langApplyLabel, d)
			end
		end
	end
end

SharedEnv.HanxLangApplyAll = langApplyAll

GUIRefs.LangBtn.MouseButton1Click:Connect(function()
	LangState.Code = (LangState.Code == "ID") and "EN" or "ID"
	SharedEnv.HanxLangCode = LangState.Code
	GUIRefs.LangBtn.Text = LangState.Code
	GUIRefs.LangBtn:SetAttribute("HanxBase", LangState.Code)
	GUIRefs.LangBtn:SetAttribute("HanxShown", LangState.Code)
	pcall(function()
		if type(isfolder) == "function" and type(makefolder) == "function" and type(writefile) == "function" then
			if not isfolder(VIP_FOLDER_NAME) then makefolder(VIP_FOLDER_NAME) end
			writefile(VIP_FOLDER_NAME .. "/lang_" .. tostring(LocalPlayer.UserId) .. ".txt", LangState.Code)
		end
	end)
	langApplyAll()
	-- Judul & subjudul halaman aktif ikut bahasa terpilih.
	for _, page in ipairs(GUIRefs.Pages or {}) do
		if page.Name == GUIRefs.activePageName then
			langSetText(GUIRefs.PageTitle, page.Name)
			langSetText(GUIRefs.PageSubTitle, page.Subtitle)
			break
		end
	end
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
	Position = UDim2.new(0, 14, 0, 60),
	Size = UDim2.new(1, -28, 0, 1),
	ZIndex = 3,
}, GUIRefs.Right)

GUIRefs.Columns = make("Frame", {
	Name = "Columns",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(14, 70),
	Size = UDim2.new(1, -28, 1, -114),
	ClipsDescendants = true,
	ZIndex = 3,
}, GUIRefs.Right)

listLayout(GUIRefs.Columns, Enum.FillDirection.Horizontal, 12)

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
		Size = UDim2.new(0.5, -5, 1, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Stroke,
	}, parent)
	pad(column, 2, 2, 2, 6)
	listLayout(column, Enum.FillDirection.Vertical, 10)
	return column
end

GUIRefs.LeftColumn = createColumn(GUIRefs.Columns, 1)
GUIRefs.RightColumn = createColumn(GUIRefs.Columns, 2)

-- FOOTER 3 PILL SEJAJAR
GUIRefs.FooterBar = make("Frame", {
	Name = "FooterBar",
	Position = UDim2.new(0, 14, 1, -36),
	Size = UDim2.new(1, -28, 0, 26),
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
GUIRefs.FpsIcon = addIcon(GUIRefs.FpsPill, "gauge", 12, WHITE, UDim2.fromOffset(10, 7))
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
GUIRefs.PingIcon = addIcon(GUIRefs.PingPill, "activity", 12, WHITE, UDim2.fromOffset(10, 7))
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
	TextSize = fsz(12),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextWrapped = true,
}, GUIRefs.RolePill)

-- ================= ZOOM BAR (+ / -) DI ATAS GUI =================
GUIRefs.ZoomBar = make("Frame", {
	Name = "ZoomBar",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 5),
	Size = UDim2.fromOffset(128, 26),
	BackgroundColor3 = Theme.Section,
	BackgroundTransparency = 0.18,
	BorderSizePixel = 0,
	ZIndex = 30,
}, GUIRefs.Right)
corner(GUIRefs.ZoomBar, 99)
GUIRefs.ZoomStroke = stroke(GUIRefs.ZoomBar, Theme.Stroke, 1, 0.35)

local function makeZoomBtn(name, text, anchorPoint, position, size)
	return make("TextButton", {
		Name = name,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		AnchorPoint = anchorPoint,
		Position = position,
		Size = size,
		Text = text,
		TextColor3 = WHITE,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextScaled = false,
		ZIndex = 31,
	}, GUIRefs.ZoomBar)
end

GUIRefs.ZoomMinus = makeZoomBtn("ZoomMinus", "−", Vector2.new(0, 0), UDim2.fromOffset(0, 0), UDim2.fromOffset(30, 26))
GUIRefs.ZoomPct = makeZoomBtn("ZoomPct", "100%", Vector2.new(0, 0), UDim2.fromOffset(30, 0), UDim2.new(1, -60, 1, 0))
GUIRefs.ZoomPct.TextSize = 13
GUIRefs.ZoomPlus = makeZoomBtn("ZoomPlus", "+", Vector2.new(1, 0), UDim2.new(1, 0, 0, 0), UDim2.fromOffset(30, 26))

-- ================= TEXT POLICY (TextScaled=false, Wrapped, Constraint) =================
GUIRefs.applyTextPolicy = function(root)
	if not root then return end
	local list = {}
	if root:IsA("TextLabel") or root:IsA("TextButton") or root:IsA("TextBox") then table.insert(list, root) end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then table.insert(list, d) end
	end
	for _, obj in ipairs(list) do
		pcall(function() obj.TextScaled = false end)
		pcall(function() obj.TextWrapped = true end)
		pcall(function() obj.TextTruncate = Enum.TextTruncate.None end)
		local isIconGlyph = iconJobOf and iconJobOf[obj] ~= nil
		local baseSize = tonumber(obj:GetAttribute("HanxBaseTextSize"))
		if not baseSize then
			baseSize = tonumber(obj.TextSize) or 14
			if (not isIconGlyph) and baseSize < 9 then baseSize = 9 end
			pcall(function() obj:SetAttribute("HanxBaseTextSize", baseSize) end)
		end
		local size = baseSize
		if not isIconGlyph then
			size = math.clamp(math.floor(baseSize * 0.82 + 0.5), 9, baseSize)
			pcall(function() obj.TextSize = size end)
		end
		local c = obj:FindFirstChildOfClass("UITextSizeConstraint")
		if not c then
			c = Instance.new("UITextSizeConstraint")
			c.Parent = obj
		end
		pcall(function()
			if isIconGlyph then
				c.MaxTextSize = math.clamp(math.floor(size + 0.5), 6, 22)
				c.MinTextSize = math.clamp(c.MaxTextSize - 2, 4, c.MaxTextSize)
			else
				c.MaxTextSize = math.clamp(math.floor(size + 0.5), 8, 24)
				c.MinTextSize = math.clamp(math.floor(size - 2 + 0.5), 7, c.MaxTextSize)
			end
		end)
	end
end

-- ================= RESPONSIVE LAYOUT ENGINE =================
local function getViewportSize()
	local cam = workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize) or GUIRefs.viewport
	if not vp or vp.X <= 0 or vp.Y <= 0 then vp = Vector2.new(1280, 720) end
	return vp
end

GUIRefs.formatRoleLabel = function(isVip, expiringSoon, remainingSec)
	local tr = SharedEnv.HanxLangTranslate or function(x) return x end
	if expiringSoon then
		if GUIRefs.compactFooter then
			return string.format("VIP %.1fs", math.max(0, remainingSec or 0))
		end
		return string.format("ROLE: VIP (%.1fs)", math.max(0, remainingSec or 0))
	end
	if GUIRefs.compactFooter then
		return tr(isVip and "VIP" or "FREE")
	end
	return tr("ROLE: " .. (isVip and "VIP" or "FREE"))
end

GUIRefs.syncFooterLabels = function()
	local fps = math.floor(tonumber(GUIRefs.currentFps) or 60)
	local ping = math.floor(tonumber(GUIRefs.currentPingMs) or 0)
	if GUIRefs.compactFooter then
		GUIRefs.FpsLabel.Text = tostring(fps) .. " FPS"
		GUIRefs.PingLabel.Text = tostring(ping) .. " ms"
	else
		GUIRefs.FpsLabel.Text = "FPS: " .. tostring(fps)
		GUIRefs.PingLabel.Text = "PING: " .. tostring(ping) .. "ms"
	end
end

GUIRefs.applyResponsiveLayout = function()
	if not GUIRefs.Root or not GUIRefs.Root.Parent then return end
	local vp = getViewportSize()
	GUIRefs.viewport = vp
	local z = safeClamp(tonumber(GUIRefs.zoom) or 1, GUIRefs.zoomMin, GUIRefs.zoomMax)
	GUIRefs.zoom = z
	local margin = GUIRefs.screenMargin
	local baseScale = computeSafeScale(vp)
	local maxAllowed = safeClamp(
		math.min(math.max(120, vp.X - margin * 2) / GUIRefs.baseWidth, math.max(120, vp.Y - margin * 2) / GUIRefs.baseHeight),
		0.2, 1.0
	)
	GUIRefs.UIScale.Scale = math.min(baseScale * z, maxAllowed)
	if not GUIRefs.isExpanded then
		if GUIRefs.Root.Size.X.Offset ~= GUIRefs.baseWidth or GUIRefs.Root.Size.Y.Offset ~= GUIRefs.baseHeight then
			GUIRefs.Root.Size = UDim2.fromOffset(GUIRefs.baseWidth, GUIRefs.baseHeight)
		end
		GUIRefs.Root.Position = UDim2.fromScale(0.5, 0.5)
	end
	GUIRefs.compactMode = false
	GUIRefs.headerCompact = false
	GUIRefs.compactFooter = false

	-- Zoom bar di atas GUI
	if GUIRefs.ZoomBar then
		GUIRefs.ZoomBar.Position = UDim2.new(0.5, 0, 0, 5)
		GUIRefs.ZoomBar.Size = UDim2.fromOffset(128, 26)
		if GUIRefs.ZoomPct then
			GUIRefs.ZoomPct.Text = tostring(math.floor(z * 100 + 0.5)) .. "%"
		end
	end

	-- Sidebar lebar 170, kartu profil dihitung supaya teks tidak terpotong
	local sbW, gap = 170, 10
	local sideW = GUIRefs.baseWidth
	local rightW = sideW - sbW - gap
	GUIRefs.sidebarWidth = sbW
	GUIRefs.panelGap = gap
	GUIRefs.Sidebar.Position = UDim2.fromOffset(0, 0)
	GUIRefs.Sidebar.Size = UDim2.new(0, sbW, 1, 0)
	GUIRefs.Right.Position = UDim2.fromOffset(sbW + gap, 0)
	GUIRefs.Right.Size = UDim2.new(1, -(sbW + gap), 1, 0)
	GUIRefs.SidebarTop.Position = UDim2.fromOffset(12, 12)
	GUIRefs.SidebarTop.Size = UDim2.new(1, -24, 0, 52)
	if GUIRefs.SidebarLogo then
		GUIRefs.SidebarLogo.Position = UDim2.fromOffset(0, 4)
		GUIRefs.SidebarLogo.Size = UDim2.fromOffset(34, 34)
	end
	GUIRefs.TitleLabel.Position = UDim2.fromOffset(40, 4)
	GUIRefs.TitleLabel.Size = UDim2.new(1, -40, 0, 22)
	GUIRefs.TitleLabel.TextSize = 15
	if GUIRefs.SidebarSubTitle then
		GUIRefs.SidebarSubTitle.Visible = true
		GUIRefs.SidebarSubTitle.Position = UDim2.fromOffset(40, 26)
		GUIRefs.SidebarSubTitle.Size = UDim2.new(1, -40, 0, 24)
		GUIRefs.SidebarSubTitle.TextSize = 9
	end
	GUIRefs.SearchBox.Position = UDim2.fromOffset(12, 68)
	GUIRefs.SearchBox.Size = UDim2.new(1, -24, 0, 32)
	if GUIRefs.SearchIcon then GUIRefs.SearchIcon.Position = UDim2.fromOffset(8, 8.5) end
	GUIRefs.SearchInput.Position = UDim2.fromOffset(28, 0)
	GUIRefs.SearchInput.Size = UDim2.new(1, -34, 1, 0)
	GUIRefs.SearchInput.TextSize = 10

	local function setFinalTextSize(obj, sz)
		if not obj then return end
		obj.TextSize = sz
		local c = obj:FindFirstChildOfClass("UITextSizeConstraint")
		if c then
			c.MaxTextSize = sz
			c.MinTextSize = math.max(6, sz - 2)
		end
	end

	-- Kartu profil modern: avatar 40 + nama + handle + chip meta
	local cardW = sbW - 24
	local nameX = 63
	local nameW = math.max(40, cardW - nameX - 31)
	local nameLines = math.max(1, math.ceil(#tostring(GUIRefs.ProfileName.Text or "") * 6.6 / nameW))
	local handleY = 11 + nameLines * 15 + 2
	local handleLines = math.max(1, math.ceil(#tostring(GUIRefs.ProfileHandle.Text or "") * 5.4 / nameW))
	local metaW = cardW - 20 - 16
	local metaLines = math.max(1, math.ceil(#tostring(GUIRefs.ProfileMeta.Text or "") * 5.6 / metaW))
	local metaBoxH = math.max(23, metaLines * 13 + 8)
	local metaY = math.max(64, handleY + handleLines * 12 + 5)
	local profileH = math.max(95, metaY + metaBoxH + 10)
	local profileBottom = 8
	GUIRefs.ProfileCard.Position = UDim2.new(0, 12, 1, -(profileH + profileBottom))
	GUIRefs.ProfileCard.Size = UDim2.new(1, -24, 0, profileH)
	if GUIRefs.ProfileAvatarHolder then
		GUIRefs.ProfileAvatarHolder.Position = UDim2.fromOffset(10, 12)
		GUIRefs.ProfileAvatarHolder.Size = UDim2.fromOffset(44, 44)
	end
	if GUIRefs.ProfileOnlineDot then
		GUIRefs.ProfileOnlineDot.Position = UDim2.fromOffset(45, 45)
		GUIRefs.ProfileOnlineDot.Size = UDim2.fromOffset(11, 11)
	end
	GUIRefs.ProfileActionBtn.AnchorPoint = Vector2.new(1, 0)
	GUIRefs.ProfileActionBtn.Position = UDim2.new(1, -10, 0, 12)
	GUIRefs.ProfileActionBtn.Size = UDim2.fromOffset(24, 24)
	GUIRefs.ProfileName.Position = UDim2.fromOffset(nameX, 11)
	GUIRefs.ProfileName.Size = UDim2.new(1, -(nameX + 31), 0, 0)
	GUIRefs.ProfileName.AutomaticSize = Enum.AutomaticSize.Y
	setFinalTextSize(GUIRefs.ProfileName, 13)
	GUIRefs.ProfileHandle.Visible = true
	GUIRefs.ProfileHandle.Position = UDim2.fromOffset(nameX, handleY)
	GUIRefs.ProfileHandle.Size = UDim2.new(1, -(nameX + 31), 0, 0)
	GUIRefs.ProfileHandle.AutomaticSize = Enum.AutomaticSize.Y
	setFinalTextSize(GUIRefs.ProfileHandle, 9)
	if GUIRefs.ProfileMetaBox then
		GUIRefs.ProfileMetaBox.Position = UDim2.fromOffset(10, metaY)
		GUIRefs.ProfileMetaBox.Size = UDim2.new(1, -20, 0, metaBoxH)
	end
	GUIRefs.ProfileMeta.Visible = true
	GUIRefs.ProfileMeta.Position = UDim2.fromOffset(8, 0)
	GUIRefs.ProfileMeta.Size = UDim2.new(1, -16, 1, 0)
	GUIRefs.ProfileMeta.AutomaticSize = Enum.AutomaticSize.None
	GUIRefs.ProfileMeta.TextYAlignment = Enum.TextYAlignment.Center
	setFinalTextSize(GUIRefs.ProfileMeta, 9)
	GUIRefs.NavScroll.Position = UDim2.fromOffset(12, 116)
	GUIRefs.NavScroll.Size = UDim2.new(1, -24, 1, -(116 + profileH + profileBottom + 6))

	-- Header & kolom lebar (landscape)
	local rPad = 10
	local headerY = 33
	local phW = rightW - rPad * 2
	local subText = tostring(GUIRefs.PageSubTitle.Text or "")
	local subW = math.max(80, phW - 270)
	local subLines = math.max(1, math.ceil((#subText * 6.2) / subW))
	local subH = math.max(14, subLines * 13)
	local headerH = math.max(40, 22 + subH + 1)
	local dividerY = headerY + headerH + 2
	local columnsY = dividerY + 4
	GUIRefs.PageHeader.Position = UDim2.fromOffset(rPad, headerY)
	GUIRefs.PageHeader.Size = UDim2.new(1, -rPad * 2, 0, headerH)
	GUIRefs.PageTitle.Position = UDim2.fromOffset(0, 0)
	GUIRefs.PageTitle.Size = UDim2.new(1, -270, 0, 18)
	setFinalTextSize(GUIRefs.PageTitle, 15)
	GUIRefs.PageSubTitle.Position = UDim2.fromOffset(0, 19)
	GUIRefs.PageSubTitle.Size = UDim2.new(1, -270, 0, 0)
	GUIRefs.PageSubTitle.AutomaticSize = Enum.AutomaticSize.Y
	setFinalTextSize(GUIRefs.PageSubTitle, 9)
	GUIRefs.DragHeaderStrip.Position = UDim2.fromOffset(0, 0)
	GUIRefs.DragHeaderStrip.Size = UDim2.new(1, -264, 1, 0)
	GUIRefs.Close.AnchorPoint = Vector2.new(1, 0.5)
	GUIRefs.Close.Position = UDim2.new(1, 0, 0.5, 0)
	GUIRefs.Close.Size = UDim2.fromOffset(30, 30)
	GUIRefs.Minimize.AnchorPoint = Vector2.new(1, 0.5)
	GUIRefs.Minimize.Position = UDim2.new(1, -36, 0.5, 0)
	GUIRefs.Minimize.Size = UDim2.fromOffset(30, 30)
	GUIRefs.ExpandBtn.AnchorPoint = Vector2.new(1, 0.5)
	GUIRefs.ExpandBtn.Position = UDim2.new(1, -72, 0.5, 0)
	GUIRefs.ExpandBtn.Size = UDim2.fromOffset(30, 30)
	GUIRefs.LangBtn.AnchorPoint = Vector2.new(1, 0.5)
	GUIRefs.LangBtn.Position = UDim2.new(1, -222, 0.5, 0)
	GUIRefs.LangBtn.Size = UDim2.fromOffset(42, 30)
	GUIRefs.LangBtn.TextSize = 11
	GUIRefs.VipBadge.AnchorPoint = Vector2.new(1, 0.5)
	GUIRefs.VipBadge.Position = UDim2.new(1, -112, 0.5, 0)
	GUIRefs.VipBadge.Size = UDim2.fromOffset(106, 30)
	GUIRefs.VipBadge.Visible = true
	GUIRefs.HeaderDivider.Position = UDim2.new(0, rPad, 0, dividerY)
	GUIRefs.HeaderDivider.Size = UDim2.new(1, -rPad * 2, 0, 1)
	GUIRefs.Columns.Position = UDim2.fromOffset(rPad, columnsY)
	GUIRefs.Columns.Size = UDim2.new(1, -rPad * 2, 1, -(columnsY + 38))

	-- Footer 3 pill seperti semula
	GUIRefs.FooterBar.Position = UDim2.new(0, rPad, 1, -32)
	GUIRefs.FooterBar.Size = UDim2.new(1, -rPad * 2, 0, 24)
	GUIRefs.FpsPill.Position = UDim2.new(0, 0, 0, 0)
	GUIRefs.FpsPill.Size = UDim2.new(0.24, -5, 1, 0)
	GUIRefs.PingPill.Position = UDim2.new(0.24, 2.5, 0, 0)
	GUIRefs.PingPill.Size = UDim2.new(0.32, -5, 1, 0)
	GUIRefs.RolePill.Position = UDim2.new(0.56, 2.5, 0, 0)
	GUIRefs.RolePill.Size = UDim2.new(0.44, -2.5, 1, 0)
	for _, ic in ipairs({ GUIRefs.FpsIcon, GUIRefs.PingIcon, GUIRefs.RolePillIcon }) do
		if ic then ic.Visible = true end
	end
	for _, lb in ipairs({ GUIRefs.FpsLabel, GUIRefs.PingLabel, GUIRefs.RoleLabel }) do
		lb.Position = UDim2.fromOffset(26, 0)
		lb.Size = UDim2.new(1, -30, 1, 0)
		lb.TextXAlignment = Enum.TextXAlignment.Left
		setFinalTextSize(lb, 9)
	end
	if GUIRefs.syncFooterLabels then GUIRefs.syncFooterLabels() end
	if GUIRefs.RoleLabel and GUIRefs.formatRoleLabel then
		local rem = State.ExpiresAt and (State.ExpiresAt - os.clock()) or nil
		GUIRefs.RoleLabel.Text = GUIRefs.formatRoleLabel(State.IsVip == true, State.ExpiringSoon == true, rem)
	end

	if type(GUIRefs.reflowColumns) == "function" then GUIRefs.reflowColumns(false) end
	GUIRefs.LeftColumn.Size = UDim2.new(0.5, -6, 1, 0)
	GUIRefs.RightColumn.Size = UDim2.new(0.5, -6, 1, 0)
	GUIRefs.RightColumn.Visible = true

	if GUIRefs.ConfirmBox then
		GUIRefs.ConfirmBox.Size = UDim2.fromOffset(340, 150)
	end
	if GUIRefs.ProfileNamePopup and GUIRefs.ProfileNamePopup.Parent then
		GUIRefs.ProfileNamePopup.Size = UDim2.fromOffset(320, 140)
	end
	lockRootInsideScreen()
end

local function changeZoom(delta)
	local z = safeClamp((GUIRefs.zoom or 1) + delta, GUIRefs.zoomMin, GUIRefs.zoomMax)
	GUIRefs.zoom = math.floor(z * 100 + 0.5) / 100
	if GUIRefs.isExpanded then
		GUIRefs.isExpanded = false
		if GUIRefs.savedPreExpandSize then GUIRefs.Root.Size = GUIRefs.savedPreExpandSize end
		if GUIRefs.savedPreExpandPos then GUIRefs.Root.Position = GUIRefs.savedPreExpandPos end
		GUIRefs.savedPreExpandSize = nil
		GUIRefs.savedPreExpandPos = nil
	end
	GUIRefs.applyResponsiveLayout()
end

GUIRefs.changeZoom = changeZoom
trackConn(GUIRefs.ZoomMinus.MouseButton1Click:Connect(function() changeZoom(-0.1) end))
trackConn(GUIRefs.ZoomPlus.MouseButton1Click:Connect(function() changeZoom(0.1) end))
trackConn(GUIRefs.ZoomPct.MouseButton1Click:Connect(function()
	GUIRefs.zoom = 1
	GUIRefs.applyResponsiveLayout()
end))

local DynamicVipHooks = {}
local PageSyncHooks = {}

local function refreshToggleVisuals()
	for _, fn in ipairs(PageSyncHooks) do
		pcall(fn)
	end
end
local animTick = 0
local lastVipHookState = nil
local lastVipHooksKey = nil
local lastVipExpRatio = nil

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
	local expQ = isVip and (math.floor(ratio * 100 + 0.5) / 100) or 0
	if lastVipExpRatio ~= expQ then
		lastVipExpRatio = expQ
		tween(GUIRefs.VipExpBar, { Size = UDim2.new(expQ, 0, 1, 0) }, 0.16)
	end

	GUIRefs.SidebarOutline.Color = Theme.Stroke
	GUIRefs.SidebarOutline.Transparency = 0.32
	GUIRefs.RightOutline.Color = Theme.Stroke
	GUIRefs.RightOutline.Transparency = 0.32
	GUIRefs.RolePillStroke.Color = Theme.Stroke
	GUIRefs.RolePillStroke.Transparency = 0.38

	local trTxt0 = SharedEnv.HanxLangTranslate or function(x) return x end
	if GUIRefs.formatRoleLabel then
		GUIRefs.RoleLabel.Text = GUIRefs.formatRoleLabel(isVip, expiringSoon, remainingSec)
	else
		GUIRefs.RoleLabel.Text = expiringSoon
			and string.format("ROLE: VIP (%.1fs)", math.max(0, remainingSec or 0))
			or trTxt0("ROLE: " .. State.RoleText)
	end
	GUIRefs.RoleLabel.TextColor3 = WHITE
	GUIRefs.RolePill.BackgroundColor3 = isVip and Theme.AccentDeep or Theme.Control

	GUIRefs.ProfileHandle.Text = "@" .. (GUIRefs.MaskUsername and GUIRefs.MaskUsername(LocalPlayer.Name) or tostring(LocalPlayer.Name)) .. " [" .. State.RoleText .. "]"

	local elapsedStr = formatDuration(os.clock() - (State.StartedAt or os.clock()))
	local vipStr = "--:--"
	if isVip and remainingSec and remainingSec > 0 then
		vipStr = formatDuration(remainingSec)
	elseif isVip then
		vipStr = "ALL"
	end
	GUIRefs.ProfileMeta.Text = trTxt0("Time: ") .. elapsedStr .. " | VIP: " .. vipStr
	GUIRefs.ProfileMeta.TextColor3 = WHITE

	-- [HEMAT] refresh visual semua row cuma saat status VIP / expiring berubah,
	-- atau saat hub kebuka dan timer expiring masih jalan. Dulu dipanggil tiap 0.45s
	-- untuk semua row (ratusan tween per detik) walau hub ketutup.
	local hubOpen = GUIRefs.Root ~= nil and GUIRefs.Root.Visible == true
	local hooksKey = tostring(isVip) .. "|" .. tostring(expiringSoon)
	local runHooks = (lastVipHooksKey ~= hooksKey) or (expiringSoon and hubOpen)
	lastVipHooksKey = hooksKey
	if runHooks then
		for _, fn in ipairs(DynamicVipHooks) do
			pcall(fn, isVip, expiringSoon, remainingSec, pulse)
		end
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
		BackgroundColor3 = Color3.fromRGB(24, 13, 52),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(parent),
	}, parent)
	corner(outer, 14)
	local pageCol = accent or Color3.fromRGB(190, 172, 255)
	stroke(outer, Color3.fromRGB(132, 96, 240), 1.1, 0.45)
	pad(outer, 8, 8, 8, 8)
	listLayout(outer, Enum.FillDirection.Vertical, 6)

	local header = make("Frame", {
		Name = "SectionHeader",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 0,
	}, outer)
	local bar = make("Frame", {
		Name = "AccentBar",
		BackgroundColor3 = pageCol,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(3, 10),
		Position = UDim2.fromOffset(1, 2),
	}, header)
	corner(bar, 2)

	local secTitle = make("TextLabel", {
		Name = "SectionTitle",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(9, 0),
		Size = UDim2.new(1, -9, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = string.upper(cleanTitle),
		TextColor3 = pageCol,
		TextSize = fsz(11),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
	}, header)
	make("UITextSizeConstraint", { MaxTextSize = 11, MinTextSize = 9 }, secTitle)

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

	-- Fitur langsung masuk ke grupnya (tanpa kartu judul kosong tambahan).

	local enabled = false

	local card = make("Frame", {
		Name = "Row_" .. string.gsub(titleText, "%W", ""),
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(parentSection),
	}, parentSection)
	corner(card, 12)
	local cStroke = stroke(card, vipRequired and Color3.fromRGB(255, 198, 96) or Color3.fromRGB(140, 104, 245), 1.1, 0.42)
	listLayout(card, Enum.FillDirection.Vertical, 0)

	local topRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, card)
	pad(topRow, 8, 8, 6, 6)
	local topLayout = listLayout(topRow, Enum.FillDirection.Horizontal, 6)
	topLayout.VerticalAlignment = Enum.VerticalAlignment.Center

	-- Baris info: badge ikon + deskripsi di kiri, tombol di kanan.
	local infoRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -100, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 0,
	}, topRow)
	local infoLayout = listLayout(infoRow, Enum.FillDirection.Horizontal, 7)
	infoLayout.VerticalAlignment = Enum.VerticalAlignment.Center

	local iconBadge = make("Frame", {
		BackgroundColor3 = vipRequired and Color3.fromRGB(110, 74, 22) or Color3.fromRGB(62, 40, 136),
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(26, 26),
		LayoutOrder = 0,
	}, infoRow)
	corner(iconBadge, 8)
	stroke(iconBadge, vipRequired and Color3.fromRGB(255, 205, 110) or Color3.fromRGB(170, 138, 255), 1.1, 0.35)
	addIcon(iconBadge, vipRequired and "crown" or iconName, 13, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

	local textBlock = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -33, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, infoRow)
	listLayout(textBlock, Enum.FillDirection.Vertical, 1)

	local rowTitle = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = titleText,
		TextColor3 = WHITE,
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 0,
	}, textBlock)
	make("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 11 }, rowTitle)

	local rowSub = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = subText,
		TextColor3 = Theme.Muted,
		TextSize = 12,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 1,
	}, textBlock)
	make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 10 }, rowSub)

	-- Baris kontrol di kanan: tombol setelan + pill FREE/VIP/ON.
	local controlsRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(100, 28),
		LayoutOrder = 1,
	}, topRow)

	local expandBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.2,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		Text = "",
	}, controlsRow)
	corner(expandBtn, 8)
	local expStroke = stroke(expandBtn, Color3.fromRGB(130, 100, 230), 1, 0.45)
	addIcon(expandBtn, "sliders-horizontal", 12, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	addHover(expandBtn, Theme.Section, Theme.Hover, expStroke, WHITE)

	local pillBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = vipRequired and Theme.GoldSoft or Theme.FreePillBg,
		BackgroundTransparency = 0.18,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(62, 28),
		Text = "",
	}, controlsRow)
	corner(pillBtn, 99)
			local pillStroke = stroke(pillBtn, vipRequired and Color3.fromRGB(255, 205, 110) or Color3.fromRGB(90, 230, 205), 1, 0.35)
	local pillGlow = stroke(pillBtn, Theme.Accent, 2, 1)

	local pillIcon = addIcon(pillBtn, vipRequired and "lock" or "sparkles", 11, WHITE, UDim2.fromOffset(6, 8.5))
	local pillLabel = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(19, 0),
		Size = UDim2.new(1, -21, 1, 0),
		Text = vipRequired and "VIP" or "FREE",
		TextColor3 = WHITE,
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextScaled = false,
	}, pillBtn)
	make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 9 }, pillLabel)

	local drawer = make("Frame", {
		Name = "SubDrawer",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		ClipsDescendants = true,
		LayoutOrder = 2,
	}, card)
	pad(drawer, 6, 6, 2, 6)
	listLayout(drawer, Enum.FillDirection.Vertical, 6)

	local powerRow = make("Frame", {
		Name = "PowerRow",
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.28,
		Size = UDim2.new(1, 0, 0, 40),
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
		TextSize = fsz(13),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
	}, powerRow)

	local powerBtn = make("TextButton", {
		Name = "OnOffButton",
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Off,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(56, 30),
		Text = "",
		TextColor3 = Theme.Muted,
		TextSize = 14,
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
			cStroke.Color = unlocked and Color3.fromRGB(255, 198, 96) or Theme.Stroke
			cStroke.Transparency = unlocked and 0.3 or 0.5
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
			pillLabel.Text = enabled and "ON" or ((SharedEnv.HanxTr or function(x) return x end)("FREE"))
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
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = idx,
			}, drawer)
			corner(subRow, 10)
			pad(subRow, 10, 10, 8, 8)
			stroke(subRow, Theme.Stroke, 1, 0.45)

			local subLbl = make("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -58, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = safeToString(ctrl.Label, "Option"),
				TextColor3 = WHITE,
				TextSize = fsz(13),
				Font = Enum.Font.GothamSemibold,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				TextScaled = false,
			}, subRow)
			make("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 11 }, subLbl)

			local st = (ctrl.GetState and ctrl.GetState()) or (ctrl.Default == true)
			local tBtn = make("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = st and Theme.Accent or Theme.Off,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(48, 24),
				Text = "",
			}, subRow)
			corner(tBtn, 99)
			local tGlow = stroke(tBtn, Theme.Accent, 1.5, st and 0.4 or 1)

			local knob = make("Frame", {
				BackgroundColor3 = WHITE,
				Position = st and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.fromOffset(18, 18),
			}, tBtn)
			corner(knob, 99)

			local function drawToggle()
				tween(tBtn, { BackgroundColor3 = st and Theme.Accent or Theme.Off }, 0.14)
				tween(knob, { Position = st and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, 0.14)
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
				BackgroundTransparency = 0.4,
				Size = UDim2.new(1, 0, 0, 52),
				LayoutOrder = idx,
			}, drawer)
			corner(sRow, 12)
			pad(sRow, 9, 9, 6, 4)
			stroke(sRow, Color3.fromRGB(120, 84, 220), 1, 0.55)

			local sLbl = make("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(0.62, -4, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = safeToString(ctrl.Label, "Slider"),
				TextColor3 = WHITE,
				TextSize = fsz(13),
				Font = Enum.Font.GothamSemibold,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				TextScaled = false,
			}, sRow)
			make("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 11 }, sLbl)

			local vLbl = make("TextLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0),
				Position = ctrl.StepButtons and UDim2.new(1, -68, 0, 0) or UDim2.new(1, 0, 0, 0),
				Size = ctrl.StepButtons and UDim2.new(0.5, 0, 0, 0) or UDim2.new(0.38, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = tostring(curV) .. safeToString(ctrl.Suffix, ""),
				TextColor3 = Color3.fromRGB(206, 190, 255),
				TextSize = fsz(13),
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextWrapped = true,
				TextScaled = false,
			}, sRow)

			local bar = make("TextButton", {
				AutoButtonColor = false,
				Text = "",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, 28),
				Size = UDim2.new(1, 0, 0, 18),
			}, sRow)
			local track = make("Frame", {
				BackgroundColor3 = Color3.fromRGB(18, 9, 38),
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.new(1, 0, 0, 6),
				ZIndex = 2,
			}, bar)
			corner(track, 99)

			local ratio = safeClamp((curV - minV) / (maxV - minV), 0, 1)
			local fill = make("Frame", {
				BackgroundColor3 = Color3.fromRGB(150, 110, 255),
				Size = UDim2.new(ratio, 0, 1, 0),
				BorderSizePixel = 0,
				ZIndex = 3,
			}, track)
			corner(fill, 99)
			local fillGrad = Instance.new("UIGradient")
			fillGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(92, 52, 214)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(198, 160, 255)),
			})
			fillGrad.Parent = fill
			local thumb = make("Frame", {
				BackgroundColor3 = WHITE,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(ratio, 0, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				ZIndex = 4,
			}, track)
			corner(thumb, 99)
			local thumbStroke = stroke(thumb, Color3.fromRGB(150, 110, 255), 2, 0.1)
			local function styleSlider(r)
				if r >= 0.995 then
					fillGrad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(214, 38, 58)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 118, 96)),
					})
					thumbStroke.Color = Color3.fromRGB(255, 96, 96)
					vLbl.TextColor3 = Color3.fromRGB(255, 130, 130)
				else
					fillGrad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(92, 52, 214)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(198, 160, 255)),
					})
					thumbStroke.Color = Color3.fromRGB(150, 110, 255)
					vLbl.TextColor3 = Color3.fromRGB(206, 190, 255)
				end
			end
			styleSlider(ratio)

			local dragging = false
			local function setCurVal(newVal)
				curV = safeClamp(newVal, minV, maxV)
				local r = safeClamp((curV - minV) / (maxV - minV), 0, 1)
				styleSlider(r)
				tween(fill, { Size = UDim2.new(r, 0, 1, 0) }, 0.08)
				tween(thumb, { Position = UDim2.new(r, 0, 0.5, 0) }, 0.08)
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
					styleSlider(r)
					tween(fill, { Size = UDim2.new(r, 0, 1, 0) }, 0.08)
				tween(thumb, { Position = UDim2.new(r, 0, 0.5, 0) }, 0.08)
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
						Position = UDim2.new(1, dx, 0, 0),
						Size = UDim2.fromOffset(30, 24),
					}, sRow)
					corner(b, 8)
					stroke(b, Theme.Stroke, 1, 0.35)
					trackConn(b.Activated:Connect(function()
						if not canUse() then pulseLockedCard(card, pillIcon); return end
						setCurVal(curV + delta)
					end))
					return b
				end
				mkStepBtn("-", -64, -step)
				mkStepBtn("+", -32, step)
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
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(parent),
	}, parent)
	corner(card, 16)
	local cStroke = stroke(card, Theme.Stroke, 1.05, 0.4)
	pad(card, 10, 10, 10, 10)
	listLayout(card, Enum.FillDirection.Vertical, 5)

	local titleRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 0,
	}, card)
	local titleIcon = addIcon(titleRow, iconName or "link", 14, WHITE, UDim2.fromOffset(0, 1))
	titleIcon.LayoutOrder = 0
	local titleLbl = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -20, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = safeToString(titleText, "LINK"),
		TextColor3 = WHITE,
		TextSize = fsz(14),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 1,
	}, titleRow)
	local titleLayout = listLayout(titleRow, Enum.FillDirection.Horizontal, 6)
	titleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	make("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 12 }, titleLbl)

	local linkLbl = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cleanLink,
		TextColor3 = Theme.Muted,
		TextSize = fsz(12),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 1,
	}, card)
	make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 10 }, linkLbl)

	local copyBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Accent,
		Size = UDim2.new(1, 0, 0, 32),
		Text = "Copy Link",
		TextColor3 = WHITE,
		TextSize = fsz(14),
		Font = Enum.Font.GothamBold,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 2,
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
	lastVipHooksKey = nil
	lastVipExpRatio = nil
	GUIRefs.LeftColumn.CanvasPosition = Vector2.new(0, 0)
	GUIRefs.RightColumn.CanvasPosition = Vector2.new(0, 0)
	for _, child in ipairs(GUIRefs.LeftColumn:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	for _, child in ipairs(GUIRefs.RightColumn:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
end

-- [GUI] buang kotak grup lama yang isinya sudah pindah ke kotak per fitur
local function removeEmptySections()
	for _, col in ipairs({ GUIRefs.LeftColumn, GUIRefs.RightColumn }) do
		for _, sec in ipairs(col:GetChildren()) do
			if sec:IsA("Frame") and string.sub(sec.Name, 1, 8) == "Section_" then
				local hasContent = false
				for _, ch in ipairs(sec:GetChildren()) do
					if ch:IsA("GuiObject") and ch.Name ~= "SectionTitle" then
						hasContent = true
						break
					end
				end
				if not hasContent then sec:Destroy() end
			end
		end
	end
end

-- [GUI RESPONSIVE] Di HP kecil semua konten pindah ke 1 kolom; di layar lebar kembali 2 kolom.
GUIRefs.reflowColumns = function(compact)
	local left, right = GUIRefs.LeftColumn, GUIRefs.RightColumn
	if not left or not right then return end
	if compact then
		local kids = {}
		for _, ch in ipairs(right:GetChildren()) do
			if ch:IsA("GuiObject") then table.insert(kids, ch) end
		end
		table.sort(kids, function(a, b) return (a.LayoutOrder or 0) < (b.LayoutOrder or 0) end)
		for _, ch in ipairs(kids) do
			ch:SetAttribute("HanxOrigCol", "R")
			ch.Parent = left
			ch.LayoutOrder = nextOrder(left)
		end
	else
		local kids = {}
		for _, ch in ipairs(left:GetChildren()) do
			if ch:IsA("GuiObject") and ch:GetAttribute("HanxOrigCol") == "R" then table.insert(kids, ch) end
		end
		table.sort(kids, function(a, b) return (a.LayoutOrder or 0) < (b.LayoutOrder or 0) end)
		for _, ch in ipairs(kids) do
			ch:SetAttribute("HanxOrigCol", nil)
			ch.Parent = right
		end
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
local camFreeCursorSavedMode = nil
local function hanxLocalIsKiller()
	local lp = LP
	local team = lp and lp.Team and string.lower(safeToString(lp.Team.Name, "")) or ""
	if team ~= "" and string.find(team, "killer", 1, true) then return true end
	local ch = lp and lp.Character
	if not ch then return false end
	if ch:FindFirstChild("Lookscriptkiller") ~= nil then return true end
	local role = ch:GetAttribute("Role") or ch:GetAttribute("role")
	if type(role) == "string" and string.lower(role) == "killer" then return true end
	if ch:GetAttribute("IsKiller") == true or ch:GetAttribute("Killer") == true then return true end
	if ch:GetAttribute("MorphedKiller") ~= nil then return true end
	return false
end

local function camFreeCursorApply()
	if not FeatureState.CamDBDFreeCursor then return end
	-- Jangan paksa saat tahan klik kanan (untuk putar kamera) agar tidak macet.
	if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
	if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then UserInputService.MouseBehavior = Enum.MouseBehavior.Default end
	if not UserInputService.MouseIconEnabled then UserInputService.MouseIconEnabled = true end
	-- [HANX FIX] Saat jadi Killer, game memaksa kamera first-person / mengunci mouse.
	-- Paksa mode kamera Classic selama Free Cursor aktif supaya kursor tetap bebas.
	local lp = LP
	if lp and hanxLocalIsKiller() then
		if camFreeCursorSavedMode == nil then camFreeCursorSavedMode = lp.CameraMode end
		if lp.CameraMode ~= Enum.CameraMode.Classic then
			pcall(function() lp.CameraMode = Enum.CameraMode.Classic end)
		end
	end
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
			if camFreeCursorSavedMode ~= nil then
				local m = camFreeCursorSavedMode
				camFreeCursorSavedMode = nil
				pcall(function() LP.CameraMode = m end)
			end
		end
	end)
end

-- [HANX FIX] Killer: game sering mengunci ulang mouse/kamera setelah RenderStepped.
-- Penjaga properti ini langsung membebaskan kursor lagi saat fitur aktif.
do
	local guard = false
	local function camFreeReapply()
		if guard or not FeatureState.CamDBDFreeCursor then return end
		guard = true
		pcall(camFreeCursorApply)
		guard = false
	end
	pcall(function() UserInputService:GetPropertyChangedSignal("MouseBehavior"):Connect(camFreeReapply) end)
	pcall(function() UserInputService:GetPropertyChangedSignal("MouseIconEnabled"):Connect(camFreeReapply) end)
	pcall(function() LP:GetPropertyChangedSignal("CameraMode"):Connect(camFreeReapply) end)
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
		pcall(camFreeCursorApply)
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
		if camFreeCursorSavedMode ~= nil then
			local m = camFreeCursorSavedMode
			camFreeCursorSavedMode = nil
			LP.CameraMode = m
		end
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

	local dbgSeen = {}
	local function dbgOnce(key, ...)
		if dbgSeen[key] then return end
		if #dbgSeen > 20 then return end
		dbgSeen[key] = true
		warn("[HANX BUTCHER]", ...)
	end
	local function argSig(args)
		local t = {}
		for i = 1, math.min(args.n or #args, 6) do
			local v = args[i]
			t[#t + 1] = typeof(v) == "table" and ("table{" .. tostring(v.Speed or v.Power or v.Charge or "") .. "}") or typeof(v)
		end
		return table.concat(t, ", ")
	end
	local function faceTarget(targetChar)
		local ok, err = pcall(function()
			local char = LP.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local aimP = targetChar and (getAimPart(targetChar) or targetChar:FindFirstChild("HumanoidRootPart"))
			if hrp and aimP then
				hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(aimP.Position.X, hrp.Position.Y, aimP.Position.Z))
			end
		end)
		return ok, err
	end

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

-- ===== AUTO FARM GEN (VIP) — AUTO REPAIR + SKILL CHECK INSTANT =====
-- Karakter dikunci di titik gen, jeda sebentar, lalu repair.
-- Tunggu sampai gen selesai (progress 100) baru pindah ke gen lain.
;(function()
	local Players = game:GetService("Players")
	local CollectionService = game:GetService("CollectionService")
	local RS = game:GetService("ReplicatedStorage")
	local LP = Players.LocalPlayer

	local old = SharedEnv.HanxFarm
	if old and old.Stop then pcall(old.Stop) end

	local Cfg = {
		Enabled = FeatureState.FarmEnabled == true and isVipUnlocked(),
	}
	SharedEnv.HanxFarm = Cfg

	local GEN_DONE = 100
	local SPARE_GENS = 1
	local SETTLE = 0.5
	local LOCK_DIST = 1.5
	local REPAIR_TICK = 0.1
	local RETRY = 0.8
	local MOVE_DELAY = 0.35
	local DISTANCE_WEIGHT = 0.05

	local alive = true
	local conns = {}
	local function keep(c)
		if c then conns[#conns + 1] = c end
		return c
	end

	-- ===== REMOTE =====
	local function findRemote(path)
		local root = RS:FindFirstChild("Remotes")
		local function walk(parent)
			local cur = parent
			for _, seg in ipairs(path) do
				if not cur then return nil end
				cur = cur:FindFirstChild(seg)
			end
			if cur and (cur:IsA("RemoteEvent") or cur:IsA("RemoteFunction")) then return cur end
			return nil
		end
		local r = root and walk(root)
		if r then return r end
		local ok, descs = pcall(function() return RS:GetDescendants() end)
		if not ok then return nil end
		local name = path[#path]
		local want = string.lower(path[1])
		local loose = nil
		for _, d in ipairs(descs) do
			if d.Name == name and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then
				local p, match = d.Parent, true
				for i = #path - 1, 1, -1 do
					if not p or p.Name ~= path[i] then match = false break end
					p = p.Parent
				end
				if match then return d end
				local fn = string.lower(safeToString(d:GetFullName(), ""))
				if string.find(fn, want, 1, true) then loose = d end
			end
		end
		if loose then return loose end
		for _, d in ipairs(descs) do
			if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
				local n = string.lower(safeToString(d.Name, ""))
				local fn = string.lower(safeToString(d:GetFullName(), ""))
				if string.find(n, "repair", 1, true) and string.find(fn, want, 1, true) then
					return d
				end
			end
		end
		return nil
	end

	local RepairRemote = nil
	local function refreshRemote()
		if not (RepairRemote and RepairRemote.Parent) then
			RepairRemote = findRemote({ "Generator", "RepairEvent" })
		end
	end
	refreshRemote()

	local function fireRemote(remote, a, b)
		if not remote then return false end
		local ok = pcall(function()
			if remote:IsA("RemoteFunction") then remote:InvokeServer(a, b)
			else remote:FireServer(a, b) end
		end)
		return ok
	end

	-- ===== PROMPT REPAIR =====
	local PromptCache = setmetatable({}, { __mode = "k" })

	local function findPrompt(point)
		if not point then return nil end
		local cached = PromptCache[point]
		if cached and cached.Parent then return cached end
		local gen = point:FindFirstAncestor("Generator")
		local best = nil
		local function consider(p)
			if not p or not p:IsA("ProximityPrompt") then return false end
			local txt = string.lower(safeToString(p.ActionText, ""))
			if string.find(txt, "repair", 1, true) then best = p return true end
			if not best then best = p end
			return false
		end
		for _, d in ipairs(point:GetDescendants()) do
			if consider(d) then break end
		end
		if not best and gen then
			for _, d in ipairs(gen:GetDescendants()) do
				if consider(d) then break end
			end
		end
		if not best then
			local ok, descs = pcall(function() return workspace:GetDescendants() end)
			if ok then
				local targetPos = point.Position
				for _, d in ipairs(descs) do
					if d:IsA("ProximityPrompt") then
						local txt = string.lower(safeToString(d.ActionText, ""))
						if string.find(txt, "repair", 1, true) then
							local pp = d.Parent
							if pp and pp:IsA("BasePart") and (pp.Position - targetPos).Magnitude <= 20 then
								best = d
								break
							end
						end
					end
				end
			end
		end
		if best then PromptCache[point] = best end
		return best
	end

	local function triggerPrompt(prompt)
		if not prompt or not prompt.Parent then return false end
		local ok = pcall(function()
			if prompt.Enabled == false then prompt.Enabled = true end
			prompt:InputHoldBegin()
		end)
		if not ok then return false end
		local hold = tonumber(prompt.HoldDuration) or 0
		task.delay(math.max(hold + 0.05, 0.05), function()
			if prompt and prompt.Parent then pcall(function() prompt:InputHoldEnd() end) end
		end)
		return true
	end

	-- ===== MAP =====
	local MapCache = { Map = nil, Gens = {}, Points = {}, Scanned = 0 }
	local function mapRoot() return workspace:FindFirstChild("Map") end

	local function refreshMapCache()
		local map = mapRoot()
		if not map then return end
		if MapCache.Map ~= map or os.clock() - MapCache.Scanned > 2 then
			MapCache.Map = map
			MapCache.Scanned = os.clock()
			MapCache.Gens = {}
			for _, inst in ipairs(map:GetDescendants()) do
				if inst.Name == "Generator" and inst:IsA("Model") then MapCache.Gens[#MapCache.Gens + 1] = inst end
			end
			MapCache.Points = {}
			for _, part in ipairs(CollectionService:GetTagged("GeneratorPoint")) do
				if part:IsA("BasePart") and part:IsDescendantOf(map) then
					local gen = part:FindFirstAncestor("Generator")
					if gen then
						local list = MapCache.Points[gen]
						if not list then list = {}; MapCache.Points[gen] = list end
						list[#list + 1] = part
					end
				end
			end
		end
	end

	local function generators()
		refreshMapCache()
		return MapCache.Gens
	end

	local function pointsOf(gen)
		refreshMapCache()
		return MapCache.Points[gen] or {}
	end

	local function genProgress(gen)
		return tonumber(gen:GetAttribute("RepairProgress")) or 0
	end

	local function gensLeft()
		local gens = generators()
		local done = 0
		for _, gen in ipairs(gens) do
			if genProgress(gen) >= GEN_DONE then done = done + 1 end
		end
		return math.max(#gens - SPARE_GENS - done, 0)
	end

	-- ===== PLAYER =====
	local function myRoot()
		local ch = LP.Character
		return ch and ch:FindFirstChild("HumanoidRootPart")
	end

	local function myRoleSurvivor()
		local ch = LP.Character
		if not ch then return false end
		local hum = ch:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return false end
		if LP.Team and string.lower(LP.Team.Name) == "killer" then return false end
		if ch:GetAttribute("Role") == "Killer" or ch:GetAttribute("IsKiller") == true then return false end
		return true
	end

	local function disabled(ch)
		if not ch then return true end
		return ch:GetAttribute("Knocked") == true
			or ch:GetAttribute("IsHooked") == true
			or ch:GetAttribute("IsCarried") == true
			or ch:GetAttribute("Trapped") == true
	end

	-- ===== KUNCI POSISI (anti balik + anti kedut) =====
	local collideSaved = {}
	local anchoredRoot = nil

	local function setNoclip(on)
		local ch = LP.Character
		if on then
			if not ch then return end
			for _, part in ipairs(ch:GetChildren()) do
				if part:IsA("BasePart") and part.CanCollide then
					collideSaved[part] = true
					part.CanCollide = false
				end
			end
		else
			for part in pairs(collideSaved) do
				if part.Parent then pcall(function() part.CanCollide = true end) end
			end
			table.clear(collideSaved)
		end
	end

	local function setAnchor(on)
		local hrp = myRoot()
		if on then
			if hrp and not hrp.Anchored then
				hrp.Anchored = true
				anchoredRoot = hrp
			end
		else
			if anchoredRoot and anchoredRoot.Parent then pcall(function() anchoredRoot.Anchored = false end) end
			anchoredRoot = nil
			if hrp and hrp.Anchored then pcall(function() hrp.Anchored = false end) end
		end
	end

	local function holdSpot(point)
		local gen = point:FindFirstAncestor("Generator")
		local look = gen and gen:GetPivot().Position or (point.Position + point.CFrame.LookVector)
		local spot = point.Position + Vector3.new(0, 3, 0)
		return CFrame.lookAt(spot, Vector3.new(look.X, spot.Y, look.Z)), spot
	end

	-- Taruh karakter persis di titik gen dan kunci. Tidak pakai cooldown,
	-- supaya kalau game menarik balik karakter, langsung dikembalikan.
	local function placeAt(cf)
		local hrp = myRoot()
		if not hrp then return end
		pcall(function()
			hrp.Anchored = false
			hrp.CFrame = cf
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.Anchored = true
		end)
		anchoredRoot = hrp
	end

	-- ===== JOB =====
	local Job = nil
	local NextMoveAt = 0

	local function genUsable(gen)
		if not gen or not gen.Parent then return false end
		return genProgress(gen) < GEN_DONE
	end

	local function pointOn(gen)
		for _, point in ipairs(pointsOf(gen)) do
			if not CollectionService:HasTag(point, "doing action") then
				return point
			end
		end
		return nil
	end

	local function pickGenPoint(pos)
		if gensLeft() <= 0 then return nil end
		local best, bestScore = nil, math.huge
		for _, candidate in ipairs(generators()) do
			if genUsable(candidate) then
				local spot = pointOn(candidate)
				if spot then
					local score = (GEN_DONE - genProgress(candidate)) + (spot.Position - pos).Magnitude * DISTANCE_WEIGHT
					if score < bestScore then best, bestScore = spot, score end
				end
			end
		end
		return best
	end

	local function startRepair(job)
		if job.Prompt and triggerPrompt(job.Prompt) then return true end
		if not RepairRemote then refreshRemote() end
		if RepairRemote then return fireRemote(RepairRemote, job.Target, true) end
		return false
	end

	local function stopRepair(job)
		if not job then return end
		local prompt = job.Prompt
		if prompt and prompt.Parent then pcall(function() prompt:InputHoldEnd() end) end
		fireRemote(RepairRemote, job.Target, false)
	end

	local function finish()
		local job = Job
		Job = nil
		stopRepair(job)
		NextMoveAt = os.clock() + MOVE_DELAY
		setAnchor(false)
	end

	local function runJob(job)
		local hrp = myRoot()
		if not hrp then return end
		local now = os.clock()
		local cf, spot = holdSpot(job.Target)
		local flat = Vector3.new(hrp.Position.X - spot.X, 0, hrp.Position.Z - spot.Z).Magnitude
		-- Kunci ulang tiap tick: kalau melenceng, langsung tarik balik.
		if flat > LOCK_DIST or math.abs(hrp.Position.Y - spot.Y) > 2.5 then
			placeAt(cf)
		elseif not hrp.Anchored then
			hrp.Anchored = true
			anchoredRoot = hrp
		end
		-- Jeda dulu setelah sampai, baru mulai repair.
		if not job.Started then
			if now - job.Since >= SETTLE then
				job.Started = true
				job.LastTry = now
				job.Prompt = findPrompt(job.Target)
				startRepair(job)
			end
			return
		end
		-- Kalau progress belum jalan, coba lagi (tetap di gen yang sama).
		if now - job.LastTry >= RETRY then
			job.LastTry = now
			if not (job.Prompt and job.Prompt.Parent) then job.Prompt = findPrompt(job.Target) end
			startRepair(job)
		end
	end

	local function active()
		return alive and not unloaded and Cfg.Enabled and isVipUnlocked()
	end

	local function step()
		if not active() then
			if Job then finish() end
			setAnchor(false)
			setNoclip(false)
			return
		end
		if not myRoleSurvivor() then
			if Job then finish() end
			setNoclip(false)
			return
		end
		local ch = LP.Character
		if disabled(ch) then
			if Job then finish() end
			setNoclip(false)
			return
		end
		setNoclip(true)
		local now = os.clock()
		local job = Job
		if job then
			local gen = job.Gen
			-- Baru selesai kalau gen sudah 100% atau hilang. Tidak pindah sebelum itu.
			if not gen or not gen.Parent or genProgress(gen) >= GEN_DONE or not job.Target or not job.Target.Parent then
				finish()
				job = nil
			end
		end
		if not job and now >= NextMoveAt then
			local root = myRoot()
			if root then
				local point = pickGenPoint(root.Position)
				if point then
					local gen = point:FindFirstAncestor("Generator")
					if gen then
						job = { Target = point, Gen = gen, Since = now, Started = false, LastTry = 0, Prompt = nil }
						Job = job
						local cf, spot = holdSpot(point)
						placeAt(cf)
					end
				end
			end
		end
		if job then runJob(job) end
	end

	keep(LP.CharacterAdded:Connect(function()
		anchoredRoot = nil
		table.clear(collideSaved)
		table.clear(PromptCache)
		Job = nil
	end))

	local lastStep, lastRemote = 0, 0
	task.spawn(function()
		while alive and not unloaded do
			local now = os.clock()
			if now - lastRemote >= 2 then
				lastRemote = now
				pcall(refreshRemote)
			end
			if now - lastStep >= REPAIR_TICK then
				lastStep = now
				pcall(step)
			end
			task.wait(0.03)
		end
		if Job then pcall(finish) end
		setAnchor(false)
		setNoclip(false)
	end)

	-- ===== CALLBACK MENU =====
	Callbacks["Survivor / FarmEnable"] = function(v)
		local on = (v == true) and isVipUnlocked()
		Cfg.Enabled = on
		FeatureState.FarmEnabled = on
		if on then
			-- Pakai skill check instant yang sudah ada di script.
			Cfg.PrevGenSkill = FeatureState.GenSkill == true
			Cfg.PrevGenMode = FeatureState.GenSkillMode or "Normal"
			if not Cfg.PrevGenSkill then invokeCallback("Survivor / GenSkill", true) end
			invokeCallback("Survivor / GenInstant", true)
		else
			if Job then pcall(finish) end
			setAnchor(false)
			setNoclip(false)
			if Cfg.PrevGenSkill == false then
				invokeCallback("Survivor / GenSkill", false)
			end
			if Cfg.PrevGenMode == "Perfect" then
				invokeCallback("Survivor / GenPerfect", true)
			elseif Cfg.PrevGenMode == "Normal" then
				invokeCallback("Survivor / GenNormal", true)
			end
			Cfg.PrevGenSkill, Cfg.PrevGenMode = nil, nil
		end
	end

	Cfg.Stop = function()
		alive = false
		if Job then pcall(finish) end
		setAnchor(false)
		setNoclip(false)
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		table.clear(conns)
		if SharedEnv.HanxFarm == Cfg then SharedEnv.HanxFarm = nil end
	end
	table.insert(TOFCleanupHooks, function()
		if SharedEnv.HanxFarm == Cfg then Cfg.Stop() end
	end)
end)()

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
	if type(GUIRefs.applyResponsiveLayout) == "function" then
		GUIRefs.applyResponsiveLayout()
	else
		GUIRefs.Root.Position = UDim2.fromScale(0.5, 0.5)
		lockRootInsideScreen()
	end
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
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, GUIRefs.LeftColumn)
	corner(heroCard, 16)
	stroke(heroCard, Theme.Stroke, 1.05, 0.4)
	pad(heroCard, 10, 10, 10, 10)

	createRoundedImage(heroCard, UDim2.fromOffset(50, 50), UDim2.fromOffset(0, 4), 13, HANX_ASSETS.logo_id, Enum.ScaleType.Crop, 2)

	local heroText = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(60, 0),
		Size = UDim2.new(1, -60, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, heroCard)
	listLayout(heroText, Enum.FillDirection.Vertical, 2)

	GUIRefs.HeroTitleLabel = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "HANX HUB",
		TextColor3 = WHITE,
		TextSize = fsz(18),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 0,
	}, heroText)
	make("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = 16 }, GUIRefs.HeroTitleLabel)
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

	local heroSub = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = State.IsVip and "THANK YOU FOR CHOOSING HANX HUB — ALL UNLOCKED" or "THANK YOU FOR USING HANX HUB — FREE + VIP TIERS",
		TextColor3 = WHITE,
		TextSize = fsz(12),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 1,
	}, heroText)
	make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 10 }, heroSub)

	local heroMeta = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "Engine: Hanx Hub v7.0\nPlace ID: " .. tostring(game.PlaceId),
		TextColor3 = Theme.Muted,
		TextSize = fsz(12),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 2,
	}, heroText)
	make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 10 }, heroMeta)

	addLinkCard(GUIRefs.LeftColumn, "YOUTUBE", "play-circle", HANX_ENDPOINTS.youtube, "Home / CopyYoutube")

	local quickCard = make("Frame", {
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.28,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, GUIRefs.LeftColumn)
	corner(quickCard, 16)
	stroke(quickCard, Theme.Stroke, 1.05, 0.4)
	pad(quickCard, 10, 10, 10, 10)
	listLayout(quickCard, Enum.FillDirection.Vertical, 5)

	local quickTitleRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 0,
	}, quickCard)
	local quickTitleIcon = addIcon(quickTitleRow, "sparkles", 14, WHITE, UDim2.fromOffset(0, 1))
	quickTitleIcon.LayoutOrder = 0
	local quickTitle = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -20, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "SESSION & QUICK ACTIONS",
		TextColor3 = WHITE,
		TextSize = fsz(14),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 1,
	}, quickTitleRow)
	local quickTitleLayout = listLayout(quickTitleRow, Enum.FillDirection.Horizontal, 6)
	quickTitleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	make("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 12 }, quickTitle)

	local sessionInfo = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "Tier: FREE • Auto Load: OFF\nUser ID: " .. tostring(LocalPlayer.UserId),
		TextColor3 = Theme.Muted,
		TextSize = fsz(12),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 1,
	}, quickCard)
	make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 10 }, sessionInfo)

	local copyIdBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Control,
		Size = UDim2.new(1, 0, 0, 34),
		Text = "Copy User ID",
		TextColor3 = WHITE,
		TextSize = fsz(14),
		Font = Enum.Font.GothamBold,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 2,
	}, quickCard)
	corner(copyIdBtn, 10)
	local copyIdStroke = stroke(copyIdBtn, Theme.Stroke, 1, 0.4)
	addHover(copyIdBtn, Theme.Control, Theme.Hover, copyIdStroke, WHITE)

	trackConn(copyIdBtn.MouseButton1Click:Connect(function()
		copyToClip(tostring(LocalPlayer.UserId))
		local htr = SharedEnv.HanxTr or function(x) return x end
		copyIdBtn.Text = htr("ID Copied")
		task.delay(1.2, function()
			if copyIdBtn and copyIdBtn.Parent then
				copyIdBtn.Text = htr("Copy User ID")
			end
		end)
	end))

	table.insert(DynamicVipHooks, function(isVip, _, remSec)
		if not sessionInfo or not sessionInfo.Parent then return end
		local autoStr = FeatureState.AutoLoadEnabled and ("ON (" .. safeToString(FeatureState.AutoLoadSlotName, "default") .. ")") or "OFF"
		local tierStr = isVip and ("VIP" .. ((remSec and remSec > 0) and (" • " .. formatDuration(remSec)) or "")) or "FREE"
		local trTxtH = SharedEnv.HanxTr or function(x) return x end
		sessionInfo.Text = trTxtH("Tier: ") .. trTxtH(tierStr) .. trTxtH(" • Auto Load: ") .. autoStr .. "\n" .. trTxtH("User ID: ") .. tostring(LocalPlayer.UserId)
	end)

	addLinkCard(GUIRefs.RightColumn, "DISCORD", "message-square", HANX_ENDPOINTS.discord, "Home / CopyDiscord")
	addLinkCard(GUIRefs.RightColumn, "WEBSITE", "globe", HANX_ENDPOINTS.website, "Home / CopyWebsite")

	local redeemCard = make("Frame", {
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.28,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, GUIRefs.RightColumn)
	corner(redeemCard, 16)
	local redeemStroke = stroke(redeemCard, Theme.Stroke, 1.05, 0.4)
	pad(redeemCard, 10, 10, 10, 10)
	listLayout(redeemCard, Enum.FillDirection.Vertical, 5)

	local redeemTitleRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 0,
	}, redeemCard)
	local redeemTitleIcon = addIcon(redeemTitleRow, "key-round", 14, WHITE, UDim2.fromOffset(0, 1))
	redeemTitleIcon.LayoutOrder = 0
	local redeemTitle = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -20, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "REDEEM KEY",
		TextColor3 = WHITE,
		TextSize = fsz(14),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 1,
	}, redeemTitleRow)
	local redeemTitleLayout = listLayout(redeemTitleRow, Enum.FillDirection.Horizontal, 6)
	redeemTitleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	make("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 12 }, redeemTitle)

	local keyInput = make("TextBox", {
		ClearTextOnFocus = false,
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.25,
		Size = UDim2.new(1, 0, 0, 32),
		PlaceholderText = "HANX-XXXX-XXXX",
		PlaceholderColor3 = Theme.Muted,
		Text = State.Key,
		TextColor3 = WHITE,
		TextSize = fsz(14),
		Font = Enum.Font.GothamBold,
		TextEditable = not State.RedeemLocked,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 1,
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
		Size = UDim2.new(1, 0, 0, 40),
		Text = (SharedEnv.HanxLangTranslate or function(x) return x end)(State.RedeemLocked and "LOCKED • REDEEMED" or "Redeem VIP Key"),
		TextColor3 = WHITE,
		TextSize = fsz(14),
		Font = Enum.Font.GothamBold,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 2,
	}, redeemCard)
	corner(redeemBtn, 10)

	local statusSub = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = State.StatusMsg,
		TextColor3 = Theme.Muted,
		TextSize = fsz(12),
		Font = Enum.Font.GothamSemibold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 3,
	}, redeemCard)
	make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 10 }, statusSub)

	local isBusy = false
	local function syncHomeVip(isVip, expiringSoon, remSec, pulse)
		if not redeemCard or not redeemCard.Parent then return end
		keyInput.TextEditable = (not State.RedeemLocked) and (not isBusy)
		if expiringSoon then
			local secLabel = string.format("%.1fs", math.max(0, remSec or 0))
			redeemStroke.Color = WHITE
			redeemBtn.BackgroundColor3 = pulse and Theme.Accent or Theme.AccentDeep
			redeemBtn.TextColor3 = WHITE
			redeemBtn.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)("LOCKED • EXP " .. secLabel)
			statusSub.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)("EXPIRING IN " .. secLabel)
			statusSub.TextColor3 = WHITE
		elseif isVip then
			redeemStroke.Color = WHITE
			tween(redeemBtn, { BackgroundColor3 = Theme.AccentDeep }, 0.2)
			redeemBtn.TextColor3 = WHITE
			redeemBtn.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)("LOCKED • SAVED VIP")
			statusSub.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)((remSec and remSec > 0) and ("VIP SAVED • EXP: " .. formatDuration(remSec)) or State.StatusMsg)
			statusSub.TextColor3 = WHITE
		elseif not isBusy then
			redeemStroke.Color = Theme.Stroke
			tween(redeemBtn, { BackgroundColor3 = Theme.Accent }, 0.2)
			redeemBtn.TextColor3 = WHITE
			redeemBtn.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)("Redeem VIP Key")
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
		redeemBtn.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)("Verifying...")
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
				redeemBtn.Text = (SharedEnv.HanxLangTranslate or function(x) return x end)("Redeem VIP Key")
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
SharedEnv.HanxFullVisuals = HanxFullVisuals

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
	-- [GUI] kotak + judul sendiri
	if parentContainer.Parent then
		parentContainer = sectionCard(parentContainer.Parent, safeToString(opts and opts.Title, "Box Color"))
	end
	local initCol = opts.Default or Color3.fromRGB(255, 255, 255)
	local hInit, sInit, vInit = Color3.toHSV(initCol)
	local hue = hInit or 0
	local sat = sInit or 1
	local val = safeClamp(vInit or 1, 0.08, 1)

	local expanded = false
	local collapsedHeight = 62
	local expandedHeight = 172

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
		Position = UDim2.fromOffset(9, 10),
		BackgroundColor3 = buildColor(),
		BorderSizePixel = 0,
		ZIndex = 13,
	}, headerBtn)
	corner(swatch, 5)
	stroke(swatch, Color3.new(1, 1, 1), 1, 0.25)

	local colTitle = make("TextLabel", {
		Size = UDim2.new(1, -64, 0, 0),
		Position = UDim2.fromOffset(31, 5),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = safeToString(opts.Title, "Box Color"),
		TextColor3 = textCol,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(13),
		ZIndex = 13,
	}, headerBtn)
	make("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 11 }, colTitle)

	local hexLbl = make("TextLabel", {
		Size = UDim2.new(1, -64, 0, 0),
		Position = UDim2.fromOffset(31, 38),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = formatHex(buildColor()),
		TextColor3 = mutedCol,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(12),
		ZIndex = 13,
	}, headerBtn)

	local arrowLbl = make("TextLabel", {
		Size = UDim2.fromOffset(16, 18),
		Position = UDim2.new(1, -20, 0, 22),
		BackgroundTransparency = 1,
		Text = "▾",
		TextColor3 = textCol,
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(14),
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
	local accentCol = Color3.fromRGB(206, 190, 255)

	local card = make("Frame", {
		Size = UDim2.new(1, 0, 0, 54),
		BackgroundColor3 = ctrlBg,
		BackgroundTransparency = 0.42,
		Visible = true,
		ZIndex = 10,
	}, parentContainer)
	corner(card, 12)
	stroke(card, Color3.fromRGB(120, 84, 220), 1, 0.55)

	local slTitle = make("TextLabel", {
		Size = UDim2.new(0.64, -10, 0, 0),
		Position = UDim2.fromOffset(10, 5),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = safeToString(opts.Title, "Slider"),
		TextColor3 = textCol,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(13),
		ZIndex = 11,
	}, card)
	make("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 11 }, slTitle)

	local valLbl = make("TextLabel", {
		Size = UDim2.new(0.36, -10, 0, 0),
		Position = UDim2.new(0.64, 0, 0, 5),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = formatVal(curVal),
		TextColor3 = accentCol,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextWrapped = true,
		TextScaled = false,
		Font = Enum.Font.GothamBold,
		TextSize = fsz(13),
		ZIndex = 11,
	}, card)
	make("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 11 }, valLbl)

	local track = make("TextButton", {
		Size = UDim2.new(1, -20, 0, 18),
		Position = UDim2.fromOffset(10, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 11,
	}, card)
	local trackBg = make("Frame", {
		Size = UDim2.new(1, 0, 0, 6),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(22, 12, 44),
		BorderSizePixel = 0,
		ZIndex = 11,
	}, track)
	corner(trackBg, 99)

	local startRatio = safeClamp((curVal - minVal) / (maxVal - minVal), 0, 1)
	local fill = make("Frame", {
		Size = UDim2.new(startRatio, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(150, 110, 255),
		BorderSizePixel = 0,
		ZIndex = 12,
	}, trackBg)
	corner(fill, 99)
	local fillGrad = Instance.new("UIGradient")
	fillGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(92, 52, 214)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(198, 160, 255)),
	})
	fillGrad.Parent = fill
	local thumb = make("Frame", {
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(startRatio, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		ZIndex = 13,
	}, trackBg)
	corner(thumb, 99)
	local thumbStroke = stroke(thumb, Color3.fromRGB(150, 110, 255), 2, 0.1)
	local function styleSlider(r)
		if r >= 0.995 then
			fillGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(214, 38, 58)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 118, 96)),
			})
			thumbStroke.Color = Color3.fromRGB(255, 96, 96)
			valLbl.TextColor3 = Color3.fromRGB(255, 130, 130)
		else
			fillGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(92, 52, 214)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(198, 160, 255)),
			})
			thumbStroke.Color = Color3.fromRGB(150, 110, 255)
			valLbl.TextColor3 = Color3.fromRGB(206, 190, 255)
		end
	end
	styleSlider(startRatio)

	local dragging = false
	local function setFromPos(px)
		local w = math.max(track.AbsoluteSize.X, 1)
		local ratio = safeClamp((px - track.AbsolutePosition.X) / w, 0, 1)
		curVal = snapVal(minVal + ratio * (maxVal - minVal))
		local fillRatio = safeClamp((curVal - minVal) / (maxVal - minVal), 0, 1)
		styleSlider(fillRatio)
		fill.Size = UDim2.new(fillRatio, 0, 1, 0)
		thumb.Position = UDim2.new(fillRatio, 0, 0.5, 0)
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

SharedEnv.HanxVisualEnsure = function()
	pcall(ensureVisualRuntime)
	local hv = SharedEnv.HanxFullVisuals
	if type(hv) ~= "table" then return end
	if hv.Pallet or hv.SCP or hv.BearTrap then pcall(ensureObjectCache) end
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
		Subtitle = "Killer + realtime distance",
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
		Title = "Butcher Aim",
		Subtitle = "Chain auto aim • basic",
		Icon = "target",
		Key = "Killer / ButcherFree",
		Vip = false,
		SyncKey = "ButcherFreeEnabled",
		GetState = function() return FeatureState.ButcherFreeEnabled == true end,
	})

	-- Counter Parry FREE
	addFeatureRow(kLeft, {
		Title = "Counter Parry",
		Subtitle = "Parry detect • FREE",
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
		Subtitle = "Track survivors on map",
		Icon = "radar",
		Key = "Killer / Tracker",
		Vip = true,
		SyncKey = "Tracker",
		GetState = function() return FeatureState.Tracker end,
	})

	addFeatureRow(kRight, {
		Title = "Butcher Aim",
		Subtitle = "Pred • range • speed • aim",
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
			{ Type = "toggle", Label = "Low HP Priority", Key = "Killer / ButcherLowHp", Default = false,
			  GetState = function() return FeatureState.ButcherLowHp == true end },
			{ Type = "toggle", Label = "Aim Head", Key = "Killer / ButcherAimHead", Default = false,
			  GetState = function() return FeatureState.ButcherAimHead == true end },
		},
	})

	-- Counter Parry VIP
	addFeatureRow(kRight, {
		Title = "Counter Parry",
		Subtitle = "Max detect + glow • VIP",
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
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		LayoutOrder = nextOrder(parentSection),
	}, parentSection)
	corner(btn, 12)
	local bStroke = stroke(btn, Theme.Stroke, 1.1, 0.42)
	pad(btn, 8, 8, 6, 6)
	listLayout(btn, Enum.FillDirection.Vertical, 0)

	local actionRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, btn)
	local actionLayout = listLayout(actionRow, Enum.FillDirection.Horizontal, 7)
	actionLayout.VerticalAlignment = Enum.VerticalAlignment.Center

	local iconBadge = make("Frame", {
		BackgroundColor3 = Color3.fromRGB(62, 40, 136),
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(26, 26),
		LayoutOrder = 0,
	}, actionRow)
	corner(iconBadge, 8)
	stroke(iconBadge, Color3.fromRGB(170, 138, 255), 1.1, 0.35)
	addIcon(iconBadge, iconName, 13, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

	local actionText = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -98, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, actionRow)
	listLayout(actionText, Enum.FillDirection.Vertical, 1)

	local actionTitle = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = titleText,
		TextColor3 = WHITE,
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 0,
	}, actionText)
	make("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 11 }, actionTitle)

	local actionSub = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = subText,
		TextColor3 = Theme.Muted,
		TextSize = 12,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		LayoutOrder = 1,
	}, actionText)
	make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 10 }, actionSub)

	local actionPill = make("Frame", {
		BackgroundColor3 = Theme.AccentDeep,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(58, 26),
		LayoutOrder = 2,
	}, actionRow)
	corner(actionPill, 99)
	stroke(actionPill, Color3.fromRGB(170, 138, 255), 1, 0.4)

	local clickLbl = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "CLICK",
		TextColor3 = WHITE,
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextScaled = false,
	}, actionPill)
	make("UITextSizeConstraint", { MaxTextSize = 10, MinTextSize = 8 }, clickLbl)

	addHover(btn, Theme.Control, Theme.Hover, bStroke, WHITE)
	trackConn(btn.MouseButton1Click:Connect(function()
		pcall(onClick)
	end))
	return btn
end

local function buildMisc()
	-- Kiri: server & VIP. Kanan: performa & kamera. Dibagi rata supaya rapi.
	local mServer = sectionCard(GUIRefs.LeftColumn, "SERVER")
	addActionRow(mServer, "Fast Rejoin", "Masuk lagi ke server ini • FREE", "refresh-cw", function()
		Callbacks["Misc / Rejoin"](true)
	end)
	addActionRow(mServer, "Server Hop", "Pindah ke server lain • FREE", "shuffle", function()
		Callbacks["Misc / ServerHop"](true)
	end)
	addActionRow(mServer, "Server Low", "Pindah ke server paling sepi • FREE", "users", function()
		Callbacks["Misc / ServerLow"](true)
	end)
	addFeatureRow(mServer, {
		Title = "Anti AFK",
		Subtitle = "Anti kick idle • FREE",
		Icon = "clock",
		Key = "Misc / AntiAFK",
		Vip = false,
		SyncKey = "AntiAFK",
		GetState = function() return FeatureState.AntiAFK end,
	})

	local mPerf = sectionCard(GUIRefs.RightColumn, "PERFORMANCE")
	addFeatureRow(mPerf, {
		Title = "Anti Lag",
		Subtitle = "Less lights, effects & trees",
		Icon = "zap",
		Key = "Misc / AntiLag",
		Vip = false,
		SyncKey = "AntiLag",
		GetState = function() return FeatureState.AntiLag == true end,
	})
	addFeatureRow(mPerf, {
		Title = "Boost FPS",
		Subtitle = "Low graphics, FPS up",
		Icon = "gauge",
		Key = "Misc / BoostFPS",
		Vip = false,
		SyncKey = "BoostFPS",
		GetState = function() return FeatureState.BoostFPS == true end,
	})
	addFeatureRow(mPerf, {
		Title = "Ping Booster",
		Subtitle = "Stabilize ping, less lag",
		Icon = "activity",
		Key = "Misc / PingBooster",
		Vip = false,
		SyncKey = "PingBooster",
		GetState = function() return FeatureState.PingBooster == true end,
	})
	addFeatureRow(mPerf, {
		Title = "Fullbright",
		Subtitle = "No fog & shadows",
		Icon = "sun",
		Key = "Misc / Fullbright",
		Vip = false,
		SyncKey = "Fullbright",
		GetState = function() return FeatureState.Fullbright == true end,
	})

	local mCam = sectionCard(GUIRefs.RightColumn, "CAMERA & CONTROLS")
	addFeatureRow(mCam, {
		Title = "Free Cursor",
		Subtitle = "Free mouse • K key",
		Icon = "mouse-pointer",
		Key = "Misc / CamDBDFreeCursor",
		Vip = false,
		SyncKey = "CamDBDFreeCursor",
		GetState = function() return FeatureState.CamDBDFreeCursor == true end,
	})
	addFeatureRow(mCam, {
		Title = "Camera DBD",
		Subtitle = "Shoulder camera DBD",
		Icon = "camera",
		Key = "Misc / CamDBD",
		Vip = false,
		SyncKey = "CamDBD",
		GetState = function() return FeatureState.CamDBD == true end,
		Controls = {
			{ Type = "slider", Label = "Distance", Min = 4, Max = 20, Default = FeatureState.CamDBDZoom or 9, Suffix = "m", Key = "Misc / CamDBDZoom", GetState = function() return FeatureState.CamDBDZoom end },
			{ Type = "slider", Label = "Side", Min = 0, Max = 6, Default = FeatureState.CamDBDSideOffset or 2.6, Suffix = "m", Key = "Misc / CamDBDSideOffset", GetState = function() return FeatureState.CamDBDSideOffset end },
			{ Type = "slider", Label = "Height", Min = -2, Max = 4, Default = FeatureState.CamDBDHeight or 1.2, Suffix = "m", Key = "Misc / CamDBDHeight", GetState = function() return FeatureState.CamDBDHeight end },
			{ Type = "toggle", Label = "Right Side", Default = true, Key = "Misc / CamDBDSide", GetState = function() return FeatureState.CamDBDSide == 1 end },
			{ Type = "slider", Label = "Lean", Min = 0, Max = 1, Default = FeatureState.CamDBDLean or 0.35, Suffix = "", Key = "Misc / CamDBDLean", GetState = function() return FeatureState.CamDBDLean end },
		},
	})

	local mVip = sectionCard(GUIRefs.LeftColumn, "SERVER VIP")
	addFeatureRow(mVip, {
		Title = "Skip Animation",
		Subtitle = "Skip map intro camera • VIP",
		Icon = "fast-forward",
		Key = "Misc / SkipLoading",
		Vip = true,
		SyncKey = "SkipLoading",
		GetState = function() return FeatureState.SkipLoading == true end,
	})
	addFeatureRow(mVip, {
		Title = "HD Mode",
		Subtitle = "Max graphics & shadows",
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
	local tr = SharedEnv.HanxLangTranslate or function(x) return x end
	local cLeft = sectionCard(GUIRefs.LeftColumn, "CONFIG PRESETS")

	local presetCard = make("Frame", {
		BackgroundColor3 = Theme.Section,
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, cLeft)
	corner(presetCard, 14)
	stroke(presetCard, Theme.Stroke, 1.1, 0.38)
	pad(presetCard, 10, 10, 10, 10)
	listLayout(presetCard, Enum.FillDirection.Vertical, 8)

	local headRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = 0,
	}, presetCard)
	local headBadge = make("Frame", {
		BackgroundColor3 = Color3.fromRGB(62, 40, 136),
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.fromOffset(0, 2),
	}, headRow)
	corner(headBadge, 9)
	stroke(headBadge, Color3.fromRGB(170, 138, 255), 1.1, 0.3)
	addIcon(headBadge, "square-pen", 14, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

	local headTitle = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(38, 1),
		Size = UDim2.new(1, -38, 0, 15),
		Text = "Config Slot Name",
		TextColor3 = WHITE,
		TextSize = fsz(13),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, headRow)
	local headSub = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(38, 17),
		Size = UDim2.new(1, -38, 0, 13),
		Text = "Simpan & muat semua pengaturan fitur",
		TextColor3 = Theme.Muted,
		TextSize = fsz(10),
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, headRow)

	local slotLabel = make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 12),
		Text = "NAMA SLOT",
		TextColor3 = Color3.fromRGB(198, 186, 236),
		TextSize = fsz(9.5),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
	}, presetCard)

	local inputWrap = make("Frame", {
		BackgroundColor3 = Theme.Control,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 36),
		LayoutOrder = 2,
	}, presetCard)
	corner(inputWrap, 10)
	local inputStroke = stroke(inputWrap, Theme.Stroke, 1, 0.38)
	addIcon(inputWrap, "square-pen", 12, Color3.fromRGB(198, 186, 236), UDim2.fromOffset(10, 12))

	local slotInput = make("TextBox", {
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(29, 0),
		Size = UDim2.new(1, -38, 1, 0),
		PlaceholderText = "default / survivor / killer...",
		PlaceholderColor3 = Theme.Muted,
		Text = FeatureState.ActiveSlotName or "default",
		TextColor3 = WHITE,
		TextSize = fsz(13),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = false,
	}, inputWrap)
	trackConn(slotInput.Focused:Connect(function()
		inputStroke.Color = WHITE
		inputStroke.Transparency = 0.2
	end))
	trackConn(slotInput.FocusLost:Connect(function()
		inputStroke.Color = Theme.Stroke
		inputStroke.Transparency = 0.38
	end))

	local presetBtnRow = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 38),
		LayoutOrder = 3,
	}, presetCard)

	local saveBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Accent,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0.49, -3, 1, 0),
		Text = "Save Config",
		TextColor3 = WHITE,
		TextSize = fsz(13),
		Font = Enum.Font.GothamBold,
		TextWrapped = true,
		TextScaled = false,
	}, presetBtnRow)
	corner(saveBtn, 10)
	stroke(saveBtn, Color3.fromRGB(198, 178, 255), 1, 0.4)
	addHover(saveBtn, Theme.Accent, Theme.Hover, nil, nil)

	local loadBtn = make("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.AccentDeep,
		Position = UDim2.new(0.51, 3, 0, 0),
		Size = UDim2.new(0.49, -3, 1, 0),
		Text = "Load Config",
		TextColor3 = WHITE,
		TextSize = fsz(13),
		Font = Enum.Font.GothamBold,
		TextWrapped = true,
		TextScaled = false,
	}, presetBtnRow)
	corner(loadBtn, 10)
	stroke(loadBtn, Theme.Stroke, 1, 0.35)
	addHover(loadBtn, Theme.AccentDeep, Theme.Hover, nil, nil)

	local statusBox = make("Frame", {
		BackgroundColor3 = Color3.fromRGB(20, 11, 46),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = 4,
	}, presetCard)
	corner(statusBox, 8)
	local statusStroke = stroke(statusBox, Theme.Stroke, 1, 0.6)
	local statusIcon = addIcon(statusBox, "info", 11, Color3.fromRGB(198, 186, 236), UDim2.fromOffset(8, 7.5))
	local cfgStatusLbl = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -32, 1, 0),
		Text = "Active slot: " .. safeToString(FeatureState.ActiveSlotName, "default"),
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamSemibold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, statusBox)

	local function setStatus(msg, ok)
		cfgStatusLbl.Text = tr(safeToString(msg, ""))
		if ok == false then
			statusStroke.Color = Color3.fromRGB(255, 120, 120)
			setIconGlyph(statusIcon, "alert-triangle", 11, Color3.fromRGB(255, 150, 150))
		else
			statusStroke.Color = Theme.Stroke
			setIconGlyph(statusIcon, "check", 11, Color3.fromRGB(140, 240, 190))
		end
	end

	-- ===== DAFTAR SLOT TERSIMPAN: Load / Rename / Delete =====
	local slotsSection = sectionCard(GUIRefs.LeftColumn, "SAVED SLOTS")
	local slotRowRefreshers = {}
	local rebuildSlotList
	local openRenamePopup

	openRenamePopup = function(slotName)
		local oldPopup = GUIRefs.ConfigRenamePopup
		if oldPopup and oldPopup.Parent then oldPopup:Destroy() end

		local overlay = make("Frame", {
			Name = "ConfigRenamePopup",
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, 0),
			BackgroundColor3 = Color3.fromRGB(6, 3, 16),
			BackgroundTransparency = 0.42,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 60,
		}, GUIRefs.Right)
		GUIRefs.ConfigRenamePopup = overlay

		local card = make("Frame", {
			Name = "ConfigRenameCard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(320, 168),
			BackgroundColor3 = Color3.fromRGB(36, 21, 84),
			BackgroundTransparency = 0.02,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 61,
		}, overlay)
		corner(card, 16)
		stroke(card, Color3.fromRGB(186, 158, 255), 1.2, 0.12)

		local accentBar = make("Frame", {
			BackgroundColor3 = Color3.fromRGB(205, 180, 255),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -36, 0, 2),
			Position = UDim2.fromOffset(18, 0),
			ZIndex = 62,
		}, card)
		corner(accentBar, 99)

		local popupTitle = make("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(18, 12),
			Size = UDim2.new(1, -64, 0, 18),
			Text = "Rename Slot",
			TextColor3 = WHITE,
			TextSize = fsz(15),
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 62,
		}, card)
		make("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 13 }, popupTitle)

		local popupSub = make("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(18, 33),
			Size = UDim2.new(1, -36, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = "Slot lama: " .. slotName,
			TextColor3 = Theme.Muted,
			TextSize = fsz(10),
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			ZIndex = 62,
		}, card)
		make("UITextSizeConstraint", { MaxTextSize = 10, MinTextSize = 8 }, popupSub)

		local closeBtn = make("TextButton", {
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Control,
			BackgroundTransparency = 0.2,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 12),
			Size = UDim2.fromOffset(24, 24),
			Text = "",
			ZIndex = 63,
		}, card)
		corner(closeBtn, 8)
		stroke(closeBtn, Theme.Stroke, 1, 0.35)
		addIcon(closeBtn, "x", 11, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

		local inputWrap = make("Frame", {
			BackgroundColor3 = Theme.Control,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(18, 58),
			Size = UDim2.new(1, -36, 0, 36),
			ZIndex = 62,
		}, card)
		corner(inputWrap, 10)
		stroke(inputWrap, Theme.Stroke, 1, 0.35)
		addIcon(inputWrap, "square-pen", 12, Color3.fromRGB(198, 186, 236), UDim2.fromOffset(10, 12))

		local box = make("TextBox", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -40, 1, 0),
			Text = slotName,
			PlaceholderText = "Nama slot baru...",
			PlaceholderColor3 = Theme.Muted,
			TextColor3 = WHITE,
			TextSize = fsz(13),
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			TextWrapped = false,
			TextScaled = false,
			ZIndex = 63,
		}, inputWrap)

		local function closeIt()
			if overlay and overlay.Parent then overlay:Destroy() end
			if GUIRefs.ConfigRenamePopup == overlay then GUIRefs.ConfigRenamePopup = nil end
		end

		local function doRename()
			local newName = string.gsub(safeToString(box.Text, ""), "^%s*(.-)%s*$", "%1")
			if newName == "" then newName = slotName end
			local ok, msg = ConfigManager.RenameSlot(slotName, newName)
			closeIt()
			setStatus(msg, ok)
			if ok then
				slotInput.Text = safeToString(FeatureState.ActiveSlotName, slotInput.Text)
				rebuildSlotList()
				if type(refreshToggleVisuals) == "function" then pcall(refreshToggleVisuals) end
			end
		end

		local renameSaveBtn = make("TextButton", {
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Accent,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -18, 0, 116),
			Size = UDim2.fromOffset(96, 34),
			Text = "Rename",
			TextColor3 = WHITE,
			TextSize = fsz(13),
			Font = Enum.Font.GothamBold,
			TextWrapped = true,
			ZIndex = 62,
		}, card)
		corner(renameSaveBtn, 10)
		stroke(renameSaveBtn, Color3.fromRGB(198, 178, 255), 1, 0.4)

		local renameCancelBtn = make("TextButton", {
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Control,
			BackgroundTransparency = 0.05,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -122, 0, 116),
			Size = UDim2.fromOffset(96, 34),
			Text = "Cancel",
			TextColor3 = WHITE,
			TextSize = fsz(13),
			Font = Enum.Font.GothamBold,
			TextWrapped = true,
			ZIndex = 62,
		}, card)
		corner(renameCancelBtn, 10)
		stroke(renameCancelBtn, Theme.Stroke, 1, 0.35)

		trackConn(renameSaveBtn.MouseButton1Click:Connect(doRename))
		trackConn(renameCancelBtn.MouseButton1Click:Connect(closeIt))
		trackConn(closeBtn.MouseButton1Click:Connect(closeIt))
		trackConn(box.FocusLost:Connect(function(enterPressed)
			if enterPressed then doRename() end
		end))

		if type(GUIRefs.applyTextPolicy) == "function" then pcall(GUIRefs.applyTextPolicy, card) end
		task.defer(function()
			if box and box.Parent then pcall(function() box:CaptureFocus() end) end
		end)
	end

	rebuildSlotList = function()
		table.clear(slotRowRefreshers)
		for _, child in ipairs(slotsSection:GetChildren()) do
			if child:IsA("GuiObject") and child.Name ~= "SectionHeader" then child:Destroy() end
		end
		local slots = ConfigManager.ListSavedSlots()
		if #slots == 0 then
			local emptyLbl = make("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = "Belum ada slot tersimpan. Tulis nama slot lalu tekan Save Config.",
				TextColor3 = Theme.Muted,
				TextSize = fsz(10.5),
				Font = Enum.Font.Gotham,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = nextOrder(slotsSection),
			}, slotsSection)
			make("UITextSizeConstraint", { MaxTextSize = 11, MinTextSize = 9 }, emptyLbl)
			return
		end
		for _, slotName in ipairs(slots) do
			local row = make("Frame", {
				Name = "SlotRow_" .. slotName,
				BackgroundColor3 = Theme.Control,
				BackgroundTransparency = 0.22,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = nextOrder(slotsSection),
			}, slotsSection)
			corner(row, 12)
			local rowStroke = stroke(row, Theme.Stroke, 1.1, 0.45)
			pad(row, 7, 7, 6, 6)

			local content = make("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}, row)
			local contentLayout = listLayout(content, Enum.FillDirection.Horizontal, 6)
			contentLayout.VerticalAlignment = Enum.VerticalAlignment.Center

			local badge = make("Frame", {
				BackgroundColor3 = Color3.fromRGB(62, 40, 136),
				BackgroundTransparency = 0.05,
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(26, 26),
				LayoutOrder = 0,
			}, content)
			corner(badge, 8)
			stroke(badge, Color3.fromRGB(170, 138, 255), 1.1, 0.35)
			local badgeIcon = addIcon(badge, "check", 12, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

			local textBlock = make("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -152, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 1,
			}, content)
			listLayout(textBlock, Enum.FillDirection.Vertical, 1)

			local nameLbl = make("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = slotName,
				TextColor3 = WHITE,
				TextSize = 12,
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				TextScaled = false,
				LayoutOrder = 0,
			}, textBlock)
			make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 10 }, nameLbl)

			local subLbl = make("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = "Tersimpan",
				TextColor3 = Theme.Muted,
				TextSize = 10,
				Font = Enum.Font.Gotham,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				TextScaled = false,
				LayoutOrder = 1,
			}, textBlock)
			make("UITextSizeConstraint", { MaxTextSize = 10, MinTextSize = 8 }, subLbl)

			local controls = make("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(108, 26),
				LayoutOrder = 2,
			}, content)

			local loadBtnRow = make("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = Theme.AccentDeep,
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(48, 26),
				Text = "Load",
				TextColor3 = WHITE,
				TextSize = 10,
				Font = Enum.Font.GothamBold,
				TextWrapped = true,
				TextScaled = false,
			}, controls)
			corner(loadBtnRow, 99)
			stroke(loadBtnRow, Color3.fromRGB(170, 138, 255), 1, 0.4)

			local renameBtn = make("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Control,
				BackgroundTransparency = 0.1,
				Position = UDim2.fromOffset(52, 0),
				Size = UDim2.fromOffset(26, 26),
				Text = "",
			}, controls)
			corner(renameBtn, 8)
			stroke(renameBtn, Theme.Stroke, 1, 0.4)
			addIcon(renameBtn, "square-pen", 11, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

			local delBtn = make("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Control,
				BackgroundTransparency = 0.1,
				Position = UDim2.fromOffset(82, 0),
				Size = UDim2.fromOffset(26, 26),
				Text = "",
			}, controls)
			corner(delBtn, 8)
			local delStroke = stroke(delBtn, Theme.Stroke, 1, 0.4)
			local delIcon = addIcon(delBtn, "x", 11, WHITE, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

			local delArmed = false
			local resetToken = 0

			local function refreshRow()
				local isActive = (FeatureState.ActiveSlotName == slotName)
				local isAuto = (FeatureState.AutoLoadEnabled == true) and (FeatureState.AutoLoadSlotName == slotName)
				local parts = {}
				if isActive then table.insert(parts, "Aktif") end
				if isAuto then table.insert(parts, "Auto Load") end
				if #parts == 0 then table.insert(parts, "Tersimpan") end
				subLbl.Text = table.concat(parts, " • ")
				subLbl.TextColor3 = (isActive or isAuto) and Color3.fromRGB(160, 240, 200) or Theme.Muted
				rowStroke.Color = isActive and Color3.fromRGB(214, 198, 255) or Theme.Stroke
				rowStroke.Transparency = isActive and 0.2 or 0.45
				setIconGlyph(badgeIcon, isAuto and "zap" or (isActive and "check" or "square-pen"), 12, WHITE)
				badge.BackgroundColor3 = isActive and Theme.AccentDeep or Color3.fromRGB(62, 40, 136)
			end
			table.insert(slotRowRefreshers, refreshRow)
			refreshRow()

			trackConn(loadBtnRow.MouseButton1Click:Connect(function()
				setStatus("Memuat slot '" .. slotName .. "'...", true)
				task.defer(function()
					local ok, msg = ConfigManager.LoadSlot(slotName)
					slotInput.Text = safeToString(FeatureState.ActiveSlotName, slotName)
					setStatus(msg, ok)
					if ok then
						rebuildSlotList()
						if type(refreshToggleVisuals) == "function" then pcall(refreshToggleVisuals) end
					end
				end)
			end))

			trackConn(renameBtn.MouseButton1Click:Connect(function()
				openRenamePopup(slotName)
			end))

			trackConn(delBtn.MouseButton1Click:Connect(function()
				if not delArmed then
					delArmed = true
					resetToken += 1
					local token = resetToken
					delBtn.BackgroundColor3 = Color3.fromRGB(150, 32, 46)
					delStroke.Color = Color3.fromRGB(255, 130, 130)
					setIconGlyph(delIcon, "alert-triangle", 11, WHITE)
					setStatus("Tap hapus lagi untuk membuang slot '" .. slotName .. "'", true)
					task.delay(2.5, function()
						if resetToken == token and delBtn and delBtn.Parent then
							delArmed = false
							delBtn.BackgroundColor3 = Theme.Control
							delStroke.Color = Theme.Stroke
							setIconGlyph(delIcon, "x", 11, WHITE)
						end
					end)
					return
				end
				local ok, msg = ConfigManager.DeleteSlot(slotName)
				setStatus(msg, ok)
				if ok then
					rebuildSlotList()
					if type(refreshToggleVisuals) == "function" then pcall(refreshToggleVisuals) end
				end
			end))
		end
	end

	table.insert(PageSyncHooks, function()
		for _, fn in ipairs(slotRowRefreshers) do pcall(fn) end
	end)

	trackConn(saveBtn.MouseButton1Click:Connect(function()
		local ok, msg = ConfigManager.SaveSlot(slotInput.Text)
		slotInput.Text = safeToString(FeatureState.ActiveSlotName, slotInput.Text)
		setStatus(msg, ok)
		if ok then
			rebuildSlotList()
			if type(refreshToggleVisuals) == "function" then pcall(refreshToggleVisuals) end
		end
	end))

	trackConn(loadBtn.MouseButton1Click:Connect(function()
		local target = slotInput.Text
		setStatus("Memuat slot '" .. safeToString(target, "") .. "'...", true)
		task.defer(function()
			local ok, msg = ConfigManager.LoadSlot(target)
			slotInput.Text = safeToString(FeatureState.ActiveSlotName, slotInput.Text)
			setStatus(msg, ok)
			if ok then
				rebuildSlotList()
				if type(refreshToggleVisuals) == "function" then pcall(refreshToggleVisuals) end
			end
		end)
	end))

	rebuildSlotList()

	local cRight = sectionCard(GUIRefs.RightColumn, "AUTO LOAD")
	addFeatureRow(cRight, {
		Title = "Auto Load Config",
		Subtitle = "Otomatis muat slot saat game dibuka",
		Icon = "zap",
		Key = "Config / AutoLoadToggle",
		Vip = false,
		SyncKey = "AutoLoadEnabled",
		GetState = function() return FeatureState.AutoLoadEnabled == true end,
		OnToggle = function()
			-- Tunggu callback AutoLoad selesai (callback dijalankan async).
			task.delay(0.15, function()
				if type(refreshToggleVisuals) == "function" then pcall(refreshToggleVisuals) end
			end)
		end,
	})

	local autoInfo = make("Frame", {
		BackgroundColor3 = Color3.fromRGB(20, 11, 46),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 28),
		LayoutOrder = nextOrder(cRight),
	}, cRight)
	corner(autoInfo, 9)
	local autoStroke = stroke(autoInfo, Theme.Stroke, 1, 0.55)
	local autoIcon = addIcon(autoInfo, "zap", 11, Color3.fromRGB(198, 186, 236), UDim2.fromOffset(9, 8.5))
	local autoLbl = make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Text = "Auto Load: OFF",
		TextColor3 = WHITE,
		TextSize = fsz(10.5),
		Font = Enum.Font.GothamSemibold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, autoInfo)

	local function refreshAutoLabel()
		local on = FeatureState.AutoLoadEnabled == true
		local slot = safeToString(FeatureState.AutoLoadSlotName or FeatureState.ActiveSlotName, "default")
		autoLbl.Text = "Auto Load: " .. (on and "ON" or "OFF") .. " • Slot: " .. slot
		if on then
			autoStroke.Color = Color3.fromRGB(120, 230, 180)
			setIconGlyph(autoIcon, "check", 11, Color3.fromRGB(140, 240, 190))
		else
			autoStroke.Color = Theme.Stroke
			setIconGlyph(autoIcon, "zap", 11, Color3.fromRGB(198, 186, 236))
		end
	end
	refreshAutoLabel()
	table.insert(PageSyncHooks, refreshAutoLabel)

	local cWin = sectionCard(GUIRefs.RightColumn, "WINDOW & UTILITY")
	addFeatureRow(cWin, {
		Title = "Reset Position",
		Subtitle = "GUI ke tengah layar",
		Icon = "rotate-ccw",
		Key = "Config / ResetPos",
		Vip = false,
	})
	addFeatureRow(cWin, {
		Title = "Copy User ID",
		Subtitle = "Copy UserId • FREE",
		Icon = "copy",
		Key = "Config / CopyUserId",
		Vip = false,
	})
end

Callbacks["Config / AutoLoadToggle"] = function(v)
	local slotName = FeatureState.ActiveSlotName or FeatureState.AutoLoadSlotName or "default"
	if v == true and not (ConfigManager.HasSlot and ConfigManager.HasSlot(slotName)) then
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

	-- MOONWALK (Hanx) - di tab Survivor
	local moveSec = sectionCard(GUIRefs.LeftColumn, "MOVEMENT")
	addFeatureRow(moveSec, {
		Title = "Moonwalk V2",
		Subtitle = "Glitch + floating button",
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
		Subtitle = "Classic moonwalk • B key",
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

			entry.label.Text = ((type(SharedEnv.HanxTr) == "function") and SharedEnv.HanxTr("HIT!") or "HIT!") .. distTxt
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
	local function getReactiveVel(kc, window)
		local list = velHist[kc]
		if not list or #list < 2 then return Vector3.zero end
		local now = os.clock()
		local last = list[#list]
		if now - last.t > 0.25 then return Vector3.zero end
		local first = list[1]
		local win = window or 0.10
		for i = #list, 1, -1 do
			if last.t - list[i].t >= win then first = list[i]; break end
		end
		local dt = last.t - first.t
		if dt < 0.03 then return Vector3.zero end
		local v = (last.p - first.p) / dt
		if v.Magnitude > 150 then return Vector3.zero end
		return Vector3.new(v.X, v.Y * 0.35, v.Z)
	end

	-- [HANX FIX] ZIGZAG BRUTAL: hitung berapa kali arah gerak berbalik tajam
	-- dalam waktu singkat. Dipakai untuk mematikan prediksi (lead) sementara.
	local function zigzagFlips(kc, window)
		local list = velHist[kc]
		if not list or #list < 3 then return 0 end
		local now = os.clock()
		local last = list[#list]
		if now - last.t > 0.25 then return 0 end
		local win = window or 0.28
		local flips, prev = 0, nil
		for i = #list, 2, -1 do
			local b = list[i]
			if last.t - b.t > win then break end
			local a = list[i - 1]
			local dt = b.t - a.t
			if dt > 0.004 then
				local v = Vector3.new((b.p.X - a.p.X) / dt, 0, (b.p.Z - a.p.Z) / dt)
				if v.Magnitude > 2.5 then
					if prev and v.Unit:Dot(prev.Unit) < 0.7 then flips = flips + 1 end
					prev = v
				end
			end
		end
		return flips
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
	local function predictPoint(origin, anchorPos, vel, leadScale, maxLeadCap)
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
		local maxLead = math.min(maxLeadCap or 14, math.max(2.5, (anchorPos - origin).Magnitude * 0.22))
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
		-- [HANX FIX] Toggle Zig-Zag ON: pakai kecepatan reaktif 0.06 detik (reaksi belokan
		-- killer lebih cepat), lead dikurangi 15%, dan lead dibatasi 12 stud.
		local zigFree = isOn(FeatureState.TofFreeZigZag)
		local freeLeadCap = zigFree and 6 or nil
		if zigFree then
			leadF = leadF * 0.6
			local zzVel = getReactiveVel(kc, 0.06)
			if zzVel.Magnitude >= 1.5 then vel = zzVel end
		end
		-- [HANX FIX] ZIGZAG BRUTAL: arah bolak-balik dalam 0,28 detik.
		-- 1x balik: lead dikecilkan. 2x atau lebih: lead hampir nol (maks 1,5 stud).
		local fFlips = zigzagFlips(kc)
		if fFlips >= 1 then
			local bVel = getReactiveVel(kc, 0.05)
			if bVel.Magnitude >= 1.5 then vel = bVel end
			if fFlips >= 2 then
				leadF = 0.08
				freeLeadCap = 1.5
			else
				leadF = leadF * 0.4
				freeLeadCap = math.min(freeLeadCap or 6, 4)
			end
		end
		-- [HANX] Sama seperti VIP: jarak dekat bidik langsung, tanpa lead.
		local aimPos
		if dist and dist < 35 then
			aimPos = anchorPos
		else
			aimPos = predictPoint(origin, anchorPos, vel, leadF, freeLeadCap)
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
		-- [HANX FIX] Toggle Zig-Zag ON: kecepatan reaktif 0.06 detik, lead dikurangi 15%,
		-- dan lead dibatasi 12 stud supaya tidak menembak jauh di depan killer yang belok.
		local zigVip = isOn(FeatureState.TofVipZigZag)
		local vipLeadCap = zigVip and 6 or nil
		if zigVip then
			leadScale = leadScale * 0.6
			local zzVel = getReactiveVel(kc, 0.06)
			if zzVel.Magnitude >= 1.5 then vel = zzVel end
		end
		-- [HANX FIX] ZIGZAG BRUTAL: arah bolak-balik dalam 0,28 detik.
		-- 1x balik: lead dikecilkan. 2x atau lebih: lead hampir nol (maks 1,5 stud).
		local vFlips = zigzagFlips(kc)
		if vFlips >= 1 then
			local bVel = getReactiveVel(kc, 0.05)
			if bVel.Magnitude >= 1.5 then vel = bVel end
			if vFlips >= 2 then
				leadScale = leadScale * 0.08
				vipLeadCap = 1.5
			else
				leadScale = leadScale * 0.4
				vipLeadCap = math.min(vipLeadCap or 6, 4)
			end
		end

		-- [HANX] Jarak dekat: bidik langsung ke target. Lead bikin peluru lewat di jarak dekat.
		local lockedPos
		if dist and dist < 35 then
			lockedPos = anchorPos
		else
			lockedPos = predictPoint(origin, anchorPos, vel, leadScale, vipLeadCap)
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
		hideBoxGui()
		hideLaser()
	end)

	table.insert(TOFCleanupHooks, function()
		FeatureState.TofFreeEnable = false
		FeatureState.TofVipEnable = false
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
				Label = "Camera Lock (Optional)",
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

	local farmSec = sectionCard(GUIRefs.RightColumn, "AUTO FARM (VIP)")
	addFeatureRow(farmSec, {
		Title = "Auto Farm Gen",
		Subtitle = "Auto repair generator • VIP",
		Icon = "repeat",
		Key = "Survivor / FarmEnable",
		Vip = true,
		SyncKey = "FarmEnabled",
		GetState = function() return isVipUnlocked() and FeatureState.FarmEnabled == true end,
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
	if SharedEnv.HanxSetText then
		SharedEnv.HanxSetText(GUIRefs.PageTitle, page.Name)
		SharedEnv.HanxSetText(GUIRefs.PageSubTitle, page.Subtitle)
	else
		GUIRefs.PageTitle.Text = page.Name
		GUIRefs.PageSubTitle.Text = page.Subtitle
	end
	GUIRefs.pageColor = page.Color or Color3.fromRGB(234, 236, 242)
	clearColumns()
	local ok, err = pcall(page.Build)
	if not ok then
		warn("Page build failed [" .. safeToString(page.Name, "?") .. "]:", safeToString(err, "unknown"))
	end
	if type(GUIRefs.reflowColumns) == "function" then GUIRefs.reflowColumns(GUIRefs.compactMode) end
	removeEmptySections()
	if type(GUIRefs.applyTextPolicy) == "function" then GUIRefs.applyTextPolicy(GUIRefs.Root) end
	if type(GUIRefs.applyResponsiveLayout) == "function" then GUIRefs.applyResponsiveLayout() end
	for _, fn in ipairs(PageSyncHooks) do
		pcall(fn)
	end
	if SharedEnv.HanxLangApplyAll then pcall(SharedEnv.HanxLangApplyAll) end
	if type(GUIRefs.applyResponsiveLayout) == "function" then GUIRefs.applyResponsiveLayout() end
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

local navGap = 8
local navRowHeight = UDim2.new(1, 0, 0, 38)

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
		GUIRefs.savedPreExpandSize = nil
		GUIRefs.savedPreExpandPos = nil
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
	Size = UDim2.fromOffset(310, 150),
	BackgroundColor3 = Theme.Sidebar,
	BackgroundTransparency = 0.14,
	BorderSizePixel = 0,
	ZIndex = 41,
}, GUIRefs.ConfirmBackdrop)
corner(GUIRefs.ConfirmBox, 18)
stroke(GUIRefs.ConfirmBox, WHITE, 1.25, 0.25)
attachStaticRoundedBg(GUIRefs.ConfirmBox, 0.58, 18)

addIcon(GUIRefs.ConfirmBox, "alert-triangle", 18, WHITE, UDim2.fromOffset(16, 16))

local confirmTitle = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(42, 12),
	Size = UDim2.new(1, -56, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	Text = "Close HANX HUB?",
	TextColor3 = WHITE,
	TextSize = fsz(18),
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextWrapped = true,
	TextScaled = false,
	ZIndex = 42,
}, GUIRefs.ConfirmBox)
make("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = 16 }, confirmTitle)

local confirmDesc = make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 42),
	Size = UDim2.new(1, -32, 0, 40),
	Text = "All active features and GUI will be unloaded.",
	TextColor3 = Theme.Muted,
	TextSize = fsz(12),
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextWrapped = true,
	TextScaled = false,
	ZIndex = 42,
}, GUIRefs.ConfirmBox)
make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 10 }, confirmDesc)

GUIRefs.YesCloseBtn = make("TextButton", {
	AutoButtonColor = false,
	BackgroundColor3 = Theme.Accent,
	Position = UDim2.fromOffset(16, 96),
	Size = UDim2.new(0.5, -22, 0, 36),
	Text = "Yes, Close",
	TextColor3 = WHITE,
	TextSize = fsz(14),
	Font = Enum.Font.GothamBold,
	TextWrapped = true,
	TextScaled = false,
	ZIndex = 42,
}, GUIRefs.ConfirmBox)
corner(GUIRefs.YesCloseBtn, 10)
stroke(GUIRefs.YesCloseBtn, WHITE, 1, 0.3)

GUIRefs.NoKeepBtn = make("TextButton", {
	AutoButtonColor = false,
	BackgroundColor3 = Theme.Control,
	Position = UDim2.new(0.5, 6, 0, 96),
	Size = UDim2.new(0.5, -22, 0, 36),
	Text = "No, Keep",
	TextColor3 = WHITE,
	TextSize = fsz(14),
	Font = Enum.Font.GothamBold,
	TextWrapped = true,
	TextScaled = false,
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
if type(GUIRefs.applyResponsiveLayout) == "function" then
	GUIRefs.applyResponsiveLayout()
else
	lockRootInsideScreen()
end
lockFloatInsideScreen()
selectPage(GUIRefs.Pages[1])
-- GUI baru ditampilkan setelah halaman pertama siap, baru splash loading ditutup.
if GUIRefs.ScreenGui then GUIRefs.ScreenGui.Enabled = true end
if HanxSplashGui then pcall(function() HanxSplashGui:Destroy() end); HanxSplashGui = nil end

local autoLoadSlot
GUIRefs.autoLoadOn, autoLoadSlot = ConfigManager.ReadAutoLoadState()
if GUIRefs.autoLoadOn then
	-- Ditunda 1.5 detik supaya fitur tersimpan tidak menyala bersamaan dengan load game.
	task.delay(1.5, function()
		if unloaded then return end
		local callOk, ok, msg = pcall(ConfigManager.LoadSlot, autoLoadSlot)
		if callOk and ok then
			if type(refreshToggleVisuals) == "function" then pcall(refreshToggleVisuals) end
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
	if GUIRefs.ProfileGlowGrads and GUIRefs.Root and GUIRefs.Root.Visible then
		-- warna cincin ganti real time, cahayanya muter mengelilingi kartu profil
		local hue = (now * 0.16) % 1
		local ringCol = Color3.fromHSV(hue, 0.55, 1)
		if GUIRefs.ProfileStroke then GUIRefs.ProfileStroke.Color = ringCol end
		if GUIRefs.ProfileGlowUpdate then GUIRefs.ProfileGlowUpdate(now, ringCol) end
	end
	if GUIRefs.Root == nil or GUIRefs.Root.Visible then
		-- kilau teks HANX HUB jalan maju mundur
		local shine = math.sin(now * 1.9) * 0.55
		if GUIRefs.TitleGradient then GUIRefs.TitleGradient.Offset = Vector2.new(shine, 0) end
		if GUIRefs.HeroTitleGradient then GUIRefs.HeroTitleGradient.Offset = Vector2.new(shine, 0) end
	end
	local statsEvery = FeatureState.SlowMode and 0.9 or 0.45
	if not (GUIRefs.Root and GUIRefs.Root.Visible) then statsEvery = 1.5 end
	if now - GUIRefs.lastStatsUpdate >= statsEvery then
		GUIRefs.lastStatsUpdate = now

		local pingMs = 0
		pcall(function()
			local netItem = Stats and Stats.Network and Stats.Network.ServerStatsItem and Stats.Network.ServerStatsItem["Data Ping"]
			if netItem and type(netItem.GetValue) == "function" then
				pingMs = math.max(0, math.floor(netItem:GetValue() + 0.5))
			end
		end)
		GUIRefs.currentPingMs = pingMs
		if GUIRefs.syncFooterLabels then
			GUIRefs.syncFooterLabels()
		else
			GUIRefs.FpsLabel.Text = "FPS: " .. tostring(GUIRefs.currentFps)
			GUIRefs.PingLabel.Text = "PING: " .. tostring(pingMs) .. "ms"
		end

		tickVipState()
	end
end))
