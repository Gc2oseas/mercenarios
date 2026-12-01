extends CharacterBody3D

# NPCBrain - NPC de nivel medio, sin asistencia de punteria.
# Comportamiento: vaga, recolecta loot cercano, dispara si ve enemigo, huye del anillo.

@export var speed: float = 4.0
@export var detection_range: float = 40.0
@export var fire_range: float = 30.0

var health: float = 100.0
var target: Node3D = null
var state: String = "wander"  # wander, chase, flee, loot
var wander_dir: Vector3 = Vector3.FORWARD
var _wander_timer: float = 0.0
var _fire_cooldown: float = 0.0
var anim_player: AnimationPlayer = null

func _ready() -> void:
	add_to_group("players")
	anim_player = _find_anim_player(self)
	wander_dir = Vector3(randf_range(-1,1), 0, randf_range(-1,1)).normalized()

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for c in node.get_children():
		var found := _find_anim_player(c)
		if found:
			return found
	return null

func _physics_process(delta: float) -> void:
	_fire_cooldown = max(_fire_cooldown - delta, 0.0)
	# gravedad simple
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	# decidir estado
	_update_state()
	match state:
		"wander":
			_do_wander(delta)
		"chase":
			_do_chase(delta)
		"flee":
			_do_flee(delta)
		"loot":
			_do_loot(delta)
	move_and_slide()
	if anim_player:
		var moving := velocity.length() > 0.5 and is_on_floor()
		if moving and not anim_player.is_playing() and anim_player.has_animation("walk"):
			anim_player.play("walk")
		elif not moving and anim_player.is_playing():
			anim_player.stop()

func _update_state() -> void:
	var gm = get_node_or_null("/root/GameManager")
	# huir del anillo si esta fuera
	if gm and not gm_ring_inside():
		state = "flee"
		return
	# buscar enemigo cercano (sin aim assist: solo si en cono frontal)
	var nearest := _nearest_enemy()
	if nearest != null:
		var d := global_position.distance_to(nearest.global_position)
		if d <= fire_range:
			target = nearest
			state = "chase"
			return
	# loot cercano
	var loot := _nearest_loot()
	if loot != null and global_position.distance_to(loot.global_position) < 15.0:
		target = loot
		state = "loot"
		return
	target = null
	state = "wander"

func gm_ring_inside() -> bool:
	var gm = get_node_or_null("/root/GameManager")
	if gm == null:
		return true
	return global_position.distance_to(Vector3.ZERO) <= gm.ring_radius

func _nearest_enemy() -> Node3D:
	var best: Node3D = null
	var best_d := detection_range
	var _players = get_tree().get_nodes_in_group("players")
	for n in _players:
		if n == self or not is_instance_valid(n):
			continue
		var d: float = global_position.distance_to(n.global_position)
		if d < best_d:
			best_d = d
			best = n
	return best

func _nearest_loot() -> Node3D:
	var best: Node3D = null
	var best_d := 20.0
	var _loot = get_tree().get_nodes_in_group("loot")
	for n in _loot:
		if not is_instance_valid(n):
			continue
		var d: float = global_position.distance_to(n.global_position)
		if d < best_d:
			best_d = d
			best = n
	return best

func _do_wander(delta: float) -> void:
	_wander_timer -= delta
	if _wander_timer <= 0.0:
		wander_dir = Vector3(randf_range(-1,1), 0, randf_range(-1,1)).normalized()
		_wander_timer = randf_range(2.0, 5.0)
	velocity.x = wander_dir.x * speed
	velocity.z = wander_dir.z * speed

func _do_chase(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		state = "wander"
		return
	var dir := (target.global_position - global_position)
	dir.y = 0
	dir = dir.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	# disparar si en rango (sin aim assist: dispara hacia adelante)
	if global_position.distance_to(target.global_position) <= fire_range and _fire_cooldown <= 0.0:
		_fire_cooldown = 0.5
		# el disparo real lo maneja el arma; aqui solo cooldown

func _do_flee(delta: float) -> void:
	var dir := (global_position - Vector3.ZERO).normalized()
	velocity.x = dir.x * speed * 1.2
	velocity.z = dir.z * speed * 1.2

func _do_loot(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		state = "wander"
		return
	var dir := (target.global_position - global_position)
	dir.y = 0
	dir = dir.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if global_position.distance_to(target.global_position) < 1.5:
		if target.has_method("collect"):
			target.collect(self)
		target = null
		state = "wander"

func take_damage(amount: float, from_id: int = -1) -> void:
	health -= amount
	if health <= 0.0:
		die()

func die() -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm:
		gm.mark_dead(get_instance_id())
	queue_free()
