extends Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
#
#func _ready() -> void:
	#animation_player.play("A")


func DongHua(name:String)-> void:
	await ready
	#print(name)
	animation_player.play(name)
	await animation_player.animation_finished
	queue_free()

	
