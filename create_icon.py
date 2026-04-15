"""
Deejos Construction App Icon Generator
Creates app_icon.png (1024x1024) and app_icon_foreground.png
using only Python standard library — no Pillow required.
"""

import struct, zlib, math, os

# ── Helpers ────────────────────────────────────────────────────────────────

def clamp(v): return max(0, min(255, int(v)))

def make_png(pixels, width, height):
    """Encode a list of (R,G,B,A) tuples into a PNG bytestring."""
    def chunk(tag, data):
        c = tag + data
        return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c) & 0xffffffff)

    raw = b''
    for y in range(height):
        row = b'\x00'
        for x in range(width):
            r, g, b, a = pixels[y * width + x]
            row += bytes([clamp(r), clamp(g), clamp(b), clamp(a)])
        raw += row

    ihdr = chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 6, 0, 0, 0))
    idat = chunk(b'IDAT', zlib.compress(raw, 6))
    iend = chunk(b'IEND', b'')
    return b'\x89PNG\r\n\x1a\n' + ihdr + idat + iend

def lerp(a, b, t): return a + (b - a) * t

def blend(bg, fg):
    """Alpha-composite fg over bg. Both are (r,g,b,a) 0-255."""
    fa = fg[3] / 255.0
    ba = bg[3] / 255.0
    oa = fa + ba * (1 - fa)
    if oa == 0: return (0, 0, 0, 0)
    r = (fg[0]*fa + bg[0]*ba*(1-fa)) / oa
    g = (fg[1]*fa + bg[1]*ba*(1-fa)) / oa
    b = (fg[2]*fa + bg[2]*ba*(1-fa)) / oa
    return (clamp(r), clamp(g), clamp(b), clamp(oa*255))

# ── Canvas ─────────────────────────────────────────────────────────────────

SIZE = 1024
pixels = [(0, 0, 0, 0)] * (SIZE * SIZE)

def px(x, y):
    return y * SIZE + x

def set_px(buf, x, y, color):
    if 0 <= x < SIZE and 0 <= y < SIZE:
        buf[px(x, y)] = blend(buf[px(x, y)], color)

def fill_rect(buf, x0, y0, x1, y1, color):
    for y in range(max(0,y0), min(SIZE,y1)):
        for x in range(max(0,x0), min(SIZE,x1)):
            buf[px(x,y)] = blend(buf[px(x,y)], color)

def fill_circle(buf, cx, cy, r, color):
    for y in range(max(0, cy-r), min(SIZE, cy+r+1)):
        for x in range(max(0, cx-r), min(SIZE, cx+r+1)):
            if (x-cx)**2 + (y-cy)**2 <= r*r:
                buf[px(x,y)] = blend(buf[px(x,y)], color)

def fill_rounded_rect(buf, x0, y0, x1, y1, r, color):
    # Fill body
    fill_rect(buf, x0+r, y0,   x1-r, y1,   color)
    fill_rect(buf, x0,   y0+r, x1,   y1-r, color)
    # Corners
    for cx, cy in [(x0+r, y0+r), (x1-r, y0+r), (x0+r, y1-r), (x1-r, y1-r)]:
        for y in range(max(0,cy-r), min(SIZE,cy+r+1)):
            for x in range(max(0,cx-r), min(SIZE,cx+r+1)):
                if (x-cx)**2 + (y-cy)**2 <= r*r:
                    buf[px(x,y)] = blend(buf[px(x,y)], color)

def fill_triangle(buf, pts, color):
    """Fill a triangle defined by 3 (x,y) points."""
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    min_y, max_y = max(0, min(ys)), min(SIZE-1, max(ys))
    for y in range(min_y, max_y+1):
        node_x = []
        j = 2
        for i in range(3):
            yi, yj = pts[i][1], pts[j][1]
            xi, xj = pts[i][0], pts[j][0]
            if (yi < y <= yj) or (yj < y <= yi):
                xint = xi + (y - yi) / (yj - yi) * (xj - xi)
                node_x.append(xint)
            j = i
        node_x.sort()
        for k in range(0, len(node_x)-1, 2):
            for x in range(max(0,int(node_x[k])), min(SIZE,int(node_x[k+1])+1)):
                buf[px(x,y)] = blend(buf[px(x,y)], color)

# ── Step 1 — Gradient background (orange top → dark orange bottom) ─────────

print("Drawing background gradient…")
for y in range(SIZE):
    t = y / SIZE
    r = clamp(lerp(255, 180, t))   # FF → B4
    g = clamp(lerp(107,  55, t))   # 6B → 37
    b = clamp(lerp( 53,  15, t))   # 35 → 0F
    for x in range(SIZE):
        pixels[px(x,y)] = (r, g, b, 255)

# ── Step 2 — Rounded mask (cut corners to rounded square) ─────────────────

print("Applying rounded corners…")
corner_r = 220
for y in range(SIZE):
    for x in range(SIZE):
        # Compute distance to nearest corner
        cx_near = corner_r if x < corner_r else (SIZE - corner_r if x > SIZE - corner_r else x)
        cy_near = corner_r if y < corner_r else (SIZE - corner_r if y > SIZE - corner_r else y)
        if cx_near != x or cy_near != y:
            dist = math.sqrt((x - cx_near)**2 + (y - cy_near)**2)
            if dist > corner_r:
                pixels[px(x,y)] = (0, 0, 0, 0)

# ── Step 3 — Grid overlay ──────────────────────────────────────────────────

print("Drawing grid overlay…")
for i in range(0, SIZE, 64):
    for y in range(SIZE):
        c = pixels[px(i, y)]
        if c[3] > 0:
            pixels[px(i, y)] = blend(c, (255,255,255,14))
    for x in range(SIZE):
        c = pixels[px(x, i)]
        if c[3] > 0:
            pixels[px(x, i)] = blend(c, (255,255,255,14))

# ── Step 4 — House icon (white) ────────────────────────────────────────────

print("Drawing house…")
W = (255,255,255,255)
O = (255,107,53,255)   # orange windows/door

hx, hy = SIZE//2, SIZE//2 + 30

# Roof triangle
fill_triangle(pixels, [(hx, hy-290), (hx-280, hy-60), (hx+280, hy-60)], W)

# Chimney
fill_rect(pixels, hx+110, hy-330, hx+165, hy-190, W)

# Walls
fill_rect(pixels, hx-240, hy-65, hx+240, hy+210, W)

# Door (orange)
fill_rounded_rect(pixels, hx-46, hy+65, hx+46, hy+210, 40, O)

# Left window (orange)
fill_rounded_rect(pixels, hx-205, hy-40, hx-115, hy+55, 14, O)

# Right window (orange)
fill_rounded_rect(pixels, hx+115, hy-40, hx+205, hy+55, 14, O)

# ── Step 5 — "D" badge circle ──────────────────────────────────────────────

print("Drawing D badge…")
bx, by = hx+175, hy+175
br = 95

# Dark circle
fill_circle(pixels, bx, by, br, (28,28,46,220))

# White border ring
for y in range(max(0,by-br), min(SIZE,by+br+1)):
    for x in range(max(0,bx-br), min(SIZE,bx+br+1)):
        d = math.sqrt((x-bx)**2+(y-by)**2)
        if br-5 <= d <= br:
            set_px(pixels, x, y, (255,255,255,180))

# "D" letter — vertical bar
fill_rect(pixels, bx-34, by-52, bx-14, by+53, W)

# "D" letter — curved right side (filled arc approximation)
for y in range(max(0,by-52), min(SIZE,by+53)):
    dy = y - by
    # Half-ellipse: x goes from bx-14 to bx + width based on ellipse
    half_h = 52
    if abs(dy) <= half_h:
        x_right = bx - 14 + int(56 * math.sqrt(max(0, 1 - (dy/half_h)**2)))
        for x in range(bx-14, min(SIZE, x_right+1)):
            set_px(pixels, x, y, W)

# Cut out D interior (orange)
for y in range(max(0,by-38), min(SIZE,by+39)):
    dy = y - by
    half_h = 38
    if abs(dy) <= half_h:
        x_right = bx - 8 + int(36 * math.sqrt(max(0, 1 - (dy/half_h)**2)))
        for x in range(bx-6, min(SIZE, x_right+1)):
            set_px(pixels, x, y, (255,107,53,255))

# ── Step 6 — Save master icon ─────────────────────────────────────────────

out_dir = 'assets/icons'
os.makedirs(out_dir, exist_ok=True)

print("Encoding PNG…")
master_png = make_png(pixels, SIZE, SIZE)
with open(f'{out_dir}/app_icon.png', 'wb') as f:
    f.write(master_png)
print(f"✅  assets/icons/app_icon.png  ({len(master_png)//1024} KB)")

# ── Step 7 — Foreground icon (transparent bg, white house only) ────────────

print("Building foreground icon…")
fg = [(0,0,0,0)] * (SIZE * SIZE)

fill_triangle(fg, [(hx, hy-290), (hx-280, hy-60), (hx+280, hy-60)], W)
fill_rect(fg, hx+110, hy-330, hx+165, hy-190, W)
fill_rect(fg, hx-240, hy-65, hx+240, hy+210, W)
fill_rounded_rect(fg, hx-46, hy+65, hx+46, hy+210, 40, O)
fill_rounded_rect(fg, hx-205, hy-40, hx-115, hy+55, 14, O)
fill_rounded_rect(fg, hx+115, hy-40, hx+205, hy+55, 14, O)

fg_png = make_png(fg, SIZE, SIZE)
with open(f'{out_dir}/app_icon_foreground.png', 'wb') as f:
    f.write(fg_png)
print(f"✅  assets/icons/app_icon_foreground.png  ({len(fg_png)//1024} KB)")

print("\n🎉  Done! Now run:  dart run flutter_launcher_icons")
