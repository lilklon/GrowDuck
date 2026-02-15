# /UnrealEngine.com/Itemization - Itemization Module

**Import:** `using { /UnrealEngine.com/Itemization }`

This module provides the core inventory component system for managing items.

## Result Classes

| Class | Description |
|-------|-------------|
| `add_item_result` | Returned when adding item to inventory |
| `remove_item_result` | Returned when removing item |
| `equip_item_result` | Returned when equipping item |
| `unequip_item_result` | Returned when unequipping item |
| `change_equipped_result` | Result of equipped status change |
| `change_inventory_result` | Result of inventory modification |
| `change_stack_size_result` | Result of stack size adjustment |
| `change_max_stack_size_result` | Result of max stack size change |

## Error Classes

| Class | Description |
|-------|-------------|
| `add_item_error` | Errors during item addition |
| `equip_item_error` | Errors during item equipping |
| `remove_item_error` | Errors during item removal |
| `unequip_item_error` | Errors during item unequipping |

## Event Classes

| Class | Description |
|-------|-------------|
| `find_inventory_event` | First pass to find best inventory for item (sent downwards) |
| `add_item_query_event` | Veto inventory choices (sent upwards) |
| `remove_item_query_event` | Query for item removal |
| `equip_item_query_event` | Query for item equipping |
| `unequip_item_query_event` | Query for item unequipping |

## Core Component Classes

### `inventory_component`
Holds items. Controls which items enter/exit and determines equipment eligibility.

### `item_component`
Anything using this component should be considered an item. Required for inventory interaction.

### `item_details_component`
Stores item details.

### `item_icon_component`
Stores item icon data.

### `item_category`
Used to classify items.

## Interfaces

### `has_item_merge_rules`
Item Merge Rules Interface. Implemented by components that want to participate in item mergeability checks.

## Extension Functions

| Function | Description |
|----------|-------------|
| `(Inv:inventory_component).CanAddItem(Item:item_component)<decides>:void` | Check if item can be added |
| `(Item:item_component).CanEquip()<decides>:void` | Check if item can be equipped |
| `(Inv:inventory_component).CanRemoveItem(Item:item_component)<decides>:void` | Check if item can be removed |
| `(Item:item_component).CanUnequip()<decides>:void` | Check if item can be unequipped |
