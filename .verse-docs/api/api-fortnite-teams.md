# /Fortnite.com/Teams - Teams Module

**Import:** `using { /Fortnite.com/Teams }`

## Interfaces

### `fort_team_collection`
Collection used to manage `team`s and `agent`s on those teams.

**Access:** `fort_playspace.GetTeamCollection()`

| Method | Description |
|--------|-------------|
| `GetTeams():[]team` | Returns array of all teams in collection |
| `AddToTeam(InAgent:agent, InTeam:team)<decides><transacts>:void` | Adds agent to team. Fails if team not in collection |
| `IsOnTeam(InAgent:agent, InTeam:team)<decides><transacts>:void` | Succeeds if agent is on team |
| `GetAgents(InTeam:team)<decides><transacts>:[]agent` | Returns agents on team. Fails if team not in collection |
| `GetTeam(InAgent:agent)<decides><transacts>:team` | Get agent's team. Fails if agent not on any team |
| `GetTeamAttitude(Team1:team, Team2:team)<decides><transacts>:team_attitude` | Attitude between teams. Fails if either team not in collection |
| `GetTeamAttitude(Agent1:agent, Agent2:agent)<decides><transacts>:team_attitude` | Attitude between agents. Fails if either agent not on a team |

---

## Enumerations

### `team_attitude`
A generic set of team attitudes for modeling relationship behavior between agents and teams.

Values typically include: Friendly, Neutral, Hostile
