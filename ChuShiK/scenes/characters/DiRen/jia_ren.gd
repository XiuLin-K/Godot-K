extends Enemy

enum State{
	IDLE,
	ShouJi,
	Die,
}

#常量 被击退的速度
const KNOCKBACK_AMOUNT := 0

#待处理的伤害
var pending_damage: Damage

@onready var shang_hai_wei_zhi_top: Marker2D = $ShangHaiWeiZhi_Top


# 受击特效属性
@export var HurtTeXiao_scenes: Dictionary = {
	"A": preload("res://TeXiao/Hurt/hurt_te_xiao_a.tscn")
}
# 当前选择的受击特效类型
var HurtTeXiao_type: String

#特效冷却
var can_shoot: bool = true
@export var shoot_cooldown: float = 0.3
var is_reloading: bool = false

#物理
func tick_physics(state:State,delta:float)-> void:
	match state:
		State.IDLE,State.ShouJi,State.Die:
			move(0.0,delta)

func get_next_state(state: State) -> int:
	#死亡
	if stats.health <=0:
		return ZhuangTaiJi.KEEP_CURRENT if state == State.Die else State.Die
	
	#if self.global_position < QuanJuPlayer.get_player_position():
		#graphics.scale.x=-1
	#else:
		#graphics.scale.x=1
	#如果有任何待处理的伤害 进入受伤逻辑里处理
	if pending_damage:
		return State.ShouJi
	
	match state:
		State.ShouJi:
			if not animation_player.is_playing():
				return State.IDLE
		
	return ZhuangTaiJi.KEEP_CURRENT

func transition_state(from:State, to :State) -> void:
	#print("[%s] %s => %s" % [
		#Engine.get_physics_frames(),
		#State.keys()[from] if from != -1 else "<START>",
		#State.keys()[to],
	#])
	match to:
		State.IDLE:
			animation_player.play("idle")
			
		State.ShouJi:
			#print("播放")
			shang_hai_wei_zhi_top.popup(pending_damage.amoubt)
			animation_player.play("Hited")
			stats.health -= pending_damage.amoubt
			pending_damage=null
			
		State.Die:
			queue_free()

#获取命中点 / 用来获取这个角色的攻击力等属性
func get_hit_potin(hurtbox)-> int:
	#print(hurtbox)
	# 初始化攻击力减去防御力的结果
	var damage = ATK - hurtbox.DEF
	
	return damage


func _on_hurtbox_hurt(hitbox: Variant, hurtbox: Variant, hit_position: Variant, hurt_shape_position: Variant) -> void:
	#判断攻击的方式
	if hitbox.owner.HitZhuangTai:
		if hitbox.owner.HitZhuangTai=="PuGong":
			HurtTeXiao_type="A"
	pending_damage =Damage.new()
	#获取要扣的伤害
	pending_damage.amoubt=hitbox.owner.get_hit_potin(hurtbox.owner)
	#获取伤害的来源
	pending_damage.source=hitbox.owner
	#HurtTeXiao_bullet(hit_position)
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
	if HurtTeXiao_type:
		bullet_instance.DongHua(HurtTeXiao_type)
	HurtTeXiao_type=""
	get_parent().add_child(bullet_instance)
	await get_tree().create_timer(shoot_cooldown).timeout
	can_shoot = true
