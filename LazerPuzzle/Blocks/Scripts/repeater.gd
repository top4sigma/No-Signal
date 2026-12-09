extends LaserEmiter
class_name Repeater

signal destroy
signal lasersInChanged
var mouseOver = false
var lasersIn:Array[Laser]:
	set(value):
		lasersIn = value
		updateLasers()
var selected = false

@export var powerSource = false
@export var texture: Control
@export var selectedScale = 1.3
@export var selectedLerpFrames = 10

#offset of the ray collision area
@export var rayColliderOffset = Vector2.ZERO
const OUTLINE := preload("uid://g8sxavjnyinm")

var repeaterPlacer:RepeaterPlacer
var highlighted:bool = false

#if on a moving platform, "platform" will store a refrence to it
@export var platform:MovingPlatform

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	if platform:
		platform.move.connect(followPlatform)
	texture.material = ShaderMaterial.new()
	texture.material.shader = OUTLINE.duplicate()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	updateOutline()
	updateLasers()
	#cleanRayLists()

func createRepeater(targetNodes:Array[Node2D]):
	if lasersIn.size() > 0:
		laserChanel = lasersIn[0].laserChanel
	for i in targetNodes:
		addTarget(i)
	
	updateLasers()

#MB i should make this not update the stuff every frame :(
func updateLasers():
	if lasersIn.size() > 0 or powerSource:
		if !powerSource:
			if lasersIn[0]:
				laserChanel = lasersIn[0].laserChanel
		
		for i in targetRays:
			if i:
				i.laserChanel = laserChanel
				i.updateColor()
				i.enable()
		
		for i in rays:
			if i:
				i.laserChanel = laserChanel
				i.updateColor()
				i.enable()
	else:
		for i in targetRays:
			if i:
				i.disable()
		for i in rays:
			if i:
				i.disable()

func rayStoppedColliding(ray:Laser):
	if lasersIn.find(ray) != -1:
		lasersIn.remove_at(lasersIn.find(ray))
		lasersInChanged.emit()

func rayStartedColliding(ray:Laser):
	if lasersIn.find(ray) == -1:
		lasersIn.append(ray)
		lasersInChanged.emit()

func _on_mouse_area_mouse_entered() -> void:
	mouseOver = true
	updateOutline()


func _on_mouse_area_mouse_exited() -> void:
	mouseOver = false
	updateOutline()

func delete():
	destroy.emit()
	for i in targetRays:
		if i:
			i.remove()
	
	for i in rays:
		if i:
			i.remove()
	
	queue_free()

func select():
	selected = true
	updateOutline()
	#scaleUp()
func deselect():
	if selected:
		selected = false
		updateOutline()
		#scaleDown()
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
		if mouseOver and repeaterPlacer.player.position.distance_to(global_position) < repeaterPlacer.placeRange:
			highlighted = true
			texture.material.set_shader_parameter("enabled",true)
			texture.material.set_shader_parameter("color",Color.RED)
		else:
			highlighted = false
			texture.material.set_shader_parameter("enabled",false)
func scaleUp():
	for i in selectedLerpFrames:
		texture.scale = Vector2(lerpf(1,selectedScale,i/(selectedLerpFrames * 1.0)),lerpf(1,selectedScale,i/(selectedLerpFrames * 1.0)))
		await get_tree().process_frame
func scaleDown():
	for i in selectedLerpFrames:
		texture.scale = Vector2(lerpf(selectedScale,1,i/(selectedLerpFrames * 1.0)),lerpf(selectedScale,1,i/(selectedLerpFrames * 1.0)))
		await get_tree().process_frame

#Removes all previously freed nodes from the ray and target ray lists
func cleanRayLists():
	#Need to fix, its like 1min but i dont wanna rn
	for i in rays.size():
		if not is_instance_valid(rays[i]):
			rays.remove_at(i)
	for i in targetRays.size():
		if not is_instance_valid(rays[i]):
			targetRays.remove_at(i)

func followPlatform(moveVec:Vector2):
	position += moveVec
