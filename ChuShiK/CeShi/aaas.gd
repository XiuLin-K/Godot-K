extends Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("HuDong"):
		animation_player.play_backwards("new_animation")
		
var A ="c"
var B ="s"
var C ="a"
func _ready() -> void:
	print(A,B,C)
	printt(A,B,C)
	prints(A,B,C)
