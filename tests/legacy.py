"""Starter village from v8 for migration and multi-tile regression tests."""
LEGACY = """()=> {
function legacyStart(){
 let s={lesson:{},coins:280,xp:0,land:[...core],lotSize:4,objects:[],uid:0,bag:{114:5},orders:[25,1,2],sales:0,harvest:0,builds:0,sound:true,shipment:null};
 function add(k,x,y,wait=0){
  s.objects.push({id:++s.uid,k,x,y,rank:1,queue:[],end:produces(k)&&wait>=0?now()+wait*1000:0})
 }
 add('home',16,18);add('market',19,16);add('coop',16,21,-1);
 add('wheat',19,20);add('wheat',20,20);add('wheat',19,21,65);add('wheat',20,21,110);add('wheat',21,20,155);add('wheat',21,21,-1);
 add('tree',17,17);add('flower',18,17);add('flower',16,20);add('flower',21,18);add('tree',22,17);
 add('tree',17,23);add('flower',18,23);add('flower',22,16);add('flower',20,22);add('tree',16,16);
 add('cottage',19,18);add('cottage',20,18);add('barn',21,17);
 add('wheat',19,22);add('wheat',19,23);add('wheat',20,23);
 for(let x=18;x<=22;x++)add('path',x,19);
 for(let y=18;y<=23;y++)if(y!==19)add('path',18,y);
 for(let y=20;y<=23;y++)add('path',22,y);
 add('path',23,20);add('flower',21,23);add('well',16,17);
 return s
}
Object.assign(state,legacyStart(),{kitIssued:true,gems:8});
delete state.store; delete state.progression;
state.bag[127]=state.bag[128]=1;
Math.random=()=>.95;
initFour();resetCounters();resetView();sync();paint()
}"""
