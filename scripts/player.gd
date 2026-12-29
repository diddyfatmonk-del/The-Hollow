extends CharacterBody3D

@export var push_strength := 7.0
@export var max_speed := 6.5
@export var gravity := 12.0
@onready var left_hand: XRController3D = $XROrigin3D/LeftHand
@onready var right_hand: XRController3D = $XROrigin3D/RightHand
@onready var head: XRCamera3D = $XROrigin3D/XRCamera3D

var previous_left := Vector3.ZERO
var previous_right := Vector3.ZERO
var hands_ready := false

func _physics_process(delta: float) -> void:
	if not hands_ready:
		previous_left = left_hand.global_position
		previous_right = right_hand.global_position
		hands_ready = true
		return

	var left_now := left_hand.global_position
	var right_now := right_hand.global_position
	var left_delta := left_now - previous_left
	var right_delta := right_now - previous_right
	var impulse := Vector3.ZERO

	if _touching_surface(left_hand):
		impulse -= left_delta
	if _touching_surface(right_hand):
		impulse -= right_delta

	impulse.y = 0.0
	if impulse.length() > 0.001:
		velocity += impulse * push_strength

	previous_left = left_now
	previous_right = right_now

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = minf(velocity.y, 0.0)

	var horizontal := Vector3(velocity.x, 0, velocity.z)
	if horizontal.length() > max_speed:
		horizontal = horizontal.normalized() * max_speed
		velocity.x = horizontal.x
		velocity.z = horizontal.z

	move_and_slide()

func _touching_surface(hand: XRController3D) -> bool:
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(hand.global_position, hand.global_position + Vector3.DOWN * 0.28)
	query.exclude = [get_rid()]
	return not space.intersect_ray(query).is_empty()
