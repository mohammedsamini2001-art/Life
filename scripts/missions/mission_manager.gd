extends Node

signal mission_updated(state: int, objective: String)
signal reward_awarded(amount: int)

enum MissionState {
    NOT_STARTED,
    ACCEPTED,
    ITEM_COLLECTED,
    COMPLETED
}

const HW001_REWARD := 100

var hw001_state: int = MissionState.NOT_STARTED
var reward_points: int = 0


func accept_hw001() -> bool:
    if hw001_state != MissionState.NOT_STARTED:
        return false

    hw001_state = MissionState.ACCEPTED
    _notify_mission_updated()
    return true


func collect_hw001_delivery() -> bool:
    if hw001_state != MissionState.ACCEPTED:
        return false

    hw001_state = MissionState.ITEM_COLLECTED
    _notify_mission_updated()
    return true


func complete_hw001() -> bool:
    if hw001_state != MissionState.ITEM_COLLECTED:
        return false

    hw001_state = MissionState.COMPLETED
    reward_points += HW001_REWARD

    _notify_mission_updated()
    reward_awarded.emit(HW001_REWARD)
    return true


func get_hw001_objective() -> String:
    match hw001_state:
        MissionState.NOT_STARTED:
            return "Meet the local resident"
        MissionState.ACCEPTED:
            return "Find and collect the delivery"
        MissionState.ITEM_COLLECTED:
            return "Return to the local resident"
        MissionState.COMPLETED:
            return "Mission completed"

    return "Unknown objective"


func _notify_mission_updated() -> void:
    mission_updated.emit(
        hw001_state,
        get_hw001_objective()
    )
