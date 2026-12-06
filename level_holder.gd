#Allows for easy restart functionality, loading, and unloading of leves
extends Node2D
class_name LevelHolder

@export var level: PackedScene

@export var boundBox:CameraBoundingBox

var loadedLevel

var loaded:bool = false



var player:Player
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	boundBox.camFocusChanged.connect(updateLoadState)
	if get_child_count() > 1:
		get_child(1).queue_free.call_deferred()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Restart"):
		restart()
func loadLevel():
	if not loaded:
		if loadedLevel:
			add_child(loadedLevel)
		else:
			var new = level.instantiate()
			new.player = player
			add_child(new)
		loaded = true
func unloadLevel():
	if loaded:
		loadedLevel = get_child(1).duplicate()
		get_child(1).queue_free()
		loaded = false

func freezeLevel():
	print("FREEZEd")
	get_child(1).extraFreezeFunctionality()
	print(get_child(1).process_mode)
	get_child(1).process_mode = Node.PROCESS_MODE_DISABLED
	print(get_child(1).process_mode)
func unfreezeLevel():
	print("Unfreezed?")
	get_child(1).extraUnfreezeFunctionality()
	get_child(1).process_mode = Node.PROCESS_MODE_INHERIT
func restart():
	if loaded:
		var new = level.instantiate()
		new.player = player
		get_child(1).queue_free()
		get_parent().respawnPlayer(getPlayerSpawn())
		add_child(new)

func getPlayerSpawn() -> Vector2:
	return get_child(1).playerSpawnPoint.global_position

func updateLoadState(load:bool):
	if load:
		unfreezeLevel()
	else:
		freezeLevel()
