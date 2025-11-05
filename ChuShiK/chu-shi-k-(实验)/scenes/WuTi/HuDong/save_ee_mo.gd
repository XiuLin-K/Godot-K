extends Interactable

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func interact() -> void:
	super()
	animation_player.play("ren_2")
	Game.save_game()
