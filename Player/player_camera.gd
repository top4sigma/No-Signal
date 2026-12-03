extends Node2D
#I WILL FINNISH THIS LATER, IK ITS NOT DONE!!!

@export var positionSmoothingSpeed:float = 0.1    #base camera follow speed
@export var positionSmoothingMult:float = 1.4     #Speed increase per unit of distance between the player and camera
@export var maxCamDist:Vector2 = Vector2.ZERO     #max distance before the camera just matches the player velocity


@export var cam:Camera2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cam.position = global_position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	moveCam()
	clampCam()
	
func clampCam():
	cam.position = cam.position.clamp(global_position - maxCamDist,global_position + maxCamDist)
func moveCam():
	var moveSpeed = positionSmoothingSpeed + (positionSmoothingSpeed * (pow(positionSmoothingMult, cam.position.distance_to(global_position))))
	var moveMult = Vector2(abs(cam.position.x - global_position.x),abs(cam.position.y - global_position.y)).normalized()
	cam.position = Vector2(move_toward(cam.position.x,global_position.x,moveSpeed * moveMult.x),move_toward(cam.position.y,global_position.y,moveSpeed * moveMult.y))
