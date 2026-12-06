extends LaserEmiter

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	if rays.size() == 0:
		addTarget(0)
		rays[0].position.x += 26
		rays[0].enable()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
