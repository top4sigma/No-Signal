extends LaserEmiter

@export var level:LaserLevel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not level:
		if get_parent() is LaserLevel:
			level = get_parent()
		else:
			print("Level coulnt be found from a laser emitter, try manualy setting it")
		
	addTarget(0)
	rays[0].position.x += 26
	rays[0].enable()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
