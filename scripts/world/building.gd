extends StaticBody3D

# Building - edificio destructible.
# Recibe daño; al llegar a 0 se rompe: se oculta la malla intacta y se
# activan piezas de escombro. La destruccion persiste durante la partida.

@export var max_health: float = 200.0
@export var is_ruins: bool = false

var health: float = max_health
var destroyed: bool = false

@onready var intact_mesh: Node3D = get_node_or_null("IntactMesh")
@onready var ruined_mesh: Node3D = get_node_or_null("RuinedMesh")
@onready var debris: Node3D = get_node_or_null("Debris")

func _ready() -> void:
	health = max_health
	if is_ruins:
		_make_ruined()

func take_damage(amount: float) -> void:
	if destroyed:
		return
	health -= amount
	if health <= 0.0:
		destroy()

func destroy() -> void:
	destroyed = true
	if intact_mesh:
		intact_mesh.visible = false
	if ruined_mesh:
		ruined_mesh.visible = true
	if debris:
		debris.visible = true
		# activar fisica simple en escombros
		for c in debris.get_children():
			if c is RigidBody3D:
				c.freeze = false
	# notificar al GameManager (persistencia durante partida)
	var gm = get_node_or_null("/root/GameManager")
	if gm and gm.has_method("register_destroyed"):
		gm.register_destroyed(global_position)

func _make_ruined() -> void:
	destroyed = true
	if intact_mesh:
		intact_mesh.visible = false
	if ruined_mesh:
		ruined_mesh.visible = true
	if debris:
		debris.visible = true

func repair() -> void:
	# al inicio de partida se repara
	destroyed = false
	health = max_health
	if intact_mesh:
		intact_mesh.visible = true
	if ruined_mesh:
		ruined_mesh.visible = false
	if debris:
		debris.visible = false
