extends Node

@export var blocks: Array[StaticBody2D] = []
@export var keep_two_solid: bool = true

var current_step: int = 0

func _ready() -> void:
	$Timer.timeout.connect(_on_timer_timeout)
	update_blocks()

func _on_timer_timeout() -> void:
	current_step = (current_step + 1) % blocks.size()
	update_blocks()

func update_blocks() -> void:
	if blocks.is_empty():
		return
	var next_step: int = (current_step + 1) % blocks.size()
	
	for i in range(blocks.size()):
		var is_active:bool = (i == current_step) or (keep_two_solid and i == next_step)
		set_block_state(blocks[i], is_active)

func set_block_state(block: StaticBody2D, active: bool) -> void:
	var shape: CollisionShape2D = block.get_node("CollisionShape2D")
	shape.set_deferred("disabled", not active)
	block.modulate.a = 1.0 if active else 0.2
