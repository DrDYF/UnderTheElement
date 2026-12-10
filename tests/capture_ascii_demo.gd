extends SceneTree

const DEMO = preload("res://scenes/ascii_demo/AsciiArtDemo.tscn")
const Sprite = preload("res://scripts/presentation/ascii_sprite.gd")


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		printerr("[CAPTURE] 需要一个输出目录")
		quit(1)
		return
	var directory := ProjectSettings.globalize_path(args[0])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		printerr("[CAPTURE] 无法创建输出目录：", directory)
		quit(1)
		return
	var demo := DEMO.instantiate()
	root.add_child(demo)
	demo.set_physics_process(false)
	var player := demo.get_node("%Player") as Sprite
	var enemy := demo.get_node("%Enemy") as Sprite
	var quantum := demo.get_node("%Quantum") as Sprite
	for sprite in [player, enemy, quantum]:
		sprite.set_process(false)

	var idle := await _save_frame(directory.path_join("ascii-demo-idle.png"), Vector2i(960, 600))
	player.play(&"attack")
	player.set_process(false)
	player.advance(0.26)
	var attack := await _save_frame(directory.path_join("ascii-demo-attack.png"), Vector2i(960, 600))
	var narrow := await _save_frame(directory.path_join("ascii-demo-small.png"), Vector2i(640, 500))
	if idle == null or attack == null or narrow == null or idle.get_data() == attack.get_data():
		printerr("[CAPTURE] 截图缺失或攻击画面与待机相同")
		quit(1)
		return
	quit(0)


func _save_frame(path: String, dimensions: Vector2i) -> Image:
	root.size = dimensions
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty() or image.get_size() != dimensions:
		return null
	if image.save_png(path) != OK:
		return null
	print("[CAPTURE] PASS ", dimensions, " ", path)
	return image
