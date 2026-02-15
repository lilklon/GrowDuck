# /Fortnite.com/AI - AI Module

**Import:** `using { /Fortnite.com/AI }`

## Classes and Structs

### `npc_behavior`
Inherit from this to create a custom NPC behavior. Can be defined for a character in a CharacterDefinition asset, or in an npc_spawner_device.

| Method | Description |
|--------|-------------|
| `OnBegin()<suspends>:void` | Called when the NPC is added to the simulation |
| `OnEnd():void` | Called when the NPC is removed from the simulation |
| `GetAgent():agent` | Returns the agent associated with this behavior |
| `GetEntity():entity` | Returns the entity associated with this behavior |

### `npc_actions_component`
Fortnite NPC AI actions management.

### `npc_awareness_component`
Fortnite NPC perception management.

### `npc_target_info`
Information about a perceived target.

### `guard_actions_component`
Fortnite Guards AI actions management.

### `guard_awareness_component`
Fortnite Guard perception management.

### `navigation_target`
Navigation target structure.

### `equipped_sidekick_component`
Component to manage functionality specifically for an agent's equipped Sidekick.

### `npc_sidekick_component`
Component to manage functionality specifically for an NPC Sidekick.

### `sidekick_component`
Component to manage functionality shared by all Sidekick types.

### `spark_mode_component`
Component to manage an entity that supports a Spark mode. Spark mode will transform the entity into a floating spark.

---

## Interfaces

### `focus_interface`
Interface for controlling NPC focus/look-at behavior.

### `fort_leashable`
Interface for leash behavior on characters.

### `navigatable`
Interface for navigation capabilities.

---

## Functions

| Function | Description |
|----------|-------------|
| `MakeNavigationTarget(Position:vector3):navigation_target` | Generate a navigation_target from a position |
| `MakeNavigationTarget(Position:vector3, ...):navigation_target` | Overload with additional parameters |
| `MakeNavigationTarget(Agent:agent):navigation_target` | Generate a navigation_target from an agent |

---

## Enumerations

| Enum | Description |
|------|-------------|
| `ai_action_error_type` | Result of a failed AI action |
| `navigation_result` | Result of a navigation request |
| `navigation_action_error_type` | Navigation action error type |
| `navigation_action_success_type` | Navigation action success type |
| `movement_type` | Movement type enumeration |
| `guard_alert_level` | The different alert levels of a Fortnite Guard |
| `sidekick_mood` | Sidekick mood that modifies animations |
| `sidekick_reaction` | Available reactions for Sidekicks |

---

## Sub-modules
- `movement_types` - Movement type definitions

---

## Extension Functions

| Function | Description |
|----------|-------------|
| `(InCharacter:fort_character).GetFocusInterface()<decides>:focus_interface` | Get focus interface from character |
| `(InCharacter:fort_character).GetFortLeashable()<decides>:fort_leashable` | Get leashable interface from character |
| `(InCharacter:fort_character).GetNavigatable()<decides>:navigatable` | Get navigatable interface from character |
| `(InAgent:agent).GetNPCBehavior()<decides>:npc_behavior` | Get NPC behavior from agent |
