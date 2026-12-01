extends Control

func _ready() -> void:
	$VBox/PlayButton.pressed.connect(_on_play)
	$VBox/CityButton.pressed.connect(_on_city)
	$VBox/QuitButton.pressed.connect(_on_quit)

func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_city() -> void:
	get_tree().change_scene_to_file("res://scenes/city_hub.tscn")

func _on_quit() -> void:
	get_tree().quit()
