extends "res://scripts/interactions/interactable.gd"

func _ready() -> void:
    super._ready()
    interaction_label = "Collect"


func interact(actor: Node) -> void:
    super.interact(actor)

    if MissionManager.collect_hw001_delivery():
        print("HW-001: Delivery collected.")
        get_parent().queue_free()
