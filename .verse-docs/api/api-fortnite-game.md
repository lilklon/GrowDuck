# /Fortnite.com/Game - Game Module

**Import:** `using { /Fortnite.com/Game }`

## Structs

### `elimination_result`
Result data for `fort_character` elimination events.

| Member | Type | Description |
|--------|------|-------------|
| `EliminatedCharacter` | `fort_character` | The fort_character eliminated from the match |
| `EliminatingCharacter` | `?fort_character` | The fort_character responsible (optional -- false when environmental) |

### `damage_args`
Parameters for common damage functions on Fortnite objects.

### `damage_result`
Results for damage events on Fortnite objects.

### `healing_args`
Parameters for common healing functions on Fortnite objects.

### `healing_result`
Results for healing events on Fortnite objects.

---

## Interfaces

### `positional`
Implemented by objects to allow reading position information.

| Method | Description |
|--------|-------------|
| `GetTransform():transform` | Returns the transform of the object |

### `healthful`
Implemented by Fortnite objects that have health state and can be eliminated.

| Method | Description |
|--------|-------------|
| `GetHealth():float` | Returns health (between 0.0 and GetMaxHealth) |
| `SetHealth(Health:float):void` | Sets health (clamped 1.0 to GetMaxHealth; cannot set to 0.0 directly -- use Damage instead) |
| `GetMaxHealth():float` | Returns max health (1.0 to Inf) |
| `SetMaxHealth(MaxHealth:float):void` | Sets max health (clamped 1.0 to Inf; current health scales proportionally) |

### `shieldable`
Implemented by Fortnite objects that have shields. A shield takes incoming damage while leaving health unchanged.

| Method | Description |
|--------|-------------|
| `GetShield():float` | Returns shield (0.0 to MaxShield) |
| `SetShield(Shield:float):void` | Sets shield (clamped 0.0 to MaxShield) |
| `GetMaxShield():float` | Returns max shield (0.0 to Inf) |
| `SetMaxShield(MaxShield:float):void` | Sets max shield (clamped 0.0 to Inf; current shield scales proportionally) |
| `DamagedShieldEvent():listenable(damage_result)` | Signaled when shield is damaged |
| `HealedShieldEvent():listenable(healing_result)` | Signaled when shield is healed |

### `damageable`
Implemented by Fortnite objects that can be damaged.

| Method | Description |
|--------|-------------|
| `Damage(Amount:float):void` | Damage anonymously (negative = no damage) |
| `Damage(Args:damage_args):void` | Damage with instigator/source context |
| `DamagedEvent():listenable(damage_result)` | Signaled when damage applied |

### `healable`
Implemented by Fortnite objects that can be healed.

| Method | Description |
|--------|-------------|
| `Heal(Amount:float):void` | Heal anonymously (negative = no healing) |
| `Heal(Args:healing_args):void` | Heal with instigator/source context |
| `HealedEvent():listenable(healing_result)` | Signaled when healing applied |

### `game_action_instigator`
Implemented by objects that initiate game actions (damage, heal). For example: player or agents.

### `game_action_causer`
Implemented by objects passed through game action events (damage, heal). For example: player, vehicle, or weapon.

### `fort_round_manager`
This interface is implemented by the round manager living on the simulation entity.

---

## Extension Functions

| Function | Description |
|----------|-------------|
| `(InEntity:entity).GetFortRoundManager()<decides><transacts>:fort_round_manager` | Get the round manager from an entity |
