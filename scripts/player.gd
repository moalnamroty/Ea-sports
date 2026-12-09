extends CharacterBody3D

signal shot_fired
const SPEED := 6.2
const GRAVITY := 22.0
const MAX_HEALTH := 100
var health := MAX_HEALTH
var ammo := 30
var reserve_ammo := 120
var fire_cooldown := 0.0
var reload_time := 0.0
var joystick_vector := Vector2.ZERO
var shoot_requested := false
var camera_pivot: Node3D
var camera: Camera3D
var body_mesh: MeshInstance3D
var hud_ref

func _ready() -> void:
    _make_character()
    _make_camera()
    add_to_group("player")

func _make_character() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.65
    body_mesh = MeshInstance3D.new()
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.85
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.16, 0.22, 0.18)
    body_mesh.material_override = mat
    add_child(body_mesh)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _make_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.55, 0)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 2.2, 6.2)
    camera.rotation_degrees.x = -13
    camera.current = true
    camera_pivot.add_child(camera)

func _physics_process(delta: float) -> void:
    fire_cooldown = maxf(0.0, fire_cooldown - delta)
    reload_time = maxf(0.0, reload_time - delta)
    var input_dir := Vector2.ZERO
    if OS.has_feature("mobile"):
        input_dir = joystick_vector
    else:
        input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var forward := -global_transform.basis.z
    var right := global_transform.basis.x
    var direction := (right * input_dir.x + forward * -input_dir.y).normalized()
    velocity.x = direction.x * SPEED
    velocity.z = direction.z * SPEED
    if not is_on_floor():
        velocity.y -= GRAVITY * delta
    else:
        velocity.y = -0.2
    if direction.length() > 0.1:
        body_mesh.rotation.y = lerp_angle(body_mesh.rotation.y, atan2(direction.x, direction.z), delta * 10.0)
    move_and_slide()
    if shoot_requested or Input.is_action_pressed("shoot"):
        shoot()
        shoot_requested = false
    if Input.is_action_just_pressed("reload"):
        reload_weapon()

func shoot() -> void:
    if fire_cooldown > 0 or reload_time > 0:
        return
    if ammo <= 0:
        reload_weapon()
        return
    ammo -= 1
    fire_cooldown = 0.16
    shot_fired.emit()
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z * 65.0)
    var query := PhysicsRayQueryParameters3D.create(from, to)
    query.exclude = [self]
    var result := get_world_3d().direct_space_state.intersect_ray(query)
    if result and result.collider and result.collider.has_method("take_damage"):
        result.collider.take_damage(34)
    _update_hud_ammo()

func reload_weapon() -> void:
    if reload_time > 0 or ammo >= 30 or reserve_ammo <= 0:
        return
    reload_time = 1.5
    await get_tree().create_timer(1.5).timeout
    var needed := 30 - ammo
    var loaded := mini(needed, reserve_ammo)
    ammo += loaded
    reserve_ammo -= loaded
    _update_hud_ammo()

func take_damage(amount: int) -> void:
    health = max(0, health - amount)
    var main := get_parent()
    if main and main.get("hud"):
        main.hud.health_changed(health)
        if health == 0:
            main.hud.set_mission("انتهت المهمة", "لقد أُصبت. أعد المحاولة من القائمة.")
            set_physics_process(false)

func _update_hud_ammo() -> void:
    var main := get_parent()
    if main and main.get("hud"):
        main.hud.ammo_changed(ammo, reserve_ammo)
