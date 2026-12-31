extends Spatial

var checks = []
var failures = 0
var ball
var caster
var sun
var anim
var actor
var start_angle
var out_dir

func check(condition, title):
	checks.append(title)
	print("CHECK ", title, " ", "PASS" if condition else "FAIL")
	if not condition:
		failures += 1

func mat(color, tex=null):
	var m = SpatialMaterial.new()
	m.albedo_color = color
	m.roughness = 0.78
	if tex != null:
		m.albedo_texture = tex
	return m

func box(parent, pos, size, material):
	var a = MeshInstance.new()
	var m = CubeMesh.new()
	m.size = size
	a.mesh = m
	a.material_override = material
	parent.add_child(a)
	a.translation = pos
	return a

func capture(file_name):
	yield(VisualServer,"frame_post_draw")
	yield(VisualServer,"frame_post_draw")
	var img = get_viewport().get_texture().get_data()
	img.flip_y()
	var err = img.save_png(out_dir + "/" + file_name)
	check(err == OK and img.get_width() > 0 and img.get_height() > 0, "screenshot " + file_name)
	print("CAPTURE ",img.get_width(),"x",img.get_height())

func _ready():
	out_dir = OS.get_environment("CARZON_PROBE_OUT")
	var env_node = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.13,0.23,0.35)
	env.ambient_light_color = Color(0.62,0.69,0.8)
	env.ambient_light_energy = 0.42
	env_node.environment = env
	add_child(env_node)
	var floor_body = StaticBody.new()
	add_child(floor_body)
	floor_body.translation = Vector3(0,-0.25,0)
	var floor_shape = CollisionShape.new()
	var collision_box = BoxShape.new()
	collision_box.extents = Vector3(5,0.25,4)
	floor_shape.shape = collision_box
	floor_body.add_child(floor_shape)
	box(floor_body,Vector3.ZERO,Vector3(10,0.5,8),mat(Color(0.72,0.76,0.8)))
	var texture = load("res://checker.png")
	caster = box(self,Vector3(-1.8,0.85,-0.6),Vector3(1.4,1.7,1.4),mat(Color.white,texture))
	check(caster.mesh != null and caster.material_override.albedo_texture != null,"primitive mesh, material, texture imported")
	var packed = load("res://original_bevel.glb")
	check(packed is PackedScene,"Blender GLB imported as PackedScene")
	if packed is PackedScene:
		var obj = packed.instance()
		obj.name = "OriginalBlender"
		add_child(obj)
		obj.translation = Vector3(1.65,0.65,-0.8)
		check(obj.get_child_count() > 0 or obj is MeshInstance,"Blender GLB instance")
	actor = Spatial.new()
	actor.name = "Animated"
	add_child(actor)
	actor.translation = Vector3(0,0.85,-2)
	box(actor,Vector3.ZERO,Vector3(0.6,1.7,0.6),mat(Color(0.55,0.25,0.8)))
	anim = AnimationPlayer.new()
	add_child(anim)
	var a = Animation.new()
	a.length = 3.0
	a.loop = true
	var track = a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(track,NodePath("Animated:rotation_degrees:y"))
	a.track_insert_key(track,0,0.0)
	a.track_insert_key(track,3,180.0)
	anim.add_animation("spin",a)
	anim.play("spin")
	start_angle = actor.rotation_degrees.y
	ball = RigidBody.new()
	ball.translation = Vector3(0.7,3.0,1.2)
	add_child(ball)
	var sphere_shape = CollisionShape.new()
	var ss = SphereShape.new()
	ss.radius = 0.45
	sphere_shape.shape = ss
	ball.add_child(sphere_shape)
	var ball_mesh = MeshInstance.new()
	var sphere = SphereMesh.new()
	sphere.radius = 0.45
	sphere.height = 0.9
	ball_mesh.mesh = sphere
	ball_mesh.material_override = mat(Color(0.91,0.25,0.15))
	ball.add_child(ball_mesh)
	sun = DirectionalLight.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-56,-35,0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	var camera = Camera.new()
	add_child(camera)
	camera.translation = Vector3(6.7,5.5,8.6)
	camera.look_at(Vector3(0,0.7,0),Vector3.UP)
	camera.current = true
	check(camera.current and sun.shadow_enabled,"camera, directional light and shadow enabled")
	InputMap.add_action("probe_move")
	var old_x = caster.translation.x
	Input.action_press("probe_move")
	for i in range(20):
		yield(get_tree(),"physics_frame")
		if Input.is_action_pressed("probe_move"):
			caster.translation.x += 0.025
	Input.action_release("probe_move")
	check(abs(caster.translation.x-old_x-0.5)<0.01 and not Input.is_action_pressed("probe_move"),"script input and transform")
	for i in range(180):
		yield(get_tree(),"physics_frame")
	check(abs(actor.rotation_degrees.y-start_angle)>5.0,"AnimationPlayer advanced")
	check(abs(ball.translation.y-0.45)<0.12 and abs(ball.linear_velocity.y)<0.3,"RigidBody falls and rests on collision")
	print("PHYSICS ball_y=",ball.translation.y," speed=",ball.linear_velocity.length()," angle=",actor.rotation_degrees.y)
	anim.stop(false)
	ball.sleeping = true
	if OS.get_environment("PROBE_HEADLESS") == "1":
		print("SKIP rendered pixels and shadows: official headless server uses dummy renderer")
	else:
		yield(capture("shadow_on.png"),"completed")
		sun.shadow_enabled = false
		yield(capture("shadow_off.png"),"completed")
		sun.light_energy = 0.0
		yield(capture("light_off.png"),"completed")
	print("PROBE_CHECKS ",checks.size()," FAILURES ",failures)
	get_tree().quit(0 if failures == 0 else 1)
