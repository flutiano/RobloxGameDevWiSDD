--!strict

local CombatService = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerStats = require(ReplicatedStorage.PlayerStats)
local CombatConfiguration = require(ReplicatedStorage.CombatConfiguration)
local WeaponProfiles = require(game.ServerScriptService.Server.Modules.WeaponProfiles)

function CombatService.validateHit(attacker, hitData)
    -- Get attacker and target stats
    local attackerStats = PlayerStats.new(attacker.UserId, attacker.Name)
    local targetPlayer = game.Players:GetPlayerByUserId(hitData.targetId)
    if not targetPlayer then return false end

    local targetStats = PlayerStats.new(hitData.targetId, targetPlayer.Name)

    -- 1. Distance validation
    local distance = (hitData.hitPosition - hitData.targetPosition).Magnitude
    local weapon = attackerStats.equippedWeapon
    local maxRange = weapon and weapon.attackRange or 5 -- Default fist range
    if distance > maxRange then
        return false -- Hit too far
    end

    -- 2. Team validation (no friendly fire)
    if attackerStats.teamId == targetStats.teamId then
        return false -- Same team
    end

    -- 3. Target must be alive
    if targetStats.isDead then
        return false -- Can't hit dead players
    end

    -- 4. Attacker must be in attacking state (basic check)
    -- TODO: More sophisticated timing validation with server timestamps
    if not attackerStats.combatState.isAttacking then
        return false -- Not currently attacking
    end

    return true
end

function CombatService.applyDamage(target, amount)
    -- Get current target stats
    local targetStats = PlayerStats.new(target.UserId, target.Name)

    -- Apply damage
    targetStats.health = math.max(0, targetStats.health - amount)

    -- Check for death
    if targetStats.health <= 0 then
        targetStats.isDead = true
        targetStats.canAct = false
    end

    -- TODO: Update ReplicatedStorage values
    -- TODO: Fire DamageApplied event

    return targetStats.health, targetStats.isDead
end

return CombatService
