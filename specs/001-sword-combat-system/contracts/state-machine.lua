-- StateMachine Contract
-- Feature: 001-sword-combat-system
-- Purpose: Combat state machine with hierarchical states and event-driven transitions

local StateMachine = {}

---

## Public API

### ChangeState
Transitions to a new combat state.

**Parameters:**
- `playerId: string` - Player changing state
- `newState: Stance` - New stance to transition to
- `subState` (optional) - Sub-state if applicable
- `interruptCurrent` (optional, default: false) - Whether to force interrupt current state

**Returns:**
- `boolean` - true if transition was successful, false if invalid transition

**Behavior:**
- Validates transition is allowed (from current state)
- Calls exit callback for current state
- Calls entry callback for new state
- Updates ReplicatedStorage
- Returns false if transition is invalid

---

### GetCurrentState
Retrieves current combat state.

**Parameters:**
- `playerId: string` - Player to query

**Returns:**
- `CombatState` - Current combat state data

---

### CanTransition
Checks if a state transition is valid.

**Parameters:**
- `currentState: Stance` - Current stance
- `newState: Stance` - Target stance

**Returns:**
- `boolean` - true if transition is valid

---

## State Definitions

### Main Stances

| Stance | Description | Duration | Can Queue | Can Interrupt | Valid From |
|---------|-------------|----------|-----------|-------------|
| Idle | Default state, can initiate any action | N/A | No | Any action |
| LightAttack_Windup | Light attack preparation | 0.15s | Yes | Idle |
| LightAttack_Active | Light attack hitbox active | 0.3s | No | Windup |
| LightAttack_Recovery | Light attack cooldown | 0.2s | Yes | Active |
| HeavyAttack_Windup | Heavy attack preparation | 0.3s | Yes | Idle |
| HeavyAttack_Active | Heavy attack hitbox active | 0.5s | No | Windup |
| HeavyAttack_Recovery | Heavy attack cooldown | 0.3s | Yes | Active |
| Blocking | Holding block input | Indefinite | Yes | Idle, Parried |
| Parried | Successfully parried enemy | 0.5s | No | Blocking (perfect timing) |
| Riposte_Active | Counter-attack after parry | 0.2s | No | Parried |
| Dodging | Invulnerability during dodge | 0.4s | No | Idle |
| Stunned | Cannot act, waiting for stun to expire | 1.0s | No | Any damage, parry, dodge |

**Notes:**
- **FR-006**: Attack cooldowns enforced through Recovery states
- **FR-007**: Attack queuing supported (states marked "Can Queue")
- **FR-015**: Invulnerability frames during Dodge state
- **FR-012**: Parry state includes brief stun duration

---

## State Transitions

### Transition Rules

```lua
-- Valid transitions from each state
local transitions = {
    [Stance.Idle]: {
        [Stance.LightAttack_Windup] = true,
        [Stance.HeavyAttack_Windup] = true,
        [Stance.Blocking] = true,
        [Stance.Dodging] = true
    },
    [Stance.LightAttack_Windup]: {
        [Stance.LightAttack_Active] = true, -- After duration
        [Stance.Idle] = true -- If interrupted
    },
    [Stance.LightAttack_Active]: {
        [Stance.LightAttack_Recovery] = true -- After duration
    },
    [Stance.LightAttack_Recovery]: {
        [Stance.Idle] = true, -- After cooldown
        [Stance.LightAttack_Windup] = true -- Queue next attack
    },
    [Stance.HeavyAttack_Windup]: {
        [Stance.HeavyAttack_Active] = true, -- After duration
        [Stance.Idle] = true -- If interrupted
    },
    [Stance.HeavyAttack_Active]: {
        [Stance.HeavyAttack_Recovery] = true -- After duration
    },
    [Stance.HeavyAttack_Recovery]: {
        [Stance.Idle] = true, -- After cooldown
        [Stance.HeavyAttack_Windup] = true -- Queue next attack
    },
    [Stance.Blocking]: {
        [Stance.Parried] = true, -- On perfect parry timing
        [Stance.Idle] = true -- On release
    },
    [Stance.Parried]: {
        [Stance.Riposte_Active] = true -- Automatic transition after brief delay
    },
    [Stance.Riposte_Active]: {
        [Stance.Idle] = true -- After duration
    },
    [Stance.Dodging]: {
        [Stance.Idle] = true -- After invulnerability ends
    },
    [Stance.Stunned]: {
        [Stance.Idle] = true -- After stun duration expires
    }
}

function StateMachine.canTransition(currentState: Stance, newState: Stance): boolean
    return transitions[currentState][newState] or false
end
```

---

## State Machine Behavior

### On State Entry
```lua
function StateMachine.onStateEntry(playerId: string, newState: Stance)
    local stateData = StateDefinitions[newState]

    -- Initialize state-specific data
    if stateData.hitboxActive then
        activateHitbox(playerId)
    end

    if stateData.canParry then
        enableParryWindow(playerId)
    end

    if stateData.isInvulnerable then
        setInvulnerability(playerId, true)
    end

    -- Update ReplicatedStorage
    CombatState[playerId].stance = newState
end
```

### On State Exit
```lua
function StateMachine.onStateExit(playerId: string, oldState: Stance)
    local stateData = StateDefinitions[oldState]

    -- Cleanup state-specific data
    if stateData.hitboxActive then
        deactivateHitbox(playerId)
    end

    if stateData.canParry then
        disableParryWindow(playerId)
    end

    if stateData.isInvulnerable then
        setInvulnerability(playerId, false)
    end

    -- Reset combo chain if state was interrupted
    if not (oldState == Stance.LightAttack_Active or oldState == Stance.HeavyAttack_Active) then
        CombatState[playerId].comboChain = {}
    end
end
```

### Special Behavior

#### Parry Timing (FR-011)
- Parry window: 200-250ms (adjustable for accessibility, FR-042)
- Check if enemy attack hits during parry window in Blocking state
- If perfect timing: Transition to Parried state

#### Combo Reset (FR-021)
- Reset combo chain if:
  - Attack misses (doesn't hit target)
  - Combo window expires (3 seconds from last hit, FR-019)
  - Player receives damage

#### Death/Respawn Cleanup (FR-039)
- Reset all combat states to Idle
- Clear all active hitboxes
- Clear combo chains
- Reset stamina to max

#### Tool Unequip (FR-038)
- Cancel all active hitboxes immediately
- Reset to Idle state
- Clear any queued actions

---

## Integration Points

### CombatService Integration
- CombatService calls StateMachine.ChangeState to update stance
- StateMachine notifies CombatService on state changes for validation

### AnimationController Integration
- StateMachine triggers animations on state entry
- Animation events trigger state transitions (e.g., AnimationFinished → Recovery)

### StaminaService Integration
- StateMachine checks stamina before allowing state transitions
- States consume stamina on entry

### WeaponService Integration
- StateMachine reads weapon properties for timing calculations
- Weapon durability affects state transitions (e.g., broken weapon cannot attack)

---

## Edge Case Handling

### Interruption During Attack Animation
- If interrupted: Return to Idle, cancel queued attacks
- Exception: Parry and Riposte are interruptible (by design)

### Stamina Depletion During Action
- Prevent initiating new actions if stamina <= 0 (FR-017)
- Allow current action to complete
- Allow movement but not combat actions

### Network Latency During Parry
- Use client timestamps for lag compensation
- Server validates parry timing with attacker's state at timestamp
- Apply generous window (250ms max) for accessibility

---

## Accessibility Support

### Configurable Parry Windows (FR-042)
```lua
-- Allow players to adjust parry difficulty
local parryWindowMs = CombatConfiguration.GetParryWindow(playerId) -- 100-300ms
```

### Simplified Controls (XAG 107)
- Single-button parry: Block input triggers parry check automatically during parry window
- Single-button dodge: Dodge button in facing direction (no directional + action combination)

---

return StateMachine
