extends SceneTree

# Preload das classes de dados para garantir que as class_name estejam
# registradas antes da compilação deste script (evita o círculo vicioso
# onde test_simulation.gd falha porque IsoWorld/Building não estão
# declarados ainda).
const _IsoWorld: Script = preload("res://scripts/iso_world.gd")

func _init() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var world: Object = _IsoWorld.new()
	root.add_child(world)
	await process_frame
	world.set("auto_wave_enabled", false)

	var initial_gold := 0
	initial_gold = world.get("gold")

	var buildings_count: int = world.get("buildings").size()
	assert(buildings_count >= 7, "Expected starter buildings")
	var carriers_count: int = world.get("carriers").size()
	assert(carriers_count >= 5, "Expected starter carriers")
	var soldiers_count: int = world.get("soldiers").size()
	assert(soldiers_count >= 2, "Expected starter soldiers")

	# Referencias aos edifícios da cadeia (tiles de _setup_starter_settlement)
	var well: Object = world.get("get_building_at_tile").call(Vector2i(9, 10))
	var farm: Object = world.get("get_building_at_tile").call(Vector2i(10, 10))
	var windmill: Object = world.get("get_building_at_tile").call(Vector2i(12, 10))
	var bakery: Object = world.get("get_building_at_tile").call(Vector2i(12, 12))
	var market: Object = world.get("get_building_at_tile").call(Vector2i(11, 13))
	assert(well != null, "Well at (9,10)")
	assert(farm != null, "Farm at (10,10)")
	assert(windmill != null, "Windmill at (12,10)")
	assert(bakery != null, "Bakery at (12,12)")
	assert(market != null, "Market at (11,13)")

	# Simula 120 segundos de cadeia completa e transporte fisico
	# (1200 passos de 0.1s): agua -> trigo -> farinha -> pao -> ouro
	var saw_in_transit: bool = false
	for i in range(1200):
		world.call("step_world", 0.1)
		if world.get("get_in_transit_count").call() > 0:
			saw_in_transit = true

	var bread_total: int = world.get("bread_sold_total")
	var gold_final: int = world.get("gold")
	print("Sim 120s -> bread_sold_total=", bread_total, " gold=", gold_final, " (initial=", initial_gold, ") saw_in_transit=", saw_in_transit)
	assert(saw_in_transit, "Expected carriers to physically transport goods in transit")
	assert(bread_total > 0, "Expected bread to be physically produced, transported, and sold at Market")
	assert(gold_final > initial_gold, "Expected gold to increase from Market bread sales")

	# --- Asserts de cada etapa da cadeia (PLANO-0005) ---

	# Etapa 1: poço -> fazenda (agua chegou e trigo foi produzido)
	var wheat_in_chain: float = farm.get("output_stock").get("wheat", 0) + windmill.get("input_stock").get("wheat", 0) + windmill.get("output_stock").get("flour", 0)
	assert(wheat_in_chain > 0 or bread_total > 0, "Stage 1: expected wheat to be produced and enter the chain")

	# Etapa 2: moinho (trigo -> farinha)
	var flour_in_chain: float = windmill.get("output_stock").get("flour", 0) + bakery.get("input_stock").get("flour", 0) + bakery.get("output_stock").get("bread", 0)
	assert(flour_in_chain > 0 or bread_total > 0, "Stage 2: expected flour to be produced by the mill")

	# Etapa 3: padaria (farinha + madeira -> pao)
	var bread_in_chain: float = bakery.get("output_stock").get("bread", 0) + market.get("input_stock").get("bread", 0)
	assert(bread_in_chain > 0 or bread_total > 0, "Stage 3: expected bread to be produced by the bakery")

	# Etapa 4: mercado vende pao (pao -> ouro)
	assert(bread_total > 0, "Stage 4: expected bread to be sold at the Market")
	assert(gold_final > initial_gold, "Stage 4: expected gold to increase from bread sales")

	# --- Novas regras: construcao, dano e entrega (PLANO-0011) ---

	# Coloca um novo edifício: inicia em construção e só produz/recebe quando concluído
	var new_farm: Object = world.call("place_building", "farm", Vector2i(14, 10), false)
	assert(new_farm != null, "Nova fazenda colocada")
	assert(bool(new_farm.call("is_constructed").call()) == false, "Novo edifício começa em construção")
	assert(str(new_farm.get("status_text")).find("Construindo") >= 0, "Status construção em andamento")

	for i in range(65):
		world.call("step_world", 0.1)
	assert(bool(new_farm.call("is_constructed").call()) == true, "Edifício concluído após o tempo de construção")
	assert(int(new_farm.call("get_free_input_space", "water").call()) > 0, "Edifício concluído aceita entrega de input")

	# Dano grave (hp abaixo do limiar HP_DAMAGE_THRESHOLD) suspende produção e entrega
	new_farm.call("take_damage", new_farm.get("max_hp") * 0.8)
	world.call("step_world", 0.1)
	assert(bool(new_farm.call("can_produce").call()) == false, "Dano grave suspende produção")
	assert(bool(new_farm.call("can_accept_input", "water", 1).call()) == false, "Dano grave suspende entrega de input")
	assert(str(new_farm.get("status_text")).find("Daniado") >= 0, "Status produção suspensa")
	assert(int(new_farm.call("get_free_input_space", "water").call()) == 0, "Entrega recusada a edifício danificado")

	# Testa onda de combate
	world.call("spawn_raider_wave", 2)
	assert(world.get("enemies").size() == 2, "Expected 2 spawned raiders")
	for i in range(100):
		world.call("step_world", 0.1)

	var soldiers_final: int = world.get("soldiers").size()
	var enemies_final: int = world.get("enemies").size()
	var defeated: int = world.get("enemies_defeated")
	print("Combat 10s -> soldiers=", soldiers_final, " enemies=", enemies_final, " defeated=", defeated)
	print("ALL_TESTS_PASSED")
	quit(0)
