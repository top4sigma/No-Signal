extends Node2D

@export var levelClampStrength: float = 50.0
@export var cam: Camera2D
@export var resolution: Vector2 = Vector2(1152, 648)

var currentBox: CameraBoundingBox = null

func _ready() -> void:
	cam.position = global_position
	await get_tree().process_frame
	currentBox = findCurrentBox()
	if currentBox:
		currentBox.cameraFocusedOnBox()

func _physics_process(delta: float) -> void:
	moveCam(delta)
	clampCam(delta)
	handleLevelSwitching()

func moveCam(delta: float) -> void:
	pass

func clampCam(delta: float) -> void:
	if not currentBox:
		# not inside a box so no smoothing needed
		cam.position = global_position
		return

	# inside a box so smooth please for the love of god
	var half := Vector2(resolution) / 2.0
	var boxMin := currentBox.global_position + half
	var boxMax := currentBox.global_position + currentBox.size * currentBox.scale - half

	var targetPos := global_position.clamp(boxMin, boxMax)
	cam.position = cam.position.move_toward(targetPos, levelClampStrength * delta * 60.0)

func handleLevelSwitching() -> void:
	if currentBox:
		if not positionInBox(global_position, currentBox):
			currentBox.cameraUnfocusedOnBox()
			currentBox = findCurrentBox()
			if currentBox:
				currentBox.cameraFocusedOnBox()
	else:
		currentBox = findCurrentBox()
		if currentBox:
			currentBox.cameraFocusedOnBox()

func positionInBox(pos: Vector2, box: CameraBoundingBox) -> bool:
	return pos == pos.clamp(box.global_position, box.global_position + box.size * box.scale)

func findCurrentBox() -> CameraBoundingBox:
	for box in Global.cameraBoundingBoxes:
		if positionInBox(global_position, box):
			return box
	return null
