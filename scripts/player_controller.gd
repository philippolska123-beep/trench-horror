extends Camera3D

const MOVE_SPEED := 3.0
const MOUSE_SENSITIVITY := 0.002
const PITCH_LIMIT := 1.2

func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and key_event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.pressed and mouse_button.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			var mouse_motion := event as InputEventMouseMotion
			rotation.y -= mouse_motion.relative.x * MOUSE_SENSITIVITY
			rotation.x = clampf(rotation.x - mouse_motion.relative.y * MOUSE_SENSITIVITY, -PITCH_LIMIT, PITCH_LIMIT)

func _process(delta: float) -> void:
	var forward := Vector3(-sin(rotation.y), 0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0, -sin(rotation.y))
	var direction := Vector3.ZERO

	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction += forward
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction -= forward
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction += right
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction -= right

	if direction.length_squared() > 0:
		direction = direction.normalized()
		position += direction * MOVE_SPEED * delta
		position.x = clampf(position.x, -2.5, 2.5)
		position.z = clampf(position.z, -6.5, 6.5)
