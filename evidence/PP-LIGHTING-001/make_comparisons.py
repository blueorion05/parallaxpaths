from pathlib import Path
from PIL import Image, ImageDraw

root = Path(__file__).parent
for quality in ('low', 'high'):
    canvas = Image.new('RGB', (960, 2076), '#232632')
    draw = ImageDraw.Draw(canvas)
    for row, level in enumerate((0, 1, 2, 3, 5, 9)):
        for col, phase in enumerate(('before', 'after')):
            name = f'{phase}-{level}-normal-{quality}.jpg'
            file = root / name
            if file.exists():
                thumb = Image.open(file).resize((480, 318))
                canvas.paste(thumb, (col * 480, row * 346 + 28))
            draw.text((col * 480 + 12, row * 346 + 8), f'{phase} | {"Nexus" if level == 0 else "Level " + str(level)} | {quality}', fill='white')
    canvas.save(root / f'comparison-{quality}.jpg', quality=92)
    for level in (0, 1, 2, 3, 5, 9):
        canvas = Image.new('RGB', (1440, 346), '#232632')
        draw = ImageDraw.Draw(canvas)
        for col, orientation in enumerate(('normal', 'sideways', 'inverted')):
            file = root / f'after-{level}-{orientation}-{quality}.jpg'
            if file.exists():
                canvas.paste(Image.open(file).resize((480, 318)), (col * 480, 28))
            draw.text((col * 480 + 12, 8), f'{orientation} | {quality}', fill='white')
        canvas.save(root / f'gravity-{level}-{quality}.jpg', quality=92)
