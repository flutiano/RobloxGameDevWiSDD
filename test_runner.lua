--!strict

-- Simple test runner to verify modules can be loaded and basic functionality works
print("Running basic module validation tests...")

-- Test shared modules
local success, CombatTypes = pcall(require, game.ReplicatedStorage.Shared.CombatTypes)
if success then
    print("✅ CombatTypes loaded successfully")
else
    print("❌ CombatTypes failed to load:", CombatTypes)
end

local success2, CombatEnums = pcall(require, game.ReplicatedStorage.Shared.CombatEnums)
if success2 then
    print("✅ CombatEnums loaded successfully")
else
    print("❌ CombatEnums failed to load:", CombatEnums)
end

local success3, Configuration = pcall(require, game.ReplicatedStorage.Shared.Configuration)
if success3 then
    print("✅ Configuration loaded successfully")
else
    print("❌ Configuration failed to load:", Configuration)
end

-- Test server modules
local success4, CombatService = pcall(require, game.ServerScriptService.Server.Services.CombatService)
if success4 then
    print("✅ CombatService loaded successfully")

    -- Test basic functionality
    local mockPlayer = {UserId = 12345, Name = "TestPlayer"}
    local mockHitData = {
        attackerId = 12345,
        targetId = 67890,
        attackType = "Light",
        timestamp = tick(),
        hitPosition = Vector3.new(0,0,0),
        targetPosition = Vector3.new(1,0,0),
        predictedDamage = 25
    }

    local validationResult = CombatService.validateHit(mockPlayer, mockHitData)
    print("   CombatService.validateHit returned:", validationResult)
else
    print("❌ CombatService failed to load:", CombatService)
end

local success5, StateMachine = pcall(require, game.ServerScriptService.Server.Modules.StateMachine)
if success5 then
    print("✅ StateMachine loaded successfully")

    -- Test basic functionality
    local canTransition = StateMachine.canTransition("Idle", "LightAttack_Windup")
    print("   StateMachine.canTransition(Idle->LightAttack_Windup):", canTransition)
else
    print("❌ StateMachine failed to load:", StateMachine)
end

local success6, WeaponProfiles = pcall(require, game.ServerScriptService.Server.Modules.WeaponProfiles)
if success6 then
    print("✅ WeaponProfiles loaded successfully")

    -- Test basic functionality
    local lightProfile = WeaponProfiles.getAttackProfile("Light")
    print("   WeaponProfiles.getAttackProfile(Light) returned profile with damageMultiplier:", lightProfile.damageMultiplier)
else
    print("❌ WeaponProfiles failed to load:", WeaponProfiles)
end

print("Module validation complete!")