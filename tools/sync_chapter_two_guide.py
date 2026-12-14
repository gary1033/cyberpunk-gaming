"""Refresh the local, offline chapter two guide from the actual game data."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests"))
from test_story_progression import extract_array_block, extract_chapter_block

GUIDE = ROOT / "docs/chapter-two-routes.html"
DATA = re.compile(r'(<script type="application/json" id="case-data">).*?(</script>)', re.S)


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


def dialogue(data, name):
    block = extract_array_block(data, name)
    return json.loads(re.sub(r",(?=\s*[\]}])", "", block))


def choice_digest(game):
    # A numeric reference in the walkthrough must never point to a reordered choice.
    key = [[q["prompt"], [[opt["text"], opt["next"]] for opt in q["options"]]] for q in game["choices"]]
    return sha256(json.dumps(key, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()


def build_index(include_runs=True):
    chapter = json.loads(extract_chapter_block(read("scripts/data/case_data.gd"), 2))
    locations = chapter["locations"]
    text = read("scripts/data/dialogue_data.gd")
    scene_ids = re.findall(r'^\s*"(ch2_\w+)"\s*:\s*\[', text, re.M)
    scenes = {key: dialogue(text, key) for key in scene_ids}
    speakers = {}
    for row in (row for scene in scenes.values() for row in scene):
        if name := row.get("name"):
            speakers.setdefault(row["speaker"], name)
    speakers.update(narrator="旁白", kai="凱", snake="蛇女", ghost="幽靈")
    items, inherited = {}, {}
    for key, block in re.findall(r'"(\w+)"\s*:\s*(\{[^{}]+?\})', read("scripts/data/evidence_data.gd")):
        if re.search(r'"chapter"\s*:\s*1\b', block):
            inherited[key] = json.loads(block)["name"]
        if not re.search(r'"chapter"\s*:\s*2\b', block):
            continue
        record = json.loads(block)
        items[key] = {"name": record["name"], "icon": record.get("preferred_icon", record.get("icon", key)),
                      "summary": record["description"], "reading": record.get("eye_reading", ""), "from": []}
    actions = {}
    destinations = {}
    scans = {}
    findings = {}
    for place_id, place in locations.items():
        if scene_id := place.get("initial_dialogue"):
            destinations[scene_id] = place_id
        for action in place.get("story_actions", []):
            scene_id = action["dialogue"]
            destinations[scene_id] = place_id
            actions[scene_id] = action["title"]
            if "scan_flag" in action:
                scans[action["id"]] = {"name": action["title"], "place": place_id,
                                       "image": action["scan_visual"], "description": action["scan_preview"],
                                       "hint": place["search_hint"], "summary": action["scan_summary"]}
            if "finding" in action:
                findings[action["id"]] = {"name": action["title"], "place": place_id,
                                           "items": action["requires_evidences"], "result": action["finding"],
                                           "trigger": action["requires_flag"], "echo": []}
    for scene_id in re.findall(r'^\s*"(ch3_\w+)"\s*:\s*\[', text, re.M):
        for row in dialogue(text, scene_id):
            flag = row.get("requires_flag", "")
            if flag.endswith("_done") and flag[:-5] in findings:
                findings[flag[:-5]]["echo"].append({"scene": scene_id, "text": row["text"], "speaker": row["speaker"]})
    choices = []
    for key, rows in scenes.items():
        for row in rows:
            for event in [row] + row.get("choices", []):
                if (item := event.get("give_evidence")) in items:
                    origin = [destinations[key], event["evidence_source"]]
                    if origin not in items[item]["from"]:
                        items[item]["from"].append(origin)
            if not row.get("choices"):
                continue
            options = []
            for option in row["choices"]:
                jump = option["next"]
                reply = next((r for r in rows if r.get("label") == jump), {})
                options.append({"text": option["text"], "next": jump, "reply": reply.get("text", ""),
                                "speaker": reply.get("speaker", ""), "gate": {k: v for k, v in option.items()
                                                                               if k.startswith("requires_")}})
            choices.append({"id": key, "place": destinations[key], "title": actions.get(key, "首次到訪"),
                            "speaker": row["speaker"], "prompt": row["text"], "options": options})
    music = [{k: song[k] for k in ("file", "title", "bpm")}
             for song in json.loads(read("assets/audio/bgm/manifest.json"))
             if song.get("source") == "tools/compose_chapter_two.py"]
    endings = [{"cg": row["show_cg"], "line": row["text"], "speaker": row["speaker"],
                "when": row.get("requires_decisions", row.get("requires_flag"))}
               for row in scenes["ch2_conclude_investigation"] if "show_cg" in row]
    places = {key: {"name": place["name"], "to": place["connections"],
                    "actions": list(dict.fromkeys(action["title"] for action in place["story_actions"]))}
              for key, place in locations.items()}
    game = dict(places=places, items=items, scans=scans, findings=findings, music=music, endings=endings,
                speakers=speakers, choices=choices)
    if include_runs:
        report = json.loads(read("docs/verification/V0.28/routes.json"))
        if report["option_digest"] != choice_digest(game):
            raise ValueError("Playthrough choices have changed. Regenerate the recorded route index.")
        earlier = {key for r in report["runs"].values() for step in r["steps"]
                   for key in step.get("cards", []) if key not in items}
        game.update(labels=report["labels"], runs=report["runs"],
                    earlier={key: inherited[key] for key in sorted(earlier)})
    return game


def synced_page(page, data):
    encoded = json.dumps(data, ensure_ascii=False, indent=1).replace("</", "<\\/")
    updated, count = DATA.subn(lambda m: m[1] + encoded + m[2], page)
    if count != 1:
        raise ValueError("Chapter two guide must contain exactly one case-data script")
    return updated


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Fail on stale guide data")
    options = parser.parse_args()
    data = build_index()
    current = read(GUIDE)
    updated = synced_page(current, data)
    if updated != current:
        if options.check:
            raise SystemExit("Refresh with python tools/sync_chapter_two_guide.py")
        GUIDE.write_bytes(updated.encode("utf-8"))
    print("Chapter two guide in sync:", {key: len(value) for key, value in data.items()})


if __name__ == "__main__":
    main()
