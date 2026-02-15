# /Fortnite.com/Devices - Devices Module

**Import:** `using { /Fortnite.com/Devices }`

This is the largest UEFN API module containing 200+ device classes for Fortnite Creative.

---

## Base Classes

### `creative_object`
Base class for creative devices and props.

| Method | Description |
|--------|-------------|
| `IsValid()<decides><transacts>:void` | Check if object is still valid |
| `GetTransform():transform` | Returns transform in centimeters. **Must check IsValid first** |
| `MoveTo(Position:vector3, Rotation:rotation, OverTime:float)<suspends>:move_to_result` | Animate to position/rotation over time (seconds). Stops any playing animation |
| `MoveTo(Transform:transform, OverTime:float)<suspends>:move_to_result` | Animate to transform over time. Stops any playing animation |
| `TeleportTo(Position:vector3, Rotation:rotation):void` | Instant relocation |
| `TeleportTo(Transform:transform):void` | Instant relocation with full transform (position, rotation, scale) |

### `creative_device_base`
Inherits from `creative_object`. Base class for creative_device.

### `creative_device`
Base class for user-created custom creative devices. Child classes appear in UEFN content browser upon compilation.

**Implements:** `creative_object_interface`

| Method | Description |
|--------|-------------|
| `OnBegin()<suspends>:void` | Override for logic when experience starts |
| `OnEnd():void` | Override for logic when experience ends |
| `Show():void` | Make device visible |
| `Hide():void` | Make device invisible |
| `GetPlayspace():fort_playspace` | Get the playspace for this device |

---

## Interfaces

### `creative_object_interface`
Base interface for creative objects.

---

## Trigger Devices

### `trigger_device`
Used to relay events to other linked devices.

**Inherits:** `trigger_base_device`

| Member | Type | Description |
|--------|------|-------------|
| `TriggeredEvent` | `listenable(agent)` | Signaled when triggered. Sends triggering agent (false if no agent) |

| Method | Description |
|--------|-------------|
| `Trigger(Agent:agent):void` | Trigger with agent as instigator |
| `Trigger():void` | Trigger without agent |
| `Enable():void` | Enable device |
| `Disable():void` | Disable device |
| `Reset():void` | Reset trigger count |
| `GetMaxTriggerCount():int` | Max triggers (0 = unlimited) |
| `SetMaxTriggerCount(MaxCount:int):void` | Set max triggers (clamped 0-20) |
| `GetResetDelay():float` | Seconds before re-triggerable |
| `SetResetDelay(Seconds:float):void` | Set reset delay |
| `GetTransmitDelay():float` | Delay before notifying linked devices |
| `SetTransmitDelay(Seconds:float):void` | Set transmit delay |
| `GetTriggerCountRemaining():int` | Remaining trigger count |

### `perception_trigger_device`
Fires events based on line of sight between agents.

### `pulse_trigger_device`
Damages players on collision; also usable as a trigger.

### `input_trigger_device`
Listens for player input activation/release.

---

## Player Management Devices

### `player_spawner_device`
Spawns an agent on an island.

| Member | Type | Description |
|--------|------|-------------|
| `SpawnedEvent` | `listenable(agent)` | Signaled when agent spawns from this device |

| Method | Description |
|--------|-------------|
| `Enable():void` | Enable device |
| `Disable():void` | Disable device |

### `player_checkpoint_device`
Sets an agent's spawn point when activated.

### `player_counter_device`
Tracks and reacts to player counts in an area.

---

## Item Devices

### `item_spawner_device`
Spawns items that players can pick up and use.

| Member | Type | Description |
|--------|------|-------------|
| `ItemPickedUpEvent` | `listenable(agent)` | Signaled when agent picks up item |

| Method | Description |
|--------|-------------|
| `Enable():void` | Enable device |
| `Disable():void` | Disable device |
| `SpawnItem():void` | Spawn the current item |
| `CycleToNextItem():void` | Cycle to next configured item |
| `GetTimeBetweenSpawns():float` | Get spawn interval seconds |
| `SetTimeBetweenSpawns(Seconds:float):void` | Set spawn interval |
| `GetEnableRespawnTimer():logic` | Check if respawn timer active |
| `SetEnableRespawnTimer(Enable:logic):void` | Toggle respawn timer |

### `item_granter_device`
Grants items to agents (drop at location or add to inventory).

| Member | Type | Description |
|--------|------|-------------|
| `DefaultItemCount` | `?int` | Default number of items to grant (must be > 0) |
| `GrantItemWithCountEvent` | `listenable(payload)` | Signaled with agent and count when granted |
| `ItemGrantedEvent` | `listenable(agent)` | Signaled when item granted |

| Method | Description |
|--------|-------------|
| `Enable():void` | Enable device |
| `Disable():void` | Disable device |
| `GrantItem(Agent:agent):void` | Grant item to agent |
| `GrantItemIndex(Agent:agent, Index:int):void` | Grant specific item index to agent |
| `GrantItemIndex(Index:int):void` | Grant item index to all players |
| `GrantItemToAll():void` | Grant current item to all |
| `SetNextItem(Index:int):void` | Set next item (0 to count-1) |
| `CycleToNextItem():void` | Advance to next item |
| `CycleToPreviousItem():void` | Go to previous item |
| `CycleToRandomItem():void` | Select random item |
| `GetItemIndex():int` | Current item index |
| `GetItemGrantCountAtIndex(Index:int):int` | Get count at index |
| `SetItemGrantCountAtIndex(Index:int, Count:int):void` | Set count for item |
| `RestockItems():void` | Restock to starting inventory |
| `ClearSaveData(Agent:agent):void` | Clear offline grant data |

### `item_remover_device`
Causes agents to drop or lose items from inventory.

### `carryable_spawner_device`
Spawns a carryable object into the experience.

---

## Timer and Score Devices

### `timer_device`
Provides time-tracking for scoreboard or event triggers.

| Member | Type | Description |
|--------|------|-------------|
| `FailureEvent` | `listenable(agent)` | Timer ended with failure |
| `SuccessEvent` | `listenable(agent)` | Timer ended with success |
| `StartUrgencyModeEvent` | `listenable(agent)` | Entered urgency mode |

| Method | Description |
|--------|-------------|
| `Start():void` / `Start(Agent:agent):void` | Start timer |
| `StartForAll():void` | Start for all agents |
| `Pause():void` / `Pause(Agent:agent):void` | Pause timer |
| `PauseForAll():void` | Pause for all |
| `Resume():void` / `Resume(Agent:agent):void` | Resume timer |
| `ResumeForAll():void` | Resume for all |
| `Reset():void` / `Reset(Agent:agent):void` | Reset to base duration |
| `ResetForAll():void` | Reset for all |
| `Complete():void` / `Complete(Agent:agent):void` | Complete immediately |
| `CompleteForAll():void` | Complete for all |
| `Enable():void` / `Enable(Agent:agent):void` | Enable device |
| `Disable():void` / `Disable(Agent:agent):void` | Disable device |
| `GetActiveDuration():float` / `GetActiveDuration(Agent:agent):float` | Remaining seconds |
| `GetMaxDuration():float` | Maximum duration |
| `SetActiveDuration(Seconds:float):void` | Modify remaining time |
| `SetMaxDuration(Seconds:float):void` | Set maximum duration |
| `IsStatePerAgent()<decides>:void` | Check if per-agent tracking |
| `SetLapTime(Agent:agent):void` | Set lap time |
| `SetLapTimeForAll():void` | Set lap for all |
| `Save(Agent:agent):void` | Save device data |
| `Load(Agent:agent):void` | Load saved data |
| `ClearPersistenceData(Agent:agent):void` | Clear saved data |
| `ClearPersistenceDataForAll():void` | Clear all saved data |

### `score_manager_device`
Manipulates scores using in-experience triggers.

| Member | Type | Description |
|--------|------|-------------|
| `MaxTriggersEvent` | `listenable(agent)` | Fired at max triggers |
| `ScoreOutputEvent` | `listenable(agent)` | Fired when points awarded |

| Method | Description |
|--------|-------------|
| `Activate(Agent:agent):void` | Award points to agent |
| `Increment(Agent:agent):void` | Increase next award by 1 |
| `Decrement(Agent:agent):void` | Decrease next award by 1 |
| `SetScoreAward(Value:int):void` | Set next award amount |
| `SetToAgentScore(Agent:agent):void` | Set award to agent's score |
| `GetScoreAward():int` | Get pending award value |
| `GetCurrentScore(Agent:agent):int` | Get agent's current score |
| `Enable():void` | Enable |
| `Disable():void` | Disable |
| `Reset():void` | Reset to initial state |

### `race_manager_device`
Used with race_checkpoint_device for racing modes.

---

## Camera and Controls Devices

### `gameplay_camera_device`
Updates camera viewpoint and rotation.

### `gameplay_camera_first_person_device`
First-person camera viewpoint.

### `gameplay_controls_device`
Updates gameplay controls scheme.

---

## Storm and Environment Devices

### `basic_storm_controller_device`
Simplified single-phase storm.

### `advanced_storm_controller_device`
Battle Royale-style storm with up to 50 phases.

### `damage_volume_device`
Area volume that damages agents, vehicles, and creatures.

| Member | Type | Description |
|--------|------|-------------|
| `AgentEntersEvent` | `listenable(agent)` | Agent enters volume |
| `AgentExitsEvent` | `listenable(agent)` | Agent exits volume |
| `PropEnterEvent` | `listenable(payload)` | Prop enters volume |
| `PropExitEvent` | `listenable(payload)` | Prop exits volume |

| Method | Description |
|--------|-------------|
| `GetAgentsInVolume():[]agent` | Agents currently in volume |
| `GetDamage():float` | Damage per tick |
| `SetDamage(Amount:float):void` | Set damage per tick (clamped 1-500) |
| `IsInVolume(Agent:agent)<decides>:void` | Check if agent in volume |
| `Enable():void` | Enable |
| `Disable():void` | Disable |

### `water_device`
Create and manipulate water volumes.

### `air_vent_device`
Boost agents/vehicles/objects upward.

---

## UI and HUD Devices

### `billboard_device`
Displays custom text on a billboard.

| Method | Description |
|--------|-------------|
| `SetText(Text:string):void` | Set billboard text |
| `ShowText():void` | Show the text |
| `HideText():void` | Hide the text |
| `UpdateDisplay():void` | Update display to show current text |
| `GetShowBorder():logic` | Check if border enabled |
| `SetShowBorder(Show:logic):void` | Set border visibility |
| `GetTextSize():int` | Get text size |
| `SetTextSize(Size:int):void` | Set text size (clamped 8-24) |

### `hud_message_device`
Shows custom HUD messages to agents.

| Member | Type | Description |
|--------|------|-------------|
| `ShowMessageEvent` | `listenable(agent)` | Fired when message displayed |
| `HideMessageEvent` | `listenable(agent)` | Fired when message hidden |
| `ClearAllMessagesEvent` | `listenable(payload)` | Fired when messages cleared |

| Method | Description |
|--------|-------------|
| `SetText(Text:string):void` | Set message (max 150 chars) |
| `Show():void` | Show to all |
| `Show(Agent:agent):void` | Show to specific agent |
| `Show(Text:string, DisplayTime:float):void` | Show custom text to all |
| `Show(Text:string, Agent:agent, DisplayTime:float):void` | Show custom text to agent |
| `Hide():void` | Hide from all |
| `Hide(Agent:agent):void` | Hide from specific agent |
| `ClearAllMessages():void` | Clear all queued messages |
| `SetDisplayTime(Seconds:float):void` | Set duration (0.0 = persistent) |
| `GetDisplayTime():float` | Get duration |

### `popup_dialog_device`
Creates HUD text boxes for information/choices.

| Member | Type | Description |
|--------|------|-------------|
| `DismissedEvent` | `listenable(agent)` | Dismissed by agent |
| `RespondingButtonEvent` | `listenable(payload)` | Button pushed (sends agent + button index) |
| `ShownEvent` | `listenable(agent)` | Shown to agent |
| `TimeOutEvent` | `listenable(agent)` | Timed out |

| Method | Description |
|--------|-------------|
| `Show(Agent:agent):void` | Show to specific agent |
| `Show():void` | Show to all |
| `Hide(Agent:agent):void` | Hide from specific agent |
| `Hide():void` | Hide from all |
| `Enable():void` | Enable |
| `Disable():void` | Disable |
| `SetTitleText(Text:string):void` | Set title (max 32 chars) |
| `SetDescriptionText(Text:string):void` | Set description (max 350 chars) |
| `SetButtonText(Index:int, Text:string):void` | Set button text (max 24 chars) |
| `GetTitleText():string` | Get title |
| `GetDescriptionText():string` | Get description |
| `GetButtonText(Index:int):string` | Get button text |
| `SetButtonCount(Count:int):void` | Set number of buttons |

### `map_indicator_device`
Custom points of interest and markers on minimap.

| Method | Description |
|--------|-------------|
| `ActivateObjectivePulse(Agent:agent):void` | Activate pulse at agent's location pointing toward device |
| `DeactivateObjectivePulse(Agent:agent):void` | Deactivate pulse |
| `Enable():void` | Enable |
| `Disable():void` | Disable |

---

## Audio and Visual Effects Devices

### `audio_player_device`
Configure and play audio from device or registered agents.

| Method | Description |
|--------|-------------|
| `Play():void` | Play audio from device location |
| `Play(Agent:agent):void` | Play for specific agent |
| `Stop():void` | Stop all playback |
| `Stop(Agent:agent):void` | Stop for agent |
| `Register(Agent:agent):void` | Add agent as audio target |
| `Unregister(Agent:agent):void` | Remove agent target |
| `UnregisterAll():void` | Clear all targets |
| `Enable():void` | Enable |
| `Disable():void` | Disable |
| `Show():void` | Show device |
| `Hide():void` | Hide device |

### `vfx_spawner_device`
Places visual effects around an island.

| Member | Type | Description |
|--------|------|-------------|
| `EffectEnabledEvent` | `listenable(payload)` | Effect became enabled |
| `EffectDisabledEvent` | `listenable(payload)` | Effect became disabled |

| Method | Description |
|--------|-------------|
| `Enable():void` | Enable |
| `Disable():void` | Disable |
| `Restart():void` | Restart VFX / trigger burst effects |

### `vfx_creator_device`
Create and customize visual effects.

---

## Creature and NPC Devices

### `creature_spawner_device`
Spawns waves of customizable creatures at time intervals.

| Member | Type | Description |
|--------|------|-------------|
| `EliminatedEvent` | `listenable(payload)` | Creature eliminated (Source: eliminator, Target: creature) |
| `SpawnedEvent` | `listenable(agent)` | Creature spawned |

| Method | Description |
|--------|-------------|
| `Enable():void` | Enable |
| `Disable():void` | Disable |
| `DestroySpawner():void` | Destroy the device |
| `SpawnAt(Position:vector3, ?Rotation:rotation)<suspends>:?agent` | Spawn at position; returns agent or false |
| `EliminateCreatures():void` | Eliminate all creatures from this device |
| `GetSpawnLimit():int` | Get spawn limit |

### `guard_spawner_device`
Spawns guards that patrol and attack. Property changes only affect newly spawned guards.

**Data Members:**

| Member | Type | Description |
|--------|------|-------------|
| `Accuracy` | `?guard_spawner_accuracy` | How guards use visibility range |
| `AlertedEvent` | `listenable(payload)` | Guard identified opponent |
| `CanBeHired` | `?logic` | Enable/disable hiring |
| `DamagedEvent` | `listenable(payload)` | Guard took damage |
| `DespawnOnDismissal` | `?logic` | Despawn on dismissal |
| `DismissedEvent` | `listenable(payload)` | Guard dismissed |
| `DisplayAlertness` | `?logic` | Show alertness level |
| `EliminatedEvent` | `listenable(payload)` | Guard eliminated |
| `EliminatingEvent` | `listenable(payload)` | Guard eliminated agent |
| `HiredEvent` | `listenable(payload)` | Guard hired |
| `InitialHealth` | `?float` | Starting health (1-10000) |
| `InitialShield` | `?float` | Starting shield (1-10000) |
| `Invincible` | `?logic` | Prevent damage |
| `MaxHealth` | `?float` | Max health (1-10000) |
| `MaxShield` | `?float` | Max shield (1-10000) |
| `ObeyCommands` | `?logic` | Obey ping commands |
| `PatrolRange` | `?float` | Roaming distance (200-25000 cm) |
| `RestoreHealthAndShieldOnHire` | `?logic` | Heal on hire |
| `ShowHealthBar` | `?logic` | Display health |
| `SpawnedEvent` | `listenable(payload)` | Spawn completed |
| `SuspiciousEvent` | `listenable(payload)` | Guard suspicious |
| `TargetLostEvent` | `listenable(payload)` | Lost target |
| `UnawareEvent` | `listenable(payload)` | Guard unaware |
| `VisibilityRange` | `?float` | Detection range (0-25000 cm) |

**Methods:**

| Method | Description |
|--------|-------------|
| `Spawn():?agent` | Attempt guard spawn |
| `Spawn(Instigator:agent):?agent` | Spawn and hire to instigator |
| `SpawnAt(Position:vector3, ?Rotation:rotation)<suspends>:?agent` | Spawn at location |
| `Despawn():void` | Remove all guards |
| `Despawn(Instigator:agent):void` | Despawn with eliminator credit |
| `Enable():void` | Enable and begin spawning |
| `Disable():void` | Disable |
| `GetAgents():[]agent` | Get all guards from device |
| `GetName():string` | Get guard UI name |
| `SetName(Name:string):void` | Set guard name |
| `GetSpawnLimit():int` | Get max spawn count |
| `Reset():void` | Reset spawn counter |
| `Hire(Instigator:agent):void` | Assign guards to agent's team |
| `SetGuardsHireable():void` | Allow hiring |
| `SetGuardsNotHireable():void` | Prevent hiring |
| `ForceAttackTarget(Target:agent, ?ForgetTime:float, ?ForgetDistance:float):void` | Force attack (defaults: 600s, 100000cm) |
| `DismissAgentHiredGuards(Instigator:agent):void` | Remove agent's hired guards |
| `DismissAllHiredGuards():void` | Remove all hired guards |

### `sentry_device`
AI bot that spawns and attacks players in range.

---

## Vehicle Devices

### `vehicle_spawner_device`
Base class for specialized vehicle spawners.

### `vehicle_spawner_atk_device`
ATK vehicle spawner.

### `vehicle_spawner_boat_device`
Boat spawner.

### `vehicle_spawner_helicopter_device`
Helicopter spawner.

---

## Round and Game Settings Devices

### `round_settings_device`
Customizes round-based gameplay (inventory, rewards).

| Member | Type | Description |
|--------|------|-------------|
| `RoundBeginEvent` | `listenable(payload)` | Round commenced |

| Method | Description |
|--------|-------------|
| `Enable():void` | Enable |
| `Disable():void` | Disable |
| `EndRound(Agent:agent):void` | End round with agent's team as winner |
| `DisableEndRoundConditions():void` | Disable all end-round conditions |
| `DisableMatchmaking():void` | Prevent matchmaking joins |
| `EnableMatchmaking():void` | Allow matchmaking |
| `ToggleMatchmaking():void` | Toggle matchmaking state |

---

## Physics Devices

### `physics_boulder_device`
Physics boulder that damages agents, vehicles, creatures, structures.

### `physics_tree_device`
Physics tree that can be chopped and cause damage.

---

## Additional Device Categories

### Environmental
- `water_device`, `air_vent_device`

### Interaction
- `perception_trigger_device`, `pulse_trigger_device`, `input_trigger_device`

### Inventory
- `carryable_spawner_device`

### Camera/Controls
- `gameplay_camera_device`, `gameplay_camera_first_person_device`, `gameplay_controls_device`

---

## Enumerations

| Enum | Description |
|------|-------------|
| `guard_spawner_accuracy` | Guard accuracy settings |
| `guard_spawner_visibility_range_restriction` | Visibility range behavior |
| `hero_chest_rank` | Hero chest ranking |
| `hive_stash_style` | Hive stash styles |
| `move_to_result` | Result of MoveTo operations |
| `progress_device_state` | Progress device states |
| `reboot_progress_decay_behavior` | Reboot decay behavior |
| `spawn_on_enable_behavior` | Spawn on enable options |
| `spawn_prop_result` | Spawn prop result codes |

---

## Global Functions

| Function | Description |
|----------|-------------|
| `GetCreativeObjectsWithTag(Tag:tag):[]creative_object_interface` | Get objects by tag |
| `GetCreativeObjectsWithTags(Tags:[]tag):[]creative_object_interface` | Get objects by multiple tags |
| `SpawnProp(Asset, Position, Rotation)<suspends>:spawn_prop_result` | Spawn a prop |

---

## Sub-modules

### `CreativeAnimation`
Animation functionality for creative devices.

#### `InterpolationTypes`
**Import:** `using { /Fortnite.com/Devices/CreativeAnimation/InterpolationTypes }`

Convenience interpolation modes based on CSS animation standard:

| Constant | Description |
|----------|-------------|
| `Linear` | Linear interpolation |
| `Ease` | Ease |
| `EaseIn` | Ease-in |
| `EaseOut` | Ease-out |
| `EaseInOut` | Ease-in-out |

### `Patchwork`
Patchwork composition tools.
