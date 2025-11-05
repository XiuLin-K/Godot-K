extends StaticBody2D
@onready var cryo_pod: Sprite2D = $"Cryo-pod"

#休眠仓呼吸灯

func _on_area_2d_body_entered(body: Node2D) -> void:
	#print(body.name)
	if body.name=="ZhenTan":
		cryo_pod.modulate.a=0.5


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name=="ZhenTan":
		cryo_pod.modulate.a=1
