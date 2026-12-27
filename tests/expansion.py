"""Regression checks for clearing, reward scarcity, visitors and orchard turnover."""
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
url = f"http://127.0.0.1:{server.server_port}/"+os.environ.get("GAME_PAGE","index.html")
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.getenv("CHROMIUM") or None)
    width,height=map(int, os.getenv('SIZE','844x390').split('x'))
    page=browser.new_page(viewport=dict(width=width,height=height),has_touch=True,is_mobile=True)
    errors=[]
    page.on('pageerror',lambda e: errors.append(str(e)))
    page.set_default_timeout(5500)
    ev=page.evaluate
    def load():
        page.goto(url)
        page.wait_for_function('booted && !document.getElementById("splash")')
        page.evaluate("if(active==='daily'){hide();guidePlayer()}")
    def act(route):
        page.locator('[data-go="'+route+'"]:visible').last.tap()
        page.wait_for_timeout(100)
    def check(code):
        assert ev(code),code
        assert not errors,errors
    load()
    act("skipLesson")
    check("state.coins===165 && state.gems===3 && !state.bag[127] && !state.bag[128]")
    ev("openHand(at(19,20));paint()")
    check("customerHits.some(c=>c.id===0) && $('#hand').textContent.includes('برداشت گندم')")
    ev("stopTool();show('customer:0')")
    check("!$('.person strong') && $('.trade h3').textContent==='گندم'")
    ev("hide();state.xp=12;state.coins=1400;state.bag[127]=state.bag[128]=2;resetCounters();inspectLot(64)")
    check("lots.map(regionCost).some(x=>x.lv===1 && x.cost>85000 && x.axe>=10 && x.rope>=10 && x.minutes>=480)")
    act("inspectLot:64")
    act("buy:64")
    ev("run('buy:64')")
    check("!owned(16,24) && !!reason('plot',16,24) && state.coins===750 && !state.bag[127] && !state.bag[128]")
    end=ev("state.projects[64].end")
    check("left(state.projects[64].end)>1195 && !state.event.log.land")
    load()
    check(f"!owned(16,24) && state.projects[64].end==={end} && state.coins===750")
    ev("state.projects[64].end=now()-1;save()")
    load()
    ev("tick();tick()")
    check("!owned(16,24) && openingLot(64)")
    ev("tap({region:64});tap({region:64})")
    check("owned(16,24) && !state.projects[64] && state.event.log.land===1 && state.land.length===5")
    ev("state.xp=levels[2];state.bag[127]=state.bag[128]=1;state.gems=15;inspectLot(43)")
    act("inspectLot:43")
    act("buy:43")
    ev("run('supplyLot:43')")
    check("lotMode==='supply' && !state.projects[43] && state.gems===15 && state.coins===750 && state.bag[128]===1")
    ev("state.gems=42;renderLot(43,'supply')")
    act("supplyLot:43")
    check("state.coins===0 && state.gems===14 && state.projects[43] && !state.bag[127] && !state.bag[128]")
    ev("window.fee=rushCost(state.projects[43])")
    act("rushLot:43")
    ev("run('rushLot:43');tap({region:43})")
    check("state.gems===14-fee && state.event.log.land===2 && !state.projects[43] && state.land.includes(43)")
    # Boundary rolls for the three rates and the fallback award on a full bag.
    ev("Math.random=()=>.02;findSupply(1);Math.random=()=>.06;findSupply(3);Math.random=()=>.10;findSupply(5)")
    check("state.findProgress===9 && !state.bag[127] && !state.bag[128]")
    ev("Math.random=()=>.019;findSupply(1);Math.random=()=>.059;findSupply(3);Math.random=()=>.099;findSupply(5)")
    check("state.findProgress===0 && state.bag[127]===1 && state.bag[128]===1 && state.bag[187]===1")
    ev("Math.random=()=>.99;state.bag[114]+=capacity()-used();for(let i=0;i<60;i++)findSupply(1)")
    check("used()===capacity() && state.findProgress===60 && state.bag[128]===1")
    ev("state.bag[114]--;findSupply(1)")
    check("used()===capacity() && state.findProgress===0 && state.bag[191]===1 && state.xp===levels[2]")
    ev("""state.xp=levels[29];state.coins=1500;state.bag={114:4};state.objects.push({k:'cottage',x:16,y:17,rank:4,id:++state.uid,queue:[]});state.visits=[];tick();
        for(const v of state.visits)v.arrive=now()-10;
        ghost={k:'garden',x:20,y:21};commit();stopTool();window.treeBed=at(20,21);treeBed.busy=1;inaugurate(treeBed);treeBed.rank=2""")
    check("new Set(state.visits.map(v=>v.face)).size>=4 && new Set(state.visits.map(v=>v.order)).size>=4")
    for seed,minutes in zip(['grove','orange','apple','peach','grape'],[30,40,50,55,60]):
        ev(f"window.before=state.coins;window.seedType='{seed}'")
        check("plant(treeBed,seedType) && state.coins===before-seedCost(seedType) && !plant(treeBed,seedType)")
        check(f"Math.abs(left(treeBed.end)-{minutes*60})<=1")
        ev("treeBed.end=now()-1;openHand(treeBed);paint()")
        check("customerHits.length>=4 && $('#hand').textContent.includes(seedName(seedType))")
        check("harvest(treeBed) && garden(treeBed) && !treeBed.end && !treeBed.seed && !harvest(treeBed)")
        ev("stopTool()")
    browser.close()
server.shutdown()
print("PASS timed lots, offline completion, payment guards, drops, visitors and all five replantings")
