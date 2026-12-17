"""Village naming with IME, contour alignment, catalog gestures and quota alerts."""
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
    page = browser.new_page(viewport={"width": 740, "height": 340}, device_scale_factor=2,
                            has_touch=True, is_mobile=True)
    page.set_default_timeout(12000)
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    ev = page.evaluate
    cdp = page.context.new_cdp_session(page)

    def check(code):
        assert not errors, errors
        assert ev(code), (code, ev("[active,tab,dock.hidden,ghost?.k,lvl()]"))

    def slide(selector, dx, dy=0, badge=False):
        box = page.locator(selector).bounding_box()
        x = box['x'] + box['width'] * (.86 if badge else .5)
        y = box['y'] + box['height'] * (.10 if badge else .5)
        for t, f in [('Start', 0), ('Move', .6), ('Move', 1), ('End', None)]:
            pts = [] if f is None else [dict(x=x+f*dx, y=y+f*dy, id=1)]
            cdp.send('Input.dispatchTouchEvent', dict(type='touch'+t, touchPoints=pts))
        page.wait_for_timeout(90)

    page.goto(f"http://127.0.0.1:{server.server_port}/"+os.getenv("GAME_PAGE", "index.html"))
    page.wait_for_function("booted && !document.getElementById('splash')")
    ev("hide();delete state.lesson;show('profile')")
    page.locator('#villageName').tap()
    page.keyboard.insert_text('باغ‌های رودبار')
    for w,h in [(740,145), (640,108), (800,170), (800,360)]:
        page.set_viewport_size(dict(width=w, height=h))
        page.wait_for_timeout(140)
        check("""document.activeElement.id==='villageName' && $('#villageName').value==='باغ‌های رودبار'
          && [...document.querySelectorAll('.villageForm>*')].every(n=>{
            const b=n.getBoundingClientRect();
            return b.top>=0 && b.bottom<=innerHeight && b.left>=0 && b.right<=innerWidth &&
                   document.elementFromPoint(b.x+b.width/2,b.y+b.height/2)===n
          })""")
    ev("$('#property').innerHTML=countdown(now()-1000);refresh()")
    check("document.activeElement.id==='villageName' && $('#villageName').value==='باغ‌های رودبار'")
    page.keyboard.press('Enter')
    check("!dialog.open && state.name==='باغ‌های رودبار'")
    ev("show('profile')")
    page.fill('#villageName','گیلان')
    page.set_viewport_size(dict(width=640,height=130))
    page.locator('[data-go=name]').tap()
    check("!dialog.open && state.name==='گیلان'")
    page.set_viewport_size(dict(width=640,height=320))
    ev("state.xp=levels[1];resetCounters();sync()")
    check("newBuilds(0).includes('plot') && discoveries(2)[0].some(a=>a[2]==='plot')")
    page.locator('footer [data-go=build].novel').tap()
    check("active==='catalog'")
    slide('[data-go="category:0"].novel',10,1,True)
    check("!dialog.open && !dock.hidden && tab===0 && !!$('#buildList [data-kind=plot].novel')")
    slide('#buildList [data-kind=plot]',10,1,True)
    check("ghost?.k==='plot' && !confirmBox.hidden && !newBuilds(0).length")
    ev("endPlacement();state.xp=levels[4];resetCounters();show('catalog')")
    check("newBuilds(0).includes('plot') && newBuilds(0).includes('coop') && newBuilds(3).includes('cottage')")
    slide('[data-go="category:0"]',-120)
    check("active==='catalog' && $('.catalog').scrollLeft>5 && dock.hidden")
    page.locator('[data-go="category:1"].novel').tap()
    check("tab===1 && !dock.hidden && !!$('#buildList .novel')")
    ev("run('catalog')")
    page.locator('[data-go="category:0"].novel').tap()
    check("tab===0 && $('#buildList [data-kind=plot]').classList.contains('novel') && !newBuilds(0).length")
    ev("""closeDock();state.xp=levels[12];resetCounters();sync()""")
    check("newBuilds(0).includes('coop') && newBuilds(0).includes('cow')")
    # Verify the selected and moving art have an exterior stroke at both tips,
    # including the lower thickness of the soil. No stripe crosses the middle.
    ev("""window.pl=state.objects.find(o=>o.k==='plot');pl.seed='wheat';pl.end=now()+80000;
       focus(...pos(pl),1.85);openHand(pl);paint()""")
    contour = """(()=>{
        const w=edge.width,c=w/2;
        const alpha=brush=>Array.from(brush.getImageData(c,0,1,w).data).filter((_,i)=>i%4===3);
        const a=alpha(maskBrush),b=alpha(edgeBrush);
        const top=a.findIndex(v=>v>128),bottom=a.findLastIndex(v=>v>128);
        return top<c-10 && bottom>c+10 && b.slice(top-7,top+1).some(v=>v>80)
             && b.slice(bottom,bottom+8).some(v=>v>80) && !b.slice(c-4,c+4).some(v=>v>20)
    })()"""
    check(contour)
    ev("newPlacement('plot',pl);preview();focus(...pos(pl),.73);paint()")
    check(contour)
    check("edgeKey.endsWith('#c6ff9e')")
    ev("""endPlacement();state.xp=levels[10];resetCounters();state.event.score=125;
       state.event.earned=[0,1,3];state.event.claimed=['free0'];record('ship');save()""")
    page.reload()
    page.wait_for_function("booted && !document.getElementById('splash')")
    ev("show('festival')")
    check("state.event.score===125 && state.event.claimed.join()==='free0' && state.event.earned.join()==='0,1,3'")
    check("missions.every(m=>[10,15].includes(m[4])) && missions.filter(m=>['item114','item3','sales','harvest','sow'].includes(m[0])).reduce((s,m)=>s+m[4],0)>=500")
    check("""[...document.querySelectorAll('.missions button')].every(b=>b.textContent==='+'+fa(missions[+b.dataset.go.split(':')[1]][4]))""")
    check("""!$('[data-go="mission:0"]') && $('[data-go="mission:18"]').textContent==='+۱۵'""")
    ev("run('mission:18');run('mission:18')")
    check("state.event.score===140 && state.event.earned.filter(i=>i===18).length===1")
    ev("record('item3',2);state.event.score=495;render()")
    check("""$('[data-go="mission:4"]').textContent==='+۵'""")
    ev("run('mission:4')")
    check("state.event.score===500 && !$('.missions') && eligible(prizes.length-1,'free')")
    browser.close()
server.shutdown()
print("PASS landscape IME, single tap, scroll, unlocks, copy quotas, art contours and mission awards")
