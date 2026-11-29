# A Graded race: 3 laps against the clock (and your ghost).
#
#  * The car waits on the line until you press Space (pad A, VR A), then a
#    3-2-1 countdown, then GO starts the clock.
#  * Each lap shows its time and how far ahead / behind your ghost (your best
#    race on this map) you are at that point.
#  * After the 3rd lap the race is over: the screen blurs, the results show,
#    then it goes back to the main menu (hud.gd / main.gd do that part).
#  * The whole race gets one grade (car.gd grade_for) and the best grade and
#    best time per map are kept in the profile.
extends Node

const Profile = preload("res://scripts/profile.gd")
const LAPS := 3
const COUNTDOWN := 3.0

enum State { WAITING, COUNTDOWN, RACING, FINISHED }

signal countdown_tick(n: int)      # 3, 2, 1, then 0 = GO
signal lap_split(lap: int, lap_time: float, race_time: float, gap: float, has_gap: bool)
signal finished(stats: Dictionary)

var car
var ghost                 # ghost.gd or null
var map_idx := 0
var track_len := 0.0
var record := true        # false in dev tests: nothing goes into the profile
var state := State.WAITING
var count_left := 0.0
var lap_times: Array = []
var score_start := 0
var combo_start := 0
var points := 0
var top_speed := 0.0
var total := 0.0
var since_finish := 0.0
var _last_tick := 4

func setup(p_car, p_ghost, p_map: int, p_len: float) -> void:
	car = p_car
	ghost = p_ghost
	map_idx = p_map
	track_len = p_len
	car.lap_completed.connect(_on_lap)
	car.points_earned.connect(func(_s, _m, pts):
		if state == State.RACING or state == State.FINISHED:
			points += pts)
	reset()

# back on the line, waiting for Space (also Backspace during a race)
func reset() -> void:
	state = State.WAITING
	car.frozen = true
	car.clock_on = true
	lap_times.clear()
	points = 0
	top_speed = 0.0
	total = 0.0
	since_finish = 0.0
	_last_tick = 4
	if ghost:
		ghost.race_reset()

func begin_countdown() -> void:
	if state != State.WAITING:
		return
	state = State.COUNTDOWN
	count_left = COUNTDOWN
	_last_tick = 3
	countdown_tick.emit(3)

func _go() -> void:
	state = State.RACING
	car.frozen = false
	car.clock_on = true
	car.lap_time = 0.0
	car.laps = 0
	car.passed_half = false
	car.lap_score_start = car.total_score
	car.rewind_clear()
	score_start = car.total_score
	combo_start = car.best_combo
	countdown_tick.emit(0)

func waiting() -> bool:
	return state == State.WAITING or state == State.COUNTDOWN

# race clock: 0 on the line, the running total while racing, and it keeps
# counting after the finish so the ghost can drive its own last metres
func clock() -> float:
	match state:
		State.RACING:
			var s := 0.0
			for t in lap_times:
				s += t
			return s + car.lap_time
		State.FINISHED:
			return total + since_finish
	return 0.0

func lap_number() -> int:
	return mini(lap_times.size() + 1, LAPS)

func _process(delta: float) -> void:
	match state:
		State.COUNTDOWN:
			count_left -= delta
			var n := ceili(count_left)
			if n < _last_tick and n > 0:
				_last_tick = n
				countdown_tick.emit(n)
			if count_left <= 0.0:
				_go()
		State.RACING:
			top_speed = maxf(top_speed, car.speed)
		State.FINISHED:
			since_finish += delta

func _on_lap(t: float, _best: float) -> void:
	if state != State.RACING:
		return
	lap_times.append(t)
	var rt := 0.0
	for x in lap_times:
		rt += x
	var n := lap_times.size()
	var gap := 0.0
	var has_gap := false
	if ghost and ghost.splits.size() >= n:
		gap = rt - float(ghost.splits[n - 1])
		has_gap = true
	if ghost:
		ghost.lap_done(rt)
	lap_split.emit(n, t, rt, gap, has_gap)
	if n >= LAPS:
		total = rt
		state = State.FINISHED
		car.clock_on = false
		_finish.call_deferred()   # after the car pays out the last lap

func _finish() -> void:
	var score: int = car.total_score - score_start
	var grade: String = car.grade_for(total, track_len * LAPS, score)
	var old_best := Profile.best_time(map_idx)
	var old_grade := Profile.best_grade(map_idx)
	var ghost_time: float = ghost.best_time if ghost else 0.0
	var new_best := old_best <= 0.0 or total < old_best
	if record:
		Profile.record_grade(map_idx, grade)
		Profile.record_time(map_idx, total)
	if ghost:
		ghost.race_finished(total)
	var best_lap := 0.0
	for t in lap_times:
		if best_lap == 0.0 or t < best_lap:
			best_lap = t
	finished.emit({
		"total": total, "laps": lap_times.duplicate(), "best_lap": best_lap,
		"score": score, "combo": maxi(car.best_combo, combo_start), "points": points,
		"top_kmh": top_speed * 3.6, "grade": grade, "old_grade": old_grade,
		"old_best": old_best, "new_best": new_best, "ghost_time": ghost_time,
	})
