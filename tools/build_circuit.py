# Writes levels/circuit/circuit.tscn. Run from anywhere: python3 tools/build_circuit.py
# The scene is generated so the layout can be tweaked in one place and rebuilt.
import os
PROJECT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
import math, random

random.seed(7)
S = 1.4
pts = [(0,0),(80,0),(140,10),(165,55),(140,100),(90,95),(60,60),(20,75),(-20,115),(-70,105),(-95,60),(-70,10)]
pts = [(x*S, z*S) for x, z in pts]
n = len(pts)
tang = []
for i in range(n):
    a, b = pts[(i-1) % n], pts[(i+1) % n]
    tang.append(((b[0]-a[0])/6, (b[1]-a[1])/6))

def bez(i, t):
    p0 = pts[i]; p3 = pts[(i+1) % n]
    p1 = (p0[0]+tang[i][0], p0[1]+tang[i][1])
    p2 = (p3[0]-tang[(i+1)%n][0], p3[1]-tang[(i+1)%n][1])
    u = 1-t
    return tuple(u**3*p0[k] + 3*u*u*t*p1[k] + 3*u*t*t*p2[k] + t**3*p3[k] for k in range(2))

samples = []
for i in range(n):
    for j in range(100):
        samples.append(bez(i, j/100))
dists = [0.0]
for i in range(1, len(samples)):
    dists.append(dists[-1] + math.dist(samples[i], samples[i-1]))
total = dists[-1] + math.dist(samples[-1], samples[0])

def at(d):
    d %= total
    for i in range(len(samples)):
        if dists[i] >= d:
            break
    p = samples[i]; q = samples[(i+1) % len(samples)]
    dx, dz = q[0]-p[0], q[1]-p[1]
    l = math.hypot(dx, dz)
    return p, (dx/l, dz/l)

def r(v): return f"{round(v, 4):g}"

def yaw_t(fx, fz, x, y, z):
    # basis with +Z = (fx, 0, fz)
    # rows: [[cos,0,sin],[0,1,0],[-sin,0,cos]] with z column = (sin, 0, cos)
    s, c = fx, fz
    return f"Transform3D({r(c)}, 0, {r(s)}, 0, 1, 0, {r(-s)}, 0, {r(c)}, {r(x)}, {r(y)}, {r(z)})"

def too_close(x, z, margin):
    return min(math.dist((x, z), p) for p in samples[::5]) < margin

data = []
for i in range(n):
    p = pts[i]; t = tang[i]
    data += [-t[0], 0, -t[1], t[0], 0, t[1], p[0], 0, p[1]]
curve_data = ", ".join(r(v) for v in data)
tilts = ", ".join("0" for _ in range(n))

out = []
add = out.append
add('''[gd_scene format=3]

[ext_resource type="PackedScene" path="res://vehicles/car/car.tscn" id="1_car"]
[ext_resource type="PackedScene" path="res://camera/chase_camera.tscn" id="2_camera"]
[ext_resource type="PackedScene" path="res://props/neon_pillar.tscn" id="3_pillar"]
[ext_resource type="Environment" path="res://levels/night_environment.tres" id="4_environment"]
[ext_resource type="Script" path="res://race/race.gd" id="5_race"]
[ext_resource type="PackedScene" path="res://race/race_hud.tscn" id="6_hud"]
[ext_resource type="Script" path="res://vehicles/car/rival_driver.gd" id="7_driver"]
[ext_resource type="Shader" path="res://props/building.gdshader" id="8_building"]
[ext_resource type="PackedScene" path="res://props/street_light.tscn" id="9_light"]
[ext_resource type="Script" path="res://race/overclock.gd" id="10_overclock"]

[sub_resource type="Curve3D" id="Curve3D_track"]
closed = true
bake_interval = 1.0
_data = {
"points": PackedVector3Array(''' + curve_data + '''),
"tilts": PackedFloat32Array(''' + tilts + ''')
}
point_count = ''' + str(n) + '''

[sub_resource type="StandardMaterial3D" id="Material_asphalt"]
albedo_color = Color(0.1, 0.1, 0.12, 1)
roughness = 0.25

[sub_resource type="StandardMaterial3D" id="Material_ground"]
albedo_color = Color(0.05, 0.05, 0.06, 1)
roughness = 0.6

[sub_resource type="StandardMaterial3D" id="Material_magenta"]
albedo_color = Color(1, 0.1, 0.55, 1)
emission_enabled = true
emission = Color(1, 0.1, 0.55, 1)
emission_energy_multiplier = 3.0

[sub_resource type="StandardMaterial3D" id="Material_cyan"]
albedo_color = Color(0, 0.9, 1, 1)
emission_enabled = true
emission = Color(0, 0.9, 1, 1)
emission_energy_multiplier = 3.0

[sub_resource type="StandardMaterial3D" id="Material_white_line"]
albedo_color = Color(1, 1, 1, 1)
emission_enabled = true
emission = Color(1, 1, 1, 1)
emission_energy_multiplier = 1.5

[sub_resource type="StandardMaterial3D" id="Material_metal"]
albedo_color = Color(0.15, 0.15, 0.18, 1)
metallic = 0.8
roughness = 0.3

[sub_resource type="PlaneMesh" id="PlaneMesh_ground"]
material = SubResource("Material_ground")
size = Vector2(900, 900)

[sub_resource type="BoxShape3D" id="BoxShape3D_ground"]
size = Vector3(900, 1, 900)

[sub_resource type="BoxMesh" id="BoxMesh_start_line"]
material = SubResource("Material_white_line")
size = Vector3(1.2, 0.02, 18)

[sub_resource type="BoxMesh" id="BoxMesh_gantry_post"]
material = SubResource("Material_metal")
size = Vector3(1, 9, 1)

[sub_resource type="BoxMesh" id="BoxMesh_gantry_beam"]
material = SubResource("Material_metal")
size = Vector3(1.5, 1.6, 22)

[sub_resource type="BoxMesh" id="BoxMesh_gantry_strip"]
material = SubResource("Material_magenta")
size = Vector3(1.6, 0.15, 22)

[sub_resource type="ShaderMaterial" id="Material_tower_cyan"]
render_priority = 0
shader = ExtResource("8_building")
shader_parameter/window_color = Color(0.4, 0.8, 1, 1)
shader_parameter/accent_color = Color(1, 0.2, 0.6, 1)

[sub_resource type="ShaderMaterial" id="Material_tower_amber"]
render_priority = 0
shader = ExtResource("8_building")
shader_parameter/window_color = Color(1, 0.7, 0.35, 1)
shader_parameter/accent_color = Color(0.3, 0.9, 1, 1)
shader_parameter/lit_amount = 0.25

[sub_resource type="BoxMesh" id="BoxMesh_tower"]
size = Vector3(1, 1, 1)

[sub_resource type="BoxShape3D" id="BoxShape3D_tower"]
size = Vector3(1, 1, 1)

[sub_resource type="BoxMesh" id="BoxMesh_stand"]
material = SubResource("Material_metal")
size = Vector3(60, 1, 4)

[node name="Circuit" type="Node3D"]

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = ExtResource("4_environment")

[node name="Moonlight" type="DirectionalLight3D" parent="."]
transform = Transform3D(0.866025, -0.321394, 0.383022, 0, 0.766044, 0.642788, -0.5, -0.55667, 0.663414, 0, 50, 0)
light_color = Color(0.5, 0.6, 1, 1)
light_energy = 0.8
shadow_enabled = true
directional_shadow_max_distance = 150.0

[node name="Ground" type="StaticBody3D" parent="."]

[node name="CollisionShape3D" type="CollisionShape3D" parent="Ground"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.8, 0)
shape = SubResource("BoxShape3D_ground")

[node name="Mesh" type="MeshInstance3D" parent="Ground"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.3, 0)
mesh = SubResource("PlaneMesh_ground")

[node name="RaceLine" type="Path3D" parent="."]
curve = SubResource("Curve3D_track")

[node name="Road" type="CSGPolygon3D" parent="."]
use_collision = true
polygon = PackedVector2Array(-10.6, 1, -10, 1, -10, 0, 10, 0, 10, 1, 10.6, 1, 10.6, -0.5, -10.6, -0.5)
mode = 2
path_node = NodePath("../RaceLine")
path_interval_type = 0
path_interval = 2.0
path_rotation = 1
path_joined = true
material = SubResource("Material_asphalt")

[node name="LeftWallNeon" type="CSGPolygon3D" parent="."]
polygon = PackedVector2Array(-10.5, 1, -10.1, 1, -10.1, 1.12, -10.5, 1.12)
mode = 2
path_node = NodePath("../RaceLine")
path_interval_type = 0
path_interval = 2.0
path_rotation = 1
path_joined = true
material = SubResource("Material_magenta")

[node name="RightWallNeon" type="CSGPolygon3D" parent="."]
polygon = PackedVector2Array(10.1, 1, 10.5, 1, 10.5, 1.12, 10.1, 1.12)
mode = 2
path_node = NodePath("../RaceLine")
path_interval_type = 0
path_interval = 2.0
path_rotation = 1
path_joined = true
material = SubResource("Material_cyan")

[node name="CenterLine" type="CSGPolygon3D" parent="."]
polygon = PackedVector2Array(-0.15, 0.01, 0.15, 0.01, 0.15, 0.02, -0.15, 0.02)
mode = 2
path_node = NodePath("../RaceLine")
path_interval_type = 0
path_interval = 2.0
path_rotation = 1
path_joined = true
material = SubResource("Material_white_line")
''')

# Start / finish gantry at offset 0, the track runs along +X there.
p, f = at(0)
add(f'''[node name="StartGantry" type="Node3D" parent="."]
transform = {yaw_t(f[0], f[1], p[0], 0, p[1])}

[node name="StartLine" type="MeshInstance3D" parent="StartGantry"]
transform = Transform3D(0, 0, 1, 0, 1, 0, -1, 0, 0, 0, 0.01, 0)
mesh = SubResource("BoxMesh_start_line")

[node name="LeftPost" type="MeshInstance3D" parent="StartGantry"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 11, 4.5, 0)
mesh = SubResource("BoxMesh_gantry_post")

[node name="RightPost" type="MeshInstance3D" parent="StartGantry"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -11, 4.5, 0)
mesh = SubResource("BoxMesh_gantry_post")

[node name="Beam" type="MeshInstance3D" parent="StartGantry"]
transform = Transform3D(0, 0, 1, 0, 1, 0, -1, 0, 0, 0, 8.5, 0)
mesh = SubResource("BoxMesh_gantry_beam")

[node name="BeamStrip" type="MeshInstance3D" parent="StartGantry"]
transform = Transform3D(0, 0, 1, 0, 1, 0, -1, 0, 0, 0, 7.6, 0)
mesh = SubResource("BoxMesh_gantry_strip")

[node name="Sign" type="Label3D" parent="StartGantry"]
transform = Transform3D(-1, 0, 0, 0, 1, 0, 0, 0, -1, 0, 8.5, -0.8)
pixel_size = 0.02
modulate = Color(1.6, 0.3, 1, 1)
text = "KETTLE CIRCUIT"
font_size = 64
outline_size = 0

[node name="SignBack" type="Label3D" parent="StartGantry"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 8.5, 0.8)
pixel_size = 0.02
modulate = Color(1.6, 0.3, 1, 1)
text = "FINISH"
font_size = 64
outline_size = 0
''')

# Grandstand beside the main straight.
p, f = at(60)
side = (-f[1], f[0])
for k in range(6):
    d = 20 + k * 3
    add(f'''[node name="Stand{k+1}" type="MeshInstance3D" parent="."]
transform = {yaw_t(side[0], side[1], p[0] + side[0] * d, 0.5 + k * 1.2, p[1] + side[1] * d)}
mesh = SubResource("BoxMesh_stand")
''')
add(f'''[node name="StandSign" type="Label3D" parent="."]
transform = {yaw_t(-side[0], -side[1], p[0] + side[0] * 37, 10, p[1] + side[1] * 37)}
pixel_size = 0.03
modulate = Color(0.3, 1.5, 1.8, 1)
text = "NEON HARBOR GRAND PRIX"
font_size = 64
outline_size = 0
''')

# Street lights along both sides of the track.
add('[node name="StreetLights" type="Node3D" parent="."]\n')
count = 0
d = 15.0
while d < total - 10:
    p, f = at(d)
    side_sign = 1 if count % 2 == 0 else -1
    nx, nz = -f[1] * side_sign, f[0] * side_sign
    x, z = p[0] + nx * 12, p[1] + nz * 12
    count += 1
    add(f'''[node name="StreetLight{count}" parent="StreetLights" instance=ExtResource("9_light")]
transform = {yaw_t(-nx, -nz, x, 0, z)}
''')
    d += 35

# Neon pillars a little further out.
add('[node name="Pillars" type="Node3D" parent="."]\n')
colors = ["Color(0, 0.9, 1, 1)", "Color(1, 0.65, 0.1, 1)", "Color(1, 0.1, 0.55, 1)"]
count = 0
d = 30.0
while d < total:
    p, f = at(d)
    for side_sign in (1, -1):
        nx, nz = -f[1] * side_sign, f[0] * side_sign
        x, z = p[0] + nx * 22, p[1] + nz * 22
        if too_close(x, z, 18):
            continue
        count += 1
        add(f'''[node name="NeonPillar{count}" parent="Pillars" instance=ExtResource("3_pillar")]
transform = {yaw_t(-nx, -nz, x, 0, z)}
color = {colors[count % 3]}
''')
    d += 70

# A ring of towers around the circuit.
add('[node name="City" type="Node3D" parent="."]\n')
count = 0
attempts = 0
placed = []
while count < 70 and attempts < 3000:
    attempts += 1
    x = random.uniform(-260, 360)
    z = random.uniform(-150, 300)
    w = random.uniform(14, 30)
    dpt = random.uniform(14, 30)
    h = random.choice([random.uniform(20, 45), random.uniform(40, 110)])
    if too_close(x, z, max(w, dpt) * 0.75 + 30):
        continue
    if any(math.dist((x, z), q) < 30 for q in placed):
        continue
    placed.append((x, z))
    count += 1
    material = "Material_tower_cyan" if random.random() < 0.6 else "Material_tower_amber"
    add(f'''[node name="Tower{count}" type="StaticBody3D" parent="City"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {r(x)}, {r(h / 2 - 0.3)}, {r(z)})

[node name="CollisionShape3D" type="CollisionShape3D" parent="City/Tower{count}"]
transform = Transform3D({r(w)}, 0, 0, 0, {r(h)}, 0, 0, 0, {r(dpt)}, 0, 0, 0)
shape = SubResource("BoxShape3D_tower")

[node name="Mesh" type="MeshInstance3D" parent="City/Tower{count}"]
transform = Transform3D({r(w)}, 0, 0, 0, {r(h)}, 0, 0, 0, {r(dpt)}, 0, 0, 0)
mesh = SubResource("BoxMesh_tower")
surface_material_override/0 = SubResource("{material}")
''')
    if random.random() < 0.3:
        sign = random.choice([("HELIX", "Color(1.6, 0.3, 1, 1)"), ("ARCANETICS", "Color(1.8, 1.1, 0.3, 1)"), ("FLUX//NOW", "Color(0.3, 1.5, 1.8, 1)"), ("OVERCLOCK TRAFFIC SYSTEMS", "Color(1.6, 0.2, 0.4, 1)")])
        add(f'''[node name="Sign" type="Label3D" parent="City/Tower{count}"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, {r(h / 2 - 4)}, {r(dpt / 2 + 0.1)})
pixel_size = 0.04
modulate = {sign[1]}
text = "{sign[0]}"
font_size = 64
outline_size = 0
double_sided = false
''')

# Cars on the grid, behind the start line.
add('[node name="Cars" type="Node3D" parent="."]\n')
grid = [("Nova", 10, 3.5, "Color(1, 0.1, 0.55, 1)", 1.05, -2.0),
        ("Sable", 17, -3.5, "Color(1, 0.75, 0.15, 1)", 1.0, 2.5),
        ("Jax", 24, 3.5, None, 0, 0),
        ("Dex", 31, -3.5, "Color(0.2, 1, 0.35, 1)", 0.95, -1.0)]
for name, back, lateral, color, skill, lane in grid:
    p, f = at(total - back)
    nx, nz = -f[1], f[0]
    x, z = p[0] + nx * lateral, p[1] + nz * lateral
    add(f'''[node name="{name}" parent="Cars" instance=ExtResource("1_car")]
transform = {yaw_t(f[0], f[1], x, 0.6, z)}''')
    if color:
        add(f'''player_controlled = false
neon_color = {color}

[node name="RivalDriver" type="Node" parent="Cars/{name}" node_paths=PackedStringArray("race_line")]
script = ExtResource("7_driver")
race_line = NodePath("../../../RaceLine")
skill = {skill}
lane_offset = {lane}
''')
    else:
        add('')

add('''[node name="ChaseCamera" parent="." node_paths=PackedStringArray("target") instance=ExtResource("2_camera")]
target = NodePath("../Cars/Jax")

[node name="RaceHud" parent="." instance=ExtResource("6_hud")]

[node name="Race" type="Node" parent="." node_paths=PackedStringArray("race_line", "cars", "hud")]
script = ExtResource("5_race")
race_line = NodePath("../RaceLine")
cars = NodePath("../Cars")
hud = NodePath("../RaceHud")

[node name="Overclock" type="Node" parent="." node_paths=PackedStringArray("race")]
script = ExtResource("10_overclock")
race = NodePath("../Race")
''')

open(os.path.join(PROJECT, "levels/circuit/circuit.tscn"), "w").write("\n".join(out))
print("track length", round(total), "towers", count)
