"""Generate original, patient-free dental illustrations for the clinic catalog."""
from math import sin, cos, pi
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).parent / 'assets' / 'images'
W, H = 1200, 675
ART = {
    'laser_whitening': ('#0a5866', '#76dfe0', 'sparkle'),
    'clear_aligners': ('#203e61', '#a1dee8', 'aligner'),
    'digital_implants': ('#183e54', '#7dcfc8', 'implant'),
    'root_canal': ('#39466b', '#b3d4e4', 'roots'),
    'veneers_smile_design': ('#4f466d', '#e9c2be', 'smile'),
    'cosmetic_fillings': ('#285968', '#badfce', 'fill'),
}

def star(draw, x, y, r, fill):
    pts = [(x + cos(-pi/2+i*pi/4)*(r if i%2 == 0 else r*.24),
            y + sin(-pi/2+i*pi/4)*(r if i%2 == 0 else r*.24)) for i in range(8)]
    draw.polygon(pts, fill=fill)

def tooth(draw, x, y, scale=1, fill='#f8ffff'):
    points = [(-100,-104),(-65,-135),(-24,-139),(0,-126),(24,-139),(65,-135),
              (100,-104),(116,-55),(106,5),(82,63),(67,122),(47,153),(30,151),
              (15,119),(5,73),(-5,73),(-15,119),(-30,151),(-47,153),(-67,122),
              (-82,63),(-106,5),(-116,-55)]
    p = [(int(x+a*scale), int(y+b*scale)) for a,b in points]
    draw.polygon(p, fill=fill)
    draw.line(p+[p[0]], fill='#b6e9e6', width=max(2,int(5*scale)), joint='curve')
    draw.arc((x-73*scale,y-110*scale,x+20*scale,y-20*scale), 200, 290, fill='#ffffff', width=max(2,int(8*scale)))

for slug, (dark, light, kind) in ART.items():
    image = Image.new('RGB',(W,H)); pixels = image.load()
    a = tuple(bytes.fromhex(dark[1:])); b = tuple(bytes.fromhex(light[1:]))
    for y in range(H):
        for x in range(W):
            t = min(1, .12 + .68*x/W + .20*y/H)
            pixels[x,y] = tuple(int(a[i]*(1-t)+b[i]*t) for i in range(3))
    draw = ImageDraw.Draw(image, 'RGBA')
    draw.ellipse((600,-200,1400,600), fill=(255,255,255,25))
    draw.ellipse((-210,310,480,1000), fill=(6,34,48,50))
    draw.rounded_rectangle((235,78,965,598), radius=54, fill=(245,255,255,28), outline=(255,255,255,70), width=3)
    draw.ellipse((391,113,809,531), fill=(10,41,55,36))
    if kind == 'smile':
        for i in range(5): tooth(draw, 395+i*102, 333+abs(i-2)*12, .40)
        draw.arc((310,230,900,535), 18, 160, fill=(255,255,255,160), width=8)
    else:
        tooth(draw,600,309,1.05)
    if kind == 'sparkle':
        for x,y,r in [(455,185,32),(765,213,46),(742,412,24),(468,420,18)]: star(draw,x,y,r,(255,255,255,240))
    if kind == 'aligner':
        draw.arc((449,212,751,402), 8, 172, fill=(122,225,235,245), width=18)
        draw.arc((461,227,739,387), 8, 172, fill=(255,255,255,180), width=4)
    if kind == 'implant':
        draw.rounded_rectangle((552,431,648,540), radius=15, fill=(184,210,220,255))
        for y in range(446,530,16): draw.line((553,y,647,y-8), fill=(64,117,132,255), width=5)
    if kind == 'roots':
        draw.line((600,335,579,423,571,455), fill=(44,172,175,255), width=9)
        draw.line((600,335,621,423,629,455), fill=(44,172,175,255), width=9)
    if kind == 'fill':
        draw.ellipse((565,215,635,265), fill=(107,215,209,255), outline=(255,255,255,220), width=4)
        star(draw,720,250,27,(255,255,255,220))
    image.save(ROOT / f'service_{slug}.jpg', quality=88, optimize=True)
