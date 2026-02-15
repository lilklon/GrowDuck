# Verse & UEFN Documentation Reference

> Local reference documentation for AI agents working with Verse and UEFN (Unreal Editor for Fortnite).

## How to Use This (AI Agent Guide)

**Start with the right source for your question:**

| Question Type | Go To | Why |
|--------------|-------|-----|
| "How does failure/concurrency/types work in Verse?" | `docs/` (Verse Book) | Deep explanations with examples, 24K+ lines |
| "What methods does `fort_character` have?" | `api/` | API signatures, method tables, event types |
| "What import do I need for `vector3`?" | `api/README.md` | Module paths and common import patterns |
| "What does `<decides><transacts>` mean?" | `docs/13_effects.md` then `api/verse-lang-specifiers-attributes.md` | Book explains the concept, API doc lists all specifiers |
| "What's a `playspace`?" | `glossary/verse-glossary.md` | Terminology definitions A-Z |
| "How do I do procedural generation in Verse?" | `patterns/procedural-generation-guide.md` | Algorithm comparison, UEFN constraints, working code |

## Directory Structure

```
.verse-docs/
  docs/              # FOUNDATION - Verse language book (from github.com/verselang/book)
    00_overview.md   #   Language philosophy and features
    01_expressions.md#   Everything-is-an-expression paradigm
    02_primitives.md #   int, float, rational, logic, string, void, any
    03_containers.md #   option, tuples, arrays, maps, weak_map
    04_operators.md  #   Arithmetic, comparison, logical, precedence
    05_mutability.md #   var, set, mutable references
    06_functions.md  #   Functions, open/closed world, parameters
    07_control.md    #   if/else, for, loop, block, defer
    08_failure.md    #   Failable expressions, speculative execution
    09_structs_enums.md # Value types, enums
    10_classes_interfaces.md # Classes, interfaces, inheritance
    11_types.md      #   Type system, subtyping, type functions
    12_access.md     #   public, private, protected, internal
    13_effects.md    #   decides, transacts, converges, computes, varies
    14_concurrency.md#   sync, race, rush, branch, spawn, async
    16_modules.md    #   Modules, paths, using statements
    17_persistable.md#   Persistable types for save/load
  api/               # UEFN-SPECIFIC - API module references
    README.md        #   API module index with import patterns
    api-*.md         #   API module docs (Fortnite, Verse.org, UnrealEngine)
    symbol-index.md  #   Alphabetical symbol → module reverse lookup
    type-hierarchy.md#   Interface implementations and inheritance chains
    verse-lang-specifiers-attributes.md  # UEFN specifiers and @editable
    verse-lang-version-updates.md        # V0→V1 migration guide
    verse-lang-profile.md               # Performance profiling
  glossary/          # TERMINOLOGY
    INDEX.md         #   Glossary index
    verse-glossary.md     # Verse terminology A-Z (38KB)
    fortnite-glossary.md  # Fortnite/UEFN terminology (partial)
  patterns/          # WORKING CODE EXAMPLES
    README.md        #   Pattern index
    custom-hud.verse #   HUD with canvas, text_block, per-player tracking
    event-handling.verse  # Subscribe/Await device events, eliminations
    concurrency-patterns.verse # race, sync, branch, spawn, Sleep loops
    player-management.verse    # Player iteration, teleport, health, stasis
    interactive-ui.verse       # Buttons, sliders, OnClick, cursor mode
    procedural-generation.verse      # Grid rooms, Shape Grammar, WFC -- complete code
    procedural-generation-guide.md   # Quick ref: SpawnProp API, constraints, perf rules
```

## docs/ vs api/ for Language Topics

Both `docs/` and `api/` cover Verse language features, but they serve different purposes:

| Aspect | `docs/` (Verse Book) | `api/verse-lang-*.md` |
|--------|---------------------|----------------------|
| **Depth** | Deep (24,878 lines total) | Concise summaries (~4,500 lines) |
| **Examples** | Extensive with explanations | Minimal code snippets |
| **Best for** | Understanding concepts | Quick lookup of syntax/rules |
| **Source** | [verselang/book](https://github.com/verselang/book) | Epic Games UEFN docs |
| **UEFN-specific** | No (pure Verse language) | Yes (UEFN subset notes) |

**Rule of thumb:** Use `docs/` to *learn* a concept, use `api/` to *look up* a specific syntax or signature.

## Quick Navigation

### For API Lookups (classes, methods, events)
Start with **[api/README.md](api/README.md)** - organized by module path

Key files:
| File | What's in it |
|------|-------------|
| `api/api-fortnite-devices.md` | 200+ creative devices (trigger, timer, spawner, HUD, etc.) |
| `api/api-fortnite-characters.md` | `fort_character` interface, events, methods |
| `api/api-fortnite-game.md` | `healthful`, `damageable`, `healable`, `shieldable`, `positional` |
| `api/api-fortnite-ui.md` | HUD controllers, buttons, UI identifiers |
| `api/api-fortnite-ai.md` | NPC behavior, guard components, navigation |
| `api/api-verse-core.md` | Core types, math, arrays, events, operators |
| `api/api-unreal-temporary-spatialmath.md` | `vector2`, `vector3`, `rotation`, `transform` |
| `api/api-unreal-temporary-ui.md` | `widget`, `canvas`, `overlay`, `stack_box`, `button` |
| `api/api-unreal-temporary-diagnostics.md` | `log`, `log_channel`, `debug_draw` |

### For Language Deep-Dives
Start with **[docs/index.md](docs/index.md)** - the Verse Book

Most valuable for agents:
| File | What's in it |
|------|-------------|
| `docs/08_failure.md` | Failure system deep-dive (THE key Verse concept) |
| `docs/14_concurrency.md` | Concurrency deep-dive (sync, race, rush, branch, spawn) |
| `docs/13_effects.md` | Effect system (`<decides>`, `<transacts>`, `<suspends>`) |
| `docs/10_classes_interfaces.md` | OOP in Verse (classes, interfaces, inheritance) |
| `docs/03_containers.md` | option, arrays, maps, tuples, weak_map |
| `docs/06_functions.md` | Functions, open/closed world distinction |

### For "What Module Has X?" / "What Implements Y?"
- **[api/symbol-index.md](api/symbol-index.md)** - Find which `using` statement you need for any symbol
- **[api/type-hierarchy.md](api/type-hierarchy.md)** - See all methods available through interface chains

### For Working Code Examples
Start with **[patterns/README.md](patterns/README.md)** - copy-paste-ready Verse code

| File | What's in it |
|------|-------------|
| `patterns/custom-hud.verse` | Full HUD with canvas, text_block, per-player tracking |
| `patterns/event-handling.verse` | Subscribe/Await device events, eliminations |
| `patterns/concurrency-patterns.verse` | race, sync, branch, spawn, Sleep loops |
| `patterns/player-management.verse` | Player iteration, teleport, health, stasis |
| `patterns/interactive-ui.verse` | Buttons, sliders, OnClick, cursor mode |
| `patterns/procedural-generation.verse` | Grid rooms, Shape Grammar, WFC -- complete code |
| `patterns/procedural-generation-guide.md` | Quick ref: SpawnProp API, Perlin noise, constraints, perf rules |

### For Terminology & Definitions
Start with **[glossary/INDEX.md](glossary/INDEX.md)**

## Common Import Patterns

```verse
# Standard creative device imports:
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

## File Count & Coverage

- **docs/**: 17 files, ~23,700 lines - Verse language book (from verselang/book)
- **api/**: 39 files - UEFN API modules + symbol index + type hierarchy + UEFN-specific reference
- **glossary/**: 3 files - Verse glossary A-Z, Fortnite glossary (partial)
- **patterns/**: 8 files - Working Verse code examples + procedural generation reference
- **Total**: ~67 files, ~31,600 lines

## Known Gaps

- Fortnite glossary covers entries 0-C only (partial scrape due to page size)
- Some newer API additions may be missing from the scraped docs

## Sources

| Directory | Source | Date |
|-----------|--------|------|
| `docs/` | [github.com/verselang/book](https://github.com/verselang/book) | Commit 4624f91 |
| `api/` | [Epic Games UEFN Docs](https://dev.epicgames.com/documentation/en-us/fortnite/verse-api) | 2026-02-10 |
| `glossary/` | [Epic Games UEFN Docs](https://dev.epicgames.com/documentation/en-us/fortnite/verse-glossary) | 2026-02-10 |
