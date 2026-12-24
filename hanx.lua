--[[
	HANX HUB - LOADSTRING 2.lua + NOTIFIKASI BELI KEY
	- loadstring 2.lua terbaru dari GitHub (pakai penanda anti cache).
	- Notifikasi modern pojok kanan bawah dengan tombol Beli Key.
	- Logo pakai rbxassetid://122823093583910.
	- Animasi ringan (slide masuk, hover tombol, slide keluar) tanpa ngelag.
	- Tanpa emoji, tanpa simpan versi lama.
]]

local URL     = "https://raw.githubusercontent.com/hannnanzaa-sys/asddd/refs/heads/main/2.lua"
local WEB_URL = "https://hanxhub.vercel.app/"
local TITLE   = "HANX HUB"

local function make(className, props, parent)
	local o = Instance.new(className)
	for k, v in pairs(props or {}) do
		pcall(function() o[k] = v end)
	end
	if parent then o.Parent = parent end
	return o
end

local function openBuy()
	if type(openurl) == "function" and pcall(openurl, WEB_URL) then return true end
	if type(setclipboard) == "function" and pcall(setclipboard, WEB_URL) then return true end
	if type(toclipboard) == "function" and pcall(toclipboard, WEB_URL) then return true end
	return false
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer and LocalPlayer:WaitForChild("PlayerGui")

local guiParent
pcall(function() if type(gethui) == "function" then guiParent = gethui() end end)
if not guiParent then pcall(function() guiParent = game:GetService("CoreGui") end) end
if not guiParent then guiParent = PlayerGui end

----------------------------------------------------------------------
-- Notifikasi kanan bawah (statis)
----------------------------------------------------------------------
if guiParent then
	local old = guiParent:FindFirstChild("HanxBuyToast")
	if old then pcall(function() old:Destroy() end) end

	local gui = make("ScreenGui", {
		Name = "HanxBuyToast",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 900,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, guiParent)

	local card = make("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(332, 92),
		BackgroundColor3 = Color3.fromRGB(14, 12, 26),
		BorderSizePixel = 0,
	}, gui)
	make("UICorner", { CornerRadius = UDim.new(0, 16) }, card)
	make("UIStroke", { Color = Color3.fromRGB(92, 86, 146), Thickness = 1, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
	make("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(34, 29, 62), Color3.fromRGB(15, 13, 28)),
		Rotation = 115,
	}, card)

	local accent = make("Frame", {
		Position = UDim2.new(0, 0, 0, 16),
		Size = UDim2.fromOffset(3, 60),
		BackgroundColor3 = Color3.fromRGB(160, 146, 228),
		BorderSizePixel = 0,
	}, card)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, accent)
	make("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(146, 130, 224), Color3.fromRGB(202, 182, 132)),
		Rotation = 90,
	}, accent)

	-- Logo dari asset (bukan gambar buatan Frame)
	local logo = make("ImageLabel", {
		Name = "Logo",
		Position = UDim2.new(0, 16, 0, 18),
		Size = UDim2.fromOffset(44, 44),
		BackgroundTransparency = 1,
		Image = "rbxassetid://122823093583910",
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ScaleType = Enum.ScaleType.Fit,
	}, card)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, logo)

	make("TextLabel", {
		Position = UDim2.new(0, 72, 0, 16),
		Size = UDim2.new(1, -134, 0, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(246, 242, 255),
		Text = TITLE,
	}, card)

	local status = make("TextLabel", {
		Name = "Status",
		Position = UDim2.new(0, 72, 0, 37),
		Size = UDim2.new(1, -88, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(170, 158, 212),
		Text = "Memuat script...",
	}, card)

	make("TextLabel", {
		Position = UDim2.new(0, 72, 0, 55),
		Size = UDim2.new(1, -88, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(126, 116, 164),
		Text = "Akses penuh butuh key.",
	}, card)

	local buyBtn = make("TextButton", {
		Name = "BuyBtn",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 16),
		Size = UDim2.fromOffset(86, 30),
		BackgroundColor3 = Color3.fromRGB(150, 134, 224),
		AutoButtonColor = false,
		Text = "Beli Key",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(18, 14, 34),
		BorderSizePixel = 0,
	}, card)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, buyBtn)
	make("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(150, 134, 224), Color3.fromRGB(202, 182, 132)),
		Rotation = 20,
	}, buyBtn)

	local closeBtn = make("TextButton", {
		Name = "CloseBtn",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -10, 1, -10),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = Color3.fromRGB(30, 26, 54),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, card)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, closeBtn)
	for _, rot in ipairs({ 45, -45 }) do
		make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(10, 1.6),
			Rotation = rot,
			BackgroundColor3 = Color3.fromRGB(190, 180, 226),
			BorderSizePixel = 0,
		}, closeBtn)
	end

	local hint = make("TextLabel", {
		Name = "BuyHint",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -38, 1, -10),
		Size = UDim2.fromOffset(260, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = Color3.fromRGB(140, 130, 180),
		Text = "",
		Visible = false,
	}, card)

	buyBtn.MouseButton1Click:Connect(function()
		local ok = openBuy()
		hint.Text = ok and "Link key dibuka / disalin" or ("Link: " .. WEB_URL)
		hint.Visible = true
	end)

	-- Animasi hover tombol (ringan, cuma 1 tween)
	local function hoverTween(obj, goal)
		pcall(function()
			TweenService:Create(obj, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
		end)
	end
	buyBtn.MouseEnter:Connect(function()
		hoverTween(buyBtn, { BackgroundColor3 = Color3.fromRGB(170, 154, 240) })
	end)
	buyBtn.MouseLeave:Connect(function()
		hoverTween(buyBtn, { BackgroundColor3 = Color3.fromRGB(150, 134, 224) })
	end)
	closeBtn.MouseEnter:Connect(function()
		hoverTween(closeBtn, { BackgroundColor3 = Color3.fromRGB(52, 44, 88) })
	end)
	closeBtn.MouseLeave:Connect(function()
		hoverTween(closeBtn, { BackgroundColor3 = Color3.fromRGB(30, 26, 54) })
	end)

	local closing = false
	local function slideOut()
		if closing then return end
		closing = true
		pcall(function()
			local t = TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(1, 360, 1, -16),
			})
			t:Play()
			t.Completed:Connect(function()
				pcall(function() gui:Destroy() end)
			end)
		end)
	end

	closeBtn.MouseButton1Click:Connect(slideOut)

	-- Animasi masuk: slide dari kanan + sedikit skala (1 tween saja)
	if TweenService then
		card.Position = UDim2.new(1, 360, 1, -16)
		local scale = make("UIScale", { Scale = 0.94 }, card)
		pcall(function()
			local ti = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			TweenService:Create(card, ti, { Position = UDim2.new(1, -16, 1, -16) }):Play()
			TweenService:Create(scale, ti, { Scale = 1 }):Play()
		end)
	end

	------------------------------------------------------------------
	-- loadstring 2.lua
	------------------------------------------------------------------
	local function setStatus(text)
		pcall(function() status.Text = text end)
	end

	task.spawn(function()
		local loaderFn = (type(loadstring) == "function" and loadstring)
			or (type(load) == "function" and load)
		if not loaderFn then
			setStatus("Executor tidak punya loadstring/load.")
			return
		end

		-- Jaga-jaga untuk file obfuscate.
		pcall(function()
			if not math.ldexp then
				math.ldexp = function(m, e) return m * 2 ^ e end
			end
		end)

		task.wait()

		local okGet, source = pcall(function()
			local bust = "?t=" .. tostring(os.time()) .. "_" .. tostring(math.random(100000, 999999))
			local s = game:HttpGet(URL .. bust)
			if type(s) ~= "string" or #s <= 100 then
				s = game:HttpGet(URL)
			end
			return s
		end)

		if not okGet or type(source) ~= "string" or #source <= 100 then
			setStatus("Gagal ambil script. Cek koneksi.")
			return
		end

		setStatus("Menyiapkan...")
		task.wait()

		local chunk, err = loaderFn(source, "=hanxhub")
		if not chunk then
			setStatus("Gagal: " .. tostring(err):sub(1, 80))
			return
		end

		setStatus("Menjalankan...")
		task.wait()

		local okRun, runErr = pcall(chunk)
		if okRun then
			setStatus("Berjalan")
		else
			setStatus("Gagal jalan: " .. tostring(runErr):sub(1, 80))
		end
	end)
end
