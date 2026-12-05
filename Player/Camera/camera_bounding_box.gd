extends ColorRect
class_name CameraBoundingBox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.cameraBoundingBoxes.append(self)
