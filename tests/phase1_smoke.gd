extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var main_scene := load("res://scenes/main/main.tscn")
	assert(main_scene != null, "Main scene failed to load.")
	var main: Node = main_scene.instantiate()
	root.add_child(main)
	await physics_frame

	var player: PlayerController = main.get_node("Player")
	player.global_position = Vector3(-2.2, 0.15, 0.5)
	player.rotation.y = 0.0
	await physics_frame

	var interaction_ray: RayCast3D = player.get_node("Head/Camera3D/InteractionRay")
	interaction_ray.force_raycast_update()
	assert(interaction_ray.is_colliding(), "Interaction ray did not hit the espresso machine.")
	var target := interaction_ray.get_collider() as Interactable
	assert(target != null, "Ray hit a non-interactable object.")
	assert(target.name == "Espresso Machine", "Ray did not hit the expected station.")
	assert(
		target.interact(player).contains("Phase 2"),
		"Espresso machine returned an unexpected interaction response."
	)
	print("Phase 1 interaction smoke test passed.")
	quit()
