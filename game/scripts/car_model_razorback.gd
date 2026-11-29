# Razorback: a mid-60s long-tail endurance racer, hand-shaped on top of
# car_model_proc.gd's body generator (an original design in that style - no
# maker's badges).
#
#  * Body: a long low nose, a long glass fastback and a very long tapering tail
#    ending in a kicked-up spoiler over a black mesh tail panel.
#  * Glass: the windscreen, door glass and a small quarter window, then the
#    fastback glass covered by black louvres.
#  * Livery: twin white racing stripes from nose to tail (round the glass).
#  * Details: a wide oval nose intake with driving lamps, twin lamps under long
#    clear fairings in the wings, bonnet pins, a quick-release fuel cap, a small
#    round racing mirror, megaphone exhausts, centre-lock magnesium wheels with
#    red knock-off nuts.
extends "res://scripts/car_model_proc.gd"

const STRIPE_X := Vector2(0.235, 0.335)   # each stripe from / to this far out

func _make_materials() -> void:
	super()
	var st := StandardMaterial3D.new()
	st.albedo_color = Color(0.95, 0.95, 0.93)
	st.roughness = 0.3
	st.clearcoat_enabled = true
	st.clearcoat = 1.0
	mats["stripe"] = st

func _body_point(z: float, a: float) -> Vector3:
	var p := super(z, a)
	var s := sin(a)
	if s > 0.05:
		var hw: float = section(spec, z)[0]
		var xn := clampf(absf(p.x) / maxf(hw, 0.01), 0.0, 1.0)
		var open := _cockpit_k(z) if s > BELT_S else 0.0
		# low wing crowns over the front wheels
		p.y += 0.03 * gauss((z - float(AXLES_Z[0])) / 0.55, 1.0) * sstep(0.4, 0.8, xn) * s * (1.0 - open)
	return p

func _top_y(x: float, z: float) -> float:
	var lo := 0.0
	var hi := PI * 0.5
	for i in 18:
		var m := (lo + hi) * 0.5
		if absf(_body_point(z, m).x) > absf(x):
			lo = m
		else:
			hi = m
	return _body_point(z, (lo + hi) * 0.5).y

func _side_x(z: float, y: float) -> float:
	var lo := -PI * 0.5
	var hi := asin(BELT_S)   # (below the belt: above it the open cockpit drops to the floor)
	for i in 18:
		var m := (lo + hi) * 0.5
		if _body_point(z, m).y < y:
			lo = m
		else:
			hi = m
	return _body_point(z, (lo + hi) * 0.5).x

# the canopy's surface height at (x, z) (same shape as _cab_point's squarer path)
func _cab_y(x: float, z: float) -> float:
	var bl := belt(spec, z)
	var yb := bl.y - 0.004
	var yr := maxf(_cabv(z, 2), yb)
	var hwr := minf(_cabv(z, 1), bl.x) * 0.85
	var n := float(spec["cab_n"])
	var lo := 0.0
	var hi := PI * 0.5
	for i in 18:
		var a := (lo + hi) * 0.5
		var sy := _se(sin(a), n)
		var px := _se(cos(a), n) * lerpf(bl.x, hwr, sy * sy)
		if px > absf(x):
			lo = a
		else:
			hi = a
	return yb + (yr - yb) * _se(sin((lo + hi) * 0.5), n)

# ---------------------------------------------------------------- glass
func _square_cab_key(fn: Vector3, mid: Vector3, zc: float, zr0: float, zr1: float, zm: float, steep: bool) -> String:
	var bl := belt(spec, zc)
	var c: Array = spec["cabin"]
	var h := maxf(maxf(_cabv(zc, 2), bl.y) - bl.y, 0.001)
	var t := (mid.y - bl.y) / h
	var zroof := float(c[2][0])          # where the roof ends and the fastback starts
	var fastback := zc > zroof + 0.04 and zc < float(c[c.size() - 1][0]) - 0.12
	if absf(fn.x) > 0.5:
		var zf := float(c[0][0])
		var g0 := lerpf(zf, float(c[1][0]), t) + 0.09     # door glass behind a black A pillar
		var gq := zroof + 0.5                              # the quarter window's back edge
		if t < 0.06:
			return "paint"
		if zc > gq + 0.03:
			# behind the quarter window: paint, with the fastback glass's black
			# frame along the top (straight edges along the grid: no stair steps)
			return "trim" if fastback and t > 0.75 else "paint"
		if t > 0.9:
			return "trim" if fastback else "paint"
		if zc < g0 or zc > gq or absf(zc - (zroof + 0.06)) < 0.035 or t < 0.1 or t > 0.85:
			return "trim"
		return "glass"
	var w := lerpf(bl.x, minf(_cabv(zc, 1), bl.x) * 0.85, clampf(t, 0.0, 1.0))
	var xf := absf(mid.x) / maxf(w, 0.01)
	if steep and zc < zm:
		# windscreen, its frame running into the black A pillars
		return "glass" if xf < 0.86 else "trim"
	if fastback:
		# the fastback glass in a black frame that runs into the side frames
		return "glass" if xf < 0.7 else "trim"
	return "paint"

func _build_lights(mb) -> void:
	var ze := _z_ends()
	mb.box("plate", Transform3D(Basis(), Vector3(0, 0.36, ze.y + 0.014)), Vector3(0.36, 0.1, 0.02))

func _build_extra(mb, e: String) -> void:
	if e != "razorback_details":
		super(mb, e)
		return
	var ze := _z_ends()
	var c: Array = spec["cabin"]
	var fs := section(spec, ze.x)
	var rs := section(spec, ze.y)
	var lens := Basis(Vector3.RIGHT, PI / 2)
	_build_stripes(mb)
	_build_louvres(mb)
	# ---- wide oval nose intake: dark mouth, chrome lip, mesh, two driving lamps
	var mp := Vector3(0, float(fs[1]) + 0.1, ze.x - 0.006)
	var ob := lens.scaled(Vector3(3.2, 1.0, 1.0))
	mb.cylinder("trim", Transform3D(ob, mp), 0.07, 0.07, 0.03, 36)
	mb.torus("chrome", Transform3D(Basis(Vector3.RIGHT, PI / 2).scaled(Vector3(3.2, 1.0, 1.0)), mp + Vector3(0, 0, -0.016)), 0.07, 0.006, 40, 6)
	for j in 4:
		mb.box("rim_dark", Transform3D(Basis(), mp + Vector3(0, -0.045 + j * 0.03, -0.014)), Vector3(0.42, 0.005, 0.005))
	for sx in [-0.13, 0.13]:
		mb.cylinder("headlight", Transform3D(lens, mp + Vector3(sx, 0, -0.018)), 0.03, 0.03, 0.01, 18)
		mb.torus("chrome", Transform3D(lens, mp + Vector3(sx, 0, -0.022)), 0.032, 0.004, 18, 6)
	for sx in [-1.0, 1.0]:
		mb.box("amber", Transform3D(Basis(Vector3.UP, 0.7 * sx), Vector3(float(fs[0]) * 0.86 * sx, mp.y + 0.02, ze.x + 0.05)), Vector3(0.07, 0.03, 0.02))
	# ---- twin lamps under a long clear fairing in each wing
	var lz := ze.x + 0.5
	for sx in [-1.0, 1.0]:
		var lx: float = 0.56 * sx
		var ly := _top_y(lx, lz)
		var tb := Basis(Vector3.RIGHT, atan2(_top_y(lx, lz - 0.15) - _top_y(lx, lz + 0.15), 0.3))
		mb.ellipsoid("trim", Transform3D(tb, Vector3(lx, ly - 0.012, lz)), Vector3(0.1, 0.028, 0.27), 20, 8)
		for k in [-0.09, 0.07]:
			var lp := Vector3(lx, ly + 0.0, lz + float(k))
			mb.cylinder("headlight", Transform3D(tb * Basis(Vector3.RIGHT, PI / 2 + 0.75), lp), 0.05, 0.05, 0.016, 24)
			mb.cylinder("projector", Transform3D(tb * Basis(Vector3.RIGHT, PI / 2 + 0.75), lp + Vector3(0, 0.006, -0.008)), 0.024, 0.024, 0.01, 16)
		mb.ellipsoid("glass", Transform3D(tb, Vector3(lx, ly + 0.002, lz)), Vector3(0.105, 0.04, 0.28), 24, 10, Color.WHITE, 0.0)
	# ---- bonnet pins near the nose
	for sx in [-0.4, 0.4]:
		var pz := ze.x + 0.2
		var py := _top_y(sx, pz)
		mb.cylinder("chrome", Transform3D(Basis(), Vector3(sx, py + 0.01, pz)), 0.008, 0.008, 0.03, 8)
		mb.torus("chrome", Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(sx, py + 0.02, pz + 0.02)), 0.018, 0.003, 12, 4)
	# ---- quick-release fuel cap on the right of the tail deck
	var fz := float(c[c.size() - 1][0]) + 0.12
	var fx := 0.58
	var fy := _top_y(fx, fz)
	mb.cylinder("chrome", Transform3D(Basis(), Vector3(fx, fy + 0.008, fz)), 0.055, 0.058, 0.02, 24)
	mb.box("chrome", Transform3D(Basis(), Vector3(fx, fy + 0.022, fz)), Vector3(0.08, 0.01, 0.02))
	# ---- small round racing mirror on the driver's side
	var mz := float(c[0][0]) + 0.28
	var bl := belt(spec, mz)
	var mpos := Vector3(-(bl.x + 0.06), bl.y + 0.1, mz)
	mb.beam("trim", Vector3(-(bl.x - 0.02), bl.y + 0.005, mz), mpos, Vector3.BACK, 0.014, 0.012, 0.014, 0.012)
	mb.cylinder("chrome", Transform3D(lens, mpos + Vector3(0, 0.03, 0)), 0.045, 0.04, 0.03, 20)
	mb.cylinder("rim_dark", Transform3D(lens, mpos + Vector3(0, 0.03, 0.016)), 0.038, 0.038, 0.004, 20)
	# ---- kicked-up spoiler across the tail
	var sy := float(rs[2])
	mb.box("paint", Transform3D(Basis(Vector3.RIGHT, -0.35), Vector3(0, sy + 0.03, ze.y - 0.05)), Vector3(float(rs[0]) * 1.9, 0.025, 0.16))
	# ---- black mesh tail panel with twin round lamps each side
	var tz := ze.y + 0.008
	var ty := lerpf(float(rs[1]), float(rs[2]), 0.58)
	var tw := float(rs[0]) * 1.8
	mb.box("trim", Transform3D(Basis(), Vector3(0, ty, tz)), Vector3(tw, 0.18, 0.02))
	for j in 5:
		mb.box("rim_dark", Transform3D(Basis(), Vector3(0, ty - 0.07 + j * 0.035, tz + 0.012)), Vector3(tw - 0.04, 0.004, 0.004))
	for j in 15:
		mb.box("rim_dark", Transform3D(Basis(), Vector3(lerpf(-tw * 0.5 + 0.03, tw * 0.5 - 0.03, j / 14.0), ty, tz + 0.012)), Vector3(0.004, 0.16, 0.004))
	for sx in [-1.0, 1.0]:
		for lx in [0.5, 0.64]:
			var lp := Vector3(float(lx) * sx, ty, tz + 0.016)
			mb.cylinder("taillight", Transform3D(lens, lp), 0.045, 0.045, 0.012, 24)
			mb.torus("chrome", Transform3D(lens, lp + Vector3(0, 0, 0.004)), 0.047, 0.005, 24, 6)
	# ---- megaphone exhausts out of the tail
	for x in [-0.3, 0.3]:
		var ep := Vector3(float(x), float(rs[1]) + 0.04, ze.y + 0.1)
		mb.cylinder("chrome", Transform3D(lens, ep), 0.028, 0.048, 0.24, 18)
		mb.cylinder("rim_dark", Transform3D(lens, ep + Vector3(0, 0, -0.121)), 0.04, 0.04, 0.004, 16)

# twin white stripes from nose to tail: over the bonnet, the roof and the tail
# deck, stopping at the glass
func _build_stripes(mb) -> void:
	var c: Array = spec["cabin"]
	var ze := _z_ends()
	var on_body := func(x: float, z: float) -> float: return _top_y(x, z) + 0.004
	var on_roof := func(x: float, z: float) -> float: return _cab_y(x, z) + 0.004
	_stripe_run(mb, ze.x + 0.05, float(c[0][0]) - 0.03, on_body, 40)
	_stripe_run(mb, float(c[1][0]) + 0.03, float(c[2][0]) + 0.03, on_roof, 16)
	_stripe_run(mb, float(c[c.size() - 1][0]) + 0.03, ze.y - 0.14, on_body, 24)

func _stripe_run(mb, z0: float, z1: float, yf: Callable, n: int) -> void:
	for side in [1.0, -1.0]:
		var xa: float = STRIPE_X.x * side
		var xb: float = STRIPE_X.y * side
		var prev := []
		for i in n + 1:
			var z := lerpf(z0, z1, float(i) / n)
			var row := [Vector3(xa, float(yf.call(xa, z)), z), Vector3(xb, float(yf.call(xb, z)), z)]
			if i > 0:
				var p0: Vector3 = prev[0]
				var p1: Vector3 = prev[1]
				var p2: Vector3 = row[1]
				var p3: Vector3 = row[0]
				var fn := (p1 - p0).cross(p3 - p0).normalized()
				if fn.y < 0.0:
					fn = -fn
				mb.quad("stripe", p0, p1, p2, p3, fn, fn, fn, fn)
			prev = row

# black louvres across the fastback glass, on two rails
func _build_louvres(mb) -> void:
	var c: Array = spec["cabin"]
	var z0 := float(c[2][0]) + 0.14
	var z1 := float(c[c.size() - 1][0]) - 0.22
	var cnt := 12
	for j in cnt:
		var z := lerpf(z0, z1, float(j) / (cnt - 1))
		var pts := []
		for k in 7:
			var x := lerpf(-0.3, 0.3, k / 6.0)
			pts.append(Vector3(x, _cab_y(x, z) + 0.02, z))
		var slope := atan2(_cab_y(0.0, z - 0.05) - _cab_y(0.0, z + 0.05), 0.1)
		var up := Vector3(0, cos(slope), sin(slope) * -1.0).normalized()
		for k in pts.size() - 1:
			mb.beam("trim", pts[k], pts[k + 1], up, 0.035, 0.035, 0.008, 0.008)
	for x in [-0.31, 0.31]:
		var rail := []
		for j in 13:
			var z := lerpf(z0 - 0.05, z1 + 0.05, j / 12.0)
			rail.append(Vector3(float(x), _cab_y(float(x), z) + 0.012, z))
		for j in rail.size() - 1:
			mb.beam("trim", rail[j], rail[j + 1], Vector3.UP, 0.02, 0.02, 0.016, 0.016)

# ---------------------------------------------------------------- wheels
# centre-lock magnesium wheels: eight straight spokes, a polished lip and a big
# red knock-off nut with ears
func _build_wheel_meshes() -> Array:
	var meshes := super()
	var rim := MB.new()
	rim.lathe("chrome", Transform3D(), [Vector2(0.232, 0.11), Vector2(0.226, 0.118), Vector2(0.214, 0.112), Vector2(0.21, 0.08),
		Vector2(0.204, -0.02), Vector2(0.21, -0.1), Vector2(0.224, -0.108)], 48)
	rim.lathe("rim_dark", Transform3D(), [Vector2(0.202, 0.07), Vector2(0.198, -0.1)], 48)
	for i in 8:
		var ang := TAU * i / 8.0
		var d := Vector3(cos(ang), 0, sin(ang))
		rim.beam("rim", d * 0.06 + Vector3(0, 0.07, 0), d * 0.205 + Vector3(0, 0.082, 0), Vector3(0, 1, 0), 0.045, 0.035, 0.03, 0.02)
	rim.cylinder("rim", Transform3D(Basis(), Vector3(0, 0.075, 0)), 0.07, 0.065, 0.03, 24)
	# knock-off nut: a red hexagon with three ears
	rim.cylinder("red", Transform3D(Basis(), Vector3(0, 0.1, 0)), 0.042, 0.042, 0.03, 6)
	for i in 3:
		var ang := TAU * i / 3.0
		var d := Vector3(cos(ang), 0, sin(ang))
		rim.beam("red", d * 0.03 + Vector3(0, 0.11, 0), d * 0.085 + Vector3(0, 0.106, 0), Vector3(0, 1, 0), 0.024, 0.014, 0.014, 0.01)
	rim.cylinder("disc", Transform3D(Basis(), Vector3(0, -0.035, 0)), 0.165, 0.165, 0.026, 40)
	return [meshes[0], rim.build(mats), meshes[2]]
