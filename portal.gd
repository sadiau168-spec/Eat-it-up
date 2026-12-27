extends Area2D

@export var target_portal: Area2D
@export var launch_velocity: Vector2 = Vector2(300, -450)
@export var portal_color: Color = Color(0.2, 0.6, 1.0)

var can_teleport: bool = true

func _ready() -> void:
	$ColorRect.color = portal_color
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not can_teleport or target_portal ==null:
		return
	if body is CharacterBody2D or body is RigidBody2D:
		target_portal.receive_body(body, launch_velocity)

func receive_body(body: Node2D, out_velocity: Vector2) -> void:
	can_teleport = false
	body.global_position = global_position
	if body is CharacterBody2D:
		body.velocity = out_velocity
	elif body is RigidBody2D:
		body.linear_velocity = out_velocity
	await get_tree().create_timer(0.4).timeout
	can_teleport = true
