extends HSlider

# 导出变量，可以在编辑器中选择要控制的总线
@export var bus: StringName = "Master"

# 获取总线的索引
@onready var bus_index := AudioServer.get_bus_index(bus)

func _ready() -> void:
	  # 初始化滑块值为当前总线音量
	value = SoundManager.get_volume(bus_index)
	
	# 连接值改变信号，设置音量并保存配置
	value_changed.connect(func (v: float):
		SoundManager.set_volume(bus_index, v)
		Game.save_config()
	)
