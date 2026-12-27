extends "res://scripts/flight.gd"
# COLD FRONT, Chapter: The Berlin Airlift (about 10 minutes)
# Order: briefing > cargo > corridor > candy > landing > street > ending > quiz > results
# flight.gd holds the cockpit, the fog landing and the shared tools. This file tells the story.

# ---------------------------------------------------------------- words a teacher may want to edit

const WORDS := {
	"b1": ["", "June 24, 1948. World War II is over. The winners have split Germany into four zones: American, British, French, and Soviet."],
	"b2": ["", "The Soviets control the east. Berlin sits deep inside their zone, about 100 miles from help."],
	"b3": ["", "The city is split too. The Americans, British, and French hold the western half."],
	"b4": ["", "Now the Soviets want them out. They block every road, every rail line, and every canal into West Berlin."],
	"b5": ["Advisor", "Mr. President, more than 2 million people are cut off. They have only a few weeks of food and coal left. We see three choices."],
	"lv1": ["Advisor", "If we leave, the Soviets take the whole city. Every ally in Europe will wonder if we would leave them too."],
	"lv2": ["", "The American plan was called containment. It meant stopping Soviet control from spreading. Leaving would fail that test."],
	"tr1": ["Advisor", "If we send armed trucks and the Soviets shoot back, we could be in World War III by morning."],
	"tr2": ["", "Some American commanders wanted to try it. Truman would not risk a war."],
	"fl1": ["Advisor", "There are three air routes into the city, each 20 miles wide. The Soviets agreed to them in writing."],
	"fl2": ["Advisor", "If they want to stop us, they will have to shoot first."],
	"fl3": ["", "Truman chose to stay, and to do it without starting a war. The Berlin Airlift began."],
	"l1": ["Mr. Scott", "Mr. Scott here. Welcome to Rhein-Main Air Base, Buccaneers. Your plane carries 10 tons. You decide what goes on it."],
	"l2": ["Mr. Scott", "Coal is needed for heat and power. Flour for bread. Medicine for the hospitals."],
	"l3": ["Mr. Scott", "That is 10 tons. Close her up and get in line."],
	"l4": ["", "In the real airlift, about two thirds of the weight was coal."],
	"v1": ["Co-pilot", "We're in the corridor. It's 20 miles wide, and the Soviets are watching. Keep us in the middle."],
	"v7": ["Co-pilot", "There's a plane every three minutes, day and night. Miss your spot, and you mess up the whole line."],
	"v8": ["Co-pilot", "Three years ago, guys like us were bombing this city. Now we're feeding it."],
	"v2": ["Co-pilot", "Fighters! Two of them, coming in fast!"],
	"v3": ["Co-pilot", "They're trying to scare us out of the lane. Hold her steady."],
	"v4": ["Co-pilot", "Here he comes again. Straight at us!"],
	"vh": ["Co-pilot", "He broke off! He blinked first."],
	"vd": ["Co-pilot", "We're sliding out of the corridor! Get us back in, or they can force us down."],
	"vt": ["Co-pilot", "If we turn back, the city goes hungry tonight. No. Bring her around. We keep going."],
	"v5": ["", "Soviet pilots buzzed the airlift again and again. But neither side wanted to fire the first shot."],
	"v6": ["Co-pilot", "There it is. Berlin."],
	"k1": ["Co-pilot", "See those kids by the fence? They watch us land all day. They never beg."],
	"k2": ["Co-pilot", "I've got some gum and candy bars. We could tie them to handkerchiefs, like little parachutes."],
	"k3": ["Co-pilot", "It's against the rules, though. Mr. Scott would have a fit. Your call."],
	"k4": ["Co-pilot", "Wiggle the wings, so they know it's us!"],
	"k5": ["Berlin child", "Look! Look! He's wiggling his wings!"],
	"k6": ["", "You were not alone. A pilot named Gail Halvorsen did this first. His boss was angry, until the newspapers loved it."],
	"k6b": ["", "You followed orders. But a pilot named Gail Halvorsen did it anyway. His boss was angry, until the newspapers loved it."],
	"k7": ["", "Soon it was official. Crews dropped more than 20 tons of candy, and many Berliners began to see old enemies as friends."],
	"r1": ["Mr. Scott", "Great flying. Now put your name on that report and turn it in."],
	"w1": ["", "Now it is November. Winter is coming, and so is the fog. The planes cannot stop."],
	"s1": ["", "That night, your cargo goes to work."],
	"sc1": ["", "Your coal keeps the power on. Windows light up across the neighborhood."],
	"sc0": ["", "You did not bring much coal. Most of these windows stay dark tonight."],
	"sf1": ["", "Your flour will be bread by morning."],
	"sf0": ["", "The bread line is long, and there is not enough for everyone."],
	"sm1": ["", "Your medicine has already reached the hospital."],
	"sm0": ["", "The hospital is still waiting for medicine."],
	"s2": ["", "No single plane could save the city. More than 270,000 flights did."],
	"e1": ["", "May 12, 1949. The Soviets give up. The roads into West Berlin open again."],
	"e2": ["", "A month earlier, 12 countries had signed a promise. An attack on one would be an attack on all. They called it NATO."],
	"e3": ["", "West Berlin stayed free. Containment had passed a major test, and nobody started a war."],
}
# Two questions, TEKS US.8A. The first answer listed is the correct one; the game shuffles them.
const QUIZ := [
	["q1", "How did the airlift fit the policy of containment?", ["It kept Soviet control from spreading to West Berlin.", "It forced Soviet troops out of East Germany.", "It traded West Berlin to the Soviets for peace.", "It kept American troops out of Europe."],
		"Containment meant stopping Soviet control from spreading. The airlift kept West Berlin free."],
	["q2", "What did the countries that formed NATO promise?", ["An attack on one member is an attack on all.", "Every member would share one army and one president.", "No member would ever trade with the Soviets.", "Germany would stay split into four zones."],
		"NATO was a promise to defend each other, so the Soviets would think twice."],
]
# Seconds into each line when a key word is spoken. tools/vo5.py works these out. If a line is re-recorded, update it here.
const CUES := {"b1": [8.57, 9.21, 10.04, 10.89], "b2": [0.35, 2.2, 4.26], "b3": [2.24, 2.72, 3.47, 4.5], "b4": [2.75, 3.54, 5.02, 5.69], "lv1": [0.74], "fl1": [0.57, 0.87, 1.21, 1.91], "e2": [1.28, 3.3, 5.21, 6.23], "l1": [5.11], "l2": [0.0, 2.8, 4.8]}
const COAL_GOAL := 5      # tons that count as "enough" in the street scene
const FLOUR_GOAL := 2
const MED_GOAL := 1

var run := 0
var skipping := false
var tscale := 1.0
var part := ""
var log_ := {}
var tries := 0
var read_on := false
var extra := false

var room: Node3D
var street: Node3D
var ramp: Node3D
var kids_root: Node3D
var pano_mat: ShaderMaterial
var m_map: ShaderMaterial
var m_card: ShaderMaterial
var m_nato: ShaderMaterial
var map_plane: MeshInstance3D
var card_plane: MeshInstance3D
var nato_plane: MeshInstance3D
var toys: Array = []
var toy_trucks: Array = []
var blocks: Array = []
var yaks: Array = []
var ypaths := [null, null]
var kids: Array = []
var chutes: Array = []
var cargo := {"coal": 0, "flour": 0, "med": 0}
var cargo_mats := {}
var cargo_nodes := {"coal": [], "flour": [], "med": []}
var flying: Array = []
var ramp_plane: Node3D
var ramp_mat: ShaderMaterial
var shop: ShaderMaterial
var hosp: ShaderMaterial
var snow: MultiMeshInstance3D
var convoy: Array = []
var over_plane: Node3D
var shot := {}
var anim := {}             # name -> [from, to, start, length]
var mus := {}
var mus_now := ""
var fx2: AudioStreamPlayer
var sfx := {}
var lane_p := 0.0
var lane_in := 0.0
var lane_t := 0.0
var wig := 0
var wig_last := 0
var dropped := false
var candy_bank := 0.0

var panel: PanelContainer
var pbox: VBoxContainer
var timer_bar: ProgressBar
var card: Control
var card_a: Label
var card_b: Label
var strip: Control
var picked := -1
var keys_n := 0
var cap_time := 0.0

# ---------------------------------------------------------------- setup

func _ready() -> void:
	for k in WORDS: LINES[k] = WORDS[k]
	super(); load_seen()
	build_room(); build_street(); build_ramp(); build_kids(); build_yaks(); build_more_ui(); build_more_audio()
	for n in [room, street, ramp]: n.visible = false
	go_title()
	var h := ""
	if OS.has_feature("web"): h = str(JavaScriptBridge.eval("location.hash", true))
	if h.begins_with("#part-"): start_part(h.trim_prefix("#part-"))
	if "--shots" in OS.get_cmdline_user_args(): auto_test()

func env(k: String) -> void:
	# time of day and weather for every outdoor scene
	var S: Array = {
		"fog": [0.0, 0.20, Vector3(0.5, 0.4, -0.7), Color(1, 0.8, 0.5), Vector3.ONE, Color(0.355, 0.415, 0.49), 0.0015],
		"evening": [1.0, 0.0, Vector3(-0.48, 0.34, -0.81).normalized(), Color(1.0, 0.76, 0.48), Vector3(0.72, 0.76, 0.88), Color(0.80, 0.74, 0.70), 0.00042],
		"morning": [1.0, 0.0, Vector3(-0.62, 0.52, 0.58).normalized(), Color(1.0, 0.88, 0.68), Vector3(0.80, 0.86, 0.98), Color(0.74, 0.79, 0.84), 0.0009],
		"night": [0.0, 0.03, Vector3(0.3, 0.6, 0.5), Color(0.5, 0.6, 1.0), Vector3(0.62, 0.68, 0.86), Color(0.10, 0.125, 0.18), 0.0050],
		"lane": [1.0, 0.0, Vector3(0.62, 0.42, -0.66), Color(1.0, 0.9, 0.7), Vector3.ONE, Color(0.86, 0.90, 0.95), 0.0002],
	}[k]
	var g := RenderingServer
	g.global_shader_parameter_set("day", S[0]); g.global_shader_parameter_set("lit", S[1]); set_sun(S[2], S[0] > 0.5); sun.light_color = S[3]; sun.light_energy = 1.5; sun.shadow_enabled = false; g.global_shader_parameter_set("sun_col", S[3]); g.global_shader_parameter_set("sky_mul", S[4])
	g.global_shader_parameter_set("fog_col", S[5]); g.global_shader_parameter_set("fog_dens", S[6]); g.global_shader_parameter_set("cloud", 0.0); g.global_shader_parameter_set("flash", 0.0)
	for b in beams: b.set_shader_parameter("light_dir", Vector3.UP)
	m_puff.set_shader_parameter("amount", 0.0); rain_node.visible = k == "fog"
	var on: bool = k == "fog" or k == "night"
	m_cock.set_shader_parameter("lamps", 1.0 if on else 0.28)

func only(n: Node3D, inside := false) -> void:
	# show one world, hide the rest
	for x in [sky_scene, berlin, room, street, ramp]: x.visible = x == n
	if n == ramp: berlin.visible = true
	cockpit.visible = inside
	glass.set_shader_parameter("wet", 1.0 if inside and part == "landing" else 0.0); glass.set_shader_parameter("wipers", 1.0 if inside and part == "landing" else 0.0)
	wcam.near = 0.05 if n == room else (0.25 if n == street or n == ramp else 0.6); wcam.far = 60.0 if n == room else 9000.0
	kids_root.visible = part == "candy"; trees_node.visible = true
	for l in lamp_nodes: l.visible = true
	res_min = 0.65 if n == room else 0.45; res = max(res, res_min)
	c54.visible = not inside; RenderingServer.global_shader_parameter_set("cloud", 0.0)
	ccam.transform = Transform3D(); shot = {}

func flat(size: Vector2, p: Vector3, m: Material, rot := 0.0) -> MeshInstance3D:
	var i := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = size; i.mesh = q; i.position = p; i.rotation.y = rot; i.material_override = m; return i

func build_room() -> void:
	room = Node3D.new(); vp.add_child(room)
	var base := {"light": tex("room_light.jpg"), "noise": tex("noise.png")}
	room.add_child(model("room", shader("room", {"tex": tex("room.jpg")})))
	room.add_child(flat(Vector2(3.56, 2.58), Vector3(0, 0.0012, 0), shader("table", base)))
	m_map = shader("table", base); m_map.set_shader_parameter("kind", 1); m_map.set_shader_parameter("map", tex("map_germany.jpg")); m_map.set_shader_parameter("ov1", tex("map_ov1.png")); m_map.set_shader_parameter("ov2", tex("map_ov2.png")); m_map.set_shader_parameter("zones", tex("map_zone.png")); m_map.set_shader_parameter("routes", tex("map_air.png"))
	m_card = shader("table", base); m_card.set_shader_parameter("kind", 2); m_card.set_shader_parameter("map", tex("map_berlin.jpg")); m_card.set_shader_parameter("ov1", tex("map_berlin_ov.png")); m_card.set_shader_parameter("zones", tex("map_berlin_zone.png"))
	m_nato = shader("table", base); m_nato.set_shader_parameter("kind", 3); m_nato.set_shader_parameter("map", tex("map_nato.jpg")); m_nato.set_shader_parameter("idx", tex("map_nato_ov.png"))
	map_plane = flat(Vector2(2.0, 2.0), Vector3(-0.15, 0.004, 0), m_map); card_plane = flat(Vector2(0.66, 0.66), Vector3(1.29, 0.005, -0.12), m_card, -0.07); nato_plane = flat(Vector2(2.42, 1.472), Vector3(0.02, 0.008, 0.12), m_nato, 0.012)
	for x in [map_plane, card_plane, nato_plane]: room.add_child(x)
	# pointers that appear with the words: a ring on Berlin, a distance line, a corridor label
	ring = shader("ring"); ring.render_priority = 3; room.add_child(flat(Vector2(0.42, 0.42), tab(Vector2(0.763, 0.381)) + Vector3(0, 0.006, 0), ring))
	var ma := tab(Vector2(0.534, 0.425)); var mb := tab(Vector2(0.752, 0.384)); mile_bar = MeshInstance3D.new(); var bx := BoxMesh.new(); bx.size = Vector3(0.011, 0.002, ma.distance_to(mb)); mile_bar.mesh = bx; mile_bar.material_override = shader("needle", {"bar": 1.0}); room.add_child(mile_bar); mile_bar.look_at_from_position((ma + mb) / 2 + Vector3(0, 0.004, 0), mb + Vector3(0, 0.004, 0), Vector3.UP)
	mile_txt = flat_text("100 miles", (ma + mb) / 2 + Vector3(-0.01, 0.012, 0.058), 0.085); wide_txt = flat_text("20 miles wide", tab(Vector2(0.50, 0.66)) + Vector3(0, 0.012, 0), 0.075)
	var mp: Array = [[Vector2(0.438, 0.206), Vector2(0.763, 0.376)], [Vector2(0.359, 0.416), Vector2(0.763, 0.381)], [Vector2(0.307, 0.760), Vector2(0.763, 0.387)]]
	var pm := shader("plane", {"sky": tex("sky_moon.jpg"), "noise": tex("noise.png"), "star": tex("star.png"), "ground": 0.0, "moon": Vector3(-0.2, 0.95, 0.1).normalized(), "key": Color(1.0, 0.86, 0.66)})
	for r in mp:
		for k in 3:
			var p := model("c54", pm); p.scale = Vector3.ONE * 0.0040; room.add_child(p); var sh := blob(0.10, 0.5); room.add_child(sh); toys.append({"n": p, "a": tab(r[0]), "b": tab(r[1]), "o": k / 3.0, "s": sh})
	var red := shader("table", base); red.set_shader_parameter("kind", 4)
	for q in [Vector2(0.534, 0.425), Vector2(0.514, 0.230), Vector2(0.449, 0.627), Vector2(0.594, 0.722)]:
		var n := Node3D.new(); n.position = tab(q); room.add_child(n); n.add_child(blob(0.17, 0.6))
		for i in 2:
			var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.115, 0.020, 0.020); b.mesh = bm; b.material_override = red; b.position.y = 0.022 + i * 0.012; b.rotation.y = 0.8 + i * 1.55; n.add_child(b)
		blocks.append(n)
	var olive := shader("table", base); olive.set_shader_parameter("kind", 4); olive.set_shader_parameter("paint", Color(0.42, 0.40, 0.22))
	for i in 4:
		var n := model("truck_far", truck_mat()); n.scale = Vector3.ONE * 0.013; room.add_child(n); toy_trucks.append(n)
	# red pieces that meet the trucks
	for i in 3:
		var b := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.012; cy.bottom_radius = 0.021; cy.height = 0.045; b.mesh = cy; b.material_override = red; b.position = tab(Vector2(0.590 + 0.004 * i, 0.412 + 0.022 * i)) + Vector3(0, 0.024, 0); room.add_child(b); toy_trucks.append(b)

var ring: ShaderMaterial
var mile_bar: MeshInstance3D
var mile_txt: Label3D
var wide_txt: Label3D
func flat_text(s: String, p: Vector3, size: float) -> Label3D:
	var l := sign_(s, p, 0.0, size, Color(1.0, 0.88, 0.55)); l.rotation.x = -PI / 2; l.outline_size = 26; l.outline_modulate = Color(0.10, 0.05, 0.02); l.render_priority = 5; l.outline_render_priority = 4; room.add_child(l); return l
func tab(uv: Vector2) -> Vector3: return Vector3(-0.15 + (uv.x - 0.5) * 2.0, 0.005, (uv.y - 0.5) * 2.0)
func blob(s: float, a: float) -> MeshInstance3D: return flat(Vector2(s, s), Vector3(0, 0.002, 0), shader("blob", {"col": Color(0, 0, 0, a)}))

func sign_(txt: String, p: Vector3, ry: float, size: float, col: Color) -> Label3D:
	var l := Label3D.new(); l.text = txt; l.font = f_b; l.font_size = 96; l.pixel_size = size / 96.0; l.position = p; l.rotation.y = ry; l.modulate = col; l.outline_size = 0; l.shaded = false; l.double_sided = false; return l

# ---- people: Microsoft Rocketbox characters (free, MIT) dressed for 1948, with recorded human motion
const CAST := {"boy": ["A", "B", "C"], "girl": ["A", "B", "C"], "crew": [""], "manA": [""], "manB": [""], "manC": [""], "womA": [""], "womB": [""], "womC": [""]}
const HATS := [Color(0.22, 0.20, 0.17), Color(0.29, 0.225, 0.145), Color(0.17, 0.19, 0.235), Color(0.27, 0.26, 0.235)]
const SCARF := [Color(0.42, 0.13, 0.10), Color(0.17, 0.22, 0.33), Color(0.46, 0.38, 0.25), Color(0.20, 0.27, 0.19)]
const SKIRTS := [Color(0.24, 0.085, 0.075), Color(0.15, 0.18, 0.26), Color(0.28, 0.22, 0.15)]
var folk: Array = []
var folk_n := 0
var people_mats := {}

func cloth_mat(key: String, p: Dictionary) -> ShaderMaterial:
	if not people_mats.has(key):
		if p.has("tex"): p.tex = load("res://people/" + p.tex)
		people_mats[key] = shader("skin", p)
	return people_mats[key]

func person(kind: String, p: Vector3, ry: float, par: Node3D, acts: Array, every := 2) -> Node3D:
	folk_n += 1; var n := folk_n; var o: Node3D = load("res://people/%s.glb" % kind).instantiate(); var v: String = CAST[kind][n % CAST[kind].size()]
	o.transform = Transform3D(Basis(Vector3.UP, ry).scaled(Vector3.ONE * (0.95 + 0.10 * fposmod(n * 0.618, 1.0))), p); par.add_child(o)
	var mi: MeshInstance3D = o.find_children("*", "MeshInstance3D", true, false)[0]; mi.extra_cull_margin = 0.6
	for i in mi.mesh.get_surface_count():
		var m: ShaderMaterial; var nm: String = mi.mesh.surface_get_material(i).resource_name
		match nm:
			"body": m = cloth_mat(kind + v, {"tex": kind + v + "_body.jpg"})
			"head": m = cloth_mat(kind + "h", {"tex": kind + "_head.jpg"})
			"hair": m = cloth_mat(kind + "r", {"tex": kind + "_hair.png", "kind": 1})
			"braid": m = cloth_mat("braid", {"kind": 2, "tint": Color(0.40, 0.27, 0.13)})
			"skirt": m = cloth_mat("skirt%d" % (n % 3), {"kind": 2, "tint": SKIRTS[n % 3]})
			_: m = cloth_mat("crewcap", {"kind": 2, "tint": Color(0.19, 0.185, 0.115)}) if kind == "crew" else (cloth_mat("scarf%d" % (n % 4), {"kind": 2, "tint": SCARF[n % 4]}) if kind.begins_with("wom") else cloth_mat("hat%d" % (n % 4), {"kind": 2, "tint": HATS[n % 4]}))
		mi.set_surface_override_material(i, m)
	par.add_child(flat(Vector2(1.0, 1.0), p + Vector3(0, 0.02, 0), shader("blob", {"col": Color(0, 0, 0, 0.35)}))) if every != 1 else null
	var ap: AnimationPlayer = o.find_children("*", "AnimationPlayer", true, false)[0]; ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for k in ap.get_animation_list(): ap.get_animation(k).loop_mode = Animation.LOOP_LINEAR
	var sk: Skeleton3D = o.find_children("*", "Skeleton3D", true, false)[0]; var lk = preload("res://scripts/look.gd").new(); sk.add_child(lk)
	folk.append({"o": o, "ap": ap, "e": every, "n": n, "lk": lk, "sp": 0.88 + 0.26 * fposmod(n * 0.382, 1.0)}); act(o, acts[n % acts.size()], 0.0); ap.advance(0.0); return o

func act(o: Node3D, a: String, blend := 0.5) -> void:
	for f in folk:
		if f.o == o:
			f.ap.play(a, blend); if blend == 0.0: f.ap.seek(fposmod(f.n * 1.37, f.ap.current_animation_length), true)

func folk_step(dt: float) -> void:
	# far-off people move at a lower rate, which keeps a Chromebook smooth
	var fr := Engine.get_process_frames()
	for f in folk:
		if f.e > 0 and (fr + f.n) % f.e == 0 and f.o.is_visible_in_tree(): f.ap.advance(dt * f.e * f.sp)

func set_sun(v: Vector3, on := true) -> void:
	RenderingServer.global_shader_parameter_set("sun_dir", v.normalized()); sun.visible = on; sun.look_at_from_position(Vector3.ZERO, -v.normalized(), Vector3.UP)

func build_street() -> void:
	street = Node3D.new(); vp.add_child(street); street.position = Vector3(0, 0, 5000)
	var noise := tex("noise.png"); var mc := city_mat(); street.add_child(model("street", mc)); beams.append(mc)
	var gm := ground_mat(); beams.append(gm); street.add_child(flat(Vector2(700, 700), Vector3(0, 0, -60), gm))
	var dome := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 100; sm.height = 200; dome.mesh = sm; var ms := shader("sky", {"noise": noise}); ms.render_priority = -100; dome.material_override = ms; dome.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5); street.add_child(dome)
	# bakery on the left, hospital at the far end
	shop = shader("shop"); hosp = shader("shop", {"panes": Vector2(8, 1), "col": Color(0.95, 0.90, 0.74)})
	var q := QuadMesh.new(); q.size = Vector2(6.6, 2.3)
	var w := MeshInstance3D.new(); w.mesh = q; w.material_override = shop; w.position = Vector3(-8.70, 1.75, -30); w.rotation.y = PI / 2; street.add_child(w)
	var bd := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.12, 0.75, 7.2); bd.mesh = bm; bd.material_override = shader("tree_solid"); bd.position = Vector3(-8.72, 3.35, -30); street.add_child(bd)
	street.add_child(sign_("BÄCKEREI", Vector3(-8.64, 3.35, -30), PI / 2, 0.62, Color(0.93, 0.76, 0.46)))
	var hq := QuadMesh.new(); hq.size = Vector2(13, 2.0)
	var hw := MeshInstance3D.new(); hw.mesh = hq; hw.material_override = hosp; hw.position = Vector3(0, 1.7, -125.35); street.add_child(hw)
	var hb := MeshInstance3D.new(); var hbm := BoxMesh.new(); hbm.size = Vector3(13.6, 1.3, 0.14); hb.mesh = hbm; hb.material_override = shader("tree_solid"); hb.position = Vector3(0, 3.6, -125.35); street.add_child(hb)
	street.add_child(sign_("KRANKENHAUS", Vector3(0, 3.6, -125.24), 0, 1.05, Color(0.92, 0.90, 0.82)))
	var line_ := ["womA", "manA", "womB", "girl", "manB", "womC", "boy", "womA", "manC", "womB"]
	for i in line_.size(): person(line_[i], Vector3(-7.75 + sin(i * 2.1) * 0.22, 0.16, -29.2 + i * 0.92), PI + sin(i * 1.7) * 0.35, street, ["look"] if line_[i] in ["girl", "boy"] else ["idle", "look"], 3)
	for a in [["manA", Vector3(6.9, 0.16, -52), 2.6], ["womC", Vector3(7.4, 0.16, -53.2), 0.6], ["manB", Vector3(-7.0, 0.16, -86), 0.1], ["womA", Vector3(-1.8, 0, -118), 0.0], ["manC", Vector3(1.6, 0, -119.5), PI]]: person(a[0], a[1], a[2], street, ["idle", "look"], 3)
	# lamps
	var S: Array = []
	for i in 6: S.append(Vector3(5.9 if i % 2 else -5.9, 4.6, -12.0 - i * 20.0))
	for q_ in S: street.add_child(flat(Vector2(13, 13), Vector3(q_.x * 0.8, 0.05, q_.z), shader("blob", {"col": Color(1.0, 0.66, 0.34, 0.20)})))
	street.add_child(flat(Vector2(8, 11), Vector3(-6.6, 0.19, -30), shader("blob", {"col": Color(1.0, 0.70, 0.36, 0.42)})))
	var pq := QuadMesh.new(); pq.size = Vector2.ONE
	for k in 2:
		var m := mm(pq, shader("lamp", {"mirror": float(k)}), S.size(), true)
		for i in S.size(): m.multimesh.set_instance_transform(i, Transform3D(Basis(), S[i] + Vector3(0, 0, 5000))); m.multimesh.set_instance_color(i, Color(1, 0.70, 0.36)); m.multimesh.set_instance_custom_data(i, Color(2.2, 0, 0, 0))
		m.top_level = true; street.add_child(m); lamp_nodes.append(m)
	var post := CylinderMesh.new(); post.top_radius = 0.05; post.bottom_radius = 0.09; post.height = 4.5
	for i in 6: var p := MeshInstance3D.new(); p.mesh = post; p.material_override = shader("tree_solid"); p.position = S[i] - Vector3(0, 2.3, 0); street.add_child(p)
	snow = mm(pq, shader("snow"), 520); snow.top_level = true
	for i in 520: snow.multimesh.set_instance_transform(i, Transform3D(Basis(), Vector3(randf() * 26, randf() * 14, randf() * 26))); snow.multimesh.set_instance_custom_data(i, Color(randf(), 0, 0, 0))
	street.add_child(snow)
	var mtk := truck_mat(0.5)
	for i in 6:
		var tr := model("truck" if i < 3 else "truck_far", mtk); street.add_child(tr); tr.add_child(flat(Vector2(4.2, 9.0), Vector3(0, 0.03, 0), shader("blob", {"col": Color(0, 0, 0, 0.6)}))); convoy.append(tr)
	var crowd := ["boy", "girl", "manA", "womA", "manC", "girl", "womB", "boy", "manB", "womC"]
	var g := Node3D.new(); g.name = "crowd"; street.add_child(g)
	for i in 22:
		var s := -1.0 if i % 2 else 1.0; var kd: String = crowd[(i * 7) % 10]; var kid := kd in ["boy", "girl"]; person(kd, Vector3(s * (6.3 + fmod(i * 0.77, 1.3)), 0.16, -9.0 - i * 2.15), -s * PI / 2 + sin(i * 3.0) * 0.4 + s * 0.45, g, ["cheer1", "cheer2", "wave", "cheer3"] if kid else ["clap", "wave", "cheer1", "clap"], 1 if i < 5 else (2 if i < 12 else 3))
	over_plane = model("c54", day_plane(0.0)); street.add_child(over_plane); dress_plane(over_plane)

func day_plane(door: float) -> ShaderMaterial:
	return shader("plane", {"sky": tex("sky_day.jpg"), "noise": tex("noise.png"), "star": tex("star.png"), "ground": 0.0, "door": door, "expo": 0.62, "moon": Vector3(-0.48, 0.34, -0.81).normalized(), "key": Color(1.0, 0.86, 0.66)})

func build_ramp() -> void:
	# Rhein-Main: an open stretch of the airfield with a line of planes and the cargo pile
	ramp = Node3D.new(); vp.add_child(ramp); ramp.position = Vector3(250, 0, -760)
	ramp_mat = day_plane(1.0); ramp_plane = Node3D.new(); ramp.add_child(ramp_plane); ramp_plane.position = Vector3(0, 3.4, 0)
	ramp_plane.add_child(model("c54", ramp_mat)); ramp_plane.add_child(model("gear", ramp_mat))
	var other := day_plane(0.0)
	for i in 5:
		var n := Node3D.new(); n.add_child(model("c54", other)); n.add_child(model("gear", other)); n.position = Vector3(18.0 + i * 5.0, 3.4, -44.0 - i * 38.0); n.rotation.y = 0.35; ramp.add_child(n); n.add_child(flat(Vector2(46, 38), Vector3(0, -3.36, 0), shader("blob", {"col": Color(0, 0, 0, 0.55)})))
	ramp.add_child(flat(Vector2(9, 36), Vector3(0, 0.03, 0), shader("blob", {"col": Color(0, 0, 0, 0.75)}))); ramp.add_child(flat(Vector2(44, 12), Vector3(0, 0.035, -1), shader("blob", {"col": Color(0, 0, 0, 0.5)})))
	var tr := model("truck", truck_mat()); tr.position = Vector3(-3.6, 0, 15.5); tr.rotation.y = 1.25; ramp.add_child(tr); tr.add_child(flat(Vector2(4.4, 9), Vector3(0, 0.04, 0), shader("blob", {"col": Color(0, 0, 0, 0.7)})))
	person("crew", Vector3(-4.6, 0, 7.4), 1.1, ramp, ["idle"], 1); person("crew", Vector3(-2.1, 0, 8.7), -2.2, ramp, ["look"], 1)
	# the pile: 10 tons of each could be chosen, so show 10 pieces of each kind
	var kinds := {"coal": [0, Vector3(-8.6, 0, 2.4)], "flour": [1, Vector3(-8.4, 0, 5.7)], "med": [2, Vector3(-8.6, 0, 9.0)]}
	for k in kinds:
		var m := shader("prop_item", {"tex": tex("cargo.png"), "cell": float(kinds[k][0])}); cargo_mats[k] = m; var c: Vector3 = kinds[k][1]
		ramp.add_child(flat(Vector2(3.2, 4.4), c + Vector3(0, 0.03, 0), shader("blob", {"col": Color(0, 0, 0, 0.6)})))
		for i in 10:
			var src: Node3D = load("res://models/props.glb").instantiate(); var o: MeshInstance3D = src.find_child(k, true, false); o.get_parent().remove_child(o); o.owner = null; src.queue_free(); o.material_override = m
			var h: float = {"coal": 0.40, "flour": 0.30, "med": 0.53}[k]; var lv := 0 if i < 5 else (1 if i < 8 else 2); var ix: int = i if i < 5 else (i - 5 if i < 8 else i - 8)
			var p := c + Vector3((ix / 3) * -0.74 + 0.3 - lv * 0.12, lv * h, (ix % 3) * 1.0 - 1.0 + lv * 0.45 + (0.5 if ix >= 3 else 0.0)); o.position = p; o.rotation.y = -PI / 2 + sin(i * 2.7) * 0.14; o.scale = Vector3.ONE * 1.12; o.set_meta("home", o.transform); ramp.add_child(o); cargo_nodes[k].append(o)

func build_kids() -> void:
	kids_root = Node3D.new(); berlin.add_child(kids_root); kids_root.position = Vector3(16, 0, 262); var noise := tex("noise.png")
	kids_root.add_child(model("rubble", shader("rubble", {"noise": noise, "grass": tex("t_grass.jpg"), "dirt": tex("t_ground.jpg"), "dirt_n": tex("t_ground_n.jpg"), "stone": tex("t_concrete.jpg")})))
	var L := [[-3.3, 1.4, 1.0], [-1.95, 1.68, 0.25], [-0.65, 1.58, -0.35], [0.75, 1.94, 0.35], [2.15, 1.64, -0.1], [3.6, 1.39, 0.9], [-5.0, 0.72, 1.9], [5.3, 0.8, 1.7], [-2.6, 1.34, 2.7], [1.6, 1.52, 2.5], [4.3, 0.75, 3.0], [-0.4, 1.75, 2.1]]
	for i in L.size(): kids.append(person("girl" if i in [1, 4, 6, 9, 10] else "boy", Vector3(L[i][0], L[i][1], L[i][2]), sin(i * 2.3) * 0.45, kids_root, ["look", "wave"], 1))
	# grass that moves in the wind
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var an := i * 2.4; var d := Vector3(cos(an), 0, sin(an)); var s := Vector3(-d.z, 0, d.x) * 0.0075; var h := 0.13 + 0.12 * fposmod(i * 0.618, 1.0); var p := d * 0.05 * (0.3 + fposmod(i * 0.37, 1.0)); var m := p + d * 0.03 + Vector3(0, h * 0.6, 0); var e := p + d * 0.10 + Vector3(0, h, 0)
		for q in [[p - s, 0.0], [p + s, 0.0], [m + s * 0.8, 0.6], [p - s, 0.0], [m + s * 0.8, 0.6], [m - s * 0.8, 0.6], [m - s * 0.8, 0.6], [m + s * 0.8, 0.6], [e, 1.0]]: st.set_uv(Vector2(0, q[1])); st.set_normal(Vector3.UP); st.add_vertex(q[0])
	var P: Array = preload("res://scripts/grass_pts.gd").P; var bl := mm(st.commit(), shader("blade"), P.size() / 3); bl.top_level = true; bl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in P.size() / 3: bl.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3.ONE * (0.7 + fposmod(i * 0.618, 1.0) * 1.1)), kids_root.position + Vector3(P[i * 3], P[i * 3 + 1] - 0.02, P[i * 3 + 2]))); bl.multimesh.set_instance_custom_data(i, Color(fposmod(i * 0.754, 1.0), 0, 0, 0))
	kids_root.add_child(bl)
	# leafy summer trees and the airfield fence
	var T := [[-15, 24, 1], [-24, 30, 0], [-33, 22, 2], [15, 27, 2], [24, 21, 0], [31, 33, 1], [-40, 34, 1], [40, 26, 0], [-20, -13, 2], [-30, -20, 0], [19, -17, 1], [28, -11, 0], [36, -24, 2], [-41, -14, 1], [-18, 8, 0], [21, 7, 2], [48, -16, 1], [-52, -24, 0], [-27, 6, 1], [30, 8, 1]]; var qd := QuadMesh.new(); qd.size = Vector2.ONE
	var tm := mm(qd, shader("leafy", {"tex": tex("leafy.png")}), T.size()); tm.top_level = true; tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; kids_root.add_child(tm)
	for i in T.size(): tm.multimesh.set_instance_transform(i, Transform3D(Basis(), kids_root.position + Vector3(T[i][0], 0, T[i][1]))); tm.multimesh.set_instance_custom_data(i, Color(fposmod(i * 0.618, 1.0), (T[i][2] + 0.5) / 3.0, float(i % 2), 0))
	var fq := QuadMesh.new(); fq.size = Vector2(120, 2.2); var fm := MeshInstance3D.new(); fm.mesh = fq; fm.material_override = shader("fence"); fm.position = Vector3(0, 1.1, -12.0); fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; kids_root.add_child(fm)
	var pc := CylinderMesh.new(); pc.top_radius = 0.035; pc.bottom_radius = 0.045; pc.height = 2.5; pc.radial_segments = 7
	var pn := mm(pc, truck_mat(), 41); pn.top_level = true; kids_root.add_child(pn)
	for i in 41: pn.multimesh.set_instance_transform(i, Transform3D(Basis(), kids_root.position + Vector3(-60 + i * 3, 1.25, -12.0)))
	for i in 60:
		var o := model("chute", shader("chute", {"seed": float(i)})); o.visible = false; berlin.add_child(o); chutes.append({"n": o, "p": Vector3.ZERO, "v": Vector3.ZERO, "t": 0.0, "on": false})
	for i in 3: var o := model("chute", shader("chute", {"seed": 100.0 + i * 1.6})); o.visible = false; berlin.add_child(o); heroes.append(o)
	over_berlin = Node3D.new(); var mp := day_plane(0.0); over_berlin.add_child(model("c54", mp)); over_berlin.add_child(model("gear", mp)); dress_plane(over_berlin); berlin.add_child(over_berlin); over_berlin.visible = false

var over_berlin: Node3D
var heroes: Array = []
var hero_t := -1.0

func build_yaks() -> void:
	pano_mat = sky_scene.get_node("dome").material_override
	var m := shader("yak", {"sky": tex("sky_day.jpg"), "noise": tex("noise.png")})
	for i in 2:
		var y := model("yak", m); y.visible = false; sky_scene.add_child(y); var d := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(3.1, 3.1); d.mesh = q; d.position = Vector3(0, 0, -4.35); d.material_override = shader("prop", {"ph": 1.0}); y.add_child(d); yaks.append(y)

func build_more_audio() -> void:
	for n in ["m_tension", "m_action", "m_hope"]:
		var p := AudioStreamPlayer.new(); var s: AudioStreamOggVorbis = load("res://audio/%s.ogg" % n); s.loop = true; p.stream = s; p.volume_db = -60; add_child(p); mus[n] = p
	for n in ["flyby", "thud", "click", "chime", "whoosh"]:
		var p := AudioStreamPlayer.new(); p.stream = load("res://audio/%s.ogg" % n); p.volume_db = {"flyby": -2.0, "thud": -8.0, "click": -10.0, "chime": -12.0, "whoosh": -12.0}[n]; add_child(p); sfx[n] = p

# ---------------------------------------------------------------- screens

class Strip extends Control:      # little route map at the top left
	var main
	func _draw() -> void:
		draw_style_box(main.sbox(Color(0.02, 0.03, 0.045, 0.74), 8), Rect2(Vector2.ZERO, size))
		var a := Vector2(24, 40); var b := Vector2(size.x - 24, 40); draw_line(a, b, Color(0.35, 0.55, 0.85, 0.40), 20); draw_line(a, b, Color(1, 1, 1, 0.35), 1.5)
		draw_string(main.f_b, Vector2(14, 22), "Frankfurt", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.9, 0.93, 0.97)); draw_string(main.f_b, Vector2(size.x - 54, 22), "Berlin", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.96, 0.8, 0.5))
		var p: Vector2 = a.lerp(b, main.lane_p) + Vector2(0, clampf(main.off.x / main.limit(), -1.3, 1.3) * 9); draw_colored_polygon(PackedVector2Array([p + Vector2(11, 0), p + Vector2(-7, 7), p + Vector2(-7, -7)]), Color(0.96, 0.78, 0.42))
		draw_string(main.f_m, Vector2(14, 72), "Air corridor, 20 miles wide", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.8, 0.85, 0.92))

func build_more_ui() -> void:
	# title extras
	var v: VBoxContainer = title.get_child(0); v.offset_top = -230; (v.get_child(1) as Label).text = "The Berlin Airlift, 1948"; (v.get_child(2) as Label).text = "Make the calls. Fly the plane. Keep a city alive.\nAbout 10 minutes. Steer with the arrow keys or the on-screen arrows."
	var h: HBoxContainer = v.get_child(4); h.add_theme_constant_override("separation", 12); h.get_child(0).pressed.disconnect(go_intro); h.get_child(0).pressed.connect(func(): log_ = {}; start_part("brief"))
	var cb := button("Continue", true); cb.name = "cont"; h.add_child(cb); cb.pressed.connect(func(): start_part(load_save()))
	var sp := Control.new(); sp.custom_minimum_size.y = 8; v.add_child(sp); var h2 := HBoxContainer.new(); h2.add_theme_constant_override("separation", 10); v.add_child(h2)
	var r := button("Read questions aloud: off"); r.pressed.connect(func(): read_on = not read_on; r.text = "Read questions aloud: " + ("on" if read_on else "off")); h2.add_child(r)
	var x := button("Extra time: off"); x.pressed.connect(func(): extra = not extra; x.text = "Extra time: " + ("on" if extra else "off")); h2.add_child(x)
	skip_b.pressed.disconnect(go_fly); skip_b.text = "Skip"; skip_b.offset_left = -106; skip_b.pressed.connect(func(): skipping = true; queue.clear(); voice.stop(); last_talk = 0)
	# choice panel
	panel = PanelContainer.new(); panel.add_theme_stylebox_override("panel", sbox(Color(0.03, 0.045, 0.07, 0.93), 10, 20)); panel.anchor_left = 0.5; panel.anchor_right = 0.5; panel.anchor_top = 1; panel.anchor_bottom = 1; panel.grow_horizontal = Control.GROW_DIRECTION_BOTH; panel.grow_vertical = Control.GROW_DIRECTION_BEGIN; panel.offset_top = -76; panel.offset_bottom = -76; root.add_child(panel); panel.hide()
	pbox = VBoxContainer.new(); pbox.add_theme_constant_override("separation", 12); panel.add_child(pbox)
	# place and date card
	card = VBoxContainer.new(); card.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(card, 0, 0, 40, 34, 700, 160); card_a = label("", 54, true); card_b = label("", 30, false, Color(0.96, 0.80, 0.50)); card.add_child(card_a); card.add_child(card_b); card.hide()
	for l in [card_a, card_b]: l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7)); l.add_theme_constant_override("shadow_offset_x", 2); l.add_theme_constant_override("shadow_offset_y", 2)
	strip = Strip.new(); strip.main = self; strip.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(strip, 0, 0, 16, 16, 266, 98); strip.hide()
	root.move_child(fade, 0)

func hide_all() -> void:
	super(); run += 1; skipping = false; tscale = 1.0; cap_hold = false
	if panel: panel.hide(); card.hide(); strip.hide()
	shot = {}; anim = {}; picked = -1; keys_n = 0
	for y in yaks: y.visible = false
	ypaths = [null, null]

func load_save() -> String:
	if not OS.has_feature("web"): return "brief"
	var s = JavaScriptBridge.eval("(function(){try{return localStorage.getItem('coldfront')||''}catch(e){return ''}})()", true)
	var d = JSON.parse_string(str(s)) if s else null
	if d is Dictionary and d.has("part"): log_ = d.get("log", {}); return d["part"]
	return ""
func save() -> void:
	if OS.has_feature("web"): JavaScriptBridge.eval("try{localStorage.setItem('coldfront'," + JSON.stringify(JSON.stringify({"part": part, "log": log_})) + ")}catch(e){}", true)

func go_title() -> void:
	part = "title"; hide_all(); state = "title"
	if room == null: return
	env("fog"); only(sky_scene); night_sky(); title.show(); fade.color.a = 1; fade_to = 0; music("m_tension", -15)
	var keep := log_; var s := load_save(); log_ = keep
	(title.get_child(0).get_child(4).get_node("cont") as Button).visible = s != "" and s != "brief"

func night_sky() -> void: set_pano("sky_moon.jpg", false)
func set_pano(n: String, d: bool) -> void:
	pano_mat.set_shader_parameter("tex", tex(n)); pano_mat.set_shader_parameter("bright", 1.0 if d else 0.0)
	for c in c54.find_children("*", "MeshInstance3D", true, false):
		var m := c.material_override as ShaderMaterial
		if m and m.shader.resource_path.ends_with("/plane.gdshader"): m.set_shader_parameter("sky", tex(n)); m.set_shader_parameter("expo", 0.66 if d else 1.0); m.set_shader_parameter("moon", Vector3(0.62, 0.42, -0.66) if d else Vector3(0.52, 0.42, -0.744)); m.set_shader_parameter("key", Color(1, 0.95, 0.85) if d else Color(0.63, 0.68, 0.75))

func allow_skip() -> void: skip_b.visible = seen.has(part)     # Skip appears only after this part has been finished once
var seen: Array = []
func load_seen() -> void:
	if not OS.has_feature("web"): return
	var d = JSON.parse_string(str(JavaScriptBridge.eval("(function(){try{return localStorage.getItem('coldfront_seen')||'[]'}catch(e){return '[]'}})()", true)))
	if d is Array: seen = d
func finished(p: String) -> void:
	if p in ["title", "done"] or seen.has(p): return
	seen.append(p)
	if OS.has_feature("web"): JavaScriptBridge.eval("try{localStorage.setItem('coldfront_seen'," + JSON.stringify(JSON.stringify(seen)) + ")}catch(e){}", true)

func start_part(p: String) -> void:
	finished(part); line_t = {}
	part = p; hide_all(); state = "cut"; clock = 0; fade.color.a = 1; fade_to = 0; allow_skip(); tries = 0; save()
	if not log_.has("cargo"): log_["cargo"] = {"coal": 6, "flour": 3, "med": 1}
	match p:
		"brief": part_brief()
		"cargo": part_cargo()
		"lane": part_lane()
		"candy": part_candy()
		"landing": part_landing()
		"street": part_street()
		"end": part_end()
		"quiz": part_quiz()
		_: go_title()

# ---------------------------------------------------------------- small storytelling tools

func music(n: String, db := -13.0) -> void: mus_now = n; mus_db = db
var mus_db := -13.0
func play(n: String) -> void: sfx[n].play(); mark("")
func wait(s: float) -> void:
	var e := t + s
	while t < e and not skipping: await get_tree().process_frame
func line(k: String, pad_ := 0.25) -> void:
	if skipping: return
	say(k); var r := run
	while (queue.size() > 0 or talking()) and r == run and not skipping: await get_tree().process_frame
	await wait(pad_)
func at(k: String, i: int) -> void:
	# wait until word number i of line k is being spoken
	var r := run
	while r == run and not skipping and (not line_t.has(k) or t < line_t[k] + CUES[k][i]): await get_tree().process_frame
func rest(pad_ := 0.25) -> void:
	# wait for the current line to finish
	var r := run
	while (queue.size() > 0 or talking()) and r == run and not skipping: await get_tree().process_frame
	await wait(pad_)
func glow_on(m: ShaderMaterial, p: String) -> void: slide(m, p, 0.0, 1.0, 0.25)
func glow_off(m: ShaderMaterial, L: Array) -> void:
	for p in L: slide(m, p, float(m.get_shader_parameter(p)) if m.get_shader_parameter(p) != null else 0.0, 0.0, 0.4)
func only_zone(m: ShaderMaterial, p: String) -> void:
	# light one zone and let the last one dim
	for q in ["us", "uk", "fr", "su"]:
		var now = m.get_shader_parameter(q); if q != p and now != null and float(now) > 0.0: slide(m, q, float(now), 0.0, 0.25)
	glow_on(m, p); play("click")
func blackout() -> void:
	fade_to = 1.0; var e := t + 0.45
	while t < e: await get_tree().process_frame
	fade.color.a = 1; fade_to = 0.0
func show_card(a: String, b: String) -> void:
	card_a.text = a; card_b.text = b; card.show(); card.modulate.a = 0; anim["card"] = [0.0, 1.0, t, 0.8]; card.set_meta("end", t + 5.0)
func cam(a: Vector3, la: Vector3, b: Vector3, lb: Vector3, d: float, fov := 42.0) -> void: shot = {"a": a, "la": la, "b": b, "lb": lb, "t": t, "d": d, "f": fov}
func slide(m: ShaderMaterial, p: String, a: float, b: float, d: float) -> void: anim[p + str(m.get_instance_id())] = [a, b, t, d, m, p]

func fit_panel() -> void:
	panel.reset_size(); var s := panel.size; panel.position = Vector2(root.size.x - s.x - 20.0 if panel.anchor_left > 0.9 else (root.size.x - s.x) / 2.0, root.size.y - 72.0 - s.y)
func side_panel(on: bool) -> void:
	panel.anchor_left = 1.0 if on else 0.5; panel.anchor_right = panel.anchor_left; panel.offset_left = -20.0 if on else 0.0; panel.offset_right = panel.offset_left; panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN if on else Control.GROW_DIRECTION_BOTH
func ptitle(txt: String, w := 760.0) -> void:
	side_panel(false)
	for c in pbox.get_children(): pbox.remove_child(c); c.queue_free()
	panel.custom_minimum_size.x = 0; var l := label(txt, 32, true); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = w; pbox.add_child(l)

func choose(prompt: String, opts: Array, aud := "", secs := 0.0, wide := false) -> int:
	# shows a question and waits for a tap, a click or a number key
	skipping = false; var r := run; ptitle(prompt, 760.0); picked = -1; keys_n = opts.size(); cap_box.hide(); skip_b.hide()
	var box: BoxContainer = VBoxContainer.new() if wide else HBoxContainer.new(); box.add_theme_constant_override("separation", 10); pbox.add_child(box)
	for i in opts.size():
		var b := button("%d.  %s" % [i + 1, opts[i]]); b.add_theme_font_size_override("font_size", 27); b.alignment = HORIZONTAL_ALIGNMENT_LEFT if wide else HORIZONTAL_ALIGNMENT_CENTER; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size.y = 58
		var s := sbox(Color(0.15, 0.21, 0.31), 7, 12); b.add_theme_stylebox_override("normal", s); var s2 := sbox(Color(0.24, 0.33, 0.48), 7, 12); b.add_theme_stylebox_override("hover", s2); b.add_theme_stylebox_override("pressed", s2); b.pressed.connect(func(): picked = i); box.add_child(b)
	if secs > 0 and not extra:
		timer_bar = ProgressBar.new(); timer_bar.show_percentage = false; timer_bar.custom_minimum_size.y = 8; timer_bar.max_value = secs; timer_bar.add_theme_stylebox_override("background", sbox(Color(1, 1, 1, 0.12), 4, 0)); timer_bar.add_theme_stylebox_override("fill", sbox(Color(0.95, 0.72, 0.32), 4, 0)); pbox.add_child(timer_bar)
	panel.show(); panel.reset_size(); if aud != "" and read_on: voice.stream = load("res://audio/%s.ogg" % aud); voice.play()
	var end := t + secs; mark("choice")
	while picked < 0 and r == run:
		if secs > 0 and not extra:
			timer_bar.value = end - t
			if t > end: picked = 0
		await get_tree().process_frame
	if r == run: play("click"); voice.stop(); panel.hide(); allow_skip(); keys_n = 0
	return picked

func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and keys_n > 0 and e.keycode >= KEY_1 and e.keycode < KEY_1 + keys_n: picked = e.keycode - KEY_1
	if e.pressed and e.keycode == KEY_SPACE and state == "candy" and drop_ready: dropped = true

# ---------------------------------------------------------------- 1. briefing

func reset_table() -> void:
	for k in ["us", "uk", "fr", "su", "air1", "air2", "air3", "wide", "one", "all_"]:
		for m in [m_map, m_card, m_nato]: m.set_shader_parameter(k, 0.0)
	for q in [mile_bar, mile_txt, wide_txt]: q.visible = false
	ring.set_shader_parameter("on", 0.0)
	for k in ["block", "air", "west", "fall", "red"]: m_map.set_shader_parameter(k, 0.0); m_card.set_shader_parameter(k, 0.0)
	for q in toys: q.n.visible = false; q.s.visible = false
	for q in toy_trucks: q.visible = false
	for q in blocks: q.visible = false
	nato_plane.visible = false; map_plane.visible = true; card_plane.visible = true; m_nato.set_shader_parameter("nato", 0.0); fly_toys = false; trucks_go = -1.0
var fly_toys := false
var trucks_go := -1.0

func part_brief() -> void:
	var r := run; env("night"); only(room); reset_table(); music("m_tension", -14); snd_mode = "room"
	show_card("The White House", "June 24, 1948")
	cam(Vector3(-0.75, 0.62, 1.55), Vector3(-0.45, 0.0, 0.25), Vector3(-0.12, 1.86, 1.36), Vector3(-0.12, 0, 0.16), 8.0); say("b1")
	for i in 4:
		await at("b1", i); if r != run: return
		only_zone(m_map, ["us", "uk", "fr", "su"][i]); await wait(0.3); mark("zone%d" % i)
	await rest(); if r != run: return
	say("b2"); cam(shot_pos(), shot_look(), Vector3(0.22, 1.30, 1.05), Vector3(0.20, 0, 0.02), 2.4); await at("b2", 1); if r != run: return
	glow_off(m_map, ["us", "uk", "fr", "su"]); ring.set_shader_parameter("on", 1.0); slide(m_map, "west", 0, 1, 0.4); play("click"); cam(shot_pos(), shot_look(), Vector3(0.30, 0.82, 0.66), Vector3(0.24, 0, -0.10), 3.2); await at("b2", 2); if r != run: return
	mile_bar.visible = true; mile_txt.visible = true; play("click"); mark("miles"); await rest(); if r != run: return
	mile_bar.visible = false; mile_txt.visible = false; ring.set_shader_parameter("on", 0.0); say("b3"); cam(shot_pos(), shot_look(), Vector3(1.20, 0.80, 0.50), Vector3(1.24, 0, -0.06), 2.0)
	for i in 3:
		await at("b3", i); if r != run: return
		only_zone(m_card, ["us", "uk", "fr"][i]); await wait(0.3); mark("sector%d" % i)
	await at("b3", 3); if r != run: return
	glow_off(m_card, ["us", "uk", "fr"]); slide(m_card, "west", 0, 1, 0.4); play("click"); mark("west"); await rest(); if r != run: return
	cam(Vector3(0.7, 0.9, 0.95), Vector3(0.3, 0, 0.0), Vector3(0.08, 0.86, 0.92), Vector3(0.06, 0, 0.10), 2.4); say("b4"); await at("b4", 0); if r != run: return
	slide(m_map, "block", 0, 1, 2.6)
	for i in 4:
		await at("b4", i); if r != run: return
		blocks[i].visible = true; anim["blk%d" % i] = [0.5, 0.005, t, 0.28, blocks[i], "y"]; await wait(0.28); if r != run: return
		play("thud")
	await rest(); if r != run: return
	ring.set_shader_parameter("on", 1.0)
	await line("b5"); if r != run: return
	ring.set_shader_parameter("on", 0.0)
	mark("brief"); var first := -1; var done := [false, false]
	while true:
		cam(shot_pos(), shot_look(), Vector3(0.1, 1.38, 1.62), Vector3(0.1, 0, 0.32), 2.0)
		var c := await choose("You advise President Truman. What should the United States do?" if first < 0 else "What else could the United States do?", ["Leave Berlin", "Send armed trucks", "Fly in supplies"], "q0"); if r != run: return
		if first < 0: first = c; log_["truman"] = ["Leave Berlin", "Send armed trucks", "Fly in supplies"][c]
		if c == 0:
			cam(shot_pos(), shot_look(), Vector3(0.95, 0.95, 0.80), Vector3(0.88, 0, -0.08), 3.0); say("lv1"); await at("lv1", 0); if r != run: return
			slide(m_map, "west", 1, 0, 1.4); slide(m_card, "west", 1, 0, 1.4); slide(m_map, "fall", 0, 1, 1.8); slide(m_card, "fall", 0, 1, 1.8); await rest(); if r != run: return
			mark("leave"); await line("lv2"); if r != run: return
			slide(m_map, "fall", 1, 0, 1); slide(m_card, "fall", 1, 0, 1); slide(m_map, "west", 0, 1, 1)
		elif c == 1:
			cam(shot_pos(), shot_look(), Vector3(0.02, 0.42, 0.42), Vector3(0.02, 0.0, -0.13), 2.2); trucks_go = 0.0
			for q in toy_trucks: q.visible = true
			await line("tr1"); if r != run: return
			mark("trucks"); play("thud"); await line("tr2"); if r != run: return
			for q in toy_trucks: q.visible = false
			trucks_go = -1
		else: break
	slide(m_map, "block", 1, 0.35, 2); music("m_hope", -13); cam(shot_pos(), shot_look(), Vector3(-0.05, 0.98, 1.05), Vector3(0.02, 0, 0.08), 3.0); say("fl1")
	for i in 3:
		await at("fl1", i); if r != run: return
		slide(m_map, "air%d" % (i + 1), 0, 1, 1.0); play("whoosh")
	await at("fl1", 3); if r != run: return
	slide(m_map, "wide", 0, 1, 0.3); wide_txt.visible = true; play("click"); await wait(0.6); mark("wide"); await rest(); if r != run: return
	slide(m_map, "wide", 1, 0, 0.4); wide_txt.visible = false; fly_toys = true
	for q in toys: q.n.visible = true; q.s.visible = true
	mark("airlift"); cam(shot_pos(), shot_look(), Vector3(0.02, 0.40, 0.52), Vector3(0.22, 0.0, -0.08), 5.0); await line("fl2"); if r != run: return
	cam(shot_pos(), shot_look(), Vector3(0.1, 1.55, 1.55), Vector3(0.1, 0, 0.1), 7.0); await line("fl3"); if r != run: return
	await blackout(); if r != run: return
	start_part("cargo")

# ---------------------------------------------------------------- 2. load the plane

func part_cargo() -> void:
	var r := run; env("morning"); set_sun(Vector3(-0.72, 0.52, 0.46)); only(ramp); sun.shadow_enabled = true; music("m_hope", -16); snd_mode = "field"; trees_node.visible = false; kids_root.visible = false
	for k in cargo: cargo[k] = 0
	for k in cargo_nodes:
		for o in cargo_nodes[k]: o.transform = o.get_meta("home"); o.visible = true; o.set_meta("f", null)
	show_card("Rhein-Main Air Base", "West Germany, July 1948"); var W := ramp.position
	cam(W + Vector3(-19, 1.6, -8), W + Vector3(0, 4.6, -4), W + Vector3(-18.6, 4.6, 7.6), W + Vector3(-2.0, 1.7, 9.6), 6.0, 50); await line("l1"); if r != run: return
	mark("ramp"); say("l2")
	for i in 3:
		await at("l2", i); if r != run: return
		for q in cargo_mats: slide(cargo_mats[q], "hi", 1.0 if q == ["coal", "flour", "med"][i - 1] and i > 0 else 0.0, 1.0 if q == ["coal", "flour", "med"][i] else 0.0, 0.3)
		play("click"); mark("pile%d" % i); await wait(0.35)
	await rest(); if r != run: return
	for q in cargo_mats: slide(cargo_mats[q], "hi", 1.0 if q == "med" else 0.0, 0.0, 0.4)
	if skipping: cam(shot.b, shot.lb, shot.b, shot.lb, 1.0, 50)
	skipping = false; cargo_panel(); mark("cargo_ui"); loaded = false
	while not loaded and r == run: await get_tree().process_frame
	if r != run: return
	panel.hide(); allow_skip(); log_["cargo"] = cargo.duplicate(); play("thud"); cam(shot_pos(), shot_look(), W + Vector3(-13, 2.0, 1.0), W + Vector3(-1.0, 3.6, 4.0), 5.0, 50); await line("l3"); if r != run: return
	await line("l4"); if r != run: return
	await blackout(); if r != run: return
	start_part("lane")
var loaded := false

func cargo_panel() -> void:
	ptitle("Choose 10 tons of cargo", 430.0); side_panel(true); skip_b.hide(); cap_box.hide()
	var rows := [["coal", "Coal", "Heat and electric power"], ["flour", "Flour", "Bread for hungry families"], ["med", "Medicine", "Supplies for hospitals"]]; var go := button("Take off", true); var tot := label("0 of 10 tons", 30, true, Color(0.96, 0.80, 0.50))
	var bars := {}
	var refresh := func():
		var s: int = cargo.coal + cargo.flour + cargo.med; tot.text = "%d of 10 tons" % s; go.disabled = s != 10; go.modulate.a = 1.0 if s == 10 else 0.35
		for k in bars: bars[k].text = str(cargo[k])
	for w in rows:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); pbox.add_child(h); var n := label(w[1], 30, true); var nv := VBoxContainer.new(); nv.add_theme_constant_override("separation", -4); nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(nv); nv.add_child(n); nv.add_child(label(w[2], 22, false, Color(0.80, 0.85, 0.92)))
		var k: String = w[0]; var a := button("–"); var c := label("0", 34, true); var b := button("+"); c.custom_minimum_size.x = 38; c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; bars[k] = c
		for q in [a, b]: q.custom_minimum_size = Vector2(56, 50); q.add_theme_font_size_override("font_size", 30); q.add_theme_stylebox_override("normal", sbox(Color(0.17, 0.24, 0.35), 7, 8))
		a.pressed.connect(func(): if cargo[k] > 0: cargo[k] -= 1; toss(k, false); refresh.call())
		b.pressed.connect(func(): if cargo.coal + cargo.flour + cargo.med < 10: cargo[k] += 1; toss(k, true); refresh.call())
		h.add_child(a); h.add_child(c); h.add_child(b)
	var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 20); tot.size_flags_horizontal = Control.SIZE_EXPAND_FILL; f.add_child(tot); f.add_child(go); pbox.add_child(f); go.pressed.connect(func(): loaded = true); refresh.call(); panel.show(); panel.reset_size()

func toss(k: String, up: bool) -> void:
	# move one piece between the pile and the cargo door
	var L: Array = cargo_nodes[k]; var o: MeshInstance3D = L[10 - cargo[k]] if up else L[9 - cargo[k]]
	var home: Transform3D = o.get_meta("home"); var door := Vector3(-0.6, 2.75 + randf() * 0.15, 3.7 + randf() * 1.0); o.visible = true
	flying = flying.filter(func(q): return q.o != o); flying.append({"o": o, "a": o.position, "b": door if up else home.origin, "t": 0.0, "hide": up, "r": home.basis}); play("whoosh" if up else "click")

# ---------------------------------------------------------------- 3. the corridor

func part_lane() -> void:
	var r := run; env("lane"); only(sky_scene, true); set_pano("sky_day.jpg", true); music("m_tension", -17); snd_mode = "fly"; state = "lane"; off = Vector2(6, 3); vel = Vector2.ZERO; lane_p = 0.0; lane_in = 0; lane_t = 0; bank = 0; pitch = 0; pos = Vector3(0, 0, 900); shake = 0
	gauge.show(); padbox.show(); strip.show(); skip_b.hide(); show_card("", ""); card.hide()
	await wait(0.8); await line("v1"); if r != run: return
	await wait(7.0); await line("v7"); await wait(8.0); if r != run: return
	music("m_action", -12); say("v2"); yak_go(0, [Vector3(60, 34, -1500), Vector3(24, 13, -420), Vector3(-7.5, 5.2, -30), Vector3(-26, 9, 240)], 5.0); await wait(1.1); if r != run: return
	yak_go(1, [Vector3(-160, 60, -1700), Vector3(-40, 20, -460), Vector3(11, 6.4, -34), Vector3(44, 24, 260)], 5.2); await wait(2.2); if r != run: return
	mark("yak1"); await wait(0.45); play("flyby"); await wait(0.9); wash(Vector2(9, -5)); await wait(0.7); if r != run: return
	wash(Vector2(-10, 4)); await line("v3"); if r != run: return
	await wait(2.0); if r != run: return
	play("flyby"); yak_go(0, [Vector3(-60, 6, 160), Vector3(-34, 4, 20), Vector3(-21, 2.4, -26), Vector3(-13.0, 3.0, -36)], 3.6); await wait(3.6); if r != run: return
	ypaths[0] = "wing"; await wait(2.0); mark("wing"); await wait(5.5); if r != run: return
	yak_go(0, [Vector3(-13, 3, -36), Vector3(-30, 14, -90), Vector3(-90, 60, -260), Vector3(-260, 120, -700)], 3.4); play("whoosh"); await wait(4.5); await line("v8"); await wait(6.0); if r != run: return
	yak_go(1, [Vector3(18, 26, -2600), Vector3(5, 8, -1200), Vector3(0.6, 3.0, -260), Vector3(0.5, 9.5, 60)], 7.0); await line("v4", 0.0); if r != run: return
	while ypaths[1] is Dictionary and yaks[1].position.z < -50.0 and r == run: await get_tree().process_frame
	tscale = 0.02; mark("headon")
	var c := await choose("He is flying straight at you. What do you do?", ["Hold your course", "Dodge", "Turn back"], "qv", 14.0); if r != run: return
	log_["fighter"] = ["Held course", "Dodged", "Tried to turn back"][c]; skip_b.hide(); tscale = 1.0; skipping = false; play("flyby"); await wait(1.0); if r != run: return
	wash(Vector2(6, -10)); shake = 0.7
	if c == 0: await wait(0.8); await line("vh")
	elif c == 1: vel += Vector2(27, 5); steer_help = 1.4; await line("vd"); steer_help = 0.0; await wait(5.0)
	else: vel += Vector2(-24, 3); steer_help = -1.6; await line("vt"); steer_help = 0.0; await wait(4.5)
	if r != run: return
	music("m_hope", -13); await line("v5"); if r != run: return
	while lane_p < 0.985 and r == run: lane_p = min(1.0, lane_p + 0.004); await get_tree().process_frame
	await line("v6"); if r != run: return
	log_["lane"] = int(round(100.0 * lane_in / max(lane_t, 0.1))); await blackout(); if r != run: return
	start_part("candy")
var steer_help := 0.0
func wash(v: Vector2) -> void: vel += v; shake = max(shake, 0.6)
func yak_go(i: int, p: Array, d: float) -> void: yaks[i].visible = true; ypaths[i] = {"p": p, "d": d, "t": 0.0}
func bez(p: Array, u: float) -> Vector3:
	# smooth path through four points
	var s: float = u * 3.0; var k: int = clampi(int(s), 0, 2); var f := s - k; var a: Vector3 = p[max(k - 1, 0)]; var b: Vector3 = p[k]; var c: Vector3 = p[k + 1]; var d: Vector3 = p[min(k + 2, 3)]
	return b.cubic_interpolate(c, a, d, f)

func lane_step(dt: float) -> void:
	stick = stick.lerp(read_stick(), 1.0 - exp(-dt * 6.0)); var g := Vector2(sin(t * 0.63) + 0.7 * sin(t * 1.37 + 1.0), 0.8 * sin(t * 0.81 + 2.0) + 0.5 * sin(t * 1.9)) * WIND
	vel += (stick * Vector2(12, 9) + g * Vector2(2.3, 1.6) + Vector2(steer_help * 7.0, 0)) * dt; vel *= exp(-dt * 0.75); off += vel * dt; off = off.limit_length(limit() * 1.25); lane_t += dt; lane_p = max(lane_p, min(0.97, lane_p + dt / 118.0))
	if off.length() < limit() * 0.8: lane_in += dt
	if off.length() > limit() * 0.75 and not talking() and queue.is_empty() and t - last_talk > 4.0: say("left" if off.x > 0 and abs(off.x) > abs(off.y) else ("right" if abs(off.x) > abs(off.y) else ("high" if off.y > 0 else "low")))
	shake = max(0.0, shake - dt * 0.5); bank = lerpf(bank, -stick.x * 0.20 - vel.x * 0.012 - g.x * 0.012, dt * 2.6); pitch = lerpf(pitch, stick.y * 0.03 + g.y * 0.004, dt * 2.0)
	for i in 2:
		var y: Node3D = yaks[i]; var p = ypaths[i]
		if p is Dictionary:
			p.t += dt / p.d; var u: float = p.t
			if u >= 1.0: ypaths[i] = null; y.visible = false; continue
			var a := bez(p.p, u); var b := bez(p.p, min(u + 0.02, 1.0)); var drift := Vector3(-off.x * 0.12, -off.y * 0.12, 0); y.position = a + drift; var d := b - a
			if d.length() > 0.01: y.look_at_from_position(y.position, y.position + d + (Vector3(0, 0, -abs(d.z) * 0.6 - 6) if a.z > -120 and d.z < 0 else Vector3.ZERO), Vector3.UP); y.rotate_object_local(Vector3.FORWARD, clampf(d.x * 0.10, -0.9, 0.9) * (1.0 if d.z < 0 else -1.0))
		elif p is String: y.visible = true; y.position = Vector3(-13.0 + sin(t * 0.9) * 0.8 - off.x * 0.12, 3.0 + sin(t * 1.3) * 0.5 - off.y * 0.12, -36 + sin(t * 0.6) * 1.2); y.rotation = Vector3(0.02 * sin(t), 0.03, 0.22 * sin(t * 2.6) * smoothstep(-0.2, 0.6, sin(t * 0.8)))
	cockpit_pose(Vector3(off.x * 0.12, off.y * 0.12, 0), Vector3(1.15, 1.10, 1.0), 9200.0)

func cockpit_pose(p: Vector3, out: Vector3, feet: float) -> void:
	var j := Vector3(sin(t * 31.0) + sin(t * 47.3), sin(t * 38.7) + sin(t * 53.1), sin(t * 29.0)) * (0.07 + shake)
	var head := Vector3(deg_to_rad(-4.0), 0, 0) + Vector3(j.y, j.x, j.z * 0.5) * 0.0011; ccam.position = Vector3(j.x * 0.0009 - bank * 0.05, j.y * 0.0012, 0); ccam.rotation = head
	var ac := Basis.from_euler(Vector3(pitch + j.y * 0.0016, -vel.x * 0.004 - off.x * 0.0012, bank + j.x * 0.0012)); wcam.fov = 60; wcam.position = p + Vector3(0, j.y * 0.012, 0); wcam.basis = ac * Basis.from_euler(head)
	var o := out * (0.92 + 0.08 * sin(t * 0.7)); m_cock.set_shader_parameter("outside", o); m_dial.set_shader_parameter("outside", o); m_dial.set_shader_parameter("roll", bank); m_dial.set_shader_parameter("pitch", pitch * 0.35)
	var fwd := (ac * Vector3(0, -0.055, -1)).normalized()
	for b in beams: b.set_shader_parameter("light_dir", fwd)
	for n in ["alt", "alt2"]: ndl[n].rotation.z = -TAU * feet / 10000.0
	for n in ["mph", "mph2"]: ndl[n].rotation.z = -deg_to_rad(20.0 + (180.0 - 40.0) / 180.0 * 320.0)
	var lim := limit(); ndl["v"].position.x = -0.26 - clampf(off.x / lim, -1, 1) * 0.03; ndl["h"].position.y = -0.49 - clampf(off.y / lim, -1, 1) * 0.03; gauge.queue_redraw(); strip.queue_redraw()

# ---------------------------------------------------------------- 4. the candy

var drop_ready := false
var cap_hold := false
func set_kids(up: bool, blend := 0.45) -> void:
	for i in kids.size(): act(kids[i], ["cheer1", "cheer2", "cheer3", "wave", "cheer2"][(i * 3) % 5] if up else ["look", "wave", "look"][i % 3], blend)
func part_candy() -> void:
	var r := run; env("evening"); only(berlin, true); music("m_hope", -15); snd_mode = "fly"; state = "candy"; off = Vector2.ZERO; vel = Vector2.ZERO; bank = 0; pitch = 0; shake = 0; pos = Vector3(0, 0, 2150); dropped = false; drop_ready = false; wig = 0; wig_last = 0; over_berlin.visible = false; set_kids(false, 0.0); skip_b.hide()
	for c in chutes: c.on = false; c.n.visible = false
	for o in heroes: o.visible = false
	show_card("Tempelhof Airport", "West Berlin, July 1948"); await line("k1"); if r != run: return
	mark("candy_view"); await line("k2"); if r != run: return
	await line("k3"); if r != run: return
	tscale = 0.12
	var c := await choose("What do you do?", ["Drop the candy", "Follow the rules"], "qk"); if r != run: return
	skip_b.hide(); tscale = 1.0; log_["candy"] = ["Dropped candy for the children", "Followed the rules"][c]
	if c == 0:
		say("k4"); padbox.show(); big_tip("Wiggle! Press left, right, left, right"); tscale = 0.35; var e := t + (30.0 if extra else 14.0)
		while wig < 4 and t < e and r == run: await get_tree().process_frame
		if r != run: return
		mark("wiggle"); panel.hide(); padbox.hide(); queue.clear(); cap_box.hide(); cap_hold = true; drop_ready = true; ptitle("Now!", 300); var b := button("Drop the candy (Space)", true); b.pressed.connect(func(): dropped = true); pbox.add_child(b); panel.show(); panel.reset_size(); e = t + (40.0 if extra else 15.0)
		while not dropped and t < e and r == run: await get_tree().process_frame
		if r != run: return
		panel.hide(); cap_hold = false; drop_ready = false; tscale = 1.0; play("whoosh"); await wait(0.5); if r != run: return
	await ground_shot(c == 0, r); if r != run: return
	await blackout(); if r != run: return
	start_part("landing")
func big_tip(s: String) -> void: ptitle(s, 560); panel.show(); panel.reset_size()

func ground_shot(drop: bool, r: int) -> void:
	await blackout(); if r != run: return
	state = "ground"; cockpit.visible = false; trees_node.visible = false; kids_root.visible = true; ccam.transform = Transform3D(); allow_skip(); snd_mode = "field"; over_berlin.visible = true; pass_t = 0.0; pass_drop = drop; pass_n = 0; hero_t = -1.0; var K := kids_root.position; sun.shadow_enabled = true; wcam.near = 0.2
	for l in lamp_nodes: l.visible = false
	# 1: low on the bricks with the children as the plane comes in
	cam(K + Vector3(2.7, 2.35, 5.2), K + Vector3(-0.7, 2.55, 0.2), K + Vector3(1.9, 2.5, 4.4), K + Vector3(-0.5, 2.75, 0.2), 4.2, 46); set_kids(drop)
	if drop: say("k5")
	await wait(1.6); mark("faces"); await wait(1.3); if r != run: return
	# 2: behind them, looking up as it roars over
	cam(K + Vector3(1.7, 2.25, -6.6), K + Vector3(-0.8, 7.4, 8), K + Vector3(0.7, 2.45, -5.4), K + Vector3(-1.6, 9.6, 7), 4.2, 62); play("flyby"); await wait(0.9); mark("overhead"); await wait(1.5); mark("chutes"); await wait(1.7); if r != run: return
	say("k6" if drop else "k6b"); if not drop: await wait(2.6); if r != run: return
	if not drop: pass_drop = true; pass_t = 2.5; pass_n = 0; set_kids(true); play("flyby")
	# 3: from in front, against the sun, with candy coming down everywhere
	cam(K + Vector3(3.2, 1.75, 7.6), K + Vector3(-0.2, 5.0, 0), K + Vector3(1.6, 1.8, 6.9), K + Vector3(-0.7, 4.2, 0), 6.0, 56); await wait(2.6); mark("backlit"); await wait(2.6); if r != run: return
	# 4: one parachute drifts right past us
	hero_t = 0.0; cam(K + Vector3(-2.6, 2.35, 5.9), K + Vector3(0.1, 3.7, 0.6), K + Vector3(-2.0, 2.4, 5.3), K + Vector3(0.2, 2.75, 0.6), 7.0, 42); say("k7"); await wait(2.4); mark("candy_close"); await wait(2.0); mark("kids_close")
	while (talking() or queue.size() > 0) and r == run and not skipping: await get_tree().process_frame
	await wait(1.0)
var pass_t := 99.0
var pass_drop := false
var pass_n := 0

func candy_step(dt: float) -> void:
	stick = stick.lerp(read_stick() if drop_ready == false else Vector2.ZERO, 1.0 - exp(-dt / max(tscale, 0.05) * 7.0)); pos.z = max(330.0, pos.z - SPEED * dt); var s := signf(stick.x) if abs(stick.x) > 0.5 else 0.0
	if s != 0 and s != wig_last and padbox.visible: wig += 1; wig_last = int(s); play("click")
	candy_bank = lerpf(candy_bank, -stick.x * 0.42, 1.0 - exp(-dt / max(tscale, 0.05) * 4.0)); bank = candy_bank + 0.02 * sin(t * 0.7); pitch = lerpf(pitch, deg_to_rad(-2.4), dt * 2)
	var h := SLOPE * (pos.z - TOUCH_Z) + EYE; cockpit_pose(Vector3(sin(t * 0.4) * 0.6, h, pos.z), Vector3(1.05, 0.86, 0.62), h * 3.28)

func ground_step(dt: float) -> void:
	pass_t += dt; var z := 262.0 + 58.0 * (4.6 - pass_t); var K := kids_root.position; over_berlin.position = Vector3(3.0, SLOPE * (z - TOUCH_Z) + 4.0, z); over_berlin.rotation = Vector3(-0.03, 0, 0.26 * sin(pass_t * 4.2) * smoothstep(4.2, 2.0, pass_t) if pass_drop else 0.0); over_berlin.visible = z > -500
	if pass_drop and pass_t > 2.9 and pass_n < chutes.size():
		while pass_n < int((pass_t - 2.9) * 23.0) and pass_n < chutes.size():
			var c = chutes[pass_n]; c.on = true; c.t = 0.0; c.p = over_berlin.position + Vector3(randf_range(-0.6, 0.6), -2.2, 9.0); c.v = Vector3(randf_range(-9.0, 8.0), -1, -40 + randf() * 26); c.n.visible = true; pass_n += 1
	for i in chutes.size():
		var c = chutes[i]
		if not c.on: continue
		c.t += dt; c.v = c.v.lerp(Vector3(-1.2 + sin(i * 1.7) * 1.0, -4.0 - 0.7 * sin(i * 2.3), -0.6 + cos(i * 2.9)), 1.0 - exp(-dt * 2.1)); c.p += c.v * dt; if c.p.y < 0.1: c.p.y = 0.1; c.v = Vector3.ZERO
		c.n.position = c.p; c.n.rotation = Vector3(0.22 * sin(c.t * 2.1 + i), i * 1.1, 0.22 * cos(c.t * 1.8 + i * 2)); c.n.scale = Vector3.ONE * 2.6 * smoothstep(0.0, 0.6, c.t)
	for f in folk:
		if f.o in kids: f.lk.target = over_berlin.global_position if pass_t < 5.6 else K + Vector3(-1.0 + sin(f.n) * 3.0, 7.0, 5.0); f.lk.amount = 1.0
	if hero_t >= 0.0:
		hero_t += dt
		for i in heroes.size():
			var o: Node3D = heroes[i]; var u: float = hero_t - i * 0.5; var g: Vector3 = [Vector3(-0.72, 3.85, 3.7), Vector3(1.9, 5.3, 1.2), Vector3(-2.6, 5.6, 0.9)][i]; o.visible = true; o.scale = Vector3.ONE * 1.3
			o.position = K + g + Vector3(sin(u * 0.9 + i) * 0.16, -u * [0.36, 0.45, 0.42][i], cos(u * 0.7 + i) * 0.08); o.rotation = Vector3(0.13 * sin(u * 1.9 + i) - 0.12, 0.35 + i * 1.6 + u * 0.12, 0.15 * cos(u * 1.6 + i * 2))

# ---------------------------------------------------------------- 5. the fog landing (built in flight.gd)

func part_landing() -> void:
	set_pano("sky_moon.jpg", false); env("fog"); only(sky_scene); music("m_tension", -15); snd_mode = "flight"; state = "intro"; show_card("Over Germany", "November 1948"); say("w1"); say("n2")
	if log_["cargo"].coal >= 5: say("c1")
func go_fly() -> void:
	super(); env("fog"); part = "landing"; only(berlin, true); kids_root.visible = false; over_berlin.visible = false
	for c in chutes: c.n.visible = false
	tries += 1; snd_mode = "flight"; fade_to = 0.0; music("m_tension", -19)
func finish(ok: bool) -> void:
	if not ok: super(false); return
	state = "after"; log_["landing"] = "Landed on try %d, %d feet from the center line" % [tries, int(round(abs(touch_off) * 3.28))]; after_landing()
func after_landing() -> void:
	var r := run; await blackout(); if r != run: return
	start_part("street")

# ---------------------------------------------------------------- 6. what the cargo did

func part_street() -> void:
	var r := run; env("night"); only(street); music("m_hope", -13); snd_mode = "night"; snow.visible = true; over_plane.visible = false; street.get_node("crowd").visible = false
	for i in convoy.size(): convoy[i].visible = i < 2; convoy[i].position = Vector3(4.4, 0, -40 - i * 11); convoy[i].rotation.y = PI
	var c: Dictionary = log_["cargo"]; var W := street.position; var ok := {"coal": c.coal >= COAL_GOAL, "flour": c.flour >= FLOUR_GOAL, "med": c.med >= MED_GOAL}
	shop.set_shader_parameter("on", 1.0 if ok.flour else 0.22); hosp.set_shader_parameter("on", 1.0 if ok.med else 0.12); lit_now = 0.03
	show_card("West Berlin", "That same night"); cam(W + Vector3(1.0, 7.5, 6), W + Vector3(-0.5, 5.5, -60), W + Vector3(0.3, 4.6, -10), W + Vector3(-0.5, 6.0, -60), 13.0, 52); await line("s1"); if r != run: return
	anim["lit"] = [0.03, clampf(0.06 + c.coal * 0.085, 0.08, 0.66), t, 5.0]; await line("sc1" if ok.coal else "sc0"); await wait(1.0); if r != run: return
	mark("street1"); cam(W + Vector3(-1.2, 1.75, -17.5), W + Vector3(-8.0, 1.9, -30), W + Vector3(-1.6, 1.8, -20.5), W + Vector3(-8.2, 1.9, -29.5), 7.0, 50); await wait(0.6); await line("sf1" if ok.flour else "sf0"); await wait(1.2); if r != run: return
	mark("street2"); cam(W + Vector3(3.4, 2.2, -100), W + Vector3(0, 5.2, -126), W + Vector3(1.0, 2.6, -107), W + Vector3(0, 4.8, -126), 7.0, 54); await wait(0.4); await line("sm1" if ok.med else "sm0"); await wait(1.0); if r != run: return
	mark("street3"); cam(W + Vector3(0, 9, -8), W + Vector3(0, 9, -70), W + Vector3(0, 15.5, 2), W + Vector3(0, 13, -70), 8.0, 52); await line("s2"); if r != run: return
	await wait(0.8); await blackout(); if r != run: return
	start_part("end")
var lit_now := 0.2

# ---------------------------------------------------------------- 7. the ending

func part_end() -> void:
	var r := run; env("morning"); only(street); sun.shadow_enabled = true; music("m_hope", -10); snd_mode = "field"; snow.visible = false; over_plane.visible = true; street.get_node("crowd").visible = true; var W := street.position; shop.set_shader_parameter("on", 0.9); hosp.set_shader_parameter("on", 0.8); state = "convoy"; conv_t = 0.0
	for x in convoy: x.visible = true; x.rotation.y = PI
	for l in lamp_nodes: l.visible = false
	show_card("The blockade ends", "May 12, 1949"); cam(W + Vector3(-2.2, 1.7, -3.5), W + Vector3(1.5, 3.4, -40), W + Vector3(-3.0, 2.3, -7.5), W + Vector3(1.8, 3.6, -40), 10.0, 56); await wait(0.6); await line("e1"); if r != run: return
	mark("convoy"); await wait(2.4); if r != run: return
	await blackout(); if r != run: return
	state = "cut"; env("night"); only(room); reset_table(); nato_plane.visible = true; map_plane.visible = false; card_plane.visible = false; snd_mode = "room"; show_card("NATO", "Signed April 4, 1949"); cam(Vector3(-0.05, 1.95, 1.15), Vector3(0.0, 0, 0.26), Vector3(0.12, 1.66, 0.98), Vector3(0.10, 0, 0.20), 11.0, 46); say("e2"); await at("e2", 0); if r != run: return
	for i in 12: m_nato.set_shader_parameter("nato", float(i + 1)); play("click"); await wait(0.15); if r != run: return
	await at("e2", 1); if r != run: return
	slide(m_nato, "one", 0, 1, 0.2); play("thud"); mark("one"); await at("e2", 2); if r != run: return
	slide(m_nato, "one", 1, 0, 0.2); slide(m_nato, "all_", 0, 1, 0.3); play("chime"); await wait(0.4); mark("all"); if r != run: return
	while (talking() or queue.size() > 0) and r == run and not skipping: await get_tree().process_frame
	if r != run: return
	mark("nato"); await wait(0.8); await blackout(); if r != run: return
	env("lane"); only(sky_scene); set_pano("sky_day.jpg", true); state = "outro"; clock = 0; snd_mode = "fly"; await line("e3"); mark("outro"); await wait(1.4); if r != run: return
	start_part("quiz")
var conv_t := 0.0

# ---------------------------------------------------------------- 8. questions and results

func part_quiz() -> void:
	var r := run; env("lane"); only(sky_scene); set_pano("sky_day.jpg", true); state = "outro"; clock = 9.0; snd_mode = "air"; music("m_hope", -17); var score := 0
	for i in QUIZ.size():
		var q: Array = QUIZ[i]; var ord := [0, 1, 2, 3]; ord.shuffle(); if read_on: ord = [0, 1, 2, 3]
		var c := ord[await choose("Question %d of %d.  %s" % [i + 1, QUIZ.size(), q[1]], ord.map(func(k): return q[2][k]), q[0], 0.0, true)] as int; if r != run: return
		var good := c == 0
		if good: score += 1; play("chime")
		log_["q%d" % (i + 1)] = ("Correct: " if good else "Missed. Chose: ") + q[2][c]
		skip_b.hide(); ptitle("Correct!" if good else "Not quite.", 760.0); var l := label(("" if good else "The answer: " + q[2][0] + "\n\n") + q[3], 28); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 760; pbox.add_child(l); var b := button("Next", true); picked = -1; b.pressed.connect(func(): picked = 0); pbox.add_child(b); panel.show(); panel.reset_size(); mark("feedback")
		while picked < 0 and r == run: await get_tree().process_frame
		if r != run: return
	log_["score"] = score; show_results()

func tons(n) -> String: return "1 ton" if int(n) == 1 else "%d tons" % int(n)
func report(nm: String) -> String:
	var c: Dictionary = log_["cargo"]; var d := Time.get_date_dict_from_system()
	return "Cold Front: The Berlin Airlift (TEKS US.8A)\nName: %s\nDate: %d/%d/%d\nScore: %d of %d\nQuestion 1. %s\nQuestion 2. %s\n\nMy choices\nTruman's options, first pick: %s\nCargo: %s coal, %s flour, %s medicine\nSoviet fighter: %s\nStayed in the corridor: %d%% of the time\nCandy: %s\nFog landing: %s" % [nm, d.month, d.day, d.year, log_.get("score", 0), QUIZ.size(), log_.get("q1", "-"), log_.get("q2", "-"), log_.get("truman", "-"), tons(c.coal), tons(c.flour), tons(c.med), log_.get("fighter", "-"), log_.get("lane", 0), log_.get("candy", "-"), log_.get("landing", "-")]

func show_results() -> void:
	skip_b.hide(); ptitle("Mission complete.  %d of %d questions correct" % [log_["score"], QUIZ.size()], 820.0)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); pbox.add_child(h); h.add_child(label("Your name:", 27, true)); var n := LineEdit.new(); n.custom_minimum_size = Vector2(380, 46); n.add_theme_font_override("font", f_m); n.add_theme_font_size_override("font_size", 26); n.max_length = 40; n.placeholder_text = "Type your name here"; n.add_theme_stylebox_override("normal", sbox(Color(0.90, 0.92, 0.95), 6, 9)); n.add_theme_stylebox_override("focus", sbox(Color(1, 1, 1), 6, 9)); n.add_theme_color_override("font_color", Color(0.06, 0.08, 0.12)); n.add_theme_color_override("font_placeholder_color", Color(0.35, 0.40, 0.48)); n.add_theme_color_override("caret_color", Color(0.06, 0.08, 0.12)); h.add_child(n)
	var x := TextEdit.new(); x.text = report(""); x.editable = false; x.custom_minimum_size = Vector2(820, 262); x.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY; x.add_theme_font_override("font", f_m); x.add_theme_font_size_override("font_size", 21); x.add_theme_color_override("font_readonly_color", Color(0.90, 0.93, 0.97)); x.add_theme_stylebox_override("read_only", sbox(Color(0.07, 0.10, 0.15), 6, 10)); pbox.add_child(x); n.text_changed.connect(func(s): x.text = report(s))
	var h2 := HBoxContainer.new(); h2.add_theme_constant_override("separation", 14); pbox.add_child(h2); var cs := label("Mr. Scott: " + LINES["r1"][1], 27, true, Color(0.96, 0.80, 0.50)); pbox.add_child(cs); pbox.move_child(cs, 1); var b := button("Copy my results", true); h2.add_child(b); var msg := label("Then paste them into Google Classroom.", 25); h2.add_child(msg)
	b.pressed.connect(func(): DisplayServer.clipboard_set(x.text); msg.text = "Copied! Paste into Google Classroom. If that fails, select the text and press Ctrl+C."; msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; msg.custom_minimum_size.x = 540; play("chime"))
	panel.show(); panel.reset_size(); part = "brief"; save(); part = "done"; mark("results"); voice.stream = load("res://audio/r1.ogg"); voice.play(); last_talk = t + voice.stream.get_length()

# ---------------------------------------------------------------- every frame

var snd_mode := "flight"
func step(dt: float) -> void:
	for n in mus:      # music fades
		var p: AudioStreamPlayer = mus[n]; var db: float = mus_db - (5.0 if talking() else 0.0) if n == mus_now else -60.0
		if db > -50 and not p.playing: p.play()
		p.volume_db = move_toward(p.volume_db, db, dt * (14.0 if db > p.volume_db else 24.0) + (40.0 if p.volume_db < -45 and db > -50 else 0.0) * dt * 3)
		if p.volume_db < -50 and db < -50 and p.playing: p.stop()
	run_anims()
	if cap_hold: cap_box.hide()
	if panel and panel.visible: fit_panel()
	if state in ["title", "intro", "fly", "roll", "away", "done", "after"] and room:
		if state == "after": quality(dt); fly_in(dt); fade.color.a = move_toward(fade.color.a, fade_to, dt * 2.6); snd(engine, -18); snd(wind, -20); snd(roll, -60); talk(); return
		super(dt); return
	if room == null: return
	quality(dt); talk(); fade.color.a = move_toward(fade.color.a, fade_to, dt * (1.3 if fade_to < 0.5 else 2.8)); glass.set_shader_parameter("t", t)
	var E: Array = {"room": [-60, -60], "field": [-27, -26], "night": [-60, -19], "fly": [-11, -21], "air": [-20, -24], "flight": [-12, -20]}[snd_mode]; snd(engine, E[0]); snd(wind, E[1]); snd(roll, -60); engine.pitch_scale = lerpf(engine.pitch_scale, 0.7 if snd_mode == "field" else 1.0 + 0.06 * stick.y, 0.05)
	var d := dt * tscale
	match state:
		"lane": lane_step(d)
		"candy": candy_step(d)
		"ground": ground_step(d)
		"convoy": convoy_step(d)
		"outro": outro_step()
		"cut": if room.visible: table_step(d)
	folk_step(d)
	if ramp.visible: ramp_step(d)
	if shot.size(): shot_step()

func run_anims() -> void:
	for k in anim.keys():
		var a: Array = anim[k]; var u := clampf((t - a[2]) / a[3], 0, 1); var v: float = lerpf(a[0], a[1], u * u if a.size() > 5 and a[5] == "y" else smoothstep(0, 1, u))
		if k == "card": card.modulate.a = v
		elif k == "lit": RenderingServer.global_shader_parameter_set("lit", v)
		elif a[5] == "y": a[4].position.y = v
		else: a[4].set_shader_parameter(a[5], v)
		if u >= 1: anim.erase(k)
	if card and card.visible and t > float(card.get_meta("end", 0.0)):
		card.modulate.a -= 0.03
		if card.modulate.a <= 0: card.hide()
func shot_u() -> float: var u := clampf((t - shot.t) / shot.d, 0, 1); return u * u * (3 - 2 * u)
func shot_pos() -> Vector3: return shot.a.lerp(shot.b, shot_u()) if shot.size() else wcam.position
func shot_look() -> Vector3: return shot.la.lerp(shot.lb, shot_u()) if shot.size() else Vector3.ZERO
func shot_step() -> void:
	var p := shot_pos(); var s: float = p.distance_to(shot_look()) * 0.0022; wcam.fov = shot.f; wcam.position = p + Vector3(sin(t * 0.9), sin(t * 1.27 + 1), 0) * s; wcam.look_at(shot_look() + Vector3(sin(t * 0.7 + 2), sin(t * 1.1), 0) * s)

func table_step(dt: float) -> void:
	if fly_toys:
		for q in toys:
			var u := fmod(q.o + t * 0.075, 1.0); var a: Vector3 = q.a; var b: Vector3 = q.b; var d := (b - a).normalized(); var h := 0.075 * smoothstep(0.0, 0.18, u) * smoothstep(1.0, 0.86, u) + 0.016; q.n.position = a.lerp(b, u) + Vector3(0, h, 0); q.n.rotation = Vector3(0.18 * (smoothstep(0.18, 0.0, u) - smoothstep(0.86, 1.0, u)), atan2(-d.x, -d.z), 0.03 * sin(t * 1.4 + q.o * 9)); q.s.position = a.lerp(b, u) + Vector3(h * 0.25, 0.003, h * 0.1); var k := smoothstep(0.0, 0.05, u) * smoothstep(1.0, 0.96, u); q.n.scale = Vector3.ONE * 0.0040 * max(k, 0.01); q.s.scale = Vector3.ONE * max(k, 0.01)
	if trucks_go >= 0.0:
		trucks_go += dt; var a := tab(Vector2(0.36, 0.416)); var b := tab(Vector2(0.563, 0.430)); var u: float = 1.0 - exp(-trucks_go * 0.55)
		for i in 4: var n: Node3D = toy_trucks[i]; var f: float = clampf(u - i * 0.17, -0.5, 1); n.position = a.lerp(b, f); var d := b - a; n.rotation.y = atan2(-d.x, -d.z)

func ramp_step(dt: float) -> void:
	for q in flying:
		q.t += dt / 0.75; var u: float = clampf(q.t, 0, 1); var e := u * u * (3 - 2 * u); q.o.position = q.a.lerp(q.b, e) + Vector3(0, sin(u * PI) * 1.5, 0); q.o.basis = q.r.rotated(Vector3.UP, sin(u * PI) * 0.8)
		if u >= 1.0 and q.hide: q.o.visible = false
		if u >= 1.0 and not q.hide: q.o.transform = q.o.get_meta("home")
	flying = flying.filter(func(q): return q.t < 1.0)

func convoy_step(dt: float) -> void:
	conv_t += dt
	for i in convoy.size(): convoy[i].position = Vector3(1.9, 0.03 * abs(sin(t * 7 + i)), -34.0 - i * 13.0 + conv_t * 5.2)
	over_plane.position = Vector3(-3, 34, -330 + conv_t * 30.0); over_plane.rotation = Vector3(0, PI, 0.06 * sin(t))

func outro_step() -> void:
	var a := t; c54.position = Vector3(sin(a * 0.31) * 0.5, sin(a * 0.43) * 0.45, 0); c54.rotation = Vector3(0.012 * sin(a * 0.4), 0, 0.03 * sin(a * 0.33)); var az := deg_to_rad(150.0 - clock * 3.2); var r := 31.0
	wcam.fov = 46; wcam.position = Vector3(sin(az) * r, 6.5, -cos(az) * r); wcam.look_at(Vector3(0, -3.0 if panel.visible else 0.0, 0)); ccam.transform = Transform3D()

# ---------------------------------------------------------------- developer: run the whole story and save pictures

var testing := false
var shot_n := 0
var want := ""
func mark(n: String) -> void:
	if testing and n != "": want = n
func auto_test() -> void:
	testing = true; RenderingServer.render_loop_enabled = false; var dir := "/root/work/shots/"; DirAccess.make_dir_recursive_absolute(dir); var a := OS.get_cmdline_user_args(); var from := "brief"; var bad := false
	for x in a:
		if x.begins_with("part="): from = x.trim_prefix("part=")
		if x == "alt": bad = true
	demo = true; var t0 := t; var picks := {"What do you do?": 1 if bad else 0}; var truman := [0, 1, 2]
	if from == "title": await snap(dir + "00_title.png", 1); get_tree().quit(); return
	start_part(from); var last := ""; var began := t
	while t - t0 < 900:
		await get_tree().process_frame
		if part != last: print("%6.1fs  part %s (previous took %.0fs)" % [t - t0, part, t - began]); last = part; began = t
		if want != "":
			var w := want; want = ""; shot_n += 1
			for i in (10 if w in ["choice", "cargo_ui", "results", "feedback"] else 1): await get_tree().process_frame
			var k := fade_to; await snap(dir + "%02d_%s_%s.png" % [shot_n, part, w], 0); fade_to = k
		if keys_n > 0 and picked < 0:
			if part == "brief": picked = truman.pop_front()
			elif part == "quiz": picked = 1
			else: picked = 1 if bad else 0
		if part == "quiz" and panel.visible and keys_n == 0: picked = 0
		if part == "cargo" and panel.visible and not loaded and cargo.coal == 0:
			for k in ([["coal", 2], ["flour", 8]] if bad else [["coal", 6], ["flour", 3], ["med", 1]]):
				for i in k[1]:
					cargo[k[0]] += 1; toss(k[0], true); await wait(0.12)
		if part == "cargo" and panel.visible and cargo.coal + cargo.flour + cargo.med == 10 and not loaded: mark("loaded"); await wait(0.1); loaded = true
		if state == "candy" and padbox.visible: pad = Vector2(1 if fmod(t, 1.2) < 0.6 else -1, 0)
		elif state == "candy":
			pad = Vector2.ZERO
			if drop_ready: dropped = true
		if part == "done": print("%6.1fs  finished; parts seen: " % (t - t0), seen); print(report("Test Student")); await snap(dir + "99_results.png", 0); break
	get_tree().quit()
