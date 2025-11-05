class_name  entry_point
extends Marker2D

@export var direction :=K.Direction.RIGHT

func _ready() -> void:
	#加入到entry_opints分组里 方便后续查找
	add_to_group("entry_opints")
