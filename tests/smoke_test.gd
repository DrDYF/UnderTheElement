extends Node

const DEMO = preload("res://scenes/ascii_demo/AsciiArtDemo.tscn")
const LIBRARY = preload("res://scripts/presentation/ascii_clip_library.gd")
const Sprite = preload("res://scripts/presentation/ascii_sprite.gd")

var _failures := PackedStringArray()


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var demo := DEMO.instantiate()
	add_child(demo)
	_check(ProjectSettings.get_setting("application/run/main_scene") == DEMO.resource_path, "启动场景未切换")
	var player := demo.get_node("%Player") as Sprite
	var enemy := demo.get_node("%Enemy") as Sprite
	var quantum := demo.get_node("%Quantum") as Sprite
	var player_clips := LIBRARY.read(player.artwork)
	for clip_name: StringName in [&"idle", &"walk", &"attack", &"hit", &"death"]:
		_check(player.frame_count(clip_name) >= 2, "玩家动画缺帧：%s" % clip_name)
		if player.frame_count(clip_name) >= 2:
			var frames := player_clips[clip_name].frames
			_check(frames[0] != frames[1], "玩家图稿没有换帧：%s" % clip_name)
	for sprite in [enemy, quantum]:
		var clips := LIBRARY.read(sprite.artwork)
		_check(sprite.frame_count(&"idle") >= 2, "独立待机缺帧：%s" % sprite.name)
		if sprite.frame_count(&"idle") >= 2:
			_check(clips[&"idle"].frames[0] != clips[&"idle"].frames[1], "待机帧重复：%s" % sprite.name)
	for layer in ["Cavern", "Gate", "Ledge"]:
		var sprite := demo.get_node("Stage/" + layer) as Sprite
		_check(sprite.frame_count(&"idle") == 1, "环境图层未加载：%s" % layer)

	var player_start: Vector2 = player.position
	var enemy_start: Vector2 = enemy.position
	_set_key(KEY_D, true)
	await _physics_frames(16)
	_set_key(KEY_D, false)
	_check(player.position.x > player_start.x + 20 and player.current_clip == &"walk", "玩家移动或行走动画未触发")
	_check(enemy.position == enemy_start, "玩家输入移动了敌人")

	var player_stop: Vector2 = player.position
	_set_key(KEY_LEFT, true)
	await _physics_frames(16)
	_set_key(KEY_LEFT, false)
	_check(enemy.position.x < enemy_start.x - 16 and enemy.current_clip == &"idle", "敌人未独立移动或未保持待机动画")
	_check(player.position == player_stop and player.current_clip == &"idle", "敌人输入移动了玩家")

	_key_tap(KEY_SPACE)
	_check(player.current_clip == &"attack", "攻击键未切换动画")
	await _physics_frames(46)
	_check(player.current_clip == &"idle", "攻击结束未返回待机")
	_key_tap(KEY_H)
	_check(player.current_clip == &"hit", "受击键未切换动画")
	_key_tap(KEY_K)
	_check(player.current_clip == &"death", "死亡键未切换动画")
	await _physics_frames(42)
	_check(player.current_clip == &"death" and player.frame_index == 2 and not player.playing, "死亡未停在末帧")
	_key_tap(KEY_R)
	_check(player.current_clip == &"idle" and player.position == player_start and enemy.position == enemy_start, "重置无效")

	enemy.play(&"idle", true)
	enemy.set_process(false)
	enemy.playback_speed = 0.0
	enemy.advance(3.0)
	_check(enemy.frame_index == 0, "播放速度为 0 时未暂停")
	enemy.playback_speed = 2.0
	enemy.advance(0.2)
	_check(enemy.frame_index == 1, "独立播放倍速未生效")

	if _failures.is_empty():
		print("[SMOKE] PASS Demo 入口、独立移动、五种玩家动画、敌人和环境逐帧动画、播放速度")
		get_tree().quit(0)
	else:
		for failure in _failures:
			printerr("[SMOKE] FAIL " + failure)
		get_tree().quit(1)


func _check(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)


func _set_key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _key_tap(key: Key) -> void:
	_set_key(key, true)
	_set_key(key, false)


func _physics_frames(count: int) -> void:
	for frame in count:
		await get_tree().physics_frame
