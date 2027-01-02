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

def curve(a, c, b, n=12):
    """Points of a quadratic curve from a to b with control point c."""
    return [((1 - t) ** 2 * a[0] + 2 * t * (1 - t) * c[0] + t * t * b[0],
             (1 - t) ** 2 * a[1] + 2 * t * (1 - t) * c[1] + t * t * b[1]) for t in (i / n for i in range(n + 1))]

# Open book: left page, and the right page as its mirror image.
LEFT = curve((0.5, 0.385), (0.41, 0.315), (0.285, 0.34)) + curve((0.285, 0.665), (0.41, 0.645), (0.5, 0.71))
RIGHT = [(1 - x, y) for x, y in LEFT]
TICK = [((0.385, 0.525), (0.475, 0.61)), ((0.475, 0.61), (0.64, 0.43))]

def near(x, y, a, b, w):
    dx, dy = b[0] - a[0], b[1] - a[1]
    t = max(0, min(1, ((x - a[0]) * dx + (y - a[1]) * dy) / (dx * dx + dy * dy)))
    return (x - a[0] - t * dx) ** 2 + (y - a[1] - t * dy) ** 2 < w * w

def color_at(u, v, full=False):
    # u,v in [0,1]; returns RGBA. full: no rounded corners (Play store icon).
    r = 0.18
    dx = max(r - u, 0, u - (1 - r)); dy = max(r - v, 0, v - (1 - r))
    if not full and dx * dx + dy * dy > r * r:
        return (0, 0, 0, 0)
    col = BLUE
    if (u - 0.5) ** 2 + (v - 0.5) ** 2 < 0.38 ** 2:
        col = GOLD
        if abs(u - 0.5) > 0.01 and (in_poly(u, v, LEFT) or in_poly(u, v, RIGHT)):
            col = BLUE
        if any(near(u, v, a, b, 0.036) for a, b in TICK):
            col = WHITE
    return col + (255,)

def render(size, ss=4, full=False):
    rows = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            acc = [0, 0, 0, 0]
            for sy in range(ss):
                for sx in range(ss):
                    c = color_at((x + (sx + .5) / ss) / size, (y + (sy + .5) / ss) / size, full)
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
    f.write(render(512, 2, full=True))
