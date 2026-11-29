# Boxius: a boxy four-door off-roader, hand-shaped on top of car_model_proc.gd's
# body generator (an original design in that style - no maker's badges).
#
#  * Cabin: a straight, upright windscreen in a body-colour frame, a flat black
#    hardtop roof, flat glass; four doors, so two side windows each side with
#    black pillars, a rear quarter window, and a vertical tailgate window.
#  * Details: square black door mirrors both sides, bonnet latches, seams for
#    four doors and the tailgate, tall tail lamps on the rear corners.
#  * Wheels: chunky off-road tyres with tread blocks on bronze six-spoke rims.
extends "res://scripts/car_model_proc.gd"

# where the side windows split along the car (B pillar, C pillar)
func _pillars() -> Vector2:
	var c: Array = spec["cabin"]
	var z_roof0 := float(c[1][0])
	var z_roof1 := float(c[c.size() - 2][0])
	return Vector2(lerpf(z_roof0, z_roof1, 0.38), lerpf(z_roof0, z_roof1, 0.74))

func _square_cab_key(fn: Vector3, mid: Vector3, zc: float, zr0: float, zr1: float, zm: float, steep: bool) -> String:
	var bl := belt(spec, zc)
	var c: Array = spec["cabin"]
	var h := maxf(maxf(_cabv(zc, 2), bl.y) - bl.y, 0.001)
	var t := (mid.y - bl.y) / h
	var zf := float(c[0][0])
	if absf(fn.x) > 0.55:
		# side: front door / rear door / quarter glass between black pillars
		var pz := _pillars()
		# the front edge of the glass follows the windscreen's slope, just behind
		# a slim body-colour pillar
		var g0 := lerpf(zf, float(c[1][0]), t) + 0.07
		var g1 := zr1 - 0.08            # in front of the back corner
		if zc < g0 - 0.035:
			return "paint"
		if zc > g1 + 0.03:
			return "trim"
		var near_pillar := absf(zc - pz.x) < 0.045 or absf(zc - pz.y) < 0.045
		if near_pillar or zc < g0 or zc > g1:
			return "trim"
		if t > 0.07 and t < 0.9:
			return "glass"
		return "trim"
	if steep:
		var xf := absf(mid.x) / maxf(bl.x, 0.01)
		if zc < zm:
			# windscreen in a body-colour frame
			return "glass" if xf < 0.86 else "paint"
		# tailgate window, black surround
		return "glass" if xf < 0.74 else "trim"
	# the roof: a black hardtop
	return "trim"

func _build_extra(mb, e: String) -> void:
	if e != "boxius_details":
		super(mb, e)
		return
	var ze := _z_ends()
	var c: Array = spec["cabin"]
	var rs := section(spec, ze.y)
	var a_belt := asin(BELT_S)
	# square black door mirrors on both front doors
	var mz := float(c[0][0]) + 0.34
	var bl := belt(spec, mz)
	for side in [1.0, -1.0]:
		var base := Vector3((bl.x - 0.01) * side, bl.y + 0.04, mz)
		var mp := Vector3((bl.x + 0.15) * side, bl.y + 0.14, mz + 0.02)
		mb.beam("trim", base, mp, Vector3.UP, 0.035, 0.03, 0.03, 0.025)
		mb.box("trim", Transform3D(Basis(), mp + Vector3(0.03 * side, 0.03, 0)), Vector3(0.1, 0.16, 0.07))
		mb.box("chrome", Transform3D(Basis(), mp + Vector3(0.03 * side, 0.03, 0.036)), Vector3(0.085, 0.14, 0.004))
	# bonnet latches: black rubber clips on each side near the front
	var lz := ze.x + 0.35
	for side in [1.0, -1.0]:
		var lp := _surface(lz, 0.85, 0.01)
		mb.box("trim", Transform3D(Basis(), Vector3(lp.x * side, lp.y, lz)), Vector3(0.03, 0.09, 0.05))
	# seams: the rear doors' cut lines (the generic seams draw the front door)
	# and a tailgate line around the back
	var pz := _pillars()
	for zd in [pz.x + 0.02, pz.y + 0.04]:
		var line := []
		for j in 13:
			line.append(_surface(zd, lerpf(-0.5, a_belt - 0.02, j / 12.0)))
		_seam_line(mb, line)
	# door handles on the rear doors too
	var hp := _surface(pz.y - 0.12, a_belt - 0.2, 0.008)
	mb.box("chrome", Transform3D(Basis(), hp), Vector3(0.02, 0.025, 0.12))
	mb.box("chrome", Transform3D(Basis(), Vector3(-hp.x, hp.y, hp.z)), Vector3(0.02, 0.025, 0.12))
	var tz := ze.y + 0.006
	for sx in [-1.0, 1.0]:
		mb.box("seam", Transform3D(Basis(), Vector3(float(rs[0]) * 0.82 * sx, lerpf(float(rs[1]), float(rs[2]), 0.55), tz)), Vector3(0.006, 0.5, 0.006))
		# tall tail lamps on the rear corners
		var tx: float = float(rs[0]) * 0.9 * sx
		mb.box("chrome", Transform3D(Basis(), Vector3(tx, lerpf(float(rs[1]), float(rs[2]), 0.55), tz + 0.004)), Vector3(0.11, 0.3, 0.02))
		mb.box("taillight", Transform3D(Basis(), Vector3(tx, lerpf(float(rs[1]), float(rs[2]), 0.6), tz + 0.012)), Vector3(0.09, 0.17, 0.02))
		mb.box("amber", Transform3D(Basis(), Vector3(tx, lerpf(float(rs[1]), float(rs[2]), 0.43), tz + 0.012)), Vector3(0.09, 0.05, 0.02))
		mb.box("headlight", Transform3D(Basis(), Vector3(tx, lerpf(float(rs[1]), float(rs[2]), 0.36), tz + 0.012)), Vector3(0.09, 0.04, 0.02))
	# tailgate hinges on the left
	for hy in [0.55, 0.85]:
		mb.box("trim", Transform3D(Basis(), Vector3(-float(rs[0]) * 0.8, hy, tz + 0.01)), Vector3(0.08, 0.05, 0.02))

# off-road wheels: a chunky tyre with tread blocks round the outside and on the
# shoulders, on a bronze six-spoke rim (same size and nodes as the 350Z's)
func _build_wheel_meshes() -> Array:
	var meshes := super()
	var tire := MB.new()
	tire.lathe("rubber", Transform3D(), [Vector2(0.225, -0.12), Vector2(0.27, -0.13), Vector2(0.31, -0.125), Vector2(0.322, -0.11),
		Vector2(0.322, 0.11), Vector2(0.31, 0.125), Vector2(0.27, 0.13), Vector2(0.225, 0.12)], 48, Color.WHITE, 1.0)
	for i in 28:
		var ang := TAU * i / 28.0
		var off := 0.045 if i % 2 == 0 else -0.045
		var tb := Basis(Vector3.UP, -ang)
		# tread blocks, staggered left and right
		tire.box("rubber", Transform3D(tb, Vector3(cos(ang) * 0.326, off, sin(ang) * 0.326)), Vector3(0.016, 0.11, 0.05))
		# shoulder lugs on both sidewalls
		for sy in [-1.0, 1.0]:
			tire.box("rubber", Transform3D(tb, Vector3(cos(ang) * 0.3, 0.128 * sy, sin(ang) * 0.3)), Vector3(0.04, 0.012, 0.04))
	var rim := MB.new()
	rim.lathe("rim", Transform3D(), [Vector2(0.228, 0.11), Vector2(0.222, 0.118), Vector2(0.21, 0.11), Vector2(0.205, 0.06),
		Vector2(0.2, -0.02), Vector2(0.206, -0.1), Vector2(0.22, -0.108)], 48)
	rim.lathe("rim_dark", Transform3D(), [Vector2(0.198, 0.06), Vector2(0.194, -0.1)], 48)
	for i in 6:
		var ang := TAU * i / 6.0
		var d := Vector3(cos(ang), 0, sin(ang))
		rim.beam("rim", d * 0.07 + Vector3(0, 0.06, 0), d * 0.2 + Vector3(0, 0.085, 0), Vector3(0, 1, 0), 0.05, 0.065, 0.03, 0.025)
		var la := ang + TAU / 12.0
		rim.cylinder("chrome", Transform3D(Basis(), Vector3(cos(la) * 0.055, 0.08, sin(la) * 0.055)), 0.01, 0.009, 0.02, 6)
	rim.cylinder("rim", Transform3D(Basis(), Vector3(0, 0.07, 0)), 0.075, 0.07, 0.03, 24)
	rim.cylinder("rim_dark", Transform3D(Basis(), Vector3(0, 0.088, 0)), 0.035, 0.035, 0.01, 16)
	rim.cylinder("disc", Transform3D(Basis(), Vector3(0, -0.035, 0)), 0.165, 0.165, 0.026, 40)
	return [tire.build(mats), rim.build(mats), meshes[2]]
