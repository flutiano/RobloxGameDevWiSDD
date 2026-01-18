--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteEvents = require(ReplicatedStorage.RemoteEvents)
local CombatService = require(game.ServerScriptService.Server.Services.CombatService)

-- Handle attack hit requests from clients
RemoteEvents.AttackHit.OnServerEvent:Connect(function(player, hitData)
    print(player.Name .. " sent attack hit request:", hitData.requestId)

    -- Validate the hit
    local isValid = CombatService.validateHit(player, hitData)

    if isValid then
        print("Hit validated! Applying damage...")

        -- Find the target player
        local targetPlayer = game.Players:GetPlayerByUserId(hitData.targetId)
        if targetPlayer then
            -- Apply damage
            local remainingHealth, isDead = CombatService.applyDamage(targetPlayer, hitData.predictedDamage)

            -- Notify all clients of the damage
            RemoteEvents.DamageApplied:FireAllClients(hitData.targetId, hitData.predictedDamage, isDead)

            print("Damage applied to " .. targetPlayer.Name .. ". Health remaining: " .. remainingHealth)
            if isDead then
                print(targetPlayer.Name .. " has been defeated!")
            end
        end
    else
        print("Hit validation failed for request:", hitData.requestId)
    end
end)

print("Combat server initialized and listening for attacks!")