extends Area2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var stream:AudioStream

@export var fadeFrames:int = 60

@export var maxVol:float = 1      #used volume linear

func _ready() -> void:
	audio_stream_player_2d.stream = stream

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		fadeIn()

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		fadeOut()

func fadeIn():
	
	audio_stream_player_2d.play()
	var CPF:float = maxVol / fadeFrames
	for i in fadeFrames:
		audio_stream_player_2d.volume_linear = move_toward(audio_stream_player_2d.volume_linear,maxVol,CPF)
		await get_tree().process_frame
func fadeOut():
	var CPF:float = maxVol / fadeFrames
	for i in fadeFrames:
		audio_stream_player_2d.volume_linear = move_toward(audio_stream_player_2d.volume_linear,0,CPF)
		await get_tree().process_frame
	audio_stream_player_2d.stop()
