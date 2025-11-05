extends Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("HuDong"):
		animation_player.play_backwards("new_animation")
		
