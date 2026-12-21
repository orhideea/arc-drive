# Turns the Act 1 script (exported from the script doc as Markdown) into story/cutscenes.json,
# adding the set, camera, cast, props and lighting for each panel and video shot.
# Run: python3 tools/build_cutscenes.py story/act1_script.md
import json, re, sys

text = open(sys.argv[1]).read()
# Drop the Markdown: bold, escapes, list bullets and sub-headings.
text = text.replace("**", "").replace("\\", "")
text = re.sub(r"^- ", "", text, flags=re.M)
text = re.sub(r"^#### .*$", "", text, flags=re.M)
script = text[text.index("### Cutscene intro"):text.index("## Places to explore")]
videos_text = text[text.index("### Video 1"):text.index("### Cutscene intro")]

F = 0.3      # garage floor height
ROOF = 10.5  # top of the garage roof
CORE = (7.1, -10.2)


def at(who, x, z, look, pose="Idle", y=F, scale=1.0):
    actor = {"who": who, "at": [x, y, z], "look": list(look), "pose": pose}
    if scale != 1.0:
        actor["scale"] = scale
    return actor


# A car's origin sits this far above its wheels' resting height, so a car placed at
# y = 0.6 would float. Positions below are written for the car's middle, then lowered.
CAR_RIDE_DROP = 0.64


def car(x, y, z, yaw=90, paint="#4d525e", neon="#00e5ff", **turn):
    return {"kind": "car", "at": [x, round(y - CAR_RIDE_DROP, 2), z], "yaw": yaw, "paint": paint, "neon": neon, **turn}


def light(x, y, z, color, energy=3.0, rng=4.0):
    return {"kind": "light", "at": [x, y, z], "color": color, "energy": energy, "range": rng}


GOLD = "#d4a020"
WHITE = "#e8e8ec"
MAGENTA = "#ff1a8c"
CYAN = "#00e5ff"
AMBER = "#ffb040"
GRID = [car(46 + i * 8, 0.6, -4 if i % 2 else 4, paint=p) for i, p in enumerate(["#9a2b2b", GOLD, "#2b4f9a", "#3b3b3f", "#5d2b8a", "#2b8a5d"])]
NINE_CARS = [car(18 + i * 10, 0.6, -2.5 if i % 2 else 2.5, paint=GOLD if i == 4 else p, neon=MAGENTA)
             for i, p in enumerate(["#9a2b2b", "#2b4f9a", "#3b3b3f", "#5d2b8a", GOLD, "#2b8a5d", "#8a7a2b", "#2b2b8a", "#8a2b6a"])]
WRECKS = [car(48, 0.8, -8, yaw=150, pitch=0, roll=20), car(52, 0.8, -6.5, yaw=40, roll=-15, paint="#2b4f9a"),
          car(56, 1.6, -11.5, yaw=110, roll=160, paint=GOLD), car(44, 0.6, -5, yaw=200, paint="#3b3b3f"),
          {"kind": "fire", "at": [50, 0, -9]}, {"kind": "fire", "at": [56, 0, -12]}, {"kind": "pit_desk", "at": [57, 0, -13.5], "roll": 25}]
TROOPERS_STREET = [at("trooper", x, z, (0, -4), "Pistol_Idle", 0.15) for x, z in ((-2.5, 4.5), (3, 4.8), (-4.2, 6.2), (4.6, 6.6), (-0.8, 6.0), (1.4, 7.4))]

# The two narrated videos. "Neon Harbor" explains the world; "First Light" is the core ignition.
NEON_HARBOR = [
  dict(camera=None, cast=[]),
  dict(set="studio", camera=[[0, 1.6, 6.5], [0, 1.4, -2]], mood="flux", cast=[], props=[{"kind": "flux_veins", "at": [0, 0, 0]}]),
  dict(set="studio", camera=[[4.5, 2.4, 6], [0, 1.2, -1]], mood="fire",
       cast=[at("guild", -1.8, 0.9, (-1.8, 0.2), "Interact", 0), at("guild", 0.9, 1.5, (0.9, 0.8), "Idle", 0), at("guild", 3.0, 0.2, (2.4, -0.6), "Counter_Idle", 0)],
       props=[{"kind": "forge", "at": [0, 0, 0]}]),
  dict(set="street", camera=[[-14, 3.5, 22], [2, 4, -4]], mood="fire", lights="blackout", cast=[],
       props=[{"kind": "fire", "at": [x, 0.15, z]} for x, z in ((-8, 6), (-2, 10), (5, 4), (12, 9), (-14, 12), (18, 6))]),
  dict(set="street", camera=[[0, 2, 30], [12, 30, -60]], mood="dawn", cast=[],
       props=[{"kind": "sign", "at": [12, 42, -80], "text": "HELIX", "color": "#ffffff", "size": 0.2}]),
  dict(set="street", camera=[[-2.6, 12.0, -7.4], [3, 11.6, 6]], cast=[], cameras="white", label_at=[[0.55, 0.12], [0.08, 0.78]]),
  dict(set="circuit", camera=[[10, 9, 14], [50, 3, -2]], mood="day", overlay="tv",
       cast=[at("warden_white", x, 8.6, (x, 0), "Idle", 0) for x in (24, 25.2, 44, 45.2)],
       props=[car(12 + i * 11, 0.6, lane, paint=WHITE, neon="#ffffff") for i in range(7) for lane in (-6, -2, 2, 6)] + [{"kind": "logo", "at": [46, 11, -4], "yaw": -20}]),
  dict(set="street", camera=[[28, 26, 40], [0, 2, 4]], cast=[]),
  dict(set="circuit", camera=[[49.5, 1.7, -14.5], [55, 1.3, -9]], mood="red", cast=[at("sol", 53.3, -13.2, (54, -5), "Idle_Talking", 0), at("corin", 55.6, -6.8, (53.3, -13.2), "Idle_FoldArms", 0)],
       props=[{"kind": "pit_desk", "at": [53, 0, -13.6], "yaw": 180}, car(54, 0.6, -5, paint=GOLD, neon=MAGENTA), car(62, 0.6, -5, paint="#9a2b2b", neon=MAGENTA), car(46, 0.6, -5, paint="#2b4f9a", neon=MAGENTA)]),
  dict(set="studio", camera=[[0, 1.5, 2.6], [0, 1.4, 0]], mood="flux", cast=[],
       props=[{"kind": "sign", "at": [0, 1.4, 0], "text": "KETTLE CIRCUIT  ·  2041\n\n#4  SOL VARELA\n#9  CORIN ASHE\nand seven more", "color": "#c08a3a", "size": 0.006},
              light(0, 2, 1.5, AMBER, 2.0, 4)]),
  dict(camera=None, cast=[]),
]
FIRST_LIGHT = [
  dict(camera=[[-1.5, 4.2, -3.8], [2, 1.2, -14]], lights="lamp", core="dark", cameras="white", cast=[at("jax", 6.4, -11, CORE, "Counter_Idle")]),
  dict(camera=[[6.0, 2.6, -12.3], [7.6, 2.5, -10.8]], lights="lamp", core="dark", cameras="white", cast=[at("jax", 6.4, -10.4, (7.6, -11), "Idle_Talking")],
       props=[light(7.4, 2.5, -10.9, MAGENTA, 1.5, 2)]),
  dict(camera=[[6.2, 1.8, -8.7], [7.1, 1.15, -9.7]], lights="lamp", core="dark", cameras="white", cast=[at("jax", 6.3, -10.5, (7.1, -9.6), "Interact")],
       props=[light(7.2, 1.3, -9.3, AMBER, 1.5, 2.0)]),
  dict(camera=[[6.5, 1.5, -9.0], [7.1, 1.15, -9.7]], lights="lamp", core="dark", cameras="white", cast=[at("jax", 6.3, -10.5, (7.1, -9.6), "Interact")],
       props=[light(7.2, 1.3, -9.3, AMBER, 3.0, 2.5), {"kind": "fire", "at": [7.1, 1.1, -9.6]}]),
  dict(camera=[[2.4, 2.0, -7.2], [6.8, 1.6, -10.6]], lights="off", core="bright", cameras="white", cast=[at("jax", 6.3, -10.9, CORE, "Idle")]),
  dict(camera=[[5.0, 1.7, -9.2], [6.6, 1.4, -10.6]], lights="lamp", core="bright", cameras="white", cast=[at("jax", 6.3, -11.0, CORE, "Idle_Torch")]),
  dict(camera=[[-3.4, 1.7, -14.3], [-5.4, 1.4, -16.9]], lights="lamp", cameras="white", cast=[at("jax", -5.0, -15.6, (-5.5, -17), "Idle")]),
]

STAGING = {
 "intro": [
  # Cold open, nine years ago, at the Kettle Circuit.
  dict(set="circuit", camera=[[60.6, 3.4, 23.4], [55, 1.2, 6]], cast=[at("jax", 57.8, 21, (57, 0), "Idle", 2.2, 0.75), at("rook", 59, 21.1, (57.8, 21), "Idle_Talking", 2.2, 0.75)],
       props=GRID + [{"kind": "fence", "at": [60, 1.0, 16.8], "length": 60}, light(59, 4, 22.5, AMBER, 2.5, 5)]),
  dict(set="circuit", camera=[[49.5, 1.7, -14.5], [55, 1.3, -9]], cast=[at("sol", 53.3, -13.2, (54, -5), "Idle_Talking", 0), at("corin", 55.6, -6.8, (53.3, -13.2), "Idle_FoldArms", 0)],
       props=[{"kind": "pit_desk", "at": [53, 0, -13.6], "yaw": 180}, car(54, 0.6, -5, paint=GOLD), car(62, 0.6, -5, paint="#9a2b2b"), car(46, 0.6, -5, paint="#2b4f9a")]),
  dict(set="circuit", camera=[[64, 1.0, -7], [52, 0.8, 0]], cast=[], mood="red",
       props=NINE_CARS + [{"kind": "sign", "at": [58, 1.9, 2.5], "text": "ROUTE OPTIMISED", "color": MAGENTA, "size": 0.008}]),
  dict(set="circuit", camera=[[43, 2.2, -0.5], [52, 1.0, -9]], cast=[], mood="fire", props=WRECKS),
  dict(set="circuit", camera=[[58.5, 1.9, 15.2], [58.5, 2.0, 18]], cast=[at("jax", 58.2, 17.1, (58.2, 0), "Climb_Idle", 1.0, 0.75), at("rook", 58.9, 18.2, (58.2, 17), "Push", 1.0, 0.75)], mood="fire",
       props=[{"kind": "fence", "at": [60, 1.0, 16.8], "length": 60}, {"kind": "big_screen", "at": [58, 9, 34], "yaw": 180, "text": "A SOFTWARE FAULT HAS BEEN CORRECTED.\nHELIX THANKS YOU FOR YOUR PATIENCE."},
              {"kind": "fire", "at": [52, 0, -9]}]),
  dict(camera=None, cast=[]),
  # A word from Helix.
  dict(set="studio", camera=[[0.9, 1.5, 2.2], [0.9, 1.25, -1.4]], mood="day", overlay="tv",
       cast=[at("father", 0.2, -1.4, (0.5, 3), "Celebration", 0), at("mother", 1.4, -1.6, (0.5, 3), "Idle_Talking", 0), at("child", 0.9, -0.6, (0.2, -1.4), "Celebration", 0, 0.6)],
       props=[{"kind": "kitchen", "at": [0, 0, 0]}]),
  dict(set="circuit", camera=[[10, 9, 14], [50, 3, -2]], mood="day", overlay="tv",
       cast=[at("warden_white", x, 8.6, (x, 0), "Idle", 0) for x in (24, 25.2, 44, 45.2)],
       props=[car(12 + i * 11, 0.6, lane, paint=WHITE, neon="#ffffff") for i in range(7) for lane in (-6, -2, 2, 6)] + [{"kind": "logo", "at": [46, 11, -4], "yaw": -20}]),
  dict(set="studio", camera=[[1.4, 1.7, 2.6], [1.6, 1.8, -3]], mood="day", overlay="tv",
       cast=[at("father", 0.6, -1.2, (1, 3), "Celebration", 0), at("mother", 1.8, -1.3, (1, 3), "Celebration", 0), at("child", 1.2, -0.6, (1, 3), "Celebration", 0, 0.6)],
       props=[{"kind": "kitchen", "at": [0, 0, 0], "cell": "#ff1a8c"}]),
  # Now.
  dict(camera=[[-2.6, 12.0, -7.4], [3, 11.6, 6]], cast=[at("jax", -0.5, -4.6, (8, 30), "GroundSit_Idle", ROOF)], cameras="white",
       label_at=[[0.55, 0.12], [0.08, 0.78]]),
  dict(camera=[[0, 2.6, -3.6], [1.5, 1.3, -14]], lights="lamp", core="dark", cameras="white",
       cast=[at("jax", 6.4, -11, CORE, "Counter_Idle")]),
  dict(camera=[[6.0, 2.6, -12.3], [7.6, 2.5, -10.8]], lights="lamp", core="dark", cameras="white",
       cast=[at("jax", 6.4, -10.4, (7.6, -11), "Interact")]),
  dict(camera=[[6.2, 1.8, -8.7], [7.1, 1.15, -9.7]], lights="lamp", core="dark", cameras="white",
       cast=[at("jax", 6.3, -10.5, (7.1, -9.6), "Interact")], props=[light(7.2, 1.3, -9.3, AMBER, 2.0, 2.0)]),
  dict(camera=[[2.4, 2.0, -7.2], [6.8, 1.6, -10.6]], lights="off", core="bright", cameras="white",
       cast=[at("jax", 6.3, -10.9, CORE, "Idle")], props=[light(7.1, 1.4, -9.6, AMBER, 2.5, 3.0)]),
  dict(camera=[[-3.4, 1.7, -14.3], [-5.4, 1.4, -16.9]], lights="lamp", cameras="white",
       cast=[at("jax", -5.0, -15.6, (-5.5, -17), "Idle")]),
  dict(camera=[[4, 4.6, 6], [4, 6, 16]], lights="lamp", cast=[]),
  dict(camera=[[-5.0, 1.7, -12.0], [-8.6, 1.5, -15]], lights="lamp", door="open",
       cast=[at("rook", -8.7, -15, (-5, -12), "Idle_Talking", 0.3), at("jax", -5.4, -14.6, (-8.7, -15), "Idle")], props=[light(-8.2, 2.2, -14.4, AMBER, 2.5, 4)]),
  dict(camera=[[6.0, 1.75, -9.9], [5.0, 1.6, -9.0]], lights="lamp",
       cast=[at("rook", 4.9, -8.9, CORE, "Surprise"), at("jax", 6.4, -11.4, (4.9, -8.9), "Idle_Talking")]),
  dict(camera=[[-0.6, 0.9, -7.6], [1.5, 2.4, 10]], lights="lamp", hide=["Garage/ShutterRolled"],
       cast=[at("rook", 1.6, -4.7, (1.6, 0), "Interact")], props=[{"kind": "shutter", "at": [0, F, -4.05], "open": 0.55}]),
  dict(camera=[[3, 5.5, 8], [0.8, 1, -4]], lights="lamp", overlay="cctv", hide=["Garage/ShutterRolled"],
       cast=[at("rook", 1.6, -4.4, (3, 8), "Idle_LookAround"), at("jax", -0.4, -3.4, (3, 8), "Idle")], props=[{"kind": "shutter", "at": [0, F, -4.05], "open": 0.55}]),
 ],
 "invitation": [
  dict(set="circuit", camera=[[4, 1.7, -0.5], [10, 1.4, -5]], cast=[at("jax", 8, -6, (12, -3), "Idle", 0), at("nova", 12.5, -2.8, (8, -6), "Walk", 0)],
       props=[car(5, 0.6, -7.5), car(16, 0.6, -0.5, paint=WHITE, neon="#ff40b0")]),
  dict(set="circuit", camera=[[14, 1.7, -7.2], [22, 1.4, -4.5]], cast=[at("nova", 18, -4, (26, -5), "Walk", 0), at("exec", 26, -5, (18, -4), "Idle_TalkingPhone", 0)],
       props=[car(29, 0.6, -2, paint=WHITE, neon="#ff40b0"), {"kind": "sign", "at": [30, 4, -9], "text": "HELIX  01", "color": "#ffffff", "size": 0.03}]),
  dict(camera=[[0.5, 2.6, -4.6], [3.5, 1.0, -11]], lights="lamp",
       cast=[at("jax", -1.4, -9.6, (-3, -11), "Fixing_Kneeling"), at("rook", 6.4, -12, (7.1, -12), "Counter_Idle")],
       props=[{"kind": "sign", "at": [6.9, 1.25, -12.3], "text": "RENT", "color": "#ffd080", "size": 0.004, "yaw": -90}]),
  dict(camera=[[-5.0, 1.7, -12.0], [-8.6, 1.5, -15]], lights="lamp", door="open",
       cast=[at("marr", -8.8, -15, (-5, -12), "Idle_FoldArms", 0.3), at("jax", -5.4, -14.6, (-8.8, -15), "Idle")], props=[light(-8.2, 2.2, -14.4, AMBER, 2.5, 4)]),
  dict(camera=[[4, 1.8, -8], [6.7, 1.3, -10.2]], lights="lamp", core="bright",
       cast=[at("marr", 6.1, -9.0, CORE, "Idle"), at("jax", 6.3, -11.4, CORE, "Idle_Talking")]),
  dict(camera=[[4.4, 1.75, -10.4], [6.1, 1.6, -9.4]], lights="lamp",
       cast=[at("marr", 6.1, -9.0, (6.3, -11.4), "Idle_FoldArms"), at("jax", 6.3, -11.4, (6.1, -9.0), "Idle_Talking")]),
  dict(camera=[[-5.5, 1.6, -14.8], [-5.5, 1.3, -17.15]], lights="lamp", screen="overclock", cast=[], props=[light(-5.5, 1.4, -16.4, MAGENTA, 3, 4)]),
  dict(camera=[[-2.0, 2.4, -17.2], [-5.8, 1.3, -13.2]], lights="lamp", screen="overclock",
       cast=[at("jax", -5.5, -14.6, (-5.5, -17)), at("rook", -3.8, -13.4, (-5.5, -17), "Idle_FoldArms"), at("marr", -7.3, -12.3, (-5.5, -17), "Idle")],
       props=[light(-5.5, 1.4, -16.4, MAGENTA, 3, 6)]),
  dict(camera=[[-5.4, 1.7, -15.9], [-5.5, 1.6, -14.5]], lights="off", screen="overclock",
       cast=[at("jax", -5.5, -14.5, (-5.5, -17), "Idle_Talking")], props=[light(-6.3, 1.7, -15.4, MAGENTA, 2, 2), light(-4.7, 1.7, -15.4, CYAN, 2, 2)]),
  dict(camera=[[-5.5, 1.5, -15.4], [-5.5, 1.3, -17.15]], lights="lamp", screen="off", cast=[]),
  dict(camera=[[-5.0, 1.7, -12.0], [-8.6, 1.5, -15]], lights="lamp", door="open",
       cast=[at("marr", -9.0, -15, (-12, -15), "Walk", 0.3), at("jax", -5.4, -14.6, (-8.5, -15)), at("rook", -4.2, -14.0, (-8.5, -15), "Idle_FoldArms")], props=[light(-8.2, 2.2, -14.4, AMBER, 2.5, 4)]),
 ],
 "ambush": [
  dict(camera=[[-5.9, 1.1, -10.4], [-6.6, 0.7, -8.4]], lights="lamp", hide=["Garage/ShutterRolled"],
       cast=[at("jax", -7.0, -8.4, (-7, -12), "GroundSit_Idle"), at("rook", -6.1, -8.5, (-6, -12), "GroundSit_Idle")],
       props=[{"kind": "shutter", "at": [0, F, -4.05]}]),
  dict(camera=[[2, 2.6, -14], [-6, 1, -8]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("jax", -6.5, -9, (0, -4), "Idle_LookAround"), at("rook", -5.6, -9.3, (0, -4), "Surprise")],
       props=[{"kind": "shutter", "at": [0, F, -4.05]}, light(-6, 2.2, -10.5, CYAN, 1.5, 5)]),
  dict(camera=[[6.5, 1.6, 9], [0, 1.4, 1]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("vey", 1.5, 2.5, (0, -4), "Drink", 0.15)] + TROOPERS_STREET,
       props=[{"kind": "shutter", "at": [0, F, -4.05]}, {"kind": "van", "at": [-1, 0.15, -1.2]}]),
  dict(camera=[[-1, 4.2, -5.2], [1, 1.8, -16]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("jax", -1, -10, (0, -4), "Idle_Shield"), at("rook", 1.1, -10.5, (0, -4), "Surprise")],
       props=[{"kind": "shutter", "at": [0, F, -4.05]}, light(-9, 1.5, -15, "#ffffff", 4, 6), light(7.1, 5, -17.3, "#ffffff", 3, 4), light(0, 1.5, -4.6, "#ffb070", 4, 6)]),
  dict(camera=[[1.5, 2.0, -8.0], [-5, 1.2, -10.5]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("vey", -1.8, -6.8, (-6, -10), "Idle"), at("trooper", -4.0, -8.3, (-2, -6), "Hit_Head"), at("trooper", -6.4, -11, (-7.7, -11), "Push"), at("rook", -7.2, -11, (0, -11), "Hit_Chest")],
       props=[{"kind": "shutter", "at": [0, F, -4.05], "hole": True}, light(0, 1.5, -5, "#ffb070", 3, 6)]),
  dict(camera=[[2.0, 1.7, -13.4], [3.4, 1.65, -15.8]], lights="blackout", hide=["Garage/ShutterRolled", "Garage/SuitStencil"],
       cast=[at("vey", 3.4, -15.8, (1.0, -12.2), "Idle_Talking"), at("jax", 1.0, -12.2, (3.4, -15.8), "Idle_Shield")],
       props=[light(3.8, 0.5, -16.6, CYAN, 3, 3)]),
  dict(camera=[[3.3, 1.6, -13.2], [1.4, 1.2, -16.2]], lights="blackout", hide=["Garage/ShutterRolled", "Garage/Tarp"],
       cast=[at("jax", 1.3, -15.4, (2, -10), "Idle_LookAround")], props=[light(3.8, 0.6, -16.4, CYAN, 3, 5)]),
  dict(camera=[[0.8, 0.9, -8.2], [1.5, 1.6, -15.6]], lights="blackout", hide=["Garage/ShutterRolled", "Garage/Tarp", "Garage/SuitFrame"],
       cast=[at("jax_suit", 1.5, -15.6, (0, -6), "Idle_Shield"), at("vey", 6.2, -11.2, (1.5, -15.6), "Idle_FoldArms")] +
            [at("trooper", x, z, (1.5, -15.6), "Pistol_Aim_Neutral") for x, z in ((-2.4, -11.0), (3.2, -11.4), (-1.0, -12.6))],
       props=[light(1.5, 1.4, -14.5, CYAN, 4, 7)]),
  dict(camera=[[-6.5, 1.8, -4.8], [-1, 1.3, -7.5]], lights="blackout", hide=["Garage/ShutterRolled", "Garage/Tarp", "Garage/SuitFrame"],
       cast=[at("jax_suit", -4.5, -6.8, (1, -7), "Idle_Shield"), at("rook", -6.6, -8.4, (0, -8.4), "GroundSit_Idle"), at("vey", 1.8, -6.8, (-4.5, -6.8), "Idle_FoldArms")] +
            [at("trooper", x, z, (-4.5, -6.8), "Pistol_Aim_Neutral") for x, z in ((0.0, -6.0), (0.6, -8.0))],
       props=[light(-4.2, 1.4, -6.6, CYAN, 3, 6)]),
 ],
 "ending": [
  dict(camera=[[1.8, 1.7, -7.4], [-1, 1, -10]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("vey", -1.6, -10, (2, -10), "GroundSit_Idle"), at("jax_suit", 0.6, -10.2, (-1.6, -10), "Idle_Tired")],
       props=[{"kind": "debris", "at": [0, F, -8]}, light(0, 2, -9, "#ffb070", 2, 6), light(-0.8, 1.2, -9.4, "#ffb070", 1.5, 3)]),
  dict(camera=[[0.4, 1.2, -9.0], [-1.6, 0.9, -10]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("vey", -1.6, -10, (2, -10), "GroundSit_Idle")], props=[light(-1.0, 1.2, -10, MAGENTA, 2, 2.5)]),
  dict(camera=[[-4.8, 1.4, -14.2], [-6.6, 0.8, -11.4]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("rook", -7.0, -11.5, (0, -11.5), "GroundSit_Idle"), at("jax_suit", -5.8, -11.3, (-7, -11.5), "Crouch_Idle")],
       props=[light(-4.5, 1.6, -10.5, CYAN, 2, 5)]),
  dict(camera=[[-4.0, 1.6, -15.2], [-5.5, 1.35, -17.1]], lights="blackout", hide=["Garage/ShutterRolled"], screen_text="02:51  SHUTTER  OPENED\nCODE ACCEPTED",
       cast=[at("jax_suit", -6.4, -15.0, (-5.5, -17))]),
  dict(camera=[[-0.8, 1.8, -8.5], [2.5, 1.4, 4]], mood="dawn", hide=["Garage/ShutterRolled"],
       cast=[at("jax_suit", 0, -4.7, (3, 5), "Idle_Tired"), at("rook", 1.5, 6, (20, 6), "Walk", 0.15)], props=[{"kind": "debris", "at": [0, F, -7]}]),
  dict(camera=[[10.7, 1.75, 9.3], [10, 1.55, 10]], mood="dawn",
       cast=[at("rook", 10, 10, (10.7, 9.3), "Idle_TalkingPhone", 0.15)], props=[light(10.3, 1.5, 9.6, MAGENTA, 0.8, 1.0)]),
  dict(camera=[[4.2, 1.7, -8.6], [6.4, 1.4, -10.4]], mood="dawn", lights="off", hide=["Garage/ShutterRolled"],
       cast=[at("jax", 6.2, -10.3, (4, -8), "Idle_Torch")], props=[light(5.5, 1.5, -9.4, CYAN, 2, 4)]),
  dict(camera=[[-19.0, 45.6, -30.0], [-22, 44.9, -34]], mood="dawn",
       cast=[at("hex", -22, -34, (0, -6), "Crouch_Idle", 44.15)]),
  dict(camera=None, cast=[]),
  # Next time.
  dict(camera=[[1, 3, 18], [1, 3.5, 3]], lights="blackout", auto=3.0, cast=[], props=[{"kind": "signals", "at": [-20, 0.15, 3], "count": 8, "spacing": 5}]),
  dict(camera=[[-15.5, 1.7, 12.5], [-14, 1.3, 16.3]], auto=3.0, cast=[at("rook", -14, 15.6, (-15.5, 12.5), "Interact", 0.15)]),
  dict(camera=[[7.6, 0.5, 6.8], [6, 0.8, 5]], lights="blackout", cast=[at("hex", 6, 5, (9, 9), "Crouch_Idle", 0.15)], props=[light(6.3, 1.2, 5.6, MAGENTA, 1.5, 2)]),
 ],
}

TAG_ACTORS = {"JAX VARELA": "jax", "ROOK": "rook", "DR. ILSE MARR": "marr", "CORSO VEY": "vey", "HEX": "hex", "WARDEN UNIT": "trooper",
              "SOL VARELA": "sol", "CORIN ASHE": "corin", "NOVA": "nova"}
CAPTION_KINDS = ("CAPTION", "ON-SCREEN", "BIG SCREEN", "SMALL PRINT", "TITLE", "SUBTITLE")


def condition(note):
    note = note.lower()
    if "top three" in note: return "top3"
    if "fourth" in note: return "not_top3"
    if "won" in note: return "won"
    if "lost" in note: return "lost"
    return ""


def place_name(header):
    # "INT. GARAGE, CLOSE ON JAX · 2:45 A.M." -> "GARAGE · 2:45 A.M."
    parts = []
    for part in header.split(" · "):
        # Video shots carry their running time, such as "0:06–0:14".
        if re.match(r"^\d+:\d+", part):
            continue
        part = re.sub(r"^(INT|EXT)\. ", "", part)
        part = re.sub(r", (CLOSE ON .*|WIDE)$", "", part)
        if part in ("SPLASH PANEL", "TITLE CARD", "THREE DOORS") or (part.startswith("CLOSE ON") and " · " in header):
            continue
        parts.append(part)
    return " · ".join(parts)


def parse_rows(panel, rows):
    for row in rows:
        if row.startswith("#") or row.startswith("Panels ") or row == "---":
            continue
        if row.startswith("(") and row.endswith(")"):
            panel["lines"].append({"speaker": "CAPTION", "text": row.strip("()")})
            continue
        speaker, _, words = row.partition(": ")
        if speaker in ("SET", "LIGHT", "IN FRAME", "PICTURE"):
            panel["notes"].append(row)
        elif speaker in ("SFX", "SOUND"):
            panel["sfx"] = (panel["sfx"] + " " + words).strip()
        elif speaker == "NAME TAG":
            name, _, role = words.partition(" / ")
            panel["tags"].append({"name": name, "role": role})
        elif speaker.startswith("MAP LABEL"):
            panel["map_labels"].append(words)
        else:
            line = {"speaker": speaker, "text": words}
            note = re.search(r"\((.+?)\)", speaker)
            if note and condition(note.group(1)):
                line["if"] = condition(note.group(1))
                line["speaker"] = speaker[:note.start()].strip()
            panel["lines"].append(line)


def parse_video(title, staging):
    block = videos_text[videos_text.index(title):]
    # Stop at the next heading, so the next video's introduction isn't read as a line.
    block = block[:block.find("\n### ")] if "\n### " in block else block
    shots = re.split(r"^Shot \d+ · ", block, flags=re.M)[1:len(staging) + 1]
    panels = []
    for chunk, stage in zip(shots, staging):
        rows = [r.strip() for r in chunk.strip().split("\n") if r.strip()]
        panel = {"place": place_name(rows[0]), "notes": [], "sfx": "", "tags": [], "lines": [], "map_labels": [], "video": True}
        parse_rows(panel, [r for r in rows[1:] if not r.startswith("###") and not r.startswith("(Cut to")])
        panel.update(stage)
        panels.append(panel)
    assert len(panels) == len(staging), (title, len(panels))
    return panels


cutscenes = {}
for block in re.split(r"^### Cutscene ", script, flags=re.M)[1:]:
    head, *rest = block.split("\n")
    cid = head.split(" ")[0].strip("`")
    title = re.search(r"“(.+?)”", head).group(1)
    panels = []
    for chunk in re.split(r"^Panel \d+ · |^Panel \d+: ", "\n".join(rest), flags=re.M)[1:]:
        rows = [r.strip() for r in chunk.strip().split("\n") if r.strip()]
        panel = {"place": "", "notes": [], "sfx": "", "tags": [], "lines": [], "map_labels": []}
        if " · " in rows[0] or rows[0].isupper():
            panel["place"] = place_name(rows[0])
            parse_rows(panel, rows[1:])
        else:
            # A "Next time" panel: one line of description, maybe with a caption at the end.
            description, _, caption = rows[0].partition(" CAPTION: ")
            panel["place"] = "NEXT TIME ON ARC//DRIVE"
            panel["notes"].append(description)
            if caption:
                panel["lines"].append({"speaker": "CAPTION", "text": caption})
        panels.append(panel)
    staging = STAGING[cid]
    assert len(staging) == len(panels), (cid, len(staging), len(panels))
    for panel, stage in zip(panels, staging):
        panel.update(stage)
        for tag in panel["tags"]:
            for actor in panel["cast"]:
                # Only the first matching actor is labelled, so a crowd of Wardens gets one tag.
                if TAG_ACTORS.get(tag["name"]) == actor["who"].replace("_suit", ""):
                    actor["label"] = tag["name"]
                    break
    if cid == "intro":
        # The videos replace panels 1 to 9 and 11 to 15.
        panels = parse_video("Neon Harbor", NEON_HARBOR) + panels[9:10] + parse_video("First Light", FIRST_LIGHT) + panels[15:]
    cutscenes[cid] = {"title": title, "panels": panels}

out = "/Users/floaredecolt/Projects/arc-drive/story/cutscenes.json"
json.dump(cutscenes, open(out, "w"), indent=1, ensure_ascii=False)
print({k: len(v["panels"]) for k, v in cutscenes.items()})
