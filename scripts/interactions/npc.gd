extends "res://scripts/interactions/interactable.gd"

signal dialogue_requested(text: String)

@export var npc_name: String = "Local Resident"
@export_multiline var dialogue_text: String = "Welcome. I have something important to ask you."

func _ready() -> void:
    super._ready()
    interaction_label = "Talk"

func interact(actor: Node) -> void:
    super.interact(actor)
    dialogue_requested.emit(dialogue_text)
    print(npc_name, ": ", dialogue_text)
