extends Area2D

@onready var enemy: AnimatedSprite2D = $Enemy
@onready var collision0: CollisionPolygon2D = $CollisionFrame0
@onready var collision1: CollisionPolygon2D = $CollisionFrame1
@onready var collision2: CollisionPolygon2D = $CollisionFrame2

func _ready() -> void:
	enemy.frame_changed.connect(update_collision)
	update_collision()
	reset()

func update_collision() -> void:
	collision0.set_deferred("disabled", enemy.frame != 0)
	collision1.set_deferred("disabled", enemy.frame != 1 and enemy.frame != 3)
	collision2.set_deferred("disabled", enemy.frame != 2)

func reset() -> void:
	enemy.stop()

func _physics_process(_delta) -> void:
	enemy.play("flying")

func _on_body_entered(body) -> void:
	if body.name == "Bird":
		var main_node = get_tree().get_first_node_in_group("MainGame")
		if main_node and main_node.has_method("bird_hit"):
			main_node.bird_hit()
