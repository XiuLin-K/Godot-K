extends Teleporter
#和父类同名的函数
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func interact() -> void:
	#使用父类的同名函数生效
	animated_sprite_2d.play("QiDong")
	await animated_sprite_2d.animation_finished
	super()
