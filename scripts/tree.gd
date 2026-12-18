extends Area2D

func _on_body_entered(body) -> void:
	if body.name == "Bird":
		var main_node = get_tree().get_first_node_in_group("MainGame")
		if main_node and main_node.has_method("bird_hit"):
			main_node.bird_hit()

func set_letter(letter: String):
	$Tree/Label1.text = letter
	$Tree/Label1.show()

func hide_letter():
	$Tree/Label1.hide()
