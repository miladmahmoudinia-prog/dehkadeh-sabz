"""Gameplay invariants shared by the standalone page and the Android WebView."""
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
        page.evaluate("if(active==='daily'){hide();guidePlayer()}")

    def check(code):
        assert not errors, errors
        assert ev(code), code

    def tap(route):
        page.locator('[data-go="'+route+'"]:visible').last.tap()

    load()
    ev("run('skipLesson');state.sound=false")
    check("capacity()===24 && count('barn')===1 && !groups.some(g=>g.list.includes('barn'))")
    check("state.visits.length>=4 && availableSeeds().join()==='wheat' && !state.trains.length")
    check("!$('#goal') && $('#farmtools').children.length===2 && !$('[data-go=finishTool]')")
    check("levels.slice(2).every((v,i)=>v-levels[i+1]>levels[i+1]-levels[i])")
    check("Object.values(goods).every(g=>!g[5]||Object.keys(g[5]).every(n=>goods[n][2]<=g[2]))")
    check("Object.entries(livestock).every(([k,s])=>defs[k][3]>=goods[s.feed][2])")
    check("maxAt('plot',4)===3 && maxAt('coop',4)===1 && maxAt('coop',12)===2 && maxAt('coop',13)===3")
    check("speedCost(2700)>=5 && speedCost(3600)>speedCost(2700) && speedCost(300)<speedCost(901)")
    ev("""window.bird=at(17,20);window.side=footprint('coop');
          state.xp=levels[3];tick();resetCounters();openDock(0)""")
    check("!reason('coop',bird.x+side,bird.y,bird) && reason('plot',bird.x+side-.125,bird.y) && reason('plot',23.25,22)")
    check("state.trains.length===1 && state.trains[0].cars.every(c=>localProduct(c.n))")
    ev("state.coins=0;askBuild('grocer')")
    check("active==='population:grocer' && $('.requirements .deficit') && $('.requirements').dir==='ltr'")
    ev("""hide();state.objects.push({id:++state.uid,k:'cottage',x:16,y:17,queue:[],rank:2});
          state.gems=80;state.coins=2;askBuild('grocer');window.fee=buildGems('grocer')""")
    check("active==='shortage:grocer' && fee>1")
    tap('payBuild:grocer')
    check("ghost.gems===fee && state.gems===80 && state.coins===2 && !reason(ghost.k,ghost.x,ghost.y)")
    tap('place')
    check("state.coins===0 && state.gems===80-fee && !complete('grocer')")
    ev("""window.building=state.objects.find(o=>o.k==='grocer');
          building.busy=1;tick();resumeVillage();save()""")
    check("opening(building) && !complete('grocer')")
    load()
    ev("""window.building=state.objects.find(o=>o.k==='grocer');
          tap({o:building});inaugurate(building);show('cart')""")
    check("complete('grocer')===1 && state.event.log.build===1 && $('.station .track.locked')")
    ev("""state.xp=levels[23];tick();resetCounters();show('cart');
          for(const [i,t] of state.trains.entries()){
           if(new Set(t.cars.map(c=>c.n)).size!==4)throw Error('duplicate wagons');
           for(let j=0;j<4;j++){
            const {n,q}=t.cars[j];
            if(!unlocked(n)||t.end)throw Error('invalid freight');
            state.bag[n]=q;
            show('cargo:'+i+':'+j);run('loadCar:'+i+':'+j);run('loadCar:'+i+':'+j);
            if(state.bag[n])throw Error('load payment');
           }
          }
          window.freightCopy=JSON.stringify(state.trains);save()""")
    check("state.trains.length===3 && state.trains.every((t,i)=>t.end-t.start===1800000*(i+1))")
    before = ev("freightCopy")
    load()
    assert before == ev("JSON.stringify(state.trains)")
    ev("show('cart');run('receive:0');window.clock14=Date.now;Date.now=()=>clock14()+1800000;window.prize=state.trains[0].prize;refresh()")
    check("!state.event.log.ship && !!$('[data-go=\"receive:0\"]')")
    tap('receive:0')
    ev("run('receive:0')")
    check("state.event.log.ship===1 && state.bag[prize]===1 && state.trains[0].cars.every(c=>!c.loaded)")
    ev("""hide();state.xp=0;delete state.event;initFestival();show('festival');
          for(const k of ['sow','harvest','sales','item114','item3'])record(k,300);
          for(let count=0;count<=missions.length;count++){
           const i=missions.findIndex((m,i)=>missionReady(i));
           if(i===-1)break;
           claimMission(i);
           if(visibleMission(missions[i],i))throw Error('repeated mission');
          }""")
    check("state.event.score===500 && !missions.some(visibleMission)")
    ev("""hide();state.land.push(64);state.visits[0].walkSeed=.999;
          state.visits[0].guide=false;delete state.visits[0].spot;planWalks();""")
    check("walks.every(w=>w.every(p=>owned(...uniso(...p)))) && walks.some(w=>w.some(p=>zone(...uniso(...p))===64))")
    check("!dialog.open")
    browser.close()
server.shutdown()
print("PASS progression, requirements, build payments, ribbon persistence, rail freight, festival and visitors")
