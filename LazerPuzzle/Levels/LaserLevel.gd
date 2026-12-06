extends Level

class_name LaserLevel

@export var repeaterPlacer:RepeaterPlacer

@export var savedDuplicates:Array        #Array of all the objects at the saved state of the level
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not repeaterPlacer:
		for i in get_children():
			if i is RepeaterPlacer:
				repeaterPlacer = i


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func restartLevel():
	LaserInfo.process_mode = Node.PROCESS_MODE_DISABLED
	LaserInfo.allLasers.clear()
	for i in get_children():
		i.queue_free()
	for i in savedDuplicates:
		add_child(i)
		await get_tree().process_frame
	await get_tree().process_frame
	LaserInfo.process_mode = Node.PROCESS_MODE_PAUSABLE
