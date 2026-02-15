# /Fortnite.com/FortPlayerUtilities - Player Utility Functions

**Import:** `using { /Fortnite.com/FortPlayerUtilities }`

## Extension Functions

### Player Extensions
| Function | Description |
|----------|-------------|
| `(InPlayer:player).GetPlayersSpectating():[]player` | Get players spectating this player |
| `(InPlayer:player).SendToLobby():void` | Send player to lobby |

### Agent Extensions
| Function | Description |
|----------|-------------|
| `(InAgent:agent).GetSpectatedAgent()<decides>:agent` | Get the agent being spectated |
| `(InAgent:agent).GetSpectators():[]agent` | Get agents spectating this agent |
| `(InAgent:agent).IsSpectator()<decides>:void` | Check if agent is a spectator |
| `(InAgent:agent).Respawn(Position:vector3, Rotation:rotation):void` | Respawn agent at location |
