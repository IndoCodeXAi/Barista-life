extends Node3D
class_name CafeEnvironment

const InteractableScript = preload("res://scripts/interaction/interactable.gd")

var _wood: StandardMaterial3D
var _dark_wood: StandardMaterial3D
var _cream: StandardMaterial3D
var _wall_material: StandardMaterial3D
var _green: StandardMaterial3D
var _metal: StandardMaterial3D
var _terracotta: StandardMaterial3D


func _ready() -> void:
	_wood = _material(Color("#a67a58"))
	_dark_wood = _material(Color("#6b4a3a"))
	_cream = _material(Color("#ece0c8"))
	_wall_material = _material(Color("#e0cfb4"))
	_green = _material(Color("#6a8a5c"))
	_metal = _material(Color("#8a908f"), 0.28)
	_terracotta = _material(Color("#c0826a"))
	_build_lighting()
	_build_room()
	_build_counter()
	_build_seating()
	_build_decor()


func _build_lighting() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#2b211b")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#e6d5bb")
	environment.ambient_light_energy = 0.85
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	light.light_energy = 0.45
	light.shadow_enabled = true
	light.shadow_blur = 3.0
	add_child(light)

	for position in [Vector3(-4.0, 3.6, 0.0), Vector3(0.0, 3.6, 0.0), Vector3(4.0, 3.6, 0.0)]:
		var lamp := OmniLight3D.new()
		lamp.position = position
		lamp.light_color = Color("#ffe2b8")
		lamp.light_energy = 1.0
		lamp.omni_range = 9.0
		lamp.omni_attenuation = 1.6
		add_child(lamp)


func _build_room() -> void:
	_add_box("Wood floor", Vector3(18.0, 0.3, 14.0), Vector3(0.0, -0.15, 0.0), _wood)
	_add_box("Back wall", Vector3(18.0, 4.0, 0.3), Vector3(0.0, 2.0, -7.0), _wall_material)
	_add_box("Left wall", Vector3(0.3, 4.0, 14.0), Vector3(-9.0, 2.0, 0.0), _wall_material)
	_add_box("Right wall", Vector3(0.3, 4.0, 14.0), Vector3(9.0, 2.0, 0.0), _wall_material)
	_add_box("Front wall left", Vector3(6.0, 4.0, 0.3), Vector3(-6.0, 2.0, 7.0), _wall_material)
	_add_box("Front wall right", Vector3(6.0, 4.0, 0.3), Vector3(6.0, 2.0, 7.0), _wall_material)
	_add_box("Door lintel", Vector3(6.0, 1.1, 0.3), Vector3(0.0, 3.45, 7.0), _wall_material)
	_add_box("Ceiling", Vector3(18.0, 0.25, 14.0), Vector3(0.0, 4.05, 0.0), _cream, false)
	_add_box("Door glass", Vector3(2.2, 2.3, 0.08), Vector3(0.0, 1.25, 6.83), _glass_material(), false)
	_add_box("Welcome mat", Vector3(2.7, 0.04, 0.9), Vector3(0.0, 0.025, 5.85), _dark_wood, false)


func _build_counter() -> void:
	_add_box("Barista counter base", Vector3(10.0, 1.0, 1.2), Vector3(0.0, 0.5, -2.35), _dark_wood)
	_add_box("Countertop", Vector3(10.3, 0.16, 1.45), Vector3(0.0, 1.08, -2.35), _cream)
	_add_box("Espresso machine", Vector3(1.35, 0.95, 0.72), Vector3(-2.2, 1.62, -2.35), _metal, false)
	_add_box("Espresso machine front", Vector3(1.4, 0.16, 0.1), Vector3(-2.2, 1.53, -1.96), _dark_wood, false)
	_add_cylinder("Coffee grinder", 0.32, 0.7, Vector3(-0.2, 1.48, -2.35), _terracotta, false)
	_add_cylinder("Bean hopper", 0.25, 0.36, Vector3(-0.2, 2.0, -2.35), _glass_material(), false)
	_add_box("Cup stack", Vector3(0.62, 0.48, 0.48), Vector3(1.35, 1.38, -2.35), _cream, false)
	_add_box("Cash register", Vector3(0.55, 0.38, 0.42), Vector3(3.2, 1.35, -2.35), _dark_wood, false)
	_add_box("Menu board", Vector3(4.8, 1.5, 0.12), Vector3(0.0, 3.05, -6.72), _dark_wood, false)
	_add_label("MENU  •  ESPRESSO  •  LATTE  •  CAPPUCCINO", Vector3(0.0, 3.08, -6.62), 18, Color("#f4dfbb"))
	_add_interactable("Espresso Machine", "Press E to use Espresso Machine", "The espresso machine is ready for Phase 2.")
	_add_interactable("Coffee Grinder", "Press E to use Coffee Grinder", "The grinder hums briefly. Coffee beans are not consumed in Phase 1.")
	_add_interactable("Cash Register", "Press E to use Cash Register", "The register is open. Orders and payments arrive in Phase 3.")
	_add_interactable("Cup Shelf", "Press E to take a Cup", "You take a clean ceramic cup.")


func _build_seating() -> void:
	for table_position in [Vector3(-5.3, 0.0, -0.2), Vector3(5.2, 0.0, -0.1), Vector3(-5.3, 0.0, 3.5), Vector3(5.2, 0.0, 3.6)]:
		_add_box("Table pedestal", Vector3(0.18, 0.8, 0.18), table_position + Vector3(0.0, 0.4, 0.0), _dark_wood)
		_add_box("Cafe table", Vector3(1.65, 0.14, 1.3), table_position + Vector3(0.0, 0.84, 0.0), _wood)
		for side in [-1.0, 1.0]:
			var chair_position: Vector3 = table_position + Vector3(side * 1.25, 0.0, 0.0)
			_add_box("Chair seat", Vector3(0.72, 0.16, 0.72), chair_position + Vector3(0.0, 0.5, 0.0), _terracotta)
			_add_box("Chair back", Vector3(0.72, 0.9, 0.14), chair_position + Vector3(0.0, 0.99, 0.3), _terracotta)
			_add_box("Chair legs", Vector3(0.12, 0.5, 0.12), chair_position + Vector3(-0.26, 0.25, -0.25), _dark_wood)
			_add_box("Chair legs", Vector3(0.12, 0.5, 0.12), chair_position + Vector3(0.26, 0.25, -0.25), _dark_wood)


func _build_decor() -> void:
	for x in [-8.84, 8.84]:
		_add_box("Window glass", Vector3(0.08, 2.5, 3.0), Vector3(x, 2.25, -2.1), _glass_material(), false)
		_add_box("Window sill", Vector3(0.4, 0.12, 3.2), Vector3(x * 0.98, 1.0, -2.1), _dark_wood, false)
	_add_box("Shelf", Vector3(2.8, 0.14, 0.45), Vector3(5.6, 2.4, -5.3), _wood)
	for x in [4.8, 5.6, 6.4]:
		_add_cylinder("Plant pot", 0.24, 0.34, Vector3(x, 2.65, -5.3), _terracotta)
		_add_sphere("Plant", 0.37, Vector3(x, 3.05, -5.3), _green, false)
	_add_box("Storage shelf", Vector3(2.2, 0.12, 0.55), Vector3(-5.8, 2.0, -5.7), _wood)
	_add_box("Storage shelf", Vector3(2.2, 0.12, 0.55), Vector3(-5.8, 2.85, -5.7), _wood)
	_add_interactable("Supply Shelf", "Press E to inspect Supply Shelf", "The storage shelf is tidy. Restocking arrives in Phase 4.")
	_add_interactable("Cafe Table", "Press E to clean Cafe Table", "The table is clean.")
	_add_box("Trash bin", Vector3(0.55, 0.8, 0.55), Vector3(7.5, 0.4, 5.4), _dark_wood)
	_add_interactable("Trash Bin", "Press E to inspect Trash Bin", "The bin is empty and the cafe is tidy.")


func _add_interactable(object_name: String, prompt: String, message: String) -> void:
	var area: Interactable = InteractableScript.new()
	area.name = object_name
	area.prompt = prompt
	area.result_message = message
	area.position = _interaction_position(object_name)
	area.collision_layer = 1
	area.collision_mask = 0
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.85
	shape.shape = sphere
	area.add_child(shape)
	add_child(area)


func _interaction_position(object_name: String) -> Vector3:
	match object_name:
		"Espresso Machine":
			return Vector3(-2.2, 1.65, -1.75)
		"Coffee Grinder":
			return Vector3(-0.2, 1.5, -1.7)
		"Cash Register":
			return Vector3(3.2, 1.4, -1.8)
		"Cup Shelf":
			return Vector3(1.35, 1.4, -1.65)
		"Supply Shelf":
			return Vector3(-5.8, 2.0, -5.0)
		"Cafe Table":
			return Vector3(-5.3, 1.0, -0.2)
		"Trash Bin":
			return Vector3(7.5, 0.7, 5.4)
	return Vector3.ZERO


func _add_box(object_name: String, dimensions: Vector3, position: Vector3, material: Material, with_collision := true) -> void:
	var body := StaticBody3D.new() if with_collision else Node3D.new()
	body.name = object_name
	body.position = position
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	if with_collision:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
	add_child(body)


func _add_cylinder(object_name: String, radius: float, height: float, position: Vector3, material: Material, with_collision := true) -> void:
	var body := StaticBody3D.new() if with_collision else Node3D.new()
	body.name = object_name
	body.position = position
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	if with_collision:
		var collision := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		collision.shape = shape
		body.add_child(collision)
	add_child(body)


func _add_sphere(object_name: String, radius: float, position: Vector3, material: Material, with_collision := true) -> void:
	var body := StaticBody3D.new() if with_collision else Node3D.new()
	body.name = object_name
	body.position = position
	var mesh_instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	if with_collision:
		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = radius
		collision.shape = shape
		body.add_child(collision)
	add_child(body)


func _add_label(text: String, position: Vector3, font_size: int, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = position
	label.font_size = font_size
	label.modulate = color
	label.pixel_size = 0.008
	add_child(label)


func _material(color: Color, roughness := 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material


func _glass_material() -> StandardMaterial3D:
	var material := _material(Color(0.39, 0.59, 0.67, 0.45), 0.18)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material
