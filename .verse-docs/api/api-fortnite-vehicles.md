# /Fortnite.com/Vehicles - Vehicles Module

**Import:** `using { /Fortnite.com/Vehicles }`

## Interfaces

### `fort_vehicle`
Main API implemented by Fortnite vehicles.

**Implements:** `positional`, `healthful`, `damageable`, `game_action_causer`

#### Data Members
| Member | Type | Description |
|--------|------|-------------|
| `Speed` | `?float` | Current speed in km/hr |
| `BoostRemaining` | `??float` | Boost state (0.0 to BoostCapacity) or false if unavailable |
| `BoostCapacity` | `??float` | Maximum boost capacity (1.0 to Inf) or false if no boost |

#### Methods
| Method | Description |
|--------|-------------|
| `IsOnGround()<decides><transacts>:void` | Succeeds if vehicle is on ground |
| `IsInAir()<decides><transacts>:void` | Succeeds if vehicle is in air |
| `IsInWater()<decides><transacts>:void` | Succeeds if vehicle is in water |
| `GetPassengers():[]agent` | Returns array of all passengers |
| `GetFuelRemaining():float` | Fuel between 0.0 and capacity; -1.0 if no fuel system |
| `GetFuelCapacity():float` | Max fuel (1.0 to Inf); -1.0 if no fuel system |
| `TeleportTo(Position:vector3, Rotation:rotation):void` | Teleport vehicle to position and rotation |

---

## Extension Functions

| Function | Description |
|----------|-------------|
| `(InCharacter:fort_character).GetVehicle()<decides><transacts>:fort_vehicle` | Get vehicle from character |
