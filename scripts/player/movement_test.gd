extends Node2D

# Foundation smoke scene only. This is not the first level or a finished controller.
var position_on_screen := Vector2(150.0, 470.0)
var velocity := Vector2.ZERO
var jumps := 0
const FLOOR_Y := 540.0

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	velocity.x = move_toward(velocity.x, direction * 280.0, 1800.0 * delta)
	velocity.y += 1200.0 * delta
	if Input.is_action_just_pressed("ui_accept") and jumps < 2:
		velocity.y = -520.0
		jumps += 1
	position_on_screen += velocity * delta
	position_on_screen.x = clampf(position_on_screen.x, 20.0, 1260.0)
	if position_on_screen.y >= FLOOR_Y:
		position_on_screen.y = FLOOR_Y
		velocity.y = 0.0
		jumps = 0
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("20252c"))
	draw_rect(Rect2(0, FLOOR_Y, 1280, 180), Color("555c5e"))
	draw_rect(Rect2(position_on_screen + Vector2(-20, -90), Vector2(40, 90)), Color("c5c2b5"))
	draw_string(ThemeDB.fallback_font, Vector2(40, 60), "ENGINE SMOKE TEST — arrows: move, space: jump", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
