-- headless smoke harness for bloxfruits.lua (no Roblox)
local fails, warns = 0, {}
local function fail(m) fails = fails + 1; io.write("FAIL: " .. m .. "\n") end

local V3, V2, UD, C3 = {}, {}, {}, {}
V3.__index = V3
function V3.new(a, b, c) return setmetatable({ X = a or 0, Y = b or 0, Z = c or 0 }, V3) end
V3.__add = function(u, v) return V3.new(u.X + v.X, u.Y + v.Y, u.Z + v.Z) end
V3.__sub = function(u, v) return V3.new(u.X - v.X, u.Y - v.Y, u.Z - v.Z) end
V3.__mul = function(u, s) return V3.new(u.X * s, u.Y * s, u.Z * s) end
V3.__div = function(u, s) return V3.new(u.X / s, u.Y / s, u.Z / s) end
function V3.Magnitude() return 0 end
V3.__index = function(t, k) if k == "Magnitude" then return math.sqrt(t.X ^ 2 + t.Y ^ 2 + t.Z ^ 2) end return V3[k] end

V2.__index = V2
function V2.new(a, b) return setmetatable({ X = a or 0, Y = b or 0 }, V2) end
V2.__sub = function(u, v) return V2.new(u.X - v.X, u.Y - v.Y) end

function UD.new(sx, ox, sy, oy) return { X = { Scale = sx or 0, Offset = ox or 0 }, Y = { Scale = sy or 0, Offset = oy or 0 } } end
function UD.fromOffset(x, y) return UD.new(0, x, 0, y) end
function UD.fromScale(x, y) return UD.new(x, 0, y, 0) end
C3.fromRGB = function(r, g, b) return { R = r, G = g, B = b } end
local CFrame = {}
function CFrame.new(v) return { p = v, Position = v } end
local Ud = setmetatable({}, { __index = function(_, k) return UD[k] end })
local Udim2 = setmetatable({}, { __index = function(_, k) return UD[k] end })

local function sig()
	local h = {}
	return {
		Connect = function(_, f) h[#h + 1] = f; return { Disconnect = function() end } end,
		Fire = function(_, ...) for _, f in ipairs(h) do f(...) end end,
	}
end

local insts = {}
local function newInst(class, props)
	local o
	local kids = {}
	o = setmetatable({
		ClassName = class, Name = (props and props.Name) or class, _kids = kids, _props = props or {},
		IsA = function(self, c)
			if c == class then return true end
			if c == "BasePart" and (class == "Part" or class == "MeshPart") then return true end
			if c == "GuiObject" and class:match("Frame$") then return true end
			return false
		end,
		FindFirstChild = function(self, n) for _, k in ipairs(kids) do if k.Name == n then return k end end end,
		FindFirstChildOfClass = function(self, c) for _, k in ipairs(kids) do if k.ClassName == c then return k end end end,
		GetChildren = function(self) return kids end,
		GetDescendants = function(self)
			local out = {}
			for _, k in ipairs(kids) do table.insert(out, k); for _, d in ipairs(k:GetDescendants()) do table.insert(out, d) end end
			return out end,
		WaitForChild = function(self, n) return self:FindFirstChild(n) or newInst("Folder", { Name = n }) end,
		Destroy = function(self) o._dead = true end,
		GetPropertyChangedSignal = function() return sig() end,
	}, {
		__index = function(t, k)
			local p = rawget(t, "_props")[k]
			if p ~= nil then return p end
			if k == "Parent" then return rawget(t, "_parent") end
			if k == "MouseButton1Click" or k == "InputBegan" or k == "InputChanged" or k == "InputEnded" or k == "Heartbeat" or k == "Stepped" or k == "Completed" then
				local s = sig(); rawget(t, "_props")[k] = s; return s
			end
			return nil
		end,
		__newindex = function(t, k, v)
			if k == "Parent" then rawset(t, "_parent", v); if v then table.insert(v._kids, t) end else rawget(t, "_props")[k] = v end
		end,
	})
	for k, v in pairs(props or {}) do o[k] = v end
	o.Name = (props and props.Name) or class
	table.insert(insts, o)
	return o
end
Instance = { new = function(c, p) return newInst(c, p) end }

local Enum = setmetatable({}, { __index = function(_, cat) return setmetatable({}, { __index = function(_, k) return cat .. "." .. k end }) end })
Enum.Font = setmetatable({}, { __index = function(_, k) return k end })

local function obj() return newInst("Part") end

local Remotes = newInst("Folder", { Name = "Remotes" })
Remotes.CommF_ = { InvokeServer = function(_, ...) return 1 end }
Remotes.CommE_ = { FireServer = function() end }

local Enemies = newInst("Folder", { Name = "Enemies" })
for i = 1, 3 do
	local m = newInst("Model", { Name = "Bandit [Lv. 5]" })
	local hr = obj(); hr.Name = "HumanoidRootPart"; hr.Position = V3.new(i, 5, 0); hr.Parent = m
	local hu = newInst("Humanoid", { Health = 100 }); hu.Parent = m
	m.Parent = Enemies
end
local NPCs = newInst("Folder", { Name = "NPCs" })
local qn = newInst("Model", { Name = "Bandit" })
local qh = obj(); qh.Name = "HumanoidRootPart"; qh.Position = V3.new(900, 16, 14300); qh.Parent = qn
qn.Parent = NPCs

local WS = newInst("Workspace", { Name = "Workspace" })
WS.Enemies, WS.NPCs = Enemies, NPCs
Enemies.Parent, NPCs.Parent = WS, WS

local chests = newInst("Folder", { Name = "Chests" })
local ch = newInst("Model", { Name = "Chest (1)" }); local chp = obj(); chp.Parent = ch; chp.Position = V3.new(5, 5, 5); ch.Parent = chests
chests.Parent = WS

local fruit = newInst("Model", { Name = "Rocket-Rocket Fruit" })
local fh = obj(); fh.Name = "Handle"; fh.Position = V3.new(7, 5, 7); fh.Parent = fruit
fruit.Parent = WS

local PlayerGui = newInst("PlayerGui")
local LP = newInst("Player")
LP.Name = "Tester"
LP.PlayerGui = PlayerGui
LP.Data = { Level = { Value = 5 }, Points = { Value = 0 } }
local charParts = newInst("Model", { Name = "Tester" })
local root = obj(); root.Name = "HumanoidRootPart"; root.Position = V3.new(0, 5, 0); root.Parent = charParts
local hum = newInst("Humanoid"); hum.Parent = charParts
hum.EquipTool = function() end
LP.Character = charParts

local Players = { LocalPlayer = LP }
local Heartbeat, UISChanged, UISEnded = sig(), sig(), sig()
local shown = {}
local game = {
	PlaceId = 2753915549, JobId = "job",
	IsLoaded = function() return true end,
	Loaded = sig(),
	GetService = function(_, n)
		return ({
			Players = Players, ReplicatedStorage = { Remotes = Remotes },
			RunService = { Heartbeat = Heartbeat, Stepped = sig() },
			UserInputService = { InputChanged = UISChanged, InputEnded = UISEnded },
			VirtualInputManager = {
				SendMouseButtonEvent = function() end, SendKeyEvent = function() end,
			},
			TweenService = { Create = function(_, _, _, p) p.Completed = sig(); return { Play = function() p.Completed:Fire() end } end },
			StarterGui = { SetCore = function(_, _, t) shown[#shown + 1] = t.Text end },
			HttpService = { JSONEncode = function(_, t) return "{}" end, JSONDecode = function() return {} end },
			Lighting = {}, TeleportService = { Teleport = function() end, TeleportToPlaceInstance = function() end },
			Players2 = nil,
		})[n] or newInst("Folder", { Name = n })
	end,
	HttpGet = function() return "{}" end,
}
workspace = WS
getgenv = getgenv or function() return _G end

local clock = 0
tick = function() clock = clock + 0.01 return clock end
task = {
	spawn = function(f, ...) local ok, e = pcall(f, ...); if not ok then warns[#warns + 1] = e end end,
	wait = function() end,
	defer = function(f) pcall(f) end,
}
warn = function(...) warns[#warns + 1] = table.concat({ ... }, " ") end

_G.game, _G.workspace, _G.Instance = game, WS, Instance
_G.Vector3, _G.Vector2, _G.CFrame = V3, V2, CFrame
_G.UDim2, _G.UDim, _G.Color3, _G.Enum = Udim2, Ud, C3, Enum
_G.task, _G.warn, _G.tick = task, warn, tick
_G.getgenv = function() return _G end

local ok, err = pcall(dofile, "./bloxfruits.lua")
if not ok then fail("load error: " .. tostring(err)) end

local function findFlag(fn)
	for _, o in ipairs(insts) do
		if o._props and type(o._props.Text) == "string" and fn(o._props.Text) then return o end
	end
end
local tf = findFlag(function(t) return t == "Auto Farm Level" end)
if not tf then fail("toggle Auto Farm Level tidak ada") end

-- tick farm
for _ = 1, 40 do Heartbeat:Fire() end
local G = rawget(_G, "MaruClone")
if not G then fail("getgenv().MaruClone tidak diset") end
if G and G.flags.Quest == 1 then fail("x") end
if not G.flags.Quest then end

-- nyalakan toggle lewat klik
local hit
if tf and tf.Parent then
	for _, o in ipairs(tf.Parent:GetChildren()) do
		if o.ClassName == "TextButton" then hit = o end
	end
end
if not hit then fail("hit area toggle tidak ada") else
	hit.MouseButton1Click:Fire()
	if not G.flags.FarmLevel then fail("toggle tidak menyalakan flag") end
	for _ = 1, 40 do Heartbeat:Fire() end
	local pos = root.CFrame and root.CFrame.p
	if not pos then fail("farm tidak teleport ke mob") end
end

-- chest + fruit
for _, k in ipairs({ "AutoChest", "FruitSniper", "FastAttack", "AutoSkill", "AutoHaki", "AutoStats", "Noclip", "Water", "AutoEquip" }) do
	G.flags[k] = true
end
for _ = 1, 60 do Heartbeat:Fire() end
local seenFruitNote = false
for _, t in ipairs(shown) do if t == "Rocket-Rocket" then seenFruitNote = true end end
if not seenFruitNote then fail("fruit sniper tidak mendeteksi Rocket-Rocket") end

if #warns > 0 then fail("loop error: " .. tostring(warns[1])) end
local moved = root.CFrame and root.CFrame.p
if not moved then fail("chest tidak teleport") end

-- unload
if G then G.unload() end
if rawget(_G, "MaruClone") then fail("unload tidak membersihkan getgenv") end
if rawget(_G, "MaruClone") and getgenv().MaruClone then fail("unload leak") end

if #shown == 0 then fail("tidak ada notifikasi") end
if #warns > 0 then io.write("warns=" .. #warns .. " ")
io.write("warns: " .. #warns .. " (" .. tostring(warns[1]) .. ")\n") end
io.write(("fails=%d notes=%d\n"):format(fails, #shown))
os.exit(fails == 0 and 0 or 1)
