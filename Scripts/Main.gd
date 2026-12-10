extends Node2D

@export var tree_scene: PackedScene
@export var enemy_scene: PackedScene
@export var finish_scene: PackedScene

const SCROLL_SPEED: float = 125.0
const TREE_DELAY: int = 150
const WORD: String = "HARIG"

var game_running: bool
var game_over: bool
var finish_spawned: bool = false
var scroll: float = 0.0
var score
var trees: Array
var enemies: Array
var tree_count: int = 0
var enemy_count: int = 0
var letter_index: int = 0
var audio = AudioStreamPlayer.new()

func _ready() -> void:
	add_to_group("MainGame")
	new_game()
	
func new_game() -> void:
	game_running = false
	game_over = false
	finish_spawned = false
	score = 0
	scroll = 0.0
	tree_count = 0
	enemy_count = 0
	letter_index = 0
	
	for tree in trees:
		if is_instance_valid(tree):
			tree.queue_free()
	
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
			
	trees.clear()
	enemies.clear()
	$Bird.reset()
	$Won.visible = false
	$Again.visible = false
	
func _input(event: InputEvent) -> void:
	if game_over == false:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_running == false:
					start_game()
				elif $Bird.flying:
					$Bird.flap()
					
func start_game() -> void:
	game_running = true
	$Bird.flying = true
	$Bird.flap()
	$TreeTimer.start()
	generate_trees()
	add_child(audio)
	audio.stream = preload("res://Audio/goose.mp3")
	
func _process(delta: float) -> void:
	if game_running:
		check_top()
		check_bottom()
		
		scroll += SCROLL_SPEED * delta
		if scroll >= 288:
			scroll = 0
			
		for tree in trees:
			if is_instance_valid(tree):
				tree.position.x -= SCROLL_SPEED * delta

		for enemy in enemies:
			if is_instance_valid(enemy):
				enemy.position.x -= SCROLL_SPEED * delta

func _on_tree_timer_timeout() -> void:
	generate_trees()

func generate_trees() -> void:
	if letter_index >= WORD.length():
		spawn_finish()
		return
	
	var tree = tree_scene.instantiate()
	tree.scale = Vector2(1.75, 1.75)
	tree.position.x = 288 + TREE_DELAY
	tree.position.y = 512 + randi_range(0, 70)
	
	if tree.has_node("Area2D"):
		if tree_count % 2 == 0 and letter_index < WORD.length():
			var next_letter = WORD[letter_index]
			if tree.get_node("Area2D").has_method("set_letter"):
				tree.get_node("Area2D").set_letter(next_letter)
			letter_index += 1
		elif tree.get_node("Area2D").has_method("hide_letter"):
			tree.get_node("Area2D").hide_letter()
			
	add_child(tree)
	trees.append(tree)
	tree_count += 1
	
	generate_enemies()

func generate_enemies() -> void:
	# audio.stop()
	var enemy = enemy_scene.instantiate()
	enemy.position.x = 288 + TREE_DELAY
	enemy.position.y = randi_range(45, 90)
	
	add_child(enemy)
	enemies.append(enemy)
	enemy_count += 1
	var random_bool = randf() < 0.5
	if random_bool:
		pass
		# audio.play()

func spawn_finish() -> void:
	if finish_spawned:
		return

	finish_spawned = true
	
	var finish = finish_scene.instantiate()
	finish.position.x = 288 + TREE_DELAY
	finish.position.y = 512 / 2.0
	
	if finish.has_node("Area2D"):
		finish.get_node("Area2D").body_entered.connect(_on_finish_entered)
	
	add_child(finish)
	trees.append(finish)
	
func _on_finish_entered(body) -> void:
	if body.name == "Bird" and letter_index >= WORD.length():
		$Won.visible = true
		stop_game()
	
func stop_game() -> void:
	$TreeTimer.stop()
	$Bird.flying = false
	game_running = false
	game_over = true

func check_top() -> void:
	if $Bird.position.y < 0:
		$Bird.flying = false
		$Bird.falling = true
		$Again.visible = true
		stop_game()
		
func check_bottom() -> void:
	if $Bird.position.y > 512:
		$Bird.flying = false
		$Bird.falling = true
		$Again.visible = true
		stop_game()
			
func bird_hit() -> void:
	if $Bird.falling or game_over:
		return
		
	game_over = true
	$Bird.flying = false
	$Bird.falling = true
	$Again.visible = true
	stop_game()

func _on_again_button_pressed() -> void:
	new_game()
