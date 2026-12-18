extends CharacterBody3D
class_name PlayerController

signal prompt_changed(prompt: String)
signal interaction_performed(message: String)

@export_range(0.001, 0.02, 0.001) var mouse_sensitivity: float = 0.003
@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.4
@export var jump_velocity: float = 4.5

@onready var head: Node3D = $Head
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay

var mobile_controls: Control
var _look_enabled := true
var _active_interactable: Interactable


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func set_mobile_controls(controls: Control) -> void:
	mobile_controls = controls


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_mouse_capture()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and _look_enabled:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
		_rotate_view(event.relative)


func _physics_process(delta: float) -> void:
	_update_interactable()
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if mobile_controls != null and mobile_controls.visible:
		var touch_vector: Vector2 = mobile_controls.get("move_vector")
		if touch_vector.length() > 0.08:
			input_vector = touch_vector

	var direction := (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var current_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 7.0 * delta)

	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	if mobile_controls != null and mobile_controls.visible:
		if mobile_controls.consume_jump():
			velocity.y = jump_velocity
		current_speed = sprint_speed if mobile_controls.get("sprint_pressed") else current_speed
		if direction:
			velocity.x = direction.x * current_speed
			velocity.z = direction.z * current_speed

	move_and_slide()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") or _consume_mobile_interaction():
		if is_instance_valid(_active_interactable):
			interaction_performed.emit(_active_interactable.interact(self))


func _rotate_view(relative_motion: Vector2) -> void:
	rotate_y(-relative_motion.x * mouse_sensitivity)
	head.rotation.x = clampf(
		head.rotation.x - relative_motion.y * mouse_sensitivity,
		deg_to_rad(-85.0),
		deg_to_rad(85.0)
	)


func _toggle_mouse_capture() -> void:
	_look_enabled = not _look_enabled
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _look_enabled else Input.MOUSE_MODE_VISIBLE


func _update_interactable() -> void:
	interaction_ray.force_raycast_update()
	var next_interactable: Interactable
	if interaction_ray.is_colliding():
		var collider := interaction_ray.get_collider()
		if collider is Interactable:
			next_interactable = collider
	if next_interactable != _active_interactable:
		_active_interactable = next_interactable
		prompt_changed.emit(_active_interactable.prompt if is_instance_valid(_active_interactable) else "")


func _consume_mobile_interaction() -> bool:
	return mobile_controls != null and mobile_controls.visible and mobile_controls.consume_interaction()
