# /Verse.org/Concurrency - Concurrency Module

**Import:** `using { /Verse.org/Concurrency }`

## Classes and Structs

### `task(t)`
A generic task type for handling concurrent operations with type parameter `t`.

---

## Interfaces

### `awaitable`
A parametric interface implemented by events with a `payload` that can be waited on. Matched with `signalable`.

---

## Functions

### `task`
A function for creating or managing task instances in concurrent programming contexts.

---

## Usage Notes

The Concurrency module provides primitives for Verse's async/concurrent programming model. Key concurrency patterns in Verse include:

- **sync** - Run multiple expressions concurrently, complete when all finish
- **race** - Run multiple expressions concurrently, complete when first finishes (cancel others)
- **rush** - Run multiple expressions concurrently, complete when first finishes (don't cancel others)
- **branch** - Start concurrent expression without waiting
- **spawn** - Spawn a new concurrent task

These keywords are part of the Verse language itself. The Concurrency module provides the underlying types (`task`, `awaitable`) that support these patterns.
