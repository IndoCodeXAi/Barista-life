extends Area3D
class_name Interactable

@export var prompt: String = "Press E to interact"
@export_multiline var result_message: String = "You used this item."


func interact(_actor: Node) -> String:
	return result_message
