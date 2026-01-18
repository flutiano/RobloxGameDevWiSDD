--!strict

local AnimationController = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:FindFirstChildOfClass("Humanoid")
local animator = humanoid:FindFirstChildOfClass("Animator")

-- Animation IDs (placeholders - replace with actual animation IDs)
local ANIMATION_IDS = {
    LightAttack = "rbxassetid://1234567890", -- Placeholder
    HeavyAttack = "rbxassetid://0987654321"  -- Placeholder
}

-- Loaded animations cache
local loadedAnimations = {}

function AnimationController.init()
    -- Load animations on init
    AnimationController.loadAnimations()
end

function AnimationController.loadAnimations()
    for attackType, animationId in pairs(ANIMATION_IDS) do
        local animation = Instance.new("Animation")
        animation.AnimationId = animationId
        loadedAnimations[attackType] = animator:LoadAnimation(animation)
    end
end

function AnimationController.playAttackAnimation(attackType)
    local animation = loadedAnimations[attackType]
    if animation then
        -- Stop any current attack animation
        for _, anim in pairs(loadedAnimations) do
            if anim.IsPlaying then
                anim:Stop()
            end
        end

        -- Play the new animation
        animation:Play()

        -- Return animation for tracking
        return animation
    end
    return nil
end

function AnimationController.stopAttackAnimation(attackType)
    local animation = loadedAnimations[attackType]
    if animation and animation.IsPlaying then
        animation:Stop()
    end
end

function AnimationController.onAnimationEnded(attackType, callback)
    local animation = loadedAnimations[attackType]
    if animation then
        animation.Ended:Connect(callback)
    end
end

return AnimationController