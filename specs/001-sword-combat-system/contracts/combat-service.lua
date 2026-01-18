-- CombatService Contract
-- Feature: 001-sword-combat-system
-- Purpose: Server-authoritative combat logic, hit validation, damage calculation

local CombatService = {}

---

## Public API

### ValidateHit
Validates a client-predicted hit and applies damage if valid.

**Parameters:**
- `attackerId: string` - Player who caused the hit
- `targetId: string` - Player who was hit
- `attackType: AttackType` - Type of attack (Light, Heavy, Riposte)
- `timestamp: number` - Client tick when hit occurred
- `hitPosition: Vector3` - Position where hit occurred (client prediction)
- `targetPosition: Vector3` - Position of target at timestamp

**Returns:**
- `boolean` - true if hit was valid and damage applied, false if rejected

**Behavior:**
- Validates hit distance (max 5 studs based on weapon type)
- Validates timing (must be within attack active frames)
- Validates friendly fire (team check)
- Applies damage if all validations pass
- Rejects hit and notifies client if validation fails

---

function CombatService.ValidateHit(attackerId: string, targetId: string, attackType: AttackType, timestamp: number, hitPosition: Vector3, targetPosition: Vector3): boolean
    -- Implementation in server-side CombatService.lua
    -- Return true if valid and damage applied, false if rejected
    return true -- Placeholder
end

---

## Server Events (Client → Server)

### AttackHit
RemoteEvent: Client sends hit prediction to server.

**Parameters:**
- `attackerId: string` - Player who caused the hit
- `targetId: string` - Player who was hit
- `attackType: AttackType` - Type of attack
- `timestamp: number` - Client tick when hit occurred
- `hitPosition: Vector3` - Position where hit occurred
- `targetPosition: Vector3` - Position of target at timestamp

**Fires:** CombatService.ValidateHit

---

### ChangeCombatState
RemoteEvent: Client requests state change (e.g., start attack, block, dodge).

**Parameters:**
- `playerId: string` - Player requesting state change
- `newState: CombatState` - New combat state to transition to
- `actionParams: table` - Optional parameters for the action (e.g., attack direction)

**Fires:** CombatService.ChangeCombatState

---

## Server Events (Server → Client)

### DamageApplied
RemoteEvent: Server notifies all clients that damage was applied.

**Parameters:**
- `targetId: string` - Player who was damaged
- `damage: number` - Amount of damage applied
- `weaponType: WeaponType` - Type of weapon that caused damage
- `isFatal: boolean` - Whether damage was fatal (player died)

**Fires:** All clients

---

### StateChanged
RemoteEvent: Server notifies all clients of combat state change.

**Parameters:**
- `playerId: string` - Player whose state changed
- `oldState: CombatState` - Previous combat state
- `newState: CombatState` - New combat state

**Fires:** All clients

---

### WeaponBroken
RemoteEvent: Server notifies all clients that a weapon broke.

**Parameters:**
- `playerId: string` - Player whose weapon broke
- `weaponId: string` - Weapon that broke

**Fires:** All clients

---

## Internal API (Service-to-Service)

### GetPlayerState
Retrieves current combat state for a player.

**Parameters:**
- `playerId: string` - Player to query

**Returns:**
- `CombatEntity` - Player's combat entity data

---

### ApplyDamage
Applies damage to a target (called by ValidateHit).

**Parameters:**
- `attacker: CombatEntity` - Attacker entity
- `target: CombatEntity` - Target entity
- `damage: number` - Base damage amount
- `comboMultiplier: number` - Combo damage multiplier (1.0, 1.2, 1.5)
- `isFinisher: boolean` - Whether this is a finisher attack

**Side Effects:**
- Updates target.health
- Triggers target death if health <= 0
- Triggers combo chain update
- Replicates DamageApplied event

---

### ChangeState
Changes a player's combat state.

**Parameters:**
- `playerId: string` - Player to update
- `newState: Stance` - New stance
- `subState` (optional) - Sub-state if applicable
- `cleanupCallback` (optional) - Function to call on state exit

**Behavior:**
- Validates state transition is valid
- Calls cleanup callback for old state
- Initializes new state
- Updates ReplicatedStorage
- Fires StateChanged event

---

### UpdateComboChain
Updates player's combo chain.

**Parameters:**
- `playerId: string` - Player to update
- `attackType: AttackType` - Type of attack

**Behavior:**
- Adds attack to combo chain if within combo window
- Resets combo chain if window expired
- Triggers finisher bonus if 3-hit combo completed

---

return CombatService
