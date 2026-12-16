/* Crew Safety Course: works with no signal. Scope: /movers/ only.
   The app shell is stored on install; pictures, voice and the clip are stored the first time they load
   (each lesson loads all of its own files when it starts). */
var V="movers-1215j";
var SHELL=["./","course.js","manifest.webmanifest","fonts/fraunces-600.woff2","fonts/outfit-400.woff2","fonts/outfit-600.woff2","art/hero.jpg","art/icon-192.png","art/icon-512.png","art/mb-logo.png","audio/gdone.mp3"];
self.addEventListener("install",function(e){e.waitUntil(caches.open(V).then(function(c){return c.addAll(SHELL)}).then(function(){return self.skipWaiting()}))});
self.addEventListener("activate",function(e){e.waitUntil(caches.keys().then(function(ks){return Promise.all(ks.filter(function(k){return k.indexOf("movers-")===0&&k!==V}).map(function(k){return caches.delete(k)}))}).then(function(){return self.clients.claim()}))});
function ranged(req,res){var m=/bytes=(\d+)-(\d*)/.exec(req.headers.get("range")||"");if(!m)return res;
  return res.arrayBuffer().then(function(buf){var s=+m[1],e=m[2]?+m[2]:buf.byteLength-1;if(e>=buf.byteLength)e=buf.byteLength-1;
    return new Response(buf.slice(s,e+1),{status:206,statusText:"Partial Content",headers:{"Content-Type":res.headers.get("Content-Type")||"application/octet-stream","Content-Range":"bytes "+s+"-"+e+"/"+buf.byteLength,"Content-Length":String(e-s+1),"Accept-Ranges":"bytes"}})})}
self.addEventListener("fetch",function(e){var r=e.request;if(r.method!=="GET")return;var u=new URL(r.url);if(u.origin!==location.origin)return;
  var scope=new URL(self.registration.scope).pathname;if(u.pathname.indexOf(scope)!==0)return;
  if(u.pathname.indexOf(scope+"admin")===0)return; /* managers page: always live, never cached */
  if(r.mode==="navigate"||u.pathname===scope||/\/(index\.html|course\.js)$/.test(u.pathname)){
    /* page and lesson text: network first so updates show, cache when offline */
    var key=r.mode==="navigate"?"./":u.pathname;
    e.respondWith(fetch(r).then(function(res){if(res.ok){var cp=res.clone();caches.open(V).then(function(c){c.put(key,cp)})}return res}).catch(function(){return caches.open(V).then(function(c){return c.match(key,{ignoreSearch:true})})}));return}
  /* pictures, voice, fonts, clip: cache first */
  e.respondWith(caches.open(V).then(function(c){return c.match(u.pathname).then(function(hit){
    if(hit)return r.headers.has("range")?ranged(r,hit):hit;
    return fetch(u.pathname).then(function(res){if(res.ok&&res.status===200){var cp=res.clone();c.put(u.pathname,cp)}return r.headers.has("range")&&res.status===200?ranged(r,res):res})})}).catch(function(){return fetch(r)}))});
