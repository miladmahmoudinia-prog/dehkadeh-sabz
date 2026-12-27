"""Regression tests for the timed village, persisted visitors and mobile overlays."""
import http.server
import os
import threading
from pathlib import Path
from playwright.sync_api import sync_playwright

os.chdir(Path(__file__).resolve().parents[1])
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), http.server.SimpleHTTPRequestHandler)
threading.Thread(target=server.serve_forever, daemon=True).start()
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.getenv("CHROMIUM") or None)
    page = browser.new_page(viewport={"width": 740, "height": 340}, has_touch=True, is_mobile=True)
    page.set_default_timeout(12000)
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    ev = page.evaluate

    def check(code):
        assert not errors, errors
        assert ev(code), (code, ev("[active,handId,selectedLot,lotMode,lvl(),state.gems]"))

    def hold(selector):
        page.locator(selector).hover()
        page.mouse.down()
        page.wait_for_timeout(470)

    def ready():
        page.wait_for_function("booted && !document.getElementById('splash')")
        ev("hide();delete state.lesson;paint()")

    page.goto(f"http://127.0.0.1:{server.server_port}/"+os.getenv("GAME_PAGE", "index.html"))
    ready()
    check("""frontier().length===96 && !badges.some(b=>b.marker) &&
      groups.flatMap(g=>g.list).every(k=>defs[k][5]>0) &&
      [...seeds,...saplings].every(k=>seedCost(k)<goods[defs[k][7]][1]) &&
      levels.every((x,j)=>j<2||x-levels[j-1]>levels[j-1]-levels[j-2]) &&
      orderXP({138:2})===28 && orderXP({114:4})===5""")
    # Optimistic first hour: free last minute, unlimited seed money, instant
    # access to the plot quota, and four-wheat orders always available.
    pace = ev("""()=>{
      let xp=8,bag=0;
      for(let m=0;m<60;m++){
       const level=levels.filter(x=>x<=xp).length,plots=maxAt('plot',level);
       bag+=plots;xp+=3*plots+orderXP({114:4})*Math.floor(bag/4);bag%=4
      }
      return [xp,levels.filter(n=>xp>=n).length]
    }""")
    print("Wheat hour",pace)
    assert 4 <= pace[1] < 10
    ev("focus(...lotCenter(33),1);paint()")
    page.touchscreen.tap(*ev("screen(...lotCenter(33))"))
    check("selectedLot===33 && lotMode==='axe' && !$('#lot .lotCaption')")
    page.locator('[data-go="inspectLot:33"]').tap()
    page.locator('[data-go="buy:33"]').tap()
    check("lotMode==='supply' && !$('#lot [data-go=prizes]') && !state.projects[33]")
    ev("""deselectLot();resetView();paint();window.oldVisits=JSON.stringify(state.visits);
       for(const v of state.visits)v.arrive-=7200000;
       state.nextVisitors=1;visitTick();paint();drawMotion()""")
    check("""state.visits.every((v,i)=>v.order===JSON.parse(oldVisits)[i].order&&!v.depart&&
      v.spot===JSON.parse(oldVisits)[i].spot) && customerHits.length>=4 &&
      customerHits.every(c=>c.top-c.y<30 && !at(...uniso(...fromScreen(c.x,c.y))))""")
    old=ev("state.visits[0]")
    ev("show('customer:0');run('swap:0');tick();save()")
    check("left(state.visits[0].arrive)>=148 && !waiting(state.visits[0])")
    page.reload()
    ready()
    check("state.visits[0].depart && state.visits[0].order==="+str(old["order"]))
    ev("state.visits[0].arrive=now()-1;tick();paint()")
    new=ev("state.visits[0]")
    assert old['order']!=new['order'] and old['face']!=new['face'] and not new['depart']
    ev("""window.plot=at(19,20);plot.rank=4;harvest(plot);openSeeds(null,plot)""")
    check("state.xp===3 && state.bag[114]===6 && !plot.seed")
    hold('[data-seed=wheat]')
    check("!$('#seedInfo').hidden && $('#seedInfo').innerText.includes(fa(6))")
    page.mouse.up()
    ev("openHand(at(17,20))")
    hold(".toolDisc")
    check("$('#recipeInfo .requirements').innerText.includes(fa(6))")
    page.mouse.up()
    check("!$('#recipeInfo') && !at(17,20).end")
    ev("""stopTool();window.cow={id:++state.uid,k:'cow',rank:1,queue:[],x:19,y:22,end:now()+40000};
       state.objects.push(cow);window.cam=[cx,cy,z].join();openHand(cow);run('handSpeed:'+cow.id)""")
    check("cam===[cx,cy,z].join() && !!$('#hand .a112') && ready(cow)")
    ev("""plant(plot,'wheat');plot.end=now()+20000;openHand(plot)""")
    check("!$('#hand').textContent.includes('آبیاری')")
    ev("run('handSpeed:'+plot.id)")
    check("cam===[cx,cy,z].join() && !!$('#hand .a110')")
    ev("""stopTool();state.xp=levels[5];state.coins=2000;resetCounters();
       ghost={x:22,y:22,k:'plot'};commit();window.site=at(22,22)""")
    check("left(site.busy)>110&&!plant(site,'wheat')")
    check("""[[4,4],[W-4,H-4],[W-5,6],[4,H-4]].every(([px,py])=>{
      const [a,b]=pos(site);focus(a+W/2-px,b+H/2-py,1);paint();
      const t=badges.find(t=>t.o===site);
      return t&&t.sx>36&&t.sx<=W-36&&t.sy>=21&&t.sy<=H-38
    })""")
    ev("site.busy=1;tick();tap({o:site});resetView()")
    check("!site.busy && plant(site,'rice')")
    ev("""window.shop={id:++state.uid,k:'grocer',x:16,y:16,rank:1,queue:[],tray:[]};
          state.objects.push(shop);state.bag={93:3};openShop(shop)""")
    check("!$('.choiceInfo')&&!$('#recipeInfo')&&!$('#panel .requirements')")
    hold('[data-drag="129"]')
    check("!!$('#recipeInfo .a93')")
    target=page.locator('.vacant').first.bounding_box()
    page.mouse.move(target['x']+16,target['y']+12,steps=6)
    check("!!$('#recipeInfo') && !!$('.aim')")
    page.mouse.up()
    check("!$('#recipeInfo') && shop.queue.length===1 && state.bag[93]===1")
    ev("hide();state.harvest=25;window.g=state.gems;show('achievements')")
    page.locator('[data-go="badge:0:0"]').tap()
    ev("run('badge:0:0')")
    check("state.gems===g+1 && state.badges[0]===1 && !!$('.stars .lit')")
    ev("state.bag={};show('cart')")
    for w,h in [(640,320),(800,360),(1024,480)]:
        page.set_viewport_size(dict(width=w,height=h))
        page.locator('[data-go="cargo:0:0"]').tap()
        check("""$('.station') && [...document.querySelectorAll('.waybill,.waybill button')].every(e=>{
           const b=e.getBoundingClientRect();return b.left>=0 && b.right<=innerWidth && b.bottom<=innerHeight && b.top>=0
        })""")
        page.locator('#close').tap()
        check("active==='cart'&&dialog.open")
        page.locator('[data-go="cargo:0:0"]').tap()
        page.locator('[data-go="loadCar:0:0"]').tap()
        check("active==='supplies' && !!$('.station')")
        page.locator('#close').tap()
        check("active==='cart'&&dialog.open")
    ev("""hide();state.progression=15;state.xp=402;state.levelCredit=0;
      state.objects.push({id:++state.uid,k:'cottage',x:16,y:22,rank:2,queue:[]});
      initFour();initFour();save()""")
    check("lvl()===8 && state.xp===402 && people()===14 && progressXP()===levels[7]+295")
    page.reload()
    ready()
    check("state.badges[0]===1 && lvl()===8 && people()===14 && state.progression===17")
    browser.close()
server.shutdown()
print("PASS v17 economy, land, visitors, timers, tray gestures, train overlays, honors and migration")
