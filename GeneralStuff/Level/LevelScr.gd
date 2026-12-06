extends Node

class_name Level

const PLAYER = preload("uid://dwm5edr713qmb")

@export var playerSpawnPoint:Node2D
var player:Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
func extraFreezeFunctionality():
	pass

func extraUnfreezeFunctionality():
	pass

func setupWithoutHolder():
	for i in get_children():
		if i is Player:
			player = i
			return
	var newPlayer = PLAYER.instantiate()
	if playerSpawnPoint:
		newPlayer.position = playerSpawnPoint.position
	else:
		print("you must set a player spawn point")
	add_child(newPlayer)
	player = newPlayer
