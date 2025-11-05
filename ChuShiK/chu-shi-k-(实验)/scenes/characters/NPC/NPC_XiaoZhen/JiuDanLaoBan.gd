extends NpcMoBan

enum State{
	IDLE,
	DuiHua,
	Die,
	WALK,
}

#属性
var speed = 50

@onready var ray_cast_2d: RayCast2D = $Graphics/RayCast2D


	
func tick_physics(state:State,delta:float)-> void:
	match state:
		State.IDLE,State.DuiHua:
			move(0.0,delta)
		State.WALK:
			move(speed,delta)
	is_first_tick=false

#状态机
func get_next_state(state: State) -> int:

	if DuiHuaShiJian:
		DuiHuaShiJian=false
		#面向玩家
		if self.global_position < QuanJuPlayer.get_player_position():
			direction = Direction.RIGHT
		else:
			direction = Direction.LEFT
		return State.DuiHua
	match state:
		State.IDLE:
			if not is_first_tick and timer.is_stopped():
				return State.WALK
		State.WALK:
			if not is_first_tick and timer.is_stopped():
				return State.IDLE
			if ray_cast_2d.is_colliding():
				return State.IDLE
		State.DuiHua:
			if not DuiHuaXiTong.main_dialogue:
				return State.IDLE
			
			
		
	return ZhuangTaiJi.KEEP_CURRENT

func transition_state(from:State, to :State) -> void:
	timer.stop()
	match to:
		State.IDLE:
			#持续时间
			timer.wait_time=randi() % 3 + 1 #1~4秒
			timer.start()
			animation_player.play("IDLE")
		State.WALK:
			if ray_cast_2d.is_colliding():
				print("改变方向")
				direction=-direction
			else:
				#调用函数随机朝向
				FangXiangSuijI()
			timer.wait_time=randi() % 4 + 1 #1~7秒
			timer.start()
			animation_player.play("WALK")
			
		State.DuiHua:
			timer.start()
			animation_player.play("IDLE")
			
	is_first_tick=true

func _ready() -> void:
	DuiHuaShiJian=false

##互动信号
func _on_npc_hu_dong_interacted() -> void:
	DuiHuaShiJian=true
