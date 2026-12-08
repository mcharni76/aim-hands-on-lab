from pathlib import Path
import base64
import html
import re

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "html" / "aim-self-paced-student-guide.html"
files = [(ROOT / "README.md", "readme", "Overview")]
for path in sorted((ROOT / "exercises").glob("exercise-*.md"), key=lambda p: int(re.search(r"exercise-(\d+)", p.name).group(1))):
    files.append((path, path.stem, path.read_text().splitlines()[0].removeprefix("# ")))
for path in sorted((ROOT / "exercises").glob("appendix-*.md")):
    files.append((path, path.stem, path.read_text().splitlines()[0].removeprefix("# ")))


def embed_images(text):
    def data_uri(alt, name):
        f = ROOT / "images" / name
        if not f.exists():
            return None
        raw = f.read_bytes()
        mime = "image/jpeg" if raw[:2] == b"\xff\xd8" else "image/png"
        cls = ' class="cover"' if name.startswith("00-") else ""
        return '<img{} alt="{}" src="data:{};base64,{}">'.format(cls, html.escape(alt), mime, base64.b64encode(raw).decode())
    def pair(m):
        img = data_uri(m.group(1), m.group(2))
        return (img + "\n") if img else m.group(3)
    text = re.sub(r"!\[([^\]]*)\]\(images/([^)]+)\)\n\n(```mermaid\n.*?```\n)", pair, text, flags=re.S)
    def single(m):
        img = data_uri(m.group(1), m.group(2))
        return (img + "\n") if img else ""
    return re.sub(r"!\[([^\]]*)\]\(images/([^)]+)\)\n", single, text)

sections = []
for path, key, title in files:
    text = embed_images(path.read_text())
    text = re.sub(r"\]\((?:\.\./)?(?:exercises/)?([^)]*\.md)\)", lambda m: "](#{})".format(next((re.sub(r"[^a-z0-9]+", "-", k.lower()).strip("-") for _, k, _ in files if k.endswith(Path(m.group(1)).stem)), "readme")), text)
    sections.append((re.sub(r"[^a-z0-9]+", "-", key.lower()).strip("-"), title, text))

FORM_URL = "https://docs.google.com/forms/d/e/1FAIpQLSeE8YHvXnrLFoXV2rYpR5EqxDRHf-yw7r8ENB2HpjubPm8n8w/viewform"
nav = "".join(f'<a href="#{anchor}">{html.escape(title.replace("Exercise ", "Ex "))}</a>' for anchor, title, _ in sections) + f'<a class="cta" href="{FORM_URL}" target="_blank" rel="noopener">Open the badge form</a>'
content = "\n".join(f'<a id="{anchor}"></a>\n{text}' for anchor, _, text in sections)
marked_path = Path("/Applications/Cortex Code.app/Contents/Resources/app/resources/snowflake/report-libs/marked@14.1.3/marked.min.js")
mermaid_path = Path("/Applications/Cortex Code.app/Contents/Resources/app/resources/snowflake/report-libs/mermaid@10.9.6/mermaid.min.js")
marked = marked_path.read_text() if marked_path.exists() else ""
mermaid = mermaid_path.read_text() if mermaid_path.exists() else ""
OUT.write_text(f'''<!doctype html><html><head><meta charset="utf-8"><title>AIM HOL: SQL Server to Snowflake</title><style>
:root{{--navy:#0d2c4b;--blue:#29b5e8;--pale:#e8f4fa;--ink:#17202a}}*{{box-sizing:border-box}}body{{margin:0;color:var(--ink);font:15px/1.55 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}}aside{{position:fixed;left:0;top:0;bottom:0;width:260px;background:var(--navy);padding:24px 14px;overflow:auto}}aside h2{{color:white;font-size:18px;margin:0 8px 18px}}aside a{{display:block;color:#dcecf5;text-decoration:none;padding:8px;border-left:3px solid transparent}}aside a.cta{{margin:18px 6px 4px;background:#29b5e8;color:#0d2c4b;font-weight:700;text-align:center;border-radius:6px;border-left:0}}aside a.cta:hover{{background:#fff}}aside a:hover{{background:#18486a;border-left-color:var(--blue)}}main{{margin-left:260px;max-width:1050px;padding:28px 44px}}h1{{color:var(--navy);font-size:32px;border-bottom:3px solid var(--blue);padding-bottom:8px}}h2{{color:var(--navy);margin-top:38px}}h3{{color:#11567f}}blockquote{{background:var(--pale);border-left:4px solid var(--blue);padding:10px 16px;margin:16px 0}}code{{background:#f1f4f6;padding:2px 4px;border-radius:3px}}pre{{background:#f4f6f8;padding:14px;overflow:auto;border:1px solid #d7e1e8}}img{{max-width:760px;width:100%;height:auto;display:block;margin:18px auto;border:1px solid #d7e1e8;border-radius:6px}}img.cover{{max-width:380px}}pre{{position:relative}}.copy{{position:absolute;top:6px;right:6px;font:12px/1 -apple-system,sans-serif;padding:5px 9px;border:1px solid #11567f;border-radius:4px;background:#fff;color:#11567f;cursor:pointer;opacity:.85}}.copy:hover{{background:#29b5e8;color:#fff;opacity:1}}.copy.ok{{background:#10b981;border-color:#10b981;color:#fff}}table{{border-collapse:collapse;width:100%;margin:14px 0}}th,td{{border:1px solid #d7e1e8;padding:7px;text-align:left}}th{{background:var(--pale)}}.mermaid{{margin:18px 0;text-align:center}}@media(max-width:768px){{aside{{position:static;width:auto}}aside a{{display:inline-block}}main{{margin:0;padding:20px}}}}@media print{{aside{{display:none}}main{{margin:0}}}}
</style></head><body><aside><h2>AIM HOL</h2>{nav}</aside><main id="content"></main><script id="markdown" type="text/plain">{html.escape(content)}</script><script>{marked}</script><script>{mermaid}</script><script>
const box=document.createElement('textarea'); box.innerHTML=document.getElementById('markdown').textContent; const source=box.value; document.getElementById('content').innerHTML=marked.parse(source); document.querySelectorAll('code.language-mermaid').forEach(e=>{{const d=document.createElement('div');d.className='mermaid';d.textContent=e.textContent;e.parentNode.replaceWith(d)}}); document.querySelectorAll('a[id]').forEach(a=>a.outerHTML='<span id="'+a.id+'"></span>'); document.querySelectorAll('pre').forEach(pre=>{{const b=document.createElement('button');b.className='copy';b.type='button';b.textContent='Copy';b.addEventListener('click',()=>{{const t=pre.querySelector('code').innerText.replace(/\\n$/,'');const done=()=>{{b.textContent='Copied';b.classList.add('ok');setTimeout(()=>{{b.textContent='Copy';b.classList.remove('ok')}},1500)}};const fb=()=>{{const a=document.createElement('textarea');a.value=t;document.body.appendChild(a);a.select();document.execCommand('copy');a.remove();done()}};if(navigator.clipboard&&window.isSecureContext){{navigator.clipboard.writeText(t).then(done,fb)}}else{{fb()}}}});pre.appendChild(b)}}); if(window.mermaid) mermaid.run();
</script></body></html>''')
print(f"wrote {OUT}")
