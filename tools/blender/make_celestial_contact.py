from pathlib import Path
from PIL import Image, ImageDraw

root = Path('build/blender/celestial-v2')
out = Path('docs/art/renders')
out.mkdir(parents=True, exist_ok=True)
views = ['front', 'back', 'left', 'right', 'top', 'bottom', 'q']
sheet = Image.new('RGB', (760, 1230), (8, 8, 24))
draw = ImageDraw.Draw(sheet)
for i, view in enumerate(views):
    image = Image.open(root / f'celestial_dragon_{view}.jpg').convert('RGB')
    image = image.resize((360, 360), Image.Resampling.LANCZOS)
    x = (i % 2) * 380
    y = (i // 2) * 410
    sheet.paste(image, (x + 10, y + 10))
    draw.text((x + 14, y + 378), view.upper(), fill=(235, 235, 245))
sheet.save(out / 'celestial-dragon-v2-contact-sheet.jpg', quality=94)
