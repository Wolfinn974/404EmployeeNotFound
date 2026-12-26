extends Control

@export var app_window:PackedScene =  preload("res://Scene/app_window.tscn")
@export var app_scenes: Dictionary = {
	"mail" : preload("res://Scene/apps/mail.tscn"),
	"files": preload("res://Scene/apps/files.tscn"),
	"intranet": preload("res://Scene/apps/intranet.tscn"),
	"terminal": preload("res://Scene/apps/terminal.tscn"),
	"report": preload("res://Scene/apps/report.tscn")
}


@onready var banner_label: Label = $PanelContainer/BannerLabel
@onready var windows_layer: Control = $WindowsLayer

signal ev204_inspected

var _windows: Dictionary = {}
var _open_count := 0
var ev204_seen: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in windows_layer.get_children():
		child.queue_free() #clear
	Gamestate.state_changed.connect(_refresh_banner)
	_refresh_banner()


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
	
	if app_scenes.has(app_id):
		var scene := app_scenes[app_id] as PackedScene
		if scene == null:
			push_error("Scène null pour app_id: " + app_id)
			return
		var app_instance := scene.instantiate()
		if app_instance is TerminalApp:
			(app_instance as TerminalApp).audit_event_viewed.connect(_on_audit_event_viewed)
		if win.content == null:
			push_error("win.content est null sur " + str(win.name))
			return
		win.content.add_child(app_instance)
	else:
		var label := Label.new()
		label.text = "Content of " + title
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
		
func _on_audit_event_viewed(event_id: String) -> void:
	if event_id == "EV-204" and not ev204_seen:
		ev204_seen = true
		ev204_inspected.emit()
		

func _refresh_banner() -> void:
	banner_label.text = Gamestate.get_banner_text()

func _on_mail_pressed() -> void:
	open_app("mail", "Mail", "This is a mail")


func _on_files_pressed() -> void:
	open_app("files", "Files", "This is Files")


func _on_intranet_pressed() -> void:
	open_app("intranet", "Intranet", "This is Intra")


func _on_terminal_pressed() -> void:
	open_app("terminal", "XTerm", "This is Intra")


func _on_incident_report_pressed() -> void:
	open_app("report", "Incident Report", "This is Intra")
