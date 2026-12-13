import sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
src = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(int)
boxes = {
 "icon_eggs": (1170,420,1245,490), "icon_pets": (1258,420,1336,490), "icon_shop": (1350,420,1424,490),
 "icon_bag": (1440,420,1516,490), "icon_upgrade": (1168,514,1248,578), "icon_daily": (1348,514,1426,578),
 "egg_rain": (25,420,140,552), "egg_snow": (155,420,272,552), "egg_sun": (285,420,405,552), "egg_thunder": (418,420,535,552),
 "pet_rain": (595,415,715,548), "pet_snow": (725,412,845,548), "pet_sun": (855,408,980,548), "pet_thunder": (990,408,1110,548),
 "cloud_rain": (22,652,158,765), "cloud_snow": (165,652,300,765), "cloud_sun": (305,642,445,740), "cloud_thunder": (450,652,580,775),
 "coin": (1055,662,1145,745), "sparkle": (1140,862,1235,960),
}
CELL, PAD, cols = 128, 6, 8
names = list(boxes); rows = (len(names)+cols-1)//cols
atlas = Image.new("RGBA", (cols*CELL, rows*CELL), (0,0,0,0))
for i, name in enumerate(names):
    x0,y0,x1,y1 = boxes[name]
    a = src[y0:y1, x0:x1]
    h, w, _ = a.shape
    # background = colour at the edges (median)
    edge = np.concatenate([a[0], a[-1], a[:,0], a[:,-1]])
    bg = np.median(edge, axis=0)
    dist = np.abs(a - bg).sum(axis=2)
    tile = name.startswith("icon_")
    thr = 14 if ("snow" in name) else 40
    mask = dist > thr
    if tile:
        # icon tiles sit on a light bluish square: also drop light bluish pixels joined to the edge
        light = (a.min(axis=2) > 205) & (a[:,:,2] >= a[:,:,0] - 5)
        lab, _ = nd.label(light)
        edge_labels = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:,0], lab[:,-1]]))) - {0}
        mask &= ~np.isin(lab, list(edge_labels))
    mask = nd.binary_closing(mask, iterations=2)
    mask = nd.binary_fill_holes(mask)
    lab, n = nd.label(mask)
    keep = np.zeros_like(mask)
    for k in range(1, n+1):
        comp = lab == k
        ys, xs = np.where(comp)
        if comp.sum() < 30 or (ys.max()-ys.min()) < 4 or (xs.max()-xs.min()) < 4:
            continue
        keep |= comp
    alpha = nd.gaussian_filter(keep.astype(float), 0.7)
    rgba = np.dstack([a, (np.clip(alpha,0,1)*255)]).astype(np.uint8)
    im = Image.fromarray(rgba, "RGBA")
    im = im.crop(im.getbbox())
    s = (CELL-2*PAD) / max(im.size)
    im = im.resize((max(1,round(im.size[0]*s)), max(1,round(im.size[1]*s))), Image.LANCZOS)
    cx, cy = (i%cols)*CELL, (i//cols)*CELL
    atlas.paste(im, (cx + (CELL-im.size[0])//2, cy + (CELL-im.size[1])//2), im)
atlas.save(sys.argv[2])
prev = Image.new("RGBA", atlas.size, (40,36,64,255)); prev.alpha_composite(atlas); prev.save("preview.png")
print(names)
