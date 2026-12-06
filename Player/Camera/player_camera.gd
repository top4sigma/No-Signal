extends Node2D
#I WILL FINNISH THIS LATER, IK ITS NOT DONE!!!

@export var positionSmoothingSpeed:float = 0.0    #base camera follow speed
@export var positionSmoothingMult:float = 1.02   #Speed increase per unit of distance between the player and camera
@export var camSmoothingSpeedCap: float = 30
@export var maxCamDist:Vector2 = Vector2.ZERO     #max distance before the camera just matches the player velocity
var currentBox:CameraBoundingBox = null             #the current bounding box the camera is staying within, null means no box

@export var levelClampStrength :int = 50
@export var cam:Camera2D

@export var resolution: Vector2 = Vector2(1152,648)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cam.position = global_position
	await get_tree().process_frame
	currentBox = findCurrentBox()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	moveCam()
	clampCam()
	handleLevelSwitching()

func handleLevelSwitching():
	if currentBox:
		if !positionInBox(global_position,currentBox):
			currentBox.cameraUnfocusedOnBox()
			currentBox = findCurrentBox()
			if currentBox:
				currentBox.cameraFocusedOnBox()
	else:
		currentBox = findCurrentBox()
		if currentBox:
			currentBox.cameraFocusedOnBox()
func clampCam():
	var playerClampTargetPos :Vector2 = cam.position.clamp(global_position - maxCamDist,global_position + maxCamDist) #Clamps to player range
	if !currentBox:
		cam.position = cam.position.move_toward(playerClampTargetPos,levelClampStrength)
	elif false:
		if (!camOnEdgeX()):
			cam.position.x = cam.position.move_toward(playerClampTargetPos,levelClampStrength).x 
		if (!camOnEdgeY()):
			cam.position.y = cam.position.move_toward(playerClampTargetPos,levelClampStrength).y
	if currentBox:
		var targetPos :Vector2 = cam.position.clamp(currentBox.global_position + Vector2(resolution) / 2,currentBox.global_position + (currentBox.size * currentBox.scale) - Vector2(resolution) / 2) #Clamps to bounding box
		cam.position = cam.position.move_toward(targetPos,levelClampStrength)
func moveCam():
	var moveSpeed = min(positionSmoothingSpeed + (positionSmoothingSpeed * (pow(positionSmoothingMult, cam.position.distance_to(global_position)))),camSmoothingSpeedCap)
	var moveMult = Vector2(abs(cam.position.x - global_position.x),abs(cam.position.y - global_position.y)).normalized()
	var camDeactivation: Vector2 = Vector2(1,1) #Multiplied by the move speed so of the x or y is at zero, the cam wont move in that dir
	if camOnEdgeX():
		camDeactivation.x = 0
	if camOnEdgeY():
		camDeactivation.y = 0
	cam.position = Vector2(move_toward(cam.position.x,global_position.x,moveSpeed * moveMult.x * camDeactivation.x),move_toward(cam.position.y,global_position.y,moveSpeed * moveMult.y * camDeactivation.y))

func positionInBox(pos:Vector2, box:CameraBoundingBox):
	return (pos == pos.clamp(box.global_position,box.global_position + box.size * box.scale))
func findCurrentBox():
	for i in Global.cameraBoundingBoxes:
		if positionInBox(global_position,i):
			return i
	return null
func camOnEdge() -> bool:
	if currentBox:
		return cam.position != cam.position.clamp(currentBox.global_position + Vector2(resolution) / 2,currentBox.global_position + (currentBox.size * currentBox.scale) - Vector2(resolution) / 2)
	return false
func camOnEdgeX() -> bool:
	if currentBox:
		return cam.position.x != cam.position.clamp(currentBox.global_position + Vector2(resolution) / 2,currentBox.global_position + (currentBox.size * currentBox.scale) - Vector2(resolution) / 2).x
	return false
func camOnEdgeY() -> bool:
	if currentBox:
		return cam.position.y != cam.position.clamp(currentBox.global_position + Vector2(resolution) / 2,currentBox.global_position + (currentBox.size * currentBox.scale) - Vector2(resolution) / 2).y
	return false
func playerOnEdgeX() -> bool:
	if currentBox:
		return global_position.x != global_position.clamp(currentBox.global_position + Vector2(resolution) / 2,currentBox.global_position + (currentBox.size * currentBox.scale) - Vector2(resolution) / 2).x
	return false
func playerOnEdgeY() -> bool:
	if currentBox:
		return global_position.y != global_position.clamp(currentBox.global_position + Vector2(resolution) / 2,currentBox.global_position + (currentBox.size * currentBox.scale) - Vector2(resolution) / 2).y
	return false
