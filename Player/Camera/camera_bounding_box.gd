extends ColorRect
class_name CameraBoundingBox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	modulate.a = 0
	Global.cameraBoundingBoxes.append(self)
