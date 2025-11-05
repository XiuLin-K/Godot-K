@tool
# 表示这个脚本可以在编辑器模式下运行，用于可视化编辑效果
extends Node2D
# 继承自Node2D基类
class_name CarouselContainer
# 定义这个类的名称，可以在其他脚本中通过这个名称创建实例

# 以下是导出的变量，可以在编辑器的Inspector面板中调整
@onready var ji_neng_lun_bo_tu: Node2D = $".."

@export var spacing: float = 20.0
# 子项之间的间距（当不启用环绕模式时）

@export var wraparound_enabled: bool = false
# 是否启用环绕模式（圆形布局）
@export var wraparound_radius: float = 300.0
# 环绕模式的半径
@export var wraparound_height: float = 50.0
# 环绕模式的高度偏移

@export_range(0.0, 1.0) var opacity_strength: float = 0.35
# 非选中项的透明度强度（0-1范围）
@export_range(0.0, 1.0) var scale_strength: float = 0.25
# 非选中项的缩放强度（0-1范围）
@export_range(0.01, 0.99, 0.01) var scale_min: float = 0.1
# 最小缩放比例（0.01-0.99范围，步长0.01）

@export var smoothing_speed: float = 6.5
# 动画平滑过渡的速度
@export var selected_index: int = 0
# 当前选中的子项索引
@export var follow_button_focus: bool = false
# 是否跟随按钮焦点变化

@export var position_offset_node: Control = null
# 包含所有子项的父节点（Control类型）

# 主处理函数，每帧调用
func _process(delta: float) -> void:
	# 如果没有设置父节点或父节点没有子项，直接返回
	if !position_offset_node or position_offset_node.get_child_count() == 0:
		return

	# 确保选中的索引在有效范围内
	selected_index = clamp(selected_index, 0, position_offset_node.get_child_count()-1)

	# 遍历所有子项
	for i in position_offset_node.get_children():
		# 如果启用了环绕模式
		if wraparound_enabled:
			# 计算最大索引范围
			var max_index_range = max(1,(position_offset_node.get_child_count() - 1)/ 2.0)
			# 计算角度（基于与选中项的索引差）
			var angle = clamp((i.get_index() - selected_index) / max_index_range, -1.0,1.0)* PI
			# 计算x坐标（使用sin函数）
			var x = sin(angle) * wraparound_radius
			# 计算y坐标（使用cos函数）
			var y = cos(angle) * wraparound_height
			# 计算目标位置
			var target_pos = Vector2(x,y-wraparound_height) - i.size/2.0
			# 平滑过渡到目标位置
			i.position = lerp(i.position,target_pos,smoothing_speed * delta)
		else:
			# 线性布局模式
			var position_x = 0
			# 如果不是第一个子项，计算x位置（前一个子项的x位置+宽度+间距）
			if i.get_index() >0:
				position_x = position_offset_node.get_child(i.get_index()-1).position.x + position_offset_node.get_child(i.get_index()-1).size.x + spacing
			# 设置位置（y位置为子项高度的一半，使其垂直居中）
			i.position = Vector2(position_x,-i.size.y /2.0)

		# 设置旋转和缩放的中心点为子项中心
		i.pivot_offset = i.size/2.0
		
		# 计算目标缩放比例（离选中项越远，缩放越小）
		var target_scale = 1.0 - (scale_strength * abs(i.get_index()-selected_index))
		target_scale=clamp(target_scale,scale_min,1.0)
		# 平滑过渡到目标缩放
		i.scale = lerp(i.scale,Vector2.ONE * target_scale, smoothing_speed*delta)
		
		# 计算目标透明度（离选中项越远，透明度越低）
		var target_opacity = 1.0 - (opacity_strength * abs(i.get_index()-selected_index))
		target_opacity = clamp(target_opacity,0.0,1.0)
		# 平滑过渡到目标透明度
		i.modulate.a = lerp(i.modulate.a,target_opacity,smoothing_speed*delta)
		
		# 设置z-index（选中项在最上层，其他项根据距离选中项的远近设置层级）
		if i.get_index() == selected_index:
			i.z_index = 1
			# 注释掉的代码可能是用于控制鼠标交互和焦点模式的
			#i.mouse_filter = Control.MOUSE_FILTER_STOP
			#i.focus_mode = Control.FOCUS_ALL
		else:
			i.z_index = -abs(i.get_index()-selected_index)
			#i.mouse_filter = Control.MOUSE_FILTER_IGNORE
			#i.focus_mode = Control.FOCUS_NONE

		# 如果启用了跟随焦点，并且当前子项获得了焦点，更新选中索引
		if follow_button_focus and i.has_focus():
			selected_index = i.get_index()

	# 调整父节点的位置，使选中项居中
	if wraparound_enabled:
		# 环绕模式下，父节点x位置保持为0
		position_offset_node.position.x = lerp(position_offset_node.position.x,0.0,smoothing_speed*delta)
	else:
		# 线性模式下，计算父节点x位置偏移，使选中项居中
		position_offset_node.position.x = lerp(position_offset_node.position.x,-(position_offset_node.get_child(selected_index).position.x + position_offset_node.get_child(selected_index).size.x/2.0),smoothing_speed*delta)

# 向左移动选择（减少索引）
func _left():
	selected_index -= 1
	# 无限循环处理：如果小于0，跳到最后一个索引
	if selected_index < 0:
		selected_index = position_offset_node.get_child_count() - 1
		
# 向右移动选择（增加索引）
func _right():
	selected_index += 1
	# 无限循环处理：如果超过最大索引，跳到第一个索引
	if selected_index > position_offset_node.get_child_count() - 1:
		selected_index = 0


# 向左移动选择（减少索引）
func _left2():
		selected_index -= 1
		# 无限循环处理：如果小于0，跳到最后一个索引
		if selected_index < 0:
			selected_index = position_offset_node.get_child_count() - 1
		if selected_index ==3:
			await get_tree().create_timer(0.2).timeout # 等待 0.5 秒
			selected_index -= 1
#func _left():
	#selected_index -=1
	## 防止索引越界
	#if selected_index <0:
		#selected_index += 1
		#
## 向右移动选择（增加索引）
#func _right():
	#selected_index +=1
	## 防止索引越界
	#if selected_index > position_offset_node.get_child_count()-1:
		#selected_index -=1
