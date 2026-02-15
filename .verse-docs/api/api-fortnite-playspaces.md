# /Fortnite.com/Playspaces - Playspaces Module

**Import:** `using { /Fortnite.com/Playspaces }`

## Interfaces

### `fort_playspace`
A nested container that scopes objects, style, gameplay rules, visuals, etc. All objects and players in an experience will belong to a `fort_playspace`.

**Access:** `creative_device.GetPlayspace()`

| Method | Return Type | Description |
|--------|-------------|-------------|
| `GetPlayers()` | `[]player` | Retrieves all human players currently in the playspace |
| `GetTeamCollection()` | `fort_team_collection` | Gets the team collection for this playspace |
| `PlayerAddedEvent()` | `subscribable(player)` | Triggered when a human player joins |
| `PlayerRemovedEvent()` | `subscribable(player)` | Triggered when a human player leaves |
| `GetParticipants()` | `[]agent` | Retrieves all agents (human players and AI) participating |
| `ParticipantAddedEvent()` | `subscribable(agent)` | Triggered when any participant joins |
| `ParticipantRemovedEvent()` | `subscribable(agent)` | Triggered when any participant leaves |

---

## Extension Functions

| Function | Description |
|----------|-------------|
| `(InEntity:entity).GetPlayspaceForEntity()<decides><transacts>:fort_playspace` | Get playspace from entity |
