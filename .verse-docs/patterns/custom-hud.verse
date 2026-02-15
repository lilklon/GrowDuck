using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /Verse.org/Simulation }
using { /Verse.org/Colors }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }

# ============================================================================
# Custom HUD Pattern - Per-player HUD with text and background
# ============================================================================
# Demonstrates:
#   1. Creating a canvas with canvas_slot
#   2. Adding text_block with background color_block using overlay
#   3. Adding widget to player_ui via GetPlayerUI
#   4. Updating text (remove old widget, create new one)
#   5. Per-player widget tracking with [player]widget map
# ============================================================================

# --- Localized text (required for all displayed strings) ---
HudTitleLabel<localizes>: message = "WAVE"
HudScoreLabel<localizes>(Score: int): message = "Score: {Score}"
HudTimerLabel<localizes>(Seconds: int): message = "Time: {Seconds}s"
HudDefaultLabel<localizes>: message = "Waiting..."

# ============================================================================
# HUD Manager Device
# ============================================================================

custom_hud_example := class(creative_device):

    # Editable references - wire these in UEFN
    @editable
    TriggerToShowHud: trigger_device = trigger_device{}

    # --- Per-player widget tracking ---
    # Store the active canvas per player so we can remove and replace it
    var PlayerWidgets: [player]canvas = map{}

    # --- Lifecycle ---

    OnBegin<override>()<suspends>: void =
        # Subscribe to trigger to show the HUD for whoever activates it
        TriggerToShowHud.TriggeredEvent.Subscribe(OnTriggerActivated)
        Print("[HUD] Ready")

    # =========================================================================
    # EVENT: Player activates trigger -> show their HUD
    # =========================================================================

    OnTriggerActivated(MaybeAgent: ?agent): void =
        if (Agent := MaybeAgent?):
            if (Player := player[Agent]):
                ShowHud(Player, 0)

    # =========================================================================
    # SHOW HUD - Build widget tree and add to player UI
    # =========================================================================

    ShowHud(InPlayer: player, Score: int): void =
        # --- Step 1: Remove existing widget if player already has one ---
        RemoveHud(InPlayer)

        # --- Step 2: Build the HUD widget tree ---
        #
        # Structure:
        #   canvas
        #     canvas_slot (anchored top-center)
        #       overlay
        #         overlay_slot -> color_block (dark background)
        #         overlay_slot -> text_block  (score text)

        # Background panel: semi-transparent dark rectangle
        Background := color_block:
            DefaultColor := color{R := 0.05, G := 0.05, B := 0.1}
            DefaultOpacity := 0.8
            DefaultDesiredSize := vector2{X := 300.0, Y := 60.0}

        # Score text displayed over the background
        ScoreText := text_block:
            DefaultText := HudScoreLabel(Score)
            DefaultTextColor := color{R := 1.0, G := 0.843, B := 0.0}

        # Layer text on top of background using overlay
        HudPanel := overlay:
            Slots := array:
                overlay_slot:
                    Widget := Background
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := ScoreText

        # --- Step 3: Wrap in canvas anchored to top-center of screen ---
        HudCanvas := canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors:
                        Minimum := vector2{X := 0.5, Y := 0.0}
                        Maximum := vector2{X := 0.5, Y := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.0}
                    Offsets := margin{Top := 20.0}
                    SizeToContent := true
                    Widget := HudPanel

        # --- Step 4: Add to player UI ---
        # InputMode.None means the player keeps game controls (no cursor)
        if (PlayerUI := GetPlayerUI[InPlayer]):
            PlayerUI.AddWidget(HudCanvas, player_ui_slot{InputMode := ui_input_mode.None})

            # Track this widget so we can remove it later
            if (set PlayerWidgets[InPlayer] = HudCanvas) {}
            Print("[HUD] Shown for player")

    # =========================================================================
    # REMOVE HUD - Clean up existing widget before rebuilding
    # =========================================================================

    RemoveHud(InPlayer: player): void =
        if (ExistingCanvas := PlayerWidgets[InPlayer]):
            if (PlayerUI := GetPlayerUI[InPlayer]):
                PlayerUI.RemoveWidget(ExistingCanvas)

            # Remove from tracking map (rebuild map without this player)
            var NewMap: [player]canvas = map{}
            for (K -> V : PlayerWidgets, K <> InPlayer):
                if (set NewMap[K] = V) {}
            set PlayerWidgets = NewMap
            Print("[HUD] Removed old widget for player")

    # =========================================================================
    # UPDATE HUD - Remove old widget, build new one with updated data
    # =========================================================================
    # Verse UI widgets are immutable once created. To change displayed text
    # you must remove the old widget and create a new one.

    UpdateScore(InPlayer: player, NewScore: int): void =
        ShowHud(InPlayer, NewScore)

    # =========================================================================
    # MULTI-SLOT CANVAS EXAMPLE
    # =========================================================================
    # Shows how to place multiple elements at different screen positions.

    ShowMultiSlotHud(InPlayer: player, Score: int, TimeRemaining: int): void =
        RemoveHud(InPlayer)

        # --- Top-center: Score display ---
        ScorePanel := overlay:
            Slots := array:
                overlay_slot:
                    Widget := color_block:
                        DefaultColor := color{R := 0.05, G := 0.05, B := 0.1}
                        DefaultOpacity := 0.8
                        DefaultDesiredSize := vector2{X := 200.0, Y := 50.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := text_block:
                        DefaultText := HudScoreLabel(Score)
                        DefaultTextColor := color{R := 1.0, G := 1.0, B := 1.0}

        # --- Top-right: Timer display ---
        TimerPanel := overlay:
            Slots := array:
                overlay_slot:
                    Widget := color_block:
                        DefaultColor := color{R := 0.1, G := 0.0, B := 0.0}
                        DefaultOpacity := 0.75
                        DefaultDesiredSize := vector2{X := 160.0, Y := 40.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := text_block:
                        DefaultText := HudTimerLabel(TimeRemaining)
                        DefaultTextColor := color{R := 1.0, G := 0.3, B := 0.3}

        # --- Canvas with multiple slots at different anchors ---
        HudCanvas := canvas:
            Slots := array:
                # Slot 1: Score at top-center
                canvas_slot:
                    Anchors := anchors:
                        Minimum := vector2{X := 0.5, Y := 0.0}
                        Maximum := vector2{X := 0.5, Y := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.0}
                    Offsets := margin{Top := 20.0}
                    SizeToContent := true
                    Widget := ScorePanel
                # Slot 2: Timer at top-right
                canvas_slot:
                    Anchors := anchors:
                        Minimum := vector2{X := 1.0, Y := 0.0}
                        Maximum := vector2{X := 1.0, Y := 0.0}
                    Alignment := vector2{X := 1.0, Y := 0.0}
                    Offsets := margin{Right := 20.0, Top := 20.0}
                    SizeToContent := true
                    Widget := TimerPanel

        if (PlayerUI := GetPlayerUI[InPlayer]):
            PlayerUI.AddWidget(HudCanvas, player_ui_slot{InputMode := ui_input_mode.None})
            if (set PlayerWidgets[InPlayer] = HudCanvas) {}

    # =========================================================================
    # PERIODIC UPDATE LOOP - Update HUD every second
    # =========================================================================
    # Call this from OnBegin or spawn it when the game starts.

    RunScoreUpdateLoop(InPlayer: player)<suspends>: void =
        var CurrentScore: int = 0
        loop:
            Sleep(1.0)
            set CurrentScore += 10
            UpdateScore(InPlayer, CurrentScore)
