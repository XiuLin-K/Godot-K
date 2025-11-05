extends BaseBullet
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready():
	# 设置火球特有属性
	speed = 0
	ATK=33
	animation_player.play("A")
	super._ready()
	await animation_player.animation_finished
	speed = 400
	animation_player.play("B")

# 物理处理
func _physics_process(delta):
	super._physics_process(delta)



func _on_hitbox_hit(hurtbox: Variant,hit_position, hurt_shape_position) -> void:
	speed=0
	animation_player.play("Hit")
	await animation_player.animation_finished
	queue_free()


func _on_hurtbox_body_shape_entered(_body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	speed=0
	animation_player.play("Hit")
	await animation_player.animation_finished
	queue_free()
