extends Node2D

@export var player:Player
@export var spawnLevel:LevelHolder
@export var winScreen:PackedScene
var levels:Array[LevelHolder]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in get_children():
		if i is LevelHolder:
			i.player = player
			levels.append(i)
	
	spawnLevel.loadLevel()
	spawnLevel.current = true
	respawnPlayer(spawnLevel.getPlayerSpawn())
	
	for i in get_children():
		if i is LevelHolder:
			if not i == spawnLevel:
				i.loadLevel()
				await get_tree().process_frame
				i.freezeLevel()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func respawnPlayer(position:Vector2):
	player.position = position

func worldComplete():
	var newScreen = winScreen.instantiate()
	for i in get_children():
		i.queue_free()
	add_child(newScreen)
