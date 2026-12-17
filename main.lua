-- ENES HUB - MAIN sekmesi: oyuncular (Panel.lua yükler, tek başına çalıştırılmaz)

-- Oyuncu detayında gösterilmeyecek skorlar (küçük harfle)
local HIDDEN_STATS = { "level", "lvl", "seviye" }

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

return function(hub, page)
	local THEME, WHITE, BLACK, LocalPlayer, WIN_W, WIN_H = hub.THEME, hub.WHITE, hub.BLACK, hub.LocalPlayer, hub.WIN_W, hub.WIN_H
	local new, corner, round, stroke, glassEdge, glassFill = hub.new, hub.corner, hub.round, hub.stroke, hub.glassEdge, hub.glassFill
	local padding, list, label, tween, isPress, track = hub.padding, hub.list, hub.label, hub.tween, hub.isPress, hub.track
	local createFader, getHeadshot, notify, setIslandLive, card, sectionHeader = hub.createFader, hub.getHeadshot, hub.notify, hub.setIslandLive, hub.card, hub.sectionHeader
	local chip, pillButton, makeSwitch, holder, main, content = hub.chip, hub.pillButton, hub.makeSwitch, hub.holder, hub.main, hub.content
	local viewportScale, jelly, swipe = hub.viewportScale, hub.jelly, hub.swipe

	local playersHeader = sectionHeader(page, "OYUNCULAR  •  detay için üstüne bas", 1)
	local countLabel = label({
		Parent = playersHeader,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 4),
		Size = UDim2.new(0.5, 0, 1, -4),
		Text = "0",
		TextSize = 12,
		Font = THEME.FontBold,
		TextColor3 = THEME.SubText,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	})

	-- Arama kutusu
	local searchCard = card(page, 42, 2)
	label({
		Parent = searchCard,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.fromOffset(22, 42),
		Text = "🔍",
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	})
	local searchBox = new("TextBox", {
		Parent = searchCard,
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -52, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Oyuncu ara...",
		PlaceholderColor3 = THEME.SubText,
		TextColor3 = THEME.Text,
		TextSize = 15,
		Font = THEME.Font,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 3,
	})

	local playerList = new("Frame", {
		Parent = page,
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		new("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.Name,
		}),
	})

	local emptyLabel = label({
		Parent = page,
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 60),
		Text = "Sunucuda başka oyuncu yok",
		TextSize = 15,
		TextColor3 = THEME.SubText,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		ZIndex = 2,
	})

	-- ---------- ESP ----------
	local espEnabled = {}
	local espConns = {}

	local function applyHighlight(plr)
		local char = plr.Character
		if not char or char:FindFirstChild("EnesHUB_ESP") then
			return
		end
		new("Highlight", {
			Name = "EnesHUB_ESP",
			Adornee = char,
			FillColor = WHITE,
			FillTransparency = 0.6,
			OutlineColor = WHITE,
			OutlineTransparency = 0,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			Parent = char,
		})
	end

	local function removeHighlight(plr)
		local char = plr.Character
		local h = char and char:FindFirstChild("EnesHUB_ESP")
		if h then
			h:Destroy()
		end
	end

	local function setESP(plr, on)
		if espConns[plr] then
			espConns[plr]:Disconnect()
			espConns[plr] = nil
		end
		if on then
			espEnabled[plr] = true
			applyHighlight(plr)
			-- Oyuncu ölüp doğarsa highlight'ı tekrar ekle
			espConns[plr] = plr.CharacterAdded:Connect(function()
				task.wait(0.2)
				if espEnabled[plr] then
					applyHighlight(plr)
				end
			end)
		else
			espEnabled[plr] = nil
			removeHighlight(plr)
		end
	end

	-- ---------- İZLEME (Spectate) ----------
	local rows = {}
	local spectating = nil
	local specConn = nil

	local function getHumanoid(plr)
		local char = plr.Character
		return char and char:FindFirstChildOfClass("Humanoid")
	end

	local function refreshRows()
		for _, r in pairs(rows) do
			r.UpdateSpec()
		end
	end

	local function stopSpectate()
		spectating = nil
		setIslandLive(nil)
		if specConn then
			specConn:Disconnect()
			specConn = nil
		end
		local hum = getHumanoid(LocalPlayer)
		if hum and workspace.CurrentCamera then
			workspace.CurrentCamera.CameraSubject = hum
		end
		refreshRows()
	end

	-- Listedeki sıraya göre sonraki / önceki oyuncu (sona gelince başa döner)
	local function neighborPlayer(plr, dir)
		local order = {}
		for p, r in pairs(rows) do
			table.insert(order, { Player = p, Name = r.Frame.Name })
		end
		table.sort(order, function(a, b)
			return a.Name < b.Name
		end)
		for i, item in ipairs(order) do
			if item.Player == plr and #order > 1 then
				return order[(i - 1 + dir) % #order + 1].Player
			end
		end
		return nil
	end

	local startSpectate
	function startSpectate(plr)
		if specConn then
			specConn:Disconnect()
		end
		spectating = plr
		setIslandLive(plr, function()
			stopSpectate()
			notify("İzleme durdu", "Kamera sana geri döndü.")
		end, function(dir)
			local other = neighborPlayer(plr, dir)
			if other then
				startSpectate(other)
			end
			return other ~= nil
		end)
		local hum = getHumanoid(plr)
		if hum then
			workspace.CurrentCamera.CameraSubject = hum
		end
		specConn = plr.CharacterAdded:Connect(function(char)
			local h = char:WaitForChild("Humanoid", 5)
			if h and spectating == plr then
				workspace.CurrentCamera.CameraSubject = h
			end
		end)
		refreshRows()
	end

	-- Kendimiz doğunca kamera sıfırlanır, izlemeye devam et
	track(LocalPlayer.CharacterAdded:Connect(function()
		if spectating then
			task.wait(0.3)
			local h = spectating and getHumanoid(spectating)
			if h then
				workspace.CurrentCamera.CameraSubject = h
			end
		end
	end))

	-- ---------- TELEPORT ----------
	local function teleportTo(plr)
		local myChar, tChar = LocalPlayer.Character, plr.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
		if myRoot and tRoot then
			myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
			notify("Teleport", plr.DisplayName .. " oyuncusuna ışınlandın.", THEME.Green)
		else
			notify("Teleport başarısız", "Karakter bulunamadı.", THEME.Red)
		end
	end

	-- ---------- OYUNCU DETAYI ----------
	local openDetail, closeDetail, detailPlayer
	do
		local DETAIL_POS, DETAIL_SIZE = UDim2.fromOffset(20, 110), UDim2.new(1, -40, 1, -122)
		local contentFader = createFader(content)
		local current = nil -- { Player, Frame, Fader, Busy, Conn }

		local function getRoot(plr)
			local char = plr.Character
			return char and char:FindFirstChild("HumanoidRootPart")
		end

		-- Karakterin kopyası; oyunda karakter yoksa Roblox'tan avatarı çekilir
		-- original = true: oyundaki karakter yerine oyuncunun kendi Roblox avatarı
		local function createAvatar(plr, original)
			local char = not original and plr.Character
			local model, idleId
			if char then
				local animate = char:FindFirstChild("Animate")
				local idle = animate and animate:FindFirstChild("idle")
				local anim = idle and idle:FindFirstChildOfClass("Animation")
				idleId = anim and anim.AnimationId
				local old = char.Archivable
				char.Archivable = true
				model = char:Clone()
				char.Archivable = old
			end
			if not model or not model:FindFirstChildWhichIsA("BasePart", true) then
				model = Players:CreateHumanoidModelFromUserId(plr.UserId)
			end
			if not idleId then
				local animate = model:FindFirstChild("Animate")
				local idle = animate and animate:FindFirstChild("idle")
				local anim = idle and idle:FindFirstChildOfClass("Animation")
				idleId = anim and anim.AnimationId
			end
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

		-- 3D görüntüleyici: kendi döner, parmakla/fareyle çevrilir
		local function buildViewport(parent, plr, state)
			local viewport = new("ViewportFrame", {
				Parent = parent,
				Position = UDim2.fromOffset(6, 6),
				Size = UDim2.new(1, -12, 1, -66),
				BackgroundTransparency = 1,
				Ambient = Color3.fromRGB(190, 190, 198),
				LightColor = WHITE,
				LightDirection = Vector3.new(0.5, -0.8, 1),
				ZIndex = 3,
			})
			local fallback = new("ImageLabel", {
				Parent = parent,
				Position = UDim2.fromOffset(6, 6),
				Size = UDim2.new(1, -12, 1, -66),
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Fit,
				Image = "",
				ZIndex = 2,
			})
			local grab = new("TextButton", {
				Parent = parent,
				Size = UDim2.new(1, 0, 1, -60),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 4,
			})

			local camera = new("Camera", { Parent = viewport, FieldOfView = 30 })
			viewport.CurrentCamera = camera
			local ready, center, distance = false, nil, 12
			local angle, spin = 0.9, -2.2 -- hızlı bir dönüşle sahneye girer
			local held, lastX = nil, 0

			grab.InputBegan:Connect(function(input)
				if isPress(input) then
					held, lastX = input, input.Position.X
				end
			end)
			local moveConn = UserInputService.InputChanged:Connect(function(input)
				if held and (input == held or input.UserInputType == Enum.UserInputType.MouseMovement) then
					local dx = input.Position.X - lastX
					lastX = input.Position.X
					angle += dx * 0.012
					spin = math.clamp(dx * 0.5, -9, 9)
				end
			end)
			local endConn = UserInputService.InputEnded:Connect(function(input)
				if input == held or input.UserInputType == Enum.UserInputType.MouseButton1 then
					held = nil
				end
			end)
			local stepConn = RunService.RenderStepped:Connect(function(dt)
				if not ready or not holder.Visible then
					return
				end
				if not held then
					-- Fırlatınca savrulur, sonra yavaş dönüşe geri döner
					spin = spin + (0.45 - spin) * math.min(1, dt * 2)
					angle += spin * dt
				end
				local eye = center + Vector3.new(math.sin(angle) * distance, distance * 0.07, -math.cos(angle) * distance)
				camera.CFrame = CFrame.lookAt(eye, center)
			end)
			table.insert(state.Conns, moveConn)
			table.insert(state.Conns, endConn)
			table.insert(state.Conns, stepConn)

			local world = nil
			local loadToken = 0
			local function load(original)
				loadToken += 1
				local token = loadToken
				ready = false
				fallback.Image = ""
				if world then
					world:Destroy()
					world = nil
				end
				local ok, model, hum, idleId = pcall(createAvatar, plr, original)
				if current ~= state or loadToken ~= token then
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
						distance = math.max(size.Y, size.X, 4) * 0.5 / math.tan(math.rad(15)) * 1.18
					end)
					ready = ok
					-- Karakter donuk durmasın: bekleme animasyonu
					pcall(function()
						local animator = hum:FindFirstChildOfClass("Animator") or new("Animator", { Parent = hum })
						local track3d = animator:LoadAnimation(new("Animation", { AnimationId = idleId }))
						track3d.Looped = true
						track3d:Play()
					end)
				end
				if not ready then -- 3D olmadıysa düz avatar görseli
					local okImg, img = pcall(function()
						return Players:GetUserThumbnailAsync(
							plr.UserId,
							Enum.ThumbnailType.AvatarThumbnail,
							Enum.ThumbnailSize.Size420x420
						)
					end)
					if okImg and loadToken == token then
						fallback.Image = img
					end
				end
			end
			task.spawn(load, false)

			-- Sol üstteki yuvarlak buton: oyundaki karakter <-> orijinal Roblox avatarı
			local showingOriginal = false
			local swap = new("TextButton", {
				Parent = parent,
				Name = "OrijinalAvatar",
				AnchorPoint = Vector2.new(0.5, 0.5), -- basınca ortasından küçülsün
				Position = UDim2.fromOffset(30, 30),
				Size = UDim2.fromOffset(36, 36),
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 0.25,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 6,
			}, { round(), glassEdge(0, 1.4) })
			hub.pressable(swap)
			-- Roblox logosu: eğik kare ve ortasında küçük delik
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
					plr.DisplayName,
					showingOriginal and "Orijinal Roblox avatarı gösteriliyor." or "Oyundaki karakter gösteriliyor."
				)
				spin = -2.2 -- yeni avatar hızlı bir dönüşle gelsin
				task.spawn(load, showingOriginal)
			end)
		end

		-- Bilgi kutuları: { başlık, değeri döndüren fonksiyon }
		local function getStats(plr)
			local stats = {
				{ "Kullanıcı ID", function()
					return tostring(plr.UserId)
				end },
				{ "Hesap yaşı", function()
					local days = plr.AccountAge
					return days >= 365 and string.format("%.1f yıl", days / 365) or days .. " gün"
				end },
				{ "Hesap açılışı", function()
					return os.date("%d.%m.%Y", os.time() - plr.AccountAge * 86400)
				end },
				{ "Uzaklık", function()
					local a, b = getRoot(LocalPlayer), getRoot(plr)
					return math.floor((a.Position - b.Position).Magnitude + 0.5) .. " stud"
				end },
				{ "Hız", function()
					return math.floor(getRoot(plr).AssemblyLinearVelocity.Magnitude + 0.5) .. " stud/sn"
				end },
				{ "Elindeki eşya", function()
					local tool = plr.Character:FindFirstChildOfClass("Tool")
					return tool and tool.Name or "Boş"
				end },
				{ "Takım", function()
					return plr.Team and plr.Team.Name or "Yok"
				end },
				{ "Avatar tipi", function()
					return getHumanoid(plr).RigType.Name
				end },

			}
			-- Oyunun skor tablosu (para, level, kill...)
			local board = plr:FindFirstChild("leaderstats")
			if board then
				for _, v in ipairs(board:GetChildren()) do
					if v:IsA("ValueBase") and not table.find(HIDDEN_STATS, v.Name:lower()) then
						table.insert(stats, { v.Name, function()
							return tostring(v.Value)
						end })
					end
				end
			end
			return stats
		end

		local function buildBody(plr, state)
			local body = new("Frame", {
				Parent = state.Frame,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
			})

			-- Sol: 3D avatar + can çubuğu
			local left = new("Frame", {
				Parent = body,
				Position = UDim2.fromOffset(10, 10),
				Size = UDim2.new(0, 208, 1, -20),
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 0.6,
			}, { corner(18), glassEdge(0.1, 1) })
			new("Frame", { -- zemindeki gölge
				Parent = left,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 1, -72),
				Size = UDim2.fromOffset(116, 16),
				BackgroundColor3 = BLACK,
				BackgroundTransparency = 0.88,
			}, { round() })
			buildViewport(left, plr, state)

			label({
				Parent = left,
				Position = UDim2.new(0, 14, 1, -48),
				Size = UDim2.new(0.5, -14, 0, 18),
				Text = "Can",
				TextSize = 13,
				Font = THEME.FontBold,
				TextColor3 = THEME.SubText,
				ZIndex = 3,
			})
			local healthText = label({
				Parent = left,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -14, 1, -48),
				Size = UDim2.new(0.6, 0, 0, 18),
				Text = "-",
				TextSize = 13,
				Font = THEME.FontBold,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 3,
			})
			local healthBar = new("Frame", {
				Parent = left,
				Position = UDim2.new(0, 14, 1, -26),
				Size = UDim2.new(1, -28, 0, 8),
				BackgroundColor3 = BLACK,
				BackgroundTransparency = 0.88,
				ZIndex = 3,
			}, { round() })
			local healthFill = new("Frame", {
				Parent = healthBar,
				Size = UDim2.fromScale(0, 1),
				BackgroundColor3 = THEME.Green,
			}, { round() })

			-- Sağ: isim, etiketler, bilgi kutuları, butonlar
			local right = new("Frame", {
				Parent = body,
				Position = UDim2.fromOffset(232, 12),
				Size = UDim2.new(1, -244, 1, -22),
				BackgroundTransparency = 1,
			})
			label({
				Parent = right,
				Size = UDim2.new(1, -80, 0, 28),
				Text = plr.DisplayName,
				TextSize = 26,
				Font = THEME.FontBold,
			})
			label({
				Parent = right,
				Position = UDim2.fromOffset(0, 28),
				Size = UDim2.new(1, -80, 0, 18),
				Text = "@" .. plr.Name,
				TextSize = 15,
				TextColor3 = THEME.SubText,
			})
			local back = pillButton(right, "Geri", "tint", 66, 1)
			back.AnchorPoint = Vector2.new(1, 0)
			back.Position = UDim2.fromScale(1, 0)
			back.MouseButton1Click:Connect(function()
				closeDetail()
			end)

			local tags = new("Frame", {
				Parent = right,
				Position = UDim2.fromOffset(0, 52),
				Size = UDim2.new(1, 0, 0, 22),
				BackgroundTransparency = 1,
			}, { list(6, Enum.FillDirection.Horizontal) })
			local premium = plr.MembershipType == Enum.MembershipType.Premium
			chip(tags, premium and "Premium" or "Standart", premium and THEME.Gold or THEME.SubText, 1)
			if plr.AccountAge < 30 then
				chip(tags, "Yeni hesap", THEME.Orange, 2)
			end
			if plr.UserId == game.CreatorId and game.CreatorType == Enum.CreatorType.User then
				chip(tags, "Oyunun sahibi", THEME.Red, 3)
			end
			local friendChip = chip(tags, "Arkadaşın", THEME.Green, 4)
			friendChip.Visible = false
			task.spawn(function()
				local ok, isFriend = pcall(function()
					return LocalPlayer:IsFriendsWith(plr.UserId)
				end)
				friendChip.Visible = ok and isFriend == true
			end)

			local scroll = new("ScrollingFrame", {
				Parent = right,
				Position = UDim2.fromOffset(0, 82),
				Size = UDim2.new(1, 0, 1, -124),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = BLACK,
				ScrollBarImageTransparency = 0.75,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingDirection = Enum.ScrollingDirection.Y,
			}, {
				padding(2, 4, 2, 6),
				new("UIGridLayout", {
					CellSize = UDim2.new(1 / 3, -6, 0, 54),
					CellPadding = UDim2.fromOffset(8, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			})
			local tiles = {}
			for i, stat in ipairs(getStats(plr)) do
				local tile = new("Frame", {
					Parent = scroll,
					LayoutOrder = i,
					BackgroundColor3 = WHITE,
					BackgroundTransparency = 0.55,
				}, { corner(14), glassEdge(0.1, 1) })
				label({
					Parent = tile,
					Position = UDim2.fromOffset(11, 8),
					Size = UDim2.new(1, -18, 0, 16),
					Text = stat[1],
					TextSize = 12,
					Font = THEME.FontMedium,
					TextColor3 = THEME.SubText,
				})
				tiles[i] = {
					Get = stat[2],
					Label = label({
						Parent = tile,
						Position = UDim2.fromOffset(11, 25),
						Size = UDim2.new(1, -18, 0, 20),
						Text = "-",
						TextSize = 16,
						Font = THEME.FontBold,
					}),
				}
			end

			local actions = new("Frame", {
				Parent = right,
				Position = UDim2.new(0, 0, 1, -32),
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundTransparency = 1,
			}, { list(8, Enum.FillDirection.Horizontal) })
			local specBtn = pillButton(actions, "İzle", "glass", 86, 1)
			local tpBtn = pillButton(actions, "Işınlan", "tint", 86, 2)
			local espBtn = pillButton(actions, "ESP aç", "tint", 86, 3)
			local copyBtn = pillButton(actions, "ID kopyala", "tint", 92, 4)

			local function update()
				for _, tile in ipairs(tiles) do
					local ok, value = pcall(tile.Get)
					local text = ok and tostring(value) or "-"
					if tile.Label.Text ~= text then
						tile.Label.Text = text
					end
				end
				local hum = getHumanoid(plr)
				local health, max = hum and hum.Health or 0, hum and hum.MaxHealth or 100
				local ratio = max > 0 and math.clamp(health / max, 0, 1) or 0
				healthText.Text = hum and math.floor(health + 0.5) .. " / " .. math.floor(max + 0.5) or "-"
				tween(healthFill, 0.35, {
					Size = UDim2.fromScale(ratio, 1),
					BackgroundColor3 = ratio > 0.5 and THEME.Green or ratio > 0.25 and THEME.Orange or THEME.Red,
				})
				specBtn.Text = spectating == plr and "Durdur" or "İzle"
				espBtn.Text = espEnabled[plr] and "ESP kapat" or "ESP aç"
			end

			specBtn.MouseButton1Click:Connect(function()
				if spectating == plr then
					stopSpectate()
					notify("İzleme durdu", "Kamera sana geri döndü.")
				else
					startSpectate(plr)
				end
				update()
			end)
			tpBtn.MouseButton1Click:Connect(function()
				teleportTo(plr)
			end)
			espBtn.MouseButton1Click:Connect(function()
				if rows[plr] then
					rows[plr].SetEsp(not espEnabled[plr]) -- listedeki anahtar da değişsin
				end
				update()
			end)
			copyBtn.MouseButton1Click:Connect(function()
				local ok = pcall(function()
					local copy = setclipboard or toclipboard
					copy(tostring(plr.UserId))
				end)
				if ok then
					notify("ID kopyalandı", plr.DisplayName .. ": " .. plr.UserId, THEME.Green)
				else
					notify("Kopyalanamadı", "Bu ortam panoya yazmayı desteklemiyor.", THEME.Red)
				end
			end)

			update()
			task.spawn(function()
				while current == state and state.Frame.Parent do
					if holder.Visible then
						update()
					end
					task.wait(0.25)
				end
			end)
			return body
		end

		-- Satırın panel içindeki yeri: kart buradan büyür ve buraya küçülür
		local function rowRect(plr)
			local scale = viewportScale.Scale
			local row = rows[plr] and rows[plr].Frame
			if row then
				local p, size = row.AbsolutePosition - main.AbsolutePosition, row.AbsoluteSize
				local y = math.clamp(p.Y / scale, 110, WIN_H - 80)
				return UDim2.fromOffset(p.X / scale, y), UDim2.fromOffset(size.X / scale, size.Y / scale)
			end
			return UDim2.fromOffset(WIN_W / 2 - 150, 240), UDim2.fromOffset(300, 66)
		end

		local function restoreContent(time)
			content.Visible = true
			local snap = contentFader.show(time)
			if time == 0 then
				contentFader.clear(snap)
			else
				task.delay(time + 0.05, function()
					if not swipe.Locked then
						contentFader.clear(snap)
					end
				end)
			end
		end

		function openDetail(plr)
			if swipe.Locked or not rows[plr] then
				return
			end
			swipe.Locked = true
			local startPos, startSize = rowRect(plr)
			local state = { Player = plr, Conns = {}, Busy = true }
			current = state
			state.Frame = new("Frame", {
				Parent = main,
				Position = startPos,
				Size = startSize,
				BackgroundColor3 = WHITE,
				BackgroundTransparency = THEME.CardTransparency,
				ZIndex = 4,
			}, { corner(24), glassEdge(0, 1.4), glassFill() })

			contentFader.hide(0.18)
			task.delay(0.2, function()
				if current == state then
					content.Visible = false
				end
			end)
			tween(state.Frame, 0.55, { Position = DETAIL_POS, Size = DETAIL_SIZE }, Enum.EasingStyle.Back)
			jelly.H.V = jelly.H.V + 120

			local body = buildBody(plr, state)
			state.Fader = createFader(body)
			state.Fader.hide(0)
			task.delay(0.22, function()
				if current == state then
					state.Fader.show(0.3)
				end
			end)
			task.delay(0.6, function()
				state.Busy = false
			end)
		end

		-- instant: animasyonsuz kapat; onlyBusy: sadece açılışı yarım kaldıysa kapat
		function closeDetail(instant, onlyBusy)
			local state = current
			if onlyBusy then
				if state and not state.Busy then
					return
				end
				instant = true
			end
			if not state then
				if instant and not swipe.Locked then
					restoreContent(0) -- kapanma animasyonu sürüyorsa tamamla
				end
				return
			end
			current = nil
			swipe.Locked = false
			for _, c in ipairs(state.Conns) do
				c:Disconnect()
			end
			if instant then
				state.Frame:Destroy()
				restoreContent(0)
				return
			end
			state.Fader.hide(0.12)
			local goalPos, goalSize = rowRect(state.Player)
			task.delay(0.06, function()
				tween(state.Frame, 0.36, { Position = goalPos, Size = goalSize })
			end)
			restoreContent(0.35)
			task.delay(0.26, function()
				tween(state.Frame, 0.14, { BackgroundTransparency = 1 })
			end)
			task.delay(0.42, function()
				state.Frame:Destroy()
			end)
		end

		detailPlayer = function()
			return current and current.Player
		end
	end

	-- ---------- SATIRLAR ----------
	local function applySearch()
		local q = searchBox.Text:lower()
		local visible = 0
		for _, r in pairs(rows) do
			local show = q == "" or r.Search:find(q, 1, true) ~= nil
			r.Frame.Visible = show
			if show then
				visible += 1
			end
		end
		countLabel.Text = #Players:GetPlayers() .. " oyuncu"
		emptyLabel.Text = q == "" and "Sunucuda başka oyuncu yok" or "Sonuç bulunamadı"
		emptyLabel.Visible = visible == 0
	end
	searchBox:GetPropertyChangedSignal("Text"):Connect(applySearch)

	local function createRow(plr)
		if plr == LocalPlayer or rows[plr] then
			return
		end

		local row = new("Frame", {
			Parent = playerList,
			Name = plr.DisplayName:lower() .. "_" .. plr.UserId, -- alfabetik sıralama
			Size = UDim2.new(1, 0, 0, 66),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = THEME.CardTransparency,
			ZIndex = 2,
		}, { corner(20), glassEdge(), glassFill() })

		local avatar = new("ImageLabel", {
			Parent = row,
			Position = UDim2.fromOffset(12, 11),
			Size = UDim2.fromOffset(44, 44),
			BackgroundColor3 = Color3.fromRGB(232, 232, 238),
			Image = "",
			ZIndex = 3,
		}, { round(), stroke(WHITE, 0, 2) })
		task.spawn(function()
			avatar.Image = getHeadshot(plr.UserId)
		end)

		label({
			Parent = row,
			Position = UDim2.fromOffset(68, 13),
			Size = UDim2.new(1, -340, 0, 20),
			Text = plr.DisplayName,
			TextSize = 16,
			Font = THEME.FontBold,
			ZIndex = 3,
		})
		label({
			Parent = row,
			Position = UDim2.fromOffset(68, 33),
			Size = UDim2.new(1, -340, 0, 18),
			Text = "@" .. plr.Name,
			TextSize = 14,
			TextColor3 = THEME.SubText,
			ZIndex = 3,
		})

		local right = new("Frame", {
			Parent = row,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(260, 32),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, {
			new("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		-- Satırın boş yerine basınca detay açılır
		local hit = new("TextButton", {
			Parent = row,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			Name = "OpenDetail",
			ZIndex = 2,
		})
		hit.MouseButton1Click:Connect(function()
			openDetail(plr)
		end)

		local specBtn = pillButton(right, "İzle", "glass", 86, 1)
		local tpBtn = pillButton(right, "TP", "tint", 50, 2)
		label({
			Parent = right,
			LayoutOrder = 3,
			Size = UDim2.fromOffset(30, 32),
			Text = "ESP",
			TextSize = 13,
			Font = THEME.FontBold,
			TextColor3 = THEME.SubText,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 3,
		})
		local setEspSwitch = makeSwitch(right, false, function(on)
			setESP(plr, on)
			notify("ESP " .. (on and "açıldı" or "kapandı"), plr.DisplayName .. " (@" .. plr.Name .. ")", on and THEME.Green or THEME.Red)
		end, 4)

		local function updateSpec()
			local active = spectating == plr
			specBtn.Text = active and "Durdur" or "İzle"
		end

		specBtn.MouseButton1Click:Connect(function()
			if spectating == plr then
				stopSpectate()
				notify("İzleme durdu", "Kamera sana geri döndü.")
			else
				startSpectate(plr)
			end
		end)
		tpBtn.MouseButton1Click:Connect(function()
			teleportTo(plr)
		end)

		-- Giriş animasyonu
		local sc = new("UIScale", { Parent = row, Scale = 0.9 })
		tween(sc, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		hit.MouseEnter:Connect(function()
			tween(sc, 0.25, { Scale = 1.012 })
		end)
		hit.MouseLeave:Connect(function()
			tween(sc, 0.25, { Scale = 1 })
		end)
		hit.MouseButton1Down:Connect(function()
			tween(sc, 0.1, { Scale = 0.98 })
		end)

		rows[plr] = {
			Frame = row,
			UpdateSpec = updateSpec,
			SetEsp = setEspSwitch,
			Search = (plr.DisplayName .. " " .. plr.Name):lower(),
		}
		applySearch()
	end

	local function removeRow(plr)
		if detailPlayer() == plr then
			closeDetail()
			notify("Oyuncu ayrıldı", plr.DisplayName .. " oyundan çıktı.", THEME.Orange)
		end
		if spectating == plr then
			stopSpectate()
		end
		setESP(plr, false)
		if rows[plr] then
			rows[plr].Frame:Destroy()
			rows[plr] = nil
		end
		applySearch()
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		createRow(plr)
	end
	applySearch()

	track(Players.PlayerAdded:Connect(createRow))
	track(Players.PlayerRemoving:Connect(function(plr)
		removeRow(plr)
		task.defer(applySearch) -- ayrılan oyuncu listeden bu an sonra düşer
	end))

	-- Panelin kullandıkları: sekme değişince / panel kapanınca detayı, hub kapanınca her şeyi topla
	hub.CloseDetail = closeDetail
	hub.onClose(function()
		closeDetail(true)
		if spectating then
			stopSpectate()
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			setESP(plr, false)
		end
	end)
end
