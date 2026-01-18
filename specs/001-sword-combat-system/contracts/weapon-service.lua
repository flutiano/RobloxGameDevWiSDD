-- WeaponService Contract
-- Feature: 001-sword-combat-system
-- Purpose: Weapon management, durability, repair, and stat profiles

local WeaponService = {}

---

## Public API

### EquipWeapon
Equips a weapon to a player.

**Parameters:**
- `playerId: string` - Player equipping weapon
- `weaponType: WeaponType` - Type of weapon to equip

**Returns:**
- `Weapon` - The equipped weapon instance

**Behavior:**
- Creates weapon instance from weapon profile (FR-035 - full durability)
- Updates player's equippedWeapon
- Replicates equipped weapon state

---

### DegradeWeapon
Reduces weapon durability on use (FR-029).

**Parameters:**
- `playerId: string` - Player whose weapon degrades
- `actionType: DegradationActionType` - Type of action causing degradation

**Behavior:**
- Reduces durability by weapon's degradation rate
- If durability reaches 0, triggers weapon broken (FR-031)
- Replicates durability change
- If broken, removes damage capability

---

### RepairWeapon
Repairs a damaged weapon.

**Parameters:**
- `playerId: string` - Player repairing weapon
- `weaponId: string` - Weapon to repair
- `repairType: RepairType` - Type of repair service

**Returns:**
- `boolean` - true if repair was successful, false if insufficient resources

**Behavior:**
- Restores weapon durability to maxDurability
- Consumes repair resources (FR-032)
- Replicates updated durability
- Returns false if insufficient resources

---

### ReplaceWeapon
Replaces a broken weapon with a new one.

**Parameters:**
- `playerId: string` - Player replacing weapon
- `oldWeaponId: string` - Broken weapon to replace
- `newWeaponType: WeaponType` - Type of new weapon

**Returns:**
- `Weapon` - The new weapon instance

**Behavior:**
- Unequips old weapon (FR-033)
- Equips new weapon at full durability (FR-035, US4-A6)
- Removes old weapon from inventory

---

## Server Events (Client → Server)

### EquipWeaponRequest
RemoteEvent: Client requests to equip a weapon.

**Parameters:**
- `playerId: string` - Player equipping
- `weaponType: WeaponType` - Weapon type to equip

**Fires:** WeaponService.EquipWeapon

---

### RepairWeaponRequest
RemoteEvent: Client requests to repair a weapon.

**Parameters:**
- `playerId: string` - Player repairing
- `weaponId: string` - Weapon to repair

**Fires:** WeaponService.RepairWeapon

---

## Internal API (Service-to-Service)

### GetWeaponProfile
Retrieves weapon stat profile.

**Parameters:**
- `weaponType: WeaponType` - Weapon type to query

**Returns:**
- `WeaponProfile` - Weapon stat profile (damage, range, speed, etc.)

---

### GetPlayerWeapon
Retrieves player's current weapon.

**Parameters:**
- `playerId: string` - Player to query

**Returns:**
- `Weapon` or nil - Player's equipped weapon

---

### UpdateDurability
Updates weapon durability (called by other services).

**Parameters:**
- `playerId: string` - Player to update
- `weaponId: string` - Weapon to update
- `delta: number` - Change in durability

**Behavior:**
- Clamps value between 0 and maxDurability
- If durability reaches 0, sets isBroken = true (FR-031)
- If durability increases (repair), sets isBroken = false
- Replicates durability change
- Plays shatter effect if broken (FR-037)

---

## Weapon Profiles (FR-028)

| Weapon Type | Damage | Range (studs) | Speed (s) | Max Durability | Degradation Rate | Combo Multiplier | Finisher Bonus |
|-------------|--------|----------------|----------|---------------|----------------|-----------------|----------------|
| Rapier | 15 | 3.5 | 0.3 | 50 | 1.0 | 1.0 | 0 |
| Broadsword | 25 | 4.0 | 0.5 | 100 | 1.0 | 1.0 | 0 |
| Greatsword | 40 | 5.0 | 0.7 | 150 | 0.5 | 1.5 | 5 |

**Notes:**
- Rapier: Fast, weak, for quick aggressive play
- Broadsword: Balanced, standard choice
- Greatsword: Slow, powerful, with finisher bonus (FR-034)
- Degradation rate: Heavier weapons degrade slower (Assumption 208)

---

## Durability Behavior (FR-027, FR-029, FR-030, FR-031, FR-032)

### Degradation Rules:
- Each successful attack: -1 durability
- Each blocked hit: -1 durability
- Heavy weapons degrade at half rate (0.5 per action)
- Minimum durability: 0 (broken state)

### Repair Rules:
- Full repair: Restores to maxDurability
- Resources required: Gold, materials, or repair kits (Assumption 212)
- Can repair at any durability > 0

### Broken Weapon Behavior:
- Cannot deal damage (FR-031)
- Must be repaired or replaced (FR-032, FR-033)
- Plays "shatter" sound and visual effect (FR-037)
- Shows in HUD (FR-030)

---

## Accessibility Integration

### Durability Tension (SC-016):
- Weapons degrade noticeably but don't break too quickly
- Players must balance aggression with maintenance
- Visual warning at low durability (25% remaining)

---

return WeaponService
