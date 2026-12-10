extends Node2D

signal animation_finished(clip_name: StringName)

const Library = preload("res://scripts/presentation/ascii_clip_library.gd")

@export_file("*.txt") var artwork: String
@export var initial_clip: StringName = &"idle"
@export var font: Font
@export_range(6, 48) var font_size: int = 18
@export var line_height: float = 17.0
@export var pivot: Vector2
@export var foreground: Color = Color("#d0cfcb")
@export var background: Color = Color.TRANSPARENT
@export var foreground_by_glyph: Dictionary[String, Color] = {}
@export var background_by_glyph: Dictionary[String, Color] = {}
@export_range(0.0, 4.0) var playback_speed: float = 1.0

var current_clip: StringName
var frame_index: int
var playing: bool
var _clips: Dictionary[StringName, Library.Clip] = {}
var _clip: Library.Clip
var _phase: float


func _ready() -> void:
	_clips = Library.read(artwork)
	set_process(false)
	if not _clips.is_empty() and not play(initial_clip):
		push_error("ASCII 资源缺少初始动画 %s：%s" % [initial_clip, artwork])


func has_clip(clip_name: StringName) -> bool:
	return _clips.has(clip_name)


func frame_count(clip_name: StringName) -> int:
	return _clips[clip_name].frames.size() if has_clip(clip_name) else 0


func play(clip_name: StringName, restart: bool = false) -> bool:
	if not has_clip(clip_name):
		return false
	if _clip != null and current_clip == clip_name and not restart:
		return true
	_clip = _clips[clip_name]
	current_clip = clip_name
	_phase = 0.0
	frame_index = 0
	playing = _clip.frames.size() > 1 or not _clip.loops
	set_process(playing)
	queue_redraw()
	return true


func _process(delta: float) -> void:
	advance(delta)


func advance(seconds: float) -> void:
	if not playing or seconds <= 0.0 or playback_speed <= 0.0:
		return
	var count := _clip.frames.size()
	var elapsed := _phase + seconds * _clip.fps * playback_speed
	var finished := not _clip.loops and elapsed >= count
	if _clip.loops:
		_phase = fposmod(elapsed, float(count))
	else:
		_phase = float(count - 1) if finished else elapsed
	var next := floori(_phase)
	if next != frame_index:
		frame_index = next
		queue_redraw()
	if finished:
		playing = false
		set_process(false)
		animation_finished.emit(current_clip)


func _draw() -> void:
	if _clip == null or font == null:
		return
	var cell_width := font.get_char_size(77, font_size).x
	var baseline := (line_height + font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	var rows: PackedStringArray = _clip.frames[frame_index]
	for y in rows.size():
		var row := rows[y]
		for x in row.length():
			var glyph: String = row[x]
			if glyph == " ":
				continue
			var corner := Vector2(x * cell_width, y * line_height) - pivot
			var paper: Color = background_by_glyph.get(glyph, background)
			if paper.a > 0.0:
				draw_rect(Rect2(corner, Vector2(cell_width, line_height)), paper)
			var ink: Color = foreground_by_glyph.get(glyph, foreground)
			if ink.a > 0.0:
				draw_char(font, corner + Vector2(0.0, baseline), glyph, font_size, ink)
