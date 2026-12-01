extends CharacterBody3D

# Player - controlador FPS/tercera persona optimizado
# WASD mover, mouse mirar, click izq disparar, click der apuntar (ADS)

@export var speed: float = 5.0
@export var sprint_speed: float = 7.5
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var max_health: float = 100.0

var health: float = max_health
var gravity: float = 9.8
var camera_pivot: Node3D
var camera: Camera3D
var _yaw: float = 0.0
var _pitch: float = 0.0
var is_aiming: bool = false
var weapon: Node3D = null
var anim_player: AnimationPlayer = null
# Movilidad reutilizada de Flying-Mech-Controller / Godot-Engine-FPS
@export var acceleration: float = 14.0
@export var deceleration: float = 10.0
@export var dash_speed: float = 30.0
var dash_time: float = 0.0
var dash_cooldown: float = 0.0
var shake: float = 0.0

func _ready() -> void:
	camera_pivot = get_node_or_null("CameraPivot")
	camera = get_node_or_null("CameraPivot/Camera3D")
	weapon = get_node_or_null("CameraPivot/WeaponMount/Weapon")
	anim_player = _find_anim_player(self)
	# garantizar grupos (el HUD los usa para localizar al jugador local)
	add_to_group("local_player")
	add_to_group("players")
	if camera:
		camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for c in node.get_children():
		var found := _find_anim_player(c)
		if found:
			return found
	return null

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := mouse_sensitivity * (0.5 if is_aiming else 1.0)
		_yaw -= event.relative.x * sens
		_pitch -= event.relative.y * sens
		# limitar inclinacion: impedir que la camara baje por debajo del personaje
		_pitch = clamp(_pitch, -1.2, 0.2)
		rotation.y = _yaw
		if camera_pivot:
			camera_pivot.rotation.x = _pitch

func _physics_process(delta: float) -> void:
	# apuntar (click derecho)
	is_aiming = Input.is_action_pressed("aim")
	if camera:
		camera.fov = lerp(camera.fov, 40.0 if is_aiming else 60.0, delta * 10.0)
		# suelo duro: la camara nunca baja del torso del jugador
		var min_y := global_position.y + 0.8
		if camera.global_position.y < min_y:
			camera.global_position.y = min_y
	# gravedad
	if not is_on_floor():
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var cur_speed := sprint_speed if Input.is_action_pressed("sprint") else speed
	if is_aiming:
		cur_speed *= 0.5
	if Input.is_action_pressed("crouch"):
		cur_speed *= 0.5
	# dash (Q) - movilidad tipo mech
	dash_cooldown = max(dash_cooldown - delta, 0.0)
	if Input.is_action_just_pressed("dash") and dash_cooldown <= 0.0 and dir != Vector3.ZERO:
		dash_time = 0.2
		dash_cooldown = 1.5
	if dash_time > 0.0:
		dash_time -= delta
		cur_speed = dash_speed
	# aceleracion / desaceleracion suave
	if dir != Vector3.ZERO:
		velocity.x = move_toward(velocity.x, dir.x * cur_speed, acceleration * delta * 10.0)
		velocity.z = move_toward(velocity.z, dir.z * cur_speed, acceleration * delta * 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration * delta * 10.0)
		velocity.z = move_toward(velocity.z, 0, deceleration * delta * 10.0)
	move_and_slide()
	# shake de camara al disparar
	if shake > 0.0:
		camera.rotation.z = randf_range(-shake, shake)
		shake = max(shake - delta * 0.15, 0.0)
	else:
		camera.rotation.z = 0.0
	# animacion de caminar
	if anim_player:
		var moving := dir != Vector3.ZERO and is_on_floor()
		if moving and not anim_player.is_playing() and anim_player.has_animation("walk"):
			anim_player.play("walk")
		elif not moving and anim_player.is_playing():
			anim_player.stop()
	# recarga (R)
	if weapon and Input.is_action_just_pressed("reload"):
		weapon.reload()
	# disparo SOLO con click izquierdo; el click derecho solo apunta (ADS)
	if weapon and Input.is_action_pressed("fire"):
		var origin := camera.global_position if camera else global_position
		var shot_dir := -camera.global_transform.basis.z if camera else -global_transform.basis.z
		weapon.try_fire(origin, shot_dir)
		shake = 0.012

func take_damage(amount: float, from_id: int = -1) -> void:
	health -= amount
	if health <= 0.0:
		health = 0.0
		die(from_id)

func die(killer_id: int) -> void:
	var gm = get_node_or_null("/root/GameManager")
	if gm:
		gm.mark_dead(get_instance_id())
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_physics_process(false)
	visible = false

func heal(amount: float) -> void:
	health = min(health + amount, max_health)
