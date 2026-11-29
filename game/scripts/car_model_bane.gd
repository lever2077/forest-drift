# Bane: a late-60s muscle coupe, hand-shaped on top of car_model_proc.gd's
# body generator (an original design in that style - no maker's badges).
#
#  * Bonnet: the front wings stand proud, a shallow channel runs inside each
#    one and a raised power bulge runs down the middle.
#  * Sides: a crisp shoulder crease the full length of the car that kicks up
#    over the rear wheel (the "hip"), and the sills tuck under.
#  * Cabin: a pillarless hardtop - one long run of side glass from the A pillar
#    to the C pillar with no B pillar, chrome window frames and drip rails.
#  * Details: split tail lamps, side marker lamps, a round chrome door mirror,
#    an aerial on the wing, bonnet vents, and polished five-spoke wheels.
extends "res://scripts/car_model_proc.gd"

const HOOD_Z0 := -2.22        # where the bonnet sculpting starts / ends
const HOOD_Z1 := -0.34

# the shoulder crease height along the car: level, kicking up over the rear wheel
static func crease_y(z: float) -> float:
	return 0.70 + 0.045 * gauss(z - 1.3, 0.45)

func _body_point(z: float, a: float) -> Vector3:
	var p := super(z, a)
	var sec := section(spec, z)
	var hw: float = sec[0]
	var s := sin(a)
	# bonnet: wings proud, channels inside them, power bulge down the middle
	if s > 0.45 and _cockpit_k(z) < 0.01:
		var hood_k := sstep(HOOD_Z0, HOOD_Z0 + 0.3, z) * sstep(HOOD_Z1, HOOD_Z1 - 0.25, z)
		if hood_k > 0.0:
			var xn := clampf(absf(p.x) / maxf(hw, 0.01), 0.0, 1.0)
			var dip := 0.024 * pow(1.0 - xn * xn, 2.0)
			p.y -= dip * hood_k   # (the raised centre panel is its own piece: _build_hood_panel)
	# the shoulder crease: a narrow ridge standing out from the flank
	if s > -0.3:
		var yc := crease_y(z)
		var g := gauss((p.y - yc) / 0.022, 1.0)
		var ends := sstep(_z_ends().x, _z_ends().x + 0.12, z) * sstep(_z_ends().y, _z_ends().y - 0.1, z)
		p.x += signf(p.x) * 0.013 * g * ends
		# a little tumblehome above the crease
		if p.y > yc:
			p.x -= signf(p.x) * 0.02 * clampf((p.y - yc) / 0.2, 0.0, 1.0)
	# sills tuck under
	p.x *= 1.0 - 0.05 * clampf((0.36 - p.y) / 0.1, 0.0, 1.0)
	return p

# pillarless hardtop: side glass runs the whole way with a thin chrome line
# where the door glass meets the quarter glass; frames are chrome, not rubber
func _square_cab_key(fn: Vector3, mid: Vector3, zc: float, zr0: float, zr1: float, zm: float, steep: bool) -> String:
	var bl := belt(spec, zc)
	var c: Array = spec["cabin"]
	var h := maxf(maxf(_cabv(zc, 2), bl.y) - bl.y, 0.001)
	var t := (mid.y - bl.y) / h
	if absf(fn.x) > 0.55:
		# beside the windscreen and rear window the sides are solid body-colour
		# pillars (a wide sail panel at the back, as on these coupes)
		# side glass from just behind the windscreen pillar (its front edge
		# follows the pillar's slope) back a little way into the rear pillar
		var g0 := float(c[0][0]) + 0.2
		var g1 := zr1 + 0.12
		var in_z := zc > g0 and zc < g1
		var near_edge := (zc > g0 - 0.025 and zc <= g0) or (zc >= g1 and zc < g1 + 0.025)
		var split := absf(zc - zm) < 0.008
		if in_z and t > 0.1 and t < 0.86 and not split:
			return "glass"
		if t > 0.05 and t < 0.92 and (in_z or near_edge):
			return "chrome"
		return "paint"
	if steep:
		var xf := absf(mid.x) / maxf(bl.x, 0.01)
		# windscreen nearly full width; the rear window narrower, between wide
		# body-colour sail panels
		var wlim := 0.78 if zc < zm else 0.6
		if xf < wlim:
			return "glass"
		if xf < wlim + 0.025:
			return "chrome"   # one thin chrome surround
	return "paint"

func _build_extra(mb, e: String) -> void:
	if e != "bane_details":
		super(mb, e)
		return
	var ze := _z_ends()
	var c: Array = spec["cabin"]
	var rs := section(spec, ze.y)
	# drip rails: chrome along each side of the roof
	var zr0 := float(c[1][0]) - 0.05
	var zr1 := float(c[c.size() - 2][0]) + 0.1
	var rail := []
	for j in 17:
		var zz := lerpf(zr0, zr1, j / 16.0)
		rail.append(_cab_point(zz, 6) + Vector3(0.012, 0.004, 0))
	for side in [1.0, -1.0]:
		for j in rail.size() - 1:
			var a: Vector3 = rail[j]
			var b: Vector3 = rail[j + 1]
			mb.beam("chrome", Vector3(a.x * side, a.y, a.z), Vector3(b.x * side, b.y, b.z), Vector3.UP, 0.014, 0.014, 0.012, 0.012)
	_build_hood_panel(mb)
	# side marker lamps: amber at the front of the wing, red at the back
	for side in [1.0, -1.0]:
		for m in [[ze.x + 0.32, "amber"], [ze.y - 0.3, "taillight"]]:
			var mz: float = m[0]
			var sp := _surface(mz, 0.05, 0.004)
			mb.box(String(m[1]), Transform3D(Basis(), Vector3(sp.x * side, sp.y, mz)), Vector3(0.015, 0.035, 0.09))
	# round chrome "bullet" door mirror on the driver's door
	var mzp := float(c[0][0]) + 0.32
	var bl := belt(spec, mzp)
	var mp := Vector3(-(bl.x + 0.09), bl.y + 0.08, mzp)
	mb.beam("chrome", Vector3(-(bl.x - 0.01), bl.y + 0.01, mzp + 0.02), mp, Vector3.UP, 0.025, 0.02, 0.02, 0.018)
	mb.ellipsoid("chrome", Transform3D(Basis(), mp + Vector3(-0.02, 0.02, 0)), Vector3(0.055, 0.05, 0.075), 16, 10)
	# aerial on the right front wing
	var ap := _surface(-1.75, 1.1, 0.0)
	mb.cylinder("chrome", Transform3D(Basis(), Vector3(ap.x, ap.y + 0.4, ap.z)), 0.003, 0.003, 0.8, 6)
	mb.cylinder("chrome", Transform3D(Basis(), Vector3(ap.x, ap.y + 0.01, ap.z)), 0.012, 0.012, 0.02, 10)
	# split tail lamps: a chrome bar across the middle of each lamp, and a
	# chrome-trimmed panel between them
	var ty := lerpf(float(rs[1]), float(rs[2]), 0.68)
	for side in [1.0, -1.0]:
		var tx: float = float(rs[0]) * 0.62 * side
		mb.box("chrome", Transform3D(Basis(), Vector3(tx, ty, ze.y + 0.03)), Vector3(0.012, 0.11, 0.012))
	mb.box("chrome", Transform3D(Basis(), Vector3(0, ty + 0.06, ze.y + 0.02)), Vector3(float(rs[0]) * 1.7, 0.01, 0.01))
	mb.box("chrome", Transform3D(Basis(), Vector3(0, ty - 0.06, ze.y + 0.02)), Vector3(float(rs[0]) * 1.7, 0.01, 0.01))

# polished five-spoke wheels: straight, tapering spokes with a slot down each,
# a deep polished lip, a centre cap and five lug nuts
func _build_wheel_meshes() -> Array:
	var meshes := super()   # the 350Z's tyre (and its disc and caliper)
	var rim := MB.new()
	rim.lathe("chrome", Transform3D(), [Vector2(0.232, 0.11), Vector2(0.226, 0.118), Vector2(0.212, 0.112), Vector2(0.208, 0.07),
		Vector2(0.204, -0.02), Vector2(0.21, -0.1), Vector2(0.224, -0.108)], 48)
	rim.lathe("rim_dark", Transform3D(), [Vector2(0.202, 0.07), Vector2(0.198, -0.1)], 48)
	for i in 5:
		var ang := TAU * i / 5.0
		var d := Vector3(cos(ang), 0, sin(ang))
		rim.beam("chrome", d * 0.06 + Vector3(0, 0.06, 0), d * 0.205 + Vector3(0, 0.09, 0), Vector3(0, 1, 0), 0.07, 0.045, 0.03, 0.022)
		rim.beam("rim_dark", d * 0.08 + Vector3(0, 0.077, 0), d * 0.18 + Vector3(0, 0.1, 0), Vector3(0, 1, 0), 0.016, 0.012, 0.006, 0.006)
		var la := ang + TAU / 10.0
		rim.cylinder("chrome", Transform3D(Basis(), Vector3(cos(la) * 0.05, 0.08, sin(la) * 0.05)), 0.009, 0.008, 0.02, 6)
	rim.cylinder("chrome", Transform3D(Basis(), Vector3(0, 0.07, 0)), 0.065, 0.06, 0.03, 24)
	rim.ellipsoid("chrome", Transform3D(Basis(), Vector3(0, 0.085, 0)), Vector3(0.04, 0.015, 0.04), 16, 6)
	rim.cylinder("disc", Transform3D(Basis(), Vector3(0, -0.035, 0)), 0.165, 0.165, 0.026, 40)
	return [meshes[0], rim.build(mats), meshes[2]]

# bonnet surface height at (x, z): the top of the body section there
func _hood_y(x: float, z: float) -> float:
	var lo := 0.0
	var hi := PI * 0.5
	for i in 16:   # the section's x shrinks as the angle goes up to the top
		var mid := (lo + hi) * 0.5
		if absf(_body_point(z, mid).x) > absf(x):
			lo = mid
		else:
			hi = mid
	return _body_point(z, (lo + hi) * 0.5).y

# the raised centre panel on the bonnet: a flat-topped panel with steep sides
# and a squared-off front, running back to the windscreen, outlined by a seam,
# with two vents near its front
const PANEL_W := 0.36        # half width at the base
const PANEL_H := 0.05        # height above the bonnet
const PANEL_EDGE := 0.05     # how wide the sloping sides are

func _build_hood_panel(mb) -> void:
	var c: Array = spec["cabin"]
	var z0 := HOOD_Z0 + 0.42                 # front edge
	var z1 := float(c[0][0]) - 0.02          # runs back to the windscreen base
	var nx := 48
	var nz := 44
	var grid := []
	for j in nz + 1:
		var z := lerpf(z0 - 0.06, z1, float(j) / nz)
		var row := []
		for i in nx + 1:
			var x := lerpf(-PANEL_W - 0.02, PANEL_W + 0.02, float(i) / nx)
			var hx := sstep(PANEL_W, PANEL_W - PANEL_EDGE, absf(x))
			var hz := sstep(z0 - 0.06, z0, z)
			row.append(Vector3(x, _hood_y(x, z) + 0.003 + PANEL_H * hx * hz, z))
		grid.append(row)
	for j in nz:
		for i in nx:
			var a: Vector3 = grid[j][i]
			var b: Vector3 = grid[j][i + 1]
			var cc: Vector3 = grid[j + 1][i + 1]
			var d: Vector3 = grid[j + 1][i]
			var fn := (b - a).cross(d - a).normalized()
			if fn.y < 0.0:
				fn = -fn
			mb.quad("paint", a, b, cc, d, fn, fn, fn, fn)
	# seam round the base of the panel
	var edge_l := []
	var edge_r := []
	for j in 21:
		var z := lerpf(z0, z1, j / 20.0)
		edge_l.append(Vector3(-PANEL_W, _hood_y(PANEL_W, z) + 0.005, z))
		edge_r.append(Vector3(PANEL_W, _hood_y(PANEL_W, z) + 0.005, z))
	for e in [edge_l, edge_r]:
		for j in e.size() - 1:
			mb.beam("seam", e[j], e[j + 1], Vector3.UP, 0.006, 0.006, 0.004, 0.004)
	var fy := _hood_y(0.0, z0 - 0.03)
	mb.beam("seam", Vector3(-PANEL_W, fy + 0.005, z0 - 0.05), Vector3(PANEL_W, fy + 0.005, z0 - 0.05), Vector3.UP, 0.006, 0.006, 0.004, 0.004)
	# two vents in the top of the panel, near its front
	var vz := z0 + 0.3
	var vy := _hood_y(0.0, vz) + 0.003 + PANEL_H
	for sx in [-0.13, 0.13]:
		mb.box("trim", Transform3D(Basis(), Vector3(sx, vy + 0.004, vz)), Vector3(0.11, 0.012, 0.18))
		for j in 4:
			mb.box("chrome", Transform3D(Basis(), Vector3(sx, vy + 0.012, vz - 0.06 + j * 0.04)), Vector3(0.1, 0.004, 0.008))
