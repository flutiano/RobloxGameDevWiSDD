-- StaminaService Contract
-- Feature: 001-sword-combat-system
-- Purpose: Server-side stamina management, regeneration, and consumption

local StaminaService = {}

---

## Public API

### ConsumeStamina
Consumes stamina for a combat action.

**Parameters:**
- `playerId: string` - Player consuming stamina
- `actionType: StaminaActionType` - Type of action
- `amount: number` - Base stamina cost

**Returns:**
- `boolean` - true if stamina was consumed successfully, false if insufficient stamina

**Behavior:**
- Checks if player has sufficient stamina
- Deducts amount from current stamina
- If stamina reaches 0, prevents future combat actions (FR-017)
- Returns false if insufficient stamina

---

### RegenerateStamina
Regenerates stamina over time (server tick).

**Parameters:**
- `playerId: string` - Player to regenerate

**Behavior:**
- Regenerates stamina at constant rate (20 per second)
- Only regenerates if not in combat (FR-018)
- Includes brief delay after combat ends (Assumption 193)
- Pauses during stamina consumption actions

---

### SetCombatState
Marks player as in combat (stops stamina regeneration).

**Parameters:**
- `playerId: string` - Player entering/leaving combat
- `inCombat: boolean` - Whether player is in combat

**Behavior:**
- If inCombat is true: Stop stamina regeneration
- If inCombat is false: Start/sto[ stamina regeneration after delay

---

## Server Events (Client → Server)

### StaminaConsumed
RemoteEvent: Client reports stamina consumption to server.

**Parameters:**
- `playerId: string` - Player who consumed stamina
- `actionType: StaminaActionType` - Type of action
- `amount: number` - Amount consumed

**Fires:** StaminaService.ConsumeStamina

---

## Internal API (Service-to-Service)

### GetCurrentStamina
Retrieves current stamina value.

**Parameters:**
- `playerId: string` - Player to query

**Returns:**
- `number` - Current stamina (0-100)

---

### UpdateStamina
Updates stamina value (called by other services).

**Parameters:**
- `playerId: string` - Player to update
- `delta: number` - Change in stamina (positive or negative)

**Behavior:**
- Clamps value between 0 and maxStamina
- Replicates change to ReplicatedStorage
- If stamina reaches 0, prevents combat actions

---

## Stamina Costs (FR-016, FR-010, FR-009)

| Action Type | Cost | Notes |
|-------------|------|-------|
| Light Attack | 10 | Fast, low cost |
| Heavy Attack | 25 | Slow, high cost |
| Block (per hit) | 5 | Small cost per blocked hit |
| Parry | 5 | Small cost, rewards perfect timing |
| Dodge | 20 | Moderate cost |
| Riposte | 15 | Counter-attack |

**Behavior:**
- Light attacks consume 10 stamina (FR-016, Assumption 195)
- Heavy attacks consume 25 stamina (more than light, Assumption 196)
- Blocking consumes 5 stamina per blocked hit (FR-010)
- Parrying consumes 5 stamina (small cost, Assumption 199)
- Dodging consumes 20 stamina (moderate cost, Assumption 198)
- Riposte consumes 15 stamina (counter-attack)

---

## Regeneration Rules (FR-018)

- **Rate**: 20 stamina per second (configurable)
- **Start Delay**: 1.5 seconds after combat ends (Assumption 193)
- **Condition**: Only regenerates when not in combat (FR-018)
- **Pause**: Pauses during stamina consumption actions

**Calculation:**
```
stamina = math.min(maxStamina, stamina + (rate * deltaTime))
```

---

return StaminaService
