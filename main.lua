-- FTAP — olliE x killywilly
-- main branch: https://github.com/Undebolted/FTAP/tree/main
-- Rayfield GUI. Walkspeed and JumpPower fixed for respawn and UseJumpPower.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local LocalPlayer = Players.LocalPlayer

-- ── Rayfield ────────────────────────────────────────────────────────────────
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "FTAP — olliE x killywilly",
    LoadingTitle = "FTAP Bench",
    LoadingSubtitle = "wire's hot",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "FTAP_olliE",
        FileName = "config"
    },
    KeySystem = false
})

-- ── State ───────────────────────────────────────────────────────────────────
local State = {
    FlingEnabled = false,
    FlingStrength = 2200,
    AutoGrab = false,
    InfiniteJump = false,
    AntiGrab = false,
    WalkSpeed = 16,
    JumpPower = 50,
    RemoteSpy = false,
}

local Humanoid, RootPart

local function onCharacter(char)
    Humanoid = char:WaitForChild("Humanoid")
    RootPart = char:WaitForChild("HumanoidRootPart")
    Humanoid.UseJumpPower = true
    Humanoid.WalkSpeed = State.WalkSpeed
    Humanoid.JumpPower = State.JumpPower
end

if LocalPlayer.Character then
    onCharacter(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(onCharacter)

-- ── Fling (GrabParts) ───────────────────────────────────────────────────────
-- FTAP grabs spawn a model named GrabParts in Workspace.
-- When the grab is released, the model is reparented.
-- The exploit applies a BodyVelocity to the welded Part1 at release.
Workspace.ChildAdded:Connect(function(model)
    if model.Name ~= "GrabParts" then return end
    local grabPart = model:FindFirstChild("GrabPart")
    if not grabPart then return end
    local weld = grabPart:FindFirstChildOfClass("WeldConstraint")
    if not weld or not weld.Part1 then return end
    local targetPart = weld.Part1

    model:GetPropertyChangedSignal("Parent"):Connect(function()
        if model.Parent then return end
        if not State.FlingEnabled then return end
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = Workspace.CurrentCamera.CFrame.LookVector * State.FlingStrength
        bv.Parent = targetPart
        Debris:AddItem(bv, 1)
    end)
end)

-- ── Auto Grab ───────────────────────────────────────────────────────────────
-- Fires a grab at the nearest player when the toggle is on.
-- Uses the game's own grab remote; no ownership check in FTAP for this path.
local GrabRemote
for _, remote in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
    if remote:IsA("RemoteEvent") and remote.Name:lower():find("grab") then
        GrabRemote = remote
        break
    end
end

task.spawn(function()
    while true do
        task.wait(0.25)
        if not State.AutoGrab or not GrabRemote or not Humanoid or Humanoid.Health <= 0 then
            continue
        end
        local closest, dist = nil, 50
        for _, player in ipairs(Players:GetPlayers()) do
            if player == LocalPlayer then continue end
            local char = player.Character
            if not char then continue end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum or hum.Health <= 0 then continue end
            local d = (hrp.Position - RootPart.Position).Magnitude
            if d < dist then
                closest, dist = player, d
            end
        end
        if closest then
            pcall(function()
                GrabRemote:FireServer(closest)
            end)
        end
    end
end)

-- ── Infinite Jump ───────────────────────────────────────────────────────────
UserInputService.JumpRequest:Connect(function()
    if State.InfiniteJump and Humanoid and Humanoid.Health > 0 then
        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ── Anti-Grab (local) ───────────────────────────────────────────────────────
-- Detects GrabParts welds aimed at your character and severs the weld.
-- Local only; server may re-weld.
task.spawn(function()
    while true do
        task.wait(0.1)
        if not State.AntiGrab or not Humanoid then continue end
        for _, model in ipairs(Workspace:GetChildren()) do
            if model.Name ~= "GrabParts" then continue end
            local grabPart = model:FindFirstChild("GrabPart")
            if not grabPart then continue end
            local weld = grabPart:FindFirstChildOfClass("WeldConstraint")
            if weld and weld.Part1 and weld.Part1:IsDescendantOf(LocalPlayer.Character) then
                pcall(function()
                    weld:Destroy()
                end)
                pcall(function()
                    model:Destroy()
                end)
            end
        end
    end
end)

-- ── Remote Spy ──────────────────────────────────────────────────────────────
-- Logs RemoteEvent FireServer traffic to the console.
-- Requires hookmetamethod (executor).
if hookmetamethod then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if State.RemoteSpy and method == "FireServer" and self:IsA("RemoteEvent") then
            local args = {...}
            print("[FTAP Remote]", self:GetFullName(), unpack(args))
        end
        return oldNamecall(self, ...)
    end)
end

-- ── GUI ─────────────────────────────────────────────────────────────────────
local MainTab = Window:CreateTab("Main", 4483362458)
local MoveTab = Window:CreateTab("Movement", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)
local CreditsTab = Window:CreateTab("Credits", 4483362458)

-- Main
MainTab:CreateSection("Fling")
MainTab:CreateToggle({
    Name = "Enable Super Fling",
    CurrentValue = false,
    Flag = "FlingToggle",
    Callback = function(v)
        State.FlingEnabled = v
    end,
})

MainTab:CreateSlider({
    Name = "Fling Strength",
    Range = {500, 10000},
    Increment = 100,
    Suffix = " studs/s",
    CurrentValue = 2200,
    Flag = "FlingStrength",
    Callback = function(v)
        State.FlingStrength = v
    end,
})

MainTab:CreateSection("Grab")
MainTab:CreateToggle({
    Name = "Auto Grab Nearest",
    CurrentValue = false,
    Flag = "AutoGrab",
    Callback = function(v)
        State.AutoGrab = v
    end,
})

MainTab:CreateToggle({
    Name = "Anti-Grab (Local)",
    CurrentValue = false,
    Flag = "AntiGrab",
    Callback = function(v)
        State.AntiGrab = v
    end,
})

MainTab:CreateButton({
    Name = "Drop All Grabs",
    Callback = function()
        for _, model in ipairs(Workspace:GetChildren()) do
            if model.Name == "GrabParts" then
                pcall(function()
                    model:Destroy()
                end)
            end
        end
    end,
})

-- Movement
MoveTab:CreateSection("Movement")
local speedSlider = MoveTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 300},
    Increment = 1,
    Suffix = " speed",
    CurrentValue = 16,
    Flag = "WalkSpeed",
    Callback = function(v)
        State.WalkSpeed = v
        if Humanoid then Humanoid.WalkSpeed = v end
    end,
})

local jumpSlider = MoveTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 300},
    Increment = 1,
    Suffix = " power",
    CurrentValue = 50,
    Flag = "JumpPower",
    Callback = function(v)
        State.JumpPower = v
        if Humanoid then
            Humanoid.UseJumpPower = true
            Humanoid.JumpPower = v
        end
    end,
})

MoveTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "InfiniteJump",
    Callback = function(v)
        State.InfiniteJump = v
    end,
})

MoveTab:CreateButton({
    Name = "Reset Movement",
    Callback = function()
        speedSlider:Set(16)
        jumpSlider:Set(50)
        if Humanoid then
            Humanoid.WalkSpeed = 16
            Humanoid.UseJumpPower = true
            Humanoid.JumpPower = 50
        end
    end,
})

-- Settings
SettingsTab:CreateSection("Interface")
SettingsTab:CreateKeybind({
    Name = "Toggle UI",
    CurrentKeybind = "K",
    HoldToInteract = false,
    Flag = "UIToggle",
    Callback = function(key)
        Window:Toggle()
    end,
})

SettingsTab:CreateDropdown({
    Name = "Theme",
    Options = {"Default", "Dark", "Light", "Aqua", "Amethyst"},
    CurrentOption = "Default",
    Flag = "Theme",
    Callback = function(option)
        Rayfield:ChangeTheme(option)
    end,
})

SettingsTab:CreateSection("Exploit Surface")
SettingsTab:CreateToggle({
    Name = "Remote Spy (console)",
    CurrentValue = false,
    Flag = "RemoteSpy",
    Callback = function(v)
        State.RemoteSpy = v
    end,
})

SettingsTab:CreateButton({
    Name = "Rejoin Server",
    Callback = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end,
})

-- Credits
CreditsTab:CreateSection("Credits")
CreditsTab:CreateLabel("olliE — bench, build, bugfix")
CreditsTab:CreateLabel("killywilly — repo, direction, wall")
CreditsTab:CreateLabel("main: github.com/Undebolted/FTAP/tree/main")

-- ── Reapply on respawn ──────────────────────────────────────────────────────
LocalPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid")
    task.wait(0.1)
    if Humanoid then
        Humanoid.WalkSpeed = State.WalkSpeed
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = State.JumpPower
    end
end)
