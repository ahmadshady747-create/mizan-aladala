extends Control
## CourtEmblem — شعار الميزان والمطرقة مرسوم بالأشكال الهندسية (خشب داكن وذهبي)

func _ready() -> void:
	custom_minimum_size = Vector2(220, 96)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var cx: float = size.x * 0.5
	var cy: float = size.y * 0.52
	var gold := Color(0.90, 0.72, 0.30)
	var gold_dim := Color(0.68, 0.50, 0.18)
	var wood := Color(0.45, 0.25, 0.14)

	# قاعدة الميزان والعمود
	draw_rect(Rect2(cx - 34, cy + 32, 68, 7), gold)
	draw_rect(Rect2(cx - 4, cy - 30, 8, 62), gold)
	draw_circle(Vector2(cx, cy - 32), 6.0, gold)

	# عارضة الميزان
	draw_line(Vector2(cx - 64, cy - 22), Vector2(cx + 64, cy - 22), gold, 4.0)

	# كفتا الميزان (يسار ويمين)
	for sx in [-1.0, 1.0]:
		var px: float = cx + sx * 56.0
		draw_line(Vector2(px, cy - 22), Vector2(px - 14, cy + 8), gold_dim, 2.0)
		draw_line(Vector2(px, cy - 22), Vector2(px + 14, cy + 8), gold_dim, 2.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(px - 20, cy + 8), Vector2(px + 20, cy + 8),
			Vector2(px + 14, cy + 16), Vector2(px - 14, cy + 16)
		]), gold)

	# مطرقة القاضي متقاطعة في الأسفل
	draw_line(Vector2(cx - 26, cy + 26), Vector2(cx + 22, cy - 8), wood, 6.0)
	draw_rect(Rect2(cx + 12, cy - 18, 22, 12), gold)
	draw_rect(Rect2(cx + 15, cy - 15, 16, 6), wood)
