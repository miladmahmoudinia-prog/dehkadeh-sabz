"""Integration with isolated local Supabase Auth and PostgREST. Never contacts hosted services."""
import http.server, os, threading, secrets
from pathlib import Path
from urllib.request import Request, urlopen
from urllib.error import HTTPError
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
os.chdir(root)
(root / 'build').mkdir(exist_ok=True)
class Local(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *_): pass
    def do_GET(self):
        if self.path == '/cloud-config.js':
            self.send_response(200)
            self.send_header('Content-Type','text/javascript')
            self.end_headers()
            self.wfile.write(b"window.GJ_PUBLIC={url:location.origin,key:'local-test'}")
        elif self.path.startswith('/auth/v1/'): self.gateway()
        else: super().do_GET()
    def gateway(self):
        path,port = ('/auth/v1',55391) if self.path.startswith('/auth/v1/') else ('/rest/v1',55392)
        body=self.rfile.read(int(self.headers['content-length'])) if 'content-length' in self.headers else None
        headers={k:v for k,v in self.headers.items() if k.lower() in ['content-type','authorization','x-supabase-api-version']}
        request=Request(f'http://127.0.0.1:{port}'+self.path[len(path):],data=body,headers=headers,method=self.command)
        try: r=urlopen(request, timeout=6)
        except HTTPError as e: r=e
        self.send_response(r.status)
        self.send_header('Content-Type','application/json')
        self.end_headers()
        self.wfile.write(r.read())
    do_POST=gateway

server=http.server.ThreadingHTTPServer(('127.0.0.1',0),Local)
threading.Thread(target=server.serve_forever,daemon=True).start()
url=f'http://127.0.0.1:{server.server_port}/index.html'
tag=secrets.token_hex(3)
name='گیله‌جا'+tag
password=secrets.token_hex(14)
errors=[]
def ready(p):
    p.wait_for_function("(typeof booted!=='undefined' && booted && !document.querySelector('#splash'))")
    p.evaluate("if(active==='daily'){hide();guidePlayer()}")
def tap(p,go):
    p.locator('[data-go="cloud:'+go+'"]').tap()
def popup(p):
    p.locator('#account').tap()
def login(p,n,action='up'):
    popup(p)
    p.fill('#onlineMail',f'player-{tag}-{n}@example.com')
    p.fill('#onlinePass',password)
    tap(p,action)
    p.wait_for_function("!document.querySelector('#onlineMail') || document.querySelector('.netNote').textContent!=='در حال اتصال…'")
    assert not p.locator('#onlineMail').count(),p.inner_text('#content')
def create(p,title):
    p.fill('#onlineName',title)
    with p.expect_navigation(): tap(p,'create')
    ready(p)
    assert p.evaluate('cloud.online && state.name')==title
def page(browser):
    p=browser.new_page(viewport={'width':740,'height':350},has_touch=True,is_mobile=True)
    p.set_default_timeout(10000)
    p.on('pageerror',lambda e: errors.append(str(e)))
    p.goto(url)
    ready(p)
    return p
with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=os.getenv('CHROMIUM') or None)
    a=page(browser)
    a.set_viewport_size({'width':640,'height':320})
    a.evaluate('delete state.lesson; state.xp=21;state.objects[0].x=17.625;sync()')
    login(a,1)
    create(a,name)
    a.wait_for_function("document.querySelector('#account').textContent.includes('رتبه')")
    popup(a)
    a.screenshot(path='build/account13.jpg')
    tap(a,'scores')
    a.wait_for_selector('.mine')
    a.screenshot(path='build/rank13.jpg')
    assert name in a.inner_text('.mine')
    a.locator('#close').tap()
    b=page(browser)
    login(b,2)
    b.fill('#onlineName','گيله جا'+tag)
    tap(b,'create')
    b.wait_for_function("document.querySelector('.netNote')?.textContent.includes('قبلاً')")
    create(b,'باران'+tag)
    popup(b)
    tap(b,'edit')
    b.fill('#onlineName',name)
    tap(b,'rename')
    b.wait_for_function("document.querySelector('.netNote')?.textContent.includes('قبلاً')")
    assert b.evaluate("state.name")=='باران'+tag
    b.fill('#onlineName','بهار'+tag)
    tap(b,'rename')
    b.wait_for_selector('[data-go="cloud:scores"]')
    assert b.evaluate("state.name")=='بهار'+tag
    tap(b,'scores')
    b.wait_for_selector('.mine')
    assert name in b.inner_text('table')
    assert b.locator('.mine td').first.inner_text()!='۱'
    c=page(browser)
    login(c,1,'in')
    assert name in c.inner_text('#content')
    with c.expect_navigation():tap(c,'restore')
    ready(c)
    assert c.evaluate('state.xp')==21
    assert c.evaluate('state.objects[0].x')==17.625
    a.evaluate('state.coins+=17;sync()')
    popup(a)
    tap(a,'save')
    a.wait_for_function("document.querySelector('.netNote')?.textContent.includes('ذخیره شد')")
    c.evaluate('state.coins+=9;sync()')
    popup(c)
    tap(c,'save')
    c.wait_for_function("document.querySelector('.netNote')?.textContent.includes('مقایسه')")
    tap(c,'compare')
    c.wait_for_selector('[data-go="cloud:restore"]')
    tap(c,'restore')
    with c.expect_navigation():tap(c,'confirmRestore')
    ready(c)
    assert c.evaluate('state.coins')==182
    c.evaluate("switchVillage();state.coins=777;sync();switchVillage()")
    assert c.evaluate('state.coins')==182
    popup(c)
    with c.expect_navigation():tap(c,'logout')
    ready(c)
    assert c.evaluate('!cloud.online && state.coins===165')
    a.locator('#close').tap()
    a.context.set_offline(True)
    a.evaluate('state.coins++;sync()')
    a.context.set_offline(False)
    a.wait_for_function("document.querySelector('#account').textContent.includes('رتبه')",timeout=20000)
    assert not errors,errors
    browser.close()
server.shutdown()
print('PASS signup, unique names, ranking, restore, conflict, demo, guest, autosync')
