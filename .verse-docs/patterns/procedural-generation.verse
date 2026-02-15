# Procedural Generation Patterns for UEFN Verse
#
# Three techniques:
#   1. Grid-Based Room Placement  (dungeon/arena layouts)
#   2. Shape Grammar              (3D buildings, hierarchical subdivision)
#   3. Wave Function Collapse     (2D tile-based, constraint-satisfying)
#
# All use SpawnProp for runtime prop placement.
# See procedural-generation-guide.md for performance rules and SpawnProp API.

using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Verse }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#  SECTION 1: SHARED DATA TYPES
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

vector2i := struct<computes><concrete>:
    X<public> : int = 0
    Y<public> : int = 0

vector3i := struct<computes><concrete>:
    X<public> : int = 0
    Y<public> : int = 0
    Z<public> : int = 0

cell_category := enum:
    Empty
    Room
    Corridor
    Wall
    Door
    Spawn
    Trap

grid_cell := struct<computes><concrete>:
    Category<public> : cell_category = cell_category.Empty
    RoomID<public> : int = -1
    PropIndex<public> : int = -1

room_data := struct<computes><concrete>:
    Origin<public> : vector2i = vector2i{}
    Size<public> : vector2i = vector2i{}
    ID<public> : int = 0
    Category<public> : cell_category = cell_category.Room

spawn_record := struct<computes><concrete>:
    GridX<public> : int = 0
    GridY<public> : int = 0
    Prop<public> : ?creative_prop = false

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#  SECTION 2: GRID-BASED ROOM PLACEMENT
#
#  Algorithm: Init grid -> place rooms -> L-shaped corridors -> spawn props
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

grid_room_generator := class(creative_device):

    Logger : log = log{Channel := log_channel{}}

    @editable GridWidth : int = 20
    @editable GridHeight : int = 20
    @editable CellSizeCm : float = 500.0
    @editable NumRooms : int = 6
    @editable MinRoomSize : int = 2
    @editable MaxRoomSize : int = 5
    @editable MaxPlacementAttempts : int = 50

    @editable FloorProp : creative_prop_asset = DefaultCreativePropAsset
    @editable WallProp : creative_prop_asset = DefaultCreativePropAsset
    @editable CorridorProp : creative_prop_asset = DefaultCreativePropAsset
    @editable DoorProp : creative_prop_asset = DefaultCreativePropAsset

    var Grid : []grid_cell = array{}
    var Rooms : []room_data = array{}
    var SpawnedProps : []spawn_record = array{}

    # 1D index math (CRITICAL: never use [][], it copies inner arrays)
    GridIndex(X : int, Y : int)<decides><transacts> : int =
        Index := X + (Y * GridWidth)
        Index >= 0
        Index < GridWidth * GridHeight
        Index

    # for-expression construction: O(N). Element-by-element += is O(N^2).
    InitGrid() : void =
        TotalCells := GridWidth * GridHeight
        set Grid = for (I := 0..TotalCells - 1):
            grid_cell{}

    PlaceRooms() : void =
        var PlacedCount : int = 0
        var Attempts : int = 0
        loop:
            if (PlacedCount >= NumRooms or Attempts >= MaxPlacementAttempts):
                break
            set Attempts += 1
            RoomW := GetRandomInt(MinRoomSize, MaxRoomSize)
            RoomH := GetRandomInt(MinRoomSize, MaxRoomSize)
            OriginX := GetRandomInt(1, GridWidth - RoomW - 1)
            OriginY := GetRandomInt(1, GridHeight - RoomH - 1)
            if (CanPlaceRoom[OriginX, OriginY, RoomW, RoomH]):
                NewRoom := room_data:
                    Origin := vector2i{X := OriginX, Y := OriginY}
                    Size := vector2i{X := RoomW, Y := RoomH}
                    ID := PlacedCount
                CarveRoom(NewRoom)
                set Rooms += array{NewRoom}
                set PlacedCount += 1

    # Failable for-expression: all cells must be Empty for success
    CanPlaceRoom(OriginX : int, OriginY : int, W : int, H : int)<decides><transacts> : void =
        for (DY := 0..H - 1, DX := 0..W - 1):
            Idx := GridIndex[OriginX + DX, OriginY + DY]
            Grid[Idx].Category = cell_category.Empty

    CarveRoom(Room : room_data) : void =
        for (DY := 0..Room.Size.Y - 1, DX := 0..Room.Size.X - 1):
            X := Room.Origin.X + DX
            Y := Room.Origin.Y + DY
            if (Idx := GridIndex[X, Y]):
                if (DX = 0 or DX = Room.Size.X - 1 or DY = 0 or DY = Room.Size.Y - 1):
                    if (set Grid[Idx] = grid_cell{Category := cell_category.Wall, RoomID := Room.ID}):
                else:
                    if (set Grid[Idx] = grid_cell{Category := cell_category.Room, RoomID := Room.ID}):

    # L-shaped corridors between consecutive room centers
    ConnectRooms() : void =
        for (I := 0..Rooms.Length - 2):
            if:
                RoomA := Rooms[I]
                RoomB := Rooms[I + 1]
            then:
                CenterAX := RoomA.Origin.X + RoomA.Size.X / 2
                CenterAY := RoomA.Origin.Y + RoomA.Size.Y / 2
                CenterBX := RoomB.Origin.X + RoomB.Size.X / 2
                CenterBY := RoomB.Origin.Y + RoomB.Size.Y / 2
                StartX := Min(CenterAX, CenterBX)
                EndX := Max(CenterAX, CenterBX)
                for (X := StartX..EndX):
                    CarveCorridor(X, CenterAY)
                StartY := Min(CenterAY, CenterBY)
                EndY := Max(CenterAY, CenterBY)
                for (Y := StartY..EndY):
                    CarveCorridor(CenterBX, Y)

    # Corridors carve Empty cells; walls become doors where corridors enter rooms
    CarveCorridor(X : int, Y : int) : void =
        if:
            Idx := GridIndex[X, Y]
            Cell := Grid[Idx]
            Cell.Category = cell_category.Empty
        then:
            if (set Grid[Idx] = grid_cell{Category := cell_category.Corridor}):
        else if:
            Idx2 := GridIndex[X, Y]
            Cell2 := Grid[Idx2]
            Cell2.Category = cell_category.Wall
        then:
            if (set Grid[Idx2] = grid_cell{Category := cell_category.Door, RoomID := Cell2.RoomID}):

    # SpawnProp(Asset, Position, Rotation) -- 3-arg overload
    SpawnAllProps() : void =
        OriginPos := Self.GetTransform().Translation
        for (Y := 0..GridHeight - 1, X := 0..GridWidth - 1):
            if:
                Idx := GridIndex[X, Y]
                Cell := Grid[Idx]
                Cell.Category <> cell_category.Empty
            then:
                WorldPos := vector3:
                    X := OriginPos.X + (X * CellSizeCm)
                    Y := OriginPos.Y + (Y * CellSizeCm)
                    Z := OriginPos.Z
                Asset := SelectPropAsset(Cell.Category)
                SpawnResult := SpawnProp(Asset, WorldPos, IdentityRotation())
                if (Prop := SpawnResult(0)?):
                    Record := spawn_record{GridX := X, GridY := Y, Prop := option{Prop}}
                    set SpawnedProps += array{Record}

    SelectPropAsset(Cat : cell_category) : creative_prop_asset =
        if (Cat = cell_category.Room): FloorProp
        else if (Cat = cell_category.Wall): WallProp
        else if (Cat = cell_category.Corridor): CorridorProp
        else if (Cat = cell_category.Door): DoorProp
        else: FloorProp

    CleanupProps() : void =
        for (Record : SpawnedProps):
            if (Prop := Record.Prop?):
                Prop.Dispose()
        set SpawnedProps = array{}

    OnBegin<override>()<suspends> : void =
        InitGrid()
        PlaceRooms()
        ConnectRooms()
        SpawnAllProps()
        Logger.Print("Grid Room Generator: Placed {Rooms.Length} rooms.")

    Min(A : int, B : int) : int = if (A < B) then A else B
    Max(A : int, B : int) : int = if (A > B) then A else B


# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#  SECTION 3: SHAPE GRAMMAR (3D BUILDINGS)
#
#  Recursive subdivision of voxel volumes via a tree of volume operators.
#  Algorithm: Merge voxels -> boxes -> rule tree -> terminal spawn nodes
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

voxel_box := struct<computes><concrete>:
    Origin<public> : vector3i = vector3i{}
    Size<public> : vector3i = vector3i{}

prop_yaw := enum:
    Yaw0
    Yaw90
    Yaw180
    Yaw270

# Proxy identifier for editor-assigned prop assets
piece_type := class<concrete>:
    Name<public> : string = ""

# Base class for all volume operators
vo_base := class:
    Operate<public>(Box : voxel_box, Rot : prop_yaw, Spawner : prop_spawner_interface) : void =

# Branch based on box dimensions
vo_sizecheck := class(vo_base):
    MinSize : vector3i = vector3i{X := 1, Y := 1, Z := 1}
    PassOp : vo_base = vo_base{}
    FailOp : vo_base = vo_base{}
    Operate<override>(Box : voxel_box, Rot : prop_yaw, Spawner : prop_spawner_interface) : void =
        if (Box.Size.X >= MinSize.X and Box.Size.Y >= MinSize.Y and Box.Size.Z >= MinSize.Z):
            PassOp.Operate(Box, Rot, Spawner)
        else:
            FailOp.Operate(Box, Rot, Spawner)

# Slice box into horizontal layers along Z
vo_split_z := class(vo_base):
    SliceHeight : int = 1
    ChildOp : vo_base = vo_base{}
    Operate<override>(Box : voxel_box, Rot : prop_yaw, Spawner : prop_spawner_interface) : void =
        NumSlices := Box.Size.Z / SliceHeight
        for (I := 0..NumSlices - 1):
            SliceBox := voxel_box:
                Origin := vector3i:
                    X := Box.Origin.X
                    Y := Box.Origin.Y
                    Z := Box.Origin.Z + (I * SliceHeight)
                Size := vector3i:
                    X := Box.Size.X
                    Y := Box.Size.Y
                    Z := SliceHeight
            ChildOp.Operate(SliceBox, Rot, Spawner)

# Separate 4 corners from 4 wall runs
vo_corner_wall_split := class(vo_base):
    CornerOp : vo_base = vo_base{}
    WallOp : vo_base = vo_base{}
    Operate<override>(Box : voxel_box, Rot : prop_yaw, Spawner : prop_spawner_interface) : void =
        Corners := array:
            voxel_box{Origin := Box.Origin, Size := vector3i{X:=1, Y:=1, Z:=Box.Size.Z}}
            voxel_box:
                Origin := vector3i{X:=Box.Origin.X + Box.Size.X - 1, Y:=Box.Origin.Y, Z:=Box.Origin.Z}
                Size := vector3i{X:=1, Y:=1, Z:=Box.Size.Z}
            voxel_box:
                Origin := vector3i{X:=Box.Origin.X, Y:=Box.Origin.Y + Box.Size.Y - 1, Z:=Box.Origin.Z}
                Size := vector3i{X:=1, Y:=1, Z:=Box.Size.Z}
            voxel_box:
                Origin := vector3i{X:=Box.Origin.X + Box.Size.X - 1, Y:=Box.Origin.Y + Box.Size.Y - 1, Z:=Box.Origin.Z}
                Size := vector3i{X:=1, Y:=1, Z:=Box.Size.Z}
        CornerRotations := array{prop_yaw.Yaw0, prop_yaw.Yaw90, prop_yaw.Yaw270, prop_yaw.Yaw180}
        for (I := 0..Corners.Length - 1):
            if:
                Corner := Corners[I]
                CornerRot := CornerRotations[I]
            then:
                CornerOp.Operate(Corner, CornerRot, Spawner)

        WallXLen := Box.Size.X - 2
        WallYLen := Box.Size.Y - 2
        if (WallXLen > 0):
            NorthWall := voxel_box:
                Origin := vector3i{X:=Box.Origin.X + 1, Y:=Box.Origin.Y, Z:=Box.Origin.Z}
                Size := vector3i{X:=WallXLen, Y:=1, Z:=Box.Size.Z}
            WallOp.Operate(NorthWall, prop_yaw.Yaw0, Spawner)
            SouthWall := voxel_box:
                Origin := vector3i{X:=Box.Origin.X + 1, Y:=Box.Origin.Y + Box.Size.Y - 1, Z:=Box.Origin.Z}
                Size := vector3i{X:=WallXLen, Y:=1, Z:=Box.Size.Z}
            WallOp.Operate(SouthWall, prop_yaw.Yaw180, Spawner)
        if (WallYLen > 0):
            WestWall := voxel_box:
                Origin := vector3i{X:=Box.Origin.X, Y:=Box.Origin.Y + 1, Z:=Box.Origin.Z}
                Size := vector3i{X:=1, Y:=WallYLen, Z:=Box.Size.Z}
            WallOp.Operate(WestWall, prop_yaw.Yaw270, Spawner)
            EastWall := voxel_box:
                Origin := vector3i{X:=Box.Origin.X + Box.Size.X - 1, Y:=Box.Origin.Y + 1, Z:=Box.Origin.Z}
                Size := vector3i{X:=1, Y:=WallYLen, Z:=Box.Size.Z}
            WallOp.Operate(EastWall, prop_yaw.Yaw90, Spawner)

# Terminal: spawn a prop
vo_spawn_prop := class(vo_base):
    PropType : piece_type = piece_type{}
    Operate<override>(Box : voxel_box, Rot : prop_yaw, Spawner : prop_spawner_interface) : void =
        Spawner.SpawnPiece(PropType, Box, Rot)

# Decouples grammar from spawner
prop_spawner_interface := interface:
    SpawnPiece(Type : piece_type, Box : voxel_box, Rot : prop_yaw) : void

# Rule set base class
rs_base := class:
    RuleSetName<public> : string = "Base"
    var RootOp<public> : vo_base = vo_base{}
    SetupRules<public>(CornerType : piece_type, WallType : piece_type, FloorType : piece_type) : void =
    Generate<public>(Box : voxel_box, Spawner : prop_spawner_interface) : void =
        RootOp.Operate(Box, prop_yaw.Yaw0, Spawner)

# Example: simple building rule set
rs_simple_building := class(rs_base):
    RuleSetName<override> : string = "SimpleBuilding"
    SetupRules<override>(CornerType : piece_type, WallType : piece_type, FloorType : piece_type) : void =
        set RootOp = vo_sizecheck:
            MinSize := vector3i{X := 3, Y := 3, Z := 1}
            PassOp := vo_split_z:
                SliceHeight := 1
                ChildOp := vo_corner_wall_split:
                    CornerOp := vo_spawn_prop{PropType := CornerType}
                    WallOp := vo_spawn_prop{PropType := WallType}
            FailOp := vo_spawn_prop{PropType := FloorType}


# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#  SECTION 4: WAVE FUNCTION COLLAPSE (2D TILES)
#
#  Every adjacent tile pair must satisfy edge constraints.
#  Algorithm: Init -> find lowest entropy -> collapse -> propagate -> repeat
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

# Edge label: symmetric labels match themselves; asymmetric must pair
wfc_edge_label := struct<computes><concrete>:
    Name<public> : string = ""
    Symmetric<public> : logic = true
    PairName<public> : string = ""

# Tile: 4 edge labels clockwise from +Y, with spawn weight
wfc_tile := struct<computes><concrete>:
    Name<public> : string = ""
    PropType<public> : piece_type = piece_type{}
    EdgePosY<public> : wfc_edge_label = wfc_edge_label{}
    EdgePosX<public> : wfc_edge_label = wfc_edge_label{}
    EdgeNegY<public> : wfc_edge_label = wfc_edge_label{}
    EdgeNegX<public> : wfc_edge_label = wfc_edge_label{}
    Weight<public> : float = 1.0

wfc_cell := class:
    var Possibilities : []int = array{}
    var IsCollapsed : logic = false
    var ChosenTile : int = -1

wfc_direction := enum:
    PosY
    PosX
    NegY
    NegX

wfc_solver := class:
    Logger : log = log{Channel := log_channel{}}
    Tiles : []wfc_tile = array{}
    Width : int = 10
    Height : int = 10
    var Cells : []wfc_cell = array{}

    Init() : void =
        TileCount := Tiles.Length
        AllPossibilities := for (I := 0..TileCount - 1): I
        TotalCells := Width * Height
        set Cells = for (I := 0..TotalCells - 1):
            wfc_cell{Possibilities := AllPossibilities}

    CellIndex(X : int, Y : int)<decides><transacts> : int =
        Idx := X + (Y * Width)
        Idx >= 0
        Idx < Width * Height
        Idx

    FindLowestEntropy()<decides><transacts> : int =
        var BestIdx : int = -1
        var BestCount : int = 999999
        for (I := 0..Cells.Length - 1):
            if:
                Cell := Cells[I]
                not Cell.IsCollapsed
                Cell.Possibilities.Length < BestCount
                Cell.Possibilities.Length > 0
            then:
                set BestIdx = I
                set BestCount = Cell.Possibilities.Length
        BestIdx >= 0
        BestIdx

    CollapseCell(CellIdx : int) : void =
        if:
            Cell := Cells[CellIdx]
            not Cell.IsCollapsed
            Cell.Possibilities.Length > 0
        then:
            RandomIdx := GetRandomInt(0, Cell.Possibilities.Length - 1)
            if (ChosenTileIdx := Cell.Possibilities[RandomIdx]):
                set Cell.IsCollapsed = true
                set Cell.ChosenTile = ChosenTileIdx
                set Cell.Possibilities = array{ChosenTileIdx}

    Propagate(CellIdx : int) : void =
        CellX := CellIdx - ((CellIdx / Width) * Width)
        CellY := CellIdx / Width
        if (Cell := Cells[CellIdx]):
            NeighborOffsets := array:
                vector2i{X := 0, Y := 1}
                vector2i{X := 1, Y := 0}
                vector2i{X := 0, Y := -1}
                vector2i{X := -1, Y := 0}
            Directions := array:
                wfc_direction.PosY
                wfc_direction.PosX
                wfc_direction.NegY
                wfc_direction.NegX
            for (DirI := 0..3):
                if:
                    Offset := NeighborOffsets[DirI]
                    Dir := Directions[DirI]
                    NX := CellX + Offset.X
                    NY := CellY + Offset.Y
                    NIdx := CellIndex[NX, NY]
                    Neighbor := Cells[NIdx]
                    not Neighbor.IsCollapsed
                then:
                    ValidLabels := GetValidLabelsForDirection(Cell, Dir)
                    OppositeDir := GetOppositeDirection(Dir)
                    NewPossibilities := for:
                        PIdx := 0..Neighbor.Possibilities.Length - 1
                        TileIdx := Neighbor.Possibilities[PIdx]
                        Tile := Tiles[TileIdx]
                        TileLabel := GetEdgeLabel(Tile, OppositeDir)
                        LabelsMatch[ValidLabels, TileLabel]
                    do:
                        TileIdx
                    if (NewPossibilities.Length < Neighbor.Possibilities.Length):
                        set Neighbor.Possibilities = NewPossibilities
                        Propagate(NIdx)

    GetValidLabelsForDirection(Cell : wfc_cell, Dir : wfc_direction) : []wfc_edge_label =
        for:
            PIdx := 0..Cell.Possibilities.Length - 1
            TileIdx := Cell.Possibilities[PIdx]
            Tile := Tiles[TileIdx]
        do:
            GetEdgeLabel(Tile, Dir)

    GetEdgeLabel(Tile : wfc_tile, Dir : wfc_direction) : wfc_edge_label =
        if (Dir = wfc_direction.PosY): Tile.EdgePosY
        else if (Dir = wfc_direction.PosX): Tile.EdgePosX
        else if (Dir = wfc_direction.NegY): Tile.EdgeNegY
        else: Tile.EdgeNegX

    GetOppositeDirection(Dir : wfc_direction) : wfc_direction =
        if (Dir = wfc_direction.PosY): wfc_direction.NegY
        else if (Dir = wfc_direction.PosX): wfc_direction.NegX
        else if (Dir = wfc_direction.NegY): wfc_direction.PosY
        else: wfc_direction.PosX

    LabelsMatch(ValidLabels : []wfc_edge_label, TestLabel : wfc_edge_label)<decides><transacts> : void =
        for (Label : ValidLabels):
            if (Label.Symmetric? and TestLabel.Symmetric?):
                if (Label.Name = TestLabel.Name):
                    return
            else:
                if (Label.Name = TestLabel.PairName or Label.PairName = TestLabel.Name):
                    return
        false?

    Solve() : void =
        Init()
        var Iterations : int = 0
        MaxIterations := Width * Height
        loop:
            if (Iterations >= MaxIterations): break
            set Iterations += 1
            if (CellIdx := FindLowestEntropy[]):
                CollapseCell(CellIdx)
                Propagate(CellIdx)
            else:
                break
        Logger.Print("WFC: Solved in {Iterations} iterations")


# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#  SECTION 5: WFC ARENA DEVICE
#
#  Shows how to define a tile catalog and use the WFC solver.
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

wfc_arena_generator := class(creative_device):

    Logger : log = log{Channel := log_channel{}}

    @editable GridWidth : int = 10
    @editable GridHeight : int = 10
    @editable CellSizeCm : float = 500.0

    @editable OpenFloorProp : creative_prop_asset = DefaultCreativePropAsset
    @editable WallNorthProp : creative_prop_asset = DefaultCreativePropAsset
    @editable CornerNEProp : creative_prop_asset = DefaultCreativePropAsset
    @editable PillarProp : creative_prop_asset = DefaultCreativePropAsset

    var SpawnedProps : []creative_prop = array{}

    OnBegin<override>()<suspends> : void =
        OpenLabel := wfc_edge_label{Name := "open", Symmetric := true}
        WallLabel := wfc_edge_label{Name := "wall", Symmetric := true}

        OpenFloorType := piece_type{Name := "open_floor"}
        WallNorthType := piece_type{Name := "wall_north"}
        CornerNEType := piece_type{Name := "corner_ne"}
        PillarType := piece_type{Name := "pillar"}

        TileCatalog := array:
            wfc_tile:
                Name := "open_floor"
                PropType := OpenFloorType
                EdgePosY := OpenLabel
                EdgePosX := OpenLabel
                EdgeNegY := OpenLabel
                EdgeNegX := OpenLabel
                Weight := 5.0
            wfc_tile:
                Name := "wall_north"
                PropType := WallNorthType
                EdgePosY := WallLabel
                EdgePosX := OpenLabel
                EdgeNegY := OpenLabel
                EdgeNegX := OpenLabel
                Weight := 1.0
            wfc_tile:
                Name := "corner_ne"
                PropType := CornerNEType
                EdgePosY := WallLabel
                EdgePosX := WallLabel
                EdgeNegY := OpenLabel
                EdgeNegX := OpenLabel
                Weight := 0.5
            wfc_tile:
                Name := "pillar"
                PropType := PillarType
                EdgePosY := WallLabel
                EdgePosX := WallLabel
                EdgeNegY := WallLabel
                EdgeNegX := WallLabel
                Weight := 0.1

        Solver := wfc_solver:
            Tiles := TileCatalog
            Width := GridWidth
            Height := GridHeight
        Solver.Solve()

        Origin := Self.GetTransform().Translation
        for (Y := 0..GridHeight - 1, X := 0..GridWidth - 1):
            if:
                CellIdx := Solver.CellIndex[X, Y]
                Cell := Solver.Cells[CellIdx]
                Cell.IsCollapsed
                TileIdx := Cell.ChosenTile
                TileIdx >= 0
                Tile := TileCatalog[TileIdx]
            then:
                WorldPos := vector3:
                    X := Origin.X + (X * CellSizeCm)
                    Y := Origin.Y + (Y * CellSizeCm)
                    Z := Origin.Z

                var Asset : creative_prop_asset = PillarProp
                if (Tile.PropType.Name = "open_floor"):
                    set Asset = OpenFloorProp
                else if (Tile.PropType.Name = "wall_north"):
                    set Asset = WallNorthProp
                else if (Tile.PropType.Name = "corner_ne"):
                    set Asset = CornerNEProp

                SpawnResult := SpawnProp(Asset, WorldPos, IdentityRotation())
                if (Prop := SpawnResult(0)?):
                    set SpawnedProps += array{Prop}

        Logger.Print("WFC Arena: {SpawnedProps.Length} props on {GridWidth}x{GridHeight} grid")
