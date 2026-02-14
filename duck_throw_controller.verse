# Duck Throw Controller — handles aim (cock) and release for duck throwing
#
# On left click: peeks the head duck from the player's trail (duck stays in chain),
# pauses its follow movement via IsBeingAimed, then animates the duck to the
# player's hand via per-frame interpolation.
# On release: cancels the aim — duck resumes following its trail position.
#
# EDITOR SETUP:
# 1. Place this device in your level
# 2. Wire TrailManager reference to your duck_trail_manager device
# 3. Place an input_trigger_device, set its Input Action to "Primary Fire"
# 4. Wire PrimaryFireInput to that input_trigger_device
# 5. Tune HandOffset values and WindupDuration to match your character model

using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

throw_phase := enum:
    Idle
    WindingUp
    Holding

duck_throw_controller := class(creative_device):

    @editable
    TrailManager : duck_trail_manager = duck_trail_manager{}

    # Input trigger device — set to Primary Fire in editor
    @editable
    PrimaryFireInput : input_trigger_device = input_trigger_device{}

    # Seconds from click to duck arriving in hand
    @editable
    WindupDuration : float = 0.4

    # Offset right of character center (character's local right axis)
    @editable
    HandOffsetRight : float = 40.0

    # Offset forward of character center (character's local forward axis)
    @editable
    HandOffsetForward : float = 30.0

    # Offset above character root
    @editable
    HandOffsetUp : float = 80.0

    # Per-player throw state
    var PlayerPhases : [agent]throw_phase = map{}
    var PlayerHeldDucks : [agent]duck = map{}

    OnBegin<override>()<suspends> : void =
        # Register all players with the input trigger device
        Playspace := Self.GetPlayspace()
        for (Player : Playspace.GetPlayers()):
            PrimaryFireInput.Register(Player)
        # Subscribe to press and release events
        PrimaryFireInput.PressedEvent.Subscribe(OnLeftClick)
        PrimaryFireInput.ReleasedEvent.Subscribe(OnLeftRelease)
        Print("[ThrowController] Online")

    # Called each time a player left-clicks (primary fire) — starts aim
    OnLeftClick(Player : agent) : void =
        # If player has a phase and it's not Idle, bail (already winding up or holding)
        if (Phase := PlayerPhases[Player], Phase <> throw_phase.Idle):
            Print("[ThrowController] Player already in throw state — ignoring click")
        else:
            # Peek head duck — stays in the trail chain, just pauses its follow movement
            MaybeDuck := TrailManager.PeekHeadDuck(Player)
            if (Duck := MaybeDuck?):
                if (set PlayerPhases[Player] = throw_phase.WindingUp) {}
                if (set PlayerHeldDucks[Player] = Duck) {}
                # Pause the duck's follow loop — throw controller takes over positioning
                set Duck.AimCancelled = false
                set Duck.IsBeingAimed = true
                spawn{AnimateDuckToHand(Player, Duck)}
                Print("[ThrowController] Aim started — animating duck to hand")

    # Called each time a player releases left-click — signals aim cancel.
    # Actual cleanup happens in AnimateDuckToHand after the return animation.
    OnLeftRelease(Player : agent, Duration : float) : void =
        if (Phase := PlayerPhases[Player], Phase <> throw_phase.Idle):
            if (Duck := PlayerHeldDucks[Player]):
                # Signal cancel — AnimateDuckToHand will detect and handle return
                set Duck.AimCancelled = true
            Print("[ThrowController] Aim released — returning duck to trail")

    # Interpolate duck from its current position to the player's hand,
    # then hold it there tracking the hand each frame.
    # On cancel (AimCancelled flag): animates duck back to its start position,
    # then clears flags so the follow loop resumes control.
    AnimateDuckToHand(Player : agent, Duck : duck)<suspends> : void =
        if (FortChar := Player.GetFortCharacter[]):
            # Capture start transform — duck returns here on cancel
            StartPos := Duck.Init.Prop.GetTransform().Translation
            StartRot := Duck.Init.Prop.GetTransform().Rotation

            # Wind-up phase: per-frame interpolation toward the hand
            # We recalculate the target each frame so the duck converges on the
            # hand even if the player moves during the wind-up
            DeltaTime := 0.0166666667  # ~60fps
            var Elapsed : float = 0.0
            loop:
                # Bail if aim was cancelled
                if (Duck.AimCancelled?):
                    break

                if (Elapsed >= WindupDuration):
                    break

                CharTransform := FortChar.GetTransform()
                HandTarget := CalculateHandPosition(CharTransform.Translation, CharTransform.Rotation)
                Progress := Elapsed / WindupDuration
                LerpedPos := Lerp(StartPos, HandTarget, Progress)

                # Slerp has <decides> effect — use [] and fall back to StartRot on failure
                var LerpedRot : rotation = StartRot
                if (NewRot := Slerp[StartRot, CharTransform.Rotation, Progress]):
                    set LerpedRot = NewRot

                if (Duck.Init.Prop.TeleportTo[LerpedPos, LerpedRot]) {}

                Sleep(DeltaTime)
                set Elapsed += DeltaTime

            # Only enter hold phase if not cancelled (windup completed normally)
            if (Duck.AimCancelled?) {}
            else:
                # Snap to final hand position
                FinalTransform := FortChar.GetTransform()
                FinalHandPos := CalculateHandPosition(FinalTransform.Translation, FinalTransform.Rotation)
                if (Duck.Init.Prop.TeleportTo[FinalHandPos, FinalTransform.Rotation]) {}

                if (set PlayerPhases[Player] = throw_phase.Holding) {}
                Print("[ThrowController] Duck in hand — now tracking")

                # Holding phase: track hand position each frame until aim cancelled
                loop:
                    if (Duck.AimCancelled?):
                        break
                    CharTransform2 := FortChar.GetTransform()
                    HandPos := CalculateHandPosition(CharTransform2.Translation, CharTransform2.Rotation)
                    if (Duck.Init.Prop.TeleportTo[HandPos, CharTransform2.Rotation]) {}
                    Sleep(DeltaTime)

            # Return animation — fly duck back to where it was before aim started.
            # IsBeingAimed stays true during this so the follow loop doesn't conflict.
            CurrentRot := Duck.Init.Prop.GetTransform().Rotation
            Duck.Init.Prop.MoveTo(StartPos, CurrentRot, 0.3)

            # All clear — release duck back to follow loop
            set Duck.IsBeingAimed = false
            set Duck.AimCancelled = false
            if (set PlayerPhases[Player] = throw_phase.Idle) {}
            var NewHeld : [agent]duck = map{}
            for (Key -> Value : PlayerHeldDucks, Key <> Player):
                if (set NewHeld[Key] = Value) {}
            set PlayerHeldDucks = NewHeld
            Print("[ThrowController] Duck returned to trail — following resumed")

    # Compute the world-space hand position from character position + rotation
    CalculateHandPosition(CharPos : vector3, CharRot : rotation) : vector3 =
        ForwardDir := CharRot.GetLocalForward() * HandOffsetForward
        RightDir := CharRot.GetLocalRight() * HandOffsetRight
        UpOffset := vector3{X := 0.0, Y := 0.0, Z := HandOffsetUp}
        CharPos + ForwardDir + RightDir + UpOffset
