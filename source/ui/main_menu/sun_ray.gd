extends TextureRect
class_name SunRay

var disabled := false

func _process(_delta: float) -> void:
	if disabled: return
	var time := Time.get_ticks_msec() * 0.001
	var phase_offset := 0.5
	var sine := sin(phase_offset + time)
	var alpha_sine := remap(sine, -1.0, 1.0, 0.6, 1.0)
	modulate.a = alpha_sine
