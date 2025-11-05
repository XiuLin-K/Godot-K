class_name Hitbox
extends Area2D

signal hit(hurtbox, hit_position, hurt_shape_position)

#实例化对象的脚本时调用
func _init() -> void:
	#把检测到进入信号绑定到_on_area_entered函数上
	area_entered.connect(_on_area_entered)


func _on_area_entered(hurtbox: Hurtbox) -> void:
	# 获取两个碰撞形状的交点
	var hit_position = _get_collision_position(self, hurtbox)
	var hurt_shape_position = _get_hurtbox_collision_position(hurtbox, hit_position)
	
	#发射hit信号，传出检测到的hurtbox
	hit.emit(hurtbox.owner, hit_position, hurt_shape_position)
	#把被检测到的hurtbox的hurt信号发射,传出hurtbox自己的信息
	hurtbox.hurt.emit(self, hurtbox, hit_position, hurt_shape_position)
	
# 更精确的碰撞点计算（取两个碰撞框的交点或中点）
func _get_collision_position(hitbox: Hitbox, hurtbox: Hurtbox) -> Vector2:
	var hit_shapes = hitbox.get_children().filter(func(c): return c is CollisionShape2D and c.visible)
	var hurt_shapes = hurtbox.get_children().filter(func(c): return c is CollisionShape2D and c.visible)
	
	if hit_shapes.is_empty() or hurt_shapes.is_empty():
		return hurtbox.global_position
	
	# 简单实现：取两个碰撞框的中点
	var hit_center = hit_shapes[0].global_position
	var hurt_center = hurt_shapes[0].global_position
	return (hit_center + hurt_center) * 0.5

# 获取hurtbox中被击中的形状位置
func _get_hurtbox_collision_position(hurtbox: Hurtbox, hit_position: Vector2) -> Vector2:
	var closest_shape = null
	var closest_distance = INF
	
	for child in hurtbox.get_children():
		if child is CollisionShape2D and child.visible:
			var distance = child.global_position.distance_to(hit_position)
			if distance < closest_distance:
				closest_distance = distance
				closest_shape = child
	
	return closest_shape.global_position if closest_shape else hurtbox.global_position
