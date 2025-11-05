class_name K
extends CharacterBody2D

enum Direction {
	LEFT = -1,
	RIGHT = 1,
}


#状态
enum State{
	IDLE,
	DEATH,
	WALK,
	JUMP,
	ATTACK,
	ATTACK2,
	HuoYanJian_1,
	HuoYanJian_2,
	HuoYanJian_3,
	HuoYanJianHouYao,
	HURIT,
	FALL,
	JUMP0,# 跳跃准备
	HuDong,
	QuanJi_1,
	Pao,
	BianShen,
	FaShe,# 新增射击相关状态
	HuaQiang,# 滑墙
	HuaQiang_Fall,
	DengQiangTiao,#蹬墙跳
	XuanGua,#悬挂
	DaoKe_Attack_1,
	DaoKe_Attack_2,
	DaoKe_Attack_3,
	GuoChangIdle, #过场闲置动画
}

#待处理的伤害
var penging_damage: Damage
#拿到重力值
var defalut_gravity :=ProjectSettings.get("physics/2d/default_gravity") as float
#交互脚本
var interacting_with: Array[Interactable]
#拿到第一帧
var is_first_tick :=false
#记录下落高度
var fall_from_Y : float


#拿到Graphics
@onready var graphics: Node2D = $Graphics
#郊狼计时器
@onready var coyote_timer: Timer = $CoyoteTimer2
#跳跃计时器
@onready var tiao_timer: Timer = $TiaoTimer2
#蓄力跳跃
@onready var xu_li_tiao: Timer = $XuLiTiao
#连续w跑步计时器
@onready var pao_timer: Timer = $PaoTimer

#滑强判断线
@onready var hand_checker: RayCast2D = $Graphics/HandChecker
@onready var foot_checker: RayCast2D = $Graphics/FootChecker
#悬挂判断线
@onready var xuan_gua_checker: RayCast2D = $Graphics/XuanGuaChecker

##拿到外壳
@onready var sprite_2d_2: Sprite2D = $Graphics/Sprite2D2



#魔法轮播图
@onready var ji_neng_lun_bo: Node2D = $JiNengLunBo
#形态轮播图
@onready var xin_tai_lun_bo: Node2D = $xin_tai_lun_bo

#形态倒计时
@onready var xin_tai_timer: Timer = $XinTaiTimer

#按键动画
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_te_xao: AnimationPlayer = $Animation_TeXao
@onready var zhuang_tai_ji: ZhuangTaiJi = $ZhuangTaiJi
@onready var stats: Node = Game.k_stats

#失败结束场景
@onready var game_over_screen: Control = $CanvasLayer/GameOverScreen
#暂停画面
@onready var zan_ting_cai_dan: Control = $CanvasLayer/ZanTingCaiDan


#如果 direction 被设置为 Direction.LEFT（值为 -1），则 graphics.scale.x 被设置为 1（因为 -(-1) 等于 1），这会导致 graphics 节点的图像水平翻转，表示敌人朝向左边。
@export var direction := Direction.RIGHT:
	set(v):
		direction = v
		if not is_node_ready():
			await ready
		graphics.scale.x = direction

# 子弹属性
@export var bullet_scenes: Dictionary = {
	"fire": preload("res://TeXiao/ZiDan/HuoQiu.tscn"),
	"LieNiao": preload("res://TeXiao/ZiDan/LieNiao.tscn"),
	"BingJu": preload("res://TeXiao/ZiDan/bing_ju.tscn"),
	"JiGuangA": preload("res://TeXiao/ZiDan/ji_guang_a.tscn")
}
# 当前选择的子弹类型
var current_bullet_type: String = "fire"

# 受击特效属性
@export var HurtTeXiao_scenes: Dictionary = {
	"A": preload("res://TeXiao/Hurt/hurt_te_xiao_a.tscn")
}
# 当前选择的受击特效类型
var HurtTeXiao_type: String = "A"

var can_shoot: bool = true
@export var shoot_cooldown: float = 0.3
var is_reloading: bool = false

# 子弹相关标记节点
@onready var hand_position: Marker2D = $Graphics/TouZhiWu


#属性
var ATK : int = 5
#防御力
var DEF : int =0
#技能伤害
var ShangHaiBeiLv =0

#当前出招是什么
var HitZhuangTai: String

#当前互动的是什么
var HuDongName=""
#当前是否有互动正在运行
var HuDong_combo=false
#木门的互动条件
var MenHuDong_TiaoJian=false

#对话相关的
#对话事件开关
var DuiHuaShiJian_K = false
#对话辅助变量
var DuiHua_combo = true

#震动强度
var ZhenDongQiangDu=0
#顿帧时间
var DunZhen=0

#速度
const RUN_SPEED := 70.0
#跳跃
const JUMP_VELOCITY := -400.0

const DengQiangTiao_JUMP_VELOCITY := Vector2(380,-280)

# 角色移动的加速度
const FLOOR_ACCELERATION :=RUN_SPEED/0.1 # 地面
const AIR_ACCELERATION :=RUN_SPEED/0.1	# 空中

#常量 被击退的速度
const KNOCKBACK_AMOUNT := 102.0


#动画的后摇判断，当此变量为true时，代表此动画可以提前结束，否则就是继续播放形成后摇
@export var HouYao_combo := false #后摇

#是否可以连击
@export var can_combo := false #轻攻击
#记录是否在连击变量内按下事件
var is_can_requested :=false # J 轻攻击
var is_can_JiNeng :=false # U 技能攻击
var is_can_MoFa :=false # P 魔法攻击


#当前形态
#PuTong =》 正常形态
#DaoKe =》持刀形态
var XingTaiArray=["Null","PuTong","DaoKe","Null",]
#初始默认是1
var XingTaiSuoYing :=1
var XingTai :String=XingTaiArray[XingTaiSuoYing]


#站在地板上的状态
const GROUND_STATES :=[
		State.IDLE,State.DEATH,State.WALK,State.ATTACK,State.ATTACK2,State.HuoYanJian_1,
		State.HuoYanJian_2,State.HuoYanJian_3,State.HuoYanJianHouYao,
		State.JUMP0,State.HuDong,State.QuanJi_1,State.Pao,State.BianShen,
		State.DaoKe_Attack_1,State.DaoKe_Attack_2,State.DaoKe_Attack_3,
	]
enum DoorState { ZuoYouk = 0, YouZuoK = 1, ZuoYouG = 2, YouZuoG = 3 }

func _ready() -> void:
	sprite_2d_2.visible=false
	#关闭互动碰撞
	set_collision_layer_value(7,false)
	
#按键输入事件
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("HuDong") and interacting_with and !HuDong_combo:
		interacting_with.back().interact()
		print("互动类名:",interacting_with.back().Name)
		#如果互动区域是 MuMen 那么执行 木门的互动条件
		if interacting_with: #有一些切换场景的互动节点比较特殊，它们切换场景后会导致场景重新加载，后面的数据丢失获取不到
			if interacting_with.back().Name=="MuMen":
				HuDongName="MuMen"
				if !MenHuDong_TiaoJian:
					MenHuDong_TiaoJian=true
			#如果对话是npc那么打开对话运行事件
			if interacting_with.back().name =="NpcHuDong":
				DuiHua_combo=true
				DuiHuaShiJian_K=true
		
	
	if event.is_action_pressed("Tiao"):
		xu_li_tiao.start()
		tiao_timer.start()
		
	if event.is_action_released("Tiao"):
		tiao_timer.stop()
		if velocity.y < JUMP_VELOCITY/2:
			velocity.y = JUMP_VELOCITY / 2
	
#	攻击的预输入
	if event.is_action_pressed("Attack")and can_combo:
		is_can_requested=true
		is_can_JiNeng =false
		is_can_MoFa =false
	if event.is_action_pressed("1JiNeng")and can_combo:
		is_can_requested=false
		is_can_JiNeng =true
		is_can_MoFa =false
	if event.is_action_pressed("CeShi")and can_combo:
		is_can_requested=false
		is_can_JiNeng =false
		is_can_MoFa =true
		
#	切换魔法
	if event.is_action_released("QieHuan_Top"):
		switch_bullet_type(-1)
		ji_neng_lun_bo.carousel_container._left()
	if event.is_action_released("QieHuan_Butto"):
		switch_bullet_type(1)
		ji_neng_lun_bo.carousel_container._right()

	#切换形态
	if event.is_action_released("move_F"):
		#switch_bullet_type(-1)
		xin_tai_lun_bo.carousel_container._left2()
		XingTai_bullet_type()
		xin_tai_timer.start()

	if event.is_action_pressed("pause"):
		zan_ting_cai_dan.show_pause(01)

func move(gravity:float,delta:float,RUN_SPEED:float)-> void:
	#拿到玩家所输入的方向
	#这行代码获取玩家的输入方向。Input.get_axis函数用于获取两个输入动作之间的轴值。这里假设move_zuo对应键盘上的a键，move_you对应键盘上的b键。
	#当玩家按下a键时，direction的值为负数（例如-1），表示向左移动。
	#当玩家按下b键时，direction的值为正数（例如1），表示向右移动。
	#如果没有按键输入，direction的值为0.
	var movement := Input.get_axis("move_zuo","move_you")
	#使角色跑动速度逐渐变快(判断角色是在地面转身以及空中转身的加速度)
	var acceleration := FLOOR_ACCELERATION if is_on_floor() else AIR_ACCELERATION
	velocity.x = move_toward(velocity.x, movement * RUN_SPEED, acceleration * delta)
	velocity.y += gravity * delta
	if not is_zero_approx(movement):
		direction = Direction.LEFT if movement<0 else Direction.RIGHT
		#direction=Direction.LEFT if movement<0 else Direction.RIGHT
	move_and_slide()

func stand(gravity:float, delta: float) -> void:
	var acceleration := FLOOR_ACCELERATION if is_on_floor() else AIR_ACCELERATION
	velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
	velocity.y += gravity * delta

	move_and_slide()

#判断是否满足爬墙状态
func can_wall_slide()-> bool:
	#如果最近有碰到墙壁 并且 两个射线都发生碰撞
	return is_on_wall() and hand_checker.is_colliding() and foot_checker.is_colliding()

#移动帧
func tick_physics(state:State,delta:float)-> void:
	animated_sprite_2d.visible = not interacting_with.is_empty()
	match state:
		State.IDLE:
			move(defalut_gravity,delta,RUN_SPEED)
		State.WALK:
			move(defalut_gravity,delta,RUN_SPEED)
		State.FALL:
			move(defalut_gravity,delta,RUN_SPEED+45 if abs(velocity.x) <100 else abs(velocity.x))
		State.Pao:
			move(defalut_gravity,delta,RUN_SPEED+100)
		State.DEATH,State.HURIT,State.JUMP0,State.HuDong,State.BianShen,State.GuoChangIdle:
			stand(defalut_gravity,delta)
		State.QuanJi_1,State.HuoYanJian_1,State.HuoYanJian_2,State.HuoYanJian_3,State.FaShe,State.DaoKe_Attack_1,State.DaoKe_Attack_2:
			stand(defalut_gravity,delta)
		State.JUMP:
			move(0.0 if is_first_tick else defalut_gravity,delta, RUN_SPEED+45 if abs(velocity.x) <100 else abs(velocity.x) )
		State.HuaQiang:
			move(0,delta,RUN_SPEED)
			graphics.scale.x=get_wall_normal().x
		State.HuaQiang_Fall:
			move(defalut_gravity / 5,delta,RUN_SPEED)
			graphics.scale.x=get_wall_normal().x
		State.DengQiangTiao:
			if zhuang_tai_ji.state_time < 0.2:
				stand(0.0 if is_first_tick else defalut_gravity,delta)
				graphics.scale.x=get_wall_normal().x
			else :
				move(defalut_gravity,delta,RUN_SPEED+45)
		State.XuanGua:
			stand(0,delta)
	
	#更新自己的位置在全局 使敌人检测
	QuanJuPlayer.set_player_position(self.global_position)
	is_first_tick=false

#状态机
func get_next_state(state:State) -> int:
	if stats.health <=0:
		return ZhuangTaiJi.KEEP_CURRENT if state == State.DEATH else State.DEATH
	
	if penging_damage:
		return State.HURIT

	#郊狼时间
	#如果玩家碰到了地板且郊狼时间>0
	var can_jump := is_on_floor() or coyote_timer.time_left >0
	var should_tiao := can_jump and tiao_timer.time_left>0
		#跳跃成立否
	if should_tiao:
		return State.JUMP
		
	if DuiHuaShiJian_K and DuiHua_combo:
		return State.GuoChangIdle
		
	#拿到玩家所输入的方向
	var state_direction := Input.get_axis("move_zuo","move_you")
	var is_still = is_zero_approx(state_direction) and is_zero_approx(velocity.x)
	
	if Input.is_action_just_pressed("move_Enter") and xin_tai_timer.time_left>0 and is_on_floor():
		xin_tai_timer.stop()
		#切换形态
		XingTai=XingTaiArray[XingTaiSuoYing]
		return State.IDLE
	
	
	if state in GROUND_STATES and not is_on_floor():
		return State.FALL
	
	match state:
		State.IDLE:
			if Input.is_action_just_pressed("HuDong") and interacting_with:
				if interacting_with[0].name == "Men" :
					return State.HuDong
			if Input.is_action_just_pressed("CeShi"):
				return State.FaShe
			if Input.is_action_just_pressed("Attack"):
				if XingTai=="DaoKe":
					return State.DaoKe_Attack_1
				else:
					return State.QuanJi_1
			if Input.is_action_just_pressed("1JiNeng"):
				return State.HuoYanJian_1
			if Input.is_action_just_pressed("HuDong") and MenHuDong_TiaoJian:
				return State.HuDong
			if not is_still:
					return State.WALK

		State.WALK:
			if Input.is_action_just_pressed("move_shift") and not is_still:
				return State.Pao
			if Input.is_action_just_pressed("HuDong") and interacting_with:
				if interacting_with[0].name == "Men" :
					pao_timer.stop()
					return State.HuDong
			if Input.is_action_just_pressed("Attack"):
				if XingTai=="DaoKe":
					return State.DaoKe_Attack_1
				else:
					return State.QuanJi_1
			if Input.is_action_just_pressed("1JiNeng"):
				return State.HuoYanJian_1
			if Input.is_action_just_pressed("CeShi"):
				return State.FaShe
			if Input.is_action_just_pressed("HuDong") and MenHuDong_TiaoJian:
				return State.HuDong
			if is_still:
				return State.IDLE
				
		State.Pao:
			if Input.is_action_just_released("move_shift"):
				return State.WALK
			if is_still:
				return State.IDLE
			if Input.is_action_just_pressed("Attack"):
				if XingTai=="DaoKe":
					return State.DaoKe_Attack_1
				else:
					return State.QuanJi_1
			if Input.is_action_just_pressed("1JiNeng"):
				return State.HuoYanJian_1
			if Input.is_action_just_pressed("CeShi"):
				return State.FaShe
			if Input.is_action_just_pressed("HuDong") and MenHuDong_TiaoJian:
				return State.HuDong
		
		State.QuanJi_1:
			if not animation_player.is_playing():
				if is_can_JiNeng:
					return State.HuoYanJian_1
				if is_can_requested:
					return State.QuanJi_1
				if is_can_MoFa:
					return State.FaShe
				else:
					return State.IDLE if is_still else State.WALK
				
		State.HuoYanJian_1:
			if not animation_player.is_playing():
				if is_can_JiNeng:
					return State.HuoYanJian_2
				if is_can_requested:
					return State.QuanJi_1
				if is_can_MoFa:
					return State.FaShe
				else:
					return State.IDLE if is_still else State.WALK
			
		
		State.HuoYanJian_2:
			if not animation_player.is_playing():
				if is_can_JiNeng:
					return State.HuoYanJian_3
				if is_can_requested:
					return State.QuanJi_1
				if is_can_MoFa:
					return State.FaShe
				else:
					return State.IDLE if is_still else State.WALK
		
		State.HuoYanJian_3:
			if not animation_player.is_playing():
				if is_can_requested:
					return State.QuanJi_1
				if is_can_MoFa:
					return State.FaShe
				else:
					return State.IDLE if is_still else State.WALK
					
		State.DaoKe_Attack_1:
			if is_can_requested and HouYao_combo:
				return State.DaoKe_Attack_2
			if not animation_player.is_playing():
				return State.IDLE if is_still else State.WALK
					
		State.DaoKe_Attack_2:
			if is_can_requested and HouYao_combo:
				return State.DaoKe_Attack_3
			if not animation_player.is_playing():
				return State.IDLE if is_still else State.WALK
		State.DaoKe_Attack_3:
			if not is_still and HouYao_combo:
				return State.WALK
			if not animation_player.is_playing():
				return State.IDLE if is_still else State.WALK
		State.JUMP:
			if velocity.y>=0:
				return State.FALL
				
		State.JUMP0:
			if not animation_player.is_playing():
				return State.JUMP
				
		State.FALL:
			if is_on_floor():
				return State.IDLE if is_still else State.WALK
			if is_on_wall() and  hand_checker.is_colliding() and not xuan_gua_checker.is_colliding():
				return State.XuanGua
			if not is_still and can_wall_slide():
				return State.HuaQiang

		State.HuaQiang:
			if tiao_timer.time_left>0 and not is_first_tick:
				return State.DengQiangTiao
			if not animation_player.is_playing():
				return State.HuaQiang_Fall
			if not is_on_wall():
				return State.FALL
				
		State.HuaQiang_Fall:
			if tiao_timer.time_left>0:
				return State.DengQiangTiao
			if is_on_floor():
				return State.IDLE
			if not is_on_wall():
				return State.FALL
		
		State.DengQiangTiao:
			if can_wall_slide() and not is_first_tick:
				return State.HuaQiang
			if velocity.y>=0:
				return State.FALL
		
		State.XuanGua:
			if not animation_player.is_playing() and tiao_timer.time_left>0:
					return State.JUMP
			if state_direction == get_wall_normal().x and not is_first_tick:
				graphics.scale.x=get_wall_normal().x
				return State.FALL
					
		
		State.HuDong:
			if not animation_player.is_playing():
				if not is_still:
					return State.WALK
				return State.IDLE

		State.FaShe:
			if not animation_player.is_playing():
				if is_can_JiNeng:
					return State.HuoYanJian_1
				if is_can_requested:
					return State.QuanJi_1
				if is_can_MoFa:
					return State.FaShe
				return State.IDLE
		
		State.HURIT:
			if not animation_player.is_playing():
				return State.IDLE
		
		State.BianShen:
			await get_tree().create_timer(0.2).timeout
			return State.IDLE
		
		State.DEATH:
			print("2221")
			die()
		
		State.GuoChangIdle :
			if not DuiHuaXiTong.main_dialogue:
				DuiHuaShiJian_K=false
				return State.IDLE
		
	return ZhuangTaiJi.KEEP_CURRENT

#动画机
func transition_state(from:State,to:State) -> void:
	if from not in GROUND_STATES and to in GROUND_STATES:
		coyote_timer.stop()
	#print("[%s] %s => %s" % [
		#Engine.get_physics_frames(),
		#State.keys()[from] if from != -1 else "<start>",
		#State.keys()[to],
	#])
	# from 这是系统当前所处的状态，即将要离开的状态
	# to 这是系统将要转换到的状态
		#比如说 if to State.IDLE:
			#A=B
		#如果进入到 State.IDLE状态执行代码，相反，#比如说 if from State.IDLE: 也就是从IDLE状态离开时执行代码
	
	HitZhuangTai=""
	ZhenDongQiangDu=0
	DunZhen=0
	ShangHaiBeiLv=0
	HuDong_combo=false
	animation_player.play("RESET")
	sprite_2d_2.visible=false
	#把互动碰撞关闭
	set_collision_layer_value(7,false)
	
	match to:
		State.IDLE:
			#把互动碰撞打开
			set_collision_layer_value(7,true)
			#velocity.x = 0
			if XingTai=="PuTong" or XingTai=="Null":
				animation_player.play("IDLE")
			if XingTai=="DaoKe":
				animation_player.play("IDLE_Dao")
			
		State.WALK:
			#把互动碰撞打开
			set_collision_layer_value(7,true)
			if XingTai=="PuTong" or XingTai=="Null":
				animation_player.play("WALK")
			if XingTai=="DaoKe":
				animation_player.play("WALK_Dao")
			
		State.Pao:
			#把互动碰撞打开
			set_collision_layer_value(7,true)
			if XingTai=="PuTong" or XingTai=="Null":
				animation_player.play("Pao")
			if XingTai=="DaoKe":
				animation_player.play("Pao_Dao")
			
		State.JUMP:
			if XingTai=="DaoKe":
				sprite_2d_2.visible=true
			animation_player.play("JUMP")
			SoundManager.play_sfx("30Jump03")
			velocity.y = JUMP_VELOCITY
			tiao_timer.stop()
			coyote_timer.stop()
			
		State.DengQiangTiao:
			if XingTai=="DaoKe":
				sprite_2d_2.visible=true
			animation_player.play("JUMP")
			SoundManager.play_sfx("30Jump03")
			velocity = DengQiangTiao_JUMP_VELOCITY
			velocity.x *= get_wall_normal().x
			tiao_timer.stop()
			
		State.JUMP0:
			animation_player.play("JUMP0")
			tiao_timer.stop()
		State.FALL:
			if XingTai=="DaoKe":
				sprite_2d_2.visible=true
			animation_player.play("FALL")
			if from in GROUND_STATES:
				coyote_timer.start()
			#记录下落高度
			fall_from_Y = global_position.y
			
		State.DEATH:
			interacting_with.clear()
			animation_player.play("Die")
			await animation_player.animation_finished
			die()
			
		State.HuDong:
			velocity.x = 0
			HuDong_combo=true
			MenHuDong_TiaoJian=false
			if HuDongName=="MuMen":
				var MenZhuangTai = interacting_with.back().ZhuangTai
				var MenWeiZhi = interacting_with.back().WeiZhi
				#MenZhuangTai=true 相当于关着（因为代码原因本来是开着的意思）
				if MenZhuangTai:
					if MenWeiZhi==1:
						animation_player.play("Ni_Men")
					else:
						animation_player.play("K_Men")
				else:
					if MenWeiZhi==1:
						animation_player.play("K_Men")
					else:
						animation_player.play("Ni_Men")
			
		
		State.QuanJi_1:
			HitZhuangTai="PuGong"
			ZhenDongQiangDu=1
			DunZhen=0.05
			ShangHaiBeiLv=5
			animation_player.play("ATK_QuanJi")
			SoundManager.play_sfx("SfxHit06")
		
		State.HuoYanJian_1:
			ZhenDongQiangDu=2
			DunZhen=0.05
			ShangHaiBeiLv=25
			animation_player.play("ATK_HuoYanDao")
			
		State.HuoYanJian_2:
			ZhenDongQiangDu=1
			DunZhen=0.07
			ShangHaiBeiLv=20
			animation_player.play("ATK_HuoYanDao_2")
			
		State.HuoYanJian_3:
			ZhenDongQiangDu=2
			DunZhen=0.5
			ShangHaiBeiLv=50
			animation_player.play("ATK_HuoYanDao_3")
			
		State.FaShe:
			animation_player.play("MoFa")
		
		State.HURIT:
			animation_player.play("Hurt_Xiao")
			stats.health -= penging_damage.amoubt
			#被击退的逻辑
			#从伤害来源的位置指向自己的位置
			var dir := penging_damage.source.global_position.direction_to(global_position)
			#被击退的速度
			velocity = dir * KNOCKBACK_AMOUNT
			if dir.x >0:
				direction=Direction.LEFT
			else:
				direction=Direction.RIGHT
			penging_damage=null
		
		State.HuaQiang:
			if XingTai=="DaoKe":
				sprite_2d_2.visible=true
			animation_player.play("PaQiang")
			velocity.y = 0
			
		State.HuaQiang_Fall:
			if XingTai=="DaoKe":
				sprite_2d_2.visible=true
			animation_player.play("PaQiang_Fall")
			#velocity.y = 0
		State.XuanGua:
			if XingTai=="DaoKe":
				sprite_2d_2.visible=true
			animation_player.play("XuanGuai")
			velocity.y = 0
			
		State.DaoKe_Attack_1:
			ZhenDongQiangDu=1
			DunZhen=0.08
			ShangHaiBeiLv=33
			animation_player.play("DaoKe_Attack01")
		State.DaoKe_Attack_2:
			ZhenDongQiangDu=1
			DunZhen=0.04
			ShangHaiBeiLv=46
			animation_player.play("DaoKe_Attack02")
		State.DaoKe_Attack_3:
			ZhenDongQiangDu=1.5
			DunZhen=0.08
			ShangHaiBeiLv=80
			animation_player.play("DaoKe_Attack03")
		State.GuoChangIdle:
			#停止输入
			DuiHua_combo=false
			animation_player.play("IDLE")
			get_window().set_input_as_handled()
		
	#if to == State.DengQiangTiao:
		#Engine.time_scale=0.3
	#if from == State.DengQiangTiao:
		#Engine.time_scale=1
	
	is_first_tick=true
	is_can_JiNeng=false
	HouYao_combo=false
	is_can_requested=false
	is_can_MoFa=false
#门的交互

#平滑
func smooth_move_to(target_position: Vector2):
	var tween = create_tween()
	tween.tween_property(self, "position", target_position, 0.1)  # 0.5 秒内平滑移动

# 这个函数是注册交互对象
func register_interactable(v:Interactable) -> void:
	if zhuang_tai_ji.current_state == State.DEATH:
		return
	if zhuang_tai_ji.current_state == State.HuDong:
		return
	if v in interacting_with:
		return
	interacting_with.append(v)
	#print(interacting_with)

# 这个函数是取消注册交互对象
func unregister_interactable(v:Interactable) -> void:
	interacting_with.erase(v)

#获取被命中者的属性
func get_hit_potin(hurtbox)-> int:
	#print(hurtbox)
	# 初始化攻击力减去防御力的结果
	var damage = (ATK + ShangHaiBeiLv) - hurtbox.DEF
	
	return damage

# hitbox的返回信号
func _on_hitbox_hit(hurtbox: Variant,hit_position, hurt_shape_position) -> void:
	#振屏
	Game.shake_camera(ZhenDongQiangDu)
#	顿帧
	Engine.time_scale = 0.01
	await get_tree().create_timer(DunZhen,true,false,true).timeout
	Engine.time_scale = 1

# 发射子弹方法
func shoot_bullet():
 # 使用当前选择的子弹类型
	#如果不匹配就返回
	if not bullet_scenes.has(current_bullet_type):
		return
	
	# 实例化子弹
	var bullet_instance = bullet_scenes[current_bullet_type].instantiate()
	
	# 设置子弹属性
	bullet_instance.position = hand_position.global_position
	bullet_instance.direction = Vector2.RIGHT * graphics.scale.x
	bullet_instance.ATK += ATK  # 使用玩家攻击力
	bullet_instance.scale.x = graphics.scale.x
	bullet_instance.visible=true
	# 进入冷却
	can_shoot = false
	get_parent().add_child(bullet_instance)
	await get_tree().create_timer(shoot_cooldown).timeout
	can_shoot = true

# 切换子弹类型
func switch_bullet_type(direction: int):
	# 1. 获取所有子弹类型的名称列表
	var bullet_types = bullet_scenes.keys()
	# 2. 查找当前子弹类型在列表中的位置
	var current_index = bullet_types.find(current_bullet_type)
	# 3. 计算新位置（核心逻辑）
	#  % => 这是"取余数"运算 保证索引值在有效范围内循环
	#    例如：3种子弹时，(2 + 1) % 3 = 0（从最后回到第一个）
	current_index = (current_index + direction) % bullet_types.size()
	 # 4. 处理负值情况
	if current_index < 0:
		current_index = bullet_types.size() - 1
	# 5. 更新当前子弹类型
	current_bullet_type = bullet_types[current_index]


func _on_hurtbox_hurt(hitbox: Variant, hurtbox: Variant, hit_position: Variant, hurt_shape_position: Variant) -> void:
	#print("攻击一次")
	#print("被击中位置: ", hit_position)
	#新建Damage对象
	penging_damage =Damage.new()
	#获取要扣的伤害
	penging_damage.amoubt=hitbox.owner.get_hit_potin(hurtbox.owner)
	#获取伤害的来源
	penging_damage.source=hitbox.owner
	HurtTeXiao_bullet(hit_position)
	#print("伤害来源",hitbox.owner)

# 发射受击特效方法
func HurtTeXiao_bullet(WeiZhi:Vector2):
 # 使用当前选择的子弹类型
	#如果不匹配就返回
	if not HurtTeXiao_scenes.has(HurtTeXiao_type):
		return
	
	# 实例化子弹
	var bullet_instance = HurtTeXiao_scenes[HurtTeXiao_type].instantiate()
	
	# 设置子弹属性
	bullet_instance.position = WeiZhi
	bullet_instance.scale.x = graphics.scale.x
	bullet_instance.visible=true
	# 进入冷却
	can_shoot = false
	bullet_instance.DongHua("A")
	get_parent().add_child(bullet_instance)
	await get_tree().create_timer(shoot_cooldown).timeout
	can_shoot = true


#切换形态类型
func XingTai_bullet_type():
	XingTaiSuoYing-=1
	if XingTaiSuoYing < 0:
		XingTaiSuoYing=3
		if XingTaiSuoYing ==3:
			await get_tree().create_timer(0.2).timeout # 等待 0.5 秒
			XingTaiSuoYing -= 1

#死亡
func die()->void:
	game_over_screen.show_game_over()

	
