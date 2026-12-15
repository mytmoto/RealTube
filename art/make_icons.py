"""RealTube icons in SmartTube's simple style: red TV screen, big white R, stand."""
import math, cairocffi as cairo

RED = (0xE5/255, 0x2D/255, 0x27/255)       # SmartTube red
WHITE = (1, 1, 1)
BANNER_BG = (0x34/255, 0x34/255, 0x34/255)  # SmartTube banner background
FONT = "Inter Display"

def rrect(c, x, y, w, h, r):
    c.new_sub_path()
    c.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    c.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    c.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    c.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
    c.close_path()

def no_ai(c, bx, by, br):
    """Balloon 'AI' squeezed by a black ring and slash, poking out past the ring at three spots."""
    BLACK = (0, 0, 0); CREAM = (0.97, 0.91, 0.89)
    ring = br * 0.20; rr = br - ring / 2; a = math.radians(45)
    def P(u, v):
        return bx + u * br, by + v * br
    def rrect(u0, v0, u1, v1, rad):
        x0, y0 = P(u0, v0); x1, y1 = P(u1, v1); r = rad * br
        c.new_sub_path()
        c.arc(x1 - r, y0 + r, r, -math.pi / 2, 0); c.arc(x1 - r, y1 - r, r, 0, math.pi / 2)
        c.arc(x0 + r, y1 - r, r, math.pi / 2, math.pi); c.arc(x0 + r, y0 + r, r, math.pi, 3 * math.pi / 2)
        c.close_path()
    # letter shapes (A with counter, I capsule)
    c.save(); c.new_path()
    cx, cy, R = -0.28, -0.26, 0.42
    c.move_to(*P(-0.72, 0.52))
    c.curve_to(*P(-0.78, 0.10), *P(-0.72, -0.18), *P(cx - R, cy))
    c.arc(*P(cx, cy), R * br, math.pi, 2 * math.pi)
    c.curve_to(*P(cx + R + 0.02, 0.0), *P(0.18, 0.30), *P(0.16, 0.52))
    c.curve_to(*P(0.16, 0.68), *P(-0.06, 0.68), *P(-0.08, 0.52))
    c.curve_to(*P(-0.10, 0.38), *P(-0.38, 0.38), *P(-0.40, 0.52))
    c.curve_to(*P(-0.42, 0.70), *P(-0.72, 0.70), *P(-0.72, 0.52))
    c.close_path()
    rrect(-0.38, -0.16, -0.20, 0.04, 0.06)          # counter (hole via even-odd)
    rrect(0.30, -0.80, 0.70, 0.66, 0.20)            # I
    # keep the letters' shapes; trim them at the ring's inner edge so they press flat against it
    shape = c.copy_path(); c.new_path()
    c.arc(bx, by, br - ring * 0.55, 0, 2 * math.pi); c.clip()
    c.append_path(shape)
    c.set_fill_rule(cairo.FILL_RULE_EVEN_ODD); c.set_source_rgb(*CREAM); c.fill()
    c.restore()
    # where it is squeezed hardest the balloon pushes under the ring and shows just past its outer edge
    c.set_source_rgb(*CREAM)
    for deg, along in ((-112, 0.17), (-70, 0.13), (-50, 0.13)):
        t = math.radians(deg)
        c.save(); c.translate(bx + rr * math.cos(t), by + rr * math.sin(t)); c.rotate(t)
        c.scale(ring * 0.5 + br * 0.075, along * br); c.arc(0, 0, 1, 0, 2 * math.pi); c.restore(); c.fill()
    # ring and slash on top, holding it in
    c.new_path()
    c.arc(bx, by, rr, 0, 2 * math.pi); c.set_source_rgb(*BLACK); c.set_line_width(ring); c.stroke()
    c.set_line_cap(cairo.LINE_CAP_BUTT)
    c.move_to(bx - math.cos(a) * rr, by - math.sin(a) * rr)
    c.line_to(bx + math.cos(a) * rr, by + math.sin(a) * rr)
    c.stroke()

_BADGE = None
def paste_badge(c, cx, cy, size):
    """Paste the user's no-AI artwork (transparent PNG) centered at cx,cy, size px square."""
    global _BADGE
    if _BADGE is None:
        import os
        _BADGE = cairo.ImageSurface.create_from_png(os.path.join(os.path.dirname(os.path.abspath(__file__)), "no-ai-badge.png"))
    k = size / _BADGE.get_width()
    c.save(); c.translate(cx - size / 2, cy - size / 2); c.scale(k, k)
    c.set_source_surface(_BADGE, 0, 0); c.get_source().set_filter(cairo.FILTER_BEST); c.paint(); c.restore()

def tv_mark(c, x, y, w):
    h = w * 0.63
    rrect(c, x, y, w, h, w * 0.055); c.set_source_rgb(*RED); c.fill()
    c.select_font_face(FONT, cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    c.set_font_size(h * 0.80)
    xb, yb, tw, th, _, _ = c.text_extents("R")
    c.move_to(x + w / 2 - tw / 2 - xb, y + h / 2 - th / 2 - yb)
    c.set_source_rgb(*WHITE); c.show_text("R")
    # small no-AI sign in the lower-right corner of the screen
    paste_badge(c, x + w * 0.845, y + h * 0.66, h * 0.313)
    sw, sh = w * 0.64, w * 0.05
    rrect(c, x + (w - sw) / 2, y + h + w * 0.05, sw, sh, sh / 2)
    c.set_source_rgb(*RED); c.fill()
    return h + w * 0.05 + sh

def icon(path, size):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, size, size); c = cairo.Context(s)
    w = size * 0.99
    total = w * 0.63 + w * 0.10
    tv_mark(c, (size - w) / 2, (size - total) / 2, w)
    s.write_to_png(path)

def banner(path, W=640, H=360):
    # same layout as SmartTube's banner: icon centered on a plain dark background
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H); c = cairo.Context(s)
    c.set_source_rgb(*BANNER_BG); c.paint()
    w = 322
    total = w * 0.63 + w * 0.10
    tv_mark(c, (W - w) / 2, (H - total) / 2, w)
    s.write_to_png(path)

if __name__ == "__main__":
    import sys
    out = sys.argv[1]
    icon(f"{out}/app_icon.png", 320)
    icon(f"{out}/app_logo.png", 180)
    banner(f"{out}/app_banner.png")
    icon(f"{out}/ic_launcher_mdpi.png", 48)
