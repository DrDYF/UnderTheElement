extends CharacterBody2D

@export var move_speed: float = 192.0


func _physics_process(_delta: float) -> void:
	# 输入向量的长度上限为 1，斜向移动不会更快。
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * move_speed
	move_and_slide()
