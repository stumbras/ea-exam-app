(function(){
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
 book:'<path d="M4 5a2 2 0 012-2h13v16H6a2 2 0 00-2 2z"/><path d="M4 19V5M9 7h6"/>'
};
function svg(k){return '<svg viewBox="0 0 24 24" aria-hidden="true">'+I[k]+'</svg>'}
function esc(s){return String(s==null?"":s).replace(/[&<>"']/g,function(c){return{"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]})}
function unesc(s){return String(s||"").replace(/&quot;/g,'"').replace(/&#39;/g,"'").replace(/&amp;/g,"&").replace(/&lt;/g,"<").replace(/&gt;/g,">").replace(new RegExp("[\\u034f\\u200c\\u200b]","g"),"").replace(/\s+/g," ").trim()}
function ago(t){var m=Math.max(0,Math.round((Date.now()-t)/6e4));return m<1?"now":m<60?m+"m":m<1440?Math.round(m/60)+"h":Math.round(m/1440)+"d"}
function ph(n){var d=String(n||"").replace(/\D/g,"");if(d.length===11&&d[0]==="1")d=d.slice(1);return d.length===10?"("+d.slice(0,3)+") "+d.slice(3,6)+"-"+d.slice(6):String(n||"")}
function money(n){n=Number(n);return isFinite(n)?"$"+Math.round(n).toLocaleString("en-US"):"-"}
function get(u){return fetch(u,{credentials:"same-origin",headers:{accept:"application/json"}}).then(function(r){if(!r.ok)throw new Error(u+" "+r.status);return r.json()})}
function store(k,v){try{if(v===undefined)return JSON.parse(localStorage.getItem(k)||"null");localStorage.setItem(k,JSON.stringify(v))}catch(e){return null}}
var S={hub:null,nt:null,ph:null},order=store("mb:order")||[],arranging=false,fails=[];
function sees(t){return !S.hub||!S.hub.me||(S.hub.me.tabs||[]).indexOf(t)>=0}
function rows(a,empty){return a.length?'<ul class="ls">'+a.join("")+'</ul>':'<div class="empty">'+esc(empty)+'</div>'}
function row(href,b,s,i){return '<li><a href="'+esc(href)+'">'+(b?'<b>'+esc(b)+'</b>':'')+'<span>'+esc(s)+'</span>'+(i?'<i>'+esc(i)+'</i>':'')+'</a></li>'}
var TILES={
 now:function(){var h=S.hub||{},al=h.alerts||[],n=al.filter(function(a){return a.level==="now"}).length;
  return{icon:"bell",title:"Needs you",sub:n?n+" urgent, "+(al.length-n)+" coming up":al.length?al.length+" coming up":"Nothing waiting",badge:n,hot:n>0,href:"/hq#today",
   body:rows(al.slice(0,5).map(function(a){return '<li><a href="/hq#'+esc(a.tab||"today")+'"><em class="lv '+(a.level==="now"?"now":"")+'"></em><span class="wrapt">'+esc(a.text)+'</span></a></li>'}),"You are caught up."),
   acts:[["/hq#tasks","Tasks",1],["/hq#approvals","Approvals",0,"approvals"]]}},
 msg:function(){var t=S.nt||{},c=t.counts||{},it=t.items||[];
  return{icon:"mail",title:"Messages",sub:(c.email||0)+" email, "+(c.sms||0)+" text"+(c.wa?", "+c.wa+" WhatsApp":""),badge:c.all||0,href:"/hq#inbox",need:"inbox",
   body:rows(it.slice(0,5).map(function(m){return row("/hq#inbox",unesc(m.name),unesc(m.preview),ago(m.t))}),"No new messages."),
   acts:[["/hq#inbox","Open inbox",1],["/hq#google","Write email",0,"google"]]}},
 phone:function(){var p=S.ph||{},d=p.today||{},tx=(p.texts||[]).filter(function(x){return x.dir==="in"&&!x.read}),vm=(p.calls||[]).filter(function(x){return x.vm&&!x.read}),fx=(p.faxes||[]).filter(function(x){return x.dir==="in"&&!x.read}),n=tx.length+vm.length+fx.length+(d.missed||0),names=p.names||{};
  function nm(o){var k=String(o||"").replace(/\D/g,"").slice(-10);return names[k]||ph(o)}
  var ls=vm.map(function(c){return{t:c.t,h:row("/hq#phone","Voicemail "+nm(c.other),c.text||"",ago(c.t))}}).concat(tx.map(function(x){return{t:x.t,h:row("/hq#phone","Text "+nm(x.other),x.text,ago(x.t))}})).concat(fx.map(function(x){return{t:x.t,h:row("/hq#phone","Fax "+nm(x.other),(x.pages?x.pages+" pages":""),ago(x.t))}})).sort(function(a,b){return b.t-a.t}).slice(0,5).map(function(x){return x.h});
  return{icon:"phone",title:"Phone, text and fax",sub:(p.cfg&&p.cfg.prettyNumber?p.cfg.prettyNumber:"Business line")+" - today "+(d.calls||0)+" calls, "+(d.textsIn||0)+" texts in",badge:n,href:"/hq#phone",need:"phone",
   body:rows(ls,"No missed calls, unread texts or faxes."),
   acts:[["/hq#phone","Call",1],["/hq#phone","Text",0],["/hq#phone","Fax",0]]}},
 people:function(){var h=S.hub||{},nl=h.newLeads||[],cl=h.clients||[];
  var ls=nl.slice(0,3).map(function(l){return row("/hq#leads",l.name||"New lead",[l.service,l.site||l.source].filter(Boolean).join(" - "),l.at||l.t?ago(l.at||l.t):"new")}).concat(cl.slice(0,Math.max(2,5-nl.length)).map(function(c){return row("/hq#clients",c.name||"Client",c.stageName||c.stage||c.service||"","")}));
  return{icon:"people",title:"Clients and leads",sub:nl.length+" new leads, "+cl.length+" clients",badge:nl.length,hot:nl.length>0,href:sees("clients")?"/hq#clients":"/hq#leads",
   body:rows(ls,"No new leads and no clients on file yet."),
   acts:[["/hq#clients","Clients",1,"clients"],["/hq#leads","Leads",0,"leads"],["/hq#mb","Moving Brothers LLC",0,"mb"]]}},
 today:function(){var h=S.hub||{},td=h.today||"",ev=(h.events||[]).filter(function(e){return e.day>=td}).sort(function(a,b){return a.day<b.day?-1:a.day>b.day?1:(a.t||0)-(b.t||0)}),tk=((h.kpi||{}).tasks||[]).filter(function(t){return t.status!=="done"}),tn=ev.filter(function(e){return e.day===td}).length;
  function when(e){if(e.day===td)return e.all?"today":new Date(e.t).toLocaleTimeString("en-US",{hour:"numeric",minute:"2-digit"});var d=new Date(e.day+"T12:00:00");return d.toLocaleDateString("en-US",{month:"short",day:"numeric"})}
  return{icon:"cal",title:"Today",sub:tn+" on the calendar today, "+tk.length+" open tasks",badge:0,href:"/hq#today",
   body:rows(ev.slice(0,5).map(function(e){return row("/hq#calendar",when(e),e.title,"")}),"Nothing on the calendar."),
   acts:[["/hq#today","My day",1],["/hq#calendar","Calendar",0,"calendar"],["/hq#tasks","Tasks ("+tk.length+")",0,"tasks"]]}},
 money:function(){var m=((S.hub||{}).snaps||{}).money;if(!sees("money")||!m)return TILES.study();
  var rc=(m.recent||[]).slice(0,4).map(function(r){return row("/hq#money",money(r.amount),r.name||r.desc||r.memo||"",r.date||"")});
  return{icon:"money",title:"Money",sub:"In "+money(m.in30)+" and out "+money(m.out30)+" in 30 days",big:money(m.cash),href:"/hq#money",
   body:rows(rc,(m.openInv?m.openInv+" open invoices. ":"")+"No recent activity loaded."),
   acts:[["/hq#money","Money",1],["/hq#payroll","Payroll",0,"payroll"]]}},
 study:function(){return{icon:"book",title:"Study",sub:"Courses and practice",href:"/hq#study",body:rows([],"Open your study plan and today's block."),acts:[["/hq#study","Study",1],["https://study.solvinglifewith.com/sim/","Tax simulator",0]]}}
};
var DEF=["now","msg","phone","people","today","money"];
function ord(){var o=order.filter(function(k){return DEF.indexOf(k)>=0});DEF.forEach(function(k){if(o.indexOf(k)<0)o.push(k)});return o}
function draw(){
 var g=document.getElementById("grid"),h="";
 ord().forEach(function(k,ix,all){var t=TILES[k]();if(t.need&&!sees(t.need))return;
  h+='<section class="tile'+(t.hot?" hot":"")+'" data-k="'+k+'"><a class="th" href="'+esc(t.href)+'"><div class="ic">'+svg(t.icon)+(t.badge?'<em class="dot" style="font-style:normal">'+(t.badge>99?"99+":t.badge)+'</em>':'')+'</div><div class="tt"><h2>'+esc(t.title)+'</h2><span>'+esc(t.sub)+'</span></div>'+(t.big?'<div class="big">'+esc(t.big)+'</div>':'')+'</a>'+t.body+'<div class="acts">'+t.acts.filter(function(a){return !a[3]||sees(a[3])}).map(function(a){return '<a class="btn'+(a[2]?" main":"")+'" href="'+esc(a[0])+'">'+esc(a[1])+'</a>'}).join("")+'</div><div class="mv"><button type="button" data-mv="-1" aria-label="Move '+esc(t.title)+' earlier"'+(ix===0?" disabled":"")+'>&#8592;</button><button type="button" data-mv="1" aria-label="Move '+esc(t.title)+' later"'+(ix===all.length-1?" disabled":"")+'>&#8594;</button></div></section>'});
 g.innerHTML=h;g.className="grid"+(arranging?" arr":"");
 var hub=S.hub;if(hub&&hub.me){var hr=new Date().getHours();document.getElementById("hi").textContent=(hr<12?"Good morning, ":hr<18?"Good afternoon, ":"Good evening, ")+String(hub.me.name||"").split(" ")[0];
  var al=(hub.alerts||[]).filter(function(a){return a.level==="now"}).length,c=((S.nt||{}).counts||{}).all||0;
  document.getElementById("sub").textContent=new Date().toLocaleDateString("en-US",{weekday:"long",month:"long",day:"numeric"})+" - "+(al?al+" urgent":"nothing urgent")+", "+c+" new messages";
  var tabs=(hub.team&&hub.team.tabs)||[],mine=hub.me.tabs||[];
  document.getElementById("chips").innerHTML=tabs.filter(function(t){return mine.indexOf(t[0])>=0}).map(function(t){return '<a class="chip" href="/hq#'+esc(t[0])+'">'+esc(t[1])+'</a>'}).join("");}
 var q=[["/hq#phone","phone","Call","phone"],["/hq#phone","text","Text","phone"],["/hq#google","mail","Email","google"],["/hq#phone","fax","Fax","phone"],["/hq#clients","plus","New client","clients"],["https://study.solvinglifewith.com/sim/","book","Simulator",""]];
 document.getElementById("quick").innerHTML=q.filter(function(a){return !a[3]||sees(a[3])}).map(function(a){return '<a class="q" href="'+a[0]+'">'+svg(a[1])+'<span>'+a[2]+'</span></a>'}).join("");
 var e=document.getElementById("err");e.style.display=fails.length?"block":"none";e.textContent=fails.length?"Some sections could not load ("+fails.join(", ")+"). The rest is current. If HQ stays down, use the manual backup guide in Google Drive: Tool documentation folder.":"";
 document.getElementById("foot").textContent="Main board 1.0 - updated "+new Date().toLocaleTimeString("en-US",{hour:"numeric",minute:"2-digit"})+" - refreshes every minute";
}
function load(){fails=[];var jobs=[["hub","/api/hub","day"],["nt","/api/inbox/notif","messages"],["ph","/api/ph","phone"]];var left=jobs.length;
 jobs.forEach(function(j){get(j[1]).then(function(d){S[j[0]]=d}).catch(function(){if(j[0]==="hub"||sees(j[0]==="nt"?"inbox":"phone"))fails.push(j[2])}).then(function(){if(--left===0||j[0]==="hub")draw()})})}
document.addEventListener("DOMContentLoaded",function(){
 document.getElementById("grid").innerHTML=DEF.map(function(){return '<section class="tile"><div class="sk" style="width:55%"></div><div class="sk"></div><div class="sk" style="width:80%"></div><div class="sk" style="width:65%"></div></section>'}).join("");
 document.getElementById("arr").addEventListener("click",function(){arranging=!arranging;this.className="pill"+(arranging?" on":"");this.textContent=arranging?"Done":"Arrange";this.setAttribute("aria-pressed",arranging?"true":"false");draw()});
 document.getElementById("grid").addEventListener("click",function(ev){var b=ev.target.closest?ev.target.closest("button[data-mv]"):null;if(!b)return;var k=b.parentNode.parentNode.getAttribute("data-k"),o=ord(),i=o.indexOf(k),j=i+parseInt(b.getAttribute("data-mv"),10);if(j<0||j>=o.length)return;o.splice(i,1);o.splice(j,0,k);order=o;store("mb:order",o);draw()});
 load();setInterval(function(){if(!document.hidden&&!arranging)load()},60000);
 document.addEventListener("visibilitychange",function(){if(!document.hidden&&!arranging)load()});
});
})();
