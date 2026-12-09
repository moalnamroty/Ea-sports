extends Control

var joystick_touch := -1
var joystick_knob := Vector2.ZERO

func _process(_delta: float) -> void:
    queue_redraw()

func _draw() -> void:
    var size := get_viewport_rect().size
    if size.x >= 600:
        return
    var center := Vector2(105, size.y - 115)
    draw_circle(center, 62, Color(0.05, 0.07, 0.08, 0.38))
    draw_circle(center + joystick_knob, 25, Color(0.8, 0.82, 0.78, 0.65))
    draw_circle(Vector2(size.x - 85, size.y - 105), 48, Color(0.72, 0.18, 0.12, 0.72))
    draw_string(ThemeDB.fallback_font, Vector2(size.x - 111, size.y - 99), "FIRE", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.WHITE)
    draw_circle(Vector2(size.x - 85, size.y - 220), 35, Color(0.2, 0.35, 0.5, 0.72))
    draw_string(ThemeDB.fallback_font, Vector2(size.x - 112, size.y - 215), "RELOAD", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)

func _input(event: InputEvent) -> void:
    var size := get_viewport_rect().size
    if size.x >= 600:
        return
    var center := Vector2(105, size.y - 115)
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.distance_to(center) < 90 and joystick_touch == -1:
                joystick_touch = event.index
                _set_stick(event.position, center)
            elif event.position.distance_to(Vector2(size.x - 85, size.y - 105)) < 58:
                _shoot()
            elif event.position.distance_to(Vector2(size.x - 85, size.y - 220)) < 45:
                _reload()
        elif event.index == joystick_touch:
            joystick_touch = -1
            joystick_knob = Vector2.ZERO
            _set_move(Vector2.ZERO)
    elif event is InputEventScreenDrag and event.index == joystick_touch:
        _set_stick(event.position, center)

func _set_stick(position: Vector2, center: Vector2) -> void:
    joystick_knob = (position - center).limit_length(38)
    _set_move(Vector2(joystick_knob.x / 38.0, -joystick_knob.y / 38.0))

func _set_move(value: Vector2) -> void:
    var player := get_tree().get_first_node_in_group("player")
    if player:
        player.joystick_vector = value

func _shoot() -> void:
    var player := get_tree().get_first_node_in_group("player")
    if player:
        player.shoot_requested = true

func _reload() -> void:
    var player := get_tree().get_first_node_in_group("player")
    if player:
        player.reload_weapon()
