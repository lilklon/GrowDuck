# /Verse.org/SpatialMath - Spatial Math (Right-Handed)

**Import:** `using { /Verse.org/SpatialMath }`

> **Note:** This is the Verse.org SpatialMath module which uses **right-handed** conventions.
> For UEFN/Unreal's **left-handed** coordinate system, see `/UnrealEngine.com/Temporary/SpatialMath`.

## Classes and Structs

### `vector3`
3-dimensional vector with `float` components.

### `rotation`
Represents rotational transformations.

### `transform`
A combination of scale, rotation, and translation, applied in that order.

---

## Rotation Functions

### Creation
| Function | Description |
|----------|-------------|
| `MakeRotationRadians(Axis:vector3, Angle:float):rotation` | Creates rotation from axis and angle in radians (right-handed) |
| `MakeRotationDegrees(Axis:vector3, Angle:float):rotation` | Degrees version |
| `MakeRotationFromYawPitchRollRadians(Yaw:float, Pitch:float, Roll:float):rotation` | Creates rotation by applying yaw, pitch, then roll |
| `MakeRotationFromYawPitchRollDegrees(Yaw:float, Pitch:float, Roll:float):rotation` | Degrees version |
| `MakeRotationFromEulerRadians(Left:float, Up:float, Forward:float):rotation` | Creates rotation from Euler angles |
| `MakeRotationFromEulerDegrees(Left:float, Up:float, Forward:float):rotation` | Degrees version |
| `IdentityRotation():rotation` | Makes the identity rotation |
| `MakeShortestRotationBetween(Initial:vector3, Final:vector3):rotation` | Creates shortest rotation between two vectors |

### Operations
| Function | Description |
|----------|-------------|
| `Distance(R1:rotation, R2:rotation):float` | Distance between rotations (0.0 to 1.0) |
| `AngularDistanceRadians(R1:rotation, R2:rotation):float` | Smallest angular distance in radians |
| `AngularDistanceDegrees(R1:rotation, R2:rotation):float` | Degrees version |
| `operator'*'(Pre:rotation, Post:rotation):rotation` | Composition |
| `operator'*'(V:vector3, R:rotation):vector3` | Apply rotation to vector |
| `Slerp(From:rotation, To:rotation, Ratio:float):rotation` | Spherical linear interpolation |

### Extensions
| Extension | Description |
|-----------|-------------|
| `(R:rotation).Invert():rotation` | Invert rotation |
| `(R:rotation).GetAngleDegrees():float` | Get angle in degrees |
| `(R:rotation).GetAngleRadians():float` | Get angle in radians |
| `(R:rotation).GetAxis():vector3` | Extract rotation axis |
| `(R:rotation).GetEulerDegrees():vector3` | Get Euler angles (degrees) |
| `(R:rotation).GetEulerRadians():vector3` | Get Euler angles (radians) |
| `(R:rotation).GetYawPitchRollDegrees():vector3` | Get yaw/pitch/roll (degrees) |
| `(R:rotation).GetYawPitchRollRadians():vector3` | Get yaw/pitch/roll (radians) |
| `(R:rotation).GetForwardAxis():vector3` | Get forward direction |
| `(R:rotation).GetLeftAxis():vector3` | Get left direction |
| `(R:rotation).GetUpAxis():vector3` | Get up direction |
| `(R:rotation).IsFinite()<decides><transacts>:void` | Check rotation validity |

---

## Vector Operations

### Distance
| Function | Description |
|----------|-------------|
| `Distance(V1:vector3, V2:vector3):float` | Euclidean distance |
| `DistanceSquared(V1:vector3, V2:vector3):float` | Squared Euclidean distance |
| `DistanceForwardLeft(V1:vector3, V2:vector3):float` | 2D distance ignoring Up component |
| `DistanceSquaredForwardLeft(V1:vector3, V2:vector3):float` | Squared 2D distance |

### Products
| Function | Description |
|----------|-------------|
| `DotProduct(V1:vector3, V2:vector3):float` | Dot product |
| `CrossProduct(V1:vector3, V2:vector3):vector3` | Right-handed cross product |
| `CrossProductLeftHanded(V1:vector3, V2:vector3):vector3` | Left-handed cross product |

### Extensions
| Extension | Description |
|-----------|-------------|
| `(V:vector3).Length():float` | Vector magnitude |
| `(V:vector3).LengthSquared():float` | Squared magnitude |
| `(V:vector3).LengthForwardLeft():float` | 2D magnitude (ignoring Up) |
| `(V:vector3).LengthSquaredForwardLeft():float` | Squared 2D magnitude |
| `(V:vector3).MakeUnitVector()<decides><transacts>:vector3` | Normalize |
| `(V:vector3).IsFinite()<decides><transacts>:void` | Validity check |
| `(V:vector3).IsAlmostZero()<decides><transacts>:void` | Near-zero check |

### Reflection
| Function | Description |
|----------|-------------|
| `ReflectVector(Direction:vector3, Normal:vector3):vector3` | Reflect direction across surface normal |

### Arithmetic Operators
| Operator | Description |
|----------|-------------|
| `operator'+'(L:vector3, R:vector3):vector3` | Component-wise addition |
| `operator'-'(L:vector3, R:vector3):vector3` | Component-wise subtraction |
| `prefix'-'(V:vector3):vector3` | Negation |
| `operator'*'(L:vector3, R:vector3):vector3` | Component-wise multiplication |
| `operator'*'(V:vector3, S:float):vector3` | Scalar multiplication |
| `operator'*'(S:float, V:vector3):vector3` | Scalar multiplication |
| `operator'/'(L:vector3, R:vector3):vector3` | Component-wise division |
| `operator'/'(V:vector3, S:float):vector3` | Scalar division |

---

## Transform Operations

| Function | Description |
|----------|-------------|
| `operator'*'(V:vector3, T:transform):vector3` | Apply transform to vector |
| `ToString(T:transform):string` | String representation |

---

## Utility Functions

| Function | Description |
|----------|-------------|
| `DegreesToRadians(Degrees:float):float` | Angle conversion |
| `RadiansToDegrees(Radians:float):float` | Angle conversion |
| `Lerp(From:vector3, To:vector3, P:float):vector3` | Linear interpolation |
| `IsAlmostEqual(V1:vector3, V2:vector3, Tol:float)<decides><transacts>:void` | Tolerance-based equality |
| `ToString(V:vector3):string` | String representation |
| `ToString(R:rotation):string` | Axis/degrees format |
