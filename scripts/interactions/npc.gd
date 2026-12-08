extends "res://scripts/interactions/interactable.gd"

signal dialogue_requested(text: String, show_choices: bool)

@export var npc_name: String = "Local Resident"
@export_multiline var dialogue_text: String = "Welcome. I have something important to ask you."


func _ready() -> void:
    super._ready()
    interaction_label = "Talk"


func interact(actor: Node) -> void:
    super.interact(actor)

    var message := ""
    var show_choices := false

    match MissionManager.hw001_state:
        MissionManager.MissionState.NOT_STARTED:
            message = "Hello, Mohammed Samini. I need your help with an important delivery. Would you like to help me?"
            show_choices = true

        MissionManager.MissionState.ACCEPTED:
            message = "Thank you for helping me. Please find and collect the delivery, then return here."

        MissionManager.MissionState.ITEM_COLLECTED:
            if MissionManager.complete_hw001():
                message = "Excellent work! You completed the delivery. Here are your 100 prototype reward points."
            else:
                message = "Thank you for returning."

        MissionManager.MissionState.COMPLETED:
            message = "Thank you again for completing that delivery. I appreciate your help."

    dialogue_requested.emit(message, show_choices)
    print(npc_name, ": ", message)


func resolve_mission_choice(accepted: bool) -> void:
    if not accepted:
        print(npc_name, ": Maybe another time.")
        return

    if MissionManager.accept_hw001():
        print(npc_name, ": Thank you. Please find the delivery.")
