-- // aespa SWAN UI // White feather, pearl, and silver interface theme

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local cam = Workspace.CurrentCamera
local mouse = Player:GetMouse()

if PlayerGui:FindFirstChild("SkyAnimeCardUI") then
	PlayerGui.SkyAnimeCardUI:Destroy()
end
if PlayerGui:FindFirstChild("SkyAnimeESPFolder") then
	PlayerGui.SkyAnimeESPFolder:Destroy()
end
if _G.SkyAnimeConnections then
	for _, conn in ipairs(_G.SkyAnimeConnections) do
		pcall(function() conn:Disconnect() end)
	end
end
_G.SkyAnimeConnections = {}

local function trackConn(conn)
	table.insert(_G.SkyAnimeConnections, conn)
	return conn
end

local SKY = {
	GridLight = Color3.fromRGB(255, 255, 255),
	GridDark = Color3.fromRGB(255, 250, 226),
	BorderBlue = Color3.fromRGB(222, 197, 112),
	StripeBlue = Color3.fromRGB(248, 225, 145),
	White = Color3.fromRGB(255, 255, 255),
	SoftCream = Color3.fromRGB(255, 253, 242),
	RowTint = Color3.fromRGB(255, 247, 213),
	Ink = Color3.fromRGB(75, 62, 29),
	Muted = Color3.fromRGB(145, 119, 55),
	AccentPink = Color3.fromRGB(239, 195, 72), -- swan gold
	AccentMint = Color3.fromRGB(255, 231, 153), -- soft swan yellow
}

local uiFont = Enum.Font.Gotham
local monoFont = Enum.Font.GothamMedium

-- // Settings (Camlock, Zoomrate & Hitbox start OFF on execute)
_G.FOV_RADIUS = _G.FOV_RADIUS or 110
_G.ShowFOV = false -- Always start hidden on every execution; user can enable it manually
_G.RevolverBypass = _G.RevolverBypass or false
_G.WallCheck = _G.WallCheck or false
_G.SilentAimEnabled = (_G.SilentAimEnabled == nil) and true or _G.SilentAimEnabled
_G.KnockCheck = _G.KnockCheck or false
_G.Whitelist = _G.Whitelist or {}
_G.BulletSpreadAmount = _G.BulletSpreadAmount or 100

_G.CamlockEnabled = false
_G.CamlockToggleKey = _G.CamlockToggleKey or "C"
_G.CamlockMode = _G.CamlockMode or "Toggle"
_G.CamlockAutoToggle = false
_G.CamlockUseRMB = _G.CamlockUseRMB or false
_G.CamlockHitPart = _G.CamlockHitPart or "HumanoidRootPart"
_G.CamlockEasingStyle = _G.CamlockEasingStyle or "Quad"
_G.CamlockEasingDirection = _G.CamlockEasingDirection or "Out"
_G.CamlockFOVRadius = _G.CamlockFOVRadius or 1000
_G.CamlockClosestPointMode = _G.CamlockClosestPointMode or "Default"
_G.CamlockClosestPointScale = _G.CamlockClosestPointScale or 0
_G.CamlockSmoothness = _G.CamlockSmoothness or 0.18
_G.CamlockPullStrengthEnabled = _G.CamlockPullStrengthEnabled or false
_G.CamlockPullStrengthBaseValue = _G.CamlockPullStrengthBaseValue or 0
_G.CamlockPullStrengthMoveValue = _G.CamlockPullStrengthMoveValue or 0
_G.CamlockPredictionEnabled = _G.CamlockPredictionEnabled or false
_G.CamlockPredictionX = _G.CamlockPredictionX or 0
_G.CamlockPredictionY = _G.CamlockPredictionY or 0
_G.CamlockPredictionZ = _G.CamlockPredictionZ or 0
_G.CamlockMaxDistance = _G.CamlockMaxDistance or 0
_G.CamlockConditionsForceField = _G.CamlockConditionsForceField or false
_G.CamlockConditionsVisible = _G.CamlockConditionsVisible or false
_G.CamlockConditionsCarried = _G.CamlockConditionsCarried or false
_G.CamlockConditionsKnocked = _G.CamlockConditionsKnocked or false
_G.CamlockConditionsSelfKnocked = _G.CamlockConditionsSelfKnocked or false

_G.ZoomRateEnabled = false
_G.ZoomOnlyWhenCamlocked = (_G.ZoomOnlyWhenCamlocked == nil) and true or _G.ZoomOnlyWhenCamlocked
_G.ZoomSpeed = _G.ZoomSpeed or 8
_G.ZoomMin = _G.ZoomMin or 5
_G.ZoomMax = _G.ZoomMax or 25
_G.ZoomStayMin = _G.ZoomStayMin or 0.5
_G.ZoomStayMax = _G.ZoomStayMax or 0.5
_G.ZoomFrequency = _G.ZoomFrequency or 2

-- ESP is deliberately OFF every time the script is executed.
-- It can still be enabled manually from the ESP page.
_G.ESPEnabled = false
_G.ESPBoxes = false
_G.ESPNames = false
_G.ESPHealth = false
_G.ESPHighlight = false

_G.FogEnabled = _G.FogEnabled or false
_G.FogStart = _G.FogStart or 20
_G.FogEnd = _G.FogEnd or 180
_G.FogColorR = _G.FogColorR or 220
_G.FogColorG = _G.FogColorG or 228
_G.FogColorB = _G.FogColorB or 248

_G.HitboxExpEnabled = false
_G.HitboxPart = _G.HitboxPart or "HumanoidRootPart"
_G.HitboxSizeMult = _G.HitboxSizeMult or 2.5
_G.HitboxVisible = (_G.HitboxVisible == nil) and true or _G.HitboxVisible

_G.TriggerbotEnabled = _G.TriggerbotEnabled or false
_G.TriggerbotDelay = _G.TriggerbotDelay or 0.05
_G.TriggerbotTeamCheck = _G.TriggerbotTeamCheck or false
_G.TriggerbotKnockCheck = (_G.TriggerbotKnockCheck == nil) and true or _G.TriggerbotKnockCheck

_G.CamFOVEnabled = false
_G.CamFOV = _G.CamFOV or 70

_G.AvatarEnabled = _G.AvatarEnabled or false
_G.AvatarHeadless = _G.AvatarHeadless or false
_G.AvatarUserInput = _G.AvatarUserInput or ""
_G.AvatarKorblox = _G.AvatarKorblox == true
_G.AvatarScaleValue = tonumber(_G.AvatarScaleValue) or 1
_G.AvatarAccessoryInput = _G.AvatarAccessoryInput or ""
_G.AvatarFaceInput = _G.AvatarFaceInput or ""

-- // Movement settings (disabled by default)
_G.MovementSpeedEnabled = false
_G.MovementSpeed = _G.MovementSpeed or 10000
_G.MovementSpeedToggleKey = _G.MovementSpeedToggleKey or "V"
_G.MovementSpeedKeybindIgnore = nil
_G.HighJumpEnabled = false
_G.HighJumpPower = _G.HighJumpPower or 1000

local aimPart = "Head"
local AllHitPartOptions = {
	-- Put the closest-selection options first so they are immediately visible
	-- in the dropdown, even when the menu is clipped on smaller screens.
	"Closest Part", "Closest Point", "Head", "UpperTorso", "LowerTorso", "HumanoidRootPart",
	"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
	"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
	"LeftFoot", "RightFoot", "LeftHand", "RightHand"
}
local HitboxPartOptions = {"HumanoidRootPart", "Head", "UpperTorso", "LowerTorso"}

-- // Helpers
local function isWhitelisted(plr)
	return plr and _G.Whitelist and _G.Whitelist[plr.UserId] == true
end

local function isKnocked(character)
	if not character then return false end
	local be = character:FindFirstChild("BodyEffects")
	if be and be:FindFirstChild("K.O") then return be["K.O"].Value == true end
	return false
end

local function IsGrabbed(player)
	return player and player.Character and player.Character:FindFirstChild("GRABBING_CONSTRAINT") ~= nil
end

local function getClosestPartToMouse(char)
	local m = UserInputService:GetMouseLocation()
	local nearestPart, nearestDist = nil, math.huge
	local parts = {
		"Head", "UpperTorso", "LowerTorso",
		"LeftUpperArm", "LeftLowerArm", "LeftHand",
		"RightUpperArm", "RightLowerArm", "RightHand",
		"LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
		"RightUpperLeg", "RightLowerLeg", "RightFoot",
		"HumanoidRootPart"
	}
	for _, name in ipairs(parts) do
		local part = char:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			local sp, onScreen = cam:WorldToViewportPoint(part.Position)
			if onScreen then
				local dist = (Vector2.new(sp.X, sp.Y) - Vector2.new(m.X, m.Y)).Magnitude
				if dist < nearestDist then
				nearestDist = dist
				nearestPart = part
			end
			end
		end
	end
	return nearestPart
end

local function getTargetPosition(player, character)
	if not character or isWhitelisted(player) then return nil end
	if _G.KnockCheck and isKnocked(character) then return nil end
	if aimPart == "Closest Point" or aimPart == "Closest Part" then
		local part = getClosestPartToMouse(character)
		return part and part.Position
	else
		local part = character:FindFirstChild(aimPart) or character:FindFirstChild("HumanoidRootPart")
		return part and part.Position
	end
end

local function getClosest()
	local mousePos = Vector2.new(mouse.X, mouse.Y)
	local best, bestDist = nil, _G.FOV_RADIUS
	for _, v in pairs(Players:GetPlayers()) do
		if v == Player or isWhitelisted(v) then continue end
		local char = v.Character
		if not char then continue end
		local targetPos = getTargetPosition(v, char)
		if not targetPos then continue end
		local sp, onScreen = cam:WorldToScreenPoint(targetPos)
		if onScreen then
			local dist = (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude
			if dist < bestDist then
				if _G.WallCheck then
					local ray = Ray.new(cam.CFrame.Position, (targetPos - cam.CFrame.Position).Unit * 500)
					local hit = workspace:FindPartOnRayWithIgnoreList(ray, {Player.Character, cam})
					if hit and hit:IsDescendantOf(char) then
						bestDist = dist
						best = targetPos
					end
				else
					bestDist = dist
					best = targetPos
				end
			end
		end
	end
	return best
end

-- // Pure-UI Artwork Builders
local function paintCheckeredBg(parent, cols, rows, cornerRadiusPx)
	local grid = Instance.new("Frame")
	grid.Name = "CheckeredBg"
	grid.Size = UDim2.new(1, 0, 1, 0)
	grid.BackgroundColor3 = SKY.GridLight
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ClipsDescendants = true
	grid.ZIndex = 1
	grid.Parent = parent
	Instance.new("UICorner", grid).CornerRadius = UDim.new(0, cornerRadiusPx or 56)

	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.new(1 / cols, 0, 1 / rows, 0)
	layout.CellPadding = UDim2.new(0, 0, 0, 0)
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid

	for r = 1, rows do
		for c = 1, cols do
			local sq = Instance.new("Frame")
			sq.BackgroundColor3 = ((r + c) % 2 == 0) and SKY.GridLight or SKY.GridDark
			sq.BackgroundTransparency = 0.45
			sq.BorderSizePixel = 0
			sq.ZIndex = 1
			sq.Parent = grid
		end
	end
end

local function makeStripedDivider(parent, posY, height)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, height or 10)
	bar.Position = UDim2.new(0, 0, 0, posY)
	bar.BackgroundColor3 = SKY.RowTint
	bar.BorderSizePixel = 1
	bar.BorderColor3 = SKY.BorderBlue
	bar.ClipsDescendants = true
	bar.ZIndex = 6
	bar.Parent = parent

	for i = -4, 48 do
		local stripe = Instance.new("Frame")
		stripe.Size = UDim2.new(0, 5, 2.2, 0)
		stripe.Position = UDim2.new(0, i * 12, -0.5, 0)
		stripe.Rotation = 32
		stripe.BackgroundColor3 = SKY.StripeBlue
		stripe.BackgroundTransparency = 0.35
		stripe.BorderSizePixel = 0
		stripe.ZIndex = 7
		stripe.Parent = bar
	end
end

local function drawFramedPortrait(parent, pos, size, variant)
	local assetId = variant == 1 and "2727424867" or "2727426620"


	local outer = Instance.new("Frame")
	outer.Name = variant == 1 and "LeftSwanPortraitFrame" or "RightSwanPortraitFrame"
	outer.Size = size
	outer.Position = pos
	outer.BackgroundColor3 = SKY.White
	outer.BorderSizePixel = 2
	outer.BorderColor3 = SKY.BorderBlue
	outer.ZIndex = 6
	outer.Parent = parent
	Instance.new("UICorner", outer).CornerRadius = UDim.new(0, 16)

	local art = Instance.new("Frame")
	art.Size = UDim2.new(1, -10, 1, -10)
	art.Position = UDim2.new(0, 5, 0, 5)
	art.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	art.BorderSizePixel = 1
	art.BorderColor3 = SKY.BorderBlue
	art.ClipsDescendants = true
	art.ZIndex = 7
	art.Parent = outer
	Instance.new("UICorner", art).CornerRadius = UDim.new(0, 12)

	local portraitImage = Instance.new("ImageLabel")
	portraitImage.Name = variant == 1 and "LeftSwanPortrait" or "RightSwanPortrait"
	portraitImage.Size = UDim2.new(1, 0, 1, 0)
	portraitImage.Position = UDim2.new(0, 0, 0, 0)
	portraitImage.BackgroundTransparency = 1
	portraitImage.BorderSizePixel = 0
	portraitImage.Image = "rbxassetid://" .. assetId
	portraitImage.ScaleType = Enum.ScaleType.Crop
	portraitImage.ZIndex = 8
	portraitImage.Parent = art
	Instance.new("UICorner", portraitImage).CornerRadius = UDim.new(0, 12)


	return outer
end

local function buildExtractingWaveFrame(parent, pos, size)
	local box = Instance.new("Frame")
	box.Name = "SwanMovingWaveFrame"
	box.Size = size
	box.Position = pos
	box.BackgroundColor3 = SKY.RowTint
	box.BorderSizePixel = 1
	box.BorderColor3 = SKY.BorderBlue
	box.ClipsDescendants = true
	box.ZIndex = 7
	box.Parent = parent
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)

	local waveArea = Instance.new("Frame")
	waveArea.Name = "WaveArea"
	waveArea.Size = UDim2.new(1, -16, 0, 48)
	waveArea.Position = UDim2.new(0, 8, 0, 6)
	waveArea.BackgroundColor3 = SKY.White
	waveArea.BorderSizePixel = 1
	waveArea.BorderColor3 = SKY.BorderBlue
	waveArea.ZIndex = 8
	waveArea.Parent = box
	Instance.new("UICorner", waveArea).CornerRadius = UDim.new(0, 10)

	local steps = 28
	local dots = {}
	for i = 0, steps - 1 do
		local seg = Instance.new("Frame")
		seg.Size = UDim2.new(1 / steps, -2, 0, 5)
		seg.Position = UDim2.new(i / steps, 1, 0.5, -2)
		seg.BackgroundColor3 = (i % 4 == 0) and SKY.BorderBlue or SKY.AccentPink
		seg.BorderSizePixel = 0
		seg.ZIndex = 9
		seg.Parent = waveArea
		table.insert(dots, seg)
	end

	local statusText = Instance.new("TextLabel")
	statusText.Name = "SwanSyncStatus"
	statusText.Size = UDim2.new(1, -16, 0, 16)
	statusText.Position = UDim2.new(0, 8, 1, -20)
	statusText.BackgroundTransparency = 1
	statusText.Text = "SYNCHRONIZING SWAN SIGNAL . . ."
	statusText.TextColor3 = SKY.Ink
	statusText.Font = monoFont
	statusText.TextSize = 10
	statusText.TextXAlignment = Enum.TextXAlignment.Left
	statusText.ZIndex = 9
	statusText.Parent = box

	local phase = 0
	trackConn(RunService.RenderStepped:Connect(function(dt)
		if not box.Parent then return end
		phase += dt * 4.2
		for idx, seg in ipairs(dots) do
			local normX = (idx - 1) / math.max(steps - 1, 1)
			local yVal = math.sin((normX * math.pi * 3.5) - phase)
			local normY = 0.5 - (yVal * 0.34)
			seg.Position = UDim2.new(normX, 1, normY, -1)
		end
	end))
	return box
end-- // Main ScreenGui & FOV Circle
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SkyAnimeCardUI"
screenGui.Parent = PlayerGui
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true

local fovCircle = Instance.new("Frame")
fovCircle.Name = "FOVCircle"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.Visible = false
fovCircle.ZIndex = 1
fovCircle.Parent = screenGui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
local fovAspect = Instance.new("UIAspectRatioConstraint")
fovAspect.AspectRatio = 1
fovAspect.Parent = fovCircle
local fovStroke = Instance.new("UIStroke")
fovStroke.Color = SKY.AccentPink
fovStroke.Thickness = 2
fovStroke.Transparency = 0.25
fovStroke.Parent = fovCircle

-- // Main Swan-themed Container
local catRoot = Instance.new("Frame")
catRoot.Name = "SwanShapeContainer"
catRoot.Size = UDim2.new(0, 700, 0, 480)
catRoot.AnchorPoint = Vector2.new(0.5, 0.5)
catRoot.Position = UDim2.new(0.5, 0, 0.5, 0)
catRoot.BackgroundTransparency = 1
catRoot.ZIndex = 2
catRoot.Parent = screenGui

local rootScale = Instance.new("UIScale")
rootScale.Scale = 1
rootScale.Parent = catRoot

local userResizeScale = 1
local fitScale = 1

local function updateResponsiveScale()
    -- Keep the full window inside the visible screen, while preserving
    -- the user's manual resize setting whenever the viewport allows it.
    local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local widthScale = (viewport.X * 0.92) / 700
    local heightScale = (viewport.Y * 0.88) / 480
    fitScale = math.max(0.2, math.min(widthScale, heightScale))
    local defaultScale = math.min(fitScale, 1.0)
    rootScale.Scale = math.min(defaultScale * userResizeScale, fitScale)
end
updateResponsiveScale()
if Workspace.CurrentCamera then
    trackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale))
end
trackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.defer(updateResponsiveScale)
    local currentCamera = Workspace.CurrentCamera
    if currentCamera then
        trackConn(currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale))
    end
end))

-- // Clean swan header: portrait frames removed; animated wave restored.

-- // Pearl-finish main window
local cardContainer = Instance.new("Frame")
cardContainer.Name = "SwanBody"
cardContainer.Size = UDim2.new(1, -24, 1, -26)
cardContainer.Position = UDim2.new(0, 12, 0, 14)
cardContainer.BackgroundColor3 = SKY.GridLight
cardContainer.BorderSizePixel = 3
cardContainer.BorderColor3 = SKY.White
cardContainer.ClipsDescendants = true
cardContainer.ZIndex = 4
cardContainer.Parent = catRoot
Instance.new("UICorner", cardContainer).CornerRadius = UDim.new(0, 26)

paintCheckeredBg(cardContainer, 24, 18, 56)

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = SKY.BorderBlue
cardStroke.Thickness = 2
cardStroke.Parent = cardContainer

-- // Top Header Bar: centered swan banner with animated wave
local topHeader = Instance.new("Frame")
topHeader.Name = "TopHeader"
topHeader.Size = UDim2.new(1, -56, 0, 96)
topHeader.Position = UDim2.new(0, 28, 0, 14)
topHeader.BackgroundColor3 = SKY.SoftCream
topHeader.BackgroundTransparency = 0.15
topHeader.BorderSizePixel = 2
topHeader.BorderColor3 = SKY.White
topHeader.ZIndex = 5
topHeader.Parent = cardContainer
Instance.new("UICorner", topHeader).CornerRadius = UDim.new(0, 26)

local headerBanner = Instance.new("Frame")
headerBanner.Name = "HeaderBanner"
headerBanner.Size = UDim2.new(1, -192, 0, 76)
headerBanner.Position = UDim2.new(0, 96, 0.5, -38)
headerBanner.BackgroundColor3 = SKY.White
headerBanner.BorderSizePixel = 1
headerBanner.BorderColor3 = SKY.BorderBlue
headerBanner.ZIndex = 6
headerBanner.Parent = topHeader
Instance.new("UICorner", headerBanner).CornerRadius = UDim.new(0, 16)

local headerMainTitle = Instance.new("TextLabel")
headerMainTitle.Size = UDim2.new(1, -20, 0, 28)
headerMainTitle.Position = UDim2.new(0, 10, 0, 6)
headerMainTitle.BackgroundTransparency = 1
headerMainTitle.Text = "aespa // SWAN SIGNAL"
headerMainTitle.TextColor3 = SKY.Ink
headerMainTitle.Font = monoFont
headerMainTitle.TextSize = 14
headerMainTitle.TextXAlignment = Enum.TextXAlignment.Left
headerMainTitle.ZIndex = 7
headerMainTitle.Parent = headerBanner

local headerInfoLabel = Instance.new("TextLabel")
headerInfoLabel.Name = "HeaderInfoLabel"
headerInfoLabel.Size = UDim2.new(1, -20, 0, 32)
headerInfoLabel.Position = UDim2.new(0, 10, 0, 36)
headerInfoLabel.BackgroundColor3 = SKY.RowTint
headerInfoLabel.BorderSizePixel = 1
headerInfoLabel.BorderColor3 = SKY.BorderBlue
headerInfoLabel.Text = "  SWAN ERA  |  PEARL WHITE"
headerInfoLabel.TextColor3 = SKY.Ink
headerInfoLabel.Font = monoFont
headerInfoLabel.TextSize = 11
headerInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
headerInfoLabel.ZIndex = 7
headerInfoLabel.Parent = headerBanner
Instance.new("UICorner", headerInfoLabel).CornerRadius = UDim.new(0, 10)

-- // Body Split
local bodySplit = Instance.new("Frame")
bodySplit.Name = "BodySplit"
bodySplit.Size = UDim2.new(1, -56, 1, -138)
bodySplit.Position = UDim2.new(0, 28, 0, 118)
bodySplit.BackgroundTransparency = 1
bodySplit.ZIndex = 5
bodySplit.Parent = cardContainer

local leftSide = Instance.new("Frame")
leftSide.Size = UDim2.new(0, 138, 1, 0)
leftSide.BackgroundTransparency = 1
leftSide.ZIndex = 6
leftSide.Parent = bodySplit

local leftNote = Instance.new("TextLabel")
leftNote.Size = UDim2.new(1, -4, 0, 74)
leftNote.Position = UDim2.new(0, 2, 0, 0)
leftNote.BackgroundColor3 = SKY.White
leftNote.BackgroundTransparency = 0.25
leftNote.BorderSizePixel = 1
leftNote.BorderColor3 = SKY.BorderBlue
leftNote.Text = "  SWAN SIGNAL\n  aespa inspired interface\n  Pearl • swan gold • ivory"
leftNote.TextColor3 = SKY.Ink
leftNote.Font = uiFont
leftNote.TextSize = 14
leftNote.TextXAlignment = Enum.TextXAlignment.Left
leftNote.ZIndex = 7
leftNote.Parent = leftSide
Instance.new("UICorner", leftNote).CornerRadius = UDim.new(0, 14)

local sideNavScroll = Instance.new("ScrollingFrame")
sideNavScroll.Size = UDim2.new(1, -4, 1, -82)
sideNavScroll.Position = UDim2.new(0, 2, 0, 80)
sideNavScroll.BackgroundColor3 = SKY.White
sideNavScroll.BorderSizePixel = 1
sideNavScroll.BorderColor3 = SKY.BorderBlue
sideNavScroll.ScrollBarThickness = 3
sideNavScroll.ScrollBarImageColor3 = SKY.BorderBlue
sideNavScroll.CanvasSize = UDim2.new(0, 0, 0, 350)
sideNavScroll.ZIndex = 7
sideNavScroll.Parent = leftSide
Instance.new("UICorner", sideNavScroll).CornerRadius = UDim.new(0, 16)

local sideNavLayout = Instance.new("UIListLayout")
sideNavLayout.Padding = UDim.new(0, 4)
sideNavLayout.SortOrder = Enum.SortOrder.LayoutOrder
sideNavLayout.Parent = sideNavScroll

local sideNavPad = Instance.new("UIPadding")
sideNavPad.PaddingTop = UDim.new(0, 4)
sideNavPad.PaddingBottom = UDim.new(0, 4)
sideNavPad.Parent = sideNavScroll

local centerCard = Instance.new("Frame")
centerCard.Size = UDim2.new(1, -326, 1, 0)
centerCard.Position = UDim2.new(0, 146, 0, 0)
centerCard.BackgroundColor3 = SKY.White
centerCard.BorderSizePixel = 2
centerCard.BorderColor3 = SKY.BorderBlue
centerCard.ZIndex = 6
centerCard.Parent = bodySplit
Instance.new("UICorner", centerCard).CornerRadius = UDim.new(0, 20)

local centerTitle = Instance.new("TextLabel")
centerTitle.Size = UDim2.new(1, -16, 0, 22)
centerTitle.Position = UDim2.new(0, 8, 0, 6)
centerTitle.BackgroundTransparency = 1
centerTitle.Text = "SWAN // SILENT AIM"
centerTitle.TextColor3 = SKY.Ink
centerTitle.Font = monoFont
centerTitle.TextSize = 12
centerTitle.TextXAlignment = Enum.TextXAlignment.Left
centerTitle.ZIndex = 7
centerTitle.Parent = centerCard

makeStripedDivider(centerCard, 34, 10)

local pageArea = Instance.new("Frame")
pageArea.Size = UDim2.new(1, -16, 1, -54)
pageArea.Position = UDim2.new(0, 8, 0, 48)
pageArea.BackgroundTransparency = 1
pageArea.ZIndex = 7
pageArea.Parent = centerCard

local rightCol = Instance.new("Frame")
rightCol.Size = UDim2.new(0, 172, 1, 0)
rightCol.Position = UDim2.new(1, -172, 0, 0)
rightCol.BackgroundColor3 = SKY.White
rightCol.BorderSizePixel = 2
rightCol.BorderColor3 = SKY.BorderBlue
rightCol.ZIndex = 6
rightCol.Parent = bodySplit
Instance.new("UICorner", rightCol).CornerRadius = UDim.new(0, 20)

local updatesHeader = Instance.new("TextLabel")
updatesHeader.Size = UDim2.new(1, -12, 0, 24)
updatesHeader.Position = UDim2.new(0, 6, 0, 6)
updatesHeader.BackgroundTransparency = 1
updatesHeader.Text = "SWAN LOG"
updatesHeader.TextColor3 = SKY.BorderBlue
updatesHeader.Font = uiFont
updatesHeader.TextSize = 20
updatesHeader.TextXAlignment = Enum.TextXAlignment.Left
updatesHeader.ZIndex = 7
updatesHeader.Parent = rightCol

local updatesList = Instance.new("TextLabel")
updatesList.Size = UDim2.new(1, -12, 0, 82)
updatesList.Position = UDim2.new(0, 6, 0, 30)
updatesList.BackgroundColor3 = SKY.RowTint
updatesList.BorderSizePixel = 1
updatesList.BorderColor3 = SKY.BorderBlue
updatesList.Text = " - aespa SWAN palette\n - Pearl-white surfaces\n - Soft swan-gold accents\n - Original controls preserved"
updatesList.TextColor3 = SKY.Ink
updatesList.Font = uiFont
updatesList.TextSize = 13
updatesList.TextXAlignment = Enum.TextXAlignment.Left
updatesList.TextYAlignment = Enum.TextYAlignment.Top
updatesList.ZIndex = 7
updatesList.Parent = rightCol
Instance.new("UICorner", updatesList).CornerRadius = UDim.new(0, 14)

makeStripedDivider(rightCol, 118, 8)

local liveStatusBox = Instance.new("TextLabel")
liveStatusBox.Name = "LiveStatusBox"
liveStatusBox.Size = UDim2.new(1, -12, 0, 162)
liveStatusBox.Position = UDim2.new(0, 6, 0, 132)
liveStatusBox.BackgroundColor3 = SKY.RowTint
liveStatusBox.BorderSizePixel = 1
liveStatusBox.BorderColor3 = SKY.BorderBlue
liveStatusBox.Text = "SWAN STATUS"
liveStatusBox.TextColor3 = SKY.Ink
liveStatusBox.Font = uiFont
liveStatusBox.TextSize = 13
liveStatusBox.TextWrapped = true
liveStatusBox.TextXAlignment = Enum.TextXAlignment.Left
liveStatusBox.TextYAlignment = Enum.TextYAlignment.Top
liveStatusBox.ZIndex = 7
liveStatusBox.Parent = rightCol
Instance.new("UICorner", liveStatusBox).CornerRadius = UDim.new(0, 14)

-- Restore the moving wave across the header; no side portrait frames.
buildExtractingWaveFrame(topHeader, UDim2.new(0, 8, 0.5, -38), UDim2.new(1, -16, 0, 76))

-- // Control Builders
local function createPillToggle(parent, nameText, posY, initialState, callback)
	local state = initialState and true or false
	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Name = nameText
	toggleBtn.Size = UDim2.new(1, -8, 0, 32)
	toggleBtn.Position = UDim2.new(0, 4, 0, posY)
	toggleBtn.BackgroundColor3 = state and SKY.RowTint or SKY.White
	toggleBtn.BorderSizePixel = 1
	toggleBtn.BorderColor3 = SKY.BorderBlue
	toggleBtn.Text = "  " .. nameText .. ": " .. (state and "ON" or "OFF")
	toggleBtn.TextColor3 = SKY.Ink
	toggleBtn.Font = uiFont
	toggleBtn.TextSize = 15
	toggleBtn.TextXAlignment = Enum.TextXAlignment.Left
	toggleBtn.AutoButtonColor = false
	toggleBtn.ZIndex = 8
	toggleBtn.Parent = parent
	Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 14)

	local track = Instance.new("Frame")
	track.Size = UDim2.new(0, 34, 0, 18)
	track.Position = UDim2.new(1, -40, 0.5, -9)
	track.BackgroundColor3 = state and SKY.AccentPink or SKY.GridLight
	track.BorderSizePixel = 0
	track.ZIndex = 9
	track.Parent = toggleBtn
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = UDim2.new(state and 1 or 0, state and -16 or 2, 0.5, -7)
	knob.BackgroundColor3 = SKY.White
	knob.BorderSizePixel = 0
	knob.ZIndex = 10
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	toggleBtn.MouseButton1Click:Connect(function()
		state = not state
		local info = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		toggleBtn.Text = "  " .. nameText .. ": " .. (state and "ON" or "OFF")
		TweenService:Create(toggleBtn, info, {BackgroundColor3 = state and SKY.RowTint or SKY.White}):Play()
		TweenService:Create(track, info, {BackgroundColor3 = state and SKY.AccentPink or SKY.GridLight}):Play()
		TweenService:Create(knob, info, {Position = UDim2.new(state and 1 or 0, state and -16 or 2, 0.5, -7)}):Play()
		callback(state)
	end)
end

local function createSliderDial(parent, nameText, posY, minVal, maxVal, defaultVal, callback, isFloat)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -8, 0, 40)
	frame.Position = UDim2.new(0, 4, 0, posY)
	frame.BackgroundColor3 = SKY.White
	frame.BorderSizePixel = 1
	frame.BorderColor3 = SKY.BorderBlue
	frame.ZIndex = 8
	frame.Parent = parent
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -16, 0, 18)
	label.Position = UDim2.new(0, 8, 0, 2)
	label.BackgroundTransparency = 1
	label.Text = nameText .. ": " .. (isFloat and string.format("%.3f", defaultVal) or tostring(defaultVal))
	label.TextColor3 = SKY.Ink
	label.Font = uiFont
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 9
	label.Parent = frame

	local track = Instance.new("TextButton")
	track.Size = UDim2.new(1, -16, 0, 10)
	track.Position = UDim2.new(0, 8, 0, 22)
	track.BackgroundColor3 = Color3.fromRGB(246, 241, 231)
	track.BorderSizePixel = 0
	track.Text = ""
	track.AutoButtonColor = false
	track.ZIndex = 9
	track.Parent = frame
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local trackStroke = Instance.new("UIStroke")
	trackStroke.Color = Color3.fromRGB(220, 218, 204)
	trackStroke.Thickness = 1
	trackStroke.Parent = track

	local pct = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(pct, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(244, 157, 202)
	fill.BorderSizePixel = 0
	fill.ZIndex = 10
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	local sliderRainbow = Instance.new("UIGradient")
	sliderRainbow.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(174, 225, 112)),
		ColorSequenceKeypoint.new(0.18, Color3.fromRGB(238, 232, 139)),
		ColorSequenceKeypoint.new(0.38, Color3.fromRGB(244, 157, 202)),
		ColorSequenceKeypoint.new(0.58, Color3.fromRGB(166, 205, 245)),
		ColorSequenceKeypoint.new(0.78, Color3.fromRGB(181, 232, 150)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(174, 225, 112))
	})
	sliderRainbow.Rotation = 0
	sliderRainbow.Parent = fill

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = UDim2.new(pct, -7, 0.5, -7)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 248)
	knob.BorderSizePixel = 0
	knob.ZIndex = 11
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	local knobStroke = Instance.new("UIStroke")
	knobStroke.Color = Color3.fromRGB(190, 190, 170)
	knobStroke.Thickness = 1.2
	knobStroke.Parent = knob

	local dragging = false
	local function applyPos(inp)
		local rel = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local val = minVal + (maxVal - minVal) * rel
		val = isFloat and tonumber(string.format("%.3f", val)) or math.floor(val)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, -7, 0.5, -7)
		label.Text = nameText .. ": " .. (isFloat and string.format("%.3f", val) or tostring(val))
		callback(val)
	end

	track.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			applyPos(inp)
		end
	end)
	trackConn(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			applyPos(inp)
		end
	end))
	trackConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

local function createDropdown(parent, nameText, posY, options, currentVal, callback)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -8, 0, 32)
	frame.Position = UDim2.new(0, 4, 0, posY)
	frame.BackgroundColor3 = SKY.White
	frame.BorderSizePixel = 1
	frame.BorderColor3 = SKY.BorderBlue
	frame.ZIndex = 12
	frame.Parent = parent
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0, 96, 0, 20)
	label.Position = UDim2.new(0, 8, 0.5, -10)
	label.BackgroundTransparency = 1
	label.Text = nameText
	label.TextColor3 = SKY.Ink
	label.Font = uiFont
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 13
	label.Parent = frame

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -112, 0, 24)
	btn.Position = UDim2.new(0, 106, 0.5, -12)
	btn.BackgroundColor3 = SKY.RowTint
	btn.BorderSizePixel = 1
	btn.BorderColor3 = SKY.BorderBlue
	btn.Text = tostring(currentVal)
	btn.TextColor3 = SKY.Ink
	btn.Font = uiFont
	btn.TextSize = 13
	btn.AutoButtonColor = false
	btn.ZIndex = 13
	btn.Parent = frame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	local menu = Instance.new("ScrollingFrame")
	menu.Size = UDim2.new(1, -112, 0, math.min(#options * 22, 110))
	menu.Position = UDim2.new(0, 106, 0, 30)
	menu.BackgroundColor3 = SKY.White
	menu.BorderSizePixel = 1
	menu.BorderColor3 = SKY.AccentPink
	menu.ScrollBarThickness = 3
	menu.CanvasSize = UDim2.new(0, 0, 0, #options * 22)
	menu.Visible = false
	menu.ZIndex = 35
	menu.Parent = frame
	Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 10)

	local mLayout = Instance.new("UIListLayout")
	mLayout.SortOrder = Enum.SortOrder.LayoutOrder
	mLayout.Parent = menu

	btn.MouseButton1Click:Connect(function()
		local opening = not menu.Visible
		if opening then
			local menuHeight = menu.Size.Y.Offset
			local pageBottom = parent.AbsolutePosition.Y + parent.AbsoluteSize.Y
			local rowTop = frame.AbsolutePosition.Y
			local rowBottom = rowTop + frame.AbsoluteSize.Y
			local spaceBelow = pageBottom - rowBottom
			local spaceAbove = rowTop - parent.AbsolutePosition.Y
			if spaceBelow < menuHeight and spaceAbove >= menuHeight then
				menu.Position = UDim2.new(0, 106, 0, -menuHeight)
			else
				menu.Position = UDim2.new(0, 106, 0, 30)
			end
		end
		menu.Visible = opening
	end)

	for _, opt in ipairs(options) do
		local ob = Instance.new("TextButton")
		ob.Size = UDim2.new(1, 0, 0, 22)
		ob.BackgroundColor3 = SKY.White
		ob.BorderSizePixel = 0
		ob.Text = tostring(opt)
		ob.TextColor3 = SKY.Ink
		ob.Font = uiFont
		ob.TextSize = 12
		ob.AutoButtonColor = false
		ob.ZIndex = 36
		ob.Parent = menu
		ob.MouseButton1Click:Connect(function()
			btn.Text = tostring(opt)
			menu.Visible = false
			callback(opt)
		end)
	end
end

local function createKeybind(parent, nameText, posY, currentKey, callback)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -8, 0, 32)
	frame.Position = UDim2.new(0, 4, 0, posY)
	frame.BackgroundColor3 = SKY.White
	frame.BorderSizePixel = 1
	frame.BorderColor3 = SKY.BorderBlue
	frame.ZIndex = 8
	frame.Parent = parent
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0, 96, 0, 20)
	label.Position = UDim2.new(0, 8, 0.5, -10)
	label.BackgroundTransparency = 1
	label.Text = nameText
	label.TextColor3 = SKY.Ink
	label.Font = uiFont
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 9
	label.Parent = frame

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -112, 0, 24)
	btn.Position = UDim2.new(0, 106, 0.5, -12)
	btn.BackgroundColor3 = SKY.RowTint
	btn.BorderSizePixel = 1
	btn.BorderColor3 = SKY.BorderBlue
	btn.Text = "[" .. tostring(currentKey) .. "]"
	btn.TextColor3 = SKY.Ink
	btn.Font = uiFont
	btn.TextSize = 13
	btn.AutoButtonColor = false
	btn.ZIndex = 9
	btn.Parent = frame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	local listening = false
	btn.MouseButton1Click:Connect(function()
		listening = true
		_G.MovementSpeedKeybindPicking = true
		btn.Text = "PRESS A KEY..."
	end)
	trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
		-- Capture the selected key even if Roblox marks the UI input as processed.
		if listening and inp.UserInputType == Enum.UserInputType.Keyboard then
			local selectedKey = inp.KeyCode.Name
			listening = false
			_G.MovementSpeedKeybindIgnore = selectedKey
			_G.MovementSpeedKeybindPicking = false
			btn.Text = "[" .. selectedKey .. "]"
			callback(selectedKey)
			-- Clear the one-event guard after all InputBegan listeners have run.
			task.defer(function()
				if _G.MovementSpeedKeybindIgnore == selectedKey then
					_G.MovementSpeedKeybindIgnore = nil
				end
			end)
		end
	end))
end

local function makeScrollPage(name, canvasH)
	local sf = Instance.new("ScrollingFrame")
	sf.Name = name
	sf.Size = UDim2.new(1, 0, 1, 0)
	sf.BackgroundTransparency = 1
	sf.BorderSizePixel = 0
	sf.ScrollBarThickness = 4
	sf.ScrollBarImageColor3 = SKY.AccentPink
	sf.CanvasSize = UDim2.new(0, 0, 0, canvasH or 420)
	sf.Visible = false
	sf.ZIndex = 7
	sf.Parent = pageArea
	return sf
end

-- // Pages
local pageSilent = makeScrollPage("PageSilent", 360)
local pageCam = makeScrollPage("PageCam", 1040)
local pageZoom = makeScrollPage("PageZoom", 360)
local pageESP = makeScrollPage("PageESP", 230)
local pageWL = makeScrollPage("PageWL", 420)
local pageFog = makeScrollPage("PageFog", 310)
local pageHB = makeScrollPage("PageHB", 200)
local pageTrig = makeScrollPage("PageTrig", 190)
local pageVis = makeScrollPage("PageVis", 160)
local pageAvatar = makeScrollPage("PageAvatar", 240)
local pageMovement = makeScrollPage("PageMovement", 220)

local pagesByKey = {
	Silent = {Page = pageSilent, Header = "SWAN // SILENT AIM"},
	Cam = {Page = pageCam, Header = "SWAN // CAMLOCK"},
	Zoom = {Page = pageZoom, Header = "SWAN // ZOOMRATE"},
	ESP = {Page = pageESP, Header = "SWAN // ESP"},
	WL = {Page = pageWL, Header = "SWAN // WHITELIST"},
	Fog = {Page = pageFog, Header = "SWAN // FOG"},
	HB = {Page = pageHB, Header = "SWAN // HITBOX"},
	Trig = {Page = pageTrig, Header = "SWAN // TRIGGERBOT"},
	Vis = {Page = pageVis, Header = "SWAN // VISUALS"},
	Avatar = {Page = pageAvatar, Header = "SWAN // AVATAR"},
	Movement = {Page = pageMovement, Header = "SWAN // MOVEMENT"},
}

local sideButtonsByKey = {}

local function switchPage(key)
	local entry = pagesByKey[key]
	if not entry then return end
	for k, item in pairs(pagesByKey) do
		item.Page.Visible = false
		local sb = sideButtonsByKey[k]
		if sb then
			sb.BackgroundColor3 = (k == key) and SKY.RowTint or SKY.White
			sb.BorderColor3 = (k == key) and SKY.AccentPink or SKY.BorderBlue
		end
	end
	entry.Page.Visible = true
	centerTitle.Text = entry.Header
end

local sidebarDefs = {
	{Label = "SILENT AIM", Key = "Silent"},
	{Label = "CAMLOCK", Key = "Cam"},
	{Label = "ZOOMRATE", Key = "Zoom"},
	{Label = "ESP", Key = "ESP"},
	{Label = "WHITELIST", Key = "WL"},
	{Label = "FOG", Key = "Fog"},
	{Label = "HITBOX", Key = "HB"},
	{Label = "TRIGGERBOT", Key = "Trig"},
	{Label = "VISUALS", Key = "Vis"},
	{Label = "AVATAR", Key = "Avatar"},
	{Label = "MOVEMENT", Key = "Movement"},
}

for i, def in ipairs(sidebarDefs) do
	local sb = Instance.new("TextButton")
	sb.Size = UDim2.new(1, -8, 0, 26)
	sb.LayoutOrder = i
	sb.BackgroundColor3 = SKY.White
	sb.BorderSizePixel = 1
	sb.BorderColor3 = SKY.BorderBlue
	sb.Text = "  " .. def.Label
	sb.TextColor3 = SKY.Ink
	sb.Font = monoFont
	sb.TextSize = 11
	sb.TextXAlignment = Enum.TextXAlignment.Left
	sb.AutoButtonColor = false
	sb.ZIndex = 7
	sb.Parent = sideNavScroll
	Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 10)
	sideButtonsByKey[def.Key] = sb
	sb.MouseButton1Click:Connect(function() switchPage(def.Key) end)
end

-- // Silent Aim (Includes "Closest Part")
createPillToggle(pageSilent, "Silent Aim", 4, _G.SilentAimEnabled, function(v) _G.SilentAimEnabled = v end)
createPillToggle(pageSilent, "Show FOV", 42, _G.ShowFOV, function(v) _G.ShowFOV = v end)
createPillToggle(pageSilent, "Revolver Bypass", 80, _G.RevolverBypass, function(v) _G.RevolverBypass = v end)
createPillToggle(pageSilent, "Wall Check", 118, _G.WallCheck, function(v) _G.WallCheck = v end)
createPillToggle(pageSilent, "Knock Check", 156, _G.KnockCheck, function(v) _G.KnockCheck = v end)
createSliderDial(pageSilent, "FOV Radius", 194, 10, 1000, _G.FOV_RADIUS, function(v) _G.FOV_RADIUS = v end)
createSliderDial(pageSilent, "Bullet Spread", 240, 0, 100, _G.BulletSpreadAmount, function(v) _G.BulletSpreadAmount = v end)
createDropdown(pageSilent, "Hit Part", 286, AllHitPartOptions, aimPart, function(v) aimPart = v end)

-- // Camlock
local DisableCamlock
createPillToggle(pageCam, "Camlock", 4, _G.CamlockEnabled, function(v)
    _G.CamlockEnabled = v
    if not v and DisableCamlock then
        DisableCamlock()
    end
end)
createPillToggle(pageCam, "Auto Toggle", 42, _G.CamlockAutoToggle, function(v) _G.CamlockAutoToggle = v end)
createPillToggle(pageCam, "Use RMB", 80, _G.CamlockUseRMB, function(v) _G.CamlockUseRMB = v end)
createKeybind(pageCam, "Toggle Key", 118, _G.CamlockToggleKey, function(k) _G.CamlockToggleKey = k end)
createDropdown(pageCam, "Mode", 156, {"Hold", "Toggle"}, _G.CamlockMode, function(v)
	_G.CamlockMode = v
	if DisableCamlock then
		DisableCamlock()
	end
end)
createDropdown(pageCam, "Hit Part", 194, AllHitPartOptions, _G.CamlockHitPart, function(v) _G.CamlockHitPart = v end)
createDropdown(pageCam, "CP Mode", 232, {"Default", "Basic"}, _G.CamlockClosestPointMode, function(v) _G.CamlockClosestPointMode = v end)
createSliderDial(pageCam, "CP Scale", 270, 0, 1, _G.CamlockClosestPointScale, function(v) _G.CamlockClosestPointScale = v end, true)
createSliderDial(pageCam, "FOV Radius", 316, 0, 1000, _G.CamlockFOVRadius, function(v) _G.CamlockFOVRadius = v end)
createSliderDial(pageCam, "Max Distance", 362, 0, 100000, _G.CamlockMaxDistance, function(v) _G.CamlockMaxDistance = v end)
createDropdown(pageCam, "Easing Style", 408, {"Linear", "Quad", "Sine", "Back", "Elastic", "Bounce"}, _G.CamlockEasingStyle, function(v) _G.CamlockEasingStyle = v end)
createDropdown(pageCam, "Easing Dir", 446, {"In", "Out", "InOut"}, _G.CamlockEasingDirection, function(v) _G.CamlockEasingDirection = v end)
createSliderDial(pageCam, "Smoothness", 484, 0, 1, _G.CamlockSmoothness, function(v) _G.CamlockSmoothness = v end, true)
createPillToggle(pageCam, "Pull Strength", 530, _G.CamlockPullStrengthEnabled, function(v) _G.CamlockPullStrengthEnabled = v end)
createSliderDial(pageCam, "Pull Base", 568, 0.001, 0.2, _G.CamlockPullStrengthBaseValue, function(v) _G.CamlockPullStrengthBaseValue = v end, true)
createSliderDial(pageCam, "Pull Move", 614, 0.001, 0.2, _G.CamlockPullStrengthMoveValue, function(v) _G.CamlockPullStrengthMoveValue = v end, true)
createPillToggle(pageCam, "Prediction", 660, _G.CamlockPredictionEnabled, function(v) _G.CamlockPredictionEnabled = v end)
createSliderDial(pageCam, "Pred X", 698, 0.001, 0.1, _G.CamlockPredictionX, function(v) _G.CamlockPredictionX = v end, true)
createSliderDial(pageCam, "Pred Y", 744, 0.001, 0.1, _G.CamlockPredictionY, function(v) _G.CamlockPredictionY = v end, true)
createSliderDial(pageCam, "Pred Z", 790, 0.001, 0.1, _G.CamlockPredictionZ, function(v) _G.CamlockPredictionZ = v end, true)
createPillToggle(pageCam, "FF Check", 836, _G.CamlockConditionsForceField, function(v) _G.CamlockConditionsForceField = v end)
createPillToggle(pageCam, "Vis Check", 874, _G.CamlockConditionsVisible, function(v) _G.CamlockConditionsVisible = v end)
createPillToggle(pageCam, "Carried Check", 912, _G.CamlockConditionsCarried, function(v) _G.CamlockConditionsCarried = v end)
createPillToggle(pageCam, "Knocked Check", 950, _G.CamlockConditionsKnocked, function(v) _G.CamlockConditionsKnocked = v end)
createPillToggle(pageCam, "Self KO Check", 988, _G.CamlockConditionsSelfKnocked, function(v) _G.CamlockConditionsSelfKnocked = v end)

-- // Zoomrate
createPillToggle(pageZoom, "Zoomrate", 4, _G.ZoomRateEnabled, function(v) _G.ZoomRateEnabled = v end)
createPillToggle(pageZoom, "Only Camlocked", 42, _G.ZoomOnlyWhenCamlocked, function(v) _G.ZoomOnlyWhenCamlocked = v end)
createSliderDial(pageZoom, "Zoom Speed", 80, 1, 30, _G.ZoomSpeed, function(v) _G.ZoomSpeed = v end)
createSliderDial(pageZoom, "Zoom Min", 126, 1, 20, _G.ZoomMin, function(v) _G.ZoomMin = v end)
createSliderDial(pageZoom, "Zoom Max", 172, 5, 50, _G.ZoomMax, function(v) _G.ZoomMax = v end)
createSliderDial(pageZoom, "Stay Min", 218, 0.1, 3, _G.ZoomStayMin, function(v) _G.ZoomStayMin = v end, true)
createSliderDial(pageZoom, "Stay Max", 264, 0.1, 3, _G.ZoomStayMax, function(v) _G.ZoomStayMax = v end, true)
createSliderDial(pageZoom, "Frequency", 310, 0.5, 10, _G.ZoomFrequency, function(v) _G.ZoomFrequency = v end, true)

-- // ESP
createPillToggle(pageESP, "ESP Enabled", 4, _G.ESPEnabled, function(v) _G.ESPEnabled = v end)
createPillToggle(pageESP, "Boxes", 42, _G.ESPBoxes, function(v) _G.ESPBoxes = v end)
createPillToggle(pageESP, "Names & Dist", 80, _G.ESPNames, function(v) _G.ESPNames = v end)
createPillToggle(pageESP, "Health Bar", 118, _G.ESPHealth, function(v) _G.ESPHealth = v end)
createPillToggle(pageESP, "Highlight", 156, _G.ESPHighlight, function(v) _G.ESPHighlight = v end)

-- // Whitelist (Player List Only)
local wlPlayerList = Instance.new("Frame")
wlPlayerList.Size = UDim2.new(1, -8, 0, 80)
wlPlayerList.Position = UDim2.new(0, 4, 0, 4)
wlPlayerList.BackgroundColor3 = SKY.RowTint
wlPlayerList.BorderSizePixel = 1
wlPlayerList.BorderColor3 = SKY.BorderBlue
wlPlayerList.ZIndex = 8
wlPlayerList.Parent = pageWL
Instance.new("UICorner", wlPlayerList).CornerRadius = UDim.new(0, 14)

local wlLayout = Instance.new("UIListLayout")
wlLayout.Padding = UDim.new(0, 4)
wlLayout.SortOrder = Enum.SortOrder.LayoutOrder
wlLayout.Parent = wlPlayerList

local wlPad = Instance.new("UIPadding")
wlPad.PaddingTop = UDim.new(0, 6)
wlPad.PaddingBottom = UDim.new(0, 6)
wlPad.PaddingLeft = UDim.new(0, 6)
wlPad.PaddingRight = UDim.new(0, 6)
wlPad.Parent = wlPlayerList

local function rebuildPlayerWhitelist()
	for _, ch in ipairs(wlPlayerList:GetChildren()) do
		if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
	end
	local count = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player then
			count += 1
			local wlOn = _G.Whitelist[plr.UserId] == true
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, 0, 0, 26)
			row.LayoutOrder = count
			row.BackgroundColor3 = wlOn and SKY.RowTint or SKY.White
			row.BorderSizePixel = 1
			row.BorderColor3 = wlOn and SKY.AccentPink or SKY.BorderBlue
			row.Text = "  " .. plr.Name .. "  [" .. (wlOn and "WHITELISTED" or "OFF") .. "]"
			row.TextColor3 = SKY.Ink
			row.Font = uiFont
			row.TextSize = 14
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.ZIndex = 9
			row.Parent = wlPlayerList
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
			row.MouseButton1Click:Connect(function()
				if _G.Whitelist[plr.UserId] then
					_G.Whitelist[plr.UserId] = nil
				else
					_G.Whitelist[plr.UserId] = true
				end
				rebuildPlayerWhitelist()
			end)
		end
	end
	if count == 0 then
		local empty = Instance.new("TextLabel")
		empty.Size = UDim2.new(1, 0, 0, 26)
		empty.BackgroundTransparency = 1
		empty.Text = "no other players in server"
		empty.TextColor3 = SKY.Muted
		empty.Font = uiFont
		empty.TextSize = 14
		empty.ZIndex = 9
		empty.Parent = wlPlayerList
	end
	local totalH = math.max(40, count * 30 + 14)
	wlPlayerList.Size = UDim2.new(1, -8, 0, totalH)
	pageWL.CanvasSize = UDim2.new(0, 0, 0, totalH + 16)
end

rebuildPlayerWhitelist()
trackConn(Players.PlayerAdded:Connect(rebuildPlayerWhitelist))
trackConn(Players.PlayerRemoving:Connect(rebuildPlayerWhitelist))

-- // Fog
local savedAtmosphere = nil
local initialAtmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if initialAtmosphere then
	savedAtmosphere = {
		Instance = initialAtmosphere,
		Density = initialAtmosphere.Density,
		Color = initialAtmosphere.Color,
		Haze = initialAtmosphere.Haze,
	}
end

local savedFog = {
	Start = Lighting.FogStart,
	End = Lighting.FogEnd,
	Color = Lighting.FogColor,
}

local function applyFog()
	if _G.FogEnabled then
		Lighting.FogStart = _G.FogStart
		Lighting.FogEnd = math.max(_G.FogEnd, _G.FogStart + 4)
		Lighting.FogColor = Color3.fromRGB(_G.FogColorR, _G.FogColorG, _G.FogColorB)
		local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmo then
			atmo.Density = math.clamp(1 - (_G.FogEnd / 500), 0.2, 0.95)
			atmo.Color = Lighting.FogColor
			atmo.Haze = 2.0
		end
	else
		Lighting.FogStart = savedFog.Start
		Lighting.FogEnd = savedFog.End
		Lighting.FogColor = savedFog.Color
		if savedAtmosphere and savedAtmosphere.Instance and savedAtmosphere.Instance.Parent then
			savedAtmosphere.Instance.Density = savedAtmosphere.Density
			savedAtmosphere.Instance.Color = savedAtmosphere.Color
			savedAtmosphere.Instance.Haze = savedAtmosphere.Haze
		end
	end
end

createPillToggle(pageFog, "Fog Enabled", 4, _G.FogEnabled, function(v)
	_G.FogEnabled = v
	applyFog()
end)
createSliderDial(pageFog, "Fog Start", 42, 0, 400, _G.FogStart, function(v)
	_G.FogStart = v
	applyFog()
end)
createSliderDial(pageFog, "Fog End", 88, 10, 900, _G.FogEnd, function(v)
	_G.FogEnd = v
	applyFog()
end)
createSliderDial(pageFog, "Fog Red", 134, 0, 255, _G.FogColorR, function(v)
	_G.FogColorR = v
	applyFog()
end)
createSliderDial(pageFog, "Fog Green", 180, 0, 255, _G.FogColorG, function(v)
	_G.FogColorG = v
	applyFog()
end)
createSliderDial(pageFog, "Fog Blue", 226, 0, 255, _G.FogColorB, function(v)
	_G.FogColorB = v
	applyFog()
end)

-- // Hitbox (Starts OFF on execute; only runs when toggled ON)
local origSizes = {}
local function restoreHitboxes()
	for part, saved in pairs(origSizes) do
		if part and part.Parent then
			pcall(function()
				part.Size = saved.Size
				part.Transparency = saved.Transparency
				part.CanCollide = saved.CanCollide
			end)
		end
	end
	table.clear(origSizes)
end

local function stepHitboxes()
	if not _G.HitboxExpEnabled then
		if next(origSizes) then restoreHitboxes() end
		return
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == Player or isWhitelisted(plr) then continue end
		local char = plr.Character
		local part = char and (char:FindFirstChild(_G.HitboxPart) or char:FindFirstChild("HumanoidRootPart"))
		if part and part:IsA("BasePart") then
			if not origSizes[part] then
				origSizes[part] = {
					Size = part.Size,
					Transparency = part.Transparency,
					CanCollide = part.CanCollide,
				}
			end
			part.Size = origSizes[part].Size * _G.HitboxSizeMult
			part.CanCollide = false
			part.Transparency = _G.HitboxVisible and 0.65 or 1
		end
	end
end

createPillToggle(pageHB, "Hitbox Expander", 4, _G.HitboxExpEnabled, function(v)
	_G.HitboxExpEnabled = v
	if not v then restoreHitboxes() end
end)
createPillToggle(pageHB, "Show Hitbox", 42, _G.HitboxVisible, function(v) _G.HitboxVisible = v end)
createSliderDial(pageHB, "Hitbox Mult", 80, 1, 10, _G.HitboxSizeMult, function(v) _G.HitboxSizeMult = v end, true)
createDropdown(pageHB, "Hitbox Part", 126, HitboxPartOptions, _G.HitboxPart, function(v) _G.HitboxPart = v end)

-- // Triggerbot
createPillToggle(pageTrig, "Triggerbot", 4, _G.TriggerbotEnabled, function(v) _G.TriggerbotEnabled = v end)
createPillToggle(pageTrig, "Knock Check", 42, _G.TriggerbotKnockCheck, function(v) _G.TriggerbotKnockCheck = v end)
createPillToggle(pageTrig, "Team Check", 80, _G.TriggerbotTeamCheck, function(v) _G.TriggerbotTeamCheck = v end)
createSliderDial(pageTrig, "Trigger Delay", 118, 0.01, 0.5, _G.TriggerbotDelay, function(v) _G.TriggerbotDelay = v end, true)

-- // Visuals
local defaultCamFOV = cam.FieldOfView
createPillToggle(pageVis, "Custom Cam FOV", 4, _G.CamFOVEnabled, function(v)
	_G.CamFOVEnabled = v
	if not v then cam.FieldOfView = defaultCamFOV end
end)
createSliderDial(pageVis, "Cam FOV", 42, 40, 120, _G.CamFOV, function(v)
	_G.CamFOV = v
	if _G.CamFOVEnabled then cam.FieldOfView = v end
end)

local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(1, -8, 0, 30)
resetBtn.Position = UDim2.new(0, 4, 0, 88)
resetBtn.BackgroundColor3 = SKY.RowTint
resetBtn.BorderSizePixel = 1
resetBtn.BorderColor3 = SKY.BorderBlue
resetBtn.Text = "RESET CAM FOV & FOG"
resetBtn.TextColor3 = SKY.Ink
resetBtn.Font = monoFont
resetBtn.TextSize = 11
resetBtn.ZIndex = 8
resetBtn.Parent = pageVis
Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 12)
resetBtn.MouseButton1Click:Connect(function()
	_G.CamFOVEnabled = false
	_G.CamFOV = defaultCamFOV
	cam.FieldOfView = defaultCamFOV
	_G.FogEnabled = false
	applyFog()
end)

-- // Avatar / Character system imported from Angelique Vintage Rose
-- CHAR  (adis / celestial character system)
--==================================================
local CH = {}
do
	local headlessActive = _G.AvatarHeadless == true
	local charKorbloxActive = _G.AvatarKorblox == true
	local charScaleValue = tonumber(_G.AvatarScaleValue) or 1
	local charOriginalLegs, charLoadedDescription, charAvatarEnabled, charTargetUserId = {}, nil, _G.AvatarEnabled == true, nil
	local charLegsCharacter = nil

	local function applyCharHeadless(character)
		if not character then return end
		local head = character:FindFirstChild("Head")
		if not head then return end
		head.Transparency = headlessActive and 1 or 0
		local face = head:FindFirstChildWhichIsA("Decal")
		if face then face.Transparency = headlessActive and 1 or 0 end
	end
	local function captureCharLegs(character)
		if not character then return end
		if charLegsCharacter ~= character then charOriginalLegs = {} charLegsCharacter = character end
		if next(charOriginalLegs) then return end
		for _, name in ipairs({"RightLowerLeg", "RightUpperLeg", "RightFoot"}) do
			local part = character:FindFirstChild(name)
			if part and part:IsA("MeshPart") then
				charOriginalLegs[name] = { MeshId = part.MeshId, TextureID = part.TextureID, Transparency = part.Transparency }
			end
		end
	end
	local function applyCharKorblox(character)
		if not character then return end
		captureCharLegs(character)
		local lower = character:FindFirstChild("RightLowerLeg")
		local upper = character:FindFirstChild("RightUpperLeg")
		local foot = character:FindFirstChild("RightFoot")
		if not (lower and upper and foot) then return end
		if charKorbloxActive then
			lower.MeshId = "rbxassetid://902942093" lower.Transparency = 1
			upper.MeshId = "rbxassetid://902942096" upper.TextureID = "rbxassetid://902843398"
			foot.MeshId = "rbxassetid://902942089" foot.Transparency = 1
		else
			for name, saved in pairs(charOriginalLegs) do
				local part = character:FindFirstChild(name)
				if part and part:IsA("MeshPart") then
					part.MeshId = saved.MeshId part.TextureID = saved.TextureID part.Transparency = saved.Transparency
				end
			end
		end
	end
	local function applyCharState(character)
		applyCharHeadless(character)
		applyCharKorblox(character)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			for _, name in ipairs({"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}) do
				local value = humanoid:FindFirstChild(name)
				if value then value.Value = charScaleValue end
			end
		end
	end
	local function applyCharFullOutfit(character)
		if not character or not charAvatarEnabled or not charTargetUserId then return false end
		local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
		if not humanoid then return false end
		local success, dummyModel = pcall(function() return Players:CreateHumanoidModelFromUserId(charTargetUserId) end)
		if not success or not dummyModel then return false end
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Accessory") or child:IsA("Shirt") or child:IsA("Pants") or child:IsA("ShirtGraphic") or child:IsA("BodyColors") or child:IsA("CharacterMesh") then child:Destroy() end
		end
		pcall(function()
			local dh = dummyModel:FindFirstChildOfClass("Humanoid")
			local description = dh and dh:GetAppliedDescription()
			if description then charLoadedDescription = description humanoid:ApplyDescription(description) end
		end)
		local targetColors = dummyModel:FindFirstChildOfClass("BodyColors")
		if targetColors then
			local oldColors = character:FindFirstChildOfClass("BodyColors")
			if oldColors then oldColors:Destroy() end
			targetColors:Clone().Parent = character
		end
		for _, item in ipairs(dummyModel:GetChildren()) do
			if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("CharacterMesh") then item:Clone().Parent = character end
		end
		for _, dummyPart in ipairs(dummyModel:GetChildren()) do
			if dummyPart:IsA("MeshPart") and dummyPart.Name ~= "Head" then
				local targetPart = character:FindFirstChild(dummyPart.Name)
				if targetPart and targetPart:IsA("MeshPart") then
					pcall(function() targetPart.MeshId = dummyPart.MeshId targetPart.TextureID = dummyPart.TextureID targetPart.Color = dummyPart.Color end)
				end
			end
		end
		local targetHead = dummyModel:FindFirstChild("Head")
		local head = character:FindFirstChild("Head")
		if targetHead and head then
			for _, child in ipairs(head:GetChildren()) do
				if child:IsA("SpecialMesh") or child:IsA("CharacterMesh") or child:IsA("Decal") or child:IsA("Texture") or child:IsA("SurfaceAppearance") or child:IsA("WrapTarget") then child:Destroy() end
			end
			pcall(function() head.Color = targetHead.Color end)
			local meshApplied = false
			if targetHead:IsA("MeshPart") and head:IsA("MeshPart") then
				meshApplied = pcall(function() head.MeshId = targetHead.MeshId head.TextureID = targetHead.TextureID end)
			end
			for _, child in ipairs(targetHead:GetChildren()) do
				if child:IsA("SpecialMesh") or child:IsA("Decal") or child:IsA("SurfaceAppearance") then child:Clone().Parent = head end
			end
		end
		for _, item in ipairs(dummyModel:GetChildren()) do
			if item:IsA("Accessory") then
				local accessory = item:Clone()
				local handle = accessory:FindFirstChild("Handle")
				if handle then
					handle.CanCollide = false handle.Massless = true accessory.Parent = character
					local ha = handle:FindFirstChildOfClass("Attachment")
					local ta = ha and character:FindFirstChild(ha.Name, true)
					if ta and ta.Parent:IsA("BasePart") then
						handle.CFrame = ta.Parent.CFrame * ta.CFrame * ha.CFrame:Inverse()
						local weld = Instance.new("Weld") weld.Name = "AccessoryWeld" weld.Part0 = handle weld.Part1 = ta.Parent weld.C0 = ha.CFrame weld.C1 = ta.CFrame weld.Parent = handle
					else
						local fh = character:FindFirstChild("Head")
						if fh then handle.CFrame = fh.CFrame local weld = Instance.new("WeldConstraint") weld.Part0 = handle weld.Part1 = fh weld.Parent = handle end
					end
				else accessory:Destroy() end
			end
		end
		dummyModel:Destroy()
		task.wait(0.1)
		applyCharState(character)
		return true
	end
	local function loadCharUsername(username)
		username = tostring(username or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if username == "" then return false, "enter a username" end
		username = username:gsub("^@", "")
		local ok, userId = pcall(function()
			local n = tonumber(username)
			return n or Players:GetUserIdFromNameAsync(username)
		end)
		if not ok or not userId then return false, "user not found" end
		charTargetUserId = userId charAvatarEnabled = true
		local character = Player.Character
		if not character then return false, "character unavailable" end
		local applied = applyCharFullOutfit(character)
		return applied, applied and ("applied " .. username) or "avatar could not be applied"
	end
	trackConn(Player.CharacterAdded:Connect(function(ch)
		charOriginalLegs = {} charLegsCharacter = nil
		task.wait(1)
		if charAvatarEnabled and charTargetUserId then pcall(applyCharFullOutfit, ch) else pcall(applyCharState, ch) end
	end))
	-- accessory + face
	local added = {}
	local function findAttachment(char, name)
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("Attachment") and d.Name == name then return d end
		end
	end
	function CH.addAccessory(id)
		id = tonumber(id)
		if not id then return false, "invalid id" end
		local char = Player.Character
		if not char then return false, "no character" end
		local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
		local acc = ok and objs and objs[1]
		if not acc then return false, "could not load asset" end
		acc.Parent = char
		table.insert(added, acc)
		local handle = acc:FindFirstChild("Handle")
		if not handle then return true, "added" end
		task.wait(0.15)
		local att = handle:FindFirstChildOfClass("Attachment")
		if att then
			local target = findAttachment(char, att.Name)
			if target and target.Parent then
				local w = Instance.new("Weld") w.Part0 = target.Parent w.Part1 = att.Parent w.C0 = target.CFrame w.C1 = att.CFrame w.Parent = target.Parent
			end
		end
		return true, "added"
	end
	function CH.clearAccessories()
		for _, acc in ipairs(added) do pcall(function() acc:Destroy() end) end
		added = {}
	end
	function CH.setFace(id)
		local char = Player.Character
		local head = char and char:FindFirstChild("Head")
		if not head then return false, "no head" end
		local face = head:FindFirstChild("face") or head:FindFirstChild("Face")
		if not face then face = Instance.new("Decal") face.Name = "face" face.Face = Enum.NormalId.Front face.Parent = head end
		face.Texture = "rbxassetid://" .. tostring(id)
		return true, "face set"
	end
	function CH.setHeadless(on) headlessActive = on == true _G.AvatarHeadless = headlessActive applyCharHeadless(Player.Character) end
	function CH.setKorblox(on) charKorbloxActive = on == true _G.AvatarKorblox = charKorbloxActive applyCharKorblox(Player.Character) end
	function CH.setScale(v) charScaleValue = math.clamp(tonumber(v) or 1, 0.5, 1.5) _G.AvatarScaleValue = charScaleValue applyCharState(Player.Character) end
	function CH.applyUsername(name)
		_G.AvatarUserInput = tostring(name or "")
		local ok, message = loadCharUsername(_G.AvatarUserInput)
		_G.AvatarEnabled = ok == true
		return ok, message
	end
	function CH.reapply()
		if charAvatarEnabled and charTargetUserId then
			local character = Player.Character
			if character then return applyCharFullOutfit(character) end
		else
			pcall(applyCharState, Player.Character)
		end
	end
end

-- // Movement (local character controls; restored when toggles are disabled)
local movementHumanoid = nil
local savedMovement = nil

local function bindMovementHumanoid(character)
    movementHumanoid = character and character:FindFirstChildOfClass("Humanoid")
    savedMovement = nil
    if movementHumanoid then
        savedMovement = {
            WalkSpeed = movementHumanoid.WalkSpeed,
            UseJumpPower = movementHumanoid.UseJumpPower,
            JumpPower = movementHumanoid.JumpPower,
            JumpHeight = movementHumanoid.JumpHeight,
        }
        if _G.MovementSpeedEnabled then
            movementHumanoid.WalkSpeed = _G.MovementSpeed
        end
        if _G.HighJumpEnabled then
            movementHumanoid.UseJumpPower = true
            movementHumanoid.JumpPower = _G.HighJumpPower
        end
    end
end

local function getMovementHumanoid()
    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid ~= movementHumanoid then
        bindMovementHumanoid(character)
    end
    return humanoid
end

local function applyMovementSettings()
    local humanoid = getMovementHumanoid()
    if not humanoid then return end
    if not savedMovement then
        savedMovement = {
            WalkSpeed = humanoid.WalkSpeed,
            UseJumpPower = humanoid.UseJumpPower,
            JumpPower = humanoid.JumpPower,
            JumpHeight = humanoid.JumpHeight,
        }
    end
    humanoid.WalkSpeed = _G.MovementSpeedEnabled and _G.MovementSpeed or savedMovement.WalkSpeed
    if _G.HighJumpEnabled then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = _G.HighJumpPower
    else
        humanoid.UseJumpPower = savedMovement.UseJumpPower
        humanoid.JumpPower = savedMovement.JumpPower
        humanoid.JumpHeight = savedMovement.JumpHeight
    end
end

createPillToggle(pageMovement, "Speed", 4, _G.MovementSpeedEnabled, function(v)
    _G.MovementSpeedEnabled = v
    applyMovementSettings()
end)
createSliderDial(pageMovement, "Walk Speed", 42, 16, 10000, _G.MovementSpeed, function(v)
    _G.MovementSpeed = v
    if _G.MovementSpeedEnabled then applyMovementSettings() end
end)
createKeybind(pageMovement, "Speed Key", 82, _G.MovementSpeedToggleKey, function(k)
    _G.MovementSpeedToggleKey = k
    _G.MovementSpeedKeybindIgnore = k
end)
createPillToggle(pageMovement, "High Jump", 124, _G.HighJumpEnabled, function(v)
    _G.HighJumpEnabled = v
    applyMovementSettings()
end)
createSliderDial(pageMovement, "Jump Power", 162, 50, 1000, _G.HighJumpPower, function(v)
    _G.HighJumpPower = v
    if _G.HighJumpEnabled then applyMovementSettings() end
end)

bindMovementHumanoid(Player.Character)
trackConn(Player.CharacterAdded:Connect(function(character)
    task.wait(0.2)
    bindMovementHumanoid(character)
end))

-- Re-apply the selected speed while enabled. Some experiences overwrite
-- Humanoid.WalkSpeed repeatedly, which can make a hotkey appear not to work.
trackConn(RunService.Heartbeat:Connect(function()
    if not _G.MovementSpeedEnabled then return end
    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    if humanoid ~= movementHumanoid then
        bindMovementHumanoid(character)
        humanoid = movementHumanoid
    end
    if humanoid and humanoid.WalkSpeed ~= _G.MovementSpeed then
        humanoid.WalkSpeed = _G.MovementSpeed
    end
end))

switchPage("Silent")

-- // Silent Aim Hook
local handler, oldFunc = nil, nil
pcall(function()
	local modules = ReplicatedStorage:FindFirstChild("Modules")
	local gunHandler = modules and modules:FindFirstChild("GunHandler")
	if gunHandler then
		handler = require(gunHandler)
		if handler and handler.getAim then oldFunc = handler.getAim end
	end
end)

if handler and oldFunc then
	pcall(function()
		handler.getAim = function(origin, maxDist)
			if not _G.SilentAimEnabled then return oldFunc(origin, maxDist) end
			if _G.RevolverBypass then
				local tool = Player.Character and Player.Character:FindFirstChildOfClass("Tool")
				if tool and (tool.Name == "[Revolver]" or tool.Name == "Revolver") then return oldFunc(origin, maxDist) end
			end
			local targetPos = getClosest()
			if targetPos then return (targetPos - origin).Unit, math.min((targetPos - origin).Magnitude, maxDist or 200) end
			return oldFunc(origin, maxDist)
		end
	end)
end

-- // Camlock Logic (Inactive on execute)
local function getKeyCode(keyName)
	local keyMap = {
		A = Enum.KeyCode.A, B = Enum.KeyCode.B, C = Enum.KeyCode.C,
		D = Enum.KeyCode.D, E = Enum.KeyCode.E, F = Enum.KeyCode.F,
		G = Enum.KeyCode.G, H = Enum.KeyCode.H, I = Enum.KeyCode.I,
		J = Enum.KeyCode.J, K = Enum.KeyCode.K, L = Enum.KeyCode.L,
		M = Enum.KeyCode.M, N = Enum.KeyCode.N, O = Enum.KeyCode.O,
		P = Enum.KeyCode.P, Q = Enum.KeyCode.Q, R = Enum.KeyCode.R,
		S = Enum.KeyCode.S, T = Enum.KeyCode.T, U = Enum.KeyCode.U,
		V = Enum.KeyCode.V, W = Enum.KeyCode.W, X = Enum.KeyCode.X,
		Y = Enum.KeyCode.Y, Z = Enum.KeyCode.Z,
	}
	return keyMap[keyName] or Enum.KeyCode[keyName] or Enum.KeyCode.C
end

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = true

local function isPartVisible(origin, targetPart, ignoreList)
	if not origin or not targetPart then return false end
	local direction = (targetPart.Position - origin).Unit
	local distance = (targetPart.Position - origin).Magnitude
	local filter = {Player.Character}
	if ignoreList then for _, v in ipairs(ignoreList) do table.insert(filter, v) end end
	raycastParams.FilterDescendantsInstances = filter
	local result = workspace:Raycast(origin, direction * distance, raycastParams)
	if not result then return true end
	return result.Instance == targetPart or result.Instance:IsDescendantOf(targetPart.Parent)
end

local function GetClosestPointOnPart(Part, Scale)
	local PartCFrame = Part.CFrame
	local PartSize = Part.Size
	local PartSizeTransformed = PartSize * (Scale / 2)
	local MousePosition = UserInputService:GetMouseLocation()
	local MouseRay = cam:ViewportPointToRay(MousePosition.X, MousePosition.Y)
	local Transformed = PartCFrame:PointToObjectSpace(MouseRay.Origin + (MouseRay.Direction * MouseRay.Direction:Dot(PartCFrame.Position - MouseRay.Origin)))
	if mouse.Target == Part then return Vector3.new(mouse.Hit.X, mouse.Hit.Y, mouse.Hit.Z) end
	return PartCFrame * Vector3.new(
		math.clamp(Transformed.X, -PartSizeTransformed.X, PartSizeTransformed.X),
		math.clamp(Transformed.Y, -PartSizeTransformed.Y, PartSizeTransformed.Y),
		math.clamp(Transformed.Z, -PartSizeTransformed.Z, PartSizeTransformed.Z)
	)
end

local function GetClosestPointOnPartBasic(Part)
	if Part then
		local MouseRay = mouse.UnitRay
		MouseRay = MouseRay.Origin + (MouseRay.Direction * (Part.Position - MouseRay.Origin).Magnitude)
		local Point = (MouseRay.Y >= (Part.Position - Part.Size / 2).Y and MouseRay.Y <= (Part.Position + Part.Size / 2).Y) and (Part.Position + Vector3.new(0, -Part.Position.Y + MouseRay.Y, 0)) or Part.Position
		local Check = RaycastParams.new()
		Check.FilterType = Enum.RaycastFilterType.Include
		Check.FilterDescendantsInstances = {Part}
		local Ray = Workspace:Raycast(MouseRay, (Point - MouseRay), Check)
		if mouse.Target == Part then return mouse.Hit.Position end
		if Ray then return Ray.Position else return mouse.Hit.Position end
	end
	return nil
end

local function GetCamlockHitPosition(Target)
	if not Target or not Target.Character then return nil end
	local Character = Target.Character
	local Humanoid = Character:FindFirstChild("Humanoid")
	if not Humanoid then return nil end
	local NearestPart = getClosestPartToMouse(Character)
	if not NearestPart then return nil end
	local HitPosition
	if _G.CamlockHitPart == "Closest Point" then
		if _G.CamlockClosestPointMode == "Default" then
			HitPosition = GetClosestPointOnPart(NearestPart, _G.CamlockClosestPointScale)
		else
			HitPosition = GetClosestPointOnPartBasic(NearestPart)
		end
	elseif _G.CamlockHitPart == "Closest Part" then
		HitPosition = NearestPart.Position
	else
		local part = Character:FindFirstChild(_G.CamlockHitPart)
		HitPosition = part and part.Position
	end
	if not HitPosition then return nil end
	if _G.CamlockPredictionEnabled then
		local RootPart = Character:FindFirstChild("HumanoidRootPart")
		if RootPart then
			local Velocity = RootPart.Velocity
			local PredictionVector = Vector3.new(_G.CamlockPredictionX, _G.CamlockPredictionY, _G.CamlockPredictionZ)
			HitPosition = HitPosition + Velocity * PredictionVector
		end
	end
	return HitPosition
end

local function GetBestCamlockTarget()
	local Closest = nil
	local Distance = _G.CamlockFOVRadius > 0 and _G.CamlockFOVRadius or math.huge
	local MousePosition = UserInputService:GetMouseLocation()
	for _, targetPlayer in ipairs(Players:GetPlayers()) do
		if targetPlayer == Player or isWhitelisted(targetPlayer) then continue end
		if not targetPlayer.Character then continue end
		local Character = targetPlayer.Character
		local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
		if not HumanoidRootPart then continue end
		local localRoot = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
		if _G.CamlockMaxDistance > 0 and localRoot then
			if (HumanoidRootPart.Position - localRoot.Position).Magnitude > _G.CamlockMaxDistance then continue end
		end
		local Position, OnScreen = cam:WorldToViewportPoint(HumanoidRootPart.Position)
		if not OnScreen then continue end
		if _G.CamlockConditionsForceField and Character:FindFirstChild("Forcefield") then continue end
		if _G.CamlockConditionsVisible then
			local localHead = Player.Character and Player.Character:FindFirstChild("Head")
			if localHead and not isPartVisible(localHead.Position, HumanoidRootPart) then continue end
		end
		if _G.CamlockConditionsCarried and IsGrabbed(targetPlayer) then continue end
		if _G.CamlockConditionsKnocked and isKnocked(Character) then continue end
		if _G.CamlockConditionsSelfKnocked and isKnocked(Player.Character) then continue end
		local Magnitude = (Vector2.new(Position.X, Position.Y) - MousePosition).Magnitude
		if Magnitude < Distance then
			Closest = targetPlayer
			Distance = Magnitude
		end
	end
	return Closest
end

local Camlock = { Target = nil, Active = false }

DisableCamlock = function()
	Camlock.Active = false
	Camlock.Target = nil
end

local function EnableCamlock()
	if not _G.CamlockEnabled then return end
	local target = GetBestCamlockTarget()
	if target then
		Camlock.Target = target
		Camlock.Active = true
	end
end

local function UpdateCamlock()
	if not _G.CamlockEnabled then
        DisableCamlock()
        return
    end
    if not Camlock.Active then
        return
    end
    if not Camlock.Target or not Camlock.Target.Character or isWhitelisted(Camlock.Target) then
        DisableCamlock()
        return
    end
	local Character = Camlock.Target.Character
	local RootPart = Character:FindFirstChild("HumanoidRootPart")
	if not RootPart then DisableCamlock() return end
	if _G.CamlockConditionsForceField and Character:FindFirstChild("Forcefield") then return end
	if _G.CamlockConditionsKnocked and isKnocked(Character) then return end
	if _G.CamlockConditionsSelfKnocked and isKnocked(Player.Character) then return end
	if _G.CamlockConditionsCarried and IsGrabbed(Camlock.Target) then return end
	local HitPosition = GetCamlockHitPosition(Camlock.Target)
	if not HitPosition then return end
	local Smoothing = _G.CamlockSmoothness
	if _G.CamlockPullStrengthEnabled then
		Smoothing = (RootPart.Velocity.Magnitude > 15) and _G.CamlockPullStrengthMoveValue or _G.CamlockPullStrengthBaseValue
	end
	local EasedSmoothing = TweenService:GetValue(Smoothing, Enum.EasingStyle[_G.CamlockEasingStyle], Enum.EasingDirection[_G.CamlockEasingDirection])
	cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, HitPosition), EasedSmoothing)
end

-- // Zoomrate
local targetZoom = _G.ZoomMax
task.spawn(function()
	while true do
		if _G.ZoomRateEnabled and (not _G.ZoomOnlyWhenCamlocked or Camlock.Active) then
			if targetZoom >= _G.ZoomMax then
				targetZoom = _G.ZoomMin
				task.wait(math.max(_G.ZoomStayMin / math.max(_G.ZoomFrequency, 0.1), 0.01))
			else
				targetZoom = _G.ZoomMax
				task.wait(math.max(_G.ZoomStayMax / math.max(_G.ZoomFrequency, 0.1), 0.01))
			end
		else
			task.wait(0.2)
		end
	end
end)

trackConn(UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel and _G.ZoomRateEnabled and (not _G.ZoomOnlyWhenCamlocked or Camlock.Active) then
		if input.Position.Z > 0 then
			targetZoom = math.max(_G.ZoomMin, targetZoom - _G.ZoomSpeed)
		else
			targetZoom = math.min(_G.ZoomMax, targetZoom + _G.ZoomSpeed)
		end
	end
end))

-- // Bullet Spread
local oldRand
if type(hookfunction) == "function" then
	pcall(function()
		oldRand = hookfunction(math.random, function(...)
			local args = {...}
			if type(checkcaller) == "function" and checkcaller() then return oldRand(...) end
			if (#args == 0) or (args[1] == -0.05 and args[2] == 0.05) or (args[1] == -0.1) or (args[1] == -0.05) then
				return oldRand(...) * (_G.BulletSpreadAmount / 100)
			end
			return oldRand(...)
		end)
	end)
end

-- // Triggerbot
local lastTrig = 0
local function stepTriggerbot()
	if not _G.TriggerbotEnabled then return end
	if tick() - lastTrig < _G.TriggerbotDelay then return end
	local tPart = mouse.Target
	if not tPart then return end
	local char = tPart:FindFirstAncestorOfClass("Model")
	local plr = char and Players:GetPlayerFromCharacter(char)
	if not plr or plr == Player or isWhitelisted(plr) then return end
	if _G.TriggerbotTeamCheck and Player.Team and plr.Team == Player.Team then return end
	if _G.TriggerbotKnockCheck and isKnocked(char) then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end

	lastTrig = tick()
	if type(mouse1press) == "function" and type(mouse1release) == "function" then
		mouse1press()
		task.delay(0.02, function() pcall(mouse1release) end)
	else
		local tool = Player.Character and Player.Character:FindFirstChildOfClass("Tool")
		if tool then pcall(function() tool:Activate() end) end
	end
end

-- // ESP
local espFolder = Instance.new("Folder")
espFolder.Name = "SkyAnimeESPFolder"
espFolder.Parent = PlayerGui

local function dropESP(plr)
	local b = espFolder:FindFirstChild("B_" .. tostring(plr.UserId))
	if b then b:Destroy() end
	local h = espFolder:FindFirstChild("H_" .. tostring(plr.UserId))
	if h then h:Destroy() end
end

local function stepESP()
	if not _G.ESPEnabled then espFolder:ClearAllChildren() return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == Player then dropESP(plr) continue end
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not char or not root or not hum or hum.Health <= 0 then dropESP(plr) continue end
		local wl = isWhitelisted(plr)
		local col = wl and SKY.AccentMint or SKY.AccentPink

		local hName = "H_" .. tostring(plr.UserId)
		local hl = espFolder:FindFirstChild(hName)
		if _G.ESPHighlight then
			if not hl then
				hl = Instance.new("Highlight")
				hl.Name = hName
				hl.Parent = espFolder
			end
			hl.Adornee = char
			hl.FillColor = col
			hl.OutlineColor = SKY.Ink
			hl.FillTransparency = 0.72
			hl.OutlineTransparency = 0
		elseif hl then hl:Destroy() end

		local bName = "B_" .. tostring(plr.UserId)
		local bg = espFolder:FindFirstChild(bName)
		if not bg then
			bg = Instance.new("BillboardGui")
			bg.Name = bName
			bg.AlwaysOnTop = true
			bg.Size = UDim2.new(0, 130, 0, 160)
			bg.StudsOffset = Vector3.new(0, 0.5, 0)
			bg.Parent = espFolder

			local box = Instance.new("Frame")
			box.Name = "Box"
			box.Size = UDim2.new(0, 64, 0, 92)
			box.Position = UDim2.new(0.5, -32, 0.5, -46)
			box.BackgroundTransparency = 1
			box.Parent = bg

			local st = Instance.new("UIStroke")
			st.Name = "Stroke"
			st.Thickness = 1.5
			st.Parent = box

			local info = Instance.new("TextLabel")
			info.Name = "Info"
			info.Size = UDim2.new(1, 0, 0, 26)
			info.Position = UDim2.new(0, 0, 0.5, -74)
			info.BackgroundTransparency = 1
			info.Font = uiFont
			info.TextSize = 14
			info.TextStrokeTransparency = 0.3
			info.Parent = bg

			local hpBack = Instance.new("Frame")
			hpBack.Name = "HPBack"
			hpBack.Size = UDim2.new(0, 4, 0, 92)
			hpBack.Position = UDim2.new(0.5, -38, 0.5, -46)
			hpBack.BackgroundColor3 = SKY.Ink
			hpBack.BorderSizePixel = 0
			hpBack.Parent = bg

			local hpBar = Instance.new("Frame")
			hpBar.Name = "HPBar"
			hpBar.Size = UDim2.new(1, 0, 1, 0)
			hpBar.BorderSizePixel = 0
			hpBar.Parent = hpBack
		end

		bg.Adornee = root
		local box = bg:FindFirstChild("Box")
		local st = box and box:FindFirstChild("Stroke")
		local info = bg:FindFirstChild("Info")
		local hpBack = bg:FindFirstChild("HPBack")
		local hpBar = hpBack and hpBack:FindFirstChild("HPBar")

		if box and st then
			box.Visible = _G.ESPBoxes
			st.Color = col
		end
		if info then
			info.Visible = _G.ESPNames
			local myRoot = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
			local dist = myRoot and math.floor((root.Position - myRoot.Position).Magnitude) or 0
			info.Text = plr.DisplayName .. (wl and " [WL]" or "") .. "\n" .. tostring(dist) .. "m"
			info.TextColor3 = col
		end
		if hpBack and hpBar then
			hpBack.Visible = _G.ESPHealth
			local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
			hpBar.Size = UDim2.new(1, 0, pct, 0)
			hpBar.Position = UDim2.new(0, 0, 1 - pct, 0)
			hpBar.BackgroundColor3 = SKY.AccentPink
		end
	end
end

-- // Render Loop
trackConn(RunService.RenderStepped:Connect(function(dt)
	cam = Workspace.CurrentCamera or cam
	if _G.ShowFOV and (_G.SilentAimEnabled or (_G.CamlockEnabled and Camlock.Active)) then
		local mPos = UserInputService:GetMouseLocation()
		fovCircle.Visible = true
		fovCircle.Size = UDim2.new(0, _G.FOV_RADIUS * 2, 0, _G.FOV_RADIUS * 2)
		fovCircle.Position = UDim2.new(0, mPos.X, 0, mPos.Y)
	else
		fovCircle.Visible = false
	end

	if _G.CamFOVEnabled then
		cam.FieldOfView = _G.CamFOV
	end

	if _G.FogEnabled then
		applyFog()
	end

	if _G.CamlockEnabled and _G.CamlockAutoToggle and not Camlock.Active then
		EnableCamlock()
	end
	if _G.CamlockEnabled and Camlock.Active then
		UpdateCamlock()
	end

	if _G.ZoomRateEnabled and (not _G.ZoomOnlyWhenCamlocked or Camlock.Active) then
		local curMin, curMax = Player.CameraMinZoomDistance, Player.CameraMaxZoomDistance
		local tgt = math.clamp(targetZoom, _G.ZoomMin, _G.ZoomMax)
		local a = math.clamp(dt * _G.ZoomSpeed, 0, 1)
		Player.CameraMinZoomDistance = curMin + (tgt - curMin) * a
		Player.CameraMaxZoomDistance = curMax + (tgt - curMax) * a
	end

	stepHitboxes()
	stepTriggerbot()
	stepESP()

	headerInfoLabel.Text = string.format(
		"  AIM: %s  |  CAM KEY: [%s]  |  DRAG TO MOVE",
		tostring(aimPart),
		tostring(_G.CamlockToggleKey)
	)

	liveStatusBox.Text = string.format(
		"SWAN STATUS\nSilent: %s\nCam: %s\nZoom: %s\nESP: %s\nFog: %s\nHB: %s\nTrig: %s\nVisFOV: %s\nAvatar: %s\nSpeed: %s\nHigh Jump: %s",
		_G.SilentAimEnabled and "ON" or "OFF",
		Camlock.Active and "LOCKED" or (_G.CamlockEnabled and "ON" or "OFF"),
		_G.ZoomRateEnabled and "ON" or "OFF",
		_G.ESPEnabled and "ON" or "OFF",
		_G.FogEnabled and "ON" or "OFF",
		_G.HitboxExpEnabled and "ON" or "OFF",
		_G.TriggerbotEnabled and "ON" or "OFF",
		_G.CamFOVEnabled and "ON" or "OFF",
		_G.AvatarEnabled and "ON" or "OFF",
		_G.MovementSpeedEnabled and "ON" or "OFF",
		_G.HighJumpEnabled and "ON" or "OFF"
	)
end))

-- // Final rounded-corner pass: keep the soft, slightly transparent look.
local function softenUiCorners(root)
    for _, obj in ipairs(root:GetDescendants()) do
        if obj:IsA("GuiObject") then
            -- Remove harsh rectangular borders while retaining the soft surfaces.
            obj.BorderSizePixel = 0

            -- Round actual UI surfaces, not transparent layout containers.
            local isSurface = obj:IsA("Frame")
                or obj:IsA("ScrollingFrame")
                or obj:IsA("TextButton")
                or obj:IsA("TextBox")
                or (obj:IsA("TextLabel") and obj.BackgroundTransparency < 1)
                or (obj:IsA("ImageLabel") and obj.BackgroundTransparency < 1)

            if isSurface then
                local corner = obj:FindFirstChildOfClass("UICorner")
                if not corner then
                    corner = Instance.new("UICorner")
                    corner.Parent = obj
                end

                -- Preserve circular/pill details; use a gentle radius for other surfaces.
                if obj.Name == "Knob" or obj.Name == "ResizeGrip" then
                    corner.CornerRadius = UDim.new(1, 0)
                elseif obj.Name == "CardContainer" or obj.Name == "CatHeadBody" then
                    corner.CornerRadius = UDim.new(0, 22)
                else
                    corner.CornerRadius = UDim.new(0, 12)
                end
            end

            -- Keep the requested subtle transparency on filled surfaces.
            if obj.BackgroundTransparency < 1 and obj.BackgroundColor3 ~= Color3.new(0, 0, 0) then
                obj.BackgroundTransparency = math.max(obj.BackgroundTransparency, 0.10)
            end
        end
    end
end
softenUiCorners(screenGui)

-- // Bottom-right resize grip (mouse + touch)
local resizeGrip = Instance.new("Frame")
resizeGrip.Name = "ResizeGrip"
resizeGrip.Size = UDim2.new(0, 28, 0, 28)
resizeGrip.AnchorPoint = Vector2.new(1, 1)
resizeGrip.Position = UDim2.new(1, -7, 1, -7)
resizeGrip.BackgroundColor3 = SKY.RowTint
resizeGrip.BackgroundTransparency = 0.18
resizeGrip.BorderSizePixel = 0
resizeGrip.Active = true
resizeGrip.ZIndex = 80
resizeGrip.Parent = catRoot
Instance.new("UICorner", resizeGrip).CornerRadius = UDim.new(1, 0)

for i = 1, 3 do
    local mark = Instance.new("Frame")
    mark.Name = "GripLine" .. i
    mark.AnchorPoint = Vector2.new(1, 1)
    mark.Size = UDim2.new(0, 2, 0, 7 + (i * 3))
    mark.Position = UDim2.new(1, -4 - ((i - 1) * 5), 1, -4)
    mark.Rotation = 45
    mark.BackgroundColor3 = SKY.AccentPink
    mark.BackgroundTransparency = 0.05
    mark.BorderSizePixel = 0
    mark.ZIndex = 81
    mark.Parent = resizeGrip
end

local resizing = false
local resizeStartInput = nil
local resizeStartScale = 1

resizeGrip.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = true
        resizeStartInput = input.Position
        resizeStartScale = userResizeScale
    end
end)

trackConn(UserInputService.InputChanged:Connect(function(input)
    if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - resizeStartInput
        local referencePixels = math.max(300, 700 * math.max(rootScale.Scale, 0.2))
        local scaleDelta = (delta.X + delta.Y) / (2 * referencePixels)
        userResizeScale = math.clamp(resizeStartScale + scaleDelta, 0.55, 1.25)
        updateResponsiveScale()
    end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
    if resizing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        resizing = false
    end
end))

-- // Dragging & Keybinds
local dragging = false
local dragStartInput = nil
local startFramePos = nil

topHeader.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStartInput = input.Position
		startFramePos = catRoot.Position
	end
end)

trackConn(UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStartInput
		catRoot.Position = UDim2.new(
			startFramePos.X.Scale,
			startFramePos.X.Offset + delta.X,
			startFramePos.Y.Scale,
			startFramePos.Y.Offset + delta.Y
		)
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end))

trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    -- Right Shift hides/shows the complete UI without creating a reopen button.
    if input.KeyCode == Enum.KeyCode.RightShift then
        if _G.SoftSignalMainFrame then
            local nextVisible = not _G.SoftSignalMainFrame.Visible
            _G.SoftSignalMainFrame.Visible = nextVisible
            if _G.SoftSignalMobileDock then _G.SoftSignalMobileDock.Visible = UserInputService.TouchEnabled end
        end
        return
    end
    -- Do not trigger a feature while the user is choosing its keybind.
    if _G.SoftSignalPickingKey then return end
    if _G.MovementSpeedKeybindPicking then return end
    -- Ignore the key used to finish key selection, so it cannot instantly toggle Speed.
    if _G.MovementSpeedKeybindIgnore and input.KeyCode.Name == _G.MovementSpeedKeybindIgnore then
        _G.MovementSpeedKeybindIgnore = nil
        return
    end
    -- Handle the Speed hotkey before gameProcessed so it still works with the UI focused.
    if input.UserInputType == Enum.UserInputType.Keyboard
        and input.KeyCode ~= Enum.KeyCode.Unknown
        and input.KeyCode.Name == tostring(_G.MovementSpeedToggleKey) then
        _G.MovementSpeedEnabled = not _G.MovementSpeedEnabled
        applyMovementSettings()
        return
    end
	if gameProcessed then return end
	if _G.CamlockEnabled then
		local camlockKey = getKeyCode(_G.CamlockToggleKey)
		if input.KeyCode == camlockKey then
			if _G.CamlockMode == "Toggle" then
				if Camlock.Active then DisableCamlock() else EnableCamlock() end
			elseif _G.CamlockMode == "Hold" then
				EnableCamlock()
			end
		end
		if _G.CamlockUseRMB and input.UserInputType == Enum.UserInputType.MouseButton2 then
			if _G.CamlockMode == "Toggle" then
				if Camlock.Active then DisableCamlock() else EnableCamlock() end
			elseif _G.CamlockMode == "Hold" then
				EnableCamlock()
			end
		end
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if _G.CamlockEnabled and _G.CamlockMode == "Hold" then
		local camlockKey = getKeyCode(_G.CamlockToggleKey)
		if input.KeyCode == camlockKey or (_G.CamlockUseRMB and input.UserInputType == Enum.UserInputType.MouseButton2) then
			DisableCamlock()
		end
	end
end))

trackConn(Players.PlayerRemoving:Connect(function(plr)
	if Camlock.Target == plr then DisableCamlock() end
	dropESP(plr)
end))

-- // SOFTSIGNAL CONTROL DECK // Swan feature integration
-- The original Swan interface is kept hidden as the feature runtime and status target.
catRoot.Visible = false

local SoftSignalUI = Instance.new("ScreenGui")
SoftSignalUI.Name = "AyeshaSoftSignalDeckUI"
SoftSignalUI.ResetOnSpawn = false
SoftSignalUI.IgnoreGuiInset = true
SoftSignalUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SoftSignalUI.DisplayOrder = 999
SoftSignalUI.Parent = PlayerGui

local T = {
    FrameGray=Color3.fromRGB(168,176,164), FrameLight=Color3.fromRGB(206,212,200),
    FrameDark=Color3.fromRGB(116,126,112), HeaderBg=Color3.fromRGB(230,226,208),
    CreamMain=Color3.fromRGB(242,238,218), RowBeige=Color3.fromRGB(222,224,206),
    OliveAccent=Color3.fromRGB(142,176,62), GreenScreen=Color3.fromRGB(58,106,16),
    GreenLight=Color3.fromRGB(78,132,26), GreenScreenDark=Color3.fromRGB(34,70,8),
    LimeActive=Color3.fromRGB(166,230,70), BunnyLime=Color3.fromRGB(186,232,108),
    CharcoalFace=Color3.fromRGB(40,46,40), PinkHot=Color3.fromRGB(232,62,136),
    PinkTrack=Color3.fromRGB(244,178,206), KillBeige=Color3.fromRGB(198,184,164),
    Ink=Color3.fromRGB(28,34,24), Muted=Color3.fromRGB(104,112,98),
    White=Color3.fromRGB(255,255,255), Black=Color3.fromRGB(0,0,0)
}

local function ssCorner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = obj
    return c
end

local function ssStroke(obj, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or T.FrameDark
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function ssGradient(obj, a, b, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(a, b)
    g.Rotation = rotation or 90
    g.Parent = obj
    return g
end

local function ssFrame(parent, w, h, x, y, color, radius)
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(w, h)
    f.Position = UDim2.fromOffset(x, y)
    f.BackgroundColor3 = color or T.White
    f.BorderSizePixel = 0
    f.Parent = parent
    if radius then ssCorner(f, radius) end
    return f
end

local function ssLabel(parent, value, x, y, w, h, color, size, font, align)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = UDim2.fromOffset(w, h)
    l.Position = UDim2.fromOffset(x, y)
    l.Text = value
    l.TextColor3 = color or T.Ink
    l.TextSize = size or 10
    l.Font = font or Enum.Font.Code
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.Parent = parent
    return l
end

local function ssButton(parent, w, h, x, y, color, radius, text)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, h)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = color or T.White
    b.BorderSizePixel = 0
    b.Text = text or ""
    b.TextColor3 = T.Ink
    b.TextSize = 10
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b.Parent = parent
    if radius then ssCorner(b, radius) end
    ssStroke(b, T.FrameDark, 1)
    b.MouseButton1Down:Connect(function()
        b.BackgroundColor3 = T.Black
        b.TextColor3 = T.White
    end)
    b.MouseButton1Up:Connect(function()
        if b.Parent then
            b.BackgroundColor3 = color or T.White
            b.TextColor3 = T.Ink
        end
    end)
    return b
end

local W, H = 560, 640
local root = ssFrame(SoftSignalUI, W, H, 0, 0, T.White, 16)
root.AnchorPoint = Vector2.new(0.5, 0.5)
root.Position = UDim2.new(0.5, 0, 0.5, 0)
root.Name = "SoftSignalDeckFrame"
ssGradient(root, T.FrameLight, T.FrameGray, 90)
ssStroke(root, T.FrameDark, 2)

local uiScale = Instance.new("UIScale")
uiScale.Parent = root
local function updateSoftScale()
    local camera = Workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local fit = math.min(viewport.Y / 700, viewport.X / 760)
    -- Compact default sizing: smaller on phones, slightly smaller on desktop.
    if UserInputService.TouchEnabled and viewport.X < 900 then
        uiScale.Scale = math.clamp(fit * 0.86, 0.38, 0.72)
    else
        uiScale.Scale = math.clamp(fit * 0.88, 0.48, 0.88)
    end
end
updateSoftScale()
if Workspace.CurrentCamera then
    trackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateSoftScale))
end
trackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.defer(updateSoftScale)
    local camera = Workspace.CurrentCamera
    if camera then trackConn(camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateSoftScale)) end
end))

-- Hanging SoftSignal tag
local tag = ssFrame(root, 74, 104, -82, 54, T.FrameLight, 12)
ssStroke(tag, T.FrameDark, 1)
local tagFace = ssFrame(tag, 48, 48, 13, 12, T.CharcoalFace, 10)
ssStroke(tagFace, T.FrameDark, 1)
ssFrame(tagFace, 6, 8, 10, 13, T.White, 2)
ssFrame(tagFace, 6, 8, 32, 13, T.White, 2)
ssFrame(tagFace, 10, 3, 19, 31, T.White, 2)
local blush1 = ssFrame(tagFace, 7, 4, 5, 27, T.PinkHot, 2); blush1.BackgroundTransparency = 0.35
local blush2 = ssFrame(tagFace, 7, 4, 36, 27, T.PinkHot, 2); blush2.BackgroundTransparency = 0.35
ssLabel(tag, "ayesha", 0, 64, 74, 14, T.Ink, 10, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
ssLabel(tag, "SWAN DECK", 0, 78, 74, 10, T.Muted, 7, Enum.Font.Code, Enum.TextXAlignment.Center)

-- Floating retro phone dock: matching the supplied reference image.
-- It starts on the right, can be dragged to either side, and gently floats.
local mobileDock = Instance.new("Frame")
mobileDock.Name = "SoftSignalMobilePhone"
mobileDock.Size = UDim2.fromOffset(86, 178)
mobileDock.AnchorPoint = Vector2.new(0.5, 0.5)
mobileDock.Position = UDim2.new(1, -48, 0.5, 0)
mobileDock.BackgroundColor3 = Color3.fromRGB(184, 195, 183)
mobileDock.BorderSizePixel = 0
mobileDock.Visible = true
mobileDock.Active = true
mobileDock.ZIndex = 100
mobileDock.Parent = SoftSignalUI
ssCorner(mobileDock, 13)
ssStroke(mobileDock, Color3.fromRGB(113, 129, 117), 2)

local phoneFace = ssFrame(mobileDock, 78, 170, 4, 4, Color3.fromRGB(222, 228, 214), 10)
phoneFace.ZIndex = 51
ssStroke(phoneFace, Color3.fromRGB(157, 170, 157), 1)

-- Small earpiece/camera circle at the top of the phone.
local phoneCamera = ssFrame(phoneFace, 16, 16, 31, 4, Color3.fromRGB(246, 242, 222), 8)
phoneCamera.ZIndex = 52
ssStroke(phoneCamera, Color3.fromRGB(116, 131, 116), 1.3)
local phoneCameraDot = ssFrame(phoneCamera, 5, 5, 5.5, 5.5, Color3.fromRGB(176, 188, 164), 3)
phoneCameraDot.ZIndex = 53

-- Tiny dark mascot screen with simple face details.
local phoneMascot = ssFrame(phoneFace, 58, 57, 10, 27, Color3.fromRGB(34, 42, 35), 9)
phoneMascot.ZIndex = 52
ssStroke(phoneMascot, Color3.fromRGB(84, 96, 81), 1)
local eyeL = ssFrame(phoneMascot, 6, 8, 13, 18, Color3.fromRGB(250, 250, 238), 2); eyeL.ZIndex = 53
local eyeR = ssFrame(phoneMascot, 6, 8, 39, 18, Color3.fromRGB(250, 250, 238), 2); eyeR.ZIndex = 53
local mouth = ssFrame(phoneMascot, 10, 3, 24, 35, Color3.fromRGB(250, 250, 238), 2); mouth.ZIndex = 53
local cheekL = ssFrame(phoneMascot, 7, 4, 7, 34, T.PinkHot, 2); cheekL.BackgroundTransparency = 0.2; cheekL.ZIndex = 53
local cheekR = ssFrame(phoneMascot, 7, 4, 44, 34, T.PinkHot, 2); cheekR.BackgroundTransparency = 0.2; cheekR.ZIndex = 53

local phoneName = ssLabel(phoneFace, "ayesha", 7, 84, 64, 14, Color3.fromRGB(82, 91, 77), 10, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
phoneName.ZIndex = 52
local phoneSubtitle = ssLabel(phoneFace, "TAP TO REOPEN", 3, 96, 72, 10, Color3.fromRGB(112, 121, 103), 7, Enum.Font.Code, Enum.TextXAlignment.Center)
phoneSubtitle.ZIndex = 52

-- Green monochrome signal display.
local phoneLCD = ssFrame(phoneFace, 66, 47, 6, 111, Color3.fromRGB(48, 91, 18), 7)
phoneLCD.ZIndex = 52
ssStroke(phoneLCD, Color3.fromRGB(32, 70, 17), 1)
ssGradient(phoneLCD, Color3.fromRGB(91, 142, 39), Color3.fromRGB(27, 72, 12), 90)
for y = 5, 42, 5 do
    local scan = ssFrame(phoneLCD, 60, 1, 3, y, Color3.fromRGB(191, 226, 112), 0)
    scan.BackgroundTransparency = 0.82
    scan.ZIndex = 53
end
local phoneSignalText = ssLabel(phoneLCD, "OPEN\nUI", 2, 1, 62, 44, Color3.fromRGB(210, 255, 142), 13, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
phoneSignalText.ZIndex = 115
phoneSignalText.TextTransparency = 0
local phoneStatus = ssFrame(phoneFace, 49, 4, 14, 163, T.PinkHot, 3)
phoneStatus.ZIndex = 52

-- Transparent full-phone touch target: tap to reopen; drag to move the phone.
local heart = Instance.new("TextButton")
heart.Name = "SoftSignalHeartReopen"
heart.Size = UDim2.fromScale(1, 1)
heart.Position = UDim2.fromScale(0, 0)
heart.BackgroundTransparency = 1
heart.BorderSizePixel = 0
heart.Text = ""
heart.AutoButtonColor = false
heart.ZIndex = 110
heart.Parent = mobileDock
local mobilePhoneBasePosition = mobileDock.Position
local mobilePhoneDragging = false
local mobilePhoneDragged = false

local header = ssFrame(root, W - 20, 34, 10, 10, T.HeaderBg, 8)
ssStroke(header, T.FrameDark, 1)
ssFrame(header, 4, 18, 10, 8, T.OliveAccent, 2)
ssLabel(header, "softsignal", 20, 0, 130, 34, T.Ink, 17, Enum.Font.GothamBold)
ssLabel(header, "SWAN FEATURE STATION", 132, 2, 200, 30, T.Muted, 8, Enum.Font.Code)
ssLabel(header, "SIG-01 // EST. 2026", W - 210, 0, 150, 34, T.Muted, 9, Enum.Font.Code, Enum.TextXAlignment.Right)
local minimize = ssButton(header, 28, 22, W - 56, 6, T.FrameLight, 6, "−")
minimize.TextSize = 16
minimize.Name = "MinimizeToPhone"
minimize.ZIndex = 20

local function showSoftUI(show)
    root.Visible = show
    -- Keep the floating OPEN UI phone available whenever the main panel is hidden.
    -- This avoids relying on TouchEnabled, which some mobile executors report incorrectly.
    mobileDock.Visible = not show
    mobileDock.ZIndex = 100
end
minimize.MouseButton1Click:Connect(function() showSoftUI(false) end)
heart.MouseButton1Click:Connect(function()
    if not mobilePhoneDragged then showSoftUI(not root.Visible) end
    mobilePhoneDragged = false
end)
_G.SoftSignalMainFrame = root
_G.SoftSignalHeart = mobileDock -- legacy reference points to the phone dock
_G.SoftSignalMobileDock = mobileDock

local function makeSoftDraggable(handle, target)
    local dragging = false
    local startInput, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = target.Position
            local connection
            connection = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if connection then connection:Disconnect() end
                end
            end)
        end
    end)
    trackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput
            local scale = uiScale.Scale > 0 and uiScale.Scale or 1
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X / scale, startPos.Y.Scale, startPos.Y.Offset + delta.Y / scale)
        end
    end))
end
makeSoftDraggable(header, root)

-- The phone is the mobile reopen control. It can be dragged freely and
-- snaps to the nearest screen edge when released. The main panel itself is
-- draggable from its header on both touch devices and desktop.
-- Drag the floating phone anywhere along either side of the screen.
local phoneDragStart, phoneStartPosition
heart.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        mobilePhoneDragging = true
        mobilePhoneDragged = false
        phoneDragStart = input.Position
        phoneStartPosition = mobileDock.Position
    end
end)
trackConn(UserInputService.InputChanged:Connect(function(input)
    if mobilePhoneDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - phoneDragStart
        if delta.Magnitude > 6 then mobilePhoneDragged = true end
        local camera = Workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
        local x = phoneStartPosition.X.Scale * viewport.X + phoneStartPosition.X.Offset + delta.X
        local y = phoneStartPosition.Y.Scale * viewport.Y + phoneStartPosition.Y.Offset + delta.Y
        x = math.clamp(x, 46, viewport.X - 46)
        y = math.clamp(y, 92, viewport.Y - 92)
        mobileDock.Position = UDim2.fromOffset(x, y)
    end
end))
trackConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if mobilePhoneDragging then
            local camera = Workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
            local centerX = mobileDock.AbsolutePosition.X + mobileDock.AbsoluteSize.X / 2
            local centerY = mobileDock.AbsolutePosition.Y + mobileDock.AbsoluteSize.Y / 2
            local sideX = (centerX < viewport.X / 2) and 48 or (viewport.X - 48)
            centerY = math.clamp(centerY, 92, viewport.Y - 92)
            mobileDock.Position = UDim2.fromOffset(sideX, centerY)
            mobilePhoneBasePosition = mobileDock.Position
            if mobilePhoneDragged then
                task.delay(0.18, function() mobilePhoneDragged = false end)
            end
        end
        mobilePhoneDragging = false
    end
end))

-- Scope monitor and compact shortcuts
local scopePanel = ssFrame(root, 340, 104, 10, 50, T.FrameLight, 8)
ssStroke(scopePanel, T.FrameDark, 1)
ssLabel(scopePanel, "RF // FREQUENCY MONITOR", 10, 3, 200, 12, T.Muted, 8)
ssFrame(scopePanel, 18, 6, 312, 7, T.PinkHot, 3)
local scope = ssFrame(scopePanel, 324, 64, 8, 17, T.GreenScreenDark, 5)
ssStroke(scope, T.GreenScreenDark, 1)
for x = 1, 7 do local line = ssFrame(scope, 1, 64, x * 324 / 8, 0, T.LimeActive); line.BackgroundTransparency = 0.88 end
for y = 1, 3 do local line = ssFrame(scope, 324, 1, 0, y * 16, T.LimeActive); line.BackgroundTransparency = 0.88 end
local scopePoints = {}
for i = 1, 38 do
    local seg = ssFrame(scope, 7, 2, 0, 0, T.LimeActive, 2)
    seg.ZIndex = 4
    scopePoints[i] = seg
end
ssLabel(scopePanel, "LVL", 8, 88, 40, 12, T.Muted, 7)
ssLabel(scopePanel, "ACTIVE MODULES", 220, 88, 112, 12, T.Muted, 7, Enum.Font.Code, Enum.TextXAlignment.Right)

local gauge = ssFrame(root, 192, 104, 358, 50, T.FrameLight, 8)
ssStroke(gauge, T.FrameDark, 1)
local quickNames = {"Silent Aim", "ESP", "Movement"}
local quickShort = {"AIM", "ESP", "MOVE"}
local quickButtons = {}
for i, pageName in ipairs(quickNames) do
    local x = 10 + (i - 1) * 62
    local b = ssButton(gauge, 48, 48, x, 9, T.White, 24, "")
    local inner = ssFrame(b, 34, 34, 7, 7, T.CharcoalFace, 17)
    ssFrame(inner, 16, 6, 9, 5, T.White, 4).BackgroundTransparency = 0.55
    ssLabel(gauge, quickShort[i], x - 6, 59, 60, 10, T.Muted, 8, Enum.Font.Code, Enum.TextXAlignment.Center)
    quickButtons[pageName] = b
end
local signal = ssButton(gauge, 172, 22, 10, 76, T.GreenScreenDark, 5, "SIGNAL READY")
signal.TextColor3 = T.LimeActive
signal.TextSize = 10

-- Dial strip
local dial = ssFrame(root, W - 20, 46, 10, 160, T.FrameLight, 8)
ssStroke(dial, T.FrameDark, 1)
local dialDots = {}
for i, x in ipairs({12, 52, W - 114, W - 64}) do
    local d = ssFrame(dial, 32, 32, x, 7, T.CreamMain, 16)
    ssStroke(d, T.Ink, 1)
    ssFrame(d, 2, 12, 15, 4, T.PinkHot, 1)
    dialDots[i] = d
end
local read = ssFrame(dial, W - 212, 34, 96, 6, T.GreenScreenDark, 5)
ssStroke(read, T.GreenScreenDark, 1)
local readText = ssLabel(read, "[ SWAN FEATURES ]  //  LIVE CONTROL", 8, 0, W - 242, 34, T.LimeActive, 9, Enum.Font.Code)

-- Main body
local BODY_Y, BODY_H = 212, 390
local left = Instance.new("Frame")
left.Size = UDim2.fromOffset(170, BODY_H)
left.Position = UDim2.fromOffset(10, BODY_Y)
left.BackgroundTransparency = 1
left.Parent = root
local nav = ssFrame(left, 170, 138, 0, 0, T.FrameLight, 8)
ssStroke(nav, T.FrameDark, 1)
local navLcd = ssFrame(nav, 158, 126, 6, 6, T.GreenScreenDark, 5)
ssLabel(navLcd, "SELECT // MODULE", 8, 2, 142, 12, T.LimeActive, 8)
local navScroll = Instance.new("ScrollingFrame")
navScroll.Size = UDim2.new(1, -8, 1, -20)
navScroll.Position = UDim2.fromOffset(4, 18)
navScroll.BackgroundTransparency = 1
navScroll.BorderSizePixel = 0
navScroll.ScrollBarThickness = 3
navScroll.ScrollBarImageColor3 = T.LimeActive
navScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
navScroll.CanvasSize = UDim2.new()
navScroll.Parent = navLcd
local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 3)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Parent = navScroll
local navRows, navTexts = {}, {}

local moduleInfo = ssFrame(left, 170, 32, 0, 146, T.FrameLight, 8)
ssStroke(moduleInfo, T.FrameDark, 1)
local moduleInfoText = ssLabel(moduleInfo, "11 SWAN MODULES // READY", 8, 1, 154, 30, T.Ink, 8, Enum.Font.Code)

-- Rainbow CD player, styled after the compact pastel music deck reference.
local cd = ssFrame(left, 170, 206, 0, 184, T.FrameLight, 9)
ssStroke(cd, T.FrameDark, 1)
ssLabel(cd, "CD-01", 8, 3, 72, 12, T.Muted, 8, Enum.Font.Code)
local cdStatusPill = ssFrame(cd, 21, 5, 141, 6, T.PinkHot, 3)

local disc = ssFrame(cd, 84, 84, 43, 20, T.CreamMain, 42)
disc.ClipsDescendants = true
local discRainbow = Instance.new("UIGradient")
discRainbow.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(174, 225, 112)),
    ColorSequenceKeypoint.new(0.18, Color3.fromRGB(238, 232, 139)),
    ColorSequenceKeypoint.new(0.38, Color3.fromRGB(244, 157, 202)),
    ColorSequenceKeypoint.new(0.58, Color3.fromRGB(166, 205, 245)),
    ColorSequenceKeypoint.new(0.78, Color3.fromRGB(181, 232, 150)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(174, 225, 112))
})
discRainbow.Rotation = 28
discRainbow.Parent = disc
ssStroke(disc, T.FrameDark, 1.5)

-- Pearly reflection streaks travel with the spinning disc.
local discShine = ssFrame(disc, 19, 96, 32.5, -6, T.White, 10)
discShine.Rotation = 42
discShine.BackgroundTransparency = 0.78
local discShineGradient = Instance.new("UIGradient")
discShineGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(0.45, 0.3),
    NumberSequenceKeypoint.new(1, 1)
})
discShineGradient.Rotation = 90
discShineGradient.Parent = discShine

local ring = ssFrame(disc, 33, 33, 25.5, 25.5, Color3.fromRGB(242, 240, 224), 17)
ssStroke(ring, Color3.fromRGB(255, 255, 255), 1.5)
local hole = ssFrame(disc, 13, 13, 35.5, 35.5, Color3.fromRGB(194, 190, 172), 7)
ssStroke(hole, Color3.fromRGB(255, 255, 255), 1)

local cdLcd = ssFrame(cd, 158, 48, 6, 112, T.GreenScreenDark, 5)
ssStroke(cdLcd, Color3.fromRGB(90, 130, 55), 1)
local cdTrackText = ssLabel(cdLcd, ">  [Double-Barrel SG]\n    Default", 7, 1, 146, 46, T.LimeActive, 9, Enum.Font.Code)

local cdPrev = ssButton(cd, 30, 24, 7, 168, T.FrameLight, 12, "|<")
local cdPlay = ssButton(cd, 30, 24, 47, 168, T.PinkHot, 12, ">")
local cdNext = ssButton(cd, 30, 24, 87, 168, T.FrameLight, 12, ">|")
local cdMode = ssButton(cd, 30, 24, 127, 168, T.FrameLight, 12, "[]")
cdPlay.TextColor3 = T.White
cdMode.TextColor3 = T.Ink

local cdTracks = {"[Double-Barrel SG]", "[Revolver]", "[Tactical SG]", "[Shotgun]"}
local cdTrackIndex = 1
local cdPlaying = true
local function refreshCDTrack()
    cdTrackText.Text = ">  " .. cdTracks[cdTrackIndex] .. "\n    Default"
end
cdPrev.MouseButton1Click:Connect(function()
    cdTrackIndex = ((cdTrackIndex - 2) % #cdTracks) + 1
    refreshCDTrack()
end)
cdNext.MouseButton1Click:Connect(function()
    cdTrackIndex = (cdTrackIndex % #cdTracks) + 1
    refreshCDTrack()
end)
cdPlay.MouseButton1Click:Connect(function()
    cdPlaying = not cdPlaying
    cdPlay.Text = cdPlaying and ">" or "||"
    cdPlay.BackgroundColor3 = cdPlaying and T.PinkHot or T.FrameDark
end)
cdMode.MouseButton1Click:Connect(function()
    cdTrackText.Text = cdTrackText.Text:find("LOOP", 1, true) and (">  " .. cdTracks[cdTrackIndex] .. "\n    Default") or (">  " .. cdTracks[cdTrackIndex] .. "\n    LOOP")
end)

local rightX = 186
local rightW = W - 10 - rightX
local right = ssFrame(root, rightW, BODY_H, rightX, BODY_Y, T.CreamMain, 8)
ssStroke(right, T.FrameDark, 1)
local titleBar = ssFrame(right, rightW - 12, 18, 6, 6, T.HeaderBg, 4)
ssStroke(titleBar, T.FrameDark, 1)
ssFrame(titleBar, 6, 6, 6, 6, T.PinkHot, 3)
ssFrame(titleBar, 6, 6, 16, 6, T.OliveAccent, 3)
ssFrame(titleBar, 6, 6, 26, 6, T.FrameDark, 3)
ssLabel(titleBar, "ayesha // module.exe", 40, 0, 200, 18, T.Muted, 8)
local pageHead = ssLabel(right, "SILENT AIM", 14, 28, 260, 24, T.Ink, 18, Enum.Font.GothamBold)
local pageSub = ssLabel(right, "// SWAN FEATURE CONTROLS", 14, 51, 260, 16, T.PinkHot, 10, Enum.Font.GothamBold)
local stamp = ssFrame(right, 48, 48, rightW - 62, 28, T.CreamMain, 24)
ssStroke(stamp, T.PinkHot, 2)
local stampText = ssLabel(stamp, "LIVE", 0, 0, 48, 48, T.PinkHot, 10, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
local filterRow = ssFrame(right, rightW - 12, 26, 6, 78, T.RowBeige, 6)
ssStroke(filterRow, T.FrameDark, 1)
ssLabel(filterRow, "FIND", 8, 0, 34, 26, T.OliveAccent, 9)
local filter = Instance.new("TextBox")
filter.Size = UDim2.new(1, -50, 1, -4)
filter.Position = UDim2.fromOffset(44, 2)
filter.BackgroundTransparency = 1
filter.Text = ""
filter.PlaceholderText = "search controls..."
filter.PlaceholderColor3 = T.Muted
filter.TextColor3 = T.Ink
filter.TextSize = 10
filter.Font = Enum.Font.Code
filter.TextXAlignment = Enum.TextXAlignment.Left
filter.ClearTextOnFocus = false
filter.Parent = filterRow
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -12, 1, -122)
list.Position = UDim2.fromOffset(6, 112)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = T.OliveAccent
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.Parent = right
local listPad = Instance.new("UIPadding")
listPad.PaddingRight = UDim.new(0, 5)
listPad.PaddingBottom = UDim.new(0, 5)
listPad.Parent = list
local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = list

local close = ssButton(root, W - 20, 24, 10, H - 34, T.KillBeige, 8, "CLOSE UI")
close.TextSize = 10
close.MouseButton1Click:Connect(function() showSoftUI(false) end)
ssLabel(root, "ayesha.skin // swan feature build", 20, H - 34, 190, 24, T.Muted, 8)

local pageNames = {"Silent Aim", "Camlock", "Zoomrate", "ESP", "Whitelist", "Fog", "Hitbox", "Triggerbot", "Visuals", "Avatar", "Movement"}
local pageCodes = {
    ["Silent Aim"]="AIM", Camlock="CAM", Zoomrate="ZOOM", ESP="ESP", Whitelist="WL",
    Fog="FOG", Hitbox="HBOX", Triggerbot="TRIG", Visuals="VIS", Avatar="AV", Movement="MOVE"
}
local activePage = "Silent Aim"
local expandedDropdown = nil
local activeKeyCapture = nil
local controlSerial = 0

local function makeSpec(kind, name, getter, setter, extra)
    local spec = extra or {}
    spec.kind, spec.name, spec.get, spec.set = kind, name, getter, setter
    return spec
end

local specs = {
    ["Silent Aim"] = {
        makeSpec("toggle", "Silent Aim", function() return _G.SilentAimEnabled end, function(v) _G.SilentAimEnabled = v end),
        makeSpec("toggle", "Show FOV", function() return _G.ShowFOV end, function(v) _G.ShowFOV = v end),
        makeSpec("toggle", "Revolver Bypass", function() return _G.RevolverBypass end, function(v) _G.RevolverBypass = v end),
        makeSpec("toggle", "Wall Check", function() return _G.WallCheck end, function(v) _G.WallCheck = v end),
        makeSpec("toggle", "Knock Check", function() return _G.KnockCheck end, function(v) _G.KnockCheck = v end),
        makeSpec("slider", "FOV Radius", function() return _G.FOV_RADIUS end, function(v) _G.FOV_RADIUS = v end, {min=10,max=1000}),
        makeSpec("slider", "Bullet Spread", function() return _G.BulletSpreadAmount end, function(v) _G.BulletSpreadAmount = v end, {min=0,max=100}),
        makeSpec("dropdown", "Hit Part", function() return aimPart end, function(v) aimPart = v end, {options=AllHitPartOptions}),
    },
    Camlock = {
        makeSpec("toggle", "Camlock", function() return _G.CamlockEnabled end, function(v) _G.CamlockEnabled=v; if not v and DisableCamlock then DisableCamlock() end end),
        makeSpec("toggle", "Auto Toggle", function() return _G.CamlockAutoToggle end, function(v) _G.CamlockAutoToggle=v end),
        makeSpec("toggle", "Use RMB", function() return _G.CamlockUseRMB end, function(v) _G.CamlockUseRMB=v end),
        makeSpec("keybind", "Toggle Key", function() return _G.CamlockToggleKey end, function(v) _G.CamlockToggleKey=v end),
        makeSpec("dropdown", "Mode", function() return _G.CamlockMode end, function(v) _G.CamlockMode=v; if DisableCamlock then DisableCamlock() end end, {options={"Hold","Toggle"}}),
        makeSpec("dropdown", "Hit Part", function() return _G.CamlockHitPart end, function(v) _G.CamlockHitPart=v end, {options=AllHitPartOptions}),
        makeSpec("dropdown", "Closest Point Mode", function() return _G.CamlockClosestPointMode end, function(v) _G.CamlockClosestPointMode=v end, {options={"Default","Basic"}}),
        makeSpec("slider", "Closest Point Scale", function() return _G.CamlockClosestPointScale end, function(v) _G.CamlockClosestPointScale=v end, {min=0,max=1,float=true}),
        makeSpec("slider", "FOV Radius", function() return _G.CamlockFOVRadius end, function(v) _G.CamlockFOVRadius=v end, {min=0,max=1000}),
        makeSpec("slider", "Max Distance", function() return _G.CamlockMaxDistance end, function(v) _G.CamlockMaxDistance=v end, {min=0,max=100000}),
        makeSpec("dropdown", "Easing Style", function() return _G.CamlockEasingStyle end, function(v) _G.CamlockEasingStyle=v end, {options={"Linear","Quad","Sine","Back","Elastic","Bounce"}}),
        makeSpec("dropdown", "Easing Direction", function() return _G.CamlockEasingDirection end, function(v) _G.CamlockEasingDirection=v end, {options={"In","Out","InOut"}}),
        makeSpec("slider", "Smoothness", function() return _G.CamlockSmoothness end, function(v) _G.CamlockSmoothness=v end, {min=0,max=1,float=true}),
        makeSpec("toggle", "Pull Strength", function() return _G.CamlockPullStrengthEnabled end, function(v) _G.CamlockPullStrengthEnabled=v end),
        makeSpec("slider", "Pull Base", function() return _G.CamlockPullStrengthBaseValue end, function(v) _G.CamlockPullStrengthBaseValue=v end, {min=0,max=.2,float=true}),
        makeSpec("slider", "Pull Move", function() return _G.CamlockPullStrengthMoveValue end, function(v) _G.CamlockPullStrengthMoveValue=v end, {min=0,max=.2,float=true}),
        makeSpec("toggle", "Prediction", function() return _G.CamlockPredictionEnabled end, function(v) _G.CamlockPredictionEnabled=v end),
        makeSpec("slider", "Prediction X", function() return _G.CamlockPredictionX end, function(v) _G.CamlockPredictionX=v end, {min=0,max=.1,float=true}),
        makeSpec("slider", "Prediction Y", function() return _G.CamlockPredictionY end, function(v) _G.CamlockPredictionY=v end, {min=0,max=.1,float=true}),
        makeSpec("slider", "Prediction Z", function() return _G.CamlockPredictionZ end, function(v) _G.CamlockPredictionZ=v end, {min=0,max=.1,float=true}),
        makeSpec("toggle", "ForceField Check", function() return _G.CamlockConditionsForceField end, function(v) _G.CamlockConditionsForceField=v end),
        makeSpec("toggle", "Visibility Check", function() return _G.CamlockConditionsVisible end, function(v) _G.CamlockConditionsVisible=v end),
        makeSpec("toggle", "Carried Check", function() return _G.CamlockConditionsCarried end, function(v) _G.CamlockConditionsCarried=v end),
        makeSpec("toggle", "Knocked Check", function() return _G.CamlockConditionsKnocked end, function(v) _G.CamlockConditionsKnocked=v end),
        makeSpec("toggle", "Self KO Check", function() return _G.CamlockConditionsSelfKnocked end, function(v) _G.CamlockConditionsSelfKnocked=v end),
    },
    Zoomrate = {
        makeSpec("toggle", "Zoomrate", function() return _G.ZoomRateEnabled end, function(v) _G.ZoomRateEnabled=v end),
        makeSpec("toggle", "Only When Camlocked", function() return _G.ZoomOnlyWhenCamlocked end, function(v) _G.ZoomOnlyWhenCamlocked=v end),
        makeSpec("slider", "Zoom Speed", function() return _G.ZoomSpeed end, function(v) _G.ZoomSpeed=v end, {min=1,max=30}),
        makeSpec("slider", "Zoom Min", function() return _G.ZoomMin end, function(v) _G.ZoomMin=v end, {min=1,max=20}),
        makeSpec("slider", "Zoom Max", function() return _G.ZoomMax end, function(v) _G.ZoomMax=v end, {min=5,max=50}),
        makeSpec("slider", "Stay Min", function() return _G.ZoomStayMin end, function(v) _G.ZoomStayMin=v end, {min=.1,max=3,float=true}),
        makeSpec("slider", "Stay Max", function() return _G.ZoomStayMax end, function(v) _G.ZoomStayMax=v end, {min=.1,max=3,float=true}),
        makeSpec("slider", "Frequency", function() return _G.ZoomFrequency end, function(v) _G.ZoomFrequency=v end, {min=.5,max=10,float=true}),
    },
    ESP = {
        makeSpec("toggle", "ESP Enabled", function() return _G.ESPEnabled end, function(v) _G.ESPEnabled=v end),
        makeSpec("toggle", "Player Boxes", function() return _G.ESPBoxes end, function(v) _G.ESPBoxes=v end),
        makeSpec("toggle", "Names & Distance", function() return _G.ESPNames end, function(v) _G.ESPNames=v end),
        makeSpec("toggle", "Health Bar", function() return _G.ESPHealth end, function(v) _G.ESPHealth=v end),
        makeSpec("toggle", "Highlight", function() return _G.ESPHighlight end, function(v) _G.ESPHighlight=v end),
    },
    Whitelist = {
        makeSpec("players", "Server Players", function() return true end, function() end),
    },
    Fog = {
        makeSpec("toggle", "Fog Enabled", function() return _G.FogEnabled end, function(v) _G.FogEnabled=v; applyFog() end),
        makeSpec("slider", "Fog Start", function() return _G.FogStart end, function(v) _G.FogStart=v; applyFog() end, {min=0,max=400}),
        makeSpec("slider", "Fog End", function() return _G.FogEnd end, function(v) _G.FogEnd=v; applyFog() end, {min=10,max=900}),
        makeSpec("slider", "Fog Red", function() return _G.FogColorR end, function(v) _G.FogColorR=v; applyFog() end, {min=0,max=255}),
        makeSpec("slider", "Fog Green", function() return _G.FogColorG end, function(v) _G.FogColorG=v; applyFog() end, {min=0,max=255}),
        makeSpec("slider", "Fog Blue", function() return _G.FogColorB end, function(v) _G.FogColorB=v; applyFog() end, {min=0,max=255}),
    },
    Hitbox = {
        makeSpec("toggle", "Hitbox Expander", function() return _G.HitboxExpEnabled end, function(v) _G.HitboxExpEnabled=v; if not v then restoreHitboxes() end end),
        makeSpec("toggle", "Show Hitbox", function() return _G.HitboxVisible end, function(v) _G.HitboxVisible=v end),
        makeSpec("slider", "Hitbox Multiplier", function() return _G.HitboxSizeMult end, function(v) _G.HitboxSizeMult=v end, {min=1,max=10,float=true}),
        makeSpec("dropdown", "Hitbox Part", function() return _G.HitboxPart end, function(v) _G.HitboxPart=v end, {options=HitboxPartOptions}),
    },
    Triggerbot = {
        makeSpec("toggle", "Triggerbot", function() return _G.TriggerbotEnabled end, function(v) _G.TriggerbotEnabled=v end),
        makeSpec("toggle", "Knock Check", function() return _G.TriggerbotKnockCheck end, function(v) _G.TriggerbotKnockCheck=v end),
        makeSpec("toggle", "Team Check", function() return _G.TriggerbotTeamCheck end, function(v) _G.TriggerbotTeamCheck=v end),
        makeSpec("slider", "Trigger Delay", function() return _G.TriggerbotDelay end, function(v) _G.TriggerbotDelay=v end, {min=.01,max=.5,float=true}),
    },
    Visuals = {
        makeSpec("toggle", "Custom Camera FOV", function() return _G.CamFOVEnabled end, function(v) _G.CamFOVEnabled=v; if not v then cam.FieldOfView=defaultCamFOV end end),
        makeSpec("slider", "Camera FOV", function() return _G.CamFOV end, function(v) _G.CamFOV=v; if _G.CamFOVEnabled then cam.FieldOfView=v end end, {min=40,max=120}),
        makeSpec("action", "Reset Camera FOV & Fog", function() return true end, function()
            _G.CamFOVEnabled=false; _G.CamFOV=defaultCamFOV; cam.FieldOfView=defaultCamFOV
            _G.FogEnabled=false; applyFog()
        end),
    },
    Avatar = {
        makeSpec("textbox", "Avatar Username / User ID", function() return _G.AvatarUserInput or "" end, function(v) _G.AvatarUserInput=v end),
        makeSpec("action", "Apply Avatar", function() return true end, function()
            local ok, message = CH.applyUsername(_G.AvatarUserInput)
            if not ok then warn("[SoftSignal Avatar] " .. tostring(message)) end
        end),
        makeSpec("toggle", "Headless Mode", function() return _G.AvatarHeadless == true end, function(v) CH.setHeadless(v) end),
        makeSpec("toggle", "Korblox Leg", function() return _G.AvatarKorblox == true end, function(v) CH.setKorblox(v) end),
        makeSpec("slider", "Body Scale %", function() return (tonumber(_G.AvatarScaleValue) or 1) * 100 end, function(v) CH.setScale(v / 100) end, {min=50,max=150}),
        makeSpec("action", "Reapply Character", function() return true end, function() CH.reapply() end),
        makeSpec("textbox", "Accessory Asset ID", function() return _G.AvatarAccessoryInput or "" end, function(v) _G.AvatarAccessoryInput=v end),
        makeSpec("action", "Add Accessory", function() return true end, function()
            local ok, message = CH.addAccessory(_G.AvatarAccessoryInput)
            if not ok then warn("[SoftSignal Avatar] " .. tostring(message)) end
        end),
        makeSpec("action", "Remove Added Accessories", function() return true end, function() CH.clearAccessories() end),
        makeSpec("textbox", "Face Asset ID", function() return _G.AvatarFaceInput or "" end, function(v) _G.AvatarFaceInput=v end),
        makeSpec("action", "Apply Face", function() return true end, function()
            local ok, message = CH.setFace(_G.AvatarFaceInput)
            if not ok then warn("[SoftSignal Avatar] " .. tostring(message)) end
        end),
    },
    Movement = {
        makeSpec("toggle", "Speed", function() return _G.MovementSpeedEnabled end, function(v) _G.MovementSpeedEnabled=v; applyMovementSettings() end),
        makeSpec("slider", "Walk Speed", function() return _G.MovementSpeed end, function(v) _G.MovementSpeed=v; if _G.MovementSpeedEnabled then applyMovementSettings() end end, {min=16,max=10000}),
        makeSpec("keybind", "Speed Key", function() return _G.MovementSpeedToggleKey end, function(v) _G.MovementSpeedToggleKey=v end),
        makeSpec("toggle", "High Jump", function() return _G.HighJumpEnabled end, function(v) _G.HighJumpEnabled=v; applyMovementSettings() end),
        makeSpec("slider", "Jump Power", function() return _G.HighJumpPower end, function(v) _G.HighJumpPower=v; if _G.HighJumpEnabled then applyMovementSettings() end end, {min=50,max=1000}),
    }
}

local function clearSoftList()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("GuiObject") then child:Destroy() end
    end
end

local function softRow(height)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -2, 0, height)
    frame.BackgroundColor3 = T.RowBeige
    frame.BorderSizePixel = 0
    frame.Parent = list
    ssCorner(frame, 6)
    ssStroke(frame, T.FrameDark, 1, 0.55)
    return frame
end

local function addToggle(spec)
    local value = spec.get() and true or false
    local row = softRow(34)
    ssLabel(row, spec.name, 9, 0, 220, 34, T.Ink, 10, Enum.Font.GothamBold)
    local btn = ssButton(row, 72, 24, rightW - 94, 5, value and T.PinkHot or T.FrameLight, 12, value and "ON" or "OFF")
    btn.TextColor3 = value and T.White or T.Ink
    btn.MouseButton1Click:Connect(function()
        spec.set(not (spec.get() and true or false))
        task.defer(function() if root.Parent then renderSoftPage() end end)
    end)
end

local function addSlider(spec)
    local current = tonumber(spec.get()) or spec.min
    local minVal, maxVal = spec.min, spec.max
    local row = softRow(48)
    local valueText = ssLabel(row, "", 9, 1, rightW - 24, 16, T.Ink, 9, Enum.Font.GothamBold)
    local function fmt(v)
        if spec.float then return string.format("%.3f", v) end
        return tostring(math.floor(v + 0.5))
    end
    valueText.Text = spec.name .. ": " .. fmt(current)
    local track = ssButton(row, rightW - 28, 9, 10, 29, T.PinkTrack, 5, "")
    track.BorderSizePixel = 0
    local pct = math.clamp((current - minVal) / math.max(maxVal - minVal, 0.000001), 0, 1)
    local fill = ssFrame(track, math.max(2, math.floor((rightW - 28) * pct)), 9, 0, 0, T.PinkHot, 5)
    fill.ZIndex = track.ZIndex + 1
    local knob = ssFrame(track, 13, 13, math.floor((rightW - 28) * pct) - 6, -2, T.OliveAccent, 7)
    knob.ZIndex = track.ZIndex + 2
    local dragging = false
    local function setFromX(x)
        if not track.Parent then return end
        local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = minVal + (maxVal - minVal) * rel
        if not spec.float then val = math.floor(val + 0.5) end
        valueText.Text = spec.name .. ": " .. fmt(val)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, -6, 0.5, -6)
        spec.set(val)
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    local changedConn, endedConn
    changedConn = UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    endedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    row.Destroying:Connect(function()
        if changedConn then changedConn:Disconnect() end
        if endedConn then endedConn:Disconnect() end
    end)
end

local function addDropdown(spec, key)
    local options = spec.options or {}
    local opened = expandedDropdown == key
    local optionHeight = opened and (#options * 22) or 0
    local row = softRow(38 + optionHeight)
    ssLabel(row, spec.name, 9, 0, 118, 34, T.Ink, 9, Enum.Font.GothamBold)
    local selectBtn = ssButton(row, rightW - 150, 26, 126, 4, T.White, 5, tostring(spec.get()))
    selectBtn.TextSize = 9
    selectBtn.MouseButton1Click:Connect(function()
        expandedDropdown = (expandedDropdown == key) and nil or key
        renderSoftPage()
    end)
    if opened then
        for index, option in ipairs(options) do
            local opt = ssButton(row, rightW - 28, 20, 10, 34 + (index - 1) * 22, tostring(spec.get()) == tostring(option) and T.PinkTrack or T.White, 4, tostring(option))
            opt.TextSize = 9
            opt.MouseButton1Click:Connect(function()
                spec.set(option)
                expandedDropdown = nil
                renderSoftPage()
            end)
        end
    end
end

local function addKeybind(spec, key)
    local row = softRow(36)
    ssLabel(row, spec.name, 9, 0, 150, 36, T.Ink, 9, Enum.Font.GothamBold)
    local b = ssButton(row, 92, 24, rightW - 120, 6, T.White, 5, "[" .. tostring(spec.get()) .. "]")
    b.TextSize = 9
    b.MouseButton1Click:Connect(function()
        activeKeyCapture = {spec=spec,button=b}
        _G.SoftSignalPickingKey = true
        b.Text = "PRESS KEY"
    end)
end

local function addTextBox(spec)
    local row = softRow(54)
    ssLabel(row, spec.name, 9, 1, rightW - 24, 16, T.Ink, 9, Enum.Font.GothamBold)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -18, 0, 26)
    box.Position = UDim2.fromOffset(9, 22)
    box.BackgroundColor3 = T.White
    box.BorderSizePixel = 0
    box.Text = tostring(spec.get() or "")
    box.PlaceholderText = "Enter User ID or Username..."
    box.PlaceholderColor3 = T.Muted
    box.TextColor3 = T.Ink
    box.TextSize = 10
    box.Font = Enum.Font.Code
    box.ClearTextOnFocus = false
    box.Parent = row
    ssCorner(box, 5); ssStroke(box, T.FrameDark, 1)
    box:GetPropertyChangedSignal("Text"):Connect(function() spec.set(box.Text) end)
end

local function addAction(spec)
    local row = softRow(34)
    local b = ssButton(row, rightW - 20, 24, 10, 5, T.PinkHot, 6, spec.name)
    b.TextColor3 = T.White
    b.MouseButton1Click:Connect(function() spec.set() end)
end

local function addPlayers(spec)
    local count = 0
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= Player then
            count += 1
            local isOn = _G.Whitelist[target.UserId] == true
            local row = softRow(32)
            ssLabel(row, target.DisplayName .. "  @" .. target.Name, 8, 0, rightW - 116, 32, T.Ink, 8, Enum.Font.GothamBold)
            local b = ssButton(row, 82, 22, rightW - 94, 5, isOn and T.PinkHot or T.White, 5, isOn and "WHITELIST" or "ALLOW")
            b.TextColor3 = isOn and T.White or T.Ink
            b.TextSize = 8
            b.MouseButton1Click:Connect(function()
                if _G.Whitelist[target.UserId] then _G.Whitelist[target.UserId] = nil else _G.Whitelist[target.UserId] = true end
                renderSoftPage()
            end)
        end
    end
    if count == 0 then
        local row = softRow(34)
        ssLabel(row, "No other players in this server.", 9, 0, rightW - 22, 34, T.Muted, 9, Enum.Font.Code)
    end
    local refresh = softRow(34)
    local refreshBtn = ssButton(refresh, rightW - 20, 24, 10, 5, T.FrameLight, 6, "REFRESH PLAYER LIST")
    refreshBtn.MouseButton1Click:Connect(renderSoftPage)
end

function renderSoftPage()
    if not list.Parent then return end
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("GuiObject") and child ~= listLayout and child ~= listPad then child:Destroy() end
    end
    local q = string.lower(filter.Text or "")
    local count = 0
    for index, spec in ipairs(specs[activePage] or {}) do
        if spec.kind == "players" then
            if q == "" or string.find(string.lower(spec.name), q, 1, true) then addPlayers(spec); count += 1 end
        elseif q == "" or string.find(string.lower(spec.name), q, 1, true) then
            count += 1
            local key = activePage .. "_" .. tostring(index)
            if spec.kind == "toggle" then addToggle(spec)
            elseif spec.kind == "slider" then addSlider(spec)
            elseif spec.kind == "dropdown" then addDropdown(spec, key)
            elseif spec.kind == "keybind" then addKeybind(spec, key)
            elseif spec.kind == "textbox" then addTextBox(spec)
            elseif spec.kind == "action" then addAction(spec)
            end
        end
    end
    if count == 0 then
        local row = softRow(40)
        ssLabel(row, "No matching controls.", 9, 0, rightW - 22, 40, T.Muted, 9, Enum.Font.Code)
    end
end

local function switchSoftPage(name)
    if not specs[name] then return end
    activePage = name
    expandedDropdown = nil
    pageHead.Text = string.upper(name)
    pageSub.Text = "// SWAN FEATURE CONTROLS // " .. pageCodes[name]
    stampText.Text = pageCodes[name]
    for _, pageName in ipairs(pageNames) do
        local row = navRows[pageName]
        if row then
            local active = pageName == name
            row.BackgroundColor3 = active and T.LimeActive or T.GreenScreenDark
            navTexts[pageName].TextColor3 = active and T.Ink or T.White
        end
    end
    renderSoftPage()
end

for index, name in ipairs(pageNames) do
    local row = ssButton(navScroll, 148, 24, 0, 0, T.GreenScreenDark, 4, "")
    row.LayoutOrder = index
    row.Size = UDim2.new(1, -2, 0, 24)
    local icon = ssFrame(row, 16, 16, 5, 4, T.PinkHot, 4)
    ssFrame(icon, 3, 4, 4, 5, T.White, 1)
    ssFrame(icon, 3, 4, 9, 5, T.White, 1)
    local label = ssLabel(row, string.upper(name), 28, 0, 112, 24, T.White, 9, Enum.Font.GothamBold)
    navRows[name], navTexts[name] = row, label
    row.MouseButton1Click:Connect(function() switchSoftPage(name) end)
end

for pageName, button in pairs(quickButtons) do
    button.MouseButton1Click:Connect(function() switchSoftPage(pageName) end)
end

filter:GetPropertyChangedSignal("Text"):Connect(renderSoftPage)
local keyCaptureConnection = UserInputService.InputBegan:Connect(function(input)
    if not activeKeyCapture or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if input.KeyCode == Enum.KeyCode.Unknown or input.KeyCode == Enum.KeyCode.Escape then
        activeKeyCapture = nil
        _G.SoftSignalPickingKey = false
        renderSoftPage()
        return
    end
    local picked = input.KeyCode.Name
    local record = activeKeyCapture
    activeKeyCapture = nil
    _G.SoftSignalPickingKey = false
    record.spec.set(picked)
    task.defer(renderSoftPage)
end)
SoftSignalUI.Destroying:Connect(function()
    if keyCaptureConnection then keyCaptureConnection:Disconnect() end
    _G.SoftSignalMainFrame = nil
    _G.SoftSignalHeart = nil
    _G.SoftSignalMobileDock = nil
end)

trackConn(Players.PlayerAdded:Connect(function()
    if activePage == "Whitelist" then task.defer(renderSoftPage) end
end))
trackConn(Players.PlayerRemoving:Connect(function()
    if activePage == "Whitelist" then task.defer(renderSoftPage) end
end))

switchSoftPage("Silent Aim")

-- Live scope animation and small dial movement
trackConn(RunService.RenderStepped:Connect(function(dt)
    if not SoftSignalUI.Parent then return end
    local t = os.clock()
    if root.Visible then
        local previousX, previousY = 0, 32
        for i, seg in ipairs(scopePoints) do
            local x = (i - 1) * 324 / (#scopePoints - 1)
            local n = (i - 1) / (#scopePoints - 1)
            local y = 32 + (math.sin(n * math.pi * 3 + t * 2.4) * 18) + (math.sin(n * math.pi * 7 - t * 3.1) * 7)
            local dx, dy = x - previousX, y - previousY
            local length = math.sqrt(dx * dx + dy * dy)
            seg.Size = UDim2.fromOffset(length + 2, 2)
            seg.Position = UDim2.fromOffset((x + previousX) / 2, (y + previousY) / 2)
            seg.Rotation = math.deg(math.atan2(dy, dx))
            previousX, previousY = x, y
        end
        if cdPlaying then
            disc.Rotation = (t * 68) % 360
            discRainbow.Rotation = (28 + t * 24) % 360
        end
        cdStatusPill.BackgroundColor3 = T.PinkHot:Lerp(Color3.fromRGB(181, 220, 104), (math.sin(t * 3) + 1) / 2)
        for i, d in ipairs(dialDots) do d.Rotation = (i % 2 == 0 and t * 24 or -t * 16) % 360 end
        readText.Text = string.format("[ SWAN FEATURES ]  //  %02d MODULES READY", #pageNames)
    end
    if mobileDock.Visible and not mobilePhoneDragging then
        mobileDock.Position = UDim2.new(
            mobilePhoneBasePosition.X.Scale,
            mobilePhoneBasePosition.X.Offset,
            mobilePhoneBasePosition.Y.Scale,
            mobilePhoneBasePosition.Y.Offset + math.sin(t * 2.4) * 5
        )
        mobileDock.Rotation = math.sin(t * 1.6) * 1.6
        local glow = (math.sin(t * 3.0) + 1) / 2
        phoneStatus.BackgroundColor3 = T.PinkTrack:Lerp(T.PinkHot, glow)
        phoneCameraDot.BackgroundColor3 = Color3.fromRGB(176, 188, 164):Lerp(Color3.fromRGB(222, 235, 185), glow)
    elseif not mobileDock.Visible then
        mobileDock.Rotation = 0
    end
end))
