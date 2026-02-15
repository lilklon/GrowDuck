# /UnrealEngine.com/Temporary/SpatialMath - Spatial Math (Left-Handed)

**Import:** `using { /UnrealEngine.com/Temporary/SpatialMath }`

> **Note:** This is the UnrealEngine SpatialMath module which uses **left-handed** conventions (matching Unreal Engine).
> For Verse.org's **right-handed** coordinate system, see `/Verse.org/SpatialMath`.

## Classes and Structs

### `vector2`
2-dimensional vector with `float` components.

### `vector2i`
2-dimensional vector with `int` components.

### `vector3`
3-dimensional vector with `float` components.

### `rotation`
Represents rotational data.

### `transform`
A combination of scale, rotation, and translation, applied in that order.

---

## Rotation Functions

### Creation
| Function | Description |
|----------|-------------|
| `MakeRotation(Axis:vector3, AngleRadians:float):rotation` | Left-handed rotation from axis+angle. Identity if axis near zero |
| `MakeRotationFromYawPitchRollDegrees(Yaw:float, Pitch:float, Roll:float):rotation` | Sequential: yaw (Z, clockwise above), pitch (Y, nose-up), roll (X, clockwise +X) |
| `IdentityRotation():rotation` | Identity rotation |
| `MakeShortestRotationBetween(R1:rotation, R2:rotation):rotation` | Minimal angular rotation between rotations |
| `MakeShortestRotationBetween(V1:vector3, V2:vector3):rotation` | Minimal rotation between vectors |
| `MakeComponentWiseDeltaRotation(A:rotation, B:rotation):rotation` | Subtract Euler components, normalized |

### Interpolation
| Function | Description |
|----------|-------------|
| `Slerp(From:rotation, To:rotation, Param:float):rotation` | Spherical linear interpolation (0.0 to 1.0) |

### Distance
| Function | Description |
|----------|-------------|
| `Distance(R1:rotation, R2:rotation):float` | 0.0 (equal) to 1.0 (180 degrees apart) |
| `AngularDistance(R1:rotation, R2:rotation):float` | Smallest angular distance in radians |

---

## Rotation Extensions

### Modification
| Extension | Description |
|-----------|-------------|
| `(R:rotation).ApplyYaw(Degrees:float):rotation` | Clockwise about Z from above |
| `(R:rotation).ApplyPitch(Degrees:float):rotation` | Nose-up about Y |
| `(R:rotation).ApplyRoll(Degrees:float):rotation` | Clockwise about X along +X |
| `(R:rotation).ApplyLocalRotationY(Degrees:float):rotation` | Local Y-axis rotation |
| `(R:rotation).ApplyLocalRotationZ(Degrees:float):rotation` | Local Z-axis rotation |
| `(R:rotation).ApplyWorldRotationX(Degrees:float):rotation` | World X-axis rotation |
| `(R:rotation).ApplyWorldRotationY(Degrees:float):rotation` | World Y-axis rotation |
| `(R:rotation).ApplyWorldRotationZ(Degrees:float):rotation` | World Z-axis rotation |
| `(R:rotation).RotateBy(Other:rotation):rotation` | Compose rotations |
| `(R:rotation).UnrotateBy(Other:rotation):rotation` | Inverse rotation composition |
| `(R:rotation).Invert():rotation` | Inverse/conjugate rotation |

### Property Extraction
| Extension | Description |
|-----------|-------------|
| `(R:rotation).GetAngle():float` | Angle in radians |
| `(R:rotation).GetAxis():vector3` | Rotation axis |
| `(R:rotation).GetYawPitchRollDegrees():vector3` | Euler angles in degrees |
| `(R:rotation).GetLocalForward():vector3` | Forward direction |
| `(R:rotation).GetLocalRight():vector3` | Right direction |
| `(R:rotation).GetLocalUp():vector3` | Up direction |
| `(R:rotation).IsFinite()<decides>:void` | Check validity |

### Vector Operations
| Extension | Description |
|-----------|-------------|
| `(R:rotation).RotateVector(V:vector3):vector3` | Apply rotation to vector |
| `(R:rotation).UnrotateVector(V:vector3):vector3` | Apply inverse rotation |

---

## Vector2 Operations

### Distance
| Function | Description |
|----------|-------------|
| `Distance(V1:vector2, V2:vector2):float` | Euclidean distance |
| `DistanceSquared(V1:vector2, V2:vector2):float` | Squared distance |

### Products
| Function | Description |
|----------|-------------|
| `DotProduct(V1:vector2, V2:vector2):float` | Dot product |
| `DotProduct(V1:vector2i, V2:vector2i):int` | Integer dot product |

### Extensions
| Extension | Description |
|-----------|-------------|
| `(V:vector2).Length:float` | Magnitude |
| `(V:vector2).LengthSquared:float` | Squared magnitude |
| `(V:vector2).MakeUnitVector()<decides>:vector2` | Normalize |
| `(V:vector2).IsAlmostZero()<decides>:void` | Near-zero check |
| `(V:vector2).IsFinite()<decides>:void` | Validity check |

### Operators
| Operator | Description |
|----------|-------------|
| `prefix'-'(V:vector2):vector2` | Negate |
| `operator'+'(L:vector2, R:vector2):vector2` | Add |
| `operator'-'(L:vector2, R:vector2):vector2` | Subtract |
| `operator'*'(L:vector2, R:vector2):vector2` | Component-wise multiply |
| `operator'*'(S:float, V:vector2):vector2` | Scalar multiply |
| `operator'*'(V:vector2, S:float):vector2` | Scalar multiply |
| `operator'/'(L:vector2, R:vector2):vector2` | Component-wise divide |
| `operator'/'(V:vector2, S:float):vector2` | Scalar divide |

---

## Vector2i Operations

Same operators as vector2, with integer components.

| Function | Description |
|----------|-------------|
| `Equals(V1:vector2i, V2:vector2i)<decides>:void` | Component-wise equality |

---

## Vector3 Operations

### Distance
| Function | Description |
|----------|-------------|
| `Distance(V1:vector3, V2:vector3):float` | Euclidean distance |
| `DistanceSquared(V1:vector3, V2:vector3):float` | Squared distance |
| `DistanceXY(V1:vector3, V2:vector3):float` | 2D distance ignoring Z |
| `DistanceSquaredXY(V1:vector3, V2:vector3):float` | Squared 2D distance |

### Products
| Function | Description |
|----------|-------------|
| `DotProduct(V1:vector3, V2:vector3):float` | Dot product |
| `CrossProduct(V1:vector3, V2:vector3):vector3` | Cross product |

### Extensions
| Extension | Description |
|-----------|-------------|
| `(V:vector3).Length:float` | Magnitude |
| `(V:vector3).LengthSquared:float` | Squared magnitude |
| `(V:vector3).LengthXY:float` | 2D magnitude (ignoring Z) |
| `(V:vector3).LengthSquaredXY:float` | Squared 2D magnitude |
| `(V:vector3).MakeUnitVector()<decides>:vector3` | Normalize |
| `(V:vector3).IsAlmostZero()<decides>:void` | Near-zero check |
| `(V:vector3).IsFinite()<decides>:void` | Validity check |

### Operators
| Operator | Description |
|----------|-------------|
| `prefix'-'(V:vector3):vector3` | Negate |
| `operator'+'(L:vector3, R:vector3):vector3` | Add |
| `operator'-'(L:vector3, R:vector3):vector3` | Subtract |
| `operator'*'(L:vector3, R:vector3):vector3` | Component-wise multiply |
| `operator'*'(S:float, V:vector3):vector3` | Scalar multiply |
| `operator'*'(V:vector3, S:float):vector3` | Scalar multiply |
| `operator'/'(L:vector3, R:vector3):vector3` | Component-wise divide |
| `operator'/'(V:vector3, S:float):vector3` | Scalar divide |

---

## Reflection

| Function | Description |
|----------|-------------|
| `ReflectVector(Direction:vector3, SurfaceNormal:vector3)<decides>:vector3` | Reflect across surface. Fails if normal not normalizable |

---

## Interpolation

| Function | Description |
|----------|-------------|
| `Lerp(From:vector2, To:vector2, P:float):vector2` | Linear interpolation |
| `Lerp(From:vector3, To:vector3, P:float):vector3` | Linear interpolation |

---

## Transform Operations

| Function | Description |
|----------|-------------|
| `TransformVector(T:transform, V:vector3):vector3` | Full transform with scale |
| `TransformVectorNoScale(T:transform, V:vector3):vector3` | Rotation and translation only |

---

## Conversion Between Coordinate Systems

| Function | Description |
|----------|-------------|
| `FromVector3(V:vector3):vector3` | Position between /UnrealEngine.com and /Verse.org |
| `FromScalarVector3(V:vector3):vector3` | Scalar magnitudes between systems |
| `FromRotation(R:rotation):rotation` | Rotation between systems |
| `FromTransform(T:transform):transform` | Transform between systems |

---

## Utility Functions

| Function | Description |
|----------|-------------|
| `DegreesToRadians(Degrees:float):float` | Angle conversion |
| `RadiansToDegrees(Radians:float):float` | Angle conversion |
| `IsAlmostEqual(V1:vector3, V2:vector3, Tol:float)<decides>:void` | Tolerance-based equality |

---

## Type Conversion

| Function | Description |
|----------|-------------|
| `ToVector2(V:vector2i):vector2` | Integer to float vector |
| `ToVector2i(V:vector2):vector2i` | Float to integer vector (truncate) |

---

## String Conversion

| Function | Description |
|----------|-------------|
| `ToString(V:vector2):string` | Vector2 to string |
| `ToString(V:vector3):string` | Vector3 to string |
| `ToString(V:vector2i):string` | Vector2i to string |
| `ToString(R:rotation):string` | Axis/degrees format with left-handed sign convention |
