"""Calendar, economy, touch input and stalled production regression tests."""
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
    page = browser.new_page(viewport={"width": 740, "height": 360}, has_touch=True, is_mobile=True)
    page.set_default_timeout(12000)
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    ev = page.evaluate

    def load():
        page.goto(f"http://127.0.0.1:{server.server_port}/"+os.getenv("GAME_PAGE", "index.html"))
        page.wait_for_function("booted && !document.getElementById('splash')")

    def check(code):
        assert not errors, errors
        assert ev(code), (code, ev("[active,state.daily,handId,state.xp]"))

    # Begin one second before midnight in Tehran. No waiting on the real clock.
    page.add_init_script("Object.defineProperty(window,'stamp',{get:()=>+sessionStorage.clock||Date.UTC(2026,1,1,20,29,59),set:t=>sessionStorage.clock=t});Date.now=()=>stamp")
    load()
    check("active==='daily' && state.daily.index===0 && left(state.daily.next)===1")
    check("state.objects.length===4 && ['coop','plot','home','barn'].every(k=>count(k)===1)")
    check("find(-1)===state.store && !state.objects.some(o=>o.k==='path')")
    check("groups.every(g=>g.list.every((k,j)=>!j||defs[k][3]>=defs[g.list[j-1]][3]))")
    check("['coop','goat','cow'].every(k=>amount({k,rank:3})===1&&maxRank({k})===1)")
    ev("run('dailyClaim');run('dailyClaim')")
    check("state.gems===4 && document.querySelectorAll('.dailyCheck').length===1")
    load()
    check("!dialog.open && state.gems===4 && state.daily.collected===1")
    ev("stamp+=1000;refresh()")
    check("active==='daily' && state.daily.index===1 && left(state.daily.next)===86400")
    for day, reward in enumerate([1, 1, 2, 2, 2, 7], start=1):
        if day > 1:
            ev("stamp+=dayMS;refresh()")
        check(f"active==='daily' && state.daily.index==={day}")
        ev("window.before=state.gems;run('dailyClaim');run('dailyClaim');hide()")
        check(f"state.gems-before==={reward} && state.daily.collected==={2**(day+1)-1}")
    ev("stamp+=dayMS;refresh()")
    check("state.daily.index===0 && !state.daily.collected")
    ev("hide();stamp+=dayMS;refresh();hide();stamp+=2*dayMS;refresh()")
    check("active==='daily' && state.daily.index===0 && !state.daily.collected")

    ev("""hide();run('skipLesson');record('sales',1);show('festival')""")
    check("$('.missions button').dataset.go==='mission:1'")
    ev("""run('mission:1');run('mission:1');show('prizes');run('prize:0:free');run('prize:0:free')""")
    check("state.event.score===10 && state.event.claimed.join()==='free0' && state.bag[127]===1")
    load()
    ev("show('festival');run('mission:1');show('prizes');run('prize:0:free')")
    check("state.event.score===10 && state.bag[127]===1 && !eligible(0,'free')")
    ev("""hide();state.xp=levels[10];state.gems=55;state.bag={187:1,114:23};
          show('storage');run('upgrade:-1')""")
    check("active==='supplies' && supplies.bill.total===17 && used()===capacity()")
    ev("run('backSupplies')")
    check("active==='storage' && state.gems===55 && !state.store.busy")
    ev("run('upgrade:-1');run('buySupplies');run('buySupplies')")
    check("state.gems===38 && !state.bag[187] && used()===23 && state.store.up")
    ev("""hide();state.store.busy=1;tick();inaugurate(state.store);save()""")
    load()
    check("capacity()===34 && find(-1)===state.store && count('barn')===1")
    check("upgrade({k:'villa',rank:2}).materials[191]===6 && upgrade({k:'cottage',rank:2}).materials[189]===4")
    ev("""state.bag={};state.xp=levels[39];state.sound=false;
      window.a=at(19,20);window.b={...a,x:20,id:++state.uid};window.c={...a,x:21,id:++state.uid};
      state.objects.push(b,c);a.end=now()+59000;b.end=now()+15000;c.end=now()+61000;
      resetCounters();openHand(a);run('handSpeed:'+a.id)""")
    check("ready(a)&&handId===b.id&&!ready(b)&&state.gems===38")
    ev("run('handSpeed:'+b.id)")
    check("handId===b.id&&!!$('.toolDisc')&&ready(b)&&!ready(c)&&state.gems===38")
    ev("""window.shop={id:++state.uid,k:'cafe',x:16,y:16,rank:1,queue:[],tray:[172,172]};
      state.objects.push(shop);state.bag={171:4,175:2};openShop(shop);enqueue(shop,172);enqueue(shop,172)""")
    check("left(shop.queue[0].end)===1560 && !shop.queue[1].end")
    ev("stamp+=7200000;tick();render();save()")
    check("shop.queue[0].blocked && !shop.queue[1].end && !!$('#dropLine .blocked') && !$('#panel .timePay')")
    load()
    ev("window.shop=at(16,16);openShop(shop);run('takeReady:'+shop.id+':0')")
    check("shop.tray.length===2 && shop.queue.length===1 && left(shop.queue[0].end)===1560 && state.bag[172]===1")
    ev("enqueue(shop,172)")
    check("active==='supplies' && supplies.bill.items.length===2")
    ev("run('backSupplies');hide();openShop(shop)")
    card=page.locator('#recipeList [data-drag="172"]')
    card.tap()
    check("!$('#recipeInfo')")
    card.hover()
    page.mouse.down()
    page.wait_for_timeout(110)
    check("!$('#recipeInfo')")
    page.wait_for_timeout(650)
    check("!!$('#recipeInfo')")
    page.mouse.up()
    check("!$('#recipeInfo')")
    ev("""hide();stamp+=30000;tick();resetView();paint();drawMotion()""")
    check("""customerHits.length>=4 && customerHits.every(c=>
       pick(c.x,c.y).customer===c.id && pick(c.body,c.top+4).customer===c.id &&
       pick(c.body,c.foot).customer===c.id)""")
    check("state.trains.every((t,i)=>nextTrain(i).destination!==t.destination)")
    browser.close()
server.shutdown()
print("PASS Tehran daily streak, 10-point prize, upgrades, shortages, free chain, queued output, hold, visitors and trains")
