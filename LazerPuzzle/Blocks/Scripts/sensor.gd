extends Repeater
class_name Sensor

#When the mouse goes over or leaves the sensor
signal hoverStateChanged

@export var textureParent:Control
@export var inputColor:int
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func rayStartedColliding(ray:Laser):
	if ray.laserChanel == inputColor:
		super.rayStartedColliding(ray)

func _on_mouse_area_mouse_entered() -> void:
	super._on_mouse_area_mouse_entered()
	hoverStateChanged.emit()


func _on_mouse_area_mouse_exited() -> void:
	super._on_mouse_area_mouse_exited()
	hoverStateChanged.emit()
func getStatus():
	return lasersIn.size() > 0

# disable unnecessary inherited funcitons
func updateLasers():
	pass

func createRepeater(targetNodes:Array[Node2D]):
	pass

func delete():
	queue_free()

func scaleUp():
	for i in selectedLerpFrames:
		textureParent.scale = Vector2(lerpf(1,selectedScale,i/(selectedLerpFrames * 1.0)),lerpf(1,selectedScale,i/(selectedLerpFrames * 1.0)))
		await get_tree().process_frame
func scaleDown():
	for i in selectedLerpFrames:
		textureParent.scale = Vector2(lerpf(selectedScale,1,i/(selectedLerpFrames * 1.0)),lerpf(selectedScale,1,i/(selectedLerpFrames * 1.0)))
		await get_tree().process_frame

func updateOutline():
	if repeaterPlacer.placingRepeater:
		if mouseOver:
			if selected:
				texture.material.set_shader_parameter("enabled",true)
				texture.material.set_shader_parameter("color",Color.BLUE)
			else:
				texture.material.set_shader_parameter("enabled",true)
				texture.material.set_shader_parameter("color",Color.WHITE)
			highlighted = true
		elif selected:
			highlighted = false
			texture.material.set_shader_parameter("enabled",true)
			texture.material.set_shader_parameter("color",Color.LIGHT_SKY_BLUE)
		else:
			highlighted = false
			texture.material.set_shader_parameter("enabled",false)
	else:
		if mouseOver:
			highlighted = true
			texture.material.set_shader_parameter("enabled",true)
			texture.material.set_shader_parameter("color",Color.GRAY)
		else:
			highlighted = false
			texture.material.set_shader_parameter("enabled",false)
	hoverStateChanged.emit()
