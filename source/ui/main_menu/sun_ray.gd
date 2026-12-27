extends TextureRect
class_name SunRay

var disabled := false


func _process(delta: float) -> void:
	if disabled: return
	
	var time := Time.get_ticks_msec() * 0.001
	var size := 0.5
	var sine := sin(size + time)
	var alpha_sime := remap(sine, -1.0, 1.0, 0.6, 1.0)
	modulate.a = alpha_sime
