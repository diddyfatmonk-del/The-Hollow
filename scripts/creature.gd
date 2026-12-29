extends CharacterBody3D

@export var walk_speed := 1.7
@export var chase_speed := 3.8
@export var notice_distance := 13.0
@export var gravity := 12.0
var player: Node3D
var alert := false
var time_offset := 0.0

func _ready() -> void:
	time_offset = randf() * 10.0
	add_to_group("creature")

func _physics_process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var to_player := player.global_position - global_position
	var distance := to_player.length()
	alert = distance < notice_distance
	var direction := to_player.normalized() if distance > 0.1 else Vector3.ZERO
	var speed := chase_speed if alert else walk_speed
	if not alert:
		direction = Vector3(sin(Time.get_ticks_msec() * 0.00035 + time_offset), 0, cos(Time.get_ticks_msec() * 0.00027 + time_offset)).normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	velocity.y -= gravity * delta
	if direction.length() > 0.1:
		look_at(global_position + Vector3(direction.x, 0, direction.z), Vector3.UP)
	move_and_slide()
	if distance < 1.0:
		get_tree().call_group("game", "caught")
