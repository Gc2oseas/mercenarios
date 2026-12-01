extends Node3D

# RingZone - anillo de tormenta que cierra poco a poco.
# Daña a jugadores fuera del radio.

@export var damage_per_sec: float = 5.0
@export var center: Vector3 = Vector3.ZERO

func _process(delta: float) -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm == null:
		return
	# sincronizar radio con GameManager
	global_position = center
	scale = Vector3.ONE * gm.ring_radius

func is_inside(pos: Vector3) -> bool:
	var gm = get_node_or_null("/root/GameManager")
	if gm == null:
		return true
	return pos.distance_to(center) <= gm.ring_radius

func apply_damage_outside(players: Array, delta: float) -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm == null:
		return
	for p in players:
		if p == null or not is_instance_valid(p):
			continue
		if not is_inside(p.global_position):
			if p.has_method("take_damage"):
				p.take_damage(damage_per_sec * delta)
