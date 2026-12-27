extends Area2D

# How strongly the air pushes upward ( higher= faster)
@export var lift_force: float = 1600.0
# Maximum upward flying speed so you dont shoot out to fast
@export var max_upward_speed: float = -450.0

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is CharacterBody2D:
			body.velocity.y -= lift_force * delta
			if body.velocity.y < max_upward_speed:
				body.velocity.y = max_upward_speed
		elif body is RigidBody2D:
			body.apply_central_force(Vector2(0, -lift_force * 1.5))
