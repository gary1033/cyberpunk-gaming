"""Exercise the offline chapter guide and write the verified HTML and PDF copies.

Needs Python Playwright, a local Chromium browser, and PyMuPDF. The normal game
tests check the chapter data and route index without these extra dependencies.
"""
import argparse
import base64
import json
from pathlib import Path
import re
import sys

from playwright.sync_api import sync_playwright
import pymupdf


ROOT = Path(__file__).resolve().parents[1]
GUIDE = ROOT / "docs/chapter-one-routes.html"
VIEWPORTS = ((1280, 994), (854, 480), (768, 1024), (390, 844), (320, 568))


def check_dialogue(refresh):
    """Include the last private question, completed character arcs and evidence outcomes."""
    sys.path.insert(0, str(ROOT / "tests"))
    from test_data_integrity import chapter_one_guide_dialogues
    expected = chapter_one_guide_dialogues()
    assert [len(expected["diary"]), len(expected["office"])] == [4, 6]
    assert [len(rows) for rows in expected["endings"]] == [9, 8, 8]
    from test_story_progression import extract_array_block
    data = (ROOT / "scripts/data/dialogue_data.gd").read_text(encoding="utf-8")
    special = []
    for scene, flag in (
        ("ending_a_justice", "counter_receipt_ready"),
        ("ending_b_grey_deal", "proxy_order_ready"),
        ("ending_c_memory_rebirth", "offline_test_ready"),
    ):
        lines = json.loads(extract_array_block(data, scene))
        outcomes = {row["requires_flag"]: row["text"] for row in lines
                    if row.get("requires_flag") in (flag, "empty_seat_done")}
        assert set(outcomes) == {flag, "empty_seat_done"}, scene
        special.append(outcomes)
    html = GUIDE.read_text(encoding="utf-8")
    for key, content in (("dialogue-lines", expected), ("trace-lines", special)):
        section = re.search(fr'<script id="{key}" type="application/json">(.*?)</script>', html, re.S)
        if refresh:
            payload = json.dumps(content, ensure_ascii=False, indent=2).replace("<", r"\u003c")
            html = html[:section.start(1)] + "\n" + payload + "\n" + html[section.end(1):]
        else:
            assert json.loads(section[1]) == content, "Refresh the guide with --refresh-lines"
    if refresh:
        GUIDE.write_bytes(html.encode("utf-8"))
    print("35 character lines and six evidence outcomes agree with the game script")


def portable_guide(output):
    def include_png(match):
        source = (GUIDE.parent / match[2]).resolve()
        assert source.is_relative_to(ROOT / "assets") and source.is_file()
        data = base64.b64encode(source.read_bytes()).decode("ascii")
        return f'{match[1]}="data:image/png;base64,{data}"'

    body = re.sub(r'(src|data-icon)="([^"]+\.png)"', include_png, GUIDE.read_text(encoding="utf-8"))
    # Source links only work in the project checkout.
    body = re.sub(r'<div class="jump source-files">.*?</div>', "", body)
    body = body.replace("chapter-two-routes.html", "chapter-two-offline.html")
    output.write_text(body, encoding="utf-8")


def layout(page, label):
    assert page.locator('article.active').count() == 1, label
    overflow = page.evaluate("""() => [...document.querySelectorAll(
        'html, nav, article.active, article.active .table, article.active label, article.active td'
    )].filter(e => e.clientWidth && e.scrollWidth > e.clientWidth + 1).map(e => e.tagName+'#'+e.id)""")
    assert not overflow, (label, overflow)


def planner(page, out, width):
    def select(key):
        page.locator(f'.pickgrid [value="{key}"]').check()

    def check_total(left):
        assert page.locator("#left").inner_text().startswith(f"剩 {left} 次")
        assert page.locator("#meter .spent").count() == 8 - left
        assert page.locator(".pickgrid input:checked").count() == 8 - left

    def preset(name):
        page.locator(f'[data-example="{name}"]').click()

    preset("clear")
    check_total(8)
    assert page.locator("#questions li").count() == 1
    page.locator("#decoded").check()
    assert page.locator("#questions li").count() == 2
    check_total(8)
    preset("answers")
    assert page.locator("#questions li").count() == 4
    check_total(6)
    preset("clock")
    check_total(3)
    assert "23:04" in page.locator("#followups").inner_text()
    preset("cast")
    check_total(4)
    assert "還要查吧台收據" in page.locator("#callbacks").inner_text()
    select("scan_ajie_receipt")
    assert "只有他自願作證" in page.locator("#callbacks").inner_text()
    page.locator("#deal").select_option("refused")
    assert "診所線" in page.locator("#handoff").inner_text()
    page.locator("#deal").select_option("sold")
    assert "黑市線" in page.locator("#handoff").inner_text()
    check_total(3)
    if width == 1280:
        page.screenshot(path=out / "planner.png", full_page=True)
    if width == 390:
        page.locator("#to-results").click()
        assert page.locator(".preview").evaluate("el => el.getBoundingClientRect().top") >= 66
        page.get_by_role("button", name="改選擇").wait_for()
        page.screenshot(path=out / "planner-mobile.png")
        page.locator("#to-results").click()
        assert 65 < page.locator(".picks").evaluate("el => el.getBoundingClientRect().top") < 110
    select("abyss_receipt")
    select("eleven_pm_call_log")
    assert "還要選讀" in page.locator("#followups").inner_text()
    select("street_camera_gap")
    check_total(0)
    assert page.locator(".pickgrid input:disabled").count() == 9
    assert "紙本交接" in page.locator("#handoff").inner_text()
    assert "23:04" in page.locator("#followups").inner_text()
    assert "預約碼" in page.locator("#followups").inner_text()
    layout(page, (width, "all eight"))
    url = page.url
    page.goto("about:blank")
    page.goto(url)
    page.wait_for_selector("#plan.active")
    check_total(0)
    assert page.locator("#deal").input_value() == "sold"
    page.locator('.pickgrid [value="abyss_receipt"]').uncheck()
    check_total(1)
    assert page.locator(".pickgrid input:disabled").count() == 0
    preset("clear")


def gallery(page, out, width):
    assert page.locator("#list .item-link").count() == 23
    assert page.locator("#list img").evaluate_all(
        "imgs => new Set(imgs.map(im => im.src)).size === 23 && imgs.every(im => im.naturalWidth)"
    )
    page.get_by_role("button", name="浩然抽屜裡的維修便條").click()
    assert "損壞的記憶播放器" in page.locator("#partners").inner_text()
    page.keyboard.press("Escape")
    photo = page.locator('#record #item-picture img')
    page.get_by_role("button", name="浩然的工作證").click()
    assert page.locator("#include").is_hidden()
    assert "委託信" in page.locator("#partners").inner_text()
    page.keyboard.press("Escape")
    page.get_by_role("button", name="遮罩客戶包廂紀錄").click()
    assert photo.evaluate("im => im.complete && im.naturalWidth > 0")
    assert page.locator("#partners li").count() == 3
    assert page.locator("#record").evaluate("el => el.scrollWidth <= el.clientWidth")
    if width == 1280:
        page.screenshot(path=out / "evidence.png")
    page.locator("#include").click()
    page.wait_for_selector("#plan.active")
    assert page.locator("#left").inner_text().startswith("剩 7 次")
    assert "付款代碼" in page.locator("#questions").inner_text()
    page.go_back()
    page.wait_for_selector("#evidence.active")
    page.get_by_role("button", name="遮罩客戶包廂紀錄").click()
    assert page.locator("#include").is_disabled()
    page.get_by_role("button", name="返回").click()
    page.locator("#q").fill("杯墊")
    page.locator("#list .item-link:visible").click()
    page.locator("#partners .peer").filter(has_text="鷹眼異常").click()
    assert page.locator("#item-name").inner_text() == "凱的鷹眼異常紀錄"
    page.locator("#previous").click()
    assert page.locator("#item-name").inner_text() == "加密的數據晶片"
    page.keyboard.press("Escape")
    assert page.locator("#q").input_value() == "杯墊"
    assert page.locator("#list tr:visible").count() == 1
    page.locator("#q").fill("")


def comparison(page, out, width):
    page.locator("nav [href='#runs']").click()
    page.locator("[href='#runs-a']").click()
    page.wait_for_selector("#sheet-a.selected")
    page.locator("#copy-run").click()
    page.wait_for_selector("#plan.active")
    assert page.locator("#left").inner_text().startswith("剩 3 次")
    assert page.locator("#ending-lines").is_hidden()
    page.locator("#compare summary").click()
    ends = page.locator("#ending-lines section")
    assert ends.count() == 3 and page.locator("#ending-lines section p").count() == 12
    assert "空白的貨號欄" in ends.nth(0).inner_text()
    assert "申訴還在等覆核" in ends.nth(1).inner_text()
    assert "休息" in ends.nth(2).inner_text()
    assert "我寫你的名字" in page.locator("#personal-lines").inner_text()
    assert "辦公室 · 浩然" in page.locator("#personal-lines p").filter(has_text="姐，下回換我唱").inner_text()
    layout(page, (width, "comparison"))
    if width == 1280:
        page.locator("#compare").screenshot(path=out / "compare.png")
    page.locator("#deal").select_option("sold")
    assert "第一份副本" in ends.nth(0).inner_text() and "空白的貨號欄" not in ends.nth(0).inner_text()
    page.locator("#snake_guarantee").select_option("private")
    assert "未能核實" in ends.nth(0).inner_text() and "杯墊要先攤平" in ends.nth(2).inner_text()
    page.locator(".pickgrid [value='scan_ajie_receipt']").uncheck()
    assert page.locator("#ajie_shift").input_value() == ""
    assert page.locator('#ajie_shift option[value="appeal"]:disabled').count() == 1
    page.locator("#ajie_shift").select_option("log")
    page.locator("#hao_ran_reply").select_option("phone")
    page.locator("#family_greeting").select_option("kitchen")
    assert "冰箱" in ends.nth(1).inner_text() and "雙聯交班簿" in ends.nth(2).inner_text()
    assert "辦公室 · 美玲" in page.locator("#personal-lines p").filter(has_text="昨天有人來修冰箱").inner_text()
    page.locator("#deal").select_option("later")
    assert page.locator("#snake_guarantee").is_disabled()
    assert "杯墊" not in ends.nth(2).inner_text()
    page.locator("#decoded").uncheck()
    assert page.locator("#first_question").input_value() == ""
    page.locator("[data-example=answers]").click()
    assert ends.count() == 0
    for key, line in (("dinner", "我姐在洗碗"), ("message", "我寫你的名字"),
                      ("wake", "我記得我把手伸過去"), ("payer", "每次接到轉來的客人")):
        page.locator("#first_question").select_option(key)
        assert line in page.locator("#personal-lines").inner_text()
    page.reload()
    page.wait_for_selector("#plan.active")
    assert page.locator("#first_question").input_value() == "payer"
    page.locator(".pickgrid [value='masked_client_receipt']").uncheck()
    assert page.locator("#first_question").input_value() == ""
    page.locator("[data-example=clear]").click()
    assert page.locator("#ending-lines section").count() == 0


def trace_plan(page, out, width):
    buttons = page.locator("#traces .trace button")
    assert buttons.count() == 4
    page.locator("#traces .trace-tools a").click()
    page.wait_for_selector("#plan.active")
    page.locator("[data-example=clear]").click()
    page.locator("nav a[href='#traces']").click()
    page.wait_for_selector("#traces.active")
    for index, button in enumerate(buttons.all(), 1):
        button.click()
        assert f"剩 {8 - index} 次" in page.locator("#trace-count").inner_text()
    page.reload()
    page.wait_for_selector("#traces.active")
    assert page.locator("#traces [aria-pressed=true]").count() == 4
    if width == 1280:
        page.screenshot(path=out / "traces.png", full_page=True)
    page.locator("#traces .trace-tools a").click()
    page.wait_for_selector("#plan.active")
    assert page.locator(".pickgrid input:checked").count() == 4
    for key in ("第一張回執", "代簽退件", "先問我", "空椅"):
        assert key in page.locator("#callbacks").inner_text()
    if not page.locator("#compare").evaluate("el => el.open"):
        page.locator("#compare summary").click()
    assert page.locator("#ending-lines section").count() == 0
    states = ("counter_receipt_ready", "proxy_order_ready", "offline_test_ready", "empty_seat_done")
    labels = ("第一張回執", "代簽退件", "先問我")
    columns = page.locator("#ending-lines section")
    if width == 1280:
        for mask in range(16):
            for index, key in enumerate(states):
                page.locator("#" + key).select_option("yes" if mask & (1 << index) else "")
            assert columns.count() == (3 if mask else 0)
            for i, section in enumerate(columns.all()):
                actual = list(filter(None, section.locator("p b").all_text_contents()))
                expected = [labels[i]] if mask & (1 << i) else []
                if mask & 8:
                    expected.append("空椅")
                assert actual == expected, (mask, i, actual)
        print("16 optional evidence outcome combinations OK")
    else:
        for key in states:
            page.locator("#" + key).select_option("yes")
    page.reload()
    page.wait_for_selector("#plan.active")
    if not page.locator("#compare").evaluate("el => el.open"):
        page.locator("#compare summary").click()
    for i, section in enumerate(columns.all()):
        assert section.locator("p b").all_text_contents() == [labels[i], "空椅"]
    assert columns.count() == 3
    if width == 1280:
        page.locator("#compare").screenshot(path=out / "trace-endings.png")
    for key in ("old_city_queue_ticket", "black_market_entry_hint", "clinic_eye_warning_log", "abyss_receipt"):
        page.locator(f'.pickgrid input[value="{key}"]').uncheck()
    assert columns.count() == 0
    page.locator("[data-example=traces]").click()
    assert page.locator(".pickgrid input:checked").count() == 4 and columns.count() == 0
    page.locator("#compare summary").click()
    page.locator("[data-example=clear]").click()


def explore(page, out, width, height):
    page.set_viewport_size({"width": width, "height": height})
    assert page.locator("nav [data-chapter-link]").get_attribute("href") == "chapter-two-routes.html"
    for tab in page.locator("nav a[href^='#']").all():
        target = tab.get_attribute("href")
        tab.click()
        page.wait_for_selector(target + ".active")
        layout(page, (width, target))
        if target == "#evidence":
            for text, expected in (("杯墊", 1), ("交班簿", 1), ("未收錄的物證", 0), ("", 23)):
                page.locator("#q").fill(text)
                assert page.locator("#list tr:visible").count() == expected
                assert page.locator("#empty").is_visible() == (expected == 0)
            gallery(page, out, width)
        elif target == "#traces":
            trace_plan(page, out, width)
        elif target == "#pairs":
            assert page.locator("#pairs tbody tr").count() == 16
            links = page.locator("#pairs .peer")
            assert links.count() == 32
            for link in (links.all() if width == 1280 else [links.first, links.last]):
                link.click()
                assert page.locator("#item-name").inner_text() == link.inner_text()
                assert page.locator("#previous").is_hidden()
                page.keyboard.press("Escape")
        elif target == "#runs":
            for letter, saved in (("a", 0), ("b", 0), ("c", 1)):
                page.locator(f'[href="#runs-{letter}"]').press("Enter")
                page.wait_for_selector("#sheet-" + letter + ".selected")
                assert page.locator(".run-sheet:visible").count() == 1
                assert page.locator(".selected .outcomes div").count() == 5
                assert page.locator(".selected .gauge .saved").count() == saved
                assert f"第三章剩 {saved} 次" in page.locator(".selected .balance").inner_text()
                layout(page, (width, letter))
            if width == 1280:
                page.evaluate("window.scrollTo(0,0)")
                page.screenshot(path=out / "routes.png", full_page=True)
            page.reload()
            page.wait_for_selector("#sheet-c.selected")
        elif target == "#plan":
            planner(page, out, width)
            comparison(page, out, width)
    print(f"{width}x{height} navigation, search, three endings, budget, restore and layout OK")


def touch_guide(browser, offline):
    page = browser.new_page(offline=True, has_touch=True, is_mobile=True,
                            viewport={"width": 390, "height": 844}, device_scale_factor=2)
    page.set_default_timeout(6000)
    errors = []
    page.on("pageerror", lambda err: errors.append(str(err)))
    page.goto(offline.as_uri() + "#traces")
    assert page.locator("#traces h1").bounding_box()["y"] >= page.locator("nav").bounding_box()["height"]
    page.locator("#traces button").first.tap()
    assert "剩 7 次" in page.locator("#trace-count").inner_text()
    page.locator("#traces button").first.tap()
    page.goto(offline.as_uri() + "#evidence")
    page.get_by_role("button", name="加密的數據晶片").tap()
    page.locator("#partners .peer").filter(has_text="鷹眼異常").tap()
    page.locator("#previous").tap()
    page.locator("#include").tap()
    page.wait_for_selector("#plan.active")
    assert page.locator("#left").inner_text().startswith("剩 7 次")
    page.locator('[data-example="cast"]').tap()
    page.locator('#scans label').first.tap()
    assert page.locator("#left").inner_text().startswith("剩 3 次")
    page.locator("#to-results").tap()
    page.get_by_role("button", name="改選擇").wait_for()
    assert "自願作證" in page.locator("#callbacks").inner_text()
    page.locator("#compare summary").tap()
    assert page.locator("#ajie_shift").is_enabled() and page.locator("#snake_guarantee").is_disabled()
    layout(page, "touch")
    page.close()
    assert not errors, errors
    print("Simulated 390x844 touch on the standalone file: paired pictures, return, plan and comparison OK")


def print_guide(page, out):
    page.set_viewport_size({"width": 1280, "height": 994})
    page.locator('nav [href="#evidence"]').click()
    page.locator("#q").fill("杯墊")
    page.emulate_media(media="print")
    assert page.locator("#list tr:visible").count() == 23
    assert page.locator(".run-sheet:visible").count() == 3
    clearance = page.eval_on_selector_all("main article:visible", """articles => articles.map(a => {
        const foot = a.querySelector('footer');
        const last = Array.from(a.children).filter(e => e !== foot && e.offsetHeight).at(-1);
        return Math.round(foot.getBoundingClientRect().top - last.getBoundingClientRect().bottom);
    })""")
    assert len(clearance) == 9 and min(clearance) > 3, clearance
    pdf = out / "chapter-one-routes.pdf"
    page.pdf(path=pdf, prefer_css_page_size=True, print_background=True, tagged=True, outline=True)
    version = re.search(r'config/version="([^"]+)"', (ROOT / "project.godot").read_text(encoding="utf-8"))[1]
    with pymupdf.open(pdf) as doc:
        assert len(doc) == 9
        for i, sheet in enumerate(doc):
            content = "".join(sheet.get_text().split())
            assert sheet.rect.width == 960 and abs(sheet.rect.height - 745.5) < 1
            assert f"V{version}" in content and f"0{i+1}" in content
            for block in sheet.get_text("blocks"):
                assert sheet.rect.contains(pymupdf.Rect(block[:4]))
            if i == 7:
                assert all(title in content for title in ("正義之光", "灰色交易", "記憶重生"))
        assert all(term in content for term in ("第一張回執", "代簽退件", "先問我", "空椅"))
    print("PDF pages OK. Footer clearance in pixels", clearance)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--matrix", action="store_true", help="Exercise every allowed subset of first readings")
    parser.add_argument("--refresh-lines", action="store_true", help="Sync the guide's dialogue excerpts from the game")
    parser.add_argument("--channel", default="chrome", help="Installed browser, e.g. chrome or chromium")
    args = parser.parse_args()
    check_dialogue(args.refresh_lines)
    args.output.mkdir(parents=True, exist_ok=True)
    offline = args.output.resolve() / "chapter-one-offline.html"
    portable_guide(offline)
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel=args.channel, headless=True, args=["--mute-audio"])
        page = browser.new_page(offline=True)
        page.set_default_timeout(6000)
        errors = []
        page.on("pageerror", lambda err: errors.append(str(err)))
        page.goto(GUIDE.as_uri())
        page.evaluate("document.fonts.ready")
        assert page.evaluate("Array.from(document.images).every(im => im.naturalWidth > 0)")
        for width, height in VIEWPORTS:
            explore(page, args.output, width, height)
        page.goto(offline.as_uri() + "#runs-b")
        page.wait_for_selector("#sheet-b.selected")
        assert page.evaluate("Array.from(document.images).every(im => im.src.startsWith('data:image/png;') && im.naturalWidth)")
        page.locator('nav [href="#plan"]').click()
        page.wait_for_selector("#plan.active")
        planner(page, args.output, 320)
        print("Standalone HTML: embedded images, direct ending link, eight readings and restore OK")
        touch_guide(browser, offline)
        if args.matrix:
            matrix = page.evaluate((ROOT / "tests/route_guide_matrix.js").read_text(encoding="utf-8"))
            assert matrix["plans"] == 65536 and matrix["variations"] == 810, matrix
            print("Planner-only combinations, not game playthroughs", matrix)
        print_guide(page, args.output)
        browser.close()
        assert not errors, errors
    print("ROUTE_GUIDE_PASS")


if __name__ == "__main__":
    main()
