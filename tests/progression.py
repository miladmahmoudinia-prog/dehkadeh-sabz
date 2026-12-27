"""Economy, timed orchards, season entitlement, save migration and land checks."""
import os
from legacy import LEGACY
import http.server
import threading
from pathlib import Path
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
os.chdir(root)
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), http.server.SimpleHTTPRequestHandler)
threading.Thread(target=server.serve_forever, daemon=True).start()
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.getenv("CHROMIUM") or None)
    page = browser.new_page(viewport={"width": 640, "height": 320}, is_mobile=True, has_touch=True)
    page.set_default_timeout(7000)
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    ev = page.evaluate

    def check(code):
        assert not errors, errors
        assert ev(code), code

    def tap(route):
        page.locator(f'[data-go="{route}"]:visible').last.tap()
        page.wait_for_timeout(125)

    def ready():
        page.wait_for_function("booted && !document.getElementById('splash')")
        page.evaluate("if(active==='daily'){hide();guidePlayer()}")

    page.goto(f"http://127.0.0.1:{server.server_port}/"+os.getenv("GAME_PAGE", "GilehJa-Bazaar.html"))
    ready()
    ev(LEGACY)
    check("seeds.filter(k=>defs[k][3]===1).join()==='wheat' && goods[114][4]===2 && goods[0][4]===3")
    check("seeds.every(k=>defs[k][3]===goods[defs[k][7]][2] && seedPrice[k]<goods[defs[k][7]][1])")
    check("Object.values(goods).every(g=>!g[5]||Math.max(defs[g[3]][3],orderLevel(g[5]))<=g[2])")
    check("passages.every(([,level,req])=>orderLevel(req)<=level)")
    check("frontier().length===96 && new Set(frontier().map(i=>regionCost(i).lv)).size===1")
    check("new Set(lots.map(i=>regionCost(i).cost)).size>=25")
    check("""lots.every(i=>core.includes(i)||lots.some(j=>ring(j)<ring(i) &&
      Math.abs(i%10-j%10)+Math.abs(Math.floor(i/10)-Math.floor(j/10))===1))""")
    tap("map")
    check("!dialog.open && selectedLot===64 && !$('#lot [data-go^=buy]')")
    ev("run('buy:64');run('cancelLot');state.sales=4;leave(0,true);sync()")
    check("state.xp===5 && state.land.length===4 && state.sales===5 && state.bag[127]===1")
    ev("""for(let i=0;i<30;i++){
      const v=state.visits[i%2];v.arrive=now()-100;v.depart=now()-40000;visitTick();
      if(orderLevel(jobs[v.order][1])>lvl())throw Error('locked order')
    }
    harvest(at(19,22));harvest(at(19,23));harvest(at(19,20));harvest(at(20,20));show('festival')""")
    tap('mission:0')
    ev("run('mission:0')")
    check("state.event.score===10 && state.xp===17")
    tap("prizes")
    ev("window.cash=state.coins;window.gems0=state.gems")
    tap("prize:0:free")
    ev("run('prize:0:free');run('prize:0:gold')")
    check("state.coins===cash && state.bag[127]===2 && state.gems===gems0 && state.event.claimed.length===1")
    tap("gold")
    check("!checkout && !state.event.gold && !document.querySelector('[data-go^=confirmPack]')")
    tap('tryStore:gold_season')
    check("demo && checkout.mode==='test' && !state.event.gold")
    tap('confirmPack:gold_season')
    check("state.event.gold && state.coins===3840 && state.gems===16 && !eligible(0,'gold')")
    ev("state.event.score=60;render();window.rope=state.bag[127];state.bag[0]+=capacity()-used()")
    tap("prize:3:gold")
    check("state.bag[127]===rope && eligible(3,'gold')")
    ev("state.bag[0]-=5")
    tap("prize:3:gold")
    tap("prize:2:free")
    check("state.bag[127]===rope+3 && !eligible(3,'gold') && !eligible(2,'free')")
    ev("state.event.until=now()-1;refresh()")
    check("!state.event.gold && state.event.score===0 && state.bag[127]===rope+3")
    tap('gold')
    ev("state.event.until=now()-1")
    tap('confirmPack:gold_season')
    check("!state.event.gold && state.trialSequence===1")
    ev("switchVillage()")
    check("!demo && !state.event.gold && state.event.score===10 && state.coins===cash && state.bag[127]===2")
    ev("""state.xp=levels[30];at(19,18).rank=4;at(20,18).rank=4;state.coins=4000;resetCounters();
    window.place=(k,x,y)=>{ghost={k,x,y};commit()};
    place('garden',23,23);place('garden',23,22);
    for(const bed of [at(23,23),at(23,22)]){bed.busy=1;inaugurate(bed)}
    plant(at(23,23),'grove');plant(at(23,22),'apple');
    window.tree1=at(23,23);window.tree2=at(23,22)""")
    check("left(tree1.end)===1800 && left(tree2.end)===3000 && state.xp===levels[30]")
    ev("tree1.end=tree2.end=now()-1;harvest(tree1);harvest(tree1);harvest(tree2)")
    check("garden(at(23,23)) && !tree1.seed && state.bag[26]===1 && state.bag[133]===1 && !tree2.seed && !tree2.end")
    ev("place('saw',16,21)")  # Occupied by the original coop
    check("!count('saw')")
    ev("state.land.push(64);place('saw',16,24);window.saw=at(16,24);window.beforeXP=state.xp;saw.busy=now()-1;tick();tap({o:saw});openShop(saw)")
    check("state.xp===beforeXP && recipesOf(saw).join()=== '99,100,136' && !!canProduce(saw,127)")
    ev("state.bag[26]+=2;enqueue(saw,99);saw.queue[0].end=now()-1;tick()")
    check("state.bag[26]===1 && state.xp===beforeXP && saw.tray[0]===99")
    ev("takeTray(saw,0);hide();window.barn=state.store;barn.rank=2;state.bag[187]=state.bag[188]=3;window.beforeXP=state.xp;run('upgrade:'+barn.id)")
    check("barn.busy && !state.bag[187] && !state.bag[188] && state.xp===beforeXP")
    ev("barn.busy=now()-1;tick();run('upgrade:'+barn.id);run('openStore')")
    check("barn.rank===3 && !barn.busy && state.xp===beforeXP")
    # Old 8x8 lots and in-flight purchases must survive migration exactly once.
    ev("""delete state.lotSize;state.land=[12];state.clearing={17:now()+999999};
      state.event.gold=true;state.event.claimed=['free0'];save()""")
    page.reload()
    ready()
    check("state.land.length===8 && owned(16,24) && owned(23,31) && !owned(24,31) && !state.clearing")
    check("state.event.gold && !eligible(0,'free') && state.bag[127]===2")
    ev("initFour()")
    check("state.land.length===8 && state.bag[127]===2")
    assert not errors, errors
    browser.close()
server.shutdown()
print('PASS level gates, orders, season tracks, storage, trees, carpentry, upgrades and migration')
