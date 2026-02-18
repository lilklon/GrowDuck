# Duck Trail Manager — manages linked-list trails of ducks following players
#
# Each player (or NPC) has a chain: Player → Duck1 → Duck2 → ... → DuckN
# TrailHeads maps player → first duck (closest), TrailTails maps player → last duck (newest)
# Handles cascade donation: when player enters volume, ducks donate one-by-one
#
# EDITOR SETUP:
# 1. Place this device in your level
# 2. Wire DonationVolumes (same volumes used by duck_spawner)
# 3. Set MaxTrailLength and CascadeDelay as desired
# 4. On duck_spawner: wire TrailManager reference to this device

using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

duck_trail_manager := class(creative_device):

    # Donation volumes — ducks cascade-donate when player enters these
    @editable
    DonationVolumes : []volume_device = array{}

    # Max ducks allowed in a single player's trail
    @editable
    MaxTrailLength : int = 10

    # Seconds between each duck donating in the cascade
    @editable
    CascadeDelay : float = 0.15

    # Frames of delay between each link in the trail (30 = 0.5s at 60fps)
    @editable
    TrailDelayFrames : int = 1

    # Player → first duck in chain (closest to player, follows the player)
    var TrailHeads : [agent]duck = map{}

    # Player → last duck in chain (newest, end of trail)
    var TrailTails : [agent]duck = map{}

    # Player → number of ducks in trail
    var TrailLengths : [agent]int = map{}

    OnBegin<override>()<suspends> : void =
        for (Volume : DonationVolumes):
            Volume.AgentEntersEvent.Subscribe(OnVolumeEntered)
        Print("[TrailManager] Online — {DonationVolumes.Length} donation volumes")

    # Called synchronously by duck.Run() right after claim
    # Sets up linked-list pointers so the duck knows what to follow
    AttachDuck(NewDuck : duck, Player : agent) : void =
        if (Length := TrailLengths[Player], Length >= MaxTrailLength):
            set NewDuck.LeaderAgent = option{Player}
        else if (TailDuck := TrailTails[Player]):
            set NewDuck.LeaderDuck = option{TailDuck}
            set TailDuck.FollowerDuck = option{NewDuck}
            if (set TrailTails[Player] = NewDuck) {}
            if (CurrentLength := TrailLengths[Player]):
                if (set TrailLengths[Player] = CurrentLength + 1) {}
        else:
            set NewDuck.LeaderAgent = option{Player}
            if (set TrailHeads[Player] = NewDuck) {}
            if (set TrailTails[Player] = NewDuck) {}
            if (set TrailLengths[Player] = 1) {}

    # Ducks currently being held/aimed by each player (popped from trail)
    var HeldDucks : [agent]duck = map{}

    # Start aiming — pops head duck from trail, stores in HeldDucks
    StartAim(Player : agent) : logic =
        Print("[TrailMovmnt] StartAim called")
        if (HeldDucks[Player]):
            Print("[TrailMovmnt] StartAim BLOCKED — player already in HeldDucks")
            false
        else:
            Print("[TrailMovmnt] StartAim — calling PopHeadDuck")
            MaybeHead := PopHeadDuck(Player)
            if (HeadDuck := MaybeHead?):
                if (set HeldDucks[Player] = HeadDuck) {}
                Print("[TrailMovmnt] StartAim — popped duck #{HeadDuck.Init.DuckID}, signaling AimStarted")
                HeadDuck.AimStarted.Signal(0)
                Print("[TrailMovmnt] StartAim — AimStarted signaled, returning true")
                true
            else:
                Print("[TrailMovmnt] StartAim — PopHeadDuck returned false (no trail)")
                false

    # Throw the held duck — signals ThrowTriggered, removes from HeldDucks
    # Duck is NOT re-inserted into the trail (it's gone after throw)
    ThrowDuck(Player : agent) : void =
        Print("[TrailMovmnt] ThrowDuck called")
        if (Duck := HeldDucks[Player]):
            Print("[TrailMovmnt] ThrowDuck — found duck #{Duck.Init.DuckID}, signaling ThrowTriggered")
            Duck.ThrowTriggered.Signal(0)
            var NewMap : [agent]duck = map{}
            for (Key -> Value : HeldDucks, Key <> Player):
                if (set NewMap[Key] = Value) {}
            set HeldDucks = NewMap
            Print("[TrailMovmnt] ThrowDuck — duck #{Duck.Init.DuckID} thrown, HeldDucks cleaned")
        else:
            Print("[TrailMovmnt] ThrowDuck — no duck in HeldDucks for player")

    # Stop aiming — re-inserts held duck at head of trail
    StopAim(Player : agent) : void =
        Print("[TrailMovmnt] StopAim called")
        if (Duck := HeldDucks[Player]):
            Print("[TrailMovmnt] StopAim — found duck #{Duck.Init.DuckID} in HeldDucks, signaling AimReleased")
            Duck.AimReleased.Signal(0)
            Print("[TrailMovmnt] StopAim — AimReleased signaled, calling InsertHeadDuck")
            InsertHeadDuck(Duck, Player)
            var NewMap : [agent]duck = map{}
            for (Key -> Value : HeldDucks, Key <> Player):
                if (set NewMap[Key] = Value) {}
            set HeldDucks = NewMap
            Print("[TrailMovmnt] StopAim — duck #{Duck.Init.DuckID} re-inserted, HeldDucks cleaned")
        else:
            Print("[TrailMovmnt] StopAim — no duck in HeldDucks, nothing to do")

    # Insert a duck at the head of a player's trail
    InsertHeadDuck(Duck : duck, Player : agent) : void =
        Print("[TrailMovmnt] InsertHeadDuck #{Duck.Init.DuckID} — clearing PathBuffer, setting LeaderAgent")
        set Duck.PathBuffer = array{}
        set Duck.LeaderAgent = option{Player}
        set Duck.LeaderDuck = false
        if (CurrentHead := TrailHeads[Player]):
            Print("[TrailMovmnt] InsertHeadDuck — existing head found #{CurrentHead.Init.DuckID}, re-linking")
            set Duck.FollowerDuck = option{CurrentHead}
            set CurrentHead.LeaderDuck = option{Duck}
            set CurrentHead.LeaderAgent = false
            if (set TrailHeads[Player] = Duck) {}
            if (CurrentLength := TrailLengths[Player]):
                if (set TrailLengths[Player] = CurrentLength + 1) {}
        else:
            Print("[TrailMovmnt] InsertHeadDuck — trail was empty, duck is sole head+tail")
            set Duck.FollowerDuck = false
            if (set TrailHeads[Player] = Duck) {}
            if (set TrailTails[Player] = Duck) {}
            if (set TrailLengths[Player] = 1) {}
        Print("[TrailMovmnt] InsertHeadDuck #{Duck.Init.DuckID} done")

    # Peek the head duck without detaching — duck stays in the trail chain
    PeekHeadDuck(Player : agent) : ?duck =
        if (Head := TrailHeads[Player]):
            option{Head}
        else:
            false

    # Pop the head duck from a player's trail — returns it detached, or false if no trail
    PopHeadDuck(Player : agent) : ?duck =
        if (Head := TrailHeads[Player]):
            DetachDuck(Head, Player)
            option{Head}
        else:
            false

    # Remove a duck from a player's trail and re-link the chain
    DetachDuck(Duck : duck, Player : agent) : void =
        DuckID := Duck.Init.DuckID

        var AtHead : logic = false
        if (Head := TrailHeads[Player], Head.Init.DuckID = DuckID):
            set AtHead = true
        var AtTail : logic = false
        if (Tail := TrailTails[Player], Tail.Init.DuckID = DuckID):
            set AtTail = true

        if (AtHead?, AtTail?):
            # Only duck in trail — clear everything
            var NewHeads : [agent]duck = map{}
            for (Key -> Value : TrailHeads, Key <> Player):
                if (set NewHeads[Key] = Value) {}
            set TrailHeads = NewHeads

            var NewTails : [agent]duck = map{}
            for (Key -> Value : TrailTails, Key <> Player):
                if (set NewTails[Key] = Value) {}
            set TrailTails = NewTails

            var NewLengths : [agent]int = map{}
            for (Key -> Value : TrailLengths, Key <> Player):
                if (set NewLengths[Key] = Value) {}
            set TrailLengths = NewLengths
            Print("[TrailManager] Last duck removed — trail cleared")

        else if (AtHead?):
            # Head duck — promote follower to head
            if (Follower := Duck.FollowerDuck?):
                set Follower.LeaderDuck = false
                set Follower.LeaderAgent = option{Player}
                if (set TrailHeads[Player] = Follower) {}
                if (CurrentLength := TrailLengths[Player]):
                    if (set TrailLengths[Player] = CurrentLength - 1) {}
                Print("[TrailManager] Head duck removed — promoted follower to head")

        else if (AtTail?):
            # Tail duck — update tail to leader
            if (Leader := Duck.LeaderDuck?):
                set Leader.FollowerDuck = false
                if (set TrailTails[Player] = Leader) {}
                if (CurrentLength := TrailLengths[Player]):
                    if (set TrailLengths[Player] = CurrentLength - 1) {}
                Print("[TrailManager] Tail duck removed — new tail is leader")

        else:
            # Middle duck — re-link neighbors
            if (Leader := Duck.LeaderDuck?, Follower := Duck.FollowerDuck?):
                set Leader.FollowerDuck = option{Follower}
                set Follower.LeaderDuck = option{Leader}
                if (CurrentLength := TrailLengths[Player]):
                    if (set TrailLengths[Player] = CurrentLength - 1) {}
                Print("[TrailManager] Middle duck removed — neighbors re-linked")

        # Clear the removed duck's pointers
        set Duck.LeaderDuck = false
        set Duck.LeaderAgent = false
        set Duck.FollowerDuck = false

    # When a player enters a donation volume, trigger cascade for their trail
    OnVolumeEntered(EnteredAgent : agent) : void =
        if (TrailHeads[EnteredAgent]):
            Print("[TrailManager] Player entered donation volume — starting cascade")
            spawn{CascadeDonate(EnteredAgent)}

    # Cascade donate: signal all ducks at once (stopping follow loops),
    # each duck delays based on its chain position before animating
    CascadeDonate(Player : agent)<suspends> : void =
        Trail := GetTrailForPlayer(Player)

        # Signal DonationTriggered on every duck with its index as payload
        # This stops ALL follow loops immediately (race block ends for each duck)
        # Each duck then sleeps (index * CascadeDelay) before running DoDonation
        var Index : int = 0
        for (Duck : Trail):
            Duck.DonationTriggered.Signal(Index)
            set Index += 1

        Print("[TrailManager] Cascade triggered — {Trail.Length} ducks donating")

        # Clear trail state for this player
        ClearTrail(Player)

    # Build ordered trail [head, ..., tail] by traversing FollowerDuck pointers
    GetTrailForPlayer(Player : agent) : []duck =
        var Result : []duck = array{}
        if (Head := TrailHeads[Player]):
            var Current : ?duck = option{Head}
            loop:
                if (Duck := Current?):
                    set Result += array{Duck}
                    set Current = Duck.FollowerDuck
                else:
                    break
        Result

    # Remove all trail state for a player
    ClearTrail(Player : agent) : void =
        var NewHeads : [agent]duck = map{}
        for (Key -> Value : TrailHeads, Key <> Player):
            if (set NewHeads[Key] = Value) {}
        set TrailHeads = NewHeads

        var NewTails : [agent]duck = map{}
        for (Key -> Value : TrailTails, Key <> Player):
            if (set NewTails[Key] = Value) {}
        set TrailTails = NewTails

        var NewLengths : [agent]int = map{}
        for (Key -> Value : TrailLengths, Key <> Player):
            if (set NewLengths[Key] = Value) {}
        set TrailLengths = NewLengths

        Print("[TrailManager] Trail cleared for player")
