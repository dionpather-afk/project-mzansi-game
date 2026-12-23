extends SceneTree

## Saves the generated surface textures so the game starts faster.
## If a pattern in durban_materials.gd changes, delete resources/surfaces and run:
## godot --headless --path . --script res://tools/bake_surfaces.gd


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://resources/surfaces")
	change_scene_to_file("res://scenes/core/main.tscn")
	_bake()


func _bake() -> void:
	for i in 5:
		await process_frame
	var materials: Script = load("res://scripts/world/durban/durban_materials.gd")
	var seen := {}
	for key: Variant in materials._textures:
		var texture: Variant = materials._textures[key]
		if not texture is NoiseTexture2D:
			continue
		assert(not seen.has(key[3]), "Two patterns share a seed")
		seen[key[3]] = true
		while texture.get_image() == null:
			await process_frame
		var image: Image = texture.get_image()
		image.clear_mipmaps()
		image.convert(Image.FORMAT_RGB8)
		image.generate_mipmaps()
		var saved := PortableCompressedTexture2D.new()
		saved.keep_compressed_buffer = true
		saved.create_from_image(image, PortableCompressedTexture2D.COMPRESSION_MODE_LOSSY, false, 0.85)
		print(key, " ", error_string(ResourceSaver.save(saved, materials.surface_path(key[3]))))
	quit()
