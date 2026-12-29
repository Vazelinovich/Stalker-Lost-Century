from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import json, re

GAME = Path(r"D:\Stalker\Games\CallOfPripyat_OGSR_3.615")
GAMEDATA = GAME / "gamedata"
OUT_DDS = GAMEDATA / "textures" / "ui" / "ui_global_map_all.dds"
REPO = Path(r"D:\Stalker\Stalker-Lost-Century")
LAYOUT_JSON = REPO / "tools" / "pda_map_layout.json"
PREVIEW = REPO / "docs" / "pda_atlas_preview.png"

# порядок строк: ТЧ занимает 3 ряда, ЧН — 2 ряда, ЗП — 1 ряд.
LEVELS = [
    # Shadow of Chernobyl
    ("l01_escape", "Кордон (ТЧ)", "soc"),
    ("l02_garbage", "Свалка (ТЧ)", "soc"),
    ("l03_agroprom", "Агропром (ТЧ)", "soc"),
    ("l03u_agr_underground", "Подземелья Агропрома", "soc"),
    ("l04_darkvalley", "Тёмная долина (ТЧ)", "soc"),
    ("l04u_labx18", "Лаборатория X-18", "soc"),
    ("l05_bar", "Бар «100 рентген»", "soc"),
    ("l06_rostok", "Росток", "soc"),
    ("l07_military", "Армейские склады", "soc"),
    ("l08_yantar", "Янтарь (ТЧ)", "soc"),
    ("l08u_brainlab", "Лаборатория X-16", "soc"),
    ("l10_radar", "Радар", "soc"),
    ("l10u_bunker", "Бункер Радара", "soc"),
    ("l11_pripyat", "Припять (ТЧ)", "soc"),
    ("l12_stancia", "ЧАЭС — станция", "soc"),
    ("l12_stancia_2", "ЧАЭС — саркофаг", "soc"),
    ("l12u_control_monolith", "Управление Монолитом", "soc"),
    ("l12u_sarcofag", "Саркофаг (ТЧ)", "soc"),
    # Clear Sky
    ("marsh", "Болота (ЧН)", "cs"),
    ("escape", "Кордон (ЧН)", "cs"),
    ("garbage", "Свалка (ЧН)", "cs"),
    ("agroprom", "Агропром (ЧН)", "cs"),
    ("agroprom_underground", "Подземелья Агропрома (ЧН)", "cs"),
    ("darkvalley", "Тёмная долина (ЧН)", "cs"),
    ("yantar", "Янтарь (ЧН)", "cs"),
    ("military", "Военные склады (ЧН)", "cs"),
    ("red_forest", "Красный лес", "cs"),
    ("limansk", "Лиманск", "cs"),
    ("hospital", "Госпиталь", "cs"),
    ("stancia_2", "ЧАЭС (ЧН)", "cs"),
    # Call of Pripyat
    ("zaton", "Затон", "cop"),
    ("jupiter", "Юпитер", "cop"),
    ("jupiter_underground", "Подземелья Юпитера", "cop"),
    ("pripyat", "Припять (ЗП)", "cop"),
    ("labx8", "Лаборатория X-8", "cop"),
]

COLORS = {"soc": (214, 170, 88), "cs": (92, 168, 222), "cop": (112, 200, 138)}
TAGS = {"soc": "ТЧ", "cs": "ЧН", "cop": "ЗП"}

CELL = 512
COLS, ROWS = 6, 6
W, H = CELL * COLS, CELL * ROWS
FONT_BOLD = r"C:\Windows\Fonts\arialbd.ttf"
FONT_REG = r"C:\Windows\Fonts\arial.ttf"

def read_cp1251(path):
    return Path(path).read_text(encoding="cp1251", errors="ignore")

def parse_level_ltx(name):
    p = GAMEDATA / "levels" / name / "level.ltx"
    txt = read_cp1251(p)
    m_sec = re.search(r"(?ms)^\s*\[level_map\]\s*(.*?)(?=^\s*\[|\Z)", txt)
    if not m_sec:
        return None, None
    body = m_sec.group(1)
    tex = re.search(r"(?m)^\s*texture\s*=\s*([^\r\n;]+)", body)
    bounds = re.search(r"(?m)^\s*bound_rect\s*=\s*([^\r\n;]+)", body)
    if not tex or not bounds:
        return None, None
    nums = [float(x.strip()) for x in bounds.group(1).split(",")]
    return tex.group(1).strip(), (nums[0], nums[1], nums[2], nums[3])

canvas = Image.new("RGBA", (W, H), (10, 15, 17, 255))
draw = ImageDraw.Draw(canvas, "RGBA")
layout = {}

for idx, (name, title, game) in enumerate(LEVELS):
    row, col = divmod(idx, COLS)
    cell_x, cell_y = col * CELL, row * CELL

    tex_name, bounds = parse_level_ltx(name)
    if not tex_name or not bounds:
        # fallback: use placeholder if something missing
        tex_name = r"map\map_stub_no_map"
        bounds = (0.0, 0.0, 100.0, 100.0)
    tex_rel = tex_name.replace("\\", "/")
    tex_path = GAMEDATA / "textures" / (tex_rel + ".dds")
    if not tex_path.exists():
        tex_path = GAMEDATA / "textures" / "map" / "map_stub_no_map.dds"
    x1b, y1b, x2b, y2b = bounds
    bw, bh = abs(x2b - x1b), abs(y2b - y1b)
    aspect = bw / bh if bh else 1.0

    # область под саму мини-карту внутри ячейки; снизу оставляем полоску подписи
    area_w, area_h = CELL - 10, CELL - 54
    if aspect >= area_w / area_h:
        tw = float(area_w)
        th = tw / aspect
    else:
        th = float(area_h)
        tw = th * aspect

    tx = cell_x + (CELL - tw) / 2.0
    ty = cell_y + 4 + (area_h - th) / 2.0

    img = Image.open(tex_path).convert("RGBA").resize((max(1, round(tw)), max(1, round(th))), Image.Resampling.LANCZOS)
    canvas.alpha_composite(img, (round(tx), round(ty)))

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer, "RGBA")
    # фоновая плашка-подпись внизу ячейки
    band_y = cell_y + CELL - 46
    d.rectangle((cell_x + 4, band_y, cell_x + CELL - 4, cell_y + CELL - 4), fill=(8, 13, 15, 232))
    # цветная полоска игры
    d.rectangle((cell_x + 4, band_y, cell_x + 10, cell_y + CELL - 4), fill=COLORS[game] + (255,))

    text = f"{TAGS[game]} · {title}"
    size = 21
    while size > 13:
        f = ImageFont.truetype(FONT_BOLD, size)
        if f.getlength(text) <= CELL - 34:
            break
        size -= 1
    d.text((cell_x + 18, band_y + 10), text, font=f, fill=(242, 238, 222, 255))
    canvas.alpha_composite(layer)

    layout[name] = {
        "title": title,
        "game": game,
        "row": row,
        "col": col,
        "texture": tex_name,
        "global_rect": [round(tx, 2), round(ty, 2), round(tx + tw, 2), round(ty + th, 2)],
    }

# Легенда в пустой ячейке (6-й ряд, 6-й столбец)
lx, ly = 5 * CELL, 5 * CELL
d = ImageDraw.Draw(canvas, "RGBA")
d.rectangle((lx + 4, ly + 4, lx + CELL - 4, ly + CELL - 4), fill=(12, 18, 20, 240), outline=(80, 78, 62, 255), width=2)
f_title = ImageFont.truetype(FONT_BOLD, 28)
f_txt = ImageFont.truetype(FONT_REG, 20)
f_tag = ImageFont.truetype(FONT_BOLD, 24)
d.text((lx + 30, ly + 30), "ЕДИНАЯ КАРТА ЗОНЫ", font=f_title, fill=(236, 224, 190, 255))
d.text((lx + 30, ly + 72), "Трилогия S.T.A.L.K.E.R.", font=f_txt, fill=(188, 192, 188, 255))
rows_leg = [("soc", "ТЧ — Тень Чернобыля", "18 локаций"), ("cs", "ЧН — Чистое Небо", "12 локаций"), ("cop", "ЗП — Зов Припяти", "5 локаций")]
yy = ly + 128
for key, label, cnt in rows_leg:
    d.rectangle((lx + 30, yy + 2, lx + 44, yy + 34), fill=COLORS[key] + (255,))
    d.text((lx + 56, yy), label, font=f_tag, fill=(236, 236, 228, 255))
    d.text((lx + 56, yy + 30), cnt, font=f_txt, fill=(165, 172, 172, 255))
    yy += 84
d.text((lx + 30, yy + 8), "Подсветка маркеров: как в ЗП —", font=f_txt, fill=(210, 205, 185, 255))
d.text((lx + 30, yy + 36), "текущая локация, квесты, переходы,", font=f_txt, fill=(210, 205, 185, 255))
d.text((lx + 30, yy + 64), "тайники после наводки.", font=f_txt, fill=(210, 205, 185, 255))

# Тонкие разделители между ячейками
d = ImageDraw.Draw(canvas, "RGBA")
for c in range(1, COLS):
    d.line((c * CELL, 0, c * CELL, H), fill=(42, 46, 44, 255), width=2)
for r in range(1, ROWS):
    d.line((0, r * CELL, W, r * CELL), fill=(42, 46, 44, 255), width=2)

canvas.convert("RGBA").save(OUT_DDS, format="DDS")
preview = canvas.convert("RGB")
preview.thumbnail((1200, 1200), Image.Resampling.LANCZOS)
preview.save(PREVIEW, format="PNG")
PREVIEW.parent.mkdir(parents=True, exist_ok=True)
LAYOUT_JSON.write_text(json.dumps({"width": W, "height": H, "cell": CELL, "levels": layout}, ensure_ascii=False, indent=2), encoding="utf-8")
print(f"Built unified atlas {W}x{H}, levels={len(layout)}, dds={OUT_DDS.stat().st_size} bytes")
