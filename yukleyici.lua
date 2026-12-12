-- ENES HUB - YÜKLEYİCİ
-- Sadece bunu çalıştır: önce paneli, sonra panelin içine dört sekmeyi yükler.

local LINKS = {
	panel = "https://raw.githubusercontent.com/Enes03232/EnesGui/main/panel.lua",
	home = "https://raw.githubusercontent.com/Enes03232/EnesGui/main/home.lua",
	main = "https://raw.githubusercontent.com/Enes03232/EnesGui/main/main.lua",
	universal = "https://raw.githubusercontent.com/Enes03232/EnesGui/main/universal.lua",
	game = "https://raw.githubusercontent.com/Enes03232/EnesGui/main/game.lua",
}

-- Panel bir sekme istediğinde, panelde yazan adrese değil yukarıdaki linke gidilir
local function getTab(url)
	local name = url:match("(%a+)%.lua$")
	return game:HttpGet(name and LINKS[name:lower()] or url)
end

local function fail(message)
	warn("[Enes HUB] " .. message)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Enes HUB açılamadı",
			Text = message,
			Duration = 8,
		})
	end)
end

local function downloadPanel()
	for try = 1, 3 do
		local ok, code = pcall(function()
			return game:HttpGet(LINKS.panel)
		end)
		if ok and type(code) == "string" and code ~= "" and not code:find("^404") then
			return code
		end
		if try < 3 then
			task.wait(1)
		end
	end
	return nil
end

local code = downloadPanel()
if not code then
	return fail("panel.lua indirilemedi. İnterneti ve GitHub linkini kontrol et.")
end

code = code:gsub("game:HttpGet%(", "EnesHubGetTab(")
local panel, err = loadstring("local EnesHubGetTab = ... " .. code, "=panel.lua")
if not panel then
	return fail("panel.lua bozuk: " .. tostring(err))
end
panel(getTab)
