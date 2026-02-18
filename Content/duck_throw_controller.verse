# Duck Throw Controller — input handler for aim (right click) and throw (left click)
#
# Right click press: tells trail manager to start aim on the head duck
# Right click release: tells trail manager to stop aim (duck returns to trail)
# Left click while aimed: throws the duck along a parabolic arc
#
# EDITOR SETUP:
# 1. Place this device in your level
# 2. Wire TrailManager reference to your duck_trail_manager device
# 3. Place two input_trigger_devices:
#    - AimInput → set Input Action to "Secondary Fire" (right click)
#    - ThrowInput → set Input Action to "Primary Fire" (left click)
# 4. Wire both to this device

using { /Fortnite.com/Devices }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

duck_throw_controller := class(creative_device):

    @editable
    TrailManager : duck_trail_manager = duck_trail_manager{}

    @editable
    AimInput : input_trigger_device = input_trigger_device{}

    @editable
    ThrowInput : input_trigger_device = input_trigger_device{}

    # Tracks which players are currently aiming (key exists = aiming)
    var PlayersAiming : [agent]logic = map{}

    OnBegin<override>()<suspends> : void =
        Playspace := Self.GetPlayspace()
        for (Player : Playspace.GetPlayers()):
            AimInput.Register(Player)
            ThrowInput.Register(Player)
        AimInput.PressedEvent.Subscribe(OnAimPress)
        AimInput.ReleasedEvent.Subscribe(OnAimRelease)
        ThrowInput.PressedEvent.Subscribe(OnThrowPress)
        Print("[ThrowController] Online — aim + throw inputs registered")

    OnAimPress(Player : agent) : void =
        Print("[TrailMovmnt] OnAimPress fired")
        if (PlayersAiming[Player]):
            Print("[TrailMovmnt] OnAimPress BLOCKED — already aiming")
        else:
            Print("[TrailMovmnt] OnAimPress — calling StartAim")
            AimResult := TrailManager.StartAim(Player)
            if (AimResult?):
                if (set PlayersAiming[Player] = true) {}
                Print("[TrailMovmnt] OnAimPress — StartAim succeeded")
            else:
                Print("[TrailMovmnt] OnAimPress — StartAim returned false")

    OnAimRelease(Player : agent, Duration : float) : void =
        Print("[TrailMovmnt] OnAimRelease fired, duration={Duration}")
        if (PlayersAiming[Player]):
            Print("[TrailMovmnt] OnAimRelease — calling StopAim")
            TrailManager.StopAim(Player)
            var NewMap : [agent]logic = map{}
            for (Key -> Value : PlayersAiming, Key <> Player):
                if (set NewMap[Key] = Value) {}
            set PlayersAiming = NewMap
            Print("[TrailMovmnt] OnAimRelease — player removed from PlayersAiming")
        else:
            Print("[TrailMovmnt] OnAimRelease BLOCKED — player not aiming")

    OnThrowPress(Player : agent) : void =
        Print("[TrailMovmnt] OnThrowPress fired")
        if (PlayersAiming[Player]):
            Print("[TrailMovmnt] OnThrowPress — player is aiming, calling ThrowDuck")
            TrailManager.ThrowDuck(Player)
            # Remove from PlayersAiming — duck is gone, no longer aiming
            var NewMap : [agent]logic = map{}
            for (Key -> Value : PlayersAiming, Key <> Player):
                if (set NewMap[Key] = Value) {}
            set PlayersAiming = NewMap
            Print("[TrailMovmnt] OnThrowPress — throw dispatched, player removed from PlayersAiming")
        else:
            Print("[TrailMovmnt] OnThrowPress BLOCKED — player not aiming")
