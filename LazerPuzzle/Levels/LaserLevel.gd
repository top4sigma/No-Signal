extends Level

class_name LaserLevel

@export var repeaterPlacer:RepeaterPlacer

@export var savedDuplicates:Array        #Array of all the objects at the saved state of the level



var allLasers:Array[Laser]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	updateAllLasers()
	if not repeaterPlacer:
		for i in get_children():
			if i is RepeaterPlacer:
				repeaterPlacer = i

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	updateAllLasers()

func updateAllLasers() -> void:
	allLasers = cleanArrayForFreedInstances(allLasers)
	var stack: Array[Laser] = []     # seed worklist with every currently active laser
	for laser in allLasers:
		if laser and laser.enabled:
			stack.append(laser)

	var processed: Array[Laser] = []
	var index = 0
	while index < stack.size():
		var laser = stack[index]
		index += 1
		if not laser or laser in processed:
			continue
		processed.append(laser)

		laser.updateLaser()
		if laser.objColliding:
			var hit: Node2D = laser.objColliding
			if hit is Repeater:
				var repeater: Repeater = hit
				repeater.updateLasers()
				for next_laser in repeater.targetRays + repeater.rays:
					if next_laser and next_laser not in processed and next_laser not in stack:
						stack.append(next_laser)

func removeLaser(laser:Laser):
	if allLasers.find(laser):
		allLasers.remove_at(allLasers.find(laser))
func cleanArrayForFreedInstances(array:Array[Laser]):
	for i in array.size():
		if array.size() > i and not is_instance_valid(array[i]):
			array.remove_at(i)
	return array

func extraFreezeFunctionality():
	super.extraFreezeFunctionality()
	repeaterPlacer.visible = false
	repeaterPlacer.repeaterCountUI.visible = false

func extraUnfreezeFunctionality():
	super.extraUnfreezeFunctionality()
	repeaterPlacer.visible = true
	repeaterPlacer.repeaterCountUI.visible = true

func setupWithoutHolder():
	super.setupWithoutHolder()
	repeaterPlacer.player = player
