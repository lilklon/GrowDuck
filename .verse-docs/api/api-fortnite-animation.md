# /Fortnite.com/Animation - Animation Module

**Import:** `using { /Fortnite.com/Animation/PlayAnimation }`

This module is a container for animation-related functionality.

## Sub-module: PlayAnimation

### Classes

#### `play_animation_instance`
An animation instance created from `play_animation_controller.Play` that can be queried and manipulated.

### Interfaces

#### `play_animation_controller`
An interface for playing an animation on an object.

### Enumerations

#### `play_animation_result`
Result of a PlayAndAwait request.

#### `play_animation_state`
The potential states of a play animation instance.

### Extension Functions

| Function | Description |
|----------|-------------|
| `(InCharacter:fort_character).GetPlayAnimationController()<decides>:play_animation_controller` | Get animation controller from character |
