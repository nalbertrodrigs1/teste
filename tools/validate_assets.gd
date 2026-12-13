extends SceneTree
## Valida que todos os assets de EconomyData.ASSET_PATHS importam no Godot.
## Uso:
## Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tools/validate_assets.gd

const EconomyDataScript := preload("res://scripts/economy_data.gd")


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var failures: Array[String] = []
	var keys: Array = EconomyDataScript.ASSET_PATHS.keys()
	keys.sort()

	for key: Variant in keys:
		var asset_key := String(key)
		var path := String(EconomyDataScript.ASSET_PATHS[key])
		if not ResourceLoader.exists(path):
			failures.append("%s -> %s (nao encontrado)" % [asset_key, path])
			continue

		var res: Resource = ResourceLoader.load(path)
		if not (res is Texture2D):
			failures.append("%s -> %s (nao e Texture2D)" % [asset_key, path])
			continue

		var tex := res as Texture2D
		print("%s: %dx%d" % [asset_key, tex.get_width(), tex.get_height()])

	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		print("ASSETS_FAILED (%d)" % failures.size())
		quit(1)
		return

	print("ALL_ASSETS_OK (%d)" % keys.size())
	quit(0)
