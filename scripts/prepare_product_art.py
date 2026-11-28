"""Normalize approved PP-MON-004 sources without altering original pixels/files."""
from pathlib import Path
import hashlib
import json
from PIL import Image

root = Path(__file__).resolve().parents[1]
destination = root / "assets" / "uploads"
destination.mkdir(exist_ok=True)
manifest = {}
sources = sorted((root / "assets/monetization").glob("*.png")) + [root / "assets/badges/Welcome.png"]
for source in sources:
    key = source.stem.replace(",", "")
    image = Image.open(source).convert("RGBA")
    bounds = image.getchannel("A").getbbox()
    if not bounds:
        raise ValueError(f"Empty artwork: {source}")
    subject = image.crop(bounds)
    subject.thumbnail((448, 448), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    canvas.alpha_composite(subject, ((512-subject.width)//2, (512-subject.height)//2))
    target = destination / f"{key}.png"
    canvas.save(target, optimize=True)
    manifest[key] = {"source": str(source.relative_to(root)).replace("\\", "/"),
        "sourceSha256": hashlib.sha256(source.read_bytes()).hexdigest(),
        "sourceBounds": bounds, "upload": str(target.relative_to(root)).replace("\\", "/"),
        "uploadSha256": hashlib.sha256(target.read_bytes()).hexdigest(),
        "size": [512, 512], "padding": 32}
(destination / "manifest.json").write_text(json.dumps(manifest, indent=2)+"\n", encoding="utf-8")
print(f"Prepared {len(manifest)} transparent upload copies; originals unchanged.")
