"""Landscape tutorial, unlocks, production clocks and single-credit persistence."""
import http.server
import os
from pathlib import Path
import threading
from playwright.sync_api import sync_playwright

os.chdir(Path(__file__).resolve().parents[1])
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), http.server.SimpleHTTPRequestHandler)
threading.Thread(target=server.serve_forever, daemon=True).start()
url = f"http://127.0.0.1:{server.server_port}/"+os.environ.get("GAME_PAGE","index.html")
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.getenv("CHROMIUM") or None)
    width, height = map(int, os.getenv('SIZE','844x390').split('x'))
    page = browser.new_page(viewport=dict(width=width,height=height),has_touch=True,is_mobile=True)
    errors = []
    page.on('pageerror', lambda e: errors.append(str(e)))
    page.set_default_timeout(7000)
    ev = page.evaluate

    def load():
        page.goto(url)
        page.wait_for_function('booted && !document.getElementById("splash")')

    def check(code):
        assert ev(code), (code, ev("[active,handId,state.lesson,$('#lessonLine').innerText]"))
        assert not errors, errors

    def press(route):
        page.locator('[data-go="'+route+'"]:visible').last.tap()
        page.wait_for_timeout(175)

    def follow():
        page.wait_for_function("!$('#coach').hidden")
        page.touchscreen.tap(*ev("middle($('#lessonTarget'))"))
        page.wait_for_timeout(200)

    load()
    check("!$('#coach').hidden && $('#lessonLine span').innerText.includes('گندم')")
    follow()
    check("handId===at(19,20).id")
    follow()
    check("state.lesson.harvested && state.xp===4")
    follow()
    check("active==='customer:0'")
    press("deliver:0")
    check("state.sales===1 && state.xp===4 && state.lesson.order")
    load()
    check("state.lesson.harvested && state.lesson.order && !state.lesson.planted")
    follow()
    check("!$('#seeds').hidden && document.querySelectorAll('[data-seed]').length===1 && !$('.moreSeed')")
    follow()
    check("seedMode==='wheat'")
    page.touchscreen.tap(*ev('screen(...pos(seedTarget))'))
    page.wait_for_timeout(220)
    check("state.lesson.planted && state.coins===197")
    follow()
    check("$('#seeds').hidden")
    follow()
    check("find(handId)?.k==='coop'")
    follow()
    check("state.lesson.fed && state.xp===4 && left(at(17,20).end)>295")
    follow()
    check("active==='catalog' && !document.querySelector('[data-go=\"category:5\"]')")
    press('category:0')
    check("!!$('#shelf .locked') && !$('#shelf [data-kind=garden]') && !$('#shelf [data-kind=cow]')")
    follow()
    check("ghost && ghost.k==='plot'")
    follow()
    check("state.lesson.built && count('plot')===2")
    follow()
    follow()
    check("active==='profile'")
    page.locator('#villageName').fill('گیلان')
    press('name')
    load()
    check("!state.lesson && $('#player span').textContent==='گیلان' && $('#coach').hidden")

    ev("show('bag')")
    check("!$('#content [data-go=\"item:133\"]') && !!$('#content [data-go=\"item:114\"]')")
    ev("show('festival')")
    check("!$('#content [data-go=\"mission:2\"]') && !$('#content [data-go=\"mission:26\"]')")
    ev("show('book')")
    check("!$('#content [data-go=\"book:orange\"]') && !!$('#content [data-go=\"book:114\"]')")
    ev("show('level')")
    press("inspect:0")
    check("!$('#medalTip').hidden && $('#medalTip').textContent.includes('برنج')")
    press("close")
    ev("at(19,20).end=now()+80000;openHand(at(19,20))")
    check("gemCost(at(19,20))===1")
    ev("at(19,20).end=now()+60000;refresh()")
    check("gemCost(at(19,20))===0 && $('#hand .timePay').textContent.includes('مجانی')")
    page.locator('#hand .timePay').tap()
    check("state.gems===3 && ready(at(19,20))")
    ev("closeHand();state.xp=8;resetCounters();harvest(at(19,20))")
    page.wait_for_function("active==='promotion:2'")
    check("state.gems===3 && state.coins===194 && state.promotions.join()==='2'")
    load()
    check("active==='promotion:2' && state.gems===3 && state.coins===194")
    press("close")
    load()
    check("!state.promotions.length && !dialog.open && state.gems===3 && availableSeeds().length===2")
    ev("""for(let level=1;level<=50;level++){
      state.xp=levels[level-1];resetCounters();stopTool();openSeeds();
      const names=()=>Array.from(document.querySelectorAll('[data-seed]'),el=>el.dataset.seed);
      const all=names();if($('.moreSeed')){run('moreSeed');all.push(...names())}
      if(all.join()!==seeds.filter(k=>defs[k][3]<=level).join())throw Error('seed '+level);
      if(choicesFor({k:'garden'}).some(k=>!known(k)))throw Error('tree '+level);
      if(recipesOf({k:'dairy'}).some(n=>goods[n][2]>level))throw Error('recipe '+level);
      for(const row of discoveries(level))for(const item of row)if(!explain(item[2]))throw Error('guide');
    }""")
    ev("stopTool();state.xp=levels[5];openDock(0)")
    check("choicesFor({k:'garden'}).join()==='grove,orange' && !$('#shelf [data-kind=apple]') && !!$('#shelf [data-kind=garden]')")
    ev("closeDock();openHand(at(19,20));switchVillage();openShop(at(19,14))")
    check("active.startsWith('shop:') && !$('#panel .timePay')")
    ev("window.factory=at(19,14);enqueue(factory,97);factory.queue[0].end=now()+50000;refresh()")
    check("$('#panel .timePay span').innerText==='مجانی'")
    page.locator('#panel .timePay').tap()
    check("state.gems===16 && factory.tray.includes(97)")
    ev("show('cart');window.balance0=state.coins")
    press('ship:0')
    press('ship:4')
    check("Object.keys(state.freight).length===2 && state.bag[0]===6 && state.bag[114]===1")
    ev("state.freight[0].end=now()+250;render()")
    page.wait_for_function("!!document.querySelector('[data-go=\"collect:0\"]')")
    press('collect:0')
    ev("run('collect:0');run('collect:4')")
    check("!state.freight[0] && !!state.freight[4] && state.coins===balance0+Math.floor(price(routes[0][1])*1.5)")
    ev("state.shipment={name:'لاهیجان',value:88,end:now()-1};initFour();initFour();run('collect:1')")
    check("!state.shipment && state.coins===balance0+Math.floor(price(routes[0][1])*1.5)+88")
    browser.close()
server.shutdown()
print("PASS guided touches, unlock levels, timers, reward persistence, workshop and caravan")
