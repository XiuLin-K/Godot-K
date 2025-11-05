extends Node

#索引要和音频排序顺序一样
enum Bus{Master, SFX, BGM}

@onready var sfx: Node = $SFX
@onready var bgm_player: AudioStreamPlayer = $BgmPlayer


#播放音效函数
func play_sfx(name:String)-> void:
	# 从SFX容器中获取指定名称的音频播放器
	var player := sfx.get_node(name) as AudioStreamPlayer
	if not player:
		owner
		return
	player.play()

#播放背景音乐
func play_bgm(stream: AudioStream)-> void:
	#判断当前音乐是不是我们需要播放的音频流，并且它正在播放，则跳出
	if bgm_player.stream == stream and bgm_player.playing:
		return
	#否则播放正确的音乐
	bgm_player.stream = stream
	bgm_player.play()
	
#ui按钮音效
func setup_ui_sounds(node: Node) -> void:
	#尝试类型转换
	var button := node as Button
	#如果说里面有数据就是转换成了，也就是数据是button类型
	if button:
		 # 为按钮的按下和获取焦点事件连接音效
		button.pressed.connect(play_sfx.bind("Click10"))
		button.focus_entered.connect(play_sfx.bind("Click01"))
		#如果鼠标碰到V里的数据则改变焦点
		button.mouse_entered.connect(button.grab_focus)
	
	#设置音频的音效  Slider = 滑块的抽象基类。
	var slider := node as Slider
	if slider:
		 # 为按钮的按下和获取焦点事件连接音效
		slider.value_changed.connect(play_sfx.bind("Click10").unbind(1))
		slider.focus_entered.connect(play_sfx.bind("Click01"))
		#如果鼠标碰到V里的数据则改变焦点
		slider.mouse_entered.connect(slider.grab_focus)

	 # 递归处理所有子节点
	for child in node.get_children():
		setup_ui_sounds(child)


func get_volume(bus_index: int ) ->float:
	#拿到以分贝为单位的音量  get_bus_volume_db()->返回索引为 bus_idx 的总线的音量，单位为 dB
	var db := AudioServer.get_bus_volume_db(bus_index)
	# 将分贝转换为线性值返回
	return db_to_linear(db)
	
func set_volume(bus_index:int,v:float) -> void:
	# 将线性值转换为分贝
	var db := linear_to_db(v)
	#将索引为 bus_idx 的总线的音量设为 db，单位为分贝。 # 设置总线音量
	AudioServer.set_bus_volume_db(bus_index,db)
