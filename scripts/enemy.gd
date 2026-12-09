extends CharacterBody3D

signal died
var player: Node3D
var health := 100
var attack_timer := 0.0
var move_speed := 2.2
var body_mesh: MeshInstance3D

func _ready() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.7
    body_mesh = MeshInstance3D.new()
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.85
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.28, 0.12, 0.10)
    body_mesh.material_override = mat
    add_child(body_mesh)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(player):
        return
    attack_timer -= delta
    var offset := player.global_position - global_position
    var distance := offset.length()
    if distance > 2.0 and distance < 24.0:
        var direction := offset.normalized()
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        body_mesh.rotation.y = atan2(direction.x, direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed)
        velocity.z = move_toward(velocity.z, 0.0, move_speed)
    if not is_on_floor():
        velocity.y -= 22.0 * delta
    else:
        velocity.y = -0.2
    move_and_slide()
    if distance <= 2.1 and attack_timer <= 0:
        attack_timer = 1.1
        if player.has_method("take_damage"):
            player.take_damage(8)

func take_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        died.emit()
        queue_free()
