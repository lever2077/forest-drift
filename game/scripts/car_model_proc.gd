# Poly Cache cars: original designs built in code from a short spec each, to
# the same standard as the 350Z: a smooth lofted body (rounded sections along
# its length, wheel arches cut out over the physics' axles, the cockpit hollowed
# out), a rounded glasshouse with framed glass and pillars, panel seams, door
# handles, detailed lights and grille, and the 350Z's own interior, steering
# wheel, levers, rear-view mirror and wheels - so it works the same in VR.
extends "res://scripts/car_model.gd"

const CarModelExt = preload("res://scripts/car_model_ext.gd")

var def := {}          # the car's entry in profile.gd CARS ("proc" = its SPECS key)

# body: [z, half width, bottom y, top y, squareness]   (z: - = front, + = rear;
#        squareness 2 = round, 10+ = boxy)
# cabin: [z, roof half width, roof y]   (roof y 0 = down at the belt line: the
#        windscreen / rear glass run from there)
const SPECS := {
	# B - tall, stubby hatchback on a short body
	"kestrel": {
		# late-80s hot hatch: short boxy two-box body, big glass, near-upright tailgate
		# (hand-shaped further in car_model_kestrel.gd: black-framed glass, square
		# headlamps and grille, chunky bumpers with fog lamps, black arch flares and
		# skirts, roof spoiler, rear wiper, white mesh wheels)
		"body": [[-1.95, 0.84, 0.33, 0.72, 8.0], [-1.86, 0.93, 0.29, 0.79, 10.0], [-1.30, 0.97, 0.27, 0.86, 10.0],
			[-0.6, 0.97, 0.27, 0.90, 10.0], [1.0, 0.97, 0.27, 0.93, 10.0], [1.70, 0.96, 0.29, 0.94, 10.0], [1.82, 0.92, 0.32, 0.93, 8.0]],
		"cabin": [[-0.85, 0.70, 0.0], [-0.05, 0.66, 1.42], [1.50, 0.66, 1.40], [1.78, 0.68, 0.0]],
		"extras": ["kestrel_details"], "lights": "none",
		"rim": Color(0.93, 0.93, 0.92), "cab_n": 12.0, "cab_linear": true, "square_k": 0.6,
	},
	# S - squared-off coupe: flat panels, upright glass, ducktail
	"pique": {
		# late-70s wedge coupe: low sloping nose rising to a high tail, flat sides
		# (hand-shaped further in car_model_pique.gd: shoulder crease, pop-up
		# headlamps, black-framed glass with a thick rear pillar, tail-lamp band,
		# black bumpers and rubbing strips, flat dial wheels)
		"body": [[-2.12, 0.84, 0.33, 0.58, 8.0], [-2.03, 0.93, 0.29, 0.64, 10.0], [-1.30, 0.955, 0.27, 0.83, 10.0],
			[-0.40, 0.955, 0.27, 0.87, 10.0], [1.00, 0.96, 0.27, 0.90, 10.0], [1.90, 0.95, 0.29, 0.92, 10.0], [2.05, 0.90, 0.31, 0.91, 8.0]],
		"cabin": [[-0.80, 0.70, 0.0], [0.0, 0.66, 1.24], [0.95, 0.66, 1.23], [1.55, 0.70, 0.0]],
		"extras": ["pique_details", "ducktail", "twin_exhaust"], "lights": "none",
		"rim": Color(0.8, 0.81, 0.83), "cab_n": 16.0, "cab_linear": true, "square_k": 0.75,
	},
	# B - small curvy mid-engine classic
	"stiletto": {
		# late-60s mid-engine sports car: small, low and curvy, a short teardrop
		# cabin with a near-upright rear window, cut-off tail
		# (hand-shaped further in car_model_stiletto.gd: wing peaks and haunches,
		# flying-buttress sails, covered lamps, side scoops, quad round tail lamps,
		# split chrome bumpers, slotted wheels with spinners)
		"body": [[-1.98, 0.62, 0.30, 0.52, 2.4], [-1.84, 0.88, 0.26, 0.66, 2.8], [-1.3, 0.96, 0.25, 0.79, 3.0],
			[-0.3, 0.92, 0.25, 0.70, 3.0], [1.35, 0.99, 0.25, 0.84, 3.0], [1.85, 0.93, 0.28, 0.78, 3.4], [1.96, 0.86, 0.30, 0.74, 6.0]],
		"cabin": [[-0.55, 0.62, 0.0], [0.0, 0.56, 1.10], [0.82, 0.54, 1.08], [1.0, 0.56, 0.0]],
		"extras": ["stiletto_details", "oval_grille", "rear_louvres", "door_mirror"], "lights": "none",
		"rim": Color(0.8, 0.81, 0.83),
	},
	# A - mid-60s long-tail endurance racer: long low nose with a wide intake,
	# faired-in lamps, long glass fastback, very long tapering tail
	# (hand-shaped further in car_model_razorback.gd: louvred rear glass, racing
	# stripes, tail spoiler, mesh tail panel, racer details,
	# centre-lock magnesium wheels)
	"razorback": {
		"body": [[-2.25, 0.70, 0.25, 0.48, 2.6], [-2.1, 0.92, 0.24, 0.60, 3.0], [-1.3, 0.98, 0.24, 0.80, 3.2],
			[-0.3, 0.95, 0.24, 0.70, 3.2], [1.35, 1.0, 0.25, 0.84, 3.2], [2.0, 0.95, 0.27, 0.78, 3.2], [2.45, 0.84, 0.30, 0.72, 5.0]],
		"cabin": [[-0.6, 0.62, 0.0], [0.0, 0.56, 1.12], [0.5, 0.54, 1.11], [1.8, 0.48, 0.0]],
		"extras": ["razorback_details"], "lights": "none",
		"rim": Color(0.26, 0.27, 0.28), "cab_n": 3.2,
	},
	# S - angular muscle car: long bonnet with a scoop, wide haunches
	"bane": {
		# late-60s muscle coupe: long bonnet with a raised centre, short boot, hips
		# over the rear wheels, full-width mesh grille with round lamps, chrome
		# (hand-shaped further in car_model_bane.gd: sculpted bonnet, shoulder
		# crease, pillarless hardtop glass, chrome details, five-spoke wheels)
		"body": [[-2.36, 0.86, 0.30, 0.80, 8.0], [-2.30, 0.91, 0.28, 0.85, 9.0], [-1.3, 0.92, 0.27, 0.88, 9.0],
			[-0.3, 0.905, 0.27, 0.89, 9.0], [0.6, 0.91, 0.27, 0.90, 9.0], [1.35, 0.945, 0.27, 0.91, 9.0],
			[2.2, 0.93, 0.29, 0.90, 9.0], [2.34, 0.90, 0.32, 0.88, 8.0]],
		"cabin": [[-0.30, 0.70, 0.0], [0.30, 0.66, 1.30], [0.95, 0.66, 1.29], [1.62, 0.72, 0.0]],
		"extras": ["muscle_grille", "chrome_bumpers", "chrome_trim", "bane_details", "twin_exhaust"], "lights": "none",
		"rim": Color(0.92, 0.92, 0.94), "cab_n": 18.0, "cab_linear": true, "square_k": 0.45,
	},
	# A - supercar with twin fins on the rear deck (body tall enough to cover the wheels)
	"fenrir": {
		# late-60s endurance racer: very low body, tall rounded humps over all
		# four wheels (covered lamps in the front ones), low wraparound canopy,
		# wide nose intake, tail fins, gold wheels and a racing number
		# (hand-shaped further in car_model_fenrir.gd: humps sculpted into the body,
		# covered lamps, side scoops, slim fins)
		"body": [[-2.25, 0.80, 0.24, 0.46, 3.0], [-2.1, 0.95, 0.24, 0.56, 3.4], [-1.3, 0.99, 0.24, 0.66, 3.4],
			[0.0, 0.99, 0.24, 0.64, 3.4], [1.35, 1.0, 0.25, 0.70, 3.4], [2.0, 0.98, 0.27, 0.70, 3.0], [2.2, 0.92, 0.30, 0.66, 2.6]],
		"cabin": [[-0.70, 0.60, 0.0], [0.0, 0.56, 1.16], [0.55, 0.54, 1.15], [1.25, 0.56, 0.0]],
		"extras": ["racer_nose", "fenrir_details", "ducktail", "twin_exhaust"], "lights": "none",
		"rim": Color(0.85, 0.62, 0.15), "number": "7", "cab_n": 9.0, "cab_linear": true,
	},
	# D - chunky box van with a roof rack and a bull bar
	"mark1": {
		# boxy off-roader: upright windscreen, flat sides and roof, high off the
		# ground, round lamps in a slotted grille, black flares, spare wheel
		"body": [[-2.0, 0.90, 0.40, 1.12, 12.0], [-1.92, 0.95, 0.36, 1.18, 14.0], [1.85, 0.96, 0.36, 1.2, 14.0], [1.95, 0.93, 0.38, 1.2, 12.0]],
		# (hand-shaped further in car_model_mark1.gd: black hardtop, four doors,
		# mirrors, latches, tall tail lamps, off-road tyres on bronze rims)
		"cabin": [[-0.90, 0.84, 0.0], [-0.58, 0.86, 1.86], [1.80, 0.87, 1.88], [1.90, 0.87, 0.0]],
		"extras": ["offroad_grille", "fender_flares", "offroad_bumper", "side_steps", "spare_wheel", "boxius_details", "single_exhaust"], "lights": "none",
		"rim": Color(0.45, 0.36, 0.22), "square_k": 0.8, "cab_n": 22.0, "cab_linear": true,
	},
}


const WHEEL_ARCH := 0.42           # wheel arch radius around each axle
const AXLES_Z := [-1.30, 1.35]     # front / rear axle (body local z)
const RING := 72                   # points round each body section
const STATIONS := 150              # body sections along the length
const BELT_S := 0.62               # sin(section angle) where the glasshouse meets the body
const FLOOR_Y := 0.3               # cockpit floor (the body is hollowed out under the cabin)
const CAB_PTS := 33                # points across each cabin section
const CAB_N := 60                  # cabin sections along its length
const CAB_PIECE := 0.005           # window edges split cabin faces down to pieces this size (m)

# the right model for a car (built-in 350Z, downloaded body kit, or one of these)
static func create(p_def: Dictionary) -> Node3D:
	var kind := String(p_def.get("model", ""))
	if kind == "proc":
		# a car with its own hand-shaped script (car_model_<id>.gd) uses that
		var own := "res://scripts/car_model_%s.gd" % String(p_def.get("proc", ""))
		var m = (load(own) if ResourceLoader.exists(own) else load("res://scripts/car_model_proc.gd")).new()
		m.def = p_def
		return m
	if kind != "":
		var e = CarModelExt.new()
		e.def = p_def
		return e
	return load("res://scripts/car_model.gd").new()

# ---------------------------------------------------------------- shape maths
# smooth curve through the keys (cubic Hermite, like the 350Z's profile curves)
static func _interp(keys: Array, z: float, i: int) -> float:
	var n := keys.size()
	if z <= float(keys[0][0]):
		return float(keys[0][i])
	if z >= float(keys[n - 1][0]):
		return float(keys[n - 1][i])
	for k in n - 1:
		var x0: float = keys[k][0]
		var x1: float = keys[k + 1][0]
		if z <= x1:
			var y0: float = keys[k][i]
			var y1: float = keys[k + 1][i]
			var ym: float = keys[maxi(k - 1, 0)][i]
			var yp: float = keys[mini(k + 2, n - 1)][i]
			var xm: float = keys[maxi(k - 1, 0)][0]
			var xp: float = keys[mini(k + 2, n - 1)][0]
			var t := (z - x0) / maxf(x1 - x0, 0.0001)
			var m0: float = (y1 - ym) / maxf(x1 - xm, 1e-4) * (x1 - x0)
			var m1: float = (yp - y0) / maxf(xp - x0, 1e-4) * (x1 - x0)
			var t2 := t * t
			var t3 := t2 * t
			return (2 * t3 - 3 * t2 + 1) * y0 + (t3 - 2 * t2 + t) * m0 + (-2 * t3 + 3 * t2) * y1 + (t3 - t2) * m1
	return float(keys[n - 1][i])

static func arch_y(z: float) -> float:
	var y := -1.0
	for za in AXLES_Z:
		var d: float = absf(z - float(za))
		if d < WHEEL_ARCH:
			y = maxf(y, AXLE_Y + sqrt(WHEEL_ARCH * WHEEL_ARCH - d * d))
	return y

# body section at z: [half width, bottom y (arches cut out), top y, squareness]
static func section(spec: Dictionary, z: float) -> Array:
	var b: Array = spec["body"]
	var top := _interp(b, z, 3)
	var bot := minf(maxf(_interp(b, z, 2), arch_y(z)), top - 0.12)
	# squareness pulled towards round (2): crowned bonnet and rounded flanks, even on the boxy cars
	return [_interp(b, z, 1), bot, top, 2.0 + (_interp(b, z, 4) - 2.0) * float(spec.get("square_k", 0.3))]

static func _se(v: float, n: float) -> float:   # superellipse curve
	return signf(v) * pow(absf(v), 2.0 / n)

static func ring_pt(sec: Array, a: float) -> Vector2:
	var hw: float = sec[0]
	var bot: float = sec[1]
	var top: float = sec[2]
	var n: float = sec[3]
	var mid := (bot + top) * 0.5
	var hh := (top - bot) * 0.5
	return Vector2(hw * _se(cos(a), n), mid + hh * _se(sin(a), n))

# the belt line at z: where the glasshouse sits on the body (right side)
static func belt(spec: Dictionary, z: float) -> Vector2:
	return ring_pt(section(spec, z), asin(BELT_S))

static func cabin_roof_y(spec: Dictionary, z: float) -> float:
	var c: Array = spec["cabin"]
	if z < float(c[0][0]) or z > float(c[c.size() - 1][0]):
		return 0.0
	return _interp(c, z, 2)

# side view outline for the cache cards: Dictionary {"top": [Vector2 (z, y)], "bottom": [...]}
static func side_profile(proc_id: String) -> Dictionary:
	var spec: Dictionary = SPECS.get(proc_id, SPECS["kestrel"])
	var b: Array = spec["body"]
	var z0: float = b[0][0]
	var z1: float = b[b.size() - 1][0]
	var top := []
	var bottom := []
	for i in 41:
		var z := lerpf(z0, z1, i / 40.0)
		var sec := section(spec, z)
		top.append(Vector2(z, maxf(float(sec[2]), cabin_roof_y(spec, z))))
		bottom.append(Vector2(z, float(sec[1])))
	return {"top": top, "bottom": bottom}

# ---------------------------------------------------------------- build
var spec: Dictionary

func build() -> void:
	spec = (SPECS.get(String(def.get("proc", "kestrel")), SPECS["kestrel"]) as Dictionary).duplicate(true)
	# a cabin key at roof height 0 means "down at the belt line": put it at the
	# real belt height, so the curve through the keys starts rising from the
	# belt straight away (otherwise half the windscreen is squashed flat into it)
	var ck: Array = spec["cabin"]
	for key in ck:
		key[2] = maxf(float(key[2]), belt(spec, float(key[0])).y)
	_make_materials()
	(mats["rim"] as StandardMaterial3D).albedo_color = spec.get("rim", Color(0.7, 0.7, 0.7))
	body = Node3D.new()
	body.name = "Body"
	add_child(body)
	var mb := MB.new()
	_build_body(mb)
	_build_glasshouse(mb)
	_build_seams(mb)
	_build_lights(mb)
	for e in spec.get("extras", []):
		_build_extra(mb, String(e))
	var shell_mi := MeshInstance3D.new()
	shell_mi.name = "Shell"   # dents and the crumple frame work on it
	shell_mi.mesh = mb.build(mats)
	body.add_child(shell_mi)
	if spec.has("number"):
		_build_number(String(spec["number"]))
	_build_cockpit()
	_build_wheels()           # the 350Z's wheels (tyre, rim, disc, caliper) in this car's rim colour
	var ze := _z_ends()
	var fsec := section(spec, ze.x)
	for side in [1.0, -1.0]:
		var sl := SpotLight3D.new()
		sl.position = Vector3(float(fsec[0]) * 0.6 * side, lerpf(float(fsec[1]), float(fsec[2]), 0.62), ze.x - 0.05)
		sl.rotation = Vector3(-0.06, 0, 0)
		sl.spot_range = 70.0
		sl.spot_angle = 28.0
		sl.spot_attenuation = 0.8
		sl.light_energy = 6.0
		sl.light_color = Color(1.0, 0.95, 0.85)
		sl.shadow_enabled = false
		sl.visible = false
		body.add_child(sl)
		head_lights.append(sl)

# a white racing-number roundel lying on the bonnet
func _build_number(num: String) -> void:
	var c: Array = spec["cabin"]
	var ze := _z_ends()
	var zc := lerpf(ze.x, float(c[0][0]), 0.45)
	var ya := float(section(spec, zc - 0.2)[2])
	var yb := float(section(spec, zc + 0.2)[2])
	var tilt := atan2(ya - yb, 0.4)
	var disc := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.21
	cm.bottom_radius = 0.21
	cm.height = 0.004
	cm.radial_segments = 40
	disc.mesh = cm
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.95, 0.95, 0.93)
	wm.roughness = 0.4
	disc.material_override = wm
	disc.position = Vector3(0, maxf(ya, yb) + 0.012, zc)   # just above the highest point under it
	disc.rotation = Vector3(tilt, 0, 0)
	body.add_child(disc)
	var lbl := Label3D.new()
	lbl.text = num
	lbl.font_size = 160
	lbl.pixel_size = 0.0018
	lbl.modulate = Color(0.05, 0.05, 0.06)
	lbl.outline_size = 0
	lbl.double_sided = true
	lbl.position = disc.position + Vector3(0, 0.004, 0)
	lbl.basis = Basis(Vector3.RIGHT, -PI / 2 + tilt) * Basis(Vector3.BACK, PI)   # flat on the bonnet (same tilt as the disc), upright when seen from the front
	body.add_child(lbl)

func _z_ends() -> Vector2:
	var b: Array = spec["body"]
	return Vector2(float(b[0][0]), float(b[b.size() - 1][0]))

# how much of the section at z is cut away for the cockpit (0 = solid, 1 = open)
func _cockpit_k(z: float) -> float:
	var c: Array = spec["cabin"]
	var z0 := float(c[0][0]) + 0.16
	var z1 := float(c[c.size() - 1][0]) - 0.16
	return sstep(z0, z0 + 0.1, z) * sstep(z1, z1 - 0.1, z)

func _body_point(z: float, a: float) -> Vector3:
	var sec := section(spec, z)
	var p := ring_pt(sec, a)
	var k := _cockpit_k(z)
	if k > 0.0 and sin(a) > BELT_S:
		# open cockpit: above the belt line the section drops to the floor, just
		# inside the belt (a tub the interior sits in, open to the glasshouse)
		var bl := ring_pt(sec, asin(BELT_S))
		var x := signf(p.x) * minf(absf(p.x), bl.x - 0.03)
		# (the floor stays above the wheel arches where the cabin runs over them)
		p = p.lerp(Vector2(x, maxf(FLOOR_Y, arch_y(z) + 0.04)), k)
	return Vector3(p.x, p.y, z)

# the lofted body shell: smooth, closed at both ends, with the cockpit open
func _build_body(mb) -> void:
	var ze := _z_ends()
	var grid := []   # [station][ring] -> Vector3
	var cols := []
	for s in STATIONS + 1:
		# more sections near the ends, where the nose and tail curve fastest
		var u := float(s) / STATIONS
		var z := lerpf(lerpf(ze.x, ze.y, u), lerpf(ze.x, ze.y, 0.5 - 0.5 * cos(PI * u)), 0.4)
		var bot: float = section(spec, z)[1]
		var ring := []
		var crow := []
		for r in RING:
			var a := TAU * r / RING
			var p := _body_point(z, a)
			ring.append(p)
			# dark underside and inside the wheel arches
			var under := p.y < bot + 0.03 and sin(a) < -0.3
			crow.append(Color(0.04, 0.04, 0.045) if under else Color.WHITE)
		grid.append(ring)
		cols.append(crow)
	var norms := []
	for s in STATIONS + 1:
		var nrow := []
		for r in RING:
			nrow.append(_n(grid, s, r))
		norms.append(nrow)
	for s in STATIONS:
		for r in RING:
			var r2 := (r + 1) % RING
			mb.tri("paint", grid[s][r], grid[s + 1][r], grid[s + 1][r2], norms[s][r], norms[s + 1][r], norms[s + 1][r2], cols[s][r], cols[s + 1][r], cols[s + 1][r2])
			mb.tri("paint", grid[s][r], grid[s + 1][r2], grid[s][r2], norms[s][r], norms[s + 1][r2], norms[s][r2], cols[s][r], cols[s + 1][r2], cols[s][r2])
	# end caps
	for e in [[0, Vector3.FORWARD], [STATIONS, Vector3.BACK]]:
		var ring: Array = grid[e[0]]
		var c := Vector3.ZERO
		for p in ring:
			c += p
		c /= ring.size()
		var nn: Vector3 = e[1]
		for r in RING:
			mb.tri("paint", c, ring[r], ring[(r + 1) % RING], nn, nn, nn)

func _n(grid: Array, s: int, r: int) -> Vector3:
	var s0 := maxi(s - 1, 0)
	var s1 := mini(s + 1, grid.size() - 1)
	var tu: Vector3 = grid[s1][r] - grid[s0][r]
	var tv: Vector3 = grid[s][(r + 1) % RING] - grid[s][(r - 1 + RING) % RING]
	var n := tv.cross(tu).normalized()
	var p: Vector3 = grid[s][r]
	var c := Vector3(0, (grid[s][0].y + grid[s][RING / 2].y) * 0.5, p.z)
	if n.dot(p - c) < 0.0:
		n = -n
	return n

# ---------------------------------------------------------------- glasshouse
# A rounded greenhouse: each section arches from belt line to belt line (the
# sides lean in and curve over into the roof). Side windows and the windscreen
# and rear window are glass in black rubber frames, with body-colour A and C
# pillars, a dark B pillar and a body-colour roof.
# the cabin roof height (i = 2) or roof half width (i = 1) at z: a smooth curve
# through the keys, or straight lines between them for cars with "cab_linear"
# (flat windscreen and rear window, crisp edges where they meet the roof)
func _cabv(z: float, i: int) -> float:
	var c: Array = spec["cabin"]
	if not spec.get("cab_linear", false):
		return _interp(c, z, i)
	if z <= float(c[0][0]):
		return float(c[0][i])
	for k in range(1, c.size()):
		if z <= float(c[k][0]):
			var t := (z - float(c[k - 1][0])) / maxf(float(c[k][0]) - float(c[k - 1][0]), 0.0001)
			return lerpf(float(c[k - 1][i]), float(c[k][i]), t)
	return float(c[c.size() - 1][i])

func _cab_point(z: float, k: float) -> Vector3:
	var c: Array = spec["cabin"]
	var bl := belt(spec, z)
	var yb := bl.y - 0.004
	var yr := maxf(_cabv(z, 2), yb)
	var hwr := minf(_cabv(z, 1), bl.x) * 0.85
	var h := yr - yb
	var a := PI * k / (CAB_PTS - 1)    # 0 = right belt, PI = left belt (k may be fractional)
	if spec.has("cab_n"):
		# squarer cabin: flat-ish sides and roof with rounded corners (higher
		# cab_n = boxier), sides leaning in a little towards the roof
		var n := float(spec["cab_n"])
		var sy := _se(sin(a), n)
		# boxy (cab_linear) cabins: flat side glass leaning straight in towards the
		# roof; others curve in near the top
		var wq := lerpf(bl.x, hwr, sy if spec.get("cab_linear", false) else sy * sy)
		return Vector3(_se(cos(a), n) * wq, yb + h * sy, z)
	var s := sin(a)
	var w := lerpf(bl.x, hwr, pow(s, 0.7))
	return Vector3(cos(a) * w, yb + h * pow(s, 0.45) + h * 0.05 * s * s, z)

func _cab_steep(z0: float, z1: float) -> bool:
	var c: Array = spec["cabin"]
	return absf(_cabv(z1, 2) - _cabv(z0, 2)) / maxf(z1 - z0, 0.001) > 0.45

func _build_glasshouse(mb) -> void:
	var c: Array = spec["cabin"]
	var za: float = c[0][0]
	var zb: float = c[c.size() - 1][0]
	# where the roof (not steep glass) starts and ends, and the B pillar
	var zr0 := zb
	var zr1 := za
	for i in CAB_N:
		var z0 := lerpf(za, zb, float(i) / CAB_N)
		var z1 := lerpf(za, zb, float(i + 1) / CAB_N)
		if not _cab_steep(z0, z1):
			zr0 = minf(zr0, z0)
			zr1 = maxf(zr1, z1)
	var zm := lerpf(zr0, zr1, 0.48)
	var grid := []
	for i in CAB_N + 1:
		var z := lerpf(za, zb, float(i) / CAB_N)
		var row := []
		for k in CAB_PTS:
			row.append(_cab_point(z, k))
		grid.append(row)
	var zmid := (za + zb) * 0.5
	var cen := Vector3(0, belt(spec, zmid).y - 0.3, zmid)
	var nrm := []
	for i in CAB_N + 1:
		var row := []
		for k in CAB_PTS:
			row.append(_cab_normal(grid[i][k].z, float(k), grid[i][k] - cen))
		nrm.append(row)
	for i in CAB_N:
		var z0: float = grid[i][0].z
		var z1: float = grid[i + 1][0].z
		var steep := _cab_steep(z0, z1)
		for k in CAB_PTS - 1:
			var p0: Vector3 = grid[i][k]
			var p1: Vector3 = grid[i][k + 1]
			var p2: Vector3 = grid[i + 1][k + 1]
			var p3: Vector3 = grid[i + 1][k]
			var fn := (p1 - p0).cross(p3 - p0).normalized()
			if fn.dot((p0 + p2) * 0.5 - cen) < 0.0:
				fn = -fn
			# smooth shading: the canopy's true surface normal at each corner
			# (shared with the neighbouring faces, so no patchwork of flat facets)
			var ns := []
			for ik in [[i, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]:
				ns.append(nrm[ik[0]][ik[1]])
			# glass / frame / paint is picked per face, so where a window edge
			# crosses a face, split it (a quadtree hugging the edge, every piece
			# flat on the original face so nothing cracks) and pick for each
			# piece: edges step only CAB_PIECE instead of a whole face
			var f := {"p": [p0, p1, p2, p3], "n": ns, "fn": fn, "z0": z0, "z1": z1, "k": k,
				"zr0": zr0, "zr1": zr1, "zm": zm, "steep": steep}
			var first := ""
			var same := true
			for a in 4:
				for b in 4:
					var kk := _cab_sub_key(f, (b + 0.5) / 4.0, (a + 0.5) / 4.0)
					if first == "":
						first = kk
					same = same and kk == first
			if same:
				mb.quad(first, p0, p1, p2, p3, ns[0], ns[1], ns[2], ns[3])
			else:
				_cab_split(mb, f, 0.0, 1.0, 0.0, 1.0, 0)

# glass / frame / paint at (u, v) on a cabin face (u across, v along); which way
# the smooth canopy faces is worked out at that spot (not once per flat face),
# so the side-window / windscreen split doesn't staircase where the side twists
func _cab_sub_key(f: Dictionary, u: float, v: float) -> String:
	var p: Array = f["p"]
	var mid := _bilerp(p[0], p[1], p[2], p[3], u, v)
	var z := lerpf(f["z0"], f["z1"], v)
	var kf: float = f["k"] + u
	var dz := _cab_point(z + 0.01, kf) - _cab_point(z - 0.01, kf)
	var dk := _cab_point(z, minf(kf + 0.05, CAB_PTS - 1)) - _cab_point(z, maxf(kf - 0.05, 0.0))
	var fn := dk.cross(dz).normalized()
	if fn.length_squared() < 0.5 or fn.dot(f["fn"]) < 0.0:
		fn = f["fn"] if fn.length_squared() < 0.5 else -fn
	return _cab_face_key(fn, mid, z, kf / (CAB_PTS - 1), f["zr0"], f["zr1"], f["zm"], f["steep"])

# one piece [u0, u1] x [v0, v1] of a cabin face: drawn whole if it is all one
# material, otherwise cut in two across its longer side (faces can be long thin
# strips, so halving both ways would leave long steps) until pieces are tiny
func _cab_split(mb, f: Dictionary, u0: float, u1: float, v0: float, v1: float, depth: int) -> void:
	var um := (u0 + u1) * 0.5
	var vm := (v0 + v1) * 0.5
	var key := _cab_sub_key(f, um, vm)
	var p: Array = f["p"]
	var c00 := _bilerp(p[0], p[1], p[2], p[3], u0, v0)
	var lu := c00.distance_to(_bilerp(p[0], p[1], p[2], p[3], u1, v0))
	var lv := c00.distance_to(_bilerp(p[0], p[1], p[2], p[3], u0, v1))
	if maxf(lu, lv) > CAB_PIECE and depth < 16:
		var mixed := false
		for uu in [u0 + (u1 - u0) * 0.15, um, u1 - (u1 - u0) * 0.15]:
			for vv in [v0 + (v1 - v0) * 0.15, vm, v1 - (v1 - v0) * 0.15]:
				if _cab_sub_key(f, uu, vv) != key:
					mixed = true
					break
			if mixed:
				break
		if mixed:
			if lu >= lv:
				_cab_split(mb, f, u0, um, v0, v1, depth + 1)
				_cab_split(mb, f, um, u1, v0, v1, depth + 1)
			else:
				_cab_split(mb, f, u0, u1, v0, vm, depth + 1)
				_cab_split(mb, f, u0, u1, vm, v1, depth + 1)
			return
	var n: Array = f["n"]
	var ps := []
	var nn := []
	for w in [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)]:
		ps.append(_bilerp(p[0], p[1], p[2], p[3], w.x, w.y))
		nn.append(_bilerp(n[0], n[1], n[2], n[3], w.x, w.y).normalized())
	mb.quad(key, ps[0], ps[1], ps[2], ps[3], nn[0], nn[1], nn[2], nn[3])

# a point on the face p0 p1 p2 p3 (u across from p0 to p1, v along from p0 to p3)
func _bilerp(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, u: float, v: float) -> Vector3:
	return p0.lerp(p1, u).lerp(p3.lerp(p2, u), v)

# glass / frame / paint at one spot of the cabin (q 0 at the right belt .. 1 at
# the left belt)
func _cab_face_key(fn: Vector3, mid: Vector3, zc: float, q: float, zr0: float, zr1: float, zm: float, steep: bool) -> String:
	if spec.has("cab_n"):
		return _square_cab_key(fn, mid, zc, zr0, zr1, zm, steep)
	var e := minf(q, 1.0 - q)       # 0 at the belt .. 0.5 at the roof centre
	var key := "paint"
	if e < 0.3:
		if not steep:
			# side window: glass in a rubber frame; B pillar in the middle
			var in_z := zc > zr0 + 0.06 and zc < zr1 - 0.06
			var near_b := absf(zc - zm) < 0.045
			if in_z and e > 0.035 and e < 0.27 and not near_b:
				key = "glass"
			elif zc > zr0 + 0.035 and zc < zr1 - 0.035 and e > 0.02 and e < 0.29:
				key = "trim"
	elif steep:
		key = "glass" if e > 0.335 else ("trim" if e > 0.31 else "paint")
	if steep and e < 0.31:
		# beside the windscreen / rear window: a slim body-colour pillar,
		# then side glass down to the belt (no big blind spot from the seat)
		if e > 0.27:
			key = "paint"
		elif e > 0.255 or (e > 0.02 and e <= 0.035):
			key = "trim"
		elif e > 0.035:
			key = "glass"
	return key

# glass / frame / paint for one face of a squarer cabin, from which way it faces:
# sides get framed windows (B pillar in the middle), the steep front and back get
# the windscreen and rear window between slim pillars, the rest is roof
func _square_cab_key(fn: Vector3, mid: Vector3, zc: float, zr0: float, zr1: float, zm: float, steep: bool) -> String:
	var bl := belt(spec, zc)
	var c: Array = spec["cabin"]
	var h := maxf(maxf(_cabv(zc, 2), bl.y) - bl.y, 0.001)
	var t := (mid.y - bl.y) / h                 # 0 at the belt .. 1 at the roof
	if absf(fn.x) > 0.55:
		var in_z := steep or (zc > zr0 + 0.05 and zc < zr1 - 0.05)
		var near_b := not steep and absf(zc - zm) < 0.045
		if in_z and t > 0.1 and t < 0.86 and not near_b:
			return "glass"
		if t > 0.05 and t < 0.92 and (steep or (zc > zr0 + 0.025 and zc < zr1 - 0.025)):
			return "trim"
		return "paint"
	if steep:
		var xf := absf(mid.x) / maxf(bl.x, 0.01)
		if xf < 0.8:
			return "glass"
		if xf < 0.87:
			return "trim"
	return "paint"

# ---------------------------------------------------------------- panel seams
# thin dark lines on the paint: door cut lines, bonnet edges, boot lid
func _surface(z: float, a: float, off := 0.002) -> Vector3:
	var p := _body_point(z, a)
	var sec := section(spec, z)
	var c := Vector3(0, (float(sec[1]) + float(sec[2])) * 0.5, z)
	return p + (p - c).normalized() * off

func _seam_line(mb, pts: Array) -> void:
	for side in [1.0, -1.0]:
		for i in pts.size() - 1:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			a.x *= side
			b.x *= side
			mb.beam("seam", a, b, Vector3(side, 0.3, 0).normalized(), 0.006, 0.006, 0.004, 0.004)

func _build_seams(mb) -> void:
	var c: Array = spec["cabin"]
	var ze := _z_ends()
	var a_belt := asin(BELT_S)
	# door: front edge just behind the front wheel, back edge behind the B pillar
	var zd0 := maxf(float(c[0][0]) + 0.1, float(AXLES_Z[0]) + WHEEL_ARCH + 0.06)
	var zr0 := float(c[1][0])
	var zr1 := float(c[c.size() - 2][0])
	var zd1 := minf(lerpf(zr0, zr1, 0.62), float(AXLES_Z[1]) - WHEEL_ARCH - 0.06)
	if zd1 - zd0 > 0.5:
		for zd in [zd0, zd1]:
			var line := []
			for j in 13:
				line.append(_surface(zd, lerpf(-0.55, a_belt - 0.02, j / 12.0)))
			_seam_line(mb, line)
		var sill := []
		for j in 17:
			sill.append(_surface(lerpf(zd0, zd1, j / 16.0), -0.55))
		_seam_line(mb, sill)
		# door handles
		var hp := _surface(lerpf(zd0, zd1, 0.82), a_belt - 0.22, 0.008)
		mb.box("chrome", Transform3D(Basis(), hp), Vector3(0.02, 0.025, 0.14))
		mb.box("chrome", Transform3D(Basis(), Vector3(-hp.x, hp.y, hp.z)), Vector3(0.02, 0.025, 0.14))
	# bonnet: a line across in front of the windscreen and along each side
	var zb0 := float(c[0][0]) - 0.04
	var zb1 := ze.x + 0.28
	if zb0 - zb1 > 0.3:
		var across := []
		for j in 13:
			across.append(_surface(zb0, lerpf(PI * 0.5, 1.05, j / 12.0)))
		_seam_line(mb, across)
		var edge := []
		for j in 17:
			edge.append(_surface(lerpf(zb0, zb1, j / 16.0), 1.05))
		_seam_line(mb, edge)
	# boot lid / tailgate line across the back
	var zt := float(c[c.size() - 1][0]) + 0.05
	if ze.y - zt > 0.25:
		var boot := []
		for j in 13:
			boot.append(_surface(zt, lerpf(PI * 0.5, 0.9, j / 12.0)))
		_seam_line(mb, boot)

# ---------------------------------------------------------------- lights, grille, plates
func _build_lights(mb) -> void:
	var ze := _z_ends()
	var fs := section(spec, ze.x)
	var rs := section(spec, ze.y)
	var style := String(spec.get("lights", "round"))
	var fz := ze.x - 0.012
	var lens := Basis(Vector3.RIGHT, PI / 2)   # cylinder axis along z
	for side in [-1.0, 1.0]:
		var hy := lerpf(float(fs[1]), float(fs[2]), 0.62)
		var hx: float = float(fs[0]) * 0.6 * side
		match style:
			"none":
				pass   # the car's grille add-on draws its own lamps
			"round":
				mb.cylinder("trim", Transform3D(lens, Vector3(hx, hy, fz + 0.01)), 0.118, 0.118, 0.03, 32)
				mb.cylinder("headlight", Transform3D(lens, Vector3(hx, hy, fz)), 0.1, 0.1, 0.03, 32)
				mb.cylinder("projector", Transform3D(lens, Vector3(hx, hy, fz - 0.012)), 0.055, 0.055, 0.02, 24)
				mb.torus("chrome", Transform3D(lens, Vector3(hx, hy, fz - 0.012)), 0.106, 0.008, 32, 8)
			"square":
				mb.box("trim", Transform3D(Basis(), Vector3(hx, hy, fz + 0.01)), Vector3(0.3, 0.17, 0.03))
				mb.box("headlight", Transform3D(Basis(), Vector3(hx, hy, fz)), Vector3(0.27, 0.14, 0.03))
				for lx in [-0.065, 0.065]:
					mb.cylinder("projector", Transform3D(lens, Vector3(hx + float(lx), hy, fz - 0.01)), 0.042, 0.042, 0.02, 20)
				mb.box("chrome", Transform3D(Basis(), Vector3(hx, hy + 0.078, fz - 0.005)), Vector3(0.3, 0.012, 0.012))
			_:
				var b := Basis(Vector3.BACK, -0.12 * side)
				mb.box("trim", Transform3D(b, Vector3(hx, hy, fz + 0.01)), Vector3(0.38, 0.085, 0.03))
				mb.box("headlight", Transform3D(b, Vector3(hx, hy, fz)), Vector3(0.35, 0.065, 0.03))
				mb.box("projector", Transform3D(b, Vector3(hx, hy - 0.022, fz - 0.012)), Vector3(0.32, 0.014, 0.01))   # light strip
				mb.cylinder("projector", Transform3D(lens, Vector3(hx + 0.08 * side, hy + 0.008, fz - 0.012)), 0.026, 0.026, 0.015, 16)
		# indicator below each headlight
		if style != "none":
			mb.box("amber", Transform3D(Basis(), Vector3(float(fs[0]) * 0.72 * side, lerpf(float(fs[1]), float(fs[2]), 0.38), fz)), Vector3(0.09, 0.035, 0.02))
		# tail lights: chrome surround, red lens, a reversing light
		var ty := lerpf(float(rs[1]), float(rs[2]), 0.68)
		var tx: float = float(rs[0]) * 0.62 * side
		var tz := ze.y + 0.012
		var ts := Vector3(0.28, 0.1, 0.03) if style != "round" else Vector3(0.17, 0.17, 0.03)
		mb.box("chrome", Transform3D(Basis(), Vector3(tx, ty, tz - 0.006)), ts + Vector3(0.02, 0.02, 0.0))
		mb.box("taillight", Transform3D(Basis(), Vector3(tx, ty, tz)), ts)
		mb.box("headlight", Transform3D(Basis(), Vector3(tx - 0.2 * side, ty, tz)), Vector3(0.07, ts.y * 0.6, 0.02))
	# grille: dark recess with chrome slats and a badge (unless an add-on draws one)
	var gy := lerpf(float(fs[1]), float(fs[2]), 0.33)
	var gw := float(fs[0]) * 0.78
	if style != "none":
		mb.box("trim", Transform3D(Basis(), Vector3(0, gy, fz + 0.004)), Vector3(gw, 0.13, 0.03))
		for j in 4:
			mb.box("chrome", Transform3D(Basis(), Vector3(0, gy - 0.045 + j * 0.03, fz - 0.012)), Vector3(gw - 0.04, 0.008, 0.008))
		mb.cylinder("chrome", Transform3D(lens, Vector3(0, gy + 0.11, fz - 0.004)), 0.03, 0.03, 0.012, 20)
	# number plates front and back
	mb.box("plate", Transform3D(Basis(), Vector3(0, lerpf(float(fs[1]), float(fs[2]), 0.12) + 0.03, fz - 0.004)), Vector3(0.42, 0.1, 0.02))
	mb.box("plate", Transform3D(Basis(), Vector3(0, lerpf(float(rs[1]), float(rs[2]), 0.38), ze.y + 0.012)), Vector3(0.42, 0.11, 0.02))

# cut away the interior where it would poke out through this car's body or glass
# (a corner of the rear bulkhead through a narrow rear pillar, say); off = where
# the interior sits in the body
func _trim_to_cabin(mb, off: Vector3) -> void:
	for key in mb.surfaces.keys():
		var s = mb.surfaces[key]
		var out := {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "uv": PackedVector2Array()}
		for t in range(0, s.v.size(), 3):
			var tri := []
			for m in 3:
				tri.append([s.v[t + m], s.n[t + m], s.c[t + m], s.uv[t + m]])
			_clip_tri(tri, off, out, 0)
		s.v = out["v"]
		s.n = out["n"]
		s.c = out["c"]
		s.uv = out["uv"]

# keep the part of one interior triangle that is inside the cabin: whole if it
# is all inside; a triangle crossing the edge is split down to small pieces and
# those are cut along the edge (no jagged staircase where whole triangles drop
# out); vertices are [position, normal, colour, uv]
func _clip_tri(tri: Array, off: Vector3, out: Dictionary, depth: int) -> void:
	var ins := []
	var n_in := 0
	for vt in tri:
		var i := _in_cabin(vt[0] + off)
		ins.append(i)
		n_in += 1 if i else 0
	if n_in == 3:
		_emit_tri(out, tri[0], tri[1], tri[2])
		return
	var big := 0.0
	for m in 3:
		big = maxf(big, (tri[m][0] as Vector3).distance_to(tri[(m + 1) % 3][0]))
	if big > 0.04 and depth < 6:
		# split in four and look again (a big triangle may have only a corner out,
		# or be mostly out with a corner in)
		if n_in == 0 and depth >= 3:
			return
		var m01 := _vlerp(tri[0], tri[1], 0.5)
		var m12 := _vlerp(tri[1], tri[2], 0.5)
		var m20 := _vlerp(tri[2], tri[0], 0.5)
		_clip_tri([tri[0], m01, m20], off, out, depth + 1)
		_clip_tri([m01, tri[1], m12], off, out, depth + 1)
		_clip_tri([m20, m12, tri[2]], off, out, depth + 1)
		_clip_tri([m01, m12, m20], off, out, depth + 1)
		return
	if n_in == 0:
		return
	# small enough: cut along the edge (the crossing on each edge found by halving)
	var poly := []
	for m in 3:
		var a: Array = tri[m]
		var b: Array = tri[(m + 1) % 3]
		if ins[m]:
			poly.append(a)
		if ins[m] != ins[(m + 1) % 3]:
			var lo := 0.0
			var hi := 1.0
			for it in 10:
				var mid := (lo + hi) * 0.5
				if _in_cabin((a[0] as Vector3).lerp(b[0], mid) + off) == bool(ins[m]):
					lo = mid
				else:
					hi = mid
			poly.append(_vlerp(a, b, lo if ins[m] else hi))
	for m in range(1, poly.size() - 1):
		_emit_tri(out, poly[0], poly[m], poly[m + 1])

func _vlerp(a: Array, b: Array, t: float) -> Array:
	return [(a[0] as Vector3).lerp(b[0], t), (a[1] as Vector3).lerp(b[1], t).normalized(),
		(a[2] as Color).lerp(b[2], t), (a[3] as Vector2).lerp(b[3], t)]

func _emit_tri(out: Dictionary, a: Array, b: Array, c: Array) -> void:
	for vt in [a, b, c]:
		out["v"].append(vt[0])
		out["n"].append(vt[1])
		out["c"].append(vt[2])
		out["uv"].append(vt[3])

# is body-local point p inside the car (under the belt) or inside the glasshouse?
func _in_cabin(p: Vector3) -> bool:
	var ze := _z_ends()
	if p.z < ze.x + 0.05 or p.z > ze.y - 0.05:
		return false
	var bl := belt(spec, p.z)
	if p.y <= bl.y:
		var sec := section(spec, p.z)
		return absf(p.x) < float(sec[0]) * 0.96
	var c: Array = spec["cabin"]
	if p.z < float(c[0][0]) or p.z > float(c[c.size() - 1][0]):
		return false
	var h := maxf(_cabv(p.z, 2), bl.y) - bl.y
	if h < 0.03:
		return false
	var t := (p.y - bl.y) / h
	if t > 0.82:   # nothing up near the roof (a rounded or sloping roof comes down there)
		return false
	var hwr := minf(_cabv(p.z, 1), bl.x) * 0.85
	return absf(p.x) < lerpf(bl.x, hwr, t) - 0.012

# ---------------------------------------------------------------- cockpit
# The 350Z's full interior - dash, gauges, seats, console, door cards, the
# steering wheel the VR hands grab, the gear lever and handbrake, the working
# rear-view mirror - moved into this car's cabin: up or down so its headliner
# fits under this roof, forward or back so its dash sits behind this windscreen.
func _build_cockpit() -> void:
	var c: Array = spec["cabin"]
	var roof := 0.0
	for k in c:
		roof = maxf(roof, float(k[2]))
	var dy := clampf(roof - 1.31, -0.12, 0.6)
	# slide it back until the windscreen above the dash is tall enough to cover
	# it (the 350Z's dash front is at local z -0.6, its top ~0.93 m up)
	var dash_top := 0.93 + dy + 0.04
	var zd := float(c[0][0])
	while zd < float(c[c.size() - 1][0]) - 0.5 and maxf(_cabv(zd, 2), belt(spec, zd).y) < dash_top:
		zd += 0.02
	var off := Vector3(0.0, dy, zd + 0.6)
	var cab := Node3D.new()
	cab.name = "Cabin"
	cab.position = off
	body.add_child(cab)
	var real_body := body
	body = cab   # the 350Z builders below put their parts on "body"
	var mb := MB.new()
	_build_interior(mb)
	_trim_to_cabin(mb, off)   # the 350Z's interior is bigger than some cabins
	var mi := MeshInstance3D.new()
	mi.mesh = mb.build(mats)
	cab.add_child(mi)
	_build_steering_wheel()
	_build_levers(L(Vector3(0, 0.495, 0.05)), 0.145, L(Vector3(0.11, 0.5, 0.0)), 0.24)
	_build_mirrors()
	dash_label = Label3D.new()
	dash_label.text = ""
	dash_label.font_size = 48
	dash_label.pixel_size = 0.0007
	dash_label.modulate = Color(1.0, 0.6, 0.2)
	dash_label.outline_size = 0
	dash_label.shaded = false
	dash_label.position = L(Vector3(-0.37, 0.935, 0.34))
	dash_label.rotation = Vector3(-0.35, 0, 0)
	dash_label.double_sided = false
	cab.add_child(dash_label)
	body = real_body
	# the mirror cameras and the mirror's fitted spot are body-local
	for m in mirrors:
		m["xf"] = Transform3D(Basis(), off) * (m["xf"] as Transform3D)
	if rv_mirror:
		rv_mirror.reparent(body, false)
		rv_mirror.position += off
		rv_mount += off
	driver_eye = MIRROR_EYE + off

func _build_extra(mb, e: String) -> void:
	var ze := _z_ends()
	var fs := section(spec, ze.x)
	var rs := section(spec, ze.y)
	var c: Array = spec["cabin"]
	match e:
		"roof_spoiler":
			var zr := float(c[c.size() - 2][0])
			var yr := float(c[c.size() - 2][2])
			mb.box("paint", Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, yr + 0.02, zr + 0.12)), Vector3(float(c[c.size() - 2][1]) * 2.1, 0.035, 0.4))
		"wing":
			var zw := ze.y - 0.3
			var yt := float(section(spec, zw)[2])
			for sx in [-0.55, 0.55]:
				mb.box("trim", Transform3D(Basis(), Vector3(sx, yt + 0.18, zw)), Vector3(0.04, 0.36, 0.12))
			mb.box("paint", Transform3D(Basis(Vector3.RIGHT, -0.1), Vector3(0, yt + 0.38, zw + 0.03)), Vector3(1.72, 0.045, 0.36))
			for sx in [-0.88, 0.88]:
				mb.box("trim", Transform3D(Basis(), Vector3(sx, yt + 0.36, zw + 0.03)), Vector3(0.025, 0.16, 0.42))
		"ducktail":
			mb.box("paint", Transform3D(Basis(Vector3.RIGHT, -0.25), Vector3(0, float(rs[2]) + 0.04, ze.y - 0.12)), Vector3(float(rs[0]) * 1.75, 0.04, 0.26))
		"scoop":
			var zs := float(c[0][0]) - 0.75
			var yt := float(section(spec, zs)[2])
			mb.box("paint", Transform3D(Basis(), Vector3(0, yt + 0.04, zs)), Vector3(0.5, 0.1, 0.7))
			mb.box("trim", Transform3D(Basis(), Vector3(0, yt + 0.05, zs - 0.35)), Vector3(0.42, 0.07, 0.02))
		"fins":
			var zf := (float(c[c.size() - 1][0]) + ze.y) * 0.5
			var yt := float(section(spec, zf)[2])
			for sx in [-0.5, 0.5]:
				mb.box("paint", Transform3D(Basis(Vector3.RIGHT, -0.45), Vector3(sx, yt + 0.12, zf)), Vector3(0.04, 0.3, 0.75))
		"splitter":
			mb.box("trim", Transform3D(Basis(), Vector3(0, float(fs[1]) + 0.02, ze.x - 0.06)), Vector3(float(fs[0]) * 2.2, 0.03, 0.3))
		"lip":
			mb.box("trim", Transform3D(Basis(), Vector3(0, float(fs[1]) + 0.03, ze.x - 0.03)), Vector3(float(fs[0]) * 1.9, 0.025, 0.16))
		"side_intakes":
			for side in [-1.0, 1.0]:
				var zi := 0.75
				var sec := section(spec, zi)
				mb.box("trim", Transform3D(Basis(), Vector3(float(sec[0]) * 0.995 * side, lerpf(float(sec[1]), float(sec[2]), 0.45), zi)), Vector3(0.04, 0.16, 0.5))
		"fat_skirts":
			for side in [-1.0, 1.0]:
				var sec := section(spec, 0.0)
				mb.box("trim", Transform3D(Basis(), Vector3(float(sec[0]) * 0.97 * side, 0.33, 0.02)), Vector3(0.1, 0.1, 1.72))
		"roof_rack":
			var c1: Array = c[1]
			var c2: Array = c[c.size() - 2]
			var yr := float(c1[2]) + 0.1
			for sx in [-0.7, 0.7]:
				mb.box("trim", Transform3D(Basis(), Vector3(sx, yr, (float(c1[0]) + float(c2[0])) * 0.5)), Vector3(0.05, 0.05, float(c2[0]) - float(c1[0]) - 0.2))
			for k in 4:
				var zz := lerpf(float(c1[0]) + 0.2, float(c2[0]) - 0.3, k / 3.0)
				mb.box("trim", Transform3D(Basis(), Vector3(0, yr + 0.02, zz)), Vector3(1.5, 0.035, 0.05))
		"bullbar":
			var y0 := float(fs[1]) + 0.1
			for sx in [-0.38, 0.38]:
				mb.beam("chrome", Vector3(sx, y0, ze.x - 0.12), Vector3(sx, y0 + 0.42, ze.x - 0.12), Vector3.BACK, 0.05, 0.05, 0.05, 0.05)
			mb.beam("chrome", Vector3(-0.5, y0 + 0.4, ze.x - 0.12), Vector3(0.5, y0 + 0.4, ze.x - 0.12), Vector3.UP, 0.05, 0.05, 0.05, 0.05)
			mb.beam("chrome", Vector3(-0.6, y0 + 0.05, ze.x - 0.1), Vector3(0.6, y0 + 0.05, ze.x - 0.1), Vector3.UP, 0.06, 0.06, 0.06, 0.06)
		"square_bumpers":
			mb.box("trim", Transform3D(Basis(), Vector3(0, float(fs[1]) + 0.1, ze.x - 0.03)), Vector3(float(fs[0]) * 2.05, 0.14, 0.1))
			mb.box("trim", Transform3D(Basis(), Vector3(0, float(rs[1]) + 0.1, ze.y + 0.03)), Vector3(float(rs[0]) * 2.05, 0.14, 0.1))
		"round_bumpers":
			for zb in [ze.x - 0.02, ze.y + 0.02]:
				var sec := fs if zb < 0.0 else rs
				mb.beam("trim", Vector3(-float(sec[0]) * 0.9, float(sec[1]) + 0.1, zb), Vector3(float(sec[0]) * 0.9, float(sec[1]) + 0.1, zb), Vector3.UP, 0.1, 0.1, 0.1, 0.1)
		"muscle_grille":
			# full-width dark mesh grille in a chrome frame, round lamps at its ends
			var fz := ze.x - 0.015
			var gy := lerpf(float(fs[1]), float(fs[2]), 0.6)
			var gw := float(fs[0]) * 1.8
			mb.box("trim", Transform3D(Basis(), Vector3(0, gy, fz + 0.01)), Vector3(gw, 0.2, 0.03))
			for j in 7:
				mb.box("rim_dark", Transform3D(Basis(), Vector3(0, gy - 0.075 + j * 0.025, fz - 0.004)), Vector3(gw - 0.03, 0.006, 0.008))
			for j in 25:
				mb.box("rim_dark", Transform3D(Basis(), Vector3(lerpf(-gw * 0.5 + 0.02, gw * 0.5 - 0.02, j / 24.0), gy, fz - 0.004)), Vector3(0.006, 0.18, 0.008))
			for sy in [-1.0, 1.0]:
				mb.box("chrome", Transform3D(Basis(), Vector3(0, gy + 0.105 * sy, fz - 0.008)), Vector3(gw + 0.02, 0.014, 0.014))
			for sx in [-1.0, 1.0]:
				mb.box("chrome", Transform3D(Basis(), Vector3((gw * 0.5 + 0.005) * sx, gy, fz - 0.008)), Vector3(0.014, 0.22, 0.014))
				var lx: float = float(fs[0]) * 0.74 * sx
				var lens := Basis(Vector3.RIGHT, PI / 2)
				mb.cylinder("headlight", Transform3D(lens, Vector3(lx, gy, fz - 0.012)), 0.08, 0.08, 0.02, 32)
				mb.cylinder("projector", Transform3D(lens, Vector3(lx, gy, fz - 0.022)), 0.05, 0.05, 0.012, 24)
				mb.torus("chrome", Transform3D(lens, Vector3(lx, gy, fz - 0.02)), 0.083, 0.007, 32, 8)
				# parking lamps down in the valance
				mb.box("amber", Transform3D(Basis(), Vector3(float(fs[0]) * 0.55 * sx, float(fs[1]) + 0.05, fz)), Vector3(0.1, 0.04, 0.02))
		"chrome_bumpers":
			# thin chrome blades that wrap a little round each corner
			for e2 in [[ze.x - 0.05, fs, 0.32, -1.0], [ze.y + 0.05, rs, 0.4, 1.0]]:
				var bz: float = e2[0]
				var sec: Array = e2[1]
				var by := lerpf(float(sec[1]), float(sec[2]), float(e2[2]))
				var bw := float(sec[0]) * 2.0
				mb.box("chrome", Transform3D(Basis(), Vector3(0, by, bz)), Vector3(bw, 0.055, 0.07))
				for sx in [-1.0, 1.0]:
					mb.box("chrome", Transform3D(Basis(Vector3.UP, 0.6 * sx * float(e2[3])), Vector3((bw * 0.5 - 0.02) * sx, by, bz - 0.06 * float(e2[3]))), Vector3(0.05, 0.055, 0.16))
		"hood_bulge":
			# raised centre section down the bonnet, with two small vents at its front
			var z0 := float(c[0][0]) - 0.12
			var z1 := ze.x + 0.4
			var zc := (z0 + z1) * 0.5
			var y0 := float(section(spec, z0)[2])
			var y1 := float(section(spec, z1)[2])
			var tilt := atan2(y1 - y0, z0 - z1)
			mb.box("paint", Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(0, (y0 + y1) * 0.5 + 0.012, zc)), Vector3(0.6, 0.05, z0 - z1))
			for sx in [-0.14, 0.14]:
				mb.box("trim", Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(sx, lerpf(y0, y1, 0.75) + 0.04, lerpf(z0, z1, 0.75))), Vector3(0.12, 0.02, 0.14))
		"chrome_trim":
			# chrome lips round the wheel arches and a strip along each sill
			for za in AXLES_Z:
				var arc := []
				for j in 19:
					var t := PI * j / 18.0
					var zz: float = float(za) + cos(t) * (WHEEL_ARCH + 0.01)
					var yy := AXLE_Y + sin(t) * (WHEEL_ARCH + 0.01)
					arc.append(Vector3(float(section(spec, zz)[0]) * 0.995, yy, zz))
				for side in [1.0, -1.0]:
					for j in arc.size() - 1:
						var a: Vector3 = arc[j]
						var b: Vector3 = arc[j + 1]
						mb.beam("chrome", Vector3(a.x * side, a.y, a.z), Vector3(b.x * side, b.y, b.z), Vector3(side, 0, 0), 0.03, 0.03, 0.012, 0.012)
			var zs0 := float(AXLES_Z[0]) + WHEEL_ARCH + 0.04
			var zs1 := float(AXLES_Z[1]) - WHEEL_ARCH - 0.04
			for side in [1.0, -1.0]:
				var sec := section(spec, (zs0 + zs1) * 0.5)
				mb.box("chrome", Transform3D(Basis(), Vector3(float(sec[0]) * 0.97 * side, float(sec[1]) + 0.07, (zs0 + zs1) * 0.5)), Vector3(0.015, 0.035, zs1 - zs0))
		"door_mirror":
			# a mirror on the driver's door (left), just behind the windscreen base
			var zm := float(c[0][0]) + 0.3
			var bl := belt(spec, zm)
			var mp := Vector3(-(bl.x + 0.1), bl.y + 0.07, zm)
			mb.beam("trim", Vector3(-(bl.x - 0.02), bl.y + 0.02, zm + 0.04), mp, Vector3.UP, 0.03, 0.025, 0.02, 0.02)
			mb.ellipsoid("paint", Transform3D(Basis(), mp + Vector3(-0.03, 0.02, 0)), Vector3(0.07, 0.05, 0.05), 14, 8)
			mb.box("chrome", Transform3D(Basis(), mp + Vector3(-0.03, 0.02, 0.046)), Vector3(0.11, 0.07, 0.006))
		"offroad_grille":
			# body-colour nose with tall dark slots between two round lamps
			var fz := ze.x - 0.012
			var gy := lerpf(float(fs[1]), float(fs[2]), 0.62)
			var lens := Basis(Vector3.RIGHT, PI / 2)
			for j in 9:
				var sx := lerpf(-0.36, 0.36, j / 8.0)
				mb.box("trim", Transform3D(Basis(), Vector3(sx, gy - 0.01, fz)), Vector3(0.045, (float(fs[2]) - float(fs[1])) * 0.42, 0.02))
			for sx in [-1.0, 1.0]:
				var lx: float = float(fs[0]) * 0.72 * sx
				mb.cylinder("trim", Transform3D(lens, Vector3(lx, gy, fz + 0.004)), 0.125, 0.125, 0.025, 32)
				mb.cylinder("headlight", Transform3D(lens, Vector3(lx, gy, fz - 0.004)), 0.1, 0.1, 0.02, 32)
				mb.cylinder("projector", Transform3D(lens, Vector3(lx, gy, fz - 0.014)), 0.055, 0.055, 0.012, 24)
				mb.torus("projector", Transform3D(lens, Vector3(lx, gy, fz - 0.016)), 0.088, 0.006, 32, 6)   # light ring
		"fender_flares":
			# wide black flares over each wheel, with an amber marker at the front
			for za in AXLES_Z:
				var arc := []
				for j in 17:
					var t := lerpf(0.05, PI - 0.05, j / 16.0)
					var zz: float = float(za) + cos(t) * (WHEEL_ARCH + 0.05)
					var yy := AXLE_Y + sin(t) * (WHEEL_ARCH + 0.05)
					arc.append(Vector3(float(section(spec, zz)[0]) + 0.035, yy, zz))
				for side in [1.0, -1.0]:
					for j in arc.size() - 1:
						var a: Vector3 = arc[j]
						var b: Vector3 = arc[j + 1]
						var mid := (a + b) * 0.5
						var rad := Vector3(0, mid.y - AXLE_Y, mid.z - float(za)).normalized()
						mb.beam("trim", Vector3(a.x * side, a.y, a.z), Vector3(b.x * side, b.y, b.z), rad, 0.07, 0.07, 0.13, 0.13)
			for side in [1.0, -1.0]:
				var mz := float(AXLES_Z[0]) - 0.32
				mb.box("amber", Transform3D(Basis(), Vector3((float(section(spec, mz)[0]) + 0.075) * side, AXLE_Y + 0.38, mz)), Vector3(0.02, 0.04, 0.12))
		"offroad_bumper":
			# chunky black steel bumpers, a loop bar and two tow hooks at the front
			var by := float(fs[1]) + 0.04
			mb.box("trim", Transform3D(Basis(), Vector3(0, by, ze.x - 0.1)), Vector3(float(fs[0]) * 2.15, 0.2, 0.2))
			mb.box("trim", Transform3D(Basis(), Vector3(0, by - 0.13, ze.x - 0.04)), Vector3(float(fs[0]) * 1.4, 0.07, 0.14))
			var loop := []
			for j in 13:
				var t := PI * j / 12.0
				loop.append(Vector3(cos(t) * 0.42, by + 0.1 + sin(t) * 0.16, ze.x - 0.16))
			for j in loop.size() - 1:
				mb.beam("trim", loop[j], loop[j + 1], Vector3.BACK, 0.04, 0.04, 0.04, 0.04)
			for sx in [-0.55, 0.55]:
				mb.box("red", Transform3D(Basis(), Vector3(sx, by + 0.11, ze.x - 0.18)), Vector3(0.035, 0.07, 0.08))
			var rb := float(rs[1]) + 0.05
			mb.box("trim", Transform3D(Basis(), Vector3(0, rb, ze.y + 0.08)), Vector3(float(rs[0]) * 2.1, 0.18, 0.16))
		"side_steps":
			var zs0 := float(AXLES_Z[0]) + WHEEL_ARCH + 0.08
			var zs1 := float(AXLES_Z[1]) - WHEEL_ARCH - 0.08
			for side in [1.0, -1.0]:
				var sec := section(spec, (zs0 + zs1) * 0.5)
				mb.box("trim", Transform3D(Basis(), Vector3((float(sec[0]) - 0.02) * side, float(sec[1]) - 0.03, (zs0 + zs1) * 0.5)), Vector3(0.16, 0.05, zs1 - zs0))
		"spare_wheel":
			# spare on the tailgate: tyre, rim and a body-colour cover ring
			var sp := Vector3(0, lerpf(float(rs[1]), float(rs[2]), 0.55), ze.y + 0.13)
			var ax := Basis(Vector3.RIGHT, PI / 2)
			mb.cylinder("rubber", Transform3D(ax, sp), 0.33, 0.33, 0.22, 36)
			mb.cylinder("rim", Transform3D(ax, sp + Vector3(0, 0, 0.1)), 0.21, 0.21, 0.04, 28)
			mb.cylinder("rim_dark", Transform3D(ax, sp + Vector3(0, 0, 0.125)), 0.06, 0.06, 0.02, 16)
			mb.box("trim", Transform3D(Basis(), sp + Vector3(0, 0, -0.1)), Vector3(0.2, 0.2, 0.06))
		"city_lights":
			# round lamps low in the nose, a light strip arching over each one,
			# a small slot grille between them
			var fz := ze.x - 0.012
			var lens := Basis(Vector3.RIGHT, PI / 2)
			var ly := lerpf(float(fs[1]), float(fs[2]), 0.58)
			for sx in [-1.0, 1.0]:
				var lx: float = float(fs[0]) * 0.66 * sx
				mb.cylinder("trim", Transform3D(lens, Vector3(lx, ly, fz + 0.004)), 0.075, 0.075, 0.02, 32)
				mb.cylinder("headlight", Transform3D(lens, Vector3(lx, ly, fz - 0.004)), 0.065, 0.065, 0.02, 32)
				mb.cylinder("projector", Transform3D(lens, Vector3(lx, ly, fz - 0.014)), 0.035, 0.035, 0.012, 20)
				# the "eyebrow" light strip, an arc over the lamp
				var arc := []
				for j in 9:
					var t := lerpf(0.35, PI - 0.35, j / 8.0)
					arc.append(Vector3(lx + cos(t) * 0.11, ly + 0.05 + sin(t) * 0.07, fz - 0.01))
				for j in arc.size() - 1:
					mb.beam("projector", arc[j], arc[j + 1], Vector3.BACK, 0.016, 0.016, 0.012, 0.012)
				# round fog lamp lower down
				mb.cylinder("headlight", Transform3D(lens, Vector3(float(fs[0]) * 0.62 * sx, float(fs[1]) + 0.12, fz - 0.004)), 0.04, 0.04, 0.02, 24)
			mb.box("trim", Transform3D(Basis(), Vector3(0, float(fs[1]) + 0.1, fz)), Vector3(float(fs[0]) * 0.7, 0.07, 0.02))
		"fender_humps":
			# tall rounded humps over all four wheels, the body dipping between
			# them; covered lamps (glass over a lamp) in the front ones
			for za in AXLES_Z:
				var front: bool = float(za) < 0.0
				var rz := 0.72 if front else 0.8
				for sx in [-1.0, 1.0]:
					var hc := Vector3(0.78 * sx, 0.5, float(za))
					mb.ellipsoid("paint", Transform3D(Basis(), hc), Vector3(0.24, 0.42, rz), 28, 16, Color.WHITE, 0.0)
					if front:
						var lp := Vector3(0.78 * sx, 0.73, float(za) - 0.56)
						mb.box("headlight", Transform3D(Basis(Vector3.RIGHT, 0.5), lp), Vector3(0.16, 0.05, 0.12))
						mb.cylinder("projector", Transform3D(Basis(Vector3.RIGHT, PI / 2 + 0.5), lp + Vector3(0, 0.01, -0.02)), 0.035, 0.035, 0.01, 16)
						mb.ellipsoid("glass", Transform3D(Basis(Vector3.RIGHT, 0.5), lp + Vector3(0, 0.02, 0)), Vector3(0.11, 0.05, 0.16), 20, 10, Color.WHITE, 0.0)
		"racer_nose":
			# wide low intake across the nose, two small driving lamps in it
			var nz := ze.x - 0.01
			var ny := float(fs[1]) + 0.08
			mb.box("trim", Transform3D(Basis(), Vector3(0, ny, nz)), Vector3(float(fs[0]) * 1.5, 0.08, 0.03))
			for sx in [-0.09, 0.09]:
				mb.box("chrome", Transform3D(Basis(), Vector3(sx, ny, nz - 0.018)), Vector3(0.12, 0.06, 0.01))
				mb.box("projector", Transform3D(Basis(), Vector3(sx, ny, nz - 0.024)), Vector3(0.1, 0.045, 0.01))
		"covered_lamps":
			# round lamps set into the front wings under clear glass domes
			var lz := ze.x + 0.3
			var sec := section(spec, lz)
			var ya := float(section(spec, lz - 0.15)[2])
			var yb2 := float(section(spec, lz + 0.15)[2])
			var tilt := atan2(ya - yb2, 0.3)
			var tb := Basis(Vector3.RIGHT, tilt)
			for sx in [-1.0, 1.0]:
				var lp := Vector3(float(sec[0]) * 0.62 * sx, float(sec[2]) - 0.035, lz)
				mb.cylinder("trim", Transform3D(tb * Basis(Vector3.RIGHT, PI / 2 + 0.6), lp), 0.085, 0.085, 0.03, 28)
				mb.cylinder("headlight", Transform3D(tb * Basis(Vector3.RIGHT, PI / 2 + 0.6), lp + Vector3(0, 0.008, -0.012)), 0.07, 0.07, 0.02, 28)
				mb.cylinder("projector", Transform3D(tb * Basis(Vector3.RIGHT, PI / 2 + 0.6), lp + Vector3(0, 0.014, -0.02)), 0.035, 0.035, 0.01, 20)
				mb.ellipsoid("glass", Transform3D(tb, lp + Vector3(0, 0.01, 0)), Vector3(0.11, 0.06, 0.2), 24, 10, Color.WHITE, 0.0)
				mb.torus("chrome", Transform3D(tb, lp + Vector3(0, 0.012, 0)), 0.105, 0.006, 32, 6)
		"oval_grille":
			# small oval intake in the nose with a chrome surround and mesh
			var gp := Vector3(0, lerpf(float(fs[1]), float(fs[2]), 0.45), ze.x - 0.012)
			var ob := Basis(Vector3.RIGHT, PI / 2).scaled(Vector3(1.7, 1.0, 1.0))
			mb.cylinder("trim", Transform3D(ob, gp), 0.1, 0.1, 0.03, 32)
			mb.torus("chrome", Transform3D(Basis(Vector3.RIGHT, PI / 2).scaled(Vector3(1.7, 1.0, 1.0)), gp + Vector3(0, 0, -0.012)), 0.1, 0.008, 36, 8)
			for j in 5:
				mb.box("rim_dark", Transform3D(Basis(), gp + Vector3(0, -0.06 + j * 0.03, -0.01)), Vector3(0.3, 0.006, 0.006))
			for sx in [-1.0, 1.0]:
				mb.box("amber", Transform3D(Basis(), Vector3(float(fs[0]) * 0.6 * sx, float(fs[1]) + 0.08, ze.x - 0.01)), Vector3(0.08, 0.035, 0.02))
		"rear_louvres":
			# rows of vents across the rear deck behind the cabin
			var z0 := float(c[c.size() - 1][0]) + 0.08
			var z1 := ze.y - 0.15
			if z1 - z0 > 0.12:
				for j in 7:
					var zz := lerpf(z0, z1, j / 6.0)
					var yt := float(section(spec, zz)[2])
					mb.box("trim", Transform3D(Basis(Vector3.RIGHT, -0.3), Vector3(0, yt + 0.004, zz)), Vector3(0.7, 0.012, 0.035))
		"single_exhaust", "twin_exhaust", "quad_exhaust":
			var xs := [0.4] if e == "single_exhaust" else ([-0.4, 0.4] if e == "twin_exhaust" else [-0.48, -0.32, 0.32, 0.48])
			for x in xs:
				mb.cylinder("chrome", Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(float(x), float(rs[1]) + 0.06, ze.y + 0.04)), 0.045, 0.045, 0.14, 16)


# the smooth canopy's outward surface normal at section z, point k (fractional)
func _cab_normal(z: float, k: float, out: Vector3) -> Vector3:
	var dz := _cab_point(z + 0.01, k) - _cab_point(z - 0.01, k)
	var dk := _cab_point(z, minf(k + 0.05, CAB_PTS - 1)) - _cab_point(z, maxf(k - 0.05, 0.0))
	var n := dk.cross(dz)
	if n.length_squared() < 1e-12:
		return out.normalized()
	n = n.normalized()
	return -n if n.dot(out) < 0.0 else n
