extends CanvasLayer

signal dialogue_closed

@onready var dialogue_panel: Control = $DialoguePanel
@onready var speaker_label: Label = $DialoguePanel/CenterContainer/DialogueBox/Content/SpeakerLabel
@onready var dialogue_label: Label = $DialoguePanel/CenterContainer/DialogueBox/Content/DialogueLabel

func _ready() -> void:
    dialogue_panel.hide()
    $DialoguePanel/CenterContainer/DialogueBox/Content/CloseButton.pressed.connect(
        _on_close_button_pressed
    )

func show_dialogue(speaker: String, message: String) -> void:
    speaker_label.text = speaker
    dialogue_label.text = message
    dialogue_panel.show()

func close_dialogue() -> void:
    dialogue_panel.hide()
    dialogue_closed.emit()

func _on_close_button_pressed() -> void:
    close_dialogue()
