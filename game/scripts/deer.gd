# Endless Road deer: every so often a deer walks out of the trees and across
# the road ahead of you. Some stop in the middle of the road for a moment.
# Hit one and it's thrown forward and up into the air (harder the faster you
# were going); the car loses a little speed and takes damage like a light
# crash (car.gd hit_animal).
extends Node3D

const MB = preload("res://scripts/mb.gd")
const MAX_DEER := 3
const WALK_MIN := 1.3          # m/s
const WALK_MAX := 2.2
const AHEAD_MIN := 140.0       # metres ahead of the car a deer steps out
const AHEAD_MAX := 320.0
const GAP_MIN := 7.0           # seconds between deer
const GAP_MAX := 16.0
const HIT_LEN := 2.15          # car half-length / half-width (+ the deer's own size)
const HIT_W := 0.95
const DEER_R := 0.55
const GRAVITY := 9.81
const CENTER := Vector3(0.0, 1.05, -0.08)   # middle of the body, from the hooves
const LIE_H := 0.27                        # body centre height when it lies on its side

var car
var track
var deer: Array = []           # one Dictionary per deer
var rng := RandomNumberGenerator.new()
var next_spawn := 4.0
var mesh_body: ArrayMesh
var mesh_leg: ArrayMesh
var hits := 0                  # deer hit this run (dev tests read it)

func setup(p_car, p_track) -> void:
	car = p_car
	track = p_track
	rng.randomize()
	_build_meshes()

# ---------------------------------------------------------------- the deer's look
func _build_meshes() -> void:
	var fur := Color(0.52, 0.34, 0.2)
	var pale := Color(0.86, 0.78, 0.66)
	var dark := Color(0.12, 0.09, 0.07)
	var antler := Color(0.78, 0.7, 0.55)
	var mb := MB.new()
	# deer-local: -z = forward (head), y up, the hooves at y = 0
	mb.ellipsoid("f", Transform3D(Basis(), Vector3(0, 1.0, 0)), Vector3(0.24, 0.27, 0.62), 14, 9, fur)
	mb.ellipsoid("f", Transform3D(Basis(), Vector3(0, 0.9, 0.02)), Vector3(0.18, 0.12, 0.45), 10, 6, pale)   # belly
	mb.beam("f", Vector3(0, 1.1, -0.45), Vector3(0, 1.55, -0.72), Vector3(0, 0, 1), 0.16, 0.1, 0.22, 0.15, fur)   # neck
	mb.ellipsoid("f", Transform3D(Basis(), Vector3(0, 1.62, -0.82)), Vector3(0.1, 0.11, 0.2), 10, 7, fur)        # head
	mb.ellipsoid("f", Transform3D(Basis(), Vector3(0, 1.57, -0.99)), Vector3(0.05, 0.05, 0.05), 6, 4, dark)      # nose
	for s in [-1.0, 1.0]:
		mb.ellipsoid("f", Transform3D(Basis(), Vector3(0.09 * s, 1.74, -0.74)), Vector3(0.03, 0.08, 0.05), 6, 4, fur)   # ears
		mb.ellipsoid("f", Transform3D(Basis(), Vector3(0.08 * s, 1.66, -0.88)), Vector3(0.02, 0.02, 0.02), 4, 3, dark)  # eyes
		var b := Vector3(0.05 * s, 1.72, -0.8)
		var t := b + Vector3(0.14 * s, 0.3, 0.05)
		mb.beam("f", b, t, Vector3(0, 0, 1), 0.025, 0.015, 0.025, 0.015, antler)
		mb.beam("f", b + (t - b) * 0.5, b + (t - b) * 0.5 + Vector3(0.02 * s, 0.12, -0.1), Vector3(0, 0, 1), 0.018, 0.01, 0.018, 0.01, antler)
		mb.beam("f", t, t + Vector3(0.06 * s, 0.1, 0.08), Vector3(0, 0, 1), 0.015, 0.008, 0.015, 0.008, antler)
	mb.ellipsoid("f", Transform3D(Basis(), Vector3(0, 1.1, 0.62)), Vector3(0.06, 0.1, 0.05), 6, 4, pale)   # tail
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.95
	mesh_body = mb.build({"f": m})
	# one leg, hip at the origin, hoof at y = -0.82
	var lb := MB.new()
	lb.beam("f", Vector3(0, 0.05, 0), Vector3(0, -0.45, 0.02), Vector3(0, 0, 1), 0.09, 0.05, 0.12, 0.06, fur)
	lb.beam("f", Vector3(0, -0.45, 0.02), Vector3(0, -0.78, 0), Vector3(0, 0, 1), 0.04, 0.035, 0.04, 0.035, fur)
	lb.box("f", Transform3D(Basis(), Vector3(0, -0.8, -0.01)), Vector3(0.05, 0.05, 0.07), dark)
	mesh_leg = lb.build({"f": m})

func _make_deer() -> Dictionary:
	# the node sits at the middle of the body (so a hit deer tumbles about its
	# own centre); the meshes hang off it with the hooves CENTER below
	var root := Node3D.new()
	add_child(root)
	var inner := Node3D.new()
	inner.position = -CENTER
	root.add_child(inner)
	var body := MeshInstance3D.new()
	body.mesh = mesh_body
	inner.add_child(body)
	var legs := []
	for p in [Vector3(-0.13, 0.85, -0.42), Vector3(0.13, 0.85, -0.42), Vector3(-0.13, 0.85, 0.42), Vector3(0.13, 0.85, 0.42)]:
		var l := MeshInstance3D.new()
		l.mesh = mesh_leg
		l.position = p
		inner.add_child(l)
		legs.append(l)
	return {"node": root, "legs": legs}

# ---------------------------------------------------------------- spawning
func _spawn() -> void:
	var ahead := rng.randf_range(AHEAD_MIN, AHEAD_MAX)
	var i: int = car.track_idx + int(ahead / track.STEP)
	if i < 0 or i >= track.pts.size() - 2:
		return
	var p: Vector3 = track.pts[i]
	var tan: Vector3 = track.tans[i]
	var right := Vector3(-tan.z, 0.0, tan.x).normalized()
	var side := -1.0 if rng.randf() < 0.5 else 1.0
	spawn_at(p + right * side * (track.HALF_W + 7.0), -right * side)   # walks across the road

func spawn_at(start: Vector3, dir: Vector3) -> Dictionary:
	var d := _make_deer()
	d["pos"] = Vector3(start.x, track.ground_h(start.x, start.z), start.z)
	d["dir"] = dir
	d["speed"] = rng.randf_range(WALK_MIN, WALK_MAX)
	d["cross"] = 2.0 * (track.HALF_W + 7.0)    # how far it walks before it's gone
	d["walked"] = 0.0
	d["stop_at"] = (track.HALF_W + 7.0) + rng.randf_range(-2.0, 2.0) if rng.randf() < 0.45 else -1.0   # freezes on the road
	d["stop_t"] = rng.randf_range(1.0, 2.5)
	d["phase"] = rng.randf() * TAU
	d["state"] = "walk"
	d["vel"] = Vector3.ZERO
	d["spin"] = Vector3.ZERO
	d["age"] = 0.0
	_place(d)
	deer.append(d)
	return d

func _place(d: Dictionary) -> void:
	var n: Node3D = d["node"]
	var f: Vector3 = d["dir"]
	var b := Basis.looking_at(f, Vector3.UP)
	n.global_transform = Transform3D(b, (d["pos"] as Vector3) + b * CENTER)   # pos = where the hooves stand

# ---------------------------------------------------------------- update
func _physics_process(delta: float) -> void:
	if car == null:
		return
	next_spawn -= delta
	if next_spawn <= 0.0:
		next_spawn = rng.randf_range(GAP_MIN, GAP_MAX)
		if deer.size() < MAX_DEER and car.speed > 5.0:
			_spawn()
	var fwd := Vector3(-sin(car.yaw), 0.0, -cos(car.yaw))
	for d in deer.duplicate():
		d["age"] += delta
		match d["state"]:
			"walk":
				_walk(d, delta)
				_check_hit(d, fwd)
			"fly":
				_fly(d, delta)
			"down":
				d["down_t"] -= delta
				if d["down_t"] <= 0.0:
					_remove(d)
		if not deer.has(d):
			continue
		# gone: walked off, or long since passed
		var to_car: Vector3 = d["pos"] - car.global_position
		if d["state"] != "fly" and (to_car.length() > 450.0 or (to_car.dot(fwd) < -60.0 and d["state"] == "walk")):
			_remove(d)

func _walk(d: Dictionary, delta: float) -> void:
	var moving := true
	var stop_at: float = d["stop_at"]
	if stop_at >= 0.0 and d["walked"] >= stop_at and d["stop_t"] > 0.0:
		d["stop_t"] -= delta   # deer in the headlights
		moving = false
	if moving:
		var step: float = d["speed"] * delta
		var p: Vector3 = d["pos"] + (d["dir"] as Vector3) * step
		p.y = track.ground_h(p.x, p.z)
		d["pos"] = p
		d["walked"] += step
		d["phase"] += step * 4.2
	_place(d)
	var sw := sin(float(d["phase"])) * 0.45 if moving else 0.0
	var legs: Array = d["legs"]
	for k in 4:
		var s := 1.0 if k == 0 or k == 3 else -1.0   # diagonal pairs move together
		(legs[k] as Node3D).rotation.x = sw * s
	if d["walked"] > d["cross"]:
		_remove(d)

func _check_hit(d: Dictionary, fwd: Vector3) -> void:
	var rel: Vector3 = d["pos"] - car.global_position
	if absf(rel.y) > 1.6:
		return
	var right := Vector3(-fwd.z, 0.0, fwd.x)
	var along := rel.dot(fwd)
	var side := rel.dot(right)
	if absf(along) > HIT_LEN + DEER_R or absf(side) > HIT_W + DEER_R:
		return
	var v: Vector3 = car.rb_v if car.rigid else car.vel
	var vn := v.length()
	if vn < 1.5:
		return   # a nudge at walking pace: it just steps aside
	var vdir := v / vn
	hits += 1
	# thrown forward and up, faster the faster you hit it
	var lateral := right * signf(side) * rng.randf_range(0.0, 0.25) * vn
	d["vel"] = vdir * vn * rng.randf_range(1.2, 1.45) + Vector3.UP * (3.0 + vn * rng.randf_range(0.4, 0.55)) + lateral
	d["spin"] = Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized() * (2.0 + vn * 0.35)
	d["state"] = "fly"
	d["bounces"] = 0
	d["pos"] = (d["node"] as Node3D).global_position + Vector3.UP * 0.3   # from now on pos = the body centre
	for l in d["legs"]:
		(l as Node3D).rotation.x = 0.6
	car.hit_animal(car.global_position + vdir * 1.9 + Vector3.UP * 0.6, vdir, vn)

func _fly(d: Dictionary, delta: float) -> void:
	var v: Vector3 = d["vel"]
	v.y -= GRAVITY * delta
	v *= 1.0 - 0.05 * delta   # a little air drag
	var p: Vector3 = d["pos"] + v * delta
	var n: Node3D = d["node"]
	var w: Vector3 = d["spin"]
	if w.length() > 0.001:
		n.global_basis = Basis(w.normalized(), w.length() * delta) * n.global_basis.orthonormalized()
	var gh: float = track.ground_h(p.x, p.z)
	if p.y < gh + LIE_H and v.y < 0.0:
		p.y = gh + LIE_H
		d["bounces"] += 1
		if d["bounces"] >= 3 or v.length() < 3.0:
			# lies on its side where it landed
			d["state"] = "down"
			d["down_t"] = 25.0
			var f: Vector3 = Vector3(v.x, 0, v.z).normalized() if Vector2(v.x, v.z).length() > 0.1 else Vector3.FORWARD
			n.global_transform = Transform3D(Basis.looking_at(f, Vector3.UP) * Basis(Vector3.FORWARD, PI * 0.5), Vector3(p.x, gh + LIE_H, p.z))
			d["pos"] = n.global_position
			return
		v = Vector3(v.x * 0.45, -v.y * 0.3, v.z * 0.45)
		d["spin"] = w * 0.5
	d["vel"] = v
	d["pos"] = p
	n.global_position = p

func _remove(d: Dictionary) -> void:
	(d["node"] as Node3D).queue_free()
	deer.erase(d)
