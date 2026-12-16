"""A v11 trial with 240 goods, space for 144 and two ready breads."""
import http.server
import os
from pathlib import Path
import threading
from playwright.sync_api import sync_playwright

os.chdir(Path(__file__).resolve().parents[1])
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), http.server.SimpleHTTPRequestHandler)
threading.Thread(target=server.serve_forever, daemon=True).start()
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.getenv("CHROMIUM") or None)
    width, height = map(int, os.getenv("SIZE", "844x390").split("x"))
    page = browser.new_page(viewport={"width": width, "height": height}, has_touch=True, is_mobile=True)
    page.set_default_timeout(10000)
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    ev = page.evaluate

    def load():
        page.goto(f"http://127.0.0.1:{server.server_port}/"+os.getenv("GAME_PAGE", "index.html"))
        page.wait_for_function("booted && !document.getElementById('splash')")
        page.evaluate("if(active==='daily'){hide();guidePlayer()}")

    def check(code):
        assert not errors, errors
        assert ev(code), code

    def tap(route):
        page.locator('#panel [data-go="' + route + '"]:visible').last.tap()

    load()
    ev("""run('skipLesson');switchVillage();state.version=11;
        state.bag={114:228,133:12,3:0,26:0,27:0};at(14,11).tray=[22,22];save()""")
    load()
    ev("switchVillage();Math.random=()=>.95;window.oven=at(14,11);openShop(oven)")
    check("capacity()===144 && used()===140 && state.carry[114]===100 && state.bag[133]===12")
    check("Object.values(goods).every(g=>g[1]>0 && (!g[5]||g[1]>price(g[5])))")
    check("recipesOf(at(17,14)).includes(18) && goods[18][5][5] && goods[18][5][16] && goods[18][5][175]")
    page.locator('.finished').last.tap()
    check("dialog.open && active==='shop:'+oven.id && state.bag[22]===1 && oven.tray.length===1 && used()===141")
    ev("state.bag[114]+=3;sync();openShop(oven)")
    page.locator('.finished').tap()
    check("active==='bag' && oven.tray.length===1 && used()===144 && document.querySelectorAll('.stockCard').length===3")
    tap("item:133")
    check("tradeQty===4 && $('#units').max==='12' && !dialog.innerText.includes('مدیریت')")
    tap('quantity:-1')
    check("tradeQty===3")
    for _ in range(3):
        tap('quantity:1')
    check("tradeQty===6 && $('[data-go=\"sell:133\"]').textContent.includes(fa(6*goods[133][1]))")
    ev("window.cash=state.coins")
    tap("sell:133")
    ev("run('sell:133')")
    check("active==='bag' && state.bag[133]===6 && state.coins===cash+6*goods[133][1] && used()===138")
    tap('shop:'+str(ev("oven.id")))
    page.locator('.finished').tap()
    check("dialog.open && active==='shop:'+oven.id && !oven.tray.length && state.bag[22]===2")
    ev("show('bag')")
    tap("carry")
    tap("retrieve:114")
    check("$('[data-go=\"restore:114\"]').disabled")
    ev("$('#units').value=5;$('#units').dispatchEvent(new Event('input',{bubbles:true}))")
    tap("restore:114")
    check("used()===144 && carryCount()===95 && active==='bag'")
    load()
    ev("switchVillage()")
    check("state.bag[22]===2 && state.bag[133]===6 && carryCount()===95 && used()===144")
    ev("""window.b=state.store;b.rank=2;state.bag={187:3,188:1};show('storage');window.before=state.coins""")
    check("dialog.querySelector('.requirements .deficit') && !$('[data-go^=upgrade]').disabled && !dialog.innerText.includes('مدیریت')")
    ev("run('upgrade:'+b.id)")
    check("!b.busy && state.coins===before && state.bag[187]===3")
    ev("run('backSupplies');state.bag[188]=3;render()")
    tap("upgrade:"+str(ev("b.id")))
    check("active==='storage' && b.up && left(b.busy)>1190 && state.coins===before && !used()")
    ev("b.busy=1;tick();show('storage')")
    check("capacity()===34 && opening(b)")
    tap('openStore')
    ev("run('openStore');show('bag')")
    check("capacity()===44 && !$('.stockCard') && !!$('.emptyBin')")
    browser.close()
server.shutdown()
print("PASS v11 overflow, workshop collection, adjustable quotes, old goods, direct upgrades and prices")
