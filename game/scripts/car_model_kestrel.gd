# Kestrel: a late-80s hot hatch, hand-shaped on top of car_model_proc.gd's body
# generator (an original design in that style - no maker's badges).
#
#  * Body: short and boxy, flat sides with a level waist crease, a near-upright
#    tailgate; black flared arches joined by black side skirts.
#  * Cabin: big glass in black frames - a long door window back to a black
#    B pillar, a quarter window, a wide body-colour rear pillar, the tailgate
#    glass in a black surround with a rear wiper, a roof spoiler over it.
#  * Front: square headlamps either side of a slatted black grille, wraparound
#    indicators, a chunky black bumper with round fog lamps.
#  * Rear: wraparound tail lamps joined by a black panel, a black bumper, the
#    tailgate's shut lines and handle, an exhaust poking out under the bumper.
#  * Wheels: white mesh wheels (crossed thin spokes) with a polished lip.
extends "res://scripts/car_model_proc.gd"

const CREASE_Y := 0.66

func _body_point(z: float, a: float) -> Vector3:
	var p := super(z, a)
	var s := sin(a)
	var ze := _z_ends()
	var ends := sstep(ze.x, ze.x + 0.1, z) * sstep(ze.y, ze.y - 0.08, z)
	if s > -0.4 and s < BELT_S + 0.05:
		# the waist crease, and the side leaning in a touch above it
		p.x += signf(p.x) * 0.011 * gauss((p.y - CREASE_Y) / 0.016, 1.0) * ends
		if p.y > CREASE_Y:
			p.x -= signf(p.x) * 0.02 * clampf((p.y - CREASE_Y) / 0.2, 0.0, 1.0) * ends
	p.x *= 1.0 - 0.04 * clampf((0.38 - p.y) / 0.1, 0.0, 1.0)
	return p

# the side of the body at height y (right side, x > 0)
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

# ---------------------------------------------------------------- glass
func _square_cab_key(fn: Vector3, mid: Vector3, zc: float, zr0: float, zr1: float, zm: float, steep: bool) -> String:
	var bl := belt(spec, zc)
	var c: Array = spec["cabin"]
	var h := maxf(maxf(_cabv(zc, 2), bl.y) - bl.y, 0.001)
	var t := (mid.y - bl.y) / h
	if absf(fn.x) > 0.55:
		var zf := float(c[0][0])
		var zl := float(c[c.size() - 1][0])
		var g0 := lerpf(zf, zr0, t) + 0.09        # door glass starts behind a black A pillar
		var zb := 0.9                             # B pillar (the door's back edge)
		var g1 := lerpf(zl, zr1, t) - 0.2         # quarter glass ends at a wide rear pillar
		if zc > g1 + 0.03 or t < 0.06 or t > 0.93:
			return "paint"
		if zc < g0 or zc > g1 or absf(zc - zb) < 0.035 or t < 0.1 or t > 0.88:
			return "trim"
		return "glass"
	if steep:
		# (on sloping glass every face is the top of its section)
		var w := lerpf(bl.x, minf(_cabv(zc, 1), bl.x) * 0.85, clampf(t, 0.0, 1.0))
		var xf := absf(mid.x) / maxf(w, 0.01)
		var wlim := 0.86 if zc < zm else 0.76
		if xf < wlim:
			return "glass"
		if xf < wlim + 0.09:
			return "trim"
	return "paint"

# ---------------------------------------------------------------- lights etc.
func _build_lights(mb) -> void:
	var ze := _z_ends()
	mb.box("plate", Transform3D(Basis(), Vector3(0, 0.41, ze.x - 0.135)), Vector3(0.42, 0.1, 0.02))
	mb.box("plate", Transform3D(Basis(), Vector3(0, 0.43, ze.y + 0.135)), Vector3(0.42, 0.11, 0.02))

func _build_extra(mb, e: String) -> void:
	if e != "kestrel_details":
		super(mb, e)
		return
	var ze := _z_ends()
	var c: Array = spec["cabin"]
	var fs := section(spec, ze.x)
	var rs := section(spec, ze.y)
	var lens := Basis(Vector3.RIGHT, PI / 2)
	# ---- front: square headlamps, slatted grille, wraparound indicators
	var fz := ze.x - 0.008
	var hy := 0.6
	for sx in [-1.0, 1.0]:
		var hx: float = 0.53 * sx
		mb.box("trim", Transform3D(Basis(), Vector3(hx, hy, fz + 0.006)), Vector3(0.36, 0.15, 0.02))
		mb.box("headlight", Transform3D(Basis(), Vector3(hx, hy, fz - 0.002)), Vector3(0.33, 0.12, 0.02))
		mb.cylinder("projector", Transform3D(lens, Vector3(hx + 0.07 * sx, hy, fz - 0.012)), 0.04, 0.04, 0.01, 20)
		mb.cylinder("projector", Transform3D(lens, Vector3(hx - 0.06 * sx, hy, fz - 0.012)), 0.03, 0.03, 0.01, 18)
		mb.box("trim", Transform3D(Basis(), Vector3(hx + 0.005 * sx, hy, fz - 0.014)), Vector3(0.006, 0.12, 0.004))   # divider
		# indicator wrapping round the corner
		mb.box("amber", Transform3D(Basis(), Vector3(0.78 * sx, hy, fz + 0.01)), Vector3(0.1, 0.12, 0.02))
		mb.box("amber", Transform3D(Basis(Vector3.UP, 0.9 * sx), Vector3(0.85 * sx, hy, fz + 0.06)), Vector3(0.1, 0.12, 0.02))
	mb.box("trim", Transform3D(Basis(), Vector3(0, hy, fz + 0.004)), Vector3(0.68, 0.13, 0.02))
	for j in 4:
		mb.box("rim_dark", Transform3D(Basis(), Vector3(0, hy - 0.045 + j * 0.03, fz - 0.01)), Vector3(0.64, 0.008, 0.006))
	# a thin red pinstripe across the grille (the hot-hatch touch)
	mb.box("red", Transform3D(Basis(), Vector3(0, hy - 0.06, fz - 0.012)), Vector3(0.66, 0.006, 0.004))
	# ---- front bumper: a chunky black block wrapping round the corners, round
	# fog lamps in it, a slot intake under it
	var by := 0.41
	mb.box("trim", Transform3D(Basis(), Vector3(0, by, ze.x - 0.06)), Vector3(float(fs[0]) * 2.1, 0.18, 0.14))
	for sx in [-1.0, 1.0]:
		mb.box("trim", Transform3D(Basis(Vector3.UP, 0.4 * sx), Vector3((float(fs[0]) + 0.03) * sx, by, ze.x + 0.04)), Vector3(0.07, 0.18, 0.22))
		var fp := Vector3(0.6 * sx, by - 0.005, ze.x - 0.13)
		mb.cylinder("rim_dark", Transform3D(lens, fp + Vector3(0, 0, 0.004)), 0.062, 0.062, 0.01, 24)
		mb.cylinder("headlight", Transform3D(lens, fp), 0.05, 0.05, 0.01, 24)
		mb.torus("chrome", Transform3D(lens, fp + Vector3(0, 0, -0.004)), 0.054, 0.005, 24, 6)
	mb.box("rim_dark", Transform3D(Basis(), Vector3(0, by - 0.075, ze.x - 0.132)), Vector3(0.9, 0.025, 0.006))
	# ---- rear: wraparound tail lamps, a black panel between them over the
	# tailgate handle, the tailgate shut lines, black bumper, exhaust
	var tz := ze.y + 0.008
	var ty := 0.74
	var lw := 0.34
	for sx in [-1.0, 1.0]:
		var lx: float = (float(rs[0]) - lw * 0.5 - 0.02) * sx
		mb.box("trim", Transform3D(Basis(), Vector3(lx, ty, tz)), Vector3(lw + 0.02, 0.17, 0.02))
		mb.box("taillight", Transform3D(Basis(), Vector3(lx, ty + 0.025, tz + 0.008)), Vector3(lw, 0.09, 0.012))
		mb.box("amber", Transform3D(Basis(), Vector3(lx + 0.09 * sx, ty - 0.05, tz + 0.008)), Vector3(lw * 0.45, 0.04, 0.012))
		mb.box("headlight", Transform3D(Basis(), Vector3(lx - 0.08 * sx, ty - 0.05, tz + 0.008)), Vector3(lw * 0.45, 0.04, 0.012))
		mb.box("taillight", Transform3D(Basis(Vector3.UP, -0.9 * sx), Vector3((float(rs[0]) + 0.015) * sx, ty + 0.01, ze.y - 0.045)), Vector3(0.1, 0.13, 0.012))
		# tailgate shut line up each side, just inside the lamps
		var gx: float = (float(rs[0]) - lw - 0.04) * sx
		mb.box("seam", Transform3D(Basis(), Vector3(gx, 0.78, tz + 0.002)), Vector3(0.006, 0.26, 0.006))
	var pw := (float(rs[0]) - lw - 0.06) * 2.0
	mb.box("trim", Transform3D(Basis(), Vector3(0, ty + 0.02, tz)), Vector3(pw, 0.11, 0.02))
	mb.box("seam", Transform3D(Basis(), Vector3(0, 0.65, tz + 0.002)), Vector3(pw + 0.08, 0.006, 0.006))
	mb.box("chrome", Transform3D(Basis(), Vector3(0, 0.68, tz + 0.012)), Vector3(0.16, 0.02, 0.02))
	var rb := 0.42
	mb.box("trim", Transform3D(Basis(), Vector3(0, rb, ze.y + 0.06)), Vector3(float(rs[0]) * 2.08, 0.18, 0.14))
	for sx in [-1.0, 1.0]:
		mb.box("trim", Transform3D(Basis(Vector3.UP, -0.4 * sx), Vector3((float(rs[0]) + 0.03) * sx, rb, ze.y - 0.03)), Vector3(0.07, 0.18, 0.2))
		mb.box("taillight", Transform3D(Basis(), Vector3(0.62 * sx, rb + 0.03, ze.y + 0.132)), Vector3(0.12, 0.03, 0.006))   # reflectors
	var ex := Vector3(-0.45, 0.29, ze.y + 0.1)
	mb.cylinder("chrome", Transform3D(lens, ex), 0.042, 0.04, 0.2, 18)
	mb.cylinder("rim_dark", Transform3D(lens, ex + Vector3(0, 0, 0.101)), 0.032, 0.032, 0.004, 16)
	# ---- black arch flares and side skirts
	for za in AXLES_Z:
		var arc := []
		for j in 15:
			var a := lerpf(0.12, PI - 0.12, j / 14.0)
			var zz: float = float(za) + cos(a) * (WHEEL_ARCH + 0.04)
			var yy := AXLE_Y + sin(a) * (WHEEL_ARCH + 0.04)
			arc.append(Vector3(_side_x(zz, yy) + 0.02, yy, zz))
		for side in [1.0, -1.0]:
			for j in arc.size() - 1:
				var a: Vector3 = arc[j]
				var b: Vector3 = arc[j + 1]
				var m := (a + b) * 0.5
				var rad := Vector3(0, m.y - AXLE_Y, m.z - float(za)).normalized()
				var ext := (b - a) * 0.2   # overlap the pieces so no paint shows between them
				a -= ext
				b += ext
				mb.beam("trim", Vector3(a.x * side, a.y, a.z), Vector3(b.x * side, b.y, b.z), rad, 0.06, 0.06, 0.08, 0.08)
	var zs0 := float(AXLES_Z[0]) + WHEEL_ARCH + 0.06
	var zs1 := float(AXLES_Z[1]) - WHEEL_ARCH - 0.06
	for side in [1.0, -1.0]:
		var sxk := _side_x((zs0 + zs1) * 0.5, 0.36) + 0.01
		mb.box("trim", Transform3D(Basis(), Vector3(sxk * side, 0.35, (zs0 + zs1) * 0.5)), Vector3(0.06, 0.11, zs1 - zs0 + 0.04))
	# ---- black door mirrors on both doors
	var mz := float(c[0][0]) + 0.32
	var bl := belt(spec, mz)
	for side in [1.0, -1.0]:
		var base := Vector3((bl.x - 0.01) * side, bl.y + 0.03, mz)
		var mp := Vector3((bl.x + 0.11) * side, bl.y + 0.1, mz + 0.02)
		mb.beam("trim", base, mp, Vector3.UP, 0.04, 0.025, 0.03, 0.02)
		mb.box("trim", Transform3D(Basis(), mp + Vector3(0.02 * side, 0.02, 0)), Vector3(0.13, 0.09, 0.06))
		mb.box("chrome", Transform3D(Basis(), mp + Vector3(0.02 * side, 0.02, 0.031)), Vector3(0.115, 0.075, 0.004))
	# ---- roof spoiler over the tailgate, with end plates
	var zr := float(c[c.size() - 2][0])
	var yr := float(c[c.size() - 2][2])
	var sb := Basis(Vector3.RIGHT, 0.2)
	mb.box("paint", Transform3D(sb, Vector3(0, yr - 0.005, zr + 0.12)), Vector3(0.98, 0.03, 0.24))
	for sx in [-1.0, 1.0]:
		mb.box("paint", Transform3D(sb, Vector3(0.49 * sx, yr - 0.03, zr + 0.13)), Vector3(0.02, 0.06, 0.23))
	# ---- rear wiper lying on the tailgate glass
	var zl := float(c[c.size() - 1][0])
	var blr := belt(spec, zl)
	var g_lo := Vector3(0, blr.y, zl)
	var g_hi := Vector3(0, yr, zr)
	var up := (g_hi - g_lo).normalized()
	var nrm := Vector3(0, -up.z, up.y)   # out of the glass (backwards and up)
	if nrm.z < 0.0:
		nrm = -nrm
	var piv := g_lo + up * 0.08 + nrm * 0.02
	mb.cylinder("trim", Transform3D(Basis(Vector3.RIGHT, PI / 2 - atan2(up.y, -up.z)), piv), 0.018, 0.018, 0.02, 12)
	var tip := piv + (up * 0.85 + Vector3(-0.53, 0, 0)).normalized() * 0.36
	mb.beam("trim", piv, tip, nrm, 0.014, 0.01, 0.01, 0.008)
	mb.beam("trim", tip + (tip - piv).normalized() * -0.3, tip, nrm, 0.012, 0.012, 0.014, 0.014)

# ---------------------------------------------------------------- wheels
# white mesh wheels: two sets of thin spokes crossing into a lattice, a
# polished lip, a centre cap
func _build_wheel_meshes() -> Array:
	var meshes := super()
	var rim := MB.new()
	rim.lathe("chrome", Transform3D(), [Vector2(0.232, 0.11), Vector2(0.226, 0.118), Vector2(0.214, 0.112), Vector2(0.21, 0.08),
		Vector2(0.204, -0.02), Vector2(0.21, -0.1), Vector2(0.224, -0.108)], 48)
	rim.lathe("rim_dark", Transform3D(), [Vector2(0.202, 0.07), Vector2(0.198, -0.1)], 48)
	rim.cylinder("rim", Transform3D(Basis(), Vector3(0, 0.07, 0)), 0.21, 0.21, 0.012, 48, false)   # outer ring the spokes meet
	for i in 12:
		var ang := TAU * i / 12.0
		for tw in [-0.35, 0.35]:
			var d0 := Vector3(cos(ang), 0, sin(ang))
			var d1 := Vector3(cos(ang + tw), 0, sin(ang + tw))
			rim.beam("rim", d0 * 0.065 + Vector3(0, 0.085, 0), d1 * 0.2 + Vector3(0, 0.078, 0), Vector3(0, 1, 0), 0.012, 0.012, 0.012, 0.012)
	rim.cylinder("rim", Transform3D(Basis(), Vector3(0, 0.08, 0)), 0.07, 0.068, 0.02, 24)
	for i in 4:
		var la := TAU * i / 4.0 + PI / 4
		rim.cylinder("chrome", Transform3D(Basis(), Vector3(cos(la) * 0.045, 0.094, sin(la) * 0.045)), 0.009, 0.008, 0.014, 6)
	rim.cylinder("rim_dark", Transform3D(Basis(), Vector3(0, 0.094, 0)), 0.025, 0.025, 0.006, 16)
	rim.cylinder("disc", Transform3D(Basis(), Vector3(0, -0.035, 0)), 0.165, 0.165, 0.026, 40)
	return [meshes[0], rim.build(mats), meshes[2]]
