local Players, UIS, RunService, TweenService = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService"), game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local Lucide
pcall(function() Lucide = loadstring(game:HttpGet("https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/icons.lua"))() end)

local function ApplyIcon(Object, Icon)
	Object.Image = "rbxassetid://0"
	if not Icon then return end
	if type(Lucide) == "function" then
		local Ok, Data = pcall(Lucide, string.lower(Icon))
		if Ok and type(Data) == "table" then
			local Id, Size, Offset = Data.id or Data[1], Data.imageRectSize or Data[2], Data.imageRectOffset or Data[3]
			if Id then
				Object.Image = "rbxassetid://" .. tostring(Id)
				if Offset then Object.ImageRectOffset = Vector2.new(Offset[1] or Offset.X or 0, Offset[2] or Offset.Y or 0) end
				if Size then Object.ImageRectSize = Vector2.new(Size[1] or Size.X or 0, Size[2] or Size.Y or 0) end
			end
		end
	elseif type(Lucide) == "table" then
		for _, Set in ipairs({ Lucide["48px"], Lucide["256px"], Lucide }) do
			local Data = type(Set) == "table" and Set[string.lower(Icon)]
			if type(Data) == "table" and Data[1] then
				Object.Image = "rbxassetid://" .. tostring(Data[1])
				if Data[3] then Object.ImageRectOffset = Vector2.new(Data[3][1] or 0, Data[3][2] or 0) end
				if Data[2] then Object.ImageRectSize = Vector2.new(Data[2][1] or 0, Data[2][2] or 0) end
				break
			end
		end
	end
end

local Theme = {
	Bg = Color3.fromRGB(13, 13, 19), Panel = Color3.fromRGB(19, 19, 26), Field = Color3.fromRGB(25, 25, 33),
	Border = Color3.fromRGB(44, 44, 58), Accent = Color3.fromRGB(66, 133, 255), AccentLight = Color3.fromRGB(105, 165, 255),
	AccentDark = Color3.fromRGB(36, 88, 210), Green = Color3.fromRGB(96, 210, 140), Red = Color3.fromRGB(230, 90, 90),
	Text = Color3.fromRGB(232, 232, 238), Dim = Color3.fromRGB(132, 132, 146), Font = Enum.Font.SourceSans, Bold = Enum.Font.SourceSansBold,
}

local function New(Class, Props, Parent)
	local Object = Instance.new(Class)
	for K, V in pairs(Props) do Object[K] = V end
	if Parent then Object.Parent = Parent end
	return Object
end

local function MakeButton(Parent, Text, Size, LayoutOrder, Accent, Bold)
	local Container = New("Frame", { Size = Size, BackgroundColor3 = WHITE, BorderSizePixel = 0, LayoutOrder = LayoutOrder or 1 }, Parent)
	if Accent then
		New("UIGradient", { Color = ColorSequence.new(Theme.AccentLight, Theme.AccentDark), Rotation = 90 }, Container)
	else
		New("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(42, 42, 55), Color3.fromRGB(24, 24, 32)), Rotation = 90 }, Container)
	end
	local RestColor = Accent and Theme.AccentDark or Theme.Border
	local S = New("UIStroke", { Color = RestColor, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Container)
	local Button = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = Text, Font = Bold and Theme.Bold or Theme.Font, TextSize = 14, TextColor3 = Theme.Text, AutoButtonColor = false }, Container)
	Button.MouseEnter:Connect(function() S.Color = Theme.Accent end)
	Button.MouseLeave:Connect(function() S.Color = RestColor end)
	return Container, Button, S
end

local NotifyGui, NotifyHolder, NotifyScale

local function Notify(Title, Message, Kind)
	if not NotifyGui or not NotifyGui.Parent then
		NotifyGui = New("ScreenGui", { Name = "KeySystemNotify", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1001 })
		local Ok = pcall(function() NotifyGui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
		if not Ok or not NotifyGui.Parent then NotifyGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
		NotifyHolder = New("Frame", { Size = UDim2.fromOffset(250, 420), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), BackgroundTransparency = 1 }, NotifyGui)
		New("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, NotifyHolder)
		NotifyScale = New("UIScale", {}, NotifyHolder)
		local function Resize()
			local V = NotifyGui.AbsoluteSize
			NotifyScale.Scale = math.clamp(math.min(V.X / 980, V.Y / 560), 0.42, 1.25)
		end
		Resize()
		NotifyGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(Resize)
	end
	local AccentColor = Kind == "error" and Theme.Red or (Kind == "success" and Theme.Green or Theme.Accent)
	local Duration = 4
	local Slot = New("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1 }, NotifyHolder)
	local Toast = New("Frame", { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(280, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Slot)
	New("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(30, 30, 41), Color3.fromRGB(16, 16, 23)), Rotation = 90 }, Toast)
	New("UIStroke", { Color = Theme.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Toast)
	New("UIGradient", { Color = ColorSequence.new(Theme.AccentLight, Theme.AccentDark), Rotation = 90 }, New("Frame", { Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Toast))
	local IconLabel = New("ImageLabel", { Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(14, 12), BackgroundTransparency = 1, ImageColor3 = AccentColor }, Toast)
	ApplyIcon(IconLabel, Kind == "error" and "x" or (Kind == "success" and "check" or "bell"))
	New("TextLabel", { BackgroundTransparency = 1, Font = Theme.Bold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Text = Title, TextColor3 = AccentColor, Size = UDim2.new(1, -58, 0, 16), Position = UDim2.fromOffset(42, 8) }, Toast)
	New("TextLabel", { BackgroundTransparency = 1, Font = Theme.Font, TextXAlignment = Enum.TextXAlignment.Left, Text = Message, TextSize = 13, TextColor3 = Theme.Dim, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -58, 0, 16), Position = UDim2.fromOffset(42, 26) }, Toast)
	local Progress = New("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = AccentColor, BorderSizePixel = 0 }, Toast)
	TweenService:Create(Toast, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) }):Play()
	TweenService:Create(Progress, TweenInfo.new(Duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
	task.delay(Duration, function()
		if not Slot.Parent then return end
		local Out = TweenService:Create(Toast, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(280, 0) })
		Out:Play()
		Out.Completed:Wait()
		Slot:Destroy()
	end)
end

local KeySystem = { Theme = Theme }
KeySystem.__index = KeySystem

function KeySystem:Init(Settings)
	Settings = type(Settings) == "table" and Settings or {}
	local KeySettings = type(Settings.Key) == "table" and Settings.Key or {}
	local Title, Subtitle, Note = Settings.Title or "Key System", Settings.Subtitle or "verification", Settings.Note
	local Placeholder, CheckFn, Link = KeySettings.Placeholder or "Enter key here", KeySettings.Check, KeySettings.Link
	local SaveKey = KeySettings.SaveKey; if SaveKey == nil then SaveKey = true end
	local Folder, FileName = KeySettings.SaveFolder or "KeySystem", (KeySettings.SaveName or "key") .. ".txt"
	local AllowCancel, Loaded, OnCancel = Settings.AllowCancel, Settings.Loaded, Settings.OnCancel

	local Gui = New("ScreenGui", { Name = "KeySystemUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000 })
	local ok = pcall(function() Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not ok or not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

	local Main = New("Frame", { Size = UDim2.fromOffset(420, 204), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(10, 10, 15) }, Gui)
	New("UIStroke", { Color = Color3.fromRGB(60, 60, 78), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Main)
	local MainScale = New("UIScale", {}, Main)
	for I = 1, 10 do
		local E = I * 3
		New("UICorner", { CornerRadius = UDim.new(0, E) }, New("Frame", { Size = UDim2.new(1, E * 2, 1, E * 2), Position = UDim2.fromOffset(-E, -E), BackgroundColor3 = BLACK, BackgroundTransparency = 0.975, BorderSizePixel = 0, ZIndex = 0 }, Main))
	end
	local MainGlow = New("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 5 }, Main)
	New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, MainGlow)

	local Inner = New("Frame", { Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = Theme.Bg }, Main)
	New("UIStroke", { Color = Theme.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Inner)
	New("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(17, 17, 24), Color3.fromRGB(11, 11, 16)), Rotation = 90 }, Inner)

	local Header = New("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Inner)
	New("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(28, 28, 38), Color3.fromRGB(17, 17, 24)), Rotation = 90 }, Header)
	New("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Theme.Border, BorderSizePixel = 0 }, Header)

	local MarkRow = New("Frame", { Size = UDim2.new(1, -56, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1 }, Header)
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, MarkRow)
	New("TextLabel", { BackgroundTransparency = 1, Font = Theme.Bold, TextSize = 14, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = Title .. " | " .. Subtitle, Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1 }, MarkRow)

	local HeaderGlow = New("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0 }, Header)
	New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, HeaderGlow)

	local CloseBtn
	if AllowCancel then
		local CloseContainer
		CloseContainer, CloseBtn = MakeButton(Header, "x", UDim2.fromOffset(20, 20), 1, false, false)
		CloseContainer.AnchorPoint, CloseContainer.Position, CloseBtn.TextSize = Vector2.new(1, 0.5), UDim2.new(1, -12, 0.5, 0), 13
	end

	local Body = New("Frame", { Size = UDim2.new(1, -28, 1, -56), Position = UDim2.fromOffset(14, 50), BackgroundTransparency = 1 }, Inner)
	New("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, Body)

	if Note then
		New("TextLabel", { BackgroundTransparency = 1, Font = Theme.Font, TextColor3 = Theme.Dim, TextXAlignment = Enum.TextXAlignment.Left, Text = Note, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 13, LayoutOrder = 1 }, Body)
	end

	local InputHolder = New("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = WHITE, LayoutOrder = 2 }, Body)
	New("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(28, 28, 38), Color3.fromRGB(16, 16, 22)), Rotation = 90 }, InputHolder)
	local InputStroke = New("UIStroke", { Color = Theme.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, InputHolder)
	local Input = New("TextBox", { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = Placeholder, PlaceholderColor3 = Theme.Dim, Font = Theme.Font, TextSize = 14, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, InputHolder)
	Input.Focused:Connect(function() InputStroke.Color = Theme.Accent end)
	Input.FocusLost:Connect(function() InputStroke.Color = Theme.Border end)

	local Row = New("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = 3 }, Body)
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Row)

	local _, GetKeyBtn = MakeButton(Row, "Get Key", UDim2.fromOffset(100, 36), 1, false, false)
	GetKeyBtn.TextSize = 13
	GetKeyBtn.MouseButton1Click:Connect(function()
		if not Link then Notify(Title, "No key link set", "info") return end
		local Copied = type(setclipboard) == "function" and pcall(setclipboard, Link)
		if Copied then
			Notify(Title, "Link copied to clipboard", "info")
		else
			Input.Text = Link
			Notify(Title, "Clipboard not supported, link placed in the box above", "info")
		end
	end)

	local _, Submit = MakeButton(Row, "Submit", UDim2.new(1, -108, 1, 0), 2, true, true)

	local Dragging, Start, Origin = false, nil, nil
	Header.InputBegan:Connect(function(Input2)
		if Input2.UserInputType == Enum.UserInputType.MouseButton1 or Input2.UserInputType == Enum.UserInputType.Touch then
			Dragging, Start, Origin = true, Input2.Position, Main.Position
		end
	end)
	UIS.InputChanged:Connect(function(Input2)
		if Dragging and (Input2.UserInputType == Enum.UserInputType.MouseMovement or Input2.UserInputType == Enum.UserInputType.Touch) then
			local D = Input2.Position - Start
			Main.Position = UDim2.new(Origin.X.Scale, Origin.X.Offset + D.X, Origin.Y.Scale, Origin.Y.Offset + D.Y)
		end
	end)
	UIS.InputEnded:Connect(function(Input2)
		if Input2.UserInputType == Enum.UserInputType.MouseButton1 or Input2.UserInputType == Enum.UserInputType.Touch then Dragging = false end
	end)

	local function UpdateScale()
		local V = Gui.AbsoluteSize
		MainScale.Scale = math.clamp(math.min(V.X / 980, V.Y / 560), 0.42, 1.25)
	end
	UpdateScale()
	Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateScale)

	local Finished, Result, ResultKey = false, false, nil

	local function Finish(KeyValue)
		Finished, Result, ResultKey = true, true, KeyValue
		if SaveKey then
			pcall(function()
				if not isfolder(Folder) then makefolder(Folder) end
				writefile(Folder .. "/" .. FileName, KeyValue)
			end)
		end
		Gui:Destroy()
		if type(Loaded) == "function" then task.spawn(Loaded, KeyValue) end
	end

	local Checking = false
	local function RunCheck(KeyValue, FromSave)
		if Checking then return end
		Checking = true
		if not FromSave then Submit.Text = "Checking..." end
		task.spawn(function()
			local ok2, valid, message = pcall(CheckFn, KeyValue)
			Checking = false
			if not FromSave then Submit.Text = "Submit" end
			if ok2 and valid then
				if not FromSave then
					Notify(Title, message or "Key accepted", "success")
					task.wait(0.25)
				else
					Notify(Title, "Welcome back", "success")
				end
				Finish(KeyValue)
			elseif FromSave then
				pcall(function()
					if isfile and isfile(Folder .. "/" .. FileName) then delfile(Folder .. "/" .. FileName) end
				end)
			else
				Notify(Title, (not ok2 and tostring(valid)) or message or "Invalid key", "error")
			end
		end)
	end

	Submit.MouseButton1Click:Connect(function()
		local Text = Input.Text
		if not Text or Text == "" then Notify(Title, "Enter a key first", "error") return end
		if type(CheckFn) ~= "function" then Finish(Text) return end
		RunCheck(Text, false)
	end)

	Input.FocusLost:Connect(function(EnterPressed) if EnterPressed then Submit.MouseButton1Click:Fire() end end)

	if CloseBtn then
		CloseBtn.MouseButton1Click:Connect(function()
			Finished, Result = true, false
			Gui:Destroy()
			if type(OnCancel) == "function" then task.spawn(OnCancel) end
		end)
	end

	if SaveKey and type(CheckFn) == "function" then
		local Saved
		pcall(function()
			if isfile and isfile(Folder .. "/" .. FileName) then Saved = readfile(Folder .. "/" .. FileName) end
		end)
		if Saved and Saved ~= "" then RunCheck(Saved, true) end
	end

	while not Finished do RunService.Heartbeat:Wait() end
	return Result, ResultKey
end

return KeySystem
-- hi