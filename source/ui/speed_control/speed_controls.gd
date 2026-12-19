extends HBoxContainer

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("speed_pause"):
		if %Pause.button_pressed:
			%Speed1.press()
		else:
			%Pause.press()
