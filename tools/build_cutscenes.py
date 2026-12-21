# Turns the Act 1 script (exported from the script doc) into story/cutscenes.json,
# adding a camera, the staged cast and lighting for each panel.
import json, re

text = open("/private/tmp/claude-501/-Users-floaredecolt-Projects-arc-drive/0de5f039-5f1c-4f21-a8ee-8b1683c26d72/scratchpad/act1.txt").read()
start = text.index("### Cutscene intro")
end = text.index("## Missions")
script = text[start:end]

F = 0.3  # garage floor height
def at(who, x, z, look, pose="Idle", y=F):
    return {"who": who, "at": [x, y, z], "look": [look[0], look[1]], "pose": pose}

STAGING = {
 "intro": [
  dict(camera=[[-30, 2, 22], [10, 16, -60]], cast=[]),
  dict(camera=[[2.6, 1.8, -8.4], [6.6, 1.3, -11.4]], cast=[at("jax", 6.3, -11, (7.1, -11), "Counter_Idle")]),
  dict(camera=[[6.3, 1.6, -9.4], [7.1, 1.25, -10.2]], cast=[at("jax", 6.3, -10.9, (7.1, -10.4), "Interact")]),
  dict(camera=[[6.6, 1.4, -9.7], [7.1, 1.25, -10.2]], cast=[]),
  dict(camera=[[7.0, 1.7, -9.9], [6.3, 1.55, -10.5]], cast=[at("jax", 6.2, -10.5, (7.1, -10.2), "Idle_Tired")]),
  dict(camera=[[1.5, 1.6, 9], [4, 6, 16.3]], cast=[]),
  dict(camera=[[0, 2.2, -14], [0, 1.4, -4]], cast=[at("rook", 0, -4.9, (0, -10), "Idle_Talking"), at("jax", 4.2, -9.5, (0, -5), "Idle_FoldArms")]),
  dict(camera=[[3, 1.9, -7], [6.4, 1.3, -10]], cast=[at("rook", 5, -8.5, (7.1, -10.2), "Surprise"), at("jax", 6.2, -11.4, (5, -8.5), "Idle_Talking")]),
  dict(camera=[[4, 6, 15.6], [0, 1, -4]], cast=[at("rook", 0.6, -4.6, (0, -10), "Interact")], screen="overclock"),
 ],
 "invitation": [
  dict(camera=[[0.5, 2.6, -4.6], [1.5, 1.0, -11]], cast=[at("jax", -1.4, -9.6, (-3, -11), "Fixing_Kneeling"), at("rook", 6.3, -12.2, (7.1, -12.2), "Counter_Idle")]),
  dict(camera=[[0, 1.7, -8.8], [0, 1.5, -4.5]], cast=[at("marr", 0, -4.7, (0, -10), "Idle_FoldArms")]),
  dict(camera=[[4, 1.8, -8], [6.7, 1.3, -10.2]], cast=[at("marr", 6.1, -9.0, (7.1, -10.2), "Idle"), at("jax", 6.3, -11.3, (7.1, -10.2), "Idle_Talking")]),
  dict(camera=[[1.5, 1.8, -11.5], [4.5, 1.4, -9]], cast=[at("jax", 5.5, -11, (2, -9)), at("rook", 3.6, -8, (7.8, -6.5), "Idle_LookAround")]),
  dict(camera=[[-5.5, 1.6, -14.8], [-5.5, 1.3, -17.15]], cast=[], screen="overclock"),
  dict(camera=[[-2, 2.2, -10], [-5.5, 1.3, -16]], cast=[at("jax", -5.5, -14.6, (-5.5, -17)), at("rook", -3.8, -13.4, (-5.5, -17), "Idle_FoldArms"), at("marr", -7.0, -12.3, (-5.5, -17), "Idle")], screen="overclock"),
  dict(camera=[[-5.4, 1.7, -15.9], [-5.5, 1.6, -14.5]], cast=[at("jax", -5.5, -14.5, (-5.5, -17), "Idle_Talking")], screen="overclock"),
  dict(camera=[[-5.5, 1.5, -15.4], [-5.5, 1.3, -17.15]], cast=[], screen="overclock"),
  dict(camera=[[0, 2, -13], [0, 1.4, -4.5]], cast=[at("marr", 0, -4.4, (0, 5), "Walk"), at("jax", 1.5, -9, (0, -4.4), "Idle_FoldArms"), at("rook", -1.2, -9.5, (0, -4.4), "Idle_Talking")]),
 ],
 "ambush": [
  dict(camera=[[-2.6, 1.3, -8.6], [-6, 0.8, -8.6]], cast=[at("jax", -6.2, -8, (0, -8), "GroundSit_Idle"), at("rook", -6.2, -9.3, (0, -9.3), "GroundSit_Idle")]),
  dict(camera=[[4, 2.6, -6], [-2, 1, -10]], cast=[at("jax", -2, -8, (0, -4), "Idle_LookAround"), at("rook", -0.5, -9.2, (0, -4), "Surprise")], lights="off"),
  dict(camera=[[3, 1.7, -2.2], [0, 1.5, 6]], cast=[at("vey", 0, 4, (0, -4), "Drink", 0.15)] + [at("trooper", x, z, (0, -4), "Pistol_Idle", 0) for x, z in ((-2, 6.5), (2, 6.5), (-3.5, 8.5), (3.5, 8.5))], lights="off"),
  dict(camera=[[0, 1.8, -12], [0, 1.4, -4]], cast=[at("jax", -1, -8, (0, -4), "Idle_Shield"), at("rook", 1.1, -8.5, (0, -4), "Surprise")], lights="off", sparks=True),
  dict(camera=[[-2, 2, -13], [-4, 1.2, -8]], cast=[at("vey", 0, -5.5, (0, -10), "Idle"), at("trooper", -2.2, -6.6, (0, -3), "Hit_Head"), at("trooper", -6.4, -11, (-7.7, -11), "Push"), at("rook", -7.2, -11, (0, -11), "Hit_Chest")], lights="off"),
  dict(camera=[[2.6, 1.8, -13.2], [0, 1.5, -7]], cast=[at("vey", 0, -7, (2, -12), "Idle_Talking"), at("jax", 2, -12, (0, -7), "Idle_Shield")], lights="off"),
  dict(camera=[[3.6, 1.7, -13.4], [5.8, 1.1, -16]], cast=[at("jax", 4.6, -14.6, (2, -8), "Idle_LookAround")], lights="off"),
  dict(camera=[[4.5, 1.0, -14.5], [0.5, 1.5, -6]], cast=[at("jax_suit", 2, -12, (0, -6), "Idle_Shield"), at("vey", 0, -6.5, (2, -12), "Idle_FoldArms")] + [at("trooper", x, z, (2, -12), "Pistol_Aim_Neutral") for x, z in ((-2.2, -6), (2.3, -5.6), (-0.9, -5))], lights="off"),
 ],
 "ending": [
  dict(camera=[[1.8, 1.7, -7.4], [-1, 1, -10]], cast=[at("vey", -1.6, -10, (2, -10), "GroundSit_Idle"), at("jax_suit", 0.6, -10.2, (-1.6, -10), "Idle_Tired")], lights="off"),
  dict(camera=[[-0.5, 1.0, -10.1], [-1.6, 0.95, -10]], cast=[at("vey", -1.6, -10, (2, -10), "GroundSit_Idle")], lights="off", screen="overclock"),
  dict(camera=[[-3.5, 1.4, -9.5], [-6.6, 0.8, -11.4]], cast=[at("rook", -7.0, -11.5, (0, -11.5), "GroundSit_Idle"), at("jax_suit", -5.8, -11.3, (-7, -11.5), "Crouch_Idle")], lights="off"),
  dict(camera=[[-4.6, 1.8, -13.6], [-5.5, 1.3, -17]], cast=[at("jax_suit", -5.5, -14.7, (-5.5, -17))], lights="off"),
  dict(camera=[[-0.8, 1.8, -8.5], [1.5, 1.4, 4]], cast=[at("jax_suit", 0, -4.7, (0, 5), "Idle_Tired"), at("rook", 2.5, 3.5, (20, 3.5), "Walk", 0)]),
  dict(camera=[[10.7, 1.75, 9.3], [10, 1.55, 10]], cast=[at("rook", 10, 10, (10.7, 9.3), "Idle_TalkingPhone", 0)]),
  dict(camera=[[4.2, 1.7, -8.6], [6.4, 1.4, -10.4]], cast=[at("jax", 6.2, -10.3, (7.1, -10.2), "Idle_Torch")]),
  dict(camera=[[-4, 1.6, 16], [-12, 28.5, -6]], cast=[at("hex", -12, -6, (-4, 16), "Crouch_Idle", 28)]),
  dict(camera=None, cast=[]),
 ],
}

TAG_NAMES = {"jax": "JAX", "jax_suit": "JAX", "rook": "ROOK", "marr": "DR. ILSE MARR", "vey": "CORSO VEY", "hex": "HEX"}

def condition(note):
    note = note.lower()
    if "top three" in note: return "top3"
    if "fourth" in note: return "not_top3"
    if "won" in note: return "won"
    if "lost" in note: return "lost"
    return ""

cutscenes = {}
blocks = re.split(r"^### Cutscene ", script, flags=re.M)[1:]
for block in blocks:
    head, *rest = block.split("\n")
    cid = head.split(" ")[0]
    title = re.search(r"“(.+?)”", head).group(1)
    panels = []
    for chunk in re.split(r"^Panel \d+ · ", "\n".join(rest), flags=re.M)[1:]:
        rows = [r.strip() for r in chunk.strip().split("\n") if r.strip()]
        header, visual, body = rows[0], rows[1], rows[2:]
        panel = {"place": header.split(" · In frame")[0], "visual": visual, "sfx": "", "tags": [], "lines": []}
        for row in body:
            if row.startswith("(") and row.endswith(")"):
                panel["lines"].append({"speaker": "CAPTION", "text": row.strip("()")})
                continue
            speaker, _, words = row.partition(": ")
            if speaker == "SFX":
                panel["sfx"] = (panel["sfx"] + " " + words).strip()
            elif speaker == "NAME TAG":
                name, _, role = words.partition(" / ")
                panel["tags"].append({"name": name, "role": role})
            else:
                line = {"speaker": speaker, "text": words}
                note = re.search(r"\((.+?)\)", speaker)
                if note and condition(note.group(1)):
                    line["if"] = condition(note.group(1))
                    line["speaker"] = speaker[:note.start()].strip()
                panel["lines"].append(line)
        panels.append(panel)
    staging = STAGING[cid]
    assert len(staging) == len(panels), (cid, len(panels))
    for panel, stage in zip(panels, staging):
        panel.update({k: v for k, v in stage.items()})
        tagged = [t["name"] for t in panel["tags"]]
        for actor in panel["cast"]:
            if TAG_NAMES.get(actor["who"]) in tagged:
                actor["label"] = TAG_NAMES[actor["who"]]
    cutscenes[cid] = {"title": title, "panels": panels}

out = "/Users/floaredecolt/Projects/arc-drive/story/cutscenes.json"
json.dump(cutscenes, open(out, "w"), indent=1, ensure_ascii=False)
print({k: len(v["panels"]) for k, v in cutscenes.items()})
