extends Marker2D


func _process(delta: float) -> void:
	var spin_speed := 0.1
	rotate(spin_speed * delta)
	
	var time := Time.get_ticks_msec() * 0.001
	var phase_offset := 0.5
	var sine := sin(phase_offset + time)
	var alpha_sine := remap(sine, -1.0, 1.0, 0.6, 1.0)
	modulate.a = alpha_sine
	
	var scale_sine := remap(sine, -1.0, 1.0, 0.9, 1.2)
	scale = Vector2.ONE * scale_sine
