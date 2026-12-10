--[[
	MaruClone - Blox Fruits
	Client-side utility hub. Mobile friendly, no external UI lib.
	Loader:
		loadstring(game:HttpGet("https://raw.githubusercontent.com/rsyyd/Lhare-HUB/main/bloxfruits.lua"))()
]]

if getgenv().MaruClone then pcall(function() getgenv().MaruClone.unload() end) end

local Players      = game:GetService("Players")
local RS           = game:GetService("ReplicatedStorage")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local VIM          = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")
local HttpService  = game:GetService("HttpService")
local StarterGui   = game:GetService("StarterGui")

local LP     = Players.LocalPlayer
local Places = { [2753915549] = true, [4442272183] = true, [7449423635] = true }

if not game:IsLoaded() then game.Loaded:Wait() end

local Notify = function(t, d)
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = t, Text = d, Duration = 4 })
	end)
end

if not Places[game.PlaceId] then
	Notify("MaruClone", "Bukan map Blox Fruits")
	return
end

---------------------------------------------------------------------------
-- state
---------------------------------------------------------------------------

local Flags = {
	FarmLevel = false, AutoChest = false, FruitSniper = false, BringFruit = true,
	StoreFruit = false, AutoEquip = true, FastAttack = false, AutoSkill = false, AutoHaki = false,
	Noclip = false, Water = false, AntiAfk = true, AutoStats = false,
	StatName = "Melee", HopLow = false, HopAt = 30,
}

local S = { quest = nil, stuck = 0, starting = false, unloaded = false, conns = {} }
local function track(c) table.insert(S.conns, c); return c end

local Stats  = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }

local Tp = {
	{ "Windmill Village",   Vector3.new(917, 16, 14300) },
	{ "Middle Town",        Vector3.new(-655, 14, 1190)  },
	{ "Jungle",             Vector3.new(-1220, 8, -1600) },
	{ "Pirate Village",     Vector3.new(-1450, 8, 3900)  },
	{ "Desert",             Vector3.new(780, 5, 4200)    },
	{ "Snow Island",        Vector3.new(100, 5, -5200)   },
	{ "Frost Adventure",    Vector3.new(-370, 5, -6400)  },
	{ "Marine Fortress",    Vector3.new(-4900, 8, 4200)  },
	{ "Sky Island",         Vector3.new(-180, 760, -570) },
	{ "Colosseum",          Vector3.new(-1400, 8, -3200) },
	{ "Prison",             Vector3.new(4850, 8, 800)    },
	{ "Magma Village",      Vector3.new(-5250, 8, 850)   },
	{ "Underwater City",    Vector3.new(-15500, 5, 600)  },
	{ "Fountain City",      Vector3.new(5250, 620, 420)  },
	{ "Cafe",               Vector3.new(-380, 74, 260)   },
	{ "Mansion",            Vector3.new(-750, 3850, 610) },
	{ "Sea Beast (Spawn)",  Vector3.new(0, 80, 0)        },
}

local Quest = {
	{ 5, "Bandit" }, { 10, "Monkey" }, { 20, "Brute" }, { 30, "Pirate" },
	{ 40, "Swan Pirate" }, { 60, "Gorilla" }, { 75, "Raider" }, { 90, "Buccaneer" },
	{ 110, "Desert Bandit" }, { 130, "Desert Officer" }, { 150, "Snow Bandit" },
	{ 175, "Snowman" }, { 200, "Chief Petty Officer" }, { 220, "Sky Bandit" },
	{ 250, "Dark Master" }, { 275, "Prisoner" }, { 300, "Dangerous Prisoner" },
	{ 330, "Toga Warrior" }, { 350, "Gladiator" }, { 375, "Military Soldier" },
	{ 400, "Military Spy" }, { 425, "Fishman Genin" }, { 450, "Fishman Warrior" },
	{ 475, "Fishman Commander" }, { 500, "Mutant 1" }, { 550, "Mutant 2" },
	{ 600, "Mutant 3" }, { 650, "Mutant 4" }, { 700, "Mutant 5" },
	{ 750, "Mutant 6" }, { 800, "Mutant 7" }, { 850, "Mutant 8" },
	{ 900, "Mutant 9" }, { 950, "Mutant 10" }, { 1000, "Mutant 11" },
	{ 1100, "Mutant 12" }, { 1200, "Mutant 13" }, { 1300, "Mutant 14" },
	{ 1400, "Mutant 15" }, { 1500, "Mutant 16" },
}

local FruitList = {
	"Rocket-Rocket", "Spin-Spin", "Chop-Chop", "Spring-Spring", "Bomb-Bomb",
	"Smoke-Smoke", "Spike-Spike", "Flame-Flame", "Falcon-Falcon", "Ice-Ice",
	"Sand-Sand", "Dark-Dark", "Diamond-Diamond", "Light-Light", "Rubber-Rubber",
	"Barrier-Barrier", "Ghost-Ghost", "Magma-Magma", "Door-Door", "Revive-Revive",
	"String-String", "Bird-Bird: Phoenix", "Human-Human: Buddha", "Quake-Quake",
	"Love-Love", "Spider-Spider", "Sound-Sound", "Phoenix-Phoenix", "Rumble-Rumble",
	"Paw-Paw", "Gravity-Gravity", "Dough-Dough", "Shadow-Shadow", "Venom-Venom",
	"Control-Control", "Spirit-Spirit", "Dragon-Dragon", "Leopard-Leopard",
	"Kitsune-Kitsune", "Yeti-Yeti", "Gas-Gas", "Blade-Blade",
}

---------------------------------------------------------------------------
-- helpers
---------------------------------------------------------------------------

local function char() return LP.Character end
local function hrp()
	local c = char()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function remote()
	return RS:FindFirstChild("Remotes")
end
local function invoke(name, ...)
	local r = remote()
	if not r or not r:FindFirstChild("CommF_") then return nil end
	local ok, res = pcall(function(...) return r.CommF_:InvokeServer(name, ...) end, ...)
	return ok and res or nil
end
local function fire(name, ...)
	local r = remote()
	if not r or not r:FindFirstChild("CommE_") then return end
	pcall(function(...) r.CommE_:FireServer(name, ...) end, ...)
end

local function tp(pos, tween)
	local p = hrp()
	if not p then return end
	if tween and (p.Position - pos).Magnitude > 40 then
		local t = TweenService:Create(p, TweenInfo.new(0.25, Enum.EasingStyle.Linear), { CFrame = CFrame.new(pos) })
		t:Play()
		t.Completed:Wait()
	else
		p.CFrame = CFrame.new(pos)
	end
end

local function nearest(list, pos)
	local best, dist = nil, math.huge
	for _, v in pairs(list) do
		local part = v:IsA("BasePart") and v or v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
		if part then
			local d = (part.Position - pos).Magnitude
			if d < dist then best, dist = part, d end
		end
	end
	return best
end

local function mobs(name)
	local out, e = {}, workspace:FindFirstChild("Enemies")
	if not e then return out end
	for _, m in pairs(e:GetChildren()) do
		if m.Name:match("^" .. name:gsub("%p", "%%%0")) and m:FindFirstChild("HumanoidRootPart") then
			local h = m:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 then table.insert(out, m) end
		end
	end
	return out
end

local function npc(name)
	local n = workspace:FindFirstChild("NPCs")
	if not n then return nil end
	for _, v in pairs(n:GetChildren()) do
		if v.Name:match("^" .. name:gsub("%p", "%%%0")) and v:FindFirstChild("HumanoidRootPart") then
			return v
		end
	end
end

local function chests()
	local out, c = {}, workspace:FindFirstChild("Chests")
	if not c then return out end
	for _, v in pairs(c:GetChildren()) do
		local part = v:IsA("BasePart") and v or v.PrimaryPart or v:FindFirstChild("Chest")
		if part and v.Name ~= "ChestSteal" and part.Transparency ~= 1 then table.insert(out, part) end
	end
	return out
end

local function isFruit(n)
	local base = n:gsub(" Fruit$", "")
	for _, f in ipairs(FruitList) do
		if base == f then return true end
	end
	return false
end

local function fruits()
	local out = {}
	for _, v in pairs(workspace:GetChildren()) do
		if v:IsA("Model") and v:FindFirstChild("Handle") and isFruit(v.Name) then
			table.insert(out, v)
		end
	end
	return out
end

local function equipTool(kind)
	local c, h = char(), nil
	if not c then return end
	h = c:FindFirstChildOfClass("Humanoid")
	if not h then return end
	local cur = c:FindFirstChildOfClass("Tool")
	if cur and cur.Name:match(kind) then return end
	for _, v in pairs(c:GetChildren()) do
		if v:IsA("Tool") and v.Name:match(kind) then
			pcall(function() h:EquipTool(v) end)
			return
		end
	end
end

local function click()
	if not hrp() then return end
	VIM:SendMouseButtonEvent(0, 0, 0, true, game, 1)
	VIM:SendMouseButtonEvent(0, 0, 0, false, game, 1)
end

local function attack()
	local c = char()
	if not c then return end
	local t = c:FindFirstChildOfClass("Tool")
	if t then pcall(function() t:Activate() end) end
	click()
end

local function questFor(lvl)
	local pick = Quest[1]
	for _, q in ipairs(Quest) do
		if lvl >= q[1] then pick = q end
	end
	return pick
end

local function startQuest()
	if S.starting then return end
	local p = hrp()
	if not p or not LP.Data then return end
	S.starting = true
	pcall(function()
		local q = questFor(LP.Data.Level.Value)
		local n = npc(q[2])
		if not n then return end
		local dist = (n.HumanoidRootPart.Position - p.Position).Magnitude
		if dist > 30 then
			tp(n.HumanoidRootPart.Position + Vector3.new(0, 3, 0), true)
			task.wait(0.3)
		end
		invoke("StartQuest", q[2], q[1])
		S.quest = q[2]
	end)
	S.starting = false
end

local function questActive()
	local l = LP.PlayerGui:FindFirstChild("Main")
	if not l then return false end
	local f = l:FindFirstChild("Quest")
	return f and f.Visible
end

---------------------------------------------------------------------------
-- UI toolkit
---------------------------------------------------------------------------

local function inst(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do if k ~= "Parent" then o[k] = v end end
	if parent then o.Parent = parent end
	return o
end

local THEME = {
	bg      = Color3.fromRGB(18, 18, 22),
	panel   = Color3.fromRGB(26, 26, 32),
	rail    = Color3.fromRGB(14, 14, 18),
	accent  = Color3.fromRGB(120, 170, 255),
	text    = Color3.fromRGB(232, 232, 240),
	dim     = Color3.fromRGB(150, 150, 165),
	on      = Color3.fromRGB(90, 200, 130),
}

local gui = inst("ScreenGui", {
	Name = "MaruClone", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999,
}, LP:WaitForChild("PlayerGui"))

local win = inst("Frame", {
	Size = UDim2.fromOffset(320, 400), Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = THEME.bg,
	BorderSizePixel = 0, Visible = true, Active = true, ClipsDescendants = true,
}, gui)
inst("UICorner", { CornerRadius = UDim.new(0, 10) }, win)
inst("UIStroke", { Color = Color3.fromRGB(45, 45, 55), Thickness = 1 }, win)

local bar = inst("Frame", {
	Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = THEME.rail, BorderSizePixel = 0,
}, win)
inst("TextLabel", {
	Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(10, 0),
	BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13,
	TextColor3 = THEME.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "MaruClone  |  Blox Fruits",
}, bar)
local close = inst("TextButton", {
	Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -32, 0, 4),
	BackgroundColor3 = Color3.fromRGB(45, 45, 55), Text = "x", TextColor3 = THEME.text,
	Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0, AutoButtonColor = true,
}, bar)
inst("UICorner", { CornerRadius = UDim.new(0, 6) }, close)

local rail = inst("Frame", {
	Size = UDim2.new(0, 78, 1, -34), Position = UDim2.fromOffset(0, 34),
	BackgroundColor3 = THEME.rail, BorderSizePixel = 0,
}, win)
local body = inst("ScrollingFrame", {
	Size = UDim2.new(1, -78, 1, -44), Position = UDim2.fromOffset(78, 34),
	BackgroundColor3 = THEME.bg, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = THEME.accent, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
}, win)
inst("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6) }, body)
inst("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, body)

local tabs = {}
local function openTab(i)
	for _, t in pairs(tabs) do
		t.btn.BackgroundColor3 = THEME.panel
		t.btn.TextColor3 = THEME.dim
		t.page.Visible = false
	end
	local e = tabs[i]
	if e then
		e.btn.BackgroundColor3 = THEME.bg
		e.btn.TextColor3 = THEME.accent
		e.page.Visible = true
	end
end
local function tab(name)
	local b = inst("TextButton", {
		Size = UDim2.new(1, -8, 0, 30), Position = UDim2.new(0, 4, 0, #tabs * 32),
		BackgroundColor3 = THEME.panel, Text = name, TextColor3 = THEME.dim,
		Font = Enum.Font.Gotham, TextSize = 11, BorderSizePixel = 0,
	}, rail)
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	local page = inst("Frame", {
		Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, Visible = false,
		LayoutOrder = #tabs + 1, AutomaticSize = Enum.AutomaticSize.Y,
	}, body)
	inst("UIListLayout", { Padding = UDim.new(0, 5) }, page)
	local entry = { btn = b, page = page }
	table.insert(tabs, entry)
	local i = #tabs
	b.MouseButton1Click:Connect(function() openTab(i) end)
	return page
end

local function row(page, h)
	return inst("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = THEME.panel, BorderSizePixel = 0 }, page)
end

local function toggle(page, label, flag, cb)
	local r = row(page, 30)
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, r)
	inst("TextLabel", {
		Size = UDim2.new(1, -50, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left, Text = label,
	}, r)
	local pill = inst("Frame", {
		Size = UDim2.fromOffset(34, 16), Position = UDim2.new(1, -42, 0.5, -8),
		BackgroundColor3 = Color3.fromRGB(60, 60, 70), BorderSizePixel = 0,
	}, r)
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
	local knob = inst("Frame", { Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = THEME.text, BorderSizePixel = 0 }, pill)
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local function paint(on)
		pill.BackgroundColor3 = on and THEME.on or Color3.fromRGB(60, 60, 70)
		knob.Position = on and UDim2.new(1, -14, 0, 2) or UDim2.fromOffset(2, 2)
	end
	local hit = inst("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, r)
	hit.MouseButton1Click:Connect(function()
		Flags[flag] = not Flags[flag]
		paint(Flags[flag])
		if cb then task.spawn(cb, Flags[flag]) end
	end)
	paint(Flags[flag])
	if cb and Flags[flag] then task.spawn(cb, true) end
	return r
end

local function button(page, label, cb, color)
	local b = inst("TextButton", {
		Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = color or THEME.panel,
		Text = label, TextColor3 = THEME.text, Font = Enum.Font.Gotham, TextSize = 11,
		BorderSizePixel = 0, AutoButtonColor = true,
	}, page)
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	b.MouseButton1Click:Connect(function() task.spawn(cb) end)
	return b
end

local function label(page, text)
	return inst("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = text,
		Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = THEME.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, page)
end

local function select(page, key, options, flag)
	local r = row(page, 0)
	r.Size = UDim2.new(1, 0, 0, 26)
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, r)
	local b = inst("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = THEME.panel, Text = "  " .. key .. ": " .. tostring(Flags[flag]),
		TextColor3 = THEME.text, Font = Enum.Font.Gotham, TextSize = 11,
		BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left,
	}, r)
	local idx = 1
	for i, v in ipairs(options) do
		if v == Flags[flag] then idx = i end
	end
	b.MouseButton1Click:Connect(function()
		idx = idx % #options + 1
		Flags[flag] = options[idx]
		b.Text = "  " .. key .. ": " .. tostring(options[idx])
	end)
	return r
end

-- drag
do
	local dragging, start, origin
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true; start = i.Position; origin = win.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not dragging then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - start
			win.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
end

local fab = inst("TextButton", {
	Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 12, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = THEME.panel, Text = "M", TextColor3 = THEME.accent, Font = Enum.Font.GothamBlack,
	TextSize = 16, BorderSizePixel = 0, Visible = false,
}, gui)
inst("UICorner", { CornerRadius = UDim.new(1, 0) }, fab)
fab.MouseButton1Click:Connect(function()
	win.Visible = true
	fab.Visible = false
end)
close.MouseButton1Click:Connect(function()
	win.Visible = false
	fab.Visible = true
end)

---------------------------------------------------------------------------
-- feature loops
---------------------------------------------------------------------------

local function loop(cond, interval, fn)
	track(RunService.Heartbeat:Connect(function()
		if S.unloaded or not cond() then return end
		local ok, err = pcall(fn)
		if not ok then warn("[MaruClone]", err) end
	end))
end

local lastChest, lastFruit, lastSkill, lastAfk = 0, 0, 0, 0
local seenFruit = setmetatable({}, { __mode = "k" })

loop(function() return Flags.FarmLevel end, 0, function()
	local p = hrp()
	if not p then return end
	if not LP.Data then return end

	if not S.quest or not questActive() then
		startQuest()
		S.stuck = 0
	end
	if Flags.AutoEquip then equipTool("Melee") end
	local list = mobs(S.quest or "")
	if #list == 0 then
		S.stuck = S.stuck + 1
		if S.stuck > 240 then
			invoke("AbandonQuest")
			S.quest, S.stuck = nil, 0
		end
		return
	end
	S.stuck = 0
	local target = nearest(list, p.Position)
	if not target then return end
	p.CFrame = CFrame.new(target.Position + Vector3.new(0, 4, 2))
	attack()
end)

loop(function() return Flags.AutoChest end, 0, function()
	local now = tick()
	if now - lastChest < 0.4 then return end
	lastChest = now
	local list = chests()
	if #list == 0 then return end
	local p = hrp()
	if not p then return end
	local t = nearest(list, p.Position)
	if t then p.CFrame = CFrame.new(t.Position + Vector3.new(0, 3, 0)) end
end)

loop(function() return Flags.FruitSniper end, 0, function()
	local now = tick()
	if now - lastFruit < 0.6 then return end
	lastFruit = now
	for _, f in pairs(fruits()) do
		local name = f.Name:gsub(" Fruit$", "")
		if not seenFruit[f] then
			seenFruit[f] = true
			Notify("Fruit", name)
			if Flags.BringFruit and hrp() then
				local h = f:FindFirstChild("Handle")
				if h then hrp().CFrame = CFrame.new(h.Position + Vector3.new(0, 3, 0)) end
			end
			if Flags.StoreFruit then
				task.wait(0.6)
				invoke("StoreFruit", f.Name)
			end
		end
	end
end)

loop(function() return Flags.FastAttack end, 0, function()
	if tick() - lastSkill < 0.05 then return end
	lastSkill = tick()
	attack()
end)

loop(function() return Flags.AutoSkill end, 0, function()
	if tick() - lastSkill < 0.7 then return end
	lastSkill = tick()
	for _, k in ipairs({ "Z", "X", "C", "V", "B", "N" }) do
		VIM:SendKeyEvent(true, k, false, game)
		VIM:SendKeyEvent(false, k, false, game)
	end
end)

loop(function() return Flags.AutoHaki end, 0, function()
	VIM:SendKeyEvent(true, "Z", false, game)
	VIM:SendKeyEvent(false, "Z", false, game)
end)

loop(function() return Flags.AutoStats end, 0, function()
	if LP.Data and LP.Data.Points.Value > 0 then
		invoke("AddPoint", Flags.StatName, LP.Data.Points.Value)
	end
end)

loop(function() return Flags.Noclip end, 0, function()
	local c = char()
	if not c then return end
	for _, v in pairs(c:GetDescendants()) do
		if v:IsA("BasePart") then v.CanCollide = false end
	end
end)

loop(function() return Flags.Water end, 0, function()
	local p = hrp()
	if not p then return end
	if p.Position.Y < 2 then
		p.AssemblyLinearVelocity = Vector3.new(p.AssemblyLinearVelocity.X * 0.9, 45, p.AssemblyLinearVelocity.Z * 0.9)
	end
end)

loop(function() return Flags.AntiAfk end, 0, function()
	if tick() - lastAfk < 60 then return end
	lastAfk = tick()
	VIM:SendKeyEvent(true, "W", false, game)
	task.wait(0.3)
	VIM:SendKeyEvent(false, "W", false, game)
end)

---------------------------------------------------------------------------
-- auto hop
---------------------------------------------------------------------------

track(RunService.Heartbeat:Connect(function()
	if not Flags.HopLow or not LP.Data then return end
	if LP.Data.Level.Value >= Flags.HopAt then return end
	Flags.HopLow = false
	task.spawn(function()
		local ok = pcall(function()
			local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
			local res = HttpService:JSONDecode(game:HttpGet(url))
			for _, srv in pairs(res.data) do
				if srv.playing < srv.maxPlayers - 10 and srv.id ~= game.JobId then
					game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, srv.id)
					return
				end
			end
		end)
		if not ok then Notify("Hop", "gagal, coba manual") end
	end)
end))

---------------------------------------------------------------------------
-- pages
---------------------------------------------------------------------------

local pMain = tab("Main")
toggle(pMain, "Auto Farm Level", "FarmLevel")
toggle(pMain, "Fast Attack", "FastAttack")
toggle(pMain, "Auto Equip Melee", "AutoEquip")
toggle(pMain, "Auto Skill (Z X C V B N)", "AutoSkill")
toggle(pMain, "Auto Chest", "AutoChest")
toggle(pMain, "Auto Buso/Haki", "AutoHaki")
select(pMain, "Stat", Stats, "StatName")
toggle(pMain, "Auto Allocate Stat", "AutoStats")
button(pMain, "Reroll Race", function() invoke("Alchemist", "1") end)
button(pMain, "Reset Stats", function() invoke("ResetStats") end)

local pFruit = tab("Fruit")
toggle(pFruit, "Fruit Sniper", "FruitSniper")
toggle(pFruit, "Auto Bring", "BringFruit")
toggle(pFruit, "Auto Store", "StoreFruit")
button(pFruit, "Scan Fruit Sekarang", function()
	local n = #fruits()
	Notify("Fruit", n .. " fruit di map")
	for _, f in pairs(fruits()) do Notify("Fruit", f.Name) end
end)
label(pFruit, "Auto Buy (pilih sendiri di shop)")

local pTp = tab("Teleport")
for _, t in ipairs(Tp) do
	button(pTp, t[1], function() tp(t[2], true) end)
end

local pMisc = tab("Misc")
toggle(pMisc, "Noclip", "Noclip", function(on)
	if on then return end
	local c = char()
	if not c then return end
	for _, v in pairs(c:GetDescendants()) do
		if v:IsA("BasePart") then v.CanCollide = true end
	end
end)
toggle(pMisc, "Walk On Water", "Water")
toggle(pMisc, "Anti AFK", "AntiAfk")
button(pMisc, "Fullbright", function()
	local l = game:GetService("Lighting")
	l.Brightness = 3
	l.ClockTime = 14
	l.FogEnd = 1e6
	l.GlobalShadows = false
end)
button(pMisc, "Reset Character", function()
	if char() then char():BreakJoints() end
end)
button(pMisc, "Rejoin Server", function()
	game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
end)
toggle(pMisc, "Hop kalau level di bawah", "HopLow")
label(pMisc, "target level: " .. Flags.HopAt)

local pCfg = tab("Config")
button(pCfg, "Simpan Config", function()
	if not writefile then return Notify("Config", "executor tanpa file io") end
	writefile("MaruClone.json", HttpService:JSONEncode(Flags))
	Notify("Config", "tersimpan")
end)
button(pCfg, "Muat Config", function()
	if not (isfile and isfile("MaruClone.json")) then return Notify("Config", "belum ada") end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, readfile("MaruClone.json"))
	if not ok then return end
	for k, v in pairs(data) do
		if Flags[k] ~= nil and type(Flags[k]) == type(v) then Flags[k] = v end
	end
	Notify("Config", "dimuat, buka ulang script untuk tampilan")
end)
label(pCfg, "Key: " .. tostring(getgenv().Key or "-"))

openTab(1)

---------------------------------------------------------------------------
-- unload
---------------------------------------------------------------------------

getgenv().MaruClone = {
	flags = Flags,
	unload = function()
		S.unloaded = true
		for k in pairs(Flags) do Flags[k] = false end
		for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
		if gui then gui:Destroy() end
		getgenv().MaruClone = nil
	end,
}

Notify("MaruClone", "loaded - " .. LP.Name)
