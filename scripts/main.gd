extends Node3D
# COLD FRONT: Berlin Airlift landing test.
# One script runs the whole test. The settings a teacher may want to change are right here.

const START_Z := 1950.0        # how far out the approach begins (meters)
const SPEED := 56.0            # approach speed (about 125 mph)
const CEILING := 62.0          # bottom of the clouds (about 200 feet)
const TOUCH_Z := -250.0        # where the wheels touch
const SLOPE := 0.0577          # glide path, a bit over 3 degrees
const EYE := 5.2               # pilot's eye height above the wheels
const MAX_SIDE := 21.0         # farther off center than this at the runway = go around
const WIND := 1.0              # 0 = calm, 1 = normal, 2 = hard

const LINES := {
	"n1": ["", "Berlin. November 1948. The Soviets have cut every road and rail line into the western half of the city."],
	"n2": ["", "Two million people are living on what you can carry."],
	"c1": ["Co-pilot", "Ten tons of coal in the back. Let's get it down in one piece."],
	"g1": ["Tempelhof Radar", "Big Easy 45, this is Tempelhof Radar. Ceiling 200 feet. Do not acknowledge further transmissions."],
	"g3": ["Tempelhof Radar", "One mile from touchdown. Apartment buildings on both sides of you."],
	"c2": ["Co-pilot", "I can't see a thing. Trust the radar."],
	"c3": ["Co-pilot", "Lights! I have the lights! Dead ahead!"],
	"g4": ["Tempelhof Radar", "Over the approach lights. Take over and land visually."],
	"c4": ["Co-pilot", "We're down. Nice work. The trucks are already rolling."],
	"ga": ["Tempelhof Radar", "Too far off the approach. Climb out, and return to base."],
	"c5": ["Co-pilot", "No second tries. The next plane is three minutes behind us. The coal goes back with us."],
	"left": ["Tempelhof Radar", "You are drifting right. Come left."],
	"right": ["Tempelhof Radar", "You are drifting left. Come right."],
	"high": ["Tempelhof Radar", "Going above glide path. Increase your descent."],
	"low": ["Tempelhof Radar", "Dropping below glide path. Ease it up."],
	"good": ["Tempelhof Radar", "On course. On glide path."],
}

var state := "title"           # title, intro, fly, roll, away, done
var clock := 0.0
var t := 0.0
var pos := Vector3.ZERO
var off := Vector2.ZERO        # meters off the perfect path: x = right, y = above
var vel := Vector2.ZERO
var speed := SPEED
var stick := Vector2.ZERO
var fired := {}
var last_talk := -10.0
var on_path := 0.0
var fly_time := 0.0
var touch_off := 0.0
var shake := 0.0
var bank := 0.0
var pitch := 0.0
var cloud_amt := 1.0
var away_t := 0.0
var res := 0.75
var fps_acc := 0.0
var fps_n := 0
var pad := Vector2.ZERO
var sound_on := true
var demo := false

var vp: SubViewport
var wcam: Camera3D
var ccam: Camera3D
var berlin: Node3D
var sky_scene: Node3D
var c54: Node3D
var cockpit: Node3D
var props_mat: Array = []
var yokes: MeshInstance3D
var glass: ShaderMaterial
var m_cock: ShaderMaterial
var m_dial: ShaderMaterial
var m_puff: ShaderMaterial
var beams: Array = []
var ndl := {}
var voice: AudioStreamPlayer
var engine: AudioStreamPlayer
var wind: AudioStreamPlayer
var roll: AudioStreamPlayer
var fx: AudioStreamPlayer
var queue: Array = []

var ui: CanvasLayer
var root: Control
var cap_box: PanelContainer
var cap: RichTextLabel
var title: Control
var results: Control
var gauge: Control
var padbox: Control
var fade: ColorRect
var skip_b: Button
var exit_b: Button
var f_b: Font
var f_m: Font

func tex(n: String) -> Texture2D: return load("res://textures/" + n)
func shader(n: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n)
	for k in p: m.set_shader_parameter(k, p[k])
	return m
func model(n: String, m: Material) -> Node3D:
	var s: Node3D = load("res://models/%s.glb" % n).instantiate()
	for c in s.find_children("*", "MeshInstance3D", true, false):
		c.material_override = m; c.extra_cull_margin = 0.0
	return s

func _ready() -> void:
	seed(4)
	build_world(); build_sky_scene(); build_cockpit(); build_audio(); build_ui()
	if OS.has_feature("web"):
		var q = JavaScriptBridge.eval("location.hash", true)
		demo = str(q) == "#demo"
	go_title()
	if "--shots" in OS.get_cmdline_user_args(): shots()

# ---------------------------------------------------------------- world

func build_world() -> void:
	vp = SubViewport.new(); vp.own_world_3d = true; vp.size = Vector2i(960, 540); vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; we.environment = e; vp.add_child(we)
	wcam = Camera3D.new(); wcam.fov = 60; wcam.near = 0.6; wcam.far = 9000; vp.add_child(wcam); wcam.make_current()
	berlin = Node3D.new(); vp.add_child(berlin)
	var noise := tex("noise.png")
	var dome := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 100; sm.height = 200; sm.radial_segments = 24; sm.rings = 16; dome.mesh = sm
	var ms := shader("sky", {"noise": noise}); ms.render_priority = -100; dome.material_override = ms; dome.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5); berlin.add_child(dome)
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(5000, 6400); pm.subdivide_depth = 32; pm.subdivide_width = 24; g.mesh = pm
	var mg := shader("ground", {"noise": noise}); g.material_override = mg; beams.append(mg); berlin.add_child(g)
	var mc := shader("city", {"noise": noise, "facade": tex("facade.png")}); beams.append(mc); berlin.add_child(model("city", mc))
	berlin.add_child(model("terminal", shader("terminal", {"noise": noise})))
	# parked C-54s being unloaded, and coal trucks
	var mp := plane_mat(1.0); var mt := mc
	for i in 6:
		var a := deg_to_rad(-34 + i * 13.0); var p := Vector3(250 + 285 * cos(a), 3.4, -(760 + 285 * sin(a)))
		var c := model("c54", mp); c.position = p; c.rotation.y = -PI / 2 + a + 0.0; berlin.add_child(c)
		for k in 2:
			var tr := model("truck", mt); tr.position = p + Vector3(-9 - k * 9, -3.4, 12 + k * 3); tr.rotation.y = 0.6 + k * 1.2; berlin.add_child(tr)
	for k in 5:
		var tr := model("truck", mt); tr.position = Vector3(34 + k * 1.5, 0, -560 - k * 26); tr.rotation.y = PI; berlin.add_child(tr)
	var c2 := model("c54", mp); c2.position = Vector3(68, 3.4, -640); c2.rotation.y = PI / 2 + 0.25; berlin.add_child(c2)
	lights(); trees(); weather(noise)

func plane_mat(gr: float) -> ShaderMaterial:
	return shader("plane", {"sky": tex("sky_moon.jpg"), "noise": tex("noise.png"), "star": tex("star.png"), "ground": gr})

func mm(mesh: Mesh, mat: Material, n: int, col := false) -> MultiMeshInstance3D:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = col; m.use_custom_data = true; m.mesh = mesh; m.instance_count = n
	var i := MultiMeshInstance3D.new(); i.multimesh = m; i.material_override = mat; i.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5); return i

func lights() -> void:
	var L: Array = []; var towers: Array = []
	var warm := Color(1.0, 0.78, 0.48); var white := Color(1.0, 0.93, 0.80)
	for i in range(1, 22):                       # approach lights through the cemetery and over the rooftops
		var z := i * 42.0; var h: float = 1.2 + maxf(0.0, z - 40.0) * 0.022
		for k in range(-2, 3): L.append([Vector3(k * 1.1, h, z), white, 2.6, 0.0, z < 200])
		towers.append([z, h])
		if i % 5 == 0 and i < 16:
			for k in range(-8, 9):
				if abs(k) > 2: L.append([Vector3(k * 1.9, h, z), Color(1.0, 0.70, 0.36), 2.0, 0.0, false])
		if i > 3: L.append([Vector3(0, h + 0.5, z), Color(0.8, 0.9, 1.0), 9.0, 1.0 + i / 21.0, false])
	for k in range(-11, 12): L.append([Vector3(k * 2.05, 0.35, 3), Color(0.18, 1.0, 0.42), 1.9, 0.0, true])
	for i in range(0, 46):
		for s in [-1, 1]: L.append([Vector3(s * 24.0, 0.5, -i * 40.0), warm if i < 32 else Color(1.0, 0.45, 0.12), 2.0, 0.0, true])
	for i in range(1, 7):                        # touchdown zone markers
		for s in [-1, 1]:
			for k in 3: L.append([Vector3(s * (27.0 + k * 1.6), 0.5, -90.0 - i * 26.0), white, 1.5, 0.0, i < 4])
	for i in 15:                                 # floodlights along the terminal roof
		var a := deg_to_rad(-58 + i * 8.3); L.append([Vector3(250 + 326 * cos(a), 16.5, -(760 + 326 * sin(a))), Color(1.0, 0.82, 0.58), 15.0, 0.0, true])
	for k in 5:                                  # truck headlights
		for s in [-0.8, 0.8]: L.append([Vector3(34 + k * 1.5 + s, 1.1, -556.5 - k * 26), warm, 1.6, 0.0, true])
	for z in range(330, 2200, 48):               # a few street lamps; power was rationed
		for s in [-1, 1]:
			if randf() < 0.75: L.append([Vector3(s * 27.0, 5.5, z + randf() * 20), Color(1.0, 0.66, 0.30), 4.5, 0.0, true])
	var q := QuadMesh.new(); q.size = Vector2.ONE
	var refl := L.filter(func(a): return a[4])
	for pass_i in 2:
		var S: Array = L if pass_i == 0 else refl
		var mat := shader("lamp", {"mirror": float(pass_i)}); mat.render_priority = 2 - pass_i
		var m := mm(q, mat, S.size(), true)
		for i in S.size():
			m.multimesh.set_instance_transform(i, Transform3D(Basis(), S[i][0])); m.multimesh.set_instance_color(i, S[i][1]); m.multimesh.set_instance_custom_data(i, Color(S[i][2], S[i][3], 0, 0))
		berlin.add_child(m)
	# steel towers that hold the approach lights
	var bm := BoxMesh.new(); bm.size = Vector3(1, 1, 1); var mt := mm(bm, shader("tree_solid"), towers.size() * 3)
	var n := 0
	for tw in towers:
		for s in [-1.7, 1.7]:
			mt.multimesh.set_instance_transform(n, Transform3D(Basis().scaled(Vector3(0.14, tw[1], 0.14)), Vector3(s, tw[1] / 2, tw[0] - 0.3))); n += 1
		mt.multimesh.set_instance_transform(n, Transform3D(Basis().scaled(Vector3(5.4, 0.14, 0.14)), Vector3(0, tw[1] - 0.15, tw[0] - 0.3))); n += 1
	berlin.add_child(mt)

func trees() -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var P: Array = []
	for i in 210:
		var s := -1.0 if randf() < 0.5 else 1.0; P.append(Vector3(s * (16 + randf() * 190), 0, 40 + randf() * 250))
	for i in 70: P.append(Vector3((-1.0 if randf() < 0.5 else 1.0) * (27 + randf() * 3), 0, 330 + randf() * 1100))
	var m := mm(q, shader("tree", {"tex": tex("trees.png")}), P.size())
	for i in P.size():
		m.multimesh.set_instance_transform(i, Transform3D(Basis(), P[i])); m.multimesh.set_instance_custom_data(i, Color(randf(), randf() * 0.99, 0, 0))
	berlin.add_child(m)

func weather(_n: Texture2D) -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE
	m_puff = shader("puff", {"tex": tex("puffs.png")}); m_puff.render_priority = 5
	var m := mm(q, m_puff, 40); var r := mm(q, shader("rain"), 420)
	for i in 40:
		m.multimesh.set_instance_transform(i, Transform3D(Basis(), Vector3(randf() * 150, randf() * 80, randf() * 300))); m.multimesh.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf() * 0.99))
	for i in 420: r.multimesh.set_instance_transform(i, Transform3D(Basis(), Vector3(randf() * 26, randf() * 16, randf() * 44)))
	r.name = "rain"; berlin.add_child(m); berlin.add_child(r)

func build_sky_scene() -> void:
	sky_scene = Node3D.new(); vp.add_child(sky_scene)
	var dome := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 4000; sm.height = 8000; sm.radial_segments = 48; sm.rings = 32; dome.mesh = sm
	dome.material_override = shader("pano", {"tex": tex("sky_moon.jpg"), "noise": tex("noise.png")}); dome.name = "dome"; sky_scene.add_child(dome)
	c54 = model("c54", plane_mat(0.0)); sky_scene.add_child(c54)
	var q := QuadMesh.new(); q.size = Vector2(4.1, 4.1)
	for p in [Vector3(4.75, -0.82, -5.75), Vector3(-4.75, -0.82, -5.75), Vector3(9.6, -0.27, -4.85), Vector3(-9.6, -0.27, -4.85)]:
		var d := MeshInstance3D.new(); d.mesh = q; d.position = p; d.material_override = shader("prop", {"ph": p.x}); c54.add_child(d)
	for a in [[Vector3(17.9, 0.86, 0.2), Color(0.1, 1, 0.35)], [Vector3(-17.9, 0.86, 0.2), Color(1, 0.08, 0.04)], [Vector3(0, 1.15, 14.4), Color(1, 0.95, 0.85)]]:
		var d := MeshInstance3D.new(); var qq := QuadMesh.new(); qq.size = Vector2(1.7, 1.7); d.mesh = qq; d.position = a[0]; d.material_override = shader("glow", {"col": a[1]}); c54.add_child(d)

func build_cockpit() -> void:
	ccam = Camera3D.new(); ccam.fov = 60; ccam.near = 0.03; ccam.far = 20; add_child(ccam); ccam.make_current()
	glass = shader("glass", {"world": vp.get_texture()}); glass.render_priority = -128
	var gq := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; gq.mesh = q; gq.material_override = glass; gq.custom_aabb = AABB(Vector3.ONE * -100, Vector3.ONE * 200); add_child(gq)
	m_cock = shader("cockpit", {"lamp": tex("cockpit_lamp.png"), "day": tex("cockpit_day.png")}); m_dial = shader("dials", {"tex": tex("dials.png")})
	cockpit = load("res://models/cockpit.glb").instantiate(); cockpit.position.y = -0.07; add_child(cockpit)
	for c in cockpit.find_children("*", "MeshInstance3D", true, false):
		c.material_override = m_dial if String(c.name).begins_with("dials") else m_cock
		if String(c.name).begins_with("yokes"): yokes = c
	var nq := QuadMesh.new(); nq.size = Vector2(0.124, 0.124)
	for n in [["alt", 0.06, -0.325, 0.0], ["mph", -0.26, -0.325, 0.0], ["alt2", 1.137, -0.325, 0.0], ["mph2", 0.824, -0.325, 0.0], ["v", -0.26, -0.49, 1.0], ["h", -0.26, -0.49, 1.0]]:
		var d := MeshInstance3D.new(); var mesh := nq
		if n[3] > 0.5: mesh = QuadMesh.new(); mesh.size = Vector2(0.0035, 0.074) if n[0] == "v" else Vector2(0.074, 0.0035)
		d.mesh = mesh; d.position = Vector3(n[1], n[2], -0.784); d.material_override = shader("needle", {"tex": tex("dials.png"), "bar": n[3]}); cockpit.add_child(d); ndl[n[0]] = d

func build_audio() -> void:
	voice = AudioStreamPlayer.new(); add_child(voice)
	for n in ["engine", "wind", "roll"]:
		var p := AudioStreamPlayer.new(); var s: AudioStreamOggVorbis = load("res://audio/%s.ogg" % n); s.loop = true; p.stream = s; p.volume_db = -60; add_child(p); set(n, p)
	fx = AudioStreamPlayer.new(); fx.stream = load("res://audio/touchdown.ogg"); add_child(fx)

# ---------------------------------------------------------------- screen text and buttons

func sbox(c: Color, r := 8, m := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(m); return s
func button(txt: String, big := false) -> Button:
	var b := Button.new(); b.text = txt; b.add_theme_font_override("font", f_b); b.add_theme_font_size_override("font_size", 32 if big else 22); b.focus_mode = Control.FOCUS_NONE
	var base := Color(0.93, 0.70, 0.30) if big else Color(0.05, 0.07, 0.10, 0.78)
	for st in ["normal", "hover", "pressed"]:
		var s := sbox(base if st == "normal" else base.lightened(0.14), 6, 10 if not big else 14); s.content_margin_left = 20 if not big else 46; s.content_margin_right = s.content_margin_left; b.add_theme_stylebox_override(st, s)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, Color(0.06, 0.06, 0.07) if big else Color(0.94, 0.95, 0.97))
	return b
func label(txt: String, size: int, bold := false, col := Color(0.95, 0.96, 0.98)) -> Label:
	var l := Label.new(); l.text = txt; l.add_theme_font_override("font", f_b if bold else f_m); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col); return l
func place(c: Control, ax: float, ay: float, x0: float, y0: float, x1: float, y1: float) -> Control:
	c.anchor_left = ax; c.anchor_right = ax; c.anchor_top = ay; c.anchor_bottom = ay; c.offset_left = x0; c.offset_top = y0; c.offset_right = x1; c.offset_bottom = y1; root.add_child(c); return c

func build_ui() -> void:
	f_b = load("res://fonts/barlow-condensed-latin-700-normal.woff2"); f_m = load("res://fonts/barlow-condensed-latin-500-normal.woff2")
	ui = CanvasLayer.new(); add_child(ui); root = Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(root)
	fade = ColorRect.new(); fade.color = Color(0.03, 0.04, 0.06, 1); fade.set_anchors_preset(Control.PRESET_FULL_RECT); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(fade)
	gauge = Gauge.new(); gauge.main = self; gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(gauge, 0.5, 0.0, -78, 16, 78, 172)
	cap_box = PanelContainer.new(); cap_box.add_theme_stylebox_override("panel", sbox(Color(0.02, 0.03, 0.045, 0.80), 8, 12)); cap_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(cap_box, 0.5, 1.0, -380, -168, 380, -74)
	cap = RichTextLabel.new(); cap.bbcode_enabled = true; cap.fit_content = false; cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; cap.scroll_active = false; cap.mouse_filter = Control.MOUSE_FILTER_IGNORE; cap.add_theme_font_override("normal_font", f_m); cap.add_theme_font_override("bold_font", f_b); cap.add_theme_font_size_override("normal_font_size", 27); cap.add_theme_font_size_override("bold_font_size", 27); cap_box.add_child(cap)
	# title
	title = Control.new(); title.mouse_filter = Control.MOUSE_FILTER_IGNORE; title.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(title)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); v.anchor_top = 0.5; v.anchor_bottom = 0.5; v.offset_left = 70; v.offset_top = -190; v.offset_right = 640; v.offset_bottom = 190; title.add_child(v)
	var tl := label("Cold Front", 104, true); tl.add_theme_constant_override("line_spacing", -10); v.add_child(tl); v.add_child(label("Berlin Airlift, November 1948", 36, false, Color(0.96, 0.80, 0.50)))
	var how := label("Land a cargo plane in the fog. Keep the dot in the center.\nSteer with the arrow keys, or hold the on-screen arrows.", 25); v.add_child(how)
	var sp := Control.new(); sp.custom_minimum_size.y = 16; v.add_child(sp); var h := HBoxContainer.new(); v.add_child(h); var sb := button("Start", true); sb.pressed.connect(go_intro); h.add_child(sb)
	# results
	results = PanelContainer.new(); results.add_theme_stylebox_override("panel", sbox(Color(0.03, 0.045, 0.07, 0.90), 10, 30)); place(results, 0.5, 0.5, -330, -235, 330, 150)
	# bottom row
	exit_b = button("Exit / Start Over"); exit_b.pressed.connect(go_title); place(exit_b, 0.0, 1.0, 16, -58, 206, -14)
	var snd := button("Sound: on"); place(snd, 0.0, 1.0, 216, -58, 346, -14)
	snd.pressed.connect(func(): sound_on = not sound_on; snd.text = "Sound: on" if sound_on else "Sound: off"; AudioServer.set_bus_mute(0, not sound_on))
	skip_b = button("Skip to the landing"); skip_b.pressed.connect(go_fly); place(skip_b, 1.0, 1.0, -226, -58, -16, -14)
	# on-screen arrows for touch or mouse
	padbox = Control.new(); padbox.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(padbox, 1.0, 1.0, -196, -196, -16, -16)
	for a in [[Vector2(0, 1), 60, 0], [Vector2(0, -1), 60, 120], [Vector2(-1, 0), 0, 60], [Vector2(1, 0), 120, 60]]:
		var b := Arrow.new(); b.dir = a[0]; b.main = self; b.position = Vector2(a[1], a[2]); b.size = Vector2(60, 60); padbox.add_child(b)

class Arrow extends Control:
	var dir := Vector2.ZERO
	var main
	var down := false
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton or e is InputEventScreenTouch:
			down = e.pressed; main.pad += dir * (1.0 if down else -1.0); main.pad = main.pad.clamp(-Vector2.ONE, Vector2.ONE); queue_redraw(); accept_event()
	func _draw() -> void:
		draw_style_box(main.sbox(Color(0.9, 0.7, 0.3, 0.75) if down else Color(0.05, 0.07, 0.1, 0.62), 8), Rect2(Vector2(2, 2), size - Vector2(4, 4)))
		var c := size / 2; var d := Vector2(dir.x, -dir.y); var n := Vector2(-d.y, d.x)
		draw_colored_polygon(PackedVector2Array([c + d * 14, c - d * 9 + n * 14, c - d * 9 - n * 14]), Color(1, 1, 1, 0.92))

class Gauge extends Control:
	var main
	func _draw() -> void:
		var c := size / 2; var o: Vector2 = main.off; var lim: float = main.limit()
		draw_circle(c, 76, Color(0.02, 0.03, 0.045, 0.72)); draw_arc(c, 76, 0, TAU, 64, Color(0.75, 0.8, 0.86, 0.55), 2, true)
		var good := o.length() < lim * 0.45; var col := Color(0.45, 1.0, 0.60) if good else (Color(1, 0.80, 0.35) if o.length() < lim * 0.8 else Color(1, 0.42, 0.32))
		draw_arc(c, 76 * 0.42, 0, TAU, 48, Color(0.45, 1.0, 0.6, 0.8), 2, true)
		for a in [Vector2(1, 0), Vector2(0, 1)]: draw_line(c - a * 70, c + a * 70, Color(1, 1, 1, 0.22), 1.5, true)
		var p := Vector2(o.x, -o.y) / lim * 70.0; p = p.limit_length(68)
		draw_circle(c + p, 11, Color(0, 0, 0, 0.6)); draw_circle(c + p, 9, col)
		if not good:       # arrow showing which way to steer
			var d := -p.normalized(); var n := Vector2(-d.y, d.x); var s := c + p + d * 20
			draw_colored_polygon(PackedVector2Array([s + d * 13, s + n * 8, s - n * 8]), col)

func limit() -> float: return 26.0 + clampf(pos.z / 1950.0, 0, 1) * 26.0

# ---------------------------------------------------------------- scenes

func hide_all() -> void:
	queue.clear(); voice.stop(); last_talk = 0; cap_box.hide(); title.hide(); results.hide(); gauge.hide(); padbox.hide(); skip_b.hide(); clock = 0; fired.clear(); pad = Vector2.ZERO
func show_scene(air: bool) -> void:
	sky_scene.visible = air; berlin.visible = not air; cockpit.visible = not air
	glass.set_shader_parameter("wet", 0.0 if air else 1.0); glass.set_shader_parameter("wipers", 0.0 if air else 1.0)
func snd(p: AudioStreamPlayer, db: float) -> void:
	if not p.playing and db > -50: p.play()
	p.volume_db = lerpf(p.volume_db, db, 0.06)
	if p.volume_db < -52 and p.playing: p.stop()

func go_title() -> void:
	hide_all(); state = "title"; show_scene(true); title.show(); fade.color.a = 1
	if demo: go_fly()
func go_intro() -> void:
	hide_all(); state = "intro"; show_scene(true); skip_b.show(); say("n1"); say("n2"); say("c1")
func go_fly() -> void:
	hide_all(); state = "fly"; show_scene(false); gauge.show(); padbox.show(); fade.color.a = 1
	off = Vector2(17, 11); vel = Vector2(1.0, 0); speed = SPEED; pos = Vector3(0, 0, START_Z); on_path = 0; fly_time = 0; shake = 0; bank = 0; pitch = 0; away_t = 0
func finish(ok: bool) -> void:
	state = "done"; gauge.hide(); padbox.hide(); cap_box.hide(); results.show()
	for c in results.get_children(): c.queue_free()
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); results.add_child(v)
	var pct := int(round(100.0 * on_path / max(fly_time, 0.1)))
	v.add_child(label("You landed 10 tons of coal" if ok else "Missed approach", 50, true))
	var txt := ""
	if ok: txt = "You touched down %d %s from the center line.\nYou were on the radar's path %d%% of the time.\n\nWest Berlin needed about 4,500 tons a day. That took hundreds of flights like yours, every single day." % [int(round(abs(touch_off) * 3.28)), "foot" if int(round(abs(touch_off) * 3.28)) == 1 else "feet", pct]
	else: txt = "You were on the radar's path %d%% of the time.\n\nReal airlift pilots got one try. If they missed, they flew back with their cargo so the next plane could land." % pct
	var l := label(txt, 28); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 590; v.add_child(l)
	var h := HBoxContainer.new(); v.add_child(h); var b := button("Fly it again" if ok else "Try again", true); b.pressed.connect(go_fly); h.add_child(b)

func say(k: String) -> void: queue.append(k)
func once(k: String) -> void:
	if not fired.has(k): fired[k] = true; say(k)
func talking() -> bool: return t < last_talk
func talk() -> void:
	if talking(): return
	if queue.is_empty():
		if cap_box.visible and t - last_talk > 0.7: cap_box.hide()
		return
	var k: String = queue.pop_front(); voice.stream = load("res://audio/%s.ogg" % k); voice.play(); last_talk = t + voice.stream.get_length()
	var who: String = LINES[k][0]; cap.text = ("[color=#f2c777][b]%s:[/b][/color] " % who if who != "" else "") + LINES[k][1]; cap_box.show()

# ---------------------------------------------------------------- every frame

func _process(dt: float) -> void:
	dt = min(dt, 0.05); t += dt; clock += dt; step(dt)

func step(dt: float) -> void:
	quality(dt); talk()
	fade.color.a = move_toward(fade.color.a, 0.0, dt * 1.1)
	glass.set_shader_parameter("t", t)
	match state:
		"title", "intro": fly_above(dt)
		"fly", "roll", "away", "done": if berlin.visible: fly_in(dt)
	var air := sky_scene.visible
	snd(engine, -13.0 if air else (-9.0 if state != "roll" and state != "done" else -17.0)); snd(wind, -22.0 if air else -13.0 if state != "done" else -24.0); snd(roll, -8.0 + (speed - SPEED) * 0.45 if state == "roll" and speed > 4 else -60.0)
	engine.pitch_scale = lerpf(engine.pitch_scale, 1.0 if air else (0.72 if state == "roll" or state == "done" else (1.22 if state == "away" else 0.94 + 0.10 * stick.y)), 0.03)

func quality(dt: float) -> void:
	# Drops the outside picture's sharpness a little if the Chromebook is struggling. The cockpit stays sharp.
	fps_acc += dt; fps_n += 1
	if fps_acc > 1.5:
		var f := fps_n / fps_acc; fps_acc = 0; fps_n = 0
		if f < 27 and res > 0.45: res -= 0.1
		elif f > 55 and res < 0.95: res += 0.05
		glass.set_shader_parameter("detail", 0.0 if res < 0.5 else 1.0)
	var w := Vector2(get_window().size); var k: float = res * min(1.0, 1440.0 / max(w.x, 1.0)); var s := Vector2i(w * k).max(Vector2i(320, 180))
	if abs(vp.size.x - s.x) > 24 or abs(vp.size.y - s.y) > 24: vp.size = s

func fly_above(_dt: float) -> void:
	var a := t if state == "title" else t; var bob := Vector3(sin(a * 0.31) * 0.5, sin(a * 0.43) * 0.45, 0)
	c54.position = bob; c54.rotation = Vector3(0.012 * sin(a * 0.4), 0, 0.028 * sin(a * 0.33))
	var u := smoothstep(0.0, 15.5, clock) if state == "intro" else 0.0
	var az := deg_to_rad(lerpf(-38.0, 158.0, u) + sin(a * 0.07) * 4.0); var r := lerpf(36.0, 25.0, sin(u * PI) * 0.8 + u * 0.2); var el := lerpf(4.0, 5.5, u) + sin(a * 0.1)
	# title keeps the plane on the right side of the screen, clear of the words
	wcam.position = Vector3(sin(az) * r, el, -cos(az) * r); wcam.look_at(Vector3(0, 0.2, 0)); wcam.fov = 46
	if state == "title": wcam.rotate_object_local(Vector3.UP, 0.27)
	elif u < 0.3: wcam.rotate_object_local(Vector3.UP, 0.27 * (1.0 - u / 0.3))
	ccam.transform = Transform3D(); glass.set_shader_parameter("detail", 0.0)
	if state == "intro" and queue.is_empty() and not talking() and clock > 3.0:
		fade.color.a += 0.05
		if fade.color.a >= 0.98: go_fly()

func read_stick() -> Vector2:
	var s := pad
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A): s.x -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D): s.x += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W): s.y += 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S): s.y -= 1
	if demo: s = Vector2(-off.x * 0.12 - vel.x * 0.25, -off.y * 0.12 - vel.y * 0.25)
	return s.clamp(-Vector2.ONE, Vector2.ONE)

func fly_in(dt: float) -> void:
	stick = stick.lerp(read_stick() if state == "fly" else Vector2.ZERO, 1.0 - exp(-dt * 6.0))
	var gust := Vector2(sin(t * 0.63) + 0.7 * sin(t * 1.37 + 1.0), 0.8 * sin(t * 0.81 + 2.0) + 0.5 * sin(t * 1.9)) * WIND
	var h := SLOPE * (pos.z - TOUCH_Z)
	if state == "fly":
		fly_time += dt; pos.z -= speed * dt; h = SLOPE * (pos.z - TOUCH_Z)
		vel += (stick * Vector2(11.0, 8.0) + gust * Vector2(1.7, 1.2)) * dt; vel *= exp(-dt * 0.75); off += vel * dt
		if off.length() < limit() * 0.45: on_path += dt
		# the last few feet settle by themselves
		var fl := smoothstep(230.0, -200.0, pos.z); off.y = lerpf(off.y, 0.0, fl * dt * 3.0); off.y = max(off.y, -h * 0.45)
		coach()
		if (pos.z < 880 and off.length() > limit() * 1.12) or (pos.z < -40 and abs(off.x) > MAX_SIDE):
			state = "away"; queue.clear(); voice.stop(); last_talk = 0; say("ga"); say("c5"); gauge.hide(); padbox.hide()
		elif pos.z <= TOUCH_Z:
			state = "roll"; touch_off = off.x; fx.volume_db = -3; fx.play(); shake = 1.0; gauge.hide(); padbox.hide(); queue.clear(); voice.stop(); last_talk = 0; say("c4"); clock = 0; vel.y = 0; off.y = 0
		pitch = lerpf(pitch, deg_to_rad(-2.6) + vel.y * 0.006 + smoothstep(40.0, -230.0, pos.z) * deg_to_rad(4.6), dt * 3.0)
	elif state == "roll" or state == "done":
		speed = max(0.0, speed - dt * (8.2 if speed > 9 else 3.0)); pos.z -= speed * dt; h = 0.0; off.x = lerpf(off.x, 0.0, dt * 0.35); shake = max(speed / SPEED * 0.42, shake - dt * 1.6) if speed > 0.5 else 0.0
		pitch = lerpf(pitch, deg_to_rad(0.6), dt * 1.4); vel = Vector2.ZERO
		if state == "roll" and clock > 7.6: finish(true)
	elif state == "away":
		away_t += dt; vel.y = lerpf(vel.y, 13.0, dt * 0.7); pos.z -= speed * dt * 0.9; off.y += vel.y * dt + SLOPE * speed * dt; vel.x *= exp(-dt); off.x += vel.x * dt; pitch = lerpf(pitch, deg_to_rad(7), dt)
		if away_t > 9.8: finish(false)
	bank = lerpf(bank, -stick.x * 0.13 - gust.x * 0.012 if state != "roll" and state != "done" else 0.0, dt * 2.6)
	var y := h + EYE + off.y; var rough: float = (0.10 if state == "fly" or state == "away" else 0.0) + shake
	var j := Vector3(sin(t * 31.0) + sin(t * 47.3), sin(t * 38.7) + sin(t * 53.1), sin(t * 29.0)) * rough
	cloud_amt = smoothstep(CEILING - 6.0, CEILING + 16.0, y)
	RenderingServer.global_shader_parameter_set("cloud", cloud_amt); m_puff.set_shader_parameter("amount", clampf(cloud_amt * 1.0 + 0.0, 0.0, 1.0))
	RenderingServer.global_shader_parameter_set("fog_dens", lerpf(0.00150, 0.020, cloud_amt))
	RenderingServer.global_shader_parameter_set("fog_col", Color(0.355, 0.415, 0.49).lerp(Color(0.40, 0.45, 0.52), cloud_amt))
	# approach strobes light up the fog and the cockpit
	var fl2 := pow(max(0.0, sin(t * 1.7 * TAU)), 24.0) * smoothstep(1150.0, 700.0, pos.z) * smoothstep(60.0, 200.0, pos.z)
	RenderingServer.global_shader_parameter_set("flash", fl2 * 0.45)
	# head and aircraft movement
	var head := Vector3(deg_to_rad(-4.6), 0.0, 0.0) + Vector3(j.y, j.x, j.z * 0.5) * 0.0011
	ccam.position = Vector3(j.x * 0.0009 - bank * 0.05, j.y * 0.0012, 0); ccam.rotation = head
	var ac := Basis.from_euler(Vector3(pitch + j.y * 0.0016, -bank * 0.25 - vel.x * 0.004, bank + j.x * 0.0012))
	wcam.fov = 60; wcam.position = Vector3(off.x, y + j.y * 0.012, pos.z); wcam.basis = ac * Basis.from_euler(head)
	var fwd := (ac * Vector3(0, -0.055, -1)).normalized()
	for b in beams: b.set_shader_parameter("light_dir", fwd)
	var out := Vector3(0.36, 0.42, 0.50) * lerpf(0.62, 0.95, cloud_amt) + Vector3(1.0, 1.05, 1.1) * fl2 * 0.8
	m_cock.set_shader_parameter("outside", out); m_dial.set_shader_parameter("outside", out)
	m_dial.set_shader_parameter("roll", bank); m_dial.set_shader_parameter("pitch", pitch * 0.35)
	if yokes: yokes.position = Vector3(0, 0, stick.y * 0.035 + j.y * 0.0006)
	var ft := (y - EYE) * 3.28; var alt := -TAU * ft / 1000.0
	for n in ["alt", "alt2"]: ndl[n].rotation.z = alt
	var mph := speed * 2.237; var ma := deg_to_rad(20.0 + clampf(mph - 40.0, 0.0, 180.0) / 180.0 * 320.0)
	for n in ["mph", "mph2"]: ndl[n].rotation.z = -ma
	var lim := limit(); ndl["v"].position.x = -0.26 - clampf(off.x / lim, -1, 1) * 0.03; ndl["h"].position.y = -0.49 - clampf(off.y / lim, -1, 1) * 0.03
	gauge.queue_redraw()

func coach() -> void:
	var z := pos.z
	if fly_time > 0.6: once("g1")
	if z < 1360: once("g3")
	if z < 1130: once("c2")
	if z < 800 and cloud_amt < 0.6: once("c3")
	if z < 560: once("g4")
	if fired.has("g1") and fly_time > 8.4 and not talking() and queue.is_empty() and t - last_talk > 2.6 and z > 620:
		var lim := limit()
		if abs(off.x) > lim * 0.42 and abs(off.x) >= abs(off.y): say("left" if off.x > 0 else "right")
		elif abs(off.y) > lim * 0.42: say("high" if off.y > 0 else "low")
		elif not fired.has("good"): once("good")

# ---------------------------------------------------------------- developer: save pictures for checking the look

func shots() -> void:
	set_process(false); demo = true; RenderingServer.render_loop_enabled = false  # sandbox only
	var dir := "/root/work/shots/"; DirAccess.make_dir_recursive_absolute(dir)
	clock = 1; fly_above(0.05); await snap(dir + "title.png", 1)
	go_intro(); voice.stop()
	for i in 240: t += 0.05; clock += 0.05; queue = ["n1"]; fly_above(0.05); glass.set_shader_parameter("t", t); if i in [90, 160]: await snap(dir + "intro%d.png" % i, 0)
	for mode in [0, 1]:          # how the flight ends with nobody steering, and with rough steering
		go_fly(); queue.clear(); demo = false
		for i in 3000:
			t += 0.025; pad = Vector2.ZERO if mode == 0 else Vector2(-sign(off.x) if abs(off.x) > 9 else 0.0, -sign(off.y) if abs(off.y) > 7 else 0.0)
			fly_in(0.025); queue.clear()
			if state == "roll" or state == "away": break
		print("steering test ", mode, " -> ", state, " off ", off, " at ", pos.z, " on path ", on_path / fly_time)
	demo = true; go_fly(); queue.clear()
	var marks := [1500.0, 860.0, 700.0, 560.0, 440.0, 340.0, 230.0, 20.0, -200.0, -420.0]
	for i in 2400:
		t += 0.025; clock += 0.025; fly_in(0.025); queue.clear(); fade.color.a = 0; glass.set_shader_parameter("t", t)
		if marks.size() and pos.z < marks[0]: await snap(dir + "fly_%d.png" % int(marks[0] + 1000), 0); marks.pop_front()
		if state == "done": await snap(dir + "done.png", 0); break
	get_tree().quit()
func snap(f: String, n: int) -> void:
	fade.color.a = 0; RenderingServer.render_loop_enabled = true
	for i in 2 + n: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(f); RenderingServer.render_loop_enabled = false
