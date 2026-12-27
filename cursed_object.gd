extends RigidBody2D

@export var is_food: bool =false
var is_gold: bool = false

func _ready() ->void:
	# Make food red so we can tell it apart
	if is_food:
		$ColorRect.color = Color.RED

func turn_to_gold() -> void:
	if is_gold:
		return
	
	is_gold = true 
	$ColorRect.color = Color.GOLD
	
	#  Keep gold slightly heavier that normal,  but enough to still move it aroud
	mass=1.5
	
	#Make gold smooth so they slide dont get stuck on the floor
	var gold_mat = PhysicsMaterial.new()
	gold_mat.friction = 1.2
	physics_material_override = gold_mat
	
	#Wake the physics body up so it doesnt freeze in place
	sleeping = false
	
	if is_food:
		is_food = false
		print("Ruined! You turned food to gold!")
		var player = get_tree().current_scene.get_node_or_null("player")
		if player and player.has_method("show_status"):
			player.show_status("RUINED! Press R to Restart", Color.RED)

func check_cursed_object() -> void:
	if not is_inside_tree():
		return
	var remaining_normal = 0
	for obj in get_tree().get_nodes_in_group("Cursed_objects"):
		if not obj.is_gold:
			remaining_normal += 1

	if remaining_normal == 0:
		print("Ruined! You turned food to gold!")
		for obj in get_tree().get_nodes_in_group("Cursed_objects"):
			if not obj.is_gold:
				pass #get_tree()

func _on_body_entered(body: Node) -> void:
	if body.name == "player":
		turn_to_gold()
