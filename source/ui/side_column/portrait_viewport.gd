extends Camera2D

var target: Node2D

func _ready() -> void:
	get_viewport().world_2d = get_tree().root.world_2d
	EventBus.body_clicked.connect(func(body, _event): target = body)

func _process(_delta: float) -> void:
	if target:
		global_position = target.global_position
