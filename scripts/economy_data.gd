class_name EconomyData
extends Node

enum TerrainType {
	GRASS,
	FERTILE,
	FOREST,
	WATER,
}

const ITEMS: Dictionary = {
	"water": {
		"id": "water",
		"name": "Água",
		"color": Color("38bdf8"),
		"short": "AG",
	},
	"wood": {
		"id": "wood",
		"name": "Madeira",
		"color": Color("92400e"),
		"short": "MD",
	},
	"wheat": {
		"id": "wheat",
		"name": "Trigo",
		"color": Color("eab308"),
		"short": "TR",
	},
	"flour": {
		"id": "flour",
		"name": "Farinha",
		"color": Color("f8fafc"),
		"short": "FR",
	},
	"bread": {
		"id": "bread",
		"name": "Pão",
		"color": Color("f97316"),
		"short": "PO",
	},
}

# Cada edifício possui estoques locais próprios (input_stock e output_stock).
# Nenhum recurso de produção vai para um estoque global.
const BUILDINGS: Dictionary = {
	"well": {
		"id": "well",
		"name": "Poço d'Água",
		"hotkey": "2",
		"cost": 60,
		"max_hp": 140.0,
		"color": Color("0284c7"),
		"accent": Color("7dd3fc"),
		"height": 18.0,
		"footprint": 0.72,
		"inputs": {},
		"outputs": {"water": 2},
		"cycle_time": 3.5,
		"input_cap": 0,
		"output_cap": 10,
		"initial_carriers": 1,
		"is_warehouse": false,
		"is_market": false,
		"is_barracks": false,
		"preferred_terrain": TerrainType.GRASS,
		"summary": "Extrai Água (0 -> 2 Água)",
	},
	"woodcutter": {
		"id": "woodcutter",
		"name": "Lenheiro",
		"hotkey": "3",
		"cost": 80,
		"max_hp": 150.0,
		"color": Color("78350f"),
		"accent": Color("d97706"),
		"height": 22.0,
		"footprint": 0.76,
		"inputs": {},
		"outputs": {"wood": 1},
		"cycle_time": 4.0,
		"input_cap": 0,
		"output_cap": 10,
		"initial_carriers": 1,
		"is_warehouse": false,
		"is_market": false,
		"is_barracks": false,
		"preferred_terrain": TerrainType.FOREST,
		"summary": "Corta Madeira (0 -> 1 Madeira)",
	},
	"farm": {
		"id": "farm",
		"name": "Fazenda de Trigo",
		"hotkey": "4",
		"cost": 100,
		"max_hp": 140.0,
		"color": Color("ca8a04"),
		"accent": Color("fde047"),
		"height": 14.0,
		"footprint": 0.88,
		"inputs": {"water": 1},
		"outputs": {"wheat": 2},
		"cycle_time": 4.5,
		"input_cap": 8,
		"output_cap": 12,
		"initial_carriers": 1,
		"is_warehouse": false,
		"is_market": false,
		"is_barracks": false,
		"preferred_terrain": TerrainType.FERTILE,
		"summary": "1 Água -> 2 Trigo (Solo Fértil +35% vel.)",
	},
	"windmill": {
		"id": "windmill",
		"name": "Moinho de Vento",
		"hotkey": "5",
		"cost": 140,
		"max_hp": 180.0,
		"color": Color("cbd5e1"),
		"accent": Color("ef4444"),
		"height": 34.0,
		"footprint": 0.80,
		"inputs": {"wheat": 2},
		"outputs": {"flour": 2},
		"cycle_time": 4.0,
		"input_cap": 12,
		"output_cap": 12,
		"initial_carriers": 1,
		"is_warehouse": false,
		"is_market": false,
		"is_barracks": false,
		"preferred_terrain": TerrainType.GRASS,
		"summary": "2 Trigo -> 2 Farinha",
	},
	"bakery": {
		"id": "bakery",
		"name": "Padaria",
		"hotkey": "6",
		"cost": 170,
		"max_hp": 180.0,
		"color": Color("ea580c"),
		"accent": Color("fed7aa"),
		"height": 24.0,
		"footprint": 0.82,
		"inputs": {"flour": 2, "wood": 1},
		"outputs": {"bread": 3},
		"cycle_time": 5.0,
		"input_cap": 12,
		"output_cap": 12,
		"initial_carriers": 1,
		"is_warehouse": false,
		"is_market": false,
		"is_barracks": false,
		"preferred_terrain": TerrainType.GRASS,
		"summary": "2 Farinha + 1 Madeira -> 3 Pão",
	},
	"warehouse": {
		"id": "warehouse",
		"name": "Armazém Logístico",
		"hotkey": "7",
		"cost": 120,
		"max_hp": 220.0,
		"color": Color("475569"),
		"accent": Color("94a3b8"),
		"height": 22.0,
		"footprint": 0.86,
		"inputs": {},
		"outputs": {},
		"cycle_time": 1.0,
		"input_cap": 20,
		"output_cap": 20,
		"initial_carriers": 2,
		"is_warehouse": true,
		"is_market": false,
		"is_barracks": false,
		"preferred_terrain": TerrainType.GRASS,
		"summary": "Buffer local + 2 Carregadores extras",
	},
	"market": {
		"id": "market",
		"name": "Mercado Central",
		"hotkey": "8",
		"cost": 160,
		"max_hp": 220.0,
		"color": Color("16a34a"),
		"accent": Color("bbf7d0"),
		"height": 26.0,
		"footprint": 0.88,
		"inputs": {"bread": 1},
		"outputs": {},
		"cycle_time": 2.2,
		"input_cap": 16,
		"output_cap": 0,
		"initial_carriers": 0,
		"is_warehouse": false,
		"is_market": true,
		"is_barracks": false,
		"gold_per_bread": 18,
		"preferred_terrain": TerrainType.GRASS,
		"summary": "Vende Pão entregue (+18 Ouro / Pão)",
	},
	"barracks": {
		"id": "barracks",
		"name": "Quartel",
		"hotkey": "9",
		"cost": 180,
		"max_hp": 260.0,
		"color": Color("991b1b"),
		"accent": Color("fca5a5"),
		"height": 28.0,
		"footprint": 0.86,
		"inputs": {"bread": 2, "wood": 1},
		"outputs": {},
		"cycle_time": 6.0,
		"input_cap": 10,
		"output_cap": 0,
		"initial_carriers": 0,
		"is_warehouse": false,
		"is_market": false,
		"is_barracks": true,
		"max_soldiers": 4,
		"preferred_terrain": TerrainType.GRASS,
		"summary": "2 Pão + 1 Madeira -> Treina Soldado (Máx 4)",
	},
}

const BUILD_ORDER: Array[String] = [
	"well",
	"woodcutter",
	"farm",
	"windmill",
	"bakery",
	"warehouse",
	"market",
	"barracks",
]

const SOLDIER_STATS: Dictionary = {
	"max_hp": 110.0,
	"attack": 18.0,
	"range_tiles": 1.35,
	"cooldown": 0.85,
	"speed": 82.0,
	"aggro_tiles": 6.5,
}

const RAIDER_STATS: Dictionary = {
	"max_hp": 75.0,
	"attack": 11.0,
	"range_tiles": 1.25,
	"cooldown": 1.10,
	"speed": 58.0,
	"aggro_tiles": 14.0,
}

const ASSET_PATHS: Dictionary = {
	"tile_grass": "res://assets/procedural/tile_grass.png",
	"tile_fertile": "res://assets/procedural/tile_fertile.png",
	"tile_forest": "res://assets/procedural/tile_forest.png",
	"tile_water": "res://assets/procedural/tile_water.png",
	"tile_water_flow": "res://assets/procedural/tile_water_flow.png",
	"tile_road": "res://assets/procedural/tile_road.png",
	"tile_road_1": "res://assets/procedural/tile_road_1.png",
	"tile_road_2": "res://assets/procedural/tile_road_2.png",
	"tile_road_3": "res://assets/procedural/tile_road_3.png",
	"tile_wheat_0": "res://assets/procedural/tile_wheat_0.png",
	"tile_wheat_1": "res://assets/procedural/tile_wheat_1.png",
	"tile_wheat_2": "res://assets/procedural/tile_wheat_2.png",
	"tile_wheat_3": "res://assets/procedural/tile_wheat_3.png",
	"bldg_well": "res://assets/procedural/bldg_well.png",
	"bldg_woodcutter": "res://assets/procedural/bldg_woodcutter.png",
	"bldg_farm": "res://assets/procedural/bldg_farm.png",
	"bldg_farm_active": "res://assets/procedural/bldg_farm_active.png",
	"bldg_windmill": "res://assets/procedural/bldg_windmill.png",
	"bldg_windmill_active": "res://assets/procedural/bldg_windmill_active.png",
	"bldg_windmill_spin": "res://assets/procedural/bldg_windmill_spin.png",
	"bldg_bakery": "res://assets/procedural/bldg_bakery.png",
	"bldg_warehouse": "res://assets/procedural/bldg_warehouse.png",
	"bldg_market": "res://assets/procedural/bldg_market.png",
	"bldg_barracks": "res://assets/procedural/bldg_barracks.png",
	"bldg_construction_0": "res://assets/procedural/bldg_construction_0.png",
	"bldg_construction_1": "res://assets/procedural/bldg_construction_1.png",
	"bldg_damage_0": "res://assets/procedural/bldg_damage_0.png",
	"bldg_damage_1": "res://assets/procedural/bldg_damage_1.png",
	"unit_carrier": "res://assets/procedural/unit_carrier.png",
	"unit_carrier_loaded": "res://assets/procedural/unit_carrier_loaded.png",
	"unit_carrier_walk": "res://assets/procedural/unit_carrier_walk.png",
	"unit_soldier": "res://assets/procedural/unit_soldier.png",
	"unit_raider": "res://assets/procedural/unit_raider.png",
	"icon_water": "res://assets/procedural/icon_water.png",
	"icon_wood": "res://assets/procedural/icon_wood.png",
	"icon_wheat": "res://assets/procedural/icon_wheat.png",
	"icon_flour": "res://assets/procedural/icon_flour.png",
	"icon_bread": "res://assets/procedural/icon_bread.png",
}

# --- Cadeias de produção (PLANO-0005) ---
# Dados de cultivo e receitas. Todos os números de balanceamento ficam aqui.
const CROPS: Dictionary = {
	"wheat": {
		"id": "wheat",
		"name": "Trigo",
		"plant_cost_water": 1,
		"harvest_yield_wheat": 2,
		"fields_per_farm": 4,
		"auto_replant_default": true,
		"stage_durations": {
			"planted": 3.0,
			"growing": 6.0,
		},
	},
}

const RECIPES: Dictionary = {
	"mill": {
		"building": "windmill",
		"input": {"wheat": 2},
		"output": {"flour": 2},
		"batch_time": 4.0,
	},
	"bakery": {
		"building": "bakery",
		"input": {"flour": 2, "wood": 1},
		"output": {"bread": 3},
		"batch_time": 5.0,
	},
}

const ROAD_COST := 10
const CARRIER_HIRE_COST := 45
const CARRIER_CAPACITY := 2

# Tempo padrao de construcao (s) e limiar de dano (fracao do max_hp) abaixo do
# qual o edificio para de produzir e de receber entregas. Numeros de
# balanceamento ficam aqui; building.gd le via metodos estaticos (const via
# instancia nem sempre resolve em GDScript 4.8).
const DEFAULT_BUILD_TIME := 6.0
const HP_DAMAGE_THRESHOLD := 0.3

static func get_default_build_time() -> float:
	return DEFAULT_BUILD_TIME


static func get_hp_damage_threshold() -> float:
	return HP_DAMAGE_THRESHOLD


static func get_item_name(item_id: String) -> String:
	if ITEMS.has(item_id):
		return ITEMS[item_id]["name"]
	return item_id


static func get_item_color(item_id: String) -> Color:
	if ITEMS.has(item_id):
		return ITEMS[item_id]["color"]
	return Color.WHITE


static func get_building_def(building_type: String) -> Dictionary:
	return BUILDINGS.get(building_type, {})
