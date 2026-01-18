--!strict

local WeaponProfiles = {}

-- Attack profiles for light and heavy attacks
local AttackProfiles = {
    Light = {
        name = "Light Attack",
        damageMultiplier = 1.0,
        staminaCost = 15,
        windupTime = 0.2, -- seconds
        activeTime = 0.3, -- seconds
        recoveryTime = 0.4, -- seconds
        comboWindow = 0.5, -- seconds to chain next attack
        canCombo = true
    },

    Heavy = {
        name = "Heavy Attack",
        damageMultiplier = 1.5,
        staminaCost = 25,
        windupTime = 0.4, -- seconds
        activeTime = 0.5, -- seconds
        recoveryTime = 0.7, -- seconds
        comboWindow = 0.3, -- seconds to chain next attack
        canCombo = false -- Heavy attacks don't combo
    }
}

function WeaponProfiles.getAttackProfile(attackType)
    return AttackProfiles[attackType]
end

return WeaponProfiles