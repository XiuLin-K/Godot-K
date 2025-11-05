class_name ZhuangTaiJi
extends Node

#状态机

const KEEP_CURRENT := -1

#当前状态
var current_state : int =-1:
	set(v):
		#保存信息，从current_state当前状态转换为v 新状态
		owner.transition_state(current_state,v)
		current_state=v
		#切换状态的时候切换为0
		state_time=0

#用来记录玩家在当前状态下经历了多长时间
var state_time: float

func _ready() -> void:
	#等待父节点的ready信号,不然第一次父节点没有transition_state这个属性 就会报错
	await owner.ready
	current_state=0


func _physics_process(delta: float) -> void:
	while true:
		#获取当前状态并保存在新建的get_next_state中
		var next := owner.get_next_state(current_state) as int
		if next == KEEP_CURRENT:
			break
		current_state=next
		
	owner.tick_physics(current_state,delta)
	state_time +=delta
