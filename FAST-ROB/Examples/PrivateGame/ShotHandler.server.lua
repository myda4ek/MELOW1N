-- FAST ROB | private-game server-authoritative shot handler
-- Place this Script in ServerScriptService of an experience you own.
--
-- Client contract:
--   ReplicatedStorage.FASTROB_FireWeapon:FireServer(unitAimDirection)
--
-- The server NEVER accepts a client-supplied origin, target, hit part, or damage.
-- It derives the muzzle from the equipped Tool and performs the authoritative raycast.
--
-- Tool setup (server-authored Attributes):
--   CanShoot = true       (required)
--   Damage = 25           (optional; default 25)
--   Range = 500           (optional; default 500 studs)
--   FireRate = 0.2        (optional; default 0.2 seconds between shots)
--   Ammo = 30             (optional; omit for unlimited ammo)
--
-- Add an Attachment named "Muzzle" under the Tool, or a BasePart named "Muzzle".
-- If neither exists, the handler falls back to Tool.Handle.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local REMOTE_NAME = "FASTROB_FireWeapon"
local DEFAULT_DAMAGE = 25
local DEFAULT_RANGE = 500
local DEFAULT_FIRE_RATE = 0.2
local MAX_DAMAGE = 1000
local MAX_RANGE = 2000
local MIN_FIRE_RATE = 0.05
local MAX_FIRE_RATE = 5

local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
if remote and not remote:IsA("RemoteEvent") then
    error("[FAST ROB ShotHandler] " .. REMOTE_NAME .. " exists but is not a RemoteEvent")
end

if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = REMOTE_NAME
    remote.Parent = ReplicatedStorage
end

local nextShotAt = {}

local function isFiniteNumber(value)
    return type(value) == "number"
        and value == value
        and value > -math.huge
        and value < math.huge
end

local function getEquippedTool(character)
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") and child:GetAttribute("CanShoot") == true then
            return child
        end
    end
    return nil
end

local function getMuzzlePosition(tool)
    local muzzle = tool:FindFirstChild("Muzzle", true)
    if muzzle then
        if muzzle:IsA("Attachment") then
            return muzzle.WorldPosition
        elseif muzzle:IsA("BasePart") then
            return muzzle.Position
        end
    end

    local handle = tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then
        return handle.Position
    end

    return nil
end

local function getToolNumber(tool, attributeName, defaultValue, minimum, maximum)
    local value = tool:GetAttribute(attributeName)
    if not isFiniteNumber(value) then
        value = defaultValue
    end
    return math.clamp(value, minimum, maximum)
end

local function applyHitDamage(hitInstance, shooterCharacter, damage)
    local model = hitInstance and hitInstance:FindFirstAncestorOfClass("Model")
    if not model or model == shooterCharacter then
        return
    end

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return
    end

    -- Insert your own game's server-side team / safe-zone rules here.
    humanoid:TakeDamage(damage)
end

remote.OnServerEvent:Connect(function(player, aimDirection)
    if typeof(aimDirection) ~= "Vector3" then
        return
    end

    if not isFiniteNumber(aimDirection.X)
        or not isFiniteNumber(aimDirection.Y)
        or not isFiniteNumber(aimDirection.Z) then
        return
    end

    local magnitude = aimDirection.Magnitude
    if not isFiniteNumber(magnitude) or magnitude < 0.9 or magnitude > 1.1 then
        return
    end

    local now = os.clock()
    if now < (nextShotAt[player] or 0) then
        return
    end

    local character = player.Character
    if not character then
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return
    end

    local tool = getEquippedTool(character)
    if not tool then
        return
    end

    if tool:GetAttribute("Reloading") == true then
        return
    end

    local ammo = tool:GetAttribute("Ammo")
    if ammo ~= nil then
        if not isFiniteNumber(ammo) or ammo < 1 then
            return
        end
    end

    local muzzlePosition = getMuzzlePosition(tool)
    if not muzzlePosition then
        return
    end

    local fireRate = getToolNumber(
        tool,
        "FireRate",
        DEFAULT_FIRE_RATE,
        MIN_FIRE_RATE,
        MAX_FIRE_RATE
    )
    local range = getToolNumber(
        tool,
        "Range",
        DEFAULT_RANGE,
        1,
        MAX_RANGE
    )
    local damage = getToolNumber(
        tool,
        "Damage",
        DEFAULT_DAMAGE,
        0,
        MAX_DAMAGE
    )

    -- Set the cooldown before doing the raycast to prevent rapid re-entry.
    nextShotAt[player] = now + fireRate

    if ammo ~= nil then
        tool:SetAttribute("Ammo", math.max(0, math.floor(ammo) - 1))
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { character }
    params.IgnoreWater = true

    local result = Workspace:Raycast(
        muzzlePosition,
        aimDirection.Unit * range,
        params
    )

    if result and damage > 0 then
        applyHitDamage(result.Instance, character, damage)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    nextShotAt[player] = nil
end)

print("[FAST ROB ShotHandler] Ready for private experience.")
