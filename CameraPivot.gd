extends CharacterBody3D

# --- CONSTANTS ---
const SPEED = 12.0
const JUMP_VELOCITY = 10.0
const GRAVITY = 26.0
const ROT_SPEED = 3.0

# --- NODE REFERENCES ---
# Ensure these names match your Scene Tree exactly!
@onready var pivot = $CameraPivot
@onready var visuals = $Visuals 

func _ready():
	# This "Magic Fix" detaches the camera's rotation from the player
	pivot.set_as_top_level(true)

func _physics_process(delta):
	# 1. CAMERA POSITION LOCK
	# Keeps the "Selfie Stick" centered on the player's position
	pivot.global_position = global_position

	# 2. GRAVITY & JUMPING
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# 3. CAMERA ORBIT (Arrow Keys)
	if Input.is_key_pressed(KEY_LEFT):
		pivot.rotate_y(ROT_SPEED * delta)
	if Input.is_key_pressed(KEY_RIGHT):
		pivot.rotate_y(-ROT_SPEED * delta)
	if Input.is_key_pressed(KEY_UP):
		pivot.rotate_x(ROT_SPEED * delta)
	if Input.is_key_pressed(KEY_DOWN):
		pivot.rotate_x(-ROT_SPEED * delta)

	# Stop the camera from flipping over the top or bottom
	pivot.rotation.x = clamp(pivot.rotation.x, deg_to_rad(-60), deg_to_rad(60))

	# 4. MOVEMENT (WASD)
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# Calculate direction based on where the camera is looking
	var view_basis = pivot.global_transform.basis
	var direction = (view_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	direction.y = 0 # Keep the movement flat

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		
		# ROTATE THE ENTIRE BODY UNIT
		# This turns Torso, Head, and Limbs together toward the direction of movement
		visuals.look_at(global_position + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	# 5. EXECUTE MOVEMENT
	move_and_slide()
