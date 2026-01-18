# Data Model: Fast-Paced Sword Combat System

**Feature**: 001-sword-combat-system
**Date**: 2026-01-18
**Status**: Draft

---

## Overview

This document defines the data model for the sword combat system, including all entities, their relationships, attributes, and validation rules. The data model is designed to support server-authoritative multiplayer with client-side prediction.

---

## Entity Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     Player/Enemy (CombatEntity)          │
│  ┌─────────────────────────────────────────────┐   │
│  │           CombatState                     │   │
│  │  ┌─────────────────────────────────┐   │   │
│  │  │ Stance, ComboChain, Stamina  │   │   │
│  │  └─────────────────────────────────┘   │   │
│  │  ┌─────────────────────────────────┐   │   │
│  │  │     Weapon (Equipped)        │   │   │
│  │  │  Durability, Properties      │   │   │
│  │  └─────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────┘   │
│                                                   │
└───────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│                  WeaponType (Profile)               │
│  ┌─────────────────────────────────────────────┐   │
│  │   Damage, Range, Speed,             │   │
│  │   MaxDurability, ComboCapabilities     │   │
│  └─────────────────────────────────────────────┘   │
└───────────────────────────────────────────────────┘
```

---

## Core Entities

### 1. CombatEntity (Player/Enemy)

**Purpose**: Represents any combat-capable entity (both players and enemies) with health, stamina, and combat state.

**Attributes**:

| Attribute | Type | Description | Validation Rules |
|-----------|------|-------------|-------------------|
| `playerId` | string | Unique player identifier (UUID from Roblox) | Required, immutable |
| `name` | string | Display name | Optional |
| `health` | number | Current health value | >= 0, <= maxHealth |
| `maxHealth` | number | Maximum possible health | > 0 |
| `stamina` | number | Current stamina value (0-100) | >= 0, <= maxStamina |
| `maxStamina` | number | Maximum possible stamina | > 0, default: 100 |
| `combatState` | CombatState | Current combat state | Required |
| `equippedWeapon` | Weapon or nil | Currently equipped weapon | Optional (fist fighting allowed) |
| `isDead` | boolean | Entity death state | Default: false |
| `teamId` | number | Team affiliation (TeamService) | Required |
| `canAct` | boolean | Whether entity can perform actions | True if !isDead and stamina > 0 |

**Relationships**:
- **Has many** `CombatState` (current active state)
- **Has one** `Weapon` (equipped weapon)
- **Targets** `CombatEntity` (other entities)

**Roblox Implementation**:
```lua
-- src/shared/CombatTypes.lua
export type CombatEntity = {
    playerId: string,
    name: string?,
    health: number,
    maxHealth: number,
    stamina: number,
    maxStamina: number,
    combatState: CombatState,
    equippedWeapon: Weapon?,
    isDead: boolean,
    teamId: number,
    canAct: boolean
}

-- ReplicatedStorage/Values/PlayerStats.lua
local Players = {}

function Players.new(player: Player)
    return {
        playerId = player.UserId,
        name = player.Name,
        health = 100,
        maxHealth = 100,
        stamina = 100,
        maxStamina = 100,
        combatState = CombatState.Idle,
        equippedWeapon = nil,
        isDead = false,
        teamId = player.Team and player.Team.NumValue or 0,
        canAct = true
    }
end

return Players
```

---

### 2. CombatState

**Purpose**: Tracks the complete state of a combat entity including stance, active combo chain, and status effects.

**Attributes**:

| Attribute | Type | Description | Validation Rules |
|-----------|------|-------------|-------------------|
| `stance` | Stance | Current combat stance | Required |
| `comboChain` | {AttackType} | Sequence of attacks in current combo | Max length: 5 |
| `comboTimer` | number | Time since last attack (ticks) | >= 0 |
| `lastHitTime` | number | Timestamp of last successful hit | >= 0 |
| `statusEffects` | {StatusEffect} | Active status effects (stun, slow, etc.) | Optional |
| `isInvulnerable` | boolean | Invulnerability frames (dodge) | Default: false |
| `canParry` | boolean | Whether parry is available | Default: false |
| `isAttacking` | boolean | Currently in attack animation | Default: false |
| `isBlocking` | boolean | Currently blocking | Default: false |
| `isDodging` | boolean | Currently dodging | Default: false |

**Sub-Entity: Stance**

| Stance | Description | Valid Transitions |
|--------|-------------|-------------------|
| `Idle` | Default state, can initiate any action | → Any combat action |
| `LightAttack_Windup` | Light attack preparation | → LightAttack_Active (after duration) or Idle (interrupted) |
| `LightAttack_Active` | Light attack hitbox active | → LightAttack_Recovery (after duration) |
| `LightAttack_Recovery` | Light attack cooldown | → Idle (after cooldown) or queue next attack |
| `HeavyAttack_Windup` | Heavy attack preparation | → HeavyAttack_Active (after duration) or Idle (interrupted) |
| `HeavyAttack_Active` | Heavy attack hitbox active | → HeavyAttack_Recovery (after duration) |
| `HeavyAttack_Recovery` | Heavy attack cooldown | → Idle (after cooldown) or queue next attack |
| `Blocking` | Holding block input | → Parried (on perfect parry) or Idle (released) |
| `Parried` | Successfully parried enemy attack | → Riposte_Active (brief window) or Idle |
| `Riposte_Active` | Counter-attack after parry | → Idle (after duration) |
| `Dodging` | Invulnerability during dodge | → Idle (after invulnerability ends) |
| `Stunned` | Cannot act, waiting for stun to expire | → Idle (after stun duration) |

**Sub-Entity: StatusEffect**

| Effect | Description | Duration | Stacks? |
|--------|-------------|----------|--------|
| `Stun` | Cannot act, no input accepted | Fixed duration | No |
| `Slow` | Movement reduced by X% | Fixed duration | No |
| `Bleed` | Damage over time | Fixed duration | Yes |
| `Poison` | Damage over time | Fixed duration | Yes |
| `Burning` | Damage over time | Fixed duration | Yes |

**Roblox Implementation**:
```lua
-- src/shared/CombatEnums.lua
export enum Stance = {
    Idle = "Idle",
    LightAttack_Windup = "LightAttack_Windup",
    LightAttack_Active = "LightAttack_Active",
    LightAttack_Recovery = "LightAttack_Recovery",
    HeavyAttack_Windup = "HeavyAttack_Windup",
    HeavyAttack_Active = "HeavyAttack_Active",
    HeavyAttack_Recovery = "HeavyAttack_Recovery",
    Blocking = "Blocking",
    Parried = "Parried",
    Riposte_Active = "Riposte_Active",
    Dodging = "Dodging",
    Stunned = "Stunned"
}

export enum StatusEffectType = {
    Stun = "Stun",
    Slow = "Slow",
    Bleed = "Bleed",
    Poison = "Poison",
    Burning = "Burning"
}

export type CombatState = {
    stance: Stance,
    comboChain: {AttackType},
    comboTimer: number,
    lastHitTime: number,
    statusEffects: {StatusEffect},
    isInvulnerable: boolean,
    canParry: boolean,
    isAttacking: boolean,
    isBlocking: boolean,
    isDodging: boolean
}

-- State machine transition function
function CombatState.canTransition(newState: Stance): boolean
    local currentState = self.stance

    -- Define valid transitions
    local validTransitions: {[Stance]: {Stance}} = {
        [Stance.Idle]: {
            [Stance.LightAttack_Windup] = true,
            [Stance.HeavyAttack_Windup] = true,
            [Stance.Blocking] = true,
            [Stance.Dodging] = true
        },
        [Stance.Blocking]: {
            [Stance.Parried] = true, -- On perfect parry
            [Stance.Idle] = true -- On release
        },
        [Stance.Dodging]: {
            [Stance.Idle] = true -- After invulnerability ends
        }
        -- ... other states
    }

    -- Check if transition is valid
    return validTransitions[currentState][newState] or false
end
```

---

### 3. Weapon

**Purpose**: Represents a sword with unique properties, current durability, and combo capabilities.

**Attributes**:

| Attribute | Type | Description | Validation Rules |
|-----------|------|-------------|-------------------|
| `weaponId` | string | Unique weapon identifier | Required, immutable |
| `name` | string | Display name | Required |
| `weaponType` | WeaponType | Weapon category (Rapier, Broadsword, etc.) | Required |
| `damage` | number | Base damage per hit | > 0 |
| `attackRange` | number | Hit detection range in studs | > 0 |
| `attackSpeed` | number | Attack duration in seconds | > 0 |
| `currentDurability` | number | Current durability | >= 0, <= maxDurability |
| `maxDurability` | number | Maximum possible durability | > 0 |
| `comboMultiplier` | number | Damage multiplier for combo hits (1.5x, etc.) | >= 1.0 |
| `degradationRate` | number | Durability lost per action | > 0, <= maxDurability |
| `isBroken` | boolean | Weapon broken state | Default: false |
| `finisherBonus` | number | Bonus damage on finisher (FR-034) | >= 0 |
| `comboCapabilities` | {ComboChain} | Supported combo patterns | Optional |

**Sub-Entity: WeaponType**

| WeaponType | Description | Damage | Range | Speed | Durability | Combo Style |
|------------|-------------|--------|-------|-------|-----------|------------|
| `Rapier` | Fast, weak | 15 | 3.5 | 0.3s | 50 | Fast chains, low damage |
| `Broadsword` | Balanced | 25 | 4.0 | 0.5s | 100 | Moderate chains, moderate damage |
| `Greatsword` | Slow, powerful | 40 | 5.0 | 0.7s | 150 | Slow chains, high damage |
| `Katana` | Fast, moderate | 30 | 4.5 | 0.4s | 75 | Speed-focused combos |

**Validation Rules**:
- **FR-031**: `currentDurability` <= 0 → `isBroken = true`
- **FR-035**: New weapons initialize at `maxDurability`
- **FR-029**: `currentDurability -= degradationRate` on each attack/blocked hit

**Roblox Implementation**:
```lua
-- src/shared/CombatTypes.lua
export enum WeaponType = {
    Rapier = "Rapier",
    Broadsword = "Broadsword",
    Greatsword = "Greatsword",
    Katana = "Katana"
}

export type Weapon = {
    weaponId: string,
    name: string,
    weaponType: WeaponType,
    damage: number,
    attackRange: number, -- in studs
    attackSpeed: number, -- in seconds
    currentDurability: number,
    maxDurability: number,
    comboMultiplier: number, -- e.g., 1.5 for finisher
    degradationRate: number,
    isBroken: boolean,
    finisherBonus: number,
    comboCapabilities: {string} -- e.g., {"L-L-L", "H-L", "L-H-L"}
}

-- src/server/Modules/WeaponProfiles.lua
local WeaponProfiles = {}

function WeaponProfiles.getProfile(weaponType: WeaponType): WeaponProfile
    local profiles = {
        [WeaponType.Rapier] = {
            damage = 15,
            attackRange = 3.5,
            attackSpeed = 0.3,
            maxDurability = 50,
            degradationRate = 1.0,
            comboMultiplier = 1.0,
            finisherBonus = 0,
            comboCapabilities = {"L-L-L", "L-L-L-L"}
        },
        [WeaponType.Broadsword] = {
            damage = 25,
            attackRange = 4.0,
            attackSpeed = 0.5,
            maxDurability = 100,
            degradationRate = 1.0,
            comboMultiplier = 1.0,
            finisherBonus = 0,
            comboCapabilities = {"L-H", "L-L-H"}
        },
        [WeaponType.Greatsword] = {
            damage = 40,
            attackRange = 5.0,
            attackSpeed = 0.7,
            maxDurability = 150,
            degradationRate = 0.5, -- Heavy weapons degrade slower
            comboMultiplier = 1.5,
            finisherBonus = 5, -- Bonus damage on finisher
            comboCapabilities = {"H", "H-H"}
        }
    }

    return profiles[weaponType] or WeaponProfiles.Broadsword -- Default
end

return WeaponProfiles
```

---

### 4. AttackHit (Network Event)

**Purpose**: Represents a hit event sent from client to server for validation.

**Attributes**:

| Attribute | Type | Description | Validation Rules |
|-----------|------|-------------|-------------------|
| `requestId` | string | Unique identifier for this hit request | Required |
| `attackerId` | string | Player who caused the hit | Required |
| `targetId` | string | Player who was hit | Required |
| `attackType` | AttackType | Type of attack (light, heavy, riposte) | Required |
| `timestamp` | number | Server tick when hit occurred | Required |
| `hitPosition` | Vector3 | Position where hit occurred (client prediction) | Required |
| `targetPosition` | Vector3 | Position of target at timestamp | Required |
| `predictedDamage` | number | Client-predicted damage | > 0 |

**Validation Rules**:
- **FR-040**: Server must validate hit distance and timing
- **FR-041**: Use client timestamps for lag compensation

**Roblox Implementation**:
```lua
-- src/shared/CombatTypes.lua
export enum AttackType = {
    Light = "Light",
    Heavy = "Heavy",
    Riposte = "Riposte"
}

export type AttackHit = {
    requestId: string,
    attackerId: string,
    targetId: string,
    attackType: AttackType,
    timestamp: number,
    hitPosition: Vector3,
    targetPosition: Vector3,
    predictedDamage: number
}

-- src/client/Services/PredictiveCombat.lua
local requestId = 0

function PredictiveCombat.sendHitPrediction(attacker: CombatEntity, target: CombatEntity, attackType: AttackType)
    requestId += 1
    local hitEvent: AttackHit = {
        requestId = tostring(requestId),
        attackerId = attacker.playerId,
        targetId = target.playerId,
        attackType = attackType,
        timestamp = tick(),
        hitPosition = attacker:GetPivot().Position,
        targetPosition = target:GetPivot().Position,
        predictedDamage = attacker.equippedWeapon.damage
    }

    -- Send to server for validation
    CombatService.ValidateHit:FireServer(hitEvent)

    -- Client prediction (immediate visual feedback)
    PlayHitEffect(target:GetPivot().Position)
    ShowDamageNumber(target, hitEvent.predictedDamage)

    return hitEvent.requestId
end
```

---

## Data Flows

### 1. Combat Action Flow

```
Player Input
    ↓
CombatController (Client)
    ↓
Update CombatState (Client Prediction)
    ↓
Send Action to Server (Network)
    ↓
CombatService (Server - Authoritative)
    ↓
Validate & Process
    ↓
Replicate State Change (Network)
    ↓
All Clients Update State
    ↓
Play Animations (All Clients)
    ↓
Show Visual Feedback
```

### 2. Hit Validation Flow

```
Client Predicts Hit
    ↓
Send AttackHit Event
    ↓
ValidationService (Server)
    ↓
Check Distance (attacker at timestamp vs target at timestamp)
    ↓
Check Timing (within attack active frames)
    ↓
Check Friendly Fire (team check)
    ↓
Apply Damage (if valid) OR Reject (if invalid)
    ↓
Replicate Damage Event
    ↓
Client Receives Confirmation OR Correction
    ↓
Update Visuals (confirm or rollback prediction)
```

### 3. State Transition Flow

```
Current State + User Action
    ↓
StateMachine.canTransition(newState)
    ↓
If Valid:
    ↓
Exit Current State (cleanup)
    ↓
Enter New State (init)
    ↓
Update ReplicatedStorage
    ↓
All Clients Receive New State
```

---

## Storage Strategy

### Server-Authoritative Data (ReplicatedStorage)

```
ReplicatedStorage/
├── Values/
│   ├── PlayerStats/                 -- Per-player combat state
│   │   └── [playerId]/
│   │       ├── health: number
│   │       ├── stamina: number
│   │       ├── combatState: CombatState
│   │       └── isDead: boolean
│   │
│   ├── WeaponInventory/            -- Per-player weapons
│   │   └── [playerId]/
│   │       └── [weaponId]: Weapon
│   │
│   └── CombatConfiguration/       -- Global combat settings
│       ├── parryWindowMs: number
│       ├── gameSpeedMultiplier: number
│       └── accessibilityMode: boolean
│
└── Tables/
    ├── WeaponTypes/               -- Static weapon profiles
    │   ├── Rapier: WeaponProfile
    │   ├── Broadsword: WeaponProfile
    │   └── Greatsword: WeaponProfile
    │
    └── CombatSettings/           -- Game balance tuning
        ├── staminaRegenRate: number
        ├── staminaRegenDelay: number
        └── comboWindowSeconds: number
```

### Client-Side Cache (for performance)

- Local copies of current state (for UI updates)
- Predicted hit queue (for client prediction rollback)
- Cached weapon profiles (to avoid ReplicatedStorage read latency)

---

## Indexing & Querying

### CombatState Queries

```lua
-- Get all players in combat state
function CombatService.getInCombat(): {CombatEntity}

-- Get specific player's state
function CombatService.getPlayerState(playerId: string): CombatEntity

-- Check if player can perform action
function CombatState.canPerformAction(actionType: string): boolean
    return not self.isDead
           and self.stamina >= getStaminaCost(actionType)
           and not (self.statusEffects:find(function(e) return e.type == "Stun"))
end
```

### Weapon Queries

```lua
-- Get weapon profile
function WeaponService.getProfile(weaponType: WeaponType): WeaponProfile

-- Get player's current weapon
function WeaponService.getPlayerWeapon(playerId: string): Weapon?

-- Get all weapon types
function WeaponService.getAllWeaponTypes(): {WeaponType: WeaponProfile}
```

### Combat History Queries

```lua
-- Get recent hits for analytics (FR-025)
function CombatService.getRecentHits(playerId: string, count: number): {AttackHit}

-- Get damage dealt statistics
function CombatService.getDamageStats(playerId: string): {total: number, recent: number}
```

---

## Validation Rules

### Entity Validation

1. **CombatEntity**:
   - `health` must be between 0 and `maxHealth`
   - `stamina` must be between 0 and `maxStamina`
   - `isDead = true` → `canAct = false`
   - Cannot attack if `stamina < actionCost`

2. **Weapon**:
   - `currentDurability` must be between 0 and `maxDurability`
   - `isBroken = true` → Cannot deal damage (FR-031)
   - Cannot attack if `currentDurability <= 0`

3. **CombatState**:
   - `comboChain` max length: 5 attacks
   - `comboTimer` reset on miss or timeout (FR-021)
   - Cannot transition to invalid states (enforced by state machine)

### Network Validation

1. **Hit Distance**:
   - Max distance: 5 studs (configurable per weapon type)
   - Use server-side positions at timestamp

2. **Hit Timing**:
   - Must be within attack active frames
   - Use attacker's state at timestamp

3. **Friendly Fire Prevention**:
   - Check `teamId` before applying damage
   - Teammates immune to damage

---

## Scalability Considerations

### Player Count Scaling

- Target: 10-16 players per combat encounter
- Max: 32 players per server (practical limit)
- Network: Position updates at 20Hz (50ms intervals)

### Performance Optimization

1. **Batch Updates**:
   - Send state changes once per tick, not multiple network calls
   - Use table pooling to avoid GC pressure

2. **Spatial Partitioning** (for >20 players):
   - Use octree or spatial hash for fast entity lookup
   - Only check hits against nearby entities

3. **Rate Limiting**:
   - Limit hit detection frequency
   - Prevent attack spamming through state machine

---

## Security Considerations

### Anti-Cheat Measures

1. **Server-Side Validation**:
   - All damage calculated server-side
   - All hit detection validated server-side
   - Client predictions can be rejected

2. **State Synchronization**:
   - Combat state is server-authoritative (ReplicatedStorage)
   - Client cannot modify its own state directly

3. **Timestamp Verification**:
   - Use client timestamps with server tick validation
   - Reject requests from the future or too far in the past

---

## Future Extensions

### Potential Enhancements

1. **Combat Analytics**:
   - Track win rates, hit accuracy, favorite weapons
   - Balance tuning based on player data

2. **Spectator Mode**:
   - Replicate combat state to spectators
   - Ghost players to show prediction/correction

3. **Skill Rating System**:
   - ELO-style rating based on combat performance
   - Matchmaking based on skill level

---

**Status**: ✅ Data model defined
