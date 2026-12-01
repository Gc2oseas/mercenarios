extends CanvasLayer

# HUD - informacion de partida: vida, ammo, jugadores vivos, tiempo, anillo.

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
		players_label.text = "Vivos: %d" % gm.alive_count
	if time_label:
		var m := int(gm.match_time_left) / 60
		var s := int(gm.match_time_left) % 60
		time_label.text = "%02d:%02d" % [m, s]
	if money_label:
		money_label.text = "$ %d" % gm.player_money
	# vida del jugador local
	var p := get_tree().get_first_node_in_group("local_player")
	if p and health_bar:
		health_bar.value = p.health if p.has("health") else 100.0
	# mira: circular al caminar, punto rojo al apuntar
	if p:
		var aiming := false
		if p.has("is_aiming"):
			aiming = p.is_aiming
		if crosshair:
			crosshair.visible = not aiming
		if red_dot:
			red_dot.visible = aiming
	# municion del arma
	if p and ammo_label:
		var w = p.get("weapon")
		if w != null:
			ammo_label.text = "%d / %d" % [w.ammo, w.mag_size]

func set_ammo(current: int, maxv: int) -> void:
	if ammo_label:
		ammo_label.text = "%d / %d" % [current, maxv]
