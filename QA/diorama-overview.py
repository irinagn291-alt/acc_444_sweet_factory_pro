"""Compose the requested overview from unmodified simulator screenshot captures."""

import json
from pathlib import Path
import shutil

from PIL import Image, ImageDraw, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parent / "diorama"
SCREENS = ROOT / "screens"
FONT = Path("/System/Library/Fonts/Supplemental")
CAPTURES = {
    "diorama-order-desk": ("01-order-desk", "Order ticket"),
    "diorama-live-parcels": ("02-live-line", "Batches on the line"),
    "contract-A-packer-bottleneck": ("03-bottleneck", "Packer bottleneck"),
    "diorama-reject-chute": ("04-reject-chute", "Reject chute"),
    "contract-B-shipped": ("05-shipped", "Zero-defect shipment"),
    "contract-compare-variants": ("06-blueprints", "Blueprints A and B"),
    "01-workshop": ("workshop", "Workshop"),
    "07-settings": ("settings", "Settings"),
    "brand-home-screen": ("home-screen", "Home Screen name"),
    "export-picker": ("export-picker", "Export filename"),
    "07b-notification-brand": ("notification-brand", "Notification permission"),
    "12-widget-gallery": ("widget-gallery", "Widget gallery"),
    "onboarding-1-mold": ("onboarding-1-mold", "Jelly mold"),
    "onboarding-2-rollers": ("onboarding-2-rollers", "Conveyor rollers"),
    "onboarding-3-ticket": ("onboarding-3-ticket", "First order"),
    "locale-german": ("locale-de-DE", "German order desk"),
    "locale-japanese": ("locale-ja-JP", "Japanese order desk"),
    "locale-fallback-en-US": ("locale-fallback-en-US", "US English fallback"),
    "onboarding-first-order-action": ("onboarding-first-order-action", "First action"),
}


def export(device, result):
    attachments = ROOT / f"{result}-attachments"
    manifest = json.loads((attachments / "manifest.json").read_text())
    for test in manifest:
        for shot in test["attachments"]:
            title = shot["suggestedHumanReadableName"]
            for prefix, (basename, _) in CAPTURES.items():
                if title.startswith(f"{prefix}_"):
                    shutil.copyfile(attachments / shot["exportedFileName"], SCREENS / f"{device}-{basename}.png")


def main():
    import sys

    phone, tablet = sys.argv[1:] or ("iPhone", "iPad")
    SCREENS.mkdir(exist_ok=True)
    export("iphone", phone)
    export("ipad", tablet)
    featured = list(CAPTURES.values())[:6]
    cell_width = 580
    cell_height = 790
    gutter = 42
    header = 130
    row_header = 70
    width = gutter * 2 + len(featured) * cell_width
    height = header + 2 * (row_header + cell_height) + gutter
    sheet = Image.new("RGB", (width, height), "#faf1e2")
    draw = ImageDraw.Draw(sheet)
    title = ImageFont.truetype(str(FONT / "Georgia Bold.ttf"), 58)
    heading = ImageFont.truetype(str(FONT / "Arial Bold.ttf"), 34)
    small = ImageFont.truetype(str(FONT / "Arial.ttf"), 30)
    ink = "#24383e"
    draw.text((gutter, 39), "Sweet Factory · Confectionery workshop", font=title, fill=ink)
    for row, (device, model) in enumerate((("iphone", "iPhone 18 Pro"), ("ipad", "iPad Pro 13″"))):
        top = header + row * (row_header + cell_height)
        draw.text((gutter, top + 8), model, font=heading, fill=ink)
        for column, (file, label) in enumerate(featured):
            capture = SCREENS / f"{device}-{file}.png"
            with Image.open(capture) as image:
                thumbnail = ImageOps.contain(image.convert("RGB"), (cell_width - 26, cell_height - 69), Image.Resampling.LANCZOS)
            left = gutter + column * cell_width
            y = top + row_header
            draw.rounded_rectangle((left, y, left + cell_width - 12, y + cell_height - 13), radius=16, fill="#ffffff")
            sheet.paste(thumbnail, (left + (cell_width - 12 - thumbnail.width) // 2, y + 9))
            draw.text((left + 17, y + cell_height - 52), label, font=small, fill=ink)
    sheet.save(ROOT / "overview.png", optimize=True)


if __name__ == "__main__":
    main()
