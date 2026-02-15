# UEFN Verse API Reference - Local Documentation

Scraped from: https://dev.epicgames.com/documentation/en-us/fortnite/verse-api

## File Index

### Verse.org Modules
| File | Module Path | Description |
|------|-------------|-------------|
| `api-verse-core.md` | `/Verse.org/Verse` | Core types, math, arrays, events, operators |
| `api-verse-simulation.md` | `/Verse.org/Simulation` | agent, player, team, session, Sleep, Tags |
| `api-verse-concurrency.md` | `/Verse.org/Concurrency` | task, awaitable |
| `api-verse-colors.md` | `/Verse.org/Colors` | color, color_alpha, NamedColors |
| `api-verse-spatialmath.md` | `/Verse.org/SpatialMath` | vector3, rotation, transform (right-handed) |
| `api-verse-random.md` | `/Verse.org/Random` | GetRandomInt, GetRandomFloat, Shuffle |
| `api-verse-assets.md` | `/Verse.org/Assets` | mesh, material, texture, sound_wave, etc. |
| `api-verse-presentation.md` | `/Verse.org/Presentation` | has_description interface |
| `api-verse-scenegraph.md` | `/Verse.org/SceneGraph` | entity, component, lights, collision, mesh |

### Fortnite.com Modules
| File | Module Path | Description |
|------|-------------|-------------|
| `api-fortnite-devices.md` | `/Fortnite.com/Devices` | 200+ creative devices (trigger, timer, spawner, etc.) |
| `api-fortnite-characters.md` | `/Fortnite.com/Characters` | fort_character interface |
| `api-fortnite-game.md` | `/Fortnite.com/Game` | healthful, damageable, healable, shieldable, positional |
| `api-fortnite-teams.md` | `/Fortnite.com/Teams` | fort_team_collection, team_attitude |
| `api-fortnite-playspaces.md` | `/Fortnite.com/Playspaces` | fort_playspace interface |
| `api-fortnite-ui.md` | `/Fortnite.com/UI` | HUD identifiers, buttons, fort_hud_controller |
| `api-fortnite-ai.md` | `/Fortnite.com/AI` | npc_behavior, guard components, navigation |
| `api-fortnite-vehicles.md` | `/Fortnite.com/Vehicles` | fort_vehicle interface |
| `api-fortnite-animation.md` | `/Fortnite.com/Animation` | PlayAnimation sub-module |
| `api-fortnite-input.md` | `/Fortnite.com/Input` | Character input mappings (Jump, Sprint, etc.) |
| `api-fortnite-fortplayerutilities.md` | `/Fortnite.com/FortPlayerUtilities` | Spectator, respawn, lobby functions |
| `api-fortnite-itemization.md` | `/Fortnite.com/Itemization` | Fortnite inventory components |
| `api-fortnite-marketplace.md` | `/Fortnite.com/Marketplace` | Commerce, entitlements, V-Bucks |

### UnrealEngine.com Modules
| File | Module Path | Description |
|------|-------------|-------------|
| `api-unreal-temporary.md` | `/UnrealEngine.com/Temporary` | SortBy function, sub-module index |
| `api-unreal-temporary-spatialmath.md` | `/UnrealEngine.com/Temporary/SpatialMath` | vector2/3, rotation, transform (left-handed) |
| `api-unreal-temporary-diagnostics.md` | `/UnrealEngine.com/Temporary/Diagnostics` | log, log_channel, debug_draw |
| `api-unreal-temporary-ui.md` | `/UnrealEngine.com/Temporary/UI` | widget, canvas, overlay, stack_box, button |
| `api-unreal-temporary-curves.md` | `/UnrealEngine.com/Temporary/Curves` | editable_curve |
| `api-unreal-json.md` | `/UnrealEngine.com/JSON` | JSON Parse function |
| `api-unreal-controlinput.md` | `/UnrealEngine.com/ControlInput` | input_events, player_input |
| `api-unreal-basicshapes.md` | `/UnrealEngine.com/BasicShapes` | cube, sphere, plane, cone, cylinder |
| `api-unreal-assets.md` | `/UnrealEngine.com/Assets` | SpawnParticleSystem |
| `api-unreal-webapi.md` | `/UnrealEngine.com/WebAPI` | HTTP client, client_id, MakeClient |
| `api-unreal-itemization.md` | `/UnrealEngine.com/Itemization` | inventory_component, item_component |

## Common Import Patterns

```verse
# Most common imports for a creative device:
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { /Fortnite.com/Playspaces }
using { /Fortnite.com/Teams }
using { /Fortnite.com/UI }
using { /Verse.org/Verse }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
```

### UEFN-Specific Reference
| File | Description |
|------|-------------|
| `verse-lang-specifiers-attributes.md` | All effect/access/class specifiers and @editable attributes |
| `verse-lang-version-updates.md` | Verse V0→V1 migration guide (Nov 2024+) |
| `verse-lang-profile.md` | Performance profiling with `profile:` expression |
| `verse-lang-index.md` | Language reference navigation index |
| `symbol-index.md` | Alphabetical symbol → module reverse lookup |
| `type-hierarchy.md` | Interface implementations and inheritance chains |

### Patterns (Complete Working Examples)
See **[../patterns/README.md](../patterns/README.md)** for copy-paste-ready code examples.

## Notes

- Source: Epic Games UEFN documentation (Build ++Fortnite+Release-39.30-CL-50322001)
- `/Verse.org/SpatialMath` uses right-handed coordinate conventions
- `/UnrealEngine.com/Temporary/SpatialMath` uses left-handed (Unreal Engine) conventions
- Most UEFN projects use the UnrealEngine.com SpatialMath module
- Empty modules (Native, UnrealEngine.com/SceneGraph) are omitted
- For Verse language concepts, see `../docs/` (the Verse Book from verselang/book)
