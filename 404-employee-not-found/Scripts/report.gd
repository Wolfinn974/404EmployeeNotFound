extends Control

signal report_accepted

@onready var missing_ref_input: LineEdit = $VBoxContainer/FormContainer/MissingRefInput
@onready var operation_button: OptionButton = $VBoxContainer/FormContainer/OperationButton
@onready var next_account_input: LineEdit = $VBoxContainer/FormContainer/NextAccountInput
@onready var submit_button: Button = $VBoxContainer/FormContainer/SubmitButton
@onready var feed_back_label: Label = $VBoxContainer/FormContainer/FeedBackLabel

@onready var ending_overlay: PanelContainer = $VBoxContainer/FormContainer/EndingOverlay
@onready var title_label: Label = $VBoxContainer/FormContainer/EndingOverlay/VBoxContainer/TitleLabel
@onready var subtitle_label: Label = $VBoxContainer/FormContainer/EndingOverlay/VBoxContainer/SubtitleLabel
@onready var restart_button: Button = $VBoxContainer/FormContainer/EndingOverlay/VBoxContainer/RestartButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_options()
	ending_overlay.visible = false

	submit_button.pressed.connect(_on_submit_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	Gamestate.state_changed.connect(_refresh_gate)

	_refresh_gate()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func _setup_options() -> void:
	if operation_button.item_count == 0:
		operation_button.add_item("Select operation")
		operation_button.add_item("SUSPEND")
		operation_button.add_item("RECONCILE")
		operation_button.add_item("TRANSFER")

func _refresh_gate() -> void:
	var ready := Gamestate.can_submit_report()
	submit_button.disabled = not ready
	if not ready and ending_overlay.visible == false:
		feed_back_label.text = "Review the employee record and the queued audit event before submitting. (nora=%s, ev204=%s)" % [
			str(Gamestate.nora_note_read),
			str(Gamestate.ev204_read)
		]

func _on_submit_pressed() -> void:
	if not Gamestate.can_submit_report():
		feed_back_label.text = "Review the employee record and the queued audit event before submitting."
		return

	var missing_ref := missing_ref_input.text.strip_edges().to_lower()
	var selected_op := operation_button.get_item_text(operation_button.selected)
	var next_account := next_account_input.text.strip_edges().to_lower()

	if missing_ref != "e-117":
		feed_back_label.text = "Check the missing employee reference."
		return

	if operation_button.selected <= 0 or selected_op != "RECONCILE":
		feed_back_label.text = "Check the selected operation."
		return

	if next_account != "e-204":
		feed_back_label.text = "Check the next account in queue."
		return

	# Tout est valide : affiche le panneau de fin
	feed_back_label.text = ""
	title_label.text = "INCIDENT 404 — ACCEPTED"
	subtitle_label.text = "Submitted by: Employee not found."
	ending_overlay.visible = true
	ending_overlay.move_to_front()
	report_accepted.emit()

func _on_restart_pressed() -> void:
	Gamestate.reset_case()
	get_tree().reload_current_scene()
