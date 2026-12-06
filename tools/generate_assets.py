"""Gera logo, banner, prints e GIF demonstrativo do ARA 305.

Uso:  python tools/generate_assets.py
Requer Pillow (apenas para gerar os assets; o agente em si não precisa dele).
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
ASSETS.mkdir(exist_ok=True)

BG = (18, 6, 13)
CARD = (33, 16, 30)
LINE = (74, 35, 64)
TEXT = (255, 241, 245)
MUTED = (216, 167, 189)
CYAN = (255, 46, 99)
VIOLET = (157, 78, 221)
PINK = (255, 179, 71)
GREEN = (74, 222, 128)

FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")


def font(size: int, bold: bool = False, mono: bool = False) -> ImageFont.FreeTypeFont:
    name = ("DejaVuSansMono" if mono else "DejaVuSans") + ("-Bold" if bold else "") + ".ttf"
    return ImageFont.truetype(str(FONT_DIR / name), size)


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(size, stops=(CYAN, VIOLET, PINK)) -> Image.Image:
    width, height = size
    img = Image.new("RGB", size)
    px = img.load()
    for y in range(height):
        for x in range(width):
            t = (x / max(width - 1, 1) + y / max(height - 1, 1)) / 2
            if t < 0.5:
                px[x, y] = lerp(stops[0], stops[1], t * 2)
            else:
                px[x, y] = lerp(stops[1], stops[2], (t - 0.5) * 2)
    return img


def rounded_gradient(size, radius) -> Image.Image:
    base = gradient(size).convert("RGBA")
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius, fill=255)
    base.putalpha(mask)
    return base


def glow_background(size) -> Image.Image:
    img = Image.new("RGB", size, BG)
    glow = Image.new("RGB", size, (0, 0, 0))
    draw = ImageDraw.Draw(glow)
    draw.ellipse([-220, -260, 620, 420], fill=(110, 22, 52))
    draw.ellipse([size[0] - 560, -240, size[0] + 240, 420], fill=(70, 28, 110))
    glow = glow.filter(ImageFilter.GaussianBlur(120))
    return Image.blend(img, Image.blend(img, glow, 0.85), 0.9)


def draw_logo(size: int = 1024) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    tile = rounded_gradient((size, size), int(size * 0.23))
    img.alpha_composite(tile)
    draw = ImageDraw.Draw(img)
    white = (255, 255, 255, 255)
    w = max(5, int(size * 0.022))
    # colchetes de matriz
    top, bottom = size * 0.16, size * 0.72
    for x, direction in [(size * 0.17, 1), (size * 0.83, -1)]:
        draw.line([(x + direction * size * 0.07, top), (x, top), (x, bottom),
                   (x + direction * size * 0.07, bottom)], fill=white, width=w, joint="curve")
    # gema (Ruby) facetada no centro
    cx = size / 2
    gem = [(cx - size*0.20, size*0.30), (cx - size*0.10, size*0.20),
           (cx + size*0.10, size*0.20), (cx + size*0.20, size*0.30),
           (cx, size*0.62)]
    draw.polygon(gem, fill=(255, 255, 255, 235))
    draw.line([(gem[0][0], gem[0][1]), (gem[3][0], gem[3][1])], fill=(190, 20, 70, 255), width=w)
    draw.line([(gem[1][0], gem[1][1]), (cx, size*0.30), (gem[4][0], gem[4][1])], fill=(190, 20, 70, 160), width=max(3, w//2))
    draw.line([(gem[2][0], gem[2][1]), (cx, size*0.30)], fill=(190, 20, 70, 160), width=max(3, w//2))
    f2 = font(int(size * 0.115), bold=True)
    draw.text((size / 2, size * 0.865), "ARA 305", font=f2, fill=white, anchor="mm")
    return img


def save_logo() -> None:
    draw_logo(1024).save(ASSETS / "logo.png")
    (ASSETS / "logo.svg").write_text(
        """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#ff2e63"/><stop offset=".55" stop-color="#9d4edd"/>
    <stop offset="1" stop-color="#ffb347"/></linearGradient></defs>
  <rect width="1024" height="1024" rx="235" fill="url(#g)"/>
  <path d="M246 164 H174 V737 H246 M778 164 H850 V737 H778" fill="none" stroke="#ffffff" stroke-width="23"/>
  <polygon points="307,307 410,205 614,205 717,307 512,635" fill="#ffffff"/>
  <path d="M307 307 H717 M410 205 L512 307 L512 635 M614 205 L512 307" fill="none" stroke="#be1446" stroke-width="12"/>
  <text x="512" y="905" text-anchor="middle" font-family="Arial,sans-serif" font-size="118" font-weight="bold" fill="#ffffff">ARA 305</text>
</svg>
""",
        encoding="utf-8",
    )


def save_banner() -> None:
    img = glow_background((1600, 520))
    draw = ImageDraw.Draw(img)
    img.paste(draw_logo(340), (90, 90), draw_logo(340))
    draw.text((500, 118), "ARA 305", font=font(104, bold=True), fill=TEXT)
    draw.text((504, 246), "Um agente com uma função específica:", font=font(38), fill=MUTED)
    draw.text((504, 300), "álgebra linear em Ruby, passo a passo.", font=font(38, bold=True), fill=CYAN)
    chips = ["determinantes", "inversas", "sistemas", "autovalores", "vetores"]
    x = 504
    for chip in chips:
        w = draw.textlength(chip, font=font(26, bold=True)) + 42
        draw.rounded_rectangle([x, 392, x + w, 452], 30, outline=LINE, width=2, fill=CARD)
        draw.text((x + w / 2, 422), chip, font=font(26, bold=True), fill=TEXT, anchor="mm")
        x += w + 16
    img.save(ASSETS / "banner.png")


def browser_frame(title: str) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    img = glow_background((1400, 900))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([60, 50, 1340, 850], 28, fill=(22, 8, 18), outline=LINE, width=2)
    for i, color in enumerate([(255, 95, 86), (255, 189, 46), (39, 201, 63)]):
        draw.ellipse([92 + i * 34, 82, 112 + i * 34, 102], fill=color)
    draw.rounded_rectangle([220, 74, 820, 110], 18, fill=CARD)
    draw.text((244, 92), title, font=font(20, mono=True), fill=MUTED, anchor="lm")
    return img, draw


def save_screenshot_web() -> None:
    img, draw = browser_frame("127.0.0.1:3050")
    logo = draw_logo(92)
    img.paste(logo, (130, 160), logo)
    draw.text((130, 286), "ARA 305", font=font(64, bold=True), fill=TEXT)
    draw.text((132, 366), "Álgebra linear em Ruby, passo a passo.", font=font(28), fill=MUTED)
    draw.rounded_rectangle([130, 430, 1270, 790], 26, fill=CARD, outline=LINE, width=2)
    draw.rounded_rectangle([165, 465, 1010, 535], 18, fill=(22, 8, 18), outline=CYAN, width=2)
    draw.text((190, 500), "determinante de [[1, 2], [3, 4]]", font=font(30, mono=True), fill=TEXT, anchor="lm")
    draw.rounded_rectangle([1030, 465, 1235, 535], 18, fill=CYAN)
    draw.text((1132, 500), "Resolver", font=font(28, bold=True), fill=(7, 16, 31), anchor="mm")
    draw.text((165, 575), "DETERMINANTE", font=font(21, bold=True), fill=CYAN)
    draw.text((165, 612), "-2", font=font(54, bold=True), fill=TEXT)
    draw.text((165, 692), "1. Uso det = a·d − b·c", font=font(27), fill=MUTED)
    draw.text((165, 734), "2. det = 1·4 − 2·3 = -2", font=font(27), fill=MUTED)
    img.save(ASSETS / "screenshot-web.png")


def save_screenshot_cli() -> None:
    img, draw = browser_frame("terminal — ara305")
    lines = [
        ("$ ara305 \"inversa de [[4, 7], [2, 6]]\"", CYAN, True),
        ("", TEXT, False),
        ("ARA 305 · Matriz inversa", TEXT, True),
        ("  Entrada  : [[4, 7], [2, 6]]", MUTED, False),
        ("  Resultado: [[3/5, -7/10], [-1/5, 2/5]]", GREEN, True),
        ("  Passo a passo:", MUTED, False),
        ("    1. Confirmo que det = 10 ≠ 0, logo a inversa existe.", MUTED, False),
        ("    2. Aplico Gauss-Jordan em [A | I]", MUTED, False),
        ("       até obter [I | A⁻¹].", MUTED, False),
        ("  LaTeX    : \\begin{bmatrix} 3/5 & -7/10 \\\\", PINK, False),
        ("             -\\frac{1}{5} & \\frac{2}{5} \\end{bmatrix}", PINK, False),
        ("$ ara305 \"resolva o sistema 2x + y = 5; x - y = 1\"", CYAN, True),
        ("  Resultado: x = 2, y = 1", GREEN, True),
    ]
    y = 175
    for text, color, bold in lines:
        draw.text((120, y), text, font=font(30, bold=bold, mono=True), fill=color)
        y += 48
    img.save(ASSETS / "screenshot-cli.png")


def save_screenshot_graph() -> None:
    """Transformação linear de A = [[2, 1], [1, 2]] sobre o quadrado unitário."""
    img = glow_background((1400, 900))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([60, 50, 1340, 850], 28, fill=(22, 8, 18), outline=LINE, width=2)
    draw.text((120, 100), "A = [[2, 1], [1, 2]]   ·   autovalores λ = 3 e λ = 1",
              font=font(38, bold=True), fill=TEXT)
    left, top, right, bottom = 150, 190, 1250, 770
    for i in range(11):
        x = left + i * (right - left) / 10
        y = top + i * (bottom - top) / 10
        draw.line([x, top, x, bottom], fill=(74, 35, 64), width=1)
        draw.line([left, y, right, y], fill=(74, 35, 64), width=1)
    ox, oy = 430, 700  # origem
    scale = 150

    def pt(x, y):
        return (ox + x * scale, oy - y * scale)

    draw.line([left, oy, right, oy], fill=MUTED, width=2)
    draw.line([ox, top, ox, bottom], fill=MUTED, width=2)
    # quadrado unitário original
    square = [pt(0, 0), pt(1, 0), pt(1, 1), pt(0, 1)]
    draw.polygon(square, outline=(120, 220, 255), width=5)
    # imagem por A: (x, y) -> (2x + y, x + 2y)
    image = [pt(0, 0), pt(2, 1), pt(3, 3), pt(1, 2)]
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(overlay).polygon(image, fill=(255, 46, 99, 90))
    img.paste(Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB"), (0, 0))
    draw = ImageDraw.Draw(img)
    draw.polygon(image, outline=CYAN, width=6)
    # autovetores (1, 1) e (1, -1)
    draw.line([pt(0, 0), pt(3.4, 3.4)], fill=PINK, width=5)
    draw.line([pt(0, 0), pt(3.4, -0.6)], fill=(120, 220, 255), width=3)
    draw.rounded_rectangle([900, 215, 1215, 315], 18, fill=CARD, outline=LINE)
    draw.line([930, 250, 985, 250], fill=CYAN, width=6)
    draw.text((1000, 250), "A · quadrado", font=font(27, bold=True), fill=TEXT, anchor="lm")
    draw.line([930, 288, 985, 288], fill=(120, 220, 255), width=5)
    draw.text((1000, 288), "original", font=font(27, bold=True), fill=TEXT, anchor="lm")
    img.save(ASSETS / "screenshot-matrix.png")



def save_demo_gif() -> None:
    prompt = "inversa de [[4, 7], [2, 6]]"
    frames: list[Image.Image] = []
    total = 42
    for frame_no in range(total):
        img = glow_background((960, 540))
        draw = ImageDraw.Draw(img)
        logo = draw_logo(72)
        img.paste(logo, (56, 44), logo)
        draw.text((148, 58), "ARA 305", font=font(42, bold=True), fill=TEXT)
        draw.text((150, 108), "álgebra linear em Ruby", font=font(21), fill=MUTED)
        draw.rounded_rectangle([56, 168, 904, 486], 24, fill=CARD, outline=LINE, width=2)
        draw.rounded_rectangle([86, 198, 744, 262], 16, fill=(22, 8, 18), outline=CYAN, width=2)
        typed = prompt[: max(0, int(len(prompt) * min(frame_no, 20) / 20))]
        cursor = "▌" if frame_no < 22 and frame_no % 2 == 0 else ""
        draw.text((108, 230), typed + cursor, font=font(25, mono=True), fill=TEXT, anchor="lm")
        draw.rounded_rectangle([762, 198, 874, 262], 16, fill=CYAN)
        draw.text((818, 230), "Resolver", font=font(22, bold=True), fill=(7, 16, 31), anchor="mm")
        if frame_no >= 24:
            draw.text((86, 292), "MATRIZ INVERSA", font=font(18, bold=True), fill=CYAN)
        if frame_no >= 27:
            draw.text((86, 330), "[[3/5, -7/10], [-1/5, 2/5]]", font=font(36, bold=True), fill=GREEN)
        if frame_no >= 31:
            draw.text((86, 404), "det = 10 ≠ 0, a inversa existe…", font=font(24), fill=MUTED)
        if frame_no >= 35:
            draw.text((86, 442), "Gauss-Jordan exato, em frações.", font=font(24), fill=MUTED)
        frames.append(img)
    frames[0].save(
        ASSETS / "demo.gif", save_all=True, append_images=frames[1:],
        duration=95, loop=0, optimize=True,
    )


if __name__ == "__main__":
    save_logo()
    save_banner()
    save_screenshot_web()
    save_screenshot_cli()
    save_screenshot_graph()
    save_demo_gif()
    print(f"Assets gerados em {ASSETS}")
