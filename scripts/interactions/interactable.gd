extends Area3D

signal interacted(actor: Node)

@export var interaction_label: String = "Interact"

func _ready() -> void:
    add_to_group("interactable")

func interact(actor: Node) -> void:
    interacted.emit(actor)
