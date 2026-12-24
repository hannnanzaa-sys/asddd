--[[

 _   _    _    _   _ 
| | | |  / \  | \ | |
| |_| | / _ \ |  \| |
|  _  |/ ___ \| |\  |
|_| |_/_/   \_\_| \_|

       H A N X

]]--

local Players = game:GetService("Players");
local TweenService = game:GetService("TweenService");
local RunService = game:GetService("RunService");
local GuiService = game:GetService("GuiService");
local CoreGui = game:GetService("CoreGui");
local LP = Players.LocalPlayer;
local HANX_ASSETS = {logo_id="rbxassetid://122823093583910"};
local HUB_URL = "https://raw.githubusercontent.com/hannnanzaa-sys/asddd/refs/heads/main/hanx.lua";
local WEBSITE = "https://hanxhub.vercel.app/";
local ICONS = {load="rbxassetid://6031097226",key="rbxassetid://6031265976",web="rbxassetid://6031094678",close="rbxassetid://6031094677"};
local LANG = "EN";
local T = {EN={title="HANX HUB",subtitle="Violence District Script Loader",statusReady="Ready",statusFetch="Fetching script...",statusExec="Executing...",statusOK="Loaded successfully",statusFail="Failed to load",btnLoad="LOAD HUB",btnLoadSub="Run the script",btnBuy="BUY KEY / VIP",btnBuySub="Get premium access",btnWeb="OPEN WEBSITE",btnWebSub="Official site",notifReady="Elite Loader ready",notifBuy="Opening purchase page...",notifWeb="Opening website...",notifCopy="Link copied. Paste in browser.",notifSuccess="Script loaded successfully",notifError="Error"},ID={title="HANX HUB",subtitle="Loader Script Violence District",statusReady="Siap",statusFetch="Mengambil script...",statusExec="Menjalankan...",statusOK="Berhasil dimuat",statusFail="Gagal memuat",btnLoad="MUAT SCRIPT",btnLoadSub="Jalankan script",btnBuy="BELI KEY / VIP",btnBuySub="Akses premium",btnWeb="BUKA SITUS",btnWebSub="Situs resmi",notifReady="Elite Loader siap",notifBuy="Membuka halaman pembelian...",notifWeb="Membuka website...",notifCopy="Link dicopy. Paste di browser.",notifSuccess="Script berhasil dimuat",notifError="Error"}};
local function t(k)
	return T[LANG][k] or T.EN[k] or k;
end
local function safeParent(g)
	pcall(function()
		g.Parent = CoreGui;
	end);
	if not g.Parent then
		g.Parent = LP:WaitForChild("PlayerGui");
	end
end
local function tw(obj, props, dur, style, dir)
	local info = TweenInfo.new(dur or 0.4, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out);
	local a = TweenService:Create(obj, info, props);
	a:Play();
	return a;
end
local function corner(p, r)
	local c = Instance.new("UICorner");
	c.CornerRadius = UDim.new(0, r or 14);
	c.Parent = p;
	return c;
end
local function stroke(p, col, th, tr)
	local s = Instance.new("UIStroke");
	s.Color = col or Color3.fromRGB(130, 95, 210);
	s.Thickness = th or 1;
	s.Transparency = tr or 0.5;
	s.Parent = p;
	return s;
end
local function gradient(p, c1, c2, rot)
	local g = Instance.new("UIGradient");
	g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, c1),ColorSequenceKeypoint.new(1, c2)});
	g.Rotation = rot or 90;
	g.Parent = p;
	return g;
end
local NotifGui = Instance.new("ScreenGui");
NotifGui.Name = "HanxNotif";
NotifGui.IgnoreGuiInset = true;
NotifGui.ResetOnSpawn = false;
NotifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
safeParent(NotifGui);
local notifStack = {};
local function notify(title, msg, dur, accent)
	dur = dur or 3.3;
	accent = accent or Color3.fromRGB(145, 110, 235);
	local f = Instance.new("Frame");
	f.Size = UDim2.new(0, 270, 0, 58);
	f.Position = UDim2.new(1, 24, 0, 12 + (#notifStack * 66));
	f.BackgroundColor3 = Color3.fromRGB(18, 13, 30);
	f.BackgroundTransparency = 0.03;
	f.BorderSizePixel = 0;
	f.Parent = NotifGui;
	corner(f, 10);
	stroke(f, accent, 1, 0.4);
	local bar = Instance.new("Frame");
	bar.Size = UDim2.new(0, 3, 1, -10);
	bar.Position = UDim2.fromOffset(5, 5);
	bar.BackgroundColor3 = accent;
	bar.BorderSizePixel = 0;
	bar.Parent = f;
	corner(bar, 2);
	local tl = Instance.new("TextLabel");
	tl.Size = UDim2.new(1, -20, 0, 17);
	tl.Position = UDim2.fromOffset(15, 7);
	tl.BackgroundTransparency = 1;
	tl.Text = title;
	tl.Font = Enum.Font.GothamBold;
	tl.TextSize = 12;
	tl.TextColor3 = Color3.fromRGB(245, 240, 255);
	tl.TextXAlignment = Enum.TextXAlignment.Left;
	tl.Parent = f;
	local ml = Instance.new("TextLabel");
	ml.Size = UDim2.new(1, -20, 0, 22);
	ml.Position = UDim2.fromOffset(15, 26);
	ml.BackgroundTransparency = 1;
	ml.Text = msg;
	ml.Font = Enum.Font.Gotham;
	ml.TextSize = 11;
	ml.TextColor3 = Color3.fromRGB(185, 175, 210);
	ml.TextXAlignment = Enum.TextXAlignment.Left;
	ml.TextWrapped = true;
	ml.Parent = f;
	table.insert(notifStack, f);
	tw(f, {Position=UDim2.new(1, -290, 0, 12 + ((#notifStack - 1) * 66))}, 0.4);
	task.delay(dur, function()
		local a = tw(f, {Position=UDim2.new(1, 24, 0, f.Position.Y.Offset),BackgroundTransparency=1}, 0.28);
		a.Completed:Wait();
		f:Destroy();
		for i, v in ipairs(notifStack) do
			if (v == f) then
				table.remove(notifStack, i);
				break;
			end
		end
	end);
end
local function openBrowser(url)
	local ok = false;
	pcall(function()
		GuiService:OpenBrowserWindow(url);
		ok = true;
	end);
	pcall(function()
		if (typeof(open) == "function") then
			open(url);
			ok = true;
		end
	end);
	pcall(function()
		if (syn and syn.open) then
			syn.open(url);
			ok = true;
		end
	end);
	pcall(function()
		setclipboard(url);
	end);
	if ok then
		notify("Browser", t("notifWeb"), 2.5, Color3.fromRGB(85, 195, 135));
	else
		notify("Link", t("notifCopy"), 3.6, Color3.fromRGB(145, 115, 235));
	end
end
local function createLoader()
	local gui = Instance.new("ScreenGui");
	gui.Name = "HanxEliteLoader";
	gui.IgnoreGuiInset = true;
	gui.ResetOnSpawn = false;
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
	safeParent(gui);
	local backdrop = Instance.new("Frame");
	backdrop.Size = UDim2.fromScale(1, 1);
	backdrop.BackgroundColor3 = Color3.fromRGB(6, 4, 14);
	backdrop.BackgroundTransparency = 1;
	backdrop.Parent = gui;
	tw(backdrop, {BackgroundTransparency=0.35}, 0.5);
	local ambient = Instance.new("Frame");
	ambient.Size = UDim2.fromScale(1.4, 1.4);
	ambient.Position = UDim2.fromScale(-0.2, -0.2);
	ambient.BackgroundColor3 = Color3.fromRGB(40, 20, 80);
	ambient.BackgroundTransparency = 0.7;
	ambient.BorderSizePixel = 0;
	ambient.Parent = backdrop;
	gradient(ambient, Color3.fromRGB(30, 10, 70), Color3.fromRGB(10, 5, 25), 45);
	task.spawn(function()
		while ambient and ambient.Parent do
			tw(ambient, {Position=UDim2.fromScale(-0.15, -0.25)}, 8, Enum.EasingStyle.Sine);
			task.wait(8);
			tw(ambient, {Position=UDim2.fromScale(-0.25, -0.15)}, 8, Enum.EasingStyle.Sine);
			task.wait(8);
		end
	end);
	local particleFolder = Instance.new("Folder");
	particleFolder.Name = "Particles";
	particleFolder.Parent = backdrop;
	for i = 1, 12 do
		local p = Instance.new("Frame");
		p.Size = UDim2.fromOffset(2, 2);
		p.Position = UDim2.fromScale(math.random(), math.random());
		p.BackgroundColor3 = Color3.fromRGB(160, 120, 255);
		p.BackgroundTransparency = 0.6 + (math.random() * 0.3);
		p.BorderSizePixel = 0;
		p.Parent = particleFolder;
		corner(p, 10);
		task.spawn(function()
			while p and p.Parent do
				local nx, ny = math.random(), math.random();
				local dur = 6 + (math.random() * 5);
				tw(p, {Position=UDim2.fromScale(nx, ny),BackgroundTransparency=(0.5 + (math.random() * 0.4))}, dur, Enum.EasingStyle.Sine);
				task.wait(dur);
			end
		end);
	end
	local card = Instance.new("Frame");
	card.Size = UDim2.fromOffset(0, 0);
	card.Position = UDim2.fromScale(0.5, 0.5);
	card.AnchorPoint = Vector2.new(0.5, 0.5);
	card.BackgroundColor3 = Color3.fromRGB(16, 11, 28);
	card.BackgroundTransparency = 1;
	card.BorderSizePixel = 0;
	card.ClipsDescendants = true;
	card.Parent = gui;
	corner(card, 18);
	local cardStroke = stroke(card, Color3.fromRGB(120, 85, 200), 1.2, 0.45);
	local inner = Instance.new("Frame");
	inner.Size = UDim2.new(1, -2, 1, -2);
	inner.Position = UDim2.fromOffset(1, 1);
	inner.BackgroundColor3 = Color3.fromRGB(18, 13, 32);
	inner.BackgroundTransparency = 0.15;
	inner.BorderSizePixel = 0;
	inner.Parent = card;
	corner(inner, 17);
	local lightStreak = Instance.new("Frame");
	lightStreak.Size = UDim2.new(0.7, 0, 0, 40);
	lightStreak.Position = UDim2.new(0.15, 0, 0, -10);
	lightStreak.BackgroundColor3 = Color3.fromRGB(140, 100, 255);
	lightStreak.BackgroundTransparency = 0.92;
	lightStreak.BorderSizePixel = 0;
	lightStreak.Parent = card;
	corner(lightStreak, 20);
	gradient(lightStreak, Color3.fromRGB(160, 120, 255), Color3.fromRGB(40, 20, 80), 90);
	task.spawn(function()
		local t = 0;
		while cardStroke and cardStroke.Parent do
			t = t + 0.015;
			cardStroke.Transparency = 0.35 + (math.sin(t) * 0.12);
			RunService.Heartbeat:Wait();
		end
	end);
	local logo = Instance.new("ImageLabel");
	logo.Size = UDim2.fromOffset(42, 42);
	logo.Position = UDim2.new(0.5, -21, 0, 20);
	logo.BackgroundTransparency = 1;
	logo.Image = HANX_ASSETS.logo_id;
	logo.ScaleType = Enum.ScaleType.Fit;
	logo.Parent = card;
	local logoSc = Instance.new("UIScale", logo);
	task.spawn(function()
		while logo and logo.Parent do
			tw(logoSc, {Scale=1.06}, 2.2, Enum.EasingStyle.Sine);
			task.wait(2.2);
			tw(logoSc, {Scale=1}, 2.2, Enum.EasingStyle.Sine);
			task.wait(2.2);
		end
	end);
	local title = Instance.new("TextLabel");
	title.Name = "Title";
	title.Size = UDim2.new(1, 0, 0, 26);
	title.Position = UDim2.fromOffset(0, 68);
	title.BackgroundTransparency = 1;
	title.Text = t("title");
	title.Font = Enum.Font.GothamBlack;
	title.TextSize = 22;
	title.TextColor3 = Color3.fromRGB(245, 240, 255);
	title.Parent = card;
	local subtitle = Instance.new("TextLabel");
	subtitle.Name = "Subtitle";
	subtitle.Size = UDim2.new(1, -36, 0, 16);
	subtitle.Position = UDim2.fromOffset(18, 96);
	subtitle.BackgroundTransparency = 1;
	subtitle.Text = t("subtitle");
	subtitle.Font = Enum.Font.Gotham;
	subtitle.TextSize = 11;
	subtitle.TextColor3 = Color3.fromRGB(160, 150, 195);
	subtitle.Parent = card;
	local langBtn = Instance.new("TextButton");
	langBtn.Name = "LangBtn";
	langBtn.Size = UDim2.fromOffset(42, 24);
	langBtn.Position = UDim2.new(1, -78, 0, 14);
	langBtn.BackgroundColor3 = Color3.fromRGB(28, 20, 48);
	langBtn.Text = "EN";
	langBtn.Font = Enum.Font.GothamBold;
	langBtn.TextSize = 11;
	langBtn.TextColor3 = Color3.fromRGB(200, 190, 235);
	langBtn.AutoButtonColor = false;
	langBtn.Parent = card;
	corner(langBtn, 6);
	stroke(langBtn, Color3.fromRGB(110, 80, 180), 1, 0.65);
	local closeBtn = Instance.new("TextButton");
	closeBtn.Size = UDim2.fromOffset(24, 24);
	closeBtn.Position = UDim2.new(1, -32, 0, 14);
	closeBtn.BackgroundColor3 = Color3.fromRGB(32, 24, 52);
	closeBtn.Text = "";
	closeBtn.AutoButtonColor = false;
	closeBtn.Parent = card;
	corner(closeBtn, 6);
	local closeIcon = Instance.new("ImageLabel");
	closeIcon.Size = UDim2.fromOffset(12, 12);
	closeIcon.Position = UDim2.fromOffset(6, 6);
	closeIcon.BackgroundTransparency = 1;
	closeIcon.Image = ICONS.close;
	closeIcon.ImageColor3 = Color3.fromRGB(190, 180, 220);
	closeIcon.Parent = closeBtn;
	local status = Instance.new("TextLabel");
	status.Name = "Status";
	status.Size = UDim2.new(1, -36, 0, 15);
	status.Position = UDim2.fromOffset(18, 124);
	status.BackgroundTransparency = 1;
	status.Text = t("statusReady");
	status.Font = Enum.Font.GothamMedium;
	status.TextSize = 11;
	status.TextColor3 = Color3.fromRGB(175, 165, 210);
	status.Parent = card;
	local track = Instance.new("Frame");
	track.Size = UDim2.new(1, -36, 0, 3);
	track.Position = UDim2.fromOffset(18, 145);
	track.BackgroundColor3 = Color3.fromRGB(28, 20, 48);
	track.BorderSizePixel = 0;
	track.Parent = card;
	corner(track, 2);
	local fill = Instance.new("Frame");
	fill.Size = UDim2.new(0, 0, 1, 0);
	fill.BackgroundColor3 = Color3.fromRGB(145, 105, 235);
	fill.BorderSizePixel = 0;
	fill.Parent = track;
	corner(fill, 2);
	local function makeBtn(y, bg, iconId, mainKey, subKey)
		local btn = Instance.new("TextButton");
		btn.Size = UDim2.new(1, -36, 0, 48);
		btn.Position = UDim2.fromOffset(18, y);
		btn.BackgroundColor3 = bg;
		btn.Text = "";
		btn.AutoButtonColor = false;
		btn.Parent = card;
		corner(btn, 11);
		stroke(btn, Color3.fromRGB(255, 255, 255), 1, 0.93);
		local icon = Instance.new("ImageLabel");
		icon.Size = UDim2.fromOffset(18, 18);
		icon.Position = UDim2.fromOffset(14, 15);
		icon.BackgroundTransparency = 1;
		icon.Image = iconId;
		icon.ImageColor3 = Color3.fromRGB(255, 255, 255);
		icon.Parent = btn;
		local main = Instance.new("TextLabel");
		main.Name = "Main";
		main.Size = UDim2.new(1, -46, 0, 17);
		main.Position = UDim2.fromOffset(40, 8);
		main.BackgroundTransparency = 1;
		main.Text = t(mainKey);
		main.Font = Enum.Font.GothamBold;
		main.TextSize = 13;
		main.TextColor3 = Color3.fromRGB(255, 255, 255);
		main.TextXAlignment = Enum.TextXAlignment.Left;
		main.Parent = btn;
		local sub = Instance.new("TextLabel");
		sub.Name = "Sub";
		sub.Size = UDim2.new(1, -46, 0, 14);
		sub.Position = UDim2.fromOffset(40, 26);
		sub.BackgroundTransparency = 1;
		sub.Text = t(subKey);
		sub.Font = Enum.Font.Gotham;
		sub.TextSize = 10;
		sub.TextColor3 = Color3.fromRGB(210, 200, 235);
		sub.TextXAlignment = Enum.TextXAlignment.Left;
		sub.Parent = btn;
		local shine = Instance.new("Frame");
		shine.Size = UDim2.new(0.35, 0, 1, 0);
		shine.Position = UDim2.new(-0.4, 0, 0, 0);
		shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
		shine.BackgroundTransparency = 0.88;
		shine.BorderSizePixel = 0;
		shine.Parent = btn;
		corner(shine, 11);
		local sc = Instance.new("UIScale", btn);
		sc.Scale = 1;
		btn.MouseEnter:Connect(function()
			tw(sc, {Scale=1.028}, 0.2);
			tw(shine, {Position=UDim2.new(1.1, 0, 0, 0)}, 0.5);
		end);
		btn.MouseLeave:Connect(function()
			tw(sc, {Scale=1}, 0.2);
			shine.Position = UDim2.new(-0.4, 0, 0, 0);
		end);
		btn.MouseButton1Down:Connect(function()
			tw(sc, {Scale=0.97}, 0.1);
		end);
		btn.MouseButton1Up:Connect(function()
			tw(sc, {Scale=1.02}, 0.12);
		end);
		return btn, main, sub;
	end
	local loadBtn, loadMain, loadSub = makeBtn(165, Color3.fromRGB(90, 65, 200), ICONS.load, "btnLoad", "btnLoadSub");
	local buyBtn, buyMain, buySub = makeBtn(223, Color3.fromRGB(28, 140, 95), ICONS.key, "btnBuy", "btnBuySub");
	local webBtn, webMain, webSub = makeBtn(281, Color3.fromRGB(36, 28, 58), ICONS.web, "btnWeb", "btnWebSub");
	local function applyLang()
		title.Text = t("title");
		subtitle.Text = t("subtitle");
		status.Text = t("statusReady");
		loadMain.Text = t("btnLoad");
		loadSub.Text = t("btnLoadSub");
		buyMain.Text = t("btnBuy");
		buySub.Text = t("btnBuySub");
		webMain.Text = t("btnWeb");
		webSub.Text = t("btnWebSub");
		langBtn.Text = LANG;
	end
	langBtn.MouseButton1Click:Connect(function()
		LANG = ((LANG == "EN") and "ID") or "EN";
		tw(langBtn, {BackgroundColor3=Color3.fromRGB(48, 35, 80)}, 0.1);
		task.wait(0.07);
		tw(langBtn, {BackgroundColor3=Color3.fromRGB(28, 20, 48)}, 0.15);
		applyLang();
	end);
	local function closeLoader()
		tw(card, {Size=UDim2.fromOffset(0, 0),BackgroundTransparency=1}, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.In);
		tw(backdrop, {BackgroundTransparency=1}, 0.32);
		task.wait(0.35);
		gui:Destroy();
	end
	closeBtn.MouseButton1Click:Connect(closeLoader);
	buyBtn.MouseButton1Click:Connect(function()
		notify("VIP", t("notifBuy"), 2.3, Color3.fromRGB(85, 195, 135));
		task.wait(0.18);
		openBrowser(WEBSITE);
	end);
	webBtn.MouseButton1Click:Connect(function()
		openBrowser(WEBSITE);
	end);
	loadBtn.MouseButton1Click:Connect(function()
		loadBtn.Active = false;
		status.Text = t("statusFetch");
		status.TextColor3 = Color3.fromRGB(175, 145, 255);
		tw(fill, {Size=UDim2.new(0.4, 0, 1, 0)}, 0.55);
		local ok, err = pcall(function()
			local src = game:HttpGet(HUB_URL);
			tw(fill, {Size=UDim2.new(0.8, 0, 1, 0)}, 0.28);
			status.Text = t("statusExec");
			task.wait(0.1);
			local fn = loadstring(src);
			if not fn then
				error("loadstring failed");
			end
			fn();
		end);
		if ok then
			tw(fill, {Size=UDim2.new(1, 0, 1, 0)}, 0.2);
			status.Text = t("statusOK");
			status.TextColor3 = Color3.fromRGB(105, 215, 145);
			notify("HanxHub", t("notifSuccess"), 2.9, Color3.fromRGB(85, 195, 135));
			task.delay(1, closeLoader);
		else
			tw(fill, {Size=UDim2.new(0, 0, 1, 0)}, 0.25);
			status.Text = t("statusFail");
			status.TextColor3 = Color3.fromRGB(255, 115, 135);
			loadBtn.Active = true;
			notify(t("notifError"), tostring(err):sub(1, 38), 3.6, Color3.fromRGB(255, 100, 120));
		end
	end);
	task.spawn(function()
		tw(card, {Size=UDim2.fromOffset(310, 350),BackgroundTransparency=0.02}, 0.55, Enum.EasingStyle.Back);
	end);
end
createLoader();
notify("HanxHub", t("notifReady"), 3);
