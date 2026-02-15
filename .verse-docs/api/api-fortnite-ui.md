# /Fortnite.com/UI - Fortnite UI Module

**Import:** `using { /Fortnite.com/UI }`

## Button Classes

| Class | Description |
|-------|-------------|
| `text_button_base` | Button with text message common base class |
| `button_loud` | Text button with big and loud styling |
| `button_regular` | Text button with normal styling |
| `button_quiet` | Text button with quiet styling |

---

## HUD Identifiers

### Creative HUD Identifiers
| Identifier | Description |
|------------|-------------|
| `creative_hud_identifier_all` | All creative HUD elements |
| `creative_hud_identifier_build_menu` | Build menu |
| `creative_hud_identifier_crafting_resources` | Crafting resources |
| `creative_hud_identifier_elimination_counter` | Elimination counter |
| `creative_hud_identifier_equipped_item` | Equipped item display |
| `creative_hud_identifier_experience_level` | Experience level |
| `creative_hud_identifier_experience_supercharged` | XP supercharged indicator |
| `creative_hud_identifier_experience_ui` | Experience UI |
| `creative_hud_identifier_health` | Health bar |
| `creative_hud_identifier_health_numbers` | Health numbers |
| `creative_hud_identifier_hud_info` | HUD info |
| `creative_hud_identifier_interaction_prompts` | Interaction prompts |
| `creative_hud_identifier_map_prompts` | Map prompts |
| `creative_hud_identifier_minimap` | Minimap |
| `creative_hud_identifier_pickup_stream` | Pickup stream |
| `creative_hud_identifier_player_count` | Player count |
| `creative_hud_identifier_player_inventory` | Player inventory |
| `creative_hud_identifier_round_info` | Round info |
| `creative_hud_identifier_round_timer` | Round timer |
| `creative_hud_identifier_shield_numbers` | Shield numbers |
| `creative_hud_identifier_shields` | Shields bar |
| `creative_hud_identifier_storm_notifications` | Storm notifications |
| `creative_hud_identifier_storm_timer` | Storm timer |
| `creative_hud_identifier_team_info` | Team info |

### Player HUD Identifiers
| Identifier | Description |
|------------|-------------|
| `player_hud_identifier_all` | All player HUD elements |

### World Resource Identifiers
| Identifier | Description |
|------------|-------------|
| `hud_identifier_world_resource_wood` | Wood resource |
| `hud_identifier_world_resource_stone` | Stone resource |
| `hud_identifier_world_resource_metal` | Metal resource |
| `hud_identifier_world_resource_permanite` | Permanite resource |
| `hud_identifier_world_resource_gold_currency` | Gold currency |
| `hud_identifier_world_resource_ingredient` | Ingredient resource |

### Visual Sound Effect Identifiers
| Identifier | Description |
|------------|-------------|
| `hud_identifier_visual_sound_effect_weapons` | Weapons sounds |
| `hud_identifier_visual_sound_effect_loot` | Loot sounds |
| `hud_identifier_visual_sound_effect_movement` | Movement sounds |
| `hud_identifier_visual_sound_effect_vehicle` | Vehicle sounds |
| `hud_identifier_visual_sound_effect_healing` | Healing sounds |
| `hud_identifier_visual_sound_effect_all` | All visual sound effects |

---

## Utility Classes

### `hud_element_identifier`
Used to identify a HUD element.

### `slider_regular`
Slider with a text value. Displays a slider, its progress bar and value.

### `text_block`
Text block widget. Displays text to the user.

---

## Interfaces

### `fort_hud_controller`
A HUD controller that allows for showing and hiding of HUD elements.

| Method | Description |
|--------|-------------|
| `ShowElements(Elements:[]hud_element_identifier):void` | Show HUD elements for all players |
| `HideElements(Elements:[]hud_element_identifier):void` | Hide HUD elements for all players |
| `ResetElementVisibility(Elements:[]hud_element_identifier):void` | Reset to default visibility for all |
| `ShowElementsForPlayer(Player:player, Elements:[]hud_element_identifier):void` | Show for specific player (overrides general rules) |
| `HideElementsForPlayer(Player:player, Elements:[]hud_element_identifier):void` | Hide for specific player (overrides general rules) |
| `ResetElementsForPlayer(Player:player, Elements:[]hud_element_identifier):void` | Clear player-specific rules |

---

## Extension Functions

| Function | Description |
|----------|-------------|
| `(Playspace:fort_playspace).GetHUDController():fort_hud_controller` | Get HUD controller from playspace |
| `(PlayerUI:player_ui).HideHUDElements(Elements:[]hud_element_identifier):void` | Hide HUD elements via player_ui |
| `(PlayerUI:player_ui).ShowHUDElements(Elements:[]hud_element_identifier):void` | Show HUD elements via player_ui |
| `(PlayerUI:player_ui).ResetHUDElementVisibility(Elements:[]hud_element_identifier):void` | Reset via player_ui |
