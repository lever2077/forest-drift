# Pique: a late-70s wedge coupe, hand-shaped on top of car_model_proc.gd's
# body generator (an original design in that style - no maker's badges).
#
#  * Body: a low sloping nose rising to a high, cut-off tail, flat sides with a
#    sharp shoulder crease that climbs with the wedge, sills tucked under.
#  * Pop-up headlamps: closed, they're flush panels in the bonnet; turn the
#    lights on (H) and they flip up to show twin lamps (and fold away again).
#  * Cabin: squared-off glass in black frames, black A and B pillars, a small
#    rear quarter window and a wide body-colour rear pillar.
#  * Details: black wraparound bumpers, a slim grille slot, wraparound
#    indicators, a full-width tail-lamp band, black rubbing strips, wedge door
#    mirrors, side ducts ahead of the rear wheels, flat "dial" wheels.
extends "res://scripts/car_model_proc.gd"

# ---------------------------------------------------------------- body shape
# the shoulder crease height along the car: climbs with the wedge
func crease_y(z: float) -> float:
	var ze := _z_ends()
	return lerpf(0.55, 0.76, clampf((z - ze.x) / (ze.y - ze.x), 0.0, 1.0))

func _body_point(z: float, a: float) -> Vector3:
	var p := super(z, a)
	var s := sin(a)
	var ze := _z_ends()
	var ends := sstep(ze.x, ze.x + 0.1, z) * sstep(ze.y, ze.y - 0.08, z)
	if s > -0.4 and s < BELT_S + 0.05:
		# the crease: a crisp ridge standing out from the flank, the side
		# leaning in a little above it
		var yc := crease_y(z)
		p.x += signf(p.x) * 0.014 * gauss((p.y - yc) / 0.016, 1.0) * ends
		if p.y > yc:
			p.x -= signf(p.x) * 0.025 * clampf((p.y - yc) / 0.18, 0.0, 1.0) * ends
	# sills tuck under
	p.x *= 1.0 - 0.05 * clampf((0.38 - p.y) / 0.1, 0.0, 1.0)
	return p

# the top of the body at (x, z)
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
# black-framed glass: door glass back to a black B pillar, a small quarter
# window, then a wide body-colour rear pillar; the rear window between sails
func _square_cab_key(fn: Vector3, mid: Vector3, zc: float, zr0: float, zr1: float, zm: float, steep: bool) -> String:
	var bl := belt(spec, zc)
	var c: Array = spec["cabin"]
	var h := maxf(maxf(_cabv(zc, 2), bl.y) - bl.y, 0.001)
	var t := (mid.y - bl.y) / h
	if absf(fn.x) > 0.55:
		var zf := float(c[0][0])
		var g0 := lerpf(zf, zr0, t) + 0.1        # glass starts behind a black A pillar
		var zb := zm + 0.1                        # B pillar
		var g1 := zr1 + 0.06 - 0.12 * t           # quarter glass ends, the rear pillar starts
		if zc > g1 + 0.03 or t < 0.06 or t > 0.92:
			return "paint"
		# (black A pillar right up to the windscreen)
		if zc < g0 or zc > g1 or absf(zc - zb) < 0.04 or t < 0.1 or t > 0.87:
			return "trim"
		return "glass"
	if steep:
		# how far out across the cabin's own width at this height
		var w := lerpf(bl.x, minf(_cabv(zc, 1), bl.x) * 0.85, clampf(t, 0.0, 1.0))
		var xf := absf(mid.x) / maxf(w, 0.01)
		var wlim := 0.86 if zc < zm else 0.6
		# (on sloping glass every face is the top of its section, so only how far
		# out it is decides glass, frame or pillar)
		if xf < wlim:
			return "glass"
		# (beside the windscreen the frame runs on into the black A pillar)
		if xf < wlim + 0.08 or zc < zm:
			return "trim"
	return "paint"

# ---------------------------------------------------------------- lights
# all the lamps are part of the details below; only the number plates here
func _build_lights(mb) -> void:
	var ze := _z_ends()
	var rs := section(spec, ze.y)
	mb.box("plate", Transform3D(Basis(), Vector3(0, 0.375, ze.x - 0.135)), Vector3(0.42, 0.1, 0.02))
	mb.box("plate", Transform3D(Basis(), Vector3(0, lerpf(float(rs[1]), float(rs[2]), 0.3), ze.y + 0.014)), Vector3(0.42, 0.11, 0.02))

func _build_extra(mb, e: String) -> void:
	if e != "pique_details":
		super(mb, e)
		return
	var ze := _z_ends()
	var c: Array = spec["cabin"]
	var fs := section(spec, ze.x)
	var rs := section(spec, ze.y)
	_build_popups(mb)
	# ---- front: slim grille slot, wraparound indicators, black bumper
	var fz := ze.x - 0.006
	var gy := lerpf(float(fs[1]), float(fs[2]), 0.62)
	mb.box("trim", Transform3D(Basis(), Vector3(0, gy, fz)), Vector3(float(fs[0]) * 1.2, 0.05, 0.02))
	for j in 2:
		mb.box("rim_dark", Transform3D(Basis(), Vector3(0, gy - 0.01 + j * 0.02, fz - 0.011)), Vector3(float(fs[0]) * 1.16, 0.005, 0.004))
	for sx in [-1.0, 1.0]:
		# indicator lens wrapping round the corner
		var ix: float = float(fs[0]) * 0.86 * sx
		mb.box("amber", Transform3D(Basis(), Vector3(ix, gy, fz + 0.01)), Vector3(0.16, 0.05, 0.02))
		mb.box("amber", Transform3D(Basis(Vector3.UP, 0.9 * sx), Vector3(ix + 0.075 * sx, gy, fz + 0.06)), Vector3(0.11, 0.05, 0.02))
	# bumper: a black blade across the nose, wrapping back round the corners,
	# a lower intake in it and a chin under that
	var by := 0.38
	mb.box("trim", Transform3D(Basis(), Vector3(0, by, ze.x - 0.07)), Vector3(float(fs[0]) * 2.1, 0.13, 0.12))
	for sx in [-1.0, 1.0]:
		var cx: float = (float(fs[0]) * 1.05 - 0.02) * sx
		mb.box("trim", Transform3D(Basis(Vector3.UP, 0.5 * sx), Vector3(cx, by, ze.x + 0.02)), Vector3(0.07, 0.13, 0.26))
		mb.box("seam", Transform3D(Basis(), Vector3(float(fs[0]) * 0.75 * sx, by + 0.02, ze.x - 0.132)), Vector3(0.18, 0.012, 0.004))
	mb.box("rim_dark", Transform3D(Basis(), Vector3(0, by - 0.03, ze.x - 0.132)), Vector3(0.62, 0.035, 0.006))
	mb.box("trim", Transform3D(Basis(), Vector3(0, 0.29, ze.x - 0.02)), Vector3(float(fs[0]) * 1.7, 0.03, 0.14))
	# ---- rear: full-width black tail-lamp band, black bumper
	var tz := ze.y + 0.008
	var ty := lerpf(float(rs[1]), float(rs[2]), 0.66)
	var tw := float(rs[0]) * 1.86
	mb.box("trim", Transform3D(Basis(), Vector3(0, ty, tz)), Vector3(tw, 0.14, 0.02))
	for sx in [-1.0, 1.0]:
		var lx: float = (tw * 0.5 - 0.2) * sx
		mb.box("taillight", Transform3D(Basis(), Vector3(lx, ty + 0.01, tz + 0.008)), Vector3(0.36, 0.09, 0.012))
		mb.box("amber", Transform3D(Basis(), Vector3(lx + 0.135 * sx, ty - 0.045, tz + 0.008)), Vector3(0.09, 0.025, 0.012))
		mb.box("headlight", Transform3D(Basis(), Vector3(lx - 0.135 * sx, ty - 0.045, tz + 0.008)), Vector3(0.09, 0.025, 0.012))
		# thin ribs across the lens
		for j in 3:
			mb.box("trim", Transform3D(Basis(), Vector3(lx, ty - 0.02 + j * 0.025, tz + 0.015)), Vector3(0.36, 0.004, 0.004))
		# the band wraps round the corner
		mb.box("taillight", Transform3D(Basis(Vector3.UP, -0.9 * sx), Vector3((tw * 0.5 + 0.02) * sx, ty + 0.01, ze.y - 0.04)), Vector3(0.1, 0.09, 0.012))
	mb.box("taillight", Transform3D(Basis(), Vector3(0, ty + 0.01, tz + 0.006)), Vector3(tw - 0.9, 0.035, 0.008))   # reflector strip between
	var rb := float(rs[1]) + 0.07
	mb.box("trim", Transform3D(Basis(), Vector3(0, rb, ze.y + 0.06)), Vector3(float(rs[0]) * 2.08, 0.13, 0.12))
	for sx in [-1.0, 1.0]:
		mb.box("trim", Transform3D(Basis(Vector3.UP, -0.35 * sx), Vector3((float(rs[0]) + 0.02) * sx, rb, ze.y - 0.02)), Vector3(0.06, 0.13, 0.2))
	# ---- sides: black rubbing strip between the wheels, wrapping onto the bumpers
	var zs0 := float(AXLES_Z[0]) + WHEEL_ARCH + 0.05
	var zs1 := float(AXLES_Z[1]) - WHEEL_ARCH - 0.05
	var sy := 0.47
	for side in [1.0, -1.0]:
		var n := 12
		for j in n:
			var za := lerpf(zs0, zs1, float(j) / n)
			var zb := lerpf(zs0, zs1, float(j + 1) / n)
			var a := Vector3((_side_x(za, sy) + 0.008) * side, sy, za)
			var b := Vector3((_side_x(zb, sy) + 0.008) * side, sy, zb)
			mb.beam("trim", a, b, Vector3(side, 0, 0), 0.05, 0.05, 0.02, 0.02)
		# side duct ahead of each rear wheel, below the crease
		var dz := float(AXLES_Z[1]) - WHEEL_ARCH - 0.2
		var dy := 0.62
		var dx := _side_x(dz, dy)
		mb.box("trim", Transform3D(Basis(Vector3.UP, 0.05 * side), Vector3(dx * side, dy, dz)), Vector3(0.012, 0.09, 0.22))
		for j in 3:
			mb.box("rim_dark", Transform3D(Basis(), Vector3((dx + 0.004) * side, dy - 0.028 + j * 0.028, dz)), Vector3(0.006, 0.005, 0.2))
	# ---- wedge door mirrors on both doors, black
	var mz := float(c[0][0]) + 0.34
	var bl := belt(spec, mz)
	for side in [1.0, -1.0]:
		var base := Vector3((bl.x - 0.01) * side, bl.y + 0.02, mz)
		var mp := Vector3((bl.x + 0.12) * side, bl.y + 0.1, mz + 0.03)
		mb.beam("trim", base, mp, Vector3.UP, 0.04, 0.025, 0.025, 0.02)
		mb.beam("trim", mp + Vector3(0, 0, -0.07), mp + Vector3(0, 0, 0.03), Vector3.UP, 0.04, 0.13, 0.04, 0.085)
		mb.box("chrome", Transform3D(Basis(), mp + Vector3(0, 0, 0.032)), Vector3(0.115, 0.075, 0.004))

# ---------------------------------------------------------------- pop-up lamps
# each lamp is a shallow pod hinged at its back edge: closed, its top is a panel
# flush with the bonnet; open, it stands up with the lamps on its underside
# facing forward
const POD_L := 0.2       # pod length (front to back) = how tall it stands open
const POD_W := 0.38
const POD_H := 0.07
const POD_OPEN := 1.42   # radians the pod turns to stand up

var pods := []           # [{"hinge": Node3D, "tilt": float}]
var pop := 0.0           # 0 = closed .. 1 = up

func _build_popups(mb) -> void:
	var ze := _z_ends()
	var zh := ze.x + 0.42          # hinge (back edge of the panel)
	for sx in [-1.0, 1.0]:
		var x: float = 0.56 * sx
		var yh := _top_y(x, zh)
		var yf := _top_y(x, zh - POD_L)
		var tilt := atan2(yf - yh, POD_L)
		var hinge := Node3D.new()
		hinge.name = "PopUp"
		hinge.position = Vector3(x, yh + 0.002, zh)
		hinge.rotation.x = tilt
		body.add_child(hinge)
		var pm := MB.new()
		# the panel (paint), a dark body under it, the lamps on its underside
		pm.box("paint", Transform3D(Basis(), Vector3(0, -0.006, -POD_L * 0.5)), Vector3(POD_W, 0.012, POD_L))
		pm.box("trim", Transform3D(Basis(), Vector3(0, -POD_H * 0.5 - 0.006, -POD_L * 0.5)), Vector3(POD_W - 0.01, POD_H, POD_L - 0.01))
		pm.box("trim", Transform3D(Basis(), Vector3(0, -POD_H - 0.008, -POD_L * 0.5)), Vector3(POD_W - 0.01, 0.006, POD_L - 0.01))
		for lx in [-0.085, 0.085]:
			pm.cylinder("chrome", Transform3D(Basis(), Vector3(lx, -POD_H - 0.012, -POD_L * 0.5)), 0.078, 0.078, 0.006, 28)
			pm.cylinder("headlight", Transform3D(Basis(), Vector3(lx, -POD_H - 0.016, -POD_L * 0.5)), 0.07, 0.07, 0.006, 28)
			pm.cylinder("projector", Transform3D(Basis(), Vector3(lx, -POD_H - 0.02, -POD_L * 0.5)), 0.035, 0.035, 0.006, 20)
		var mi := MeshInstance3D.new()
		mi.mesh = pm.build(mats)
		hinge.add_child(mi)
		pods.append({"hinge": hinge, "tilt": tilt})
		# the panel's outline in the bonnet
		var o := []
		for p in [Vector2(-0.5, 0.0), Vector2(0.5, 0.0), Vector2(0.5, 1.0), Vector2(-0.5, 1.0), Vector2(-0.5, 0.0)]:
			var px: float = x + p.x * (POD_W + 0.01)
			var pz: float = zh + 0.005 - p.y * (POD_L + 0.01)
			o.append(Vector3(px, _top_y(px, pz) + 0.003, pz))
		for j in o.size() - 1:
			mb.beam("seam", o[j], o[j + 1], Vector3.UP, 0.006, 0.006, 0.004, 0.004)

func build() -> void:
	super()
	# the headlight beams come from the pop-up lamps
	for i in mini(head_lights.size(), pods.size()):
		var hinge: Node3D = pods[i]["hinge"]
		var hl: SpotLight3D = head_lights[i]
		hl.position = Vector3(absf(hinge.position.x) * signf(hl.position.x), hinge.position.y + 0.1, hinge.position.z - 0.15)
	_place_pods()

func _place_pods() -> void:
	var k := sstep(0.0, 1.0, pop)
	for p in pods:
		(p["hinge"] as Node3D).rotation.x = float(p["tilt"]) + POD_OPEN * k

func update_visuals(steer: float, wheel_spin_f: float, wheel_spin_r: float, roll: float, pitch: float, dt: float, wheel_offsets: Array = []) -> void:
	super(steer, wheel_spin_f, wheel_spin_r, roll, pitch, dt, wheel_offsets)
	var target := 1.0 if lights_on else 0.0
	if pop != target:
		pop = move_toward(pop, target, dt * 2.2)   # about half a second up or down
		_place_pods()

# ---------------------------------------------------------------- wheels
# flat "dial" wheels: a flat face with a ring of round holes, a slim polished
# lip, a small centre cap and four lug nuts
func _build_wheel_meshes() -> Array:
	var meshes := super()
	var rim := MB.new()
	rim.lathe("chrome", Transform3D(), [Vector2(0.232, 0.11), Vector2(0.226, 0.118), Vector2(0.214, 0.112), Vector2(0.21, 0.08),
		Vector2(0.204, -0.02), Vector2(0.21, -0.1), Vector2(0.224, -0.108)], 48)
	rim.lathe("rim_dark", Transform3D(), [Vector2(0.202, 0.07), Vector2(0.198, -0.1)], 48)
	# the face: slightly dished, flat across
	rim.cylinder("rim", Transform3D(Basis(), Vector3(0, 0.088, 0)), 0.206, 0.206, 0.012, 48)
	for i in 8:
		var ang := TAU * i / 8.0
		rim.cylinder("rim_dark", Transform3D(Basis(), Vector3(cos(ang) * 0.14, 0.096, sin(ang) * 0.14)), 0.034, 0.034, 0.006, 16)
	for i in 4:
		var la := TAU * i / 4.0 + PI / 4
		rim.cylinder("chrome", Transform3D(Basis(), Vector3(cos(la) * 0.042, 0.106, sin(la) * 0.042)), 0.009, 0.008, 0.014, 6)
	rim.cylinder("rim_dark", Transform3D(Basis(), Vector3(0, 0.103, 0)), 0.024, 0.024, 0.008, 16)
	rim.cylinder("disc", Transform3D(Basis(), Vector3(0, -0.035, 0)), 0.165, 0.165, 0.026, 40)
	return [meshes[0], rim.build(mats), meshes[2]]
