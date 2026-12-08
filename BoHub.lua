-- Bơ Hub | Glassmorphism UI + Toast Notification (No Gradient)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local ParentGui = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")

if ParentGui:FindFirstChild("BoHubGlassUI") then
	ParentGui.BoHubGlassUI:Destroy()
end

local ASSETS = {
	ToggleCircleImage = "rbxassetid://126026720634121",
	AvocadoIcon = "rbxassetid://126026720634121",
	SearchIcon = "rbxassetid://6031154871"
}

local THEME = {
	Accent = Color3.fromRGB(145, 224, 58),       -- Xanh bơ chủ đạo (#91E03A)
	AccentMuted = Color3.fromRGB(88, 138, 42),   -- Xanh bơ trầm (thanh trượt)
	OuterGlass = Color3.fromRGB(16, 28, 22),     -- Nền kính ngoài
	PanelBg = Color3.fromRGB(10, 13, 12),        -- Nền 2 bảng tối bên trong
	CardBg = Color3.fromRGB(22, 26, 24),         -- Nền từng ô chức năng & thông báo
	InputBg = Color3.fromRGB(32, 38, 35),        -- Nền ô số
	TextMain = Color3.fromRGB(243, 244, 246),
	TextMuted = Color3.fromRGB(156, 163, 175)
}

local Config = {
	Enabled = false,         -- Bay & Farm Boss
	SliderValue = 35,        -- Độ cao bay so với boss (0-50), dùng chung
	AutoAttack = true,       -- Tự đánh quái khi đang farm
	AutoEquip = true,        -- Tự trang bị vũ khí
	Skills = { Z = false, X = false, C = false, V = false, F = false },
	BusoHaki = false,
	KenHaki = false,
	SpeedOn = false,
	WalkSpeed = 30,
	JumpOn = false,
	JumpPower = 50,
	AntiAFK = false,
	HideNotify = false,
	MuteSound = false
}

local SKILL_KEYS = { "Z", "X", "C", "V", "F" }
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BoHubGlassUI"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

-- ==========================================
-- HỆ THỐNG THÔNG BÁO GÓC DƯỚI BÊN PHẢI (3 GIÂY)
-- ==========================================
local NotifyContainer = Instance.new("Frame", ScreenGui)
NotifyContainer.Name = "NotifyContainer"
NotifyContainer.AnchorPoint = Vector2.new(1, 1)
NotifyContainer.Position = UDim2.new(1, -14, 1, -14)
NotifyContainer.Size = UDim2.new(0, 220, 0, 180)
NotifyContainer.BackgroundTransparency = 1

local NotifyLayout = Instance.new("UIListLayout", NotifyContainer)
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifyLayout.Padding = UDim.new(0, 6)
NotifyLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function ShowNotification(titleText, messageText, duration)
	local stayTime = duration or 3

	local Toast = Instance.new("Frame", NotifyContainer)
	Toast.Size = UDim2.new(0, 215, 0, 44)
	Toast.BackgroundColor3 = THEME.CardBg
	Toast.BackgroundTransparency = 1
	Toast.BorderSizePixel = 0
	Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 6)

	local ToastStroke = Instance.new("UIStroke", Toast)
	ToastStroke.Thickness = 1
	ToastStroke.Color = Color3.fromRGB(205, 235, 210)
	ToastStroke.Transparency = 1

	-- Ảnh ở góc trên bên trái của thông báo
	local ToastIcon = Instance.new("ImageLabel", Toast)
	ToastIcon.Size = UDim2.new(0, 16, 0, 16)
	ToastIcon.Position = UDim2.new(0, 8, 0, 6)
	ToastIcon.BackgroundTransparency = 1
	ToastIcon.Image = ASSETS.AvocadoIcon
	ToastIcon.ImageTransparency = 1
	ToastIcon.ScaleType = Enum.ScaleType.Fit
	Instance.new("UICorner", ToastIcon).CornerRadius = UDim.new(0, 3)

	-- Tiêu đề nhỏ bên cạnh ảnh
	local ToastTitle = Instance.new("TextLabel", Toast)
	ToastTitle.Size = UDim2.new(1, -34, 0, 16)
	ToastTitle.Position = UDim2.new(0, 28, 0, 6)
	ToastTitle.BackgroundTransparency = 1
	ToastTitle.Text = titleText or "Bơ Hub"
	ToastTitle.TextColor3 = THEME.Accent
	ToastTitle.TextTransparency = 1
	ToastTitle.Font = Enum.Font.GothamBold
	ToastTitle.TextSize = 11
	ToastTitle.TextXAlignment = Enum.TextXAlignment.Left

	-- Dòng nội dung nhỏ gọn bên dưới
	local ToastMsg = Instance.new("TextLabel", Toast)
	ToastMsg.Size = UDim2.new(1, -16, 0, 16)
	ToastMsg.Position = UDim2.new(0, 8, 0, 24)
	ToastMsg.BackgroundTransparency = 1
	ToastMsg.Text = messageText or ""
	ToastMsg.TextColor3 = THEME.TextMain
	ToastMsg.TextTransparency = 1
	ToastMsg.Font = Enum.Font.GothamMedium
	ToastMsg.TextSize = 10.5
	ToastMsg.TextXAlignment = Enum.TextXAlignment.Left
	ToastMsg.TextTruncate = Enum.TextTruncate.AtEnd

	-- Hiệu ứng hiện lên
	local fadeIn = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(Toast, fadeIn, { BackgroundTransparency = 0.18 }):Play()
	TweenService:Create(ToastStroke, fadeIn, { Transparency = 0.72 }):Play()
	TweenService:Create(ToastIcon, fadeIn, { ImageTransparency = 0 }):Play()
	TweenService:Create(ToastTitle, fadeIn, { TextTransparency = 0 }):Play()
	TweenService:Create(ToastMsg, fadeIn, { TextTransparency = 0 }):Play()

	-- Chờ 3 giây rồi mờ dần và biến mất
	task.delay(stayTime, function()
		if not Toast or not Toast.Parent then return end
		local fadeOut = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(Toast, fadeOut, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(ToastStroke, fadeOut, { Transparency = 1 }):Play()
		TweenService:Create(ToastIcon, fadeOut, { ImageTransparency = 1 }):Play()
		TweenService:Create(ToastTitle, fadeOut, { TextTransparency = 1 }):Play()
		local lastTween = TweenService:Create(ToastMsg, fadeOut, { TextTransparency = 1 })
		lastTween:Play()
		lastTween.Completed:Connect(function()
			if Toast then Toast:Destroy() end
		end)
	end)
end

-- ==========================================
-- HÀM KÉO THẢ (TOUCH + MOUSE)
-- ==========================================
local function makeDraggable(handle, target, onClick)
	local dragging = false
	local dragInput, dragStart, startPos
	local moved = false

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = target.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if not moved and onClick then
						onClick()
					end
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
			if delta.Magnitude > 6 then
				moved = true
			end
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ==========================================
-- 1. NÚT TRÒN ĐÓNG / MỞ
-- ==========================================
local ToggleBtn = Instance.new("ImageButton")
ToggleBtn.Name = "ToggleCircleButton"
ToggleBtn.Size = UDim2.new(0, 54, 0, 54)
ToggleBtn.Position = UDim2.new(0, 18, 0, 72)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(18, 24, 20)
ToggleBtn.BackgroundTransparency = 0.15
ToggleBtn.Image = ASSETS.ToggleCircleImage
ToggleBtn.ScaleType = Enum.ScaleType.Crop
ToggleBtn.AutoButtonColor = false
ToggleBtn.Parent = ScreenGui

Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

-- ==========================================
-- 2. KHUNG GLASSMORPHISM CHÍNH
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Size = UDim2.new(0, 460, 0, 285)
MainFrame.Position = UDim2.new(0.5, 0, 0.53, 0)
MainFrame.BackgroundColor3 = THEME.OuterGlass
MainFrame.BackgroundTransparency = 0.60
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local SizeConstraint = Instance.new("UISizeConstraint", MainFrame)
SizeConstraint.MaxSize = Vector2.new(520, 320)
SizeConstraint.MinSize = Vector2.new(310, 220)

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local OuterStroke = Instance.new("UIStroke", MainFrame)
OuterStroke.Thickness = 1.2
OuterStroke.Color = Color3.fromRGB(205, 235, 210)
OuterStroke.Transparency = 0.45
OuterStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local InnerRim = Instance.new("Frame", MainFrame)
InnerRim.Size = UDim2.new(1, -2, 1, -2)
InnerRim.Position = UDim2.new(0, 1, 0, 1)
InnerRim.BackgroundTransparency = 1
InnerRim.ZIndex = 0
Instance.new("UICorner", InnerRim).CornerRadius = UDim.new(0, 7)

local InnerRimStroke = Instance.new("UIStroke", InnerRim)
InnerRimStroke.Thickness = 1
InnerRimStroke.Color = Color3.fromRGB(255, 255, 255)
InnerRimStroke.Transparency = 0.84

local Topbar = Instance.new("Frame", MainFrame)
Topbar.Name = "Topbar"
Topbar.Size = UDim2.new(1, 0, 0, 30)
Topbar.BackgroundTransparency = 1

local BrandIcon = Instance.new("ImageLabel", Topbar)
BrandIcon.Size = UDim2.new(0, 20, 0, 20)
BrandIcon.Position = UDim2.new(0, 8, 0.5, -10)
BrandIcon.BackgroundTransparency = 1
BrandIcon.Image = ASSETS.AvocadoIcon
BrandIcon.ScaleType = Enum.ScaleType.Crop
Instance.new("UICorner", BrandIcon).CornerRadius = UDim.new(1, 0)

local TitleLabel = Instance.new("TextLabel", Topbar)
TitleLabel.Size = UDim2.new(1, -16, 1, 0)
TitleLabel.Position = UDim2.new(0, 8, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.RichText = true
TitleLabel.Text = '<font color="#91E03A"><b>Bơ Hub</b></font> <font color="#F3F4F6">: Glass UI</font>'
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Center

-- ==========================================
-- 3. HAI BẢNG TỐI BÊN TRONG
-- ==========================================
local Body = Instance.new("Frame", MainFrame)
Body.Size = UDim2.new(1, -12, 1, -36)
Body.Position = UDim2.new(0, 6, 0, 30)
Body.BackgroundTransparency = 1

local Sidebar = Instance.new("Frame", Body)
Sidebar.Size = UDim2.new(0, 135, 1, 0)
Sidebar.BackgroundColor3 = THEME.PanelBg
Sidebar.BackgroundTransparency = 0.16
Sidebar.BorderSizePixel = 0
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 5)

local SideStroke = Instance.new("UIStroke", Sidebar)
SideStroke.Thickness = 1
SideStroke.Color = Color3.fromRGB(255, 255, 255)
SideStroke.Transparency = 0.85

local SearchFrame = Instance.new("Frame", Sidebar)
SearchFrame.Size = UDim2.new(1, -10, 0, 24)
SearchFrame.Position = UDim2.new(0, 5, 0, 6)
SearchFrame.BackgroundColor3 = Color3.fromRGB(22, 26, 24)
Instance.new("UICorner", SearchFrame).CornerRadius = UDim.new(0, 4)

local SearchStroke = Instance.new("UIStroke", SearchFrame)
SearchStroke.Thickness = 1
SearchStroke.Color = Color3.fromRGB(255, 255, 255)
SearchStroke.Transparency = 0.86

local SearchImg = Instance.new("ImageLabel", SearchFrame)
SearchImg.Size = UDim2.new(0, 12, 0, 12)
SearchImg.Position = UDim2.new(0, 6, 0.5, -6)
SearchImg.BackgroundTransparency = 1
SearchImg.Image = ASSETS.SearchIcon
SearchImg.ImageColor3 = THEME.TextMuted

local SearchBox = Instance.new("TextBox", SearchFrame)
SearchBox.Size = UDim2.new(1, -24, 1, 0)
SearchBox.Position = UDim2.new(0, 22, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.PlaceholderText = "Tìm mục..."
SearchBox.PlaceholderColor3 = THEME.TextMuted
SearchBox.Text = ""
SearchBox.TextColor3 = THEME.TextMain
SearchBox.Font = Enum.Font.GothamMedium
SearchBox.TextSize = 10.5
SearchBox.TextXAlignment = Enum.TextXAlignment.Left

-- ==========================================
-- 4. KHUNG CHỨC NĂNG (MỖI MỤC MỘT TRANG RIÊNG)
-- ==========================================
local ContentPanel = Instance.new("Frame", Body)
ContentPanel.Size = UDim2.new(1, -141, 1, 0)
ContentPanel.Position = UDim2.new(0, 141, 0, 0)
ContentPanel.BackgroundColor3 = THEME.PanelBg
ContentPanel.BackgroundTransparency = 0.16
ContentPanel.BorderSizePixel = 0
Instance.new("UICorner", ContentPanel).CornerRadius = UDim.new(0, 5)

local ContentStroke = Instance.new("UIStroke", ContentPanel)
ContentStroke.Thickness = 1
ContentStroke.Color = Color3.fromRGB(255, 255, 255)
ContentStroke.Transparency = 0.85

local SectionHeader = Instance.new("Frame", ContentPanel)
SectionHeader.Size = UDim2.new(1, 0, 0, 28)
SectionHeader.BackgroundTransparency = 1

local SectionTitle = Instance.new("TextLabel", SectionHeader)
SectionTitle.Size = UDim2.new(1, -20, 1, 0)
SectionTitle.Position = UDim2.new(0, 10, 0, 0)
SectionTitle.BackgroundTransparency = 1
SectionTitle.Text = ""
SectionTitle.TextColor3 = THEME.TextMain
SectionTitle.Font = Enum.Font.GothamBold
SectionTitle.TextSize = 12
SectionTitle.TextXAlignment = Enum.TextXAlignment.Left

local Divider = Instance.new("Frame", ContentPanel)
Divider.Size = UDim2.new(1, 0, 0, 1)
Divider.Position = UDim2.new(0, 0, 0, 28)
Divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Divider.BackgroundTransparency = 0.90
Divider.BorderSizePixel = 0

local TABS = { "Tự động Farm", "Farm Quái", "Chiến Đấu", "Di Chuyển", "Tiện Ích" }
local TAB_HEIGHT = 28
local TAB_GAP = 4
local tabPages = {}
local tabButtons = {}

local function selectTab(index)
	for i, page in ipairs(tabPages) do
		page.Visible = (i == index)
		tabButtons[i].Button.TextColor3 = (i == index) and THEME.TextMain or THEME.TextMuted
		tabButtons[i].Bar.Visible = (i == index)
	end
	SectionTitle.Text = TABS[index]
end

for index, name in ipairs(TABS) do
	local TabBtn = Instance.new("TextButton", Sidebar)
	TabBtn.Size = UDim2.new(1, -10, 0, TAB_HEIGHT)
	TabBtn.Position = UDim2.new(0, 5, 0, 36 + (index - 1) * (TAB_HEIGHT + TAB_GAP))
	TabBtn.BackgroundTransparency = 1
	TabBtn.Text = "   " .. name
	TabBtn.TextColor3 = THEME.TextMuted
	TabBtn.Font = Enum.Font.GothamBold
	TabBtn.TextSize = 11.5
	TabBtn.TextXAlignment = Enum.TextXAlignment.Left

	local ActiveBar = Instance.new("Frame", TabBtn)
	ActiveBar.Size = UDim2.new(0, 3, 0, 16)
	ActiveBar.Position = UDim2.new(0, 2, 0.5, -8)
	ActiveBar.BackgroundColor3 = THEME.Accent
	ActiveBar.BorderSizePixel = 0
	ActiveBar.Visible = false
	Instance.new("UICorner", ActiveBar).CornerRadius = UDim.new(1, 0)

	local page = Instance.new("ScrollingFrame", ContentPanel)
	page.Size = UDim2.new(1, -12, 1, -34)
	page.Position = UDim2.new(0, 6, 0, 32)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = Color3.fromRGB(180, 180, 180)
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false

	local layout = Instance.new("UIListLayout", page)
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	TabBtn.MouseButton1Click:Connect(function()
		selectTab(index)
	end)

	tabButtons[index] = { Button = TabBtn, Bar = ActiveBar }
	tabPages[index] = page
end

-- ==========================================
-- 4B. HÀM TẠO THANH KÉO, NÚT TÍCH, NÚT BẤM
-- ==========================================
local function CreateSlider(page, titleText, minVal, maxVal, defaultVal, callback)
	local currentVal = math.clamp(defaultVal or minVal, minVal, maxVal)

	local Card = Instance.new("Frame", page)
	Card.Size = UDim2.new(1, -4, 0, 48)
	Card.BackgroundColor3 = THEME.CardBg
	Card.BackgroundTransparency = 0.1
	Card.BorderSizePixel = 0
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)

	local CardStroke = Instance.new("UIStroke", Card)
	CardStroke.Thickness = 1
	CardStroke.Color = Color3.fromRGB(255, 255, 255)
	CardStroke.Transparency = 0.91

	local Label = Instance.new("TextLabel", Card)
	Label.Size = UDim2.new(1, -95, 0, 20)
	Label.Position = UDim2.new(0, 10, 0, 5)
	Label.BackgroundTransparency = 1
	Label.Text = titleText
	Label.TextColor3 = THEME.TextMain
	Label.Font = Enum.Font.GothamBold
	Label.TextSize = 11.5
	Label.TextXAlignment = Enum.TextXAlignment.Left

	local ValueBox = Instance.new("TextLabel", Card)
	ValueBox.Size = UDim2.new(0, 74, 0, 19)
	ValueBox.Position = UDim2.new(1, -84, 0, 6)
	ValueBox.BackgroundColor3 = THEME.InputBg
	ValueBox.Text = tostring(currentVal)
	ValueBox.TextColor3 = THEME.TextMain
	ValueBox.Font = Enum.Font.GothamBold
	ValueBox.TextSize = 10.5
	Instance.new("UICorner", ValueBox).CornerRadius = UDim.new(0, 4)

	local TrackBg = Instance.new("Frame", Card)
	TrackBg.Size = UDim2.new(1, -20, 0, 4)
	TrackBg.Position = UDim2.new(0, 10, 0, 34)
	TrackBg.BackgroundColor3 = Color3.fromRGB(40, 44, 42)
	TrackBg.BorderSizePixel = 0
	Instance.new("UICorner", TrackBg).CornerRadius = UDim.new(1, 0)

	local pct0 = (currentVal - minVal) / (maxVal - minVal)
	local TrackFill = Instance.new("Frame", TrackBg)
	TrackFill.Size = UDim2.new(pct0, 0, 1, 0)
	TrackFill.BackgroundColor3 = THEME.AccentMuted
	TrackFill.BorderSizePixel = 0
	Instance.new("UICorner", TrackFill).CornerRadius = UDim.new(1, 0)

	local Knob = Instance.new("Frame", TrackBg)
	Knob.Size = UDim2.new(0, 9, 0, 9)
	Knob.Position = UDim2.new(pct0, -4, 0.5, -4)
	Knob.BackgroundColor3 = THEME.Accent
	Knob.BorderSizePixel = 0
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

	local Hitbox = Instance.new("TextButton", Card)
	Hitbox.Size = UDim2.new(1, -16, 0, 20)
	Hitbox.Position = UDim2.new(0, 8, 0, 26)
	Hitbox.BackgroundTransparency = 1
	Hitbox.Text = ""

	local sliding = false
	local function updateFromX(posX)
		local absX = TrackBg.AbsolutePosition.X
		local absW = TrackBg.AbsoluteSize.X
		if absW <= 0 then return end
		local pct = math.clamp((posX - absX) / absW, 0, 1)
		local val = math.floor((minVal + (maxVal - minVal) * pct) + 0.5)
		TrackFill.Size = UDim2.new(pct, 0, 1, 0)
		Knob.Position = UDim2.new(pct, -4, 0.5, -4)
		ValueBox.Text = tostring(val)
		if callback then callback(val) end
	end

	Hitbox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)
end

local function CreateToggle(page, titleText, defaultState, callback)
	local state = defaultState or false

	local Card = Instance.new("Frame", page)
	Card.Size = UDim2.new(1, -4, 0, 34)
	Card.BackgroundColor3 = THEME.CardBg
	Card.BackgroundTransparency = 0.1
	Card.BorderSizePixel = 0
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)

	local CardStroke = Instance.new("UIStroke", Card)
	CardStroke.Thickness = 1
	CardStroke.Color = Color3.fromRGB(255, 255, 255)
	CardStroke.Transparency = 0.91

	local Label = Instance.new("TextLabel", Card)
	Label.Size = UDim2.new(1, -40, 1, 0)
	Label.Position = UDim2.new(0, 10, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = titleText
	Label.TextColor3 = THEME.TextMain
	Label.Font = Enum.Font.GothamBold
	Label.TextSize = 11.5
	Label.TextXAlignment = Enum.TextXAlignment.Left

	local BoxBtn = Instance.new("TextButton", Card)
	BoxBtn.Size = UDim2.new(0, 18, 0, 18)
	BoxBtn.Position = UDim2.new(1, -28, 0.5, -9)
	BoxBtn.BackgroundTransparency = 1
	BoxBtn.Text = ""
	BoxBtn.AutoButtonColor = false
	Instance.new("UICorner", BoxBtn).CornerRadius = UDim.new(0, 3)

	local BoxStroke = Instance.new("UIStroke", BoxBtn)
	BoxStroke.Thickness = 1.4
	BoxStroke.Color = THEME.Accent
	BoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	local InnerFill = Instance.new("Frame", BoxBtn)
	InnerFill.AnchorPoint = Vector2.new(0.5, 0.5)
	InnerFill.Position = UDim2.new(0.5, 0, 0.5, 0)
	InnerFill.Size = state and UDim2.new(0, 10, 0, 10) or UDim2.new(0, 0, 0, 0)
	InnerFill.BackgroundColor3 = THEME.Accent
	InnerFill.BorderSizePixel = 0
	Instance.new("UICorner", InnerFill).CornerRadius = UDim.new(0, 2)

	BoxBtn.MouseButton1Click:Connect(function()
		state = not state
		local targetSize = state and UDim2.new(0, 10, 0, 10) or UDim2.new(0, 0, 0, 0)
		TweenService:Create(InnerFill, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Size = targetSize }):Play()
		if callback then callback(state) end
	end)
end

local function CreateButton(page, titleText, callback)
	local Button = Instance.new("TextButton", page)
	Button.Size = UDim2.new(1, -4, 0, 30)
	Button.BackgroundColor3 = THEME.CardBg
	Button.BackgroundTransparency = 0.1
	Button.BorderSizePixel = 0
	Button.AutoButtonColor = false
	Button.Text = titleText
	Button.TextColor3 = THEME.TextMain
	Button.Font = Enum.Font.GothamBold
	Button.TextSize = 11.5
	Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 5)

	Button.MouseButton1Click:Connect(function()
		if callback then callback() end
	end)
end

-- ==========================================
-- 5. BAY & FARM BOSS (ĐIỀU KHIỂN BỞI NÚT TÍCH TRONG TAB TỰ ĐỘNG FARM)
-- ==========================================
local FARM = {
	BotIndex = 10,           -- Vị trí boss trong workspace.Enemies (cố định 1 con để test)
	BotSpawn = nil,          -- Tuỳ chọn: CFrame chỗ boss đứng, dùng khi chưa thấy boss lần nào
	PitchAngle = -90,        -- Góc nằm úp khi bay (-90 là kiểu Above)
	MaxSpeed = 100,          -- Tốc độ bay tối đa (studs/giây), chỉnh ở đây nếu muốn nhanh/chậm hơn
	Accel = 220,             -- Độ tăng tốc (studs/giây mỗi giây) để bật và tắt không bị giật
	ArriveGain = 4,          -- Giảm tốc dần khi gần đích
	DescendRange = 40,       -- Khoảng cách ngang bắt đầu hạ xuống độ cao của boss
	CruiseClimb = 20,        -- Khi đi xa, bay cao hơn mặt đất bao nhiêu studs (không bay sát lòng đất)
	TurnSpeed = 6,           -- Tốc độ xoay thân
	LandSpeed = 120,         -- Tốc độ hạ xuống khi tắt chức năng (studs/giây)
	LandTimeout = 2,         -- Hạ xuống tối đa bao nhiêu giây rồi trả điều khiển
	StreamInterval = 2,      -- Khi không thấy boss, bao lâu gọi tải vùng quanh boss một lần
	AttackInterval = 0.2,    -- Khoảng cách giữa các lần đánh (giây)
	HoldForce = 1e5,         -- Lực giữ nhân vật không bị rơi (BodyVelocity)
	GyroTorque = 4e5,        -- Lực giữ góc thân (BodyGyro)
	GyroP = 20000,
	GyroD = 500
}

local farmState = {
	active = false,
	landing = false,
	landY = nil,
	landTimer = 0,
	speed = 0,
	yaw = 0,
	orient = CFrame.new(),
	bot = nil,
	botName = nil,           -- Tên boss, dùng để tìm lại khi boss tải lại hoặc hồi sinh
	lastGoal = nil,          -- Vị trí boss lần cuối thấy
	attackTimer = 0,
	streamTimer = 0,
	gyro = nil,
	hold = nil,
	collide = {}
}

local function getCharacterRig()
	local character = LocalPlayer.Character
	if not character then return nil end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then return nil end
	return character, humanoid, root
end

local function isEnemyAlive(enemy)
	local humanoid = enemy:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

-- Điểm đánh của boss: BrownSceneHair.Handle, nếu không có thì tìm Handle hoặc phần thân
local function getEnemyAnchor(enemy)
	local hair = enemy:FindFirstChild("BrownSceneHair")
	local handle = hair and hair:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		return handle
	end
	local anyHandle = enemy:FindFirstChild("Handle", true)
	if anyHandle and anyHandle:IsA("BasePart") then
		return anyHandle
	end
	local rootPart = enemy:FindFirstChild("HumanoidRootPart") or enemy.PrimaryPart
	if rootPart and rootPart:IsA("BasePart") then
		return rootPart
	end
	return enemy:FindFirstChildWhichIsA("BasePart", true)
end

-- Tìm boss còn sống. Không giới hạn khoảng cách.
local function findBot()
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then return nil end

	if farmState.bot and farmState.bot.Parent == folder and isEnemyAlive(farmState.bot) then
		return farmState.bot
	end

	-- Đã từng thấy boss: tìm lại con cùng tên gần vị trí cuối cùng
	if farmState.botName and farmState.lastGoal then
		local best, bestDist = nil, math.huge
		for _, enemy in ipairs(folder:GetChildren()) do
			if enemy.Name == farmState.botName and enemy:IsA("Model") and isEnemyAlive(enemy) then
				local anchor = getEnemyAnchor(enemy)
				if anchor then
					local d = (anchor.Position - farmState.lastGoal).Magnitude
					if d < bestDist then
						best, bestDist = enemy, d
					end
				end
			end
		end
		farmState.bot = best
		return best
	end

	-- Lần đầu: lấy theo vị trí trong danh sách
	local bot = folder:GetChildren()[FARM.BotIndex]
	if bot and bot:IsA("Model") and isEnemyAlive(bot) then
		farmState.bot = bot
		farmState.botName = bot.Name
		return bot
	end
	return nil
end

local function getGroundY(character, humanoid, root)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { character }
	local enemies = workspace:FindFirstChild("Enemies")
	if enemies then
		table.insert(ignore, enemies)
	end
	params.FilterDescendantsInstances = ignore
	local result = workspace:Raycast(root.Position, Vector3.new(0, -3000, 0), params)
	if result then
		return result.Position.Y + humanoid.HipHeight + root.Size.Y / 2
	end
	return nil
end

local function approach(current, goal, maxDelta)
	if current < goal then
		return math.min(current + maxDelta, goal)
	end
	return math.max(current - maxDelta, goal)
end

local function uprightRot()
	return CFrame.Angles(0, farmState.yaw, 0)
end

-- Tính vị trí kế tiếp của nhân vật.
-- Khi còn xa: bay ở độ cao trên mặt đất, không đi sát lòng đất.
-- Khi gần boss: hạ dần xuống độ cao của boss (kể cả khi boss ở dưới đất).
local function stepFlight(character, humanoid, root, hover, dt)
	local pos = root.Position
	local ground = getGroundY(character, humanoid, root)
	local horizontal = Vector3.new(hover.X - pos.X, 0, hover.Z - pos.Z).Magnitude
	local cruiseY = math.max(hover.Y, ground or hover.Y) + FARM.CruiseClimb
	local blend = math.clamp(horizontal / FARM.DescendRange, 0, 1)
	local target = Vector3.new(hover.X, hover.Y + (cruiseY - hover.Y) * blend, hover.Z)

	local offset = target - pos
	local dist = offset.Magnitude
	if dist < 0.01 then
		farmState.speed = 0
		return pos
	end

	local wanted = math.min(FARM.MaxSpeed, dist * FARM.ArriveGain)
	farmState.speed = approach(farmState.speed, wanted, FARM.Accel * dt)
	local step = math.min(farmState.speed * dt, dist)
	return pos + offset.Unit * step
end

-- Đặt vị trí và góc thân. Góc xoay đổi dần, không đổi đột ngột.
local function applyPose(root, pos, dt, goalRot)
	farmState.orient = farmState.orient:Lerp(goalRot, math.clamp(dt * FARM.TurnSpeed, 0, 1))
	root.CFrame = CFrame.new(pos) * farmState.orient
	root.AssemblyLinearVelocity = Vector3.zero
	if farmState.gyro then
		farmState.gyro.CFrame = goalRot
	end
end

local function applyNoclip(character)
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") and farmState.collide[part] == nil then
			farmState.collide[part] = part.CanCollide
		end
	end
	for part in pairs(farmState.collide) do
		if part.Parent then
			part.CanCollide = false
		end
	end
end

local function restoreCollide()
	for part, canCollide in pairs(farmState.collide) do
		if part.Parent then
			part.CanCollide = canCollide
		end
	end
	farmState.collide = {}
end

local function ensureWeapon(character, humanoid)
	if character:FindFirstChildOfClass("Tool") then return end
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	local tool = backpack and backpack:FindFirstChildOfClass("Tool")
	if tool then
		pcall(function()
			humanoid:EquipTool(tool)
		end)
	end
end

local function attack(character, bot, dt)
	farmState.attackTimer = farmState.attackTimer + dt
	if farmState.attackTimer < FARM.AttackInterval then return end
	farmState.attackTimer = 0
	local tool = character:FindFirstChildOfClass("Tool")
	if not tool then return end
	tool:Activate()
	local handle = tool:FindFirstChild("Handle")
	if handle then
		for _, part in ipairs(bot:GetChildren()) do
			if part:IsA("BasePart") then
				pcall(firetouchinterest, handle, part, 0)
				pcall(firetouchinterest, handle, part, 1)
			end
		end
	end
end

local function resetFarmState()
	farmState.active = false
	farmState.landing = false
	farmState.landY = nil
	farmState.landTimer = 0
	farmState.speed = 0
	farmState.bot = nil
	farmState.attackTimer = 0
	farmState.streamTimer = 0
	farmState.gyro = nil
	farmState.hold = nil
	farmState.collide = {}
end

local function startFarm(root, humanoid)
	local look = workspace.CurrentCamera.CFrame.LookVector
	farmState.yaw = math.atan2(-look.X, -look.Z)
	farmState.orient = root.CFrame.Rotation
	farmState.active = true
	farmState.landing = false
	farmState.speed = 0
	farmState.attackTimer = 0
	humanoid.PlatformStand = true

	local gyro = Instance.new("BodyGyro")
	gyro.MaxTorque = Vector3.new(FARM.GyroTorque, FARM.GyroTorque, FARM.GyroTorque)
	gyro.P = FARM.GyroP
	gyro.D = FARM.GyroD
	gyro.CFrame = farmState.orient
	gyro.Parent = root
	farmState.gyro = gyro

	local hold = Instance.new("BodyVelocity")
	hold.MaxForce = Vector3.new(FARM.HoldForce, FARM.HoldForce, FARM.HoldForce)
	hold.Velocity = Vector3.zero
	hold.Parent = root
	farmState.hold = hold
end

-- Trả điều khiển cho nhân vật ngay lập tức
local function stopFarm(humanoid, root)
	if farmState.gyro then farmState.gyro:Destroy() end
	if farmState.hold then farmState.hold:Destroy() end
	restoreCollide()
	if humanoid and humanoid.Parent then
		humanoid.PlatformStand = false
		pcall(function()
			humanoid:ChangeState(Enum.HumanoidStateType.Landed)
		end)
	end
	if root and root.Parent then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(root.Position) * uprightRot()
	end
	resetFarmState()
end

-- Khi tắt: hạ nhanh xuống đất rồi mới trả điều khiển (vẫn xuyên vật cản)
local function landStep(root, humanoid, dt)
	farmState.landTimer = farmState.landTimer + dt
	local pos = root.Position
	local targetY = farmState.landY or pos.Y
	local newY = math.max(targetY, pos.Y - FARM.LandSpeed * dt)
	applyPose(root, Vector3.new(pos.X, newY, pos.Z), dt, uprightRot())
	if newY <= targetY + 0.05 or farmState.landTimer >= FARM.LandTimeout then
		stopFarm(humanoid, root)
	end
end

RunService.Stepped:Connect(function()
	if not (farmState.active or farmState.landing) then return end
	local character = LocalPlayer.Character
	if character then
		applyNoclip(character)
	end
end)

RunService.Heartbeat:Connect(function(dt)
	if not ScreenGui.Parent then
		if farmState.active or farmState.landing then
			local _, humanoid, root = getCharacterRig()
			stopFarm(humanoid, root)
		end
		return
	end
	dt = math.min(dt, 0.1)

	local character, humanoid, root = getCharacterRig()
	if not character then
		if farmState.active or farmState.landing then
			resetFarmState()
		end
		return
	end

	if not Config.Enabled then
		if farmState.active and not farmState.landing then
			farmState.landing = true
			farmState.landTimer = 0
			farmState.landY = getGroundY(character, humanoid, root)
		end
		if farmState.landing then
			landStep(root, humanoid, dt)
		end
		return
	end

	farmState.landing = false
	if not farmState.active then
		startFarm(root, humanoid)
	end

	local bot = findBot()
	local goal = nil
	if bot then
		local anchor = getEnemyAnchor(bot)
		if anchor then
			goal = anchor.Position
			farmState.lastGoal = goal
		end
		if Config.AutoEquip then
			ensureWeapon(character, humanoid)
		end
		if Config.AutoAttack then
			attack(character, bot, dt)
		end
	elseif farmState.lastGoal then
		goal = farmState.lastGoal
		farmState.streamTimer = farmState.streamTimer - dt
		if farmState.streamTimer <= 0 then
			farmState.streamTimer = FARM.StreamInterval
			local around = farmState.lastGoal
			task.spawn(function()
				pcall(function()
					LocalPlayer:RequestStreamAroundAsync(around)
				end)
			end)
		end
	elseif FARM.BotSpawn then
		goal = FARM.BotSpawn.Position
	end

	local newPos = root.Position
	local goalRot = uprightRot()
	if goal then
		local hover = goal + Vector3.new(0, Config.SliderValue, 0)
		newPos = stepFlight(character, humanoid, root, hover, dt)
		goalRot = CFrame.Angles(0, farmState.yaw, 0) * CFrame.Angles(math.rad(FARM.PitchAngle), 0, 0)
	else
		farmState.speed = 0
	end
	applyPose(root, newPos, dt, goalRot)
end)

-- ==========================================
-- 6. CHỨC NĂNG CÁC TAB
-- ==========================================
local function reduceLag()
	pcall(function()
		Lighting.GlobalShadows = false
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		for _, effect in ipairs(Lighting:GetChildren()) do
			if effect:IsA("BlurEffect") or effect:IsA("SunRaysEffect") or effect:IsA("ColorCorrectionEffect")
				or effect:IsA("BloomEffect") or effect:IsA("DepthOfFieldEffect") then
				effect.Enabled = false
			end
		end
	end)
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
			obj.Enabled = false
		end
	end
end

-- Tab 1: Tự động Farm
CreateToggle(tabPages[1], "Bay & Farm Boss", Config.Enabled, function(isOn)
	Config.Enabled = isOn
end)
CreateSlider(tabPages[1], "Độ cao bay (0-50)", 0, 50, Config.SliderValue, function(value)
	Config.SliderValue = value
end)

-- Tab 2: Farm Quái
CreateToggle(tabPages[2], "Tự đánh quái", Config.AutoAttack, function(isOn)
	Config.AutoAttack = isOn
end)
CreateToggle(tabPages[2], "Tự trang bị vũ khí", Config.AutoEquip, function(isOn)
	Config.AutoEquip = isOn
end)

-- Tab 3: Chiến Đấu
for _, key in ipairs(SKILL_KEYS) do
	CreateToggle(tabPages[3], "Tự dùng skill " .. key, Config.Skills[key], function(isOn)
		Config.Skills[key] = isOn
	end)
end
CreateToggle(tabPages[3], "Tự bật Buso Haki", Config.BusoHaki, function(isOn)
	Config.BusoHaki = isOn
end)
CreateToggle(tabPages[3], "Tự bật Ken Haki", Config.KenHaki, function(isOn)
	Config.KenHaki = isOn
end)

-- Tab 4: Di Chuyển
CreateToggle(tabPages[4], "Chỉnh tốc độ đi", Config.SpeedOn, function(isOn)
	Config.SpeedOn = isOn
end)
CreateSlider(tabPages[4], "Tốc độ đi (16-100)", 16, 100, Config.WalkSpeed, function(value)
	Config.WalkSpeed = value
end)
CreateToggle(tabPages[4], "Chỉnh lực nhảy", Config.JumpOn, function(isOn)
	Config.JumpOn = isOn
end)
CreateSlider(tabPages[4], "Lực nhảy (50-150)", 50, 150, Config.JumpPower, function(value)
	Config.JumpPower = value
end)

-- Tab 5: Tiện Ích
CreateToggle(tabPages[5], "Chống AFK", Config.AntiAFK, function(isOn)
	Config.AntiAFK = isOn
end)
CreateToggle(tabPages[5], "Ẩn thông báo của game", Config.HideNotify, function(isOn)
	Config.HideNotify = isOn
end)
CreateToggle(tabPages[5], "Tắt âm thanh hiệu ứng", Config.MuteSound, function(isOn)
	Config.MuteSound = isOn
end)
CreateButton(tabPages[5], "Giảm lag / tăng FPS", reduceLag)

-- Vòng nền cho các tab
task.spawn(function()
	while true do
		task.wait(0.3)
		local character = getCharacterRig()
		if character then
			for _, key in ipairs(SKILL_KEYS) do
				if Config.Skills[key] then
					pcall(function()
						VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[key], false, game)
						VirtualInputManager:SendKeyEvent(false, Enum.KeyCode[key], false, game)
					end)
				end
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(2)
		local character = getCharacterRig()
		if character then
			if Config.BusoHaki and not character:FindFirstChild("HasBuso") then
				pcall(function()
					ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
				end)
			end
			if Config.KenHaki and not character:FindFirstChild("Highlight") then
				pcall(function()
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.K, false, game)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.K, false, game)
				end)
			end
		end
	end
end)

local walkChanged, jumpChanged = false, false
task.spawn(function()
	while true do
		task.wait(0.2)
		local _, humanoid = getCharacterRig()
		if humanoid then
			if Config.SpeedOn then
				humanoid.WalkSpeed = Config.WalkSpeed
				walkChanged = true
			elseif walkChanged then
				humanoid.WalkSpeed = 16
				walkChanged = false
			end
			if Config.JumpOn then
				humanoid.UseJumpPower = true
				humanoid.JumpPower = Config.JumpPower
				jumpChanged = true
			elseif jumpChanged then
				humanoid.JumpPower = 50
				jumpChanged = false
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.5)
		if Config.HideNotify then
			local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
			local notify = playerGui and playerGui:FindFirstChild("Notifications")
			if notify then
				for _, child in ipairs(notify:GetChildren()) do
					if child:IsA("GuiObject") then
						child.Visible = false
					end
				end
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		if Config.MuteSound then
			local origin = workspace:FindFirstChild("_WorldOrigin")
			local sounds = origin and origin:FindFirstChild("Sounds")
			if sounds then
				for _, sound in ipairs(sounds:GetDescendants()) do
					if sound:IsA("Sound") then
						sound.Volume = 0
					end
				end
			end
		end
	end
end)

LocalPlayer.Idled:Connect(function()
	if Config.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

selectTab(1)

local isOpen = true
makeDraggable(Topbar, MainFrame)
makeDraggable(ToggleBtn, ToggleBtn, function()
	isOpen = not isOpen
	MainFrame.Visible = isOpen
end)

-- Hiện thông báo ngay khi tải xong script
ShowNotification("Bơ Hub", "Đã tải giao diện thành công!", 3)
