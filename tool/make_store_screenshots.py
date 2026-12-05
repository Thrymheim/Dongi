"""ساخت اسکرین‌شات‌های آماده‌ی آپلود در مایکت: بوم دقیق ۹:۱۶ (۱۰۸۰×۱۹۲۰).

ورودی‌ها اسکرین‌شات‌های خام گوشی هستند. چون نسبت آن‌ها کمی بلندتر از ۹:۱۶ است،
تصویر تا ارتفاع بوم بزرگ می‌شود و دو طرف با تکرار ستون لبه‌ی تصویر پر می‌شود؛
این کار پدینگ را با پس‌زمینه‌ی خودِ اسکرین‌شات یکدست نگه می‌دارد و محتوای UI
هیچ‌وقت بریده نمی‌شود.

اجرا:  python tool/make_store_screenshots.py
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "store" / "screenshots"
CANVAS_W, CANVAS_H = 1080, 1920  # نسبت دقیق ۹:۱۶

# ترتیب نمایش در صفحه‌ی فروشگاه: خانه → نفرات → چرخ → نتیجه → کارت نتیجه
SCREENSHOTS = [
    ("87099bf97e6509ee6c8560e6aa7c5306a9713c94af1368aace3836aabd784048", "01-home"),
    ("f515f9704d7398a1ec5f90b03f15c7036bc15d8c88dfefc2b112e4b3fcca9d82", "02-players"),
    ("acad8d3d403a4acf249a33db5dcada3376c8405f4915603d1e44e0aecfbb1cc7", "03-wheel"),
    ("0b24afe6cacd7c77879c90ee1619325d9fef388ca3a108f2ae73cf6770e35c6d", "04-result"),
    ("933642f847143b74a6583ab91717a5bb299dff4f419bf9374a9a153bc8e8e50c", "05-share-card"),
]


def fill_with_edge_columns(canvas: Image.Image, image: Image.Image, left: int, top: int) -> None:
    """تصویر را وسط بوم می‌گذارد و نوارهای خالی دو طرف را با تکرار ستون لبه پر می‌کند."""
    width, height = image.size
    if left:
        left_strip = image.crop((0, 0, 1, height)).resize((left, height), Image.LANCZOS)
        right_strip = image.crop((width - 1, 0, width, height)).resize((left, height), Image.LANCZOS)
        canvas.paste(left_strip, (0, top))
        canvas.paste(right_strip, (left + width, top))
    canvas.paste(image, (left, top))


def build(source: Path, name: str) -> Path:
    image = Image.open(source).convert("RGB")
    scale = CANVAS_H / image.height
    new_w = min(CANVAS_W, round(image.width * scale))
    new_h = CANVAS_H if new_w < CANVAS_W else round(image.height * (CANVAS_W / image.width))
    image = image.resize((new_w, new_h), Image.LANCZOS)

    canvas = Image.new("RGB", (CANVAS_W, CANVAS_H), image.getpixel((0, 0)))
    fill_with_edge_columns(canvas, image, (CANVAS_W - new_w) // 2, (CANVAS_H - new_h) // 2)

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    target = OUT_DIR / f"{name}.png"
    canvas.save(target, "PNG", optimize=True)
    return target


def main() -> None:
    for stem, name in SCREENSHOTS:
        source = ROOT / ".cloud-attachments" / f"{stem}.webp"
        if not source.exists():
            print(f"skip (missing): {source.name}")
            continue
        target = build(source, name)
        size_kb = target.stat().st_size / 1024
        with Image.open(target) as out:
            w, h = out.size
        print(f"{target.relative_to(ROOT)}  {w}x{h}  ratio={w / h:.4f}  {size_kb:.0f} KB")


if __name__ == "__main__":
    main()
