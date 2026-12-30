// Wand Play: keep the game playable without the internet (v42).
// The page and its lists are fetched fresh when online (so updates arrive) and kept for when offline;
// voice clips, icons and the hand-tracking files never change, so they come from the device once saved.
const C='wandplay-v45b';
self.addEventListener('install',e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(['./','index.html','voice/index.json','manifest.webmanifest','icon-192.png'])).catch(()=>{}));self.skipWaiting();});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==C).map(k=>caches.delete(k)))).then(()=>self.clients.claim()));});
self.addEventListener('fetch',e=>{const r=e.request,u=new URL(r.url);if(r.method!=='GET'||u.origin!==location.origin||r.headers.has('range'))return;
  // only the game's own files: the page, its voice, its hand-tracking files and icons (anything else goes straight to the network)
  const fresh=/\/(index\.html|manifest\.webmanifest|voice\/index\.json)$/.test(u.pathname)||u.pathname.endsWith('/'),kept=/\/(voice\/.*\.mp3|ai\/.*|icon-\d+\.png)$/.test(u.pathname);
  if(!fresh&&!kept)return;
  if(fresh)e.respondWith(fetch(r).then(res=>{if(res.ok){const cp=res.clone();caches.open(C).then(c=>c.put(r,cp));}return res;}).catch(()=>caches.match(r,{ignoreSearch:true}).then(m=>m||caches.match('index.html'))));
  else e.respondWith(caches.match(r).then(m=>m||fetch(r).then(res=>{if(res.ok&&res.status===200){const cp=res.clone();caches.open(C).then(c=>c.put(r,cp));}return res;})));});
// the game asks how much is saved (for the settings: "Ready to play without the internet")
self.addEventListener('message',e=>{if(e.data!=='status')return;caches.open(C).then(c=>c.keys()).then(ks=>{const p=ks.map(k=>new URL(k.url).pathname);
  e.source.postMessage({page:p.some(x=>x.endsWith('/')||x.endsWith('index.html')),voice:p.filter(x=>/\/voice\/.*\.mp3$/.test(x)).length});});});
