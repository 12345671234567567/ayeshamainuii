-- AYESHA | SKIN SYSTEMS ONLY (SOFTSIGNAL V2 UI)
-- Retained: Skin Changer, Skin Changer HC, HC Bullet Beams.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- ---------- run token + connection tracking ----------
-- Re-executing the script cleanly retires the previous run (loops stop, connections drop).
if _G.AyeshaConns then
    for _, c in ipairs(_G.AyeshaConns) do pcall(function() c:Disconnect() end) end
end
_G.AyeshaKilled = false
local RUN_ID = {}
_G.AyeshaRun = RUN_ID
local conns = {}
_G.AyeshaConns = conns

local function alive()
    return _G.AyeshaRun == RUN_ID and not _G.AyeshaKilled
end

local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(conns, c)
    return c
end

-- ---------- saved config (tolerates a pre-existing shared.Glory from another script) ----------
shared.Glory = shared.Glory or {}
shared.Glory.skins = shared.Glory.skins or {}
if shared.Glory.skins.enabled == nil then shared.Glory.skins.enabled = true end
shared.Glory.skins.weapons = shared.Glory.skins.weapons or {}
for _, n in ipairs({"[Knife]", "[TacticalShotgun]", "[Shotgun]", "[Revolver]", "[Double-Barrel SG]", "[LMG]"}) do
    if shared.Glory.skins.weapons[n] == nil then shared.Glory.skins.weapons[n] = "" end
end
local skinConfig = shared.Glory
local knifeData = {}

local knifeSkins = {
    ["Golden Age Tanto"] = {soundid = "rbxassetid://5917819099", animationid = "rbxassetid://13473404819", positionoffset = Vector3.new(0, -0.20, -1.2), rotationoffset = Vector3.new(90, 263.7, 180)},
    ["GPO-Knife"] = {soundid = "rbxassetid://4604390759", animationid = "rbxassetid://14014278925", positionoffset = Vector3.new(0, -0.32, -1.07), rotationoffset = Vector3.new(90, -97.4, 90)},
    ["GPO-Knife Prestige"] = {soundid = "rbxassetid://4604390759", animationid = "rbxassetid://14014278925", positionoffset = Vector3.new(0, -0.32, -1.07), rotationoffset = Vector3.new(90, -97.4, 90)},
    ["Heaven"] = {soundid = "rbxassetid://14489860007", animationid = "rbxassetid://14500266726", positionoffset = Vector3.new(-0.02, -0.82, 0.20), rotationoffset = Vector3.new(64.42, 3.79, 0)},
    ["Love Kukri"] = {soundid = "", animationid = "", positionoffset = Vector3.new(-0.14, 0.14, -1.62), rotationoffset = Vector3.new(-90, 180, -4.97), particle = true, textureid = "rbxassetid://12124159284"},
    ["Purple Dagger"] = {soundid = "rbxassetid://17822743153", animationid = "rbxassetid://17824999722", positionoffset = Vector3.new(-0.13, -0.24, -1.80), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Blue Dagger"] = {soundid = "rbxassetid://17822737046", animationid = "rbxassetid://17824995184", positionoffset = Vector3.new(-0.13, -0.24, -1.80), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Green Dagger"] = {soundid = "rbxassetid://17822741762", animationid = "rbxassetid://17825004320", positionoffset = Vector3.new(-0.13, -0.24, -1.07), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Red Dagger"] = {soundid = "rbxassetid://17822952417", animationid = "rbxassetid://17825008844", positionoffset = Vector3.new(-0.13, -0.24, -1.07), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Portal"] = {soundid = "rbxassetid://16058846352", animationid = "rbxassetid://16058633881", positionoffset = Vector3.new(-0.13, -0.35, -0.57), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Emerald Butterfly"] = {soundid = "rbxassetid://14931902491", animationid = "rbxassetid://14918231706", positionoffset = Vector3.new(-0.02, -0.30, -0.65), rotationoffset = Vector3.new(180, 90.95, 180)},
    ["Boy"] = {soundid = "rbxassetid://18765078331", animationid = "rbxassetid://18789158908", positionoffset = Vector3.new(-0.02, -0.09, -0.73), rotationoffset = Vector3.new(89.05, -88.11, 180)},
    ["Girl"] = {soundid = "rbxassetid://18765078331", animationid = "rbxassetid://18789162944", positionoffset = Vector3.new(-0.02, -0.16, -0.73), rotationoffset = Vector3.new(89.05, -88.11, 180)},
    ["Dragon"] = {soundid = "rbxassetid://14217789230", animationid = "rbxassetid://14217804400", positionoffset = Vector3.new(-0.02, -0.32, -0.98), rotationoffset = Vector3.new(89.05, 90.95, 180)},
    ["Void"] = {soundid = "rbxassetid://14756591763", animationid = "rbxassetid://14774699952", positionoffset = Vector3.new(-0.02, -0.22, -0.85), rotationoffset = Vector3.new(180, 90.95, 180)},
    ["Wild West"] = {soundid = "rbxassetid://16058689026", animationid = "rbxassetid://16058148839", positionoffset = Vector3.new(-0.02, -0.24, -1.15), rotationoffset = Vector3.new(-91.89, 90.95, 180)},
    ["Iced Out"] = {soundid = "rbxassetid://14924261405", animationid = "rbxassetid://18465353361", positionoffset = Vector3.new(0.02, -0.08, 0.99), rotationoffset = Vector3.new(180, -90.95, -180)},
    ["Reptile"] = {soundid = "rbxassetid://18765103349", animationid = "rbxassetid://18788955930", positionoffset = Vector3.new(-0.03, -0.06, -0.92), rotationoffset = Vector3.new(168.63, 90, -180)},
    ["Emerald"] = {soundid = "", animationid = "", positionoffset = Vector3.new(-0.03, -0.06, -0.92), rotationoffset = Vector3.new(168.63, 90, 108)},
    ["Ribbon"] = {soundid = "rbxassetid://130974579277249", animationid = "rbxassetid://124102609796063", positionoffset = Vector3.new(0.02, -0.25, -0.05), rotationoffset = Vector3.new(90, 0, 180)},
}

local function cleanKnife(tool)
    if not tool then return end
    local data = knifeData[tool]
    if data then
        if data.track then pcall(function() data.track:Stop(); data.track:Destroy() end) end
        for _, object in ipairs(data.welds or {}) do pcall(function() object:Destroy() end) end
        for _, object in ipairs(data.sounds or {}) do pcall(function() object:Destroy() end) end
    end
    local mesh = tool:FindFirstChild("Default")
    if mesh then
        for _, child in ipairs(mesh:GetChildren()) do
            if child.Name == "Handle.R" or knifeSkins[child.Name] then pcall(function() child:Destroy() end) end
        end
        mesh.Transparency = 0
    end
    knifeData[tool] = nil
    tool:SetAttribute("CurrentKnifeSkin", nil)
end

local function applyKnife(character, tool, skin)
    local skinSettings = knifeSkins[skin]
    if not skinSettings or not character or not tool then return false end
    if tool:GetAttribute("CurrentKnifeSkin") == skin and knifeData[tool] then
        return true
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rightHand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
    local modules = ReplicatedStorage:FindFirstChild("SkinModules")
    local knives = modules and modules:FindFirstChild("Knives")
    local skinModel = knives and knives:FindFirstChild(skin)
    local mesh = tool:FindFirstChild("Default")
    if not humanoid or not rightHand or not skinModel or not mesh then return false end
    cleanKnife(tool)
    knifeData[tool] = {welds = {}, sounds = {}}
    local data = knifeData[tool]
    mesh.Transparency = 1

    local handPart = Instance.new("Part")
    handPart.Name = "Handle.R"
    handPart.Size = Vector3.new(0.001, 0.001, 0.001)
    handPart.Transparency = 1
    handPart.CanCollide = false
    handPart.Massless = true
    handPart.Parent = mesh
    local motor = Instance.new("Motor6D")
    motor.Name = "Handle.R"
    motor.Part0 = rightHand
    motor.Part1 = handPart
    motor.Parent = handPart

    local offset = CFrame.new(skinSettings.positionoffset) * CFrame.Angles(math.rad(skinSettings.rotationoffset.X), math.rad(skinSettings.rotationoffset.Y), math.rad(skinSettings.rotationoffset.Z))
    local clone = skinModel:Clone()
    clone.Name = skin
    if clone:IsA("Model") then
        clone.PrimaryPart = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart", true)
        if clone.PrimaryPart then
            for _, part in ipairs(clone:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                    part.Massless = true
                    part.Anchored = false
                    local weld = Instance.new("Weld")
                    weld.Part0 = handPart
                    weld.Part1 = part
                    weld.C0 = offset
                    weld.C1 = part.CFrame:ToObjectSpace(clone.PrimaryPart.CFrame)
                    weld.Parent = part
                    table.insert(data.welds, weld)
                end
            end
        end
    elseif clone:IsA("BasePart") then
        clone.CanCollide = false
        clone.Massless = true
        clone.Anchored = false
        if clone:IsA("MeshPart") and skinSettings.textureid then clone.TextureID = skinSettings.textureid end
        if skinSettings.particle then
            local skinAssets = ReplicatedStorage:FindFirstChild("SkinAssets")
            local particleFolder = skinAssets and skinAssets:FindFirstChild("GunHandleParticle")
            local particleSource = particleFolder and particleFolder:FindFirstChild(skin)
            local particle = particleSource and particleSource:FindFirstChild("ParticleEmitter")
            if particle then particle:Clone().Parent = clone end
        end
        local weld = Instance.new("Weld")
        weld.Part0 = handPart
        weld.Part1 = clone
        weld.C0 = offset
        weld.Parent = clone
        table.insert(data.welds, weld)
    end
    clone.Parent = mesh

    if skinSettings.animationid and skinSettings.animationid ~= "" then
        local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
        animator.Parent = humanoid
        local animation = Instance.new("Animation")
        animation.AnimationId = skinSettings.animationid
        local track = animator:LoadAnimation(animation)
        track.Looped = false
        track:Play()
        data.track = track
        animation:Destroy()
    end
    if skinSettings.soundid and skinSettings.soundid ~= "" then
        local sound = Instance.new("Sound")
        sound.SoundId = skinSettings.soundid
        sound.Parent = Workspace
        sound:Play()
        table.insert(data.sounds, sound)
        sound.Ended:Connect(function() pcall(function() sound:Destroy() end) end)
    end
    tool:SetAttribute("CurrentKnifeSkin", skin)
    return true
end

-- ==================== GUN SKIN SYSTEM ====================
local applygun, removeGunSkin -- forward declared (previously an accidental global)

local function getSavedSkin(toolName)
    if not skinConfig.skins.enabled then return nil end
    local skin = skinConfig.skins.weapons[toolName]
    if typeof(skin) ~= "string" or skin == "" then return nil end
    return skin
end

local BULLET_COLORS = {
    ["Galaxy"] = Color3.fromRGB(107, 96, 255),
    ["Electric"] = Color3.fromRGB(0, 255, 255),
    ["Luck"] = Color3.fromRGB(80, 255, 120),
    ["Snow"] = Color3.fromRGB(220, 240, 255),
    ["Heaven"] = Color3.fromRGB(255, 245, 200),
    ["Dragon"] = Color3.fromRGB(255, 90, 40),
    ["Void"] = Color3.fromRGB(120, 60, 200),
    ["Portal"] = Color3.fromRGB(160, 80, 255),
    ["Ribbon"] = Color3.fromRGB(255, 140, 200),
    ["Love Kukri"] = Color3.fromRGB(255, 100, 160),
}
local BULLET_ATTRS = {"BulletColor", "ShootColor"}

-- originals so skins can be fully reverted (weak so destroyed tools get collected)
local fxOriginals = setmetatable({}, {__mode = "k"})
local attrOriginals = setmetatable({}, {__mode = "k"})

-- Only ever destroys things THIS script created (tagged), never the game's own effects/parts.
local function clearSkinFX(tool)
    for _, v in ipairs(tool:GetDescendants()) do
        if v:GetAttribute("AyeshaSkinFX") then pcall(function() v:Destroy() end) end
    end
end

local function clearmesh(tool, exclude)
    for _, v in ipairs(tool:GetChildren()) do
        if v ~= exclude and (v.Name == "CurrentSkin" or v:GetAttribute("AyeshaSkin")) then
            pcall(function() v:Destroy() end)
        end
    end
    clearSkinFX(tool)
end

local function restoreBulletColor(tool)
    local o = attrOriginals[tool]
    if o then
        for _, a in ipairs(BULLET_ATTRS) do tool:SetAttribute(a, o[a]) end
        attrOriginals[tool] = nil
    end
    for _, v in ipairs(tool:GetDescendants()) do
        local orig = fxOriginals[v]
        if orig ~= nil then
            fxOriginals[v] = nil
            pcall(function()
                if v:IsA("Color3Value") then v.Value = orig else v.Color = orig end
            end)
        end
    end
end

local function applyBulletColor(tool, skinName, info)
    local bulletCol = nil
    if type(info) == "table" then
        local c = info.BulletColor or info.ShootColor or info.Color or info.BeamColor
        if typeof(c) == "Color3" then
            bulletCol = c
        elseif typeof(c) == "ColorSequence" and c.Keypoints[1] then
            bulletCol = c.Keypoints[1].Value
        end
    end
    if not bulletCol and skinName then
        bulletCol = BULLET_COLORS[skinName]
        if not bulletCol then
            local lower = string.lower(skinName)
            for n, col in pairs(BULLET_COLORS) do
                if string.lower(n) == lower then
                    bulletCol = col
                    break
                end
            end
        end
    end
    if typeof(bulletCol) ~= "Color3" then return end
    pcall(function()
        if not attrOriginals[tool] then
            local o = {}
            for _, a in ipairs(BULLET_ATTRS) do o[a] = tool:GetAttribute(a) end
            attrOriginals[tool] = o
        end
        for _, a in ipairs(BULLET_ATTRS) do tool:SetAttribute(a, bulletCol) end
        for _, v in ipairs(tool:GetDescendants()) do
            local n = string.lower(v.Name)
            if v:IsA("Color3Value") and (n:find("bullet") or n:find("shoot") or n == "color") then
                if fxOriginals[v] == nil then fxOriginals[v] = v.Value end
                v.Value = bulletCol
            elseif v:IsA("Beam") or v:IsA("Trail") then
                if fxOriginals[v] == nil then fxOriginals[v] = v.Color end
                v.Color = ColorSequence.new(bulletCol)
            elseif v:IsA("ParticleEmitter") and (n:find("bullet") or n:find("muzzle") or n:find("shoot")) then
                if fxOriginals[v] == nil then fxOriginals[v] = v.Color end
                v.Color = ColorSequence.new(bulletCol)
            end
        end
    end)
end

local function rememberDefaultGunSounds(tool)
    for _, s in ipairs(tool:GetDescendants()) do
        if s:IsA("Sound") then
            local key = "AyeshaDefaultSound_" .. s.Name
            if tool:GetAttribute(key) == nil then tool:SetAttribute(key, s.SoundId) end
        end
    end
end

local function restoreDefaultGunSounds(tool)
    for _, s in ipairs(tool:GetDescendants()) do
        if s:IsA("Sound") then
            local def = tool:GetAttribute("AyeshaDefaultSound_" .. s.Name)
            if typeof(def) == "string" and def ~= "" then pcall(function() s.SoundId = def end) end
        end
    end
end

local function applyGunShootSound(tool, skinName)
    local handle = tool:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then return end
    rememberDefaultGunSounds(tool)
    restoreDefaultGunSounds(tool)

    local skinassets = ReplicatedStorage:FindFirstChild("SkinAssets")
    local gunsounds = skinassets and skinassets:FindFirstChild("GunShootSounds")
    local soundsFolder = gunsounds and gunsounds:FindFirstChild(tool.Name)
    if not soundsFolder then return end

    local obj = soundsFolder:FindFirstChild(skinName)
    if not obj then
        for _, ch in ipairs(soundsFolder:GetChildren()) do
            if string.lower(ch.Name) == string.lower(skinName) then obj = ch; break end
        end
    end
    if not obj then return end

    -- (was `obj.Value or obj.SoundId`, which throws on a Sound because Sound has no .Value)
    local newId = nil
    if obj:IsA("StringValue") then
        newId = obj.Value
    elseif obj:IsA("Sound") then
        newId = obj.SoundId
    elseif obj:IsA("IntValue") or obj:IsA("NumberValue") then
        newId = "rbxassetid://" .. tostring(math.floor(obj.Value))
    else
        newId = obj:GetAttribute("SoundId")
    end
    if typeof(newId) == "number" then newId = "rbxassetid://" .. tostring(math.floor(newId)) end
    if typeof(newId) ~= "string" or newId == "" then return end

    local function maybeSet(snd)
        if not snd or not snd:IsA("Sound") then return end
        local n = string.lower(snd.Name)
        if n:find("shoot") or n:find("fire") or n:find("gun") or n == "sound" or n:find("blast") then
            snd.SoundId = newId
        end
    end
    for _, s in ipairs(handle:GetChildren()) do
        if s:IsA("Sound") then maybeSet(s) end
    end
end

-- Never mistake our own cloned skin MeshPart for the gun's original mesh.
local function findOrigPart(tool)
    for _, c in ipairs(tool:GetChildren()) do
        if c:IsA("MeshPart") and not c:GetAttribute("AyeshaSkin") then return c end
    end
    local handle = tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then return handle end
    return nil
end

local function restoreOrigPart(part, clearSaved)
    local t = part:GetAttribute("AyeshaOrigTransparency")
    if t ~= nil then part.Transparency = t end
    if part:IsA("MeshPart") then
        local tx = part:GetAttribute("AyeshaOrigTexture")
        if tx ~= nil then part.TextureID = tx end
    end
    if clearSaved then
        part:SetAttribute("AyeshaOrigTransparency", nil)
        part:SetAttribute("AyeshaOrigTexture", nil)
    end
end

applygun = function(tool, name)
    if not tool or typeof(name) ~= "string" or name == "" then return false end
    local handle = tool:FindFirstChild("Handle")
    local orig = findOrigPart(tool)
    if not orig then return false end

    local skinmodules = ReplicatedStorage:FindFirstChild("SkinModules")
    if not skinmodules then return false end
    local ok, data = pcall(require, skinmodules)
    if not ok or type(data) ~= "table" then return false end
    local toolData = data[tool.Name]
    if type(toolData) ~= "table" then return false end
    local info = toolData[name]
    if info == nil then
        for skinName, skinInfo in pairs(toolData) do
            if string.lower(tostring(skinName)) == string.lower(name) then
                info = skinInfo; name = skinName; break
            end
        end
    end
    if info == nil then return false end
    if type(info) ~= "table" then info = {} end

    rememberDefaultGunSounds(tool)
    restoreBulletColor(tool)
    clearmesh(tool, orig)

    -- remember the gun's real look once, reset to it before every apply
    if orig:GetAttribute("AyeshaOrigTransparency") == nil then
        local t = orig.Transparency
        if orig == handle then
            local hc = tool:GetAttribute("HC_OriginalTransparency")
            if hc ~= nil then t = hc end
        end
        orig:SetAttribute("AyeshaOrigTransparency", t)
        if orig:IsA("MeshPart") then orig:SetAttribute("AyeshaOrigTexture", orig.TextureID) end
    end
    restoreOrigPart(orig, false)

    tool:SetAttribute("AyeshaHasClone", nil)
    local skinpart = info.TextureID
    if typeof(skinpart) == "Instance" then
        local clone = skinpart:Clone()
        clone.Name = "CurrentSkin"
        clone:SetAttribute("AyeshaSkin", true)
        local offset = typeof(info.CFrame) == "CFrame" and info.CFrame or CFrame.new()

        -- clones kept Anchored/CanCollide from the template before; make them inert
        local parts = {}
        if clone:IsA("BasePart") then table.insert(parts, clone) end
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(parts, d) end
        end
        for _, p in ipairs(parts) do
            p.Anchored = false
            p.CanCollide = false
            p.Massless = true
        end
        clone.Parent = tool

        if clone:IsA("BasePart") then
            clone.CFrame = orig.CFrame * offset
            local w = Instance.new("Weld")
            w.Part0 = clone
            w.Part1 = orig
            w.C0 = offset:Inverse()
            w.Parent = clone
            orig.Transparency = 1
            tool:SetAttribute("AyeshaHasClone", true)
        elseif clone:IsA("Model") then
            local primary = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart", true)
            if primary then
                clone.PrimaryPart = primary
                clone:PivotTo(orig.CFrame * offset)
                for _, p in ipairs(parts) do
                    local wc = Instance.new("WeldConstraint")
                    wc.Part0 = orig
                    wc.Part1 = p
                    wc.Parent = p
                end
                orig.Transparency = 1
                tool:SetAttribute("AyeshaHasClone", true)
            end
        end
    elseif typeof(skinpart) == "string" and orig:IsA("MeshPart") then
        orig.TextureID = skinpart
        orig.Transparency = 0
    end

    applyGunShootSound(tool, name)

    if handle then
        local skinassets = ReplicatedStorage:FindFirstChild("SkinAssets")
        local pf = skinassets and skinassets:FindFirstChild("GunHandleParticle")
        local src = pf and pf:FindFirstChild(name)
        if not src and pf then
            for _, ch in ipairs(pf:GetChildren()) do
                if string.lower(ch.Name) == string.lower(name) then src = ch; break end
            end
        end
        if src then
            for _, pe in ipairs(src:GetDescendants()) do
                if pe:IsA("ParticleEmitter") then
                    local c = pe:Clone()
                    c:SetAttribute("AyeshaSkinFX", true)
                    c.Parent = handle
                end
            end
        end
        handle:SetAttribute("SkinName", name)
    end
    applyBulletColor(tool, name, info)
    tool:SetAttribute("CurrentGunSkin", name)
    return true
end

-- Fully undo a gun skin (CLEAR / disabling used to leave the skin on the gun).
removeGunSkin = function(tool)
    if not tool then return end
    clearmesh(tool)
    for _, v in ipairs(tool:GetDescendants()) do
        if v:IsA("BasePart") and v:GetAttribute("AyeshaOrigTransparency") ~= nil then
            restoreOrigPart(v, true)
        end
    end
    restoreDefaultGunSounds(tool)
    restoreBulletColor(tool)
    tool:SetAttribute("CurrentGunSkin", nil)
    tool:SetAttribute("AyeshaHasClone", nil)
    local handle = tool:FindFirstChild("Handle")
    if handle then handle:SetAttribute("SkinName", nil) end
end

local function toolNeedsGunSkin(tool, skin)
    if tool:GetAttribute("CurrentGunSkin") ~= skin then return true end
    if tool:GetAttribute("AyeshaHasClone") and not tool:FindFirstChild("CurrentSkin") then return true end
    return false
end

-- ==================== TOOL MANAGEMENT (single system) ====================
local failCooldown = setmetatable({}, {__mode = "k"})

local function ensureSkin(tool, force)
    if not alive() or not tool or not tool:IsA("Tool") then return end
    local skin = getSavedSkin(tool.Name)
    if not skin then return end

    if tool.Name == "[Knife]" then
        local char = LocalPlayer.Character
        if char and tool.Parent == char then
            pcall(applyKnife, char, tool, skin) -- returns early if already applied
        end
        return
    end

    if force or toolNeedsGunSkin(tool, skin) then
        -- don't hammer a skin that can't apply (missing module / mesh not loaded yet)
        local fc = failCooldown[tool]
        if not force and fc and fc.skin == skin and os.clock() - fc.t < 3 then return end
        local ok, res = pcall(applygun, tool, skin)
        if ok and res then
            failCooldown[tool] = nil
        else
            failCooldown[tool] = {skin = skin, t = os.clock()}
        end
    end
end

local function eachTool(fn)
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if char then
        for _, t in ipairs(char:GetChildren()) do
            if t:IsA("Tool") then fn(t) end
        end
    end
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then fn(t) end
        end
    end
end

local function revertTool(tool)
    if tool.Name == "[Knife]" then
        if knifeData[tool] or tool:GetAttribute("CurrentKnifeSkin") then cleanKnife(tool) end
    elseif tool:GetAttribute("CurrentGunSkin") then
        removeGunSkin(tool)
    end
end

local function revertWeapon(toolName)
    eachTool(function(t)
        if t.Name == toolName then pcall(revertTool, t) end
    end)
end

local hooked = setmetatable({}, {__mode = "k"})
local function hookTool(tool)
    if not tool:IsA("Tool") or hooked[tool] then return end
    hooked[tool] = true

    connect(tool.Equipped, function()
        task.spawn(function()
            for _, d in ipairs({0.05, 0.3, 0.9}) do
                task.wait(d)
                if not alive() or not tool.Parent then return end
                ensureSkin(tool, true)
            end
        end)
    end)
    connect(tool.Unequipped, function()
        if tool.Name == "[Knife]" then pcall(cleanKnife, tool) end
    end)
end

local function scanAllToolsForSkins()
    eachTool(function(t)
        hookTool(t)
        ensureSkin(t, true)
    end)
end

local function refreshSkinState()
    if skinConfig.skins.enabled then
        scanAllToolsForSkins()
    else
        eachTool(function(t) pcall(revertTool, t) end)
    end
end

-- ==================== HOOD CUSTOM (HC) ====================
local HC = {}
HC.HC_SKIN = {enabled = true, beamsEnabled = false, selected = {
    DoubleBarrel = "Ascension",
    Revolver = "Ascension",
    TacticalShotgun = "Ascension",
    SMG = "Ascension",
    Shotgun = "Ascension",
    Knife = "Beta"
}, beams = {}}
-- NOTE: TacticalShotgun has the exact same hash as DoubleBarrel (copy/paste?). Only one of them
-- can win in the beam inventory until the real TacticalShotgun hash is filled in here.
HC.HC_BEAM_HASH = {
    DoubleBarrel = "109d1326878cc594bc1bb42d126250810999782f",
    Revolver = "539db315b53f77390c0aa74773158e25bedcdd6e",
    Shotgun = "b415a7273aa86cbc2adc445fde5435eb5afababa",
    SMG = "005af87725b42ac4ca8103d11af6bf0c7d55f7b3",
    TacticalShotgun = "109d1326878cc594bc1bb42d126250810999782f"
}
local HC_BEAM_ORDER = {"DoubleBarrel", "Revolver", "Shotgun", "SMG", "TacticalShotgun"}
HC.HC_BEAM_OPTIONS = {
    "Beta", "Hallows", "Kitty", "Kirumi", "Rainbow", "Red", "Blue", "Green", "Orange"
}
HC.HC_SKIN.beams.DoubleBarrel = "Beta"
HC.HC_SKIN.beams.Revolver = "Beta"
HC.HC_SKIN.beams.Shotgun = "Beta"
HC.HC_SKIN.beams.SMG = "Beta"
HC.HC_SKIN.beams.TacticalShotgun = "Beta"

-- The in-game tool is "[Double-Barrel SG]" but HC keys it as "DoubleBarrel";
-- without this mapping HC skins never matched the double barrel.
local HC_TOOL_TO_KEY = {["Double-Barrel SG"] = "DoubleBarrel"}
local HC_KEY_TO_TOOL = {DoubleBarrel = "Double-Barrel SG"}

function HC.HC_folder(weapon)
    if weapon == "Knife" then return ReplicatedStorage:FindFirstChild("Knives") end
    local wraps = ReplicatedStorage:FindFirstChild("Wraps")
    if not wraps then return nil end
    local f = wraps:FindFirstChild("[" .. weapon .. "]")
    if not f and HC_KEY_TO_TOOL[weapon] then f = wraps:FindFirstChild("[" .. HC_KEY_TO_TOOL[weapon] .. "]") end
    return f
end

function HC.HC_getSkins(weapon)
    local folder = HC.HC_folder(weapon)
    local list = {}
    if folder then
        for _, item in ipairs(folder:GetChildren()) do
            if item.Name ~= "None" then table.insert(list, item.Name) end
        end
    end
    table.sort(list, function(a, b) return a:lower() < b:lower() end)
    table.insert(list, 1, "None") -- "None" always first (it used to sort in alphabetically)
    return list
end

function HC.HC_applySkin(tool)
    if not tool or not tool:IsA("Tool") then return end
    local inner = tool.Name:match("^%[(.+)%]$")
    if not inner then return end
    local weapon = HC_TOOL_TO_KEY[inner] or inner
    local old = tool:FindFirstChild("HC_SkinModel")
    if old then old:Destroy() end
    local handle = tool:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then return end
    if tool:GetAttribute("HC_OriginalTransparency") == nil then tool:SetAttribute("HC_OriginalTransparency", handle.Transparency) end
    handle.Transparency = tool:GetAttribute("HC_OriginalTransparency")
    local selected = HC.HC_SKIN.enabled and HC.HC_SKIN.selected[weapon]
    if not selected or selected == "None" then return end
    local folder = HC.HC_folder(weapon)
    local src = folder and folder:FindFirstChild(selected)
    if not src then return end
    local clone = src:Clone()
    clone.Name = "HC_SkinModel"
    if not clone:IsA("Model") then clone:Destroy() return end
    local primary = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart", true)
    if not primary then clone:Destroy() return end
    clone.PrimaryPart = primary
    for _, part in ipairs(clone:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Anchored = false
            part.CanCollide = false
            part.Massless = true
        end
    end
    clone.Parent = tool
    clone:PivotTo(handle.CFrame)
    for _, part in ipairs(clone:GetDescendants()) do
        if part:IsA("BasePart") then
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = handle
            weld.Part1 = part
            weld.Parent = part
        end
    end
    handle.Transparency = 1
end

function HC.HC_refreshSkins()
    eachTool(function(tool) pcall(HC.HC_applySkin, tool) end)
end

local hcOrigInventory, hcOrigEquipped = nil, nil
function HC.HC_applyBeams()
    local dataFolder = LocalPlayer:FindFirstChild("DataFolder")
    local inventory = dataFolder and dataFolder:FindFirstChild("InventoryData")
    local beamValue = inventory and inventory:FindFirstChild("BulletBeams")
    local equipped = dataFolder and dataFolder:FindFirstChild("EquippedBulletBeams")
    local beamOk = beamValue and beamValue:IsA("StringValue")
    local eqOk = equipped and equipped:IsA("StringValue")

    if not HC.HC_SKIN.beamsEnabled then
        -- turning beams OFF now puts the player's real values back
        if beamOk and hcOrigInventory ~= nil then beamValue.Value = hcOrigInventory end
        if eqOk and hcOrigEquipped ~= nil then equipped.Value = hcOrigEquipped end
        return
    end

    if beamOk then
        if hcOrigInventory == nil then hcOrigInventory = beamValue.Value end
        local decoded = {}
        if hcOrigInventory ~= "" then
            local ok, result = pcall(function() return HttpService:JSONDecode(hcOrigInventory) end)
            if ok and type(result) == "table" then decoded = result end
        end
        for _, weapon in ipairs(HC_BEAM_ORDER) do
            decoded[HC.HC_BEAM_HASH[weapon]] = {Name = HC.HC_SKIN.beams[weapon] or "Beta"}
        end
        beamValue.Value = HttpService:JSONEncode(decoded)
    end
    if eqOk then
        if hcOrigEquipped == nil then hcOrigEquipped = equipped.Value end
        local mapping = {}
        for _, weapon in ipairs(HC_BEAM_ORDER) do
            local hash = HC.HC_BEAM_HASH[weapon]
            mapping["[" .. weapon .. "]"] = hash
            if HC_KEY_TO_TOOL[weapon] then mapping["[" .. HC_KEY_TO_TOOL[weapon] .. "]"] = hash end
        end
        equipped.Value = HttpService:JSONEncode(mapping)
    end
end

-- ==================== CONTAINER / CHARACTER WIRING (once each) ====================
local bound = setmetatable({}, {__mode = "k"})
local function bindContainer(container)
    if not container or bound[container] then return end
    bound[container] = true
    for _, t in ipairs(container:GetChildren()) do
        if t:IsA("Tool") then hookTool(t) end
    end
    connect(container.ChildAdded, function(child)
        if not child:IsA("Tool") then return end
        hookTool(child)
        task.defer(function() pcall(HC.HC_applySkin, child) end)
        task.delay(0.1, function()
            if alive() and child.Parent then ensureSkin(child, true) end
        end)
    end)
end

local function onCharacter(char)
    for tool in pairs(knifeData) do
        if not tool.Parent then knifeData[tool] = nil end
    end
    task.spawn(function()
        task.wait(0.25)
        if not alive() then return end
        bindContainer(char)
        bindContainer(LocalPlayer:FindFirstChildOfClass("Backpack"))
        scanAllToolsForSkins()
        HC.HC_refreshSkins()
        HC.HC_applyBeams()
        for _, w in ipairs({0.5, 1.0, 2.0}) do
            task.wait(w)
            if not alive() then return end
            scanAllToolsForSkins()
        end
    end)
end

connect(LocalPlayer.ChildAdded, function(child)
    if child:IsA("Backpack") then
        task.delay(0.05, function()
            if not alive() then return end
            bindContainer(child)
            scanAllToolsForSkins()
        end)
    end
end)
connect(LocalPlayer.CharacterAdded, onCharacter)

bindContainer(LocalPlayer:FindFirstChildOfClass("Backpack"))
if LocalPlayer.Character then bindContainer(LocalPlayer.Character) end

-- safety net: re-applies a skin if the game wipes it (equip, respawn, texture reset)
task.spawn(function()
    while alive() do
        task.wait(0.4)
        if not alive() then break end
        pcall(function()
            eachTool(function(t) ensureSkin(t, false) end)
        end)
    end
end)

scanAllToolsForSkins()
HC.HC_refreshSkins()

-- ==================== SOFTSIGNAL V2 DECK UI ====================
local TweenService = game:GetService("TweenService")

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
for _, host in ipairs({PlayerGui, gethui and select(2, pcall(gethui)) or nil}) do
    if typeof(host) == "Instance" then
        local oldGui = host:FindFirstChild("AyeshaSoftSignalDeckUI")
        if oldGui then oldGui:Destroy() end
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "AyeshaSoftSignalDeckUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
local parented = false
if gethui then parented = pcall(function() gui.Parent = gethui() end) end
if not parented or not gui.Parent then gui.Parent = PlayerGui end

local T = {
    FrameGray = Color3.fromRGB(168, 176, 164),
    FrameLight = Color3.fromRGB(206, 212, 200),
    FrameDark = Color3.fromRGB(116, 126, 112),
    HeaderBg = Color3.fromRGB(230, 226, 208),
    CreamMain = Color3.fromRGB(242, 238, 218),
    RowBeige = Color3.fromRGB(222, 224, 206),
    OliveAccent = Color3.fromRGB(142, 176, 62),
    GreenScreen = Color3.fromRGB(58, 106, 16),
    GreenLight = Color3.fromRGB(78, 132, 26),
    GreenScreenDark = Color3.fromRGB(34, 70, 8),
    LimeActive = Color3.fromRGB(166, 230, 70),
    BunnyLime = Color3.fromRGB(186, 232, 108),
    CharcoalFace = Color3.fromRGB(40, 46, 40),
    PinkHot = Color3.fromRGB(232, 62, 136),
    PinkTrack = Color3.fromRGB(244, 178, 206),
    KillBeige = Color3.fromRGB(198, 184, 164),
    Ink = Color3.fromRGB(28, 34, 24),
    Muted = Color3.fromRGB(104, 112, 98),
    White = Color3.fromRGB(255, 255, 255),
    Black = Color3.fromRGB(0, 0, 0),
}

-- ---------- helpers ----------
local function corner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = inst
    return c
end

local function stroke(inst, col, th, trans)
    local s = Instance.new("UIStroke")
    s.Color = col or T.FrameDark
    s.Thickness = th or 1
    s.Transparency = trans or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

local function gradient(inst, c0, c1, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c0, c1)
    g.Rotation = rot or 90
    g.Parent = inst
    return g
end

local function box(parent, w, h, x, y, col, rad)
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(w, h)
    f.Position = UDim2.fromOffset(x, y)
    f.BackgroundColor3 = col or T.White
    f.BorderSizePixel = 0
    f.Parent = parent
    if rad then corner(f, rad) end
    return f
end

local function text(parent, str, x, y, w, h, col, size, font, align)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = UDim2.fromOffset(w, h)
    l.Position = UDim2.fromOffset(x, y)
    l.Text = str
    l.TextColor3 = col or T.Ink
    l.TextSize = size or 10
    l.Font = font or Enum.Font.Code
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.Parent = parent
    return l
end

local function button(parent, w, h, x, y, col, rad)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, h)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = col or T.White
    b.BorderSizePixel = 0
    b.Text = ""
    b.AutoButtonColor = false
    b.Parent = parent
    if rad then corner(b, rad) end
    return b
end

local function hover(btn)
    local glow = Instance.new("Frame")
    glow.Name = "HoverGlow"
    glow.Size = UDim2.fromScale(1, 1)
    glow.BackgroundColor3 = T.White
    glow.BackgroundTransparency = 1
    glow.BorderSizePixel = 0
    glow.Active = false
    glow.ZIndex = btn.ZIndex
    glow.Parent = btn
    local cr = btn:FindFirstChildOfClass("UICorner")
    if cr then corner(glow, cr.CornerRadius.Offset) end
    btn.MouseEnter:Connect(function() glow.BackgroundTransparency = 0.8 end)
    btn.MouseLeave:Connect(function() glow.BackgroundTransparency = 1 end)
end

-- bevelled beige hardware panel
local function panel(parent, w, h, x, y, col, rad)
    col = col or T.FrameLight
    local f = box(parent, w, h, x, y, T.White, rad or 8)
    gradient(f, col:Lerp(T.White, 0.4), col, 90)
    stroke(f, T.FrameDark, 1)
    return f
end

-- green LCD with optional scanlines
local function lcd(parent, w, h, x, y, scan)
    local f = box(parent, w, h, x, y, T.White, 5)
    gradient(f, T.GreenLight, T.GreenScreenDark, 90)
    stroke(f, T.GreenScreenDark, 1.5)
    f.ClipsDescendants = true
    if scan then
        for yy = 2, h, 4 do
            local s = box(f, w, 1, 0, yy, T.Black)
            s.BackgroundTransparency = 0.88
            s.ZIndex = 6
        end
    end
    return f
end

local function screw(parent, x, y)
    local s = box(parent, 7, 7, x, y, T.FrameDark, 4)
    local l = box(s, 5, 1, 1, 3, T.FrameLight)
    l.Rotation = 35
end

local function makeDraggable(handle, target, scaleObj)
    local dragging, didMove = false, false
    local startInput, startPos
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            didMove = false
            startInput = inp.Position
            startPos = target.Position
            local c
            c = inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if c then c:Disconnect() end
                end
            end)
        end
    end)
    connect(UserInputService.InputChanged, function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - startInput
            if d.Magnitude > 4 then didMove = true end
            local sc = scaleObj and scaleObj.Scale or 1
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X / sc, startPos.Y.Scale, startPos.Y.Offset + d.Y / sc)
        end
    end)
    return function() return didMove end
end

-- ---------- state ----------
local W, H = 560, 640
local TABS = {"Skin Changer", "Skin Changer HC", "Bullet Beams"}
local TAB_LABEL = {["Skin Changer"] = "SKIN CHANGER", ["Skin Changer HC"] = "HOOD CUSTOM", ["Bullet Beams"] = "BULLET BEAMS"}
local TAB_HEAD = {["Skin Changer"] = "YOUR SKINS.", ["Skin Changer HC"] = "HOOD CUSTOM.", ["Bullet Beams"] = "YOUR BEAMS."}
local TAB_SHORT = {["Skin Changer"] = "SKIN", ["Skin Changer HC"] = "HOOD", ["Bullet Beams"] = "BEAM"}

local activeTab = "Skin Changer"
local activeWeapon = "[Double-Barrel SG]"
local activeHCWeapon = "DoubleBarrel"
local weaponNames = {"[Double-Barrel SG]", "[Revolver]", "[TacticalShotgun]", "[Shotgun]", "[LMG]", "[Knife]"}
local hcWeapons = {"DoubleBarrel", "Revolver", "TacticalShotgun", "SMG", "Shotgun", "Knife"}
local beamWeapons = {"DoubleBarrel", "Revolver", "TacticalShotgun", "SMG", "Shotgun"}
local filterText = ""
local renderUI
local energy = 0

-- ---------- window ----------
local root = box(gui, W, H, 0, 0, T.White, 16)
root.AnchorPoint = Vector2.new(0.5, 0.5)
root.Position = UDim2.new(0.5, 0, 0.5, 0)
root.Name = "SoftSignalDeckFrame"
gradient(root, T.FrameLight, T.FrameGray, 90)
stroke(root, T.FrameDark, 2)

local uiScale = Instance.new("UIScale")
uiScale.Parent = root
local function fitScale()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    return math.clamp(math.min(vp.Y / 700, vp.X / 760), 0.5, 1)
end
uiScale.Scale = fitScale() * 0.88
TweenService:Create(uiScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = fitScale()}):Play()
do
    local cam = Workspace.CurrentCamera
    if cam then
        connect(cam:GetPropertyChangedSignal("ViewportSize"), function() uiScale.Scale = fitScale() end)
    end
end

screw(root, 6, 6); screw(root, W - 13, 6); screw(root, 6, H - 13); screw(root, W - 13, H - 13)

-- hanging lanyard tag (left of window, swings)
local tag = box(root, 84, 196, -96, 44, T.White, 14)
gradient(tag, T.FrameLight, T.FrameGray, 90)
stroke(tag, T.FrameDark, 1.5)
local tagHole = box(tag, 14, 14, 35, 8, T.CreamMain, 7)
stroke(tagHole, T.FrameDark, 1.5)
local tagFace = box(tag, 58, 58, 13, 30, T.CharcoalFace, 10)
stroke(tagFace, T.FrameDark, 1)
box(tagFace, 6, 8, 16, 20, T.White, 2)
box(tagFace, 6, 8, 36, 20, T.White, 2)
box(tagFace, 10, 3, 24, 38, T.White, 2)
local blushL = box(tagFace, 8, 4, 8, 32, T.PinkHot, 2); blushL.BackgroundTransparency = 0.45
local blushR = box(tagFace, 8, 4, 42, 32, T.PinkHot, 2); blushR.BackgroundTransparency = 0.45
text(tag, "ayesha", 0, 92, 84, 14, T.Ink, 11, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
text(tag, "skin systems", 0, 104, 84, 10, T.Muted, 8, Enum.Font.Code, Enum.TextXAlignment.Center)
local tagLcd = lcd(tag, 66, 44, 9, 122, true)
local tagTxt = text(tagLcd, "SIG\n01", 0, 0, 66, 44, T.LimeActive, 11, Enum.Font.Code, Enum.TextXAlignment.Center)
tagTxt.ZIndex = 3
box(tag, 22, 6, 11, 176, T.PinkHot, 3)
box(tag, 22, 6, 41, 176, T.PinkTrack, 3)

-- heart (minimized state)
local heartBtn = Instance.new("TextButton")
heartBtn.Name = "SoftSignalHeartReopen"
heartBtn.Size = UDim2.fromOffset(40, 40)
heartBtn.Position = UDim2.new(0.5, -20, 0.5, -20)
heartBtn.BackgroundColor3 = T.HeaderBg
heartBtn.BorderSizePixel = 0
heartBtn.Text = "♥"
heartBtn.TextColor3 = T.PinkHot
heartBtn.TextSize = 20
heartBtn.Font = Enum.Font.GothamBold
heartBtn.Visible = false
heartBtn.ZIndex = 40
heartBtn.Parent = gui
corner(heartBtn, 20)
stroke(heartBtn, T.FrameDark, 2)
local heartMoved = makeDraggable(heartBtn, heartBtn)

-- header
local header = panel(root, W - 20, 34, 10, 10, T.HeaderBg, 8)
box(header, 4, 18, 10, 8, T.OliveAccent, 2)
text(header, "softsignal", 20, 0, 130, 34, T.Ink, 17, Enum.Font.GothamBold)
text(header, "PERSONAL SIGNAL STATION", 132, 2, 200, 30, T.Muted, 8, Enum.Font.Code)
text(header, "SIG-01 // EST. 2026", W - 20 - 190, 0, 150, 34, T.Muted, 9, Enum.Font.Code, Enum.TextXAlignment.Right)
local minBtn = button(header, 24, 20, W - 20 - 32, 7, T.FrameLight, 5)
stroke(minBtn, T.FrameDark, 1)
text(minBtn, "-", 0, 0, 24, 20, T.Ink, 14, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
hover(minBtn)

local function setMinimized(state)
    root.Visible = not state
    heartBtn.Visible = state
    if state then
        local sc = uiScale.Scale
        heartBtn.Position = UDim2.new(root.Position.X.Scale, root.Position.X.Offset - 20,
            root.Position.Y.Scale, root.Position.Y.Offset - math.floor(H * sc * 0.5) + 14)
    end
end
minBtn.MouseButton1Click:Connect(function() setMinimized(true) end)
heartBtn.MouseButton1Click:Connect(function()
    if heartMoved() then return end
    setMinimized(false)
end)
connect(UserInputService.InputBegan, function(inp, gp)
    if not gp and inp.KeyCode == Enum.KeyCode.RightShift then
        setMinimized(root.Visible)
    end
end)
makeDraggable(header, root, uiScale)

-- ---------- upper deck: oscilloscope + gauges ----------
local scopePanel = panel(root, 340, 104, 10, 50)
text(scopePanel, "RF // FREQUENCY MONITOR", 10, 3, 200, 12, T.Muted, 8)
box(scopePanel, 18, 6, 340 - 28, 7, T.PinkHot, 3)

local SC_W, SC_H, N = 324, 64, 40
local scope = lcd(scopePanel, SC_W, SC_H, 8, 17, true)
for gx = 1, 7 do
    local l = box(scope, 1, SC_H, gx * SC_W / 8, 0, T.LimeActive); l.BackgroundTransparency = 0.88
end
for gy = 1, 3 do
    local l = box(scope, SC_W, 1, 0, gy * SC_H / 4, T.LimeActive); l.BackgroundTransparency = 0.88
end
local segs, glows = {}, {}
for i = 1, N do
    local g = box(scope, 8, 5, 0, 0, T.LimeActive, 3)
    g.AnchorPoint = Vector2.new(0.5, 0.5); g.BackgroundTransparency = 0.8; g.ZIndex = 3
    local s = box(scope, 8, 2, 0, 0, T.LimeActive)
    s.AnchorPoint = Vector2.new(0.5, 0.5); s.ZIndex = 4
    glows[i] = g; segs[i] = s
end

local barTrack = box(scopePanel, 324, 5, 8, 88, T.RowBeige, 3)
local barFill = box(barTrack, 10, 5, 0, 0, T.OliveAccent, 3)
barFill.Size = UDim2.new(0.3, 0, 1, 0)
text(scopePanel, "LVL", 8, 92, 40, 10, T.Muted, 7)
text(scopePanel, "ACTIVE MODULES", 340 - 108, 92, 100, 10, T.Muted, 7, Enum.Font.Code, Enum.TextXAlignment.Right)

local gaugePanel = panel(root, 192, 104, 358, 50)
local gaugeInner, gaugeGrad = {}, {}
local gaugeX = {10, 72, 134}
for idx, tabKey in ipairs(TABS) do
    local bez = button(gaugePanel, 48, 48, gaugeX[idx], 10, T.White, 24)
    gradient(bez, T.White, T.FrameGray, 90)
    stroke(bez, T.FrameDark, 2)
    local inner = box(bez, 34, 34, 7, 7, T.White, 17)
    gaugeGrad[tabKey] = gradient(inner, T.CharcoalFace, T.CharcoalFace, 90)
    stroke(inner, T.Ink, 1)
    local gloss = box(inner, 16, 7, 5, 4, T.White, 4)
    gloss.BackgroundTransparency = 0.55
    gaugeInner[tabKey] = inner
    text(gaugePanel, TAB_SHORT[tabKey], gaugeX[idx] - 6, 60, 60, 10, T.Muted, 8, Enum.Font.Code, Enum.TextXAlignment.Center)
    bez.MouseButton1Click:Connect(function()
        if tabKey == "Skin Changer" then
            skinConfig.skins.enabled = not skinConfig.skins.enabled
            refreshSkinState()
        elseif tabKey == "Skin Changer HC" then
            HC.HC_SKIN.enabled = not HC.HC_SKIN.enabled
            HC.HC_refreshSkins()
        else
            HC.HC_SKIN.beamsEnabled = not HC.HC_SKIN.beamsEnabled
            HC.HC_applyBeams()
        end
        renderUI()
    end)
end

local signalBtn = button(gaugePanel, 172, 22, 10, 76, T.White, 5)
gradient(signalBtn, T.GreenLight, T.GreenScreenDark, 90)
stroke(signalBtn, T.GreenScreenDark, 1.5)
local signalTxt = text(signalBtn, "SIGNAL READY", 0, 0, 172, 22, T.LimeActive, 11, Enum.Font.Code, Enum.TextXAlignment.Center)
signalBtn.MouseButton1Click:Connect(function()
    scanAllToolsForSkins()
    HC.HC_refreshSkins()
    if HC.HC_SKIN.beamsEnabled then HC.HC_applyBeams() end
    signalTxt.Text = "SYNCING..."
    task.delay(0.6, function() signalTxt.Text = "SIGNAL READY" end)
    renderUI()
end)

-- ---------- dial strip ----------
local dialStrip = panel(root, W - 20, 46, 10, 160, T.FrameLight)
local dials = {}
local function makeDial(parent, x, y, size)
    local d = box(parent, size, size, x, y, T.CreamMain, size / 2)
    stroke(d, T.Ink, 1.5)
    for k = 0, 3 do
        local c = box(d, size, size, 0, 0, T.White); c.BackgroundTransparency = 1; c.Rotation = k * 90
        box(c, 2, 4, size / 2 - 1, 2, T.Ink)
    end
    local minC = box(d, size, size, 0, 0, T.White); minC.BackgroundTransparency = 1
    box(minC, 2, size / 2 - 7, size / 2 - 1, 6, T.Ink)
    local secC = box(d, size, size, 0, 0, T.White); secC.BackgroundTransparency = 1
    box(secC, 1, size / 2 - 4, size / 2 - 0.5, 4, T.PinkHot)
    box(d, 5, 5, size / 2 - 2.5, size / 2 - 2.5, T.PinkHot, 3)
    return {minC = minC, secC = secC}
end
dials[1] = makeDial(dialStrip, 10, 6, 34); dials[1].mode = "clock"
dials[2] = makeDial(dialStrip, 52, 6, 34); dials[2].mode = "sweep"
dials[3] = makeDial(dialStrip, W - 20 - 94, 6, 34); dials[3].mode = "sweepslow"
dials[4] = makeDial(dialStrip, W - 20 - 44, 6, 34); dials[4].mode = "clock"

local readout = lcd(dialStrip, W - 20 - 192, 34, 96, 6, true)
local readoutTxt = text(readout, "", 8, 0, W - 20 - 192 - 30, 34, T.LimeActive, 10, Enum.Font.Code)
readoutTxt.ZIndex = 3
local readoutDot = text(readout, "●", W - 20 - 192 - 22, 0, 16, 34, T.LimeActive, 10, Enum.Font.Code, Enum.TextXAlignment.Center)
readoutDot.ZIndex = 3

-- ---------- body ----------
local BODY_Y, BODY_H = 212, 390
local leftCol = box(root, 170, BODY_H, 10, BODY_Y, T.White)
leftCol.BackgroundTransparency = 1

-- nav screen
local navPanel = panel(leftCol, 170, 112, 0, 0)
local navLcd = lcd(navPanel, 158, 100, 6, 6, true)
text(navLcd, "SELECT // CHANNEL", 8, 2, 146, 12, T.LimeActive, 8).ZIndex = 3
local navRows, navLabels = {}, {}
for i, tabKey in ipairs(TABS) do
    local row = button(navLcd, 148, 24, 5, 16 + (i - 1) * 27, T.GreenScreenDark, 4)
    row.ZIndex = 3
    local face = box(row, 16, 16, 5, 4, T.PinkHot, 4)
    face.ZIndex = 4
    local e1 = box(face, 3, 4, 4, 5, T.White, 1); e1.ZIndex = 5
    local e2 = box(face, 3, 4, 9, 5, T.White, 1); e2.ZIndex = 5
    local lbl = text(row, TAB_LABEL[tabKey], 28, 0, 118, 24, T.White, 10, Enum.Font.GothamBold)
    lbl.ZIndex = 4
    navRows[tabKey] = row
    navLabels[tabKey] = lbl
    hover(row)
    row.MouseButton1Click:Connect(function()
        activeTab = tabKey
        if tabKey == "Bullet Beams" and not table.find(beamWeapons, activeHCWeapon) then activeHCWeapon = "DoubleBarrel" end
        renderUI()
    end)
end

-- toggle panel
local togPanel = panel(leftCol, 170, 66, 0, 118)
local toggleActionBtn = button(togPanel, 76, 24, 6, 7, T.PinkHot, 12)
text(toggleActionBtn, "ON / OFF", 0, 0, 76, 24, T.White, 10, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
stroke(toggleActionBtn, T.FrameDark, 1)
hover(toggleActionBtn)
local clearActionBtn = button(togPanel, 76, 24, 88, 7, T.FrameLight, 12)
text(clearActionBtn, "CLEAR", 0, 0, 76, 24, T.Ink, 10, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
stroke(clearActionBtn, T.FrameDark, 1)
hover(clearActionBtn)
local statusLbl = text(togPanel, "", 8, 36, 156, 26, T.Ink, 9, Enum.Font.Code)

-- CD player
local cdPanel = panel(leftCol, 170, 202, 0, 188)
text(cdPanel, "CD-01", 8, 3, 60, 12, T.Muted, 8)
box(cdPanel, 22, 6, 170 - 30, 7, T.PinkHot, 3)
local disc = box(cdPanel, 84, 84, 43, 18, T.White, 42)
local discGrad = Instance.new("UIGradient")
discGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, T.CreamMain),
    ColorSequenceKeypoint.new(0.25, T.BunnyLime),
    ColorSequenceKeypoint.new(0.5, T.PinkTrack),
    ColorSequenceKeypoint.new(0.75, T.OliveAccent),
    ColorSequenceKeypoint.new(1, T.CreamMain),
})
discGrad.Parent = disc
stroke(disc, T.FrameDark, 2)
local ring = box(disc, 40, 40, 22, 22, T.White, 20)
ring.BackgroundTransparency = 1
stroke(ring, T.White, 1.5, 0.5)
local hole = box(disc, 18, 18, 33, 33, T.CreamMain, 9)
stroke(hole, T.FrameDark, 1.5)

local cdLcd = lcd(cdPanel, 154, 40, 8, 108, true)
local cdStatusLbl = text(cdLcd, "", 6, 0, 144, 40, T.LimeActive, 9, Enum.Font.Code)
cdStatusLbl.ZIndex = 3

local cdTrack = box(cdPanel, 154, 4, 8, 154, T.PinkTrack, 2)
local cdFill = box(cdTrack, 10, 4, 0, 0, T.PinkHot, 2)
cdFill.Size = UDim2.new(0, 0, 1, 0)

local transport = {}
local tLabels = {"|<", ">", ">|", "[]"}
for i = 1, 4 do
    local tb = button(cdPanel, 34, 24, 8 + (i - 1) * 40, 168, i == 2 and T.PinkHot or T.FrameLight, 12)
    stroke(tb, T.FrameDark, 1)
    text(tb, tLabels[i], 0, 0, 34, 24, i == 2 and T.White or T.Ink, 11, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    hover(tb)
    transport[i] = tb
end

-- right: main "blog" window
local rightX = 186
local rightW = W - 10 - rightX
local rightPanel = panel(root, rightW, BODY_H, rightX, BODY_Y, T.CreamMain)

local titleBar = box(rightPanel, rightW - 12, 18, 6, 6, T.HeaderBg, 4)
stroke(titleBar, T.FrameDark, 1)
box(titleBar, 6, 6, 6, 6, T.PinkHot, 3)
box(titleBar, 6, 6, 16, 6, T.OliveAccent, 3)
box(titleBar, 6, 6, 26, 6, T.FrameDark, 3)
text(titleBar, "ayesha // module.exe", 40, 0, 200, 18, T.Muted, 8)

local headLbl = text(rightPanel, "YOUR SKINS.", 14, 30, 260, 24, T.Ink, 20, Enum.Font.GothamBold)
local subLbl = text(rightPanel, "", 14, 54, 260, 18, T.PinkHot, 12, Enum.Font.GothamBold)

local stamp = box(rightPanel, 56, 56, rightW - 70, 26, T.CreamMain, 28)
stroke(stamp, T.PinkHot, 2)
local stampInner = box(stamp, 44, 44, 6, 6, T.CreamMain, 22)
stampInner.BackgroundTransparency = 1
stroke(stampInner, T.PinkHot, 1, 0.5)
local stampTxt = text(stamp, "SKIN\nON", 0, 0, 56, 56, T.PinkHot, 10, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
stamp.Rotation = -14

local topGunStrip = Instance.new("ScrollingFrame")
topGunStrip.Size = UDim2.fromOffset(rightW - 12, 32)
topGunStrip.Position = UDim2.fromOffset(6, 86)
topGunStrip.BackgroundColor3 = T.RowBeige
topGunStrip.BorderSizePixel = 0
topGunStrip.ScrollBarThickness = 2
topGunStrip.ScrollBarImageColor3 = T.OliveAccent
topGunStrip.ScrollingDirection = Enum.ScrollingDirection.X
topGunStrip.CanvasSize = UDim2.new()
topGunStrip.AutomaticCanvasSize = Enum.AutomaticSize.X
topGunStrip.Parent = rightPanel
corner(topGunStrip, 6)
stroke(topGunStrip, T.FrameDark, 1)
local stripPad = Instance.new("UIPadding", topGunStrip)
stripPad.PaddingLeft = UDim.new(0, 5)
local topGunLayout = Instance.new("UIListLayout", topGunStrip)
topGunLayout.FillDirection = Enum.FillDirection.Horizontal
topGunLayout.VerticalAlignment = Enum.VerticalAlignment.Center
topGunLayout.Padding = UDim.new(0, 4)
topGunLayout.SortOrder = Enum.SortOrder.LayoutOrder

local filterRow = box(rightPanel, rightW - 12, 26, 6, 124, T.RowBeige, 6)
stroke(filterRow, T.FrameDark, 1)
text(filterRow, "FIND", 8, 0, 34, 26, T.OliveAccent, 9, Enum.Font.Code)
local filterInput = Instance.new("TextBox")
filterInput.Size = UDim2.new(1, -50, 1, -4)
filterInput.Position = UDim2.fromOffset(44, 2)
filterInput.BackgroundTransparency = 1
filterInput.Text = ""
filterInput.PlaceholderText = "filter name..."
filterInput.PlaceholderColor3 = T.Muted
filterInput.TextColor3 = T.Ink
filterInput.TextSize = 11
filterInput.Font = Enum.Font.Code
filterInput.TextXAlignment = Enum.TextXAlignment.Left
filterInput.ClearTextOnFocus = false
filterInput.Parent = filterRow

local itemListScroll = Instance.new("ScrollingFrame")
itemListScroll.Size = UDim2.fromOffset(rightW - 12, BODY_H - 156 - 34)
itemListScroll.Position = UDim2.fromOffset(6, 156)
itemListScroll.BackgroundTransparency = 1
itemListScroll.BorderSizePixel = 0
itemListScroll.ScrollBarThickness = 4
itemListScroll.ScrollBarImageColor3 = T.OliveAccent
itemListScroll.CanvasSize = UDim2.new()
itemListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
itemListScroll.Parent = rightPanel
local listPad = Instance.new("UIPadding", itemListScroll)
listPad.PaddingRight = UDim.new(0, 6)
local itemListLayout = Instance.new("UIListLayout", itemListScroll)
itemListLayout.Padding = UDim.new(0, 4)
itemListLayout.SortOrder = Enum.SortOrder.LayoutOrder

local footLcd = lcd(rightPanel, rightW - 12, 24, 6, BODY_H - 30, true)
local footTxt = text(footLcd, "", 8, 0, rightW - 30, 24, T.LimeActive, 9, Enum.Font.Code)
footTxt.ZIndex = 3

-- bottom bar
local killBtn = button(root, W - 20, 24, 10, H - 34, T.KillBeige, 8)
stroke(killBtn, T.FrameDark, 1)
local KILL_IDLE = "KILLSWITCH // UNLOAD   [RSHIFT = HIDE]"
local killLbl = text(killBtn, KILL_IDLE, 0, 0, W - 20, 24, T.Ink, 10, Enum.Font.Code, Enum.TextXAlignment.Center)
text(killBtn, "ayesha.skin // v2", 10, 0, 120, 24, T.Muted, 8, Enum.Font.Code)
hover(killBtn)

local function unloadAll()
    _G.AyeshaKilled = true
    pcall(function() eachTool(function(t) pcall(revertTool, t) end) end)
    pcall(function()
        HC.HC_SKIN.enabled = false
        HC.HC_refreshSkins()
        HC.HC_SKIN.beamsEnabled = false
        HC.HC_applyBeams()
    end)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    gui:Destroy()
end

local killArmed = false
killBtn.MouseButton1Click:Connect(function()
    if not killArmed then
        killArmed = true
        killLbl.Text = "CLICK AGAIN TO UNLOAD"
        task.delay(2, function()
            killArmed = false
            if killLbl.Parent then killLbl.Text = KILL_IDLE end
        end)
        return
    end
    unloadAll()
end)

-- ---------- logic ----------
local function getNormalSkinNames(toolName)
    local names = {}
    if toolName == "[Knife]" then
        for name in pairs(knifeSkins) do table.insert(names, name) end
    else
        local modules = ReplicatedStorage:FindFirstChild("SkinModules")
        if modules then
            local ok, data = pcall(require, modules)
            if ok and data and data[toolName] then
                for name in pairs(data[toolName]) do
                    if type(name) == "string" then table.insert(names, name) end
                end
            end
        end
    end
    table.sort(names, function(a, b) return a:lower() < b:lower() end)
    return names
end

local function applyNormalSkin(toolName, skinName)
    skinConfig.skins.enabled = true
    skinConfig.skins.weapons[toolName] = skinName
    local tool = nil
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if char then
        local f = char:FindFirstChild(toolName)
        if f and f:IsA("Tool") then tool = f end
    end
    if not tool and bp then
        local f = bp:FindFirstChild(toolName)
        if f and f:IsA("Tool") then tool = f end
    end
    if tool then
        if toolName == "[Knife]" then
            if char and tool.Parent == char then pcall(applyKnife, char, tool, skinName) end
        else
            pcall(applygun, tool, skinName)
        end
    end
end

local function matchesFilter(str)
    local q = string.lower(filterText)
    if q == "" then return true end
    return string.find(string.lower(str), q, 1, true) ~= nil
end

local function chipList()
    if activeTab == "Skin Changer" then return weaponNames, activeWeapon end
    if activeTab == "Skin Changer HC" then return hcWeapons, activeHCWeapon end
    return beamWeapons, activeHCWeapon
end

local function itemNames()
    if activeTab == "Skin Changer" then return getNormalSkinNames(activeWeapon) end
    if activeTab == "Skin Changer HC" then return HC.HC_getSkins(activeHCWeapon) end
    return HC.HC_BEAM_OPTIONS
end

local function currentItem()
    if activeTab == "Skin Changer" then return skinConfig.skins.weapons[activeWeapon] or "" end
    if activeTab == "Skin Changer HC" then return HC.HC_SKIN.selected[activeHCWeapon] or "None" end
    return HC.HC_SKIN.beams[activeHCWeapon] or "Beta"
end

local function tabEnabled(tabKey)
    if tabKey == "Skin Changer" then return skinConfig.skins.enabled end
    if tabKey == "Skin Changer HC" then return HC.HC_SKIN.enabled end
    return HC.HC_SKIN.beamsEnabled
end

local function selectItem(name)
    if activeTab == "Skin Changer" then
        applyNormalSkin(activeWeapon, name)
    elseif activeTab == "Skin Changer HC" then
        HC.HC_SKIN.selected[activeHCWeapon] = name
        HC.HC_refreshSkins()
    else
        HC.HC_SKIN.beams[activeHCWeapon] = name
        HC.HC_applyBeams()
    end
end

local function stepItem(dir)
    local list = {}
    for _, n in ipairs(itemNames()) do
        if matchesFilter(n) then table.insert(list, n) end
    end
    if #list == 0 then return end
    local cur = currentItem()
    local idx = table.find(list, cur) or 0
    if idx == 0 then
        idx = dir > 0 and 1 or #list
    else
        idx = ((idx - 1 + dir) % #list) + 1
    end
    selectItem(list[idx])
    renderUI()
end

toggleActionBtn.MouseButton1Click:Connect(function()
    if activeTab == "Skin Changer" then
        skinConfig.skins.enabled = not skinConfig.skins.enabled
        refreshSkinState()
    elseif activeTab == "Skin Changer HC" then
        HC.HC_SKIN.enabled = not HC.HC_SKIN.enabled
        HC.HC_refreshSkins()
    else
        HC.HC_SKIN.beamsEnabled = not HC.HC_SKIN.beamsEnabled
        HC.HC_applyBeams()
    end
    renderUI()
end)

local function doClear()
    if activeTab == "Skin Changer" then
        skinConfig.skins.weapons[activeWeapon] = ""
        revertWeapon(activeWeapon)
    elseif activeTab == "Skin Changer HC" then
        HC.HC_SKIN.selected[activeHCWeapon] = "None"
        HC.HC_refreshSkins()
    else
        HC.HC_SKIN.beams[activeHCWeapon] = "Beta"
        HC.HC_applyBeams()
    end
    renderUI()
end
clearActionBtn.MouseButton1Click:Connect(doClear)

transport[1].MouseButton1Click:Connect(function() stepItem(-1) end)
transport[2].MouseButton1Click:Connect(function()
    scanAllToolsForSkins()
    HC.HC_refreshSkins()
    if HC.HC_SKIN.beamsEnabled then HC.HC_applyBeams() end
    renderUI()
end)
transport[3].MouseButton1Click:Connect(function() stepItem(1) end)
transport[4].MouseButton1Click:Connect(doClear)

filterInput:GetPropertyChangedSignal("Text"):Connect(function()
    filterText = filterInput.Text or ""
    renderUI()
end)

-- ---------- render ----------
renderUI = function()
    energy = 0
    for _, tabKey in ipairs(TABS) do
        local act = (activeTab == tabKey)
        local on = tabEnabled(tabKey)
        if on then energy += 1 end

        navRows[tabKey].BackgroundColor3 = act and T.LimeActive or T.GreenScreenDark
        navLabels[tabKey].TextColor3 = act and T.Ink or T.White
        navLabels[tabKey].Text = TAB_LABEL[tabKey]

        local g = gaugeGrad[tabKey]
        if on then
            g.Color = ColorSequence.new(T.LimeActive, T.GreenScreen)
        else
            g.Color = ColorSequence.new(Color3.fromRGB(70, 76, 68), T.CharcoalFace)
        end
        local ig = gaugeInner[tabKey]
        local s = ig:FindFirstChildOfClass("UIStroke")
        if s then s.Color = act and T.PinkHot or T.Ink; s.Thickness = act and 2 or 1 end
    end

    local on = tabEnabled(activeTab)
    local chips, chipSel = chipList()
    local cur = currentItem()
    local disp = (cur ~= "" and cur ~= "None") and cur or "Default"

    headLbl.Text = TAB_HEAD[activeTab]
    subLbl.Text = "// " .. (activeTab == "Skin Changer" and activeWeapon or activeHCWeapon)
    stampTxt.Text = TAB_SHORT[activeTab] .. "\n" .. (on and "ON" or "OFF")
    stampTxt.TextColor3 = on and T.PinkHot or T.Muted
    local ss = stamp:FindFirstChildOfClass("UIStroke")
    if ss then ss.Color = on and T.PinkHot or T.Muted end

    statusLbl.Text = (on and "● ON  // " or "○ OFF // ") .. TAB_SHORT[activeTab] .. "\n" .. TAB_LABEL[activeTab]
    statusLbl.TextColor3 = on and T.Ink or T.Muted
    cdStatusLbl.Text = "> " .. chipSel .. "\n  " .. disp
    readoutTxt.Text = (on and "[ ON ] " or "[ OFF] ") .. TAB_LABEL[activeTab] .. "\n" .. chipSel .. " :: " .. disp

    for _, c in ipairs(topGunStrip:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end
    for _, c in ipairs(itemListScroll:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end

    for i, w in ipairs(chips) do
        local sel = (w == chipSel)
        local chip = button(topGunStrip, 104, 22, 0, 0, sel and T.LimeActive or T.FrameLight, 11)
        chip.LayoutOrder = i
        stroke(chip, sel and T.OliveAccent or T.FrameDark, 1)
        text(chip, w, 0, 0, 104, 22, T.Ink, 9, sel and Enum.Font.GothamBold or Enum.Font.Code, Enum.TextXAlignment.Center)
        hover(chip)
        chip.MouseButton1Click:Connect(function()
            if activeTab == "Skin Changer" then activeWeapon = w else activeHCWeapon = w end
            renderUI()
        end)
    end

    local shown, total, selIdx = 0, 0, 0
    for _, name in ipairs(itemNames()) do
        total += 1
        if name == cur then selIdx = total end
        if matchesFilter(name) then
            shown += 1
            local sel = (name == cur)
            local row = button(itemListScroll, 100, 38, 0, 0, sel and T.BunnyLime or T.RowBeige, 6)
            row.Size = UDim2.new(1, 0, 0, 38)
            row.LayoutOrder = shown
            stroke(row, sel and T.OliveAccent or T.FrameDark, 1, sel and 0 or 0.4)
            local badge = box(row, 28, 16, 8, 11, sel and T.PinkHot or T.FrameDark, 8)
            text(badge, string.format("%02d", shown), 0, 0, 28, 16, T.White, 9, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
            text(row, name, 44, 0, 220, 38, T.Ink, 12, Enum.Font.GothamBold)
            local tailTxt = text(row, sel and "ON ♥" or ">", 0, 0, 100, 38, sel and T.PinkHot or T.Muted, 10, Enum.Font.Code, Enum.TextXAlignment.Right)
            tailTxt.Size = UDim2.new(1, -10, 1, 0)
            tailTxt.Position = UDim2.fromOffset(0, 0)
            hover(row)
            row.MouseButton1Click:Connect(function()
                selectItem(name)
                renderUI()
            end)
        end
    end

    footTxt.Text = string.format("%d / %d ITEMS  //  EQUIPPED: %s", shown, total, disp)
    cdFill.Size = UDim2.new(total > 0 and (selIdx / total) or 0, 0, 1, 0)
end

-- ---------- animation ----------
connect(RunService.RenderStepped, function()
    if not alive() or not gui.Parent then return end
    local t = os.clock()

    if heartBtn.Visible then
        heartBtn.TextSize = math.floor(20 + math.sin(t * 6) * 3)
    end
    if not root.Visible then return end

    -- oscilloscope
    local amp = 0.30 + 0.06 * energy
    local px, py = 0, SC_H / 2
    for i = 0, N do
        local n = i / N
        local x = n * SC_W
        local y = SC_H / 2 + (math.sin(n * math.pi * 3 + t * 2.4) * 0.6 + math.sin(n * math.pi * 7 - t * 3.1) * 0.25) * SC_H * amp
        if i > 0 then
            local dx, dy = x - px, y - py
            local len = math.sqrt(dx * dx + dy * dy) + 1
            local pos = UDim2.fromOffset((x + px) / 2, (y + py) / 2)
            local rot = math.deg(math.atan2(dy, dx))
            local s, g = segs[i], glows[i]
            s.Size = UDim2.fromOffset(len, 2); s.Position = pos; s.Rotation = rot
            g.Size = UDim2.fromOffset(len, 6); g.Position = pos; g.Rotation = rot
        end
        px, py = x, y
    end
    barFill.Size = UDim2.new(0.12 + 0.28 * energy + math.sin(t * 2) * 0.03, 0, 1, 0)

    -- dials
    local now = os.time()
    for _, d in ipairs(dials) do
        if d.mode == "clock" then
            d.secC.Rotation = (now % 60) * 6
            d.minC.Rotation = ((now / 60) % 60) * 6
        elseif d.mode == "sweep" then
            d.secC.Rotation = (t * 120) % 360
            d.minC.Rotation = (t * 20) % 360
        else
            d.secC.Rotation = (t * 45) % 360
            d.minC.Rotation = -(t * 10) % 360
        end
    end

    -- CD disc + blinking lights
    discGrad.Rotation = (t * 90) % 360
    local blink = 0.5 + 0.5 * math.sin(t * 4)
    readoutDot.TextTransparency = 1 - blink
    tagTxt.TextTransparency = 0.35 * (1 - blink)
    tag.Rotation = math.sin(t * 1.3) * 2.2
    stamp.Rotation = -14 + math.sin(t * 1.8) * 3
end)

renderUI()
