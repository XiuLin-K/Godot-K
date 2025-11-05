extends Interactable
@onready var men_01: Node2D = $".."

#和父类同名的函数
func interact() -> void:
	#使用父类的同名函数生效
	super()
	men_01.ZhuangTaiQieHuan()
