# Stiletto: a small late-60s mid-engine sports car, hand-shaped on top of
# car_model_proc.gd's body generator (an original design in that style - no
# maker's badges).
#
#  * Body: the front wings peak over the wheels with the nose dipping between
#    them, and the rear haunches swell over the back wheels.
#  * Cabin: a short teardrop canopy ending in a near-upright rear window, with
#    "flying buttress" sails running from the roof back to the tail on either
#    side of it, the engine cover vents between them.
#  * Details: round lamps under glass covers in the wing tops, scalloped scoops
#    in the flanks, quad round tail lamps in a black cut-off tail, slim split
#    chrome bumpers, centre exhausts, slotted wheels with eared spinners.
extends "res://scripts/car_model_proc.gd"

func _body_point(z: float, a: float) -> Vector3:
	var p := super(z, a)
	var s := sin(a)
	if s > 0.05:
		var hw: float = section(spec, z)[0]
		var xn := clampf(absf(p.x) / maxf(hw, 0.01), 0.0, 1.0)
		var open := _cockpit_k(z) if s > BELT_S else 0.0
		var wx := sstep(0.35, 0.8, xn)
		# wing peaks over the front wheels, haunches over the back ones
		var rise := 0.055 * gauss((z - float(AXLES_Z[0])) / 0.55, 1.0) + 0.04 * gauss((z - float(AXLES_Z[1])) / 0.6, 1.0)
		p.y += rise * wx * s * (1.0 - open)
		# the nose dips between the wings
		p.y -= 0.02 * gauss((z - float(AXLES_Z[0])) / 0.6, 1.0) * (1.0 - wx) * s * (1.0 - open)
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

# the tail lamps and plates are in the details
func _build_lights(mb) -> void:
	var ze := _z_ends()
	# (no front plate: it would cover the oval grille)
	mb.box("plate", Transform3D(Basis(), Vector3(0, 0.42, ze.y + 0.014)), Vector3(0.42, 0.11, 0.02))

# where the nose (front) or the tail (back) surface is at (x, y)
func _end_z(x: float, y: float, front: bool) -> float:
	var ze := _z_ends()
	var z := ze.x if front else ze.y
	for i in 80:
		if _side_x(z, y) >= absf(x):
			break
		z += 0.01 if front else -0.01
	return z

# a chrome blade hugging the nose or tail from x0 to x1 at height y
func _blade(mb, x0: float, x1: float, y: float, front: bool) -> void:
	var pts := []
	for j in 9:
		var x := lerpf(x0, x1, j / 8.0)
		pts.append(Vector3(x, y, _end_z(x, y, front) + (-0.018 if front else 0.018)))
	for j in pts.size() - 1:
		mb.beam("chrome", pts[j], pts[j + 1], Vector3.UP, 0.028, 0.028, 0.026, 0.026)

func _build_extra(mb, e: String) -> void:
	if e != "stiletto_details":
		super(mb, e)
		return
	var ze := _z_ends()
	var rs := section(spec, ze.y)
	var lens := Basis(Vector3.RIGHT, PI / 2)
	_build_sails(mb)
	# ---- covered lamps in the wing tops: a dark recess, the lamp, a glass cover
	var lz := ze.x + 0.36
	for sx in [-1.0, 1.0]:
		var lx: float = 0.58 * sx
		var ly := _top_y(lx, lz)
		var tb := Basis(Vector3.RIGHT, atan2(_top_y(lx, lz - 0.12) - _top_y(lx, lz + 0.12), 0.24))
		var lb := tb * Basis(Vector3.RIGHT, PI / 2 + 0.6)
		mb.ellipsoid("trim", Transform3D(tb, Vector3(lx, ly - 0.015, lz)), Vector3(0.1, 0.03, 0.2), 20, 8)
		mb.cylinder("headlight", Transform3D(lb, Vector3(lx, ly + 0.002, lz - 0.02)), 0.068, 0.068, 0.02, 28)
		mb.cylinder("projector", Transform3D(lb, Vector3(lx, ly + 0.01, lz - 0.03)), 0.033, 0.033, 0.01, 20)
		mb.ellipsoid("glass", Transform3D(tb, Vector3(lx, ly + 0.003, lz)), Vector3(0.105, 0.045, 0.21), 24, 10, Color.WHITE, 0.0)
		mb.torus("chrome", Transform3D(tb.scaled(Vector3(1.0, 1.0, 2.0)), Vector3(lx, ly + 0.004, lz)), 0.104, 0.005, 32, 6)
	# ---- scalloped scoops in the flanks, ahead of the rear wheels
	for side in [1.0, -1.0]:
		var sz := 0.66
		var sy := 0.53
		var sxp := _side_x(sz, sy)
		var sb := Basis(Vector3.UP, 0.08 * side) * Basis(Vector3.BACK, -0.12 * side)
		mb.ellipsoid("trim", Transform3D(sb, Vector3(sxp * side, sy, sz)), Vector3(0.022, 0.075, 0.23), 20, 10)
		mb.ellipsoid("rim_dark", Transform3D(sb, Vector3((sxp + 0.004) * side, sy - 0.005, sz + 0.03)), Vector3(0.02, 0.05, 0.16), 16, 8)
	# ---- split chrome bumpers: a slim blade each side of the grille hugging
	# the nose, and one each side of the plate hugging the tail
	for sx in [-1.0, 1.0]:
		_blade(mb, 0.17 * sx, 0.55 * sx, 0.36, true)
		_blade(mb, 0.26 * sx, (float(rs[0]) - 0.04) * sx, 0.4, false)
	# ---- cut-off tail: a black panel with quad round tail lamps
	var tz := ze.y + 0.008
	var ty := 0.58
	mb.box("trim", Transform3D(Basis(), Vector3(0, ty, tz)), Vector3(float(rs[0]) * 1.78, 0.16, 0.02))
	for sx in [-1.0, 1.0]:
		for lx in [0.46, 0.66]:
			var lp := Vector3(float(lx) * sx, ty, tz + 0.01)
			mb.cylinder("taillight", Transform3D(lens, lp), 0.058, 0.058, 0.012, 24)
			mb.torus("chrome", Transform3D(lens, lp + Vector3(0, 0, 0.004)), 0.06, 0.006, 24, 6)
		mb.box("headlight", Transform3D(Basis(), Vector3(0.22 * sx, ty, tz + 0.01)), Vector3(0.08, 0.04, 0.012))   # reversing lamps
	# centre exhausts under the plate
	for x in [-0.08, 0.08]:
		var ep := Vector3(float(x), 0.31, ze.y + 0.03)
		mb.cylinder("chrome", Transform3D(lens, ep), 0.035, 0.035, 0.14, 16)
		mb.cylinder("rim_dark", Transform3D(lens, ep + Vector3(0, 0, 0.071)), 0.026, 0.026, 0.004, 12)

# ---------------------------------------------------------------- sails
# a sail on each side: from the roof's back corner over the deck to the tail.
# Its section is a peaked ridge: an outer face down to the body (wide where it
# wraps the cabin's back corner, slim on the deck), an inner face down to the
# engine cover beside the rear window
func _build_sails(mb) -> void:
	var c: Array = spec["cabin"]
	var ze := _z_ends()
	var z0 := float(c[c.size() - 2][0]) - 0.04     # where the roof ends
	var zl := float(c[c.size() - 1][0])            # the bottom of the rear window
	var z1 := ze.y - 0.08
	var y0 := float(c[c.size() - 2][2]) - 0.035
	var x1 := 0.66
	var y1 := _top_y(x1, z1) + 0.02
	var n := 48
	var rows := []
	for i in n + 1:
		var t := float(i) / n
		var z := lerpf(z0, z1, t)
		var tx := lerpf(0.42, x1, pow(t, 0.8))
		var ty := lerpf(y0, y1, 1.0 - pow(1.0 - t, 1.5))
		var wrap := 1.0 - sstep(0.0, 0.35, t)          # wide over the cabin's back corner
		var bl := belt(spec, z)
		var ox := lerpf(tx + 0.07, bl.x + 0.01, wrap)
		var ix := tx - 0.06
		var oy := maxf(_top_y(ox, z), bl.y) - 0.01 if z > zl else bl.y - 0.01
		var iy := maxf(_top_y(ix, z), bl.y) - 0.01 if z > zl else bl.y - 0.01
		var o := Vector3(ox, oy, z)
		var tp := Vector3(tx, ty, z)
		# the outer face bulges out a little where it wraps the cabin
		var mid := (o + tp) * 0.5
		var out := Vector3(tp.y - o.y, o.x - tp.x, 0).normalized()
		if out.x < 0.0:
			out = -out
		mid += out * (0.012 + 0.05 * wrap)
		rows.append([o, mid, tp, Vector3(ix, iy, z)])
	# smooth normals across the sail (it's one curved panel, not facets)
	var norms := []
	for i in n + 1:
		var nrow := []
		for k in 4:
			var tz: Vector3 = rows[mini(i + 1, n)][k] - rows[maxi(i - 1, 0)][k]
			var tc: Vector3 = rows[i][mini(k + 1, 3)] - rows[i][maxi(k - 1, 0)]
			var nv := tc.cross(tz).normalized()
			var want := Vector3(1, 0.4, 0) if k < 2 else (Vector3.UP if k == 2 else Vector3(-1, 0.4, 0))
			if nv.dot(want) < 0.0:
				nv = -nv
			nrow.append(nv)
		norms.append(nrow)
	for side in [1.0, -1.0]:
		var m := Vector3(side, 1, 1)
		for i in n:
			for k in 3:
				var p0: Vector3 = rows[i][k] * m
				var p1: Vector3 = rows[i][k + 1] * m
				var p2: Vector3 = rows[i + 1][k + 1] * m
				var p3: Vector3 = rows[i + 1][k] * m
				mb.quad("paint", p0, p1, p2, p3, norms[i][k] * m, norms[i][k + 1] * m, norms[i + 1][k + 1] * m, norms[i + 1][k] * m)

# ---------------------------------------------------------------- wheels
# slotted wheels: a dished face with seven long slots, a polished lip and a
# chrome eared spinner in the middle
func _build_wheel_meshes() -> Array:
	var meshes := super()
	var rim := MB.new()
	rim.lathe("chrome", Transform3D(), [Vector2(0.232, 0.11), Vector2(0.226, 0.118), Vector2(0.214, 0.112), Vector2(0.21, 0.08),
		Vector2(0.204, -0.02), Vector2(0.21, -0.1), Vector2(0.224, -0.108)], 48)
	rim.lathe("rim_dark", Transform3D(), [Vector2(0.202, 0.07), Vector2(0.198, -0.1)], 48)
	rim.cylinder("rim", Transform3D(Basis(), Vector3(0, 0.08, 0)), 0.206, 0.206, 0.012, 48)
	for i in 7:
		var ang := TAU * i / 7.0
		var d := Vector3(cos(ang), 0, sin(ang))
		rim.beam("rim_dark", d * 0.095 + Vector3(0, 0.088, 0), d * 0.18 + Vector3(0, 0.088, 0), Vector3(0, 1, 0), 0.028, 0.045, 0.004, 0.004)
	# the spinner: a domed hub and two ears
	rim.cylinder("chrome", Transform3D(Basis(), Vector3(0, 0.095, 0)), 0.06, 0.055, 0.025, 24)
	rim.ellipsoid("chrome", Transform3D(Basis(), Vector3(0, 0.108, 0)), Vector3(0.04, 0.02, 0.04), 16, 6)
	for sxp in [-1.0, 1.0]:
		rim.beam("chrome", Vector3(0.03 * sxp, 0.11, 0), Vector3(0.1 * sxp, 0.104, 0), Vector3(0, 1, 0), 0.03, 0.016, 0.014, 0.01)
	rim.cylinder("disc", Transform3D(Basis(), Vector3(0, -0.035, 0)), 0.165, 0.165, 0.026, 40)
	return [meshes[0], rim.build(mats), meshes[2]]
