# Verse Language Reference - Index

> Scraped from: https://dev.epicgames.com/documentation/en-us/fortnite/verse-language-reference
> Date: 2026-02-10

This directory contains the complete Verse Language Reference documentation from Epic Games, organized into individual markdown files for AI agent reference.

## Main Reference

| File | Topic | Source URL |
|------|-------|-----------|
| [verse-lang-reference.md](verse-lang-reference.md) | Language overview and design goals | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/verse-language-reference) |
| [verse-lang-version-updates.md](verse-lang-version-updates.md) | V1 updates and deprecations | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/verse-language-version-updates-and-deprecations-in-verse) |

## Language Fundamentals

| File | Topic | Source URL |
|------|-------|-----------|
| [verse-lang-expressions.md](verse-lang-expressions.md) | Expressions (everything is an expression) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/expressions-in-verse) |
| [verse-lang-comments.md](verse-lang-comments.md) | Comment syntax (#, block, nested, indented) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/comments-in-verse) |
| [verse-lang-constants-variables.md](verse-lang-constants-variables.md) | Constants, variables, globals, persistence | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/constants-and-variables-in-verse) |
| [verse-lang-common-types.md](verse-lang-common-types.md) | Built-in types (int, float, logic, string, etc.) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/common-types-in-verse) |
| [verse-lang-operators.md](verse-lang-operators.md) | All operators with precedence table | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/operators-in-verse) |
| [verse-lang-grouping.md](verse-lang-grouping.md) | Parentheses for evaluation order | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/grouping-in-verse) |
| [verse-lang-code-blocks.md](verse-lang-code-blocks.md) | Code block formats and scoping | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/code-blocks-in-verse) |

## Functions and Failure

| File | Topic | Source URL |
|------|-------|-----------|
| [verse-lang-functions.md](verse-lang-functions.md) | Functions, parameters, overloading, effects | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/functions-in-verse) |
| [verse-lang-failure.md](verse-lang-failure.md) | Failable expressions and failure contexts | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/failure-in-verse) |
| [verse-lang-specifiers-attributes.md](verse-lang-specifiers-attributes.md) | Effect, access, class specifiers and @attributes | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/specifiers-and-attributes-in-verse) |

## Control Flow

| File | Topic | Source URL |
|------|-------|-----------|
| [verse-lang-control-flow.md](verse-lang-control-flow.md) | Control flow overview | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/control-flow-in-verse) |
| [verse-lang-if.md](verse-lang-if.md) | If/else/then expressions | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/if-in-verse) |
| [verse-lang-case.md](verse-lang-case.md) | Case/switch expressions | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/case-in-verse) |
| [verse-lang-loop.md](verse-lang-loop.md) | Loop and break | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/loop-and-break-in-verse) |
| [verse-lang-for.md](verse-lang-for.md) | For expressions (iteration, filtering, nesting) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/for-in-verse) |
| [verse-lang-defer.md](verse-lang-defer.md) | Defer (cleanup on scope exit) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/defer-in-verse) |
| [verse-lang-block.md](verse-lang-block.md) | Block expressions (nested scopes) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/block-in-verse) |
| [verse-lang-profile.md](verse-lang-profile.md) | Profile (performance instrumentation) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/profile-in-verse) |

## Time Flow and Concurrency

| File | Topic | Source URL |
|------|-------|-----------|
| [verse-lang-concurrency.md](verse-lang-concurrency.md) | Concurrency overview (async, immediate, atomic) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/concurrency-overview-in-verse) |
| [verse-lang-sync.md](verse-lang-sync.md) | Sync (wait for all) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/sync-in-verse) |
| [verse-lang-race.md](verse-lang-race.md) | Race (first wins, cancel rest) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/race-in-verse) |
| [verse-lang-rush.md](verse-lang-rush.md) | Rush (first wins, rest continue) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/rush-in-verse) |
| [verse-lang-branch.md](verse-lang-branch.md) | Branch (fire and forget, structured) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/branch-in-verse) |
| [verse-lang-spawn.md](verse-lang-spawn.md) | Spawn (fire and forget, unstructured) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/spawn-in-verse) |
| [verse-lang-task.md](verse-lang-task.md) | Task (async operation tracking) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/task-in-verse) |

## Container Types

| File | Topic | Source URL |
|------|-------|-----------|
| [verse-lang-container-types.md](verse-lang-container-types.md) | Container types overview | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/container-types-in-verse) |
| [verse-lang-option.md](verse-lang-option.md) | Option type (?type) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/option-in-verse) |
| [verse-lang-range.md](verse-lang-range.md) | Range type (0..N) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/range-in-verse) |
| [verse-lang-array.md](verse-lang-array.md) | Array type ([]type) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/array-in-verse) |
| [verse-lang-map.md](verse-lang-map.md) | Map and weak_map types | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/map-in-verse) |
| [verse-lang-tuple.md](verse-lang-tuple.md) | Tuple type (mixed-type groups) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/tuple-in-verse) |

## Composite Types

| File | Topic | Source URL |
|------|-------|-----------|
| [verse-lang-composite-types.md](verse-lang-composite-types.md) | Composite types overview | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/composite-types-in-verse) |
| [verse-lang-class.md](verse-lang-class.md) | Classes (fields, methods, inheritance, specifiers) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/class-in-verse) |
| [verse-lang-enum.md](verse-lang-enum.md) | Enums (open, closed, persistable) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/enum-in-verse) |
| [verse-lang-struct.md](verse-lang-struct.md) | Structs (value types) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/struct-in-verse) |
| [verse-lang-subclass.md](verse-lang-subclass.md) | Subclasses (inheritance, override, abstract) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/subclass-in-verse) |
| [verse-lang-interface.md](verse-lang-interface.md) | Interfaces (contracts, multiple inheritance) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/interface-in-verse) |
| [verse-lang-constructor.md](verse-lang-constructor.md) | Constructors (object creation) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/constructor-in-verse) |

## Working with Types

| File | Topic | Source URL |
|------|-------|-----------|
| [verse-lang-working-with-types.md](verse-lang-working-with-types.md) | Type operations overview | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/working-with-types-in-verse) |
| [verse-lang-type-casting.md](verse-lang-type-casting.md) | Type casting and conversion | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/type-casting-and-conversion-in-verse) |
| [verse-lang-type-aliasing.md](verse-lang-type-aliasing.md) | Type aliases | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/type-aliasing-in-verse) |
| [verse-lang-parametric-types.md](verse-lang-parametric-types.md) | Parametric/generic types | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/parametric-types-in-verse) |
| [verse-lang-type-macro.md](verse-lang-type-macro.md) | Type macro (type{}) | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/type-macro-in-verse) |

## Modules

| File | Topic | Source URL |
|------|-------|-----------|
| [verse-lang-modules-paths.md](verse-lang-modules-paths.md) | Modules, paths, using statements, access control | [Link](https://dev.epicgames.com/documentation/en-us/fortnite/modules-and-paths-in-verse) |
