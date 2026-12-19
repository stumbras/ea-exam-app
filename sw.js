// Offline support for EA Exam APP: the whole app is cached on first open, then served from the device.
// When there is a connection, a newer copy is fetched in the background and used on the next open.
const CACHE="ea-app-v5",FONTS="ea-fonts-v1",AUDIO="ea-audio-v1",FORMS="ea-forms-v1",SHORTS="kids-shorts-v1"; // SHORTS: kids Genius Shorts and Reward reels, saved when watched or by "Save all", kept across updates
 // FORMS: IRS/SSA form pages, saved by the app for offline use, kept across updates // AUDIO is filled and read by the app itself
const BASE=self.registration.scope,INDEX=BASE; // the folder address, not index.html: Cloudflare redirects /index.html to /, and a saved redirected copy cannot open a page ("This site can't be reached")
// light single-app pages (/cit-app /drive-app /moto-app /cdl-app): kept under their own address, not as the full app
const LIGHT=/^(cit|drive|moto|cdl)-app(\.html)?$/;
function navKey(href){try{const u=new URL(href);return LIGHT.test(u.href.slice(BASE.length).split(/[?#]/)[0])?u.origin+u.pathname:INDEX}catch(_){return INDEX}}
// the full app (INDEX) is no longer fetched at install: a visitor of a light page should not download it in the background.
// It is saved at activate for the page that is open, and on every visit by the fetch handler below.
const CORE=[BASE+"manifest.webmanifest",BASE+"icon-192.png",BASE+"icon-512.png",BASE+"icon-maskable-512.png",BASE+"apple-touch-icon.png",BASE+"manifest-65.webmanifest",BASE+"manifest-edpna.webmanifest",BASE+"manifest-kids.webmanifest",BASE+"apple-touch-icon-65.png",BASE+"apple-touch-icon-edpna.png",BASE+"icon-65-192.png",BASE+"icon-edpna-192.png"];
self.addEventListener("install",e=>{e.waitUntil(caches.open(CACHE).then(c=>c.addAll(CORE)).then(()=>self.skipWaiting()))});
async function saveOpenPages(){const c=await caches.open(CACHE);for(const w of await self.clients.matchAll({type:"window",includeUncontrolled:true})){if(!w.url.startsWith(BASE))continue;const key=navKey(w.url);if(await c.match(key))continue;try{const res=await fetch(key,{cache:"no-cache"});if(res&&res.ok&&!res.redirected)await c.put(key,res)}catch(_){}}}
self.addEventListener("activate",e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==CACHE&&k!==FONTS&&k!==AUDIO&&k!==FORMS&&k!==SHORTS).map(k=>caches.delete(k)))).then(()=>self.clients.claim()).then(saveOpenPages))});
// kids videos: served from the saved copy (with byte ranges, which phones need for video), otherwise from the network while a full copy is saved in the background
const MEDIA=/^https:\/\/www\.solvinglifellc\.com\/media\/(shorts|rewards)\/[a-z0-9_]+\.(mp4|jpg)$/i,SAVING=new Set();
async function rangeFrom(res,range){const buf=await res.arrayBuffer(),n=buf.byteLength,h={"Content-Type":"video/mp4","Accept-Ranges":"bytes"};
  const m=/bytes=(\d*)-(\d*)/.exec(range||"");if(!m||(m[1]===""&&m[2]===""))return new Response(buf,{status:200,headers:{...h,"Content-Length":String(n)}});
  let a=m[1]===""?Math.max(0,n-+m[2]):+m[1],b=m[1]!==""&&m[2]!==""?Math.min(+m[2],n-1):n-1;if(a>=n)return new Response(null,{status:416,headers:{"Content-Range":"bytes */"+n}});
  return new Response(buf.slice(a,b+1),{status:206,headers:{...h,"Content-Range":"bytes "+a+"-"+b+"/"+n,"Content-Length":String(b-a+1)}})}
async function mediaResp(e,r,key){const c=await caches.open(SHORTS),hit=await c.match(key);
  if(hit)return /\.mp4$/i.test(key)?rangeFrom(hit,r.headers.get("range")):hit;
  if(/\.mp4$/i.test(key)&&!SAVING.has(key)){SAVING.add(key);e.waitUntil(fetch(key,{mode:"cors"}).then(res=>res&&res.status===200?c.put(key,res):null).catch(()=>null).finally(()=>SAVING.delete(key)))}
  if(/\.jpg$/i.test(key)){try{const res=await fetch(key,{mode:"cors"});if(res&&res.ok)c.put(key,res.clone());return res}catch(_){return new Response("",{status:503})}}
  try{return await fetch(r)}catch(_){return new Response("",{status:503})}}
self.addEventListener("fetch",e=>{const r=e.request;if(r.method!=="GET")return;const u=new URL(r.url);
  if(u.origin===self.location.origin&&/^\/movers(\/|$)/.test(u.pathname))return; // Moving Brothers crew course: its own app with its own service worker (Dec 15 2026). Never answer it with the study app.
  if(MEDIA.test(r.url.split(/[?#]/)[0])){const key=r.url.split(/[?#]/)[0];e.respondWith(mediaResp(e,r,key));return}
  if(u.origin===self.location.origin&&(u.pathname.indexOf("/audio/")>=0||u.pathname.indexOf("/video/")>=0))return; // recorded audio: the app keeps its own saved copies
  if(u.origin===self.location.origin&&/\.pdf$/i.test(u.pathname))return;
  if(u.origin===self.location.origin&&u.href.startsWith(BASE+"forms/")){ // forms: saved copy first, then the network with a time limit, never a forever spinner
    e.respondWith((async()=>{const key=u.origin+u.pathname,fc=await caches.open(FORMS),hit=await fc.match(key);if(hit)return hit;
      const ctl=new AbortController(),t=setTimeout(()=>ctl.abort(),15000);
      try{const res=await fetch(key,{signal:ctl.signal});clearTimeout(t);if(res&&res.ok)fc.put(key,res.clone());return res}catch(_){clearTimeout(t);return new Response("Offline and this form is not saved yet.",{status:503,headers:{"Content-Type":"text/plain"}})}})());
    return}
  if(u.origin===self.location.origin&&/\/version\.json$/.test(u.pathname)){e.respondWith(fetch(r).catch(()=>new Response("{}",{headers:{"Content-Type":"application/json"}})));return}
  if(u.origin===self.location.origin&&r.mode==="navigate"&&/^((ea|65|edpna|kids|cble|sie|mlo|txadj|ap1|ap2|netplus|secplus|techplus|cdl|citizenship|driving|motorcycle|admin|sim|qb)(\/(index\.html)?)?|cdl-pretrip\.html)$/.test(u.href.slice(BASE.length).split(/[?#]/)[0]))return; // short links /ea/ /65/ /edpna/ /kids/: tiny pages that open the right app
  if(u.origin===self.location.origin&&u.href.startsWith(BASE)){
    const key=r.mode==="navigate"?navKey(u.href):(u.href===BASE?INDEX:u.origin+u.pathname);
    e.respondWith((async()=>{const c=await caches.open(CACHE),hit=await c.match(key);
      const net=fetch(key,{cache:"no-cache"}).then(res=>{if(res&&res.ok&&!res.redirected)return c.put(key,res.clone()).then(()=>res);return res}).catch(()=>null);
      if(hit&&!hit.redirected){e.waitUntil(net);return hit}
      const got=await net;if(got&&got.ok&&!got.redirected)return got;try{return await fetch(r)}catch(_){}return hit||new Response("Offline and not saved yet. Open this app once with internet.",{status:503,headers:{"Content-Type":"text/plain"}})})().catch(()=>fetch(r)));
    return}
  if(/(^|\.)fonts\.(googleapis|gstatic)\.com$/.test(u.hostname)){
    e.respondWith((async()=>{const c=await caches.open(FONTS),hit=await c.match(r);if(hit)return hit;
      try{const res=await fetch(r);if(res&&(res.ok||res.type==="opaque"))c.put(r,res.clone());return res}catch(x){return new Response("",{status:503})}})())}
});
// "Update now" in the app: fetch the newest app file, store it, then tell the open app to reload.
self.addEventListener("message",e=>{if(e.data!=="refresh")return;e.waitUntil((async()=>{const c=await caches.open(CACHE);const key=e.source&&e.source.url?navKey(e.source.url):INDEX;
  try{const res=await fetch(key,{cache:"reload"});if(res&&res.ok&&!res.redirected)await c.put(key,res.clone())}catch(x){}
  (await self.clients.matchAll()).forEach(x=>x.postMessage("refreshed"))})())});
