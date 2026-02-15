# /Verse.org/SceneGraph - Scene Graph Module

**Import:** `using { /Verse.org/SceneGraph }`

## Sub-modules
- KeyframedMovement
- CollisionChannels
- CollisionProfiles

---

## Core Entity Classes

### `entity`
Base object in SceneGraph. Hierarchical; supports components and child entities.

### `component`
Base class for authoring logic/data in SceneGraph. Requires `<final_super>` designation. Only a single instance per subclass group per entity is allowed.

**Component Lifecycle Phases:**
1. `OnAddedToScene` - Component added to scene
2. `OnBeginSimulation` - Simulation begins
3. `OnSimulate` - Main simulation (suspends)
4. `OnEndSimulation` - Simulation ending
5. `OnRemovingFromScene` - Removing from scene

### `entity_prefab`
Reference type to editor-defined prefab. Only generated digest code should reference this.

### `entity_origin`
Class to provide alternative origin to transform_component as an entity.

### `tick_events`
Describes discrete phases of frame update; subscribe to run code before/after physics.

### `execution_listenable`
Subscribe to DeltaTime-based callback from component TickEvents phases.

---

## Interactable Components

| Class | Description |
|-------|-------------|
| `basic_interactable_component` | An interactable component with a composable feature set |
| `interactable_component` | Used to handle general interaction |
| `interactable_cooldown` | Used to set a cooldown when interacted |
| `interactable_cooldown_per_agent` | Used to set a cooldown per agent when interacted |
| `interactable_duration` | Used to set an interaction duration |
| `interactable_success_limit` | Used to set a limit of times to interact |

---

## Light Components

| Class | Description |
|-------|-------------|
| `light_component` | Base class for light components. Requires `transform_component` on entity |
| `capsule_light_component` | Emits light in all directions from a capsule shaped source with radius and length |
| `directional_light_component` | Simulates light from infinitely far away; ideal for sunlight |
| `rect_light_component` | Emits light from a rectangular plane with specified width and height |
| `sphere_light_component` | Emits light in all directions from a spherical source with specified radius |
| `spot_light_component` | Emits light from a single point in cone shape with inner/outer cone angles |

**Note:** Only one light_component instance per entity; use multiple entities for multiple lights.

---

## Rendering and Physics Components

| Class | Description |
|-------|-------------|
| `mesh_component` | Renders a mesh at entity location; represents foliage, movers, procedural buildings |
| `particle_system_component` | Spawns particle system at entity location; simulates while in scene |
| `sound_component` | Audio component |
| `tag_component` | Adds tags to entity; queried via FindDescendantEntitiesWithTag/FindAncestorEntitiesWithTag |
| `transform_component` | Stores transforms for an entity, used to position the entity |

---

## Collision System

### Classes

| Class | Description |
|-------|-------------|
| `collision_volume` | Represent collision shapes of meshes; detected by Overlap/Sweep queries |
| `collision_element` | Base class for single-volume collision with profile/material; query returns element |
| `collision_capsule` | Collision capsule aligned along Z axis |
| `collision_sphere` | Collision sphere |
| `collision_point` | Collision point |
| `collision_box` | Axis-aligned collision box |
| `collision_channel` | Part of collision_profile; determines how volumes interact |
| `collision_profile` | Determines volume interaction for Overlap/Sweep queries |
| `float_range` | Range with minimum/maximum; min must be <= max to be valid |
| `overlap_hit` | Results of overlap query; one per volume intersection in SourceVolumes |
| `sweep_hit` | Results of sweep query; one per volume intersection in SourceVolumes |

### Enumerations

| Enum | Description |
|------|-------------|
| `collision_interaction` | Specifies how a collision volume pair should interact |

---

## Interfaces

| Interface | Description |
|-----------|-------------|
| `scene_event` | An event which can be sent through the scene graph |
| `origin` | Interface to provide alternative origin to entity, defaulted to parent |
