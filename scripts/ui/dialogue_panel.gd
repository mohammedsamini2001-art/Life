extends CanvasLayer

signal dialogue_closed
signal mission_choice_selected(accepted: bool)

@onready var dialogue_panel: Control = $DialoguePanel
@onready var speaker_label: Label = $DialoguePanel/CenterContainer/DialogueBox/Content/SpeakerLabel
@onready var dialogue_label: Label = $DialoguePanel/CenterContainer/DialogueBox/Content/DialogueLabel
@onready var mission_choices: HBoxContainer = $DialoguePanel/CenterContainer/DialogueBox/Content/MissionChoices
@onready var accept_button: Button = $DialoguePanel/CenterContainer/DialogueBox/Content/MissionChoices/AcceptButton
@onready var decline_button: Button = $DialoguePanel/CenterContainer/DialogueBox/Content/MissionChoices/DeclineButton
@onready var close_button: Button = $DialoguePanel/CenterContainer/DialogueBox/Content/CloseButton


func _ready() -> void:
    dialogue_panel.hide()
    close_button.pressed.connect(_on_close_button_pressed)
    accept_button.pressed.connect(_on_accept_button_pressed)
    decline_button.pressed.connect(_on_decline_button_pressed)


func show_dialogue(
    speaker: String,
    message: String,
    show_choices: bool = false
) -> void:
    speaker_label.text = speaker
    dialogue_label.text = message
    mission_choices.visible = show_choices
    close_button.visible = not show_choices
    dialogue_panel.show()


func close_dialogue() -> void:
    dialogue_panel.hide()
    dialogue_closed.emit()


func _on_close_button_pressed() -> void:
    close_dialogue()


func _on_accept_button_pressed() -> void:
    mission_choice_selected.emit(true)
    close_dialogue()


func _on_decline_button_pressed() -> void:
    mission_choice_selected.emit(false)
    close_dialogue()
