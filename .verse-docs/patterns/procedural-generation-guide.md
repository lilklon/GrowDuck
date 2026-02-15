# Procedural Generation Quick Reference (UEFN Verse)

## Which Technique?

| Technique | Best For | Output |
|-----------|----------|--------|
| **Grid-Based** | Dungeons, arenas, roguelikes | Rooms + corridors |
| **Shape Grammar** | 3D buildings, multi-floor | Hierarchical subdivision |
| **WFC** | Tile terrain, parks, organic | Constraint-satisfying tiles |

Decision: rooms with corridors = Grid-Based. Multi-story buildings = Shape Grammar. Organic tile layouts = WFC.

---

## UEFN Constraints

| Constraint | Workaround |
|-----------|------------|
| `creative_prop_asset` not constructible in code | `@editable` fields + piece_type proxy pattern |
| Array `+=` is O(N) per call (copies whole array) | `for`-expressions for batch construction |
| `[][]` copies inner array on first `[]` | Flatten to 1D with index math |
| `.Length` copies the array | Track size in separate `var` |
| Large arrays copied on pass-by-value | Put in class, call methods on it |
| No bitwise ops | `Mod[value, N]` replaces `value & (N-1)` |

---

## SpawnProp API

```verse
# 3-arg form (default scale -- most common):
SpawnResult := SpawnProp(Asset, WorldPos, IdentityRotation())
if (Prop := SpawnResult(0)?):
    # success

# 2-arg form (custom scale):
T := transform{Translation := Pos, Rotation := rotation{}, Scale := vector3{X:=2.0, Y:=2.0, Z:=2.0}}
SpawnResult := SpawnProp(Asset, T)
if (Prop := SpawnResult(0)?):
    # success
```

## creative_prop_asset Pattern

```verse
# Proxy identifier (Verse-side)
MyWallProp : piece_type := piece_type{Name := "wall"}

# Editable asset (assigned in UEFN editor)
@editable
BP_Wall : creative_prop_asset = DefaultCreativePropAsset

# Lookup function mapping proxy -> asset
GetAsset(Type : piece_type) : creative_prop_asset =
    if (Type.Name = "wall"): BP_Wall
    else: DefaultAsset
```

---

## Perlin Noise (Pure Verse — from StormBox)

No bitwise ops in Verse, so use `Mod[value, N]` instead of `& (N-1)`.

```verse
# Factory + permutation table
NewPerlinNoise(?Octaves : int = 3, ?Frequency : float = 0.005, ?Scale : float = 1.0, ?Wrap : int = 256)<transacts> : perlin_noise =
    perlin_noise:
        Octaves := Octaves
        Frequency := Frequency
        Scale := Scale
        Permutations := PermutationTable(Wrap)
        Wrap := Wrap

PermutationTable(Wrap : int)<transacts>:[]int =
    Shuffled := Shuffle(for(I := 0..Wrap - 1) { I })
    Shuffled + Shuffled  # Double to avoid bounds issues on Permutations[X + 1]

# Fractal brownian motion (main API)
FractalBrownianMotion2D(X : float, Y : float)<transacts>:float =
    NewX := X * Scale
    NewY := Y * Scale
    var Result : float = 0.0
    var Amplitude : float = 1.0
    var Freq : float = Frequency
    for(Octave := 0..Octaves - 1, N := Amplitude * Noise2D[NewX * Freq, NewY * Freq]):
        set Result += N
        set Amplitude *= 0.5
        set Freq *= 2.0
    return Result

# Gradient vectors (Mod replaces bitwise AND)
GetConstantVector2(PValue : int)<transacts><decides>:vector2 =
    H : int = Mod[PValue, 4]
    if(H = 0):      vector2{X := 1.0, Y := 1.0}
    else if(H = 1):  vector2{X := -1.0, Y := 1.0}
    else if(H = 2):  vector2{X := -1.0, Y := -1.0}
    else:            vector2{X := 1.0, Y := -1.0}

# Smoothstep: 6t^5 - 15t^4 + 10t^3
Fade(T : float)<transacts>:float =
    ((6 * T - 15.0) * T + 10.0) * T * T * T
```

---

## Chunk-Based Terrain (from StormBox)

```verse
# Nested 2D map — two-step insertion (try inner map, else create new inner)
var ChunkMap : [int][int]sbi_environment_chunk = map{}
if {set ChunkMap[X][Y] = NewChunk}
else if {set ChunkMap[X] = map{Y => NewChunk}}

# Builder queue with race termination
ProcessChunkQueue()<suspends>:void =
    race:
        GlobalEnvGenData.AllChunksGeneratedEvent.Await()
        loop:
            ChunkQueuedEvent.Await()
            loop:
                if(not ChunkQueue.IsEmpty[], PolledChunk := ChunkQueue.Poll[]):
                    SpawnInstaFix(BuildChunk, (PolledChunk, GlobalEnvGenData))
                else:
                    break

# Yield during heavy loops to prevent UEFN timeout
AwaitServerTicks(X : int)<suspends>:void =
    for(I := 0..X-1):
        Sleep(0.0)

# Completion tracking: counter + event
AwaitChunksGenerated()<suspends>:void =
    loop:
        GlobalChunkGeneratedEvent.Await()
        set ChunksGenerated += 1
        if(ChunksGenerated >= ChunkTotal):
            AllChunksGeneratedEvent.Signal()
            break
```

---

## Spatial Lookup (from StormBox)

```verse
# Tuple-keyed map for O(1) spatial lookup
var GridPoints : [comparable]?sbi_grid_point = map{}

GetGridPointAt(Location : vector3)<transacts><decides>:?sbi_grid_point =
    GridPoints[(Location.X, Location.Y, Location.Z)]

# Option accumulator — idiomatic min/max pattern
GetClosestHumidityPoint(V3 : vector3, EnvGenData : sbi_environment_generation_data)<transacts>:?sbi_humidity_point =
    var MaybeClosest : ?sbi_humidity_point = false
    for(HP : EnvGenData.HumidityPoints):
        if(Closest := MaybeClosest?):
            if(DistanceXY(HP.Location, V3) < DistanceXY(Closest.Location, V3)):
                set MaybeClosest = option{HP}
        else:
            set MaybeClosest = option{HP}
    return MaybeClosest

# Biome from temperature (Perlin) x humidity (nearest point)
GetTemperature(V3 : vector3, EnvGenData : sbi_environment_generation_data)<transacts>:float =
    Remap(EnvGenData.BiomePerlinNoise.FractalBrownianMotion2D(V3.X, V3.Y), -1.0, 1.0, 0.0, 1.0)
```

---

## Verse Performance Rules

1. **Array construction**: `Result := for (I := 0..N-1): Expr` is O(N). `loop { set arr += array{e} }` is O(N^2).
2. **Flatten to 1D**: `Idx := X + (Y * Width)`. Never use `[][]`.
3. **Avoid .Length on large arrays**: It copies the array. Track size in a `var`.
4. **Don't pass large arrays by value**: Put in a class, call methods on it.
5. **Yield in heavy loops**: `Sleep(0.0)` or `AwaitServerTicks(N)` to prevent UEFN timeout.
6. **Profile**: Use `profile{}` macro to find bottlenecks.

---

## Pattern Summary

| Pattern | Example |
|---------|---------|
| Nested map insertion | `if {set Map[X][Y] = V} else if {set Map[X] = map{Y => V}}` |
| Tuple-keyed map | `GridPoints[(X, Y, Z)]` for O(1) spatial lookup |
| Option accumulator | `var MaybeClosest : ?T = false` then conditionally update |
| Mod[] for bitwise | `Mod[PValue, 4]` replaces `PValue & 3` |
| AwaitServerTicks | `for(I := 0..X-1): Sleep(0.0)` to prevent timeout |
| Dispose on failure | `if(not Valid?): Prop.Dispose()` |
| Counter + event | Increment count, signal event at threshold |

---

## References

- [Epic: Procedural Building Template](https://dev.epicgames.com/documentation/en-us/fortnite/procedural-building-template-in-unreal-editor-for-fortnite) -- Shape Grammar + WFC in Verse, voxel grid, SpawnProp API
- [ZeroYaHero/StormBox](https://github.com/ZeroYaHero/StormBox) -- Perlin noise, chunks, biomes, concurrency patterns
- [MarcelSunyer/Procedural_Generation_UnrealEngine5](https://github.com/MarcelSunyer/Procedural_Generation_UnrealEngine5) -- Grid-based room placement in UE5
- [Vazgriz: Procedural Dungeons (Delaunay/MST)](https://vazgriz.com/119/procedurally-generated-dungeons/)
- [TinyKeep Algorithm](https://www.gamedeveloper.com/programming/procedural-dungeon-generation-algorithm)
