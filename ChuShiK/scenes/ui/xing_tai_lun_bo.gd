extends "res://scenes/ui/ji_neng_lun_bo.gd"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("move_F"):
		visible=true
		# 只停止当前节点关联的Tween
		if my_tween and my_tween.is_valid():
			my_tween.kill()
		
		modulate.a = 1.0
		dao_ji_shi_timer.start()
	if event.is_action_released("move_Enter"):
		my_tween = create_tween()  # 创建时存储引用
		# 设置动画：0.5秒内将modulate.a从当前值渐变到0
		my_tween.tween_property(self, "modulate:a", 0.0, 0.5)
