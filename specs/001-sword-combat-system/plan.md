# Implementation Plan: Fast-Paced Sword Combat System

**Branch**: `001-sword-combat-system` | **Date**: 2026-01-18 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-sword-combat-system/spec.md`

## Summary

Implement a server-authoritative fast-paced sword combat system for Roblox with client-side prediction for responsiveness. System includes basic attacks, defensive mechanics (block, parry, dodge), combo system, weapon management (unique properties + durability), stamina system, and comprehensive accessibility features. Combat is designed for 1-on-1 to small group encounters with smooth performance at 60 FPS and network latency tolerance up to 150ms.

## Technical Context

**Language/Version**: Luau (Roblox's typed Lua)
**Primary Dependencies**:
- Roblox Services: Humanoid, UserInputService, ContextActionService, ReplicatedStorage, TweenService, AnimationController
- Network: Roblox replication system with client prediction
- UI: Roblox GUI library for HUD elements

**Storage**: ReplicatedStorage (server-side data persistence) + DataStoreService (player progress persistence)

**Testing**:
- TestService (Roblox's testing framework for server-side logic)
- Manual playtesting for client-side feel and responsiveness
- Network simulation for lag compensation validation

**Target Platform**: Roblox (Windows, macOS, iOS, Android, Xbox, PlayStation)

**Project Type**: Roblox Game (client-server replicated architecture)

**Performance Goals**:
- 60 FPS target on mid-range devices
- Input-to-visual feedback latency < 100ms (client-side)
- Server-authoritative hit registration < 250ms for players with < 150ms ping
- Support 10+ entities fighting simultaneously without frame rate drops
- Combat timing windows balanced for varied connection qualities

**Constraints**:
- Server-authoritative combat (security/anti-cheat)
- Client-side prediction for responsiveness
- Network latency handling (compensation for 50-150ms ping)
- Combat timing windows (parry: 200-250ms, combo: 3 seconds) must be balanced
- Accessibility: XAG 107 compliance (full input remapping, no simultaneous button presses)
- Weapon durability adds tension but not frustration

**Scale/Scope**:
- 1-on-1 to small group combat (2-6 entities)
- 3-5 weapon types with distinct stat profiles
- 33 functional requirements covering full combat loop
- 17 measurable success criteria

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

**Status**: ⚠️ CONSTITUTION IS A TEMPLATE - NO GATES DEFINED

**Constitution File**: [constitution.md](../../.specify/memory/constitution.md) is currently a template with no project-specific principles defined.

**Recommendation**: Before proceeding with implementation, define project constitution with core principles (e.g., "Server-Authoritative First", "Performance Over All", "Accessibility by Design").

**Phase 0 Research**: Proceeding to resolve technical unknowns and gather best practices.

---

## Project Structure

### Documentation (this feature)

```text
specs/001-sword-combat-system/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
│   ├── combat-service.lua
│   ├── stamina-service.lua
│   ├── weapon-service.lua
│   └── state-machine.lua
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)

```text
# Roblox Game Structure
src/
├── client/                 # Client-side scripts (LocalScript, StarterGui)
│   ├── Controllers/
│   │   ├── CombatController.lua       # Input handling, state management
│   │   ├── AnimationController.lua    # Animation playback and events
│   │   └── UIController.lua            # HUD, health bars, stamina display
│   ├── Services/
│   │   ├── PredictiveCombat.lua      # Client-side hit prediction
│   │   └── InputManager.lua           # Input binding and remapping
│   └── UI/
│       ├── CombatHUD.lua              # Main combat interface
│       └── StaminaBar.lua            # Stamina display
│
├── server/                 # Server-side scripts (Script, ModuleScript)
│   ├── Services/
│   │   ├── CombatService.lua         # Authoritative damage, hit validation
│   │   ├── StaminaService.lua         # Server-side stamina management
│   │   ├── WeaponService.lua         # Durability, repair, stat profiles
│   │   ├── ReplicationService.lua      # Network synchronization
│   │   └── ValidationService.lua     # Anti-cheat validation
│   ├── Modules/
│   │   ├── StateMachine.lua           # Combat state definitions
│   │   ├── HitDetection.lua           # Server-side hit validation
│   │   ├── WeaponProfiles.lua         # Data-driven weapon types
│   │   └── CombatConstants.lua        # Timing windows, damage multipliers
│   └── Shared/
│       ├── ReplicatedStorage/          # Server-authoritative data
│       │   ├── CombatState             # Current combat states (replicated)
│       │   └── WeaponData              # Weapon profiles (replicated)
│
├── shared/                 # Shared modules (ModuleScript - accessed by both client and server)
│   ├── CombatTypes.lua              # Shared type definitions
│   ├── CombatEnums.lua               # Combat state enums, action types
│   └── Configuration.lua             # Tuning parameters, accessibility settings
│
└── tests/
    ├── CombatService.test.lua          # Service unit tests
    ├── StaminaService.test.lua          # Stamina system tests
    ├── WeaponService.test.lua          # Weapon durability tests
    └── Integration/
        ├── CombatFlow.test.lua          # Full combat flow tests
        └── NetworkSimulation.test.lua   # Latency compensation tests

# Roblox-Specific Structure (ReplicatedStorage)
ReplicatedStorage/                   # Server-authoritative storage
├── Values/
│   ├── PlayerStats                  # Health, stamina, etc. (replicated per player)
│   ├── WeaponInventory             # Player's weapons (replicated per player)
│   └── CombatConfiguration          # Combat settings, accessibility options (replicated)
└── Tables/
    ├── WeaponTypes                  # Static weapon stat profiles
    └── CombatSettings               # Game balance tuning
```

**Structure Decision**: Client-server replicated architecture with shared modules for type safety and configuration. This matches Roblox best practices for multiplayer games where:
- **Client/**: Handles input, animations, UI, and local prediction
- **Server/**: Authoritative game logic, damage calculation, state validation
- **Shared/**: Common types, enums, configuration accessible by both
- **ReplicatedStorage/**: Server-authoritative game state synchronized to all clients

---

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|-------------|-------------------------------------|
| [None - Constitution is template] | N/A | N/A |

---

## Phase 0: Research ✅ COMPLETE

**Status**: COMPLETED

**Deliverables**:
- ✅ [research.md](./research.md) - Comprehensive research covering:
  - Roblox combat implementations (hit detection patterns, state machines)
  - Performance benchmarks (60 FPS target, 150ms network latency handling)
  - Accessibility standards (XAG 107 compliance, assist modes)
  - Best practices (client-server architecture, lag compensation)
  - Spec analysis (28 issues identified: 4 typos, 1 biologically impossible SC, 3 accessibility violations, 5 missing SCs, 10 missing FRs)

**Key Decisions**:
- Hit Detection: Raycasting with hit-once flag (precision + exploit prevention)
- Networking: Server-authoritative with client-side prediction (security + responsiveness)
- State Machine: Hierarchical state machine with event-driven transitions
- Accessibility: XAG 107 compliance with configurable parry windows (100-300ms) and assist mode

---

## Phase 1: Design & Contracts ✅ COMPLETE

**Status**: COMPLETED

**Deliverables**:
- ✅ [data-model.md](./data-model.md) - Complete data model with:
  - 4 core entities (CombatEntity, CombatState, Weapon, AttackHit)
  - Entity attributes, relationships, validation rules
  - Roblox implementation examples for all entities
  - Storage strategy (ReplicatedStorage + client cache)
  - Indexing and querying patterns
  - Validation rules for all entities

- ✅ [contracts/](./contracts/) - 4 API contracts:
  - [combat-service.lua](./contracts/combat-service.lua) - Hit validation, damage calculation
  - [stamina-service.lua](./contracts/stamina-service.lua) - Stamina management, regeneration
  - [weapon-service.lua](./contracts/weapon-service.lua) - Durability, repair, stat profiles
  - [state-machine.lua](./contracts/state-machine.lua) - State transitions, cleanup, accessibility

- ✅ [quickstart.md](./quickstart.md) - Developer quick-start guide:
  - Prerequisites and tools
  - Project setup instructions
  - 6-phase development workflow
  - Testing strategies
  - Troubleshooting guide
  - Deployment checklist

**Key Design Decisions**:
- **Roblox Architecture**: Client-server replicated with shared modules
  - **State Machine**: Hierarchical states with event-driven transitions (animation events trigger state changes)
  - **Hit Validation**: Server-side with client timestamps for lag compensation
  - **Accessibility**: Full support per XAG 107 (assist mode, configurable timing, full remapping)
  - **Weapon System**: Data-driven profiles (Rapier, Broadsword, Greatsword) with distinct stats

---

## Phase 2: Generate Tasks

**Status**: NOT STARTED - Requires `/speckit.tasks` command

**Next Step**: Run `/speckit.tasks` to generate actionable tasks from completed design

---

