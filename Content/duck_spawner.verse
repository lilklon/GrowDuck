using { /Fortnite.com/Devices }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

duck_spawner := class(creative_device):

    # The prop asset to spawn as ducks (assign in editor)
    @editable
    DuckAsset : ?creative_prop_asset = false

    # Place at water surface level — ducks fall to this Z (assign in editor)
    @editable
    WaterRef : ?creative_object = false

    # Square mesh tiles that define the valid spawn area (weird shape safe)
    @editable
    SpawnZoneTiles : []creative_object = array{}

    # Base half-extent of the unscaled tile mesh (before per-tile scale is applied)
    @editable
    BaseTileHalfExtent : float = 50.0

    # Cached per-tile half extents — parallel to SpawnZoneTiles, computed once in OnBegin
    # X = halfExtentX, Y = halfExtentY
    var TileHalfExtents : []vector3 = array{}

    # Fixed Z height ducks spawn at above the play area
    @editable
    SpawnHeight : float = 1000.0

    # Max unclaimed ducks allowed in the world at once
    @editable
    MaxUnclaimed : int = 12

    # Seconds between spawn attempts
    @editable
    SpawnInterval : float = 10.0

    # Debug scale multiplier (4x for testing visibility)
    @editable
    DebugScale : float = 4.0

    # VFX spawner pool — pre-place enough in your level to cover max concurrent ducks
    @editable
    DuckVFXPool : []vfx_spawner_device = array{}

    # Donation volumes — ducks subscribe to these when following a player
    @editable
    DonationVolumes : []volume_device = array{}

    # Reference to the grow duck device — ducks fly here when donated
    @editable
    GrowDuckDevice : grow_duck = grow_duck{}

    # Unclaimed spawned ducks: duck ID -> prop instance
    var UnclaimedDucks : [int]creative_prop = map{}

    # VFX pool state
    var AvailableVFX : []vfx_spawner_device = array{}
    var DuckVFXMap : [int]vfx_spawner_device = map{}

    # Rolling counter for unique duck IDs
    var NextDuckID : int = 0

    # Water surface Z — read from WaterRef on begin
    var WaterHeight : float = 0.0

    # Shared event — ducks signal this with their ID when claimed by a player
    DuckClaimedEvent : event(int) = event(int){}

    # Trail manager — if assigned, ducks form linked-list trails behind players
    @editable
    TrailManager : ?duck_trail_manager = false

    # Shared NPC registry — controller adds NPC agents, ducks check for proximity
    NpcRegistry : NPCs.npc_registry = NPCs.npc_registry{}

    OnBegin<override>()<suspends> : void =
        CacheTileExtents()
        InitVFXPool()
        if (Ref := WaterRef?):
            set WaterHeight = Ref.GetTransform().Translation.Z
        Print("Duck spawner online — {SpawnZoneTiles.Length} tiles, {DuckVFXPool.Length} VFX, water Z={WaterHeight}")
        spawn{SpawnLoop()}
        spawn{HandleClaimedDucks()}

    # Disable all VFX spawners and mark them available
    InitVFXPool()<suspends> : void =
        for (Spawner : DuckVFXPool):
            Spawner.Disable()
        set AvailableVFX = DuckVFXPool

    # Pop a VFX spawner from the pool — duck handles positioning/activation
    AcquireVFX(DuckID : int)<suspends> : ?vfx_spawner_device =
        if (Spawner := AvailableVFX[0]):
            var NewPool : []vfx_spawner_device = array{}
            for (I := 1..AvailableVFX.Length - 1):
                if (Item := AvailableVFX[I]):
                    set NewPool += array{Item}
            set AvailableVFX = NewPool
            if (set DuckVFXMap[DuckID] = Spawner) {}
            option{Spawner}
        else:
            false

    # Return a VFX spawner to the pool when its duck is claimed
    ReleaseVFX(DuckID : int)<suspends> : void =
        if (Spawner := DuckVFXMap[DuckID]):
            Spawner.Disable()
            set AvailableVFX += array{Spawner}
            var NewMap : [int]vfx_spawner_device = map{}
            for (Key -> Value : DuckVFXMap, Key <> DuckID):
                if (set NewMap[Key] = Value) {}
            set DuckVFXMap = NewMap
            Print("[Duck Spawner] Duck #{DuckID} VFX spawner returned to pool")

    # Pre-compute each tile's world-space half extents from its scale
    CacheTileExtents() : void =
        var Built : []vector3 = array{}
        for (Tile : SpawnZoneTiles):
            TileScale := Tile.GetTransform().Scale
            set Built += array{vector3{X := BaseTileHalfExtent * TileScale.X, Y := BaseTileHalfExtent * TileScale.Y, Z := 0.0}}
        set TileHalfExtents = Built

    # Pick a random spawn position from within a random tile's footprint
    GetRandomSpawnPosition()<suspends> : vector3 =
        var ResultPos : vector3 = vector3{X := 0.0, Y := 0.0, Z := SpawnHeight}

        if (TileCount := SpawnZoneTiles.Length, TileCount > 0):
            RandIndex := GetRandomInt(0, TileCount - 1)
            if (Tile := SpawnZoneTiles[RandIndex], Extents := TileHalfExtents[RandIndex]):
                TilePos := Tile.GetTransform().Translation
                OffsetX := GetRandomFloat(-Extents.X, Extents.X)
                OffsetY := GetRandomFloat(-Extents.Y, Extents.Y)
                set ResultPos = vector3{X := TilePos.X + OffsetX, Y := TilePos.Y + OffsetY, Z := SpawnHeight}

        ResultPos

    # Async loop — spawns a duck every interval while under the cap
    SpawnLoop()<suspends> : void =
        loop:
            if (UnclaimedDucks.Length < MaxUnclaimed):
                SpawnDuck()
            Sleep(SpawnInterval)

    # Async loop — listens for ducks signaling they've been claimed
    HandleClaimedDucks()<suspends> : void =
        loop:
            ClaimedID := DuckClaimedEvent.Await()
            ClaimDuck(ClaimedID)
            Print("Duck #{ClaimedID} claimed and released")

    # Spawn a duck at a random position, create its behavior, and track it
    SpawnDuck()<suspends> : void =
        if (Asset := DuckAsset?):
            SpawnPos := GetRandomSpawnPosition()
            ScaleVec := vector3{X := DebugScale, Y := DebugScale, Z := DebugScale}
            SpawnXform := transform{Translation := SpawnPos, Rotation := IdentityRotation(), Scale := ScaleVec}
            if (DuckProp := SpawnProp(Asset, SpawnXform)(0)?):
                DuckProp.SetDynamic(true)
                DuckID := NextDuckID
                if (set UnclaimedDucks[DuckID] = DuckProp) {}
                DuckVfx := AcquireVFX(DuckID)
                NewDuck := duck{Init := duck_init{
                    Prop := DuckProp,
                    Playspace := Self.GetPlayspace(),
                    WaterHeight := WaterHeight,
                    DuckID := DuckID,
                    OnClaimed := DuckClaimedEvent,
                    VfxSpawner := DuckVfx,
                    DonationVolumes := DonationVolumes,
                    OnDonated := GrowDuckDevice.DuckDonatedEvent,
                    DonationTarget := GrowDuckDevice.GetTransform().Translation,
                    NpcRegistry := option{Self.NpcRegistry},
                    TrailManager := TrailManager
                }}
                set NewDuck.SelfRef = option{NewDuck}
                spawn{NewDuck.Run()}
                set NextDuckID += 1
                Print("Spawned duck #{DuckID}")
        else:
            Print("DuckAsset not assigned in editor!")

    # Remove a duck from unclaimed tracking when a player picks it up
    ClaimDuck(DuckID : int)<suspends> : ?creative_prop =
        if (Duck := UnclaimedDucks[DuckID]):
            ReleaseVFX(DuckID)
            var NewMap : [int]creative_prop = map{}
            for (Key -> Value : UnclaimedDucks, Key <> DuckID):
                if (set NewMap[Key] = Value) {}
            set UnclaimedDucks = NewMap
            option{Duck}
        else:
            false
