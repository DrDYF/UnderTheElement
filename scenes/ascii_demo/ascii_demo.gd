extends Control

const Sprite = preload("res://scripts/presentation/ascii_sprite.gd")
const PLAYER_SPEED := 140.0
const ENEMY_SPEED := 93.0
const WALK_AREA := Rect2(140.0, 396.0, 663.0, 65.0)

@onready var player: Sprite = %Player
@onready var enemy: Sprite = %Enemy
@onready var quantum: Sprite = %Quantum
@onready var _player_start: Vector2 = player.position
@onready var _enemy_start: Vector2 = enemy.position


func _ready() -> void:
	player.animation_finished.connect(_on_player_animation_finished)


func _physics_process(delta: float) -> void:
	var player_input := _direction(KEY_A, KEY_D, KEY_W, KEY_S)
	var enemy_input := _direction(KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN)
	if player.current_clip in [&"idle", &"walk"]:
		_move(player, player_input, PLAYER_SPEED * delta)
		player.play(&"walk" if not player_input.is_zero_approx() else &"idle")
	_move(enemy, enemy_input, ENEMY_SPEED * delta)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.is_pressed() or event.is_echo():
		return
	match event.physical_keycode:
		KEY_SPACE:
			if player.current_clip in [&"idle", &"walk"]:
				player.play(&"attack")
		KEY_H:
			if player.current_clip != &"death":
				player.play(&"hit", true)
		KEY_K:
			player.play(&"death")
		KEY_R:
			player.position = _player_start
			enemy.position = _enemy_start
			player.play(&"idle", true)


func _direction(left: Key, right: Key, up: Key, down: Key) -> Vector2:
	return Vector2(
		int(Input.is_physical_key_pressed(right)) - int(Input.is_physical_key_pressed(left)),
		int(Input.is_physical_key_pressed(down)) - int(Input.is_physical_key_pressed(up))
	).normalized()


func _move(sprite: Sprite, direction: Vector2, distance: float) -> void:
	if direction.is_zero_approx():
		return
	var next := sprite.position + direction * distance * Vector2(1.0, 0.48)
	sprite.position = next.clamp(WALK_AREA.position, WALK_AREA.end)


func _on_player_animation_finished(clip_name: StringName) -> void:
	if clip_name != &"death":
		player.play(&"idle")
