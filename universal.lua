-- ENES HUB - UNIVERSAL sekmesi (Panel.lua yükler, tek başına çalıştırılmaz)

-- Yeni kart eklemek için listeden bir parçayı kopyalayıp değiştirmen yeterli:
--   Name, Description  karttaki yazılar
--   Image              banner resmi ("rbxassetid://..."), boşsa Icon + Colors kullanılır
--   Tag                sol üst etiket (istemiyorsan satırı sil)
--   Once               true ise aynı oyunda ikinci kez çalıştırılmaz
--   Script             çalıştırılacak kod, örn: [[loadstring(game:HttpGet("https://..."))()]]
--   Settings           AYARLAR tablosundaki isim; Execute'un soluna ayarlar butonu ekler
local SCRIPTS = {
	{
		Name = "Team ESP",
		Description = "Oyuncuları takım renginde, duvar arkasından gösterir.",
		Image = "",
		Icon = "👥",
		Colors = { Color3.fromRGB(252, 252, 254), Color3.fromRGB(196, 200, 212) },
		Once = true,
		Settings = "ESP",
		Script = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Enes03232/EnesHub/main/ENES%20HUB%20-%20TeamESP.lua"))()]],
	},
	{
		Name = "Aimbot",
		Description = "Nişanı en yakın oyuncuya kilitler.",
		Image = "",
		Icon = "🎯",
		Colors = { Color3.fromRGB(78, 78, 86), Color3.fromRGB(18, 18, 20) },
		Once = true,
		Settings = "Aimbot",
		Script = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Enes03232/EnesHub/main/ENES%20HUB%20-%20Aimbot.lua"))()]],
	},
	{
		Name = "Görünmezlik",
		Description = "Diğer oyuncular seni göremez. Tuşla ya da ekrandaki butonla aç / kapat.",
		Image = "",
		Icon = "👻",
		Colors = { Color3.fromRGB(246, 246, 250), Color3.fromRGB(176, 178, 190) },
		Once = true,
		Settings = "Invisible",
		Script = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Enes03232/EnesHub/main/ENES%20HUB%20-%20invisible.lua"))()]],
	},
}

------------------------------------------------------------------------
-- AYARLAR
------------------------------------------------------------------------
-- Scriptler bu değerleri her karede getgenv().EnesHubSettings içinden okur,
-- yani ayar değişince script yeniden açılmadan hemen uygulanır.
-- Tuşlar Enum adıyla saklanır (ör. "Z", "MouseButton2").
local DEFAULTS = {
	ESP = {
		Enabled = false,
		Key = "Z",
		Visibility = 50, -- % (50 = eski görünüm)
		MaxRange = 2000, -- stud (2000 = sınırsız)
		Snapline = false,
		TeamColorSnapline = true,
		Name = false,
		Distance = false,
		TeamFilter = false,
		Teams = {}, -- [takım adı] = true
		ThemeOn = false, -- ESP Teması açık mı
		Theme = "Okyanus", -- seçili skin
	},
	Aimbot = {
		Enabled = false,
		Key = "X",
		LockKey = "MouseButton2",
		LockDistance = 1000, -- stud (1000 = sınırsız)
		TargetPart = "Head",
		TeamFilter = false,
		Teams = {},
	},
	Invisible = {
		Enabled = false,
		Key = "G",
	},
}

local PARTS = {
	{ "Head", "Kafa" },
	{ "Torso", "Gövde" },
	{ "LeftArm", "Sol Kol" },
	{ "RightArm", "Sağ Kol" },
	{ "LeftLeg", "Sol Bacak" },
	{ "RightLeg", "Sağ Bacak" },
}

-- Her satır: { Type, Key, Title, Desc, ... }
local LAYOUT = {
	ESP = {
		Title = "ESP Ayarları",
		{ "switch", "Enabled", "ESP", "Tüm ESP sistemini açar veya kapatır." },
		{ "key", "Key", "ESP Tuşu", "Bu tuşla ESP açılıp kapanır." },
		{ "slider", "Visibility", "Görünürlük", "Highlight ve çizgilerin ne kadar belirgin olacağı.", 0, 100, "%" },
		{ "switch", "ThemeOn", "ESP Teması", "Açınca oyunculara desenli, hareketli skinler giydirilir." },
		{ "themes", "Theme", "Skinler", "Görünen oyuncuda desen, duvar arkasında tema rengi.", Show = "ThemeOn" },
		{ "slider", "MaxRange", "Görüntüleme Mesafesi", "Sadece bu mesafe içindeki oyuncuları gösterir.", 50, 2000, " stud", "Sınırsız" },
		{ "switch", "Snapline", "Snapline", "Ekranın alt ortasından oyuncuya çizgi çizer." },
		{ "switch", "TeamColorSnapline", "Takım Rengi Snapline", "Çizgi rengini oyuncunun takım rengi yapar." },
		{ "switch", "Name", "İsim ESP", "Oyuncunun ismini üzerinde gösterir." },
		{ "switch", "Distance", "Mesafe ESP", "Oyuncuya olan mesafeyi gösterir." },
		{ "switch", "TeamFilter", "Takım Filtresi", "Sadece seçili takımlardaki oyuncuları gösterir." },
		{ "teams", "Teams", "Gösterilecek Takımlar" },
	},
	Aimbot = {
		Title = "Aimbot Ayarları",
		{ "switch", "Enabled", "Aimbot", "Oyuncu hedefleme sistemini açar veya kapatır." },
		{ "key", "Key", "Aimbot Tuşu", "Bu tuşla aimbot açılıp kapanır." },
		{ "key", "LockKey", "Kilitlenme Tuşu", "Basılı tutunca hedefe kilitlenir.", true },
		{ "slider", "LockDistance", "Kilitlenme Mesafesi", "Aimbot'un en fazla hedefleyeceği mesafe.", 0, 1000, " stud", "Sınırsız" },
		{ "parts", "TargetPart", "Hedef Bölgesi", "Nişanın kilitleneceği vücut bölgesi." },
		{ "switch", "TeamFilter", "Takım Filtresi", "Sadece seçili takımlardaki oyuncuları hedefler." },
		{ "teams", "Teams", "Hedef Takımlar" },
	},
	Invisible = {
		Title = "Görünmezlik Ayarları",
		{ "key", "Key", "Görünmezlik Tuşu", "Bu tuşla görünmezlik açılıp kapanır." },
		{ "stop", "Görünmezlik", "Scripti Kapat", "Görünmezliği ve ekrandaki butonu tamamen kapatır." },
	},
}

local rgb = Color3.fromRGB
-- === SKIN KÜTÜPHANESİ (TeamESP scripti ile Universal.lua'da birebir aynı) ===
-- Base: arka plan renkleri (döner), Stripes: çizgi katmanları, Spots: benekler
-- Solid = true olanlar desensiz, sadece highlight rengiyle çalışır.
local SKINS = {
	{ Name = "Klasik", Solid = true, Base = { rgb(255, 95, 95), rgb(95, 150, 255), rgb(95, 220, 135) } },
	{ Name = "Neon", Solid = true, Base = { rgb(0, 255, 240), rgb(255, 0, 200) }, Spin = 90 },
	{ Name = "Altın", Solid = true, Base = { rgb(205, 145, 20), rgb(255, 215, 90), rgb(255, 248, 215) } },
	{ Name = "Kan Ayı", Solid = true, Base = { rgb(60, 0, 0), rgb(255, 25, 25), rgb(85, 0, 0) } },
	{ Name = "Hayalet", Solid = true, Base = { rgb(235, 235, 255), rgb(185, 195, 255), rgb(250, 250, 255) } },
	{
		Name = "Okyanus",
		Base = { rgb(0, 45, 130), rgb(0, 130, 195), rgb(50, 205, 250) },
		Stripes = { { Color = rgb(210, 245, 255), Count = 4, Angle = 12, Soft = true, Alpha = 0.55, Sway = 0.18 } },
		Spots = { Colors = { rgb(225, 250, 255) }, Count = 4, Size = { 0.08, 0.16 }, Alpha = 0.55, Ring = rgb(255, 255, 255), RingSize = 1.5, Move = "rise" },
		Edge = rgb(210, 245, 255),
	},
	{
		Name = "Lav",
		Base = { rgb(45, 0, 0), rgb(110, 12, 0) },
		Stripes = { { Color = rgb(255, 110, 0), Count = 3, Angle = 60, Width = 0.18, Alpha = 0.25, Sway = 0.1 } },
		Spots = { Colors = { rgb(255, 90, 0), rgb(255, 180, 30) }, Count = 5, Size = { 0.2, 0.4 }, Move = "pulse" },
		Wall = rgb(255, 70, 0),
		Edge = rgb(255, 210, 80),
	},
	{
		Name = "Galaksi",
		Base = { rgb(15, 8, 50), rgb(65, 20, 135), rgb(150, 40, 190), rgb(25, 20, 90) },
		Spots = { Colors = { rgb(255, 255, 255), rgb(200, 220, 255) }, Count = 6, Size = { 0.04, 0.09 }, Move = "twinkle" },
		Edge = rgb(220, 200, 255),
	},
	{
		Name = "Leopar",
		Base = { rgb(225, 160, 60), rgb(245, 200, 115) },
		Spots = { Colors = { rgb(165, 105, 35) }, Count = 5, Size = { 0.18, 0.28 }, Ring = rgb(35, 20, 8), RingSize = 3, Move = "none" },
		Wall = rgb(230, 165, 60),
		Edge = rgb(60, 35, 10),
	},
	{
		Name = "Dalmaçyalı",
		Base = { rgb(250, 250, 250) },
		Spots = { Colors = { rgb(20, 20, 22) }, Count = 5, Size = { 0.12, 0.26 }, Move = "none" },
		Wall = rgb(240, 240, 240),
		Edge = rgb(20, 20, 22),
	},
	{
		Name = "Zebra",
		Base = { rgb(250, 250, 250) },
		Stripes = { { Color = rgb(15, 15, 18), Count = 4, Angle = 70, Width = 0.45, Sway = 0.05 } },
		Wall = rgb(235, 235, 235),
		Edge = rgb(15, 15, 18),
	},
	{
		Name = "Kaplan",
		Base = { rgb(255, 130, 20), rgb(255, 170, 60) },
		Stripes = { { Color = rgb(20, 10, 5), Count = 4, Angle = 80, Width = 0.3, Sway = 0.05 } },
		Wall = rgb(255, 140, 30),
		Edge = rgb(30, 15, 5),
	},
	{
		Name = "Kamuflaj",
		Base = { rgb(85, 105, 50) },
		Spots = { Colors = { rgb(55, 70, 32), rgb(140, 128, 88), rgb(38, 42, 28) }, Count = 6, Size = { 0.25, 0.45 }, Move = "none" },
		Wall = rgb(90, 110, 55),
		Edge = rgb(160, 150, 100),
	},
	{
		Name = "Puantiyeli",
		Base = { rgb(255, 115, 165), rgb(255, 160, 200) },
		Spots = { Colors = { rgb(255, 255, 255) }, Count = 5, Size = { 0.12, 0.16 } },
		Edge = rgb(255, 255, 255),
	},
	{
		Name = "Ekose",
		Base = { rgb(185, 25, 35) },
		Stripes = {
			{ Color = rgb(40, 0, 5), Count = 3, Angle = 0, Width = 0.35, Alpha = 0.4 },
			{ Color = rgb(40, 0, 5), Count = 3, Angle = 90, Width = 0.35, Alpha = 0.4 },
			{ Color = rgb(255, 230, 150), Count = 3, Angle = 0, Width = 0.08, Alpha = 0.3 },
		},
		Wall = rgb(185, 25, 35),
		Edge = rgb(255, 230, 150),
	},
	{
		Name = "Matrix",
		Base = { rgb(0, 12, 2) },
		Stripes = { { Color = rgb(0, 255, 70), Count = 4, Angle = 0, Width = 0.12, Alpha = 0.45 } },
		Spots = { Colors = { rgb(120, 255, 140), rgb(0, 200, 50) }, Count = 6, Size = { 0.05, 0.09 }, Shape = "square", Move = "fall" },
		Wall = rgb(0, 200, 60),
		Edge = rgb(0, 255, 70),
	},
	{
		Name = "Buz",
		Base = { rgb(140, 210, 255), rgb(230, 248, 255) },
		Spots = { Colors = { rgb(255, 255, 255) }, Count = 4, Size = { 0.15, 0.28 }, Alpha = 0.35, Shape = "diamond", Move = "twinkle" },
		Edge = rgb(255, 255, 255),
	},
	{
		Name = "Zehir",
		Base = { rgb(15, 90, 15), rgb(85, 195, 30) },
		Spots = { Colors = { rgb(180, 255, 80) }, Count = 5, Size = { 0.08, 0.18 }, Alpha = 0.4, Ring = rgb(220, 255, 140), RingSize = 1.5, Move = "rise" },
		Edge = rgb(200, 255, 60),
	},
	{
		Name = "Kuzey Işıkları",
		Base = { rgb(8, 18, 40), rgb(18, 38, 70) },
		Stripes = {
			{ Color = rgb(40, 255, 160), Count = 2, Angle = -20, Soft = true, Alpha = 0.35, Sway = 0.2, Speed = 0.6 },
			{ Color = rgb(180, 90, 255), Count = 2, Angle = 25, Soft = true, Alpha = 0.45, Sway = 0.2, Speed = 0.5 },
		},
		Wall = rgb(40, 230, 170),
		Edge = rgb(170, 255, 220),
	},
	{
		Name = "Gökkuşağı",
		Base = { rgb(255, 70, 70), rgb(255, 200, 50), rgb(70, 220, 110), rgb(70, 150, 255), rgb(190, 80, 255) },
		Spin = 90,
		Edge = rgb(255, 255, 255),
	},
	{
		Name = "Sakura",
		Base = { rgb(255, 185, 210), rgb(255, 225, 235) },
		Spots = { Colors = { rgb(255, 255, 255), rgb(255, 130, 175) }, Count = 5, Size = { 0.07, 0.12 }, Move = "fall" },
		Edge = rgb(255, 120, 170),
	},
	{
		Name = "Gün Batımı",
		Base = { rgb(255, 95, 60), rgb(255, 160, 70), rgb(230, 70, 140), rgb(120, 60, 180) },
		Spots = { Colors = { rgb(255, 225, 130) }, Count = 1, Size = { 0.45, 0.55 }, Alpha = 0.35, Move = "pulse" },
		Edge = rgb(255, 215, 150),
	},
}
local SKIN_BY_NAME = {}
for _, sk in ipairs(SKINS) do
	SKIN_BY_NAME[sk.Name] = sk
end

-- Bir yüzeye (Frame / SurfaceGui) skin çizer; döndürdüğü fonksiyon animasyonu yürütür
-- lite = küçük parçalar için sadece arka plan (performans)
local function buildSkin(parent, spec, seed, z, lite)
	z = z or 1
	local rnd = Random.new(seed)
	local anims = {}
	local root = Instance.new("Frame")
	root.Name = "Skin"
	root.Size = UDim2.fromScale(1, 1)
	root.BorderSizePixel = 0
	root.ClipsDescendants = true
	root.ZIndex = z
	root.BackgroundColor3 = Color3.new(1, 1, 1)
	local base = spec.Base
	if #base > 1 then
		local keys = {}
		for i, c in ipairs(base) do
			keys[i] = ColorSequenceKeypoint.new((i - 1) / #base, c)
		end
		keys[#keys + 1] = ColorSequenceKeypoint.new(1, base[1])
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(keys)
		local r0, spin = rnd:NextNumber(0, 360), spec.Spin or 22
		g.Rotation = r0
		g.Parent = root
		table.insert(anims, function(t)
			g.Rotation = (r0 + t * spin) % 360
		end)
	else
		root.BackgroundColor3 = base[1]
	end
	if not lite then
		for _, st in ipairs(spec.Stripes or {}) do
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(0.5, 0.5)
			f.Size = UDim2.fromScale(1.6, 1.6)
			f.BorderSizePixel = 0
			f.BackgroundColor3 = st.Color
			f.BackgroundTransparency = st.Alpha or 0
			f.ZIndex = z + 1
			f.Parent = root
			local n = math.min(st.Count or 3, st.Soft and 6 or 4)
			local h = (st.Width or 0.45) / (2 * n)
			local kp = { NumberSequenceKeypoint.new(0, 1) }
			for i = 0, n - 1 do
				local c = (i + 0.5) / n
				if st.Soft then
					table.insert(kp, NumberSequenceKeypoint.new(c - h, 1))
					table.insert(kp, NumberSequenceKeypoint.new(c, 0))
					table.insert(kp, NumberSequenceKeypoint.new(c + h, 1))
				else
					table.insert(kp, NumberSequenceKeypoint.new(c - h, 1))
					table.insert(kp, NumberSequenceKeypoint.new(c - h + 0.003, 0))
					table.insert(kp, NumberSequenceKeypoint.new(c + h - 0.003, 0))
					table.insert(kp, NumberSequenceKeypoint.new(c + h, 1))
				end
			end
			table.insert(kp, NumberSequenceKeypoint.new(1, 1))
			local g = Instance.new("UIGradient")
			g.Rotation = st.Angle or 0
			g.Transparency = NumberSequence.new(kp)
			g.Parent = f
			if st.Sway then
				local sp, ph = st.Speed or 0.8, rnd:NextNumber(0, 6.28)
				table.insert(anims, function(t)
					f.Position = UDim2.fromScale(0.5 + math.sin(t * sp + ph) * st.Sway, 0.5 + math.cos(t * sp * 0.7 + ph) * st.Sway * 0.5)
				end)
			end
		end
		local sp = spec.Spots
		if sp then
			for _ = 1, sp.Count do
				local s = Instance.new("Frame")
				local size = rnd:NextNumber(sp.Size[1], sp.Size[2])
				local x, y = rnd:NextNumber(0.12, 0.88), rnd:NextNumber(0.08, 0.92)
				local a0 = sp.Alpha or 0
				s.AnchorPoint = Vector2.new(0.5, 0.5)
				s.Position = UDim2.fromScale(x, y)
				s.Size = UDim2.fromScale(size, size)
				s.BorderSizePixel = 0
				s.BackgroundColor3 = sp.Colors[rnd:NextInteger(1, #sp.Colors)]
				s.BackgroundTransparency = a0
				s.ZIndex = z + 2
				s.Parent = root
				Instance.new("UIAspectRatioConstraint").Parent = s
				if sp.Shape == "diamond" then
					s.Rotation = 45
				elseif sp.Shape ~= "square" then
					local c = Instance.new("UICorner")
					c.CornerRadius = UDim.new(1, 0)
					c.Parent = s
				end
				if sp.Ring then
					local k = Instance.new("UIStroke")
					k.Color = sp.Ring
					k.Thickness = sp.RingSize or 3
					k.Parent = s
				end
				local ph = rnd:NextNumber(0, 6.28)
				if sp.Move == "rise" or sp.Move == "fall" then
					local spd = rnd:NextNumber(0.08, 0.18) * (sp.Move == "rise" and -1 or 1)
					table.insert(anims, function(t)
						s.Position = UDim2.fromScale(x + math.sin(t + ph) * 0.05, (y + t * spd) % 1.2 - 0.1)
					end)
				elseif sp.Move == "twinkle" then
					table.insert(anims, function(t)
						s.BackgroundTransparency = a0 + (1 - a0) * (math.sin(t * 3 + ph) * 0.5 + 0.5) ^ 2
					end)
				elseif sp.Move == "pulse" then
					table.insert(anims, function(t)
						local k = math.sin(t * 2 + ph) * 0.5 + 0.5
						s.Size = UDim2.fromScale(size * (0.8 + 0.35 * k), size * (0.8 + 0.35 * k))
						s.BackgroundTransparency = a0 + 0.35 * (1 - k)
					end)
				elseif sp.Move ~= "none" then
					table.insert(anims, function(t)
						s.Position = UDim2.fromScale(x + math.sin(t * 0.8 + ph) * 0.03, y + math.cos(t * 0.6 + ph) * 0.03)
					end)
				end
			end
		end
	end
	root.Parent = parent
	return root, function(t)
		for _, fn in ipairs(anims) do
			fn(t)
		end
	end
end
-- === SKIN KÜTÜPHANESİ SONU ===

local SAVE_FILE = "EnesHUB/UniversalAyarlar.json"

return function(hub, page)
	local new, label, corner, round, stroke = hub.new, hub.label, hub.corner, hub.round, hub.stroke
	local glassEdge, glassFill, padding, tween = hub.glassEdge, hub.glassFill, hub.padding, hub.tween
	local pressable, isPress, track, makeSwitch = hub.pressable, hub.isPress, hub.track, hub.makeSwitch
	local THEME, WHITE, BLACK = hub.THEME, hub.WHITE, hub.BLACK
	local UserInputService = game:GetService("UserInputService")
	local HttpService = game:GetService("HttpService")
	local TeamsService = game:GetService("Teams")

	-- Ayarları ortak tabloya yükle (eksik olanlar varsayılanla dolar)
	local env = (getgenv and getgenv()) or _G
	env.EnesHubSettings = env.EnesHubSettings or {}
	local settings = env.EnesHubSettings
	-- Önceki sürümün bu oyunda kalan değerleri: yeni varsayılanlara dön
	-- (tablo silinmez, açık scriptler aynı tabloyu okumaya devam eder)
	if settings.Version ~= 2 then
		for group in pairs(DEFAULTS) do
			local s = settings[group]
			if type(s) == "table" then
				local enabled = s.Enabled
				table.clear(s)
				s.Enabled = enabled
			end
		end
		settings.Version = 2
	end

	local saved = {}
	pcall(function()
		if isfile and isfile(SAVE_FILE) then
			saved = HttpService:JSONDecode(readfile(SAVE_FILE))
		end
	end)
	for group, defaults in pairs(DEFAULTS) do
		settings[group] = settings[group] or {}
		local s = settings[group]
		for k, v in pairs(defaults) do
			if s[k] == nil then
				local fromFile = nil
				if type(saved[group]) == "table" then
					fromFile = saved[group][k]
				end
				if k ~= "Enabled" and fromFile ~= nil and type(fromFile) == type(v) then
					s[k] = fromFile
				elseif type(v) == "table" then
					s[k] = {}
				else
					s[k] = v
				end
			end
		end
	end

	local saveQueued = false
	local function save()
		if saveQueued or not writefile then
			return
		end
		saveQueued = true
		task.delay(0.5, function()
			saveQueued = false
			pcall(function()
				if makefolder and isfolder and not isfolder("EnesHUB") then
					makefolder("EnesHUB")
				end
				local out = {}
				for group in pairs(DEFAULTS) do
					out[group] = {}
					for k, v in pairs(settings[group]) do
						if k ~= "Enabled" then
							out[group][k] = v
						end
					end
				end
				writefile(SAVE_FILE, HttpService:JSONEncode(out))
			end)
		end)
	end

	local function keyName(v)
		if v == "MouseButton1" then
			return "Sol Tık"
		elseif v == "MouseButton2" then
			return "Sağ Tık"
		end
		return v
	end

	--------------------------------------------------------------------
	-- AYAR PANELİ (ana panelin hemen sağında, panelle birlikte hareket eder)
	--------------------------------------------------------------------
	local Z = 1
	local SIDE_W, GAP = 320, 14
	local WIN_W, WIN_H = hub.WIN_W, hub.WIN_H
	local sheet = new("Frame", {
		Parent = hub.holder,
		Name = "AyarPaneli",
		AnchorPoint = Vector2.new(0.5, 0.5), -- çark butonundan büyüyüp ona geri küçülür
		Size = UDim2.fromOffset(SIDE_W, WIN_H),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = THEME.GlassTransparency,
		Visible = false,
		ZIndex = 5, -- büyürken panelin üstünden geçer
	}, {
		corner(28),
		glassEdge(0, 1.6),
		new("UIGradient", {
			Rotation = 60,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0.22),
				NumberSequenceKeypoint.new(1, 0.05),
			}),
		}),
	})

	local sheetScale = new("UIScale", { Parent = sheet })
	-- 0 = çarkın içinde, 1 = panelin sağında açık (yay biraz taşar, canlı durur)
	local grow = hub.newSpring(190, 19, 0)
	local gearOf = {} -- [grup] = çark butonu
	local spinGear = {} -- [grup] = çarkı döndüren fonksiyon
	local fromGroup = nil -- küçülürken hangi çarka döneceği

	local sheetTitle = label({
		Parent = sheet,
		Position = UDim2.fromOffset(22, 16),
		Size = UDim2.new(1, -80, 0, 30),
		TextSize = 20,
		Font = THEME.FontBold,
		ZIndex = Z + 1,
	})
	-- Kapat: yuvarlak cam buton, içinde çizgilerle çarpı
	local doneBtn = new("TextButton", {
		Parent = sheet,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -34, 0, 31),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.3,
		AutoButtonColor = false,
		Text = "",
		ZIndex = Z + 1,
	}, { round(), glassEdge(0, 1.4) })
	pressable(doneBtn)
	for _, r in ipairs({ 45, -45 }) do
		new("Frame", {
			Parent = doneBtn,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(13, 2),
			Rotation = r,
			BackgroundColor3 = THEME.Text,
			BorderSizePixel = 0,
			ZIndex = Z + 2,
		}, { round() })
	end
	local scroll = new("ScrollingFrame", {
		Parent = sheet,
		Position = UDim2.fromOffset(0, 58),
		Size = UDim2.new(1, 0, 1, -62),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = BLACK,
		ScrollBarImageTransparency = 0.75,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = Z + 1,
	}, {
		padding(4, 14, 14, 14),
		new("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	-- Açıkken her karede çalışacaklar (ör. tuşla açılan ESP'yi düğmede göstermek)
	local live = {}
	local capture = nil -- tuş bekleyen buton
	local sliding = nil -- sürüklenen kaydırıcı

	local function row(order, height, title, desc)
		local f = new("Frame", {
			Parent = scroll,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, height),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = THEME.CardTransparency,
			ZIndex = Z + 1,
		}, { corner(18), glassEdge(), glassFill() })
		label({
			Parent = f,
			Position = UDim2.fromOffset(16, desc and 12 or 0),
			Size = UDim2.new(1, -190, 0, desc and 20 or height),
			Text = title,
			TextSize = 15,
			Font = THEME.FontBold,
			ZIndex = Z + 2,
		})
		if desc then
			label({
				Parent = f,
				Position = UDim2.fromOffset(16, 32),
				Size = UDim2.new(1, -150, 0, 30),
				Text = desc,
				TextSize = 12,
				TextColor3 = THEME.SubText,
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = Z + 2,
			})
		end
		return f
	end

	local function glassButton(parent, text, width)
		local b = new("TextButton", {
			Parent = parent,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(width, 32),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.3,
			AutoButtonColor = false,
			Text = text,
			TextColor3 = THEME.Text,
			TextSize = 13,
			Font = THEME.FontBold,
			ZIndex = Z + 3,
		}, { round(), glassEdge(0, 1.4) })
		pressable(b)
		return b
	end

	-- Onay işareti: iki çizgi (✓ karakteri Roblox'ta bozuk çıkabiliyor)
	local function checkMark(parent)
		local holder = new("Frame", {
			Parent = parent,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = Z + 4,
		})
		new("Frame", {
			Parent = holder,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, -4, 0.5, 2),
			Size = UDim2.fromOffset(7, 2.5),
			Rotation = 45,
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			ZIndex = Z + 4,
		}, { round() })
		new("Frame", {
			Parent = holder,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 2, 0.5, 0),
			Size = UDim2.fromOffset(12, 2.5),
			Rotation = -50,
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			ZIndex = Z + 4,
		}, { round() })
		return holder
	end

	local builders = {}

	function builders.switch(s, item, order)
		local f = row(order, 70, item[3], item[4])
		local holder = new("Frame", {
			Parent = f,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -16, 0.5, 0),
			Size = UDim2.fromOffset(50, 30),
			BackgroundTransparency = 1,
			ZIndex = Z + 2,
		})
		local shown = s[item[2]]
		local set = makeSwitch(holder, shown, function(v)
			shown = v
			s[item[2]] = v
			save()
		end)
		for _, d in ipairs(holder:GetDescendants()) do
			if d:IsA("GuiObject") then
				d.ZIndex = Z + 3
			end
		end
		table.insert(live, function()
			if s[item[2]] ~= shown then -- tuşla değiştirildiyse düğme de değişsin
				shown = s[item[2]]
				set(shown, true)
			end
		end)
	end

	function builders.key(s, item, order)
		local f = row(order, 70, item[3], item[4])
		local b = glassButton(f, keyName(s[item[2]]), 120)
		b.Position = UDim2.new(1, -76, 0.5, 0)
		b.MouseButton1Click:Connect(function()
			if capture and capture.Button ~= b then
				capture.Cancel()
			end
			b.Text = "Bir tuşa bas..."
			env.EnesHubCapturing = true -- scriptler bu sırada kendi tuşlarına tepki vermesin
			capture = {
				Button = b,
				Mouse = item[5],
				Set = function(v)
					task.defer(function() env.EnesHubCapturing = false end)
					s[item[2]] = v
					b.Text = keyName(v)
					save()
				end,
				Cancel = function()
					task.defer(function() env.EnesHubCapturing = false end)
					b.Text = keyName(s[item[2]])
				end,
			}
		end)
	end

	-- Çalışan scripti kapatır (script kendini EnesHubStop["kart adı"] ile kaydeder)
	function builders.stop(s, item, order)
		local f = row(order, 70, item[3], item[4])
		local b = new("TextButton", {
			Parent = f,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -66, 0.5, 0),
			Size = UDim2.fromOffset(100, 32),
			BackgroundColor3 = THEME.Primary,
			AutoButtonColor = false,
			Text = "Kapat",
			TextColor3 = WHITE,
			TextSize = 13,
			Font = THEME.FontBold,
			ZIndex = Z + 3,
		}, { round() })
		pressable(b)
		local running = nil
		local function paint()
			local now = env.EnesHubStop and env.EnesHubStop[item[2]] ~= nil
			if now ~= running then
				running = now
				b.Text = now and "Kapat" or "Kapalı"
				tween(b, 0.2, {
					BackgroundColor3 = now and THEME.Primary or WHITE,
					BackgroundTransparency = now and 0 or 0.3,
					TextColor3 = now and WHITE or THEME.SubText,
				})
			end
		end
		paint()
		table.insert(live, paint) -- script açılınca / kapanınca buton da değişsin
		b.MouseButton1Click:Connect(function()
			local stop = env.EnesHubStop and env.EnesHubStop[item[2]]
			if not stop then
				hub.notify(item[2], "Script zaten kapalı.", THEME.Orange)
				return
			end
			local ok, err = pcall(stop)
			env.EnesHubStop[item[2]] = nil
			if ok then
				hub.notify(item[2], "Script kapatıldı. Execute ile tekrar açabilirsin.", THEME.Green)
			else
				hub.notify(item[2], "Kapatılamadı: " .. tostring(err), THEME.Red)
			end
			paint()
		end)
	end

	function builders.slider(s, item, order)
		local minV, maxV, suffix = item[5], item[6], item[7]
		local f = row(order, 92, item[3], item[4])
		local valueLabel = label({
			Parent = f,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 12),
			Size = UDim2.fromOffset(110, 20),
			TextSize = 14,
			Font = THEME.FontBold,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = Z + 2,
		})
		local bar = new("TextButton", {
			Parent = f,
			Position = UDim2.new(0, 16, 1, -26),
			Size = UDim2.new(1, -32, 0, 22),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = Z + 2,
		})
		local trackF = new("Frame", {
			Parent = bar,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 0.88,
			ZIndex = Z + 2,
		}, { round() })
		local fill = new("Frame", {
			Parent = trackF,
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = THEME.Primary,
			ZIndex = Z + 3,
		}, { round() })
		local knob = new("Frame", {
			Parent = bar,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = WHITE,
			ZIndex = Z + 4,
		}, { round(), stroke(BLACK, 0.85, 1) })
		local knobScale = new("UIScale", { Parent = knob })

		local function show(v)
			local a = (v - minV) / (maxV - minV)
			fill.Size = UDim2.fromScale(a, 1)
			knob.Position = UDim2.fromScale(a, 0.5)
			valueLabel.Text = (item[8] and v >= maxV) and item[8] or tostring(v) .. suffix
		end
		show(s[item[2]])

		local function setFromX(x)
			local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
			local v = math.floor(minV + (maxV - minV) * a + 0.5)
			if v ~= s[item[2]] then
				s[item[2]] = v
				show(v)
			end
		end
		bar.InputBegan:Connect(function(input)
			if isPress(input) then
				sliding = {
					Input = input,
					Move = setFromX,
					Done = function()
						tween(knobScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
						save()
					end,
				}
				tween(knobScale, 0.15, { Scale = 1.2 })
				setFromX(input.Position.X)
			end
		end)
	end

	function builders.parts(s, item, order)
		local f = row(order, 150, item[3], item[4])
		local grid = new("Frame", {
			Parent = f,
			Position = UDim2.new(0, 16, 0, 60),
			Size = UDim2.new(1, -32, 0, 76),
			BackgroundTransparency = 1,
			ZIndex = Z + 2,
		}, {
			new("UIGridLayout", {
				CellSize = UDim2.new(1 / 3, -6, 0, 34),
				CellPadding = UDim2.fromOffset(8, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		local buttons = {}
		local function paint()
			for id, b in pairs(buttons) do
				local on = s[item[2]] == id
				tween(b, 0.2, {
					BackgroundColor3 = on and THEME.Primary or WHITE,
					BackgroundTransparency = on and 0 or 0.3,
					TextColor3 = on and WHITE or THEME.Text,
				})
			end
		end
		for i, p in ipairs(PARTS) do
			local b = new("TextButton", {
				Parent = grid,
				LayoutOrder = i,
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 0.3,
				AutoButtonColor = false,
				Text = p[2],
				TextColor3 = THEME.Text,
				TextSize = 13,
				Font = THEME.FontBold,
				ZIndex = Z + 3,
			}, { round(), glassEdge(0, 1.2) })
			buttons[p[1]] = b
			b.MouseButton1Click:Connect(function()
				s[item[2]] = p[1]
				paint()
				save()
			end)
		end
		paint()
	end

	-- Skin seçici: "ESP Teması" açılınca aşağı doğru açılır, kutucuklarda desen canlı oynar
	function builders.themes(s, item, order)
		local COLS, CELL, GAP = 3, 58, 8
		local rows = math.ceil(#SKINS / COLS)
		local fullH = 70 + rows * (CELL + GAP)
		local f = row(order, fullH, item[3], item[4])
		f.ClipsDescendants = true
		local desc
		for _, c in ipairs(f:GetChildren()) do
			if c:IsA("TextLabel") and c.Text == item[4] then
				desc = c
			end
		end
		local grid = new("Frame", {
			Parent = f,
			Position = UDim2.fromOffset(14, 66),
			Size = UDim2.new(1, -28, 0, rows * (CELL + GAP)),
			BackgroundTransparency = 1,
			ZIndex = Z + 2,
		}, {
			new("UIGridLayout", {
				CellSize = UDim2.new(1 / COLS, -6, 0, CELL),
				CellPadding = UDim2.fromOffset(GAP, GAP),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		local tiles, anims = {}, {}
		local function paint()
			for name, t in pairs(tiles) do
				local on = s[item[2]] == name
				tween(t.Stroke, 0.2, {
					Color = on and THEME.Text or WHITE,
					Thickness = on and 2.5 or 1.2,
					Transparency = on and 0 or 0.2,
				})
				t.Check.Visible = on
			end
		end
		for i, sk in ipairs(SKINS) do
			local b = new("TextButton", {
				Parent = grid,
				LayoutOrder = i,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = Z + 3,
			})
			local skin, anim = buildSkin(b, sk, i * 13, Z + 3)
			corner(14).Parent = skin
			table.insert(anims, anim)
			local st = new("UIStroke", {
				Parent = skin,
				Color = WHITE,
				Thickness = 1.2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			})
			-- İsim: her desende okunsun diye koyu yarı saydam kapsül
			new("TextLabel", {
				Parent = b,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -5),
				Size = UDim2.new(1, -10, 0, 17),
				BackgroundColor3 = BLACK,
				BackgroundTransparency = 0.45,
				Text = sk.Name,
				TextSize = 11,
				Font = THEME.FontBold,
				TextColor3 = WHITE,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = Z + 7,
			}, { round() })
			-- Seçili işareti: koyu yuvarlak içinde beyaz tik
			local check = new("Frame", {
				Parent = b,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -5, 0, 5),
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = THEME.Text,
				Visible = false,
				ZIndex = Z + 7,
			}, { round() })
			local lines = checkMark(check):GetChildren()
			lines[1].Size = UDim2.fromOffset(5, 2)
			lines[1].Position = UDim2.new(0.5, -3, 0.5, 1)
			lines[2].Size = UDim2.fromOffset(8, 2)
			lines[2].Position = UDim2.new(0.5, 1.5, 0.5, -0.5)
			for _, l in ipairs(check:GetDescendants()) do
				if l:IsA("GuiObject") then
					l.ZIndex = Z + 8
				end
			end
			tiles[sk.Name] = { Stroke = st, Check = check }
			b.MouseButton1Click:Connect(function()
				s[item[2]] = sk.Name
				paint()
				save()
			end)
		end
		paint()

		-- "ESP Teması" kapalıyken gizli; açılınca yumuşakça aşağı açılır
		local shown = s[item.Show] == true
		f.Visible = shown
		f.Size = UDim2.new(1, 0, 0, shown and fullH or 0)
		local token = 0
		table.insert(live, function()
			local want = s[item.Show] == true
			if want ~= shown then
				shown = want
				token = token + 1
				local my = token
				if want then
					f.Visible = true
					tween(f, 0.35, { Size = UDim2.new(1, 0, 0, fullH) })
				else
					tween(f, 0.25, { Size = UDim2.new(1, 0, 0, 0) })
					task.delay(0.26, function()
						if token == my then
							f.Visible = false
						end
					end)
				end
			end
			if shown then
				local t = os.clock()
				for _, a in ipairs(anims) do
					a(t)
				end
				-- Eski ESP scripti açıksa skinleri göstermez: uyar
				local old = env.EnesHubStop and env.EnesHubStop["Team ESP"] and env.EnesHubESPVersion ~= 3
				if desc then
					desc.Text = old and "Eski ESP açık: Execute > Yeniden çalıştır ile güncelle." or item[4]
					desc.TextColor3 = old and THEME.Orange or THEME.SubText
				end
			end
		end)
	end
	function builders.teams(s, item, order, group)
		local teams = TeamsService:GetTeams()
		local f = row(order, 0, item[3])
		f.AutomaticSize = Enum.AutomaticSize.Y
		f:FindFirstChildOfClass("TextLabel").Size = UDim2.new(1, -32, 0, 44)
		local listF = new("Frame", {
			Parent = f,
			Position = UDim2.fromOffset(12, 44),
			Size = UDim2.new(1, -24, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = Z + 2,
		}, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }), padding(0, 12, 0, 0) })

		if #teams == 0 then
			label({
				Parent = listF,
				Size = UDim2.new(1, 0, 0, 24),
				Text = "Bu oyunda takım yok.",
				TextSize = 13,
				TextColor3 = THEME.SubText,
				ZIndex = Z + 2,
			})
		end
		for i, team in ipairs(teams) do
			local r = new("TextButton", {
				Parent = listF,
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = Z + 2,
			})
			new("Frame", {
				Parent = r,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 6, 0.5, 0),
				Size = UDim2.fromOffset(12, 12),
				BackgroundColor3 = team.TeamColor.Color,
				ZIndex = Z + 3,
			}, { round(), stroke(BLACK, 0.85, 1) })
			label({
				Parent = r,
				Position = UDim2.fromOffset(28, 0),
				Size = UDim2.new(1, -70, 1, 0),
				Text = team.Name,
				TextSize = 14,
				Font = THEME.FontMedium,
				ZIndex = Z + 3,
			})
			local box = new("Frame", {
				Parent = r,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -4, 0.5, 0),
				Size = UDim2.fromOffset(24, 24),
				BackgroundColor3 = WHITE,
				ZIndex = Z + 3,
			}, { corner(8), stroke(BLACK, 0.8, 1) })
			local mark = checkMark(box)
			local function paint()
				local on = s[item[2]][team.Name] == true
				tween(box, 0.2, {
					BackgroundColor3 = on and THEME.Primary or WHITE,
					BackgroundTransparency = on and 0 or 0.3,
				})
				mark.Visible = on
			end
			paint()
			r.MouseButton1Click:Connect(function()
				local map = s[item[2]]
				map[team.Name] = not map[team.Name] or nil
				paint()
				save()
			end)
		end
		-- Takım filtresi kapalıyken liste soluk durur
		local function dim()
			local off = not s.TeamFilter
			for _, d in ipairs(listF:GetDescendants()) do
				if d:IsA("TextLabel") then
					d.TextTransparency = off and 0.5 or 0
				end
			end
		end
		dim()
		local last = s.TeamFilter
		table.insert(live, function()
			if s.TeamFilter ~= last then
				last = s.TeamFilter
				dim()
			end
		end)
	end

	local openGroup = nil

	local function closeSettings(instant)
		if not openGroup then
			return
		end
		if spinGear[openGroup] then
			spinGear[openGroup](-1)
		end
		openGroup = nil
		if capture then
			capture.Cancel()
			capture = nil
		end
		sliding = nil
		table.clear(live)
		grow.Goal = 0
		if instant then
			grow.X, grow.V = 0, 0
			sheet.Visible = false
		end
	end

	local function openSettings(group)
		if openGroup == group then
			closeSettings() -- aynı çarka tekrar basınca kapanır
			return
		end
		local wasOpen = openGroup ~= nil
		if wasOpen then
			if capture then
				capture.Cancel()
				capture = nil
			end
			sliding = nil
			table.clear(live)
		end
		openGroup = group
		fromGroup = group
		if spinGear[group] then
			spinGear[group](1)
		end
		local layout = LAYOUT[group]
		local s = settings[group]
		sheetTitle.Text = layout.Title
		for _, c in ipairs(scroll:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		for i, item in ipairs(layout) do
			builders[item[1]](s, item, i, group)
		end
		scroll.CanvasPosition = Vector2.zero

		sheet.Visible = true
		grow.Goal = 1
		if wasOpen then
			grow.V = grow.V - 4 -- diğer ayardan geçiş: hafifçe nefes alır
		end
	end
	doneBtn.MouseButton1Click:Connect(function()
		closeSettings()
	end)
	-- Hub küçülünce kapanır (sekme değişimi aşağıda her karede kontrol ediliyor)
	hub.holder:GetPropertyChangedSignal("Visible"):Connect(function()
		if not hub.holder.Visible then
			closeSettings(true)
		end
	end)
	if hub.onClose then
		hub.onClose(function()
			closeSettings(true)
		end)
	end
	track(UserInputService.InputBegan:Connect(function(input)
		if not capture then
			return
		end
		local t = input.UserInputType
		if t == Enum.UserInputType.Keyboard then
			local c = capture
			capture = nil
			if input.KeyCode == Enum.KeyCode.Escape then
				c.Cancel()
			else
				c.Set(input.KeyCode.Name)
			end
		elseif capture.Mouse and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2) then
			-- Sol tık butonun kendisine basmak da olabilir: bir sonraki karede karar ver
			local c = capture
			task.defer(function()
				if capture == c then
					capture = nil
					c.Set(t.Name)
				end
			end)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if sliding and (input == sliding.Input or input.UserInputType == Enum.UserInputType.MouseMovement) then
			sliding.Move(input.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if sliding and (input == sliding.Input or input.UserInputType == Enum.UserInputType.MouseButton1) then
			sliding.Done()
			sliding = nil
		end
	end))
	-- Çarkın merkezi, panelin kendi ölçeğinde (ekran küçültmesi hesaba katılır)
	local function gearCenter()
		local g = fromGroup and gearOf[fromGroup]
		if not g then
			return Vector2.new(WIN_W, WIN_H / 2)
		end
		local scale = math.max(hub.viewportScale.Scale, 0.01)
		return (g.AbsolutePosition + g.AbsoluteSize / 2 - hub.holder.AbsolutePosition) / scale
	end

	track(game:GetService("RunService").RenderStepped:Connect(function(dt)
		if sheet.Visible then
			hub.stepSpring(grow, math.min(dt, 1 / 30))
			local p = grow.X
			if grow.Goal == 0 and p < 0.03 and math.abs(grow.V) < 1 then
				sheet.Visible = false
			end
			-- Panel sürüklenirken esner: ayar paneli sağ kenarı takip eder, içine girmez
			local jelly = hub.jelly
			local edge = WIN_W + jelly.X.X + jelly.W.X / 2
			local openPos = Vector2.new(edge + GAP + SIDE_W / 2, WIN_H / 2)
			local from = gearCenter()
			local pos = from + (openPos - from) * p
			sheet.Position = UDim2.fromOffset(pos.X, pos.Y)
			sheetScale.Scale = math.max(0.04, math.min(p, 1.06))
			-- Küçükken neredeyse şeffaf, açıldıkça cam olur
			local a = math.clamp(p * 1.6, 0, 1)
			sheet.BackgroundTransparency = 1 - (1 - THEME.GlassTransparency) * a
		end
		if openGroup and not page.Visible then
			closeSettings() -- başka sekmeye geçildi
		end
		if openGroup then
			for _, fn in ipairs(live) do
				fn()
			end
		end
	end))

	--------------------------------------------------------------------
	-- KARTLAR + AYARLAR BUTONU (Execute'un solunda)
	--------------------------------------------------------------------
	hub.scriptPage(page, "HER OYUNDA ÇALIŞIR", SCRIPTS)

	local grid
	for _, c in ipairs(page:GetChildren()) do
		if c:IsA("Frame") and c:FindFirstChildOfClass("UIGridLayout") then
			grid = c
		end
	end
	for _, cardF in ipairs(grid and grid:GetChildren() or {}) do
		local data = cardF:IsA("Frame") and SCRIPTS[cardF.LayoutOrder]
		local execBtn
		for _, c in ipairs(cardF:GetChildren()) do
			if c:IsA("TextButton") and c.Text == "Execute" then
				execBtn = c
			end
		end
		if data and data.Settings and execBtn then
			execBtn.Position = UDim2.new(0.5, 25, 1, -28)
			execBtn.Size = UDim2.new(1, -66, 0, 40)

			local gear = new("TextButton", {
				Parent = cardF,
				Name = "Ayarlar",
				AnchorPoint = Vector2.new(0.5, 0.5), -- basınca ortasından küçülsün
				Position = UDim2.new(0, 29, 1, -28),
				Size = UDim2.fromOffset(42, 40),
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 0,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 3,
			}, { corner(14), glassEdge(0, 1.4) })
			pressable(gear)
			-- Çark simgesi: 4 çubuk (8 diş) + gövde + ortada delik
			local icon = new("Frame", {
				Parent = gear,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(22, 22),
				BackgroundTransparency = 1,
				ZIndex = 4,
			})
			for i = 0, 3 do
				new("Frame", {
					Parent = icon,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(5, 21),
					Rotation = i * 45,
					BackgroundColor3 = THEME.Text,
					BorderSizePixel = 0,
					ZIndex = 4,
				}, { corner(1) })
			end
			new("Frame", {
				Parent = icon,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = THEME.Text,
				ZIndex = 5,
			}, { round() })
			new("Frame", {
				Parent = icon,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(7, 7),
				BackgroundColor3 = WHITE,
				ZIndex = 6,
			}, { round() })
			local turns = 0
			gearOf[data.Settings] = gear
			spinGear[data.Settings] = function(dir) -- açılırken ileri, kapanırken geri döner
				turns += dir
				tween(icon, 0.6, { Rotation = turns * 180 }, Enum.EasingStyle.Back)
			end
			gear.MouseButton1Click:Connect(function()
				openSettings(data.Settings)
			end)
		end
	end
end
