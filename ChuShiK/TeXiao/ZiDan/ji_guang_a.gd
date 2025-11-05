extends BaseBullet
@export var max_length: float = 10.0  # 激光最大长度
@export var duration: float = 0.1      # 激光显示时间

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var ji_guang: Sprite2D = $JiGuang
@onready var ray_cast_2d: RayCast2D = $RayCast2D

func _ready():
	animation_player.play("A")
	ATK=70
	speed=0
	super._ready()
	
	
func _process(delta):
	if ray_cast_2d.is_colliding():
		animation_player.pause
