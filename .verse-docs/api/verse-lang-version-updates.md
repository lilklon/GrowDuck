# Verse Language Version 1 Updates and Deprecations

> Source: https://dev.epicgames.com/documentation/en-us/fortnite/verse-language-version-updates-and-deprecations-in-verse

## Overview

"Starting November 1, 2024 in the 32.00 release, we are stabilizing the Verse language to Version 1." The upgrade is optional, though future iterations may require newer versions.

"If your project compiles in V0 without any deprecation warnings, you can upgrade to V1 without any changes to the behavior of your code."

## Changes in V1

### Failure in Set

The `set` expression can no longer execute expressions that fail.

**Before (V0):**
```verse
F():void=
    var X:int = 0
    set X = FailableExpression[]
```

**After (V1):**
```verse
var X:int = 0
Value:= FailableExpression[] or DefaultValue
set X = Value
```

### Failure in Map Literal Keys

Map literal keys cannot fail. Example: `map{ (0 = 0) =>0 }` where `0 = 0` fails is now disallowed.

### Mixing Semicolon/Comma/Newline Separators

"Previously, mixing semicolons/commas/newlines to separate sub-expressions was allowed" but created implicit block scoping. This is now disallowed.

**Before:**
```verse
PropPosition := Prop.GetTransform().Translation,
if(Round[PropPosition.Z] = Round[ROOT_POSITION.Z]) { break }
Sleep(0.0)
```

**After:**
```verse
PropPosition := Prop.GetTransform().Translation
if(Round[PropPosition.Z] = Round[ROOT_POSITION.Z]) { break }
Sleep(0.0)
```

### Unique Specifier Changes

Classes with `<unique>` now require `<allocates>` construction effect. Example: `class<unique><computes>` is disallowed.

### Function-Local Qualifiers

The `(local:)` qualifier disambiguates identifiers within functions.

```verse
ExternallyDefinedModuleA<public> := module:
    ShadowX<public>:int = 10

ModuleB := module:
    using{ExternallyDefinedModuleA}
    FooLocal():float=
        (local:)ShadowX:float = 0.0
        (local:)ShadowX
```

Additional example:
```verse
MyModule := module:
    X:int = 1
    Foo((local:)X:int):int = (MyModule:)X + (local:)X
```

### Public Fields in Structs

"All fields in structs must now be public." V1 enables struct comparison using `=`.

```verse
vector3i := struct{X:int, Y:int, Z:int}

vector3i{X:=0, Y:=0, Z:=0} = vector3i{X:=0, Y:=0, Z:=0} # succeeds
vector3i{X:=0, Y:=0, Z:=0} = vector3i{X:=0, Y:=0, Z:=1} # fails
```
