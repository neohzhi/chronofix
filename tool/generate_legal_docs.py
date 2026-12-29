#!/usr/bin/env python3
"""Regenerates docs/legal/*.md and *.html from lib/core/constants/legal_copy.dart so the
public (hosted) policy always matches the in-app text. Run from the project
root:  python3 tool/generate_legal_docs.py  (add --check to verify only)"""
import datetime
import html
import sys
import pathlib
import re

root = pathlib.Path(__file__).resolve().parent.parent
src = (root / 'lib/core/constants/legal_copy.dart').read_text(encoding='utf-8')

lit = r"'((?:[^'\\]|\\.)*)'"


def unescape(s):
    return (
        s.replace('\\n', '\n')
        .replace("\\'", "'")
        .replace('\\$', '$')
        .replace('\\"', '"')
        .replace('\\\\', '\\')
    )


def const(name, text):
    m = re.search(
        r'static const ' + name + r"\s*=\s*((?:'(?:[^'\\]|\\.)*'\s*)+);",
        text,
        re.S,
    )
    if m is None:
        raise ValueError(f'Missing static const {name}')
    return unescape(''.join(re.findall(lit, m.group(1), re.S)))


MONTHS = (
    '',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
)


def date_const(name, text):
    m = re.search(
        r'static (?:final|const) ' + name + r'\s*=\s*DateTime\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\);',
        text,
    )
    if m is None:
        raise ValueError(f'Missing static final/const {name} = DateTime(YYYY, M, D)')
    d = datetime.date(int(m.group(1)), int(m.group(2)), int(m.group(3)))
    return f'{MONTHS[d.month]} {d.day}, {d.year}'


vars_ = {
    'appName': const('appName', src),
    'contactEmail': const('contactEmail', src),
    'publisher': const('publisher', src),
}
last_updated = date_const('lastUpdatedDate', src)


def sub(t):
    for k, v in vars_.items():
        t = t.replace('$' + k, v)
    return t


def sections(list_name):
    start = src.index('static const ' + list_name)
    end = src.index('];', start)
    block = src[start:end]
    out = []
    for m in re.finditer(
        r'LegalSection\(\s*((?:' + lit + r'\s*,?\s*)+)\)',
        block,
        re.S,
    ):
        parts = re.findall(lit, m.group(1), re.S)
        heading, body = parts[0], ''.join(parts[1:])
        out.append((sub(unescape(heading)), sub(unescape(body))))
    return out


outdir = root / 'docs/legal'
outdir.mkdir(parents=True, exist_ok=True)

PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<style>
:root {{ color-scheme: light dark; --fg:#1c1b1f; --muted:#49454f; --bg:#fff; --link:#2563eb; }}
@media (prefers-color-scheme: dark) {{ :root {{ --fg:#e6e1e5; --muted:#cac4d0; --bg:#141218; --link:#93c5fd; }} }}
body {{ margin:0; background:var(--bg); color:var(--fg); font:16px/1.6 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif; }}
main {{ max-width:42rem; margin:0 auto; padding:1.5rem 1.25rem 4rem; }}
h1 {{ font-size:1.75rem; margin:.5rem 0; }} h2 {{ font-size:1.15rem; margin:2rem 0 .5rem; }}
p {{ margin:.5rem 0; color:var(--muted); white-space:pre-line; }} a {{ color:var(--link); }}
.updated {{ color:var(--muted); font-size:.9rem; }}
</style>
</head>
<body>
<main>
{body}
</main>
</body>
</html>
"""


def page(title, body):
    return PAGE.format(title=html.escape(title), body=body)


check = '--check' in sys.argv
stale = []


def emit(path, content):
    if not check:
        path.write_text(content, encoding='utf-8')
    elif not path.exists() or path.read_text(encoding='utf-8') != content:
        stale.append(path.name)


links = []
for fname, title, name in (
    ('privacy-policy', 'Privacy Policy', 'privacyPolicy'),
    ('terms-of-service', 'Terms of Service', 'termsOfService'),
):
    full = f"{vars_['appName']} \u2014 {title}"
    md = [f'# {full}', '', f'_Last updated: {last_updated}_', '']
    parts = [
        f'<h1>{html.escape(full)}</h1>',
        f'<p class="updated">Last updated: {html.escape(last_updated)}</p>',
    ]
    for h, b in sections(name):
        md += [f'## {h}', '', b, '']
        parts += [f'<h2>{html.escape(h)}</h2>', f'<p>{html.escape(b)}</p>']
    emit(outdir / f'{fname}.md', '\n'.join(md))
    emit(outdir / f'{fname}.html', page(full, '\n'.join(parts)))
    links.append(f'<li><a href="{fname}.html">{html.escape(title)}</a></li>')
    if not check:
        print('wrote', outdir / f'{fname}.md', 'and .html')

emit(
    outdir / 'index.html',
    page(
        vars_['appName'],
        f"<h1>{html.escape(vars_['appName'])}</h1>\n<ul>\n"
        + '\n'.join(links)
        + '\n</ul>',
    )
)
if not check:
    print('wrote', outdir / 'index.html')
if stale:
    sys.exit('Out of date: ' + ', '.join(stale))
