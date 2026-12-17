extends CharacterBody3D

const WALK_SPEED := 7.0
const SPRINT_SPEED := 12.0
const JUMP_VELOCITY := 5.0
const MOUSE_SENSITIVITY := 0.003
const TOUCH_SENSITIVITY := 0.006

var move_input := Vector2.ZERO
var sprinting := false
var jump_requested := false
var camera_yaw := 0.0
var camera_pitch := deg_to_rad(-12.0)
var camera_distance := 7.0
var hud: CanvasLayer

var camera_pivot: Node3D
var camera: Camera3D

func _ready() -> void:
    name = "Player"
    _build_body()
    _build_camera()
    _build_hud()
    add_to_group("player")
    _setup_input_actions()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _setup_input_actions() -> void:
    var mappings := {
        "move_left": [KEY_A, KEY_LEFT],
        "move_right": [KEY_D, KEY_RIGHT],
        "move_forward": [KEY_W, KEY_UP],
        "move_back": [KEY_S, KEY_DOWN]
    }
    for action in mappings:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        for keycode in mappings[action]:
            var key_event := InputEventKey.new()
            key_event.physical_keycode = keycode
            InputMap.action_add_event(action, key_event)

func _physics_process(delta: float) -> void:
    var input_2d := move_input
    if not hud or not hud.has_method("has_touch_input") or not hud.has_touch_input():
        input_2d = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_2d.x, 0.0, input_2d.y).rotated(Vector3.UP, camera_yaw).normalized()
    var speed := SPRINT_SPEED if sprinting or Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
    if direction:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        var target_yaw := atan2(-direction.x, -direction.z)
        $Visual.rotation.y = lerp_angle($Visual.rotation.y, target_yaw, delta * 10.0)
    else:
        velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 4.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED * 4.0 * delta)

    if not is_on_floor():
        velocity.y -= 18.0 * delta
    elif jump_requested or Input.is_key_just_pressed(KEY_SPACE):
        velocity.y = JUMP_VELOCITY
    jump_requested = false
    move_and_slide()

    camera_pivot.rotation.y = camera_yaw
    camera_pivot.rotation.x = camera_pitch
    var desired := camera_pivot.global_position + camera_pivot.global_transform.basis * Vector3(0.0, 1.6, camera_distance)
    camera.global_position = camera.global_position.lerp(desired, min(1.0, delta * 9.0))
    camera.look_at(global_position + Vector3(0.0, 1.45, 0.0), Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        camera_yaw -= event.relative.x * MOUSE_SENSITIVITY
        camera_pitch = clamp(camera_pitch - event.relative.y * MOUSE_SENSITIVITY, deg_to_rad(-55), deg_to_rad(15))
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_body() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    collision.shape = capsule
    collision.position.y = 0.9
    add_child(collision)

    var visual := Node3D.new()
    visual.name = "Visual"
    add_child(visual)
    var torso := _capsule_mesh(0.32, 0.72, Color(0.12, 0.30, 0.72))
    torso.position.y = 1.05
    visual.add_child(torso)
    var head := _sphere_mesh(0.22, Color(0.78, 0.57, 0.40))
    head.position.y = 1.72
    visual.add_child(head)
    var left_leg := _capsule_mesh(0.12, 0.55, Color(0.12, 0.13, 0.17))
    left_leg.position = Vector3(-0.15, 0.38, 0.0)
    visual.add_child(left_leg)
    var right_leg := _capsule_mesh(0.12, 0.55, Color(0.12, 0.13, 0.17))
    right_leg.position = Vector3(0.15, 0.38, 0.0)
    visual.add_child(right_leg)
    var left_arm := _capsule_mesh(0.10, 0.52, Color(0.78, 0.57, 0.40))
    left_arm.position = Vector3(-0.38, 1.08, 0.0)
    left_arm.rotation.z = deg_to_rad(-12)
    visual.add_child(left_arm)
    var right_arm := _capsule_mesh(0.10, 0.52, Color(0.78, 0.57, 0.40))
    right_arm.position = Vector3(0.38, 1.08, 0.0)
    right_arm.rotation.z = deg_to_rad(12)
    visual.add_child(right_arm)

func _capsule_mesh(radius: float, height: float, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh.radial_segments = 6
    mesh.rings = 3
    node.mesh = mesh
    node.material_override = _mat(color)
    return node

func _sphere_mesh(radius: float, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 8
    mesh.rings = 4
    node.mesh = mesh
    node.material_override = _mat(color)
    return node

func _mat(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 1.0
    return material

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0.0, 1.4, 0.0)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 70.0
    camera.position = Vector3(0.0, 2.0, 7.0)
    add_child(camera)

func _build_hud() -> void:
    var script = load("res://scripts/mobile_hud.gd")
    hud = CanvasLayer.new()
    hud.name = "MobileHUD"
    add_child(hud)
    var hud_root := Control.new()
    hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.add_child(hud_root)
    var joystick := script.new()
    joystick.name = "VirtualJoystick"
    joystick.player = self
    hud_root.add_child(joystick)
    var sprint := Button.new()
    sprint.text = "SPRINT"
    sprint.custom_minimum_size = Vector2(116, 52)
    sprint.anchor_left = 1.0
    sprint.anchor_top = 1.0
    sprint.anchor_right = 1.0
    sprint.anchor_bottom = 1.0
    sprint.offset_left = -150
    sprint.offset_top = -190
    sprint.offset_right = -25
    sprint.offset_bottom = -135
    sprint.pressed.connect(func(): sprinting = true)
    sprint.button_up.connect(func(): sprinting = false)
    hud_root.add_child(sprint)
    var jump := Button.new()
    jump.text = "JUMP"
    jump.custom_minimum_size = Vector2(100, 58)
    jump.anchor_left = 1.0
    jump.anchor_top = 1.0
    jump.anchor_right = 1.0
    jump.anchor_bottom = 1.0
    jump.offset_left = -130
    jump.offset_top = -95
    jump.offset_right = -25
    jump.offset_bottom = -35
    jump.pressed.connect(func(): jump_requested = true)
    hud_root.add_child(jump)
    var hint := Label.new()
    hint.text = "Drag right side to look"
    hint.anchor_left = 0.5
    hint.anchor_right = 0.5
    hint.anchor_top = 1.0
    hint.anchor_bottom = 1.0
    hint.offset_left = -105
    hint.offset_top = -38
    hint.offset_right = 105
    hint.offset_bottom = -12
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_color_override("font_color", Color.WHITE)
    hint.add_theme_color_override("font_shadow_color", Color.BLACK)
    hint.add_theme_constant_override("shadow_offset_x", 2)
    hint.add_theme_constant_override("shadow_offset_y", 2)
    hud_root.add_child(hint)

func add_move_input(value: Vector2) -> void:
    move_input = value

func add_look_input(delta: Vector2) -> void:
    camera_yaw -= delta.x * TOUCH_SENSITIVITY
    camera_pitch = clamp(camera_pitch - delta.y * TOUCH_SENSITIVITY, deg_to_rad(-55), deg_to_rad(15))
