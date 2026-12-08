extends Control

@onready var status_label: Label = $MissionPanel/Content/StatusLabel
@onready var objective_label: Label = $MissionPanel/Content/ObjectiveLabel
@onready var reward_label: Label = $MissionPanel/Content/RewardLabel


func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE

    MissionManager.mission_updated.connect(_on_mission_updated)
    MissionManager.reward_awarded.connect(_on_reward_awarded)

    _refresh_hud()


func _refresh_hud() -> void:
    status_label.text = "STATUS: " + _get_status_text(MissionManager.hw001_state)
    objective_label.text = "Objective: " + MissionManager.get_hw001_objective()
    reward_label.text = "Reward points: " + str(MissionManager.reward_points)


func _get_status_text(state: int) -> String:
    match state:
        MissionManager.MissionState.NOT_STARTED:
            return "NOT STARTED"
        MissionManager.MissionState.ACCEPTED:
            return "IN PROGRESS"
        MissionManager.MissionState.ITEM_COLLECTED:
            return "DELIVERY COLLECTED"
        MissionManager.MissionState.COMPLETED:
            return "COMPLETED"

    return "UNKNOWN"


func _on_mission_updated(_state: int, _objective: String) -> void:
    _refresh_hud()


func _on_reward_awarded(_amount: int) -> void:
    _refresh_hud()
