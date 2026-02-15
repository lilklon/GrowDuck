using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /Verse.org/Simulation }
using { /Verse.org/Colors }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }

# ============================================================================
# Interactive UI Patterns - Buttons, sliders, layouts, and cursor mode
# ============================================================================
# Demonstrates:
#   1. Creating button_loud, button_regular, button_quiet
#   2. Handling button OnClick() with widget_message parameter
#   3. Getting Player and Source from widget_message
#   4. Using stack_box for vertical/horizontal layout
#   5. Using player_ui_slot with InputMode := ui_input_mode.All (cursor mode)
#   6. slider_regular with OnValueChanged()
#   7. Closure-class pattern for button click handlers with context
# ============================================================================

# --- Localized messages ---
MenuTitle<localizes>: message = "SETTINGS"
StartButtonLabel<localizes>: message = "START GAME"
ReadyButtonLabel<localizes>: message = "READY UP"
CancelButtonLabel<localizes>: message = "CANCEL"
VolumeLabel<localizes>: message = "Volume"
DifficultyLabel<localizes>: message = "Difficulty"
EasyLabel<localizes>: message = "Easy"
NormalLabel<localizes>: message = "Normal"
HardLabel<localizes>: message = "Hard"
SpeedLabel<localizes>(Value: float): message = "Speed: {Value}"
CloseLabel<localizes>: message = "CLOSE"
ConfirmLabel<localizes>: message = "CONFIRM"
OptionLabel<localizes>(Name: string): message = "{Name}"

# ============================================================================
# Interactive UI Device
# ============================================================================

interactive_ui_example := class(creative_device):

    # --- Editable references ---
    @editable
    OpenMenuTrigger: trigger_device = trigger_device{}

    # --- Per-player UI tracking ---
    var PlayerMenuWidgets: [player]canvas = map{}

    # --- Per-player state ---
    var PlayerVolume: [player]float = map{}
    var PlayerDifficulty: [player]string = map{}

    # =========================================================================
    # LIFECYCLE
    # =========================================================================

    OnBegin<override>()<suspends>: void =
        OpenMenuTrigger.TriggeredEvent.Subscribe(OnOpenMenu)
        Print("[InteractiveUI] Ready")
        Sleep(Inf)

    OnOpenMenu(MaybeAgent: ?agent): void =
        if (Agent := MaybeAgent?):
            if (InPlayer := player[Agent]):
                ShowMainMenu(InPlayer)

    # =========================================================================
    # PATTERN 1+2: Button types and OnClick handling
    # =========================================================================
    # UEFN provides three button styles:
    #   button_loud    - High emphasis (primary action)
    #   button_regular - Medium emphasis (secondary action)
    #   button_quiet   - Low emphasis (tertiary/cancel)
    #
    # All three share the same OnClick() subscribable event.
    # OnClick() passes widget_message to the callback.

    ShowMainMenu(InPlayer: player): void =
        # Remove existing menu if open
        CloseMenu(InPlayer)

        # --- Create buttons ---
        StartButton := button_loud:
            DefaultText := StartButtonLabel

        ReadyButton := button_regular:
            DefaultText := ReadyButtonLabel

        CancelButton := button_quiet:
            DefaultText := CancelButtonLabel

        # --- Subscribe to OnClick events ---
        # Each button's OnClick() passes a widget_message to the handler.
        StartHandler := menu_button_handler{
            Action := "start",
            Player := InPlayer,
            Owner := Self
        }
        StartButton.OnClick().Subscribe(StartHandler.HandleClick)

        ReadyHandler := menu_button_handler{
            Action := "ready",
            Player := InPlayer,
            Owner := Self
        }
        ReadyButton.OnClick().Subscribe(ReadyHandler.HandleClick)

        CancelHandler := menu_button_handler{
            Action := "cancel",
            Player := InPlayer,
            Owner := Self
        }
        CancelButton.OnClick().Subscribe(CancelHandler.HandleClick)

        # --- PATTERN 6: Slider ---
        VolumeSlider := slider_regular:
            DefaultValue := 0.75
            DefaultMinValue := 0.0
            DefaultMaxValue := 1.0

        VolumeSliderHandler := slider_change_handler{
            SettingName := "volume",
            Player := InPlayer,
            Owner := Self
        }
        VolumeSlider.OnValueChanged().Subscribe(VolumeSliderHandler.HandleChange)

        # Volume label
        VolumeLabelText := text_block:
            DefaultText := VolumeLabel
            DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}

        # --- PATTERN 4: stack_box layouts ---
        # Vertical layout for the menu
        VolumeRow := MakeHorizontalStack(
            array{VolumeLabelText, VolumeSlider},
            16.0
        )

        # Title text
        TitleText := text_block:
            DefaultText := MenuTitle
            DefaultTextColor := color{R := 1.0, G := 0.843, B := 0.0}

        # Horizontal row of buttons
        ButtonRow := MakeHorizontalStack(
            array{StartButton, ReadyButton, CancelButton},
            12.0
        )

        # Everything stacked vertically
        MenuContent := MakeVerticalStack(
            array{TitleText, VolumeRow, ButtonRow},
            16.0
        )

        # Background panel
        Background := color_block:
            DefaultColor := color{R := 0.05, G := 0.05, B := 0.1}
            DefaultOpacity := 0.9
            DefaultDesiredSize := vector2{X := 500.0, Y := 400.0}

        # Layer content over background
        MenuPanel := overlay:
            Slots := array:
                overlay_slot:
                    Widget := Background
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := MenuContent

        # Wrap in canvas (centered on screen)
        MenuCanvas := canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors:
                        Minimum := vector2{X := 0.5, Y := 0.5}
                        Maximum := vector2{X := 0.5, Y := 0.5}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := MenuPanel

        # --- PATTERN 5: Cursor mode ---
        # InputMode := ui_input_mode.All gives the player a mouse cursor
        # so they can click buttons and interact with sliders.
        # Use ui_input_mode.None for passive HUD elements.
        if (PlayerUI := GetPlayerUI[InPlayer]):
            PlayerUI.AddWidget(MenuCanvas, player_ui_slot:
                InputMode := ui_input_mode.All
            )
            if (set PlayerMenuWidgets[InPlayer] = MenuCanvas) {}
            Print("[InteractiveUI] Menu opened (cursor mode)")

    # =========================================================================
    # CLOSE MENU - Remove widget and restore game controls
    # =========================================================================

    CloseMenu(InPlayer: player): void =
        if (ExistingCanvas := PlayerMenuWidgets[InPlayer]):
            if (PlayerUI := GetPlayerUI[InPlayer]):
                PlayerUI.RemoveWidget(ExistingCanvas)
            # Rebuild map without this player
            var NewMap: [player]canvas = map{}
            for (K -> V : PlayerMenuWidgets, K <> InPlayer):
                if (set NewMap[K] = V) {}
            set PlayerMenuWidgets = NewMap
            Print("[InteractiveUI] Menu closed (cursor released)")

    # =========================================================================
    # PATTERN 2+3: Handling button click with widget_message
    # =========================================================================
    # widget_message contains:
    #   .Player - the player who clicked (type: player)
    #   .Source - the widget that was clicked (type: widget)

    HandleButtonAction(Action: string, InPlayer: player, Message: widget_message): void =
        # Extract the player who actually clicked from the message
        ClickingPlayer := Message.Player
        ClickedWidget := Message.Source

        Print("[InteractiveUI] Button '{Action}' clicked by player")

        case (Action):
            "start" =>
                Print("[InteractiveUI] Starting game!")
                CloseMenu(InPlayer)
            "ready" =>
                Print("[InteractiveUI] Player readied up!")
            "cancel" =>
                Print("[InteractiveUI] Cancelled - closing menu")
                CloseMenu(InPlayer)
            _ =>
                Print("[InteractiveUI] Unknown action: {Action}")

    # =========================================================================
    # PATTERN 6: Handling slider value changes
    # =========================================================================

    HandleSliderChange(SettingName: string, InPlayer: player, Value: float): void =
        Print("[InteractiveUI] Slider '{SettingName}' changed to {Value}")

        case (SettingName):
            "volume" =>
                if (set PlayerVolume[InPlayer] = Value) {}
                Print("[InteractiveUI] Volume set to {Value}")
            "difficulty" =>
                Print("[InteractiveUI] Difficulty adjusted")
            _ =>
                Print("[InteractiveUI] Unknown setting: {SettingName}")

    # =========================================================================
    # PATTERN 4: stack_box layout helpers
    # =========================================================================
    # stack_box arranges child widgets in a line (horizontal or vertical).
    # Each child gets a stack_box_slot with Padding for spacing.

    # Horizontal layout
    MakeHorizontalStack(Widgets: []widget, Gap: float): stack_box =
        HalfGap := Gap / 2.0
        stack_box:
            Orientation := orientation.Horizontal
            Slots := for (W : Widgets):
                stack_box_slot:
                    Widget := W
                    Padding := margin{Left := HalfGap, Right := HalfGap}

    # Vertical layout
    MakeVerticalStack(Widgets: []widget, Gap: float): stack_box =
        HalfGap := Gap / 2.0
        stack_box:
            Orientation := orientation.Vertical
            Slots := for (W : Widgets):
                stack_box_slot:
                    Widget := W
                    Padding := margin{Top := HalfGap, Bottom := HalfGap}

    # =========================================================================
    # ADVANCED: Multi-option selector using buttons
    # =========================================================================
    # Creates a row of buttons where clicking one selects that option.

    ShowDifficultySelector(InPlayer: player): void =
        Options := array{"Easy", "Normal", "Hard"}
        Labels := array{EasyLabel, NormalLabel, HardLabel}

        Buttons := for (I := 0..Options.Length - 1):
            if (Opt := Options[I], Label := Labels[I]):
                Btn := button_regular:
                    DefaultText := Label
                Handler := option_select_handler{
                    OptionValue := Opt,
                    Player := InPlayer,
                    Owner := Self
                }
                Btn.OnClick().Subscribe(Handler.HandleClick)
                widget[Btn]  # Explicit upcast to widget for the array

        SelectorRow := MakeHorizontalStack(Buttons, 8.0)

        SelectorCanvas := canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors:
                        Minimum := vector2{X := 0.5, Y := 0.5}
                        Maximum := vector2{X := 0.5, Y := 0.5}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := SelectorRow

        if (PlayerUI := GetPlayerUI[InPlayer]):
            PlayerUI.AddWidget(SelectorCanvas, player_ui_slot:
                InputMode := ui_input_mode.All
            )

    HandleOptionSelected(OptionValue: string, InPlayer: player): void =
        if (set PlayerDifficulty[InPlayer] = OptionValue) {}
        Print("[InteractiveUI] Player selected difficulty: {OptionValue}")

    # =========================================================================
    # ADVANCED: Custom button with overlay visuals
    # =========================================================================
    # For full control over button appearance, use a generic `button` widget
    # with a custom visual tree in button_slot.

    MakeCustomButton(Label: message, BgColor: color, TextColor: color, Width: float, Height: float): button =
        ButtonVisual := overlay:
            Slots := array:
                overlay_slot:
                    Widget := color_block:
                        DefaultColor := BgColor
                        DefaultDesiredSize := vector2{X := Width, Y := Height}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := text_block:
                        DefaultText := Label
                        DefaultTextColor := TextColor
        button:
            Slot := button_slot:
                Widget := ButtonVisual

# ============================================================================
# Closure Handler Classes
# ============================================================================
# Verse has no closures/lambdas. Use small handler classes that capture
# the context needed by the callback. Pass the handler's method to Subscribe.

# --- Button click handler with action context ---
menu_button_handler := class:
    Action: string
    Player: player
    Owner: interactive_ui_example

    HandleClick(Message: widget_message): void =
        Owner.HandleButtonAction(Action, Player, Message)

# --- Option selector handler ---
option_select_handler := class:
    OptionValue: string
    Player: player
    Owner: interactive_ui_example

    HandleClick(Message: widget_message): void =
        Owner.HandleOptionSelected(OptionValue, Player)

# --- Slider change handler ---
slider_change_handler := class:
    SettingName: string
    Player: player
    Owner: interactive_ui_example

    HandleChange(Value: float): void =
        Owner.HandleSliderChange(SettingName, Player, Value)
