extends Node3D

# WorldGenerator - genera el mapa de batalla: ciudad, ruinas, carreteras, loot.
# Se ejecuta al iniciar la escena. Bajo consumo: usa instancias simples.

@export var building_scene: PackedScene
@export var loot_scene: PackedScene
@export var map_radius: float = 1200.0

func _ready() -> void:
	_build_city()
	_build_ruins()
	_build_roads()
	_spawn_loot()

func _build_city() -> void:
	if building_scene == null:
		return
	# cuadricula de edificios con huecos (calles)
	var grid := 8
	var step := 90.0
	for x in range(grid):
		for z in range(grid):
			# dejar calles (cada 3 filas/columnas)
			if x % 3 == 1 or z % 3 == 1:
				continue
			var pos := Vector3((x - grid/2.0) * step, 0, (z - grid/2.0) * step)
			if pos.length() > map_radius:
				continue
			var b := building_scene.instantiate()
			add_child(b)
			b.global_position = pos

func _build_ruins() -> void:
	if building_scene == null:
		return
	# zona de ruinas al oeste
	for i in range(12):
		var pos := Vector3(randf_range(-map_radius*0.6, -map_radius*0.2), 0, randf_range(-map_radius*0.5, map_radius*0.5))
		var b := building_scene.instantiate()
		add_child(b)
		b.global_position = pos
		# destruir algunas ruinas al inicio
		if b.has_method("take_damage"):
			b.take_damage(9999.0)

func _build_roads() -> void:
	# carreteras simples: cajas planas oscuras
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.2, 0.2, 0.22)
	for i in range(-4, 5):
		var road := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(20, 0.1, map_radius * 2)
		road.mesh = box
		road.material_override = road_mat
		road.position = Vector3(i * 270.0, 0.05, 0)
		add_child(road)

func _spawn_loot() -> void:
	if loot_scene == null:
		return
	for i in range(60):
		var l := loot_scene.instantiate()
		var pos := Vector3(randf_range(-map_radius, map_radius), 0.5, randf_range(-map_radius, map_radius))
		add_child(l)
		l.global_position = pos
