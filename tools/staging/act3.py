# Act 3's staging: the set, camera, cast, props and lighting for each panel and video shot.
# Run through tools/build_cutscenes.py: python3 tools/build_cutscenes.py story/act3_script.md

TAG_ACTORS.update({"ADRIAN SOLENNE": "solenne", "BROTHER AUREL": "aurel", "MOXIE CALDER": "moxie"})

RED = "#ff2020"
# The crossing's four traffic lights, all red, over the green ones in the place itself.
RED_LIGHTS = [{"kind": "box", "at": [x, 4.3, z], "size": [0.45, 0.95, 0.45], "color": RED, "energy": 4.0} for x in (-6, 6) for z in (-6, 6)]
QUEUE = [car(x, 0.6, -2.2, paint=p) for x, p in ((-12, "#9a2b2b"), (-18, "#3b3b3f"), (-24, "#2b8a5d"))] + \
        [car(2.2, 0.6, z, yaw=0, paint=p) for z, p in ((-12, "#5d2b8a"), (-18, GOLD))]
# The driverless truck: a tall cargo box, an empty cab with its headlights on, and wheels.
TRUCK = [{"kind": "box", "at": [-8.4, 2.0, -2.2], "size": [4.4, 2.6, 2.3], "color": "#d8d8de"},
         {"kind": "box", "at": [-8.4, 2.0, -1.03], "size": [4.4, 0.25, 0.02], "color": MAGENTA, "energy": 2.0},
         {"kind": "box", "at": [-5.3, 1.6, -2.2], "size": [1.6, 1.8, 2.2], "color": "#8a2030"},
         {"kind": "box", "at": [-4.48, 2.0, -2.2], "size": [0.04, 0.8, 1.9], "color": "#10141c"}] + \
        [{"kind": "box", "at": [-4.47, 1.0, z], "size": [0.05, 0.2, 0.35], "color": "#fff4d0", "energy": 6.0} for z in (-2.95, -1.45)] + \
        [{"kind": "box", "at": [x, 0.55, z], "size": [0.9, 0.9, 0.35], "color": "#101012"} for x in (-10, -7.4, -5.3) for z in (-3.25, -1.15)]
# The steel gantry over Jax's pit box at the Kettle 500.
GANTRY = [{"kind": "box", "at": [54, 4.6, -5], "size": [7, 0.4, 1.2], "color": "#5a5a60"},
          {"kind": "box", "at": [50.6, 2.4, -5], "size": [0.3, 4.6, 0.3], "color": "#4a4a50"},
          {"kind": "box", "at": [57.4, 2.4, -5], "size": [0.3, 4.6, 0.3], "color": "#4a4a50"}]
KESTREL_DRONE = {"kind": "box", "at": [2.2, 2.2, -9.2], "size": [0.5, 0.18, 0.5], "color": CYAN, "energy": 2.0}

STAGING.update({
 "a3_red_light": [
  dict(set="place:kettle_crossing", camera=[[0, 7, 22], [0, 1, -2]], mood="day",
       cast=[at("child", 6.8, 6.4, (0, 0), "Idle", 0, 0.6), at("mother", 7.4, 6.8, (0, 0), "Idle_Talking", 0), at("father", -6.8, 6.6, (0, 0), "Idle_TalkingPhone", 0),
             at("guild", 7.0, -6.8, (0, 0), "Idle", 0), at("child", -6.6, -6.4, (0, 0), "Idle_LookAround", 0, 0.6)],
       props=RED_LIGHTS + QUEUE + TRUCK),
  dict(set="place:kettle_crossing", camera=[[-4.4, 1.3, -0.4], [-7, 1.0, -2.2]], mood="day", cast=[],
       props=RED_LIGHTS + QUEUE + [car(-7, 0.6, -2.2, paint=WHITE, neon=MAGENTA), light(-6.4, 1.1, -2.2, MAGENTA, 2.5, 3),
              {"kind": "sign", "at": [-6.2, 1.9, -1.2], "text": "ROUTE OPTIMISED", "color": MAGENTA, "size": 0.004}]),
  dict(set="place:kettle_crossing", camera=[[5, 1.2, 4.5], [-2, 1.2, -1]], mood="day",
       cast=[at("mother", 1.4, 1.6, (6, 6), "Surprise", 0), at("child", 2.0, 2.4, (6, 6), "Sprint", 0, 0.6), at("father", -1.2, 3.0, (-6, 8), "Sprint", 0),
             at("guild", 2.6, -2.6, (8, -6), "Surprise", 0)],
       props=RED_LIGHTS + QUEUE[1:] + [car(-2, 0.6, -1.2, yaw=80, paint=WHITE, neon=MAGENTA), light(-2, 1.2, -1, MAGENTA, 3, 4)]),
  dict(camera=[[-2.6, 12.0, -7.4], [3, 11.6, 6]], cast=[at("jax_suit", -0.5, -4.6, (8, 30), "Idle", ROOF)], cameras="white",
       props=[{"kind": "fire", "at": [30, 0.15, 30]}, light(30, 3, 30, "#ff8030", 3, 12)]),
  dict(camera=[[3, 9, 4], [-0.5, 12.5, -4.6]], cast=[at("jax_suit", -0.5, -3.2, (8, 30), "Jump", ROOF + 1.6)],
       props=[light(-0.5, ROOF + 1.0, -3.2, CYAN, 4, 4)]),
  dict(set="studio", camera=[[0.4, 1.75, -5.2], [-0.1, 1.55, -9]], mood="night", fill=0.8, overlay="tv",
       cast=[at("solenne", 0, -9, (0.4, -5.2), "Idle_Talking", 0), at("mother", -1.2, -6.8, (0, -9), "Idle", 0), at("father", 1.5, -7.0, (0, -9), "Idle", 0)],
       props=[{"kind": "box", "at": [0, -0.1, -8], "size": [14, 0.2, 14], "color": "#3a3e48"},
              {"kind": "box", "at": [0, 2.5, -10.6], "size": [9, 5, 0.2], "color": "#1c2a50"},
              {"kind": "box", "at": [0, 0.55, -8.4], "size": [0.8, 1.1, 0.4], "color": "#d8dce8"},
              {"kind": "sign", "at": [0, 2.6, -10.4], "text": "HELIX", "color": MAGENTA, "size": 0.012},
              light(-2.5, 3.5, -8, "#e0e8ff", 2.0, 7), light(2.5, 3.5, -8, "#e0e8ff", 2.0, 7)]),
  dict(camera=[[-3.6, 1.9, -13.6], [-5.5, 1.4, -16.6]], lights="lamp", hide=["Garage/ProjectCar"], door="open", screen_text="HELIX  LIVE\nA SOFTWARE FAULT,\nNOW CORRECTED",
       cast=[at("jax_suit", -4.2, -14.6, (-5.5, -17), "Idle_Tired"), at("rook", -6.4, -13.6, (-3, -11), "Idle_FoldArms"), at("marr", -8.7, -15, (-4.2, -14.6), "Idle_Talking")]),
 ],
 "a3_forge": [
  dict(set="place:foundry_ruins", camera=[[1.6, 1.7, 22.5], [-0.2, 1.4, 17]],
       cast=[at("aurel", -0.6, 17.2, (1, 20), "Idle_Lantern", 0), at("jax_suit", 1.0, 19.8, (-0.6, 17.2), "Idle", 0)],
       props=[light(-0.4, 1.4, 17.6, "#ffc070", 2.5, 5), light(1.0, 1.2, 19.6, CYAN, 1.5, 3),
              light(1.5, 3.5, 21, AMBER, 3, 10), light(-3, 3, 14, "#ffc070", 3, 10)]),
  dict(set="place:sealed_forge", camera=[[0, 1.7, 8.0], [0, 1.2, 0]], cast=[at("jax_suit", 0.4, 5.2, (0, 0), "Idle", 0)],
       props=[light(0.4, 1.4, 4.6, CYAN, 2.5, 5)]),
  dict(set="place:sealed_forge", camera=[[3.4, 2.0, 0.6], [2.8, 0.9, -1.8]],
       cast=[at("jax_suit", 2.3, -0.9, (3.2, -1.8), "Interact", 0)], props=[light(3.0, 1.3, -1.4, AMBER, 2, 2)]),
  dict(set="place:sealed_forge", camera=[[-2.6, 1.6, 4.0], [0, 1.2, 1.6]],
       cast=[at("aurel", -1.6, 1.8, (1.6, 2.2), "Idle_Talking", 0), at("jax_suit", 1.6, 2.2, (-1.6, 1.8), "Idle", 0)]),
 ],
 # Panels 5 to 7 of "a3_forge", after the "What I Saw" video.
 "a3_forge_hex": [
  dict(set="place:sealed_forge", camera=[[0.3, 2.8, -1.6], [0, 5.9, -8]], cast=[at("hex", 0, -8.2, (0, 2), "Crouch_Idle", 5.7)],
       props=[light(0, 6.4, -7.6, MAGENTA, 2, 3)]),
  dict(set="place:sealed_forge", camera=[[2.8, 1.6, 5.2], [0, 1.4, 1]],
       cast=[at("aurel", -3.6, 3.6, (-6, 8), "Walk", 0), at("jax_suit", 0.8, 2.6, (0, -8), "Spell_Simple_Idle", 0)],
       props=[light(0.8, 1.5, 2.0, CYAN, 2.5, 3), light(1.0, 1.5, 1.8, AMBER, 1.5, 2)]),
  dict(set="place:sealed_forge", camera=[[3.2, 1.4, 4.4], [0.5, 1.2, 0.4]],
       cast=[at("hex", 0.4, -1.6, (0.8, 2.6), "Crouch_Idle", 1.45), at("jax_suit", 0.8, 2.6, (0.4, -1.6), "Spell_Simple_Shoot", 0)],
       props=[light(0.7, 1.4, 1.6, CYAN, 4, 4), light(0.7, 1.4, 1.2, AMBER, 3, 4), light(0.4, 2.4, -1.6, MAGENTA, 1.5, 3)]),
 ],
 "a3_rook": [
  dict(camera=[[-2.8, 1.7, -13.2], [-5.5, 1.4, -16.8]], lights="lamp", hide=["Garage/ProjectCar"], screen_text="HELIX HUNTER  -  KETTLE 500 FEED\n( REAR SUSPENSION )   ( FIREWALL )",
       cast=[at("jax", -4.3, -15.0, (-5.5, -17), "Idle")]),
  dict(camera=[[-4.0, 1.6, -15.2], [-5.5, 1.35, -17.1]], lights="lamp", screen="overclock", screen_text="R00K  ---->  HELIX TOWER\nELEVEN UPLOADS  -  HELIX MERCY", cast=[]),
  dict(camera=[[3.6, 1.6, -8.8], [6.2, 1.1, -11.3]], lights="lamp", cast=[sit("jax", 6.2, -11.6, (7.1, -11), seat=0.65, floor=F)],
       props=[stool(6.2, -11.6)]),
  dict(camera=[[-4.8, 1.7, -11.2], [-7.4, 1.4, -14.4]], lights="lamp", door="open",
       cast=[at("rook", -7.6, -14.4, (-4.6, -13), "Idle"), at("jax", -4.6, -12.8, (-7.6, -14.4), "Idle")],
       props=[{"kind": "box", "at": [-6.9, 1.0, -15.4], "size": [0.09, 0.14, 0.09], "color": WHITE}, {"kind": "box", "at": [-6.7, 1.0, -15.4], "size": [0.09, 0.14, 0.09], "color": WHITE}]),
  dict(camera=[[-6.6, 1.7, -13.4], [-7.6, 1.6, -14.4]], lights="lamp", door="open", cast=[at("rook", -7.6, -14.4, (-4.6, -12.8), "Crying")]),
  dict(camera=[[-5.8, 1.7, -13.8], [-4.6, 1.6, -12.8]], lights="lamp", cast=[at("jax", -4.6, -12.8, (-7.6, -14.4), "Idle_Talking")]),
  dict(camera=[[-5.0, 1.8, -10.6], [-6.2, 1.3, -14]], lights="lamp", fill=0.6,
       cast=[at("rook", -7.6, -14.4, (-4.6, -12.8), "Idle_Talking"), at("jax", -4.6, -12.8, (-7.6, -14.4), "Idle_FoldArms")]),
  dict(camera=[[2.5, 3.2, -6.0], [-3.5, 1, -13]], lights="lamp",
       cast=[at("rook", -7.6, -14.4, (0.5, -12), "Idle"), at("jax", 0.5, -12.2, (-7.6, -14.4), "Idle")],
       props=[light(-6.8, 1.2, -15.2, AMBER, 1.5, 2)]),
 ],
 "a3_pitlane": [
  dict(set="circuit", camera=[[48.5, 1.6, -12.5], [54, 2.4, -5]], mood="red", cast=[],
       props=GANTRY + [car(54, 0.6, -5), light(54, 4.2, -5, MAGENTA, 4, 8)]),
  dict(set="circuit", camera=[[49.6, 1.7, -10.8], [51.4, 1.6, -8.4]], mood="red", cast=[at("rook", 51.4, -8.4, (54, -5), "Surprise", 0)],
       props=GANTRY + [car(54, 0.6, -5), light(54, 4.2, -5, MAGENTA, 3, 8)]),
  dict(set="circuit", camera=[[52, 0.8, -1.5], [54, 3, -5]], mood="red", cast=[],
       props=[dict(GANTRY[0], at=[54, 2.8, -5])] + GANTRY[1:] + [car(54, 0.6, -5), light(54, 2.4, -5, MAGENTA, 4, 8)]),
  dict(set="circuit", camera=[[49.5, 1.6, -9.5], [54.5, 1.0, -5]], mood="red", cast=[at("rook", 53.6, -6.2, (55, -4), "Push", 0)],
       props=[dict(GANTRY[0], at=[54, 1.6, -5])] + GANTRY[1:] + [car(56, 0.6, -3.6, yaw=70)]),
  dict(set="circuit", camera=[[51, 1.3, -9.4], [53.6, 0.5, -6.6]], mood="red",
       cast=[at("rook", 54, -7.2, (52, -7), "GroundSit_Idle", 0), at("jax", 52.4, -7.0, (54, -7.2), "Fixing_Kneeling", 0)],
       props=[dict(GANTRY[0], at=[54, 0.2, -6.4])] + [{"kind": "box", "at": [53.6, 0.01, -7.6], "size": [1.4, 0.02, 0.9], "color": "#5a0a10"}, car(56, 0.6, -3.6, yaw=70)]),
  dict(set="circuit", camera=[[50.5, 1.4, -10], [54, 1.0, -6.4]], mood="red",
       cast=[at("jax_suit", 53.4, -7.4, (54, -6.4), "Push", 0), at("rook", 54.4, -7.4, (52, -7), "GroundSit_Idle", 0)],
       props=[dict(GANTRY[0], at=[54, 0.7, -6.4]), light(53.4, 1.2, -7, RED, 3, 4), car(62, 0.6, 2, paint="#9a2b2b"), car(70, 0.6, -2, paint=GOLD)]),
 ],
 "a3_end": [
  dict(camera=[[3.8, 1.8, -8.8], [6.6, 1.3, -11.2]], lights="lamp",
       cast=[at("rook", 7.1, -11.5, (4, -11), "Sitting_Idle", 0.7), at("jax", 5.4, -11.0, (7.1, -11.5), "Interact")],
       props=[light(6.6, 1.4, -11.2, CYAN, 1.5, 2), light(6.8, 1.2, -11.0, AMBER, 1.2, 2)]),
  dict(camera=[[6.0, 1.55, -10.6], [7.0, 1.35, -11.45]], lights="lamp", exposure=0.65,
       cast=[at("rook", 7.1, -11.5, (5.2, -10.4), "Sitting_Idle", 0.7) | {"implant": ["arm", CYAN], "arm": [[-0.5, -0.6, 0.6], [0.1, 0.5, 0.9]]}],
       props=[light(6.4, 1.5, -10.6, CYAN, 0.8, 2)]),
  dict(camera=[[4, 4.6, 6], [0.5, 10, -4.6]], mood="flux", lights="lamp", cast=[at("hex", 0.5, -4.6, (0, 10), "Idle", ROOF)],
       props=[light(0.5, ROOF + 1.6, -4.2, MAGENTA, 1.5, 3)]),
  dict(camera=[[0.4, 1.8, -7.2], [3, 1.2, -10]], lights="lamp",
       cast=[at("hex", 2.6, -9.4, (3.2, -10.4), "Sword_Attack_Standing"), at("jax", 3.2, -10.4, (2.6, -9.4), "Hit_Knockback")],
       props=[{"kind": "debris", "at": [2.4, F, -9]}, light(2.8, 2, -9.8, MAGENTA, 3, 4)]),
  dict(camera=[[4.8, 1.7, -8.6], [1, 1.3, -6.4]], lights="lamp",
       cast=[at("rook", 2.0, -8.0, (0.4, -6.2), "Punch_Cross"), at("hex", 0.4, -6.0, (2, -8), "Hit_Knockback")],
       props=[KESTREL_DRONE, light(2.2, 2.0, -9.2, CYAN, 3, 4), light(1.4, 1.3, -7.2, CYAN, 3, 3)]),
  dict(camera=[[4.0, 1.9, -8.8], [7.0, 1.0, -11.2]], mood="dawn", lights="lamp",
       cast=[at("marr", 6.2, -12.4, (7.1, -11), "Interact"), at("rook", 4.6, -11.6, (7.1, -11), "Idle_FoldArms")],
       props=[{"kind": "box", "at": [7.1, 1.05, -11], "size": [2.2, 0.1, 1.2], "color": "#e8eef0"},
              {"kind": "box", "at": [6.4, 1.15, -10.6], "size": [0.4, 0.06, 0.2], "color": CYAN, "energy": 2.0},
              {"kind": "box", "at": [6.9, 1.15, -10.6], "size": [0.2, 0.06, 0.1], "color": CYAN, "energy": 2.0}]),
  dict(camera=[[5.0, 1.65, -9.4], [6.2, 1.5, -10.6]], mood="dawn", lights="lamp", cast=[at("jax", 6.2, -10.8, (4.6, -9), "Idle_Tired")],
       props=[light(5.8, 1.7, -10.2, CYAN, 1.5, 2)]),
  dict(camera=[[-11, 1.7, 3], [-14, 1.4, -4]], lights="lamp", cast=[at("marr", -14, -3.6, (-12, 2), "Idle_TalkingPhone", 0.15)],
       props=[light(-13.8, 1.5, -3.2, MAGENTA, 1.5, 2)]),
 ],
})

VIDEO_STAGING.update({
 "Previously on ARC//DRIVE": [
  dict(camera=[[28, 26, 40], [0, 2, 4]], cast=[], cameras="white"),
  dict(camera=[[6, 4, 10], [-3.5, 1.2, -2.5]], cast=[at("rook", -4.4, -3.0, (-2.8, -2.2), "Interact", 0.15), at("jax", -2.8, -2.2, (-4.4, -3), "Idle", 0.15)]),
  dict(set="circuit", camera=[[43, 2.2, -0.5], [52, 1.0, -9]], mood="fire", cast=[],
       props=[car(50, 0.8, -7, yaw=150, roll=20, paint="#2b8a5d"), {"kind": "fire", "at": [50, 0, -7]}, {"kind": "fence", "at": [60, 1.0, -9.5], "length": 30}]),
  dict(set="circuit", camera=[[53, 1.6, 11.5], [44, 2.6, 14.5]], mood="night", fill=0.6,
       cast=[at("jax", 50, 13, (42, 15), "Idle", 0), at("hex", 42, 15, (50, 13), "Crouch_Idle", 4.4)],
       props=[{"kind": "box", "at": [42, 2.2, 15], "size": [0.2, 4.4, 0.2], "color": "#2a2a30"}, light(42, 4.6, 15, MAGENTA, 1.0, 3)]),
  dict(set="place:pit_garage", camera=[[16.6, 1.6, 0.6], [13.8, 0.9, -3.0]],
       cast=[at("nova", 13.4, -3.2, (15, 1), "GroundSit_Idle", 0), at("jax", 14.6, -0.8, (13.4, -3.2), "Idle", 0)]),
  dict(set="place:hospital_act2", camera=[[-1.0, 1.3, 0.2], [-3.8, 0.8, -2]],
       cast=[at("rook", -3.8, -2, (0, -2), "GroundSit_Idle", 0)], props=[light(-3.4, 0.8, -1.6, MAGENTA, 1.0, 2)]),
  dict(set="place:kettle_crossing", camera=[[0, 9, 22], [0, 1, -2]], mood="day", cast=[], props=RED_LIGHTS + QUEUE + TRUCK),
 ],
 "What I Saw": [
  dict(set="place:sealed_forge", camera=[[-0.4, 1.4, 4.4], [-0.6, 0.9, 1.6]],
       cast=[at("aurel", -1.4, 1.8, (1.2, 2.4), "Sitting_Idle", 0.3), at("jax_suit", 1.2, 2.4, (-1.4, 1.8), "Idle", 0)],
       props=[light(-1.0, 0.4, 2.2, "#ffc070", 2, 3)]),
  dict(set="studio", camera=[[4.5, 2.4, 6], [0, 1.2, -1]], mood="fire",
       cast=[at("guild", -1.8, 0.9, (-1.8, 0.2), "Walk_Carry", 0), at("guild", 0.9, 1.5, (0.9, 0.8), "Interact", 0), at("guild", 3.0, 0.2, (2.4, -0.6), "Counter_Idle", 0)],
       props=[{"kind": "forge", "at": [0, 0, 0]}]),
  dict(set="studio", camera=[[6, 3.0, 17], [-1, 5, -4]], mood="cold", cast=[],
       props=[{"kind": "factory", "at": [0, 0, 0]}, {"kind": "sign", "at": [0, 11, -2], "text": "ASHGROVE FLUX WORKS", "color": "#fff0c8", "size": 0.022}]),
  dict(set="street", camera=STREET_VIEW, mood="fire", lights="blackout", cast=[],
       props=[{"kind": "fire", "at": [-6, 0.15, 16], "size": 2.5}, {"kind": "fire", "at": [3, 0.15, 13], "size": 3.0}, {"kind": "fire", "at": [10, 8, -4], "size": 3.0}] + [{"kind": "fire", "at": [x, 0.15, z]} for x, z in ((-8, 6), (-2, 10), (5, 4), (12, 9), (-14, 12), (18, 6))]),
  dict(set="studio", camera=[[0.6, 2.3, 4.6], [-1.6, 1.8, -5]], mood="fire", fill=0.5,
       cast=[at("guild", -3.6, -3.4, (0, 4), "Idle_Tired", 0), at("guild", -2.2, -3.6, (0, 4), "Idle_Tired", 0)] +
            [at(who, x, z, (-3, -6), pose, 0) for who, x, z, pose in (("father", -4.6, 0.2, "Idle_No"), ("miner", -3.0, 0.8, "Idle_Talking"),
             ("mother", -1.4, 0.4, "Idle_No"), ("miner", 0.4, -0.6, "Idle_Lantern"), ("father", -5.4, -1.4, "Idle"))],
       props=[{"kind": "sealed_forge", "at": [0, 0, 0]}] + [{"kind": "torch", "at": [x + 0.35, 2.2, z]} for x, z in ((-4.6, 0.2), (-1.4, 0.4), (0.4, -0.6))] +
             [{"kind": "box", "at": [0.9, 3.4, -5.9], "size": [3.6, 1.0, 0.08], "color": "#e8e0cc"},
              {"kind": "sign", "at": [0.9, 3.4, -5.0], "text": "GUILD SORCERY\nBURNS CITY", "color": "#181410", "size": 0.005}]),
  dict(set="studio", camera=[[0.8, 3.6, 7], [0, 4.9, -3]], mood="dawn", cast=[],
       props=[{"kind": "factory", "at": [0, 0, 0]}] +
             [{"kind": "box", "at": [0, y, -2.45], "size": [w, h, 0.1], "color": c} for y, w, h, c in
              ((6.7, 6.4, 0.9, "#8a6a2a"), (5.4, 5.2, 0.8, "#5a5048"), (3.6, 4.0, 1.5, "#f4f4f6"))] +
             [{"kind": "sign", "at": [0, 6.7, -2.2], "text": "ASHGROVE FLUX WORKS", "color": "#fff0c8", "size": 0.006},
              {"kind": "sign", "at": [0, 5.4, -2.2], "text": "ASHGROVE-HELICAL", "color": "#f0d890", "size": 0.006},
              {"kind": "sign", "at": [0, 3.6, -2.2], "text": "HELIX", "color": "#d01868", "size": 0.016}]),
  dict(set="place:sealed_forge", camera=[[1.4, 1.65, 3.6], [1.2, 1.5, 2.4]],
       cast=[at("jax_suit", 1.2, 2.4, (-1.4, 1.8), "Interact", 0)], props=[light(1.3, 1.4, 2.9, CYAN, 1.5, 2)]),
 ],
})


# Lead-ins: a short build-up before each fight or race.
STAGING.update({
 "a3_lead_red_light": [
  dict(set="place:kettle_crossing", camera=[[2, 1.8, 2], [-6, 1.2, -2]], mood="day", cast=[at("jax_suit", -0.5, 0, (-7, -2.2), "Idle", 0)],
       props=RED_LIGHTS + TRUCK),
 ],
 "a3_lead_pit": [
  dict(set="place:the_pit", camera=[[3, 2.4, 8], [0, 1, 0]], mood="", cast=[at("jax", -1, 2, (0, -6), "Push", 0), at("moxie", 2, -3, (0, 6), "Idle_Talking", 0)],
       props=[{"kind": "dummy", "at": [0.3, 0, 1.2], "yaw": 180}]),
 ],
 "a3_lead_forge": [
  dict(set="place:sealed_forge", camera=[[2.8, 1.8, 6], [0, 2, -2]],
       cast=[at("aurel", -1.4, 3.6, (0.8, 2.6), "Idle_Talking", 0), at("jax_suit", 0.8, 2.6, (0, -8), "Idle", 0), at("hex", 0, -8.2, (0, 2), "Crouch_Idle", 5.7)],
       props=[light(0.8, 1.5, 2.0, CYAN, 2.5, 3), light(0, 6.4, -7.6, MAGENTA, 2, 3)]),
 ],
 "a3_lead_wings": [
  dict(camera=[[-2.6, 12.0, -7.4], [3, 11.8, 4]], cast=[at("jax", -0.5, -4.6, (8, 30), "Idle", ROOF)],
       props=[KESTREL_DRONE | {"at": [0.6, 12.2, -3.4]}] + [{"kind": "drone", "at": [x, 12.6 + x % 2 * 0.3, 5 + x % 3], "color": RED, "scale": 1.8, "move": [0, 0, -1]} for x in (-4, -2, 0, 2, 4)]),
 ],
 "a3_lead_500": [
  dict(set="place:pit_lane", camera=[[-6, 3, 6], [6, 1, -3]], mood="", cast=[at("rook", -2, 2, (6, -3), "Idle_TalkingPhone", 0)],
       props=[car(x, 0.6, -3, paint=p) for x, p in ((0, "#4d525e"), (7, "#9a2b2b"), (14, "#2b4f9a"))] + [light(4, 6, -6, RED, 4, 12)] +
             [{"kind": "traffic_camera", "at": [x, 0, 0], "yaw": -120, "scale": 0.45} for x in (-0.5, 3, 7)] +
             [{"kind": "box", "at": [x + 0.12, 2.77, 0.3], "size": [0.3, 0.3, 0.3], "color": MAGENTA, "energy": 5.0} for x in (-0.5, 3, 7)]),
 ],
})


def assemble(cutscenes, videos):
    script = dict(sections(read_script(sys.argv[1])))
    forge = cutscenes["a3_forge"]["panels"]
    # The script puts panels 5 to 7 of "a3_forge" under the "What I Saw" video's heading.
    video_heading = [heading for heading in script if "What I Saw" in heading][0]
    video_part, _, hex_part = script[video_heading].partition("(Return to panel 5")
    what_i_saw = shorten("What I Saw", parse_video("What I Saw", video_part, VIDEO_STAGING["What I Saw"]))
    cutscenes["a3_forge"]["panels"] = forge + what_i_saw + parse_cutscene("a3_forge_hex", hex_part)

    split_first_cutscene(cutscenes, "a3_red_light")
    cutscenes["a3_red_light"]["panels"] = videos["Previously on ARC//DRIVE"] + [EPISODE_TITLE(3, "Hijack")] + cutscenes["a3_red_light"]["panels"]

    # The end title and the "Next time" cuts come after the last panel of "a3_end".
    last = cutscenes["a3_end"]["panels"][-1]
    last["lines"] = [line for line in last["lines"] if line["speaker"] == "MARR" or line["speaker"] == "OVERCLOCK"]
    end_body = [body for heading, body in script.items() if heading.startswith("Cutscene `a3_end`")][0]
    next_time = [row.strip() for row in end_body.split("Next time on ARC//DRIVE")[1].split("\n")[1:] if row.strip()]
    title = {"place": "", "notes": [], "sfx": "", "tags": [], "map_labels": [], "camera": None, "cast": [],
             "lines": [{"speaker": "CAPTION", "text": "END OF ACT 3 — HIJACK"}, {"speaker": "CAPTION", "text": "ACT 4 — CONTAGION"}]}
    shots = [
        dict(set="place:noodle_stall", camera=[[0.2, 1.9, 1.3], [0, 1.3, -1.2]], auto=3.0,
             cast=[diner("diner_docker", -1, 0.4, 1.5, "hand", MAGENTA), diner("diner_eye", 1, -0.4, 1.5, "eye", MAGENTA),
                   at("auntie_shu", 0, -2.9, (0, 2), "Surprise", 0)],
             props=[light(-1.3, 1.1, -0.1, MAGENTA, 0.6, 1.2), light(1.0, 1.7, -0.3, MAGENTA, 0.5, 1.0)]),
        dict(set="place:hospital_act2", camera=[[-1.2, 1.7, -6.8], [2.2, 1.0, -10.2]], mood="flux", auto=3.0, cast=[], props=[light(3, 2, -10, MAGENTA, 2.5, 6)]),
        dict(set="place:marr_lockup", camera=[[0.2, 1.6, 1.2], [0.8, 1.4, -1.4]], auto=3.0, fill=0.5, cast=[at("marr", 0.8, -1.4, (0.2, 1.2), "Idle_TalkingPhone", 0)],
             props=[light(0.6, 1.5, -0.8, MAGENTA, 1.5, 2)]),
    ]
    panels = [title]
    for row, stage in zip(next_time, shots):
        description, _, caption = row.partition(" CAPTION: ")
        panel = {"place": "NEXT TIME ON ARC//DRIVE", "notes": [description], "sfx": "", "tags": [], "lines": [], "map_labels": []}
        if caption:
            panel["lines"].append({"speaker": "CAPTION", "text": caption})
        panel.update(stage)
        panels.append(panel)
    cutscenes["a3_end"]["panels"] += panels
