using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Fortnite.com/Devices/CreativeAnimation }
using { /Fortnite.com/Devices/CreativeAnimation/InterpolationTypes }

styx_duck := class:
    DuckAsset : creative_prop_asset
    StartPoint : vector3
    EndPoint : vector3
    Rotation : rotation

    Scale : float = 100.0
    SegmentMaxDist : float = 10000.0
    KeyframesPerSegment : int = 5

    BobAmplitude : float = 40.0
    BobPeriod : float = 3.0
    LateralAmplitude : float = 200.0
    LateralPeriod : float = 10.0
    RockAmplitude : float = 0.12
    RockPeriod : float = 4.0
    TravelTime : float = 60.0

    Run()<suspends> : void =
        Print("[Styx Duck] Run() started")
        TwoPi := 6.283185
        DeltaX := EndPoint.X - StartPoint.X
        var TotalDistance : float = DeltaX
        if (DeltaX < 0.0):
            set TotalDistance = -DeltaX

        var DirectionX : float = 1.0
        if (DeltaX < 0.0):
            set DirectionX = -1.0

        # Random phases — consistent across all segments for this duck
        Phase1 := GetRandomFloat(0.0, TwoPi)
        Phase2 := GetRandomFloat(0.0, TwoPi)
        Phase3 := GetRandomFloat(0.0, TwoPi)

        Print("[Styx Duck] TotalDistance:{TotalDistance} DirectionX:{DirectionX}")

        var DistanceTraveled : float = 0.0
        var CurrentProp : ?creative_prop = false
        var SegNum : int = 0

        loop:
            if (DistanceTraveled >= TotalDistance):
                break
            set SegNum += 1

            RemainingDist := TotalDistance - DistanceTraveled
            var ThisSegDist : float = SegmentMaxDist
            if (RemainingDist < SegmentMaxDist):
                set ThisSegDist = RemainingDist

            ThisSegTime := TravelTime * ThisSegDist / TotalDistance
            CumulativeT := TravelTime * DistanceTraveled / TotalDistance

            # Compute bob/drift at segment start for spawn position continuity
            InitialBob := BobAmplitude * Sin(TwoPi * CumulativeT / BobPeriod + Phase1)
            InitialDrift := LateralAmplitude * Sin(TwoPi * CumulativeT / LateralPeriod + Phase2)

            SegStart := vector3{
                X := StartPoint.X + DirectionX * DistanceTraveled,
                Y := StartPoint.Y + InitialDrift,
                Z := StartPoint.Z + InitialBob}

            ScaleVec := vector3{X := Scale, Y := Scale, Z := Scale}
            Xform := transform{Translation := SegStart, Rotation := Rotation, Scale := ScaleVec}

            Print("[Styx Duck] Seg {SegNum} — spawning at ({SegStart.X},{SegStart.Y},{SegStart.Z}) dist:{ThisSegDist} time:{ThisSegTime}")
            if (NewProp := SpawnProp(DuckAsset, Xform)(0)?):
                Print("[Styx Duck] Seg {SegNum} — SpawnProp OK")
                # Dispose old prop AFTER new one exists to minimize visual gap
                if (OldProp := CurrentProp?):
                    OldProp.Dispose()
                    Print("[Styx Duck] Seg {SegNum} — disposed old prop")
                set CurrentProp = option{NewProp}

                if (AnimCtrl := NewProp.GetAnimationController[]):
                    Keyframes := GenerateSegmentKeyframes(
                        DirectionX, ThisSegDist, ThisSegTime,
                        CumulativeT, Phase1, Phase2, Phase3)
                    AnimCtrl.SetAnimation(Keyframes, ?Mode := animation_mode.OneShot)
                    AnimCtrl.Play()
                    Print("[Styx Duck] Seg {SegNum} — animation playing")
                    loop:
                        Result := AnimCtrl.AwaitNextKeyframe()
                        if (Result <> await_next_keyframe_result.KeyframeReached):
                            break
                    Print("[Styx Duck] Seg {SegNum} — animation done")
                else:
                    Print("[Styx Duck] Seg {SegNum} — GetAnimationController FAILED")

                set DistanceTraveled += ThisSegDist
                Print("[Styx Duck] Seg {SegNum} — traveled {DistanceTraveled}/{TotalDistance}")
            else:
                Print("[Styx Duck] Seg {SegNum} — SpawnProp FAILED — aborting")
                break

        # Dispose final prop
        if (FinalProp := CurrentProp?):
            FinalProp.Dispose()
        Print("[Styx Duck] Run() complete — {SegNum} segments")

    GenerateSegmentKeyframes(
        DirectionX : float,
        SegDist : float,
        SegTime : float,
        CumulativeT : float,
        Phase1 : float,
        Phase2 : float,
        Phase3 : float
    ) : []keyframe_delta =
        TwoPi := 6.283185
        FrameTime := SegTime / (KeyframesPerSegment * 1.0)
        TravelPerFrame := SegDist / (KeyframesPerSegment * 1.0)
        RockAxis := vector3{X := 0.0, Y := 1.0, Z := 0.0}

        var Frames : []keyframe_delta = array{}

        # Init prev values from segment start time so deltas are correct
        var PrevBob : float = BobAmplitude * Sin(TwoPi * CumulativeT / BobPeriod + Phase1)
        var PrevDrift : float = LateralAmplitude * Sin(TwoPi * CumulativeT / LateralPeriod + Phase2)
        var PrevRock : float = RockAmplitude * Sin(TwoPi * CumulativeT / RockPeriod + Phase3)

        for (I := 0..KeyframesPerSegment - 1):
            T := CumulativeT + (I * 1.0 + 1.0) * FrameTime
            CurrBob := BobAmplitude * Sin(TwoPi * T / BobPeriod + Phase1)
            CurrDrift := LateralAmplitude * Sin(TwoPi * T / LateralPeriod + Phase2)
            CurrRock := RockAmplitude * Sin(TwoPi * T / RockPeriod + Phase3)

            DeltaLoc := vector3{
                X := DirectionX * TravelPerFrame,
                Y := CurrDrift - PrevDrift,
                Z := CurrBob - PrevBob}
            DeltaRot := MakeRotation(RockAxis, CurrRock - PrevRock)

            set Frames += array{keyframe_delta{
                DeltaLocation := DeltaLoc,
                DeltaRotation := DeltaRot,
                Time := FrameTime,
                Interpolation := Linear}}

            set PrevBob = CurrBob
            set PrevDrift = CurrDrift
            set PrevRock = CurrRock

        Frames
