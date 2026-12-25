# Turns each act's script (exported from the script doc as Markdown) into story/cutscenes.json,
# adding the set, camera, cast, props and lighting for each panel and video shot.
# Run: python3 tools/build_cutscenes.py story/act1_script.md story/act2_script.md
# (Acts 3 to 5: see the note above the last part of this file.)
import json, math, re, sys


def read_script(path):
    text = open(path).read()
    # Drop the Markdown: bold, escapes, list bullets and sub-headings.
    text = text.replace("**", "").replace("\\", "")
    text = re.sub(r"^- ", "", text, flags=re.M)
    return re.sub(r"^#### .*$", "", text, flags=re.M)


def sections(text):
    # Every "##" and "###" heading, with the text under it up to the next heading.
    parts = re.split(r"^(#{2,3} .*)$", text, flags=re.M)
    return [(parts[i].lstrip("# ").strip(), parts[i + 1]) for i in range(1, len(parts), 2)]

F = 0.3      # garage floor height
ROOF = 10.5  # top of the garage roof
CORE = (7.1, -10.2)


def at(who, x, z, look, pose="Idle", y=F, scale=1.0):
    actor = {"who": who, "at": [x, y, z], "look": list(look), "pose": pose}
    if scale != 1.0:
        actor["scale"] = scale
    return actor


def sit(who, x, z, look, seat=0.75, floor=0, pose="Sitting_Idle", scale=1.0):
    """Someone sitting at (x, z) on a seat `seat` high off the floor, facing `look`.
    The seat itself is a prop or part of the set."""
    # In the seated pose the hips are 0.45 up and 0.33 behind the feet.
    dx, dz = look[0] - x, look[1] - z
    forward = 0.33 * scale / math.hypot(dx, dz)
    actor = at(who, round(x + dx * forward, 2), round(z + dz * forward, 2), look, pose, round(floor + seat - 0.45 * scale, 2), scale)
    actor["chair"] = False
    return actor


def stool(x, z, height=0.65, floor=F):
    return {"kind": "stool", "at": [x, floor, z], "height": height}


# Someone at Auntie Shu's counter, on the stool at x, turned towards (x + turn, towards).
# "implant" is a Helix eye or hand, lit in "color".
def diner(who, x, turn=0.0, towards=-3.0, implant="", color="#30a0ff"):
    actor = sit(who, x, -0.85, (x + turn, towards))
    if implant:
        actor["implant"] = [implant, color]
    return actor


# A character file can't stand for two people in one shot, so a repeat becomes someone else.
STAND_INS = {
    "father": ["neighbor_man", "diner_old", "diner_docker"],
    "mother": ["neighbor_woman", "diner_eye", "diner_courier"],
    "child": ["child_girl", "child_boy", "child_tall"],
    "guild": ["guild_elder", "guild_woman", "miner_old", "neighbor_woman", "neighbor_man", "miner_woman"],
    "marshal": ["marshal_woman"],
    "miner": ["miner_woman", "miner_old", "guild_woman", "guild_elder"],
    "scientist": ["scientist_woman", "scientist_old", "diner_eye"],
    "puppet": ["diner_docker", "neighbor_woman", "diner_old", "diner_courier", "neighbor_man", "diner_eye",
               "guild_elder", "diner_student", "guild_woman"],
}


def recast(cast):
    taken, result = [], []
    for actor in cast:
        choices = [actor["who"]] + STAND_INS.get(actor["who"], [])
        who = next((name for name in choices if name not in taken), actor["who"])
        taken.append(who)
        result.append(actor | {"who": who})
    return result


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
# Kettle Street from a little above, looking along it past the garage.
STREET_VIEW = [[-12, 9, 16], [4, 0, 6]]
# Kettle Street from a little above, looking along it past the garage.
STREET_VIEW = [[-12, 9, 16], [4, 0, 6]]
TROOPERS_STREET = [at("trooper", x, z, (0, -4), "Pistol_Idle", 0.15) for x, z in ((-2.5, 4.5), (3, 4.8), (-4.2, 6.2), (4.6, 6.6), (-0.8, 6.0))]
# The row of pit garages at the Kettle Circuit: Jax's bay is at x 8, Helix bay 01 at x 32.
PIT_ROW = {"kind": "pit_row", "at": [-1, 0, -16]}
# Mark One on its stand at the back of the garage, standing in for the garage's own suit.
MARK_ONE = {"kind": "loader_suit", "at": [1.5, F, -16.6]}
SUIT_NODES = ["Garage/Tarp", "Garage/SuitFrame", "Garage/SuitStencil"]

# The rail at the edge of the sky platform, and two bikes clamped onto it: body, seat,
# handlebar and a neon strip each.
SKY_BIKES = [{"kind": "box", "at": [-0.4, 0.35, -1.6], "size": [6.0, 0.12, 0.12], "color": "#8a9098"}]
for x, neon in ((-1.9, "#00e5ff"), (1.0, "#4dff6a")):
    SKY_BIKES += [{"kind": "box", "at": [x, 0.62, -1.6], "size": [1.8, 0.4, 0.4], "color": "#2a2e38"},
                  {"kind": "box", "at": [x - 0.35, 0.9, -1.6], "size": [0.7, 0.14, 0.3], "color": "#101014"},
                  {"kind": "box", "at": [x + 0.6, 1.05, -1.6], "size": [0.12, 0.45, 0.12], "color": "#3a3e48"},
                  {"kind": "box", "at": [x + 0.6, 1.28, -1.6], "size": [0.1, 0.1, 0.7], "color": "#3a3e48"},
                  {"kind": "box", "at": [x, 0.62, -1.38], "size": [1.7, 0.08, 0.02], "color": neon, "energy": 3.0}]

def rain(x, z, width=30, height=14):
    return {"kind": "rain", "at": [x, 0, z], "size": [width, height, width]}


def red_light(x, y, z):
    return {"kind": "box", "at": [x, y, z], "size": [0.05, 0.05, 0.05], "color": "#ff1020", "energy": 8.0}


# The Crown's boulevard: white cars in perfect lanes, driving in both directions.
CROWN_TRAFFIC = [car(x, 0.95, -70 + i * 16 + (x % 5), yaw=180 if x < 0 else 0, paint=WHITE, neon="#ffffff", move=[0, 0, -12 if x < 0 else 12])
                 for x in (-9.75, -3.25, 3.25, 9.75) for i in range(5)]
KETTLE_TRAFFIC = [car(x, 0.6, -40 + i * 14, yaw=180 if x < 0 else 0, paint=p, neon=n, move=[0, 0, -8 if x < 0 else 8])
                  for i, (x, p, n) in enumerate([(-3, "#9a2b2b", CYAN), (3, "#2b4f9a", MAGENTA), (-3, "#3b3b3f", AMBER), (3, "#2b8a5d", CYAN)])]
CIRCUIT_NIGHT = [{"kind": "floodlight", "at": [46, 0, -18]}, {"kind": "floodlight", "at": [62, 0, -18]}, rain(54, -8, 24)]

# The two narrated videos. "Neon Harbor" explains the world, one picture for each line.
# None of it happens in the garage or on today's street: those don't exist yet.
# "First Light" is the core ignition, in the garage.
NEON_HARBOR = [
  dict(camera=None, cast=[]),
  # Flux under the harbour.
  dict(set="studio", camera=[[0, 1.2, 6.2], [0, 0.9, -2]], mood="flux", props=[{"kind": "flux_veins", "at": [0, 0, 0]}],
       cast=[at("miner", -2.6, -0.9, (-1, -3), "Idle_Lantern", -1.5), at("miner_woman", 2.4, -1.2, (1.4, -3), "Mining", -1.5),
             at("miner_old", 0.6, 0.2, (0, -3), "Idle", -1.5)]),
  dict(set="studio", camera=[[1.4, 1.6, 2.4], [-0.4, 1.0, -5]], mood="mine", props=[{"kind": "mine", "at": [0, 0, 0]}],
       cast=[at("miner", 0.9, -2.6, (0.3, -2.6), "Interact", 0), at("miner", -1.6, -4.6, (-2.6, -4.6), "Mining", 0),
             at("miner", 1.2, -6.2, (0, -4), "Idle_Lantern", 0), at("miner", -0.6, -2.0, (0.3, -2.6), "Fixing_Kneeling", 0)]),
  # The Foundry Guild.
  dict(set="studio", camera=[[16, 17, 14], [0, 2, -16]], mood="forge", props=[{"kind": "forge_hall", "at": [0, 0, 0]}],
       cast=[at("guild", -6, -5.5, (-10, -8), "Push", 0), at("guild", 4, -10.5, (0, -8), "Mining", 0), at("guild", -3, -20, (-3, -30), "Walk_Carry", 0),
             at("guild", 7.5, -21.5, (10, -24), "Interact", 0), at("guild", 12.5, -4.5, (10, -8), "Surprise", 0), at("guild", -12.5, -14, (-10, -8), "Idle_Torch", 0)]),
  dict(set="studio", camera=[[-3.2, 1.55, 3.6], [-4.3, 1.0, 1.6]], mood="forge",
       cast=[at("guild", -4.4, 0.9, (-4.3, 1.9), "Interact", 0)],
       props=[{"kind": "forge_hall", "at": [0, 0, 0]}, {"kind": "box", "at": [-4.3, 0.45, 1.7], "size": [1.6, 0.9, 0.8], "color": "#4a3420"},
              {"kind": "box", "at": [-4.3, 0.91, 1.75], "size": [0.5, 0.02, 0.5], "color": "#9e6e2b"},
              {"kind": "sigil", "at": [-4.3, 0.93, 1.75], "pitch": -90, "radius": 0.22},
              {"kind": "crucible", "at": [-2.8, 0, 1.4], "glow": "#40e0ff"}, light(-4.3, 1.4, 2.2, AMBER, 2.0, 3)]),
  dict(set="studio", camera=[[-2.6, 1.7, 3.4], [0.4, 1.6, -3.5]], mood="mine", props=[{"kind": "workshop", "at": [0, 0, 0]}],
       cast=[at("guild", 1.7, -0.8, (1.4, -1.5), "Interact", 0)]),
  # Cinder Night.
  dict(set="studio", camera=[[-7, 2.6, 31], [1, -2, -50]], mood="fire", props=[{"kind": "burning_city", "at": [0, 0, 0]}, light(-6, 3, 24, "#ff8030", 3, 12), light(1, 3, 25, "#ff9040", 3, 10)],
       cast=[at("father", -7.6, 23, (-6, -40), "Idle", 0), at("child", -6.7, 23.2, (-6, -40), "Idle", 0, 0.6), at("miner", -3.2, 23, (0, -40), "Idle_Lantern", 0),
             at("mother", 0.4, 22.8, (3, -40), "Idle_No", 0), at("guild", 2.0, 23.4, (2, -40), "Idle_Tired", 0)]),
  dict(set="studio", camera=[[-7, 2.4, 7], [1, 2, -10]], mood="dawn", props=[{"kind": "ruins", "at": [0, 0, 0]}] +
       [{"kind": "torch", "at": [x + 0.35, 2.2, z + 0.25]} for x, z in ((-4, -4), (-1.5, -3.6), (3.8, -4.2))],
       cast=[at("father", -4, -4, (0, -11), "Idle_No", 0), at("mother", -1.5, -3.6, (0, -11), "Idle_Talking", 0), at("miner", 1, -3.2, (0, -11), "Idle_No", 0),
             at("father", 3.8, -4.2, (0, -11), "Idle", 0), at("guild", 2.5, -9.5, (0, -4), "Idle_Tired", 0), at("trooper", 3.3, -8.9, (2.5, -9.5), "Push", 0),
             at("guild", -2.2, -10, (0, -4), "Hit_Chest", 0), at("trooper", -1.5, -9.3, (-2.2, -10), "Push", 0)]),
  dict(set="studio", camera=[[1.6, 2.1, 3.4], [-1.6, 1.6, -5.5]], mood="cold", exposure=1.5, fill=1.0,
       props=[{"kind": "sealed_forge", "at": [0, 0, 0]}, light(-1.5, 3.5, -2.5, "#c8d8ff", 3.0, 9), light(-3.5, 2.0, -4.8, AMBER, 2.0, 4)],
       cast=[at("miner", -4.8, -5.2, (-3, -5.8), "Interact", 0), at("miner", -1.4, -5.0, (-3, -5.8), "Push", 0), at("trooper", 1, -2, (-3, -5), "Idle_FoldArms", 0)]),
  # Helix: the lab, then the vault and the bonfire of sigils.
  dict(set="studio", camera=[[-7, 2.3, 4.5], [2, 1.3, -8]], mood="lab", exposure=0.8, props=[{"kind": "lab", "at": [0, 0, 0]}],
       cast=[at("scientist", -4.8, -2.2, (-5.3, -3), "Interact", 0), at("scientist", 3.5, -2.2, (3.5, -3), "Counter_Idle", 0),
             at("scientist", -4.2, -7.2, (-4.5, -8), "Interact", 0), at("scientist", 6.5, -6, (3.5, -8), "Idle_Talking", 0), at("exec", 0, -5.5, (-4, -3), "Idle_FoldArms", 0)]),
  dict(set="studio", camera=[[-1.5, 1.8, 5], [-1, 1.5, -8]], mood="night", props=[{"kind": "vault_yard", "at": [0, 0, 0]}],
       cast=[at("scientist", 3.0, -4.2, (1.5, -3), "OverhandThrow", 0), at("exec", -0.4, -4.6, (1.5, -3), "Idle_FoldArms", 0),
             at("scientist", -4, -12.8, (-4, -14.4), "Walk_Carry", 0)]),
  # Everyone who can't pay is sent down into the Guild's old mine tunnels. The Crown and the
  # Kettle are never seen in one shot: there is no opening between them, only sealed ladders.
  dict(set="studio", camera=[[1.6, 2.0, 3.6], [-0.2, 1.1, -5]], mood="mine", exposure=1.4, fill=1.0,
       props=[{"kind": "mine", "at": [0, 0, 0]}, light(0, 2.8, 1.0, AMBER, 2.0, 8), light(0, 2.8, -5, AMBER, 2.0, 8)],
       cast=[at(who, x, z, (x, -20), pose, 0, scale) | {"walk": 2.5} for who, x, z, pose, scale in
             (("father", -0.9, -0.5, "Walk_Carry", 1.0), ("mother", 0.2, -1.6, "Walk", 1.0), ("child", 0.9, -1.2, "Walk", 0.6),
              ("miner", -0.3, -4.0, "Walk_Carry", 1.0), ("guild", 1.0, -6.0, "Walk", 1.0))]),
  dict(set="studio", camera=[[5, 1.7, 40], [0, 60, -150]], mood="crown", props=[{"kind": "crown", "at": [0, 0, 0]}] +
       [{"kind": "drone", "at": [x, 22, z], "color": "#ffffff", "move": [0, 0, -2]} for x, z in ((-8, 0), (6, -20), (-2, -45))],
       cast=[at("exec", 2, 30, (2, 0), "Walk", 0.35), at("mother", -3.5, 26, (-3.5, 40), "Walk", 0.35), at("father", -2.6, 25.6, (-2.6, 40), "Walk", 0.35),
             at("scientist", 4.5, 22, (4.5, 0), "Walk", 0.35)]),
  # The Kettle and its sealed ladders, shot on the real Kettle Street.
  dict(set="street", camera=[[0, 3, 8], [-44, 25, -24]], cast=[]),
  dict(set="street", camera=[[-3.5, 1.6, 41], [-7, 3.6, 46.2]], cast=[]),
  # The Helix advert, on a TV: a warm home, cars driving, an arm moving, Overclock.
  dict(set="studio", camera=[[2.2, 1.55, 0.9], [-0.5, 0.9, -2.6]], mood="day", overlay="tv", props=[{"kind": "home", "at": [0, 0, 0]}],
       cast=[at("father", -1.6, -1.2, (0, -2.4), "Yes", 0), at("mother", 1.4, -1.4, (0, -2.4), "Idle_Talking", 0),
             at("child", 0.2, -2.4, (0, -3.4), "Celebration", 0, 0.6), at("child", -0.5, -2.3, (0, -3.4), "Dance", 0, 0.55)]),
  dict(set="studio", camera=[[16, 3, 20], [0, 1, -20]], mood="crown", overlay="tv", cast=[], props=[{"kind": "crown", "at": [0, 0, 0]}] + CROWN_TRAFFIC),
  # The father's daughter sits up high on his prosthetic right hand.
  dict(set="studio", camera=[[1.3, 1.75, 2.3], [1.55, 1.7, 0.4]], mood="day", overlay="tv", exposure=0.75,
       props=[{"kind": "home", "at": [0, 0, 0]}],
       cast=[at("father", 2.0, 0.4, (1.7, 4), "Idle", 0) | {"arm": [[-0.9, 0.15, 0.4], [-0.15, 1.0, 0.2]]},
             sit("child_girl", 1.45, 0.45, (1.3, 4), seat=1.82, pose="Sitting_Talking", scale=0.55)]),
  dict(set="studio", camera=[[10, 2.2, 26], [0, 5, 0]], mood="crown", overlay="tv",
       props=[{"kind": "crown", "at": [0, 0, 0]}, {"kind": "logo", "at": [0, 12, -10]},
              {"kind": "sign", "at": [8.6, 1.35, 23.5], "text": "Road deaths down 93% since Overclock.*\n*Excludes faults.", "color": "#304050", "size": 0.0012}] + CROWN_TRAFFIC,
       cast=[at("warden_white", 9, 8, (7, 12), "Yes", 0.35), at("warden_white", 10.5, 8.5, (7.6, 12.6), "Idle", 0.35),
             at("child", 7, 12, (9, 8), "Celebration", 0.35, 0.6), at("child", 7.6, 12.6, (10.5, 8.5), "Celebration", 0.35, 0.55)]),
  # Overclock: cameras, drones, everything with a red light in it.
  dict(set="studio", camera=[[3.1, 6.85, 7.1], [2.2, 6.1, 6]], mood="kettle", cast=[],
       props=[{"kind": "kettle", "at": [0, 0, 0]}, {"kind": "traffic_camera", "at": [2, 0, 6]}, light(3.0, 7.0, 7.0, "#c8d0ff", 0.5, 3)]),
  dict(set="studio", camera=[[-2.0, 2.2, 8.5], [0.3, 3.9, -1]], mood="kettle", cast=[],
       props=[{"kind": "kettle", "at": [0, 0, 0]}, light(0, 6, 5, "#d0d8ff", 2.0, 9)] +
             [{"kind": "drone", "at": [x, 4.0 + abs(x) * 0.25, 2.5 - abs(x)], "color": "#ff1020", "body": "#5a6070", "scale": 1.6, "move": [0, 0, -0.3]} for x in (-4, -2, 0, 2, 4)] + KETTLE_TRAFFIC),
  # A car, a Warden and a woman's arm, side by side, each switched to red.
  dict(set="studio", camera=[[-0.2, 1.6, 4.5], [0, 1.35, 1.2]], mood="kettle",
       props=[{"kind": "kettle", "at": [0, 0, 0]}, car(-2.7, 0.6, 1.0, yaw=145, paint="#5a5a66", neon="#ff1020"),
              red_light(1.75, 1.72, 1.6), red_light(1.63, 1.72, 1.6),
              light(0.3, 2.6, 3.6, "#c8d0ff", 1.2, 7), light(-2.2, 1.8, 3.0, "#ffffff", 1.2, 4), light(2.2, 2.2, 2.8, "#ffffff", 0.8, 4)],
       cast=[at("mother", -0.2, 2.2, (0.1, 6), "Surprise", 0) | {"implant": ["arm", "#ff1020"], "arm": [[-0.85, 0.1, 0.5], [-0.05, 1.0, 0.35]]},
             at("warden_white", 1.7, 1.4, (0.3, 6), "Idle", 0)]),
  # Kettle Circuit, nine years ago.
  dict(set="circuit", camera=[[53.6, 2.5, -10.9], [52.2, 1.1, -12.7]], mood="night",
       cast=[at("sol", 53.0, -12.6, (54.6, -10.4), "Idle_Talking", 0), sit("jax", 51.7, -12.6, (53, -12.6), seat=0.9, scale=0.75)],
       props=[{"kind": "pit_desk", "at": [53, 0, -13.6], "yaw": 180}, {"kind": "box", "at": [51.7, 0.45, -12.6], "size": [0.6, 0.9, 0.6], "color": "#5a4a30"},
              car(54, 0.6, -5, paint=GOLD), PIT_ROW | {"at": [44, 0, -16]},
              light(54.2, 2.2, -11.0, "#ffd8a8", 2.0, 4)] + CIRCUIT_NIGHT),
  dict(set="circuit", camera=[[55.7, 1.6, -3.2], [53.9, 1.05, -5]], mood="night",
       cast=[sit("corin", 54, -5, (60, -5), seat=0.55, pose="Driving")],
       props=[{"kind": "cockpit", "at": [54, 0, -5], "yaw": 90, "color": "#9a7410", "number": "9"}, car(62, 0.6, -5, paint="#9a2b2b"),
              light(55.6, 2.2, -3.8, "#ffd8a8", 2.0, 4)] + CIRCUIT_NIGHT),
  dict(set="circuit", camera=[[72, 1.2, 8], [58, 0.8, -2]], mood="night", cast=[],
       props=[car(48 + i * 4.5, 0.6, (-1) ** i * 1.5, yaw=90 + (i % 3 - 1) * 25, paint=GOLD if i == 4 else p, neon="#ff1020", roll=12 if i in (3, 4) else 0)
              for i, p in enumerate(["#9a2b2b", "#2b4f9a", "#3b3b3f", "#5d2b8a", GOLD, "#2b8a5d", "#8a7a2b", "#2b2b8a", "#8a2b6a"])] +
             [{"kind": "sparks", "at": [61.5, 0.8, 0], "color": "#ffd080"}, {"kind": "sparks", "at": [66, 0.6, 1], "color": "#ffb060"}] +
             [{"kind": "box", "at": [62 + i * 0.6, 1.4 + i * 0.4, -0.5 + i * 0.3], "size": [0.4, 0.05, 0.2], "color": "#202024", "roll": i * 30} for i in range(5)] + CIRCUIT_NIGHT),
  dict(set="circuit", camera=[[48, 2.0, 0.5], [54, 1.0, -10]], mood="night",
       cast=[at("marshal", 49, -7, (54, -10), "Sprint", 0), at("marshal", 58, -6, (55, -10), "Sprint", 0),
             at("jax", 50.5, -3.2, (54, -10), "Climb_Idle", 0, 0.75), at("rook", 50.2, -2.4, (50.5, -3.2), "Push", 0, 0.75)],
       props=[{"kind": "crash_pile", "at": [54, 0, -11]}, {"kind": "fence", "at": [50, 0, -4], "length": 14},
              {"kind": "box", "at": [52, 0.05, -6], "size": [0.22, 0.06, 0.08], "color": "#151518"},
              {"kind": "sign", "at": [57, 2.2, -9], "text": "Helix says a software fault has been corrected.", "color": "#e8e8ec", "size": 0.0025}] + CIRCUIT_NIGHT),
  dict(set="studio", camera=[[0.6, 1.6, -1.6], [0.8, 0.75, -5.6]], mood="kettle",
       props=[{"kind": "backstreet", "at": [0, 0, 0]}, {"kind": "sparks", "at": [0.6, 0.6, -5.5], "color": "#ffd080"}, light(0.4, 1.8, -3.8, AMBER, 1.5, 4)],
       cast=[at("jax", 1.4, -5.4, (0.3, -5.6), "Fixing_Kneeling", 0, 0.88)]),
  dict(camera=None, cast=[], lines=[{"speaker": "TITLE", "text": "ARC//DRIVE"}, {"speaker": "SUBTITLE", "text": "Episode 1 · Clean Lines"}]),
]
FIRST_LIGHT = [
  dict(camera=[[-1.5, 4.2, -3.8], [2, 1.2, -14]], lights="lamp", core="dark", cameras="white", cast=[at("jax", 6.4, -11, CORE, "Counter_Idle")]),
  dict(camera=[[6.0, 2.6, -12.3], [7.6, 2.5, -10.8]], lights="lamp", core="dark", cameras="white", exposure=0.7, cast=[at("jax", 6.4, -10.4, (7.6, -11), "Idle_Talking")],
       props=[light(7.4, 2.5, -10.9, MAGENTA, 1.5, 2)]),
  dict(camera=[[5.0, 1.8, -8.6], [6.8, 1.1, -10.0]], lights="lamp", core="dark", cameras="white", exposure=0.8, cast=[sit("jax", 6.2, -10.3, (7.1, -9.6), seat=0.65, floor=F, pose="Sitting_Talking")],
       props=[stool(6.2, -10.3), light(7.2, 1.3, -9.3, AMBER, 1.0, 2.0)]),
  dict(camera=[[5.6, 1.7, -8.6], [7.0, 1.1, -9.9]], lights="lamp", core="dark", cameras="white", exposure=0.4, cast=[sit("jax", 6.2, -10.3, (7.1, -9.6), seat=0.65, floor=F)],
       props=[stool(6.2, -10.3), light(7.2, 1.3, -9.3, AMBER, 2.0, 2.5), {"kind": "fire", "at": [7.1, 1.1, -9.6], "size": 0.2}]),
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
  # Present day.
  dict(camera=[[-2.6, 12.0, -7.4], [3, 11.6, 6]], cast=[at("jax", -0.5, -4.6, (8, 30), "GroundSit_Idle", ROOF)], cameras="white"),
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
  # The pit lane after the Qualifier: Jax's scruffy bay, and Helix bay 01 at the end of the row.
  dict(set="circuit", camera=[[10.6, 1.6, -7.0], [9.6, 1.3, -13.2]], mood="night",
       cast=[at("jax", 8, -13.2, (12, -12), "Idle", 0), at("nova", 12.8, -11.6, (8.6, -13), "Walk", 0) | {"walk": 1.6}],
       props=[PIT_ROW, car(8, 0.6, -15.0, yaw=180), {"kind": "tyres", "at": [6.2, 0, -14.2]}, {"kind": "helmet", "at": [6.2, 0.93, -14.2], "yaw": 40},
              car(15, 0.6, -10.5, paint=WHITE, neon="#ff40b0"), rain(10, -12, 24)]),
  dict(set="circuit", camera=[[35, 1.65, -9.2], [29, 1.35, -12.6]], mood="night",
       cast=[at("exec", 31.3, -14.0, (27, -12.4), "Interact", 0), at("nova", 26.5, -12.4, (33.5, -11.6), "Walk", 0)],
       props=[PIT_ROW, {"kind": "box", "at": [30.95, 1.2, -13.75], "size": [0.26, 0.02, 0.18], "color": "#80c8ff", "energy": 1.5},
              car(26, 0.6, -8.5, paint=WHITE, neon="#ff40b0"), rain(30, -12, 24)]),
  # The garage, the next night.
  dict(camera=[[0.5, 2.6, -4.6], [3.5, 1.0, -11]], lights="lamp",
       cast=[at("jax", -1.4, -9.6, (-3, -11), "Fixing_Kneeling"), at("rook", 6.4, -11.3, (7.1, -11.3), "Counter_Idle")],
       props=[{"kind": "box", "at": [7.0, 1.12, -11.5], "size": [0.18, 0.22, 0.18], "color": "#8a6a2a"},
              {"kind": "sign", "at": [6.88, 1.32, -11.5], "text": "RENT", "color": "#ffd080", "size": 0.003},
              {"kind": "box", "at": [6.95, 1.02, -11.05], "size": [0.12, 0.01, 0.06], "color": "#d8c070"},
              {"kind": "box", "at": [7.05, 1.025, -10.95], "size": [0.12, 0.01, 0.06], "color": "#d8c070"}]),
  dict(camera=[[-5.0, 1.7, -12.0], [-8.6, 1.5, -15]], lights="lamp", door="open",
       cast=[at("marr", -8.8, -15, (-5, -12), "Idle_FoldArms", 0.3), at("jax", -5.4, -14.6, (-8.8, -15), "Idle")],
       props=[light(-8.2, 2.2, -14.4, AMBER, 2.5, 4), rain(-9.8, -15, 2.4, 4.5)]),
  dict(camera=[[4, 1.8, -8], [6.7, 1.3, -10.2]], lights="lamp", core="bright",
       cast=[at("marr", 6.1, -9.0, CORE, "Idle"), at("jax", 6.3, -11.4, CORE, "Idle_Talking")],
       props=[{"kind": "box", "at": [6.95, 1.03, -10.75], "size": [0.4, 0.03, 0.3], "color": "#7a7468", "yaw": 20}]),
  dict(camera=[[4.4, 1.75, -10.4], [6.1, 1.6, -9.4]], lights="lamp",
       cast=[at("marr", 6.1, -9.0, (6.3, -11.4), "Idle_FoldArms"), at("jax", 6.3, -11.4, (6.1, -9.0), "Idle_Talking")]),
  dict(camera=[[-5.5, 1.6, -14.8], [-5.5, 1.3, -17.15]], lights="lamp", screen="overclock", cast=[], props=[light(-5.5, 1.4, -16.4, MAGENTA, 3, 4)]),
  dict(camera=[[-2.0, 2.4, -17.2], [-5.8, 1.3, -13.2]], lights="lamp", screen="overclock",
       cast=[at("jax", -5.5, -14.6, (-5.5, -17)), at("rook", -3.8, -13.4, (-5.5, -17), "Idle_FoldArms"), at("marr", -7.3, -12.3, (-5.5, -17), "Idle")],
       props=[light(-5.5, 1.4, -16.4, MAGENTA, 3, 6), {"kind": "box", "at": [-3.45, 0.95, -13.2], "size": [0.05, 0.05, 0.55], "color": "#9a9aa0", "pitch": 60}]),
  dict(camera=[[-5.4, 1.7, -15.9], [-5.5, 1.6, -14.5]], lights="off", screen="overclock",
       cast=[at("jax", -5.5, -14.5, (-5.5, -17), "Idle_Talking")], props=[light(-6.3, 1.7, -15.4, MAGENTA, 2, 2), light(-4.7, 1.7, -15.4, CYAN, 2, 2)]),
  dict(camera=[[-5.5, 1.5, -15.4], [-5.5, 1.3, -17.15]], lights="lamp", screen="off", cast=[]),
  dict(camera=[[-5.0, 1.7, -12.0], [-8.6, 1.5, -15]], lights="lamp", door="open",
       cast=[at("marr", -8.8, -15, (-12, -15), "Walk", 0.3) | {"walk": 1.2}, at("jax", -5.4, -14.6, (-8.5, -15)), at("rook", -4.2, -14.0, (-8.5, -15), "Idle_FoldArms")],
       props=[light(-8.2, 2.2, -14.4, AMBER, 2.5, 4), rain(-9.8, -15, 2.4, 4.5)]),
 ],
 # Jax and Rook uncover Mark One at the back of the garage, then the suit test.
 "suit_intro": [
  dict(camera=[[0.2, 1.75, -12.4], [2.4, 1.3, -16]], lights="lamp", hide=SUIT_NODES,
       cast=[at("jax", 2.3, -15.7, (1.5, -16.6), "Interact"), at("rook", 4.4, -13.2, (2.6, -15.4), "Walk_Carry") | {"walk": 1.0}],
       props=[MARK_ONE | {"tarp": "on"}]),
  dict(camera=[[0.7, 1.8, -13.9], [1.8, 1.35, -16.6]], lights="lamp", hide=SUIT_NODES,
       cast=[at("jax", 0.2, -16.0, (1.5, -16.4), "Idle")],
       props=[MARK_ONE, {"kind": "smoke", "at": [1.5, 1.8, -16.2], "size": 0.4, "color": "#bbb5a8"}]),
  dict(camera=[[1.5, 1.7, -12.3], [1.5, 1.5, -16]], lights="lamp", hide=SUIT_NODES,
       cast=[at("jax", 0.3, -15.4, (2.8, -15.4), "Idle_Talking"), at("rook", 2.8, -15.4, (0.3, -15.4), "Idle_FoldArms")], props=[MARK_ONE]),
  dict(camera=[[2.6, 1.7, -13.8], [2.6, 1.4, -16.3]], lights="lamp", core="bright", hide=SUIT_NODES,
       cast=[at("jax", 3.0, -15.9, (1.5, -16.6), "Idle_Torch"), at("rook", 4.6, -14.4, (3, -15.9), "Idle")],
       props=[MARK_ONE, {"kind": "box", "at": [2.65, 1.45, -16.15], "size": [0.14, 0.14, 0.14], "color": CYAN, "energy": 5.0},
              light(2.6, 1.5, -15.9, CYAN, 3, 4), {"kind": "box", "at": [4.35, 0.95, -14.25], "size": [0.15, 0.45, 0.15], "color": "#c02020"}]),
  dict(camera=[[2.0, 1.8, -6.6], [1.5, 1.3, -13.6]], hide=SUIT_NODES,
       cast=[at("jax_suit", 1.5, -13.6, (1.5, -10), "Idle"), at("rook", 4.8, -12.6, (1.5, -13.6), "Idle_Talking")],
       props=[{"kind": "dummy", "at": [x, F, z], "yaw": 180} for x, z in ((-0.2, -10.6), (2.3, -10.0), (4.4, -11.0))] + [light(1.5, 1.5, -12.8, CYAN, 2.5, 4)]),
  dict(camera=None, cast=[]),
 ],
 "ambush": [
  dict(camera=[[-4.9, 1.4, -10.2], [-6.5, 0.8, -8.5]], lights="lamp", exposure=1.35, fill=1.2, hide=["Garage/ShutterRolled"],
       cast=[at("jax", -7.0, -8.4, (-7, -12), "GroundSit_Idle"), at("rook", -6.1, -8.5, (-6, -12), "GroundSit_Idle")],
       props=[{"kind": "shutter", "at": [0, F, -4.05]}, {"kind": "tyres", "at": [-7.2, F, -7.7]}, {"kind": "tyres", "at": [-5.9, F, -7.75]},
              {"kind": "box", "at": [-6.55, 0.38, -8.6], "size": [0.12, 0.15, 0.12], "color": "#e8e0d0"}]),
  dict(camera=[[2, 2.6, -14], [-6, 1, -8]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("jax", -6.5, -9, (0, -4), "Idle_LookAround"), at("rook", -5.6, -9.3, (0, -4), "Surprise")],
       props=[{"kind": "shutter", "at": [0, F, -4.05]}, light(-6, 2.2, -10.5, CYAN, 1.5, 5)]),
  dict(camera=[[6.5, 1.6, 9], [0, 1.4, 1]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("vey", 1.5, 2.5, (0, -4), "Drink", 0.15)] + TROOPERS_STREET,
       props=[{"kind": "shutter", "at": [0, F, -4.05]}, {"kind": "van", "at": [-1, 0.15, -1.2]}]),
  # Front, side and roof at once: the cut line on the shutter, torchlight at the side door, the hatch.
  dict(camera=[[-6.6, 1.8, -13.6], [3, 2.4, -8]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("jax", -1, -10, (0, -4), "Idle_Shield"), at("rook", 1.1, -10.5, (0, -4), "Surprise")],
       props=[{"kind": "shutter", "at": [0, F, -4.05], "cutting": True}, light(-8.6, 1.5, -15, "#ffffff", 4, 6),
              {"kind": "box", "at": [7.1, 5.33, -16.65], "size": [1.3, 0.03, 0.05], "color": "#ffffff", "energy": 4.0}, light(7.1, 5.0, -17, "#ffffff", 2, 4)]),
  dict(camera=[[1.5, 2.0, -8.0], [-5, 1.2, -10.5]], lights="blackout", door="open", hide=["Garage/ShutterRolled"],
       cast=[at("vey", -1.8, -6.8, (-6, -10), "Idle"), at("trooper", -4.0, -8.3, (-2, -6), "Hit_Head"), at("trooper", -6.4, -11, (-7.7, -11), "Push"), at("rook", -7.2, -11, (0, -11), "Hit_Chest")],
       props=[{"kind": "shutter", "at": [0, F, -4.05], "hole": True}, light(0, 1.5, -5, "#ffb070", 3, 6), {"kind": "sparks", "at": [-4.0, 1.7, -8.1], "color": MAGENTA}] +
             [{"kind": "box", "at": [-6.6 + i * 0.3, 0.33, -10.2 - (i % 3) * 0.4], "size": [0.05, 0.04, 0.35], "color": "#8a8a90", "yaw": i * 40} for i in range(6)]),
  dict(camera=[[2.0, 1.7, -13.4], [3.4, 1.65, -15.8]], lights="blackout", hide=["Garage/ShutterRolled", "Garage/SuitStencil"],
       cast=[at("vey", 3.4, -15.8, (1.0, -12.2), "Idle_Talking"), at("jax", 1.0, -12.2, (3.4, -15.8), "Idle_Shield")],
       props=[light(3.8, 0.5, -16.6, CYAN, 3, 3)]),
  dict(camera=[[0.6, 1.7, -12.8], [1.5, 1.3, -16.3]], lights="blackout", hide=["Garage/ShutterRolled"] + SUIT_NODES,
       cast=[at("jax", 1.4, -15.2, (1.8, -10), "Idle_LookAround")], props=[MARK_ONE | {"at": [1.5, F, -16.9], "tarp": "half"}, light(3.8, 0.6, -16.4, CYAN, 3, 5)]),
  dict(camera=[[0.8, 0.9, -8.2], [1.5, 1.6, -15.6]], lights="blackout", hide=["Garage/ShutterRolled"] + SUIT_NODES,
       cast=[at("jax_suit", 1.5, -15.6, (0, -6), "Idle_Shield"), at("vey", 6.2, -11.2, (7, -11.2), "Interact")] +
            [at("trooper", x, z, (1.5, -15.6), "Pistol_Aim_Neutral") for x, z in ((-2.4, -11.0), (3.2, -11.4), (-1.0, -12.6))],
       props=[light(1.5, 1.4, -14.5, CYAN, 4, 7), {"kind": "box", "at": [2.7, 0.36, -16.4], "size": [1.3, 0.12, 0.9], "color": "#1e2e24", "yaw": 20},
              {"kind": "box", "at": [6.9, 1.07, -11.2], "size": [0.08, 0.11, 0.08], "color": "#f0ece4"}]),
  dict(camera=[[-6.5, 1.8, -4.8], [-1, 1.3, -7.5]], lights="blackout", hide=["Garage/ShutterRolled", "Garage/Tarp", "Garage/SuitFrame"],
       cast=[at("jax_suit", -4.5, -6.8, (1, -7), "Idle_Shield"), at("rook", -6.6, -8.4, (0, -8.4), "GroundSit_Idle"), at("vey", 1.8, -6.8, (-4.5, -6.8), "Idle_FoldArms")] +
            [at("trooper", x, z, (-4.5, -6.8), "Pistol_Aim_Neutral") for x, z in ((0.0, -6.0), (0.6, -8.0))],
       props=[light(-4.2, 1.4, -6.6, CYAN, 3, 6)]),
  dict(camera=[[-2.7, 1.75, -6.3], [-4.5, 1.6, -6.9]], lights="blackout", hide=["Garage/ShutterRolled", "Garage/Tarp", "Garage/SuitFrame"],
       cast=[at("jax_suit", -4.5, -6.8, (1, -7), "Idle_Shield"), at("rook", -6.6, -8.4, (0, -8.4), "GroundSit_Idle")],
       props=[light(-4.0, 1.5, -6.6, CYAN, 1.0, 4), light(-2.3, 1.7, -5.0, MAGENTA, 2, 4), light(-2.5, 1.7, -8.8, MAGENTA, 2, 4)]),
  dict(camera=None, cast=[]),
 ],
 "ending": [
  dict(camera=[[1.8, 1.7, -7.4], [-1, 1, -10]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("vey", -1.6, -10, (2, -10), "GroundSit_Idle"), at("jax_suit", 0.6, -10.2, (-1.6, -10), "Idle_Tired")],
       props=[{"kind": "debris", "at": [0, F, -8]}, light(0, 2, -9, "#ffb070", 2, 6), light(-0.8, 1.2, -9.4, "#ffb070", 1.5, 3),
              {"kind": "box", "at": [0.5, 0.42, -8.7], "size": [0.22, 0.22, 0.9], "color": "#3a3a40", "yaw": 30},
              {"kind": "box", "at": [-0.9, 0.31, -9.5], "size": [1.2, 0.01, 0.9], "color": "#1a0808"},
              {"kind": "sparks", "at": [-2.2, 2.2, -9.6], "color": "#ffd080"}, {"kind": "smoke", "at": [-0.5, 0.4, -7], "color": "#555555"}]),
  dict(camera=[[0.4, 1.2, -9.0], [-1.6, 0.9, -10]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("vey", -1.6, -10, (2, -10), "GroundSit_Idle")], props=[light(-1.0, 1.2, -10, MAGENTA, 2, 2.5), {"kind": "sparks", "at": [-1.5, 1.05, -9.9], "color": MAGENTA}]),
  dict(camera=[[-4.8, 1.4, -14.2], [-6.6, 0.8, -11.4]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("rook", -7.0, -11.5, (0, -11.5), "GroundSit_Idle"), at("jax_suit", -5.8, -11.3, (-7, -11.5), "Crouch_Idle")],
       props=[light(-4.5, 1.6, -10.5, CYAN, 2, 5)]),
  dict(camera=[[-4.0, 1.6, -15.2], [-5.5, 1.35, -17.1]], lights="blackout", hide=["Garage/ShutterRolled"], screen_text="02:51  SHUTTER  OPENED\nCODE ACCEPTED",
       cast=[at("jax_suit", -6.4, -15.0, (-5.5, -17))]),
  dict(camera=[[-0.8, 1.8, -8.5], [2.5, 1.4, 4]], mood="dawn", hide=["Garage/ShutterRolled"],
       cast=[at("jax_suit", 0, -4.7, (3, 5), "Idle_Tired"), at("rook", 1.5, 6, (20, 6), "Walk", 0.15) | {"walk": 3.0}],
       props=[{"kind": "debris", "at": [0, F, -7]}, light(16, 2.5, 8, "#ff2020", 4, 14), light(19, 2.5, 8, "#2050ff", 4, 14)]),
  dict(camera=[[10.7, 1.75, 9.3], [10, 1.55, 10]], mood="dawn",
       cast=[at("rook", 10, 10, (10.7, 9.3), "Idle_TalkingPhone", 0.15)], props=[light(10.3, 1.5, 9.6, MAGENTA, 0.8, 1.0)]),
  dict(camera=[[4.2, 1.7, -8.6], [6.4, 1.4, -10.4]], mood="dawn", lights="off", hide=["Garage/ShutterRolled"],
       cast=[at("jax", 6.2, -10.3, (4, -8), "Idle_Torch")], props=[light(5.5, 1.5, -9.4, CYAN, 2, 4), MARK_ONE | {"at": [5.4, F, -11.6], "yaw": 20}]),
  # Hex on the transmitter tower under the tunnel roof, looking down at the garage's cyan glow.
  dict(camera=[[-23.6, 46.8, -35.8], [-11, 23, -22.5]],
       cast=[at("hex", -22, -34, (0, -6), "Crouch_Idle", 44.15)],
       props=[{"kind": "box", "at": [0, 1.5, -1.5], "size": [0.6, 0.6, 0.6], "color": CYAN, "energy": 6.0}, light(0, 2, -1.5, CYAN, 4, 10)]),
  dict(camera=None, cast=[]),
  # Next time.
  dict(camera=[[1, 3, 18], [1, 3.5, 3]], lights="blackout", auto=3.0, cast=[], props=[{"kind": "signals", "at": [-20, 0.15, 3], "count": 8, "spacing": 5}]),
  dict(exposure=0.45, camera=[[-15.8, 1.7, 13.8], [-14, 1.3, 17]], auto=3.0,
       cast=[at("rook", -14, 16.4, (-14, 18), "Idle_LookAround", 0.15), at("kade", -14, 18.2, (-14, 16.4), "Idle", 0.15)],
       props=[{"kind": "market_stall", "at": [-14, 0.15, 17.4], "yaw": 180}, {"kind": "box", "at": [-14, 1.05, 16.85], "size": [0.3, 0.15, 0.2], "color": "#8a7a5a"}]),
  dict(camera=[[7.6, 0.5, 6.8], [6, 0.8, 5]], lights="blackout", cast=[at("hex", 6, 5, (9, 9), "Crouch_Idle", 0.15)], props=[light(6.3, 1.2, 5.6, MAGENTA, 1.5, 2)]),
 ],

 # Act 2. The new places from story/places.json are used as sets, as "place:<id>".
 "a2_static": [
  dict(camera=[[3, 4.5, 9], [0.5, 1.4, -4]], hide=["Garage/ShutterRolled"], cast=[],
       props=[{"kind": "shutter", "at": [0, F, -4.05], "open": 0.0}, light(2.2, 1.3, -3.6, CYAN, 2, 2)]),
  dict(camera=[[6.0, 2.6, -12.3], [7.6, 2.5, -10.8]], lights="lamp", exposure=0.7, cast=[at("jax", 6.4, -10.4, (7.6, -11), "Idle_Talking")]),
  dict(camera=[[-5.0, 1.7, -12.0], [-8.6, 1.5, -15]], lights="lamp", door="open",
       cast=[at("rook", -8.7, -15, (-5, -12), "Idle_Talking"), at("jax", -5.4, -14.6, (-8.7, -15), "Idle")], props=[light(-8.2, 2.2, -14.4, AMBER, 2.5, 4)]),
  dict(camera=[[-7.7, 1.72, -14.4], [-8.7, 1.62, -15]], lights="lamp", door="open", cast=[at("rook", -8.7, -15, (-5.4, -14.6), "Idle")]),
  dict(camera=[[-6.0, 2.2, -12.4], [-7.2, 1.4, -14.8]], lights="lamp", door="open",
       cast=[at("rook", -8.7, -15, (-5.4, -14.6), "Idle_Talking"), at("jax", -5.4, -14.6, (-8.7, -15), "Idle")]),
  dict(camera=[[-14, 2.2, 10], [10, 4, 8]], cast=[],
       props=[{"kind": "big_screen", "at": [14, 7, 19.5], "yaw": 180, "text": "JAX VARELA"}, {"kind": "signals", "at": [-20, 0.15, 15.5], "count": 8, "spacing": 5}]),
  dict(camera=[[1.5, 1.7, -9.5], [0.5, 1.5, -4]], lights="lamp", exposure=1.35, fill=1.2, hide=["Garage/ShutterRolled"],
       cast=[at("jax", 0.5, -5.2, (3, 8), "Idle")], props=[{"kind": "shutter", "at": [0, F, -4.05], "open": 0.55}]),
 ],
 "a2_market": [
  dict(set="place:lantern_market", camera=[[2.5, 1.7, -11.5], [0, 1.5, -16.6]],
       cast=[at("kade", 0, -16.6, (0, -13), "Idle_Talking", 0), at("jax", 0.6, -13.4, (0, -16.6), "Idle", 0)]),
  dict(set="place:lantern_market", camera=[[0.9, 1.65, -14.9], [0, 1.55, -16.6]],
       cast=[at("kade", 0, -16.6, (0.6, -13.4), "Idle_Talking", 0), at("jax", 0.6, -13.4, (0, -16.6), "Idle", 0)]),
  dict(camera=[[-1, 1.7, 1.5], [-4.4, 1.3, -3]], cast=[at("rook", -5, -3.4, (0, 4), "Idle_FoldArms", 0.15), at("jax", -2.5, -1.5, (-5, -3.4), "Idle", 0.15)]),
  dict(camera=[[-4.2, 1.75, -2.3], [-5, 1.6, -3.4]], cast=[at("rook", -5, -3.4, (-2.5, -1.5), "Idle_Talking", 0.15)]),
  dict(camera=[[-2.0, 1.8, 0.2], [-4, 1.3, -2.6]], cast=[at("rook", -5, -3.4, (-2.5, -1.5), "Idle_Talking", 0.15), at("jax", -2.5, -1.5, (-5, -3.4), "Idle_Talking", 0.15)]),
  dict(camera=[[6, 4, 10], [-3.5, 1.2, -2.5]], cast=[at("rook", -4.4, -3.0, (-6, -4.5), "Interact", 0.15), at("jax", -2.8, -2.2, (-4.4, -3), "Idle", 0.15)]),
 ],
 "a2_dex": [
  dict(set="place:hospital_act2", camera=[[0.0, 1.7, -7.6], [2.2, 0.9, -10.5]], mood="",
       cast=[at("dex", 2.2, -10.8, (0, -8), "GroundSit_Idle", 0.6), at("jax", 0.4, -8.6, (2.2, -10.8), "Idle", 0)]),
  dict(set="place:hospital_act2", camera=[[3.6, 1.6, -8.2], [1.6, 1.2, -10]],
       cast=[at("dex", 2.2, -10.8, (0.4, -8.6), "GroundSit_Idle", 0.6), at("jax", 0.4, -8.6, (2.2, -10.8), "Idle_Talking", 0)]),
  dict(set="place:hospital_act2", camera=[[-0.6, 1.7, -7.4], [1.4, 1.2, -10.2]],
       cast=[at("dex", 2.2, -10.8, (0.8, -9.4), "GroundSit_Idle", 0.6), at("exec", 0.8, -9.4, (2.2, -10.8), "Idle_Talking", 0), at("jax", -0.4, -7.8, (2.2, -10.8), "Idle", 0)],
       props=[{"kind": "sign", "at": [1.1, 1.35, -9.7], "text": "HELIX PROSTHETICS  ·  FREE", "color": MAGENTA, "size": 0.003}]),
  dict(set="place:hospital_act2", camera=[[0.9, 1.7, -9.3], [0.4, 1.65, -8.6]],
       cast=[at("jax", 0.4, -8.6, (2.2, -10.8), "Idle", 0)], props=[light(1.0, 1.4, -9.6, MAGENTA, 1.2, 2)]),
  dict(set="place:hospital_act2", camera=[[-1.6, 1.6, -7.0], [2.4, 1.0, -10.4]],
       cast=[at("pip", 2.2, -10.8, (-1, -7), "GroundSit_Idle", 0.6), at("rook", 3.6, -8.6, (2.2, -10.8), "Sitting_Idle", 0.0), at("jax", -0.6, -7.6, (2.2, -10.8), "Idle", 0)]),
  dict(set="place:hospital_act2", camera=[[0, 1.7, -11.5], [0, 1.4, 10]],
       cast=[at("jax", 0, -6.5, (0, 10), "Walk", 0)],
       props=[{"kind": "sign", "at": [-4.85, 2.0, -2], "yaw": 90, "text": "HELIX MERCY.\nWE KEEP YOU MOVING.", "color": MAGENTA, "size": 0.006},
              {"kind": "sign", "at": [4.85, 2.0, 2], "yaw": -90, "text": "HELIX MERCY.\nWE KEEP YOU MOVING.", "color": MAGENTA, "size": 0.006}]),
 ],
 "a2_hex": [
  dict(set="circuit", camera=[[44, 1.7, 7], [52, 1.4, 10]], cast=[at("jax", 52, 11, (40, 11), "Walk", 0)],
       props=[{"kind": "fence", "at": [60, 1.0, 16.8], "length": 60}, {"kind": "signals", "at": [30, 0, 15], "count": 7, "spacing": 6}]),
  dict(set="circuit", camera=[[40, 1.6, 8], [62, 2.6, 13]], mood="night", cast=[],
       props=CIRCUIT_NIGHT + [{"kind": "fence", "at": [60, 1.0, 16.8], "length": 60}, {"kind": "signals", "at": [30, 0, 15], "count": 7, "spacing": 6}]),
  dict(set="circuit", camera=[[53, 2.0, 8.7], [44, 2.4, 13]], mood="night",
       cast=[at("jax", 50, 10, (42, 15), "Idle", 0), at("hex", 42, 15, (50, 10), "Crouch_Idle", 4.4)],
       props=CIRCUIT_NIGHT + [{"kind": "fence", "at": [60, 1.0, 16.8], "length": 60}, {"kind": "box", "at": [42, 2.2, 15], "size": [0.2, 4.4, 0.2], "color": "#2a2a30"},
              light(50, 3, 9, "#8090c0", 1.5, 6), light(42, 4.6, 15, MAGENTA, 1.0, 3)]),
  dict(set="circuit", camera=[[49.4, 1.7, 9.2], [47, 1.3, 10]], mood="night",
       cast=[at("hex", 47, 10, (50, 10), "Idle", 0)], props=CIRCUIT_NIGHT + [light(47.8, 1.8, 9, MAGENTA, 2, 3), light(49, 2.5, 9, "#8090c0", 1, 4)]),
  dict(set="circuit", camera=[[48.5, 2.4, 7.4], [48.5, 1.0, 10]], mood="night",
       cast=[at("hex", 47, 10, (50, 10), "Idle", 0), at("jax", 50, 10, (47, 10), "Idle_Talking", 0)],
       props=CIRCUIT_NIGHT + [light(47.5, 1.8, 9, MAGENTA, 1.5, 3), light(49.6, 1.8, 9, CYAN, 1.0, 3)]),
  dict(set="circuit", camera=[[51.6, 1.7, 8.8], [50, 0.8, 10]], mood="night",
       cast=[at("jax_suit", 50, 10, (47, 10), "Crouch_Idle", 0)], props=CIRCUIT_NIGHT + [light(50.4, 1.2, 9.2, CYAN, 3, 3)]),
 ],
 "a2_end": [
  dict(set="place:pit_garage", camera=[[16.6, 1.6, 0.6], [13.8, 0.9, -3.0]],
       cast=[at("nova", 13.4, -3.2, (15, 1), "GroundSit_Idle", 0), at("jax", 14.6, -0.8, (13.4, -3.2), "Idle", 0)],
       variants=[dict({"if": "flag:nova_stopped"}, cast=[at("nova", 13.4, -3.2, (15, 1), "GroundSit_Idle", 0), at("jax_suit", 14.6, -0.8, (13.4, -3.2), "Idle_Tired", 0)],
                      props=[{"kind": "fire", "at": [16.5, 0, -3.5]}, light(16, 1.2, -3, "#ff8030", 2, 5)]),
                 dict({"if": "flag:nova_exposed"}, cast=[at("nova", 13.4, -1.8, (0, 4), "Walk", 0), at("holloway", 14.4, -1.4, (0, 4), "Walk", 0), at("jax", 11.6, 1.2, (13.4, -1.8), "Idle", 0)],
                      props=[light(12, 2.5, 2, "#ff2020", 3, 8), light(16, 2.5, 2, "#2050ff", 3, 8)])]),
  dict(set="place:pit_garage", camera=[[15.4, 1.5, -1.6], [13.4, 0.9, -3.2]],
       cast=[at("nova", 13.4, -3.2, (14.6, -0.8), "GroundSit_Idle", 0), at("jax", 14.6, -0.8, (13.4, -3.2), "Idle_Talking", 0)],
       variants=[dict({"if": "flag:nova_stopped"}, cast=[at("nova", 13.4, -3.2, (14.6, -0.8), "GroundSit_Idle", 0), at("jax_suit", 14.6, -0.8, (13.4, -3.2), "Idle_Talking", 0)],
                      props=[{"kind": "fire", "at": [16.5, 0, -3.5]}]),
                 dict({"if": "flag:nova_exposed"}, camera=[[12.6, 1.7, 0.6], [14.2, 1.5, -1.6]],
                      cast=[at("holloway", 14.2, -1.6, (12.6, 0.6), "Idle_Talking", 0), at("nova", 13.2, -2.2, (0, 4), "Idle", 0)],
                      props=[light(12, 2.5, 2, "#ff2020", 3, 8), light(16, 2.5, 2, "#2050ff", 3, 8)])]),
  dict(set="place:pit_garage", camera=[[12.2, 1.7, 1.6], [14, 1.2, -2.6]],
       cast=[at("nova", 13.4, -3.2, (14.6, -0.8), "GroundSit_Idle", 0), at("jax", 14.6, -0.8, (13.4, -3.2), "Idle", 0)],
       variants=[dict({"if": "flag:nova_stopped"}, camera=[[10, 1.7, 3], [-2, 1.2, -1]], cast=[at("nova", 6, -1, (-20, 2), "Walk", 0)]),
                 dict({"if": "flag:nova_exposed"}, camera=[[13.6, 1.3, 0.2], [14.6, 1.0, -1.0]],
                      cast=[at("exec", 14.6, -1.2, (12, 2), "Idle", 0)], props=[{"kind": "box", "at": [14.82, 1.0, -1.05], "size": [0.06, 0.04, 0.04], "color": "#ff1a8c", "energy": 4.0}, light(12, 2.5, 2, "#ff2020", 3, 8)])]),
  dict(camera=[[-4.6, 1.7, -11.6], [-7.8, 1.5, -13.2]], mood="dawn", lights="lamp",
       cast=[at("jax", -7.0, -13.2, (-8, -13.2), "Interact")],
       props=[{"kind": "box", "at": [-7.9, 1.6, -13.2], "size": [0.05, 1.0, 1.4], "color": "#9a6a3a"},
              {"kind": "sign", "at": [-7.85, 1.75, -13.0], "yaw": 90, "text": "NOVA", "color": "#ff60a0", "size": 0.004},
              {"kind": "sign", "at": [-7.85, 1.45, -13.5], "yaw": 90, "text": "DOOR LOG 02:51", "color": "#202020", "size": 0.003}]),
  dict(set="place:hospital_act2", camera=[[-1.2, 1.7, -6.8], [2.2, 1.0, -10.2]],
       cast=[at("pip", 2.2, -10.8, (0, -8), "GroundSit_Idle", 0.6), at("doctor", 1.0, -10.0, (2.2, -10.8), "Idle_Talking", 0), at("rook", 3.9, -7.8, (2.2, -10.8), "Idle_FoldArms", 0)],
       props=[light(3, 2, -10, "#ff2040", 2.5, 6)]),
  dict(set="place:hospital_act2", camera=[[-1.0, 1.3, 0.2], [-3.8, 0.8, -2]],
       cast=[at("rook", -3.8, -2, (0, -2), "GroundSit_Idle", 0)], props=[light(-3.4, 0.8, -1.6, MAGENTA, 1.0, 2)]),
  dict(camera=[[4.4, 1.7, -8.6], [6.0, 1.55, -10.6]], lights="lamp", fill=0.6,
       cast=[at("rook", 6.3, -10.8, (4.4, -8.6), "Idle_TalkingPhone")],
       props=[{"kind": "sign", "at": [4.9, 1.95, -10.6], "text": "ROOK:  What do you need.\n\nOVERCLOCK:  Just the drawings, Rook.", "color": "#ffffff", "size": 0.0022},
              {"kind": "box", "at": [4.8, 1.95, -10.95], "size": [2.0, 0.75, 0.04], "color": "#08060a"},
              light(6.0, 1.6, -10.0, MAGENTA, 1.2, 2)]),
  dict(camera=STREET_VIEW, mood="dawn", cast=[],
       props=[car(-10, 0.75, 5, neon="#ff2020"), car(-2, 0.75, 5, paint=WHITE, neon="#ff2020"), car(6, 0.75, 5, neon="#ff2020"),
              car(14, 0.75, 11, yaw=-90, paint="#2b4f9a", neon="#ff2020"), car(4, 0.75, 11, yaw=-90, paint=WHITE, neon=MAGENTA)]),
  dict(camera=None, cast=[]),
  dict(set="place:kettle_crossing", camera=[[5.5, 2.2, 7], [-1, 1.2, -1]], auto=3.0,
       cast=[at("child", x, z, (-20, z), "Walk", 0, 0.6) for x, z in ((0.5, -0.5), (1.6, 0.4), (2.7, -0.2), (3.8, 0.6))],
       props=[{"kind": "box", "at": [-4.6, 1.7, -0.4], "size": [3.4, 2.4, 2.2], "color": "#eeeef2"},
              {"kind": "box", "at": [-2.4, 1.3, -0.4], "size": [1.2, 1.6, 2.1], "color": "#d8d8de"},
              {"kind": "box", "at": [-1.78, 1.25, -0.4], "size": [0.04, 0.3, 1.4], "color": MAGENTA, "energy": 5.0},
              {"kind": "box", "at": [-5.6, 0.4, 0.75], "size": [0.8, 0.8, 0.3], "color": "#101012"}, {"kind": "box", "at": [-2.4, 0.4, 0.75], "size": [0.8, 0.8, 0.3], "color": "#101012"},
              light(-1.2, 1.4, -0.4, MAGENTA, 3, 5), light(2, 3, 3, "#c0d0ff", 2, 8)]),
  dict(set="studio", camera=[[1.3, 1.5, 1.7], [-0.2, 1.1, -1.5]], mood="forge", auto=3.0, fill=0.6,
       cast=[at("jax", 0, 0, (1.3, 1.7), "Idle_Torch", 0)],
       props=[{"kind": "forge_hall", "at": [0, 0, 0]}] + [{"kind": "sigil", "at": [0.3, 1.2 + i * 0.12, 0.35], "radius": 0.12 + i * 0.05, "pitch": -70 + i * 25} for i in range(3)] +
             [light(0.5, 1.6, 0.8, "#ffd060", 2, 3)]),
  dict(camera=[[4.6, 1.6, -9.0], [6.2, 1.35, -10.6]], lights="lamp", auto=3.0, fill=0.5,
       cast=[at("rook", 6.2, -10.6, (4.6, -9.0), "Idle")], props=[light(5.6, 2.2, -9.8, AMBER, 2, 3)]),
 ],
}

# The narrated videos, by title.
VIDEO_STAGING = {
 "Neon Harbor": NEON_HARBOR,
 "First Light": FIRST_LIGHT,
 "Previously on ARC//DRIVE": [
  dict(camera=[[-2.6, 12.0, -7.4], [3, 11.6, 6]], cast=[], cameras="white"),
  dict(set="circuit", camera=[[64, 1.0, -7], [52, 0.8, 0]], cast=[], mood="red", props=NINE_CARS),
  dict(camera=[[5.0, 1.7, -9.2], [6.6, 1.4, -10.6]], lights="lamp", core="bright", cast=[at("jax", 6.3, -11.0, CORE, "Idle_Torch")]),
  dict(camera=[[-5.5, 1.6, -14.8], [-5.5, 1.3, -17.15]], lights="lamp", screen="overclock", screen_text="FORTY MILLION\nCREDITS", cast=[]),
  dict(camera=[[1.6, 1.6, -7.4], [-0.6, 1.0, -10]], lights="blackout", hide=["Garage/ShutterRolled"],
       cast=[at("vey", -1.6, -10, (2, -10), "GroundSit_Idle"), at("jax_suit", 0.6, -10.2, (-1.6, -10), "Idle_Tired")],
       props=[{"kind": "debris", "at": [0, F, -8]}, light(0, 2, -9, "#ffb070", 2, 6)]),
  dict(camera=[[-4.0, 1.6, -15.2], [-5.5, 1.35, -17.1]], lights="lamp", screen_text="02:51\nSHUTTER OPENED\nVALID CODE", cast=[]),
  dict(camera=[[-4.0, 1.6, -15.2], [-5.5, 1.35, -17.1]], lights="lamp", screen_text="Pip's treatment at Helix Mercy\ncan start tomorrow.\nFully covered.", cast=[]),
 ],
 "The Crucible": [
  dict(set="place:marr_lockup", camera=[[0, 1.7, 2.6], [0.6, 1.5, -1.0]],
       cast=[at("marr", 1.0, -1.4, (0, 3), "Idle_FoldArms", 0), at("jax", -0.6, 1.4, (1, -1.4), "Idle", 0)],
       props=[{"kind": "box", "at": [0, 0.5, -0.2], "size": [1.3, 1.0, 1.3], "color": "#c8c0b0"}]),
  dict(set="place:marr_lockup", camera=[[1.6, 1.6, 1.6], [0, 0.7, -0.2]],
       cast=[at("marr", 1.0, -1.4, (0, -0.2), "Idle", 0)], props=[{"kind": "crucible", "at": [0, 0, -0.2]}]),
  dict(set="place:marr_lockup", camera=[[0.4, 1.35, 0.9], [0, 0.95, -0.2]], cast=[], props=[{"kind": "crucible", "at": [0, 0, -0.2]}]),
  dict(set="place:marr_lockup", camera=[[-1.4, 1.6, 1.2], [0.3, 0.9, -0.6]],
       cast=[at("marr", 1.0, -1.4, (0, -0.2), "Interact", 0)], props=[{"kind": "crucible", "at": [0, 0, -0.2], "glow": "#ff8a30"}]),
  dict(set="place:marr_lockup", camera=[[2.0, 1.7, 1.8], [0, 1.3, -0.8]],
       cast=[at("marr", 1.0, -1.4, (-0.6, 1.4), "Idle_Talking", 0), at("jax", -0.6, 1.4, (1, -1.4), "Idle", 0)],
       props=[{"kind": "crucible", "at": [0, 0, -0.2], "glow": "#ff8a30"}]),
  # The green door stands just proud of the shop front, with the crucible on a pallet.
  dict(camera=[[-10.6, 1.7, 2.6], [-13.6, 1.3, -3]], cast=[at("marr", -14, -3.0, (-12, 2), "Idle_FoldArms", 0.15), at("jax", -12.4, -1.0, (-6, 1), "Walk", 0.15)],
       props=[{"kind": "box", "at": [-14, 1.3, -3.6], "size": [1.4, 2.4, 0.15], "color": "#2a8a4a"},
              {"kind": "box", "at": [-12.4, 0.21, 0.2], "size": [1.3, 0.12, 1.3], "color": "#8a6a3a"},
              {"kind": "crucible", "at": [-12.4, 0.27, 0.2]}, light(-13.6, 2.6, -2.4, "#ffd08a", 2, 4)]),
 ],
}


def EPISODE_TITLE(number, name):
    return {"place": "", "notes": [], "sfx": "", "tags": [], "map_labels": [], "video": True, "camera": None, "cast": [],
            "lines": [{"speaker": "TITLE", "text": "ARC//DRIVE"}, {"speaker": "SUBTITLE", "text": "Episode %d · %s" % (number, name)}]}

TAG_ACTORS = {"JAX VARELA": "jax", "JAX": "jax", "ROOK": "rook", "DR. ILSE MARR": "marr", "CORSO VEY": "vey", "HEX": "hex", "WARDEN UNIT": "trooper",
              "SOL VARELA": "sol", "CORIN ASHE": "corin", "NOVA": "nova", "VESNA KADE": "kade", "DEX VARGA": "dex", "PIP": "pip"}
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
        # Video shots carry their running time, such as "0:06–0:14", and Act 2 panels say who is in frame.
        if re.match(r"^\d+:\d+", part) or part.startswith("In frame"):
            continue
        part = re.sub(r"^(INT|EXT)\. ", "", part)
        part = re.sub(r", (CLOSE ON .*|WIDE)$", "", part)
        if part in ("SPLASH PANEL", "TITLE CARD", "THREE DOORS") or (part.startswith("CLOSE ON") and " · " in header):
            continue
        parts.append(part)
    return " · ".join(parts).strip()


# Lines that only play after a choice: "If Jax stopped — DEX: ..." in the script.
CHOICES = {"Jax stopped": "flag:helped_dex", "Jax kept racing": "!flag:helped_dex",
           "Convince": "flag:nova_convinced", "Stop": "flag:nova_stopped", "Expose": "flag:nova_exposed"}


def parse_rows(panel, rows):
    for row in rows:
        if row.startswith("#") or row.startswith("Panels ") or row in ("---", "(no dialogue)") or row.startswith("(Cut to"):
            continue
        choice = None
        found = re.match(r"^If (.+?)( — |: )(.*)$", row)
        if found and found.group(1) in CHOICES:
            choice = CHOICES[found.group(1)]
            row = found.group(3)
        if row.startswith("*") and row.endswith("*"):
            panel["notes"].append(row.strip("*"))
            continue
        if row.startswith("(Sound: ") and row.endswith(")"):
            panel["sfx"] = (panel["sfx"] + " " + row[len("(Sound: "):-1]).strip()
            continue
        if row.startswith("(No caption"):
            panel["notes"].append(row.strip("()"))
            continue
        if row.startswith("(") and row.endswith(")"):
            caption = row.strip("()")
            # Notes for whoever builds the scene are not shown, and words on a screen are shown on their own.
            if caption.startswith("Story note") or caption == "Boss fight begins.":
                panel["notes"].append(caption)
                continue
            on_screen = re.match(r"On the [\w ]*screen[^:]*: (.+)$", caption)
            panel["lines"].append({"speaker": "CAPTION", "text": on_screen.group(1) if on_screen else caption})
            continue
        speaker, _, words = row.partition(": ")
        # Speakers are written in capitals, so any other line is a note on the picture.
        name = re.sub(r"\(.*?\)", "", speaker).strip()
        is_note = not words or (name != name.upper() and speaker != "Under it, smaller")
        if is_note or speaker in ("SET", "LIGHT", "IN FRAME", "PICTURE", "LEFT"):
            panel["notes"].append(row)
        elif speaker == "CHAPTER":
            # Shown small in the corner of a video, like a documentary's chapter title.
            panel["chapter"] = words
        elif speaker in ("SFX", "SOUND"):
            panel["sfx"] = (panel["sfx"] + " " + words).strip()
        elif speaker in ("NAME TAG", "NAME TAG / CARD"):
            name, _, role = words.partition(" / ")
            panel["tags"].append({"name": name, "role": role})
        elif speaker.startswith("MAP LABEL"):
            panel["map_labels"].append(words)
        else:
            line = {"speaker": speaker, "text": words}
            # Acting notes such as "(quietly)" are for the voice, not the screen.
            note = re.search(r"\((.+?)\)", speaker)
            if note:
                line["speaker"] = speaker[:note.start()].strip()
                if condition(note.group(1)):
                    line["if"] = condition(note.group(1))
            if choice:
                line["if"] = choice
            panel["lines"].append(line)


def parse_video(title, body, staging):
    shots = re.split(r"^(?:Shot|Recap) \d+ · ", body, flags=re.M)[1:]
    assert len(shots) == len(staging), (len(shots), len(staging))
    panels = []
    for number, (chunk, stage) in enumerate(zip(shots, staging), 1):
        rows = [r.strip() for r in chunk.strip().split("\n") if r.strip()]
        panel = {"place": place_name(rows[0]), "notes": [], "sfx": "", "tags": [], "lines": [], "map_labels": [], "video": True}
        parse_rows(panel, rows[1:])
        # A video shows only spoken lines and its title card. Bracketed directions stay off screen.
        panel["lines"] = [line for line in panel["lines"] if line["speaker"] != "CAPTION"]
        for line in panel["lines"]:
            if line["speaker"] == "TITLE CARD":
                line["speaker"] = "TITLE"
            elif line["speaker"] == "Under it, smaller":
                line["speaker"] = "SUBTITLE"
        # Every spoken line is read aloud, with a recording made by tools/make_voices.py.
        for index, line in enumerate(panel["lines"], 1):
            if line["speaker"] not in ("TITLE", "SUBTITLE"):
                name = re.sub(r"[^a-z]+", "_", title.lower()).strip("_")
                line["voice"] = "res://audio/voice/%s_%02d_%d.wav" % (name, number, index)
        panel.update(stage)
        label_actors(panel)
        panels.append(panel)
    return panels


def parse_cutscene(cid, body):
    panels = []
    for chunk in re.split(r"^Panel \d+ · |^Panel \d+: ", body, flags=re.M)[1:]:
        rows = [r.strip() for r in chunk.strip().split("\n") if r.strip()]
        panel = {"place": "", "notes": [], "sfx": "", "tags": [], "lines": [], "map_labels": []}
        if " · " in rows[0] or rows[0].isupper():
            panel["place"] = place_name(rows[0])
            if panel["place"].startswith("Same") and panels:
                panel["place"] = panels[-1]["place"]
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
        label_actors(panel)
    return panels


def label_actors(panel):
    for staged in [panel] + panel.get("variants", []):
        if "cast" in staged:
            staged["cast"] = recast(staged["cast"])
    for tag in panel["tags"]:
        for actor in panel["cast"]:
            # Only the first matching actor is labelled, so a crowd of Wardens gets one tag.
            if TAG_ACTORS.get(tag["name"]) == actor["who"].replace("_suit", ""):
                actor["label"] = tag["name"]
                break


# Lead-ins: a short build-up before each race or fight.
STAGING.update({
 "a2_lead_undertow": [
  dict(set="place:lantern_market", camera=[[3, 2.2, -4], [0, 1, -12]], mood="kettle",
       cast=[at("child", -2, -10, (0, -4), "Idle_Torch", 0, 0.6), at("kade", 2, -10, (0, -4), "Idle_Talking", 0)],
       props=[car(-4, 0.6, -12, yaw=0, paint="#9a2b2b"), car(4, 0.6, -12, yaw=0, paint="#2b4f9a"), {"kind": "fire", "at": [-6, 0, -9]}, {"kind": "fire", "at": [6, 0, -9]}]),
  dict(set="place:lantern_market", camera=[[0, 1.6, -5], [0, 1, -12]], mood="kettle", cast=[at("jax", 0.6, -9, (0, -4), "Idle", 0)],
       props=[car(-1.6, 0.6, -10, yaw=0), {"kind": "fire", "at": [5, 0, -10]}]),
 ],
 "a2_lead_sky": [
  dict(set="place:sky_lanes", camera=[[2.6, 1.9, 4], [0, 1.0, 0]], mood="",
       cast=[at("jax", -0.8, 0.5, (2, 4), "Idle_LookAround", 0), at("dex", 0.9, 0.2, (-0.8, 0.5), "Idle_Talking", 0)],
       props=SKY_BIKES),
 ],
 "a2_lead_hunted": [
  dict(camera=[[0, 2.0, 9], [0, 2.2, -2]], mood="night", cast=[at("jax", 0, 3, (0, 10), "Idle_LookAround", 0.15)],
       props=[{"kind": "traffic_camera", "at": [3, 0, -1]}]),
  dict(camera=[[1.3, 1.6, 4.2], [0, 1.1, -0.5]], mood="night",
       cast=[at("hex", 0, -0.5, (0, 6), "Crouch_Idle", 0.15), at("jax", 1.7, 2.2, (0, -0.5), "Idle", 0.15)],
       props=[light(0, 2.5, 0.6, MAGENTA, 3, 5)]),
 ],
})


# Lines left out of the videos, by shot number and line number (from 0). None drops the shot.
# Nothing is left out: the player asked for the full story to be told.
VIDEO_CUTS = {
    "Neon Harbor": {},
    "First Light": {},
    "The Crucible": {},
    "What I Saw": {},
    "Good Morning": {},
    "Outside": {},
}


def shorten(title, panels):
    cuts = VIDEO_CUTS[title]
    kept, tags = [], []
    for number, panel in enumerate(panels, 1):
        if number in cuts and cuts[number] is None:
            # A name card from a dropped shot moves to the next one.
            tags += panel["tags"]
            continue
        panel["lines"] = [line for i, line in enumerate(panel["lines"]) if i not in cuts.get(number, [])]
        panel["tags"] = tags + panel["tags"]
        tags = []
        kept.append(panel)
    return kept


# The "Previously on" recap is the script's three-panel version, using shots from the recap video.
def recap(path, shots):
    body = next(body for heading, body in sections(read_script(path)) if "panel version" in heading)
    staging = VIDEO_STAGING["Previously on ARC//DRIVE"]
    panels = parse_video("Recap", body, [staging[i] for i in shots])
    # Each act's recap has recordings of its own.
    act = re.search(r"act(\d)", path).group(1)
    for number, panel in enumerate(panels, 1):
        for index, line in enumerate(panel["lines"], 1):
            line["voice"] = "res://audio/voice/recap_act%s_%d_%d.wav" % (act, number, index)
    return panels


# The first cutscene of Acts 2 to 5 stops after its third panel. The rest is kept as
# "<id>_rest", which the hub plays as talk once the player can walk.
def split_first_cutscene(cutscenes, cid):
    cutscene = cutscenes[cid]
    cutscenes[cid + "_rest"] = {"title": cutscene["title"], "panels": cutscene["panels"][3:]}
    cutscene["panels"] = cutscene["panels"][:3]


# Acts 3 to 5 each keep their staging in tools/staging/actN.py, which adds to STAGING and
# VIDEO_STAGING using the helpers above, and defines assemble(cutscenes, videos) to put the
# videos in place. Their cutscenes go to story/actN/cutscenes.json.
# Run: python3 tools/build_cutscenes.py story/act3_script.md
later_act = re.search(r"act([3-9])_script", sys.argv[1])
if later_act:
    exec(open("tools/staging/act%s.py" % later_act.group(1)).read())

videos = {}
cutscenes = {}
for path in sys.argv[1:]:
    for heading, body in sections(read_script(path)):
        title = re.search(r"“(.+?)”", heading)
        if heading.startswith("Video") and title:
            videos[title.group(1)] = parse_video(title.group(1), body, VIDEO_STAGING[title.group(1)])
        elif heading.startswith("Cutscene ") and title:
            cid = heading.split(" ")[1].strip("`")
            cutscenes[cid] = {"title": title.group(1), "panels": parse_cutscene(cid, body)}

if later_act:
    assemble(cutscenes, videos)
    out = "story/act%s/cutscenes.json" % later_act.group(1)
else:
    # The videos replace the intro's panels 1 to 15. Panel 16 is dropped, and 17 to 20,
    # where Rook arrives, are played as talk in the garage.
    intro = cutscenes["intro"]["panels"]
    harbor = shorten("Neon Harbor", videos["Neon Harbor"])
    # Jax's line from panel 10 is heard over the title.
    harbor[-1]["lines"].append(intro[9]["lines"][0] | {"voice": "res://audio/voice/jax_title.wav"})
    cutscenes["intro"]["panels"] = harbor
    cutscenes["first_light"] = {"title": "First Light", "panels": shorten("First Light", videos["First Light"])}
    cutscenes["rook_arrives"] = {"title": "Rook Arrives", "panels": intro[16:]}
    split_first_cutscene(cutscenes, "a2_static")
    cutscenes["a2_static"]["panels"] = videos["Previously on ARC//DRIVE"] + [EPISODE_TITLE(2, "Glitch")] + cutscenes["a2_static"]["panels"]
    cutscenes["crucible"] = {"title": "The Crucible", "panels": shorten("The Crucible", videos["The Crucible"])}
    out = "story/cutscenes.json"
json.dump(cutscenes, open(out, "w"), indent=1, ensure_ascii=False)
print({k: len(v["panels"]) for k, v in cutscenes.items()})
