import struct, zlib, sys, os

BLUE = (0x0B, 0x3A, 0x8C)
GOLD = (0xF6, 0xB9, 0x1A)
WHITE = (255, 255, 255)

def in_poly(x, y, pts):
    c = False
    n = len(pts)
    for i in range(n):
        x1, y1 = pts[i]; x2, y2 = pts[(i + 1) % n]
        if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:
            c = not c
    return c

def color_at(u, v):
    # u,v in [0,1]; returns RGBA
    # rounded square background
    r = 0.18
    dx = max(r - u, 0, u - (1 - r)); dy = max(r - v, 0, v - (1 - r))
    if dx * dx + dy * dy > r * r:
        return (0, 0, 0, 0)
    col = BLUE
    # gold badge
    if (u - 0.5) ** 2 + (v - 0.5) ** 2 < 0.36 ** 2:
        col = GOLD
    # mortarboard top (diamond)
    if in_poly(u, v, [(0.5, 0.30), (0.78, 0.44), (0.5, 0.58), (0.22, 0.44)]):
        col = BLUE
    # cap base
    elif in_poly(u, v, [(0.34, 0.52), (0.5, 0.60), (0.66, 0.52), (0.66, 0.66), (0.5, 0.72), (0.34, 0.66)]):
        col = BLUE
    # tassel
    if 0.735 < u < 0.755 and 0.44 < v < 0.64:
        col = WHITE
    if (u - 0.745) ** 2 + (v - 0.66) ** 2 < 0.03 ** 2:
        col = WHITE
    return col + (255,)

def render(size, ss=4):
    rows = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            acc = [0, 0, 0, 0]
            for sy in range(ss):
                for sx in range(ss):
                    c = color_at((x + (sx + .5) / ss) / size, (y + (sy + .5) / ss) / size)
                    a = c[3]
                    acc[0] += c[0] * a; acc[1] += c[1] * a; acc[2] += c[2] * a; acc[3] += a
            n = ss * ss
            a = acc[3]
            row += bytes([acc[0] // a if a else 0, acc[1] // a if a else 0, acc[2] // a if a else 0, a // n])
        rows.append(bytes(row))
    raw = b"".join(rows)
    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))

res = sys.argv[1]
for d, s in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
    with open(os.path.join(res, f"mipmap-{d}", "ic_launcher.png"), "wb") as f:
        f.write(render(s))
with open(os.path.join(sys.argv[2], "preview.png"), "wb") as f:
    f.write(render(512, 2))
