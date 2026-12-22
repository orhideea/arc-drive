# Records the narrated lines of the videos with the voices built into macOS.
# Lines that have a "voice" file in story/cutscenes.json are read by `say`, then
# converted to WAV in audio/voice/. Lines already recorded are skipped.
# Run after build_cutscenes.py: python3 tools/make_voices.py
import glob, json, os, subprocess

# The narrator is Dr. Marr, so they share a voice, and so does Kestrel.
VOICES = {"NARRATOR": "Moira", "MARR": "Moira", "KESTREL": "Moira", "JAX": "Daniel",
          "HELIX ADVERT": "Samantha", "SOL": "Karen", "AUREL": "Rishi", "CORIN": "Ralph"}

os.makedirs("audio/voice", exist_ok=True)
for story_file in ["story/cutscenes.json"] + sorted(glob.glob("story/act*/cutscenes.json")):
    for cutscene in json.load(open(story_file)).values():
        for panel in cutscene["panels"]:
            for line in panel["lines"]:
                if "voice" not in line:
                    continue
                path = line["voice"].replace("res://", "")
                if os.path.exists(path):
                    continue
                voice = next(v for speaker, v in VOICES.items() if line["speaker"].startswith(speaker))
                spoken = path.replace(".wav", ".aiff")
                subprocess.run(["say", "-v", voice, "-r", "165", "-o", spoken, line["text"]], check=True)
                subprocess.run(["afconvert", "-f", "WAVE", "-d", "LEI16", spoken, path], check=True)
                os.remove(spoken)
                print(path)
