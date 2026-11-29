# Side view of a Poly Cache car for the cache cards and the Inventory: the
# body outline from car_model_proc.gd, filled with a colour, plus the wheels.
extends Control

const CarModelProc = preload("res://scripts/car_model_proc.gd")

var proc_id := "kestrel"
var color := Color(0.85, 0.87, 0.9)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var prof: Dictionary = CarModelProc.side_profile(proc_id)
	var top: Array = prof["top"]
	var bottom: Array = prof["bottom"]
	# fit 4.8 m x 2.0 m into the control, nose to the left
	var k := minf(size.x / 4.8, size.y / 2.0)
	var ox := size.x * 0.5
	var oy := size.y * 0.5 + 1.0 * k
	var f := func(p: Vector2) -> Vector2:
		return Vector2(ox + p.x * k, oy - p.y * k)
	var poly := PackedVector2Array()
	for p in top:
		poly.append(f.call(p))
	for i in range(bottom.size() - 1, -1, -1):
		poly.append(f.call(bottom[i]))
	draw_colored_polygon(poly, color)
	var outline := poly.duplicate()
	outline.append(poly[0])
	draw_polyline(outline, color.darkened(0.5), 1.5, true)
	for za in CarModelProc.AXLES_Z:
		var c: Vector2 = f.call(Vector2(float(za), CarModelProc.AXLE_Y))
		draw_circle(c, 0.33 * k, Color(0.08, 0.08, 0.09))
		draw_circle(c, 0.2 * k, Color(0.6, 0.62, 0.65))
