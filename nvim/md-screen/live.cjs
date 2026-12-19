const fs = require('fs'), puppeteer = require('puppeteer-core'), chromium = require('@sparticuz/chromium'), hl = require('highlight.js')
const path = require('node:path')
const {fileURLToPath, pathToFileURL} = require('node:url')
const app = process.argv[2]
const asset = name => path.join(app, name)
const read = name => fs.readFileSync(asset(name), 'utf8')
const katex = require(asset('_static/katex@0.15.3.js'))
const math = new Function('katex', read('pages/katex.js').replace('export default', 'return'))(katex)
const mermaid = read('_static/mermaid.min.js')
const mermaidPlugin = md => {
  const original = md.renderer.rules.fence
  md.renderer.rules.fence = (tokens, index, options, env, renderer) => {
    const token = tokens[index]
    const code = token.content.trim()
    const firstLine = code.split(/\n/, 1)[0].trim()
    const isMermaid = token.info && token.info.trim() === 'mermaid' ||
      firstLine === 'gantt' || firstLine === 'sequenceDiagram' || firstLine === 'erDiagram' ||
      /^graph (?:TB|BT|RL|LR|TD);?$/.test(firstLine)
    if (isMermaid) {
      return '<div class="mermaid">' + md.utils.escapeHtml(code) + '</div>'
    }
    return original(tokens, index, options, env, renderer)
  }
}
const md = require('markdown-it')({
  html:false, highlight(code, lang) {
    return lang && hl.getLanguage(lang) ? hl.highlight(code,{language:lang}).value : ''
  }
}).use(math,{throwOnError:false,trust:false}).use(mermaidPlugin)
const imageTypes = new Map(Object.entries({
  '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg',
  '.gif': 'image/gif', '.webp': 'image/webp', '.svg': 'image/svg+xml',
  '.bmp': 'image/bmp', '.ico': 'image/x-icon', '.avif': 'image/avif',
}))

function imageSource(src, base) {
  if (/^data:image\//i.test(src)) return src
  try {
    const url = new URL(src, base)
    if (url.protocol !== 'file:' || url.host) return
    const filename = fileURLToPath(url)
    const mime = imageTypes.get(path.extname(filename).toLowerCase())
    if (!mime || !fs.statSync(filename).isFile()) return
    return `data:${mime};base64,${fs.readFileSync(filename).toString('base64')}${url.hash}`
  } catch {
    return
  }
}

const renderImage = md.renderer.rules.image
md.renderer.rules.image = (tokens, index, options, env, renderer) => {
  const token = tokens[index]
  const src = token.attrGet('src')
  const resolved = src && imageSource(src, env.imageBase)
  if (!resolved) return '〔' + md.utils.escapeHtml(token.content || '图片') + '〕'
  token.attrSet('src', resolved)
  return renderImage(tokens, index, options, env, renderer)
}
for (const type of ['heading_open','paragraph_open','table_open','tr_open','list_item_open','blockquote_open','fence','code_block','math_block','hr']) {
  const original = md.renderer.rules[type]
  md.renderer.rules[type] = (tokens,i,options,env,renderer) => {
    const token = tokens[i]
    const html = original ? original(tokens,i,options,env,renderer) : renderer.renderToken(tokens,i,options)
    if (!token.map || token.hidden) return html
    return html.replace(/^([\s]*<[a-z0-9]+)/i, '$1 data-source="'+(token.map[0]+1)+'"')
  }
}
let css = ['markdown.css','highlight.css','katex@0.15.3.css'].map(n=>read('_static/'+n)).join('\n')
css = css.replace(/url\((fonts\/[\w.-]+\.woff2)\)/g,(_,f)=>'url(data:font/woff2;base64,'+fs.readFileSync(asset('_static/'+f)).toString('base64')+')')
async function render(page,{width,theme,source,filename} ) {
  const imageBase = pathToFileURL(filename || process.cwd() + path.sep)
  const html=md.render(source,{imageBase})
  await page.setViewport({width,height:500,deviceScaleFactor:2})
  await page.setJavaScriptEnabled(true)
  await page.setContent(`<meta charset=utf-8><meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; font-src data:; img-src data:"><style>${css}
    body{margin:0;background:var(--color-bg-primary)}
    .markdown-body{padding:30px 5%;font:16px/1.8 "Noto Sans CJK SC",sans-serif;color:var(--color-text-primary);overflow-wrap:anywhere}
    .markdown-body pre,.markdown-body code{white-space:pre-wrap;word-break:break-word}
    .markdown-body img{max-width:100%;height:auto}
    .markdown-body h1{font-size:1.75em}.markdown-body h2{font-size:1.38em}
    .katex-display{padding:12px 0;background:var(--color-bg-secondary);border-radius:8px}
    [data-theme="dark"] .markdown-body table :is(th,td){color:#f3f7ff;border:1px solid #627892;padding:9px 16px}
    [data-theme="dark"] .markdown-body table th{background:#304f73;color:#fff;font-weight:700}
    [data-theme="dark"] .markdown-body table td{background:#142132}
    [data-theme="dark"] .markdown-body table tr:nth-child(even) td{background:#23354b}
    [data-theme="dark"] .markdown-body table :is(.katex,code,strong){color:inherit;background:transparent}
    .mermaid svg{max-width:100%;height:auto}
    </style><body data-theme="${theme}"><article class="markdown-body">${html}</article>`)
  if (html.includes('class="mermaid"')) {
    await page.addScriptTag({content: mermaid})
    await page.evaluate(async () => {
      window.mermaid.initialize({startOnLoad: false, securityLevel: 'strict'})
      const nodes = document.querySelectorAll('.mermaid')
      if (typeof window.mermaid.run === 'function') {
        await window.mermaid.run({nodes})
      } else {
        window.mermaid.init(undefined, nodes)
      }
    })
  }
  const info=await page.evaluate(async()=>{
    await document.fonts.ready
    for(const el of document.querySelectorAll('.katex-display,table,pre')) if(el.scrollWidth>el.clientWidth) el.style.fontSize=(parseFloat(getComputedStyle(el).fontSize)*el.clientWidth/el.scrollWidth*.98)+'px'
    return [document.documentElement.scrollHeight,document.querySelectorAll('.katex').length,document.querySelectorAll('.katex-error').length]
  })
  const anchors=await page.evaluate(()=>Array.from(document.querySelectorAll('[data-source]'),el=>[Number(el.dataset.source),Math.round(el.getBoundingClientRect().top)]))
  return {info,anchors}
}
async function capture(page,layout,tiles) {
  const {width,tileHeight,height}=layout, images=[]
  for(const index of tiles) {
    const y=(index-1)*tileHeight
    if(!Number.isInteger(index)||y<0||y>=height) throw Error('Invalid tile index')
    images.push(await page.screenshot({clip:{x:0,y,width,height:Math.min(tileHeight,height-y)},optimizeForSpeed:true,captureBeyondViewport:true,encoding:'base64'}))
  }
  return {images}
}
async function run() {
  const executablePath=await chromium.executablePath()
  const browser=await puppeteer.launch({executablePath,args:chromium.args,defaultViewport:chromium.defaultViewport,headless:chromium.headless})
  try {
    const page=await browser.newPage(), input=require('node:readline').createInterface({input:process.stdin})
    let layout
    for await(const line of input) {
      try {
        const req=JSON.parse(line)
        let result
        if(req.tiles) result=await capture(page,layout,req.tiles)
        else { result=await render(page,req); layout={width:req.width,tileHeight:req.tileHeight,height:result.info[0]} }
        process.stdout.write(JSON.stringify(result)+'\n')
      } catch(e) { process.stdout.write(JSON.stringify({error:e.message})+'\n') }
    }
  } finally { await browser.close() }
}
run().catch(e=>{console.error(e);process.exit(1)})
