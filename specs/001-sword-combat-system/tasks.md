# Tasks: Fast-Paced Sword Combat System

**Input**: Design documents from `/specs/001-sword-combat-system/`
**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: Test tasks are included as requested in the implementation plan (using TestService and manual playtesting).

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **Single project**: `src/`, `tests/` at repository root
- Paths shown below assume single project structure from plan.md

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [x] T001 Create project directory structure per implementation plan (src/client, src/server, src/shared, tests)
- [x] T002 Initialize Rojo configuration in default.project.json
- [x] T003 [P] Create shared type definitions in src/shared/CombatTypes.lua (CombatEntity, Weapon, AttackHit)
- [x] T004 [P] Create combat enums in src/shared/CombatEnums.lua (Stance, AttackType, WeaponType, StatusEffectType)
- [x] T005 [P] Create shared configuration in src/shared/Configuration.lua (Balance constants, accessibility settings)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [x] T006 Setup ReplicatedStorage value structure in src/server/Shared/ReplicatedStorage/ (PlayerStats, WeaponInventory, CombatConfiguration)
- [x] T007 Implement base StateMachine skeleton in src/server/Modules/StateMachine.lua
- [x] T008 Implement basic CombatService skeleton in src/server/Services/CombatService.lua
- [x] T009 Implement basic StaminaService skeleton in src/server/Services/StaminaService.lua
- [x] T010 [P] Setup TestService framework and basic unit test structure in tests/unit/

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Basic Sword Combat (Priority: P1) 🎯 MVP

**Goal**: Players can perform light and heavy attacks that deal damage to enemies within range.

**Independent Test**: Spawn a player with a sword and an enemy; verify attacks hit and deal damage correctly.

### Tests for User Story 1
- [ ] T011 [P] [US1] Unit test for hit distance validation in tests/unit/CombatService.test.lua
- [ ] T012 [P] [US1] Unit test for base damage calculation in tests/unit/CombatService.test.lua

### Implementation for User Story 1
- [x] T013 [P] [US1] Define light and heavy attack profiles in src/server/Modules/WeaponProfiles.lua
- [x] T014 [US1] Implement server-side hit validation (distance, timing, team) in CombatService.ValidateHit (src/server/Services/CombatService.lua)
- [x] T015 [US1] Implement damage application logic and health updates in src/server/Services/CombatService.lua
- [x] T016 [US1] Implement attack state transitions (Windup, Active, Recovery) in src/server/Modules/StateMachine.lua
- [x] T017 [US1] Create CombatController for input handling and state change requests in src/client/Controllers/CombatController.lua
- [x] T018 [US1] Implement AnimationController to load and play attack animations in src/client/Controllers/AnimationController.lua
- [x] T019 [US1] Setup RemoteEvents for AttackHit and DamageApplied in ReplicatedStorage

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - Defensive Mechanics (Priority: P2)

**Goal**: Players can block, parry, and dodge incoming attacks with timing-based rewards.

**Independent Test**: Verify blocking reduces damage, parrying stuns enemy, and dodging grants invulnerability.

### Tests for User Story 2
- [ ] T020 [P] [US2] Unit test for parry window timing in tests/unit/CombatService.test.lua
- [ ] T021 [P] [US2] Unit test for dodge invulnerability frames in tests/unit/CombatService.test.lua

### Implementation for User Story 2
- [ ] T022 [US2] Implement Blocking and Parried state logic in src/server/Modules/StateMachine.lua
- [ ] T023 [US2] Implement Dodging state with invulnerability frames in src/server/Modules/StateMachine.lua
- [ ] T024 [US2] Add stamina consumption logic for defensive actions in src/server/Services/StaminaService.lua
- [ ] T025 [US2] Implement block input handling (hold) in src/client/Controllers/CombatController.lua
- [ ] T026 [US2] Implement dodge input handling (directional) in src/client/Controllers/CombatController.lua
- [ ] T027 [US2] Add visual/audio feedback for successful block and parry in src/client/Controllers/CombatController.lua

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - Combo System (Priority: P3)

**Goal**: Players can chain multiple attacks together into combos that deal increased damage.

**Independent Test**: Execute 3-hit combo and verify damage multiplier and finisher effect apply.

### Implementation for User Story 3
- [ ] T028 [US3] Implement combo chain tracking and timing window in src/server/Modules/StateMachine.lua
- [ ] T029 [US3] Add combo damage multiplier logic (1.2x, 1.5x) in src/server/Services/CombatService.lua
- [ ] T030 [US3] Implement finisher effect (FR-034) with unique animation and damage in src/server/Services/CombatService.lua
- [ ] T031 [US3] Add combo reset conditions (miss, timeout, damage) in src/server/Modules/StateMachine.lua
- [ ] T032 [US3] Update UIController to show combo counter in src/client/Controllers/UIController.lua

**Checkpoint**: All combat mechanics (Attack, Defense, Combo) should now be independently functional

---

## Phase 6: User Story 4 - Weapon Management (Priority: P4)

**Goal**: Players manage weapon durability and variety through repairs and replacements.

**Independent Test**: Use weapon until broken (durability 0), then repair or replace it; verify durability changes.

### Implementation for User Story 4
- [ ] T033 [US4] Implement WeaponService for durability management and repair logic in src/server/Services/WeaponService.lua
- [ ] T034 [US4] Add durability degradation logic on attack/block actions in src/server/Services/WeaponService.lua
- [ ] T035 [US4] Implement weapon broken state (FR-031) and feedback (FR-037) in src/server/Services/WeaponService.lua
- [ ] T036 [US4] Create RepairWeapon and ReplaceWeapon RemoteEvents in ReplicatedStorage
- [ ] T037 [US4] Implement weapon acquisition and replacement flow in src/server/Services/WeaponService.lua
- [ ] T038 [US4] Create durability display UI in src/client/UI/CombatHUD.lua

---

## Phase 7: Accessibility & Polish

**Purpose**: Improvements that affect multiple user stories and system inclusivity

- [ ] T039 [P] Implement Assist Mode (invincibility, reduced damage, infinite stamina) in src/shared/Configuration.lua
- [ ] T040 [P] Implement Game Speed adjustment logic (50-100%) in src/client/Controllers/CombatController.lua
- [ ] T041 [P] Implement full input remapping support (XAG 107) in src/client/Services/InputManager.lua
- [ ] T042 [P] Implement stamina bar UI (FR-036) with low stamina warning in src/client/UI/StaminaBar.lua
- [ ] T043 Add character death/respawn state cleanup (FR-039) in src/server/Modules/StateMachine.lua
- [ ] T044 Implement tool unequip handling to cancel hitboxes (FR-038) in src/server/Modules/StateMachine.lua
- [ ] T045 Final performance optimization for 10+ entities support (SC-008)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Phase 1 completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Phase 2 completion
  - US1 (P1) → US2 (P2) → US3 (P3) → US4 (P4)
- **Accessibility & Polish (Final Phase)**: Depends on all user stories being complete

### Parallel Opportunities

- Phase 1 tasks T003, T004, T005 can run in parallel
- Phase 2 task T010 can run in parallel with T007-T009
- Once Phase 2 completes, different user stories can technically start in parallel, but priority order P1 → P4 is recommended for the core combat loop.
- All tasks marked [P] can run in parallel within their phase.

---

## Implementation Strategy

### MVP First (User Story 1 Only)
1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test basic combat (Attack → Hit → Damage)

### Incremental Delivery
1. Foundation Ready
2. US1: Basic Combat (MVP!)
3. US2: Defense (Blocking/Dodge)
4. US3: Combos (Aggression rewards)
5. US4: Weapon Management (Progression/Maintenance)
6. Accessibility & Polish (Inclusivity & Polish)

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Verify tests fail before implementing
- Commit after each task or logical group
- Stop at each checkpoint to validate story independently
