extends CanvasLayer

# HUD - informacion de partida: vida, ammo, jugadores vivos, tiempo, anillo.
# Acceso defensivo a propiedades: nunca asume que existen (evita errores en runtime).

@onready var health_bar: ProgressBar = get_node_or_null("HealthBar")
@onready var ammo_label: Label = get_node_or_null("AmmoLabel")
@onready var players_label: Label = get_node_or_null("PlayersLabel")
@onready var time_label: Label = get_node_or_null("TimeLabel")
@onready var money_label: Label = get_node_or_null("MoneyLabel")
@onready var crosshair: TextureRect = get_node_or_null("Crosshair")
@onready var red_dot: TextureRect = get_node_or_null("RedDot")

func _process(_delta: float) -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm == null:
		return
	if players_label:
		players_label.text = "Vivos: %d" % int(gm.get("alive_count"))
	if time_label:
		var left := float(gm.get("match_time_left"))
		var m := int(left) / 60
		var s := int(left) % 60
		time_label.text = "%02d:%02d" % [m, s]
	if money_label:
		money_label.text = "$ %d" % int(gm.get("player_money"))
	# jugador local
	var p := get_tree().get_first_node_in_group("local_player")
	if p == null:
		return
	# vida del jugador local (barra + porcentaje)
	if health_bar:
		var max_hp := _num(p.get("max_health"), 100.0)
		var hp := _num(p.get("health"), max_hp)
		health_bar.max_value = max_hp
		health_bar.value = clamp(hp, 0.0, max_hp)
	# mira: circular al caminar, punto rojo al apuntar
	var aiming := _num(p.get("is_aiming"), 0.0) != 0.0
	if crosshair:
		crosshair.visible = not aiming
	if red_dot:
		red_dot.visible = aiming
	# municion del arma
	if ammo_label:
		var w = p.get("weapon")
		if w != null:
			ammo_label.text = "%d / %d" % [int(w.get("ammo")), int(w.get("mag_size"))]
		else:
			ammo_label.text = "-- / --"

func _num(v, default_value: float) -> float:
	return float(v) if v != null else default_value

func set_ammo(current: int, maxv: int) -> void:
	if ammo_label:
		ammo_label.text = "%d / %d" % [current, maxv]
