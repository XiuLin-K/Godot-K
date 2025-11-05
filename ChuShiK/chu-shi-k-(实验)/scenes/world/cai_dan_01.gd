extends Control
@onready var camera_2d: Camera2D = $Camera2D
@onready var v: VBoxContainer = $V

@export var bgm: AudioStream
	#
#func _physics_process(delta: float) -> void:
	#camera_2d.position.x+=0.1
@onready var new_game: Button = $V/NewGame
@onready var load_game: Button = $V/LoadGame

func _ready() -> void:
	load_game.disabled = not Game.has_save()
	
	#默认聚焦点
	new_game.grab_focus()
		
	SoundManager.setup_ui_sounds(self)
	if bgm:
		SoundManager.play_bgm(bgm)

#新游戏
func _on_new_game_pressed() -> void:
	Game.new_game()

#继续游戏
func _on_load_game_pressed() -> void:
	Game.load_game()

#退出游戏
func _on_exit_game_pressed() -> void:
	get_tree().quit()
