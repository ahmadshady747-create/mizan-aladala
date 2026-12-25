extends RefCounted
## MaterialLib — مكتبة خامات إجرائية واقعية مبنية بالكود فقط (خشب، قماش، جلد، بشرة، نحاس)
## حتمية بالكامل (صفر عشوائية) ومناسبة للأداء على الهواتف عبر gl_compatibility.

static var _wood_tex: ImageTexture = null
static var _fabric_tex: ImageTexture = null
static var _skin_tex: ImageTexture = null
static var _leather_tex: ImageTexture = null


static func _ensure_wood_tex() -> ImageTexture:
	if _wood_tex != null:
		return _wood_tex
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var fx: float = float(x) / 128.0
			var fy: float = float(y) / 128.0
			var ring: float = sin((fx * 18.0 + sin(fy * 6.28318) * 0.45) * 3.14159)
			var fine: float = sin(fx * 90.0 + fy * 12.0) * 0.15
			var v: float = clampf(0.78 + ring * 0.14 + fine * 0.08, 0.55, 1.0)
			img.set_pixel(x, y, Color(v, v * 0.94, v * 0.88, 1.0))
	_wood_tex = ImageTexture.create_from_image(img)
	return _wood_tex


static func _ensure_fabric_tex() -> ImageTexture:
	if _fabric_tex != null:
		return _fabric_tex
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var weave: float = 1.0 if ((x + y) % 2 == 0) else 0.92
			var stripe: float = 0.97 + 0.03 * sin(float(x) * 0.785)
			var v: float = clampf(weave * stripe, 0.85, 1.0)
			img.set_pixel(x, y, Color(v, v, v, 1.0))
	_fabric_tex = ImageTexture.create_from_image(img)
	return _fabric_tex


static func _ensure_skin_tex() -> ImageTexture:
	if _skin_tex != null:
		return _skin_tex
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var fx: float = float(x) / 64.0
			var fy: float = float(y) / 64.0
			var micro: float = sin(fx * 37.0) * cos(fy * 41.0) * 0.025
			var warm: float = clampf(0.97 + micro, 0.92, 1.0)
			img.set_pixel(x, y, Color(warm, warm * 0.985, warm * 0.97, 1.0))
	_skin_tex = ImageTexture.create_from_image(img)
	return _skin_tex


static func _ensure_leather_tex() -> ImageTexture:
	if _leather_tex != null:
		return _leather_tex
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var cell: float = sin(float(x) * 0.9) * sin(float(y) * 0.9)
			var v: float = clampf(0.90 + cell * 0.09, 0.78, 1.0)
			img.set_pixel(x, y, Color(v, v * 0.97, v * 0.95, 1.0))
	_leather_tex = ImageTexture.create_from_image(img)
	return _leather_tex


static func wood(color: Color, rough: float = 0.38, uv_scale: float = 2.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.albedo_texture = _ensure_wood_tex()
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	m.roughness = rough
	m.metallic = 0.04
	return m


static func fabric(color: Color, rough: float = 0.88, uv_scale: float = 6.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.albedo_texture = _ensure_fabric_tex()
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	m.roughness = rough
	m.metallic = 0.0
	return m


static func silk(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.36
	m.metallic = 0.12
	return m


static func skin(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.albedo_texture = _ensure_skin_tex()
	m.roughness = 0.58
	m.metallic = 0.0
	return m


static func hair(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.52
	m.metallic = 0.08
	return m


static func leather(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.albedo_texture = _ensure_leather_tex()
	m.uv1_scale = Vector3(4.0, 4.0, 4.0)
	m.roughness = 0.44
	m.metallic = 0.05
	return m


static func brass(color: Color = Color(0.88, 0.70, 0.26)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.24
	m.metallic = 0.86
	return m
