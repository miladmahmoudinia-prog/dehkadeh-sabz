"""Touch regression for inventory, production, horizontal strips and the Caspian coast."""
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
    cdp=page.context.new_cdp_session(page)
    errors=[]
    page.on('pageerror',lambda e: errors.append(str(e)))
    page.set_default_timeout(5500)
    ev=page.evaluate
    def load():
        page.goto(url)
        page.wait_for_function('booted && !document.getElementById("splash")')
        page.evaluate("if(active==='daily'){hide();guidePlayer()}")
        ev("window.place11=(k,x,y)=>{ghost={k,x,y};commit();stopTool()};void 0")
    def target(x,y):
        return ev(f'screen(...pos(at({x},{y})))')
    def tap(x,y):
        page.touchscreen.tap(*target(x,y))
        page.wait_for_timeout(110)
    def mid(sel):
        box=page.locator(sel).first.bounding_box()
        return [box['x']+box['width']/2,box['y']+box['height']/2]
    def event(t,pos=None):
        pts=[] if not pos else [dict(x=pos[0],y=pos[1],id=1)]
        cdp.send('Input.dispatchTouchEvent',dict(type='touch'+t,touchPoints=pts))
    def swipe(start,*points):
        a=mid(start) if isinstance(start,str) else start
        event("Start",a)
        for b in points:
            for t in [.2,.45,.75,1]:
                event("Move",[a[0]*(1-t)+b[0]*t,a[1]*(1-t)+b[1]*t])
            a=b
        event("End")
        page.wait_for_timeout(100)
    def act(route):
        page.locator('[data-go="'+route+'"]:visible').last.tap()
        page.wait_for_timeout(100)
    def check(code):
        assert ev(code),(code,ev("[active,seedMode,at(19,20)?.seed,state.coins,state.promotions,seedTarget?.id,pulling?.kind]"))
        assert not errors,errors
    load()
    act("skipLesson")
    ev("Math.random=()=>.96;window.cam=()=>[cx,cy,z].join();window.initial=cam()")
    check("capacity()===24 && defs.coop[2]===1 && !at(18,20) && !at(17,21)")
    page.touchscreen.tap(*ev("screen(...iso(18.5,20.5))"))
    check("dock.hidden && $('#seeds').hidden && !dialog.open && !ghost")
    ev("state.xp=levels[35];state.coins=10000;clearBed(at(19,20));resetCounters()")
    tap(19,20)
    check("cam()===initial && seedTarget===at(19,20)")
    start=mid('[data-seed=eggplant]')
    swipe(start,[start[0]-220,start[1]])
    check("$('#seedList').scrollLeft>100 && !seedTarget.seed && !seedMode && state.coins===10000")
    act("slide:seedList:-1")
    page.wait_for_function("$('#seedList').scrollLeft<2")
    swipe('[data-seed=wheat]',target(19,20))
    check("cam()===initial && at(19,20).seed==='wheat'")
    ev("""stopTool();
        place11('cottage',17,21);
        at(17,21).busy=1;tick();tap({o:at(17,21)});at(17,21).rank=4;place11('coop',18,20);place11('garden',20,21);place11('barn',18,21);endPlacement()""")
    check("at(18,20).k==='coop' && people()===18 && capacity()===24")
    ev("window.storehouse=state.store;tick()")
    check("!at(18,21) && capacity()===24")
    ev("run('upgrade:'+storehouse.id)")
    check("!storehouse.busy")
    ev("state.bag={187:2,188:2};run('upgrade:'+storehouse.id)")
    check("!at(18,21) && capacity()===24 && storehouse.busy && !state.bag[187] && !state.bag[188]")
    ev("storehouse.busy=1;tick();run('openStore');hide();at(20,21).busy=1;inaugurate(at(20,21));focus(...pos(at(20,21)),1);cy-=H*.08;window.c2=cam()")
    check("capacity()===34")
    tap(20,21)
    check("cam()===c2 && Math.abs($('#seeds').getBoundingClientRect().bottom-H)<1")
    swipe('[data-seed=olive]',target(20,21))
    check("cam()===c2 && at(20,21).seed==='olive'")
    ev("stopTool();at(20,21).end=1;openHand(at(20,21))")
    page.locator('.toolDisc').tap()
    check("cam()===c2 && !at(20,21).seed && state.bag[170]===1")
    ev("openDock(0)")
    start=mid('#buildList [data-kind=cow]')
    swipe(start,[start[0]-205,start[1]])
    check("$('#buildList').scrollLeft>80 && !ghost")
    ev("closeDock();state.bag={99:4,27:2,127:1,114:3};state.xp=levels[4];focus(...crossing,1);resetCounters()")
    page.touchscreen.tap(*ev("screen(...crossing)"))
    ev("run('works:bridge')")
    check("active==='water' && !state.water.bridge && across(46)")
    ev("state.xp=levels[16];window.cash=state.coins;render()")
    act("works:bridge")
    ev("run('works:bridge');run('castLine')")
    check("state.coins===cash-500 && state.bag[99]===1 && !state.water.fishing && !!canBuy('fishpond')")
    load()
    check("left(state.water.bridge)>1400 && across(46)")
    ev("state.water.bridge=1;tryWaterOpening({work:'bridge'});show('water')")
    act("castLine")
    ev("run('castLine');run('catchFish')")
    check("!across(46) && left(state.water.fishing)>710 && state.bag[114]===1 && !state.bag[176]")
    ev("state.water.fishing=1;state.bag[114]+=capacity()-used();render();run('catchFish')")
    check("state.water.fishing && !state.bag[176]")
    ev("state.bag[114]--;run('catchFish');run('catchFish')")
    check("!state.water.fishing && state.bag[176]===1 && used()===capacity()")
    ev("hide();state.coins=20000;state.xp=levels[35];state.objects.push({id:++state.uid,k:'villa',x:20,y:16,rank:3,queue:[]},{id:++state.uid,k:'villa',x:16,y:16,rank:4,queue:[]});state.bag={};resetCounters();Math.random=()=>.9")
    for kind,x,y,n,out in [('hive',20,20,175,24),('quarry',21,20,22,27),('fishpond',21,21,115,176)]:
        ev(f"place11('{kind}',{x},{y});window.site=at({x},{y});site.busy=1;tick();inaugurate(site);focus(...pos(site),1);openHand(site)")
        page.locator('.toolDisc').tap()
        check("!site.end")
        ev(f"state.bag[{n}]=1;openHand(site)")
        page.locator('.toolDisc').tap()
        check(f"left(site.end)>0 && !state.bag[{n}]")
        check("!handId")
        ev("site.end=1;refresh();openHand(site)")
        page.locator('.toolDisc').tap()
        check(f"state.bag[{out}]===1 && !site.end && handInfo(site).kind==='feed'")
        ev("stopTool();tick()")
    ev("state.bag={99:5,136:1,127:2,176:3,173:2};show('water');window.cash=state.coins")
    act('works:port')
    ev("run('works:port');run('sail:0')")
    check("left(state.water.port)>3500 && state.coins===cash-2400 && !state.water.trip")
    ev("state.water.port=1;tryWaterOpening({work:'port'});render()")
    act('sail:0')
    check("!state.bag[176] && !state.bag[173] && left(state.water.trip.end)>2900")
    ev("state.water.trip.end=1;window.pay=state.water.trip.value;save()")
    load()
    ev("window.cash=state.coins;window.pay=state.water.trip.value;show('water')")
    act('unload')
    ev("run('unload')")
    check("!state.water.trip && state.coins===cash+pay")
    ev("hide();switchVillage()")
    check("demo && lvl()===15 && enough({27:2,99:8,127:3,136:1}) && capacity()-used()>=8 && !state.water.bridge")
    ev("openShop(at(21,14))")
    start=mid('#recipeList .recipe:nth-child(4)')
    swipe(start,[start[0]-180,start[1]])
    check("$('#recipeList').scrollLeft>30 && !at(21,14).queue.length")
    # Make the new local dishes in a real trial workshop with just the required ingredients.
    ev("hide();state.bag={174:2,171:2,170:2,94:2,21:1,176:1,0:2}")
    for n in [175,172,173,177]:
        ev(f"window.recipe={n};window.shop=state.objects.find(o=>o.k===goods[recipe][3]);openShop(shop)")
        check("recipesOf(shop).includes(recipe) && !canProduce(shop,recipe)")
        ev("enqueue(shop,recipe)")
        check("shop.queue[0].n===recipe && left(shop.queue[0].end)>0 && !!canProduce(shop,recipe)")
        ev("shop.queue[0].end=1;tick();takeTray(shop,0);hide()")
        check("state.bag[recipe]===1")
    check("state.bag[172] && state.bag[173] && state.bag[177] && !state.bag[175] && !state.bag[94]")
    # A full v10 save keeps all goods and already acquired lots across the river.
    ev("switchVillage();state.version=10;delete state.water;state.land.push(46);state.bag={114:399};save()")
    load()
    check("state.version===12 && state.land.includes(46) && !state.water.bridge && used()+carryCount()===399 && capacity()-used()===4")
    browser.close()
server.shutdown()
print("PASS stable camera, swipe strips, one-tile coops, warehouse, bridge, fishing, manual stations and shipping")
