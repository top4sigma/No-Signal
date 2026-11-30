extends Node2D
class_name RepeaterPlacer

@export_group("Laser Puzzles")
#How many repeaters the player has
@export var maxRepeaters:int = 0
@export var placeRange:int = 128

@export_group("Nodes")
@export var player:Player
@export var level:LaserLevel
@export var outlineNode:TextureRect
@export var mouseFollowParent:Control
@export var raycastParent:Node2D
@export var placeRangeVisual:TextureRect

@export_group("Visuals")
@export var repeaterSprite:CompressedTexture2D
@export var repeaterNoLegs:CompressedTexture2D
@export var repeaterOffset = Vector2.ZERO
@export var bottomPos:Vector2 = Vector2.ZERO
#an array of nodes that the next repeater will target
var repeaterTargets:Array[Node2D]

const REPEATER = preload("uid://cwetnd7s2bgnt")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# makes sure that the player is set even if the level creator didn't set it manualy
	if not player:
		for i in get_parent().get_children():
			if i is Player:
				player = i
	
	# Makes sure that level is set even if the level creator didnt set it manualy
	if level:
		if level.repeaterPlacer:
			level.repeaterPlacer = self
	else:
		if get_parent() is LaserLevel:
			level = get_parent()
		
		createRangeVisual()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:	
	#Restart functionality
	if Input.is_action_just_pressed("DIE"):
		print(repeaterTargets)
		repeaterTargets.clear()
	
	#Placing and selecting repeaters/sensors
	if Input.is_action_just_pressed("PlaceRepeater"):
		var canPlaceRepeater = true
		for i in level.get_children():
			if (i is Repeater) and i.mouseOver:
				canPlaceRepeater = false
				targetPressed(i)
				break
		if canPlaceRepeater and player.position.distance_to(get_global_mouse_position()) < placeRange:
			placeRepeater(repeaterTargets)
	
	#Deleting functionality
	if Input.is_action_just_pressed("RemoveRepeater"):
		for i in level.get_children():
			if (i is Repeater and not i is Sensor) and i.mouseOver:
				i.delete()
	
	updateRepeaterRotAndPos()
	updateRepeaterSprite()
	
	updateRangeVisual()
#adds a target to the selected list
func targetPressed(target:Node2D):
	if repeaterTargets.find(target) != -1:
		repeaterTargets.remove_at(repeaterTargets.find(target))
		target.deselect()
	else:
		repeaterTargets.append(target)
		target.select()


# places a repeater at the mouses position and resets the selected targets
# ps- if the repeater emits its own laser without being powered
func placeRepeater(targets,ps:bool = false):
	var newRepeater:= REPEATER.instantiate()
	newRepeater.position = outlineNode.global_position
	newRepeater.texture.rotation = outlineNode.rotation
	newRepeater.powerSource = ps
	var closestCollider:Node2D = findClosestCollider()
	if closestCollider and closestCollider.get_parent() is MovingPlatform:

		newRepeater.platform = closestCollider.get_parent()
	get_parent().add_child(newRepeater)
	newRepeater.createRepeater(repeaterTargets)
	repeaterTargets.clear()
	
	for i in level.get_children():
		if i.is_in_group("LaserTarget"):
			i.deselect()
func updateRepeaterSprite():
	mouseFollowParent.position = get_global_mouse_position()
	var showRepeater = true
	for i in level.get_children():
		if (i is Repeater) and i.mouseOver:
			showRepeater = false
			mouseFollowParent.visible = false
	if showRepeater:
		mouseFollowParent.visible = true
	
	
	if player.position.distance_to(get_global_mouse_position()) < placeRange:
		outlineNode.modulate.g = 1
		outlineNode.modulate.b = 1
	else:
		outlineNode.modulate.g = 0
		outlineNode.modulate.b = 0

func updateRepeaterRotAndPos():
	var shortestRay = -1
	var shortestDist = 0
	for i in raycastParent.get_child_count():
		var ray:RayCast2D = raycastParent.get_child(i)
		if ray.is_colliding():
			if (shortestRay == -1) or (mouseFollowParent.position.distance_to(ray.get_collision_point()) < shortestDist):
				shortestRay = i
				shortestDist = mouseFollowParent.position.distance_to(ray.get_collision_point())
	if shortestRay != -1:
		
		outlineNode.rotation = raycastParent.get_child(shortestRay).rotation
		var dist = raycastParent.get_child(shortestRay).get_collision_point().distance_to(mouseFollowParent.position)
		var xMult = cos(outlineNode.rotation + PI/2)
		var yMult = sin(outlineNode.rotation + PI/2)
		var xPos = bottomPos.x + (xMult * dist)
		var yPos = bottomPos.y + (yMult * dist)
		outlineNode.position = Vector2(xPos,yPos)
	else:
		outlineNode.rotation = 0
		outlineNode.position = repeaterOffset

func createRangeVisual():
	placeRangeVisual.size = Vector2(placeRange * 2,placeRange * 2)

func updateRangeVisual():
	placeRangeVisual.position = Vector2(player.position.x - (placeRange),player.position.y - (placeRange))

func findClosestCollider():
	var shortestRay = -1
	var shortestDist = 0
	for i in raycastParent.get_child_count():
		var ray:RayCast2D = raycastParent.get_child(i)
		if ray.is_colliding():
			if (shortestRay == -1) or (mouseFollowParent.position.distance_to(ray.get_collision_point()) < shortestDist):
				shortestRay = i
				shortestDist = mouseFollowParent.position.distance_to(ray.get_collision_point())
	return raycastParent.get_child(shortestRay).get_collider()
