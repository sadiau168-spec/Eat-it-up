extends CharacterBody2D


const SPEED = 250.0
const JUMP_VELOCITY = -400.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var level_won: bool = false

func _physics_process(delta: float) -> void:
	# Restart level with R.
	if Input.is_action_just_pressed("ui_text_backspace") or Input.is_key_pressed(KEY_R):
		get_tree().reload_current_scene()

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Jump(Space/Up)
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Left/Right movement
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		# Flip mouth direction when turning
		$MouthArea.scale.x = sign(direction)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	move_and_slide()
	
	# Push rigidBody2D objects gently so player doesnt get stuck and turn to gold
	for i in get_slide_collision_count():
		var col = get_slide_collision(i)
		var collider = col.get_collider()
		if collider is RigidBody2D:
			# only push horizontally (ignore standing on top of the block)
			var push_dir = Vector2(-col.get_normal().x, 0)
			if push_dir.x != 0:
				collider.sleeping = false
				collider.apply_central_impulse(push_dir * 180.0)
		elif collider is StaticBody2D and collider.has_node("ColorRect"):
			collider.get_node("ColorRect").color = Color.GOLD

func _on_touch_area_body_entered(body: Node2D) -> void:
	# If this is the apple, check if the player is facing it—if so, eat it!
	if body.get("is_food") == true:
		var facing_dir = sign($MouthArea.scale.x)
		var to_apple = sign(body.global_position.x - global_position.x)
		if facing_dir == to_apple or $MouthArea.overlaps_body(body):
			eat_apple(body)
			return

	if body.has_method("turn_to_gold"):
		body.turn_to_gold()
	elif body is StaticBody2D and body.has_node("ColorRect"):
		body.get_node("ColorRect").color = Color.GOLD


func _on_mouth_area_body_entered(body: Node2D) -> void:
	if body.get("is_food") == true and body.get("is_gold") == false:
		eat_apple(body)


func eat_apple(apple: Node2D) -> void:
	if level_won:
		return
	level_won = true
	apple.queue_free()
	show_status("YOU ATE THE APPLE! YOU WIN!", Color.DARK_GREEN)
	await get_tree().create_timer(1.0).timeout
	
	# Check the scene file path instead of node name so capitalization never breaks it!
	var scene_path = get_tree().current_scene.scene_file_path.to_lower()
	if "level_1" in scene_path or "level1" in scene_path:
		get_tree().change_scene_to_file("res://level_2.tscn")
	elif "level_2" in scene_path or "level2" in scene_path:
		get_tree().change_scene_to_file("res://level_3.tscn")
	elif "level_3" in scene_path or "level3" in scene_path:
		get_tree().change_scene_to_file("res://level_4.tscn")
	elif "level_4" in scene_path or "level4" in scene_path:
		get_tree().change_scene_to_file("res://level_5.tscn")
	elif "level_5" in scene_path or "level5" in scene_path:
		get_tree().change_scene_to_file("res://level_6.tscn")
	else:
		show_status("YOU BEAT ALL LEVELS! Press R to play again", Color.GOLD)

func show_status(text: String, text_color: Color) -> void:
	print(text)
	if has_node("CanvasLayer/StatusLabel"):
		$CanvasLayer/StatusLabel.text = text
		$CanvasLayer/StatusLabel.modulate = text_color
