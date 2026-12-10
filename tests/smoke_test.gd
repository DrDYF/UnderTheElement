extends Node
## 冒烟测试：检查主场景、键盘移动及墙体阻挡。
## 退出码 0 = 通过，1 = 失败；输出统一以 [SMOKE] 开头，便于日志检索。

const MAIN_SCENE_PATH: String = "res://scenes/main/Main.tscn"


func _ready() -> void:
	var failures: PackedStringArray = PackedStringArray()
	if not ResourceLoader.exists(MAIN_SCENE_PATH):
		failures.append("主场景不存在：" + MAIN_SCENE_PATH)
		_finish(failures, 0)
		return

	var packed: PackedScene = load(MAIN_SCENE_PATH) as PackedScene
	if packed == null:
		failures.append("主场景无法作为 PackedScene 加载：" + MAIN_SCENE_PATH)
		_finish(failures, 0)
		return

	var root: Node = packed.instantiate()
	if root == null:
		failures.append("主场景实例化失败")
		_finish(failures, 0)
		return

	add_child(root)
	if root.get_child_count() == 0:
		failures.append("主场景根节点 %s 没有子节点" % root.name)

	var node_count: int = _count_nodes(root)
	if node_count <= 1:
		failures.append("节点树非空断言失败：节点数=%d" % node_count)

	await _check_room_movement(root, failures)
	_finish(failures, node_count)


func _check_room_movement(root: Node, failures: PackedStringArray) -> void:
	var player := root.get_node_or_null("%Player") as CharacterBody2D
	if player == null:
		failures.append("主场景缺少玩家物理体")
		return

	var spawn := player.position
	# 发送物理按键而非直接激活动作，输入绑定有误时测试也能捕获。
	_set_key(KEY_D, true)
	await _physics_frames(60)
	_set_key(KEY_D, false)
	if player.position.x <= spawn.x + 40.0 or not is_equal_approx(player.position.y, spawn.y):
		failures.append("按 D 未能稳定向右移动：%s" % player.position)
	elif absf(player.position.x - 242.0) > 1.0 or player.get_slide_collision_count() == 0:
		failures.append("内墙未在预期边界阻挡玩家：%s" % player.position)

	_set_key(KEY_LEFT, true)
	await _physics_frames(85)
	_set_key(KEY_LEFT, false)
	if absf(player.position.x - 38.0) > 1.0 or player.get_slide_collision_count() == 0:
		failures.append("按左方向键未到达外墙，或外墙未阻挡玩家：%s" % player.position)


func _set_key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func _physics_frames(count: int) -> void:
	for frame in range(count):
		await get_tree().physics_frame


func _count_nodes(node: Node) -> int:
	var total: int = 1
	for child in node.get_children():
		total += _count_nodes(child)
	return total


func _finish(failures: PackedStringArray, node_count: int) -> void:
	if failures.is_empty():
		print("[SMOKE] PASS 主场景节点数=%d" % node_count)
		print("[SMOKE] PASS 键盘移动、内墙和外墙阻挡")
		get_tree().quit(0)
		return
	for message in failures:
		printerr("[SMOKE] FAIL " + message)
	get_tree().quit(1)
