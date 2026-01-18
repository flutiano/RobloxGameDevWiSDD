<!--
Sync Impact Report:
- Version change: template → 1.0.0
- List of modified principles:
  - [PRINCIPLE_1_NAME] → I. Server-Authoritative First
  - [PRINCIPLE_2_NAME] → II. Client-Side Prediction
  - [PRINCIPLE_3_NAME] → III. Hierarchical State Machines
  - [PRINCIPLE_4_NAME] → IV. Data-Driven Flexibility
  - [PRINCIPLE_5_NAME] → V. Accessibility by Design
- Added sections:
  - VI. Performance over All
- Templates requiring updates:
  - ✅ updated: .specify/templates/plan-template.md (gates alignment)
  - ✅ updated: .specify/templates/spec-template.md (requirements alignment)
  - ✅ updated: .specify/templates/tasks-template.md (task categorization)
- Follow-up TODOs: None
-->

# RobloxGameDev Constitution

## Core Principles

### I. Server-Authoritative First
All game logic, damage calculations, and state changes MUST be validated server-side. The server is the single source of truth for all combat interactions to prevent exploits and ensure game integrity. Any client-side state change must be treated as a prediction until confirmed by the server.

### II. Client-Side Prediction
The client SHOULD predict local actions (animations, sound, visual effects) to provide instant feedback (<100ms visual latency). Hit detection should be predicted locally for responsiveness, with the server providing validation or corrections. Rollback mechanisms MUST be implemented to handle server rejections gracefully.

### III. Hierarchical State Machines
All combat interactions MUST be managed through clearly defined hierarchical state machines. This ensures predictable state transitions, prevents invalid action sequences (e.g., attacking during hit recovery), and simplifies debugging of complex combat flows.

### IV. Data-Driven Flexibility
Weapon properties, combat constants (timing windows, damage multipliers), and game balance parameters MUST be stored in data-driven profiles (ModuleScripts). Hard-coding balance values is forbidden to allow for rapid tuning and iteration without code changes.

### V. Accessibility by Design
The system MUST comply with Xbox Accessibility Guideline 107 (Input) and industry best practices. This includes full input remapping support, avoidance of complex simultaneous button presses, and the inclusion of "Assist Mode" features (invincibility, reduced damage, auto-dodge) to ensure inclusivity.

### VI. Performance over All
Combat systems MUST maintain a stable 60 FPS on target mid-range devices. Success criteria MUST include measurable performance targets (e.g., support for 10+ simultaneous entities, <10ms per-frame combat processing overhead). Optimization takes precedence over non-critical visual polish.

## Governance

### Amendment Procedure
Amendments to this constitution require documentation of the proposed change, rationale for the departure from existing principles, and a migration plan for affected systems. Major changes require team consensus and a major version bump.

### Versioning Policy
Semantic versioning is strictly enforced:
- **MAJOR**: Backward incompatible principle removals or redefinitions.
- **MINOR**: New principle added or materially expanded guidance.
- **PATCH**: Clarifications, wording fixes, or non-semantic refinements.

### Compliance Review
All implementation plans and pull requests MUST be reviewed against these core principles. Any violation of a "MUST" requirement without an approved complexity justification in the implementation plan is a blocker for merge.

**Version**: 1.0.0 | **Ratified**: 2026-01-18 | **Last Amended**: 2026-01-18
