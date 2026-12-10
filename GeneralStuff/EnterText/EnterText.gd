extends Label

@export var txt: Array[String]
@export var enterToContinue:bool = true
var textIndex = 0
@export var showEnterAfterEnd:bool = false

signal finnished
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if txt.size() != 0:
		text = txt[0]
	$Enter.modulate.a = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Enter") and enterToContinue:
		nextText()
			
	if visible_characters < text.length():
		visible_characters += 1
	else:
		if enterToContinue and (textIndex < txt.size() - 1 or showEnterAfterEnd):
			$Enter.modulate.a = move_toward($Enter.modulate.a,1,0.015)
func nextText():
	if textIndex < txt.size() - 1:
		visible_characters = 0
		textIndex += 1
		text = txt[textIndex]
		$Enter.modulate.a = 0
	else:
		finnished.emit()
