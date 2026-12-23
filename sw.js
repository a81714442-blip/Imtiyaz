// يخلّي التطبيق يفتح حتى بدون إنترنت
const C='imtiyaz-v29';
self.addEventListener('install',e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(['./','./index.html','./manifest.json','./icon-192.png','./icon-512.png'])));self.skipWaiting()});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x)))));self.clients.claim()});
self.addEventListener('fetch',e=>{if(e.request.method!=='GET')return;const u=new URL(e.request.url);if(u.origin!==location.origin&&!/fonts\.(googleapis|gstatic)\.com|cdnjs/.test(u.host))return;if(e.request.mode==='navigate'){const net=fetch(e.request).then(res=>{if(res.ok){const cp=res.clone();caches.open(C).then(c=>c.put('./index.html',cp))}return res});
  e.respondWith(new Promise(done=>{let ok=false;const fin=x=>{if(!ok&&x){ok=true;done(x)}};const t=setTimeout(()=>caches.match('./index.html').then(fin),1500);
    net.then(x=>{clearTimeout(t);fin(x)}).catch(()=>caches.match('./index.html').then(c=>fin(c||Response.error())))}));return}e.respondWith(caches.match(e.request).then(r=>r||fetch(e.request).then(res=>{const cp=res.clone();caches.open(C).then(c=>c.put(e.request,cp)).catch(()=>{});return res}).catch(()=>r)))});
