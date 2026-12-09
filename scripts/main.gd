extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const HUDScript = preload("res://scripts/hud.gd")

var player
var hud
var enemies_left := 0
var intel_collected := false
var mission_complete := false
var extraction: Area3D

func _ready() -> void:
    _build_world()
    player = CharacterBody3D.new()
    player.set_script(PlayerScript)
    player.name = "Player"
    add_child(player)
    player.position = Vector3(0, 1.1, 8)
    player.shot_fired.connect(_on_player_shot)
    _spawn_enemies()
    _build_objective()
    hud = CanvasLayer.new()
    hud.set_script(HUDScript)
    add_child(hud)
    hud.set_mission("الفصل الأول: صدى الرماد", "اعثر على جهاز المعلومات ثم توجه إلى نقطة الإخلاء.")
    hud.health_changed(100)
    hud.ammo_changed(30, 120)
    hud.intel_changed(false)
    hud.extraction_changed(false)

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.48, 0.52, 0.58)
    environment.ambient_light_energy = 0.65
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = environment
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)

    _box("Ground", Vector3(0, -0.35, 0), Vector3(70, 0.7, 70), Color(0.24, 0.25, 0.22))
    # Broken walls and cover make a small playable combat lane.
    _box("Wall_A", Vector3(-7, 1.5, -3), Vector3(1, 3, 13), Color(0.34, 0.33, 0.29))
    _box("Wall_B", Vector3(7, 1.4, -7), Vector3(1, 2.8, 15), Color(0.31, 0.32, 0.30))
    _box("Ruined_Building", Vector3(0, 2, -15), Vector3(12, 4, 1), Color(0.29, 0.30, 0.29))
    _box("Cover_1", Vector3(-3, 0.7, 0), Vector3(3, 1.4, 1.2), Color(0.38, 0.35, 0.29))
    _box("Cover_2", Vector3(4, 0.65, -11), Vector3(3, 1.3, 1.2), Color(0.35, 0.34, 0.30))
    _box("Concrete_Block", Vector3(0, 0.55, -5), Vector3(2.4, 1.1, 2), Color(0.42, 0.41, 0.37))

    for i in range(18):
        var x := float((i * 7) % 29) - 14.0
        var z := -float((i * 11) % 34) - 2.0
        if abs(x) > 8.0:
            _box("Debris_%02d" % i, Vector3(x, 0.25, z), Vector3(0.7 + float(i % 3) * 0.3, 0.5, 0.8), Color(0.30, 0.29, 0.26))

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh := MeshInstance3D.new()
    var shape_mesh := BoxMesh.new()
    shape_mesh.size = size
    mesh.mesh = shape_mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.95
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    return body

func _spawn_enemies() -> void:
    var positions := [Vector3(-4, 1, -9), Vector3(4, 1, -17), Vector3(-2, 1, -22), Vector3(5, 1, -3)]
    for i in positions.size():
        var enemy := CharacterBody3D.new()
        enemy.set_script(EnemyScript)
        enemy.name = "Hostile_%02d" % (i + 1)
        add_child(enemy)
        enemy.position = positions[i]
        enemy.player = player
        enemy.died.connect(_on_enemy_died)
        enemies_left += 1

func _build_objective() -> void:
    var intel := Area3D.new()
    intel.name = "IntelDevice"
    intel.position = Vector3(0, 0.8, -19)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.7, 0.45, 0.5)
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.1, 0.8, 0.55)
    mat.emission_enabled = true
    mat.emission = Color(0.05, 0.6, 0.35)
    mesh.material_override = mat
    intel.add_child(mesh)
    var shape_node := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 1.6
    shape_node.shape = sphere
    intel.add_child(shape_node)
    intel.body_entered.connect(_on_intel_entered)
    add_child(intel)

    extraction = Area3D.new()
    extraction.name = "ExtractionZone"
    extraction.position = Vector3(0, 0.4, -28)
    var ring := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 2.2
    cylinder.bottom_radius = 2.2
    cylinder.height = 0.12
    ring.mesh = cylinder
    var ring_mat := StandardMaterial3D.new()
    ring_mat.albedo_color = Color(0.9, 0.62, 0.12)
    ring_mat.emission_enabled = true
    ring_mat.emission = Color(0.5, 0.22, 0.02)
    ring.material_override = ring_mat
    extraction.add_child(ring)
    var ext_shape_node := CollisionShape3D.new()
    var ext_shape := CylinderShape3D.new()
    ext_shape.radius = 2.3
    ext_shape.height = 2.0
    ext_shape_node.shape = ext_shape
    extraction.add_child(ext_shape_node)
    extraction.body_entered.connect(_on_extraction_entered)
    add_child(extraction)

func _on_intel_entered(body: Node3D) -> void:
    if body == player and not intel_collected:
        intel_collected = true
        hud.intel_changed(true)
        hud.set_mission("تم تأمين المعلومات", "توجه إلى منطقة الإخلاء الصفراء.")
        hud.show_message("تم العثور على جهاز المعلومات")

func _on_extraction_entered(body: Node3D) -> void:
    if body == player and intel_collected and enemies_left == 0 and not mission_complete:
        mission_complete = true
        hud.set_mission("اكتملت المهمة", "نجحت في إخراج المعلومات. الفصل التالي قريباً.")
        hud.show_message("انتصار — المهمة مكتملة")
        player.set_physics_process(false)

func _on_enemy_died() -> void:
    enemies_left = max(0, enemies_left - 1)
    if enemies_left == 0:
        hud.show_message("تم تحييد جميع التهديدات — تحرك إلى الإخلاء")

func _on_player_shot() -> void:
    pass
      
