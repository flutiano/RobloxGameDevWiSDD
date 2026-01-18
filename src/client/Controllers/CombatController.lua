--!strict

local CombatController = {}
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteEvents = require(ReplicatedStorage.RemoteEvents)
local CombatEnums = require(ReplicatedStorage.CombatEnums)
local AnimationController = require(script.Parent.AnimationController)

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:FindFirstChildOfClass("Humanoid")

local AttackType = CombatEnums.AttackType

-- Track current attack request
local currentRequestId = 0

function CombatController.init()
    -- Connect input handlers
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end

        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            -- Left click = Light attack
            CombatController.requestAttack(AttackType.Light)
        elseif input.KeyCode == Enum.KeyCode.E then
            -- E key = Heavy attack
            CombatController.requestAttack(AttackType.Heavy)
        end
    end)

    -- Listen for damage applied from server
    RemoteEvents.DamageApplied.OnClientEvent:Connect(function(targetId, damage, isDead)
        -- Handle damage feedback
        CombatController.onDamageApplied(targetId, damage, isDead)
    end)
end

function CombatController.requestAttack(attackType)
    if not character or not humanoid then return end

    currentRequestId = currentRequestId + 1

    -- Create hit prediction data
    local hitData = {
        requestId = tostring(currentRequestId),
        attackerId = player.UserId,
        targetId = 0, -- Will be determined by raycast
        attackType = attackType,
        timestamp = tick(),
        hitPosition = character.HumanoidRootPart.Position,
        targetPosition = Vector3.new(0, 0, 0), -- Placeholder
        predictedDamage = 25 -- Placeholder
    }

    -- Perform raycast to find target
    local target = CombatController.findTarget()
    if target then
        hitData.targetId = target.UserId
        hitData.targetPosition = target.Character.HumanoidRootPart.Position
    else
        return -- No target
    end

    -- Send to server for validation
    RemoteEvents.AttackHit:FireServer(hitData)

    -- Client prediction
    CombatController.predictHit(hitData)

    -- Play attack animation
    AnimationController.playAttackAnimation(attackType)
end

function CombatController.findTarget()
    -- Simple raycast from camera to mouse position
    local camera = workspace.CurrentCamera
    local mouse = player:GetMouse()

    local ray = Ray.new(camera.CFrame.Position, (mouse.Hit.Position - camera.CFrame.Position).Unit * 50)
    local hit = workspace:Raycast(ray.Origin, ray.Direction)

    if hit and hit.Instance:IsDescendantOf(workspace) then
        -- Find player from hit part
        local targetPlayer = Players:GetPlayerFromCharacter(hit.Instance:FindFirstAncestorOfClass("Model"))
        return targetPlayer
    end

    return nil
end

function CombatController.predictHit(hitData)
    -- Show immediate visual feedback
    -- TODO: Play attack animation, show hit effect
    print("Predicted hit on target " .. hitData.targetId)
end

function CombatController.onDamageApplied(targetId, damage, isDead)
    -- Show damage numbers, effects
    print("Damage applied: " .. damage .. " to " .. targetId)
    if isDead then
        print("Target died!")
    end
end

return CombatController