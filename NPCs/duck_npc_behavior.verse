using { /Fortnite.com/AI }
using { /Fortnite.com/Characters }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

# Minimal NPC behavior — required by the NPC Character Definition
# All navigation is driven externally by duck_npc_controller
# This just keeps the NPC alive until eliminated
duck_npc_behavior := class(npc_behavior):

    OnBegin<override>()<suspends> : void =
        Print("[DuckNPC] Behavior online")
        if (NpcAgent := GetAgent[], NPC := NpcAgent.GetFortCharacter[]):
            NPC.EliminatedEvent().Await()

    OnEnd<override>() : void =
        Print("[DuckNPC] Behavior ended")
