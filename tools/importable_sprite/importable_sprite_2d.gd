@tool
extends AnimatedSprite2D
class_name ImportableSprite2D

@export_tool_button("Import frames") var import_frames_callable: Callable = _handle_tool_button_pressed
@export_dir() var frames_folder: String
	

func _handle_tool_button_pressed() -> void:
	generate_animations_sprite_3d(frames_folder)


func generate_animations_sprite_3d(frame_folder: String) -> void:
	var imported_animations: Array[ImportedAnimation] = _load_imported_animations_from_file(frame_folder)
	
	if sprite_frames == null: 
		sprite_frames = SpriteFrames.new()
	else:
		sprite_frames.clear_all()
	
	for imported_anim in imported_animations:
			
		if sprite_frames.has_animation(imported_anim.animation_name):
			sprite_frames.clear(imported_anim.animation_name)
		else:
			sprite_frames.add_animation(imported_anim.animation_name)
			
		sprite_frames.set_animation_speed(imported_anim.animation_name, imported_anim.fps)
		sprite_frames.set_animation_loop(imported_anim.animation_name, imported_anim.looping)
		for imported_frame in imported_anim.frames:
			var current_frame_number := int(imported_frame.resource_name.split("_")[-1].get_basename())
			var next_frame_number: int
			var next_frame_index: int = imported_anim.frames.find(imported_frame) + 1
			var frames := imported_anim.frames
			if next_frame_index == imported_anim.frames.size():
				var previous_frame_index: int = imported_anim.frames.find(imported_frame) - 1
				if previous_frame_index == -1: 
					next_frame_number = current_frame_number + 1
					sprite_frames.add_frame(imported_anim.animation_name, imported_frame.texture, next_frame_number - current_frame_number)
				else:
					#var previous_frame_number: int = int(frames[previous_frame_index].resource_name.split("_")[-1].get_basename())
					sprite_frames.add_frame(imported_anim.animation_name, imported_frame.texture, imported_anim.frame_end - current_frame_number)
			else:
				next_frame_number = int(frames[next_frame_index].resource_name.split("_")[-1].get_basename())
				sprite_frames.add_frame(imported_anim.animation_name, imported_frame.texture, next_frame_number - current_frame_number)
		ResourceSaver.save(sprite_frames)


func _load_imported_animations_from_file(frame_folder: String) -> Array[ImportedAnimation]:
	var folder := DirAccess.open(frame_folder)

	var animation_directories := folder.get_directories()
	var animations: Array[ImportedAnimation] = []
	
	for directory in animation_directories:
		var animation_name: String = directory
		var frames_files := DirAccess.open(frame_folder + "/" + directory).get_files()
		var frames: Array[AnimationFrame] = []
		for frame_name in frames_files:
			if not frame_name.ends_with(".png"): continue
			var texture: Texture2D = ResourceLoader.load(frame_folder + "/" + directory + "/" + frame_name)
			var anim_frame: AnimationFrame = AnimationFrame.new(frame_name, texture)
			frames.append(anim_frame)
		
		# Default metadata that can be overwritten
		var metadata := {
			"fps" : 30,
			"frame_start" : 1,
			"frame_end" : 1,
			"looping" : true
		}
		var json_file := FileAccess.open(frame_folder + "/" + directory + "/metadata.json", FileAccess.READ)
		if json_file:
			var json_string: String = json_file.get_as_text()
			metadata = JSON.parse_string(json_string)
		
		animations.append(ImportedAnimation.new(
			animation_name, 
			frames, metadata["fps"], 
			metadata["frame_start"], 
			metadata["frame_end"], 
			metadata["looping"]
		))
	return animations


class AnimationFrame:
	var resource_name: String
	var texture: Texture2D
	
	func _init(_name: String, _frame: Texture2D) -> void:
		resource_name = _name
		texture = _frame


class ImportedAnimation:
	var animation_name: String
	var frames: Array[AnimationFrame]
	var fps: int
	var frame_start: int
	var frame_end: int
	var looping: bool
	
	func _init(
				_animation_name: String, 
				_frames: Array[AnimationFrame], 
				_fps: int, 
				_frame_start: int,
				_frame_end: int,
				_looping: bool
			) -> void:
		
		animation_name = _animation_name
		frames = _frames
		fps = _fps
		frame_start = _frame_start
		frame_end = _frame_end
		looping = _looping
