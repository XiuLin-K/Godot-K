class_name Interactable
extends Area2D

 #作为Interactable不应该呆在任何一个层上
 #但是要主动去寻找player层上的对象

signal interacted

#我是谁
var Name ="a"

func _init() ->void:
	collision_layer=0
	collision_mask=0
	set_collision_mask_value(7,true)

	#在函数里手动连接信号
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

#交互逻辑
func interact() -> void:
	print("[interact] %s"  % name)
	interacted.emit()

func _on_body_entered(player:K)-> void:
	#print(player)
	player.register_interactable(self)

func _on_body_exited(player:K)-> void:
	player.unregister_interactable(self)
