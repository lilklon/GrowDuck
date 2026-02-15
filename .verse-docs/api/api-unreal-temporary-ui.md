# /UnrealEngine.com/Temporary/UI - UI Widget Module

**Import:** `using { /UnrealEngine.com/Temporary/UI }`

This module provides the widget framework for building custom player UIs.
A custom UI is per-player: only that player can see their widgets.

---

## Core Classes

### `player_ui`

The main interface for adding and removing widgets to a player's screen.

| Method | Description |
|--------|-------------|
| `AddWidget(Widget:widget):void` | Add widget to player's screen |
| `AddWidget(Widget:widget, Slot:player_ui_slot):void` | Add widget with configuration (input mode) |
| `RemoveWidget(Widget:widget):void` | Remove widget from player's screen |

### `player_ui_slot`

Configuration for how a widget is added to the player's UI.

```verse
# No cursor (display only):
player_ui_slot{}
player_ui_slot{InputMode := ui_input_mode.None}

# With cursor (interactive buttons/sliders):
player_ui_slot{InputMode := ui_input_mode.All}
```

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `InputMode` | `ui_input_mode` | `ui_input_mode.None` | Controls whether player gets a cursor |

### `widget`

Base class for all UI elements. Cannot be instantiated directly.

### `widget_message`

Payload for interactive widget events (button clicks, slider changes).

| Field | Type | Description |
|-------|------|-------------|
| `Player` | `player` | The player who interacted |
| `Source` | `widget` | The widget that was interacted with (cast to specific type) |

---

## Functions

### `GetPlayerUI`

```verse
GetPlayerUI(Player:player)<decides>:player_ui
```

Returns the `player_ui` for a player. Failable — use in `if` context:

```verse
if (InPlayer := player[Agent], PlayerUI := GetPlayerUI[InPlayer]):
    PlayerUI.AddWidget(MyWidget)
```

### `MakeCanvasSlot`

```verse
MakeCanvasSlot(Widget:widget, Position:vector2, Size:vector2):canvas_slot
```

Convenience function to create a canvas_slot with fixed position and size.

---

## Container Widgets

### `canvas`

Root container widget. Represents the full screen. Children are positioned via `canvas_slot`.

| Field | Type | Description |
|-------|------|-------------|
| `Slots` | `[]canvas_slot` | Array of positioned child widgets |

```verse
MyCanvas := canvas:
    Slots := array:
        canvas_slot:
            Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.0}, Maximum := vector2{X := 0.5, Y := 0.0}}
            Alignment := vector2{X := 0.5, Y := 0.0}
            SizeToContent := true
            Widget := text_block{DefaultText := MyMessage}
```

### `canvas_slot`

Controls the position/size of a child within a `canvas`.

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `Anchors` | `anchors` | | Screen position as percentage (0.0-1.0) |
| `Offsets` | `margin` | | Pixel offset from anchor / size when SizeToContent=false |
| `Alignment` | `vector2` | `{X:=0.0, Y:=0.0}` | Pivot point of widget (0.0-1.0). 0.5,0.5 = centered |
| `SizeToContent` | `logic` | `true` | `true`: auto-size to content. `false`: use Offsets for size |
| `ZOrder` | `int` | `0` | Draw order (higher = on top) |
| `Widget` | `widget` | | The child widget |

**Anchor reference:**
- `{X:=0.0, Y:=0.0}` = top-left
- `{X:=0.5, Y:=0.0}` = top-center
- `{X:=1.0, Y:=0.0}` = top-right
- `{X:=0.5, Y:=0.5}` = center
- `{X:=0.0, Y:=1.0}` = bottom-left
- `{X:=0.5, Y:=1.0}` = bottom-center

### `anchors`

| Field | Type | Description |
|-------|------|-------------|
| `Minimum` | `vector2` | Top-left anchor point (0.0-1.0) |
| `Maximum` | `vector2` | Bottom-right anchor point (0.0-1.0) |

When Minimum = Maximum, the widget is anchored to a single point. When they differ, the widget stretches between them.

### `margin`

| Field | Type | Description |
|-------|------|-------------|
| `Top` | `float` | Top offset in pixels |
| `Left` | `float` | Left offset in pixels |
| `Bottom` | `float` | Bottom offset in pixels |
| `Right` | `float` | Right offset in pixels |

### `overlay`

Stacks children on top of each other (first = bottom, last = top). Useful for backgrounds behind text.

| Field | Type | Description |
|-------|------|-------------|
| `Slots` | `[]overlay_slot` | Array of stacked child widgets |

```verse
MyOverlay := overlay:
    Slots := array:
        overlay_slot:
            Widget := color_block:  # Background (bottom)
                DefaultColor := NamedColors.Black
                DefaultOpacity := 0.7
                DefaultDesiredSize := vector2{X := 200.0, Y := 50.0}
        overlay_slot:
            Widget := text_block{DefaultText := MyText}  # Text (top)
```

### `overlay_slot`

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `Widget` | `widget` | | The child widget |
| `HorizontalAlignment` | `horizontal_alignment` | `.Fill` | Horizontal positioning within overlay |
| `VerticalAlignment` | `vertical_alignment` | `.Fill` | Vertical positioning within overlay |
| `Padding` | `margin` | | Space around the widget |

### `stack_box`

Arranges children in a vertical or horizontal list.

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `Orientation` | `orientation` | | `.Vertical` or `.Horizontal` |
| `Slots` | `[]stack_box_slot` | | Array of child widgets |

```verse
MyStack := stack_box:
    Orientation := orientation.Vertical
    Slots := array:
        stack_box_slot:
            Widget := button_loud{DefaultText := Option1Text}
        stack_box_slot:
            Widget := button_regular{DefaultText := Option2Text}
```

### `stack_box_slot`

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `Widget` | `widget` | | The child widget |
| `HorizontalAlignment` | `horizontal_alignment` | `.Fill` | Horizontal positioning |
| `VerticalAlignment` | `vertical_alignment` | `.Fill` | Vertical positioning |
| `Padding` | `margin` | | Space around the widget |

---

## Display Widgets

### `text_block` (from `/Fortnite.com/UI`)

**Note:** `text_block` is in `/Fortnite.com/UI`, not this module. Import: `using { /Fortnite.com/UI }`

Displays localized text. Text MUST use `<localizes>` message type.

| Field | Type | Description |
|-------|------|-------------|
| `DefaultText` | `message` | The text to display (must be a `<localizes>` message) |
| `DefaultTextColor` | `color` | Text color |
| `DefaultShadowColor` | `color` | Shadow color |
| `DefaultShadowOffset` | `vector2` | Shadow offset |
| `DefaultJustification` | `text_justification` | `.Left`, `.Center`, `.Right` |
| `DefaultOverflowPolicy` | `text_overflow_policy` | `.Clip` or `.Ellipsis` |

| Method | Type | Description |
|--------|------|-------------|
| `SetText(InText:message):void` | | Update displayed text at runtime |
| `GetText():string` | | Get current text as string |

```verse
# Requires: using { /Fortnite.com/UI }
MyLabel<localizes> : message = "Score: 0"
MyTextWidget := text_block{DefaultText := MyLabel}
```

### `color_block`

Displays a solid color rectangle.

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `DefaultColor` | `color` | | The color (use `NamedColors.X` or `MakeColorFromSRGB()`) |
| `DefaultOpacity` | `float` | `1.0` | Opacity (0.0 = transparent, 1.0 = opaque) |
| `DefaultDesiredSize` | `vector2` | | Width/Height in pixels |

```verse
Background := color_block:
    DefaultColor := NamedColors.CornflowerBlue
    DefaultOpacity := 0.8
    DefaultDesiredSize := vector2{X := 256.0, Y := 64.0}
```

### `texture_block`

Displays a texture image.

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `DefaultImage` | `texture` | | The texture asset to display |
| `DefaultDesiredSize` | `vector2` | | Width/Height in pixels |

```verse
# Requires an @editable texture reference
@editable MyTexture : texture = texture{}
Icon := texture_block:
    DefaultImage := MyTexture
    DefaultDesiredSize := vector2{X := 64.0, Y := 64.0}
```

### `material_block`

Displays a material.

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `DefaultMaterial` | `material` | | The material to display |
| `DefaultDesiredSize` | `vector2` | | Width/Height in pixels |

### `text_base`

Base class for text display widgets. `text_block` inherits from this.

---

## Interactive Widgets

### `button`

Generic button container with a single child slot. Fires `OnClick` event.

| Field | Type | Description |
|-------|------|-------------|
| `Slot` | `button_slot` | Single child widget slot |

| Method | Return | Description |
|--------|--------|-------------|
| `OnClick()` | `listenable(widget_message)` | Subscribe for click events |

**Note:** Only `button` and `slider_regular` are interactable. Requires `player_ui_slot{InputMode := ui_input_mode.All}` when adding to player_ui.

### `button_loud` / `button_regular` / `button_quiet` (from `/Fortnite.com/UI`)

**Note:** These are in `/Fortnite.com/UI`. Import: `using { /Fortnite.com/UI }`

Pre-styled text buttons (loud = big/bold, regular = normal, quiet = subtle).

| Field | Type | Description |
|-------|------|-------------|
| `DefaultText` | `message` | Button label (must be `<localizes>`) |

| Method | Return | Description |
|--------|--------|-------------|
| `OnClick()` | `listenable(widget_message)` | Subscribe for click events |
| `SetText(InText:message):void` | | Update button text |
| `GetText():string` | | Get current text |

```verse
# Requires: using { /Fortnite.com/UI }
BtnLabel<localizes> : message = "Click Me"
MyButton := button_loud{DefaultText := BtnLabel}
MyButton.OnClick().Subscribe(HandleClick)

HandleClick(Message : widget_message) : void =
    if (PlayerUI := GetPlayerUI[Message.Player]):
        if (ClickedBtn := text_button_base[Message.Source]):
            Print("Clicked: {ClickedBtn.GetText()}")
```

### `button_slot`

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `Widget` | `widget` | | The child widget |
| `HorizontalAlignment` | `horizontal_alignment` | `.Fill` | Horizontal alignment |
| `VerticalAlignment` | `vertical_alignment` | `.Fill` | Vertical alignment |
| `Padding` | `margin` | | Space around child |

### `slider_regular` (from `/Fortnite.com/UI`)

**Note:** In `/Fortnite.com/UI`. Import: `using { /Fortnite.com/UI }`

Range slider with text value display.

| Field | Type | Description |
|-------|------|-------------|
| `DefaultValue` | `float` | Initial slider position |
| `DefaultMinValue` | `float` | Minimum value |
| `DefaultMaxValue` | `float` | Maximum value |
| `DefaultStepSize` | `float` | Step increment (controller/keyboard only) |

| Method | Return | Description |
|--------|--------|-------------|
| `OnValueChanged()` | `listenable(widget_message)` | Subscribe for value change events |
| `GetValue():float` | | Get current slider value |
| `SetValue(Value:float):void` | | Set slider value |

```verse
MySlider := slider_regular:
    DefaultValue := 5.0
    DefaultMinValue := 0.0
    DefaultMaxValue := 10.0
    DefaultStepSize := 0.5

MySlider.OnValueChanged().Subscribe(HandleSliderChange)

HandleSliderChange(Message : widget_message) : void =
    if (Slider := slider_regular[Message.Source]):
        Print("Value: {Slider.GetValue()}")
```

---

## Enumerations

### `ui_input_mode`

| Value | Description |
|-------|-------------|
| `ui_input_mode.None` | No cursor, display only (default) |
| `ui_input_mode.All` | Player gets cursor, can interact with buttons/sliders |

### `orientation`

| Value | Description |
|-------|-------------|
| `orientation.Horizontal` | Left to right |
| `orientation.Vertical` | Top to bottom |

### `horizontal_alignment`

| Value | Description |
|-------|-------------|
| `horizontal_alignment.Left` | Align to left |
| `horizontal_alignment.Center` | Center horizontally |
| `horizontal_alignment.Right` | Align to right |
| `horizontal_alignment.Fill` | Stretch to fill |

### `vertical_alignment`

| Value | Description |
|-------|-------------|
| `vertical_alignment.Top` | Align to top |
| `vertical_alignment.Center` | Center vertically |
| `vertical_alignment.Bottom` | Align to bottom |
| `vertical_alignment.Fill` | Stretch to fill |

### `widget_visibility`

| Value | Description |
|-------|-------------|
| `widget_visibility.Visible` | Rendered and interactive |
| `widget_visibility.Collapsed` | Not rendered, takes no space |
| `widget_visibility.Hidden` | Not rendered, still takes space |

### `text_justification`

| Value | Description |
|-------|-------------|
| `text_justification.Left` | Left-aligned |
| `text_justification.Center` | Center-aligned |
| `text_justification.Right` | Right-aligned |

### `text_overflow_policy`

| Value | Description |
|-------|-------------|
| `text_overflow_policy.Clip` | Cut off text |
| `text_overflow_policy.Ellipsis` | Show ... for overflow |

### `image_tiling`

Tiling options for texture/material widgets.

---

## Complete Example: Add/Remove HUD Per Player

```verse
using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Colors }

example_hud_device := class(creative_device):

    @editable
    ToggleButton : button_device = button_device{}

    var PlayerWidgets : [player]?canvas = map{}

    WelcomeText<localizes> : message = "Welcome!"

    OnBegin<override>()<suspends> : void =
        ToggleButton.InteractedWithEvent.Subscribe(ToggleHUD)

    ToggleHUD(Agent : agent) : void =
        if (InPlayer := player[Agent], PlayerUI := GetPlayerUI[InPlayer]):
            if (Existing := PlayerWidgets[InPlayer]?):
                PlayerUI.RemoveWidget(Existing)
                if (set PlayerWidgets[InPlayer] = false) {}
            else:
                NewWidget := canvas:
                    Slots := array:
                        canvas_slot:
                            Anchors := anchors:
                                Minimum := vector2{X := 0.5, Y := 0.0}
                                Maximum := vector2{X := 0.5, Y := 0.0}
                            Alignment := vector2{X := 0.5, Y := 0.0}
                            SizeToContent := true
                            Widget := overlay:
                                Slots := array:
                                    overlay_slot:
                                        Widget := color_block:
                                            DefaultColor := NamedColors.Black
                                            DefaultOpacity := 0.7
                                            DefaultDesiredSize := vector2{X := 200.0, Y := 40.0}
                                    overlay_slot:
                                        Widget := text_block{DefaultText := WelcomeText}
                PlayerUI.AddWidget(NewWidget, player_ui_slot{InputMode := ui_input_mode.None})
                if (set PlayerWidgets[InPlayer] = option{NewWidget}) {}
```
