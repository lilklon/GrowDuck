# /UnrealEngine.com/ControlInput - Control Input Module

**Import:** `using { /UnrealEngine.com/ControlInput }`

## Classes

### `input_events(t)`
A container for user input events that can be subscribed to.

**Retrieval:** Use `GetPlayerInput` and `GetInputEvents` functions.

#### Low-level Events
| Event | Description |
|-------|-------------|
| `DetectionBeginEvent` | Input detection started |
| `DetectionOngoingEvent` | Input held/ongoing |
| `DetectionEndEvent` | Input detection ended |

#### High-level Events
| Event | Description |
|-------|-------------|
| `ActivationTriggeredEvent` | Input activation triggered |
| `ActivationCanceledEvent` | Input activation canceled |

**Event Flow:**
```
DetectionBeginEvent -> DetectionOngoingEvent -> ActivationTriggeredEvent -> DetectionEndEvent
                              |
                    ActivationCanceledEvent
```

### `player_input`
The primary manager class for input-related settings and player functions.

---

## Functions

### `GetPlayerInput(Player:player)<decides>:player_input`
Accesses input-related data and settings for a player.

### `GetInputEvents(PlayerInput:player_input, InputAction:input_action(t)):input_events(t)`
Retrieves the event container for a specific input action.
