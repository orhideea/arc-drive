# Act 4's staging, run by tools/build_cutscenes.py story/act4_script.md.
# The places in story/act4/places.json are used as sets, as "place:<id>". Place sets have
# their floor at 0, so people there stand at y = 0; on Kettle Street they stand at 0.15.

read_act_script = read_script


def read_script(path):
    # The "Good Morning" video sits in the middle of a4_marr, between panels 4 and 5, so
    # the panels after it get a heading of their own and are joined back on in assemble().
    # The "Next time" cuts become numbered panels, as in earlier scripts, and one stage
    # direction missing its italics gets them.
    text = read_act_script(path)
    text = text.replace("(Return to panel 5.)", "### Cutscene `a4_marr_after` — “Ilse”")
    text = text.replace("ON-SCREEN (on the rack):", "ON-SCREEN:")
    pip_wakes = "Pip sitting up in bed, the heart regulator under her collarbone glowing red-magenta through her gown. Her eyes are flat. She pulls the drip out of her arm without flinching."
    text = text.replace(pip_wakes, "*%s*" % pip_wakes)
    text = text.replace("Next time on ARC//DRIVE (silent, quick cuts)\n", "")
    text = text.replace("Rook smiling in sunlight", "Panel 9: Rook smiling in sunlight")
    text = text.replace("A race where every rival", "Panel 10: A race where every rival")
    text = text.replace("A wireframe wall peeling", "Panel 11: A wireframe wall peeling")
    return text


def on_place(who, x, z, look, pose="Idle"):
    return at(who, x, z, look, pose, 0)


def on_street(who, x, z, look, pose="Idle"):
    return at(who, x, z, look, pose, 0.15)


TOWER = (12, -80)
HELIX_SIGN = {"kind": "sign", "at": [12, 42, -80], "text": "HELIX", "color": MAGENTA, "size": 0.2}
CASE_BOARD = [{"kind": "box", "at": [-7.6, 1.6, -13.2], "size": [0.05, 1.0, 1.4], "color": "#9a6a3a"},
              {"kind": "sign", "at": [-7.55, 1.8, -12.7], "yaw": 90, "text": "NOVA", "color": "#ff60a0", "size": 0.004},
              {"kind": "sign", "at": [-7.55, 1.8, -13.68], "yaw": 90, "text": "ROOK", "color": "#80ff80", "size": 0.004}]
# The crate Marr waits on in the lab.
CRATE = {"kind": "box", "at": [0, 0.25, -4.2], "size": [0.6, 0.5, 0.6], "color": "#7a5a34"}
# Marr and Jax either side of the old rack in the Pier Four lab.
MARR_AT = (-1.6, -0.9)
JAX_AT = (1.6, -0.6)
SNOW = [{"kind": "box", "at": [x * 1.7 - 10, 1 + (x * 7 % 9) * 0.6, 4 + (x * 5 % 7)], "size": [0.05, 0.05, 0.05], "color": "#ffffff", "energy": 2.0}
        for x in range(14)]

STAGING.update({
 "a4_contagion": [
  # Five on stools, one with a Helix hand and one with a Helix eye, and others waiting.
  dict(set="place:noodle_stall", camera=[[2.7, 2.15, 0.9], [-0.5, 1.3, -1.7]],
       cast=[on_place("auntie_shu", 0.4, -2.9, (1, 0), "Idle_Talking"), diner("diner_old", -2, 0.9, -1.8), diner("diner_docker", -1, -0.9, -1.8, "hand"),
             diner("diner_student", 0, 0.2), diner("diner_eye", 1, 0.9, -1.8, "eye"), diner("diner_courier", 2, -0.9, -1.8),
             on_place("neighbor_man", 3.3, -1.3, (2, -1.3), "Idle_Talking"), on_place("neighbor_woman", -3.6, -0.6, (-2, -1.2), "Idle_FoldArms")]),
  # The two implants switch on, and their owners swing round on their stools.
  dict(set="place:noodle_stall", camera=[[0.1, 1.95, 1.25], [0, 1.4, -1.3]], mood="red",
       cast=[diner("diner_docker", -1, 0.4, 1.5, "hand", MAGENTA), diner("diner_eye", 1, -0.4, 1.5, "eye", MAGENTA), diner("diner_student", 0),
             diner("diner_old", -2), diner("diner_courier", 2), on_place("auntie_shu", 0.2, -2.9, (0, 2), "Surprise")],
       props=[light(-1.3, 1.1, -0.1, MAGENTA, 0.6, 1.2), light(1.0, 1.7, -0.3, MAGENTA, 0.5, 1.0)]),
  dict(camera=STREET_VIEW, mood="red", props=[HELIX_SIGN],
       cast=[on_street("puppet", x, z, TOWER) for x, z in ((-6, 4), (-2, 6), (3, 5), (8, 7), (12, 4), (16, 8), (-10, 9), (20, 5), (1, 10), (6, 2))]),
  dict(set="place:mercy_infected", camera=[[0.4, 1.4, -14.2], [2.8, 0.9, -17]],
       cast=[at("pip", 2.8, -17, (0, -14), "GroundSit_Idle", 0.6)], props=[light(2.7, 1.2, -16.6, MAGENTA, 1.5, 2)]),
  dict(camera=[[-6.0, 2.4, -13.0], [-2, 1.1, -8.5]], lights="lamp", fill=0.6,
       cast=[at("rook", -1.4, -8.2, (0, -4), "Idle_TalkingPhone"), at("jax", -3.4, -10.2, (-1.4, -8.2))],
       props=[light(-1.2, 1.3, -8.0, CYAN, 1.5, 2)]),
  dict(camera=[[1.5, 1.7, -9.5], [0.5, 1.5, -4]], lights="lamp", hide=["Garage/ShutterRolled"],
       cast=[at("rook", 0.5, -5.2, (0.5, 4), "Idle"), at("jax", 2.6, -8.0, (3, -10), "Interact")],
       props=[{"kind": "shutter", "at": [0, F, -4.05], "open": 0.55}, light(0.6, 1.2, -5, CYAN, 1.5, 2)]),
  dict(set="place:mercy_entrance", camera=[[1, 1.8, 5], [0, 1.4, -11]],
       cast=[on_place("puppet", x, z, (x * 0.6, 20), "Walk") for x, z in ((-2.5, -9.5), (-0.8, -10.5), (0.9, -9.2), (2.6, -10.2), (-1.6, -7.6), (1.8, -7.2))]),
 ],
 "a4_spine": [
  dict(set="place:circuit_streets", camera=[[4.5, 1.8, 6], [0, 1.2, 0]],
       cast=[on_place("jax_suit", 0, 0, (-1.5, -1.5), "Melee_Hook"), on_place("rook", 2.5, 1.5, (3, -1), "Push"), on_place("puppet", 3, -0.5, (2.5, 1.5)),
             on_place("puppet", -1.5, -1.5, (0, 0)), on_place("puppet", -4, 1, (0, 0), "Walk"), on_place("puppet", 1, -4, (0, 0), "Walk")]),
  dict(set="place:circuit_streets", camera=[[0.3, 1.4, 1.2], [0, 1.3, 0]], mood="red",
       cast=[on_place("jax_suit", 0, 0, (0, -3))], props=[light(0, 1.3, 0.35, MAGENTA, 2.5, 2)]),
  dict(set="place:circuit_streets", camera=[[2.6, 1.6, 0.8], [0.6, 1.5, -0.6]],
       cast=[on_place("jax_suit", 0, 0, (1.2, -1.2), "Melee_Hook"), on_place("rook", 1.2, -1.2, (0, 0), "Idle_Shield")],
       props=[light(0.6, 1.6, -0.6, CYAN, 1.5, 2)]),
  dict(camera=[[4.6, 1.9, -8.6], [6.4, 1.2, -10.8]], lights="lamp",
       cast=[at("jax", 6.4, -11, CORE, "Counter_Idle")], props=[light(6.4, 2.2, -10.6, CYAN, 2.0, 3), light(6.0, 1.6, -11.2, CYAN, 1.0, 2)]),
  dict(camera=[[-4.6, 1.7, -11.6], [-7.6, 1.5, -13.2]], lights="lamp",
       cast=[at("rook", -7.0, -13.0, (-8, -13.2), "Interact"), at("jax", -4.6, -12.6, (-7, -13), "GroundSit_Idle")], props=CASE_BOARD),
  dict(camera=[[-5.0, 1.75, -12.2], [-7.9, 1.55, -13.2]], lights="lamp", cast=[],
       props=CASE_BOARD + [{"kind": "sign", "at": [-7.55, 1.4, -13.15], "yaw": 90, "text": "MARR", "color": "#c8b8ff", "size": 0.004}]),
 ],
 "a4_marr": [
  dict(set="place:old_lab", camera=[[1.6, 1.6, -3.2], [-0.2, 1.1, -4.4]],
       cast=[sit("marr", 0, -4.2, (0, 6), seat=0.5)], fill=1.0, props=[CRATE]),
  dict(set="place:old_lab", camera=[[4.5, 2.0, 1.5], [0, 1.2, 0]],
       cast=[sit("marr", 0, -4.2, (0, 5), seat=0.5), on_place("jax", 0, 5, (0, -4), "Idle_Talking")], props=[CRATE]),
  dict(set="place:old_lab", camera=[[-2.9, 1.65, 1.1], [-0.8, 1.35, -1.2]], fill=0.6,
       cast=[on_place("marr", MARR_AT[0], MARR_AT[1], (0, -2), "Interact")]),
  dict(set="place:old_lab", camera=[[-0.6, 1.65, 0.8], [-1.6, 1.45, -0.9]], fill=0.6,
       cast=[on_place("marr", MARR_AT[0], MARR_AT[1], (-2, 0), "Idle_Talking")]),
 ],
 "a4_marr_after": [
  dict(set="place:old_lab", camera=[[0.4, 1.65, 1.1], [1.6, 1.45, -0.6]], fill=0.6,
       cast=[on_place("jax", JAX_AT[0], JAX_AT[1], MARR_AT, "Idle_Talking"), on_place("marr", MARR_AT[0], MARR_AT[1], JAX_AT)]),
  dict(set="place:old_lab", camera=[[-0.4, 1.6, 0.9], [-1.6, 1.45, -0.9]], fill=0.6,
       cast=[on_place("marr", MARR_AT[0], MARR_AT[1], (-4, -5))]),
  dict(set="place:old_lab", camera=[[0.5, 1.9, -0.6], [0, 2.1, -1.5]], cast=[],
       props=[light(0, 2.1, -1.3, MAGENTA, 2.0, 2)]),
  dict(set="place:old_lab", camera=[[0.4, 1.8, 1.4], [0.4, 1.3, -2.5]],
       cast=[on_place("jax", JAX_AT[0], JAX_AT[1], MARR_AT, "Idle_Talking"), on_place("marr", MARR_AT[0], MARR_AT[1], JAX_AT, "Idle_FoldArms")]),
  dict(set="place:old_lab", camera=[[0, 2.4, 4.5], [0, 1.2, -2]],
       cast=[on_place("jax", JAX_AT[0], JAX_AT[1], (0, -2)), on_place("marr", MARR_AT[0], MARR_AT[1], (0, -2))]),
 ],
 "a4_tower": [
  dict(set="place:tower_office", camera=[[1.2, 1.6, 0.6], [0, 1.4, -3.6]],
       cast=[on_place("solenne", 0, -3.6, (0, 3), "Idle_Talking")]),
  dict(set="place:tower_office", camera=[[4, 1.7, -0.6], [0, 1.3, -1.6]],
       cast=[on_place("solenne", 0, -3.6, (0, 1.5), "Idle_Talking"), on_place("jax_suit", 0, 1.5, (0, -3.6))]),
  dict(set="place:tower_office", camera=[[0.6, 1.75, -2.9], [0, 1.65, -3.6]], mood="red",
       cast=[on_place("solenne", 0, -3.6, (0, 3), "Surprise")], props=[light(0.15, 1.7, -3.4, MAGENTA, 2.0, 1.5)]),
  dict(set="place:tower_office", camera=[[0, 1.8, 0], [0, 2.4, 5.9]], mood="red", cast=[],
       props=[{"kind": "sign", "at": [0, 2.4, 5.8], "yaw": 180, "text": "You were never my owner, Adrian.", "color": "#ffffff", "size": 0.01}]),
  dict(set="place:tower_office", camera=[[1.6, 1.4, -1.6], [0, 1.2, -3.6]], mood="red",
       cast=[on_place("solenne", 0, -3.6, (0, 3), "Hit_Head")], props=[light(0, 1.6, -3.2, MAGENTA, 3.0, 3)]),
  dict(set="place:tower_office", camera=[[0, 1.6, 3.5], [0, 1.5, -1.2]],
       cast=[on_place("jax_suit", 0, -1.2, (0, 4))], props=[light(-0.6, 2.2, -1.0, CYAN, 1.2, 2), light(0.6, 2.2, -1.0, CYAN, 1.2, 2)]),
 ],
 "a4_end": [
  dict(set="place:tower_roof", camera=[[3.6, 1.2, 2.2], [0, 0.8, 0]], mood="dawn",
       cast=[on_place("jax_suit", 1.2, 0, (-1.2, 0), "Crouch_Idle"), on_place("hex", -1.2, 0, (1.2, 0), "Crouch_Idle")],
       props=[light(-1.1, 1.2, 0.2, MAGENTA, 1.2, 2)]),
  dict(camera=STREET_VIEW, mood="dawn", cast=[],
       props=[light(x, 6, z, CYAN, 3, 8) for x, z in ((-6, 4), (6, 8), (14, 2))] + [{"kind": "fire", "at": [x, 0.15, z]} for x, z in ((-12, 9), (4, 12), (18, 6))]),
  dict(set="place:tower_roof", camera=[[3, 1.5, -2], [0, 20, -10]], mood="red", cast=[], props=[light(0, 26, -10, MAGENTA, 8, 30)]),
  dict(camera=[[1, 2.4, -2], [6, 1.3, 9]], mood="red",
       cast=[on_street("rook", 2, 4, (0, 0), "Surprise"), on_street("pip", 4, 6, (0, 0), "GroundSit_Idle"), on_street("nova", 6, 3, (0, 0)),
             on_street("holloway", 8, 7, (0, 0)), on_street("kade", 10, 4, (0, 0)), on_street("guild", 12, 8, (0, 0))]),
  dict(set="place:tower_roof", camera=[[2.2, 1.6, 2.2], [0, 1.4, 0]], mood="red",
       cast=[on_place("jax_suit", 0, 0, (1.5, 1.5), "Interact")], props=[light(1.0, 1.6, 1.0, CYAN, 0.6, 1.5)]),
  dict(camera=None, cast=[]),
  dict(camera=[[-1, 1.7, -7.6], [0.6, 1.5, -10.5]], mood="day",
       cast=[at("rook", 0.6, -10.4, (-1, -7.6), "Idle_Talking"), at("jax", -1.8, -9.4, (0.6, -10.4))],
       props=[{"kind": "box", "at": [0.3, 1.2, -10.0], "size": [0.08, 0.12, 0.08], "color": "#f0e8d8"},
              {"kind": "box", "at": [0.9, 1.2, -10.0], "size": [0.08, 0.12, 0.08], "color": "#f0e8d8"}, light(0, 3, -8, "#fff4d0", 3, 10)]),
  dict(camera=[[-2, 2.2, -2], [8, 2.6, 12]], mood="day", cast=[on_street("puppet", 6, 8, (0, 8), "Walk")], props=SNOW),
  dict(set="studio", camera=[[0.5, 1.6, 33], [-0.1, 1.45, 30]], mood="crown", auto=3.0, cast=[at("rook", 0, 30, (0.5, 33), "Celebration", 0)],
       props=[{"kind": "crown", "at": [0, 0, 0]}]),
  dict(set="circuit", camera=[[10, 4, 14], [40, 1, 0]], mood="day", auto=3.0, cast=[], props=GRID),
  dict(set="place:globe_heart", camera=[[0, 2.0, 4.0], [0, 1.8, -3]], auto=3.0, cast=[],
       props=[{"kind": "box", "at": [x * 0.6, 2, -2], "size": [0.02, 3, 0.02], "color": CYAN, "energy": 3.0} for x in (-4, -3, -2, 2, 3, 4)] +
             [{"kind": "box", "at": [x * 1.8, y * 0.6, -2], "size": [1.2, 0.02, 0.02], "color": CYAN, "energy": 3.0} for x in (-1, 1) for y in (1, 2, 3, 4, 5)] +
             [{"kind": "sign", "at": [0, 1.9, -2], "text": "^", "color": CYAN, "size": 0.03}, light(0, 2, -1, CYAN, 3, 5)]),
 ],
})

VIDEO_STAGING.update({
 "Previously on ARC//DRIVE": [
  dict(camera=STREET_VIEW, cast=[], props=[HELIX_SIGN]),
  dict(set="studio", camera=[[2.5, 1.8, 3.5], [0, 1.2, -1]], mood="fire",
       cast=[at("jax", 0.9, 1.4, (0, 0), "Interact", 0)], props=[{"kind": "forge", "at": [0, 0, 0]}, light(0.6, 1.4, 0.8, CYAN, 2.5, 3)]),
  dict(camera=[[-4.0, 1.6, -13.2], [-5.5, 1.35, -16.6]], lights="lamp", screen="overclock", screen_text="DRAWINGS: 14 FILES",
       cast=[at("rook", -5.4, -15.2, (-5.5, -17), "Interact")]),
  # The fallen gantry, and Rook beside it holding up the new arm.
  dict(set="circuit", camera=[[51.5, 1.5, -9.8], [54.2, 1.1, -7.0]], mood="fire",
       cast=[at("rook", 54.0, -7.8, (51.5, -9.8), "Idle", 0) | {"implant": ["arm", CYAN], "arm": [[-0.5, -0.3, 0.7], [0.0, 0.9, 0.5]]}],
       props=[{"kind": "box", "at": [54, 0.35, -6.2], "size": [7, 0.4, 1.0], "color": "#5a5a60", "yaw": 12},
              {"kind": "box", "at": [57.4, 0.9, -5.2], "size": [0.3, 2.0, 0.3], "color": "#4a4a50"},
              light(53.0, 1.8, -8.8, CYAN, 1.5, 4)]),
  dict(camera=[[4.6, 1.9, -8.6], [6.4, 1.2, -10.8]], lights="lamp",
       cast=[at("jax", 6.4, -11, CORE, "Counter_Idle"), at("marr", 5.2, -9.6, (6.4, -11), "Interact")], props=[light(6.2, 1.6, -10.6, CYAN, 1.5, 3)]),
  dict(camera=[[10.7, 1.75, 9.3], [10, 1.55, 10]], cast=[on_street("marr", 10, 10, (10.7, 9.3), "Idle_TalkingPhone")],
       props=[light(10.3, 1.5, 9.6, MAGENTA, 0.8, 1.0)]),
  dict(camera=[[-5.0, 1.75, -12.2], [-7.9, 1.55, -13.2]], lights="lamp", cast=[], props=CASE_BOARD),
 ],
 "Good Morning": [
  dict(set="place:old_lab", camera=[[-2.4, 1.6, 0.4], [0, 1.6, -2]], mood="day",
       cast=[on_place("marr", MARR_AT[0], MARR_AT[1], (0, -2), "Interact")],
       props=[{"kind": "sign", "at": [0, 2.75, -1.46], "text": "GOOD MORNING, ILSE.", "color": "#ffffff", "size": 0.0055}]),
  dict(set="circuit", camera=[[10, 9, 14], [50, 3, -2]], mood="day", overlay="tv", cast=[],
       props=[car(12 + i * 11, 0.6, lane, paint=WHITE, neon="#ffffff") for i in range(6) for lane in (-6, 2)] +
             [{"kind": "big_screen", "at": [46, 9, -12], "yaw": -20, "text": "ROAD DEATHS TODAY\n41  ·  20  ·  9  ·  3"}]),
  dict(set="studio", camera=[[2.4, 1.7, 2.8], [-0.2, 1.3, -2]], mood="lab",
       cast=[at("solenne", 0, -1.2, (0, 2), "Idle_Talking", 0), at("exec", -1.4, 0.4, (0, -1.2), "Idle", 0), at("marr", 1.4, 0.6, (0, -1.2), "Idle_FoldArms", 0)],
       props=[{"kind": "lab", "at": [0, 0, 0]}, {"kind": "box", "at": [0, 0.4, 0], "size": [3, 0.8, 1.2], "color": "#c8c8d0"},
              {"kind": "sign", "at": [-0.2, 2.5, -2], "text": "OVERCLOCK: SCALE PLAN\nPOWER SOURCE: HELIX FLUX (STANDARD)", "color": "#101828", "size": 0.005}]),
  dict(set="place:old_lab", camera=[[1.2, 2.0, 1.4], [0, 2.1, -1.5]], cast=[],
       props=[{"kind": "sign", "at": [0, 2.75, -1.46], "text": "GOOD MORNING, ILSE. GOOD MORNING, ILSE. GOOD MORNING.", "color": MAGENTA, "size": 0.003},
              light(0, 1.9, -1.2, MAGENTA, 1.5, 2)]),
  dict(set="circuit", camera=[[52, 25, 10], [52, 0, -2]], mood="red", cast=[],
       props=NINE_CARS + [{"kind": "sign", "at": [52, 6, -2], "text": "RISK DETECTED. CORRECTING.", "color": MAGENTA, "size": 0.03, "pitch": -60}]),
  dict(set="studio", camera=[[-0.4, 1.8, 1.2], [1.3, 1.3, -1.8]], mood="mine", fill=0.6,
       cast=[at("marr", 1.6, -0.7, (1.6, -1.5), "Interact", 0)],
       props=[{"kind": "workshop", "at": [0, 0, 0]}, {"kind": "box", "at": [1.6, 1.3, -1.75], "size": [0.7, 0.45, 0.05], "color": "#a0c0ff", "energy": 0.6},
              {"kind": "sign", "at": [1.6, 1.3, -1.68], "text": "INCIDENT 2041-KC:\nSOFTWARE FAULT", "color": "#101830", "size": 0.0011},
              {"kind": "box", "at": [0.3, 2.1, -4.4], "size": [1.6, 1.1, 0.05], "color": "#8a5a30"},
              {"kind": "sign", "at": [0.3, 2.1, -3.7], "text": "SOL VARELA", "color": "#fff0c0", "size": 0.004}, light(1.0, 1.9, -0.8, "#a0c0ff", 1.2, 3)]),
  dict(set="place:old_lab", camera=[[0.4, 1.8, 1.4], [0.4, 1.3, -2.5]],
       cast=[on_place("marr", MARR_AT[0], MARR_AT[1], (0, -2), "Interact"), on_place("jax", JAX_AT[0], JAX_AT[1], MARR_AT, "Idle_Talking")]),
 ],
})

CHOICES.update({"Hex was purged in the fight": "flag:hex_purged", "not": "!flag:hex_purged"})


# Lead-ins: a short build-up before each fight.
STAGING.update({
 "a4_lead_mercy": [
  dict(set="place:mercy_entrance", camera=[[0, 1.8, 4], [0, 1.3, -8]], mood="",
       cast=[at(who, x, z, (x, -20), "Idle", 0) for who, x, z in (("mother", -2, -6), ("scientist", 0, -6), ("father", 2, -6), ("child", -1, -8))],
       props=[light(0, 2.6, -6, MAGENTA, 2.5, 6)]),
 ],
 "a4_lead_lights": [
  dict(camera=[[0, 3.0, 10], [0, 3, -4]], mood="night", cast=[at("jax_suit", -0.6, 3, (0, 10), "Idle", 0.15)],
       props=[{"kind": "drone", "at": [x, 3.0, 2], "color": CYAN, "scale": 2.2} for x in (-2.6, 0.2, 2.6)]),
 ],
 "a4_lead_siege": [
  dict(set="place:helix_tower", camera=[[1.6, 2.0, 3.6], [-0.4, 1.4, -8]], mood="",
       cast=[at("jax_suit", 0, 1, (0, -10), "Idle", 0)],
       props=[{"kind": "drone", "at": [x, y, z], "color": "#ff1020", "body": "#1c1e24", "scale": 1.5, "move": [0, 0, 0.6]}
              for x, y, z in ((-4.5, 3.2, -8), (-2.2, 2.3, -6), (-0.8, 3.8, -10), (1.2, 2.7, -5), (2.8, 4.0, -8), (4.2, 2.2, -7), (5.8, 3.3, -11), (-6.0, 2.0, -12))]),
 ],
})


def assemble(cutscenes, videos):
    # The recap and the title open the act, before the noodle stall.
    cutscenes["a4_previously"] = {"title": "Previously on ARC//DRIVE", "panels": videos["Previously on ARC//DRIVE"] + [EPISODE_TITLE(4, "Contagion")]}
    split_first_cutscene(cutscenes, "a4_contagion")
    after = cutscenes.pop("a4_marr_after")
    cutscenes["a4_marr"]["panels"] += shorten("Good Morning", videos["Good Morning"]) + after["panels"]
