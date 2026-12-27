'use strict';
const $=s=>document.querySelector(s), fa=n=>n.toLocaleString('fa-IR'), clamp=(v,l,h)=>Math.max(l,Math.min(v,h));
const img=[...$('#assets').children],canvas=$('#world'),dialog=$('#panel');
let ctx=canvas.getContext('2d',{alpha:false});
let key=cloud.playerKey;const now=()=>Date.now(),left=t=>Math.max(0,Math.ceil(((t||0)-now())/1000));
function time(s){
 if(s>=3600)return fa(Math.floor(s/3600))+' ساعت'+(s%3600>=60?' و '+fa(Math.floor(s%3600/60))+' دقیقه':'');
 if(s>=60)return fa(Math.floor(s/60))+' دقیقه'+(s%60?' و '+fa(s%60)+' ثانیه':'');
 return fa(s)+' ثانیه'
}
function clock(s){return [Math.floor(s/3600),Math.floor(s%3600/60),s%60].slice(s>=3600?0:1).map(n=>fa(n).padStart(2,'۰')).join(':')}
const icon=(n,cls='')=>'<i aria-hidden="true" class="art a'+n+' '+cls+'"></i>', coin=n=>fa(n)+icon(8);
const produceArt=[127,126,128,136,129,130,131,132,133,134,135,138,139,140,141,142];
// Map the persistent inventory IDs to the two matching 5 × 5 atlases.
const harvestIcons=[114,0,93,115,1,116,94,126,2,95,132,131,4,133,138,134,3,82,117,24,26,27,99,127,128];
const pantryIcons=[5,6,7,16,17,18,19,20,21,22,23,25,83,96,97,98,100,118,119,121,125,129,130,135,136];
const gilanIcons=[19,22,100,172,18,177,42,13,186];
const sprite=n=>gilanIcons.includes(+n)?[14,gilanIcons.indexOf(+n),3,3]:n>=170?[13,n-170,4,4]:harvestIcons.includes(+n)?[11,harvestIcons.indexOf(+n),5,5]:pantryIcons.includes(+n)?[12,pantryIcons.indexOf(+n),5,5]:n>=150?[10,n-150,4,3]:produceArt.includes(n)?[9,produceArt.indexOf(n),4,4]:n>=110?[8,n-110,4,4]:n>=90?[7,n-90,3,4]:n>=70?[6,n-70,4,4]:n<16?[0,n,4,4]:n<32?[1,n-16,4,4]:n<49?[2,n-40,3,3]:n<60?[3,n-50,3,3]:[4,n-60,2,3];
const skin=document.createElement('style');document.head.append(skin);
img.forEach((a,i)=>document.documentElement.style.setProperty('--sheet'+i,'url("'+a.src+'")'));
for(const n of [...Array(126).keys(),...produceArt,...Array.from({length:12},(_,i)=>150+i),...Array.from({length:17},(_,i)=>170+i)]){
 if(n>101&&n<110||n>65&&n<70||n>85&&n<90||n>=32&&n<40||n===49||n===59)continue;
 let [i,p,c,r]=sprite(n);
 skin.textContent+='i.a'+n+'{background-image:var(--sheet'+i+');background-size:'+c*100+'% '+r*100+'%;background-position:'+p%(c)/(c-1)*100+'% '+Math.floor(p/c)/(r-1)*100+'%}';
}
// Small inventory drawings shared by the map, the factory, and the warehouse.
const emblems={
 191:'<path d="M37 24Q22 17 4 54Q3 59 10 58Q52 53 44 31Z" fill="#62737d" stroke="#313e4b" stroke-width="2"/><path d="M37 23Q23 19 6 54L39 35Z" fill="#cfdae2"/><path d="M7 54L43 31L24 45Z" fill="#fff"/><path d="M27 37l11-9-3-7 12-10" fill="none" stroke="#3b4954" stroke-width="5"/><path d="M37 17L52 3Q58 0 62 10L45 25Q39 28 37 17" fill="#197568" stroke="#1b4142" stroke-width="2"/><path stroke="#74e6c6" stroke-width="3" d="M41 17L54 6"/>',
 192:'<g stroke="#99480d" stroke-width="2" fill="#fac248"><path d="M17 7h15l8 13-8 13H17L9 20Z M40 20h15l8 13-8 13H40l-8-13Z M17 33h15l8 13-8 13H17L9 46Z"/><path fill="#cf6806" d="M19 11h11l5 9-5 9H19l-5-9Zm23 13h11l5 9-5 9H42l-5-9ZM19 37h11l5 9-5 9H19l-5-9Z"/></g><path fill="#fff1a7" d="M15 20l5-8h10l-8 3Zm24 13 4-8h10l-8 4Zm-24 13 5-8h10l-8 3Z"/>',
 190:'<path d="M9 10Q32-4 55 10V47L46 55H18L9 47Z" fill="#213d4a" stroke="#132334" stroke-width="2"/><rect x="12" y="12" width="40" height="22" rx="4" fill="#65c5bc"/><path fill="#123046" d="M15 15h15v14H15zm19 0h15v14H34z"/><path fill="#ef7541" d="m9 31 23 7 23-7v14H9Z"/><g fill="#ffdd86"><circle cx="18" cy="39" r="4"/><circle cx="46" cy="39" r="4"/><rect x="25" y="6" width="14" height="4" rx="2"/></g><path stroke="#28303a" stroke-width="4" d="M21 51 9 62M43 51l12 11M14 58h36"/>',
 187:'<g transform="rotate(-39 32 32)"><path fill="#404556" d="M27 12h10l-2 36-3 13-4-13Z"/><path fill="#bacad8" d="M29 12h5l-2 44-2-9Z"/><ellipse cx="32" cy="12" rx="17" ry="9" fill="#394554"/><ellipse cx="32" cy="9" rx="17" ry="8" fill="#d2e0e6" stroke="#525664"/><ellipse cx="31" cy="10" rx="14" ry="6" fill="#95aab6"/><path d="M20 8Q31 1 43 7" fill="none" stroke="#fff" stroke-width="2"/></g>',
 188:'<path fill="#9e5429" stroke="#62361f" d="M5 18 32 6l27 12v28L32 60 5 46Z"/><path fill="#633117" d="M32 59V31l26-12v26Z"/><path fill="#48200f" d="M6 18 32 7l26 11-26 12Z"/><g stroke="#edb76c" stroke-width="3" fill="none"><path d="M6 18 32 7l26 11-26 12L6 18v27l26 13 26-13V18M32 58V30M19 24l25-12M19 12l26 12M6 27l26 13 26-13M6 36l26 13 26-13M18 24v27m27-27v27"/></g>',
 189:'<path fill="#87351d" d="M3 33 42 13l19 9v14L22 57 3 48Z"/><path fill="#dd7045" d="M22 42 61 22v13L22 56Z"/><path fill="#ffb479" d="M3 33 42 13l19 9-39 21Z"/><path d="M5 33l17 9 37-19" stroke="#ffe0af" stroke-width="2" fill="none"/>',
 137:'<path fill="#81472d" d="M1 34L32 16L63 34V41L32 59L1 41Z"/><path fill="#e1ae67" d="M1 34L32 16L63 34L32 52Z"/><path fill="#865031" d="M7 34L32 20L57 34L32 48Z"/><path fill="#66371c" d="M12 35L33 23L52 34L31 46Z"/><path d="M32 36Q30 18 42 13M32 35Q32 24 21 21" fill="none" stroke="#52851e" stroke-width="3"/><path fill="#73b92c" stroke="#366c2b" stroke-width="1.5" d="M32 28Q14 29 11 15Q30 12 32 28M34 22Q29 7 53 5Q52 21 34 22Z"/><path d="M15 17L29 25M49 8L36 18" stroke="#e0f57b" stroke-width="2"/>',
};
const marks={};
for(const [id,body] of Object.entries(emblems)){
 const a=new Image();
 a.src='data:image/svg+xml;charset=utf-8,'+encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 64 64">'+body+'</svg>');
 marks[id]=a;skin.textContent+='i.a'+id+'{background-image:url("'+a.src+'");background-size:contain}';
}
// Name, sale price, required level, source, minutes, ingredients.
// These stations consume one item per cycle, just like feeding a pen.
const stations={
 hive:{feed:175,tool:24,action:'عسل رو از کندو بردار',start:'شکر رو روی کندو بکش',source:'شکر رو از چغندر توی آسیاب بساز.'},
 quarry:{feed:22,tool:27,action:'سنگ رو از معدن بردار',start:'نان رو به معدنچی بده',source:'نان برنجی رو توی نانوایی بپز.'},
 fishpond:{feed:115,tool:183,action:'ماهی رو از استخر بگیر',start:'ذرت رو روی استخر بکش',source:'ذرت بکار.'}
};
const livestock={
 ...stations,
 coop:{feed:114,tool:111,label:'سبد تخم‌مرغ',action:'تخم‌مرغ‌ها رو جمع کن'},
 cow:{feed:115,tool:112,label:'کوزهٔ شیر',action:'شیر گاوها رو بدوش'},
 goat:{feed:116,tool:113,label:'قیچی پشم‌چینی',action:'پشم بزها رو بچین'}
};
const goods={
 191:['کمجه',36,1,'season',0],
 187:['میخ',32,1,'season',0],188:['جعبهٔ چوبی',39,1,'season',0],189:['آجر',27,1,'season',0],
 170:['زیتون رودبار',27,11,'olive',58],171:['توت‌فرنگی',20,10,'berry',11],
 172:['یخ‌دربهشت خمام',105,11,'cafe',26,{171:2,175:1}],173:['زیتون پرورده',132,12,'kitchen',30,{170:2,94:1,21:1}],
 174:['چغندر قند',15,8,'beet',9],175:['شکر',41,8,'mill',13,{174:2}],
 176:['قزل‌آلا',50,8,'fishpond',16],177:['ماهی‌پلو',135,10,'kitchen',31,{176:1,0:2,94:1}],
 138:['هلو',26,9,'peach',55],133:['سیب سرخ',23,8,'apple',50],134:['انگور',28,10,'grape',60],135:['پای سیب',118,12,'oven',29,{133:2,3:1,16:1}],
 127:['طناب',24,1,'season',0],128:['تبر باغبانی',35,1,'season',0],
 129:['رب گوجه',31,3,'grocer',12,{93:2}],130:['سس سویا',50,8,'grocer',16,{126:2}],
 131:['زعفران',46,12,'saffron',14],132:['پیاز',17,9,'onion',10],
 114:['گندم',7,1,'wheat',2],115:['ذرت',11,4,'corn',6],116:['سیب‌زمینی',16,5,'potato',9],126:['سویا',14,7,'soy',8],
 117:['پشم مشکی بز',22,5,'goat',11],118:['دوغ محلی',54,6,'dairy',16,{97:1}],125:['کرهٔ محلی',76,9,'dairy',21,{82:4}],
 119:['نخ پشمی',62,7,'loom',18,{117:2}],121:['چادرشب',151,10,'loom',40,{119:2}],
 93:['گوجه‌فرنگی',11,3,'tomato',5],94:['سیر تازه',14,6,'garlic',8],95:['پاچ‌باقلا',17,8,'bean',9],
 96:['باقلاقاتق',78,8,'kitchen',22,{95:2,94:1,3:1}],97:['ماست محلی',40,5,'dairy',13,{82:2}],98:['سبد صیفی',59,7,'kitchen',17,{93:2,1:1,94:1}],
 82:['شیر تازه',14,4,'cow',5],83:['پنیر محلی',56,7,'dairy',17,{82:3}],
 26:['چوب',12,3,'grove',30],27:['سنگ',64,6,'quarry',19],99:['تختهٔ چوب',35,4,'saw',13,{26:2}],100:['سبد حصیری',65,8,'saw',19,{99:1,0:1}],136:['صندوق میوه',106,10,'saw',27,{99:2,26:1}],
 0:['برنج هاشمی',11,2,'rice',3],1:['بادمجان',11,5,'eggplant',7],2:['برگ چای',13,7,'tea',7],3:['تخم‌مرغ',10,1,'coop',3],4:['نارنج',17,6,'orange',40],
 5:['چای لاهیجان',62,9,'cafe',17,{17:1}],6:['میرزاقاسمی',50,5,'kitchen',16,{1:2,3:1}],7:['کته',28,2,'kitchen',11,{0:2}],
 16:['آرد برنج',32,4,'mill',12,{0:2}],17:['چای خشک',50,7,'dryer',15,{2:3}],18:['رشته خشکار و چای',185,13,'cafe',42,{5:1,16:1,175:1}],
 19:['کلوچهٔ فومن',104,11,'oven',26,{16:1,3:1,24:1}],20:['مربای نارنج',100,10,'kitchen',26,{4:2,24:1}],
 21:['آب نارنج',47,6,'kitchen',15,{4:2}],22:['نان برنجی',54,6,'oven',16,{16:1,3:1}],23:['تخم‌مرغ ترش',54,7,'kitchen',16,{3:2,4:1}],
 24:['عسل کوهستان',49,9,'hive',15],25:['ترشی بادمجان',87,14,'kitchen',24,{1:2,21:1}]
};
// Name, image, footprint, level, coins, build minutes, category, natural output.
const defs={
 olive:['نهال زیتون رودبار',178,1,11,28,0,0,170],
 berry:['توت‌فرنگی',179,1,10,28,0,0,171],beet:['چغندر قند',174,1,8,28,0,0,174],
 fishpond:['استخر پرورش ماهی',180,2,8,5900,45,1,176],
 garden:['باغ',137,1,3,460,6,0],
 peach:['نهال هلو',50,1,9,26,0,0,138],apple:['نهال سیب',50,1,8,145,0,0,133],grape:['انگور',52,1,10,180,0,0,134],
 grocer:['بقالی',41,2,3,360,15,1],onion:['پیاز',132,1,9,28,0,0,132],saffron:['زعفران',131,1,12,28,0,0,131],
 plot:['مزرعه',64,1,1,65,2,0],soy:['سویا',92,1,7,28,0,0,126],
 wheat:['گندم',122,1,1,28,0,0,114],corn:['ذرت',123,1,4,28,0,0,115],potato:['سیب‌زمینی',124,1,5,28,0,0,116],
 loom:['کارگاه چادرشب',120,2,7,3500,35,1],
 tomato:['گوجه‌فرنگی',90,1,3,28,0,0,93],garlic:['سیر',91,1,6,28,0,0,94],bean:['پاچ‌باقلا',92,1,8,28,0,0,95],
 cow:['گاو بومی',79,1,4,620,8,1,82],goat:['بز تالشی',81,1,5,1450,14,1,117],
 cottage:['کلبهٔ روستایی',74,1,1,95,4,3],villa:['خانهٔ ایوان‌دار',75,2,5,1250,20,3],
 barn:['انبار روستا',76,1,1,185,12,3],saw:['نجاری',77,2,4,1250,20,1],dairy:['لبنیاتی',78,2,5,2100,40,1],oven:['نانوایی',80,2,6,2550,35,1],
 grove:['نهال تبریزی',51,1,3,18,0,0,26],quarry:['معدن سنگ',53,1,6,2700,10,1,27],
 home:['خانهٔ گیلکی',40,2,1,0,0,-1],market:['غرفهٔ بازار',41,2,1,0,0,-1],
 rice:['شالیزار',63,1,2,28,0,0,0],eggplant:['جالیز بادمجان',65,1,5,28,0,0,1],
 orange:['نهال نارنج',50,1,6,85,0,0,4],tea:['باغ چای',43,1,7,135,12,0,2],
 coop:['مرغ',13,1,1,230,5,1,3],kitchen:['آشپزخانه',45,2,2,850,10,1],mill:['آسیاب آبی',46,2,4,1800,35,1],
 dryer:['کارگاه چای',47,2,7,4100,55,1],hive:['کندو',31,1,9,4600,70,1,24],cafe:['چایخانه',48,2,9,5400,100,1],
 path:['سنگ‌فرش',53,1,1,3,1,2],flower:['ادریسی',54,1,1,12,1,2],tree:['توسکا',50,1,1,18,1,2],pink:['شکوفه',55,1,3,28,1,2],
 well:['چاه آب',56,1,3,60,2,2],pond:['برکهٔ نیلوفر',57,1,6,95,5,2],poplar:['سرو زینتی',51,1,4,22,1,2],oak:['بلوط',52,1,8,65,2,2]
};
// Production gates for seeds, recipes, discoveries, missions and orders.
const oldBuildLevels=Object.fromEntries(Object.entries(defs).map(([k,d])=>[k,d[3]]));
const oldGoodsLevels=Object.fromEntries(Object.entries(goods).map(([k,d])=>[k,d[2]]));
const milestones={
 rice:2,tomato:3,grocer:4,corn:5,cow:6,kitchen:7,garden:8,grove:8,saw:9,
 potato:10,goat:11,mill:12,dairy:13,oven:14,quarry:15,eggplant:16,
 garlic:17,orange:18,soy:19,loom:20,tea:21,dryer:22,bean:23,apple:24,
 beet:25,hive:26,peach:27,cafe:28,fishpond:29,grape:30,berry:31,
 onion:32,olive:33,saffron:36,villa:10,pink:6,well:9,pond:16,oak:22
};
for(const [k,l] of Object.entries(milestones))defs[k][3]=l;
const recipeLevels={7:7,99:9,16:12,97:13,22:14,6:16,118:17,21:18,130:19,119:20,83:21,
 17:22,96:23,125:24,175:25,98:26,20:27,5:28,100:29,121:30,136:31,172:32,
 135:33,19:34,173:35,25:37,177:38,18:39,23:40,176:17};
for(const [n,g] of Object.entries(goods))if(g[3]!=='season')g[2]=recipeLevels[n]||defs[g[3]][3];
const unlocked=n=>goods[n][2]<=lvl()||oldGoodsLevels[n]<=state.legacyLevel;
// First copies are reachable with the homes available at their level.
// Extra copies compete with saving for the next workshop.
function populationNeeded(k){
 const base={plot:6,coop:6,grocer:12,cow:15,kitchen:18,garden:18,saw:21,goat:24,mill:27,
  dairy:30,oven:33,quarry:36,loom:41,dryer:47,hive:53,cafe:59,fishpond:62}[k];
 if(!base)return 0;
 const copies=k==='plot'?Math.floor(count(k)/2):count(k);
 return Math.min(housingMax,base+copies*(k==='plot'?3:k==='coop'?6:k==='garden'?8:12))
}
const buildSchedule={
 plot:[1,2,3,5,6,8,10,12,14,16,18],coop:[1,5,13,22,32],garden:[8,11,16,21,25],
 cottage:[1,3,5,6,8,10,13,17,21],villa:[10,16,24,32,40],cow:[6,14,24,34],goat:[11,20,30,40]
};
function maxAt(k,l){
 if(k==='barn'||k==='home'||k==='market')return 1;
 if(defs[k][6]===2)return 160;
 const steps=buildSchedule[k];
 if(steps){
  const extra=k==='plot'?Math.max(0,Math.floor((l-18)/2)):k==='garden'?Math.max(0,Math.floor((l-25)/3)):0;
  return steps.filter(t=>t<=l).length+extra
 }
 const start=defs[k][3];
 return l<start?0:Math.min(3,1+Math.floor((l-start)/12))
}
function nextLimit(k){
 const current=Math.max(limit(k),count(k));
 for(let l=lvl()+1;l<=levels.length;l++)if(maxAt(k,l)>current)return l;
 return 0
}
// A seed is a temporary crop on a permanent, reusable plot.
const seedPrice={wheat:2,rice:4,tomato:5,corn:5,eggplant:5,potato:7,garlic:6,soy:6,tea:6,bean:7,beet:7,onion:7,berry:9,saffron:19};
const saplings=['grove','orange','apple','peach','grape','olive'];
const isTree=k=>saplings.includes(k);
const garden=o=>o?.k==='garden';
const bed=o=>garden(o)||o?.k==='plot';
const seedCost=k=>isTree(k)?({grove:5,orange:7,apple:10,peach:11,grape:12,olive:12})[k]:seedPrice[k];
const selectable=(o,k)=>garden(o)?isTree(k):seeds.includes(k);
const choicesFor=o=>garden(o)?saplings.filter(known):availableSeeds();
const seedPic=k=>k==='grove'?51:defs[k][7];
const seedName=k=>k==='grove'?'تبریزی':goods[defs[k][7]][0].replace(' هاشمی','');
const seeds=Object.keys(seedPrice);
const known=k=>defs[k][3]<=lvl()||oldBuildLevels[k]<=state.legacyLevel;
const availableSeeds=()=>seeds.filter(known);
const shelfFor=i=>groups[i].list;
const visibleGood=n=>unlocked(n)||state.bag[n]>0;
const missionVisible=key=>key.startsWith('item')?unlocked(key.slice(4)):
 lvl()>=({land:2,upgrade:2,clear:3,ship:4}[key]||1);
const output=o=>defs[o.seed||o.k][7];
const crop=k=>k==='plot',produces=k=>defs[k][7]!=null,workshop=k=>['kitchen','mill','dryer','cafe','saw','dairy','oven','loom','grocer'].includes(k);
// First harvest and first delivery reach level 2. Later gaps grow steadily.
const previousLevels=[0,8,22,44,78,130,208,322,482,702];
const levels=[0];
const earlyXP=[8,42,90,150,230,330,450,590,750];
for(let l=1;l<50;l++)levels.push(levels.at(-1)+(earlyXP[l-1]??(750+180*(l-9)+5*(l-9)**2)));
const oldLevels=[0,12,42,115,230,430,760,1250,2000,3390];
for(let i=10;i<50;i++){
 oldLevels.push(oldLevels[i-1]+1250+(i-10)*300);
 previousLevels.push(previousLevels[i-1]+300+(i-10)*125)
}
const progressXP=()=>state.xp+(state.levelCredit||0);
const lvl=()=>levels.filter(n=>progressXP()>=n).length;
const amount=()=>1;
const animalPen=k=>!!livestock[k]&&!stations[k];

const delay=(o,n)=>Math.round(goods[n][4]*60*(garden(o)||animalPen(o.k)?1:1-(o.rank-1)*.12));
const jobs=[
 ['بازار رشت',{0:4}],['صبحانهٔ ماسوله',{3:2}],['برنج‌فروشی آستانه',{0:6}],['خواربارفروشی فومن',{0:3,3:1}],
 ['بازار لنگرود',{1:2}],['آشپزخانهٔ انزلی',{7:2}],['میوه‌فروشی رودسر',{4:2}],['کلبهٔ چای',{2:2}],
 ['رستوران رشت',{6:1,7:1}],['آسیاب لاهیجان',{16:2}],['سفرهٔ رودبار',{21:1,1:2}],['صبحانهٔ لاهیجان',{22:1,17:1}],
 ['مسافرخانهٔ دیلمان',{23:1,24:1}],['قهوه‌خانهٔ بازار',{5:2}],['سوغات فومن',{19:1,20:1}],['مهمان‌خانهٔ ساحلی',{18:1}],['سفرهٔ تالشی',{25:1,22:1}],
 ['بازار روز رشت',{93:2}],['لبنیات آستارا',{82:2}],['نجار ماسال',{99:2}],['سیر صومعه‌سرا',{94:2}],
 ['مهمانی لاهیجان',{96:1,7:1}],['صبحانهٔ ییلاق',{83:1,22:1}],['سبد هفتگی',{98:1,97:1}],['صنایع دستی انزلی',{100:1}],['مرغدار محله',{114:4}],['چوپان دیلمان',{117:2}],['ناهار بازار',{118:1,7:1}],['صبحانهٔ گیلان',{125:1,22:1}],['چادرشب قاسم‌آباد',{121:1}],['رب محلی',{129:2}],['سفرهٔ انزلی',{130:1,0:2}],['بازار ادویه',{131:2}],['سبزی‌فروشی',{132:2}],['عصرانهٔ بازار',{135:1}],['تاکستان',{134:2}],['باغدار ماسال',{136:1}],['آسیاب محله',{114:6}],['نان و تخم‌مرغ',{114:2,3:1}],['هلو برای بازار',{138:2}],['میوهٔ تابستان',{138:1,133:1}],
 ['ماهی‌فروش انزلی',{176:2}],['باغ‌های رودبار',{170:2}],['تابستون خمام',{172:1}],['سفرهٔ گیلان',{173:1,177:1}],['قنادی رشت',{175:2}],['بازار توت‌فرنگی',{171:2}]
];
const orderLevel=req=>Math.max(...Object.keys(req).map(n=>goods[n][2]));
const price=req=>Object.entries(req).reduce((a,[n,q])=>a+goods[n][1]*q,0);
const enough=req=>Object.entries(req).every(([n,q])=>(state.bag[n]||0)>=q);
const take=req=>Object.entries(req).forEach(([n,q])=>state.bag[n]-=q);
const worldSize=40,lots=Array.from({length:100},(_,i)=>i);
const zone=(x,y)=>x<0||y<0||x>=40||y>=40?-1:Math.floor(x/4)+10*Math.floor(y/4);
const lotXY=id=>[id%10*4,Math.floor(id/10)*4];
const lotCenter=id=>iso(...lotXY(id).map(v=>v+2));
const core=[44,45,54,55];
function migrateLand(){
 if(state.lotSize===4)return;
 // Every old 8x8 tract, including already-paid work, becomes four owned lots.
 const old=new Set([...state.land,...Object.keys(state.clearing||{}).map(Number)]);
 state.land=lots.filter(id=>old.has(Math.floor(id%10/2)+5*Math.floor(id/20)));
 state.lotSize=4;delete state.clearing
}
function fresh(){
 let s={version:12,progression:17,lesson:{},coins:165,xp:0,land:[...core],lotSize:4,objects:[],uid:0,bag:{114:5},orders:[25,1,2],sales:0,harvest:0,builds:0,sound:true,shipment:null};
 function add(k,x,y,wait=0){
  s.objects.push({id:++s.uid,k,x,y,rank:1,queue:[],end:produces(k)&&wait>=0?now()+wait*1000:0})
 }
 add('coop',17,20,-1);s.objects[0].solo=true;
 add('wheat',19,20);
 add('home',18,17);
 return s
}
let state=fresh(),saved=true;
try{const data=cloud.initial||JSON.parse(localStorage.getItem(key)||localStorage.getItem('gilehja-town-3'));if(data?.land&&data.objects)state=data}catch{saved=false}
const cycle=14*86400000;
function initFestival(){
 if(!state.event||state.event.until<=now()){
  state.event={until:now()+cycle,score:0,log:{},earned:[],claimed:[],gold:false};
  return true
 }return false
}
state.gems??=3;state.cleared??=[];initFestival();
const housing={cottage:3,villa:8,barn:10};
const complete=k=>state.objects.filter(o=>o.k===k&&(!o.busy||o.up)).length;
function residents(o,reserve){
 if(!['villa','cottage'].includes(o.k)||(!reserve&&o.busy&&!o.up))return 0;
 const ranks=o.rank+(reserve&&o.up?1:0);
 return housing[o.k]*ranks+Math.min(ranks,o.originalRanks||0)*(o.k==='villa'?4:1)
}
const people=()=>6+state.objects.reduce((n,o)=>n+residents(o,false),0);
const housingMax=150;
const reservedPeople=()=>6+state.objects.reduce((n,o)=>n+residents(o,true),0);
const roomForHome=k=>!['cottage','villa'].includes(k)||reservedPeople()+housing[k]<=housingMax;
const capacity=()=>24+10*((state.store?.rank||1)-1);
const ratio=(have,need)=>'<bdi dir="ltr" class="requirements"><span class="'+(have<need?'deficit':'')+'">'+fa(have)+'</span> / '+fa(need)+'</bdi>';
const maxRank=o=>o.k==='barn'?51:animalPen(o.k)?1:4;
const opening=o=>o?.busy&&!left(o.busy);
const openingLot=id=>state.projects[id]&&!left(state.projects[id].end);
const used=()=>Object.values(state.bag).reduce((a,b)=>a+b,0);
// Only real units count. Overflow from older, larger warehouses stays claimable,
// without becoming a second warehouse that can accept new production.
function normalizeStock(){
 state.carry??={};
 for(const bin of [state.bag,state.carry]){
  for(const [id,value] of Object.entries(bin)){
   const n=Math.floor(Number(value));
   if(!Number.isSafeInteger(n)||n<=0)delete bin[id];
   else bin[id]=n
  }
 }
 if(used()<=capacity())return;
 // Free one small harvest and preserve staples and upgrade tools where possible.
 let extra=used()-capacity()+4;
 const ids=Object.keys(state.bag).sort((a,b)=>state.bag[b]-state.bag[a]);
 for(const keep of [4,1,0])for(const id of ids){
  const n=Math.min(extra,state.bag[id]-keep);
  if(n<=0)continue;
  state.carry[id]=(state.carry[id]||0)+n;state.bag[id]-=n;extra-=n;
  if(!state.bag[id])delete state.bag[id];
  if(!extra)return
 }
}
let tradeQty=1,returnShop=0;
const stored=bin=>Object.keys(goods).filter(id=>bin[id]>0).sort((a,b)=>bin[b]-bin[a]||a-b);
const carryCount=()=>Object.values(state.carry).reduce((a,b)=>a+b,0);
function warehouse(previous){
 const bin=previous?state.carry:state.bag,ids=stored(bin);
 const cards=ids.map(n=>'<button class="stockCard'+newGood(n)+'" data-go="'+(previous?'retrieve:':'item:')+n+'">'+icon(n)+'<b>'+fa(bin[n])+'</b>'+goods[n][0]+'</button>').join('');
 const back=returnShop&&find(returnShop)?alt('shop:'+returnShop,'بازگشت به کارگاه'):act('orders','سفارش‌های بازار');
 const actions=previous?alt('bag','انبار'):back+alt('storage','ارتقای انبار')+(carryCount()?act('carry','بار قبلی · '+fa(carryCount())):'');
 return '<div class="cards">'+(cards||'<p class="emptyBin">هنوز محصولی توی انبار نیست.</p>')+'</div><div class="binControls"><span>موجودی <b>'+fa(used())+'</b> از <b>'+fa(capacity())+'</b></span>'+actions+'</div>'
}
function tradeView(id,previous){
 const [name,unit]=goods[id],available=(previous?state.carry:state.bag)[id]||0;
 const remaining=capacity()-used();
 tradeQty=clamp(tradeQty,1,available);
 const q=tradeQty,back=alt(previous?'carry':'bag','برگشت');
 const restore=previous?act('restore:'+id,'انتقال به انبار',q>remaining):'';
 return '<div class="tradeCard"><div class="tradeProduct">'+icon(id)+'<div>'+name+small((previous?'بار قبلی':'موجودی')+' · '+fa(available)+' عدد')+'</div><div>قیمت هر واحد'+small(coin(unit))+'</div></div>'+
 '<div class="qtyLine" dir="ltr">'+act('quantity:-1','−',q<=1)+'<output aria-live="polite">'+fa(q)+'</output>'+act('quantity:1','+',q>=available)+'</div>'+
 '<input id="units" type="range" dir="ltr" aria-label="تعداد" min="1" max="'+available+'" value="'+q+'" '+(available===1?'disabled':'')+'>'+
 '<div class="saleMath">'+(previous?'جای خالی انبار · '+fa(remaining):'بعد از فروش '+fa(available-q)+' عدد می‌مونه')+'</div>'+
 '<div class="tradeActions">'+act('sell:'+id,'فروش '+fa(q)+' عدد · '+coin(q*unit))+restore+back+'</div></div>'
}
function adjustTrade(q){
 const [kind,key]=active.split(':');
 if(!['item','retrieve'].includes(kind))return;
 const prev=kind==='retrieve',n=(prev?state.carry:state.bag)[key];
 if(!n)return;
 tradeQty=clamp(q,1,n);
 const box=$('.tradeCard');
 box.querySelector('output').textContent=fa(tradeQty);
 $('#units').value=tradeQty;
 box.querySelector('[data-go="quantity:-1"]').disabled=tradeQty===1;
 box.querySelector('[data-go="quantity:1"]').disabled=tradeQty===n;
 box.querySelector('[data-go^="sell:"]').innerHTML='فروش '+fa(tradeQty)+' عدد · '+coin(tradeQty*goods[key][1]);
 if(prev)box.querySelector('[data-go^="restore:"]').disabled=tradeQty>capacity()-used();
 else box.querySelector('.saleMath').textContent='بعد از فروش '+fa(n-tradeQty)+' عدد می‌مونه'
}
dialog.addEventListener('input',e=>{if(e.target.id==='units')adjustTrade(+e.target.value)});
function confirmTrade(id,restore){
 const prev=active==='retrieve:'+id,bin=prev?state.carry:state.bag,q=tradeQty;
 if(!dialog.open||(!prev&&active!=='item:'+id)||!Number.isInteger(q)||q<1||!(bin[id]>=q))return;
 if(restore){
  if(!prev||used()+q>capacity())return;
  state.bag[id]=(state.bag[id]||0)+q
 }else state.coins+=goods[id][1]*q;
 bin[id]-=q;if(!bin[id])delete bin[id];
 show(prev&&carryCount()&&!restore?'carry':'bag')
}
function upgradeHint(o){
 const up=upgrade(o);
 if(o.busy)return 'در حال ساخت یا ارتقا';
 if(o.rank>=maxRank(o))return 'بالاترین رتبه';
 if(!roomForHome(o.k))return 'ظرفیت جمعیت روستا تکمیله.';
 if(lvl()<up.lv)return 'از سطح '+fa(up.lv);
 if(o.end||o.queue.length||o.tray?.length)return 'اول تولید و برداشت رو تموم کن.';
 return ''
}
// Fixed premium prices in diamonds per unit, shared by all entry points.
const supplyPrices=Object.freeze(Object.fromEntries(Object.entries(goods).map(([id,g])=>
 [id,({127:8,128:8,187:5,188:6,189:4,191:5})[id]??Math.max(1,Math.ceil(g[1]/12))])));
function quote(req,coins=0){
 const items=Object.entries(req).map(([n,q])=>[+n,q-(state.bag[n]||0)]).filter(([,q])=>q>0);
 const cash=Math.max(0,coins-state.coins);
 const total=items.reduce((a,[n,q])=>a+q*supplyPrices[n],Math.ceil(cash/15));
 return {items,cash,total}
}
let supplies=null;
function offerSupplies(req,coins=0,target=null){
 const bill=quote(req,coins);
 if(!bill.total||bill.items.some(([n])=>!unlocked(n)))return;
 supplies={owner:state,req,coins,target,bill,back:active};
 show('supplies')
}
function supplyView(){
 const {target,bill:{items,cash,total}}=supplies;
 const lines=items.map(([n,q])=>row(n,goods[n][0],small(fa(q)+' عدد × '+fa(supplyPrices[n])+' الماس'),fa(q*supplyPrices[n])+icon(85))).join('')+
  (cash?row(8,fa(cash)+' سکه',small('هر ۱۵ سکه یک الماس'),fa(Math.ceil(cash/15))+icon(85)):'');
 const full=!target&&used()+items.reduce((a,[,q])=>a+q,0)>capacity();
 return lines+intro('هزینهٔ کل '+fa(total)+' الماس · موجودی '+ratio(state.gems,total))+
  (state.gems<total?act('gems','تهیهٔ الماس'):full?act('bag','انبار پره · فروش کالا'):act('buySupplies',target?'تأمین و شروع ارتقا':'خرید و افزودن به موجودی'))+' '+alt('backSupplies','انصراف')
}
function finishSupply(buy){
 const a=supplies;
 if(!a||active!=='supplies'||!dialog.open||a.owner!==state)return;
 if(buy){
  const {items,cash,total}=a.bill;
  if(JSON.stringify(a.bill)!==JSON.stringify(quote(a.req,a.coins))||total>state.gems||!total)return;
  if(a.target){
   if((a.target!==state.store&&find(a.target.id)!==a.target)||upgradeHint(a.target))return;
   const up=upgrade(a.target);
   if(up.cost!==a.coins||JSON.stringify(up.materials)!==JSON.stringify(a.req))return
  }else if(used()+items.reduce((v,[,q])=>v+q,0)>capacity())return;
  state.gems-=total;state.coins+=cash;
  for(const [n,q] of items)state.bag[n]=(state.bag[n]||0)+q
 }
 supplies=null;
 if(buy&&a.target){startUpgrade(a.target);return}
 if(a.back)show(a.back);else hide()
}
function startUpgrade(o){
 if(!o||animalPen(o.k)||!(housing[o.k]||livestock[o.k]||crop(o.k)||workshop(o.k))||upgradeHint(o))return;
 const up=upgrade(o);
 if(state.coins<up.cost||!enough(up.materials))return offerSupplies(up.materials,up.cost,o);
 take(up.materials);o.busy=now()+up.minutes*60000;o.up=true;o.end=0;state.coins-=up.cost;
 if(o===state.store)show('storage');else hide();
 toast('ارتقا شروع شد.')
}
function upgradeView(o){
 const up=upgrade(o),why=upgradeHint(o);
 if(o.rank>=maxRank(o)||o.busy)return intro(why)+(o.busy?countdown(o.busy):'');
 const gain=o.k==='barn'?'ظرفیت انبار از '+fa(capacity())+' به '+fa(capacity()+10)+' واحد':
 housing[o.k]?'افزایش جمعیت به اندازهٔ '+fa(housing[o.k])+' نفر':
 (workshop(o.k)?(capIn(o)<6?'یک جای بیشتر در صف و ':''):'')+'۱۲٪ کاهش زمان پایه';
 const req=(n,name,have,need)=>'<div class="costUnit">'+icon(n)+'<span>'+name+'</span>'+ratio(have,need)+'</div>';
 const items=(up.cost?req(8,'سکه',state.coins,up.cost):'')+Object.entries(up.materials).map(([id,n])=>req(id,goods[id][0],state.bag[id]||0,n)).join('');
 const missing=Object.entries(up.materials).map(([id,q])=>[goods[id][0],q-(state.bag[id]||0)]);
 missing.unshift(['سکه',up.cost-state.coins]);
 const deficit=missing.filter(([,n])=>n>0).map(([name,n])=>fa(n)+' '+name).join(' و ');
 return '<div class="upgradeView"><b>'+gain+'</b><div class="costs">'+items+'</div>'+
 '<p>'+(why||(deficit?deficit+' کم داری.':'مواد لازم آماده‌ست.'))+'</p>'+
 act('upgrade:'+o.id,'ارتقا · '+time(up.minutes*60),!!why)+' '+alt('close','انصراف')+'</div>'
}
function storageView(){
 const store=state.store;
 const body=opening(store)?act('openStore',icon(188)+' افتتاح انبار · ۱۰ جای بیشتر',false,'inaugurate'):
  store.busy?intro('تا افتتاح انبار · '+countdown(store.busy))+act('rushStore','پایان فوری · '+hurryLabel(gemCost(store)),state.gems<gemCost(store)):
  upgradeView(store);
 return body+'<div class="binBack">'+alt('bag','انبار')+'</div>'
}
function save(){try{cloud.local(key,JSON.stringify(state))}catch{saved=false}}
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
const newGood=n=>state.newGoods.includes(+n)?' newGood':'';
function seeGood(n){
 if(!newGood(n))return;
 state.newGoods=state.newGoods.filter(id=>id!==+n);
 for(const b of document.querySelectorAll('.seedRow .newGood'))if(defs[b.dataset.seed]?.[7]===+n)b.classList.remove('newGood')
}
function award(xp){
 let before=lvl();state.xp+=xp;
 for(let l=before+1;l<=lvl();l++){state.newGoods.push(...Object.keys(goods).filter(n=>goods[n][2]===l).map(Number));bonus+=levelCoins(l);state.coins+=levelCoins(l);state.gems+=levelGems(l);(state.promotions??=[]).push(l);tone(2)}
}
function tick(){
 let changed=initFestival();if(prepareTrains())changed=true;if(visitTick())changed=true;
 for(const [id,p] of Object.entries(state.projects)){
  if(p.end>now()||p.waiting)continue;
  p.waiting=true;changed=true;
  if(+id===selectedLot)deselectLot();
  requestDraw()
 }
 if(state.ads&&state.ads.until<=now()){
  delete state.ads;changed=true;
  if(active==='store:video'&&dialog.open)render()
 }
 for(const o of state.objects)if(opening(o)&&!o.waiting){
  o.waiting=true;changed=true;requestDraw()
 }
 for(const o of state.objects)if(workshop(o.k)&&settle(o))changed=true;
 if(changed)save()
}
// Only a tap on the completed work grants its effect, even after reloading.
function inaugurate(o){
 if(!opening(o))return;
 if(o===state.store)source={point:middle($('#stock'))};
 else rewardOrigin(o);
 if(o.up){record('upgrade');o.rank+=o.pendingRanks||1;delete o.pendingRanks}
 else if(!o.precounted){if(o.countOnOpen)state.builds++;delete o.countOnOpen;record('build')}
 o.busy=0;o.up=false;delete o.waiting;delete o.precounted;
 stopTool();tone(2);sync()
}
function openLand(id){
 if(!openingLot(id)||state.land.includes(id))return;
 delete state.projects[id];state.land.push(id);record('land');
 deselectLot();tone(2);sync()
}
const adjacent=id=>lots.includes(id)&&state.land.some(v=>Math.abs(v%10-id%10)+Math.abs(Math.floor(id/10)-Math.floor(v/10))===1);
const frontier=()=>lots.filter(id=>!state.land.includes(id));
// Distance determines expense, never the level at which a parcel can be inspected.
const ring=id=>Math.abs(id%10-4.5)+Math.abs(Math.floor(id/10)-4.5)-1;
function regionCost(id){
 const d=ring(id);
 if(!d)return {lv:1,cost:0,rope:0,axe:0,minutes:0};
 const grade=id===64?0:(id*7+Math.floor(id/10))%4;
 return {lv:1,cost:650+150*grade+50*Math.round((35+grade)*((d-1)**2)),
  rope:1+d+Math.floor(grade/2),axe:1+d+Math.ceil(grade/2),minutes:25+10*grade+10*(d-1)**2}
}
let selectedLot=null,lotMode='';
const lotButton=$('#lot');
function deselectLot(){selectedLot=null;lotMode='';lotButton.hidden=true;requestDraw()}
const neededTools=({rope,axe})=>({127:rope,128:axe});
function speedCost(seconds){
 if(seconds<=60)return 0;
 const minutes=seconds/60;
 if(minutes<=5)return 1;
 if(minutes<=30)return 1+Math.ceil(minutes/10);
 return 4+Math.ceil((minutes-30)/15)
}
const rushCost=p=>speedCost(left(p.end));
function renderLot(id,mode='cost'){
 const p=state.projects[id],spec=regionCost(id),{cost,minutes}=spec;
 lotMode=mode;
 const close='<button data-go="cancelLot" aria-label="برگشت">×</button>';
 const gem=(go,price,text)=>'<button class="lotGem" data-go="'+go+':'+id+'" '+(state.gems<price?'disabled':'')+'>'+text+' · '+fa(price)+icon(85)+'</button>';
 if(p){
  if(openingLot(id)){lotButton.hidden=true;return}
  lotButton.innerHTML=close+'<span class="lotTime">پاکسازی زمین<bdi dir="ltr">'+clock(left(p.end))+'</bdi></span>'+gem('rushLot',rushCost(p),'اتمام فوری');
  lotMode='time'
 }else if(mode==='axe'){
  lotButton.innerHTML=close+'<button class="lotHelp" data-go="inspectLot:'+id+'">'+icon(128)+' پاکسازی زمین</button>'
 }else if(mode==='supply'){
  const missing=Object.entries(neededTools(spec)).map(([n,q])=>q>(state.bag[n]||0)?'<span>'+icon(n)+ratio(state.bag[n]||0,q)+'</span>':'').join('');
  lotButton.innerHTML=close+'<strong class="lotCaption">'+(state.coins<cost?'کسری · '+coin(cost-state.coins):'هزینهٔ زمین · '+coin(cost))+'</strong>'+missing+gem('supplyLot',quote(neededTools(spec),cost).total,'تأمین و شروع')
 }else{
  const tool=([n,q])=>'<span title="'+goods[n][0]+'">'+icon(n)+ratio(state.bag[n]||0,q)+'</span>';
  lotButton.innerHTML=close+'<strong class="lotCaption">'+'پاکسازی زمین · '+time(minutes*60)+'</strong>'+
   '<span class="'+(state.coins<cost?'short':'')+'">'+coin(cost)+'</span>'+Object.entries(neededTools(spec)).map(tool).join('')+
   (across(id)?'<button class="lotHelp" data-go="water">تعمیر پل</button>':'<button data-go="buy:'+id+'" aria-label="شروع پاکسازی">✓</button>')
 }
 lotButton.hidden=false
}
function inspectLot(id){
 if(openingLot(id)){deselectLot();focus(...lotCenter(id),z);return}
 if(!frontier().includes(id))return;
 hide();closeDock();stopTool();flat=false;
 selectedLot=id;
 renderLot(id,state.projects[id]?'time':'axe')
}
function explore(){
 const next=frontier().sort((a,b)=>Number(!!state.projects[b])-Number(!!state.projects[a])||regionCost(a).cost-regionCost(b).cost||b-a);
 if(!next.length){toast('تمام زمین‌ها باز شده.');return}
 const id=next[(next.indexOf(selectedLot)+1)%next.length];focus(...lotCenter(id),z);inspectLot(id)
}
function buyLot(id,supply=false){
 if(id!==selectedLot||!frontier().includes(id)||state.projects[id])return;
 const spec=regionCost(id),{cost,minutes}=spec;
 if(across(id)||supply&&lotMode!=='supply')return;
 const {total,cash}=quote(neededTools(spec),cost);
 if(total&&!supply){renderLot(id,'supply');return}
 if(state.gems<total)return;
 source={point:screen(...lotCenter(id))};state.coins-=cost-cash;state.gems-=total;
 for(const [n,q] of Object.entries(neededTools(spec)))state.bag[n]=Math.max(0,(state.bag[n]||0)-q);
 const start=now();state.projects[id]={start,end:start+minutes*60000};
 renderLot(id);tone(1);requestDraw()
}
function rushLot(id){
 const p=state.projects[id];if(id!==selectedLot||!p||lotMode!=='time')return;
 const cost=rushCost(p);if(cost>state.gems)return;
 state.gems-=cost;p.end=now();tick();deselectLot()
}
const owned=(x,y)=>state.land.includes(zone(x,y));
const blocked=(x,y)=>x===24;
const find=id=>state.objects.find(o=>o.id===id);
const footprint=k=>k==='coop'?.625:defs[k][2];
const at=(x,y,skip)=>state.objects.find(o=>o!==skip&&x>=o.x&&x<o.x+footprint(o.k)&&y>=o.y&&y<o.y+footprint(o.k));
function reason(k,x,y,skip){
 if(!skip&&canBuy(k))return canBuy(k);
 const side=footprint(k);
 for(let a=Math.floor(x);a<x+side;a++)for(let b=Math.floor(y);b<y+side;b++){
  if(!owned(a,b))return 'بیرون زمین توست';
  if(blocked(a,b))return 'مسیر رودخانه است'
 }
 if(state.objects.some(o=>o!==skip&&x<o.x+footprint(o.k)&&x+side>o.x&&y<o.y+footprint(o.k)&&y+side>o.y))return 'این جا پُره';
 return ''
}
function limit(k){return Math.max(maxAt(k,lvl()),known(k)?1:0)}
const count=k=>state.objects.filter(o=>crop(k)?crop(o.k):o.k===k).length;
const ready=o=>!o.busy&&!!((o.end&&!left(o.end))||o.tray?.length);
// Orthographic camera and diamond grid. Coordinates denote a cell's rear vertex.
const iso=(x,y)=>[(x-y)*64,(x+y-40)*34],uniso=(x,y)=>[20+y/68+x/128,20+y/68-x/128];
let W,H,dpr,z=1,cx=0,cy=-35,first=true,readyArt=false,grass,drag=null,ghost=null,hits=[],badges=[],drawQueued=false;
const screen=(x,y)=>[(x-cx)*z+W/2,(y-cy)*z+H/2];
const fromScreen=(x,y)=>[(x-W/2)/z+cx,(y-H/2)/z+cy];
const pos=(o,sz=footprint(o.k))=>iso(o.x+sz/2,o.y+sz/2);
const defaultZoom=()=>state.objects.length<=12?clamp(Math.min(W/720,H/355),.65,1.7):clamp(Math.min(W/1220,H/668),.44,1.35);
function resize(){
 W=innerWidth;H=innerHeight;dpr=Math.min(devicePixelRatio,2);
 if(canvas.width===Math.round(W*dpr)&&canvas.height===Math.round(H*dpr)&&!first){requestDraw();return}
 air.width=canvas.width=Math.round(W*dpr);air.height=canvas.height=Math.round(H*dpr);
 if(first){first=portrait();resetView()}else if(booted)resetCounters()
 requestDraw()
}
function constrain(){let [a,b]=uniso(cx,cy);[cx,cy]=iso(clamp(a,0,40),clamp(b,0,40))}
function zoom(newZ,x=W/2,y=H/2){
 if(selectedLot!==null)deselectLot();
 const [a,b]=fromScreen(x,y);z=clamp(newZ,.19,2.1);cx=a-(x-W/2)/z;cy=b-(y-H/2)/z;constrain();requestDraw()
}
function focus(x=0,y=-35,scale=defaultZoom()){cx=x;cy=y;z=scale;constrain();requestDraw()}
function requestDraw(){if(!drawQueued){drawQueued=true;requestAnimationFrame(()=>{drawQueued=false;if(readyArt){paint();drawMotion();guidePlayer()}})}}
let seed=5236;
function random(){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296}
const wild=[];
for(let i=-16;i<56;i++)for(let j=-16;j<56;j++){
 const id=zone(i,j);if(i===24||core.includes(id)||random()>(id===-1?.86:.72))continue;
 const m=random(),n=m<.28?50:m<.52?52:m<.69?51:m<.81?53:m<.95?54:55;
 let w=(n===53||n===54?40:97)*(random()*.78+.75);
 if(i===23||i===25)w*=.64;
 let [x,y]=iso(i+random(),j+random());
 wild.push({n,x,y,id,w,depth:y+10,index:wild.length})
}
// Append secondary woodland after the original indices to keep old saves valid.
for(let i=-3;i<43;i++)for(let j=-3;j<43;j++){
 if(core.includes(zone(i,j))||i===24||random()<.22)continue;
 const [x,y]=iso(i+random(),j+random()),n=random()>.36?52:50;
 wild.push({n,x,y,id:zone(i,j),w:56+random()*35,depth:y+5,index:wild.length})
}
const waterX=t=>9*Math.sin(t*1.1)+5*Math.cos(t*2.35);
const banks=[];
for(let j=-20;j<60;j+=.19)for(const d of [-1,1]){
 const [x,y]=iso(24.5+d*(.425+random()*.19),j);
 banks.push([53,x+waterX(j),y,11+random()*32])
}
function river(){
 ctx.lineJoin='round';ctx.beginPath();
 for(let j=-60;j<=40.5;j+=.25){const [x,y]=iso(24.5,j);ctx.lineTo(x+waterX(j),y)}
 for(const [w,c] of [[76,'#555533'],[69,'#826243'],[60,'#4e4b37'],[54,'#68bbc0'],[48,'#3b96ba'],[37,'#3084b8'],[26,'#2b7ab1']]){
  ctx.lineWidth=w;ctx.strokeStyle=c;ctx.stroke()
 }
 for(let j=-15;j<40.5;j+=.016){
  const k=Math.sin(j*2443)*.365,[x,y]=iso(24.5+k,j);
  if(!visible(x,y,30))continue;
  ctx.fillStyle=['#237bb955','#ceefff42','#265f9955','#4096cb88'][Math.floor(j*1331)&3];
  ctx.beginPath();ctx.ellipse(x+waterX(j),y,6+Math.sin(j*222)*5,1.3+Math.sin(j*218)*.85,-.37,0,Math.PI*2);ctx.fill()
 }
 for(const [,x,y,w] of banks)if(visible(x,y,60)&&uniso(x,y)[1]<40.2){
  shadow(x,y,w*.55,w*.32);blit(53,x-w/2,y-w*.5,w,w*.75);
  if(w>41)blit(54,x-w*.58,y-w*.71,w*.71)
 }
}
// Shade the ground texture and distant woodland once, outside the paint loop.
let forest;
function prepareTerrain(){
 const tile=document.createElement('canvas'),g=tile.getContext('2d');
 tile.width=img[5].width;tile.height=img[5].height;
 g.filter='hue-rotate(20deg) saturate(.87) brightness(.86)';g.drawImage(img[5],0,0);
 g.filter='none';g.fillStyle='#16684931';g.fillRect(0,0,tile.width,tile.height);
 grass=ctx.createPattern(tile,'repeat');
 forest=document.createElement('canvas');forest.width=img[3].width;forest.height=img[3].height;
 const trees=forest.getContext('2d');trees.filter='hue-rotate(25deg) saturate(1.13) brightness(.82)';trees.drawImage(img[3],0,0)
}
function blit(n,x,y,w,h=w,brush=ctx,woodland=false){
 if(marks[n]){brush.drawImage(marks[n],x,y,w,h);return}
 if(+n===117){brush.save();brush.filter='grayscale(1) brightness(.29) contrast(1.15)'}
 let [i,p,c,r]=sprite(n),a=woodland?forest:img[i],sw=a.width/c,sh=a.height/r;
 let sx=(p%c)*sw,sy=Math.floor(p/c)*sh;
 if(i===3){[sy,sh]=[[0,418],[420,367],[788,466]][Math.floor(p/3)];if(p===7)sy+=16}
 if(i===6){[sy,sh]=[[0,324],[324,294],[625,309],[944,310]][Math.floor(p/4)]}
 if(i===7){[sy,sh]=[[0,337],[339,273],[616,304],[923,331]][Math.floor(p/3)]}
 if(i===2&&p>=6){sy=832;sh=422}
 brush.drawImage(a,sx+2,sy+2,sw-4,sh-4,x,y,w,h);if(+n===117)brush.restore()
}
function diamond(x,y,s,fill,line,width=2){
 const [a,b]=iso(x,y);ctx.beginPath();ctx.moveTo(a,b);ctx.lineTo(a+64*s,b+34*s);ctx.lineTo(a,b+68*s);ctx.lineTo(a-64*s,b+34*s);ctx.closePath();
 if(fill){ctx.fillStyle=fill;ctx.fill()}if(line){ctx.lineWidth=width;ctx.strokeStyle=line;ctx.stroke()}
}
const visible=(x,y,w)=>Math.abs(x-cx)<W/z/2+w&&Math.abs(y-cy)<H/z/2+w;
function shadow(x,y,w,h){
 if(ctx===maskBrush)return;
 ctx.save();ctx.translate(x,y);ctx.scale(w,h);
 const g=ctx.createRadialGradient(0,0,0,0,0,1);g.addColorStop(0,'#2c260f9e');g.addColorStop(.68,'#26360951');g.addColorStop(1,'#15320000');ctx.fillStyle=g;ctx.fillRect(-1,-1,2,2);ctx.restore()
}
const growth=o=>o.end&&o.seed?clamp(1-left(o.end)/delay(o,output(o)),0,1):0;
let bedPulse=0;
function artFor(o){
 if(ready(o)){
  if(o.seed==='orange')return 44;
  if(o.seed==='peach')return 139;
  if(o.seed==='grape')return 140
 }
 if(garden(o))return o.seed?defs[o.seed][1]:137;
 if(o.solo)return 13;
 if(o.seed==='rice')return !o.end?60:ready(o)?63:left(o.end)>delay(o,0)/2?61:62;
 if(crop(o.k))return ready(o)&&o.seed&&!['soy','saffron','onion','beet','berry','bean'].includes(o.seed)?defs[o.seed][1]:64;
 return defs[o.k][1]
}
const paving=document.createElement('canvas');paving.width=paving.height=160;
{
 const g=paving.getContext('2d');g.fillStyle='#9b9e95';g.fillRect(0,0,160,160);
 for(let i=0;i<3;i++)for(let j=0;j<3;j++){
  const step=160/3,x=j*step,y=i*step;
  g.fillStyle=['#d2d3cb','#dee0d6','#cbcec5','#e3e3da','#d3d5ca'][Math.floor(random()*5)];
  g.fillRect(x+1.5,y+1.5,step-2.2,step-2.2);
  g.strokeStyle='#fffc';g.strokeRect(x+2,y+2,step-3,step-3)
 }
 for(let n=0;n<5100;n++){
  g.fillStyle=random()>.5?'#6a715c14':'#ffffff3a';g.fillRect(random()*160,random()*160,2,2)
 }
}
// A diamond of radius s in projected coordinates covers s×s map cells.
// Fit the actual silhouette, including eaves and foliage. A neighbouring cell
// centre is s+1 away, leaving over half its radius clear even behind a roof.
const sizes=new Map();
function fitted(pic,side){
 const key=pic+':'+side;if(sizes.has(key))return sizes.get(key);
 const sample=document.createElement('canvas');sample.width=sample.height=96;
 const brush=sample.getContext('2d');blit(pic,0,0,96,96,brush);
 const base=side*25,aspect=.88;
 let width=side*100;
 try{
  const rgba=brush.getImageData(0,0,96,96).data;
  for(let row=0;row<96;row++)for(let col=0;col<96;col++){
   if(rgba[(row*96+col)*4+3]<38)continue;
   const d=(Math.abs(col-47.5)+.5)/96/64,up=(1-row/96)*aspect/34;
   width=Math.min(width,(side+.45+base/34)/(d+up));
   if(d>up)width=Math.min(width,(side+.35-base/34)/(d-up))
  }
 }catch{width=side*63}
 const value={width,height:width*aspect,base};sizes.set(key,value);return value
}
function stone(x,y,side=1){
 const [a,b]=iso(x+side/2,y+side/2);
 ctx.save();ctx.translate(a,b);ctx.transform(1,.53125,-1,.53125,0,0);
 ctx.fillStyle='#a1a39c';ctx.fillRect(-32*side,-32*side,side*64,side*64);
 for(let i=0;i<side;i++)for(let j=0;j<side;j++)ctx.drawImage(paving,-32*side+i*64,-32*side+j*64,64,64);
 ctx.restore()
}
// The starter hen has a small run of her own. Anchor rails and grain to the tile.
const henSize=29;
function chickenRun(o,x,y){
 shadow(x-4,y+1,36,14);
 diamond(o.x,o.y,.625,'#79502f','#69472c',1);
 diamond(o.x+.02,o.y+.02,.585,'#cca36a','#ebce8a',1);
 for(let j=0;j<68;j++){
  const u=(j*31%61)/108,v=(j*j*17%59)/108;
  const [a,b]=iso(o.x+.035+u,o.y+.035+v);
  ctx.fillStyle=['#83553a70','#ffe7a7aa','#9d6d3870'][j%3];
  ctx.fillRect(a,b,1+j%2,1)
 }
 shadow(x-10,y-2,21,6);
 blit(42,x-32,y-34,39);
}
function orchardSoil(x,y,planted){
 ctx.save();ctx.translate(x,y);
 ctx.transform(1,.53125,-1,.53125,0,0);
 const soil=ctx.createRadialGradient(0,0,1,0,0,37);
 soil.addColorStop(0,'#724122');soil.addColorStop(.71,'#a26942');soil.addColorStop(1,'#674021');
 ctx.fillStyle=soil;ctx.fillRect(-26,-26,52,52);
 for(let i=0;i<140;i++){
  ctx.fillStyle=['#e3b78466','#66331380','#4d2e1955'][i%3];
  ctx.fillRect(((i*19)%51)-26,((i*i*7+3*i)%52)-26,1+i%3,1.3)
 }
 for(let a=0;a<4;a++){
  ctx.rotate(Math.PI/2);
  ctx.fillStyle='#6d4223';ctx.fillRect(-29,-29,58,4);
  ctx.fillStyle='#bc8a50';ctx.fillRect(-29,-30,58,3);
  ctx.fillStyle='#e1bb7e';ctx.fillRect(-29,-30,58,1);
  ctx.fillStyle='#653a22';ctx.fillRect(-24,-29,1.5,1.5)
 }
 if(!planted){
  for(const [color,r,dy] of [['#bc8050',15,2],['#562f18',13,0],['#3e261c',11,-1]]){
   ctx.fillStyle=color;ctx.beginPath();ctx.arc(0,dy,r,0,Math.PI*2);ctx.fill()
  }
 }
 ctx.restore()
}
function object(o,preview=false){
 let {k}=o,[x,y]=pos(o),size=defs[k][2],n=artFor(o);
 const orchard=garden(o);
 const ground=crop(k);
 let {width:w,height:h,base}=ground?{width:141,height:92,base:41}:
  k==='path'?{width:128,height:68,base:34}:k==='flower'?{width:56,height:45,base:15}:fitted(n,size);
 if(orchard&&o.seed){
  const progress=growth(o);
  const scale=.4+.6*Math.sqrt(progress);
  w*=scale;h*=scale;base*=scale;
 }
 if(o.solo){w=82;h=56;base=22}
 const bottom=y+base,top=bottom-h;
 if(k==='path')stone(o.x,o.y);
 else{
  const building=defs[k][6]===3||workshop(k)||['home','market','well','mill','saw','barn','dryer','loom'].includes(k);
  if(building&&!preview){
   stone(o.x,o.y,size);
   diamond(o.x+.04,o.y+.04,size-.08,'#a8a9a144','#787f8070',2)
  }
  if(livestock[k]&&!stations[k]&&!preview&&!o.solo){
   diamond(o.x,o.y,size,'#ad8459','#67553d',2);
   diamond(o.x+.045,o.y+.045,size-.09,'#c29b70','#efe0b3',2)
  }
  if(orchard){
   const b=size;
   diamond(o.x,o.y,b,'#73452c','#543421',1.8);
   diamond(o.x+.035,o.y+.035,b-.07,'#e1ba7c','#efdbb6',1.5);
   diamond(o.x+.08,o.y+.08,b-.16,orchard?'#7b492a':'#bc8550','#653f23',1.6);
   for(let j=0;j<4;j++){
    const [u,v]=iso(o.x+(j%2?b-.06:.06),o.y+(j>1?b-.06:.06));
    ctx.fillStyle='#774321';ctx.fillRect(u-3,v-8,6,10);ctx.fillStyle='#ffdc95';ctx.fillRect(u-3,v-9,6,3)
   }
  }
  if(orchard)orchardSoil(x,y,!!o.seed);
  if(o.solo)chickenRun(o,x,y);
  else if(!orchard||o.seed)shadow(x+3,y+6,w*.55,ground?32:w*.2);
  ctx.save();
  // Clip faint pixels around the fitted silhouette, including resampling fringes.
  if(!ground){diamond(o.x-.23,o.y-.23,size+.46);ctx.clip()}
  if(left(o.busy)&&!o.up)ctx.globalAlpha*=.53;
  if(orchard&&!o.seed){
   // A little nursery marker leaves the planting hole visibly empty.
   ctx.fillStyle='#653a21';ctx.fillRect(-28+x,y-18,3,14);
   blit(137,x-40,y-35,27)
  }else if(o.solo){
   if(preview||flat||ghost||z<.32||o.busy)blit(13,x-4,y-henSize+10,henSize)
  }else if(k==='cow'||k==='goat'){
   ctx.translate(x,bottom-30*h/109);ctx.scale(w/116,h/109);
   drawPen(ctx,k,preview||flat||ghost||z<.32||o.busy)
  }else{
   blit(n,x-w/2,top,w,h);
   if(bed(o)&&o.end&&!ready(o)&&growth(o)>.58){
    const mature=artFor({...o,end:1});
    if(mature!==n){ctx.globalAlpha*=clamp((growth(o)-.58)/.42,0,1);blit(mature,x-w/2,top,w,h)}
   }
  }
  ctx.restore();
  if(crop(k)&&o.end&&ready(o)&&['soy','saffron','onion','beet','berry','bean'].includes(o.seed)){
   for(let i=-1;i<2;i++)for(let j=-1;j<2;j++){
    const u=x+(i-j)*17,v=y+(i+j)*9;
    if(o.seed==='soy'||o.seed==='berry')blit(o.seed==='soy'?141:179,u-17,v-25,34);else{blit(2,u-16,v-21,32);blit(output(o),u-10,v-16,20)}
   }
  }
  if(orchard&&ready(o)&&['olive','apple'].includes(o.seed)){
   const size=w*.136;
   for(const [a,b] of [[.28,.34],[.39,.23],[.5,.4],[.65,.3],[.37,.47],[.57,.18],[.69,.46]]){
    blit(output(o),x+(a-.5)*w-size/2,top+b*h-size/2,size)
   }
  }
  if(crop(k)&&o.end&&o.seed!=='rice'&&!ready(o)){
   const size=16+14*Math.sqrt(growth(o));
   ctx.save();if(artFor({...o,end:1})!==n)ctx.globalAlpha*=clamp((1-growth(o))/.38,0,1);
   for(let i=-1;i<2;i++)for(let j=-1;j<2;j++)blit(2,x+(i-j)*16-size/2,y+(i+j)*8-size*.69,size);
   ctx.restore()
  }
 }
 if(preview)return;
 hits.push({o,x,y,top,w,h,bottom});
 if(livestock[k]&&ready(o)){
  const scale=k==='coop'?19:k==='hive'?37:26;
  const cx=k==='coop'?x-10:x+w*.24;
  shadow(cx,bottom-12,scale*.46,7);
  blit(k==='hive'?192:output(o),cx-scale/2,bottom-scale-6,scale)
 }
 if(opening(o)){ribbon(ctx,x,y,footprint(k)*62);return}
 if(!o.busy&&(crop(k)||livestock[k]||orchard&&o.seed!=='grove'))return;
 const pic=o.busy?28:workshop(k)?o.tray?.[0]:ready(o)?output(o):null;
 if(pic!=null)badges.push({o,x,y:top+14,pic})
}
// Only the small articulated details and the flock redraw between world changes.
const air=$('#motion'),ink=air.getContext('2d'),reduced=matchMedia('(prefers-reduced-motion: reduce)');
function oval(x,y,w,h,fill,angle=0){
 ink.fillStyle=fill;ink.beginPath();ink.ellipse(x,y,w,h,angle,0,Math.PI*2);ink.fill()
}
function thread(path,color,width){
 ink.strokeStyle=color;ink.lineWidth=width;ink.lineCap='round';ink.beginPath();ink.moveTo(...path[0]);
 for(const p of path.slice(1))p.length===2?ink.lineTo(...p):ink.quadraticCurveTo(...p);
 ink.stroke()
}
function puff(x,y,r,light,dark){
 const g=ink.createRadialGradient(x-1,y-2,.5,x,y,r);g.addColorStop(0,light);g.addColorStop(1,dark);return g
}
// Split the illustrated head at the collar once. The fence, hooves and
// pasture stay in map coordinates, only the neck and muzzle reach for feed.
const penLayers=new Map();
function penParts(k){
 if(penLayers.has(k))return penLayers.get(k);
 const cow=k==='cow',id=defs[k][1];
 const head=new Path2D(cow?
  'M2 -50 Q5 -55 10 -56 L6 -73 L38 -74 L48 -53 L35 -49 L38 -39 Q29 -38 23 -30 Q12 -34 12 -48 Z':
  'M-21 -68 L-7 -79 L20 -75 L14 -60 L19 -51 L5 -52 Q2 -43 -1 -43 L-6 -33 Q-14 -33 -14 -51 L-22 -57 Z');
 const body=new Path2D('M-12 -51 Q-14 -37 -10 -30 L-10 -25 L-6 -23 L-5 -2 L-2 -2 L0 -18 L3 -16 L4 3 L9 3 L10 -18 L17 -20 L19 -10 L22 -10 L23 -22 L26 -5 L32 -5 L31 -35 L39 -40 L34 -51 L24 -45 L-2 -46 Z');
 function part(top){
  const c=document.createElement('canvas');c.width=348;c.height=327;
  const g=c.getContext('2d');g.scale(3,3);g.translate(58,79);
  blit(id,-58,-79,116,109,g);
  if(!cow){
   g.save();g.clip(top?head:body);
   g.globalCompositeOperation='source-atop';
   const shade=g.createLinearGradient(0,-54,0,-12);
   shade.addColorStop(0,'#141521c9');shade.addColorStop(1,'#080810eb');
   g.fillStyle=shade;g.fillRect(-28,-64,70,75);g.restore()
  }
  g.globalCompositeOperation=top?'destination-in':'destination-out';g.fill(head);
  g.globalCompositeOperation="source-over";
  if(top&&!cow){
   for(const [x,y] of [[-7,-58],[4,-56]]){
    g.fillStyle='#160f11';g.beginPath();g.ellipse(x,y,1.35,1.8,0,0,7);g.fill();
    g.fillStyle='#fff';g.fillRect(x-.65,y-1,.85,.85)
   }
  }
  return c
 }
 const layers={base:part(false),head:part(true)};
 penLayers.set(k,layers);return layers
}
function drawPen(g,k,still){
 const parts=penParts(k);
 g.drawImage(parts.base,-58,-79,116,109);
 if(still)g.drawImage(parts.head,-58,-79,116,109)
}
function graze(o,t,working){
 const cow=o.k==='cow',dir=cow?1:-1;
 const period=t%4.7;
 const dip=working&&!reduced.matches?Math.sin(Math.PI*clamp(period/4,0,1))**.64:0;
 const chew=dip*Math.sin(t*12);
 const px=cow?16:-7,py=cow?-36:-34;
 const dx=dir*(cow?7:9)*dip,dy=(cow?19:22)*dip+chew;
 const color=cow?'#824222':'#262531';
 // A curved neck joins the shoulder to the animated lower jaw.
 thread([[px,py+4],[px+dx,py+dy-6]],color,cow?14:11);
 if(dip>.15)thread([[px-dir*4,py+3],[px+dx-dir*4,py+dy-5]],cow?'#b5683c':'#48464d',2);
 ink.save();ink.translate(px+dx,py+dy);ink.rotate(dir*(dip*.52+.035*chew));ink.translate(-px,-py);
 ink.drawImage(penParts(o.k).head,-58,-79,116,109);
 ink.restore()
}
function coat(){
 for(let row=0;row<3;row++)for(let j=0;j<4;j++){
  const x=4+j*7.4+row%2*2,y=-40+row*8+Math.sin(j*4)*1.6;
  oval(x,y,7.8,8.7,puff(x,y,8.7,'#454452','#1c1c24'),.22);
  for(let n=0;n<12;n++){
   const a=n*2.4,r=2+n*.4;
   oval(x+Math.cos(a)*r,y+Math.sin(a)*r,1.9,2.4,n%2?'#7b799331':'#12121c41',a)
  }
 }
}
function animal(o,t){
 const full=ready(o),working=o.end&&!full;
 if(!working||reduced.matches)t=0;
 if(o.k!=='coop'){
  const cow=o.k==='cow',face=cow?1:-1;
  ink.save();ink.scale(face,1);
  // A fixed shallow trough hides the hay baked into the goat illustration.
  const fx=cow?36:22,fy=cow?-8:-2;
  oval(fx,fy+2,18,cow?8:12,'#573723');
  oval(fx,fy,18,cow?7:10,'#c18753');
  oval(fx,fy,15,cow?5:8,'#60391b');
  if(working){
   const fraction=clamp(left(o.end)/delay(o,output(o)),0,1);
   const count=Math.ceil(fraction*6);
   for(let j=0;j<count;j++)blit(livestock[o.k].feed,fx-14+j%3*8,fy-11-5*Math.floor(j/3),12,12,ink);
  }
  ink.restore()
 }else if(working){
  for(let j=0;j<Math.ceil(13*left(o.end)/delay(o,3));j++)oval(17+j*7%11,6+j*11%7,1.3,.8,'#f1bc53')
 }
 if(o.k==='coop'){
  // Alternate a short walk, a pause and two pecks. The feet stay on the ground.
  const phase=reduced.matches?0:t%8,leg=phase%4;
  const u=clamp(leg/1.85,0,1),walk=u*u*(3-2*u),right=phase<4;
  const along=right?walk:1-walk;
  const x=!working?15:4+along*13,y=full?4:11-along*7;
  const stride=leg<1.85&&working?Math.sin(u*Math.PI*4):0;
  const peck=!reduced.matches&&working&&((leg>2.16&&leg<2.55)||(leg>2.92&&leg<3.27));
  ink.save();ink.translate(x,y);
  ink.scale(right||full?1:-1,1);
  oval(0,0,11,3.2,'#43220f55');
  ink.translate(0,-Math.abs(stride)*1.3);
  ink.rotate(stride*.05+Math.sin(t*3)*.016);
  if(peck)blit(186,-15,-28,31,31,ink);
  else blit(13,-henSize/2,1-henSize,henSize,henSize,ink);
  ink.restore()
 }else if(o.k==='cow'){
  const swing=Math.sin(t*3)*12;
  thread([[-27,-43],[-42,-45,-37+swing*.5,-30],[-36+swing,-24]],'#79442c',2.7);
  thread([[-27,-44],[-42,-46,-37+swing*.5,-30]],'#eed8b3',1.3);
  oval(-36+swing,-23,2.6,5,'#633621',-swing*.042);
  if(full){
   ink.save();ink.translate(-14,-21);ink.scale(1.28,1.26);ink.translate(16,19);
   oval(-16,-19,8.7,6,'#ae533c',.2);
   oval(-16,-20,8.5,6.1,puff(-16,-20,8.6,'#ffd7af','#d77857'),.2);
   for(let j=0;j<3;j++)oval(-20+j*4,-15+j*.69,1.6,3.7,'#f2927c',.19);ink.restore()
  }
  const bob=Math.cos(t*4);
  thread([[17,-41],[19+bob*2,-32]],'#844329',1.7);
  oval(19+bob*2,-31,3,3.4,'#ffbf1b');oval(19+bob*2,-29,3.7,1.1,'#905426')
 }else{
  if(full||working){
   const amount=full?1:clamp(1-left(o.end)/delay(o,output(o)),0,1),s=.52+amount*.58;
   ink.save();ink.translate(10,-32);ink.scale(s,s);ink.translate(-10,32);
   ink.globalAlpha*=clamp(.24+amount,0,1);coat();ink.restore()
  }
 }
 if(o.k!=='coop')graze(o,t,working);
 if(working){
  ink.save();
  if(o.k==='coop'){ink.translate(0,14);ink.scale(.55,.55)}
  else ink.translate(0,9);
  ink.fillStyle='#452711';ink.beginPath();ink.roundRect(-20,0,40,6,3);ink.fill();
  ink.fillStyle='#ffe264';ink.fillRect(-18,1.5,Math.max(2,36*(1-left(o.end)/delay(o,output(o)))),3);
  ink.restore()
 }
 if(full){
  ink.save();
  if(o.k==='coop'){ink.translate(-19,4);ink.scale(.53,.53)}
  else ink.translate(26,-17);
  const a=3.5+2*Math.cos(t*4),y=2*Math.sin(t*3);
  thread([[-a,y],[a,y]],'#fffdb4',2.4);thread([[0,y-a*1.4],[0,y+a*1.4]],'#fffef3',2);
  ink.restore()
 }
}
// Map-local feedback stays with the tile, including during a continuous swipe.
const scatter=[];
function scatterFeed(o){
 if(!reduced.matches)scatter.push({o,start:performance.now()})
}
function drawScatter(){
 for(let i=scatter.length-1;i>=0;i--){
  const {o,start}=scatter[i],t=(performance.now()-start)/460;
  if(t>=1||!state.objects.includes(o)){scatter.splice(i,1);continue}
  const [x,y]=screen(...pos(o)),spread=bed(o)?39:12;
  ink.save();ink.setTransform(dpr*z,0,0,dpr*z,dpr*x,dpr*y);
  ink.globalAlpha=1-t*t;
  for(let n=0;n<11;n++){
   const a=n*2.4,r=Math.sqrt(n/11)*spread*t;
   oval(r*Math.cos(a),r*.5*Math.sin(a)-42*(1-t*t),2.6,1.4,n%2?'#ffde68':'#ffefb9',a+t*4)
  }
  ink.restore()
 }
}
function drawMotion(){
 ink.setTransform(1,0,0,1,0,0);ink.clearRect(0,0,air.width,air.height);
 const t=reduced.matches?0:performance.now()/1000;
 drawWater(t);drawScatter();
 if(z>=.35&&!flat&&!ghost&&!chopMode&&dock.hidden)drawCustomers(false);
 if(flat||ghost||z<.32)return;
 for(const {o,x,y,w,h,bottom} of hits){
  if(!livestock[o.k]||stations[o.k]||o.busy)continue;
  const coop=o.k==='coop',sx=coop?1:w/116,sy=coop?1:h/109;
  const [a,b]=screen(x,coop?y:bottom-30*sy);
  ink.setTransform(dpr*z*sx,0,0,dpr*z*sy,dpr*a,dpr*b);
  const phase=t+o.id*1.73;
  animal(o,phase)
 }
 const flight=(t%24-5)/8;
 if(flight>0&&flight<1)for(let j=0;j<3;j++){
  const x=(W+140)*flight-28-j*36,y=H*(.16+.42*flight)+Math.sin(flight*5)*22+j*14;
  ink.setTransform(dpr,0,0,dpr,x*dpr,y*dpr);
  const flap=Math.sin(t*8-j)*8;
  oval(0,0,6,2.3,'#454138',.22);
  for(const i of [-1,1]){
   thread([[0,0],[i*5,-7,i*11,flap-1],[i*15,flap]],'#475352',3.3);
   thread([[0,-1],[i*5,-8,i*11,flap-2]],'#fffceb',2.6)
  }
 }
}
setInterval(()=>{if(booted&&!document.hidden&&!portrait()&&!reduced.matches&&!dialog.open&&!drawQueued)drawMotion()},80);
function tag(x,y,pic,label='',locked=false){
 const r=clamp(z*14,10,19);
 ctx.save();ctx.translate(x,y);ctx.shadowColor='#36220888';ctx.shadowBlur=5;ctx.shadowOffsetY=3;ctx.fillStyle=locked?'#414f70':'#f1f3fc';ctx.strokeStyle='#364769';ctx.lineWidth=2;
 ctx.beginPath();ctx.arc(0,0,r,0,2*Math.PI);ctx.fill();ctx.shadowColor='transparent';ctx.stroke();ctx.beginPath();ctx.moveTo(-5,r-1);ctx.lineTo(0,r+6);ctx.lineTo(5,r-1);ctx.fill();
 if(pic<0){ctx.font='900 '+r*1.6+'px Arial';ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillStyle=locked?'#fff5c3':'#397043';ctx.fillText('+',0,1)}
 else blit(pic,-r*.76,-r*.76,r*1.52);
 if(label){
  ctx.font='800 12px Vazir';ctx.textAlign='center';ctx.textBaseline='middle';
  const w=ctx.measureText(label).width+16;ctx.beginPath();ctx.roundRect(-w/2,r-5,w,21,10);ctx.fillStyle='#384864';ctx.fill();ctx.fillStyle='#fff5bc';ctx.fillText(label,0,r+6)
 }
 ctx.restore()
}
// Preserve the index of a chopped tree across saves. Check its projected
// crown against owned land, including newly opened lots at a zone boundary.
function clearOfFarm(e){
 const [u,v]=uniso(e.x,e.y);
 if(Math.abs(u-24.5)<1.6&&Math.abs(v-19.5)<2)return false;
 const reach=e.w*(.5/128+.94/68);
 return state.land.every(id=>{
  const [a,b]=lotXY(id);
  return u<a-e.w/204||v<b-e.w/204||u>a+4+reach||v>b+4+reach
 })
}
// Trees outside the plots and riverbanks are static while a tool moves.
// Cache one viewport and invalidate it on camera, zone or clearing changes.
const terrain=document.createElement('canvas');
let terrainKey='';
function backdrop(){
 const key=[demo,W,H,dpr,z,cx,cy,flat,!!ghost,chopMode,removed.size,Object.keys(state.projects),state.land.join(',')].join('|');
 if(terrainKey===key){
  ctx.save();ctx.resetTransform();ctx.drawImage(terrain,0,0);ctx.restore();return
 }
 const a=cx-W/(2*z),b=cy-H/(2*z);
 ctx.fillStyle=grass;ctx.fillRect(a,b,W/z,H/z);
 ctx.fillStyle='#1f532a4d';ctx.fillRect(a,b,W/z,H/z);
 for(const i of lots){
  const [x,y]=lotXY(i),own=state.land.includes(i);
  if(own)diamond(x,y,4,grass);
  if(flat||z<.32||ghost){
   ctx.setLineDash([9/z,7/z]);diamond(x,y,4,null,own?'#fff9d6ce':'#f8f2bf75',1.8/z);ctx.setLineDash([])
  }
 }
 coast();river();
 let entries=wild.filter(e=>uniso(e.x,e.y)[1]<40&&!state.land.includes(e.id)&&visible(e.x,e.y,e.w)&&!removed.has(e.index)&&clearOfFarm(e));
 woodHits=[];
 entries.sort((a,b)=>a.depth-b.depth);
 for(const e of entries){
   let {x,y,n,w}=e;
   if(z<.32&&n===54)continue;
   if(e.id!==-1&&!state.projects[e.id]&&adjacent(e.id)&&[50,51,52,53].includes(n))woodHits.push(e);
   if(z>.3)shadow(x+6,y-2,w*.5,w*.18);
   blit(n,x-w/2,y-w*.94,w,w,ctx,n===50||n===51||n===52);if(chopMode&&woodHits.at(-1)===e)blit(n===53?27:26,x-16,y-w*.5,32)
 }
 if(terrain.width!==canvas.width||terrain.height!==canvas.height){
  terrain.width=canvas.width;terrain.height=canvas.height
 }
 terrain.getContext('2d').drawImage(canvas,0,0);terrainKey=key
}
// Stake the chosen plot in screen space, so the rope stays legible at any zoom.
function ribbon(g,x,y,w){
 g.save();g.translate(x,y);
 const h=w*.53125;
 for(const side of [-1,1]){
  g.save();g.scale(side,1);
  for(const [dy,color,width] of [[0,'#133b48',8],[-1,'#16d5c0',6],[-3,'#93ffda',1.5]]){
   g.beginPath();g.moveTo(-w,dy-9);g.quadraticCurveTo(-w*.54,h*.91+dy,0,h+dy-9);
   g.lineWidth=width;g.strokeStyle=color;g.stroke()
  }
  g.fillStyle='#755332';g.fillRect(-w-2,-14,4,16);
  g.fillStyle='#ffe69b';g.beginPath();g.arc(-w,-14,3,0,Math.PI*2);g.fill();
  g.translate(0,h-8);g.beginPath();g.moveTo(0,0);g.lineTo(-7,15);g.lineTo(-11,10);g.lineTo(-16,12);g.lineTo(-9,0);
  g.bezierCurveTo(-26,-6,-13,-22,0,-3);g.fillStyle='#ffc347';g.strokeStyle='#8c5312';g.lineWidth=1;g.fill();g.stroke();
  g.restore()
 }
 g.fillStyle='#fff4ae';g.beginPath();g.arc(0,h-9,5,0,Math.PI*2);g.fill();g.restore()
}
function paintLot(id){
 const [a,b]=lotXY(id),[x,y]=screen(...lotCenter(id));
 if(id===selectedLot){
  const half=lotButton.offsetWidth/2+6;
  lotButton.style.left=clamp(x,half,W-half)+'px';lotButton.style.top=clamp(y,92,H-46)+'px'
 }
 const corners=[[0,0],[4,0],[4,4],[0,4]].map(([i,j])=>screen(...iso(a+i,b+j)));
 ctx.save();ctx.beginPath();
 for(const [u,v] of corners)ctx.lineTo(u,v);
 ctx.closePath();ctx.fillStyle=state.projects[id]?'#de9d453d':'#a1f84c40';ctx.fill();
 ctx.lineJoin='round';ctx.lineWidth=7;ctx.strokeStyle='#553818';ctx.stroke();
 ctx.lineWidth=4.5;ctx.strokeStyle='#df9f41';ctx.stroke();
 ctx.lineWidth=3.5;ctx.setLineDash([4,4]);ctx.strokeStyle='#fff0bb';ctx.stroke();ctx.setLineDash([]);
 for(const [u,v] of corners){
  ctx.fillStyle='#774525';ctx.strokeStyle='#4a2d15';ctx.lineWidth=1.5;
  ctx.beginPath();ctx.roundRect(u-5,v-11,10,19,3);ctx.fill();ctx.stroke();
  ctx.fillStyle='#ffe2a1';ctx.fillRect(u-5,v-11,10,4);ctx.fillRect(u-5,v-2,10,3)
 }
 ctx.restore()
}
// Trace only the visible art, excluding drop shadows, timers and UI. Cache one
// contour in local coordinates so placement, zoom and pan share the same edge.
const mask=document.createElement('canvas'),maskBrush=mask.getContext('2d');
const edge=document.createElement('canvas'),edgeBrush=edge.getContext('2d');
let edgeKey='';
function outline(o,tint){
 const [x,y]=pos(o),scale=clamp(z*dpr,1,3);
 const key=[o.k,artFor(o),o.solo,o.seed,ready(o),Math.round(growth(o)*120),scale,tint].join();
 if(edgeKey!==key){
  const w=Math.ceil((80*defs[o.k][2]+10)*scale)*2;
  if(mask.width!==w)mask.width=mask.height=edge.width=edge.height=w;
  maskBrush.setTransform(1,0,0,1,0,0);maskBrush.clearRect(0,0,w,w);
  maskBrush.setTransform(scale,0,0,scale,w/2-x*scale,w/2-y*scale);
  const scene=ctx;
  try{ctx=maskBrush;object(o,true)}finally{ctx=scene}
  edgeBrush.clearRect(0,0,w,w);
  const r=clamp(1.7/z,1.15,3)*scale;
  for(let i=0;i<8;i++){
   const a=i*Math.PI/4;
   edgeBrush.drawImage(mask,r*Math.cos(a),r*Math.sin(a))
  }
  edgeBrush.globalCompositeOperation='source-in';edgeBrush.fillStyle=tint;edgeBrush.fillRect(0,0,w,w);
  edgeBrush.globalCompositeOperation='destination-out';edgeBrush.drawImage(mask,0,0);
  edgeBrush.globalCompositeOperation='source-over';edgeKey=key
 }
 const size=edge.width/scale;
 ctx.save();ctx.shadowColor=tint;ctx.shadowBlur=4*dpr;
 ctx.drawImage(edge,x-size/2,y-size/2,size,size);ctx.restore()
}
function paint(){
 hits=[];badges=[];
 ctx.setTransform(dpr*z,0,0,dpr*z,dpr*(W/2-cx*z),dpr*(H/2-cy*z));
 planWalks();
 backdrop();customerHits=[];
 const entries=[],work=handId||!$('#seeds').hidden;
 const target=handId||propertyId||(!$('#seeds').hidden&&seedTarget?.id)||(active.startsWith('shop:')&&+active.split(':')[1]);
 for(let o of state.objects){
  if(ghost?.o===o)continue;
  const [x,y]=pos(o);if(!visible(x,y,270))continue;
  if(o.k==='path'){object(o);if(o.id===target)outline(o,'#fffffa')}
  else entries.push({o,x,y,depth:y+defs[o.k][2]*29})
 }
 entries.sort((a,b)=>a.depth-b.depth);
 for(const {o} of entries){
  if((ghost||flat)&&!bed(o)&&!livestock[o.k])ctx.globalAlpha=work?.75:.62;
  object(o);ctx.globalAlpha=1;
  if(o.id===target){
   const age=performance.now()-bedPulse;
   if(bed(o)&&age<320&&!reduced.matches){
    ctx.globalAlpha=.78+.22*Math.cos(age*Math.PI/160);requestDraw()
   }
   outline(o,'#fffffa');ctx.globalAlpha=1
  }
 }
 if(ghost){
  const {k,x,y,o}=ghost,invalid=reason(k,x,y,o);
  const moving={...o,x,y,k,solo:k==='coop',rank:o?.rank||1,end:o?o.end:0,queue:o?.queue||[]};
  if(!bed(moving))diamond(x,y,footprint(k),invalid?'#e44327a6':'#50e443aa');
  ctx.globalAlpha=invalid?.45:.92;object(moving,true);ctx.globalAlpha=1;
  outline(moving,invalid?'#ff634e':'#c6ff9e')
 }
 ctx.setTransform(dpr,0,0,dpr,0,0);
 // Draw whole site perimeters even if a marker is off-screen or under the HUD.
 for(const id of Object.keys(state.projects))paintLot(+id);
 if(!ghost&&!chopMode&&!flat&&dock.hidden){
  const controls=[...document.querySelectorAll('#hud button,#season button,#views button,#farmtools button,footer button,#hand,#property,#seeds')].map(button=>button.getBoundingClientRect()).filter(r=>r.width);
  const placed=[];
  function marker(t,x,y,label){
   // Anchor to the visible part of the site. Try nearby free rows before overlapping another timer.
   const w=label?38:20;
   let best=Infinity;
   for(const dy of [0,56,-56,112,-112])for(const dx of [0,2*w,-2*w]){
    const a=clamp(x+dx,w+3,W-w-3),b=clamp(y+dy,24,H-42);
    const score=Math.hypot(a-x,b-y)+
     (placed.some(p=>Math.abs(a-p.sx)<w+37&&Math.abs(b-p.sy)<54)?350:0)+
     (controls.some(r=>a+w>r.left&&a-w<r.right&&b+38>r.top&&b-23<r.bottom)?600:0);
    if(score<best){best=score;t.sx=a;t.sy=b}
   }
   placed.push(t);tag(t.sx,t.sy,t.pic,label)
  }
  for(const t of badges){
   const [x,y]=screen(t.x,t.y),[a,b]=screen(...pos(t.o)),reach=footprint(t.o.k)*65*z;
   if(a<-reach||a>W+reach||y>H+20||b<-reach/2)continue;
   if(!t.o.busy&&z<=.37)continue;
   marker(t,x,y-10,t.o.busy?clock(left(t.o.busy)):workshop(t.o.k)&&t.o.tray?.length>1?fa(t.o.tray.length)+' آماده':'')
  }
  for(const id of Object.keys(state.projects).map(Number)){
   const [x,y]=screen(...lotCenter(id));
   if(id===selectedLot)continue;
   if(openingLot(id)){ribbon(ctx,x,y,247*z);continue}
   if(x<-128*z||x>W+128*z||y<-68*z||y>H+68*z)continue;
   const t={region:id,marker:true,pic:128};
   marker(t,x,y,clock(left(state.projects[id].end)));badges.push(t)
  }
  if(selectedLot!==null&&!state.projects[selectedLot])paintLot(selectedLot);
 }
 if(z>=.35&&!flat&&!ghost&&!chopMode&&dock.hidden)drawCustomers(true)
}
const dock=$('#dock'),confirmBox=$('#confirm');
let tab=0,page=0,active='',pointerCache=new Map(),pinch=null,pressTimer;
function closeDock(){dock.hidden=true;$('footer').hidden=!!ghost}
function openDock(category=0,index=0){
 stopTool();flat=false;hide();endPlacement();tab=category;page=index;dock.hidden=false;requestDraw();$('footer').hidden=true;
 const per=W<450?3:W<690?4:6;
 const list=shelfFor(tab);if(!list.length){show('catalog');return}
 const total=Math.ceil(list.length/per);if(page>=total)page=0;
 const fresh=newBuilds(tab);
 const firstFresh=list.indexOf(fresh[0]);
 if(fresh.length){state.seenPlans??={};state.seenPlans[tab]=lvl();save()}
 $('#tabs').innerHTML='<button data-go="catalog" class="active" aria-label="بازگشت"><svg width="48%" viewBox="0 0 20 24" fill="currentColor"><path d="M17 0 1 12l16 12Z"/></svg></button><strong>'+groups[tab].name+'</strong><button class="exit" data-go="dismiss" aria-label="بستن">×</button>';
 $('#shelf').innerHTML=railButtons('buildList')+'<div id="buildList">'+list.map(k=>{
  const [name,n,size,lv,cost,t]=defs[k],full=count(k)>=limit(k);
  if(!known(k))return '<button class="card locked" data-go="tip:'+lv+'">'+icon(n)+'<b>سطح '+fa(lv)+'</b></button>';
  const next=full?nextLimit(k):0,need=populationNeeded(k);
  const info=full?(next?'بعدی در سطح '+fa(next):'ظرفیت کامل'):coin(cost);
  const residents=need?'<small class="'+(people()<need?'deficit':'')+'">'+fa(need)+' نفر</small>':
   housing[k]?'<small>افزایش '+fa(housing[k])+' نفر</small>':'';
  return '<button class="card '+(fresh.includes(k)?'novel':'')+'" data-kind="'+k+'"><b>'+name+'</b>'+icon(n)+'<small class="quota">'+quota(k)+'</small>'+(full?'':residents)+'<span class="'+(!full&&state.coins<cost?'short':'')+'">'+info+'</span></button>'
 }).join('')+'</div>';
 railSetup('buildList',page*$('#buildList').clientWidth);
 if(!index&&firstFresh>=0)$('#buildList').children[firstFresh].scrollIntoView({block:'nearest',inline:'nearest',behavior:'instant'});
 $('#dockFoot').innerHTML=purse()+'<small>برای مرور به چپ و راست بکش · برای ساخت روی کارت بزن</small>'
}
function canBuy(k){
 if(k==='fishpond'&&known(k)&&!repaired('bridge'))return 'اول پل رو تعمیر کن.';
 if(isTree(k))return 'نهال رو روی باغ خالی بکش.';
 if(seeds.includes(k))return 'بذر رو روی مزرعه بکش.';
 const [name,,,lv,cost]=defs[k];
 if(!known(k))return name+' در سطح '+fa(lv)+' باز می‌شه.';
 if(k==='barn'||k==='home')return 'این ساختمان از اول در روستا هست.';
 if(!roomForHome(k))return 'حداکثر جمعیت روستا '+fa(housingMax)+' نفره.';
 if(count(k)>=limit(k))return nextLimit(k)?'بعدی در سطح '+fa(nextLimit(k)):'ظرفیت کامل';
 if(people()<populationNeeded(k))return 'جمعیت بیشتری لازمه.';
 if(state.coins<cost&&!(ghost?.k===k&&ghost.gems===buildGems(k)&&state.gems>=ghost.gems))return fa(cost-state.coins)+' سکه کم داری.';
 return ''
}
function endPlacement(){ghost=null;confirmBox.hidden=true;$('footer').hidden=!dock.hidden;requestDraw()}
function targetAt(px,py,k){
 const [u,v]=uniso(...fromScreen(px,py)),size=footprint(k);
 return [u,v].map(c=>Math.round((c-size/2)*8)/8)
}
function newPlacement(k,o,px,py){
 closeProperty();
 deselectLot();
 stopTool();closeDock();$('footer').hidden=true;
 let [x,y]=o?[o.x,o.y]:targetAt(px,py,k);ghost={k,o,x,y};requestDraw()
}
function placeHere(px,py){
 [ghost.x,ghost.y]=targetAt(px,py,ghost.k);requestDraw()
}
function preview(){
 const {k,x,y,o}=ghost,err=reason(k,x,y,o);
 confirmBox.hidden=false;
 confirmBox.innerHTML='<button id="cancel" data-go="cancel" aria-label="لغو">×</button>'+icon(defs[k][1])+'<div>'+defs[k][0]+'<small>'+(err||'برای تغییر جا، روی نقشه بزن')+'</small></div>'+action('place',o?'جابه‌جایی':'تأیید '+(ghost.gems?coin(state.coins)+' + '+hurryLabel(ghost.gems):coin(defs[k][4])),!!err)+
  (o&&k!=='barn'&&defs[k][6]>=0&&!o.busy&&!o.queue.length&&!o.tray?.length?alt('remove:'+o.id,'جمع کردن'):'')
}
function commit(){
 if(!ghost)return;
 let {k,x,y,o}=ghost,err=reason(k,x,y,o);
 if(err){toast(err);return}
 if(o){o.x=x;o.y=y}
 else{
  rewardOrigin({k,x,y});
  if(ghost.gems){state.gems-=ghost.gems;state.coins=0}else state.coins-=defs[k][4];
  if(state.lesson&&k==='plot')state.lesson.built=true;
  const busy=now()+defs[k][5]*60000;
  o={k,x,y,id:++state.uid,rank:1,busy,end:0,queue:[],countOnOpen:true};
  if(workshop(o.k))o.tray=[];
  if(k==='coop')o.solo=true;
  state.objects.push(o);
  toast('ساخت شروع شد. زمان باقی‌مانده '+time(left(busy)))
 }
 endPlacement();tone(1);sync()
}
function pick(px,py){
 if(chopMode){
  const [x,y]=fromScreen(px,py);
  return {wild:[...woodHits].reverse().find(e=>Math.abs(e.x-x)<e.w*.42&&y<e.y+5&&y>e.y-e.w)}
 }
 const [x,y]=fromScreen(px,py),[u,v]=uniso(x,y),ix=Math.floor(u),iy=Math.floor(v);
 if(!flat&&!ghost&&!handId&&$('#seeds').hidden){
  const c=customerHits.find(c=>Math.hypot(c.x-px,c.y-py)<=c.r+3)||
   customerHits.find(c=>Math.abs(c.body-px)<=c.width&&py>=c.top-3&&py<=c.foot+5);
  if(c&&(!at(u,v)||at(u,v).k==='path')&&!badges.some(t=>Math.hypot(t.sx-px,t.sy-py)<24))return {customer:c.id}
 }
 if(!flat&&!ghost&&$('#seeds').hidden&&!handId&&(ix===24||iy>=40&&Math.abs(u-24.5)<3||
    !at(u,v)&&((Math.abs(x-crossing[0])<69&&Math.abs(y-crossing[1])<37)||(Math.abs(x-port[0])<80&&Math.abs(y-port[1])<54))))return {water:true,work:Math.hypot(x-crossing[0],y-crossing[1])<120?'bridge':Math.hypot(x-port[0],y-port[1])<130?'port':''};
 const direct=at(u,v);
 if(direct&&direct.k!=='path'){
  const [a,b]=pos(direct);
  if(flat||bed(direct)||Math.abs(x-a)/64+Math.abs(y-b)/34<.61)return {o:direct}
 }
 let b=[...badges].reverse().find(t=>Math.hypot(t.sx-px,t.sy-py)<(t.region!=null?26:clamp(z*19,12,25)));
 if(b)return b;
 if(direct&&direct.k!=='path')return {o:direct};
 let hit=[...hits].reverse().find(h=>h.o.k!=='path'&&!crop(h.o.k)&&y>h.top&&y<h.y&&Math.abs(h.x-x)<h.w*.36);
 return hit||{o:direct,region:direct?undefined:zone(ix,iy)}
}
function tap(pt){
 if(handId&&!pt.o)closeHand();
 if(!chopMode&&pt.o?.k==='home'){if(!flat)show('achievements');return}
 if(!flat&&!chopMode&&pt.o?.k==='barn'){show(state.store.busy?'storage':'bag');return}
 if(!flat&&!chopMode&&opening(pt.o)){inaugurate(pt.o);return}
 if(!flat&&!chopMode&&openingLot(pt.region)){openLand(pt.region);return}
 if(!$('#property').hidden)closeProperty();
 if(selectedLot!==null){const same=pt.region===selectedLot;deselectLot();if(same||pt.o||pt.customer!=null||state.land.includes(pt.region))return}
 if(flat){
  if(pt.o){newPlacement(pt.o.k,pt.o);preview()}
  return
 }
 if(chopMode){if(pt.wild)clearWild(pt.wild);else stopTool();return}
 if(pt.water){if(!tryWaterOpening(pt))show('water');return}
 if(pt.customer!=null){show('customer:'+pt.customer);return}
 if(pt.o?.k==='path'&&!pt.o.busy){stopTool();return}
 if(pt.o){
  if(bed(pt.o)&&!pt.o.busy&&!pt.o.end){openSeeds(null,pt.o);return}
  if(!pt.o.busy&&(livestock[pt.o.k]||bed(pt.o))){openHand(pt.o);return}
  if(!pt.o.busy&&workshop(pt.o.k)){openShop(pt.o);return}
  if(ready(pt.o)){harvest(pt.o);return}
  propertyBar(pt.o);return
 }
 const id=pt.region;if(id===undefined||id<0)return;
 if(!dock.hidden){closeDock();requestDraw()}
 else if(!state.land.includes(id)&&!handId)inspectLot(id);
 else closeHand()
}
let propertyId=0,propertyStamp='';
function closeProperty(){propertyId=0;$('#property').hidden=true}
function propertyBar(o){
 stopTool();closeDock();
 propertyId=o.id;
 const box=$('#property'),k=o.k,next=o.rank+1,can=housing[k]&&o.rank<maxRank(o);
 const siblings=state.objects.filter(p=>p.k===k),j=siblings.indexOf(o);
 const arrow=(step,text)=>siblings.length>1?alt('property:'+siblings[(j+step+siblings.length)%siblings.length].id,text):'';
 const label=defs[k][0],gems=gemCost(o);
 const detail=can?'ارتقای '+label+' از سطح '+fa(o.rank)+' به '+fa(next)+
  small('افزایش ظرفیت از '+fa(residents(o,false))+' به '+fa(residents(o,false)+housing[k])+' نفر'):label;
 const action=o.busy?opening(o)?act('openBuilding:'+o.id,'افتتاح',false,'inaugurate'):
  countdown(o.busy)+act('rushBuilding:'+o.id,hurryLabel(gems),gems>state.gems,'gemPay'):
  can?act('improve:'+o.id,'↑',false,'upgradeArrow'):k==='market'?alt('orders','سفارش‌ها'):k==='home'?alt('level','سطح روستا'):alt('move:'+o.id,'جابه‌جایی');
 propertyStamp=[o.busy,gems,state.gems,!!opening(o)].join();
 box.innerHTML=arrow(1,'›')+'<div>'+ (o.busy?label:detail)+'</div>'+action+arrow(-1,'‹');
 box.hidden=false
}
function begin(e){
 if(!booted||portrait()||dialog.open||pulling||e.button>0)return;
 const card=e.target.closest('#buildList .card');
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
 if(!$('#seeds').hidden&&!chopMode&&!card&&!ghost){
  const valid=bed(hit.o)&&(seedMode==='harvest'?crop(hit.o.k)&&ready(hit.o):!hit.o.end&&seedMode&&selectable(hit.o,seedMode));
  if(valid){drag.type='brush';drag.visited=new Set();drag.total=0;stroke(x,y);return}
  stopTool();drag.hit={};
 }
 if(!flat&&!card&&hit.o&&hit.o.k!=='home'&&!ghost)pressTimer=setTimeout(()=>{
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
 if(Math.hypot(d.x-x,d.y-y)>(d.type==='card'&&e.pointerType==='touch'?14:6)){
  clearTimeout(pressTimer);
  if(d.type==='card'&&Math.abs(x-d.x)>Math.abs(y-d.y)*1.5&&$('#buildList').scrollWidth>$('#buildList').clientWidth){
   d.type='browse';d.scroll=$('#buildList').scrollLeft
  }
  if(d.type==='card'&&!d.kind){d.type='blocked';return}
  if(d.type==='card'){
   if(!askBuild(d.kind)){d.type='blocked';return}
   newPlacement(d.kind,null,x,y);d.type='placing'
  }
  if(flat&&!ghost&&d.hit.o&&d.hit.o.k!=='home'&&d.type==='pending'){
   newPlacement(d.hit.o.k,d.hit.o);d.type='placing'
  }
  if(d.type==='pending'){
   const [gx,gy]=ghost?screen(...pos(ghost)): [0,0];
   d.type=ghost&&Math.abs(d.x-gx)<80*z*defs[ghost.k][2]&&Math.abs(d.y-gy)<95*z*defs[ghost.k][2]?'placing':'pan'
  }
 }
 if(d.type==='browse'){
  const list=$('#buildList');pressedButton=null;
  if(d.kind&&y<list.getBoundingClientRect().top-12){
   list.scrollLeft=d.scroll;
   const err=canBuy(d.kind);if(err){toast(err);d.type='blocked';return}
   newPlacement(d.kind,null,x,y);d.type='placing'
  }else list.scrollLeft=d.scroll+d.x-x
 }
 if(d.type==='brush'&&outsideSeeds(y)){stroke(x,y)}
 if(d.type==='pan'){if(selectedLot!==null)deselectLot();cx-=(x-d.oldX)/z;cy-=(y-d.oldY)/z;constrain();requestDraw()}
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
 if(d.type==='brush'){strokeEnd(d);return}
 if(d.type==='card'){
  if(!d.kind)return;
  if(!askBuild(d.kind))return;
  suggestPlacement(d.kind)
 }else if(d.type==='placing'&&ghost)preview();
 else if(d.type==='pending'){
  if(ghost){placeHere(e.clientX,e.clientY);preview()}
  else tap(d.hit)
 }
}
function suggestPlacement(k,gems=0){
  newPlacement(k,null,W/2,H*.5);ghost.gems=gems;
  let [u,v]=[ghost.x,ghost.y];
  for(let dist=0;dist<9;dist++)for(let dx=-dist;dx<=dist;dx++)for(let dy=-dist;dy<=dist;dy++){
   if(!reason(ghost.k,u+dx,v+dy)){ghost.x=u+dx;ghost.y=v+dy;preview();return}
  }
  preview()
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
 return '<div class="loot">'+Object.entries(req).map(([i,v])=>'<span title="'+goods[i][0]+'">'+icon(+i)+ratio(state.bag[i]||0,v)+'</span>').join('')+'</div>'
}
function upgrade(o){
 const r=o.rank;
 if(o.k==='barn')return {materials:{187:r+1,188:r+1},lv:Math.min(50,r+1),cost:0,minutes:Math.min(240,10*r)};
 if(housing[o.k]){
  const size=o.k==="villa"?3:1;
  return {materials:{191:r*size,189:r*(size+1)},lv:defs[o.k][3]+r*2-1,cost:165*r*size,minutes:5*r*size}
 }
 return {materials:r===1?{114:2}:{99:r-1,189:r-1},
  lv:Math.max(r*2,defs[o.k][3]+r,r>1?9:1),cost:(85+Math.floor(defs[o.k][4]*.52))*r,minutes:[0,20,60,150][r]}
}
// Delivery XP is awarded once, independently of the coins for a direct stock sale.
const orderXP=req=>Math.min(60,Math.ceil(price(req)/5.6)+Object.entries(req).reduce(
 (sum,[n,q])=>sum+q*Math.floor(goods[n][4]/6),0));
const reward=req=>Math.round(price(req)*1.45);
let hudVersion='';
function hud(){
 updateBalances();townHUD();
 const key=[state.trains?.map(t=>!!t?.end&&!left(t.end)),state.sound].join('|');
 $('.ledger [data-go=bag]').classList.toggle('inaugurate',!!opening(state.store));
 if(key===hudVersion)return;
 hudVersion=key;
 $('#count').hidden=!state.trains?.some(t=>t?.end&&!left(t.end));
 $('#sound').innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path fill="currentColor" stroke="none" d="M1 8H6L13 2V22L6 16H1Z"/>'+(state.sound?'<path d="M16 8Q20 12 16 16M19 4Q26 12 19 20"/>':'<path d="M16 9L22 15M16 15L22 9"/>')+'</svg>';
}
function closePage(){
 if(active==='spot')return returnFromSpot();
 if(active.startsWith('cargo:')||active==='supplies'&&supplies?.back?.startsWith('cargo:')){
  supplies=null;show('cart');return
 }
 hide()
}
function hide(){
 returnShop=0;
 if(active==='spot')stopSpot();
 if(active==='supplies')supplies=null;
 if(active==='account'||active==='ranking')cloud.close();
 if(active==='profile'&&(state.lesson?.built||state.lesson?.fed)){delete state.lesson;save()}
 if(dialog.open&&active==='promotion:'+state.promotions?.[0]){state.promotions.shift();save()}
 checkout=null;if(feedback.parentNode===dialog){feedback.querySelectorAll('[data-mirror]').forEach(e=>e.remove());document.body.append(feedback)}if(dialog.open)dialog.close();active='';requestDraw()
}
function show(route){
 if(route.startsWith('object:')){
  const o=find(+route.split(':')[1]);
  if(o){hide();tap({o})}
  return
 }
 if(route==='profile'&&cloud.online)route='account';
 if(route==='bag'&&active.startsWith('shop:'))returnShop=+active.split(':')[1];
 if(/^(item|retrieve):/.test(route)){
  const [page,id]=route.split(':');
  const count=(page==='retrieve'?state.carry:state.bag)[id]||0;
  tradeQty=Math.max(1,Math.floor(count/3))
 }
 if(route!=='spot')stopSpot();
 $('#message').className='';
 if(!route.startsWith('offer:'))checkout=null;

 stopTool();closeDock();active=route;render();if(!dialog.open){dialog.showModal();dialog.append(feedback);(document.activeElement===document.body?null:document.activeElement)?.blur()}$('#content').scrollTop=0
}
function countdown(end){return '<bdi data-until="'+end+'">'+clock(left(end))+'</bdi>'}
function render(){
 $('#coach').hidden=true;
 const bookOffset=$('.bookList')?.scrollLeft;
 const oldRecipe=$('.recipeCards')?.scrollLeft||0;
 const oldRail=$('.rail')?.scrollLeft,oldMissions=$('.missions')?.scrollLeft||0;
 let [kind,arg]=active.split(':'),i=+arg,title='',body='';
 dialog.className=kind==='book'||kind==='cart'?'wide':kind==='shop'?'factory':['catalog','festival','prizes','daily','store','gems','bag','carry'].includes(kind)?'wide':kind==='customer'?'buyer':'';
 switch(kind){
 case 'supplies':title='تأمین کسری با الماس';body=supplyView();break;
 case 'population':
  title='نیاز به جمعیت بیشتر';
  body=intro('برای ساخت '+defs[arg][0]+' به '+fa(populationNeeded(arg))+' نفر نیاز داری. جمعیت روستا رو با ساخت یا ارتقای خانه بیشتر کن.')+
   ratio(people(),populationNeeded(arg))+'<br>'+act('category:3','ساخت خانهٔ جدید')+' '+alt('housing','ارتقای خانه‌ها');break;
 case 'housing':title='افزایش جمعیت';body=housingOptions();break;
 case 'shortage':{
  const gems=buildGems(arg);
  title='استفاده از الماس';
  body=intro('برای ساخت '+defs[arg][0]+'، '+fa(defs[arg][4]-state.coins)+' سکه کم داری. کسری رو با الماس می‌پردازی؟')+
   act('payBuild:'+arg,hurryLabel(gems),gems>state.gems,'gemPay')+' '+alt('close','انصراف');break
 }
 case 'water':title='از رودخانه تا خزر';body=waterView();break;
 case 'spot':title='تبلیغ داخلی گیله‌جا';body=spotView();break;
 case 'shop':title=defs[find(i).k][0];body=shopView(find(i));break;
 case 'daily':title='هفت روز در گیله‌جا';body=dailyView();break;
 case 'gems':case 'store':title='فروشگاه روستا';body=storeView(kind==='store'?arg:kind);break;
 case 'offer':{const pack=packs.find(p=>p.sku===arg);title=pack.name;body=purchaseView(pack);break}
 case 'exchange':
  title='مبادله در روستا';body=balance()+intro('هر الماس رو به ۱۵ سکهٔ بازی تبدیل کن.')+act('convert','تبدیل یک الماس',state.gems<1)+' '+alt('store:daily','هدیهٔ روزانه')+' '+alt('store:coins','فروشگاه');break;
 case 'catalog':title='ساخت‌وساز';body=catalog();break;
 case 'customer':title='سفارش اهالی';body=customerPanel(i);break;
 case 'festival':case 'prizes':title='جشن شالیزار';body=eventPanel(kind);break;
 case 'achievements':dialog.className='wide';title='دستاوردهای روستا';body=achievements();break;
 case 'people':title='اهالی گیله‌جا';body=populationPanel();break;
 case 'uproot':{
  const o=find(i);if(!garden(o)||!o.seed||o.busy||ready(o)){body=alt('object:'+i,'بازگشت');break}
  title='تعویض نهال';body=icon(output(o),'hero')+intro('درخت فعلی و زمان رشدش از دست می‌ره. قطعهٔ باغ باقی می‌مونه.')+act('clearTree:'+i,'خالی کردن باغ')+' '+alt('object:'+i,'انصراف');break}
 case 'remove':{
  const o=find(i);if(crop(o.k)&&count(o.k)===1){title='آخرین مزرعه';body=intro('برای تأمین بذر و درآمد روستا یک قطعهٔ کشت نگه دار.')+act('object:'+i,'بازگشت');break}title='جمع کردن '+defs[o.k][0];body=intro('این سازه حذف می‌شه و '+fa(Math.floor(defs[o.k][4]/2))+' سکه پس می‌گیری. محصول برداشت‌نشده از بین می‌ره.')+act('sellObject:'+i,'تأیید جمع کردن')+' '+alt('object:'+i,'برگشت');break}
 case 'orders':
  title='بازار روستا';
  body=marketView();break;
 case 'cart':title='راه‌آهن گیلان';body=stationView();break;
 case 'cargo':title='بارگیری واگن';body=cargoView(i,+active.split(':')[2]);break;
 case 'book':title='راهنمای روستا';body=bookView(arg);break;
 case 'bag':case 'carry':
  title=kind==='carry'?'بار قبلی · بیرون از انبار':used()>=capacity()?'انبار پُره':'انبار روستا';
  body=warehouse(kind==='carry');break;
 case 'storage':title='افزایش ظرفیت انبار';body=storageView();break;
 case 'improve':{
  const o=find(i);if(!o||animalPen(o.k)){hide();return}title='ارتقای '+defs[o.k][0]+(o.rank<4?' به رتبهٔ '+fa(o.rank+1):'');
  body=upgradeView(o);break}
 case 'item':case 'retrieve':{
  seeGood(i);
  const [name,value,lv,k,t,req]=goods[i];
  const prev=kind==='retrieve';
  if((prev?state.carry:state.bag)[i]>0){
   title=prev?'انتقال یا فروش':'چند تا می‌فروشی؟';
   body=tradeView(i,prev);break
  }
  title=name;
  if(k==='season')body=icon(i,'hero')+intro('ابزار رو از قطار، جایزه‌های فصل یا گاهی از برداشت و سفارش بگیر.')+act('prizes','جایزه‌های فصل');
  else body=icon(i,'hero')+intro(defs[k][0]+' · سطح '+fa(lv)+' · '+time(t*60))+(req?loot(req):'')+intro('ارزش هر واحد '+coin(value))+act('locate:'+k,'محل تولید');
  break}
 case 'level':case 'promotion':
  title=kind==='level'?'اطلاعات سطح بعدی':'ارتقای سطح';
  body=levelView(kind==='promotion'?i:0);break;
 case 'account':case 'ranking':title=kind==='account'?'حساب آنلاین':'رتبه‌بندی روستاها';body=cloud.view();break;
 case 'profile':
  title='نام روستا';
  body=icon(40,'hero')+'<div class="villageForm"><input id="villageName" maxlength="14" autocomplete="off" dir="auto" enterkeyhint="done" aria-labelledby="heading" placeholder="اسم روستات رو بنویس">'+act('name','تأیید')+' '+alt('close','بعداً')+'</div>';break;
 case 'help':
  title='راهنمای گیله‌جا';
  body=act('book','راهنمای تصویری')+' '+(demo?'':alt('account','حساب آنلاین')+' '+(cloud.online?'':alt('profile','نام روستا'))+' '+alt('learn','آموزش روی نقشه'))+'<div class="switcher">'+icon(75)+'<div>'+act('demo',demo?'برگشت به مزرعهٔ من':'روستای آزمایشی سطح ۱۵')+small('ذخیرهٔ این دو روستا جداست.')+'</div></div>'+row(111,'خوراک و برداشت',small('روی دام یا کشت بزن. خوراک یا ابزار پایین صفحه رو روی یک ردیف بکش. بعد از هر برداشت، دوباره خوراک بده.'))+row(78,'کارگاه',small('کارت محصول رو به جای خالی ردیف پایین بکش. روی محصول آماده در ردیف بالا بزن تا به انبار بره. علامت + برای افزودن جاست.'))+row(84,'جشن شالیزار',small('در بخش مأموریت‌ها نشان بگیر. جایزه‌ها رو تا پایان جشن دریافت کن. بلیط طلایی با پرداخت تومانی برای همین فصل فعاله.'))+row(70,'سفارش اهالی',small('مشتری‌ها در سراسر روستا منتظرن. روی حبابش بزن. تیک سبز یعنی موجودی کافیه.'))+row(0,'برداشت و کشت گروهی',small('روی مزرعه بزن و بذر یا داس رو روی قطعه‌ها بکش.'))+row(29,'گردش در دره',small('با انگشت روی نقشه بکش و با دو انگشت زوم کن. دکمهٔ خانه تو رو به مرکز روستا برمی‌گردونه.'))+
   row(28,'ساخت و کاشت',small('کارت رو روی زمین بکش یا انتخاب کن و روی زمین بزن. جای سبز آزاده. بعد از تأیید سکه کم می‌شه. برای جابه‌جایی روی سازه نگه دار.'))+
   row(0,'برداشت و تولید',small('برای برداشت روی محصول آماده بزن. قطعهٔ خالی رو لمس کن و کیسهٔ بذر رو روی اون بکش. هزینه برای هر قطعه جدا حساب می‌شه. مرغ، گاو و بز برای هر نوبت خوراک می‌خوان.'))+
   row(182,'رودخانه و خزر',small('پل از سطح ۱۵، ماهیگیری از ۱۷، استخر از ۲۹ و اسکله از ۳۴ باز می‌شن.'),act('water','رودخانه'))+
   row(190,'قطار باربری',small('هر چهار واگن رو بار بزن. بعد از برگشت قطار، ابزار رو تحویل بگیر. خط‌ها در سطح‌های ۴، ۱۳ و ۲۴ باز می‌شن.'))+
   row(76,'انبار و فروش',small('با میخ و جعبهٔ چوبی ظرفیت تنها انبار روستا رو بالا ببر. روی کالا بزن، تعداد رو با دکمه‌ها یا نوار تنظیم کن و قیمت کل رو ببین. بار قبلی از نسخهٔ قدیمی اومده و جداست. برای انتقالش اول جا باز کن.'))+
   row(10,'خرید زمین',small('روی قطعهٔ جنگلی و بعد روی تبر بزن. پس از پرداخت سکه، تبر و طناب، زمان پاکسازی شروع می‌شه. بعد از پایان کار، روی روبان بزن تا زمین باز بشه.'))+
   row(127,'طناب و باغداری',small('تبر و طناب از فصل و گاهی از برداشت، تولید و تحویل سفارش می‌رسن. از کشاورزی باغ بساز و نهال رو از پایین روی باغ خالی بکش. هر برداشت باغ رو خالی می‌کنه. برای کاشت دوباره نهال بخر.'))+
   row(12,'پیشرفت',small('برداشت محصول و تحویل سفارش به اهالی تجربه می‌ده. روی شمارهٔ سطح در بالا سمت چپ بزن تا پیشرفت و محصول‌های سطح بعد رو ببینی. برای ارتقا روی سازه بزن. زمان‌ها با بستن بازی هم می‌گذرن.'))+
   '<br>'+intro(saved?'بازی آفلاینه و پیشرفت فقط روی همین دستگاه ذخیره می‌شه.':'مرورگر اجازهٔ ذخیره نمی‌ده.')+act('close','برگشت به روستا');break
 }
 const wagon=kind==='cargo'||kind==='supplies'&&supplies?.back?.startsWith('cargo:');
 if(wagon){
  dialog.className='wide';
  body='<div class="railWindow"><div inert>'+stationView()+'</div><div class="railShade"><section class="waybill"><h2>'+title+'</h2>'+body+'</section></div></div>';
  title='راه‌آهن گیلان'
 }
 dialog.dataset.page=wagon?'cart':kind;$('#heading').textContent=title;$('#content').innerHTML=body;
 if(kind==='catalog'){$('.catalog').onscroll=planArrows;requestAnimationFrame(planArrows)}
 if($('.recipeCards')){railSetup('recipeList',oldRecipe);updateTimer(find(i))}
 if($('.rail')){
  const rail=$('.rail'),next=rail.querySelector('.claimable,.step:not(.reached)')?.closest('.step')||rail.lastElementChild;
  rail.scrollLeft=oldRail??Math.max(0,next.offsetLeft-rail.offsetLeft-next.offsetWidth)
 }
 if($('.missions'))$('.missions').scrollLeft=oldMissions;
 if($('#villageName'))$('#villageName').value=state.name||'';
 if(kind==='profile'||kind==='account')requestAnimationFrame(fitKeyboard);
 if($('.bookList')){
  $('.bookList').scrollLeft=bookOffset||0;
  $('.bookList .selected')?.scrollIntoView({block:'nearest',inline:'nearest'})
 }
}
// Legacy delivery IDs are retained for settlement of saves made before the railway.
const routes=[['انزلی',{0:8,16:2},40,4],['لاهیجان',{17:2,24:1},90,9],['فومن',{19:2,20:1},150,11],['ماسوله',{25:2,18:1},240,14],
 ['رشت',{114:8,3:2},25,4],['ماسال',{99:2,117:2},50,5],['رودسر',{4:4,97:1},65,6],['چابکسر',{2:6,83:2},80,7],
 ['آستارا',{134:4,20:1},100,13],['لنگرود',{121:2,136:1},145,13],['رودبار',{170:4,173:1},180,13],['صومعه‌سرا',{96:3,95:6},210,13]];
const destinations=['تهران','آستارا','روسیه','کرج','تبریز','قزوین','مشهد','بندر انزلی','قم','ساری','بندرعباس','اصفهان'];
const trainLevels=[4,13,24],trainMinutes=[30,60,90];
const sample=arr=>arr[Math.floor(Math.random()*arr.length)];
// Prefer goods whose entire production chain exists in this village.
function localProduct(n){
 if(!unlocked(n))return false;
 const [, , ,k,,ingredients]=goods[n];
 if(k==='season')return false;
 if(n==176&&repaired('bridge'))return true;
 const source=seeds.includes(k)?'plot':isTree(k)?'garden':k;
 if(!complete(source))return false;
 if(livestock[k]&&!localProduct(livestock[k].feed))return false;
 return !ingredients||Object.keys(ingredients).every(localProduct)
}
function nextTrain(i,previous=[]){
 // Four distinct, producible goods. A new season or a reload never rerolls freight.
 const eligible=Object.keys(goods).map(Number).filter(n=>goods[n][3]!=='season'&&unlocked(n)&&
   (n!==176||repaired('bridge'))&&(!goods[n][5]||Object.keys(goods[n][5]).every(unlocked)));
 const local=eligible.filter(localProduct);
 const available=local.length>=4?local:eligible;
 const cars=[];
 for(let j=0;j<4;j++){
  const pool=available.filter(n=>!cars.some(c=>c.n===n));
  const others=pool.filter(n=>!previous.some(c=>c.n===n));
  const n=sample(j===0&&others.length?others:pool);
  const q=Math.max(1,Math.min(5,Math.round((24+i*12)/goods[n][1])));
  cars.push({n,q,loaded:false})
 }
 return {cars,end:0,destination:sample(destinations.filter(d=>d!==state.trains?.[i]?.destination))}
}
function prepareTrains(){
 let changed=false;
 state.trains??=[];
 trainLevels.forEach((level,i)=>{
  if(state.trains[i]&&!state.trains[i].destination){state.trains[i].destination=sample(destinations);changed=true}
  if(lvl()>=level&&!state.trains[i]){state.trains[i]=nextTrain(i);changed=true}
 });
 return changed
}
function engine(i){
 const wheel=(x,r)=>`<g transform="translate(${x} ${92-r})"><g class="wheel">
  <circle r="${r}" fill="#192329" stroke="#151b1b"/><circle r="${r-2}" fill="#522219" stroke="#aba499" stroke-width="1.8"/>
  ${Array.from({length:6},(_,j)=>`<path transform="rotate(${j*30})" d="M0 ${4-r}V${r-4}" stroke="#c65a31" stroke-width="2.4"/>`).join('')}
  <circle r="4.3" fill="#d2a15d" stroke="#432a20"/><circle r="2" fill="#5b3e31"/>
 </g></g>`;
 const steel='steel'+i,brass='brass'+i,paint='enamel'+i;
 const finish=(id,a,b,c)=>`<linearGradient id="${id}" x2="0" y2="1"><stop stop-color="${a}"/><stop offset=".27" stop-color="${b}"/><stop offset="1" stop-color="${c}"/></linearGradient>`;
 return `<div class="engine"><i></i><svg viewBox="0 0 174 95" aria-hidden="true"><defs>
 ${finish(steel,'#0e1e27','#57616a','#131b1c')}${finish(brass,'#ad6922','#ffe8a5','#975322')}${finish(paint,'#164e52','#43958a','#073036')}
 </defs>
 <path fill="#13232c" d="M12 82 25 61h144v12H26l-4 9Z"/>
 <path fill="url(#${steel})" stroke="#101c27" d="M38 35 33 12h20l-5 23zM30 7h26v6H30zM72 34V23a8 8 0 0 1 16 0v11"/>
 <path fill="url(#${brass})" d="M31 10h24v4H31zm6 16h13v6H37zm33-3h20v5H70z"/>
 <path fill="url(#${paint})" stroke="#143639" stroke-width="2" d="M20 61V42Q20 30 33 30h84v31Z"/>
 <path fill="url(#${steel})" d="M17 60V41Q17 30 27 30h10v30Z"/>
 <path fill="url(#${paint})" stroke="#19303a" stroke-width="2" d="M107 13h52v49h-52z"/>
 <path fill="url(#${steel})" stroke="#17232b" stroke-width="2" d="M100 13q0-9 10-9h45q10 0 10 9Z"/>
 <path stroke="#db9750" stroke-width="2" d="M99 13h67M39 54h116M51 30v28m21-28v28m23-28v28"/>
 <path fill="url(#${brass})" stroke="#e9b574" stroke-width="2" d="M114 20h15v19h-15zM137 20h15v19h-15z"/>
 <path fill="#192b3a" d="M115 21h13l-13 13zm23 0h13l-13 13z"/>
 <path stroke="#ffc669" d="M111 43h44v13h-44z" fill="#184b46"/>
 <text x="133" y="52" text-anchor="middle" fill="#ffdb95" font-size="9" font-weight="bold">۰${fa(i+1)}</text>
 <circle cx="18" cy="39" r="7" stroke="#3b241b" stroke-width="4"/><circle cx="18" cy="39" r="6" fill="#fff6bb" stroke="#e6ac50" stroke-width="2"/>
 <path d="M12 59h151v7H12L4 81h17" fill="#af4228" stroke="#50241b" stroke-width="1.8"/>
 <path d="M13 60h148M12 67l-6 13m11-13-5 13m10-13-4 13" stroke="#f59a54" stroke-width="1.7"/>
 ${wheel(35,11)}${wheel(68,17)}${wheel(106,17)}${wheel(144,17)}
 <path stroke="#36251e" stroke-width="6" d="M68 79h76"/><path stroke="#e5cbaa" stroke-width="3" d="M68 78h76"/>
 </svg></div>`
}
function whistle(){
 if(!state.sound)return;
 tone();
 if(!audio)return;
 const t=audio.currentTime;
 for(const f of [440,554,660]){
  const o=audio.createOscillator(),g=audio.createGain();
  o.frequency.setValueAtTime(f,t);o.frequency.linearRampToValueAtTime(f*.91,t+.85);
  g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(.035,t+.09);g.gain.exponentialRampToValueAtTime(.0001,t+1);
  o.connect(g);g.connect(audio.destination);o.start();o.stop(t+1)
 }
}
function stationView(){
 prepareTrains();
 const legacy=Object.entries(state.freight).map(([id,c])=>left(c.end)?countdown(c.end):act('collect:'+id,'بار قدیمی · '+coin(c.value))).join('');
 return legacy+'<div class="station">'+trainLevels.map((lv,i)=>{
  const t=state.trains[i];
  if(!t)return '<section class="track locked"><b>خط '+fa(i+1)+' · سطح '+fa(lv)+'</b></section>';
  const away=left(t.end)>0,departing=away&&now()-t.start<4300;
  const cars=t.cars.map(({n,q,loaded},j)=>'<button class="freight '+(loaded?'loaded':'')+'" data-go="cargo:'+i+':'+j+'" '+(loaded?'disabled':'')+' aria-label="'+goods[n][0]+' × '+fa(q)+'">'+icon(n)+'<b class="'+(!loaded&&(state.bag[n]||0)<q?'deficit':'')+'">'+(loaded?'✓':'× '+fa(q))+'</b></button>').join('');
  const status=away?countdown(t.end):t.end?act('receive:'+i,'دریافت '+icon(t.prize)+' × '+fa(i+1)):fa(trainMinutes[i])+' دقیقه';
  const underway=away?'<span class="onRail">در راه · '+t.destination+'</span>':'';
  return '<section class="track">'+underway+'<div style="animation-delay:-'+(departing?now()-t.start:0)+'ms" class="train '+(away?departing?'leaving':'away':t.end?'returning':'')+'">'+engine(i)+cars+'</div><aside>خط '+fa(i+1)+' · '+t.destination+'<br>'+status+'</aside></section>'
 }).join('')+'</div>'
}
function cargoView(i,j){
 const c=state.trains[i]?.cars[j];if(!c)return '';
 return '<div class="routeLabel">خط '+fa(i+1)+' · واگن '+fa(j+1)+' · مقصد '+state.trains[i].destination+'</div>'+
  '<div class="manifestItem">'+icon(c.n)+'<strong>'+goods[c.n][0]+'</strong>'+ratio(state.bag[c.n]||0,c.q)+'</div>'+
  act('loadCar:'+i+':'+j,enough({[c.n]:c.q})?'بارگیری':'تأمین کسری',c.loaded)+' '+alt('cart','انصراف')
}
function loadCar(i,j){
 const t=state.trains[i],c=t?.cars[j];
 if(active!=='cargo:'+i+':'+j||!c||t.end||c.loaded||!unlocked(c.n))return;
 if(!enough({[c.n]:c.q}))return offerSupplies({[c.n]:c.q});
 take({[c.n]:c.q});c.loaded=true;
 if(t.cars.every(c=>c.loaded)){
  t.start=now();t.end=t.start+trainMinutes[i]*60000;
  t.prize=sample([187,188,189,191,127,128]);whistle()
 }
 show('cart')
}
function receiveTrain(i){
 const t=state.trains[i];if(active!=='cart'||!t?.end||left(t.end))return;
 if(used()+i+1>capacity()){show('bag');return}
 state.bag[t.prize]=(state.bag[t.prize]||0)+i+1;
 source={pic:t.prize,point:source?.point||middle(dialog)};
 state.trips=(state.trips||0)+1;record('ship');state.trains[i]=nextTrain(i,t.cars);tone(2);render()
}
function sync(){save();hud();requestDraw()}
// Persist transactions immediately. Only the displayed balances wait for the icons.
const feedback=document.createElement('div');
feedback.id='feedback';feedback.setAttribute('aria-hidden','true');document.body.append(feedback);
const counters={
 stock:{icon:'.ledger [data-go=bag] svg',text:'#stock'},
 xp:{icon:'#level',text:'.xp small'},
 coins:{icon:'#money i',text:'#money b',pic:8},
 gems:{icon:'.ledger [data-go=gems] i',text:'#gems',pic:85},
 people:{icon:'.ledger [data-go=people] svg',text:'#population'}
};
let shown={},balances=null,account=null,source=null,bonus=0,displayLevel=0,raf=0,nextFlight=0;
const flights=[];
function balanceSheet(){return {coins:state.coins,gems:state.gems,stock:used(),xp:progressXP(),people:people()}}
function rewardOrigin(o,pic){source={point:screen(...pos(o)),pic}}
function middle(el){const b=el.getBoundingClientRect();return [b.x+b.width/2,b.y+b.height/2]}
function writeCounter(k,n){
 const el=$(counters[k].text);
 if(k==='xp'){
  const l=displayLevel,base=levels[l-1],need=levels[l]-base;
  const arc=(need?clamp((n-base)/need,0,1):1)*100+'%';
  $('#level').style.setProperty('--arc',arc);$('#level').textContent=fa(l);
  $('.xp em').style.width=arc;
  el.textContent=need?fa(clamp(Math.round(n-base),0,need))+' / '+fa(need):fa(Math.round(n))
 }else{
  el.textContent=fa(Math.max(0,Math.round(n)))+(k==='stock'?' / '+fa(capacity()):'');
  if(k==='stock')el.classList.toggle('full',n>=capacity())
 }
 const mirror=feedback.querySelector('[data-mirror="'+k+'"] b');
 if(mirror)mirror.textContent=el.textContent
}
function resetCounters(){
 cancelAnimationFrame(raf);stepBalances.cross=0;raf=nextFlight=bonus=0;flights.length=0;feedback.replaceChildren();
 account=state;balances=balanceSheet();shown={...balances};displayLevel=lvl();source=null;
 for(const k in counters)writeCounter(k,shown[k])
}
function pulse(k){
 const el=$(counters[k].icon);
 if(dialog.open){
  const card=el.closest('button');
  let twin=feedback.querySelector('[data-mirror="'+k+'"]');
  if(twin)twin.remove();
  twin=document.createElement('div');twin.dataset.mirror=k;
  const b=card.getBoundingClientRect();
  twin.style.cssText='left:'+b.left+'px;top:'+b.top+'px;width:'+b.width+'px;height:'+b.height+'px';
  twin.innerHTML=(k==='xp'?'<i class="xpStar"></i>':el.outerHTML)+'<b dir="ltr"></b>';
  feedback.append(twin);
  twin.animate([{opacity:1},{opacity:1,offset:.75},{opacity:0}],{duration:940}).onfinish=()=>twin.remove()
 }
 el.getAnimations().forEach(a=>a.cancel());
 el.animate([{scale:1},{scale:1.32,filter:'brightness(1.38)',offset:.32},{scale:1}],{duration:320})
}
function announceLevel(){
 // The reward is already saved. Wait for the last parcel and the current gesture.
 requestAnimationFrame(presentPromotion)
}
function presentPromotion(){
 const next=state.promotions?.[0];
 if(state.lesson||!next||displayLevel<next||flights.length||dialog.open||drag||pulling||ghost||!dock.hidden||flat||selectedLot!==null||portrait()||document.hidden)return;
 show('promotion:'+next)
}
function fly(k,delta,pic,from,start){
 const def=counters[k],target=$(def.icon);
 const node=document.createElement('div');
 node.className='parcel '+(k==='xp'?'pointsFly':k)+(delta<0?' cost':'');
 const symbol=k==='xp'?'<i class="xpStar"></i>':k==='people'?target.outerHTML:icon(pic??def.pic);
 node.innerHTML=symbol+'<b dir="ltr">'+(delta>0?'+':'−')+fa(Math.abs(delta))+'</b>';
 feedback.append(node);
 const [x,y]=from,[tx,ty]=middle(target),p=k==='xp'?-1:1;
 const lift=Math.min(H*.19,105),bend=p*Math.min(W*.135,165);
 const frames=[];
 for(let i=0;i<=30;i++){
  const t=i/30,f=t*t*(3-2*t),arc=Math.sin(t*Math.PI);
  const a=x+(tx-x)*f+clamp(bend*arc,-x*(1-f)*.82,(W-x)*(1-f)*.82);
  const b=y+(ty-y)*f-Math.min(lift,y*.39)*arc;
  const scale=.33+.73*Math.sin(Math.PI*t)**.66;
  frames.push({transform:'translate3d('+a+'px,'+b+'px,0) translate(-50%,-50%) scale('+scale+')',opacity:Math.min(1,9*t,12*(1-t))})
 }
 if(delta<0)frames.reverse();
 const duration=delta<0?610:k==='xp'?1060:945;
 node.animate(frames,{duration,delay:Math.max(0,start-performance.now()),fill:'both'});
 flights.push({node,k,delta,at:start+duration,applied:0})
}
function stepBalances(t){
 raf=0;
 const changed=new Set();
 for(let i=flights.length-1;i>=0;i--){
  const f=flights[i],elapsed=t-f.at;
  if(elapsed<0)continue;
  if(f.node){f.node.remove();f.node=null;if(!changed.has(f.k))pulse(f.k)}
  const part=f.delta*(1-(1-Math.min(1,elapsed/(f.k==='xp'?435:212)))**2);
  shown[f.k]+=part-f.applied;f.applied=part;changed.add(f.k);
  if(part===f.delta)flights.splice(i,1)
 }
 for(const k of changed){
  if(!flights.some(f=>f.k===k))shown[k]=balances[k];
  writeCounter(k,shown[k])
 }
 // Leave the completed arc on screen before applying overflow to the next ring.
 if(shown.xp>=levels[displayLevel]){
  if(!stepBalances.cross)stepBalances.cross=t;
  if(t-stepBalances.cross>=128){
   displayLevel++;stepBalances.cross=0;writeCounter('xp',shown.xp);pulse('xp');announceLevel()
  }
 }else stepBalances.cross=0;
 if(flights.length||stepBalances.cross)raf=requestAnimationFrame(stepBalances);else presentPromotion()
}
function updateBalances(){
 if(account!==state||!booted||reduced.matches||document.hidden||portrait()){
  resetCounters();return
 }
 const next=balanceSheet(),t=performance.now();
 const [x,y]=source?.point||[W*.5,H*.59];
 const point=[clamp(x,35,W-35),clamp(y,H*.29,H-18)];
 const start=clamp(nextFlight,t,t+440);
 let moved=false;
 for(const k in counters){
  const delta=next[k]-balances[k]-(k==='coins'?bonus:0);
  if(!delta)continue;
  if(k==='stock'&&(delta<0||source?.pic==null)){
   shown[k]+=delta;writeCounter(k,Math.max(0,shown[k]));continue
  }
  fly(k,delta,k==='stock'?source.pic:null,point,start+(k==='xp'?74:0));moved=true
 }
 if(bonus){fly('coins',bonus,8,[W/2,H*.43],start+1610);moved=true}
 if(moved){nextFlight=start+130;if(!raf)raf=requestAnimationFrame(stepBalances)}
 bonus=0;source=null;balances=next;
 writeCounter('stock',Math.max(0,shown.stock))
}
let waking=false;
function resumeVillage(){
 if(!booted||document.hidden||portrait()||waking)return;
 waking=true;
 requestAnimationFrame(()=>{
  waking=false;
  if(document.hidden)return;
  if(W!==innerWidth||H!==innerHeight)resize();
  refresh();requestDraw()
 })
}
for(const surface of [canvas,air])surface.addEventListener('contextrestored',resumeVillage);
document.addEventListener('visibilitychange',()=>{
 if(!booted)return;
 if(document.hidden){
  if(pulling){clearTimeout(pulling.hold);pulling.float.remove();pulling=null}
  $('#recipeInfo')?.remove();if($('#seedInfo'))$('#seedInfo').hidden=true;
  $('#seeds').classList.remove('applying');drag=null;
  pointerCache.clear();clearTimeout(pressTimer);pinch=null;pressedButton=null;
  document.querySelectorAll('.aim').forEach(el=>el.classList.remove('aim'));
  save();resetCounters()
 }else resumeVillage()
});
window.addEventListener('pageshow',resumeVillage);
// One roll per collected batch, workshop item or sale. Keep a guaranteed find pending when full.
function findSupply(weight){
 state.findProgress=Math.min(60,state.findProgress+weight);
 if(used()>=capacity()||state.findProgress<60&&Math.random()>=weight*.02)return;
 const tools=[127,128,187,188,189,191];
 const least=Math.min(...tools.map(id=>state.bag[id]||0));
 const pool=tools.filter(id=>(state.bag[id]||0)===least);
 const n=pool[Math.floor(Math.random()*pool.length)];
 state.bag[n]=(state.bag[n]||0)+1;state.findProgress=0;
 toast('پیدا کردی! یک '+goods[n][0]+' به انبار رفت.')
}
function clearBed(o){o.end=0;delete o.seed;delete o.mature}
function harvest(o){
 if(workshop(o.k))return takeTray(o,0);
 if(!ready(o)||!state.objects.includes(o))return;
 const n=output(o),q=amount(o);
 if(used()+q>capacity()){toast('برای این برداشت '+fa(used()+q-capacity())+' جای دیگه لازم داری.');return false}
 clearBed(o);
 if(state.lesson)state.lesson.harvested=true;
 seeGood(n);state.harvest++;record('item'+n,q);record('harvest',q);state.bag[n]=(state.bag[n]||0)+q;
 findSupply(1);rewardOrigin(o,n);tone(1);award(3+Math.floor(goods[n][4]/8));sync();return true
}
function run(route){
 let [go,arg,extra]=route.split(':'),i=+arg,o=i===-1?state.store:find(i);
 switch(go){
 case 'openWater':if(tryWaterOpening({work:arg}))render();break;
 case 'property':if(o)propertyBar(o);break;
 case 'openBuilding':if(o&&propertyId===i)inaugurate(o);break;
 case 'rushBuilding':if(o&&propertyId===i&&o.busy){speed(o);propertyBar(o)}break;
 case 'payBuild':{
  const gems=buildGems(arg);
  if(active!=='shortage:'+arg||!gems||state.gems<gems||people()<populationNeeded(arg))return;
  hide();suggestPlacement(arg,gems);break
 }
 case 'openStore':if(active==='storage'){inaugurate(state.store);render()}break;
 case 'rushStore':if(active==='storage'&&left(state.store.busy)&&state.gems>=gemCost(state.store)){
  state.gems-=gemCost(state.store);state.store.busy=now();tick();render()
 }break;
 case 'works':case 'castLine':case 'catchFish':case 'shore':case 'sail':case 'unload':waterAction(go,arg);break;
 case 'cloud':return cloud.run(arg);
 case 'close':closePage();break;
 case 'watch':return startSpot(arg,+extra);
 case 'collectAd':return collectAd();
 case 'scrollPlans':{
  const list=$('.catalog');list.scrollBy({left:i*(list.firstElementChild.offsetWidth+parseFloat(getComputedStyle(list).columnGap)),behavior:reduced.matches?'auto':'smooth'});break
 }
 case 'badge':{
  if(active!=='achievements')return;
  const row=honors()[i],rank=state.badges?.[i]||0;
  if(!row||rank!==+extra||!(row[2]>=row[3][rank]))return;
  (state.badges??={})[i]=rank+1;state.gems+=rank+1;
  const scroll=$('.honors').scrollLeft;render();$('.honors').scrollLeft=scroll;break
 }
 case 'skipLesson':delete state.lesson;break;
 case 'learn':hide();stopTool();resetView();state.lesson={};break;
 case 'name':{
  const value=$('#villageName').value.trim().slice(0,14);
  if(value){state.name=value;$('#player span').textContent=value}
  delete state.lesson;hide();break
 }
 case 'hand':hide();openHand(o);break;
 case 'unhand':closeHand();break;
 case 'handSpeed':{
  const free=o&&crop(o.k)&&!o.busy&&!ready(o)&&left(o.end)>0&&left(o.end)<=60;
  speed(o);
  if(free&&ready(o)){
   const distance=a=>(a.x-o.x)**2+(a.y-o.y)**2;
   const next=state.objects.filter(a=>{
    if(!crop(a.k)||a.busy||!left(a.end)||left(a.end)>60)return false;
    const [x,y]=screen(...pos(a));
    return x>0&&x<W&&y>0&&y<H
   }).sort((a,b)=>distance(a)-distance(b))[0];
   openHand(next||o)
  }else if(!dialog.open)openHand(o);
  break
 }
 case 'shop':openShop(o);break;
 case 'workNext':nextShop(i,+extra);break;
 case 'pickRecipe':chooseRecipe(i,+extra);break;
 case 'put':enqueue(o,selected);break;
 case 'takeReady':
  if(active!=='shop:'+i||!dialog.open||!o)return;
  if(takeTray(o,+extra))render();
  else if(used()>=capacity())show('bag');
  break;
 case 'slot':extend(o,extra);break;
 case 'fast':finishWork(o);break;
 case 'offer':offer(arg);break;
 case 'tryStore':if(!demo){switchVillage();offer(arg)}break;
 case 'confirmPack':confirmPack(arg);break;
 case 'convert':if(active==='exchange'&&state.gems>0){state.gems--;state.coins+=15;render()}break;
 case 'dailyClaim':claimDay();break;
 case 'sound':state.sound=!state.sound;break;
 case 'guide':{
  const n=state.objects.find(ready)||state.objects.find(t=>crop(t.k)&&!t.end);
  if(n){focus(...pos(n),Math.max(1,z));if(!ready(n))show('object:'+n.id);else toast('روی محصول آماده بزن.')}break}
 case 'in':zoom(z*1.25);break;
 case 'out':zoom(z/1.25);break;
 case 'demo':switchVillage();break;
 case 'home':hide();closeDock();stopTool();flat=false;resetView();break;
 case 'map':explore();break;
 case 'cancelLot':deselectLot();break;
 case 'build':show('catalog');break;
 case 'category':openDock(i);break;
 case 'reap':openSeeds('harvest');break;
 case 'seed':openSeeds(null);break;
 case 'slide':{
  const el=document.getElementById(arg);
  el?.scrollBy({left:+extra*el.clientWidth*.78,behavior:reduced.matches?'auto':'smooth'});break
 }
 case 'finishTool':stopTool();break;
 case 'layer':setEdit(!flat);break;
 case 'chop':beginChop();break;
 case 'hurry':speed(o);break;
 case 'gold':offer(goldPass.sku);break;
 case 'mission':claimMission(i);break;
 case 'prize':claimPrize(i,extra);break;
 case 'tip':toast('اول به سطح '+fa(i)+' برس.');break;
 case 'dismiss':closeDock();requestDraw();break;
 case 'tab':openDock(i);break;
 case 'cancel':endPlacement();break;
 case 'place':commit();return;
 case 'locate':{
  hide();
  if(isTree(arg)){
   const tree=state.objects.find(o=>garden(o)&&o.seed===arg);
   const empty=state.objects.find(o=>garden(o)&&!o.busy&&!o.seed);
   if(tree){focus(...pos(tree),Math.max(z,.95));show('object:'+tree.id)}
   else if(empty&&known(arg)){focus(...pos(empty),Math.max(z,.9));openSeeds(arg,empty)}
   else openDock(0);
   break
  }
  const src=state.objects.find(n=>n.k===arg||n.seed===arg);
  if(!src&&seeds.includes(arg)){const empty=state.objects.find(n=>crop(n.k)&&!n.busy&&!n.end);if(empty){focus(...pos(empty),Math.max(z,.8));openSeeds(null,empty)}else openDock(0);break}if(src){focus(...pos(src),Math.max(.95,z));show('object:'+src.id)}
  else {const g=groups.findIndex(v=>v.list.includes(arg));if(g<0||!known(arg))break;openDock(g,Math.floor(shelfFor(g).indexOf(arg)/(W<450?3:W<690?4:6)))}break}
 case 'move':if(!o||o.k==='home')return;hide();focus(...pos(o),Math.max(z,.8));newPlacement(o.k,o);preview();break;
 case 'sellObject':
  if(!o||o.k==='barn'||defs[o.k][6]<0||o.busy||o.queue.length||o.tray?.length||crop(o.k)&&count(o.k)<=1)return;
   state.coins+=Math.floor(defs[o.k][4]/2);state.objects=state.objects.filter(x=>x!==o);hide();break;
 case 'clearTree':
  if(active!=='uproot:'+i||!garden(o)||!o.seed||o.busy||ready(o))return;
  clearBed(o);openSeeds(null,o);break;
 case 'sow':
  if(!bed(o)||o.end||o.busy)return;
  openSeeds(null,o);break;
 case 'harvest':hide();harvest(o);return;
 case 'upgrade':startUpgrade(o);break;
 case 'buySupplies':case 'backSupplies':finishSupply(go==='buySupplies');break;
 case 'inspectLot':if(i===selectedLot){renderLot(i);requestDraw()}break;
 case 'buy':buyLot(i);break;
 case 'supplyLot':buyLot(i,true);break;
 case 'rushLot':rushLot(i);break;
 case 'quantity':adjustTrade(tradeQty+i);return;
 case 'sell':case 'restore':confirmTrade(i,go==='restore');break;
 case 'swap':case 'deliver':leave(i,go==='deliver');break;
 case 'loadCar':loadCar(i,+extra);break;
 case 'receive':receiveTrain(i);break;
 case 'collect':{
  const c=state.freight[i];if(!c||left(c.end))return;
  state.coins+=c.value;delete state.freight[i];record('ship');render();tone(2);break}
 case 'inspect':{
  const tip=$('#medalTip');if(!tip)break;
  const same=tip.dataset.key===arg;
  tip.hidden=same&&!tip.hidden;
  tip.dataset.key=arg;tip.innerHTML=explain(arg);break}
 default:show(route)
 }
 tone();sync()
}
let pressedButton=null,lastTouch=-Infinity;
function trackCatalog(e){
 const p=pressedButton;
 if(!p?.rail||p.id!==e.pointerId)return;
 const dx=p.x-e.clientX;
 if(!p.swipe&&Math.abs(dx)<14)return;
 p.swipe=true;p.rail.scrollLeft=p.left+dx
}
document.addEventListener('pointermove',trackCatalog);
document.addEventListener('pointerdown',e=>{
 if(e.pointerType==='mouse')lastTouch=-Infinity;
 const button=e.target.closest('button[data-go]');
 pressedButton=null;
 if(e.pointerType!=='touch'||!button)return;
 const rail=button.closest('.catalog');
 pressedButton={button,x:e.clientX,y:e.clientY,id:e.pointerId,rail,left:rail?.scrollLeft};
 if(rail)button.setPointerCapture(e.pointerId)
});
function activate(button){
 if(!booted||portrait()||!button||button.disabled)return;
 if(button.id==='player'&&(state.lesson?.built||state.lesson?.fed)&&!state.name&&!ghost){show('profile');return}
 if(ghost&&!['cancel','place','in','out','home'].includes(button.dataset.go))endPlacement();
 source={point:middle(button)};run(button.dataset.go);source=null
}
document.addEventListener('pointerup',e=>{
 const p=pressedButton;pressedButton=null;
 if(e.pointerType!=='touch'||p?.id!==e.pointerId||p.swipe||Math.hypot(e.clientX-p.x,e.clientY-p.y)>(p.rail?14:12))return;
 lastTouch=performance.now();activate(p.button)
});
document.addEventListener('pointercancel',()=>pressedButton=null);
document.addEventListener('click',e=>{
 if(e.detail&&(e.sourceCapabilities?.firesTouchEvents||e.pointerType==='touch'||performance.now()-lastTouch<460))return;
 activate(e.target.closest('button[data-go]'))
});
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&!portrait()){if(flat)setEdit(false);endPlacement();closeDock();stopTool()}});
// WebViews can resize the layout viewport or just pan the visible part.
function fitKeyboard(){
 if(!dialog.open||!['profile','account'].includes(active))return;
 const view=window.visualViewport;
 const h=Math.min(innerHeight,view?.height||innerHeight);
 dialog.style.setProperty('--view-h',h+'px');
 dialog.style.setProperty('--view-top',(view?.offsetTop||0)+'px');
 dialog.toggleAttribute('data-small',h<290&&!!dialog.querySelector('input'));
 const field=document.activeElement;
 if(field?.matches('#panel input'))field.scrollIntoView({block:'nearest',inline:'nearest',behavior:'instant'})
}
window.visualViewport?.addEventListener('resize',fitKeyboard);
window.visualViewport?.addEventListener('scroll',fitKeyboard);
window.addEventListener('resize',fitKeyboard);
dialog.addEventListener('focusin',()=>requestAnimationFrame(fitKeyboard));
dialog.addEventListener('keydown',e=>{
 if(e.target.matches("#villageName,#onlineName")&&e.key==='Enter'&&!e.isComposing&&e.keyCode!==229){
  e.preventDefault();if(e.repeat)return;
  if(e.target.id==='villageName')run('name');
  else activate($('.net [data-go="cloud:rename"],.net [data-go="cloud:create"]'))
 }
});
dialog.addEventListener('cancel',e=>{e.preventDefault();closePage()});
// A synthetic click after opening a modal may land on the backdrop on slower devices.
let pressedBackdrop=false;
document.addEventListener('pointerdown',e=>{pressedBackdrop=e.target===dialog},true);
dialog.addEventListener('click',e=>{if(pressedBackdrop&&e.target===dialog)closePage();pressedBackdrop=false});
let frameKey='';
function refresh(){
 tick();dailyEntry();hud();updateDetails();presentPromotion();guidePlayer();
 if(Object.keys(state.projects).length){
  const p=state.projects[selectedLot];
  if(p){
   const b=$('#lot .lotTime bdi');
   if(b)b.textContent=clock(left(p.end));
   if($('#lot .lotGem')?.disabled!==(state.gems<rushCost(p))||lotButton.dataset.price!==String(rushCost(p))){
    renderLot(selectedLot);lotButton.dataset.price=String(rushCost(p))
   }
  }
  requestDraw()
 }
 const key=state.objects.map(o=>o.busy?left(o.busy):livestock[o.k]?left(o.end):workshop(o.k)?o.tray.length+':'+o.queue.length:bed(o)?artFor(o)+':'+Math.floor(growth(o)*120):ready(o)?1:0).join(',');
 if(key!==frameKey){frameKey=key;requestDraw()}
 if(dialog.open&&!pulling){
  if(active==='festival'||active==='prizes'){if(!$('#eventClock')||$('#eventClock').dataset.end!==String(state.event.until))render();updateEventClock()}
  for(const el of dialog.querySelectorAll('[data-until]')){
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
 const loaded=()=>showProgress(Math.floor(++count*94/(img.length+Object.keys(marks).length+2)));
 try{
  const images=[$('.valley'),...img,...Object.values(marks)].map(a=>a.decode().then(loaded));
  const font=document.fonts.load('900 24px Vazir').then(loaded);
  await Promise.race([Promise.all([...images,font]),new Promise((_,reject)=>{
   timer=setTimeout(()=>reject(new Error('Asset loading timed out')),45000)
  })]);
  prepareTerrain();
  initFour();$('#player span').textContent=state.name||'گیله‌جا';resize();tick();readyArt=true;sync();
  await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));
  showProgress(100);$('#loadText').textContent='روستا آماده است';
  await sleep(Math.max(200,1450-(performance.now()-beginTime)));
  booted=true;$('#farm').inert=false;splash.classList.add('done');
  setTimeout(()=>splash.remove(),350);
  refresh();setInterval(()=>{if(!document.hidden)refresh()},1000);cloud.start();
  if(!saved)toast('ذخیره‌سازی در این مرورگر در دسترس نیست.')
 }catch(error){
  console.error(error);
  $('#loadText').textContent='روستا بارگذاری نشد.';
  $('#progress').hidden=true;$('#percent').hidden=true;$('#retry').hidden=false
 }finally{clearTimeout(timer)}
}
const groups=[
 {name:'کشاورزی',pic:79,list:['plot','coop','garden','cow','mill','goat','fishpond','hive']},
 {name:'غذایی',pic:80,list:['kitchen','grocer','dairy','oven','cafe']},
 {name:'تزئینی',pic:57,list:['path','flower','tree','pink','poplar','well','pond','oak']},
 {name:'مسکونی',pic:75,list:['cottage','villa']},
 {name:'صنعتی',pic:77,list:['saw','quarry','dryer','loom']},
];
for(const group of groups)group.list.sort((a,b)=>defs[a][3]-defs[b][3]);
let flat=false,chopMode=false,seedMode=null,customerHits=[],woodHits=[];
const removed=new Set(state.cleared);
function quota(k){return '<bdi dir="ltr">'+fa(count(k))+' / '+fa(limit(k))+'</bdi>'}
const buildGems=k=>Math.ceil(Math.max(0,defs[k][4]-state.coins)/15);
function askBuild(k){
 if(!roomForHome(k)||!known(k)||count(k)>=limit(k)||k==='fishpond'&&!repaired('bridge')){
  toast(canBuy(k));return false
 }
 if(people()<populationNeeded(k)){closeDock();show('population:'+k);return false}
 if(buildGems(k)){closeDock();show('shortage:'+k);return false}
 return true
}
function housingOptions(){
 const choices=state.objects.filter(o=>['villa','cottage'].includes(o.k)&&!o.busy&&o.rank<4);
 return choices.map(o=>row(defs[o.k][1],defs[o.k][0]+' · سطح '+fa(o.rank),small('افزایش جمعیت · '+fa(housing[o.k])+' نفر'),act('improve:'+o.id,'ارتقا'))).join('')+
  (choices.length?'':intro('خانه‌ای برای ارتقا نداری.'))+alt('category:3','ساخت خانهٔ جدید')
}
const benefit=k=>({cottage:'۳ نفر به جمعیت روستا اضافه می‌شن.',villa:'۸ نفر به جمعیت روستا اضافه می‌شن.',barn:'هر رتبهٔ انبار ۱۰ جای تازه می‌ده.'}[k]);
function purse(){return '<span class="purse">'+coin(state.coins)+'</span><span class="purse">'+fa(state.gems)+icon(85)+'</span>'}
function newBuilds(category){
 const seen=state.seenPlans?.[category]||1,l=lvl();
 if(l<=seen)return [];
 return groups[category].list.filter(k=>known(k)&&(defs[k][3]>seen||maxAt(k,l)>maxAt(k,seen)))
}
function planArrows(){
 const list=$('.catalog');if(!list)return;
 const room=list.scrollWidth-list.clientWidth;
 for(const d of [-1,1]){
  const b=$('[data-go="scrollPlans:'+d+'"]');b.hidden=room<=1;
  b.disabled=d===1?list.scrollLeft>=room-1:list.scrollLeft<=1
 }
}
window.addEventListener('resize',planArrows);
function catalog(){
 const cats=[3,0,1,4,2];
 return '<div class="catalog">'+cats.map(n=>{
  const group=groups[n],list=group.list.filter(known),first=Math.min(...group.list.map(k=>defs[k][3]));
  const pic=n===0?42:group.pic;
  return '<button class="'+(newBuilds(n).length?'novel':'')+'" data-go="category:'+n+'">'+icon(pic)+'<strong>'+group.name+'</strong><small>'+(list.length?fa(list.length)+' مدل':'از سطح '+fa(first))+'</small></button>'
 }).join('')+'</div><div class="catalogInfo"><button hidden class="planArrow" data-go="scrollPlans:1" aria-label="سمت راست">›</button>'+purse()+(lvl()>=3?alt('chop','پاکسازی'):'')+'<button hidden class="planArrow" data-go="scrollPlans:-1" aria-label="سمت چپ">‹</button></div>'
}
// The array order is also the permanent key of each three-star award.
function honors(){
 return [
  [114,'خوشه‌چین گیلان',state.harvest,[20,200,1200],'محصول از مزرعه و کارگاه جمع کن'],
  [41,'کاسب بازار رشت',state.sales,[5,50,250],'سفارش اهالی رو تحویل بده'],
  [74,'آبادگر محله',state.builds,[4,18,55],'سازهٔ تازه افتتاح کن'],
  [29,'از جنگل تا روستا',Math.max(0,state.land.length-4),[1,8,24],'قطعه زمین پاکسازی کن'],
  [190,'راهیِ انزلی',state.trips||0,[1,12,60],'قطار بفرست و بار برگشت رو بگیر'],
  [76,'کلیددار انبار',state.store.rank-1,[1,4,10],'بار ظرفیت انبار رو بیشتر کن'],
  [75,'همسایه‌های تازه',people(),[15,45,95],'نفر رو در روستا جا بده'],
  [137,'باغدار رودبار',complete('garden'),[1,3,6],'باغ در روستا داشته باش']
 ]
}
function achievements(){
 return '<div class="honors">'+honors().map(([pic,label,n,steps,text],i)=>{
  const rank=state.badges?.[i]||0,target=steps[Math.min(rank,2)],done=rank===3,claim=!done&&n>=target;
  const stars=steps.map((_,j)=>'<span class="'+(j<rank?'lit':'')+'">★</span>').join('');
  return '<article><div class="stars">'+stars+'</div><div class="seal">'+icon(pic)+'</div><h3>'+label+'</h3>'+
   '<p>'+fa(target)+' '+text+'</p><div class="ribbonMeter"><div style="width:'+Math.min(100,n*100/target)+'%"></div><bdi dir="ltr">'+fa(Math.min(n,target))+' / '+fa(target)+'</bdi></div>'+
   (done?'<b>هر سه ستاره رو گرفتی</b>':claim?act('badge:'+i+':'+rank,'دریافت '+fa(rank+1)+icon(85)):'<b>جایزه '+fa(rank+1)+icon(85)+'</b>')+'</article>'
 }).join('')+'</div>'
}
function populationPanel(){
 return intro('جمعیت روستا '+fa(people())+' از '+fa(housingMax)+' نفر')+['cottage','villa'].filter(k=>known(k)||complete(k)).map(k=>row(defs[k][1],defs[k][0]+' × '+fa(complete(k)),small(benefit(k)))).join('')+'<br>'+act('category:3','ساخت خانه')+' '+alt('housing','ارتقای خانه‌ها')
}
function setEdit(enabled){
 endPlacement();closeDock();stopTool();flat=enabled;
 $('#farm').classList.toggle('editing',enabled);$('#editBar').hidden=!enabled;requestDraw()
}
function stopTool(){
 closeProperty();
 if(selectedLot!==null)deselectLot();
 closeHand();
 seedTarget=null;seedMode=null;chopMode=false;$('#seeds').hidden=true;$('footer').hidden=!!ghost||!dock.hidden;requestDraw()
}
let seedTarget=null;
// All horizontal lists use physical left/right coordinates, even inside RTL panels.
function railButtons(id){
 return [-1,1].map(d=>'<button hidden class="railArrow" data-go="slide:'+id+':'+d+'" aria-label="سمت '+(d<0?'چپ':'راست')+'"><svg viewBox="0 0 24 24" width="70%"><path d="'+(d<0?'M16 4L8 12L16 20':'M8 4L16 12L8 20')+'" fill="none" stroke="currentColor" stroke-width="4" stroke-linecap="round"/></svg></button>').join('')
}
function railSetup(id,left=0){
 const el=document.getElementById(id);
 const arrows=el.parentElement.querySelectorAll('.railArrow');
 el.onscroll=()=>{
  const max=el.scrollWidth-el.clientWidth;
  arrows.forEach((b,j)=>{b.hidden=max<2;b.disabled=j?el.scrollLeft>=max-1:el.scrollLeft<=1})
 };
 el.scrollLeft=left;el.onscroll();requestAnimationFrame(el.onscroll)
}
function outsideSeeds(y){
 const r=$('#seeds').getBoundingClientRect();
 return $('#seeds').classList.contains('applying')||y<r.top||y>r.bottom
}
function openSeeds(k=null,target=null){
 closeHand();const entering=$('#seeds').hidden;
 if(k&&k!=='harvest'&&!choicesFor(target).includes(k))return;
 hide();closeDock();flat=false;chopMode=false;seedMode=k;if(target&&target!==seedTarget)bedPulse=performance.now();seedTarget=target;$('footer').hidden=false;
 const bar=$('#seeds');bar.hidden=false;
 const section=choicesFor(target),scroll=entering?0:$('.seedRow')?.scrollLeft||0;
 bar.innerHTML='<div id="seedInfo" hidden></div><div class="seedTop">'+(target?(crop(target.k)&&target.rank<4?alt('improve:'+target.id,'ارتقا'):''):alt('reap','داس'))+
 '<strong>'+(k==='harvest'?'داس رو روی محصول رسیده بکش':k?'روی هر قطعهٔ خالی بکش · هر بار '+fa(seedCost(k))+' سکه':garden(target)?'نهال رو روی باغ خالی بکش':'کیسهٔ بذر رو روی مزرعه بکش')+'</strong></div><div class="seedStrip">'+railButtons('seedList')+'<div class="seedRow" id="seedList">'+section.map(v=>{
  const n=seedPic(v);
  return '<button class="'+(v===k?'chosen':'')+newGood(defs[v][7])+'" data-seed="'+v+'"><span class="sack">'+icon(n)+'</span><span>'+seedName(v)+'</span><small class="'+(state.coins<seedCost(v)?'deficit':'')+'">'+coin(seedCost(v))+'</small></button>'
 }).join('')+'</div></div>';
 railSetup('seedList',scroll);
 requestDraw()
}
function seedInfo(k){
 const card=$('#seedInfo');if(!card||k==='harvest')return;
 const n=defs[k][7];
 card.hidden=false;card.innerHTML=icon(n)+'<div>'+goods[n][0]+' · در انبار '+fa(state.bag[n]||0)+small(time(delay(seedTarget||{rank:1},n))+' · '+coin(seedCost(k)))+'</div>';
 setTimeout(()=>{if(card.isConnected&&!pulling)card.hidden=true},2000)
}
function plant(o,k){
 if(!bed(o)||o.end||o.busy||!selectable(o,k)||!known(k)||!state.objects.includes(o))return false;
 const price=seedCost(k);
 if(state.coins<price)return false;
 rewardOrigin(o);state.coins-=price;seeGood(defs[k][7]);o.seed=k;o.end=now()+delay(o,output(o))*1000;
 if(crop(o.k)&&state.lesson)state.lesson.planted=true;
 record('sow');scatterFeed(o);tone(3);sync();return true
}
function stroke(x,y,d=drag,released=false){
 const key=d.seed||seedMode;
 const [u,v]=uniso(...fromScreen(x,y)),[a,b]=d.prev||[u,v];
 const steps=Math.max(1,Math.ceil(Math.hypot(u-a,v-b)*3));d.prev=[u,v];
 for(let l=1;l<=steps;l++){
  let o=at(a+(u-a)*l/steps,b+(v-b)*l/steps);
  if(!bed(o)||d.visited.has(o.id)||o.busy||(key==='harvest'?!crop(o.k):!selectable(o,key)))continue;
  // Do not debit tiles passed on the way from a bag to the selected plot.
  if(d.seed&&seedTarget&&!seedTarget.end&&!d.visited.size&&o!==seedTarget&&key!=='harvest'&&(!released||l!==steps))continue;
  d.visited.add(o.id);
  if(key==='harvest'){if(ready(o)&&harvest(o))d.total++}
  else if(plant(o,key))d.total++;
  else if(!o.end&&state.coins<seedCost(key))d.short=true
 }
}
function strokeEnd(d){
 const key=d.seed||seedMode;
 if($('#seedInfo'))$('#seedInfo').hidden=true;
 if(d.total||d.started)stopTool();
 if(d.total&&!d.short)return;
 if(d.short){
  if(key!=='harvest')return offerSupplies({},seedCost(key));
  const done=d.total?fa(d.total)+' قطعه '+(key==='harvest'?'برداشت شد.':'کاشته شد · '+fa(d.total*seedCost(key))+' سکه خرج شد.'):'';
  toast(done+(d.short?' سکه کافی نیست.':''))
 }else toast(key==='harvest'?'داس رو روی محصول رسیده بکش.':isTree(key)?'نهال فقط روی باغ خالی کاشته می‌شه.':'بذر فقط روی مزرعهٔ خالی کاشته می‌شه.')
}
function beginChop(){
 if(lvl()<3){hide();toast('جمع‌آوری چوب از سطح ۳ و سنگ از سطح ۵ باز می‌شه.');return}
 hide();closeDock();seedMode=null;flat=false;chopMode=true;$('footer').hidden=true;
 $('#seeds').hidden=false;$('#seeds').innerHTML='<div class="seedTop">'+icon(26)+'<strong>تبر '+ratio(state.bag[128]||0,1)+' · سنگ '+ratio(state.coins,22)+' سکه</strong><button data-go="finishTool">×</button></div>';requestDraw()
}
function clearWild(e){
 if(state.projects[e.id]||removed.has(e.index)||!adjacent(e.id)||state.land.includes(e.id))return;
 const rock=e.n===53;
 if(lvl()<(rock?5:3)){toast('هنوز سطح کافی نداری.');return}
 if(rock?state.coins<22:!state.bag[128])return offerSupplies(rock?{}:{128:1},rock?22:0);
 if(used()+(rock?1:0)>capacity()){toast('انبار جا نداره.');return}
 source={point:screen(e.x,e.y),pic:rock?27:26};
 if(rock)state.coins-=22;else state.bag[128]--;
 removed.add(e.index);state.cleared.push(e.index);
 const n=e.n===53?27:26;state.bag[n]=(state.bag[n]||0)+1;record('clear');toast(fa(1)+' '+goods[n][0]+' به انبار رفت.');tone(3);sync()
}
const visitorArt=face=>150+face;
// Test checkout is isolated from live progress. All prices are placeholders in tomans.
const packs=[
 ['coins_1500','کیسهٔ سکه',1500,0,1900],['coins_9500','صندوق سکه',9500,0,9900],['coins_25000','گنج روستا',25000,0,21900],
 ['gems_73','چند الماس',0,73,1900],['gems_410','یک مشت الماس',0,410,9900],['gems_950','کیسهٔ الماس',0,950,21900],['gems_2300','صندوق الماس',0,2300,49900],['gems_4900','گنج الماس',0,4900,99900],
 ['bundle_start','شروع کشاورزی',3000,100,6900],['bundle_farm','برداشت پربار',10000,320,20900],['bundle_town','رونق روستا',32000,790,46900]
].map(([sku,name,coins,gems,price])=>({sku,name,coins,gems,price,group:sku.split('_')[0]}));
const goldPass={sku:'gold_season',name:'بلیط طلایی جشن شالیزار',price:11900,coins:0,gems:0,group:'season'};
packs.push(goldPass);
// Local animated sponsor card. Only foreground playback counts, and each
// completed session can settle just once against the original village and job.
const videoLimit=5,spotLength=6000;
let spot=null;
const remainingAds=()=>state.ads?.until>now()?Math.max(0,videoLimit-state.ads.used):videoLimit;
const videoPrizes={coins:[8,25,'سکه'],gems:[85,1,'الماس'],wheat:[114,2,'گندم']};
const adLabel=([,qty,label])=>fa(qty)+' '+label;
const watchButton=(target,label)=>act('watch:'+target,'<i class="playIcon"></i>'+label,!remainingAds(),'watch');
const timerAd=o=>gemCost(o)?watchButton('time:'+o.id,'تا ۵ دقیقه کمتر'):'';
function videoHub(){
 const cards=Object.entries(videoPrizes).map(([k,prize])=>'<article>'+icon(prize[0])+'<b>'+adLabel(prize)+'</b>'+watchButton(k,'تماشا')+'</article>').join('');
 return '<div class="videoHub">'+cards+'</div><div class="adHint">تبلیغ داخلی ۶ ثانیه‌ای · '+(remainingAds()?fa(remainingAds())+' فرصت باقی‌مانده از '+fa(videoLimit):'تا نوبت بعد '+countdown(state.ads.until))+'</div>'
}
function stopSpot(){
 if(spot)clearInterval(spot.clock);
 spot=null
}
function startSpot(kind,id){
 if(spot||!remainingAds())return;
 const o=find(id),job=o&&(workshop(o.k)?o.queue[0]:o);
 const prize=Object.prototype.hasOwnProperty.call(videoPrizes,kind)?videoPrizes[kind]:null;
 let title=prize?adLabel(prize):'',item=null,qty=0;
 if(kind==='time'&&job&&left(job.end)>60)title='کاهش زمان تا ۵ دقیقه';
 if(kind==='feed'&&o&&!stations[o.k]&&livestock[o.k]&&!o.end&&!o.busy){
  item=livestock[o.k].feed;if(state.bag[item]||!visibleGood(item))return;
  qty=1;title='۱ '+goods[item][0]
 }
 if(kind==='wheat'){item=prize[0];qty=prize[1]}
 if(!title||typeof title!=='string')return;
 if(qty&&used()+qty>capacity()){toast('اول توی انبار جا باز کن.');return}
 spot={kind,title,qty,item,job,end:job?.end,o,back:active,hand:handId,owner:state,elapsed:0,last:performance.now()};
 show('spot');spot.clock=setInterval(playSpot,100)
}
function spotView(){
 if(!spot)return '';
 return '<div class="localSpot"><div class="scene">'+icon(101)+'<div><b>جشن شالیزار</b><span>مأموریت‌های روستا رو انجام بده و از مسیر رایگان جایزه بگیر.</span></div></div><progress max="'+spotLength+'" value="'+spot.elapsed+'"></progress><p>جایزهٔ تماشا · '+spot.title+'</p>'+act('collectAd','۶ ثانیه',true,'watch')+'</div>'
}
function playSpot(){
 if(!spot)return;
 const t=performance.now(),dt=t-spot.last;spot.last=t;
 if(document.hidden||portrait()||!dialog.open||active!=='spot')return;
 spot.elapsed+=Math.min(200,dt);
 const p=$('.localSpot progress'),b=$('.localSpot button');if(!p||!b)return;
 p.value=spot.elapsed;b.disabled=spot.elapsed<spotLength;
 b.textContent=b.disabled?fa(Math.ceil((spotLength-spot.elapsed)/1000))+' ثانیه':'دریافت جایزه';
 if(!b.disabled)clearInterval(spot.clock)
}
function returnFromSpot(){
 const prev=spot;hide();
 if(prev?.owner!==state)return;
 if(prev.hand)openHand(find(prev.hand));else if(prev.back)show(prev.back)
}
function collectAd(){
 const s=spot;
 if(!s||s.owner!==state||!dialog.open||active!=='spot'||s.elapsed<spotLength||!remainingAds())return;
 if(s.kind==='time'){
  const job=workshop(s.o.k)?s.o.queue[0]:s.o;
  if(job!==s.job||job.end!==s.end||!left(job.end)){returnFromSpot();toast('محصول آماده شده. فرصتی کم نشد.');return}
  job.end=Math.max(now(),job.end-300000);if(workshop(s.o.k))settle(s.o)
 }else if(s.qty){
  if(used()+s.qty>capacity()){returnFromSpot();toast('انبار جا نداره.');return}
  state.bag[s.item]=(state.bag[s.item]||0)+s.qty
 }else if(s.kind==='gems'||s.kind==='coins')state[s.kind]+=videoPrizes[s.kind][1];
 else return;
 if(!state.ads||state.ads.until<=now())state.ads={until:now()+86400000,used:0};
 state.ads.used++;tone(2);sync();returnFromSpot();toast('جایزه گرفتی · '+s.title)
}
const offers={video:'جایزهٔ تبلیغی',coins:'سکه',gems:'الماس',bundle:'بسته‌های ویژه',daily:'هدیهٔ روزانه'};
const balance=()=>'<span class="balance">'+coin(state.coins)+'　'+fa(state.gems)+icon(85)+'</span>';
const packItems=p=>[p.coins?coin(p.coins):'',p.gems?fa(p.gems)+icon(85):''].filter(Boolean).join(' + ');
function storeView(group){
 const tabs='<div class="storeTabs">'+Object.entries(offers).map(([k,label])=>'<button class="'+(k===group?'chosen':'')+'" data-go="store:'+k+'">'+label+'</button>').join('')+balance()+'</div>';
 if(group==='video')return tabs+videoHub();
 if(group==='daily')return tabs+dailyView();
 const cards=packs.filter(p=>p.group===group).map(p=>'<button class="pack" data-go="offer:'+p.sku+'"><strong>'+p.name+'</strong><div class="treasure">'+icon(p.group==='bundle'||p.price>=21900?101:p.gems?85:8)+(p.price>1900?icon(p.gems?85:8)+icon(p.coins?8:85):'')+'</div><b>'+packItems(p)+'</b><span>'+fa(p.price)+' تومان</span></button>').join('');
 return tabs+'<div class="packRow">'+cards+'</div><div class="storeFoot">'+(demo?'خرید آزمایشی فقط در این روستا انجام می‌شه.':'قیمت‌ها نمونه‌ان. پرداخت واقعی هنوز فعال نیست.')+' '+alt('exchange','تبدیل الماس به سکه')+'</div>'
}
let checkout=null;
const billing={
 // A future provider must supply validated entitlements and a stable transaction ID.
 begin(pack){
  return demo?{sku:pack.sku,season:state.event.until,id:'trial-'+((state.trialSequence||0)+1),mode:'test'}:null
 },
 confirm(ticket){
  if(!demo||ticket?.mode!=='test')return null;
  return {id:ticket.id,sku:ticket.sku}
 }
};
function offer(sku){
 const p=packs.find(v=>v.sku===sku);if(!p)return;
 if(p===goldPass){initFestival();if(state.event.gold){show('prizes');return}}
 checkout=billing.begin(p);
 show('offer:'+sku)
}
function purchaseView(p){
 const pass=p===goldPass;
 return (pass?'<i class="ticket premium">★</i>'+intro('ردیف طلایی تا پایان این فصل · '+fa(p.price)+' تومان')+intro('برای دریافت طناب، ابزار و الماس، نشان‌های هر مرحله رو جمع کن.'):icon(p.gems?85:8,'hero')+intro(packItems(p)+' · '+fa(p.price)+' تومان'))+
 (checkout?intro('فقط به روستای آزمایشی اضافه می‌شه. پولی ازت کم نمی‌شه.')+act('confirmPack:'+p.sku,'تأیید آزمایشی'):intro('پرداخت کافه‌بازار هنوز وصل نشده. خرید رو می‌تونی در روستای آزمایشی امتحان کنی.')+act('tryStore:'+p.sku,'امتحان در روستای آزمایشی'))+
 ' '+alt(pass?'prizes':'store:'+p.group,'برگشت')
}
function confirmPack(sku){
 const ticket=checkout;
 if(!ticket||active!=='offer:'+sku||ticket.sku!==sku||!dialog.open)return;
 checkout=null;
 const result=billing.confirm(ticket),p=packs.find(v=>v.sku===sku);
 if(!result||!p||result.sku!==sku||result.id!=='trial-'+((state.trialSequence||0)+1))return;
 if(p===goldPass){
  if(initFestival()||state.event.gold||state.event.until!==ticket.season){show('prizes');return}
  state.event.gold=true
 }
 state.trialSequence=(state.trialSequence||0)+1;
 state.coins+=p.coins;state.gems+=p.gems;show(p===goldPass?'prizes':'store:'+p.group);tone(2)
}
const gemCost=o=>speedCost(left(o.busy||o.end||o.queue[0]?.end));
const hurryLabel=cost=>cost?fa(cost)+icon(85):'مجانی';
function timerFace(o,end,pic){
 const cost=gemCost(o);
 return '<i class="timeFill"></i>'+icon(pic)+countdown(end)+'<span>'+hurryLabel(cost)+'</span>'
}
function updateTimer(o){
 const el=$(workshop(o.k)?'#panel .timePay .timeFill':'#hand .timePay .timeFill');if(!el)return;
 const q=o.queue[0],end=q?.end||o.end;
 el.style.width=clamp(100-100*left(end)/delay(o,q?.n??output(o)),0,100)+'%'
}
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
 ['item114',114,'گندم برداشت کن',4,10],['sales',10,'سفارش تحویل بده',1,10],['item93',93,'گوجه بچین',4,10],
 ['sow',64,'قطعه بکار',3,10],['item3',3,'تخم‌مرغ بردار',2,10],['clear',26,'مانع پاک کن',3,10],
 ['build',28,'سازهٔ تازه بساز',2,15],['item0',0,'برنج برداشت کن',20,15],['harvest',9,'واحد محصول جمع کن',40,15],
 ['land',29,'قطعه زمین باز کن',1,15],['item1',1,'بادمجان برداشت کن',6,15],['item82',82,'شیر جمع کن',4,15],
 ['upgrade',28,'ارتقا رو تمام کن',1,15],['sales',10,'سفارش تحویل بده',12,15],['item7',7,'کته بپز و بردار',3,15],
 ['item6',6,'میرزاقاسمی بردار',2,15],['item2',2,'برگ چای بچین',8,15],['item99',99,'تخته بساز و بردار',3,10],
 ['ship',190,'بار قطار رو تحویل بگیر',1,15],['item96',96,'باقلاقاتق بردار',2,15],['item83',83,'پنیر تولید و جمع کن',2,10],
 ['item19',19,'کلوچه بپز و بردار',2,15],['sales',10,'سفارش تحویل بده',35,15],['harvest',9,'واحد محصول جمع کن',220,15],
 ['item26',26,'چوب تبریزی بردار',6,15],['item4',4,'نارنج بچین',6,15],['item133',133,'سیب بچین',6,15],['item136',136,'صندوق میوه بساز',2,15],
 ['item176',176,'قزل‌آلا بگیر',6,15],['item170',170,'زیتون رودبار بچین',6,15],
 ['item172',172,'یخ‌دربهشت خمام بگیر',3,15],['item173',173,'زیتون پرورده درست کن',2,15]
];
// Stable mission IDs: append new objectives after legacy tasks. Starter actions
// alone can finish a season, even if a player has no room for more buildings.
for(const [key,pic,text,goals] of [
 ['sow',64,'قطعه بکار',[12,28,48,70]],
 ['harvest',9,'واحد محصول جمع کن',[16,70,120,165]],
 ['item114',114,'گندم برداشت کن',[14,36,64,100]],
 ['item3',3,'تخم‌مرغ بردار',[8,18,30,44]],
 ['sales',10,'سفارش تحویل بده',[5,18,26,45]]
])goals.forEach((q,i)=>missions.push([key,pic,text,q,i===0?10:15]));
for(const [id,g] of Object.entries(goods)){
 if(g[3]==='season'||missions.some(m=>m[0]==='item'+id))continue;
 missions.push(['item'+id,+id,g[0]+' جمع کن',g[5]?2:4,g[4]>=15?15:10])
}
// Append after the product missions: earned indices and existing totals stay
// valid for players partway through a season on the previous scoring scale.
for(const [key,goals] of Object.entries({
 sow:[90,115,140],harvest:[250,300],item114:[130,170,210],item3:[58,72,90],sales:[55,70]
})){
 const [,pic,text]=missions.find(m=>m[0]===key);
 for(const q of goals)missions.push([key,pic,text,q,15])
}
const seasonGoal=500;
const missionCredit=m=>Math.min(m[4],seasonGoal-state.event.score);
function visibleMission(m,i){
 const e=state.event;
 if(e.score>=seasonGoal||!missionVisible(m[0])||e.earned.includes(i))return false;
 return !missions.some((other,j)=>other[0]===m[0]&&other[3]<m[3]&&!e.earned.includes(j))
}
// Score, free reward, premium reward. Preserve the milestone IDs in existing saves.
const prizes=[
 [10,[127,1],[188,2]], [20,[128,1],[127,2]], [40,[8,35],[85,2]],
 [60,[127,1],[127,3]], [90,[191,2],[191,4]], [120,[187,2],[189,3]],
 [160,[188,2],[187,3]], [200,[189,2],[8,250]], [250,[128,2],[85,4]],
 [300,[8,100],[128,4]], [360,[85,2],[188,4]], [420,[127,2],[8,500]],
 [500,[128,2],[127,5]]
];
const rewardName=n=>n===8?'سکه':n===85?'الماس':goods[n][0];
function record(key,value=1){initFestival();let e=state.event;e.log[key]=(e.log[key]||0)+value}
function missionReady(i){let e=state.event;return visibleMission(missions[i],i)&&(e.log[missions[i][0]]||0)>=missions[i][3]&&!e.earned.includes(i)}
function eligible(i,type){
 let e=state.event;return !!prizes[i]&&(type==='free'||type==='gold'&&e.gold)&&e.score>=prizes[i][0]&&!e.claimed.includes(type+i)
}
function claimMission(i){
 if(initFestival()||active!=='festival'||!missions[i]||!missionReady(i)){render();return}
 let e=state.event;e.score+=missionCredit(missions[i]);e.earned.push(i);save();tone(2);render();if($('.missions'))$('.missions').scrollLeft=0
}
function claimPrize(i,type){
 if(initFestival()||active!=='prizes'||!eligible(i,type)){render();return}
 const [n,q]=prizes[i][type==='free'?1:2];
 if(n===8)state.coins+=q;
 else if(n===85)state.gems+=q;
 else{
  if(used()+q>capacity()){
   $('#seasonNote').textContent='برای این جایزه '+fa(used()+q-capacity())+' جای خالی بیشتر در انبار لازم داری.';
   return
  }
  source={point:source?.point||[W/2,H/2],pic:n};
  state.bag[n]=(state.bag[n]||0)+q
 }
 state.event.claimed.push(type+i);save();tone(2);render()
}
function remaining(){
 let t=left(state.event.until),days=Math.floor(t/86400);
 return (days?fa(days)+' روز و ':'')+clock(t%86400)
}
function updateEventClock(){if($('#eventClock'))$('#eventClock').textContent=remaining()}
function eventPanel(tab){
 const e=state.event,pr=tab==='prizes';
 const tabs=['festival','prizes'].map((t,j)=>'<button data-go="'+t+'" class="'+(tab===t?'current':'')+'">'+icon(j?101:10)+(j?'جایزه‌ها':'مأموریت‌ها')+'</button>').join('');
 const header='<div class="seasonTop"><span>'+icon(84)+fa(e.score)+'</span><nav>'+tabs+'</nav><b id="eventClock" data-end="'+e.until+'">'+remaining()+'</b></div>';
 if(!pr&&e.score>=seasonGoal)return header+intro('۵۰۰ نشان گرفتی! فصل کامل شد.')+act('prizes','دریافت جایزه‌ها');
 if(!pr)return header+'<div class="missions">'+missions.map((m,i)=>i).sort((a,b)=>Number(missionReady(b))-Number(missionReady(a))).map(i=>{
  const [key,pic,text,total]=missions[i];
  if(!visibleMission(missions[i],i))return '';
  const v=Math.min(e.log[key]||0,total),points=missionCredit(missions[i]);
  return '<article>'+icon(pic)+'<strong>'+fa(total)+' '+text+'</strong><span class="meter"><em style="width:'+v/total*100+'%"></em><b dir="ltr">'+fa(v)+' / '+fa(total)+'</b></span>'+act('mission:'+i,'+'+fa(points)+icon(84),!missionReady(i))+'</article>'
 }).join('')+'</div>';
 function rewardCard(p,i,type){
  const [n,q]=p[type==='free'?1:2],done=e.claimed.includes(type+i),can=eligible(i,type);
  const label=fa(q)+' '+rewardName(n)+' · '+(done?'گرفتی':can?'دریافت':type==='gold'&&!e.gold?'نیاز به بلیط طلایی':'نیاز به '+fa(p[0])+' نشان');
  return '<button aria-label="'+label+'" class="bonusTile '+type+(done?' claimed':can?' claimable':'')+'" data-go="prize:'+i+':'+type+'" '+(can?'':'disabled')+'>'+icon(n)+'<strong dir="ltr">+'+fa(q)+'</strong><em>'+(done?'✓':can?'بگیر':'')+'</em></button>'
 }
 const pass='<aside><i class="ticket premium">★</i><strong>بلیط طلایی</strong><button data-go="gold" '+(e.gold?'disabled':'')+'>'+(e.gold?'فعال':fa(goldPass.price)+' تومان')+'</button><i class="ticket">★</i><b>رایگان</b></aside>';
 const rail=prizes.map((p,i)=>'<div class="step '+(e.score>=p[0]?'reached':'')+'">'+rewardCard(p,i,'gold')+'<b><span>'+fa(p[0])+'</span>'+icon(84)+'</b>'+rewardCard(p,i,'free')+'</div>').join('');
 return header+'<div class="seasonTrack">'+pass+'<div class="rail">'+rail+'</div></div><div id="seasonNote" role="status">برای دریافت جایزه روی آن بزن. '+(e.gold?'بلیط تا پایان همین فصل فعاله.':'ردیف پایین رایگانه.')+'</div>'
}
function townHUD(){
 const e=state.event;
 $('footer [data-go=build]').classList.toggle('novel',groups.some((g,i)=>newBuilds(i).length));
 $('#season em').textContent=fa(e.score)+' / ۵۰۰';
 $('#season b').hidden=!(missions.some((_,i)=>missionReady(i))||prizes.some((_,i)=>eligible(i,'gold')||eligible(i,'free')));
}
function modelVillage(){
 const s=fresh();delete s.lesson;
 Object.assign(s,{objects:[],uid:0,coins:3840,xp:levels[14],gems:16,orders:[8,5,4],land:lots.filter(id=>id%10>=2&&id%10<6&&id>=20&&id<60),harvest:42,builds:61,sales:14,cleared:[],bag:{26:6,27:2,99:8,136:1,175:2,127:3,0:14,1:6,2:4,3:8,4:7,7:2,16:4,82:12,97:2,114:9,115:9,116:8,117:4,93:5,94:6,95:5}});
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
 for(let y=10;y<=12;y++)for(let x=21;x<24;x++)add(y===10?'orange':'cottage',x,y,0);
 for(let y=8;y<10;y++)for(let x=12;x<18;x++)add('tea',x,y,0);
 for(let x=12;x<16;x++)add(x%2?'grape':'apple',x,10,0);
 for(let x=19;x<=22;x++)add('grove',x,9,x<21?0:280);
 add('garden',19,10);s.store={id:-1,k:'barn',rank:13,queue:[]};s.legacyLevel=15;s.bag[187]=s.bag[188]=4;
 add('grocer',9,8);add('pink',17,10);add('pink',20,10);add('tree',9,12);add('flower',8,13);
 add('loom',8,10);add('tree',11,23);add('pink',14,23);add('pond',9,23);add('well',15,23);
 return s
}
const mainSave=state;
let demo=false,practice=null;
function resetView(){
 if(demo)focus(...iso(16.5,16.5),clamp(Math.min(W/1630,H/985),.35,1.3));
 else if(state.objects.length<=12)focus(...iso(19.2,19.1),defaultZoom());else focus()
}
function switchVillage(){
 save();hide();stopTool();endPlacement();closeDock();flat=false;
 demo=!demo;key=demo?'gilehja-trial-4':cloud.playerKey;cloud.badge();
 if(demo&&!practice){
  try{practice=JSON.parse(localStorage.getItem(key))}catch{}
  if(!practice?.objects)practice=modelVillage()
 }
 state=demo?practice:mainSave;initFour();
 removed.clear();for(const id of state.cleared)removed.add(id);
 $('#player span').textContent=demo?'آزمایشی':state.name||'گیله‌جا';
 tick();hudVersion='';resetView();sync();toast(demo?'روستای آزمایشی · برگشت از منوی ؟':'به گیله‌جا برگشتی.')
}
// Server-free time model. Persist absolute dates, including departures and the active job.
const capIn=o=>Math.min(6,1+o.rank+(o.extraIn||0)),capOut=o=>2+(o.extraOut||0);
const waiting=v=>!v.depart&&now()>=v.arrive;
let handId=0,pulling=null,selected=0,shopStamp='',handStamp='',visitStamp='';
function initFour(){
 migrateLand();
 if(state.progression!==17){
  const before=state.progression===15?previousLevels:state.progression===14?[0,12,42,115,230,430,760,1250,2000,3390]:[...oldLevels];
  while(before.length<levels.length)before.push(before.at(-1)+1550+(before.length-10)*330);
  const old=progressXP(),i=before.filter(x=>x<=old).length-1;
  if(![14,15].includes(state.progression)){
   state.legacyLevel=i+1;
   for(const o of state.objects)if(o.busy&&!o.up)o.precounted=true
  }
  // Keep the original ranking XP, level and relative progress of existing villages.
  const part=(old-before[i])/((before[i+1]||old+1)-before[i]);
  state.levelCredit=levels[i]+Math.floor(part*((levels[i+1]||levels[i])-levels[i]))-state.xp;
  for(const o of state.objects)if(['cottage','villa'].includes(o.k))o.originalRanks=o.rank+(o.up?1:0);
  state.progression=17
 }
 state.freight??={};
 if(state.shipment){
  const route=routes.findIndex(([name])=>name===state.shipment.name);
  state.freight[Math.max(0,route)]=state.shipment;delete state.shipment
 }
 for(const o of state.objects){
  // Keep the paid parcel, planting, rank and absolute deadline of a v8 tree.
  if(o.k==='coop')o.solo=true;
  if(isTree(o.k)){o.seed=o.k;o.k='garden'}
  if(o.k==='plot'&&isTree(o.seed))o.k='garden';
  if(seeds.includes(o.k)){
   if(o.end)o.seed=o.k;
   if(o.k==='tea'&&o.busy&&!o.up){o.seed=o.k;o.end=o.busy+delay(o,output(o))*1000}
   o.k='plot'
  }
 }
 if(!state.seenPlans)state.seenPlans=groups.map(()=>lvl());
 if(!state.newGoods){
  const oldLevel=!(state.version>=9)?[0,24,85,200,395,690,1090,1640,2390,3390,...levels.slice(10)].filter(x=>x<=state.xp).length:lvl();
  state.newGoods=Object.keys(goods).filter(id=>unlocked(id)&&(state.legacyLevel?oldGoodsLevels[id]:goods[id][2])>oldLevel).map(Number)
 }
 if(state.version<11||!state.version){
  if(demo){
   state.xp=Math.max(state.xp,levels[14]);
   for(const o of state.objects)if(o.k==='barn'&&!o.busy)o.rank=4;
   for(const [id,n] of Object.entries({27:2,99:8,127:3,136:1,175:2}))state.bag[id]=Math.max(n,state.bag[id]||0)
  }
  for(const n of [170,171,172,173,174,175,176,177])if(goods[n][2]<=lvl()&&!state.newGoods.includes(n))state.newGoods.push(n)
 }
 state.water??={};state.version=12;initFestival();state.event.score=Math.min(seasonGoal,state.event.score);state.projects??={};state.findProgress??=0;
 state.water.opened??=Object.fromEntries(['bridge','port'].filter(k=>state.water[k]&&!left(state.water[k])).map(k=>[k,true]));
 if(!state.store){
  const old=state.objects.filter(o=>o.k==='barn');
  state.store={id:-1,k:'barn',rank:1+old.reduce((n,b)=>n+(!b.busy||b.up?b.rank:0),0),queue:[]};
  const pending=old.filter(b=>b.busy);
  if(pending.length){
   state.store.busy=Math.max(...pending.map(b=>b.busy));state.store.up=true;
   state.store.pendingRanks=pending.length
  }
  state.objects=state.objects.filter(o=>o.k!=='barn')
 }
 // One canonical warehouse. Rebind the saved object after a JSON round trip.
 state.objects=state.objects.filter(o=>o.k!=='barn');
 const free=(o,x,y)=>{
  const size=footprint(o.k);
  for(let a=Math.floor(x);a<x+size;a++)for(let b=Math.floor(y);b<y+size;b++)
   if(!owned(a,b)||blocked(a,b))return false;
  return !state.objects.some(v=>x<v.x+footprint(v.k)&&x+size>v.x&&y<v.y+footprint(v.k)&&y+size>v.y)
 };
 function locate(o,x,y){
  if(!free(o,x,y)){
   const spots=state.land.flatMap(id=>{
    const [a,b]=lotXY(id);return Array.from({length:16},(_,i)=>[a+i%4,b+Math.floor(i/4)])
   }).sort(([a,b],[c,d])=>Math.hypot(a-x,b-y)-Math.hypot(c-x,d-y));
   const spot=spots.find(([a,b])=>free(o,a,b));
   if(!spot)return false;
   [x,y]=spot
  }
  state.objects.push(Object.assign(o,{x,y}));return true
 }
 if(!count('home')&&locate({id:state.uid+1,k:'home',queue:[],rank:1},18,17))state.uid++;
 locate(state.store,state.store.x??21,state.store.y??19);
 state.kitIssued=true;
 state.daily??={};
 if(!state.visits){
  state.visits=state.orders.slice(0,2).map((order,i)=>({order,face:i,guide:i===0,arrive:now()-4000}));
  state.bag[114]??=4
 }
 for(const v of state.visits){
  if(!jobs[v.order]||!Object.keys(jobs[v.order][1]).every(unlocked))v.order=chooseVisitor().order;
  if(v.walkSeed===undefined){v.walkSeed=Math.random();if(!v.depart)v.arrive=now()-1}
 }
 normalizeStock();
 for(const o of state.objects)if(workshop(o.k)){
  if(!o.tray){o.tray=[];o.extraOut=Math.max(0,o.queue.length-2);for(let i=1;i<o.queue.length;i++)o.queue[i].end=0}
 }
}
function settle(o){
 o.tray??=[];let changed=false,base=now();
 while(o.queue.length){
  const q=o.queue[0];
  if(!q.end){q.end=base+delay(o,q.n)*1000;changed=true}
  if(q.end>now())break;
  // A full tray blocks transfer, never the active timer. Do not accrue
  // offline time for later jobs while the completed one waits here.
  if(o.tray.length>=capOut(o)){
   if(!q.blocked){q.blocked=true;changed=true}
   break
  }
  base=q.blocked?now():q.end;o.tray.push(q.n);o.queue.shift();changed=true
 }
 return changed
}
function takeTray(o,j){
 if(!o.tray||o.tray[j]==null)return;
 if(used()>=capacity())return false;
 settle(o);const [n]=o.tray.splice(j,1);
 seeGood(n);if(!source)rewardOrigin(o,n);else source.pic=n;
 state.bag[n]=(state.bag[n]||0)+1;
 if(state.lesson)state.lesson.harvested=true;
 state.harvest++;record('item'+n);record('harvest');findSupply(3);award(5+Math.floor(goods[n][4]/6));settle(o);tone(1);sync();return true
}
const recipesOf=o=>Object.keys(goods).map(Number).filter(n=>unlocked(n)&&goods[n][3]===o.k&&goods[n][5]).sort((a,b)=>goods[a][2]-goods[b][2]||Number(b===97)-Number(a===97)||goods[a][4]-goods[b][4]);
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
 if(!o||o.busy||!workshop(o.k)||goods[n]?.[3]!==o.k||!goods[n][5])return 'این محصول اینجا تولید نمی‌شه.';
 if(!unlocked(n))return 'در سطح '+fa(goods[n][2])+' باز می‌شه.';
 if(o.queue.length>=capIn(o))return 'ردیف تولید پُره. دکمهٔ + برای اضافه کردن جاست.';
 if(!enough(goods[n][5]))return 'مواد کافی نداری. '+Object.entries(goods[n][5]).filter(([m,q])=>(state.bag[m]||0)<q).map(([m,q])=>fa(q-(state.bag[m]||0))+' '+goods[m][0]).join(' و ')+' کم داری.';
 return ''
}
function shopNote(t){const note=$('#shopNote');if(note){note.textContent=t;note.classList.add('warn')}else toast(t)}
function enqueue(o,n){
 settle(o);const err=canProduce(o,n);
 if(err){
  if(o.queue.length<capIn(o)&&goods[n]?.[3]===o.k&&unlocked(n)&&goods[n][5]&&!enough(goods[n][5]))return offerSupplies(goods[n][5]);
  shopNote(err);return
 }
 seeGood(n);take(goods[n][5]);o.queue.push({n,end:0});settle(o);tone(3);sync();render()
}
const slotCost=(o,t)=>2+2*(t==='in'?o.extraIn||0:o.extraOut||0);
function extend(o,t){
 const input=t==='in',cost=slotCost(o,t);
 if(!workshop(o.k)||state.gems<cost||(input?capIn(o)>=6:capOut(o)>=6))return;
 settle(o);state.gems-=cost;let field=input?'extraIn':'extraOut';o[field]=(o[field]||0)+1;
 settle(o);render();tone(2)
}
function finishWork(o){
 if(settle(o)){render();return}
 if(!o.queue[0]?.end||o.queue[0].blocked||state.gems<gemCost(o))return;
 state.gems-=gemCost(o);o.queue[0].end=now();settle(o);tone(2);render()
}
const signature=o=>[o.tray?.join(','),o.queue.map(q=>q.n+':'+q.end+':'+!!q.blocked).join(','),gemCost(o),state.gems,remainingAds()].join('|');
function shopView(o){
 settle(o);const all=recipesOf(o);
 if(!all.length){
  shopStamp=signature(o);
  return '<div class="legacyShop">'+intro('دستورهای این کارگاه در سطح‌های بعد باز می‌شن.')+o.tray.map((n,j)=>act('takeReady:'+o.id+':'+j,icon(n)+' دریافت')).join('')+(o.rank<4?alt('improve:'+o.id,'ارتقا'):'')+'</div>'
 }
 if(!all.includes(selected))selected=all[0];
 shopStamp=signature(o);
 const blocked=!!o.queue[0]?.blocked,running=!blocked&&o.queue[0]?.end,cost=gemCost(o);
 const plus=(t,cap)=>cap>=6?'':'<button class="cell expand" data-go="slot:'+o.id+':'+t+'" aria-label="افزایش ظرفیت '+(t==='in'?'تولید':'آماده')+'" '+(state.gems<slotCost(o,t)?'disabled':'')+'><strong>+</strong><span>'+fa(slotCost(o,t))+icon(85)+'</span></button>';
 const upper=Array.from({length:capOut(o)},(_,i)=>o.tray[i]!=null?'<button class="cell finished" data-go="takeReady:'+o.id+':'+i+'" title="'+goods[o.tray[i]][0]+'">'+icon(o.tray[i])+'<b>✓</b><span class="productLabel">'+goods[o.tray[i]][0]+'</span></button>':'<div class="cell vacancy">·</div>').join('');
 const lower=Array.from({length:capIn(o)},(_,i)=>o.queue[i]?'<div class="cell occupied '+(!i&&blocked?'blocked':!i&&running?'processing':'')+'" title="'+goods[o.queue[i].n][0]+'">'+icon(o.queue[i].n)+'<small>'+(!i&&blocked?'آماده':!i&&running?'در حال تولید':'در انتظار')+'</small></div>':'<button data-drop="yes" data-go="put:'+o.id+'" class="cell vacant" aria-label="افزودن به صف">↓</button>').join('');
 const queueStatus=o.tray.length&&used()>=capacity()?act('bag','انبار پُره · فروش یا ارتقا'):blocked?'<b class="notice">آماده‌ست، یک محصول از بالا بردار.</b>':running?'<button class="timePay" data-go="fast:'+o.id+'" '+(state.gems<cost?'disabled':'')+'>'+timerFace(o,running,o.queue[0].n)+'</button>'+timerAd(o):o.tray.length?'<b class="notice">برای برداشت روی محصول آماده بزن.</b>':'<span>محصول رو به مربع پایین بکش</span>';
 return '<div class="shopHead"><button data-go="workNext:'+o.id+':-1" aria-label="کارگاه قبلی">›</button>'+icon(defs[o.k][1])+'<div><strong>'+defs[o.k][0]+'</strong>'+small('رتبهٔ '+fa(o.rank))+'</div><div class="wallet">'+fa(state.gems)+icon(85)+'</div>'+(o.rank<4?alt('improve:'+o.id,'ارتقا'):'')+'<button data-go="workNext:'+o.id+':1" aria-label="کارگاه بعدی">‹</button></div>'+
 '<section class="shopFloor"><div class="shopLine"><label>آماده<small>برای دریافت بزن</small></label><div class="cells">'+upper+plus('out',capOut(o))+'</div></div>'+
 '<div class="statusLine">'+queueStatus+'</div><div class="shopLine"><label>تولید<small>به ترتیب صف</small></label><div class="cells" id="dropLine">'+lower+plus('in',capIn(o))+'</div></div></section>'+
 '<div id="shopNote">برای دیدن مواد لازم، محصول رو نگه دار و به خانهٔ خالی بکش.</div>'+
 '<div class="recipeStrip">'+railButtons('recipeList')+'<div id="recipeList" class="recipeCards">'+all.map(n=>'<button data-drag="'+n+'" class="recipe '+newGood(n)+' '+(n===selected?'chosen ':'')+(!unlocked(n)?'locked':'')+'">'+icon(n)+'<span>'+goods[n][0]+'</span><small>'+(!unlocked(n)?'سطح '+fa(goods[n][2]):fa(goods[n][4])+' دقیقه')+'</small></button>').join('')+'</div></div>'
}
// Livestock and crops use targeted tools, with one debit per enclosure crossed.
function handInfo(o){
 if(bed(o)&&!ready(o))return {pic:output(o),title:goods[output(o)][0],hint:'تا برداشت',kind:'time'};
 if(garden(o))return o.seed==='grove'?{pic:128,title:'برداشت چوب تبریزی',hint:'تبر رو روی تبریزی‌های رسیده بکش',kind:'wood'}:{pic:142,title:'برداشت '+goods[output(o)][0],hint:'سبد رو روی درخت بکش · باغ خالی می‌شه',kind:'fruit'};
 if(crop(o.k))return {pic:110,title:'برداشت '+goods[output(o)][0],hint:'داس رو روی محصول رسیده بکش',kind:'crop'};
 const k=livestock[o.k];
 if(!o.end&&stations[o.k])return {pic:k.feed,title:goods[k.feed][0],hint:k.start+' · '+time(delay(o,output(o))),kind:'feed'};
 if(!o.end)return {pic:k.feed,title:goods[k.feed][0],hint:'یک واحد خوراک روی هر '+({cow:'گاو',goat:'بز',coop:'مرغ'}[o.k])+' بکش · '+time(delay(o,defs[o.k][7])),kind:'feed'};
 if(ready(o))return {pic:k.tool,title:'برداشت '+goods[output(o)][0],hint:k.action,kind:'take'};
 return {pic:defs[o.k][7],title:goods[defs[o.k][7]][0],hint:'تا آماده شدن محصول',kind:'time'}
}
function closeHand(){
 handId=0;$('#hand').hidden=true;requestDraw()
}
function openHand(o){
 if(!o||o.busy)return;
 if(bed(o)&&!o.end){openSeeds(null,o);return}
 hide();closeDock();stopTool();flat=false;handId=o.id;if(bed(o))bedPulse=performance.now();
 const box=$('#hand');box.hidden=false;drawHand(o);
 requestDraw()
}
function handKey(o){return [o.id,o.end,ready(o),state.bag[livestock[o.k]?.feed],gemCost(o),state.gems,remainingAds()].join('|')}
function drawHand(o){
 const a=handInfo(o),timed=a.kind==='time',cost=gemCost(o);
 handStamp=handKey(o);
 $('#hand').classList.toggle('timed',timed);
 $('#hand').innerHTML='<button data-go="unhand" class="handClose" aria-label="بستن ابزار">×</button>'+
 '<div class="toolCopy"><b>'+a.title+'</b><small>'+a.hint+'</small></div>'+
 (timed?'<button data-go="handSpeed:'+o.id+'" class="timePay" '+(state.gems<cost?'disabled':'')+'>'+timerFace(o,o.end,a.pic)+'</button>':'<button class="toolDisc" data-hand="'+o.id+'" aria-label="'+a.hint+'">'+icon(a.pic)+'</button>')+
 (timed?timerAd(o):a.kind==='feed'&&!stations[o.k]&&!state.bag[a.pic]?watchButton('feed:'+o.id,'۱ '+goods[a.pic][0]):'')+
 (timed&&garden(o)?act('uproot:'+o.id,'تعویض نهال',false,'handOption'):
  a.kind==='feed'&&o.rank<maxRank(o)?act('improve:'+o.id,'ارتقا',false,'handOption'):'');
 if(timed)updateTimer(o)
}
function handTarget(px,py,type){
 const [x,y]=fromScreen(px,py),[u,v]=uniso(x,y),direct=at(u,v);
 const fits=o=>o&&!o.busy&&(type.kind==='crop'?crop(o.k):type.kind==='wood'||type.kind==='fruit'?garden(o)&&(o.seed==='grove')===(type.kind==='wood'):o.k===type.k);
 if(fits(direct))return direct;
 const label=badges.find(b=>fits(b.o)&&Math.hypot(b.sx-px,b.sy-py)<18);
 if(label)return label.o;
 if(type.kind!=='crop')return [...hits].reverse().find(h=>fits(h.o)&&Math.abs(x-h.x)<h.w*.35&&y>h.top&&y<=h.y)?.o
}
function applyHand(o,d){
 if(!o||d.touched.has(o.id)||o.busy||!state.objects.includes(o))return;
 d.touched.add(o.id);
 if(d.kind==='feed'){
  if(o.end)return;
  const n=livestock[o.k].feed;if(!state.bag[n]){d.missing=n;d.error=stations[o.k]?.source||('خوراک تموم شده. '+goods[n][0]+' بکار.');return}
  if(state.lesson&&o.k==='coop')state.lesson.fed=true;
  rewardOrigin(o);seeGood(output(o));state.bag[n]--;o.end=now()+delay(o,defs[o.k][7])*1000;scatterFeed(o);tone(3);sync()
 }else{
  if(!ready(o))return;
  const n=output(o);
  if(!harvest(o)){d.error='برای برداشت '+goods[n][0]+'، '+fa(used()+amount(o)-capacity())+' جای دیگه لازم داری.';return}
  const label=$('#hand .toolCopy b');if(label)label.textContent='برداشت '+goods[n][0]
 }
 d.total++
}
function toolStroke(d,x,y){
 const [a,b]=d.last||[x,y];const len=Math.max(1,Math.ceil(Math.hypot(x-a,y-b)/Math.max(4,z*13)));
 const bar=$('#hand').getBoundingClientRect();
 for(let j=1;j<=len;j++){
  const px=a+(x-a)*j/len,py=b+(y-b)*j/len;
  if(py>=bar.top&&py<=bar.bottom&&px>=bar.left&&px<=bar.right)continue;
  if(!d.started)continue;
  const target=handTarget(px,py,d);
  if(!d.touched.size&&target!==d.o)continue;
  applyHand(target,d)
 }
 d.last=[x,y]
}
function beginPull(e){
 const source=e.target.closest('[data-hand],[data-drag],[data-seed]');
 if(!booted||portrait()||!source||e.button>0||pulling||drag)return;
 e.preventDefault();e.stopPropagation();
 const seed=source.dataset.seed;
 const o=seed?seedTarget:source.dataset.hand?find(+source.dataset.hand):find(+active.split(':')[1]);
 const describe=()=>{
 if(seed)seedInfo(seed);
 if(source.dataset.hand&&livestock[o.k]&&!o.end){
  const n=output(o),f=livestock[o.k].feed;
  const info=document.createElement('div');info.id='recipeInfo';
  info.className='feedStock';
  info.innerHTML=icon(f)+'<b>'+goods[f][0]+'</b> · موجودی انبار '+ratio(state.bag[f]||0,1)+small(goods[n][0]+' · '+time(delay(o,n)));
  document.body.append(info)
 }
 if(source.dataset.drag){
  const n=+source.dataset.drag,req=goods[n][5];
  const info=document.createElement('div');info.id='recipeInfo';
  info.className='recipeStock';
  info.innerHTML='<div><b>'+goods[n][0]+'</b> · '+time(delay(o,n))+small('در انبار '+fa(state.bag[n]||0))+'</div>'+loot(req);
  dialog.append(info)
 }
 };
 const spec=seed?{kind:'seed',seed,pic:seed==='harvest'?110:seedPic(seed),visited:new Set()}:source.dataset.hand?handInfo(o):{kind:'recipe',pic:+source.dataset.drag};
 const float=document.createElement('span');float.className='floatingItem';float.hidden=true;float.innerHTML=icon(spec.pic);(dialog.open?dialog:document.body).append(float);
 pulling={...spec,k:o?.k,o,x:e.clientX,y:e.clientY,id:e.pointerId,float,total:0,touched:new Set(),source};
 $('#coach').hidden=true;source.setPointerCapture(e.pointerId);
 const d=pulling;d.describe=describe;
 d.hold=setTimeout(()=>{
  if(pulling!==d||d.started||!source.isConnected)return;
  describe();d.held=!!$('#recipeInfo')||!!seed&&!$('#seedInfo').hidden
 },340)
}
function dropTarget(x,y){
 const row=$('#dropLine'),slot=row?.querySelector('[data-drop]');
 if(!slot)return null;
 const r=row.getBoundingClientRect();
 return x>=r.left-18&&x<=r.right+18&&y>=r.top-17&&y<=r.bottom+28?
  document.elementFromPoint(x,y)?.closest('[data-drop]')||slot:null
}
function movePull(e){
 const d=pulling;if(!d||d.id!==e.pointerId)return;e.preventDefault();e.stopPropagation();
 const x=e.clientX,y=e.clientY;
 if(!d.started&&Math.hypot(d.x-x,d.y-y)>6){
  clearTimeout(d.hold);
  const rail=d.source.closest('#recipeList,#seedList');
  if(rail&&rail.scrollWidth>rail.clientWidth&&Math.abs(x-d.x)>1.55*Math.abs(y-d.y)){
   d.rail=rail;d.scroll=rail.scrollLeft;
   $('#recipeInfo')?.remove();if($('#seedInfo'))$('#seedInfo').hidden=true
  }
  d.started=true
 }
 // A diagonal drag from an edge item can start horizontally. Leaving the strip
 // towards the field or a production slot changes it back to a tool gesture.
 if(d.rail){
  const outside=d.kind==='seed'?outsideSeeds(y):y<d.rail.getBoundingClientRect().top;
  if(!outside||d.y-y<30){d.rail.scrollLeft=d.scroll+d.x-x;return}
  d.rail=null
 }
 if(!d.started)return;
 if(d.kind==='recipe'&&!$('#recipeInfo'))d.describe();
 if(d.kind!=='recipe')$('#recipeInfo')?.remove();
 d.float.hidden=false;d.float.style.left=x+'px';d.float.style.top=y+'px';
 if(d.kind==='seed'){
  $('#seedInfo').hidden=true;
  $('#seeds').classList.add('applying');
  stroke(x,y,d)
 }else if(d.kind==='recipe'){
  const t=dropTarget(x,y);
  document.querySelectorAll('.vacant').forEach(el=>el.classList.toggle('aim',t===el))
 }else toolStroke(d,x,y)
}
function endPull(e){
 const d=pulling;if(!d||d.id!==e.pointerId)return;
 $('#seeds').classList.remove('applying');
 clearTimeout(d.hold);if($('#seedInfo'))$('#seedInfo').hidden=true;
 pulling=null;requestDraw();$('#recipeInfo')?.remove();lastTouch=performance.now();e.preventDefault();e.stopPropagation();d.float.remove();if(d.rail||d.held&&!d.started)return;
 document.querySelectorAll('.aim').forEach(el=>el.classList.remove('aim'));
 if(d.kind==='seed'){
  if(e.type==='pointercancel'){if($('#seedInfo'))$('#seedInfo').hidden=true;return}
  if(!d.started){
   // A selected tile may sit directly beneath the strip on a short screen.
   if(seedTarget&&d.seed!=='harvest'&&!outsideSeeds(screen(...pos(seedTarget))[1])){
    if(plant(seedTarget,d.seed))stopTool();
    else if(state.coins<seedCost(d.seed))offerSupplies({},seedCost(d.seed));
    return
   }
   openSeeds(d.seed,seedTarget);return
  }
  if(outsideSeeds(e.clientY))stroke(e.clientX,e.clientY,d,true);
  strokeEnd(d);return
 }
 if(e.type==='pointercancel'){if(d.total)stopTool();else if(d.kind!=='recipe'&&handId)drawHand(d.o);return}
 if(d.kind==='recipe'){
  if(!dialog.open||active!=='shop:'+d.o.id)return;
  const t=dropTarget(e.clientX,e.clientY);
  selected=d.pic;
  if(d.started&&t)enqueue(d.o,selected);
  else render()
 }else{
  if(d.started){toolStroke(d,e.clientX,e.clientY);if(!d.touched.size)applyHand(handTarget(e.clientX,e.clientY,d),d)}else applyHand(d.o,d);
  if(d.total)tone(1);
  else if(!d.error)toast('ابزار رو روی هدف آماده بکش.');
  if(d.missing!=null){offerSupplies({[d.missing]:1});sync();return}
  if(d.error)toast(d.error);
  if(d.total)stopTool();else drawHand(d.o);
  sync()
 }
}
for(const [k,f] of [['pointerdown',beginPull],['pointermove',movePull],['pointerup',endPull],['pointercancel',endPull]])document.addEventListener(k,f,true)
// Served visitors leave independently before a new order arrives.
const replacementMS=150000;
function chooseVisitor(previous){
 const allowed=jobs.map((j,i)=>i).filter(i=>Object.keys(jobs[i][1]).every(unlocked));
 const local=allowed.filter(i=>Object.keys(jobs[i][1]).every(localProduct));
 const pool=local.some(i=>i!==previous)?local:allowed;
 const choices=pool.filter(i=>!state.visits.some(v=>v.order===i));
 const faces=Array.from({length:12},(_,i)=>i).filter(f=>!state.visits.some(t=>t.face===f));
 return {order:sample(choices.length?choices:pool.filter(i=>i!==previous)),face:sample(faces),walkSeed:Math.random()}
}
function visitTick(){
 let change=false;
 const target=Math.min(10,4+Math.floor(Math.max(0,state.land.length-4)/3)+Math.floor(lvl()/10));
 const present=()=>state.visits.filter(v=>visitorPhase(v)!=='away').length;
 for(const v of state.visits){
  if(v.depart&&now()>=v.arrive){
   Object.assign(v,chooseVisitor(v.order),{depart:0,guide:false});change=true
  }
 }
 if(state.visits.length<target){
  const n=Math.min(target-state.visits.length,Math.max(4-present(),1+Math.floor(Math.random()*4)));
  for(let j=0;j<n;j++){
   const arrive=present()<4?now()-10:now()+1200+j*600;
   state.visits.push({...chooseVisitor(),arrive});change=true
  }
 }
 return change
}
function leave(i,sale){
 const v=state.visits[i];if(!v||!waiting(v))return;
 const [,req]=jobs[v.order];
 if(sale&&!enough(req))return offerSupplies(req);
 if(sale){
  const origin=journey(i)[0];
  source={point:origin?screen(...origin):middle($('footer [data-go=cart]'))};take(req);state.coins+=reward(req);state.sales++;record('sales');award(orderXP(req));
  findSupply(5);
  tone(2)
 }
 if(state.lesson)state.lesson.order=true;
 v.depart=now();v.arrive=v.depart+(sale?6000:replacementMS);
 hide();if(!sale)toast('مشتری تازه تا ۲ دقیقه و نیم دیگه می‌رسه.');requestDraw()
}
// Reserve the whole silhouette, including the request above the guest.
// Keep a spot across reloads, sales and zooms while its ground is still clear.
let walks=[],walkKey='';
function planWalks(){
 const key=[state.land.join(),state.objects.map(o=>[o.id,o.x,o.y,o.k].join()).join('|'),state.visits.map(v=>v.walkSeed).join()].join('/');
 if(key===walkKey)return;
 walkKey=key;walks=[];
 const free=[],sites=state.objects.filter(o=>o.k!=='path').map(o=>[...pos(o),footprint(o.k),bed(o)]);
 for(const lot of state.land){
  const [a,b]=lotXY(lot);
  for(let x=a;x<a+4;x++)for(let y=b;y<b+4;y++){
   if(blocked(x,y)||state.objects.some(o=>o.k!=='path'&&o.x<x+1&&o.x+footprint(o.k)>x&&o.y<y+1&&o.y+footprint(o.k)>y))continue;
   const [u,v]=iso(x+.5,y+.5);
   if(sites.some(([sx,sy,size,low])=>{
    const dx=Math.abs(u-sx),dy=v-sy;
    return dx<size*58+22&&dy>-(low?48:85*size)&&dy<88+size*31
   }))continue;
   free.push({cell:40*x+y,u,v})
  }
 }
 const stops=[];
 for(const v of state.visits){
  const options=free.filter(p=>stops.every(q=>Math.abs(p.u-q.u)>=72||Math.abs(p.v-q.v)>=116));
  const near=options.filter(p=>Math.abs(p.u)<262&&p.v>=-45&&p.v<125);
  const candidates=v.guide&&near.length?near:options;
  const p=options.find(p=>p.cell===v.spot)||candidates[Math.floor((v.walkSeed||0)*candidates.length)];
  if(p){v.spot=p.cell;stops.push(p)}
  walks.push(p?[[p.u,p.v]]:[])
 }
}
function journey(id){return walks[id]||[]}
function visitorPhase(v){return v.depart?'waiting':now()<v.arrive?'away':'here'}
function drawCustomers(measure){
 customerHits=[];
 ink.save();ink.setTransform(dpr,0,0,dpr,0,0);
 state.visits.forEach((v,id)=>{
  const road=journey(id);
  if(!road.length||visitorPhase(v)==='away')return;
  const [x,y]=screen(...road[0]),h=Math.min(43*z,64),r=Math.min(16*z,20);
  const foot=y+h*.15,top=foot-h,by=top-r-Math.min(5*z,6);
  const req=jobs[v.order][1],ok=!v.depart&&enough(req),pic=+Object.keys(req)[0];
  if(!v.depart)customerHits.push({id,x,y:by,r:r*1.14,h:h*.55+r,body:x,width:h*.34,top,foot});
  if(measure)return;
  ink.save();ink.translate(x,foot);ink.scale(id%2?-1:1,1);
  oval(0,0,h*.24,h*.055,'#321b1170');
  blit(visitorArt(v.face),-h/2,-h,h,h,ink);ink.restore();
  ink.save();ink.translate(x,by);
  ink.fillStyle=ok?'#e1ffdc':'#fff8df';ink.strokeStyle=ok?'#179853':v.depart?'#48617b':'#ac4829';ink.lineWidth=Math.min(2.2,2*z);
  ink.beginPath();ink.roundRect(-r*1.14,-r,r*2.28,r*2,r*.76);ink.fill();ink.stroke();
  ink.beginPath();ink.moveTo(-r*.36,r*.93);ink.lineTo(0,r*1.38);ink.lineTo(r*.36,r*.93);ink.fill();
  if(v.depart){
   ink.beginPath();ink.arc(0,0,r*.72,0,Math.PI*2);ink.stroke();
   thread([[0,-r*.43],[0,0],[r*.3,r*.2]],'#48617b',Math.max(1,r*.14))
  }else blit(pic,-r*.77,-r*.77,r*1.54,r*1.54,ink);
  if(ok){ink.fillStyle='#129453';ink.beginPath();ink.arc(r*.87,-r*.76,r*.48,0,Math.PI*2);ink.fill();ink.fillStyle='#fff';ink.font='bold '+r*.72+'px Arial';ink.textAlign='center';ink.fillText('✓',r*.87,-r*.54)}
  ink.restore()
 })
 ink.restore()
}
function marketView(){
 return '<div class="marketLinks">'+alt('bag','انبار')+' '+alt('cart','راه‌آهن گیلان')+' '+act('water',icon(183)+' رودخانه و کشتی')+'</div>'+state.visits.map((v,i)=>{
  if(!waiting(v))return row(visitorArt(v.face),v.depart?'منتظر مشتری جدید':'در راه بازار',small('مشتری بعدی تا '+countdown(v.arrive)));
  const [name,req]=jobs[v.order];
  return row(visitorArt(v.face),name,loot(req),act('customer:'+i,enough(req)?'تحویل':'بررسی'))
 }).join('')+intro('با تحویل سفارش گاهی تبر یا طناب هم پیدا می‌کنی.')
}
function customerPanel(i){
 const v=state.visits[i];if(!waiting(v))return marketView();
 const [,req]=jobs[v.order];
 const next=state.visits.map((_,j)=>(i+1+j)%state.visits.length).find(j=>j!==i&&waiting(state.visits[j]));
 const title=Object.keys(req).map(n=>goods[n][0]).join(' و ');
 return '<div class="trade"><div class="person">'+icon(visitorArt(v.face))+'</div><div><h3>'+title+'</h3>'+intro(['برای بازار امروز اینا رو آماده می‌کنی؟','مهمون دارم، سفارشم حاضره؟','تا قبل از راه افتادن قطار منتظرم.','برای سفرهٔ فردا اینا رو می‌خوام.'][v.face%4])+loot(req)+'<p class="tip">'+coin(reward(req))+' · '+fa(orderXP(req))+' تجربه</p>'+act('deliver:'+i,enough(req)?'فروش':'تأمین کسری')+' '+alt('swap:'+i,'⟳ تغییر سفارش · ۲:۳۰')+'</div></div><div class="navigate">'+alt('orders','همهٔ سفارش‌ها')+(next!==undefined?alt('customer:'+next,'مشتری بعدی'):'')+'</div>'
}
// Iran has used UTC+03:30 year-round since 2023. Never count background days as visits.
const dailyGems=[1,1,1,2,2,2,7],dayMS=86400000,iranOffset=210*60000;
const dayNumber=stamp=>Math.floor((stamp+iranOffset)/dayMS);
function visitDay(){
 const d=state.daily,today=dayNumber(now());
 if(d.last==null&&d.next>0){
  d.last=dayNumber(d.next-dayMS);d.index=(d.day+6)%7;d.collected=2**(d.index+1)-1;
  d.shown=d.last;delete d.day
 }
 if(d.last==null||today>d.last){
  const next=today===d.last+1&&(d.index<6);
  d.index=next?d.index+1:0;
  if(!next)d.collected=0;
  d.last=today;d.next=(today+1)*dayMS-iranOffset;save()
 }else d.next=(d.last+1)*dayMS-iranOffset;
 return d
}
function dailyEntry(){
 if(!booted||portrait()||document.hidden||demo)return;
 const d=visitDay();
 if(d.shown===d.last||dayNumber(now())!==d.last)return;
 if(dialog.open){
  if(active==='daily'||active==='store:daily')render();
  return
 }
 if(!pulling&&!drag&&!ghost&&!flat&&!handId&&!propertyId&&dock.hidden&&$('#seeds').hidden&&selectedLot===null)show('daily')
}
function dailyView(){
 const d=visitDay(),done=!!(d.collected&(1<<d.index));
 d.shown=d.last;save();
 const cards=dailyGems.map((q,j)=>{
  const checked=d.collected&(1<<j);
  const check=checked?'<svg class="dailyCheck" viewBox="0 0 42 42" aria-label="دریافت شد"><circle cx="21" cy="21" r="19" fill="#087348" stroke="#dcffc7" stroke-width="2"/><circle cx="21" cy="19" r="16" fill="#25bd66"/><path d="M11 20l7 7 13-15" fill="none" stroke="white" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/></svg>':'';
  return '<div class="'+(j===d.index?'today ':'')+(checked?'collected ':'')+(j===6?'jackpot':'')+'"><small>روز '+fa(j+1)+'</small><div>'+icon(85)+check+'</div><b>'+fa(q)+' الماس</b></div>'
 }).join('');
 return '<section class="week"><div class="dailyGrid">'+cards+'</div><div class="dailyFoot"><div><strong>'+(done?'هدیهٔ امروز رو گرفتی':'روز '+fa(d.index+1)+' از ۷')+'</strong><small>تا نیمه‌شب به وقت ایران　'+countdown(d.next)+'</small></div>'+
 (done?act('close','ادامهٔ بازی'):act('dailyClaim','دریافت '+fa(dailyGems[d.index])+' الماس'))+'</div><small>هر روز سر بزن. اگر یک روز جا بمونه، از روز اول شروع می‌کنی.</small></section>'
}
function claimDay(){
 if(!dialog.open||!['daily','store:daily'].includes(active))return;
 const d=visitDay();
 if(d.shown!==d.last||d.last!==dayNumber(now())){render();return}
 if(d.collected&(1<<d.index))return;
 d.collected|=1<<d.index;state.gems+=dailyGems[d.index];save();tone(2);render()
}
// All names and descriptions come from the same data as production and construction.
function explain(key){
 if(key==='water')return 'از بازار یا با لمس رودخانه به پل، ماهیگیری و کشتی برس.';
 if(key==='road')return 'چهار واگن رو بار بزن و با برگشت قطار ابزار ارتقا بگیر.';
 if(key==='land')return 'زمین جنگلی رو لمس کن و روی تبر بزن. با سکه، طناب و تبر پاکسازی می‌شه. تا پایان زمان پاکسازی صبر کن.';
 if(key==='capacity')return 'می‌تونی مزرعه و خانهٔ بیشتری بسازی.';
 if(goods[key]?.[3]==='season')return goods[key][0]+' · از قطار، جایزه‌های فصل یا گاهی از برداشت و فروش به دست میاد.';
 if(goods[key]){
  const [name,value,,k,t,req]=goods[key],feed=livestock[k]?.feed;
  const source=isTree(k)?'کاشت نهال در باغ با '+fa(seedCost(k))+' سکه':seeds.includes(k)?'کاشت روی مزرعه با '+fa(seedCost(k))+' سکه':defs[k][0];
  const materials=req?Object.entries(req).map(([m,q])=>fa(q)+' '+goods[m][0]).join(' و '):feed!=null?'یک '+goods[feed][0]:'';
  return name+' · '+source+' · '+time(t*60)+(materials?'<br>مواد لازم · '+materials:'')+' · فروش '+coin(value)
 }
 const [name,,,lv,cost,t,,n]=defs[key];
 const role=benefit(key)||(workshop(key)?'مواد رو به مربع پایین بکش و محصول رو از ردیف بالا بگیر.':
  key==='plot'?'بعد از برداشت هر بذر بازشده رو می‌تونی روی همین قطعه بکاری.':
  key==='garden'?'نهال بکار. باغ بعد از برداشت چوب یا تعویض درخت سر جاش می‌مونه.':
  n!=null?'محصول اینجا '+goods[n][0]+' است.':key==='path'?'مشتری‌ها می‌تونن کنار این مسیر منتظر بمونن.':'برای زیبایی روستا');
 return name+' · سطح '+fa(lv)+' · '+coin(cost)+(t?' · '+time(t*60):'')+'<br>'+role
}
function bookView(arg){
 const keys=[...groups.flatMap(g=>g.list).filter(known),...Object.keys(goods).filter(n=>unlocked(n))];
 const key=keys.includes(arg)?arg:keys[0];
 const pic=k=>defs[k]?.[1]??+k;
 return '<div class="bookPage">'+icon(pic(key))+'<div>'+explain(key)+'</div></div><div class="bookList">'+keys.map(k=>
  '<button class="'+(k===key?'selected':'')+'" aria-label="'+(defs[k]||goods[k])[0]+'" data-go="book:'+k+'">'+icon(pic(k))+'</button>').join('')+'</div>'+alt('help','راهنما')+' '+act(goods[key]?'item:'+key:'locate:'+key,goods[key]?'موجودی':'محل ساخت')
}
const levelCoins=l=>15+5*l,levelGems=l=>l%5===0?1:0;
function discoveries(l){
 const places=Object.entries(defs).filter(([k,a])=>!seeds.includes(k)&&!isTree(k)&&a[3]===l).map(([k,a])=>[a[1],a[0],k]);
 for(const {list} of groups)for(const k of list){
  const [name,pic,,first]=defs[k],extra=maxAt(k,l)-maxAt(k,l-1);
  if(first<l&&extra>0)places.push([pic,fa(extra)+' '+name+' بیشتر',k])
 }

 if(l===15)places.push([184,'تعمیر پل','water']);
 if(l===17)places.push([185,'ماهیگیری','water']);
 if(l===publicWorks.port.level)places.push([182,'کشتی تجاری','water']);
 if(trainLevels.includes(l))places.push([190,l===4?'راه‌آهن گیلان':'خط تازهٔ قطار','road']);
 const products=Object.entries(goods).filter(([n,v])=>v[2]===l).map(([n,v])=>[+n,v[0],n]);
 return [places,products]
}
function levelView(promotion){
 const l=promotion||lvl()+1,done=l>levels.length;
 const [places,products]=discoveries(l);
 const medals=list=>list.map(([pic,label,key],j)=>'<button class="medal" style="--j:'+j+'" data-go="inspect:'+key+'" aria-label="'+label+'">'+icon(pic)+'<b>'+label+'</b></button>').join('');
 const ok='<aside hidden id="medalTip"></aside><button class="accept" aria-label="تأیید" data-go="close">✓</button>';
 if(promotion)return '<div class="celebrate"><div class="ribbon"><strong>سطح تازه</strong><b>سطح '+fa(l)+'</b></div>'+
  '<div class="medals">'+(medals([...places,...products])||medals([[28,'ظرفیت ساخت بیشتر','capacity']]))+'</div>'+
  '<div class="winnings"><b>جایزه‌ها</b><span>'+coin(levelCoins(l))+'</span>'+(levelGems(l)?'<span>'+fa(levelGems(l))+icon(85)+'</span>':'')+'</div>'+ok+'</div>';
 const start=levels[l-2],target=levels[l-1],earned=progressXP()-start;
 const progress=done?'': '<div class="progress"><div style="width:'+100*earned/(target-start)+'%"></div><b dir="ltr">'+fa(earned)+' / '+fa(target-start)+'</b></div>';
 const group=(label,items)=>'<section><h3>'+label+'</h3><div class="medals">'+(medals(items)||small('در این سطح مورد تازه‌ای نیست'))+'</div></section>';
 return '<div class="previewLevel"><strong>'+(done?'به آخرین سطح رسیدی':'تجربهٔ لازم برای سطح '+fa(l))+'</strong>'+progress+
  '<div class="discovery">'+(done?'':group('محصولات سطح بعد',products)+group('ساختمان‌ها و زمین',places))+'</div>'+
  '<p>با برداشت و تحویل سفارش به اهالی تجربه می‌گیری.</p>'+ok+'</div>'
}
function updateDetails(){
 const curr=state.visits.map(visitorPhase).join();
 if(curr!==visitStamp){visitStamp=curr;requestDraw();if(dialog.open&&active==='orders')render()}
 if(propertyId){
  const o=find(propertyId);
  if(!o)closeProperty();
  else if([o.busy,gemCost(o),state.gems,!!opening(o)].join()!==propertyStamp)propertyBar(o);
  else if($('#property bdi'))$('#property bdi').textContent=clock(left(o.busy))
 }
 if(dialog.open&&active==='storage'&&state.store.busy&&$('#content').dataset.cost!==String(gemCost(state.store))){
  $('#content').dataset.cost=String(gemCost(state.store));render()
 }
 if(pulling)return;
 if(active.startsWith('shop:')&&dialog.open){
  const o=find(+active.split(':')[1]);
  if(signature(o)!==shopStamp)render();updateTimer(o)
 }
 if(handId){
  const o=find(handId);
  if(!o||(bed(o)&&!o.end))closeHand();else{
   if(handKey(o)!==handStamp)drawHand(o);
   const ct=$('#hand [data-until]');if(ct){ct.textContent=clock(left(o.end));updateTimer(o)}
  }
 }
}
// All steps refer to real, saved actions. The overlay never intercepts map gestures.
function guidePlayer(){
 const coach=$('#coach'),lesson=state.lesson;
 if(!lesson&&coach.hidden)return;
 coach.hidden=true;
 if(!booted||!lesson||demo||dialog.open||portrait()||chopMode||flat||!$('#property').hidden||selectedLot!==null||pulling||drag)return;
 const plots=state.objects.filter(o=>crop(o.k)&&!o.busy),empty=plots.find(o=>!o.end),ripe=plots.find(o=>ready(o)&&o.seed==='wheat')||plots.find(ready);
 const coop=state.objects.find(o=>o.k==='coop'&&!o.busy&&!o.end);
 const hit=customerHits.find(c=>waiting(state.visits[c.id])&&enough(jobs[state.visits[c.id].order][1]));
 let label,point,button,rad=Math.min(56,H*.106);
 if(ghost){
  label='جای سبز آزاده. برای ساخت، تأیید رو بزن.';button=$('[data-go="place"]')
 }else if(!dock.hidden){
  label='کارت رو بزن، بعد جای ساخت رو انتخاب کن.';button=$('#shelf [data-kind] i')
 }else if(handId){
  const obj=find(handId);if(!obj)return;
  const a=handInfo(obj);
  label=a.kind==='time'?'صبر کن یا با دکمهٔ ساعت زودتر تمومش کن.':a.kind==='feed'?goods[livestock[obj.k].feed][0]+' رو روی '+defs[obj.k][0]+' بکش.':a.kind==='take'?a.hint:'ابزار پایین رو روی محصول رسیده بکش.';
  button=$('#hand .toolDisc')||$('#hand .timePay')
 }else if(!$('#seeds').hidden){
  label='کیسهٔ بذر رو روی خاک خالی بکش.';
  button=$('#seeds [data-seed]');
 }else if(!lesson.harvested&&ripe){
  label='اول روی '+goods[output(ripe)][0]+' رسیده بزن.';point=screen(...pos(ripe))
 }else if(!lesson.order&&hit){
  label='مشتری منتظره. روی حباب سفارش بزن.';point=[hit.x,hit.y];rad*=.72
 }else if(!lesson.planted&&empty){
  label='حالا روی قطعهٔ خالی بزن و گندم بکار.';point=screen(...pos(empty))
 }else if(!lesson.fed&&coop&&state.bag[114]){
  label='برای دادن گندم روی مرغ بزن.';point=screen(...pos(coop));rad*=1.35
 }else if(!lesson.built&&count('plot')<limit('plot')){
  label='با چکش، از بخش کشاورزی یک مزرعه بساز.';button=$('footer [data-go="build"]')
 }else if(!state.name&&(lesson.built||lesson.fed)){
  label='روی نام روستا بزن و براش اسم انتخاب کن.';button=$('#player')
 }else{delete state.lesson;save();return}
 if(button)point=middle(button);
 if(!point||!label)return;
 let [x,y]=point;
 if(x<8||x>W-8||y<8||y>H-8){label='با دکمهٔ خانه به مرکز روستا برگرد.';[x,y]=middle($('#views [data-go=home]'))}
 coach.style.setProperty('--x',x+'px');coach.style.setProperty('--y',y+'px');coach.style.setProperty('--r',rad+'px');
 coach.classList.toggle('up',y>H*.68);
 coach.classList.toggle('low',y<H*.22);
 if($('#lessonLine span').textContent!==label)$('#lessonLine span').textContent=label;
 coach.hidden=false
}
// The bridge blocks new purchases across the river. Previously owned land stays usable.
const crossing=iso(24.5,19.5),port=iso(24.5,40.5);
const publicWorks={
 bridge:{level:15,price:500,items:{99:3,27:2,127:1},minutes:25,label:'تعمیر پل',pic:184},
 port:{level:34,price:2400,items:{99:5,136:1,127:2},minutes:60,label:'ساخت اسکله و کشتی',pic:181}
};
const passages=[
 ['بندر انزلی',35,{176:3,173:2},50],
 ['آستارا',34,{172:3,19:2,24:1},75],
 ['کیاشهر',38,{177:3,170:4,17:2},100]
];
const repaired=k=>!!state.water.opened[k];
function tryWaterOpening(pt){
 const k=pt.work;
 if(!k||repaired(k)||!state.water[k]||left(state.water[k]))return false;
 state.water.opened[k]=true;record('build');tone(2);sync();return true
}
const across=id=>id%10>=6&&!repaired('bridge');
const bait={114:2};
function worksCard(k){
 const {level,price,items,minutes,label,pic}=publicWorks[k];
 const deadline=state.water[k];
 if(deadline&&!left(deadline))return act('openWater:'+k,'افتتاح · '+label,false,'inaugurate');
 if(deadline)return row(pic,label,small('در حال ساخت · '+countdown(deadline)));
 if(lvl()<level)return row(pic,label,small('از سطح '+fa(level)));
 return row(pic,label+' · '+time(minutes*60),loot(items),act('works:'+k,'<b class="'+(state.coins<price?'deficit':'')+'">'+coin(price)+'</b>'))
}
function waterView(){
 const w=state.water;
 const link=alt('shore:bridge','دیدن پل')+' '+alt('shore:port','ساحل خزر');
 if(!repaired('bridge'))return intro('با تعمیر پل، سمت دیگهٔ رودخونه برای گسترش روستا باز می‌شه.')+worksCard('bridge')+link;
 const fishing=!unlocked(176)?small('از سطح ۱۷'):w.fishing?
  left(w.fishing)?countdown(w.fishing):used()>=capacity()?act('bag','انبار پره · فروش'):act('catchFish','برداشت قزل‌آلا'):
  loot(bait)+act('castLine','طعمه بنداز · ۱۲ دقیقه');
 let dock;
 if(!repaired('port'))dock=worksCard('port');
 else if(w.trip)dock=row(182,'کشتی به مقصد '+w.trip.name,left(w.trip.end)?countdown(w.trip.end):act('unload','دریافت '+coin(w.trip.value)));
 else dock=passages.map(([name,level,items,minutes],i)=>lvl()<level||!Object.keys(items).every(unlocked)?'':row(182,name+' · '+time(minutes*60),loot(items),act('sail:'+i,'ارسال · '+coin(2*price(items))))).join('');
 return row(185,'ماهیگیری رودخانه',fishing)+dock+link
}
function waterAction(go,arg){
 const w=state.water;
 if(go==='shore'){
  hide();stopTool();focus(...(arg==='bridge'?crossing:port),Math.min(1.3,H/410));return
 }
 if(active!=='water'||!dialog.open)return;
 if(go==='works'){
  const spec=publicWorks[arg];
  if(!spec||w[arg]||lvl()<spec.level||arg==='port'&&!repaired('bridge'))return;
  if(state.coins<spec.price||!enough(spec.items))return offerSupplies(spec.items,spec.price);
  state.coins-=spec.price;take(spec.items);w[arg]=now()+spec.minutes*60000
 }else if(!repaired('bridge'))return;
 else if(go==='castLine'){
  if(!unlocked(176)||w.fishing)return;
  if(!enough(bait))return offerSupplies(bait);
  take(bait);w.fishing=now()+720000
 }else if(go==='catchFish'){
  if(!w.fishing||left(w.fishing))return;
  if(used()>=capacity()){toast('انبار پره. اول جا باز کن.');return}
  delete w.fishing;state.bag[176]=(state.bag[176]||0)+1;seeGood(176);
  state.harvest++;record('harvest');record('item176');findSupply(1);
  source={point:source?.point||middle(dialog),pic:176};award(5);hide();return
 }else if(go==='sail'){
  const trip=passages[+arg];if(w.trip||!trip||!repaired('port'))return;
  const [name,level,items,minutes]=trip;
  if(lvl()<level||!Object.keys(items).every(unlocked))return;
  if(!enough(items))return offerSupplies(items);
  take(items);w.trip={name,start:now(),end:now()+minutes*60000,value:price(items)*2}
 }else if(go==='unload'){
  if(!w.trip||left(w.trip.end))return;
  state.coins+=w.trip.value;delete w.trip;record('ship')
 }
 tone(2);render()
}
// The shore lies just outside the last row, leaving all paid lots intact.
function coast(){
 ctx.save();ctx.translate(...iso(0,40));ctx.transform(1,.53125,0,1,0,0);
 const sea=ctx.createLinearGradient(0,0,0,460);
 for(const [p,c] of [[0,'#908153'],[.04,'#dec893'],[.08,'#9ccbc1'],[.13,'#48aea9'],[.38,'#228cb2'],[1,'#185482']])sea.addColorStop(p,c);
 ctx.fillStyle=sea;ctx.fillRect(-12000,0,26000,18000);
 for(let i=0;i<4;i++){
  ctx.beginPath();
  for(let x=-2500;x<5500;x+=10)ctx.lineTo(x,29+i*6+5*Math.sin(x*.022+i*.5)+2*Math.cos(x*.054));
  ctx.strokeStyle=['#ffffffbb','#dcfff976','#ebfff9ac','#c3fff944'][i];ctx.lineWidth=2;ctx.stroke()
 }
 ctx.restore()
}
function drawWater(t){
 const w=state.water;
 ink.save();ink.setTransform(dpr*z,0,0,dpr*z,dpr*(W/2-cx*z),dpr*(H/2-cy*z));
 ink.lineCap='round';
 for(let i=0;i<290;i++){
  const j=((i*.211+t*.43)%60)-20;
  if(j>40.25||Math.abs(j-19.5)<.93)continue;
  const [a,b]=iso(24.5+.28*Math.sin(37*i),j);if(!visible(a,b,24))continue;
  const x=a+waterX(j),length=4+i%14;
  ink.strokeStyle='rgba(200,254,255,'+(.28+.18*Math.sin(t*2+i))+')';ink.lineWidth=1+i%3*.55;
  ink.beginPath();ink.moveTo(x,b);ink.lineTo(x-length,b+length*.48);ink.stroke()
 }
 if(uniso(cx,cy)[1]+W/128/z+H/68/z>=39){
  for(let i=0;i<850;i++){
   const [x,y]=iso(i*17.331%62-10,40.65+(i*11.33%24)+Math.sin(i+t)*.06);
   if(!visible(x,y,48))continue;
   ink.strokeStyle='rgba(226,255,255,'+(.19+.15*Math.cos(i+t*2))+')';ink.lineWidth=1.5+i%3;
   ink.beginPath();ink.moveTo(x,y);ink.lineTo(x+8+i%27,y);ink.stroke()
  }
 }
 if(visible(...crossing,160)){
  ink.save();ink.translate(...crossing);ink.scale(-1,1);
  blit(repaired('bridge')?58:184,-75,-64,150,111,ink);ink.restore();
  if(repaired('bridge')&&unlocked(176)){
   const [a,b]=iso(24.5,21.1);
   blit(183,a-39,b-30+2*Math.sin(t*2),77,51,ink);
   if(w.fishing)blit(left(w.fishing)?185:176,a-50,b-12+2*Math.sin(t*4),30,30,ink)
  }
 }
 if(visible(...port,340)){
  const [x,y]=port;
  blit(181,x-77,y-57,154,124,ink);
  if(repaired('port')){
   const away=w.trip&&left(w.trip.end);
   const shift=away?Math.min(840,Math.max(0,now()-w.trip.start)*.08,(w.trip.end-now())*.08):0;
   blit(182,x-204-shift,y-66+shift*.25+3*Math.sin(t*1.6),172,172,ink)
  }
 }
 for(const [k,[x,y]] of [['bridge',crossing],['port',port]]){
  if(w[k]&&!left(w[k])&&!repaired(k))ribbon(ink,x,y,75)
 }
 ink.restore()
}
start()
