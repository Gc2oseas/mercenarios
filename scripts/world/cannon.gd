extends Node3D

# Cannon - cañon fijo en el mapa que dispara proyectiles explosivos.
# Puede ser usado por jugadores (interactuar) para disparar a una zona.

@export var projectile_speed: float = 60.0
@export var cooldown: float = 4.0
@export var damage: float = 150.0
@export var explosion_radius: float = 12.0

var _cooldown_timer: float = 0.0
var _aim_direction: Vector3 = Vector3.FORWARD

func _process(delta: float) -> void:
	_cooldown_timer = max(_cooldown_timer - delta, 0.0)

func interact(player: Node3D) -> void:
	if _cooldown_timer > 0.0:
		return
	_cooldown_timer = cooldown
	_fire()

func _fire() -> void:
	# crear proyectil simple (esfera) que viaja y explota
	var proj := RigidBody3D.new()
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	mesh.mesh = sphere
	proj.add_child(mesh)
	var col := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.5
	col.shape = shape
	proj.add_child(col)
	proj.global_position = global_position + Vector3(0, 2, 0)
	get_tree().current_scene.add_child(proj)
	proj.linear_velocity = _aim_direction * projectile_speed
	# explotar al impactar (timer de seguridad)
	var t := get_tree().create_timer(3.0)
	t.timeout.connect(func():
		if is_instance_valid(proj):
			_explode(proj.global_position)
			proj.queue_free()
	)

func _explode(center: Vector3) -> void:
	var players = get_tree().get_nodes_in_group("players")
	for p in players:
		if p == null or not is_instance_valid(p):
			continue
		var d: float = p.global_position.distance_to(center)
		if d <= explosion_radius:
			var dmg: float = damage * (1.0 - d / explosion_radius)
			if p.has_method("take_damage"):
				p.take_damage(dmg)
	var buildings = get_tree().get_nodes_in_group("buildings")
	for b in buildings:
		if b == null or not is_instance_valid(b):
			continue
		var d: float = b.global_position.distance_to(center)
		if d <= explosion_radius * 1.5:
			if b.has_method("take_damage"):
				b.take_damage(1000.0)
