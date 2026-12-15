"""Soft glow on bright pixels (preview only): python3 tools/blender/bloom.py in.png out.jpg [strength]"""
import sys
from PIL import Image, ImageChops, ImageFilter
im = Image.open(sys.argv[1]).convert("RGB")
k = float(sys.argv[3]) if len(sys.argv) > 3 else 0.7
small = im.resize((im.width // 4, im.height // 4))
bright = small.point(lambda v: max(0, v - 185) * 3)
glow = bright.filter(ImageFilter.GaussianBlur(6)).resize(im.size, Image.BILINEAR)
glow = glow.point(lambda v: int(v * k))
ImageChops.add(im, glow).save(sys.argv[2], quality=90)
