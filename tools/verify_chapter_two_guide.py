"""Check chapter two on desktop/touch and create its self-contained offline edition."""
import argparse
import base64
from pathlib import Path
import json
import re
from playwright.sync_api import sync_playwright
from sync_chapter_two_guide import ROOT, GUIDE, build_index, synced_page

VIEWPORTS = [(1440, 960), (854, 480), (768, 1024), (390, 844), (320, 568)]


def standalone(output, data):
    page = GUIDE.read_text(encoding="utf-8")
    assert page == synced_page(page, data)
    media = {}
    for folder, keys in {
        "locations": list(data["places"]),
        "items": [row["icon"] for row in data["items"].values()] + [scan["image"] for scan in data["scans"].values()],
        "cg": [row["cg"] for row in data["endings"]],
    }.items():
        for key in keys:
            path = f"assets/sprites/{folder}/{key}.png"
            media["../" + path] = "data:image/png;base64," + base64.b64encode((ROOT/path).read_bytes()).decode("ascii")
    for song in data["music"]:
        path = "assets/audio/bgm/" + song["file"]
        media["../" + path] = "data:audio/ogg;base64," + base64.b64encode((ROOT/path).read_bytes()).decode("ascii")
    pump = "assets/audio/sfx/market_sample_preview.ogg"
    media["../" + pump] = "data:audio/ogg;base64," + base64.b64encode((ROOT/pump).read_bytes()).decode("ascii")
    assert len(media) == 47
    page = page.replace("chapter-one-routes.html", "chapter-one-offline.html")
    page = page.replace('src="../assets/sprites/locations/memory_black_market.png"', 'id="cover"')
    page = re.sub(r'<a href="verification/.*?routes.json">.*?</a>', '', page)
    page = page.replace('const places =', 'const media='+json.dumps(media, separators=(',', ':'))+';\n'
                        '$("cover").src=media["../assets/sprites/locations/memory_black_market.png"];\nconst places =')
    for path in ["base+folder+'/'+icon+'.png'", "base+'cg/'+entry.cg+'.png'", "'../assets/audio/bgm/'+song.file", "'../assets/audio/sfx/market_sample_preview.ogg'"]:
        assert page.count(path) == 1
        page = page.replace(path, 'media['+path+']')
    output.write_bytes(page.encode("utf-8"))


def check_layout(page, label):
    problems = page.evaluate("""() => [...document.querySelectorAll('html, nav, .wrap, .controls, .still, .scene, .player, .item-sheet, .tracks, .items, .select-end, .row, .option')].filter(
        el => el.clientWidth && el.scrollWidth > el.clientWidth + 1).map(el=>el.tagName+'.'+el.className)""")
    assert not problems, (label, problems)
    page.evaluate("Promise.all(Array.from(document.images, el=>el.decode()))")
    assert page.evaluate("Array.from(document.images).every(el=>el.complete && el.naturalWidth>0)")


def budget_matrix(page):
    return page.evaluate("""() => {
      let tries=0, affordable=0;
      for(const copy of ['refused','sold'])
      for(let mask=0;mask<8;mask++)
      for(const access of (mask&4?['named','public']:['public']))
      for(const signature of ['later','independent','public']){
        $('deal').value=copy; $('lookup').value=access; $('sign').value=signature;
        checks.forEach((k,i)=>$(k).checked=Boolean(mask&(1<<i)));
        const n=Number(Boolean(mask&1))+Number(Boolean(mask&2))+Number(Boolean(mask&4));
        $('leftover').max=8-n;
        for(let left=0;left<=8-n;left++){
          $('leftover').value=left;
          for(const e of ends){
            selection=e; showPlan(false);tries++;
            const required=e.key.endsWith('paper')?0:e.place==='轉介'?2-Number(Boolean(mask&1))-Number(Boolean(mask&2)):1-Number(Boolean(mask&4));
            const fail=required>left;
            if($('cost').classList.contains('blocked')!==fail ||
               !($('cost').textContent.includes(fail?'還差 '+(required-left)+' 次':'交接後剩 '+(left-required)+' 次')) ||
               !$('handoff-art').src.endsWith(e.image+'.png') ||
               $('public').textContent.includes('已關閉')!==(signature==='independent') ||
               $('handoff-path').textContent.includes('換方向')!==((copy==='sold')===(e.place==='轉介')) ||
               (e.key==='ledger' && $('quote').textContent.includes('我的名字')!==(access==='named')))
               throw Error([copy,mask,left,access,signature,e.key,required,$('cost').textContent]);
            if(!fail) affordable++;
          }
        }
      }
      loadPlan(); return {tries,affordable};
    }""")


def interactive(page, size, folder, offline=False):
    page.set_viewport_size(dict(width=size[0], height=size[1]))
    page.locator("#restart").click()
    check_layout(page, size)
    capture = size[0] in (390, 1440) and not offline
    if capture:
        page.evaluate("window.scrollTo(0,0)")
        page.screenshot(path=str(folder / f"guide-{size[0]}.png"))
    page.locator("#leftover").press("Home")
    page.locator("#leftover").press("ArrowRight")
    page.locator("#seal").check()
    page.locator("#lookup").select_option("named")
    page.locator("#sign").select_option("independent")
    for key in ("medical-paper","patient","batch","market-paper","dispatch","ledger"):
        page.locator(f'#endings [data-key="{key}"]').click()
        expected = "還差 2 次" if key in ("patient","batch") else "交接後剩 0 次"
        assert expected in page.locator("#cost").inner_text()
        assert "已關閉" in page.locator("#public").inner_text()
        check_layout(page, (size, key))
    page.reload()
    assert page.locator("#seal").is_checked() and "我的名字" in page.locator("#quote").inner_text()
    assert "0 次" in page.locator("#meter").inner_text()
    page.locator("#restart").click()
    if capture:
        page.locator("#sign").select_option("public")
        page.locator("#projection").evaluate("e=>e.scrollIntoView({behavior:'instant',block:'center'})")
        page.screenshot(path=str(folder / f"plan-{size[0]}.png"))
    for key, count in (("paid", 6), ("access", 4), ("pair", 10), ("all",12)):
        page.locator(f'#item-filter [data-kind="{key}"]').click()
        assert page.locator("#items button").count() == count, (key, count)
    for b in page.locator("#items button").all():
        b.click()
        assert b.locator("span").inner_text().splitlines()[0] in page.locator("#item-sheet h3").inner_text()
        if page.locator("#item-sheet summary").count():
            page.locator("#item-sheet summary").click()
        check_layout(page, (size, "item"))
    for b in page.locator("#place-tabs button").all():
        b.click()
        assert page.locator("#scene img").count() == (1 if b.get_attribute("data-key") == "sewer_passage" else 2)
        check_layout(page, (size, "scene"))
    page.locator("#scene button").click()
    assert page.locator("#q-place").input_value() == "auction_handover_room"
    page.locator("#clear-q").click()
    page.locator("#q").fill("匿名對照條")
    assert page.locator("#questions details").count() >= 1
    page.locator("#q").fill("沒有這種選項XYZ")
    assert "找不到" in page.locator("#questions").inner_text()
    page.locator("#clear-q").click()
    while page.locator("#more").is_visible():
        page.locator("#more").click()
    assert page.locator("#questions details").count() == 54
    assert page.locator("#questions .option").count() == 138
    page.evaluate("document.querySelectorAll('#questions details').forEach(el=>el.open=true)")
    assert "undefined" not in page.locator("#questions").inner_text()
    check_layout(page, (size, "expanded"))
    for index, b in enumerate(page.locator("#run-presets button").all()):
        b.click()
        assert page.locator("#comparison article").count() == 2
        page.evaluate("document.querySelectorAll('#comparison details').forEach(el=>el.open=true)")
        check_layout(page, (size, "runs", index))
    page.locator("#run-a").select_option("named_only")
    page.locator("#run-b").select_option("no_badge")
    page.reload()
    assert page.locator("#run-a").input_value() == "named_only"
    assert "帶罪揭露" in page.locator("#comparison article").first.inner_text()
    assert "共同作證" in page.locator("#comparison article").last.inner_text()
    page.locator("#run-presets button").first.click()
    if capture:
        page.locator("#runs").evaluate("e=>e.scrollIntoView({behavior:'instant',block:'start'})")
        page.screenshot(path=str(folder / f"played-{size[0]}.png"))
    page.locator("#pump").click()
    assert page.locator("#audio").evaluate("e=>e.paused && !e.autoplay && e.src.endsWith('market_sample_preview.ogg')")
    for b in page.locator("#tracks button").all():
        b.click()
        assert page.locator("#audio").evaluate("e=>e.paused && !e.autoplay")
        assert b.locator("span").inner_text() == page.locator("#track-title").inner_text()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("--channel", default="chrome")
    args = parser.parse_args()
    folder = args.folder.resolve()
    folder.mkdir(parents=True, exist_ok=True)
    offline = folder / "chapter-two-offline.html"
    standalone(offline, build_index())
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel=args.channel, headless=True, args=["--mute-audio"])
        page = browser.new_page(reduced_motion="reduce")
        page.set_default_timeout(8000)
        errors = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("requestfailed", lambda r: errors.append((r.url[:100], r.failure)) if r.resource_type == "image" else None)
        page.goto(GUIDE.as_uri())
        matrix = budget_matrix(page)
        print("Planner simulations", matrix)
        page.evaluate("""() => {
          if (Object.keys(data.runs).length!==56)throw Error('Missing recorded playthrough')
          for(const key of Object.keys(data.runs)){
            compareRuns(key,'A_paper',false);
            const view=$('comparison').firstElementChild;
            if(view.textContent.includes('undefined') || view.querySelectorAll('ol')[1].children.length!==data.runs[key].steps.length)
              throw Error('Incomplete log: '+key);
          }
          restoreRuns();
        }""")
        for size in VIEWPORTS:
            interactive(page, size, folder)
            print(size, "all six handoffs, items, locations, prompts and muted track choices OK")
        for linked in [GUIDE.with_name("chapter-one-routes.html"), folder/"chapter-one-offline.html"]:
            page.goto(linked.as_uri()+"#plan")
            page.locator("#deal").select_option("sold")
            for _ in range(8):
                page.locator("#plan input[type=checkbox]:enabled:not(:checked):not(#decoded)").first.check()
            assert "剩 0 次" in page.locator("#left").inner_text()
            page.locator("#transfer").click()
            page.wait_for_selector('#endings [aria-pressed="true"]')
            assert page.locator("#deal").input_value() == "sold"
            assert page.locator("#leftover").get_attribute("max") == "0"
            assert page.locator("#seal").is_disabled()
            assert "存根" in page.locator("#handoff-name").inner_text()
            page.locator("#endings [data-key=patient]").click()
            assert "還差 2 次" in page.locator("#cost").inner_text()
            page.locator(".prev").click()
            page.wait_for_selector("#main.active")
            print(linked.name, "two-way handoff at zero OK")
        touch = browser.new_page(has_touch=True, is_mobile=True, viewport={"width":390,"height":844}, reduced_motion="reduce")
        touch.on("pageerror", lambda e: errors.append(str(e)))
        touch.goto(offline.as_uri())
        touch.locator('nav [href="#evidence"]').tap()
        touch.locator('#items [data-key=trade_ledger]').tap()
        assert "交易帳本" in touch.locator("#item-sheet h3").inner_text()
        touch.locator('nav [href="#plan"]').tap()
        touch.locator('#endings [data-key=dispatch]').tap()
        assert "設備" in touch.locator("#handoff-name").inner_text()
        assert touch.evaluate("Array.from(document.images).every(i=>i.src.startsWith('data:'))")
        assert touch.locator("#audio").evaluate("a=>a.src.startsWith('data:audio/ogg') && a.paused")
        touch.locator('nav [href="#runs"]').tap()
        touch.locator("#run-presets button").nth(2).tap()
        assert "11 項追問" in touch.locator("#comparison article").last.inner_text()
        touch.locator("#pump").tap()
        assert touch.locator("#audio").evaluate("e=>e.paused && e.src.startsWith('data:audio/ogg')")
        check_layout(touch, "offline")
        print("Touch and offline embedded artwork / audio OK")
        browser.close()
        assert not errors, errors
        (folder / "guide-checks.json").write_text(json.dumps({"form": matrix, "viewports": VIEWPORTS,
            "handoffs":6, "items":12, "locations":8, "prompts":54, "options":138, "silent_tracks":13, "sfx":1, "recorded_runs":56,
            "offline_touch":True, "transfer_zero":True}, indent=2) + "\n", encoding="utf-8")
    print("CHAPTER_TWO_GUIDE_PASS")


if __name__ == "__main__":
    main()
