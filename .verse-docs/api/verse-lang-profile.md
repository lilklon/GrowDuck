# Profile Expression in Verse

> Source: https://dev.epicgames.com/documentation/en-us/fortnite/profile-in-verse

## Overview

The `profile` expression enables code instrumentation to measure performance by tracking execution time in milliseconds.

## Syntax

```verse
code-before
profile:
    code-to-measure
code-after
```

## Basic Usage

When executed, the `profile` expression prints elapsed time to the Output Log in UEFN with the format:
```
LogVerse: VerseProfile: 0.023900 ms
```

## Tagged Profiling

Add a descriptive string tag to organize output:

```verse
profile("User String to Categorize Output"):
    code-to-measure
```

Output format with tag:
```
LogVerse: VerseProfile: User String to Categorize Output 0.023900 ms
```

## Result Pass-Through

The `profile` expression passes result values like `if` expressions, allowing function results to be captured:

```verse
ResultOfFunction := profile("MyFunction"):
    MyFunction()
```

## Defer Expression Interaction

When `defer` exists within a `profile` block, the `defer` code executes last but remains profiled:

```verse
MyFunction1():void=
    defer:
        MyFunction2() # code is not profiled
    profile:
        defer:
            MyFunction3() # code is profiled and run last
        MyFunction4()  # code is profiled and run first
```

## Tips and Best Practices

- "The timings reported by the `profile` expressions are not deterministic for a given piece of code" due to game state, player count, server load, and network latency
- Profile multiple times to identify best, average, and worst cases
- Profiling adds overhead from logging and string interpolation; keep tags simple
- Avoid nesting `profile` expressions as inner overhead affects outer measurements
- Remove `profile` from shipping builds; current implementation doesn't exclude them from production code

## Known Limitations

**Async Restrictions:**
Cannot call async code within `profile` blocks, though `profile` can exist in `<suspends>` functions:

```verse
MyAsyncFunction()<suspends>:void=
    profile: # Allowed inside <suspends> function
        MyRandomInt := GetRandomInt(10, 100) # Allowed inside profile
        Sleep(0.0) # Not allowed inside profile
```

**Static Initialization:**
Cannot use `profile` with class member static data initialization:

```verse
my_class := class:
    Value:int = profile{ 1 + 2 + 3 }
```
