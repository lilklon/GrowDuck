# /UnrealEngine.com/Temporary - Temporary Module

**Import:** `using { /UnrealEngine.com/Temporary }`

This module serves as a namespace for several important sub-modules.

## Sub-modules

| Sub-module | Import | Description |
|------------|--------|-------------|
| UI | `using { /UnrealEngine.com/Temporary/UI }` | Widget framework for custom player UIs |
| Diagnostics | `using { /UnrealEngine.com/Temporary/Diagnostics }` | Logging and debug draw |
| SpatialMath | `using { /UnrealEngine.com/Temporary/SpatialMath }` | Left-handed spatial math for Unreal |
| Curves | `using { /UnrealEngine.com/Temporary/Curves }` | Editable curves |

## Functions

### `SortBy(Array:[]t, Less:(t, t)<decides><transacts>:void):[]t`
Stably sort `Array` using `Less` where `Less` succeeding indicates `Left` should precede `Right`.
