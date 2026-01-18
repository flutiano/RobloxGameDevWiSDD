--!strict

local Configuration = {
    -- Combat Balance
    MAX_HIT_DISTANCE = 5.0, -- studs
    COMBO_WINDOW_SECONDS = 3.0,
    STAMINA_REGEN_RATE = 20, -- per second
    STAMINA_REGEN_DELAY = 1.5, -- seconds

    -- Timing Windows
    PARRY_WINDOW_MIN_MS = 100,
    PARRY_WINDOW_MAX_MS = 300,
    DEFAULT_PARRY_WINDOW_MS = 250,

    -- Stamina Costs
    STAMINA_COSTS = {
        LightAttack = 10,
        HeavyAttack = 25,
        BlockHit = 5,
        Parry = 5,
        Dodge = 20,
        Riposte = 15
    },

    -- Accessibility
    DEFAULT_GAME_SPEED = 1.0,
    MIN_GAME_SPEED = 0.5,
    MAX_GAME_SPEED = 1.0,

    -- Network
    MAX_SERVER_VALIDATION_LATENCY_MS = 250
}

return Configuration
