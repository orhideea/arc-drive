extends RefCounted
## The illegal fights under the Lantern Market, open from Act 2: ranked opponents for the Pit
## and for the Underground Drone Cup. Each rank opens once the one before has been beaten.
## "part" is a suit or drone part won the first time.

const PIT_SCENE := "res://levels/pit_fight/pit_fight.tscn"
const CUP_SCENE := "res://levels/drone_cup/drone_cup.tscn"

const PIT := [
	{"id": "pit_1", "name": "TIN OTIS", "fee": 50, "prize": 350, "scene": PIT_SCENE,
			"health": 60.0, "speed": 2.6, "damage": 7.0, "windup": 0.85},
	{"id": "pit_2", "name": "DEAD-BOLT DINA", "fee": 150, "prize": 700, "scene": PIT_SCENE, "part": "quick_servos",
			"health": 110.0, "speed": 3.2, "damage": 10.0, "windup": 0.7},
	{"id": "pit_3", "name": "THE FURNACE", "fee": 300, "prize": 1200, "scene": PIT_SCENE,
			"health": 170.0, "speed": 3.6, "damage": 14.0, "windup": 0.6},
	{"id": "pit_4", "name": "KING RIVET", "fee": 500, "prize": 2200, "scene": PIT_SCENE, "part": "brass_plating",
			"health": 260.0, "speed": 4.0, "damage": 18.0, "windup": 0.5},
]
const CUP := [
	{"id": "cup_1", "name": "SKEETER", "fee": 50, "prize": 350, "scene": CUP_SCENE,
			"drones": 1, "hull": 4, "bolt": 12.0, "reload": 3.5},
	{"id": "cup_2", "name": "THE TWINS", "fee": 150, "prize": 700, "scene": CUP_SCENE, "part": "twin_emitter",
			"drones": 2, "hull": 5, "bolt": 14.0, "reload": 3.0},
	{"id": "cup_3", "name": "WASP NEST", "fee": 300, "prize": 1200, "scene": CUP_SCENE,
			"drones": 4, "hull": 5, "bolt": 15.0, "reload": 3.0},
	{"id": "cup_4", "name": "IRON HALO", "fee": 500, "prize": 2200, "scene": CUP_SCENE, "part": "buffer_shield",
			"drones": 5, "hull": 6, "bolt": 18.0, "reload": 2.5},
]
