extends Node

# Prueba automatizada de controles y HUD (corre en headless).
# Verifica:
#  1. Clic derecho (aim) apunta SIN disparar.
#  2. Clic izquierdo (fire) dispara y consume muncion.
#  3. R (reload) recarga el cargador por completo.
#  4. HUD muestra vida y muncion coherentes con el estado real.
# Sale con codigo 0 si todo pasa, 1 si algo falla.

var fails: Array[String] = []
var game: Node = null

func check(cond: bool, msg: String) -> void:
	if cond:
		print("PASS: " + msg)
	else:
		fails.append(msg)
		print("FAIL: " + msg)

func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _ready() -> void:
	game = load("res://scenes/game.tscn").instantiate()
	add_child(game)
	await _run()

func _run() -> void:
	await _frames(15)

	var player = get_tree().get_first_node_in_group("local_player")
	check(player != null, "jugador local existe")
	if player == null:
		_finish()
		return

	var weapon = player.get("weapon")
	check(weapon != null, "arma equipada (AK47)")
	var hud: Node = game.get_node_or_null("HUD") if game else null
	check(hud != null, "HUD existe")
	if hud:
		check(hud.get("health_bar") != null, "HUD: HealthBar presente")
		check(hud.get("ammo_label") != null, "HUD: AmmoLabel presente")
	if weapon == null:
		_finish()
		return

	# --- 1. clic derecho = apuntar sin disparar ---
	var ammo0: int = weapon.ammo
	Input.action_press("aim")
	await _frames(15)
	check(player.is_aiming == true, "clic derecho activa apuntado (ADS)")
	check(weapon.ammo == ammo0, "clic derecho NO dispara (ammo %d -> %d)" % [ammo0, weapon.ammo])
	if hud:
		check(hud.red_dot.visible, "HUD: punto rojo visible al apuntar")
		check(not hud.crosshair.visible, "HUD: mira circular oculta al apuntar")
	Input.action_release("aim")
	await _frames(5)
	check(player.is_aiming == false, "soltar clic derecho deja de apuntar")
	if hud:
		check(hud.crosshair.visible, "HUD: mira circular vuelve al soltar")

	# --- 2. clic izquierdo = disparar ---
	Input.action_press("fire")
	await _frames(15)  # ~0.25 s a 60 Hz -> 1-2 disparos (fire_rate 0.1)
	Input.action_release("fire")
	check(weapon.ammo < ammo0, "clic izquierdo dispara (ammo %d -> %d)" % [ammo0, weapon.ammo])

	# --- 3. R = recargar ---
	weapon.ammo = 5
	Input.action_press("reload")
	await _frames(3)
	Input.action_release("reload")
	check(weapon.is_reloading(), "R inicia la recarga")
	await get_tree().create_timer(weapon.reload_time + 0.5).timeout
	check(weapon.ammo == weapon.mag_size, "recarga completa (ammo %d == %d)" % [weapon.ammo, weapon.mag_size])

	# --- 4. HUD: vida y muncion coherentes ---
	player.take_damage(40.0)
	await _frames(5)
	if hud:
		check(is_equal_approx(float(hud.health_bar.value), float(player.health)),
			"HUD barra de vida == vida real (%.0f)" % hud.health_bar.value)
		check(hud.health_bar.value > 0.0 and hud.health_bar.value < hud.health_bar.max_value,
			"HUD barra de vida refleja el dao recibido")
		var expected := "%d / %d" % [weapon.ammo, weapon.mag_size]
		check(hud.ammo_label.text == expected,
			"HUD muestra muncion (%s)" % hud.ammo_label.text)

	_finish()

func _finish() -> void:
	if fails.is_empty():
		print("TEST_RESULT: OK (0 fallos)")
		get_tree().quit(0)
	else:
		print("TEST_RESULT: FAIL (%d fallos)" % fails.size())
		for f in fails:
			print("  - " + f)
		get_tree().quit(1)
