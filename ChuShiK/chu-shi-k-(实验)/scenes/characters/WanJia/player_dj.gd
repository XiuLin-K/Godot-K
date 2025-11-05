class_name player_DJ
extends CharacterBody2D


#状态
enum State{
	IDLE,
	QIANZOU,
	HouZou,
	TIAO,
	QianTiao,
	HouTiao,
	XIALOU,
	ZHUOLOU,
	QiTiao,
	Dun,
	ZhanQi,
	ZhuanSheng,
	QingJi_1,
	QingJi_2,
	QingJi_3,
	QingJi_4,
	ZhongJi_1,
	ZhongJi_2,
	ShouJi,
	ShouJi_Qing,
	Die,
}

#属性
#攻击力
var ATK : int = 5
#防御力
var DEF : int =1


#当前攻击状态 用来决定接下来进入哪一个攻击
var state_transitions = {
	State.QingJi_1: {
		1: State.QingJi_2,
		2: State.ZhongJi_1
	},
	State.QingJi_2: {
		1: State.QingJi_3,
		2: State.ZhongJi_2
	},
	State.QingJi_3: {
		1: State.QingJi_4
	},
	State.ZhongJi_1: {
		1: State.QingJi_3,
		2: State.ZhongJi_2
	}
}

#形态
#var XingTai:= 

enum Direction {
	LEFT = -1,
	RIGHT = +1,
}

#站在地板上的状态
const GROUND_STATES :=[
	State.IDLE, State.QIANZOU, State.ZHUOLOU,State.Dun,State.ZhanQi,State.QiTiao,
	State.QingJi_1,State.QingJi_2,State.QingJi_3,State.QingJi_4,State.ZhongJi_1,
	State.ZhongJi_2,State.ShouJi,State.ShouJi_Qing
	]

#速度
const RUN_SPEED := 80.0
#跳跃
const JUMP_VELOCITY := -500.0
#加速度
const ACCELERATION := RUN_SPEED/0.1
#常量 被击退的速度
const KNOCKBACK_AMOUNT := 212.0

#角色的碰撞信息
var collision
#碰撞的实体类型
var collider
#碰撞的位置
var collision_normal

#是否可以连击
@export var can_combo := false #轻攻击
#记录是否在连击变量内按下事件
var is_can_requested :=false

#按下的内容 
# 1 = J, 2 = K, 3 = U, 4 = I
var LianJiAanJian :=0

#获取到跳跃的方向
var JumpDirection=0

#待处理的伤害
var pending_damage: Damage
#拿到重力值
var defalut_gravity :=ProjectSettings.get("physics/2d/default_gravity") as float
#拿到第一帧
var is_first_tick :=false
#交互脚本
var interacting_with:Interactable

@onready var graphics: Node2D = $Graphics
@onready var sprite_2d: Sprite2D = $Graphics/Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var tiao_timer: Timer = $TiaoTimer
@onready var stats: Stats = $Stats
@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D


@export var direction := Direction.RIGHT:
	set(v):
		direction = v
		if not is_node_ready():
			await ready
		graphics.scale.x = direction

#按键输入事件
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Tiao"):
		tiao_timer.start()
		
	if event.is_action_released("Tiao"):
		tiao_timer.stop()
		if velocity.y < JUMP_VELOCITY/2:
			velocity.y = JUMP_VELOCITY / 2
			
	if event.is_action_pressed("Attack") and can_combo:
		is_can_requested=true
		LianJiAanJian=1
		
	if event.is_action_pressed("ZhongJi") and can_combo:
		is_can_requested=true
		LianJiAanJian=2
	
		
		

#在每一帧的物理处理函数里
func tick_physics(state:State,delta: float) -> void:
	match state:
		State.IDLE:
			move(defalut_gravity,delta,RUN_SPEED)
			
		State.QIANZOU,State.HouZou:
			move(defalut_gravity,delta,RUN_SPEED)
		State.TIAO:
			#var state_direction := Input.get_axis("move_zuo","move_you")
			#如果是is_first_tick 第一帧就传入0.0 把重力关掉
			#move(0.0 if is_first_tick else defalut_gravity ,delta,0.0)
		#State.QianTiao:
			moveTiao(0.0 if is_first_tick else defalut_gravity ,delta,RUN_SPEED+80,JumpDirection)
			
		State.XIALOU:
			move(defalut_gravity,delta,RUN_SPEED+80.0) 
			
		State.ZHUOLOU,State.QiTiao,State.Dun,State.ZhanQi,State.Dun,State.ZhanQi,State.ZhuanSheng:
			stand(delta) 
			
		State.QingJi_1,State.QingJi_2,State.QingJi_3,State.QingJi_4,State.ZhongJi_1,State.ZhongJi_2:
			stand(delta)
			
		State.ShouJi,State.ShouJi_Qing:
			stand(delta)
			
	#更新自己的位置在全局 使敌人检测
	QuanJuPlayer.set_player_position(self.global_position)
	
	is_first_tick=false
	
func move(gravity:float,delta:float,RUN_SPEED:float)-> void:
	#拿到玩家所输入的方向
	#这行代码获取玩家的输入方向。Input.get_axis函数用于获取两个输入动作之间的轴值。这里假设move_zuo对应键盘上的a键，move_you对应键盘上的b键。
	#当玩家按下a键时，direction的值为负数（例如-1），表示向左移动。
	#当玩家按下b键时，direction的值为正数（例如1），表示向右移动。
	#如果没有按键输入，direction的值为0.
	var direction := Input.get_axis("move_zuo","move_you")
	velocity.x = move_toward(velocity.x, direction * RUN_SPEED, ACCELERATION * delta)
	velocity.y += gravity * delta
	#is_zero_approx(direction)函数用于判断direction是否接近于0（即没有按键输入）
	#如果direction不为0（即有按键输入），则根据direction的正负值来翻转角色的水平方向（sprite_2d.flip_h）
	#if not is_zero_approx(direction):
		#sprite_2d.flip_h = direction<0
	
	move_and_slide()
	#判断是否脚下有角色，有就隐藏自己的碰撞层，防止踩在别的角色头上
	collision = get_last_slide_collision()
	if collision:
		collider = collision.get_collider()
		collision_normal = collision.get_normal()
		if collision_normal == Vector2(0,-1) and collider is CharacterBody2D:
			collision_layer=0
			collision_mask=1
		else:
			collision_layer=2
			collision_mask=5

func stand(delta: float) -> void:
	var direction := Input.get_axis("move_zuo","move_you")
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
	velocity.y += defalut_gravity * delta

	move_and_slide()

func moveTiao(gravity:float,delta:float,RUN_SPEED:float,direction2:float)-> void:
	velocity.x = move_toward(velocity.x, direction2 * RUN_SPEED, ACCELERATION * delta)
	velocity.y += gravity * delta
	move_and_slide()

#状态机	
func get_next_state(state:State) -> int:
	if stats.health <=0:
		return ZhuangTaiJi.KEEP_CURRENT if state == State.Die else State.Die
	
	#如果有任何待处理的伤害 进入受伤逻辑里处理
	if pending_damage:
		return State.ShouJi_Qing
	
	#拿到玩家所输入的方向
	var state_direction := Input.get_axis("move_zuo","move_you")
	#跳跃成立否
	var should_tiao := is_on_floor() and tiao_timer.time_left>0
	if should_tiao :
		if State.Dun:	
			JumpDirection=Input.get_axis("move_zuo","move_you")
			return State.TIAO
		else:	
			return State.QiTiao
		#if State.Dun:
			#return State.TIAO
		#else:	
			#return State.QiTiao
	
	var YiDongAanJianShiJian = Input.is_action_just_pressed("move_zuo") or Input.is_action_just_pressed("move_you")
	
	#玩家目前是不是站立不动的
	var  is_still = is_zero_approx(state_direction) and is_zero_approx(velocity.x)
	
	if state in GROUND_STATES and not is_on_floor():
		return State.XIALOU

	match state:
		State.IDLE:
			if Input.is_action_just_pressed("ZhongJi"):
				return State.ZhongJi_1
			if Input.is_action_just_pressed("Attack"):
				return State.QingJi_1
			if Input.is_action_just_pressed("move_shang"):
				return State.ZhuanSheng
			if Input.is_action_just_pressed("move_xia"):
				return State.Dun
			if not is_still:
				if direction>0:
					return State.QIANZOU if state_direction>0 else State.HouZou
				else:
					return State.QIANZOU if state_direction<0 else State.HouZou

		State.QIANZOU:
			if direction>0 and Input.is_action_just_pressed("move_zuo"):
				return State.HouZou
			if direction<0 and Input.is_action_just_pressed("move_you"):
				return State.HouZou

			if Input.is_action_just_pressed("ZhongJi"):
				return State.ZhongJi_1
			if Input.is_action_just_pressed("Attack"):
				return State.QingJi_1
			if Input.is_action_just_pressed("move_shang"):
				return State.ZhuanSheng
			if Input.is_action_just_pressed("move_xia"):
				return State.Dun
			if is_still:
				return State.IDLE

		State.HouZou:
			if direction>0 and Input.is_action_just_pressed("move_you"):
				return State.QIANZOU
			if direction<0 and Input.is_action_just_pressed("move_zuo"):
				return State.QIANZOU
				
			if Input.is_action_just_pressed("ZhongJi"):
				return State.ZhongJi_1
			if Input.is_action_just_pressed("Attack"):
				return State.QingJi_1
			if Input.is_action_just_pressed("move_shang"):
				return State.ZhuanSheng
			if Input.is_action_just_pressed("move_xia"):
				return State.Dun
			if is_still:
				return State.IDLE

		State.QiTiao:
			if not animation_player.is_playing():
				JumpDirection=Input.get_axis("move_zuo","move_you")
				return State.TIAO
		
		State.TIAO:
			if velocity.y>=0:
				return State.XIALOU
				
		State.XIALOU:
			if is_on_floor() and collider is TileMapLayer:
				return State.ZHUOLOU if is_still else State.QIANZOU
			
		State.ZHUOLOU:
			if Input.is_action_pressed("move_xia"):
				return State.Dun
			if not animation_player.is_playing():
				return State.IDLE
		
		State.Dun:
			if Input.is_action_just_released("move_xia"):
				return State.ZhanQi
				
		State.ZhanQi:
			if not animation_player.is_playing():
				return State.IDLE
		
		State.ZhuanSheng:
			if not animation_player.is_playing():
				return State.IDLE
		
		State.QingJi_1:
			if not animation_player.is_playing():
				if is_can_requested:
					return state_transitions[State.QingJi_1].get(LianJiAanJian, State.IDLE)
				else:
					return State.IDLE
		
		State.QingJi_2:
			if not animation_player.is_playing():
				if is_can_requested:
					return state_transitions[State.QingJi_2].get(LianJiAanJian, State.IDLE)
				else:
					return State.IDLE
					
		State.QingJi_3:
			if not animation_player.is_playing():
				if is_can_requested:
					return state_transitions[State.QingJi_3].get(LianJiAanJian, State.IDLE)
				else:
					return State.IDLE
		
		State.QingJi_4:
			if not animation_player.is_playing():
				return State.IDLE
		
		State.ZhongJi_1:
			if not animation_player.is_playing():
				if is_can_requested:
					return state_transitions[State.ZhongJi_1].get(LianJiAanJian, State.IDLE)
				else:
					return State.IDLE
		
		State.ZhongJi_2:
			if not animation_player.is_playing():
				return State.IDLE
		
		State.ShouJi:
			return State.ShouJi_Qing
			
		State.ShouJi_Qing:
			if not animation_player.is_playing():
				return State.IDLE
		
	return ZhuangTaiJi.KEEP_CURRENT

#再退出和进入状态的时候执行逻辑
func transition_state(from:State,to:State) -> void:
	match to:
		State.IDLE:
			animation_player.play("Idle")
			
		State.QIANZOU:
			animation_player.play("QianZou")
			
		State.HouZou:
			animation_player.play("HouZou")
			
		State.TIAO,State.QianTiao,State.HouTiao:
			animation_player.play("Tiao")
			velocity.y = JUMP_VELOCITY
			tiao_timer.stop()
			
		State.XIALOU:
			animation_player.play("XiaLou")
			
		State.ZHUOLOU:
			animation_player.play("ZhuoLuo")
			
		State.QiTiao:
			animation_player.play("TiaoZhunBei")
			
		State.Dun:
			animation_player.play("Dun")
	
		State.ZhanQi:
			animation_player.play("ZhanQi")
		
		State.ZhuanSheng:
			direction *=-1
			animation_player.play("ZhuanSheng")
	
		State.QingJi_1:
			animation_player.play("QingJi1")
			LianJiAanJian=0
			is_can_requested=false
			
		State.QingJi_2:
			animation_player.play("QingJi2")
			LianJiAanJian=0
			is_can_requested=false
			
		State.QingJi_3:
			animation_player.play("QingJi3")
			LianJiAanJian=0
			is_can_requested=false
			
		State.QingJi_4:
			animation_player.play("QingJi4")
			LianJiAanJian=0
			is_can_requested=false
			
		State.ZhongJi_1:
			animation_player.play("ZhongJi1")
			LianJiAanJian=0
			is_can_requested=false
			
		State.ZhongJi_2:
			animation_player.play("ZhongJi2")
			LianJiAanJian=0
			is_can_requested=false
			
		State.ShouJi_Qing:
			animation_player.play("ShouJi_Qing")
			
			stats.health -= pending_damage.amoubt
			
			#被击退的逻辑
			#从伤害来源的位置指向自己的位置
			var dir := pending_damage.source.global_position.direction_to(global_position)
			#被击退的速度
			velocity = dir * KNOCKBACK_AMOUNT
			
			if dir.x >0:
				direction=Direction.LEFT
			else:
				direction=Direction.RIGHT
			
			pending_damage=null
		
	is_first_tick=true

#获取命中点 / 用来获取这个角色的攻击力等属性
func get_hit_potin(hurtbox)-> int:
	#print(hurtbox)
	# 初始化攻击力减去防御力的结果
	var damage = ATK - hurtbox.DEF
	
	return damage
	
func _on_hurtbox_hurt(hitbox: Hitbox,hurtbox:Hurtbox) -> void:
	 #新建Damage对象
	pending_damage =Damage.new()
	 #获取要扣的伤害
	pending_damage.amoubt=hitbox.owner.get_hit_potin(hurtbox.owner)
	 #获取伤害的来源
	pending_damage.source=hitbox.owner
	#print("伤害来源",hitbox.owner)
	#gpu_particles_2d.global_position
	
	#
	 # 实例化粒子效果
	#var hit_effect = load("res://TeXiao/DaJiTeXiao/di_jia_bei_te_xiao.tscn").instantiate()
	 # 将粒子效果添加到场景中
	#get_parent().add_child(hit_effect)
	 # 设置粒子效果的位置为命中位置
	#hit_effect.global_position = hurtbox.global_position
	 # 播放粒子效果
	#hit_effect.emitting = true	
