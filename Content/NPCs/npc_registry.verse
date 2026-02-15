using { /Verse.org/Simulation }

# Shared mutable registry of NPC agents
# duck_npc_controller adds agents here on spawn
# Ducks check this in PollPlayerProximity to detect NPC proximity
npc_registry<public> := class:
    var NpcAgents<public> : []agent = array{}
