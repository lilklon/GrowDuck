using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

sound_controller := class(creative_device):

    @editable
    MainGameLoop : radio_device = radio_device{}

    OnBegin<override>()<suspends> : void =
        MainGameLoop.Play()
