extends StaticBody2D

@export var dialogue_lines: Array[String] = [
	"Hey! Need a boost up there?",
	"Dont worry were replacable right you keep going jump on me :)"
]
# Drag a Marker2D from level to this spot
@export var walk_target: Node2D
@export var walk_speed: float = 160.0

var player_in_range: bool = false
var current_line: int = 0
var is_gold: bool = false
var is_walking: bool = false

func _ready() -> void:
	$Label.text = ""
	$TalkArea.body_entered.connect(_on_talk_area_entered)
	$TalkArea.body_exited.connect(_on_talk_area_exited)

func _on_talk_area_entered(body: Node2D) -> void:
	if is_gold or not  (body is CharacterBody2D):
		return
	player_in_range = true
	current_line = 0
	$Label.text = dialogue_lines[0] + "\n[Press E]"

func _on_talk_area_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		player_in_range = false
		if not is_gold:
			$Label.text = ""

func _process(_delta: float) -> void:
	if is_gold or not player_in_range:
		return
	
	if Input.is_action_just_pressed("interact"):
		advance_dialogue()

func advance_dialogue() -> void:
	current_line += 1
	if current_line < dialogue_lines.size():
		$Label.text = dialogue_lines[current_line] + "\n[Press E]"
	else:
		start_walking_to_spot()

func start_walking_to_spot() ->void:
	$Label.text = ""
	if walk_target == null:
		turn_mascot_to_gold()
		return
	
	is_walking = true
	var distance: float = global_position.distance_to(walk_target.global_position)
	var duration: float = distance / walk_speed
	
	var tween = create_tween()
	tween.tween_property(self, "global_position", walk_target.global_position, duration)
	tween.tween_callback(turn_mascot_to_gold)

func turn_mascot_to_gold() -> void:
	is_walking = false
	is_gold= true
	$ColorRect.color = Color(1.0, 0.84, 0.0) # Solid gold color
	# Widens him slightly into a stepping tool statue
	$CollisionShape2D.shape.size = Vector2(56, 60)
	$ColorRect.size = Vector2(56, 60)
	$ColorRect.position = Vector2(-28, -30)
	$TalkArea/Mouth.position.y = -8.0
