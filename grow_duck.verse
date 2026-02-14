using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

grow_duck := class(creative_device):

    # The prop asset for the center grow duck (assign in editor)
    @editable
    DuckAsset : ?creative_prop_asset = false

    # The kiddie pool — duck spawns at its XY center
    @editable
    KiddiePool : ?creative_object = false

    # Water surface reference — duck spawns at this Z height
    @editable
    WaterRef : ?creative_object = false

    # Total duck units needed to win
    @editable
    GoalUnits : int = 10000

    # Units added per donation
    @editable
    UnitsPerDuck : int = 1

    # Scale of the duck at 0 units
    @editable
    BaseScale : float = 1.0

    # Scale of the duck at GoalUnits
    @editable
    MaxScale : float = 20.0

    # Current accumulated units
    var CurrentUnits : int = 0

    # The live duck prop — disposed and re-spawned on each scale update
    var DuckProp : ?creative_prop = false

    # Signal this event to donate a duck (carries the duck's value)
    DuckDonatedEvent : event(int) = event(int){}

    # Fires after a donation is processed — other systems listen to this
    DonationProcessedEvent : event(int) = event(int){}

    # Fires when the duck reaches GoalUnits
    GoalReachedEvent : event(int) = event(int){}

    OnBegin<override>()<suspends> : void =
        SpawnGrowDuck()
        Print("GrowDuck online — goal: {GoalUnits} units")
        HandleDonations()

    SpawnGrowDuck() : void =
        if (Asset := DuckAsset?, Pool := KiddiePool?, Water := WaterRef?):
            PoolPos := Pool.GetTransform().Translation
            WaterZ := Water.GetTransform().Translation.Z
            SpawnPos := vector3{X := PoolPos.X, Y := PoolPos.Y, Z := WaterZ}
            SpawnRot := Pool.GetTransform().Rotation
            CurrentScale := ComputeScale()
            ScaleVec := vector3{X := CurrentScale, Y := CurrentScale, Z := CurrentScale}
            Xform := transform{Translation := SpawnPos, Rotation := SpawnRot, Scale := ScaleVec}
            if (Prop := SpawnProp(Asset, Xform)(0)?):
                set DuckProp = option{Prop}
        else:
            Print("GrowDuck: DuckAsset, KiddiePool, or WaterRef not assigned!")

    ComputeScale() : float =
        var Progress : float = 0.0
        if (GoalUnits > 0):
            set Progress = (CurrentUnits * 1.0) / (GoalUnits * 1.0)
        if (Progress > 1.0):
            set Progress = 1.0
        BaseScale + (MaxScale - BaseScale) * Progress

    HandleDonations()<suspends> : void =
        loop:
            DonatedValue := DuckDonatedEvent.Await()
            DonationProcessedEvent.Signal(DonatedValue)
            if (CurrentUnits < GoalUnits):
                set CurrentUnits += DonatedValue
                if (CurrentUnits > GoalUnits):
                    set CurrentUnits = GoalUnits
                Print("[Grow Duck] Duck donated! {CurrentUnits}/{GoalUnits}")
                UpdateScale()
                if (CurrentUnits >= GoalUnits):
                    GoalReachedEvent.Signal(CurrentUnits)
                    Print("[Grow Duck] GOAL REACHED! GrowDuck maxed at {GoalUnits}!")

    UpdateScale() : void =
        if (OldProp := DuckProp?):
            OldProp.Dispose()
            set DuckProp = false
        SpawnGrowDuck()
