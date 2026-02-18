using { /Fortnite.com/Devices }
using { /Fortnite.com/Devices/CreativeAnimation }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

duck_state := enum:
    Falling
    Claimable
    Following
    Throwing

duck_init := class:
    Prop : creative_prop
    Playspace : fort_playspace
    WaterHeight : float
    DuckID : int
    OnClaimed : event(int)
    VfxSpawner : ?vfx_spawner_device = false
    ClaimRadius : float = 100.0
    FallSpeed : float = 200.0
    FollowDistance : float = 175.0
    JumpHeight : float = 150.0
    DonationVolumes : []volume_device = array{}
    OnDonated : event(int) = event(int){}
    DonationTarget : vector3 = vector3{X := 0.0, Y := 0.0, Z := 0.0}
    NpcRegistry : ?NPCs.npc_registry = false
    TrailManager : ?duck_trail_manager = false
    # Throw arc config
    ThrowSpeed : float = 2000.0        # initial velocity in cm/s
    ThrowAngle : float = 0.6           # launch angle in radians (~35 degrees)
    ThrowGravity : float = 980.0       # gravity in cm/s²
    ThrowKeyframes : int = 10          # number of arc samples

duck := class:
    Init : duck_init
    Value : int = 1

    var State : duck_state = duck_state.Falling
    # Set by OnPlayerJumped callback, checked and cleared at top of follow loop
    var JumpPending : logic = false
    var FollowingPlayer : ?agent = false
    var VfxTracking : logic = true

    # Set by throw controller when duck is being aimed — pauses follow movement
    var IsBeingAimed : logic = false

    # Self-reference — set by duck_spawner after creation (Self not available in plain class)
    var SelfRef : ?duck = false

    # Linked-list trail pointers (set by duck_trail_manager.AttachDuck)
    var LeaderAgent : ?agent = false        # the player I follow (head duck only)
    var LeaderDuck : ?duck = false          # the duck I follow (non-head ducks)
    var FollowerDuck : ?duck = false        # the duck following me (for re-linking)

    # Path buffer — records leader's position each frame for delayed playback
    var PathBuffer : []vector3 = array{}

    # Fires when duck enters Following state — carries the claiming player
    TransitionedToFollowing : event(agent) = event(agent){}

    # Internal signal
    ProximityDetected : event(agent) = event(agent){}

    # Fires when following player enters a donation volume
    DonationTriggered : event(int) = event(int){}

    # Fires when throw controller detaches this duck for throwing
    ThrowTriggered : event(int) = event(int){}

    # Fires when throw sequence completes (duck can dispose)
    ThrowCompleted : event(int) = event(int){}

    # Fired by throw controller when player presses/releases aim
    AimStarted : event(int) = event(int){}
    AimReleased : event(int) = event(int){}

    # Main async behavior — call via spawn{Duck.Run()} from your device
    Run()<suspends> : void =
        # Teleport VFX to duck position and enable
        EnableVFX()

        # Spawn VFX tracking loop — follows duck until claimed
        spawn{TrackDuckWithVfx()}

        # Phase 1: Fall from sky to water surface
        FallToWater()

        # Phase 2: Float and wait for a player to walk up
        set State = duck_state.Claimable
        Print("Duck #{Init.DuckID} claimable")
        spawn{PollPlayerProximity()}
        ClaimingPlayer := ProximityDetected.Await()

        # Phase 3: Claimed — stop VFX tracking, notify spawner, follow until donation
        set State = duck_state.Following
        TransitionedToFollowing.Signal(ClaimingPlayer)
        DisableVFX()
        Init.OnClaimed.Signal(Init.DuckID)
        set FollowingPlayer = option{ClaimingPlayer}
        Print("Duck #{Init.DuckID} now following player")

        # Let trail manager set up linked-list pointers (synchronous)
        if (Manager := Init.TrailManager?, Ref := SelfRef?):
            Manager.AttachDuck(Ref, ClaimingPlayer)
        else:
            set LeaderAgent = option{ClaimingPlayer}

        var WasThrown : logic = false
        Print("[TrailMovmnt] Duck #{Init.DuckID} entering main race block")
        race:
            block:
                Print("[TrailMovmnt] Duck #{Init.DuckID} FollowTarget starting")
                FollowTarget()
            block:
                CascadeIndex := DonationTriggered.Await()
                Print("Duck #{Init.DuckID} donation triggered (cascade index {CascadeIndex})")
                # Cascade delay: wait based on position in chain
                if (Manager := Init.TrailManager?, CascadeIndex > 0):
                    Sleep((CascadeIndex * 1.0) * Manager.CascadeDelay)
            block:
                ThrowTriggered.Await()
                set State = duck_state.Throwing
                set WasThrown = true
                Print("Duck #{Init.DuckID} throw triggered")
            block:
                # Aim state handler — loops forever (never wins the race).
                # Press → held grenade, Release → back to following.
                Print("[TrailMovmnt] Duck #{Init.DuckID} aim handler started")
                loop:
                    AimStarted.Await()
                    set IsBeingAimed = true
                    Print("[TrailMovmnt] Duck #{Init.DuckID} AIM ON — IsBeingAimed=true")
                    AimReleased.Await()
                    set IsBeingAimed = false
                    Print("[TrailMovmnt] Duck #{Init.DuckID} AIM OFF — IsBeingAimed=false")

        if (WasThrown?):
            # Animate the parabolic throw arc, then dispose
            AnimateThrow(ClaimingPlayer)
            Init.Prop.Dispose()
            Print("Duck #{Init.DuckID} throw completed — disposed")
        else:
            # Phase 4: Donate — jump, fly to grow duck, dispose
            DoDonation(ClaimingPlayer)

    EnableVFX()<suspends> : void =
        if (Vfx := Init.VfxSpawner?):
            DuckPos := Init.Prop.GetTransform().Translation
            if (Vfx.TeleportTo[DuckPos, IdentityRotation()]) {}
            Vfx.Enable()

    DisableVFX()<suspends> : void =
        if (Vfx := Init.VfxSpawner?):
            Vfx.Disable()
            Print("[Duck] Spawn VFX Disabled")

    # VFX tracking loop — teleports VFX to duck each frame until VfxTracking is set to false
    TrackDuckWithVfx()<suspends> : void =
        if (Vfx := Init.VfxSpawner?):
            loop:
                if (VfxTracking?):
                    DuckPos := Init.Prop.GetTransform().Translation
                    if (Vfx.TeleportTo[DuckPos, IdentityRotation()]) {}
                    Vfx.Restart()
                    Sleep(0.0166666667)
                else:
                    break

    FallToWater()<suspends> : void =
        StartPos := Init.Prop.GetTransform().Translation
        StartRot := Init.Prop.GetTransform().Rotation
        TargetPos := vector3{X := StartPos.X, Y := StartPos.Y, Z := Init.WaterHeight}
        FallDist := StartPos.Z - Init.WaterHeight
        if (FallDist > 0.0, Init.FallSpeed > 0.0):
            FallTime := FallDist / Init.FallSpeed
            Init.Prop.MoveTo(TargetPos, StartRot, FallTime)
        set VfxTracking = false
        Print("Duck #{Init.DuckID} landed at Z={Init.WaterHeight}")

    PollPlayerProximity()<suspends> : void =
        RadiusSq := Init.ClaimRadius * Init.ClaimRadius
        loop:
            Sleep(0.1)
            DuckPos := Init.Prop.GetTransform().Translation
            for (Player : Init.Playspace.GetPlayers()):
                if (FortChar := Player.GetFortCharacter[]):
                    PlayerPos := FortChar.GetTransform().Translation
                    Dx := PlayerPos.X - DuckPos.X
                    Dy := PlayerPos.Y - DuckPos.Y
                    if (Dx * Dx + Dy * Dy <= RadiusSq):
                        ProximityDetected.Signal(Player)
            # NPC agents from shared registry can also claim ducks
            if (Registry := Init.NpcRegistry?):
                for (NpcAgent : Registry.NpcAgents):
                    if (NpcChar := NpcAgent.GetFortCharacter[]):
                        NpcPos := NpcChar.GetTransform().Translation
                        Dx := NpcPos.X - DuckPos.X
                        Dy := NpcPos.Y - DuckPos.Y
                        if (Dx * Dx + Dy * Dy <= RadiusSq):
                            ProximityDetected.Signal(NpcAgent)

    # Trim path buffer to prevent unbounded memory growth
    PrunePathBuffer(KeepCount : int) : void =
        KeepFrom := PathBuffer.Length - KeepCount
        var Trimmed : []vector3 = array{}
        for (I := KeepFrom..PathBuffer.Length - 1):
            if (Pos := PathBuffer[I]):
                set Trimmed += array{Pos}
        set PathBuffer = Trimmed

    # Follow logic — head duck uses path buffer with delay from player,
    # non-head ducks chase leader duck directly. Whole trail moves as one unit.
    # Uses animation_controller + keyframe_delta for smooth engine-interpolated movement.
    FollowTarget()<suspends> : void =
        # Get delay frames from trail manager (default 30 = 0.5s at 60fps)
        var DelayFrames : int = 30
        if (Manager := Init.TrailManager?):
            set DelayFrames = Manager.TrailDelayFrames

        # Jump subscription DISABLED — PathBuffer Z tracking handles it
        Print("[TrailMovmnt] Duck #{Init.DuckID} jump subscription DISABLED — using PathBuffer Z instead")

        # Volume subscription: only needed when no trail manager (legacy fallback)
        var SubscribeVolumes : logic = true
        if (Init.TrailManager?):
            set SubscribeVolumes = false
        if (SubscribeVolumes?):
            for (Volume : Init.DonationVolumes):
                Volume.AgentEntersEvent.Subscribe(OnVolumeEntered)

        FollowDist := Init.FollowDistance
        FollowDistSq := FollowDist * FollowDist
        UpAxis := vector3{X := 0.0, Y := 0.0, Z := 1.0}

        # Get animation controller for smooth keyframed movement
        var MaybeAC : ?animation_controller = false
        if (AC := Init.Prop.GetAnimationController[]):
            set MaybeAC = option{AC}
            Print("[TrailMovmnt] Duck #{Init.DuckID} got animation_controller")
        else:
            Print("[TrailMovmnt] Duck #{Init.DuckID} WARN: no animation_controller, falling back to TeleportTo")

        Print("[TrailMovmnt] Duck #{Init.DuckID} entering follow loop, DelayFrames={DelayFrames}")
        var TickCount : int = 0

        loop:
            set TickCount = TickCount + 1
            var TargetPos : ?vector3 = false

            # Head duck: record player position, read from buffer with delay
            if (Agent := LeaderAgent?):
                if (FortChar := Agent.GetFortCharacter[]):
                    set PathBuffer += array{FortChar.GetTransform().Translation}
                else:
                    Print("[TrailMovmnt] Duck #{Init.DuckID} WARN: LeaderAgent set but GetFortCharacter failed tick={TickCount}")
                ReadIndex := PathBuffer.Length - DelayFrames
                if (ReadIndex >= 0, Pos := PathBuffer[ReadIndex]):
                    set TargetPos = option{vector3{X := Pos.X, Y := Pos.Y, Z := Pos.Z - 30.0}}
                else:
                    Print("[TrailMovmnt] Duck #{Init.DuckID} WARN: ReadIndex={ReadIndex} out of range, buffer={PathBuffer.Length} tick={TickCount}")
                if (PathBuffer.Length > DelayFrames * 3):
                    PrunePathBuffer(DelayFrames + 10)

            # Non-head duck: chase leader duck directly (no delay)
            else if (TargetDuck := LeaderDuck?):
                set TargetPos = option{TargetDuck.Init.Prop.GetTransform().Translation}

            # No leader at all — duck is orphaned
            else:
                if (TickCount <= 3 or Mod[TickCount, 60] = 0):
                    Print("[TrailMovmnt] Duck #{Init.DuckID} WARN: no LeaderAgent and no LeaderDuck — orphaned tick={TickCount}")

            # Jump check — flag set by callback, handled inline
            if (JumpPending?):
                set JumpPending = false
                Print("[TrailMovmnt] Duck #{Init.DuckID} JUMP START tick={TickCount}")
                JumpStart := Init.Prop.GetTransform().Translation
                JumpRot := Init.Prop.GetTransform().Rotation
                JumpHeight := Init.JumpHeight
                JumpTop := vector3{X := JumpStart.X, Y := JumpStart.Y, Z := JumpStart.Z + JumpHeight}
                Init.Prop.MoveTo(JumpTop, JumpRot, 0.15)
                Print("[TrailMovmnt] Duck #{Init.DuckID} JUMP APEX reached")
                Init.Prop.MoveTo(JumpStart, JumpRot, 0.15)
                Print("[TrailMovmnt] Duck #{Init.DuckID} JUMP LANDED tick={TickCount}")

            # Held grenade: animate toward character's hand position
            else if (IsBeingAimed?):
                if (Agent := FollowingPlayer?):
                    if (FortChar := Agent.GetFortCharacter[]):
                        CharTransform := FortChar.GetTransform()
                        Forward := CharTransform.Rotation.GetLocalForward() * 30.0
                        Right := CharTransform.Rotation.GetLocalRight() * 40.0
                        Up := vector3{X := 0.0, Y := 0.0, Z := 80.0}
                        HandTarget := CharTransform.Translation + Forward + Right + Up
                        DuckPos := Init.Prop.GetTransform().Translation
                        Alpha := 0.2
                        DeltaX := (HandTarget.X - DuckPos.X) * Alpha
                        DeltaY := (HandTarget.Y - DuckPos.Y) * Alpha
                        DeltaZ := (HandTarget.Z - DuckPos.Z) * Alpha
                        # Rotation: face same direction as character
                        DuckFwd := Init.Prop.GetTransform().Rotation.GetLocalForward()
                        CurrentYaw := ArcTan(DuckFwd.Y, DuckFwd.X)
                        CharFwd := CharTransform.Rotation.GetLocalForward()
                        TargetYaw := ArcTan(CharFwd.Y, CharFwd.X)
                        DeltaYaw := TargetYaw - CurrentYaw
                        if (AC := MaybeAC?):
                            AC.SetAnimation(
                                array{keyframe_delta{
                                    DeltaLocation := vector3{X := DeltaX, Y := DeltaY, Z := DeltaZ},
                                    DeltaRotation := MakeRotation(UpAxis, DeltaYaw),
                                    Time := 0.033}},
                                ?Mode := animation_mode.OneShot)
                            AC.Play()
                            AC.AwaitNextKeyframe()
                        else:
                            NewPos := vector3{
                                X := DuckPos.X + DeltaX,
                                Y := DuckPos.Y + DeltaY,
                                Z := DuckPos.Z + DeltaZ}
                            if (Init.Prop.TeleportTo[NewPos, CharTransform.Rotation]) {}
                            Sleep(0.033)
                    else:
                        Print("[TrailMovmnt] Duck #{Init.DuckID} WARN: aimed but GetFortCharacter failed")
                        Sleep(0.033)
                else:
                    Print("[TrailMovmnt] Duck #{Init.DuckID} WARN: aimed but no FollowingPlayer")
                    Sleep(0.033)

            # Normal follow: animate toward target position
            else if (Target := TargetPos?):
                DuckPos := Init.Prop.GetTransform().Translation
                Dx := Target.X - DuckPos.X
                Dy := Target.Y - DuckPos.Y
                DistSq := Dx * Dx + Dy * Dy
                if (DistSq > FollowDistSq):
                    Dist := Sqrt(DistSq)
                    Ratio := (Dist - FollowDist) / Dist
                    FollowAlpha := 0.6
                    DeltaX := Dx * Ratio * FollowAlpha
                    DeltaY := Dy * Ratio * FollowAlpha
                    DeltaZ := (Target.Z - DuckPos.Z) * FollowAlpha
                    # Rotation: face movement direction
                    DuckFwd := Init.Prop.GetTransform().Rotation.GetLocalForward()
                    CurrentYaw := ArcTan(DuckFwd.Y, DuckFwd.X)
                    LookYaw := ArcTan(Dy, Dx)
                    DeltaYaw := LookYaw - CurrentYaw
                    if (AC := MaybeAC?):
                        AC.SetAnimation(
                            array{keyframe_delta{
                                DeltaLocation := vector3{X := DeltaX, Y := DeltaY, Z := DeltaZ},
                                DeltaRotation := MakeRotation(UpAxis, DeltaYaw),
                                Time := 0.05}},
                            ?Mode := animation_mode.OneShot)
                        AC.Play()
                        AC.AwaitNextKeyframe()
                    else:
                        NewPos := vector3{
                            X := DuckPos.X + DeltaX,
                            Y := DuckPos.Y + DeltaY,
                            Z := DuckPos.Z + DeltaZ}
                        LookRot := MakeRotation(UpAxis, LookYaw)
                        if (Init.Prop.TeleportTo[NewPos, LookRot]) {}
                        Sleep(0.05)
                else:
                    Sleep(0.05)
            else:
                if (TickCount <= 3 or Mod[TickCount, 60] = 0):
                    Print("[TrailMovmnt] Duck #{Init.DuckID} WARN: no target — IsBeingAimed=false, TargetPos=false tick={TickCount}")
                Sleep(0.05)

    # Legacy follow — kept for backwards compat when no trail manager is present
    FollowPlayer(Player : agent)<suspends> : void =
        FollowDist := Init.FollowDistance
        FollowDistSq := FollowDist * FollowDist

        # DISABLED: duck jump now handled naturally via PathBuffer Z tracking
        # if (FortChar := Player.GetFortCharacter[]):
        #     FortChar.JumpedEvent().Subscribe(OnPlayerJumped)

        # Subscribe to donation volume enter events
        for (Volume : Init.DonationVolumes):
            #Volume.TriggeredEvent.Subscribe(OnVolumeEntered)
            #AgentEntersEvent<public>:listenable(agent) = external {}
            Volume.AgentEntersEvent.Subscribe(OnVolumeEntered)

        loop:
            if (JumpPending?):
                set JumpPending = false
                JumpStart := Init.Prop.GetTransform().Translation
                JumpRot := Init.Prop.GetTransform().Rotation
                JumpHeight := Init.JumpHeight
                JumpTop := vector3{X := JumpStart.X, Y := JumpStart.Y, Z := JumpStart.Z + JumpHeight}
                Init.Prop.MoveTo(JumpTop, JumpRot, 0.15)
                Init.Prop.MoveTo(JumpStart, JumpRot, 0.15)
            else if (FortChar := Player.GetFortCharacter[]):
                PlayerPos := FortChar.GetTransform().Translation
                DuckPos := Init.Prop.GetTransform().Translation
                Dx := PlayerPos.X - DuckPos.X
                Dy := PlayerPos.Y - DuckPos.Y
                DistSq := Dx * Dx + Dy * Dy
                if (DistSq > FollowDistSq):
                    Dist := Sqrt(DistSq)
                    Ratio := (Dist - FollowDist) / Dist
                    TargetPos := vector3{
                        X := DuckPos.X + Dx * Ratio,
                        Y := DuckPos.Y + Dy * Ratio,
                        Z := PlayerPos.Z - 20.0}
                    LookYaw := ArcTan(Dy, Dx)
                    UpAxis := vector3{X := 0.0, Y := 0.0, Z := 1.0}
                    LookRot := MakeRotation(UpAxis, LookYaw)
                    Sleep(0.1)
                    Init.Prop.MoveTo(TargetPos, LookRot, 0.15)
                else:
                    Sleep(0.15)
            else:
                Sleep(0.15)

    OnVolumeEntered(EnteredAgent : agent) : void =
        Print("[Duck] Volume Entered triggered!")
        if (Following := FollowingPlayer?, EnteredAgent = Following):
            DonationTriggered.Signal(0)

    DoDonation(Player : agent)<suspends> : void =
        DuckPos := Init.Prop.GetTransform().Translation
        JumpPos := vector3{X := DuckPos.X, Y := DuckPos.Y, Z := DuckPos.Z + Init.JumpHeight}
        Init.Prop.MoveTo(JumpPos, Init.Prop.GetTransform().Rotation, 0.2)
        Init.Prop.MoveTo(Init.DonationTarget, Init.Prop.GetTransform().Rotation, 0.5)
        Init.OnDonated.Signal(Value)
        Init.Prop.Dispose()
        Print("Duck #{Init.DuckID} donated!")

    # Animate duck along a parabolic grenade arc using keyframed animation
    AnimateThrow(Player : agent)<suspends> : void =
        Print("[TrailMovmnt] Duck #{Init.DuckID} AnimateThrow starting")

        # Stop any lingering animation from the follow loop before we start
        if (AC := Init.Prop.GetAnimationController[]):
            AC.Stop()
            Print("[TrailMovmnt] Duck #{Init.DuckID} stopped previous animation")

        # Brief yield to let the engine finish cancelling the follow loop's animation
        Sleep(0.033)

        # Get player's aim direction
        if (FortChar := Player.GetFortCharacter[]):
            CharTransform := FortChar.GetTransform()
            AimForward := CharTransform.Rotation.GetLocalForward()
            UpAxis := vector3{X := 0.0, Y := 0.0, Z := 1.0}

            # Compute initial velocity components
            HorizontalSpeed := Init.ThrowSpeed * Cos(Init.ThrowAngle)
            VerticalSpeed := Init.ThrowSpeed * Sin(Init.ThrowAngle)
            Vx := HorizontalSpeed * AimForward.X
            Vy := HorizontalSpeed * AimForward.Y
            Vz := VerticalSpeed

            # Total flight time: time until Z returns to launch height
            # 0 = Vz*t - 0.5*g*t^2  =>  t = 2*Vz/g
            TotalTime := 2.0 * Vz / Init.ThrowGravity
            NumKeyframes := Init.ThrowKeyframes
            TimePerKeyframe := TotalTime / (NumKeyframes * 1.0)

            Print("[TrailMovmnt] Duck #{Init.DuckID} throw params: Vx={Vx} Vy={Vy} Vz={Vz} TotalTime={TotalTime} TimePerKF={TimePerKeyframe}")

            # Tumble axis: perpendicular to throw direction (right vector)
            # cross(forward_xy, up) = (Fy, -Fx, 0)
            TumbleAxis := vector3{X := AimForward.Y, Y := -1.0 * AimForward.X, Z := 0.0}
            TotalSpin := 4.0 * PiFloat  # 2 full rotations during flight
            SpinPerStep := TotalSpin / (NumKeyframes * 1.0)

            # Build keyframe array along the parabolic arc
            var Keyframes : []keyframe_delta = array{}
            for (I := 1..NumKeyframes):
                T_prev := ((I - 1) * 1.0) * TimePerKeyframe
                T_curr := (I * 1.0) * TimePerKeyframe
                Dt := TimePerKeyframe
                DeltaX := Vx * Dt
                DeltaY := Vy * Dt
                # DeltaZ = Vz*dt - 0.5*g*(t_curr^2 - t_prev^2)
                # (t_curr^2 - t_prev^2) = (t_curr + t_prev) * dt
                DeltaZ := Vz * Dt - 0.5 * Init.ThrowGravity * (T_curr + T_prev) * Dt
                set Keyframes += array{keyframe_delta{
                    DeltaLocation := vector3{X := DeltaX, Y := DeltaY, Z := DeltaZ},
                    DeltaRotation := MakeRotation(TumbleAxis, SpinPerStep),
                    Time := Dt}}

            Print("[TrailMovmnt] Duck #{Init.DuckID} throw arc: {Keyframes.Length} keyframes built")

            # Play the arc animation
            if (ThrowAC := Init.Prop.GetAnimationController[]):
                ThrowAC.SetAnimation(Keyframes, ?Mode := animation_mode.OneShot)
                ThrowAC.Play()
                Print("[TrailMovmnt] Duck #{Init.DuckID} throw animation Play() called")
                # Wait for the full flight time — more robust than AwaitNextKeyframe loop
                Sleep(TotalTime)
                Print("[TrailMovmnt] Duck #{Init.DuckID} throw arc animation complete")
            else:
                # Fallback: just MoveTo the landing spot
                Print("[TrailMovmnt] Duck #{Init.DuckID} WARN: no animation_controller for throw, using MoveTo fallback")
                LaunchPos := Init.Prop.GetTransform().Translation
                LandingPos := vector3{
                    X := LaunchPos.X + Vx * TotalTime,
                    Y := LaunchPos.Y + Vy * TotalTime,
                    Z := LaunchPos.Z}
                Init.Prop.MoveTo(LandingPos, Init.Prop.GetTransform().Rotation, TotalTime)
                Print("[TrailMovmnt] Duck #{Init.DuckID} throw fallback MoveTo complete")
        else:
            Print("[TrailMovmnt] Duck #{Init.DuckID} WARN: AnimateThrow — no fort_character")
            Sleep(0.5)

    OnPlayerJumped(Char : fort_character) : void =
        Print("[TrailMovmnt] Duck #{Init.DuckID} OnPlayerJumped fired — setting JumpPending")
        set JumpPending = true
