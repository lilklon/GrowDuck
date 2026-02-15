using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

# ============================================================================
# Event Handling Patterns - Subscribe, Await, and Agent/Player casting
# ============================================================================
# Demonstrates:
#   1. Subscribing to device events (trigger_device.TriggeredEvent)
#   2. Awaiting device events in a loop (TriggeredEvent.Await)
#   3. Handling elimination events (fort_character.EliminatedEvent)
#   4. Getting fort_character from agent (agent.GetFortCharacter[])
#   5. Getting player from agent (player[Agent])
#   6. Closure-class pattern for event callbacks that need extra state
# ============================================================================

# --- Localized messages ---
EliminationMessage<localizes>: message = "A player was eliminated!"
TriggerMessage<localizes>: message = "Trigger activated!"

# ============================================================================
# Main Event Handler Device
# ============================================================================

event_handling_example := class(creative_device):

    # --- Editable device references (wire in UEFN) ---

    @editable
    MainTrigger: trigger_device = trigger_device{}

    @editable
    LoopTrigger: trigger_device = trigger_device{}

    @editable
    ZoneTriggers: []trigger_device = array{}

    @editable
    PlayerSpawner: player_spawner_device = player_spawner_device{}

    # --- Internal state ---
    var TriggerCount: int = 0

    # =========================================================================
    # LIFECYCLE
    # =========================================================================

    OnBegin<override>()<suspends>: void =

        # -----------------------------------------------------------------
        # PATTERN 1: Subscribe - fire-and-forget callback
        # -----------------------------------------------------------------
        # Subscribe registers a callback function. The callback fires
        # whenever the event signals, without blocking OnBegin.
        # TriggeredEvent passes ?agent (option of agent).
        MainTrigger.TriggeredEvent.Subscribe(OnMainTriggerActivated)

        # Subscribe to player spawner (passes agent directly, not ?agent)
        PlayerSpawner.SpawnedEvent.Subscribe(OnPlayerSpawned)

        # -----------------------------------------------------------------
        # PATTERN 2: Subscribe with closure class for extra context
        # -----------------------------------------------------------------
        # When a callback needs additional state (like a zone index),
        # create a small handler class that captures that state.
        for (I := 0..ZoneTriggers.Length - 1):
            if (Trigger := ZoneTriggers[I]):
                Handler := zone_trigger_handler{
                    ZoneIndex := I,
                    Owner := Self
                }
                Trigger.TriggeredEvent.Subscribe(Handler.OnTriggered)
                Print("[Events] Registered zone trigger handler for zone {I}")

        # -----------------------------------------------------------------
        # PATTERN 3: Await in a loop - blocking wait for each event
        # -----------------------------------------------------------------
        # Await suspends the current coroutine until the event fires.
        # Wrap in loop{} to handle repeated events.
        # This runs concurrently with Subscribe callbacks above.
        spawn{ LoopTriggerMonitor() }

        # Keep OnBegin alive (required for spawn contexts to persist)
        # In a real device, you would have other logic here or use Sleep()
        Sleep(Inf)

    # =========================================================================
    # PATTERN 1: Subscribe callback - triggered by MainTrigger
    # =========================================================================
    # TriggeredEvent passes ?agent (the agent who activated the trigger).
    # The ? means it could be false if no specific agent triggered it.

    OnMainTriggerActivated(MaybeAgent: ?agent): void =
        set TriggerCount += 1
        Print("[Events] Main trigger fired! Count: {TriggerCount}")

        # --- Extract the agent from the option ---
        if (Agent := MaybeAgent?):
            Print("[Events] Triggered by an agent")

            # --- PATTERN 5: Cast agent to player ---
            # player[Agent] is a failable cast. Use if/then to handle failure.
            if (ThePlayer := player[Agent]):
                Print("[Events] Agent is a player (not an NPC)")
                # Now you can use ThePlayer with player-specific APIs
                # like GetPlayerUI, player_ui_slot, etc.

            # --- PATTERN 4: Get fort_character from agent ---
            # GetFortCharacter[] is failable (the agent might not have one)
            if (FC := Agent.GetFortCharacter[]):
                Print("[Events] Got fort_character from agent")
                # Now you can subscribe to character-specific events
                # like EliminatedEvent, DamagedEvent, etc.

    # =========================================================================
    # PATTERN 2: Closure handler callback - with zone context
    # =========================================================================
    # This is called by zone_trigger_handler instances below.

    HandleZoneTrigger(ZoneIndex: int, MaybeAgent: ?agent): void =
        if (Agent := MaybeAgent?):
            Print("[Events] Zone {ZoneIndex} triggered by agent")
        else:
            Print("[Events] Zone {ZoneIndex} triggered (no agent)")

    # =========================================================================
    # PATTERN 3: Await loop - blocking sequential event handling
    # =========================================================================

    LoopTriggerMonitor()<suspends>: void =
        var Count: int = 0
        loop:
            # Await suspends until the event fires, then returns the payload
            MaybeAgent := LoopTrigger.TriggeredEvent.Await()
            set Count += 1
            Print("[Events] Loop trigger awaited! Count: {Count}")

            if (Agent := MaybeAgent?):
                if (ThePlayer := player[Agent]):
                    Print("[Events] Loop trigger: was a player")

    # =========================================================================
    # PATTERN 4+5: Player spawn -> subscribe to elimination
    # =========================================================================
    # When a player spawns, get their fort_character and subscribe to
    # EliminatedEvent. This is how you track player deaths.

    OnPlayerSpawned(SpawnedAgent: agent): void =
        Print("[Events] Player spawned")

        # Cast agent to player (failable)
        if (ThePlayer := player[SpawnedAgent]):
            Print("[Events] Confirmed: agent is a player")

        # Get the fort_character to access character-level events
        if (FC := SpawnedAgent.GetFortCharacter[]):
            # EliminatedEvent fires when this character is eliminated.
            # It passes elimination_result with details about what happened.
            FC.EliminatedEvent().Subscribe(OnCharacterEliminated)
            Print("[Events] Subscribed to elimination event")

    # =========================================================================
    # ELIMINATION EVENT HANDLER
    # =========================================================================
    # elimination_result contains:
    #   .EliminatedCharacter - the fort_character that was eliminated
    #   .EliminatingCharacter - option of fort_character that did the eliminating

    OnCharacterEliminated(Result: elimination_result): void =
        EliminatedChar := Result.EliminatedCharacter
        Print("[Events] Character eliminated!")

        # Get the agent from the eliminated character
        if (EliminatedAgent := EliminatedChar.GetAgent[]):
            Print("[Events] Eliminated agent retrieved")

            # Check if this was a player (not an NPC)
            if (EliminatedPlayer := player[EliminatedAgent]):
                Print("[Events] A PLAYER was eliminated")
                # Handle player elimination (teleport to lobby, set spectating, etc.)

        # Check who did the eliminating (optional - might not exist)
        if (EliminatingChar := Result.EliminatingCharacter?):
            if (EliminatingAgent := EliminatingChar.GetAgent[]):
                if (EliminatingPlayer := player[EliminatingAgent]):
                    Print("[Events] Eliminated BY a player")
                    # Award kill credit, currency, etc.

    # =========================================================================
    # PATTERN 6: Awaiting multiple events with spawn
    # =========================================================================
    # Spawn multiple monitors to await different events concurrently.

    StartAllMonitors()<suspends>: void =
        spawn{ LoopTriggerMonitor() }
        spawn{ EliminationMonitor() }
        # Keep parent context alive
        Sleep(Inf)

    EliminationMonitor()<suspends>: void =
        Playspace := GetPlayspace()
        Players := Playspace.GetPlayers()
        for (P : Players):
            if (Agent := agent[P]):
                if (FC := Agent.GetFortCharacter[]):
                    spawn{ WatchForElimination(FC) }

    WatchForElimination(FC: fort_character)<suspends>: void =
        # Await blocks until THIS specific character is eliminated
        Result := FC.EliminatedEvent().Await()
        Print("[Events] Character elimination awaited!")

# ============================================================================
# Closure Handler Class - Captures zone index for event callbacks
# ============================================================================
# Verse does not have closures/lambdas. Instead, create a small class
# that holds the extra state you need, and pass its method as the callback.

zone_trigger_handler := class:
    ZoneIndex: int
    Owner: event_handling_example

    OnTriggered(MaybeAgent: ?agent): void =
        Owner.HandleZoneTrigger(ZoneIndex, MaybeAgent)

# ============================================================================
# Damage Event Handler - Another closure pattern example
# ============================================================================
# Useful when subscribing to damageable.DamagedEvent() and you need
# to know which NPC was damaged.

damage_callback_handler := class:
    NPCId: int

    OnDamaged(Result: damage_result): void =
        Print("[Damage] NPC {NPCId} took {Result.Amount} damage")

        # Get who dealt the damage
        if (Instigator := Result.Instigator?):
            if (AttackerAgent := Instigator.GetInstigatorAgent[]):
                if (AttackerPlayer := player[AttackerAgent]):
                    Print("[Damage] Attacker was a player")
