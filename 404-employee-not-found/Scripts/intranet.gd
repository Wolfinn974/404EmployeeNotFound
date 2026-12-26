extends Control

const CASE_DATA_PATH := "res://data/case_404.json"

@onready var search_input: LineEdit = $MarginContainer/VBoxContainer/SearchBar/SearchInput
@onready var search_button: Button = $MarginContainer/VBoxContainer/SearchBar/SearchButton
@onready var search_result_label: Label = $MarginContainer/VBoxContainer/SearchResultLabel
@onready var post_box: VBoxContainer = $MarginContainer/VBoxContainer/PostBox

var _not_found_text: String = "404 — Employee not found"
var _posts: Array[Dictionary] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_load_intranet_data(CASE_DATA_PATH)
	_render_posts()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _load_intranet_data(path: String) -> void:
	if not FileAccess.file_exists(path):
		push_error("Fichier introuvable : " + path)
		return

	var raw := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("intranet"):
		return

	var intranet_data: Dictionary = parsed["intranet"]
	_not_found_text = str(intranet_data.get("not_found_text", _not_found_text))
	_posts.clear()
	for post in intranet_data.get("posts", []):
		if typeof(post) == TYPE_DICTIONARY:
			_posts.append(post)
			

func _render_posts() -> void:
	for child in post_box.get_children():
		child.queue_free()

	for post in _posts:
		var panel := PanelContainer.new()
		var margin := MarginContainer.new()
		var vbox := VBoxContainer.new()

		var title_lbl := Label.new()
		title_lbl.text = str(post.get("title", ""))
		title_lbl.add_theme_font_size_override("font_size", 15)

		var body_lbl := Label.new()
		body_lbl.text = str(post.get("body", ""))
		body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

		vbox.add_child(title_lbl)
		vbox.add_child(body_lbl)
		margin.add_child(vbox)
		panel.add_child(margin)
		post_box.add_child(panel)

func _on_search_button_pressed() -> void:
	run_search()


func _on_search_input_text_submitted(new_text: String) -> void:
	run_search()


func run_search() -> void:
	var normalized := search_input.text.strip_edges().to_lower()
	while "  " in normalized:
		normalized = normalized.replace("  ", " ")

	if normalized == "nvale":
		search_result_label.text = _not_found_text
	elif normalized == "":
		search_result_label.text = ""
	else:
		search_result_label.text = _not_found_text
