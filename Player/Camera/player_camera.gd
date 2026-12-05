extends Node2D
#I WILL FINNISH THIS LATER, IK ITS NOT DONE!!!

@export var positionSmoothingSpeed:float = 0.1    #base camera follow speed
@export var positionSmoothingMult:float = 1.4     #Speed increase per unit of distance between the player and camera
@export var maxCamDist:Vector2 = Vector2.ZERO     #max distance before the camera just matches the player velocity
var currentBox:CameraBoundingBox = null             #the current bounding box the camera is staying within, null means no box

@export var cam:Camera2D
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
			print("Wilt")
			currentBox = findCurrentBox()
	else:
		currentBox = findCurrentBox()
func clampCam():
	cam.position = cam.position.clamp(global_position - maxCamDist,global_position + maxCamDist) #Clamps to player range
	if currentBox:
		cam.position = cam.position.clamp(currentBox.global_position + Vector2(get_window().size) / 2,currentBox.global_position + (currentBox.size * currentBox.scale) - Vector2(get_window().size) / 2) #Clamps to bounding box
func moveCam():
	var moveSpeed = positionSmoothingSpeed + (positionSmoothingSpeed * (pow(positionSmoothingMult, cam.position.distance_to(global_position))))
	var moveMult = Vector2(abs(cam.position.x - global_position.x),abs(cam.position.y - global_position.y)).normalized()
	cam.position = Vector2(move_toward(cam.position.x,global_position.x,moveSpeed * moveMult.x),move_toward(cam.position.y,global_position.y,moveSpeed * moveMult.y))

func positionInBox(pos:Vector2, box:CameraBoundingBox):
	return (pos == pos.clamp(box.global_position,box.global_position + box.size))
func findCurrentBox():
	for i in Global.cameraBoundingBoxes:
		if positionInBox(global_position,i):
			return i
	print("Couldnt find bounding box for the player, make sure the player is inside of one")
	return null
