--[[═══════════════════════════════════════════════════════════════════════════════
  WEB CREATE OFICIAL · v9 · UN ARCHIVO
  Gate de key · bienvenida · temas · under kill automático · kill all · chams
═══════════════════════════════════════════════════════════════════════════════]]

local BOOT, BOOTERR = pcall(function()

-- ─────────────────────────────────────────────── 1. servicios
local cloneref = cloneref or function(o) return o end
local Players    = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UIS        = cloneref(game:GetService("UserInputService"))
local Tween      = cloneref(game:GetService("TweenService"))
local Lighting   = cloneref(game:GetService("Lighting"))
local VU         = cloneref(game:GetService("VirtualUser"))
local Http       = cloneref(game:GetService("HttpService"))
local MPS        = cloneref(game:GetService("MarketplaceService"))
local Stats      = cloneref(game:GetService("Stats"))
local LP         = Players.LocalPlayer

pcall(function() if setthreadidentity then setthreadidentity(8) end end)
if _G.__WC then pcall(function() _G.__WC.unload() end) end

local HAS_DRAW  = type(Drawing) == "table" and type(Drawing.new) == "function"
local HAS_HOOK  = type(hookmetamethod) == "function" and type(newcclosure) == "function"
local HAS_TOUCH = type(firetouchinterest) == "function"

local function guiParent()
    if gethui then local ok, h = pcall(gethui) if ok and h then return h end end
    return cloneref(game:GetService("CoreGui"))
end

-- ─────────────────────────────────────────────── 2. utilidades
local function safe(fn, ...)
    local r = table.pack(pcall(fn, ...))
    if not r[1] then return nil end
    return table.unpack(r, 2, r.n)
end
local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
local function rnd(v) return math.floor(v + 0.5) end
local function round2(v) return math.floor(v * 100 + 0.5) / 100 end
local function getChar() return LP.Character or LP.CharacterAdded:Wait() end
local function getHRP() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function alive() local h = getHum() return h and h.Health > 0 end
local function dist3(a, b) return (a - b).Magnitude end
local function isPlayerModel(m) return Players:GetPlayerFromCharacter(m) ~= nil end

local ping, fps, frames = 0, 0, 0
task.spawn(function()
    while true do
        task.wait(2)
        pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
    end
end)
RunService.RenderStepped:Connect(function() frames = frames + 1 end)
task.spawn(function() while true do task.wait(1) fps = frames frames = 0 end end)

-- ─────────────────────────────────────────────── 3. config
local FILE = "webcreate_v9.json"
local CFG = {
    silent = false, part = "Head", aimFov = 180, chance = 100,
    visibleOnly = false, team = true, players = true, npcs = true,
    trigger = false, priority = "Ángulo", prediction = 0.1, smoothing = 0,
    expander = 0, sticky = true, ignoreDead = true,
    aura = false, auraRange = 20, auraDelay = 0.12,
    autoKill = false, autoKillRange = 150,
    underKill = false, underKillRange = 400, underDepth = 6, underReturn = true,
    esp = false, box = true, name = true, dist = true, hp = true, hpText = true,
    angle = false, height = false, weapon = false, tracer = false, arrow = false,
    fillBox = false, espMax = 1200, espPlayers = true, espNpcs = true,
    chams = false, visColor = true, fovCircle = false, fovSize = 200,
    fullbright = false, nofog = false,
    speed = 16, jump = 50, fov = 70,
    fly = false, flySpeed = 55, safeFly = true, flyReturn = false,
    noclip = false, infJump = false, bhop = false,
    god = false, shield = false, autoHeal = false, freezeHP = false,
    antiAfk = true, antiVoid = true,
    accent = Color3.fromRGB(228, 26, 26), bg = Color3.fromRGB(34, 12, 48),
    bg2 = Color3.fromRGB(9, 3, 14), text = Color3.fromRGB(255, 255, 255),
    radius = 12, thickness = 2, opacity = 0,
    avatar = "rbxassetid://13347535978",
    game = "Universal", special = false,
}

if writefile and readfile and isfile then
    pcall(function()
        if isfile(FILE) then
            local d = Http:JSONDecode(readfile(FILE))
            for k, v in pairs(d) do
                if CFG[k] ~= nil and type(v) == type(CFG[k]) then
                    if typeof(v) == "Color3" then
                        CFG[k] = Color3.new(v.R or 1, v.G or 1, v.B or 1)
                    else
                        CFG[k] = v
                    end
                end
            end
        end
    end)
end
local function saveCfg()
    if not writefile then return end
    pcall(function()
        local o = {}
        for k, v in pairs(CFG) do
            if typeof(v) == "Color3" then o[k] = { R = v.R, G = v.G, B = v.B }
            elseif type(v) ~= "table" and type(v) ~= "Instance" then o[k] = v end
        end
        writefile(FILE, Http:JSONEncode(o))
    end)
end
local function loadCfg()
    if not readfile or not isfile then return false end
    local ok = pcall(function()
        if isfile(FILE) then
            local d = Http:JSONDecode(readfile(FILE))
            for k, v in pairs(d) do
                if CFG[k] ~= nil and type(v) == type(CFG[k]) then
                    if typeof(v) == "Color3" then CFG[k] = Color3.new(v.R or 1, v.G or 1, v.B or 1)
                    else CFG[k] = v end
                end
            end
        end
    end)
    return ok
end

-- ─────────────────────────────────────────────── 4. notificaciones
local queue = {}
local function notify(t) queue[#queue + 1] = tostring(t) end

-- ─────────────────────────────────────────────── 5. escáner
local npcs = {}
local allyCache = setmetatable({}, { __mode = "k" })
local visCache = setmetatable({}, { __mode = "k" })

local function isAlly(m)
    if not m or m == LP.Character then return true end
    local pl = Players:GetPlayerFromCharacter(m)
    if pl then return pl.Team ~= nil and LP.Team ~= nil and pl.Team == LP.Team end
    local c = allyCache[m]
    if c and os.clock() - c.t < 0.6 then return c.v end
    local v = false
    for _, a in ipairs({ "Owner", "OwnerId", "Master", "Summoner", "Creator" }) do
        local at = m:GetAttribute(a)
        if at then
            if typeof(at) == "Instance" then v = at == LP or at == LP.Character
            elseif type(at) == "number" then v = at == LP.UserId
            elseif type(at) == "string" then v = at == LP.Name end
        end
    end
    allyCache[m] = { v = v, t = os.clock() }
    return v
end

local function scanNpcs()
    local f = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Humanoid") and d.Health > 0 then
            local m = d.Parent
            if m and m:IsA("Model") and not isPlayerModel(m) and m ~= LP.Character then
                if m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart then f[m] = true end
            end
        end
    end
    npcs = f
end

local function rootOf(m) return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart end

local rayP = RaycastParams.new()
rayP.FilterType = Enum.RaycastFilterType.Exclude

local function visible(m, part)
    local c = visCache[m]
    if c and os.clock() - c.t < 0.22 then return c.v end
    local v = false
    pcall(function()
        rayP.FilterDescendantsInstances = { LP.Character, m }
        v = workspace:Raycast(workspace.CurrentCamera.CFrame.Position, part.Position - workspace.CurrentCamera.CFrame.Position, rayP) == nil
    end)
    visCache[m] = { v = v, t = os.clock() }
    return v
end

local function candidates()
    local out, my = {}, getHRP()
    if not my then return out end
    if CFG.players then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local h = p.Character:FindFirstChildOfClass("Humanoid")
                local r = rootOf(p.Character)
                if h and r and (not CFG.ignoreDead or h.Health > 0) and (not CFG.team or not isAlly(p.Character)) then
                    out[#out + 1] = { model = p.Character, hum = h, root = r, pl = p, d = dist3(r.Position, my.Position) }
                end
            end
        end
    end
    if CFG.npcs then
        for m in pairs(npcs) do
            if m.Parent then
                local h = m:FindFirstChildOfClass("Humanoid")
                local r = rootOf(m)
                if h and r and (not CFG.ignoreDead or h.Health > 0) and not isAlly(m) then
                    out[#out + 1] = { model = m, hum = h, root = r, d = dist3(r.Position, my.Position) }
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.d < b.d end)
    return out
end

task.spawn(function() while true do task.wait(1.0) pcall(scanNpcs) end end)

-- ─────────────────────────────────────────────── 6. hitbox
local hbFolder = Instance.new("Folder")
hbFolder.Name = "WC_Hitbox"
hbFolder.Parent = workspace

local function setExpander(size)
    for _, c in ipairs(hbFolder:GetChildren()) do c:Destroy() end
    if size <= 0 then return end
    for _, e in ipairs(candidates()) do
        local hb = Instance.new("Part")
        hb.Name = "HB"
        hb.Size = Vector3.new(size, size, size)
        hb.Transparency = 1
        hb.CanCollide = false
        hb.CanQuery = false
        hb.Massless = true
        hb.Parent = hbFolder
        local w = Instance.new("Weld")
        w.Part0 = e.root
        w.Part1 = hb
        w.Parent = hb
        hb.CFrame = e.root.CFrame
    end
end

-- ─────────────────────────────────────────────── 7. chams (en workspace)
local chamFolder = Instance.new("Folder")
chamFolder.Name = "WC_Chams"
chamFolder.Parent = workspace
local chams = {}

local function clearChams()
    for m, h in pairs(chams) do if h then h:Destroy() end chams[m] = nil end
end

local function refreshChams()
    if not CFG.chams then if next(chams) then clearChams() end return end
    local keep, n = {}, 0
    for _, c in ipairs(candidates()) do
        n = n + 1
        if n > 60 or c.d > CFG.espMax then break end
        keep[c.model] = true
        local h = chams[c.model]
        if not h or not h.Parent then
            h = Instance.new("Highlight")
            h.Parent = chamFolder
            h.FillTransparency = 0.5
            h.OutlineTransparency = 0
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            chams[c.model] = h
        end
        h.Adornee = c.model
        local col = CFG.accent
        if CFG.visColor then
            local p = c.model:FindFirstChild("Head") or c.root
            col = visible(c.model, p) and Color3.fromRGB(60, 255, 110) or Color3.fromRGB(255, 55, 55)
        end
        h.FillColor = col
        h.OutlineColor = col
    end
    for m, h in pairs(chams) do if not keep[m] then h:Destroy() chams[m] = nil end end
end

-- ─────────────────────────────────────────────── 8. ESP
local espHolder = Instance.new("Folder")
espHolder.Name = "WC_ESP"
espHolder.Parent = guiParent()
local espMap = {}

local function newEsp()
    local e = {}
    if HAS_DRAW then
        e.box = safe(Drawing.new, "Square")
        e.fill = safe(Drawing.new, "Square")
        e.nm = safe(Drawing.new, "Text")
        e.ds = safe(Drawing.new, "Text")
        e.hpT = safe(Drawing.new, "Text")
        e.ang = safe(Drawing.new, "Text")
        e.hgt = safe(Drawing.new, "Text")
        e.wp = safe(Drawing.new, "Text")
        e.hb = safe(Drawing.new, "Square")
        e.hf = safe(Drawing.new, "Square")
        e.ln = safe(Drawing.new, "Line")
        if e.box then e.box.Thickness = 1 e.box.Filled = false end
        if e.fill then e.fill.Filled = true e.fill.Thickness = 1 end
        if e.hb then e.hb.Filled = true e.hb.Color = Color3.new(0, 0, 0) end
        if e.hf then e.hf.Filled = true end
        if e.ln then e.ln.Thickness = 1 end
        if e.nm then e.nm.Size = 12 e.nm.Center = true end
        for _, t in ipairs({ e.ds, e.hpT, e.ang, e.hgt, e.wp }) do
            if t then t.Size = 10 t.Center = true end
        end
    else
        e.g = Instance.new("BillboardGui")
        e.g.Size = UDim2.fromOffset(150, 56)
        e.g.AlwaysOnTop = true
        e.g.ResetOnSpawn = false
        e.g.Parent = espHolder
        e.t = Instance.new("TextLabel")
        e.t.BackgroundTransparency = 1
        e.t.Size = UDim2.fromScale(1, 1)
        e.t.Font = Enum.Font.GothamBold
        e.t.TextSize = 11
        e.t.TextStrokeTransparency = 0.4
        e.t.TextWrapped = true
        e.t.Parent = e.g
    end
    return e
end

local function delEsp(e)
    for _, v in pairs(e) do
        if v then
            if v.Remove then safe(v.Remove, v)
            elseif v.Destroy then safe(v.Destroy, v) end
        end
    end
end

local function weaponOf(m)
    local t = m:FindFirstChildOfClass("Tool")
    return t and t.Name or ""
end

local function refreshEsp()
    if not CFG.esp then
        for m, e in pairs(espMap) do delEsp(e) espMap[m] = nil end
        return
    end
    local cam = workspace.CurrentCamera
    local vp = cam.ViewportSize
    local keep, i = {}, 0
    local my = getHRP()
    for _, c in ipairs(candidates()) do
        i = i + 1
        if i > 90 or c.d > CFG.espMax then break end
        keep[c.model] = true
        local e = espMap[c.model]
        if not e then e = newEsp() espMap[c.model] = e end
        local col = c.pl and CFG.accent or Color3.fromRGB(120, 255, 170)
        if HAS_DRAW then
            local top, on = cam:WorldToViewportPoint(c.root.Position + Vector3.new(0, 3.2, 0))
            local bot = cam:WorldToViewportPoint(c.root.Position - Vector3.new(0, 3.2, 0))
            if on and e.box then
                local h = math.abs(bot.Y - top.Y)
                local w = h * 0.6
                local x, y = top.X - w * 0.5, top.Y
                e.box.Visible, e.box.Color = CFG.box, col
                e.box.Position, e.box.Size = Vector2.new(x, y), Vector2.new(w, h)
                e.fill.Visible = CFG.fillBox
                if CFG.fillBox then
                    e.fill.Color, e.fill.Position, e.fill.Size = col, Vector2.new(x, y), Vector2.new(w, h)
                end
                e.nm.Visible, e.nm.Color, e.nm.Position = CFG.name, col, Vector2.new(top.X, y - 16)
                e.nm.Text = c.model.Name
                e.ds.Visible, e.ds.Color, e.ds.Position = CFG.dist, col, Vector2.new(top.X, y + h + 2)
                e.ds.Text = rnd(c.d) .. "m"
                e.hpT.Visible, e.hpT.Color, e.hpT.Position = CFG.hpText, col, Vector2.new(top.X, y + h + 13)
                e.hpT.Text = rnd(c.hum.Health) .. "/" .. rnd(c.hum.MaxHealth)
                e.ang.Visible = CFG.angle
                if CFG.angle and my then
                    e.ang.Color = col
                    e.ang.Position = Vector2.new(top.X, y - 28)
                    e.ang.Text = rnd(math.deg(math.atan2(c.root.Position.Z - my.Position.Z, c.root.Position.X - my.Position.X))) .. "°"
                end
                e.hgt.Visible = CFG.height
                if CFG.height and my then
                    e.hgt.Color = col
                    e.hgt.Position = Vector2.new(top.X, y - 40)
                    e.hgt.Text = (c.root.Position.Y > my.Position.Y and "+" or "") .. rnd(c.root.Position.Y - my.Position.Y) .. "y"
                end
                e.wp.Visible = CFG.weapon
                if CFG.weapon then
                    e.wp.Color = col
                    e.wp.Position = Vector2.new(top.X, y + h + 24)
                    e.wp.Text = weaponOf(c.model)
                end
                e.hb.Visible, e.hf.Visible = CFG.hp, CFG.hp
                if CFG.hp then
                    local ratio = clamp(c.hum.Health / math.max(c.hum.MaxHealth, 1), 0, 1)
                    e.hb.Position, e.hb.Size = Vector2.new(x - 6, y), Vector2.new(3, h)
                    e.hf.Position, e.hf.Size = Vector2.new(x - 6, y + h * (1 - ratio)), Vector2.new(3, h * ratio)
                    e.hf.Color = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(80, 255, 120), ratio)
                end
                e.ln.Visible = CFG.tracer
                if CFG.tracer then
                    e.ln.From, e.ln.To, e.ln.Color = Vector2.new(vp.X * 0.5, vp.Y), Vector2.new(top.X, y + h), col
                end
            else
                for _, v in pairs(e) do if v and v.Visible ~= nil then v.Visible = false end end
            end
        elseif e.g then
            e.g.Adornee = c.root
            e.t.TextColor3 = col
            local p = {}
            if CFG.name then p[#p + 1] = c.model.Name end
            if CFG.dist then p[#p + 1] = rnd(c.d) .. "m" end
            if CFG.hp then p[#p + 1] = rnd(c.hum.Health) .. "hp" end
            e.t.Text = table.concat(p, "  ")
        end
    end
    for m, e in pairs(espMap) do if not keep[m] then delEsp(e) espMap[m] = nil end end
end

-- ─────────────────────────────────────────────── 9. aim
local aimTarget
local function angleTo(pos)
    local sp = workspace.CurrentCamera:WorldToViewportPoint(pos)
    return (Vector2.new(sp.X, sp.Y) - UIS:GetMouseLocation()).Magnitude
end

local function pickTarget()
    local my = getHRP()
    if not my then return nil end
    local best, bs = nil, math.huge
    for _, c in ipairs(candidates()) do
        if c.d <= CFG.espMax then
            local part = c.model:FindFirstChild(CFG.part) or c.root
            if part then
                local sp, on = workspace.CurrentCamera:WorldToViewportPoint(part.Position)
                if on then
                    local a = angleTo(part.Position)
                    if a <= CFG.aimFov then
                        local pass = true
                        if CFG.visibleOnly then pass = visible(c.model, part) end
                        if pass then
                            local score = a
                            if CFG.priority == "Distancia" then score = c.d
                            elseif CFG.priority == "Vida" then score = c.hum.Health end
                            if score < bs then
                                local pred = part.Position
                                if CFG.prediction > 0 then
                                    pred = pred + c.root.AssemblyLinearVelocity * (c.d / 500) * CFG.prediction
                                end
                                best, bs = { model = c.model, part = part, pos = pred, hum = c.hum }, score
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function chanceOk() return CFG.chance >= 100 or math.random(1, 100) <= CFG.chance end

if HAS_HOOK then
    local oldNC
    oldNC = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local m = getnamecallmethod()
        if CFG.silent and aimTarget and chanceOk() then
            if self == workspace and m == "Raycast" then
                local a = table.pack(...)
                if typeof(a[1]) == "Vector3" and typeof(a[2]) == "Vector3" then
                    a[2] = (aimTarget.pos - a[1]).Unit * a[2].Magnitude
                    if setnamecallmethod then setnamecallmethod("Raycast") end
                    return oldNC(self, table.unpack(a, 1, a.n))
                end
            elseif m == "FindPartOnRay" or m == "FindPartOnRayWithIgnoreList" then
                local a = table.pack(...)
                local r = a[1]
                if typeof(r) == "Ray" then
                    a[1] = Ray.new(r.Origin, (aimTarget.pos - r.Origin).Unit * r.Direction.Magnitude)
                    if setnamecallmethod then setnamecallmethod(m) end
                    return oldNC(self, table.unpack(a, 1, a.n))
                end
            end
        end
        return oldNC(self, ...)
    end))
    local oldIdx
    oldIdx = hookmetamethod(game, "__index", newcclosure(function(self, k)
        if CFG.silent and aimTarget and chanceOk() then
            if self == UIS and k == "GetMouseLocation" then
                local sp = workspace.CurrentCamera:WorldToViewportPoint(aimTarget.pos)
                if sp then return Vector2.new(sp.X, sp.Y) end
            elseif self == LP:GetMouse() then
                if k == "Hit" then return CFrame.new(aimTarget.pos) end
                if k == "Target" then return aimTarget.part end
            end
        end
        return oldIdx(self, k)
    end))
end

task.spawn(function()
    while true do
        task.wait(0.04)
        if CFG.silent or CFG.aura or CFG.autoKill or CFG.underKill then
            if CFG.sticky and aimTarget and aimTarget.model.Parent and aimTarget.hum.Health > 0 then
                local p = aimTarget.model:FindFirstChild(CFG.part) or aimTarget.hum.Parent:FindFirstChild("HumanoidRootPart")
                if p then aimTarget.part, aimTarget.pos = p, p.Position end
            else
                aimTarget = pickTarget()
            end
        else
            aimTarget = nil
        end
        if CFG.trigger and aimTarget and alive() then
            local t = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
            if t then safe(function() t:Activate() end) end
        end
    end
end)

-- ─────────────────────────────────────────────── 10. equipar / aura
local function equipBest()
    local c = LP.Character
    if not c then return nil end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur then return cur end
    local bp = LP:FindFirstChild("Backpack")
    local hum = c:FindFirstChildOfClass("Humanoid")
    if bp and hum then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                safe(function() hum:EquipTool(t) end)
                return t
            end
        end
    end
    return nil
end

task.spawn(function()
    while true do
        task.wait(CFG.auraDelay)
        if CFG.aura and alive() then
            local tool = equipBest()
            if tool then
                for _, c in ipairs(candidates()) do
                    if c.d <= CFG.auraRange then
                        safe(function() tool:Activate() end)
                        safe(function() c.hum:TakeDamage(0) end)
                    end
                end
            end
        end
    end
end)

-- ─────────────────────────────────────────────── 11. kill all
local function killAll(st)
    local list = candidates()
    if #list == 0 then if st then st("nadie cerca") end return end
    task.spawn(function()
        local done = 0
        for _, c in ipairs(list) do
            local my = getHRP()
            if my and c.hum.Health > 0 then
                my.CFrame = c.root.CFrame * CFrame.new(0, 0, 3)
                task.wait(0.03)
                local tool = equipBest()
                if tool then
                    for _ = 1, 8 do
                        safe(function() tool:Activate() end)
                        task.wait(0.018)
                    end
                end
                safe(function() c.hum:TakeDamage(math.max(c.hum.MaxHealth * 2, 5000)) end)
                done = done + 1
            end
        end
        if st then st("kill all: " .. done) end
    end)
end

-- ─────────────────────────────────────────────── 12. auto-kill
task.spawn(function()
    local busy = false
    while true do
        task.wait(0.12)
        if CFG.autoKill and not busy and alive() then
            busy = true
            task.spawn(function()
                for _, c in ipairs(candidates()) do
                    if not CFG.autoKill then break end
                    if c.d <= CFG.autoKillRange and c.hum.Health > 0 then
                        local my = getHRP()
                        if my then
                            my.CFrame = c.root.CFrame * CFrame.new(0, 0, 3)
                            task.wait(0.04)
                            local tool = equipBest()
                            if tool then
                                for _ = 1, 6 do
                                    safe(function() tool:Activate() end)
                                    task.wait(0.025)
                                end
                            end
                            safe(function() c.hum:TakeDamage(c.hum.MaxHealth * 0.5) end)
                        end
                    end
                    task.wait(0.03)
                end
                busy = false
            end)
        end
    end
end)

-- ─────────────────────────────────────────────── 13. UNDER KILL automático
task.spawn(function()
    local busy = false
    while true do
        task.wait(0.15)
        if CFG.underKill and not busy and alive() then
            busy = true
            task.spawn(function()
                local my = getHRP()
                local origin = my and my.CFrame
                local killed = 0
                for _, c in ipairs(candidates()) do
                    if not CFG.underKill then break end
                    if c.d <= CFG.underKillRange and c.hum.Health > 0 then
                        local m2 = getHRP()
                        if m2 then
                            local p = c.root.Position
                            m2.CFrame = CFrame.new(p.X, p.Y - CFG.underDepth, p.Z)
                            task.wait(0.03)
                            local tool = equipBest()
                            if tool then
                                for _ = 1, 10 do
                                    safe(function() tool:Activate() end)
                                    task.wait(0.02)
                                end
                            else
                                for _ = 1, 6 do
                                    safe(function() c.hum:TakeDamage(math.max(c.hum.MaxHealth * 0.3, 250)) end)
                                    task.wait(0.02)
                                end
                            end
                            safe(function() c.hum:TakeDamage(math.max(c.hum.MaxHealth * 2, 5000)) end)
                            killed = killed + 1
                        end
                    end
                    task.wait(0.02)
                end
                if CFG.underReturn and origin then
                    local m3 = getHRP()
                    if m3 then m3.CFrame = origin end
                end
                notify("under kill: " .. killed)
                busy = false
            end)
        end
    end
end)

-- ─────────────────────────────────────────────── 14. FOV
local fovCircle
if HAS_DRAW then
    fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = 1.5
    fovCircle.Filled = false
    fovCircle.NumSides = 48
    fovCircle.Visible = false
end

-- ─────────────────────────────────────────────── 15. movimiento
local bv, flyVert = nil, 0
local function stopFly()
    if bv then safe(function() bv:Destroy() end) bv = nil end
    local h = getHum()
    if h then h.PlatformStand = false end
end
local function startFly()
    stopFly()
    local hrp = getHRP()
    if not hrp then return end
    bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bv.Velocity = Vector3.zero
    bv.Parent = hrp
end

RunService.RenderStepped:Connect(function(dt)
    if CFG.silent and CFG.smoothing > 0 and aimTarget then
        local cam = workspace.CurrentCamera
        cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, aimTarget.pos), clamp(dt * (30 / CFG.smoothing), 0, 1))
    end
    if CFG.fly then
        local hrp, hum = getHRP(), getHum()
        if hrp and hum then
            if not bv or not bv.Parent then startFly() end
            if bv then
                local cap = CFG.safeFly and math.min(CFG.flySpeed, 120) or CFG.flySpeed
                bv.Velocity = hum.MoveDirection * cap + Vector3.new(0, flyVert, 0)
            end
        end
    elseif bv then
        stopFly()
    end
end)

local underSaved
local function setUnderground(on)
    local hrp = getHRP()
    if not hrp then return end
    if on then
        underSaved = hrp.CFrame
        hrp.CFrame = hrp.CFrame * CFrame.new(0, -7, 0)
    elseif underSaved then
        hrp.CFrame = underSaved
        underSaved = nil
    end
end

task.spawn(function()
    while true do
        task.wait(0.2)
        local hum = getHum()
        if hum then
            if hum.WalkSpeed ~= CFG.speed then hum.WalkSpeed = CFG.speed end
            if hum.UseJumpPower and hum.JumpPower ~= CFG.jump then hum.JumpPower = CFG.jump end
        end
        if CFG.infJump and hum and hum:GetState() == Enum.HumanoidStateType.Freefall then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
        if CFG.bhop and hum and hum:GetState() == Enum.HumanoidStateType.Landed then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
        if CFG.noclip and LP.Character then
            for _, p in ipairs(LP.Character:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end
    end
end)

-- ─────────────────────────────────────────────── 16. dios
local shield
local function updateShield()
    if shield then shield:Destroy() shield = nil end
    if not CFG.shield then return end
    local hrp = getHRP()
    if not hrp then return end
    local s = Instance.new("Part")
    s.Shape = Enum.PartType.Ball
    s.Size = Vector3.new(9, 9, 9)
    s.Material = Enum.Material.ForceField
    s.Color = CFG.accent
    s.Transparency = 0.5
    s.CanCollide = false
    s.CanQuery = false
    s.Massless = true
    s.Parent = LP.Character
    local w = Instance.new("Weld")
    w.Part0 = hrp
    w.Part1 = s
    w.Parent = s
    s.CFrame = hrp.CFrame
    shield = s
end

local function harden(hum)
    if not hum then return end
    hum.MaxHealth = 1e12
    if hum.Health < 1e11 then hum.Health = 1e12 end
    hum.BreakJointsOnDeath = false
    if not hum:GetAttribute("WC") then
        hum:SetAttribute("WC", true)
        hum.HealthChanged:Connect(function(hp)
            if CFG.god and hum.Parent and hp < 1e11 then hum.MaxHealth = 1e12 hum.Health = 1e12 end
        end)
        hum.Died:Connect(function()
            if CFG.god and hum.Parent then
                hum.MaxHealth = 1e12
                hum.Health = 1e12
                safe(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
            end
        end)
    end
end

RunService.Heartbeat:Connect(function() if CFG.god or CFG.freezeHP then harden(getHum()) end end)
LP.CharacterAdded:Connect(function(c)
    task.wait(0.6)
    harden(c:FindFirstChildOfClass("Humanoid"))
    if CFG.shield then updateShield() end
end)

task.spawn(function()
    while true do
        task.wait(16)
        if CFG.antiAfk then safe(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end) end
        if CFG.antiVoid and alive() then
            local hrp = getHRP()
            if hrp and hrp.Position.Y < -90 then hrp.CFrame = CFrame.new(hrp.Position.X, 45, hrp.Position.Z) end
        end
        if CFG.autoHeal then
            local h = getHum()
            if h and h.Health < h.MaxHealth * 0.6 then h.Health = h.MaxHealth end
        end
    end
end)

-- ─────────────────────────────────────────────── 17. herramientas
local function copySkin(p)
    if not p or not p.Character or not LP.Character then return false end
    local ok = false
    pcall(function()
        LP.Character:FindFirstChildOfClass("Humanoid"):ApplyDescription(Players:GetHumanoidDescriptionFromUserId(p.UserId))
        ok = true
    end)
    if not ok then
        pcall(function()
            for _, cls in ipairs({ "Shirt", "Pants", "BodyColors" }) do
                local s = p.Character:FindFirstChildOfClass(cls)
                local mine = LP.Character:FindFirstChildOfClass(cls)
                if mine then mine:Destroy() end
                if s then s:Clone().Parent = LP.Character end
            end
        end)
    end
    return true
end

local function dupeTools()
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return 0 end
    local n = 0
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then t:Clone().Parent = bp n = n + 1 end
    end
    return n
end

local function vacuum(r)
    local hrp = getHRP()
    if not hrp or not HAS_TOUCH then return 0 end
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") and d ~= hrp then
            local nm = d.Name:lower()
            if nm:find("bond") or nm:find("gold") or nm:find("coin") or nm:find("item")
                or nm:find("loot") or nm:find("gem") or nm:find("money") or nm:find("ore") then
                if dist3(d.Position, hrp.Position) <= r then
                    safe(firetouchinterest, hrp, d, 0)
                    safe(firetouchinterest, hrp, d, 1)
                    n = n + 1
                end
            end
        end
    end
    return n
end

-- ─────────────────────────────────────────────── 18. tema
local reg = { strokes = {}, fills = {}, texts = {}, corners = {} }
local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or CFG.radius)
    c.Parent = o
    reg.corners[#reg.corners + 1] = { o = o, fixed = r }
    return c
end
local function stroke(o, soft)
    local s = Instance.new("UIStroke")
    s.Color = CFG.accent
    s.Thickness = CFG.thickness
    s.Transparency = soft and 0.5 or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o
    reg.strokes[#reg.strokes + 1] = { o = o, soft = soft }
    return s
end
local function fill(o, kind)
    o.BackgroundColor3 = kind == "bg" and CFG.bg or CFG.bg2
    o.BackgroundTransparency = CFG.opacity
    reg.fills[#reg.fills + 1] = { o = o, kind = kind }
end
local function txt(o)
    o.TextColor3 = CFG.text
    reg.texts[#reg.texts + 1] = o
end

local function applyTheme()
    for _, s in ipairs(reg.strokes) do
        if s.o.Parent then
            s.o.Color = CFG.accent
            s.o.Thickness = CFG.thickness
            s.o.Transparency = s.soft and 0.5 or 0
        end
    end
    for _, f in ipairs(reg.fills) do
        if f.o.Parent then
            f.o.BackgroundColor3 = f.kind == "bg" and CFG.bg or CFG.bg2
            f.o.BackgroundTransparency = CFG.opacity
        end
    end
    for _, t in ipairs(reg.texts) do if t.Parent then t.TextColor3 = CFG.text end end
    for _, c in ipairs(reg.corners) do if c.o.Parent and not c.fixed then c.o.CornerRadius = UDim.new(0, CFG.radius) end end
    if fovCircle then fovCircle.Color = CFG.accent end
    for _, h in pairs(chams) do if h then h.OutlineColor = CFG.accent end end
end

local THEMES = {
    { "Rojo", Color3.fromRGB(228, 26, 26), Color3.fromRGB(34, 12, 48), Color3.fromRGB(9, 3, 14) },
    { "Cian", Color3.fromRGB(20, 200, 220), Color3.fromRGB(8, 28, 34), Color3.fromRGB(3, 10, 14) },
    { "Verde", Color3.fromRGB(40, 210, 110), Color3.fromRGB(8, 28, 18), Color3.fromRGB(3, 12, 7) },
    { "Morado", Color3.fromRGB(180, 70, 255), Color3.fromRGB(30, 10, 46), Color3.fromRGB(9, 3, 14) },
    { "Naranja", Color3.fromRGB(255, 140, 30), Color3.fromRGB(38, 20, 8), Color3.fromRGB(14, 7, 3) },
    { "Rosa", Color3.fromRGB(255, 80, 160), Color3.fromRGB(38, 10, 26), Color3.fromRGB(14, 3, 10) },
}

-- ─────────────────────────────────────────────── 19. ventana
local gui = mk("ScreenGui", {
    Name = "WEBCREATE", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 99999,
}, nil)
if not pcall(function() gui.Parent = guiParent() end) then gui.Parent = LP:WaitForChild("PlayerGui") end
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)

local vp = workspace.CurrentCamera.ViewportSize
local W = math.min(352, vp.X - 10)
local H = math.min(math.max(370, vp.Y * 0.74), vp.Y - 40)

local root = mk("Frame", {
    Size = UDim2.fromOffset(W, H), Position = UDim2.new(0, 5, 0.05, 0),
    BorderSizePixel = 0, Visible = false,
}, gui)
fill(root, "bg")
corner(root)
stroke(root)
mk("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, root)

local head = mk("Frame", { Size = UDim2.new(1, 0, 0, 48), BorderSizePixel = 0 }, root)
fill(head, "bg2")
corner(head)
stroke(head, true)

local ava = mk("ImageLabel", {
    Size = UDim2.fromOffset(34, 34), Position = UDim2.new(0, 8, 0, 7),
    BorderSizePixel = 0, Image = CFG.avatar, ScaleType = Enum.ScaleType.Crop,
}, head)
fill(ava, "bg2")
corner(ava, 9)
stroke(ava)

local title = mk("TextLabel", {
    Size = UDim2.new(1, -96, 0, 16), Position = UDim2.new(0, 50, 0, 7),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left, Text = "WEB CREATE",
}, head)
txt(title)
local sub = mk("TextLabel", {
    Size = UDim2.new(1, -96, 0, 12), Position = UDim2.new(0, 50, 0, 24),
    BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left, Text = "oficial · v9",
}, head)
txt(sub)

local minB = mk("TextButton", {
    Size = UDim2.fromOffset(26, 22), Position = UDim2.new(1, -62, 0, 6),
    BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 14, Text = "–",
}, head)
fill(minB, "bg")
corner(minB, 7)
stroke(minB)
txt(minB)
local clsB = mk("TextButton", {
    Size = UDim2.fromOffset(26, 22), Position = UDim2.new(1, -32, 0, 6),
    BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 14, Text = "×",
}, head)
fill(clsB, "bg")
corner(clsB, 7)
stroke(clsB)
txt(clsB)

local bar = mk("Frame", { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0, 48), BackgroundTransparency = 1 }, root)
local statusLbl = mk("TextLabel", {
    Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1,
    Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, Text = "listo",
}, bar)
txt(statusLbl)
_G.__WC_N = function(t) statusLbl.Text = tostring(t) end

local body = mk("Frame", { Size = UDim2.new(1, 0, 1, -68), Position = UDim2.new(0, 0, 0, 66), BackgroundTransparency = 1 }, root)

local navScroll = mk("ScrollingFrame", {
    Size = UDim2.new(0, 82, 1, -12), Position = UDim2.new(0, 8, 0, 6),
    BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
}, body)
fill(navScroll, "bg2")
corner(navScroll)
stroke(navScroll, true)
mk("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5), PaddingBottom = UDim.new(0, 6) }, navScroll)
mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, navScroll)

local content = mk("ScrollingFrame", {
    Size = UDim2.new(1, -100, 1, -12), Position = UDim2.new(0, 96, 0, 6),
    BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
    ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, ClipsDescendants = true,
}, body)
fill(content, "bg2")
corner(content)
stroke(content, true)
mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, content)
mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, content)

local function dragTo(fr, hd)
    local on, sp, si
    hd.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            on, si, sp = true, i.Position, fr.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then on = false end end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if on and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - si
            fr.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end)
end
dragTo(root, head)

local sd, ss, sc
content.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        sd, ss, sc = true, i.Position, content.CanvasPosition
    end
end)
UIS.InputChanged:Connect(function(i)
    if sd and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = i.Position - ss
        if math.abs(d.Y) > 4 then content.CanvasPosition = Vector2.new(0, math.max(0, sc.Y - d.Y)) end
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then sd = false end
end)

local bubble = mk("TextButton", {
    Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 30, 0.4, 0),
    BorderSizePixel = 0, Text = "W", Font = Enum.Font.GothamBlack, TextSize = 17, Visible = false,
}, gui)
bubble.BackgroundColor3 = CFG.accent
corner(bubble, 23)
stroke(bubble)

local function setMin(v)
    root.Visible = not v
    bubble.Visible = v
end
minB.MouseButton1Click:Connect(function() setMin(true) end)

local bd, bm, bs, bp
bubble.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        bd, bm, bs, bp = true, false, bubble.Position, i.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if bd and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = i.Position - bp
        if d.Magnitude > 6 then bm = true end
        if bm then bubble.Position = UDim2.new(bs.X.Scale, bs.X.Offset + d.X, bs.Y.Scale, bs.Y.Offset + d.Y) end
    end
end)
UIS.InputEnded:Connect(function(i)
    if bd and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
        bd = false
        if not bm then setMin(false) end
    end
end)

-- ─────────────────────────────────────────────── 20. widgets
local function card(titleText, parent)
    local c = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 0, BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.Y,
    }, parent)
    fill(c, "bg")
    corner(c)
    stroke(c, true)
    mk("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7) }, c)
    mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, c)
    local t = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, Text = titleText,
    }, c)
    t.TextColor3 = CFG.accent
    reg.texts[#reg.texts + 1] = t
    return c
end

local function button(t, cb, par)
    local b = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 29), BorderSizePixel = 0, Font = Enum.Font.GothamBold,
        TextSize = 10, Text = t,
    }, par)
    fill(b, "bg")
    corner(b)
    stroke(b, true)
    txt(b)
    b.MouseButton1Click:Connect(function()
        local ok, e = pcall(cb)
        if not ok then notify("error") warn(e) end
    end)
    return b
end

local function toggle(t, key, cb, par)
    local b = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 27), BorderSizePixel = 0, Font = Enum.Font.Gotham,
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    }, par)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, b)
    corner(b)
    stroke(b, true)
    local function paint()
        b.Text = (CFG[key] and "[ ON ]  " or "[ OFF ] ") .. t
        b.BackgroundColor3 = CFG[key] and CFG.accent or CFG.bg
        b.TextColor3 = CFG[key] and Color3.fromRGB(18, 0, 0) or CFG.text
    end
    b.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]
        paint()
        if cb then pcall(cb, CFG[key]) end
        saveCfg()
    end)
    paint()
    return b
end

local function slider(t, key, mn, mx, st, par)
    local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BorderSizePixel = 0 }, par)
    fill(row, "bg2")
    corner(row)
    stroke(row, true)
    local l = mk("TextLabel", {
        Size = UDim2.new(1, -52, 0, 14), Position = UDim2.new(0, 8, 0, 3),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left, Text = t,
    }, row)
    txt(l)
    local v = mk("TextLabel", {
        Size = UDim2.fromOffset(44, 14), Position = UDim2.new(1, -50, 0, 3),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Right, Text = tostring(round2(CFG[key])),
    }, row)
    v.TextColor3 = CFG.accent
    local track = mk("Frame", { Size = UDim2.new(1, -16, 0, 6), Position = UDim2.new(0, 8, 0, 24), BorderSizePixel = 0 }, row)
    fill(track, "bg")
    corner(track, 3)
    stroke(track, true)
    local barFill = mk("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, BackgroundColor3 = CFG.accent }, track)
    corner(barFill, 3)
    local function paint()
        barFill.Size = UDim2.fromScale(clamp((CFG[key] - mn) / math.max(mx - mn, 1), 0, 1), 1)
        v.Text = tostring(round2(CFG[key]))
    end
    local hit = mk("TextButton", { Size = UDim2.new(1, -16, 0, 18), Position = UDim2.new(0, 8, 0, 18), BackgroundTransparency = 1, Text = "" }, row)
    local function setX(x)
        local a = clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        CFG[key] = round2((mn + a * (mx - mn)) / st) * st
        paint()
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            setX(i.Position.X)
            local c
            c = UIS.InputChanged:Connect(function(e)
                if e.UserInputType == Enum.UserInputType.Touch or e.UserInputType == Enum.UserInputType.MouseMovement then setX(e.Position.X) end
            end)
            UIS.InputEnded:Connect(function() c:Disconnect() saveCfg() end)
        end
    end)
    paint()
    return row
end

local function choice(t, key, list, par)
    local b = button(t .. ": " .. tostring(CFG[key]), function()
        local i = 1
        for k, v in ipairs(list) do if v == CFG[key] then i = k break end end
        CFG[key] = list[i % #list + 1]
        b.Text = t .. ": " .. tostring(CFG[key])
        if key == "expander" then setExpander(CFG.expander) end
        saveCfg()
    end, par)
    return b
end

local function input(placeholder, par)
    local box = mk("TextBox", {
        Size = UDim2.new(1, 0, 0, 28), Border