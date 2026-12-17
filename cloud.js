'use strict';
// Each account has an independent offline slot. The guest save is never replaced.
const cloud=(()=>{
 const {url,key:apiKey}=window.GJ_PUBLIC;
 const configured=(/^https:\/\/[a-z0-9]+\.supabase\.co$/.test(url)&&apiKey.startsWith('sb_publishable_'))||
   (location.hostname==='127.0.0.1'&&url===location.origin&&apiKey==='local-test');
 const guest='gilehja-bazaar-4',prefix=guest+':'+url+':',pointer=prefix+'active';
 const read=k=>{try{return JSON.parse(localStorage.getItem(k))}catch{return null}};
 let id=configured&&read(pointer),slot=id&&read(prefix+id);
 if(!slot?.save){slot=null;id=null}
 const playerKey=id?prefix+id:guest;
 let last=JSON.stringify(slot?.save),client,busy=false,user=null,remote,board,notice='',timer,leaving=false;
 let lastBoard=0,mode='',mail='';
 const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
 const err=code=>{throw Object.assign(new Error(code),{code})};
 const labels={
  conflict:'ذخیرهٔ دیگری روی سرور هست. برای مقایسه، بررسی ذخیره رو بزن.',
  name_taken:'این نام قبلاً ثبت شده. نام دیگه‌ای انتخاب کن.',
  invalid_name:'۲ تا ۱۴ حرف یا رقم فارسی و انگلیسی وارد کن. فاصله و خط تیره هم مجازه.',
  invalid_save:'این ذخیره با نسخهٔ فعلی بازی سازگار نیست.',
  invalid_credentials:'ایمیل یا رمز درست نیست.',
  user_already_exists:'قبلاً ثبت‌نام کردی. ورود رو بزن.',
  over_email_send_rate_limit:'سقف ارسال ایمیل پر شده. کمی بعد دوباره امتحان کن.',
  over_request_rate_limit:'کمی صبر کن و دوباره تلاش کن.',
  email_address_not_authorized:'ارسال ایمیل برای این نشانی هنوز فعال نشده.',
  email_not_confirmed:'اول ایمیلت رو تأیید کن و بعد وارد شو.',
  session:'برای اتصال دوباره، با همون حساب وارد شو.',
  offline:'اتصال برقرار نشد. ذخیرهٔ این دستگاه سر جاشه.',
  storage:'فضای ذخیرهٔ دستگاه رو بررسی کن.',
  auth:'ایمیل معتبر و رمز حداقل ۸ حرفی وارد کن.'
 };
 function badge(){
  const b=$('#account');b.hidden=demo;
  b.textContent=!id?'حساب آنلاین':slot.conflict?'بررسی ذخیره':slot.dirty?'در انتظار ذخیره':slot.rank?'رتبهٔ '+fa(slot.rank):'روستای من';
 }
 function persist(){
  if(!id||leaving)return;
  localStorage.setItem(playerKey,JSON.stringify(slot));badge()
 }
 function local(k,s){
  if(leaving)return;
  if(!id||k!==playerKey){localStorage.setItem(k,s);return}
  if(s===last)return;
  slot.save=JSON.parse(s);slot.dirty=true;persist();last=s;
  schedule()
 }
 function schedule(delay=12500){
  if(!id||timer||leaving||slot.conflict||!slot.dirty||mode==='again')return;
  timer=setTimeout(()=>{timer=null;flush()},delay)
 }
 function auth(){
  if(!configured)err('offline');
  return client??=new window.GilehAuth({url:url+'/auth/v1',headers:{apikey:apiKey},
    storageKey:prefix+'auth',autoRefreshToken:true,persistSession:true,detectSessionInUrl:false})
 }
 async function session(){
  const {data,error}=await auth().getSession();
  if(error||!data.session||data.session.user.id!==(id||user))err('session');
  return data.session
 }
 async function rpc(fn,args={}){
  const token=(await session()).access_token;
  const controller=new AbortController(),timeout=setTimeout(()=>controller.abort(),15000);
  try{
   const r=await fetch(url+'/rest/v1/rpc/gj_'+fn,{method:'POST',signal:controller.signal,
    headers:{apikey:apiKey,Authorization:'Bearer '+token,'Content-Type':'application/json'},body:JSON.stringify(args)});
   if(!r.ok)err(r.status===401?'session':'offline');
   const data=await r.json();if(data?.error)err(data.error);
   return data
  }finally{clearTimeout(timeout)}
 }
 // Accept both original whole cells and the finer placement grid.
 const coordinate=v=>Number.isFinite(v)&&v>=0&&v<40&&Number.isInteger(v*8);
 function check(r){
  const s=r?.save;
  if(!s||!Number.isInteger(r.rev)||s.version!==12||typeof s.name!=='string'||s.trialSequence||
     !Array.isArray(s.land)||!Array.isArray(s.objects)||!s.bag||!s.event||!Array.isArray(s.visits)||
     !s.visits.every(v=>Number.isInteger(v.order)&&jobs[v.order])||
     !s.objects.every(o=>Object.hasOwn(defs,o.k)&&Number.isInteger(o.id)&&coordinate(o.x)&&coordinate(o.y)&&Array.isArray(o.queue))||
     /[<>]/.test(JSON.stringify(s)))err('invalid_save');
  return r
 }
 function switchTo(next,r){
  if(next){
   check(r);
   const k=prefix+next,old=read(k);
   if(old?.dirty)localStorage.setItem(k+':backup',JSON.stringify(old));
   localStorage.setItem(k,JSON.stringify(r));
   localStorage.setItem(pointer,JSON.stringify(next))
  }else localStorage.removeItem(pointer);
  leaving=true;location.reload()
 }
 async function scores(){
  board=await rpc('board');
  if(board.rev>slot.rev){slot.conflict=true;notice=labels.conflict}
  slot.rank=board.rank;lastBoard=Date.now();persist()
 }
 async function upload(name,rev=slot.rev){
  const before=JSON.stringify(mainSave),data=JSON.parse(before);
  if(name!=null)data.name=name;
  const result=await rpc('write',{p_rev:rev,p_save:data});
  slot.dirty=before!==JSON.stringify(mainSave);
  mainSave.name=result.name;slot.save=JSON.parse(last=JSON.stringify(mainSave));
  if(!demo)$('#player span').textContent=result.name;
  Object.assign(slot,{rev:result.rev,updated:result.updated,conflict:false});
  persist();
  if(name!=null||mode==='replace')mode='';
  if(!mode){remote=undefined;notice='ذخیره شد.'}
  if(slot.dirty)schedule();
  if(Date.now()-lastBoard>300000)await scores().catch(()=>{})
 }
 function problem(e){
  if(e.code==='conflict'&&id){slot.conflict=true;persist()}
  if(e.code==='session'&&id)mode='again';
  notice=labels[e.code]||(e.name==='QuotaExceededError'?labels.storage:labels.offline)
 }
 async function flush(){
  if(!id||!slot.dirty||slot.conflict||leaving||mode==='again')return;
  if(busy||demo||remote||mode==='replace'){schedule();return}
  busy=true;
  try{await upload()}catch(e){problem(e);schedule(60000)}finally{busy=false;update()}
 }
 function update(){
  if(dialog.open&&['account','ranking'].includes(active)&&!$('#onlineName')&&!$('#onlineMail'))render()
 }
 function start(){
  badge();
  if(!id)return;
  schedule(1000);
  addEventListener('online',()=>schedule(500));
  document.addEventListener('visibilitychange',()=>{if(document.hidden)flush()});
  scores().catch(e=>{if(e.code==='session')problem(e)})
 }
 const when=t=>new Date(t).toLocaleString('fa-IR',{month:'short',day:'numeric',hour:'2-digit',minute:'2-digit'});
 const describe=s=>esc(s.name||'بدون نام')+' · '+fa(s.xp)+' تجربه · '+fa(s.coins)+' سکه';
 function view(){
  const btn=(k,v,alt=false)=>act('cloud:'+k,v,busy,alt?'alt':'');
  const back=btn('back','برگشت',true),logout=btn('logout','خروج از حساب',true);
  const name='<input dir="auto" autocomplete="off" enterkeyhint="done" maxlength="14" id="onlineName" placeholder="نام یکتای روستا" value="'+esc(state.name)+'">';
  const note='<div class="netNote" role="status">'+esc(busy?'در حال اتصال…':notice)+'</div>';
  const wrap=html=>'<section class="net">'+html+note+'</section>';
  if(!configured)return wrap('اتصال به سرور هنوز فعال نشده. بازی روی همین دستگاه ذخیره می‌شه.');
  if(active==='ranking'&&board)return wrap('<div class="rankTop">رتبهٔ تو · '+fa(board.rank||0)+'　'+btn('scores','تازه‌سازی')+' '+back+'</div>'+
    '<table><thead><tr><th>رتبه</th><th>روستا</th><th>تجربه</th></tr></thead><tbody>'+board.top.map(v=>'<tr class="'+(v.me?'mine':'')+'"><td>'+fa(v.pos)+'</td><td>'+esc(v.name)+'</td><td>'+fa(v.xp)+'</td></tr>').join('')+'</tbody></table>');
  if(mode==='again'||(!id&&!user))return wrap('<p>با همون ایمیل و رمز، روی گوشی دیگه هم بازی کن.</p>'+
    '<div class="fields"><input id="onlineMail" type="email" autocomplete="email" dir="ltr" placeholder="ایمیل" value="'+esc(mail)+'">'+
    '<input id="onlinePass" type="password" dir="ltr" autocomplete="current-password" placeholder="رمز عبور"></div>'+
    btn('in','ورود')+' '+(id?logout:btn('up','ساخت حساب',true))+
    small('ذخیرهٔ مهمان جدا می‌مونه. نام روستا و تجربه در جدول رتبه‌ها دیده می‌شن.'));
  if(mode==='rename')return wrap(name+btn('rename','ثبت نام جدید')+' '+back);
  if(mode==='restore')return wrap('<p>تغییرات ارسال‌نشدهٔ این گوشی کنار گذاشته می‌شه. از ذخیرهٔ سرور ادامه بدی؟</p>'+btn('confirmRestore','ادامه از سرور')+' '+btn('cancelRestore','برگشت',true));
  if(mode==='replace')return wrap('<p>ذخیرهٔ سرور با پیشرفت این دستگاه جایگزین بشه؟ این کار برگشت‌پذیر نیست.</p>'+btn('replace','جایگزینی روی سرور')+' '+back);
  if(mode==='logout')return wrap('<p>تغییراتت هنوز ارسال نشده. بعد از ورود دوباره می‌تونی ادامه بدی.</p>'+btn('quit','خروج با ذخیرهٔ محلی')+' '+back);
  if(remote){
   const here=id?slot:read(prefix+user);
   return wrap('<p>روی سرور · '+describe(remote.save)+'<br>'+when(remote.updated)+'</p>'+
    (here?'<p>روی گوشی · '+describe(here.save)+'</p>':'')+btn('restore','ادامه از سرور')+' '+
    (id?(remote.rev!==slot.rev?btn('keep','استفاده از این گوشی',true):'')+' '+back:((here?.dirty?btn('resume','ادامهٔ محلی'):'')+' '+logout)))
  }
  if(!id)return wrap(remote===null?'<p>انتقال روستای مهمان به حساب · '+fa(state.xp)+' تجربه</p>'+name+btn('create','ثبت روستا')+' '+logout:btn('compare','بررسی ذخیره')+' '+logout);
  return wrap('<div class="villageLine">'+icon(40)+'<div>'+describe(state)+'<br>'+small('آخرین ذخیرهٔ آنلاین · '+when(slot.updated))+'</div></div>'+
   (slot.conflict?'<p>روی دستگاه دیگری هم بازی کردی. قبل از ادامه دو ذخیره رو مقایسه کن.</p>':'')+
   btn('compare','بررسی ذخیره')+' '+(!slot.conflict?btn('save','ذخیرهٔ فوری')+' '+btn('edit','تغییر نام',true):'')+
   '<div>'+btn('scores','رتبه‌بندی روستاها',true)+' '+logout+'</div>')
 }
 async function run(action){
  if(busy||demo||leaving)return;
  busy=true;notice='';
  const msg=$('.netNote');if(msg)msg.textContent='در حال اتصال…';
  let page='account';
  try{
   switch(action){
    case 'up':case 'in':{
     mail=$('#onlineMail').value.trim();
     const password=$('#onlinePass').value;
     if(!mail||!$('#onlineMail').checkValidity()||password.length<8)err('auth');
     const {data,error}=await auth()[action==='up'?'signUp':'signInWithPassword']({email:mail,password});
     if(error)throw error;
     if(!data.session){notice='ایمیل تأیید رو باز کن و بعد وارد شو.';break}
     user=data.session.user.id;
     if(id&&id!==user){await auth().signOut({scope:'local'});user=null;err('session')}
     mode='';remote=undefined;
     const fresh=await rpc('read');remote=fresh?check(fresh):null;
     break
    }
    case 'create':{
     const s=JSON.parse(JSON.stringify(state));s.name=$('#onlineName').value;
     delete s.lesson;check({rev:1,save:s});
     const result=await rpc('write',{p_rev:0,p_save:s});
     s.name=result.name;switchTo(user,{save:s,rev:result.rev,updated:result.updated});break
    }
    case 'resume':switchTo(user,read(prefix+user));break;
    case 'logout':if(slot?.dirty){mode='logout';remote=undefined;break}
    // fall through
    case 'quit':{
     const {error}=await auth().signOut({scope:'local'});
     if(error)throw error;
     switchTo(null);break
    }
    case 'restore':
     if((slot||read(prefix+user))?.dirty){mode='restore';break}
     switchTo(id||user,remote);break;
    case 'confirmRestore':switchTo(id||user,remote);break;
    case 'compare':{
     const fresh=await rpc('read');remote=fresh?check(fresh):null;break
    }
    case 'cancelRestore':mode='';break;
    case 'keep':mode='replace';break;
    case 'replace':await upload(null,remote.rev);break;
    case 'save':await upload();break;
    case 'edit':mode='rename';break;
    case 'rename':await upload($('#onlineName').value);break;
    case 'scores':await scores();page='ranking';break;
    case 'back':mode='';remote=undefined;break
   }
  }catch(e){
   if(action==='create'&&e.code==='conflict')remote=undefined;
   problem(e)
  }finally{
   busy=false;
   if(!leaving&&dialog.open&&['account','ranking'].includes(active))show(page);
   if(!leaving){if(!dialog.open)close();schedule()}
  }
 }
 function close(){
  if(!id||busy)return;
  remote=undefined;if(mode!=='again')mode='';
  schedule()
 }
 return {playerKey,initial:slot?.save,online:!!id,view,run,start,local,badge,close}
})();
