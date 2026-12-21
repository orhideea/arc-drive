# Collects the character cards from every act's script (exported from the script doc
# as Markdown) into story/characters.json, which the game's character cards read.
# Run: python3 tools/build_characters.py story/act1_script.md story/act2_script.md ...
import json
import re
import sys

cards = {}
for path in sys.argv[1:]:
    text = open(path, encoding="utf-8").read()
    if "### Character cards" not in text:
        continue
    section = text.split("### Character cards", 1)[1]
    section = re.split(r"^##+ ", section, maxsplit=1, flags=re.M)[0]
    card = None
    for line in section.split("\n"):
        heading = re.match(r"^\*\*(.+?)\*\* · (.+)$", line.strip())
        if heading:
            name = heading.group(1)
            card = {"name": name, "details": heading.group(2).replace(" · ", "  ·  ")}
            cards[name] = card
            continue
        field = re.match(r"^(Who|Wants|To Jax): (.+)$", line.strip())
        if field and card:
            card[field.group(1).lower().replace(" ", "_")] = field.group(2)

out = "story/characters.json"
json.dump(cards, open(out, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
print(len(cards), "cards:", ", ".join(cards))
