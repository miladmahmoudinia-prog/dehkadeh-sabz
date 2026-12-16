"""Run from the repo root after installing Playwright and Chromium."""
import http.server
import os
from pathlib import Path
import threading
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
os.chdir(root)
(root / "build").mkdir(exist_ok=True)
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), http.server.SimpleHTTPRequestHandler)
threading.Thread(target=server.serve_forever, daemon=True).start()
url = f"http://127.0.0.1:{server.server_port}/index.html"
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.getenv("CHROMIUM") or None)
    mobile = browser.new_page(viewport={"width": 844, "height": 390}, has_touch=True, is_mobile=True)
    mobile.set_default_timeout(10000)
    errors = []
    mobile.on("pageerror", lambda e: errors.append(str(e)))
    mobile.goto(url, wait_until="domcontentloaded")
    assert mobile.locator("#splash").is_visible()
    assert mobile.locator("#farm").evaluate("el => el.inert")
    mobile.wait_for_function("document.querySelector('#progress').value > 0")
    mobile.screenshot(path="build/start.jpg", quality=94)
    mobile.wait_for_function("booted && !document.getElementById('splash')")
    mobile.evaluate("if(active==='daily'){hide();guidePlayer()}")
    assert mobile.evaluate("readyArt && !turn.open && !document.querySelector('#farm').inert")
    mobile.screenshot(path="build/landscape.jpg", quality=92)
    mobile.locator('[data-go="help"]').tap()
    mobile.locator('[data-go="demo"]').tap()
    mobile.evaluate("openShop(at(19,14))")
    mobile.wait_for_selector("#panel.factory")
    mobile.set_viewport_size({"width":390, "height":844})
    mobile.wait_for_selector("#rotate[open]")
    mobile.keyboard.press("Escape")
    assert mobile.evaluate("turn.open && dialog.open")
    mobile.screenshot(path="build/turn.jpg", quality=90)
    mobile.set_viewport_size({"width":844, "height":390})
    mobile.wait_for_function("!turn.open && dialog.open && W===844")
    mobile.locator(".vacant").first.tap()
    assert mobile.evaluate("at(19,14).queue.length===1")
    mobile.set_viewport_size({"width":390, "height":844})
    mobile.reload()
    mobile.wait_for_function("booted && turn.open")
    mobile.touchscreen.tap(130,100)
    assert mobile.evaluate("turn.open && !dialog.open")
    mobile.set_viewport_size({"width":844, "height":390})
    mobile.wait_for_function("!turn.open && W===844 && H===390")
    mobile.locator('[data-go="help"]').tap()
    assert mobile.evaluate("active==='help'")
    mobile.route("**/art/tools.webp", lambda route: route.abort())
    mobile.reload()
    mobile.wait_for_selector("#retry")
    assert mobile.evaluate("!booted && document.querySelector('#farm').inert")
    mobile.unroute("**/art/tools.webp")
    mobile.locator("#retry").tap()
    mobile.wait_for_function("booted")
    assert not errors, errors
    browser.close()
server.shutdown()
print("PASS loading, rotation during production, portrait launch, retry")
