extends Node3D

@onready var player: PlayerController = $Player
@onready var hud: Control = $HUD/HudRoot
@onready var mobile_controls: MobileControls = $HUD/MobileControls

var _prompt_label: Label
var _status_label: Label
var _hint_label: Label


func _ready() -> void:
	_create_hud()
	player.set_mobile_controls(mobile_controls)
	if mobile_controls.visible:
		_hint_label.text = "Drag right side to look  •  Left stick to move  •  JUMP and USE buttons"
	player.prompt_changed.connect(_on_prompt_changed)
	player.interaction_performed.connect(_on_interaction_performed)


func _create_hud() -> void:
	_prompt_label = _make_label(hud, "", Vector2(0.5, 0.78), Vector2(0.5, 0.78), Vector2(-250.0, -20.0), Vector2(250.0, 24.0), 19)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_color_override("font_color", Color("#fff1d8"))
	_prompt_label.add_theme_color_override("font_shadow_color", Color("#241710"))
	_prompt_label.add_theme_constant_override("shadow_offset_x", 2)
	_prompt_label.add_theme_constant_override("shadow_offset_y", 2)
	_status_label = _make_label(hud, "Welcome to Barista Life", Vector2(0.0, 1.0), Vector2(0.0, 1.0), Vector2(20.0, -55.0), Vector2(520.0, 32.0), 17)
	_status_label.add_theme_color_override("font_color", Color("#f5d6a6"))
	_hint_label = _make_label(hud, "WASD move  •  Mouse look  •  E interact  •  Shift sprint  •  Esc release cursor", Vector2(0.0, 0.0), Vector2(0.0, 0.0), Vector2(20.0, 18.0), Vector2(780.0, 30.0), 15)
	_hint_label.add_theme_color_override("font_color", Color("#fff1d8"))
	var crosshair := _make_label(hud, "+", Vector2(0.5, 0.5), Vector2(0.5, 0.5), Vector2(-7.0, -17.0), Vector2(18.0, 30.0), 22)
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.add_theme_color_override("font_color", Color(1.0, 0.94, 0.82, 0.9))


func _make_label(parent: Control, text: String, anchor: Vector2, anchor_end: Vector2, offset: Vector2, size: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	label.anchor_left = anchor.x
	label.anchor_top = anchor.y
	label.anchor_right = anchor_end.x
	label.anchor_bottom = anchor_end.y
	label.offset_left = offset.x
	label.offset_top = offset.y
	label.offset_right = offset.x + size.x
	label.offset_bottom = offset.y + size.y
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label


func _on_prompt_changed(prompt: String) -> void:
	_prompt_label.text = prompt


func _on_interaction_performed(message: String) -> void:
	_status_label.text = message
