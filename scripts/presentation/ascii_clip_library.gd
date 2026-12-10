extends RefCounted


class Clip:
	var fps: float
	var loops: bool
	var frames: Array[PackedStringArray] = []

	func _init(rate: float, loop: bool) -> void:
		fps = rate
		loops = loop


static func read(path: String) -> Dictionary[StringName, Clip]:
	var clips: Dictionary[StringName, Clip] = {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("无法读取 ASCII 动画：%s（%s）" % [path, FileAccess.get_open_error()])
		return clips

	var clip: Clip
	var frame := PackedStringArray()
	var in_frame := false
	var line_number := 0
	while file.get_position() < file.get_length():
		var line := file.get_line()
		line_number += 1
		# 洞壁纹理也可能以冒号开头，只有完整的帧标记和动画头才有语义。
		if line == "::frame" or line.begins_with("::clip "):
			if in_frame:
				if frame.is_empty():
					return _invalid(path, line_number, "空帧")
				clip.frames.append(frame)
				frame = PackedStringArray()
			in_frame = false
			if line == "::frame" and clip != null:
				in_frame = true
			elif line.begins_with("::clip "):
				if clip != null and clip.frames.is_empty():
					return _invalid(path, line_number, "上一段动画没有帧")
				var fields := line.split(" ", false)
				if fields.size() != 4 or not fields[2].is_valid_float() \
						or fields[3] not in ["loop", "once"]:
					return _invalid(path, line_number, "动画头应为 ::clip 名称 帧率 loop|once")
				var rate := fields[2].to_float()
				var key := StringName(fields[1])
				if not is_finite(rate) or rate <= 0.0 or clips.has(key):
					return _invalid(path, line_number, "帧率无效或动画重名")
				clip = Clip.new(rate, fields[3] == "loop")
				clips[key] = clip
			else:
				return _invalid(path, line_number, "无法识别的动画指令")
		elif in_frame:
			# 前导空格与空行是有效像素位置，不能对图稿执行 strip_edges。
			for column in line.length():
				var code := line.unicode_at(column)
				if code < 32 or code > 126:
					return _invalid(path, line_number, "图稿仅接受可打印 ASCII，缩进用空格")
			frame.append(line)
		elif not line.is_empty():
			return _invalid(path, line_number, "图稿必须位于 ::frame 之后")

	if in_frame and not frame.is_empty():
		clip.frames.append(frame)
	if clip == null or clip.frames.is_empty() or (in_frame and frame.is_empty()):
		return _invalid(path, line_number, "缺少动画或帧")
	return clips


static func _invalid(path: String, line: int, reason: String) -> Dictionary[StringName, Clip]:
	push_error("%s:%d：%s" % [path, line, reason])
	return {}
