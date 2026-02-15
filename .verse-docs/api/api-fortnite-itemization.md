# /Fortnite.com/Itemization - Fortnite Itemization Module

**Import:** `using { /Fortnite.com/Itemization }`

This module provides Fortnite-specific inventory components built on top of the UnrealEngine.com/Itemization system.

## Base Class

### `fort_inventory_component`
Shared class for all Fortnite inventories with appropriate default UI and behavior.

## Specialized Inventory Components

| Component | Description |
|-----------|-------------|
| `fort_inventory_weapon_hotbar_component` | UEFN inventory for Fortnite weapons and gadgets |
| `fort_inventory_build_hotbar_component` | UEFN inventory for Fortnite build tools |
| `fort_inventory_harvest_tool_component` | UEFN inventory for the Fortnite harvest tool |
| `fort_inventory_trap_component` | UEFN inventory for the Fortnite trap slot |
| `fort_inventory_collectibles_component` | Inventory for Fortnite collectibles |
| `fort_inventory_resources_component` | Inventory for Fortnite resources |
| `fort_inventory_ammo_component` | Inventory for Fortnite ammo |
| `fort_inventory_currencies_component` | Inventory for Fortnite currencies |

## Item Category Sub-modules

The module includes season-specific and themed item collections including:

**Chapter 1:** CH1S1 through CH1S9, CH1SX
**Chapter 2:** CH2S1 through CH2S5
**Other Chapters:** CH4S1, CH6MS2, CH7S1
**Themed:** AbsoluteDoom, Ballistic, CreativeItems, Cubed, Flipped, FortniteOG, Hunters, Invasion, LastResort, Lawless, MEGA, MythsAndMortals, Paradise, PreSeason, Primal, Rebellion, ShockNAwesome, Super, Underground, Vibin, Wilds, Wrecked

### `FortniteItemCategories`
Central module organizing item categories.
