extends PanelContainer

@export var window_title: String = "Window"

@onready var title: Label = $Layout/TitleBar/Title
@onready var title_bar: HBoxContainer = $Layout/TitleBar
@onready var content: MarginContainer = $Layout/Content

var _dragging := false
var _drag_offset := Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	title.text = window_title
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func set_window_title(s : String):
	window_title = s
	if is_node_ready():
		title.text = s

func open_window(at_position: Vector2 = Vector2(120, 90)) -> void:
	position = at_position
	visible = true
	move_to_front()

func _on_close_pressed() -> void:
	hide()


func _on_title_bar_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_drag_offset = get_global_mouse_position() - global_position
			move_to_front()
		else:
			_dragging = false
	elif event is InputEventMouseMotion and _dragging:
		global_position = get_global_mouse_position() - _drag_offset


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		move_to_front()
