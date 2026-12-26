// يجرب التشغيل الفعلي ويطبع رسالة يوتيوب نفسها.
import { chromium } from 'playwright'
import http from 'http'
import fs from 'fs'
fs.mkdirSync('out', { recursive: true })
const html = `<!doctype html><meta name="referrer" content="strict-origin-when-cross-origin"><body style="margin:0"><div id=p></div><script>window.log=[];
function go(id){new YT.Player('p',{width:640,height:360,playerVars:{playsinline:1,origin:location.origin},events:{onReady(e){log.push('ready');e.target.mute();e.target.loadVideoById(id)},onStateChange(e){log.push('s'+e.data)},onError(e){log.push('err'+e.data)}}})}
</script><script src="https://www.youtube.com/iframe_api"></script>`
http.createServer((q, r) => { r.setHeader('content-type', 'text/html'); r.end(html) }).listen(8123)
const b = await chromium.launch()
for (const id of ['ZA-tUyM_y7s', 'M7lc1UVf-VE', 'OvKCESUCWII', 'KkMDCCdjyW8']) {
  const p = await b.newPage({ viewport: { width: 640, height: 360 } })
  await p.goto('http://localhost:8123/'); await p.waitForFunction(() => window.YT && YT.Player); await p.evaluate(i => go(i), id); await p.waitForTimeout(12000)
  const f = p.frames().find(x => x.url().includes('/embed/'))
  const t = f ? await f.evaluate(() => [...document.querySelectorAll('.ytp-error,.ytp-error-content,[class*=error]')].map(x => x.innerText).join(' | ').slice(0, 400)) : 'no frame'
  const st = f ? await f.evaluate(() => { try { const r = document.querySelector('#movie_player').getPlayerResponse(); return JSON.stringify(r.playabilityStatus).slice(0, 500) } catch (e) { return '' + e } }) : ''
  console.log('RESULT', id, await p.evaluate(() => log.join(',')), '\nTEXT', t.replace(/\n/g, ' '), '\nSTATUS', st)
  await p.screenshot({ path: `out/${id}.png` })
}
process.exit(0)
