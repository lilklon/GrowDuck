# /Verse.org/Random - Random Number Generation

**Import:** `using { /Verse.org/Random }`

## Functions

### `GetRandomFloat(Low:float, High:float):float`
Returns a random `float` between `Low` and `High`, inclusive.

### `GetRandomInt(Low:int, High:int):int`
Returns a uniformly distributed, cryptographically-secure random `int` between `Low` and `High`, inclusive. (`Low` and `High` can be out of order.)

### `Shuffle(Input:[]t):[]t`
Makes an `array` with the same elements as `Input` shuffled in a random order.
