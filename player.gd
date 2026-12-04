extends CharacterBody2D

signal hearts_changed(current: int, maximum: int)

const SPEED := 220.0
const GRAVITY := 1400.0
const MAX_FALL := 900.0
const BOUNCE := 650.0
const BOUNCE_HIGH := 820.0
const AIR_JUMP := 620.0
const TIMING_WINDOW := 0.15
const DEATH_Y := 1200.0

const BULLET_SCENE := preload("res://bullet.tscn")
const SPARK_SCENE := preload("res://spark.tscn")
const DUST_SCENE := preload("res://dust.tscn")
const PUFF := preload("res://sprites/puff.png")
const FIRE_GAP := 0.2
const RECOIL := 120.0

const HAT_TEX := preload("res://sprites/ronin_hat.png")
const HEAD_TEX := preload("res://sprites/ronin_head.png")
const TORSO_TEX := preload("res://sprites/ronin_torso.png")
const TORSO_GOLD_TEX := preload("res://sprites/ronin_torso_gold.png")
const CLOAK_TEX := preload("res://sprites/ronin_cloak.png")
const ARM_TEX := preload("res://sprites/ronin_arm.png")
const LEG_TEX := preload("res://sprites/ronin_leg.png")
const SWORDARM_TEX := preload("res://sprites/ronin_swordarm.png")
const SWORDARM_GOLD_TEX := preload("res://sprites/ronin_swordarm_gold.png")
const ARC_TEX := preload("res://sprites/slash_arc.png")
const WAVE_TEX := preload("res://sprites/sword_wave.png")
const HALO_TEX := preload("res://sprites/halo.png")
const SLASH_GAP := 0.28
const BURST_SIZE := 3
const BURST_COOLDOWN := 3.0

const HIT_PAUSE := 0.3
const RESTART_DELAY := 0.5

var has_key := false
var big_bounce_timer := 0.0
var air_jump_used := false
var fire_cooldown := 0.0
var dead := false
var trauma := 0.0
var was_airborne := false
var trail_time := 0.0
var light: PointLight2D
var aura_light: PointLight2D
var blast_charge := 0.0
var blast_ready := false
var knight := false
var slash_cooldown := 0.0
var burst_left := BURST_SIZE
var burst_timer := 0.0
var boss_hearts := 0
var boss_max_hearts := 0
var heart_invuln := 0.0
var lunge := 0.0
var sword_pivot: Node2D
var swing_tween: Tween
var ribbon: Line2D
var ribbon_pts: Array = []
var rig: Node2D
var leg_front: Node2D
var leg_back: Node2D
var arm_back: Node2D
var cloak_pivot: Node2D
var hat_sprite: Sprite2D
var facing := 1.0
var anim_phase := 0.0

@onready var gun: Node2D = $Gun
@onready var sprite: Sprite2D = $Sprite2D
@onready var sprite_scale: Vector2 = sprite.scale
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	add_to_group("player")

	light = PointLight2D.new()
	light.texture = PUFF
	light.texture_scale = 3.0
	light.energy = 0.0
	light.color = Color(1, 0.85, 0.6)
	add_child(light)

	if Game.total_embers() >= 18:
		sprite.modulate = Color(1.45, 0.85, 0.4)
		add_flame()
		aura_light = PointLight2D.new()
		aura_light.name = "AuraLight"
		aura_light.texture = PUFF
		aura_light.texture_scale = 3.0
		aura_light.energy = 1.1
		aura_light.color = Color(1.0, 0.8, 0.35)
		add_child(aura_light)
	elif Game.total_embers() >= 9:
		sprite.modulate = Color(1.35, 1.12, 0.45)
	if Game.hard_mode and Game.total_embers() < 9:
		sprite.modulate = Color(1.35, 0.62, 0.55)

	sprite.scale = Vector2.ZERO
	create_tween().tween_property(sprite, "scale", sprite_scale, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func add_flame() -> void:
	var flame := CPUParticles2D.new()
	flame.amount = 18
	flame.lifetime = 0.55
	flame.local_coords = false
	flame.direction = Vector2(0, -1)
	flame.spread = 35.0
	flame.gravity = Vector2(0, -30)
	flame.initial_velocity_min = 40.0
	flame.initial_velocity_max = 85.0
	flame.scale_amount_min = 0.25
	flame.scale_amount_max = 0.5
	flame.color = Color(1, 0.6, 0.25, 0.8)
	flame.texture = PUFF
	add_child(flame)

func become_knight() -> void:
	if knight:
		return
	knight = true
	var gold := Game.total_embers() >= 18
	sprite.hide()
	gun.hide()
	var knight_light := PointLight2D.new()
	knight_light.name = "KnightLight"
	knight_light.texture = PUFF
	knight_light.texture_scale = 2.6
	knight_light.energy = 0.75
	knight_light.color = Color(0.8, 0.87, 1.0)
	add_child(knight_light)
	build_ronin(gold)
	sword_pivot = Node2D.new()
	sword_pivot.name = "SwordPivot"
	sword_pivot.position = Vector2(8, -20)
	sword_pivot.rotation = gun.rotation + 0.85
	add_child(sword_pivot)
	var sword := Sprite2D.new()
	sword.texture = SWORDARM_GOLD_TEX if gold else SWORDARM_TEX
	sword.position = Vector2(58, 0)
	sword.scale = Vector2(1.3, 1.0)
	sword.scale = Vector2(0.5, 0.5)
	sword_pivot.add_child(sword)
	build_ribbon()
	var burst := CPUParticles2D.new()
	burst.amount = 26
	burst.lifetime = 0.6
	burst.one_shot = true
	burst.explosiveness = 0.95
	burst.direction = Vector2(0, -1)
	burst.spread = 180.0
	burst.gravity = Vector2(0, 120)
	burst.initial_velocity_min = 60.0
	burst.initial_velocity_max = 190.0
	burst.scale_amount_min = 0.18
	burst.scale_amount_max = 0.4
	burst.color = Color(0.85, 0.88, 0.95, 0.95)
	burst.texture = PUFF
	burst.z_index = 3
	add_child(burst)
	burst.finished.connect(burst.queue_free)
	var ring := Sprite2D.new()
	ring.texture = HALO_TEX
	ring.modulate = Color(0.9, 0.15, 0.2, 0.85)
	ring.scale = Vector2(0.4, 0.4)
	ring.z_index = 3
	add_child(ring)
	var tw := ring.create_tween().set_parallel()
	tw.tween_property(ring, "scale", Vector2(3.4, 3.4), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "modulate:a", 0.0, 0.4)
	tw.chain().tween_callback(ring.queue_free)
	Sfx.play("boom")
	add_trauma(0.18)

func build_ribbon() -> void:
	ribbon = Line2D.new()
	ribbon.name = "Ribbon"
	ribbon.width = 7.0
	ribbon.default_color = Color(0.82, 0.1, 0.16)
	ribbon.joint_mode = Line2D.LINE_JOINT_ROUND
	ribbon.begin_cap_mode = Line2D.LINE_CAP_ROUND
	ribbon.end_cap_mode = Line2D.LINE_CAP_ROUND
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1.0))
	curve.add_point(Vector2(1, 0.2))
	ribbon.width_curve = curve
	add_child(ribbon)
	ribbon_pts.clear()
	for i in 9:
		ribbon_pts.append(Vector2(-10 - i * 9, -18))
	ribbon.points = PackedVector2Array(ribbon_pts)

func update_ribbon(delta: float) -> void:
	if ribbon == null or ribbon_pts.is_empty():
		return
	var aim := get_global_mouse_position() - global_position
	var back := -1.0
	if absf(aim.x) > 4.0:
		back = -signf(aim.x)
	elif absf(velocity.x) > 4.0:
		back = -signf(velocity.x)
	ribbon_pts[0] = Vector2(back * 10.0, -19.0)
	var stream := clampf(velocity.length() / 320.0, 0.0, 1.0)
	var t := Time.get_ticks_msec() * 0.006
	for i in range(1, ribbon_pts.size()):
		var p: Vector2 = ribbon_pts[i]
		var target: Vector2 = ribbon_pts[i - 1]
		var away := p - target
		if away.length() < 0.01:
			away = Vector2(back, 0.3)
		p = target + away.normalized() * 9.0
		p.y += (1.0 - stream) * 30.0 * delta * float(i)
		p.x -= velocity.x * 0.05 * stream * float(i) / 8.0
		p.x += sin(t + float(i) * 0.9) * 6.0 * delta * (1.0 - stream * 0.6)
		ribbon_pts[i] = p
	ribbon.points = PackedVector2Array(ribbon_pts)

func build_ronin(gold: bool) -> void:
	rig = Node2D.new()
	rig.name = "RoninRig"
	add_child(rig)
	cloak_pivot = Node2D.new()
	cloak_pivot.name = "CloakPivot"
	cloak_pivot.position = Vector2(-2, -16)
	rig.add_child(cloak_pivot)
	var cloak := Sprite2D.new()
	cloak.name = "Cloak"
	cloak.texture = CLOAK_TEX
	cloak.position = Vector2(0, 15)
	cloak.scale = Vector2(0.5, 0.5)
	cloak.z_index = -1
	cloak_pivot.add_child(cloak)
	leg_back = Node2D.new()
	leg_back.name = "LegBack"
	leg_back.position = Vector2(-5, 1)
	rig.add_child(leg_back)
	var lb := Sprite2D.new()
	lb.texture = LEG_TEX
	lb.position = Vector2(0, 10)
	lb.scale = Vector2(0.5, 0.5)
	leg_back.add_child(lb)
	leg_front = Node2D.new()
	leg_front.name = "LegFront"
	leg_front.position = Vector2(5, 1)
	rig.add_child(leg_front)
	var lf := Sprite2D.new()
	lf.texture = LEG_TEX
	lf.position = Vector2(0, 10)
	lf.scale = Vector2(0.5, 0.5)
	leg_front.add_child(lf)
	arm_back = Node2D.new()
	arm_back.name = "ArmBack"
	arm_back.position = Vector2(-9, -22)
	rig.add_child(arm_back)
	var ab := Sprite2D.new()
	ab.texture = ARM_TEX
	ab.position = Vector2(0, 8)
	ab.scale = Vector2(0.5, 0.5)
	arm_back.add_child(ab)
	var torso := Sprite2D.new()
	torso.name = "Torso"
	torso.texture = TORSO_GOLD_TEX if gold else TORSO_TEX
	torso.position = Vector2(0, -11)
	torso.scale = Vector2(0.5, 0.5)
	rig.add_child(torso)
	var head := Sprite2D.new()
	head.name = "Head"
	head.texture = HEAD_TEX
	head.position = Vector2(0, -28)
	head.scale = Vector2(0.5, 0.5)
	rig.add_child(head)
	hat_sprite = Sprite2D.new()
	hat_sprite.name = "Hat"
	hat_sprite.texture = HAT_TEX
	hat_sprite.position = Vector2(0, -34)
	hat_sprite.scale = Vector2(0.5, 0.5)
	rig.add_child(hat_sprite)

func update_ronin(delta: float) -> void:
	if rig == null:
		return
	var aim := get_global_mouse_position() - global_position
	if absf(aim.x) > 4.0:
		facing = signf(aim.x)
	rig.scale.x = facing
	if sword_pivot:
		sword_pivot.position = Vector2(8.0 * facing, -20)
	var speed := velocity.length()
	anim_phase += delta * (9.0 + speed * 0.02)
	var air := 0.0 if is_on_floor() else 1.0
	var amp := lerpf(0.42, 0.62, air)
	leg_front.rotation = sin(anim_phase) * amp
	leg_back.rotation = sin(anim_phase + PI) * amp
	arm_back.rotation = sin(anim_phase + PI) * 0.38 - 0.08
	rig.position.y = sin(anim_phase * 2.0) * 1.1 - air * 1.5
	var fwd := velocity.x * facing
	cloak_pivot.rotation = clampf(fwd * 0.0011, -0.18, 0.5) + sin(anim_phase * 0.7) * 0.05 + air * 0.12
	hat_sprite.rotation = clampf(fwd * 0.0005, -0.1, 0.14) + sin(anim_phase * 2.0) * 0.02

func slash(dir: Vector2) -> void:
	Sfx.play("laser")
	lunge = dir.x * 175.0
	var a := dir.angle()
	if swing_tween:
		swing_tween.kill()
	sword_pivot.rotation = a - 1.35
	swing_tween = create_tween()
	swing_tween.tween_property(sword_pivot, "rotation", a + 0.85, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var arc := Sprite2D.new()
	arc.texture = ARC_TEX
	arc.rotation = a
	arc.modulate = Color(1, 1, 1, 0.9)
	arc.scale = Vector2(0.95, 0.95)
	arc.z_index = 4
	get_tree().current_scene.add_child(arc)
	arc.global_position = global_position + dir * 30.0
	var tw := arc.create_tween().set_parallel()
	tw.tween_property(arc, "scale", Vector2(1.35, 1.35), 0.14)
	tw.tween_property(arc, "modulate:a", 0.0, 0.16)
	tw.chain().tween_callback(arc.queue_free)
	var query := PhysicsShapeQueryParameters2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 78.0
	query.shape = circle
	query.transform = Transform2D(0.0, global_position + dir * 64.0)
	query.collision_mask = 4
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()]
	var hits := get_world_2d().direct_space_state.intersect_shape(query, 12)
	var hit_any := false
	for h in hits:
		var other: Object = h.get("collider")
		if other and other.has_method("take_damage"):
			other.call("take_damage", 1)
			hit_any = true
	if hit_any:
		Sfx.play("hit")
		add_trauma(0.06)

func add_trauma(amount: float) -> void:
	trauma = minf(trauma + amount, 0.6)

func burst_at_feet() -> void:
	var dust = DUST_SCENE.instantiate()
	dust.global_position = global_position + Vector2(0, 16)
	get_tree().current_scene.add_child(dust)

func _physics_process(delta: float) -> void:
	heart_invuln = maxf(heart_invuln - delta, 0.0)
	if Input.is_action_just_pressed("bounce_high"):
		big_bounce_timer = TIMING_WINDOW
		if not is_on_floor() and not air_jump_used:
			air_jump_used = true
			velocity.y = -AIR_JUMP
			burst_at_feet()
			add_trauma(0.04)
	big_bounce_timer -= delta

	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	lunge = move_toward(lunge, 0.0, 1500.0 * delta)
	velocity.x = Input.get_axis("move_left", "move_right") * SPEED + lunge
	move_and_slide()

	if not is_on_floor():
		was_airborne = true
	elif was_airborne:
		was_airborne = false
		burst_at_feet()
		if big_bounce_timer > 0.0:
			add_trauma(0.1)

	if is_on_floor():
		air_jump_used = false
		if big_bounce_timer > 0.0:
			velocity.y = -BOUNCE_HIGH
			big_bounce_timer = 0.0
		else:
			velocity.y = -BOUNCE

	if global_position.y > DEATH_Y:
		die(false)

func _process(delta: float) -> void:
	var mouse := get_global_mouse_position()
	gun.look_at(mouse)

	if trauma > 0.0:
		trauma = maxf(trauma - delta * 1.4, 0.0)
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * trauma * 24.0
	elif camera.offset != Vector2.ZERO:
		camera.offset = Vector2.ZERO

	trail_time -= delta
	if velocity.length() > 260.0 and trail_time <= 0.0:
		trail_time = 0.05
		spawn_ghost()

	fire_cooldown -= delta
	slash_cooldown -= delta
	burst_timer -= delta
	if knight:
		update_ribbon(delta)
		update_ronin(delta)
		if sword_pivot and (swing_tween == null or not swing_tween.is_running()):
			sword_pivot.rotation = lerp_angle(sword_pivot.rotation, gun.rotation + 0.85, 0.4)
		if Input.is_action_pressed("shoot"):
			if burst_timer > 0.0:
				if slash_cooldown <= 0.0:
					slash_cooldown = SLASH_GAP
					slash((mouse - global_position).normalized())
			elif fire_cooldown <= 0.0:
				fire_cooldown = FIRE_GAP
				burst_left -= 1
				shoot((mouse - global_position).normalized())
				if burst_left <= 0:
					burst_left = BURST_SIZE
					burst_timer = BURST_COOLDOWN
	elif Input.is_action_pressed("shoot") and fire_cooldown <= 0.0:
		fire_cooldown = FIRE_GAP
		shoot((mouse - global_position).normalized())

	if blast_active() and not blast_ready:
		blast_charge += delta
		if blast_charge >= 3.5:
			blast_ready = true
			Sfx.play("pickup")
	if aura_light and blast_ready:
		aura_light.energy = 1.5 + 0.4 * sin(Time.get_ticks_msec() * 0.012)

func spawn_ghost() -> void:
	if knight and rig:
		var ghost_rig := rig.duplicate() as Node2D
		ghost_rig.global_position = rig.global_position
		ghost_rig.z_index = -1
		ghost_rig.modulate.a = 0.32
		get_tree().current_scene.add_child(ghost_rig)
		var rtween := ghost_rig.create_tween()
		rtween.tween_property(ghost_rig, "modulate:a", 0.0, 0.3)
		rtween.tween_callback(ghost_rig.queue_free)
		return
	var ghost := sprite.duplicate() as Sprite2D
	ghost.global_position = sprite.global_position
	ghost.z_index = -1
	ghost.modulate.a = 0.32
	get_tree().current_scene.add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.3)
	tween.tween_callback(ghost.queue_free)

func shoot(dir: Vector2) -> void:
	var bullet = BULLET_SCENE.instantiate()
	bullet.direction = dir
	if Game.total_embers() >= 18:
		bullet.modulate = Color(1.35, 1.05, 0.5)
	bullet.global_position = global_position + dir * 30.0
	get_tree().current_scene.add_child(bullet)
	Sfx.play("laser")

	if dir.y > 0.0:
		velocity.y = minf(velocity.y, -RECOIL * dir.y)

func blast_active() -> bool:
	if Game.total_embers() < 18:
		return false
	var root: Node = self
	while root.get_parent() and not root.has_method("level_complete"):
		root = root.get_parent()
	return root.scene_file_path == "res://boss.tscn"

func _unhandled_input(event: InputEvent) -> void:
	if dead or not blast_ready:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		fire_blast()

func fire_blast() -> void:
	blast_ready = false
	blast_charge = 0.0
	var dir := (get_global_mouse_position() - global_position).normalized()
	var bullet = BULLET_SCENE.instantiate()
	bullet.direction = dir
	bullet.damage = 5
	bullet.speed = 680.0
	bullet.piercing = true
	bullet.scale = Vector2(2.2, 2.2)
	bullet.modulate = Color(1.4, 1.0, 0.45)
	if knight:
		bullet.get_node("Sprite2D").texture = WAVE_TEX
		bullet.scale = Vector2(1.7, 1.7)
	bullet.global_position = global_position + dir * 34.0
	get_tree().current_scene.add_child(bullet)
	var spark = SPARK_SCENE.instantiate()
	spark.global_position = global_position + dir * 34.0
	get_tree().current_scene.add_child(spark)
	Sfx.play("laser")
	add_trauma(0.15)

func die(was_hit := true) -> void:
	if dead:
		return
	if heart_invuln > 0.0:
		return
	if boss_hearts > 1:
		boss_hearts -= 1
		heart_invuln = 1.5
		hearts_changed.emit(boss_hearts, boss_max_hearts)
		Sfx.play("hit")
		add_trauma(0.3)
		var blink := create_tween().set_loops(5)
		blink.tween_property(self, "modulate:a", 0.3, 0.15)
		blink.tween_property(self, "modulate:a", 1.0, 0.15)
		return
	dead = true
	Game.register_death()
	add_trauma(0.5)
	set_physics_process(false)
	set_process(false)
	if was_hit:
		Sfx.play("hit")
		modulate = Color(2.5, 0.5, 0.5)
		get_tree().create_timer(HIT_PAUSE).timeout.connect(explode)
	else:
		explode()

func explode() -> void:
	Sfx.play("explo")
	hide()
	get_tree().create_timer(RESTART_DELAY).timeout.connect(restart_level)

func restart_level() -> void:
	get_tree().reload_current_scene()

func win() -> void:
	set_physics_process(false)
	set_process(false)

func freeze(on: bool) -> void:
	if dead:
		return
	set_physics_process(not on)
	set_process(not on)

func enter_door(door_position: Vector2) -> void:
	win()
	gun.hide()
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "global_position", door_position + Vector2(0, 24), 0.35)
	tween.tween_property(sprite, "scale", Vector2.ZERO, 0.35)
