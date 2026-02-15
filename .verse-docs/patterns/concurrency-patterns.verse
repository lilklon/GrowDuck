using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

# ============================================================================
# Concurrency Patterns - race, sync, branch, spawn, and loop+Sleep
# ============================================================================
# Demonstrates:
#   1. race{} - first expression to complete wins, others are cancelled
#   2. sync{} - wait for ALL expressions to complete
#   3. branch{} - fire-and-forget (structured, cancelled when parent ends)
#   4. spawn{} - fire-and-forget (unstructured, outlives parent scope)
#   5. loop{} with Sleep() for periodic updates
#   6. Combining patterns for real game scenarios
# ============================================================================

# --- Localized messages ---
TimeoutMessage<localizes>: message = "Time's up!"
ReadyMessage<localizes>: message = "Ready!"

# ============================================================================
# Concurrency Example Device
# ============================================================================

concurrency_example := class(creative_device):

    # --- Editable device references ---
    @editable
    StartTrigger: trigger_device = trigger_device{}

    @editable
    EndTrigger: trigger_device = trigger_device{}

    @editable
    ZoneTriggers: []trigger_device = array{}

    @editable
    TimeLimitSeconds: float = 60.0

    # --- Internal state ---
    var IsRunning: logic = false
    var TickCount: int = 0
    CompletionEvent: event() = event(){}

    # =========================================================================
    # LIFECYCLE
    # =========================================================================

    OnBegin<override>()<suspends>: void =
        Print("[Concurrency] Initialized")

        # Wait for start trigger, then run the main game loop
        loop:
            StartTrigger.TriggeredEvent.Await()
            Print("[Concurrency] Game started!")
            set IsRunning = true
            RunGameRound()
            set IsRunning = false
            Print("[Concurrency] Round ended, waiting for next start...")

    # =========================================================================
    # PATTERN 1: race{} - First to finish wins
    # =========================================================================
    # race{} runs multiple expressions concurrently. When the FIRST one
    # completes, all others are cancelled. The result of the winner is returned.
    #
    # Common use: timeout vs. event (whichever happens first).

    RunGameRound()<suspends>: void =
        # Race between timeout and player completing the objective
        RaceResult := race:
            # Expression 1: Timer countdown
            TimerExpired()
            # Expression 2: Player triggers the end device
            PlayerCompletedObjective()

        # Only one of the above will complete; the other is cancelled
        Print("[Race] Round ended with result: {RaceResult}")

    TimerExpired()<suspends>: int =
        Sleep(TimeLimitSeconds)
        Print("[Race] Time expired!")
        0  # Return 0 to indicate timeout

    PlayerCompletedObjective()<suspends>: int =
        EndTrigger.TriggeredEvent.Await()
        Print("[Race] Player completed objective!")
        1  # Return 1 to indicate player success

    # =========================================================================
    # PATTERN 1b: race{} with event and periodic updates
    # =========================================================================
    # A common real-world pattern: race a countdown (with UI updates each
    # second) against an event that ends the countdown early.

    RunCountdownWithEarlyExit(DurationSeconds: float)<suspends>: void =
        race:
            # Path A: Tick-by-tick countdown
            CountdownLoop(DurationSeconds)
            # Path B: Trigger ends it early
            EndTrigger.TriggeredEvent.Await()

    CountdownLoop(DurationSeconds: float)<suspends>: void =
        var Remaining: float = DurationSeconds
        loop:
            if (Remaining <= 0.0):
                break
            Print("[Countdown] {Remaining}s remaining")
            Sleep(1.0)
            set Remaining -= 1.0
        Print("[Countdown] Finished!")

    # =========================================================================
    # PATTERN 2: sync{} - Wait for ALL to complete
    # =========================================================================
    # sync{} runs multiple expressions concurrently and waits for ALL
    # of them to finish before proceeding. Useful when you need multiple
    # conditions to be met.

    WaitForAllZonesCleared()<suspends>: void =
        Print("[Sync] Waiting for all zone triggers...")

        # This only completes when EVERY trigger has been activated
        sync:
            WaitForZone(0)
            WaitForZone(1)
            WaitForZone(2)

        Print("[Sync] All 3 zones cleared!")

    WaitForZone(Index: int)<suspends>: void =
        if (Trigger := ZoneTriggers[Index]):
            Trigger.TriggeredEvent.Await()
            Print("[Sync] Zone {Index} cleared!")

    # =========================================================================
    # PATTERN 2b: sync{} with timeout using race+sync combo
    # =========================================================================
    # "Wait for all zones, but give up after 60 seconds."

    WaitForAllZonesWithTimeout()<suspends>: void =
        race:
            # Path A: All zones must clear
            block:
                sync:
                    WaitForZone(0)
                    WaitForZone(1)
                    WaitForZone(2)
                Print("[Sync+Race] All zones cleared in time!")
            # Path B: Timeout
            block:
                Sleep(60.0)
                Print("[Sync+Race] Timeout! Not all zones cleared.")

    # =========================================================================
    # PATTERN 3: branch{} - Structured fire-and-forget
    # =========================================================================
    # branch{} starts a concurrent task that runs alongside the parent.
    # IMPORTANT: branch tasks are CANCELLED when the parent scope exits.
    # Use branch when the task should only live as long as the parent.

    RunWithPeriodicEffects()<suspends>: void =
        # branch runs alongside the race below and is cancelled when race ends
        branch:
            PeriodicEffectLoop()

        # Main logic - when this race finishes, the branch above is cancelled
        race:
            TimerExpired()
            PlayerCompletedObjective()

        Print("[Branch] Round over - periodic effects automatically stopped")

    PeriodicEffectLoop()<suspends>: void =
        loop:
            Print("[Branch] Playing periodic effect...")
            # In real code: trigger a VFX device, play a sound, etc.
            Sleep(5.0)

    # =========================================================================
    # PATTERN 4: spawn{} - Unstructured fire-and-forget
    # =========================================================================
    # spawn{} creates a task that is NOT tied to the parent scope.
    # The spawned task keeps running even after the function that
    # spawned it returns. Use spawn when the task must outlive its creator.
    #
    # spawn{} requires a <suspends> context to call, but the spawned
    # task itself becomes independent.

    StartBackgroundTask(): void =
        # spawn can be called from non-suspends functions
        spawn{ BackgroundWorker() }
        Print("[Spawn] Background worker started (will outlive this function)")

    BackgroundWorker()<suspends>: void =
        var Count: int = 0
        loop:
            Sleep(10.0)
            set Count += 1
            Print("[Spawn] Background tick #{Count}")

    # spawn is commonly used when you need to start an async task
    # from a non-async callback (like an event handler):
    OnSomethingHappened(Agent: agent): void =
        # This callback is not <suspends>, so we can't use Sleep or Await.
        # Use spawn to kick off async work from here.
        spawn{ DoAsyncWork(Agent) }

    DoAsyncWork(Agent: agent)<suspends>: void =
        Sleep(2.0)
        Print("[Spawn] Async work complete for agent")

    # =========================================================================
    # PATTERN 5: loop{} with Sleep() for periodic updates
    # =========================================================================
    # The most common pattern for "do something every N seconds."
    # Always include Sleep in the loop to avoid an infinite spin.

    RunPeriodicUpdate()<suspends>: void =
        set TickCount = 0
        loop:
            Sleep(1.0)  # Wait 1 second between ticks
            set TickCount += 1
            Print("[Loop] Tick {TickCount}")

            # Exit condition - use break to stop the loop
            if (TickCount >= 10):
                Print("[Loop] Reached 10 ticks, stopping")
                break

    # =========================================================================
    # PATTERN 5b: Variable-rate loop
    # =========================================================================
    # Sometimes you want faster updates (like for animation).

    RunFastUpdate()<suspends>: void =
        DeltaTime: float = 0.033  # ~30 FPS
        var Elapsed: float = 0.0
        loop:
            Sleep(DeltaTime)
            set Elapsed += DeltaTime

            # Do per-frame work here
            # e.g., move a prop, update a billboard, fade opacity

            if (Elapsed >= 5.0):
                break

    # =========================================================================
    # REAL SCENARIO: Game round with concurrent systems
    # =========================================================================
    # Combining all patterns into a realistic game flow.

    RunFullGameRound()<suspends>: void =
        Print("[Game] Starting round")

        # spawn background tasks that outlive this function
        spawn{ BackgroundWorker() }

        # race: main round logic vs. timeout
        race:
            block:
                # branch: periodic effects run alongside main logic
                branch:
                    PeriodicEffectLoop()

                # sync: wait for all objectives
                sync:
                    WaitForZone(0)
                    WaitForZone(1)

                Print("[Game] All objectives complete!")

            block:
                # Timeout path
                Sleep(TimeLimitSeconds)
                Print("[Game] Round timed out!")

        Print("[Game] Round over")
        # Note: BackgroundWorker from spawn{} is still running
        # Note: PeriodicEffectLoop from branch{} was cancelled when race ended

    # =========================================================================
    # PATTERN 6: Event-based coordination with custom events
    # =========================================================================
    # Using event() for cross-system communication.

    WaitForCompletion()<suspends>: void =
        CompletionEvent.Await()
        Print("[Event] Completion signaled!")

    SignalCompletion(): void =
        CompletionEvent.Signal()

    # Combine custom events with race for timeout patterns
    WaitForCompletionWithTimeout(TimeoutSeconds: float)<suspends>: logic =
        Result := race:
            block:
                CompletionEvent.Await()
                true   # Completed in time
            block:
                Sleep(TimeoutSeconds)
                false  # Timed out
        Result
