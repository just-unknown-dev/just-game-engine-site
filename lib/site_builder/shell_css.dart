import 'palette.dart';

/// The static pages' CSS: the Flutter theme's colours ([ShellPalette]),
/// type and spacing (`AppType`, `PageSection`: 900px is where the layout
/// turns compact), so the page changes little when Flutter takes over.
/// [fontFaces] are the `@font-face` rules (`ShellFonts.css`).
String shellCss({required String fontFaces}) {
  final glow = ShellPalette.rgba(ShellPalette.dark['accent']!, .16);
  final glowLight = ShellPalette.rgba(ShellPalette.light['accent']!, .12);
  return '''
$fontFaces
:root{${ShellPalette.vars(ShellPalette.dark)};--glow:$glow;--logo-glow:${ShellPalette.rgba(ShellPalette.dark['accent']!, .30)};--inline-code:var(--surface-alt);color-scheme:dark}
html.light{${ShellPalette.vars(ShellPalette.light)};--glow:$glowLight;--logo-glow:${ShellPalette.rgba(ShellPalette.light['accent']!, .22)};--inline-code:rgba(17,19,28,.06);color-scheme:light}
html,body{margin:0;padding:0;background:var(--bg)}
body{color:var(--text-secondary);font:16px/1.7 'Inter',system-ui,-apple-system,'Segoe UI',Roboto,sans-serif;-webkit-font-smoothing:antialiased}
#static-shell{min-height:100vh;display:flex;flex-direction:column}
#static-shell main{flex:1}
:where(#static-shell) a{color:inherit}
.s-wrap{max-width:1080px;margin:0 auto;padding:0 20px}
@media(min-width:900px){.s-wrap{padding:0 32px}}
h1,h2,h3{font-family:'SpaceGrotesk',system-ui,sans-serif;font-weight:700;color:var(--text-primary);margin:0}
.s-header{background:var(--bg-elevated);border-bottom:1px solid var(--border)}
.s-header .s-wrap{height:68px;display:flex;align-items:center;justify-content:space-between;gap:24px}
.s-docs-page .s-header .s-wrap{max-width:1360px}
.s-brand{display:flex;align-items:center;gap:12px;text-decoration:none;font:16px 'MajorMonoDisplay',monospace;letter-spacing:.5px;color:var(--text-primary)}
.s-brand img{width:28px;height:28px;border-radius:7px}
.s-nav{display:none;gap:4px}
@media(min-width:900px){.s-nav{display:flex}}
.s-nav a{color:var(--text-secondary);text-decoration:none;padding:8px 12px;border-radius:8px;font:500 15px 'SpaceGrotesk',sans-serif}
.s-nav a[aria-current=page]{color:var(--text-primary);background:var(--surface-alt)}
.s-hero{padding:48px 0 40px;background:radial-gradient(900px 520px at 85% -10%,var(--glow),transparent 70%)}
@media(min-width:900px){.s-hero{padding:80px 0 64px}}
.s-split{display:grid;gap:40px;align-items:center}
.s-logo-card{display:none}
@media(min-width:900px){.s-hero-home{padding:24px 0;min-height:clamp(620px,calc(100vh - 68px),780px);display:flex;align-items:center;box-sizing:border-box}.s-hero-home .s-wrap{flex:1}.s-home{display:grid;grid-template-columns:3fr 2fr;gap:48px;align-items:center}.s-logo-card{display:flex;align-items:center;justify-content:center;justify-self:center;width:250px;height:250px;box-sizing:border-box;border-radius:32px;background:var(--surface);border:1px solid var(--border-strong);box-shadow:0 0 138px 5px var(--logo-glow)}.s-logo-card img{width:176px;height:176px}}
@media(min-width:900px){.s-split{grid-template-columns:5fr 6fr;gap:48px}}
.s-pill{display:inline-block;padding:6px 14px;border-radius:999px;border:1px solid var(--border);background:var(--surface);color:var(--text-primary);font-size:13px;font-weight:600;line-height:1.4;margin:0 0 22px}
.s-eyebrow{color:var(--accent-text);text-transform:uppercase;letter-spacing:1.6px;font-size:12.5px;font-weight:600;margin:0 0 14px}
.s-wordmark{color:var(--accent-text);font:18px 'MajorMonoDisplay',monospace;letter-spacing:1.5px;margin:0 0 14px}
@media(min-width:900px){.s-wordmark{font-size:22px}}
.s-display{font-size:38px;line-height:1.06;letter-spacing:-.8px;max-width:760px}
@media(min-width:900px){.s-display{font-size:60px;letter-spacing:-1.6px}}
.s-h1,.s-article h1{font-size:32px;line-height:1.1;letter-spacing:-.5px;max-width:820px}
@media(min-width:900px){.s-h1,.s-article h1{font-size:44px;letter-spacing:-1px}}
.s-h2{font-size:26px;line-height:1.18;letter-spacing:-.6px;max-width:720px}
@media(min-width:900px){.s-h2{font-size:34px}}
h3{font-size:19px;font-weight:600;line-height:1.3;letter-spacing:-.2px}
@media(min-width:900px){h3{font-size:21px}}
.s-lede{font-size:16.5px;line-height:1.6;max-width:640px;margin:18px 0 0}
@media(min-width:900px){.s-lede{font-size:18.5px}}
.s-actions{display:flex;flex-wrap:wrap;gap:12px;margin-top:30px}
.s-btn{display:inline-flex;align-items:center;min-height:48px;padding:0 22px;border-radius:10px;border:1px solid var(--border-strong);text-decoration:none;font-weight:600;font-size:15px;color:var(--text-primary);box-sizing:border-box}
.s-btn.primary{background:var(--accent);border-color:var(--accent);color:var(--on-accent)}
.s-note{font-size:13px;line-height:1.5;color:var(--text-muted);max-width:640px;margin:24px 0 0}
.s-cmd{display:block;margin:26px 0 0;padding:12px 16px;border-radius:10px;background:var(--code-bg);border:1px solid var(--code-border);color:var(--code-text);font:13.5px/1.65 'FiraCode',ui-monospace,monospace;overflow-x:auto;max-width:560px}
.s-cmd::before{content:'\$ ';color:var(--accent)}
.s-shot{margin:0}
.s-shot img{display:block;width:100%;height:auto;border-radius:14px;border:1px solid var(--border)}
.s-video{position:relative;display:block;margin-top:40px;border-radius:14px;overflow:hidden;border:1px solid var(--border);background:#000;box-shadow:0 0 80px 2px var(--glow),0 10px 24px rgba(0,0,0,.35)}
.s-video img{display:block;width:100%;height:auto}
.s-play{position:absolute;left:50%;top:50%;width:76px;height:76px;margin:-38px 0 0 -38px;border-radius:50%;background:var(--accent);box-shadow:0 8px 30px rgba(0,0,0,.4)}
.s-play::after{content:'';position:absolute;left:30px;top:24px;border-style:solid;border-width:14px 0 14px 22px;border-color:transparent transparent transparent var(--on-accent)}
.s-duration{position:absolute;right:12px;bottom:12px;padding:3px 8px;border-radius:6px;background:rgba(0,0,0,.75);color:#fff;font-size:13px;font-weight:600;line-height:1.4}
.s-chapters{display:flex;flex-wrap:wrap;gap:8px;list-style:none;margin:18px 0 0;padding:0}
.s-chapters a{display:inline-block;padding:7px 14px;border:1px solid var(--border);border-radius:999px;background:var(--surface);text-decoration:none;font-size:13.5px;line-height:1.3;color:var(--text-primary)}
.s-chapters b{color:var(--accent-text);font-weight:600;margin-right:8px}
.s-games{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,300px),1fr));gap:24px;margin-top:40px}
.s-card.s-game{padding:16px 16px 24px}
.s-game-shot{position:relative;display:block;margin:0 0 20px;border-radius:12px;overflow:hidden;border:1px solid var(--border);background:#000}
.s-game-shot img{display:block;width:100%;height:auto}
.s-game-text{padding:0 8px}
.s-game-text .s-eyebrow{margin:0 0 8px}
.s-controls b{color:var(--text-primary);font-weight:600;margin-right:6px}
.s-card.s-template{padding:16px}
@media(min-width:900px){.s-card.s-template{padding:28px}}
.s-template-top{display:grid;gap:32px}
.s-template-more{border-top:1px solid var(--border);margin-top:32px;padding-top:32px}
@media(min-width:900px){.s-template-top{grid-template-columns:7fr 5fr;gap:40px}.s-template-more>ul{columns:2;column-gap:40px}}
.s-template-more>ul li{break-inside:avoid}
.s-template-more>h3+ul+h3{margin-top:24px}
.s-section.s-section-first{padding-top:16px}
.s-picker{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}
@media(min-width:700px){.s-picker{grid-template-columns:repeat(3,minmax(0,1fr));gap:16px}}
@media(min-width:1100px){.s-picker{grid-template-columns:repeat(6,minmax(0,1fr))}}
.s-picker a{display:block;padding:8px 8px 12px;border:1px solid var(--border);border-radius:14px;background:var(--surface);color:inherit;text-decoration:none}
.s-picker a:hover{border-color:var(--accent)}
.s-picker img{display:block;width:100%;height:auto;aspect-ratio:16/9;object-fit:cover;border-radius:9px}
.s-picker b{display:block;margin:10px 4px 2px;font-size:15px;color:var(--text-primary)}
.s-picker span{display:block;margin:0 4px;font-size:12.5px;line-height:1.4;color:var(--text-secondary)}
.s-thumbs{display:grid;grid-auto-flow:column;grid-auto-columns:minmax(0,1fr);gap:12px;margin-top:12px}
.s-thumbs img{display:block;width:100%;height:auto;aspect-ratio:16/9;object-fit:cover;border-radius:7px;opacity:.6;outline:1.5px solid transparent;outline-offset:2px}
.s-thumbs img:first-child{opacity:1;outline-color:var(--accent)}
.s-template .s-h2{margin:0}
.s-template .s-lede{margin:12px 0 0;font-size:17px}
.s-template .s-tags{padding:0;margin-top:18px}
.s-template .s-actions{margin-top:24px}
.s-template h3{font-size:18px}
.s-template .s-code{margin:14px 0 0}
.s-template .s-note{margin-top:12px;font-size:13px}
.s-section{padding:48px 0}
@media(min-width:900px){.s-section{padding:72px 0}}
.s-section+.s-section{padding-top:0}
.s-sub{font-size:16px;max-width:720px;margin:14px 0 0}
.s-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,300px),1fr));gap:20px;margin-top:32px}
.s-card{background:var(--surface);border:1px solid var(--border);border-radius:16px;padding:24px}
.s-card p{font-size:14.5px;line-height:1.6;margin:8px 0 0}
.s-card ul{margin:14px 0 0;padding:0 0 0 18px;font-size:14.5px;line-height:1.6}
.s-card li::marker{color:var(--accent)}
.s-card .s-pill{margin:0 0 12px;font-size:12px;padding:3px 10px}
.s-more{display:inline-block;margin-top:14px;color:var(--accent-text);font-weight:600;font-size:14.5px;text-decoration:none}
.s-group{margin-top:48px}
.s-group:first-child{margin-top:0}
.s-status{display:flex;align-items:center;gap:10px;margin:48px 0 0}
.s-status::before{content:'';width:10px;height:10px;border-radius:50%;background:var(--dot)}
.s-shipped{--dot:var(--success)}.s-in-progress{--dot:var(--accent)}.s-next{--dot:var(--info)}
.s-when{display:block;color:var(--text-muted);font-size:13px;font-weight:600}
.s-tags{display:flex;flex-wrap:wrap;gap:6px;margin-top:12px;padding:0;list-style:none}
.s-tags li{font-size:12px;font-weight:600;padding:2px 10px;border-radius:999px;background:var(--surface-alt);color:var(--text-secondary)}
.s-docs{max-width:1360px;margin:0 auto;padding:40px 20px 64px;display:grid;gap:48px}
@media(min-width:900px){.s-docs{padding:48px 32px 80px}}
@media(min-width:1100px){.s-docs{grid-template-columns:230px minmax(0,1fr)}}
@media(min-width:1360px){.s-docs{grid-template-columns:230px minmax(0,760px) 200px;justify-content:space-between}}
.s-side{order:2;font-size:14.5px}
@media(min-width:1100px){.s-side{order:0}}
.s-side h2{font:600 12.5px 'Inter',sans-serif;letter-spacing:1.4px;text-transform:uppercase;color:var(--text-muted);margin:24px 0 6px}
.s-side h2:first-child{margin-top:0}
.s-side ul,.s-toc ul{list-style:none;margin:0;padding:0}
.s-side a,.s-toc a{display:block;padding:4px 0;color:var(--text-secondary);text-decoration:none;line-height:1.45}
.s-side a[aria-current=page]{color:var(--accent-text);font-weight:600}
.s-toc{display:none;font-size:13.5px}
@media(min-width:1360px){.s-toc{display:block}}
.s-toc h2{font:600 12.5px 'Inter',sans-serif;letter-spacing:1.4px;text-transform:uppercase;color:var(--text-muted);margin:0 0 8px}
.s-article{min-width:0;max-width:760px}
.s-article .s-lede{margin:14px 0 36px}
.s-article h2{font-size:26px;letter-spacing:-.4px;line-height:1.2;margin:44px 0 14px}
.s-article h3{font-size:19px;margin:30px 0 10px}
.s-article p{margin:0 0 18px}
.s-article ul,.s-article ol{margin:0 0 18px;padding-left:24px}
.s-article li{margin-bottom:8px}
.s-article li::marker{color:var(--accent);font-weight:600}
.s-article a{color:var(--accent-text);font-weight:500;text-decoration-color:var(--border-strong)}
.s-article strong{color:var(--text-primary)}
.s-article :not(pre)>code{font-family:'FiraCode',ui-monospace,monospace;font-size:.86em;color:var(--text-primary);background:var(--inline-code);padding:.1em .35em;border-radius:5px}
.s-code{margin:4px 0 22px;background:var(--code-bg);border:1px solid var(--code-border);border-radius:12px;overflow:hidden}
.s-code figcaption{background:var(--code-header);border-bottom:1px solid var(--code-border);color:var(--code-muted);font:12.5px 'FiraCode',ui-monospace,monospace;padding:9px 16px}
.s-code pre{margin:0;padding:16px;overflow-x:auto;color:var(--code-text);font:13.5px/1.65 'FiraCode',ui-monospace,monospace}
.s-callout{--c:var(--info);margin:2px 0 22px;padding:14px 18px;border-left:3px solid var(--c);border-radius:12px;background:color-mix(in srgb,var(--c) 8%,transparent);font-size:15px;color:var(--text-primary)}
.s-callout p:last-child{margin-bottom:0}
.s-tip{--c:var(--success)}.s-warning{--c:var(--warning)}
.s-table{margin:2px 0 24px;overflow-x:auto;border:1px solid var(--border);border-radius:12px}
.s-table table{width:100%;border-collapse:collapse;font-size:14.5px;line-height:1.55}
.s-table th,.s-table td{text-align:left;vertical-align:top;padding:10px 14px;border-bottom:1px solid var(--border)}
.s-table th{background:var(--surface-alt);color:var(--text-primary);font-weight:600}
.s-table tr:last-child td{border-bottom:0}
.s-pager{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,220px),1fr));gap:16px;margin-top:48px}
.s-pager a{display:block;padding:16px 18px;border:1px solid var(--border);border-radius:12px;text-decoration:none;color:var(--text-primary);font-weight:600}
.s-pager span{display:block;color:var(--text-muted);font-size:12.5px;font-weight:600}
.s-pager .next{text-align:right}
.s-md{display:inline-block;margin-top:24px;font-size:13.5px;color:var(--text-muted)}
.s-footer{background:var(--bg-elevated);border-top:1px solid var(--border);padding:40px 0;font-size:14.5px}
@media(min-width:900px){.s-footer{padding:56px 0}}
.s-footer-cols{display:grid;gap:32px}
@media(min-width:900px){.s-footer-cols{grid-template-columns:4fr 2fr 2fr 2fr}}
.s-footer p{max-width:300px;margin:16px 0 0;line-height:1.6}
.s-footer .s-versions{font:13px 'FiraCode',ui-monospace,monospace;color:var(--text-muted);margin-top:14px}
.s-footer h2{font:600 14px 'Inter',sans-serif;color:var(--text-primary);margin:0 0 14px}
.s-footer ul{list-style:none;margin:0;padding:0}
.s-footer li a{display:block;padding:0 0 10px;color:var(--text-secondary);text-decoration:none;line-height:1.3}
.s-footer .s-copy{max-width:none;border-top:1px solid var(--border);margin-top:40px;padding-top:20px;color:var(--text-muted);font-size:13px}
''';
}
