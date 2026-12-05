# -*- coding: utf-8 -*-
"""ساخت آیکون و لوگوی اسپلش دنگی از یک تصویر مرجع کامل.

ورودی: assets/icon/icon_source.png (تصویر مربعی لوگو، مثل آیکونی که طراحی شده)
خروجی‌ها:
  assets/icon/icon.png             آیکون ۱۰۲۴ با گوشه‌های شفاف
  assets/icon/icon_foreground.png  لایه‌ی جلویی آیکون آداپتیو (۸۲٪ کادر، شفاف)
  assets/icon/icon_background.png  پس‌زمینه‌ی آیکون آداپتیو (بنفش ثابت)
  assets/icon/splash_logo.png      لوگوی اسپلش ۸۰٪ کادر
  assets/icon/splash_logo_android12.png  نسخه‌ی اندروید ۱۲ (۵۸٪ کادر)

اجرا: python tool/make_icons.py
"""
from collections import deque
from pathlib import Path
import shutil

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ICONS = ROOT / "assets" / "icon"
SOURCE = ICONS / "icon_source.png"
SIZE = 1024
WHITE_THRESHOLD = 242
# بنفش تیره‌ی برند؛ پس‌زمینه‌ی آیکون آداپتیو و اسپلش یکدست می‌ماند
BACKGROUND = (0x2C, 0x01, 0x62)
# نسبت کادر لایه‌ی جلویی آیکون آداپتیو (بیشتر از این، حلقه‌ی طلایی زیر ماسک لانچر بریده می‌شود)
FOREGROUND_RATIO = 0.72


def remove_white_background(image: Image.Image) -> Image.Image:
    """سفیدی متصل به لبه را شفاف می‌کند و شفافیت موجود تصویر را نگه می‌دارد."""
    image = image.convert("RGBA")
    width, height = image.size
    pixels = image.load()
    alpha = image.getchannel("A").copy()
    alpha_pixels = alpha.load()
    visited = bytearray(width * height)
    queue = deque()

    for x in range(width):
        queue.append((x, 0))
        queue.append((x, height - 1))
    for y in range(height):
        queue.append((0, y))
        queue.append((width - 1, y))

    def is_white(pixel) -> bool:
        red, green, blue = pixel[0], pixel[1], pixel[2]
        return (
            red >= WHITE_THRESHOLD
            and green >= WHITE_THRESHOLD
            and blue >= WHITE_THRESHOLD
        )

    while queue:
        x, y = queue.popleft()
        if x < 0 or y < 0 or x >= width or y >= height:
            continue
        index = y * width + x
        if visited[index]:
            continue
        visited[index] = 1
        if not is_white(pixels[x, y]):
            continue
        alpha_pixels[x, y] = 0
        queue.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))

    image.putalpha(alpha)
    return image


def square_crop(image: Image.Image) -> Image.Image:
    # کادر بر اساس کانال آلفا محاسبه می‌شود تا پیکسل‌های شفاف نادیده گرفته شوند
    box = image.getchannel("A").getbbox()
    if box is None:
        raise SystemExit("تصویر ورودی خالی است؛ assets/icon/icon_source.png را بررسی کن")
    image = image.crop(box)
    width, height = image.size
    side = max(width, height)
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(image, ((side - width) // 2, (side - height) // 2), image)
    return canvas


def paste_scaled(canvas: Image.Image, art: Image.Image, ratio: float) -> None:
    target = int(canvas.width * ratio)
    scaled = art.resize((target, target), Image.LANCZOS)
    canvas.paste(scaled, ((canvas.width - target) // 2, (canvas.height - target) // 2), scaled)


def main() -> None:
    if not SOURCE.exists():
        raise SystemExit(
            f"تصویر مرجع پیدا نشد: {SOURCE}\n"
            "لوگوی جدید را با نام icon_source.png داخل assets/icon بگذار و دوباره اجرا کن."
        )

    if (ICONS / "icon.png").exists():
        shutil.copy2(ICONS / "icon.png", ICONS / "icon_previous.png")

    art = square_crop(remove_white_background(Image.open(SOURCE)))
    art = art.resize((SIZE, SIZE), Image.LANCZOS)

    icon = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    icon.paste(art, (0, 0), art)
    icon.save(ICONS / "icon.png")

    foreground = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    paste_scaled(foreground, art, FOREGROUND_RATIO)
    foreground.save(ICONS / "icon_foreground.png")

    background = Image.new("RGBA", (SIZE, SIZE), (*BACKGROUND, 255))
    background.save(ICONS / "icon_background.png")

    splash = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    paste_scaled(splash, art, 0.80)
    splash.save(ICONS / "splash_logo.png")

    splash12 = Image.new("RGBA", (960, 960), (0, 0, 0, 0))
    paste_scaled(splash12, art, 0.58)
    splash12.save(ICONS / "splash_logo_android12.png")

    # پیام انگلیسی است تا در کنسول ویندوز (cp1252) خطای یونیکد ندهد
    print(
        "Icons generated. Background: "
        f"#{BACKGROUND[0]:02X}{BACKGROUND[1]:02X}{BACKGROUND[2]:02X}"
    )


if __name__ == "__main__":
    main()
