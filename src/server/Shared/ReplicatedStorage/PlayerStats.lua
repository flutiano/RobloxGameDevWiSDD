--!strict

local PlayerStats = {}

function PlayerStats.new(userId: number, name: string)
    return {
        playerId = userId,
        name = name,
        health = 100,
        maxHealth = 100,
        stamina = 100,
        maxStamina = 100,
        combatState = {
            stance = "Idle",
            comboChain = {},
            comboTimer = 0,
            lastHitTime = 0,
            statusEffects = {},
            isInvulnerable = false,
            canParry = false,
            isAttacking = false,
            isBlocking = false,
            isDodging = false
        },
        equippedWeapon = nil,
        isDead = false,
        teamId = 0,
        canAct = true
    }
end

return PlayerStats
