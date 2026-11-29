# The gear lever and the handbrake in the centre console, as moving parts.
#
# On the desktop they follow the car: the handbrake lever rises while the
# handbrake is held, and the gear lever kicks forward or back on each shift.
#
# In VR you can grab them (squeeze grip with your hand on them):
#  * Gear lever: a sequential shifter. Pull it back to shift up, push it
#    forward to shift down; it springs back to the middle after each shift.
#  * Handbrake: pull the handle up. How far it's up is how hard the handbrake
#    pulls. Let go of grip and it drops back down.
# Both give a click on the controller (haptics) when they engage.
extends Node3D

const MB = preload("res://scripts/mb.gd")

var car
var buzz: Callable            # buzz.call(controller, amplitude 0..1, seconds)

var shift_pivot: Node3D
var shift_len := 0.14         # base of the lever -> middle of the knob
var hb_pivot: Node3D
var hb_len := 0.24            # pivot -> middle of the handle
const HB_REST := 0.18         # handbrake lever angle when it's down (rad above flat)
const HB_RANGE := 0.55        # how much further it lifts when fully pulled

const SHIFT_GATE := 0.22      # lever angle (rad) that makes a shift
const SHIFT_MAX := 0.32       # how far the lever can be pushed
const SHIFT_FREE := 0.08      # back within this of the middle before the next shift

var hb_pull := 0.0            # 0..1, from a VR hand on the handle (car reads it via main)
var _kick := 0.0              # desktop shift animation (-1 forward .. +1 back), decays
var _last_gear := 1
var _shift_ang := 0.0         # current gear-lever angle (rad, + = back)

# VR holds: controller -> {"what": "shift"/"hb", ...}
var holds := {}

# base / pivot positions are body-local (the model's body node)
func build(model, shift_base: Vector3, p_shift_len: float, hb_at: Vector3, p_hb_len: float) -> void:
	shift_len = p_shift_len
	hb_len = p_hb_len
	var mats: Dictionary = model.mats
	# ---- gear lever: a stick and a round knob, pivoting at the shift boot
	shift_pivot = Node3D.new()
	shift_pivot.name = "GearLever"
	shift_pivot.position = shift_base
	add_child(shift_pivot)
	var mb := MB.new()
	mb.cylinder("interior", Transform3D(Basis(), Vector3(0, shift_len * 0.5, 0)), 0.012, 0.009, shift_len, 10)
	mb.ellipsoid("alu", Transform3D(Basis(), Vector3(0, shift_len, 0)), Vector3(0.028, 0.03, 0.028), 12, 8)
	mb.ellipsoid("leather", Transform3D(Basis(), Vector3(0, 0.01, 0)), Vector3(0.04, 0.03, 0.045), 12, 6)
	var smi := MeshInstance3D.new()
	smi.mesh = mb.build(mats)
	shift_pivot.add_child(smi)
	# ---- handbrake: pivots at the front, the handle points back towards you
	hb_pivot = Node3D.new()
	hb_pivot.name = "Handbrake"
	hb_pivot.position = hb_at
	add_child(hb_pivot)
	var hb := MB.new()
	hb.beam("interior", Vector3.ZERO, Vector3(0, 0, hb_len * 0.55), Vector3.UP, 0.03, 0.028, 0.026, 0.024)
	hb.beam("leather", Vector3(0, 0, hb_len * 0.5), Vector3(0, 0, hb_len + 0.03), Vector3.UP, 0.034, 0.032, 0.03, 0.028)
	hb.cylinder("chrome", Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, hb_len + 0.036)), 0.009, 0.009, 0.012, 10)
	var hmi := MeshInstance3D.new()
	hmi.mesh = hb.build(mats)
	hb_pivot.add_child(hmi)
	_place()

func knob_pos() -> Vector3:
	return shift_pivot.global_transform * Vector3(0, shift_len, 0)

func handle_pos() -> Vector3:
	return hb_pivot.global_transform * Vector3(0, 0, hb_len)

func is_holding(xcon) -> bool:
	return holds.has(xcon)

# The lever angles, every frame
func _process(delta: float) -> void:
	if car == null:
		return
	if car.gear != _last_gear:
		# a shift from the keyboard / pad / auto box: kick the lever (VR shifts set it themselves)
		var held := false
		for h in holds.values():
			held = held or h["what"] == "shift"
		if not held:
			_kick = 1.0 if car.gear > _last_gear else -1.0
		_last_gear = car.gear
	_kick = move_toward(_kick, 0.0, delta * 5.0)
	var held_shift := false
	for h in holds.values():
		held_shift = held_shift or h["what"] == "shift"
	if not held_shift:
		_shift_ang = _kick * SHIFT_GATE
	_place()

func _place() -> void:
	if shift_pivot:
		shift_pivot.rotation.x = _shift_ang
	if hb_pivot and car:
		var pull: float = max(hb_pull, car.in_handbrake)
		hb_pivot.rotation.x = -(HB_REST + HB_RANGE * clampf(pull, 0.0, 1.0))

# VR: one hand, once a frame. Returns true while the hand holds a lever (it is
# then placed on it). `fist` = where the closed fist is (world).
func vr_hand(xcon, hand, grip: float, fresh: bool, free_xf: Transform3D) -> bool:
	var fist: Vector3 = free_xf * (hand.fist_local as Vector3)
	if holds.has(xcon) and grip < 0.35:
		var h: Dictionary = holds[xcon]
		holds.erase(xcon)
		if h["what"] == "hb":
			hb_pull = 0.0
			_buzz(xcon, 0.5, 0.06)   # lever drops back: clunk
		return false
	if not holds.has(xcon) and fresh:
		var taken := []
		for h in holds.values():
			taken.append(h["what"])
		if not "shift" in taken and fist.distance_to(knob_pos()) < 0.09:
			holds[xcon] = {"what": "shift", "latched": false}
			_buzz(xcon, 0.25, 0.03)
		elif not "hb" in taken and fist.distance_to(handle_pos()) < 0.11:
			var a := _hb_angle(fist)
			holds[xcon] = {"what": "hb", "a0": a, "p0": hb_pull, "tick": 0}
			_buzz(xcon, 0.25, 0.03)
	if not holds.has(xcon):
		return false
	var h: Dictionary = holds[xcon]
	var at: Vector3
	if h["what"] == "shift":
		# lever angle from where the fist is, seen from the base of the lever
		var lp: Vector3 = shift_pivot.get_parent().global_transform.affine_inverse() * fist - shift_pivot.position
		var a := clampf(atan2(lp.z, max(lp.y, 0.02)), -SHIFT_MAX, SHIFT_MAX)
		_shift_ang = a
		if not h["latched"] and absf(a) > SHIFT_GATE:
			h["latched"] = true
			var up := a > 0.0     # pulled back: up a gear
			var g0: int = car.gear
			car.shift(up)
			_last_gear = car.gear
			_buzz(xcon, 0.9 if car.gear != g0 else 0.3, 0.07)   # a solid clunk into gear (a light one at the end of the gate)
		elif h["latched"] and absf(a) < SHIFT_FREE:
			h["latched"] = false
			_buzz(xcon, 0.15, 0.02)
		at = knob_pos()
	else:
		var a := _hb_angle(fist)
		hb_pull = clampf(float(h["p0"]) + (a - float(h["a0"])) / HB_RANGE, 0.0, 1.0)
		# ratchet: a tick every few clicks of the lever on the way up
		var tick := int(hb_pull * 7.0)
		if tick > int(h["tick"]):
			_buzz(xcon, 0.35 + hb_pull * 0.4, 0.025)
		h["tick"] = tick
		at = handle_pos()
	# the fist closes round the knob / handle; the hand keeps its own angle
	hand.global_transform = Transform3D(free_xf.basis, at - free_xf.basis * (hand.fist_local as Vector3))
	hand.set_curl(1.0)
	return true

# how far the handle is lifted (rad above flat), for a fist at `p`
func _hb_angle(p: Vector3) -> float:
	var lp: Vector3 = hb_pivot.get_parent().global_transform.affine_inverse() * p - hb_pivot.position
	return atan2(lp.y, max(lp.z, 0.02)) - HB_REST

func release_all() -> void:
	holds.clear()
	hb_pull = 0.0

func _buzz(xcon, amp: float, sec: float) -> void:
	if buzz.is_valid():
		buzz.call(xcon, amp, sec)
