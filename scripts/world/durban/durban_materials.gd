class_name DurbanMaterials
extends RefCounted

## Shared, cached surface materials for the Greater Durban prototype.
## Every texture is generated in-engine from noise (no third-party image files),
## so there is no download, cost or licence dependency. Textures are mapped in
## world space (triplanar), so boxes of any size keep a consistent surface scale.

static var _cache: Dictionary = {}
# Textures shared between colours, so each pattern is generated only once.
static var _textures: Dictionary = {}
static var _water_shader: Shader


static func asphalt() -> Material:
	return _cached("asphalt", func() -> Material:
		var m := _surface(
			_gradient([Color(0.075, 0.08, 0.085), Color(0.13, 0.135, 0.14), Color(0.19, 0.19, 0.185)]),
			0.9, 0.55, 0.35, 11
		)
		m.roughness = 0.88
		return m
	)


static func pavement() -> Material:
	return _cached("pavement", func() -> Material:
		var m := _surface(
			_gradient([Color(0.46, 0.45, 0.42), Color(0.56, 0.55, 0.51), Color(0.62, 0.61, 0.57)]),
			0.35, 0.35, 0.5, 23
		)
		m.roughness = 0.85
		return m
	)


static func concrete(tint: Color = Color(1, 1, 1)) -> Material:
	return _cached("concrete_%s" % tint.to_html(false), func() -> Material:
		var m := _surface(
			_gradient([Color(0.70, 0.69, 0.66), Color(0.82, 0.81, 0.78), Color(0.88, 0.87, 0.84)]),
			0.12, 0.25, 0.3, 37
		)
		m.albedo_color = tint
		m.roughness = 0.9
		return m
	)


static func plaster(tint: Color) -> Material:
	# Painted plaster/render: near-white weathered base multiplied by the wall colour.
	return _cached("plaster_%s" % tint.to_html(false), func() -> Material:
		var m := _surface(
			_gradient([Color(0.78, 0.76, 0.72), Color(0.92, 0.91, 0.88), Color(0.97, 0.96, 0.94)]),
			0.18, 0.2, 0.4, 53
		)
		m.albedo_color = tint
		m.roughness = 0.93
		return m
	)


static func grass() -> Material:
	return _cached("grass", func() -> Material:
		var m := _surface(
			_gradient([Color(0.25, 0.34, 0.15), Color(0.29, 0.38, 0.17), Color(0.33, 0.40, 0.20), Color(0.37, 0.40, 0.23)]),
			0.25, 0.4, 0.12, 71
		)
		m.roughness = 1.0
		return m
	)


static func sand() -> Material:
	return _cached("sand", func() -> Material:
		var m := _surface(
			_gradient([Color(0.66, 0.58, 0.42), Color(0.74, 0.66, 0.49), Color(0.79, 0.71, 0.55)]),
			0.5, 0.3, 0.2, 89
		)
		m.roughness = 1.0
		return m
	)


static func roof_metal(tint: Color) -> Material:
	# Corrugated iron: metallic sheen with rust/dirt variation.
	return _cached("roof_%s" % tint.to_html(false), func() -> Material:
		var m := _surface(
			_gradient([Color(0.62, 0.58, 0.54), Color(0.86, 0.86, 0.84), Color(0.94, 0.94, 0.93)]),
			0.2, 0.5, 0.5, 97
		)
		m.albedo_color = tint
		m.metallic = 0.55
		m.roughness = 0.5
		return m
	)


static func facade(tint: Color, style: int) -> Material:
	# Building skin with real window grids. One texture tile = 2 bays x 2 floors
	# (8 m wide x 6.4 m high), so floors line up across every building.
	# style 0 = punched windows (flats/hotels), 1 = ribbon glazing (offices),
	# 2 = narrow vertical windows (older civic/office blocks).
	return _cached("facade_%s_%d" % [tint.to_html(false), style], func() -> Material:
		var m := StandardMaterial3D.new()
		var pair: Array = _facade_textures(style)
		m.albedo_texture = pair[0]
		m.albedo_color = tint
		m.roughness_texture = pair[1]
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.roughness = 1.0
		m.metallic = 0.15
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3(0.125, 0.15625, 0.125)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		return m
	)


static func _facade_textures(style: int) -> Array:
	if _textures.has(style):
		return _textures[style]
	var size := 512
	var albedo := Image.create_empty(size, size, false, Image.FORMAT_RGB8)
	var rough := Image.create_empty(size, size, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + style * 31
	albedo.fill(Color(0.93, 0.92, 0.89))
	rough.fill(Color(0.92, 0.92, 0.92))
	# Weathering speckle on the wall.
	for i in range(5000):
		var px := rng.randi_range(0, size - 1)
		var py := rng.randi_range(0, size - 1)
		var shade := rng.randf_range(0.80, 0.95)
		albedo.set_pixel(px, py, Color(shade, shade * 0.99, shade * 0.96))
	var bay := size / 2
	var floor_px := size / 2
	for bx in range(2):
		for fy in range(2):
			var ox := bx * bay
			var oy := fy * floor_px
			var rects: Array[Rect2i] = []
			match style:
				0:
					rects.append(Rect2i(ox + 40, oy + 60, bay - 80, floor_px - 120))
				1:
					rects.append(Rect2i(ox, oy + 70, bay, floor_px - 110))
				_:
					for k in range(3):
						rects.append(Rect2i(ox + 22 + k * 78, oy + 50, 52, floor_px - 95))
			for rect in rects:
				var blinds := rng.randf() < 0.35
				var base := Color(0.10, 0.15, 0.19) if not blinds else Color(0.55, 0.53, 0.47)
				albedo.fill_rect(rect.grow(5), Color(0.30, 0.31, 0.31))
				albedo.fill_rect(rect, base)
				# Sky reflection gradient on the upper part of the glass.
				for row in range(rect.size.y / 2):
					var t := 1.0 - float(row) / float(rect.size.y / 2)
					var c := base.lerp(Color(0.42, 0.55, 0.66), 0.35 * t if not blinds else 0.0)
					albedo.fill_rect(Rect2i(rect.position.x, rect.position.y + row, rect.size.x, 1), c)
				rough.fill_rect(rect, Color(0.08, 0.08, 0.08) if not blinds else Color(0.7, 0.7, 0.7))
				if style == 1:
					for mullion in range(1, 4):
						var mx := rect.position.x + mullion * rect.size.x / 4
						albedo.fill_rect(Rect2i(mx - 3, rect.position.y, 6, rect.size.y), Color(0.28, 0.29, 0.29))
			# Floor slab line between storeys.
			albedo.fill_rect(Rect2i(ox, oy + floor_px - 10, bay, 10), Color(0.80, 0.79, 0.76))
	albedo.generate_mipmaps()
	rough.generate_mipmaps()
	_textures[style] = [ImageTexture.create_from_image(albedo), ImageTexture.create_from_image(rough)]
	return _textures[style]


static func glass() -> Material:
	return _cached("glass", func() -> Material:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.10, 0.17, 0.21)
		m.metallic = 0.6
		m.roughness = 0.12
		return m
	)


static func paint(colour: Color, roughness: float = 0.6, metallic: float = 0.0) -> Material:
	return _cached("paint_%s_%.2f_%.2f" % [colour.to_html(true), roughness, metallic], func() -> Material:
		var m := StandardMaterial3D.new()
		m.albedo_color = colour
		m.roughness = roughness
		m.metallic = metallic
		if colour.a < 0.999:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		return m
	)


static func foliage(colour: Color) -> Material:
	return _cached("foliage_%s" % colour.to_html(false), func() -> Material:
		var m := _surface(
			_gradient([Color(0.7, 0.75, 0.65), Color(0.95, 1.0, 0.9)]),
			0.8, 0.6, 1.5, 101
		)
		m.albedo_color = colour
		m.roughness = 0.95
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		return m
	)


static func ocean() -> Material:
	return _cached("ocean", func() -> Material:
		if _water_shader == null:
			_water_shader = Shader.new()
			_water_shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 deep_colour : source_color = vec3(0.04, 0.22, 0.30);
uniform vec3 shallow_colour : source_color = vec3(0.10, 0.42, 0.46);
uniform sampler2D wave_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float coast_x = 215.0;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 uv = world_pos.xz * 0.035;
	vec3 n1 = texture(wave_normal, uv + vec2(TIME * 0.012, TIME * 0.007)).rgb;
	vec3 n2 = texture(wave_normal, uv * 1.9 - vec2(TIME * 0.009, -TIME * 0.011)).rgb;
	NORMAL_MAP = normalize(mix(n1, n2, 0.5));
	NORMAL_MAP_DEPTH = 0.9;
	float shore = clamp((world_pos.x - coast_x) / 140.0, 0.0, 1.0);
	ALBEDO = mix(shallow_colour, deep_colour, shore);
	ROUGHNESS = 0.06;
	METALLIC = 0.1;
	SPECULAR = 0.6;
}
"""
		var m := ShaderMaterial.new()
		m.shader = _water_shader
		m.set_shader_parameter("wave_normal", _noise_texture(0.9, 0.6, true, 131, null))
		return m
	)


static func surf() -> Material:
	return _cached("surf", func() -> Material:
		var m := _surface(
			_gradient([Color(0.78, 0.84, 0.84), Color(0.97, 0.98, 0.97)]),
			1.2, 0.5, 0.6, 151
		)
		m.roughness = 0.3
		return m
	)


# --- internals ---------------------------------------------------------------

static func _cached(key: String, builder: Callable) -> Material:
	if not _cache.has(key):
		_cache[key] = builder.call()
	return _cache[key]


static func _surface(ramp: Gradient, frequency: float, bump: float, world_scale: float, seed_value: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _noise_texture(frequency, 0.0, false, seed_value, ramp)
	m.normal_enabled = true
	m.normal_texture = _noise_texture(frequency * 2.5, bump, true, seed_value + 1, null)
	m.normal_scale = 0.6
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * world_scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


static func surface_path(seed_value: int) -> String:
	return "res://resources/surfaces/surface_%d.res" % seed_value


static func _noise_texture(frequency: float, bump: float, as_normal: bool, seed_value: int, ramp: Gradient) -> Texture2D:
	var key := [frequency, bump, as_normal, seed_value]
	if _textures.has(key):
		return _textures[key]
	# Ready-made copies load quickly. Without one, the texture is generated here.
	var saved := surface_path(seed_value)
	if ResourceLoader.exists(saved):
		_textures[key] = load(saved)
		return _textures[key]
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = frequency * 0.05
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 5
	var texture := NoiseTexture2D.new()
	texture.width = 512
	texture.height = 512
	texture.seamless = true
	texture.noise = noise
	texture.generate_mipmaps = true
	if as_normal:
		texture.as_normal_map = true
		texture.bump_strength = maxf(bump * 10.0, 1.0)
	if ramp != null:
		texture.color_ramp = ramp
	_textures[key] = texture
	return texture


static func _gradient(colours: Array) -> Gradient:
	var gradient := Gradient.new()
	var offsets := PackedFloat32Array()
	var packed := PackedColorArray()
	for index in range(colours.size()):
		offsets.append(float(index) / float(colours.size() - 1))
		packed.append(colours[index])
	gradient.offsets = offsets
	gradient.colors = packed
	return gradient
