-- ENES HUB - HOME sekmesi (Panel.lua yükler, tek başına çalıştırılmaz)

-- Home sekmesindeki güncelleme notları (en yeni üstte, sadece ilk 4'ü gösterilir)
-- Panelde yazan sürüm numarası da buradaki ilk kayıttan alınır
local UPDATES = {
	{
		Version = "v2.1.0",
		Date = "18.12.2026",
		Notes = {
			"Yeni Home: saate göre değişen gökyüzü ve 3D profil kartı.",
			"Universal: ESP ve Aimbot için çark butonlu ayarlar.",
			"Açık scriptlerde bildirimden \"Yeniden çalıştır\".",
			"Main: oyuncunun orijinal Roblox avatarını görme butonu.",
		},
	},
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
}

local DAYS = { "Pazar", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi" }
local MONTHS = { "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık" }

-- Günün bölümleri: selam, gökyüzü renkleri (üst, alt), yazı rengi açık mı, güneş yüksekliği
local SKY = {
	morning = { "Günaydın", Color3.fromRGB(255, 226, 196), Color3.fromRGB(255, 249, 242), false, 0.62 },
	day = { "İyi günler", Color3.fromRGB(226, 228, 236), Color3.fromRGB(255, 255, 255), false, 0.34 },
	evening = { "İyi akşamlar", Color3.fromRGB(255, 178, 140), Color3.fromRGB(255, 224, 200), false, 0.7 },
	night = { "İyi geceler", Color3.fromRGB(34, 34, 46), Color3.fromRGB(78, 76, 98), true, 0 },
}
local function skyPhase(hour)
	if hour >= 5 and hour < 11 then
		return "morning"
	elseif hour >= 11 and hour < 17 then
		return "day"
	elseif hour >= 17 and hour < 21 then
		return "evening"
	end
	return "night"
end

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
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

return function(hub, page)
	local CONFIG, THEME, WHITE, BLACK, LocalPlayer, new = hub.CONFIG, hub.THEME, hub.WHITE, hub.BLACK, hub.LocalPlayer, hub.new
	local corner, round, stroke, padding, list, label = hub.corner, hub.round, hub.stroke, hub.padding, hub.list, hub.label
	local track, getHeadshot, card, sectionHeader, chip, screenGui = hub.track, hub.getHeadshot, hub.card, hub.sectionHeader, hub.chip, hub.screenGui
	local tween, glassEdge, pressable, isPress = hub.tween, hub.glassEdge, hub.pressable, hub.isPress

	hub.setVersion(UPDATES[1].Version)

	local function loop(obj, time, goal, delay)
		TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, delay or 0), goal):Play()
	end

	--------------------------------------------------------------------
	-- CANLI KARŞILAMA (saate göre gökyüzü: sabah, gündüz, akşam, gece)
	--------------------------------------------------------------------
	do
		local hero = new("Frame", {
			Parent = page,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 150),
			BackgroundColor3 = WHITE,
			ClipsDescendants = true,
			ZIndex = 2,
		}, { corner(24), stroke(WHITE, 0.1, 1.5) })
		-- Alt renk: yukarıdan aşağı belirginleşen ikinci katman
		local lower = new("Frame", {
			Parent = hero,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = WHITE,
			ZIndex = 2,
		}, {
			corner(24),
			new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
		})

		-- Yıldızlar (gece)
		local stars = {}
		local rng = Random.new(7)
		for i = 1, 22 do
			local size = rng:NextNumber(2, 4)
			local s = new("Frame", {
				Parent = hero,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(rng:NextNumber(0.03, 0.97), rng:NextNumber(0.06, 0.94)),
				Size = UDim2.fromOffset(size, size),
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 1,
				ZIndex = 3,
			}, { round() })
			stars[i] = { Frame = s, Base = rng:NextNumber(0.05, 0.45), Speed = rng:NextNumber(0.8, 2.2), Phase = rng:NextNumber(0, 6) }
		end

		-- Bulutlar (gündüz): üst üste binmiş yuvarlaklar, yavaşça kayar
		local clouds = {}
		for i = 1, 3 do
			local scale = 0.7 + i * 0.18
			local c = new("Frame", {
				Parent = hero,
				Size = UDim2.fromOffset(90 * scale, 34 * scale),
				Position = UDim2.new(0, -120, 0, 14 + (i - 1) * 34),
				BackgroundTransparency = 1,
				ZIndex = 3,
			})
			for _, part in ipairs({ { 0, 0.45, 1, 0.55 }, { 0.12, 0.1, 0.42, 0.85 }, { 0.42, 0, 0.42, 1 } }) do
				new("Frame", {
					Parent = c,
					Position = UDim2.fromScale(part[1], part[2]),
					Size = UDim2.fromScale(part[3], part[4]),
					BackgroundColor3 = WHITE,
					BackgroundTransparency = 0.25,
					ZIndex = 3,
				}, { round() })
			end
			clouds[i] = { Frame = c, Speed = 9 + i * 4, X = (i - 1) * 260 }
		end

		-- Güneş: parlayan halkalar + yavaş dönen ışınlar
		local sun = new("Frame", {
			Parent = hero,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.86, 0.4),
			Size = UDim2.fromOffset(56, 56),
			BackgroundTransparency = 1,
			ZIndex = 3,
		})
		local rays = new("Frame", {
			Parent = sun,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(96, 96),
			BackgroundTransparency = 1,
			ZIndex = 3,
		})
		local sunParts = {}
		for i = 0, 5 do
			sunParts[#sunParts + 1] = new("Frame", {
				Parent = rays,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(3, 96),
				Rotation = i * 30,
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				ZIndex = 3,
			}, {
				round(),
				new("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.3, 0.4),
						NumberSequenceKeypoint.new(0.5, 1),
						NumberSequenceKeypoint.new(0.7, 0.4),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			})
		end
		TweenService:Create(rays, TweenInfo.new(30, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()
		local glow = new("Frame", {
			Parent = sun,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(78, 78),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.7,
			ZIndex = 3,
		}, { round() })
		loop(glow, 2.2, { Size = UDim2.fromOffset(88, 88), BackgroundTransparency = 0.8 })
		local disc = new("Frame", {
			Parent = sun,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(52, 52),
			BackgroundColor3 = Color3.fromRGB(255, 205, 110),
			ZIndex = 4,
		}, {
			round(),
			new("UIGradient", {
				Rotation = 45,
				Color = ColorSequence.new(Color3.fromRGB(255, 236, 170), Color3.fromRGB(255, 170, 70)),
			}),
		})

		-- Ay (gece): beyaz daire, üstüne gökyüzü renginde ikinci daire = hilal
		local moon = new("Frame", {
			Parent = hero,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.86, 0.42),
			Size = UDim2.fromOffset(50, 50),
			BackgroundTransparency = 1,
			ZIndex = 3,
		})
		local moonGlow = new("Frame", {
			Parent = moon,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(80, 80),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.88,
			ZIndex = 3,
		}, { round() })
		loop(moonGlow, 2.6, { Size = UDim2.fromOffset(92, 92), BackgroundTransparency = 0.93 })
		new("Frame", {
			Parent = moon,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(250, 248, 236),
			ZIndex = 4,
		}, { round() })
		local moonCut = new("Frame", {
			Parent = moon,
			Position = UDim2.fromOffset(14, -6),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = SKY.night[2],
			ZIndex = 5,
		}, { round() })

		-- Yazılar
		local greet = label({
			Parent = hero,
			Position = UDim2.fromOffset(24, 22),
			Size = UDim2.new(1, -150, 0, 22),
			TextSize = 18,
			Font = THEME.FontMedium,
			ZIndex = 6,
		})
		local nameLabel = label({
			Parent = hero,
			Position = UDim2.fromOffset(24, 46),
			Size = UDim2.new(1, -150, 0, 44),
			Text = LocalPlayer.DisplayName,
			TextSize = 38,
			Font = THEME.FontBold,
			ZIndex = 6,
		})
		local clockLabel = label({
			Parent = hero,
			Position = UDim2.fromOffset(24, 98),
			Size = UDim2.new(1, -150, 0, 20),
			TextSize = 15,
			Font = THEME.FontMedium,
			ZIndex = 6,
		})
		local dateLabel = label({
			Parent = hero,
			Position = UDim2.fromOffset(24, 118),
			Size = UDim2.new(1, -150, 0, 18),
			TextSize = 13,
			ZIndex = 6,
		})

		local phase = nil
		local function applyPhase(name, instant)
			phase = name
			local p = SKY[name]
			local t = instant and 0 or 1.2
			local textColor = p[4] and WHITE or THEME.Text
			local subColor = p[4] and Color3.fromRGB(214, 214, 226) or THEME.SubText
			local function set(obj, props)
				if t == 0 then
					for k, v in pairs(props) do
						obj[k] = v
					end
				else
					tween(obj, t, props, Enum.EasingStyle.Sine)
				end
			end
			set(hero, { BackgroundColor3 = p[2] })
			set(lower, { BackgroundColor3 = p[3] })
			set(greet, { TextColor3 = subColor })
			set(nameLabel, { TextColor3 = textColor })
			set(clockLabel, { TextColor3 = textColor })
			set(dateLabel, { TextColor3 = subColor })
			moonCut.BackgroundColor3 = p[2]
			local isNight = name == "night"
			sun.Visible = not isNight
			moon.Visible = isNight
			if not isNight then
				set(sun, { Position = UDim2.fromScale(0.86, p[5]) })
				set(disc, { BackgroundColor3 = name == "evening" and Color3.fromRGB(255, 150, 90) or Color3.fromRGB(255, 205, 110) })
			end
			for _, c in ipairs(clouds) do
				c.Frame.Visible = name == "morning" or name == "day"
			end
		end

		local start = os.clock()
		track(RunService.RenderStepped:Connect(function(dt)
			if not page.Visible then
				return
			end
			local now = os.clock() - start
			if phase == "night" then -- yıldızlar göz kırpar
				for _, s in ipairs(stars) do
					s.Frame.BackgroundTransparency = s.Base + (1 - s.Base) * (0.5 + 0.5 * math.sin(now * s.Speed + s.Phase)) * 0.7
				end
			end
			if phase == "morning" or phase == "day" then
				local w = hero.AbsoluteSize.X + 240
				for _, c in ipairs(clouds) do
					c.X = (c.X + c.Speed * dt) % w
					c.Frame.Position = UDim2.new(0, c.X - 120, 0, c.Frame.Position.Y.Offset)
				end
			end
		end))

		task.spawn(function()
			while screenGui.Parent do
				local d = os.date("*t")
				local name = skyPhase(d.hour)
				if name ~= phase then
					local first = phase == nil
					applyPhase(name, first)
					if name ~= "night" then
						for _, s in ipairs(stars) do
							s.Frame.BackgroundTransparency = 1
						end
					end
				end
				greet.Text = SKY[name][1] .. ","
				clockLabel.Text = os.date("%H:%M:%S")
				dateLabel.Text = DAYS[d.wday] .. ", " .. d.day .. " " .. MONTHS[d.month] .. " " .. d.year
				task.wait(1)
			end
		end)
	end

	--------------------------------------------------------------------
	-- PROFİLİM: kendi 3D karakterin + bilgilerin
	--------------------------------------------------------------------
	sectionHeader(page, "PROFİLİM", 2)
	do
		local profile = card(page, 300, 3)

		local function getHumanoid()
			local char = LocalPlayer.Character
			return char and char:FindFirstChildOfClass("Humanoid")
		end
		local function getRoot()
			local char = LocalPlayer.Character
			return char and char:FindFirstChild("HumanoidRootPart")
		end

		-- Sol: 3D karakter
		local left = new("Frame", {
			Parent = profile,
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.new(0, 200, 1, -20),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.6,
			ClipsDescendants = true,
			ZIndex = 3,
		}, { corner(18), glassEdge(0.1, 1) })
		new("Frame", { -- zemindeki gölge
			Parent = left,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 1, -22),
			Size = UDim2.fromOffset(110, 14),
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 0.88,
			ZIndex = 3,
		}, { round() })
		local viewport = new("ViewportFrame", {
			Parent = left,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Ambient = Color3.fromRGB(190, 190, 198),
			LightColor = WHITE,
			LightDirection = Vector3.new(0.5, -0.8, 1),
			ZIndex = 4,
		})
		local fallback = new("ImageLabel", {
			Parent = left,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Image = "",
			ZIndex = 4,
		})
		local grab = new("TextButton", {
			Parent = left,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 5,
		})
		local camera = new("Camera", { Parent = viewport, FieldOfView = 30 })
		viewport.CurrentCamera = camera

		local ready, center, distance = false, Vector3.zero, 12
		local angle, spin = 0.9, -2.2
		local held, lastX = nil, 0
		local world, loadToken = nil, 0

		-- Fareyle çevirirken sekmeler arası kaydırma başlamasın
		grab.InputBegan:Connect(function(input)
			if isPress(input) then
				held, lastX = input, input.Position.X
				task.defer(function()
					if hub.swipe.Input == input and not hub.swipe.Active then
						hub.swipe.Input = nil
					end
				end)
			end
		end)
		track(UserInputService.InputChanged:Connect(function(input)
			if held and (input == held or input.UserInputType == Enum.UserInputType.MouseMovement) then
				local dx = input.Position.X - lastX
				lastX = input.Position.X
				angle += dx * 0.012
				spin = math.clamp(dx * 0.5, -9, 9)
			end
		end))
		track(UserInputService.InputEnded:Connect(function(input)
			if input == held or input.UserInputType == Enum.UserInputType.MouseButton1 then
				held = nil
			end
		end))
		track(RunService.RenderStepped:Connect(function(dt)
			if not ready or not page.Visible or not hub.holder.Visible then
				return
			end
			if not held then
				spin = spin + (0.45 - spin) * math.min(1, dt * 2)
				angle += spin * dt
			end
			local eye = center + Vector3.new(math.sin(angle) * distance, distance * 0.07, -math.cos(angle) * distance)
			camera.CFrame = CFrame.lookAt(eye, center)
		end))

		-- original = true: oyundaki karakter yerine kendi Roblox avatarın
		local function createAvatar(original)
			local char = not original and LocalPlayer.Character
			local model, idleId
			if char then
				local old = char.Archivable
				char.Archivable = true
				model = char:Clone()
				char.Archivable = old
			end
			if not model or not model:FindFirstChildWhichIsA("BasePart", true) then
				model = Players:CreateHumanoidModelFromUserId(LocalPlayer.UserId)
			end
			local animate = model:FindFirstChild("Animate")
			local idle = animate and animate:FindFirstChild("idle")
			local anim = idle and idle:FindFirstChildOfClass("Animation")
			idleId = anim and anim.AnimationId
			local root = model:FindFirstChild("HumanoidRootPart")
			for _, d in ipairs(model:GetDescendants()) do
				if
					d:IsA("LuaSourceContainer")
					or d:IsA("Highlight")
					or d:IsA("ForceField")
					or d:IsA("Sound")
					or d:IsA("BillboardGui")
					or d:IsA("Tool")
				then
					d:Destroy()
				elseif d:IsA("BasePart") then
					d.Anchored = root == nil or d == root
				end
			end
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
			return model, hum, idleId
		end

		local function load(original)
			loadToken += 1
			local token = loadToken
			ready = false
			fallback.Image = ""
			if world then
				world:Destroy()
				world = nil
			end
			local ok, model, hum, idleId = pcall(createAvatar, original)
			if loadToken ~= token then
				if ok and model then
					model:Destroy()
				end
				return
			end
			if ok and model then
				ok = pcall(function()
					world = new("WorldModel", { Parent = viewport })
					model:PivotTo(CFrame.new(0, 0, 0))
					model.Parent = world
					local box, size = model:GetBoundingBox()
					center = box.Position
					distance = math.max(size.Y, size.X, 4) * 0.5 / math.tan(math.rad(15)) * 1.15
				end)
				ready = ok
				pcall(function()
					local animator = hum:FindFirstChildOfClass("Animator") or new("Animator", { Parent = hum })
					local t = animator:LoadAnimation(new("Animation", { AnimationId = idleId }))
					t.Looped = true
					t:Play()
				end)
			end
			if not ready then -- 3D olmadıysa düz avatar görseli
				local okImg, img = pcall(function()
					return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size420x420)
				end)
				if okImg and loadToken == token then
					fallback.Image = img
				end
			end
		end

		-- Sol üstte orijinal avatar butonu (Main'deki gibi)
		local showingOriginal = false
		local swap = new("TextButton", {
			Parent = left,
			Name = "OrijinalAvatar",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(26, 26),
			Size = UDim2.fromOffset(36, 36),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.25,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 6,
		}, { round(), glassEdge(0, 1.4) })
		pressable(swap)
		local logo = new("Frame", {
			Parent = swap,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(16, 16),
			Rotation = 15,
			BackgroundColor3 = THEME.Text,
			ZIndex = 7,
		}, { corner(3) })
		local hole = new("Frame", {
			Parent = logo,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = WHITE,
			ZIndex = 8,
		})
		swap.MouseButton1Click:Connect(function()
			showingOriginal = not showingOriginal
			tween(swap, 0.25, {
				BackgroundColor3 = showingOriginal and THEME.Primary or WHITE,
				BackgroundTransparency = showingOriginal and 0 or 0.25,
			})
			tween(logo, 0.25, { BackgroundColor3 = showingOriginal and WHITE or THEME.Text })
			tween(hole, 0.25, { BackgroundColor3 = showingOriginal and THEME.Primary or WHITE })
			tween(logo, 0.5, { Rotation = showingOriginal and 105 or 15 }, Enum.EasingStyle.Back)
			hub.notify(
				"Profilim",
				showingOriginal and "Orijinal Roblox avatarın gösteriliyor." or "Oyundaki karakterin gösteriliyor."
			)
			spin = -2.2
			task.spawn(load, showingOriginal)
		end)

		task.spawn(load, false)
		-- Yeniden doğunca yeni karakter gösterilsin
		track(LocalPlayer.CharacterAdded:Connect(function()
			task.wait(1.5)
			if not showingOriginal then
				spin = -2.2
				load(false)
			end
		end))

		-- Sağ: isim + bilgiler
		local right = new("Frame", {
			Parent = profile,
			Position = UDim2.fromOffset(226, 16),
			Size = UDim2.new(1, -242, 1, -32),
			BackgroundTransparency = 1,
			ZIndex = 3,
		})
		label({
			Parent = right,
			Size = UDim2.new(1, 0, 0, 28),
			Text = LocalPlayer.DisplayName,
			TextSize = 24,
			Font = THEME.FontBold,
			ZIndex = 3,
		})
		label({
			Parent = right,
			Position = UDim2.fromOffset(0, 28),
			Size = UDim2.new(1, 0, 0, 18),
			Text = "@" .. LocalPlayer.Name,
			TextSize = 14,
			TextColor3 = THEME.SubText,
			ZIndex = 3,
		})
		local chips = new("Frame", {
			Parent = right,
			Position = UDim2.fromOffset(0, 54),
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, { list(6, Enum.FillDirection.Horizontal) })
		chip(chips, "ID " .. LocalPlayer.UserId, THEME.Primary, 1)
		if LocalPlayer.MembershipType == Enum.MembershipType.Premium then
			chip(chips, "Premium", THEME.Gold, 2)
		else
			chip(chips, "Standart", THEME.SubText, 2)
		end

		-- Bilgi kutucukları (2 sütun)
		local grid = new("Frame", {
			Parent = right,
			Position = UDim2.fromOffset(0, 86),
			Size = UDim2.new(1, 0, 0, 140),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, {
			new("UIGridLayout", {
				CellSize = UDim2.new(0.5, -4, 0, 42),
				CellPadding = UDim2.fromOffset(8, 7),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		local STATS = {
			{ "Hesap yaşı", function()
				local days = LocalPlayer.AccountAge
				return days >= 365 and string.format("%.1f yıl", days / 365) or days .. " gün"
			end },
			{ "Hesap açılışı", function()
				return os.date("%d.%m.%Y", os.time() - LocalPlayer.AccountAge * 86400)
			end },
			{ "Can", function()
				local hum = getHumanoid()
				return hum and (math.floor(hum.Health + 0.5) .. " / " .. math.floor(hum.MaxHealth + 0.5)) or "-"
			end },
			{ "Hız", function()
				local root = getRoot()
				return root and (math.floor(root.AssemblyLinearVelocity.Magnitude + 0.5) .. " stud/sn") or "-"
			end },
			{ "Takım", function()
				return LocalPlayer.Team and LocalPlayer.Team.Name or "Yok"
			end },
			{ "Elindeki eşya", function()
				local char = LocalPlayer.Character
				local tool = char and char:FindFirstChildOfClass("Tool")
				return tool and tool.Name or "Boş"
			end },
		}
		local values = {}
		for i, st in ipairs(STATS) do
			local box = new("Frame", {
				Parent = grid,
				LayoutOrder = i,
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 0.45,
				ZIndex = 3,
			}, { corner(12), glassEdge(0.2, 1) })
			label({
				Parent = box,
				Position = UDim2.fromOffset(10, 4),
				Size = UDim2.new(1, -20, 0, 16),
				Text = st[1],
				TextSize = 12,
				TextColor3 = THEME.SubText,
				ZIndex = 4,
			})
			values[i] = label({
				Parent = box,
				Position = UDim2.fromOffset(10, 20),
				Size = UDim2.new(1, -20, 0, 18),
				Text = "-",
				TextSize = 14,
				Font = THEME.FontBold,
				ZIndex = 4,
			})
		end
		task.spawn(function()
			while screenGui.Parent do
				if page.Visible then
					for i, st in ipairs(STATS) do
						local ok, v = pcall(st[2])
						values[i].Text = ok and tostring(v) or "-"
					end
				end
				task.wait(0.3)
			end
		end)

		-- Kopyalama butonları
		local buttons = new("Frame", {
			Parent = right,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, { list(8, Enum.FillDirection.Horizontal) })
		local function copyButton(text, order, value)
			local b = hub.pillButton(buttons, text, "glass", 120, order)
			b.MouseButton1Click:Connect(function()
				if setclipboard then
					setclipboard(value)
					hub.notify("Profilim", text .. ": kopyalandı.", THEME.Green)
				else
					hub.notify("Profilim", "Bu executor kopyalamayı desteklemiyor.", THEME.Orange)
				end
			end)
		end
		copyButton("ID kopyala", 1, tostring(LocalPlayer.UserId))
		copyButton("Profil linki", 2, "https://www.roblox.com/users/" .. LocalPlayer.UserId .. "/profile")
	end

	--------------------------------------------------------------------
	-- PANEL HAKKINDA (kutucuklar)
	--------------------------------------------------------------------
	sectionHeader(page, "PANEL HAKKINDA", 4)
	do
		local grid = new("Frame", {
			Parent = page,
			LayoutOrder = 5,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			new("UIGridLayout", {
				CellSize = UDim2.new(1 / 3, -7, 0, 64),
				CellPadding = UDim2.fromOffset(10, 10),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		local values = {}
		local INFO = {
			{ "Sürüm", UPDATES[1].Version },
			{ "Oyun", "Yükleniyor..." },
			{ "Sunucu", #Players:GetPlayers() .. " oyuncu" },
			{ "Executor", getExecutorName() },
			{ "Place ID", tostring(game.PlaceId) },
			{ "Aç / Kapat", CONFIG.ToggleKey.Name },
		}
		for i, row in ipairs(INFO) do
			local tile = new("Frame", {
				Parent = grid,
				LayoutOrder = i,
				BackgroundColor3 = WHITE,
				BackgroundTransparency = THEME.CardTransparency,
				ZIndex = 2,
			}, { corner(18), glassEdge(), hub.glassFill() })
			label({
				Parent = tile,
				Position = UDim2.fromOffset(14, 11),
				Size = UDim2.new(1, -28, 0, 16),
				Text = row[1],
				TextSize = 12,
				TextColor3 = THEME.SubText,
				ZIndex = 3,
			})
			values[row[1]] = label({
				Parent = tile,
				Position = UDim2.fromOffset(14, 29),
				Size = UDim2.new(1, -28, 0, 22),
				Text = row[2],
				TextSize = 16,
				Font = THEME.FontBold,
				ZIndex = 3,
			})
		end

		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfo(game.PlaceId)
			end)
			values["Oyun"].Text = (ok and info and info.Name) or "Bilinmiyor"
		end)
		local function updateServerCount()
			values["Sunucu"].Text = #Players:GetPlayers() .. " oyuncu"
		end
		track(Players.PlayerAdded:Connect(updateServerCount))
		track(Players.PlayerRemoving:Connect(function()
			task.defer(updateServerCount) -- ayrılan oyuncu listeden bu an sonra düşer
		end))
	end

	--------------------------------------------------------------------
	-- GÜNCELLEMELER
	--------------------------------------------------------------------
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
