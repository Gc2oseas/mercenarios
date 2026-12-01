extends Area3D

# LootSpawn - item recolectable en el campo de batalla.
# Tipos: weapon, resource, medkit, ammo.

enum Type { WEAPON, RESOURCE, MEDKIT, AMMO, TICKET }

@export var loot_type: Type = Type.RESOURCE
@export var resource_name: String = "metal"
@export var amount: int = 1
@export var weapon_scene: PackedScene

func _ready() -> void:
	add_to_group("loot")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body.has_method("collect_loot"):
		body.collect_loot(self)

func collect(collector: Node3D) -> void:
	match loot_type:
		Type.RESOURCE:
			var gm = get_node_or_null("/root/GameManager")
			if gm:
				gm.player_resources[resource_name] = gm.player_resources.get(resource_name, 0) + amount
		Type.MEDKIT:
			if collector.has_method("heal"):
				collector.heal(40.0)
		Type.TICKET:
			var gm = get_node_or_null("/root/GameManager")
			if gm:
				gm.plane_tickets += 1
		Type.WEAPON:
			pass # entregar arma al colector (implementar segun inventario)
		Type.AMMO:
			pass
	queue_free()
