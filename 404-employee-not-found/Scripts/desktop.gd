extends Control

@export var app_window:PackedScene =  preload("res://Scene/app_window.tscn")

@onready var windows_layer: Control = $WindowsLayer

var _windows: Dictionary = {}
var _open_count := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in windows_layer.get_children():
		child.queue_free() #clear


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	

func open_app(app_id: String, title: String, content:String):
	if _windows.has(app_id) and is_instance_valid(_windows[app_id]):
		var exist = _windows[app_id]
		exist.show()
		exist.move_to_front()
		return exist
	
	var win := app_window.instantiate()
	win.window_title = title
	windows_layer.add_child(win)
	
	var label := Label.new()
	label.text = content if content != "" else ("Content of " + title)
	win.content.add_child(label)
	
	var offset := Vector2(36, 36) * (_open_count % 7)
	_open_count += 1
	win.open_window(Vector2(100, 80) + offset)

	_windows[app_id] = win
	win.tree_exited.connect(_on_window_removed.bind(app_id))
	return win
	
func _on_window_removed(app_id: String) -> void:
	if _windows.get(app_id) == null:
		_windows.erase(app_id)


func _on_mail_pressed() -> void:
	open_app("mail", "Mail", "This is a mail")
