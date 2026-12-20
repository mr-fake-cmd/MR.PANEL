-- MR.PANEL >_   BY JARIF (F4K3) 
-- 2.4 VERSION

local Players            = game:GetService("Players")
local RunService         = game:GetService("RunService")
local TweenService       = game:GetService("TweenService")
local UserInputService   = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")

local lp = Players.LocalPlayer

local function getGuiParent()
	local ok, gethuiFn = pcall(function()
		return gethui
	end)
	if ok and type(gethuiFn) == "function" then
		local hOk, hui = pcall(gethuiFn)
		if hOk and hui then
			return hui
		end
	end

	local cgOk, cg = pcall(function()
		return game:GetService("CoreGui")
	end)
	if cgOk and cg then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = cg
			f:Destroy()
		end)
		if testOk then
			return cg
		end
	end

	return lp:WaitForChild("PlayerGui")
end

-- =========================================================================
-- 1. STEALTH CYBER HUD UI LAYER
-- =========================================================================
local StealthUI = {}

local guiParent = getGuiParent()

local oldGui = guiParent:FindFirstChild("JarifStealthHUD") or guiParent:FindFirstChild("MR.PANEL >_")
if oldGui then
	oldGui:Destroy()
end

local MainGui = Instance.new("ScreenGui")
MainGui.Name = "MR.PANEL >_"
MainGui.ResetOnSpawn = false
MainGui.DisplayOrder = 999
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MainGui.Parent = guiParent

local PALETTE = {
	BaseDark      = Color3.fromRGB(10, 12, 18),
	Surface       = Color3.fromRGB(16, 19, 28),
	Card          = Color3.fromRGB(22, 26, 38),
	CardHover     = Color3.fromRGB(30, 36, 52),
	CardSelected  = Color3.fromRGB(20, 42, 62),
	AccentPrimary = Color3.fromRGB(56, 189, 248),
	AccentAlt     = Color3.fromRGB(168, 85, 247),
	Success       = Color3.fromRGB(34, 197, 94),
	Danger        = Color3.fromRGB(244, 63, 94),
	TextMain      = Color3.fromRGB(241, 245, 249),
	TextSub       = Color3.fromRGB(148, 163, 184),
	BorderSubtle  = Color3.fromRGB(38, 46, 66),
}

local function addCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = parent
	return c
end

local function addStroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or PALETTE.BorderSubtle
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.Parent = parent
	return s
end

local function addCyberGradient(parent, c1, c2, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(1, c2),
	})
	g.Rotation = rotation or 45
	g.Parent = parent
	return g
end

function StealthUI.NotifyBottomRight(title, message, isJoin)
	task.spawn(function()
		if not MainGui or not MainGui.Parent then
			return
		end
		local accent = isJoin and PALETTE.Success or PALETTE.Danger

		local card = Instance.new("Frame")
		card.Size = UDim2.new(0, 250, 0, 58)
		card.Position = UDim2.new(1, 270, 1, -74)
		card.BackgroundColor3 = PALETTE.Surface
		card.BorderSizePixel = 0
		card.Parent = MainGui
		addCorner(card, 10)
		addStroke(card, accent, 1.2, 0.25)

		local indicator = Instance.new("Frame")
		indicator.Size = UDim2.new(0, 4, 1, -14)
		indicator.Position = UDim2.new(0, 7, 0, 7)
		indicator.BackgroundColor3 = accent
		indicator.BorderSizePixel = 0
		indicator.Parent = card
		addCorner(indicator, 4)

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -26, 0, 18)
		tLbl.Position = UDim2.new(0, 18, 0, 8)
		tLbl.BackgroundTransparency = 1
		tLbl.Font = Enum.Font.GothamBold
		tLbl.TextSize = 12
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.TextColor3 = accent
		tLbl.Text = title
		tLbl.Parent = card

		local mLbl = Instance.new("TextLabel")
		mLbl.Size = UDim2.new(1, -26, 0, 20)
		mLbl.Position = UDim2.new(0, 18, 0, 28)
		mLbl.BackgroundTransparency = 1
		mLbl.Font = Enum.Font.Gotham
		mLbl.TextSize = 11
		mLbl.TextXAlignment = Enum.TextXAlignment.Left
		mLbl.TextTruncate = Enum.TextTruncate.AtEnd
		mLbl.TextColor3 = PALETTE.TextMain
		mLbl.Text = message
		mLbl.Parent = card

		local tIn = TweenService:Create(
			card,
			TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Position = UDim2.new(1, -264, 1, -74) }
		)
		tIn:Play()
		tIn.Completed:Wait()

		task.wait(3)
		if not card.Parent then
			return
		end

		local tOut = TweenService:Create(
			card,
			TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
			{ Position = UDim2.new(1, 270, 1, -74) }
		)
		tOut:Play()
		tOut.Completed:Wait()
		if card.Parent then
			card:Destroy()
		end
	end)
end

function StealthUI.Toast(title, content, isAlert)
	StealthUI.NotifyBottomRight(title, content, not isAlert)
end

local function makeDraggable(handle, frame)
	local dragging = false
	local dragInput, dragStart, startPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

local function createActionButton(parent, titleText, subtitleText, accentColor, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, subtitleText and 46 or 38)
	btn.BackgroundColor3 = PALETTE.Card
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.Parent = parent
	addCorner(btn, 8)
	local stroke = addStroke(btn, PALETTE.BorderSubtle, 1, 0)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 6, 0, 6)
	dot.Position = UDim2.new(0, 12, 0.5, -3)
	dot.BackgroundColor3 = accentColor or PALETTE.AccentPrimary
	dot.BorderSizePixel = 0
	dot.Parent = btn
	addCorner(dot, 6)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -34, 0, 18)
	title.Position = UDim2.new(0, 26, 0, subtitleText and 6 or 10)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamMedium
	title.TextSize = 12
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = PALETTE.TextMain
	title.Text = titleText
	title.Parent = btn

	if subtitleText then
		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, -34, 0, 14)
		sub.Position = UDim2.new(0, 26, 0, 24)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.Gotham
		sub.TextSize = 10
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.TextColor3 = PALETTE.TextSub
		sub.Text = subtitleText
		sub.Parent = btn
	end

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.16), { BackgroundColor3 = PALETTE.CardHover }):Play()
		TweenService:Create(stroke, TweenInfo.new(0.16), { Color = accentColor or PALETTE.AccentPrimary }):Play()
	end)

	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.16), { BackgroundColor3 = PALETTE.Card }):Play()
		TweenService:Create(stroke, TweenInfo.new(0.16), { Color = PALETTE.BorderSubtle }):Play()
	end)

	btn.MouseButton1Click:Connect(callback)
	return btn, title
end

local function createBoxModeCard(parent, titleText, subText, accentColor, onClick)
	local card = Instance.new("TextButton")
	card.BackgroundColor3 = PALETTE.Card
	card.BorderSizePixel = 0
	card.AutoButtonColor = false
	card.Text = ""
	card.Parent = parent
	addCorner(card, 10)
	local stroke = addStroke(card, PALETTE.BorderSubtle, 1.2, 0)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -16, 0, 3)
	bar.Position = UDim2.new(0, 8, 0, 6)
	bar.BackgroundColor3 = accentColor or PALETTE.AccentPrimary
	bar.BorderSizePixel = 0
	bar.Parent = card
	addCorner(bar, 3)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -16, 0, 19)
	titleLbl.Position = UDim2.new(0, 8, 0, 14)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 12
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.TextColor3 = PALETTE.TextMain
	titleLbl.Text = titleText
	titleLbl.Parent = card

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -16, 0, 14)
	subLbl.Position = UDim2.new(0, 8, 0, 34)
	subLbl.BackgroundTransparency = 1
	subLbl.Font = Enum.Font.Gotham
	subLbl.TextSize = 10
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.TextTruncate = Enum.TextTruncate.AtEnd
	subLbl.TextColor3 = accentColor or PALETTE.TextSub
	subLbl.Text = subText
	subLbl.Parent = card

	local ref = {
		Card = card,
		Stroke = stroke,
		Accent = accentColor or PALETTE.AccentPrimary,
		Selected = false,
	}

	card.MouseEnter:Connect(function()
		if not ref.Selected then
			TweenService:Create(card, TweenInfo.new(0.15), { BackgroundColor3 = PALETTE.CardHover }):Play()
			TweenService:Create(stroke, TweenInfo.new(0.15), { Color = ref.Accent }):Play()
		end
	end)

	card.MouseLeave:Connect(function()
		if not ref.Selected then
			TweenService:Create(card, TweenInfo.new(0.15), { BackgroundColor3 = PALETTE.Card }):Play()
			TweenService:Create(stroke, TweenInfo.new(0.15), { Color = PALETTE.BorderSubtle }):Play()
		end
	end)

	card.MouseButton1Click:Connect(onClick)
	return ref
end

local function createStateSwitchCard(parent, titleText, descText, initialState, onToggle)
	local card = Instance.new("TextButton")
	card.Size = UDim2.new(1, 0, 0, 52)
	card.BackgroundColor3 = PALETTE.Card
	card.BorderSizePixel = 0
	card.AutoButtonColor = false
	card.Text = ""
	card.Parent = parent
	addCorner(card, 10)
	local stroke = addStroke(card, PALETTE.Danger, 1.3, 0.15)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 8, 0, 8)
	dot.Position = UDim2.new(0, 12, 0.5, -4)
	dot.BackgroundColor3 = PALETTE.Danger
	dot.BorderSizePixel = 0
	dot.Parent = card
	addCorner(dot, 8)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -96, 0, 18)
	tLbl.Position = UDim2.new(0, 28, 0, 8)
	tLbl.BackgroundTransparency = 1
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 12
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.TextTruncate = Enum.TextTruncate.AtEnd
	tLbl.TextColor3 = PALETTE.TextMain
	tLbl.Text = titleText
	tLbl.Parent = card

	local dLbl = Instance.new("TextLabel")
	dLbl.Size = UDim2.new(1, -96, 0, 15)
	dLbl.Position = UDim2.new(0, 28, 0, 27)
	dLbl.BackgroundTransparency = 1
	dLbl.Font = Enum.Font.Gotham
	dLbl.TextSize = 10
	dLbl.TextXAlignment = Enum.TextXAlignment.Left
	dLbl.TextTruncate = Enum.TextTruncate.AtEnd
	dLbl.TextColor3 = PALETTE.TextSub
	dLbl.Text = descText
	dLbl.Parent = card

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(0, 56, 0, 24)
	badge.Position = UDim2.new(1, -68, 0.5, -12)
	badge.BackgroundColor3 = PALETTE.Surface
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 11
	badge.TextColor3 = PALETTE.Danger
	badge.Text = "OFF"
	badge.Parent = card
	addCorner(badge, 6)
	local bStroke = addStroke(badge, PALETTE.Danger, 1.2, 0.1)

	local active = initialState and true or false

	local function paintState(state)
		active = state
		if active then
			badge.Text = "ON"
			badge.TextColor3 = PALETTE.Success
			bStroke.Color = PALETTE.Success
			dot.BackgroundColor3 = PALETTE.Success
			stroke.Color = PALETTE.Success
			card.BackgroundColor3 = PALETTE.CardSelected
		else
			badge.Text = "OFF"
			badge.TextColor3 = PALETTE.Danger
			bStroke.Color = PALETTE.Danger
			dot.BackgroundColor3 = PALETTE.Danger
			stroke.Color = PALETTE.Danger
			card.BackgroundColor3 = PALETTE.Card
		end
	end

	paintState(active)

	card.MouseButton1Click:Connect(function()
		paintState(not active)
		if onToggle then
			onToggle(active)
		end
	end)

	return {
		Card = card,
		SetState = paintState,
		GetState = function() return active end,
	}
end

local function createSliderControl(parent, labelText, minVal, maxVal, stepVal, defaultVal, unitText, onChange)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, 0, 0, 52)
	box.BackgroundColor3 = PALETTE.Card
	box.BorderSizePixel = 0
	box.Parent = parent
	addCorner(box, 8)
	addStroke(box, PALETTE.BorderSubtle, 1, 0)

	local topRow = Instance.new("TextLabel")
	topRow.Size = UDim2.new(0.65, 0, 0, 18)
	topRow.Position = UDim2.new(0, 12, 0, 6)
	topRow.BackgroundTransparency = 1
	topRow.Font = Enum.Font.GothamMedium
	topRow.TextSize = 12
	topRow.TextXAlignment = Enum.TextXAlignment.Left
	topRow.TextColor3 = PALETTE.TextMain
	topRow.Text = labelText
	topRow.Parent = box

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(0.35, -12, 0, 18)
	valLbl.Position = UDim2.new(0.65, 0, 0, 6)
	valLbl.BackgroundTransparency = 1
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextSize = 11
	valLbl.TextXAlignment = Enum.TextXAlignment.Right
	valLbl.TextColor3 = PALETTE.AccentPrimary
	valLbl.Text = string.format("%.1f %s", defaultVal, unitText or "")
	valLbl.Parent = box

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -24, 0, 6)
	track.Position = UDim2.new(0, 12, 0, 33)
	track.BackgroundColor3 = PALETTE.BaseDark
	track.BorderSizePixel = 0
	track.Parent = box
	addCorner(track, 6)

	local fill = Instance.new("Frame")
	local initRatio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
	fill.Size = UDim2.new(initRatio, 0, 1, 0)
	fill.BackgroundColor3 = PALETTE.AccentPrimary
	fill.BorderSizePixel = 0
	fill.Parent = track
	addCorner(fill, 6)
	addCyberGradient(fill, PALETTE.AccentPrimary, PALETTE.AccentAlt, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 12, 0, 12)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(initRatio, 0, 0.5, 0)
	knob.BackgroundColor3 = PALETTE.TextMain
	knob.BorderSizePixel = 0
	knob.Parent = track
	addCorner(knob, 12)

	local sliding = false

	local function updateSlider(inputX)
		local rel = math.clamp((inputX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local raw = minVal + rel * (maxVal - minVal)
		local snapped = math.clamp(math.floor((raw / stepVal) + 0.5) * stepVal, minVal, maxVal)
		local ratio = (snapped - minVal) / (maxVal - minVal)

		fill.Size = UDim2.new(ratio, 0, 1, 0)
		knob.Position = UDim2.new(ratio, 0, 0.5, 0)
		valLbl.Text = string.format("%.1f %s", snapped, unitText or "")
		onChange(snapped)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateSlider(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateSlider(input.Position.X)
		end
	end)

	return box
end

function StealthUI.Build(actions)
	local outerShell = Instance.new("Frame")
	outerShell.Name = "StealthShell"
	outerShell.AnchorPoint = Vector2.new(0.5, 0.5)
	outerShell.Size = UDim2.new(0, 460, 0, 435)
	outerShell.Position = UDim2.fromScale(0.5, 0.5)
	outerShell.BackgroundColor3 = PALETTE.BaseDark
	outerShell.BorderSizePixel = 0
	outerShell.Parent = MainGui
	addCorner(outerShell, 12)

	-- AUTO SCALE FOR MOBILE DISPLAY
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = outerShell

	local function updateUiScale()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		local scaleX = (vp.X - 24) / 460
		local scaleY = (vp.Y - 24) / 435
		uiScale.Scale = math.clamp(math.min(scaleX, scaleY, 1), 0.55, 1)
	end

	updateUiScale()
	local camConn
	local function bindCamera()
		if camConn then camConn:Disconnect() end
		local cam = workspace.CurrentCamera
		if cam then
			camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateUiScale)
		end
		updateUiScale()
	end
	bindCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)

	local rimStroke = addStroke(outerShell, PALETTE.AccentPrimary, 1.5, 0.1)
	addCyberGradient(rimStroke, PALETTE.AccentPrimary, PALETTE.AccentAlt, 35)

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 46)
	header.BackgroundColor3 = PALETTE.Surface
	header.BorderSizePixel = 0
	header.Parent = outerShell
	addCorner(header, 12)

	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 12)
	headerFix.Position = UDim2.new(0, 0, 1, -12)
	headerFix.BackgroundColor3 = PALETTE.Surface
	headerFix.BorderSizePixel = 0
	headerFix.Parent = header

	local badge = Instance.new("Frame")
	badge.Size = UDim2.new(0, 8, 0, 8)
	badge.Position = UDim2.new(0, 14, 0.5, -4)
	badge.BackgroundColor3 = PALETTE.Success
	badge.BorderSizePixel = 0
	badge.Parent = header
	addCorner(badge, 8)

	local brandTitle = Instance.new("TextLabel")
	brandTitle.Size = UDim2.new(0, 220, 0, 20)
	brandTitle.Position = UDim2.new(0, 28, 0, 6)
	brandTitle.BackgroundTransparency = 1
	brandTitle.Font = Enum.Font.GothamBold
	brandTitle.TextSize = 13
	brandTitle.TextXAlignment = Enum.TextXAlignment.Left
	brandTitle.TextColor3 = PALETTE.TextMain
	brandTitle.Text = "MR.PANEL >_"
	brandTitle.Parent = header

	local brandSub = Instance.new("TextLabel")
	brandSub.Size = UDim2.new(0, 220, 0, 14)
	brandSub.Position = UDim2.new(0, 28, 0, 25)
	brandSub.BackgroundTransparency = 1
	brandSub.Font = Enum.Font.Gotham
	brandSub.TextSize = 10
	brandSub.TextXAlignment = Enum.TextXAlignment.Left
	brandSub.TextColor3 = PALETTE.AccentPrimary
	brandSub.Text = "v2.4  • By XARIF (F4K3)"
	brandSub.Parent = header

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.new(0, 28, 0, 26)
	minBtn.Position = UDim2.new(1, -68, 0, 10)
	minBtn.BackgroundColor3 = PALETTE.Card
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 13
	minBtn.TextColor3 = PALETTE.TextSub
	minBtn.Text = "–"
	minBtn.Parent = header
	addCorner(minBtn, 6)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 28, 0, 26)
	closeBtn.Position = UDim2.new(1, -34, 0, 10)
	closeBtn.BackgroundColor3 = PALETTE.Card
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 12
	closeBtn.TextColor3 = PALETTE.Danger
	closeBtn.Text = "✕"
	closeBtn.Parent = header
	addCorner(closeBtn, 6)

	makeDraggable(header, outerShell)

	local navBar = Instance.new("Frame")
	navBar.Size = UDim2.new(1, -24, 0, 34)
	navBar.Position = UDim2.new(0, 12, 0, 54)
	navBar.BackgroundColor3 = PALETTE.Surface
	navBar.BorderSizePixel = 0
	navBar.Parent = outerShell
	addCorner(navBar, 8)
	addStroke(navBar, PALETTE.BorderSubtle, 1, 0)

	local function makeTabButton(text, idx, total)
		local wScale = 1 / total
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(wScale, -6, 1, -6)
		btn.Position = UDim2.new((idx - 1) * wScale, 3, 0, 3)
		btn.BackgroundColor3 = idx == 1 and PALETTE.Card or PALETTE.Surface
		btn.Font = Enum.Font.GothamMedium
		btn.TextSize = 12
		btn.TextColor3 = idx == 1 and PALETTE.AccentPrimary or PALETTE.TextSub
		btn.Text = text
		btn.Parent = navBar
		addCorner(btn, 6)
		return btn
	end

	local tabHomeBtn = makeTabButton("Home", 1, 3)
	local tabSyncBtn = makeTabButton("TROLL", 2, 3)
	local tabEspBtn  = makeTabButton("ESP", 3, 3)

	local bodyContainer = Instance.new("Frame")
	bodyContainer.Size = UDim2.new(1, -24, 1, -100)
	bodyContainer.Position = UDim2.new(0, 12, 0, 96)
	bodyContainer.BackgroundTransparency = 1
	bodyContainer.Parent = outerShell

	local homeScroll = Instance.new("ScrollingFrame")
	homeScroll.Size = UDim2.new(1, 0, 1, 0)
	homeScroll.BackgroundTransparency = 1
	homeScroll.ScrollBarThickness = 3
	homeScroll.ScrollBarImageColor3 = PALETTE.AccentPrimary
	homeScroll.CanvasSize = UDim2.new(0, 0, 0, 260)
	homeScroll.Visible = true
	homeScroll.Parent = bodyContainer

	local syncScroll = Instance.new("ScrollingFrame")
	syncScroll.Size = UDim2.new(1, 0, 1, 0)
	syncScroll.BackgroundTransparency = 1
	syncScroll.ScrollBarThickness = 3
	syncScroll.ScrollBarImageColor3 = PALETTE.AccentPrimary
	syncScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	syncScroll.Visible = false
	syncScroll.Parent = bodyContainer

	local syncList = Instance.new("UIListLayout")
	syncList.Padding = UDim.new(0, 8)
	syncList.SortOrder = Enum.SortOrder.LayoutOrder
	syncList.Parent = syncScroll

	syncList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		syncScroll.CanvasSize = UDim2.new(0, 0, 0, syncList.AbsoluteContentSize.Y + 16)
	end)

	local espFrame = Instance.new("Frame")
	espFrame.Size = UDim2.new(1, 0, 1, 0)
	espFrame.BackgroundTransparency = 1
	espFrame.Visible = false
	espFrame.Parent = bodyContainer

	local espList = Instance.new("UIListLayout")
	espList.Padding = UDim.new(0, 8)
	espList.SortOrder = Enum.SortOrder.LayoutOrder
	espList.Parent = espFrame

	local tabButtons = { tabHomeBtn, tabSyncBtn, tabEspBtn }
	local tabPages   = { homeScroll, syncScroll, espFrame }

	local function selectTab(idx)
		for i, page in ipairs(tabPages) do
			page.Visible = (i == idx)
			tabButtons[i].BackgroundColor3 = (i == idx) and PALETTE.Card or PALETTE.Surface
			tabButtons[i].TextColor3 = (i == idx) and PALETTE.AccentPrimary or PALETTE.TextSub
		end
	end

	tabHomeBtn.MouseButton1Click:Connect(function() selectTab(1) end)
	tabSyncBtn.MouseButton1Click:Connect(function() selectTab(2) end)
	tabEspBtn.MouseButton1Click:Connect(function() selectTab(3) end)

	-- HOME TAB
	local homeInfoBox = Instance.new("Frame")
	homeInfoBox.Name = "HomeInfoBox"
	homeInfoBox.Size = UDim2.new(1, 0, 0, 224)
	homeInfoBox.BackgroundColor3 = PALETTE.Card
	homeInfoBox.BorderSizePixel = 0
	homeInfoBox.Parent = homeScroll
	addCorner(homeInfoBox, 10)
	local boxStroke = addStroke(homeInfoBox, PALETTE.AccentPrimary, 1.2, 0.25)
	addCyberGradient(boxStroke, PALETTE.AccentPrimary, PALETTE.AccentAlt, 30)

	local avatarFrame = Instance.new("Frame")
	avatarFrame.Size = UDim2.new(0, 52, 0, 52)
	avatarFrame.Position = UDim2.new(0, 12, 0, 12)
	avatarFrame.BackgroundColor3 = PALETTE.Surface
	avatarFrame.BorderSizePixel = 0
	avatarFrame.Parent = homeInfoBox
	addCorner(avatarFrame, 8)
	addStroke(avatarFrame, PALETTE.AccentPrimary, 1, 0.25)

	local userAvatar = Instance.new("ImageLabel")
	userAvatar.Size = UDim2.new(1, -4, 1, -4)
	userAvatar.Position = UDim2.new(0, 2, 0, 2)
	userAvatar.BackgroundColor3 = PALETTE.BaseDark
	userAvatar.BorderSizePixel = 0
	userAvatar.Parent = avatarFrame
	addCorner(userAvatar, 6)

	local userNickname = Instance.new("TextLabel")
	userNickname.Size = UDim2.new(1, -155, 0, 20)
	userNickname.Position = UDim2.new(0, 74, 0, 14)
	userNickname.BackgroundTransparency = 1
	userNickname.Font = Enum.Font.GothamBold
	userNickname.TextSize = 14
	userNickname.TextXAlignment = Enum.TextXAlignment.Left
	userNickname.TextTruncate = Enum.TextTruncate.AtEnd
	userNickname.TextColor3 = PALETTE.TextMain
	userNickname.Text = lp.DisplayName
	userNickname.Parent = homeInfoBox

	local userHandle = Instance.new("TextLabel")
	userHandle.Size = UDim2.new(1, -155, 0, 16)
	userHandle.Position = UDim2.new(0, 74, 0, 36)
	userHandle.BackgroundTransparency = 1
	userHandle.Font = Enum.Font.GothamMedium
	userHandle.TextSize = 11
	userHandle.TextXAlignment = Enum.TextXAlignment.Left
	userHandle.TextTruncate = Enum.TextTruncate.AtEnd
	userHandle.TextColor3 = PALETTE.TextSub
	userHandle.Text = "@" .. lp.Name
	userHandle.Parent = homeInfoBox

	local statusBadge = Instance.new("TextLabel")
	statusBadge.Size = UDim2.new(0, 66, 0, 22)
	statusBadge.Position = UDim2.new(1, -78, 0, 27)
	statusBadge.BackgroundColor3 = PALETTE.Surface
	statusBadge.Font = Enum.Font.GothamBold
	statusBadge.TextSize = 10
	statusBadge.TextColor3 = PALETTE.Success
	statusBadge.Text = "ONLINE"
	statusBadge.Parent = homeInfoBox
	addCorner(statusBadge, 6)
	addStroke(statusBadge, PALETTE.Success, 1, 0.35)

	local divider = Instance.new("Frame")
	divider.Size = UDim2.new(1, -24, 0, 1)
	divider.Position = UDim2.new(0, 12, 0, 74)
	divider.BackgroundColor3 = PALETTE.BorderSubtle
	divider.BorderSizePixel = 0
	divider.Parent = homeInfoBox

	local function addBoxStat(yPos, kText, vText, vColor)
		local kLbl = Instance.new("TextLabel")
		kLbl.Size = UDim2.new(0.42, 0, 0, 28)
		kLbl.Position = UDim2.new(0, 12, 0, yPos)
		kLbl.BackgroundTransparency = 1
		kLbl.Font = Enum.Font.Gotham
		kLbl.TextSize = 11
		kLbl.TextXAlignment = Enum.TextXAlignment.Left
		kLbl.TextColor3 = PALETTE.TextSub
		kLbl.Text = kText
		kLbl.Parent = homeInfoBox

		local vLbl = Instance.new("TextLabel")
		vLbl.Size = UDim2.new(0.58, -24, 0, 28)
		vLbl.Position = UDim2.new(0.42, 0, 0, yPos)
		vLbl.BackgroundTransparency = 1
		vLbl.Font = Enum.Font.GothamBold
		vLbl.TextSize = 11
		vLbl.TextXAlignment = Enum.TextXAlignment.Right
		vLbl.TextTruncate = Enum.TextTruncate.AtEnd
		vLbl.TextColor3 = vColor or PALETTE.TextMain
		vLbl.Text = vText
		vLbl.Parent = homeInfoBox

		return vLbl
	end

	local gameNameVal    = addBoxStat(82,  "Current Experience", "Fetching game name...", PALETTE.AccentPrimary)
	local playerCountVal = addBoxStat(114, "Server Players", tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers), PALETTE.Success)
	local placeIdVal     = addBoxStat(146, "Place ID", tostring(game.PlaceId), PALETTE.TextMain)
	local fpsVal         = addBoxStat(178, "Client FPS", "-- FPS", PALETTE.TextMain)

	task.spawn(function()
		local ok, thumb = pcall(function()
			return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and thumb and homeInfoBox.Parent then
			userAvatar.Image = thumb
		end
	end)

	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(game.PlaceId)
		end)
		if ok and info and info.Name and homeInfoBox.Parent then
			gameNameVal.Text = info.Name
		elseif homeInfoBox.Parent then
			gameNameVal.Text = "Place #" .. tostring(game.PlaceId)
		end
	end)

	-- AVATAR SYNC TAB
	local statusCard = Instance.new("Frame")
	statusCard.LayoutOrder = 1
	statusCard.Size = UDim2.new(1, 0, 0, 46)
	statusCard.BackgroundColor3 = PALETTE.Surface
	statusCard.BorderSizePixel = 0
	statusCard.Parent = syncScroll
	addCorner(statusCard, 8)
	addStroke(statusCard, PALETTE.BorderSubtle, 1, 0)

	local targetHeading = Instance.new("TextLabel")
	targetHeading.Size = UDim2.new(0.5, -12, 0, 16)
	targetHeading.Position = UDim2.new(0, 12, 0, 6)
	targetHeading.BackgroundTransparency = 1
	targetHeading.Font = Enum.Font.Gotham
	targetHeading.TextSize = 10
	targetHeading.TextXAlignment = Enum.TextXAlignment.Left
	targetHeading.TextColor3 = PALETTE.TextSub
	targetHeading.Text = "Selected Target"
	targetHeading.Parent = statusCard

	local targetValue = Instance.new("TextLabel")
	targetValue.Size = UDim2.new(0.5, -12, 0, 18)
	targetValue.Position = UDim2.new(0, 12, 0, 22)
	targetValue.BackgroundTransparency = 1
	targetValue.Font = Enum.Font.GothamBold
	targetValue.TextSize = 12
	targetValue.TextXAlignment = Enum.TextXAlignment.Left
	targetValue.TextColor3 = PALETTE.AccentPrimary
	targetValue.Text = "None Selected"
	targetValue.Parent = statusCard

	local modeHeading = Instance.new("TextLabel")
	modeHeading.Size = UDim2.new(0.5, -12, 0, 16)
	modeHeading.Position = UDim2.new(0.5, 0, 0, 6)
	modeHeading.BackgroundTransparency = 1
	modeHeading.Font = Enum.Font.Gotham
	modeHeading.TextSize = 10
	modeHeading.TextXAlignment = Enum.TextXAlignment.Right
	modeHeading.TextColor3 = PALETTE.TextSub
	modeHeading.Text = "Alignment Mode"
	modeHeading.Parent = statusCard

	local modeValue = Instance.new("TextLabel")
	modeValue.Size = UDim2.new(0.5, -12, 0, 18)
	modeValue.Position = UDim2.new(0.5, 0, 0, 22)
	modeValue.BackgroundTransparency = 1
	modeValue.Font = Enum.Font.GothamBold
	modeValue.TextSize = 12
	modeValue.TextXAlignment = Enum.TextXAlignment.Right
	modeValue.TextColor3 = PALETTE.TextMain
	modeValue.Text = "Backshot (Bang)"
	modeValue.Parent = statusCard

	local listHeader = Instance.new("TextLabel")
	listHeader.LayoutOrder = 2
	listHeader.Size = UDim2.new(1, 0, 0, 18)
	listHeader.BackgroundTransparency = 1
	listHeader.Font = Enum.Font.GothamBold
	listHeader.TextSize = 11
	listHeader.TextXAlignment = Enum.TextXAlignment.Left
	listHeader.TextColor3 = PALETTE.TextSub
	listHeader.Text = "Server Players (Tap any player to select)"
	listHeader.Parent = syncScroll

	local playerListBox = Instance.new("ScrollingFrame")
	playerListBox.LayoutOrder = 3
	playerListBox.Size = UDim2.new(1, 0, 0, 128)
	playerListBox.BackgroundColor3 = PALETTE.Surface
	playerListBox.BorderSizePixel = 0
	playerListBox.ScrollBarThickness = 3
	playerListBox.ScrollBarImageColor3 = PALETTE.AccentPrimary
	playerListBox.CanvasSize = UDim2.new(0, 0, 0, 60)
	playerListBox.Parent = syncScroll
	addCorner(playerListBox, 8)
	addStroke(playerListBox, PALETTE.BorderSubtle, 1, 0)

	local playerListLayout = Instance.new("UIListLayout")
	playerListLayout.Padding = UDim.new(0, 6)
	playerListLayout.Parent = playerListBox

	local playerListPad = Instance.new("UIPadding")
	playerListPad.PaddingTop = UDim.new(0, 6)
	playerListPad.PaddingBottom = UDim.new(0, 6)
	playerListPad.PaddingLeft = UDim.new(0, 6)
	playerListPad.PaddingRight = UDim.new(0, 6)
	playerListPad.Parent = playerListBox

	local emptyListLbl = Instance.new("TextLabel")
	emptyListLbl.Size = UDim2.new(1, 0, 1, 0)
	emptyListLbl.BackgroundTransparency = 1
	emptyListLbl.Font = Enum.Font.Gotham
	emptyListLbl.TextSize = 11
	emptyListLbl.TextColor3 = PALETTE.TextSub
	emptyListLbl.Text = "No other players in server right now"
	emptyListLbl.Visible = false
	emptyListLbl.Parent = playerListBox

	local selectedPlayerRef = nil
	local rowCardsByPlayer = {}

	local function refreshSelectionHighlights()
		for plr, item in pairs(rowCardsByPlayer) do
			local isSel = (plr == selectedPlayerRef)
			item.Card.BackgroundColor3 = isSel and PALETTE.CardSelected or PALETTE.Card
			item.Stroke.Color = isSel and PALETTE.AccentPrimary or PALETTE.BorderSubtle
			item.Badge.Text = isSel and "SELECTED" or "TAP"
			item.Badge.TextColor3 = isSel and PALETTE.Success or PALETTE.TextSub
		end
	end

	local function rebuildPlayerList()
		for _, child in ipairs(playerListBox:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		table.clear(rowCardsByPlayer)

		local others = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp then
				table.insert(others, p)
			end
		end

		if #others == 0 then
			emptyListLbl.Visible = true
			playerListBox.CanvasSize = UDim2.new(0, 0, 0, 60)
			return
		end

		emptyListLbl.Visible = false
		local totalHeight = (#others * 46) + ((#others - 1) * 6) + 12
		playerListBox.CanvasSize = UDim2.new(0, 0, 0, totalHeight)

		for _, plr in ipairs(others) do
			local itemBtn = Instance.new("TextButton")
			itemBtn.Size = UDim2.new(1, 0, 0, 46)
			itemBtn.BackgroundColor3 = PALETTE.Card
			itemBtn.BorderSizePixel = 0
			itemBtn.AutoButtonColor = false
			itemBtn.Text = ""
			itemBtn.Parent = playerListBox
			addCorner(itemBtn, 8)
			local itemStroke = addStroke(itemBtn, PALETTE.BorderSubtle, 1, 0)

			local avatar = Instance.new("ImageLabel")
			avatar.Size = UDim2.new(0, 34, 0, 34)
			avatar.Position = UDim2.new(0, 6, 0.5, -17)
			avatar.BackgroundColor3 = PALETTE.BaseDark
			avatar.Parent = itemBtn
			addCorner(avatar, 6)

			task.spawn(function()
				local ok, thumb = pcall(function()
					return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				end)
				if ok and thumb and itemBtn.Parent then
					avatar.Image = thumb
				end
			end)

			local dispLbl = Instance.new("TextLabel")
			dispLbl.Size = UDim2.new(1, -116, 0, 17)
			dispLbl.Position = UDim2.new(0, 48, 0, 6)
			dispLbl.BackgroundTransparency = 1
			dispLbl.Font = Enum.Font.GothamBold
			dispLbl.TextSize = 12
			dispLbl.TextXAlignment = Enum.TextXAlignment.Left
			dispLbl.TextTruncate = Enum.TextTruncate.AtEnd
			dispLbl.TextColor3 = PALETTE.TextMain
			dispLbl.Text = plr.DisplayName
			dispLbl.Parent = itemBtn

			local userLbl = Instance.new("TextLabel")
			userLbl.Size = UDim2.new(1, -116, 0, 15)
			userLbl.Position = UDim2.new(0, 48, 0, 24)
			userLbl.BackgroundTransparency = 1
			userLbl.Font = Enum.Font.Gotham
			userLbl.TextSize = 10
			userLbl.TextXAlignment = Enum.TextXAlignment.Left
			userLbl.TextTruncate = Enum.TextTruncate.AtEnd
			userLbl.TextColor3 = PALETTE.TextSub
			userLbl.Text = "@" .. plr.Name
			userLbl.Parent = itemBtn

			local badgeLbl = Instance.new("TextLabel")
			badgeLbl.Size = UDim2.new(0, 62, 0, 22)
			badgeLbl.Position = UDim2.new(1, -70, 0.5, -11)
			badgeLbl.BackgroundColor3 = PALETTE.Surface
			badgeLbl.Font = Enum.Font.GothamBold
			badgeLbl.TextSize = 9
			badgeLbl.TextColor3 = PALETTE.TextSub
			badgeLbl.Text = "TAP"
			badgeLbl.Parent = itemBtn
			addCorner(badgeLbl, 5)

			rowCardsByPlayer[plr] = {
				Card = itemBtn,
				Stroke = itemStroke,
				Badge = badgeLbl,
			}

			itemBtn.MouseButton1Click:Connect(function()
				selectedPlayerRef = plr
				targetValue.Text = plr.Name
				refreshSelectionHighlights()
				actions.onSelectPlayer(plr)
			end)
		end

		refreshSelectionHighlights()
	end

	-- 2:2 BOX CARD GRID FOR MODES
	local boxGridFrame = Instance.new("Frame")
	boxGridFrame.LayoutOrder = 4
	boxGridFrame.Size = UDim2.new(1, 0, 0, 124)
	boxGridFrame.BackgroundTransparency = 1
	boxGridFrame.Parent = syncScroll

	local boxGridLayout = Instance.new("UIGridLayout")
	boxGridLayout.CellSize = UDim2.new(0.485, 0, 0, 56)
	boxGridLayout.CellPadding = UDim2.new(0.03, 0, 0, 8)
	boxGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	boxGridLayout.Parent = boxGridFrame

	local modeRefs = {}
	local function setActiveCard(modeName)
		for key, ref in pairs(modeRefs) do
			local active = (key == modeName)
			ref.Selected = active
			ref.Card.BackgroundColor3 = active and PALETTE.CardSelected or PALETTE.Card
			ref.Stroke.Color = active and ref.Accent or PALETTE.BorderSubtle
			ref.Stroke.Thickness = active and 1.6 or 1.2
		end
	end

	local sideCard = createBoxModeCard(boxGridFrame, "Backshot (Bang)", "BANG from behind", PALETTE.AccentAlt, function()
		modeValue.Text = "Backshot (Bang)"
		setActiveCard("side")
		actions.onSetMode("side")
	end)
	sideCard.Card.LayoutOrder = 1
	modeRefs.side = sideCard

	local faceCard = createBoxModeCard(boxGridFrame, "Blowjob (Face Bang)", "BANG from front", PALETTE.AccentAlt, function()
		modeValue.Text = "Blowjob (Face Bang)"
		setActiveCard("face")
		actions.onSetMode("face")
	end)
	faceCard.Card.LayoutOrder = 2
	modeRefs.face = faceCard

	local headSitCard = createBoxModeCard(boxGridFrame, "Head Sit", "Sit on top of head", PALETTE.AccentPrimary, function()
		modeValue.Text = "Head Sit"
		setActiveCard("headsit")
		actions.onSetMode("headsit")
	end)
	headSitCard.Card.LayoutOrder = 3
	modeRefs.headsit = headSitCard

	local backSitCard = createBoxModeCard(boxGridFrame, "Back Sit", "Sit behind back", PALETTE.AccentPrimary, function()
		modeValue.Text = "Back Sit"
		setActiveCard("backsit")
		actions.onSetMode("backsit")
	end)
	backSitCard.Card.LayoutOrder = 4
	modeRefs.backsit = backSitCard

	setActiveCard("side")

	local startBtn = createActionButton(syncScroll, "Start", nil, PALETTE.Success, actions.onStartAnim)
	startBtn.LayoutOrder = 5

	local stopBtn = createActionButton(syncScroll, "Stop", nil, PALETTE.Danger, actions.onStopAnim)
	stopBtn.LayoutOrder = 6

	local stepSlider = createSliderControl(syncScroll, "Distance", 1, 50, 1, 2, "studs", actions.onStepSizeChange)
	stepSlider.LayoutOrder = 7

	local speedSlider = createSliderControl(syncScroll, "Speed", 1, 200, 1, 35, "lvl", actions.onSpeedChange)
	speedSlider.LayoutOrder = 8

	-- ESP TESTER TAB (ESP + SPIN FLING WITH CLEAR ON / OFF INDICATORS)
	local espSwitch = createStateSwitchCard(
		espFrame,
		"ESP (Highlight)",
		"Highlight other players through walls",
		false,
		function(isOn)
			if actions and actions.onToggleESP then
				actions.onToggleESP(isOn)
			end
		end
	)
	espSwitch.Card.LayoutOrder = 1

	local flingSwitch = createStateSwitchCard(
		espFrame,
		"Spin Fling Mode",
		"Spin at Animation Speed & knockback nearby players",
		false,
		function(isOn)
			if actions and actions.onToggleFling then
				actions.onToggleFling(isOn)
			end
		end
	)
	flingSwitch.Card.LayoutOrder = 2

	local noteCard = Instance.new("Frame")
	noteCard.LayoutOrder = 3
	noteCard.Size = UDim2.new(1, 0, 0, 0)
	noteCard.AutomaticSize = Enum.AutomaticSize.Y
	noteCard.BackgroundColor3 = PALETTE.Surface
	noteCard.BorderSizePixel = 0
	noteCard.Parent = espFrame
	addCorner(noteCard, 8)
	addStroke(noteCard, PALETTE.BorderSubtle, 1, 0)

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.Parent = noteCard

	local noteLbl = Instance.new("TextLabel")
	noteLbl.Size = UDim2.new(1, 0, 0, 0)
	noteLbl.AutomaticSize = Enum.AutomaticSize.Y
	noteLbl.BackgroundTransparency = 1
	noteLbl.Font = Enum.Font.Gotham
	noteLbl.TextSize = 11
	noteLbl.TextWrapped = true
	noteLbl.TextXAlignment = Enum.TextXAlignment.Left
	noteLbl.TextYAlignment = Enum.TextYAlignment.Top
	noteLbl.TextColor3 = PALETTE.TextSub
	noteLbl.Text = table.concat({
		"⚠️ BANG Script by Jarif (F4K3) — EXTREME BANG",
		"• ALL Games Supported",
		"• Set Distance & Speed LOW for the best experience",
		"• Update MR.PANEL>_ regularly",
		"",
		"✅ DELTA & SOLARA TESTED!"
	}, "\n")
	noteLbl.Parent = noteCard

	local telemetryActive = true
	local frameCounter = 0
	local fpsConn = RunService.RenderStepped:Connect(function()
		frameCounter += 1
	end)

	task.spawn(function()
		while telemetryActive and MainGui.Parent do
			task.wait(1)
			fpsVal.Text = tostring(frameCounter) .. " FPS"
			frameCounter = 0
		end
	end)

	local isMinimized = false
	minBtn.MouseButton1Click:Connect(function()
		isMinimized = not isMinimized
		navBar.Visible = not isMinimized
		bodyContainer.Visible = not isMinimized
		minBtn.Text = isMinimized and "+" or "–"
		local targetSize = isMinimized
			and UDim2.new(0, 460, 0, 46)
			or UDim2.new(0, 460, 0, 435)
		TweenService:Create(
			outerShell,
			TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = targetSize }
		):Play()
	end)

	closeBtn.MouseButton1Click:Connect(function()
		telemetryActive = false
		if fpsConn then
			fpsConn:Disconnect()
		end
		if camConn then
			camConn:Disconnect()
		end
		actions.onStopAnim()
		if actions.onToggleFling then
			actions.onToggleFling(false)
		end
		actions.onToggleESP(false)
		MainGui:Destroy()
	end)

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
			outerShell.Visible = not outerShell.Visible
		end
	end)

	rebuildPlayerList()

	return {
		SetTargetText = function(text, plrObj)
			targetValue.Text = text
			selectedPlayerRef = plrObj
			refreshSelectionHighlights()
		end,
		SetESPState = function(s)
			espSwitch.SetState(s)
		end,
		SetFlingState = function(s)
			flingSwitch.SetState(s)
		end,
		RefreshPlayerList = function()
			playerCountVal.Text = tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)
			rebuildPlayerList()
		end,
	}
end

-- =========================================================================
-- 2. CORE LOGIC LAYER
-- =========================================================================
local JarifLogic = {}
JarifLogic.stepSize      = 2
JarifLogic.speedValue    = 35
JarifLogic.animMode      = "side"
JarifLogic.animRunning   = false
JarifLogic.followConn    = nil
JarifLogic.flingConn     = nil
JarifLogic.flingEnabled  = false
JarifLogic.targetPlayer  = nil
JarifLogic.animTrack     = nil
JarifLogic.espEnabled    = false
JarifLogic.espHighlights = {}
JarifLogic.uiRefs        = nil

local ADMIN_ANIM_ID = "rbxassetid://148840333"

function JarifLogic.getCharacterParts()
	local char = lp.Character
	if not char then
		return nil, nil, nil, nil
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	return char, root, head, humanoid
end

local function loadAdminAnimation(hum)
	if not hum then
		return nil
	end
	if not JarifLogic.animTrack then
		local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
		local anim = Instance.new("Animation")
		anim.AnimationId = ADMIN_ANIM_ID
		JarifLogic.animTrack = animator:LoadAnimation(anim)
		JarifLogic.animTrack.Looped = true
		anim:Destroy()
	end
	return JarifLogic.animTrack
end

function JarifLogic.selectTargetPlayer(plr)
	if not plr or not plr:IsA("Player") or plr == lp then
		return
	end
	JarifLogic.targetPlayer = plr
	if JarifLogic.uiRefs then
		JarifLogic.uiRefs.SetTargetText(plr.Name, plr)
	end
	StealthUI.Toast("Target Selected", "Locked onto " .. plr.Name, false)
end

function JarifLogic.stopAnimation(clearTrack)
	JarifLogic.animRunning = false

	if JarifLogic.followConn then
		JarifLogic.followConn:Disconnect()
		JarifLogic.followConn = nil
	end

	if JarifLogic.animTrack then
		JarifLogic.animTrack:Stop()
		if clearTrack then
			JarifLogic.animTrack = nil
		end
	end

	local _, _, _, hum = JarifLogic.getCharacterParts()
	if hum then
		hum.Sit = false
		hum.PlatformStand = false
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end

function JarifLogic.setFling(enabled)
	JarifLogic.flingEnabled = enabled and true or false

	if JarifLogic.flingConn then
		JarifLogic.flingConn:Disconnect()
		JarifLogic.flingConn = nil
	end

	if not JarifLogic.flingEnabled then
		local _, root, _, hum = JarifLogic.getCharacterParts()
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
		if hum then
			hum.PlatformStand = false
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		if JarifLogic.uiRefs then
			JarifLogic.uiRefs.SetFlingState(false)
		end
		StealthUI.Toast("Fling OFF", "Spin fling turned OFF", true)
		return
	end

	if not JarifLogic.targetPlayer or not JarifLogic.targetPlayer.Character then
		JarifLogic.flingEnabled = false
		if JarifLogic.uiRefs then
			JarifLogic.uiRefs.SetFlingState(false)
		end
		StealthUI.Toast("Fling OFF", "Select a target player first", true)
		return
	end

	if JarifLogic.uiRefs then
		JarifLogic.uiRefs.SetFlingState(true)
	end
	StealthUI.Toast("Fling ON", "Spinning at speed on " .. JarifLogic.targetPlayer.Name, false)

	local spinAngle = 0
	JarifLogic.flingConn = RunService.Heartbeat:Connect(function(dt)
		if not JarifLogic.flingEnabled then
			return
		end

		local tChar = JarifLogic.targetPlayer and JarifLogic.targetPlayer.Character
		local mChar, mRoot, _, mHum = JarifLogic.getCharacterParts()
		if not tChar or not mChar or not mRoot or not mHum then
			return
		end

		local tRoot = tChar:FindFirstChild("HumanoidRootPart")
		if not tRoot then
			return
		end

		local spd = math.clamp(JarifLogic.speedValue, 1, 200)
		spinAngle += dt * (spd * 0.45)

		local orbitRadius = math.clamp(JarifLogic.stepSize, 2, 16)
		local orbitPos = tRoot.Position + Vector3.new(
			math.cos(spinAngle) * orbitRadius,
			0.2,
			math.sin(spinAngle) * orbitRadius
		)

		mRoot.CFrame = CFrame.lookAt(orbitPos, tRoot.Position) * CFrame.Angles(0, spinAngle * 3, 0)

		local launchSpeed = math.clamp(spd * 2.8, 80, 320)
		mRoot.AssemblyAngularVelocity = Vector3.new(0, spd * 0.6, 0)

		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= lp and other.Character then
				local oRoot = other.Character:FindFirstChild("HumanoidRootPart")
				if oRoot and (oRoot.Position - mRoot.Position).Magnitude <= (orbitRadius + 4.5) then
					local away = (oRoot.Position - mRoot.Position)
					local flatAway = Vector3.new(away.X, 0, away.Z)
					if flatAway.Magnitude < 0.05 then
						flatAway = Vector3.new(math.cos(spinAngle), 0, math.sin(spinAngle))
					else
						flatAway = flatAway.Unit
					end
					oRoot.AssemblyLinearVelocity = flatAway * launchSpeed + Vector3.new(0, launchSpeed * 0.75, 0)
					oRoot.AssemblyAngularVelocity = Vector3.new(launchSpeed * 0.25, launchSpeed * 0.4, launchSpeed * 0.25)
					mRoot.AssemblyLinearVelocity = -flatAway * (launchSpeed * 0.45) + Vector3.new(0, launchSpeed * 0.4, 0)
				end
			end
		end
	end)
end

function JarifLogic.setMode(mode)
	JarifLogic.animMode = mode
	local msg = "Switched to BACKSHOT mode"
	if mode == "face" then
		msg = "Switched to Face BANG mode"
	elseif mode == "headsit" then
		msg = "Switched to Head Sit mode"
	elseif mode == "backsit" then
		msg = "Switched to Back Sit mode"
	end
	StealthUI.Toast("Alignment Updated", msg, false)
end

function JarifLogic.startAnimation()
	if not JarifLogic.targetPlayer or not JarifLogic.targetPlayer.Character then
		StealthUI.Toast("Missing Target", "Tap a player from the list first", true)
		return
	end

	local char, root, _, hum = JarifLogic.getCharacterParts()
	if not char or not root or not hum then
		return
	end

	JarifLogic.stopAnimation(false)
	JarifLogic.animRunning = true

	local isSitMode = (JarifLogic.animMode == "headsit" or JarifLogic.animMode == "backsit")
	if not isSitMode then
		local track = loadAdminAnimation(hum)
		if track and not track.IsPlaying then
			track:Play()
		end
	elseif JarifLogic.animTrack and JarifLogic.animTrack.IsPlaying then
		JarifLogic.animTrack:Stop()
	end

	local timer = 0
	JarifLogic.followConn = RunService.Heartbeat:Connect(function(dt)
		if not JarifLogic.animRunning then
			return
		end

		local tChar = JarifLogic.targetPlayer and JarifLogic.targetPlayer.Character
		local mChar, mRoot, _, mHum = JarifLogic.getCharacterParts()
		if not tChar or not mChar or not mRoot or not mHum then
			return
		end

		local tRoot = tChar:FindFirstChild("HumanoidRootPart")
		local tHead = tChar:FindFirstChild("Head")
		if not tRoot then
			return
		end

		if mHum:GetState() == Enum.HumanoidStateType.FallingDown or mHum:GetState() == Enum.HumanoidStateType.Ragdoll then
			mHum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end

		if JarifLogic.animMode == "headsit" then
			mHum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
			mHum.Sit = true
			local headCF = tHead and tHead.CFrame or (tRoot.CFrame * CFrame.new(0, 2.2, 0))
			local headTopY = tHead and ((tHead.Size.Y * 0.5) + 1.15) or 1.4
			mRoot.CFrame = CFrame.new(headCF.Position + Vector3.new(0, headTopY, 0)) * (tRoot.CFrame - tRoot.CFrame.Position)
		elseif JarifLogic.animMode == "backsit" then
			mHum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
			mHum.Sit = true
			mRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0.15, 1.25) * CFrame.Angles(0, math.rad(180), 0)
		else
			mHum.Sit = false
			timer = timer + (dt * JarifLogic.speedValue)
			local moveOffset = math.sin(timer) * JarifLogic.stepSize

			if JarifLogic.animMode == "face" then
				local faceBaseCF = tHead and tHead.CFrame or (tRoot.CFrame + Vector3.new(0, 2, 0))
				mRoot.CFrame = faceBaseCF * CFrame.new(0, -0.15, -1.0 - moveOffset) * CFrame.Angles(0, math.rad(180), 0)
			else
				mRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 1.1 + moveOffset)
			end
		end

		mRoot.AssemblyLinearVelocity = Vector3.zero
		mRoot.AssemblyAngularVelocity = Vector3.zero
	end)

	StealthUI.Toast("BANG Started", "Active on " .. JarifLogic.targetPlayer.Name, false)
end

function JarifLogic.applyHighlight(player, character)
	if not character or not character.Parent then
		return
	end

	local existing = character:FindFirstChild("ESPHighlight")
	if existing and existing:IsA("Highlight") then
		existing.Enabled = true
		existing.FillColor = Color3.fromRGB(0, 255, 255)
		existing.FillTransparency = 0.4
		existing.OutlineColor = Color3.fromRGB(255, 255, 255)
		existing.OutlineTransparency = 0
		existing.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		existing.Adornee = character
		JarifLogic.espHighlights[player] = existing
		return
	end

	local highlight = Instance.new("Highlight")
	highlight.Name                = "ESPHighlight"
	highlight.Enabled             = true
	highlight.FillColor           = Color3.fromRGB(0, 255, 255)
	highlight.FillTransparency    = 0.4
	highlight.OutlineColor        = Color3.fromRGB(255, 255, 255)
	highlight.OutlineTransparency = 0
	highlight.DepthMode           = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Adornee             = character
	highlight.Parent              = guiParent
	JarifLogic.espHighlights[player] = highlight
end

function JarifLogic.removeESP()
	for plr, highlight in pairs(JarifLogic.espHighlights) do
		if highlight and highlight.Parent then
			highlight:Destroy()
		end
		if plr and plr.Character then
			local charHL = plr.Character:FindFirstChild("ESPHighlight")
			if charHL then
				charHL:Destroy()
			end
		end
	end
	table.clear(JarifLogic.espHighlights)
end

function JarifLogic.init()
	JarifLogic.uiRefs = StealthUI.Build({
		onSelectPlayer   = JarifLogic.selectTargetPlayer,
		onSetMode        = JarifLogic.setMode,
		onStartAnim      = JarifLogic.startAnimation,
		onStopAnim       = function()
			JarifLogic.stopAnimation(false)
			StealthUI.Toast("BANG Stopped", "BANG stopped", true)
		end,
		onStepSizeChange = function(val)
			JarifLogic.stepSize = tonumber(val) or 2
		end,
		onSpeedChange    = function(val)
			local num = tonumber(val) or 35
			JarifLogic.speedValue = math.clamp(num, 1, 200)
		end,
		onToggleESP      = function(val)
			JarifLogic.espEnabled = val
			if JarifLogic.uiRefs then
				JarifLogic.uiRefs.SetESPState(val)
			end
			if not JarifLogic.espEnabled then
				JarifLogic.removeESP()
			end
		end,
		onToggleFling    = function(val)
			JarifLogic.setFling(val)
		end,
	})

	RunService.RenderStepped:Connect(function()
		if not JarifLogic.espEnabled then
			return
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp and p.Character then
				local hl = JarifLogic.espHighlights[p]
				if not hl or not hl.Parent or hl.Adornee ~= p.Character then
					if hl and hl.Parent then
						hl:Destroy()
					end
					JarifLogic.applyHighlight(p, p.Character)
				end
			end
		end
	end)

	lp.CharacterAdded:Connect(function()
		JarifLogic.stopAnimation(true)
		JarifLogic.setFling(false)
		JarifLogic.removeESP()
	end)

	Players.PlayerAdded:Connect(function(player)
		if JarifLogic.uiRefs then
			JarifLogic.uiRefs.RefreshPlayerList()
		end
		if player ~= lp then
			StealthUI.NotifyBottomRight("Player Joined", player.Name .. " entered the server", true)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		task.defer(function()
			if JarifLogic.uiRefs then
				JarifLogic.uiRefs.RefreshPlayerList()
			end
		end)

		if player ~= lp then
			StealthUI.NotifyBottomRight("Player Left", player.Name .. " left the server", false)
		end

		if JarifLogic.espHighlights[player] then
			if JarifLogic.espHighlights[player].Parent then
				JarifLogic.espHighlights[player]:Destroy()
			end
			JarifLogic.espHighlights[player] = nil
		end

		if JarifLogic.targetPlayer == player then
			JarifLogic.targetPlayer = nil
			if JarifLogic.uiRefs then
				JarifLogic.uiRefs.SetTargetText("None Selected", nil)
			end
			JarifLogic.stopAnimation(false)
			JarifLogic.setFling(false)
		end
	end)

	StealthUI.NotifyBottomRight("MR.PANEL >_", "v2.4 loaded successfully", true)
end

JarifLogic.init()
