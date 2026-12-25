local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local Theme = {
	Bg = Color3.fromRGB(13, 13, 19), Panel = Color3.fromRGB(19, 19, 26), Field = Color3.fromRGB(25, 25, 33),
	Border = Color3.fromRGB(44, 44, 58), Accent = Color3.fromRGB(66, 133, 255), AccentLight = Color3.fromRGB(105, 165, 255),
	AccentDark = Color3.fromRGB(36, 88, 210), Green = Color3.fromRGB(96, 210, 140), Red = Color3.fromRGB(230, 90, 90),
	Text = Color3.fromRGB(232, 232, 238), Dim = Color3.fromRGB(132, 132, 146), Font = Enum.Font.SourceSans, Bold = Enum.Font.SourceSansBold,
}

local Library = { flags = {}, hooks = {}, scales = {}, scale_mult = 1, flag_count = 0, popup = nil }

local function New(Class, Props, Parent)
	local O = Instance.new(Class)
	for K, V in pairs(Props) do O[K] = V end
	if Parent then O.Parent = Parent end
	return O
end

local function Stroke(Obj, Color, Thick) return New("UIStroke", { Color = Color or Theme.Border, Thickness = Thick or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Obj) end
local function Grad(Obj, A, B, Rot) return New("UIGradient", { Color = ColorSequence.new(A, B), Rotation = Rot or 90 }, Obj) end
local function AccentGrad(Obj)
	local G = Grad(Obj, Theme.AccentLight, Theme.AccentDark)
	table.insert(Library.hooks, function() G.Color = ColorSequence.new(Theme.AccentLight, Theme.AccentDark) end)
	return G
end

local function Label(Parent, Text, Props)
	local P = { BackgroundTransparency = 1, Text = Text, Font = Theme.Font, TextSize = 14, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left }
	for K, V in pairs(Props or {}) do P[K] = V end
	return New("TextLabel", P, Parent)
end

local function IsPress(I) return I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch end
local function IsMove(I) return I.UserInputType == Enum.UserInputType.MouseMovement or I.UserInputType == Enum.UserInputType.Touch end

local function Dragger(Handle, Target, Scale)
	local Dragging, Start, Origin
	Handle.InputBegan:Connect(function(I)
		if IsPress(I) then Dragging, Start, Origin = true, I.Position, Target.Position end
	end)
	UIS.InputChanged:Connect(function(I)
		if Dragging and IsMove(I) then
			local D = (I.Position - Start) / (Scale and Scale.Scale or 1)
			Target.Position = UDim2.new(Origin.X.Scale, Origin.X.Offset + D.X, Origin.Y.Scale, Origin.Y.Offset + D.Y)
		end
	end)
	UIS.InputEnded:Connect(function(I) if IsPress(I) then Dragging = false end end)
end

local function AddScale(Obj)
	local S = New("UIScale", {}, Obj)
	table.insert(Library.scales, S)
	return S
end

local function UpdateScale(Gui)
	local V = Gui.AbsoluteSize
	local S = math.clamp(math.min(V.X / 860, V.Y / 520), 0.42, 1.25) * Library.scale_mult
	for _, Sc in ipairs(Library.scales) do Sc.Scale = S end
end

local function BoxButton(Parent, Text, Size)
	local C = New("Frame", { Size = Size, BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Parent)
	Grad(C, Color3.fromRGB(42, 42, 55), Color3.fromRGB(24, 24, 32))
	local S = Stroke(C)
	local B = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = Text, Font = Theme.Font, TextSize = 13, TextColor3 = Theme.Text, AutoButtonColor = false }, C)
	B.MouseEnter:Connect(function() S.Color = Theme.Accent end)
	B.MouseLeave:Connect(function() S.Color = Theme.Border end)
	return C, B
end

local function AccentButton(Parent, Text, Size)
	local C = New("Frame", { Size = Size, BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Parent)
	AccentGrad(C)
	local S = Stroke(C, Theme.AccentDark)
	table.insert(Library.hooks, function() S.Color = Theme.AccentDark end)
	local B = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = Text, Font = Theme.Bold, TextSize = 14, TextColor3 = Theme.Text, AutoButtonColor = false }, C)
	return C, B
end

local function Attach(Obj, Holder)
	function Obj:hide() Holder.Visible = false end
	function Obj:show() Holder.Visible = true end
	function Obj:toggle_visible() Holder.Visible = not Holder.Visible end
	function Obj:set_visible(V) Holder.Visible = V and true or false end
	function Obj:destroy() Holder:Destroy() end
	Obj.instance = Holder
	return Obj
end

local function NextFlag()
	Library.flag_count = Library.flag_count + 1
	return "flag_" .. Library.flag_count
end

local function Register(Flag, Value) Library.flags[Flag] = Value end

function Library:update_theme(Color)
	if typeof(Color) ~= "Color3" then return end
	Theme.Accent, Theme.AccentLight, Theme.AccentDark = Color, Color:Lerp(WHITE, 0.3), Color:Lerp(BLACK, 0.35)
	for _, Fn in ipairs(self.hooks) do pcall(Fn) end
end

local Section, Column, Page, Window = {}, {}, {}, {}
Section.__index, Column.__index, Page.__index, Window.__index = Section, Column, Page, Window

local function Wrap(Sec)
	local H = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, Sec.Body)
	New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, H)
	return H
end

local function Decorate(Holder, O)
	if O.info then
		Label(Holder, O.info, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 12, TextColor3 = Theme.Dim, LayoutOrder = 99 })
	end
end

local function SubSection(Win, Frame) return setmetatable({ Body = Frame, Window = Win }, Section) end

function Section:toggle(O)
	O = type(O) == "table" and O or {}
	local Flag, Value = O.flag or NextFlag(), O.default == true
	local Holder = Wrap(self)
	local Row = New("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 1 }, Holder)
	local Box = New("Frame", { Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(0, 2), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Row)
	local BoxStroke = Stroke(Box)
	local Check = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1 }, Box)
	AccentGrad(Check)
	local Txt = Label(Row, O.name or "Toggle", { Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(20, 0), TextSize = 13 })
	local Hit = New("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, Row)
	local Obj = { flag = Flag }
	local function Paint()
		Check.BackgroundTransparency = Value and 0 or 1
		Txt.TextColor3 = Value and Theme.Text or Theme.Dim
		BoxStroke.Color = Value and Theme.Accent or Theme.Border
	end
	function Obj:get() return Value end
	function Obj:set(V, Silent)
		Value = V and true or false
		Paint()
		Register(Flag, Value)
		if O.callback and not Silent then task.spawn(O.callback, Value) end
	end
	Hit.MouseButton1Click:Connect(function() Obj:set(not Value) end)
	Paint()
	Register(Flag, Value)
	Decorate(Holder, O)
	return Attach(Obj, Holder)
end

function Section:slider(O)
	O = type(O) == "table" and O or {}
	local Flag = O.flag or NextFlag()
	local Min, Max, Dec, Suf = O.min or 0, O.max or 100, O.decimals or 0, O.suffix or ""
	local Value = math.clamp(O.default or Min, Min, Max)
	local Holder = Wrap(self)
	local Top = New("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 1 }, Holder)
	Label(Top, O.name or "Slider", { Size = UDim2.new(1, -60, 1, 0), TextSize = 13 })
	local ValLabel = Label(Top, "", { Size = UDim2.fromOffset(60, 16), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 13 })
	local Bar = New("Frame", { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.fromOffset(0, 20), BackgroundColor3 = Color3.fromRGB(14, 14, 20), BorderSizePixel = 0, LayoutOrder = 2 }, Holder)
	Stroke(Bar)
	local Fill = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Bar)
	AccentGrad(Fill)
	local Hit = New("TextButton", { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 16), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, Holder)
	local Obj = { flag = Flag }
	local function Format(V) return (Dec > 0 and string.format("%." .. Dec .. "f", V) or tostring(math.floor(V))) .. Suf end
	local function Paint()
		ValLabel.Text = Format(Value)
		Fill.Size = UDim2.fromScale((Value - Min) / math.max(Max - Min, 1e-9), 1)
	end
	function Obj:get() return Value end
	function Obj:set(V, Silent)
		V = math.clamp(V, Min, Max)
		if Dec == 0 then V = math.floor(V + 0.5) end
		Value = V
		Paint()
		Register(Flag, Value)
		if O.callback and not Silent then task.spawn(O.callback, Value) end
	end
	local function SlideAt(X)
		local F = math.clamp((X - Hit.AbsolutePosition.X) / Hit.AbsoluteSize.X, 0, 1)
		Obj:set(Min + F * (Max - Min))
	end
	Hit.InputBegan:Connect(function(I)
		if IsPress(I) then
			SlideAt(I.Position.X)
			local Conn
			Conn = UIS.InputChanged:Connect(function(I2) if IsMove(I2) then SlideAt(I2.Position.X) end end)
			local EndConn
			EndConn = UIS.InputEnded:Connect(function(I2)
				if IsPress(I2) then Conn:Disconnect() EndConn:Disconnect() end
			end)
		end
	end)
	Paint()
	Register(Flag, Value)
	Decorate(Holder, O)
	return Attach(Obj, Holder)
end

function Section:dropdown(O)
	O = type(O) == "table" and O or {}
	local Flag = O.flag or NextFlag()
	local Items, Multi = O.items or {}, O.multi == true
	local Selected = {}
	local Holder = Wrap(self)
	Label(Holder, O.name or "Dropdown", { Size = UDim2.new(1, 0, 0, 16), TextSize = 13, LayoutOrder = 1 })
	local Box = New("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = WHITE, LayoutOrder = 2 }, Holder)
	Grad(Box, Color3.fromRGB(14, 14, 20), Color3.fromRGB(28, 28, 38))
	local BoxStroke = Stroke(Box)
	local Txt = Label(Box, "", { Size = UDim2.new(1, -14, 1, 0), Position = UDim2.fromOffset(7, 0), TextSize = 13, TextColor3 = Theme.Dim, TextTruncate = Enum.TextTruncate.AtEnd })
	Label(Box, "v", { Size = UDim2.fromOffset(14, 22), Position = UDim2.new(1, -14, 0, 0), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 11, TextColor3 = Theme.Dim })
	local List = New("Frame", { Size = UDim2.new(1, 0, 0, 0), Position = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Panel, Visible = false, ZIndex = 20, LayoutOrder = 3 }, Holder)
	Stroke(List)
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, List)
	local Obj = { flag = Flag }
	local function Summary()
		if #Selected == 0 then return "None" end
		local Names = {}
		for _, I in ipairs(Selected) do Names[#Names + 1] = Items[I] end
		return table.concat(Names, ", ")
	end
	local Rows = {}
	local function Fire(Silent)
		local Out = Multi and (function() local N = {} for _, I in ipairs(Selected) do N[#N + 1] = Items[I] end return N end)() or Items[Selected[1]]
		Register(Flag, Out)
		if O.callback and not Silent then task.spawn(O.callback, Out) end
	end
	local function Paint()
		Txt.Text = Summary()
		for I, Row in ipairs(Rows) do
			local On = table.find(Selected, I) ~= nil
			Row.TextColor3 = On and Theme.Accent or Theme.Dim
		end
	end
	local function Pick(I)
		if Multi then
			local Idx = table.find(Selected, I)
			if Idx then
				if #Selected > 1 then table.remove(Selected, Idx) end
			else
				table.insert(Selected, I)
			end
		else
			Selected = { I }
			List.Visible = false
		end
		Paint()
		Fire()
	end
	for I, Name in ipairs(Items) do
		local Row = New("TextButton", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = Name, Font = Theme.Font, TextSize = 13, TextColor3 = Theme.Dim, AutoButtonColor = false, LayoutOrder = I }, List)
		Row.MouseButton1Click:Connect(function() Pick(I) end)
		Rows[I] = Row
	end
	Box.InputBegan:Connect(function(I)
		if IsPress(I) then
			if Library.popup and Library.popup ~= List then Library.popup.Visible = false end
			List.Visible = not List.Visible
			Library.popup = List
		end
	end)
	function Obj:get() return Multi and (function() local N = {} for _, I in ipairs(Selected) do N[#N + 1] = Items[I] end return N end)() or Items[Selected[1]] end
	function Obj:set(V, Silent)
		local List2 = type(V) == "table" and V or { V }
		Selected = {}
		for _, Name in ipairs(List2) do
			local I = table.find(Items, Name)
			if I then table.insert(Selected, I) end
		end
		if #Selected == 0 then Selected = { 1 } end
		Paint()
		Fire(Silent)
	end
	if O.default ~= nil then Obj:set(O.default, true) else Selected = { 1 } Paint() Register(Flag, Obj:get()) end
	Decorate(Holder, O)
	return Attach(Obj, Holder)
end

function Section:button(O)
	O = type(O) == "table" and O or {}
	local Holder = Wrap(self)
	local _, Btn = BoxButton(Holder, O.name or "Button", UDim2.new(1, 0, 0, 22))
	Btn.Parent.LayoutOrder = 1
	Btn.MouseButton1Click:Connect(function() if O.callback then task.spawn(O.callback) end end)
	Decorate(Holder, O)
	return Attach({}, Holder)
end

function Section:button_row(A, B)
	A, B = type(A) == "table" and A or {}, type(B) == "table" and B or {}
	local Holder = Wrap(self)
	local Row = New("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = 1 }, Holder)
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }, Row)
	for _, D in ipairs({ A, B }) do
		local _, Btn = BoxButton(Row, D.name or "Button", UDim2.new(0.5, -2, 1, 0))
		Btn.MouseButton1Click:Connect(function() if D.callback then task.spawn(D.callback) end end)
	end
	return Attach({}, Holder)
end

function Section:textbox(O)
	O = type(O) == "table" and O or {}
	local Flag = O.flag or NextFlag()
	local Holder = Wrap(self)
	if O.name then Label(Holder, O.name, { Size = UDim2.new(1, 0, 0, 16), TextSize = 13, LayoutOrder = 1 }) end
	local Box = New("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = WHITE, LayoutOrder = 2 }, Holder)
	Grad(Box, Color3.fromRGB(14, 14, 20), Color3.fromRGB(28, 28, 38))
	local BoxStroke = Stroke(Box)
	local Input = New("TextBox", { Size = UDim2.new(1, -14, 1, 0), Position = UDim2.fromOffset(7, 0), BackgroundTransparency = 1, Text = tostring(O.default or ""), PlaceholderText = O.placeholder or "", PlaceholderColor3 = Theme.Dim, Font = Theme.Font, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, Box)
	Input.Focused:Connect(function() BoxStroke.Color = Theme.Accent end)
	Input.FocusLost:Connect(function()
		BoxStroke.Color = Theme.Border
		Register(Flag, Input.Text)
		if O.callback then task.spawn(O.callback, Input.Text) end
	end)
	local Obj = { flag = Flag }
	function Obj:get() return Input.Text end
	function Obj:set(V, Silent)
		Input.Text = tostring(V)
		Register(Flag, Input.Text)
		if O.callback and not Silent then task.spawn(O.callback, Input.Text) end
	end
	Register(Flag, Input.Text)
	Decorate(Holder, O)
	return Attach(Obj, Holder)
end

function Section:keybind(O)
	O = type(O) == "table" and O or {}
	local Flag, Modes = O.flag or NextFlag(), { "Hold", "Toggle", "Always" }
	local Mode, Key = O.mode or "Hold", nil
	if typeof(O.default) == "EnumItem" then Key = O.default
	elseif type(O.default) == "string" and Enum.KeyCode[O.default] then Key = Enum.KeyCode[O.default] end
	local Holder = Wrap(self)
	local Row = New("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1 }, Holder)
	Label(Row, O.name or "Keybind", { Size = UDim2.new(1, -150, 1, 0), TextSize = 13 })
	local Right = New("Frame", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 }, Row)
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, Right)
	local _, KeyBtn = BoxButton(Right, "None", UDim2.fromOffset(74, 20))
	local _, ModeBtn = BoxButton(Right, Mode, UDim2.fromOffset(60, 20))
	local Listening, State = false, Mode == "Always"
	local Obj = { flag = Flag }
	local function KeyText() return Key and Key.Name or "None" end
	local function Save() Register(Flag, { key = Key and Key.Name, mode = Mode }) end
	local function Fire(V, Silent)
		State = V
		Save()
		if O.callback and not Silent then task.spawn(O.callback, State, Key) end
	end
	function Obj:get() return State end
	function Obj:get_key() return Key end
	KeyBtn.MouseButton1Click:Connect(function()
		if Listening then return end
		Listening, KeyBtn.Text = true, "..."
	end)
	ModeBtn.MouseButton1Click:Connect(function()
		Mode = Modes[(table.find(Modes, Mode) or 1) % #Modes + 1]
		ModeBtn.Text = Mode
		Fire(Mode == "Always")
	end)
	UIS.InputBegan:Connect(function(I, Processed)
		if Listening then
			if I.UserInputType == Enum.UserInputType.Keyboard then
				Key = I.KeyCode ~= Enum.KeyCode.Escape and I.KeyCode or nil
				KeyBtn.Text, Listening = KeyText(), false
				Save()
			end
			return
		end
		if Processed or Mode == "Always" or not Key or I.KeyCode ~= Key then return end
		if Mode == "Hold" then Fire(true) elseif Mode == "Toggle" then Fire(not State) end
	end)
	UIS.InputEnded:Connect(function(I)
		if Mode == "Hold" and Key and I.KeyCode == Key then Fire(false) end
	end)
	Save()
	Decorate(Holder, O)
	return Attach(Obj, Holder)
end

function Section:colorpicker(O)
	O = type(O) == "table" and O or {}
	local Flag = O.flag or NextFlag()
	local Holder = Wrap(self)
	local Row = New("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 1 }, Holder)
	Label(Row, O.name or "Color", { Size = UDim2.new(1, -36, 1, 0), TextSize = 13 })
	local Default = typeof(O.default) == "Color3" and O.default or Theme.Accent
	local Swatch = New("TextButton", { Size = UDim2.fromOffset(28, 14), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = Default, Text = "", AutoButtonColor = false }, Row)
	local SwStroke = Stroke(Swatch, Color3.fromRGB(10, 10, 14))
	Swatch.MouseEnter:Connect(function() SwStroke.Color = Theme.Accent end)
	Swatch.MouseLeave:Connect(function() SwStroke.Color = Color3.fromRGB(10, 10, 14) end)
	local Win = self.Window
	local Popup = New("Frame", { Size = UDim2.fromOffset(150, 120), BackgroundColor3 = Theme.Panel, Visible = false, ZIndex = 50 }, Win.Main)
	Stroke(Popup, Theme.Accent)
	local SV = New("Frame", { Size = UDim2.fromOffset(112, 104), Position = UDim2.fromOffset(7, 7), BackgroundColor3 = Color3.fromHSV(0, 1, 1), BorderSizePixel = 0, ZIndex = 51 }, Popup)
	local SVWhite = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 52 }, SV)
	Grad(SVWhite, WHITE, WHITE, 0).Transparency = NumberSequence.new(0, 1)
	local SVBlack = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 53 }, SV)
	Grad(SVBlack, BLACK, BLACK, 90).Transparency = NumberSequence.new(1, 0)
	local Marker = New("Frame", { Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, ZIndex = 55 }, SV)
	Stroke(Marker, BLACK)
	local HueBar = New("Frame", { Size = UDim2.fromOffset(14, 104), Position = UDim2.fromOffset(128, 7), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 51 }, Popup)
	local Keys = {}
	for I = 0, 6 do table.insert(Keys, ColorSequenceKeypoint.new(I / 6, Color3.fromHSV(I / 6, 1, 1))) end
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Keys) }, HueBar)
	local HueMark = New("Frame", { Size = UDim2.new(1, 4, 0, 2), BackgroundColor3 = WHITE, ZIndex = 55 }, HueBar)
	local H, S, V = Default:ToHSV()
	local Obj = { flag = Flag }
	local function Apply(Silent)
		local Color = Color3.fromHSV(H, S, V)
		Swatch.BackgroundColor3, SV.BackgroundColor3 = Color, Color3.fromHSV(H, 1, 1)
		Marker.Position, HueMark.Position = UDim2.fromScale(S, 1 - V), UDim2.new(-0.14, 0, H, -1)
		Register(Flag, { Color.R, Color.G, Color.B })
		if O.callback and not Silent then task.spawn(O.callback, Color) end
	end
	function Obj:get() return Color3.fromHSV(H, S, V) end
	function Obj:set(C, Silent)
		if typeof(C) ~= "Color3" then return end
		H, S, V = C:ToHSV()
		Apply(Silent)
	end
	SV.InputBegan:Connect(function(I)
		if not IsPress(I) then return end
		local function Set(P)
			S = math.clamp((P.X - SV.AbsolutePosition.X) / SV.AbsoluteSize.X, 0, 1)
			V = 1 - math.clamp((P.Y - SV.AbsolutePosition.Y) / SV.AbsoluteSize.Y, 0, 1)
			Apply()
		end
		Set(I.Position)
		local Conn
		Conn = UIS.InputChanged:Connect(function(I2) if IsMove(I2) then Set(I2.Position) end end)
		local EndConn
		EndConn = UIS.InputEnded:Connect(function(I2) if IsPress(I2) then Conn:Disconnect() EndConn:Disconnect() end end)
	end)
	HueBar.InputBegan:Connect(function(I)
		if not IsPress(I) then return end
		local function Set(P)
			H = math.clamp((P.Y - HueBar.AbsolutePosition.Y) / HueBar.AbsoluteSize.Y, 0, 0.999)
			Apply()
		end
		Set(I.Position)
		local Conn
		Conn = UIS.InputChanged:Connect(function(I2) if IsMove(I2) then Set(I2.Position) end end)
		local EndConn
		EndConn = UIS.InputEnded:Connect(function(I2) if IsPress(I2) then Conn:Disconnect() EndConn:Disconnect() end end)
	end)
	Swatch.MouseButton1Click:Connect(function()
		if Library.popup and Library.popup ~= Popup then Library.popup.Visible = false end
		local ScaleX = Win.Main.AbsoluteSize.X / Win.Main.Size.X.Offset
		local ScaleY = Win.Main.AbsoluteSize.Y / Win.Main.Size.Y.Offset
		local Rel = Vector2.new((Swatch.AbsolutePosition.X - Win.Main.AbsolutePosition.X) / ScaleX, (Swatch.AbsolutePosition.Y - Win.Main.AbsolutePosition.Y) / ScaleY)
		local MaxX, MaxY = Win.Main.Size.X.Offset - 154, Win.Main.Size.Y.Offset - 124
		Popup.Position = UDim2.fromOffset(math.clamp(Rel.X - 110, 4, MaxX), math.clamp(Rel.Y + 16, 4, MaxY))
		Popup.Visible = not Popup.Visible
		Library.popup = Popup
		if not Win.PopupCatcher then
			local Catcher = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 45 }, Win.Main)
			Catcher.MouseButton1Click:Connect(function()
				if Library.popup then Library.popup.Visible = false end
				Catcher.Visible = false
			end)
			Win.PopupCatcher = Catcher
		end
		Win.PopupCatcher.Visible = Popup.Visible
	end)
	Apply(true)
	Decorate(Holder, O)
	return Attach(Obj, Holder)
end

function Section:label(O)
	O = type(O) == "table" and O or { name = tostring(O) }
	local Holder = Wrap(self)
	local Txt = Label(Holder, O.name or "", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 13, TextColor3 = O.bright and Theme.Text or Theme.Dim, LayoutOrder = 1 })
	local Obj = {}
	function Obj:set(T) Txt.Text = tostring(T) end
	Obj.label = Txt
	return Attach(Obj, Holder)
end

function Column:section(O)
	O = type(O) == "table" and O or {}
	local Top = New("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Theme.Panel, AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = #self.Sections + 1 }, self.Frame)
	Stroke(Top)
	local Head = New("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Top)
	Grad(Head, Color3.fromRGB(32, 32, 44), Color3.fromRGB(19, 19, 27))
	Label(Head, O.name or "Section", { Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), Font = Theme.Bold, TextColor3 = Theme.Accent })
	local Body = New("Frame", { Size = UDim2.new(1, -16, 0, 0), Position = UDim2.fromOffset(8, 28), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, Top)
	New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Body)
	New("Frame", { Size = UDim2.new(1, 0, 0, 8), BackgroundTransparency = 1, Position = UDim2.new(0, 0, 1, 0), LayoutOrder = 999 }, Body)
	local Sec = SubSection(self.Window, Body)
	table.insert(self.Sections, Sec)
	return Sec
end

function Page:column()
	local Col = setmetatable({ Frame = New("Frame", { Size = UDim2.new(0.5, -5, 1, 0), Position = UDim2.fromScale(#self.Columns * 0.5, 0), BackgroundTransparency = 1 }, self.Area), Sections = {}, Window = self.Window }, Column)
	New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Col.Frame)
	table.insert(self.Columns, Col)
	return Col
end

function Window:seperator() end

function Window:select(Tab)
	for _, T in ipairs(self.Tabs) do
		local On = T == Tab
		T.Panel.Visible = On
		T.Img.BackgroundColor3 = On and Theme.Accent or Theme.Dim
		T.Text.TextColor3 = On and Theme.Text or Theme.Dim
	end
	self.Selected = Tab
	if Library.popup then Library.popup.Visible = false end
end

function Window:tab(O)
	O = type(O) == "table" and O or {}
	local Tab = { Pages = {} }
	local Index = #self.Tabs + 1
	local Btn = New("TextButton", { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.fromOffset((Index - 1) * 68, 4), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, self.TabBar)
	local Img = New("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(8, 9), BackgroundColor3 = Theme.Dim, BorderSizePixel = 0 }, Btn)
	local Txt = Label(Btn, O.name or "Tab", { Size = UDim2.fromOffset(0, 16), Position = UDim2.fromOffset(18, 4), AutomaticSize = Enum.AutomaticSize.X, TextSize = 12, TextColor3 = Theme.Dim })
	New("UIPadding", { PaddingRight = UDim.new(0, 12) }, Btn)
	local Panel = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, self.Content)
	Tab.Img, Tab.Text, Tab.Panel = Img, Txt, Panel
	Tab.Area = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, Panel)
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, Tab.Area)
	local Page1 = setmetatable({ Area = Tab.Area, Columns = {}, Window = self }, Page)
	table.insert(self.Tabs, Tab)
	Btn.MouseButton1Click:Connect(function() self:select(Tab) end)
	if #self.Tabs == 1 then self:select(Tab) end
	return Page1
end

function Window:set_visible(V) self.Main.Visible = V end
function Window:set_watermark(V) self.Watermark.Visible = V end
function Window:set_scale(V) Library.scale_mult = V UpdateScale(self.Gui) end
function Window:unload() Library:unload() end

function Library:dialog(O)
	O = type(O) == "table" and O or {}
	local Gui = self.gui
	local Backdrop = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, ZIndex = 500 }, Gui)
	TweenService:Create(Backdrop, TweenInfo.new(0.2), { BackgroundTransparency = 0.45 }):Play()
	local Main = New("Frame", { Size = UDim2.fromOffset(O.width or 320, 0), AutomaticSize = Enum.AutomaticSize.Y, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Theme.Bg, ZIndex = 501 }, Backdrop)
	Stroke(Main, Color3.fromRGB(60, 60, 78))
	AddScale(Main)
	UpdateScale(Gui)
	New("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, Main)
	local Head = New("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = WHITE, BorderSizePixel = 0, LayoutOrder = 1 }, Main)
	Grad(Head, Color3.fromRGB(28, 28, 38), Color3.fromRGB(17, 17, 24))
	Label(Head, O.title or "Confirm", { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(12, 0), Font = Theme.Bold })
	local Body = New("Frame", { Size = UDim2.new(1, -24, 0, 0), Position = UDim2.fromOffset(12, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, Main)
	Label(Body, O.text or "", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 13, TextColor3 = Theme.Dim })
	local Foot = New("Frame", { Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, LayoutOrder = 3 }, Main)
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Foot)
	New("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundTransparency = 1, LayoutOrder = 4 }, Main)
	local Picked
	for _, Btn in ipairs(O.buttons or { { text = "OK" } }) do
		local _, B = (Btn.accent and AccentButton or BoxButton)(Foot, Btn.text or "OK", UDim2.fromOffset(Btn.width or 90, 28))
		B.MouseButton1Click:Connect(function()
			Picked = Btn.text
			if Btn.callback then task.spawn(Btn.callback) end
		end)
	end
	while Picked == nil do RunService.Heartbeat:Wait() end
	local Out = TweenService:Create(Backdrop, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
	Out:Play()
	Out.Completed:Wait()
	Backdrop:Destroy()
	return Picked
end

function Library:notify(O)
	O = type(O) == "table" and O or {}
	local Gui = self.gui
	if not self.NotifyHolder then
		self.NotifyHolder = New("Frame", { Size = UDim2.fromOffset(240, 400), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), BackgroundTransparency = 1 }, Gui)
		New("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, self.NotifyHolder)
	end
	local Color = O.kind == "error" and Theme.Red or (O.kind == "success" and Theme.Green or Theme.Accent)
	local Card = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Bg }, self.NotifyHolder)
	Stroke(Card)
	New("Frame", { Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = Color, BorderSizePixel = 0 }, Card)
	local Content = New("Frame", { Size = UDim2.new(1, -16, 0, 0), Position = UDim2.fromOffset(13, 8), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, Card)
	New("UIListLayout", { Padding = UDim.new(0, 2) }, Content)
	Label(Content, O.name or "Notify", { Size = UDim2.new(1, 0, 0, 16), Font = Theme.Bold, TextSize = 13, TextColor3 = Color })
	Label(Content, O.info or "", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 12, TextColor3 = Theme.Dim, TextWrapped = true, LayoutOrder = 2 })
	New("Frame", { Size = UDim2.fromOffset(1, 8), BackgroundTransparency = 1, LayoutOrder = 3 }, Content)
	task.delay(O.duration or 4, function() if Card.Parent then Card:Destroy() end end)
end

function Library:key_system(O)
	O = type(O) == "table" and O or {}
	local KeyO = type(O.key) == "table" and O.key or O
	local Title, Note, CheckFn = O.title or O.name or "Key System", O.note, KeyO.check
	local Link, SaveKey = KeyO.link, KeyO.save_key ~= false
	local Folder, FileName = KeyO.save_folder or "SKid", (KeyO.save_name or "key") .. ".txt"
	local Gui = New("ScreenGui", { Name = "SKidKey", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000 }, nil)
	local Ok = pcall(function() Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not Ok or not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
	local NoteH = Note and 30 or 0
	local Main = New("Frame", { Size = UDim2.fromOffset(380, 118 + NoteH), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Theme.Bg }, Gui)
	Stroke(Main, Color3.fromRGB(60, 60, 78))
	AddScale(Main)
	UpdateScale(Gui)
	local Head = New("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Main)
	Grad(Head, Color3.fromRGB(28, 28, 38), Color3.fromRGB(17, 17, 24))
	Label(Head, Title, { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(12, 0), Font = Theme.Bold })
	local Body = New("Frame", { Size = UDim2.new(1, -24, 1, -48), Position = UDim2.fromOffset(12, 44), BackgroundTransparency = 1 }, Main)
	New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Body)
	if Note then Label(Body, Note, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 12, TextColor3 = Theme.Dim, LayoutOrder = 1 }) end
	local InputBox = New("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.Field, LayoutOrder = 2 }, Body)
	local InputStroke = Stroke(InputBox)
	local Input = New("TextBox", { Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Enter key", PlaceholderColor3 = Theme.Dim, Font = Theme.Font, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, InputBox)
	Input.Focused:Connect(function() InputStroke.Color = Theme.Accent end)
	Input.FocusLost:Connect(function() InputStroke.Color = Theme.Border end)
	local Row = New("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 3 }, Body)
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Row)
	if Link then
		local _, GetBtn = BoxButton(Row, "Get Key", UDim2.fromOffset(84, 30))
		GetBtn.MouseButton1Click:Connect(function()
			local Copied = type(setclipboard) == "function" and pcall(setclipboard, Link)
			if not Copied then Input.Text = Link end
			self:notify({ name = Title, info = Copied and "Link copied" or "Link placed in the box above" })
		end)
	end
	local _, Submit = AccentButton(Row, "Submit", UDim2.new(1, Link and -92 or 0, 1, 0))
	local Finished, Result, ResultKey = false, false, nil
	local function Finish(KeyValue)
		Finished, Result, ResultKey = true, true, KeyValue
		if SaveKey then pcall(function() if not isfolder(Folder) then makefolder(Folder) end writefile(Folder .. "/" .. FileName, KeyValue) end) end
		Gui:Destroy()
	end
	local Checking = false
	local function Check(KeyValue, FromSave)
		if Checking then return end
		Checking = true
		if not FromSave then Submit.Text = "Checking..." end
		task.spawn(function()
			local Ok2, Valid, Msg = pcall(CheckFn, KeyValue)
			Checking = false
			if not FromSave then Submit.Text = "Submit" end
			if Ok2 and Valid then
				if not FromSave then self:notify({ name = Title, info = Msg or "Key accepted", kind = "success" }) task.wait(0.2) end
				Finish(KeyValue)
			elseif FromSave then
				pcall(function() if isfile and isfile(Folder .. "/" .. FileName) then delfile(Folder .. "/" .. FileName) end end)
			else
				self:notify({ name = Title, info = (not Ok2 and tostring(Valid)) or Msg or "Invalid key", kind = "error" })
			end
		end)
	end
	local function DoSubmit()
		if Input.Text == "" then self:notify({ name = Title, info = "Enter a key first", kind = "error" }) return end
		if type(CheckFn) ~= "function" then Finish(Input.Text) return end
		Check(Input.Text, false)
	end
	Submit.MouseButton1Click:Connect(DoSubmit)
	Input.FocusLost:Connect(function(Enter) if Enter then DoSubmit() end end)
	if SaveKey and type(CheckFn) == "function" then
		local Saved
		pcall(function() if isfile and isfile(Folder .. "/" .. FileName) then Saved = readfile(Folder .. "/" .. FileName) end end)
		if Saved and Saved ~= "" then Check(Saved, true) end
	end
	while not Finished do RunService.Heartbeat:Wait() end
	return Result, ResultKey
end

function Library:window(O)
	O = type(O) == "table" and O or {}
	if typeof(O.accent) == "Color3" then self:update_theme(O.accent) end
	if type(O.key) == "table" and O.key.enabled ~= false then
		local Success = self:key_system({ title = O.key.title or O.name, note = O.key.note, key = O.key })
		if not Success then return nil end
	end
	local Gui = New("ScreenGui", { Name = "SKidUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999 })
	local Ok = pcall(function() Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not Ok or not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
	self.gui = Gui
	local W = setmetatable({ Tabs = {}, Gui = Gui }, Window)
	self:update_theme(Theme.Accent)
	table.insert(self.hooks, function() if W.Selected then W.Selected.Img.BackgroundColor3 = Theme.Accent end end)

	local Watermark = New("Frame", { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.fromOffset(12, 12), BackgroundColor3 = Theme.Bg, Visible = O.watermark ~= false }, Gui)
	Stroke(Watermark)
	AddScale(Watermark)
	New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, Watermark)
	Label(Watermark, O.name or "SKid", { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, Font = Theme.Bold, TextSize = 13 })
	W.Watermark = Watermark

	local Main = New("Frame", { Size = UDim2.fromOffset(O.width or 460, O.height or 340), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Theme.Bg }, Gui)
	Stroke(Main, Color3.fromRGB(60, 60, 78))
	W.MainScale = AddScale(Main)
	UpdateScale(Gui)
	Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() UpdateScale(Gui) end)
	W.Main = Main

	local Head = New("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, Main)
	Grad(Head, Color3.fromRGB(28, 28, 38), Color3.fromRGB(17, 17, 24))
	Dragger(Head, Main, W.MainScale)
	local Close = New("TextButton", { Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), BackgroundTransparency = 1, Text = "x", Font = Theme.Font, TextSize = 14, TextColor3 = Theme.Dim, AutoButtonColor = false }, Head)
	Close.MouseButton1Click:Connect(function() W:set_visible(false) end)

	W.TabBar = New("Frame", { Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1 }, Head)
	W.Content = New("Frame", { Size = UDim2.new(1, -20, 1, -42), Position = UDim2.fromOffset(10, 38), BackgroundTransparency = 1 }, Main)

	return W
end

function Library:unload()
	if self.gui then self.gui:Destroy() end
	if self.NotifyHolder then self.NotifyHolder = nil end
end

return Library
