extends Control

const CASE_DATA_PATH := "res://data/case_404.json"
@onready var subject_list: ItemList = $HSplitContainer/SubjectList
@onready var subject_label: Label = $HSplitContainer/PanelContainer/MarginContainer/VBoxContainer/SubjectLabel
@onready var from_label: Label = $HSplitContainer/PanelContainer/MarginContainer/VBoxContainer/FromLabel
@onready var body_text: RichTextLabel = $HSplitContainer/PanelContainer/MarginContainer/VBoxContainer/BodyText


var _messages: Array[Dictionary] = []
var _selected_id: String = ""


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_load_messages(CASE_DATA_PATH)
	_refresh_list()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _load_messages(path: String):
	if not FileAccess.file_exists(path):#protection
		push_error("Fichier introuvable : " + path)
		return
	var raw := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("messages"):
		push_error("JSON invalide dans : " + path)
		return
	_messages.clear()
	for entry in parsed["messages"]:
		if typeof(entry) == TYPE_DICTIONARY:
			_messages.append(entry)
			
		

func _refresh_list():
	subject_list.clear()
	var index = -1
	
	for i in range(_messages.size()):
		var msg := _messages[i]
		subject_list.add_item(str(msg.get("subject", "(No subject)")))
		subject_list.set_item_metadata(i, msg.get("id", ""))
		if msg.get("id", "") == _selected_id:
			index = i
			
		if index != -1:
			subject_list.select(index)
	
func select_message(msg_id : String):
	for i in range(_messages.size()):
		var msg := _messages[i]
		if str(msg.get("id", "")) == msg_id:
			_selected_id = msg_id
			subject_list.select(i)
			subject_label.text = str(msg.get("subject", ""))
			from_label.text = "From: " + str(msg.get("from", ""))
			body_text.text = str(msg.get("body", ""))
			return
	
	
func _on_subject_list_item_selected(index: int) -> void:
	var msg := str(subject_list.get_item_metadata(index))
	select_message(msg)
	
func _on_game_state_changed() -> void:
	_refresh_list()
	if _selected_id != "":
		select_message(_selected_id)
