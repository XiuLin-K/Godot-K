extends Interactable


@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var you: Marker2D = $You
@onready var zuo: Marker2D = $Zuo
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var m: Sprite2D = $M

@export var ZhuangTai :=false
#自己相对于玩家的方向位置，0是左 1是右
var WeiZhi =1
var direction :=K.Direction.RIGHT


func _ready() -> void:
	Name="MuMen"
	if ZhuangTai:
		animation_player.play("Kai")
	else:
		animation_player.play("Guan")
	#设置射线发生碰撞返回信息
	ray_cast_2d.enabled=true
	#信号绑定

func _physics_process(delta: float) -> void:
	if ray_cast_2d.is_colliding():
		m.z_index=2
	else:
		m.z_index=0
	
#和父类同名的函数
func interact() -> void:
	#使用父类的同名函数生效
	var MenKaiGuan=ZhuangTai
	super()
	if ZhuangTai:
		animation_player.play_backwards("HuDong")
		ZhuangTai=!ZhuangTai
	else:
		animation_player.play("HuDong")
		ZhuangTai=!ZhuangTai
	
	var ZuoBiao
	if ray_cast_2d.is_colliding():
		WeiZhi=1
		ZuoBiao=you.global_position
		direction =K.Direction.LEFT
	else:
		WeiZhi=0
		ZuoBiao=zuo.global_position
		direction =K.Direction.RIGHT
		
	var tree := get_tree()
	var data :=Game.HuDongHuoQu_game()
	tree.current_scene.update_player(ZuoBiao,direction,data.player.XingTai)
