class_name Stats
extends Node



#血量变动信号
signal health_BianDong

#导出变量顺序在正常变量之后
@export var max_health : float = 3.0

#内置计时器
var state_time: float

@onready var health: float = max_health :
	set(v):
		v= clampi(v, 0, max_health)
		if health == v:
			return 
		health = v
		health_BianDong.emit()

#保存数据
func to_dict() ->Dictionary:
	return{
		max_health=max_health,
		health=health,
	}

#读取数据
func from_dict(dict: Dictionary) -> void:
	max_health=dict.max_health
	health=dict.health
