#!/usr/bin/env python3
"""Builds https://iyitty.tuntii.com into _site/.

The home page is site/home.html. The others are made from README.md and docs/*.md, so there is one
copy of each text, and the build fails if a link leads nowhere or a number on the home page is not
in the README. Needs Python 3 and its `markdown` package:

    pip install markdown
    python site/build.py
"""

import html
import os
import re
import shutil
import sys

import markdown

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SITE = os.path.join(ROOT, "site")
OUT = os.path.join(ROOT, "_site")
URL = "https://iyitty.tuntii.com/"
REPO = "https://github.com/Tuntii/iytty"
ABOUT = "A small, fast terminal for Windows in one file, with tabs, panes, themes and a heart that shows how things go."

# page, title, what it is about, where it comes from: a file, or sections of the README.
DOCS = [
    ("install.html", "Install", "How to get iytty, update it and remove it.", ["Install", "Build"]),
    ("use.html", "Tabs, panes and keys", "How to use iytty, with all its keys.", ["Use"]),
    ("settings.html", "Settings", "Every setting of iytty: colours, themes, transparency, text, panes and keys.", "docs/settings.md"),
    ("help.html", "If something goes wrong", "What to do when iytty does not do what you want.", "docs/help.md"),
    ("speed.html", "Speed", "What was measured, on which machine and next to what.", ["Measured"]),
    ("limits.html", "Limits", "What iytty does not do.", ["Limits"]),
    ("stable.html", "What stays the same", "What will not change in iytty 1.x.", "docs/stable.md"),
    ("console.html", "How it works", "Why iytty is a console of its own.", ["The console"]),
]
PAGE_OF = {src: out for out, _, _, src in DOCS if isinstance(src, str)}
SECTION_PAGE = {s: out for out, _, _, src in DOCS if isinstance(src, list) for s in src}


def read(*path):
    with open(os.path.join(*path), encoding="utf-8") as f:
        return f.read()


README = read(ROOT, "README.md")


def section(name):
    m = re.search(r"^## %s\n(.*?)(?=^## |\Z)" % re.escape(name), README, flags=re.M | re.S)
    if not m:
        sys.exit("README.md has no section " + name)
    return m.group(1)


def size(path):
    """Width and height of a WebP picture, lossless or not."""
    with open(path, "rb") as f:
        b = f.read(32)
    if b[12:16] == b"VP8L":
        n = int.from_bytes(b[21:25], "little")
        return (n & 0x3FFF) + 1, (n >> 14 & 0x3FFF) + 1
    if b[12:16] == b"VP8 ":
        return int.from_bytes(b[26:28], "little") & 0x3FFF, int.from_bytes(b[28:30], "little") & 0x3FFF
    sys.exit(path + ": not a simple WebP")


def picture(name, alt, first=False):
    """A picture in the reader's light or dark colours, and for a phone if there is one for it. They
    were taken at 200%."""
    def there(kind):
        return os.path.exists(os.path.join(SITE, "pictures", "%s%s.webp" % (name, kind)))

    if there(""):
        sources, kind = [], ""
    else:
        kind = "-light"
        sources = [("-dark", "(prefers-color-scheme: dark)")]
        if there("-phone-dark"):
            small = "(max-width: 40rem)"
            sources = [("-phone-dark", small + " and (prefers-color-scheme: dark)"), ("-phone-light", small)] + sources
    tags = ""
    for k, media in sources:
        w, h = size(os.path.join(SITE, "pictures", "%s%s.webp" % (name, k)))
        tags += '<source srcset="pictures/%s%s.webp" media="%s" width="%d" height="%d">' % (name, k, media, w // 2, h // 2)
    w, h = size(os.path.join(SITE, "pictures", "%s%s.webp" % (name, kind)))
    return '<picture>%s<img src="pictures/%s%s.webp" alt="%s" width="%d" height="%d"%s></picture>' % (
        tags, name, kind, html.escape(alt), w // 2, h // 2, "" if first else ' loading="lazy"')


def pictures(text):
    """<!-- picture: name | what it shows -->, on the home page and in docs/*.md. GitHub shows none."""
    text = re.sub(r"<!-- first picture: ([\w-]+) \| (.+?) -->", lambda m: picture(m[1], m[2], True), text)
    text = re.sub(r"^<!-- picture: ([\w-]+) \| (.+?) -->$",
                  lambda m: "<figure>%s<figcaption>%s</figcaption></figure>" % (
                      picture(m[1], m[2].replace("`", "")), re.sub("`(.+?)`", r"<code>\1</code>", m[2])), text, flags=re.M)
    text = re.sub(r"<!-- picture: ([\w-]+) \| (.+?) -->", lambda m: picture(m[1], m[2]), text)
    return re.sub(r"<!-- themes: (.+?) -->", lambda m: '<ul class="themes">%s</ul>' % "".join(
        "<li>%s<code>%s</code></li>" % (picture("theme-" + t, "The theme %s" % t), t) for t in m[1].split()), text)


KEYS = re.compile(r"(?:Ctrl|Alt|Shift)(?:\+(?:Ctrl|Alt|Shift|Tab|Enter|PageUp|PageDown|F\d+|[A-Z0-9,]))+(?!\w)")


def keycaps(body):
    parts = re.split(r"(<(?:code|pre|a)\b.*?</(?:code|pre|a)>|<[^>]+>)", body, flags=re.S)
    return "".join(p if p.startswith("<") else KEYS.sub(lambda m: "<kbd>%s</kbd>" % m[0], p) for p in parts)


def link(url, base):
    """A link of a Markdown file: to a page of ours if it is on one, else to GitHub."""
    if re.match(r"^([a-z]+:|#)", url):
        return url
    path, _, frag = url.partition("#")
    path = os.path.normpath(os.path.join(base, path)).replace("\\", "/")
    if path in PAGE_OF:
        return PAGE_OF[path] + ("#" + frag if frag else "")
    if not os.path.exists(os.path.join(ROOT, path)):
        sys.exit("a link to %s, which is not there" % path)
    return "%s/blob/main/%s" % (REPO, path)


def doc(title, src):
    if isinstance(src, str):
        text, base = read(ROOT, src), os.path.dirname(src)
    else:
        # The first section is the page, the others are parts of it.
        first, *more = src
        text = "# %s\n%s" % (title, section(first).replace("\n### ", "\n## ")) + "".join("\n## %s\n%s" % (s, section(s)) for s in more)
        base = ""
    conv = markdown.Markdown(extensions=["tables", "toc", "sane_lists"])
    body = conv.convert(pictures(text))
    # Where the README calls a page by its file, the site does by its name.
    for out, name, _, file in DOCS:
        body = body.replace(">%s</a>" % file, ">%s</a>" % name)
    body = re.sub(r'href="([^"]+)"', lambda m: 'href="%s"' % link(m[1], base), body)
    body = re.sub(r"<thead>\s*<tr>\s*(<th[^>]*></th>\s*)+</tr>\s*</thead>", "", body)
    body = re.sub(r"<table>(.*?)</table>", lambda m: '<div class="wide"><table class="%s">%s</table></div>' % (
        "numbers" if "text-align: right" in m[1] else "words", m[1]), body, flags=re.S)
    parts = [t for h in conv.toc_tokens for t in h["children"]]
    toc = "" if len(parts) < 2 else '<nav class="toc" aria-label="On this page"><p>On this page</p><ul>%s</ul></nav>' % "".join(
        '<li><a href="#%s">%s</a></li>' % (t["id"], t["name"]) for t in parts)
    return keycaps(body), toc


def page(out, title, about, body, kind):
    here = lambda p: ' aria-current="page"' if p == out else ""
    top = "".join('<a href="%s"%s>%s</a>' % (p, ' class="on"' if on else "", t) for p, t, on in [
        ("use.html", "Docs", kind == "doc" and out != "speed.html"), ("speed.html", "Speed", out == "speed.html")])
    if kind == "doc":
        nav = "".join('<li><a href="%s"%s>%s</a></li>' % (p, here(p), t) for p, t, _, _ in DOCS)
        text, toc = body
        body = '<div class="docs"><nav class="side" aria-label="Pages"><ul>%s</ul></nav><main id="main">%s</main>%s</div>' % (nav, text, toc)
    s = read(SITE, "page.html")
    for k, v in {"title": html.escape(title), "about": html.escape(about), "url": URL + ("" if out == "index.html" else out),
                 "top": top, "kind": kind, "heart": read(SITE, "heart.svg").strip(), "body": body}.items():
        s = s.replace("{{%s}}" % k, v)
    if kind == "lost":  # The server shows it for any address.
        s = s.replace("<head>", '<head>\n<base href="/">\n<meta name="robots" content="noindex">')
        s = re.sub(r'<link rel="canonical".*?>\n', "", s)
    with open(os.path.join(OUT, out), "w", encoding="utf-8", newline="\n") as f:
        f.write(s)


def measured(m):
    if m[1] not in section("Measured"):
        sys.exit("home.html says %s, and the README's Measured does not" % m[1])
    return m[1]


def check():
    """Every link and picture of ours is there."""
    pages = {f: read(OUT, f) for f in os.listdir(OUT) if f.endswith(".html")}
    for f, s in pages.items():
        for url in re.findall(r'(?:href|src|srcset)="([^"]+)"', s):
            path, _, frag = url.partition("#")
            if re.match(r"^[a-z]+:", url) or path == "/":
                continue
            path = path or f
            if not os.path.exists(os.path.join(OUT, path)):
                sys.exit("%s: no %s" % (f, url))
            if frag and 'id="%s"' % frag not in pages[path]:
                sys.exit("%s: nothing is called #%s in %s" % (f, frag, path))
        if left := re.search(r"\{\{.*?\}\}|<!--.*?-->", s):
            sys.exit("%s: %s is left" % (f, left[0]))


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(OUT)
    shutil.copytree(os.path.join(SITE, "pictures"), os.path.join(OUT, "pictures"))
    for f in ("style.css", "og.png"):
        shutil.copy(os.path.join(SITE, f), OUT)
    shutil.copy(os.path.join(ROOT, "assets", "logo.svg"), OUT)
    home = re.sub(r"\{\{= (.+?)\}\}", measured, pictures(read(SITE, "home.html")))
    page("index.html", "iytty, a small terminal for Windows", ABOUT, keycaps(home), "home")
    for out, title, about, src in DOCS:
        page(out, title + " · iytty", about, doc(title, src), "doc")
    page("404.html", "Not found · iytty", "There is no such page.", pictures(read(SITE, "404.html")), "lost")
    with open(os.path.join(OUT, "sitemap.xml"), "w", encoding="utf-8", newline="\n") as f:
        f.write('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n%s</urlset>\n' % "".join(
            "<url><loc>%s%s</loc></url>\n" % (URL, p) for p in [""] + [d[0] for d in DOCS]))
    with open(os.path.join(OUT, "robots.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("User-agent: *\nAllow: /\n\nSitemap: %ssitemap.xml\n" % URL)
    # The pages for language models: llmstxt.org.
    with open(os.path.join(OUT, "llms.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("# iytty\n\n> %s\n\nSource: %s\n\n## Docs\n\n%s" % (ABOUT, REPO, "".join(
            "- [%s](%s%s): %s\n" % (title, URL, out, about) for out, title, about, _ in DOCS)))
    check()
    print("%d pages in %s, %d KB with the pictures" % (len(DOCS) + 2, OUT, sum(
        os.path.getsize(os.path.join(d, f)) for d, _, fs in os.walk(OUT) for f in fs) // 1024))


if __name__ == "__main__":
    main()
