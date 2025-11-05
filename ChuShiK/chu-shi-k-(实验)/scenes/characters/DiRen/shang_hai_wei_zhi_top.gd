extends Marker2D

#导入漂浮数字
@export var damage_node : PackedScene

func _ready() -> void:
	randomize()

func popup(ShangHaiShuZhi):
	var damage = damage_node.instantiate()
	damage.position = global_position
	var tween =get_tree().create_tween()
	tween.tween_property(damage,"position",global_position + _get_direction(),0.75)
	get_tree().current_scene.add_child(damage)
	damage.ShangHaiZhi(ShangHaiShuZhi)

func _get_direction():
	return Vector2(randf_range(-1,1), -randf()) *16

#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("CeShi"):
		#popup()
		#print(damage_node)
