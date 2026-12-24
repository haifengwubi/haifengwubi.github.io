<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light dark">
<link rel="icon" href="{{icon}}" type="image/svg+xml">
<title>{{name}}</title>
<meta name="description" content="{{description}}">
<style>
:root{--paper:#fcfdfe;--sky:#eff3f8;--ink:#172747;--soft:#4b5a70;--line:#cad3df;--red:#b13524;--blue:#20569c;--hf-zenith:#edf4fa;--hf-sky:linear-gradient(to bottom,var(--hf-zenith) 14%,#f9ecde 39%,#f6d4b8 58%,#ffcfb0 77%);--cloud-a:#e8918a;--cloud-m:#f09a6c;--cloud-b:#f3b65a;--o0:.25;--o1:.36;--o2:.4;--gs:.24;--hf-high:#fffffc;--hf-core:#fffef6;--hf-low:#fff6d5;--hf-foot:#ffe4a7;--hf-glow:#ffe8b0;--hf-mist:#ffe0a0;--hf-space:#ffe0a3;--hf-haze:.56;--hf-a0:.91;--hf-a1:.73;--hf-a2:.46;--hf-a3:.21;--hill0:#dfe8d9;--hill1:#acccb4;--hill2:#80b693;--hill3:#2b8064;--ridge:#104f40;--r0:.16;--r1:.28;--r2:.66;--r3:.6;--sea-top:#2b5eaa;--sea-low:#183e81;--foam:#c5e3ff;--wa:.83;--wb:.24;--serif:"Songti SC",STSong,"Noto Serif CJK SC","Source Han Serif SC",SimSun,serif;--mono:ui-monospace,Consolas,"Liberation Mono",monospace}
@media(prefers-color-scheme:dark){
:root{--paper:#101625;--sky:#1b263d;--ink:#eff3fc;--soft:#bcc9df;--line:#364661;--red:#ff9982;--blue:#9ac9ff;--hf-zenith:#101631;--hf-sky:linear-gradient(to bottom,var(--hf-zenith) 26%,#292b51 58%,#69445d 77%);--cloud-a:#e98a8e;--cloud-m:#f29a6a;--cloud-b:#f5be6a;--o0:.2;--o1:.28;--o2:.33;--gs:.16;--hf-high:#fffdeb;--hf-core:#fff7d9;--hf-low:#ffe8ac;--hf-foot:#ffd183;--hf-glow:#ffde9d;--hf-mist:#ffb869;--hf-space:#ff904f;--hf-haze:.43;--hf-a0:.8;--hf-a1:.55;--hf-a2:.29;--hf-a3:.12;--hill0:#364b5a;--hill1:#305756;--hill2:#235b4f;--hill3:#123d36;--ridge:#84cda2;--r0:.14;--r1:.21;--r2:.43;--r3:.37;--sea-top:#1c4382;--sea-low:#0e234e;--foam:#85bbf7;--wa:.71;--wb:.19}
}
@media(max-width:760px){:root{--gs:.2}}
@media(max-width:760px) and (prefers-color-scheme:dark){:root{--gs:.14}}
*{box-sizing:border-box}
html{scroll-behavior:smooth}
body{margin:0;background:var(--paper);color:var(--ink);font:1rem/1.8 "PingFang SC","Hiragino Sans GB","Microsoft YaHei","Noto Sans CJK SC",sans-serif}
a,button,summary{color:inherit;cursor:pointer;text-decoration:none}
button,input{font:inherit;color:inherit}
button{background:none;padding:0;border:0}
a:hover,button:hover,summary:hover{color:var(--red)}
:focus-visible{outline:3px solid var(--red);outline-offset:4px}
h1,h2,h3,p,figure,dl,dd{margin:0}
h1,h2{font-family:var(--serif)}
code{font-family:var(--mono)}
.wrap{width:min(86%,1240px);margin:auto}
header,nav,.brand,.action,.switch,.files,footer{display:flex;align-items:center}
header,footer{justify-content:space-between}
header{min-height:84px;flex-wrap:wrap;column-gap:1rem}
nav{gap:.3rem clamp(1.3rem,3vw,3.5rem);font-size:.95rem;margin-left:auto;flex-wrap:wrap;justify-content:flex-end}
.brand{font-size:1.25rem;letter-spacing:.1em;gap:.7rem;font-weight:700}
#mark{width:40px;height:40px}
.cover{background:var(--hf-zenith)}
.hero{background-image:var(--hf-sky);background-repeat:no-repeat;background-position:center bottom}
@media(min-width:761px) and (prefers-color-scheme:light){.hero{background-image:radial-gradient(ellipse 43% 56% at 0% 62%,#fffbf3b3,#fff9ef80 44%,#fff6e300),var(--hf-sky)}}
@media(max-width:760px){.hero{background-size:100% 63vw}}
.hero{min-height:clamp(554px,44vw,750px);isolation:isolate;position:relative;overflow:hidden}
.land,#sun{position:absolute;z-index:-1}
.land{inset:0;width:100%;height:100%;display:block}
#sun{width:23.85%;top:57.5%;left:55%;transform:translate(-50%,-50%);overflow:visible}
.intro{padding:clamp(3.5rem,5.4vw,6rem) 0 clamp(8rem,13vw,13rem)}
h1{font-size:clamp(3rem,5.6vw,6.2rem);line-height:1.24;margin:0 0 .35em -.04em;letter-spacing:.06em}
.lead{font:1.45rem/1.7 var(--serif);letter-spacing:.06em}
.lead span{display:inline-block}
.action{gap:1.45rem;margin-top:1.85rem}
.cta,.files a,.copy{display:inline-block;border:1px solid var(--ink);border-radius:4px;line-height:1.5;padding:.7rem 1.2rem;font-weight:600}
.cta,.files a:only-child{background:var(--ink);color:var(--paper)}
.alt a:only-child{background:none;color:var(--ink)}
.cta{padding:.95rem 2rem;letter-spacing:.09em}
.cta:hover,.files a:hover,.copy:hover{background:var(--blue);border-color:var(--blue);color:var(--paper)}
small,.status{font-size:.875rem;color:var(--soft)}
.switch{gap:1.35rem;white-space:nowrap}
.switch button{padding:.5rem 0;color:var(--soft);border-bottom:2px solid transparent}
.switch [aria-pressed=true]{border-color:var(--red);font-weight:700;color:var(--ink)}
.switch button:hover{color:var(--red)}
@media(max-width:980px){
.wrap{width:90%}
.hero{min-height:510px}
h1{font-size:6.4vw}
.lead{font-size:1.25rem}
.action{gap:.8rem}
}
@media(max-width:760px){
header{min-height:68px}
nav{gap:.3rem 1.15rem;font-size:.9rem}
nav a:nth-child(n+3){display:none}
.brand{font-size:1.05rem;gap:.45rem}
#mark{width:34px;height:34px}
.hero{min-height:0;padding-bottom:62vw}
.land{inset:auto 0 0 auto;width:166%;height:63vw}
#sun{top:auto;bottom:27.4vw;left:25.5%;width:38.4vw;transform:translate(-50%,50%)}
.intro{padding:2.8rem 0 0}
h1{font-size:min(12.6vw,4.4rem)}
.lead{font-size:1.1rem}
.action{margin-top:1.55rem;flex-wrap:wrap}
.cta{padding:.8rem 1.15rem;font-size:.95rem}
.status{font-size:.8rem}
}
section{display:grid;grid-template-columns:30% minmax(0,1fr);gap:5%;padding:clamp(3rem,6vw,6rem) 0;border-bottom:1px solid var(--line);overflow-wrap:anywhere}
section>div:first-child p{margin:.7rem 0;color:var(--soft)}
h2{font-size:clamp(1.8rem,3vw,2.7rem);line-height:1.3;letter-spacing:.04em}
h3{font-size:1.1rem;margin:1.6rem 0 .5rem}
p+p{margin-top:1rem}
section p,li{line-height:1.95}
#platform{border-bottom:1px solid var(--line);gap:clamp(1.1rem,3vw,3rem);font:1.2rem/1.6 var(--mono)}
#platform button{margin-bottom:-1px}
.files,.cmd,.links{display:flex;gap:.8rem;flex-wrap:wrap;margin:1.2rem 0}
.files a:not([href]),[data-file]:not([href]){cursor:not-allowed;background:none;border-color:var(--line);color:var(--soft);opacity:.9}
#unicode a,.links a,#download>div:first-child a[href]{color:var(--blue);text-decoration:underline;text-underline-offset:.3em}
.links{gap:2rem}
#fonts{scroll-margin-top:1.5rem}
#font-guide>p:first-child{margin-top:1.6rem}
#unicode a:hover{color:var(--red)}
.cmd{align-items:center;justify-content:space-between;padding:1rem;background:var(--sky)}
.cmd code{-webkit-user-select:all;user-select:all;font-size:.94rem;flex:1 1 15rem;min-width:0}
.copy{padding:.45rem .9rem;font-size:.875rem}
kbd{background:var(--sky);border:1px solid var(--line);border-radius:4px;padding:.15rem .4rem}
details{margin-top:1.6rem;border-top:1px solid var(--line)}
details+details{margin:0}
details[open]{padding-bottom:1.4rem}
summary{display:flex;align-items:center;justify-content:space-between;font-weight:600;list-style:none;padding:1rem 0}
summary::-webkit-details-marker{display:none}
summary:after{content:"＋";font:1.3rem var(--mono);color:var(--red)}
[open]>summary:after{content:"−"}
ol{padding-left:1.5rem;margin:0 0 1rem}
.total strong{font:clamp(3rem,6vw,5rem)/1 var(--serif);letter-spacing:-.04em;color:var(--blue)}
#query{display:block;padding:.7rem 1rem;margin:.6rem 0;width:100%;background:var(--paper);border:1px solid var(--line);border-radius:4px}
#count{margin-top:.8rem;color:var(--red)}
#ranges{max-height:55vh;overflow:auto;scrollbar-gutter:stable}
#ranges h3{margin:0;background:var(--sky);position:sticky;top:0;padding:.4rem .6rem;font-size:1rem}
#ranges p,.dict div{display:flex;align-items:center;gap:1rem;margin:0;padding:.8rem 0;border-bottom:1px solid var(--line)}
#ranges span,.dict dt{flex:1}
#ranges small{display:block}
#ranges b{min-width:4em;text-align:right;font-variant-numeric:tabular-nums}
.symbols{display:flex;justify-content:space-between;text-align:center;max-width:35rem;color:var(--soft)}
.symbols b{display:block;color:var(--blue);font:2.3rem/1.8 var(--serif)}
.dict{margin-bottom:1.4rem;font-variant-numeric:tabular-nums}
.dict div:first-child{padding-top:0}
.dict dt{font-weight:600}
em{color:var(--red);font:normal .875rem sans-serif}
footer{padding:2rem 0}
@media(max-width:760px){
section{display:block;padding:2.5rem 0}
section>div:first-child{margin-bottom:1.5rem}
#platform{font-size:1rem;justify-content:space-between;gap:.4rem}
#ranges p{display:grid;grid-template-columns:1fr auto;gap:.25rem}
#ranges span{grid-column:1/3}
.symbols{font-size:.9rem}
}
@media(prefers-reduced-motion:reduce){html{scroll-behavior:auto}}
/* 内容部件：规则表、例字、对照表、引用框和正文里的链接，两页都带着 */
.x{color:var(--red)}
.sr{position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%);white-space:nowrap}
table{border-collapse:collapse;font-variant-numeric:tabular-nums}
th{font-weight:400;text-align:left}
.rule{width:100%;max-width:40rem;margin:.4rem 0 1.4rem;table-layout:fixed}
.rule thead th{padding:0 0 .7rem;text-align:center;font-weight:600}
.rule thead th b{display:block;font:400 1.9rem/1.3 var(--serif)}
.rule thead th small{display:block;font-weight:400;line-height:1.4}
.rule tbody th{width:7.5rem;padding-right:1rem;color:var(--soft);font-size:.9rem;line-height:1.5}
.rule thead td{width:7.5rem}
.rule .nobr{white-space:nowrap}
.rule td{padding:.3rem}
.rule td span{display:flex;flex-direction:column;align-items:center;justify-content:center;aspect-ratio:1.15;border:1px solid var(--line);border-bottom-width:3px;border-radius:6px;background:var(--sky)}
.rule td b{font:400 2.4rem/1.05 var(--serif)}
.rule td kbd{font:600 .8rem/1 var(--mono);color:var(--soft)}
.rule tr+tr td b{color:var(--red)}
.examples{margin:1rem 0 .4rem;max-width:40rem}
.examples div{display:grid;grid-template-columns:3.4rem 5.4rem 1fr;align-items:baseline;gap:1rem;padding:.7rem 0;border-bottom:1px solid var(--line)}
.examples div:first-child{border-top:1px solid var(--line)}
.examples dt{font:2rem/1.2 var(--serif)}
.examples dd code{font:600 1.15rem/1 var(--serif);letter-spacing:.06em}
.examples dd+dd{color:var(--soft)}
.pairs{margin:1.1rem 0 .4rem}
.pairs th,.pairs td{padding:.4rem 1rem .4rem 0}
.pairs thead th{font-size:.875rem;color:var(--soft);padding-bottom:.6rem}
.pairs thead{border-bottom:1px solid var(--ink)}
.pairs tbody{border-bottom:1px solid var(--line)}
.pairs tbody tr:first-child>*{padding-top:.8rem}
.pairs tbody tr:last-child>*{padding-bottom:.8rem}
.pairs tbody th{font:1.7rem/1.2 var(--serif);width:3.4rem}
.pairs td{font:600 1.15rem/1 var(--serif);letter-spacing:.06em;padding-right:3.5rem}
td code,dd code{font:inherit;letter-spacing:inherit;white-space:nowrap}
table+p{margin-top:1.2rem}
.pairs td[rowspan]{color:var(--soft);font-weight:400}
.hits{margin:1.1rem 0 .6rem}
.hits th,.hits td{padding:.45rem 2.2rem .45rem 0;border-bottom:1px solid var(--line)}
.hits thead th{font-size:.875rem;color:var(--soft)}
.hits td{font:600 1.45rem/1.2 var(--serif)}
.six tbody tr>*{padding:.5rem 3.5rem .5rem 0;border-bottom:1px solid var(--line)}
.six tbody tr>th{padding-right:1rem}
ul{padding-left:1.3rem;margin:.6rem 0 1rem}
.cite{margin:1rem 0;padding:1rem 1.2rem;background:var(--sky);border-left:3px solid var(--blue)}
article>p:first-child{margin-top:1.6rem}
.inline{color:var(--blue);text-decoration:underline;text-underline-offset:.3em}
.inline:hover{color:var(--red)}
@media(max-width:760px){
.rule tbody th{width:4.2rem;padding-right:.5rem;font-size:.8rem}
.rule thead td{width:4.4rem}
.rule .wide{display:none}
.pairs td,.six tbody tr>*{padding-right:1.6rem}
.rule td{padding:.18rem}
.rule td b{font-size:1.6rem}
.rule thead th b{font-size:1.4rem}
.rule thead th small{font-size:.7rem}
.examples div{grid-template-columns:2.6rem 4.4rem 1fr;gap:.7rem}
.examples dt{font-size:1.6rem}
.hits th,.hits td{padding-right:1.2rem}
}
</style>
</head>
<body>
<div class="cover" id="top">
<header class="wrap">
<a href="#top" class="brand"><svg id="mark" aria-hidden="true" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="48" height="48">{{mark}}</svg>{{name}}</a>
<nav aria-label="主导航">{{nav}}</nav>
</header>
<div class="hero">
<svg id="sky" class="land" aria-hidden="true" viewBox="0 0 1440 600" preserveAspectRatio="none"><defs><linearGradient id="seag" gradientUnits="userSpaceOnUse" x1="0" y1="460" x2="0" y2="600"><stop offset="0" style="stop-color:var(--sea-top)"/><stop offset="1" style="stop-color:var(--sea-low)"/></linearGradient></defs></svg>
<svg id="clouds" class="land" aria-hidden="true" viewBox="0 0 1440 600" preserveAspectRatio="none"><defs><linearGradient id="cg0"><stop offset="0" style="stop-color:var(--cloud-a);stop-opacity:0"/><stop offset=".25" style="stop-color:var(--cloud-a)"/><stop offset=".75" style="stop-color:var(--cloud-a)"/><stop offset="1" style="stop-color:var(--cloud-a);stop-opacity:0"/></linearGradient><linearGradient id="cg1"><stop offset="0" style="stop-color:var(--cloud-m);stop-opacity:0"/><stop offset=".25" style="stop-color:var(--cloud-m)"/><stop offset=".75" style="stop-color:var(--cloud-m)"/><stop offset="1" style="stop-color:var(--cloud-m);stop-opacity:0"/></linearGradient><linearGradient id="cg2"><stop offset="0" style="stop-color:var(--cloud-b);stop-opacity:0"/><stop offset=".25" style="stop-color:var(--cloud-b)"/><stop offset=".75" style="stop-color:var(--cloud-b)"/><stop offset="1" style="stop-color:var(--cloud-b);stop-opacity:0"/></linearGradient><radialGradient id="cs0"><stop offset="0" style="stop-color:var(--cloud-a);stop-opacity:var(--gs)"/><stop offset="1" style="stop-color:var(--cloud-a);stop-opacity:0"/></radialGradient><radialGradient id="cs1"><stop offset="0" style="stop-color:var(--cloud-m);stop-opacity:var(--gs)"/><stop offset="1" style="stop-color:var(--cloud-m);stop-opacity:0"/></radialGradient><radialGradient id="cs2"><stop offset="0" style="stop-color:var(--cloud-b);stop-opacity:var(--gs)"/><stop offset="1" style="stop-color:var(--cloud-b);stop-opacity:0"/></radialGradient></defs><g id="glow-lines"></g></svg>
<svg id="sun" aria-hidden="true" viewBox="-132.5 -95 265 190" style="overflow:visible;pointer-events:none"><defs><radialGradient id="hf-air"><stop offset="0" style="stop-color:var(--hf-space)"/><stop offset=".24" style="stop-color:var(--hf-space);stop-opacity:.87"/><stop offset=".57" style="stop-color:var(--hf-space);stop-opacity:.38"/><stop offset="1" style="stop-color:var(--hf-space);stop-opacity:0"/></radialGradient><radialGradient id="hf-near"><stop offset=".33333" style="stop-color:var(--hf-glow);stop-opacity:var(--hf-a0)"/><stop offset=".36333" style="stop-color:var(--hf-glow);stop-opacity:var(--hf-a1)"/><stop offset=".43333" style="stop-color:var(--hf-mist);stop-opacity:var(--hf-a2)"/><stop offset=".56667" style="stop-color:var(--hf-mist);stop-opacity:var(--hf-a3)"/><stop offset="1" style="stop-color:var(--hf-mist);stop-opacity:0"/></radialGradient><linearGradient id="hf-disc" x1="0" x2="0" y1="0" y2="1"><stop offset="0" style="stop-color:var(--hf-high)"/><stop offset=".49" style="stop-color:var(--hf-core)"/><stop offset=".75" style="stop-color:var(--hf-low)"/><stop offset="1" style="stop-color:var(--hf-foot)"/></linearGradient><radialGradient id="hf-limb"><stop offset=".12" stop-color="#ffce76" stop-opacity="0"/><stop offset=".75" stop-color="#ffce76" stop-opacity=".012"/><stop offset="1" stop-color="#ffce76" stop-opacity=".06"/></radialGradient></defs><ellipse cy="14" rx="285" ry="170" fill="url(#hf-air)" style="opacity:var(--hf-haze)"/><circle r="150" fill="url(#hf-near)"/><circle r="50" fill="url(#hf-disc)"/><circle r="50" fill="url(#hf-limb)"/></svg>
<svg id="scape" class="land" aria-hidden="true" viewBox="0 0 1440 600" preserveAspectRatio="none"></svg>
<div class="wrap intro">
<h1>数码时代<br>延续华夏文脉</h1>
<p class="lead">{{lead}}</p>
<div class="action"><a class="cta" href="#download">下载与安装</a><span class="status" role="status">{{status}}</span></div>
</div>
</div>
</div>
<main class="wrap">
<section id="download">
<div><h2>下载与安装</h2><p>{{install_note}}</p><p class="status">{{status}}</p>
<a data-file="SHA256SUMS.txt" href="{{downloads}}SHA256SUMS.txt">SHA256SUMS.txt 校验值</a>
<p id="gh-dl">下载不顺时，可到 <a href="{{repo}}/releases/latest">GitHub 发布页</a> 下载同样的文件。</p></div>
<div>
<div id="platform" class="switch" role="group" aria-label="选择平台、码表或字体">
<button>Windows</button><button>macOS</button><button>Linux</button><button>码表</button><button id="fonts" aria-controls="font-guide">字体</button>
</div>
{{platforms}}
<article id="font-guide" hidden>
<p>系统自带字体往往不能完整显示扩展区汉字。正文用宋体时，建议搭配文津宋体，使生僻字与常用字的风格自然衔接。</p>
<h3>文津宋体（WenJin Mincho） <em>推荐</em></h3>
<p>大字符集宋体，以中国大陆规范字形为主，覆盖 Unicode 全部汉字，最新版已适配 Unicode 18.0。采用 SIL Open Font License 1.1，可免费商用。</p>
<p>Windows 下载 WenJinMincho-TTF.7z，macOS、Linux 下载 WenJinMincho-OTF.7z。解压后安装其中全部三个字体文件。</p>
<div class="files"><a href="https://github.com/takushun-wu/WenJinMincho/releases/latest">下载文津宋体</a></div>
<h3>字雲（Jigmo）</h3>
<p>明体风格，覆盖 Unicode 17.0 扩展 A 至 J 区的全部汉字，以 CC0 释入公有领域。</p>
<p>解压后安装 Jigmo、Jigmo2、Jigmo3 三个字体文件。</p>
<div class="files alt"><a href="https://kamichikoichi.github.io/jigmo/">下载字雲</a></div>
<h3>遍黑体（Plangothic）</h3>
<p>黑体风格，以思源黑体为基础，按中国大陆字形补齐扩展 B 至 J 区的全部汉字，最新版对标 Unicode 18.0。采用 SIL Open Font License 1.1，可免费商用。</p>
<p>下载 Static 版，解压后安装 P1、P2 两个独立的 TTF 文件。Windows 还可按项目说明把遍黑体设为全局后备字体。</p>
<div class="files alt"><a href="https://github.com/Fitzgerald-Porthmouth-Koenigsegg/Plangothic_Project/releases/latest">下载遍黑体</a></div>
<h3>安装字体</h3>
<p>macOS 用“字体册”安装。Windows 选中字体文件，右键选择“为所有用户安装”。Linux 将字体文件放入 <code>~/.local/share/fonts</code>。</p>
</article>
</div>
</section>
<section id="unicode">
<div><h2>收字范围</h2><p>Unicode 18.0</p></div>
<div>
<p class="total"><strong>{{total}}</strong> 个字符</p>
{{chars}}
<details><summary>查看 {{range_count}} 个收字区段</summary>
<label for="query">按区段名称、字符或码位查找</label>
<input id="query" type="search" placeholder="例如 康熙部首、海、U+4E00">
<small>按码位范围定位区段，不能据此判断单个字符是否收录。</small>
<p id="count" role="status"></p>
<div id="ranges" tabindex="0" role="region" aria-label="收字区段明细"></div>
</details>
{{chars_more}}
</div>
</section>
{{section3}}
<section id="about">
<div><h2>关于</h2><p>{{about_note}}</p></div>
<div>
{{about}}
</div>
</section>
</main>
<footer class="wrap"><a class="brand" href="#top" aria-label="{{name}}"><svg viewBox="0 0 48 48" width="32" height="32" aria-hidden="true"><use href="#seal"/></svg></a><a href="#top">回到页首</a></footer>
<script>
// 这一页的数据
const SITE='{{downloads}}',REL={{rel}}
const rows=`{{ranges}}`.split('\n').map(line=>line.split('|'))

// 以下两页相同
const $=s=>document.querySelector(s),all=s=>document.querySelectorAll(s)
function platform(i){
 all('#platform button').forEach((b,j)=>b.setAttribute('aria-pressed',i===j))
 all('article').forEach((a,j)=>a.hidden=i!==j)
}
all('#platform button').forEach((b,i)=>b.onclick=()=>{
 platform(i)
 if(i===4)history.replaceState(null,'','#fonts')
 else if(location.hash==='#fonts')history.replaceState(null,'',location.pathname+location.search)
})
const os=navigator.userAgentData?.platform||navigator.platform||''
platform(location.hash==='#fonts'?4:/Mac/i.test(os)?1:/Linux/i.test(os)&&!/Android/i.test(navigator.userAgent)?2:0)
all('a[href="#fonts"]').forEach(a=>a.onclick=()=>platform(4))
addEventListener('hashchange',()=>{if(location.hash==='#fonts')platform(4)})

// 版本号与日期在发布时写进页面；之后以下载点的 latest.json 为准。不在访问时去查 GitHub 的接口，大陆常连不上。日期还没有填时只写版本号
const show=v=>all('.status').forEach(e=>e.textContent=v.version+(v.date?' · '+v.date:''))
show(REL)
all('[data-file]').forEach(a=>a.href=SITE+a.dataset.file)
fetch(SITE+'latest.json',{cache:'no-store'})
 .then(r=>r.ok?r.json():null).then(v=>{if(v&&v.version&&v.date)show(v)}).catch(()=>{})
all('.copy').forEach(b=>b.onclick=async()=>{
 const code=b.previousElementSibling
 try{
  await navigator.clipboard.writeText(code.textContent)
  b.textContent='已复制'
 }catch{
  const range=document.createRange(),s=getSelection()
  range.selectNodeContents(code)
  s.removeAllRanges()
  s.addRange(range)
  b.textContent='已选中，请手动复制'
 }
 setTimeout(()=>b.textContent='复制',3000)
})

function findRange(){
 const q=$('#query').value.trim().toLowerCase().replace(/[\ufe0e\ufe0f]/g,'')
 const cp=/^(u\+|0x)?[0-9a-f]{4,6}$/.test(q)?parseInt(q.replace(/^u\+/,''),16):
  [...q].length===1&&q.codePointAt(0)>127?q.codePointAt(0):null
 const groups=['','']
 let n=0
 rows.forEach(([cn,en,range,count],i)=>{
  const [a,b]=range.split('–').map(x=>parseInt(x,16))
  if(cp===null?!(cn+' '+en+' '+range).toLowerCase().includes(q):cp<a||cp>b)return
  n++
  groups[+(i>=16)]+=`<p><span>${cn}<small lang="en">${en}</small></span><code>U+${range}</code><b>${count}</b></p>`
 })
 $('#count').textContent=n?'匹配 '+n+' 个区段':'未找到匹配的区段'
 $('#ranges').innerHTML=groups.map((g,i)=>g?`<h3>${i?'符号':'汉字、部首和笔画'} · 码位与收录数</h3>${g}`:'').join('')
 $('#ranges').scrollTop=0
}
$('#query').oninput=findRange
findRange()

function landscape(){
 const {sin,cos,exp,max,min,abs}=Math
 const hill=(x,c,w)=>exp(-(((x-c)/w)**2))
 const ridge=(x,c,w)=>max(0,1-abs(x-c)/w)
 const rock=x=>sin(x/29)*11+cos(x/15)*6+sin(x/7)*4+sin(x/3.2)*2+sin(x*1.7)
 const small=innerWidth<=760
 const lines=small?26:38,waves=small?26:34
 const path=(f,start,step)=>{let d='M';for(let x=start;x<=1440;x+=step)d+=x+' '+Math.round(f(x)*10)/10+' ';return d}
 let draw=''
 const peaks=[
  x=>113*hill(x,821,160)+190*hill(x,1330,250)+37*hill(x,545,128),
  x=>182*hill(x,1440,250)+160*hill(x,980,166)+65*hill(x,725,126),
  x=>max(318*ridge(x,1146,307),230*ridge(x,1050,236),202*ridge(x,1270,230))+82*hill(x,1060,319),
  x=>93*hill(x,1075,167)+184*hill(x,1410,240)+61*ridge(x,1280,126)
 ]
 peaks.forEach((peak,j)=>{
  const profile=(x,t)=>{
   const u=x+(60*sin(x/112+j)+65)*t
   const a=peak(u)
   return 495+10*t-(a+min(a/60,1)*rock(u+j*53)*(1.2+sin(u/61)*.6))*(1-t)
  }
  const start=j?390:300,step=small?7.5:6
  draw+=`<path d="${path(x=>profile(x,0),start,step)}V610H${start}Z" fill="var(--hill${j})" stroke="var(--hill${j})"/>`
  for(let k=0;k<lines;k++){
   const t=k/lines
   draw+=`<path d="${path(x=>profile(x,t),start,step)}" fill="none" stroke="var(--ridge)" stroke-width="${small?2.1:1.7}" style="opacity:calc(var(--r${j}) * ${(1-.84*t).toFixed(3)})"/>`
  }
 })
 for(let i=0;i<=waves;i++){
  const t=i/waves,k=48*t
  const d=path(x=>478+t*177+sin(x/74+k*.16)*8-(24+26*t)*hill(x,50+242*t,245)-20*hill(x,865-565*t,176)+cos(x/23-k*.15)*1.2,0,12)
  draw+=i?`<path d="${d}" fill="none" stroke="var(--foam)" stroke-width="${small?2:1.5}" style="opacity:calc(var(--wa) + (var(--wb) - var(--wa)) * ${t.toFixed(3)})"/>`
   :`<path d="${d}V610H0Z" fill="url(#seag)" stroke="var(--foam)" stroke-width="${small?2:1.5}"/>`
 }
 $('#scape').innerHTML=draw
}
function dawn(){
 const {sin}=Math
 const small=innerWidth<=760
 const box=$('#clouds').getBoundingClientRect()
 // 画幅百分比换算成画布横坐标；手机上画布右对齐、两侧裁切，按可见部分换算
 const ux=p=>box.width?((p/100*innerWidth)-box.left)/box.width*1440:p/100*1440
 // [起点%, 终点%, 纵向%, 线数, 颜色, 透明度]
 const bands=small?[[8,56,27,3,0,'--o0'],[2,47,37,5,1,'--o1']]
  :[[56,74,25,3,0,'--o0'],[46,71,32.5,5,1,'--o1'],[47,62,43,3,2,'--o2']]
 const len3=[.84,1,.9],len5=[.7,.93,1,.86,.64],shift=[-.06,.03,-.02,.05,-.04]
 const gap=small?4.9:5.2
 let draw=''
 bands.forEach(([a,b,y,n,c,o],k)=>{
  const x0=ux(a),x1=ux(b),mid=(x0+x1)/2,half=(x1-x0)/2,cy=y/100*600
  draw+=`<ellipse cx="${Math.round(mid)}" cy="${cy}" rx="${Math.round(half*1.035)}" ry="${Math.round(n*gap*1.35)}" fill="url(#cs${c})"/>`
  for(let i=0;i<n;i++){
   const w=(n===3?len3:len5)[i],cx=mid+shift[i]*half,yy=cy+(i-(n-1)/2)*gap
   let d='M'
   for(let x=cx-half*w;x<=cx+half*w;x+=small?10:8)d+=Math.round(x)+' '+Math.round((yy+sin(x/140+k*2.1+i*.6)*2.4)*10)/10+' '
   draw+=`<path d="${d}" fill="none" stroke="url(#cg${c})" stroke-width="${small?.75:1.2}" vector-effect="non-scaling-stroke" stroke-linecap="round" style="opacity:var(${o})"/>`
  }
 })
 $('#glow-lines').innerHTML=draw
}
dawn()
landscape()
</script>
</body>
</html>
