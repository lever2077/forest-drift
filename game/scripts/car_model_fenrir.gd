# Fenrir: a late-60s endurance racer, hand-shaped on top of car_model_proc.gd's
# body generator (an original design in that style - no maker's badges).
#
#  * Body: the wings over all four wheels rise out of a low middle as one smooth
#    surface; the nose dips between the front wings, the rear deck between the
#    rear ones.
#  * Lamps: round lamps set into the front wings under clear glass covers.
#  * Details: an air scoop on each flank behind the door, slim tail fins on the
#    rear wings, and the white number roundel on the nose (from the spec).
extends "res://scripts/car_model_proc.gd"

const HUMP_H := 0.22       # how far the wings rise over the wheels
const HUMP_X := 0.42       # the wings start this far out (fraction of half width)

func _hump(z: float) -> float:
	return maxf(gauss(z - float(AXLES_Z[0]), 0.55), gauss(z - float(AXLES_Z[1]), 0.6) * 1.05)

func _body_point(z: float, a: float) -> Vector3:
	var p := super(z, a)
	var s := sin(a)
	if s > 0.05:
		var hw: float = section(spec, z)[0]
		var xn := clampf(absf(p.x) / maxf(hw, 0.01), 0.0, 1.0)
		var wx := sstep(HUMP_X, HUMP_X + 0.3, xn)
		var open := _cockpit_k(z) if s > BELT_S else 0.0
		# the wing rises over the wheel; the middle dips a little between them
		var rise := HUMP_H * _hump(z) * wx * s * (1.0 - open)
		var dip := 0.035 * _hump(z) * (1.0 - wx) * s * (1.0 - open)
		p.y += rise - dip
	return p

# the top of the body at (x, z): searched along the section like _surface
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

func _build_extra(mb, e: String) -> void:
	if e != "fenrir_details":
		super(mb, e)
		return
	var ze := _z_ends()
	# covered lamps: a dark recess with a round lamp under a clear glass cover,
	# on the front of each front wing
	var lz := float(AXLES_Z[0]) - 0.48
	for sx in [-1.0, 1.0]:
		var lx: float = 0.74 * sx
		var ly := _top_y(lx, lz)
		var ya := _top_y(lx, lz - 0.1)
		var yb := _top_y(lx, lz + 0.1)
		var tb := Basis(Vector3.RIGHT, atan2(ya - yb, 0.2))
		mb.box("trim", Transform3D(tb, Vector3(lx, ly - 0.012, lz)), Vector3(0.17, 0.03, 0.26))
		mb.cylinder("headlight", Transform3D(tb * Basis(Vector3.RIGHT, PI / 2 + 0.7), Vector3(lx, ly + 0.002, lz - 0.02)), 0.06, 0.06, 0.02, 24)
		mb.cylinder("projector", Transform3D(tb * Basis(Vector3.RIGHT, PI / 2 + 0.7), Vector3(lx, ly + 0.01, lz - 0.03)), 0.03, 0.03, 0.01, 16)
		mb.ellipsoid("glass", Transform3D(tb, Vector3(lx, ly + 0.004, lz)), Vector3(0.09, 0.035, 0.14), 24, 10, Color.WHITE, 0.0)
	# air scoops on the flanks behind the doors
	var sz := 0.85
	for side in [1.0, -1.0]:
		var sp := _surface(sz, 0.05, 0.002)
		mb.box("trim", Transform3D(Basis(Vector3.UP, 0.12 * side), Vector3(sp.x * side, sp.y, sz)), Vector3(0.02, 0.12, 0.36))
		for j in 3:
			mb.box("rim_dark", Transform3D(Basis(), Vector3(sp.x * side + 0.006 * side, sp.y - 0.04 + j * 0.04, sz)), Vector3(0.008, 0.006, 0.32))
	# slim tail fins rising from the rear wings
	var fz := ze.y - 0.35
	for sx in [-1.0, 1.0]:
		var fx: float = 0.74 * sx
		var fy := _top_y(fx, fz)
		mb.box("paint", Transform3D(Basis(Vector3.RIGHT, -0.4), Vector3(fx, fy + 0.07, fz)), Vector3(0.03, 0.16, 0.42))

# the canopy glass, like a normal car: a windscreen in front and two side
# windows each side, split by pillars (a body-colour pillar beside the
# windscreen, a dark divider between the side windows); painted roof, solid back
func _square_cab_key(fn: Vector3, mid: Vector3, zc: float, zr0: float, zr1: float, zm: float, steep: bool) -> String:
	var bl := belt(spec, zc)
	var h := maxf(maxf(_cabv(zc, 2), bl.y) - bl.y, 0.001)
	var t := (mid.y - bl.y) / h
	var front := zc < zm
	if absf(fn.x) > 0.5:
		# sides: pillars where the windscreen and the solid back meet them
		if steep:
			return "paint"
		var in_z := zc > zr0 + 0.05 and zc < zr1 - 0.03
		var divider := absf(zc - lerpf(zr0, zr1, 0.55)) < 0.035
		if in_z and not divider and t > 0.1 and t < 0.84:
			return "glass"
		if zc > zr0 + 0.025 and zc < zr1 - 0.005 and t > 0.05 and t < 0.9:
			return "trim"
		return "paint"
	if steep and front:
		var xf := absf(mid.x) / maxf(bl.x, 0.01)
		# (on the sloping windscreen every face is the top of its section, so
		# only how far out it is decides glass or pillar)
		if xf < 0.8:
			return "glass"
		if xf < 0.86:
			return "trim"
	return "paint"   # roof and the solid back
