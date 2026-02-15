# /Verse.org/Simulation - Simulation Types

**Import:** `using { /Verse.org/Simulation }`

## Classes and Structs

### `session`
Type for which there is a single instance per round. Use `GetSession` to get the current round's `session` instance. May be used with `weak_map` to implement global variables.

**Note:** This behavior may change in future releases to support a single instance per game.

### `team`
Represents a team entity within the simulation.

### `agent`
Represents an agent entity within the simulation.

### `player`
Represents a player entity within the simulation.

---

## Functions

### `GetSession():session`
Returns the session corresponding to the current round. The result can be used with `weak_map` to implement global variables.

### `Sleep(Seconds:float)<suspends>:void`
Suspends execution for a specified duration:
- `Seconds = 0.0`: Waits until next tick/frame/update
- `Seconds = Inf`: Waits indefinitely; only resumes if canceled
- `Seconds < 0.0`: Completes immediately without yielding
- Other values: Waits the specified duration

### `GetSimulationElapsedTime():float`
Get the seconds that have elapsed since the world began simulating.

### `editable_slider`
Creates an editable slider parameter for configuration.

### `editable_number`
Creates an editable numeric parameter for configuration.

### `editable_vector_slider`
Creates an editable vector slider parameter for configuration.

### `editable_vector_number`
Creates an editable vector numeric parameter for configuration.

---

## Enumerations

### `session_environment`
Specifies what type of environment the current session is in.

---

## Sub-module: Tags

**Import:** `using { /Verse.org/Simulation/Tags }`

### `tag`
A representation of a single gameplay tag with a hierarchical naming structure (format: x.y) that is registered in the GameplayTagsManager.

### `tag_search_criteria`
Provides advanced tag search capabilities for querying and filtering gameplay tags.

### `tag_view` (interface)
A queryable collection interface for gameplay tags, enabling users to search and retrieve tags.

### `tag_search_sort_type` (enum)
Enumeration defining sort options for tag search results.
