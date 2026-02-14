# Duck NPC System — Implementation Plan

## Architecture Overview

The NPC system uses a **controller-driven** pattern: a `duck_npc_controller` device
orchestrates NPC navigation, while the ducks themselves detect NPC proximity organically
(same as players) via a shared `npc_registry`.

```
duck_npc_controller (creative_device)
    │
    ├── Spawns NPCs via npc_spawner_device
    ├── Registers NPC agents in shared npc_registry
    ├── Drives NPC navigation: seek duck → donate duck → repeat
    │
    ▼
npc_registry (shared reference class)
    │
    ├── var NpcAgents : []agent
    ├── Written by: controller (on spawn/eliminate)
    ├── Read by: every duck in PollPlayerProximity
    │
    ▼
duck (existing class — modified)
    │
    ├── PollPlayerProximity now checks BOTH:
    │   1. Playspace.GetPlayers() — human players
    │   2. NpcRegistry.NpcAgents — NPC fort_characters
    ├── When NPC walks close enough → ProximityDetected.Signal(NpcAgent)
    ├── Duck claims itself, follows NPC via FollowPlayer() (same as player)
    ├── NPC enters donation volume → AgentEntersEvent fires → duck donates
    │
    ▼
duck_npc_behavior (npc_behavior — minimal)
    │
    └── Just keeps the NPC alive (awaits EliminatedEvent)
        All navigation is driven externally by the controller
```

## Flow: NPC Seek-Donate Loop

1. **Controller spawns NPC** via `npc_spawner_device`
2. **NPC agent registered** in `npc_registry.NpcAgents`
3. **SEEK**: Controller finds nearest unclaimed duck from `duck_spawner.UnclaimedDucks`
4. **NAVIGATE**: Controller drives NPC via `navigatable.NavigateTo()` toward duck position
5. **CLAIM**: Duck's `PollPlayerProximity` detects NPC proximity → duck claims itself
6. **FOLLOW**: Duck enters Following state, follows NPC using existing `FollowPlayer()` logic
7. **DONATE**: Controller navigates NPC to `DonationWaypoint` (inside donation volume)
8. **VOLUME TRIGGER**: NPC enters volume → `AgentEntersEvent` fires → duck's `OnVolumeEntered` matches → `DonationTriggered` signals
9. **DONATION**: Duck flies to GrowDuck, disposes itself
10. **LOOP**: Controller goes back to step 3

## Files Created

| File | Type | Purpose |
|------|------|---------|
| `NPCs/npc_registry.verse` | class | Shared mutable `[]agent` list |
| `NPCs/duck_npc_behavior.verse` | npc_behavior | Minimal — keeps NPC alive |
| `NPCs/duck_npc_controller.verse` | creative_device | NPC brain — seek/donate loop |

## Files Modified

| File | Change |
|------|--------|
| `duck.verse` | Added `NpcRegistry : ?npc_registry` to `duck_init`; `PollPlayerProximity` now checks NPC agents |
| `duck_spawner.verse` | Added `NpcRegistry : npc_registry` field; passes it to each `duck_init` via `option{Self.NpcRegistry}` |

## EDITOR SETUP (Required)

These steps MUST be done in the UEFN editor before the NPC will work:

### 1. Create NPC Character Definition
- Content Browser → Right-click → Create NPC Character Definition
- **NPC Type**: Custom
- **Appearance**: Pick any Fortnite skin (or import custom mesh)
- **Behavior Mode**: Verse Behavior
- **Behavior Script**: Select `duck_npc_behavior` (will appear after Verse build)

### 2. Place NPC Spawner Device
- Place an `npc_spawner_device` in your level
- In Details panel, assign your NPC Character Definition to it
- Configure spawn count, respawn settings as desired

### 3. Place Duck NPC Controller Device
- Place a `duck_npc_controller` device in your level
- In Details panel, assign:
  - **NpcSpawner**: Your npc_spawner_device from step 2
  - **DuckSpawnerRef**: Your existing duck_spawner device
  - **DonationWaypoint**: A creative_object placed INSIDE your donation volume
- Optionally tune:
  - **ClaimWaitTime** (default 1.5s) — pause at duck for claim to register
  - **DonateWaitTime** (default 2.0s) — pause at donation zone
  - **NavTimeout** (default 30.0s) — max navigation time before giving up

### 4. Ensure Navmesh Coverage
- NPCs pathfind on the navigation mesh (auto-generated from geometry)
- Make sure there's a walkable path from the NPC spawn point to:
  - Duck spawn areas (ground level below where ducks land)
  - The donation volume / DonationWaypoint
- If ducks land on water/platforms with no ground access, NPCs can't reach them

### 5. Build Verse (Ctrl+Shift+B)
- Build to compile all new .verse files
- Fix any compile errors before playtesting

## Known Limitations & Things to Watch

| Issue | Detail | Workaround |
|-------|--------|------------|
| **No NPC pickup animation** | NPC just stands near duck, duck claims via proximity | Could add custom animation via `play_animation_controller` later |
| **Volume detection for NPCs** | `volume_device.AgentEntersEvent` may or may not fire for NPC agents | If it doesn't, controller can signal donation directly when NPC reaches waypoint |
| **Duck follow Z offset** | Duck follows at `PlayerPos.Z - 20.0` which may clip underground for ground-walking NPCs | Adjust offset in `FollowPlayer()` if needed |
| **Claim radius** | Duck ClaimRadius must be >= NPC NavigateTo ReachRadius for claim to trigger | Currently ClaimRadius=100, ReachRadius=20 — should be fine |
| **Navmesh gaps** | NPC can only pathfind where navmesh exists | Ensure level geometry generates proper navmesh |
| **npc_spawner_device API** | If `SpawnedEvent` / `Spawn()` / `Enable()` don't exist on this type, swap to `guard_spawner_device` | guard_spawner has guaranteed API but adds combat AI |
| **NPC doesn't jump** | `JumpedEvent` subscription in FollowPlayer never fires for NPC | Harmless — subscription just sits idle |
| **set in callback** | `OnNpcSpawned` uses `set` on another object's field — should work within same module | If compile error, move set into the spawned async task |

## Future Enhancements

- **Multiple ducks per trip**: NPC collects N ducks before donating (configurable)
- **Decision logic**: Random chance to seek another duck vs donate immediately
- **Multiple NPCs**: Controller supports multiple NPCs via SpawnedEvent subscription
- **NPC appearance**: Custom mesh/skin via NPC Character Definition
- **State machine**: Add patrol/idle states for when no ducks are available
- **Focus interface**: Make NPC look at ducks while seeking (`GetFocusInterface[]`)
- **Leashing**: Confine NPC to certain areas with `fort_leashable` (guard type only)
