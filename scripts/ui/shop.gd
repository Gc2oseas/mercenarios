extends Control

# Shop - tienda en la ciudad: vender recursos, comprar armas, comprar tickets de avion.

func _ready() -> void:
	if has_node("VBox/SellMetal"):
		$VBox/SellMetal.pressed.connect(_on_sell_metal_pressed)
	if has_node("VBox/SellCloth"):
		$VBox/SellCloth.pressed.connect(_on_sell_cloth_pressed)
	if has_node("VBox/SellMeds"):
		$VBox/SellMeds.pressed.connect(_on_sell_meds_pressed)
	if has_node("VBox/BuyRifle"):
		$VBox/BuyRifle.pressed.connect(_on_buy_rifle_pressed)
	if has_node("VBox/BuyRPG"):
		$VBox/BuyRPG.pressed.connect(_on_buy_rpg_pressed)
	if has_node("VBox/BuyTicket"):
		$VBox/BuyTicket.pressed.connect(_on_buy_ticket_pressed)
	if has_node("VBox/BackButton"):
		$VBox/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))

@onready var money_label: Label = get_node_or_null("VBox/MoneyLabel")
@onready var metal_label: Label = get_node_or_null("VBox/MetalLabel")
@onready var cloth_label: Label = get_node_or_null("VBox/ClothLabel")
@onready var meds_label: Label = get_node_or_null("VBox/MedsLabel")

func _process(_delta: float) -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm == null:
		return
	if money_label:
		money_label.text = "Dinero: $%d" % gm.player_money
	if metal_label:
		metal_label.text = "Metal: %d" % gm.player_resources.get("metal", 0)
	if cloth_label:
		cloth_label.text = "Tela: %d" % gm.player_resources.get("cloth", 0)
	if meds_label:
		meds_label.text = "Medicina: %d" % gm.player_resources.get("meds", 0)

func _on_sell_metal_pressed() -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm:
		gm.sell_resource("metal", 10)

func _on_sell_cloth_pressed() -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm:
		gm.sell_resource("cloth", 10)

func _on_sell_meds_pressed() -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm:
		gm.sell_resource("meds", 10)

func _on_buy_rifle_pressed() -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm and gm.buy_weapon(300):
		pass # entregar rifle al jugador

func _on_buy_rpg_pressed() -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm and gm.buy_weapon(800):
		pass # entregar rpg

func _on_buy_ticket_pressed() -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm and gm.buy_plane_ticket(500):
		pass # marcar listo para entrar al campo
