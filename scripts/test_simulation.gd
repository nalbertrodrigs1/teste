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

	# Referencias aos edifícios da cadeia (tiles de _setup_starter_settlement)
	var well: Building = world.get_building_at_tile(Vector2i(9, 10)) as Building
	var farm: Building = world.get_building_at_tile(Vector2i(10, 10)) as Building
	var windmill: Building = world.get_building_at_tile(Vector2i(12, 10)) as Building
	var bakery: Building = world.get_building_at_tile(Vector2i(12, 12)) as Building
	var market: Building = world.get_building_at_tile(Vector2i(11, 13)) as Building
	assert(well != null, "Well at (9,10)")
	assert(farm != null, "Farm at (10,10)")
	assert(windmill != null, "Windmill at (12,10)")
	assert(bakery != null, "Bakery at (12,12)")
	assert(market != null, "Market at (11,13)")

	# Simula 120 segundos de cadeia completa e transporte fisico
	# (1200 passos de 0.1s): agua -> trigo -> farinha -> pao -> ouro
	var saw_in_transit := false
	for i in range(1200):
		world.step_world(0.1)
		if world.get_in_transit_count() > 0:
			saw_in_transit = true

	print("Sim 120s -> bread_sold_total=", world.bread_sold_total, " gold=", world.gold, " (initial=", initial_gold, ") saw_in_transit=", saw_in_transit)
	assert(saw_in_transit, "Expected carriers to physically transport goods in transit")
	assert(world.bread_sold_total > 0, "Expected bread to be physically produced, transported, and sold at Market")
	assert(world.gold > initial_gold, "Expected gold to increase from Market bread sales")

	# --- Asserts de cada etapa da cadeia (PLANO-0005) ---

	# Etapa 1: poço -> fazenda (agua chegou e trigo foi produzido)
	var wheat_in_chain := int(farm.output_stock.get("wheat", 0)) + int(windmill.input_stock.get("wheat", 0)) + int(windmill.output_stock.get("flour", 0))
	assert(wheat_in_chain > 0 or world.bread_sold_total > 0, "Stage 1: expected wheat to be produced and enter the chain")

	# Etapa 2: moinho (trigo -> farinha)
	var flour_in_chain := int(windmill.output_stock.get("flour", 0)) + int(bakery.input_stock.get("flour", 0)) + int(bakery.output_stock.get("bread", 0))
	assert(flour_in_chain > 0 or world.bread_sold_total > 0, "Stage 2: expected flour to be produced by the mill")

	# Etapa 3: padaria (farinha + madeira -> pao)
	var bread_in_chain := int(bakery.output_stock.get("bread", 0)) + int(market.input_stock.get("bread", 0))
	assert(bread_in_chain > 0 or world.bread_sold_total > 0, "Stage 3: expected bread to be produced by the bakery")

	# Etapa 4: mercado vende pao (pao -> ouro)
	assert(world.bread_sold_total > 0, "Stage 4: expected bread to be sold at the Market")
	assert(world.gold > initial_gold, "Stage 4: expected gold to increase from bread sales")

	# Testa onda de combate
	world.spawn_raider_wave(2)
	assert(world.enemies.size() == 2, "Expected 2 spawned raiders")
	for i in range(100):
		world.step_world(0.1)

	print("Combat 10s -> soldiers=", world.soldiers.size(), " enemies=", world.enemies.size(), " defeated=", world.enemies_defeated)
	print("ALL_TESTS_PASSED")
	quit(0)
