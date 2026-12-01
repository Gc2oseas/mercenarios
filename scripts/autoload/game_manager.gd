extends Node

# GameManager - singleton global de estado de partida
# Maneja: lobby, inicio cada 3 min, 100 jugadores, NPC fallback, anillo, loot

signal match_started
signal match_ended(winner_id: int)
signal player_count_changed(count: int)
signal ring_shrunk(new_radius: float)

const MAX_PLAYERS := 100
const MATCH_DURATION_SEC := 25 * 60  # 25 minutos maximo
const LOBBY_WAIT_SEC := 3 * 60       # partida inicia cada 3 min
const NPC_FILL := true              # rellenar con NPC nivel medio si faltan reales

var players: Dictionary = {}        # id -> {name, is_npc, alive}
var alive_count: int = 0
var match_time_left: float = 0.0
var ring_radius: float = 1500.0
var ring_center: Vector3 = Vector3.ZERO
var ring_target_radius: float = 1500.0
var match_running: bool = false
var lobby_timer: float = LOBBY_WAIT_SEC

# Economia hub (ciudad)
var player_money: int = 0
var player_resources: Dictionary = {"metal": 0, "cloth": 0, "meds": 0}
var plane_tickets: int = 0
var destroyed_buildings: Array[Vector3] = []

func register_destroyed(pos: Vector3) -> void:
	destroyed_buildings.append(pos)

func repair_all_buildings() -> void:
	destroyed_buildings.clear()

func _get_buildings() -> Array:
	var tree = get_tree()
	if tree:
		return tree.get_nodes_in_group("buildings")
	return []

func _process(delta: float) -> void:
	if match_running:
		match_time_left -= delta
		# anillo cierra poco a poco hasta 0 en 25 min
		ring_target_radius = 1500.0 * clamp(match_time_left / MATCH_DURATION_SEC, 0.0, 1.0)
		if ring_radius > ring_target_radius:
			ring_radius = move_toward(ring_radius, ring_target_radius, delta * 2.0)
			ring_shrunk.emit(ring_radius)
		if match_time_left <= 0.0 or alive_count <= 1:
			_end_match()
	else:
		lobby_timer -= delta
		if lobby_timer <= 0.0:
			_start_match()

func _start_match() -> void:
	match_running = true
	match_time_left = MATCH_DURATION_SEC
	ring_radius = 1500.0
	ring_target_radius = 1500.0
	# reparar edificios al inicio de partida
	repair_all_buildings()
	for b in _get_buildings():
		if is_instance_valid(b) and b.has_method("repair"):
			b.repair()
	# rellenar con NPC si faltan reales
	var real_count := 0
	for p in players.values():
		if not p.get("is_npc", true):
			real_count += 1
	if NPC_FILL and real_count < MAX_PLAYERS:
		var need := MAX_PLAYERS - players.size()
		for i in range(need):
			var id := 1000 + i
			players[id] = {"name": "NPC_%d" % id, "is_npc": true, "alive": true, "skill": "medium", "aim_assist": false}
	alive_count = players.size()
	player_count_changed.emit(alive_count)
	match_started.emit()

func _end_match() -> void:
	match_running = false
	lobby_timer = LOBBY_WAIT_SEC
	# ganador = ultimo vivo
	var winner := -1
	for id in players:
		if players[id].get("alive", false):
			winner = id
			break
	match_ended.emit(winner)
	# reset
	for id in players:
		players[id]["alive"] = true

func register_player(id: int, name: String, is_npc: bool = false) -> void:
	players[id] = {"name": name, "is_npc": is_npc, "alive": true, "skill": "medium", "aim_assist": false}
	alive_count = players.size()

func mark_dead(id: int) -> void:
	if players.has(id):
		players[id]["alive"] = false
	alive_count = 0
	for p in players.values():
		if p.get("alive", false):
			alive_count += 1
	player_count_changed.emit(alive_count)

func shrink_ring(target: float) -> void:
	ring_target_radius = target

func sell_resource(res: String, amount: int) -> int:
	if not player_resources.has(res):
		return 0
	var have: int = int(player_resources[res])
	var take: int = min(amount, have)
	player_resources[res] -= take
	var price: int = int({"metal": 5, "cloth": 3, "meds": 8}.get(res, 1))
	player_money += take * price
	return take * price

func buy_weapon(cost: int) -> bool:
	if player_money >= cost:
		player_money -= cost
		return true
	return false

func buy_plane_ticket(cost: int = 500) -> bool:
	if player_money >= cost:
		player_money -= cost
		plane_tickets += 1
		return true
	return false
