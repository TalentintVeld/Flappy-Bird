extends CharacterBody2D

@onready var player: AnimatedSprite2D = $Bird
@onready var collision0: CollisionPolygon2D = $CollisionFrame0
@onready var collision1: CollisionPolygon2D = $CollisionFrame1
@onready var collision2: CollisionPolygon2D = $CollisionFrame2

const GRAVITY: int = 1400
const MAX_VEL: int = 500
const FLAP_SPEED: int = -350
const START_POS = Vector2(50, 175)

var flying: bool = false
var falling: bool = false

func _ready() -> void:
	player.frame_changed.connect(update_collision)
	update_collision()
	reset()

func update_collision() -> void:
	collision0.set_deferred("disabled", player.frame != 0)
	collision1.set_deferred("disabled", player.frame != 1 and player.frame != 3)
	collision2.set_deferred("disabled", player.frame != 2)

func reset() -> void:
	flying = false
	falling = false
	velocity = Vector2.ZERO
	position = START_POS
	set_rotation(0)
	player.stop()
	
func _physics_process(delta) -> void:
	if flying or falling:
		velocity.y += GRAVITY * delta
		if velocity.y > MAX_VEL:
			velocity.y = MAX_VEL
		if flying:
			player.play("flying")
		elif falling:
			player.stop()
			set_rotation(PI / 2)
		move_and_collide(velocity * delta)
		
func flap() -> void:
	velocity.y = FLAP_SPEED
	
