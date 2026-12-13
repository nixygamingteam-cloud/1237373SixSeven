extends Node2D

# Temporary greybox vertical slice. Art, story canon and production content remain open.
const GROUND := 550.0
const END_X := 3600.0
const SAVE := "user://checkpoint.json"
var hero := Vector2(100, GROUND)
var speed := Vector2.ZERO
var jumps := 0
var health := 3
var facing := 1
var enemy_health := 3
var enemy_x := 1420.0
var enemy_cooldown := 0.0
var invulnerable := 0.0
var attack_time := 0.0
var checkpoint := false
var discovered := false
var finished := false
var held := {}
var hint := "Cross the hall. Beware the guardian."
var camera_x := 0.0
var buttons := {}

func _ready() -> void:
	make_ui()
	load_progress()

func make_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	row.offset_top = -110
	row.offset_bottom = -12
	row.offset_left = 20
	row.offset_right = -20
	row.add_theme_constant_override("separation", 12)
	root.add_child(row)
	for action in ["left", "right", "jump", "attack", "interact"]:
		var button := Button.new()
		button.text = {"left":"◀", "right":"▶", "jump":"JUMP", "attack":"STRIKE", "interact":"READ"}[action]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(100, 80)
		row.add_child(button)
		button.button_down.connect(func(): press_action(action))
		button.button_up.connect(func(): held[action] = false)
		buttons[action] = button

func press_action(action: String) -> void:
	held[action] = true
	if action == "jump":
		jump()
	elif action == "attack":
		attack()
	elif action == "interact":
		interact()

func jump() -> void:
	if jumps < 2 and not finished:
		speed.y = -540
		jumps += 1

func attack() -> void:
	if attack_time > 0 or finished:
		return
	attack_time = 0.35
	if enemy_health > 0 and absf(hero.x - enemy_x) < 115 and (enemy_x - hero.x) * facing > 0:
		enemy_health -= 1
		hint = "The guardian weakens." if enemy_health > 0 else "The path is clear."

func interact() -> void:
	if absf(hero.x - 2650) < 160:
		discovered = true
		hint = "The inscription: 'What was buried remembers.'"
		save_progress()
	elif hero.x > 3350 and discovered:
		finished = true
		hint = "The hall is behind you. The mystery remains."
	else:
		hint = "There is nothing to read here."

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		jump()
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_X:
			attack()
		if event.keycode == KEY_E:
			interact()

func _physics_process(delta: float) -> void:
	if finished:
		queue_redraw()
		return
	var axis := Input.get_axis("ui_left", "ui_right")
	axis += float(held.get("right", false)) - float(held.get("left", false))
	axis = clampf(axis, -1, 1)
	if axis != 0:
		facing = 1 if axis > 0 else -1
	speed.x = move_toward(speed.x, axis * 280, 1600 * delta)
	speed.y += 1200 * delta
	hero += speed * delta
	hero.x = clampf(hero.x, 30, END_X)
	if hero.y >= GROUND:
		hero.y = GROUND
		speed.y = 0
		jumps = 0
	attack_time = maxf(0, attack_time - delta)
	invulnerable = maxf(0, invulnerable - delta)
	enemy_cooldown = maxf(0, enemy_cooldown - delta)
	if enemy_health > 0:
		if absf(hero.x - enemy_x) < 300 and absf(hero.x - enemy_x) > 75:
			enemy_x += signf(hero.x - enemy_x) * 55 * delta
		if absf(hero.x - enemy_x) < 75 and hero.y > GROUND - 75 and enemy_cooldown <= 0:
			enemy_cooldown = 1.4
			damage()
	# A visible timed floor hazard; jumping across avoids it.
	if hero.x > 2050 and hero.x < 2260 and hero.y >= GROUND - 10 and int(Time.get_ticks_msec() / 1600) % 2 == 0:
		damage()
	if hero.x > 2400 and not checkpoint:
		checkpoint = true
		hint = "Checkpoint reached."
		save_progress()
	camera_x = clampf(hero.x - 420, 0, END_X - 1280)
	queue_redraw()

func damage() -> void:
	if invulnerable > 0:
		return
	health -= 1
	invulnerable = 1.1
	if health <= 0:
		hero = Vector2(2420 if checkpoint else 100, GROUND)
		speed = Vector2.ZERO
		health = 3
		jumps = 0
		hint = "Returned to the checkpoint." if checkpoint else "Returned to the entrance."

func save_progress() -> void:
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version": 1, "checkpoint": checkpoint, "discovered": discovered}))

func load_progress() -> void:
	if not FileAccess.file_exists(SAVE):
		return
	var file := FileAccess.open(SAVE, FileAccess.READ)
	if not file:
		return
	var data: Variant = JSON.parse_string(file.get_as_text())
	if data is Dictionary and data.get("version") == 1:
		checkpoint = data.get("checkpoint", false) == true
		discovered = data.get("discovered", false) == true
		if checkpoint:
			hero.x = 2420
			hint = "Checkpoint restored."

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("171e24"))
	for i in range(12):
		var x := fposmod(i * 340.0 - camera_x * 0.35, 4080.0) - 250
		draw_rect(Rect2(x, 80, 90, 470), Color("293139"))
		draw_rect(Rect2(x - 15, 120, 120, 20), Color("3d474c"))
	draw_rect(Rect2(0, GROUND, 1280, 170), Color("535c5b"))
	for i in range(60):
		var x := i * 64.0 - camera_x
		draw_line(Vector2(x, GROUND), Vector2(x, 720), Color("3d4646"), 2)
	var hazard_on := int(Time.get_ticks_msec() / 1600) % 2 == 0
	draw_rect(Rect2(2050 - camera_x, GROUND - 12, 210, 12), Color("b97553") if hazard_on else Color("68716b"))
	if checkpoint:
		draw_circle(Vector2(2420 - camera_x, GROUND - 90), 14, Color("b7c1ac"))
	draw_rect(Rect2(2630 - camera_x, GROUND - 95, 40, 95), Color("8a9182"))
	draw_rect(Rect2(3450 - camera_x, GROUND - 180, 90, 180), Color("0c1116"))
	if enemy_health > 0:
		draw_rect(Rect2(enemy_x - camera_x - 23, GROUND - 100, 46, 100), Color("806a61"))
		draw_rect(Rect2(enemy_x - camera_x - 24, GROUND - 116, 48 * enemy_health / 3.0, 5), Color("cf9d82"))
	if invulnerable <= 0 or int(invulnerable * 10) % 2 == 0:
		draw_rect(Rect2(hero.x - camera_x - 20, hero.y - 96, 40, 96), Color("c2c3b5"))
	if attack_time > 0:
		draw_line(Vector2(hero.x - camera_x, hero.y - 60), Vector2(hero.x - camera_x + facing * 90, hero.y - 60), Color("ebe1c9"), 6)
	draw_string(ThemeDB.fallback_font, Vector2(24, 35), "HEALTH: %d   |   %s" % [health, hint], HORIZONTAL_ALIGNMENT_LEFT, 1200, 20, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(24, 65), "Greybox test · Arrows / Space / X / E", HORIZONTAL_ALIGNMENT_LEFT, 1200, 16, Color("b1bab8"))
