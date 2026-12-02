"""Extend the existing Coil/VIP vector marks; no changes to the official sheet.

Flat supporting symbols replace glossy product art where the sheet has no match.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import math

root = Path(__file__).resolve().parents[1] / "assets" / "cartoon-products"
root.mkdir(exist_ok=True)
ink = "#41253d"
for name, color in {"SpeedCoil": "#ffd976", "JumpCoil": "#9eddfa", "DualCoil": "#cbb5ee"}.items():
    im = Image.new("RGBA", (1024, 1024))
    d = ImageDraw.Draw(im)
    points = []
    for i in range(721):
        t = i / 720
        angle = t * math.pi * 8
        points.append((512 + math.cos(angle) * 265, 145 + t * 690 + math.sin(angle) * 53))
    d.line(points, fill=ink, width=68, joint="curve")
    d.line(points, fill=color, width=34, joint="curve")
    for x, y in (points[0], points[-1]):
        d.ellipse((x-34, y-34, x+34, y+34), fill=ink)
        d.ellipse((x-17, y-17, x+17, y+17), fill=color)
    im.resize((512, 512), Image.Resampling.LANCZOS).save(root / f"{name}.png")

im = Image.new("RGBA", (1024, 1024))
d = ImageDraw.Draw(im)
points = [(150, 300), (340, 455), (512, 185), (684, 455), (874, 300), (790, 750), (234, 750), (150, 300)]
d.polygon(points, fill="#ffdc80")
d.line(points, fill=ink, width=42, joint="curve")
d.rounded_rectangle((228, 700, 796, 820), radius=40, fill="#cbb5ee", outline=ink, width=36)
d.ellipse((466, 480, 558, 572), fill="#f598bf", outline=ink, width=20)
im.resize((512, 512), Image.Resampling.LANCZOS).save(root / "VIPEmblem.png")
print("Prepared four flat supporting product symbols from vector paths.")
