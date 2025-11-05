extends Node2D
@onready var carousel_container: CarouselContainer = $CarouselContainer
@onready var dao_ji_shi_timer: Timer = $DaoJiShiTimer
var my_tween: Tween  # 类成员变量存储Tween
var One=false #记录否第一次

func _ready() -> void:
	visible=false
	modulate.a = 0.0
	dao_ji_shi_timer.stop()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("QieHuan_Top") or event.is_action_released("QieHuan_Butto"):
		visible=true
		# 只停止当前节点关联的Tween
		if my_tween and my_tween.is_valid():
			my_tween.kill()
		
		modulate.a = 1.0
		dao_ji_shi_timer.start()


#倒计时结束后慢慢淡出消失
func _on_dao_ji_shi_timer_timeout() -> void:
	DanChu()


func DanChu() -> void:
	my_tween = create_tween()  # 创建时存储引用
		# 设置动画：2秒内将modulate.a从当前值渐变到0
	my_tween.tween_property(self, "modulate:a", 0.0, 2.0)
