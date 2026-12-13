'use strict';
const $=s=>document.querySelector(s), fa=n=>n.toLocaleString('fa-IR'), clamp=(v,l,h)=>Math.max(l,Math.min(v,h));
const img=[...$('#assets').children],canvas=$('#world'),ctx=canvas.getContext('2d',{alpha:false}),dialog=$('#panel');
let key='gilehja-bazaar-4';const now=()=>Date.now(),left=t=>Math.max(0,Math.ceil(((t||0)-now())/1000));
function time(s){
 if(s>=3600)return fa(Math.floor(s/3600))+' ساعت'+(s%3600>=60?' و '+fa(Math.floor(s%3600/60))+' دقیقه':'');
 if(s>=60)return fa(Math.floor(s/60))+' دقیقه'+(s%60?' و '+fa(s%60)+' ثانیه':'');
 return fa(s)+' ثانیه'
}
function clock(s){return [Math.floor(s/3600),Math.floor(s%3600/60),s%60].slice(s>=3600?0:1).map(n=>fa(n).padStart(2,'۰')).join(':')}
const icon=(n,cls='')=>'<i aria-hidden="true" class="art a'+n+' '+cls+'"></i>', coin=n=>fa(n)+icon(8);
const sprite=n=>n>=110?[8,n-110,4,4]:n>=90?[7,n-90,3,4]:n>=70?[6,n-70,4,4]:n<16?[0,n,4,4]:n<32?[1,n-16,4,4]:n<49?[2,n-40,3,3]:n<60?[3,n-50,3,3]:[4,n-60,2,3];
const skin=document.createElement('style');document.head.append(skin);
img.forEach((a,i)=>document.documentElement.style.setProperty('--sheet'+i,'url("'+a.src+'")'));
for(const n of [...Array(126).keys()]){
 if(n>101&&n<110||n>65&&n<70||n>85&&n<90||n>=32&&n<40||n===49||n===59)continue;
 let [i,p,c,r]=sprite(n);
 skin.textContent+='i.a'+n+'{background-image:var(--sheet'+i+');background-size:'+c*100+'% '+r*100+'%;background-position:'+p%(c)/(c-1)*100+'% '+Math.floor(p/c)/(r-1)*100+'%}';
}
// Name, sale price, required level, source, minutes, ingredients.
const livestock={
 coop:{feed:114,tool:111,label:'سبد تخم‌مرغ',action:'تخم‌مرغ‌ها رو جمع کن'},
 cow:{feed:115,tool:112,label:'کوزهٔ شیر',action:'شیر گاوها رو بدوش'},
 goat:{feed:116,tool:113,label:'قیچی پشم‌چینی',action:'پشم بزها رو بچین'}
};
const goods={
 114:['گندم',7,1,'wheat',4],115:['ذرت',13,2,'corn',9],116:['سیب‌زمینی',15,4,'potato',14],
 117:['پشم بز',28,4,'goat',45],118:['دوغ محلی',79,5,'dairy',12,{97:1}],125:['کرهٔ محلی',108,6,'dairy',35,{82:4}],
 119:['نخ پشمی',92,6,'loom',22,{117:2}],121:['چادرشب',275,7,'loom',48,{119:2}],
 93:['گوجه‌فرنگی',12,1,'tomato',5],94:['سیر تازه',18,3,'garlic',12],95:['پاچ‌باقلا',21,4,'bean',18],
 96:['باقلاقاتق',115,4,'kitchen',25,{95:2,94:1,3:1}],97:['ماست محلی',54,5,'dairy',20,{82:2}],98:['سبد صیفی',86,4,'kitchen',10,{93:2,1:1,94:1}],
 82:['شیر تازه',19,2,'cow',30],83:['پنیر محلی',85,5,'dairy',30,{82:3}],
 26:['چوب',13,1,'grove',15],27:['سنگ',14,1,'quarry',15],99:['تختهٔ چوب',55,3,'saw',20,{26:2}],100:['سبد حصیری',98,6,'saw',32,{99:1,0:1}],
 0:['برنج هاشمی',10,1,'rice',3],1:['بادمجان',16,2,'eggplant',8],2:['برگ چای',14,3,'tea',15],3:['تخم‌مرغ',12,1,'coop',20],4:['نارنج',18,2,'orange',20],
 5:['چای لاهیجان',85,7,'cafe',8,{17:1}],6:['میرزاقاسمی',78,3,'kitchen',18,{1:2,3:1}],7:['کته',37,2,'kitchen',7,{0:2}],
 16:['آرد برنج',41,4,'mill',12,{0:2}],17:['چای خشک',66,5,'dryer',25,{2:3}],18:['عصرانهٔ گیلانی',295,9,'cafe',35,{5:1,19:1}],
 19:['کلوچهٔ فومن',151,8,'oven',40,{16:1,3:1,24:1}],20:['مربای نارنج',149,8,'kitchen',45,{4:2,24:1}],
 21:['آب نارنج',67,4,'kitchen',15,{4:2}],22:['نان برنجی',80,5,'oven',18,{16:1,3:1}],23:['تخم‌مرغ ترش',79,6,'kitchen',16,{3:2,4:1}],
 24:['عسل کوهستان',48,6,'hive',60],25:['ترشی بادمجان',185,10,'kitchen',75,{1:2,21:1}]
};
// Name, image, footprint, level, coins, build minutes, category, natural output.
const defs={
 wheat:['گندم',122,1,1,28,0,0,114],corn:['ذرت',123,1,2,28,0,0,115],potato:['سیب‌زمینی',124,1,4,28,0,0,116],
 loom:['کارگاه چادرشب',120,2,6,435,35,1],
 tomato:['گوجه‌فرنگی',90,1,1,28,0,0,93],garlic:['سیر',91,1,3,28,0,0,94],bean:['پاچ‌باقلا',92,1,4,28,0,0,95],
 cow:['گاو بومی',79,1,2,125,8,1,82],goat:['بز تالشی',81,1,4,210,14,1,117],
 cottage:['کلبهٔ روستایی',74,1,1,55,4,3],villa:['خانهٔ ایوان‌دار',75,2,3,240,20,3],
 barn:['انبار برنج',76,1,1,85,5,3],saw:['نجاری',77,2,3,190,20,1],dairy:['لبنیاتی',78,2,5,420,40,1],oven:['نانوایی',80,2,5,380,35,1],
 grove:['بیشهٔ چوب',51,1,2,110,5,1,26],quarry:['معدن سنگ',53,1,3,140,10,1,27],
 home:['خانهٔ گیلکی',40,2,1,0,0,-1],market:['غرفهٔ بازار',41,2,1,0,0,-1],
 rice:['شالیزار',63,1,1,28,0,0,0],eggplant:['جالیز بادمجان',65,1,2,28,0,0,1],
 orange:['درخت نارنج',44,1,2,90,6,0,4],tea:['باغ چای',43,1,3,135,12,0,2],
 coop:['مرغدانی',42,2,1,110,5,1,3],kitchen:['آشپزخانه',45,2,2,165,10,1],mill:['آسیاب آبی',46,2,4,360,35,1],
 dryer:['کارگاه چای',47,2,5,480,55,1],hive:['کندو',31,1,6,590,70,1,24],cafe:['چایخانه',48,2,7,860,100,1],
 path:['سنگ‌فرش',53,1,1,3,0,2],flower:['ادریسی',54,1,1,12,0,2],tree:['توسکا',50,1,1,18,0,2],pink:['شکوفه',55,1,2,28,0,2],
 well:['چاه آب',56,1,3,60,2,2],pond:['برکهٔ نیلوفر',57,1,4,95,5,2],poplar:['تبریزی',51,1,2,22,0,2],oak:['بلوط',52,1,5,65,2,2]
};
const seeds=['rice','wheat','tomato','corn','eggplant','garlic','potato','bean'];
const crop=k=>seeds.includes(k),produces=k=>defs[k][7]!=null,workshop=k=>['kitchen','mill','dryer','cafe','saw','dairy','oven','loom'].includes(k);
const levels=[0,24,85,200,395,690,1090,1640,2390,3390];
const lvl=()=>levels.filter(n=>state.xp>=n).length;
const amount=(o)=>o.rank+1,delay=(o,n)=>Math.round(goods[n][4]*60*(1-(o.rank-1)*.12));
const jobs=[
 ['بازار رشت',{0:4}],['صبحانهٔ ماسوله',{3:2}],['برنج‌فروشی آستانه',{0:6}],['خواربارفروشی فومن',{0:3,3:1}],
 ['بازار لنگرود',{1:2}],['آشپزخانهٔ انزلی',{7:2}],['میوه‌فروشی رودسر',{4:2}],['کلبهٔ چای',{2:2}],
 ['رستوران رشت',{6:1,7:1}],['آسیاب لاهیجان',{16:2}],['سفرهٔ رودبار',{21:1,1:2}],['صبحانهٔ لاهیجان',{22:1,17:1}],
 ['مسافرخانهٔ دیلمان',{23:1,24:1}],['قهوه‌خانهٔ بازار',{5:2}],['سوغات فومن',{19:1,20:1}],['مهمان‌خانهٔ ساحلی',{18:1}],['سفرهٔ تالشی',{25:1,22:1}],
 ['بازار روز رشت',{93:2}],['لبنیات آستارا',{82:2}],['نجار ماسال',{99:2}],['سیر صومعه‌سرا',{94:2}],
 ['مهمانی لاهیجان',{96:1,7:1}],['صبحانهٔ ییلاق',{83:1,22:1}],['سبد هفتگی',{98:1,97:1}],['صنایع دستی انزلی',{100:1}],['مرغدار محله',{114:4}],['چوپان دیلمان',{117:2}],['ناهار بازار',{118:1,7:1}],['صبحانهٔ گیلان',{125:1,22:1}],['چادرشب قاسم‌آباد',{121:1}]
];
const orderLevel=req=>Math.max(...Object.keys(req).map(n=>goods[n][2]));
const price=req=>Object.entries(req).reduce((a,[n,q])=>a+goods[n][1]*q,0);
const enough=req=>Object.entries(req).every(([n,q])=>(state.bag[n]||0)>=q);
const take=req=>Object.entries(req).forEach(([n,q])=>state.bag[n]-=q);
const worldSize=40,zone=(x,y)=>x<0||y<0||x>=40||y>=40?-1:Math.floor(x/8)+5*Math.floor(y/8);
function fresh(){
 let s={coins:280,xp:0,land:[12],clearing:{},objects:[],uid:0,bag:{114:5},orders:[0,1,2],sales:0,harvest:0,builds:0,sound:true,shipment:null};
 function add(k,x,y,wait=0){
  s.objects.push({id:++s.uid,k,x,y,rank:1,queue:[],end:produces(k)&&wait>=0?now()+wait*1000:0})
 }
 add('home',16,18);add('market',19,16);add('coop',16,21,-1);
 add('rice',19,20);add('rice',20,20);add('rice',19,21);add('rice',20,21,110);add('rice',21,20,155);add('rice',21,21,-1);
 add('tree',17,17);add('flower',18,17);add('flower',16,20);add('flower',21,18);add('tree',22,17);
 add('tree',17,23);add('flower',18,23);add('flower',22,16);add('flower',20,22);add('tree',16,16);
 add('cottage',19,18);add('cottage',20,18);add('barn',21,17);
 add('tomato',19,22);add('tomato',19,23);add('wheat',20,23);
 for(let x=18;x<=22;x++)add('path',x,19);
 for(let y=18;y<=22;y++)if(y!==19)add('path',18,y);
 return s
}
let state=fresh(),saved=true;
try{const data=JSON.parse(localStorage.getItem(key)||localStorage.getItem('gilehja-town-3'));if(data?.land&&data.objects)state=data}catch{saved=false}
const cycle=14*86400000;
function initFestival(){
 if(!state.event||state.event.until<=now()){
  state.event={until:now()+cycle,score:0,log:{},earned:[],claimed:[],gold:false};
  return true
 }return false
}
state.gems??=8;state.cleared??=[];initFestival();
const complete=k=>state.objects.filter(o=>o.k===k&&!o.busy).length;
const people=()=>6+complete('cottage')*4+complete('villa')*12;
const capacity=()=>40+complete('barn')*30+2*people();
const used=()=>Object.values(state.bag).reduce((a,b)=>a+b,0);
function save(){try{localStorage.setItem(key,JSON.stringify(state))}catch{saved=false}}
let messageTimer,audio;
function toast(text){
 const m=$('#message');m.textContent=text;m.className='on';
 clearTimeout(messageTimer);messageTimer=setTimeout(()=>m.className='',3000)
}
function tone(type=0){
 if(!state.sound)return;
 try{
  audio ||= new (window.AudioContext||window.webkitAudioContext)();
  if(audio.state==='suspended')audio.resume();
  const notes=[[520],[523,659,784],[587,740,880,1175],[390,494]][type];
  notes.forEach((f,i)=>{
   const t=audio.currentTime+i*.077,o=audio.createOscillator(),g=audio.createGain();
   o.type='sine';o.frequency.value=f;
   g.gain.setValueAtTime(.0001,t);g.gain.linearRampToValueAtTime(.065,t+.012);g.gain.exponentialRampToValueAtTime(.0001,t+.32);
   o.connect(g);g.connect(audio.destination);o.start(t);o.stop(t+.34)
  });
 }catch{}
}
function award(xp){
 let before=lvl();state.xp+=xp;
 if(lvl()>before){let bonus=50*lvl();state.coins+=bonus;toast('سطح '+fa(lvl())+' باز شد! '+fa(bonus)+' سکه جایزه گرفتی.');tone(2)}
}
function tick(){
 let changed=initFestival();if(visitTick())changed=true;
 for(const [z,t] of Object.entries(state.clearing))if(!left(t)){state.land.push(+z);delete state.clearing[z];award(25);changed=true}
 for(const o of state.objects)if(o.busy&&!left(o.busy)){
  if(o.up){record('upgrade');o.rank++;if(produces(o.k)&&!crop(o.k)&&!livestock[o.k])o.end=o.busy+delay(o,defs[o.k][7])*1000}
  else if(produces(o.k)&&!livestock[o.k])o.end=o.busy+delay(o,defs[o.k][7])*1000;
  award(o.up?20:defs[o.k][6]===2?0:8);o.busy=0;o.up=false;changed=true
 }
 for(const o of state.objects)if(workshop(o.k)&&settle(o))changed=true;
 if(changed)save()
}
const adjacent=z=>state.land.some(v=>Math.abs(v%5-z%5)+Math.abs(Math.floor(z/5)-Math.floor(v/5))===1);
const regionCost=()=>{let n=state.land.length+Object.keys(state.clearing).length;return {lv:Math.min(10,2+Math.floor((n-1)/2)),cost:Math.round(160*n**1.25),minutes:Math.min(720,15*n*n)}};
const owned=(x,y)=>state.land.includes(zone(x,y));
const blocked=(x,y)=>x===24;
const find=id=>state.objects.find(o=>o.id===id);
const at=(x,y,skip)=>state.objects.find(o=>o!==skip&&x>=o.x&&x<o.x+defs[o.k][2]&&y>=o.y&&y<o.y+defs[o.k][2]);
function reseed(k,x,y,skip){
 if(skip||!crop(k))return null;
 const a=at(x,y);
 return a&&crop(a.k)&&!a.end&&!a.busy&&defs[k][3]<=lvl()?a:null
}
function reason(k,x,y,skip){
 if(reseed(k,x,y,skip))return '';
 if(!skip&&canBuy(k))return canBuy(k);
 let side=defs[k][2];
 for(let a=x;a<x+side;a++)for(let b=y;b<y+side;b++){
  if(!owned(a,b))return 'بیرون زمین توست';
  if(blocked(a,b))return 'مسیر رودخانه است';
  if(at(a,b,skip))return 'این جا پُره'
 }
 return ''
}
function limit(k){
 if(defs[k][6]===2)return 160;
 if(crop(k))return 9+lvl()*3;
 if(k==='cottage')return 3+lvl()*2;
 if(k==='barn'||k==='villa')return 1+Math.floor(lvl()/2);
 if(k==='home'||k==='market')return 1;
 return workshop(k)?Math.min(3,1+Math.floor((lvl()-defs[k][3])/3)):2+lvl()
}
const count=k=>state.objects.filter(o=>crop(k)?crop(o.k):o.k===k).length;
const ready=o=>!o.busy&&!!((o.end&&!left(o.end))||o.tray?.length);

// Orthographic camera and diamond grid. Coordinates denote a cell's rear vertex.
const iso=(x,y)=>[(x-y)*64,(x+y-40)*34],uniso=(x,y)=>[20+y/68+x/128,20+y/68-x/128];
let W,H,dpr,z=1,cx=0,cy=-35,first=true,readyArt=false,grass,drag=null,ghost=null,hits=[],badges=[],drawQueued=false;
const screen=(x,y)=>[(x-cx)*z+W/2,(y-cy)*z+H/2];
const fromScreen=(x,y)=>[(x-W/2)/z+cx,(y-H/2)/z+cy];
const pos=(o,sz=defs[o.k][2])=>iso(o.x+sz/2,o.y+sz/2);
const defaultZoom=()=>clamp(Math.min(W/1390,H/800),.44,1.35);
function resize(){
 W=innerWidth;H=innerHeight;dpr=Math.min(devicePixelRatio,2);
 canvas.width=Math.round(W*dpr);canvas.height=Math.round(H*dpr);
 if(first){first=portrait();z=defaultZoom()}
 requestDraw()
}
function constrain(){let [a,b]=uniso(cx,cy);[cx,cy]=iso(clamp(a,0,40),clamp(b,0,40))}
function zoom(newZ,x=W/2,y=H/2){
 const [a,b]=fromScreen(x,y);z=clamp(newZ,.19,2.1);cx=a-(x-W/2)/z;cy=b-(y-H/2)/z;constrain();requestDraw()
}
function focus(x=0,y=-35,scale=defaultZoom()){cx=x;cy=y;z=scale;constrain();requestDraw()}
function requestDraw(){if(!drawQueued){drawQueued=true;requestAnimationFrame(()=>{drawQueued=false;if(readyArt)paint()})}}
let seed=5236;
function random(){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296}
const wild=[];
for(let i=-16;i<56;i++)for(let j=-16;j<56;j++){
 const id=zone(i,j);if(i===24||id===12||random()>(id===-1?.86:.72))continue;
 const m=random(),n=m<.28?50:m<.52?52:m<.69?51:m<.81?53:m<.95?54:55;
 let w=(n===53||n===54?40:97)*(random()*.78+.75);
 if(i===23||i===25)w*=.64;
 let [x,y]=iso(i+random(),j+random());
 wild.push({n,x,y,id,w,depth:y+10,index:wild.length})
}
const waterX=t=>9*Math.sin(t*1.1)+5*Math.cos(t*2.35);
const banks=[];
for(let j=-20;j<60;j+=.19)for(const d of [-1,1]){
 const [x,y]=iso(24.5+d*(.425+random()*.19),j);
 banks.push([53,x+waterX(j),y,11+random()*32])
}
function river(){
 ctx.lineJoin='round';ctx.beginPath();
 for(let j=-60;j<100;j+=.25){const [x,y]=iso(24.5,j);ctx.lineTo(x+waterX(j),y)}
 for(const [w,c] of [[79,'#69702e'],[70,'#917441'],[63,'#99d6bd'],[51,'#58c2c2'],[37,'#349ca2']]){
  ctx.lineWidth=w;ctx.strokeStyle=c;ctx.stroke()
 }
 for(let j=-15;j<56;j+=.016){
  const k=Math.sin(j*2443)*.365,[x,y]=iso(24.5+k,j);
  if(!visible(x,y,30))continue;
  ctx.fillStyle=['#13848955','#d2ffff70','#14687855','#31c6bf99'][Math.floor(j*1331)&3];
  ctx.beginPath();ctx.ellipse(x+waterX(j),y,6+Math.sin(j*222)*5,1.3+Math.sin(j*218)*.85,-.37,0,Math.PI*2);ctx.fill()
 }
 for(const [,x,y,w] of banks)if(visible(x,y,60)){
  shadow(x,y,w*.55,w*.32);blit(53,x-w/2,y-w*.5,w,w*.75);
  if(w>41)blit(54,x-w*.58,y-w*.71,w*.71)
 }
 for(let j=4;j<40;j+=8){let [x,y]=iso(24.5,j+.5);ctx.save();ctx.translate(x,y);ctx.scale(-1,1);blit(58,-78,-66,156,117);ctx.restore()}
}
function blit(n,x,y,w,h=w){
 let [i,p,c,r]=sprite(n),a=img[i],sw=a.width/c,sh=a.height/r;
 let sx=(p%c)*sw,sy=Math.floor(p/c)*sh;
 if(i===3){[sy,sh]=[[0,418],[420,367],[788,466]][Math.floor(p/3)];if(p===7)sy+=16}
 if(i===6){[sy,sh]=[[0,324],[324,294],[625,309],[944,310]][Math.floor(p/4)]}
 if(i===7){[sy,sh]=[[0,337],[339,273],[616,304],[923,331]][Math.floor(p/3)]}
 if(i===2&&p>=6){sy=832;sh=422}
 ctx.drawImage(a,sx+2,sy+2,sw-4,sh-4,x,y,w,h)
}
function diamond(x,y,s,fill,line,width=2){
 const [a,b]=iso(x,y);ctx.beginPath();ctx.moveTo(a,b);ctx.lineTo(a+64*s,b+34*s);ctx.lineTo(a,b+68*s);ctx.lineTo(a-64*s,b+34*s);ctx.closePath();
 if(fill){ctx.fillStyle=fill;ctx.fill()}if(line){ctx.lineWidth=width;ctx.strokeStyle=line;ctx.stroke()}
}
const visible=(x,y,w)=>Math.abs(x-cx)<W/z/2+w&&Math.abs(y-cy)<H/z/2+w;
function shadow(x,y,w,h){
 ctx.save();ctx.translate(x,y);ctx.scale(w,h);
 const g=ctx.createRadialGradient(0,0,0,0,0,1);g.addColorStop(0,'#2c260f9e');g.addColorStop(.68,'#26360951');g.addColorStop(1,'#15320000');ctx.fillStyle=g;ctx.fillRect(-1,-1,2,2);ctx.restore()
}
function artFor(o){
 if(o.k==='rice')return !o.end?60:ready(o)?63:left(o.end)>delay(o,0)/2?61:62;
 if(crop(o.k))return ready(o)?defs[o.k][1]:64;
 return defs[o.k][1]
}
const paving=document.createElement('canvas');paving.width=paving.height=160;
{
 const g=paving.getContext('2d');g.fillStyle='#987846';g.fillRect(0,0,160,160);
 for(let i=0;i<5;i++){
  const h=32;
  for(let j=-1;j<4;j++){
   let x=j*53.33+i%2*26,y=i*h;
   g.beginPath();g.roundRect(x+1,y+1,52,30,7);g.fillStyle=['#deb57d','#e3c18d','#d5aa78','#edcb8c','#dbb080'][Math.floor(random()*5)];
   g.fill();g.strokeStyle='#ffeca980';g.stroke()
  }
 }
 for(let n=0;n<17000;n++){
  g.fillStyle=random()>.5?'#77461a26':'#ffeba533';g.fillRect(random()*160,random()*160,2,2)
 }
}
function object(o,preview=false){
 let {k}=o,[x,y]=pos(o),size=defs[k][2],n=artFor(o);
 let w=({tomato:132,bean:132,garlic:132,path:118,rice:132,eggplant:132,home:266,market:198,coop:215,orange:137,well:96,flower:64,tea:125,pond:124,hive:101,tree:134,pink:131,oak:143})[k]||size*116;
 let h=w*(crop(k)?.655:k==='path'?.56:k==='tea'?.75:k==='flower'?.85:k==='pond'?.72:.94),bottom=y+(crop(k)?41:k==='path'?34:k==='flower'?16:k==='pond'?35:(size===2?64:30));
 const top=bottom-h;
 if(k==='path'){
  diamond(o.x,o.y,1,'#af8854');
  ctx.save();ctx.translate(x,y);ctx.transform(1,.53125,-1,.53125,0,0);
  ctx.drawImage(paving,-32,-32,64,64);ctx.restore();
 }else{
  shadow(x+4,y+6,w*.56,crop(k)?34:w*.21);
  ctx.save();if(o.busy&&!o.up)ctx.globalAlpha*=.53;blit(n,x-w/2,top,w,h);ctx.restore();
  if(crop(k)&&k!=='rice'&&o.end&&!ready(o))for(let i=-1;i<2;i++)for(let j=-1;j<2;j++)blit(2,x+(i-j)*14-7,y+(i+j)*7-13,15);
 }
 if(preview)return;
 hits.push({o,x,y,top,w,bottom});
 if(o.busy||ready(o)||livestock[k]||crop(k)&&!o.end||k==='market'||workshop(k)){
  let pic=o.busy?28:ready(o)?o.tray?.[0]??defs[k][7]:livestock[k]?(o.end?defs[k][7]:livestock[k].feed):k==='market'?10:workshop(k)?o.queue[0]?.n??15:-1;
  if(livestock[k]&&ready(o)){
   if(k==='cow'){
    ctx.save();ctx.translate(x-16.5,y-21.8);ctx.rotate(.3);ctx.scale(.87,.86);
    const rose=ctx.createRadialGradient(-1,1,.65,0,0,7);
    rose.addColorStop(0,'#f6b793');rose.addColorStop(.58,'#df8868');rose.addColorStop(1,'#944631');
    for(let i=-1;i<2;i++){
     ctx.fillStyle=i===-1?'#ac5848':'#da7c65';ctx.beginPath();
     ctx.ellipse(i*3.4,5.4,1.15,2.95,.07*i,0,2*Math.PI);ctx.fill()
    }
    ctx.fillStyle=rose;ctx.beginPath();ctx.moveTo(-7,-3);ctx.bezierCurveTo(-3,-2,3,-2,7,-4);ctx.bezierCurveTo(8,3,4,6,0,5);ctx.bezierCurveTo(-6,6,-9,2,-7,-3);ctx.fill();ctx.restore()
   }
   const size=k==='coop'?52:36;
   shadow(x+w*.24,bottom-12,size*.46,9);
   blit(defs[k][7],x+w*.24-size/2,bottom-size-6,size)
  }
  badges.push({o,x:x+(k==='goat'?-23:0),y:top+(crop(k)?11:k==='goat'?20:9),pic})
 }
}
function tag(x,y,pic,label='',locked=false){
 const r=clamp(z*19,12,24);
 ctx.save();ctx.translate(x,y);ctx.shadowColor='#36220888';ctx.shadowBlur=5;ctx.shadowOffsetY=3;ctx.fillStyle=locked?'#26574c':'#fff2c3';ctx.strokeStyle='#965325';ctx.lineWidth=2;
 ctx.beginPath();ctx.arc(0,0,r,0,2*Math.PI);ctx.fill();ctx.shadowColor='transparent';ctx.stroke();ctx.beginPath();ctx.moveTo(-5,r-1);ctx.lineTo(0,r+6);ctx.lineTo(5,r-1);ctx.fill();
 if(pic<0){ctx.font='900 '+r*1.6+'px Arial';ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillStyle=locked?'#fff5c3':'#397043';ctx.fillText('+',0,1)}
 else blit(pic,-r*.76,-r*.76,r*1.52);
 if(label){
  ctx.font='800 12px Vazir';ctx.textAlign='center';ctx.textBaseline='middle';
  const w=ctx.measureText(label).width+16;ctx.beginPath();ctx.roundRect(-w/2,r-5,w,21,10);ctx.fillStyle='#174e45';ctx.fill();ctx.fillStyle='#fff5bc';ctx.fillText(label,0,r+6)
 }
 ctx.restore()
}
function paint(){
 hits=[];badges=[];
 ctx.setTransform(dpr*z,0,0,dpr*z,dpr*(W/2-cx*z),dpr*(H/2-cy*z));
 const a=cx-W/(2*z),b=cy-H/(2*z);
 ctx.fillStyle=grass;ctx.fillRect(a,b,W/z,H/z);
 ctx.fillStyle='#1f532a4d';ctx.fillRect(a,b,W/z,H/z);
 for(let i=0;i<25;i++){
  const x=i%5*8,y=Math.floor(i/5)*8,own=state.land.includes(i);
  if(own){diamond(x,y,8,grass);diamond(x,y,8,'#f8cb751a')}
  if(state.clearing[i])diamond(x,y,8,'#e2af5780');
  if(own||z<.57||ghost||state.clearing[i]){
   ctx.setLineDash([9/z,7/z]);diamond(x,y,8,null,own?'#fff9d6ce':'#f8f2bf75',1.8/z);ctx.setLineDash([])
  }
 }
 river();
 let entries=wild.filter(e=>!state.land.includes(e.id)&&visible(e.x,e.y,e.w)&&!removed.has(e.index));
 woodHits=[];customerHits=[];
 for(let o of state.objects){
  if(ghost?.o===o||ghost&&reseed(ghost.k,ghost.x,ghost.y,ghost.o)===o)continue;
  const [x,y]=pos(o);if(!visible(x,y,270))continue;
  if(flat&&!crop(o.k)&&o.k!=='path'){flatDraw(o);continue}
  if(o.k==='path')object(o);
  else entries.push({o,x,y,depth:y+defs[o.k][2]*29})
 }
 if(ghost){
  for(const id of state.land)for(let i=0;i<8;i++)for(let j=0;j<8;j++){
   let x=id%5*8+i,y=Math.floor(id/5)*8+j;
   if(visible(...iso(x,y),120))diamond(x,y,1,at(x,y,ghost.o)||blocked(x,y)?'#752b1730':'#edffdc28','#fffce589',1.3/z)
  }
 }
 entries.sort((a,b)=>a.depth-b.depth);
 for(const e of entries){
  if(e.o)object(e.o);
  else{
   let {x,y,n,w}=e;
   if(z<.32&&n===54)continue;
   if(e.id!==-1&&adjacent(e.id)&&[50,51,52,53].includes(n))woodHits.push(e);
   if(z>.3)shadow(x+6,y-2,w*.5,w*.18);
   blit(n,x-w/2,y-w*.94,w);if(chopMode&&woodHits.at(-1)===e)blit(n===53?27:26,x-16,y-w*.5,32)
  }
 }
 if(ghost){
  const {k,x,y,o}=ghost,invalid=reason(k,x,y,o);
  diamond(x,y,defs[k][2],invalid?'#e44327a6':'#50e443aa',invalid?'#ffe9de':'#ffffff',3/z);
  ctx.globalAlpha=.78;object({...o,x,y,k,end:o?o.end:1,queue:o?.queue||[]},true);ctx.globalAlpha=1
 }
 ctx.setTransform(dpr,0,0,dpr,0,0);
 if(!ghost&&!chopMode&&!flat){
  if(z>.37)for(const t of badges){
   if(crop(t.o.k)){
    const o=t.o,prev=at(o.x-1,o.y);
    if(prev&&prev.k===o.k&&((ready(prev)&&ready(o))||(!prev.end&&!o.end)))continue
   }
   const [x,y]=screen(t.x,t.y);t.sx=x;t.sy=crop(t.o.k)?screen(...pos(t.o))[1]-(t.pic<0?0:19*z):y-14;
   tag(x,t.sy,t.pic,t.o.busy?clock(left(t.o.busy)):livestock[t.o.k]&&left(t.o.end)?clock(left(t.o.end)):workshop(t.o.k)&&t.o.tray?.length>1?fa(t.o.tray.length)+' آماده':'')
  }
  for(let i=0;i<25;i++){
   if(state.land.includes(i)||!adjacent(i))continue;
   let u=i%5*8+4,v=Math.floor(i/5)*8+4;
   if(z>.37&&!state.clearing[i]){
    const target=state.land.filter(n=>Math.abs(i%5-n%5)+Math.abs(Math.floor(i/5)-Math.floor(n/5))===1).sort((a,b)=>Math.abs(a-12)-Math.abs(b-12))[0];
    u+=Math.sign(target%5-i%5)*1.35;v+=Math.sign(Math.floor(target/5)-Math.floor(i/5))*1.35;
   }
   let [x,y]=screen(...iso(u,v));
   if(W<560&&z<.6){
    if(x<-100||x>W+100)continue;
    x=clamp(x,39,W-39);y+=y<H/2?-50:60
   }
   for(let j=0;j<4&&badges.some(t=>Math.hypot(x-t.sx,y-t.sy)<58);j++)y+=y<H/2?-53:53;
   if(x<0||y<0||x>W||y>H)continue;
   if(H<510&&(x<82||x>W-82||y<66||y>H-76))continue;
   tag(x,y,state.clearing[i]?28:-1,state.clearing[i]?clock(left(state.clearing[i])):regionCost().lv>lvl()?'سطح '+fa(regionCost().lv):'خرید زمین',true);
   badges.push({region:i,sx:x,sy:y})
  }
  if(z>=.35&&dock.hidden&&seedMode===null)drawCustomers()
 }
}
const dock=$('#dock'),confirmBox=$('#confirm');
let tab=0,page=0,active='',pointerCache=new Map(),pinch=null,pressTimer;
function closeDock(){dock.hidden=true;$('footer').hidden=!!ghost}
function openDock(category=0,index=0){
 stopTool();flat=false;hide();endPlacement();tab=category;page=index;dock.hidden=false;$('footer').hidden=true;
 const per=W<450?3:W<690?4:6;
 const list=groups[tab].list;
 const total=Math.ceil(list.length/per);if(page>=total)page=0;
 $('#tabs').innerHTML='<button data-go="catalog" class="active">‹ همه</button><strong>'+groups[tab].name+'</strong><small>بکش و روی زمین رها کن</small><span>'+fa(page+1)+' از '+fa(total)+'</span><button class="exit" data-go="dismiss">×</button>';
 $('#shelf').innerHTML=(total>1?'<button class="pager" data-go="page:'+((page+total-1)%total)+'">›</button>':'')+list.slice(page*per,(page+1)*per).map(k=>{
  const [name,n,size,lv,cost,t,cat,out]=defs[k],lock=lv>lvl(),full=count(k)>=limit(k);
  return '<button class="card '+(lock?'locked':'')+'" data-kind="'+k+'">'+icon(n)+name+'<small class="quota">'+quota(k)+'</small><small>'+(crop(k)?'رشد '+time(goods[out][4]*60):t?time(t*60):'فوری')+'</small><span>'+(lock?'سطح '+fa(lv):full?(crop(k)&&!canStart(k)?'کاشت مجدد':'تکمیل ظرفیت'):coin(cost))+'</span></button>'
 }).join('')+(total>1?'<button class="pager" data-go="page:'+((page+1)%total)+'">‹</button>':'')
}
function canStart(k){
 if(crop(k)&&defs[k][3]<=lvl()&&state.objects.some(o=>crop(o.k)&&!o.end&&!o.busy))return '';
 return canBuy(k)
}
function canBuy(k){
 const [name,,,lv,cost]=defs[k];
 if(lvl()<lv)return name+' در سطح '+fa(lv)+' باز می‌شه.';
 if(count(k)>=limit(k))return 'به سقف تعداد این سازه رسیدی.';
 if(state.coins<cost)return fa(cost-state.coins)+' سکه کم داری.';
 return ''
}
function endPlacement(){ghost=null;confirmBox.hidden=true;$('footer').hidden=!dock.hidden;requestDraw()}
function targetAt(px,py,k){
 const [u,v]=uniso(...fromScreen(px,py)),size=defs[k][2];
 return [Math.round(u-size/2),Math.round(v-size/2)]
}
function newPlacement(k,o,px,py){
 closeDock();$('footer').hidden=true;
 let [x,y]=o?[o.x,o.y]:targetAt(px,py,k);ghost={k,o,x,y};requestDraw()
}
function placeHere(px,py){
 [ghost.x,ghost.y]=targetAt(px,py,ghost.k);requestDraw()
}
function preview(){
 const {k,x,y,o}=ghost,err=reason(k,x,y,o),again=reseed(k,x,y,o);
 confirmBox.hidden=false;
 confirmBox.innerHTML='<button id="cancel" data-go="cancel" aria-label="لغو">×</button>'+icon(defs[k][1])+'<div>'+defs[k][0]+'<small>'+(err||'برای تغییر جا، روی نقشه بزن')+'</small></div>'+action('place',o?'جابه‌جایی':again?'کاشت رایگان':'تأیید '+coin(defs[k][4]),!!err)
}
function commit(){
 if(!ghost)return;
 let {k,x,y,o}=ghost,err=reason(k,x,y,o);
 const old=reseed(k,x,y,o);
 if(old){old.k=k;endPlacement();run('sow:'+old.id);toast('دوباره کاشتی. سکه‌ای کم نشد.');return}
 if(err){toast(err);return}
 if(o){o.x=x;o.y=y}
 else{
  state.coins-=defs[k][4];state.builds++;record('build');if(crop(k))record('sow');
  let busy=defs[k][5]?now()+defs[k][5]*60000:0;
  o={k,x,y,id:++state.uid,rank:1,busy,end:crop(k)?now()+goods[defs[k][7]][4]*60000:0,queue:[]};
  if(workshop(o.k))o.tray=[];state.objects.push(o);
  if(busy)toast('ساخت شروع شد. زمان باقی‌مانده '+time(left(busy)));
  else if(crop(k))toast('کاشته شد. برداشت تا '+time(left(o.end))+' دیگه.')
 }
 endPlacement();tone(1);sync()
}
function pick(px,py){
 if(chopMode){
  const [x,y]=fromScreen(px,py);
  return {wild:[...woodHits].reverse().find(e=>Math.abs(e.x-x)<e.w*.42&&y<e.y+5&&y>e.y-e.w)}
 }
 if(flat){const [u,v]=uniso(...fromScreen(px,py));return {o:at(Math.floor(u),Math.floor(v)),region:zone(u,v)}}
 const cust=customerHits.find(c=>Math.hypot(c.x-px,c.y-py)<c.r||Math.hypot(c.x-px,c.y+c.h-py)<c.r);
 if(cust)return {customer:cust.id};
 const [x,y]=fromScreen(px,py),[u,v]=uniso(x,y),ix=Math.floor(u),iy=Math.floor(v);
 const direct=at(ix,iy);
 if(direct&&(livestock[direct.k]||crop(direct.k)||workshop(direct.k))){
  const [a,b]=pos(direct);
  if(Math.hypot(x-a,y-b)<17)return {o:direct}
 }
 let b=[...badges].reverse().find(t=>Math.hypot(t.sx-px,t.sy-py)<(t.region!=null?26:clamp(z*19,12,25)));
 if(b)return b;
 if(direct&&direct.k!=='path')return {o:direct};
 let hit=[...hits].reverse().find(h=>h.o.k!=='path'&&!crop(h.o.k)&&y>h.top&&y<h.y&&Math.abs(h.x-x)<h.w*.36);
 return hit||{o:direct,region:direct?undefined:zone(ix,iy)}
}
function tap(pt){
 if(chopMode){if(pt.wild)clearWild(pt.wild);else toast('درخت یا سنگی در جنگل هم‌مرز انتخاب کن.');return}
 if(pt.customer!=null){show('customer:'+pt.customer);return}
 if(pt.o){
  if(!pt.o.busy&&(livestock[pt.o.k]||crop(pt.o.k)&&ready(pt.o))){openHand(pt.o);return}
  if(!pt.o.busy&&workshop(pt.o.k)){openShop(pt.o);return}
  if(ready(pt.o)){harvest(pt.o);return}
  show('object:'+pt.o.id);return
 }
 const id=pt.region;if(id===undefined||id<0)return;
 if(state.land.includes(id)){if(dock.hidden)openDock();else {closeDock();requestDraw()}}
 else show('land:'+id)
}
function begin(e){
 if(!booted||portrait()||dialog.open||e.button>0)return;
 const card=e.target.closest('[data-kind]');
 if(e.target!==canvas&&!card)return;
 e.preventDefault();const x=e.clientX,y=e.clientY;
 pointerCache.set(e.pointerId,{x,y});canvas.setPointerCapture(e.pointerId);
 clearTimeout(pressTimer);
 if(pointerCache.size>=2){
  const [a,b]=[...pointerCache.values()];pinch={d:Math.max(1,Math.hypot(a.x-b.x,a.y-b.y)),x:(a.x+b.x)/2,y:(a.y+b.y)/2};
  drag=null;return
 }
 let hit=pick(x,y);
 drag={x,y,oldX:x,oldY:y,id:e.pointerId,hit,kind:card?.dataset.kind,type:card?'card':'pending',lift:e.pointerType==='touch'?36:0};
 if(seedMode!==null&&!card&&!ghost){drag.type='brush';drag.visited=new Set();drag.total=0;stroke(x,y);return}
 if(!card&&hit.o&&!ghost)pressTimer=setTimeout(()=>{
  if(!drag||drag.type!=='pending')return;
  newPlacement(hit.o.k,hit.o,x,y);drag.type='placing';tone(3)
 },390)
}
function move(e){
 if(!pointerCache.has(e.pointerId))return;
 let x=e.clientX,y=e.clientY;pointerCache.set(e.pointerId,{x,y});
 if(pinch&&pointerCache.size>=2){
  let [a,b]=[...pointerCache.values()],d=Math.max(1,Math.hypot(a.x-b.x,a.y-b.y)),mx=(a.x+b.x)/2,my=(a.y+b.y)/2;
  cx-=(mx-pinch.x)/z;cy-=(my-pinch.y)/z;zoom(z*d/pinch.d,mx,my);pinch={d,x:mx,y:my};return
 }
 let d=drag;if(!d||d.id!==e.pointerId)return;
 if(Math.hypot(d.x-x,d.y-y)>6){
  clearTimeout(pressTimer);
  if(d.type==='card'){
   let err=canStart(d.kind);if(err){toast(err);d.type='blocked';return}
   newPlacement(d.kind,null,x,y);d.type='placing'
  }
  if(d.type==='pending'){
   const [gx,gy]=ghost?screen(...pos(ghost)): [0,0];
   d.type=ghost&&Math.abs(d.x-gx)<80*z*defs[ghost.k][2]&&Math.abs(d.y-gy)<95*z*defs[ghost.k][2]?'placing':'pan'
  }
 }
 if(d.type==='brush'){stroke(x,y)}
 if(d.type==='pan'){cx-=(x-d.oldX)/z;cy-=(y-d.oldY)/z;constrain();requestDraw()}
 if(d.type==='placing'&&ghost){confirmBox.hidden=true;placeHere(x,y-d.lift);if(!d.scrolling){d.scrolling=true;requestAnimationFrame(()=>edgePan(d))}}
 d.oldX=x;d.oldY=y
}
function edgePan(d){
 if(!ghost||drag!==d||d.type!=='placing')return;
 const speed=(v,w)=>clamp((v-w+35)/35,0,1)-clamp((35-v)/35,0,1);
 let dx=speed(d.oldX,W),dy=speed(d.oldY,H);
 if(dx||dy){cx+=dx*7/z;cy+=dy*7/z;constrain();placeHere(d.oldX,d.oldY-d.lift)}
 requestAnimationFrame(()=>edgePan(d))
}
function release(e){
 if(!pointerCache.has(e.pointerId))return;
 if(e.pointerType==='touch')lastTouch=performance.now();clearTimeout(pressTimer);pointerCache.delete(e.pointerId);
 if(pinch){if(pointerCache.size===0){pinch=null;if(ghost)preview()}return}
 const d=drag;drag=null;if(!d)return;
 if(e.type==='pointercancel'){if(ghost)preview();return}
 if(d.type==='brush'){if(d.total)toast(fa(d.total)+' قطعه '+(seedMode==='harvest'?'برداشت شد.':'کاشته شد.'));return}
 if(d.type==='card'){
  let err=canStart(d.kind);if(err){toast(err);return}
  newPlacement(d.kind,null,W/2,H*.5);
  let [u,v]=[ghost.x,ghost.y];
  for(let dist=0;dist<9;dist++)for(let dx=-dist;dx<=dist;dx++)for(let dy=-dist;dy<=dist;dy++){
   if(!reason(ghost.k,u+dx,v+dy)){ghost.x=u+dx;ghost.y=v+dy;preview();return}
  }
  preview()
 }else if(d.type==='placing'&&ghost)preview();
 else if(d.type==='pending'){
  if(ghost){placeHere(e.clientX,e.clientY);preview()}
  else tap(d.hit)
 }
}
document.addEventListener('pointerdown',begin);
document.addEventListener('pointermove',move);
document.addEventListener('pointerup',release);
document.addEventListener('pointercancel',release);
document.addEventListener('contextmenu',e=>e.preventDefault());
canvas.addEventListener('wheel',e=>{e.preventDefault();zoom(z*Math.exp(-e.deltaY*.0015),e.clientX,e.clientY)},{passive:false});
window.addEventListener('resize',()=>{
 if(!readyArt||portrait())return;
 resize();if(!dock.hidden)openDock(tab,page)
});
const act=(go,label,disabled=false,extra='')=>'<button class="action '+extra+'" data-go="'+go+'" '+(disabled?'disabled':'')+'>'+label+'</button>';
const action=act,alt=(go,t)=>act(go,t,false,'alt'),intro=t=>'<p>'+t+'</p>',small=t=>'<small>'+t+'</small>';
const row=(pic,title,detail,button='')=>'<div class="row">'+(pic===null?'':icon(pic))+'<div><b>'+title+'</b>'+detail+'</div>'+button+'</div>';
function loot(req){
 return '<div class="loot">'+Object.entries(req).map(([i,v])=>'<span title="'+goods[i][0]+'" class="'+((state.bag[i]||0)<v?'lacks':'')+'">'+icon(+i)+'<bdi dir="ltr">'+fa(state.bag[i]||0)+' / '+fa(v)+'</bdi></span>').join('')+'</div>'
}
const upgrade=o=>({lv:Math.max(o.rank*2,defs[o.k][3]+o.rank),cost:(85+Math.floor(defs[o.k][4]*.52))*o.rank,minutes:[0,20,60,150][o.rank]});
const reward=req=>Math.round(price(req)*1.45);
function task(){
 if(!state.harvest)return [110,'روی شالیزار طلایی بزن و داس رو بکش','guide'];
 if(state.shipment&&!left(state.shipment.end))return [30,'کاروان برگشت، سکه‌ها رو بگیر','cart'];
 if(state.visits.some(v=>waiting(v)&&enough(jobs[v.order][1])))return [10,'یه سفارش آمادهٔ تحویله','orders'];
 if(!state.builds)return [28,'از ساخت‌وساز، شالیزار بکش روی زمین','build'];
 if(lvl()>=2&&state.land.length===1&&!Object.keys(state.clearing).length&&state.coins>=160)return [29,'اولین زمین کنار روستا رو بخر','map'];
 if(state.objects.some(ready))return [9,'محصول آماده داری','guide'];
 if(state.objects.some(o=>crop(o.k)&&!o.end))return [0,'دوباره بکار','guide'];
 return [29,'نقشهٔ دره رو ببین','map']
}
let hudVersion='';
function hud(){
 townHUD();
 const key=[state.visits.map(v=>waiting(v)),state.coins,state.xp,state.sound,state.visits.map(v=>v.order),state.visits.map(v=>enough(jobs[v.order][1])),task()[1]].join('|');
 if(key===hudVersion)return;
 hudVersion=key;
 $('#money b').textContent=fa(state.coins);$('#level').textContent=fa(lvl());
 const next=levels[lvl()],base=levels[lvl()-1];
 $('.xp em').style.width=(next?(state.xp-base)/(next-base)*100:100)+'%';
 $('.xp small').textContent=next?fa(state.xp-base)+' / '+fa(next-base):fa(state.xp);
 const n=state.visits.filter(v=>waiting(v)&&enough(jobs[v.order][1])).length;
 $('#count').hidden=!n;$('#count').textContent=fa(n);
 const [pic,msg]=task();$('#goal').innerHTML=icon(pic)+'<span>'+msg+'</span><b>‹</b>';
 $('#sound').innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path fill="currentColor" stroke="none" d="M1 8H6L13 2V22L6 16H1Z"/>'+(state.sound?'<path d="M16 8Q20 12 16 16M19 4Q26 12 19 20"/>':'<path d="M16 9L22 15M16 15L22 9"/>')+'</svg>';
}
function hide(){if(dialog.open)dialog.close();active=''}
function show(route){
 stopTool();closeDock();active=route;render();if(!dialog.open)dialog.showModal();$('#content').scrollTop=0
}
function countdown(end){return '<bdi data-until="'+end+'">'+clock(left(end))+'</bdi>'}
function render(){
 const oldRecipe=$('.recipeCards')?.scrollLeft||0;const oldRail=$('.rail')?.scrollLeft||0,oldMissions=$('.missions')?.scrollTop||0;
 let [kind,arg]=active.split(':'),i=+arg,title='',body='';
 dialog.className=kind==='shop'?'factory':['catalog','festival','prizes','daily'].includes(kind)?'wide':kind==='customer'?'buyer':'';
 switch(kind){
 case 'shop':title=defs[find(i).k][0];body=shopView(find(i));break;
 case 'daily':title='هدیهٔ روزانه';body=dailyView();break;
 case 'catalog':title='ساخت‌وساز';body=catalog();break;
 case 'customer':title='سفارش اهالی';body=customerPanel(i);break;
 case 'festival':case 'prizes':title='جشن شالیزار';body=eventPanel(kind);break;
 case 'people':title='اهالی گیله‌جا';body=populationPanel();break;
 case 'gems':title='الماس‌های دره';body=gemPanel();break;
 case 'object':{
  const o=find(i),k=o.k,[name,pic,,,cost,t,cat,out]=defs[k];title=name;
  const up=upgrade(o);
  if(o.busy)body=icon(pic,'hero')+intro((o.up?'ارتقا':'ساخت')+' در جریانه. '+countdown(o.busy)+' مونده.');
  else if(workshop(k))body=icon(pic,'hero')+intro('رتبهٔ '+fa(o.rank)+' · '+fa(o.queue.length)+' در صف · '+fa(o.tray?.length||0)+' آماده')+act('shop:'+i,'باز کردن کارگاه');
  else if(livestock[k])body=icon(pic,'hero')+intro(!o.end?'خوراک لازم · یک '+goods[livestock[k].feed][0]:ready(o)?'محصول آماده است.':'زمان باقی‌مانده '+countdown(o.end))+act('hand:'+i,'خوراک و ابزار');
  else if(ready(o))body=icon(out,'hero')+intro('محصول آماده است.')+act((crop(k)?'hand:':'harvest:')+i,'برداشت');
  else if(produces(k)){
   body=icon(artFor(o),'hero')+intro('رتبهٔ '+fa(o.rank)+' · هر برداشت '+fa(amount(o))+' واحد '+goods[out][0]);
   if(o.end)body+=intro('تا برداشت '+countdown(o.end))+(crop(k)&&!o.watered?act('water:'+i,'آبیاری و کاهش ۲۰٪ زمان'):'');
   else if(crop(k))body+=intro('کاشت مجدد رایگانه. رشد '+time(delay(o,out))+' طول می‌کشه.')+act('sow:'+i,'کاشت مجدد');
  }else if(['cottage','villa','barn'].includes(k))body=icon(pic,'hero')+intro(benefit(k))+alt('people','اهالی و انبار');
  else if(k==='home')body=icon(pic,'hero')+intro('خانهٔ تو در درهٔ سپیدرود')+act('level','پیشرفت روستا')+' '+alt('map','نقشهٔ زمین‌ها');
  else if(k==='market')body=icon(pic,'hero')+intro('محصولاتت رو به بازارهای گیلان بفرست.')+act('orders','فروش و سفارش')+' '+alt('cart','کاروان');
  else body=icon(pic,'hero')+intro('تزئینات روستا');
  if((produces(k)||workshop(k))&&!o.busy&&o.rank<4){
   body+='<h3>ارتقا به رتبهٔ '+fa(o.rank+1)+'</h3>'+row(28,fa(up.minutes)+' دقیقه',small((workshop(k)?(capIn(o)<6?'یک جای بیشتر در صف':'ظرفیت کامل'):'یک واحد بیشتر در برداشت')+' و ۱۲٪ کاهش زمان پایه')+small('از سطح '+fa(up.lv)+(o.queue.length||o.tray?.length||(crop(k)||livestock[k])&&o.end?'، پس از برداشت':produces(k)&&!crop(k)&&!livestock[k]?'، رشد از نو شروع می‌شه':'')),act('upgrade:'+i,coin(up.cost),state.coins<up.cost||lvl()<up.lv||!!o.queue.length||!!o.tray?.length||!!o.end&&(crop(k)||!!livestock[k]||ready(o))))
  }
  if((o.busy||left(o.end))&&!ready(o))body+='<div class="spaced">'+act('hurry:'+i,'پایان فوری '+fa(gemCost(o))+icon(85),state.gems<gemCost(o))+'</div>';
  if(crop(k)&&!o.end&&!o.busy)body+=' '+alt('seed','بذرهای دیگر');
  body+='<div class="spaced">'+alt('move:'+i,'جابه‌جایی')+' '+(cat>=0&&!o.busy&&!o.queue.length&&!o.tray?.length?alt('remove:'+i,'جمع کردن'):'')+'</div>';
  break
 }
 case 'remove':{
  const o=find(i);if(crop(o.k)&&count(o.k)===1){title='آخرین مزرعه';body=intro('برای تأمین بذر و درآمد روستا یک قطعهٔ کشت نگه دار.')+act('object:'+i,'بازگشت');break}title='جمع کردن '+defs[o.k][0];body=intro('این سازه حذف می‌شه و '+fa(Math.floor(defs[o.k][4]/2))+' سکه پس می‌گیری. محصول برداشت‌نشده از بین می‌ره.')+act('sellObject:'+i,'تأیید جمع کردن')+' '+alt('object:'+i,'برگشت');break}
 case 'map':{
  title='نقشهٔ درهٔ سپیدرود';
  body=intro(fa(state.land.length)+' منطقه از ۲۵ منطقه مال توست. زمین‌های زرد به روستات وصل‌اند.')+'<div class="zones">';
  for(let n=0;n<25;n++){
   const mine=state.land.includes(n),pending=state.clearing[n],next=adjacent(n);
   body+='<button class="'+(mine?'mine':pending?'pending':next?'next':'')+'" data-go="'+(mine?'focus:':'land:')+n+'">'+(n===12?'خانه':fa(n+1))+'<br>'+(mine?'آباد':pending?'در حال کار':next?'بررسی':'جنگل')+'</button>'
  }
  body+='</div>'+act('overview','نمای کل دره')+' '+alt('home','برگشت به خانه');break}
 case 'land':{
  const {lv,cost,minutes}=regionCost(),t=state.clearing[i];title='منطقهٔ '+fa(i+1);
  body=icon(29,'hero')+intro((i%5===3?'۵۶ خانهٔ قابل ساخت کنار رودخانه':'۶۴ خانهٔ قابل ساخت')+' در درهٔ سپیدرود');
  if(t)body+=intro('پاک‌سازی زمین تا '+countdown(t)+' دیگه تموم می‌شه.');
  else if(!adjacent(i))body+=intro('اول یکی از منطقه‌های کناری رو بخر و آماده کن.');
  else body+=intro('از سطح '+fa(lv)+' · آماده‌سازی '+time(minutes*60))+intro('موجودی تو '+fa(state.coins)+' سکه است.')+act('buy:'+i,'خرید '+coin(cost),state.coins<cost||lvl()<lv);
  body+='<div class="spaced">'+alt('focus:'+i,'نمایش روی نقشه')+' '+alt('map','همهٔ زمین‌ها')+'</div>';break}
 case 'orders':
  title='بازار روستا';
  body=marketView();break;
 case 'cart':{
  title='کاروان بازارهای گیلان';let c=state.shipment;
  body=icon(30,'hero');
  if(c)body+=intro('کاروان '+c.name+' · '+coin(c.value))+(left(c.end)?intro('بازگشت تا '+countdown(c.end)):act('collect','دریافت سکه'));
  else{
   body+=intro('از سطح ۴ بار بفرست. کاروان دو برابر قیمت فروش تکی بهت سکه می‌ده.');
   routes.forEach(([name,req,t,lv],j)=>body+=row(30,name,small(time(t*60)+' · '+coin(price(req)*2))+loot(req),act('ship:'+j,lvl()<lv?'سطح '+fa(lv):'ارسال',lvl()<lv||!enough(req))))
  }break}
 case 'bag':
  title='انبار روستا';
  body=intro('ظرفیت انبار '+fa(used())+' از '+fa(capacity())+' · برای فروش روی محصول بزن.')+'<div class="cards">'+Object.keys(goods).sort((a,b)=>goods[a][2]-goods[b][2]).map(n=>'<button data-go="item:'+n+'">'+icon(+n)+'<b>'+fa(state.bag[n]||0)+'</b>'+goods[n][0]+'</button>').join('')+'</div>'+act('orders','سفارش‌های بازار');break;
 case 'item':{
  const [name,value,lv,k,t,req]=goods[i];title=name;
  body=icon(i,'hero')+intro(defs[k][0]+' · سطح '+fa(lv)+' · '+time(t*60))+(req?row(null,'مواد لازم',loot(req)):'')+intro('موجودی '+fa(state.bag[i]||0))+act('sell:'+i,'فروش یکی '+coin(value),!state.bag[i])+' '+alt('locate:'+k,'محل تولید')+' '+alt('bag','انبار');break}
 case 'level':
  title='سطح '+fa(lvl())+' · گیله‌جا';
  body='<div class="stats">'+fa(state.xp)+' امتیاز · '+fa(state.sales)+' سفارش · '+fa(state.land.length)+' منطقه</div>'+intro(lvl()===10?'به آخرین سطح این نسخه رسیدی.':fa(levels[lvl()]-state.xp)+' امتیاز تا سطح بعدی');
  body+=upcoming();levels.forEach((v,j)=>{
   const entries=[...Object.values(defs).filter(a=>a[3]===j+1).map(a=>a[0]),...Object.values(goods).filter(a=>a[2]===j+1&&a[5]).map(a=>a[0])];
   if(j===1)entries.push('خرید زمین');if(j===3)entries.push('کاروان');
   body+=row(j<lvl()?8:29,'سطح '+fa(j+1)+' · '+fa(v)+' امتیاز',small(entries.join('، ')))
  });break;
 case 'help':
  title='راهنمای گیله‌جا';
  body='<div class="switcher">'+icon(75)+'<div>'+act('demo',demo?'برگشت به مزرعهٔ من':'روستای آزمایشی سطح ۸')+small('ذخیرهٔ این دو روستا جداست.')+'</div></div>'+row(111,'خوراک و برداشت',small('روی دام یا کشت بزن. خوراک یا ابزار پایین صفحه رو روی یک ردیف بکش. بعد از هر برداشت، دوباره خوراک بده.'))+row(78,'کارگاه',small('کارت محصول رو به جای خالی ردیف پایین بکش. روی محصول آماده در ردیف بالا بزن تا به انبار بره. علامت + برای افزودن جاست.'))+row(84,'جشن شالیزار',small('در بخش مأموریت‌ها نشان بگیر. جایزه‌ها رو تا پایان جشن دریافت کن. مسیر طلایی ۴۵۰ سکهٔ بازی هزینه داره.'))+row(70,'سفارش اهالی',small('مشتری روی سنگ‌فرش منتظره. روی حبابش بزن. تیک سبز یعنی موجودی کافیه.'))+row(0,'برداشت و کشت گروهی',small('دکمهٔ خوشه رو بزن، برداشت یا بذر رو انتخاب کن و روی چند قطعه بکش.'))+row(29,'گردش در دره',small('با انگشت روی نقشه بکش و با دو انگشت زوم کن. دکمهٔ خانه تو رو به مرکز روستا برمی‌گردونه.'))+
   row(28,'ساخت و کاشت',small('کارت رو روی زمین بکش یا انتخاب کن و روی زمین بزن. جای سبز آزاده. بعد از تأیید سکه کم می‌شه. برای جابه‌جایی روی سازه نگه دار.'))+
   row(0,'برداشت و تولید',small('روی محصول آماده بزن. برای کاشت دوباره، همون کارت رو رایگان روی قطعهٔ خالی بکش یا قطعه رو لمس کن. مرغ، گاو و بز برای هر نوبت خوراک می‌خوان.'))+
   row(10,'خرید زمین',small('با برداشت، فروش سفارش و ساخت امتیاز جمع کن. از سطح ۲ روی علامت مثبت کنار مرز بزن.'))+
   row(12,'پیشرفت',small('روی تصویر بالای صفحه بزن تا سطح هر محصول رو ببینی. برای ارتقا روی سازه بزن. زمان‌ها با بستن بازی هم می‌گذرن.'))+
   '<br>'+intro(saved?'ذخیرهٔ خودکار روی همین مرورگر فعاله.':'مرورگر اجازهٔ ذخیره نمی‌ده.')+act('close','برگشت به روستا');break
 }
 $('#heading').textContent=title;$('#content').innerHTML=body;
 if($('.recipeCards'))$('.recipeCards').scrollLeft=oldRecipe;
 if($('.rail'))$('.rail').scrollLeft=oldRail;
 if($('.missions'))$('.missions').scrollTop=oldMissions
}
const routes=[['انزلی',{0:8,16:2},40,4],['لاهیجان',{17:2,24:1},90,6],['فومن',{19:2,20:1},150,8],['ماسوله',{25:2,18:1},240,10]];
function sync(){save();hud();requestDraw()}
function collectFX(o,n,q){
 if(matchMedia('(prefers-reduced-motion: reduce)').matches)return;
 const [x,y]=screen(...pos(o)),r=$('.badge[data-go=bag]').getBoundingClientRect();
 const node=document.createElement('span');node.className='reward';node.innerHTML=icon(n)+'<b dir="ltr">+'+fa(q)+'</b>';
 document.body.appendChild(node);
 node.animate([
  {transform:'translate('+x+'px,'+y+'px) scale(.6)',opacity:0},
  {transform:'translate('+x+'px,'+(y-78)+'px) scale(1.1)',opacity:1,offset:.32},
  {transform:'translate('+x+'px,'+(y-88)+'px)',opacity:1,offset:.58},
  {transform:'translate('+(r.left+15)+'px,'+r.top+'px) scale(.4)',opacity:0}
 ],{duration:940,easing:'ease-in-out',fill:'both'}).onfinish=()=>node.remove()
}
function harvest(o){
 if(workshop(o.k))return takeTray(o,0);
 if(!ready(o))return;
 let n=defs[o.k][7],q=amount(o);
 if(used()+q>capacity()){toast('انبار جا نداره. محصول بفروش یا انبار بساز.');return false}
 o.end=crop(o.k)||livestock[o.k]?0:now()+delay(o,n)*1000;o.watered=false
 state.harvest++;record('item'+n,q);record('harvest',q);state.bag[n]=(state.bag[n]||0)+q;
 collectFX(o,n,q);tone(1);award(workshop(o.k)?9:4);sync();return true
}
function run(route){
 let [go,arg,extra]=route.split(':'),i=+arg,o=find(i);
 switch(go){
 case 'close':hide();break;
 case 'hand':hide();openHand(o);break;
 case 'unhand':closeHand();break;
 case 'handSpeed':speed(o);if(!dialog.open)openHand(o);break;
 case 'shop':openShop(o);break;
 case 'workNext':nextShop(i,+extra);break;
 case 'pickRecipe':chooseRecipe(i,+extra);break;
 case 'put':enqueue(o,selected);break;
 case 'takeReady':if(takeTray(o,+extra))render();break;
 case 'slot':extend(o,extra);break;
 case 'fast':finishWork(o);break;
 case 'dailyClaim':claimDay();break;
 case 'sound':state.sound=!state.sound;break;
 case 'goal':run(task()[2]);return;
 case 'guide':{
  const n=state.objects.find(ready)||state.objects.find(t=>crop(t.k)&&!t.end);
  if(n){focus(...pos(n),Math.max(1,z));if(!ready(n))show('object:'+n.id);else toast('روی محصول آماده بزن.')}break}
 case 'in':zoom(z*1.25);break;
 case 'out':zoom(z/1.25);break;
 case 'demo':switchVillage();break;
 case 'home':hide();closeDock();stopTool();flat=false;resetView();break;
 case 'overview':hide();focus(0,0,Math.max(.19,Math.min(W/5350,H/3000)));break;
 case 'focus':hide();focus(...iso(i%5*8+4,Math.floor(i/5)*8+4));break;
 case 'build':show('catalog');break;
 case 'category':openDock(i);break;
 case 'seed':openSeeds();break;
 case 'brush':openSeeds(arg);break;
 case 'finishTool':stopTool();break;
 case 'layer':flat=!flat;stopTool();toast(flat?'نمای چیدمان · انگشتت رو روی قطعه نگه دار.':'نمای روستا');break;
 case 'chop':beginChop();break;
 case 'hurry':speed(o);break;
 case 'gold':unlockGold();break;
 case 'mission':claimMission(i);break;
 case 'prize':claimPrize(i,extra);break;
 case 'tip':toast('اول به سطح '+fa(i)+' برس.');break;
 case 'dismiss':closeDock();requestDraw();break;
 case 'tab':openDock(i);break;
 case 'page':openDock(tab,i);break;
 case 'cancel':endPlacement();break;
 case 'place':commit();return;
 case 'locate':{
  hide();const src=state.objects.find(n=>n.k===arg);if(src){focus(...pos(src),Math.max(.95,z));show('object:'+src.id)}
  else {const g=groups.findIndex(v=>v.list.includes(arg));openDock(g,Math.floor(groups[g].list.indexOf(arg)/(W<450?3:W<690?4:6)))}break}
 case 'move':hide();focus(...pos(o),Math.max(z,.8));newPlacement(o.k,o);preview();break;
 case 'sellObject':
  if(!o||defs[o.k][6]<0||o.busy||o.queue.length||o.tray?.length||crop(o.k)&&count(o.k)<=1)return;
  if(used()>capacity()-({barn:30,cottage:8,villa:24}[o.k]||0)){hide();toast('قبل از جمع کردن، انبار رو سبک کن.');return}
  state.coins+=Math.floor(defs[o.k][4]/2);state.objects=state.objects.filter(x=>x!==o);hide();break;
 case 'sow':
  if(o.end||o.busy||!crop(o.k))return;
  o.end=now()+delay(o,defs[o.k][7])*1000;o.watered=false;record('sow');hide();tone(3);break;
 case 'water':
  if(!left(o.end)||o.watered||!crop(o.k))return;
  o.watered=true;o.end=now()+Math.round((o.end-now())*.8);hide();toast('آبیاری شد. زمان باقی‌مانده ۲۰٪ کمتر شد.');break;
 case 'harvest':hide();harvest(o);return;
 case 'upgrade':{
  const up=upgrade(o);
  if(o.busy||o.queue.length||o.tray?.length||livestock[o.k]&&o.end||o.rank>=4||lvl()<up.lv||state.coins<up.cost||crop(o.k)&&o.end||ready(o))return;
  o.busy=now()+up.minutes*60000;o.up=true;o.end=0;state.coins-=up.cost;hide();toast('ارتقا شروع شد.');break}
 case 'buy':{
  const {cost,minutes,lv}=regionCost();
  if(!adjacent(i)||state.land.includes(i)||state.clearing[i]||lvl()<lv||state.coins<cost)return;
  state.coins-=cost;record('land');state.clearing[i]=now()+minutes*60000;hide();toast('آماده‌سازی منطقهٔ '+fa(i+1)+' شروع شد.');break}
 case 'sell':if(!state.bag[i])return;state.bag[i]--;state.coins+=goods[i][1];show('bag');break;
 case 'swap':case 'deliver':leave(i,go==='deliver');break;
 case 'ship':{
  let [name,req,t,lv]=routes[i];if(state.shipment||!enough(req)||lvl()<lv)return;
  take(req);state.shipment={name,value:price(req)*2,end:now()+t*60000};hide();toast('کاروان راهی '+name+' شد.');break}
 case 'collect':
  if(!state.shipment||left(state.shipment.end))return;
  state.coins+=state.shipment.value;state.shipment=null;record('ship');hide();award(55);tone(2);break;
 default:show(route)
 }
 tone();sync()
}
let pressedButton=null,lastTouch=-Infinity;
document.addEventListener('pointerdown',e=>{
 if(e.pointerType==='mouse')lastTouch=-Infinity;
 const button=e.target.closest('button[data-go]');
 pressedButton=e.pointerType==='touch'&&button?{button,x:e.clientX,y:e.clientY}:null
});
function activate(button){
 if(!booted||portrait()||!button||button.disabled)return;
 if(ghost&&!['cancel','place','in','out','home'].includes(button.dataset.go))endPlacement();
 run(button.dataset.go)
}
document.addEventListener('pointerup',e=>{
 const p=pressedButton;pressedButton=null;
 if(e.pointerType!=='touch'||!p||Math.hypot(e.clientX-p.x,e.clientY-p.y)>12)return;
 lastTouch=performance.now();activate(p.button)
});
document.addEventListener('pointercancel',()=>pressedButton=null);
document.addEventListener('click',e=>{
 if(e.detail&&performance.now()-lastTouch<460)return;
 activate(e.target.closest('button[data-go]'))
});
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&!portrait()){endPlacement();closeDock();stopTool()}});
dialog.addEventListener('click',e=>{if(e.target===dialog&&performance.now()-lastTouch>460)hide()});
let frameKey='';
function refresh(){
 tick();hud();updateDetails();
 const key=state.objects.map(o=>o.busy?left(o.busy):livestock[o.k]?left(o.end):workshop(o.k)?o.tray.length+':'+o.queue.length:crop(o.k)?artFor(o):ready(o)?1:0).join(',')+Object.values(state.clearing).map(left).join('/');
 if(key!==frameKey){frameKey=key;requestDraw()}
 if(dialog.open&&!pulling){
  if(active==='festival'||active==='prizes'){if(!$('#eventClock')||$('#eventClock').dataset.end!==String(state.event.until))render();updateEventClock()}
  for(const el of document.querySelectorAll('[data-until]')){
   const t=left(+el.dataset.until);
   if(t)el.textContent=clock(t);else{render();break}
  }
 }
}
// Some mobile browsers only permit an orientation lock after a fullscreen gesture.
// A separate modal keeps even an open workshop inaccessible in portrait.
const turn=$('#rotate'),turnScreen=$('#turnScreen');
const mobile=()=>navigator.maxTouchPoints>0||matchMedia('(pointer:coarse)').matches||/Android|iPhone|iPad|Mobile/i.test(navigator.userAgent);
const portrait=()=>mobile()&&innerHeight>=innerWidth;
let booted=false;
function syncOrientation(){
 if(portrait()){
  if(!turn.open)turn.showModal();
 }else if(turn.open)turn.close()
}
turn.addEventListener('cancel',e=>e.preventDefault());
turnScreen.hidden=!(document.fullscreenEnabled&&screen.orientation?.lock);
turnScreen.onclick=async()=>{
 try{
  if(!document.fullscreenElement)await document.documentElement.requestFullscreen();
  await screen.orientation.lock('landscape');
 }catch{
  turnScreen.hidden=true;
  $('#rotate p').textContent='چرخش خودکار گوشی رو روشن کن و گوشی رو بچرخون.'
 }
 syncOrientation()
};
addEventListener('resize',syncOrientation);
addEventListener('pageshow',syncOrientation);
syncOrientation();
function showProgress(n){
 $('#progress').value=n;
 $('#percent').textContent=fa(n)+'٪'
}
const sleep=ms=>new Promise(resolve=>setTimeout(resolve,ms));
async function start(){
 const splash=$('#splash'),beginTime=performance.now();
 $('#retry').onclick=()=>location.reload();
 let count=0,timer;
 const loaded=()=>showProgress(Math.floor(++count*94/(img.length+1)));
 try{
  const images=img.map(a=>a.decode().then(loaded));
  const font=document.fonts.load('900 24px Vazir').then(loaded);
  await Promise.race([Promise.all([...images,font]),new Promise((_,reject)=>{
   timer=setTimeout(()=>reject(new Error('Asset loading timed out')),45000)
  })]);
  grass=ctx.createPattern(img[5],'repeat');
  initFour();resize();tick();readyArt=true;sync();
  await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));
  showProgress(100);$('#loadText').textContent='روستا آماده است';
  await sleep(Math.max(200,1450-(performance.now()-beginTime)));
  booted=true;$('#farm').inert=false;splash.classList.add('done');
  setTimeout(()=>splash.remove(),350);
  refresh();setInterval(refresh,1000);
  if(!saved)toast('ذخیره‌سازی در این مرورگر در دسترس نیست.')
 }catch(error){
  console.error(error);
  $('#loadText').textContent='روستا بارگذاری نشد.';
  $('#progress').hidden=true;$('#percent').hidden=true;$('#retry').hidden=false
 }finally{clearTimeout(timer)}
}
//BOOT
const groups=[
 {name:'کشاورزی',pic:79,list:['rice','wheat','coop','tomato','corn','cow','eggplant','orange','tea','garlic','potato','goat','bean','hive']},
 {name:'غذایی',pic:80,list:['kitchen','dairy','oven','cafe']},
 {name:'تزئینی',pic:57,list:['path','flower','tree','pink','poplar','well','pond','oak']},
 {name:'مسکونی',pic:75,list:['cottage','barn','villa']},
 {name:'صنعتی',pic:77,list:['grove','quarry','saw','mill','dryer','loom']}
];
let flat=false,chopMode=false,seedMode=null,customerHits=[],woodHits=[];
const removed=new Set(state.cleared);
function quota(k){
 const lv=defs[k][3],v=lvl(),max=limit(k);
 if(v<lv)return 'از سطح '+fa(lv);
 let next=workshop(k)?lv+max*3:k==='villa'||k==='barn'?2*max:v+1;
 let label='<bdi dir="ltr">'+fa(count(k))+' / '+fa(max)+'</bdi>';
 return label+((defs[k][6]!==2&&next<=10&&!(workshop(k)&&max===3))?' · بعدی '+fa(next):'')
}
const benefit=k=>({cottage:'۴ نفر به جمعیت روستا اضافه می‌شن.',villa:'۱۲ نفر به جمعیت روستا اضافه می‌شن.',barn:'۳۰ واحد به ظرفیت انبار اضافه می‌شه.'}[k]);
function catalog(){
 return '<div class="catalog">'+[3,0,1,4,2].map(n=>'<button data-go="category:'+n+'">'+icon(groups[n].pic)+'<strong>'+groups[n].name+'</strong><small>'+fa(groups[n].list.filter(k=>defs[k][3]<=lvl()).length)+' از '+fa(groups[n].list.length)+' باز شده</small></button>').join('')+'</div><div class="catalogInfo">'+coin(state.coins)+' · '+fa(state.gems)+icon(85)+alt('chop','پاک‌سازی زمین')+'</div>'
}
function populationPanel(){
 return intro('جمعیت روستا '+fa(people())+' نفره. به ازای هر نفر دو واحد به ظرفیت انبار اضافه می‌شه.')+['cottage','villa','barn'].map(k=>row(defs[k][1],defs[k][0]+' × '+fa(complete(k)),small(benefit(k)))).join('')+'<br>'+act('category:3','ساخت‌وساز مسکونی')
}
function flatDraw(o){
 const s=defs[o.k][2],[x,y]=pos(o);diamond(o.x+.04,o.y+.04,s-.08,'#fef4bdc9','#49714f',2);blit(defs[o.k][1],x-24*s,y-27*s,48*s,43*s)
}
function stopTool(){
 closeHand();
 seedMode=null;chopMode=false;$('#seeds').hidden=true;$('footer').hidden=!!ghost||!dock.hidden;requestDraw()
}
function openSeeds(k='harvest'){
 closeHand();const entering=seedMode===null;
 if(k!=='harvest'&&(!seeds.includes(k)||lvl()<defs[k][3]))return;
 hide();closeDock();flat=false;chopMode=false;seedMode=k;$('footer').hidden=true;
 $('#seeds').hidden=false;
 $('#seeds').innerHTML='<div class="seedTop"><strong>'+(k==='harvest'?'روی محصولات رسیده بکش':'روی زمین‌های خالی بکش · کاشت رایگان')+'</strong><button data-go="finishTool">تمام</button></div><div class="seedRow">'+['harvest',...seeds].map(v=>{
  const pick=v==='harvest',lock=!pick&&defs[v][3]>lvl(),n=pick?110:defs[v][7];
  return '<button class="'+(v===k?'chosen ':'')+(lock?'locked':'')+'" data-go="'+(lock?'tip:'+defs[v][3]:'brush:'+v)+'">'+icon(n)+'<span>'+(pick?'برداشت':goods[n][0])+'</span><small>'+(pick?'گروهی':lock?'سطح '+fa(defs[v][3]):fa(goods[n][4])+' دقیقه')+'</small></button>'
 }).join('')+'</div>';
 if(entering){
  const visibleCrops=state.objects.filter(o=>crop(o.k)).map(o=>screen(...pos(o))).filter(([x,y])=>x>=0&&x<=W&&y>=0&&y<=H);
  if(visibleCrops.length){
   const lowest=Math.max(...visibleCrops.map(p=>p[1]));
   const margin=$('#seeds').getBoundingClientRect().top-35;
   if(lowest>margin){cy+=Math.min(lowest-margin,H*.32)/z;constrain()}
  }
 }
 requestDraw()
}
function stroke(x,y){
 const d=drag,[u,v]=uniso(...fromScreen(x,y)),[a,b]=d.prev||[u,v];
 const steps=Math.max(1,Math.ceil(Math.hypot(u-a,v-b)*3));d.prev=[u,v];
 for(let l=1;l<=steps;l++){
  let o=at(Math.floor(a+(u-a)*l/steps),Math.floor(b+(v-b)*l/steps));
  if(!o||d.visited.has(o.id)||o.busy)continue;
  d.visited.add(o.id);
  if(seedMode==='harvest'){if(crop(o.k)&&ready(o)&&harvest(o))d.total++}
  else if(crop(o.k)&&!o.end&&seeds.includes(seedMode)&&lvl()>=defs[seedMode][3]){
   o.k=seedMode;o.end=now()+delay(o,defs[o.k][7])*1000;o.watered=false;record('sow');d.total++;tone(3);sync()
  }
 }
}
function beginChop(){
 hide();closeDock();seedMode=null;flat=false;chopMode=true;$('footer').hidden=true;
 $('#seeds').hidden=false;$('#seeds').innerHTML='<div class="seedTop">'+icon(26)+'<strong>درخت یا سنگ نشان‌دار رو لمس کن · هر بار ۳ سکه</strong><button data-go="finishTool">تمام</button></div>';requestDraw()
}
function clearWild(e){
 if(removed.has(e.index)||!adjacent(e.id)||state.land.includes(e.id))return;
 if(state.coins<3||used()+2>capacity()){toast(state.coins<3?'۳ سکه لازم داری.':'دو جای خالی در انبار لازم داری.');return}
 state.coins-=3;removed.add(e.index);state.cleared.push(e.index);
 const n=e.n===53?27:26;state.bag[n]=(state.bag[n]||0)+2;record('clear');toast('۲ '+goods[n][0]+' به انبار رفت.');tone(3);award(1);sync()
}
const villagers=['کاکا رضا','ننه گیلان','رعنا','عمو رحیم'];
function gemPanel(){return icon(85,'hero')+intro('تو '+fa(state.gems)+' الماس داری. با الماس می‌تونی جای بیشتری در کارگاه باز کنی یا انتظار رو تموم کنی. هر ۱۵ دقیقه یا کمتر، یک الماس هزینه داره.')+act('daily','جایزهٔ روزانه')+' '+alt('prizes','جایزه‌های جشن')}
const gemCost=o=>Math.max(1,Math.ceil(left(o.busy||o.end||o.queue[0]?.end)/900));
function speed(o){
 if(!o||ready(o)||!(o.busy||o.end)||!left(o.busy||o.end))return;
 const cost=gemCost(o);if(state.gems<cost)return;
 state.gems-=cost;
 if(o.busy){o.busy=now();tick()}
 else if(o.end)o.end=now();

 hide();tone(1);toast('زمان انتظار تموم شد.');requestDraw()
}
// Progress is earned through play. Each prize and each mission is granted only once per cycle.
const missions=[
 ['item0',0,'برنج برداشت کن',4,10],['sales',10,'سفارش تحویل بده',1,10],['item93',93,'گوجه بچین',4,10],
 ['sow',63,'قطعه بکار',3,10],['item3',3,'تخم‌مرغ بردار',2,10],['clear',26,'مانع پاک کن',3,10],
 ['build',28,'سازهٔ تازه بساز',2,15],['item0',0,'برنج برداشت کن',20,15],['harvest',9,'واحد محصول جمع کن',40,20],
 ['land',29,'منطقه بخر',1,20],['item1',1,'بادمجان برداشت کن',6,20],['item82',82,'شیر جمع کن',4,20],
 ['upgrade',28,'ارتقا رو تمام کن',1,20],['sales',10,'سفارش تحویل بده',12,25],['item7',7,'کته بپز و بردار',3,25],
 ['item6',6,'میرزاقاسمی بردار',2,25],['item2',2,'برگ چای بچین',8,25],['item99',99,'تخته بساز و بردار',3,25],
 ['ship',30,'کاروان رو تحویل بگیر',1,30],['item96',96,'باقلاقاتق بردار',2,30],['item83',83,'پنیر تولید و جمع کن',2,35],
 ['item19',19,'کلوچه بپز و بردار',2,35],['sales',10,'سفارش تحویل بده',35,40],['harvest',9,'واحد محصول جمع کن',220,40]
];
const prizes=[[10,30,1,80,2],[20,45,1,90,3],[40,65,2,110,3],[60,75,2,125,4],[90,100,3,155,4],[120,120,3,180,4],[160,155,4,220,5],[200,185,4,240,6],[250,220,5,280,6],[300,260,5,320,7],[360,300,6,365,8],[420,350,7,410,9],[500,440,9,500,12]];
function record(key,value=1){initFestival();let e=state.event;e.log[key]=(e.log[key]||0)+value}
function missionReady(i){let e=state.event;return (e.log[missions[i][0]]||0)>=missions[i][3]&&!e.earned.includes(i)}
function eligible(i,type){
 let e=state.event;return (type==='free'||type==='gold'&&e.gold)&&e.score>=prizes[i][0]&&!e.claimed.includes(type+i)
}
function claimMission(i){
 if(initFestival()||!missionReady(i)){render();return}
 let e=state.event;e.score+=missions[i][4];e.earned.push(i);tone(2);render()
}
function claimPrize(i,type){
 if(initFestival()||!eligible(i,type)){render();return}
 const p=prizes[i],start=type==='free'?1:3;
 state.coins+=p[start];state.gems+=p[start+1];state.event.claimed.push(type+i);tone(2);render()
}
function unlockGold(){
 if(initFestival()||state.event.gold||state.coins<450){render();return}
 state.coins-=450;state.event.gold=true;tone(2);render()
}
function remaining(){
 let t=left(state.event.until),days=Math.floor(t/86400);
 return (days?fa(days)+' روز و ':'')+clock(t%86400)
}
function updateEventClock(){if($('#eventClock'))$('#eventClock').textContent=remaining()}
function eventPanel(tab){
 const e=state.event,pr=tab==='prizes';
 const header='<div class="eTabs">'+['festival','prizes'].map((t,j)=>'<button data-go="'+t+'" class="'+(tab===t?'current':'')+'">'+icon(j?101:10)+(j?'جایزه‌ها':'مأموریت‌ها')+'</button>').join('')+'<span class="points">'+icon(84)+' '+fa(e.score)+'</span><small id="eventClock" data-end="'+e.until+'">'+remaining()+'</small></div>';
 if(!pr)return header+'<div class="missions">'+missions.map(([key,pic,text,total,points],i)=>{
  let v=Math.min(e.log[key]||0,total),done=e.earned.includes(i);
  return '<article class="'+(done?'complete':'')+'">'+icon(pic)+'<strong>'+fa(total)+' '+text+'</strong><span class="meter"><em style="width:'+v/total*100+'%"></em><b dir="ltr">'+fa(v)+' / '+fa(total)+'</b></span>'+act('mission:'+i,done?'گرفتی':'+'+fa(points)+icon(84),!missionReady(i))+'</article>'
 }).join('')+'</div>';
 function rewardCard(p,i,type){
  let j=type==='gold'?3:1;
  return '<div class="gift '+type+'"><div>'+coin(p[j])+' '+fa(p[j+1])+icon(85)+'</div>'+act('prize:'+i+':'+type,e.claimed.includes(type+i)?'گرفتی':eligible(i,type)?'دریافت':'قفل',!eligible(i,type))+'</div>'
 }
 return header+'<div class="tracks"><aside><strong>طلایی</strong>'+(e.gold?'فعال':act('gold','فعال‌سازی '+coin(450),state.coins<450))+'<span>نشان</span><strong>رایگان</strong></aside><div class="rail">'+prizes.map((p,i)=>'<div>'+rewardCard(p,i,'gold')+'<b class="'+(e.score>=p[0]?'passed':'')+'">'+fa(p[0])+icon(84)+'</b>'+rewardCard(p,i,'free')+'</div>').join('')+'</div></div><div class="footnote">هر ۱۴ روز جشن تازه شروع می‌شه. مسیر طلایی برای همین دوره با سکهٔ بازی فعال می‌شه. جایزه‌ها رو قبل از پایان جشن بگیر.</div>'
}
function townHUD(){
 const e=state.event;$('#gems').textContent=fa(state.gems);$('#stock').textContent=fa(used())+' / '+fa(capacity());$('#population').textContent=fa(people());
 $('#season em').textContent=fa(e.score)+' / ۵۰۰';
 $('#season b').hidden=!(missions.some((_,i)=>missionReady(i))||prizes.some((_,i)=>eligible(i,'gold')||eligible(i,'free')));
 $('#stock').classList.toggle('full',used()>=capacity());
}
function modelVillage(){
 const s=fresh();
 Object.assign(s,{objects:[],uid:0,coins:3840,xp:2020,gems:16,orders:[8,5,4],land:[6,7,11,12],harvest:42,builds:61,sales:14,cleared:[],bag:{0:14,1:6,2:4,3:8,4:7,7:2,16:4,82:12,97:2,114:9,115:9,116:8,117:4,93:5,94:6,95:5}});
 function add(k,x,y,wait=0){
  s.objects.push({id:++s.uid,k,x,y,rank:1,queue:[],end:produces(k)&&wait>=0?now()+wait*1000:0})
 }
 for(let x=10;x<24;x++)add('path',x,16);
 for(let y=10;y<=22;y++)if(y!==16)add('path',16,y);
 for(let x=17;x<24;x++)add('path',x,13);
 for(let x=11;x<16;x++)add('path',x,13);
 for(let y=13;y<=22;y++)if(y!==16)add('path',10,y);
 add('home',13,14);add('market',11,14);add('tree',15,14);add('flower',15,15);
 add('dryer',10,11);add('saw',12,11);add('oven',14,11);add('villa',17,11);add('villa',19,11);
 add('cafe',17,14);add('dairy',19,14);add('kitchen',21,14);add('well',23,14);
 add('mill',8,14);add('pond',9,13);
 for(let x=17;x<=22;x++)for(let y=17;y<=21;y++){
  const k=['rice','tomato','rice','bean','eggplant'][y-17];
  add(k,x,y,y===19?-1:y===18&&x>20?220:y===21&&x<20?400:0)
 }
 for(let x=17;x<=22;x++){add('flower',x,22);add('path',x,23)}
 for(let y=17;y<23;y++)add('path',23,y);
 for(let x=11;x<=15;x++){
  add('cow',x,17,x===15?520:x<13?-1:0);
  add('goat',x,18,x===15?720:x<13?-1:0);
  add('path',x,19);
 }
 add('coop',11,20);add('coop',13,20,-1);add('hive',15,20,850);add('hive',15,21,0);
 for(let y=17;y<=22;y++)add(y===19?'flower':'cottage',9,y);
 for(let x=11;x<16;x++)add(x===15?'pink':'cottage',x,22);
 for(let y=10;y<=12;y++)for(let x=21;x<24;x++)add(y===10?'orange':'cottage',x,y,520);
 for(let y=8;y<10;y++)for(let x=12;x<18;x++)add('tea',x,y,180+x);
 for(let x=12;x<16;x++)add('orange',x,10,380);
 add('barn',11,10);add('barn',10,10);add('barn',23,15);
 add('pink',17,10);add('pink',20,10);add('tree',9,12);add('flower',8,13);
 add('loom',8,10);add('tree',11,23);add('pink',14,23);add('pond',9,23);add('well',15,23);
 return s
}
const mainSave=state;
let demo=false,practice=null;
function resetView(){
 if(demo)focus(...iso(16.5,16.5),clamp(Math.min(W/1630,H/985),.35,1.3));
 else focus()
}
function switchVillage(){
 save();hide();stopTool();endPlacement();closeDock();flat=false;
 demo=!demo;key=demo?'gilehja-trial-4':'gilehja-bazaar-4';
 if(demo&&!practice){
  try{practice=JSON.parse(localStorage.getItem(key))}catch{}
  if(!practice?.objects)practice=modelVillage()
 }
 state=demo?practice:mainSave;initFour();
 removed.clear();for(const id of state.cleared)removed.add(id);
 $('#player span').textContent=demo?'آزمایشی':'گیله‌جا';
 tick();hudVersion='';resetView();sync();toast(demo?'روستای آزمایشی · برگشت از منوی ؟':'به گیله‌جا برگشتی.')
}

// Server-free time model. Persist absolute dates, including departures and the active job.
const capIn=o=>Math.min(6,1+o.rank+(o.extraIn||0)),capOut=o=>2+(o.extraOut||0);
const waiting=v=>!v.depart&&now()>=v.arrive;
let handId=0,pulling=null,selected=0,shopStamp='',handStamp='',visitStamp='',motionFrame=0;
function initFour(){
 state.daily??={next:0,day:0};
 if(!state.visits){
  state.visits=state.orders.slice(0,2).map((order,i)=>({order,face:i,arrive:now()+(i?22500:-4000)}));
  state.bag[114]??=4
 }
 for(const o of state.objects)if(workshop(o.k)){
  if(!o.tray){o.tray=[];o.extraOut=Math.max(0,o.queue.length-2);for(let i=1;i<o.queue.length;i++)o.queue[i].end=0}
 }
}
function settle(o){
 o.tray??=[];let changed=false,base=now();
 while(o.queue.length&&o.tray.length<capOut(o)){
  const q=o.queue[0];
  if(!q.end){q.end=base+delay(o,q.n)*1000;changed=true}
  if(q.end>now())break;
  base=q.end;o.tray.push(q.n);o.queue.shift();changed=true
 }
 return changed
}
function takeTray(o,j){
 if(!o.tray||o.tray[j]==null)return;
 if(used()>=capacity()){shopNote('انبار پُره. اول یک محصول بفروش.');return}
 const [n]=o.tray.splice(j,1);state.bag[n]=(state.bag[n]||0)+1;
 state.harvest++;record('item'+n);record('harvest');award(9);settle(o);tone(1);sync();return true
}
const recipesOf=o=>Object.keys(goods).map(Number).filter(n=>goods[n][3]===o.k&&goods[n][5]).sort((a,b)=>goods[a][2]-goods[b][2]||Number(b===97)-Number(a===97)||goods[a][4]-goods[b][4]);
function openShop(o){
 if(!o||o.busy||!workshop(o.k))return;
 settle(o);selected=recipesOf(o)[0];show('shop:'+o.id)
}
function nextShop(id,step){
 const shops=state.objects.filter(o=>workshop(o.k)&&!o.busy);
 openShop(shops[(shops.findIndex(o=>o.id===id)+step+shops.length)%shops.length])
}
function chooseRecipe(i,n){
 if(!recipesOf(find(i)).includes(n))return;
 selected=n;render()
}
function canProduce(o,n){
 if(!o||o.busy||!workshop(o.k)||goods[n]?.[3]!==o.k)return 'این محصول اینجا تولید نمی‌شه.';
 if(lvl()<goods[n][2])return 'در سطح '+fa(goods[n][2])+' باز می‌شه.';
 if(o.queue.length>=capIn(o))return 'ردیف تولید پُره. دکمهٔ + برای اضافه کردن جاست.';
 if(!enough(goods[n][5]))return 'مواد کافی نداری. '+Object.entries(goods[n][5]).filter(([m,q])=>(state.bag[m]||0)<q).map(([m,q])=>fa(q-(state.bag[m]||0))+' '+goods[m][0]).join(' و ')+' کم داری.';
 return ''
}
function shopNote(t){const note=$('#shopNote');if(note){note.textContent=t;note.classList.add('warn')}else toast(t)}
function enqueue(o,n){
 settle(o);const err=canProduce(o,n);
 if(err){shopNote(err);return}
 take(goods[n][5]);o.queue.push({n,end:0});settle(o);tone(3);sync();render()
}
const slotCost=(o,t)=>2+2*(t==='in'?o.extraIn||0:o.extraOut||0);
function extend(o,t){
 const input=t==='in',cost=slotCost(o,t);
 if(!workshop(o.k)||state.gems<cost||(input?capIn(o)>=6:capOut(o)>=6))return;
 state.gems-=cost;let field=input?'extraIn':'extraOut';o[field]=(o[field]||0)+1;
 settle(o);render();tone(2)
}
function finishWork(o){
 if(settle(o)){render();return}
 if(!o.queue[0]?.end||state.gems<gemCost(o))return;
 state.gems-=gemCost(o);o.queue[0].end=now();settle(o);tone(2);render()
}
const signature=o=>[o.tray?.join(','),o.queue.map(q=>q.n+':'+q.end).join(','),gemCost(o),state.gems].join('|');
function shopView(o){
 settle(o);const all=recipesOf(o);
 if(!all.includes(selected))selected=all[0];
 shopStamp=signature(o);
 const [name,,,k,,req]=goods[selected],running=o.queue[0]?.end,err=canProduce(o,selected),cost=gemCost(o);
 const plus=(t,cap)=>cap>=6?'':'<button class="cell expand" data-go="slot:'+o.id+':'+t+'" aria-label="افزایش ظرفیت '+(t==='in'?'تولید':'آماده')+'" '+(state.gems<slotCost(o,t)?'disabled':'')+'><strong>+</strong><span>'+fa(slotCost(o,t))+icon(85)+'</span></button>';
 const upper=Array.from({length:capOut(o)},(_,i)=>o.tray[i]!=null?'<button class="cell finished" data-go="takeReady:'+o.id+':'+i+'" title="'+goods[o.tray[i]][0]+'">'+icon(o.tray[i])+'<b>✓</b></button>':'<div class="cell vacancy">·</div>').join('');
 const lower=Array.from({length:capIn(o)},(_,i)=>o.queue[i]?'<div class="cell occupied '+(!i&&running?'processing':'')+'" title="'+goods[o.queue[i].n][0]+'">'+icon(o.queue[i].n)+'<small>'+(!i&&running?'در حال تولید':'در انتظار')+'</small></div>':'<button data-drop="yes" data-go="put:'+o.id+'" class="cell vacant" aria-label="افزودن به صف">↓</button>').join('');
 const queueStatus=running?'<button class="timePay" data-go="fast:'+o.id+'" '+(state.gems<cost?'disabled':'')+'>'+countdown(running)+' <span>اتمام فوری '+fa(cost)+icon(85)+'</span></button>':o.tray.length===capOut(o)?'<b class="notice">ردیف بالا پُره. یک محصول بردار.</b>':'<span>کارت رو توی مربع پایین بذار</span>';
 return '<div class="shopHead"><button data-go="workNext:'+o.id+':-1" aria-label="کارگاه قبلی">›</button>'+icon(defs[o.k][1])+'<div><strong>'+defs[o.k][0]+'</strong>'+small('رتبهٔ '+fa(o.rank))+'</div><div class="wallet">'+fa(state.gems)+icon(85)+'</div>'+alt('object:'+o.id,'مدیریت')+'<button data-go="workNext:'+o.id+':1" aria-label="کارگاه بعدی">‹</button></div>'+
 '<section class="shopFloor"><div class="shopLine"><label>آماده<small>برای دریافت بزن</small></label><div class="cells">'+upper+plus('out',capOut(o))+'</div></div>'+
 '<div class="statusLine">'+queueStatus+'</div><div class="shopLine"><label>تولید<small>به ترتیب صف</small></label><div class="cells" id="dropLine">'+lower+plus('in',capIn(o))+'</div></div></section>'+
 '<div class="choiceInfo"><div><strong>'+name+'</strong>'+small(time(delay(o,selected)))+'</div><div class="materials">'+Object.entries(req).map(([m,q])=>'<button class="material '+((state.bag[m]||0)<q?'missing':'')+'" data-drag="'+selected+'" title="'+goods[m][0]+'">'+icon(+m)+'<span>'+goods[m][0]+'<bdi dir="ltr">'+fa(state.bag[m]||0)+' / '+fa(q)+'</bdi></span></button>').join('')+'</div></div>'+
 '<div id="shopNote" class="'+(err?'warn':'')+'">'+(err||'محصول یا موادش رو بکش بالا، یا روی مربع خالی بزن.')+'</div>'+
 '<div class="recipeCards">'+all.map(n=>'<button data-drag="'+n+'" class="recipe '+(n===selected?'chosen ':'')+(lvl()<goods[n][2]?'locked':'')+'">'+icon(n)+'<span>'+goods[n][0]+'</span><small>'+(lvl()<goods[n][2]?'سطح '+fa(goods[n][2]):fa(goods[n][4])+' دقیقه')+'</small></button>').join('')+'</div>'
}
// Livestock and crops use targeted tools, with one debit per enclosure crossed.
function handInfo(o){
 if(crop(o.k))return {pic:110,title:'داس',hint:'روی ردیف محصول رسیده بکش',kind:'crop'};
 const k=livestock[o.k];
 if(!o.end)return {pic:k.feed,title:goods[k.feed][0]+' × '+fa(state.bag[k.feed]||0),hint:'یک واحد خوراک روی هر '+({cow:'گاو',goat:'بز',coop:'مرغدانی'}[o.k])+' بکش · '+time(delay(o,defs[o.k][7])),kind:'feed'};
 if(ready(o))return {pic:k.tool,title:k.label,hint:k.action,kind:'take'};
 return {pic:defs[o.k][7],title:goods[defs[o.k][7]][0],hint:'تا آماده شدن محصول',kind:'time'}
}
function closeHand(){
 handId=0;$('#hand').hidden=true
}
function openHand(o){
 if(!o||o.busy)return;
 hide();closeDock();stopTool();flat=false;handId=o.id;
 const box=$('#hand');box.hidden=false;drawHand(o);
 let [x,y]=screen(...pos(o)),bottom=box.getBoundingClientRect().top-50;
 if(y>bottom){cy+=(y-bottom)/z;constrain()}
 requestDraw()
}
function handKey(o){return [o.id,o.end,ready(o),state.bag[livestock[o.k]?.feed],gemCost(o),state.gems].join('|')}
function drawHand(o){
 const a=handInfo(o),timed=a.kind==='time',cost=gemCost(o);
 handStamp=handKey(o);
 $('#hand').innerHTML='<button data-go="unhand" class="handClose" aria-label="بستن ابزار">×</button>'+
 '<div class="toolCopy"><b>'+a.title+'</b><small>'+a.hint+'</small></div>'+
 (timed?'<button data-go="handSpeed:'+o.id+'" class="timePay" '+(state.gems<cost?'disabled':'')+'>'+countdown(o.end)+'<span>اتمام فوری '+fa(cost)+icon(85)+'</span></button>':'<button class="toolDisc" data-hand="'+o.id+'" title="'+a.hint+'">'+icon(a.pic)+'</button>')+
 '<button class="handAdmin" data-go="object:'+o.id+'">مدیریت</button>'
}
function handTarget(px,py,type){
 const [x,y]=fromScreen(px,py),[u,v]=uniso(x,y),direct=at(Math.floor(u),Math.floor(v));
 const fits=o=>o&&!o.busy&&(type.kind==='crop'?crop(o.k):o.k===type.k);
 if(fits(direct))return direct;
 const label=badges.find(b=>fits(b.o)&&Math.hypot(b.sx-px,b.sy-py)<18);
 if(label)return label.o;
 if(type.kind!=='crop')return [...hits].reverse().find(h=>fits(h.o)&&Math.abs(x-h.x)<h.w*.35&&y>h.top&&y<=h.y)?.o
}
function applyHand(o,d){
 if(!o||d.touched.has(o.id)||o.busy)return;
 d.touched.add(o.id);
 if(d.kind==='feed'){
  if(o.end)return;
  const n=livestock[o.k].feed;if(!state.bag[n]){d.error='خوراک تموم شده. '+goods[n][0]+' بکار.';return}
  state.bag[n]--;o.end=now()+delay(o,defs[o.k][7])*1000;tone(3);sync()
 }else{
  if(!ready(o))return;
  if(!harvest(o)){d.error='انبار جا نداره.';return}
 }
 d.total++
}
function toolStroke(d,x,y){
 const [a,b]=d.last||[x,y];const len=Math.max(1,Math.ceil(Math.hypot(x-a,y-b)/Math.max(4,z*13)));
 const bar=$('#hand').getBoundingClientRect();
 for(let j=1;j<=len;j++){
  const px=a+(x-a)*j/len,py=b+(y-b)*j/len;
  if(py>=bar.top&&px>=bar.left&&px<=bar.right)continue;
  if(!d.started)continue;
  const target=handTarget(px,py,d);
  if(!d.touched.size&&target!==d.o)continue;
  applyHand(target,d)
 }
 d.last=[x,y]
}
function beginPull(e){
 const source=e.target.closest('[data-hand],[data-drag]');
 if(!booted||portrait()||!source||e.button>0||pulling)return;
 e.preventDefault();e.stopPropagation();
 const o=source.dataset.hand?find(+source.dataset.hand):find(+active.split(':')[1]);
 const spec=source.dataset.hand?handInfo(o):{kind:'recipe',pic:+source.dataset.drag};
 const float=document.createElement('span');float.className='floatingItem';float.hidden=true;float.innerHTML=icon(spec.pic);(dialog.open?dialog:document.body).append(float);
 pulling={...spec,k:o.k,o,x:e.clientX,y:e.clientY,id:e.pointerId,float,total:0,touched:new Set(),source};
 source.setPointerCapture(e.pointerId)
}
function movePull(e){
 const d=pulling;if(!d||d.id!==e.pointerId)return;e.preventDefault();e.stopPropagation();
 const x=e.clientX,y=e.clientY;
 if(Math.hypot(d.x-x,d.y-y)>5)d.started=true;
 if(!d.started)return;
 d.float.hidden=false;d.float.style.left=x+'px';d.float.style.top=y+'px';
 if(d.kind==='recipe'){
  const t=document.elementFromPoint(x,y)?.closest('[data-drop]');
  document.querySelectorAll('.vacant').forEach(el=>el.classList.toggle('aim',t===el))
 }else toolStroke(d,x,y)
}
function endPull(e){
 const d=pulling;if(!d||d.id!==e.pointerId)return;
 pulling=null;lastTouch=performance.now();e.preventDefault();e.stopPropagation();d.float.remove();
 document.querySelectorAll('.aim').forEach(el=>el.classList.remove('aim'));
 if(e.type==='pointercancel'){if(d.kind!=='recipe'&&handId)drawHand(d.o);return}
 if(d.kind==='recipe'){
  if(!dialog.open||active!=='shop:'+d.o.id)return;
  const t=document.elementFromPoint(e.clientX,e.clientY)?.closest('[data-drop]');
  selected=d.pic;
  if(d.started&&t){if(canProduce(d.o,selected))render();else enqueue(d.o,selected)}
  else render()
 }else{
  if(d.started){toolStroke(d,e.clientX,e.clientY);if(!d.touched.size)applyHand(handTarget(e.clientX,e.clientY,d),d)}else applyHand(d.o,d);
  if(d.total){tone(1);toast(d.kind==='feed'?fa(d.total)+' جایگاه خوراک گرفت.':fa(d.total)+' برداشت انجام شد.')}
  else if(!d.error)toast('ابزار رو روی هدف آماده بکش.');
  if(d.error)toast(d.error);
  if(d.kind==='crop'&&!ready(d.o))closeHand();else drawHand(d.o);
  sync()
 }
}
for(const [k,f] of [['pointerdown',beginPull],['pointermove',movePull],['pointerup',endPull],['pointercancel',endPull]])document.addEventListener(k,f,true)
// Each visitor follows connected paving. A served or dismissed visitor leaves before their replacement travels in.
const walkMS=2800;
function visitTick(){
 let change=false;
 for(const v of state.visits){
  if(v.depart&&now()>=v.arrive-walkMS){
   const choices=jobs.map((j,i)=>i).filter(i=>orderLevel(jobs[i][1])<=lvl()&&!state.visits.some(v=>v.order===i));
   v.order=choices[Math.floor(Math.random()*choices.length)];
   const faces=Array.from({length:4},(_,i)=>i).filter(f=>!state.visits.some(t=>t.face===f));
   v.face=faces[Math.floor(Math.random()*faces.length)];v.depart=0;change=true
  }
 }
 return change
}
function leave(i,sale){
 const v=state.visits[i];if(!v||!waiting(v))return;
 const [buyer,req]=jobs[v.order];
 if(sale&&!enough(req))return;
 if(sale){
  take(req);state.coins+=reward(req);state.sales++;record('sales');
  award(12+orderLevel(req)*2);tone(2)
 }
 v.depart=now();v.arrive=v.depart+(sale?18000:30000);
 const other=state.visits[1-i];
 if(other.arrive>now()&&Math.abs(v.arrive-other.arrive)<6000)v.arrive=other.arrive+7000;
 hide();toast(sale?'سفارش '+buyer+' تحویل شد. '+fa(reward(req))+' سکه گرفتی.':'سفارش رد شد. چیزی از انبار کم نشد.');requestDraw()
}
function journey(id){
 const roads=state.objects.filter(o=>o.k==='path');
 const first=roads[demo?[2,9][id]:[0,4][id]]||roads[id]||roads[0]||state.objects.find(o=>o.k==='market');
 let path=[first];
 for(let j=0;j<4;j++){
  const prev=path.at(-1),next=roads.find(o=>!path.includes(o)&&Math.abs(o.x-prev.x)+Math.abs(o.y-prev.y)===1);
  if(!next)break;path.push(next)
 }
 return path.map(o=>pos(o))
}
function visitorPhase(v){return v.depart?(now()-v.depart<walkMS?'out':'away'):now()<v.arrive-walkMS?'away':now()<v.arrive?'in':'here'}
function drawCustomers(){
 state.visits.forEach((v,id)=>{
  const phase=visitorPhase(v);if(phase==='away')return;
  const walking=phase!=='here',road=journey(id);
  const a=phase==='out'?now()-v.depart:phase==='in'?v.arrive-now():0;
  const f=clamp(a/walkMS,0,1),t=f*(road.length-1),j=Math.floor(t),u=t-j,[x0,y0]=road[j],[x1,y1]=road[j+1]||road[j];
  const [x,y]=screen(x0+(x1-x0)*u,y0+(y1-y0)*u);
  const h=clamp(67*z,35,86),r=clamp(18*z,13,22);
  const foot=y+h*.15-(walking?Math.abs(Math.sin(t*5))*h*.055:0);
  ctx.save();ctx.globalAlpha=Math.min(1,(1-f)*5);
  shadow(x,y+h*.15,h*.32,h*.09);
  blit(70+v.face,x-h/2,foot-h,h,h);ctx.restore();
  if(walking){
   if(!motionFrame)motionFrame=setTimeout(()=>{motionFrame=0;requestDraw()},55);
   return
  }
  const req=jobs[v.order][1],ok=enough(req),pic=+Object.keys(req)[0],by=foot-h-r;
  ctx.save();ctx.translate(x,by);ctx.fillStyle=ok?'#e1ffdc':'#fff8df';ctx.strokeStyle=ok?'#179853':'#ac4829';ctx.lineWidth=2.2;
  ctx.beginPath();ctx.roundRect(-r*1.14,-r,r*2.28,r*2,r*.76);ctx.fill();ctx.stroke();
  ctx.beginPath();ctx.moveTo(-5,r);ctx.lineTo(0,r+6);ctx.lineTo(5,r);ctx.fill();
  blit(pic,-r*.77,-r*.77,r*1.54);
  if(ok){ctx.fillStyle='#129453';ctx.beginPath();ctx.arc(r*.87,-r*.76,r*.48,0,Math.PI*2);ctx.fill();ctx.fillStyle='#fff';ctx.font='bold '+r*.72+'px Arial';ctx.textAlign='center';ctx.fillText('✓',r*.87,-r*.54)}
  ctx.restore();customerHits.push({id,x,y:by,r:Math.max(14,r*1.12),h:h*.55+r})
 })
}
function marketView(){
 return intro('روی مشتری بزن تا سفارش رو ببینی یا رد کنی.')+state.visits.map((v,i)=>{
  if(!waiting(v))return row(70+v.face,visitorPhase(v)==='out'?'در حال رفتن':'در راه بازار',small('مشتری بعدی تا '+countdown(v.arrive)));
  const [name,req]=jobs[v.order];
  return row(70+v.face,name,loot(req),act('customer:'+i,enough(req)?'تحویل':'بررسی'))
 }).join('')+'<div class="spaced">'+alt('bag','انبار و فروش')+' '+alt('cart','کاروان')+'</div>'
}
function customerPanel(i){
 const v=state.visits[i];if(!waiting(v))return marketView();
 const [where,req]=jobs[v.order];
 return '<div class="trade"><div class="person">'+icon(70+v.face)+'<strong>'+villagers[v.face]+'</strong></div><div><h3>'+where+'</h3>'+intro(['برای بازار امروز اینا رو آماده می‌کنی؟','مهمون دارم، سفارشم حاضره؟','تا قبل از راه افتادن کاروان منتظرم.','برای سفرهٔ فردا اینا رو می‌خوام.'][v.face])+loot(req)+'<p class="tip">'+fa(12+orderLevel(req)*2)+' امتیاز و '+coin(reward(req))+'</p>'+act('deliver:'+i,'فروش',!enough(req))+' '+alt('swap:'+i,'رد سفارش')+'</div></div><div class="navigate">'+alt('orders','همهٔ سفارش‌ها')+(waiting(state.visits[1-i])?alt('customer:'+(1-i),'مشتری بعدی'):'')+'</div>'
}
const dailyGems=[1,1,1,2,2,3,5];
function dailyView(){
 const d=state.daily,wait=left(d.next);
 return '<div class="dailyGrid">'+dailyGems.map((q,j)=>'<div class="'+(j===d.day?'today':'')+'">'+small('روز '+fa(j+1))+icon(85)+'<b>'+fa(q)+' الماس</b>'+(j<d.day?'✓':'')+'</div>').join('')+'</div>'+intro(wait?'تا جایزهٔ بعدی '+countdown(d.next):'هر ۲۴ ساعت می‌تونی یک جایزه بگیری.')+act('dailyClaim','دریافت '+fa(dailyGems[d.day])+icon(85),!!wait)+' '+alt('festival','جشن شالیزار')
}
function claimDay(){
 const d=state.daily;if(left(d.next))return;
 state.gems+=dailyGems[d.day];d.day=(d.day+1)%dailyGems.length;d.next=now()+86400000;tone(2);render()
}
function upcoming(){
 const l=lvl();if(l===10)return '';
 const progress=(state.xp-levels[l-1])/(levels[l]-levels[l-1])*100;
 const entries=[...Object.values(defs).filter(v=>v[3]===l+1).map(v=>[v[1],v[0]]),...Object.entries(goods).filter(([i,v])=>v[2]===l+1&&v[5]).map(([i,v])=>[+i,v[0]])];
 return '<div class="progress"><div style="width:'+progress+'%"></div></div><div class="upcoming">'+entries.map(([p,n])=>'<span>'+icon(p)+n+'</span>').join('')+'</div>'
}
function updateDetails(){
 const curr=state.visits.map(visitorPhase).join();
 if(curr!==visitStamp){visitStamp=curr;requestDraw();if(dialog.open&&active==='orders')render()}
 if(pulling)return;
 if(active.startsWith('shop:')&&dialog.open){
  const o=find(+active.split(':')[1]);
  if(signature(o)!==shopStamp)render()
 }
 if(handId){
  const o=find(handId);
  if(!o)closeHand();else{
   if(handKey(o)!==handStamp)drawHand(o);
   const ct=$('#hand [data-until]');if(ct)ct.textContent=clock(left(o.end))
  }
 }
}

start()
