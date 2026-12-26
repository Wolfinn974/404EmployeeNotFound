extends Control

const CASE_DATA_PATH := "res://data/case_404.json"
const ACCESS_CODE := "ORCHID14"

@onready var back_button: Button = $HSplitContainer/LeftPanel/NavBar/BackButton
@onready var path: Label = $HSplitContainer/LeftPanel/NavBar/Path
@onready var entry_list: ItemList = $HSplitContainer/LeftPanel/EntryList
@onready var filetitle: Label = $HSplitContainer/RightPanel/MarginContainer/VBoxContainer/Filetitle
@onready var content: RichTextLabel = $HSplitContainer/RightPanel/MarginContainer/VBoxContainer/Content

@onready var unlock_box: VBoxContainer = $HSplitContainer/RightPanel/MarginContainer/UnlockBox
@onready var code_input: LineEdit = $HSplitContainer/RightPanel/MarginContainer/UnlockBox/HBoxContainer/CodeInput
@onready var unlock_button: Button = $HSplitContainer/RightPanel/MarginContainer/UnlockBox/HBoxContainer/UnlockButton
@onready var unlock_feedback: Label = $HSplitContainer/RightPanel/MarginContainer/UnlockBox/UnlockFeedback

var _files: Array[Dictionary] = []
var _current_folder: String = "" 
var _selected_file_id: String = ""


# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	unlock_box.visible = false
	unlock_button.pressed.connect(_try_unlock)
	code_input.text_submitted.connect(func(_t): _try_unlock())
	_load_files(CASE_DATA_PATH)
	_refresh_view()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _load_files(path: String):
	if not FileAccess.file_exists(path):#protection
		push_error("Fichier introuvable : " + path)
		return
	var raw := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("files"):
		push_error("JSON invalide dans : " + path)
		return
	_files.clear()
	for entry in parsed["files"]:
		if typeof(entry) == TYPE_DICTIONARY:
			_files.append(entry)

func _refresh_view() -> void:
	entry_list.clear()
	back_button.disabled = (_current_folder == "")

	if _current_folder == "":
		path.text = "/"
		entry_list.add_item("[DIR] Records")
		entry_list.set_item_metadata(0, {"kind": "folder", "name": "Records"})
		return

	path.text = _current_folder + "/"
	var idx := 0
	for file_data in _files:
		if str(file_data.get("folder", "")) != _current_folder:
			continue
		var file_id := str(file_data.get("id", ""))
		var file_name := str(file_data.get("name", ""))
		var is_locked := bool(file_data.get("locked", false))
		var prefix := "[LOCKED] " if is_locked else ""

		entry_list.add_item(prefix + file_name)
		entry_list.set_item_metadata(idx, {"kind": "file", "id": file_id})
		if file_id == _selected_file_id:
			entry_list.select(idx)
		idx += 1


func _on_entry_list_item_selected(index: int) -> void:
	var meta: Dictionary = entry_list.get_item_metadata(index)
	if meta.get("kind") == "file":
		open_file_by_id(str(meta.get("id", "")))


func _on_entry_list_item_activated(index: int) -> void:
	var meta: Dictionary = entry_list.get_item_metadata(index)
	if meta.get("kind") == "folder":
		_current_folder = str(meta.get("name", ""))
		_refresh_view()
	elif meta.get("kind") == "file":
		open_file_by_id(str(meta.get("id", "")))


func _on_back_button_pressed() -> void:
	if _current_folder != "":
		_current_folder = ""
		_refresh_view()
		

func open_file_by_id(file_id: String) -> void:
	for file_data in _files:
		if str(file_data.get("id", "")) == file_id:
			_selected_file_id = file_id
			filetitle.text = str(file_data.get("path", file_data.get("name", "")))
			unlock_feedback.text = ""

			var is_unlocked := Gamestate.is_file_unlocked(file_id, file_data)
			if not is_unlocked:
				content.text = str(file_data.get("summary", "Note protégée."))
				unlock_box.visible = true
				code_input.clear()
			else:
				content.text = str(file_data.get("body", ""))
				unlock_box.visible = false
				if file_id == "file_e117":
					Gamestate.mark_nora_note_read()
			return

func unlock_file(file_id: String) -> void:
	for file_data in _files:
		if str(file_data.get("id", "")) == file_id:
			file_data["locked"] = false
			if _current_folder == str(file_data.get("folder", "")):
				_refresh_view()
			if _selected_file_id == file_id:
				open_file_by_id(file_id)
			return
			
func _try_unlock() -> void:
	if _selected_file_id == "":
		return

	var entered := code_input.text.strip_edges().to_upper()
	if entered == ACCESS_CODE:
		Gamestate.unlock_file(_selected_file_id)
		_refresh_view()
		open_file_by_id(_selected_file_id) # Réaffiche le contenu complet et marque comme lue
	else:
		unlock_feedback.text = "Invalid access code."
