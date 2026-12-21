# Writes hub/hub.tscn. Run from anywhere: python3 tools/build_hub.py
# The scene is generated so the layout can be tweaked in one place and rebuilt.
import os
PROJECT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
import math, random, json
random.seed(3)

ext = []
subs = []
nodes = []

def ext_res(kind, path):
    rid = f"{len(ext)+1}_r"
    ext.append(f'[ext_resource type="{kind}" path="{path}" id="{rid}"]')
    return rid

def r(v): return f"{round(v, 4):g}"

def tf(x=0, y=0, z=0, yaw=0.0, sx=1, sy=1, sz=1):
    c, s = math.cos(yaw), math.sin(yaw)
    return f"Transform3D({r(c*sx)}, 0, {r(s*sz)}, 0, {r(sy)}, 0, {r(-s*sx)}, 0, {r(c*sz)}, {r(x)}, {r(y)}, {r(z)})"

def sub(kind, sid, props):
    subs.append(f'[sub_resource type="{kind}" id="{sid}"]\n' + "\n".join(f"{k} = {v}" for k, v in props.items()) + "\n")
    return sid

def mat(sid, color, emission=None, energy=3.0, metallic=0.0, rough=0.6):
    props = {"albedo_color": color, "metallic": metallic, "roughness": rough}
    if emission:
        props.update({"emission_enabled": "true", "emission": emission, "emission_energy_multiplier": energy})
    return sub("StandardMaterial3D", sid, props)

def node(name, kind=None, parent=".", props=None, instance=None, extra=""):
    head = f'[node name="{name}"'
    if kind: head += f' type="{kind}"'
    head += f' parent="{parent}"'
    if instance: head += f' instance=ExtResource("{instance}")'
    head += extra + "]"
    body = "\n".join(f"{k} = {v}" for k, v in (props or {}).items())
    nodes.append(head + ("\n" + body if body else "") + "\n")

box_count = [0]
def box(name, parent, size, pos, material, collide=True, yaw=0.0):
    box_count[0] += 1
    mid = sub("BoxMesh", f"BoxMesh_{box_count[0]}", {"material": f'SubResource("{material}")', "size": f"Vector3({r(size[0])}, {r(size[1])}, {r(size[2])})"})
    if collide:
        sid = sub("BoxShape3D", f"BoxShape_{box_count[0]}", {"size": f"Vector3({r(size[0])}, {r(size[1])}, {r(size[2])})"})
        node(name, "StaticBody3D", parent, {"transform": tf(*pos, yaw=yaw)})
        path = name if parent == "." else f"{parent}/{name}"
        node("Shape", "CollisionShape3D", path, {"shape": f'SubResource("{sid}")'})
        node("Mesh", "MeshInstance3D", path, {"mesh": f'SubResource("{mid}")'})
    else:
        node(name, "MeshInstance3D", parent, {"transform": tf(*pos, yaw=yaw), "mesh": f'SubResource("{mid}")'})

def packed(lines):
    return "PackedStringArray(" + ", ".join(json.dumps(l) for l in lines) + ")"

reach_shape = None
def interactable(name, parent, pos, prompt, first, later=None, codex="", radius=0.8):
    global reach_shape
    sid = sub("SphereShape3D", f"Sphere_{name}", {"radius": r(radius)})
    props = {"transform": tf(*pos), "collision_layer": 8, "collision_mask": 0, "monitoring": "false", "script": f'ExtResource("{INTERACTABLE}")', "prompt": json.dumps(prompt), "first_look": packed(first)}
    if later: props["later_look"] = packed(later)
    if codex: props["codex_entry"] = json.dumps(codex)
    node(name, "Area3D", parent, props)
    path = name if parent == "." else f"{parent}/{name}"
    node("Shape", "CollisionShape3D", path, {"shape": f'SubResource("{sid}")'})

def light(name, parent, pos, color, energy=2.0, rng=8.0):
    node(name, "OmniLight3D", parent, {"transform": tf(*pos), "light_color": color, "light_energy": r(energy), "omni_range": r(rng)})

def label(name, parent, pos, text, color, size=0.02, yaw=0.0, font=64):
    node(name, "Label3D", parent, {"transform": tf(*pos, yaw=yaw), "pixel_size": r(size), "modulate": color, "text": json.dumps(text), "font_size": font, "outline_size": 0})

CYAN = "Color(0, 0.9, 1, 1)"
MAGENTA = "Color(1, 0.15, 0.5, 1)"
AMBER = "Color(1, 0.65, 0.15, 1)"

ENV = ext_res("Environment", "res://levels/night_environment.tres")
INTERACTABLE = ext_res("Script", "res://hub/interactable.gd")
PLAYER = ext_res("PackedScene", "res://player/player.tscn")
CAMERA = ext_res("PackedScene", "res://camera/chase_camera.tscn")
CAR = ext_res("PackedScene", "res://vehicles/car/car.tscn")
PERSON = ext_res("Script", "res://characters/person.gd")
ROOK = ext_res("PackedScene", "res://characters/rook.tscn")
AUNTIE_SHU = ext_res("PackedScene", "res://characters/auntie_shu.tscn")
WALKER = ext_res("Script", "res://props/walker.gd")
BRICK = ext_res("Texture2D", "res://assets/city/T_RedBrick_BaseColor.png")
BRICK_NORMAL = ext_res("Texture2D", "res://assets/city/T_RedBrick_Normal.png")
CONCRETE = ext_res("Texture2D", "res://assets/city/T_Concrete_BaseColor.png")
CONCRETE_NORMAL = ext_res("Texture2D", "res://assets/city/T_Concrete_Normal.png")

# Pieces of Quaternius's Downtown City kit (CC0), loaded once each.
city_pieces = {}
def city(name):
    if name not in city_pieces:
        city_pieces[name] = ext_res("PackedScene", f"res://assets/city/{name}.gltf")
    return city_pieces[name]

def place(name, parent, piece, pos, yaw=0.0, scale=1.0):
    node(name, None, parent, {"transform": tf(*pos, yaw=yaw, sx=scale, sy=scale, sz=scale)}, instance=city(piece))

def solid(name, parent, size, pos):
    """An invisible collision box, for kit pieces that come without collision."""
    box_count[0] += 1
    sid = sub("BoxShape3D", f"BoxShape_{box_count[0]}", {"size": f"Vector3({r(size[0])}, {r(size[1])}, {r(size[2])})"})
    node(name, "StaticBody3D", parent, {"transform": tf(*pos)})
    node("Shape", "CollisionShape3D", f"{parent}/{name}" if parent != "." else name, {"shape": f'SubResource("{sid}")'})
TOWER_SHADER = ext_res("Shader", "res://props/building.gdshader")
STREETLIGHT = ext_res("PackedScene", "res://props/street_light.tscn")
HUB_SCRIPT = ext_res("Script", "res://hub/hub.gd")
HUD = ext_res("PackedScene", "res://hub/hub_hud.tscn")
BOB = ext_res("Script", "res://props/bob.gd")
PATROL = ext_res("Script", "res://props/patrol.gd")

sub("StandardMaterial3D", "Concrete", {"albedo_color": "Color(0.55, 0.55, 0.58, 1)", "albedo_texture": f'ExtResource("{CONCRETE}")', "normal_enabled": "true", "normal_texture": f'ExtResource("{CONCRETE_NORMAL}")', "roughness": "0.85", "uv1_triplanar": "true", "uv1_scale": "Vector3(0.3, 0.3, 0.3)"})
sub("StandardMaterial3D", "Brick", {"albedo_texture": f'ExtResource("{BRICK}")', "normal_enabled": "true", "normal_texture": f'ExtResource("{BRICK_NORMAL}")', "roughness": "0.85", "uv1_triplanar": "true", "uv1_scale": "Vector3(0.35, 0.35, 0.35)"})
mat("Floor", "Color(0.14, 0.14, 0.16, 1)", rough=0.3)
mat("Asphalt", "Color(0.06, 0.06, 0.08, 1)", metallic=0.3, rough=0.08)
mat("Metal", "Color(0.2, 0.2, 0.23, 1)", metallic=0.8, rough=0.3)
mat("DarkMetal", "Color(0.08, 0.08, 0.1, 1)", metallic=0.7, rough=0.4)
mat("Brass", "Color(0.75, 0.55, 0.25, 1)", metallic=0.9, rough=0.3)
mat("Wood", "Color(0.3, 0.2, 0.12, 1)", rough=0.8)
mat("Tarp", "Color(0.12, 0.18, 0.14, 1)", rough=0.9)
mat("Red", "Color(0.7, 0.05, 0.05, 1)", rough=0.4)
mat("Paper", "Color(0.85, 0.82, 0.75, 1)", rough=0.9)
mat("GlowCyan", CYAN, CYAN, 4.0)
mat("GlowMagenta", MAGENTA, MAGENTA, 4.0)
mat("GlowAmber", AMBER, AMBER, 3.0)
# Worn, barely-there glow for things meant to be found, not pointed at.
mat("FaintAmber", "Color(0.45, 0.32, 0.15, 1)", AMBER, 0.35)
mat("GlowWhite", "Color(1, 0.95, 0.85, 1)", "Color(1, 0.95, 0.85, 1)", 2.0)
mat("Window", "Color(0.2, 0.3, 0.5, 1)", "Color(0.15, 0.25, 0.45, 1)", 1.5)
sub("ShaderMaterial", "TowerMaterial", {"render_priority": 0, "shader": f'ExtResource("{TOWER_SHADER}")'})

# ---------- Root ----------
node("Hub", "Node3D", None)
nodes[-1] = '[node name="Hub" type="Node3D"]\nscript = ExtResource("%s")\n' % HUB_SCRIPT
node("WorldEnvironment", "WorldEnvironment", ".", {"environment": f'ExtResource("{ENV}")'})
node("Moonlight", "DirectionalLight3D", ".", {"transform": "Transform3D(0.866025, -0.321394, 0.383022, 0, 0.766044, 0.642788, -0.5, -0.55667, 0.663414, 0, 50, 0)", "light_color": "Color(0.5, 0.6, 1, 1)", "light_energy": "0.4", "shadow_enabled": "true", "directional_shadow_max_distance": "80.0"})

# ---------- Street ----------
# Kettle Street runs along X. The road is z 1 to 15, with sidewalks to the building fronts
# at z -4 (north, the garage side) and z 20 (south). Sidewalk tops are at y 0.15.
node("Street", "Node3D", ".")
box("Road", "Street", (140, 1, 18), (0, -0.5, 8), "Asphalt")
solid("NorthSidewalk", "Street", (140, 0.15, 5), (0, 0.075, -1.5))
solid("SouthSidewalk", "Street", (140, 0.15, 5), (0, 0.075, 17.5))
for i in range(-11, 12):
    x = i * 6
    place(f"Road{i+12}", "Street", "Street_4Lane", (x, 0.15, 8))
    for row, z in (("N", -2.5), ("S", 18.5)):
        place(f"Walk{row}{i+12}", "Street", "Sidewalk_NoCurb_3m", (x - 1.5, 0.15, z))
        place(f"Walk{row}{i+12}b", "Street", "Sidewalk_NoCurb_3m", (x + 1.5, 0.15, z))
place("Crosswalk", "Street", "Decal_Crosswalk", (-6, 0.16, 8), yaw=math.pi / 2)
for i, x in enumerate((-40, -22, 14, 40)):
    place(f"Manhole{i+1}", "Street", "Prop_ManholeCover", (x, 0.02, 4 + (i % 2) * 7))
for i, x in enumerate(range(-54, 56, 12)):
    place(f"Drain{i+1}", "Street", "Prop_Drain", (x, 0.01, 1.5))
for i, x in enumerate((-10, -9, 9, 10)):
    place(f"Bollard{i+1}", "Street", "Prop_Bollard", (x, 0.15, -0.6))
    solid(f"BollardSolid{i+1}", "Street", (0.25, 0.9, 0.25), (x, 0.6, -0.6))

# ---------- Buildings ----------
# Each kit building has its facade at local z 0.3. North buildings face +Z, south ones are turned to face -Z.
# Footprints (local x from, x to, z back, height) measured from the kit.
BUILDINGS = {
    "Building_Small_1": (-7.23, 5.23, -12.23, 17.0),
    "Building_Medium_2_001": (-7.53, 7.53, -12.49, 25.0),
    "Building_Large_2": (-9.32, 11.32, -16.32, 28.0),
}
node("Buildings", "Node3D", ".")

def building(name, kind, left_edge, facing_north):
    x0, x1, back, height = BUILDINGS[kind]
    width = x1 - x0
    if facing_north:
        x = left_edge - x0
        z = -4 - 0.3
        place(name, "Buildings", kind, (x, 0, z))
        solid(name + "Solid", "Buildings", (width, height, -back + 0.3), (left_edge + width / 2, height / 2, z + (back + 0.3) / 2))
    else:
        # Turned around, the building's local x runs the other way.
        x = left_edge + x1
        z = 20 + 0.3
        place(name, "Buildings", kind, (x, 0, z), yaw=math.pi)
        solid(name + "Solid", "Buildings", (width, height, -back + 0.3), (left_edge + width / 2, height / 2, z - (back + 0.3) / 2))
    return left_edge + width

# North side, with the garage between x -8 and 8.
building("NorthWest1", "Building_Large_2", -29.14, True)
building("NorthWest2", "Building_Medium_2_001", -44.56, True)
building("NorthWest3", "Building_Small_1", -57.46, True)
building("NorthEast1", "Building_Medium_2_001", 8.5, True)
building("NorthEast2", "Building_Small_1", 24.0, True)
building("NorthEast3", "Building_Large_2", 37.0, True)
# South side, west to east, with narrow alleys between.
# The gap after the second building is the alley to the back court; the narrow gaps get gates.
edge = -60.0
for i, kind in enumerate(["Building_Small_1", "Building_Large_2", "Building_Medium_2_001", "Building_Small_1", "Building_Medium_2_001", "Building_Large_2"]):
    edge = building(f"South{i+1}", kind, edge, False)
    gap = 6.0 if i == 1 else 1.5
    if i == 1:
        ALLEY = (edge, edge + gap)
    elif i < 5:
        box(f"Gate{i+1}", "Buildings", (gap, 2.6, 0.08), (edge + gap / 2, 1.45, 20.3), "DarkMetal")
        box(f"GateTop{i+1}", "Buildings", (gap, 0.06, 0.1), (edge + gap / 2, 2.8, 20.3), "FaintAmber", collide=False)
    edge += gap
for i, (x, z, yaw) in enumerate([(-35, -4.05, 0), (-50, -4.05, 0), (18, -4.05, 0), (44, -4.05, 0), (-20, 20.05, math.pi), (5, 20.05, math.pi), (30, 20.05, math.pi)]):
    place(f"ACUnit{i+1}", "Buildings", "Prop_ACUnit", (x, 3.5 + (i % 3) * 3.2, z), yaw=yaw)

# Far city: kit buildings scaled up into towers all around the street.
node("Skyline", "Node3D", ".")
kinds = list(BUILDINGS)
for i in range(46):
    a = random.uniform(0, math.tau)
    d = random.uniform(85, 190)
    scale = random.uniform(1.6, 4.5)
    place(f"Tower{i+1}", "Skyline", random.choice(kinds), (math.cos(a) * d, 0, 8 + math.sin(a) * d), yaw=-a - math.pi / 2, scale=scale)

# Overpass above the street
box("OverpassDeck", ".", (140, 1.2, 12), (0, 11, 8), "Concrete")
for x in (-40, -12, 22, 46):
    box(f"OverpassPillar{x+50}", ".", (1.6, 10.5, 1.6), (x, 5.25, 15.5), "Concrete")
for x in range(-65, 66, 10):
    box(f"DeckLight{x+70}", ".", (4, 0.1, 0.3), (x, 10.35, 3), "GlowCyan", collide=False)
    box(f"DeckLightB{x+70}", ".", (4, 0.1, 0.3), (x, 10.35, 13), "GlowMagenta", collide=False)
light("OverpassGlowA", ".", (-20, 9, 8), CYAN, 1.5, 16)
light("OverpassGlowB", ".", (20, 9, 8), MAGENTA, 1.5, 16)

# Street lights
for i, x in enumerate((-45, -25, 28, 48)):
    node(f"StreetLight{i+1}", None, ".", {"transform": tf(x, 0.15, 16.6, yaw=math.pi)}, instance=STREETLIGHT)

# Invisible walls keep the player in the street.
box("WestBlock", ".", (1, 6, 30), (-62, 3, 8), "Concrete", collide=True)
nodes[-1] = nodes[-1]  # mesh kept as a visible wall behind the roadblock
box("EastBlock", ".", (1, 6, 30), (62, 3, 8), "Concrete", collide=True)
for side, x in (("West", -58), ("East", 58)):
    box(f"{side}Barrier", ".", (0.6, 1.2, 14), (x, 0.6, 8), "DarkMetal")
    box(f"{side}BarrierStripe", ".", (0.62, 0.15, 14), (x, 1.0, 8), "GlowAmber", collide=False)
    label(f"{side}Sign", ".", (x + (1 if x < 0 else -1), 2.2, 8), "ROAD CLOSED\nHELIX WORKS", "Color(1.6, 1.0, 0.3, 1)", 0.012, yaw=(math.pi / 2 if x < 0 else -math.pi / 2))
    interactable(f"{side}Roadblock", ".", (x + (1.5 if x < 0 else -1.5), 1, 8), "Examine roadblock",
                 ["Helix roadworks. The sign's been here three years. The road's been fine for all of them."], radius=3)

# Mag-rail pillar and the rail high above
box("MagRailPillar", ".", (2.5, 24, 2.5), (-30, 12, 21), "Metal")
box("MagRail", ".", (140, 1, 2), (0, 24, 21), "Metal", collide=False)
box("MagRailGlow", ".", (140, 0.15, 0.3), (0, 23.4, 21), "GlowCyan", collide=False)
interactable("MagRailInspect", ".", (-30, 1, 19.5), "Examine mag-rail pillar",
             ["The trains run on Helix Flux. One bad day and the whole line stops mid-air."], codex="Helix Flux", radius=1.5)

# Traffic camera across from the garage
for i, x in enumerate((-2, 4, 10)):
    box(f"CameraPole{i+1}", ".", (0.25, 6, 0.25), (x, 3, 16.5), "DarkMetal")
    box(f"CameraBody{i+1}", ".", (0.7, 0.5, 1.0), (x, 6, 16.0), "DarkMetal", collide=False)
    box(f"CameraLens{i+1}", ".", (0.35, 0.35, 0.05), (x, 6, 15.47), "GlowMagenta", collide=False)
    light(f"CameraGlow{i+1}", ".", (x, 6, 15.3), MAGENTA, 1.0, 3)
interactable("TrafficCamera", ".", (4, 1, 16.3), "Examine traffic camera",
             ["Red-magenta lens. It follows you as you walk. It's not even pretending anymore."], codex="Overclock", radius=1.3)

# Noodle stall
node("NoodleStall", "Node3D", ".", {"transform": tf(-14, 0.15, 17.5)})
box("Counter", "NoodleStall", (4, 1.1, 1.2), (0, 0.55, 0), "Wood")
box("Roof", "NoodleStall", (5, 0.15, 2.6), (0, 2.6, 0.4), "GlowAmber", collide=False)
for px in (-2.2, 2.2):
    box(f"Post{int(px*10)+30}", "NoodleStall", (0.12, 2.6, 0.12), (px, 1.3, 1.4), "Wood", collide=False)
label("StallSign", "NoodleStall", (0, 3.1, -0.3), "AUNTIE SHU'S", "Color(1.8, 0.9, 0.4, 1)", 0.012, yaw=math.pi)
light("StallLight", "NoodleStall", (0, 2.2, -0.5), AMBER, 2.5, 6)
node("AuntieShu", None, "NoodleStall", {"transform": tf(0, 0, 1.0, yaw=math.pi), "solid": "true"}, instance=AUNTIE_SHU)
interactable("Noodles", "NoodleStall", (0, 1, -1.0), "Talk to Auntie Shu",
             ["Auntie Shu's. Open till four. Best broth under any overpass in the city."], radius=1.6)

# Brass manhole cover with a Guild sigil
node("Manhole", "MeshInstance3D", ".", {"transform": tf(10, 0.02, 6), "mesh": 'SubResource("ManholeMesh")'})
sub("CylinderMesh", "ManholeMesh", {"material": 'SubResource("Brass")', "top_radius": "0.6", "bottom_radius": "0.6", "height": "0.04"})
box("ManholeSigil", ".", (0.35, 0.005, 0.03), (10, 0.045, 6), "FaintAmber", collide=False, yaw=0.6)
box("ManholeSigil2", ".", (0.35, 0.005, 0.03), (10, 0.045, 6), "FaintAmber", collide=False, yaw=-0.6)
interactable("ManholeInspect", ".", (10, 0.5, 6), "Examine manhole cover",
             ["Old Guild sigil on the lid, worn smooth. The Foundry tunnels are under here somewhere."], codex="The Foundry Guild", radius=1.2)

# Street ad hologram
label("AdHologram", ".", (24, 4, 19.2), "HELIX PROSTHETICS\nBETTER THAN THE ORIGINAL", "Color(1.8, 0.3, 1.0, 1)", 0.015, yaw=math.pi)
light("AdGlow", ".", (24, 3.5, 18.5), MAGENTA, 1.5, 6)
interactable("Advert", ".", (24, 1, 18.4), "Examine advert",
             ["A Helix ad for prosthetic arms. \"Better than the original.\" It flickers when you look at it."], codex="Helix Corporation", radius=1.6)

# Neon shop signs on the buildings
for i, (x, z, text, color, yaw) in enumerate([
        (-34, -3.9, "PARTS & SALVAGE", "Color(0.3, 1.5, 1.8, 1)", 0),
        (18, -3.9, "24H CHARGE", "Color(1.8, 1.1, 0.3, 1)", 0),
        (34, -3.9, "FLUX//NOW", "Color(1.8, 0.3, 1.0, 1)", 0),
        (-28, 19.9, "KARAOKE", "Color(1.8, 0.3, 1.0, 1)", math.pi),
        (12, 19.9, "HELIX MERCY CLINIC  >>", "Color(0.3, 1.5, 1.8, 1)", math.pi),
        (42, 19.9, "PAWN", "Color(1.8, 1.1, 0.3, 1)", math.pi)]):
    label(f"ShopSign{i+1}", ".", (x, 4.5, z), text, color, 0.02, yaw=yaw)

# Aegis patrol drone flying along the street
node("AegisDrone", "Node3D", ".", {"transform": tf(0, 5, 10), "script": f'ExtResource("{PATROL}")'})
box("Body", "AegisDrone", (0.9, 0.3, 0.9), (0, 0, 0), "DarkMetal", collide=False)
box("Eye", "AegisDrone", (0.3, 0.1, 0.05), (0, 0, -0.46), "GlowMagenta", collide=False)
light("Light", "AegisDrone", (0, -0.4, 0), "Color(1, 0.3, 0.4, 1)", 1.5, 5)
interactable("Inspect", "AegisDrone", (0, -3.5, 0), "Examine Aegis drone", ["Aegis on paper. Helix in the wiring."], codex="Aegis Unit", radius=2.5)

# ---------- Neon signs and lanterns ----------
# Blade signs stick out from the building fronts so they can be read from down the street.
SIGN_WORDS = ["NOODLE", "REPAIR", "FLUX 24", "HOTEL", "PAWN", "KARAOKE", "GEARS", "TEA", "CHROME", "DUMPLING", "BATTERY", "SALVAGE"]
SIGN_COLORS = [CYAN, MAGENTA, AMBER, "Color(0.5, 1, 0.4, 1)", "Color(0.7, 0.4, 1, 1)"]
SIGN_SPOTS = [(-12, True), (-22, True), (-36, True), (-52, True), (12, True), (20, True), (31, True), (45, True),
              (-48, False), (-30, False), (-6, False), (8, False), (22, False), (40, False)]
for i, (x, north) in enumerate(SIGN_SPOTS):
    color = SIGN_COLORS[i % len(SIGN_COLORS)]
    word = SIGN_WORDS[i % len(SIGN_WORDS)]
    z = -3.4 if north else 19.4
    height = 0.42 * len(word) + 0.6
    mat(f"SignGlow{i+1}", color, color, 2.5)
    box(f"Sign{i+1}", "Street", (0.18, height, 1.0), (x, 4.2 + height / 2, z), "DarkMetal", collide=False)
    box(f"SignEdge{i+1}", "Street", (0.2, height + 0.1, 0.06), (x, 4.2 + height / 2, z + (0.5 if north else -0.5)), f"SignGlow{i+1}", collide=False)
    for side in (1, -1):
        label(f"SignText{i+1}{'A' if side > 0 else 'B'}", "Street", (x + side * 0.1, 4.2 + height / 2, z),
              "\n".join(word), color, 0.008, yaw=side * math.pi / 2, font=48)
    light(f"SignLight{i+1}", "Street", (x, 4.5 + height / 2, z + (1.2 if north else -1.2)), color, 1.2, 7)

# Strings of lanterns across the street.
for row, x in enumerate((-40, -20, 20, 40)):
    for k in range(12):
        z = -3 + k * 2.0
        y = 7.5 - math.sin(k / 11 * math.pi) * 1.2
        node(f"Lantern{row * 12 + k + 1}", "MeshInstance3D", "Street", {"transform": tf(x, y, z), "mesh": 'SubResource("LanternMesh")'})
mat("LanternGlow", "Color(1, 0.35, 0.2, 1)", "Color(1, 0.35, 0.2, 1)", 3.0)
sub("SphereMesh", "LanternMesh", {"material": 'SubResource("LanternGlow")', "radius": "0.18", "height": "0.4"})

# Puddles along the curbs catch the signs.
mat("Puddle", "Color(0.02, 0.02, 0.03, 1)", metallic=0.6, rough=0.0)
random.seed(7)
for i in range(16):
    box(f"Puddle{i+1}", "Street", (random.uniform(1.5, 4), 0.01, random.uniform(0.8, 2)),
        (random.uniform(-55, 55), 0.005, random.choice([0.5, 1.5, 14.5, 15.5])), "Puddle", collide=False, yaw=random.uniform(0, math.pi))

# ---------- Garage ----------
node("Garage", "Node3D", ".")
GX, GZ0, GZ1, GW, GH = 0, -4, -18, 16, 5.5
box("Floor", "Garage", (GW, 0.3, 14), (0, 0.15, -11), "Floor")
box("Ceiling", "Garage", (GW, 0.3, 14), (0, GH, -11), "Concrete", collide=False)
box("BackWall", "Garage", (GW, GH, 0.4), (0, GH / 2, GZ1), "Concrete")
# The west wall has the side door to the alley in it, at z -15.6 to -14.4.
box("WestWallBack", "Garage", (0.4, GH, 2.4), (-GW / 2, GH / 2, -16.8), "Concrete")
box("WestWallFront", "Garage", (0.4, GH, 10.4), (-GW / 2, GH / 2, -9.2), "Concrete")
box("WestWallOverDoor", "Garage", (0.4, GH - 2.3, 1.2), (-GW / 2, 2.3 + (GH - 2.3) / 2, -15), "Concrete")
node("SideDoor", "Node3D", "Garage", {"transform": tf(-GW / 2, 0, -15.6)})
box("Slab", "Garage/SideDoor", (0.08, 2.3, 1.2), (0, 1.15, 0.6), "DarkMetal")
interactable("SideDoorLook", "Garage", (-7.3, 1, -15), "Examine the side door",
             ["The side door to the alley. Rook's the only one who uses it. Rook's the only one with a key."], radius=0.9)
# The alley pocket behind the side door, lit by one yellow lamp.
box("SideAlleyFloor", "Garage", (3, 0.3, 5), (-GW / 2 - 1.5, 0.15, -15), "Concrete")
box("SideAlleyWall", "Garage", (0.4, GH, 5), (-GW / 2 - 3, GH / 2, -15), "Brick")
box("SideAlleyLampBox", "Garage", (0.25, 0.3, 0.25), (-GW / 2 - 2.7, 3.0, -15), "GlowAmber", collide=False)
light("AlleyLamp", "Garage", (-GW / 2 - 2.2, 3.0, -15), "Color(1, 0.75, 0.3, 1)", 2.5, 7)
box("EastWall", "Garage", (0.4, GH, 14), (GW / 2, GH / 2, -11), "Concrete")
box("FrontWallWest", "Garage", (5, GH, 0.4), (-5.5, GH / 2, GZ0), "Brick")
box("FrontWallEast", "Garage", (5, GH, 0.4), (5.5, GH / 2, GZ0), "Brick")
box("FrontWallTop", "Garage", (6, 1.3, 0.4), (0, GH - 0.65, GZ0), "Brick")
box("ShutterRolled", "Garage", (6.2, 0.6, 0.6), (0, GH - 1.6, GZ0 + 0.1), "Metal", collide=False)
box("GarageUpper", "Garage", (17, 5, 14.5), (0, GH + 2.5, -11), "Brick")
label("GarageSign", "Garage", (0, GH + 0.6, GZ0 + 0.3), "KETTLE ST. GARAGE", "Color(0.3, 1.5, 1.8, 1)", 0.02)
interactable("Shutter", "Garage", (0, 1, GZ0), "Examine shutter",
             ["Steel, mostly. The lock's newer than the door. Three people know the code."], radius=1.6)
for i, x in enumerate((-4, 4)):
    box(f"CeilingLight{i+1}", "Garage", (3, 0.08, 0.4), (x, GH - 0.2, -11), "GlowWhite", collide=False)
    light(f"Light{i+1}", "Garage", (x, GH - 0.6, -11), "Color(1, 0.9, 0.75, 1)", 3.0, 12)
light("BackFill", "Garage", (0, 3, -16), "Color(0.6, 0.8, 1, 1)", 1.5, 10)
box("WorkLampCord", "Garage", (0.02, 2.0, 0.02), (6.6, GH - 1.0, -11), "DarkMetal", collide=False)
box("WorkLampShade", "Garage", (0.5, 0.2, 0.5), (6.6, GH - 2.1, -11), "Metal", collide=False)
box("WorkLampBulb", "Garage", (0.2, 0.06, 0.2), (6.6, GH - 2.22, -11), "GlowWhite", collide=False)
light("WorkLamp", "Garage", (6.6, GH - 2.5, -11), "Color(1, 0.8, 0.55, 1)", 3.0, 7)
for i in range(9):
    box(f"Stair{i+1}", "Garage", (1.4, 0.15, 0.45), (7.1, 0.5 + i * 0.58, -13.8 - i * 0.42), "DarkMetal")
box("StairRail", "Garage", (0.05, 0.05, 4.2), (6.4, 3.4, -15.6), "Metal", collide=False)
box("RoofHatch", "Garage", (1.3, 0.1, 1.3), (7.1, GH - 0.1, -17.3), "Metal", collide=False)

# Car lift and the car
box("LiftPlatform", "Garage", (2.4, 0.15, 4.8), (-3, 0.9, -11), "Metal")
for i, (px, pz) in enumerate([(-4.4, -13), (-4.4, -9), (-1.6, -13), (-1.6, -9)]):
    box(f"LiftPost{i+1}", "Garage", (0.2, 1.8, 0.2), (px, 0.9, pz), "DarkMetal")
node("ProjectCar", None, "Garage", {"transform": tf(-3, 1.0, -11, yaw=0.0), "freeze": "true", "player_controlled": "false"}, instance=CAR)
interactable("CarOnLift", "Garage", (-3, 1, -8.2), "Work on the car (garage)",
             ["Three wrecks, one car. She doesn't have a name yet. Rook keeps suggesting rude ones."], radius=1.6)

# Workbench with burnt core casings, the stable core and the sigil plate
box("Workbench", "Garage", (1.2, 1.0, 4), (7.1, 0.5, -11), "Wood")
for row, y in enumerate((2.2, 2.75)):
    box(f"CasingShelf{row+1}", "Garage", (0.4, 0.05, 4), (7.6, y, -11), "Wood", collide=False)
    for i in range(20):
        node(f"BurntCasing{row * 20 + i + 1}", "MeshInstance3D", "Garage", {"transform": tf(7.6, y + 0.12, -12.9 + i * 0.2), "mesh": 'SubResource("CasingMesh")'})
mat("BurntFlux", "Color(0.16, 0.14, 0.15, 1)", MAGENTA, 0.06, metallic=0.7, rough=0.4)
sub("CylinderMesh", "CasingMesh", {"material": 'SubResource("BurntFlux")', "top_radius": "0.07", "bottom_radius": "0.08", "height": "0.2"})
interactable("WorkbenchInspect", "Garage", (6.4, 1, -12), "Examine workbench",
             ["Forty burnt core casings and one that works. Good odds, if you're stubborn."],
             ["KESTREL: I have catalogued the burns. Some are quite artistic."], radius=1.0)
node("StableCore", "MeshInstance3D", "Garage", {"transform": tf(7.1, 1.25, -10.2), "mesh": 'SubResource("CoreMesh")', "script": f'ExtResource("{BOB}")'})
sub("SphereMesh", "CoreMesh", {"material": 'SubResource("GlowCyan")', "radius": "0.14", "height": "0.28"})
box("CoreStand", "Garage", (0.3, 0.1, 0.3), (7.1, 1.05, -10.2), "Brass", collide=False)
light("CoreLight", "Garage", (7.0, 1.6, -10.2), CYAN, 2.0, 5)
interactable("CoreInspect", "Garage", (6.5, 1, -10.2), "Examine the stable core",
             ["Cyan. Steady. Quiet. Two hundred years of guesswork in a casing the size of a fist."],
             ["It hums at the same pitch as the old harbor bells. Probably nothing."], codex="Stable Flux", radius=0.9)
box("SigilPlate", "Garage", (0.4, 0.03, 0.4), (7.2, 1.02, -9.3), "Brass", collide=False)
box("SigilGlowA", "Garage", (0.3, 0.035, 0.03), (7.2, 1.03, -9.3), "GlowAmber", collide=False, yaw=0.8)
box("SigilGlowB", "Garage", (0.3, 0.035, 0.03), (7.2, 1.03, -9.3), "GlowAmber", collide=False, yaw=-0.8)
interactable("SigilInspect", "Garage", (6.5, 1, -9.3), "Examine brass sigil plate",
             ["Guild work. Hand-etched. Found it in a scrap bin behind a Helix lab."],
             ["They threw this away and kept the furnace. Backwards."], codex="Sigils", radius=0.8)

# Tool wall
box("ToolBoard", "Garage", (0.1, 2, 4), (-7.7, 1.8, -11), "Wood", collide=False)
for i in range(10):
    box(f"Tool{i+1}", "Garage", (0.08, random.uniform(0.3, 0.8), 0.08), (-7.6, 1.8 + random.uniform(-0.5, 0.5), -12.7 + i * 0.38), "Metal", collide=False)
interactable("ToolWall", "Garage", (-7.0, 1, -11), "Examine tool wall",
             ["Every tool hung in its outline. Rook's system. Rook's rules."],
             ["There's a dent shaped like Rook's head. Rook says it's from the wrench. It's not."], radius=1.2)

# Terminal and Kestrel's glyph
box("TerminalDesk", "Garage", (1.6, 0.9, 0.8), (-5.5, 0.45, -16.9), "DarkMetal")
box("TerminalScreen", "Garage", (1.2, 0.7, 0.05), (-5.5, 1.35, -17.15), "GlowCyan", collide=False)
label("TerminalText", "Garage", (-5.5, 1.35, -17.1), "KESTREL//TERM", "Color(0.05, 0.1, 0.15, 1)", 0.0022)
interactable("Terminal", "Garage", (-5.5, 1, -16.2), "Use terminal",
             ["Kestrel lives here. Mostly. Kestrel is starting to live everywhere."],
             ["KESTREL: Please do not put tea on me again."], radius=1.0)
node("KestrelGlyph", "MeshInstance3D", "Garage", {"transform": tf(-4.2, 1.9, -16.8), "mesh": 'SubResource("GlyphMesh")', "script": f'ExtResource("{BOB}")'})
sub("SphereMesh", "GlyphMesh", {"material": 'SubResource("GlowCyan")', "radius": "0.12", "height": "0.24", "radial_segments": "6", "rings": "3"})
light("GlyphLight", "Garage", (-4.2, 1.9, -16.6), CYAN, 1.0, 3)
interactable("Kestrel", "Garage", (-4.2, 1.2, -16.3), "Talk to Kestrel",
             ["KESTREL: Hello. You are looking at me. I am looking at you. This is nice."],
             ["KESTREL: Rook says I should have a face. I am thinking about it."], codex="Kestrel", radius=0.8)

# Exosuit under a tarp in the back corner
box("SuitFrame", "Garage", (0.9, 1.9, 0.7), (1.5, 0.95, -16.9), "DarkMetal")
box("Tarp", "Garage", (1.1, 1.6, 0.85), (1.5, 1.15, -16.85), "Tarp", collide=False)
label("SuitStencil", "Garage", (1.5, 1.7, -16.4), "MK I", "Color(0.9, 0.9, 0.9, 1)", 0.004)
box("Safe", "Garage", (0.8, 1.0, 0.7), (4.0, 0.8, -17.4), "DarkMetal")
box("SafeDial", "Garage", (0.15, 0.15, 0.03), (4.0, 0.95, -17.04), "Brass", collide=False)
interactable("SafeLook", "Garage", (4.0, 1, -16.6), "Examine the safe",
             ["Marr's old Foundry safe. Fireproof, bombproof, and, Marr swears, Helix-proof."], radius=0.8)
for i, (x, z, h) in enumerate([(-7.2, -7.6, 3), (-6.4, -7.6, 2)]):
    for k in range(h):
        node(f"Tyre{i * 3 + k + 1}", "MeshInstance3D", "Garage", {"transform": tf(x, 0.42 + k * 0.26, z), "mesh": 'SubResource("TyreMesh")'})
sub("TorusMesh", "TyreMesh", {"material": 'SubResource("DarkMetal")', "inner_radius": "0.2", "outer_radius": "0.38"})
interactable("Exosuit", "Garage", (1.5, 1, -16.0), "Examine the tarp",
             ["Mark One. Half a suit. The other half is a plan."],
             ["KESTREL: You promised me you would not test it on yourself."], codex="Exosuit Mk I", radius=0.9)

# Small things worth a look
box("NoodleCartons", "Garage", (0.3, 0.2, 0.2), (7.2, 1.1, -12.9), "Paper", collide=False)
interactable("Cartons", "Garage", (6.6, 1, -13.0), "Examine noodle cartons", ["Dinner. Breakfast. Possibly next Tuesday."], radius=0.6)
box("Photo", "Garage", (0.02, 0.25, 0.35), (7.75, 1.9, -10.8), "Paper", collide=False)
interactable("PhotoInspect", "Garage", (7.0, 1.6, -10.8), "Look at the photo",
             ["Jax, Rook and little Pip at the harbor fair, years ago. Pip won the go-kart race."],
             ["Pip's in Helix Mercy now. Rook doesn't talk about the bills."], codex="Rook", radius=0.6)
box("Radio", "Garage", (0.4, 0.25, 0.2), (7.2, 1.12, -8.0), "DarkMetal", collide=False)
box("RadioDial", "Garage", (0.15, 0.06, 0.01), (7.08, 1.15, -8.0), "GlowAmber", collide=False, yaw=math.pi / 2)
interactable("RadioInspect", "Garage", (6.6, 1, -8.0), "Examine old radio",
             ["Tuned to the race feed. The announcer sounds like a vending machine that learned to shout."], radius=0.6)
node("Extinguisher", "MeshInstance3D", "Garage", {"transform": tf(-7.5, 0.45, -5.0), "mesh": 'SubResource("ExtinguisherMesh")'})
sub("CylinderMesh", "ExtinguisherMesh", {"material": 'SubResource("Red")', "top_radius": "0.12", "bottom_radius": "0.12", "height": "0.7"})
interactable("ExtinguisherInspect", "Garage", (-7.0, 0.8, -5.0), "Examine fire extinguisher", ["Expired. Used twelve times. Still believes in itself."], radius=0.6)
box("Calendar", "Garage", (0.5, 0.6, 0.02), (-2.0, 2.0, -17.78), "Paper", collide=False)
interactable("CalendarInspect", "Garage", (-2.0, 1.4, -17.2), "Read the calendar", ["Rent: overdue. Qualifier: circled four times."], radius=0.6)
box("WindowPane", "Garage", (0.05, 1.0, 1.6), (7.78, 2.6, -6.5), "Window", collide=False)
interactable("WindowInspect", "Garage", (7.0, 1.4, -6.5), "Look out the window", ["The camera across the road is pointed straight at us. It wasn't yesterday."], radius=0.8)

# Event board by the door
box("EventBoard", "Garage", (0.05, 1.2, 1.6), (-7.75, 1.8, -6.5), "DarkMetal", collide=False)
box("EventBoardGlow", "Garage", (0.06, 1.0, 1.4), (-7.72, 1.8, -6.5), "GlowMagenta", collide=False)
label("EventBoardText", "Garage", (-7.66, 1.8, -6.5), "NEXT\nEVENT", "Color(0.05, 0.02, 0.05, 1)", 0.008, yaw=math.pi / 2)
interactable("Board", "Garage", (-7.0, 1.2, -6.5), "Check the event board", ["Next event."], radius=1.0)

# Rook
node("Rook", None, "Garage", {"transform": tf(-0.5, 0.3, -12, yaw=-math.pi / 2), "solid": "true"}, instance=ROOK)
interactable("RookTalk", "Garage", (-0.5, 1, -12), "Talk to Rook", ["ROOK: Spark."], radius=1.2)

# ---------- Snowglobes: hidden memories ----------
mat("Glass", "Color(0.7, 0.9, 1, 0.35)", rough=0.05)
for i, (x, y, z, memory) in enumerate([
        (-57, 0.5, -1.5, "Snowglobe: a tiny garage with a tiny light on. Inside, it is always snowing on Kettle Street."),
        (7.4, 2.6, -17.5, "Snowglobe: the harbor fair. Two kids and a go-kart. You can just make out the number 7."),
        (ALLEY[0] + 3.3, 2.0, 39.4, "Snowglobe: a brass foundry chimney. The snow inside glows faintly amber. That's not glitter.")]):
    node(f"Snowglobe{i+1}", "MeshInstance3D", ".", {"transform": tf(x, y, z), "mesh": 'SubResource("GlobeMesh")', "script": f'ExtResource("{BOB}")'})
    light(f"SnowglobeLight{i+1}", ".", (x, y + 0.3, z), "Color(0.8, 0.9, 1, 1)", 0.6, 2)
    interactable(f"SnowglobeFind{i+1}", ".", (x, y, z), "Pick up snowglobe", [memory], codex=f"Memory {i+1}", radius=0.8)
sub("SphereMesh", "GlobeMesh", {"material": 'SubResource("Glass")', "radius": "0.12", "height": "0.24"})

# The garage roof, where Jax eats noodles and looks up at the Crown.
ROOF = GH + 5
for i, x in enumerate((-5.5, -3.5)):
    node(f"WaterTank{i+1}", "MeshInstance3D", "Garage", {"transform": tf(x, ROOF + 1.0, -15.5), "mesh": 'SubResource("TankMesh")'})
sub("CylinderMesh", "TankMesh", {"material": 'SubResource("Metal")', "top_radius": "0.8", "bottom_radius": "0.8", "height": "2"})
box("DishPole", "Garage", (0.1, 1.2, 0.1), (5, ROOF + 0.6, -14), "Metal", collide=False)
box("Dish", "Garage", (1.2, 1.2, 0.08), (5, ROOF + 1.3, -14), "Metal", collide=False, yaw=0.7)
box("RoofHatchTop", "Garage", (1.3, 0.3, 1.3), (6.5, ROOF + 0.15, -17), "DarkMetal", collide=False)
box("RoofLedge", "Garage", (17, 0.3, 0.3), (0, ROOF + 0.15, GZ0 + 0.1), "Concrete", collide=False)

# Helix's transmitter tower, high above the Kettle. Its red eye can be seen from anywhere on the street.
node("TransmitterTower", "Node3D", ".", {"transform": tf(-22, 0, -34)})
box("Mast", "TransmitterTower", (1.2, 44, 1.2), (0, 22, 0), "DarkMetal", collide=False)
for i, y in enumerate((14, 26, 38)):
    box(f"Ring{i+1}", "TransmitterTower", (3.2 - i * 0.6, 0.3, 3.2 - i * 0.6), (0, y, 0), "Metal", collide=False)
box("Platform", "TransmitterTower", (3.5, 0.3, 3.5), (0, 44, 0), "DarkMetal", collide=False)
box("Beacon", "TransmitterTower", (0.5, 0.5, 0.5), (0, 45, 0), "GlowMagenta", collide=False)
light("BeaconGlow", "TransmitterTower", (0, 45.5, 0), MAGENTA, 3.0, 20)

# ---------- The alley and the back court ----------
# Between the karaoke bar and the clinic, a narrow alley leads to a walled court behind the buildings.
AX0, AX1 = ALLEY
node("BackCourt", "Node3D", ".")
box("AlleyFloor", "BackCourt", (AX1 - AX0, 0.15, 18), ((AX0 + AX1) / 2, 0.075, 29), "Concrete")
box("CourtFloor", "BackCourt", (22, 0.15, 13), (AX0 + 11, 0.075, 40.5), "Concrete")
box("CourtWallSouth", "BackCourt", (22, 6, 0.5), (AX0 + 11, 3, 47), "Brick")
box("CourtWallWest", "BackCourt", (0.5, 6, 10), (AX0 - 0.25, 3, 42), "Brick")
box("CourtWallEast", "BackCourt", (0.5, 6, 14), (AX0 + 22.25, 3, 40), "Brick")
for i, z in enumerate((24, 30, 36)):
    node(f"AlleyLamp{i+1}", "OmniLight3D", "BackCourt", {"transform": tf(AX0 + 0.6, 3.2, z), "light_color": "Color(1, 0.65, 0.3, 1)" if i != 1 else MAGENTA, "light_energy": "1.2", "omni_range": "6"})
    box(f"AlleyLampBox{i+1}", "BackCourt", (0.2, 0.3, 0.2), (AX0 + 0.15, 3.2, z), "GlowAmber" if i != 1 else "GlowMagenta", collide=False)
# Pipes and a dripping vent along the alley wall.
box("Pipe1", "BackCourt", (0.15, 0.15, 18), (AX1 - 0.2, 2.4, 29), "Metal", collide=False)
box("Pipe2", "BackCourt", (0.1, 0.1, 18), (AX1 - 0.2, 2.7, 29), "Brass", collide=False)
box("Dumpster", "BackCourt", (1.8, 1.3, 1.1), (AX1 - 1.0, 0.8, 25), "Tarp")
box("DumpsterLid", "BackCourt", (1.85, 0.08, 1.15), (AX1 - 1.0, 1.48, 25), "DarkMetal", collide=False)
interactable("DumpsterLook", "BackCourt", (AX1 - 1.0, 1, 26.2), "Look in the dumpster",
             ["Helix packaging. A burnt-out Flux cell, still warm. Someone's car died tonight."],
             ["Still Helix packaging. Still warm."], radius=1.2)
for i, (x, z) in enumerate([(AX0 + 3, 38), (AX0 + 3.8, 38.4), (AX0 + 3.3, 39.4)]):
    box(f"Crate{i+1}", "BackCourt", (0.9, 0.9, 0.9), (x, 0.6 + (0.9 if i == 2 else 0), z), "Wood")
# The Guild mural: an old sigil painted on the court wall, half hidden under posters.
sub("TorusMesh", "SigilRing", {"material": 'SubResource("FaintAmber")', "inner_radius": "1.0", "outer_radius": "1.12"})
node("MuralRing", "MeshInstance3D", "BackCourt", {"transform": "Transform3D(1, 0, 0, 0, 0, -1, 0, 1, 0, %s, 2.6, 46.7)" % r(AX0 + 11), "mesh": 'SubResource("SigilRing")'})
for i, angle in enumerate((0.0, 1.05, 2.1)):
    c, sn = math.cos(angle), math.sin(angle)
    node(f"MuralSpoke{i+1}", "MeshInstance3D", "BackCourt", {"transform": "Transform3D(%s, %s, 0, %s, %s, 0, 0, 0, 1, %s, 2.6, 46.7)" % (r(c), r(sn), r(-sn), r(c), r(AX0 + 11)), "mesh": 'SubResource("SpokeMesh")'})
sub("BoxMesh", "SpokeMesh", {"material": 'SubResource("FaintAmber")', "size": "Vector3(2.0, 0.08, 0.02)"})
label("MuralText", "BackCourt", (AX0 + 11, 1.2, 46.68), "THE FOUNDRY REMEMBERS", "Color(0.5, 0.35, 0.2, 1)", 0.01, yaw=math.pi)
light("MuralLight", "BackCourt", (AX0 + 11, 4.5, 45), "Color(1, 0.7, 0.4, 1)", 1.5, 7)
interactable("MuralLook", "BackCourt", (AX0 + 11, 1.2, 45.6), "Look at the mural",
             ["A Guild sigil, painted over and painted back. Someone keeps it alive.",
              "Underneath: THE FOUNDRY REMEMBERS. The paint is new."], codex="The Foundry Guild", radius=1.8)
# The clinic's back door, where Rook comes to see Pip.
box("ClinicDoor", "BackCourt", (1.4, 2.4, 0.1), (AX0 + 17, 1.35, 33.0), "DarkMetal")
label("ClinicDoorSign", "BackCourt", (AX0 + 17, 2.9, 33.1), "HELIX MERCY  //  STAFF", "Color(0.3, 1.5, 1.8, 1)", 0.006)
interactable("ClinicDoorLook", "BackCourt", (AX0 + 17, 1, 34), "Examine the clinic's back door",
             ["Helix Mercy's back door. Rook's bike is usually chained here after midnight.",
              "There's a child's drawing taped inside the window. A car, number 7."], codex="Rook", radius=1.3)
# A credit chip someone dropped, for those who look around.
box("CreditChip", "BackCourt", (0.12, 0.02, 0.08), (AX0 + 20.5, 0.17, 45.5), "GlowCyan", collide=False)
interactable("CreditChipPickup", "BackCourt", (AX0 + 20.5, 0.6, 45.5), "Pick up the credit chip",
             ["A credit chip, wedged behind a pipe. Two hundred credits. Finders keepers."],
             ["Nothing else back there but rust."], radius=1.0)
# A safety floor under the whole block, in case anyone finds a gap.
solid("SafetyFloor", ".", (300, 0.5, 300), (0, -1.0, 10))

# ---------- People on the street ----------
LOOKS = [
    {"top_color": "Color(0.55, 0.12, 0.18, 1)", "bottom_color": "Color(0.1, 0.1, 0.12, 1)", "hair": '"long"', "female": "true", "seam_color": "Color(1, 0.3, 0.6, 1)", "hair_color": "Color(0.1, 0.07, 0.05, 1)"},
    {"top_color": "Color(0.15, 0.2, 0.3, 1)", "bottom_color": "Color(0.25, 0.22, 0.2, 1)", "hair": '"short"', "seam_color": "Color(0, 0, 0, 1)", "skin_color": "Color(0.42, 0.28, 0.2, 1)", "hand_color": "Color(0.42, 0.28, 0.2, 1)"},
    {"top_color": "Color(0.8, 0.75, 0.6, 1)", "bottom_color": "Color(0.2, 0.25, 0.35, 1)", "hair": '"bun"', "female": "true", "seam_color": "Color(0, 0, 0, 1)", "hair_color": "Color(0.35, 0.2, 0.1, 1)", "gear": 'PackedStringArray("backpack")'},
    {"top_color": "Color(0.08, 0.08, 0.1, 1)", "bottom_color": "Color(0.08, 0.08, 0.1, 1)", "hair": '"beanie"', "seam_color": "Color(0.2, 0.9, 1, 1)", "hair_color": "Color(0.15, 0.15, 0.2, 1)"},
    {"top_color": "Color(0.3, 0.3, 0.32, 1)", "bottom_color": "Color(0.12, 0.12, 0.14, 1)", "hair": '"short"', "seam_color": "Color(0, 0, 0, 1)", "hair_color": "Color(0.6, 0.6, 0.6, 1)", "gear": 'PackedStringArray("glasses", "coat")'},
    {"top_color": "Color(0.9, 0.5, 0.1, 1)", "bottom_color": "Color(0.15, 0.15, 0.15, 1)", "hair": '"spiky"', "seam_color": "Color(1, 0.6, 0.1, 1)", "skin_color": "Color(0.9, 0.72, 0.6, 1)", "hand_color": "Color(0.9, 0.72, 0.6, 1)"},
]
node("Pedestrians", "Node3D", ".")
for i, (x, z, distance, speed) in enumerate([(-30, -2.0, 22, 1.3), (20, -2.4, 26, 1.5), (-20, 18.6, 30, 1.2), (30, 17.8, 18, 1.6), (0, 18.9, 40, 1.4), (-45, -1.6, 10, 1.1)]):
    node(f"Walker{i+1}", "Node3D", "Pedestrians", {"transform": tf(x, 0.15, z), "script": f'ExtResource("{WALKER}")', "distance": r(distance), "speed": r(speed)})
    props = {"script": f'ExtResource("{PERSON}")', "solid": "true"}
    props.update(LOOKS[i % len(LOOKS)])
    node("Person", "Node3D", f"Pedestrians/Walker{i+1}", props)
# People standing about: chatting by the karaoke bar, waiting at the clinic.
for i, (x, z, yaw, pose, look) in enumerate([(-27, 19.0, 0.3, '"Idle_Talking"', 1), (-25.8, 18.8, -2.6, '"Idle_FoldArms"', 2), (12, 19.2, 0.0, '"Idle_TalkingPhone"', 4), (36, -3.0, math.pi, '"Idle_LookAround"', 3)]):
    props = {"transform": tf(x, 0.15, z, yaw=yaw), "script": f'ExtResource("{PERSON}")', "idle_animation": pose, "solid": "true"}
    props.update(LOOKS[look])
    node(f"Bystander{i+1}", "Node3D", "Pedestrians", props)

# Parked cars along the south curb.
node("ParkedCars", "Node3D", ".")
for i, (x, color) in enumerate([(-36, "Color(1, 0.6, 0.1, 1)"), (-4, "Color(0.4, 1, 0.4, 1)"), (34, "Color(1, 0.2, 0.7, 1)")]):
    node(f"Parked{i+1}", None, "ParkedCars", {"transform": tf(x, 0.6, 13.6, yaw=math.pi / 2), "freeze": "true", "player_controlled": "false", "neon_color": color}, instance=CAR)

# Floating marker over the next thing to do. The hub script moves it.
node("ObjectiveMarker", "Node3D", ".")
node("Diamond", "Label3D", "ObjectiveMarker", {"text": '"\u25bc"', "font_size": "48", "outline_size": "10", "pixel_size": "0.0009", "billboard": "1", "no_depth_test": "true", "fixed_size": "true", "modulate": "Color(1, 0.8, 0.2, 1)"})
node("Distance", "Label3D", "ObjectiveMarker", {"transform": tf(0, 0.25, 0), "text": "\"\"", "font_size": "28", "outline_size": "8", "pixel_size": "0.0009", "billboard": "1", "no_depth_test": "true", "fixed_size": "true", "modulate": "Color(1, 0.9, 0.6, 1)"})

# ---------- Player and camera ----------
node("Player", None, ".", {"transform": tf(1.5, 0.4, -6, yaw=0.3)}, instance=PLAYER)
node("ChaseCamera", None, ".", {"target": 'NodePath("../Player")', "follow_target_rotation": "false", "min_pitch": "-1.2", "max_pitch": "0.5"}, instance=CAMERA, extra=' node_paths=PackedStringArray("target")')
node("HubHud", None, ".", None, instance=HUD)

# ---------- Rain ----------
sub("ParticleProcessMaterial", "RainProcess", {"emission_shape": "3", "emission_box_extents": "Vector3(62, 1, 15)", "direction": "Vector3(0.1, -1, 0)", "spread": "2.0", "initial_velocity_min": "18.0", "initial_velocity_max": "22.0", "gravity": "Vector3(0, -5, 0)"})
mat("RainMaterial", "Color(0.6, 0.7, 0.9, 0.5)", "Color(0.4, 0.5, 0.7, 1)", 0.6)
sub("BoxMesh", "RainDrop", {"material": 'SubResource("RainMaterial")', "size": "Vector3(0.015, 0.5, 0.015)"})
node("Rain", "GPUParticles3D", ".", {"transform": tf(0, 12, 12), "amount": "9000", "lifetime": "0.8", "visibility_aabb": "AABB(-70, -15, -20, 140, 30, 40)", "process_material": 'SubResource("RainProcess")', "draw_pass_1": 'SubResource("RainDrop")'})

out = "[gd_scene format=3]\n\n" + "\n".join(ext) + "\n\n" + "\n".join(subs) + "\n" + "\n".join(nodes)
open(os.path.join(PROJECT, "hub/hub.tscn"), "w").write(out)
print("ok", len(nodes), "nodes")
