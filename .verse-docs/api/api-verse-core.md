# /Verse.org/Verse - Core Verse Types

**Import:** `using { /Verse.org/Verse }`

## Classes and Structs

### `event(t)`
A recurring, successively signaled parametric event with a payload allowing a simple mechanism to coordinate between concurrent tasks.

```verse
event<public>(t:any):event(t)
```

- **Parametric Type**: Returns a class/interface, not a direct value
- **Recurring**: Designed to signal multiple times
- **Concurrent Task Coordination**: Enables synchronization between parallel execution contexts

### `classifiable_subset(element_type)`
A container that holds a set of elements. A classifiable_subset can hold multiple elements.

### `diagnostic`
An opaque diagnostic message that only shows up in diagnostic logs.

### `locale`
Used for message localization.

### `message`
A localizable text message.

---

## Interfaces

### `cancelable`
Allows users to cancel an operation. Calling Subscribe with a callback returns a cancelable object.

### `disposable`
Implemented by classes whose instances have limited lifetimes.

### `enableable`
Implemented by classes whose instances can be enabled and disabled.

### `invalidatable`
Implemented by classes whose instances can become invalid at runtime.

### `showable`
Implemented by classes whose instances can change visibility to be shown or hidden.

### `result`
Provides result for operations that can fail or succeed.

### `signalable`
A parametric interface for events with a payload that can be signaled.

### `subscribable`
A parametric interface for events with a payload that can be subscribed to.

### `listenable`
Combines awaitable and subscribable interfaces.

---

## Mathematical Functions

### Trigonometric
| Function | Description |
|----------|-------------|
| `Sin(Val:float):float` | Sine |
| `Cos(Val:float):float` | Cosine |
| `Tan(Val:float):float` | Tangent |
| `ArcSin(Val:float):float` | Arc sine |
| `ArcCos(Val:float):float` | Arc cosine |
| `ArcTan(Val:float):float` | Arc tangent |
| `ArcTan(Y:float, X:float):float` | Two-argument arc tangent |

### Hyperbolic
| Function | Description |
|----------|-------------|
| `Sinh(Val:float):float` | Hyperbolic sine |
| `Cosh(Val:float):float` | Hyperbolic cosine |
| `Tanh(Val:float):float` | Hyperbolic tangent |
| `ArSinh(Val:float):float` | Inverse hyperbolic sine |
| `ArCosh(Val:float):float` | Inverse hyperbolic cosine |
| `ArTanh(Val:float):float` | Inverse hyperbolic tangent |

### Exponential / Logarithmic
| Function | Description |
|----------|-------------|
| `Exp(Val:float):float` | e raised to power |
| `Ln(Val:float):float` | Natural logarithm |
| `Log(Val:float):float` | Common logarithm |
| `Pow(Base:float, Exponent:float):float` | Power |

### Rounding
| Function | Description |
|----------|-------------|
| `Ceil(Val:float):int` | Ceiling (round up) |
| `Floor(Val:float):int` | Floor (round down) |
| `Round(Val:float):int` | Round to nearest |
| `Int(Val:float):int` | Convert float to int (truncate) |

### Utility
| Function | Description |
|----------|-------------|
| `Abs(Val:float):float` | Absolute value |
| `Clamp(Val:float, Min:float, Max:float):float` | Clamp value to range |
| `Min(A:float, B:float):float` | Minimum of two values |
| `Max(A:float, B:float):float` | Maximum of two values |
| `Sqrt(Val:float):float` | Square root |
| `Mod(A:int, B:int):int` | Modulo |
| `Quotient(A:int, B:int):int` | Integer quotient |
| `Sgn(Val:float):int` | Sign function |
| `Lerp(From:float, To:float, Alpha:float):float` | Linear interpolation |
| `IsAlmostEqual(A:float, B:float, Tolerance:float)<decides><transacts>:void` | Approximate equality check |

---

## Operators

### Arithmetic
| Operator | Description |
|----------|-------------|
| `+` | Addition |
| `-` | Subtraction |
| `*` | Multiplication |
| `/` | Division |
| `+=` | Add-assign |
| `-=` | Subtract-assign |
| `*=` | Multiply-assign |
| `/=` | Divide-assign |
| prefix `-` | Negation |

### Comparison
| Operator | Description |
|----------|-------------|
| `=` | Equality (failable) |
| `<>` | Inequality (failable) |
| `<` | Less than (failable) |
| `>` | Greater than (failable) |
| `<=` | Less-or-equal (failable) |
| `>=` | Greater-or-equal (failable) |

### Special
| Operator | Description |
|----------|-------------|
| `?` | Ternary/query |
| `()` | Function call |

---

## Conversion Functions

| Function | Description |
|----------|-------------|
| `ToString(Val):string` | Convert value to string |
| `Int(Val:float):int` | Convert float to int |
| `Localize(Msg:message):string` | Create string from localized message |
| `ToDiagnostic(Val):diagnostic` | Convert any Verse value to diagnostic message |

---

## Array and Collection Functions

| Function | Description |
|----------|-------------|
| `Concatenate(Arrays:[][]t):[]t` | Makes a flattened array by concatenating elements |
| `(Array:[]t).Length:int` | Extension providing array length |
| `(Map:[key]value).Length:int` | Extension providing map length |
| `Find` | Find element in array |
| `Insert` | Insert element into array |
| `Remove` | Remove element from array |
| `Slice` | Get sub-array |

---

## Utility Functions

| Function | Description |
|----------|-------------|
| `Print(Message:string, ?Color:color):void` | Writes Message to Print log and displays on client screen |
| `Join(Strings:[]string, Separator:string):string` | Concatenates Separator between elements of Strings |
| `GetSecondsSinceEpoch():float` | Returns seconds since January 1, 1970 UTC (Unix time) |
| `MakeClassifiableSubset(Elements:[]t):classifiable_subset(t)` | Constructs a classifiable_subset |
| `FitsInPlayerMap(Val):logic` | Checks if value fits in player map |
| `Err(Message:string):void` | Halts Verse runtime with error message |

---

## Constants

| Constant | Type | Description |
|----------|------|-------------|
| `Inf` | `float` | Infinity |
| `NaN` | `float` | Not-a-Number |
| `PiFloat` | `float` | Pi constant (3.14159...) |
