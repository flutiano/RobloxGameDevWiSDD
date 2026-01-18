--!strict

local StateMachine = {}
local CombatEnums = require(game.ReplicatedStorage.CombatEnums)
local WeaponProfiles = require(game.ServerScriptService.Server.Modules.WeaponProfiles)

local Stance = CombatEnums.Stance
local AttackType = CombatEnums.AttackType

-- Track active state timers per player
local stateTimers = {}

function StateMachine.canTransition(currentState, newState)
    -- Define valid transitions
    local validTransitions = {
        [Stance.Idle] = {
            [Stance.LightAttack_Windup] = true,
            [Stance.HeavyAttack_Windup] = true,
            [Stance.Blocking] = true,
            [Stance.Dodging] = true
        },
        [Stance.LightAttack_Windup] = {
            [Stance.LightAttack_Active] = true, -- After windup time
            [Stance.Idle] = true -- If interrupted
        },
        [Stance.LightAttack_Active] = {
            [Stance.LightAttack_Recovery] = true -- After active time
        },
        [Stance.LightAttack_Recovery] = {
            [Stance.Idle] = true, -- After recovery time
            [Stance.LightAttack_Windup] = true -- Combo chain
        },
        [Stance.HeavyAttack_Windup] = {
            [Stance.HeavyAttack_Active] = true,
            [Stance.Idle] = true
        },
        [Stance.HeavyAttack_Active] = {
            [Stance.HeavyAttack_Recovery] = true
        },
        [Stance.HeavyAttack_Recovery] = {
            [Stance.Idle] = true
        }
        -- Add more transitions as needed
    }

    local currentTransitions = validTransitions[currentState]
    return currentTransitions and currentTransitions[newState] or false
end

function StateMachine.startAttack(player, attackType)
    local profile = WeaponProfiles.getAttackProfile(attackType)
    if not profile then return false end

    -- Check if can start attack from current state
    local currentState = getPlayerState(player) -- Need to implement this
    if not StateMachine.canTransition(currentState, attackType .. "Attack_Windup") then
        return false
    end

    -- Start windup phase
    StateMachine.changeState(player, attackType .. "Attack_Windup")

    -- Schedule state transitions
    local windupState = attackType .. "Attack_Windup"
    local activeState = attackType .. "Attack_Active"
    local recoveryState = attackType .. "Attack_Recovery"

    delay(profile.windupTime, function()
        if getPlayerState(player) == windupState then
            StateMachine.changeState(player, activeState)
        end
    end)

    delay(profile.windupTime + profile.activeTime, function()
        if getPlayerState(player) == activeState then
            StateMachine.changeState(player, recoveryState)
        end
    end)

    delay(profile.windupTime + profile.activeTime + profile.recoveryTime, function()
        if getPlayerState(player) == recoveryState then
            StateMachine.changeState(player, Stance.Idle)
        end
    end)

    return true
end

function StateMachine.changeState(player, newState)
    -- TODO: Update ReplicatedStorage with new state
    print(player.Name .. " changed to state: " .. newState)

    -- Track timer for this state
    stateTimers[player.UserId] = {
        state = newState,
        startTime = tick()
    }
end

-- Helper function to get current player state
function getPlayerState(player)
    local timer = stateTimers[player.UserId]
    return timer and timer.state or Stance.Idle
end

return StateMachine
