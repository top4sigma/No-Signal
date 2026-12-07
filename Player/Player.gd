extends CharacterBody2D
class_name Player

@export_subgroup("Squash And Stretch")
@export var maxStretch: float = 2                    # Y velocity needed to reach maxStretch
@export var maxStretchSpeed: int = 100
@export_group("Interaction")
@export var interactableTextPopupTime: int = 10      # The time it takes for an interactable popup text to fade in

@export_group("Nodes")
@export var generalArea: Area2D
@export var interactText: Label


#	------------------------------ Interaction System ------------------------------
var interactablesInRange: Array[Node2D]      # an Array of all the interactables in range
var lastClosestInteractable = null


#	------------------------------ MISC ------------------------------
var respawnPoint: Vector2


#	------------------------------ Movement ------------------------------
@export_group("Gravity")
@export var baseGravityMult: float = 1.0

@export_group("Movement")
@export var maxSpeed: float                  # Fraction of the distance to target speed covered per second while moving on the ground
@export var groundAccel: float               # Fraction of the distance to target speed covered per second while moving in air
@export var airAccel: float
var wasOnFloor: bool = true

@export_group("Jump")
@export var minJump: float = 10                      # Shortest Jump
@export var maxHeightHold: float = 0.2               # Maximum seconds the jump can be held for
@export var jumpBuffer: float = 0.15                 # Seconds your jump is buffered for
@export var holdGravityMult: float = 0.4             # Gravity multiplier while jump is held
@export var releaseVelocityCut: float = 0.4          # Remaining upward velocity kept when jump is released early

var holdingJump: bool = false       # true right after you jump if you can still hold to go higher
var currentJumpHold: float = 0.0    # seconds you have been holding a jump for
var lastJumpInput: float = -1.0     # seconds since your last jump input, -1 means there is no active buffer
var walking: bool = false           # if the player is walking side to side
var jumping: bool = false

# 	------------------------------ Animation ------------------------------
@export_group("animations")
@onready var animatedSprite: AnimatedSprite2D = $AnimatedSprite2D
@export var idleAnimation: SpriteFrames      # animation for player idle state
@export var walkAnimation: SpriteFrames      # animation for player walking state
@export var jumpAnimation: SpriteFrames      # animation for beginning half of player jumping
var facing: float = 1.0
var _forceAnimRestart: bool = false

#	------------------------------ Sounds ------------------------------
@export_group("sounds")
@onready var soundPlayer: AudioStreamPlayer2D = $AudioStreamPlayer2D
@export_dir var stoneWalkDir: String  # directory for stone walking sounds
@export var jumpSound: AudioStream
var stoneWalkSounds: Array[AudioStream] = []
var walkFrameCounter: int = 0
const WALK_SOUND_INTERVAL: int = 30

func _ready() -> void:
	respawnPoint = position
	load_stone_walk_sounds()


func load_stone_walk_sounds() -> void:
	stoneWalkSounds.clear()
	if stoneWalkDir == "" or not DirAccess.dir_exists_absolute(stoneWalkDir):
		push_warning("stoneWalkDir is empty or doesn't exist: %s" % stoneWalkDir)
		return

	var dir := DirAccess.open(stoneWalkDir)
	if dir:
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and (file_name.ends_with(".ogg") or file_name.ends_with(".wav") or file_name.ends_with(".mp3")):
				var full_path: String = stoneWalkDir.path_join(file_name)
				var sound: AudioStream = load(full_path)
				if sound:
					stoneWalkSounds.append(sound)
			file_name = dir.get_next()
		dir.list_dir_end()

	if stoneWalkSounds.is_empty():
		push_warning("No valid audio files found in stoneWalkDir: %s" % stoneWalkDir)


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("DIE"):
		respawn()

	applyGravity(delta)
	handleJumpLogic(delta)

	var direction := Input.get_axis("Left", "Right")
	handleMovement(direction, delta)
	
	handleAnimations()
	checkForInteractions()
	move_and_slide()


func jump():
	velocity.y = -minJump
	_forceAnimRestart = true


func applyGravity(delta: float):
	if not is_on_floor():
		var gravity := get_gravity() * baseGravityMult
		var mult := 1.0

		if holdingJump and velocity.y < 0:
			mult *= holdGravityMult

		velocity += gravity * mult * delta


func handleJumpLogic(delta: float):
	if Input.is_action_pressed("Jump"):
		if is_on_floor():
			jump()
			holdingJump = true
			jumping = true
			currentJumpHold = 0.0
		elif holdingJump:
			jumping = true
			currentJumpHold += delta
			if currentJumpHold > maxHeightHold:
				holdingJump = false
				currentJumpHold = 0.0
		else:
			lastJumpInput = 0.0
	else:
		if holdingJump and velocity.y < 0:
			velocity.y *= releaseVelocityCut

		holdingJump = false
		if lastJumpInput != -1.0 and lastJumpInput < jumpBuffer:
			lastJumpInput += delta
			if is_on_floor():
				jump()
				lastJumpInput = -1.0
		if is_on_floor():
			jumping = false


func handleMovement(direction: float, delta: float) -> void:
	var rate := groundAccel if is_on_floor() else airAccel
	var target: float

	if direction:
		moving(direction)
		walking = true
		facing = signf(direction)
		target = maxSpeed * direction
	else:
		walking = false
		target = 0.0

	velocity.x = lerpf(velocity.x, target, 1.0 - exp(-rate * delta))


func respawn():
	position = respawnPoint


# InteractSystem
func getClosestInteractable():
	if interactablesInRange.size() > 0:
		var closest: Node2D = interactablesInRange[0]
		for i in interactablesInRange:
			if i.position.distance_to(position) < closest.position.distance_to(position):
				closest = i
		return closest


func checkForInteractions():
	if Input.is_action_just_pressed("Interact"):
		var closest: Interactable = getClosestInteractable()
		if closest:
			if closest.canInteract():
				interact(closest)


func interact(object: Interactable):
	object.interact()


func updateInteractText():
	updateHighlightedInteractable()
	var closest: Interactable = getClosestInteractable()

	if closest && closest.getPopupText() != "":
		var text: String = closest.getPopupText()
		interactText.text = text
		for i in interactableTextPopupTime:
			interactText.modulate.a = move_toward(interactText.modulate.a, 1.0, 1.0 / interactableTextPopupTime)
			await get_tree().process_frame
	else:
		for i in interactableTextPopupTime:
			interactText.modulate.a = move_toward(interactText.modulate.a, 0.0, 1.0 / interactableTextPopupTime)
			await get_tree().process_frame
		interactText.text = ""


# Signals
func genAreaEntered_Area(area: Area2D) -> void:
	if area.get_parent().is_in_group("Interactable"):
		interactablesInRange.append(area.get_parent())
		updateInteractText()


func genAreaExited_Area(area: Area2D) -> void:
	if area.get_parent().is_in_group("Interactable"):
		area.get_parent().unhighlight()
		var interactableIndex: int = interactablesInRange.find(area.get_parent())
		if interactableIndex != -1:
			interactablesInRange.remove_at(interactableIndex)
			updateInteractText()


func updateHighlightedInteractable():
	var closest: Interactable = getClosestInteractable()
	if closest:
		for i in interactablesInRange:
			if i != closest:
				i.unhighlight()
		closest.highlight()


# Runs every frame that the player is inputing either left or right
func moving(direction):
	if lastClosestInteractable != getClosestInteractable():
		closestInteractableChanged()


func closestInteractableChanged():
	lastClosestInteractable = getClosestInteractable()
	updateInteractText()


func handleSquashStretch():
	if velocity.y == 0:
		scale.x = 1
	else:
		scale.x = (1 / maxStretch) / (velocity.y / maxStretchSpeed)
		
func handleAnimations() -> void:
	var desired: SpriteFrames = walkAnimation if walking else idleAnimation
	if jumping:
		desired = jumpAnimation

	if desired == null:
		push_warning("handleAnimations: animation resource is null! walking=%s" % walking)
		return

	# ------------------------------ player sound handling
	handleSounds()

	if animatedSprite.sprite_frames != desired:
		animatedSprite.sprite_frames = desired
		var names := animatedSprite.sprite_frames.get_animation_names()
		if names.size() > 0:
			animatedSprite.play(names[0])
		else:
			push_warning("handleAnimations: SpriteFrames has NO animations!")
	elif _forceAnimRestart:
		_forceAnimRestart = false
		var names := animatedSprite.sprite_frames.get_animation_names()
		if names.size() > 0:
			animatedSprite.play(names[0])
	elif not animatedSprite.is_playing():
		var current: StringName = animatedSprite.animation
		if animatedSprite.frame < animatedSprite.sprite_frames.get_frame_count(current) - 1 \
				or animatedSprite.sprite_frames.get_animation_loop(current):
			animatedSprite.play()

	animatedSprite.flip_h = facing < 0

func handleSounds() -> void:
	handleJumpSound()

	if walking && is_on_floor() && !stoneWalkSounds.is_empty():
		walkFrameCounter += 1
		if walkFrameCounter >= WALK_SOUND_INTERVAL:
			walkFrameCounter = 0
			var random_sound: AudioStream = stoneWalkSounds.pick_random()
			soundPlayer.stream = random_sound
			soundPlayer.play()
	else:
		walkFrameCounter = 0
		if soundPlayer.playing and soundPlayer.stream != jumpSound and soundPlayer.stream not in stoneWalkSounds:
			soundPlayer.stop()


func handleJumpSound() -> void:
	var onFloor: bool = is_on_floor()

	# detect jumping
	if wasOnFloor and not onFloor and velocity.y < 0:
		if jumpSound:
			soundPlayer.stream = jumpSound
			soundPlayer.play()
	
	# detect landing
	if not wasOnFloor and onFloor:
		if !stoneWalkSounds.is_empty():
			var random_sound: AudioStream = stoneWalkSounds.pick_random()
			soundPlayer.stream = random_sound
			soundPlayer.play()

	wasOnFloor = onFloor
