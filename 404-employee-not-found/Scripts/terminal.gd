class_name TerminalApp
extends Control


signal audit_event_viewed(event_id: String)

const CASE_DATA_PATH := "res://data/case_404.json"

@onready var history_output: RichTextLabel = $MarginContainer/VBoxContainer/HistoryOutput
@onready var command_input: LineEdit = $MarginContainer/VBoxContainer/CommandInput

var _traces: Dictionary = {}
var _viewed_events: Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	history_output.bbcode_enabled = false
	history_output.scroll_following = true
	_load_traces(CASE_DATA_PATH)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func _load_traces(path: String) -> void:
	if not FileAccess.file_exists(path):
		push_error("Fichier introuvable : " + path)
		return

	var raw := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("audit_traces"):
		return

	_traces = parsed["audit_traces"]

func _on_command_input_text_submitted(new_text: String) -> void:
	var command_line := new_text.strip_edges()
	command_input.clear()

	_append_line("> " + new_text)

	if command_line == "":
		return

	var response := _execute_command(command_line)
	_append_line(response)
	
func _execute_command(command_line: String) -> String:
	var parts := command_line.split(" ", false)
	var cmd := parts[0].to_lower()

	if cmd == "help":
		return "audit <event> — Read an incident audit entry."

	if cmd == "audit":
		if parts.size() < 2:
			return "Usage: audit <event>"
		var event_id := parts[1].strip_edges().to_upper()
		return _read_audit_event(event_id)

	return "Unknown command. Type help."
	
func _read_audit_event(event_id: String) -> String:
	if not _traces.has(event_id):
		return "Audit entry not found: " + event_id

	var entry: Dictionary = _traces[event_id]
	var line := str(entry.get("line", ""))
	var next_event := str(entry.get("next_event", ""))

	var output := line
	if next_event != "":
		output += "\nNext event: " + next_event

	if event_id == "EV-204":
		_record_ev204_viewed()

	return output

func _record_ev204_viewed() -> void:
	var already_seen := bool(_viewed_events.get("EV-204", false))
	_viewed_events["EV-204"] = true
	if not already_seen:
		audit_event_viewed.emit("EV-204")
		Gamestate.mark_ev204_read()

func has_viewed_ev204() -> bool:
	return bool(_viewed_events.get("EV-204", false))
	
func _append_line(text: String) -> void:
	if history_output.text.is_empty():
		history_output.text = text
	else:
		history_output.text += "\n" + text
		
