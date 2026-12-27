"""Touch, layout, save migration and local rewarded playback for v9."""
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
    page.set_default_navigation_timeout(20000)
    ev=page.evaluate
    def load():
        page.goto(url)
        page.wait_for_function('booted && !document.getElementById("splash")')
        page.evaluate("if(active==='daily'){hide();guidePlayer()}")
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
        assert ev(code),code
        assert not errors,errors
    load()
    check("count('plot')===1 && count('coop')===1 && at(17,20).solo && !count('garden')")
    check("!known('garden') && !!canBuy('garden') && !choicesFor({k:'garden'}).length")
    check("goods[3][4]===3 && goods[82][4]===5 && goods[117][4]===11")
    check("[false,true].every(tree=>Object.values(goods).filter(g=>g[4] && !animalPen(g[3]) && isTree(g[3])===tree).every(g=>Object.values(goods).every(h=>!h[4]||animalPen(h[3])||isTree(h[3])!==tree||g[1]>=h[1]||g[4]<=h[4])))")
    check("packs[0].price===1900 && goldPass.price===11900 && Math.max(...packs.map(p=>p.price))===99900")
    act('skipLesson')
    for w,h in [(1000,543),(1280,576),(844,390),(568,320),(640,320)]:
        page.set_viewport_size(dict(width=w,height=h))
        ev("show('catalog')")
        page.wait_for_timeout(280)
        check("""[...document.querySelectorAll('.catalog button')].every(b=>{
           const r=b.getBoundingClientRect();
           return [...b.children].every(c=>{
             const a=c.getBoundingClientRect();
             return a.left>=r.left && a.right<=r.right && a.top>=r.top && a.bottom<=r.bottom
           })
        }) && $('#content').scrollWidth===$('#content').clientWidth""")
        if w>=844:
            check("$('.catalog').scrollWidth===$('.catalog').clientWidth")
        else:
            check("$('.catalog').scrollWidth>$('.catalog').clientWidth")
            act('scrollPlans:1')
            page.wait_for_function("$('.catalog').scrollLeft>0")
            page.wait_for_timeout(390)
            act('scrollPlans:-1')
            page.wait_for_function("$('.catalog').scrollLeft<2")
    swipe([455,165],[261,165],[125,165])
    page.wait_for_function("$('.catalog').scrollLeft>20")
    check("active==='catalog' && dock.hidden")
    ev("hide();state.objects.push({id:++state.uid,k:'cottage',x:16,y:17,rank:4,queue:[]});state.coins=900;state.xp=levels[6];award(levels[7]-state.xp);state.promotions=[];resetCounters();openDock(0)")
    check("!!$('#shelf [data-kind=garden]') && newGood(26) && !newGood(4)")
    page.locator('#shelf [data-kind=garden]').tap()
    check("ghost.k==='garden'")
    ev("ghost.x=20;ghost.y=21;preview();window.cash=state.coins")
    act('place')
    check("garden(at(20,21)) && cash-state.coins===460 && left(at(20,21).busy)>350 && !plant(at(20,21),'grove')")
    ev("at(20,21).busy=1;tap({o:at(20,21)});tap({o:at(20,21)})")
    check("$('.seedRow .newGood').dataset.seed==='grove' && !document.querySelector('[data-seed=apple]')")
    check("!plant(seedTarget,'apple') && !plant(seedTarget,'wheat') && !plant(at(19,20),'grove')")
    swipe('[data-seed=grove]',target(20,21))
    check("at(20,21).seed==='grove' && cash-state.coins===465 && !newGood(26) && $('#seeds').hidden")
    ev("stopTool();at(20,21).end=now()-1;refresh()")
    tap(20,21)
    check("handInfo(find(handId)).kind==='wood'")
    swipe('.toolDisc',target(20,21))
    check("state.bag[26]===1 && !at(20,21).seed && garden(at(20,21))")
    ev("state.xp=levels[17];resetCounters();stopTool()")
    tap(20,21)
    check("choicesFor(seedTarget).join()==='grove,orange'")
    swipe('[data-seed=orange]',target(20,21))
    ev("stopTool();at(20,21).end=now()-1;refresh()")
    tap(20,21)
    swipe('.toolDisc',target(20,21))
    check("state.bag[4]===1 && garden(at(20,21)) && !at(20,21).seed && !at(20,21).end")
    ev("window.beforeFruit=state.coins;plant(at(20,21),'orange')")
    check("state.coins===beforeFruit-7 && left(at(20,21).end)>2395")
    ev("stopTool();openHand(at(20,21))")
    tree=str(ev("at(20,21).id"))
    act('uproot:'+tree)
    act('clearTree:'+tree)
    check("garden(seedTarget) && !seedTarget.seed && !seedTarget.end")
    ev("""stopTool();const tree=at(20,21);tree.k='orange';tree.rank=2;tree.end=now()+444000;
        delete state.progression;delete state.version;delete state.newGoods;state.xp=500;save()""")
    load()
    check("garden(at(20,21)) && at(20,21).seed==='orange' && at(20,21).rank===2 && left(at(20,21).end)>410 && newGood(4)")
    act('store:video')
    act('watch:coins')
    check("active==='spot' && $('.localSpot button').disabled")
    check("$('#content').scrollHeight<=$('#content').clientHeight+1")
    ev("window.cash=state.coins;run('collectAd')")
    act('close')
    check("!spot && active==='store:video' && remainingAds()===5 && state.coins===cash")
    act('watch:coins')
    page.wait_for_function("!$('.localSpot button').disabled",timeout=12500)
    act('collectAd')
    ev("run('collectAd')")
    check("state.coins===cash+25 && remainingAds()===4 && JSON.parse(localStorage.getItem(key)).ads.used===1")
    ev("hide();state.bag[114]=0;openHand(at(17,20))")
    page.locator('#hand .watch').tap()
    ev("spot.elapsed=spotLength;playSpot();run('collectAd')")
    check("state.bag[114]===1 && handId===at(17,20).id")
    ev("at(17,20).end=now()+299000;openHand(at(17,20));window.before=state.gems")
    page.locator('#hand .watch').tap()
    ev("spot.elapsed=spotLength;playSpot();run('collectAd')")
    check("ready(at(17,20)) && state.gems===before && remainingAds()===2")
    ev("""stopTool();switchVillage();window.factory=at(19,14);openShop(factory);enqueue(factory,97);
        enqueue(factory,118);window.deadline=factory.queue[0].end""")
    page.locator('#panel .statusLine .watch').tap()
    ev("spot.elapsed=spotLength;playSpot();run('collectAd')")
    check("deadline-factory.queue[0].end===300000 && !factory.queue[1].end && remainingAds()===4")
    page.locator('#panel .statusLine .watch').tap()
    ev("factory.queue[0].end=now()-1;tick();spot.elapsed=spotLength;playSpot();run('collectAd')")
    check("factory.queue[0].n===118 && left(factory.queue[0].end)>950 && remainingAds()===4")
    ev("switchVillage();state.ads.used=5;show('store:video');run('watch:gems')")
    check("!spot && active==='store:video' && $('.videoHub button').disabled")
    ev("state.ads.until=now()-1;refresh()")
    check("remainingAds()===5 && !$('.videoHub button').disabled")
    # Visitors can walk on open land even with no paths.
    ev("""hide();state.objects=state.objects.filter(o=>o.k!=='path');paint();
        state.visits[0]={order:25,face:0,arrive:now()-1};state.bag[114]=6;show('customer:0')""")
    act('deliver:0')
    check("journey(0).length>0 && state.sales===1 && state.bag[114]===2")
    browser.close()
server.shutdown()
print("PASS catalog layout, orchard tools, prices, legacy tree, badges, ad playback, cancellation, timer identity and limits")
