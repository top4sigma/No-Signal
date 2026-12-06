#Allows for easy restart functionality, loading, and unloading of leves
extends Node2D
class_name LevelHolder

@export var level: PackedScene

var loadedLevel
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if get_child_count() > 1:
		unloadLevel()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Restart"):
		restart()
func loadLevel():
	if loadedLevel:
		add_child(loadedLevel)
	else:
		var new = level.instantiate()
		add_child(new)
func unloadLevel():
	loadedLevel = get_child(1).duplicate()
	get_child(1).queue_free()

func restart():
	var new = level.instantiate()
	get_child(1).queue_free()
	add_child(new)
