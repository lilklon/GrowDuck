# /Fortnite.com/Input - Input Module

**Import:** `using { /Fortnite.com/Input/Character }`

## Sub-module: Character

Defines input mappings for character controls.

### Data Members (Input Mappings)

| Mapping | Description |
|---------|-------------|
| `RangedWeaponMapping` | Ranged weapon input mapping |
| `Reload` | Reload action |
| `WeaponPrimary` | Primary weapon fire |
| `WeaponSecondary` | Secondary weapon fire/ADS |
| `TraversalMapping` | Traversal input mapping |
| `Crouch` | Crouch action |
| `Sprint` | Sprint action |
| `Jump` | Jump action |

### Usage Example
```verse
using { /Fortnite.com/Input/Character }
using { /UnrealEngine.com/ControlInput }

# Get jump input events for a player
if (PlayerInput := GetPlayerInput[SomePlayer]):
    JumpEvents := GetInputEvents(PlayerInput, Jump)
    JumpEvents.ActivationTriggeredEvent.Subscribe(OnJump)
```
