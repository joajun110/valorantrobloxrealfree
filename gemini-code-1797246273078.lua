local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local API_URL = "https://kiss-bwl6.onrender.com/api/verify"
local DISCORD_INVITE = "https://discord.gg/tRKAHuJdMd"
local KEY_FILE = "rookie_poopping_key.txt"

local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

local function getGuiRoot()
	local ok, h = pcall(function() return gethui and gethui() or CoreGui end)
	return (ok and h) or player:WaitForChild("PlayerGui")
end

local function copyInvite()
	if type(setclipboard) == "function" then
		pcall(setclipboard, DISCORD_INVITE)
		return true
	end
	if type(toclipboard) == "function" then
		pcall(toclipboard, DISCORD_INVITE)
		return true
	end
	return false
end

local function getHwid()
	if type(gethwid) == "function" then
		local ok, h = pcall(gethwid)
		if ok and h then return tostring(h) end
	end
	return tostring(player.UserId) .. "_" .. game.JobId
end

local function verifyKey(keyStr)
	local trimmed = tostring(keyStr or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if not trimmed:match("^poopping%d+$") then
		return false, "형식 오류 (poopping+숫자)"
	end

	local payload = HttpService:JSONEncode({
		key = trimmed,
		hwid = getHwid(),
	})

	local reqFn = (syn and syn.request) or http_request or request
	local rawBody = nil

	if reqFn then
		local ok, res = pcall(reqFn, {
			Url = API_URL,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = payload,
		})
		if ok and res and res.Body then rawBody = res.Body end
	else
		local ok, res = pcall(function()
			return HttpService:PostAsync(API_URL, payload, Enum.HttpContentType.ApplicationJson)
		end)
		if ok then rawBody = res end
	end

	if not rawBody then
		return false, "서버 연결 실패"
	end

	local okDec, data = pcall(function() return HttpService:JSONDecode(rawBody) end)
	if not okDec or type(data) ~= "table" then
		return false, "응답 파싱 실패"
	end

	if data.valid == true then
		pcall(function()
			if writefile then writefile(KEY_FILE, trimmed) end
		end)
		return true, "인증 완료"
	end

	return false, tostring(data.reason or "유효하지 않은 키")
end

local function showKeyGate(onUnlocked)
	local parent = getGuiRoot()
	pcall(function()
		if parent:FindFirstChild("PooppingKeyGate") then
			parent.PooppingKeyGate:Destroy()
		end
	end)

	local gui = Instance.new("ScreenGui")
	gui.Name = "PooppingKeyGate"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 1000000
	gui.Parent = parent

	local card = Instance.new("Frame")
	card.Size = UDim2.fromOffset(380, 200)
	card.Position = UDim2.new(0.5, -190, 0.5, -100)
	card.BackgroundColor3 = Color3.fromRGB(16, 17, 22)
	card.BorderSizePixel = 0
	card.Parent = gui
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", card)
	st.Color = Color3.fromRGB(52, 56, 70)
	st.Thickness = 1.2

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -24, 0, 24)
	title.Position = UDim2.fromOffset(12, 10)
	title.BackgroundTransparency = 1
	title.Text = "ROOKIE // KEY SYSTEM"
	title.TextColor3 = Color3.fromRGB(245, 247, 252)
	title.Font = Enum.Font.Code
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = card

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -24, 0, 34)
	box.Position = UDim2.fromOffset(12, 42)
	box.BackgroundColor3 = Color3.fromRGB(24, 26, 33)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.PlaceholderText = "poopping123456"
	box.Text = ""
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.Code
	box.TextSize = 13
	box.Parent = card
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

	if isfile and readfile and isfile(KEY_FILE) then
		pcall(function() box.Text = readfile(KEY_FILE) end)
	end

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, -24, 0, 20)
	status.Position = UDim2.fromOffset(12, 82)
	status.BackgroundTransparency = 1
	status.Text = "키 받기로 디스코드 링크 복사 후 키 입력"
	status.TextColor3 = Color3.fromRGB(155, 162, 180)
	status.Font = Enum.Font.Code
	status.TextSize = 12
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Parent = card

	local getKeyBtn = Instance.new("TextButton")
	getKeyBtn.Size = UDim2.new(0.5, -16, 0, 34)
	getKeyBtn.Position = UDim2.fromOffset(12, 114)
	getKeyBtn.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
	getKeyBtn.Text = "키 받기"
	getKeyBtn.TextColor3 = Color3.fromRGB(245, 247, 252)
	getKeyBtn.Font = Enum.Font.Code
	getKeyBtn.TextSize = 13
	getKeyBtn.BorderSizePixel = 0
	getKeyBtn.Parent = card
	Instance.new("UICorner", getKeyBtn).CornerRadius = UDim.new(0, 6)

	local verifyBtn = Instance.new("TextButton")
	verifyBtn.Size = UDim2.new(0.5, -16, 0, 34)
	verifyBtn.Position = UDim2.new(0.5, 4, 0, 114)
	verifyBtn.BackgroundColor3 = Color3.fromRGB(72, 126, 232)
	verifyBtn.Text = "인증"
	verifyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	verifyBtn.Font = Enum.Font.Code
	verifyBtn.TextSize = 13
	verifyBtn.BorderSizePixel = 0
	verifyBtn.Parent = card
	Instance.new("UICorner", verifyBtn).CornerRadius = UDim.new(0, 6)

	local linkBox = Instance.new("TextBox")
	linkBox.Size = UDim2.new(1, -24, 0, 24)
	linkBox.Position = UDim2.fromOffset(12, 158)
	linkBox.BackgroundTransparency = 1
	linkBox.TextEditable = false
	linkBox.ClearTextOnFocus = false
	linkBox.Text = DISCORD_INVITE
	linkBox.TextColor3 = Color3.fromRGB(115, 165, 255)
	linkBox.Font = Enum.Font.Code
	linkBox.TextSize = 11
	linkBox.TextXAlignment = Enum.TextXAlignment.Left
	linkBox.Parent = card

	getKeyBtn.MouseButton1Click:Connect(function()
		if copyInvite() then
			status.Text = "디스코드 초대 링크 복사됨"
		else
			status.Text = "자동 복사 미지원 — 아래 링크 복사"
		end
	end)

	verifyBtn.MouseButton1Click:Connect(function()
		status.Text = "검증 중..."
		local ok, msg = verifyKey(box.Text)
		status.Text = msg
		if ok then
			task.wait(0.2)
			gui:Destroy()
			onUnlocked()
		end
	end)
end

local function startMainCheat()
	local Config = {
		MenuOpen = true,
		MenuKey = Enum.KeyCode.F,
		Aimbot = {
			Enabled = false,
			AlwaysLock = false,
			TargetHead = true,
			Prediction = false,
			WallCheck = true,
			TeamCheck = true,
			ShowFOV = true,
			FOV = 220,
			Strength = 100,
		},
		ESP = {
			Enabled = false,
			Boxes = true,
			Health = true,
			Tags = true,
			TeamCheck = true,
			MaxDist = 1200,
		},
		Misc = {
			RageMode = false,
			ThirdPerson = false,
			AutoFire = false,
			CamDist = 11,
			CamSide = 3,
			Spinbot = false,
			SpinSpeed = 38,
			SpeedBoost = false,
			WalkSpeed = 24,
			JumpBoost = false,
			JumpPower = 62,
		},
		UI = {
			Width = 520,
			Height = 320,
		},
	}

	pcall(function()
		local r = getGuiRoot()
		if r:FindFirstChild("RookieCompactUI") then r.RookieCompactUI:Destroy() end
		local pg = player:FindFirstChild("PlayerGui")
		if pg and pg:FindFirstChild("RookieCompactUI") then pg.RookieCompactUI:Destroy() end
	end)

	local gui = Instance.new("ScreenGui")
	gui.Name = "RookieCompactUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 1000
	gui.Parent = getGuiRoot()

	local C_BG = Color3.fromRGB(11, 12, 15)
	local C_PANEL = Color3.fromRGB(16, 17, 22)
	local C_ROW = Color3.fromRGB(24, 26, 33)
	local C_BORDER = Color3.fromRGB(52, 56, 70)
	local C_ACCENT = Color3.fromRGB(72, 126, 232)
	local C_TEXT = Color3.fromRGB(245, 247, 252)
	local C_MUTED = Color3.fromRGB(155, 162, 180)
	local C_OFF = Color3.fromRGB(42, 45, 56)

	local win = Instance.new("Frame")
	win.Size = UDim2.fromOffset(Config.UI.Width, Config.UI.Height)
	win.Position = UDim2.fromOffset(80, 80)
	win.BackgroundColor3 = C_BG
	win.BorderSizePixel = 0
	win.Visible = Config.MenuOpen
	win.Parent = gui
	local winStroke = Instance.new("UIStroke", win)
	winStroke.Color = C_BORDER
	winStroke.Thickness = 1.2

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 22)
	topBar.BackgroundColor3 = C_PANEL
	topBar.BorderSizePixel = 0
	topBar.Parent = win

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -12, 1, 0)
	titleLbl.Position = UDim2.fromOffset(6, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "ROOKIE // RIVALS  -  COMPACT [F]"
	titleLbl.TextColor3 = C_TEXT
	titleLbl.Font = Enum.Font.Code
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = topBar

	do
		local drag, startInp, startPos = false, Vector3.zero, win.Position
		topBar.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then
				drag, startInp, startPos = true, i.Position, win.Position
			end
		end)
		UserInputService.InputChanged:Connect(function(i)
			if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
				local d = i.Position - startInp
				win.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
			end
		end)
		UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
		end)
	end

	local resizeHandle = Instance.new("TextButton")
	resizeHandle.Name = "ResizeHandle"
	resizeHandle.Size = UDim2.fromOffset(14, 14)
	resizeHandle.Position = UDim2.new(1, -14, 1, -14)
	resizeHandle.BackgroundColor3 = C_PANEL
	resizeHandle.Text = "◢"
	resizeHandle.TextColor3 = C_MUTED
	resizeHandle.Font = Enum.Font.Code
	resizeHandle.TextSize = 11
	resizeHandle.BorderSizePixel = 0
	resizeHandle.AutoButtonColor = false
	resizeHandle.ZIndex = 20
	resizeHandle.Parent = win
	local rhStroke = Instance.new("UIStroke", resizeHandle)
	rhStroke.Color = C_BORDER
	rhStroke.Thickness = 1

	do
		local resizing, startInp, startW, startH = false, Vector3.zero, Config.UI.Width, Config.UI.Height
		resizeHandle.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then
				resizing = true
				startInp = i.Position
				startW = win.AbsoluteSize.X
				startH = win.AbsoluteSize.Y
				resizeHandle.TextColor3 = C_ACCENT
			end
		end)
		UserInputService.InputChanged:Connect(function(i)
			if resizing and i.UserInputType == Enum.UserInputType.MouseMovement then
				local dx = i.Position.X - startInp.X
				local dy = i.Position.Y - startInp.Y
				local newW = math.clamp(math.floor(startW + dx), 380, 960)
				local newH = math.clamp(math.floor(startH + dy), 240, 680)
				Config.UI.Width = newW
				Config.UI.Height = newH
				win.Size = UDim2.fromOffset(newW, newH)
			end
		end)
		UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 and resizing then
				resizing = false
				resizeHandle.TextColor3 = C_MUTED
			end
		end)
	end

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, 0, 0, 22)
	tabBar.Position = UDim2.fromOffset(0, 22)
	tabBar.BackgroundColor3 = C_BG
	tabBar.BorderSizePixel = 0
	tabBar.Parent = win
	local tabStroke = Instance.new("UIStroke", tabBar)
	tabStroke.Color = C_BORDER
	tabStroke.Thickness = 1

	local tabLayout = Instance.new("UIListLayout", tabBar)
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -8, 1, -50)
	body.Position = UDim2.fromOffset(4, 46)
	body.BackgroundTransparency = 1
	body.Parent = win

	local tabBtns, tabPages, refreshers = {}, {}, {}

	local function selectTab(name)
		for k, p in pairs(tabPages) do p.Visible = (k == name) end
		for k, b in pairs(tabBtns) do
			b.BackgroundColor3 = (k == name) and C_ACCENT or C_PANEL
			b.TextColor3 = (k == name) and Color3.new(1, 1, 1) or C_MUTED
		end
	end

	local function makeTab(name, order, leftWidthScale, leftWidthOff, leftHeader, rightHeader, useListLeft, useListRight)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.2, 0, 1, 0)
		b.LayoutOrder = order
		b.Text = name
		b.Font = Enum.Font.Code
		b.TextSize = 14
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.Parent = tabBar
		local s = Instance.new("UIStroke", b)
		s.Color = C_BORDER
		s.Thickness = 1
		b.MouseButton1Click:Connect(function() selectTab(name) end)
		tabBtns[name] = b

		local page = Instance.new("Frame")
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.Visible = false
		page.Parent = body

		local lScale = leftWidthScale or 0.5
		local lOff = leftWidthOff or -3

		local function makeCol(posScale, posOff, sizeScale, sizeOff, header, addList)
			local box = Instance.new("Frame")
			box.Size = UDim2.new(sizeScale, sizeOff, 1, 0)
			box.Position = UDim2.new(posScale, posOff, 0, 0)
			box.BackgroundColor3 = C_PANEL
			box.BorderSizePixel = 0
			box.Parent = page
			local bs = Instance.new("UIStroke", box)
			bs.Color = C_BORDER
			bs.Thickness = 1

			local hBar = Instance.new("Frame")
			hBar.Size = UDim2.new(1, 0, 0, 18)
			hBar.BackgroundColor3 = C_ROW
			hBar.BorderSizePixel = 0
			hBar.Parent = box

			local hLine = Instance.new("Frame")
			hLine.Size = UDim2.new(1, 0, 0, 1)
			hLine.Position = UDim2.new(0, 0, 1, -1)
			hLine.BackgroundColor3 = C_ACCENT
			hLine.BorderSizePixel = 0
			hBar.Parent = box

			local hLbl = Instance.new("TextLabel")
			hLbl.Size = UDim2.new(1, -6, 1, 0)
			hLbl.Position = UDim2.fromOffset(4, 0)
			hLbl.BackgroundTransparency = 1
			hLbl.Text = header
			hLbl.TextColor3 = C_TEXT
			hLbl.Font = Enum.Font.Code
			hLbl.TextSize = 13
			hLbl.TextXAlignment = Enum.TextXAlignment.Center
			hLbl.Parent = hBar

			local sf = Instance.new("ScrollingFrame")
			sf.Size = UDim2.new(1, 0, 1, -18)
			sf.Position = UDim2.fromOffset(0, 18)
			sf.BackgroundTransparency = 1
			sf.ScrollBarThickness = 2
			sf.CanvasSize = UDim2.new()
			sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
			sf.Parent = box

			if addList ~= false then
				local l = Instance.new("UIListLayout", sf)
				l.Padding = UDim.new(0, 2)
			end
			local p = Instance.new("UIPadding", sf)
			p.PaddingTop = UDim.new(0, 3)
			p.PaddingLeft = UDim.new(0, 3)
			p.PaddingRight = UDim.new(0, 3)
			p.PaddingBottom = UDim.new(0, 3)
			return sf
		end

		tabPages[name] = page
		return makeCol(0, 0, lScale, lOff, leftHeader or (name .. " // CORE"), useListLeft),
			makeCol(lScale, 3, 1 - lScale, -3 - math.max(0, lOff), rightHeader or (name .. " // TUNE"), useListRight)
	end

	local function addToggle(parent, label, getFn, setFn)
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, 0, 0, 20)
		row.BackgroundColor3 = C_ROW
		row.Text = ""
		row.BorderSizePixel = 0
		row.AutoButtonColor = false
		row.Parent = parent
		local rs = Instance.new("UIStroke", row)
		rs.Color = C_BORDER
		rs.Thickness = 1

		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(12, 12)
		box.Position = UDim2.new(0, 4, 0.5, -6)
		box.BorderSizePixel = 0
		box.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -22, 1, 0)
		lbl.Position = UDim2.fromOffset(20, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = label
		lbl.TextColor3 = C_TEXT
		lbl.Font = Enum.Font.Code
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local function sync()
			box.BackgroundColor3 = getFn() and C_ACCENT or C_OFF
		end
		row.MouseButton1Click:Connect(function() setFn(not getFn()); sync() end)
		table.insert(refreshers, sync)
		sync()
	end

	local function addSlider(parent, label, minV, maxV, getFn, setFn)
		local holder = Instance.new("Frame")
		holder.Size = UDim2.new(1, 0, 0, 26)
		holder.BackgroundColor3 = C_ROW
		holder.BorderSizePixel = 0
		holder.Parent = parent
		local hs = Instance.new("UIStroke", holder)
		hs.Color = C_BORDER
		hs.Thickness = 1

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -8, 0, 14)
		lbl.Position = UDim2.fromOffset(4, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = C_TEXT
		lbl.Font = Enum.Font.Code
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = holder

		local track = Instance.new("TextButton")
		track.Size = UDim2.new(1, -8, 0, 8)
		track.Position = UDim2.fromOffset(4, 15)
		track.BackgroundColor3 = C_OFF
		track.Text = ""
		track.BorderSizePixel = 0
		track.AutoButtonColor = false
		track.Parent = holder

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = C_ACCENT
		fill.BorderSizePixel = 0
		fill.Parent = track

		local function apply(v)
			local r = math.clamp(math.floor(v + 0.5), minV, maxV)
			setFn(r)
			local a = math.clamp((r - minV) / math.max(maxV - minV, 1), 0, 1)
			fill.Size = UDim2.fromScale(a, 1)
			lbl.Text = string.format("%s: %d", label, r)
		end

		local holding = false
		local function setX(x)
			local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			apply(minV + (maxV - minV) * a)
		end
		track.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then holding = true; setX(i.Position.X) end
		end)
		UserInputService.InputChanged:Connect(function(i)
			if holding and i.UserInputType == Enum.UserInputType.MouseMovement then setX(i.Position.X) end
		end)
		UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then holding = false end
		end)
		table.insert(refreshers, function() apply(getFn()) end)
		apply(getFn())
	end

	local function addBtn(parent, text, fn)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, 22)
		b.BackgroundColor3 = C_ROW
		b.Text = text
		b.TextColor3 = C_TEXT
		b.Font = Enum.Font.Code
		b.TextSize = 13
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.Parent = parent
		local bs = Instance.new("UIStroke", b)
		bs.Color = C_BORDER
		bs.Thickness = 1
		b.MouseButton1Click:Connect(fn)
	end

	local aimL, aimR = makeTab("AIM", 1)
	local espL, espR = makeTab("ESP", 2)
	local miscL, miscR = makeTab("MISC", 3)
	local skinL, skinR = makeTab("SKIN", 4, 0.27, -3, "SKIN // WEAPONS", "SKIN // SKINS", true, false)
	local cfgL, cfgR = makeTab("CFG", 5)

	addToggle(aimL, "Enabled", function() return Config.Aimbot.Enabled end, function(v) Config.Aimbot.Enabled = v end)
	addToggle(aimL, "Always Lock", function() return Config.Aimbot.AlwaysLock end, function(v) Config.Aimbot.AlwaysLock = v end)
	addToggle(aimL, "Head Priority", function() return Config.Aimbot.TargetHead end, function(v) Config.Aimbot.TargetHead = v end)
	addToggle(aimL, "Predict Move", function() return Config.Aimbot.Prediction end, function(v) Config.Aimbot.Prediction = v end)
	addToggle(aimL, "Wall Check", function() return Config.Aimbot.WallCheck end, function(v) Config.Aimbot.WallCheck = v end)
	addToggle(aimL, "Team Check", function() return Config.Aimbot.TeamCheck end, function(v) Config.Aimbot.TeamCheck = v end)
	addToggle(aimL, "Show FOV", function() return Config.Aimbot.ShowFOV end, function(v) Config.Aimbot.ShowFOV = v end)
	addSlider(aimR, "FOV", 40, 500, function() return Config.Aimbot.FOV end, function(v) Config.Aimbot.FOV = v end)
	addSlider(aimR, "Strength %", 10, 100, function() return Config.Aimbot.Strength end, function(v) Config.Aimbot.Strength = v end)

	addToggle(espL, "ESP Enabled", function() return Config.ESP.Enabled end, function(v) Config.ESP.Enabled = v end)
	addToggle(espL, "Box ESP", function() return Config.ESP.Boxes end, function(v) Config.ESP.Boxes = v end)
	addToggle(espL, "Health Bar", function() return Config.ESP.Health end, function(v) Config.ESP.Health = v end)
	addToggle(espL, "Info Tags", function() return Config.ESP.Tags end, function(v) Config.ESP.Tags = v end)
	addToggle(espL, "Team Check", function() return Config.ESP.TeamCheck end, function(v) Config.ESP.TeamCheck = v end)
	addSlider(espR, "Max Dist", 100, 3000, function() return Config.ESP.MaxDist end, function(v) Config.ESP.MaxDist = v end)

	local resetCameraMode
	addToggle(miscL, "Rage Mode", function() return Config.Misc.RageMode end, function(v)
		Config.Misc.RageMode = v
		if v then Config.Misc.ThirdPerson = true end
	end)
	addToggle(miscL, "3rd Person", function() return Config.Misc.ThirdPerson end, function(v)
		Config.Misc.ThirdPerson = v
		if not v and resetCameraMode then resetCameraMode() end
	end)
	addToggle(miscL, "Auto Fire", function() return Config.Misc.AutoFire end, function(v) Config.Misc.AutoFire = v end)
	addToggle(miscL, "Spinbot", function() return Config.Misc.Spinbot end, function(v) Config.Misc.Spinbot = v end)
	addToggle(miscL, "Speed", function() return Config.Misc.SpeedBoost end, function(v) Config.Misc.SpeedBoost = v end)
	addToggle(miscL, "Jump", function() return Config.Misc.JumpBoost end, function(v) Config.Misc.JumpBoost = v end)
	addSlider(miscR, "Cam Dist", 4, 24, function() return Config.Misc.CamDist end, function(v) Config.Misc.CamDist = v end)
	addSlider(miscR, "Cam Side", -6, 6, function() return Config.Misc.CamSide end, function(v) Config.Misc.CamSide = v end)
	addSlider(miscR, "Spin", 5, 80, function() return Config.Misc.SpinSpeed end, function(v) Config.Misc.SpinSpeed = v end)
	addSlider(miscR, "WalkSpeed", 16, 65, function() return Config.Misc.WalkSpeed end, function(v) Config.Misc.WalkSpeed = v end)
	addSlider(miscR, "JumpPower", 50, 120, function() return Config.Misc.JumpPower end, function(v) Config.Misc.JumpPower = v end)

	-- SKIN CHANGER
	do
		local SKIN_UNIVERSE = 10768266283
		local WAIT_SECONDS = 15
		local SKIN_LABELS = {
			AK = "Vandal",
			Harpoon = "Operator",
			Ranger = "Guardian",
			Revolver = "Sheriff",
			Scattergun = "Judge",
			SilentSMG = "Spectre",
		}

		local function showSkinMsg(msg)
			for _, child in ipairs(skinR:GetChildren()) do
				if not child:IsA("UIPadding") then
					child:Destroy()
				end
			end
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, 0, 0, 44)
			lbl.BackgroundColor3 = C_ROW
			lbl.TextColor3 = C_MUTED
			lbl.Font = Enum.Font.Code
			lbl.TextSize = 12
			lbl.TextWrapped = true
			lbl.Text = msg
			lbl.Parent = skinR
			local s = Instance.new("UIStroke", lbl)
			s.Color = C_BORDER
			s.Thickness = 1
		end

		if game.GameId ~= SKIN_UNIVERSE then
			showSkinMsg("Skin Changer: unsupported game (Universe " .. tostring(game.GameId) .. ")")
		else
			local okInit, errInit = pcall(function()
				local function findNode(root, ...)
					local current = root
					for _, name in ipairs({ ... }) do
						local child = current:WaitForChild(name, WAIT_SECONDS)
						assert(child, "Skin changer: " .. current:GetFullName() .. "." .. name .. " is missing")
						current = child
					end
					return current
				end

				local shared = findNode(ReplicatedStorage, "Shared", "Config")
				local catalog = require(findNode(shared, "SkinCatalog"))
				local models = require(findNode(shared, "SkinModels"))
				local state = require(findNode(player, "PlayerScripts", "Client", "Controllers", "SkinState"))
				assert(type(catalog.byId) == "table" and type(models.entries) == "table", "Skin changer: the skin catalog changed")
				assert(
					type(state.get) == "function" and type(state.changed) == "table" and type(state.changed.Fire) == "function",
					"Skin changer: the skin state changed"
				)

				local weapons, byId = {}, {}
				for _, entry in ipairs(models.entries) do
					local definition = catalog.byId[entry.skinId]
					if definition and definition.weaponId == entry.weaponId then
						local weapon = byId[entry.weaponId]
						if not weapon then
							local standard = catalog.standardByWeapon and catalog.byId[catalog.standardByWeapon[entry.weaponId]]
							weapon = {
								id = entry.weaponId,
								label = SKIN_LABELS[entry.weaponId] or entry.weaponId,
								skins = { { name = "Default", image = standard and standard.iconAssetId or "" } },
							}
							byId[entry.weaponId] = weapon
							table.insert(weapons, weapon)
						end
						table.insert(weapon.skins, {
							id = entry.skinId,
							name = definition.displayName,
							image = definition.iconAssetId or "",
						})
					end
				end
				assert(#weapons > 0, "Skin changer: the skin catalog is empty")
				table.sort(weapons, function(a, b)
					return a.label < b.label
				end)

				local selected = {}
				local original = state.get
				local function replacement()
					local snapshot = original()
					if snapshot then
						for weaponId, skinId in pairs(selected) do
							snapshot.equipped[weaponId] = skinId
						end
					end
					return snapshot
				end
				local function refresh()
					local snapshot = state.get()
					if snapshot then
						state.changed:Fire(snapshot)
					end
				end

				local weaponTabs = {}
				local function showWeaponSkins(weapon)
					for id, tab in pairs(weaponTabs) do
						tab.BackgroundColor3 = (id == weapon.id) and C_ACCENT or C_ROW
						tab.TextColor3 = (id == weapon.id) and Color3.new(1, 1, 1) or C_TEXT
					end
					for _, child in ipairs(skinR:GetChildren()) do
						if not child:IsA("UIPadding") then
							child:Destroy()
						end
					end
					skinR.CanvasPosition = Vector2.zero

					local skinGrid = Instance.new("UIGridLayout")
					skinGrid.CellPadding = UDim2.fromOffset(4, 4)
					skinGrid.CellSize = UDim2.fromOffset(106, 78)
					skinGrid.SortOrder = Enum.SortOrder.LayoutOrder
					skinGrid.Parent = skinR

					local cards = {}
					local function paint()
						for skin, card in pairs(cards) do
							card.BackgroundColor3 = (selected[weapon.id] == skin.id) and C_ACCENT or C_ROW
						end
					end

					for index, skin in ipairs(weapon.skins) do
						local card = Instance.new("TextButton")
						card.Name = skin.name
						card.LayoutOrder = index
						card.BackgroundColor3 = C_ROW
						card.Text = ""
						card.BorderSizePixel = 0
						card.AutoButtonColor = false
						card.Parent = skinR
						local cs = Instance.new("UIStroke", card)
						cs.Color = C_BORDER
						cs.Thickness = 1

						local img = Instance.new("ImageLabel")
						img.BackgroundTransparency = 1
						img.Image = skin.image
						img.Position = UDim2.fromOffset(4, 3)
						img.Size = UDim2.new(1, -8, 1, -22)
						img.ScaleType = Enum.ScaleType.Fit
						img.Parent = card

						local nameLbl = Instance.new("TextLabel")
						nameLbl.BackgroundTransparency = 1
						nameLbl.Font = Enum.Font.Code
						nameLbl.Position = UDim2.new(0, 3, 1, -18)
						nameLbl.Size = UDim2.new(1, -6, 0, 16)
						nameLbl.Text = skin.name
						nameLbl.TextColor3 = C_TEXT
						nameLbl.TextSize = 11
						nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
						nameLbl.Parent = card

						cards[skin] = card
						card.MouseButton1Click:Connect(function()
							selected[weapon.id] = skin.id
							paint()
							refresh()
						end)
					end
					paint()
				end

				for _, weapon in ipairs(weapons) do
					local tab = Instance.new("TextButton")
					tab.Name = weapon.label
					tab.Size = UDim2.new(1, 0, 0, 20)
					tab.BackgroundColor3 = C_ROW
					tab.Text = weapon.label
					tab.TextColor3 = C_TEXT
					tab.Font = Enum.Font.Code
					tab.TextSize = 12
					tab.BorderSizePixel = 0
					tab.AutoButtonColor = false
					tab.Parent = skinL
					local ts = Instance.new("UIStroke", tab)
					ts.Color = C_BORDER
					ts.Thickness = 1
					weaponTabs[weapon.id] = tab
					tab.MouseButton1Click:Connect(function()
						showWeaponSkins(weapon)
					end)
				end

				state.get = replacement
				showWeaponSkins(weapons[1])
			end)

			if not okInit then
				showSkinMsg("Skin Changer error: " .. tostring(errInit))
			end
		end
	end

	local CFG_PATH = "rookie_compact_cfg.json"
	addBtn(cfgL, "Save Config", function()
		if writefile then pcall(writefile, CFG_PATH, HttpService:JSONEncode(Config)) end
	end)
	addBtn(cfgR, "Load Config", function()
		if isfile and readfile and isfile(CFG_PATH) then
			local ok, d = pcall(function() return HttpService:JSONDecode(readfile(CFG_PATH)) end)
			if ok and type(d) == "table" then
				for grp, tbl in pairs(d) do
					if Config[grp] and type(tbl) == "table" then
						for k, v in pairs(tbl) do if Config[grp][k] ~= nil then Config[grp][k] = v end end
					end
				end
				if Config.UI and Config.UI.Width and Config.UI.Height then
					win.Size = UDim2.fromOffset(
						math.clamp(Config.UI.Width, 380, 960),
						math.clamp(Config.UI.Height, 240, 680)
					)
				end
				for _, fn in ipairs(refreshers) do fn() end
			end
		end
	end)
	addBtn(cfgR, "Reset Size", function()
		Config.UI.Width = 520
		Config.UI.Height = 320
		win.Size = UDim2.fromOffset(520, 320)
	end)

	selectTab("AIM")

	local hasDrawing = pcall(function() return Drawing and Drawing.new end)
	local function newD(cls, props)
		if not hasDrawing then return nil end
		local ok, o = pcall(Drawing.new, cls)
		if not ok or not o then return nil end
		for k, v in pairs(props) do o[k] = v end
		return o
	end

	local fovCircle = newD("Circle", {
		Thickness = 1.5, NumSides = 64, Filled = false,
		Color = C_ACCENT, Transparency = 0.8, Visible = false,
	})

	local espCache = {}
	local function makeEsp(plr)
		if espCache[plr] then return end
		espCache[plr] = {
			BoxOut = newD("Square", { Thickness = 3, Filled = false, Color = Color3.new(0, 0, 0), Transparency = 0.75, Visible = false }),
			Box = newD("Square", { Thickness = 1.5, Filled = false, Transparency = 1, Visible = false }),
			HpBg = newD("Line", { Thickness = 4, Color = Color3.fromRGB(20, 20, 24), Transparency = 0.85, Visible = false }),
			HpBar = newD("Line", { Thickness = 2, Color = Color3.fromRGB(80, 255, 130), Transparency = 1, Visible = false }),
			Tag = newD("Text", { Size = 13, Center = true, Outline = true, Color = Color3.new(1, 1, 1), Visible = false }),
		}
	end

	local function hideEsp(e)
		for _, d in pairs(e) do if d then d.Visible = false end end
	end

	local function dropEsp(plr)
		local e = espCache[plr]
		if not e then return end
		for _, d in pairs(e) do pcall(function() d:Remove() end) end
		espCache[plr] = nil
	end

	for _, p in ipairs(Players:GetPlayers()) do if p ~= player then makeEsp(p) end end
	Players.PlayerAdded:Connect(function(p) if p ~= player then makeEsp(p) end end)
	Players.PlayerRemoving:Connect(dropEsp)

	local function isEnemy(plr)
		if not plr or plr == player then return false end
		local myT = player.Team and tostring(player.Team) or tostring(player:GetAttribute("Team") or "")
		local thT = plr.Team and tostring(plr.Team) or tostring(plr:GetAttribute("Team") or "")
		if myT ~= "" and thT ~= "" then return myT ~= thT end
		return true
	end

	local function findHeadPart(char)
		for _, name in ipairs({ "HeadHitbox", "HitboxHead", "Head" }) do
			local p = char:FindFirstChild(name)
			if p and p:IsA("BasePart") then return p end
		end
		return nil
	end

	local function getAimPt(cam, char)
		local head = findHeadPart(char)
		local ut = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		local hrp = char:FindFirstChild("HumanoidRootPart")

		local basePos
		if Config.Aimbot.TargetHead then
			if head then
				basePos = head.Position - Vector3.new(0, 0.18, 0)
			elseif hrp then
				basePos = hrp.Position + Vector3.new(0, 1.35, 0)
			elseif ut then
				basePos = ut.Position + Vector3.new(0, 0.75, 0)
			end
		else
			basePos = (ut and ut.Position)
				or (hrp and hrp.Position)
				or (head and head.Position)
		end

		if not basePos then return nil end

		local refPart = hrp or head or ut
		if Config.Aimbot.Prediction and refPart and refPart:IsA("BasePart") then
			local v = refPart.AssemblyLinearVelocity
			local dist = (basePos - cam.CFrame.Position).Magnitude
			local leadTime = math.clamp(dist / 3500, 0, 0.035)
			basePos = basePos + Vector3.new(v.X * leadTime, v.Y * leadTime * 0.25, v.Z * leadTime)
		end

		return basePos
	end

	local function clearWall(cam, pt, char)
		if not Config.Aimbot.WallCheck then return true end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { cam, player.Character, char }
		local hit = Workspace:Raycast(cam.CFrame.Position, pt - cam.CFrame.Position, params)
		return hit == nil or hit.Instance:IsDescendantOf(char)
	end

	local function findTarget(cam, center, ignoreFov)
		local bestPt, bestScore = nil, math.huge
		local myHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		for _, plr in ipairs(Players:GetPlayers()) do
			if (not Config.Aimbot.TeamCheck or isEnemy(plr)) and plr.Character then
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					local pt = getAimPt(cam, plr.Character)
					if pt then
						local sp, on = cam:WorldToViewportPoint(pt)
						if on and sp.Z > 0 then
							local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
							if (ignoreFov or d <= Config.Aimbot.FOV) and clearWall(cam, pt, plr.Character) then
								local worldDist = myHrp and (pt - myHrp.Position).Magnitude or sp.Z
								local sc = ignoreFov and worldDist or (d + math.min(sp.Z * 0.004, 12))
								if sc < bestScore then bestScore, bestPt = sc, pt end
							end
						end
					end
				end
			end
		end
		return bestPt
	end

	local mouseDown = false
	local function setAutoFire(wantDown)
		if not Config.Misc.AutoFire then
			if mouseDown and type(mouse1release) == "function" then
				pcall(mouse1release)
			end
			mouseDown = false
			return
		end
		if wantDown and not mouseDown then
			mouseDown = true
			if type(mouse1press) == "function" then pcall(mouse1press) end
		elseif not wantDown and mouseDown then
			mouseDown = false
			if type(mouse1release) == "function" then pcall(mouse1release) end
		end
	end

	resetCameraMode = function()
		local cam = Workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Custom
		end
	end

	UserInputService.InputBegan:Connect(function(i, gp)
		if UserInputService:GetFocusedTextBox() then return end
		if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == Config.MenuKey then
			Config.MenuOpen = not Config.MenuOpen
			win.Visible = Config.MenuOpen
			gui.Enabled = true
		end
	end)

	pcall(function() RunService:UnbindFromRenderStep("RookieCompactStep") end)
	local stepPriority = (Enum.RenderPriority.Last and Enum.RenderPriority.Last.Value) or (Enum.RenderPriority.Camera.Value + 10)
	RunService:BindToRenderStep("RookieCompactStep", stepPriority, function(dt)
		local cam = Workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		local center = (UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter)
			and Vector2.new(vp.X * 0.5, vp.Y * 0.5)
			or UserInputService:GetMouseLocation()

		if fovCircle then
			fovCircle.Visible = (Config.Aimbot.Enabled or Config.Misc.RageMode) and Config.Aimbot.ShowFOV and Config.MenuOpen
			fovCircle.Position = center
			fovCircle.Radius = Config.Aimbot.FOV
		end

		local myHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local myHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if myHum and myHum.Health > 0 then
			if Config.Misc.SpeedBoost then myHum.WalkSpeed = Config.Misc.WalkSpeed end
			if Config.Misc.JumpBoost then myHum.UseJumpPower = true; myHum.JumpPower = Config.Misc.JumpPower end
		end

		for plr, e in pairs(espCache) do
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local dist = hrp and math.floor((hrp.Position - cam.CFrame.Position).Magnitude) or math.huge
			if not hasDrawing or not Config.ESP.Enabled or not char or not hrp or not hum or hum.Health <= 0
				or (Config.ESP.TeamCheck and not isEnemy(plr)) or dist > Config.ESP.MaxDist then
				hideEsp(e)
			else
				local topSp, topOk = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.8, 0))
				local botSp, botOk = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.2, 0))
				local h = math.abs(botSp.Y - topSp.Y)
				if (not topOk and not botOk) or (topSp.Z <= 0 and botSp.Z <= 0) or h < 4 then
					hideEsp(e)
				else
					local w = h * 0.55
					local cx = (topSp.X + botSp.X) * 0.5
					local ty = math.min(topSp.Y, botSp.Y)
					local by = ty + h
					local col = isEnemy(plr) and Color3.fromRGB(255, 70, 95) or Color3.fromRGB(72, 178, 255)
					if Config.ESP.Boxes then
						local p, s = Vector2.new(cx - w * 0.5, ty), Vector2.new(w, h)
						e.BoxOut.Position, e.BoxOut.Size, e.BoxOut.Visible = p, s, true
						e.Box.Position, e.Box.Size, e.Box.Color, e.Box.Visible = p, s, col, true
					else
						e.Box.Visible, e.BoxOut.Visible = false, false
					end
					if Config.ESP.Health then
						local r = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
						local bx = cx - w * 0.5 - 5
						e.HpBg.From, e.HpBg.To, e.HpBg.Visible = Vector2.new(bx, ty), Vector2.new(bx, by), true
						e.HpBar.From, e.HpBar.To = Vector2.new(bx, by - h * r), Vector2.new(bx, by)
						e.HpBar.Color, e.HpBar.Visible = Color3.fromRGB(255 * (1 - r), 255 * r, 70), true
					else
						e.HpBar.Visible, e.HpBg.Visible = false, false
					end
					if Config.ESP.Tags then
						e.Tag.Text = string.format("%s [%dm] %dHP", plr.DisplayName, dist, math.max(0, math.floor(hum.Health)))
						e.Tag.Position, e.Tag.Color, e.Tag.Visible = Vector2.new(cx, ty - 15), col, true
					else
						e.Tag.Visible = false
					end
				end
			end
		end

		local rage = Config.Misc.RageMode
		if Config.Misc.ThirdPerson and myHrp then
			local pivot = myHrp.Position + Vector3.new(0, 1.8, 0)
			local lookDir = cam.CFrame.LookVector
			local flatLook = Vector3.new(lookDir.X, 0, lookDir.Z)
			if flatLook.Magnitude < 0.01 then flatLook = Vector3.new(0, 0, -1) else flatLook = flatLook.Unit end
			local rightVec = flatLook:Cross(Vector3.new(0, 1, 0)).Unit
			local desiredCamPos = pivot - flatLook * Config.Misc.CamDist + rightVec * Config.Misc.CamSide + Vector3.new(0, 1.2, 0)

			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			rayParams.FilterDescendantsInstances = { player.Character, cam }
			local wallHit = Workspace:Raycast(pivot, desiredCamPos - pivot, rayParams)
			if wallHit then
				desiredCamPos = wallHit.Position + (pivot - wallHit.Position).Unit * 0.4
			end

			cam.CameraType = Enum.CameraType.Scriptable
			local pt = rage and findTarget(cam, center, true) or nil
			if pt then
				cam.CFrame = CFrame.lookAt(desiredCamPos, pt)
			else
				cam.CFrame = CFrame.lookAt(desiredCamPos, pivot + flatLook * 40)
			end
		elseif cam.CameraType == Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Custom
		end

		if (rage or Config.Misc.Spinbot) and myHrp then
			myHrp.CFrame = myHrp.CFrame * CFrame.Angles(0, Config.Misc.SpinSpeed * math.clamp(dt, 0.001, 0.05), 0)
		end

		local active = Config.Aimbot.Enabled and (Config.Aimbot.AlwaysLock or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
		local targetPt = nil
		if rage then
			targetPt = findTarget(cam, center, true)
			if targetPt then
				cam.CFrame = CFrame.lookAt(cam.CFrame.Position, targetPt)
			end
		elseif active then
			targetPt = findTarget(cam, center, false)
			if targetPt then
				local targetCf = CFrame.lookAt(cam.CFrame.Position, targetPt)
				if Config.Aimbot.Strength >= 95 then
					cam.CFrame = targetCf
				else
					local alpha = math.clamp((Config.Aimbot.Strength / 100) * math.clamp(dt * 60, 0.7, 1.5), 0.25, 1)
					cam.CFrame = cam.CFrame:Lerp(targetCf, alpha)
				end
			end
		end

		setAutoFire(targetPt ~= nil)
	end)
end

showKeyGate(startMainCheat)