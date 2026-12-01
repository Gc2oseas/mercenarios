extends Node3D

# Weapon - arma basica. Disparo por raycast (bajo costo) para bajo rendimiento.
# Soporta: rifle, shotgun, rpg (explosivo que destruye edificios).
# Incluye sonidos de disparo, recarga y dry-fire via AudioManager.

enum Type { RIFLE, SHOTGUN, RPG, PISTOL }

@export var weapon_type: Type = Type.RIFLE
@export var damage: float = 25.0
@export var fire_rate: float = 0.12
@export var mag_size: int = 30
@export var reload_time: float = 2.0
@export var range_m: float = 200.0
@export var explosive: bool = false
@export var explosion_radius: float = 6.0

# --- sonidos (se cargan una sola vez) ---
const SFX_RIFLE := [
	preload("res://assets/sounds/carbine-1.ogg"),
	preload("res://assets/sounds/carbine-2.ogg"),
	preload("res://assets/sounds/carbine-3.ogg"),
]
const SFX_SHOTGUN := preload("res://assets/sounds/shotgun.ogg")
const SFX_SNIPER := preload("res://assets/sounds/marksman.ogg")
const SFX_DRY := preload("res://assets/sounds/dry.ogg")
const SFX_RELOAD_IN := preload("res://assets/sounds/mag-in.ogg")
const SFX_RELOAD_BOLT := preload("res://assets/sounds/bolt.ogg")
const SFX_IMPACT_WALL := preload("res://assets/sounds/impact-wall-1.ogg")
const SFX_IMPACT_BODY := preload("res://assets/sounds/impact-body-1.ogg")

var ammo: int = mag_size
var _cooldown: float = 0.0
var _reloading: bool = false
var _reload_timer: float = 0.0
var _reload_played_bolt := false
var anim_player: AnimationPlayer = null

@onready var ray: RayCast3D = get_node_or_null("RayCast3D")
@onready var muzzle: Node3D = get_node_or_null("Muzzle")

func _ready() -> void:
	anim_player = _find_anim(self)

func _find_anim(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for c in node.get_children():
		var f := _find_anim(c)
		if f:
			return f
	return null

func _process(delta: float) -> void:
	_cooldown = max(_cooldown - delta, 0.0)
	if _reloading:
		_reload_timer -= delta
		if not _reload_played_bolt and _reload_timer <= reload_time * 0.55:
			# mitad de la recarga: ruido de cerrojo
			_reload_played_bolt = true
			_play_sfx(SFX_RELOAD_BOLT, randf_range(0.95, 1.05))
		if _reload_timer <= 0.0:
			ammo = mag_size
			_reloading = false

func try_fire(origin: Vector3, direction: Vector3) -> bool:
	if _reloading or _cooldown > 0.0:
		return false
	if ammo <= 0:
		# sin munición: sonido de gatillo vacío
		if _cooldown <= 0.0:
			_cooldown = fire_rate
			_play_sfx(SFX_DRY, randf_range(0.95, 1.05))
		return false
	_cooldown = fire_rate
	ammo -= 1
	if anim_player and anim_player.has_animation("shoot"):
		anim_player.play("shoot")
	_play_fire_sound()
	_do_shot(origin, direction)
	return true

func _play_fire_sound() -> void:
	match weapon_type:
		Type.SHOTGUN:
			_play_sfx(SFX_SHOTGUN, randf_range(0.95, 1.05))
		Type.RPG:
			_play_sfx(SFX_SNIPER, randf_range(0.9, 1.0))
		_:
			# rifle / pistol: variación aleatoria para que no suene mecánico
			_play_sfx(SFX_RIFLE[randi() % SFX_RIFLE.size()], randf_range(0.92, 1.08))

func _play_sfx(stream: AudioStream, pitch: float = 1.0) -> void:
	var am = get_node_or_null("/root/AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(stream, pitch)

func _do_shot(origin: Vector3, direction: Vector3) -> void:
	var space := get_world_3d().direct_space_state
	var to := origin + direction * range_m
	var query := PhysicsRayQueryParameters3D.create(origin, to)
	query.collide_with_areas = false
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return
	var col = hit.collider
	# sonido de impacto según material
	if col and col.is_in_group("buildings"):
		_play_sfx(SFX_IMPACT_WALL, randf_range(0.9, 1.1))
	elif col and col.has_method("take_damage"):
		_play_sfx(SFX_IMPACT_BODY, randf_range(0.9, 1.1))
	# daño a jugador/NPC
	if col and col.has_method("take_damage"):
		col.take_damage(damage)
	# explosivo (RPG): área de daño + destrucción
	if explosive:
		_explode(hit.position)

func _explode(center: Vector3) -> void:
	# dañar jugadores cercanos
	var players = get_tree().get_nodes_in_group("players")
	for p in players:
		if p == null or not is_instance_valid(p):
			continue
		var d: float = p.global_position.distance_to(center)
		if d <= explosion_radius:
			var dmg: float = damage * (1.0 - d / explosion_radius)
			if p.has_method("take_damage"):
				p.take_damage(dmg)
	# destruir edificios cercanos
	var buildings = get_tree().get_nodes_in_group("buildings")
	for b in buildings:
		if b == null or not is_instance_valid(b):
			continue
		var d: float = b.global_position.distance_to(center)
		if d <= explosion_radius * 1.5:
			if b.has_method("take_damage"):
				b.take_damage(1000.0)

func reload() -> void:
	if _reloading or ammo == mag_size:
		return
	_reloading = true
	_reload_timer = reload_time
	_reload_played_bolt = false
	_play_sfx(SFX_RELOAD_IN, randf_range(0.95, 1.05))

func is_reloading() -> bool:
	return _reloading
