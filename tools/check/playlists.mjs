// يجيب قائمة محاضرات كل كورس من مشغل يوتيوب الرسمي، ويتأكد إن كل فيديو يسمح بالتشغيل داخل التطبيقات (oEmbed).
import { chromium } from 'playwright'
import http from 'http'
import fs from 'fs'
const urls = [...new Set(JSON.parse(fs.readFileSync('Rihlati/courses.json')).flatMap(c => c.videos.map(v => v.url)))]
const html = `<!doctype html><meta name="referrer" content="strict-origin-when-cross-origin"><div id=p></div><script>
window.go=(list)=>new Promise(res=>{document.body.innerHTML='<div id=p></div>';let done=false;const end=r=>{if(!done){done=true;res(r)}};
 const p=new YT.Player('p',{width:640,height:360,playerVars:{listType:'playlist',list,origin:location.origin},events:{
  onReady(){p.cuePlaylist({listType:'playlist',list});let n=0;const t=setInterval(()=>{const l=p.getPlaylist&&p.getPlaylist();if(l&&l.length){clearInterval(t);end({ids:l})}else if(++n>60){clearInterval(t);end({ids:[],err:'timeout'})}},250)},
  onError(e){setTimeout(()=>end({ids:(p.getPlaylist&&p.getPlaylist())||[],err:e.data}),1500)}}});setTimeout(()=>end({ids:[],err:'no player'}),25000)});
</script><script src="https://www.youtube.com/iframe_api"></script>`
const srv = http.createServer((q, r) => { r.setHeader('content-type', 'text/html'); r.end(html) }).listen(8123)
const b = await chromium.launch(); const page = await b.newPage()
await page.goto('http://localhost:8123/'); await page.waitForFunction(() => window.YT && YT.Player)
const out = {}, meta = {}
for (const u of urls) {
  const s = new URL(u).searchParams, list = s.get('list'), key = list || s.get('v')
  const r = list ? await page.evaluate(l => window.go(l), list) : { ids: [s.get('v')] }
  out[key] = r; console.log(key, r.ids.length, r.err ?? '')
}
const all = [...new Set(Object.values(out).flatMap(r => r.ids))]; let i = 0
await Promise.all([0, 1, 2, 3].map(async () => { while (i < all.length) { const id = all[i++]
  for (let k = 0; k < 3; k++) { const r = await fetch(`https://www.youtube.com/oembed?format=json&url=${encodeURIComponent('https://www.youtube.com/watch?v=' + id)}`).catch(() => null)
    if (r && r.ok) { const j = await r.json(); meta[id] = { title: j.title, by: j.author_name, ok: true }; break }
    meta[id] = { ok: false, code: r ? r.status : 0 }; if (r && [401, 403, 404, 400].includes(r.status)) break; await new Promise(z => setTimeout(z, 3000)) } } }))
fs.writeFileSync('playlists.json', JSON.stringify({ out, meta })); console.log('videos', all.length, 'bad', all.filter(x => !meta[x].ok).map(x => x + ':' + meta[x].code).join(' '))
await b.close(); srv.close()
