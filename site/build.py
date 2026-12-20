#!/usr/bin/env python3
# usage: build.py [--shots DIR] [--out DIR]  builds the showcase site from site.json, docs/ and rendered screenshots

import argparse
import json
import re
import shutil
import struct
from html import escape, unescape
from pathlib import Path
from string import Template

import markdown

SITE = Path(__file__).resolve().parent
REPO = SITE.parent
ARROW = ('<svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="1.5" '
         'aria-hidden="true"><path d="M2 7h10M8 3l4 4-4 4"/></svg>')
COPY = ('<svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="1.4" '
        'aria-hidden="true"><rect x="4.5" y="4.5" width="8" height="8" rx="1.6"/>'
        '<path d="M9.5 4.5V3a1.5 1.5 0 0 0-1.5-1.5H3A1.5 1.5 0 0 0 1.5 3v5A1.5 1.5 0 0 0 3 9.5h1.5"/></svg>')
PLAY = '<svg width="20" height="20" viewBox="0 0 22 22" aria-hidden="true"><path d="M7 4.5v13l11-6.5z" fill="currentColor"/></svg>'


def webp_size(path):
    data = path.read_bytes()[:30]
    chunk = data[12:16]
    if chunk == b"VP8L":
        bits = struct.unpack("<I", data[21:25])[0]
        return (bits & 0x3FFF) + 1, ((bits >> 14) & 0x3FFF) + 1
    if chunk == b"VP8X":
        return int.from_bytes(data[24:27], "little") + 1, int.from_bytes(data[27:30], "little") + 1
    if chunk == b"VP8 ":
        width, height = struct.unpack("<HH", data[26:30])
        return width & 0x3FFF, height & 0x3FFF
    raise ValueError(f"{path} is not a WebP image")


def css_colour(value):
    digits = value.lstrip("#")
    if len(digits) == 8:
        alpha, red, green, blue = (int(digits[i:i + 2], 16) for i in range(0, 8, 2))
        return f"rgb({red} {green} {blue} / {alpha / 255:.3f})"
    return f"#{digits}"


def fill(name, **values):
    return Template((SITE / "pages" / f"{name}.html").read_text()).substitute(**values)


def toggle(group, value, label, on):
    return (f'<button type="button" data-pick="{group}" value="{escape(value)}" '
            f'aria-pressed="{str(on).lower()}">{label}</button>')


def read_doc(name):
    title, _, text = (REPO / "docs" / f"{name}.md").read_text().partition("\n")
    converter = markdown.Markdown(extensions=["tables", "fenced_code", "toc"])
    body = converter.convert(text).replace("\\|", "|")
    body = re.sub(r'href="([a-z-]+)\.md"', r'href="docs/\1.html"', body)
    headings = [(token["id"], unescape(token["name"])) for token in converter.toc_tokens]
    return {"name": name, "title": title.removeprefix("# ").strip(), "body": body, "headings": headings}


class Builder:
    def __init__(self, shots, out):
        self.config = json.loads((SITE / "site.json").read_text())
        self.shots = shots
        self.out = out
        self.themes = {name: json.loads((REPO / ".config/themes" / name / "theme.json").read_text())
                       for name in self.config["themes"]}
        self.first = next(iter(self.themes))
        self.parts = [{**part, "group": group} for group in self.config["groups"] for part in group["parts"]]
        self.part = {part["shot"]: part for part in self.parts}
        self.docs = [read_doc(name) for name in self.config["docs"]]
        self.page = Template((SITE / "page.html").read_text())

    def build(self):
        self.check_shots()
        shutil.rmtree(self.out, ignore_errors=True)
        (self.out / "shots").mkdir(parents=True)
        for theme in self.themes:
            for image in self.shots.glob(f"*-{theme}.webp"):
                shutil.copy2(image, self.out / "shots" / image.name)
        for theme in self.themes:
            hero = f'{self.config["home"]["hero"]["shot"]}-{theme}.webp'
            shutil.copy2(SITE / hero, self.out / "shots" / hero)
        for name in ("style.css", "site.js"):
            shutil.copy2(SITE / name, self.out / name)
        video = SITE / self.config["video"]
        if video.exists():
            (self.out / self.config["video"]).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(video, self.out / self.config["video"])
        self.write("index.html", "home", None, self.home(video.exists()))
        self.write("gallery.html", "gallery", self.config["gallery"]["heading"], self.gallery())
        for index, part in enumerate(self.parts):
            self.write(f"parts/{part['shot']}.html", "part", part["title"], self.part_page(index, part))
        for index, doc in enumerate(self.docs):
            self.write(f"docs/{doc['name']}.html", "docs", doc["title"], self.doc_page(index, doc))

    def check_shots(self):
        home = self.config["home"]
        wanted = {self.config["preview"], home["poster"],
                  *(part["shot"] for part in self.parts)}
        missing = [f"{name}-{theme}.webp" for name in sorted(wanted) for theme in self.themes
                   if not (self.shots / f"{name}-{theme}.webp").exists()]
        if missing:
            raise SystemExit(f"missing screenshots in {self.shots}: {', '.join(missing)}")

    def write(self, path, page, heading, content):
        config = self.config
        themes = "".join(toggle("theme", mode, mode.capitalize(), mode == self.first) for mode in self.themes)
        html = self.page.substitute(
            root="../" * path.count("/") or "./", page=page, content=content, themes=themes,
            heading=escape(f"{heading} · {config['title']}" if heading else config["title"]),
            title=escape(config["title"]), name=escape(config["repository"].rstrip("/").rsplit("/", 1)[-1]),
            description=escape(config["description"]), repository=escape(config["repository"]),
            preview=f"{config['preview']}-{self.first}", first_doc=self.docs[0]["name"])
        target = self.out / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(html)

    def image(self, shot, alt, mode=None, eager=False):
        shown = mode or self.first
        width, height = webp_size(self.shots / f"{shot}-{shown}.webp")
        swap = "" if mode else f' data-shot="{shot}"'
        loading = "eager" if eager else "lazy"
        return (f'<img src="shots/{shot}-{shown}.webp"{swap} width="{width}" height="{height}" '
                f'alt="{escape(alt)}" loading="{loading}">')

    def photo(self, hero):
        name = f'{hero["shot"]}-{self.first}.webp'
        width, height = webp_size(SITE / name)
        return (f'<img src="shots/{name}" data-shot="{hero["shot"]}" width="{width}" height="{height}" '
                f'alt="{escape(hero["alt"])}" loading="eager">')

    def card(self, part, keys=True):
        shortcut = f'<code>{escape(part["keys"])}</code>' if keys and "keys" in part else ""
        return (f'<a class="card {part["group"]["shape"]}" data-kind="{part["group"]["id"]}" href="parts/{part["shot"]}.html">'
                f'<div class="tile">{self.image(part["shot"], part["title"])}</div>'
                f'<div class="caption"><span><b>{escape(part["title"])}</b><span class="muted">{escape(part["about"])}</span></span>'
                f'{shortcut}</div></a>')

    def theme_figure(self, mode, shot, alt, swatches=(), shape=""):
        theme = self.themes[mode]
        dots = "".join(f'<span title="{key} {theme[key]}" style="background: {css_colour(theme[key])}"></span>' for key in swatches)
        dots = f'<span class="swatches">{dots}</span>' if dots else ""
        return (f'<figure><div class="tile {shape}">{self.image(shot, alt, mode=mode)}</div>'
                f'<figcaption><b>{mode.capitalize()}</b>'
                f'{dots}</figcaption></figure>')

    def home(self, has_video):
        home = self.config["home"]
        machines = "".join(toggle("machine", bar["shot"], escape(bar["title"]), index == 0)
                           for index, bar in enumerate(home["bars"]))
        bars = "".join(self.bar(bar, index > 0) for index, bar in enumerate(home["bars"]))
        featured = "".join(self.card(self.part[shot], keys=False) for shot in home["featured"])
        themes = home["themes"]
        figures = "".join(self.theme_figure(mode, themes["shot"], f'{self.part[themes["shot"]]["title"]}, {mode}',
                                            themes["swatches"]) for mode in self.themes)
        steps = "".join(f'<li><b><span class="muted">{index}</span>{escape(step["title"])}</b>'
                        f'<code>{escape(step["code"])}</code><span class="muted">{escape(step["about"])}</span></li>'
                        for index, step in enumerate(home["steps"], 1))
        return fill("home", heading=escape(home["heading"]), lead=escape(home["lead"]),
                    install_label=escape(home["install"]["label"]), install_command=escape(home["install"]["command"]),
                    arrow=ARROW, copy_icon=COPY, hero=self.photo(home["hero"]),
                    machines=machines, bars=bars, featured=featured, themes_lead=escape(themes["lead"]),
                    theme_figures=figures, video=self.video(home["poster"]) if has_video else "", steps=steps,
                    first_doc=self.docs[0]["name"])

    def bar(self, bar, hidden):
        zones = "".join(f'<div><span class="muted">{escape(name)}</span>{escape(items)}</div>' for name, items in bar["zones"])
        return (f'<div class="bar-view" data-machine="{bar["shot"]}"{" hidden" if hidden else ""}>'
                f'<div class="tile bar-tile"><div class="bar-frame">{self.image(bar["shot"], bar["title"] + " bar")}'
                f'{self.notch(bar)}</div></div>'
                f'<div class="zones">{zones}</div></div>')

    def notch(self, bar):
        if "notch" not in bar:
            return ""
        notch = bar["notch"]
        width = json.loads((REPO / notch["settings"]).read_text())["notch"]["width"]
        image_width, image_height = webp_size(self.shots / f'{bar["shot"]}-{self.first}.webp')
        height = notch["bar"] * image_width / notch["screen"] / image_height
        return (f'<span class="notch" style="--width: {width / notch["screen"]:.2%}; --height: {height:.2%}">'
                f'<span>Notch</span></span>')

    def video(self, poster):
        return (f'<section aria-labelledby="video-title">\n  <h2 id="video-title">See it move.</h2>\n'
                f'  <div class="video"><video controls preload="none" poster="shots/{poster}-{self.first}.webp" '
                f'src="{escape(self.config["video"])}"></video></div>\n</section>\n')

    def gallery(self):
        gallery = self.config["gallery"]
        kinds = [("all", "All"), *((group["id"], group["title"]) for group in self.config["groups"])]
        buttons = "".join(toggle("kind", kind, escape(title), kind == "all") for kind, title in kinds)
        return fill("gallery", heading=escape(gallery["heading"]), lead=escape(gallery["lead"]), kinds=buttons,
                    cards="".join(self.card(part) for part in self.parts))

    def part_page(self, index, part):
        group = part["group"]
        pair = "".join(self.theme_figure(mode, part["shot"], f'{part["title"]}, {mode}', shape=group["shape"]) for mode in self.themes)
        return fill("part", title=escape(part["title"]), about=escape(part["about"]), shape=group["shape"],
                    shot=self.image(part["shot"], part["title"], eager=True), details=self.details(part),
                    pair=pair, neighbours=self.neighbours(index))

    def details(self, part):
        blocks = []
        if "controls" in part:
            rows = "".join(f'<dt><code>{escape(key)}</code></dt><dd>{escape(does)}</dd>' for key, does in part["controls"])
            blocks.append(f'<dl class="facts">{rows}</dl>')
        opens = part.get("keys") or part["group"].get("opens")
        facts = [("Opens with", opens), ("Needs", part.get("needs"))]
        rows = "".join(f'<dt class="muted">{name}</dt><dd>{escape(value)}</dd>' for name, value in facts if value)
        if rows:
            blocks.append(f'<dl class="facts">{rows}</dl>')
        if "settings" in part:
            blocks.append(f'<pre><code>{escape(json.dumps(part["settings"], indent=2))}</code></pre>')
        return "\n".join(blocks)

    def neighbours(self, index):
        links = []
        if index > 0:
            before = self.parts[index - 1]
            links.append(f'<a href="parts/{before["shot"]}.html"><span class="muted">←&nbsp;&nbsp;</span>{escape(before["title"])}</a>')
        if index + 1 < len(self.parts):
            after = self.parts[index + 1]
            links.append(f'<a class="after" href="parts/{after["shot"]}.html">{escape(after["title"])}<span class="muted">&nbsp;&nbsp;→</span></a>')
        return "".join(links)

    def doc_page(self, index, doc):
        links = "".join(f'<a href="docs/{each["name"]}.html" aria-current="{"page" if each is doc else "false"}">'
                        f'{escape(each["title"])}</a>' for each in self.docs)
        contents = "".join(f'<a href="docs/{doc["name"]}.html#{anchor}">{escape(name)}</a>' for anchor, name in doc["headings"])
        following = ""
        if index + 1 < len(self.docs):
            after = self.docs[index + 1]
            following = f'<a class="next" href="docs/{after["name"]}.html">{escape(after["title"])}<span class="muted">&nbsp;&nbsp;→</span></a>'
        return fill("doc", links=links, title=escape(doc["title"]), body=doc["body"], next=following, contents=contents)


def main():
    parser = argparse.ArgumentParser(description="Build the showcase site.")
    parser.add_argument("--shots", type=Path, default=REPO / "screenshots")
    parser.add_argument("--out", type=Path, default=REPO / "_site")
    args = parser.parse_args()
    Builder(args.shots.resolve(), args.out.resolve()).build()
    print(args.out)


if __name__ == "__main__":
    main()
