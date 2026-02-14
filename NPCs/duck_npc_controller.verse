# Duck NPC Controller — drives NPC seek-and-donate behavior
#
# EDITOR SETUP:
# 1. Create an NPC Character Definition asset in Content Browser
#    - NPC Type: Custom
#    - Behavior Mode: Verse Behavior
#    - Behavior Script: duck_npc_behavior
# 2. Place an npc_spawner_device in your level
#    - Assign your NPC Character Definition to it
# 3. Place this device and wire all @editable references in the Details panel
# 4. Place DonationWaypoint inside/near your donation volume

using { /Fortnite.com/AI }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

duck_npc_controller := class(creative_device):

    # NPC spawner device placed in the level
    @editable
    NpcSpawner : npc_spawner_device = npc_spawner_device{}

    # Reference to the main duck spawner — NPC queries this for unclaimed duck positions
    @editable
    DuckSpawnerRef : duck_spawner = duck_spawner{}

    # Place inside/near the donation volume — NPC walks here to trigger duck donation
    @editable
    DonationWaypoint : ?creative_object = false

    # Seconds to pause after reaching a duck (lets proximity claim register)
    @editable
    ClaimWaitTime : float = 1.5

    # Seconds to pause at donation zone before seeking again
    @editable
    DonateWaitTime : float = 2.0

    # Max seconds the NPC will navigate before giving up
    @editable
    NavTimeout : float = 30.0

    OnBegin<override>()<suspends> : void =
        NpcSpawner.SpawnedEvent.Subscribe(OnNpcSpawned)
        NpcSpawner.Enable()
        NpcSpawner.Spawn()
        Print("[DuckNPC Controller] Online")

    OnNpcSpawned(NpcAgent : agent) : void =
        set DuckSpawnerRef.NpcRegistry.NpcAgents += array{NpcAgent}
        Print("[DuckNPC Controller] NPC registered")
        spawn{RunBehaviorLoop(NpcAgent)}

    RunBehaviorLoop(NpcAgent : agent)<suspends> : void =
        if (NPC := NpcAgent.GetFortCharacter[], Nav := NPC.GetNavigatable[]):
            Print("[DuckNPC] Seek-donate loop started")
            loop:
                if (NPC.IsActive[]):
                    MaybeDuckPos := FindNearestUnclaimedDuck(NPC)
                    if (DuckPos := MaybeDuckPos?):
                        # SEEK: Navigate to nearest unclaimed duck
                        Print("[DuckNPC] Seeking duck")
                        race:
                            Nav.NavigateTo(MakeNavigationTarget(DuckPos), ?MovementType := movement_types.Running, ?ReachRadius := 20.0)
                            Sleep(NavTimeout)
                        Nav.StopNavigation()
                        # Pause for duck proximity claim to trigger
                        Sleep(ClaimWaitTime)

                        # DONATE: Navigate to donation zone
                        if (Waypoint := DonationWaypoint?):
                            Print("[DuckNPC] Heading to donate")
                            DonatePos := Waypoint.GetTransform().Translation
                            race:
                                Nav.NavigateTo(MakeNavigationTarget(DonatePos), ?MovementType := movement_types.Running, ?ReachRadius := 50.0)
                                Sleep(NavTimeout)
                            Nav.StopNavigation()
                            Sleep(DonateWaitTime)
                    else:
                        # No unclaimed ducks available — wait and retry
                        Sleep(3.0)
                else:
                    break

        # Cleanup: remove NPC from registry
        RemoveFromRegistry(NpcAgent)
        Print("[DuckNPC] Behavior loop ended")

    FindNearestUnclaimedDuck(NPC : fort_character) : ?vector3 =
        NpcPos := NPC.GetTransform().Translation
        var BestDistSq : float = 99999999.0
        var BestPos : ?vector3 = false
        for (DuckID -> DuckProp : DuckSpawnerRef.UnclaimedDucks):
            DuckPos := DuckProp.GetTransform().Translation
            Dx := NpcPos.X - DuckPos.X
            Dy := NpcPos.Y - DuckPos.Y
            DistSq := Dx * Dx + Dy * Dy
            if (DistSq < BestDistSq):
                set BestDistSq = DistSq
                set BestPos = option{DuckPos}
        BestPos

    RemoveFromRegistry(NpcAgent : agent) : void =
        var NewAgents : []agent = array{}
        for (A : DuckSpawnerRef.NpcRegistry.NpcAgents, A <> NpcAgent):
            set NewAgents += array{A}
        set DuckSpawnerRef.NpcRegistry.NpcAgents = NewAgents
        Print("[DuckNPC Controller] NPC removed from registry")
