extends Node2D


#Negative Y moves UP 
@export var move_offset: Vector2 = Vector2(0, -200)
# Totla Second of 1 up and down trip
var duration: float = 4.0

func _ready() -> void:
	start_tween()

func start_tween() -> void:
	var tween = get_tree().create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_loops().set_parallel(false)
	tween.tween_property($AnimatableBody2D, "position", move_offset, duration /2.0)
	tween.tween_property($AnimatableBody2D, "position", Vector2.ZERO, duration /2.0)
