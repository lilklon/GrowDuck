# /UnrealEngine.com/Temporary/Diagnostics - Diagnostics Module

**Import:** `using { /UnrealEngine.com/Temporary/Diagnostics }`

## Classes

### `log_channel`
Base class used to define log channels. When printing a message to a log, the log channel class name will be prefixed to the output message.

**Usage:**
```verse
my_log_channel := class(log_channel):
    # Custom log channel
```

### `log`
Log class to send messages to the default log.

**Usage:**
```verse
Log := log{Channel := my_log_channel}
Log.Print("Hello from my channel")
```

### `debug_draw_channel`
Base class for defining debug draw channels.

### `debug_draw`
Debug draw class to draw debug shapes on screen.

---

## Enumerations

### `log_level`
Log levels available for various log commands.

### `debug_draw_duration_policy`
Enumerated presets for policies describing a desired draw duration.
