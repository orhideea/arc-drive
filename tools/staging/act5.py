# Act 5, "The Globe": staging for the recap, the cutscenes, the "Outside" video, the four
# endings and the secret epilogue. Run by tools/build_cutscenes.py story/act5_script.md,
# which gives this file its helpers (at, car, light, the colours and so on).

GREEN = "#40ff70"
STREET = 0.15
HEART = "place:globe_heart"
TAG_ACTORS.update({"OVERCLOCK": "overclock_figure"})


def snowglobe(x, y, z, size=0.3, cracked=False):
    return {"kind": "snowglobe", "at": [x, y, z], "size": size, "cracked": cracked}


def box(x, y, z, size, color, energy=0.0):
    return {"kind": "box", "at": [x, y, z], "size": size, "color": color, "energy": energy}


def sign(x, y, z, text, color, size, yaw=0):
    return {"kind": "sign", "at": [x, y, z], "text": text, "color": color, "size": size, "yaw": yaw}


# The Globe's garage on a perfect morning: a cot by the lift, and every light on.
COT = box(2.6, 0.5, -7.6, [2.0, 0.4, 0.9], "#d8d4c8")
GREEN_LIGHTS = [box(x, 4.4, 15.6, [0.25, 0.25, 0.05], GREEN, 4.0) for x in (-20, -15, -10, -5, 0, 5, 10, 15)]
# People standing frozen in the real street, facing Helix Tower.
FROZEN = [at(who, x, z, (12, -60), "Idle", STREET) for who, x, z in
          (("father", -6, 6), ("mother", -4.5, 8), ("guild", -2, 5.5), ("exec", 1, 7.5), ("mother", 3.5, 5), ("father", 6, 8.5), ("guild", 8.5, 6))]
FROZEN_GLOW = [light(x, 1.7, z, MAGENTA, 0.6, 1.2) for _, x, z in (("", -6, 6), ("", 1, 7.5), ("", 6, 8.5))]
# The snowglobe on the bench at the heart, and where Overclock stands up beside it.
BENCH_GLOBE = snowglobe(0, 1.0, -3)
OC = (1.8, -3.4)
JAX_AT_HEART = (0, 1.5)
ALLY_LIGHTS = [light(-2.5, 1.6, 3.5, CYAN, 2, 5), light(2.5, 1.6, 3.5, GOLD, 2, 5), light(0, 1.6, 4.5, "#c0a0ff", 2, 5)]
WIDE_CITY = dict(set="street", camera=STREET_VIEW, cast=[])
TITLE = dict(camera=None, cast=[])


def at_heart(who, x, z, look, pose="Idle"):
    return at(who, x, z, look, pose, 0)


VIDEO_STAGING.update({
 "Previously on ARC//DRIVE": [
  dict(set="street", camera=[[0, 2, 30], [12, 30, -60]], mood="dawn", cast=[],
       props=[sign(12, 42, -80, "HELIX", "#ffffff", 0.2)]),
  dict(set="circuit", camera=[[64, 1.0, -7], [52, 0.8, 0]], cast=[], mood="red", props=NINE_CARS),
  dict(camera=[[5.0, 1.7, -9.2], [6.6, 1.4, -10.6]], lights="lamp", core="bright", cast=[at("jax", 6.3, -11.0, CORE, "Idle_Torch")]),
  dict(set="place:old_lab", camera=[[0.4, 1.8, 2.2], [0, 1.4, -1.5]], fill=0.6,
       cast=[at("marr", -1.6, -0.9, (1.6, -0.6), "Interact", 0), at("jax", 1.6, -0.6, (-1.6, -0.9), "Idle", 0)],
       props=[box(-0.6, 1.9, -1.4, [0.06, 0.06, 0.06], "#ff2020", 3.0), light(0, 2.4, 0.5, AMBER, 2.0, 5)]),
  dict(set="street", camera=[[-12, 2.0, 16], [12, 3, -10]], mood="red", lights="blackout", cast=FROZEN, props=FROZEN_GLOW),
  dict(camera=[[-2.6, 12.0, -7.4], [3, 11.6, 6]], mood="red", cast=[at("hex", 0, -6, (3, 6), "Crouch_Idle", ROOF)]),
  dict(set="studio", camera=[[0, 1.5, 3], [0, 1.6, 0]], mood="day", cast=[],
       props=[box(0, 2, -3, [14, 9, 0.1], "#f4f8fc", 0.8)] +
             [box(x * 0.13 - 2.6, 0.2 + (x * 17 % 29) * 0.1, -1.5 + (x * 7 % 5) * 0.3, [0.035, 0.035, 0.035], "#5f86b8", 0.6) for x in range(40)]),
 ],
 "Outside": [
  dict(camera=[[3.6, 1.3, -8.6], [6.4, 0.8, -10.6]], lights="off", cast=[at("jax", 6.2, -10.4, (4, -10), "GroundSit_Idle")],
       props=[light(5.5, 1.5, -9.6, CYAN, 1.0, 3)]),
  dict(set="street", camera=[[-12, 1.8, 16], [6, 1.6, 4]], lights="blackout", mood="dawn", cast=FROZEN, props=FROZEN_GLOW),
  dict(camera=[[4.2, 1.5, -8.0], [6.2, 0.9, -10.4]], lights="blackout", cast=[at("jax", 6.2, -10.4, (4, -10), "GroundSit_Idle")],
       props=[box(5.4, 1.2, -9.8, [0.25, 0.08, 0.25], "#202428"), light(5.4, 1.3, -9.8, CYAN, 1.5, 2.5)]),
  dict(set="street", camera=[[0, 2, 30], [12, 30, -60]], mood="red", cast=[],
       props=[sign(12, 42, -80, "HELIX", MAGENTA, 0.2), light(12, 40, -70, MAGENTA, 8, 120)]),
  dict(set="studio", camera=[[1.0, 1.45, -0.2], [1.6, 1.1, -1.7]], mood="mine", cast=[],
       props=[{"kind": "workshop", "at": [0, 0, 0]}, snowglobe(1.75, 0.9, -1.6, 0.22, True), light(1.2, 1.5, -0.8, CYAN, 1.5, 3)]),
  dict(camera=[[-4.7, 1.8, -10.4], [-7.7, 2.0, -11]], lights="lamp", hide=["Garage/ProjectCar"], cast=[at("jax", -5.6, -10.4, (-8, -11), "Idle")],
       props=[sign(-7.55, 2.7, -11, "I    II    III    IV    V    VI", CYAN, 0.006, 90), light(-7, 2.6, -11, CYAN, 1.5, 3)]),
 ],
})

STAGING.update({
 "a5_morning": [
  dict(camera=[[-1.5, 2.2, -4.8], [2.6, 0.8, -7.6]], mood="day", screen_text="HELIX\nHAVE A WONDERFUL DAY",
       cast=[at("jax", 2.4, -7.6, (-1, -5), "GroundSit_Idle", F + 0.45)], props=[COT]),
  dict(camera=[[-5.0, 1.7, -12.0], [-8.6, 1.5, -15]], mood="day", door="open",
       cast=[at("rook", -7.5, -14.8, (-5, -12), "Idle_Talking"), at("jax", -5.4, -13.2, (-8.5, -15), "Idle")],
       props=[box(-7.2, 1.25, -14.55, [0.08, 0.12, 0.08], "#f0f0f0"), box(-7.2, 1.25, -15.0, [0.08, 0.12, 0.08], "#f0f0f0")]),
  dict(camera=[[-5.0, 1.7, -12.0], [-8.0, 1.4, -14.6]], mood="day", door="open",
       cast=[at("pip", -7.4, -14.3, (-5.4, -13.2), "Celebration"), at("rook", -6.8, -15.6, (-7.4, -14.3), "Idle_Talking"), at("jax", -5.4, -13.2, (-7.8, -14.4), "Idle")]),
  dict(camera=[[-5.0, 1.7, -12.0], [-8.6, 1.5, -15]], mood="day", door="open",
       cast=[at("marr", -7.5, -14.8, (-5, -12), "Idle_Talking"), at("jax", -5.4, -13.2, (-8.8, -15), "Idle")],
       props=[box(-7.2, 1.1, -14.6, [0.3, 0.12, 0.3], "#ffffff")]),
  dict(camera=[[-6.4, 1.75, -13.6], [-5.4, 1.6, -13.2]], mood="day", cast=[at("jax", -5.4, -13.2, (-7, -14), "Idle")]),
  dict(set="street", camera=[[-14, 2.2, 10], [10, 4, 8]], mood="day", cameras="white",
       cast=[at(who, x, z, (40, z), "Walk", STREET) for who, x, z in (("father", -6, 9), ("mother", -2, 11), ("child", 1, 9.5), ("guild", 5, 12))],
       props=GREEN_LIGHTS),
  dict(exposure=0.65, camera=[[-4.6, 1.9, -13.4], [-5.5, 1.35, -17.1]], screen_text="HELIX", cast=[at("jax", -5.5, -15.2, (-5.5, -17), "Interact")],
       props=[light(-4.2, 1.9, -16.6, CYAN, 2.0, 2)]),
  dict(camera=[[-5.5, 1.5, -13.4], [-5.5, 1.2, -15.2]], lights="lamp", screen_text="HELIX", cast=[at("jax", -5.5, -15.2, (-5.5, -17), "Interact")],
       props=[light(-5.5, 1.2, -14.9, CYAN, 2.0, 1.5)]),
 ],
 "a5_seams": [
  dict(camera=[[3.6, 1.8, -7.6], [6.6, 1.3, -10.5]], lights="lamp",
       cast=[at("rook", 6.0, -9.0, (4.4, -10.8), "Drink"), at("jax", 4.4, -10.8, (6, -9), "Idle")],
       props=[box(7.1, 1.2, -11.4, [0.2, 0.4, 0.2], GOLD, 1.5), box(0, 5.2, -11, [14, 0.05, 0.05], "#ff40a0", 2.0), box(0, 5.0, -9, [14, 0.05, 0.05], CYAN, 2.0)]),
  dict(camera=[[-5.2, 1.75, -12.4], [-7.4, 1.5, -10.6]], lights="lamp", fill=0.8, cast=[at("jax", -6.6, -11, (-8, -11), "Idle")]),
  dict(camera=[[-4.0, 1.7, -12.6], [-6, 1.5, -10.6]], lights="lamp", hide=["Garage/ProjectCar"],
       cast=[at("jax", -6.6, -11, (-4.8, -9.6), "Idle_Talking"), at("rook", -4.8, -9.6, (-6.6, -11), "Idle_Talking")]),
  dict(camera=[[-5.6, 1.7, -10.2], [-6.6, 1.6, -11]], lights="lamp", cast=[at("jax", -6.6, -11, (-4.8, -9.6), "Idle")]),
  dict(camera=[[-4.2, 1.7, -12.0], [-4.8, 1.4, -9.6]], lights="lamp", hide=["Garage/ProjectCar"], fill=0.8, cast=[at("rook", -4.8, -9.6, (-6.6, -11), "Drink")]),
  dict(camera=[[4.6, 1.8, -6.5], [7.8, 2.4, -6.5]], lights="lamp", cast=[at("jax", 6.9, -6.5, (8, -6.5), "Idle")],
       props=[box(8.6 + (i % 3) * 0.4, 1.2 + i * 0.35, -7.4 + (i * 5 % 4) * 0.5, [0.05, 0.05, 0.05], "#ffffff", 2.0) for i in range(9)]),
 ],
 "a5_heart": [
  dict(set=HEART, camera=[[0, 2.4, 4.5], [0, 1, -3]], cast=[at_heart("jax", 0, 1.5, (0, -3))], props=[BENCH_GLOBE]),
  dict(set=HEART, camera=[[0.6, 1.7, -0.4], [1.8, 1.5, -3.4]], cast=[at_heart("overclock_figure", *OC, JAX_AT_HEART)],
       props=[BENCH_GLOBE, light(1.8, 1.7, -2.6, MAGENTA, 2, 3)]),
  dict(set=HEART, camera=[[-2.6, 1.8, 1.6], [1, 1.3, -2]],
       cast=[at_heart("overclock_figure", *OC, JAX_AT_HEART, "Idle_Talking"), at_heart("jax", *JAX_AT_HEART, OC)], props=[BENCH_GLOBE]),
  dict(set=HEART, camera=[[1.2, 1.7, -0.4], [0, 1.6, 1.5]], cast=[at_heart("jax", *JAX_AT_HEART, OC, "Idle_Talking")], props=[light(0.4, 1.8, 0.6, CYAN, 1.5, 3)]),
  dict(set=HEART, camera=[[0.6, 1.7, -0.4], [1.8, 1.5, -3.4]], cast=[at_heart("overclock_figure", *OC, JAX_AT_HEART, "Idle_Talking")],
       props=[BENCH_GLOBE, light(1.8, 1.7, -2.6, AMBER, 3, 3)]),
  # The allies Jax woke step through the walls. One stands in for all of them here, and
  # each says their line only if they're awake.
  dict(set=HEART, camera=[[0.4, 1.9, -1.8], [0, 1.2, 3]], cast=[at_heart("jax", *JAX_AT_HEART, OC)], props=ALLY_LIGHTS,
       variants=[dict({"if": "flag:rook_awake"}, cast=[at_heart("jax", *JAX_AT_HEART, OC), at_heart("rook", -1.4, 3.0, OC, "Idle_FoldArms")]),
                 dict({"if": "flag:nova_awake"}, cast=[at_heart("jax", *JAX_AT_HEART, OC), at_heart("nova", -1.4, 3.0, OC, "Idle_FoldArms")]),
                 dict({"if": "flag:marr_awake"}, cast=[at_heart("jax", *JAX_AT_HEART, OC), at_heart("marr", -1.4, 3.0, OC)]),
                 dict({"if": "flag:route_signal"}, cast=[at_heart("jax", *JAX_AT_HEART, OC), at_heart("kestrel_light", 1.4, 3.0, OC)])]),
  dict(set=HEART, camera=[[-1.2, 1.6, 0.8], [1, 1.3, -3]], mood="red",
       cast=[at_heart("overclock_figure", *OC, JAX_AT_HEART), at_heart("jax_suit", *JAX_AT_HEART, OC, "Idle_Shield")],
       props=[snowglobe(0, 1.0, -3, 0.3, True), light(1.8, 1.7, -2.6, MAGENTA, 3, 4)]),
 ],
 "a5_end_destroyed": [
  dict(set=HEART, camera=[[-1.4, 1.6, 0.4], [0.8, 1.4, -1.6]],
       cast=[at_heart("jax_suit", -0.2, -0.6, (1.2, -1.8), "Push"), at_heart("overclock_figure", 1.0, -1.6, (-0.2, -0.6), "Hit_Chest")],
       props=[light(0.4, 1.4, -1.1, CYAN, 4, 3)]),
  dict(WIDE_CITY, mood="dawn", lights="blackout", cast=FROZEN),
  dict(set="street", camera=[[0, 1.8, 16], [8, 1.5, 9]], mood="dawn", lights="blackout",
       cast=[at("holloway", 8, 9, (0, 16), "Idle_Talking", STREET), at("father", 5, 11, (8, 9), "Walk", STREET), at("mother", 11, 7.5, (8, 9), "Idle", STREET)],
       props=[car(14, 0.75, 11, yaw=-90, roll=8), car(2, 0.75, 9, paint="#2b4f9a")]),
  dict(set="street", camera=[[0, 1.2, 1.4], [0, 0.8, -2.8]], mood="dawn", hide=["Garage/ShutterRolled"],
       cast=[at("jax", -0.6, -2.8, (0, 10), "GroundSit_Idle", STREET), at("rook", 0.6, -2.8, (0, 10), "GroundSit_Idle", STREET)],
       props=[{"kind": "shutter", "at": [0, F, -4.05], "hole": True}]),
  TITLE,
 ],
 "a5_end_rewritten": [
  dict(set=HEART, camera=[[-1.6, 1.7, 1.2], [0.8, 1.3, -1.6]],
       cast=[at_heart("jax", -0.4, -0.4, (1, -1.6), "Interact"), at_heart("marr", 0.6, 0.2, (1, -1.6), "Interact"), at_heart("overclock_figure", 1.0, -1.6, (0, 0), "Idle")],
       props=[light(0.6, 1.5, -1.0, CYAN, 3, 4), light(1.0, 2.2, -1.6, "#ffffff", 2, 3)]),
  dict(WIDE_CITY, mood="dawn", props=[box(x, 4.4, 15.6, [0.25, 0.25, 0.05], CYAN, 4.0) for x in (-20, -15, -10, -5, 0, 5, 10, 15)]),
  dict(camera=[[-4.6, 1.6, -15.2], [-5.0, 1.4, -17.1]], lights="lamp", screen_text="KESTREL  ·  ○", cast=[],
       props=[box(-3.6, 1.9, -16.8, [0.12, 0.12, 0.03], "#ffffff", 4.0)]),
  dict(camera=[[-3.9, 1.9, -15.4], [-3.9, 1.9, -16.8]], lights="lamp", screen_text="KESTREL  ·  ○", cast=[],
       props=[box(-3.6, 1.9, -16.8, [0.12, 0.12, 0.03], "#ffffff", 4.0), light(-3.9, 1.9, -16.4, CYAN, 1.5, 2)]),
  TITLE,
 ],
 "a5_end_together": [
  dict(set="street", camera=[[-4, 2.4, 12], [4, 1.4, 4]], lights="lamp",
       cast=[at("globe_moxie", 3, 4, (0, 8), "Interact", STREET), at("globe_aurel", -3, 3, (0, 8), "GroundSit_Idle", STREET),
             at("holloway", 6, 7, (-4, 12), "Idle_FoldArms", STREET), at("kade", -1, 6, (3, 4), "Idle_Talking", STREET)],
       props=[box(x, 5, 4, [0.35, 0.5, 0.35], AMBER, 4.0) for x in (-6, -3, 0, 3, 6)] + [box(3, 0.6, 3.2, [1.2, 0.9, 0.7], "#2a2a2e"), light(0, 4.5, 4, AMBER, 3, 12)]),
  dict(set="street", camera=[[0, 1.7, 9], [-0.4, 1.4, 5]], lights="lamp",
       cast=[at("pip", -1, 5, (0, 9), "Idle_Talking", STREET), at("rook", 0.2, 5.2, (-1, 5), "Idle_Talking", STREET)], props=[light(0, 4, 6, AMBER, 2, 8)]),
  dict(set="street", camera=[[-10, 1.6, 12], [-2, 1.0, 8]], lights="lamp",
       cast=[at("nova", -5, 7.5, (-10, 12), "Idle_FoldArms", STREET), at("corin", -1, 7.5, (-10, 12), "Idle", STREET), at("dex", 3, 7.5, (-10, 12), "Idle_Talking", STREET)],
       props=[car(-5, 0.75, 9.5, paint="#f4f4f6", neon="#ff40a0"), car(-1, 0.75, 9.5, paint=GOLD), car(3, 0.75, 9.5, paint="#2b8a5d"),
              box(-1, 0.16, 11.5, [12, 0.01, 0.2], "#ffffff", 1.0)]),
  dict(set="street", camera=[[8, 1.7, 9], [10, 1.4, 6]], lights="lamp",
       cast=[at("marr", 10.5, 5.5, (8.8, 6.4), "Idle_FoldArms", STREET), at("jax", 8.8, 6.4, (10.5, 5.5), "Idle_Talking", STREET)]),
  dict(set="street", camera=[[-6, 1.5, 13], [-8, 1.0, 10]], lights="lamp",
       cast=[at("jax", -7.2, 10.8, (-8.5, 9.6), "Interact", STREET)],
       props=[car(-9, 0.75, 9.6), box(-8.6, 1.4, 9.4, [0.2, 0.08, 0.2], "#202428"), light(-8.6, 1.5, 9.4, CYAN, 1.5, 2)]),
  dict(set="street", camera=[[-14, 0.8, 13], [0, 1, 9]], lights="lamp",
       props=[car(-9 + i * 4.5, 0.75, 9.5, paint=p, neon=CYAN) for i, p in enumerate(["#4d525e", "#f4f4f6", GOLD, "#2b8a5d"])] + [light(-4, 1, 9.5, CYAN, 4, 12)],
       cast=[at(who, x, 14, (0, 9), "Celebration", STREET) for who, x in (("pip", -6), ("rook", -4.5), ("globe_moxie", -2), ("marr", 1), ("kade", 3))]),
 ],
 "a5_end_alone": [
  dict(set="street", camera=[[-8, 1.7, 14], [0, 1.4, 6]], mood="dawn", lights="blackout", cast=[at("jax", -2, 9, (-8, 14), "Idle_Tired", STREET)] + FROZEN),
  dict(camera=[[3, 2.6, -6], [-2, 0.8, -12]], lights="lamp",
       cast=[at("rook", -1.2, -11.2, (-2.6, -12), "Interact")] + [at(who, x, z, (x, -4), "GroundSit_Idle", F + 0.45) for who, x, z in (("father", -4, -14), ("mother", -1, -14), ("guild", 2, -14), ("exec", -4, -9))],
       props=[box(x, 0.5, z, [0.9, 0.4, 2.0], "#d8d4c8") for x, z in ((-4, -14), (-1, -14), (2, -14), (-4, -9))] + [light(-1, 2, -12, CYAN, 1.5, 6)]),
  dict(camera=[[0.8, 1.4, -6.0], [2.4, 0.9, -7.6]], lights="lamp",
       cast=[at("pip", 2.4, -7.6, (-1, -5), "GroundSit_Idle", F + 0.45), at("rook", 2.1, -8.4, (2.5, -7.4), "Sitting_Idle")], props=[COT]),
  TITLE,
 ],
 "a5_secret": [
  dict(camera=[[5.0, 1.7, -9.2], [7.1, 1.1, -11]], lights="lamp", cast=[], props=[snowglobe(7.0, 1.0, z, 0.08) for z in (-11.8, -11.5, -11.2, -10.9, -10.6)]),
  dict(exposure=0.55, camera=[[6.5, 1.22, -11.2], [7.0, 1.12, -11.2]], lights="lamp", cast=[], props=[snowglobe(7.0, 1.0, -11.2, 0.08), light(6.8, 1.3, -11.2, "#ffffff", 1.0, 1.5)]),
  dict(camera=[[-5.5, 1.5, -15.4], [-5.5, 1.3, -17.15]], lights="off", screen_text="Hello again.", cast=[]),
 ],
})


# Lines in the script that only play for some players: "ROOK (if awake): ..." at the heart.
HEART_ALLY_LINES = {"ROOK": "flag:rook_awake", "NOVA": "flag:nova_awake", "MARR": "flag:marr_awake", "KESTREL": "flag:route_signal"}


# Lead-ins: a short build-up before the race and the final boss.
STAGING.update({
 "a5_lead_race": [
  dict(camera=[[2.6, 2.0, 8], [0, 1.3, 1]], mood="day",
       cast=[at("rook", -1, 2, (2, 8), "Celebration", 0.15), at("child", -1, 2, (2, 8), "Celebration", 1.55, 0.55),
             at("mother", 1.6, 1.4, (2, 8), "Yes", 0.15), at("father", -3, 1, (2, 8), "Celebration", 0.15), at("jax", 0.8, 3.4, (0, 0), "Idle", 0.15)],
       props=[{"kind": "box", "at": [x * 0.7, 3.4 - (x % 2) * 0.15, 0], "size": [0.35, 0.3, 0.03], "color": c, "energy": 0.6}
              for x, c in zip(range(-7, 8), ["#ff1a8c", "#00e5ff", "#ffb040"] * 5)]),
 ],
 "a5_lead_boss": [
  dict(set=HEART, camera=[[1.4, 1.8, 4.6], [-0.2, 1.4, -3]], fill=0.8, cast=[at("jax_suit", 0, 0.5, (0, -5), "Idle", 0)],
       props=[{"kind": "box", "at": [x, 2, -4], "size": [0.04, 4, 0.04], "color": CYAN, "energy": 3.0} for x in (-4, -2, 0, 2, 4)] +
             [{"kind": "box", "at": [0, y, -4], "size": [8, 0.04, 0.04], "color": CYAN, "energy": 3.0} for y in (0.5, 2, 3.5)] + [light(0, 3, -2, MAGENTA, 3, 8), snowglobe(0, 1.0, -3, 1.1)]),
 ],
})


def assemble(cutscenes, videos):
    split_first_cutscene(cutscenes, "a5_morning")
    cutscenes["a5_morning"]["panels"] = videos["Previously on ARC//DRIVE"] + [EPISODE_TITLE(5, "The Globe")] + cutscenes["a5_morning"]["panels"]
    cutscenes["a5_outside"] = {"title": "Outside", "panels": shorten("Outside", videos["Outside"])}
    # The endings and the secret epilogue have their own kind of heading in the script.
    for heading, body in sections(read_script(sys.argv[1])):
        if heading.startswith("Ending cutscene") or heading.startswith("Secret epilogue"):
            cid = heading.split("`")[1]
            title = re.search(r"“(.+?)”", heading)
            cutscenes[cid] = {"title": title.group(1) if title else "Hello Again", "panels": parse_cutscene(cid, body)}
    for line in cutscenes["a5_heart"]["panels"][5]["lines"]:
        speaker = line["speaker"].split(" (")[0]
        if "(if " in line["speaker"]:
            line["speaker"] = speaker
            line["if"] = HEART_ALLY_LINES[speaker]
    for panel in cutscenes["a5_outside"]["panels"]:
        for line in panel["lines"]:
            line["text"] = line["text"].replace("Press [M].", "Your HUD keeps count.")
    for panel in cutscenes["a5_end_alone"]["panels"]:
        for line in panel["lines"]:
            if line["text"].startswith("(Hint"):
                line["text"] = "Every route out of the Globe wakes more of the city. Try again?"
    for panel in cutscenes["a5_secret"]["panels"]:
        for line in panel["lines"]:
            if line["speaker"] == "ON-SCREEN TEXT":
                line["speaker"] = "ON-SCREEN"
