extends LaserActivatable

class_name MovingPlatform
@export_group("Moving Settings")
@export var targetPos:Vector2 = Vector2.ZERO
@export var moveFrames: int = 60
var moveVector:Vector2
var moveSpeed = 0
var moveAngle = 0
var topPos = false

@export_group("Platform Settings")
@export var blocksLaser:bool = false
@onready var platform: AnimatableBody2D = $Platform

@export_group("Other")
@export var blocksLaserSprite:CompressedTexture2D        # set the default texture as the sprite that dosent block the laser
@export var blocksMod:Color = Color.GRAY
@export var defaultMod:Color = Color.WHITE

signal move(moveVec:Vector2)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	moveSpeed = Vector2.ZERO.distance_to(targetPos) / (moveFrames * 1.0)
	moveAngle = Vector2.ZERO.angle_to_point(targetPos)
	moveVector = abs(targetPos / (moveFrames * 1.0))
	platform.set_collision_layer_value(10,blocksLaser)
	if blocksLaser:
		if blocksLaserSprite:
			textureRect.texture = blocksLaserSprite
			textureRect.modulate = blocksMod
	else:
		textureRect.modulate = defaultMod


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not freeze:
		if topPos:
			if platform.position != targetPos:
				var originalPos = platform.position
				platform.position.x = move_toward(platform.position.x,targetPos.x,moveVector.x)
				platform.position.y = move_toward(platform.position.y,targetPos.y,moveVector.y)
				move.emit(platform.position - originalPos)
		else:
			if platform.position != Vector2.ZERO:
				var originalPos = platform.position
				platform.position.x = move_toward(platform.position.x,0,moveVector.x)
				platform.position.y = move_toward(platform.position.y,0,moveVector.y)
				move.emit(platform.position - originalPos)
func activate():
	topPos = true

func deactivate():
	topPos = false
func reset():
	super.reset()
	platform.position = Vector2.ZERO
