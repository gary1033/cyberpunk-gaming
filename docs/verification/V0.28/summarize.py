"""Compact and verify the recorded chapter-two playthroughs for the branching guide."""
import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import sync_chapter_two_guide as guide

TITLES = {
    "A_paper": "零次 · 不經黑市也能共同作證",
    "C_patient": "用完最後兩次 · 等浩然的回電",
    "B_batch": "先封存整批 · 記下身分外流",
    "B_paper": "零次 · 只帶走貨單存根",
    "A_ledger": "先保帳頁 · 具名與購買都會留痕",
    "C_dispatch": "先追設備 · 放棄帶走帳頁",
    "no_badge": "對照一 · 只看公開欄位",
    "named_only": "對照二 · 多留一個名字",
    "all_trails": "拿齊十二件 · 追問十一條線索",
    "trails_cancel": "先暫緩再追查 · 核對三章回應",
    "no_market_id": "改走交割 · 不拿身分晶片",
    "discard": "刪除私人快取",
    "pairs_only": "只配對四組，沒去追問",
    "reads_only": "只讀六張卡，沒去追問",
    "clinic_cancel": "多次暫緩後完成轉介",
    "sold_early": "先交出幽靈的身分再見面",
    "leads_c": "夜班紀錄與診所電話",
    "clinic_fast": "轉介紙本 · 留下八次",
    "market_fast": "交割紙本 · 留下八次",
    "clinic_zero": "零次 · 轉介站留底",
    "market_zero": "零次 · 交割後室留底",
    "clinic_last": "剩兩次 · 完成轉介",
    "market_last": "剩一次 · 追查貨車",
    "clinic_one": "花掉最後一次後改交紙本",
    "switch_nopass": "換到交割 · 公開欄位",
    "ghost_first": "先在下水道安排接應",
    "named_return": "具名後換路再回到交割",
    "visual_clinic": "轉介沿線的鏡片檢查",
    "visual_market": "交割沿線的鏡片檢查",
    "leads_named": "具名回條與夜班紀錄",
    "leads_private": "私人回電與設備去向",
    "field_scans": "讀完七處現場物件",
    "card_reads": "配對與選讀後不追問",
    "card_control": "只保留物證的對照局",
    "paper_over_full": "已查完改派，仍只交頁碼",
    "paper_auction": "已讀封條，仍只交存根",
    "all_cancels": "暫緩、答錯與重試",
    "taps": "美玲聽到的敲擊聲",
    "kitchen": "電話裡的廚房聲",
    "hangup": "和美玲通話後掛斷",
    "pledge": "買下樣本再處理報價權",
    "threatened": "威脅幽靈後補查時間",
    "before_verified": "先保密，仍未核對時間",
    "exposed_late": "身分外流後重返月台",
    "repaired_late": "註銷捷徑後重返月台",
    "protected_waiting": "已保密，等下一次接應",
    "call_late": "匿名來電後暫不決定",
    "trace_late": "只核對時間，尚未決定",
    "zhao_before_0": "先到正和 · 問趙明能不能信他",
    "zhao_before_1": "先到正和 · 打聽預算再查名單",
    "zhao_before_2": "先到正和 · 問公司的角色",
    "zhao_before_3": "先到正和 · 當面表示不信任",
    "warehouse_before_trade_buy": "先拿幽靈的地圖 · 買下樣本",
    "warehouse_before_trade_intrude": "先拿幽靈的地圖 · 強讀副本",
    "warehouse_before_trade_refuse": "先拿幽靈的地圖 · 拒絕樣本",
    "archive_first": "先完成改派 · 不把 R-17 當浩然"
}


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def summarize(results, pack):
    game = guide.build_index(include_runs=False)
    cases = json.loads(guide.extract_chapter_block(guide.read("scripts/data/case_data.gd"), 2))["locations"]
    actions = {a["id"]: a for room in cases.values() for a in room.get("story_actions", [])}
    labels = {a["dialogue"].removeprefix("ch2_"): a["title"] for a in actions.values()}
    labels.update(opening="從網咖開始", go="移動", board="在證據板核對所有可用配對", pairs="在證據板核對四組物證",
                  save="存檔後核對來源", cards="確認選讀證物")
    options = {(q["prompt"], opt["text"], opt["next"]): (qi, oi)
               for qi, q in enumerate(game["choices"]) for oi, opt in enumerate(q["options"])}
    assert len(options) == sum(len(q["options"]) for q in game["choices"]) == 138
    runs = json.loads(results.read_text(encoding="utf-8"))
    assert set(runs) == set(TITLES)
    proof, used_options, used_actions, origins, inspected, music = {}, set(), set(), set(), {}, {}
    for name, title in TITLES.items():
        run = runs[name]
        assert run["complete"] and len(run["art"]) == 1, name
        first, last = run["steps"][0], run["steps"][-1]
        assert last["step"] in ("next", "ch3_epilogue_contacts") and last["chapter"] == 3
        hand = next(s for s in run["steps"] if s["step"] == "next")
        assert hand["chapter"] == 3 and hand["location"] == "echo_network_hq"
        assert hand["remaining"] == next(s["remaining"] for s in reversed(run["steps"]) if s.get("chapter") == 2)
        ev = {k: entry for k, entry in hand["evidence_origins"].items() if k in game["items"]}
        assert all(k in hand["collected_evidence"] and entry["chapter"] == 2 for k, entry in ev.items())
        origins.update((k, entry["source"]) for k, entry in ev.items())
        ch2history = [event for event in run["history"] if event["chapter"] == 2]
        answers = iter(event for event in ch2history if event["kind"] == "choice")
        used_actions.update(a["action_id"] for a in ch2history if a.get("action_id"))
        pairs = [a["detail"].split(":") for a in ch2history if a["kind"] == "deduction"]
        pairs = [pair for pair in pairs if all(k in game["items"] for k in pair)]
        turns = []
        for step in run["steps"]:
            if step["step"].startswith("lens "):
                check = step["body"][0]
                assert check["aligned"] and check["shown"]
                assert check["texture"].endswith("/" + game["scans"][check["id"]]["image"] + ".png")
                inspected[check["id"]] = check["texture"]
            if step.get("chapter") != 2:
                continue
            op, *arguments = step["step"].split()
            answers_here = []
            for target in step["choices"]:
                row = next(answers)
                assert row["detail"] == target and row["location"] == step["location"], (name, row, step["step"])
                key = row["prompt"], row["option"], target
                answers_here.append(options[key])
                used_options.add(key)
            turn = dict(place=step["location"], action=op, left=step["remaining"])
            if answers_here:
                turn["answers"] = answers_here
            if step["gained"]:
                turn["got"] = list(step["gained"])
            if op == "cards":
                turn["cards"] = arguments
            if op in ("board", "pairs"):
                turn["pairs"] = pairs
            turns.append(turn)
        assert next(answers, None) is None
        music.update(run["music"])
        spoken = "".join("".join(s["spoken"]) for s in run["steps"] if s.get("chapter") == 3)
        echoes = [k for k, v in game["findings"].items() if v["echo"][0]["text"] in spoken]
        found = [k for k in game["findings"] if hand["dialogue_flags"].get(k + "_done")]
        assert set(echoes) <= set(found), (name, set(echoes) - set(found))
        end = last["decisions"]
        proof[name] = dict(title=title, start=first["route"], start_left=first["remaining"],
                           left=hand["remaining"], erosion=hand["erosion"], art=next(iter(run["art"])),
                           signature=hand["decisions"]["ch2_evidence_channel"], items=list(ev),
                           facts=hand["facts"], findings=found, echoes=echoes, steps=turns,
                           ending=end["resolved_ending"], public=end["public_ending_variant"])
        if name.startswith("zhao_before_"):
            early = run["steps"][1]
            assert "日記" not in "".join(early["spoken"]) and "夜班紀錄" in "".join(early["spoken"])
            assert "zhengtek_memo" in early["gained"] and "ch2_verify_zhengtek_memo" not in early["available"]
            assert "趙明那頁預算" in "".join(speech for s in run["steps"] if s["location"] == "abandoned_warehouse"
                                           for speech in s["spoken"])
        if name.startswith("warehouse_before_"):
            trade = next(s for s in run["steps"] if s["step"].startswith("memory_trade_choice"))
            assert "你那份圖也圈了北門" in "".join(trade["spoken"])
            if name.endswith("_buy"):
                assert len(ev["warehouse_map"]["corroboration"]) == 1
        if name == "archive_first":
            early = next(s for s in run["steps"] if s["step"] == "referral_reassigned referral_reroute_wrong")
            assert "日記" not in "".join(early["spoken"]) and early["remaining"] == 0
        if name == "all_trails":
            assert len(ev) == 12 and len(pairs) == 5 and len(ev["comm_frequency"]["corroboration"]) == 2
            assert len(found) == 11 and len(echoes) == 11
            catalog = ev
        if name == "trails_cancel":
            assert len(echoes) == 11 and end["resolved_ending"] == "ending_a_justice"
            assert last["dialogue_flags"]["xiao_diary_asked"] and "今天」我改了" in spoken
    assert used_options == set(options) and used_actions == set(actions)
    assert set(inspected) == set(game["scans"]) and len(music) == 6
    assert origins == {(k, src) for k, item in game["items"].items() for _, src in item["from"]}
    assert proof["A_paper"]["left"] == proof["A_paper"]["start_left"] == 0
    assert not proof["A_paper"]["facts"] and proof["A_paper"]["public"] == "joint"
    assert "trade_ledger" not in proof["A_paper"]["items"]
    assert all(s["place"] != "memory_black_market" for s in proof["A_paper"]["steps"])
    a, b = proof["no_badge"], proof["named_only"]
    assert a["left"] == b["left"] == 7 and a["public"] == "joint" and b["public"] == "accountable"
    assert len(b["facts"]) == 1 and not a["facts"]
    # Keep the public-record example a controlled comparison through the epilogue.
    assert len(a["items"]) == 4 and a["signature"] == "public"
    assert {key for key in a if a[key] != b[key]} == {"title", "facts", "steps", "public"}
    public_steps, named_steps = (runs[k]["steps"] for k in ("no_badge", "named_only"))
    assert len(public_steps) == len(named_steps)
    differences = [(x["step"], y["step"]) for x, y in zip(public_steps, named_steps) if x["step"] != y["step"]]
    assert differences == [("auction_access auction_public", "auction_access auction_named")]
    endings = Counter(run["public"] or run["ending"] or "hq_only" for run in proof.values())
    counts = dict(routes=len(proof), epilogues=sum(bool(v["ending"]) for v in proof.values()), endings=endings,
                  art=Counter(run["art"] for run in proof.values()), actions=len(used_actions), prompts=len(game["choices"]),
                  choices=len(used_options), origins=len(origins), items=len(catalog), lenses=len(inspected),
                  save_checks=sum(s["action"] == "save" for v in proof.values() for s in v["steps"]))
    print(json.dumps(counts, ensure_ascii=False, indent=2))
    referenced = ["tests/test_playthrough.gd", "docs/verification/V0.28/plans.json", "docs/verification/V0.28/replay.gd.txt"]
    hashes = {p: digest(ROOT / p) for p in referenced}
    hashes[pack.name] = digest(pack)
    return dict(version="0.28", sha256=hashes, counts=counts, lenses=inspected, events=music, catalog=catalog,
                option_digest=guide.choice_digest(game), labels=labels, runs=proof)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("results", type=Path)
    parser.add_argument("pack", type=Path)
    parser.add_argument("--output", type=Path, default=HERE / "routes.json")
    args = parser.parse_args()
    data = summarize(args.results, args.pack)
    args.output.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
