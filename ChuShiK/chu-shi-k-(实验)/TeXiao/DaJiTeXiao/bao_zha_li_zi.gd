extends GPUParticles2D

func _ready() -> void:
	# 当粒子播放完毕后自动删除
	self.connect("finished", Callable(self, "_on_finished"))

func _on_finished() -> void:
	queue_free()
