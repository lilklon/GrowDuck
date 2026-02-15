# /Fortnite.com/Characters - Characters Module

**Import:** `using { /Fortnite.com/Characters }`

## Interfaces

### `fort_character`
Main API implemented by Fortnite characters.

**Implements:** `positional`, `healable`, `healthful`, `damageable`, `shieldable`, `game_action_instigator`, `game_action_causer`

#### Agent and Entity Access
| Method | Description |
|--------|-------------|
| `GetAgent():agent` | Returns associated agent reference |
| `GetEntity():entity` | Returns associated entity reference |

#### State Queries
| Method | Description |
|--------|-------------|
| `IsActive()<decides><transacts>:void` | Character is in world and not eliminated |
| `IsDownButNotOut()<decides><transacts>:void` | Character in DBNO/revival state |
| `IsCrouching()<decides><transacts>:void` | Character currently crouching |
| `IsOnGround()<decides><transacts>:void` | Character standing on ground |
| `IsInAir()<decides><transacts>:void` | Character in air |
| `IsInWater()<decides><transacts>:void` | Character in water volume |
| `IsFalling()<decides><transacts>:void` | Character in falling locomotion |
| `IsGliding()<decides><transacts>:void` | Character in gliding locomotion |
| `IsFlying()<decides><transacts>:void` | Character in flying locomotion |
| `IsVulnerable()<decides><transacts>:void` | Character can receive damage |

#### Movement and Physics
| Method | Description |
|--------|-------------|
| `TeleportTo(Position:vector3, Rotation:rotation)<transacts>:void` | Teleport to location with rotation |
| `GetLinearVelocity():vector3` | Returns velocity in meters/second |
| `SetLinearVelocity(Velocity:vector3):void` | Set velocity in meters/second |
| `ApplyLinearImpulse(Impulse:vector3):void` | Apply impulse in Newton-seconds |
| `ApplyForce(Force:vector3):void` | Apply force in Newtons |
| `GetMass():float` | Returns mass in kilograms |

#### Visibility and Vulnerability
| Method | Description |
|--------|-------------|
| `Show():void` | Make character visible |
| `Hide():void` | Make character invisible |
| `SetVulnerability(Vulnerable:logic):void` | Control damage vulnerability |

#### Stasis
| Method | Description |
|--------|-------------|
| `PutInStasis(Args:stasis_args):void` | Prevent movement types specified by Args |
| `ReleaseFromStasis():void` | Exit stasis state |

#### View and Targeting
| Method | Description |
|--------|-------------|
| `GetViewLocation():vector3` | Location character is looking/aiming from |
| `GetViewRotation():rotation` | Rotation character is looking/aiming toward |

#### Events
| Event | Payload | Description |
|-------|---------|-------------|
| `EliminatedEvent()` | `elimination_result` | Signaled when character eliminated |
| `JumpedEvent()` | `fort_character` | Signaled on jump |
| `CrouchedEvent()` | `tuple(fort_character, logic)` | Signaled on crouch state change |
| `SprintedEvent()` | `tuple(fort_character, logic)` | Signaled on sprint state change |

---

## Structs

### `stasis_args`
Parameters for `fort_character.PutInStasis` function.

---

## Extension Functions

| Function | Description |
|----------|-------------|
| `(InAgent:agent).GetFortCharacter()<decides><transacts>:fort_character` | Get fort_character from agent |
| `(InAgent:agent).GetInstigator()<decides><transacts>:game_action_instigator` | Get instigator from agent |
| `(InInstigator:game_action_instigator).GetInstigatorAgent()<decides><transacts>:agent` | Get agent from instigator |
