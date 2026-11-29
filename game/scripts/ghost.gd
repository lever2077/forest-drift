# Ghost car (Graded races only): your best 3-lap race on this map, replayed as
# a see-through car alongside you, so you can see where you're faster or
# slower than your best.
#
#  * The whole race is recorded (20 samples a second of race time: position,
#    rotation, steering, speed) plus the time at the end of each lap.
#  * When a race finishes faster than the ghost (or there's no ghost yet), it
#    becomes the new ghost and is saved in user://ghosts/, so it's still there
#    next time. It keeps the car and skin it was driven with.
#  * The ghost leaves the line with you at GO and runs all three laps on the
#    race clock (race.gd). It has no physics: you drive straight through it.
#    It fades out when it's right next to the camera so it doesn't block your
#    view. Its lap times give the "ahead / behind" gap after each lap.
extends Node3D

const CarModel = preload("res://scripts/car_model.gd")
const CarModelExt = preload("res://scripts/car_model_ext.gd")
const CarModelProc = preload("res://scripts/car_model_proc.gd")
const Profile = preload("res://scripts/profile.gd")
const DIR := "user://ghosts/"
const DT := 0.05              # seconds of race time between samples
const STRIDE := 10            # floats per sample: t, pos xyz, quat xyzw, steer, speed
const ALPHA := 0.35
const COLOR := Color(0.55, 0.85, 1.0)
const LAPS := 3               # a ghost is a whole race (race.gd LAPS)
const VERSION := 2            # 2: races start behind the line (older ghosts started past it)

signal new_ghost(time: float)

var car
var race                             # race.gd: its clock drives recording and playback
var car_id := ""                     # which car you're driving (profile.gd CARS key)
var map_idx := 0
var track_len := 0.0
var rec := PackedFloat32Array()     # the race being driven now
var rec_splits: Array = []
var best := PackedFloat32Array()    # the ghost
var best_time := 0.0
var splits: Array = []              # the ghost's race time at the end of each lap
var best_car := ""
var best_skin := ""
var _next_t := 0.0
var _i := 0                          # playback position (sample index)
var model
var mat: StandardMaterial3D
var dir := DIR   # dev tests use their own folder

func setup(p_car, p_race, p_car_id: String, p_map: int, p_track_len: float) -> void:
	car = p_car
	race = p_race
	car_id = p_car_id
	map_idx = p_map
	track_len = p_track_len
	top_level = true
	mat = StandardMaterial3D.new()
	mat.albedo_color = Color(COLOR, ALPHA)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS   # only the outside shows, not the engine through the bonnet
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	if "--racetest" in OS.get_cmdline_user_args():
		dir = "user://ghosts_test/"   # never touch the real ghosts
		if not "--keepghost" in OS.get_cmdline_user_args():
			DirAccess.remove_absolute(_path())
	_load()
	visible = false

func _path() -> String:
	return dir + "map_%d.ghost" % map_idx

func _load() -> void:
	if not FileAccess.file_exists(_path()):
		return
	var f := FileAccess.open(_path(), FileAccess.READ)
	if f == null:
		return
	var d = f.get_var()
	if not d is Dictionary:
		return
	# a ghost from a different road shape (the map changed in an update), or a
	# ghost from before races were 3 laps and started behind the line, is no use
	if absf(float(d.get("len", 0.0)) - track_len) > 1.0 or int(d.get("laps", 1)) != LAPS or int(d.get("v", 1)) != VERSION:
		return
	best = d.get("data", PackedFloat32Array())
	best_time = float(d.get("time", 0.0))
	var sp = d.get("splits", [])
	splits = sp if sp is Array else []
	best_car = String(d.get("car", ""))
	best_skin = String(d.get("skin", ""))
	if best.size() >= STRIDE * 2:
		_build_model()
	else:
		best = PackedFloat32Array()
		splits = []

func _save() -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(_path(), FileAccess.WRITE)
	if f == null:
		return
	f.store_var({"time": best_time, "len": track_len, "laps": LAPS, "v": VERSION, "splits": splits,
		"car": best_car, "skin": best_skin, "data": best})

# the ghost's look: the car it was driven in, all see-through pale blue
func _build_model() -> void:
	if model:
		model.queue_free()
	var def: Dictionary = Profile.CARS.get(best_car, Profile.CARS[Profile.STOCK_CAR])
	model = CarModelProc.create(def)   # 350Z, downloaded body kit, or a Poly Cache car
	add_child(model)
	model.build()
	model.position.z = 0.05   # same offset main gives the real car
	_ghostify(model)

func _ghostify(n: Node) -> void:
	if n is Light3D or n is Label3D or n is GPUParticles3D:
		(n as Node3D).visible = false   # no headlights, dash text or smoke on a ghost
	elif n is GeometryInstance3D:
		(n as GeometryInstance3D).material_override = mat
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_ghostify(c)

# ---------------------------------------------------------------- race hooks (race.gd)
func race_reset() -> void:
	rec = PackedFloat32Array()
	rec_splits = []
	_next_t = 0.0
	_i = 0

func lap_done(race_t: float) -> void:
	rec_splits.append(race_t)

func race_finished(total: float) -> void:
	_sample(total)   # the finishing sample, then keep it if it beats the ghost
	if rec.size() >= STRIDE * 2 and (best.is_empty() or total < best_time):
		var car_changed: bool = best_car != car_id
		best = rec
		best_time = total
		splits = rec_splits.duplicate()
		best_car = car_id
		best_skin = Profile.equipped_skin
		_save()
		if model == null or car_changed:
			_build_model()
		new_ghost.emit(total)
	rec = PackedFloat32Array()
	rec_splits = []

# ---------------------------------------------------------------- recording
func _sample(t: float) -> void:
	var xf: Transform3D = car.global_transform
	var q := xf.basis.orthonormalized().get_rotation_quaternion()
	rec.append_array([t, xf.origin.x, xf.origin.y, xf.origin.z, q.x, q.y, q.z, q.w, car.steer, car.speed])

func _record() -> void:
	if race.state != race.State.RACING:
		return
	var t: float = race.clock()
	if t + 0.0001 < _next_t:
		return
	_next_t = t + DT
	_sample(t)

# ---------------------------------------------------------------- playback
func _process(delta: float) -> void:
	if car == null:
		return
	_record()
	if best.is_empty() or model == null:
		visible = false
		return
	var t: float = race.clock()
	var n := best.size() / STRIDE
	if t > best[(n - 1) * STRIDE]:
		visible = false   # the ghost has finished its race
		return
	# samples are in time order; walk from where we were
	if _i >= n - 1 or best[_i * STRIDE] > t:
		_i = 0
	while _i < n - 2 and best[(_i + 1) * STRIDE] <= t:
		_i += 1
	var a := _i * STRIDE
	var b := a + STRIDE
	var span := best[b] - best[a]
	var k := clampf((t - best[a]) / span, 0.0, 1.0) if span > 0.0 else 0.0
	var pa := Vector3(best[a + 1], best[a + 2], best[a + 3])
	var pb := Vector3(best[b + 1], best[b + 2], best[b + 3])
	var qa := Quaternion(best[a + 4], best[a + 5], best[a + 6], best[a + 7])
	var qb := Quaternion(best[b + 4], best[b + 5], best[b + 6], best[b + 7])
	global_transform = Transform3D(Basis(qa.slerp(qb, k)), pa.lerp(pb, k))
	var steer := lerpf(best[a + 8], best[b + 8], k)
	var spd := lerpf(best[a + 9], best[b + 9], k)
	model.update_visuals(steer, spd / 0.33, spd / 0.33, 0.0, 0.0, delta)
	# fade out right next to the camera (cockpit / VR: you'd be sitting in it)
	var cam := get_viewport().get_camera_3d()
	var alpha := ALPHA
	if cam:
		var d := cam.global_position.distance_to(global_position)
		alpha *= clampf((d - 2.5) / 5.0, 0.0, 1.0)
	mat.albedo_color.a = alpha
	visible = alpha > 0.01
