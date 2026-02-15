#This game environment features an upside down suburban purgatory submerged in shallow water in the sky above the player
# This file will spawn rubber ducks of varying sizes to 'float' on the upside down water above the player
# this will happen constantly

using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

styx_duck_spawner := class(creative_device):

    @editable
    StyxRiver : ?creative_object = false

    @editable
    SpawnZone : ?creative_object = false

    @editable
    DuckAsset : ?creative_prop_asset = false

    # Reference to grow duck device — styx ducks spawn in response to donations
    @editable
    GrowDuckDevice : grow_duck = grow_duck{}

    # Base half-extent of the unscaled SpawnZone mesh (before scale is applied)
    @editable
    BaseZoneHalfExtent : float = 50.0

    # Seconds for a duck to drift across the full TravelDistance
    @editable
    TravelTime : float = 60.0

    # Floating motion tuning — bobbing (vertical oscillation)
    @editable
    BobAmplitude : float = 40.0

    @editable
    BobPeriod : float = 3.0

    # Lateral drift (side-to-side wandering)
    @editable
    LateralAmplitude : float = 200.0

    @editable
    LateralPeriod : float = 10.0

    # Rocking (gentle pitch oscillation)
    @editable
    RockAmplitude : float = 0.12

    @editable
    RockPeriod : float = 4.0

    var LastSpawnedDuckLocation : ?vector3 = false

    var SpawnCenter : ?vector3 = false

    # Cached Y half-extent of the spawn zone — computed from SpawnZone scale in OnBegin
    var SpawnHalfExtentY : float = 500.0

    var SpawnDistance : float = 18000.0
    var TravelDistance : float = 80000.0

    OnBegin<override>()<suspends> : void =
        if (Zone := SpawnZone?, River := StyxRiver?):
            ZonePos := Zone.GetTransform().Translation
            ZoneScale := Zone.GetTransform().Scale
            RiverZ := River.GetTransform().Translation.Z
            set SpawnCenter = option{vector3{X := ZonePos.X, Y := ZonePos.Y, Z := RiverZ}}
            set SpawnHalfExtentY = ZoneScale.Y * BaseZoneHalfExtent
            Print("Styx ducks online — center: ({ZonePos.X}, {ZonePos.Y}, {RiverZ})")
        else:
            Print("Styx ducks: SpawnZone or StyxRiver not assigned in editor!")

        #loop:
        #    spawn{SpawnStyxDuck()}
        #    Sleep(6.0)

    SpawnStyxDuck()<suspends> : void =
        Print("[Styx Spawner] SpawnStyxDuck called")
        if (Center := SpawnCenter?, Asset := DuckAsset?):
            Print("[Styx Spawner] Center and Asset OK")
            SpawnPos := FindSpawnLocation(Center)
            Print("[Styx Spawner] SpawnPos: ({SpawnPos.X}, {SpawnPos.Y}, {SpawnPos.Z})")

            var TravelDirectionX : float = 1.0
            var UpsideDownRot : rotation = MakeRotation(vector3{X := 1.0, Y := 0.0, Z := 0.0}, 3.141593)
            if (SpawnPos.X > Center.X):
                set TravelDirectionX = -1.0
                set UpsideDownRot = MakeRotation(vector3{X := 0.0, Y := 1.0, Z := 0.0}, 3.141593)

            set LastSpawnedDuckLocation = option{SpawnPos}

            EndPos := vector3{
                X := SpawnPos.X + TravelDirectionX * TravelDistance,
                Y := SpawnPos.Y,
                Z := SpawnPos.Z}

            Duck := styx_duck{
                DuckAsset := Asset,
                StartPoint := SpawnPos,
                EndPoint := EndPos,
                Rotation := UpsideDownRot,
                Scale := 100.0,
                BobAmplitude := BobAmplitude,
                BobPeriod := BobPeriod,
                LateralAmplitude := LateralAmplitude,
                LateralPeriod := LateralPeriod,
                RockAmplitude := RockAmplitude,
                RockPeriod := RockPeriod,
                TravelTime := TravelTime}

            Print("[Styx Spawner] Created styx_duck — start:({SpawnPos.X},{SpawnPos.Y},{SpawnPos.Z}) end:({EndPos.X},{EndPos.Y},{EndPos.Z})")
            Duck.Run()
            Print("[Styx Spawner] Duck.Run() completed")
        else:
            Print("[Styx Spawner] FAILED — SpawnCenter or DuckAsset not set!")

    #function - find appropriate spawn location
    FindSpawnLocation(Center : vector3) : vector3 =
        var SpawnSideX : float = 1.0
        if (LastLoc := LastSpawnedDuckLocation?):
            if (LastLoc.X > Center.X):
                set SpawnSideX = -1.0

        SpawnX := Center.X + SpawnSideX * SpawnDistance

        RandomY := GetRandomFloat(-10000.0, -25000.0)

        vector3{X := SpawnX, Y := RandomY, Z := Center.Z}
