extends Control


var active = false
@export var sensors:Array[Sensor]
@export var flipActivation:bool
@export_group("Nodes")
@export var textureRect:Node

const OUTLINE = preload("uid://g8sxavjnyinm")

var freeze:bool = false    #on when placing a repeater

func _ready() -> void:
	visible = false
	updateState()
	if textureRect:
		textureRect.material = ShaderMaterial.new()
		textureRect.material.shader = OUTLINE.duplicate()
	for i:Sensor in sensors:
		i.lasersInChanged.connect(updateState)
		i.hoverStateChanged.connect(updateHighlight)

func _process(delta: float) -> void:
	pass
func updateState():
	var deActivate = true
	for i in sensors:
		if i.getStatus():
			deActivate = false
			if not active:
				if not flipActivation:
					activate()
				else:
					deactivate()
				active = true
			break
	if deActivate:
		if active:
			if flipActivation:
				activate()
			else:
				deactivate()
			active = false
func activate():
	visible = true
func deactivate():
	visible = false
func updateHighlight():
	if textureRect:
		var highlight = false
		for i in sensors:
			if i.highlighted:
				textureRect.material.set_shader_parameter("enabled",true)
				highlight = true
		if not highlight:
			textureRect.material.set_shader_parameter("enabled",false)

func reset():
	active = flipActivation
	if flipActivation:
		activate()
	else:
		deactivate()
