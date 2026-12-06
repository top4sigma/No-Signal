extends ColorRect
class_name CameraBoundingBox

var camFocus:bool = false:
	set(value):
		camFocus = value
		camFocusChanged.emit(value)

signal camFocusChanged(focus:bool)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	modulate.a = 0
	Global.cameraBoundingBoxes.append(self)

func cameraFocusedOnBox():
	camFocus = true
func cameraUnfocusedOnBox():
	camFocus = false
