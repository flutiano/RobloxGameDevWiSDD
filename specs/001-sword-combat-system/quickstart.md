# Quickstart Guide: Fast-Paced Sword Combat System

**Feature**: 001-sword-combat-system
**Last Updated**: 2026-01-18
**Target Audience**: Roblox Developers

---

## Overview

This guide provides a step-by-step walkthrough for implementing the fast-paced sword combat system. It covers project setup, development workflow, testing strategies, and deployment.

---

## Prerequisites

### Required Tools
- **Roblox Studio**: Latest version for development
- **Rojo**: For syncing project files to Roblox (if not already installed)
  - Install: `npm install -g @rbxts/rojo`
  - Version: 7.x or higher
- **Git**: For version control

### Roblox Knowledge Needed
- **Luau Basics**: Understanding of Roblox's typed Lua
- **ReplicatedStorage**: Server-authoritative data storage
- **RemoteEvents/RemoteFunctions**: Client-server communication
- **Humanoid**: Character animation system
- **AnimationController**: Animation playback and events

---

## Project Setup

### 1. Clone Repository (if not already done)
```bash
# Your repo URL
git clone <your-repo-url>
cd RobloxGameDev
```

### 2. Initialize Roblox Project Structure
```bash
# Create src directory structure
mkdir -p src/{client,server,shared}
mkdir -p src/client/{Controllers,Services,UI}
mkdir -p src/server/{Services,Modules,Shared/ReplicatedStorage}
mkdir -p tests/{unit,integration}

# Create ReplicatedStorage structure
mkdir -p src/server/Shared/ReplicatedStorage/{Values,Tables}

# Create feature directories
mkdir -p src/client/Controllers/CombatController
mkdir -p src/server/Services/CombatService
mkdir -p src/server/Modules/WeaponProfiles
```

### 3. Configure Rojo
Create `default.project.json` in project root:

```json
{
  "name": "RobloxGameDev",
  "tree": "./src",
  "servePort": 8000,
  "partitions": [
    {
      "name": "default",
      "path": ".",
      "target": "roblox",
      "mode": "place",
      "globIgnorePaths": [
        "testez/**"
      ],
      "globIgnoreRojojo": [
        "**/__projects__"
      ]
    }
  ]
}
```

### 4. Sync to Roblox
```bash
# Start Rojo sync server
rojo serve

# In Roblox Studio:
# 1. Open Roblox Studio
# 2. Create a new place (or open existing)
# 3. Insert Rojo sync: Right-click game container → "Sync with Rojo"
```

---

## Development Workflow

### Phase 1: Infrastructure (Week 1-2)

**Goal**: Set up shared modules and type definitions.

**Tasks**:
1. **Create Type Definitions** (`src/shared/CombatTypes.lua`):
   - Define `CombatEntity` type
   - Define `CombatState` type
   - Define `Weapon` type
   - Define enums: `Stance`, `AttackType`, `WeaponType`, `StatusEffectType`

2. **Create Shared Configuration** (`src/shared/Configuration.lua`):
   - Game balance constants (damage multipliers, timing windows)
   - Accessibility settings (parry window range, game speed multiplier)
   - Weapon stat profiles data

3. **Setup ReplicatedStorage Structure**:
   - Create `ReplicatedStorage/Values/PlayerStats` module
   - Create `ReplicatedStorage/Values/WeaponInventory` module
   - Create `ReplicatedStorage/Values/CombatConfiguration` module

**Success Criteria**:
- [ ] Type definitions compile without errors in Roblox Studio
- [ ] Configuration values load correctly
- [ ] ReplicatedStorage structure syncs to Roblox

---

### Phase 2: Server-Side Services (Week 3-4)

**Goal**: Implement authoritative game logic.

**Priority Order**: Combat → Stamina → Weapon → State Machine

#### 2.1 CombatService (P1 - Critical)
**File**: `src/server/Services/CombatService/CombatService.lua`

**Implementation Steps**:
1. Create service module skeleton
2. Implement `ValidateHit` function:
   - Server-side hit distance validation
   - Server-side timing validation
   - Friendly fire prevention
3. Implement `ApplyDamage` function:
   - Damage calculation with combo multiplier
   - Health update
   - Death detection
   - Trigger `DamageApplied` RemoteEvent
4. Implement `ChangeState` integration:
   - Call StateMachine.ChangeState
   - Validate state transitions
5. Set up RemoteEvents:
   - `AttackHit` (client → server)
   - `ChangeCombatState` (client → server)
   - `DamageApplied` (server → all clients)
   - `StateChanged` (server → all clients)

**Success Criteria**:
- [ ] Hit validation prevents exploits (distance, timing, team)
- [ ] Damage applies correctly with combo multipliers
- [ ] Death detection works (health <= 0)
- [ ] All RemoteEvents fire correctly

#### 2.2 StaminaService (P1 - Critical)
**File**: `src/server/Services/StaminaService/StaminaService.lua`

**Implementation Steps**:
1. Create service module skeleton
2. Implement `ConsumeStamina` function:
   - Check sufficient stamina
   - Deduct cost
   - Prevent actions at 0 stamina (FR-017)
3. Implement `RegenerateStamina` function:
   - 20 stamina per second regeneration (FR-018)
   - 1.5s delay after combat ends (Assumption 193)
   - Only regenerate when not in combat
4. Implement `SetCombatState` function:
   - Mark in/out of combat
   - Start/stop regeneration with delay
5. Set up RemoteEvents:
   - `StaminaConsumed` (client → server)

**Stamina Costs** (FR-016, FR-010, FR-009, Assumption 195-199):
```lua
local StaminaCosts = {
    LightAttack = 10,
    HeavyAttack = 25,
    BlockHit = 5,
    Parry = 5,
    Dodge = 20,
    Riposte = 15
}
```

**Success Criteria**:
- [ ] Stamina consumption matches cost table
- [ ] Regeneration works at 20 per second
- [ ] Delay after combat ends works
- [ ] Stamina 0 prevents combat actions

#### 2.3 WeaponService (P2 - Important)
**File**: `src/server/Services/WeaponService/WeaponService.lua`

**Implementation Steps**:
1. Create service module skeleton
2. Implement `EquipWeapon` function:
   - Load weapon profile (FR-035 - full durability)
   - Update player's equippedWeapon
3. Implement `DegradeWeapon` function:
   - Apply degradation rate (FR-029)
   - Trigger weapon broken at 0 (FR-031)
   - Play shatter effect (FR-037)
4. Implement `RepairWeapon` function:
   - Check resources (FR-032)
   - Restore to maxDurability
5. Implement `ReplaceWeapon` function:
   - Unequip old weapon
   - Equip new weapon at full durability
6. Create `WeaponProfiles.lua`:
   - Rapier: damage 15, range 3.5, speed 0.3s, durability 50
   - Broadsword: damage 25, range 4.0, speed 0.5s, durability 100
   - Greatsword: damage 40, range 5.0, speed 0.7s, durability 150

**Success Criteria**:
- [ ] Weapons equip with correct stats
- [ ] Durability degrades on attack/block
- [ ] Broken weapons cannot deal damage
- [ ] Repair restores to max durability
- [ ] Weapon profiles match spec requirements

#### 2.4 State Machine (P2 - Important)
**File**: `src/server/Modules/StateMachine/StateMachine.lua`

**Implementation Steps**:
1. Create state machine module skeleton
2. Define all states (Idle, Attack windup/active/recovery, Blocking, Parried, Dodging, Stunned)
3. Implement state transition validation:
   - Valid transition matrix
   - `canTransition(current, new)` function
4. Implement state entry/exit callbacks:
   - Activate hitboxes on attack active
   - Deactivate hitboxes on exit
   - Enable parry window in blocking
   - Enable invulnerability in dodge
   - Clean up combo chains on miss/interrupt
5. Implement special behaviors:
   - Parry timing (200-250ms, FR-042)
   - Combo reset conditions (FR-021)
   - Death/respawn cleanup (FR-039)
   - Tool unequip handling (FR-038)

**Success Criteria**:
- [ ] State transitions work correctly
- [ ] Parry window configurable (100-300ms)
- [ ] Combo chains reset on miss
- [ ] Death/respawn clears all states

**Success Criteria**:
- [ ] All services implement their contracts
- [ ] Server-authoritative validation working
- [ ] State machine prevents invalid transitions
- [ ] All RemoteEvents implemented and tested

---

### Phase 3: Client-Side Controllers (Week 5-6)

**Goal**: Implement input handling, client prediction, and UI.

#### 3.1 CombatController (P1 - Critical)
**File**: `src/client/Controllers/CombatController/CombatController.lua`

**Implementation Steps**:
1. Create controller skeleton (LocalScript in StarterPlayerScripts)
2. Implement input binding:
   - `UserInputService` for keyboard/mouse
   - `ContextActionService` for gamepad
   - Full input remapping support (FR-XXX, XAG 107)
3. Implement client prediction:
   - Raycast hit detection locally
   - Show hit effects immediately for responsiveness
   - Send `AttackHit` event to server with timestamp
4. Implement action handling:
   - Light attack (quick input, FR-001)
   - Heavy attack (hold input, FR-002)
   - Block (hold input, FR-008)
   - Dodge (directional input, FR-014)
5. Integrate with state machine:
   - Send `ChangeCombatState` to server
   - Update local combat state
6. Handle server responses:
   - `DamageApplied`: Update visuals
   - `StateChanged`: Update animations
   - Hit rejection: Rollback prediction

**Success Criteria**:
- [ ] All inputs work (keyboard, mouse, gamepad)
- [ ] Input remapping allows any action to any input
- [ ] Client prediction shows hits immediately
- [ ] Server corrections handled gracefully

#### 3.2 AnimationController (P1 - Critical)
**File**: `src/client/Controllers/AnimationController/AnimationController.lua`

**Implementation Steps**:
1. Create controller skeleton (LocalScript in StarterCharacterScripts)
2. Implement animation loading:
   - Use `Humanoid:LoadAnimation()`
   - Load all attack, block, parry, dodge animations
3. Implement animation event binding:
   - Use `AnimationTrack:GetMarkerReachedSignal("Hit")` for timing
   - Use `AnimationTrack.Ended` for state transitions
4. Implement animation speed adjustments:
   - Scale with game speed setting (accessibility, FR-XXX)
5. Integrate with state machine:
   - Play correct animation for each state
   - Trigger state transitions on animation events

**Success Criteria**:
- [ ] All animations load and play
- [ ] Animation events trigger state changes
- [ ] Animation speed scales with game speed setting

#### 3.3 UI/CombatHUD (P2 - Important)
**File**: `src/client/UI/CombatHUD/CombatHUD.lua`

**Implementation Steps**:
1. Create HUD module (StarterGui)
2. Implement health bar display:
   - Player health and max health
   - Smooth health reduction animation
3. Implement stamina bar display (FR-036):
   - Current stamina and max stamina
   - Low stamina warning (25% remaining, FR-037)
4. Implement weapon durability display (FR-030):
   - Current and max durability
   - Weapon name and type
5. Implement damage numbers:
   - Show floating damage numbers on hits
   - Combo counter
6. Implement status effects:
   - Stun/slow/poison indicators
   - Invulnerability visual (during dodge)

**Success Criteria**:
- [ ] Health bar shows correct values
- [ ] Stamina bar shows correct values
- [ ] Durability shows correctly
- [ ] Damage numbers display on hits
- [ ] Status effects visible

**Success Criteria**:
- [ ] CombatController handles all inputs
- [ ] AnimationController plays all animations
- [ ] CombatHUD displays all required information
- [ ] Client prediction works with server validation
- [ ] Input remapping supported

---

### Phase 4: Testing (Week 7-8)

**Goal**: Comprehensive testing of all combat systems.

#### 4.1 Unit Tests
**File**: `tests/unit/CombatService.test.lua`

**Test Cases**:
1. Hit validation:
   - Test distance validation (too far hits rejected)
   - Test timing validation (too early/late rejected)
   - Test friendly fire (teammate immunity)
2. Damage calculation:
   - Test base damage
   - Test combo multipliers (1.0, 1.2, 1.5)
   - Test finisher bonus (FR-034)
3. Stamina:
   - Test consumption for all action types
   - Test regeneration rate and delay
4. Weapon:
   - Test degradation rates
   - Test repair and replacement

**Success Criteria**:
- [ ] All unit tests pass
- [ ] Hit validation prevents exploits

#### 4.2 Integration Tests
**File**: `tests/integration/CombatFlow.test.lua`

**Test Scenarios**:
1. Basic attack flow:
   - Player attacks enemy
   - Server validates
   - Damage applied
   - Visuals update
2. Defensive flow:
   - Player blocks attack
   - Player parries enemy
   - Player dodges attack
3. Combo flow:
   - 3-hit combo execution
   - Finisher bonus applies
4. Edge cases:
   - Death during attack (FR-039)
   - Weapon unequip mid-attack (FR-038)
   - Network latency scenarios

**Success Criteria**:
- [ ] All integration tests pass
- [ ] Client-server prediction works correctly

#### 4.3 Manual Playtesting
**Test Scenarios**:
1. Basic combat (10+ iterations)
2. Stress test (20+ entities fighting)
3. Network simulation (150ms ping)
4. Accessibility testing:
   - Input remapping
   - Assist mode (FR-XXX)
   - Game speed adjustment (FR-XXX)
5. Weapon testing:
   - All 3 weapon types
   - Durability degradation

**Success Criteria**:
- [ ] 60 FPS maintained with 10+ entities
- [ ] Combat feels responsive (<100ms visual feedback)
- [ ] Accessibility features work correctly

---

### Phase 5: Accessibility Features (Week 9-10) [Deferred if time-constrained]

**Goal**: Implement comprehensive accessibility features.

**Implementation Steps**:
1. Create `AccessibilitySettings.lua` (shared configuration):
   - Parry window slider (100-300ms, FR-042)
   - Game speed slider (50-100%, FR-XXX)
   - Assist mode toggle
2. Implement assist mode features:
   - Invincibility (no damage taken, FR-XXX)
   - Reduced damage (50%, 75%, 90%, FR-XXX)
   - Infinite stamina (FR-XXX)
   - Auto-dodge/assistive dodge (FR-XXX)
3. Simplified controls:
   - Single-button parry during block state
   - Single-button dodge (no directional + action, XAG 107)
4. Visual accessibility:
   - Colorblind modes
   - Symbol indicators alongside color
   - Audio + visual feedback for all events

**Success Criteria**:
- [ ] All accessibility settings configurable
- [ ] Assist mode allows players with disabilities to complete combat
- [ ] Simplified controls meet XAG 107 requirements

**Success Criteria**:
- [ ] All core combat features work correctly
- [ ] Client-server prediction handles network latency
- [ ] All FRs implemented successfully
- [ ] All success criteria met (SC-001 to SC-017)
- [ ] Performance targets achieved (60 FPS, 10+ entities)

---

## Development Environment Setup

### Roblox Studio Configuration

1. **Open Place Properties**:
   - Enable team create/test
   - Set team spawn locations
   - Enable team create/test

2. **Test Players**:
   - Create 2+ test players
   - Use different team colors

3. **Environment Setup**:
   - Add weapons to StarterPlayerScripts
   - Add enemy NPCs for testing

### Development Best Practices

1. **Iterative Development**:
   - Implement one user story at a time
   - Test thoroughly before moving to next
   - Start with P1 (basic attacks) before adding complexity

2. **Server-Authoritative Approach**:
   - Never trust client-side data for validation
   - Always validate server-side
   - Use timestamps for lag compensation

3. **Test-Driven Development**:
   - Write tests before implementation
   - Use TestService for server logic validation
   - Manual playtesting for client-side feel

4. **Performance Monitoring**:
   - Monitor frame rate (debug counter)
   - Track network latency
   - Profile for hot-spots

5. **Code Quality**:
   - Use Luau type annotations for clarity
   - Document state machine transitions clearly
   - Add comments explaining timing windows and balance decisions

---

## Troubleshooting

### Common Issues & Solutions

**Issue**: Hit detection too lenient/exploitable
- **Solution**: Use server-side validation, hit-once flags, strict distance checks

**Issue**: Combat feels unresponsive
- **Solution**: Client-side prediction for immediate visual feedback, server validation for accuracy

**Issue**: State machine deadlocks (player stuck)
- **Solution**: Clear all states on death, unequip, and forced transitions

**Issue**: Multi-hit exploits
- **Solution**: Hit-once flag per attack, deactivate hitbox on state exit

**Issue**: Performance drops with 10+ entities
- **Solution**: Optimize hit detection (raycast vs shapecast), batch updates, spatial partitioning

**Issue**: Combo chains not working
- **Solution**: Check combo window timing, verify animation event binding, debug timer

**Issue**: Weapon durability degrades too fast
- **Solution**: Adjust degradation rates in WeaponProfiles, consider weapon type scaling

---

## Deployment

### Testing Checklist

Before releasing:

- [ ] All unit tests pass
- [ ] All integration tests pass
- [ ] Manual playtesting complete
- [ ] Performance targets met (60 FPS)
- [ ] Network latency handled correctly
- [ ] Accessibility features tested

### Release Process

1. **Git Commit**: Commit all changes with clear message
2. **Tag Release**: Create release tag (e.g., v0.1.0)
3. **Deploy to Roblox**: Update place files
4. **Monitor**: Watch for issues in first 24 hours

---

## Additional Resources

### Documentation References
- [Feature Specification](./spec.md) - Complete spec with 33 FRs and 17 SCs
- [Research Findings](./research.md) - Best practices and benchmarks
- [Data Model](./data-model.md) - Entity definitions and relationships
- [Contracts](./contracts/) - API contracts for all services

### Roblox Documentation
- [Roblox Creator Hub](https://create.roblox.com/docs)
- [Animation System](https://create.roblox.com/docs/reference/engine/classes/Humanoid)
- [ReplicatedStorage](https://create.roblox.com/docs/reference/engine/classes/ReplicatedStorage)

### External Resources
- [Rojo Documentation](https://rojo.space/docs)
- [Luau Documentation](https://create.roblox.com/docs/reference/luau)

---

**Next Steps**:
1. Complete Phase 1: Infrastructure
2. Complete Phase 2: Server-Side Services
3. Complete Phase 3: Client-Side Controllers
4. Complete Phase 4: Testing
5. Complete Phase 5: Accessibility (optional)
6. Generate tasks using `/speckit.tasks`

**Need Help?**
- Check [research.md](./research.md) for best practices
- Review [data-model.md](./data-model.md) for entity definitions
- Reference [contracts/](./contracts/) for API signatures
