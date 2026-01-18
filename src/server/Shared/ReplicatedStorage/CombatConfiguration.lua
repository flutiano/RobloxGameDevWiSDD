--!strict

local CombatConfiguration = {
    -- Parry window in milliseconds
    parryWindowMs = 200,

    -- Game speed multiplier (1.0 = normal, 0.5 = half speed for accessibility)
    gameSpeedMultiplier = 1.0,

    -- Accessibility mode (enables assist features)
    accessibilityMode = false,

    -- Additional balance settings
    maxComboLength = 5,
    staminaRegenRate = 20, -- per second
    staminaRegenDelay = 1.5, -- seconds after action
}

return CombatConfiguration