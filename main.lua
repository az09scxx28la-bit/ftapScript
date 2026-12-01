
--[[
    OPENAI'S DOOM V3.0
    Rayfield Gen2 Edition
    Movement / Recovery / Protection
]]

--==================================================
-- SERVICES
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer

--==================================================
-- CLEANUP PREVIOUS EXECUTION
--==================================================

local Environment = _G

pcall(function()
    if type(getgenv) == "function" then
        local env = getgenv()
        if type(env) == "table" then
            Environment = env
        end
    end
end)

if type(Environment.__DOOM_CLEANUP) == "function" then
    pcall(Environment.__DOOM_CLEANUP)
end

--==================================================
-- LOAD OFFICIAL RAYFIELD GEN2
--==================================================

local loadSuccess, Rayfield = pcall(function()
    return loadstring(
        game:HttpGet("https://sirius.menu/gen2")
    )()
end)

if not loadSuccess or not Rayfield then
    warn("[DOOM] Rayfield failed to load:", Rayfield)
    return
end

--==================================================
-- INITIAL CHARACTER / DEFAULTS
--==================================================

local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid", 10)

if not Humanoid then
    warn("[DOOM] Could not find character Humanoid.")
    return
end

local DEFAULT_WALK = Humanoid.WalkSpeed
local DEFAULT_JUMP = Humanoid.JumpPower
local DEFAULT_USE_JUMP_POWER = Humanoid.UseJumpPower
local DEFAULT_JUMP_HEIGHT = Humanoid.JumpHeight
local DEFAULT_GRAVITY = Workspace.Gravity

--==================================================
-- CONFIGURATION
--==================================================

local WALK_SPEED = math.clamp(
    math.floor(DEFAULT_WALK + 0.5), 1, 1000
)

local JUMP_POWER = math.clamp(
    math.floor(DEFAULT_JUMP + 0.5), 1, 1000
)

local GRAVITY = math.clamp(
    math.floor(DEFAULT_GRAVITY + 0.5), 1, 1000
)

local ANTI_LAUNCH = true

local LAUNCH_THRESHOLD = 1.35
local MIN_LAUNCH_THRESHOLD = 85
local DOWNWARD_VELOCITY = -65

local Running = true
local Connections = {}

--==================================================
-- CHARACTER HELPERS
--==================================================

local function GetCharacter()
    return Player.Character
end

local function GetHumanoid()
    local character = GetCharacter()
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function GetRoot()
    local character = GetCharacter()
    return character and character:FindFirstChild("HumanoidRootPart")
end

--==================================================
-- APPLY SETTINGS
--==================================================

local function ApplyWalkSpeed()
    local humanoid = GetHumanoid()
    if not humanoid then return end

    pcall(function()
        humanoid.WalkSpeed = WALK_SPEED
    end)
end

local function ApplyJumpPower()
    local humanoid = GetHumanoid()
    if not humanoid then return end

    pcall(function()
        humanoid.UseJumpPower = true
        humanoid.JumpPower = JUMP_POWER
    end)
end

local function ApplyGravity()
    pcall(function()
        Workspace.Gravity = GRAVITY
    end)
end

--==================================================
-- CREATE RAYFIELD WINDOW
--==================================================

local Window = Rayfield:CreateWindow({
    name = "OPENAI'S DOOM",
    subtitle = "Advanced Movement Control Center",
    theme = "ember",
    sidebarLayout = true,
    showName = "DOOM",
})

--==================================================
-- TABS
--==================================================

local Movement = Window:CreateTab({
    name = "Movement",
})

local Recovery = Window:CreateTab({
    name = "Recovery",
})

local Protection = Window:CreateTab({
    name = "Protection",
})

local Settings = Window:CreateTab({
    name = "Settings",
})

--==================================================
-- MOVEMENT SLIDERS
--==================================================

Movement:CreateSection({
    name = "Character Movement",
})

local WalkSlider = Movement:CreateSlider({
    name = "WalkSpeed",
    description = "Character movement speed",
    range = {1, 1000},
    increment = 1,
    value = WALK_SPEED,
    suffix = " studs/s",

    callback = function(value)
        WALK_SPEED = value
        ApplyWalkSpeed()
    end,
})

local JumpSlider = Movement:CreateSlider({
    name = "JumpPower",
    description = "Character jumping strength",
    range = {1, 1000},
    increment = 1,
    value = JUMP_POWER,
    suffix = " power",

    callback = function(value)
        JUMP_POWER = value
        ApplyJumpPower()
    end,
})

Movement:CreateSection({
    name = "World Physics",
})

local GravitySlider = Movement:CreateSlider({
    name = "Gravity",
    description = "Local Workspace gravity",
    range = {1, 1000},
    increment = 1,
    value = GRAVITY,
    suffix = " studs/s²",

    callback = function(value)
        GRAVITY = value
        ApplyGravity()
    end,
})

--==================================================
-- RESET TO GROUND
--==================================================

local function FindNearestSpawn()

    local root = GetRoot()
    if not root then return nil end

    local compatible = {}
    local available = {}

    for _, object in ipairs(Workspace:GetDescendants()) do

        if object:IsA("SpawnLocation") and object.Enabled then

            table.insert(available, object)

            if object.Neutral or object.TeamColor == Player.TeamColor then
                table.insert(compatible, object)
            end
        end
    end

    local candidates =
        #compatible > 0 and compatible or available

    local nearest
    local nearestDistance = math.huge

    for _, spawn in ipairs(candidates) do

        local distance = (spawn.Position - root.Position).Magnitude

        if distance < nearestDistance then
            nearest = spawn
            nearestDistance = distance
        end
    end

    return nearest
end

local function ResetToGround()

    local character = GetCharacter()
    local humanoid = GetHumanoid()
    local root = GetRoot()

    if not character or not humanoid or not root then
        return false
    end

    local spawn = FindNearestSpawn()

    if not spawn then
        Window:Notify({
            title = "DOOM Recovery",
            content = "No eligible SpawnLocation was found.",
        })
        return false
    end

    local destination =
        spawn.CFrame * CFrame.new(
            0,
            spawn.Size.Y / 2 + 4,
            0
        )

    local success, err = pcall(function()

        humanoid.Sit = false
        humanoid.PlatformStand = false

        character:PivotTo(destination)

        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero

        humanoid:ChangeState(
            Enum.HumanoidStateType.GettingUp
        )
    end)

    if not success then
        warn("[DOOM] Recovery error:", err)
        return false
    end

    Window:Notify({
        title = "Recovery Complete",
        content = "Returned to " .. spawn.Name,
    })

    return true
end

Recovery:CreateSection({
    name = "Spawn Recovery",
})

Recovery:CreateButton({
    name = "RESET TO GROUND",
    description = "Find and teleport to the nearest eligible SpawnLocation",

    callback = function()
        ResetToGround()
    end,
})

--==================================================
-- ANTI-LAUNCH
--==================================================

Protection:CreateSection({
    name = "Launch Protection",
})

Protection:CreateToggle({
    name = "Anti-Launch Guard",
    description = "Counters unusually strong upward velocity on your character",
    value = true,

    callback = function(value)
        ANTI_LAUNCH = value
    end,
})

--==================================================
-- RESET ALL SETTINGS
--==================================================

Settings:CreateSection({
    name = "Default Configuration",
})

Settings:CreateButton({
    name = "Restore Default Values",
    description = "Restore the original movement and gravity settings",

    callback = function()

        WalkSlider:Set(DEFAULT_WALK)
        JumpSlider:Set(DEFAULT_JUMP)

        GravitySlider:Set(
            math.clamp(
                math.floor(DEFAULT_GRAVITY + 0.5),
                1,
                1000
            )
        )

        Window:Notify({
            title = "DOOM Settings",
            content = "Default values restored.",
        })
    end,
})

Settings:CreateSection({
    name = "System",
})

--==================================================
-- CONNECTION MANAGEMENT
--==================================================

local function Track(connection)
    table.insert(Connections, connection)
    return connection
end

--==================================================
-- CHARACTER RESPAWN
--==================================================

Track(Player.CharacterAdded:Connect(function()

    task.wait(0.5)

    if not Running then return end

    ApplyWalkSpeed()
    ApplyJumpPower()
    ApplyGravity()

    Window:Notify({
        title = "DOOM",
        content = "Character settings reapplied.",
    })
end))

--==================================================
-- PHYSICS MONITOR
--==================================================

local gravityTimer = 0

Track(RunService.Heartbeat:Connect(function(dt)

    if not Running then return end

    local humanoid = GetHumanoid()
    local root = GetRoot()

    if humanoid and humanoid.Health > 0 then

        -- Maintain local WalkSpeed.

        if math.abs(humanoid.WalkSpeed - WALK_SPEED) > 0.05 then
            ApplyWalkSpeed()
        end

        -- Maintain JumpPower.

        if not humanoid.UseJumpPower
        or math.abs(humanoid.JumpPower - JUMP_POWER) > 0.05 then
            ApplyJumpPower()
        end

        -- Anti-launch guard.

        if ANTI_LAUNCH and root then

            local velocity = root.AssemblyLinearVelocity

            local threshold = math.max(
                MIN_LAUNCH_THRESHOLD,
                JUMP_POWER * LAUNCH_THRESHOLD
            )

            if velocity.Y > threshold then

                pcall(function()

                    root.AssemblyLinearVelocity = Vector3.new(
                        velocity.X,
                        DOWNWARD_VELOCITY,
                        velocity.Z
                    )
                end)
            end
        end
    end

    -- Gravity maintenance, checked every half second.

    gravityTimer = gravityTimer + dt

    if gravityTimer >= 0.5 then

        gravityTimer = 0

        if math.abs(Workspace.Gravity - GRAVITY) > 0.05 then
            ApplyGravity()
        end
    end
end))

--==================================================
-- UNLOAD / CLEANUP
--==================================================

local function Cleanup()

    if not Running then return end

    Running = false

    for _, connection in ipairs(Connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end

    local humanoid = GetHumanoid()

    if humanoid then

        pcall(function()

            humanoid.WalkSpeed = DEFAULT_WALK
            humanoid.UseJumpPower = DEFAULT_USE_JUMP_POWER
            humanoid.JumpPower = DEFAULT_JUMP
            humanoid.JumpHeight = DEFAULT_JUMP_HEIGHT

        end)
    end

    pcall(function()
        Workspace.Gravity = DEFAULT_GRAVITY
    end)

    Environment.__DOOM_CLEANUP = nil

    pcall(function()
        Window:Unload()
    end)
end

Environment.__DOOM_CLEANUP = Cleanup

Settings:CreateButton({
    name = "Unload Openai's DOOM",
    description = "Disconnect monitoring and restore original settings",

    callback = Cleanup,
})

--==================================================
-- INITIALIZE
--==================================================

ApplyWalkSpeed()
ApplyJumpPower()
ApplyGravity()

Window:Notify({
    title = "OPENAI'S DOOM V3.0",
    content = "Rayfield interface initialized successfully.",
})

print("[OPENAI'S DOOM] V3.0 initialized.")
