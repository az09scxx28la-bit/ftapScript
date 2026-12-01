
--[[
    OPENAI'S DOOM
    Version: 1.0
    Movement Control Center
    Roblox Luau - Direct Execution
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local GUI_NAME = "OpenaisDOOM_GUI"

--==================================================
-- CONFIGURATION
--==================================================

local MIN_VALUE = 1
local MAX_VALUE = 1000

local WALK_DEFAULT = 16
local JUMP_DEFAULT = 50

local COLORS = {
    Background = Color3.fromRGB(13, 15, 23),
    Header = Color3.fromRGB(22, 25, 38),
    Card = Color3.fromRGB(25, 29, 43),
    Track = Color3.fromRGB(42, 47, 64),
    Red = Color3.fromRGB(255, 65, 85),
    Blue = Color3.fromRGB(75, 150, 255),
    White = Color3.fromRGB(240, 243, 250),
    Muted = Color3.fromRGB(135, 145, 165),
    Green = Color3.fromRGB(80, 220, 155),
}

--==================================================
-- GUI CLEANUP
--==================================================

local function removeOldGUI(parent)
    local old = parent:FindFirstChild(GUI_NAME)
    if old then
        old:Destroy()
    end
end

removeOldGUI(PlayerGui)

local GUIParent = PlayerGui

if typeof(gethui) == "function" then
    local success, hidden = pcall(gethui)
    if success and hidden then
        GUIParent = hidden
        removeOldGUI(GUIParent)
    end
end

--==================================================
-- INSTANCE CREATION
--==================================================

local function Create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function Corner(parent, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, parent)
end

local function Stroke(parent, color, thickness, transparency)
    return Create("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0
    }, parent)
end

local function Label(parent, text, position, size, textSize, color, font)
    return Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = position,
        Size = size,
        Text = text,
        TextColor3 = color or COLORS.White,
        TextSize = textSize or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end

--==================================================
-- CHARACTER CONTROL
--==================================================

local function GetHumanoid()
    local character = Player.Character
    if not character then return nil end

    return character:FindFirstChildOfClass("Humanoid")
end

local currentWalk = WALK_DEFAULT
local currentJump = JUMP_DEFAULT

local function ApplyWalk(value)
    local humanoid = GetHumanoid()
    if not humanoid then return end

    pcall(function()
        humanoid.WalkSpeed = value
    end)
end

local function ApplyJump(value)
    local humanoid = GetHumanoid()
    if not humanoid then return end

    pcall(function()
        humanoid.UseJumpPower = true
        humanoid.JumpPower = value
    end)
end

--==================================================
-- SCREEN GUI
--==================================================

local ScreenGui = Create("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999
}, GUIParent)

--==================================================
-- MAIN WINDOW
--==================================================

local Main = Create("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(500, 386),
    Position = UDim2.new(0.5, -250, 0.5, -193),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    Active = true
}, ScreenGui)

Corner(Main, 14)
Stroke(Main, Color3.fromRGB(75, 83, 112), 1.2, 0.15)

local MainScale = Create("UIScale", {
    Scale = 0.96
}, Main)

TweenService:Create(
    MainScale,
    TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
    {Scale = 1}
):Play()

--==================================================
-- HEADER
--==================================================

local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 76),
    BackgroundColor3 = COLORS.Header,
    BorderSizePixel = 0,
    Active = true
}, Main)

Corner(Header, 14)

Create("Frame", {
    Size = UDim2.new(1, -28, 0, 3),
    Position = UDim2.fromOffset(14, 0),
    BackgroundColor3 = COLORS.Red,
    BorderSizePixel = 0
}, Header)

local Accent = Create("Frame", {
    Size = UDim2.new(0, 4, 0, 37),
    Position = UDim2.fromOffset(15, 20),
    BackgroundColor3 = COLORS.Red,
    BorderSizePixel = 0
}, Header)

Corner(Accent, 3)

Label(
    Header,
    "OPENAI'S DOOM",
    UDim2.fromOffset(27, 10),
    UDim2.fromOffset(290, 30),
    22,
    COLORS.White,
    Enum.Font.GothamBlack
)

Label(
    Header,
    "MOVEMENT CONTROL CENTER  /  V1.0",
    UDim2.fromOffset(28, 41),
    UDim2.fromOffset(290, 19),
    10,
    COLORS.Muted,
    Enum.Font.GothamMedium
)

local Minimize = Create("TextButton", {
    Size = UDim2.fromOffset(27, 27),
    Position = UDim2.new(1, -67, 0, 17),
    BackgroundColor3 = COLORS.Track,
    Text = "—",
    TextSize = 16,
    TextColor3 = COLORS.White,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)

Corner(Minimize, 7)

local Close = Create("TextButton", {
    Size = UDim2.fromOffset(27, 27),
    Position = UDim2.new(1, -34, 0, 17),
    BackgroundColor3 = Color3.fromRGB(100, 37, 49),
    Text = "×",
    TextSize = 19,
    TextColor3 = COLORS.White,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)

Corner(Close, 7)

Close.MouseEnter:Connect(function()
    Close.BackgroundColor3 = COLORS.Red
end)

Close.MouseLeave:Connect(function()
    Close.BackgroundColor3 = Color3.fromRGB(100, 37, 49)
end)

--==================================================
-- BODY
--==================================================

local Body = Create("Frame", {
    Name = "Body",
    Position = UDim2.fromOffset(18, 86),
    Size = UDim2.new(1, -36, 0, 288),
    BackgroundTransparency = 1
}, Main)

--==================================================
-- SLIDER SYSTEM
--==================================================

local activeSlider = nil
local sliders = {}

local function ClampValue(value)
    return math.clamp(
        math.floor(value + 0.5),
        MIN_VALUE,
        MAX_VALUE
    )
end

local function CreateSlider(title, description, y, initialValue, accent, callback)

    local Card = Create("Frame", {
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.new(1, 0, 0, 104),
        BackgroundColor3 = COLORS.Card,
        BorderSizePixel = 0
    }, Body)

    Corner(Card, 11)
    Stroke(Card, Color3.fromRGB(59, 66, 88), 1, 0.35)

    Label(
        Card,
        title,
        UDim2.fromOffset(16, 8),
        UDim2.fromOffset(270, 24),
        15,
        COLORS.White,
        Enum.Font.GothamBold
    )

    Label(
        Card,
        description,
        UDim2.fromOffset(16, 32),
        UDim2.fromOffset(310, 19),
        10,
        COLORS.Muted,
        Enum.Font.Gotham
    )

    local ValueBox = Create("Frame", {
        Position = UDim2.new(1, -97, 0, 10),
        Size = UDim2.fromOffset(80, 30),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel = 0
    }, Card)

    Corner(ValueBox, 7)
    Stroke(ValueBox, accent, 1, 0.4)

    local ValueText = Create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = tostring(initialValue),
        TextColor3 = accent,
        TextSize = 15,
        Font = Enum.Font.GothamBold
    }, ValueBox)

    local Track = Create("Frame", {
        Position = UDim2.fromOffset(17, 72),
        Size = UDim2.new(1, -34, 0, 8),
        BackgroundColor3 = COLORS.Track,
        BorderSizePixel = 0,
        Active = true
    }, Card)

    Corner(Track, 5)

    local Fill = Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = accent,
        BorderSizePixel = 0
    }, Track)

    Corner(Fill, 5)

    local Knob = Create("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = COLORS.White,
        BorderSizePixel = 0,
        ZIndex = 3,
        Active = true
    }, Track)

    Corner(Knob, 20)
    Stroke(Knob, accent, 2, 0)

    local State = {
        Value = initialValue,
        Track = Track,
        Fill = Fill,
        Knob = Knob,
        ValueText = ValueText,
        Callback = callback
    }

    local function SetValue(value, apply)

        value = ClampValue(value)
        State.Value = value

        local percentage = (value - MIN_VALUE) / (MAX_VALUE - MIN_VALUE)

        ValueText.Text = tostring(value)
        Fill.Size = UDim2.new(percentage, 0, 1, 0)
        Knob.Position = UDim2.new(percentage, 0, 0.5, 0)

        if apply then
            callback(value)
        end
    end

    local function UpdateFromPosition(x)

        local percentage = math.clamp(
            (x - Track.AbsolutePosition.X) / Track.AbsoluteSize.X,
            0,
            1
        )

        local value = MIN_VALUE + percentage * (MAX_VALUE - MIN_VALUE)

        SetValue(value, true)
    end

    local function BeginDrag(input)

        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            activeSlider = {
                State = State,
                Update = UpdateFromPosition
            }

            UpdateFromPosition(input.Position.X)
        end
    end

    Track.InputBegan:Connect(BeginDrag)
    Knob.InputBegan:Connect(BeginDrag)

    SetValue(initialValue, false)

    State.SetValue = SetValue

    table.insert(sliders, State)

    return State
end

--==================================================
-- WALK SPEED SLIDER
--==================================================

Label(
    Body,
    "MOVEMENT PARAMETERS",
    UDim2.fromOffset(3, -1),
    UDim2.fromOffset(280, 19),
    10,
    COLORS.Muted,
    Enum.Font.GothamBold
)

local WalkSlider = CreateSlider(
    "WalkSpeed",
    "Adjust your character's movement speed",
    24,
    currentWalk,
    COLORS.Red,
    function(value)
        currentWalk = value
        ApplyWalk(value)
    end
)

--==================================================
-- JUMP POWER SLIDER
--==================================================

local JumpSlider = CreateSlider(
    "JumpPower",
    "Adjust your character's jumping strength",
    140,
    currentJump,
    COLORS.Blue,
    function(value)
        currentJump = value
        ApplyJump(value)
    end
)

--==================================================
-- FOOTER
--==================================================

local Footer = Create("Frame", {
    Position = UDim2.fromOffset(0, 258),
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundTransparency = 1
}, Body)

Label(
    Footer,
    "●  LOCAL CHARACTER  /  LIVE APPLY",
    UDim2.fromOffset(2, 0),
    UDim2.fromOffset(280, 28),
    9,
    COLORS.Green,
    Enum.Font.GothamBold
)

local ResetButton = Create("TextButton", {
    Size = UDim2.fromOffset(96, 29),
    Position = UDim2.new(1, -96, 0, 0),
    BackgroundColor3 = Color3.fromRGB(52, 58, 77),
    Text = "↻  RESET",
    TextColor3 = COLORS.White,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Footer)

Corner(ResetButton, 7)

ResetButton.MouseEnter:Connect(function()
    ResetButton.BackgroundColor3 = Color3.fromRGB(72, 80, 107)
end)

ResetButton.MouseLeave:Connect(function()
    ResetButton.BackgroundColor3 = Color3.fromRGB(52, 58, 77)
end)

ResetButton.MouseButton1Click:Connect(function()
    WalkSlider.SetValue(WALK_DEFAULT, true)
    JumpSlider.SetValue(JUMP_DEFAULT, true)
end)

--==================================================
-- SLIDER INPUT HANDLING
--==================================================

UIS.InputChanged:Connect(function(input)

    if activeSlider then

        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

            activeSlider.Update(input.Position.X)
        end
    end
end)

UIS.InputEnded:Connect(function(input)

    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        activeSlider = nil
    end
end)

--==================================================
-- WINDOW DRAGGING
--==================================================

local draggingWindow = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)

    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        draggingWindow = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)

    if draggingWindow then

        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

            local delta = input.Position - dragStart

            Main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end
end)

UIS.InputEnded:Connect(function(input)

    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        draggingWindow = false
    end
end)

--==================================================
-- MINIMIZE / CLOSE
--==================================================

local minimized = false

Minimize.MouseButton1Click:Connect(function()

    minimized = not minimized

    Body.Visible = not minimized

    Main.Size = minimized
        and UDim2.fromOffset(500, 76)
        or UDim2.fromOffset(500, 386)

    Minimize.Text = minimized and "+" or "—"
end)

Close.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

--==================================================
-- RESPAWN HANDLING
--==================================================

Player.CharacterAdded:Connect(function()

    task.wait(0.5)

    ApplyWalk(currentWalk)
    ApplyJump(currentJump)
end)

--==================================================
-- INITIAL APPLICATION
--==================================================

ApplyWalk(currentWalk)
ApplyJump(currentJump)

print("[Openai's DOOM] Successfully loaded!")
print("[Openai's DOOM] WalkSpeed and JumpPower controls ready.")

