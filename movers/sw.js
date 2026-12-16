/* Crew Safety Course: works with no signal after the first load. Scope: /movers/ only. */
var V="movers-1215b";
var FILES=["./","manifest.webmanifest","fonts/fraunces-600.woff2","fonts/outfit-400.woff2","fonts/outfit-600.woff2",
"art/hero.jpg","art/out.jpg","art/mirror.jpg","art/signals.jpg","art/danger.jpg","art/hazards.jpg","art/stop.jpg","art/poster.jpg","art/clip.mp4","art/icon-192.png","art/icon-512.png",
"audio/v1.mp3","audio/v2.mp3","audio/v3.mp3","audio/v4.mp3","audio/v5.mp3","audio/v6.mp3","audio/t1.mp3","audio/t2.mp3","audio/t3.mp3","audio/done.mp3"];
self.addEventListener("install",function(e){e.waitUntil(caches.open(V).then(function(c){return c.addAll(FILES)}).then(function(){return self.skipWaiting()}))});
self.addEventListener("activate",function(e){e.waitUntil(caches.keys().then(function(ks){return Promise.all(ks.filter(function(k){return k.indexOf("movers-")===0&&k!==V}).map(function(k){return caches.delete(k)}))}).then(function(){return self.clients.claim()}))});
function ranged(req,res){var m=/bytes=(\d+)-(\d*)/.exec(req.headers.get("range")||"");if(!m)return res;
  return res.arrayBuffer().then(function(buf){var s=+m[1],e=m[2]?+m[2]:buf.byteLength-1;if(e>=buf.byteLength)e=buf.byteLength-1;
    return new Response(buf.slice(s,e+1),{status:206,statusText:"Partial Content",headers:{"Content-Type":res.headers.get("Content-Type")||"application/octet-stream","Content-Range":"bytes "+s+"-"+e+"/"+buf.byteLength,"Content-Length":String(e-s+1),"Accept-Ranges":"bytes"}})})}
self.addEventListener("fetch",function(e){var r=e.request;if(r.method!=="GET")return;var u=new URL(r.url);if(u.origin!==location.origin)return;
  var key=r.mode==="navigate"?"./":u.pathname;
  e.respondWith(caches.open(V).then(function(c){return c.match(key,{ignoreSearch:true}).then(function(hit){
    if(hit)return r.headers.has("range")?ranged(r,hit):hit;
    return fetch(r)})}).catch(function(){return fetch(r)}))});
