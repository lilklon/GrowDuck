# Duck Throw Controller — pure input handler for aim press/release
#
# On press: tells trail manager to start aim on the head duck
# On release: tells trail manager to stop aim
# All duck behavior is handled by the duck itself.
#
# EDITOR SETUP:
# 1. Place this device in your level
# 2. Wire TrailManager reference to your duck_trail_manager device
# 3. Place an input_trigger_device, set its Input Action to "Primary Fire"
# 4. Wire PrimaryFireInput to that input_trigger_device

using { /Fortnite.com/Devices }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

duck_throw_controller := class(creative_device):

    @editable
    TrailManager : duck_trail_manager = duck_trail_manager{}

    @editable
    PrimaryFireInput : input_trigger_device = input_trigger_device{}

    # Tracks which players are currently aiming (key exists = aiming)
    var PlayersAiming : [agent]logic = map{}

    OnBegin<override>()<suspends> : void =
        Playspace := Self.GetPlayspace()
        for (Player : Playspace.GetPlayers()):
            PrimaryFireInput.Register(Player)
        PrimaryFireInput.PressedEvent.Subscribe(OnPress)
        PrimaryFireInput.ReleasedEvent.Subscribe(OnRelease)
        Print("[ThrowController] Online")

    OnPress(Player : agent) : void =
        Print("[TrailMovmnt] OnPress fired")
        if (PlayersAiming[Player]):
            Print("[TrailMovmnt] OnPress BLOCKED — already in PlayersAiming")
        else:
            Print("[TrailMovmnt] OnPress — calling StartAim")
            AimResult := TrailManager.StartAim(Player)
            if (AimResult?):
                if (set PlayersAiming[Player] = true) {}
                Print("[TrailMovmnt] OnPress — StartAim succeeded, player added to PlayersAiming")
            else:
                Print("[TrailMovmnt] OnPress — StartAim returned false")

    OnRelease(Player : agent, Duration : float) : void =
        Print("[TrailMovmnt] OnRelease fired, duration={Duration}")
        if (PlayersAiming[Player]):
            Print("[TrailMovmnt] OnRelease — calling StopAim")
            TrailManager.StopAim(Player)
            var NewMap : [agent]logic = map{}
            for (Key -> Value : PlayersAiming, Key <> Player):
                if (set NewMap[Key] = Value) {}
            set PlayersAiming = NewMap
            Print("[TrailMovmnt] OnRelease — player removed from PlayersAiming")
        else:
            Print("[TrailMovmnt] OnRelease BLOCKED — player not in PlayersAiming")
