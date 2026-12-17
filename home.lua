-- ENES HUB - HOME sekmesi (Panel.lua yükler, tek başına çalıştırılmaz)

-- Home sekmesindeki güncelleme notları (en yeni üstte, sadece ilk 4'ü gösterilir)
-- Panelde yazan sürüm numarası da buradaki ilk kayıttan alınır
local UPDATES = {
	{
		Version = "v2.0.0",
		Date = "12.12.2026",
		Notes = {
			"Hub 5 parçaya ayrıldı: Panel, Home, Main, Universal, Game.",
			"Sekmeler GitHub'dan yükleniyor, güncellemeler kendiliğinden geliyor.",
		},
	},
	{
		Version = "v1.9.0",
		Date = "12.12.2026",
		Notes = {
			"Logonun arkasındaki siyah zemin kalktı.",
			"İmleci takip eden balon kaldırıldı.",
			"Sekme butonunun kenarı düzeltildi.",
		},
	},
	{
		Version = "v1.8.0",
		Date = "12.12.2026",
		Notes = {
			"Yeni cam E logosu.",
			"Universal: Team ESP ve Aimbot eklendi.",
			"İzlerken üstteki kapsülü kaydırarak oyuncu değiştir.",
			"Sekme seçici ve izle butonu Liquid Glass oldu.",
		},
	},
	{
		Version = "v1.7.0",
		Date = "12.12.2026",
		Notes = {
			"Yeni açılış: yazı önce çizgi olarak çıkar, sonra ışıkla dolar.",
			"Sekme geçişi sadeleşti, panel artık geçişte bükülmüyor.",
			"Oyuncu detayı sadeleştirildi.",
		},
	},
}

local function getExecutorName()
	if identifyexecutor then
		local ok, name = pcall(identifyexecutor)
		if ok and name then
			return tostring(name)
		end
	end
	return "Roblox Studio"
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")

return function(hub, page)
	local CONFIG, THEME, WHITE, BLACK, LocalPlayer, new = hub.CONFIG, hub.THEME, hub.WHITE, hub.BLACK, hub.LocalPlayer, hub.new
	local corner, round, stroke, padding, list, label = hub.corner, hub.round, hub.stroke, hub.padding, hub.list, hub.label
	local track, getHeadshot, card, sectionHeader, chip, screenGui = hub.track, hub.getHeadshot, hub.card, hub.sectionHeader, hub.chip, hub.screenGui

	hub.setVersion(UPDATES[1].Version)

	-- Karşılama kartı
	local welcome = new("Frame", {
		Parent = page,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.55,
		ClipsDescendants = true,
		ZIndex = 2,
	}, {
		corner(22),
		stroke(WHITE, 0, 1.5),
		new("UIGradient", {
			Rotation = 20,
			Color = ColorSequence.new(WHITE, Color3.fromRGB(228, 228, 236)),
		}),
	})

	-- Kayan parlama efekti (premium shine)
	local shine = new("Frame", {
		Parent = welcome,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0,
		ZIndex = 3,
	}, { corner(22) })
	local shineGrad = new("UIGradient", {
		Parent = shine,
		Rotation = 20,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(0.5, 0.35),
			NumberSequenceKeypoint.new(0.58, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	TweenService:Create(shineGrad, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 2), {
		Offset = Vector2.new(1, 0),
	}):Play()

	label({
		Parent = welcome,
		Position = UDim2.fromOffset(24, 20),
		Size = UDim2.new(1, -140, 0, 20),
		Text = "Welcome,",
		TextSize = 17,
		Font = THEME.FontMedium,
		TextColor3 = THEME.SubText,
		ZIndex = 4,
	})
	label({
		Parent = welcome,
		Position = UDim2.fromOffset(24, 40),
		Size = UDim2.new(1, -140, 0, 40),
		Text = LocalPlayer.DisplayName,
		TextSize = 36,
		Font = THEME.FontBold,
		ZIndex = 4,
	})
	local clockLabel = label({
		Parent = welcome,
		Position = UDim2.fromOffset(24, 84),
		Size = UDim2.new(1, -140, 0, 18),
		Text = "",
		TextSize = 14,
		TextColor3 = THEME.SubText,
		ZIndex = 4,
	})
	local wave = label({
		Parent = welcome,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -62, 0.5, 0),
		Size = UDim2.fromOffset(76, 76),
		Text = "👋",
		TextSize = 56,
		TextXAlignment = Enum.TextXAlignment.Center,
		Rotation = -10,
		ZIndex = 4,
	})
	TweenService:Create(wave, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Rotation = 15,
	}):Play()

	task.spawn(function()
		while screenGui.Parent do
			clockLabel.Text = os.date("%H:%M:%S") .. "  •  " .. os.date("%d.%m.%Y")
			task.wait(1)
		end
	end)

	-- Profil kartı
	sectionHeader(page, "PROFİL", 2)
	local profile = card(page, 100, 3)
	local avatarHolder = new("Frame", {
		Parent = profile,
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(68, 68),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	local myAvatar = new("ImageLabel", {
		Parent = avatarHolder,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(232, 232, 238),
		BackgroundTransparency = 0,
		Image = "",
		ZIndex = 4,
	}, { round(), stroke(WHITE, 0, 3) })
	task.spawn(function()
		myAvatar.Image = getHeadshot(LocalPlayer.UserId)
	end)

	label({
		Parent = profile,
		Position = UDim2.fromOffset(100, 16),
		Size = UDim2.new(1, -116, 0, 24),
		Text = LocalPlayer.DisplayName,
		TextSize = 20,
		Font = THEME.FontBold,
		ZIndex = 3,
	})
	label({
		Parent = profile,
		Position = UDim2.fromOffset(100, 40),
		Size = UDim2.new(1, -116, 0, 18),
		Text = "@" .. LocalPlayer.Name,
		TextSize = 15,
		TextColor3 = THEME.SubText,
		ZIndex = 3,
	})
	local chips = new("Frame", {
		Parent = profile,
		Position = UDim2.fromOffset(100, 64),
		Size = UDim2.new(1, -116, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, { list(6, Enum.FillDirection.Horizontal) })
	chip(chips, "ID " .. LocalPlayer.UserId, THEME.Primary, 1)
	chip(chips, LocalPlayer.AccountAge .. " gün", THEME.Primary, 2)
	if LocalPlayer.MembershipType == Enum.MembershipType.Premium then
		chip(chips, "Premium", THEME.Gold, 3)
	else
		chip(chips, "Standart", THEME.SubText, 3)
	end

	-- Panel bilgileri (iOS grouped list)
	sectionHeader(page, "PANEL HAKKINDA", 4)
	local infoCard = card(page, nil, 5)
	list(0).Parent = infoCard

	local infoValues = {}
	local INFO_ROWS = {
		{ "Panel", CONFIG.HubName },
		{ "Sürüm", UPDATES[1].Version },
		{ "Oyun", "Yükleniyor..." },
		{ "Place ID", tostring(game.PlaceId) },
		{ "Sunucu", #Players:GetPlayers() .. " oyuncu" },
		{ "Executor", getExecutorName() },
		{ "Aç / Kapat", CONFIG.ToggleKey.Name },
	}
	for i, row in ipairs(INFO_ROWS) do
		local r = new("Frame", {
			Parent = infoCard,
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			ZIndex = 3,
		})
		if i > 1 then
			new("Frame", {
				Parent = r,
				Position = UDim2.fromOffset(16, 0),
				Size = UDim2.new(1, -16, 0, 1),
				BackgroundColor3 = BLACK,
				BackgroundTransparency = 0.92,
				BorderSizePixel = 0,
				ZIndex = 3,
			})
		end
		label({
			Parent = r,
			Position = UDim2.fromOffset(16, 0),
			Size = UDim2.new(0.4, -16, 1, 0),
			Text = row[1],
			TextSize = 15,
			Font = THEME.FontMedium,
			ZIndex = 3,
		})
		infoValues[row[1]] = label({
			Parent = r,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 0),
			Size = UDim2.new(0.6, -16, 1, 0),
			Text = row[2],
			TextSize = 15,
			TextColor3 = THEME.SubText,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 3,
		})
	end

	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(game.PlaceId)
		end)
		infoValues["Oyun"].Text = (ok and info and info.Name) or "Bilinmiyor"
	end)

	local function updateServerCount()
		infoValues["Sunucu"].Text = #Players:GetPlayers() .. " oyuncu"
	end

	updateServerCount()
	track(Players.PlayerAdded:Connect(updateServerCount))
	track(Players.PlayerRemoving:Connect(function()
		task.defer(updateServerCount) -- ayrılan oyuncu listeden bu an sonra düşer
	end))

	-- Güncellemeler
	sectionHeader(page, "GÜNCELLEMELER", 6)
	for i, upd in ipairs(UPDATES) do
		if i > 4 then
			break
		end
		local u = card(page, nil, 6 + i)
		padding(14, 14, 16, 16).Parent = u
		list(6).Parent = u

		local top = new("Frame", {
			Parent = u,
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			ZIndex = 3,
		})
		chip(top, upd.Version, i == 1 and THEME.Green or THEME.Primary)
		label({
			Parent = top,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0.5, 0, 1, 0),
			Text = upd.Date,
			TextSize = 13,
			TextColor3 = THEME.SubText,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 3,
		})
		for n, note in ipairs(upd.Notes) do
			label({
				Parent = u,
				LayoutOrder = n,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = "•  " .. note,
				TextSize = 14,
				TextColor3 = Color3.fromRGB(60, 60, 66),
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.None,
				ZIndex = 3,
			})
		end
	end
end
