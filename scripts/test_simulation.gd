extends SceneTree

func _init() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var world := IsoWorld.new()
	root.add_child(world)
	await process_frame
	world.auto_wave_enabled = false

	var initial_gold := world.gold
	assert(world.buildings.size() >= 7, "Expected starter buildings")
	assert(world.carriers.size() >= 5, "Expected starter carriers")
	assert(world.soldiers.size() >= 2, "Expected starter soldiers")

	# Simula 50 segundos de economia e transporte físico (500 passos de 0.1s)
	var saw_in_transit := false
	for i in range(500):
		world.step_world(0.1)
		if world.get_in_transit_count() > 0:
			saw_in_transit = true

	print("Sim 50s -> bread_sold_total=", world.bread_sold_total, " gold=", world.gold, " (initial=", initial_gold, ") saw_in_transit=", saw_in_transit)
	assert(saw_in_transit, "Expected carriers to physically transport goods in transit")
	assert(world.bread_sold_total > 0, "Expected bread to be physically produced, transported, and sold at Market")
	assert(world.gold > initial_gold, "Expected gold to increase from Market bread sales")

	# Testa onda de combate
	world.spawn_raider_wave(2)
	assert(world.enemies.size() == 2, "Expected 2 spawned raiders")
	for i in range(100):
		world.step_world(0.1)

	print("Combat 10s -> soldiers=", world.soldiers.size(), " enemies=", world.enemies.size(), " defeated=", world.enemies_defeated)
	print("ALL_TESTS_PASSED")
	quit(0)
