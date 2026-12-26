extends Node

signal state_changed

const CASE_DATA_PATH := "res://data/case_404.json"

var nora_note_read: bool = false
var ev204_read: bool = false

var session_data: Dictionary = {}
var unlocked_files: Dictionary = {}

func _ready() -> void:
	reset_case()
	
func reset_case() -> void:
	nora_note_read = false
	ev204_read = false
	unlocked_files.clear()
	session_data = _load_fresh_case_data(CASE_DATA_PATH)
	state_changed.emit()
	

func _load_fresh_case_data(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Fichier introuvable : " + path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("JSON invalide : " + path)
		return {}
	return parsed.duplicate(true)
	
func get_banner_text() -> String:
	if ev204_read:
		return "Signed in as E-204 — Identity pending."
	return "Signed in as E-204"
	

func is_file_unlocked(file_id: String, file_data: Dictionary) -> bool:
	if unlocked_files.has(file_id):
		return bool(unlocked_files[file_id])
	return not bool(file_data.get("locked", false))

func unlock_file(file_id: String) -> void:
	unlocked_files[file_id] = true
	state_changed.emit()
	

func mark_ev204_read() -> void:
	if ev204_read:
		return
	ev204_read = true
	state_changed.emit()
	

func mark_nora_note_read() -> void:
	if nora_note_read:
		return
	nora_note_read = true
	state_changed.emit()

func can_submit_report() -> bool:
	return nora_note_read and ev204_read

func get_mail_subject(msg: Dictionary) -> String:
	var msg_id := str(msg.get("id", ""))
	var base_subject := str(msg.get("subject", "(No subject)"))
	if msg_id == "ticket_nora" and nora_note_read:
		return "Sender unavailable"
	return base_subject
