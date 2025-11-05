extends BaseBullet  # 继承修改后的BaseBullet
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready():
	# 设置火球特有属性
	speed = 350.0
	ATK=20
	animation_player.play("A")
	SoundManager.play_sfx("HuoQiu")
	super._ready()
	
# 可以添加火球特有逻辑

func _on_hitbox_hit(hurtbox: Variant,hit_position, hurt_shape_position) -> void:
	speed=0
	animation_player.play("B")
	await animation_player.animation_finished
	queue_free()


func _on_hurtbox_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	speed=0
	animation_player.play("B")
	await animation_player.animation_finished
	queue_free()
