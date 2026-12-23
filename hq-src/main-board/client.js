(function(){
"use strict";
if(location.pathname==="/"&&location.hash&&location.hash.length>1){location.replace("/hq"+location.hash);return}
var I={
 bell:'<path d="M6 9a6 6 0 0112 0c0 6 2 7 2 7H4s2-1 2-7"/><path d="M10 20a2 2 0 004 0"/>',
 mail:'<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/>',
 phone:'<path d="M5 4h4l2 5-2.5 1.5a11 11 0 005 5L15 13l5 2v4a2 2 0 01-2 2A16 16 0 013 6a2 2 0 012-2"/>',
 text:'<path d="M21 12a8 8 0 01-11.6 7.1L4 20l1-4.6A8 8 0 1121 12z"/><path d="M9 11h.01M12 11h.01M15 11h.01"/>',
 people:'<circle cx="9" cy="8" r="3.2"/><path d="M3 20c0-3.3 2.7-5.5 6-5.5s6 2.2 6 5.5"/><circle cx="17" cy="9" r="2.4"/><path d="M16 14.6c2.8.2 5 2 5 4.9"/>',
 cal:'<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/><path d="M8 15l2.5 2.5L16 13"/>',
 money:'<circle cx="12" cy="12" r="9"/><path d="M15 9.2c-.5-1-1.6-1.6-3-1.6-1.8 0-3 .9-3 2.2 0 3 6 1.4 6 4.3 0 1.3-1.3 2.3-3 2.3-1.5 0-2.7-.6-3.2-1.7M12 5.8v12.4"/>',
 plus:'<circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/>',
 fax:'<path d="M7 8V3h10v5"/><rect x="3" y="8" width="18" height="10" rx="2"/><path d="M7 14h10v7H7z"/>',
 book:'<path d="M4 5a2 2 0 012-2h13v16H6a2 2 0 00-2 2z"/><path d="M4 19V5M9 7h6"/>',
 coach:'<path d="M4 13a8 8 0 0116 0"/><rect x="3" y="12" width="4" height="7" rx="1.5"/><rect x="17" y="12" width="4" height="7" rx="1.5"/><path d="M12 18v2.5M9.5 21h5"/>'
};
function svg(k){return '<svg viewBox="0 0 24 24" aria-hidden="true">'+I[k]+'</svg>'}
function esc(s){return String(s==null?"":s).replace(/[&<>"']/g,function(c){return{"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]})}
function unesc(s){return String(s||"").replace(/&quot;/g,'"').replace(/&#39;/g,"'").replace(/&amp;/g,"&").replace(/&lt;/g,"<").replace(/&gt;/g,">").replace(new RegExp("[\\u034f\\u200c\\u200b]","g"),"").replace(/\s+/g," ").trim()}
function ago(t){
 if(t==null||t==="")return "";
 var n;
 if(typeof t==="number")n=t;
 else if(t instanceof Date)n=t.getTime();
 else if(typeof t==="string"){
  var s=t.trim();
  if(!s)return "";
  if(/^-?\d+(\.\d+)?$/.test(s))n=Number(s);
  else n=Date.parse(s);
 }else return "";
 if(!isFinite(n))return "";
 if(n>0&&n<1e12)n=n*1000;
 var m=Math.round((Date.now()-n)/60000);
 if(!isFinite(m))return "";
 if(m<1)return "now";
 if(m<60)return m+"m";
 if(m<1440)return Math.round(m/60)+"h";
 var d=Math.round(m/1440);
 return isFinite(d)?d+"d":"";
}
function ph(n){var d=String(n||"").replace(/\D/g,"");if(d.length===11&&d[0]==="1")d=d.slice(1);return d.length===10?"("+d.slice(0,3)+") "+d.slice(3,6)+"-"+d.slice(6):String(n||"")}
function money(n){n=Number(n);if(!isFinite(n))return "-";var r=Math.round(n),sign=r<0?"-":"";return sign+"$"+Math.abs(r).toLocaleString("en-US")}
function plural(n,one,many){n=Number(n)||0;return n+" "+(n===1?one:many)}
function get(u){return fetch(u,{credentials:"same-origin",headers:{accept:"application/json"}}).then(function(r){if(!r.ok)throw new Error(u+" "+r.status);return r.json()})}
function store(k,v){try{if(v===undefined)return JSON.parse(localStorage.getItem(k)||"null");localStorage.setItem(k,JSON.stringify(v))}catch(e){return null}}
var S={hub:null,nt:null,ph:null},order=store("mb:order")||[],arranging=false,fails=[],focusMode="all",todayMode="cal",listOpen={},query="";
var gen=0,loading=false;
function sees(t){return !S.hub||!S.hub.me||(S.hub.me.tabs||[]).indexOf(t)>=0}
function rows(items,empty,key){
 if(!items.length)return '<div class="empty">'+esc(empty)+'</div>';
 var open=!!listOpen[key];
 var more=items.length>3?'<button type="button" class="btn morebtn" data-more="'+esc(key)+'">'+(open?"Show less":"Show all ("+items.length+")")+'</button>':'';
 return '<ul class="ls clip'+(open?' open':'')+'">'+items.join("")+'</ul>'+more;
}
function row(href,b,s,i){return '<li><a href="'+esc(href)+'">'+(b?'<b>'+esc(b)+'</b>':'')+'<span>'+esc(s)+'</span>'+(i?'<i>'+esc(i)+'</i>':'')+'</a></li>'}
function actHtml(a){
 var ext=/^https?:\/\//i.test(a[0]);
 return '<a class="btn'+(a[2]?' main':'')+'" href="'+esc(a[0])+'"'+(ext?' target="_blank" rel="noopener"':'')+'>'+esc(a[1])+'</a>';
}
var TILES={
 now:function(){var h=S.hub||{},al=h.alerts||[],n=al.filter(function(a){return a.level==="now"}).length;
  return{icon:"bell",title:"Needs you",sub:n?n+" urgent, "+(al.length-n)+" coming up":al.length?al.length+" coming up":"Nothing waiting",badge:n,hot:n>0,attn:al.length,href:"/hq#today",
   body:rows(al.slice(0,6).map(function(a){return '<li><a href="/hq#'+esc(a.tab||"today")+'"><em class="lv '+(a.level==="now"?"now":"")+'"></em><span class="wrapt">'+esc(a.text)+'</span></a></li>'}),"You are caught up.","now"),
   acts:[["/hq#tasks","Tasks",1],["/hq#approvals","Approvals",0,"approvals"]]}},
 msg:function(){var t=S.nt||{},c=t.counts||{},it=t.items||[];
  return{icon:"mail",title:"Messages",sub:(c.email||0)+" email, "+(c.sms||0)+" text"+(c.wa?", "+c.wa+" WhatsApp":""),badge:c.all||0,attn:c.all||0,href:"/hq#inbox",need:"inbox",
   body:rows(it.slice(0,6).map(function(m){return row("/hq#inbox",unesc(m.name),unesc(m.preview),ago(m.t))}),"No new messages.","msg"),
   acts:[["/hq#inbox","Open inbox",1],["/hq#google","Write email",0,"google"]]}},
 phone:function(){var p=S.ph||{},d=p.today||{},tx=(p.texts||[]).filter(function(x){return x.dir==="in"&&!x.read}),vm=(p.calls||[]).filter(function(x){return x.vm&&!x.read}),fx=(p.faxes||[]).filter(function(x){return x.dir==="in"&&!x.read}),missed=d.missed||0,n=tx.length+vm.length+fx.length+missed,names=p.names||{};
  function nm(o){var k=String(o||"").replace(/\D/g,"").slice(-10);return names[k]||ph(o)}
  var breakd=plural(vm.length,"voicemail","voicemails")+", "+plural(tx.length,"unread text","unread texts")+", "+plural(fx.length,"fax","faxes")+", "+plural(missed,"missed call","missed calls");
  var ls=vm.map(function(c){return{t:c.t,h:row("/hq#phone","Voicemail "+nm(c.other),c.text||"",ago(c.t))}}).concat(tx.map(function(x){return{t:x.t,h:row("/hq#phone","Text "+nm(x.other),x.text,ago(x.t))}})).concat(fx.map(function(x){return{t:x.t,h:row("/hq#phone","Fax "+nm(x.other),(x.pages?x.pages+" pages":""),ago(x.t))}})).sort(function(a,b){return stamp(b.t)-stamp(a.t)}).slice(0,6).map(function(x){return x.h});
  return{icon:"phone",title:"Phone, text and fax",sub:breakd,badge:n,attn:n,href:"/hq#phone",need:"phone",
   body:'<p class="break">'+esc((p.cfg&&p.cfg.prettyNumber?p.cfg.prettyNumber:"Business line")+" · "+breakd)+'</p>'+rows(ls,"No missed calls, unread texts or faxes.","phone"),
   acts:[["/hq#phone","Voicemail ("+vm.length+")",1],["/hq#phone","Texts ("+tx.length+")",0],["/hq#phone","Faxes ("+fx.length+")",0],["/hq#phone","Missed ("+missed+")",0]]}},
 people:function(){if(S.hub&&S.hub.me&&!sees("clients")&&!sees("leads"))return null;var h=S.hub||{},nl=h.newLeads||[],cl=h.clients||[];
  var ls=nl.slice(0,4).map(function(l){return row("/hq#leads",l.name||"New lead",[l.service,l.site||l.source].filter(Boolean).join(" - "),l.at||l.t?ago(l.at||l.t):"new")}).concat(cl.slice(0,Math.max(2,6-nl.length)).map(function(c){return row("/hq#clients",c.name||"Client",c.stageName||c.stage||c.service||"","")}));
  var href=sees("clients")?"/hq#clients":"/hq#leads";
  return{icon:"people",title:"Clients and leads",sub:nl.length+" new leads, "+cl.length+" clients",badge:nl.length,hot:nl.length>0,attn:nl.length,href:href,
   body:rows(ls,"No new leads and no clients on file yet.","people"),
   acts:[["/hq#clients","Clients",1,"clients"],["/hq#leads","Leads",0,"leads"],["/hq#mb","Moving Brothers LLC",0,"mb"]]}},
 today:function(){var h=S.hub||{},td=h.today||"",ev=(h.events||[]).filter(function(e){return !td||e.day>=td}).sort(function(a,b){return a.day<b.day?-1:a.day>b.day?1:stamp(a.t)-stamp(b.t)}),tk=((h.kpi||{}).tasks||[]).filter(function(t){return t.status!=="done"}),tn=ev.filter(function(e){return e.day===td}).length;
  if(!todayChosen&&!ev.length&&tk.length)todayMode="tasks";
  function when(e){if(e.day===td)return e.all?"today":(e.t?new Date(stamp(e.t)).toLocaleTimeString("en-US",{hour:"numeric",minute:"2-digit"}):"today");var d=new Date(e.day+"T12:00:00");return isNaN(d.getTime())?String(e.day||""):d.toLocaleDateString("en-US",{month:"short",day:"numeric"})}
  var cal=ev.slice(0,6).map(function(e){return row("/hq#calendar",when(e),e.title,"")});
  var tasks=tk.slice(0,6).map(function(t){return row("/hq#tasks",t.title||t.name||t.text||"Task",t.due||t.day||t.when||t.status||"open","")});
  var view=todayMode==="tasks"?"tasks":"cal";
  var body='<div class="segview" role="group" aria-label="Today view"><button type="button" class="btn'+(view==="cal"?" on":"")+'" data-today="cal" aria-pressed="'+(view==="cal"?"true":"false")+'">Calendar</button><button type="button" class="btn'+(view==="tasks"?" on":"")+'" data-today="tasks" aria-pressed="'+(view==="tasks"?"true":"false")+'">Tasks</button></div>'+(view==="tasks"?rows(tasks,"No open tasks.","today-tasks"):rows(cal,"Nothing on the calendar.","today-cal"));
  return{icon:"cal",title:"Today",sub:tn+" on the calendar today, "+tk.length+" open tasks",badge:0,attn:(tn>0||tk.length>0)?tn+tk.length:0,href:"/hq#today",
   body:body,
   acts:[["/hq#today","My day",1],["/hq#calendar","Calendar",0,"calendar"],["/hq#tasks","Tasks ("+tk.length+")",0,"tasks"]]}},
 money:function(){var m=((S.hub||{}).snaps||{}).money;if(!sees("money")||!m)return TILES.study();
  var rc=(m.recent||[]).slice(0,5).map(function(r){return row("/hq#money",money(r.amount),r.name||r.desc||r.memo||"",r.date||"")});
  var inv=m.openInv?'<p class="openinv">'+esc(plural(m.openInv,"open invoice","open invoices"))+'</p>':"";
  return{icon:"money",title:"Money",sub:"In "+money(m.in30)+" and out "+money(m.out30)+" in 30 days",big:money(m.cash),attn:Number(m.openInv)||0,href:"/hq#money",
   body:inv+rows(rc,"No recent activity loaded.","money"),
   acts:[["/hq#money","Money",1],["/hq#payroll","Payroll",0,"payroll"]]}},
 study:function(){return{icon:"book",title:"Study",sub:"Courses and practice",attn:0,href:"/hq#study",body:rows([],"Open your study plan and today's block.","study"),acts:[["/hq#study","Study",1],["https://study.solvinglifewith.com/sim/","Tax simulator",0]]}}
};
var todayChosen=false;
var DEF=["now","msg","phone","people","today","money"];
function stamp(t){if(t==null||t==="")return 0;var n=typeof t==="number"?t:(typeof t==="string"&&/^-?\d+(\.\d+)?$/.test(t.trim())?Number(t):Date.parse(t));if(!isFinite(n))return 0;if(n>0&&n<1e12)n*=1000;return n}
function ord(){var o=(order||[]).filter(function(k){return DEF.indexOf(k)>=0});DEF.forEach(function(k){if(o.indexOf(k)<0)o.push(k)});return o}
function roleKeys(){return ord().filter(function(k){var t=TILES[k]();return !!(t&&!(t.need&&!sees(t.need)))})}
function shownKeys(){return roleKeys().filter(function(k){if(arranging||focusMode!=="attn")return true;var t=TILES[k]();return !!(t&&t.attn>0)})}
function counts(){
 var h=S.hub||{},al=(h.alerts||[]).filter(function(a){return a.level==="now"}).length;
 var unread=((S.nt||{}).counts||{}).all||0;
 var p=S.ph||{},d=p.today||{};
 var tx=(p.texts||[]).filter(function(x){return x.dir==="in"&&!x.read}).length;
 var vm=(p.calls||[]).filter(function(x){return x.vm&&!x.read}).length;
 var fx=(p.faxes||[]).filter(function(x){return x.dir==="in"&&!x.read}).length;
 var phoneN=tx+vm+fx+(d.missed||0);
 var leads=(h.newLeads||[]).length;
 var tasks=((h.kpi||{}).tasks||[]).filter(function(t){return t.status!=="done"}).length;
 var td=h.today||"",events=(h.events||[]).filter(function(e){return e.day===td}).length;
 return{urgent:al,unread:unread,phone:phoneN,leads:leads,tasks:tasks,events:events};
}
function commit(keys){var rest=ord().filter(function(k){return keys.indexOf(k)<0});order=keys.concat(rest);store("mb:order",order);draw()}
function draw(){
 var keys=shownKeys(),g=document.getElementById("grid"),h="";
 keys.forEach(function(k){var t=TILES[k]();if(!t)return;
  h+='<section class="tile'+(t.hot?" hot":"")+'" data-k="'+k+'" data-title="'+esc(t.title)+'" data-sub="'+esc(t.sub)+'"><a class="th" href="'+esc(t.href)+'"><div class="ic">'+svg(t.icon)+(t.badge?'<em class="dot">'+(t.badge>99?"99+":t.badge)+'</em>':'')+'</div><div class="tt"><h2>'+esc(t.title)+'</h2><span>'+esc(t.sub)+'</span></div>'+(t.big?'<div class="big">'+esc(t.big)+'</div>':'')+'</a>'+t.body+'<div class="acts">'+(t.acts||[]).filter(function(a){return !a[3]||sees(a[3])}).map(actHtml).join("")+'</div><div class="mv"><button type="button" class="drag" draggable="'+(arranging?"true":"false")+'" data-drag="'+k+'" aria-label="Drag '+esc(t.title)+'">⠿</button><button type="button" data-mv="-1" aria-label="Move '+esc(t.title)+' earlier">&#8592;</button><button type="button" data-mv="1" aria-label="Move '+esc(t.title)+' later">&#8594;</button></div></section>';
 });
 g.innerHTML=h;g.className="grid"+(arranging?" arr":"");
 var emptyNote=document.getElementById("attnempty");
 if(emptyNote)emptyNote.hidden=!(focusMode==="attn"&&!arranging&&!keys.length);
 var hub=S.hub;if(hub&&hub.me){var hr=new Date().getHours();document.getElementById("hi").textContent=(hr<12?"Good morning, ":hr<18?"Good afternoon, ":"Good evening, ")+String(hub.me.name||"").split(" ")[0];
  var c=counts();
  document.getElementById("sub").textContent=new Date().toLocaleDateString("en-US",{weekday:"long",month:"long",day:"numeric"})+" - "+(c.urgent?c.urgent+" urgent":"nothing urgent")+", "+c.unread+" new messages";
  var tabs=(hub.team&&hub.team.tabs)||[],mine=hub.me.tabs||[];
  document.getElementById("chips").innerHTML=tabs.filter(function(t){return mine.indexOf(t[0])>=0}).map(function(t){return '<a class="chip" href="/hq#'+esc(t[0])+'">'+esc(t[1])+'</a>'}).join("");
 }
 paintKpis();
 paintQuick();
 var e=document.getElementById("err"),et=document.getElementById("errt");
 if(fails.length){e.hidden=false;et.textContent="Some sections could not load ("+fails.join(", ")+"). The rest is current. If HQ stays down, use the manual backup guide in Google Drive: Tool documentation folder."}else e.hidden=true;
 var rb=document.getElementById("refresh");if(rb){rb.setAttribute("aria-busy",loading?"true":"false");rb.textContent=loading?"Refreshing…":"Refresh"}
 var ab=document.getElementById("arr");if(ab){ab.className="pill"+(arranging?" on":"");ab.textContent=arranging?"Done":"Arrange";ab.setAttribute("aria-pressed",arranging?"true":"false")}
 var reset=document.getElementById("reset");if(reset)reset.hidden=!arranging;
 var fa=document.getElementById("focusall"),fb=document.getElementById("focus");
 if(fa&&fb){fa.className="btn"+(focusMode==="all"?" on":"");fb.className="btn"+(focusMode==="attn"?" on":"");fa.setAttribute("aria-pressed",focusMode==="all"?"true":"false");fb.setAttribute("aria-pressed",focusMode==="attn"?"true":"false")}
 document.getElementById("foot").textContent="Main board 2.0 · Solving Life LLC · updated "+new Date().toLocaleTimeString("en-US",{hour:"numeric",minute:"2-digit"})+" · refreshes every minute";
 fillCallers();
 paintLineMeta();
 applyFilter();
 fixArrows();
}
function paintKpis(){
 var c=counts(),box=document.getElementById("kpis");if(!box)return;
 var items=[{go:"now",label:"Urgent",n:c.urgent,hot:c.urgent>0},{go:"msg",label:"Unread messages",n:c.unread,show:sees("inbox")},{go:"phone",label:"Phone/SMS/Fax",n:c.phone,show:sees("phone")},{go:"people",label:"New leads",n:c.leads,show:sees("clients")||sees("leads"),hot:c.leads>0},{go:"today",mode:"tasks",label:"Open tasks",n:c.tasks},{go:"today",mode:"cal",label:"Today's events",n:c.events}];
 box.innerHTML=items.filter(function(it){return it.show!==false}).map(function(it){return '<button type="button" class="kpi'+(it.hot?" hot":"")+'" data-go="'+it.go+'"'+(it.mode?' data-gomode="'+it.mode+'"':'')+'>'+esc(it.label)+' <b>'+esc(it.n)+'</b></button>'}).join("");
}
function paintQuick(){
 var q=[["/hq#phone","phone","Call","phone"],["/hq#phone","text","Text","phone"],["/hq#google","mail","Email","google"],["/hq#phone","fax","Fax","phone"],["/hq#clients","plus","New client","clients"],["https://study.solvinglifewith.com/sim/","book","Simulator",""],["#coach","coach","Live Call Coach",""]];
 q=q.filter(function(a){return !a[3]||sees(a[3])});
 var n=q.length,mobile=n<=1?1:(n===2||n===4?2:3);
 var el=document.getElementById("quick");
 el.style.setProperty("--qc-d",String(Math.max(1,Math.min(n,8))));
 el.style.setProperty("--qc-m",String(mobile));
 el.className="quick"+((mobile===3&&n%3===1)?" spanlast":"");
 el.innerHTML=q.map(function(a){
  if(a[0]==="#coach")return '<button type="button" class="q" id="qcoach" data-open-coach="1">'+svg(a[1])+'<span>'+esc(a[2])+'</span></button>';
  var ext=/^https?:\/\//i.test(a[0]);
  return '<a class="q" href="'+esc(a[0])+'"'+(ext?' target="_blank" rel="noopener"':'')+'>'+svg(a[1])+'<span>'+esc(a[2])+'</span></a>';
 }).join("");
}
function applyFilter(){
 var q=query.trim().toLowerCase(),hits=0;
 document.querySelectorAll("#grid section.tile").forEach(function(sec){
  var title=((sec.getAttribute("data-title")||"")+" "+(sec.getAttribute("data-sub")||"")).toLowerCase();
  var titleMatch=!!q&&title.indexOf(q)>=0;
  var lis=sec.querySelectorAll("ul.ls li"),rowHits=0;
  lis.forEach(function(li){
   var ok=!q||titleMatch||li.textContent.toLowerCase().indexOf(q)>=0;
   li.classList.toggle("hit",!!q&&ok&&!titleMatch);
   li.classList.toggle("hid",!!q&&!ok);
   if(!q||ok)rowHits++;
  });
  var show=!q||titleMatch||rowHits>0;
  sec.classList.toggle("hid",!show);
  if(q&&show)hits+=titleMatch?Math.max(rowHits,1):rowHits;
 });
 document.querySelectorAll("#chips .chip").forEach(function(ch){
  var ok=!q||ch.textContent.toLowerCase().indexOf(q)>=0;
  ch.classList.toggle("hid",!!q&&!ok);
  if(q&&ok)hits++;
 });
 var nom=document.getElementById("nomatch"),qc=document.getElementById("qcount"),clr=document.getElementById("qclear");
 if(nom)nom.hidden=!(q&&hits===0);
 if(qc)qc.textContent=q?(hits===1?"1 match":hits+" matches"):"";
 if(clr)clr.hidden=!q;
}
function fixArrows(){
 var nodes=[].slice.call(document.querySelectorAll("#grid section.tile:not(.hid)"));
 nodes.forEach(function(sec,i){
  var left=sec.querySelector("[data-mv='-1']"),right=sec.querySelector("[data-mv='1']");
  if(left)left.disabled=i===0;
  if(right)right.disabled=i===nodes.length-1;
 });
}
function visibleDomKeys(){return [].slice.call(document.querySelectorAll("#grid section.tile:not(.hid)")).map(function(n){return n.getAttribute("data-k")})}
function moveKey(k,dir){
 var keys=visibleDomKeys(),i=keys.indexOf(k),j=i+dir;
 if(i<0||j<0||j>=keys.length)return;
 var tmp=keys[j];keys[j]=keys[i];keys[i]=tmp;
 commit(keys);
}
function placeKey(k,to){
 var keys=visibleDomKeys(),from=keys.indexOf(k),dest=keys.indexOf(to);
 if(from<0||dest<0||from===dest)return;
 keys.splice(from,1);keys.splice(dest,0,k);commit(keys);
}
function goTile(k,mode){
 if(mode){todayMode=mode;todayChosen=true}
 var el=document.querySelector('#grid section[data-k="'+k+'"]');
 if((!el||el.classList.contains("hid"))&&focusMode==="attn"){focusMode="all";draw();el=document.querySelector('#grid section[data-k="'+k+'"]')}
 if(el&&el.scrollIntoView)el.scrollIntoView({block:"nearest",behavior:"smooth"});
}
function load(){
 var my=++gen;loading=true;paintRefresh();
 var localFails=[];
 var jobs=[["hub","/api/hub","day"],["nt","/api/inbox/notif","messages"],["ph","/api/ph","phone"]];
 var left=jobs.length;
 jobs.forEach(function(j){
  get(j[1]).then(function(d){if(my!==gen)return;S[j[0]]=d},function(){if(my!==gen)return;var tab=j[0]==="nt"?"inbox":"phone";if(j[0]==="hub"||sees(tab))localFails.push(j[2])}).then(function(){
   if(my!==gen)return;
   left--;
   if(left===0){fails=localFails.slice();loading=false;draw()}
   else if(j[0]==="hub"&&S.hub){fails=localFails.slice();draw()}
  });
 });
}
function paintRefresh(){var rb=document.getElementById("refresh");if(!rb)return;rb.setAttribute("aria-busy",loading?"true":"false");rb.textContent=loading?"Refreshing…":"Refresh"}
function setTheme(mode){
 if(mode==="light"||mode==="dark")document.documentElement.setAttribute("data-theme",mode);
 else document.documentElement.removeAttribute("data-theme");
 store("mb:theme",mode||"system");
 var b=document.getElementById("theme");
 if(b)b.setAttribute("aria-label",mode==="dark"?"Color theme dark. Switch to light.":"Color theme light. Switch to dark.");
}
function effectiveDark(){
 var m=document.documentElement.getAttribute("data-theme");
 if(m==="dark")return true;if(m==="light")return false;
 return window.matchMedia&&window.matchMedia("(prefers-color-scheme: dark)").matches;
}
var activeLine="regular",speaker="Caller",autoOn=true,drawerOpen=false,lastFocus=null;
var talk={regular:[]},seen={regular:{}},carrierStatus={regular:"idle"},lastUtterAt={regular:0};
var ctx={regular:{topic:"General",caller:"",notes:""}};
var micOn=false,micPaused=false,rec=null,interim="",localSeq=1,carrierOff=false,liveCtl=null;
var coachTimer=null,coachAt=0,coachBusy=false,coachAgain=null;
function lineName(){return "Regular Line"}
function lineLabel(){var cfg=(S.ph&&S.ph.cfg)||{};return cfg.prettyNumber||"(720) 640-1644"}
function lineState(line){
 var c=carrierStatus[line]||"idle";
 var recent=lastUtterAt[line]&&Date.now()-lastUtterAt[line]<20000;
 if(c==="live"||recent)return "Live Call";
 if((line===activeLine&&micOn&&!micPaused)||c==="listening")return "Listening";
 return "Idle";
}
function paintStatus(){
 var el=document.getElementById("linestatus");
 if(el)el.textContent=lineState("regular");
 var sp=document.getElementById("speaker");
 if(sp){sp.textContent="Speaker: "+speaker;sp.setAttribute("aria-pressed",speaker==="Me"?"true":"false");sp.classList.toggle("on",speaker==="Me")}
 var ac=document.getElementById("autocoach");
 if(ac){ac.classList.toggle("on",autoOn);ac.setAttribute("aria-pressed",autoOn?"true":"false")}
 var pause=document.getElementById("mic-pause");
 if(pause)pause.textContent=micPaused?"Resume":"Pause";
}
function paintLineMeta(){
 var el=document.getElementById("linenum");
 if(el)el.textContent=lineName(activeLine)+" · "+lineLabel(activeLine);
 paintStatus();
}
function fillCallers(){
 var names=[],dl=document.getElementById("callers");if(!dl)return;
 function add(n){n=String(n||"").trim();if(n&&names.indexOf(n)<0)names.push(n)}
 var p=S.ph||{},nm=p.names||{};
 Object.keys(nm).forEach(function(k){add(nm[k])});
 var h=S.hub||{};
 (h.clients||[]).forEach(function(c){add(c.name)});
 (h.newLeads||[]).forEach(function(c){add(c.name)});
 (p.calls||[]).concat(p.texts||[],p.faxes||[]).forEach(function(row){var k=String(row.other||"").replace(/\D/g,"").slice(-10);add(nm[k]||row.name)});
 dl.innerHTML=names.slice(0,40).map(function(n){return '<option value="'+esc(n)+'"></option>'}).join("");
}
function saveCtx(){
 var c=ctx[activeLine];if(!c)return;
 var caller=document.getElementById("caller"),notes=document.getElementById("callnotes");
 if(caller)c.caller=caller.value;if(notes)c.notes=notes.value;
}
function loadCtx(){
 var c=ctx[activeLine];
 var caller=document.getElementById("caller"),notes=document.getElementById("callnotes");
 if(caller)caller.value=c.caller||"";if(notes)notes.value=c.notes||"";
 document.querySelectorAll("[data-topic]").forEach(function(b){
  var on=b.getAttribute("data-topic")===c.topic;
  b.setAttribute("aria-pressed",on?"true":"false");b.classList.toggle("on",on);
 });
}
function setLine(){activeLine="regular"}
function paintTranscript(){
 var box=document.getElementById("transcript");if(!box)return;
 var rows=talk[activeLine]||[];
 if(!rows.length&&!interim){box.innerHTML='<p class="empty">No lines yet. Start the mic or type what you hear.</p>';return}
 box.innerHTML=rows.map(function(u){return '<div class="trow"><b>'+esc(u.speaker)+'</b><span>'+esc(u.text)+'</span></div>'}).join("")+(interim?'<div class="trow interim"><b>'+esc(speaker)+'</b><span>'+esc(interim)+'</span></div>':"");
 box.scrollTop=box.scrollHeight;
}
function addUtterance(line,who,text,t,coachable,id){
 text=String(text||"").replace(/\s+/g," ").trim();if(!text)return;
 var row={id:id||("local-"+line+"-"+(localSeq++)),speaker:who==="Me"?"Me":"Caller",text:text,t:t||Date.now()};
 talk[line]=talk[line]||[];
 if(talk[line].some(function(u){return u.id===row.id}))return;
 talk[line].push(row);if(talk[line].length>80)talk[line]=talk[line].slice(-80);
 lastUtterAt[line]=Date.now();
 if(line===activeLine){paintTranscript();paintChecklist()}
 paintStatus();
 if(coachable&&row.speaker==="Caller"&&autoOn)scheduleCoach();
}
function paintChecklist(){
 var box=document.getElementById("checklist");if(!box)return;
 var text=(talk.regular||[]).map(function(u){return u.text}).join(" ");
 var items=[["years","Tax years",/20\d{2}|tax year/],["filing","Filing status",/filing status|\bsingle\b|\bmarried\b|head of household/],["businesses","Businesses",/business|\bllc\b|self-employed/],["states","States",/\b(state|colorado|california|florida|texas)\b/],["rentals","Rentals",/\brental/],["irs","IRS letters",/irs letter|cp2000|irs notice/]];
 var next="";
 box.innerHTML=items.map(function(item){
  var on=item[2].test(text.toLowerCase());
  if(!on&&!next)next=item[1];
  return '<li class="'+(on?"done":"")+'">'+esc(item[0]==="years"?"Tax years":item[1])+'</li>';
 }).join("");
 var ask=document.getElementById("asknext");
 if(ask)ask.textContent=next?("Ask next: "+(next==="Tax years"?"Which tax years do you need filed?":next==="Filing status"?"What is your filing status?":next==="Businesses"?"How many businesses are in the return?":next==="States"?"Which states do you need to file?":next==="Rentals"?"Do you have any rental properties?":"Have you received any IRS letters?")):"";
}
function loadCaller(){
 var phone=(document.getElementById("caller")&&document.getElementById("caller").value)||"";
 fetch("/api/ph/caller?phone="+encodeURIComponent(phone),{credentials:"same-origin",headers:{accept:"application/json"}}).then(function(r){if(!r.ok)return null;return r.json()}).then(function(data){
  var card=document.getElementById("caller-card");if(!card)return;
  if(!data||!data.name){card.hidden=true;return}
  card.hidden=false;
  document.getElementById("caller-name").textContent=data.name;
  document.getElementById("caller-meta").textContent=[data.past,data.tasks,data.email,data.requests].filter(Boolean).join(" · ");
 }).catch(function(){});
}
function showObjection(kind){
 var text=kind==="scam"?"Solving Life LLC is a Filipino-American, family-owned business based in Arvada, Colorado. We are an Authorized IRS e-file Provider. We do not represent clients before the IRS. You can call (720) 640-1644.":kind==="expensive"?"I will not give a total for a complicated return. I can send the prices Solving Life LLC has published.":kind==="myself"?"You can file it yourself. Solving Life LLC can still review the return with you if you want.":"Stay with the company you trust. Solving Life LLC publishes its prices and serves all 50 states.";
 var big=document.getElementById("saybig");if(big)big.textContent=text;
}
function openCoach(){
 var dlg=document.getElementById("coach");if(!dlg)return;
 lastFocus=document.activeElement;drawerOpen=true;dlg.hidden=false;document.body.classList.add("coach-open");
 loadCtx();paintLineMeta();paintTranscript();paintChecklist();startLive();loadCaller();
 var close=document.getElementById("coach-close");if(close)close.focus();
}
function closeCoach(){
 saveCtx();drawerOpen=false;stopMic();stopLive();
 var dlg=document.getElementById("coach");if(dlg)dlg.hidden=true;
 document.body.classList.remove("coach-open");
 if(lastFocus&&lastFocus.focus){try{lastFocus.focus()}catch(e){}}
}
function stopLive(){if(liveCtl){try{liveCtl.abort()}catch(e){} liveCtl=null}}
function startLive(){
 stopLive();carrierOff=false;paintCarrierNote();
 var line=activeLine,ctl=new AbortController();liveCtl=ctl;pullLive(line,ctl);
}
function pullLive(line,ctl){
 if(!drawerOpen||ctl.signal.aborted||activeLine!==line)return;
 fetch("/api/call-coach/live?line="+encodeURIComponent(line),{credentials:"same-origin",headers:{accept:"application/json, text/event-stream"},signal:ctl.signal}).then(function(r){
  if(ctl.signal.aborted)return "stop";
  if(r.status===404||r.status===501){carrierOff=true;paintCarrierNote();return "stop"}
  var ct=r.headers.get("content-type")||"";
  if(ct.indexOf("text/event-stream")>=0)return readSSE(r,line,ctl).then(function(){return "sse"});
  return r.json().then(function(data){applyLive(line,data);return "poll"}).catch(function(){return "poll"});
 }).catch(function(e){if(e&&e.name==="AbortError")return "stop";return "poll"}).then(function(kind){
  if(kind==="stop"||ctl.signal.aborted||!drawerOpen||activeLine!==line)return;
  setTimeout(function(){if(!ctl.signal.aborted&&drawerOpen&&activeLine===line)pullLive(line,ctl)},kind==="sse"?500:2000);
 });
}
function readSSE(res,line,ctl){
 if(!res.body||!res.body.getReader)return Promise.resolve();
 var reader=res.body.getReader(),dec=new TextDecoder(),buf="";
 function pump(){
  return reader.read().then(function(part){
   if(part.done||ctl.signal.aborted)return;
   buf+=dec.decode(part.value,{stream:true});
   var chunks=buf.split("\n\n");buf=chunks.pop();
   chunks.forEach(function(block){
    var data=block.split("\n").filter(function(l){return l.indexOf("data:")===0}).map(function(l){return l.slice(5).trim()}).join("\n");
    if(!data)return;
    try{applyLive(line,JSON.parse(data))}catch(e){}
   });
   return pump();
  });
 }
 return pump();
}
function applyLive(line,data){
 if(!data||typeof data!=="object")return;
 if(data.line&&data.line!==line)return;
 if(data.status)carrierStatus[line]=data.status;
 (data.utterances||[]).forEach(function(u){
  if(!u||!u.id||seen[line][u.id])return;
  seen[line][u.id]=1;
  addUtterance(line,u.speaker||"Caller",u.text,u.t||Date.now(),true,u.id);
 });
 paintStatus();
}
function paintCarrierNote(){
 var n=document.getElementById("carriernote");if(!n)return;
 n.hidden=!carrierOff;
 n.textContent=carrierOff?"Carrier stream is not connected. The mic and typed lines still work. Automatic streaming starts after the phone worker forwards both lines.":"";
}
function scheduleCoach(){
 clearTimeout(coachTimer);
 coachTimer=setTimeout(function(){
  var wait=4000-(Date.now()-coachAt);
  if(wait>0){coachTimer=setTimeout(function(){ask("coach","")},wait);return}
  ask("coach","");
 },700);
}
function ask(mode,hint){
 if(coachBusy){coachAgain={mode:mode,hint:hint||""};return}
 saveCtx();
 coachBusy=true;coachAt=Date.now();
 var st=document.getElementById("coachstatus");if(st)st.textContent=mode==="summary"?"Writing the summary…":"Coaching…";
 var c=ctx[activeLine];
 var payload={mode:mode,line:activeLine,lineNumber:lineLabel(activeLine),topic:c.topic,caller:c.caller,notes:c.notes,hint:hint||"",transcript:(talk[activeLine]||[]).slice(-24).map(function(u){return{speaker:u.speaker,text:u.text,t:u.t}})};
 fetch("/api/call-coach",{method:"POST",credentials:"same-origin",headers:{"content-type":"application/json",accept:"application/json"},body:JSON.stringify(payload)}).then(function(r){
  return r.json().catch(function(){return null}).then(function(data){return{status:r.status,data:data}});
 }).then(function(res){
  if(res.status===404||res.status===501){showSetup();return}
  if(!res.data||res.data.ok===false||res.status>=400){showSoft(res.data&&res.data.error);return}
  renderCards(res.data);
 }).catch(function(){showSoft("")}).then(function(){
  coachBusy=false;if(st)st.textContent="";
  var again=coachAgain;coachAgain=null;if(again)ask(again.mode,again.hint);
 });
}
function showSetup(){
 var n=document.getElementById("coachnotice");if(!n)return;n.hidden=false;
 n.textContent="Call Coach is not on this HQ worker yet. Transcription, notes, and export still work on this phone or computer. Add the routes in call-coach-worker.js to the Solving Life LLC HQ worker (sl-board). The Claude key stays in the worker settings.";
}
function showSoft(msg){
 var n=document.getElementById("coachnotice");if(!n)return;n.hidden=false;
 n.textContent=msg?String(msg).slice(0,240):"The coach could not answer just now. Your transcript is still here.";
}
function hideNotice(){var n=document.getElementById("coachnotice");if(!n)return;n.hidden=true;n.textContent=""}
function renderCards(data){
 hideNotice();
 var box=document.getElementById("coachcards");if(!box)return;
 if(data.mode==="summary"||(data.summary&&!data.say)){
  var acts=(data.actions||[]).map(function(a){return "<li>"+esc(a)+"</li>"}).join("");
  box.innerHTML='<article class="card"><h3>End-of-call summary</h3><p>'+esc(data.summary||"")+'</p></article><article class="card"><h3>Action items</h3>'+(acts?"<ul>"+acts+"</ul>":"<p>None yet.</p>")+'</article><article class="card"><h3>Note to copy</h3><p id="summarynote">'+esc(data.note||data.summary||"")+'</p><button type="button" class="btn" data-copy="summary">Copy</button></article>';
  return;
 }
 var advice=(data.advice||[]).map(function(a){return "<li>"+esc(a)+"</li>"}).join("");
 var facts=(data.facts||[]).map(function(a){return "<li>"+esc(a)+"</li>"}).join("");
 var big=document.getElementById("saybig");if(big)big.textContent=data.say||"";
 var ask=document.getElementById("asknext");if(ask&&data.askNext)ask.textContent="Ask next: "+data.askNext;
 box.innerHTML='<details><summary>Details</summary><article class="card"><h3>Say this next</h3><p id="saytext">'+esc(data.say||"")+'</p><button type="button" class="btn main" data-copy="say">Copy</button></article><article class="card"><h3>Tactical advice</h3>'+(advice?"<ul>"+advice+"</ul>":"<p>None yet.</p>")+'</article><article class="card"><h3>Key facts and rules</h3><p class="verify">Verify official rules before you quote them.</p>'+(facts?"<ul>"+facts+"</ul>":"")+"</article></details>";
}
function copyText(text,btn){
 function done(){if(btn)btn.textContent="Copied"}
 if(navigator.clipboard&&navigator.clipboard.writeText){navigator.clipboard.writeText(text).then(done).catch(function(){fallback();done()});return}
 fallback();done();
 function fallback(){var ta=document.createElement("textarea");ta.value=text;document.body.appendChild(ta);ta.select();try{document.execCommand("copy")}catch(e){}ta.remove()}
}
function exportNotes(){
 saveCtx();
 var c=ctx[activeLine],lines=["Solving Life LLC call notes",lineName(activeLine)+" "+lineLabel(activeLine),"Topic: "+c.topic];
 if(c.caller)lines.push("Caller: "+c.caller);if(c.notes)lines.push("Notes: "+c.notes);lines.push("");
 (talk[activeLine]||[]).forEach(function(u){lines.push(u.speaker+": "+u.text)});
 var text=lines.join("\n"),pre=document.getElementById("exportout");
 if(pre){pre.hidden=false;pre.textContent=text}
 try{var blob=new Blob([text],{type:"text/plain"}),a=document.createElement("a");a.href=URL.createObjectURL(blob);a.download="solving-life-call-notes.txt";document.body.appendChild(a);a.click();a.remove();setTimeout(function(){try{URL.revokeObjectURL(a.href)}catch(e){}},1500)}catch(e){}
}
function setMicNote(msg){var n=document.getElementById("micnote");if(n&&msg)n.textContent=msg}
function micStart(){
 var Ctor=window.SpeechRecognition||window.webkitSpeechRecognition;
 if(!Ctor){setMicNote("This browser has no speech recognition. Type each line below.");return}
 if(!rec){
  try{rec=new Ctor()}catch(e){setMicNote("The microphone did not start. Type each line below.");return}
  rec.continuous=true;rec.interimResults=true;
  rec.onresult=function(ev){
   var finalText="",mid="",i;
   for(i=ev.resultIndex;i<ev.results.length;i++){
    var piece=(ev.results[i][0]&&ev.results[i][0].transcript)||"";
    if(ev.results[i].isFinal)finalText+=piece;else mid+=piece;
   }
   interim=mid;
   if(finalText.trim()){addUtterance(activeLine,speaker,finalText.trim(),Date.now(),true);interim=""}
   paintTranscript();
  };
  rec.onerror=function(){};
  rec.onend=function(){if(micOn&&!micPaused){try{rec.start()}catch(e){}}};
 }
 micOn=true;micPaused=false;
 try{rec.start()}catch(e){micOn=false;setMicNote("The microphone did not start. Type each line below.")}
 paintStatus();
}
function micPause(){
 micPaused=!micPaused;
 if(rec){try{if(micPaused)rec.stop();else rec.start()}catch(e){}}
 paintStatus();
}
function stopMic(){micOn=false;micPaused=false;interim="";if(rec){try{rec.stop()}catch(e){}}paintStatus();paintTranscript()}
function exitArrange(){if(!arranging)return;arranging=false;draw()}
document.addEventListener("DOMContentLoaded",function(){
 var saved=store("mb:theme");if(saved==="light"||saved==="dark"||saved==="system")setTheme(saved);
 document.getElementById("grid").innerHTML=DEF.map(function(){return '<section class="tile"><div class="sk" style="width:55%"></div><div class="sk"></div><div class="sk" style="width:80%"></div><div class="sk" style="width:65%"></div></section>'}).join("");
 document.getElementById("theme").addEventListener("click",function(){setTheme(effectiveDark()?"light":"dark")});
 document.getElementById("refresh").addEventListener("click",function(){load()});
 document.getElementById("retry").addEventListener("click",function(){load()});
 document.getElementById("coachbtn").addEventListener("click",function(){openCoach()});
 document.getElementById("arr").addEventListener("click",function(){arranging=!arranging;if(arranging){query="";var qi=document.getElementById("qfind");if(qi)qi.value=""}draw()});
 document.getElementById("reset").addEventListener("click",function(){order=DEF.slice();store("mb:order",order);draw()});
 document.getElementById("focusall").addEventListener("click",function(){focusMode="all";draw()});
 document.getElementById("focus").addEventListener("click",function(){focusMode="attn";draw()});
 document.getElementById("qfind").addEventListener("input",function(){query=this.value||"";applyFilter();fixArrows()});
 document.getElementById("qclear").addEventListener("click",function(){query="";var qi=document.getElementById("qfind");qi.value="";qi.focus();applyFilter();fixArrows()});
 document.getElementById("quick").addEventListener("click",function(ev){var b=ev.target.closest&&ev.target.closest("[data-open-coach]");if(!b)return;ev.preventDefault();openCoach()});
 document.getElementById("kpis").addEventListener("click",function(ev){var b=ev.target.closest&&ev.target.closest("[data-go]");if(!b)return;goTile(b.getAttribute("data-go"),b.getAttribute("data-gomode"))});
 document.getElementById("grid").addEventListener("click",function(ev){
  var b=ev.target.closest?ev.target.closest("button"):null;if(!b||!document.getElementById("grid").contains(b))return;
  if(b.hasAttribute("data-today")){todayMode=b.getAttribute("data-today")==="tasks"?"tasks":"cal";todayChosen=true;draw();return}
  if(b.hasAttribute("data-more")){var mk=b.getAttribute("data-more");listOpen[mk]=!listOpen[mk];draw();return}
  if(b.hasAttribute("data-mv")){var sec=b.closest("section.tile");if(!sec)return;moveKey(sec.getAttribute("data-k"),parseInt(b.getAttribute("data-mv"),10))}
 });
 var dragK=null;
 document.getElementById("grid").addEventListener("dragstart",function(ev){var h=ev.target.closest&&ev.target.closest("[data-drag]");if(!h||!arranging)return;dragK=h.getAttribute("data-drag");try{ev.dataTransfer.setData("text/plain",dragK);ev.dataTransfer.effectAllowed="move"}catch(e){}});
 document.getElementById("grid").addEventListener("dragover",function(ev){if(!arranging||!dragK)return;var sec=ev.target.closest&&ev.target.closest("section.tile");if(!sec)return;ev.preventDefault();sec.classList.add("dragover")});
 document.getElementById("grid").addEventListener("dragleave",function(ev){var sec=ev.target.closest&&ev.target.closest("section.tile");if(sec)sec.classList.remove("dragover")});
 document.getElementById("grid").addEventListener("drop",function(ev){if(!arranging||!dragK)return;var sec=ev.target.closest&&ev.target.closest("section.tile");if(!sec)return;ev.preventDefault();var to=sec.getAttribute("data-k");placeKey(dragK,to);dragK=null});
 document.getElementById("grid").addEventListener("dragend",function(){dragK=null;document.querySelectorAll(".dragover").forEach(function(n){n.classList.remove("dragover")})});
 document.getElementById("coach-close").addEventListener("click",closeCoach);
 document.getElementById("coach").addEventListener("click",function(ev){if(ev.target.id==="coach")closeCoach()});
 document.querySelectorAll("[data-obj]").forEach(function(b){b.addEventListener("click",function(){showObjection(b.getAttribute("data-obj"))})});
 document.querySelectorAll("[data-topic]").forEach(function(b){b.addEventListener("click",function(){ctx[activeLine].topic=b.getAttribute("data-topic");loadCtx()})});
 document.getElementById("caller").addEventListener("input",saveCtx);
 document.getElementById("callnotes").addEventListener("input",saveCtx);
 document.getElementById("speaker").addEventListener("click",function(){speaker=speaker==="Me"?"Caller":"Me";paintStatus()});
 document.getElementById("mic-start").addEventListener("click",micStart);
 document.getElementById("mic-pause").addEventListener("click",micPause);
 document.getElementById("mic-stop").addEventListener("click",stopMic);
 document.getElementById("addform").addEventListener("submit",function(ev){ev.preventDefault();var input=document.getElementById("typed"),text=input.value;input.value="";addUtterance(activeLine,speaker,text,Date.now(),true)});
 document.getElementById("autocoach").addEventListener("click",function(){autoOn=!autoOn;paintStatus()});
 document.getElementById("coachnow").addEventListener("click",function(){ask("coach","")});
 document.getElementById("summarybtn").addEventListener("click",function(){ask("summary","")});
 document.getElementById("exportbtn").addEventListener("click",exportNotes);
 document.querySelectorAll("[data-hint]").forEach(function(b){b.addEventListener("click",function(){ask("coach",b.getAttribute("data-hint")||"")})});
 document.getElementById("coach").addEventListener("click",function(ev){var b=ev.target.closest&&ev.target.closest("[data-copy]");if(!b)return;var id=b.getAttribute("data-copy")==="summary"?"summarynote":"saytext";var node=document.getElementById(id);copyText(node?node.textContent:"",b)});
 document.addEventListener("keydown",function(ev){
  var tag=(ev.target&&ev.target.tagName)||"";
  var typing=tag==="INPUT"||tag==="TEXTAREA"||(ev.target&&ev.target.isContentEditable);
  if(ev.key==="/"&&!typing&&!(ev.metaKey||ev.ctrlKey||ev.altKey)){ev.preventDefault();document.getElementById("qfind").focus();return}
  if(ev.key!=="Escape")return;
  var qi=document.getElementById("qfind");
  if(qi&&(qi.value||document.activeElement===qi)&&qi.value){query="";qi.value="";applyFilter();fixArrows();return}
  if(drawerOpen){closeCoach();return}
  if(arranging){exitArrange();return}
  if(document.activeElement===qi)qi.blur();
 });
 load();
 setInterval(function(){if(!document.hidden&&!arranging)load()},60000);
 document.addEventListener("visibilitychange",function(){if(!document.hidden&&!arranging)load()});
});
})();
