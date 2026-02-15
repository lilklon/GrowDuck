using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { /Fortnite.com/Playspaces }
using { /Fortnite.com/FortPlayerUtilities }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

# ============================================================================
# Player Management Patterns - Iteration, tracking, teleport, health, stasis
# ============================================================================
# Demonstrates:
#   1. Iterating all players in a playspace
#   2. Tracking per-player data with [player]value maps
#   3. Teleporting players to specific positions
#   4. Setting health and shield
#   5. Putting players in/out of stasis (freeze movement)
#   6. Map cleanup (removing entries by key)
# ============================================================================

# --- Localized messages ---
PlayerJoinedLabel<localizes>: message = "Player joined!"

# ============================================================================
# Per-Player Data - Stored alongside the player key
# ============================================================================

player_data := class:
    var Score: int = 0
    var Deaths: int = 0
    var IsAlive: logic = true
    var ZoneIndex: int = 0

    # Reset for a new round
    Reset(): void =
        set Score = 0
        set Deaths = 0
        set IsAlive = true

    AddScore(Amount: int): void =
        set Score += Amount

# ============================================================================
# Player Manager Device
# ============================================================================

player_management_example := class(creative_device):

    # --- Editable references ---
    @editable
    PlayerSpawner: player_spawner_device = player_spawner_device{}

    @editable
    StasisDevice: player_stasis_device = player_stasis_device{}

    @editable
    LobbyTeleporter: teleporter_device = teleporter_device{}

    # --- Per-player data tracking ---
    # [player]value maps use the player identity as key.
    # player identity persists across respawns (unlike agent, which can change).
    var PlayerDataMap: [player]player_data = map{}

    # =========================================================================
    # LIFECYCLE
    # =========================================================================

    OnBegin<override>()<suspends>: void =
        # Subscribe to player spawn events
        PlayerSpawner.SpawnedEvent.Subscribe(OnPlayerSpawned)

        # Subscribe to player leaving
        Playspace := GetPlayspace()
        Playspace.PlayerRemovedEvent().Subscribe(OnPlayerLeft)

        # --- PATTERN 1: Iterate all current players ---
        # GetPlayspace().GetPlayers() returns []player
        InitializePlayers := Playspace.GetPlayers()
        for (P : InitializePlayers):
            RegisterPlayer(P)
        Print("[PlayerMgr] Registered {InitializePlayers.Length} existing players")

        Sleep(Inf)

    # =========================================================================
    # PATTERN 1: Iterating all players
    # =========================================================================

    # Get all players in the game session
    GetAllPlayers(): []player =
        GetPlayspace().GetPlayers()

    # Iterate and perform an action on each player
    GrantScoreToAll(Amount: int): void =
        for (P : GetAllPlayers()):
            if (Data := PlayerDataMap[P]):
                Data.AddScore(Amount)
        Print("[PlayerMgr] Granted {Amount} score to all players")

    # Get agents from players (for APIs that require agent)
    GetAllAgents(): []agent =
        for (P : GetAllPlayers()):
            agent[P]  # player-to-agent cast (infallible for active players)

    # Count alive players
    GetAliveCount(): int =
        var Count: int = 0
        for (Key -> Data : PlayerDataMap):
            if (Data.IsAlive = true):
                set Count += 1
        Count

    # =========================================================================
    # PATTERN 2: Per-player data with [player]value maps
    # =========================================================================

    # Register a new player and create their data entry
    RegisterPlayer(InPlayer: player): void =
        if (PlayerDataMap[InPlayer]):
            Print("[PlayerMgr] Player already registered")
            return
        NewData := player_data{}
        if (set PlayerDataMap[InPlayer] = NewData) {}
        Print("[PlayerMgr] Player registered")

    # Look up per-player data (failable - player might not be registered)
    TryGetData(InPlayer: player): ?player_data =
        if (Data := PlayerDataMap[InPlayer]):
            option{Data}
        else:
            false

    # Look up data from an agent (requires two failable casts)
    TryGetDataFromAgent(InAgent: agent): ?player_data =
        if (InPlayer := player[InAgent]):
            if (Data := PlayerDataMap[InPlayer]):
                option{Data}
            else:
                false
        else:
            false

    # =========================================================================
    # PATTERN 3: Teleporting players
    # =========================================================================

    # Teleport a player to an exact world position + rotation
    TeleportPlayerToPosition(InAgent: agent, Position: vector3, Yaw: rotation): void =
        if (FC := InAgent.GetFortCharacter[]):
            if (FC.TeleportTo[Position, Yaw]):
                Print("[PlayerMgr] Player teleported to position")
            else:
                Print("[PlayerMgr] TeleportTo failed (check position validity)")

    # Teleport a player using a teleporter_device
    TeleportPlayerToDevice(InAgent: agent): void =
        LobbyTeleporter.Teleport(InAgent)
        Print("[PlayerMgr] Player teleported via device")

    # Teleport all players to the same position
    TeleportAllToPosition(Position: vector3): void =
        for (P : GetAllPlayers()):
            InAgent := agent[P]
            TeleportPlayerToPosition(InAgent, Position, IdentityRotation())

    # Teleport a player to a specific world coordinate
    TeleportToLobby(InAgent: agent): void =
        LobbyPosition := vector3{X := 0.0, Y := 0.0, Z := 500.0}
        TeleportPlayerToPosition(InAgent, LobbyPosition, IdentityRotation())

    # =========================================================================
    # PATTERN 4: Setting health and shield
    # =========================================================================

    # Set a player's health to a specific value
    SetPlayerHealth(InAgent: agent, HealthAmount: float): void =
        if (FC := InAgent.GetFortCharacter[]):
            FC.SetHealth(HealthAmount)
            Print("[PlayerMgr] Set health to {HealthAmount}")

    # Set a player's shield to a specific value
    SetPlayerShield(InAgent: agent, ShieldAmount: float): void =
        if (FC := InAgent.GetFortCharacter[]):
            FC.SetShield(ShieldAmount)
            Print("[PlayerMgr] Set shield to {ShieldAmount}")

    # Fully heal and shield a player
    FullHeal(InAgent: agent): void =
        if (FC := InAgent.GetFortCharacter[]):
            FC.SetHealth(FC.GetMaxHealth())
            FC.SetShield(FC.GetMaxShield())
            Print("[PlayerMgr] Fully healed")

    # Damage a player (reduce health)
    DamagePlayer(InAgent: agent, Amount: float): void =
        if (FC := InAgent.GetFortCharacter[]):
            FC.Damage(Amount)
            Print("[PlayerMgr] Dealt {Amount} damage")

    # Check if player is alive via fort_character
    IsPlayerAlive(InAgent: agent): logic =
        if (FC := InAgent.GetFortCharacter[]):
            FC.IsActive[]  # Failable - succeeds if character is alive
            true
        else:
            false

    # =========================================================================
    # PATTERN 5: Stasis (freeze/unfreeze player movement)
    # =========================================================================

    # Put a specific player in stasis (cannot move, shoot, or use abilities)
    FreezePlayer(InAgent: agent): void =
        StasisDevice.PutInStasis(InAgent)
        Print("[PlayerMgr] Player frozen (stasis)")

    # Release a specific player from stasis
    UnfreezePlayer(InAgent: agent): void =
        StasisDevice.ReleaseFromStasis(InAgent)
        Print("[PlayerMgr] Player unfrozen (released)")

    # Freeze all players (useful for countdown, cutscene, etc.)
    FreezeAllPlayers(): void =
        for (P : GetAllPlayers()):
            StasisDevice.PutInStasis(agent[P])
        Print("[PlayerMgr] All players frozen")

    # Unfreeze all players
    UnfreezeAllPlayers(): void =
        for (P : GetAllPlayers()):
            StasisDevice.ReleaseFromStasis(agent[P])
        Print("[PlayerMgr] All players unfrozen")

    # Freeze players for a duration (common countdown pattern)
    FreezeForDuration(DurationSeconds: float)<suspends>: void =
        FreezeAllPlayers()
        Sleep(DurationSeconds)
        UnfreezeAllPlayers()

    # =========================================================================
    # PATTERN 6: Map cleanup - removing player entries
    # =========================================================================
    # Verse maps are immutable. To "remove" a key you must rebuild the map
    # without that key.

    UnregisterPlayer(InPlayer: player): void =
        var NewMap: [player]player_data = map{}
        for (Key -> Value : PlayerDataMap, Key <> InPlayer):
            if (set NewMap[Key] = Value) {}
        set PlayerDataMap = NewMap
        Print("[PlayerMgr] Player unregistered")

    # =========================================================================
    # EVENT HANDLERS
    # =========================================================================

    OnPlayerSpawned(SpawnedAgent: agent): void =
        if (InPlayer := player[SpawnedAgent]):
            # Check if already registered (respawn vs. first spawn)
            if (Data := PlayerDataMap[InPlayer]):
                # Player respawned - update alive status
                set Data.IsAlive = true
                Print("[PlayerMgr] Player respawned")
            else:
                # New player - register them
                RegisterPlayer(InPlayer)

            # Subscribe to elimination event for this spawn
            if (FC := SpawnedAgent.GetFortCharacter[]):
                FC.EliminatedEvent().Subscribe(OnEliminated)

    OnEliminated(Result: elimination_result): void =
        if (EliminatedAgent := Result.EliminatedCharacter.GetAgent[]):
            if (EliminatedPlayer := player[EliminatedAgent]):
                if (Data := PlayerDataMap[EliminatedPlayer]):
                    set Data.IsAlive = false
                    set Data.Deaths += 1
                    Print("[PlayerMgr] Player eliminated (deaths: {Data.Deaths})")

    OnPlayerLeft(LeftPlayer: player): void =
        UnregisterPlayer(LeftPlayer)
        Print("[PlayerMgr] Player left and unregistered")

    # =========================================================================
    # PRACTICAL EXAMPLE: Round lifecycle
    # =========================================================================

    StartRound()<suspends>: void =
        # Reset all player data
        for (Key -> Data : PlayerDataMap):
            Data.Reset()

        # Teleport all players to arena
        ArenaPosition := vector3{X := 1000.0, Y := 0.0, Z := 500.0}
        TeleportAllToPosition(ArenaPosition)

        # Brief freeze for countdown
        FreezeForDuration(3.0)

        # Heal everyone to full
        for (P : GetAllPlayers()):
            FullHeal(agent[P])

        Print("[PlayerMgr] Round started!")
