# Type Hierarchy & Interface Map
> Shows inheritance chains and interface implementations for key UEFN types

---

## Game Interfaces (from /Fortnite.com/Game)

### `positional`
```
positional (interface)
  Methods:
    GetTransform():transform
  Implemented by: fort_character, fort_vehicle, creative_object (via GetTransform)
```

### `healthful`
```
healthful (interface)
  Methods:
    GetHealth():float
    SetHealth(Health:float):void
    GetMaxHealth():float
    SetMaxHealth(MaxHealth:float):void
  Implemented by: fort_character, fort_vehicle
```

### `damageable`
```
damageable (interface)
  Methods:
    Damage(Amount:float):void
    Damage(Args:damage_args):void
    DamagedEvent():listenable(damage_result)
  Implemented by: fort_character, fort_vehicle
```

### `healable`
```
healable (interface)
  Methods:
    Heal(Amount:float):void
    Heal(Args:healing_args):void
    HealedEvent():listenable(healing_result)
  Implemented by: fort_character
```

### `shieldable`
```
shieldable (interface)
  Methods:
    GetShield():float
    SetShield(Shield:float):void
    GetMaxShield():float
    SetMaxShield(MaxShield:float):void
    DamagedShieldEvent():listenable(damage_result)
    HealedShieldEvent():listenable(healing_result)
  Implemented by: fort_character
```

### `game_action_instigator`
```
game_action_instigator (interface)
  Purpose: Objects that initiate game actions (damage, heal). E.g., player or agent.
  Extension: (game_action_instigator).GetInstigatorAgent()<decides><transacts>:agent
  Implemented by: fort_character
```

### `game_action_causer`
```
game_action_causer (interface)
  Purpose: Objects passed through game action events. E.g., player, vehicle, weapon.
  Implemented by: fort_character, fort_vehicle
```

### `fort_round_manager`
```
fort_round_manager (interface)
  Access: (entity).GetFortRoundManager()<decides><transacts>
  Purpose: Round manager living on the simulation entity.
```

---

## fort_character (from /Fortnite.com/Characters)

```
fort_character (interface)
  Implements:
    - positional        --> GetTransform():transform
    - healthful         --> GetHealth(), SetHealth(), GetMaxHealth(), SetMaxHealth()
    - damageable        --> Damage(), DamagedEvent()
    - healable          --> Heal(), HealedEvent()
    - shieldable        --> GetShield(), SetShield(), GetMaxShield(), SetMaxShield(),
                            DamagedShieldEvent(), HealedShieldEvent()
    - game_action_instigator
    - game_action_causer

  Agent/Entity Access:
    GetAgent():agent
    GetEntity():entity

  State Queries (all <decides><transacts>):
    IsActive()            -- in world and not eliminated
    IsDownButNotOut()     -- DBNO/revival state
    IsCrouching()         -- currently crouching
    IsOnGround()          -- standing on ground
    IsInAir()             -- in air
    IsInWater()           -- in water volume
    IsFalling()           -- falling locomotion
    IsGliding()           -- gliding locomotion
    IsFlying()            -- flying locomotion
    IsVulnerable()        -- can receive damage

  Movement and Physics:
    TeleportTo(Position:vector3, Rotation:rotation)<transacts>:void
    GetLinearVelocity():vector3
    SetLinearVelocity(Velocity:vector3):void
    ApplyLinearImpulse(Impulse:vector3):void
    ApplyForce(Force:vector3):void
    GetMass():float

  Visibility and Vulnerability:
    Show():void
    Hide():void
    SetVulnerability(Vulnerable:logic):void

  Stasis:
    PutInStasis(Args:stasis_args):void
    ReleaseFromStasis():void

  View and Targeting:
    GetViewLocation():vector3
    GetViewRotation():rotation

  Events:
    EliminatedEvent() --> elimination_result
    JumpedEvent() --> fort_character
    CrouchedEvent() --> tuple(fort_character, logic)
    SprintedEvent() --> tuple(fort_character, logic)

  Extension (getting fort_character):
    (agent).GetFortCharacter()<decides><transacts>:fort_character
    (agent).GetInstigator()<decides><transacts>:game_action_instigator

  Extensions (from other modules):
    (fort_character).GetVehicle()<decides><transacts>:fort_vehicle           -- /Fortnite.com/Vehicles
    (fort_character).GetFocusInterface()<decides>:focus_interface            -- /Fortnite.com/AI
    (fort_character).GetFortLeashable()<decides>:fort_leashable             -- /Fortnite.com/AI
    (fort_character).GetNavigatable()<decides>:navigatable                  -- /Fortnite.com/AI
    (fort_character).GetPlayAnimationController()<decides>:play_animation_controller -- /Fortnite.com/Animation/PlayAnimation
```

---

## fort_vehicle (from /Fortnite.com/Vehicles)

```
fort_vehicle (interface)
  Implements:
    - positional    --> GetTransform():transform
    - healthful     --> GetHealth(), SetHealth(), GetMaxHealth(), SetMaxHealth()
    - damageable    --> Damage(), DamagedEvent()
    - game_action_causer

  Data Members:
    Speed:?float                -- current speed in km/hr
    BoostRemaining:??float      -- boost state (0.0 to BoostCapacity) or false
    BoostCapacity:??float       -- max boost or false if no boost

  State Queries (all <decides><transacts>):
    IsOnGround()
    IsInAir()
    IsInWater()

  Methods:
    GetPassengers():[]agent
    GetFuelRemaining():float    -- -1.0 if no fuel system
    GetFuelCapacity():float     -- -1.0 if no fuel system
    TeleportTo(Position:vector3, Rotation:rotation):void

  Extension (getting fort_vehicle):
    (fort_character).GetVehicle()<decides><transacts>:fort_vehicle
```

---

## creative_device Hierarchy (from /Fortnite.com/Devices)

```
creative_object (base class)
  |  Methods:
  |    IsValid()<decides><transacts>:void
  |    GetTransform():transform
  |    MoveTo(Position, Rotation, OverTime)<suspends>:move_to_result
  |    MoveTo(Transform, OverTime)<suspends>:move_to_result
  |    TeleportTo(Position, Rotation):void
  |    TeleportTo(Transform):void
  |
  +-- creative_device_base (inherits creative_object)
       |
       +-- creative_device (inherits creative_device_base)
            Implements: creative_object_interface
            Methods:
              OnBegin()<suspends>:void     -- override for experience start
              OnEnd():void                 -- override for experience end
              Show():void
              Hide():void
              GetPlayspace():fort_playspace
```

### Device Inheritance Tree
```
creative_object
  +-- creative_device_base
       +-- creative_device                          -- user custom devices
       +-- trigger_base_device
       |    +-- trigger_device
       +-- player_spawner_device
       +-- player_checkpoint_device
       +-- player_counter_device
       +-- item_spawner_device
       +-- item_granter_device
       +-- item_remover_device
       +-- carryable_spawner_device
       +-- timer_device
       +-- score_manager_device
       +-- race_manager_device
       +-- billboard_device
       +-- hud_message_device
       +-- popup_dialog_device
       +-- map_indicator_device
       +-- audio_player_device
       +-- vfx_spawner_device
       +-- vfx_creator_device
       +-- creature_spawner_device
       +-- guard_spawner_device
       +-- sentry_device
       +-- vehicle_spawner_device
       |    +-- vehicle_spawner_atk_device
       |    +-- vehicle_spawner_boat_device
       |    +-- vehicle_spawner_helicopter_device
       +-- basic_storm_controller_device
       +-- advanced_storm_controller_device
       +-- damage_volume_device
       +-- water_device
       +-- air_vent_device
       +-- gameplay_camera_device
       +-- gameplay_camera_first_person_device
       +-- gameplay_controls_device
       +-- perception_trigger_device
       +-- pulse_trigger_device
       +-- input_trigger_device
       +-- round_settings_device
       +-- physics_boulder_device
       +-- physics_tree_device
```

---

## fort_playspace (from /Fortnite.com/Playspaces)

```
fort_playspace (interface)
  Access: creative_device.GetPlayspace()
          (entity).GetPlayspaceForEntity()<decides><transacts>

  Methods:
    GetPlayers():[]player
    GetTeamCollection():fort_team_collection
    PlayerAddedEvent():subscribable(player)
    PlayerRemovedEvent():subscribable(player)
    GetParticipants():[]agent
    ParticipantAddedEvent():subscribable(agent)
    ParticipantRemovedEvent():subscribable(agent)

  Extensions (from /Fortnite.com/UI):
    (fort_playspace).GetHUDController():fort_hud_controller
```

---

## fort_team_collection (from /Fortnite.com/Teams)

```
fort_team_collection (interface)
  Access: fort_playspace.GetTeamCollection()

  Methods:
    GetTeams():[]team
    AddToTeam(InAgent:agent, InTeam:team)<decides><transacts>:void
    IsOnTeam(InAgent:agent, InTeam:team)<decides><transacts>:void
    GetAgents(InTeam:team)<decides><transacts>:[]agent
    GetTeam(InAgent:agent)<decides><transacts>:team
    GetTeamAttitude(Team1:team, Team2:team)<decides><transacts>:team_attitude
    GetTeamAttitude(Agent1:agent, Agent2:agent)<decides><transacts>:team_attitude

  Related enum: team_attitude (Friendly, Neutral, Hostile)
```

---

## Simulation Types (from /Verse.org/Simulation)

```
session (class)
  Access: GetSession():session
  Purpose: Single instance per round. Use with weak_map for global variables.

agent (class)
  Extensions:
    .GetFortCharacter()<decides><transacts>:fort_character     -- /Fortnite.com/Characters
    .GetInstigator()<decides><transacts>:game_action_instigator -- /Fortnite.com/Characters
    .GetNPCBehavior()<decides>:npc_behavior                    -- /Fortnite.com/AI
    .GetSpectatedAgent()<decides>:agent                        -- /Fortnite.com/FortPlayerUtilities
    .GetSpectators():[]agent                                   -- /Fortnite.com/FortPlayerUtilities
    .IsSpectator()<decides>:void                               -- /Fortnite.com/FortPlayerUtilities
    .Respawn(Position, Rotation):void                          -- /Fortnite.com/FortPlayerUtilities

player (class, subtype of agent)
  Extensions:
    .GetPlayersSpectating():[]player    -- /Fortnite.com/FortPlayerUtilities
    .SendToLobby():void                 -- /Fortnite.com/FortPlayerUtilities

team (class)
  Used with: fort_team_collection
```

---

## Widget Hierarchy (from /UnrealEngine.com/Temporary/UI)

```
widget (base class for all UI elements)
  |
  +-- Container Widgets:
  |    +-- canvas              -- arbitrary positioning via canvas_slot
  |    +-- overlay             -- stacked widgets via overlay_slot
  |    +-- stack_box           -- vertical/horizontal list via stack_box_slot
  |    +-- button              -- single child slot, fires OnClick
  |
  +-- Display Widgets:
  |    +-- text_base           -- base text display
  |    +-- color_block         -- solid color
  |    +-- texture_block       -- texture display
  |    +-- material_block      -- material display
  |
  +-- Fortnite UI Widgets (from /Fortnite.com/UI):
       +-- text_button_base    -- button with text message base
       |    +-- button_loud    -- big/loud styling
       |    +-- button_regular -- normal styling
       |    +-- button_quiet   -- quiet styling
       +-- text_block          -- text display widget
       +-- slider_regular      -- slider with text value

Slot Types:
  canvas_slot     -- position/size of child within canvas
  overlay_slot    -- child within overlay
  stack_box_slot  -- child within stack_box
  button_slot     -- child within button

Supporting Types:
  player_ui       -- main interface for managing player widgets
  player_ui_slot  -- widget creation configuration
  widget_message  -- event parameters from widgets
  anchors         -- position/sizing relative to parent
  margin          -- gap outside each edge

Access: GetPlayerUI(player)<decides>:player_ui

Enums:
  orientation            -- Horizontal, Vertical
  horizontal_alignment   -- Left, Center, Right, Fill
  vertical_alignment     -- Top, Center, Bottom, Fill
  widget_visibility      -- visibility modes
  ui_input_mode          -- input consumption modes
  image_tiling           -- tiling options
  text_justification     -- Left, Center, Right
  text_overflow_policy   -- Clip, Ellipsis
```

---

## HUD Controller (from /Fortnite.com/UI)

```
fort_hud_controller (interface)
  Access: (fort_playspace).GetHUDController():fort_hud_controller

  Methods:
    ShowElements(Elements:[]hud_element_identifier):void
    HideElements(Elements:[]hud_element_identifier):void
    ResetElementVisibility(Elements:[]hud_element_identifier):void
    ShowElementsForPlayer(Player, Elements):void
    HideElementsForPlayer(Player, Elements):void
    ResetElementsForPlayer(Player, Elements):void

  player_ui Extensions:
    (player_ui).ShowHUDElements(Elements):void
    (player_ui).HideHUDElements(Elements):void
    (player_ui).ResetHUDElementVisibility(Elements):void
```

---

## SceneGraph Entity Hierarchy (from /Verse.org/SceneGraph)

```
entity (base object)
  Purpose: Hierarchical; supports components and child entities.

component (base class, requires <final_super>)
  Lifecycle: OnAddedToScene -> OnBeginSimulation -> OnSimulate<suspends> -> OnEndSimulation -> OnRemovingFromScene
  |
  +-- transform_component        -- position/rotation/scale
  +-- mesh_component             -- render mesh at entity location
  +-- particle_system_component  -- particle effects
  +-- sound_component            -- audio
  +-- tag_component              -- gameplay tags
  +-- light_component (base)
  |    +-- capsule_light_component
  |    +-- directional_light_component
  |    +-- rect_light_component
  |    +-- sphere_light_component
  |    +-- spot_light_component
  +-- interactable_component     -- general interaction
  +-- basic_interactable_component -- composable interactable

Collision System:
  collision_volume
  collision_element (base)
    +-- collision_capsule
    +-- collision_sphere
    +-- collision_point
    +-- collision_box
  collision_channel
  collision_profile

  Query Results:
    overlap_hit
    sweep_hit
```

---

## AI Types (from /Fortnite.com/AI)

```
npc_behavior (class)
  Methods:
    OnBegin()<suspends>:void
    OnEnd():void
    GetAgent():agent
    GetEntity():entity
  Access: (agent).GetNPCBehavior()<decides>:npc_behavior

AI Interfaces:
  focus_interface       -- NPC focus/look-at behavior
    Access: (fort_character).GetFocusInterface()<decides>
  fort_leashable        -- leash behavior on characters
    Access: (fort_character).GetFortLeashable()<decides>
  navigatable           -- navigation capabilities
    Access: (fort_character).GetNavigatable()<decides>

AI Components:
  npc_actions_component     -- NPC AI actions
  npc_awareness_component   -- NPC perception
  guard_actions_component   -- Guard AI actions
  guard_awareness_component -- Guard perception
  sidekick_component        -- shared sidekick functionality
  npc_sidekick_component    -- NPC sidekick
  equipped_sidekick_component -- agent's equipped sidekick
  spark_mode_component      -- spark mode transformation
```

---

## Animation (from /Fortnite.com/Animation/PlayAnimation)

```
play_animation_controller (interface)
  Access: (fort_character).GetPlayAnimationController()<decides>
  Purpose: Play animations on characters

play_animation_instance (class)
  Purpose: Queryable/manipulable animation instance from Play()

Enums:
  play_animation_result -- result of PlayAndAwait
  play_animation_state  -- states of a play animation instance
```

---

## Itemization Hierarchy

### Core (from /UnrealEngine.com/Itemization)
```
inventory_component    -- holds items, controls entry/exit
item_component         -- marks entity as an item
item_details_component -- stores item details
item_icon_component    -- stores item icon
item_category          -- classifies items

Interface:
  has_item_merge_rules -- participate in item mergeability checks
```

### Fortnite (from /Fortnite.com/Itemization)
```
fort_inventory_component (base class for Fortnite inventories)
  +-- fort_inventory_weapon_hotbar_component
  +-- fort_inventory_build_hotbar_component
  +-- fort_inventory_harvest_tool_component
  +-- fort_inventory_trap_component
  +-- fort_inventory_collectibles_component
  +-- fort_inventory_resources_component
  +-- fort_inventory_ammo_component
  +-- fort_inventory_currencies_component
```

---

## Marketplace (from /Fortnite.com/Marketplace)

```
entitlement (class)
  Purpose: Tracked by commerce system. Non-consumable (1 max) or consumable (up to MaxCount).

offer (base class)
  +-- entitlement_offer   -- sell a single entitlement
  +-- bundle_offer        -- bundle multiple offers

price_vbucks              -- V-Bucks pricing
price_dimension           -- pricing dimension config
offer_interactable_component -- make offers interactive
entitlement_change(t)     -- entitlements with changed quantities
```

---

## Verse Core Interfaces (from /Verse.org/Verse)

```
cancelable     -- cancel operations (from Subscribe callbacks)
disposable     -- limited-lifetime instances
enableable     -- enable/disable instances
invalidatable  -- instances that can become invalid at runtime
showable       -- show/hide visibility
result         -- success/failure results
signalable     -- events with payload that can be signaled
subscribable   -- events with payload that can be subscribed to
listenable     -- combines awaitable + subscribable

event(t) (class)
  Purpose: Recurring parametric event for concurrent task coordination
```

---

## Common Access Patterns

```
Getting a fort_character from a player:
  agent -> (agent).GetFortCharacter()<decides><transacts> -> fort_character

Getting a playspace from a device:
  creative_device.GetPlayspace() -> fort_playspace

Getting teams:
  creative_device.GetPlayspace().GetTeamCollection() -> fort_team_collection

Getting players:
  creative_device.GetPlayspace().GetPlayers() -> []player

Getting HUD controller:
  creative_device.GetPlayspace().GetHUDController() -> fort_hud_controller

Getting player UI:
  GetPlayerUI(player)<decides> -> player_ui

Getting vehicle from character:
  (fort_character).GetVehicle()<decides><transacts> -> fort_vehicle

Getting NPC behavior from agent:
  (agent).GetNPCBehavior()<decides> -> npc_behavior

Getting animation controller:
  (fort_character).GetPlayAnimationController()<decides> -> play_animation_controller
```
