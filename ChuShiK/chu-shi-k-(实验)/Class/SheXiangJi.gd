extends Camera2D
#
##摄像机平滑
#func _process(delta: float) -> void:
	#position = position.lerp($"../K".position,delta * 5).round()
	##position = position.round()

#摄像头的震动

#震动慢慢的平静
@export var recovery_speed := 16.0

#震动强度
var strength := 0.0 

func _ready() -> void:
	#连接camera_should_shake，连接到一个匿名函数上
	Game.camera_should_shake.connect(func (amount:float):
		strength += amount
	)

func _physics_process(delta: float) -> void:
#	根据震动强度变量来决定幅度的大小
	offset = Vector2(
		randf_range(-strength,+strength,),
		randf_range(-strength,+strength,)
	)
#	使震动幅度慢慢变小
	strength = move_toward(strength,0,recovery_speed * delta)
