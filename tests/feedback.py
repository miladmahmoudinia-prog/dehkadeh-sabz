"""Regression tests for the rendered village, balances and XP carry-over."""
from legacy import LEGACY
import http.server
import os
import threading
from pathlib import Path
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
os.chdir(root)
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), http.server.SimpleHTTPRequestHandler)
threading.Thread(target=server.serve_forever, daemon=True).start()
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.getenv("CHROMIUM") or None)
    page = browser.new_page(viewport={"width":844, "height":390}, has_touch=True, is_mobile=True)
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.set_default_timeout(6500)
    page.goto(f"http://127.0.0.1:{server.server_port}/"+os.getenv("GAME_PAGE", "index.html"))
    page.wait_for_function("booted && !document.getElementById('splash')")
    page.evaluate("if(active==='daily'){hide();guidePlayer()}")
    ev = page.evaluate
    ev(LEGACY)
    # Compare pixels at the centre of a plot with and without a foreground neighbour.
    assert ev("""() => {
      const orig=state.objects, plot=at(19,22),market=at(19,16);
      focus(...pos(plot),1);
      const capture=()=> {
        paint();
        return ctx.getImageData(W/2-16,H/2-8,32,16).data
      };
      try {
        state.objects=[market,plot]; const ref=capture();
        for(const k of ['tree','oak','pink','poplar','cottage','villa','barn','dairy','home','coop']){
          for(const [x,y] of [[20,22],[19,23],[20,23]]){
            state.objects=[market,plot,{x,y,k,id:500,queue:[],rank:1}];
            const pixels=capture();
            if(!ref.every((v,i)=>pixels[i]===v)||pick(W/2,H/2).o!==plot)return false
          }
        }
        return true
      } finally {state.objects=orig;resetView();paint()}
    }""")
    assert ev("""() => {
      // Preserve coverage for a save containing tomatoes planted before level gating.
      at(19,22).seed=at(19,23).seed='tomato';
      harvest(at(19,22));harvest(at(19,23));
      return state.bag[93]===4 && JSON.parse(localStorage.getItem(key)).xp===8 &&
       shown.stock===7 && shown.xp===0 && flights.length===5 &&
       document.querySelectorAll('.parcel.stock .a93').length===2
    }""")
    page.wait_for_function("flights.length===0")
    assert ev("shown.stock===11 && shown.xp===8 && $('#stock').textContent===fa(11)+' / '+fa(34)")
    ev("state.xp=2;state.coins=280;resetCounters();harvest(at(19,20));harvest(at(20,20));harvest(at(20,23));show('customer:0')")
    page.locator('[data-go="deliver:0"]').tap()
    assert ev("state.xp===18 && state.coins===339 && displayLevel===1 && shown.coins===280")
    page.wait_for_function("displayLevel===2 && !flights.length")
    assert ev("""shown.stock===used() && shown.coins===339 && shown.xp===18 &&
        $('.xp small').textContent===fa(10)+' / '+fa(14) &&
        Math.abs(parseFloat($('#level').style.getPropertyValue('--arc'))-1000/14)<.01""")
    # Inventory sale with the dialog still open, then a save switch mid-animation.
    ev("show('item:93')")
    page.locator('[data-go="sell:93"]').tap()
    assert ev("dialog.open && dialog.contains(feedback) && flights.some(f=>f.k==='coins')")
    page.wait_for_function("!flights.length")
    assert ev("shown.stock===used() && shown.coins===state.coins && shown.xp===state.xp")
    ev("hide();plant(at(19,22),'wheat');switchVillage()")
    assert ev("!flights.length && !feedback.children.length && shown.coins===state.coins && displayLevel===15")
    page.emulate_media(reduced_motion="reduce")
    ev("harvest(at(17,18))")
    assert ev("!flights.length && shown.stock===used() && shown.xp===state.xp")
    ev("state.bag[0]+=capacity()-used();sync();window.prev=state.xp")
    assert ev("!harvest(at(18,18)) && ready(at(18,18)) && state.xp===prev && $('#stock').classList.contains('full')")
    assert not errors,errors
    browser.close()
server.shutdown()
print("PASS foreground occlusion, rapid harvest, level overflow, bonus, inventory sale, full storage, reduced motion")
