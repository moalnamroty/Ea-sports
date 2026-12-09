extends CanvasLayer

var mission_label: Label
var objective_label: Label
var health_label: Label
var ammo_label: Label
var intel_label: Label
var message_label: Label
var joystick_origin := Vector2(120, 0)
var joystick_touch := -1
var joystick_center := Vector2.ZERO
var joystick_knob := Vector2.ZERO
var fire_button_rect := Rect2()
var reload_button_rect := Rect2()
var player_node

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    mission_label = _label(root, "SHADOW FRONT  •  الفصل الأول", Vector2(24, 18), 25, Color(0.95, 0.78, 0.36))
    objective_label = _label(root, "اعثر على جهاز المعلومات", Vector2(24, 54), 17, Color.WHITE)
    health_label = _label(root, "الصحة: 100", Vector2(24, 91), 17, Color(0.6, 0.95, 0.68))
    ammo_label = _label(root, "30 / 120", Vector2(0, 22), 22, Color.WHITE)
    ammo_label.anchor_left = 1
    ammo_label.anchor_right = 1
    ammo_label.offset_left = -190
    ammo_label.offset_right = -24
    intel_label = _label(root, "المعلومات: غير مؤمنة", Vector2(24, 125), 16, Color(0.65, 0.85, 0.9))
    message_label = _label(root, "", Vector2(0, 110), 22, Color(1, 0.83, 0.42))
    message_label.anchor_left = 0.25
    message_label.anchor_right = 0.75
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message_label.visible = false
    var touch_overlay := Control.new()
    touch_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    touch_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    touch_overlay.set_script(load("res://scripts/touch_overlay.gd"))
    add_child(touch_overlay)

func _label(parent: Control, value: String, pos: Vector2, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = value
    label.position = pos
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    parent.add_child(label)
    return label

func set_mission(title: String, objective: String) -> void:
    if mission_label:
        mission_label.text = title
        objective_label.text = objective

func health_changed(value: int) -> void:
    if health_label:
        health_label.text = "الصحة: %d" % value

func ammo_changed(current: int, reserve: int) -> void:
    if ammo_label:
        ammo_label.text = "%d / %d" % [current, reserve]

func intel_changed(found: bool) -> void:
    if intel_label:
        intel_label.text = "المعلومات: %s" % ("مؤمنة" if found else "غير مؤمنة")

func extraction_changed(_ready: bool) -> void:
    pass

func show_message(value: String) -> void:
    message_label.text = value
    message_label.visible = true
    await get_tree().create_timer(3.0).timeout
    if is_instance_valid(message_label):
        message_label.visible = false
