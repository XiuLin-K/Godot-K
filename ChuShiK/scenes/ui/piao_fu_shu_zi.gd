extends Marker2D

@onready var label: Label = $Label
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func ShangHaiZhi(damage:int) -> void:
	label.text = str(damage)
