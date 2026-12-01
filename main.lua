
local success, err = pcall(function()
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer

    assert(player, "LocalPlayer unavailable")

    local playerGui = player:WaitForChild("PlayerGui", 10)
    assert(playerGui, "PlayerGui unavailable")

    local old = playerGui:FindFirstChild("DOOM_DIAGNOSTIC")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "DOOM_DIAGNOSTIC"
    gui.ResetOnSpawn = false
    gui.Parent = playerGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(380, 150)
    frame.Position = UDim2.new(0.5, -190, 0.5, -75)
    frame.BackgroundColor3 = Color3.fromRGB(15, 18, 30)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "OPENAI'S DOOM\nGUI TEST PASSED"
    label.TextColor3 = Color3.fromRGB(255, 75, 95)
    label.TextSize = 22
    label.Font = Enum.Font.GothamBold
    label.Parent = frame
end)

if success then
    print("[DOOM] GUI diagnostic passed!")
else
    warn("[DOOM] GUI diagnostic failed: " .. tostring(err))
end
